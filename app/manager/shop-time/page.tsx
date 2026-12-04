import { redirect } from 'next/navigation';
import { AppShell } from '@/components/app-shell/AppShell';
import { ManagerShopTimeWorkspace } from '@/components/manager/ManagerShopTimeWorkspace';
import { buildProtectedAppNavigation } from '@/lib/app-shell/navigation';
import { canUse } from '@/lib/auth/access';
import { requireDoorGoProtectedAccess } from '@/lib/auth/protected-access';
import { loadPublishedShopTime } from '@/lib/jobs/shop-time-server';

export default async function ShopTimePage() {
  const access = await requireDoorGoProtectedAccess();
  if (!canUse(access, 'settings')) redirect('/account');
  return <AppShell navigation={buildProtectedAppNavigation(access)} scrollOwner="workspace">
    <div className="app-workspace app-workspace-region">
      <ManagerShopTimeWorkspace initial={await loadPublishedShopTime()} canEdit />
    </div>
  </AppShell>;
}
