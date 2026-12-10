// Read-only deployment gate. Never print request headers, response bodies or keys.
import {connections,TEST_REF,TEST_IDS} from '../../lib/environment/contract.mjs';
const REQUIRED=['VERCEL','VERCEL_PROJECT_ID','VERCEL_ENV','VERCEL_GIT_COMMIT_REF','SUPABASE_URL','NEXT_PUBLIC_SUPABASE_URL','SUPABASE_SERVICE_ROLE_KEY','NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY'];
const SAFE_GUARD_REASONS=new Map([
  ['unexpected deployment project','deployment project rejected'],
  ['unapproved deployment identity','deployment environment or branch rejected'],
  ['explicit local test identity required','hosted/local identity rejected'],
  ['invalid legacy key','connection key format rejected'],
  ['incorrect legacy key identity','connection key project or role rejected'],
  ['incorrect connection key role','connection key role rejected'],
]);
class VerificationFailure extends Error {
  constructor(category,detail){super(`PERSONAL SERVER CHECK FAILED [${category}]: ${detail}. Application build stopped.`);}
}
function fail(category,detail){throw new VerificationFailure(category,detail);}
export function sanitizedDiagnostic(error){
  // Never print arbitrary exception messages, causes, URLs, headers or response bodies.
  return error instanceof VerificationFailure ? error.message : 'PERSONAL SERVER CHECK FAILED [verification_script]: unexpected internal error. Application build stopped.';
}
export async function verifyServerConnection(env=process.env, transport=fetch) {
  const missing=REQUIRED.filter(name=>!env[name]);
  if(missing.length)fail('missing_environment',`required variable names: ${missing.join(', ')}`);
  const expected=`https://${TEST_REF}.supabase.co`;
  const mismatched=['SUPABASE_URL','NEXT_PUBLIC_SUPABASE_URL'].filter(name=>env[name]!==expected && env[name]!==expected+'/');
  if(mismatched.length)fail('project_url_mismatch',`Personal Apps URL required for variable names: ${mismatched.join(', ')}`);
  try{connections(env);}catch(error){
    const reason=String(error?.message || '').replace(/^DoorGo environment safeguard: /,'');
    fail('isolation_safeguard',SAFE_GUARD_REASONS.get(reason) || 'environment contract rejected');
  }
  const secret=env.SUPABASE_SERVICE_ROLE_KEY;
  const headers={apikey:secret};
  if(secret.startsWith('eyJ')) headers.Authorization=`Bearer ${secret}`;
  let response;
  try{response=await transport(`https://${TEST_REF}.supabase.co/auth/v1/admin/users/${TEST_IDS[0]}`,{headers,redirect:'error',signal:AbortSignal.timeout(15000)});}
  catch{fail('connection_failure','request to pinned Personal Apps endpoint failed or timed out');}
  if(response.status===401 || response.status===403)fail('http_authentication_rejection',`HTTP ${response.status} from pinned Personal Apps endpoint`);
  if(!response.ok)fail('http_response_failure',`HTTP ${response.status} from pinned Personal Apps endpoint`);
  let user;
  try{user=await response.json();}catch{fail('response_validation','expected JSON response was not received');}
  if(user?.id!==TEST_IDS[0])fail('response_validation','approved synthetic account identity not confirmed');
}
if(process.argv[1] && import.meta.url===new URL(process.argv[1],'file:').href){
  try{await verifyServerConnection();console.log('PERSONAL SERVER AUTHENTICATION PASSED: read-only approved test-account lookup.');}
  catch(error){console.error(sanitizedDiagnostic(error));process.exitCode=1;}
}
