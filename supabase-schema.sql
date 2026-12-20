-- FPI platform database. Run once in Supabase SQL Editor.
create extension if not exists pgcrypto;
create table public.farmers (
 id uuid primary key default gen_random_uuid(), created_at timestamptz not null default now(),
 name text not null check(char_length(name) between 2 and 120),
 phone text not null check(char_length(phone) between 7 and 30),
 email text check(email is null or char_length(email)<=200),
 district text not null check(char_length(district) between 2 and 120),
 crops text check(crops is null or char_length(crops)<=300),
 hectares numeric check(hectares is null or (hectares>=0 and hectares<=100000)),
 interest text check(interest is null or char_length(interest)<=60),
 consent boolean not null check(consent),
 status text not null default 'new' check(status in ('new','contacted','closed'))
);
create table public.enquiries (
 id uuid primary key default gen_random_uuid(), created_at timestamptz not null default now(),
 kind text not null check(kind in ('product','trade','land','training','support')),
 name text not null check(char_length(name) between 2 and 120),
 email text check(email is null or char_length(email)<=200),
 phone text check(phone is null or char_length(phone) between 7 and 30),
 message text not null default '' check(char_length(message)<=4000),
 extra jsonb not null default '{}' check(pg_column_size(extra)<=4000),
 consent boolean not null check(consent),
 status text not null default 'new' check(status in ('new','contacted','closed'))
);
create table public.admins(user_id uuid primary key references auth.users(id) on delete cascade);
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public as $$ select exists(select 1 from public.admins where user_id=auth.uid()) $$;
alter table public.farmers enable row level security;
alter table public.enquiries enable row level security;
alter table public.admins enable row level security;
create policy "visitors can register" on public.farmers for insert to anon,authenticated with check(true);
create policy "visitors can enquire" on public.enquiries for insert to anon,authenticated with check(true);
create policy "admins read farmers" on public.farmers for select to authenticated using(public.is_admin());
create policy "admins update farmers" on public.farmers for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "admins delete farmers" on public.farmers for delete to authenticated using(public.is_admin());
create policy "admins read enquiries" on public.enquiries for select to authenticated using(public.is_admin());
create policy "admins update enquiries" on public.enquiries for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "admins delete enquiries" on public.enquiries for delete to authenticated using(public.is_admin());
create policy "admins see own row" on public.admins for select to authenticated using(user_id=auth.uid());
-- After creating your admin user, insert its UUID into public.admins.
