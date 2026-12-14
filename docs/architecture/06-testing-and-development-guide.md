# 06 — Testing and development guide

## v1.1.0 acceptance isolation — December 11 continuation

See [hosted isolation checkpoint](../releases/2026-12-11-v110-hosted-isolation.md). The exact prior local coexistence patch is retained unchanged. Scoped hosted catalog checks passed, but Data API configuration is inaccessible until dashboard sign-in. No acceptance schema, compatible fallback or v1.1.0 Preview exists. Public tables remain the stable Test lane; candidate migrations must never target them. No runtime behavior changed.

## DG-02 targeted verification

`node scripts/verify-dg02-adapter.mjs` verifies the existing Save protocol/error handling. `scripts/verify-dg02-database.mjs` reuses the preserved synthetic Test catalog in disposable PGlite, adds production price protection, then applies DG-02 and verifies linked identity preservation, conflicts, permissions, revision/CAS rollback and completed appointment handling. No hosted credentials or connection are accepted. See [commands, results and remaining hosted acceptance](../releases/dg02-sales-order-renumbering.md).

## Coordinated password-security release

See the [operator cutover runbook](../password-security-cutover-runbook.md) for the nine-file SQL order, same-session acknowledgements, old-writer pause, compatible deployment, six-workflow acceptance and fail-closed recovery. Prepared from `8ff5ab2`; owner-supplied hosted structural checks are not runtime verification. No migration or deployment is performed by this documentation.

The three legacy verifier expectations were updated to current behavior: protected Production Board access, shared full Calendar edit fields, and reviewed read-only enrichment. Historical migration hashes and completion-contract checks remain; later migrations are checked for direct completion-RPC redefinition instead of banning every mention of completion. Application behavior is unchanged.

## Google Calendar retirement regression check

Run `node scripts/verify-google-calendar-retirement.mjs` ([source](../../scripts/verify-google-calendar-retirement.mjs)). It checks tracked application/configuration and non-verifier scripts for known Google Calendar API, OAuth, sync/reconnect and dependency patterns, with positive/negative detector cases. Historical SQL migrations, documentation and tests are excluded; historical IDs and Google Fonts are allowed. This is a focused static guard, not exhaustive detection of arbitrary HTTP code or proof that external Apps Script jobs stopped. Preserve native Calendar/Job synchronization and bridge-derived capacity when reviewing retirement changes.

## Legacy-administration restriction verification

Prepared from `fe6af88`. Run `node scripts/verify-legacy-admin-restriction.mjs`: verifies the exact two-function/four-grantee RESTRICT scope, cutover/prerequisite checks, effective and member-role execution denial before commit, absence of other DDL/DML/role changes, preserved application boundaries and ordered pending migration filenames. Negative source mutations exercise missing PUBLIC revocation, removed privilege/membership checks, a downgraded error and accidental provisioning-target changes. These are static contract checks, **not PostgreSQL execution or inheritance tests**.

Also run `node scripts/verify-password-authority.mjs`, `node scripts/verify-business-access.mjs`, `node scripts/verify-admin-users.mjs`, `node scripts/verify-password-workflow-actions.mjs`, `npx.cmd eslint scripts/verify-legacy-admin-restriction.mjs` and `git diff --check`. No new environment or migration execution is needed for these checks. Remaining SQL Editor compatibility questions and coordinated cutover safeguards are in [security](03-authentication-and-security.md#legacy-administration-cutover-restriction); the dependency order is in [database ownership](02-database-and-data-ownership.md#final-legacy-administration-restriction-and-pending-sequence).

## Connected password-workflow verification

Prepared from `be2911f`. Run `node scripts/verify-password-workflow-actions.mjs` for real setup/admin actions and service bindings with mocked server dependencies, deactivation authorization/error cases, and static reactivation-form wiring. It tests successful completion/receipt recovery, rejection, unknown/stale/mismatched results, and confirmed mutation with failed refresh. It does **not** prove browser interaction or real Supabase behavior.

Retain `node scripts/verify-employee-password-setup.mjs`, `node scripts/verify-admin-password-reset.mjs`, `node scripts/verify-password-reactivation.mjs`, `node scripts/verify-password-require-change.mjs` and `node scripts/verify-admin-users.mjs`. Import-boundary assertions now permit only the explicit server callers instead of asserting all adapters are inactive. Existing Auth/concurrency simulations remain unchanged. `node scripts/verify-password-authority.mjs` checks the staged SQL cutover guard and absence of the legacy application completion caller; it cannot prove hosted application/non-application. Run `node scripts/verify-business-access.mjs` and `node scripts/verify-permission-routing.mjs` for permission regressions, plus TypeScript, scoped ESLint and production build.

Manual acceptance after separately authorized coordinated deployment: all six employee workflows; first-login and required-change gating; self-reset; failed/unknown reset; reactivation not becoming active before confirmed reset; setup/logout availability and unchanged normal login. SQL runtime authorization against the effective business schema and real Auth/session behavior remain outstanding. Do not create or connect to a database merely to run the offline commands above.

The historical `verify-phase-2f-c1-auth-contract.mjs` still fails its repository-wide “Only the password-setup RPC may be introduced in Phase 2F-C1” assertion; this was reproduced using `be2911f` sources. Its setup-action assertions now describe trusted completion, but the older broad RPC allowlist remains a separate maintenance issue. Do not treat this verifier as passing or weaken current operation tests to satisfy its obsolete phase limit.


## Stage 5A focused authorization verification

Prepared from `aeb0ef9`. Run `node scripts/verify-business-access.mjs` for allowlist/body-shape coverage and trusted-caller safeguards; it is static analysis, not PostgreSQL execution. Existing `node scripts/verify-permission-routing.mjs`, `node scripts/verify-calendar-operational-permissions.mjs`, `node scripts/verify-calendar-linked-notes.mjs` and `node scripts/verify-admin-users.mjs` cover routing, mocked Calendar boundaries and admin behavior. [Access tests](../../lib/auth/access.test.ts) exercise all nine permissions across active/setup/view/use combinations; [manager tests](../../lib/jobs/manager-job-delete-contract.test.ts) reject restricted managers.

[verify-business-access-local.sql](../../scripts/verify-business-access-local.sql) is rollback-only and requires a separately prepared loopback, nondefault-port `doorgo_notes_test`, the effective business schema and Stage 5A migration, a Calendar-use employee and populated Calendar items. It is **not compatible with the minimal password-operation bootstrap**. It tests real role execution of all 31 guarded boundaries, business SELECT restrictions, self-profile access, eligible Calendar use and anonymous denial. Run only after authorized fixture preparation, with explicit safe connection parameters. Do not apply legacy-completion retirement to obtain this fixture. Existing linked-notes runtime tests remain required for detailed linkage/view-only regression coverage. No runtime SQL execution is claimed by the static checks.

Stage 5A application and SQL are coordinated-cutover work; these verification commands do not authorize hosted access or automatic migration application.

Verified against `7d21f975e103c49a7cfde7e171fd9e8ab563015a` on `main`, 2026-10-15. Commands and paths were inspected, not executed as application verification. This documentation task did not install dependencies, run tests/builds, inspect hosted services or apply SQL. Series completion does not certify current test health.

Start with the [application map](01-application-overview.md), [database ownership](02-database-and-data-ownership.md), [security boundaries](03-authentication-and-security.md), [geometry](04-door-geometry-and-configuration.md) or [Calendar/production](05-calendar-and-production-workflows.md), according to the change. Recheck only affected source paths and later Git changes rather than repeating the full investigation.

## Environment and startup

[package.json](../../package.json) and [lockfile](../../package-lock.json) define Next.js 16.2.10, React 19.2.4, TypeScript 5, Tailwind 4, Supabase SSR/JS, pdf-lib, Resend, ESLint 9 and Playwright React component testing. The installed Next package declares Node `>=20.9.0`; no repository Node-version pin or root engines policy was found. `@types/node` is not a runtime requirement. Verify the installed guidance under `node_modules/next/dist/docs/` before changing Next behavior, as required by [AGENTS.md](../../AGENTS.md).

Existing commands, for use only within an authorized development task:

| Purpose | PowerShell command / prerequisite |
| --- | --- |
| Install locked dependencies | `npm.cmd ci` — installation changes local dependencies; do not run merely to inspect documentation |
| Start local app | `npm.cmd run dev` |
| Typecheck | `npx.cmd tsc --noEmit` — inspect generated/incremental artifacts in Git status afterward |
| Scoped lint | `npx.cmd eslint <changed-TS-or-TSX-paths>` — replace the placeholder with actual paths |
| Repository lint | `npm.cmd run lint` |
| Production build / serve | `npm.cmd run build`, then `npm.cmd run start` — broader than a focused unit check |
| Diff hygiene | `git diff --check` |

Environment categories (names only): public browser/auth configuration is `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`; trusted server access uses `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY`; email uses `RESEND_API_KEY` and `DOORGO_EMAIL_FROM`. Consult [public client configuration](../../lib/supabase/public-env.ts), [trusted client](../../lib/supabase/trusted-read-server.ts), and [email provider](../../lib/jobs/work-order-email-provider.ts). Never copy real environment values into reports, fixtures or browser bundles.

The normal application uses authenticated hosted persistence; local repositories/test shims are not a production fallback. No tracked `supabase/config.toml` was found. The repository does not establish a turnkey local Supabase stack or complete baseline schema: shared legacy objects have prerequisites outside the migration chain. Do not invent a local reset/start procedure or connect to hosted Supabase just to run isolated contracts.

## What the tests actually prove

| Test layer | Locations / limits |
| --- | --- |
| Unit and domain contracts | Colocated `lib/**/*.test.ts`; many scripts compile selected files into `.tmp-*`, execute Node assertions, then clean up on success. A failed chained command can leave artifacts. No generic `npm test` script exists. |
| Service/adapter integration | [Hosted adapter tests](../../lib/jobs/hosted-job-intake-repository.test.ts), [email runtime tests](../../lib/jobs/work-order-send-runtime.test.ts), [admin tests](../../lib/admin/users-service.test.ts) exercise boundaries with controlled dependencies. “Hosted” in a filename is not proof of a remote round trip. |
| Browser components | [Desktop shell config](../../playwright-desktop-shell.config.ts), [Calendar permissions config](../../playwright-calendar-permissions.config.ts), [J3c config](../../playwright-ct.config.ts) use `@playwright/experimental-ct-react`. Action/navigation/server-only shims and component mounting do not exercise the whole Next server or live RLS. Artifacts generally go to OS temporary directories. |
| Focused Intake harness | [Door Intake config](../../playwright-door-intake.config.ts) inherits the desktop config but has an independent component cache and matches **only** `door-mode.spec.tsx` and `door-line-comparison.spec.tsx`. It cannot run arbitrary glass/slab specs just because they render Intake. |
| Static source/SQL checks | `scripts/verify-*.mjs` often assert source strings, migration structure or protected-file invariants. For example [hosted persistence verifier](../../scripts/verify-hosted-native-job-persistence.mjs) reads SQL locally. Others also compile/run contracts; inspect the script before classifying it. |
| PDF/document | [Document tests](../../lib/jobs/work-order-document-contract.test.ts), [PDF tests](../../lib/jobs/work-order-pdf-contract.test.ts) cover output contracts/layout. [HTTP route verifier](../../scripts/verify-work-order-pdf-route.mjs) exercises the actual route export with a synthetic repository; it requires compiled modules, defaulting to `.tmp-stabilization`, and does not test Next route discovery. |
| Database acceptance/probes | SQL files under [scripts](../../scripts/) include catalog reads, mutation probes, rollback-contained acceptance and destructive rollback scripts. [Calendar rollback probe](../../scripts/verify-calendar-corrections-hosted-rollback.sql) invokes mutations inside a transaction. “Rollback” does not mean read-only or permission to execute it. |
| Manual acceptance | Real print preview, readable PDF pagination, live role/RPC behavior, save/reopen and external-service behavior remain separate evidence. [Release discipline](../DOORGO_TESTING_AND_RELEASE.md) supplies review guidance; historical wording must be reconciled with current code. |

No tracked GitHub Actions workflow was found. Local verifiers are not evidence of mandatory CI or deployed checks. External CI, deployment gates and hosted runtime configuration remain unknown.

## Feature-to-test selection

These are existing commands, not a mandatory full-suite checklist. Run the smallest relevant set, then expand for demonstrated shared dependencies. `npm run` can be written `npm.cmd run` in PowerShell.

| Changed area | Starting checks and extensions |
| --- | --- |
| Intake/create/edit | `npm run verify:native-job-intake-j1`; `npm run verify:native-job-intake-j2a`; `npm run verify:hosted-native-job-adapter`. Mode/comparison UI: `npx.cmd playwright test -c playwright-door-intake.config.ts --workers=1`. |
| Geometry/calculators | `npm run verify:native-job-intake-j2b1`; `npm run verify:native-non-glass-frame-cut`; `npm run verify:native-job-intake-glass-unit-builder`. Also inspect [reconciliation tests](../../lib/jobs/glass-door-setup-reconciliation.test.ts) and [exception tests](../../lib/jobs/geometry-exception.test.ts); not every colocated test is included by these scripts. |
| Work Orders/PDF/email | `npm run verify:native-job-intake-j3a`; `npm run verify:native-job-intake-j3b`; `npm run verify:native-job-intake-j3c`; `npm run verify:native-job-intake-diagram-preference`. Browser email harness: `npm run verify:j3c:browser-isolation`, then `npm run verify:j3c:browser`. |
| Calendar/bookings | `npm run verify:calendar-interaction-presentation`; `npm run verify:calendar-production-order`; `npm run verify:calendar-needs-attention`; `node scripts/verify-calendar-operational-permissions.mjs`; `npx.cmd playwright test -c playwright-calendar-permissions.config.ts --workers=1`. |
| Production scheduling/recovery | `npm run verify:phase-2f-e2b-production-reschedule-contract`; `npm run verify:phase-2f-d3-production-recovery-ui`; `npm run verify:phase-2f-f1-production-completion-contract`; `npm run verify:phase-2f-c3-checkpoint-actions`. |
| Capacity/Away/holidays | `npm run verify:capacity-contract`; `npm run verify:production-board-capacity`; `npm run verify:staff-away-foundation`; `npm run verify:capacity-exceptions`; `node scripts/verify-staff-away-maximum.mjs`. |
| Manager/admin | `npm run verify:manager-capacity-foundation`; `npm run verify:admin-users`; `npm run verify:manager-native-job-delete`. |
| Auth/permissions | `npm run verify:phase-2f-c1-auth-contract`; `npm run verify:permission-routing`; affected feature's permission tests as well. |
| Migrations/RPCs | `npm run verify:hosted-native-job-persistence`; `npm run verify:hosted-native-job-migration-package`; `npm run verify:phase-2f-c2-checkpoint-rpcs`; relevant Calendar SQL verifiers. These local checks do not replace separately authorized database acceptance. |
| Imports/identifiers | `npm run verify:legacy-job-transfer-contract`; `npm run verify:legacy-transfer-import-review`; `npm run verify:legacy-transfer-persistence`; `npm run verify:legacy-transfer-hosted-package`. |
| Fulfillment/synchronization | `npm run verify:calendar-fulfillment-families`; `npm run verify:calendar-unified-delete-lifecycle`; `node scripts/verify-calendar-job-sync.mjs`; `node scripts/verify-calendar-full-edit.mjs`. |

For an individual desktop component spec, use its matching config, for example `npx.cmd playwright test -c playwright-desktop-shell.config.ts tests/desktop-shell/glass-calculator-print.spec.tsx --workers=1`. Check inherited aliases and `testMatch` first. Archive and import have dedicated [archive](../../playwright-native-job-archive.config.ts) and [import](../../playwright-legacy-transfer-import.config.ts) configs. Do not repair unrelated Calendar shims solely to run a door test without first checking harness selection.

## Cross-feature regression priorities

| Shared dependency | Additional evidence to seek |
| --- | --- |
| Job IDs/SO/portions | Transfer identifier tests, native link enrichment, Calendar identity, current-portion uniqueness, backorder lifecycle, Work Order filename/identity and saved reopen. Never derive persistence IDs from formatted titles. |
| Job/fulfillment sync | Exercise combined and dedicated triggers, repeated obligations, null fulfillment plan, completion/deletion and stale Job revision. Local source checks cannot establish live trigger ordering/concurrency. |
| Geometry/rounding | Forward calculations, inverse reconciliation, serialization/reopen, exceptions, diagrams and PDF dimensions. Include Interior/Exterior, DD, LOW-PRO, J-4-S, No Jamb and custom/RO sizing relevant to the change. |
| Production/capacity | Separate completion from planned starts and actual carry; check Needs Attention, day order, recovery, unknown capacity and checkpoints. |
| Away/holidays | Date ranges, partial maximum, overlap, effective staff version, closure/special-day/override precedence and repeated recalculation without double deduction. |
| Permissions/RLS | UI view/use plus direct action/RPC checks; Calendar-only versus planning, setup-required/inactive accounts, manager deletion and company scope. Mocked browser gates do not prove SQL enforcement. |
| PDF | Realistic long values, wrapping/pagination, preflight/acknowledgement, revision conflict, download/preview/email authority and standalone browser printing. A synthetic route test cannot prove the running Next route is registered. |

## Safe change sequence

1. Check branch/HEAD and complete Git status; preserve unrelated work. Read the task, [governance](../../AGENTS.md), relevant architecture chapter and current contract. Architecture is a map, not authority to change product rules.
2. Trace the affected producer, all consumers and effective SQL definitions. Use targeted searches; check later `ALTER`/grant/dynamic patches rather than stopping at the first function definition.
3. Capture relevant baseline failures when needed, then make the smallest authorized change. Keep geometry, permission and persistence authority in existing shared modules.
4. Run focused contracts and the correct component harness. Typecheck and scoped ESLint apply to code changes. Broaden to dependent features/build only when risk and authorization justify it; do not equate a full lint/build with business acceptance.
5. Review diffs, generated artifacts and status. Report exact commands/results, pre-existing failures, skipped checks and remaining manual acceptance. Never silently amend a stale fixture to conceal changed behavior.
6. Stage only intended files and commit only when the task authorizes it. Push, deploy, database changes and hosted writes require their own explicit authorization. Stop at the requested checkpoint.

## Database safety

Security Fix 1 coverage (2026-10-15, based on `d86e55a`): `node scripts/verify-calendar-linked-notes.mjs` checks the forward migration's predicate/grants statically. [Local database authorization checks](../../scripts/verify-calendar-linked-notes-local.sql) exercise the actual RPC as Calendar-use-only and view-only actors, mixed/duplicate Job IDs, archived/unlinked/deleted/Note-only cases, completed items, and a linked item created by another user. They require an already migrated, seeded, isolated local PostgreSQL database named `doorgo_notes_test`; missing fixtures fail. The script rolls back its temporary test state and does not seed application tables or apply migrations. No local PostgreSQL/Docker/Supabase executable was available for this task, so runtime tests were not run. Static success is not authorization proof; inspect the script's local-only guard and prerequisites before separately authorized execution. Existing Calendar permission/full-edit verifiers remain regression checks for unchanged paths.

Local migrations are proposed source history, not proof of hosted application. No local filename establishes the current remote schema or pending-migration set. Inspect effective history and shared-object ownership in [Task 2](02-database-and-data-ownership.md); do not alter another application's objects based on a DoorGo caller alone.

Before any separately authorized migration, identify the exact target, remote history, prerequisites and complete pending set using approved read-only inspection. Do not assume a push applies one file. Review rollback scripts for dependencies/data loss and dynamic patch predecessor hashes; they are not generic undo commands. Transaction rollback probes still execute writes/triggers and may acquire locks or consume sequence values. Service-role access, SQL Editor, history repair, resets and Auth admin operations are privileged actions, not routine local testing. This guide supplies no hosted execution authorization.

## Troubleshooting and coverage limits

- **No tests matched / unrelated shim errors:** inspect config `testMatch`, inherited Vite aliases and component registry/cache. The dedicated Intake config explicitly isolates its cache; do not assume its existence makes it a universal Intake runner.
- **Node cannot find compiled test modules:** focused scripts use different output roots and compilation targets. The PDF route verifier explicitly expects a compiled module tree; inspect its prerequisites instead of invoking it as a standalone package command.
- **Static verifier fails after legitimate refactoring:** distinguish an assertion about source spelling from a behavioral contract. Understand the protected invariant before adjusting tests; no test edits are authorized by this documentation.
- **PDF URL fails but document tests pass:** inspect actual route/status/revision/preflight and running-server registration separately. Never infer a missing route or bypass acknowledgement from a synthetic test result.
- **Stale geometry / identity / schedule:** start with the corresponding chapter's authority chain, not a display-string patch. Recheck saved-input metadata, current recalculation, revision conflicts, enrichment provenance and SQL side effects.

**Verified limitations:** component shims and mocked service tests do not cover live Supabase authorization; static migration assertions do not execute triggers; the synthetic PDF HTTP verifier does not boot Next; no tracked CI pipeline or complete local Supabase bootstrap was found. These are test-boundary facts, not claims that no manual acceptance has ever occurred.

**Coverage unclear, requiring a targeted audit:** exhaustive geometry combinations; unequal DD diagrams; old-record round trips under new formulas; simultaneous Job/Calendar mutations; cross-company visibility/capacity; external writer races; live Auth/provider failure paths. No coverage percentage or universal test runner was established. Relevant `.test.ts` existence does not prove a package script runs it.

For high-risk changes, separately authorize manual save/reopen, direct-role/RPC and realistic print checks. Record the tested commit, data/configuration, expected result and actual result. Never claim current hosted security, migration compatibility or manufacturing acceptance from this documentation series alone.

## Password operation foundation checks

Stage 1 adds [static safeguards](../../scripts/verify-password-operations.mjs), [transactional SQL cases](../../scripts/verify-password-operations-local.sql), and a [two-session reservation check](../../scripts/verify-password-operations-concurrency.mjs). The source migration is [20261016120000](../../supabase/migrations/20261016120000_password_operation_foundation.sql); it must follow the existing local chain, whose previous newest migration is `20261015120000`. It does not modify historical migrations or active authentication behavior.

- `node scripts/verify-password-operations.mjs`: static source/grant-shape checks only.
- `npx.cmd eslint scripts/verify-password-operations.mjs scripts/verify-password-operations-concurrency.mjs`: scoped JS lint.
- `node scripts/run-password-database.mjs test <explicit connection arguments>`: real SQL transitions/grants, all changes rolled back. Use the exact arguments in the [isolated runbook](../../scripts/password-operation-test-runbook.md).
- `node scripts/verify-password-operations-concurrency.mjs <explicit connection arguments>`: two local psql sessions; first reservation holds locks, competing reservation times out, retry after rollback succeeds. This timeout is a test of lock contention, never a production recovery rule.

Runtime prerequisites: separately prepared isolated local `doorgo_password_test`, migration applied locally, Supabase roles, local owner connection, and two active setup-required profile fixtures with no internal setup-state rows. Tests do not create Auth users, call Auth, apply migrations or connect to hosted Supabase. The runners require an absolute psql path, literal loopback host, nondefault port, disposable database, owner and external password-file path; inherited libpq overrides are removed from child environments. Both sessions roll back. Reserved test operation UUIDs must be unused.

Coverage includes generation/request idempotency, pending-reset supersession, stale and duplicate completion, definitive failure, unknown-outcome blocking despite age, explicit reconciliation, cross-user isolation, actual ordinary-role denial and trusted-role invocation. The two-session check proves lock contention/rollback retry, not full Auth concurrency or all transaction isolation levels. The initial PATH-only probe missed installed PostgreSQL 18.4 under `C:\Program Files\PostgreSQL\18\bin`; SQL/runtime and concurrency suites nevertheless remain **not executed**. Static success is not runtime proof. Future integration needs Auth crash/retry/reset tests and deployment-grant verification.


### Prepared isolated bootstrap (not executed)

Based on `156498f`, [bootstrap SQL](../../scripts/bootstrap-password-operations.sql) supplies restricted local roles and explicitly labeled minimal Auth stand-ins, loads the real profile/password-setup/foundation migrations, and inserts synthetic profiles. It requires a fresh dedicated cluster and never overwrites data. This is not full migration replay or Auth-service emulation. [Runner](../../scripts/run-password-database.mjs), [connection guards](../../scripts/password-test-connection.mjs), and [offline checks](../../scripts/verify-password-bootstrap.mjs) avoid global PATH changes and reject default-port/remote targets. Follow the [runbook](../../scripts/password-operation-test-runbook.md) only after separate execution approval. No active authentication behavior or database objects have been changed by preparing these scripts.

## Inactive employee setup checks — Stage 2

Run `node scripts/verify-employee-password-setup.mjs`. The [focused verifier](../../scripts/verify-employee-password-setup.mjs) compiles/runs [orchestration tests](../../lib/auth/employee-password-operation.test.ts), preserves/runs existing [password validation/sequence tests](../../lib/auth/password-setup.test.ts) and [access tests](../../lib/auth/access.test.ts), and executes the real server adapter with mocked SDK/client boundaries. It also checks the absence of production callers, server-only isolation and new snapshot SQL grant/predicate shape. Temporary compilation files are removed only from its own unique workspace directory.

Coverage includes success sequencing, explicit Auth rejection, committed/lost finalization responses, bounded same-operation finalization retry, unknown outcomes, stale generations, incorrect user/operation, overlapping submissions, lost reservation responses, account restrictions and malformed RPC responses. Adapter cases verify `auth.getUser()` precedes trusted access, browser identity/success fields are ignored, and conservative SDK-error classification. These are **mocked boundary tests plus static SQL checks**, not real Auth or database integration tests.

Static checks: `npx.cmd tsc --noEmit`; `npx.cmd eslint lib/auth/employee-password-operation.ts lib/auth/employee-password-server.ts lib/auth/employee-password-operation.test.ts scripts/verify-employee-password-setup.mjs`; `git diff --check`. No runtime SQL checks for the new snapshot migration have been run or authorized in Stage 2. The Stage 1 suites previously passed after the BOM-only correction at `94d875f`; that evidence does not cover this new RPC, Auth HTTP failures or production activation. The existing local bootstrap intentionally remains unchanged and does not load Stage 2's migration.

Follow-up runtime validation (2026-10-23, source `1dd7e45`): the actual snapshot migration was applied **only** to the preserved disposable PostgreSQL 18.4 database. [Snapshot runtime tests](../../scripts/verify-password-snapshot-local.sql), unchanged foundation SQL tests, and two-session reservation tests passed; their mutations rolled back and the cluster was stopped. The [snapshot runner](../../scripts/run-password-snapshot.mjs) checks identity/prerequisites and exposes separate inspect/apply/test modes; follow the [runbook supplement](../../scripts/password-operation-test-runbook.md#snapshot-rpc-follow-up-validation), skipping apply when already installed. Coverage includes actual role denials, trusted execution, user isolation, current/stale generations, pending/reserved/unknown/succeeded selection, no-operation defaults and read-only behavior. Service-role cross-user reads are intentionally trusted; authenticated identity binding remains an adapter responsibility. This supersedes the earlier snapshot-runtime limitation, but does not validate real Auth writes, hosted state, PostgREST, full migration replay, or activate the integration.

## Inactive administrative reset checks — Stage 3

`node scripts/verify-admin-password-reset.mjs` compiles/runs [reset orchestration cases](../../lib/admin/password-reset-operation.test.ts) and unchanged [active user-administration tests](../../lib/admin/users-service.test.ts), then exercises the real server adapter with mocked SDK/client modules. It verifies no active imports, fixed target identity, authorization before privileged-client creation, profile requirement before Auth, project matching and status-only results. Run `node scripts/verify-employee-password-setup.mjs` for employee regressions and its expanded inactive-boundary scan; it permits the two explicit inactive admin modules to reuse existing operation parsers/types, while denying active callers of either integration.

Coverage includes authorized/unauthorized actors, inactive/missing targets, unchanged validation, success retaining setup requirements, definitive failure, unknown outcomes, two competing resets, employee-write/reset ordering, stale generations, lost/duplicate finalization, lost reservations and cross-user/mismatched responses. These race cases are **mocked orchestration interleavings**, not PostgreSQL or real Auth concurrency. Existing SQL/concurrency evidence at `dddb746` covers foundation transitions and lock contention, not this new multi-call profile/Auth orchestration. The minimal database bootstrap lacks user-administration RPCs; combined SQL authorization/profile integration, process-death recovery, provider errors and deactivation/permission races still need separately scoped integration testing before activation.

Focused static commands: `npx.cmd tsc --noEmit`; `npx.cmd eslint lib/admin/password-reset-operation.ts lib/admin/password-reset-server.ts lib/admin/password-reset-operation.test.ts scripts/verify-admin-password-reset.mjs scripts/verify-employee-password-setup.mjs`; `node scripts/verify-password-operations.mjs`; `git diff --check`. No migration or live password changes are needed for these offline checks.

## Atomic-transition verification — Stage 4A

Based on `3ef49aa`, the [new migration](../../supabase/migrations/20261023140000_password_atomic_profile_transitions.sql) was applied only to the preserved isolated PostgreSQL 18.4 database. [Rollback tests](../../scripts/verify-password-atomic-local.sql) passed atomic reset/completion, injected failure after intermediate writes, terminal idempotency/timestamps, unknown/failed outcomes, newer-reset preservation, inactive targets, cross-user mismatch and actual anon/authenticated denial. The existing foundation/snapshot suites passed with only their now-obsolete profile-unchanged expectations changed to require atomic profile completion; other assertions remain.

[Three real concurrency cases](../../scripts/verify-password-atomic-concurrency.mjs) observed `pg_stat_activity` lock waits, then committed both sessions and checked the final generation/profile/internal states: employee completion then reset, reset then employee completion, and two administrative resets. Each case creates a unique synthetic identity in the minimal local schema and deletes only that case's rows in `finally`; original bootstrap fixtures remain untouched. This is real PostgreSQL concurrency, not Auth concurrency. The original two-session reservation regression also passed.

Use [run-password-atomic.mjs](../../scripts/run-password-atomic.mjs) inspect/apply/test with the explicit connection arguments in the [runbook](../../scripts/password-operation-test-runbook.md#stage-4a-atomic-transition-validation). Apply requires separate authorization and rejects an already-corrected helper. Do not bootstrap/recreate the preserved database. The new migration remains installed there; test transactions roll back and the isolated cluster was stopped afterward.

Offline checks: `node scripts/verify-password-atomic.mjs` checks bounded SQL replacements/grants; existing employee/admin verifiers check the inactive adapters with mocked SDK boundaries. Employee mocks now clear both requirements; admin mocks establish both at reset request. These remain distinct from runtime SQL tests. TypeScript, scoped ESLint and documentation links are required. Full Auth/process-death integration, legacy completion removal, permission gates and safe rollout remain unverified activation dependencies.

## Stage 4B authority validation

Prepared from 93fb453; resumed 2026-10-26. [Authority SQL tests](../../scripts/verify-password-authority-local.sql) cover authenticated/anonymous legacy-call rejection, session-only and direct-profile denial, own/cross-user denial, trusted current-generation completion, and stale/unknown/failed outcomes. Existing foundation/snapshot/atomic and both real concurrency suites pass after removal. This is PostgreSQL evidence, not hosted/Auth integration proof.

[run-password-authority.mjs](../../scripts/run-password-authority.mjs) supports inspect/test/guard-test with the existing isolated connection arguments. Apply was completed in the earlier local run and must not be repeated. Guard tests verify fresh/separate-session rejection and same-direct-session passage to the already-absent DROP without recreating the function. See the [runbook](../../scripts/password-operation-test-runbook.md#stage-4b-cutover-only-legacy-removal).

Run node scripts/verify-password-authority.mjs for bounded removal/guard-order checks, the unchanged active caller and inactive import checks. Static checks cannot establish hosted non-application. Also run npx.cmd tsc --noEmit, scoped ESLint on the two new .mjs files, existing password static verifiers, documentation-link validation and git diff --check. No active action, previous migration or existing assertion changed in Stage 4B.

### Stage 4C-1 requirement-only tests

Based on `2c20e83`, [SQL cases](../../scripts/verify-password-require-change-local.sql) test actual service_role execution, own/cross-user ordinary-role denial, missing/inactive targets, injected rollback, generation increments, old receipts, preserved reserved/unknown writes and pending-reset rejection. [Concurrency cases](../../scripts/verify-password-require-change-concurrency.mjs) observe PostgreSQL lock waits and committed outcomes for employee-then-require, require-then-employee and two requirement requests. Only their unique synthetic users are removed; original fixtures remain unchanged. All passed locally, along with existing foundation/snapshot/atomic/authority SQL and reservation/atomic concurrency regressions. This is not real Supabase Auth or full migration replay.

[Offline verifier](../../scripts/verify-password-require-change.mjs): `node scripts/verify-password-require-change.mjs` runs static SQL/grant/inactive-boundary checks and 14 real-adapter cases with mocked clients, including denied/setup-required actors, target validation, lost responses and repeat requests. It uses the actual user-administration contract; it does not claim runtime human-admin authorization in SQL. The minimal isolated fixture has no full user-administration schema.

Use [the guarded runner](../../scripts/run-password-require-change.mjs) and [runbook](../../scripts/password-operation-test-runbook.md#stage-4c-1-requirement-only-validation). TypeScript, scoped lint, documentation-link validation and `git diff --check` accompany the focused checks. Existing employee/admin verifiers remain unchanged.

### Stage 4C-2A reactivation verification

Based on `cebea05`, [SQL tests](../../scripts/verify-password-reactivation-local.sql) exercise actual PostgreSQL roles, inactive eligibility, generations, request/finalization idempotency, cross-user rejection, cross-kind reservation exclusion, trusted success/reconciliation, failed/unknown outcomes, ordinary-kind non-activation, stale settlement, and injected activation/deactivation rollback. [Concurrency tests](../../scripts/verify-password-reactivation-concurrency.mjs) observe lock contention and commit both orderings of deactivation/reactivation, competing reactivation requests, employee completion/deactivation and reset completion/deactivation. Only each concurrency case's unique synthetic fixture is removed; original fixtures remain intact.

`node scripts/verify-password-reactivation.mjs` runs [8 orchestration tests](../../lib/admin/reactivation-operation.test.ts), 9 real-adapter cases with mocked SDK boundaries and static SQL/inactive-import checks. Existing authority/employee import scans permit only the explicit new inactive modules; active callers remain forbidden. Existing employee/admin and requirement-only tests remain regressions. SQL fixtures do not emulate Supabase Auth, JWT sessions or full user-administration SQL, so human authorization is mocked separately from database role enforcement.

Use the [local runner](../../scripts/run-password-reactivation.mjs) and [runbook](../../scripts/password-operation-test-runbook.md#stage-4c-2a-reactivation-validation). TypeScript, scoped lint, static SQL checks and documentation links accompany local runtime tests. Hosted state, real session revocation and Auth/process-death integration remain unverified.

## Door-label verification

From `codex/door-labels` based on `a4d9731548078064bd9cffb2ec00cffff5cc3af0`, run `node scripts/verify-door-label-save-reopen.mjs` to exercise the real Next.js job editor, save action and hosted adapter against a loopback-only synthetic Supabase endpoint. It checks saved Door ID and Product Code on Draft and Confirmed jobs, matching editor and label values, clearing the saved ID, and zero writes when printing and reprinting. Per-copy overrides reset on reopen and the preview uses the saved ID again. This test exercises the app’s HTTP workflow. It does not execute PostgreSQL RPC definitions or test a printer.

The save verifier now checks unchanged revisions and headers for label-only saves, new unsaved-line insertion, and preservation of remotely changed metadata during a specification save. Use a separate local test copy if a development server already holds the checkout's `.next` lock.

Run `node scripts/verify-door-label-save-contract.mjs` for save planning, initial-line handling, clearing, changed-field payloads and hosted adapter checks. Run `node scripts/verify-door-label-database.mjs` for real PostgreSQL execution of the pending migration, authorization, atomic multi-field rejection, conflicting and independent concurrent saves, and overlap with full-job saves. The database verifier uses a disposable network-isolated Docker container with synthetic data and an existing Supabase PostgreSQL image. Its fixture loads the native schema and aggregate update body from repository migrations, supplies minimal Auth fixtures, and stubs unrelated glass-source validation. A rejecting parent-update trigger verifies that label-only saves cannot activate parent scheduling triggers. It removes its container on completion.

Run the [editor component cases](../../tests/desktop-shell/door-label-editor.spec.tsx) with `npx.cmd playwright test -c playwright-desktop-shell.config.ts door-label-editor.spec.tsx` and [label output cases](../../tests/j3c-browser/door-labels.spec.tsx) with `npx.cmd playwright test -c playwright-ct.config.ts door-labels.spec.tsx`. Run `npm run verify:hosted-native-job-adapter` for adapter coverage. Verify paper feed, alignment and scanning on a Zebra ZD421 using a synthetic order.

The [standalone sample preview](../../door-label-preview/main.tsx) mounts the same job label dialog and supplies three fictional jobs in memory. It has no data repository, permissions, tables, or RPCs. The [static build](../../door-label-preview/build.mjs) admits only the preview, the shared dialog and label dependencies, React, and the app stylesheet. It packages static files for a separate Vercel project with no Git connection or configured environment variables. The DoorGo Next.js application and Supabase session proxy are outside that deployment.

Run `node door-label-preview/build.mjs <fresh-staging-directory>` from the repo. Create a directory for PDFs and run `node door-label-preview/verify.mjs <staging-directory>/.vercel/output/static <pdf-directory>` locally or use the hosted preview URL as the first argument. The verifier checks the sample cases, the print action, native 4 × 6 and Letter PDF page sizes, and that the page requests only its static assets. Deploy only the prebuilt output from the separate staging directory to the isolated Vercel project, using the preview target.

### Readable 4 × 6 label layout

The identification-label review based on `26e6d84` uses saved free-text description, size/swing, configuration/jamb, site and individual Door ID. Door mode, material, sill and manufacturing field headings are omitted. Slab Only/MTM and explicit slab drilling identification remain; frame information stays hidden for slab-only lines. Optional empty values are omitted; no record or input changes are required. Existing barcode encoding and per-copy identifier precedence are unchanged. The standalone preview measures available space, selects larger typography where it fits, and splits excessive text at a readable minimum onto numbered continuation labels for the same line/copy, repeating the SO and barcode. The dialog displays the actual print-page count and disables printing if layout cannot complete safely. Borders use black strokes and print without background graphics. Work-order and PDF generation are separate and unchanged.

The label output cases above cover short/typical/long customer, identifier, description and notes, optional specifications, saved copy IDs, continuation text preservation, barcode dimensions, and exact portrait PDF page counts. Browser/PDF assertions require a working Chromium runtime; Node-only barcode and standalone-script cases do not verify physical layout. Check feed and scanning on the Zebra ZD421 before treating printer output as accepted.

### Persistent-ID candidate verification

For `codex/persistent-individual-door-ids` based on `0dd04b1`, 2026-11-11: individual IDs now persist; the earlier statement that per-copy overrides reset on reopen is superseded. Existing label contract/adapter, synthetic editor, isolated PostgreSQL and browser commands above cover persistence, fallback, quantity retention, save-before-preview, failed-save blocking/retry and ordinary-save protection. See the [release-readiness note](../persistent-individual-door-ids-release.md) for evidence and remaining release gates. PostgreSQL fixtures are synthetic and do not prove the effective hosted chain. J3A/J3B static checks have an unchanged-baseline expectation mismatch around `normalizeGlassDomainFields(line)`; do not describe the full suite as green or repair unrelated work-order code in this release.
## Calendar stability — local follow-up to cd489ce, 2026-11-11

Approved direction replaces click-to-expand days with compact rows and a persistent Actions button opening the existing permission-gated details/actions panel. Complete/Reopen, Edit, Open Job and type-specific controls reuse existing operations. No scheduling, capacity formula or database change.

Shared updates use an authenticated, uncached GET window (visible weeks, bounded to sixteen weeks for unusually tall displays) every ten seconds while idle, plus focus, visibility and reconnect checks. This is polling, not a database Realtime subscription. Existing Calendar View/Use gates and read projections are reused. Refresh is paused during forms, details, search, layers, navigation, range loading and dragging. Aborted/late reads cannot replace local mutations. Failures retain existing data, display retry status and retry with a capped delay; a fifteen-second fetch timeout prevents a stuck read. Cached weeks outside the refreshed neighbourhood are updated when visited.

The initial target is anchored without smooth scrolling, native browser scroll anchoring is disabled in favour of explicit prepend/visible-week preservation, and changing server board props no longer remounts the session. Weekend exception visibility comes from replacement server weeks.

Verification: `npx playwright test -c playwright-calendar-stability.config.ts` uses fictional boards and intercepted GET responses, including two independent component sessions. `lib/calendar/refresh-window.test.ts` covers remote moves and Needs Attention. Actual hosted simultaneous-user and connection acceptance remains separate; no customer records are used.

### Calendar mobile follow-up — after c579e27

The stability browser suite now includes empty/populated Needs Attention toolbar checks at 320px, 390px and 1600px, no document-level horizontal overflow, bounded actions/dropdown, Expand/Collapse, Add/Close, preserved scroll and unchanged desktop width. Run `npx playwright test -c playwright-calendar-stability.config.ts --workers=1` (12 tests), and the existing `playwright-calendar-permissions.config.ts` suite (36 tests). All 48 passed for the focused responsive correction. Browser fixtures are not authenticated hosted acceptance; the user confirmed no candidate test URL exists. See [release notes](../calendar-stability-release.md) for the remaining gate.

### Jobs organization verification

`node scripts/verify-jobs-organization.mjs` exercises the existing profile-name default, assignment deduplication, cross-salesperson search, active/completed grouping, numeric SO sorting, pagination and automatic completion grouping. The Jobs scenarios in `tests/desktop-shell/jobs-organization.spec.tsx` cover the dropdown and both groups on desktop and narrow viewports. Existing intake and hosted adapter verifiers remain applicable. The prepared migration passed disposable PostgreSQL checks against the captured hosted list function, including permission/business gates, archive exclusions, preserved rows/grants/owner, and production-only completion. Hosted migration application still requires separate approval.

`node scripts/verify-job-completion-database.mjs /absolute/path/to/@electric-sql/pglite` runs the prepared completion migration in a disposable in-memory PostgreSQL instance. It tests no/multiple production items, reopening, Draft exclusion, independence from Delivery/Pickup/backorders, legacy booking links, and Jobs permission/business denials. PGlite is a separately supplied verification runtime, not an application dependency.

## Slab SKU and production-print refinement verification

- `node scripts/verify-door-label-save-contract.mjs`: full-string normalization/adapters, field deltas, snapshot separation, merge identity and metadata preservation.
- `node scripts/verify-door-slab-print.mjs`: Interior/Exterior single, double, B.P. and glass Work Order document/PDF extraction; finished height and width rip retained, height-reduction amount omitted, source unchanged.
- `node scripts/verify-door-slab-sku-database.mjs <installed-PGlite-package-directory> [private-hosted-definition-capture.json]`: network-free disposable SQL checks using the real native schema/prior migrations; optionally replaces the fixture function bodies with read-only captured hosted definitions before applying the pending migration. Auth/business eligibility is synthetic. It tests migration row/ACL preservation, View/None/inactive/business/anonymous denial, independent lines, atomic conflict rejection, retries, long value storage/clearing, stale full-save protection and function rollback. It is not native hosted Auth/PostgREST or a concurrent multi-connection rehearsal.
- Existing `playwright-ct.config.ts` label cases cover single/dual symbols, full saved text, 11 pt Notes, copy IDs, continuation, barcode patterns/quiet zones, physical symbol widths and actual 4 × 6 PDFs; `playwright-desktop-shell.config.ts door-label-editor.spec.tsx` covers direct per-line SKU input and View denial. `node scripts/verify-door-label-save-reopen.mjs` exercises refresh/reopen/clear via the existing loopback HTTP fixture; no hosted writes.

The full legacy Work Order document/PDF suites also fail on unchanged `9b21cb9` (old glass-status fixture expectation and access fixture denial respectively). The focused print verifier passes separately; do not describe those legacy suites as passing. Browser and physical printer verification are separate release gates.


### Compact dual-barcode labels

Dual-barcode labels use 0.30-inch bars (previously 0.66 inch), with no FRAME/SLAB headings; complete SKU text, horizontal two-dot modules and quiet zones remain unchanged. Single-barcode symbol height remains 0.66 inch. Description text independently tries 24–16 pt before wrapping. Dual layouts may enlarge prominent text but never reduce customer/ID/specification typography below the base sizes to force a fit. Notes remain 11 pt and excessive content continues without truncation. The existing label browser command includes a Rideout-derived synthetic regression for SO 1932050, visible continuation specifications and `Fir text Vista GR. 4 lite`, plus longer dual-description continuation cases. The supplied screenshot does not show all first-page values; synthetic missing values are explicitly labeled in the test. Chromium/PDF execution and physical scanner acceptance must be reported separately from TypeScript/build checks.


### Drilling preparation regression checks

Run `node scripts/verify-door-preparation.mjs`, `npm run verify:native-job-intake-j2a` and `npm run verify:hosted-native-job-adapter`. These cover nominal automatic transitions, missing-provenance/manual historical values, explicit overrides, duplication/merge behavior, interior/pocket compatibility, work-order wording and selected-prep hours. Adapter save/reopen tests use synthetic RPC storage and are not native Supabase end-to-end proof. Run `npx.cmd playwright test -c playwright-desktop-shell.config.ts preparation-control.spec.tsx` in Windows Chromium for real editor selection, height changes, Update Door/reopen and invalid manual configuration handling. The SO 1962955 regression uses synthetic line properties only and never writes its production record.


### Mobile walkthrough intake

`node scripts/verify-mobile-intake.mjs` covers receipt validation, revision/acknowledgement gates, save/reopen serialization, quantity matching, stable ordering, duplication and retained individual IDs. `npm run verify:hosted-native-job-adapter` adds synthetic-RPC receipt round trips alongside existing preparation, label and permission-failure protections. `npm run verify:native-job-intake-j2a`, `node scripts/verify-door-preparation.mjs`, `node scripts/verify-door-label-save-contract.mjs`, `node scripts/verify-door-slab-print.mjs` and `npm run verify:calendar-production-order` cover affected compatibility boundaries; the Calendar command is static, not PostgreSQL execution proof.

Run `npx.cmd playwright test -c playwright-desktop-shell.config.ts mobile-job-intake.spec.tsx preparation-control.spec.tsx door-label-editor.spec.tsx` on Windows Chromium. New mobile cases use synthetic saved jobs and opt-in transport fixtures at 360px/412px, plus desktop: first confirmed-job creation, delayed acknowledgement/double taps, failed retry with stable identity, interrupted acknowledgement/stale rejection, reopen highlighting, independent copy IDs, ordering, duplication, computed hours and View denial. Tests write `mobile-add-door.png`, `mobile-door-list.png` and `desktop-intake.png` under Playwright's test output directory. Fixture browser tests do not establish native Supabase Auth/PostgREST or physical phone acceptance. Keep production writes out of test scenarios; perform a real Android walkthrough manually after verified release.

Slab Only/MTM: `node scripts/verify-slab-only.mjs` verifies optional instructions, frame restoration, duplication, fresh defaults, mixed-job estimates and print contracts. `npm run verify:hosted-native-job-adapter` includes mixed-job full save/fresh reopen through synthetic RPC. Chromium: `npx playwright test -c playwright-desktop-shell.config.ts slab-only.spec.tsx preparation-control.spec.tsx mobile-job-intake.spec.tsx --workers=1`; label/PDF checks: `npx playwright test -c playwright-ct.config.ts door-labels.spec.tsx --workers=1`. These fixtures do not write production. Physical scanner/print acceptance remains separate.

Interior Fit to RO: `node scripts/verify-interior-ro-sizing.mjs` checks supported heights, selected/effective bottom gaps, fixed jambs, stock caps, safeguards, work orders, exclusions and non-glass regressions. `npm run verify:hosted-native-job-adapter` covers mixed-job gap persistence/reopen/reset with existing label metadata (synthetic RPC). `node scripts/verify-door-slab-print.mjs` includes actual PDF bottom-gap and finished-height assertions. Chromium: `npx playwright test -c playwright-desktop-shell.config.ts interior-ro-sizing.spec.tsx slab-sizing.spec.tsx preparation-control.spec.tsx mobile-job-intake.spec.tsx slab-only.spec.tsx --workers=1`. No production data is used. The older standalone `custom-ro-contract.test.ts` retains a known baseline failure expecting superseded printed "Cut inactive slab"/height-reduction wording; it was reproduced on c01f7a2, and is not a new sizing regression.

Print shortcuts/action cards: `node scripts/verify-saved-job-print.mjs` covers Jobs View/Use, denied Calendar-only/inactive callers with zero repository reads, fresh saved revisions, missing/invalid jobs and viewport bounds. Browser fixtures: `npx playwright test -c playwright-calendar-permissions.config.ts --grep "Calendar print shortcuts and action card" --workers=1` and `npx playwright test -c playwright-desktop-shell.config.ts saved-job-print.spec.tsx jobs-organization.spec.tsx --workers=1`. Tests use disposable documents, synthetic server actions and intercepted PDF responses. They cover selection/options, load/PDF failure retry, completion failure/success, centering, mouse and Chromium touch input. Existing Calendar regression suites and standalone work-order/label tests remain applicable. Authenticated production acceptance and physical mobile printing are separate manual checks.

T-bar verification: `node scripts/verify-unit-tbar.mjs` covers stock transom dimensions, configuration defaults, legacy selections, geometry regression and hosted-adapter metadata round trips using synthetic RPC fixtures. Browser: `npx playwright test -c playwright-desktop-shell.config.ts unit-tbar.spec.tsx slab-sizing.spec.tsx inline-glass.spec.tsx glass-door-setup.spec.tsx glass-calculator-print.spec.tsx --workers=1 --headed`. Requires installed Chromium; no production records are used.

Calendar viewport: `lib/calendar/viewport.test.ts` checks date validation and shrinking-week clamping. `playwright-calendar-viewport.config.ts` runs fictional viewport/real-Calendar mount fixtures across desktop/mobile, year boundaries, delayed initialization/prepend, account-keyed restoration, history back/forward and content reflow. Existing Calendar permission/stability suites remain applicable. Two mounted fixtures are not authenticated multi-user acceptance. Hosted two-session verification and manual production acceptance must be recorded separately; do not modify production records merely to satisfy a test.

## Search continuity regression

Run `node scripts/verify-search-continuity.mjs`, `npx playwright test -c playwright-search.config.ts --workers=1`, plus the existing Calendar viewport, permissions and stability suites. The new browser fixture controls delayed server-action replies without accessing hosted data. Coverage includes stable/selectable result DOM, debounce/empty states, out-of-order replies, clearing, refinement/deletion, failure feedback, Quick Add and Note links, Jobs local filtering, mobile/desktop and intentional historical/future date navigation. Keep the previously accepted viewport implementation unchanged. See [release evidence](../search-continuity-release.md) for environment limits and any baseline verifier failures.

### Identification-label review and approved release

Run `node scripts/verify-identification-label-contract.mjs`, the label browser suites (`door-labels.spec.tsx` and `identification-labels.spec.tsx` using `playwright-ct.config.ts`), TypeScript, lint and production build. Run `node scripts/generate-identification-label-review.mjs <output-directory>` to render the actual updated generator for all 18 synthetic sample cases, verify DOM/PDF page boundaries and generate the combined 4 × 6 review PDF plus page index. Normal cases require one page per copy; the extensive-notes case must preserve all text on explicit continuation labels. This generator does not access repositories, Supabase or customer orders.

The Work Chromium renderer cannot start because Unix singleton sockets are denied; the official browser download is unavailable in this environment. Browser verification and the actual PDF must be generated on the Windows verification machine. Do not substitute a separately drawn mockup or claim visual/PDF acceptance before examining the generated output. Windows verification subsequently passed 36 label/PDF cases, five editor cases and synthetic save/reopen. The 18 generated sample cases passed; crowded-label spacing resolved the demanding example without changing fonts/barcodes. The user visually approved the samples and authorized release on November 25, 2026. Physical printer feed/scanning remain manual checks.

Independent bottom gap: the same interior RO verifier also checks Standard/Custom Slab D/DD, all stock heights, multiple gaps, the 22 7/8 + 22 7/8 × 78 double-door example, unchanged header/width, mode switching, duplication and nonstandard work-order instructions. Hosted-adapter round trips cover all three sizing methods. `interior-ro-sizing.spec.tsx` adds phone/desktop switching, editing, duplication and standalone calculation-printout coverage.

## Visual/startup verification prepared 28 November 2026

The visual branch adds `playwright-visual-refinement.config.ts` and `playwright-startup-branding.config.ts`, plus `scripts/verify-visual-refinement.mjs` (functional-colour/source, assets, identity and contrast) and `scripts/verify-startup-browser.mjs` (actual optimized local server, streamed fallback and resolved login). Component screenshots use existing real components and fictional records; the carry form's server actions are isolated. Built-route checks supply an unreachable localhost Supabase URL and never use hosted credentials. `DOORGO_CHROMIUM_PATH` optionally selects an existing external test Chromium without changing app dependencies. Test asset serving now exposes public/ and preserves it in the Calendar harness configuration.

See [visual release evidence](../visual-refinement/RELEASE.md), which separates current checks, baseline failures, authenticated-runtime gaps and physical-device acceptance. Screenshots are review evidence, not approval to publish. No architecture/database/geometry or authentication contract changes are introduced.

## MC-01 phone Calendar verification

Prepared from fb9813a; no deployment. Run `npx playwright test -c playwright-phone-calendar.config.ts --workers=1` for fixture-only phone/tablet/desktop screenshots, navigation, gesture direction, editing/capacity, failure/cancel, permissions, completion, search and return/refresh anchors. `node scripts/verify-phone-calendar-capacity.mjs` mocks server reads and tests authorization, snapshot-derived exclusion and the actual shared capacity projection. `playwright-mc01-regression.config.ts` selects the existing Calendar permission/stability/viewport suites; phone expectations now cover the dedicated day presentation instead of legacy phone dragging. Existing full-calendar tests remain for tablets/desktop. No fixture sends writes to Supabase. Physical Safari/Android and authenticated live saves remain acceptance checks; no production write is implied by fixture success.

## Optional selling-price local verification

The archived production-client probe reproduces old JSON loss without network access. The approved local extension and feature now have a disposable PostgreSQL transaction/rollback suite, adapter and domain tests, four desktop/tablet/phone browser cases, production build and an actual-generator 9-page label review. The label verifier requires exact unpriced pixels and unchanged barcode SVGs against `d5b32a9`; independent 203-dpi raster decoding and physical acceptance are distinguished. The local commands do not perform hosted SQL or deployment. Hosted and physical acceptance were subsequently confirmed before explicit production release authorization; see [production release record](../releases/optional-selling-price-production.md). See the [runbook and commands](../releases/optional-selling-price-compatibility.md) for externally installed local PGlite fixture requirements and release boundaries.


## DG-04 / DG-05 Shop Time candidate

DG-04/05 targeted verification: node scripts/verify-door-entry-consolidation.mjs; DOORGO_LOCAL_PGLITE_MODULE=<installed PGlite module> node scripts/verify-dg04-dg05-database.mjs; npx tsc --noEmit; npm run build -- --webpack. Actual breakdown component test: playwright-desktop-shell.config.ts shop-time-allowances.spec.tsx (local browser unavailable). See ../releases/dg04-dg05-shop-time.md for compatibility and acceptance limits.


## Consolidated production architecture (held candidate)

Source reviewed from recovered `4a367f3`, metadata recovery `bf49c3f` (remote identical tree `0011a4e`) and the final integration changes in this document's commit. Calculated hours plus a persistent signed adjustment form the effective total. Job/Calendar/Planning share confirmed atomic allocation adjustments; completed history and fulfillment commitments stay protected. Published Shop Time revisions bind reviewed calculations; allocation retries bind user commands while allowing server-derived adoption metadata to change. Established plans are balanced at transaction end.

Native Jobs own calculation/adjustment/rate metadata, plans own revision/started state, bookings own identifiable workload and completion, and immutable events retain change history. Legacy unmanaged past work is classified assumed-complete at migration time without changing dates/hours/completed_at; reopening clears that classification. New overdue work remains outstanding. Actual Carry/checkpoint totals are retired from workload and entry paths; historical rows and paired compatibility permission grants remain. No hosted state is certified.

See [runtime, ownership and transition](../production-allocations/CONSOLIDATED-TRANSITION.md) for source/RPC dependencies and [candidate verification/hosted acceptance](../releases/consolidated-production-candidate.md) for exact commands, reused evidence, browser-launch limitations, rollback and the deployment hold. The consolidated migration follows the completed-resurrection guard and managed-allocation package; none was applied hosted in this task.

### Hosted acceptance isolation gate — 2026-12-11

Candidate `c958454` remains locally verified only. The authorized hosted acceptance attempt stopped before migration/deployment: the two accessible Supabase projects have no isolated development child, and branch provisioning returned a Pro-plan requirement. It partially registered default-main metadata for the existing Personal Apps parent, which was left untouched; this is not an acceptance database. Existing Test and production deployment/source checkpoints remain unchanged. Browser prerequisite and real PostgreSQL/Auth/rollback acceptance are unresolved. Resume only with a conclusively separate target; see the [blocker evidence and next step](../releases/dg01-dg03-hosted-acceptance-blocker.md).


### v1.1.0 isolated acceptance branch preparation

`feature/dg110-hosted-acceptance` now pins all browser/SSR/proxy/trusted clients to Personal Apps and `dg_acceptance`, requires the acceptance build marker, rejects Production configuration and isolates Auth cookies. Shared Auth mutations, account administration and outbound email are unavailable on this branch. Normal login/logout remains. Runtime candidate accounting remains c958454. `scripts/acceptance/prepare-isolated-storage.mjs` recovers the exact synthetic baseline and emits schema-remapped predecessor/prerequisite/fixture SQL; no public fallback, customer copy or new Auth identity. Schema usage stays denied until security preflight passes. This preparation passed TypeScript, focused routing tests, scoped lint and production build; it does not establish hosted isolation or compatible fallback. Dashboard access restored; current exposed schemas are public and graphql_public, extra search path public/extensions, auto-exposure enabled. Preserve those existing settings.


### Hosted isolated predecessor installed — access gate

The acceptance predecessor/prerequisites and established synthetic fixtures are installed exclusively in dg_acceptance. Public DoorGo row/content fingerprints and public metadata remain unchanged. Acceptance tables have RLS and no inspected public dependencies. All schema API access stays denied: automatic approval review rejected authenticated/service_role USAGE because the original brief did not explicitly name recipients. Explicit grant approval is pending; do not bypass it. No candidate accounting migration, fallback rehearsal or Preview deployment. See [current evidence and exact gates](../releases/2026-12-11-v110-hosted-isolation.md#r05-resumed--isolated-predecessor-provisioned-schema-grant-awaiting-approval).


### Latest isolated hosted acceptance checkpoint

The approved schema-only authenticated/service_role USAGE grant is installed; existing table/RPC/RLS permissions and public fingerprints are preserved. Candidate migrations and self-contained hosted suites passed in dg_acceptance; real independent-session lock timeout/rollback/exactly-once retry verified. Candidate alpha.1 and independent compatible fallback are protected READY Previews. Authenticated browser and fallback data rehearsal remain blocked: automatic review rejected adding the existing real Test administrator to the acceptance-only profile allowlist. Four synthetic profiles remain; explicit real-owner acceptance authorization required. See [latest hosted evidence](../releases/2026-12-11-v110-hosted-isolation.md#r05-current-continuation--grant-verified-isolated-candidate-hosted-real-owner-authorization-blocked). No Production/customer changes.


### Authenticated acceptance metadata correction

Browser sign-in exposed a candidate defect: Calendar allocation metadata, hour review and allocation-adoption reads used direct native-job table SELECTs, but those tables intentionally have no service-role SELECT grant. Preserve the table ACLs. The prepared dg_read_production_job_metadata RPC is service_role-only, fixed-schema SECURITY DEFINER with empty search_path, at most 100 explicit UUIDs, active jobs only, and manufacturing lines only for an explicit single-job adoption request. A shared validated adapter replaces those direct reads in three consumers. No new public/anonymous/authenticated execution or table grant. Hosted execution is restricted to dg_acceptance in this task. Targeted adapter/role/catalog tests and authenticated Preview verification must establish the correction; prior SQL domain evidence remains reusable.


Acceptance generator includes sales eligibility before roster aliases; both column and authenticated roster RPC ACL are required. Authenticated alpha.2 candidate/fallback rehearsal saved an allocation adjustment and reversal across the same retained schema; browser created DG-000009 for valid output checks. Physical device/printing acceptance remains owner work. Detailed evidence: [hosted run](../releases/2026-12-11-v110-hosted-isolation.md).


## Final accepted v1.1.0 correction package
Owner phone-tested core allocation/hour behavior. Final controls use compact DoorGo styling, visual-viewport-aware dialogs, scrollable date selectors, hidden unrelated actions during confirmation and invalid-submit guards. Single outstanding allocation is implicit. Manual Shop Hours retains empty draft until commit validation. Work-order Calendar navigation uses a full route load; Job navigation retained. Reopening needs no typed reason: backend writes automatic audit description while preserving actor/time/transitions. Targeted component tests exercise390/768/1365px and reduced viewport; existing SQL/concurrency/isolation evidence reused. Physical printer acceptance remains outstanding.


### v1.1.1 completed-capacity regression

Run `node scripts/verify-completed-capacity.mjs`. This local-only runner compiles and executes completed/partial/reopen/move/historical/unknown/closure/fulfillment capacity scenarios, reuses allocation and consolidated-hours tests, and exercises destination preview with mocked read adapters. December 7–11 read-only production aggregates are represented without customer identities. No hosted write or credentials. Full v1.1.0 acceptance is reused for unchanged mutation architecture. See [release evidence](../releases/2026-12-12-v111-capacity-accounting.md).

### v1.1.2 reversibility verification

Use the existing disposable local PostgreSQL runner with `DOORGO_VERIFY_CONSOLIDATED=1 DOORGO_VERIFY_REVERSIBILITY=1` and `DOORGO_LOCAL_PGLITE_MODULE` set to an installed absolute PGlite module. The new SQL runs after consolidated scenarios and rolls back its fixtures. `node scripts/verify-reversibility-capacity.mjs` executes the actual proposal service with isolated read adapters. `node scripts/verify-completed-capacity.mjs` retains v1.1.1 accounting evidence. Component checks use `playwright-production-allocations.config.ts`; compilation is not browser execution. Hosted acceptance uses existing dg_acceptance only; never public or stable Test. See the [v1.1.2 run record](../releases/2026-12-12-v112-allocation-reversibility.md).

Production release authorization for accepted064e6f1 permits only the approved RPC migration and application/version changes. Reuse the accepted isolated SQL/browser evidence, rerun final release TypeScript/build/whitespace, compare pre/post hosted record/function fingerprints, and smoke-test customer records read-only. Physical phone usability is a separate post-release item.

v1.1.2 final release checks passed: TypeScript, scoped version/test lint, webpack production build, completed-capacity/accounting and actual proposal-service regressions, whitespace, exact remote-tree preservation, accepted-equivalent production RPCs, unchanged47-table/other-function fingerprints and authenticated read-only Account/Calendar/Job/Board/Planning smoke. Prior accepted synthetic mutation/revision/retry/concurrency evidence reused; no production mutation test. Local component browser/physical phone execution is not newly claimed. Production deployment dpl_47ppbmnR12xPTXE1HXy1bnyibKia is READY/current at runtime0c6c443. Full [release evidence](../releases/2026-12-12-v112-allocation-reversibility.md#production-released-and-verified).


## Overnight interface candidate — package1

Dedicated feature/interface-standardization from9188574. Shared icon/control vocabulary, Calendar search-first stacked creation, Schedule/Production Progress/Documents groups and navigation presentation. Domain RPCs/calculations/permissions unchanged. See [shared standard](../design/INTERFACE-STANDARD.md), [icon vocabulary](../design/ICON-VOCABULARY.md) and [development register](../releases/interface-standardization.md). TypeScript, scoped lint, shared-control SSR/semantic verifier and whitespace passed. Local browser installation is blocked by a403 at the official download; no browser assertions or physical-device checks claimed for this package yet. Production/Test/customer holds remain.

Interface review fixtures: `review/README.md` documents a static Vite build of actual UI components against synthetic transports, served at `/interface-review/index.html` on the protected isolated Preview. Width selector uses real320/390/768/1365px frames. It has no database or email authority and is not an authenticated-save test. Keep development review files out of a future Production release unless explicitly reviewed. Full Next build passed; local Chromium download403 is a recorded verification limit, not a test pass.

The interface review gallery at `/interface-review/index.html` runs actual components through local synthetic adapters. Its width selectors render real iframe media-query widths; they do not emulate physical devices. CUA inspection is available when local Playwright Chromium is unavailable. Preserve screenshot evidence and distinguish fixture interaction from hosted persistence checks.

### R06 visual acceptance

`review/` now also offers fictional Staff & Capacity and 24-label batch fixtures. The capacity adapter returns an explicit no-hosted-save response. `scripts/verify-r06-interface.mjs` targets the static review bundle, requires a working Playwright browser (`DOORGO_CHROMIUM_PATH` override), and writes viewport/drag/draft/label evidence. It is not hosted persistence, printer or physical-device proof. Label preview fit is screen-only; canonical label generation remains covered by its existing output contracts.


### ui.3 correction verification

ui.3 adds synthetic admin-editing and job-validation fixtures. Admin adapters simulate success/failure without backend writes. The job fixture contains invalid width/height and counts review requests to verify validation sequencing. Compile and run lib/jobs/door-line-validation-presentation.test.ts for diagnostic/server-path/edit-preservation checks. Hosted interaction checks supplement unavailable local Chromium; they do not establish authenticated persistence or physical-device acceptance.


### v1.1.3 Production release boundary

The accepted ui.3 development tree supplies normal Production integrations; acceptance-only schema, cookie, Auth/email-denial and PWA overrides stay on the isolated branch. Production omits public/interface-review synthetic runtime. Prior ui.3 interaction tests remain reusable; release checks do not mutate customer records. See ../releases/v1.1.3-production.md.


### Stable Test current baseline

Stable Test is updated from v1.1.3 main while retaining its Test project, host/request guards, external-send denial and /doorgo-test PWA identity. Four new public RPC allowlist entries support the already-released allocation and height-rate paths. Schema, data-preservation and verification evidence: ../releases/stable-test-v113.md and stable-test-v113-verification.json. The historical supabase/development baseline is recovery evidence, not a reset instruction.
