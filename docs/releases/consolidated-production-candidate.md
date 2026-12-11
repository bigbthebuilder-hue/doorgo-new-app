# Consolidated production candidate — deployment hold

2026-12-10. Feature branch `feature/dg01-dg03-production-allocations`, production baseline `9609f68`. Recovered implementation `4a367f3`; incoming work preserved locally as `bf49c3f` and remotely as identical tree `0011a4e5e9370b7a8f67aeb1b743a53e8100a671`. Final candidate commit is identified by this record's Git history and the run report. This is a source checkpoint, not a hosted release.

## Final integration

Calculation metadata and published Shop Time revision persist alongside signed adjustments. Job confirmation uses exact submitted lines; stale settings reject even when rounded hours match. Allocation retry identity excludes only server-derived adoption metadata. Retired checkpoint links and permission controls are removed while effective access and historical data remain compatible. The rollback file is regenerated from the tested predecessor with the new rate-revision column included.

The remote recovery history had different commit IDs but identical trees to local checkpoints; equality was checked before joining local history. Shell Git push lacks credentials. Publication uses connected GitHub Git-object APIs with an expected branch-head lease, followed by read-only Git fetch and exact tree comparison. The existing feature branch remains the publication target and Git deployment stays disabled.

## Local evidence

- Disposable PGlite: `DOORGO_VERIFY_CONSOLIDATED=1 DOORGO_LOCAL_PGLITE_MODULE=<installed local module> node scripts/verify-production-allocations.mjs`. Passed allocation/split/partial/move/start/reopen, permissions, failed adoption, unchanged historical data, synthetic recovery, DG02/price preservation, consolidated signed Job/Calendar saves, labels, balanced transaction rollback, additional scheduling, quotation/create retry, persisted rate revision, stale rates and retry command identity. No hosted URL or credential is accepted. The runner now loads the existing roster-alias prerequisite so published-rate checks exercise the effective local definition chain.
- Pure TypeScript tests: consolidated recalculation/legacy completion/overdue/capacity without aggregate carry; signed proposals and multi-item reductions; allocation accounting. Passed.
- Hosted repository adapter tests: mocked RPC routing, atomic labels, pagination, provenance, per-copy IDs/barcodes, slab-only and geometry persistence. Passed without connecting to hosted services.
- Effective-permission navigation and 15 administration tests passed. Navigation fixtures now match existing effective Calendar/Jobs/Production dependency rules and always-available Tools. No effective authorization rule changed.
- `npx tsc --noEmit`, production webpack build with unreachable loopback placeholder settings, and `git diff --check` passed. The final build is repeated after the last runtime edit; no hosted credentials were used. Added documentation links resolve; existing unrelated missing historical links are unchanged.
- Reused earlier door consolidation, labels/work orders, Shop Time and DG04/05 verification where implementations were unchanged; no broad rerun of unrelated workflows.

## Failed or unavailable verification

Allocation browser test (one) and final-save/mobile-intake browser tests (13) were attempted. Vite bundles compile; every browser test stops before execution because `/usr/bin/chromium` launches missing `/usr/lib/chromium/chromium`. No behavioral browser pass is claimed. The quantity-save browser assertions now check proposal calculation against exactly submitted lines.

`npm run verify:desktop-shell` stops at existing line 74 expecting `Import Legacy Job` in the Jobs toolbar. That assertion and `JobsWorkspace` are unchanged from the pre-task source (the component is also unchanged from production baseline). This broad historical verifier is not green; unrelated toolbar work is excluded. Its retirement-specific expectations were updated; separate navigation/admin tests pass. An initial ad-hoc test compilation omitted strict mode; the corrected strict compilation and tests pass. An intermediate build caught a redundant comparison after narrowing the retired permission key; it was corrected before final verification.

## Required later hosted acceptance — separate authorization

1. Confirm target/project isolation and baseline; compare effective SQL definitions, grants, triggers and indexes with all three candidate migrations and capture rollback definitions. Snapshot affected records and permissions. Rehearse Vancouver-date legacy classification in an isolated dataset; do not infer hosted state from local SQL.
2. Apply the reviewed sequence only in an authorized isolated acceptance environment; run the matching protected application. Verify actual Auth, Jobs/Calendar/Production/Admin access, denied/read-only/setup-required users, retained compatibility grants, and denied direct checkpoint writes.
3. In independent sessions, verify stale Job/plan/booking/Shop Time protection, simultaneous lock contention, first adoption, command replay after a lost response, changed-command rejection and all-or-nothing labels/lines/allocation saves.
4. Accept calculated ± adjustment, quantity/specification edits, clearing adjustments, explicit reductions, completed-only increases, legacy assumed-complete/reopen, new overdue visibility and capacity/closed-date previews. Check Calendar/Planning consistency, same/cross-day movement and Undo, siblings, started state and delivery/pickup protection.
5. Desktop/tablet/phone and PWA visual/functional acceptance; labels/work orders/per-copy IDs/barcodes; no checkpoint/carry entry in normal navigation. Validate synthetic Crown Isle recovery only. Real customer corrections, production migration and deployment require separate explicit authorization.

No hosted migration/deployment, main merge, environment change or customer write occurred. The hold remains active.

## Hosted acceptance attempt — 2026-12-11

Isolated hosted acceptance is now authorized; production release remains prohibited. Production/candidate/Test checkpoints were verified unchanged. Provisioning an isolated Supabase branch failed because branching requires Pro or above; only default-main registration metadata appeared, not an isolated child database. No candidate migration or deployment was performed. Browser setup and hosted technical/rollback acceptance remain pending. See [downloadable blocker report](dg01-dg03-hosted-acceptance-blocker.md). Earlier local evidence is retained, not repeated.
