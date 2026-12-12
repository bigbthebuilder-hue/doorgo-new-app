# v1.1.1 — Capacity accounting correction

## Starting state and cause

December 12, 2026. Clean release worktree `release/dg110-final` at `9af0da2fe443ab2e6cc14fd824a07456c06143de`, identical to fetched origin/main; v1.1.0 Production runtime `1c7b77f70208e497f1301c305474650b0617f610`, deployment `dpl_EdSwEpaN248m5xb9C1ETJZg4m6nn` READY/Production/Current. Scoped branch `fix/v1.1.1-capacity-accounting`.

Pre-v1.1.0 `2715d5b` normalizer counted all scheduled known production hours. Commit `6b18440ca006bbd361f3ae69a3bfe5cd7c41482e` changed both missing-hours and summed-hours predicates to exclude completed cards while retiring aggregate carry. This conflated outstanding-work authority with assigned-date capacity consumption. Destination preview acquired the same completed/legacy exclusion. No database repair is needed.

## Planning ledger update

Completed plus outstanding scheduled production allocations consume capacity on their assigned production date exactly once. Completion, partial completion and same-date reopen preserve consumed capacity; moving outstanding allocations transfers only their hours. Legacy-assumed and explicitly completed historical bookings retain saved hours. Unknown completed hours remain unknown. Outstanding/Needs Attention semantics and retired aggregate carry remain accepted v1.1.0 behavior. Delivery/pickup entries consume no manufacturing capacity. Staff, Away, closure and exception resolution is unchanged. No historical recalculation, actual customer edit, Crown Isle correction, DG06 investigation, Test/VER-01 change or architectural redesign.

## Read-only diagnostic evidence

Commercial Apps `lwhrhnfnuutpisfpkadb`, public production data. Snapshot on December 12; dates are Vancouver production dates. Source records are unchanged.

| Date | Effective staff capacity | Completed | Outstanding | Total consumed | Free | Overload |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Dec 7 | 12.00 | 8.25 | 0.00 | 8.25 | 3.75 | 0.00 |
| Dec 8 | 9.50 | 9.50 | 0.00 | 9.50 | 0.00 | 0.00 |
| Dec 9 | 13.50 | 15.00 | 0.00 | 15.00 | 0.00 | 1.50 |
| Dec 10 | 9.50 | 9.50 | 0.00 | 9.50 | 0.00 | 0.00 |
| Dec 11 | 15.50 | 5.50 | 6.75 | 12.25 | 3.25 | 0.00 |

Authenticated pre-fix Production Board showed zero consumed on Dec 7–10 and only 6.75h on Dec 11, matching the defective predicate. Existing query deduplicates booking IDs before normalization; sibling metadata totals are not added to allocation hours. Partial completion is represented as separate allocation rows, not an original total plus child allocations.

## Targeted verification

- `node scripts/verify-completed-capacity.mjs`: complete/partial/reopen/move, explicit/legacy history, missing completed hours, unscheduled rows, effective capacity/closure/unknown, Calendar fulfillment merge, week/day consistency, and all five observed date totals. Reuses allocation accounting and consolidated-production tests; retired carry remains neutral and completed work remains outside outstanding queue.
- Mocked destination-preview runtime verifies completed, legacy and outstanding production are counted once, fulfillment excluded and overload reported.
- `npm run verify:capacity-contract`, `npx tsc --noEmit`, scoped ESLint and production webpack build with unreachable loopback placeholder configuration; `git diff --check`.
- Unchanged v1.1.0 mutation, SQL, concurrency, atomic-save, labels/work-orders and physical-phone acceptance reused. No full acceptance rerun or production mutation test.

The first ad-hoc allocation-test invocation used the wrong emitted path; corrected to the compiler's nested output path and passed. Initial diagnostic SQL against Personal Apps was rejected by automatic review because the target was unverified; it did not run. Release evidence identified Commercial Apps as production and the appropriately targeted aggregate read succeeded. No approval bypass or permission/configuration change. Terminal push dry run failed for unavailable Git credentials; connected GitHub publishing used instead.

## Release register

Application-only v1.1.1. Restore two normalizer predicates, remove two destination-completion filters, update version constant, add focused tests and update architecture chapters 05/06. No dependencies, schema, migrations, grants, settings or customer data changed.

Pre-release production booking count 416; content fingerprint `afe2ba3c1470d81f2f3e5234d1d16ca1` (ordered JSON row hash). Production deployment and post-release verification will be appended after observing them; this section does not claim a release before it occurs.

Starting usage allowances unavailable to tools. Prior run's last owner-supplied 100% five-hour / 34% weekly / 0 credits are historical, not this run's starting allowance. Ending allowances and exact consumption likewise must not be estimated.
