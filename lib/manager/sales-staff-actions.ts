'use server';

import { revalidatePath } from 'next/cache';
import { createAuthenticatedSupabaseServerClient } from '@/lib/supabase/server';
import { getCurrentDoorGoAccess } from '@/lib/auth/current-access';
import { canUse } from '@/lib/auth/access';

export async function saveSalesStaff(id: string, revision: number, eligible: boolean, userId: string | null) {
  if (!canUse(await getCurrentDoorGoAccess(), 'settings')) return { ok: false, message: 'Settings permission is required.' };
  const client = await createAuthenticatedSupabaseServerClient();
  const { error } = await client.rpc('dg_save_sales_staff', {
    p_staff_id: id, p_revision: revision, p_sales_staff: eligible, p_linked_user_id: userId,
  });
  if (error) return { ok: false, message: error.message.includes('stale_revision')
    ? 'The staff record changed. Reload and try again.' : 'Sales staff settings could not be saved.' };
  revalidatePath('/manager');
  return { ok: true, message: 'Saved.' };
}
