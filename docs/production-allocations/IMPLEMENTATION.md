# DG-01 / DG-03 — production allocations (foundation, not complete)

Baseline 9609f68fc8f163d5a55b7540fa4f81db1fd5385b. Independent feature/dg01-dg03-production-allocations branch. Production, hosted databases and customer records have not been modified. No hosted deployment is authorized. DG-02, height/slab rates and permanent selling-price protection remain intact.

## Product decisions required before integrated mutations

1. Estimate/manual-total change: recommended keep every completed/outstanding allocation and its date/priority unchanged, report the positive/negative difference, require explicit reconciliation. Do not invent where extra work belongs or which scheduled work should shrink. Owner confirmation is pending.
2. Actual Carry: existing confirmed checkpoints contain an aggregate number, no per-job membership. A remainder reallocated to a later day can also be present in Actual Carry. Recommended fail closed and request checkpoint review before a potentially double-counted operation; alternative is an explicit operator acknowledgement that these hours are excluded from Actual Carry. Neither operational policy has been implemented. Owner confirmation is pending.

These are dependencies, not permission requests for already authorized implementation. Completing the integrated workflow without resolving them could double-count or redistribute real workload.

## Completed local foundation

- allocation-accounting.ts: pure centihour conservation/summary and split/partial-completion primitives. Reject invalid/stale revisions, duplicate/cross-job identities and invalid split hours. Records are immutable input; retired history is excluded from totals. A changed total reports discrepancy only. This is not yet called by UI or database operations.
- Candidate migration 20261210010000_prevent_completed_production_resurrection.sql patches only the creation condition in the current combined native Job synchronization function. Historical completed production prevents a replacement obligation on ordinary Save. Fulfillment branches and DG-02 guards remain intact. Existing active-single-booking synchronization is not yet allocation aware. This migration is NOT a complete DG-01/DG-03 release package and must not be applied independently to hosted databases.
- Disposable PostgreSQL fixture reuses the preserved synthetic catalog and current atomic label/price/DG-02 contracts. Repeated Save after completion preserves the production record exactly and does not duplicate/move delivery. Tests do not rerun DG-02 acceptance or inspect actual customer records.

## Required integrated schema/contracts (not yet implemented)

Reuse dg_production_bookings as independently dated/ordered/completed allocations linked by internal Job UUID. Do not create fulfillment portions or BizTrack backorders. Add explicit job-level plan revision/started state and allocation concurrency/audit support, with existing access/business checks and narrow authenticated operations. Replace the one-current-linked-production uniqueness rule only as part of the complete managed-allocation contract. Existing duplicate-looking historical records must not be silently adopted as an intended plan.

Atomic operations must lock plan/Job plus affected allocations in a consistent order, check expected versions, validate command idempotency and conserve hours. Reopen must operate on only the selected completed allocation, preserve its date/position/history, and not invoke aggregate full-job synchronization. Partial completion freezes a completed part and creates only the explicitly identified remainder. Splitting/moving never creates another Job or copies door lines. Started belongs to the Job-level plan and survives every allocation edit without changing priority.

Every legacy writer/read consumer must be integrated: combined Job sync, retained shop-date trigger, completed-hours preservation, Calendar full edit/create/delete, existing Complete/Reopen, independent move/Undo/order, production Board/Schedule projections, carry/recovery/checkpoints and Job completion. Old writers must fail closed on managed plans rather than bypassing the new revision/audit path. Existing fulfillment identity protections, closures/capacity and access gates stay authoritative.

## Crown Isle recovery specification — not executed

Actual DG-000084 / SO 1819575 is not a mutation target in development. Build an isolated synthetic equivalent. A future supported atomic recovery must validate exact expected plan/Job/allocation revisions and original production/delivery dates; retain the experimental one-hour record and its completion audit as explicitly retired/corrected history; leave zero counted completed hours; establish one outstanding 11-hour allocation at the original date/priority; preserve internal identities/door lines/prices/delivery commitment; restore Estimated source only after shared recalculation verifies the expected 11-hour result. If recalculation differs, stop for review rather than label a manual override Estimated. Record actor/reason/before/after and reject retries or stale state safely. Only accounting of the desired 0 completed / 11 outstanding state has been tested; no supported recovery RPC or verified operational procedure exists yet.

## Tests run

- Targeted TypeScript compile + allocation-accounting.test.ts: passed (7/11 + 4/11, repeated split, immutable historical date/inputs, invalid/stale/duplicate/cross-job cases, positive/negative difference and retired-hour recovery accounting).
- DOORGO_LOCAL_PGLITE_MODULE=<installed local PGlite module> node scripts/verify-production-allocation-foundation.mjs: passed. Synthetic local database only, no network/hosted credentials. Existing routine grants, price/identity definitions and delivery preservation checked.
- npx tsc --noEmit --pretty false: passed.
- No final production build or integrated browser suite claimed: full UI/mutation implementation is pending. No hosted tests/migrations/deployments performed.

## Rollback and recovery boundary

Retain the existing production rollback packages unchanged. The candidate guard changes one function only; schema rollback would restore its captured pre-change definition with original owner/grants in one reviewed transaction. Application rollback cannot remove permanent price protection. The eventual allocation schema rollback must first prove all managed plans can be represented by the prior single-open-booking model; otherwise retain the compatible schema and use an application rollback, never delete allocations/audit to force downgrade. A full executable allocation rollback package remains to be prepared with the integrated migration.

## Remaining work

Resolve the two product decisions, implement the atomic managed-plan contracts and migration, integrate all Calendar/Board/carry consumers, supported synthetic recovery, tests A–E, precise drop target/insertion/Undo and started indicator, then run final focused database/browser/build verification. Publish further recoverable checkpoints. Stop before any hosted deployment authorization. Do not describe this foundation checkpoint as the completed requested feature.

## Publishing safety

This unreleased feature branch contains vercel.json with Git deployment disabled. Publishing a recovery checkpoint does not authorize or initiate hosted deployment. Keep this branch hold out of the eventual production release and establish the approved Personal Apps isolation overlay before any later authorized hosted test. No credentials or customer records are included.

## Owner clarification received during preparation

The owner confirmed that estimate/manual-total changes must keep allocations unchanged and show the difference until explicit reconciliation. The owner rejected blanket split/move restrictions: ordinary operations need no extra confirmation; a genuine potential Actual Carry overlap needs a concise warning, an acknowledgement that affected hours are excluded, or reconciliation when already included. Checkpoint history/aggregate values must not be silently changed and resolved conflicts must not prompt repeatedly.

Aggregate checkpoint data cannot reliably identify membership of an individual allocation. A date/lineage window could flag potential overlap (work outstanding before a checkpoint that is being allocated on/after it), but cannot establish that the affected hours actually contributed to the checkpoint. That detection criterion and durable acknowledgement coverage across repeated splits require review before implementing any broader restriction. No carry restrictions or checkpoint edits are implemented in this checkpoint. Earlier references above to pending owner direction are superseded by this clarification; full integrated implementation remains incomplete.
