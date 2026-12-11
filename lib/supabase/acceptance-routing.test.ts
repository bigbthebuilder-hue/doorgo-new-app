import assert from 'node:assert/strict';
import { assertAcceptanceRouting, acceptanceDatabaseOptions, ACCEPTANCE_PROJECT_URL } from './acceptance-routing';
assert.doesNotThrow(() => assertAcceptanceRouting('acceptance', ACCEPTANCE_PROJECT_URL, 'preview'));
for (const [mode, url, deployment] of [
  [undefined, ACCEPTANCE_PROJECT_URL, 'preview'], ['live', ACCEPTANCE_PROJECT_URL, 'preview'],
  ['test', ACCEPTANCE_PROJECT_URL, 'preview'], ['acceptance', 'https://lwhrhnfnuutpisfpkadb.supabase.co', 'preview'],
  ['acceptance', ACCEPTANCE_PROJECT_URL + '/', 'preview'], ['acceptance', ACCEPTANCE_PROJECT_URL, 'production'],
  ['acceptance', undefined, 'preview'],
]) assert.throws(() => assertAcceptanceRouting(mode, url, deployment), /invalid/);
assert.deepEqual(acceptanceDatabaseOptions(), {db:{schema:'dg_acceptance'},cookieOptions:{name:'dg-v110-acceptance-auth'}});
console.log('Acceptance routing rejects missing, live, Test, Production and mismatched projects; explicit schema and isolated cookie verified.');
