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


## Production release and final verification

Runtime/checkpoint **7d78b5f24a998376f2b44caf2fecbcbb5316a78f**, tree **853cf807fedbed00121cb0cb16e78c992225076a**, preserved remotely on `fix/v1.1.1-capacity-accounting` and fast-forwarded to `main` without force. Exact fetched tree matches the verified local implementation (local-equivalent commit bb6f174 retained under recovery/v111-local-equivalent). Terminal Git had no push credentials; GitHub connector published blobs/tree/commit and a leased nonforce main update. No automatic deployment appeared after the ref update; explicitly created the authorized deployment from that exact main SHA using the existing project Git connection and Production configuration.

Deployment **dpl_Hzg8Xa59kebKNP3HC5pgag8jeUKV**, **READY / Production / Current**. Canonical https://doorgo-new-app.vercel.app points to this deployment. Immutable https://doorgo-new-r61utlyv3-bigbthebuilder-hues-projects.vercel.app . Hosted build ready December 12 at 06:22 America/Vancouver. Existing authenticated session retained; visible version v1.1.1.

Live Calendar showed Dec 7 3.75 free, Dec 8 FULL, Dec 9 1.5 over, Dec 10 FULL, Dec 11 3.25 free. Live Production Board independently showed 8.25/12, 9.5/9.5, 15/13.5, 9.5/9.5, 12.25/15.5 hours. Week consumed 54.5/60h. Both agree with the read-only database aggregates above. Checks only navigated/read existing records: no Complete, Reopen, Save, Move, split or customer action executed. Post-smoke production booking count **416** and fingerprint **afe2ba3c1470d81f2f3e5234d1d16ca1** exactly match pre-release. New deployment error/fatal runtime log query returned no entries.

Final TypeScript, scoped ESLint, capacity-contract, focused regression runner, allocation/consolidated tests, production webpack build and whitespace checks passed. Broad retired-carry historical suite/full v1.1.0 acceptance not repeated; unchanged accepted functionality evidence reused. Stable Test 00683d8 and independent VER-01 d754d57 remain untouched. Ending usage allowances unavailable, as were starting counters; no consumption estimate.

No remaining blocker for this correction. Existing physical printer check remains a separate previously outstanding item. No database/schema/data/configuration/authentication/permission change, rollback, Crown Isle correction, DG06 investigation or unrelated work. Stop after recording this verification.
