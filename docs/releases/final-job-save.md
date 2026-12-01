# Unsaved changes indicator and final consolidation — 2026-12-01

Baseline: accepted consolidation checkpoint 653da5c9e09b298ec471afa83386f3812eb5676c on development/doorgo-test-environment. Prior Preview owner-confirmed Ready: https://doorgo-new-j9kp52o35-bigbthebuilder-hues-projects.vercel.app. Production/main remains abd9ed1; no production release is authorized.

Approved implementation: inline ID/Product Code/Slab SKU values remain controlled working-job edits. Enter prevents submit and blurs; Tab/blur retain the already-updated value. No autosave or new buttons are added. The existing dirty snapshot plus unapplied-door state drives a compact amber Save to apply changes hint in the existing Save action group. It disappears on clean/reverted state and successful save. Persistent footer Saved/Rev text is removed. Existing guarded Exit/sidebar navigation and beforeunload remain, and Save & Exit cannot discard unapplied editor changes.

Both explicit final Save paths run the existing manual equivalence/consolidation helper. Intermediate phone copy operations retain their existing save lifecycle. All pending existing-line labels now share the already-installed aggregate+CAS transaction; there are no partial sequential line-label successes. Failed saves retain original local state and baseline. The label reconciliation compares the original submitted working job, not the derived merged payload, preventing merged copy/history loss. Label-only saves now increment the job revision through the aggregate wrapper.

No matching, geometry, authentication, permission, database schema, shared Auth, external integration or Vercel configuration changes are included. No hosted test records are changed during implementation. Previous seeded fixture problems are outside this correction; use app-entered synthetic jobs for acceptance.

Verification: targeted consolidation/output, label contract/fresh-adapter save-reopen, disposable PostgreSQL atomic rollback/multi-line label-only success/revision conflicts, TypeScript, scoped ESLint and optimized local Test build. Browser test discovery succeeds; actual browser execution remains owner-local because this workspace's Chromium is unavailable. The existing Vercel connector/CLI access limitation remains; no authentication retry is initiated here. No passing browser or deployment claim is made until the owner-local gate completes.

Run `DoorGo_Verify_Deploy_Final_Job_Save.ps1` after pulling this checkpoint. It compares the existing protection/environment baseline before and after checks and deploys only Preview to the existing project if all targeted browser checks pass. Automatic Git deployment stays disabled. Keep old previews and Production untouched; no production migration or environment change is needed.

Rollback: retain the accepted earlier Test Preview or explicitly deploy a reviewed earlier development checkpoint. No database rollback is required. Never promote to Production or reset the shared Personal project.

## Owner-local browser mount failure

The f1af187 run passed isolation, domain/output, adapter and TypeScript checks. All six browser cases failed at component mounting (MobileJobIntakeHarness not registered), before exercising UI/save behavior; nothing deployed. The suite now imports a unique FinalJobSaveHarness component entry and uses playwright-final-job-save.config.ts with its own cache and port, scoped to this spec. The existing Windows helper selects that config. Shared workbench caches and all app behavior remain unchanged. Browser execution and Preview deployment are still pending; test discovery/build registration checks do not substitute for passing browser execution.

The isolated harness also aliases optional fulfillment-family enrichment to the existing read-only test shim so no real server/database client is loaded for this component test. The unique component registry and Vite build are verified locally; Chromium remains absent, so UI execution still requires the owner-local check.

## Provider-tree fixture correction and real Chromium verification

The 53bf2b9 owner run passed failed-save retry, dirty reversion and revision-conflict tests; the other cases reached Exit and did not see the guard dialog. The test imported fixture data from a TSX component module, which added AppShell/JobHeaderForm as separate component registry entries. FinalJobSaveHarness now directly renders the actual AppShell/provider and JobHeaderForm in one browser component tree. Node-side fixture data lives in a pure .ts module, eliminating the component-module import from the test. No production application guard or save code changed.

A packaged Chromium runtime was installed outside the repository, without dependency/lockfile changes. All six actual component-browser tests passed locally in 6.1 seconds using DOORGO_CHROMIUM_PATH=/tmp/chromium: desktop/tablet/phone inline final save, navigation Stay and beforeunload, Save and Save & Exit consolidation, remount persistence, atomic failure/retry, dirty reversion and revision-conflict protection. Windows/browser transport remains mocked; this is not hosted or physical-device acceptance. The existing owner-local Windows helper still reruns the targeted gate before deploying the isolated Preview. Production and hosted database remain untouched.

## Windows cache discrepancy after 6433816

The owner ran the correct checkpoint but again saw three Exit-dialog failures while the other three cases passed; the gate prevented deployment. The same old/new harness transition passes on Linux Chromium, so the Windows cause is not yet confirmed. To remove retained component-index records as a variable, the Windows helper now gives each run a fresh suite-only cache identity. Existing artifacts/caches, credentials, app data and hosted settings are not deleted. Manual invocations use a new provider-tree-v2 fallback cache. All six tests must still pass; no assertion or guard is relaxed. Record the next Windows outcome before claiming resolution.

## Trace-led guard module verification

The supplied Windows trace confirms the amber dirty indicator, zero save calls and direct navigation to localhost:3126/jobs on Exit, followed by the component server's 404. It does not retain JavaScript response bodies, so a Windows-specific module-identity cause remains unproven. AppShell imports the guard relatively while JobHeaderForm uses the @ alias. The suite now canonicalizes both forms to one guard source and asserts their exported navigation hook identity at harness load. It also verifies beforeunload registration before Exit, avoiding loss of the useful component snapshot if registration is absent. All original dialog, Stay, save and failure assertions remain. No application code or hosted settings changed. All six canonical-guard Chromium tests pass locally; Windows outcome still gates deployment.
