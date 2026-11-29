# DoorGo Brand and UI

## Brand
- Product: `DoorGo`
- Descriptor: `Door Shop Operations`
- Possible tagline: `Measure. Build. Schedule.`
- Approved mark: simplified T/SD configuration.
  - navy transom
  - narrow navy sidelight
  - larger blue door
  - very slight corner radius
  - no handle hole
  - crisp geometric construction

## Brand intent
- Modern and software-forward.
- Directly connected to the door industry without becoming a literal open-door illustration.
- Avoid obvious arrows, roads, calendars, tape measures, checkmarks, and generic progress icons.

## Home page
The home page is an internal navigation hub, not a sales page. Use the logo, descriptor, tagline, and short practical area descriptions. Prefer useful status counts over paragraphs.

Approved concise descriptors:
- Measure — `Record site measurements and door details.`
- Jobs — `View and manage active jobs.`
- Work Orders — `Create and print shop instructions.`
- Production — `Track work through the shop.`
- Schedule — `Plan production, deliveries, and pickups.`
- Documents — `View, print, download, and send files.`
- Tools — `Open calculators and shop references.`
- Reports — `Review workload and activity.`
- Settings — `Manage users and app preferences.`

## UI writing
- Use door-shop terminology.
- Prefer one brief instructional line.
- Avoid sales language such as “unlock efficiency,” “transform,” or “streamline success.”
- Avoid unexplained software jargon.

## Approved visual refinement — 28 November 2026

The approved warm surface palette and artwork-16 DoorGo exception were reviewed and approved on `feature/visual-refinement-branding`. The user subsequently authorized publication after available final acceptance; see [release acceptance](visual-refinement/release-acceptance/STATUS.md). Use the semantic `--app-color-*` tokens in app/globals.css for backgrounds, surfaces, panels, inputs, read-only content, selection, borders, text and actions. Do not add parallel per-screen palettes. See [audit and palette](visual-refinement/AUDIT.md).

Keep off-white #F3EFE8 around soft-white working surfaces, with restrained stone/blue-grey separation, navy navigation and established DoorGo blue. Text/action blue may deepen for readable contrast. White editable controls remain distinct. Functional salesperson, fulfillment, absence, capacity, closure, completion, comparison and permission colours retain their existing meaning.

Brand revision `doorgo-v2-offwhite-2026-11-28` pins approved original artwork 16; [provenance](visual-refinement/asset-provenance.json) records original identity/hash and derivative hashes. The user authorized removing the dark surround for DoorGo and transparent internal derivatives; preserve geometry, texture and colour. The untouched original stays in the central master library. Existing flat mark remains the print exception. Old image URLs remain available; new runtime assets live under public/brand/v2/.

The server-rendered startup fallback uses the icon, DoorGo name, Door Shop Operations descriptor, indeterminate loading bar and Starting DoorGo… status. Decorative bottom bands are restricted to startup. React pending/error boundaries own its lifecycle; never add a minimum duration or display it during background refresh. Respect reduced motion. Preserve the current light-only theme policy; do not infer an approved dark theme from dormant utility classes.

Production release: approved refinement deployed through PR #9 (`fb9db8b`), verified on the existing production domain. [Release acceptance](visual-refinement/release-acceptance/STATUS.md) records exact source/deployment, preserved functional colours, session/PDF checks and remaining physical-device limits.

## MC-01 phone Calendar (prepared for acceptance)

Calendar-only phone presentation: compact 42px booking rows, customer/SO/site, aligned hours, persistent synchronized day/week controls, vertical schedule scrolling, shared operational colours and full existing actions. Swipe day/week has button alternatives. Phones disable booking drag/order; tablets retain the full Calendar in both orientations. The shared branding/startup remains unchanged; BR-01–04 are excluded. See `docs/mc01/REVIEW.md` for actual screenshots, responsive rule, state retention and release boundaries.

MC-01 final phone-header refinement (prepared, not deployed): Search/Layers live in the Calendar's existing phone navigation area and open secondary controls on demand. Tapping the displayed date opens direct date selection; no permanent date-input row. Needs Attention/Documents/synchronization share a compact row, and capacity/day information/Add share another. At 360×800 and 390×844, the measured gain is 101px and two additional fully visible 42px booking rows. Calendar-only selectors/portals keep other mobile workflows and full tablet/desktop presentation unchanged.
