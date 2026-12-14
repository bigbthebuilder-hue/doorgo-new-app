export const LIVE_REF = 'lwhrhnfnuutpisfpkadb';
export const TEST_REF = 'pxklvpkngpyglrgiwmwy';
export const PROJECT_ID = 'prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR';
export const TEST_APP_HOST = 'doorgo-test-bigbthebuilder-hues-projects.vercel.app';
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
export function testUser(id) { if (!TEST_IDS.includes(id)) fail('unapproved test account'); }
export function requestHost(e, host) {
  const mode = identity(e);
  const allowed = e.VERCEL === '1' ? [e.VERCEL_URL,e.VERCEL_BRANCH_URL,...(mode === 'live' ? ['doorgo-new-app.vercel.app'] : [TEST_APP_HOST])] : ['localhost','127.0.0.1','[::1]'];
  if (!allowed.filter(Boolean).includes(host)) fail('unexpected application host');
}
export function externalSending(mode) { if (mode !== 'live') fail('external sending disabled in Test'); }
export function testRequest(url, method, body, rpcs) {
  const u = new URL(url); projectUrl(u.origin,'test');
  const p = u.pathname;
  if (p.startsWith('/auth/v1/admin/users/')) {
    // The existing owner already has a Test profile/session. Directory reads must include it;
    // password changes and all other Auth mutations keep the original synthetic-account allowlist.
    if (method === 'GET' && p === '/auth/v1/admin/users/5f64b154-3cbc-4e39-a2c1-140ec9e7388c') return;
    testUser(p.split('/')[5]);
    if (!['GET','PUT'].includes(method)) fail('test Auth operation denied');
    if (method === 'PUT' && Object.keys(JSON.parse(body || '{}')).some(k=>k !== 'password')) fail('test Auth fields denied');
    return;
  }
  if (p.startsWith('/auth/v1/admin') || /\/(signup|invite|recover|otp|resend|magiclink)$/.test(p)) fail('shared Auth operation denied');
  if (p === '/auth/v1/user' && method === 'PUT' && Object.keys(JSON.parse(body || '{}')).some(k=>k !== 'password')) fail('test user fields denied');
  if (/^\/auth\/v1\/(token|logout|user|.well-known\/jwks.json)$/.test(p)) return;
  if (/^\/rest\/v1\/dg_[a-z_]+$/.test(p)) return;
  if (p.startsWith('/rest/v1/rpc/') && rpcs.includes(p.split('/').at(-1))) {
    const input = method === 'GET' ? Object.fromEntries(u.searchParams) : JSON.parse(body || '{}');
    for (const [k,v] of Object.entries(input)) if (['p_user_id','p_actor_user_id','p_target_user_id'].includes(k) && v) testUser(v);
    return;
  }
  fail('non-DoorGo endpoint denied');
}
export function guardedFetch(mode, rpcs, transport = fetch) {
  return async (input, init) => {
    if (mode === 'test') {
      const request = new Request(input, init);
      testRequest(request.url,request.method,await request.clone().text(),rpcs);
    }
    return transport(input,init);
  };
}
