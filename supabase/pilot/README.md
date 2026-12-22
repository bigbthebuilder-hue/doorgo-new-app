# DoorGo pilot database setup

The pilot uses a dedicated Supabase project with its own Auth users and database. Run no pilot SQL against the shop or Stable Test. The preparation below excludes all test fixtures and business records.

## Schema input audit

The schema-only baseline is `supabase/development/baseline.sql` at Stable Test commit `96db41fc`. The Stable Test migration ledger confirms the following DoorGo deltas after that baseline. This is an inventory for review, not a replay script. Review top-level data writes and legacy assumptions individually before bundling any SQL. Existing function-body writes can be required for future runtime use.

| Stable Test migration | Pilot disposition |
| --- | --- |
| 20261201162055 — atomic native job labels | Review for inclusion |
| 20261204183117 — allow existing Test owner | Exclude environment-specific identity and allowlist |
| 20261204195233 — Shop Time rates | Extract schema and review default seeds |
| 20261204210757 — missing daily capacity | Review for inclusion |
| 20261204222921 — capacity staff sales eligibility | Review for inclusion |
| 20261204233135 — slab-only Shop Time rates | Review schema and default seeds |
| 20261204234300 — completed Shop Hours and booking dates | Review for inclusion |
| 20261204235152 — explicit sales roster location mapping | Preserve reusable mapping mechanism and exclude any existing shop scope values |
| 20261204235402 — Shop Time roster alias | Review for compatibility with pilot-local location configuration |
| 20261207162253 — optional selling prices | Use the reviewed released implementation |
| 20261210153516 — Sales Order renumbering | Use the reviewed released implementation |
| 20261210165705 — eight-foot Shop Time | Use the reviewed released implementation |
| 20261214034433 — v1.1.3 released allocation package | Existing repo input `supabase/development/stable-v113-released-package.sql` on Stable Test |
| 20261216064334 — v1.1.4 production association | Repository migration `20261216003905_v114_production_association.sql` |

Exclude acceptance-schema copies, shared-project migrations for other apps, synthetic fixtures and Test-only identity exceptions. The Stable Test base manifest contains shop and Test project references and is provenance for the baseline, not a pilot target selector.

## Order of verification

1. Confirm the isolated target before connecting any client. Apply only the reviewed schema and generic reference data.
2. Run [verify-empty-before-admin.sql](verify-empty-before-admin.sql) before creating any account. It requires empty operational/account tables, no Auth users, RLS on the checked tables and the required current routines. Compare signatures and effective privileges separately in the rehearsal.
3. Create the first Auth account through the supported Auth administration flow. Link the resulting UUID to the DoorGo profile and permission assignment and refresh effective grants through the existing contract. Use pilot-local company/location and preserve a way for this admin to complete sign-in setup. Do not copy a Test or Production user ID, password or permission row. The existing Users & Access flow handles subsequent users once the first administrator works.
4. From a protected deployment, verify an unauthenticated visitor cannot access the app, the pilot admin can sign in and reach setup screens, and a basic user cannot reach admin or deferred planning functionality. Verify the first synthetic Job and document outputs without sending real mail or scheduling real work.

The verification SQL has not yet been run on a clean project. Read-only catalog checks confirmed its twelve table names and RLS expectations against Stable Test.
