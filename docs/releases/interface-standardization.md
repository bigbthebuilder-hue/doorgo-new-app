# Overnight interface standardization — development register

Baseline9188574/v1.1.2. Branch feature/interface-standardization. Owner unavailable: no questions, sign-in requests or waits for interaction. All work is a held interface candidate.

## Package1 — shared standard, Calendar/navigation foundation

Added shared semantic SVG registry and Button/ActionGroup/Field primitives. Calendar creation choices are stacked/icon-labelled; retained search appears before booking details and receives focus. Allocation controls are grouped under Schedule (including hours/calculation information) and Production Progress; linked Job/Documents remain separate groups. Sidebar/mobile use central icons, desktop label rail, consistent close/menu controls. No server action/RPC or domain-rule changes.

PASS TypeScript, scoped lint, shared-control SSR/semantic checks, whitespace. Existing mutation/retry/capacity evidence reused because the command construction and rules are unchanged. Component browser execution blocked: missing executable; official Playwright browser download returned403. Do not call that a test pass. Screenshots and live responsive checks remain pending a usable protected review surface.

Outstanding in order: finish Calendar sibling forms/toolbar details; Jobs header/footer/line controls; remaining operational/Admin presentation; synthetic review/screen captures; final build and isolated Preview. No Production/Test/actual record change. Usage counters unavailable; no estimates or purchases.

## Package2 — existing Jobs and operational/Admin presentation

Centralized Calendar item glyphs and date-toolbar icons. Staff Away and operational editor close controls use the shared vocabulary. Jobs list New/Open/menu actions, Job footer/Documents/Job Actions, line Edit/Duplicate/Merge controls use shared icons. Job header grey nesting is flattened with consistent editable/readonly fields; line cards and preview screen controls are compact. Admin tabs gain functional icons and inputs/tab spacing follow the standard. Geometry, field highlighting, status colours, print content, command/validation/permission paths unchanged.

PASS TypeScript, scoped lint(no errors; existing JobHeaderForm useMemo dependency warning), shared-control semantic verifier and whitespace. Browser/screenshots remain pending the isolated synthetic review. No claim of live responsive/physical verification yet. Remaining: build and inspect review fixtures; refine observed overflow; verify hosted acceptance if session/access permits; final build/checkpoints/handoff.

## Package3 — synthetic visual-review infrastructure

Added reproducible Vite review fixtures using the actual Calendar, allocation controls, Job editor, Jobs list, Glass Measure and Shop Time components, with existing local action adapters. Real320/390/768/1365px iframes exercise media queries without touching hosted records. No review link is added to operational navigation. Generated static bundle is checkpointed for a protected Preview and contains no service credentials or database client. This is component evidence, not real-save acceptance.

PASS fixture production bundle, TypeScript, review lint(no errors), full Next webpack production build and whitespace. Browser download remains blocked. Existing authenticated acceptance session was found and can be reused without owner interaction; deployment and responsive screenshot checks follow after preserving this package. Vite notes a large synthetic review bundle; it is development-only and not an application dependency change.

## Package4 — browser-reviewed presentation corrections

Protected Preview7201257 was Ready with the original acceptance guards. CUA measured six actual-component synthetic fixtures at320/390/768/1365px: all24 had document scroll width equal to viewport width. Inspected search-first creation with retained results, grouped allocation Schedule/Progress, disabled invalid Split Apply, expanded phone Job header and line cards. Found/fixed inherited metadata columns squeezing values. Standardized date controls and remaining toolbar/print/copy/Note/Production-navigation icons; Note editing search precedes Title. Review gallery now uses available columns for a consolidated view. No real record writes or physical-device verification. Final responsive screenshots follow this correction.

## Package5 — desktop header review correction

Desktop screenshot exposed legacy96px header tracks overlapping the standardized labelled fields. Replaced tracks with content-sized minimum48px rows, removed redundant field separators and aligned workspace overlay offset. Retained field positions and mobile collapse. Shared Back glyph and confirmation surface radius also adopted. Final screenshot/layout verification follows this patch; no changes to save/calculation data paths.

## Package6 — line-card density and existing Send control

Final full-size review found desktop line identifiers occupying four full-width rows and the existing Send entry retaining oversized styling. Group identifiers into four wide-desktop/two tablet columns without hiding any fields; standardize Send row/icon. Phone disclosure behavior, individual IDs, print contents, send gating/recipients and final-save handlers remain unchanged.

## December 13 - resumed owner-review handoff

Recovered clean development checkpoint `5181719` without implementation changes. Latest isolated acceptance Preview `0cbb28c` / `dpl_4QTAk2mPbP8LitGYVtfG5eHyaawM` confirmed READY through Vercel listing and deployment detail. Direct URL: https://doorgo-new-6prc1fq41-bigbthebuilder-hues-projects.vercel.app . Final synthetic screenshots and consolidated [visual report](interface-standardization-handoff/DoorGo_Interface_Visual_Report.pdf) / [handoff source](interface-standardization-handoff/HANDOFF.md) are preserved alongside original screenshots.

Captured desktop six-fixture gallery, full-size final Job identifiers, phone upper/lower and tablet upper panels, stacked booking choices and resolved lookup. Search-first focus observed; source confirms existing 200ms debounce, filtered retained results and stale-response suppression. No measured hosted latency improvement is claimed. Previous implementation verification reused, not repeated. Full-page narrow capture timed out; visible-panel screenshots used. Historical 24-width measurements predate final corrections and are not represented as a new final matrix.

Candidate ready for owner review, not release. Operational/Admin areas outside the six fixtures, real-device touch/keyboard behavior, isolated live save/selection workflows and print/output acceptance remain owner checks. No app/design changes, deployments, migrations, aliases, auth changes, stable-Test changes or customer-record writes in this handoff run. Production hold remains. Architecture chapters unchanged because only documentation/evidence changed.

## R06 second refinement pass - implementation checkpoint

Reconciled supplied R06 with newer repository handoff ab708ce. Preserved pre-pass branch recovery/interface-pre-r06 at ab708ce; original isolated runtime 0cbb28c retained. Current changes address booking-window dragging, numeric drafts, Started display, editor scroll ownership and compact controls/document workspace. No database migration, customer change, shared Auth/config change, Production release or stable-Test replacement authorized. This is an intermediate implementation checkpoint; final validation/Preview/report evidence follows before owner review.

## R06 completed - revised owner-review candidate

v1.1.2-ui.2. Implementation remotely preserved on development e070d4e9156ea5c176a67a87b46e0e997516f8e1 and isolated acceptance a5de206f6f89e4969f3608fbf72c0fefa88a812b. Final non-Production Preview dpl_Ga29PBHafVqaYTwJs4Qd1JhBWdD9 is READY: https://doorgo-new-iij8z77s8-bigbthebuilder-hues-projects.vercel.app . Documentation-only successors do not replace that runtime.

[Consolidated visual report](r06-interface/DoorGo_R06_Consolidated_Visual_Report.pdf) and [complete handoff/checklist](r06-interface/HANDOFF.md) record the bounded R06 changes, recovery refs, tests and practical limits. Desktop create/edit window drag, editor scroll containment, blank Staff drafts/explicit zero, Started display, compact sidebar/header/date/entry fields and dedicated label workspace implemented. Preserved accepted phone selector, domain calculations, print template and business rules. No desktop auto-collapse or deferred feature development.

PASS final TypeScript, scoped lint, production build, fixture bundle, whitespace, Calendar interaction/presentation and Started regressions, corrected obsolete Quick Add structural assertion, search/performance pending guards, shared-control semantics, label reference contract and acceptance boundary verifier. Local browser binary/download unavailable (403); no automated Playwright UI pass claimed. Protected browser review supplied 32 width checks plus four final Job rechecks at600px height, create/edit drag, retained lookup/selection, blank/zero drafts, pane scrolling/keyboard and 24-label readiness/Back checks. PDF rendered and inspected. Physical printer/scanner/device and authenticated synthetic persistence acceptance remain owner checks.

Production 0c6c443/dpl_47ppbmnR12xPTXE1HXy1bnyibKia and stable Test00683d8/dpl_BcQuAybqfknEWBPPrjytx2dGELFM remain READY. No migrations, shared Auth/settings changes, customer writes, real emails or physical print. Production release held. Usage unknown. Stop at owner review.


## v1.1.2-ui.3 — final acceptance corrections (December 13, 2026)

Continues accepted ui.2 development 36c6ffb / acceptance bc02457. Recovery branches recovery/interface-ui2-accepted and recovery/interface-ui2-acceptance preserve those exact candidates. Production release remains held; stable Test and customer records are preserved.

Admin sections share explicit Save styling, purple modified-field treatment and saved-value comparison. Returning to the saved value removes the highlight. Section, record and application navigation use Save and continue / Discard changes / Cancel. Existing native and server validation gate saving; failed saves preserve drafts, successful saves establish a clean baseline. Browser close/reload retains the native unsaved warning. Existing password clearing behavior remains for credential security; permissions and server actions remain authoritative.

Job aggregate validation uses the existing canonical header/door validators before requesting hours review or additional dates. Errors identify the line and named fields, offer direct line selection and focus the first invalid field. Current unapplied door edits are preserved. Completed-job recalculation/allocation architecture remains unchanged; owner-tested DG-000010 continuity is reused. Calendar completed-production details no longer show the persistent reopen instruction; action protections remain unchanged.

Verification: targeted canonical diagnostic tests, TypeScript, scoped lint, production build, synthetic hosted Admin navigation/save-failure and job validation interaction checks. No real customer or account mutations, migrations, Production or stable Test deployment occurred. Owner acceptance of authenticated persistence, physical-device usability and final release authorization remain outstanding. Final runtime and verification details are in ui3-corrections.md.

Final ui.3 runtime: efc1377, Preview READY at https://doorgo-new-i7vqsbqyy-bigbthebuilder-hues-projects.vercel.app . See [correction report](ui3-corrections.md) for targeted evidence and outstanding owner acceptance. Production hold remains.


## v1.1.3 controlled Production release — December 13, 2026

Owner accepted ui.3 development 9f5b5e2 / acceptance cb58cea, including Admin/Calendar corrections, layouts and additional production scheduling. TEST Failed Adoption remains a deliberate synthetic-data exception: correction behavior unconfirmed, no application regression established; no further investigation performed.

Release uses the development tree with normal Production Supabase/Auth/email integration (byte-identical to v1.1.2 for these adapters), normal DoorGo/PWA identity and v1.1.3 version. Acceptance branch isolation overrides are excluded. Development-only public/interface-review bundle is removed from the Production release; accepted implementation/layouts are unchanged.

Recovery: recovery/v113-production-v112 preserves main 9188574; immutable prior READY Production dpl_47ppbmnR12xPTXE1HXy1bnyibKia at 0c6c443 remains available. recovery/v113-accepted-ui3 preserves 9f5b5e2. Application recovery retains existing database definitions and all current data; no migration or data rollback is involved.

Completed candidate verification is reused. Release-specific checks cover version, clean integration boundaries, build/typecheck, current Production deployment and non-mutating live smoke. Physical printing/scanning remains outstanding. Final status: see docs/releases/v1.1.3-production.md.

Final v1.1.3 status: successfully released, READY / Production / Current at https://doorgo-new-app.vercel.app ; runtime 003f51a / dpl_9pVALF5hvpPXUfgqq2tNwhsURAvL. Targeted non-mutating smoke passed; stable Test unchanged. Protected authenticated workflows reuse accepted candidate evidence. Printing/scanning remains outstanding. The prior interface release hold is superseded only for this owner-authorized release. Full release evidence: docs/releases/v1.1.3-production.md.


## Stable Test baseline v1.1.3 — December 13, 2026 (Vancouver)

Production verified READY / Current at runtime 003f51a, source main 9ec1ef5. Existing Test branch c31fa77 and immutable deployment dpl_BcQuAybqfknEWBPPrjytx2dGELFM were preserved; recovery/stable-test-before-v113 retains the branch. Existing Test URL and /doorgo-test PWA identity are retained. Test branch now uses current Production functionality with only its retained isolation, host/request/Auth/email guards, Test PWA and banner adapters. Application version is v1.1.3; no feature/layout change.

The separate pxklvpkngpyglrgiwmwy public schema required six already-released migrations: completed-resurrection guard, managed allocations, consolidated hours, bounded metadata read, optional reopen reason and v1.1.2 reversibility. Applied atomically as doorgo_stable_test_v113_released_allocation_package; exact source bundle under supabase/development/stable-v113-released-package.sql. Already-present price, renumbering, height rates and roster migrations were not replayed. No customer data copied.

All 43 original DoorGo table projections/counts were fingerprint-equal after migration. All 547 DoorGo columns/types/nullability match Production; selected migrated RPC definitions match byte-for-byte. Unrelated public functions and dg_acceptance fingerprint unchanged. Existing profiles/permission records retained. Only new synthetic verification job DG-000019 was created, edited, scheduled for 2027-01-12 and completed through real RPCs under the existing Test editor identity. Initial verification-payload mistakes rolled back, then the corrected canonical payload succeeded; no application patch was needed. Sequence gaps from failed creates are harmless. This is hosted SQL/RPC evidence, not browser credential or UI acceptance.

Passed: TypeScript, current build, scoped lint, original guard tests, actual local HTTP Test title/banner/PWA checks and actual email-factory no-send test. Production business/interface components compare unchanged; only Test integration adapters differ. Final deployment/browser/preservation status follows in stable-test-v113.md. Existing administrator login and hosted UI/document previews require a signed-in browser; no credential reset or Auth configuration change is authorized or performed. Development allowance counters are unavailable, so exact consumption cannot be reported.


## Administration reconciliation

The hosted browser sign-in succeeded with the existing administrator credentials. UI verification found that saved Test assignments existed but their derived legacy settings/users cache had never been expanded. The initial refresh was rejected by automatic approval review because preserving permissions was explicit. The owner then explicitly approved the five-account Test-only refresh. The exact released statement from 20261110142021_restructure_doorgo_permissions.sql was executed: SELECT public.dg_refresh_effective_module_grants(user_id, grants) FROM public.dg_permission_assignments. Saved assignments/profiles/passwords were not changed; effective rows expanded from 16 to 50 according to existing Production rules. No new permission rule or application feature was introduced. Capacity and exception RPCs subsequently succeeded; user-directory RPC returned all five Test profiles.

The browser also exposed a missing Test-only Auth metadata read exception for the already-existing owner account (5f64b154-3cbc-4e39-a2c1-140ec9e7388c). The guard now permits GET of that exact Test Auth user only; password PUT and all other writes for that identity remain denied. Guard regression covers GET acceptance, PUT rejection and unrelated-user denial. No credentials or shared Auth configuration changed.

Hosted UI checks: Test banner/version, retained administrator session, Jobs filtering/opening, completed DG-000019 display, Calendar allocation details (1h total / 1h completed / 0h outstanding), Shop Time, and saved work-order PDF readiness. The synthetic verification line initially used SQL-fixture dimensions; canonical nominal dimensions were corrected on that new record only, retaining completion. Saved revision 3 preview loaded and enabled Print; no print/send was executed. Original records in 42 tables (excluding the explicitly approved effective-permission cache and the new verification rows) remain fingerprint-equal. Final user-directory/deployment details follow below.

The old immutable deployment and recovery branch remain historical checkpoints. Do not downgrade the schema or use an old writer to edit newly adopted managed allocations. Recover with a schema-compatible application; existing data/schema remain authoritative.


## Final Ready baseline and verification

Stable URL retained: https://doorgo-test-bigbthebuilder-hues-projects.vercel.app . It resolves to READY non-Production deployment dpl_2Yhxu4fMUR9atVRGsgc7AR9FvnM3, runtime 49cade40a3bf7c5cf54c77d7c5368424d886920f, immutable URL https://doorgo-new-h4xba1udz-bigbthebuilder-hues-projects.vercel.app . Source tree e9d3a2f6b5137a143288f6c8443b4d9f79d09694 matches the remote branch. Documentation-only successors do not redeploy.

Existing administrator credentials and session work. Final hosted Administration displays all five accounts and the existing capacity, working-days, Shop Time and sales staff settings. Jobs/Calendar/Production Board load. New Test job DG-000019 was created, edited, scheduled and completed through real RPCs; its canonical dimensions were corrected only on that new synthetic record. A final browser edit/save persisted after reload at revision 4 with 1.00 total hours, 0.25 calculated and 0.75 adjustment, retaining one completed allocation. Allocation detail correctly showed 1h completed / 0h outstanding. Saved revision 3 PDF preview loaded and enabled Print before the final notes-only browser save; unchanged document-renderer verification is reused. No actual printing, scanner test or sending occurred.

Test PWA manifest remains /doorgo-test, DoorGo Test, standalone and the same icon URLs/theme. The application and persistent Test banner display v1.1.3. Source comparison confirms Production business/interface components and calculators unchanged; only documented Test guards/identity and external-send denial differ. Four new already-released RPC paths were added to the existing Test network allowlist.

Release checks passed: TypeScript, two successful current local production builds, focused ESLint, modified-source whitespace, Test identity/request/RPC/Auth guard regression including explicit owner GET-only read and PUT denial, actual local HTTP/PWA checks and email-provider denial before constructing Resend. Historical whitespace inside unchanged imported PDF/SQL evidence is not new source whitespace and was not rewritten. Earlier synthetic SQL payload validation failures rolled back; the corrected verification succeeded.

Production remains READY / Current at 003f51a / dpl_9pVALF5hvpPXUfgqq2tNwhsURAvL; main remains 9ec1ef5. No Production changes, customer-record copying or other-application changes. Isolated acceptance remains cb58cea; unrelated Test public functions and dg_acceptance fingerprint remain equal. Original 43 table projections were preserved after migrations; after synthetic verification, 42 tables excluding the explicitly approved effective-permission cache retain all original row fingerprints, filtering only the new verification rows. Profiles and saved assignments were separately rechecked unchanged after the refresh. Passwords were not read/reset or changed.

No implementation blocker remains. Retain original branch recovery/stable-test-before-v113 at c31fa77 and old deployment dpl_BcQuAybqfknEWBPPrjytx2dGELFM. Current v1.1.3 is the schema-compatible baseline for future development. Physical print/scanner and physical PWA reinstall checks are not claimed. Exact development allowance consumption cannot be reported: counters are unavailable. Observable build use was two successful local builds and two Vercel Preview builds; no additional environment or paid service was created.
