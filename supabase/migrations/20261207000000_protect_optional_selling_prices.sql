-- PREPARED ONLY. Existing JSON storage; no tables, columns or customer-row updates.
-- Apply only after separate hosted approval. Keep this protection on app rollback.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
DO $patch$
DECLARE definition text; anchor text; signature text;
BEGIN
  FOREACH signature IN ARRAY ARRAY['public.dg_update_native_job(uuid,bigint,jsonb,jsonb)','public.dg_create_native_job(uuid,text,text,text,jsonb,jsonb)'] LOOP
    IF pg_catalog.to_regprocedure(signature) IS NULL OR NOT EXISTS(
      SELECT 1 FROM pg_catalog.pg_proc WHERE oid=pg_catalog.to_regprocedure(signature)
      AND prosecdef AND pg_catalog.pg_get_userbyid(proowner)='postgres' AND proconfig=ARRAY['search_path=""'])
    THEN RAISE EXCEPTION 'selling_price.unexpected_security_contract'; END IF;
  END LOOP;
  definition:=pg_catalog.pg_get_functiondef('public.dg_update_native_job(uuid,bigint,jsonb,jsonb)'::regprocedure);
  IF strpos(definition,'native_job.stale_revision')=0 OR strpos(definition,'FOR UPDATE')=0
    OR strpos(definition,'dg_require_business_access')=0 OR strpos(definition,'labelSlabSku')=0
    OR strpos(definition,'sellingPriceChange')>0
  THEN RAISE EXCEPTION 'selling_price.unexpected_update_contract'; END IF;
  anchor:=$anchor$  v_sales_order := NULLIF(pg_catalog.btrim(p_header->>'biztrack_sales_order'),'');$anchor$;
  IF (length(definition)-length(replace(definition,anchor,'')))<>length(anchor)
  THEN RAISE EXCEPTION 'selling_price.unexpected_update_anchor'; END IF;
  definition:=replace(definition,anchor,$guard$
  -- Existing authentication/profile/job locks and expected revision have run.
  -- Lock all existing lines before reading price baselines, following parent->line order.
  DECLARE item jsonb; calc jsonb; change jsonb; old_line public.dg_native_job_lines%ROWTYPE;
    current_price jsonb; next_price jsonb; prepared jsonb:='[]'::jsonb; price_group record;
    needed bigint; added bigint;
  BEGIN
    PERFORM 1 FROM public.dg_native_job_lines WHERE internal_job_id=p_internal_job_id ORDER BY line_id FOR UPDATE;
    -- An omitted priced line could be a legacy removal/consolidation. Fail closed.
    IF EXISTS(SELECT 1 FROM public.dg_native_job_lines l WHERE l.internal_job_id=p_internal_job_id
      AND l.line_status='Active' AND l.glass_calc->>'sellingPrice' IS NOT NULL
      AND NOT EXISTS(SELECT 1 FROM jsonb_array_elements(p_lines) x WHERE x->>'line_id'=l.line_id::text))
    THEN RAISE EXCEPTION 'selling_price.price_aware_edit_required'; END IF;
    FOR item IN SELECT value FROM jsonb_array_elements(p_lines) LOOP
      calc:=COALESCE(NULLIF(item->'glass_calc','null'::jsonb),'{}'::jsonb);
      SELECT * INTO old_line FROM public.dg_native_job_lines WHERE internal_job_id=p_internal_job_id AND line_id=NULLIF(item->>'line_id','')::uuid;
      current_price:=COALESCE(old_line.glass_calc->'sellingPrice','null'::jsonb);
      change:=calc->'sellingPriceChange';
      IF change IS NOT NULL THEN
        IF jsonb_typeof(change)<>'object' OR NOT(change ? 'expected' AND change ? 'value')
          OR EXISTS(SELECT 1 FROM jsonb_object_keys(change) k WHERE k NOT IN('expected','value'))
          OR (change->'expected'<>'null'::jsonb AND (jsonb_typeof(change->'expected')<>'string' OR (change->>'expected') !~ '^(0|[1-9][0-9]{0,6})\.[0-9]{2}$'))
          OR (change->'value'<>'null'::jsonb AND (jsonb_typeof(change->'value')<>'string' OR (change->>'value') !~ '^(0|[1-9][0-9]{0,6})\.[0-9]{2}$'))
        THEN RAISE EXCEPTION 'selling_price.invalid_price'; END IF;
        IF change->'expected' IS DISTINCT FROM current_price THEN RAISE EXCEPTION 'selling_price.stale_price'; END IF;
        next_price:=change->'value';
      ELSE
        -- Old clients can edit ordinary details but cannot redistribute priced units.
        IF current_price<>'null'::jsonb AND
          (COALESCE((item->>'qty')::integer,1) IS DISTINCT FROM old_line.qty
           OR COALESCE(item->>'line_status','Active') IS DISTINCT FROM old_line.line_status)
        THEN RAISE EXCEPTION 'selling_price.price_aware_edit_required'; END IF;
        IF calc->>'sellingPrice' IS NOT NULL AND calc->'sellingPrice' IS DISTINCT FROM current_price
        THEN RAISE EXCEPTION 'selling_price.explicit_change_required'; END IF;
        next_price:=current_price;
      END IF;
      calc:=calc-'sellingPriceChange'-'sellingPrice';
      IF next_price<>'null'::jsonb THEN calc:=calc||jsonb_build_object('sellingPrice',next_price); END IF;
      prepared:=prepared||jsonb_build_array(jsonb_set(item,'{glass_calc}',COALESCE(NULLIF(calc,'{}'::jsonb),'null'::jsonb)));
    END LOOP;
    -- A merged tombstone must have a receiving quantity increase at the SAME price.
    -- Include the unpriced group: unpriced copies cannot silently become priced.
    FOR price_group IN
      SELECT x->'glass_calc'->>'sellingPrice' AS price, sum(l.qty)::bigint AS units
      FROM jsonb_array_elements(prepared) x JOIN public.dg_native_job_lines l ON l.line_id::text=x->>'line_id' AND l.internal_job_id=p_internal_job_id
      WHERE l.line_status='Active' AND x->>'line_status'='Merged'
      GROUP BY x->'glass_calc'->>'sellingPrice'
    LOOP
      needed:=price_group.units;
      SELECT COALESCE(sum(GREATEST(COALESCE((x->>'qty')::integer,1)-COALESCE(l.qty,0),0)),0) INTO added
      FROM jsonb_array_elements(prepared) x LEFT JOIN public.dg_native_job_lines l ON l.line_id::text=x->>'line_id' AND l.internal_job_id=p_internal_job_id
      WHERE COALESCE(x->>'line_status','Active')='Active'
        AND (x->'glass_calc'->>'sellingPrice') IS NOT DISTINCT FROM price_group.price;
      IF needed>added AND (price_group.price IS NOT NULL OR EXISTS(SELECT 1 FROM public.dg_native_job_lines WHERE internal_job_id=p_internal_job_id AND glass_calc->>'sellingPrice' IS NOT NULL))
      THEN RAISE EXCEPTION 'selling_price.incompatible_merge'; END IF;
    END LOOP;
    p_lines:=prepared;
  END;
$guard$||anchor);
  EXECUTE definition;

  definition:=pg_catalog.pg_get_functiondef('public.dg_create_native_job(uuid,text,text,text,jsonb,jsonb)'::regprocedure);
  anchor:='  IF p_command_id IS NULL';
  IF strpos(definition,'dg_require_business_access')=0 OR strpos(definition,'sellingPriceChange')>0
    OR (length(definition)-length(replace(definition,anchor,'')))<>length(anchor)
  THEN RAISE EXCEPTION 'selling_price.unexpected_create_contract'; END IF;
  EXECUTE replace(definition,anchor,$guard$
  IF EXISTS(SELECT 1 FROM jsonb_array_elements(p_lines) x WHERE
    x->'glass_calc' ? 'sellingPriceChange' OR
    (x->'glass_calc'->'sellingPrice' IS NOT NULL AND x->'glass_calc'->'sellingPrice'<>'null'::jsonb
      AND (jsonb_typeof(x->'glass_calc'->'sellingPrice')<>'string' OR (x->'glass_calc'->>'sellingPrice') !~ '^(0|[1-9][0-9]{0,6})\.[0-9]{2}$')))
  THEN RAISE EXCEPTION 'selling_price.invalid_price'; END IF;
$guard$||anchor);
END;
$patch$;

-- A new application must establish capability before sending any price payload.
CREATE FUNCTION public.dg_selling_price_contract() RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
  PERFORM public.dg_require_business_access();
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'native_job.authentication_required'; END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_profiles WHERE user_id=auth.uid() AND active=true)
  THEN RAISE EXCEPTION 'native_job.active_profile_required'; END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=auth.uid() AND permission_key='jobs' AND access_level='use')
  THEN RAISE EXCEPTION 'native_job.permission_required'; END IF;
  RETURN 1;
END; $$;
ALTER FUNCTION public.dg_selling_price_contract() OWNER TO postgres;
REVOKE ALL ON FUNCTION public.dg_selling_price_contract() FROM PUBLIC,anon,service_role;
GRANT EXECUTE ON FUNCTION public.dg_selling_price_contract() TO authenticated;
-- CREATE OR REPLACE preserves existing owners, ACLs, authentication, revision and CAS guards.
COMMIT;
