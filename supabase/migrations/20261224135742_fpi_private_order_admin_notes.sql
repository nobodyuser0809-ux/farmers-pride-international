create table if not exists private.fpi_order_admin_notes (
  enquiry_id uuid primary key references public.enquiries(id) on delete cascade,
  admin_note text not null default '',
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);
revoke all on table private.fpi_order_admin_notes from public, anon, authenticated;
create or replace function private.fpi_update_order_management(
  record_id uuid, order_stage text, payment_stage text, delivery_stage text,
  tracking_reference text default null, admin_note text default null
)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  if not private.fpi_has_role('staff') then raise exception 'Not authorized'; end if;
  if order_stage not in ('new','processing','payment_verification','confirmed','ready_for_dispatch','dispatched','delivered','cancelled') then raise exception 'Invalid order stage'; end if;
  if payment_stage not in ('pending','submitted','verified','rejected','refunded') then raise exception 'Invalid payment stage'; end if;
  if delivery_stage not in ('pending','preparing','dispatched','in_transit','delivered','failed','not_required') then raise exception 'Invalid delivery stage'; end if;
  if char_length(coalesce(tracking_reference,'')) > 120 then raise exception 'Tracking reference is too long'; end if;
  if char_length(coalesce(admin_note,'')) > 500 then raise exception 'Admin note is too long'; end if;
  update public.enquiries set extra = extra || jsonb_build_object(
    'order_stage',order_stage,'payment_stage',payment_stage,'delivery_stage',delivery_stage,
    'tracking_reference',nullif(btrim(tracking_reference),''),
    'order_updated_at',now()
  ) where id=record_id and kind='product' and extra ? 'order_reference';
  if not found then raise exception 'Customer order not found'; end if;
  if nullif(btrim(admin_note),'') is null then
    delete from private.fpi_order_admin_notes where enquiry_id=record_id;
  else
    insert into private.fpi_order_admin_notes(enquiry_id,admin_note,updated_at,updated_by)
    values(record_id,btrim(admin_note),now(),auth.uid())
    on conflict(enquiry_id) do update set admin_note=excluded.admin_note,updated_at=excluded.updated_at,updated_by=excluded.updated_by;
  end if;
end;
$$;
create or replace function private.fpi_get_order_admin_notes()
returns table(enquiry_id uuid,admin_note text,updated_at timestamptz)
language plpgsql security definer set search_path = ''
as $$
begin
  if not private.fpi_has_role('staff') then raise exception 'Not authorized'; end if;
  return query select n.enquiry_id,n.admin_note,n.updated_at
  from private.fpi_order_admin_notes n
  join public.enquiries e on e.id=n.enquiry_id
  where e.kind='product' and e.extra ? 'order_reference';
end;
$$;
revoke all on function private.fpi_get_order_admin_notes() from public;
grant execute on function private.fpi_get_order_admin_notes() to authenticated;
create or replace function public.fpi_get_order_admin_notes()
returns table(enquiry_id uuid,admin_note text,updated_at timestamptz)
language sql set search_path = ''
as $$ select * from private.fpi_get_order_admin_notes(); $$;
revoke all on function public.fpi_get_order_admin_notes() from public,anon;
grant execute on function public.fpi_get_order_admin_notes() to authenticated;
