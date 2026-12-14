/** Dedicated acceptance branch: a missing/mismatched setting never selects public. */
export const ACCEPTANCE_PROJECT_URL = 'https://pxklvpkngpyglrgiwmwy.supabase.co';
export const ACCEPTANCE_SCHEMA = 'dg_acceptance';
export const ACCEPTANCE_COOKIE = 'dg-v110-acceptance-auth';

export function assertAcceptanceRouting(mode: string | undefined, url: string | undefined, deployment?: string) {
  if (mode !== 'acceptance' || url !== ACCEPTANCE_PROJECT_URL || deployment === 'production') {
    throw new Error('DoorGo acceptance routing configuration is invalid.');
  }
}

export function acceptanceDatabaseOptions() {
  return { db: { schema: ACCEPTANCE_SCHEMA }, cookieOptions: { name: ACCEPTANCE_COOKIE } };
}
