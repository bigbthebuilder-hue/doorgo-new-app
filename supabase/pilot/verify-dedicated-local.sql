-- Disposable local database only. Run after enrolling the synthetic first Admin.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','aa000000-0000-4000-8000-000000000099',true);
DO $denial$
BEGIN
  PERFORM dg_blank_pilot.dg_load_order_number_format();
  RAISE EXCEPTION 'unassigned account unexpectedly had access';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END
$denial$;
SELECT set_config('request.jwt.claim.sub','aa000000-0000-4000-8000-000000000001',true);
DO $workflow$
DECLARE
  command uuid := gen_random_uuid();
  header jsonb := '{"customer":"Local numbering fixture","lifecycle_stage":"Confirmed Job","shop_hours":0.25,"shop_hours_source":"Estimated","po_numbers":[],"production_model":{"calculated":0.25}}';
  lines jsonb := '[{"line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"2''6\"","height":"6''8\"","qty":1,"door_type":"Local Test Door","jamb_width":"4-9/16\""}]';
  created jsonb;
  replay jsonb;
  entered jsonb;
  prefixed jsonb;
  reopened jsonb;
BEGIN
  IF dg_blank_pilot.dg_load_order_number_format() <> 'prefixed' THEN RAISE EXCEPTION 'default format'; END IF;
  PERFORM dg_blank_pilot.dg_save_work_order_business_name('LOCAL SYNTHETIC SHOP');
  IF dg_blank_pilot.dg_load_work_order_business_name() <> 'LOCAL SYNTHETIC SHOP' THEN RAISE EXCEPTION 'business name'; END IF;
  PERFORM dg_blank_pilot.dg_save_order_number_format('simple');
  created := dg_blank_pilot.dg_create_native_job(command,'native',NULL,NULL,header,lines);
  replay := dg_blank_pilot.dg_create_native_job(command,'native',NULL,NULL,header,lines);
  IF created->'job'->>'visible_identifier' IS DISTINCT FROM '1'
    OR replay->'job'->>'internal_job_id' IS DISTINCT FROM created->'job'->>'internal_job_id'
    OR replay->>'idempotent_replay' IS DISTINCT FROM 'true' THEN RAISE EXCEPTION 'number or replay'; END IF;
  entered := dg_blank_pilot.dg_create_native_job(gen_random_uuid(),'native',NULL,NULL,header || '{"biztrack_sales_order":"1"}',lines);
  IF entered->'job'->>'visible_identifier_kind' IS DISTINCT FROM 'biztrack_sales_order'
    OR entered->'job'->>'visible_identifier' IS DISTINCT FROM '1'
    OR entered->'job'->>'door_go_reference' IS DISTINCT FROM '2' THEN RAISE EXCEPTION 'overlapping external order'; END IF;
  PERFORM dg_blank_pilot.dg_save_order_number_format('prefixed');
  prefixed := dg_blank_pilot.dg_create_native_job(gen_random_uuid(),'native',NULL,NULL,header || '{"biztrack_sales_order":"ERP-007/A"}',lines);
  reopened := dg_blank_pilot.dg_get_native_job((created->'job'->>'internal_job_id')::uuid,false);
  IF prefixed->'job'->>'door_go_reference' IS DISTINCT FROM 'DG-000003'
    OR prefixed->'job'->>'visible_identifier' IS DISTINCT FROM 'ERP-007/A'
    OR reopened->'job'->>'visible_identifier' IS DISTINCT FROM '1'
    OR reopened->'lines'->0->>'jamb_width' IS DISTINCT FROM '4-9/16"' THEN RAISE EXCEPTION 'future-only format or reopen'; END IF;
END
$workflow$;
COMMIT;
SELECT 'PASS unassigned denial, Admin settings, first Job 1, retry, overlap, ERP value, future-only format and reopen' AS result;
