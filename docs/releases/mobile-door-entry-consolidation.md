# Mobile door entry and intelligent line consolidation

## Approved decisions — 2026-11-29

Baseline: `abd9ed1e0e1eb7695a91af53c676b01e89046719` (MC-01 production release verification). Work is preview-only. Production requires practical user acceptance and separate explicit release authorization.

- Phone presentation: portrait-first; browser/PWA orientation constraints respected without locking tablets. Replace persistent phone navigation with a branded permission-aware hamburger. Contextual headers show sales order/customer; compact expandable status/revision/count; side-by-side Door Input/Job Lines; compact save controls. Preserve tablet/desktop sidebar and both tablet orientations.
- Entry: preferred four-column phone grid; small Door ID; stable common field placement; prominent exterior Door Style. Preserve every supported field and comparison indicator. Keep complex glass interfaces and standalone calculator unrestricted. Secondary single selectors should not require extra expand/collapse steps.
- Keyboard: Enter/Done commits and validates single-line values, blurs and restores a useful viewport; never adds a line or submits a job. Multiline notes keep normal Enter behaviour.
- Consolidation on all devices: extend existing conservative manufacturing equivalence, including Door Style, genuine product codes/SKUs and machining/geometry metadata. Only confirmed per-door location identities are excluded. Preserve individual IDs, barcode semantics, quantity and entry sequence; use the same rules for Merge Equivalent. Support adding IDs with quantity increases, selecting identified copies on reductions, separating a copy for correction and editing whole lines.
- Confirmation: one compact non-obstructing toast, ~3 seconds, replace rather than stack. Green new-line/distinct icon: “Bedroom 3 · New door added” / “New door added”. Blue merge/distinct icon: “Bedroom 3 · Qty 2 → 3” / “Existing line · Qty 2 → 3”. Persisted operations announce success only after server acknowledgement.
- Defaults: single→double defaults No Prep; single defaults restored on switching back; deliberate prep remains supported. Carry Door Style for either mode; clear next Door ID; reset jamb to applicable default and do not carry isolated custom rips. Make RIP entry immediate; sort all supported width/height choices numerically; compact Supply across devices.
- No manufacturing formula, Calendar, scheduling, permission or unrelated changes. No production data mutation. Investigate significant schema/compatibility risks before proceeding.

## Implementation and verification plan

Separate functional entry/consolidation and phone presentation into independently reviewable commits. Reuse current editor, save contracts, label/work-order generation and navigation authorization. Verify persistence and copy identity using synthetic jobs. Cover phone/tablet/desktop, keyboard, quantities, split/edit, output, equivalent/non-equivalent products, stale save/failure handling and MC-01 regressions. Capture requested phone views and prepare a preview in the existing Vercel project. Record actual results and remaining physical-device checks here before handoff.

## Current investigation

Product Code is the primary Code 128 label value; Door Slab SKU is the optional second barcode. Both remain product distinctions. Door ID and individual Door ID strings identify location/copy. Existing `individualDoorIds` reserves historical copy positions after quantity reduction, which must be preserved during consolidation/splitting. No schema change has been established as necessary.

## Release register

Status: decisions recorded before implementation; investigation/implementation pending. No production release authorized.

## Approval gate discovered during save-contract audit

The existing `JobHeaderForm.persistAggregateUnlocked` deliberately saves changed Door ID/Product Code/individual IDs first through `saveDoorLineLabelsAction` and then saves specifications/quantity through the revision-protected aggregate RPC. The effective individual-ID migration preserves existing label metadata during ordinary aggregate updates. This is appropriate for independent label edits but cannot make selected-copy removal/separation atomic: ID compaction can succeed while the later quantity/new-line save fails. A synthetic adapter that simply echoes submitted metadata does not prove the hosted two-operation transaction is safe.

Proposed backend extension for approval: an opt-in transaction wrapper delegates to the existing revision/permission-protected aggregate update and existing compare-and-set label update in one PostgreSQL transaction, returning the post-label aggregate only after both succeed. Preserve existing RPCs/callers, permissions, lock order, validation and scheduling semantics; do not introduce columns or bulk data changes. Prepare/test the migration locally before any separately authorized hosted application. No production migration is authorized by this preview task.

Status: HOLD for backend-contract approval before further implementation/preview. Decisions commit `5efc005`; draft functional commit `404e3a8`; phone presentation/tests are preserved as uncommitted work. Unit, existing preparation, sizing, work-order and synthetic persistence checks passed. TypeScript passed; lint has only two existing warnings. Browser execution is blocked by this environment's Chromium launch restriction; screenshots, production build, preview and physical acceptance remain pending. No hosted data/schema, main branch or deployment changes made.

## Atomic extension approval and local implementation

User approved preparation/local testing of the transactional extension on 2026-11-29. The proposed additive wrapper, application routing and rollback are implemented; see [database proposal](atomic-native-job-save.md). Disposable PostgreSQL tests passed, including rollback after aggregate/earlier label writes, access/business gates, stale revisions/labels and lost-response retry. Existing scalar/geometry/prep/document and adapter tests and TypeScript passed. Production build passed; lint has two unchanged warnings. Browser execution/screenshots are not claimed: this workspace cannot launch Chromium. The browser suite and screenshot cases are prepared for a capable runner.

Read-only backend discovery confirms Commercial apps has no development branches and there is no separate DoorGo preview project among the connected projects. A writable preview cannot safely use this new RPC on the production backend without a production migration, which is expressly unauthorized. Preview creation is held for an isolated backend; no branch/project, hosted schema, customer record or deployment was changed. Physical Android/iPhone keyboard, portrait/PWA and two independent authenticated sessions remain acceptance checks.
