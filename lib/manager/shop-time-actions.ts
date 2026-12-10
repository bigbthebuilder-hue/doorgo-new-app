'use server';
import { revalidatePath } from 'next/cache';
import { canUse } from '@/lib/auth/access';
import { getCurrentDoorGoAccess } from '@/lib/auth/current-access';
import { createAuthenticatedSupabaseServerClient } from '@/lib/supabase/server';
import { isShopTimeRates } from '@/lib/jobs/shop-time-rates';
import { parsePublishedShopTime, type PublishedShopTime } from '@/lib/jobs/shop-time-server';

export async function publishShopTime(revision: number, rates: unknown): Promise<
  { ok: true; settings: PublishedShopTime } | { ok: false; message: string }
> {
  if (!canUse(await getCurrentDoorGoAccess(), 'settings')) return { ok: false, message: 'Settings permission is required.' };
  if (!Number.isSafeInteger(revision) || revision < 0 || !isShopTimeRates(rates)) {
    return { ok: false, message: 'Enter whole, nonnegative minutes for every allowance.' };
  }
  const client = await createAuthenticatedSupabaseServerClient();
  const { data, error } = await client.rpc('dg_publish_shop_time_rates_with_height', { p_expected_revision: revision, p_rates: rates });
  if (error) {
    return { ok: false, message: error.message.includes('shop_time.stale_revision')
      ? 'Someone published newer rates. Reload this page before publishing again.'
      : 'Shop Time could not be published.' };
  }
  revalidatePath('/manager');
  revalidatePath('/jobs', 'layout');
  return { ok: true, settings: parsePublishedShopTime(data) };
}
