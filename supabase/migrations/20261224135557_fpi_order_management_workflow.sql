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
    'admin_note',nullif(btrim(admin_note),''),
    'order_updated_at',now(),'order_updated_by',auth.uid()
  ) where id=record_id and kind='product' and extra ? 'order_reference';
  if not found then raise exception 'Customer order not found'; end if;
end;
$$;
revoke all on function private.fpi_update_order_management(uuid,text,text,text,text,text) from public;
grant execute on function private.fpi_update_order_management(uuid,text,text,text,text,text) to authenticated;
create or replace function public.fpi_update_order_management(
  record_id uuid, order_stage text, payment_stage text, delivery_stage text,
  tracking_reference text default null, admin_note text default null
)
returns void language sql set search_path = ''
as $$ select private.fpi_update_order_management(record_id,order_stage,payment_stage,delivery_stage,tracking_reference,admin_note); $$;
revoke all on function public.fpi_update_order_management(uuid,text,text,text,text,text) from public, anon;
grant execute on function public.fpi_update_order_management(uuid,text,text,text,text,text) to authenticated;
