# DoorGo v1.1.4 consolidated maintenance investigation

Investigation date: December 15, 2026. Status: investigation complete; implementation and operational recovery **not authorized**. Audit timestamps below are UTC. This document records observations, uncertainties and recommendations, not owner approval of proposed behavior.

## Executive findings

The highest-priority scheduling failure has a concrete integration cause: Calendar linked Production creation sends an older Job header without the production-hours model. The effective database writer rejects that request once a Job has adopted the hour model. A broad application catch then incorrectly suggests a permissions or fulfillment problem. Blue Moon currently meets that rejection condition. The same path is shared by other modeled Jobs.

Blue Moon's present Needs Attention state is explainable and recoverable without discarding history. It has one calculated hour, a minus-one manual adjustment, zero effective hours, no Shop Date, one explicitly linked but unmanaged active production booking, and no production plan. A recorded move preserves its December 22 date. Its older two-hour standalone booking remains soft-deleted with its earlier move history. The investigation made no corrections.

The reported Glass Calculator result was reproduced exactly against current source: with SDDS and Fit to RO, changing RO to 107 inches retains 14½-inch sidelights and cuts 1 5/16 inches from the inactive slab. A special double-door reconciliation branch deliberately preserves this authority. Existing regression assertions protect that behavior. It is a sizing-precedence decision, not demonstrated faulty arithmetic. The proposed glass-first hierarchy needs explicit owner approval, particularly for fixed panels, custom slabs and rounding.

Combine eligibility is demonstrably too broad in the interface. Cross Carpentry's actual record has unknown hours and no managed allocation, yet explicit native linkage produces allocation metadata and exposes Combine. The review dialog rejects it, explaining the reload-style error. UI eligibility should represent the server's legitimate operation rather than simply the presence of metadata.

The remaining findings have smaller scope: shared sizing layout shortcomings; a selected permission label whose white text survives the purple dirty background; Work Order guidance mixed into manufacturing text; and Job Actions removed by pending-state eligibility. A unified document workspace is feasible through component composition, but is an enhancement best separated from the integrity corrections.

Recommended delivery: first a controlled integrity maintenance release for M03/M07 and M01, with bounded cosmetic/output fixes only if their tests remain independent. Treat M09 as a separately approved sizing-policy package, and M06 as a subsequent workflow package. Do not delay operational integrity work behind either decision. No release work was performed in this investigation.

## 1. Evidence, baselines and boundaries

### Verified baselines

| Surface | Verified checkpoint / runtime | Deployment and URL |
| --- | --- | --- |
| Production repository | `main` at `9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73`; documentation successors to released application | Application version v1.1.3 |
| Production runtime | `003f51a6a77b78079f9bea5dd0438086bcf8c730` | `dpl_9pVALF5hvpPXUfgqq2tNwhsURAvL`, READY, target Production, canonical alias [DoorGo](https://doorgo-new-app.vercel.app) |
| Stable Test repository | `development/doorgo-test-environment`, `159690a10a515a52af1f51c9a9a64a80ffd8e231` | Existing isolated Test baseline; not replaced |
| Stable Test runtime | `49cade40a3bf7c5cf54c77d7c5368424d886920f` | `dpl_2Yhxu4fMUR9atVRGsgc7AR9FvnM3`, READY, target staging/Preview; [retained Test URL](https://doorgo-test-bigbthebuilder-hues-projects.vercel.app) |
| Isolated acceptance | Accepted `cb58cea` | Recovery/acceptance checkpoint retained; no new deployment |
| Investigation | Documentation branch `docs/v114-maintenance-investigation`, based on Production repository checkpoint above | No application publication or deployment |

Read-only effective function definitions in Production `lwhrhnfnuutpisfpkadb` and Test `pxklvpkngpyglrgiwmwy` match byte-for-byte for `dg_update_native_job`, `create_calendar_item`, `sync_native_job_calendar_obligations`, `dg_renumber_native_job_links` and `dg_change_production_allocation`. Production/Test source comparison confirms common business components and calculators; differences are Test identity/PWA, network/Supabase guards, no-send integration and Test provisioning evidence. This is selected contract equivalence, not a fresh certification of every schema object or workflow.

Reused evidence: v1.1.3 accepted interface/validation/allocation checks and the Stable Test baseline report on its own branch, `docs/releases/stable-test-v113.md`. That report records schema alignment, existing credentials, actual synthetic create/edit/schedule/complete, saved PDF readiness and data preservation. These were not repeated or reclassified as new passes. The much older `DOORGO_CURRENT_CHECKPOINT.md` and older architecture chapter verification dates are historical; their pending deployment statements do not override current release records and effective hosted definitions.

The prior Business Settings catalogue investigation remains separate and unfinished repository documentation in the original working tree. This work uses a separate worktree and does not overwrite it. No catalogue work, deferred jamb width, authentication change, permission refresh, customer write, migration or deployment was performed.

### Evidence terminology

- **Verified source:** current branch code, source tests, effective SQL or actual read-only rows support the claim.
- **Reproduced offline:** current pure domain functions executed with synthetic inputs; not a browser or physical-device pass.
- **Owner observation:** the reported sequence is retained even where historical telemetry cannot establish its precise cause.
- **Recommendation / decision:** proposed future behavior, not implemented or approved.

## 2. M03 and M07 — identity, scheduling and hour persistence

### Actual Blue Moon state

Native identity is `d46ad27f-55d2-4fb3-9fb2-72088ef2a1c0`; permanent reference `DG-000045`; current BizTrack/visible reference `1738655`; customer Blue Moon; salesperson Steve. Revision is 8, lifecycle Confirmed Job, last updated `2026-12-15T17:17:54.419149Z`. Shop Date, delivery date, pickup date and fulfillment plan are null.

| Field / relationship | Current verified value | Interpretation |
| --- | --- | --- |
| `production_calculated_hours` | 1 | Reliable saved calculated baseline exists |
| `production_adjustment` | -1 | Deliberate saved adjustment, not unknown |
| `shop_hours` / source | 0 / Manual | Known zero effective hours |
| Rate revision | 1 | Saved calculation model revision |
| Door lines | 2 persisted: line 1 Archived; line 2 Active | Archived fiberglass T/SDDSSS is retained; active quantity-one wood BC Door D, 2'0 × 6'8, STD, WoodCustom |
| Production plan / allocation event rows | None for this Job | It has not completed managed-plan adoption |
| Active booking | `manual-db64065b-cbf3-4faa-b827-03cb71f763ef` | Explicit native link, `allocation_managed=false`, active/confirmed/visible, zero hours, no date, Steve, no completion |
| Older booking | `manual-5aa8eaa9-250b-4b68-9422-eeb30039667d` | Unlinked standalone, 2h, soft-deleted December 15; current date null |
| Completion history for these booking IDs | None found | No completed production needs reversal in this reference case |
| Matching fulfillment appointments | None found | No linked or same-SO delivery/pickup row returned by the bounded query |

The native Job creation timestamp is September 25, 2026, earlier than the October 6 creation of the older standalone booking. The owner’s “booking before Work Order” sequence therefore cannot be treated as proof that this database Job was first created later; recent Work Order generation and initial native Job creation are distinct. This historical wording remains unresolved and does not remove the need to support either scheduling order.

The archived line must not be restored or counted to manufacture a new estimate. The saved calculated 1h is evidence of the current model, not authority to overwrite the owner's effective total.

### Recorded sequence

| UTC timestamp | Durable evidence |
| --- | --- |
| October 6, 20:27:28 | Older standalone production booking created, 2h, Steve |
| November 27 → December 2 | Move history retains November 27 → November 30 → December 1 → December 2 → December 4; December 2 event unschedules from December 4 |
| December 15, 16:56:38 | Job identity changes from no SO to `1738656`, revision 4 → 5. Hour event changes legacy total 1.5, no model, to calculated 1 / adjustment 0 / total 1 |
| 16:57:27 | Older standalone booking soft-deleted |
| 16:57:51 | SO changes `1738656` → `1738655`, revision 5 → 6; internal UUID remains unchanged |
| 17:16:07 | New manual production booking created |
| 17:17:54 | Hour event records 1/0/1 → 1/-1/0. Move audit records December 22 → null, zero-hour snapshot, source DoorGo Jobs. Current booking now explicitly linked and Steve |

The unexpected intermediate `1738656` is present in the audit, not an inferred typo or a proposed correction. Failed saves are rolled back and do not appear as successful identity/hour events. The investigation does not reconstruct every transient revision or claim the original creation payload is retained. The owner-reported initial TBD/Barrett display is consistent with the standalone creation path; current values reflect subsequent Job synchronization.

### Root causes and limits

**M03 duplicate protection — confirmed mechanism, missing operational workflow.** `dg_renumber_native_job_links` locks Sales Order identity and rejects another live production booking with the requested `job_id` whose explicit link differs from the Job. A null standalone link therefore conflicts just like a different Job. It also checks fulfillment portions and Calendar items. The permanent UUID survives renumbering; visible SO text is not the identity. Deleting the original booking before the successful identity change is visible in this case, but must not become the recommended normal workflow.

The existing synchronization function can adopt an active matching production row by visible reference when no plan/completed linked history exists. That fallback does not solve the earlier renumber conflict: the renumber trigger rejects first. It also does not constitute a deliberate, reviewed, managed-allocation adoption workflow. UI SO enrichment is another relationship entirely.

**Linked Calendar creation — confirmed integration defect.** `createCalendarItem` loads the Job and, for production, calls `updateJobWithAccess` using `jobHeaderForShopDate`. That helper copies legacy header fields but does not include `productionModel`. The service delegates directly to the repository, whose `headerPayload` only sends a model when supplied. Effective `dg_update_native_job` raises `production_hours.updated_client_required` when the saved Job has a nonnull calculation model but the request has none. Blue Moon currently has that model. This establishes a deterministic failure condition from the actual code and live function, without executing a customer mutation. It does not prove the error code of every historical click.

The common `catch` discards all causes and returns the fulfillment/Jobs Use warning. Production does not need to assign fulfillment type here. The message is inaccurate for revision, model, validation, database and availability failures as well as this modeled-job failure. The current owner profile is active, no password change required, with effective Jobs/Calendar/Administration Use and Production Use. Saved assignments also contain Use. This does not establish permissions at an earlier instant, but supplies no reason for an access change. Reports assignment/effective discrepancy is unrelated and was left unchanged.

**Hours not populated — confirmed interface gap.** `CalendarJobOption`, lookup mapping and the `choose` callback contain customer/SO/salesperson but no hours. The visible hours field therefore remains its current draft. For a selected native Job, the server path uses saved Job authority rather than the manual form hours. Typing 1 in that Calendar field cannot repair the missing production model. Clearing the selection bypasses the linked Job update and permits ordinary standalone creation with the form's nullable hours and salesperson/default. That explains how a TBD/Barrett booking could be created independently of Steve's Job; exact initial payload is not durably proven.

**Open Job with standalone actions — confirmed architectural distinction.** `loadCalendarNativeJobLinks` enriches by visible SO for navigation, so a standalone row can expose Open Job/Documents without an explicit native link or managed plan. Later synchronization can attach the UUID while leaving managed adoption incomplete. Navigation linkage, explicit database linkage, allocation metadata and managed plan authority must not be conflated.

**Why Needs Attention — confirmed stored result and synchronization path.** The Job was saved with Shop Date null. Effective synchronization adopts/finds the row and aligns its production date to that null, recording the December 22 unschedule. Known zero is not intrinsically equivalent to unscheduled and does not universally force an existing booking off a date. In this case both null date and zero were saved. The undated active booking is what places it in Needs Attention. Original dated history remains in the move audit; its date is not recoverable by reading only the current booking row.

**Blank hours and positive Job-save failures — unresolved historical details.** The durable hour audit contains 1.5 → 1 → 0, with no committed null transition. Current Work Order mapping renders null as blank and zero as `"0"`; current Job input initializes null as blank and preserves zero. A transient blank `hoursDraft` can be displayed locally and is explicitly rejected by final-save validation. Legacy/unmodeled loading or an unsuccessful draft is possible; a committed loss of the 1h value is not established. No matching Vercel error records were returned for the bounded 16:30–17:30 UTC window; retention and swallowed exceptions limit that evidence. Lack of logs is not absence of errors.

If the failed positive entry was in linked Calendar creation, the missing model explains why changing that field did not help. If it was the Job editor, the exact failure is unconfirmed: stale Job/plan/rates, invalid lines, transient blank input or another validation condition require a controlled synthetic reproduction and preserved error code. Do not label this as proven database hour loss, permission failure or arithmetic defect. The current successful zero save does not prove a prior positive save was valid.

### State distinctions and impact

| State | Meaning and required handling |
| --- | --- |
| Unknown hours | `NULL`, TBD, no reliable quantitative workload; must not silently coerce to zero or offer hour transfer |
| Zero hours | Known numeric zero; retain manual adjustment/source, do not invent demand |
| Positive hours | Known workload; account exactly once across completed and outstanding allocations |
| Unscheduled | Null production date; Needs Attention; no dated capacity consumption |
| Scheduled | Date assigned; known completed plus outstanding hours consume that date's capacity |
| Standalone | Booking without explicit native association; SO navigation enrichment is optional, not ownership |
| Explicit linked, unmanaged | Native UUID present but no established managed plan; adoption/review needed |
| Managed allocation | Plan and allocation transaction rules govern totals, dates, revisions, completed history and retries |

A bounded aggregate read found 150 active nondeleted/noncancelled production rows with explicit links and `allocation_managed=false`, six unlinked rows matching a native visible identifier, and five rows with null hours. These counts include historical/completed/ineligible cases; they are overlap/risk indicators, not counts of damaged Jobs or proof all rows require recovery. No bulk recalculation or row repair is recommended. The missing-model Calendar path applies to modeled Jobs generally; M01 applies to unsuitable rows receiving allocation metadata generally.

### Recommended implementation and migration boundary

1. Centralize a model-aware scheduling operation used by Calendar and Jobs. Preserve existing permission checks, expected Job/plan revisions, rate revision, atomic hour/line save, completed floors, confirmations, explicit additional dates, lock/retry envelope and exactly-once accounting. A date-only operation must not accidentally recalculate historical workload or adopt a changed estimate without confirmation.
2. Add typed failure propagation: distinguish permission, stale revision/model/rates, invalid fields, duplicate/adoption ambiguity and unavailable service. Retain entered fields on failure; avoid fulfillment wording for production.
3. Show authoritative saved total/calculated/adjustment for a selected Job, including explicit Unknown and 0. Decide whether editing hours in linked Calendar is disabled with a Go to Job action, or delegates to the existing hour-review workflow. Do not create a second hour calculator.
4. Introduce explicit reviewed association/adoption for a legitimate earlier standalone booking. Never auto-match solely by customer or same SO. Lock Job/identity/bookings, verify unique candidate, actor authority and revisions; preserve booking ID/date/salesperson/hours/history; resolve estimate-versus-booked discrepancy explicitly; initialize the existing managed plan exactly once. Refuse separate native Jobs, ambiguous matches, unexpected completed history and unreviewed fulfillment-family conflicts.
5. Keep delivery/pickup portions and appointments separate from manufacturing allocations. Renumber identity without moving/completing/recreating appointments. Preserve primary/backorder portion guards and original linked fulfilled history.

M03 likely needs a reviewed SQL/RPC or trigger change because the conflict guard and atomic identity/adoption boundary are database-owned. This is a future **function-only migration candidate**, not a proven need for new tables or relaxed uniqueness. M07 messaging/option/payload corrections can be application-only if the existing transaction contract is sufficient; safe date-only managed scheduling may require a bounded RPC amendment. Final migration scope requires synthetic tests of the selected design. No SQL changes are supplied or applied here.

### Proposed Blue Moon recovery — requires separate owner approval

Freeze a bounded before snapshot of Job revision, lines, model, both bookings and audit histories. Confirm desired effective hours (currently 0, calculated 1, older booking 2), desired production date (December 22 was the observed recent date), and Steve as salesperson. Confirm no completed work or live fulfillment appointment needs preservation beyond current findings. Reproduce the exact topology with synthetic Test records after the integration fix, including adoption from a null-link booking during Job save. Use the approved model-aware transaction to adopt the current active booking/establish a balanced plan, apply the owner-confirmed total and schedule the intended date. Preserve the old soft-deleted booking and all moves; do not resurrect it or create a second capacity obligation. Re-read total = completed + outstanding, date loads, booking identity and linked fulfillment. Keep rollback snapshots and a command receipt. Do not use a bare SQL update, delete-and-recreate workaround or bulk historical repair.

## 3. M09 — dimensional input and sizing precedence

### Reproduced reference case

Synthetic fixture uses current Exterior defaults (3'0 nominal fiberglass slabs, actual 35¾ × 79), SDDS, standard metal DS347 ¾-inch astragal, 2¼-inch unit T-bar, Clear, RO height 83. No Job was persisted.

| Deliberate edit | Fit to RO ON | Fit to RO OFF |
| --- | --- | --- |
| Sidelight product width 14.5 | Both sidelights 14½; derived RO 108 5/16 | Same |
| Then RO width 107 | Both remain 14½; inactive slab 34 7/16; width cut 1 5/16 at astragal edge only; header 105 | Both sidelights become 13 7/8; no leaf cut; rounded recommended RO becomes 107 1/16 |

The 1/16 mismatch in the non-Fit equal-width result is an existing round-to-sixteenths consequence: two equal sidelights may not divide an available odd sixteenth exactly. Existing tests expressly retain equal-width rounding. Do not silently introduce unequal glass widths, finer precision, a new blocker or altered tolerances to force exact inverse equality. This is an owner/manufacturing decision.

`reconcileGlassDimensionCommit` has an early `customSlab === 'RO' && doorCount === 2 && edit.kind === 'roWidth'` return. It patches only RO width and calls geometry with existing sidelights. Ordinary RO reconciliation adjusts shared sidelight widths instead. The selected previous `dimensionAuthority` is not generally pinning the earlier glass edit: a new RO edit normally supersedes it. The double-door Fit branch is the explicit exception. `glass-door-setup-reconciliation.test.ts` even asserts that Fit to RO DD retains leaf-cut authority. The reference outcome is therefore verified existing policy; owner-proposed replacement policy is not yet an approved defect correction.

### Input formats and event boundaries

| Format | `parseShopDimension` (numeric-only UI) | Stored/numeric geometry parser |
| --- | --- | --- |
| `107` | Accepted 107 | Accepted 107 |
| `107-13/16` | Accepted 107.8125 | Accepted 107.8125 |
| `107 13/16` | Accepted 107.8125 | Accepted 107.8125 |
| `107.8125` | Accepted 107.8125 | Accepted 107.8125 |
| Same fractional/decimal values with `"` | Rejected by explicit numeric-only contract | Accepted through stored compatibility |

The three requested equivalents normalize to `107 13/16"`. `DimensionInput` has a permanent visual inch suffix, `inputMode="decimal"`, controlled raw text, repeated format help and placeholder. `DoorLineWorkspace.setDimension` uses strict `parseShopDimension` for immediate field errors; GlassUnitBuilder uses `numericDimension`/stored compatibility. Thus optional inch marks can be accepted in the glass builder and rejected in another shared-looking sizing control. This is confirmed inconsistent boundary behavior, not a fraction arithmetic failure. Mobile decimal keyboards may make slash/hyphen entry inconvenient; no physical keyboard test was performed.

Glass RO/sidelight edits write drafts on change, calculate projections while typing, then commit reciprocal dimensions on blur. Enter blurs to use the same commit path. Transom has a separate `transomWidthInput` draft and blur reconciliation; RO height has its own commit. Invalid intermediate text may therefore temporarily suppress a result before blur; this is not proof a saved specification changed. Normalized strings can include inch marks and must remain readable by the stored parser. A future correction should have one numeric input normalization boundary, preserve raw invalid/empty drafts, commit exactly once, and distinguish authoritative user edits from recalculated fields. Do not parse each keystroke as an irreversible command.

### Configuration coverage and constraints

| Family | Verified current behavior / constraint | Decision or regression obligation |
| --- | --- | --- |
| SD / DS | RO commits adjust sidelight width with Fit on and off in offline probes | Symmetric left/right behavior, swing change, invalid widths |
| SDS / SSD / DSS | Shared equal width across sidelights; RO adjusts width in probes | Confirm shared specification remains intended; no independent-width feature implied |
| SDDS / T/SDDS | Fit ON bypasses sidelight resizing; Fit OFF resizes | Owner approval needed to give adjustable glass precedence |
| Transom-only T/D, T/DD | Product width follows fixed door core; ordinary RO-width commit has no sidelight patch; Fit DD uses its special branch | Never assume a transom is an independently resizable side component |
| Transoms with sides | RO and product width reciprocal paths; transom height governed by vertical assembly | Keep jamb-leg, sill, header and divider allowances unchanged |
| Plain D/DD | Non-glass calculator and `custom-ro-contract` govern cuts; no glass width can absorb reduction | Legitimate cut-down behavior must remain |
| Stock panels | Standard fiberglass 11¾ / 13¾ widths validated as product dimensions | Do not resize fixed stock to an invalid new size; determine cut/review/block policy |
| Custom panels | Shared panel specifications and notes; inverse reconciliation can modify widths | Explicit confirmation needed before treating an entered custom panel as adjustable |
| Custom single slab axes | `slab-sizing-contract` and setup reconciliation respect explicit actual dimensions | Preserve custom width/height; no hidden nominal reset |
| Custom DD slabs/patio | Separate actual active/inactive leaf and shared-height/preset authority | Keep actual slab specification and existing patio constraints |

Offline probes executed 20 combinations: SD, DS, SDS, SDDS, SSD, DSS, T/D, T/DD, T/SD, T/SDDS × Fit on/off. They confirmed reconciliation branch coverage, including no sidelights to resize in transom-only configurations. Their calculated statuses were Complete or Warning, not browser acceptance. Fixed/custom panel and custom slab boundaries were inspected in source/existing tests; the complete proposed hierarchy has not been executed or accepted.

StandaloneGlassCalculator reuses DoorLineWorkspace and GlassUnitBuilder, so the same domain branch affects equivalent Job editor inputs. The standalone tool has independent print presentation and no Job persistence. Do not fix only the standalone screen or build a parallel calculator.

### Recommendation and owner decisions

Approve or reject a narrower rule: when standard slabs and genuinely adjustable glass coexist, a committed RO width resizes glass first, while a committed glass width derives RO. Fixed panels/custom slabs remain explicit constraints; if the assembly cannot fit, show a review condition rather than silently discard those inputs. Decide stock/custom panel treatment, whether any DD Fit mode must explicitly mean leaf-cut priority, equal-width rounding tolerance and optional inch-mark acceptance. Legitimate cuts include plain framed D/DD without adjustable sides, selected fixed-panel assemblies subject to material/product restrictions, deliberate actual slab sizing, and vertical RO reductions governed by existing allowances. Existing inactive-only DD width reduction and over-two-inch review safeguards remain manufacturing constraints. No formula defect or need to change allowances was established. No migration is presently indicated for parser/authority corrections; historical output can recalculate from saved inputs, so before/after historical fixture comparisons are mandatory.

## 4. M01 — Combine eligibility

Production read metadata is attached to explicit linked rows even without a plan (`managed=false`, plan revision fallback 0). `ProductionAllocationControls` requires metadata/internal UUID, then offers Combine whenever not completed, disabling only pending/locked. It does not require reliable positive source hours or a second eligible destination. `CombineProductionAllocations` loads authoritative review and rejects missing/ineligible/stale source with a reload-style message; if source is valid but no destination exists, it displays a no-other-allocation message. Server destination validation requires another same-Job, active, visible, confirmed, unlocked, noncompleted/non-legacy-completed positive-hour booking, matching timestamp and revisions. Server protections remain valuable.

Actual Cross Carpentry SO1984380 booking `manual-fdcc1b4e-edd7-4247-afe2-e37c99629b38`, dated December 16, has null hours, explicit native UUID `2af361e7-1d46-4174-af16-df3784fa3b93`, `allocation_managed=false`, no completion. This is enough to explain menu/review disagreement. It is not proof the booking was split.

Recommendation: one shared eligibility projection with a reliable positive, outstanding, mutable source and at least one distinct eligible same-Job receiver. Preserve any intentional supported pre-plan adoption, rather than simply hiding every unmanaged row without reviewing the RPC contract. Count eligible receivers, not raw siblings. Unknown/zero/single/no-receiver cases should not offer Combine. Revalidate on open and submit; races should produce precise refresh guidance. Completed allocations remain immutable receivers; completion/reopen/capacity totals and identity protections remain unchanged. Application-only eligibility correction is likely; no migration established.

## 5. M02 and M08 — shared interface corrections

### M02 sizing layout

Source confirms the structural contributors: `DoorLineWorkspace` mixes optional single-axis dimensions into its primary grid; the production grid includes a Sizing Adjustments fieldset, custom DD dimensions and a `contents` wrapper for RO controls. A fieldset placed in one grid cell can become a narrow tall column. Conditional children alter grid auto-placement. `GlassUnitBuilder` uses its own two-column measurements grid and the same verbose `DimensionInput`. Repeated help, permanent suffix and long placeholder compete for width. Line Notes has column spans but its `MobileIntakeSection` wrapper can own the actual parent-grid cell; a child's span does not make that wrapper full width. Current source does not prove every viewport's observed clipping; no new screenshot/visual acceptance is claimed.

Recommend a shared sizing region with stable primary nominal controls and a clearly grouped secondary responsive row for enabled sizing options. Keep custom width next to nominal Width and custom height next to Height within stable field groups. Custom DD leaves form one aligned group; RO Width/Height form another. Use two columns when readable, one on phones; let the group span the parent grid rather than `display:contents` scattering unrelated fields. One concise format hint per group, full error text per invalid field, short placeholders, safe min-widths and existing control/touch sizing. Make the Codes & notes wrapper span the full parent width and notes fill it. Avoid fixed heights that clip error/help content. Preserve labels, keyboard order, comparison highlights, all validation and calculations. Apply once to Interior/Exterior and the shared standalone entry path. No domain changes or migration.

### M08 permission contrast

`app/globals.css` gives selected `.admin-access-levels label[data-selected=true]` a primary background and white text. `AdminEditing` places `data-admin-modified` on changed radio inputs. `app/interface-standard.css` applies purple to the containing label via `:has`, but does not set that label's foreground. The input's dark dirty foreground does not change sibling label text. This explains white selected Use text on pale purple. On selection change both old and new radio values may differ from baseline; a whole-group dirty treatment should not obscure which option is selected.

Recommend explicit combined selected+dirty label tokens, with dark readable text on the established pale purple or a preserved primary selection plus purple group accent. Keep an unambiguous checked marker, focus-visible outline and disabled distinction; returning to the saved selection removes dirty state, successful save clears it, failure retains it. Check all None/View/Use combinations and keyboard navigation. Do not change `changeModulePermission`, effective grants, dependencies or saved assignments. CSS/presentation-only; no migration. Contrast/focus/disabled behavior requires rendered acceptance after implementation.

## 6. M04 — manufacturing Work Order guidance

`non-glass-frame-cut-contract.ts` builds detail lines containing Recommended RO width, Jamb-4-sides Recommended RO height and Minimum no-cut RO. The slab-width-cut line combines an actual cut amount with the availability sentence. `work-order-document-contract.ts::nonGlassDetailRows` forwards these strings, currently suppressing recommended width only for a narrow standard-single case. Deleting the entire cut line would lose manufacturing data.

Recommendation: classify manufacturing dimensions/instructions separately from sales advice at the Work Order projection boundary. Remove recommended RO dimensions and the availability sentence there while retaining actual slab/cut, jamb legs, header/sill, glass, drill/prep and genuine warning text. Leave useful editor guidance in the shared calculators. Decide whether Minimum no-cut RO counts as sales guidance; do not remove it automatically while claiming the explicit request resolves that ambiguity. Preserve safety warnings and true blocked/incomplete output. Avoid global string replacement across calculation or vendor-copy output.

Common paths: saved page → `generateSavedWorkOrderWithAccess` → `generateWorkOrderDocument`; PDF route verifies expected saved revision and preflight → `renderWorkOrderPdf`; WorkOrderPreview uses that PDF for preview/download/print. Send uses `generateRevisionPinnedSavedWorkOrderPdfWithAccess` and the same document/PDF renderer. Correcting the common document model covers those outputs; preview-only CSS does not. Standalone calculation print is a separate consumer and is outside this Work Order removal unless explicitly requested. No new generation logic, migration or template size change.

## 7. M05 — saving and footer stability

`JobHeaderForm` derives `archiveTarget` and `deleteTarget` from permissions **and** `!intakeSaving && !isPending`. The entire Job Actions menu renders only when either target exists. Both disappear during saving, so the menu leaves the footer and later returns. This is a confirmed render condition, not a save transaction defect.

Derive structural availability from saved Job state and permission, and transient enabled state from save processing. Keep the menu footprint, disable trigger/actions with accessible busy information and prevent pointer/keyboard activation. Preserve the existing save lock, atomic labels/aggregate save, stale revision handling, failure drafts and retries. Also check Save/Saving label widths, status text and wrapping across phones. Do not change save semantics to stabilize layout. No migration.

## 8. M06 — shared Job Document Workspace

Feasible with moderate component work. WorkOrderPreview is a page-level PDF/send workspace. DoorLabelDialog combines a modal shell, local selection state, `prepareDoorLabels`, generated HTML iframe, readiness/overflow checks and print controls. Its dialog cannot simply be nested in a new tab without focus and lifecycle work. Extract reusable label workspace content and retain the existing modal as a wrapper where needed; reuse its generator unchanged. Similarly separate Work Order shared header from document-specific actions rather than duplicate its PDF loader.

Recommended structure: shared saved Job reference/revision and Go to Job / Go to Calendar; Work Order and Labels selectors; each selector owns its applicable readiness, warning and print/download/Send controls. Work Order remains PDF with current page sizes; labels remain independent 4×6 HTML/barcode output with selection/quantity/IDs/omit-notes and overflow handling. A label download is not currently a demonstrated capability: do not add one merely to make toolbars symmetrical. Keep active tab and label selection across tab changes while the same revision is open. On revision change, require refresh and reconcile stale label selection. There is no authority to print unsaved editor drafts.

Load both from the same authorized saved aggregate/revision. Work Order already rechecks PDF and Send revisions; current label dialog receives a saved aggregate and renders locally, not a demonstrated second server CAS on print. The new workspace must preserve that authority and define stale-tab behavior explicitly. Keep existing Jobs/Documents entry points and deep links working, with requested initial tab/action; no broad Documents permission grant or browser-only bypass. Never print both documents through one merged iframe or trigger automatic printing on tab selection. No database migration appears necessary. Physical printing/scanning remains outstanding, not passed.

## 9. Shared dependency and implementation matrix

| Item | Classification | Principal implementation locations | Relative effort / risk | Migration outlook |
| --- | --- | --- | --- | --- |
| M03 | Confirmed blocked legitimate association workflow | `dg_renumber_native_job_links`; combined synchronization; fulfillment portions; managed allocation RPC | High / identity and exactly-once capacity | Likely bounded RPC/trigger amendment |
| M07 | Confirmed missing model, missing hours projection, misleading catch; historical blank/positive-editor cause partly unresolved | `calendar-item-actions.ts`, `calendar-job-linking.ts`, `JobHeaderForm`, hosted adapter, `dg_update_native_job`, sync | High / Job-plan consistency and atomic rollback | Conditional, model-aware scheduling design |
| M09 | Reproduced existing precedence; parser boundary inconsistency; proposed policy change | dimension/reconciliation/geometry/custom-RO/slab contracts; shared builder/workspace | High / manufacturing and historical output | None presently indicated |
| M01 | Confirmed UI/review/server eligibility mismatch | allocation controls, review/Combine, queries, allocation RPC | Small–medium / lifecycle protection | Probably none |
| M02 | Source-confirmed layout contributors; viewport details unverified | DoorLineWorkspace, DimensionInput, GlassUnitBuilder, MobileIntakeSection, interface CSS | Medium / responsive field reachability | None |
| M08 | Confirmed selected/dirty cascade conflict | AdminEditing, UsersAccessWorkspace, interface CSS/global CSS | Small / accessible state contrast | None |
| M04 | Confirmed guidance mixed into output | non-glass detail projection, document/PDF/Send services | Small–medium / accidental loss of cuts/warnings | None |
| M05 | Confirmed pending-state conditional removal | JobHeaderForm and archive/delete targets | Small / accidental action enablement | None |
| M06 | Proposed workflow enhancement | WorkOrderPreview, DoorLabelDialog, saved loader/routes, document entry menus | Medium–high / revision, printing and navigation | None presently indicated |

M03/M07 share identity and adoption, while M01 consumes the resulting mixed allocation states. Fixing labels or display enrichment cannot repair ownership. M02/M09 share inputs but must separate layout from sizing policy. M04/M06 share the document generator and should not duplicate it. M08/M05 share state presentation principles, not business rules. Catalogue configuration is a separate package and not a prerequisite for these corrections.

## 10. Targeted acceptance and regression plan

These are future implementation gates unless explicitly identified as executed in section 11.

| Area | Required cases and expected evidence |
| --- | --- |
| Identity before/after scheduling | Job first; standalone first; legitimate one-match association; separate native same SO denied; ambiguous standalone denied; concurrent renumber conflict; permanent UUID retained |
| Adoption | Null-link and explicit-unmanaged rows; no plan; existing plan; unknown/zero/positive hours; completed/legacy completed; stale Job/booking/plan/rates; repeated command and lost response; no duplicate plan/obligation |
| Fulfillment | Delivery/pickup none, active, completed and backorder portions; renumber changes identity only; no movement/resurrection/history loss |
| Hours/scheduling | Select modeled/unmodeled Job; authoritative 0 vs null vs positive; date-only save; manual adjustment; estimation unchanged; positive editor save; blank draft retained/rejected; line validation before confirmation; completed floor; additional-date confirmation |
| Failure handling | Permission denied vs updated-client/stale/model/validation/unavailable distinct; form unchanged; save-failure retry atomic; no false fulfillment warning |
| Blue Moon topology | Synthetic clone of relationship structure only, not copied customer data; old deleted standalone plus new null-link booking; adopt once; restore owner-confirmed date/total after separate authorization |
| Capacity | Each hour counted once; same-day combine net unchanged; different-day transfer moves outstanding only; completion/reopen preserve assigned-day load; unscheduled contributes no date load |
| Combine | Unknown, zero, single allocation, only completed receivers, locked, hidden/unconfirmed, legacy completion, two/many receivers, stale dialog and concurrent completion; valid same-Job combine preserves total/history |
| Dimensions | Whole/decimal/space/hyphen, optional straight/curly inch marks per approved contract, empty/mid-fraction/off-grid/negative input; change/blur/Enter/tab; persisted read formatting |
| Sizing authority | Reference SDDS sequence plus SD/DS/SDS/SSD/DSS/repeated-side/T variants; plain D/DD; fixed and custom panels; wood/fiberglass; custom axes/DD leaves/patio; Fit on/off; over-two-inch cut; impossible opening; equal-width rounding |
| Cross-surface geometry | Identical standalone/Job editor inputs; normalization/save/reopen; Work Order/label/diagram/vendor outputs; historical fixtures must not acquire unintended dimensions/cuts |
| Layout | Desktop/tablet/phone, portrait/landscape, long errors, zoom/keyboard; toggling optional sizing preserves related grouping and unrelated fields; notes wrapper full width |
| Administration | Selected/unselected × dirty/clean × focus/disabled, None/View/Use, return-to-baseline, successful and failed save, section navigation options; no access-assignment change |
| Work Order | Standard/custom/RO, D/DD/B.P./glass/J-4-S/LOW-PRO; advice absent but actual cuts/warnings intact; preview/download/print/Send same saved revision; blockers/acknowledgements preserved |
| Footer | Saved Job, create, archive/delete authority, pending/failure/success, narrow wrap; stable button footprint with disabled actions |
| Documents | Tabs preserve label selection, independent print sizes, barcode and overflow, stale revision, Go to Job/Calendar permissions, legacy deep links/menu actions, no auto-print or send |
| Release | Future isolated synthetic acceptance; schema-compatible recovery; Production/Test functional parity with independent data/config; branch reconciliation and remote checkpoints; physical print/scanner owner tests |

## 11. Checks performed, limitations and preservation

- Read current source, relevant architecture chapters 04/05 and index, release/planning/interface records, actual Blue Moon/Cross Carpentry rows, bounded audits and selected effective functions. All hosted SQL was SELECT-only, with no write-capable RPC invocation.
- Confirmed selected Production/Test effective function equality and source differences. Queried Vercel deployment metadata: both retained runtimes READY; Production target and canonical alias preserved.
- Existing `dimension-contract.test.ts` executed through a scratch Node 24 TypeScript-stripping loader: **PASS**. No repository source modified by the loader.
- Synthetic reference sequence reproduced both Fit states, exact 108 5/16 → 107 and 1 5/16 cut; six fractional/marked compatibility inputs asserted equal numerically; 20 topology/Fit probes completed. These are domain probes, not acceptance of a new hierarchy.
- Existing `glass-door-setup-reconciliation.test.ts` could not execute because the fresh worktree lacks `pdf-lib` (transitive Work Order import). Its source assertions were inspected; it is **not reported passed**. Dependencies were not installed and broad tests/build were not repeated for a documentation-only task.
- Historical Production error query returned no matching error logs in the bounded incident window. No exact failed-request trace is available. Positive Job-editor save failure and previously blank hours remain unresolved historical symptoms. No authenticated live mutation was used to reproduce them.
- No new visual/browser/physical acceptance was performed; prior accepted v1.1.3 and Stable Test evidence is reused only for unchanged behavior. Physical print/scanner checks remain outstanding.
- Documentation links, scoped diff and whitespace are checked before checkpoint publication. Remote checkpoint evidence belongs in the completion report/register; this report describes the investigation base rather than embedding its own unknown future commit hash.

No application, dependency, database schema, operational record, permission, authentication, PWA or deployment changes. No bulk hours recalculation, record copying, catalogue implementation or unrelated refactor. Existing acceptance and recovery checkpoints retained. Exact development allowance counters are unavailable; this run used read-only connector queries, source inspection, local synthetic domain execution and documentation preservation, with no application builds or deployments.

## 12. Owner decisions and recommended sequence

1. Authorize an implementation package for M03/M07/M01; choose explicit association UX and policy for mismatched booked versus calculated hours. Decide whether linked Calendar hours are read-only or use the existing hour-review dialog.
2. Approve a synthetic Test reproduction of the unresolved positive Job-save symptom, with structured diagnostic capture. Do not investigate the separate TEST Failed Adoption exception or modify actual Blue Moon to obtain a reproduction.
3. Decide M09 precedence, fixed/custom panel treatment, equal-width rounding and optional inch-mark behavior before changing authority or tests. Preserve manufacturing formulas absent a separately demonstrated defect and approval.
4. Authorize bounded M02/M08/M04/M05 presentation work if desired; clarify Minimum no-cut RO output treatment.
5. Authorize M06 as a separate workflow improvement after integrity fixes, with saved-revision and independent print acceptance.
6. Approve actual Blue Moon recovery only after desired total/date and tested transaction are concrete. No recovery is implied by approving this report.

Recommended first release scope is integrity corrections with isolated acceptance, followed by explicit owner release authorization. M09 may join only once policy is settled and full geometry regression succeeds; otherwise schedule separately. M06 should not expand the first maintenance release. At eventual release, align Stable Test from the released baseline while retaining its isolated records/guards/URL/PWA, reconcile active development branches and unfinished documentation, preserve schema-compatible recovery, update living planning/design/release records and verify remote checkpoints. Do none of those runtime release activities during this investigation.

Investigation ends here. No implementation or release authorization is recorded.

## Appendix — pinned source reference index

The links below pin the inspected Production repository checkpoint. Local migration text is not substituted for hosted verification; selected effective definitions were separately read as described above.

| Item | Source | Evidence location |
| --- | --- | --- |
| M03/M07 | [lib/calendar/calendar-item-actions.ts:59](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/calendar/calendar-item-actions.ts#L59) | Linked production creation and generic failure catch |
| M07 | [lib/calendar/calendar-job-linking.ts:25](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/calendar/calendar-job-linking.ts#L25) | Legacy header projection; no productionModel |
| M07 | [lib/jobs/hosted-job-intake-repository.ts:66](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/jobs/hosted-job-intake-repository.ts#L66) | Header model serialization |
| M03 | [supabase/migrations/20261208000000_atomic_sales_order_renumbering.sql:4](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/supabase/migrations/20261208000000_atomic_sales_order_renumbering.sql#L4) | Identity conflict and propagation trigger |
| M07 | [supabase/migrations/20261210030000_consolidated_production_hours.sql:88](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/supabase/migrations/20261210030000_consolidated_production_hours.sql#L88) | Modeled Job writer and adoption boundary; live definition also inspected |
| M01 | [components/calendar/ProductionAllocationControls.tsx:9](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/components/calendar/ProductionAllocationControls.tsx#L9) | Menu eligibility |
| M01 | [components/calendar/CombineProductionAllocations.tsx:8](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/components/calendar/CombineProductionAllocations.tsx#L8) | Review and destination selection |
| M01 | [lib/production-bookings/hour-review-actions.ts:6](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/production-bookings/hour-review-actions.ts#L6) | Positive-hour eligibility |
| M01/M07 | [lib/production-board/queries.ts:147](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/production-board/queries.ts#L147) | Allocation metadata with absent-plan fallback |
| M07 | [lib/production-board/native-job-links.ts:24](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/production-board/native-job-links.ts#L24) | Visible reference enrichment, separate from explicit linkage |
| M09 | [lib/jobs/glass-dimension-reconciliation-contract.ts:120](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/jobs/glass-dimension-reconciliation-contract.ts#L120) | Double-door Fit early return and ordinary inverse sizing |
| M09 | [lib/jobs/glass-door-setup-reconciliation.test.ts:120](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/jobs/glass-door-setup-reconciliation.test.ts#L120) | Existing leaf-cut authority assertion |
| M09 | [lib/jobs/dimension-contract.ts:98](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/jobs/dimension-contract.ts#L98) | Strict numeric shop parser and stored compatibility |
| M02/M09 | [components/jobs/DimensionInput.tsx:20](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/components/jobs/DimensionInput.tsx#L20) | Controlled dimension input/suffix/help |
| M02/M09 | [components/jobs/GlassUnitBuilder.tsx:256](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/components/jobs/GlassUnitBuilder.tsx#L256) | Commit/reconciliation and draft handling |
| M02/M09 | [components/jobs/DoorLineWorkspace.tsx:273](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/components/jobs/DoorLineWorkspace.tsx#L273) | Strict immediate dimension validation and shared entry layout |
| M08 | [components/manager/AdminEditing.tsx:28](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/components/manager/AdminEditing.tsx#L28) | Dirty control tracking |
| M08 | [components/manager/UsersAccessWorkspace.tsx:143](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/components/manager/UsersAccessWorkspace.tsx#L143) | Selected radio label representation |
| M08 | [app/globals.css:818](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/app/globals.css#L818) | Selected white foreground |
| M08 | [app/interface-standard.css:145](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/app/interface-standard.css#L145) | Dirty control and containing-label treatment |
| M04 | [lib/jobs/work-order-document-contract.ts:199](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/jobs/work-order-document-contract.ts#L199) | Manufacturing detail projection |
| M04 | [lib/jobs/non-glass-frame-cut-contract.ts:275](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/jobs/non-glass-frame-cut-contract.ts#L275) | Cut instruction combined with availability guidance |
| M04/M06 | [app/jobs/[internalJobId]/work-order/pdf/route.ts:8](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/app/jobs/[internalJobId]/work-order/pdf/route.ts#L8) | Saved revision/preflight PDF route |
| M04/M06 | [lib/jobs/work-order-pdf-service-contract.ts:29](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/lib/jobs/work-order-pdf-service-contract.ts#L29) | Revision-pinned Send generation |
| M05 | [components/jobs/JobHeaderForm.tsx:402](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/components/jobs/JobHeaderForm.tsx#L402) | Transient targets and conditional Job Actions |
| M06 | [components/jobs/WorkOrderPreview.tsx:16](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/components/jobs/WorkOrderPreview.tsx#L16) | Existing PDF/Send workspace |
| M06 | [components/jobs/DoorLabelDialog.tsx:6](https://github.com/bigbthebuilder-hue/doorgo-new-app/blob/9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73/components/jobs/DoorLabelDialog.tsx#L6) | Label selection, readiness and independent print |
