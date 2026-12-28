-- Noorvia: the list of the longest prayer streaks.
--
-- A user is on it only after choosing a name for it. Others see that name and
-- the number of days, never the email, the user id or the prayers themselves.
-- The table has no policy on purpose: it is reached only through the functions
-- below.

create table public.leaderboard (
  user_id uuid primary key references auth.users (id) on delete cascade,
  name text not null check (
    char_length(name) between 2 and 20
    and name = btrim(name)
    -- No emails, links or phone numbers, and nothing that turns the text around.
    and name !~ '[[:cntrl:]@/:<>\u200E\u200F\u202A-\u202E\u2066-\u2069]'
    and name !~ '\.[a-z]{2}'
    and name !~ '[0-9]{7}'
    and name ~ '[^[:space:][:punct:]]'
  ),
  days integer not null default 0 check (days >= 0),
  -- When the day after the last complete one is over, by the prayer times of
  -- the user. The phone works it out, so no location is needed here.
  alive_until timestamptz not null default '-infinity',
  joined_at timestamptz not null default now()
);

create index leaderboard_days on public.leaderboard (days desc);
alter table public.leaderboard enable row level security;
revoke all on public.leaderboard from anon, authenticated;

-- Joins the list, or changes the name.
create function public.join_leaderboard(p_name text) returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Not logged in' using errcode = '42501';
  end if;
  insert into public.leaderboard (user_id, name)
  values (auth.uid(), btrim(p_name))
  on conflict (user_id) do update set name = excluded.name;
end;
$$;

create function public.leave_leaderboard() returns void
language sql
security definer
set search_path = ''
as $$
  delete from public.leaderboard where user_id = auth.uid();
$$;

-- Counts the streak that ends with p_last_day from the user's own prayer_log.
-- Null means that there is none. Does nothing for a user who has not joined.
create function public.publish_streak(p_last_day date, p_alive_until timestamptz) returns void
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
    with complete as (
      select day, row_number() over (order by day desc)::integer as n
      from public.prayer_log
      where user_id = auth.uid() and day <= p_last_day
      group by day
      having count(*) = 5
    )
    select count(*) into run from complete where day = p_last_day - (n - 1);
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

-- The first 100 and, when not among them, the user's own row. The place is null
-- for a user who joined and has no streak. Equal streaks share a place.
create function public.get_leaderboard()
returns table (place integer, name text, days integer, is_me boolean)
language sql
stable
security definer
set search_path = ''
as $$
  with listed as (
    select l.user_id, l.name, l.days,
      rank() over (order by l.days desc)::integer as place,
      row_number() over (order by l.days desc, l.joined_at, l.user_id) as n
    from public.leaderboard l
    where l.days > 0 and l.alive_until > now()
  ),
  shown as (
    select * from listed where n <= 100 or user_id = auth.uid()
    union all
    select l.user_id, l.name, 0, null, null
    from public.leaderboard l
    where l.user_id = auth.uid()
      and not exists (select from listed where listed.user_id = l.user_id)
  )
  select s.place, s.name, s.days, s.user_id = auth.uid()
  from shown s
  order by s.n nulls last;
$$;

revoke execute on function public.join_leaderboard(text) from public, anon;
revoke execute on function public.leave_leaderboard() from public, anon;
revoke execute on function public.publish_streak(date, timestamptz) from public, anon;
revoke execute on function public.get_leaderboard() from public, anon;
grant execute on function public.join_leaderboard(text) to authenticated;
grant execute on function public.leave_leaderboard() to authenticated;
grant execute on function public.publish_streak(date, timestamptz) to authenticated;
grant execute on function public.get_leaderboard() to authenticated;
