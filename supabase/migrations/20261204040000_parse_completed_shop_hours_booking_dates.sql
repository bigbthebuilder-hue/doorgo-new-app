CREATE OR REPLACE FUNCTION public.dg_preserve_completed_job_shop_hours()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
  all_complete boolean;
begin
  if old.lifecycle_stage = 'Confirmed Job' then
    select bool_and(b.completed_at is not null or coalesce(
      public.parse_production_booking_date(b.production_date) < (statement_timestamp() at time zone 'America/Vancouver')::date, false))
    into all_complete
    from public.dg_production_bookings b
    where (b.linked_internal_job_id = old.internal_job_id
      or (b.linked_internal_job_id is null and b.job_id = old.visible_identifier))
      and b.booking_kind = 'production' and b.deleted_at is null and b.cancelled_at is null;
    if all_complete then
      new.shop_hours := old.shop_hours;
      new.shop_hours_source := old.shop_hours_source;
    end if;
  end if;
  return new;
end;
$function$;
