-- DG-04/05. Extend existing versioned JSON rates, retaining old RPC response shape.
-- No row rewrites, new tables, columns, job saves or scheduling changes.
BEGIN;
SET LOCAL lock_timeout='5s';
DO $patch$
DECLARE d text; a text;
BEGIN
 d:=pg_get_functiondef('public.dg_load_shop_time_rates()'::regprocedure);
 a:='''rates'', rates)';
 IF (length(d)-length(replace(d,a,'')))<>length(a) THEN RAISE EXCEPTION 'shop_time.unexpected_load_contract'; END IF;
 EXECUTE replace(d,a,'''rates'', rates - ''eightFootDoor'')');
 d:=pg_get_functiondef('public.dg_publish_shop_time_rates(bigint,jsonb)'::regprocedure);
 a:='"slabOnlyMultipoint":60}';
 IF strpos(d,a)=0 OR strpos(d,'eightFootDoor')>0 THEN RAISE EXCEPTION 'shop_time.unexpected_publish_contract'; END IF;
 d:=replace(d,a,'"slabOnlyMultipoint":60,"eightFootDoor":5}');
 a:='  retain_previous_shape := not';
 IF strpos(d,a)=0 THEN RAISE EXCEPTION 'shop_time.unexpected_publish_anchor'; END IF;
 d:=replace(d,a,$guard$
  -- Omission by an older client preserves the most recent configured height rate.
  p_rates := jsonb_build_object('eightFootDoor', coalesce(
    (select rates->'eightFootDoor' from public.dg_shop_time_rate_versions
      where company_location=location_key and revision=current_revision), '5'::jsonb)) || p_rates;
  retain_previous_shape := not$guard$);
 a:='''rates'', p_rates);';
 IF strpos(d,a)=0 THEN RAISE EXCEPTION 'shop_time.unexpected_publish_return'; END IF;
 EXECUTE replace(d,a,'''rates'', p_rates - ''eightFootDoor'');');
END;$patch$;

CREATE FUNCTION public.dg_load_shop_time_rates_with_height() RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $fn$
DECLARE result jsonb; minutes jsonb; location_key text;
BEGIN
 result:=public.dg_load_shop_time_rates(); -- Existing authentication/access/location checks.
 SELECT public.dg_sales_roster_location(company_location) INTO location_key
 FROM public.dg_user_profiles WHERE user_id=auth.uid();
 SELECT rates->'eightFootDoor' INTO minutes FROM public.dg_shop_time_rate_versions
 WHERE company_location=location_key AND revision=(result->>'revision')::bigint;
 RETURN jsonb_set(result,'{rates}',(result->'rates')||jsonb_build_object('eightFootDoor',coalesce(minutes,'5'::jsonb)));
END;$fn$;
CREATE FUNCTION public.dg_publish_shop_time_rates_with_height(p_expected_revision bigint,p_rates jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $fn$
DECLARE result jsonb;
BEGIN
 IF NOT (p_rates ? 'eightFootDoor') THEN RAISE EXCEPTION 'shop_time.invalid_rates'; END IF;
 result:=public.dg_publish_shop_time_rates(p_expected_revision,p_rates);
 RETURN jsonb_set(result,'{rates}',(result->'rates')||jsonb_build_object('eightFootDoor',p_rates->'eightFootDoor'));
END;$fn$;
ALTER FUNCTION public.dg_load_shop_time_rates_with_height() OWNER TO postgres;
ALTER FUNCTION public.dg_publish_shop_time_rates_with_height(bigint,jsonb) OWNER TO postgres;
REVOKE ALL ON FUNCTION public.dg_load_shop_time_rates_with_height(),public.dg_publish_shop_time_rates_with_height(bigint,jsonb) FROM PUBLIC,anon,service_role;
GRANT EXECUTE ON FUNCTION public.dg_load_shop_time_rates_with_height(),public.dg_publish_shop_time_rates_with_height(bigint,jsonb) TO authenticated;
COMMIT;
