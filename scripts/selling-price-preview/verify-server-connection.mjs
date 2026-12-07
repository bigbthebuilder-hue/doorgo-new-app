// Read-only deployment gate. Never print request headers, response bodies or keys.
import {connections,TEST_REF,TEST_IDS} from '../../lib/environment/contract.mjs';
export async function verifyServerConnection(env=process.env, transport=fetch) {
  connections(env);
  const secret=env.SUPABASE_SERVICE_ROLE_KEY;
  const headers={apikey:secret};
  if(secret.startsWith('eyJ')) headers.Authorization=`Bearer ${secret}`;
  const response=await transport(`https://${TEST_REF}.supabase.co/auth/v1/admin/users/${TEST_IDS[0]}`,{headers,redirect:'error',signal:AbortSignal.timeout(15000)});
  if(!response.ok)throw new Error('Server authentication rejected');
  const user=await response.json();
  if(user.id!==TEST_IDS[0])throw new Error('Unexpected test account identity');
}
if(process.argv[1] && import.meta.url===new URL(process.argv[1],'file:').href){
  try{await verifyServerConnection();console.log('PERSONAL SERVER AUTHENTICATION PASSED: read-only approved test-account lookup.');}
  catch{console.error('PERSONAL SERVER AUTHENTICATION FAILED. Application build stopped; no response or credentials logged.');process.exitCode=1;}
}
