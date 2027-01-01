-- FUTURE Calendar rollout candidate only. Do not add to the v1 installer or
-- apply to the existing shared Blank Pilot. The Calendar gate remains closed.
BEGIN;
DO $guard$
BEGIN
  IF current_setting('doorgo.calendar_layers_target', true) IS DISTINCT FROM 'disposable-local' THEN
    RAISE EXCEPTION 'calendar_layers.disposable_local_target_required';
  END IF;
END
$guard$;

-- Retain the original name for the existing deterministic default colour.
ALTER TABLE dg_blank_pilot.dg_capacity_staff ADD COLUMN calendar_color_name text;
UPDATE dg_blank_pilot.dg_capacity_staff SET calendar_color_name = display_name WHERE sales_staff;
ALTER TABLE dg_blank_pilot.dg_native_jobs ADD COLUMN salesperson_staff_id uuid
  REFERENCES dg_blank_pilot.dg_capacity_staff(staff_id) ON DELETE RESTRICT;
ALTER TABLE dg_blank_pilot.dg_production_bookings ADD COLUMN salesperson_staff_id uuid
  REFERENCES dg_blank_pilot.dg_capacity_staff(staff_id) ON DELETE RESTRICT;

CREATE FUNCTION dg_blank_pilot.dg_calendar_capture_staff_color_name()
RETURNS trigger LANGUAGE plpgsql SET search_path = '' AS $fn$
BEGIN
  IF TG_OP = 'UPDATE' AND OLD.calendar_color_name IS NOT NULL THEN
    NEW.calendar_color_name := OLD.calendar_color_name;
  ELSIF NEW.sales_staff THEN
    NEW.calendar_color_name := NEW.display_name;
  END IF;
  RETURN NEW;
END
$fn$;
CREATE TRIGGER dg_calendar_capture_staff_color_name
  BEFORE INSERT OR UPDATE OF display_name, sales_staff ON dg_blank_pilot.dg_capacity_staff
  FOR EACH ROW EXECUTE FUNCTION dg_blank_pilot.dg_calendar_capture_staff_color_name();

-- Existing write RPCs continue to save readable name snapshots. Resolve new
-- assignments atomically against the actor's active, aliased Admin roster.
-- Active names are unique within that roster. Never backfill old name-only
-- records or guess across locations. Unchanged snapshots preserve their IDs.
CREATE FUNCTION dg_blank_pilot.dg_calendar_assign_salesperson_id()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $fn$
DECLARE
  location_key text;
  linked_job uuid;
  linked_staff uuid;
BEGIN
  IF TG_OP = 'UPDATE' AND NEW.salesperson IS NOT DISTINCT FROM OLD.salesperson THEN
    NEW.salesperson_staff_id := OLD.salesperson_staff_id;
    RETURN NEW;
  END IF;
  IF NULLIF(btrim(NEW.salesperson), '') IS NULL THEN
    NEW.salesperson_staff_id := NULL;
    RETURN NEW;
  END IF;
  -- Production allocation splits copy the complete existing booking row,
  -- including its already authoritative identity.
  IF TG_OP = 'INSERT' AND NEW.salesperson_staff_id IS NOT NULL THEN
    RETURN NEW;
  END IF;
  NEW.salesperson_staff_id := NULL;
  IF TG_TABLE_NAME = 'dg_production_bookings' THEN
    linked_job := NEW.linked_internal_job_id;
    SELECT j.salesperson_staff_id INTO linked_staff
    FROM dg_blank_pilot.dg_native_jobs j
    WHERE j.internal_job_id = linked_job
      AND lower(btrim(j.salesperson)) = lower(btrim(NEW.salesperson));
    IF linked_staff IS NOT NULL THEN
      NEW.salesperson_staff_id := linked_staff;
      RETURN NEW;
    END IF;
  END IF;
  SELECT dg_blank_pilot.dg_sales_roster_location(company_location) INTO location_key
    FROM dg_blank_pilot.dg_user_profiles
    WHERE user_id = auth.uid() AND active AND NOT must_change_password;
  IF location_key IS NOT NULL THEN
    SELECT staff_id INTO NEW.salesperson_staff_id
      FROM dg_blank_pilot.dg_capacity_staff
      WHERE company_location = location_key AND active AND sales_staff
        AND lower(display_name) = lower(btrim(NEW.salesperson));
  END IF;
  RETURN NEW;
END
$fn$;
CREATE TRIGGER dg_calendar_assign_salesperson_id
  BEFORE INSERT OR UPDATE OF salesperson ON dg_blank_pilot.dg_native_jobs
  FOR EACH ROW EXECUTE FUNCTION dg_blank_pilot.dg_calendar_assign_salesperson_id();
CREATE TRIGGER dg_calendar_assign_salesperson_id
  BEFORE INSERT OR UPDATE OF salesperson ON dg_blank_pilot.dg_production_bookings
  FOR EACH ROW EXECUTE FUNCTION dg_blank_pilot.dg_calendar_assign_salesperson_id();

-- Use the same roster scope as Admin > Sales staff. Keep inactive/former
-- salespeople available for historical rendering without exposing login IDs.
CREATE FUNCTION dg_blank_pilot.dg_load_calendar_sales_staff()
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $fn$
DECLARE actor uuid := auth.uid(); location_key text;
BEGIN
  PERFORM dg_blank_pilot.dg_load_sales_staff(false);
  IF NOT EXISTS (SELECT 1 FROM dg_blank_pilot.dg_user_permissions
    WHERE user_id = actor AND permission_key = 'calendar' AND access_level IN ('view','use'))
  THEN RAISE EXCEPTION 'calendar_layers.permission_required'; END IF;
  SELECT dg_blank_pilot.dg_sales_roster_location(company_location) INTO location_key
    FROM dg_blank_pilot.dg_user_profiles WHERE user_id = actor AND active AND NOT must_change_password;
  RETURN coalesce((SELECT jsonb_agg(jsonb_build_object(
    'id', staff_id, 'name', display_name, 'active', active, 'salesStaff', sales_staff,
    'colorName', coalesce(calendar_color_name, display_name),
    'isCurrentUser', coalesce(linked_user_id = actor, false)
  ) ORDER BY display_name, staff_id) FROM dg_blank_pilot.dg_capacity_staff
  WHERE company_location = location_key AND (sales_staff OR calendar_color_name IS NOT NULL)), '[]'::jsonb);
END
$fn$;
REVOKE ALL ON FUNCTION dg_blank_pilot.dg_calendar_capture_staff_color_name(),
  dg_blank_pilot.dg_calendar_assign_salesperson_id(), dg_blank_pilot.dg_load_calendar_sales_staff()
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION dg_blank_pilot.dg_load_calendar_sales_staff() TO authenticated;
COMMIT;
