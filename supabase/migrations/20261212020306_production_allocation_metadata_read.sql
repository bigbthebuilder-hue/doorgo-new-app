-- Bounded trusted server projection. Does not grant access to native-job tables.
BEGIN;
CREATE FUNCTION public.dg_read_production_job_metadata(p_job_ids uuid[],p_include_lines boolean DEFAULT false)
RETURNS TABLE(internal_job_id uuid,revision bigint,shop_hours numeric,production_calculated_hours numeric,production_adjustment numeric,production_rate_revision bigint,lines jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $function$
BEGIN
 IF COALESCE(cardinality(p_job_ids),0) NOT BETWEEN 1 AND 100
    OR array_position(p_job_ids,NULL) IS NOT NULL
    OR (p_include_lines IS TRUE AND cardinality(p_job_ids)<>1)
 THEN RAISE EXCEPTION 'production_hours.invalid_metadata_request' USING ERRCODE='22023'; END IF;
 RETURN QUERY SELECT j.internal_job_id,j.revision::bigint,j.shop_hours::numeric,
 j.production_calculated_hours::numeric,j.production_adjustment::numeric,j.production_rate_revision::bigint,
 CASE WHEN p_include_lines IS TRUE THEN COALESCE((SELECT jsonb_agg(to_jsonb(l) ORDER BY l.line_index,l.line_id)
 FROM public.dg_native_job_lines l WHERE l.internal_job_id=j.internal_job_id),'[]'::jsonb) ELSE NULL::jsonb END
 FROM public.dg_native_jobs j WHERE j.internal_job_id=ANY(p_job_ids) AND j.archived_at IS NULL;
END;$function$;
REVOKE ALL ON FUNCTION public.dg_read_production_job_metadata(uuid[],boolean) FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION public.dg_read_production_job_metadata(uuid[],boolean) TO service_role;
COMMIT;
