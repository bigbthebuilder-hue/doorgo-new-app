import { canExportPilotWorkOrders } from '@/lib/jobs/work-order-export-access';
import { isBusinessSetupMode } from '@/lib/supabase/pilot-routing';
import { loadSalesRoster } from '@/lib/manager/sales-staff-server';
import { loadPublishedShopTime } from '@/lib/jobs/shop-time-server';
import { redirect } from 'next/navigation';
import { AppShell } from '@/components/app-shell/AppShell';
import { ManagerTabbedWorkspace } from '@/components/manager/ManagerTabbedWorkspace';
import { buildProtectedAppNavigation } from '@/lib/app-shell/navigation';
import { canUse } from '@/lib/auth/access';
import { requireDoorGoProtectedAccess } from '@/lib/auth/protected-access';
import { adminWorkspaceAccess } from '@/lib/admin/users-contract';
import { loadAdminUsers } from '@/lib/admin/users-actions';
import { createAuthenticatedSupabaseServerClient } from '@/lib/supabase/server';
import type { ManagerCapacityConfiguration } from '@/lib/manager/capacity-configuration';
import type { ManagerCapacityExceptions } from '@/lib/manager/capacity-exceptions';
import { getCurrentDateInTimeZone } from '@/lib/production-board/date-utils';

async function savePilotBusinessName(form: FormData) {
  'use server';
  const access = await requireDoorGoProtectedAccess();
  if (!isBusinessSetupMode() || !canUse(access, 'settings')) redirect('/account');
  const name = form.get('businessName');
  const client = await createAuthenticatedSupabaseServerClient();
  const result = typeof name === 'string' && name.trim().length > 0 && name.trim().length <= 80
    ? await client.rpc('dg_save_work_order_business_name', { p_name: name })
    : null;
  redirect(result && !result.error ? '/manager?businessName=saved' : '/manager?businessName=error');
}

async function saveOrderNumberFormat(form: FormData) {
  'use server';
  const access = await requireDoorGoProtectedAccess();
  if (!isBusinessSetupMode() || !canUse(access, 'settings')) redirect('/account');
  const format = form.get('orderNumberFormat');
  if (format !== 'prefixed' && format !== 'simple') redirect('/manager?numbering=error');
  const client = await createAuthenticatedSupabaseServerClient();
  const { error } = await client.rpc('dg_save_order_number_format', { p_format: format });
  redirect(error ? '/manager?numbering=error' : '/manager?numbering=saved');
}

export default async function ManagerPage({ searchParams }: { searchParams?: Promise<Record<string, string | string[] | undefined>> }) {
  const access = await requireDoorGoProtectedAccess();
  const tabs = adminWorkspaceAccess(access);
  if (!tabs.settings && !tabs.users) redirect('/account');
  const query = await searchParams;
  const raw = query?.year;
  const currentYear = Number(getCurrentDateInTimeZone('America/Vancouver').slice(0, 4));
  const requested = Number(Array.isArray(raw) ? raw[0] : raw);
  const year = Number.isInteger(requested) && requested >= 2020 && requested <= 2100 ? requested : currentYear;
  let configuration: ManagerCapacityConfiguration | null = null;
  let exceptions: ManagerCapacityExceptions | null = null;
  if (tabs.settings) {
    const client = await createAuthenticatedSupabaseServerClient();
    const [configResult, exceptionsResult] = await Promise.all([
      client.rpc('load_manager_capacity_configuration'), client.rpc('load_manager_capacity_exceptions', { p_year: year }),
    ]);
    configuration = configResult.error ? null : configResult.data as ManagerCapacityConfiguration;
    exceptions = exceptionsResult.error ? null : exceptionsResult.data as ManagerCapacityExceptions;
  }
  const shopTime = tabs.settings ? await loadPublishedShopTime() : null;
  const salesRoster = tabs.settings ? await loadSalesRoster(true) : null;
  const directory = tabs.users ? await loadAdminUsers() : null;
  const pilot = isBusinessSetupMode() && tabs.settings;
  const businessName = pilot
    ? await (await createAuthenticatedSupabaseServerClient()).rpc('dg_load_work_order_business_name')
    : null;
  const numbering = pilot
    ? await (await createAuthenticatedSupabaseServerClient()).rpc('dg_load_order_number_format')
    : null;
  return <AppShell navigation={buildProtectedAppNavigation(access)} scrollOwner="workspace">
    {businessName && <section className="app-workspace-panel mb-3 rounded-lg p-4" aria-labelledby="pilot-business-details">
      <h2 id="pilot-business-details" className="font-semibold">Business Details</h2>
      {businessName.error ? <p role="alert">Business details could not be loaded.</p> :
        <form action={savePilotBusinessName} className="mt-2 flex flex-wrap items-end gap-2">
          <label className="grid gap-1">Work Order business name
            <input name="businessName" required maxLength={80} defaultValue={businessName.data ?? process.env.DOORGO_WORK_ORDER_BUSINESS_NAME ?? (process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT === 'dedicated-business' ? '' : 'PILOT DOOR SHOP')} className="rounded border px-2 py-1" />
          </label>
          <button type="submit" className="app-button app-button-primary">Save Business Details</button>
        </form>}
      {query?.businessName === 'saved' && <p role="status">Business details saved.</p>}
      {query?.businessName === 'error' && <p role="alert">Business details could not be saved.</p>}
    </section>}
    {numbering && <section className="app-workspace-panel mb-3 rounded-lg p-4" aria-labelledby="order-numbering">
      <h2 id="order-numbering" className="font-semibold">DoorGo Numbering</h2>
      {numbering.error ? <p role="alert">Order number format could not be loaded.</p> :
        <form action={saveOrderNumberFormat} className="mt-2 flex flex-wrap items-end gap-2">
          <label className="grid gap-1">Format for new DoorGo numbers
            <select name="orderNumberFormat" defaultValue={numbering.data} className="rounded border px-2 py-1">
              <option value="prefixed">DG-000001</option>
              <option value="simple">1, 2, 3…</option>
            </select>
          </label>
          <button type="submit" className="app-button app-button-primary">Save Numbering</button>
        </form>}
      {query?.numbering === 'saved' && <p role="status">Numbering saved for future Jobs.</p>}
      {query?.numbering === 'error' && <p role="alert">Order number format could not be saved.</p>}
    </section>}
    {canExportPilotWorkOrders(access) && <form action="/manager/work-order-export" method="post" className="app-workspace-panel mb-3 rounded-lg p-4">
      <button type="submit" className="app-button app-button-secondary">Export Work Orders</button>
    </form>}
    <ManagerTabbedWorkspace
    key={`${tabs.users}-${tabs.settings}-${canUse(access, 'users')}`}
    canEdit={canUse(access, 'settings')} configuration={configuration} exceptions={exceptions} shopTime={shopTime} salesRoster={salesRoster}
    usersAccess={tabs.users ? { canEdit: canUse(access, 'users'), callerId: access.user!.id,
      initialUsers: directory?.ok ? directory.users : [], loadError: directory && !directory.ok ? directory.message : undefined,
      defaultLocation: access.profile?.companyLocation ?? null } : undefined}
  /></AppShell>;
}
