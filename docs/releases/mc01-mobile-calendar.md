# MC-01 — Dedicated phone Calendar production release

Status: deployed and production-verified on 2026-11-28 (America/Vancouver). Physical phone and live booking-edit acceptance remain pending.

## Baseline and scope

Production/main verified at `fb9813ab4d0b7d4d3dd7bbb8304227b250fc1d2b`, Vercel `2bTKGr9KzyixqqdsdH4DrRr12pdK` (Ready / Production / Current) before publication. Source branch: `feature/mc01-phone-calendar`. No conflicting main changes found.

Approved scope: dedicated phone daily Calendar; compact header; day/week tap and swipe navigation; retained selected day and row anchor; existing shared actions, permissions and capacity-aware date editing; site-field projection from existing authorized reads. Tablets/desktops retain the full Calendar and drag/order controls. Row height remains 42px plus 2px gaps. Measured portrait gain: 101px, two additional fully visible bookings. [Accepted screenshots and evidence](../mc01/REVIEW.md).

No database migration, dependency update, auth/permission restructuring, manufacturing calculation changes, branding BR-01–04, other application changes or historical regression repairs.

## Verification before publication

14 focused phone checks and 11 selected existing Calendar regression checks passed at the final header checkpoint. Lint: zero errors and two existing warnings; TypeScript and optimized production build passed. Shared capacity authorization/exclusion/projection tests and seven existing authentication/session contract groups passed during implementation. The broader Calendar suite had 66 passes, two baseline-reproduced Note/PDF fixture failures and one intermittent observer failure (three consecutive targeted reruns passed). The permission verifier's missing Next revalidation context also reproduced at baseline. No all-green historical-suite claim is made.

## Controlled publication and recovery

Publish the approved branch, compare its complete Git tree with the accepted local tree, merge into unchanged main, then verify automatic Vercel production deployment. Rollback target is the pre-release deployment above or application baseline fb9813a; no database rollback is needed because no migrations or operational data changes belong to this release. Do not automatically roll back without an observed release regression.

## Post-release acceptance

Physical Android/iPhone testing and live authenticated booking edits are user acceptance checks after release. They have not passed merely because browser fixture tests pass. Production smoke must remain read-only: check navigation, read-only details/search/date controls and existing job access without saving, completing, moving or deleting real customer records. Do not clear app storage, change permissions or force authentication resets.

## Production release result

PR [#10](https://github.com/bigbthebuilder-hue/doorgo-new-app/pull/10) merged as `4d672624e6865effc5907ccf1f240684bf4a5b64`. Published feature commit: `ce1be9040a4affeab4be613fbd745362923f1f35`. Complete tree `b6a0caf3fe2a0284cfba222445ee959bec71275b` matches the accepted local implementation exactly. Main remained at fb9813a until this merge; no conflicting changes were included.

[Vercel runtime deployment](https://vercel.com/bigbthebuilder-hues-projects/doorgo-new-app/Nq85jQaXCstnXUiMvs3WGAzoixgn) was observed **Ready / Production / Current**, sourced from 4d67262. Build completed in 44 seconds; both GitHub checks passed. The existing [production application](https://doorgo-new-app.vercel.app) was reloaded after deployment.

Read-only authenticated production smoke passed: session retained; full desktop five-column Calendar and draggable rows present; account remained active with existing access; saved Jobs, Door Input and Job Lines opened; the viewed saved revision and line counts remained intact; returning to Calendar worked. No customer bookings or job records were saved, moved, completed, deleted or sent. No authentication settings, permissions, database schema or production data were changed.

Phone/tablet layout evidence remains the accepted fixture-browser screenshots and checks, not physical device evidence. Production narrow-device emulation was unavailable because browser policy disables DevTools; no policy bypass was attempted. Physical Android/iPhone, installed-PWA behaviour and live authenticated booking edits remain explicitly unverified. This documentation-only follow-up records observed runtime results and does not change application behaviour.
