-- FPI Stage 5: configurable payment instructions for customer checkout.
begin;
create table if not exists public.payment_settings (
 id text primary key default 'default' check (id='default'),
 methods jsonb not null default '[]'::jsonb,
 updated_at timestamptz not null default now(),
 updated_by uuid references auth.users(id) on delete set null
);
alter table public.payment_settings enable row level security;
revoke all on public.payment_settings from anon, authenticated;
grant select on public.payment_settings to anon, authenticated;
grant insert, update on public.payment_settings to authenticated;
drop policy if exists "public can read enabled payment methods" on public.payment_settings;
create policy "public can read enabled payment methods" on public.payment_settings for select to anon, authenticated using (true);
drop policy if exists "admins manage payment methods" on public.payment_settings;
create policy "admins manage payment methods" on public.payment_settings for all to authenticated using (public.fpi_has_role('admin')) with check (public.fpi_has_role('admin'));
insert into public.payment_settings(id,methods) values ('default','[]'::jsonb) on conflict(id) do nothing;
commit;
