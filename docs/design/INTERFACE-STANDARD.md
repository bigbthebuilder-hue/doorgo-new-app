# DoorGo shared interface standard — overnight candidate

Baseline: v1.1.2 /9188574. Production is held. Calendar supplies the palette, compact density and clear borders. These are reversible presentation decisions for owner review, not changes to domain rules.

- Shared components: `components/ui/Icon.tsx` owns semantic icons; `Controls.tsx` provides labelled Button, disclosure ActionGroup and Field. Icons are decorative SVGs; accessible names live on controls. Never use an icon alone for a destructive or unfamiliar action.
- Controls: 34px desktop baseline, 44px phone target; 6px radius, 6px inter-control gap. Primary blue means the main submit/save; neutral means navigation/secondary; restrained red means destructive. Disabled and readonly remain visibly distinct. Focus has a blue outline; text stays readable at phone sizes.
- Menus: vertically stacked, text + icon, labelled nested disclosure groups. Calendar groups are Schedule (hours/date/split/combine + calculation information), Production Progress, Open Job, Documents. Open/closed disclosure state changes no booking data. Operation forms replace their menus and retain existing validation/revision/idempotency/capacity handling.
- Booking creation: one full-width row per type. Find job / Sales Order comes first and receives focus; name/order become readonly when a linked job is selected. Existing retained-results search and its200ms debounce are reused; no backend query, scheduling or selection rule changes.
- Navigation: retain the permanent sidebar, expose text with icons on desktop, retain mobile dialog with the same icon registry. Do not add future Planning/Documents/Deliveries/Help destinations.
- Styles: `app/interface-standard.css` loads after existing globals. Override only presentation classes; leave door comparison/highlight, geometry, measurement and status colours authoritative. Print-specific document geometry is outside the standard.

Review alternatives: kept the established palette and restrained borders instead of decorative cards; used collapsible groups instead of a permanently expanded button grid; retained search semantics instead of changing server ordering/query rules. Desktop sidebar labels trade a little horizontal space for recognition. Physical-device usability remains unverified.
