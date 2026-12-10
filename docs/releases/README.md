# DoorGo release register

- 2026-12-10 — DG-02 migration applied to isolated Personal Apps; protected Preview Ready. Authenticated synthetic Save/reopen, linked-record preservation, conflicts, stale-session rejection and late-failure atomic rollback passed. Simultaneous browser-session contention remains manual acceptance. Production and established Test alias unchanged. [Hosted evidence and remaining acceptance](dg02-sales-order-renumbering.md#hosted-acceptance--december-10-2026). No production release authorized.

- 2026-12-08 — DG-02 guarded header Sales Order renumbering prepared on independent production-based branch. Synthetic local database/adapter checks, TypeScript and production build passed; hosted migration, Preview acceptance and production release remain pending. [Implementation record](dg02-sales-order-renumbering.md).

This register links release-specific evidence; source and deployment records establish actual hosted state.

| Release | Application baseline / source | Status / evidence |
| --- | --- | --- |
| Approved visual refinement | fb9db8b; documentation fb9813a | [Production verification](../visual-refinement/release-acceptance/STATUS.md) |
| MC-01 dedicated phone Calendar | fb9813a → 4d67262 (PR #10) | Deployed; runtime Ready / Production / Current verified. Physical phone/live-edit acceptance pending. [Release record](mc01-mobile-calendar.md) |

Earlier release evidence remains in the existing release documents; this register does not retroactively certify unverified historical deployments.

- 2026-12-07 — Optional selling price RELEASED independently from `d5b32a9` as `8c000d9`; verified Ready / Production / Current. Tested database protection installed in Commercial Apps; read-only production smoke checks passed and DoorGo Test preserved. Local/hosted/visual/physical acceptance confirmed by owner. [Production release record](optional-selling-price-production.md). Database protection is permanent across application rollback.
