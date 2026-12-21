-- FPI Stage 4: harden public farmer registration and remove legacy access.
drop policy if exists "visitors can register" on public.farmers;
create policy "visitors can register" on public.farmers
for insert to anon, authenticated
with check (
  consent is true
  and status = 'new'
  and char_length(btrim(name)) >= 2
  and char_length(btrim(phone)) >= 7
);
revoke all on public.farmers, public.admins from anon, authenticated;
grant insert (name,phone,email,district,crops,hectares,interest,consent)
  on public.farmers to anon, authenticated;
grant select, update, delete on public.farmers to authenticated;
grant select on public.admins to authenticated;
drop function if exists public.is_admin();
revoke execute on function public.fpi_has_role(text),
  public.fpi_set_farmer_status(uuid,text),
  public.fpi_set_enquiry_status(uuid,text) from public, anon;
