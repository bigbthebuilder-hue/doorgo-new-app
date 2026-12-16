# DoorGo shared interface standard — overnight candidate

Baseline: v1.1.2 /9188574. Production is held. Calendar supplies the palette, compact density and clear borders. These are reversible presentation decisions for owner review, not changes to domain rules.

- Shared components: `components/ui/Icon.tsx` owns semantic icons; `Controls.tsx` provides labelled Button, disclosure ActionGroup and Field. Icons are decorative SVGs; accessible names live on controls. Never use an icon alone for a destructive or unfamiliar action.
- Controls: 34px desktop baseline, 44px phone target; 6px radius, 6px inter-control gap. Primary blue means the main submit/save; neutral means navigation/secondary; restrained red means destructive. Disabled and readonly remain visibly distinct. Focus has a blue outline; text stays readable at phone sizes.
- Menus: vertically stacked, text + icon, labelled nested disclosure groups. Calendar groups are Schedule (hours/date/split/combine + calculation information), Production Progress, Open Job, Documents. Open/closed disclosure state changes no booking data. Operation forms replace their menus and retain existing validation/revision/idempotency/capacity handling.
- Booking creation: one full-width row per type. Find job / Sales Order comes first and receives focus; name/order become readonly when a linked job is selected. Existing retained-results search and its200ms debounce are reused; no backend query, scheduling or selection rule changes.
- Navigation: retain the permanent sidebar, expose text with icons on desktop, retain mobile dialog with the same icon registry. Do not add future Planning/Documents/Deliveries/Help destinations.
- Styles: `app/interface-standard.css` loads after existing globals. Override only presentation classes; leave door comparison/highlight, geometry, measurement and status colours authoritative. Print-specific document geometry is outside the standard.

Review alternatives: kept the established palette and restrained borders instead of decorative cards; used collapsible groups instead of a permanently expanded button grid; retained search semantics instead of changing server ordering/query rules. Desktop sidebar labels trade a little horizontal space for recognition. Physical-device usability remains unverified.

Package2 choices: flatten the Job header's nested grey surfaces into one surface with consistent white editable fields and muted readonly fields; keep every header field and footer action. Preserve per-line status/editing cues; add icons to Edit/Duplicate/Merge without changing copy/quantity semantics. Existing Documents/Job Actions menus retain their own open/close and save-before-output logic but use the shared spacing/rows. Apply compact forms/tabs in Admin without changing permission/configuration behavior. Work-order control styling changes only its screen toolbar, not document/page geometry. Specialized door-entry comparison and dimension rules remain untouched. Menu search uses existing retained results rather than new request caching.

Browser-review decisions: compact metadata stacks each label above its value so existing120px label columns cannot squeeze Sales Orders. Job date buttons share editable field surfaces while retaining the existing date-only/capacity picker. Phone Calendar arrows, Calendar Layers/Search/Documents, Note conversion choices, Glass/Work Order/Label print controls and Production window navigation reuse registry icons. Note editing now places optional Find job / Sales Order before Title. Quantity remains a labelled +/- control; copy separation keeps its established descriptive wording. Admin refresh uses the shared refresh icon. No command payload or domain calculator changed.

Desktop header correction: retained existing field positions but replaced96px equal-height tracks with content-sized tracks of at least48px. This adds enough height for labels and32px controls without nested grey boxes; no header fields are removed. Aligned workspace-overlay top offset with the revised three-row header. Phone collapse/scroll behavior remains intact.

Line-card density: show all four identifier fields in four columns on wide desktop and two on tablet, with supplementary details/diagrams spanning the card. Phone disclosures remain as established. Existing Send Work Order uses the same neutral menu row and centralized send glyph; no sending or recipient behavior changes.

## R06 second pass - December 13

R06 supplements the held candidate. Preserve the compact phone interior selector and permanent desktop header; automatic collapse is not approved. Desktop booking create/edit windows move using their header, with button exclusions and viewport clamping. Staff numeric fields keep string drafts, require explicit values on commit and preserve zero. Started presentation uses job-wide outstanding hours; persisted Started/completion/allocation history is unchanged. Door Labels uses persistent Back/Print actions and separate scrolling selection/preview with screen-only fit; physical label HTML is unchanged. Sidebar/header/date/input density is reduced while phone touch targets remain. Production Board redesign and glass catalogue stay deferred. Verification and owner review follow in the R06 release evidence.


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

## v1.1.4 maintenance candidate

Optional sizing uses stable grouped rows: actual dimensions remain with nominal axes, RO axes stay adjacent, and Line Notes spans the editor's available width. One group-level format hint supplements accessible field hints and visible errors. Preserve phone touch targets and comparison states. Job Actions stays present but temporarily disabled during saves; Save controls reserve their footprint and dirty status reserves space. Selected+dirty Admin segmented options explicitly set both purple background and readable dark foreground, with selection and focus still distinct. Work Order output contains manufacturing information; useful sales sizing guidance remains in the editor. Candidate verification is recorded in the v114 development register; no Production release implied.

Dimension controls accept equivalent decimal/fraction forms with an optional inch mark. Render the unit once; preserve raw incomplete drafts and normalize on a deliberate commit. An incompatible fixed-component or equal-width sizing condition is a visible review blocker, never a silent unequal size or tolerance. A valid subsequent edit clears that review state.

### v1.1.4 saved Job documents

Saved Job documents provide adjacent Work Order and Labels selectors with shared revision identity and retained Job/Calendar navigation. Each document retains its own preview and explicit controls; tab changes never print/send. Label preparation remains mounted after first use to retain selections/quantities. Stale saved revisions block printing and offer reload. Embedded document controls must remain usable on phone, tablet and desktop.
