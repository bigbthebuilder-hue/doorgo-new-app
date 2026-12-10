# DG-04 / DG-05 production release — 2026-12-10

Approved baseline eb151dcd2b1324d87f0d362d6dd6346999d92379. Releasable feature source 5c13b4fb2b32875c5a6f24c4539deea74547a4dc; accepted hosted evidence bc0359e25c8c4759fd2e3402e3c26eeec13c5a66. Only the production feature tree is released; protected Preview infrastructure/credentials/configuration are excluded.

Owner accepted Settings, existing slab rates, cumulative height allowances and existing quarter-hour rounding. No repeated acceptance testing is required. DG-04 contributes 5 minutes per individual 96-inch leaf; DG-05 reuses verified slab-only/MTM rates without duplicate prehung machining. Manual overrides and existing new/edit calculation workflow remain authoritative. No bulk recalculation, scheduling moves or customer-record changes.

Production preflight confirmed main and current Ready production at eb151dc. Commercial Apps settings routines exactly match the tested prior definitions. Prepared migration 20261210000000_eight_foot_shop_time.sql extends existing versioned JSON/settings RPCs; old clients preserve configured height values. Existing rates/version rows remain untouched. The new allowance is established through the 5-minute default without publishing or replacing existing rate versions.

Retained prepared rollback: supabase/rollback/20261210000000_shop_time_rollback.sql. Additional exact Commercial Apps capture: supabase/rollback/20261210000000_shop_time_production_rollback.sql. Application rollback should retain the compatible database extension and configured height rate. Schema rollback requires separately reviewed targeting/authorization and must retain version rows. Selling-price protection and DG-02 are unchanged.

Final production evidence follows after deployment verification.
