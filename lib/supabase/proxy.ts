import { serverEnvironment } from '../environment/server';
import { guardedFetch } from '../environment/contract.mjs';
import testRpcs from '../environment/test-rpcs.json';
import { createServerClient } from '@supabase/ssr';
import { NextResponse, type NextRequest } from 'next/server';
import { getPublicSupabaseEnvironment } from './public-env';

export async function refreshSupabaseSession(request: NextRequest) {
  const mode = serverEnvironment();
  let response = NextResponse.next({ request });
  const { url, publishableKey } = getPublicSupabaseEnvironment();
  const supabase = createServerClient(url, publishableKey, {
    global: { fetch: guardedFetch(mode,testRpcs) },
    cookies: {
      getAll() {
        return request.cookies.getAll();
      },
      setAll(cookiesToSet) {
        cookiesToSet.forEach(({ name, value }) => request.cookies.set(name, value));
        response = NextResponse.next({ request });
        cookiesToSet.forEach(({ name, value, options }) =>
          response.cookies.set(name, value, options),
        );
      },
    },
  });

  await supabase.auth.getClaims();
  return response;
}
