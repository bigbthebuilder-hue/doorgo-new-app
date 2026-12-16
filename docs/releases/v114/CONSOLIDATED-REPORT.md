# DoorGo v1.1.4 consolidated development report

Date: December 15, 2026 (America/Dawson_Creek). Candidate: **v1.1.4-rc.1**, ready for isolated owner acceptance. **Production release hold remains.** This is development verification, not owner acceptance or Production authorization.

## Candidate and recovery checkpoints

| Scope | Verified remote checkpoint | Status |
| --- | --- | --- |
| Authoritative maintenance investigation | 5efd8ea | Reused, not restarted |
| A — operational integrity | 7ecbd0b0f820c432918453e249cda633adc5d31a | Independently preserved |
| B — interface/document maintenance | 71cc7bd57c363b803967c59b5aa170568a5571d2 | Independently preserved |
| C — shared dimensions/manufacturing hierarchy | 7fc7231582f96300f88d59cf802ee950302e40eb | Independently preserved; policy edge cases isolated |
| D — shared saved Job documents | dea79cc1e89163004f65b496c522ace3d2e145a7 | Verified application candidate |
| Isolated acceptance integration | 39f53d21dabf966256434a35bfabfb818084cfce | Ready Preview |
| Prior accepted isolated candidate | cb58cea26bcba7ff5fb59ace4962f8045bacb6b1 | Retained by recovery/v114-acceptance-before |

Development branch: `feature/v114-maintenance`. Hosted acceptance branch: existing `feature/dg110-hosted-acceptance`. Recovery branches include `recovery/v114-package-a`, `recovery/v114-package-c`, `recovery/v114-package-d`; B remains reachable as an independent immutable commit. Remote trees were read back and matched against the complete local trees. No force push, main merge or Production deployment.

**Direct Preview:** https://doorgo-new-5jqqqjwmd-bigbthebuilder-hues-projects.vercel.app

Deployment: `dpl_3FBooUcmmMrJ1BnxuYpEifMs6Zbu`, **READY**, non-Production Preview in the existing DoorGo project. Vercel authentication remains enabled; normal DoorGo authentication also applies. This URL is the immutable deployment URL, not Stable Test.

## Preserved baselines and boundaries

| Environment | Preserved source/runtime | Verification |
| --- | --- | --- |
| Production | main9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73; runtime003f51a6a77b78079f9bea5dd0438086bcf8c730 | Canonical alias still dpl_9pVALF5hvpPXUfgqq2tNwhsURAvL |
| Stable Test | development/doorgo-test-environment159690a10a515a52af1f51c9a9a64a80ffd8e231; runtime49cade40a3bf7c5cf54c77d7c5368424d886920f | Existing alias still dpl_2Yhxu4fMUR9atVRGsgc7AR9FvnM3 |
| Acceptance data | dg_acceptance on isolated Test project pxklvpkngpyglrgiwmwy | Explicit schema/cookie routing, fail-closed project/mode guard |

Production and public Stable Test received no migrations or record writes. Forty-seven public Stable Test table count/content fingerprints matched before and after Package A; subsequent database operations remained scoped to dg_acceptance and rollback tests. Existing Test URL/PWA, credentials and customer records were not changed. No production calculations/allocation architecture, permissions structure, catalogue infrastructure, unrelated refactoring or Production Board redesign was introduced. Original unfinished catalogue documentation remains untouched in the original worktree.

## Completed implementation

### Package A — M01, M03, M07

Explicit standalone production booking association supports new or existing native Jobs when assigning an SO. The owner chooses retained scheduled versus calculated hours when different; equal totals skip an unnecessary hours decision. Booking identity, date, salesperson and history are preserved. Native duplicate, ambiguity, completed and existing-plan guards remain. Managed allocations are established atomically through the existing allocation authority, with bound retry receipts and no duplicate capacity consumption. Delivery/pickup synchronization remains separate.

Calendar now uses a model-aware Job scheduling contract. Search enriches selected Jobs with authoritative saved hours and revisions; unknown, zero and positive hours remain distinct. Direct editing uses the established production-hours review/confirmation. Typed failures replace misleading permission/fulfillment wording and entered values/retry identity survive failed operations. Escape within hours review does not dismiss the underlying booking form.

Combine is visible only when a positive mutable outstanding source has another eligible positive mutable outstanding receiver. Single, unknown, zero and no-receiver cases hide it. Server validation and completed-history/capacity protections remain authoritative.

Blank/positive/zero synthetic draft diagnostics verified blank blocking, retained positive input after failed transport/retry and explicit zero behavior. The obsolete Calendar update payload was confirmed and corrected. The exact historical incident-time blank-hours/positive-save symptoms were not proven against the actual customer record; no claim is made that synthetic results reconstruct every incident detail.

### Package B — M02, M04, M05, M08

Sizing controls are grouped and aligned, conditional custom axes sit with the applicable dimensions, RO pairs stay together, and Line Notes spans the editor width. Phone/tablet/desktop layouts preserve meaningful comparison highlighting. Job Actions stays in position while saving with interaction disabled; fixed Save controls and reserved status space prevent unnecessary footer movement. Selected Administration permissions retain readable dark text and established purple unsaved treatment. No permission assignment changes.

The shared Work Order projection removes Recommended RO width/height, Minimum no-cut RO and the exact smaller-nominal availability guidance. Sales editor guidance remains. Actual cuts, slab dimensions, frame lengths, glass specifications and genuine manufacturing warnings remain. Preview/download/print/Send use the same generation contracts.

Stock jamb4-13/16 inches is inserted in dimensional order. Interior4-9/16 and Exterior6-9/16 defaults remain. Persistence/reopening, normalization, frame calculations and document output were verified. No catalogue infrastructure or B migration.

### Package C — M09

Shared dimension entry accepts `107-13/16`, `107 13/16`, `107.8125` and the same forms with an inch suffix. Committed blur/Enter normalizes the value; incomplete drafts remain editable and a single permanent inch suffix is displayed. Job editor and Glass Calculator share reconciliation.

A new RO edit resizes genuinely adjustable glass before considering standard slab cuts, preserving specified slab dimensions. Direct glass edits derive RO. Fixed panels/custom slab sources remain fixed; incompatible cases produce a clear unsaved review condition. Existing allowable plain D/DD cuts and inactive/astragal-edge constraints remain. No manufacturing allowance or tolerance was changed. Reopening valid saved dimensions does not simulate a new deliberate edit; three pre-C synthetic historical geometry fixtures remained unchanged.

Unrepresentable equal-sixteenth Fit-to-RO edits are isolated behind review rather than silently introducing unequal sidelights, tolerance or custom slab trimming. The transient marker cannot be saved by the normal writer and blocks unresolved output. No schema column or historical recalculation.

The missing pdf-lib issue was missing local dependency installation. `npm ci` restored the already-declared dependency; no package/lockfile changes were required. Relevant geometry and PDF regressions now run successfully.

### Package D — M06

One saved Job document workspace provides Work Order and Labels selectors, shared authorized revision identity, retained Go to Job/Calendar navigation and existing entry points. Each output keeps independent preview/controls. Label selections and quantities persist across tab changes; identifiers/barcodes/overflow logic remain unchanged. Both explicit print paths recheck the saved revision and reject stale content. No automatic printing or sending.

## Verification evidence

| Area | Result and practical scope |
| --- | --- |
| A transaction/association | Hosted dg_acceptance rollback suites passed: both hours choices, equal totals, new/existing Job, identity/date/salesperson, exact/conflicting retry, stale save, atomic failure, ambiguous matches, balance |
| Scheduling | Positive, zero and unknown saved-hour paths passed; authoritative calculations retained on date-only scheduling |
| Concurrency/capacity | Concurrent synthetic requests produced one save and one stale rejection; no duplicate obligation. Local PGlite foundation/consolidated/reversibility plus new suites passed |
| A browser regressions | Eleven allocation/hour review cases at390/768/1365, six final-save regressions and new blank/positive/zero draft diagnostic passed |
| B browser regressions | Twenty sizing/glass/layout/contrast cases at390/768/1600 plus two measured footer-position cases at390/1600 passed; seven final-save cases reused with focused final CSS rerun |
| Jamb/output | Hosted rollback persistence/reopening test and local normalization/frame/output suites passed |
| C geometry/domain | Dimension, DD sizing, persistence, reconciliation, composition, diagram/result and non-glass suites passed; twenty topology/Fit reciprocal cases and three historical snapshots passed |
| C browser | Four new Job/Calculator hierarchy/format cases at390/1600 passed; fourteen geometry cases passed together, remaining stale status-label assertion corrected and focused rerun passed |
| Shared documents | Three responsive component cases at390/768/1600 passed: selection/quantity retention, navigation, independent controls, no auto print, mocked explicit print and stale-revision blocking |
| PDF | Full J3B saved-PDF suite passed: actual PDF generation/extraction, saved revision, preview/download/Send contract, manufacturing text and measured pagination |
| Labels | Existing18-sample identifier/encoding/quantity/overflow contract and reference tests passed; physical scanner not tested |
| Blue Moon topology | Separate synthetic old-deleted/new-unknown relationship recovery passed in rolled-back acceptance transaction; old booking unchanged, current identity retained, one confirmed capacity obligation |
| Static checks | TypeScript, scoped ESLint, production builds and whitespace passed. Two pre-existing DoorLineWorkspace hook warnings retained; not errors or new fixes |
| Acceptance integration | Routing rejection/schema/cookie test, TypeScript and full build passed; first scratch build failed on external node_modules symlink, corrected by local dependency directory before successful build |
| Hosted smoke | Vercel READY non-Production; login200 with acceptance banner, manifest200; unauthenticated Jobs redirects to login. Production/Stable Test aliases and remote branches unchanged |

Initial failures were addressed transparently: a SQL JSON-subtraction precedence error was found/corrected in isolated rehearsal; Combine fixture gained its eligibility projection; stale pre-R06 test labels/selectors and pre-released PDF permission/output/source-shape assumptions were reconciled. Existing same-origin PDF fetching remains explicitly permitted by the no-side-effects verifier; unrelated network actions remain prohibited. No unresolved test failure is counted as passed.

**Verification limits:** the local lightweight Chromium has no native PDF viewer. PDF fetch/blob and the iframe-ready component path were tested separately with a simulated load event; this does not prove a real browser PDF viewer or physical print dialog. Live cloud browser reached Vercel sign-in, so authenticated hosted end-to-end edits/native viewer checks remain owner acceptance. No passwords or protections were changed to bypass this. Send provider remains deliberately disabled in isolated acceptance; local common PDF/Send revision contracts passed. No physical printing, barcode scanning or shop manufacture is reported passed.

A new synthetic concurrency Job DG-000022 is retained in dg_acceptance as diagnostic evidence; its raw fixture is not a complete owner document fixture. Other listed SQL rehearsal cases rolled back. Use clearly synthetic records for owner checks.

## Remaining manufacturing decisions

| Case | Candidate behavior | Owner decision |
| --- | --- | --- |
| SDDS standard fiberglass, DS347-3/4, T-bar2-1/4, side glass14-1/2 each | RO108-5/16; committing RO107-13/16 yields equal14-1/4 glass, actual slabs35-3/4 retained | Verify exact representable result |
| Same assembly RO107, Fit to RO | Equal inverse falls between allowed sixteenths; clear review, no unequal glass/tolerance invented | Choose representable RO107-1/16 with13-7/8 glass or RO106-15/16 with13-13/16 glass; any deliberate slab adjustment/different rule requires explicit decision |
| Fixed stock panels11-3/4 or13-3/4 | Stock widths retained; incompatible assembly reviewed; existing eligible cuts preserved | Any extra product-specific adjustment remains unapproved |
| Explicit custom panel/slab dimensions | Never silently resized/trimmed; adjustable glass can absorb representable edits | Whether future explicit resize/trim command is wanted; not implemented |
| No adjustable glass | Existing permitted Fit-to-RO/cut rules retained | No new allowance assumed |

Detailed examples remain in `docs/planning/v114-manufacturing-decisions.md`. These isolated decisions do not block A/B/D owner review.

## Migration and recovery provisions

Required eventual release migration: `supabase/migrations/20261216003905_v114_production_association.sql` (UTC-generated filename). It adds/replaces only `dg_save_native_job_association` and `dg_schedule_native_production` using existing tables. Authenticated-only execution, security-definer authority, empty search_path, bounded lock timeout. Applied only after schema remapping to dg_acceptance; isolated correction migration completed before passing rehearsals. No Production/public Test application yet.

No B/C/D migrations. No backfill, bulk adoption, historical recalculation or customer correction. Before eventual authorized release, review the narrow function diff and backup definitions, preserve current schema-compatible application recovery, apply released migration under controlled procedure and recheck concurrency/capacity. Adopted bookings remain on the already released allocation schema; do not remove allocation columns, restore stale data or deploy an incompatible old application. Existing before/after events and checkpoints preserve recovery evidence.

Actual Blue Moon SO1738655 remains in Needs Attention. Actual Job and both booking records/history are untouched. Separate authorization confirming intended Shop Hours and production date is required before any real recovery.

## Owner acceptance checklist

1. In synthetic acceptance data, associate standalone production with a new/existing Job: equal hours and differing hours, retained identity/date/salesperson, independent delivery/pickup, duplicate/ambiguity blocking.
2. Calendar selected saved hours: unknown/zero/positive, direct edit confirmation, date change, failed operation retains fields; Combine appears only with eligible receiver.
3. Desktop/tablet/phone sizing alignment, notes width, stable Job Actions/footer during save and Administration selected/dirty contrast.
4. New stock jamb4-13/16 save/reopen and expected frame/output. Work Order omits sales RO guidance while preserving actual cuts/glass/manufacturing warnings.
5. Job/Glass Calculator equivalent dimension formats, incomplete draft, blur/Enter reconciliation, RO-to-glass and glass-to-RO hierarchy; review the fixed/custom/equal-width examples above.
6. Work Order→Labels without editor return, retained selections/quantities, independent preview controls, correct saved revision, stale revision blocked, Go to Job/Calendar. Verify native PDF viewing/download on actual devices.
7. Physical Work Order/label printing, actual label dimensions/overflow and barcode scanner verification remain outstanding.

Development allowance consumed: no remaining-capacity or billing counter is exposed in this environment; exact allowance cannot be reported. Existing verification was reused where implementation remained unchanged. No additional development, Production release or actual customer repair is inferred from this report.

At eventual separately authorized release, synchronize Production and Stable Test and reconcile active branches under the DoorGo release standard, preserving acceptance/recovery checkpoints. Stop now for owner review.
