-- Resolve future dates beyond the incoming bridge ledger without writing daily rows.
-- Existing stored rows and the RPC's service-role-only grant are preserved.
CREATE OR REPLACE FUNCTION public.load_effective_daily_capacity(p_start date, p_end_exclusive date)
 RETURNS SETOF public.dg_daily_capacity
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  WITH shop AS (
    -- Match the location used by the existing incoming-capacity trigger.
    SELECT COALESCE(NULLIF(pg_catalog.btrim(p.company_location), ''), 'default') AS location
    FROM public.dg_user_profiles p
    WHERE p.active
    ORDER BY p.created_at
    LIMIT 1
  ), stored_capacity AS (
  SELECT
    c.production_date,
    CASE WHEN staff.hours IS NOT NULL
      THEN GREATEST(0::numeric, staff.hours - deductions.hours)
      ELSE c.available_hours END AS available_hours,
    COALESCE(staff.hours, c.staff_capacity_hours) AS staff_capacity_hours,
    COALESCE(deductions.hours, c.deduction_hours) AS deduction_hours,
    c.capacity_source, c.is_closed, c.notes, c.details, c.source_system,
    c.calculated_at, c.mirrored_at, c.created_at, c.updated_at
  FROM public.dg_daily_capacity c
  LEFT JOIN shop ON true
  LEFT JOIN LATERAL (
    SELECT pg_catalog.sum(w.productive_hours) FILTER (WHERE v.capacity_role = 'direct_production') AS hours
    FROM public.dg_capacity_staff s
    LEFT JOIN LATERAL (
      SELECT version.capacity_version_id, version.capacity_role
      FROM public.dg_staff_capacity_versions version
      WHERE version.staff_id = s.staff_id AND version.effective_from <= c.production_date
      ORDER BY version.effective_from DESC
      LIMIT 1
    ) v ON true
    LEFT JOIN public.dg_staff_capacity_weekdays w
      ON w.capacity_version_id = v.capacity_version_id
      AND w.weekday = EXTRACT(DOW FROM c.production_date)
    WHERE s.active AND s.company_location = shop.location
    HAVING pg_catalog.count(*) FILTER (WHERE w.capacity_version_id IS NULL) = 0
  ) staff ON c.production_date >= DATE '2026-10-28'
    AND c.source_system = 'apps-script-bridge'
    AND c.capacity_source = 'calculated' AND NOT c.is_closed
    AND public.dg_staff_away_is_working_day(shop.location, c.production_date)
    AND NOT public.dg_capacity_exception_is_closed(shop.location, c.production_date)
    AND public.dg_capacity_override_value(shop.location, c.production_date) IS NULL
    AND public.dg_special_day_capacity(shop.location, c.production_date) IS NULL
  LEFT JOIN LATERAL (
    SELECT CASE
      WHEN c.details->>'native_capacity_layers_applied' = 'true'
        THEN COALESCE((c.details->>'native_capacity_bridge_deduction_hours')::numeric, 0)
      WHEN c.details->>'native_staff_away_applied' = 'true'
        THEN COALESCE((c.details->>'native_staff_away_baseline_deduction_hours')::numeric, 0)
      ELSE COALESCE(c.deduction_hours, 0)
      END + public.dg_staff_away_deduction(shop.location, c.production_date) AS hours
    WHERE staff.hours IS NOT NULL
  ) deductions ON true
  WHERE c.production_date >= p_start AND c.production_date < p_end_exclusive
  ), missing_days AS (
    SELECT p_start + day_offset AS production_date
    FROM pg_catalog.generate_series(0, CASE WHEN p_end_exclusive - p_start BETWEEN 1 AND 366
      THEN p_end_exclusive - p_start - 1 ELSE -1 END) AS dates(day_offset)
    WHERE p_start + day_offset >= (statement_timestamp() AT TIME ZONE 'America/Vancouver')::date
      AND NOT EXISTS (
        SELECT 1 FROM public.dg_daily_capacity stored WHERE stored.production_date = p_start + day_offset
      )
  ), native_capacity AS (
    SELECT d.production_date, staff.hours AS staff_hours,
      public.dg_staff_away_deduction(shop.location, d.production_date) AS away_hours,
      public.dg_capacity_override_value(shop.location, d.production_date) AS override_hours,
      public.dg_special_day_capacity(shop.location, d.production_date) AS special_hours,
      public.dg_capacity_exception_is_closed(shop.location, d.production_date) AS explicitly_closed,
      public.dg_staff_away_is_working_day(shop.location, d.production_date) AS working_day
    FROM missing_days d
    CROSS JOIN shop
    LEFT JOIN LATERAL (
      SELECT pg_catalog.sum(w.productive_hours) FILTER (WHERE v.capacity_role = 'direct_production') AS hours
      FROM public.dg_capacity_staff s
      LEFT JOIN LATERAL (
        SELECT version.capacity_version_id, version.capacity_role
        FROM public.dg_staff_capacity_versions version
        WHERE version.staff_id = s.staff_id AND version.effective_from <= d.production_date
        ORDER BY version.effective_from DESC
        LIMIT 1
      ) v ON true
      LEFT JOIN public.dg_staff_capacity_weekdays w
        ON w.capacity_version_id = v.capacity_version_id
        AND w.weekday = EXTRACT(DOW FROM d.production_date)
      WHERE s.active AND s.company_location = shop.location
      HAVING pg_catalog.count(*) FILTER (WHERE w.capacity_version_id IS NULL) = 0
    ) staff ON true
  )
  SELECT * FROM stored_capacity
  UNION ALL
  SELECT n.production_date,
    CASE WHEN n.override_hours IS NOT NULL THEN n.override_hours
      WHEN n.explicitly_closed THEN 0::numeric
      WHEN n.special_hours IS NOT NULL THEN n.special_hours
      WHEN NOT n.working_day THEN 0::numeric
      WHEN n.staff_hours IS NOT NULL THEN GREATEST(0::numeric, n.staff_hours - COALESCE(n.away_hours, 0))
      ELSE NULL END,
    COALESCE(n.special_hours, n.staff_hours),
    CASE WHEN n.special_hours IS NOT NULL THEN 0::numeric ELSE COALESCE(n.away_hours, 0) END,
    CASE WHEN n.override_hours IS NOT NULL THEN 'override'
      WHEN n.explicitly_closed OR (n.special_hours IS NULL AND NOT n.working_day) THEN 'closure'
      WHEN n.special_hours IS NOT NULL OR n.staff_hours IS NOT NULL THEN 'calculated'
      ELSE 'unknown' END,
    n.override_hours IS NULL AND (n.explicitly_closed OR (n.special_hours IS NULL AND NOT n.working_day)),
    NULL::text, '{}'::jsonb, 'native'::text,
    NULL::timestamptz, NULL::timestamptz, NULL::timestamptz, NULL::timestamptz
  FROM native_capacity n
  ORDER BY 1;
$function$;
