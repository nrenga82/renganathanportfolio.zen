-- OUR.VISUAL portfolio: run this in Supabase > SQL Editor > New query > Run
-- Safe to run more than once. No secret keys are used anywhere in the website.
-- Project: https://tkleabcfjhthqrbxkrwu.supabase.co

-- 1) Tables --------------------------------------------------------------
create table if not exists public.site_content (
  id         int primary key,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

alter table public.site_content enable row level security;
alter table public.admins       enable row level security;

-- Table permissions for the Data API (RLS below still decides who may do what).
-- Needed on projects that do not auto-grant access to new tables.
grant usage on schema public to anon, authenticated;
grant select                  on public.site_content to anon, authenticated;
grant insert, update, delete  on public.site_content to authenticated;
grant select                  on public.admins       to authenticated;

-- 2) Row Level Security: everybody can READ, only admins can WRITE -------
drop policy if exists "public read content" on public.site_content;
create policy "public read content" on public.site_content
  for select to anon, authenticated using (true);

drop policy if exists "admin insert content" on public.site_content;
create policy "admin insert content" on public.site_content
  for insert to authenticated
  with check (exists (select 1 from public.admins a where a.user_id = auth.uid()));

drop policy if exists "admin update content" on public.site_content;
create policy "admin update content" on public.site_content
  for update to authenticated
  using      (exists (select 1 from public.admins a where a.user_id = auth.uid()))
  with check (exists (select 1 from public.admins a where a.user_id = auth.uid()));

drop policy if exists "admin delete content" on public.site_content;
create policy "admin delete content" on public.site_content
  for delete to authenticated
  using (exists (select 1 from public.admins a where a.user_id = auth.uid()));

drop policy if exists "admin reads own row" on public.admins;
create policy "admin reads own row" on public.admins
  for select to authenticated using (user_id = auth.uid());

-- 3) Storage bucket for photos, videos and the resume PDF (public to view) -
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('media', 'media', true, 52428800,
  array['image/jpeg','image/png','image/webp','image/gif','image/svg+xml','image/avif',
        'video/mp4','video/webm','video/quicktime','application/pdf'])
on conflict (id) do update
  set public = true, file_size_limit = 52428800,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "admin upload media" on storage.objects;
create policy "admin upload media" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'media' and exists (select 1 from public.admins a where a.user_id = auth.uid()));

drop policy if exists "admin update media" on storage.objects;
create policy "admin update media" on storage.objects
  for update to authenticated
  using (bucket_id = 'media' and exists (select 1 from public.admins a where a.user_id = auth.uid()));

drop policy if exists "admin delete media" on storage.objects;
create policy "admin delete media" on storage.objects
  for delete to authenticated
  using (bucket_id = 'media' and exists (select 1 from public.admins a where a.user_id = auth.uid()));

drop policy if exists "admin list media" on storage.objects;
create policy "admin list media" on storage.objects
  for select to authenticated
  using (bucket_id = 'media' and exists (select 1 from public.admins a where a.user_id = auth.uid()));

-- 4) Make your admin login an admin ---------------------------------------
-- Create the user first: Authentication > Users > Add user > Create new user
-- (email nrenga82@gmail.com, tick "Auto Confirm User"), then run this block.
-- If the user does not exist yet it simply inserts nothing; run it again later.
insert into public.admins (user_id)
select id from auth.users where email = 'nrenga82@gmail.com'
on conflict (user_id) do nothing;

-- Check: this should return one row with your email and "true".
select u.email, exists (select 1 from public.admins a where a.user_id = u.id) as is_admin
from auth.users u where u.email = 'nrenga82@gmail.com';
