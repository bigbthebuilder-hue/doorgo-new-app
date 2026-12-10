# DG-02 production release — 2026-12-10

Approved production baseline: c25fa90f145a3629a7885a1c8b9601f42f7dd6d1.
Approved feature commit: 96c8871412e88681fa725bde18378bf3ce0f0fa1.
Hosted acceptance checkpoint: 455e1a68830425f44181db005024942983baf71c (protected Preview overlay; do not merge its infrastructure into main).

Owner manual acceptance: first independent browser session saved SO 12346; second attempted 12345 and received a stale-revision warning; both reloaded at 12346. Practical concurrent-session protection accepted. Exact simultaneous database lock contention remains unverified.

The only application change is four safe Save error mappings. Reviewed migration adds a private renumber trigger and narrow unchanged-schedule guards in existing synchronization routines. Existing writer/revision/permissions/price contracts remain authoritative. Backorder portion restrictions do not count production allocations; no DG-01/DG-03 work is included.

Release sequence: verify Commercial Apps baseline and rollback definitions, apply the exact tested migration there, verify unchanged rows/security/price protection, publish only the feature plus release documentation to main, verify Ready/Production/Current and read-only smoke checks. No actual Vectis or Crown Isle job changes are authorized.

Rollback: retained Personal Apps package at accepted checkpoint; captured production-specific package in supabase/rollback/20261208000000_dg02_production_rollback.sql. Do not execute without reviewed targeting and rollback authorization. Application rollback may retain DG-02 database compatibility. Permanent selling-price protection must never be removed by application or DG-02 rollback.

Hosted outcome is recorded below after production verification.

## Verified production outcome

Applied only 20261208000000_atomic_sales_order_renumbering.sql to verified Commercial Apps lwhrhnfnuutpisfpkadb. Before/after row hashes for all jobs, lines, Calendar items and production bookings were identical. Table/RLS/grant metadata, writer/price definitions and existing routine owners/ACLs/config were unchanged. Both pre-migration synchronization definitions exactly matched the accepted Personal Apps baseline. The new trigger is enabled; its empty-search-path SECURITY DEFINER helper is owned by postgres and executable only by postgres, not anon/authenticated/service_role.

Application release 944f1b4d9c70c1622d1b7d0372cedc34df6a9dfe deployed automatically through the existing Vercel project as dpl_2WddQiDdskHPpHSexPHucNCwWx2k. Verified Ready, target Production, current https://doorgo-new-app.vercel.app alias, no alias error. Login and PWA manifest returned HTTP 200 from the released deployment, normal DoorGo identity and no TEST banner. Unauthenticated Jobs access was also checked; no customer record was saved or altered.

Established DoorGo Test remains on dpl_BcQuAybqfknEWBPPrjytx2dGELFM / 00683d834907934b250aab5d709a113f7680e518. Personal Apps and protected acceptance Preview were not modified during this production release. No Vercel variables, protection settings, Auth settings or permissions changed.

The documentation-only evidence checkpoint introduces no further application changes. Completed local/hosted/physical acceptance was not rerun. No outstanding release blocker; exact simultaneous lock contention remains unverified as explicitly accepted by the owner. Actual Vectis and Crown Isle were not modified. The owner will correct Vectis through the existing header Save workflow.
