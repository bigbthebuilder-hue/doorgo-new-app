create table public.dg_shop_time_rate_versions (
  company_location text not null,
  revision bigint not null check (revision > 0),
  rates jsonb not null,
  published_by uuid not null,
  published_at timestamptz not null default now(),
  primary key (company_location, revision)
);
alter table public.dg_shop_time_rate_versions enable row level security;
revoke all on public.dg_shop_time_rate_versions from public, anon, authenticated;

create function public.dg_load_shop_time_rates()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  location_key text;
  current_rates jsonb;
begin
  perform public.dg_require_business_access();
  select coalesce(nullif(btrim(company_location), ''), 'default') into location_key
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
$$;

create function public.dg_publish_shop_time_rates(p_expected_revision bigint, p_rates jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  location_key text;
  current_rates jsonb;
  current_revision bigint;
  keys jsonb := '{"exteriorSingle":60,"exteriorDouble":90,"interiorSingle":15,"interiorDouble":30,"pocket":15,"bypass":15,"firstSidelight":120,"additionalSidelight":90,"transom":30,"transomWithSidelights":60,"multipointSingle":90,"multipointDouble":120,"cutToRoSingle":30,"cutToRoDouble":45,"ripJamb":15,"singleDrill":0,"doubleDrill":0}';
  entry record;
begin
  perform public.dg_require_business_access();
  select coalesce(nullif(btrim(company_location), ''), 'default') into location_key
  from public.dg_user_profiles where user_id = auth.uid() and active and not must_change_password;
  if not found or not exists (
    select 1 from public.dg_user_permissions where user_id = auth.uid()
      and permission_key = 'administration' and access_level = 'use'
  ) then raise exception 'shop_time.permission_required'; end if;
  current_rates := public.dg_load_shop_time_rates();
  current_revision := (current_rates->>'revision')::bigint;
  if p_expected_revision is distinct from current_revision then raise exception 'shop_time.stale_revision'; end if;
  if jsonb_typeof(p_rates) is distinct from 'object' or not (p_rates ?& array(select jsonb_object_keys(keys))) then
    raise exception 'shop_time.invalid_rates';
  end if;
  for entry in select * from jsonb_each(p_rates) loop
    if not keys ? entry.key or jsonb_typeof(entry.value) <> 'number'
       or entry.value::text !~ '^(0|[1-9][0-9]{0,15})$' then
      raise exception 'shop_time.invalid_rates';
    end if;
    if (entry.value::text)::numeric > 9007199254740991 then raise exception 'shop_time.invalid_rates'; end if;
  end loop;
  insert into public.dg_shop_time_rate_versions(company_location, revision, rates, published_by)
    values (location_key, current_revision + 1, p_rates, auth.uid())
    on conflict do nothing;
  if not found then raise exception 'shop_time.stale_revision'; end if;
  return jsonb_build_object('revision', current_revision + 1, 'rates', p_rates);
end;
$$;

create function public.dg_preserve_completed_job_shop_hours()
returns trigger language plpgsql set search_path = '' as $$
declare
  all_complete boolean;
begin
  if old.lifecycle_stage = 'Confirmed Job' then
    select bool_and(b.completed_at is not null or coalesce(
      b.production_date < (statement_timestamp() at time zone 'America/Vancouver')::date, false))
    into all_complete
    from public.dg_production_bookings b
    where (b.linked_internal_job_id = old.internal_job_id
      or (b.linked_internal_job_id is null and b.job_id = old.visible_identifier))
      and b.booking_kind = 'production' and b.deleted_at is null and b.cancelled_at is null;
    if all_complete then
      new.shop_hours := old.shop_hours;
      new.shop_hours_source := old.shop_hours_source;
    end if;
  end if;
  return new;
end;
$$;

create trigger dg_preserve_completed_job_shop_hours
before update of shop_hours, shop_hours_source on public.dg_native_jobs
for each row when (new.shop_hours is distinct from old.shop_hours or new.shop_hours_source is distinct from old.shop_hours_source)
execute function public.dg_preserve_completed_job_shop_hours();

revoke all on function public.dg_load_shop_time_rates(), public.dg_publish_shop_time_rates(bigint,jsonb),
  public.dg_preserve_completed_job_shop_hours() from public, anon, authenticated, service_role;
grant execute on function public.dg_load_shop_time_rates(), public.dg_publish_shop_time_rates(bigint,jsonb) to authenticated;
