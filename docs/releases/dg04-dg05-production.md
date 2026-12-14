# DG-04 / DG-05 production release — 2026-12-10

Approved baseline eb151dcd2b1324d87f0d362d6dd6346999d92379. Releasable feature source 5c13b4fb2b32875c5a6f24c4539deea74547a4dc; accepted hosted evidence bc0359e25c8c4759fd2e3402e3c26eeec13c5a66. Only the production feature tree is released; protected Preview infrastructure/credentials/configuration are excluded.

Owner accepted Settings, existing slab rates, cumulative height allowances and existing quarter-hour rounding. No repeated acceptance testing is required. DG-04 contributes 5 minutes per individual 96-inch leaf; DG-05 reuses verified slab-only/MTM rates without duplicate prehung machining. Manual overrides and existing new/edit calculation workflow remain authoritative. No bulk recalculation, scheduling moves or customer-record changes.

Production preflight confirmed main and current Ready production at eb151dc. Commercial Apps settings routines exactly match the tested prior definitions. Prepared migration 20261210000000_eight_foot_shop_time.sql extends existing versioned JSON/settings RPCs; old clients preserve configured height values. Existing rates/version rows remain untouched. The new allowance is established through the 5-minute default without publishing or replacing existing rate versions.

Retained prepared rollback: supabase/rollback/20261210000000_shop_time_rollback.sql. Additional exact Commercial Apps capture: supabase/rollback/20261210000000_shop_time_production_rollback.sql. Application rollback should retain the compatible database extension and configured height rate. Schema rollback requires separately reviewed targeting/authorization and must retain version rows. Selling-price protection and DG-02 are unchanged.

Final production evidence follows after deployment verification.

## Verified outcome

The exact reviewed migration was applied only to Commercial Apps lwhrhnfnuutpisfpkadb. All saved rate-version rows, Job/line/Calendar/production rows and table/RLS/grant metadata matched before/after hashes. Existing writer and permanent selling-price definitions and original function ACLs/owners were unchanged. No customer records, manual overrides, completed history or Calendar dates were changed.

A read-only authenticated Jobs-role transaction returned eightFootDoor = 5, revision 1, unchanged other rates and selling-price capability = 1. New wrappers have the reviewed empty search path, postgres owner, authenticated execution only, and delegate original permission/revision checks; anon/service_role execution is denied. No rate version was published or replaced.

Release commit 4258f2170c9aad6e2251af150f8b6aeb448f60e6 automatically deployed through existing DoorGo Vercel project as dpl_GiFmZ67aeR8UqFnXz6smwU94cga2. Verified Ready / Production / Current on https://doorgo-new-app.vercel.app with no alias error. Login and manifest HTTP 200, correct DoorGo identity/no TEST banner, and unauthorized Job creation redirected to sign-in without modifying data.

Established DoorGo Test remained dpl_BcQuAybqfknEWBPPrjytx2dGELFM / 00683d834907934b250aab5d709a113f7680e518. Accepted protected Preview and Personal Apps were unchanged during release. No environment values, authentication settings, permissions or paid resources changed. Exact production rollback capture and previously reviewed rollback package are both retained.

The connector's expected-SHA update returned unspecified failures; verified main remained eb151dc. A normal non-forced fast-forward update succeeded. Release source was re-fetched and verified. No force push occurred.

No release blockers or new manual acceptance requirements. Owner previously accepted the retained quarter-hour rounding. Completed local, hosted and manual acceptance tests were not repeated. This documentation-only evidence checkpoint adds no further application changes.
