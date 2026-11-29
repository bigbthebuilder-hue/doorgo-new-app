# MC-01 Dedicated Phone Calendar — implementation review

**Current status:** The user accepted the implementation and final header. Production release 4d67262 is deployed and read-only smoke-verified; physical phone and live booking-edit acceptance remain pending. See [release record](../releases/mc01-mobile-calendar.md). The review/checkpoint statements below describe the pre-release evidence.

Baseline: `fb9813ab4d0b7d4d3dd7bbb8304227b250fc1d2b`. Branch: `feature/mc01-phone-calendar`. Prepared for visual and functional acceptance; not committed, published or deployed.

## Implemented presentation

One day, seven-day strip, date jump, Today, accessible previous/next day/week buttons, horizontal day/week gestures, independently scrolling booking rows, right-aligned hours, existing functional colours and completion treatment. Rows are 42px plus a 2px gap. Long identity/site text truncates in the list and is available in details. Shared layers, Needs Attention, search, creation, details, notes, linked Job and print actions remain available. No phone booking drag/reordering.

Narrow viewports below 600px use the phone presentation. Short coarse-pointer phone landscape viewports below 1000px also use it. Tablet portrait/landscape with minimum 600px short dimension retain the complete Calendar. Browser viewport size is the responsive input; split-screen windows narrower than 600px are intentionally compact too.

## State and data

Same Calendar board, refresh endpoint, booking actions, repositories, mutation concurrency checks and permissions. No scheduling database or RPC added. Selected day is account-scoped and retained independently of board refresh; week URL remains compatible with existing linked Job return links. Per-day session scroll stores booking identity plus relative offset, preserving visible rows on incoming insertion. User date/search/history navigation may change the date; data refresh cannot.

The existing DateOnlyPicker and loadShopDateIndicators calculation serve phone Production edits. A read-only Calendar action authorizes the current editable snapshot before deriving the exclusion booking ID. Only day-level advisory statuses are returned. Live hours invalidate availability. Existing save/closed-date acknowledgement/concurrency behaviour remains authoritative. Native/legacy site information already available under existing reads is passed through the board model; no permission expansion.

## Actual screenshots

These are running React/browser screenshots of fictional fixture data, not mockups or production bookings. The busy-day example contains 26 visible-layer records. Capacity totals are fixture values for display review, not shop planning advice.

| View | Screenshot |
| --- | --- |
| Narrow Android, 360 × 800 | [Android](screenshots/android.png) |
| iPhone-size portrait, 390 × 844 | [Busy day](screenshots/iphone.png) |
| Phone landscape, 844 × 390 | [Landscape](screenshots/phone-landscape.png) |
| Booking details and actions | [Details](screenshots/booking-details.png) |
| Capacity-aware date editor | [Date editor](screenshots/capacity-date-edit.png) |
| Tablet portrait, 768 × 1024 | [Tablet portrait](screenshots/tablet-portrait.png) |
| Tablet landscape, 1024 × 768 | [Tablet landscape](screenshots/tablet-landscape.png) |
| Desktop, 1440 × 900 | [Desktop](screenshots/desktop.png) |

## Proposed release scope

Phone Calendar presentation and retained state; existing Calendar date-edit capacity integration; safe site-field projection; focused tests and living documentation. No dependencies, database migrations, manufacturing/calculation changes, branding refinements BR-01–04, other application changes or Production Management restructuring.

## Acceptance remaining

Review phone density and touch interaction on actual Android/iPhone devices, tablet portrait/landscape, linked Job round trip and a representative authorized date edit. Browser simulations use mocked data/actions and do not certify physical Safari gesture behaviour or a live authenticated save. Existing auth/session source and protections remain unchanged. Production deployment requires user acceptance and separate release authorization.

## Verification results

13 focused phone browser checks passed, including six viewport screenshots and the picker bounds assertion. The selected existing Calendar suite returned 66 passes and 3 failures. Two failures (Note full-edit fixture and work-order PDF fixture) reproduce at untouched fb9813a. One resize-observer test failed once and passed three consecutive isolated reruns; its isolated baseline run passed. It remains an intermittent timing concern, not an all-green regression claim.

The Calendar operational-permission verifier fails on Next revalidatePath runtime context on both baseline and candidate. The new capacity guard/projection tests, Calendar interaction/presentation, continuous-range wiring, production capacity, native Job-link projection, linked-note static contract and seven auth/session contract groups passed. Lint: zero errors, two existing warnings. Type-check and optimized production build passed. See TEST-RESULTS.json. No production records or environments were modified.

## Final phone header refinement

The accepted phone presentation now uses Search and Layers in the existing navigation area. Search opens on demand; the displayed date opens a dismissible direct-date picker. Needs Attention, unscheduled Add, Documents and an expandable synchronization indicator share one compact row. Capacity, day information and dated Add share another row. Existing booking rows and action/editor behaviour are retained.

Measured with the same fictional busy-day fixture, browser and viewport, at the same top-of-day scroll position:

| Viewport | Before full rows | After full rows | Booking space recovered |
| --- | ---: | ---: | ---: |
| Android 360×800 | 10 | 12 | 101px |
| iPhone-size 390×844 | 11 | 13 | 101px |
| Phone landscape 844×390 | 3 | 4 | 47.61px |

Partial rows are excluded. Header-before/after PNGs and JSON measurements are retained in `header-before/` and `header-after/`; aggregate evidence is `HEADER-DENSITY.json`. Updated primary screenshots are in `screenshots/`, with `date-jump.png` showing the on-demand control.

This refinement passes 14 focused phone checks and 11 selected existing Calendar regression checks. Lint has zero errors and two existing warnings; type-check and optimized production build pass. Historical broader-suite results above are retained as prior evidence, not represented as rerun during this header-only refinement. Physical-device acceptance remains manual. No production deployment or branding refinements are included.
