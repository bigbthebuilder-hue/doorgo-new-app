-- Reviewed Blank Pilot capability grants for an empty dedicated project.
CREATE OR REPLACE FUNCTION dg_blank_pilot.dg_load_work_order_business_name()
 RETURNS text
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM dg_blank_pilot.dg_require_business_access();
  RETURN (SELECT value FROM dg_blank_pilot.dg_settings WHERE key = 'work_order_business_name');
END
$function$;

CREATE OR REPLACE FUNCTION dg_blank_pilot.dg_save_work_order_business_name(p_name text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE cleaned text := btrim(p_name);
BEGIN
  PERFORM dg_blank_pilot.dg_require_business_access();
  IF NOT EXISTS (SELECT 1 FROM dg_blank_pilot.dg_user_permissions
    WHERE user_id = auth.uid() AND permission_key = 'administration' AND access_level = 'use')
  THEN RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='business.admin_required'; END IF;
  IF cleaned IS NULL OR char_length(cleaned) NOT BETWEEN 1 AND 80 OR cleaned ~ '[[:cntrl:]]'
  THEN RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='business.invalid_name'; END IF;
  INSERT INTO dg_blank_pilot.dg_settings(key, value, updated_at)
  VALUES ('work_order_business_name', cleaned, now())
  ON CONFLICT (key) DO UPDATE SET value=excluded.value, updated_at=excluded.updated_at;
END
$function$;

REVOKE ALL ON SCHEMA dg_blank_pilot FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON ALL TABLES IN SCHEMA dg_blank_pilot FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA dg_blank_pilot FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA dg_blank_pilot FROM PUBLIC, anon, authenticated, service_role;
GRANT USAGE ON SCHEMA dg_blank_pilot TO authenticated;
GRANT SELECT ON dg_blank_pilot.dg_user_profiles, dg_blank_pilot.dg_user_permissions TO authenticated;
GRANT EXECUTE ON FUNCTION
  dg_blank_pilot.dg_create_native_job(uuid,text,text,text,jsonb,jsonb),
  dg_blank_pilot.dg_get_native_job(uuid,boolean),
  dg_blank_pilot.dg_list_native_jobs(boolean,integer,timestamptz,uuid),
  dg_blank_pilot.dg_update_native_job(uuid,bigint,jsonb,jsonb),
  dg_blank_pilot.dg_load_sales_staff(boolean),
  dg_blank_pilot.dg_load_shop_time_rates_with_height(),
  dg_blank_pilot.dg_publish_shop_time_rates_with_height(bigint,jsonb),
  dg_blank_pilot.dg_save_sales_staff(uuid,bigint,boolean,uuid),
  dg_blank_pilot.load_manager_capacity_configuration(),
  dg_blank_pilot.load_manager_capacity_exceptions(integer),
  dg_blank_pilot.save_capacity_staff_configuration(uuid,uuid,bigint,text,boolean,date,text,jsonb),
  dg_blank_pilot.save_company_workweek(uuid,date,smallint[]),
  dg_blank_pilot.dg_load_work_order_business_name(),
  dg_blank_pilot.dg_save_work_order_business_name(text)
TO authenticated;
