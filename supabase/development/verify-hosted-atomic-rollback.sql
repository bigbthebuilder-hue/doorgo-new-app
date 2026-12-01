-- Trusted operator verification, only in Personal pxklvpkngpyglrgiwmwy.
-- SQL role/claim checks, not a claim of end-to-end JWT login or true parallel sessions.
-- Every fixture edit is inside this transaction and is rolled back.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
DO $target$ BEGIN
 IF current_user IS DISTINCT FROM 'postgres' OR current_setting('doorgo.setup_target',true) IS DISTINCT FROM 'pxklvpkngpyglrgiwmwy' OR NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conname='dg_user_profiles_test_accounts')
 OR (SELECT count(*) FROM public.dg_user_profiles) IS DISTINCT FROM 4
 OR (SELECT customer FROM public.dg_native_jobs WHERE internal_job_id='d0610000-0000-4000-8000-000000000001') IS DISTINCT FROM 'TEST Fictional Builder'
 THEN RAISE EXCEPTION 'test_verify.unexpected_target_or_fixture'; END IF;
END $target$;
DO $claims$ BEGIN
 PERFORM set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',true);
 PERFORM set_config('request.jwt.claim.role','authenticated',true);
END $claims$;
SET LOCAL ROLE authenticated;
DO $verify$
DECLARE
 job_id uuid := 'd0610000-0000-4000-8000-000000000001';
 line_id uuid := 'd0620000-0000-4000-8000-000000000001';
 split_id uuid := 'd0620000-0000-4000-8000-000000000002';
 header jsonb := '{"customer":"TEST Fictional Builder","lifecycle_stage":"Draft"}';
 one_line jsonb := '[{"line_id":"d0620000-0000-4000-8000-000000000001","line_index":1,"line_status":"Active","mode":"Interior","config":"D","door_type":"TEST Smooth flush","width":"30","height":"80","qty":3}]';
 split_lines jsonb := '[{"line_id":"d0620000-0000-4000-8000-000000000001","line_index":1,"line_status":"Active","mode":"Interior","config":"D","door_type":"TEST Smooth flush","width":"30","height":"80","qty":2},{"line_id":"d0620000-0000-4000-8000-000000000002","line_index":2,"line_status":"Active","mode":"Interior","config":"DD","prep":"NO","door_type":"TEST Smooth flush","width":"30","height":"80","qty":1,"glass_calc":{"labelProductCode":"TEST-PRODUCT","labelSlabSku":"TEST-SLAB","labelIndividualDoorIds":["TEST Room C"]}}]';
 base_revision bigint;
 initial_ids jsonb;
 changes jsonb;
 result jsonb;
 prior jsonb;
 failed boolean;
BEGIN
 result := public.dg_get_native_job(job_id,false);
 base_revision := (result->'job'->>'revision')::bigint;
 initial_ids := result->'lines'->0->'glass_calc'->'labelIndividualDoorIds';
 IF result->'lines'->0->>'qty' IS DISTINCT FROM '2' THEN RAISE EXCEPTION 'test_verify.initial_quantity'; END IF;
 changes := jsonb_build_array(jsonb_build_object('lineId',line_id,'changes',jsonb_build_object('individualDoorIds',jsonb_build_object('expected',initial_ids,'value','["TEST Room A","TEST Room B","TEST Room C"]'::jsonb))));
 result := public.dg_update_native_job_with_labels(job_id,base_revision,header,one_line,changes);
 IF (result->'job'->>'revision')::bigint IS DISTINCT FROM (base_revision+1) OR result->'lines'->0->>'qty' IS DISTINCT FROM '3'
 OR result->'lines'->0->'glass_calc'->'labelIndividualDoorIds' IS DISTINCT FROM '["TEST Room A","TEST Room B","TEST Room C"]'::jsonb
 OR result->'lines'->0->'glass_calc'->>'labelProductCode' IS DISTINCT FROM 'TEST-PRODUCT'
 OR result->'lines'->0->'glass_calc'->>'labelSlabSku' IS DISTINCT FROM 'TEST-SLAB'
 THEN RAISE EXCEPTION 'test_verify.atomic_increase_or_product_identity'; END IF;
 prior := result;
 -- Competing editor's stale revision is rejected, preserving the current record.
 PERFORM set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000003',true);
 failed := false;
 BEGIN
   PERFORM public.dg_update_native_job_with_labels(job_id,base_revision,header,one_line,'[]'::jsonb);
 EXCEPTION WHEN OTHERS THEN
   IF position('native_job.stale_revision' in SQLERRM)=0 THEN RAISE; END IF;
   failed := true;
 END;
 IF NOT failed OR public.dg_get_native_job(job_id,false) IS DISTINCT FROM prior THEN RAISE EXCEPTION 'test_verify.stale_revision_changed_state'; END IF;
 -- A label compare-and-set failure occurs after aggregate update; all of it rolls back.
 failed := false;
 BEGIN
   PERFORM public.dg_update_native_job_with_labels(job_id,base_revision+1,header,one_line,jsonb_build_array(jsonb_build_object('lineId',line_id,'changes',jsonb_build_object('individualDoorIds',jsonb_build_object('expected','["TEST Room A","TEST Room B"]'::jsonb,'value','["TEST Room A","TEST Room C","TEST Room B"]'::jsonb)))));
 EXCEPTION WHEN OTHERS THEN
   IF position('native_job.stale_labels' in SQLERRM)=0 THEN RAISE; END IF;
   failed := true;
 END;
 IF NOT failed OR public.dg_get_native_job(job_id,false) IS DISTINCT FROM prior THEN RAISE EXCEPTION 'test_verify.label_failure_changed_aggregate'; END IF;
 -- Existing label-only retry semantics accept the already-present desired value.
 PERFORM public.dg_update_native_door_labels(job_id,line_id,changes->0->'changes');
 IF public.dg_get_native_job(job_id,false) IS DISTINCT FROM prior THEN RAISE EXCEPTION 'test_verify.idempotent_label_retry_changed_state'; END IF;
 PERFORM set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',true);
 changes := jsonb_build_array(
   jsonb_build_object('lineId',line_id,'changes',jsonb_build_object('individualDoorIds',jsonb_build_object('expected','["TEST Room A","TEST Room B","TEST Room C"]'::jsonb,'value','["TEST Room A","TEST Room B"]'::jsonb))),
   jsonb_build_object('lineId',split_id,'changes',jsonb_build_object('doorId',jsonb_build_object('expected','NOT_CURRENT','value','TEST Split')))
 );
 failed := false;
 BEGIN
   PERFORM public.dg_update_native_job_with_labels(job_id,base_revision+1,header,split_lines,changes);
 EXCEPTION WHEN OTHERS THEN
   IF position('native_job.stale_labels' in SQLERRM)=0 THEN RAISE; END IF;
   failed := true;
 END;
 IF NOT failed OR public.dg_get_native_job(job_id,false) IS DISTINCT FROM prior THEN RAISE EXCEPTION 'test_verify.later_label_failure_left_partial_line'; END IF;
 -- The same separation succeeds with the correct label set.
 result := public.dg_update_native_job_with_labels(job_id,base_revision+1,header,split_lines,jsonb_build_array(changes->0));
 IF (result->'job'->>'revision')::bigint IS DISTINCT FROM (base_revision+2) OR jsonb_array_length(result->'lines') IS DISTINCT FROM 2
 OR result->'lines'->0->>'qty' IS DISTINCT FROM '2' OR result->'lines'->1->>'config' IS DISTINCT FROM 'DD'
 OR result->'lines'->1->'glass_calc'->'labelIndividualDoorIds' IS DISTINCT FROM '["TEST Room C"]'::jsonb
 THEN RAISE EXCEPTION 'test_verify.separation_failed'; END IF;
 -- Reducing quantity keeps the deliberately removed identifier in retained history.
 split_lines := jsonb_set(split_lines,'{0,qty}','1'::jsonb);
 changes := jsonb_build_array(jsonb_build_object('lineId',line_id,'changes',jsonb_build_object('individualDoorIds',jsonb_build_object('expected','["TEST Room A","TEST Room B"]'::jsonb,'value','["TEST Room B","TEST Room A"]'::jsonb))));
 result := public.dg_update_native_job_with_labels(job_id,base_revision+2,header,split_lines,changes);
 IF result->'lines'->0->>'qty' IS DISTINCT FROM '1' OR result->'lines'->0->'glass_calc'->'labelIndividualDoorIds' IS DISTINCT FROM '["TEST Room B","TEST Room A"]'::jsonb THEN RAISE EXCEPTION 'test_verify.identified_removal_history'; END IF;
 split_lines := jsonb_set(split_lines,'{0,width}','"32"'::jsonb);
 result := public.dg_update_native_job_with_labels(job_id,base_revision+3,header,split_lines,'[]'::jsonb);
 IF (result->'job'->>'revision')::bigint IS DISTINCT FROM (base_revision+4) OR result->'lines'->0->>'width' IS DISTINCT FROM '32'
 OR result->'lines'->0->'glass_calc'->'labelIndividualDoorIds' IS DISTINCT FROM '["TEST Room B","TEST Room A"]'::jsonb
 THEN RAISE EXCEPTION 'test_verify.configuration_edit_lost_identity'; END IF;
 prior := result;
 -- Viewer may read, but cannot write.
 PERFORM set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000004',true);
 IF public.dg_get_native_job(job_id,false) IS NULL THEN RAISE EXCEPTION 'test_verify.viewer_read'; END IF;
 failed := false;
 BEGIN
   PERFORM public.dg_update_native_job_with_labels(job_id,base_revision+4,header,split_lines,'[]'::jsonb);
 EXCEPTION WHEN OTHERS THEN
   IF position('native_job.permission_required' in SQLERRM)=0 THEN RAISE; END IF;
   failed := true;
 END;
 IF NOT failed OR public.dg_get_native_job(job_id,false) IS DISTINCT FROM prior THEN RAISE EXCEPTION 'test_verify.viewer_changed_state'; END IF;
END $verify$;
RESET ROLE;
SET LOCAL ROLE anon;
DO $anon$ BEGIN
 BEGIN
  PERFORM public.dg_update_native_job_with_labels('d0610000-0000-4000-8000-000000000001',1,'{}','[]','[]');
  RAISE EXCEPTION 'test_verify.anon_was_allowed';
 EXCEPTION WHEN insufficient_privilege THEN NULL;
 END;
END $anon$;
RESET ROLE;
DO $outsider_claim$ BEGIN
 PERFORM set_config('request.jwt.claim.sub',(SELECT id::text FROM auth.users WHERE id NOT IN ('d0600000-0000-4000-8000-000000000001','d0600000-0000-4000-8000-000000000002','d0600000-0000-4000-8000-000000000003','d0600000-0000-4000-8000-000000000004') ORDER BY id LIMIT 1),true);
END $outsider_claim$;
SET LOCAL ROLE authenticated;
DO $outsider$ BEGIN
 IF public.dg_business_eligible() THEN RAISE EXCEPTION 'test_verify.unrelated_account_enrolled'; END IF;
 BEGIN
  PERFORM public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false);
  RAISE EXCEPTION 'test_verify.unrelated_account_read';
 EXCEPTION WHEN OTHERS THEN
  IF position('business.access_required' in SQLERRM)=0 THEN RAISE; END IF;
 END;
END $outsider$;
RESET ROLE;
SELECT 'PASS: hosted SQL role execution, atomic quantity/IDs, product metadata, stale revision/CAS, full later-label rollback, separation/removal/edit and viewer/anonymous/unrelated-account denials. All edits rolled back; no JWT/parallel-session claim.' AS result;
ROLLBACK;
