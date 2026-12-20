-- FPI Stage 2 role and access migration
-- Run after supabase-schema.sql in Supabase SQL Editor.
-- Never expose the Supabase service_role key in the app.

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','staff')),
  created_at timestamptz not null default now()
);

alter table public.user_roles enable row level security;

create or replace function public.fpi_has_role(required_role text)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles ur
    where ur.user_id = (select auth.uid())
      and (ur.role = required_role or (required_role = 'staff' and ur.role = 'admin'))
  )
  or (required_role = 'admin' and exists (
    select 1 from public.admins a where a.user_id = (select auth.uid())
  ));
$$;

revoke all on function public.fpi_has_role(text) from public;
grant execute on function public.fpi_has_role(text) to authenticated;

-- Role rows are readable only by the signed-in user and existing admins.
drop policy if exists "users read own role" on public.user_roles;
create policy "users read own role" on public.user_roles
for select to authenticated
using (user_id = (select auth.uid()) or public.fpi_has_role('admin'));

-- No client-side role creation or edits. Provision roles manually in SQL Editor.
revoke all on public.user_roles from anon, authenticated;
grant select on public.user_roles to authenticated;

-- Replace broad admin-only access with role-aware access.
drop policy if exists "admins read farmers" on public.farmers;
drop policy if exists "admins update farmers" on public.farmers;
drop policy if exists "admins delete farmers" on public.farmers;
drop policy if exists "admins read enquiries" on public.enquiries;
drop policy if exists "admins update enquiries" on public.enquiries;
drop policy if exists "admins delete enquiries" on public.enquiries;

create policy "staff and admins read farmers" on public.farmers
for select to authenticated using (public.fpi_has_role('staff'));
create policy "staff and admins read enquiries" on public.enquiries
for select to authenticated using (public.fpi_has_role('staff'));

-- All direct client updates are blocked. Status changes go through narrowly
-- scoped SECURITY DEFINER functions so staff cannot modify other columns.
revoke update on public.farmers from anon, authenticated;
revoke update on public.enquiries from anon, authenticated;

create or replace function public.fpi_set_farmer_status(record_id uuid, new_status text)
returns void language plpgsql security definer set search_path = ''
  as $$
begin
  if not public.fpi_has_role('staff') then
    raise exception 'Not authorized';
  end if;
  if new_status not in ('new','contacted','closed') then
    raise exception 'Invalid status';
  end if;
  update public.farmers set status = new_status where id = record_id;
  if not found then raise exception 'Record not found'; end if;
end;
$$;

create or replace function public.fpi_set_enquiry_status(record_id uuid, new_status text)
returns void language plpgsql security definer set search_path = ''
  as $$
begin
  if not public.fpi_has_role('staff') then
    raise exception 'Not authorized';
  end if;
  if new_status not in ('new','contacted','closed') then
    raise exception 'Invalid status';
  end if;
  update public.enquiries set status = new_status where id = record_id;
  if not found then raise exception 'Record not found'; end if;
end;
$$;

revoke all on function public.fpi_set_farmer_status(uuid,text) from public;
revoke all on function public.fpi_set_enquiry_status(uuid,text) from public;
grant execute on function public.fpi_set_farmer_status(uuid,text) to authenticated;
grant execute on function public.fpi_set_enquiry_status(uuid,text) to authenticated;

-- Admin-only deletion. No staff delete access.
create policy "admins delete farmers" on public.farmers
for delete to authenticated using (public.fpi_has_role('admin'));
create policy "admins delete enquiries" on public.enquiries
for delete to authenticated using (public.fpi_has_role('admin'));

-- Bootstrap roles only after creating Auth users. Replace UUID values:
-- insert into public.user_roles(user_id, role) values ('ADMIN-AUTH-USER-UUID','admin');
-- insert into public.user_roles(user_id, role) values ('STAFF-AUTH-USER-UUID','staff');
-- Keep public sign-ups disabled in Supabase Auth for the staff/admin portal.


-- Existing admins retain full record-edit capability; staff have no direct
-- UPDATE policy and must use the status-only RPC functions above.
grant update on public.farmers to authenticated;
grant update on public.enquiries to authenticated;
drop policy if exists "admins update farmers stage2" on public.farmers;
drop policy if exists "admins update enquiries stage2" on public.enquiries;
create policy "admins update farmers stage2" on public.farmers
for update to authenticated
using (public.fpi_has_role('admin'))
with check (public.fpi_has_role('admin'));
create policy "admins update enquiries stage2" on public.enquiries
for update to authenticated
using (public.fpi_has_role('admin'))
with check (public.fpi_has_role('admin'));
