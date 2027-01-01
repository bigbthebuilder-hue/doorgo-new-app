# 05 — Calendar and production workflows

## DG-02 — prepared Sales Order renumbering

The existing Job header Save can atomically update established portion/family and booking identities through a private trigger, without moving appointments or changing completion. Existing Calendar identity editing remains read-only. Narrow renumber-only guards prevent creation of replacement completed appointments when dates are unchanged; the general DG-03 synchronization behavior is outside scope. See [local evidence and conservative backorder limits](../releases/dg02-sales-order-renumbering.md). No hosted migration/deployment has been applied.

## Calendar View visibility correction — prepared 2026-11-02

Source base: `f9bbaa02019fe6a0bd2853e85423aa75b8934646` on `main`; the current approved shared-Calendar requirements supersede historical descriptions below. This is not hosted-state verification.

Calendar View and Use share linked fulfillment-note visibility under the [notes migration](../../supabase/migrations/20261102120000_calendar_view_linked_fulfillment_notes.sql), superseding historical use-only descriptions below. [Optional enrichment](../../lib/calendar/linked-fulfillment-notes.ts) preserves Calendar entries on failure without privileged Jobs fallback.

The approved shared Calendar rule is implemented by a [dedicated read RPC](../../supabase/migrations/20261102130000_calendar_shared_staff_away_read.sql), called through [Staff Away queries](../../lib/calendar/staff-away-queries.ts) by the shared reader for initial load, refresh and extension. It returns all nondeleted overlapping Staff Away periods across viewer locations. Identity/location are preserved; occurrences use the absence's own location/workweek and the existing impact helper. Occurrence dates join Calendar's exceptional visible dates so other-location Saturday workdays are not silently dropped; production calculation inputs/formulas are unchanged.

The active editor roster remains scoped to the viewer's existing location. `companyLocation`/`inEditScope` map to Calendar cards; details display original location and prevent editing a newly visible foreign-location period. Calendar View stays read-only. Existing save/delete/max RPCs, shared scope helper, RLS, staffing rules and capacity recalculation remain unchanged. No hosted migration/deployment is claimed. See [release instructions](../calendar-view-visibility-release.md).

## Permanent Google Calendar retirement

Source reviewed at `2e8f0e2`. Google Calendar is permanently discontinued; no Calendar API, OAuth/reconnect flow or Google sync worker was found in this application. Historical Calendar/event IDs, source metadata and records remain for compatibility. Native Job-to-Calendar, fulfillment and Production synchronization remain authoritative internal workflows, not Google integration.

The external Apps Script bridge is not in this repository and has not been disabled or verified stopped. Capacity still contains bridge-baseline dependencies: confirm its writer and preserve capacity supply before external shutdown. Do not delete events, records, shared credentials or historical migrations. See the [retirement guard](../../scripts/verify-google-calendar-retirement.mjs); it checks repository patterns, not hosted jobs or external authorization. This retirement is separate from the password-security cutover.

Verified against `32c79b1f385af7a1063f96e6e655ee772c9398af` on `main`, 2026-10-15. This reference describes source behavior and the effective local migration chain through `20261009153600`, assuming its prerequisites and successful application. No hosted state or test pass status was verified. Reuse the [overview](01-application-overview.md), [database ownership](02-database-and-data-ownership.md), [security](03-authentication-and-security.md), and [geometry](04-door-geometry-and-configuration.md) references for their respective boundaries.

## Shared read model and data owners

[Calendar page](../../app/calendar/page.tsx), [Production Board](../../app/production-board/page.tsx), and [Production Schedule](../../app/production-schedule/page.tsx) share [board queries](../../lib/production-board/queries.ts) and [normalization](../../lib/production-board/normalize.ts). Calendar requests additional layers; it is not a second independent production database. [CalendarWorkspace](../../components/CalendarWorkspace.tsx) owns interaction state, while server actions/RPCs own persisted mutations.

| Layer | Authoritative records / relationships |
| --- | --- |
| Production | `dg_production_bookings`: booking identity, date, ordering, hours, lifecycle timestamps and source metadata. Legacy `dg_jobs` and optional native Job enrichment supply linked identity. Calendar-only bookings can exist without a Job. |
| Delivery / customer pickup / Note | `dg_calendar_items`: UUID, revision, date, details and optional native Job/current-portion links. [Item mapping](../../lib/calendar/calendar-items.ts) merges these into Calendar cards without making them production workload. |
| Fulfillment | `dg_fulfillment_order_portions` plus `dg_calendar_item_orders` retain order-family/portion identity and appointment membership history. `current_portion_id` identifies the current operational appointment. [Family model](../../lib/calendar/order-family.ts) and [actions](../../lib/calendar/fulfillment-actions.ts) are separate from production booking identity. |
| Staff Away | `dg_staff_away_periods` and events; references the manager capacity roster, not an arbitrary free-text employee. [Away mapping](../../lib/calendar/staff-away.ts) displays date-range occurrences of the period. |
| Closures/special days | Capacity exception records, holiday rules and overrides; [Calendar mapping](../../lib/calendar/capacity-exceptions.ts) displays configuration-derived layers. These are not ordinary production bookings. |
| Production capacity | `dg_daily_capacity` supplies date-level hours and provenance. Effective-dated staff/workweek configuration and absence/exception SQL modify capacity layers. |
| Actual carry | Confirmed `dg_production_flow_checkpoints` establish opening-carry authority; they do not mark individual bookings Complete. |

Booking ID, native Job UUID, visible Job identifier, Sales Order and portion UUID are not interchangeable. The Calendar rollout candidate derives active production layers from the business sales roster, keyed by stable staff UUID (see the candidate section below); family grouping is a separate Sales Order concept. Structured Production identity uses hours/customer/SO; opaque legacy titles remain opaque when structured identity is unavailable. Source/provenance matters for Calendar-native names. Never recover identifiers by stripping numbers from a display title.

## Entry, movement and lifecycle

**Source-confirmed user paths:**

1. **Save and schedule a Job.** Intake saves Job header/lines through [Job service](../../lib/jobs/job-intake-service.ts). Estimated/manual shop hours and Shop Date feed SQL synchronization. A new Production obligation requires Shop Date and positive hours; merely saving a Draft/Confirmed Job is not sufficient to guarantee a booking. Existing obligations can move to Needs Attention when their date is cleared.
2. **Create directly in Calendar.** [Calendar actions](../../lib/calendar/calendar-item-actions.ts) create standalone or Job-linked Production, fulfillment and Notes. Linked creation may update/use Job-owned scheduling fields and has additional Jobs checks; it is not identical to standalone creation. Supported Note conversion routes delegate to operational RPCs rather than changing a card label locally.
3. **Move or edit.** Calendar drag, same-day ordering, Needs Attention placement and Edit use Calendar-authorized actions. [Full-edit RPCs][edit] lock/check the linked Job and booking/item, update bounded Job fields where linked, and delegate movement to existing operations. Completed/locked entries require the applicable lifecycle resolution first.
4. **Complete/Reopen.** [Calendar Production actions](../../lib/production-bookings/calendar-production-actions.ts) use separate completion/reopen RPCs; reopening supplies a Calendar reason. [Planning completion service](../../lib/production-bookings/production-booking-completion-service.ts) retains its separate permission path. Completion is recorded independently from Job lifecycle, fulfillment completion, and carry checkpoints.
5. **Delete active entries.** [Operational deletion][operations] soft-deletes the booking, records an event and handles linked Shop Date/revision consequences while preserving the Job. [Unified item deletion][delete] handles fulfillment/Note deletion and portion-specific cleanup. Permanent Job deletion is a different manager operation. `cancelled_at` also excludes bookings from reads, but this reference does not infer a separate user-facing Cancel workflow from that column.

Board queries select nondeleted, noncancelled, active, confirmed, visible bookings. Dated entries populate days; undated Production populates Needs Attention. They do **not** filter out `completed_at`, so Complete is not synonymous with disappearance from the board. Normalization sums scheduled card hours for planned starts; marking a booking complete is not a subtraction from its historical scheduled workload. Do not invent manufacturing stages beyond these implemented states.

## Synchronization: exact effective boundaries

The full chain and identifiers are documented in [Task 2](02-database-and-data-ownership.md). These details are especially important for workflow changes:

| Migration | Effect |
| --- | --- |
| [20260821010000][early] | Initial native Shop Date synchronization. |
| [20260821040000][sync] | Replaces the early trigger with `dg_native_jobs_sync_calendar_obligations` → `sync_native_job_calendar_obligations`, handling Production **and fulfillment**. Adds reverse Calendar fulfillment-to-Job synchronization. |
| [20260821060000][ids] | Dynamically patches synchronization-created booking IDs to use fresh UUIDs, allowing repeated obligations for one Job. Do not assume one lifetime booking ID per Job. |
| [20260824040000][split] | Recreates the combined trigger for INSERT or updates targeting `shop_date, shop_hours, customer, biztrack_sales_order, salesperson, visible_identifier`. Adds `dg_native_jobs_sync_fulfillment_obligation` for INSERT or updates targeting fulfillment plan/dates. |
| [20260825010000][null] | Replaces the dedicated fulfillment function so a NULL plan returns instead of falling through to Pickup. |

**The older combined function still contains fulfillment logic.** The split changed its trigger's firing columns, not its body. INSERT/shared-header/Production-field updates can still affect fulfillment; fulfillment-only edits use the dedicated path. SQL UPDATE trigger firing depends on targeted columns, not only changed values. Do not model these as completely independent systems.

Reverse active fulfillment synchronization updates Job fields/revision; completed/deleted items are excluded from that path. Delete RPCs handle clearing separately. Native-link inference was revised in [20260902010000][inference] to exclude Calendar-created bookings from implicit SO linkage. UI enrichment through [native-job-links](../../lib/production-board/native-job-links.ts) is not authority to relink a database record.

[One-current-item migration][portion] uses a partial unique index on `current_portion_id` for nondeleted/noncompleted items. Primary portions require the native Job link; backorder items must not carry that direct link. Old membership history remains; it is not evidence that the current UI supports one combined appointment for multiple Sales Orders. Later [Calendar-centric RPCs][split] perform type changes/backorder creation/deletion against the specific item/portion.

## Capacity, staff and availability

**Shop Date picker (CAL-03).** The unreleased picker requires Jobs Use and Calendar Use (or Administration), with a server-authorized editable Job for existing-booking exclusion. It uses the Calendar board's visible date/card projection and effective capacity, subtracting a current stored linked booking only on its actual Production date if that booking is visible there. The server returns date-level statuses as Shop Hours change. Closed or indeterminate dates show grey, full dates show red even for a zero-hour estimate, a job that exceeds the remaining capacity shows orange, and an exact fit shows green. All dates remain selectable. Fulfillment pickers are separate. See the [permission cutover plan](../permission-restructure-cutover.md).

Verify with `node scripts/verify-shop-date-capacity.mjs` and `npx playwright test --config=playwright-desktop-shell.config.ts shop-date-capacity.spec.tsx`.


[Capacity normalization](../../lib/production-board/capacity-normalize.ts) converts the shared read result. The external Apps Script writer still owns the stored bridge ledger. [The effective-capacity RPC](../../supabase/migrations/20261110000000_resolve_bridge_capacity_from_staff.sql) uses the saved effective staff versions for normal calculated bridge workdays from October 28, 2026, the first affected change. It sums active direct-production productive hours, preserves bridge deductions and reuses the existing Staff Away deduction helper, including support drag. Historical dates, missing rows, incomplete configurations, nonworking dates and exception rows retain their prior read behavior. The server-only RPC returns the existing daily capacity shape to Calendar, Production and destination preview. It performs no writes.

[Manager configuration](../../lib/manager/capacity-configuration.ts) and [SQL foundation][staff] own effective-dated staff roles/weekday hours and company workweeks. [Staff Away SQL][away] resolves full-day impact from the applicable staff capacity version (`productive_hours` or `away_impact_hours`), checks working dates/overlap, and recalculates affected existing capacity rows. Full Day can span multiple dates; Partial is limited to one normal working date and bounded capacity drag. [Maximum-read RPC][maximum] calls the same `dg_staff_away_full_day_impact`; [actions](../../lib/calendar/staff-away-actions.ts) do not duplicate that formula in TypeScript.

[Capacity exceptions][exceptions] add holidays, closures, special working days and overrides, and replace the capacity-row layering function. Its incoming-row precedence is explicit override, closure, special-day capacity, then baseline minus Away (clamped at zero); unknown baseline remains unknown. Baseline metadata and recalculation flags prevent repeated subtraction. A special-day or override path is not simply “normal capacity minus every absence.” Follow the effective SQL when changing these interactions.

[Board flow](../../lib/production-board/normalize.ts) distinguishes:

- **Day capacity consumed (v1.1.1):** all scheduled known production allocation hours, completed plus outstanding, consume capacity on their assigned date exactly once. Explicit and legacy-assumed completion retain that load; partial completion and same-date reopen do not release capacity. Moving outstanding work transfers only its allocation hours. Missing hours on either completed or outstanding production prevent a complete comparison. Calendar and Production use the shared normalizer; destination move preview includes both completion states. Delivery/pickup items merge after normalization and consume no manufacturing capacity. Effective staff/Away/closure/exception capacity remains unchanged.
- **Carry flow:** authoritative opening carry plus planned starts, less capacity; ending carry/open capacity are clamped at zero. Confirmed checkpoints override calculated opening carry and restore authority after unresolved upstream data.
- **Closed/unknown dates:** closures and implicit weekends without capacity supply zero flow capacity; missing weekday capacity is not automatically zero. [Date utilities](../../lib/production-board/date-utils.ts) and [baseline constants](../../lib/production-board/flow-constants.ts) define date-only/Vancouver and historical baseline behavior.

Overload presentation and [destination preview](../../lib/production-schedule/destination-preview-service.ts) help users assess moves; they are not evidence of an automatic scheduling optimizer or a universal hard capacity limit. Closed-date acknowledgement, stale-state checks and eligibility are separate from the capacity comparison. UI previews must not replace RPC validation.

## Recovery and reconciliation

[Production Recovery](../../app/production-recovery/page.tsx) uses [recovery contract](../../lib/production-bookings/production-recovery-page-contract.ts) and booking services. Default search covers the previous five weekdays; explicit search is bounded to 93 days and 100 results. This weekday search is not the staff holiday calendar. Whole-job movement requires the “not started” acknowledgement. Partly completed work is instructed to remain on its original date with remaining hours entered as Actual carry.

[Checkpoint service](../../lib/production-flow/checkpoint-service.ts) creates/revises/voids carry checkpoints; [checkpoint window](../../lib/production-flow/checkpoint-window.ts) anchors reads. Recovery is a controlled operational workflow, not an automatic database repair system. Stale booking/Job/item responses require refresh/reopen rather than replaying old local state. Calendar has its own past-to-past move handling and reopen reason in its action adapter; do not assume Recovery and Calendar expose identical prompts.

## RPC, transaction and permission map

| Operations | Effective source / caller |
| --- | --- |
| Calendar Production place/reschedule/reorder/complete/reopen/delete | [20261006201036][operations]; [Calendar Production actions](../../lib/production-bookings/calendar-production-actions.ts). `calendar_*` paths preserve original planning RPC separation. |
| Calendar create/move/completion/order/Note conversion | [Foundation][calendar] plus later [operational replacements][operations]; [Calendar actions](../../lib/calendar/calendar-item-actions.ts). |
| Snapshot/full edit/Note update/Job search | [20261007153000][edit]; same action module. |
| Fulfillment/backorders | [Calendar-centric replacements][split] and [unified delete][delete]; [fulfillment actions](../../lib/calendar/fulfillment-actions.ts). |
| Away save/delete/load/maximum | [Away][away], scope replacement in [operations][operations], [maximum][maximum]; [Away actions](../../lib/calendar/staff-away-actions.ts). |
| Settings/exceptions/checkpoints | [Settings][staff], [exceptions][exceptions], [checkpoint RPCs][checkpoints]; [manager actions](../../lib/manager/capacity-actions.ts), [checkpoint service](../../lib/production-flow/checkpoint-service.ts). |

Each RPC and its triggers run in one SQL transaction. Subsequent refresh reads and separate action RPCs are not one transaction. Expected Job/item revisions, booking dates/timestamps, row locks and advisory booking/day ordering locks protect concurrent operations. Full edit locks Job before item. Command IDs support replay/duplicate handling, but RPCs differ between returning an existing result and rejecting duplicates. Portion uniqueness is a database constraint, not just an optimistic UI check.

Movement/completion/deletion, item edits, Away and exceptions have event records; these are not a universal Job snapshot archive. Completed/closed-date protections remain independent of permissions. Review the [database reference](02-database-and-data-ownership.md) before changing lock order, audit deletion or synchronization.

Calendar view is read-only; active Calendar use authorizes ordinary Calendar lifecycle and Away operations without Production Board/Checkpoints use. Planning and checkpoints remain separate capabilities. Settings and user administration also have distinct permissions, not a universal employee/manager hierarchy. Linked Calendar editing can modify selected Job-owned fields under Calendar authority; new linkage has different checks. Security Fix 1 (2026-10-15, based on `d86e55a`) adds a [forward notes restriction](../../supabase/migrations/20261015120000_restrict_calendar_linked_fulfillment_notes.sql): Calendar use may read requested nonarchived Job notes only where a nondeleted Delivery/Pickup item directly links that Job. Completed items remain eligible, as in existing board queries; salesperson/creator ownership is irrelevant in the shared company Calendar. Limited Job search, edit snapshots, and Calendar View visibility are unchanged. See [security reference](03-authentication-and-security.md); local source does not establish hosted application.

UI gates do not authorize RPCs. Server actions resolve access; authenticated SQL checks `auth.uid()`, profile/permission and operation conditions. Important mutations use SECURITY DEFINER with explicit grants/checks, while direct item writes are restricted by grants/RLS. Shared board reads use a trusted server client and rely on authorized callers. Full baseline RLS for legacy/shared tables is unavailable locally; no hosted policy conclusion follows from a successful UI read.

## Regression risks and verification

Highest risks: conflating booking/Job/SO identity; resurrecting completed obligations; violating current-portion ownership; changing shared-trigger firing or Job revision increments; treating completion as carry; double-deducting Away; mixing company configuration with date-only capacity; and weakening stale/closed-date checks in a new interaction path. [Calendar activity state](../../components/calendar/CalendarActivity.tsx) and refresh behavior also affect whether users can safely retry operations.

Commands below are references, not tests executed for this documentation. Verify scope in [package.json](../../package.json).

| Concern | Existing focused checks |
| --- | --- |
| Calendar identity/interaction | `npm run verify:calendar-interaction-presentation`; [presentation tests](../../lib/calendar/presentation.test.ts) |
| Calendar permissions | `node scripts/verify-calendar-operational-permissions.mjs`; `npx.cmd playwright test -c playwright-calendar-permissions.config.ts --workers=1` |
| Ordering/Needs Attention/fulfillment/delete | `npm run verify:calendar-production-order`; `npm run verify:calendar-needs-attention`; `npm run verify:calendar-fulfillment-families`; `npm run verify:calendar-unified-delete-lifecycle` |
| Capacity/flow | `npm run verify:capacity-contract`; `npm run verify:production-board-capacity`; [checkpoint tests](../../lib/production-flow/checkpoint-service.test.ts) |
| Away/exceptions | [Away tests](../../lib/calendar/staff-away.test.ts), [exception tests](../../lib/manager/capacity-exceptions.test.ts), [maximum verifier](../../scripts/verify-staff-away-maximum.mjs) |
| Scheduling/recovery | [reschedule tests](../../lib/production-bookings/production-booking-reschedule-contract.test.ts), [completion tests](../../lib/production-bookings/production-booking-completion-contract.test.ts), [recovery tests](../../lib/production-bookings/production-recovery-page-contract.test.ts) |

**Potential concerns:** the capacity incoming-row trigger chooses a location from the earliest active profile, while daily capacity is date-keyed; multi-company semantics need explicit review. Overlapping combined/dedicated synchronization and legacy external writes need concurrency/regression testing. Recovery, Calendar and planning intentionally differ in authorization/prompts, so sharing UI code can unintentionally broaden authority.

**Unverified/unknown:** hosted migrations/grants, live external synchronization, baseline capacity generation, full legacy schema, production data consistency, and current test health. Static SQL checks and mocked component tests do not prove concurrent hosted transactions, trigger interaction or RLS. No exhaustive coverage audit was performed; priority evidence gaps are concurrent Job/Calendar edits, repeated obligation cycles, backorder deletion/history, multi-company capacity, and holidays/Away/override combinations. These are verification targets, not confirmed bugs.

[early]: ../../supabase/migrations/20260821010000_add_production_needs_attention.sql
[sync]: ../../supabase/migrations/20260821040000_sync_native_jobs_calendar_obligations.sql
[ids]: ../../supabase/migrations/20260821060000_keep_repeated_production_obligation_ids_unique.sql
[split]: ../../supabase/migrations/20260824040000_calendar_centric_fulfillment_linking.sql
[null]: ../../supabase/migrations/20260825010000_fix_null_fulfillment_sync.sql
[inference]: ../../supabase/migrations/20260902010000_fix_calendar_production_native_link_inference.sql
[portion]: ../../supabase/migrations/20260824030000_one_so_per_fulfillment_item.sql
[calendar]: ../../supabase/migrations/20260821030000_add_operational_calendar_items.sql
[operations]: ../../supabase/migrations/20261006201036_calendar_operational_permissions.sql
[edit]: ../../supabase/migrations/20261007153000_calendar_full_item_edit.sql
[delete]: ../../supabase/migrations/20260825000000_unified_active_calendar_item_delete.sql
[capacity]: ../../supabase/migrations/20260710000000_create_dg_daily_capacity.sql
[staff]: ../../supabase/migrations/20260825030000_add_manager_capacity_foundation.sql
[away]: ../../supabase/migrations/20260825040000_add_staff_away_operations.sql
[exceptions]: ../../supabase/migrations/20260825050000_add_capacity_exceptions.sql
[maximum]: ../../supabase/migrations/20261009153600_staff_away_capacity_drag_max.sql
[checkpoints]: ../../supabase/migrations/20260712030000_create_production_flow_checkpoint_rpcs.sql

## Calendar stability — local follow-up to cd489ce, 2026-11-11

Approved direction replaces click-to-expand days with compact rows and a persistent Actions button opening the existing permission-gated details/actions panel. Complete/Reopen, Edit, Open Job and type-specific controls reuse existing operations. No scheduling, capacity formula or database change.

Shared updates use an authenticated, uncached GET window (visible weeks, bounded to sixteen weeks for unusually tall displays) every ten seconds while idle, plus focus, visibility and reconnect checks. This is polling, not a database Realtime subscription. Existing Calendar View/Use gates and read projections are reused. Refresh is paused during forms, details, search, layers, navigation, range loading and dragging. Aborted/late reads cannot replace local mutations. Failures retain existing data, display retry status and retry with a capped delay; a fifteen-second fetch timeout prevents a stuck read. Cached weeks outside the refreshed neighbourhood are updated when visited.

The Calendar viewport is owned by `components/calendar/useCalendarViewport.ts`. It stores an account-keyed, device-local Monday and the week's position relative to the Calendar stream (not a raw document scroll offset), with matching browser-history state that preserves Next router metadata. Bare Calendar links restore the latest device-local view; explicit date links, Today, date controls and search retain intentional navigation. The same live anchor applies after range merges, mutations, layers and ResizeObserver reflows. Prepend and refresh callbacks no longer replay request-time scroll values. User wheel/touch/pointer/scroll-key input invalidates delayed initial/navigation tokens; pending anchors are applied only once their week is committed. History writes are rate-limited, with synchronous flush on navigation/pagehide. Storage failure falls back to in-memory anchoring. Changing server board props no longer remounts the session. Weekend exception visibility comes from replacement server weeks.

Verification: `npx playwright test -c playwright-calendar-stability.config.ts` uses fictional boards and intercepted GET responses, including two independent component sessions. `lib/calendar/refresh-window.test.ts` covers remote moves and Needs Attention. Actual hosted simultaneous-user and connection acceptance remains separate; no customer records are used.

### Responsive Calendar toolbar correction — after c579e27

At viewport widths below 42rem, the Needs Attention toolbar uses the available width with controls above the preview, and its dropdown remains within that width. The Calendar floating overlay removes the desktop sidebar offset at those widths so Add/Close remain reachable. The desktop 40rem toolbar, all controls, record identities, permission/location gates, polling and scheduling are unchanged. No SQL or data changes. See [release and acceptance status](../calendar-stability-release.md).

## Search result continuity

Prepared from `43295f9`, preserving the deployed date-relative viewport hook and intentional search-result navigation. Calendar toolbar search, Quick Add job lookup and Note editor job lookup use [retained request state](../../components/search/useRetainedSearch.ts); both job pickers share [the job search adapter](../../components/search/useCalendarJobSearch.ts). Existing server actions, Calendar/Jobs authorization, matching coverage, result limits and date-range loading remain authoritative and unchanged. No database objects or operational data are added or updated.

Immediate local matches and query-relevant prior remote options remain mounted/selectable during the debounce and request. Query/input generations reject superseded responses, and clear/selection cannot reopen the dropdown. Empty states wait for completion (including debounce); failed requests are not represented as successful empty results. Prior remote hits from a broader server-only field remain valid when deleting query characters; refinements filter known projected fields immediately until the full server search completes. Snapshots stay component-local and are isolated by account session/type eligibility. Jobs list filtering is already synchronous and unchanged. See [verification and limitations](../search-continuity-release.md).

## MC-01 dedicated phone Calendar — prepared, not deployed

Baseline fb9813a. [PhoneCalendar](../../components/calendar/PhoneCalendar.tsx) presents the existing [CalendarWorkspace](../../components/CalendarWorkspace.tsx) board as one selected day; 600px-short-side tablets retain the complete Calendar. The same actions, repositories, refresh endpoint, search and permissions apply. Phone rows do not expose drag/reorder. Account-scoped selected day/history and per-day session row anchors are separate from the desktop week viewport. Refresh never selects today. Existing Job return links retain the selected week; phone storage restores its day and row offset.

Phone Production editing uses the existing DateOnlyPicker/capacity projection. `loadCalendarDateAvailability` verifies Calendar Use and an editable current snapshot through the existing authenticated RPC before supplying a server-derived exclusion ID to `loadShopDateIndicators`. It returns day-level statuses only; advisory colours, closures, unknown-hour handling and saves retain existing authority. Site-address fields are projected from existing authorized native/legacy read results. No tables, migrations, RPC definitions or permission grants changed. See [review and release scope](../mc01/REVIEW.md).

MC-01 header acceptance refinement: Calendar-owned Search/Layers controls portal into the existing AppShell phone navigation node and are removed with Calendar unmount; React context/action ownership stays in CalendarWorkspace. Date and day-information popovers are local presentation state. Booking repositories, selected-day/scroll retention, capacity projection and mutation paths remain unchanged. `docs/mc01/HEADER-DENSITY.json` records same-viewport before/after measurements.


## DG-04 / DG-05 Shop Time candidate

DG-04/05 candidate: shared Shop Time adds configurable 96-inch leaf minutes; manual overrides remain authoritative. New/edit saves use existing calculation/synchronization only. No bulk job updates, dates/moves or completion changes. See ../releases/dg04-dg05-shop-time.md.


## Consolidated production architecture (held candidate)

Source reviewed from recovered `4a367f3`, metadata recovery `bf49c3f` (remote identical tree `0011a4e`) and the final integration changes in this document's commit. Calculated hours plus a persistent signed adjustment form the effective total. Job/Calendar/Planning share confirmed atomic allocation adjustments; completed history and fulfillment commitments stay protected. Published Shop Time revisions bind reviewed calculations; allocation retries bind user commands while allowing server-derived adoption metadata to change. Established plans are balanced at transaction end.

Native Jobs own calculation/adjustment/rate metadata, plans own revision/started state, bookings own identifiable workload and completion, and immutable events retain change history. Legacy unmanaged past work is classified assumed-complete at migration time without changing dates/hours/completed_at; reopening clears that classification. New overdue work remains outstanding. Actual Carry/checkpoint totals are retired from workload and entry paths; historical rows and paired compatibility permission grants remain. No hosted state is certified.

See [runtime, ownership and transition](../production-allocations/CONSOLIDATED-TRANSITION.md) for source/RPC dependencies and [candidate verification/hosted acceptance](../releases/consolidated-production-candidate.md) for exact commands, reused evidence, browser-launch limitations, rollback and the deployment hold. The consolidated migration follows the completed-resurrection guard and managed-allocation package; none was applied hosted in this task.


## Final accepted v1.1.0 correction package
Owner phone-tested core allocation/hour behavior. Final controls use compact DoorGo styling, visual-viewport-aware dialogs, scrollable date selectors, hidden unrelated actions during confirmation and invalid-submit guards. Single outstanding allocation is implicit. Manual Shop Hours retains empty draft until commit validation. Work-order Calendar navigation uses a full route load; Job navigation retained. Reopening needs no typed reason: backend writes automatic audit description while preserving actor/time/transitions. Targeted component tests exercise390/768/1365px and reduced viewport; existing SQL/concurrency/isolation evidence reused. Physical printer acceptance remains outstanding.

## v1.1.2 allocation reversibility (2026-12-12)

Combine transfers all hours of one outstanding production allocation to another eligible outstanding allocation of the same job. A sole receiver is selected automatically; multiple receivers require selection. Receiver identity/date/order, effective/calculated hours, signed adjustment, completed work and linked fulfillment remain unchanged. Source is soft-retired with the existing before/after command audit. The allocation RPC retains job/plan/booking locks, revision snapshots, command identity and retry receipts. `unstart` clears overall Started only when no active explicit/legacy-completed production remains; Reopen never clears Started or combines allocations.

The existing hour-proposal capacity service now counts completed load, matching v1.1.1. Combine previews source/receiver hours and original/projected dated load; same-day deltas cancel, undated work has no dated load, overload is advisory and missing capacity is disclosed. No automatic rescheduling. Single-allocation Calendar presentation uses ordinary hours based on active sibling count, retaining managed accounting.

Owner decision: linked production Delete/retire is protected even for the final allocation; whole-plan removal is deferred. Standalone whole-booking Delete retains its existing behavior. See [v1.1.2 register](../releases/2026-12-12-v112-allocation-reversibility.md). Owner accepted checkpoint 064e6f1 and authorized controlled Production release on December 12. Hosted execution and read-only verification are recorded in the release register; physical phone usability remains unverified.

Released v1.1.2/runtime0c6c443 on December12: READY Production/current canonical alias, authenticated read-only Calendar, Job, Board and Planning smoke passed. Same shared controls and capacity ownership verified; all production rows/history/calculation metadata unchanged. Physical phone usability remains unverified. See the [production release evidence](../releases/2026-12-12-v112-allocation-reversibility.md#production-released-and-verified).


## Overnight interface candidate — package1

Dedicated feature/interface-standardization from9188574. Shared icon/control vocabulary, Calendar search-first stacked creation, Schedule/Production Progress/Documents groups and navigation presentation. Domain RPCs/calculations/permissions unchanged. See [shared standard](../design/INTERFACE-STANDARD.md), [icon vocabulary](../design/ICON-VOCABULARY.md) and [development register](../releases/interface-standardization.md). TypeScript, scoped lint, shared-control SSR/semantic verifier and whitespace passed. Local browser installation is blocked by a403 at the official download; no browser assertions or physical-device checks claimed for this package yet. Production/Test/customer holds remain.

### R06 interface presentation

Calendar Started glyphs use `showProductionStarted` in `lib/calendar/presentation.ts`: show job-wide Started on production allocations only while outstanding hours remain, even on a completed slice. All-completed jobs hide that glyph without clearing plan.started_at or changing completion/audit. Delivery/Pickup remain independent. Create and operational/Note editor headers share `useBookingWindowDrag`; pointer movement changes window placement only, never booking payload/date/order. Phone drag is disabled. Existing retained-query and stale-response search behavior is reused unchanged.

## v1.1.4 Package A candidate

`dg_save_native_job_association` binds explicit standalone selection and hours choice to an atomic native Job/SO save. It locks identity/Job/booking, rejects other native Jobs, ambiguity, completed/locked rows and existing plans, stages a balanced plan using the existing private context, then delegates canonical Job/label persistence. Receipt and before/after audit use the existing allocation event table. The original booking identity/date/salesperson is retained; fulfillment remains under its original guards.

`dg_schedule_native_production` replaces Calendar's legacy full-header update. It checks expected Job/plan revisions, retains NULL vs zero, applies the existing confirmed hour operation and allocation move in one transaction, and receipts retries. Unknown unmanaged work is not fabricated into a zero plan. Calendar's server search enriches hours through the bounded production metadata reader. UI confirmation reuses ProductionHoursConfirmation and proposal arithmetic. Read-model Combine eligibility requires positive outstanding source and receiver; operation validation remains server-side. See [development verification and isolated migration boundary](../releases/v114/DEVELOPMENT.md). Candidate only; no Production or Stable Test public change.

### v1.1.4 document workspace integration

`generateSavedJobDocumentsWithAccess` reads one authorized aggregate and projects the Work Order alongside it. Saved document entry points use `JobDocumentWorkspace`; Work Order PDF/Send retain the shared generation contract, Labels retain the existing selection/barcode/overflow contract. Read-only revision verification precedes both explicit print paths. No automatic printing/sending or new persistence schema is introduced.

### Blank Pilot candidate: business salesperson layers

Calendar-enabled candidate only, based on pilot checkpoint `7a2eeb4`; the existing Blank Pilot and dedicated-business Calendar gates remain unchanged. The staged [local-only schema candidate](../../supabase/pilot/003-calendar-salesperson-layers-candidate.sql) is intentionally **not** part of the v1 installer. Before any future rollout, review database/grant and deployment enablement separately.

- `dg_capacity_staff` is the source for active sales staff, using the existing aliased location scope of Admin → Sales staff. The Calendar-specific read RPC `dg_load_calendar_sales_staff()` additionally requires Calendar View/Use and returns former sales staff with no login IDs. Calendar window reads refresh this roster; ordinary production-board and Job advisory reads do not require the candidate schema.
- A nullable `salesperson_staff_id` on native Jobs and production bookings is assigned atomically by a scoped trigger when a new name is uniquely active in the roster. Existing unchanged snapshots and copied allocation rows retain their ID. Linked production inherits its saved Job identity where the snapshots match. No historical records are rewritten. A saved name without an unambiguous current/original roster match stays a name-only layer. Names reused by two staff members are not silently unified. Renames retain the initial sales name for deterministic default colours.
- [Presentation](../../lib/calendar/presentation.ts), [layer identity](../../lib/calendar/salesperson-layers.ts), and [preferences](../../lib/calendar/layer-preferences.ts) define one consistent key for grid, phone, search, and Needs Attention. Unassigned and the five operational layer types keep their existing meanings. Inactive staff need a loaded historical booking to appear.
- Device-local, account-keyed `doorgo.calendar.layers.v2` copies unambiguous name-key preferences from the original v1 colour and visibility stores without deleting v1 data. Stable-ID choices take precedence; historical positive-only visible lists cannot distinguish hidden from never-seen, so omitted layers remain unchecked when a legacy list exists. Users can enable these layers. New users without a stored list see all available layers.
- Verify using the focused presentation/identity tests, `scripts/pilot/verify-calendar-sales-layers-local.mjs` (disposable PGlite with pinned schema and simulated Auth), and `playwright-calendar-salesperson-layers.config.ts` (fictional component harness only). No hosted migration is implied.
