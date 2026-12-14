-- Local tested predecessor restoration. Compare hosted definitions before any future authorized use.
BEGIN;
DO $$BEGIN IF EXISTS(SELECT 1 FROM public.dg_native_jobs WHERE production_calculated_hours IS NOT NULL) OR EXISTS(SELECT 1 FROM public.dg_production_hour_events) THEN RAISE EXCEPTION 'production_hours.rollback_requires_schema_retention';END IF;END;$$;
DROP TRIGGER dg_audit_production_hours ON public.dg_native_jobs;
DROP TRIGGER dg_check_job_production_balance ON public.dg_native_jobs;
DROP TRIGGER dg_check_production_balance ON public.dg_production_bookings;
DROP FUNCTION public.dg_update_native_job(uuid,bigint,jsonb,jsonb);
ALTER FUNCTION public.dg_update_native_job_before_hour_model(uuid,bigint,jsonb,jsonb) RENAME TO dg_update_native_job;
DROP FUNCTION public.dg_create_native_job(uuid,text,text,text,jsonb,jsonb);
ALTER FUNCTION public.dg_create_native_job_before_hour_model(uuid,text,text,text,jsonb,jsonb) RENAME TO dg_create_native_job;
DROP FUNCTION public.dg_create_transferred_native_job(uuid,jsonb,jsonb,jsonb);
ALTER FUNCTION public.dg_create_transferred_native_job_before_hour_model(uuid,jsonb,jsonb,jsonb) RENAME TO dg_create_transferred_native_job;
CREATE OR REPLACE FUNCTION public.create_production_flow_checkpoint(p_checkpoint_id uuid, p_production_date date, p_opening_carry_hours numeric, p_calculated_opening_carry_snapshot numeric DEFAULT NULL::numeric, p_calculation_version text DEFAULT NULL::text, p_note text DEFAULT NULL::text)
 RETURNS dg_production_flow_checkpoints
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_today date := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
  v_note text := NULLIF(pg_catalog.btrim(p_note), '');
  v_version text := NULLIF(pg_catalog.btrim(p_calculation_version), '');
  v_existing public.dg_production_flow_checkpoints%ROWTYPE;
  v_latest public.dg_production_flow_checkpoints%ROWTYPE;
  v_prior public.dg_production_flow_checkpoints%ROWTYPE;
  v_result public.dg_production_flow_checkpoints%ROWTYPE;
  v_series_count bigint;
  v_row_count bigint;
  v_min_revision integer;
  v_max_revision integer;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.authentication_required'; END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles AS p WHERE p.user_id = v_actor;
  IF NOT FOUND OR NOT v_profile.active THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS p WHERE p.user_id = v_actor AND p.permission_key = 'production_checkpoints' AND p.access_level = 'use') THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint.permission_required';
  END IF;
  IF p_checkpoint_id IS NULL OR p_production_date IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.invalid_request'; END IF;
  IF p_production_date > v_today THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.future_date_not_allowed'; END IF;
  IF p_opening_carry_hours IS NULL OR p_opening_carry_hours < 0 OR p_opening_carry_hours > 99999999.99
    OR p_calculated_opening_carry_snapshot < 0 OR p_calculated_opening_carry_snapshot > 99999999.99
  THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.invalid_carry_value'; END IF;
  IF p_opening_carry_hours <> pg_catalog.trunc(p_opening_carry_hours, 2) OR (p_calculated_opening_carry_snapshot IS NOT NULL AND p_calculated_opening_carry_snapshot <> pg_catalog.trunc(p_calculated_opening_carry_snapshot, 2)) THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint.too_many_decimal_places';
  END IF;
  IF pg_catalog.length(v_note) > 500 OR pg_catalog.length(v_version) > 500 THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.note_too_long'; END IF;

  -- Lock every command UUID globally before its date; collisions only serialize unrelated work.
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint_command:' || p_checkpoint_id::text, 0));
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint:' || p_production_date::text, 0));

  SELECT * INTO v_existing FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = p_checkpoint_id;
  IF FOUND THEN
    IF v_existing.recorded_by_user_id IS DISTINCT FROM v_actor
      OR v_existing.production_date IS DISTINCT FROM p_production_date
      OR v_existing.opening_carry_hours IS DISTINCT FROM p_opening_carry_hours
      OR v_existing.calculated_opening_carry_snapshot IS DISTINCT FROM p_calculated_opening_carry_snapshot
      OR v_existing.adjustment_hours_snapshot IS DISTINCT FROM (
        CASE
          WHEN p_calculated_opening_carry_snapshot IS NULL THEN NULL
          ELSE p_opening_carry_hours - p_calculated_opening_carry_snapshot
        END
      )
      OR v_existing.calculation_version IS DISTINCT FROM v_version
      OR v_existing.note IS DISTINCT FROM v_note
      OR v_existing.confirmed_at IS NULL
    THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.command_uuid_collision'; END IF;
    IF v_existing.revision_number > 1 THEN
      SELECT * INTO v_prior FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = v_existing.supersedes_checkpoint_id;
      IF NOT FOUND OR v_prior.confirmed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.command_uuid_collision'; END IF;
    END IF;
    RETURN v_existing;
  END IF;

  SELECT count(DISTINCT c.checkpoint_series_id), count(*), min(c.revision_number), max(c.revision_number)
    INTO v_series_count, v_row_count, v_min_revision, v_max_revision
    FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date;
  IF v_row_count = 0 THEN
    INSERT INTO public.dg_production_flow_checkpoints (
      checkpoint_id, checkpoint_series_id, production_date, opening_carry_hours, checkpoint_status,
      revision_number, calculated_opening_carry_snapshot, adjustment_hours_snapshot, calculation_version,
      note, recorded_by_user_id, actor_type, confirmed_at, confirmed_by_user_id, source_system
    ) VALUES (
      p_checkpoint_id, extensions.gen_random_uuid(), p_production_date, p_opening_carry_hours, 'confirmed', 1,
      p_calculated_opening_carry_snapshot,
      CASE WHEN p_calculated_opening_carry_snapshot IS NULL THEN NULL ELSE p_opening_carry_hours - p_calculated_opening_carry_snapshot END,
      v_version, v_note, v_actor, 'office_user', pg_catalog.clock_timestamp(), v_actor, 'doorgo_office'
    ) RETURNING * INTO v_result;
    RETURN v_result;
  END IF;
  IF v_series_count <> 1 OR v_min_revision <> 1 OR v_row_count <> v_max_revision THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  IF EXISTS (SELECT 1 FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date AND c.checkpoint_status = 'confirmed') THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint.already_confirmed';
  END IF;
  SELECT * INTO v_latest FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date ORDER BY c.revision_number DESC LIMIT 1 FOR UPDATE;
  IF v_latest.checkpoint_status <> 'voided' OR v_latest.superseded_by_checkpoint_id IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  UPDATE public.dg_production_flow_checkpoints AS c SET checkpoint_status = 'superseded', superseded_by_checkpoint_id = p_checkpoint_id WHERE c.checkpoint_id = v_latest.checkpoint_id;
  INSERT INTO public.dg_production_flow_checkpoints (
    checkpoint_id, checkpoint_series_id, production_date, opening_carry_hours, checkpoint_status, revision_number,
    supersedes_checkpoint_id, calculated_opening_carry_snapshot, adjustment_hours_snapshot, calculation_version,
    note, recorded_by_user_id, actor_type, confirmed_at, confirmed_by_user_id, source_system
  ) VALUES (
    p_checkpoint_id, v_latest.checkpoint_series_id, p_production_date, p_opening_carry_hours, 'confirmed', v_latest.revision_number + 1,
    v_latest.checkpoint_id, p_calculated_opening_carry_snapshot,
    CASE WHEN p_calculated_opening_carry_snapshot IS NULL THEN NULL ELSE p_opening_carry_hours - p_calculated_opening_carry_snapshot END,
    v_version, v_note, v_actor, 'office_user', pg_catalog.clock_timestamp(), v_actor, 'doorgo_office'
  ) RETURNING * INTO v_result;
  RETURN v_result;
END;
END;
$function$;
REVOKE ALL ON FUNCTION create_production_flow_checkpoint(uuid,date,numeric,numeric,text,text) FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION create_production_flow_checkpoint(uuid,date,numeric,numeric,text,text) TO postgres;
GRANT EXECUTE ON FUNCTION create_production_flow_checkpoint(uuid,date,numeric,numeric,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION create_production_flow_checkpoint(uuid,date,numeric,numeric,text,text) TO service_role;
CREATE OR REPLACE FUNCTION public.dg_create_native_job(p_command_id uuid, p_origin text, p_legacy_job_id text, p_legacy_identifier_kind text, p_header jsonb, p_lines jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_origin text := NULLIF(pg_catalog.btrim(p_origin), '');
  v_legacy_job_id text := NULLIF(pg_catalog.btrim(p_legacy_job_id), '');
  v_legacy_kind text := NULLIF(pg_catalog.btrim(p_legacy_identifier_kind), '');
  v_sales_order text;
  v_dg_reference text;
  v_visible_identifier text;
  v_visible_kind text;
  v_job_id uuid := extensions.gen_random_uuid();
  v_fingerprint text;
  v_receipt public.dg_native_job_create_commands%ROWTYPE;
  v_candidate bigint;
  v_now timestamptz := pg_catalog.clock_timestamp();
  v_line jsonb;
  v_line_id uuid;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.authentication_required';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor AND profile.active = true
    FOR UPDATE
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.active_profile_required';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_permissions AS permission
    WHERE permission.user_id = v_actor
      AND permission.permission_key = 'jobs'
      AND permission.access_level = 'use'
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.permission_required';
  END IF;

  IF EXISTS(SELECT 1 FROM jsonb_array_elements(p_lines) x WHERE
    x->'glass_calc' ? 'sellingPriceChange' OR
    (x->'glass_calc'->'sellingPrice' IS NOT NULL AND x->'glass_calc'->'sellingPrice'<>'null'::jsonb
      AND (jsonb_typeof(x->'glass_calc'->'sellingPrice')<>'string' OR (x->'glass_calc'->>'sellingPrice') !~ '^(0|[1-9][0-9]{0,6})\.[0-9]{2}$')))
  THEN RAISE EXCEPTION 'selling_price.invalid_price'; END IF;
  IF p_command_id IS NULL OR pg_catalog.jsonb_typeof(p_header) <> 'object'
    OR pg_catalog.jsonb_typeof(p_lines) <> 'array' OR pg_catalog.jsonb_array_length(p_lines) = 0
  THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE pg_catalog.jsonb_typeof(line) <> 'object')
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (
    SELECT 1 FROM pg_catalog.jsonb_object_keys(p_header) AS key
    WHERE key <> ALL(ARRAY[
      'biztrack_sales_order','lifecycle_stage','customer','site_address','phone','email','salesperson',
      'notes','hinge_color','shop_hours','shop_hours_source','po_numbers','fulfillment_plan',
      'delivery_date','customer_pickup_date','shop_date','shop_date_source'
    ]::text[])
  ) OR EXISTS (
    SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    CROSS JOIN LATERAL pg_catalog.jsonb_object_keys(line) AS key
    WHERE key <> ALL(ARRAY[
      'line_id','line_index','line_status','mode','door_type','config','width','height','custom_slab',
      'custom_slab_width','custom_slab_height','hand','prep','glass','jamb_width','jamb_type','sill',
      'weatherstrip','hinge_type','notes','qty','ro_width','ro_height','material','door_thickness',
      'rip_jamb','glass_calc_status','glass_workorder_detail','vendor_copy_text','glass_warnings',
      'glass_blockers','glass_override','glass_units','glass_calc','sidelight_type','sidelight_glass',
      'transom_glass','sidelight_measurement_left','sidelight_measurement_right','panel_sidelight_width',
      'panel_sidelights','sidelight_specifications','transom_t_bar_size','transom_glass_type_code','transom_custom_glass_description','include_diagram_on_work_order'
    ]::text[])
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
  END IF;

  v_sales_order := NULLIF(pg_catalog.btrim(p_header->>'biztrack_sales_order'), '');
  v_fingerprint := pg_catalog.encode(extensions.digest(pg_catalog.convert_to(
    pg_catalog.jsonb_build_object('origin', v_origin, 'legacy_job_id', v_legacy_job_id,
      'legacy_identifier_kind', v_legacy_kind, 'header', p_header, 'lines', p_lines)::text,
    'UTF8'), 'sha256'), 'hex');

  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('dg_native_job_create_command:' || p_command_id::text, 0)
  );
  SELECT * INTO v_receipt FROM public.dg_native_job_create_commands AS command
  WHERE command.command_id = p_command_id;
  IF FOUND THEN
    IF v_receipt.actor_user_id IS DISTINCT FROM v_actor
      OR v_receipt.request_fingerprint IS DISTINCT FROM v_fingerprint
    THEN
      RAISE EXCEPTION USING MESSAGE = 'native_job.idempotency_conflict';
    END IF;
    RETURN (
      SELECT pg_catalog.jsonb_build_object('job', pg_catalog.to_jsonb(job),
        'lines', COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index)
          FROM public.dg_native_job_lines AS line WHERE line.internal_job_id = job.internal_job_id), '[]'::jsonb),
        'idempotent_replay', true)
      FROM public.dg_native_jobs AS job WHERE job.internal_job_id = v_receipt.internal_job_id
    );
  END IF;

  IF v_origin = 'native' THEN
    IF v_legacy_job_id IS NOT NULL OR v_legacy_kind IS NOT NULL THEN
      RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
    END IF;
    LOOP
      v_candidate := pg_catalog.nextval('public.dg_native_job_reference_seq'::pg_catalog.regclass);
      IF v_candidate > 999999 THEN RAISE EXCEPTION USING MESSAGE = 'native_job.unavailable'; END IF;
      v_dg_reference := 'DG-' || pg_catalog.lpad(v_candidate::text, 6, '0');
      EXIT WHEN NOT EXISTS (
        SELECT 1 FROM public.dg_native_jobs AS job
        WHERE pg_catalog.lower(pg_catalog.btrim(job.door_go_reference)) = pg_catalog.lower(v_dg_reference)
      ) AND NOT EXISTS (
        SELECT 1 FROM public.dg_jobs AS legacy
        WHERE pg_catalog.lower(pg_catalog.btrim(legacy.job_id)) = pg_catalog.lower(v_dg_reference)
      );
    END LOOP;
    IF v_sales_order IS NULL THEN
      v_visible_identifier := v_dg_reference; v_visible_kind := 'door_go_reference';
    ELSE
      v_visible_identifier := v_sales_order; v_visible_kind := 'biztrack_sales_order';
    END IF;
  ELSIF v_origin = 'legacy_transfer' THEN
    IF v_legacy_job_id IS NULL OR v_legacy_kind NOT IN ('biztrack_sales_order', 'door_go_reference') THEN
      RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
    END IF;
    v_visible_identifier := v_legacy_job_id; v_visible_kind := v_legacy_kind;
    IF v_legacy_kind = 'biztrack_sales_order' THEN
      IF v_sales_order IS NOT NULL AND pg_catalog.lower(v_sales_order) <> pg_catalog.lower(v_legacy_job_id) THEN
        RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
      END IF;
      v_sales_order := v_legacy_job_id; v_dg_reference := NULL;
    ELSE
      v_dg_reference := v_legacy_job_id;
    END IF;
  ELSE
    RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
  END IF;

  IF EXISTS (SELECT 1 FROM public.dg_native_jobs AS job WHERE v_sales_order IS NOT NULL
    AND pg_catalog.lower(pg_catalog.btrim(job.biztrack_sales_order)) = pg_catalog.lower(v_sales_order))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_sales_order'; END IF;
  IF EXISTS (SELECT 1 FROM public.dg_native_jobs AS job WHERE v_dg_reference IS NOT NULL
    AND pg_catalog.lower(pg_catalog.btrim(job.door_go_reference)) = pg_catalog.lower(v_dg_reference))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_door_go_reference'; END IF;
  IF EXISTS (SELECT 1 FROM public.dg_native_jobs AS job WHERE v_legacy_job_id IS NOT NULL
    AND pg_catalog.lower(pg_catalog.btrim(job.legacy_job_id)) = pg_catalog.lower(v_legacy_job_id))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_legacy_transfer'; END IF;

  IF pg_catalog.jsonb_typeof(COALESCE(p_header->'po_numbers', '[]'::jsonb)) <> 'array'
    OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)) AS po(value)
      WHERE po.value !~ '^[0-9]+$')
    OR (SELECT pg_catalog.count(*) FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)))
      <> (SELECT pg_catalog.count(DISTINCT value) FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)) AS po(value))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE pg_catalog.jsonb_typeof(line) <> 'object'
      OR (line ? 'line_id' AND COALESCE(line->>'line_id','') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_warnings','[]'::jsonb)) <> 'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_blockers','[]'::jsonb)) <> 'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_units','[]'::jsonb)) <> 'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'panel_sidelights','[]'::jsonb)) <> 'array'
      OR (line ? 'glass_override' AND line->'glass_override' <> 'null'::jsonb AND pg_catalog.jsonb_typeof(line->'glass_override') <> 'object')
      OR (line ? 'glass_calc' AND line->'glass_calc' <> 'null'::jsonb AND pg_catalog.jsonb_typeof(line->'glass_calc') <> 'object')
      OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(COALESCE(line->'glass_warnings','[]'::jsonb)) AS warning
        WHERE pg_catalog.jsonb_typeof(warning)<>'object' OR NULLIF(warning->>'code','') IS NULL OR NULLIF(warning->>'message','') IS NULL)
      OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(COALESCE(line->'glass_blockers','[]'::jsonb)) AS blocker
        WHERE pg_catalog.jsonb_typeof(blocker)<>'object' OR NULLIF(blocker->>'code','') IS NULL OR NULLIF(blocker->>'message','') IS NULL))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (
    SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE NOT public.dg_validate_direct_dimension_glass_source(line)
  ) THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF (SELECT pg_catalog.count(*) FROM pg_catalog.jsonb_array_elements(p_lines) AS line WHERE line ? 'line_id')
    <> (SELECT pg_catalog.count(DISTINCT line->>'line_id') FROM pg_catalog.jsonb_array_elements(p_lines) AS line WHERE line ? 'line_id')
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  INSERT INTO public.dg_native_jobs (
    internal_job_id,biztrack_sales_order,door_go_reference,visible_identifier,visible_identifier_kind,
    origin,legacy_job_id,legacy_identifier_kind,lifecycle_stage,customer,site_address,phone,email,
    salesperson,notes,hinge_color,shop_hours,shop_hours_source,po_numbers,fulfillment_plan,
    delivery_date,customer_pickup_date,shop_date,shop_date_source,created_at,updated_at,
    created_by_user_id,updated_by_user_id
  ) VALUES (
    v_job_id,v_sales_order,v_dg_reference,v_visible_identifier,v_visible_kind,v_origin,v_legacy_job_id,v_legacy_kind,
    COALESCE(p_header->>'lifecycle_stage','Draft'),NULLIF(pg_catalog.btrim(p_header->>'customer'),''),
    NULLIF(pg_catalog.btrim(p_header->>'site_address'),''),NULLIF(pg_catalog.btrim(p_header->>'phone'),''),
    NULLIF(pg_catalog.btrim(p_header->>'email'),''),NULLIF(pg_catalog.btrim(p_header->>'salesperson'),''),
    NULLIF(p_header->>'notes',''),NULLIF(pg_catalog.btrim(p_header->>'hinge_color'),''),
    NULLIF(p_header->>'shop_hours','')::numeric,NULLIF(p_header->>'shop_hours_source',''),
    COALESCE(p_header->'po_numbers','[]'::jsonb),NULLIF(p_header->>'fulfillment_plan',''),
    NULLIF(p_header->>'delivery_date','')::date,NULLIF(p_header->>'customer_pickup_date','')::date,
    NULLIF(p_header->>'shop_date','')::date,NULLIF(p_header->>'shop_date_source',''),v_now,v_now,v_actor,v_actor
  );

  FOR v_line IN SELECT value FROM pg_catalog.jsonb_array_elements(p_lines) LOOP
    v_line_id := COALESCE(NULLIF(v_line->>'line_id','')::uuid, extensions.gen_random_uuid());
    INSERT INTO public.dg_native_job_lines (
      line_id,internal_job_id,line_index,line_status,mode,door_type,config,width,height,custom_slab,
      custom_slab_width,custom_slab_height,hand,prep,glass,jamb_width,jamb_type,sill,weatherstrip,
      hinge_type,notes,qty,ro_width,ro_height,material,door_thickness,rip_jamb,glass_calc_status,
      glass_workorder_detail,vendor_copy_text,glass_warnings,glass_blockers,glass_override,glass_units,
      glass_calc,sidelight_type,sidelight_glass,transom_glass,sidelight_measurement_left,
      sidelight_measurement_right,panel_sidelight_width,panel_sidelights,sidelight_specifications,
      transom_t_bar_size,transom_glass_type_code,transom_custom_glass_description,include_diagram_on_work_order,
      created_at,updated_at,created_by_user_id,updated_by_user_id
    ) VALUES (
      v_line_id,v_job_id,(v_line->>'line_index')::integer,COALESCE(v_line->>'line_status','Active'),v_line->>'mode',
      NULLIF(v_line->>'door_type',''),v_line->>'config',v_line->>'width',v_line->>'height',NULLIF(v_line->>'custom_slab',''),
      NULLIF(v_line->>'custom_slab_width',''),NULLIF(v_line->>'custom_slab_height',''),NULLIF(v_line->>'hand',''),
      NULLIF(v_line->>'prep',''),NULLIF(v_line->>'glass',''),NULLIF(v_line->>'jamb_width',''),NULLIF(v_line->>'jamb_type',''),
      NULLIF(v_line->>'sill',''),NULLIF(v_line->>'weatherstrip',''),NULLIF(v_line->>'hinge_type',''),NULLIF(v_line->>'notes',''),
      COALESCE((v_line->>'qty')::integer,1),NULLIF(v_line->>'ro_width',''),NULLIF(v_line->>'ro_height',''),
      NULLIF(v_line->>'material',''),NULLIF(v_line->>'door_thickness',''),NULLIF(v_line->>'rip_jamb',''),
      NULLIF(v_line->>'glass_calc_status',''),NULLIF(v_line->>'glass_workorder_detail',''),NULLIF(v_line->>'vendor_copy_text',''),
      COALESCE(v_line->'glass_warnings','[]'::jsonb),COALESCE(v_line->'glass_blockers','[]'::jsonb),
      NULLIF(v_line->'glass_override','null'::jsonb),COALESCE(v_line->'glass_units','[]'::jsonb),NULLIF(v_line->'glass_calc','null'::jsonb),
      NULLIF(v_line->>'sidelight_type',''),NULLIF(v_line->>'sidelight_glass',''),NULLIF(v_line->>'transom_glass',''),
      NULLIF(v_line->>'sidelight_measurement_left',''),NULLIF(v_line->>'sidelight_measurement_right',''),
      NULLIF(v_line->>'panel_sidelight_width',''),COALESCE(v_line->'panel_sidelights','[]'::jsonb),
      COALESCE(NULLIF(v_line->'sidelight_specifications','null'::jsonb),'[]'::jsonb),
      NULLIF(v_line->>'transom_t_bar_size',''),NULLIF(v_line->>'transom_glass_type_code',''),
      NULLIF(v_line->>'transom_custom_glass_description',''),
      COALESCE((v_line->>'include_diagram_on_work_order')::boolean,true),v_now,v_now,v_actor,v_actor
    );
  END LOOP;
  INSERT INTO public.dg_native_job_create_commands(command_id,actor_user_id,request_fingerprint,internal_job_id,created_at)
    VALUES(p_command_id,v_actor,v_fingerprint,v_job_id,v_now);
  RETURN (SELECT pg_catalog.jsonb_build_object('job',pg_catalog.to_jsonb(job),
    'lines',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index)
      FROM public.dg_native_job_lines AS line WHERE line.internal_job_id=job.internal_job_id),'[]'::jsonb),
    'idempotent_replay',false) FROM public.dg_native_jobs AS job WHERE job.internal_job_id=v_job_id);
EXCEPTION
  WHEN unique_violation THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_identifier';
  WHEN check_violation OR not_null_violation OR invalid_text_representation THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
END;
END;
$function$;
REVOKE ALL ON FUNCTION dg_create_native_job(uuid,text,text,text,jsonb,jsonb) FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION dg_create_native_job(uuid,text,text,text,jsonb,jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION dg_create_native_job(uuid,text,text,text,jsonb,jsonb) TO authenticated;
CREATE OR REPLACE FUNCTION public.dg_create_transferred_native_job(p_command_id uuid, p_provenance jsonb, p_header jsonb, p_lines jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid:=auth.uid(); v_job_id uuid:=extensions.gen_random_uuid(); v_now timestamptz:=pg_catalog.clock_timestamp();
  v_kind text; v_value text; v_sales text; v_dg text; v_legacy text; v_visible text; v_visible_kind text;
  v_source_fingerprint text; v_request_fingerprint text; v_receipt public.dg_native_job_create_commands%ROWTYPE;
  v_line jsonb; v_line_id uuid; v_constraint text;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='native_job.authentication_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_profiles profile WHERE profile.user_id=v_actor AND profile.active=true FOR UPDATE)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions permission WHERE permission.user_id=v_actor
    AND permission.permission_key='jobs' AND permission.access_level='use')
  THEN RAISE EXCEPTION USING MESSAGE='native_job.permission_required'; END IF;
  IF p_command_id IS NULL OR pg_catalog.jsonb_typeof(p_provenance)<>'object'
    OR pg_catalog.jsonb_typeof(p_header)<>'object' OR pg_catalog.jsonb_typeof(p_lines)<>'array'
    OR pg_catalog.jsonb_array_length(p_lines)=0
  THEN RAISE EXCEPTION USING MESSAGE='native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_object_keys(p_provenance) key WHERE key<>ALL(ARRAY[
      'direction','source_system','source_job_state','transfer_schema','transfer_version','source_identifier_kind',
      'source_identifier_value','source_saved_at','exported_at','source_fingerprint']::text[]))
    OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_object_keys(p_header) key WHERE key<>ALL(ARRAY[
      'biztrack_sales_order','lifecycle_stage','customer','site_address','phone','email','salesperson','notes','hinge_color',
      'shop_hours','shop_hours_source','po_numbers','fulfillment_plan','delivery_date','customer_pickup_date','shop_date','shop_date_source']::text[]))
    OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) line CROSS JOIN LATERAL pg_catalog.jsonb_object_keys(line) key
      WHERE key<>ALL(ARRAY['line_id','line_index','line_status','mode','door_type','config','width','height','custom_slab',
      'custom_slab_width','custom_slab_height','hand','prep','glass','jamb_width','jamb_type','sill','weatherstrip','hinge_type',
      'notes','qty','ro_width','ro_height','material','door_thickness','rip_jamb','glass_calc_status','glass_workorder_detail',
      'vendor_copy_text','glass_warnings','glass_blockers','glass_override','glass_units','glass_calc','sidelight_type',
      'sidelight_glass','transom_glass','sidelight_measurement_left','sidelight_measurement_right','panel_sidelight_width',
      'panel_sidelights','sidelight_specifications','transom_t_bar_size','transom_glass_type_code','transom_custom_glass_description','include_diagram_on_work_order']::text[]))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.unsupported_payload'; END IF;


  IF EXISTS (
    SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE NOT public.dg_validate_direct_dimension_glass_source(line)
  ) THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  v_kind:=p_provenance->>'source_identifier_kind'; v_value:=NULLIF(pg_catalog.btrim(p_provenance->>'source_identifier_value'),'');
  v_source_fingerprint:=p_provenance->>'source_fingerprint'; v_sales:=NULLIF(pg_catalog.btrim(p_header->>'biztrack_sales_order'),'');
  IF p_provenance->>'direction'<>'legacy_to_native' OR p_provenance->>'source_system'<>'legacy-doorgo'
    OR p_provenance->>'source_job_state'<>'active' OR p_provenance->>'transfer_schema'<>'doorgo.legacy-job-transfer'
    OR p_provenance->>'transfer_version'<>'1' OR v_kind NOT IN ('biztrack_sales_order','door_go_reference','legacy_job_id')
    OR v_value IS NULL OR v_source_fingerprint !~ '^[0-9a-f]{64}$'
    OR NULLIF(p_provenance->>'source_saved_at','')::timestamptz IS NULL
    OR NULLIF(p_provenance->>'exported_at','')::timestamptz IS NULL
  THEN RAISE EXCEPTION USING MESSAGE='native_job.invalid_transfer_provenance'; END IF;
  IF (v_kind='door_go_reference' AND v_value!~'^DG-[0-9]{6}$')
    OR (v_kind='legacy_job_id' AND v_value!~'^JOB-[0-9]{4,}$')
    OR (v_kind='biztrack_sales_order' AND v_value~'^(DG-|JOB-)')
  THEN RAISE EXCEPTION USING MESSAGE='native_job.invalid_identifier_kind'; END IF;
  IF v_kind='biztrack_sales_order' AND v_sales IS NOT NULL
    AND pg_catalog.lower(v_sales)<>pg_catalog.lower(v_value)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.identifier_mismatch'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) WITH ORDINALITY item(line,ordinal)
    WHERE COALESCE(line->>'line_status','')<>'Active' OR (line->>'line_id') IS NULL
      OR (line->>'line_id')::uuid IS NULL OR (line->>'line_index')::integer<>ordinal)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.validation_failed'; END IF;

  IF v_kind='biztrack_sales_order' THEN v_sales:=v_value;
  ELSIF v_kind='door_go_reference' THEN v_dg:=v_value;
  ELSE v_legacy:=v_value; END IF;
  IF v_sales IS NOT NULL THEN v_visible:=v_sales; v_visible_kind:='biztrack_sales_order';
  ELSIF v_dg IS NOT NULL THEN v_visible:=v_dg; v_visible_kind:='door_go_reference';
  ELSE v_visible:=v_legacy; v_visible_kind:='legacy_job_id'; END IF;

  v_request_fingerprint:=pg_catalog.encode(extensions.digest(pg_catalog.convert_to(
    pg_catalog.jsonb_build_object('provenance',p_provenance,'header',p_header,'lines',p_lines)::text,'UTF8'),'sha256'),'hex');
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_native_job_create_command:'||p_command_id::text,0));
  SELECT * INTO v_receipt FROM public.dg_native_job_create_commands command WHERE command.command_id=p_command_id;
  IF FOUND THEN
    IF v_receipt.actor_user_id IS DISTINCT FROM v_actor OR v_receipt.request_fingerprint IS DISTINCT FROM v_request_fingerprint
    THEN RAISE EXCEPTION USING MESSAGE='native_job.idempotency_conflict'; END IF;
    RETURN (SELECT pg_catalog.jsonb_build_object('job',pg_catalog.to_jsonb(job),'lines',COALESCE((SELECT
      pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index) FROM public.dg_native_job_lines line
      WHERE line.internal_job_id=job.internal_job_id),'[]'::jsonb),'idempotent_replay',true)
      FROM public.dg_native_jobs job WHERE job.internal_job_id=v_receipt.internal_job_id);
  END IF;
  IF EXISTS (SELECT 1 FROM public.dg_native_jobs job WHERE job.transfer_source_fingerprint=v_source_fingerprint)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_source_fingerprint'; END IF;
  IF v_sales IS NOT NULL AND EXISTS (SELECT 1 FROM public.dg_native_jobs job WHERE pg_catalog.lower(job.biztrack_sales_order)=pg_catalog.lower(v_sales))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_sales_order'; END IF;
  IF v_dg IS NOT NULL AND EXISTS (SELECT 1 FROM public.dg_native_jobs job
    WHERE pg_catalog.lower(job.door_go_reference)=pg_catalog.lower(v_dg))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_door_go_reference'; END IF;
  IF v_legacy IS NOT NULL AND EXISTS (SELECT 1 FROM public.dg_native_jobs job WHERE pg_catalog.lower(job.legacy_job_id)=pg_catalog.lower(v_legacy))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_legacy_job_id'; END IF;

  INSERT INTO public.dg_native_jobs(internal_job_id,biztrack_sales_order,door_go_reference,visible_identifier,
    visible_identifier_kind,origin,legacy_job_id,legacy_identifier_kind,transfer_source_system,transfer_schema,
    transfer_version,transfer_source_identifier_kind,transfer_source_identifier_value,transfer_source_saved_at,
    transfer_exported_at,transfer_source_fingerprint,lifecycle_stage,customer,site_address,phone,email,salesperson,notes,
    hinge_color,shop_hours,shop_hours_source,po_numbers,fulfillment_plan,delivery_date,customer_pickup_date,shop_date,
    shop_date_source,created_at,updated_at,created_by_user_id,updated_by_user_id)
  VALUES(v_job_id,v_sales,v_dg,v_visible,v_visible_kind,'legacy_transfer',v_legacy,v_kind,'legacy-doorgo',
    'doorgo.legacy-job-transfer',1,v_kind,v_value,(p_provenance->>'source_saved_at')::timestamptz,
    (p_provenance->>'exported_at')::timestamptz,v_source_fingerprint,COALESCE(p_header->>'lifecycle_stage','Draft'),
    NULLIF(pg_catalog.btrim(p_header->>'customer'),''),NULLIF(pg_catalog.btrim(p_header->>'site_address'),''),
    NULLIF(pg_catalog.btrim(p_header->>'phone'),''),NULLIF(pg_catalog.btrim(p_header->>'email'),''),
    NULLIF(pg_catalog.btrim(p_header->>'salesperson'),''),NULLIF(p_header->>'notes',''),
    NULLIF(pg_catalog.btrim(p_header->>'hinge_color'),''),NULLIF(p_header->>'shop_hours','')::numeric,
    NULLIF(p_header->>'shop_hours_source',''),COALESCE(p_header->'po_numbers','[]'::jsonb),
    NULLIF(p_header->>'fulfillment_plan',''),NULLIF(p_header->>'delivery_date','')::date,
    NULLIF(p_header->>'customer_pickup_date','')::date,NULLIF(p_header->>'shop_date','')::date,
    NULLIF(p_header->>'shop_date_source',''),v_now,v_now,v_actor,v_actor);

  FOR v_line IN SELECT value FROM pg_catalog.jsonb_array_elements(p_lines) LOOP
    v_line_id:=(v_line->>'line_id')::uuid;
    INSERT INTO public.dg_native_job_lines(line_id,internal_job_id,line_index,line_status,mode,door_type,config,width,height,
      custom_slab,custom_slab_width,custom_slab_height,hand,prep,glass,jamb_width,jamb_type,sill,weatherstrip,hinge_type,
      notes,qty,ro_width,ro_height,material,door_thickness,rip_jamb,glass_calc_status,glass_workorder_detail,vendor_copy_text,
      glass_warnings,glass_blockers,glass_override,glass_units,glass_calc,sidelight_type,sidelight_glass,transom_glass,
      sidelight_measurement_left,sidelight_measurement_right,panel_sidelight_width,panel_sidelights,
      sidelight_specifications,transom_t_bar_size,transom_glass_type_code,transom_custom_glass_description,
      include_diagram_on_work_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
    VALUES(v_line_id,v_job_id,(v_line->>'line_index')::integer,'Active',v_line->>'mode',NULLIF(v_line->>'door_type',''),
      v_line->>'config',v_line->>'width',v_line->>'height',NULLIF(v_line->>'custom_slab',''),
      NULLIF(v_line->>'custom_slab_width',''),NULLIF(v_line->>'custom_slab_height',''),NULLIF(v_line->>'hand',''),
      NULLIF(v_line->>'prep',''),NULLIF(v_line->>'glass',''),NULLIF(v_line->>'jamb_width',''),NULLIF(v_line->>'jamb_type',''),
      NULLIF(v_line->>'sill',''),NULLIF(v_line->>'weatherstrip',''),NULLIF(v_line->>'hinge_type',''),NULLIF(v_line->>'notes',''),
      COALESCE((v_line->>'qty')::integer,1),NULLIF(v_line->>'ro_width',''),NULLIF(v_line->>'ro_height',''),
      NULLIF(v_line->>'material',''),NULLIF(v_line->>'door_thickness',''),NULLIF(v_line->>'rip_jamb',''),
      NULLIF(v_line->>'glass_calc_status',''),NULLIF(v_line->>'glass_workorder_detail',''),NULLIF(v_line->>'vendor_copy_text',''),
      COALESCE(v_line->'glass_warnings','[]'::jsonb),COALESCE(v_line->'glass_blockers','[]'::jsonb),
      NULLIF(v_line->'glass_override','null'::jsonb),COALESCE(v_line->'glass_units','[]'::jsonb),
      NULLIF(v_line->'glass_calc','null'::jsonb),NULLIF(v_line->>'sidelight_type',''),NULLIF(v_line->>'sidelight_glass',''),
      NULLIF(v_line->>'transom_glass',''),NULLIF(v_line->>'sidelight_measurement_left',''),
      NULLIF(v_line->>'sidelight_measurement_right',''),NULLIF(v_line->>'panel_sidelight_width',''),
      COALESCE(v_line->'panel_sidelights','[]'::jsonb),COALESCE(NULLIF(v_line->'sidelight_specifications','null'::jsonb),'[]'::jsonb),
      NULLIF(v_line->>'transom_t_bar_size',''),NULLIF(v_line->>'transom_glass_type_code',''),NULLIF(v_line->>'transom_custom_glass_description',''),
      COALESCE((v_line->>'include_diagram_on_work_order')::boolean,true),
      v_now,v_now,v_actor,v_actor);
  END LOOP;
  INSERT INTO public.dg_native_job_create_commands(command_id,actor_user_id,request_fingerprint,internal_job_id,created_at)
    VALUES(p_command_id,v_actor,v_request_fingerprint,v_job_id,v_now);
  RETURN (SELECT pg_catalog.jsonb_build_object('job',pg_catalog.to_jsonb(job),'lines',COALESCE((SELECT
    pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index) FROM public.dg_native_job_lines line
    WHERE line.internal_job_id=job.internal_job_id),'[]'::jsonb),'idempotent_replay',false)
    FROM public.dg_native_jobs job WHERE job.internal_job_id=v_job_id);
EXCEPTION WHEN unique_violation THEN
  GET STACKED DIAGNOSTICS v_constraint=CONSTRAINT_NAME;
  IF v_constraint='dg_native_jobs_transfer_fingerprint_unique' THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_source_fingerprint';
  ELSIF v_constraint='dg_native_jobs_sales_order_unique' THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_sales_order';
  ELSIF v_constraint='dg_native_jobs_dg_reference_unique' THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_door_go_reference';
  ELSIF v_constraint='dg_native_jobs_legacy_id_unique' THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_legacy_job_id';
  ELSE RAISE EXCEPTION USING MESSAGE='native_job.duplicate_legacy_transfer'; END IF;
WHEN check_violation OR not_null_violation OR invalid_text_representation THEN
  RAISE EXCEPTION USING MESSAGE='native_job.validation_failed';
END;
END;
$function$;
REVOKE ALL ON FUNCTION dg_create_transferred_native_job(uuid,jsonb,jsonb,jsonb) FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION dg_create_transferred_native_job(uuid,jsonb,jsonb,jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION dg_create_transferred_native_job(uuid,jsonb,jsonb,jsonb) TO authenticated;
CREATE OR REPLACE FUNCTION public.dg_job_production_is_complete(p_job_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
 SELECT j.lifecycle_stage='Confirmed Job' AND COALESCE((SELECT bool_and(b.completed_at IS NOT NULL) FROM public.dg_production_bookings b
 WHERE (b.linked_internal_job_id=j.internal_job_id OR (b.linked_internal_job_id IS NULL AND b.job_id=j.visible_identifier)) AND b.booking_kind='production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL),false)
 AND (NOT EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=j.internal_job_id) OR COALESCE((SELECT sum(b.shop_hours) FROM public.dg_production_bookings b WHERE b.linked_internal_job_id=j.internal_job_id AND b.booking_kind='production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL),0)=COALESCE(j.shop_hours,0))
 FROM public.dg_native_jobs j WHERE j.internal_job_id=p_job_id AND j.archived_at IS NULL;
$function$;
REVOKE ALL ON FUNCTION dg_job_production_is_complete(uuid) FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION dg_job_production_is_complete(uuid) TO postgres;
CREATE OR REPLACE FUNCTION public.dg_update_native_job(p_internal_job_id uuid, p_expected_revision bigint, p_header jsonb, p_lines jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_job public.dg_native_jobs%ROWTYPE;
  v_sales_order text;
  v_visible_identifier text;
  v_visible_kind text;
  v_now timestamptz := pg_catalog.clock_timestamp();
  v_line jsonb;
  v_line_id uuid;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'native_job.authentication_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_profiles AS profile
    WHERE profile.user_id=v_actor AND profile.active=true FOR UPDATE)
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS permission
    WHERE permission.user_id=v_actor AND permission.permission_key='jobs' AND permission.access_level='use')
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.permission_required'; END IF;
  IF p_internal_job_id IS NULL OR p_expected_revision IS NULL OR pg_catalog.jsonb_typeof(p_header)<>'object'
    OR pg_catalog.jsonb_typeof(p_lines)<>'array' OR pg_catalog.jsonb_array_length(p_lines)=0
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE pg_catalog.jsonb_typeof(line)<>'object')
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_object_keys(p_header) AS key WHERE key <> ALL(ARRAY[
      'biztrack_sales_order','lifecycle_stage','customer','site_address','phone','email','salesperson','notes',
      'hinge_color','shop_hours','shop_hours_source','po_numbers','fulfillment_plan','delivery_date',
      'customer_pickup_date','shop_date','shop_date_source']::text[]))
    OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
      CROSS JOIN LATERAL pg_catalog.jsonb_object_keys(line) AS key WHERE key <> ALL(ARRAY[
        'line_id','line_index','line_status','mode','door_type','config','width','height','custom_slab',
        'custom_slab_width','custom_slab_height','hand','prep','glass','jamb_width','jamb_type','sill',
        'weatherstrip','hinge_type','notes','qty','ro_width','ro_height','material','door_thickness','rip_jamb',
        'glass_calc_status','glass_workorder_detail','vendor_copy_text','glass_warnings','glass_blockers',
        'glass_override','glass_units','glass_calc','sidelight_type','sidelight_glass','transom_glass',
        'sidelight_measurement_left','sidelight_measurement_right','panel_sidelight_width','panel_sidelights',
        'sidelight_specifications','transom_t_bar_size','transom_glass_type_code','transom_custom_glass_description',
        'include_diagram_on_work_order']::text[]))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  SELECT * INTO v_job FROM public.dg_native_jobs AS job
    WHERE job.internal_job_id=p_internal_job_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE = 'native_job.not_found'; END IF;
  IF v_job.archived_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE = 'native_job.archived'; END IF;
  IF v_job.revision IS DISTINCT FROM p_expected_revision THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.stale_revision';
  END IF;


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
  v_sales_order := NULLIF(pg_catalog.btrim(p_header->>'biztrack_sales_order'),'');
  IF v_job.origin='legacy_transfer' THEN
    v_visible_identifier:=v_job.visible_identifier; v_visible_kind:=v_job.visible_identifier_kind;
    IF v_job.legacy_identifier_kind='biztrack_sales_order' THEN v_sales_order:=v_job.biztrack_sales_order; END IF;
  ELSIF v_sales_order IS NULL THEN
    v_visible_identifier:=v_job.door_go_reference; v_visible_kind:='door_go_reference';
  ELSE
    v_visible_identifier:=v_sales_order; v_visible_kind:='biztrack_sales_order';
  END IF;
  IF EXISTS (SELECT 1 FROM public.dg_native_jobs AS other WHERE other.internal_job_id<>p_internal_job_id
    AND v_sales_order IS NOT NULL
    AND pg_catalog.lower(pg_catalog.btrim(other.biztrack_sales_order))=pg_catalog.lower(v_sales_order))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_sales_order'; END IF;
  IF pg_catalog.jsonb_typeof(COALESCE(p_header->'po_numbers','[]'::jsonb))<>'array'
    OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)) AS po(value)
      WHERE po.value !~ '^[0-9]+$')
    OR (SELECT pg_catalog.count(*) FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)))
      <> (SELECT pg_catalog.count(DISTINCT value) FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)) AS po(value))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE pg_catalog.jsonb_typeof(line)<>'object'
      OR (line ? 'line_id' AND COALESCE(line->>'line_id','') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_warnings','[]'::jsonb))<>'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_blockers','[]'::jsonb))<>'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_units','[]'::jsonb))<>'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'panel_sidelights','[]'::jsonb))<>'array'
      OR (line ? 'glass_override' AND line->'glass_override'<>'null'::jsonb AND pg_catalog.jsonb_typeof(line->'glass_override')<>'object')
      OR (line ? 'glass_calc' AND line->'glass_calc'<>'null'::jsonb AND pg_catalog.jsonb_typeof(line->'glass_calc')<>'object')
      OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(COALESCE(line->'glass_warnings','[]'::jsonb)) AS warning
        WHERE pg_catalog.jsonb_typeof(warning)<>'object' OR NULLIF(warning->>'code','') IS NULL OR NULLIF(warning->>'message','') IS NULL)
      OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(COALESCE(line->'glass_blockers','[]'::jsonb)) AS blocker
        WHERE pg_catalog.jsonb_typeof(blocker)<>'object' OR NULLIF(blocker->>'code','') IS NULL OR NULLIF(blocker->>'message','') IS NULL))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (
    SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE NOT public.dg_validate_direct_dimension_glass_source(line)
  ) THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  IF (SELECT pg_catalog.count(*) FROM pg_catalog.jsonb_array_elements(p_lines) AS line WHERE line ? 'line_id')
    <> (SELECT pg_catalog.count(DISTINCT line->>'line_id') FROM pg_catalog.jsonb_array_elements(p_lines) AS line WHERE line ? 'line_id')
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS item
    JOIN public.dg_native_job_lines AS line ON line.line_id=(item->>'line_id')::uuid
    WHERE item ? 'line_id' AND line.internal_job_id<>p_internal_job_id)
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  UPDATE public.dg_native_jobs AS job SET
    biztrack_sales_order=v_sales_order,visible_identifier=v_visible_identifier,visible_identifier_kind=v_visible_kind,
    lifecycle_stage=COALESCE(p_header->>'lifecycle_stage','Draft'),customer=NULLIF(pg_catalog.btrim(p_header->>'customer'),''),
    site_address=NULLIF(pg_catalog.btrim(p_header->>'site_address'),''),phone=NULLIF(pg_catalog.btrim(p_header->>'phone'),''),
    email=NULLIF(pg_catalog.btrim(p_header->>'email'),''),salesperson=NULLIF(pg_catalog.btrim(p_header->>'salesperson'),''),
    notes=NULLIF(p_header->>'notes',''),hinge_color=NULLIF(pg_catalog.btrim(p_header->>'hinge_color'),''),
    shop_hours=NULLIF(p_header->>'shop_hours','')::numeric,shop_hours_source=NULLIF(p_header->>'shop_hours_source',''),
    po_numbers=COALESCE(p_header->'po_numbers','[]'::jsonb),fulfillment_plan=NULLIF(p_header->>'fulfillment_plan',''),
    delivery_date=NULLIF(p_header->>'delivery_date','')::date,customer_pickup_date=NULLIF(p_header->>'customer_pickup_date','')::date,
    shop_date=NULLIF(p_header->>'shop_date','')::date,shop_date_source=NULLIF(p_header->>'shop_date_source',''),
    revision=job.revision+1,updated_at=v_now,updated_by_user_id=v_actor
  WHERE job.internal_job_id=p_internal_job_id;

  WITH submitted_bound AS (
    SELECT COALESCE(pg_catalog.max((item->>'line_index')::integer),0) AS max_index
    FROM pg_catalog.jsonb_array_elements(p_lines) AS item
  ), aggregate_bound AS (
    SELECT GREATEST(COALESCE(pg_catalog.max(line.line_index),0),submitted_bound.max_index) AS max_index
    FROM public.dg_native_job_lines AS line CROSS JOIN submitted_bound
    WHERE line.internal_job_id=p_internal_job_id
    GROUP BY submitted_bound.max_index
  ), omitted AS (
    SELECT line.line_id,pg_catalog.row_number() OVER (ORDER BY line.line_index,line.line_id) AS archive_ordinal
    FROM public.dg_native_job_lines AS line
    WHERE line.internal_job_id=p_internal_job_id AND line.line_status='Active'
      AND NOT EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS item
        WHERE item ? 'line_id' AND (item->>'line_id')::uuid=line.line_id)
  )
  UPDATE public.dg_native_job_lines AS line SET
    line_status='Archived',line_index=aggregate_bound.max_index+omitted.archive_ordinal::integer,
    updated_at=v_now,updated_by_user_id=v_actor
  FROM omitted CROSS JOIN aggregate_bound
  WHERE line.line_id=omitted.line_id;

  FOR v_line IN SELECT value FROM pg_catalog.jsonb_array_elements(p_lines) LOOP
    v_line_id:=COALESCE(NULLIF(v_line->>'line_id','')::uuid,extensions.gen_random_uuid());
    IF EXISTS (SELECT 1 FROM public.dg_native_job_lines AS old_line
      WHERE old_line.line_id=v_line_id AND old_line.line_status='Merged')
      AND COALESCE(v_line->>'line_status','Active')<>'Merged'
    THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
    INSERT INTO public.dg_native_job_lines (
      line_id,internal_job_id,line_index,line_status,mode,door_type,config,width,height,custom_slab,
      custom_slab_width,custom_slab_height,hand,prep,glass,jamb_width,jamb_type,sill,weatherstrip,hinge_type,
      notes,qty,ro_width,ro_height,material,door_thickness,rip_jamb,glass_calc_status,glass_workorder_detail,
      vendor_copy_text,glass_warnings,glass_blockers,glass_override,glass_units,glass_calc,sidelight_type,
      sidelight_glass,transom_glass,sidelight_measurement_left,sidelight_measurement_right,panel_sidelight_width,
      panel_sidelights,sidelight_specifications,transom_t_bar_size,transom_glass_type_code,transom_custom_glass_description,include_diagram_on_work_order,created_at,updated_at,created_by_user_id,updated_by_user_id
    ) VALUES (
      v_line_id,p_internal_job_id,(v_line->>'line_index')::integer,COALESCE(v_line->>'line_status','Active'),v_line->>'mode',
      NULLIF(v_line->>'door_type',''),v_line->>'config',v_line->>'width',v_line->>'height',NULLIF(v_line->>'custom_slab',''),
      NULLIF(v_line->>'custom_slab_width',''),NULLIF(v_line->>'custom_slab_height',''),NULLIF(v_line->>'hand',''),
      NULLIF(v_line->>'prep',''),NULLIF(v_line->>'glass',''),NULLIF(v_line->>'jamb_width',''),NULLIF(v_line->>'jamb_type',''),
      NULLIF(v_line->>'sill',''),NULLIF(v_line->>'weatherstrip',''),NULLIF(v_line->>'hinge_type',''),NULLIF(v_line->>'notes',''),
      COALESCE((v_line->>'qty')::integer,1),NULLIF(v_line->>'ro_width',''),NULLIF(v_line->>'ro_height',''),
      NULLIF(v_line->>'material',''),NULLIF(v_line->>'door_thickness',''),NULLIF(v_line->>'rip_jamb',''),
      NULLIF(v_line->>'glass_calc_status',''),NULLIF(v_line->>'glass_workorder_detail',''),NULLIF(v_line->>'vendor_copy_text',''),
      COALESCE(v_line->'glass_warnings','[]'::jsonb),COALESCE(v_line->'glass_blockers','[]'::jsonb),
      NULLIF(v_line->'glass_override','null'::jsonb),COALESCE(v_line->'glass_units','[]'::jsonb),NULLIF(v_line->'glass_calc','null'::jsonb),
      NULLIF(v_line->>'sidelight_type',''),NULLIF(v_line->>'sidelight_glass',''),NULLIF(v_line->>'transom_glass',''),
      NULLIF(v_line->>'sidelight_measurement_left',''),NULLIF(v_line->>'sidelight_measurement_right',''),
      NULLIF(v_line->>'panel_sidelight_width',''),COALESCE(v_line->'panel_sidelights','[]'::jsonb),COALESCE(NULLIF(v_line->'sidelight_specifications','null'::jsonb),'[]'::jsonb),
      NULLIF(v_line->>'transom_t_bar_size',''),NULLIF(v_line->>'transom_glass_type_code',''),NULLIF(v_line->>'transom_custom_glass_description',''),
      COALESCE((v_line->>'include_diagram_on_work_order')::boolean,true),v_now,v_now,v_actor,v_actor
    ) ON CONFLICT (line_id) DO UPDATE SET
      line_index=EXCLUDED.line_index,line_status=EXCLUDED.line_status,mode=EXCLUDED.mode,door_type=EXCLUDED.door_type,
      config=EXCLUDED.config,width=EXCLUDED.width,height=EXCLUDED.height,custom_slab=EXCLUDED.custom_slab,
      custom_slab_width=EXCLUDED.custom_slab_width,custom_slab_height=EXCLUDED.custom_slab_height,hand=EXCLUDED.hand,
      prep=EXCLUDED.prep,glass=EXCLUDED.glass,jamb_width=EXCLUDED.jamb_width,jamb_type=EXCLUDED.jamb_type,
      sill=EXCLUDED.sill,weatherstrip=EXCLUDED.weatherstrip,hinge_type=EXCLUDED.hinge_type,notes=EXCLUDED.notes,
      qty=EXCLUDED.qty,ro_width=EXCLUDED.ro_width,ro_height=EXCLUDED.ro_height,material=EXCLUDED.material,
      door_thickness=EXCLUDED.door_thickness,rip_jamb=EXCLUDED.rip_jamb,glass_calc_status=EXCLUDED.glass_calc_status,
      glass_workorder_detail=EXCLUDED.glass_workorder_detail,vendor_copy_text=EXCLUDED.vendor_copy_text,
      glass_warnings=EXCLUDED.glass_warnings,glass_blockers=EXCLUDED.glass_blockers,glass_override=EXCLUDED.glass_override,
      glass_units=EXCLUDED.glass_units,glass_calc=NULLIF(
    (COALESCE(EXCLUDED.glass_calc,'{}'::jsonb) - 'labelDoorId' - 'labelProductCode' - 'labelIndividualDoorIds' - 'labelSlabSku')
    || COALESCE((SELECT pg_catalog.jsonb_object_agg(entry.key,entry.value)
      FROM pg_catalog.jsonb_each(COALESCE(dg_native_job_lines.glass_calc,'{}'::jsonb)) AS entry
      WHERE entry.key IN ('labelDoorId','labelProductCode','labelIndividualDoorIds','labelSlabSku')),'{}'::jsonb), '{}'::jsonb),sidelight_type=EXCLUDED.sidelight_type,
      sidelight_glass=EXCLUDED.sidelight_glass,transom_glass=EXCLUDED.transom_glass,
      sidelight_measurement_left=EXCLUDED.sidelight_measurement_left,
      sidelight_measurement_right=EXCLUDED.sidelight_measurement_right,panel_sidelight_width=EXCLUDED.panel_sidelight_width,
      panel_sidelights=EXCLUDED.panel_sidelights,sidelight_specifications=EXCLUDED.sidelight_specifications,
      transom_t_bar_size=EXCLUDED.transom_t_bar_size,transom_glass_type_code=EXCLUDED.transom_glass_type_code,
      transom_custom_glass_description=EXCLUDED.transom_custom_glass_description,include_diagram_on_work_order=EXCLUDED.include_diagram_on_work_order,
      updated_at=EXCLUDED.updated_at,updated_by_user_id=EXCLUDED.updated_by_user_id;
  END LOOP;
  RETURN (SELECT pg_catalog.jsonb_build_object('job',pg_catalog.to_jsonb(job),
    'lines',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index)
      FROM public.dg_native_job_lines AS line WHERE line.internal_job_id=job.internal_job_id),'[]'::jsonb))
    FROM public.dg_native_jobs AS job WHERE job.internal_job_id=p_internal_job_id);
EXCEPTION
  WHEN unique_violation THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_identifier';
  WHEN check_violation OR not_null_violation OR invalid_text_representation THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
END;
END;
$function$;
REVOKE ALL ON FUNCTION dg_update_native_job(uuid,bigint,jsonb,jsonb) FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION dg_update_native_job(uuid,bigint,jsonb,jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION dg_update_native_job(uuid,bigint,jsonb,jsonb) TO authenticated;
CREATE OR REPLACE FUNCTION public.revise_production_flow_checkpoint(p_new_checkpoint_id uuid, p_production_date date, p_expected_checkpoint_id uuid, p_expected_revision_number integer, p_opening_carry_hours numeric, p_calculated_opening_carry_snapshot numeric DEFAULT NULL::numeric, p_calculation_version text DEFAULT NULL::text, p_note text DEFAULT NULL::text)
 RETURNS dg_production_flow_checkpoints
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid(); v_profile public.dg_user_profiles%ROWTYPE;
  v_today date := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
  v_note text := NULLIF(pg_catalog.btrim(p_note), ''); v_version text := NULLIF(pg_catalog.btrim(p_calculation_version), '');
  v_existing public.dg_production_flow_checkpoints%ROWTYPE; v_current public.dg_production_flow_checkpoints%ROWTYPE; v_prior public.dg_production_flow_checkpoints%ROWTYPE; v_result public.dg_production_flow_checkpoints%ROWTYPE;
  v_series_count bigint; v_row_count bigint; v_min_revision integer; v_max_revision integer;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.authentication_required'; END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles AS p WHERE p.user_id = v_actor;
  IF NOT FOUND OR NOT v_profile.active THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS p WHERE p.user_id = v_actor AND p.permission_key = 'production_checkpoints' AND p.access_level = 'use') THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.permission_required'; END IF;
  IF p_new_checkpoint_id IS NULL OR p_expected_checkpoint_id IS NULL OR p_expected_revision_number IS NULL OR p_production_date IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.invalid_request'; END IF;
  IF p_production_date > v_today THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.future_date_not_allowed'; END IF;
  IF p_opening_carry_hours IS NULL OR p_opening_carry_hours < 0 OR p_opening_carry_hours > 99999999.99
    OR p_calculated_opening_carry_snapshot < 0 OR p_calculated_opening_carry_snapshot > 99999999.99
  THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.invalid_carry_value'; END IF;
  IF p_opening_carry_hours <> pg_catalog.trunc(p_opening_carry_hours, 2) OR (p_calculated_opening_carry_snapshot IS NOT NULL AND p_calculated_opening_carry_snapshot <> pg_catalog.trunc(p_calculated_opening_carry_snapshot, 2)) THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.too_many_decimal_places'; END IF;
  IF pg_catalog.length(v_note) > 500 OR pg_catalog.length(v_version) > 500 THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.note_too_long'; END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint_command:' || p_new_checkpoint_id::text, 0));
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint:' || p_production_date::text, 0));
  SELECT * INTO v_existing FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = p_new_checkpoint_id;
  IF FOUND THEN
    SELECT * INTO v_prior FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = v_existing.supersedes_checkpoint_id;
    IF v_existing.recorded_by_user_id IS DISTINCT FROM v_actor OR v_existing.production_date IS DISTINCT FROM p_production_date
      OR v_existing.supersedes_checkpoint_id IS DISTINCT FROM p_expected_checkpoint_id OR v_existing.revision_number IS DISTINCT FROM p_expected_revision_number + 1
      OR v_existing.opening_carry_hours IS DISTINCT FROM p_opening_carry_hours OR v_existing.calculated_opening_carry_snapshot IS DISTINCT FROM p_calculated_opening_carry_snapshot
      OR v_existing.adjustment_hours_snapshot IS DISTINCT FROM (
        CASE
          WHEN p_calculated_opening_carry_snapshot IS NULL THEN NULL
          ELSE p_opening_carry_hours - p_calculated_opening_carry_snapshot
        END
      )
      OR v_existing.calculation_version IS DISTINCT FROM v_version OR v_existing.note IS DISTINCT FROM v_note OR v_existing.confirmed_at IS NULL
      OR NOT FOUND OR v_prior.revision_number IS DISTINCT FROM p_expected_revision_number OR v_prior.confirmed_at IS NULL
    THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.command_uuid_collision'; END IF;
    RETURN v_existing;
  END IF;
  SELECT count(DISTINCT c.checkpoint_series_id), count(*), min(c.revision_number), max(c.revision_number)
    INTO v_series_count, v_row_count, v_min_revision, v_max_revision
    FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date;
  IF v_row_count = 0 THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.not_found'; END IF;
  IF v_series_count <> 1 OR v_min_revision <> 1 OR v_row_count <> v_max_revision THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  SELECT * INTO v_current FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date AND c.checkpoint_status = 'confirmed' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.not_found'; END IF;
  IF v_current.revision_number <> v_max_revision THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  IF v_current.checkpoint_id IS DISTINCT FROM p_expected_checkpoint_id OR v_current.revision_number IS DISTINCT FROM p_expected_revision_number THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.stale_revision'; END IF;
  UPDATE public.dg_production_flow_checkpoints AS c SET checkpoint_status = 'superseded', superseded_by_checkpoint_id = p_new_checkpoint_id WHERE c.checkpoint_id = v_current.checkpoint_id;
  INSERT INTO public.dg_production_flow_checkpoints (checkpoint_id, checkpoint_series_id, production_date, opening_carry_hours, checkpoint_status, revision_number, supersedes_checkpoint_id, calculated_opening_carry_snapshot, adjustment_hours_snapshot, calculation_version, note, recorded_by_user_id, actor_type, confirmed_at, confirmed_by_user_id, source_system)
  VALUES (p_new_checkpoint_id, v_current.checkpoint_series_id, p_production_date, p_opening_carry_hours, 'confirmed', v_current.revision_number + 1, v_current.checkpoint_id, p_calculated_opening_carry_snapshot, CASE WHEN p_calculated_opening_carry_snapshot IS NULL THEN NULL ELSE p_opening_carry_hours - p_calculated_opening_carry_snapshot END, v_version, v_note, v_actor, 'office_user', pg_catalog.clock_timestamp(), v_actor, 'doorgo_office') RETURNING * INTO v_result;
  RETURN v_result;
END;
END;
$function$;
REVOKE ALL ON FUNCTION revise_production_flow_checkpoint(uuid,date,uuid,integer,numeric,numeric,text,text) FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION revise_production_flow_checkpoint(uuid,date,uuid,integer,numeric,numeric,text,text) TO postgres;
GRANT EXECUTE ON FUNCTION revise_production_flow_checkpoint(uuid,date,uuid,integer,numeric,numeric,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION revise_production_flow_checkpoint(uuid,date,uuid,integer,numeric,numeric,text,text) TO service_role;
CREATE OR REPLACE FUNCTION public.sync_native_job_calendar_obligations()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=COALESCE(auth.uid(),NEW.updated_by_user_id);v_now timestamptz:=pg_catalog.clock_timestamp();v_order bigint;v_booking public.dg_production_bookings%ROWTYPE;
  v_item public.dg_calendar_items%ROWTYPE;v_date date;v_type text;v_event uuid;
BEGIN
  IF NOT EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=NEW.internal_job_id) AND NOT EXISTS(SELECT 1 FROM public.dg_production_bookings h WHERE h.linked_internal_job_id=NEW.internal_job_id AND h.completed_at IS NOT NULL AND h.deleted_at IS NULL AND h.cancelled_at IS NULL) THEN
  -- A positive-hours Job first becomes a Production obligation when Shop Date is set. Once present, clearing the date keeps it in Needs Attention.
  SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.linked_internal_job_id=NEW.internal_job_id AND b.booking_kind='production'
    AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.completed_at IS NULL AND b.status='active' AND b.schedule_status='confirmed'
    AND b.board_visible IS DISTINCT FROM false ORDER BY b.updated_at DESC NULLS LAST LIMIT 1 FOR UPDATE;
  IF NOT FOUND THEN
    SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.job_id=NEW.visible_identifier AND b.booking_kind='production'
      AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.completed_at IS NULL AND b.status='active' AND b.schedule_status='confirmed'
      AND b.board_visible IS DISTINCT FROM false ORDER BY b.updated_at DESC NULLS LAST LIMIT 1 FOR UPDATE;
    IF FOUND THEN UPDATE public.dg_production_bookings SET linked_internal_job_id=NEW.internal_job_id WHERE booking_id=v_booking.booking_id;END IF;
  END IF;
  IF FOUND THEN
    IF public.parse_production_booking_date(v_booking.production_date) IS DISTINCT FROM NEW.shop_date THEN
      PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(NEW.shop_date::text,'needs_attention'),0));
      SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM NEW.shop_date AND b.booking_id<>v_booking.booking_id UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM NEW.shop_date AND i.deleted_at IS NULL)x;
      v_event:=extensions.gen_random_uuid();
      UPDATE public.dg_production_bookings SET job_id=NEW.visible_identifier,title=COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),title),production_date=NEW.shop_date::text,
        shop_hours=NEW.shop_hours,salesperson=NEW.salesperson,day_order=v_order,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=v_booking.booking_id;
      INSERT INTO public.dg_production_booking_moves(move_id,command_id,booking_id,from_production_date,to_production_date,shop_hours_snapshot,actor_user_id,actor_display_name_snapshot,moved_at,original_updated_at_snapshot,wholly_unstarted_acknowledged,source_system,created_at,action_type,reason,destination_was_closed,closed_date_override_acknowledged)
      VALUES(v_event,v_event,v_booking.booking_id,public.parse_production_booking_date(v_booking.production_date),NEW.shop_date,NEW.shop_hours,v_actor,'DoorGo Jobs',v_now,v_booking.updated_at,true,'doorgo_native',v_now,CASE WHEN NEW.shop_date IS NULL THEN 'unschedule' WHEN v_booking.production_date IS NULL THEN 'schedule' ELSE 'reschedule' END,NULL,false,false);
    ELSE UPDATE public.dg_production_bookings SET job_id=NEW.visible_identifier,title=COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),title),shop_hours=NEW.shop_hours,salesperson=NEW.salesperson,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=v_booking.booking_id;END IF;
  ELSIF NEW.shop_date IS NOT NULL AND COALESCE(NEW.shop_hours,0)>0
   AND NOT EXISTS(SELECT 1 FROM public.dg_production_bookings history
     WHERE (history.linked_internal_job_id=NEW.internal_job_id
       OR (history.linked_internal_job_id IS NULL AND history.job_id=NEW.visible_identifier))
       AND history.booking_kind='production' AND history.completed_at IS NOT NULL
       AND history.deleted_at IS NULL AND history.cancelled_at IS NULL)
   THEN

    -- dg02_renumber: preserve completed appointments on an unchanged Shop Date.
    IF TG_OP='UPDATE' AND OLD.biztrack_sales_order IS NOT NULL AND OLD.biztrack_sales_order IS DISTINCT FROM NEW.biztrack_sales_order
      AND OLD.shop_date IS NOT DISTINCT FROM NEW.shop_date THEN RETURN NEW; END IF;
    INSERT INTO public.dg_production_bookings(booking_id,job_id,title,production_date,shop_hours,salesperson,status,source,created_at,updated_at,raw_booking,schedule_status,booking_kind,board_visible,all_day,calendar_sync_state,locked,created_by,updated_by,source_system,linked_internal_job_id)
    VALUES('native-'||extensions.gen_random_uuid()::text,NEW.visible_identifier,COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),NEW.visible_identifier),NEW.shop_date::text,NEW.shop_hours,NEW.salesperson,'active','DoorGo Jobs',v_now,v_now,'{}'::jsonb,'confirmed','production',true,true,'native',false,v_actor::text,v_actor::text,'doorgo_native',NEW.internal_job_id);
  END IF;

  END IF; -- managed production is owned by allocation operations
  IF NEW.fulfillment_plan IN ('Delivery','Customer Pickup') THEN
    v_type:=CASE NEW.fulfillment_plan WHEN 'Delivery' THEN 'delivery' ELSE 'customer_pickup' END;
    v_date:=CASE NEW.fulfillment_plan WHEN 'Delivery' THEN NEW.delivery_date ELSE NEW.customer_pickup_date END;
    SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.linked_internal_job_id=NEW.internal_job_id AND i.item_type IN('delivery','customer_pickup') AND i.deleted_at IS NULL AND i.completed_at IS NULL ORDER BY i.updated_at DESC LIMIT 1 FOR UPDATE;
    IF FOUND THEN
      IF v_item.scheduled_date IS DISTINCT FROM v_date THEN
        PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(v_date::text,'needs_attention'),0));
        SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM v_date UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM v_date AND i.deleted_at IS NULL AND i.item_id<>v_item.item_id)x;
      ELSE v_order:=v_item.day_order;END IF;
      IF v_item.item_type IS DISTINCT FROM v_type OR v_item.scheduled_date IS DISTINCT FROM v_date OR v_item.customer_name IS DISTINCT FROM COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),v_item.customer_name) OR v_item.sales_order IS DISTINCT FROM NEW.biztrack_sales_order OR v_item.salesperson IS DISTINCT FROM NEW.salesperson THEN
        UPDATE public.dg_calendar_items SET item_type=v_type,scheduled_date=v_date,day_order=v_order,customer_name=COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),customer_name),sales_order=NEW.biztrack_sales_order,salesperson=NEW.salesperson,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=v_item.item_id;
      END IF;
      IF v_item.item_type IS DISTINCT FROM v_type OR v_item.scheduled_date IS DISTINCT FROM v_date THEN v_event:=extensions.gen_random_uuid();INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,detail) VALUES(v_event,v_item.item_id,CASE WHEN v_date IS NULL THEN 'unschedule' WHEN v_item.scheduled_date IS NULL THEN 'schedule' ELSE 'reschedule' END,v_item.scheduled_date,v_date,v_item.day_order,v_order,v_actor,v_now,pg_catalog.jsonb_build_object('from_type',v_item.item_type,'to_type',v_type,'source','native_job'));END IF;
    ELSE
      PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(v_date::text,'needs_attention'),0));
      SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM v_date UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM v_date AND i.deleted_at IS NULL)x;
  
    -- dg02_renumber: do not resurrect unchanged fulfillment appointments.
    IF TG_OP='UPDATE' AND OLD.biztrack_sales_order IS NOT NULL AND OLD.biztrack_sales_order IS DISTINCT FROM NEW.biztrack_sales_order
      AND ROW(OLD.fulfillment_plan,OLD.delivery_date,OLD.customer_pickup_date) IS NOT DISTINCT FROM ROW(NEW.fulfillment_plan,NEW.delivery_date,NEW.customer_pickup_date)
    THEN RETURN NEW; END IF;
    INSERT INTO public.dg_calendar_items(item_type,scheduled_date,linked_internal_job_id,order_family_key,customer_name,sales_order,salesperson,day_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
      VALUES(v_type,v_date,NEW.internal_job_id,COALESCE(NEW.biztrack_sales_order,NEW.visible_identifier),COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),NEW.visible_identifier),NEW.biztrack_sales_order,NEW.salesperson,v_order,v_now,v_now,v_actor,v_actor) RETURNING * INTO v_item;
      v_event:=extensions.gen_random_uuid();INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,to_scheduled_date,to_day_order,actor_user_id,occurred_at,detail) VALUES(v_event,v_item.item_id,'create',v_date,v_order,v_actor,v_now,'{"source":"native_job"}'::jsonb);
    END IF;
  END IF;
  RETURN NEW;
END;$function$;
REVOKE ALL ON FUNCTION sync_native_job_calendar_obligations() FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION sync_native_job_calendar_obligations() TO postgres;
GRANT EXECUTE ON FUNCTION sync_native_job_calendar_obligations() TO service_role;
CREATE OR REPLACE FUNCTION public.sync_native_job_shop_date_to_production()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_booking public.dg_production_bookings%ROWTYPE;v_actor uuid:=auth.uid();v_now timestamptz:=pg_catalog.clock_timestamp();v_order bigint;v_move uuid:=extensions.gen_random_uuid();v_name text;
BEGIN
  IF EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=NEW.internal_job_id) THEN RETURN NEW; END IF;
  IF NEW.shop_date IS NOT DISTINCT FROM OLD.shop_date THEN RETURN NEW;END IF;
  SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.job_id IN(OLD.visible_identifier,NEW.visible_identifier) AND b.booking_kind='production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL ORDER BY b.updated_at DESC NULLS LAST LIMIT 1 FOR UPDATE;
  IF FOUND AND v_booking.completed_at IS NOT NULL THEN RETURN NEW; END IF;
  IF NOT FOUND OR public.parse_production_booking_date(v_booking.production_date) IS NOT DISTINCT FROM NEW.shop_date THEN RETURN NEW;END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(NEW.shop_date::text,'needs_attention'),0));
  SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM NEW.shop_date AND b.booking_id<>v_booking.booking_id UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM NEW.shop_date AND i.deleted_at IS NULL)x;
  SELECT COALESCE(NULLIF(pg_catalog.btrim(p.display_name),''),'DoorGo') INTO v_name FROM public.dg_user_profiles p WHERE p.user_id=v_actor;
  UPDATE public.dg_production_bookings SET job_id=NEW.visible_identifier,production_date=CASE WHEN NEW.shop_date IS NULL THEN NULL ELSE NEW.shop_date::text END,day_order=v_order,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=v_booking.booking_id;
  INSERT INTO public.dg_production_booking_moves(move_id,command_id,booking_id,from_production_date,to_production_date,shop_hours_snapshot,actor_user_id,actor_display_name_snapshot,moved_at,original_updated_at_snapshot,wholly_unstarted_acknowledged,source_system,created_at,action_type,reason,destination_was_closed,closed_date_override_acknowledged)
  VALUES(v_move,v_move,v_booking.booking_id,public.parse_production_booking_date(v_booking.production_date),NEW.shop_date,v_booking.shop_hours,v_actor,COALESCE(v_name,'DoorGo'),v_now,v_booking.updated_at,true,'doorgo_native',v_now,CASE WHEN NEW.shop_date IS NULL THEN 'unschedule' WHEN v_booking.production_date IS NULL THEN 'schedule' ELSE 'reschedule' END,NULL,false,false);
  RETURN NEW;
END; $function$;
REVOKE ALL ON FUNCTION sync_native_job_shop_date_to_production() FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION sync_native_job_shop_date_to_production() TO postgres;
GRANT EXECUTE ON FUNCTION sync_native_job_shop_date_to_production() TO service_role;
CREATE OR REPLACE FUNCTION public.void_production_flow_checkpoint(p_void_checkpoint_id uuid, p_production_date date, p_expected_checkpoint_id uuid, p_expected_revision_number integer, p_note text)
 RETURNS dg_production_flow_checkpoints
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid(); v_profile public.dg_user_profiles%ROWTYPE;
  v_today date := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
  v_note text := NULLIF(pg_catalog.btrim(p_note), '');
  v_existing public.dg_production_flow_checkpoints%ROWTYPE; v_current public.dg_production_flow_checkpoints%ROWTYPE; v_prior public.dg_production_flow_checkpoints%ROWTYPE; v_result public.dg_production_flow_checkpoints%ROWTYPE;
  v_series_count bigint; v_row_count bigint; v_min_revision integer; v_max_revision integer;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.authentication_required'; END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles AS p WHERE p.user_id = v_actor;
  IF NOT FOUND OR NOT v_profile.active THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS p WHERE p.user_id = v_actor AND p.permission_key = 'production_checkpoints' AND p.access_level = 'use') THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.permission_required'; END IF;
  IF p_void_checkpoint_id IS NULL OR p_expected_checkpoint_id IS NULL OR p_expected_revision_number IS NULL OR p_production_date IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.invalid_request'; END IF;
  IF p_production_date > v_today THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.future_date_not_allowed'; END IF;
  IF v_note IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.note_required'; END IF;
  IF pg_catalog.length(v_note) > 500 THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.note_too_long'; END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint_command:' || p_void_checkpoint_id::text, 0));
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint:' || p_production_date::text, 0));
  SELECT * INTO v_existing FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = p_void_checkpoint_id;
  IF FOUND THEN
    SELECT * INTO v_prior FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = v_existing.supersedes_checkpoint_id;
    IF v_existing.recorded_by_user_id IS DISTINCT FROM v_actor OR v_existing.production_date IS DISTINCT FROM p_production_date
      OR v_existing.supersedes_checkpoint_id IS DISTINCT FROM p_expected_checkpoint_id OR v_existing.revision_number IS DISTINCT FROM p_expected_revision_number + 1
      OR v_existing.note IS DISTINCT FROM v_note OR v_existing.confirmed_at IS NOT NULL OR NOT FOUND
      OR v_prior.revision_number IS DISTINCT FROM p_expected_revision_number
      OR v_existing.opening_carry_hours IS DISTINCT FROM v_prior.opening_carry_hours
      OR v_existing.calculated_opening_carry_snapshot IS DISTINCT FROM v_prior.calculated_opening_carry_snapshot
      OR v_existing.adjustment_hours_snapshot IS DISTINCT FROM v_prior.adjustment_hours_snapshot
      OR v_existing.calculation_version IS DISTINCT FROM v_prior.calculation_version
    THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.command_uuid_collision'; END IF;
    RETURN v_existing;
  END IF;
  SELECT count(DISTINCT c.checkpoint_series_id), count(*), min(c.revision_number), max(c.revision_number)
    INTO v_series_count, v_row_count, v_min_revision, v_max_revision
    FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date;
  IF v_row_count = 0 THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.not_found'; END IF;
  IF v_series_count <> 1 OR v_min_revision <> 1 OR v_row_count <> v_max_revision THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  SELECT * INTO v_current FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date AND c.checkpoint_status = 'confirmed' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.not_found'; END IF;
  IF v_current.revision_number <> v_max_revision THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  IF v_current.checkpoint_id IS DISTINCT FROM p_expected_checkpoint_id OR v_current.revision_number IS DISTINCT FROM p_expected_revision_number THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.stale_revision'; END IF;
  UPDATE public.dg_production_flow_checkpoints AS c SET checkpoint_status = 'superseded', superseded_by_checkpoint_id = p_void_checkpoint_id WHERE c.checkpoint_id = v_current.checkpoint_id;
  INSERT INTO public.dg_production_flow_checkpoints (checkpoint_id, checkpoint_series_id, production_date, opening_carry_hours, checkpoint_status, revision_number, supersedes_checkpoint_id, calculated_opening_carry_snapshot, adjustment_hours_snapshot, calculation_version, note, recorded_by_user_id, actor_type, confirmed_at, confirmed_by_user_id, source_system)
  VALUES (p_void_checkpoint_id, v_current.checkpoint_series_id, p_production_date, v_current.opening_carry_hours, 'voided', v_current.revision_number + 1, v_current.checkpoint_id, v_current.calculated_opening_carry_snapshot, v_current.adjustment_hours_snapshot, v_current.calculation_version, v_note, v_actor, 'office_user', NULL, NULL, 'doorgo_office') RETURNING * INTO v_result;
  RETURN v_result;
END;
END;
$function$;
REVOKE ALL ON FUNCTION void_production_flow_checkpoint(uuid,date,uuid,integer,text) FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION void_production_flow_checkpoint(uuid,date,uuid,integer,text) TO postgres;
GRANT EXECUTE ON FUNCTION void_production_flow_checkpoint(uuid,date,uuid,integer,text) TO authenticated;
GRANT EXECUTE ON FUNCTION void_production_flow_checkpoint(uuid,date,uuid,integer,text) TO service_role;
CREATE OR REPLACE FUNCTION public.dg_load_shop_time_rates()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  location_key text;
  current_rates jsonb;
begin
  perform public.dg_require_business_access();
  select public.dg_sales_roster_location(company_location) into location_key
  from public.dg_user_profiles where user_id = auth.uid() and active and not must_change_password;
  if not found or not exists (
    select 1 from public.dg_user_permissions where user_id = auth.uid()
      and ((permission_key in ('jobs', 'settings') and access_level in ('view', 'use'))
           or (permission_key = 'administration' and access_level = 'use'))
  ) then raise exception 'shop_time.permission_required'; end if;

  select jsonb_build_object('revision', revision, 'rates', rates - 'eightFootDoor') into current_rates
  from public.dg_shop_time_rate_versions where company_location = location_key order by revision desc limit 1;
  return coalesce(current_rates, jsonb_build_object('revision', 0, 'rates', '{"exteriorSingle":60,"exteriorDouble":90,"interiorSingle":15,"interiorDouble":30,"pocket":15,"bypass":15,"firstSidelight":120,"additionalSidelight":90,"transom":30,"transomWithSidelights":60,"multipointSingle":90,"multipointDouble":120,"cutToRoSingle":30,"cutToRoDouble":45,"ripJamb":15,"singleDrill":0,"doubleDrill":0}'::jsonb));
end;
$function$;
REVOKE ALL ON FUNCTION dg_load_shop_time_rates() FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION dg_load_shop_time_rates() TO postgres;
GRANT EXECUTE ON FUNCTION dg_load_shop_time_rates() TO authenticated;
CREATE OR REPLACE FUNCTION public.dg_load_shop_time_rates_with_height()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE result jsonb; minutes jsonb; location_key text;
BEGIN
 result:=public.dg_load_shop_time_rates(); -- Existing authentication/access/location checks.
 SELECT public.dg_sales_roster_location(company_location) INTO location_key
 FROM public.dg_user_profiles WHERE user_id=auth.uid();
 SELECT rates->'eightFootDoor' INTO minutes FROM public.dg_shop_time_rate_versions
 WHERE company_location=location_key AND revision=(result->>'revision')::bigint;
 RETURN jsonb_set(result,'{rates}',(result->'rates')||jsonb_build_object('eightFootDoor',coalesce(minutes,'5'::jsonb)));
END;$function$;
REVOKE ALL ON FUNCTION dg_load_shop_time_rates_with_height() FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION dg_load_shop_time_rates_with_height() TO postgres;
GRANT EXECUTE ON FUNCTION dg_load_shop_time_rates_with_height() TO authenticated;
CREATE OR REPLACE FUNCTION public.dg_change_production_allocation(p_command_id uuid, p_job_id uuid, p_expected_revision bigint, p_operation text, p_input jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET lock_timeout TO '5s'
AS $function$
DECLARE actor uuid:=auth.uid(); j public.dg_native_jobs%ROWTYPE; plan public.dg_production_plans%ROWTYPE;
 b public.dg_production_bookings%ROWTYPE; child public.dg_production_bookings%ROWTYPE;
 event public.dg_production_allocation_events%ROWTYPE; req jsonb; before_rows jsonb; after_rows jsonb; result jsonb;
 hours numeric; dest date; new_id text; order_value bigint; now_at timestamptz:=clock_timestamp();
 cp public.dg_production_flow_checkpoints%ROWTYPE; receipts jsonb; token text; origin date; covered numeric; before_id text; affected_hours numeric; source_receipts jsonb; retired jsonb; public_rows jsonb; original_job jsonb; original_plan jsonb; missing_tokens text[]:='{}';
BEGIN
 PERFORM public.dg_require_business_access();
 IF actor IS NULL OR NOT EXISTS(SELECT 1 FROM public.dg_user_profiles WHERE user_id=actor AND active AND NOT must_change_password)
 THEN RAISE EXCEPTION 'production_allocations.authentication_required'; END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=actor AND ((permission_key='calendar' AND access_level='use') OR (permission_key='production' AND access_level='use' AND p_operation IN('complete','reopen'))))
 THEN RAISE EXCEPTION 'production_allocations.permission_required'; END IF;
 IF p_operation IS NULL OR p_operation NOT IN('start','split','partial','complete','reopen','edit','move','add','retire','recover') OR p_command_id IS NULL OR p_job_id IS NULL OR p_expected_revision IS NULL OR p_expected_revision<0 OR jsonb_typeof(p_input) IS DISTINCT FROM 'object' OR octet_length(p_input::text)>65536
 THEN RAISE EXCEPTION 'production_allocations.invalid_request'; END IF;
 req:=jsonb_build_object('operation',p_operation,'input',p_input,'revision',p_expected_revision);
 PERFORM pg_advisory_xact_lock(hashtextextended('production_allocation_command:'||p_command_id::text,0));
 SELECT * INTO event FROM public.dg_production_allocation_events WHERE command_id=p_command_id;
 IF FOUND THEN
  IF event.job_id IS DISTINCT FROM p_job_id OR event.actor_id IS DISTINCT FROM actor OR event.request IS DISTINCT FROM req
  THEN RAISE EXCEPTION 'production_allocations.command_conflict'; END IF;
  RETURN event.result;
 END IF;
 SELECT * INTO j FROM public.dg_native_jobs WHERE internal_job_id=p_job_id AND archived_at IS NULL FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'production_allocations.not_found'; END IF;
 PERFORM 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id ORDER BY booking_id FOR UPDATE;
 SELECT * INTO plan FROM public.dg_production_plans WHERE job_id=p_job_id FOR UPDATE;
 IF NOT FOUND THEN
  IF p_expected_revision<>0 THEN RAISE EXCEPTION 'production_allocations.stale_revision'; END IF;
  INSERT INTO public.dg_production_plans(job_id,total_hours) VALUES(p_job_id,COALESCE(j.shop_hours,0)) RETURNING * INTO plan;
 ELSE
  IF plan.revision<>p_expected_revision THEN RAISE EXCEPTION 'production_allocations.stale_revision'; END IF;
 END IF;
 IF (p_input->>'jobRevision')::bigint IS DISTINCT FROM j.revision THEN RAISE EXCEPTION 'production_allocations.stale_job'; END IF;
 now_at:=clock_timestamp();original_job:=to_jsonb(j);original_plan:=to_jsonb(plan);
 SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY booking_id),'[]') INTO before_rows FROM public.dg_production_bookings x WHERE linked_internal_job_id=p_job_id;
 INSERT INTO public.dg_production_allocation_context VALUES(txid_current(),p_job_id);
 UPDATE public.dg_production_bookings SET allocation_managed=true WHERE linked_internal_job_id=p_job_id AND NOT allocation_managed;
 IF p_operation='start' THEN
  UPDATE public.dg_production_plans SET started_at=COALESCE(started_at,now_at),started_by=COALESCE(started_by,actor) WHERE job_id=p_job_id;
 ELSE
  SELECT * INTO b FROM public.dg_production_bookings WHERE booking_id=p_input->>'bookingId' AND linked_internal_job_id=p_job_id
   AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND status='active' AND schedule_status='confirmed' AND board_visible IS DISTINCT FROM false;
  IF NOT FOUND OR b.locked THEN RAISE EXCEPTION 'production_allocations.ineligible'; END IF;
  IF (p_input->>'updatedAt')::timestamptz IS DISTINCT FROM b.updated_at THEN RAISE EXCEPTION 'production_allocations.stale_booking'; END IF;
  IF p_operation IN('partial','complete','reopen') AND public.parse_production_booking_date(b.production_date) IS NULL THEN RAISE EXCEPTION 'production_allocations.ineligible'; END IF;
  IF p_operation NOT IN('split','partial','complete','reopen','edit','move','add','retire','recover') THEN RAISE EXCEPTION 'production_allocations.invalid_operation'; END IF;
  IF b.completed_at IS NOT NULL AND p_operation NOT IN('reopen','add','recover') THEN RAISE EXCEPTION 'production_allocations.completed'; END IF;
  IF p_input ? 'date' AND COALESCE(p_input->>'date','')<>'' AND (p_input->>'date')!~'^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN RAISE EXCEPTION 'production_allocations.invalid_date'; END IF;
  dest:=CASE WHEN p_input ? 'date' THEN NULLIF(p_input->>'date','')::date ELSE public.parse_production_booking_date(b.production_date) END;
  hours:=CASE WHEN p_input ? 'hours' THEN (p_input->>'hours')::numeric ELSE b.shop_hours END;
  IF hours IS NULL OR hours<=0 OR hours>99999999 OR round(hours,2)<>hours THEN RAISE EXCEPTION 'production_allocations.invalid_hours'; END IF;
  IF p_operation IN('split','partial') AND hours>=b.shop_hours THEN RAISE EXCEPTION 'production_allocations.invalid_split'; END IF;
  IF p_operation='reopen' AND (b.completed_at IS NULL OR NULLIF(btrim(p_input->>'reason'),'') IS NULL OR length(p_input->>'reason')>500) THEN RAISE EXCEPTION 'production_allocations.reason_required'; END IF;
  IF dest IS NOT NULL AND EXISTS(SELECT 1 FROM public.load_effective_daily_capacity(dest,dest+1) capacity WHERE capacity.is_closed)
   AND (dest IS DISTINCT FROM public.parse_production_booking_date(b.production_date) OR p_operation='add') AND (p_input->>'closedAcknowledged')::boolean IS DISTINCT FROM true
  THEN RAISE EXCEPTION 'production_allocations.closed_date'; END IF;
  -- Potential overlap only when work crosses a positive confirmed Actual Carry boundary.
  -- Receipts are attached to workload and copied proportionally to descendants, never to an extra allocation.
  origin:=COALESCE(b.allocation_origin_date,public.parse_production_booking_date(b.production_date));
  source_receipts:=b.allocation_carry_receipts;
  receipts:=source_receipts;
  affected_hours:=CASE WHEN p_operation IN('split','partial') THEN b.shop_hours-hours WHEN p_operation IN('edit','recover') THEN hours ELSE b.shop_hours END;
  IF p_operation IN('edit','recover') AND hours IS DISTINCT FROM b.shop_hours THEN receipts:='{}';source_receipts:='{}'; END IF;
  IF (dest IS DISTINCT FROM public.parse_production_booking_date(b.production_date) OR (p_operation IN('edit','recover') AND hours IS DISTINCT FROM b.shop_hours)) AND dest IS NOT NULL AND origin IS NOT NULL THEN
   FOR cp IN SELECT * FROM public.dg_production_flow_checkpoints WHERE checkpoint_status='confirmed'
      AND opening_carry_hours>0 AND production_date>origin AND production_date<=dest ORDER BY production_date FOR SHARE LOOP
    token:=cp.checkpoint_id::text||':'||cp.revision_number::text;
    covered:=COALESCE((receipts->>token)::numeric,0);
    IF covered<affected_hours THEN
      IF NOT COALESCE(p_input->'carryAcknowledgements','[]') ? token THEN
        missing_tokens:=array_append(missing_tokens,token);
      END IF;
      receipts:=jsonb_set(receipts,ARRAY[token],to_jsonb(affected_hours));
    END IF;
   END LOOP;
  END IF;
  IF cardinality(missing_tokens)>0 THEN RAISE EXCEPTION USING MESSAGE='production_allocations.potential_carry_overlap',DETAIL=to_jsonb(missing_tokens)::text; END IF;
  -- Changed workload invalidates inherited coverage; same-day order never touches it.

  PERFORM pg_advisory_xact_lock(hashtextextended('dg_calendar_order:'||COALESCE(dest::text,'needs_attention'),0));
  SELECT COALESCE(max(z.day_order),0)+1024 INTO order_value FROM (
   SELECT day_order FROM public.dg_production_bookings WHERE public.parse_production_booking_date(production_date) IS NOT DISTINCT FROM dest
    AND deleted_at IS NULL AND cancelled_at IS NULL AND booking_id<>b.booking_id
   UNION ALL SELECT day_order FROM public.dg_calendar_items WHERE scheduled_date IS NOT DISTINCT FROM dest AND deleted_at IS NULL) z;
  IF dest IS NOT DISTINCT FROM public.parse_production_booking_date(b.production_date) AND p_operation NOT IN('split','partial','add') THEN order_value:=b.day_order; END IF;
  before_id:=NULLIF(p_input->>'beforeId','');
  IF before_id IS NOT NULL THEN
   -- Exact neighbour identity/date is checked, then existing day-order spacing is respected.
   PERFORM pg_advisory_xact_lock(hashtextextended('dg_calendar_order:'||COALESCE(dest::text,'needs_attention'),0));
   SELECT x.day_order INTO order_value FROM (
    SELECT booking_id AS id,day_order FROM public.dg_production_bookings WHERE public.parse_production_booking_date(production_date) IS NOT DISTINCT FROM dest AND deleted_at IS NULL AND cancelled_at IS NULL
    UNION ALL SELECT 'item:'||item_id::text,day_order FROM public.dg_calendar_items WHERE scheduled_date IS NOT DISTINCT FROM dest AND deleted_at IS NULL) x WHERE x.id=before_id;
   IF NOT FOUND THEN RAISE EXCEPTION 'production_allocations.stale_order'; END IF;
   UPDATE public.dg_production_bookings SET day_order=day_order+1024 WHERE public.parse_production_booking_date(production_date) IS NOT DISTINCT FROM dest AND day_order>=order_value AND deleted_at IS NULL;
   UPDATE public.dg_calendar_items SET day_order=day_order+1024 WHERE scheduled_date IS NOT DISTINCT FROM dest AND day_order>=order_value AND deleted_at IS NULL;
  END IF;
  IF p_operation='add' THEN
   IF hours>plan.total_hours-COALESCE((SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND deleted_at IS NULL AND cancelled_at IS NULL),0) THEN RAISE EXCEPTION 'production_allocations.no_unallocated_hours'; END IF;
   child:=b;child.booking_id:='allocation-'||extensions.gen_random_uuid()::text;child.shop_hours:=hours;child.production_date:=dest::text;child.day_order:=order_value;child.completed_at:=NULL;child.calendar_id:=NULL;child.calendar_event_id:=NULL;child.mirrored_at:=now_at;child.source_system:='doorgo_native';child.source:='DoorGo Calendar';child.calendar_sync_state:='native';child.last_calendar_sync_at:=NULL;child.raw_booking:=jsonb_build_object('productionAllocationParent',b.booking_id);child.created_by:=actor::text;child.all_day:=true;child.start_time:=NULL;child.end_time:=NULL;child.created_at:=now_at;child.updated_at:=now_at;child.updated_by:=actor::text;child.allocation_origin_date:=dest;child.allocation_carry_receipts:='{}';
   INSERT INTO public.dg_production_bookings SELECT (child).*;
  ELSIF p_operation IN('split','partial') THEN
   new_id:='allocation-'||extensions.gen_random_uuid()::text;
   child:=b;child.booking_id:=new_id;child.shop_hours:=b.shop_hours-hours;child.production_date:=dest::text;
   child.day_order:=order_value;
   child.calendar_id:=NULL;child.calendar_event_id:=NULL;child.mirrored_at:=now_at;child.source_system:='doorgo_native';child.source:='DoorGo Calendar';child.calendar_sync_state:='native';child.last_calendar_sync_at:=NULL;child.raw_booking:=jsonb_build_object('productionAllocationParent',b.booking_id);child.created_by:=actor::text;child.all_day:=true;child.start_time:=NULL;child.end_time:=NULL;
   child.created_at:=now_at;child.updated_at:=now_at;child.updated_by:=actor::text;child.completed_at:=NULL;
   child.allocation_origin_date:=origin;
   SELECT COALESCE(jsonb_object_agg(key,to_jsonb(LEAST(value::text::numeric,child.shop_hours))),'{}') INTO child.allocation_carry_receipts FROM jsonb_each(receipts);
   INSERT INTO public.dg_production_bookings SELECT (child).*;
   SELECT COALESCE(jsonb_object_agg(key,to_jsonb(LEAST(value::text::numeric,hours))),'{}') INTO receipts FROM jsonb_each(source_receipts);
   UPDATE public.dg_production_bookings SET shop_hours=hours,completed_at=CASE WHEN p_operation='partial' THEN now_at ELSE completed_at END,
    allocation_origin_date=origin,allocation_carry_receipts=receipts,updated_at=now_at,updated_by=actor::text WHERE booking_id=b.booking_id;
  ELSIF p_operation IN('complete','reopen') THEN
   UPDATE public.dg_production_bookings SET completed_at=CASE WHEN p_operation='complete' THEN now_at ELSE NULL END,allocation_carry_receipts=CASE WHEN p_operation='reopen' THEN '{}'::jsonb ELSE allocation_carry_receipts END,updated_at=now_at,updated_by=actor::text WHERE booking_id=b.booking_id;
  ELSIF p_operation='retire' THEN
   UPDATE public.dg_production_bookings SET deleted_at=now_at,updated_at=now_at,updated_by=actor::text WHERE booking_id=b.booking_id;
  ELSIF p_operation IN('move','edit') THEN
   UPDATE public.dg_production_bookings SET production_date=dest::text,day_order=order_value,
    shop_hours=CASE WHEN p_operation IN('edit','recover') THEN hours ELSE shop_hours END,allocation_origin_date=origin,allocation_carry_receipts=receipts,
    updated_at=now_at,updated_by=actor::text WHERE booking_id=b.booking_id;
  ELSE
   IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=actor AND permission_key='administration' AND access_level='use')
    OR NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=actor AND permission_key='jobs' AND access_level='use')
    THEN RAISE EXCEPTION 'production_allocations.permission_required'; END IF;
   IF NULLIF(btrim(p_input->>'reason'),'') IS NULL OR p_input->>'estimateSource'<>'Estimated'
     OR (p_input->>'verifiedEstimate')::numeric IS DISTINCT FROM hours THEN RAISE EXCEPTION 'production_allocations.recovery_review_required'; END IF;
   IF jsonb_typeof(p_input->'retire') IS DISTINCT FROM 'array' THEN RAISE EXCEPTION 'production_allocations.recovery_review_required'; END IF;
   FOR retired IN SELECT value FROM jsonb_array_elements(p_input->'retire') LOOP
     UPDATE public.dg_production_bookings SET deleted_at=now_at,updated_at=now_at,updated_by=actor::text
      WHERE booking_id=retired->>'id' AND booking_id<>b.booking_id AND linked_internal_job_id=p_job_id
      AND updated_at=(retired->>'updatedAt')::timestamptz AND deleted_at IS NULL AND cancelled_at IS NULL;
     IF NOT FOUND THEN RAISE EXCEPTION 'production_allocations.stale_booking'; END IF;
   END LOOP;
   IF EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND booking_id<>b.booking_id AND deleted_at IS NULL AND cancelled_at IS NULL)
    THEN RAISE EXCEPTION 'production_allocations.recovery_review_required'; END IF;
   UPDATE public.dg_production_bookings SET completed_at=NULL,shop_hours=hours,updated_at=now_at,updated_by=actor::text,
     allocation_carry_receipts='{}' WHERE booking_id=b.booking_id;
   UPDATE public.dg_native_jobs SET shop_hours=hours,shop_hours_source='Estimated',revision=revision+1,
     updated_at=now_at,updated_by_user_id=actor WHERE internal_job_id=p_job_id;
  END IF;
 END IF;
 IF p_operation IN('partial','complete','reopen') THEN
  INSERT INTO public.dg_production_booking_completion_events(event_id,command_id,booking_id,production_date,action_type,actor_user_id,actor_display_name_snapshot,occurred_at,previous_completed_at,resulting_completed_at,reopen_reason)
  VALUES(extensions.gen_random_uuid(),p_command_id,b.booking_id,public.parse_production_booking_date(b.production_date),CASE WHEN p_operation='reopen' THEN 'reopened' ELSE 'completed' END,actor,
   COALESCE((SELECT NULLIF(btrim(display_name),'') FROM public.dg_user_profiles WHERE user_id=actor),'DoorGo'),now_at,b.completed_at,
   CASE WHEN p_operation='reopen' THEN NULL ELSE now_at END,CASE WHEN p_operation='reopen' THEN btrim(p_input->>'reason') ELSE NULL END);
 END IF;
 IF p_operation IN('partial','complete') THEN UPDATE public.dg_production_plans SET started_at=COALESCE(started_at,now_at),started_by=COALESCE(started_by,actor) WHERE job_id=p_job_id; END IF;
 UPDATE public.dg_production_plans SET revision=revision+1,updated_at=now_at WHERE job_id=p_job_id RETURNING * INTO plan;
 SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY booking_id),'[]') INTO after_rows FROM public.dg_production_bookings x WHERE linked_internal_job_id=p_job_id;
 SELECT COALESCE(jsonb_agg(jsonb_build_object('booking_id',x.booking_id,'production_date',x.production_date,'day_order',x.day_order,'shop_hours',x.shop_hours,'completed_at',x.completed_at,'updated_at',x.updated_at,'deleted_at',x.deleted_at) ORDER BY x.booking_id),'[]') INTO public_rows FROM public.dg_production_bookings x WHERE linked_internal_job_id=p_job_id;
 result:=jsonb_build_object('jobId',p_job_id,'revision',plan.revision,'startedAt',plan.started_at,'allocations',public_rows,'completionEvent',(SELECT jsonb_build_object('event_id',e.event_id,'booking_id',e.booking_id,'production_date',e.production_date,'action_type',e.action_type,'occurred_at',e.occurred_at,'previous_completed_at',e.previous_completed_at,'resulting_completed_at',e.resulting_completed_at) FROM public.dg_production_booking_completion_events e WHERE command_id=p_command_id));
 INSERT INTO public.dg_production_allocation_events VALUES(p_command_id,p_job_id,actor,req,jsonb_build_object('job',original_job,'plan',original_plan,'allocations',before_rows),jsonb_build_object('job',(SELECT to_jsonb(x) FROM public.dg_native_jobs x WHERE internal_job_id=p_job_id),'plan',to_jsonb(plan),'allocations',after_rows),result,now_at);
 DELETE FROM public.dg_production_allocation_context WHERE tx=txid_current();
 RETURN result;
END;$function$;
REVOKE ALL ON FUNCTION dg_change_production_allocation(uuid,uuid,bigint,text,jsonb) FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION dg_change_production_allocation(uuid,uuid,bigint,text,jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION dg_change_production_allocation(uuid,uuid,bigint,text,jsonb) TO authenticated;
DROP FUNCTION public.dg_apply_production_hours(uuid,numeric,numeric,jsonb,boolean),public.dg_check_production_balance(),public.dg_audit_production_hours();
DROP TABLE public.dg_production_hour_events;
ALTER TABLE public.dg_native_jobs DROP CONSTRAINT dg_production_hour_model,DROP COLUMN production_calculated_hours,DROP COLUMN production_adjustment,DROP COLUMN production_rate_revision;
ALTER TABLE public.dg_production_bookings DROP COLUMN legacy_assumed_completed;
COMMIT;
