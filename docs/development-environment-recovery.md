# DoorGo Test reconstruction and recovery

## Authority and preserved work

Approved 2026-11-30. Production and main are excluded. Recover the development branch directly from GitHub, not a previous temporary workspace. The original application checkpoint is `720423ea335c6ad04d09056b2230ba4aad47caf1`; its main prerequisite is `abd9ed1e0e1eb7695a91af53c676b01e89046719`. Mobile door entry, MC-01, consolidation and atomic quantity/identifier saves are preserved. The original five unpublished commits are available in `docs/checkpoints/preserved-720423e.bundle`; use `git bundle verify` and fetch its feature ref into an inspection branch. GitHub API publication preserves the exact tested source tree with new commit metadata, not the original commit hash.

First remote reconstruction checkpoint: `445ffc26b21513bb816c50dd3cb1c4da83abe1d3`. It includes the full 720423e source, history bundle, branch deployment hold and early connection gate. Later checkpoints extend this same branch without force-pushing or changing main. The final ZIP recovery README identifies its source checkpoint and tree.

## Completed manual findings (do not repeat)

Owner completed both Dashboard reviews. Personal signups enabled; Commercial signups disabled; neither has custom SMTP or Auth Hooks. Do not change shared Auth settings. Retain existing Vercel Deployment Protection. Vercel connector authorization still does not resolve the known DoorGo project; access is a separate blocker, not grounds to repeat implementation or lose GitHub checkpoints.

## Environment architecture

| Concern | Live | Test |
| --- | --- | --- |
| Supabase | Commercial Apps, lwhrhnfnuutpisfpkadb | Personal app files, pxklvpkngpyglrgiwmwy |
| Git | main, unchanged | development/doorgo-test-environment |
| Deployment identity | Vercel production + main + exact project ID | Vercel preview + exact development branch + same project ID |
| PWA | DoorGo, ID / | DoorGo Test, ID /doorgo-test, amber theme |
| External email | Existing provider | Rejected before provider creation |
| Auth administration | Existing authorized workflows | Only four explicit Test account IDs; no listing, creation, deletion or invitation from Test app |

Five settings to separate in Vercel: `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_ANON_KEY`, `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`. No values are included. If the optional legacy server anon key exists it must match the Test project/role. Keep Production values unchanged. Do not expose service secrets through NEXT_PUBLIC variables. Deployment mode derives from Vercel system identity, not an editable DoorGo mode variable. Local execution requires DOORGO_LOCAL_TEST=1 and can use Test only.

Opaque modern keys cannot be decoded to prove project ownership offline: matching against the selected project's authenticated endpoint remains a hosted preflight. Wrong-project opaque keys fail at that endpoint; URL pinning prevents accidental Production requests. Legacy JWT keys are checked for project and role. Wrong/missing/mixed URLs, deployment identities and build/runtime identities fail before database operations. Server, browser, SSR and proxy clients use the same transport guard. Request host checks additionally refuse serving Test as the Live canonical host.

## Schema-only setup package

`supabase/development/source-catalog.json` contains DDL/ACL metadata only, no job, customer or Auth rows, secret keys or current sequence values. Reconstructed from read-only PostgreSQL catalogs: 41 tables, 139 routines, 21 triggers, 40 policies, 72 standalone indexes, one sequence. Dependencies include the bounded non-dg-named `parse_production_booking_date` helper, explicitly collision-checked. The manifest records SHA-256 for generated inputs and outputs.

`node scripts/development/generate-package.mjs` compiles baseline, preflight, explicit grants, rollback, four account definitions and manifest. Baseline refuses any dg_ relation/type or same-name routine collision. It restores schema and existing business/RLS/revision contracts, adds Test-only user-ID constraints to DoorGo enrollment/permission/password tables, and leaves shared schemas, roles, Auth settings, defaults, other apps and historical migrations alone. No production records or sequence high-water marks are copied. The existing atomic migration is applied only after this baseline; do not replay the historical migrations directory.

## Controlled hosted sequence — schema step completed, remaining steps gated

1. Deliver and verify the recovery ZIP and GitHub checkpoint first.
2. Resolve Vercel project access independently. Inspect effective Preview scopes and branch overrides without reading secrets into logs. Preserve Production and Deployment Protection. Keep automatic Git deployment disabled for this branch. Do not promote or rebuild older previews.
3. Re-run `preflight.sql` read-only against independently selected Personal ref. Require no collisions and zero reserved Auth ID/email matches. Confirm resource limits and dependency shape still match the audit. Record target evidence; the SQL acknowledgement is a second guard, not independent target attestation.
4. Execute reviewed `baseline.sql` in one transaction with session `doorgo.setup_target='pxklvpkngpyglrgiwmwy'`, using a scoped migration name/receipt through approved tooling. If any error occurs roll back; do not weaken the guard or use CASCADE.
5. Create exactly the four accounts in `test-accounts.json` through Auth Admin API with their explicit IDs, confirmed reserved .invalid emails and strong unique passwords generated securely at execution. `prepare-auth-users.mjs` emits a proposal only and never creates accounts. Keep an external secure creation receipt for cleanup. Do not email passwords or send invitations. No live user passwords, email addresses or Auth records are copied.
6. Apply synthetic `fixtures.sql`, then the existing `20261129000000_atomic_native_job_labels.sql` extension. Verify actual identities/permissions, revision checks and all four users. Only synthetic fixture IDs are authorized for mutations.
7. Supply Preview-only Personal connection variables, leaving all Production values untouched. Verify provider ownership without logging keys. Build and deploy only an explicit Preview from the current reviewed branch with deployment protection retained. This requires separately resolving Vercel access. The branch Git deployment hold remains in place.
8. Run authenticated role and concurrent-session tests, external-send denial and physical phone/tablet acceptance; publish stable protected test URL and secure account handoff. No Production deployment is authorized.

## Rollback and compatibility

Before rollback stop the Test deployment only, revoke its sessions and remove only its Preview-specific variable overrides if necessary, retaining protection and Production values. Save Test-only data if needed. Run `rollback.sql` against independently selected Personal with the same explicit acknowledgement. Its marker check prevents accidental use on an unmarked Live schema; it drops only reviewed objects, never CASCADE. Unexpected dependencies abort the entire transaction, as locally verified. Other apps, project-wide ACL defaults and Auth users remain unchanged. If only the atomic extension must be removed, use the existing `scripts/rollback-atomic-native-job-labels.sql`, not a database reset. Application fallback retains existing RPC compatibility.

Auth cleanup is deliberately excluded from SQL rollback: revoke sessions and delete only accounts proven created by the setup receipt, with matching ID/email/app_metadata; never enumerate-delete shared users. Passwords and setup receipts must not enter Git or ZIP. Existing signups remain unchanged; Test enrollment constraints prevent other Personal accounts acquiring DoorGo profiles or grants. Test's browser fetch guards are defense-in-depth; actual enforcement remains the existing SQL business gates/RLS and Test-only account constraints, not a promise to constrain arbitrary holders of the shared service key.

## Reproducible local checks

Install with `npm ci` and `npm ci --prefix tools/development-validation --ignore-scripts`. The latter is a pinned isolated PGlite dependency with its own lockfile; production dependencies are unchanged. Run:

- `node scripts/development/generate-package.mjs`
- `node scripts/development/verify-gate.mjs`
- `node scripts/development/verify-provider.mjs`
- `node scripts/development/verify-database.mjs`
- `node scripts/verify-atomic-native-job-labels-local.mjs <absolute-repo>/tools/development-validation/node_modules/@electric-sql/pglite/dist/index.js`
- `node scripts/verify-door-entry-consolidation.mjs`
- `node scripts/verify-phone-calendar-capacity.mjs`
- `node scripts/verify-google-calendar-retirement.mjs`
- `npx tsc --noEmit`, `npm run lint`, `git diff --check`
- Local Test production build: set DOORGO_LOCAL_TEST=1, both URLs to the fixed Personal URL, public key `sb_publishable_local_fixture`, server key `sb_secret_local_fixture`; run `npm run build`. These deliberately invalid synthetic key strings permit public-shell checks only, never real authentication. Then `node scripts/development/verify-http.mjs`.

PGlite tests run only disposable in-memory PostgreSQL, with minimal Auth schema/functions. They validate full DDL compilation, fixture rollback on missing accounts, transaction/CAS/revision conflicts, access denial, shared-default preservation and dependent-object rollback refusal. They do not prove hosted Auth, Realtime, multi-session locking or physical browser behavior. Concurrent edits are interleaved, not genuinely parallel. Two existing lint warnings remain unrelated. Browser verification and phone screenshots must not be represented as completed without a working browser and isolated authenticated backend.

## Reconstruction verification record

The optimized local Test build, TypeScript, lint, actual HTTP banner/PWA checks and database/gate/provider regressions passed. Nine browser cases were attempted but could not launch because the Playwright Chromium executable is absent; the system Chromium wrapper also points to a missing binary. No passing browser or physical-device result is claimed. See [machine-readable results](releases/test-environment-verification.json). A fresh remote clone matched checkpoint f4e133c and tree c985837e6592492ac173c4bb3273fb9a862adf42 before final verification additions.

## Hosted Test status — 2026-12-01

Owner-provided Windows CLI evidence confirmed the exact project/team, Production Ready on main at abd9ed1, system environment variables enabled, existing SSO protection and no development-branch overrides. Personal app files was independently verified ACTIVE_HEALTHY and collision-free. The reviewed schema-only baseline was applied to Personal as migration 20261201155452 (doorgo_test_scoped_schema_baseline). All 41 tables have RLS; 139 routines match the reviewed definitions, with 40 policies, 21 triggers and five Test identity constraints. Existing Personal Auth accounts, unrelated public relations/routines and shared default privileges remain unchanged. There are zero Test profiles/jobs yet. No Production database or Vercel configuration/deployment changes.

Four synthetic Auth accounts still require a local secure Admin API handoff because the connected database tools do not provide Auth administration or service secrets. Do not insert Auth users with SQL. Fixtures, atomic extension and final hosted-readiness receipt remain pending; do not run the five Vercel variable additions or deploy yet. See [durable state](releases/hosted-test-setup-state.json).

## Windows Vercel handoff

Further CLI authentication attempts in the ChatGPT workspace are stopped. Use [Windows staged handoff](DoorGo_Windows_Vercel_Handoff.md), Groups 1-3 only initially. They use local Windows authentication and read-only metadata; later groups are held behind explicit project/isolation and hosted-readiness gates. At handoff preparation no hosted changes had been made; the current partial schema state above supersedes that historical status. The e0a250d recovery checkpoint remains the application baseline; incremental handoff-only commits preserve it. Credential values never belong in chat, Git or ZIP.

## Scoped Auth execution handoff

The next owner action is the Windows-only `DoorGo_Create_Test_Accounts.ps1` after pulling the preserved development branch. It pins Personal, refuses unknown existing identities, uses only exact-ID GETs and four approved Auth creates, and stores generated passwords before POST as DPAPI-protected PSCredential files outside the repository. A local nonce/receipt permits lost-response recovery without resets or deletion. No Auth users have been created by this workspace. Fixtures/atomic extension/final readiness remain pending until the owner reports success and SQL verification confirms the exact four identities. The helper uses the documented Auth Admin API (custom ID support confirmed against Supabase Auth AdminUserParams); no SQL Auth inserts, invitations or shared Auth configuration changes.

## Hosted fixture/atomic completion — 2026-12-01

The owner created the four synthetic Auth accounts; exact IDs/emails, confirmed addresses and Test markers were independently verified. The approved fixture transaction and atomic migration 20261201162055 are applied only in Personal. Hosted SQL role/permission, atomic quantity/ID, stale revision/label, full rollback, separation/removal/edit and unrelated-account denial checks passed. A label-conflict test was corrected to respect the preserved idempotent retry contract; no application implementation change. Existing Auth rows and shared default privileges were unchanged by fixture/SQL checks. A committed synthetic-session save test was restored to active quantity two at revision three, retaining TEST Room C as historical identity.

The connector did not overlap writer requests; a later separate database-session stale save was rejected, but this is not proof of simultaneous authenticated users. The published hosted-readiness.json certifies structural/identity/SQL readiness, not JWT or browser acceptance. The next owner command is DoorGo_Verify_Test_Backend.ps1 -VerifyLogin, using local encrypted credentials and hidden keys. Vercel settings and Production remain unchanged.
