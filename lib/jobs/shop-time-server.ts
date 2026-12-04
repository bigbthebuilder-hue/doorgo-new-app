import 'server-only';
import { createAuthenticatedSupabaseServerClient } from '@/lib/supabase/server';
import { isShopTimeRates, type ShopTimeRates } from './shop-time-rates';

export type PublishedShopTime = { revision: number; rates: ShopTimeRates };

export function parsePublishedShopTime(value: unknown): PublishedShopTime {
  if (!value || typeof value !== 'object' || !('rates' in value) || !('revision' in value)
      || !isShopTimeRates(value.rates) || typeof value.revision !== 'number'
      || !Number.isSafeInteger(value.revision) || value.revision < 0) {
    throw new Error('Invalid Shop Time settings.');
  }
  return { revision: value.revision, rates: value.rates };
}

export async function loadPublishedShopTime(): Promise<PublishedShopTime> {
  const client = await createAuthenticatedSupabaseServerClient();
  const { data, error } = await client.rpc('dg_load_shop_time_rates');
  if (error) throw new Error('Shop Time settings could not be loaded.');
  return parsePublishedShopTime(data);
}
