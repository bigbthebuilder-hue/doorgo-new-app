// Proposal only: deliberately contains no network transport and no passwords.
import { readFileSync } from 'node:fs';
const users = JSON.parse(readFileSync('supabase/development/test-accounts.json','utf8'));
console.log(JSON.stringify(users.map(u=>({...u,password:'<GENERATE SECURELY AT PROVISIONING; NEVER COMMIT>'})),null,2));
