# DoorGo release register

- 2026-12-11 — Controlled packages: residual Test reconciliation performed; DG-01/DG-03 held by old-client incompatibility after adoption, not a proven paid-branching requirement. VER-01 implemented independently on local production-based branch, TS/build/lint/whitespace passed; browser/PWA/deployed acceptance blocked or pending. DG-06 current production RPC and authenticated Calendar show 2027 capacity; owner closure pending. No hosted changes or release. [Evidence, checkpoints and precise remaining gates](2026-12-11-controlled-packages.md).

- 2026-12-10 — DG-02 Sales Order renumbering RELEASED independently from c25fa90 as 944f1b4. Reviewed migration applied to Commercial Apps with unchanged existing rows, permissions and selling-price protection. Ready / Production / Current verified; read-only smoke checks passed. Owner accepted independent browser-session stale-revision protection; exact simultaneous lock contention remains unverified. Existing Test deployment and actual Vectis/Crown Isle records preserved. [Production evidence and retained rollback](dg02-production.md).

- 2026-12-08 — DG-02 guarded header Sales Order renumbering prepared on independent production-based branch. Synthetic local database/adapter checks, TypeScript and production build passed; hosted migration, Preview acceptance and production release remain pending. [Implementation record](dg02-sales-order-renumbering.md).

This register links release-specific evidence; source and deployment records establish actual hosted state.

| Release | Application baseline / source | Status / evidence |
| --- | --- | --- |
| Approved visual refinement | fb9db8b; documentation fb9813a | [Production verification](../visual-refinement/release-acceptance/STATUS.md) |
| MC-01 dedicated phone Calendar | fb9813a → 4d67262 (PR #10) | Deployed; runtime Ready / Production / Current verified. Physical phone/live-edit acceptance pending. [Release record](mc01-mobile-calendar.md) |

Earlier release evidence remains in the existing release documents; this register does not retroactively certify unverified historical deployments.

- 2026-12-07 — Optional selling price RELEASED independently from `d5b32a9` as `8c000d9`; verified Ready / Production / Current. Tested database protection installed in Commercial Apps; read-only production smoke checks passed and DoorGo Test preserved. Local/hosted/visual/physical acceptance confirmed by owner. [Production release record](optional-selling-price-production.md). Database protection is permanent across application rollback.

- 2026-12-10 — DG-04/05 Shop Time independent candidate from eb151dc: configurable 8-foot allowance and verified reuse of existing slab-only/MTM rates. Local checks passed; protected hosted acceptance only; no production release. [Scope and evidence](dg04-dg05-shop-time.md).

- 2026-12-10 — DG-04/05 RELEASED independently from eb151dc as 4258f21. Reviewed compatible extension installed in Commercial Apps; all prior rates/records/security and Test environment preserved. New height default 5 minutes verified read-only. Ready / Production / Current and smoke checks passed. [Production evidence and rollback](dg04-dg05-production.md).

- 2026-12-11 R03 — DG-06 owner-closed; VER remotely checkpointed and protected Preview READY, authenticated acceptance pending sign-in. Local DG schema-isolation probe passed; hosted isolation/rollback gate remains. [Evidence](2026-12-11-controlled-packages.md).

- R03 continuation — corrected rc.4 desktop version placement verified after owner sign-in. Full synthetic predecessor/candidate schema coexistence probe passed locally. Owner phone/Preview-PWA, hosted isolation and compatible fallback remain pending.

### Owner acceptance — physical phone, December 11
Owner clarified that the supplied narrow-layout screenshot was taken from the phone session and captured via desktop. Owner then explicitly confirmed that the menu opens/closes and “it all works well.” Physical-phone version readability and hamburger-menu behavior for v1.0.0-rc.4 are therefore PASSED by owner acceptance. This supersedes the earlier phone-pending status and the initial interpretation of the screenshot as desktop-only evidence. Installed-Preview-PWA mode was not separately confirmed; retain that one acceptance item as UNVERIFIED. Desktop verification remains passed. DG-06 remains owner-closed. DG hosted isolation/routing and compatible retained-schema rollback remain unverified; no DG hosted migration/write or production release is authorized by this acceptance.

Documentation-only update: no runtime, database, deployment, account, customer-record or other-app change. Prior checks reused; whitespace checked for these records. Usage allowance/credit counters unavailable; no purchased credits or new Preview build.
