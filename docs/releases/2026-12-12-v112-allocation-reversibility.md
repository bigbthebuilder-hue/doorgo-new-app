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
