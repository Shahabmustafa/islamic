-- Noorvia: one marked prayer is enough for a day of the streak, and every user
-- on the leaderboard has a profile.
--
-- A profile shows totals only: never the email, the user id, or which prayer
-- was marked on which day. The prayer totals are shown to others only when the
-- user chose that. Users who joined before were told that only their name and
-- streak are seen, so for them it stays off until they turn it on.
--
-- Older versions of the app keep working: join_leaderboard is unchanged and
-- get_leaderboard only has one more column at the end.

alter table public.leaderboard
  -- Names a profile without giving away the user id.
  add column profile_id uuid not null unique default gen_random_uuid(),
  add column shares_totals boolean not null default false;

-- Joins the list, or changes the profile.
create function public.save_profile(p_name text, p_shares_totals boolean) returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Not logged in' using errcode = '42501';
  end if;
  insert into public.leaderboard (user_id, name, shares_totals)
  values (auth.uid(), btrim(p_name), p_shares_totals)
  on conflict (user_id) do update
    set name = excluded.name, shares_totals = excluded.shares_totals;
end;
$$;

-- As before, but a day counts with at least one prayer instead of all five.
create or replace function public.publish_streak(p_last_day date, p_alive_until timestamptz) returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  run integer := 0;
begin
  if not exists (select from public.leaderboard where user_id = auth.uid()) then
    return;
  end if;
  -- A day of difference for the time zones, on both sides.
  if p_last_day between current_date - 3 and current_date + 1 then
    with prayed as (
      select day, row_number() over (order by day desc)::integer as n
      from public.prayer_log
      where user_id = auth.uid() and day <= p_last_day
      group by day
    )
    select count(*) into run from prayed where day = p_last_day - (n - 1);
  end if;
  update public.leaderboard
  set days = run,
      alive_until = case
        when run > 0 then
          least(p_alive_until, (p_last_day + 3)::timestamp at time zone 'UTC')
        else '-infinity'
      end
  where user_id = auth.uid();
end;
$$;

-- As before, with the profile to open.
drop function public.get_leaderboard();
create function public.get_leaderboard()
returns table (place integer, name text, days integer, is_me boolean, profile_id uuid)
language sql
stable
security definer
set search_path = ''
as $$
  with listed as (
    select l.user_id, l.name, l.days, l.profile_id,
      rank() over (order by l.days desc)::integer as place,
      row_number() over (order by l.days desc, l.joined_at, l.user_id) as n
    from public.leaderboard l
    where l.days > 0 and l.alive_until > now()
  ),
  shown as (
    select * from listed where n <= 100 or user_id = auth.uid()
    union all
    select l.user_id, l.name, 0, l.profile_id, null, null
    from public.leaderboard l
    where l.user_id = auth.uid()
      and not exists (select from listed where listed.user_id = l.user_id)
  )
  select s.place, s.name, s.days, s.user_id = auth.uid(), s.profile_id
  from shown s
  order by s.n nulls last;
$$;

-- The profile p_id, or the user's own when it is null. No row when there is
-- none. The totals are null when their owner does not show them.
create function public.get_profile(p_id uuid default null)
returns table (
  name text,
  place integer,
  days integer,
  prayers integer,
  full_days integer,
  longest integer,
  shares_totals boolean,
  is_me boolean
)
language sql
stable
security definer
set search_path = ''
as $$
  with owner as (
    select l.*,
      l.user_id = auth.uid() as mine,
      l.days > 0 and l.alive_until > now() as alive
    from public.leaderboard l
    where auth.uid() is not null
      and case when p_id is null then l.user_id = auth.uid() else l.profile_id = p_id end
  ),
  prayed as (
    select p.day, count(*)::integer as n,
      -- The same for all days of one run.
      p.day - row_number() over (order by p.day)::integer as run
    from public.prayer_log p
    join owner o on o.user_id = p.user_id and (o.mine or o.shares_totals)
    where p.day <= current_date + 1
    group by p.day
  ),
  totals as (
    select coalesce(sum(n), 0)::integer as prayers,
      (count(*) filter (where n = 5))::integer as full_days,
      coalesce((
        select max(r.length) from (select count(*)::integer as length from prayed group by run) r
      ), 0) as longest
    from prayed
  )
  select o.name,
    case when o.alive then (
      select count(*)::integer + 1 from public.leaderboard l
      where l.days > o.days and l.alive_until > now()
    ) end,
    case when o.alive then o.days else 0 end,
    case when o.mine or o.shares_totals then t.prayers end,
    case when o.mine or o.shares_totals then t.full_days end,
    case when o.mine or o.shares_totals then t.longest end,
    o.shares_totals,
    o.mine
  from owner o cross join totals t;
$$;

revoke execute on function public.save_profile(text, boolean) from public, anon;
revoke execute on function public.get_leaderboard() from public, anon;
revoke execute on function public.get_profile(uuid) from public, anon;
grant execute on function public.save_profile(text, boolean) to authenticated;
grant execute on function public.get_leaderboard() to authenticated;
grant execute on function public.get_profile(uuid) to authenticated;
