# DoorGo — Planning and product decisions

## v1.1.4 maintenance investigation — December 15, 2026

Investigation only, against Production main `9ec1ef5` / runtime `003f51a` and Stable Test `159690a` / runtime `49cade4`, both existing deployments READY. [Complete investigation](v114-maintenance-investigation.md) contains actual read-only Blue Moon findings, source/effective-SQL evidence, uncertainties, proposed recovery, owner decisions and regression matrix. [Documentation checkpoint register](../releases/README.md#v114-maintenance-investigation--december-15-2026).

Confirmed: linked Calendar production creation omits the modeled-hour payload required by the effective Job writer; its generic catch mislabels failures as permissions/fulfillment. Search options omit hours. Existing SO renumber conflict protection cannot distinguish a legitimate earlier standalone booking from another conflicting relationship. Combine is offered without positive source hours/another eligible receiver. Source identifies pending-state Job Actions removal, selected/dirty permission-label contrast, shared sizing layout contributors and sales guidance mixed into manufacturing output.

Blue Moon DG-000045 / SO1738655 remains untouched, revision 8: calculated 1h, adjustment -1h, effective 0h, no Shop Date, explicitly linked unmanaged undated booking and no plan. December22 unscheduling and old standalone history remain audited. No committed-null hour transition was found. Exact prior positive Job-editor save failure and historical blank display remain unconfirmed; current permissions do not justify permission changes. Recovery requires separately approved desired hours/date and a tested model-aware transaction. No delete/recreate or bulk correction.

M09 reference sequence reproduced: DD Fit to RO retains 14½-inch sidelights and cuts the inactive slab 1 5/16 inches when RO becomes107. Existing tests expressly preserve that authority. Owner-proposed glass-first precedence, fixed/custom panel constraints, equal-width rounding and optional inch-mark behavior remain decisions, **not approved requirements**. No arithmetic defect established and no formulas changed. M06 unified documents remains a proposed enhancement using existing generators and saved-revision authority.

Recommendation only: prioritize M03/M07/M01 integrity package; independently approve M09 policy and keep M06 separate. M02/M08/M04/M05 can be bounded presentation corrections after authorization. M03 likely requires a narrow function/trigger migration; exact M07 migration scope depends on the chosen scheduling transaction. No implementation, migration, data correction, permission/auth change or deployment authorized/performed. Production/Stable Test, accepted layouts, allocation/capacity rules, acceptance/recovery checkpoints and unfinished catalogue investigation remain preserved. Physical printing/scanning remains outstanding. Stop at documentation preservation.

## v1.1.2 — December 12, 2026

Owner accepted isolated checkpoint 064e6f17289bf0474b7044952eebedc3be327765 and explicitly authorized controlled Production release. This entry updates the v1.1.1 continuity recorded in R05-DG-Planning; older planning/source ledgers remain historical evidence.

- Combine reverses Split or reopened Partial Complete by moving every source hour into another outstanding allocation of the same job. Sole receiver is implicit; multiple receivers require selection. Completed production never receives transferred hours.
- Effective Shop Hours, calculated hours and signed adjustment remain unchanged. Completed history and linked Pickup/Delivery remain protected. Receiver identity/date/order remain; source soft-retirement is audited.
- Capacity confirmation shows original/resulting allocation and date load. Same-day changes cancel; undated work has no dated load. Warnings remain advisory. No automatic scheduling.
- Started is overall job state; completion belongs to individual allocations. Started may be cleared only when no completed production remains. Reopen never clears Started or combines allocations.
- Owner confirmed all linked production allocations, including the last one, are protected from Delete. Whole-plan removal remains deferred. Standalone booking deletion remains separate.
- No expanded card/action-button redesign, bulk recalculation or automatic historical correction.
- Physical phone usability remains post-release owner acceptance; it is not verified by desktop/browser testing.

Release execution and observed hosted status: [v1.1.2 register](../releases/2026-12-12-v112-allocation-reversibility.md). Compatible recovery: [retained-schema recovery](../releases/2026-12-12-v112-production-recovery.md).

### Release outcome

v1.1.2 released and read-only production smoke verified December12. Runtime0c6c443; READY Production deployment dpl_47ppbmnR12xPTXE1HXy1bnyibKia is current at the canonical URL. Only the approved two-RPC migration20261212235054 applied. All47 DoorGo table counts/content hashes preserved; no customer, calculation, adjustment, allocation-history or fulfillment changes. Whole-plan removal/card redesign remain deferred. Next owner item: physical phone usability. No further development or release action is implied by this record.


## Overnight interface standardization

Owner authorized autonomous reversible presentation development, isolated Preview only. Package1 adopts Calendar palette/density, central SVG vocabulary, labelled compact buttons, stacked menus, search-first booking creation and grouped allocation actions. Existing protections/calculations/search semantics remain. Desktop labels remain visible; mobile uses the same vocabulary. Significant choices and alternatives are in docs/design/INTERFACE-STANDARD.md. No Production release, real-record changes, stable-Test change, auth/permission change, whole-plan removal or future-area development.

Package2: adopt a single Job header surface with bordered white editable fields rather than multiple grey boxes; keep meaningful status/highlight surfaces. Existing menu actions and confirmations remain, with consistent spacing/icons. Admin gets the same compact forms/tabs, with no settings or authority change. Print layout/measurement geometry are excluded from common screen-control styling.

- Overnight browser review: keep descriptive copy-separation wording and explicit quantity labels. Stack compact booking metadata labels above values; make Job date controls match editable inputs. Reuse the same search hook in Note editing with job lookup first. Group rather than expand production actions. All choices reversible and awaiting owner visual acceptance.

### December 13 - owner-review handoff recovered

Interface development remains at `5181719`; latest isolated acceptance `0cbb28c` confirmed READY. Final consolidated visual report and explicit completed/partial coverage and owner checklist: [interface handoff](../releases/interface-standardization-handoff/HANDOFF.md). No new design decisions or feature development. Existing retained-results/200ms search behavior confirmed, without claiming a backend speed improvement. Owner visual/physical-device and designated isolated workflow acceptance remains outstanding. Production release hold and stable-Test/customer-data protections remain unchanged.

### R06 second interface pass - revised candidate ready for review

Supersedes the ui.1 owner-review handoff for interface acceptance only. Reconciled R06 against ab708ce and preserved both original candidates under recovery/interface-pre-r06 and recovery/interface-acceptance-pre-r06. Implemented the approved [R06 package](../releases/r06-interface/APPROVED-PACKAGE.md) and [design addendum](../design/R06-OWNER-ADDENDUM.md). Permanent desktop header compacted without collapse; accepted phone selector retained. Phone Job content now scrolls with Save/header accessible. Numeric drafts preserve emptiness and legitimate zero; blank Staff commit is rejected. Started display hides on all-completed jobs without editing history. Label preview workspace enlarged; physical template unchanged. Production Board and glass catalogue deferred. Revised v1.1.2-ui.2 is READY in isolated Preview, with [visual report and owner checklist](../releases/r06-interface/HANDOFF.md). Production/stable Test/customer holds unchanged; no release authorization implied.


## v1.1.2-ui.3 — final acceptance corrections (December 13, 2026)

Continues accepted ui.2 development 36c6ffb / acceptance bc02457. Recovery branches recovery/interface-ui2-accepted and recovery/interface-ui2-acceptance preserve those exact candidates. Production release remains held; stable Test and customer records are preserved.

Admin sections share explicit Save styling, purple modified-field treatment and saved-value comparison. Returning to the saved value removes the highlight. Section, record and application navigation use Save and continue / Discard changes / Cancel. Existing native and server validation gate saving; failed saves preserve drafts, successful saves establish a clean baseline. Browser close/reload retains the native unsaved warning. Existing password clearing behavior remains for credential security; permissions and server actions remain authoritative.

Job aggregate validation uses the existing canonical header/door validators before requesting hours review or additional dates. Errors identify the line and named fields, offer direct line selection and focus the first invalid field. Current unapplied door edits are preserved. Completed-job recalculation/allocation architecture remains unchanged; owner-tested DG-000010 continuity is reused. Calendar completed-production details no longer show the persistent reopen instruction; action protections remain unchanged.

Verification: targeted canonical diagnostic tests, TypeScript, scoped lint, production build, synthetic hosted Admin navigation/save-failure and job validation interaction checks. No real customer or account mutations, migrations, Production or stable Test deployment occurred. Owner acceptance of authenticated persistence, physical-device usability and final release authorization remain outstanding. Final runtime and verification details are in ui3-corrections.md.

Final ui.3 runtime: efc1377, Preview READY at https://doorgo-new-i7vqsbqyy-bigbthebuilder-hues-projects.vercel.app . See [correction report](../releases/ui3-corrections.md) for targeted evidence and outstanding owner acceptance. Production hold remains.


## v1.1.3 controlled Production release — December 13, 2026

Owner accepted ui.3 development 9f5b5e2 / acceptance cb58cea, including Admin/Calendar corrections, layouts and additional production scheduling. TEST Failed Adoption remains a deliberate synthetic-data exception: correction behavior unconfirmed, no application regression established; no further investigation performed.

Release uses the development tree with normal Production Supabase/Auth/email integration (byte-identical to v1.1.2 for these adapters), normal DoorGo/PWA identity and v1.1.3 version. Acceptance branch isolation overrides are excluded. Development-only public/interface-review bundle is removed from the Production release; accepted implementation/layouts are unchanged.

Recovery: recovery/v113-production-v112 preserves main 9188574; immutable prior READY Production dpl_47ppbmnR12xPTXE1HXy1bnyibKia at 0c6c443 remains available. recovery/v113-accepted-ui3 preserves 9f5b5e2. Application recovery retains existing database definitions and all current data; no migration or data rollback is involved.

Completed candidate verification is reused. Release-specific checks cover version, clean integration boundaries, build/typecheck, current Production deployment and non-mutating live smoke. Physical printing/scanning remains outstanding. Final status: see docs/releases/v1.1.3-production.md.

Final v1.1.3 status: successfully released, READY / Production / Current at https://doorgo-new-app.vercel.app ; runtime 003f51a / dpl_9pVALF5hvpPXUfgqq2tNwhsURAvL. Targeted non-mutating smoke passed; stable Test unchanged. Protected authenticated workflows reuse accepted candidate evidence. Printing/scanning remains outstanding. The prior interface release hold is superseded only for this owner-authorized release. Full release evidence: docs/releases/v1.1.3-production.md.

## v1.1.4 controlled development authorized — December 15, 2026

Owner accepted investigation 5efd8ea and authorized sequential independently recoverable Packages A–D, including 4-13/16-inch stock jamb and the stated adjustable-glass sizing hierarchy. Production release and actual Blue Moon recovery remain held. Package A candidate and isolated tests are recorded in [development register](../releases/v114/DEVELOPMENT.md). No bulk adoption, customer corrections, catalogue implementation or auth/permission restructuring. Further manufacturing decisions remain bounded to examples for owner review; they do not block A/B. Preserve unfinished catalogue documentation in the original worktree and all existing branches.

Package A is preserved remotely at7ecbd0b with recovery/v114-package-a. Package B implements the authorized sizing layout, stable save controls, permission contrast, manufacturing-only Work Order guidance and nondefault4-13/16 stock jamb. Existing layout/functionality outside those corrections is retained. See v114/DEVELOPMENT for targeted tests and holds.

Package B remotely preserved at71cc7bd. Package C applies the approved glass-first committed-edit hierarchy and shared dimension formats. Equal-width grid, fixed stock/custom panel and explicit custom slab edge cases are isolated for owner review with concrete examples in v114-manufacturing-decisions.md. No new tolerance, unequal sidelights, allowance change, historical backfill or schema change. Existing saved geometry fixtures retain their outputs.

## 2026-12-15 — v1.1.4 Package D implementation

Authorized shared saved Job document workspace implemented after A–C checkpoints. Work Order/Labels share one authorized saved revision, retain independent previews/controls and selection state; both print paths reject stale revisions. Existing entry points/navigation retained. Physical printing, barcode scanning and native PDF viewer acceptance remain outstanding. No Production release authorization inferred. Actual Blue Moon recovery still requires separately confirmed hours/date and authorization; synthetic relationship rehearsal passed without customer changes.

## Future location setup and user administration

Deferred, low priority. Include this in the work to make DoorGo a clean application that can be configured for other locations.

- Allow administrators to set up a location with its own staff, company and location details, and Work Order email settings without relying on the current shop's records or hard-coded account values.
- Add Edit User to Users & Access for display name, company/location, and an optional Work Order delivery email. Use the login email when the delivery address is blank. Preserve the same user identity, permissions, job links, and history. Treat any location access change explicitly.
- Handle sign-in email changes separately from profile and delivery address edits. Verify the new login address while preserving the existing account and its history.
- Allow an administrator to select a verified Work Order sender appropriate to the location. Keep Resend credentials in server-side hosting settings.

## Future rollout for independent businesses — December 20, 2026

- Finish the core workflows needed for a new business to use DoorGo. Defer further Production Planning development until business workflows and requirements are understood. The existing Production Planning area should be hidden from normal users, including business administrators, and available only to explicitly authorized developer accounts. Enforce the same boundary on direct routes and server operations. Confirm the exact feature boundary during implementation so ordinary job intake and Calendar workflows remain usable.
- Build one reusable empty deployment template from the maintained DoorGo application. Each unrelated business starts with its own isolated database and tables, sign-in users, configuration, secrets and storage. Use a separate Supabase project per independent business for initial rollouts, with one maintained application and a repeatable deployment process. The internal blank pilot may use an isolated schema in the existing Test project after isolation verification. Hosting ownership can be decided per business. Revisit shared tables if the work of onboarding or maintaining separate projects warrants it. Do not seed customer jobs, bookings, staff accounts or credentials from the current business. Seed only generic defaults and required reference data.
- Make onboarding repeatable from the same maintained codebase. Apply versioned schema migrations, create or invite the first business administrator, configure business identity and supported local settings, and smoke-test access, Jobs, Calendar and document output. The provisioning process should accept business-specific settings without source edits or a permanent code fork for each new business or branch.
- Prove the process with a clean pilot environment before onboarding an unrelated business. Verify that one business cannot reach another business's data, sign-in accounts, files or email settings. Keep the existing DoorGo installation separate from the pilot. Implementation and provisioning are future work.

### Admin-led setup and shared production releases

- The template must open as a usable, operationally empty DoorGo installation. Provisioning prepares the isolated environment, required generic reference data and first-admin access. The business administrator enters their own operational data using DoorGo screens.
- Once the empty version is ready, write an administrator setup guide and validate it by configuring a clean pilot from scratch. Cover company and location details, user accounts and access, production workers and capacity, working days and closures, Shop Time rates and task durations, salespeople, and applicable Work Order settings. Distinguish required setup from optional settings and identify which steps are handled by provisioning. If a required operational setting cannot be entered through the app, record the gap as part of rollout readiness.
- Target one maintained production application version and release stream for all businesses, including the existing shop. Each installation retains its separate data and configuration. Release the same reviewed application build and versioned migrations to each installation through a repeatable process. Bring the current shop onto that release process while preserving its records, users and settings. A shared application version does not require a shared database or business-specific code forks.

## Door Intake — revised next-door defaults

- Start Door Intake in its normal default state when opening a new order or reopening an existing order. Existing saved lines do not initialize the new-door input area.
- Within the open intake session, after adding a door, use the previous added door's choices for the next door. Carry forward all compatible door choices, including jamb width, width, swing, style, hinges, height, construction and sill. Do not reapply defaults to those choices on Add Door or Add Door & Next.
- Keep editing an existing saved line separate from entering a new line. Respect compatibility when the user explicitly changes Interior/Exterior or configuration. Verify custom measurements and keep Duplicate previous available for an intentional exact repeat. For ordinary next-door entry, clear Door IDs and notes, and reset quantity to 1. An intentional Copy or Duplicate keeps the source Door IDs, quantity and notes.
