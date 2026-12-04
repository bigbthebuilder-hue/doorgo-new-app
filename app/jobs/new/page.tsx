import { loadSalespersonChoices } from '@/lib/manager/sales-staff-server';
import { loadPublishedShopTime } from '@/lib/jobs/shop-time-server';
import { redirect } from 'next/navigation';
import { JobHeaderForm } from '@/components/jobs/JobHeaderForm';
import { canUse } from '@/lib/auth/access';
import { requireDoorGoProtectedAccess } from '@/lib/auth/protected-access';
import { AppShell } from '@/components/app-shell/AppShell';
import { buildProtectedAppNavigation } from '@/lib/app-shell/navigation';

export default async function NewJobPage() {
  const access = await requireDoorGoProtectedAccess();
  if (!canUse(access, 'jobs')) redirect('/account');

  const salespeople = await loadSalespersonChoices();
  return (
    <AppShell hasBottomBar hasTopBar navigation={buildProtectedAppNavigation(access)} scrollOwner="workspace">
          <JobHeaderForm salespersonChoices={salespeople.names} shopTimeRates={(await loadPublishedShopTime()).rates} canEdit defaultSalesperson={salespeople.defaultName} initialJob={null} inAppShell/>
    </AppShell>
  );
}
