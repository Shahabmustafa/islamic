-- Noorvia: data of logged-in users.
--
-- Each table mirrors something the app saves on the phone. Every row belongs to
-- one user, only that user can read or change it, and all of it is deleted with
-- the account. The phone's GPS location is never stored here.

-- One row per setting: theme, reciter, bead design, tasbih target and so on.
create table public.user_settings (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 60),
  value jsonb not null check (pg_column_size(value) < 8192),
  updated_at timestamptz not null default now(),
  primary key (user_id, name)
);

create table public.quran_bookmarks (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  surah smallint not null check (surah between 1 and 114),
  ayah smallint not null check (ayah between 1 and 286),
  updated_at timestamptz not null default now(),
  primary key (user_id, surah, ayah)
);

-- A row means that the prayer was marked as prayed on that day.
create table public.prayer_log (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,
  prayer text not null check (prayer in ('fajr', 'dhuhr', 'asr', 'maghrib', 'isha')),
  updated_at timestamptz not null default now(),
  primary key (user_id, day, prayer)
);

-- Missed prayers left to make up, by prayer, and "made_up" for those done.
create table public.qaza_counts (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (name in ('fajr', 'dhuhr', 'asr', 'maghrib', 'isha', 'witr', 'made_up')),
  amount integer not null check (amount >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, name)
);

-- The running counter of each wazifa.
create table public.tasbih_counters (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  dhikr text not null check (char_length(dhikr) between 1 and 40),
  amount integer not null check (amount >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, dhikr)
);

-- How often each wazifa was read on each day.
create table public.tasbih_history (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,
  dhikr text not null check (char_length(dhikr) between 1 and 40),
  amount integer not null check (amount >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, day, dhikr)
);

-- Events the user wrote in the Hijri calendar. hijri_year is 0 for an event
-- that returns every year.
create table public.calendar_events (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 200),
  month smallint not null check (month between 1 and 12),
  day smallint not null check (day between 1 and 30),
  hijri_year smallint not null check (hijri_year between 0 and 2000),
  remind boolean not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, title, month, day, hijri_year)
);

create function public.touch_updated_at() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

do $$
declare
  t text;
begin
  foreach t in array array[
    'user_settings', 'quran_bookmarks', 'prayer_log', 'qaza_counts',
    'tasbih_counters', 'tasbih_history', 'calendar_events'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon, authenticated', t);
    execute format('grant select, insert, update, delete on public.%I to authenticated', t);
    execute format(
      'create policy "Users manage their own rows" on public.%I for all to authenticated '
      'using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id)', t);
    execute format(
      'create trigger touch_updated_at before update on public.%I '
      'for each row execute function public.touch_updated_at()', t);
  end loop;
end;
$$;

-- Lets a user delete their own account from inside the app, which both app
-- stores require. The rows above go with it.
create function public.delete_own_account() returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Not logged in' using errcode = '42501';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;

revoke execute on function public.delete_own_account() from public, anon;
grant execute on function public.delete_own_account() to authenticated;
revoke execute on function public.touch_updated_at() from public, anon, authenticated;
