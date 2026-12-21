-- FPI Stage 8: independently manageable calendar, moringa library, products, photos and announcements.
-- Applied to Supabase project czwehaziejboifgprtam.
begin;
create table if not exists public.fpi_events (
 id uuid primary key default gen_random_uuid(),
 title text not null check (char_length(title) between 2 and 160),
 description text not null default '' check (char_length(description) <= 3000),
 starts_at timestamptz not null,
 ends_at timestamptz,
 location text not null default '' check (char_length(location) <= 240),
 published boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 created_by uuid references auth.users(id) on delete set null,
 constraint fpi_events_end_after_start check (ends_at is null or ends_at >= starts_at)
);
create table if not exists public.fpi_knowledge (
 id uuid primary key default gen_random_uuid(),
 title text not null check (char_length(title) between 2 and 180),
 category text not null default 'Moringa' check (char_length(category) <= 80),
 body text not null check (char_length(body) between 1 and 12000),
 published boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 created_by uuid references auth.users(id) on delete set null
);
create table if not exists public.fpi_products (
 id uuid primary key default gen_random_uuid(),
 name text not null check (char_length(name) between 2 and 160),
 description text not null default '' check (char_length(description) <= 3000),
 price numeric(12,2) check (price is null or price >= 0),
 currency text not null default 'BWP' check (currency in ('BWP','USD','ZAR')),
 image_url text not null default '',
 category text not null default 'Moringa' check (char_length(category) <= 80),
 available boolean not null default true,
 published boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 created_by uuid references auth.users(id) on delete set null
);
create table if not exists public.fpi_announcements (
 id uuid primary key default gen_random_uuid(),
 title text not null check (char_length(title) between 2 and 180),
 message text not null check (char_length(message) between 1 and 4000),
 audience text not null default 'all' check (audience = 'all'),
 published_at timestamptz not null default now(),
 created_by uuid references auth.users(id) on delete set null
);
alter table public.fpi_events enable row level security;
alter table public.fpi_knowledge enable row level security;
alter table public.fpi_products enable row level security;
alter table public.fpi_announcements enable row level security;
grant select on public.fpi_events, public.fpi_knowledge, public.fpi_products, public.fpi_announcements to anon, authenticated;
grant insert, update, delete on public.fpi_events, public.fpi_knowledge, public.fpi_products, public.fpi_announcements to authenticated;
create policy "public read published events" on public.fpi_events for select to anon, authenticated using (published = true);
create policy "admins manage events" on public.fpi_events for all to authenticated using (public.fpi_has_role('admin')) with check (public.fpi_has_role('admin'));
create policy "public read published knowledge" on public.fpi_knowledge for select to anon, authenticated using (published = true);
create policy "admins manage knowledge" on public.fpi_knowledge for all to authenticated using (public.fpi_has_role('admin')) with check (public.fpi_has_role('admin'));
create policy "public read published products" on public.fpi_products for select to anon, authenticated using (published = true);
create policy "admins manage products" on public.fpi_products for all to authenticated using (public.fpi_has_role('admin')) with check (public.fpi_has_role('admin'));
create policy "public read published announcements" on public.fpi_announcements for select to anon, authenticated using (true);
create policy "admins manage announcements" on public.fpi_announcements for all to authenticated using (public.fpi_has_role('admin')) with check (public.fpi_has_role('admin'));
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('fpi-products','fpi-products',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true,file_size_limit=5242880,allowed_mime_types=array['image/jpeg','image/png','image/webp'];
create policy "public view FPI product photos" on storage.objects for select to anon, authenticated using (bucket_id='fpi-products');
create policy "admins upload FPI product photos" on storage.objects for insert to authenticated with check (bucket_id='fpi-products' and public.fpi_has_role('admin'));
create policy "admins update FPI product photos" on storage.objects for update to authenticated using (bucket_id='fpi-products' and public.fpi_has_role('admin')) with check (bucket_id='fpi-products' and public.fpi_has_role('admin'));
create policy "admins delete FPI product photos" on storage.objects for delete to authenticated using (bucket_id='fpi-products' and public.fpi_has_role('admin'));
commit;
