import 'server-only';
import { canUse, type CurrentDoorGoAccess } from '@/lib/auth/access';

export function canExportPilotWorkOrders(access: CurrentDoorGoAccess): boolean {
  const developerId = process.env.DOORGO_PILOT_EXPORT_DEVELOPER_ID;
  return process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT === 'blank-pilot'
    && process.env.VERCEL_ENV !== 'production'
    && Boolean(developerId)
    && access.state === 'active'
    && access.user.id === developerId
    && canUse(access, 'settings')
    && canUse(access, 'jobs');
}
