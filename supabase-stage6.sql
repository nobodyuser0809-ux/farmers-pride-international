-- FPI Stage 6: separate admin insert/update policies for payment settings.
begin;
drop policy if exists "admins manage payment methods" on public.payment_settings;
drop policy if exists "admins insert payment methods" on public.payment_settings;
drop policy if exists "admins update payment methods" on public.payment_settings;
create policy "admins insert payment methods" on public.payment_settings
for insert to authenticated with check (public.fpi_has_role('admin'));
create policy "admins update payment methods" on public.payment_settings
for update to authenticated using (public.fpi_has_role('admin')) with check (public.fpi_has_role('admin'));
commit;
