# v1.1.2 — Production allocation reversibility

Status: isolated candidate under verification; Production release withheld.
Baseline: current main/v1.1.1 `716a7e28eb8fd8e4b062c0bebc72f319438a5896`; clean source worktrees. Dedicated branch `feature/v1.1.2-allocation-reversibility`. Stable Test and recovery worktrees retained.

## Causes and correction

- Consolidated `retire` removes the row and subtracts its hours from effective total and signed adjustment. It represents a reduction, not split reversal. Whole-booking Delete encounters managed-plan protection; unmanaged linked Delete lacked explicit hour-loss protection. Combine is now distinct and preserves the total.
- Split and Partial Complete both create identifiable allocation descendants. Reopen correctly changes completion only; a subsequent explicit Combine transfers all source hours to the reviewed receiver and soft-retires the source.
- Calendar chose divided hours whenever a managed plan existed, even with a single allocation. Active sibling count now controls the display.
- Started had only a forward mutation. `unstart` reverses overall status when no completed production remains. Reopen and Combine preserve Started.
- Existing hour-proposal preview excluded completed production, conflicting with v1.1.1. It now retains completed/legacy-completed date load.

## Owner decision

Confirmed in this task: prevent Delete of every linked production allocation, including the final one. Combine reverses splits. Entire-plan removal remains deferred; no new cancellation/deletion workflow. Existing standalone whole-booking deletion is retained.

## Implemented candidate

Existing transactional RPC locks, revision protection, authorization, deferred balance and immutable command audit are reused. Combine binds both booking timestamps, same job, outstanding/active/unlocked eligibility, full source hours and exact command retry identity. It changes no native calculated/effective hours, signed adjustment, fulfillment, receiver date/order or completed production. Capacity uses the existing proposal service with both date deltas and original/projected load. Missing capacity is explicit; no rescheduling. UI is shared by Calendar and Production Planning. No deferred action-button redesign or dependency changes.

## Verification so far

PASS disposable SQL: original restoration, three allocations, manual adjustment preservation, undated source, completed receiver rejection, completed preservation, partial/reopen/combine, Started reversal and completion guard, delete/retire protection, failed transaction revision preservation, stale receiver/plan, exact retry, changed-command rejection, unchanged native job and linked fulfillment, deferred balance. The existing full managed/consolidated suite also passed, retaining permission, atomicity and recovery evidence.

PASS actual capacity-service adapter tests: cross-day source release/receiver increase, same-day net zero, undated source/destination, completed date load, overload and unknown hours. v1.1.1 focused capacity/accounting tests passed. TypeScript and scoped lint passed (two existing unused callback-argument warnings). Component bundle compiled; all ten browser tests were blocked before execution by missing `/usr/lib/chromium/chromium`. No claim that their assertions ran. Hosted authenticated acceptance and final build/checkpoint status are appended below.

Production remains v1.1.1. No Production migration/deployment/customer mutation authorized. Usage allowance counters are unavailable; no consumption estimates or purchases.


## Isolated hosted verification

Published implementation f1d4d347ae49bd591d135baf4012e7996331a895, tree 62ee8d067c397990b1177f0a3be4940fb0f00ad0; exact fetched/local equality. Acceptance integration f298e553d11b71499b56a26867619c6766c067c0, tree 9018cb6730dbc36f05ea0584f5fd2d4a6964411c, differs only by the 14 retained isolation/Auth/mail/PWA adapter files. Existing acceptance branch reused without environment-variable changes. Its prior head 635cd1e is additionally preserved on recovery/v110-acceptance-before-v112. Stable Test, VER-01 and other recovery branches untouched.

Schema-remapped migration applied only in Personal Apps dg_acceptance. No public-qualified function dependency in either changed acceptance function; exact existing ACLs retained. Hosted rollback-only reversibility suite passed against the existing TEST Allocation Save Guard fixture. All 43 public DoorGo table counts/content fingerprints exactly unchanged. Production project has not been written.

Protected Preview dpl_6ssrt3s39YhSe557EYZvo6Rt9ne7 reached READY at source f298e55. Authenticated browser showed v1.1.2-alpha.1. Cross-day split 11→7+4 and Combine→11 passed with both original/projected date loads shown. Mark not started removed the Started marker and exposed Mark started. Partial Complete 3+8, explicit Reopen and same-day Combine→11 passed; Reopen retained Started and separate rows; preview showed 11→11 dated load. Canonical allocation identity and Jan15 date retained, calculated11/adjustment0/total11 and job revision18 unchanged. Production Board independently showed one 11h row on Jan15 and zero on Jan18. Synthetic audit/plan revisions changed as expected.

Live attempted Delete retained the linked allocation but revealed that existing production detail errors were not rendered (only operational-item errors were). Added the existing error paragraph for production, with explicit linked-hour protection/whole-plan-unavailable wording; no action layout redesign. Final follow-up verification and checkpoint recorded below. Existing acceptance capacity fixture is unknown, so live availability shows '?'; known capacity/overload cases passed the actual-service adapter tests. Physical phone acceptance remains owner work. Existing independent-session lock-contention evidence is reused because transaction locks and retry envelope are unchanged.

Follow-up checks: final TypeScript, scoped lint, webpack production build and whitespace passed. Reversibility runner now also applies the existing optional-Reopen-reason baseline migration. Added a separately created synthetic Pickup job: Split/Combine preserved its pickup appointment and fulfillment portion byte-for-byte, total6/calculated5/adjustment1. Passed locally and rollback-only in hosted dg_acceptance. Initial extension inherited the prior test's IMMEDIATE constraint mode and failed on the expected intermediate Split balance; restored DEFERRED mode between scenarios and reran successfully. No runtime workaround or constraint change.

## Final acceptance-ready runtime and preservation

Core feature checkpoint **baa1d1971d699632390027d655e87ba34eb7ae6c**, tree **75242eb6e3ebc7726c010087782aa0024b3da3da**. Isolated runtime **05362cd6f22ca71638dce52a17312380e16bab31**, tree **31976175ffbb02b689f98809c7e9557bc2620ce8**. Both fetched remote trees exactly match local worktrees; clean working trees. This documentation-only successor records observed evidence without changing/redeploying either runtime.

Final protected Preview **dpl_DRNycMMhjAtnY7qjLHRojxtTM4kd**, **READY / Preview**, exact source 05362cd. Immutable https://doorgo-new-org20h5gg-bigbthebuilder-hues-projects.vercel.app ; stable acceptance https://doorgo-new-app-git-feature-42b9e6-bigbthebuilder-hues-projects.vercel.app/calendar . Existing administrator session works; no credential/environment/permission change. Final browser attempted Delete of the sole synthetic allocation: visible message “Linked production hours are protected. Use Combine to undo a split; whole-plan removal is not available.” Allocation remained 11h. Final public row/count fingerprints remain exactly unchanged across43 DoorGo tables. Main remains716a7e2; no Production migration, Production deployment or customer mutation. Stable Test and retained fallback/recovery checkpoints were not updated.

Owner acceptance: use TEST Allocation Save Guard for allocation/history checks, or create synthetic native jobs for ordinary entry. Review Combine receiver selection (especially multiple candidates), Split/Partial Complete→Reopen→Combine, Started reversal and phone usability. Do not use actual customer jobs. All requested scoped automated/domain/hosted checks above passed; local component browser execution remains unavailable, replaced by the explicitly recorded live authenticated checks, not claimed as ten passing component tests. No claim of physical phone/printer testing. Known-capacity warning assertions passed offline; existing acceptance staff/capacity fixture intentionally remains unknown. No release blocker beyond owner acceptance and separate Production authorization; whole-plan removal is deliberately deferred. Starting/ending usage allowance counters and exact consumption are unavailable. No purchase.


## Owner-authorized Production release — December 12, 2026

Supersedes the earlier Production hold only for this accepted package. Owner completed isolated testing of064e6f1 and authorized the controlled release. Production/main baseline verified716a7e2; canonical production alias still points to READY v1.1.1 dpl_Hzg8Xa59kebKNP3HC5pgag8jeUKV. Dedicated release branch release/v1.1.2-production starts at exact accepted064e6f1. Application changes beyond the accepted implementation are limited to version v1.1.2 and the corresponding version-test expectation; no runtime behavior refinement.

Exactly one required migration:20261212010000_production_allocation_reversibility.sql. Existing consolidated accounting/metadata/optional-Reopen migrations are already installed, so none is reapplied. Effective Production function definitions after the exact proposed transformation equal the accepted isolated functions byte-for-byte after schema normalization; signatures/ACLs match. Only two existing functions are replaced. No operational data statement executes during migration; SQL updates in function bodies run only on later user commands.

Before hosted change, remote recovery/v112-production-compatible preserves716a7e2 and its existing READY immutable deployment. Recovery retains the new RPCs/current schema and allocation/audit history; never restore old SQL definitions or resurrect combined allocations. Captured pre-change RPC definitions/ACLs and hashes/counts of all47 DoorGo tables are committed under releases/recovery. Other public-function definition/ACL fingerprint is also retained. [Recovery instructions](2026-12-12-v112-production-recovery.md) and [planning decisions](../planning/PRODUCT-DECISION-LEDGER.md).

Previously passed acceptance, local SQL, hosted synthetic concurrency/retry and browser evidence is reused for unchanged implementation. No customer mutation test, stable-Test change, other-app change, bulk recalculation or historical correction is authorized. Production migration/deployment/smoke results are appended only after observation. Physical phone usability remains explicitly unverified.
