import { acceptanceDatabaseOptions, assertAcceptanceRouting } from './acceptance-routing';
import 'server-only';
import { createClient } from '@supabase/supabase-js';

/** Trusted legacy/read client. Never use this service-role client for user authorization. */
export function createTrustedReadOnlySupabaseClient() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;

  if (!url || !key) {
    throw new Error('Trusted Supabase read configuration is missing.');
  }

  assertAcceptanceRouting(process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT, url, process.env.VERCEL_ENV);
  return createClient(url, key, {
    db: acceptanceDatabaseOptions().db,
    auth: {
      persistSession: false,
      autoRefreshToken: false,
    },
  });
}
