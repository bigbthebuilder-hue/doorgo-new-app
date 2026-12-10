-- DG-03 local candidate only. Do not apply hosted until the complete allocation package is accepted.
-- Prevent completed production from becoming a new ordinary-Save obligation.
BEGIN;
SET LOCAL lock_timeout='5s';
DO $patch$
DECLARE d text; a text := 'ELSIF NEW.shop_date IS NOT NULL AND COALESCE(NEW.shop_hours,0)>0 THEN';
BEGIN
 d:=pg_get_functiondef('public.sync_native_job_calendar_obligations()'::regprocedure);
 IF (length(d)-length(replace(d,a,'')))<>length(a) THEN RAISE EXCEPTION 'allocations.unexpected_sync_contract'; END IF;
 -- Constrain the creation branch only; leave fulfillment synchronization and DG-02 guards intact.
 EXECUTE replace(d,a,$guard$ELSIF NEW.shop_date IS NOT NULL AND COALESCE(NEW.shop_hours,0)>0
   AND NOT EXISTS(SELECT 1 FROM public.dg_production_bookings history
     WHERE (history.linked_internal_job_id=NEW.internal_job_id
       OR (history.linked_internal_job_id IS NULL AND history.job_id=NEW.visible_identifier))
       AND history.booking_kind='production' AND history.completed_at IS NOT NULL
       AND history.deleted_at IS NULL AND history.cancelled_at IS NULL)
   THEN$guard$);
END;$patch$;
COMMIT;
