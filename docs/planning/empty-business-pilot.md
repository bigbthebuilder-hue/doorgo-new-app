# DoorGo empty-business pilot

December 21, 2026. Readiness audit and implementation order. No hosted pilot provisioned.

## Verified starting point

- GitHub main at 5771f9c. Live Production runtime b0c010c, Vercel dpl_4K1F59qGNeqSsCkjPJe2wSBx1Uhk. Include the accepted Door Intake carry-forward behavior.
- Stable Test is Ready at 96db41f, Vercel dpl_3RFD9w95JDAKMZmoMN7cTffyVDLi. Its database, Auth, synthetic records, email guards and deployment are separate from the proposed business pilot.

## What the repository already provides

| Area | Reuse | Gap to verify or close |
| --- | --- | --- |
| Empty database | Stable Test branch has a catalog-derived, collision-guarded schema-only baseline in supabase/development/baseline.sql. Its release record documents subsequent allocation migrations and grant reconciliation. | Build a current reproducible baseline and review reference seeds independently. Never apply Stable Test fixtures or assume a replay of all historic migrations is clean. |
| First admin | Users & Access and existing Auth/profile/grant model support administration after bootstrap. | Verify a first-admin bootstrap with no existing staff. Preserve effective module-grant initialization. Keep credentials out of scripts and repository. |
| Operational setup | app/manager/page.tsx loads admin users, capacity configuration and exceptions, sales roster and Shop Time. | Verify empty-state and first-save paths for each. Confirm company/location and document identity can be entered by an admin. |
| Work Orders | Existing saved Job PDF and labels pipeline. | lib/jobs/work-order-pdf-contract.ts renders a fixed CENTRAL BUILDERS SUPPLY title. Make business identity configurable while preserving the current shop's output. Gate actual email on a business-specific verified sender and server-side credentials. |
| Production Planning | lib/app-shell/navigation.ts and app/production-board/page.tsx currently use the production permission. Checkpoint access also exists in lib/auth/access.ts. | Map Board, checkpoints, recovery and server/RPC entry points before defining the developer gate. Existing production grants alone do not implement the approved developer-only boundary. Preserve Jobs, normal Calendar scheduling and capacity accounting. |

## First build and pilot sequence

1. Build and rehearse versioned bootstrap against a disposable empty environment. Start from schema-only evidence and current released deltas. Enumerate generic reference seeds. Verify zero operational Jobs, bookings, staff and imported records before provisioning the first admin.
2. Add or close the first-admin and operational setup gaps found in the rehearsal. Keep configuration local to each business and first-run setup independent of any legacy import.
3. Parameterize Work Order business identity and restrict the deferred Production Planning area in navigation and directly on the server. Keep the same maintained application code for both the pilot and the existing shop.
4. Deploy one protected pilot with its own Supabase database/Auth/storage and separate deployment configuration. Confirm the account and hosting cost before provisioning paid infrastructure. Do not point any pilot client at the shop or Stable Test.
5. Have the first admin set up the pilot through the app. Verify staff access, Jobs, Calendar, Work Orders and labels, developer-only planning, and cross-environment isolation. Write the admin guide from that walkthrough. Preserve the existing shop's data, configuration and release checkpoints throughout.
