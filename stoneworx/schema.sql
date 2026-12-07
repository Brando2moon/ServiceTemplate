-- StoneWorx isolated project schema. Review and run in a NEW dedicated project.
-- Do not run against an unrelated customer database.
begin;
create table public.stoneworx_gallery (
 id uuid primary key default gen_random_uuid(),
 caption text not null check (char_length(caption) between 1 and 100),
 image_url text not null check (char_length(image_url) <= 2048),
 storage_path text unique,
 created_at timestamptz not null default now()
);
create table public.stoneworx_bookings (
 id uuid primary key default gen_random_uuid(),
 name text not null check (char_length(name) between 1 and 100),
 email text not null check (char_length(email) between 3 and 200 and position('@' in email)>1),
 phone text not null check (char_length(phone) between 1 and 30),
 address text not null check (char_length(address) between 1 and 250),
 service text not null check (service in ('Driveway & sidewalk pressure washing','House & siding soft washing','Fence & exterior wall cleaning','Roof soft washing','Window cleaning','Pool decks & screen enclosures','Multiple services')),
 date date not null,
 time text not null check (time in ('08:00','10:00','13:00','15:00')),
 notes text not null default '' check (char_length(notes)<=1000),
 status text not null default 'pending' check (status in ('pending','confirmed','declined')),
 created_at timestamptz not null default now()
);
create unique index stoneworx_one_confirmed_slot on public.stoneworx_bookings(date,time) where status='confirmed';
alter table public.stoneworx_gallery enable row level security;
alter table public.stoneworx_bookings enable row level security;
revoke all on public.stoneworx_gallery,public.stoneworx_bookings from anon,authenticated;
grant select on public.stoneworx_gallery to anon,authenticated;
grant insert,update,delete on public.stoneworx_gallery to authenticated;
grant select,update on public.stoneworx_bookings to authenticated;
-- Preview/testing only: for production replace anonymous direct insert with CAPTCHA/rate-limited server endpoint.
grant insert (id,name,email,phone,address,service,date,time,notes,status) on public.stoneworx_bookings to anon,authenticated;
create policy "stoneworx public gallery read" on public.stoneworx_gallery for select to anon,authenticated using (true);
create policy "stoneworx owner gallery writes" on public.stoneworx_gallery for all to authenticated
 using ((select auth.jwt()->'app_metadata'->>'stoneworx_admin')='true')
 with check ((select auth.jwt()->'app_metadata'->>'stoneworx_admin')='true');
create policy "stoneworx request creation" on public.stoneworx_bookings for insert to anon,authenticated
 with check (status='pending' and date >= (now() at time zone 'America/New_York')::date and date <= (now() at time zone 'America/New_York')::date + 365);
create policy "stoneworx owner booking read" on public.stoneworx_bookings for select to authenticated
 using ((select auth.jwt()->'app_metadata'->>'stoneworx_admin')='true');
create policy "stoneworx owner booking update" on public.stoneworx_bookings for update to authenticated
 using ((select auth.jwt()->'app_metadata'->>'stoneworx_admin')='true')
 with check ((select auth.jwt()->'app_metadata'->>'stoneworx_admin')='true');
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('stoneworx-gallery','stoneworx-gallery',true,2097152,array['image/jpeg','image/png','image/webp']);
create policy "stoneworx owner storage read" on storage.objects for select to authenticated
 using (bucket_id='stoneworx-gallery' and (select auth.jwt()->'app_metadata'->>'stoneworx_admin')='true');
create policy "stoneworx owner storage upload" on storage.objects for insert to authenticated
 with check (bucket_id='stoneworx-gallery' and (select auth.jwt()->'app_metadata'->>'stoneworx_admin')='true');
create policy "stoneworx owner storage remove" on storage.objects for delete to authenticated
 using (bucket_id='stoneworx-gallery' and (select auth.jwt()->'app_metadata'->>'stoneworx_admin')='true');
commit;
-- Create the owner in Authentication > Users, then set server-controlled app_metadata:
-- UPDATE auth.users SET raw_app_meta_data = coalesce(raw_app_meta_data,'{}'::jsonb) || '{"stoneworx_admin":true}'::jsonb WHERE id = '<OWNER_UUID>';
-- Do not put a secret/service_role key in index.html.
-- Production: revoke anonymous/authenticated booking INSERT and replace it with a verified, rate-limited edge function.
