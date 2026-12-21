-- Stage 9: customer order tracking and staff progress statuses.
-- Customers can read only product order requests carrying their own Auth user ID.
create policy "customers read their own order requests"
on public.enquiries
for select
to authenticated
using (
  kind = 'product'
  and extra ->> 'customer_user_id' = (select auth.uid())::text
);

create index if not exists enquiries_customer_order_user_idx
on public.enquiries ((extra ->> 'customer_user_id'))
where kind = 'product';

-- Keep the existing staff-only authorization check while allowing the
-- additional customer-visible order progress states.
create or replace function private.fpi_set_enquiry_status(record_id uuid, new_status text)
returns void
language plpgsql
security definer
set search_path to ''
as $function$
begin
  if not private.fpi_has_role('staff') then
    raise exception 'Not authorized';
  end if;
  if new_status not in ('new','contacted','processing','ready','completed','closed') then
    raise exception 'Invalid status';
  end if;
  update public.enquiries set status = new_status where id = record_id;
  if not found then
    raise exception 'Record not found';
  end if;
end;
$function$;

-- Prevent a signed-in customer from attaching an order to another account.
-- Anonymous/guest submissions may omit the account ID, but cannot claim one.
create policy "order requests cannot claim another customer account"
on public.enquiries
as restrictive
for insert
to anon, authenticated
with check (
  case
    when (select auth.uid()) is null
      then extra ->> 'customer_user_id' is null
    else extra ->> 'customer_user_id' is null
      or extra ->> 'customer_user_id' = (select auth.uid())::text
  end
);
