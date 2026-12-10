-- YouTube Lost Archive: Supabase setup
-- Run this entire script in Supabase Dashboard > SQL Editor.
-- Public visitors can submit records. Only approved records are publicly readable.
-- Only users whose profiles.role is 'admin' can review submissions.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('member', 'admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.videos (
  id uuid primary key default gen_random_uuid(),
  youtube_id text not null unique
    check (youtube_id ~ '^[A-Za-z0-9_-]{11}$'),
  title varchar(180) not null,
  channel_name varchar(120),
  contributor_name varchar(80),
  status text not null check (status in ('deleted', 'private', 'unavailable')),
  category varchar(60) not null default 'Uncategorized',
  description varchar(800),
  archive_url text,
  review_status text not null default 'pending'
    check (review_status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now(),
  reviewed_at timestamptz
);

create index if not exists videos_review_status_idx on public.videos(review_status);
create index if not exists videos_created_at_idx on public.videos(created_at desc);
create index if not exists videos_status_idx on public.videos(status);

-- Automatically create a member profile for each Supabase Auth user.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, role)
  values (new.id, 'member')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

-- Used by Row Level Security policies to check administrator permissions.
create or replace function public.is_archive_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

alter table public.profiles enable row level security;
alter table public.videos enable row level security;

drop policy if exists "Users can read own profile or admins can read all" on public.profiles;
create policy "Users can read own profile or admins can read all"
on public.profiles for select
to authenticated
using (id = auth.uid() or public.is_archive_admin());

drop policy if exists "Public can read approved videos and admins can read all" on public.videos;
create policy "Public can read approved videos and admins can read all"
on public.videos for select
to anon, authenticated
using (review_status = 'approved' or public.is_archive_admin());

drop policy if exists "Anyone can submit pending video records" on public.videos;
create policy "Anyone can submit pending video records"
on public.videos for insert
to anon, authenticated
with check (review_status = 'pending');

drop policy if exists "Admins can review video records" on public.videos;
create policy "Admins can review video records"
on public.videos for update
to authenticated
using (public.is_archive_admin())
with check (public.is_archive_admin());

-- Force every new submission into the moderation queue, regardless of client input.
create or replace function public.force_video_pending()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.review_status := 'pending';
  new.reviewed_at := null;
  return new;
end;
$$;

drop trigger if exists force_video_pending_before_insert on public.videos;
create trigger force_video_pending_before_insert
before insert on public.videos
for each row execute procedure public.force_video_pending();

-- Least-privilege grants for the public website.
grant usage on schema public to anon, authenticated;
grant select on public.videos to anon, authenticated;
grant insert (youtube_id, title, channel_name, contributor_name, status, category, description, archive_url)
on public.videos to anon, authenticated;
grant update (review_status, reviewed_at) on public.videos to authenticated;
grant select on public.profiles to authenticated;
grant execute on function public.is_archive_admin() to anon, authenticated;

-- IMPORTANT: after creating your admin user in Authentication > Users,
-- replace the email below and run the UPDATE statement:
-- update public.profiles
-- set role = 'admin'
-- where id = (select id from auth.users where email = 'YOUR_ADMIN_EMAIL');
