-- Additive opt-in wrapper. Existing RPCs, tables, policies and records are unchanged.
-- Prepare/test locally only; hosted application requires explicit authorization.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- Refuse an unexpected target rather than replacing or weakening its old contracts.
DO $preflight$
DECLARE
  signature text;
  definition text;
BEGIN
  FOREACH signature IN ARRAY ARRAY[
    'public.dg_update_native_job(uuid,bigint,jsonb,jsonb)',
    'public.dg_update_native_door_labels(uuid,uuid,jsonb)',
    'public.dg_get_native_job(uuid,boolean)'
  ] LOOP
    IF pg_catalog.to_regprocedure(signature) IS NULL THEN RAISE EXCEPTION 'atomic_save.missing_dependency'; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_proc p WHERE p.oid=pg_catalog.to_regprocedure(signature)
      AND p.prosecdef AND pg_catalog.pg_get_userbyid(p.proowner)='postgres'
      AND p.proconfig=ARRAY['search_path=""'])
    THEN RAISE EXCEPTION 'atomic_save.unexpected_security_contract'; END IF;
    definition := pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure(signature));
    IF pg_catalog.strpos(definition,'dg_require_business_access')=0
      OR pg_catalog.strpos(definition,'native_job.permission_required')=0
    THEN RAISE EXCEPTION 'atomic_save.unexpected_access_contract'; END IF;
    IF signature LIKE '%dg_update_native_job(%' AND
      (pg_catalog.strpos(definition,'FOR UPDATE')=0 OR pg_catalog.strpos(definition,'native_job.stale_revision')=0
       OR pg_catalog.strpos(definition,'labelIndividualDoorIds')=0 OR pg_catalog.strpos(definition,'labelSlabSku')=0)
    THEN RAISE EXCEPTION 'atomic_save.unexpected_revision_or_label_contract'; END IF;
    IF signature LIKE '%dg_update_native_door_labels(%' AND
      (pg_catalog.strpos(definition,'FOR UPDATE')=0 OR pg_catalog.strpos(definition,'native_job.stale_labels')=0)
    THEN RAISE EXCEPTION 'atomic_save.unexpected_compare_and_set_contract'; END IF;
  END LOOP;
END;
$preflight$;

CREATE FUNCTION public.dg_update_native_job_with_labels(
  p_internal_job_id uuid,
  p_expected_revision bigint,
  p_header jsonb,
  p_lines jsonb,
  p_label_changes jsonb
) RETURNS jsonb
LANGUAGE plpgsql SECURITY INVOKER SET search_path = ''
AS $function$
DECLARE
  change jsonb;
BEGIN
  -- Validate structure before writes; the delegated RPCs retain authentication,
  -- business access, Jobs Use, archive, revision, payload and compare-and-set checks.
  IF p_label_changes IS NULL OR pg_catalog.jsonb_typeof(p_label_changes) <> 'array'
    OR p_lines IS NULL OR pg_catalog.jsonb_typeof(p_lines) <> 'array'
  THEN RAISE EXCEPTION 'native_job.validation_failed'; END IF;
  IF pg_catalog.jsonb_array_length(p_label_changes) > 500
  THEN RAISE EXCEPTION 'native_job.validation_failed'; END IF;
  FOR change IN SELECT value FROM pg_catalog.jsonb_array_elements(p_label_changes) LOOP
    IF pg_catalog.jsonb_typeof(change) <> 'object'
      OR NOT (change ? 'lineId' AND change ? 'changes')
      OR pg_catalog.jsonb_typeof(change->'lineId') <> 'string'
      OR pg_catalog.jsonb_typeof(change->'changes') <> 'object'
      OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_object_keys(change) AS k WHERE k NOT IN ('lineId','changes'))
      OR NOT EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line WHERE line->>'line_id' = change->>'lineId')
    THEN RAISE EXCEPTION 'native_job.validation_failed'; END IF;
  END LOOP;
  IF (SELECT count(*) FROM pg_catalog.jsonb_array_elements(p_label_changes)) <>
    (SELECT count(DISTINCT value->>'lineId') FROM pg_catalog.jsonb_array_elements(p_label_changes))
  THEN RAISE EXCEPTION 'native_job.validation_failed'; END IF;

  -- The first RPC locks active profile -> job -> lines and verifies the expected
  -- job revision. Its existing label-preservation contract remains authoritative.
  PERFORM public.dg_update_native_job(p_internal_job_id,p_expected_revision,p_header,p_lines);
  FOR change IN SELECT value FROM pg_catalog.jsonb_array_elements(p_label_changes) LOOP
    PERFORM public.dg_update_native_door_labels(p_internal_job_id,(change->>'lineId')::uuid,change->'changes');
  END LOOP;
  -- No exception handler: any validation/conflict/failure rolls back the entire
  -- statement, including delegated job/line updates and transactional triggers.
  RETURN public.dg_get_native_job(p_internal_job_id,false);
END;
$function$;
ALTER FUNCTION public.dg_update_native_job_with_labels(uuid,bigint,jsonb,jsonb,jsonb) OWNER TO postgres;
REVOKE ALL ON FUNCTION public.dg_update_native_job_with_labels(uuid,bigint,jsonb,jsonb,jsonb) FROM PUBLIC, anon, service_role;
GRANT EXECUTE ON FUNCTION public.dg_update_native_job_with_labels(uuid,bigint,jsonb,jsonb,jsonb) TO authenticated;
COMMIT;
