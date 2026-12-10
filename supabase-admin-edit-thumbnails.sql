-- YouTube Lost Archive: admin editing + custom thumbnail support
-- Run once in Supabase Dashboard > SQL Editor.
-- This is a migration for the existing project; it does not delete existing records.

-- 1) Add a custom thumbnail URL to video records.
alter table public.videos
  add column if not exists thumbnail_url text;

-- 2) Allow authenticated admins to edit video metadata.
-- Row Level Security policy still restricts updates to profiles.role = 'admin'.
grant update (
  title,
  channel_name,
  status,
  category,
  description,
  archive_url,
  thumbnail_url,
  review_status,
  reviewed_at
) on public.videos to authenticated;

drop policy if exists "Admins can review video records" on public.videos;
drop policy if exists "Admins can edit archive records" on public.videos;

create policy "Admins can edit archive records"
on public.videos
for update
to authenticated
using (public.is_archive_admin())
with check (public.is_archive_admin());

-- 3) Create a public-read bucket for thumbnails.
-- Only authenticated archive admins may upload, replace or delete files.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'video-thumbnails',
  'video-thumbnails',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set
  public = true,
  file_size_limit = 5242880,
  allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp'];

drop policy if exists "Public can view archive thumbnails" on storage.objects;
create policy "Public can view archive thumbnails"
on storage.objects
for select
to anon, authenticated
using (bucket_id = 'video-thumbnails');

drop policy if exists "Admins can upload archive thumbnails" on storage.objects;
create policy "Admins can upload archive thumbnails"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'video-thumbnails'
  and public.is_archive_admin()
);

drop policy if exists "Admins can update archive thumbnails" on storage.objects;
create policy "Admins can update archive thumbnails"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'video-thumbnails'
  and public.is_archive_admin()
)
with check (
  bucket_id = 'video-thumbnails'
  and public.is_archive_admin()
);

drop policy if exists "Admins can delete archive thumbnails" on storage.objects;
create policy "Admins can delete archive thumbnails"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'video-thumbnails'
  and public.is_archive_admin()
);

-- Existing video records remain intact. A NULL thumbnail_url means
-- the website will fall back to the original YouTube thumbnail.
