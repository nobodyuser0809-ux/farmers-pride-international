-- FPI Stage 7: cache auth.uid() once per query in the admins policy.
begin;
drop policy if exists "admins see own row" on public.admins;
create policy "admins see own row" on public.admins for select to authenticated using (user_id = (select auth.uid()));
commit;
