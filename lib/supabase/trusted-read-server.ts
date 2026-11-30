import { serverEnvironment } from '../environment/server';
import { guardedFetch } from '../environment/contract.mjs';
import testRpcs from '../environment/test-rpcs.json';
import 'server-only';
import { createClient } from '@supabase/supabase-js';

/** Trusted legacy/read client. Never use this service-role client for user authorization. */
export function createTrustedReadOnlySupabaseClient() {
  const mode = serverEnvironment();
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;

  if (!url || !key) {
    throw new Error('Trusted Supabase read configuration is missing.');
  }

  return createClient(url, key, {
    global: { fetch: guardedFetch(mode,testRpcs) },
    auth: {
      persistSession: false,
      autoRefreshToken: false,
    },
  });
}
