-- Reopening keeps automatic audit history without requiring operator prose.
DO $migration$
DECLARE definition text;
BEGIN
 SELECT pg_get_functiondef('public.dg_change_production_allocation(uuid,uuid,bigint,text,jsonb)'::regprocedure) INTO definition;
 IF position('production_allocations.reason_required' in definition)=0 THEN RAISE EXCEPTION 'Unexpected allocation function version'; END IF;
 definition:=replace(definition,
 $old$IF p_operation='reopen' AND ((b.completed_at IS NULL AND NOT b.legacy_assumed_completed) OR NULLIF(btrim(p_input->>'reason'),'') IS NULL OR length(p_input->>'reason')>500) THEN RAISE EXCEPTION 'production_allocations.reason_required'; END IF;$old$,
 $new$IF p_operation='reopen' AND (b.completed_at IS NULL AND NOT b.legacy_assumed_completed) THEN RAISE EXCEPTION 'production_allocations.ineligible'; END IF;$new$);
 definition:=replace(definition,$old$CASE WHEN p_operation='reopen' THEN btrim(p_input->>'reason') ELSE NULL END$old$,
 $new$CASE WHEN p_operation='reopen' THEN 'Reopened production allocation' ELSE NULL END$new$);
 IF position('production_allocations.reason_required' in definition)>0 OR position('Reopened production allocation' in definition)=0 THEN RAISE EXCEPTION 'Reopen patch mismatch'; END IF;
 EXECUTE definition;
END $migration$;
