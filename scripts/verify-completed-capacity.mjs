// Local-only capacity regression checks. No hosted clients or credentials are loaded.
import assert from 'node:assert/strict';
import { readFileSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { execFileSync } from 'node:child_process';
import ts from 'typescript';
const output = mkdtempSync(join(tmpdir(), 'doorgo-v111-'));
try {
  execFileSync('node', ['node_modules/typescript/bin/tsc', '--pretty', 'false', '--strict', '--target', 'es2022', '--module', 'commonjs', '--moduleResolution', 'node', '--esModuleInterop', '--skipLibCheck', '--outDir', output,
    'lib/production-board/completed-capacity.test.ts', 'lib/production-bookings/allocation-accounting.test.ts', 'lib/production-bookings/consolidated-production.test.ts'], { stdio: 'inherit' });
  for (const file of ['production-board/completed-capacity', 'production-bookings/allocation-accounting', 'production-bookings/consolidated-production']) {
    execFileSync('node', [join(output, file + '.test.js')], { stdio: 'inherit' });
  }
  const source = readFileSync('lib/production-schedule/destination-preview-service.ts', 'utf8');
  const compiled = ts.transpileModule(source, { compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022 } }).outputText;
  const destination = [
    { shop_hours: 3, completed_at: '2026-12-08T20:00:00Z', legacy_assumed_completed: false, booking_kind: 'production' },
    { shop_hours: 2, completed_at: null, legacy_assumed_completed: true, booking_kind: 'production' },
    { shop_hours: 1, completed_at: null, legacy_assumed_completed: false, booking_kind: 'production' },
    { shop_hours: 100, completed_at: null, legacy_assumed_completed: false, booking_kind: 'delivery' },
  ];
  const moving = { booking_id: 'moving', production_date: '2026-12-07', shop_hours: 4, booking_kind: 'production',
    status: 'active', schedule_status: 'confirmed', board_visible: true, locked: false, completed_at: null, cancelled_at: null, deleted_at: null };
  let queries = 0;
  const fakeClient = { from: () => {
    const index = queries++;
    let rows = destination;
    const query = {
      select() { return query; },
      eq(key, value) { if (key in destination[0]) rows = rows.filter(row => row[key] === value); return query; },
      is(key, value) { if (key in destination[0]) rows = rows.filter(row => row[key] === value); return query; },
      neq() { return query; },
      maybeSingle() { return Promise.resolve({ data: moving, error: null }); },
      then(resolve) { return Promise.resolve({ data: index === 0 ? moving : rows, error: null }).then(resolve); },
    };
    return query;
  } };
  const modules = {
    'server-only': {},
    '@/lib/auth/access': { getPermissionAccess: () => 'use' },
    '@/lib/auth/current-access': { getCurrentDoorGoAccess: async () => ({ state: 'active' }) },
    '@/lib/production-board/capacity-queries': { loadDailyCapacityReadOnly: async () => [{ availableHours: 8, source: 'calculated', isClosed: false }] },
    '@/lib/supabase/trusted-read-server': { createTrustedReadOnlySupabaseClient: () => fakeClient },
    '../production-board/date-utils': { addDaysToDateOnly: () => '2026-12-09' },
    './move-ui-contract': { isValidProductionScheduleDate: value => /^2026-12-0[78]$/.test(value) },
  };
  const exports = {};
  new Function('require', 'exports', compiled)(name => {
    assert.ok(name in modules, 'unexpected dependency: ' + name);
    return modules[name];
  }, exports);
  const result = await exports.loadProductionScheduleDestinationPreview({ bookingId: 'moving', expectedProductionDate: '2026-12-07', destinationProductionDate: '2026-12-08' });
  assert.equal(result.ok, true);
  assert.equal(result.preview.currentPlannedHours, 6, 'preview counts completed, legacy and outstanding production once');
  assert.equal(result.preview.projectedPlannedHours, 10);
  assert.equal(result.preview.overload, true);
  console.log('PASS destination preview retains completed capacity and excludes fulfillment.');
} finally {
  rmSync(output, { recursive: true, force: true });
}
