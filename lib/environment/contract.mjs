export const LIVE_REF = 'lwhrhnfnuutpisfpkadb';
export const TEST_REF = 'pxklvpkngpyglrgiwmwy';
export const PROJECT_ID = 'prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR';
export const TEST_BRANCH = 'development/doorgo-test-environment';
export const TEST_IDS = [1,2,3,4].map(n => `d0600000-0000-4000-8000-00000000000${n}`);
function fail(message) { throw new Error(`DoorGo environment safeguard: ${message}`); }
export function identity(e) {
  if (e.VERCEL === '1') {
    if (e.VERCEL_PROJECT_ID !== PROJECT_ID) fail('unexpected deployment project');
    if (e.VERCEL_ENV === 'production' && e.VERCEL_GIT_COMMIT_REF === 'main') return 'live';
    if (e.VERCEL_ENV === 'preview' && e.VERCEL_GIT_COMMIT_REF === TEST_BRANCH) return 'test';
    fail('unapproved deployment identity');
  }
  if (e.DOORGO_LOCAL_TEST !== '1' || e.VERCEL_ENV || e.VERCEL_PROJECT_ID) fail('explicit local test identity required');
  return 'test';
}
export function projectUrl(value, mode) {
  const expected = `https://${mode === 'live' ? LIVE_REF : TEST_REF}.supabase.co`;
  if (value !== expected && value !== expected + '/') fail('missing, incorrect or mixed project URL');
  return expected;
}
export function key(value, mode, role) {
  if (!value) fail('missing connection key');
  if (value.startsWith('eyJ')) {
    let payload;
    try { payload = JSON.parse(atob(value.split('.')[1].replace(/-/g,'+').replace(/_/g,'/'))); } catch { fail('invalid legacy key'); }
    if (payload.ref !== (mode === 'live' ? LIVE_REF : TEST_REF) || payload.role !== role) fail('incorrect legacy key identity');
  } else if (!value.startsWith(role === 'anon' ? 'sb_publishable_' : 'sb_secret_')) fail('incorrect connection key role');
  return value;
}
export function connections(e, builtMode) {
  const mode = identity(e);
  if (builtMode && builtMode !== mode) fail('build/runtime identity mismatch');
  projectUrl(e.SUPABASE_URL,mode); projectUrl(e.NEXT_PUBLIC_SUPABASE_URL,mode);
  key(e.SUPABASE_SERVICE_ROLE_KEY,mode,'service_role'); key(e.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY,mode,'anon');
  if (e.SUPABASE_ANON_KEY) key(e.SUPABASE_ANON_KEY,mode,'anon');
  return mode;
}
