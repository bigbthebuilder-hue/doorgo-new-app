BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE dg_blank_pilot.dg_native_jobs DROP CONSTRAINT dg_native_jobs_dg_format;
ALTER TABLE dg_blank_pilot.dg_native_jobs ADD CONSTRAINT dg_native_jobs_dg_format
  CHECK (door_go_reference IS NULL OR door_go_reference ~ '^(DG-[0-9]{6}|[1-9][0-9]*)$');
-- The generated reference and external order number each retain their own unique index.
-- The kind distinguishes equal displayed strings without changing existing Job identities.
DROP INDEX dg_blank_pilot.dg_native_jobs_visible_identifier_unique;
CREATE UNIQUE INDEX dg_native_jobs_visible_identifier_unique ON dg_blank_pilot.dg_native_jobs
  (visible_identifier_kind, pg_catalog.lower(pg_catalog.btrim(visible_identifier)));

CREATE FUNCTION dg_blank_pilot.dg_load_order_number_format() RETURNS text
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $fn$
BEGIN
  PERFORM dg_blank_pilot.dg_require_business_access();
  RETURN coalesce((SELECT value FROM dg_blank_pilot.dg_settings WHERE key = 'order_number_format'), 'prefixed');
END
$fn$;

CREATE FUNCTION dg_blank_pilot.dg_save_order_number_format(p_format text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $fn$
BEGIN
  PERFORM dg_blank_pilot.dg_require_business_access();
  IF NOT EXISTS (SELECT 1 FROM dg_blank_pilot.dg_user_permissions
    WHERE user_id = auth.uid() AND permission_key = 'administration' AND access_level = 'use')
  THEN RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'business.admin_required'; END IF;
  IF p_format IS NULL OR p_format NOT IN ('prefixed', 'simple')
  THEN RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'business.invalid_order_number_format'; END IF;
  INSERT INTO dg_blank_pilot.dg_settings(key, value, updated_at)
    VALUES ('order_number_format', p_format, now())
    ON CONFLICT (key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at;
END
$fn$;
REVOKE ALL ON FUNCTION dg_blank_pilot.dg_load_order_number_format(), dg_blank_pilot.dg_save_order_number_format(text) FROM PUBLIC, anon, service_role;
GRANT EXECUTE ON FUNCTION dg_blank_pilot.dg_load_order_number_format(), dg_blank_pilot.dg_save_order_number_format(text) TO authenticated;

-- Preserve the reviewed command lock, receipt replay, sequence, and atomic writer.
DO $patch$
DECLARE
  definition text := pg_get_functiondef('dg_blank_pilot.dg_create_native_job_before_hour_model(uuid,text,text,text,jsonb,jsonb)'::regprocedure);
  anchor text := $anchor$v_dg_reference := 'DG-' || pg_catalog.lpad(v_candidate::text, 6, '0');$anchor$;
  renumber text := pg_get_functiondef('dg_blank_pilot.dg_renumber_native_job_links()'::regprocedure);
  renumber_anchor text := $anchor$IF NEW.biztrack_sales_order IS NOT NULL AND NEW.biztrack_sales_order !~ '^[0-9]+$'$anchor$;
BEGIN
  IF length(definition) - length(replace(definition, anchor, '')) <> length(anchor)
     OR length(renumber) - length(replace(renumber, renumber_anchor, '')) <> length(renumber_anchor)
  THEN RAISE EXCEPTION 'blank_pilot.unexpected_numbering_contract'; END IF;
  EXECUTE replace(definition, anchor, $replacement$v_dg_reference := CASE
    WHEN dg_blank_pilot.dg_load_order_number_format() = 'simple' THEN v_candidate::text
    ELSE 'DG-' || pg_catalog.lpad(v_candidate::text, 6, '0') END;$replacement$);
  -- Standalone Jobs accept ERP references as issued. Existing scheduled records
  -- still use the numeric scheduling contract until that workflow is enabled.
  EXECUTE replace(renumber, renumber_anchor, renumber_anchor || $guard$
    AND (EXISTS (SELECT FROM dg_blank_pilot.dg_fulfillment_order_portions WHERE linked_internal_job_id = NEW.internal_job_id AND deleted_at IS NULL)
      OR EXISTS (SELECT FROM dg_blank_pilot.dg_calendar_items WHERE linked_internal_job_id = NEW.internal_job_id AND deleted_at IS NULL)
      OR EXISTS (SELECT FROM dg_blank_pilot.dg_production_bookings WHERE linked_internal_job_id = NEW.internal_job_id AND deleted_at IS NULL AND cancelled_at IS NULL))$guard$);
END
$patch$;
COMMIT;
