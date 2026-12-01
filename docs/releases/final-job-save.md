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
