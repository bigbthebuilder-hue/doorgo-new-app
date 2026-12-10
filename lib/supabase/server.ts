import { serverEnvironment } from '../environment/server';
import { guardedFetch } from '../environment/contract.mjs';
import testRpcs from '../environment/test-rpcs.json';
import 'server-only';
import { createServerClient } from '@supabase/ssr';
import { cookies } from 'next/headers';
import { getPublicSupabaseEnvironment } from './public-env';

export async function createAuthenticatedSupabaseServerClient() {
  const mode = serverEnvironment();
  const cookieStore = await cookies();
  const { url, publishableKey } = getPublicSupabaseEnvironment();

  return createServerClient(url, publishableKey, {
    global: { fetch: guardedFetch(mode,testRpcs) },
    cookies: {
      getAll() {
        return cookieStore.getAll();
      },
      setAll(cookiesToSet) {
        try {
          cookiesToSet.forEach(({ name, value, options }) =>
            cookieStore.set(name, value, options),
          );
        } catch {
          // Server Components cannot write cookies. proxy.ts handles refresh writes.
        }
      },
    },
  });
}
