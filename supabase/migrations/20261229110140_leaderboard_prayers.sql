-- Noorvia: the leaderboard with the prayer total of each user.
--
-- A new function beside get_leaderboard, which older versions of the app call.
-- The total is null for a user who does not show it; the own one is always there.

create function public.get_ranking()
returns table (
  place integer,
  name text,
  days integer,
  is_me boolean,
  profile_id uuid,
  prayers integer
)
language sql
stable
security definer
set search_path = ''
as $$
  select g.place, g.name, g.days, g.is_me, g.profile_id,
    case when g.is_me or l.shares_totals then (
      select count(*)::integer from public.prayer_log p
      where p.user_id = l.user_id and p.day <= current_date + 1
    ) end
  from public.get_leaderboard() with ordinality
    as g(place, name, days, is_me, profile_id, n)
  join public.leaderboard l on l.profile_id = g.profile_id
  order by g.n;
$$;

revoke execute on function public.get_ranking() from public, anon;
grant execute on function public.get_ranking() to authenticated;
