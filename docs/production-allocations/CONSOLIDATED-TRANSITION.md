# Consolidated production architecture — transition gate

2026-12-10. Production baseline 9609f68; preserved candidate edf05aa. The approved design supersedes the earlier discrepancy-pool and Actual Carry acknowledgement design. The existing candidate remains unreleased, with Git deployment disabled.

## Approved target

Calculated hours + signed adjustment = effective total. Users enter desired totals. Calculated hours retain the existing shared calculator and quarter-hour rounding; adjustments survive later line recalculation. No new absolute override mode. Completed + identifiable outstanding hours must equal the effective total in an established plan. One shared confirmed atomic operation must adjust Jobs/Calendar/Planning, choosing the latest outstanding date by default and allowing explicit alternatives/reductions. Completed history is not silently changed. Actual Carry and checkpoint entry retire as workload/workflows; historical rows remain.

## Read-only verification

Commercial apps lwhrhnfnuutpisfpkadb: one confirmed and two superseded checkpoint observations, all July 13, all zero hours. Personal app files pxklvpkngpyglrgiwmwy: zero checkpoint rows. These observations are not remaining workload and must not be added into allocation sums.

Production access currently bundles Calendar Use, Jobs Use, Production Use and Checkpoint Use in both application validation and administration. Active production grants are paired with checkpoint grants; no mismatched active users were found by aggregate read-only query. Retirement must update validation/UI/SQL consistently without accidentally changing effective access. No permission data was modified.

Active nonarchived job source counts: 154 Estimated, 26 Manual, two Estimate incomplete, six missing source/total. Existing Manual records do not store the original calculated estimate/rate revision with the override. Current rate history exists, but a later general Job update timestamp is not proof of which estimate the manual author saw. Ambiguous conversion must require review, preserving saved effective totals and schedules. No bulk recalculation/conversion has occurred.

## Material transition decision outstanding

The existing completed-hours protection treats past-dated work as complete even without completed_at. Three active visible production records before December 10 lack explicit completion:

| Reference | Date | Hours |
| --- | --- | ---: |
| DG-000053 | 2026-10-10 | 5 |
| Unlinked production item | 2026-12-09 | 3 |
| DG-000061 | 2026-12-09 | 4.5 |

An allocation-only interpretation would count these as 12.5 outstanding hours; preserving implicit completion excludes them from outstanding work. Neither choice can be inferred from zero Actual Carry. These are not the Crown Isle recovery target. Owner decision requested: retain historical assumed-complete treatment until explicit reopen (new allocations explicitly completed), or review legacy records individually before classifying them. No record correction is authorized/performed. Do not choose a conversion rule silently or build a new reconciliation workspace.

## Independent work completed

production-hours.ts provides pure proposal arithmetic, reusing allocationSummary for identity/hours validation. It calculates signed adjustments, proposes a balanced latest-item change, supports explicit alternative and multi-item reductions, protects completed rows and requires additional scheduling where no outstanding row exists. It does not persist, authorize, confirm or supply capacity previews; it is not yet wired into application saves.

Targeted production-hours tests and corrected existing completion-contract tests pass. Completion fixtures now supply the existing Calendar/Jobs/Checkpoint dependencies when testing Production Use. TypeScript verification is recorded in the run report. No full build repeated because only an unconnected arithmetic module, tests and documents changed. No hosted writes, deployments or environment changes occurred.

## Remaining implementation — not claimed complete

Resolve legacy completion transition; implement storage/provenance and conservative legacy conversion; integrate confirmed atomic save/allocation adjustments, M/Hr presentation and capacity previews; enforce balanced plans; remove candidate carry acknowledgements and live aggregate accounting; retire checkpoint UI/mutation paths while retaining history; adapt outstanding carry-forward to allocation moves. Reuse split/move/partial/reopen/start/Undo, DG02 and price contracts and synthetic Crown Isle recovery from edf05aa. Re-test those integration points locally before any hosted authorization. Current migration remains the older candidate and must NOT be applied as the consolidated package.
