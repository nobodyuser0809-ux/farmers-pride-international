-- FPI Stage 3: tighten public enquiry inserts and standardise staff permissions.
-- Run after supabase-schema.sql and supabase-stage2.sql.
-- Safe to re-run. Never put a service_role key in the website or APK.

begin;

-- Keep staff role metadata private; no browser-side role creation or editing.
alter table public.user_roles enable row level security;
revoke all on public.user_roles from anon, authenticated;
grant select on public.user_roles to authenticated;
drop policy if exists "users read own role" on public.user_roles;
create policy "users read own role" on public.user_roles
  for select to authenticated
  using (user_id = (select auth.uid()) or public.fpi_has_role('admin'));

-- Remove legacy/broad public policies and recreate narrowly scoped policies.
drop policy if exists "visitors can enquire" on public.enquiries;
drop policy if exists "staff and admins read enquiries" on public.enquiries;
drop policy if exists "public submit valid enquiries" on public.enquiries;
drop policy if exists "admins update enquiries stage3" on public.enquiries;
drop policy if exists "admins delete enquiries" on public.enquiries;
drop policy if exists "admins update enquiries stage2" on public.enquiries;

alter table public.enquiries enable row level security;

-- Public visitors may submit only valid enquiries. No public read/update/delete.
revoke all on public.enquiries from anon, authenticated;
grant insert (kind, name, email, phone, message, extra, consent)
  on public.enquiries to anon, authenticated;
grant select, delete on public.enquiries to authenticated;
grant update (kind, name, email, phone, message, extra, consent, status)
  on public.enquiries to authenticated;

create policy "public submit valid enquiries" on public.enquiries
  for insert to anon, authenticated
  with check (
    consent is true
    and char_length(btrim(name)) between 2 and 120
    and char_length(coalesce(message, '')) <= 4000
    and (
      (email is not null and char_length(btrim(email)) between 5 and 200
       and phone is null)
      or
      (phone is not null and char_length(btrim(phone)) between 7 and 30
       and email is null)
    )
    and kind in ('product','trade','land','training','support')
  );

create policy "staff and admins read enquiries" on public.enquiries
  for select to authenticated
  using (public.fpi_has_role('staff'));

create policy "admins update enquiries stage3" on public.enquiries
  for update to authenticated
  using (public.fpi_has_role('admin'))
  with check (public.fpi_has_role('admin'));

create policy "admins delete enquiries" on public.enquiries
  for delete to authenticated
  using (public.fpi_has_role('admin'));

-- Replace the status RPC with a role-checked, status-only operation.
create or replace function public.fpi_set_enquiry_status(record_id uuid, new_status text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.fpi_has_role('staff') then
    raise exception 'Not authorized';
  end if;
  if new_status not in ('new','contacted','closed') then
    raise exception 'Invalid status';
  end if;
  update public.enquiries
     set status = new_status
   where id = record_id;
  if not found then
    raise exception 'Record not found';
  end if;
end;
$$;

revoke all on function public.fpi_set_enquiry_status(uuid,text) from public;
grant execute on function public.fpi_set_enquiry_status(uuid,text) to authenticated;

commit;

-- Staff/admin account provisioning (run separately after creating each Auth user):
-- insert into public.user_roles(user_id, role)
-- values ('AUTH-USER-UUID-HERE', 'admin'); -- or 'staff'
-- Do not enable public sign-ups for the admin portal.
