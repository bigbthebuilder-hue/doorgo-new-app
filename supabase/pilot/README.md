# DoorGo pilot database setup

A fully separate business deployment uses its own database and Auth. For this internal rehearsal, use the existing Test project as the prospective host for a new `dg_blank_pilot` schema, subject to proving the shared-project boundary. No plan upgrade or new Supabase project. Leave Production, Test `public` and `dg_acceptance` untouched. The preparation below excludes all test fixtures and business records.

The read-only check found 47 DoorGo tables and Return Desk tables in Test `public`, and 47 DoorGo tables in `dg_acceptance`. There is no `dg_blank_pilot` yet. The existing acceptance branch provides a schema-routing pattern. Its inspected function bodies contained zero explicit public-schema references, which is useful precedent and insufficient by itself to prove isolation.

For the hosted rehearsal, use Pilot-only profiles for synthetic test identities and a separate auth cookie. Supabase Auth and project keys remain shared at project scope. Validate database grants, RPC dependencies and negative cross-schema access for pilot and existing identities before allowing browser access. Keep outbound mail and shared-account administration disabled during rehearsal. If that boundary cannot be established, use a disposable local Supabase instance for the full empty-start rehearsal.

The verifier below is currently written for a dedicated empty instance. Adapt it to inspect the pilot schema and pilot profiles explicitly before using it anywhere in the shared Test project.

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

## Private hosted checkpoint

- Generator: `scripts/pilot/prepare-blank-schema.mjs` at d5ee834. It uses pinned source commits, verifies the baseline hash, removes five synthetic-account constraints, excludes operational fixtures, and fails if a new schema would contain any rows.
- Local PGlite rehearsal with stubbed Supabase roles/Auth verified the target guard, schema creation, empty-table assertion, prior row preservation, and denied app-role schema use. This is a database rehearsal, not an authenticated browser test.
- The existing shared Test project recorded migration `20261222014010_doorgo_blank_pilot_private_schema`. All 47 pilot tables are empty and have RLS. There are 162 routines and zero explicit public-schema references in inspected routine bodies. The only external foreign-key target is project-shared Auth users. Anon, authenticated and service_role lack pilot schema USAGE. No API exposure, pilot account, credentials or Vercel deployment was created.
- Before and after the migration, the checked counts were 122 public tables, 47 acceptance tables, and 14 Auth accounts. The migration targeted the new schema only.
- Next implementation boundary: add fail-closed pilot app routing and prove cross-schema denial for scoped synthetic identities. Review the exact API exposure and schema grants before enabling browser access on the shared Test project. An empty pilot schema is ready for these steps, but no signed-in DoorGo pilot is ready yet.

## Protected Preview checkpoint

- Runtime `33d171a8545a9d8bdca79cd3aa04eaeae8a94b74` is Ready on Vercel Preview `dpl_9GFwa8wYEj5d3VTmEruPPUGD75tv`. The project applies Vercel Authentication to Preview. The four nonsecret settings are scoped to `feature/empty-business-pilot` and Preview only. Production and Stable Test aliases were checked and remain on their prior deployments.
- The pilot branch pins the shared Test URL and `dg_blank_pilot` for browser, authenticated server, proxy, and trusted clients. The routing contract rejected missing/wrong mode, absent/wrong database URL and Production, and verified a distinct pilot cookie. Trusted calls require `DOORGO_BLANK_PILOT_SERVICE_ROLE_KEY`, which is intentionally unset. Shared Auth administration and Work Order email are disabled on this branch.
- A read-only authenticated-role simulation with an unassigned synthetic subject saw neither a public nor an acceptance profile. It had no pilot schema USAGE. This is a limited negative check, and does not establish cross-schema isolation for a provisioned pilot user.
- Browser sign-in remains blocked until the shared-project access boundary is approved and verified. The schema is still private, and no Auth account or service credential was provisioned. Before enabling access, validate the existing exposed-schema list, review pilot-only grants for authenticated/service roles and test authorization for both pilot and nonpilot identities. Keep public, acceptance and Return Desk settings and records intact.

## Data API schema registration

The owner approved adding only `dg_blank_pilot` to the existing Test project's exposed schemas. The dashboard saved four selected schemas, up from three. The displayed table and function exposure counts stayed at 29 and 9. A post-save database check confirmed 47 pilot tables, zero pilot profiles and no schema USAGE for anon, authenticated or service_role. No account, API role grant or credential was provisioned. Pilot login is still pending. Next verify access with a synthetic pilot identity and a nonpilot identity before granting any owner account access.

## First read-only pilot login

The approved synthetic pilot account was enrolled only in `dg_blank_pilot`. Jobs View requires Calendar View in the effective permission model. The owner approved both. The authenticated database role is limited to selecting the current profile and permission rows under RLS and executing the Jobs list RPC. Anonymous and service roles have no pilot schema USAGE. The pilot user saw an empty Jobs list and zero profiles in public and acceptance.

The authenticated browser successfully loaded the blank Jobs list on Preview deployment dpl_9GFwa8wYEj5d3VTmEruPPUGD75tv. The default Calendar landing failed because it depends on a trusted server credential intentionally absent in the shared-project pilot. Pilot-only commit b8058df sends sign-in to Jobs and keeps Calendar unavailable during this read-only checkpoint. No trusted credential was added. Pilot Calendar functionality, app-based administrator setup and writes remain open.

## Pilot admin settings rehearsal

Owner approved settings-only access for the existing synthetic pilot account and fictional operational setup data. The protected Preview at `4df98cb8c5f6e653cd14205619524c9340d2b2bb` built Ready (`dpl_8FfCRo3PjBMkwCLdspLA6nNWn3U7`). Pilot permission checks keep Users & Access, Documents and Production Planning unavailable and Jobs read-only in the UI. Calendar remains gated from the previous checkpoint.

Migration `doorgo_blank_pilot_admin_settings_rehearsal` targeted the existing pilot identity and granted only the four reviewed settings loaders and four settings save RPCs in `dg_blank_pilot`. The authenticated pilot identity exercised the real save RPCs and read back one fictional worker, one Monday–Friday workweek, one sales-enabled worker and Shop Time revision 1 with a fictional six-minute eight-foot rate. Jobs insert remained denied. An unassigned identity was refused the settings loader. No service-role schema access was enabled. The Admin screen still needs authenticated browser acceptance on the new Preview. Business identity and the first fictional Job/Work Order are pending.


## First Job and Work Order acceptance

Protected Preview `dpl_88v8f85wbLsAcoX5YYazmEADejME` at `2866d2cb94e6d68bf68cba06089df516b11d8e74` was Ready. Pilot Job access uses the explicit Jobs permission and the saved editor reopens read-only without calling the trusted scheduling client. The shared Test migration `doorgo_blank_pilot_first_job_create_and_read` grants authenticated execution of the pilot-local create and get RPCs. Catalog readback confirms no execution access to the update RPC or the inner create routine and no pilot schema access for anonymous or service roles. Both entry points use the existing business membership check. The connector rejected the new unassigned-identity simulations, so live negative acceptance of those two RPCs remains pending.

The signed-in pilot user saved and reopened DG-000007, revision 1, for PILOT Test Customer with one fictional interior door. The embedded PDF showed **PILOT DOOR SHOP - DOOR WORK ORDER** and the saved Job and door details. Readback in the pilot schema showed one Job, zero production bookings and zero production plans. No real mail was sent. Saved-Job editing and Admin-managed business identity remain future work. Production and Stable Test deployments were outside this run.

## Saved Job editing acceptance

Protected Preview `dpl_8UPJ8b86XgLKYHs11iYxp8QygiQB` at `1b747de0b13945a15b74f4021e5074a438a4fdf4` enables saved Job editing for pilot users with explicit Jobs use access. Migration `doorgo_blank_pilot_saved_job_edit` grants authenticated execution of the existing pilot update RPC. Database simulations verified that an unassigned subject is rejected by the business membership guard on create, read and update. These checks simulate the subject in SQL.

The authenticated browser saved a fictional note on DG-000007. A reload retained the note and the Work Order workspace reported saved revision 2. Database readback showed one door line, no shop date, no bookings and no production plans. Admin-managed business identity, label-specific edits and the new-business setup guide were outside this check.

## Admin-managed Work Order business name

Protected Preview `dpl_UJN9NkxJPwxri5BeJvdFTtg5hxvn` at `34b9cff1641c168e39a28a6dbcfc862ad6d0bc5e` adds the **Business Details** form in pilot Admin. Migration `doorgo_blank_pilot_work_order_business_name` gives pilot members a read function and checks explicit administration access before writing the pilot settings key. An unassigned simulated identity was denied. The authenticated browser saved **PILOT CEDAR DOOR SHOP**, and DG-000007's PDF rendered the new heading using the existing Job revision 2. The PDF uses the currently saved business name when it is generated, including for previously saved Jobs. Other business details, such as address and logo, are outside this increment.

## Numbering and dedicated setup v1

Shared Pilot migration 002 keeps the existing sequence and snapshots the format on each newly allocated Job. Jobs search distinguishes an entered Sales Order from a generated reference even when both display the same number. Dedicated setup starts its own empty sequence at 1 and leaves scheduling and email gated.

A disposable PostgreSQL rehearsal passed empty installation, first-admin setup, unassigned denial, Job save and reopen, generated/entered overlap, as-issued ERP reference, future-only changes, and parallel creation and retry. See the deployment-owner runbook for hosted acceptance boundaries.
