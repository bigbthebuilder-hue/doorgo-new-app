# DG-01 / DG-03 — managed production allocations

**Historical precursor:** The integrated consolidated candidate supersedes the discrepancy-pool, carry-warning and pending-transition behavior below. See [current implementation](CONSOLIDATED-TRANSITION.md) and [final candidate evidence](../releases/consolidated-production-candidate.md). Earlier verification remains evidence only for unchanged components.

Prepared locally from production `9609f68`, continuing accepted foundation `6f78093`. Feature branch: `feature/dg01-dg03-production-allocations`. Deployment remains disabled in vercel.json. No hosted database, customer record, main branch or deployment changed.

## Implemented behaviour

Existing production booking IDs represent allocations under one native Job UUID, sales order and unchanged door lines. Calendar details provide start, split, partial completion, complete, reopen, explicit allocation editing and allocating an unallocated difference. Started belongs to the job plan. Managed cards show allocation/total hours. Dates, priority, completed history and fulfillment commitments are independent. Moving a selected allocation does not move siblings. Drop insertion and Undo use neighbours without replacing unrelated priority.

Ordinary job Save does not recreate completed production or redistribute a managed plan. Estimates/manual totals update plan totals and revisions only; differences remain visible. Single Shop Date is read-only once production is managed/completed; use Calendar allocations. DG-02 renumbering remains permitted through authoritative identity protection.

## Database package and permissions

Apply `20261210010000_prevent_completed_production_resurrection.sql` followed by `20261210020000_managed_production_allocations.sql` only after later hosted authorization and effective-definition comparison. No migration has been applied hosted. New plans, immutable command audit and private transaction context tables plus three booking metadata columns support revisions/lineage. Existing single-current uniqueness remains for unmanaged bookings. No historical adoption or bulk recalculation occurs.

`dg_change_production_allocation` locks job/allocations, checks plan/job/booking versions, supports command retry and commits all or nothing. Calendar Use is required; existing Production completion/reopen permission remains supported. Recovery additionally requires Jobs and Administration. Private context cannot be forged with a client session setting. Public results exclude raw Calendar/provenance data. Service role receives only plan SELECT for the existing trusted read projection; clients have no direct new-table mutation grants.

Legacy writers fail closed on managed plans. Production Schedule completion/reopen routes through the new transaction. Legacy morning carry/recovery mutation of managed rows directs the user to Calendar allocation actions rather than overwriting siblings or duplicating work. Existing unmanaged carry/checkpoint behaviour is retained. This compatibility boundary requires practical acceptance; it is not a claim that every legacy movement surface supports managed plans.

## Actual Carry decision

Confirmed positive checkpoints between original workload date (exclusive) and destination (inclusive) indicate **potential**, never confirmed overlap. Aggregate checkpoint data cannot establish membership. Ordinary same-day reorder does not prompt. The operator may acknowledge affected hours are excluded; if already included, cancel and reconcile first. No Actual Carry value is modified.

Coverage is bound to checkpoint ID/revision and hours, divided across descendant splits rather than copied. Child-only acknowledgement cannot cover the retained parent. Material hours changes invalidate coverage; revised checkpoints require fresh review. Started state and original lineage survive moves/splits. Repeated resolved coverage does not prompt again. The warning cannot prove the operator's assertion; real aggregate membership remains unknowable from current data.

## Supported Crown Isle recovery — synthetic only

`recoverProductionAllocations` is a reviewed administrator server action, not a new workspace. It requires current job/plan/booking snapshots, reason, canonical booking and explicit retirement list. Shared Shop Time calculation must equal the reviewed 11-hour target before restoring Estimated source. The RPC preserves canonical production date/order, retires the experimental completed record without deleting audit, leaves zero active completed hours and one outstanding 11-hour allocation. No actual Crown Isle/Vectis record is a development mutation target. Recheck actual snapshots/estimate and obtain explicit record-correction authorization before eventual use.

## Local verification (2026-12-10)

- `DOORGO_LOCAL_PGLITE_MODULE=<installed module> node scripts/verify-production-allocations.mjs`: passed disposable synthetic database. Scenarios cover 7 completed + 4 outstanding, independent movement, repeat split, started state, changed estimates/manual totals, stale versions, retry collision, failed first adoption, checkpoint revision/coverage, permissions, DG-02/price preservation and synthetic recovery. Historical data unchanged by migration. Rollback works before adoption and refuses after managed data exists.
- Targeted accounting, Calendar interaction/Undo and Schedule completion UI contract checks: passed.
- Existing completion-contract test fails at its unchanged permission fixture: Production alone no longer satisfies current access.ts effective permission dependencies (Calendar/Jobs/checkpoints). This package does not alter that access function. No claim that this legacy test passes.
- Shared door consolidation, labels/work orders, Shop Time/manual overrides and DG04/05 regression verifier: passed.
- TypeScript and local production webpack build: passed using unreachable loopback placeholder database settings, no hosted credentials.
- Prepared component test is discovered successfully. Interactive/visual browser test NOT run: installed Chromium binary missing; download blocked HTTP403. Real Auth, independent sessions/lock contention, drag visuals and physical devices remain unverified. PGlite does not prove concurrent Postgres lock behaviour.

## Rollout and rollback hold

Before later isolated hosted acceptance: verify Personal Apps isolation and production baseline; compare effective routines/grants/indexes with reviewed migration prerequisites; snapshot definitions; apply in order; deploy protected test overlay only. Verify authenticated A–E, concurrent stale/lock behaviour, DateOnlyPicker capacity, same/cross-day drag/Undo, expanded state, phone/tablet and existing carry workflows. No hosted authorization is implied by this checkpoint.

Retain `supabase/rollback/20261210020000_managed_production_allocations_rollback.sql`. It restores captured local predecessor definitions/index and removes only new objects if all new tables are empty. It refuses after any plan/audit exists. Once used, retain compatible schema and roll back application safely; never delete allocations/history to force schema downgrade. Permanent selling-price protection remains installed. A rollback to an older app will reject unsafe managed writes; it cannot safely edit managed plans.
