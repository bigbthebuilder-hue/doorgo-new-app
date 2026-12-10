'use client';
import { guardedFetch } from '../environment/contract.mjs';
import testRpcs from '../environment/test-rpcs.json';

import { createBrowserClient } from '@supabase/ssr';
import { getPublicSupabaseEnvironment } from './public-env';

export function createAuthenticatedSupabaseBrowserClient() {
  const { url, publishableKey } = getPublicSupabaseEnvironment();
  return createBrowserClient(url, publishableKey, { global: { fetch: guardedFetch(process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT,testRpcs) } });
}
