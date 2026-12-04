import { loadSalespersonChoices } from '@/lib/manager/sales-staff-server';
import { loadPublishedShopTime } from '@/lib/jobs/shop-time-server';
import { redirect } from 'next/navigation';
import { LegacyJobImportReview } from '@/components/jobs/LegacyJobImportReview';
import { canUse } from '@/lib/auth/access';
import { requireDoorGoProtectedAccess } from '@/lib/auth/protected-access';
import { buildProtectedAppNavigation } from '@/lib/app-shell/navigation';

export default async function ImportLegacyJobPage() {
  const access = await requireDoorGoProtectedAccess();
  if (!canUse(access, 'jobs')) redirect('/account');
  const salespeople = await loadSalespersonChoices();
  return <LegacyJobImportReview salespersonChoices={salespeople.names} shopTimeRates={(await loadPublishedShopTime()).rates} defaultSalesperson={salespeople.defaultName} inAppShell navigation={buildProtectedAppNavigation(access)}/>;
}
