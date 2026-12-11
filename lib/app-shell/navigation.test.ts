import assert from 'node:assert/strict';
import type { CurrentDoorGoAccess } from '../auth/access';
import { buildProtectedAppNavigation, buildPublicAppNavigation, isAppNavigationItemActive, protectedLandingDestination } from './navigation';

function access(permissions: Record<string, 'none' | 'view' | 'use'>): CurrentDoorGoAccess {
  return {
    state: 'active',
    user: { id: 'user-1', email: 'test@example.invalid' },
    profile: {
      userId: 'user-1', displayName: 'Test User', active: true, isManager: false,
      companyLocation: null, mustChangePassword: false,
    },
    permissions,
  };
}

assert.deepEqual(buildPublicAppNavigation().map((item) => item.href), ['/production-board']);
assert.equal(isAppNavigationItemActive('/production-board', buildPublicAppNavigation()[0]), true);
assert.equal(isAppNavigationItemActive('/production-schedule', buildPublicAppNavigation()[0]), false);

const none = buildProtectedAppNavigation(access({})).map(item => item.href);
assert.deepEqual(none, ['/glass-calculator', '/account']);
const jobsAccess=access({calendar:'view',jobs:'view'});
const jobsItem=buildProtectedAppNavigation(jobsAccess).find(item=>item.href==='/jobs')!;
assert.ok(jobsItem);
assert.equal(isAppNavigationItemActive('/jobs/example/edit',jobsItem),true);
assert.equal(isAppNavigationItemActive('/jobs/new',jobsItem),false);
for(const level of ['none','view','use'] as const){
 const items=buildProtectedAppNavigation(access({calendar:'use',jobs:level}));
 assert.equal(items.some(item=>item.href==='/jobs/new'),level==='use');
 assert.equal(items.some(item=>item.label==='Home'),false);
}
const productionAccess=access({calendar:'use',jobs:'use',production:'use',production_checkpoints:'use'});
const production=buildProtectedAppNavigation(productionAccess).map(item=>item.href);
assert.ok(production.includes('/production-board'));
assert.ok(!production.includes('/production-schedule'));
assert.ok(!production.includes('/production-recovery'));
assert.ok(!production.includes('/production-checkpoints'));
assert.ok(!buildProtectedAppNavigation(access({production:'use'})).some(item=>item.href==='/production-board'));
const admin=buildProtectedAppNavigation(access({administration:'use'}));
assert.ok(admin.some(item=>item.href==='/manager'));
assert.ok(admin.some(item=>item.href==='/production-board'));
assert.ok(!admin.some(item=>item.href==='/production-checkpoints'));
assert.ok(!buildProtectedAppNavigation(access({production_checkpoints:'view'})).some(item=>item.href==='/production-checkpoints'));
assert.equal(protectedLandingDestination(access({production_checkpoints:'view'})),'/glass-calculator');
assert.equal(protectedLandingDestination(jobsAccess),'/calendar');
assert.equal(protectedLandingDestination(access({documents:'view'})),'/documents');
assert.equal(protectedLandingDestination(access({})), '/glass-calculator');
const create=buildProtectedAppNavigation(productionAccess).find(item=>item.href==='/jobs/new')!;
assert.equal(create.prominent,true);
assert.equal(isAppNavigationItemActive('/jobs/new',create),true);
for(const state of ['inactive_profile','setup'] as const){
 const denied=access({administration:'use'});
 if(denied.state==='active'){
  if(state==='inactive_profile'){denied.profile.active=false;Object.assign(denied,{state:'inactive_profile'});}
  else denied.profile.mustChangePassword=true;
 }
 assert.deepEqual(buildProtectedAppNavigation(denied).map(item=>item.href),['/account']);
 assert.equal(protectedLandingDestination(denied),'/account');
}
console.log('PASS navigation: effective permissions, new Job, retired checkpoint/recovery links, administrator and denied/setup access.');
