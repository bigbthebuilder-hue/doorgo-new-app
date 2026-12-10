-- Commercial Apps definitions captured before approved DG04/05 release, 2026-12-10.
-- Retain permanently; application rollback should retain compatible migration/height rates.
-- Schema rollback needs separate authorization and target review. No version rows are deleted.
BEGIN;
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

  select jsonb_build_object('revision', revision, 'rates', rates) into current_rates
  from public.dg_shop_time_rate_versions where company_location = location_key order by revision desc limit 1;
  return coalesce(current_rates, jsonb_build_object('revision', 0, 'rates', '{"exteriorSingle":60,"exteriorDouble":90,"interiorSingle":15,"interiorDouble":30,"pocket":15,"bypass":15,"firstSidelight":120,"additionalSidelight":90,"transom":30,"transomWithSidelights":60,"multipointSingle":90,"multipointDouble":120,"cutToRoSingle":30,"cutToRoDouble":45,"ripJamb":15,"singleDrill":0,"doubleDrill":0}'::jsonb));
end;
$function$


CREATE OR REPLACE FUNCTION public.dg_publish_shop_time_rates(p_expected_revision bigint, p_rates jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  location_key text;
  current_rates jsonb;
  current_revision bigint;
  keys jsonb := '{"exteriorSingle":60,"exteriorDouble":90,"interiorSingle":15,"interiorDouble":30,"pocket":15,"bypass":15,"firstSidelight":120,"additionalSidelight":90,"transom":30,"transomWithSidelights":60,"multipointSingle":90,"multipointDouble":120,"cutToRoSingle":30,"cutToRoDouble":45,"ripJamb":15,"singleDrill":0,"doubleDrill":0,"slabOnlyInterior":15,"slabOnlyExterior":25,"slabOnlyMultipoint":60}';
  entry record;
  slab_keys constant text[] := array['slabOnlyInterior', 'slabOnlyExterior', 'slabOnlyMultipoint'];
  retain_previous_shape boolean;
begin
  perform public.dg_require_business_access();
  select public.dg_sales_roster_location(company_location) into location_key
  from public.dg_user_profiles where user_id = auth.uid() and active and not must_change_password;
  if not found or not exists (
    select 1 from public.dg_user_permissions where user_id = auth.uid()
      and permission_key = 'administration' and access_level = 'use'
  ) then raise exception 'shop_time.permission_required'; end if;
  current_rates := public.dg_load_shop_time_rates();
  current_revision := (current_rates->>'revision')::bigint;
  if p_expected_revision is distinct from current_revision then raise exception 'shop_time.stale_revision'; end if;
  if jsonb_typeof(p_rates) is distinct from 'object' then raise exception 'shop_time.invalid_rates'; end if;
  retain_previous_shape := not (p_rates ?| slab_keys) and not (current_rates->'rates' ?| slab_keys);
  -- Earlier clients may omit the three new keys. Preserve any published slab values.
  p_rates := jsonb_build_object(
    'slabOnlyInterior', coalesce(current_rates->'rates'->'slabOnlyInterior', keys->'slabOnlyInterior'),
    'slabOnlyExterior', coalesce(current_rates->'rates'->'slabOnlyExterior', keys->'slabOnlyExterior'),
    'slabOnlyMultipoint', coalesce(current_rates->'rates'->'slabOnlyMultipoint', keys->'slabOnlyMultipoint')
  ) || p_rates;
  if not (p_rates ?& array(select jsonb_object_keys(keys))) then
    raise exception 'shop_time.invalid_rates';
  end if;
  for entry in select * from jsonb_each(p_rates) loop
    if not keys ? entry.key or jsonb_typeof(entry.value) <> 'number'
       or entry.value::text !~ '^(0|[1-9][0-9]{0,15})$' then
      raise exception 'shop_time.invalid_rates';
    end if;
    if (entry.value::text)::numeric > 9007199254740991 then raise exception 'shop_time.invalid_rates'; end if;
  end loop;
  if retain_previous_shape then p_rates := p_rates - slab_keys; end if;
  insert into public.dg_shop_time_rate_versions(company_location, revision, rates, published_by)
    values (location_key, current_revision + 1, p_rates, auth.uid())
    on conflict do nothing;
  if not found then raise exception 'shop_time.stale_revision'; end if;
  return jsonb_build_object('revision', current_revision + 1, 'rates', p_rates);
end;
$function$

DROP FUNCTION public.dg_publish_shop_time_rates_with_height(bigint,jsonb);
DROP FUNCTION public.dg_load_shop_time_rates_with_height();
COMMIT;
