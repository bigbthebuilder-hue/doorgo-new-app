export const PILOT_PROJECT_URL = 'https://pxklvpkngpyglrgiwmwy.supabase.co';
export const PILOT_SCHEMA = 'dg_blank_pilot';
export const PILOT_COOKIE = 'dg-blank-pilot-auth';

export function isBusinessSetupMode(mode = process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT) {
  return mode === 'blank-pilot' || mode === 'dedicated-business';
}

export function assertPilotRouting(mode: string | undefined, url: string | undefined, deployment?: string) {
  if (mode === 'dedicated-business') {
    const ref = process.env.NEXT_PUBLIC_DOORGO_DEDICATED_PROJECT_REF;
    if (ref && /^[a-z]{20}$/.test(ref) && !['pxklvpkngpyglrgiwmwy', 'lwhrhnfnuutpisfpkadb'].includes(ref)
      && url === `https://${ref}.supabase.co`) return;
    throw new Error('DoorGo dedicated project routing configuration is invalid.');
  }
  if (mode !== 'blank-pilot' || url !== PILOT_PROJECT_URL || deployment === 'production') {
    throw new Error('DoorGo Blank Pilot routing configuration is invalid.');
  }
}

export function pilotDatabaseOptions() {
  return { db: { schema: PILOT_SCHEMA }, cookieOptions: { name: process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT === 'dedicated-business' ? `dg-business-${process.env.NEXT_PUBLIC_DOORGO_DEDICATED_PROJECT_REF}-auth` : PILOT_COOKIE } };
}
