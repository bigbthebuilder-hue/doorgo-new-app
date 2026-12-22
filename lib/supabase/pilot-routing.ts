export const PILOT_PROJECT_URL = 'https://pxklvpkngpyglrgiwmwy.supabase.co';
export const PILOT_SCHEMA = 'dg_blank_pilot';
export const PILOT_COOKIE = 'dg-blank-pilot-auth';

export function assertPilotRouting(mode: string | undefined, url: string | undefined, deployment?: string) {
  if (mode !== 'blank-pilot' || url !== PILOT_PROJECT_URL || deployment === 'production') {
    throw new Error('DoorGo Blank Pilot routing configuration is invalid.');
  }
}

export function pilotDatabaseOptions() {
  return { db: { schema: PILOT_SCHEMA }, cookieOptions: { name: PILOT_COOKIE } };
}
