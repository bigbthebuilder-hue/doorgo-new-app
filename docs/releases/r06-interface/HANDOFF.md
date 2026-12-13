# DoorGo R06 - second interface refinement pass

December 13, 2026 | v1.1.2-ui.2 | Ready for owner review; Production held.

## Reconciliation and recovery

R06 reported development 5181719 and isolated acceptance 0cbb28c. The recovered development branch had newer documentation-only handoff ab708ce; its implementation was still 5181719. Both histories were retained. Remote recovery branches: recovery/interface-pre-r06 at ab708cee796f10edc1fcf10099259181a070a231 and recovery/interface-acceptance-pre-r06 at 0cbb28ce1fb25113c3e02c383917306f469e7aaf. The R06 package and design addendum are preserved with this run. Existing Production v1.1.2 continuity supersedes historical R05 holds; the current interface release hold remains.

Revised application source: development e070d4e9156ea5c176a67a87b46e0e997516f8e1, tree dd2eec6e8948de8f2f3a1dbf1cbc5a1d9860378d; isolated acceptance a5de206f6f89e4969f3608fbf72c0fefa88a812b, tree bf1b91aad92c6e218e54b9135c8c88c19737c577. Documentation-only handoff successors do not redeploy. Final remote preservation is recorded in the run report.

Direct isolated Preview: https://doorgo-new-iij8z77s8-bigbthebuilder-hues-projects.vercel.app
Visual gallery: https://doorgo-new-iij8z77s8-bigbthebuilder-hues-projects.vercel.app/interface-review/index.html?height=600
Deployment dpl_Ga29PBHafVqaYTwJs4Qd1JhBWdD9. Non-Production API target staging (Preview). Final Ready state confirmed through Vercel deployment detail and live browser access.

## Completed corrections and refinements

- Booking windows: shared desktop header drag for creation and operational/Note editors; close and input controls are excluded. Window position is clamped on resize/size changes; phone dragging remains disabled. Browser observed create movement +160/+50 px and edit -150/+25 px; Cancel remains usable. No booking move/save command is issued by window dragging.
- Editor scrolling: desktop standard, glass and Job Lines share bounded working panes with header/footer outside overflow. Phone keeps the accepted field arrangement while the workspace scrolls below its header and above Save. At all four tested widths, the final 600px-height Job page is exactly 600px tall and the footer ends at 600px. Standard/glass pane scroll heights 712/1246px exceeded the 329px client height. Job Lines 543px scroll/329px client. Keyboard Tab from Save reached Save and Exit inside the viewport.
- Numeric drafts: Staff & Capacity now stores strings while typing, so clearing does not restore zero. Required inputs and a server-side missing/blank guard reject incomplete commits. Explicit zero remains valid under existing capacity constraints. Quantity and Shop Hours already retained string drafts; confirmed clearing stays empty. No calculation formula changed.
- Started: Calendar desktop/phone glyph uses existing job-wide outstanding hours. Completed slices can retain Started while sibling work remains; fully completed production hides Started. Completion marks and persisted plan.started_at/history are unchanged. Delivery/Pickup are excluded. Targeted presentation tests passed.
- Booking search: no demonstrated remaining regression required a code change. Existing 200ms debounce, filtered retained results, generation-token stale-response suppression, search-first focus and linked identity read-only behavior retained. Fixture search resolved and selected the linked customer. This is continuity/interaction evidence, not a real-network speed benchmark or server relevance test.
- Compact desktop chrome: sidebar 8rem, single-line labels; permanent three-row header with smaller tracks/inputs and aligned date buttons. No desktop collapse or automatic collapse introduced. All header fields remain.
- Door entry: Supply display labels are exactly Prehung and Slab only; stored values unchanged. Prep/quantity and hinge-color widths improved on phone; interior selector retained. Desktop Door ID, Product Code, Door Slab SKU and Selling Price share one compact row, with useful notes space. Final measured identifier widths approximately 241/310/310/310px on the full-size fixture; all four align vertically.
- M/Hr: compact bordered disclosure and chevron make interaction visible. Calculated hours plus signed adjustment and effective total remain unchanged.
- Date/menu controls: smaller desktop date grid and production confirmation inputs; added explicit picker Close; sticky booking heading/close and form actions. Existing phone touch targets and capacity rules retained. Observed desktop picker height about 294px.
- Glass Calculator and Staff & Capacity: compact spacing/fields with existing content, diagram, calculations, vendor-copy and print code preserved. Staff fixture supports blank/zero draft review without hosted writes.
- Door Labels: larger dedicated preview workspace, persistent Back and Print controls, independent selection and iframe scrolling, screen-only whole-label default fit. A 24-label batch rendered with individual IDs and two barcodes; Print stayed gated by layout readiness. Back closed the preview. Quantity/selection/omit-notes handlers and canonical 4x6 print HTML remain unchanged.

## Verification and limits

PASS: TypeScript; scoped ESLint; Next production build; review bundle; whitespace; calendar interaction/presentation (including Started regressions); updated Quick Add structural verifier; performance/pending guards; shared icon/control semantic verifier; label reference/output contract; acceptance Auth/mail/client/PWA/deployment-hold boundary verifier. No dependency versions changed.

The Quick Add verifier still referenced a removed pre-standardization expanded-card class; its assertion was updated to the current production-card component and passed. The initial local UI harness could not launch because the installed Chromium wrapper had no binary, and the official Playwright download returned 403. The retained reproducible script is not a browser-test pass. Protected hosted browser checks supplied visual/interaction evidence instead.

Browser: 32 no-horizontal-overflow checks across eight actual-component fixtures at 1365/768/390/320px widths and 600px height. After the final Job corrections, all four Job widths were rechecked with zero page overflow and visible footer. Native desktop screenshots also captured at approximately 1363x936. Captures from preceding intermediate runtimes are retained only for unchanged interactions/layouts (drag, blank staff fields, calculator); final Job, phone/tablet, date and labels captures use the final runtime. JSON metrics distinguish the initial matrix from final Job rechecks. No physical-device or complete authenticated persistence acceptance is claimed.

The old label generator, glass geometry, shop-time rates and allocation action source were compared unchanged against ab708ce. Server-side Staff validation now rejects blank input instead of silently coercing it to zero; legitimate zero and existing capacity validation remain. No migrations, shared authentication/configuration changes, customer edits, real emails or physical printing occurred. Acceptance keeps its existing fail-closed schema and side-effect guards. No Production Board redesign, glass catalogue or other deferred work was started.

Production remains Ready at 0c6c4433b5e589f8760637a7b49d712c27e5a6f0 / dpl_47ppbmnR12xPTXE1HXy1bnyibKia. Stable Test remains Ready at 00683d834907934b250aab5d709a113f7680e518 / dpl_BcQuAybqfknEWBPPrjytx2dGELFM. Only isolated-acceptance Preview deployments were requested. No customer-data fingerprint certification is claimed in this UI-only run; no data write path was exercised outside fictional component adapters.

## Owner acceptance still required

1. On the isolated Preview, review the compact permanent header, sidebar, code widths and Supply labels on your laptop. Test standard door, glass unit and Job Lines scrolling at your normal window size and a shorter window. Confirm dates do not wrap and Save/navigation remain accessible.
2. On your physical phone/tablet, confirm the accepted interior selector remains comfortable; review upper field order, Prep, Quantity and hinge-color readability, keyboard opening, expanded Job details and footer accessibility. Browser width checks do not replace this judgment.
3. Drag both create and edit booking windows. Confirm Calendar remains visible behind them, fields still work and phone placement remains natural. Check the date picker and additional-production confirmation on a reduced-height laptop.
4. Use designated synthetic acceptance data for any save/progress workflow. Verify empty numeric edits, explicit zero and invalid-submit feedback; lookup during quick typing/refining/clearing and selection; a partial/completed production example with outstanding siblings versus all-completed production. No actual customer testing is needed.
5. Review a long label batch, deselection/quantities, saved IDs, omit-notes and Back navigation. Perform the outstanding physical printer/scanner check separately. No real print/email was sent by this run.
6. Record acceptance or specific corrections. Production release requires separate explicit authorization. Stable Test is not replaced by this candidate.

## Remaining scope and usage

No known implementation blocker remains for owner review. Physical usability, actual printer/scanner output and unmeasured network latency remain acceptance limits. Production Board redesign, configurable glass catalogue/dimension rules, deliveries and multi-location remain deferred. Crown Isle special recovery stays closed. Usage counters were unavailable; no estimate or purchase made.
