do $$
begin
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='enquiries') then
  alter publication supabase_realtime add table public.enquiries;
 end if;
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='farmers') then
  alter publication supabase_realtime add table public.farmers;
 end if;
end $$;
