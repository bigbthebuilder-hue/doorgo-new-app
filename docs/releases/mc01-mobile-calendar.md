# MC-01 — Dedicated phone Calendar production release

Status: visual and functional design accepted; production publication authorized. Deployment verification pending.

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

Production commit/deployment and observed smoke results will be recorded after publication.
