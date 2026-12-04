-- Map an explicitly configured login location to the shop's sales roster.
-- Capacity, user roles, and profile locations use their original scope.
create table public.dg_sales_roster_location_aliases (
  login_location text primary key,
  roster_location text not null,
  check (login_location = btrim(login_location) and login_location <> ''),
  check (roster_location = btrim(roster_location) and roster_location <> '')
);
alter table public.dg_sales_roster_location_aliases enable row level security;
revoke all on public.dg_sales_roster_location_aliases from public, anon, authenticated, service_role;

create function public.dg_sales_roster_location(p_location text)
returns text language sql stable set search_path = '' as $$
  select coalesce(
    (select a.roster_location from public.dg_sales_roster_location_aliases a
      where a.login_location = coalesce(nullif(btrim(p_location), ''), 'default')),
    nullif(btrim(p_location), ''),
    'default'
  );
$$;
revoke all on function public.dg_sales_roster_location(text) from public, anon, authenticated, service_role;

create or replace function public.dg_load_sales_staff(p_manage boolean default false)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare actor uuid := auth.uid(); location_key text;
begin
  perform public.dg_require_business_access();
  select public.dg_sales_roster_location(company_location) into location_key
  from public.dg_user_profiles where user_id = actor and active and not must_change_password;
  if not found or not exists (
    select 1 from public.dg_user_permissions where user_id = actor and (
      (permission_key = 'administration' and access_level = 'use')
      or (not p_manage and permission_key in ('jobs','calendar') and access_level in ('view','use'))
    )
  ) then raise exception 'sales_staff.permission_required'; end if;
  return jsonb_build_object(
    'staff', coalesce((select jsonb_agg(jsonb_build_object(
      'id', staff_id, 'name', display_name, 'salesStaff', sales_staff, 'active', active, 'revision', revision,
      'linkedUserId', case when p_manage then linked_user_id end,
      'isCurrentUser', coalesce(linked_user_id = actor, false)
    ) order by display_name, staff_id) from public.dg_capacity_staff
    where company_location = location_key and (p_manage or (active and sales_staff))), '[]'::jsonb),
    'users', case when p_manage then coalesce((select jsonb_agg(jsonb_build_object(
      'id', user_id, 'name', display_name
    ) order by display_name, user_id) from public.dg_user_profiles
    where active and public.dg_sales_roster_location(company_location) = location_key), '[]'::jsonb) else '[]'::jsonb end
  );
end;
$$;

create or replace function public.dg_save_sales_staff(p_staff_id uuid, p_revision bigint, p_sales_staff boolean, p_linked_user_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare actor uuid := auth.uid(); location_key text;
begin
  perform public.dg_load_sales_staff(true);
  select public.dg_sales_roster_location(company_location) into location_key
    from public.dg_user_profiles where user_id = actor;
  if p_linked_user_id is not null and not exists (
    select 1 from public.dg_user_profiles where user_id = p_linked_user_id and active
      and public.dg_sales_roster_location(company_location) = location_key
  ) then raise exception 'sales_staff.invalid_login'; end if;

  -- Reuse the staff revision so concurrent capacity or sales edits cannot overwrite one another.
  update public.dg_capacity_staff
    set sales_staff = p_sales_staff, linked_user_id = p_linked_user_id,
        revision = revision + 1, updated_at = clock_timestamp(), updated_by_user_id = actor
    where staff_id = p_staff_id and company_location = location_key and revision = p_revision;
  if not found then raise exception 'sales_staff.stale_revision'; end if;
end;
$$;

