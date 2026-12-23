import { isBusinessSetupMode } from '@/lib/supabase/pilot-routing';
import {createTrustedReadOnlySupabaseClient} from '@/lib/supabase/trusted-read-server';
import { loadSalespersonChoices } from '@/lib/manager/sales-staff-server';
import { loadPublishedShopTime } from '@/lib/jobs/shop-time-server';
import { notFound, redirect } from 'next/navigation';
import { JobHeaderForm } from '@/components/jobs/JobHeaderForm';
import { getPermissionAccess, hasAtLeastView } from '@/lib/auth/access';
import { requireDoorGoProtectedAccess } from '@/lib/auth/protected-access';
import { JobIntakeFailure } from '@/lib/jobs/job-intake-types';
import { findJobWithAccess } from '@/lib/jobs/job-intake-service';
import { AppShell } from '@/components/app-shell/AppShell';
import { ContextTopBar } from '@/components/app-shell/ContextTopBar';
import { buildProtectedAppNavigation } from '@/lib/app-shell/navigation';
import { safeJobEditorReturnTarget } from '@/lib/jobs/job-editor-navigation';

export default async function EditJobPage({
  params,
  searchParams,
}: {
  params: Promise<{ internalJobId: string }>;
  searchParams: Promise<{ returnTo?: string | string[] }>;
}) {
  const access = await requireDoorGoProtectedAccess();
  if (!hasAtLeastView(access, 'jobs')) redirect('/account');
  const { internalJobId } = await params;
  const returnTo = safeJobEditorReturnTarget((await searchParams).returnTo);

  let job;
  try {
    job = await findJobWithAccess(access, internalJobId);
  } catch (error) {
    const message = error instanceof JobIntakeFailure
      ? error.message
      : 'Local Job Intake is temporarily unavailable.';
    return (
      <AppShell navigation={buildProtectedAppNavigation(access)} topBar={<ContextTopBar title="Open Job"/>}><div className="app-workspace max-w-3xl"><div className="app-workspace-panel rounded-xl p-6"><p className="rounded-xl bg-amber-50 p-4 text-amber-900">{message}</p></div></div></AppShell>
    );
  }
  if (!job) notFound();

  const publishedShopTime=await loadPublishedShopTime();
  const salespeople = await loadSalespersonChoices();
  const pilot = isBusinessSetupMode();
  let productionAllocated = false;
  if (!pilot) {
    const reader=createTrustedReadOnlySupabaseClient();
    const [planResult,historyResult]=await Promise.all([reader.from('dg_production_plans').select('job_id').eq('job_id',internalJobId).maybeSingle(),reader.from('dg_production_bookings').select('booking_id').eq('linked_internal_job_id',internalJobId).or('completed_at.not.is.null,legacy_assumed_completed.eq.true').is('deleted_at',null).is('cancelled_at',null).limit(1)]);
    if(planResult.error||historyResult.error)throw new Error('Production planning state could not be loaded.');
    productionAllocated = Boolean(planResult.data || historyResult.data?.length);
  }
  return (
    <AppShell hasBottomBar hasTopBar navigation={buildProtectedAppNavigation(access)} scrollOwner="workspace">
      <JobHeaderForm productionAllocated={productionAllocated} salespersonChoices={salespeople.names} shopTimeRates={publishedShopTime.rates} shopTimeRevision={publishedShopTime.revision} canEdit={getPermissionAccess(access, 'jobs') === 'use'} canPermanentlyDelete={!pilot && getPermissionAccess(access, 'administration') === 'use'} defaultSalesperson="" initialJob={job} inAppShell returnTo={returnTo}/>
    </AppShell>
  );
}
