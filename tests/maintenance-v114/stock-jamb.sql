BEGIN;
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',true);
DO $test$ DECLARE result jsonb; loaded jsonb; BEGIN
 result:=public.dg_create_native_job(extensions.gen_random_uuid(),'native',NULL,NULL,'{"customer":"TEST v114 Stock jamb","lifecycle_stage":"Confirmed Job","salesperson":"TEST Editor A","shop_hours":0.25,"shop_hours_source":"Estimated","po_numbers":[],"production_model":{"calculated":0.25}}','[{"line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"2''6\"","height":"6''8\"","qty":1,"door_type":"TEST stock jamb","jamb_width":"4-13/16\""}]');
 loaded:=public.dg_get_native_job((result->'job'->>'internal_job_id')::uuid,false);
 IF loaded->'lines'->0->>'jamb_width'<>'4-13/16"' THEN RAISE EXCEPTION 'v114.stock_jamb_not_preserved';END IF;
END;$test$;
ROLLBACK;
SELECT 'v114 4-13/16 stock jamb persisted and reopened: PASS' result;
