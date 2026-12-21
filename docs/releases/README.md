# DoorGo release register

- 2026-12-10 — DG-02 Sales Order renumbering RELEASED independently from c25fa90 as 944f1b4. Reviewed migration applied to Commercial Apps with unchanged existing rows, permissions and selling-price protection. Ready / Production / Current verified; read-only smoke checks passed. Owner accepted independent browser-session stale-revision protection; exact simultaneous lock contention remains unverified. Existing Test deployment and actual Vectis/Crown Isle records preserved. [Production evidence and retained rollback](dg02-production.md).

- 2026-12-08 — DG-02 guarded header Sales Order renumbering prepared on independent production-based branch. Synthetic local database/adapter checks, TypeScript and production build passed; hosted migration, Preview acceptance and production release remain pending. [Implementation record](dg02-sales-order-renumbering.md).

This register links release-specific evidence; source and deployment records establish actual hosted state.

| Release | Application baseline / source | Status / evidence |
| --- | --- | --- |
| Approved visual refinement | fb9db8b; documentation fb9813a | [Production verification](../visual-refinement/release-acceptance/STATUS.md) |
| MC-01 dedicated phone Calendar | fb9813a → 4d67262 (PR #10) | Deployed; runtime Ready / Production / Current verified. Physical phone/live-edit acceptance pending. [Release record](mc01-mobile-calendar.md) |

Earlier release evidence remains in the existing release documents; this register does not retroactively certify unverified historical deployments.

- 2026-12-07 — Optional selling price RELEASED independently from `d5b32a9` as `8c000d9`; verified Ready / Production / Current. Tested database protection installed in Commercial Apps; read-only production smoke checks passed and DoorGo Test preserved. Local/hosted/visual/physical acceptance confirmed by owner. [Production release record](optional-selling-price-production.md). Database protection is permanent across application rollback.

- 2026-12-10 — DG-04/05 Shop Time independent candidate from eb151dc: configurable 8-foot allowance and verified reuse of existing slab-only/MTM rates. Local checks passed; protected hosted acceptance only; no production release. [Scope and evidence](dg04-dg05-shop-time.md).

- 2026-12-10 — DG-04/05 RELEASED independently from eb151dc as 4258f21. Reviewed compatible extension installed in Commercial Apps; all prior rates/records/security and Test environment preserved. New height default 5 minutes verified read-only. Ready / Production / Current and smoke checks passed. [Production evidence and rollback](dg04-dg05-production.md).

- 2026-12-10 — DG-01/DG-03 local foundation from 9609f68: tested accounting and candidate completed-Save guard; implementation incomplete pending estimate-reconciliation and Actual Carry decisions. No hosted changes or release. [Checkpoint scope](../production-allocations/IMPLEMENTATION.md).

- 2026-12-10 — DG-01/DG-03 integrated local candidate continued from 6f78093. Synthetic allocation/carry/recovery and build checks passed; browser/hosted concurrency pending. Deployment hold retained. [Package and limitations](../production-allocations/IMPLEMENTATION.md).

- 2026-12-10 — Consolidated production follow-up: pure signed-adjustment proposals and completion-fixture correction; read-only checkpoint/permission/legacy data review. Legacy implicit-completion transition decision pending. No runtime integration, hosted writes or release. [Transition gate](../production-allocations/CONSOLIDATED-TRANSITION.md).

- 2026-12-10 — Consolidated production architecture candidate completed locally from recovered `4a367f3` and preserved `bf49c3f`/remote `0011a4e`. Signed hour model, atomic allocation integration, Shop Time revision protection, retry handling and checkpoint retirement are implemented. Deployment hold remains; browser/hosted acceptance is pending. [Final verification and acceptance gate](consolidated-production-candidate.md). This supersedes the pending decisions/integration statements in earlier entries.

- 2026-12-11 — DG-01/DG-03 isolated hosted acceptance authorized but BLOCKED before migrations/deployment. Production remains `9609f68`; candidate `c958454`; established Test remains `00683d8`. No isolated database exists; Supabase branch provisioning requires Pro or above and returned only default-main registration metadata. Owner direction on an isolated project/eligible branching is required. [Detailed blocker report](dg01-dg03-hosted-acceptance-blocker.md). Production release hold remains.


## v1.1.0 hosted-isolation continuation — 2026-12-11

[Read-only hosted preflight and access prerequisite](2026-12-11-v110-hosted-isolation.md). Candidate runtime remains c958454; original checkpoint c06af27 preserved. Exact schema-isolation reproduction patch recovered. No hosted write or new application deployment. Production v1.0.0 remains 2715d5b. Continue after dashboard API-settings access is established; retained-schema fallback and hosted acceptance remain unverified.


### v1.1.0 resumed isolation

Personal Apps isolated predecessor/prerequisites and synthetic fixtures installed; public data/metadata fingerprints unchanged. Candidate migrations not applied. Schema USAGE blocked by automatic approval review pending explicit authenticated/service_role grant approval. No new Preview. [Detailed evidence](2026-12-11-v110-hosted-isolation.md).


### v1.1.0 isolated hosted candidate — owner-identity gate

Schema USAGE approved/applied; isolated candidate migrations, hosted SQL suites, final synthetic recovery and real lock-timeout/atomic retry checks passed. Protected candidate alpha.1 and fallback READY on independent branches. Authenticated browser/fallback rehearsal awaits explicitly approved existing Test administrator authorization; automatic review rejected that real-identity change. [Evidence and exact remaining gates](2026-12-11-v110-hosted-isolation.md). Production/stable Test/VER-01 preserved.


### v1.1.0 alpha.2 — practical acceptance ready

Owner acceptance-only identity approved/applied. Authenticated candidate/fallback browser save rehearsal and synthetic saved PDF/label previews passed. Bounded metadata RPC retains native-table ACLs. Missing sales-roster predecessor prerequisite repaired only in acceptance and generator corrected. Public43 table fingerprints unchanged. Physical phone/PWA/printing and owner practical acceptance remain. Production hold continues. [Current evidence](2026-12-11-v110-hosted-isolation.md).
## VER-01 v1.0.0 — authorized independent production release
Resumed from f2e126d; owner confirms desktop, physical phone/menu and installed Preview PWA acceptance. Production baseline verified READY at 9609f68 / dpl_B7BdA8wZRM16tWLktg8q7VUWadtg. Release contains only version label/CSS/constant, focused component cases and documentation. Preview configuration, guards and schema experiments excluded. No migrations or customer writes. DG-01/DG-03 remain held. Final deployment evidence follows in the release record.


### v1.1.0 Production — December11,2026
Owner practical acceptance and final UI corrections released. Runtime1c7b77f, READY Production dpl_EdSwEpaN248m5xb9C1ETJZg4m6nn. Five scoped migrations succeeded; all43 existing table fingerprints preserved. Read-only authenticated smoke passed. Stable Test/VER-01 retained, actual Crown correction held, physical printing outstanding. [Release evidence](2026-12-11-v110-final-corrections.md).


### v1.1.1 capacity accounting correction — December 12, 2026

Application-only correction restores completed production to assigned-date capacity consumption in the shared normalizer and destination preview. No database change, historical recalculation or customer write. [Targeted verification and release evidence](2026-12-12-v111-capacity-accounting.md).

- [v1.1.2 allocation reversibility candidate](2026-12-12-v112-allocation-reversibility.md) — Combine, Started reversal and linked deletion protection; owner accepted064e6f1 and authorized controlled Production release. See the record for observed hosted status.

### v1.1.2 — Production release verified December12, 2026

Owner-accepted064e6f1 released as runtime0c6c443, v1.1.2, READY/Production/Current deployment dpl_47ppbmnR12xPTXE1HXy1bnyibKia. Exactly one approved RPC-only migration; all47 DoorGo table fingerprints preserved. Authenticated read-only production smoke passed; stable Test unchanged. Physical phone usability remains post-release acceptance. [Release register](2026-12-12-v112-allocation-reversibility.md#production-released-and-verified) · [planning ledger](../planning/PRODUCT-DECISION-LEDGER.md).
## v1.1.4 maintenance investigation — December 15, 2026

Documentation-only checkpoint on `docs/v114-maintenance-investigation`, based on Production repository `9ec1ef5bc31c962cd555af3a13b0fa9ccfa16a73`. [Investigation report](../planning/v114-maintenance-investigation.md) and [living planning ledger](../planning/PRODUCT-DECISION-LEDGER.md#v114-maintenance-investigation--december-15-2026). Publication does not authorize implementation or release.

Verified existing Production runtime `003f51a` / `dpl_9pVALF5hvpPXUfgqq2tNwhsURAvL` READY, Production with canonical alias; Stable Test branch `159690a`, runtime `49cade4` / `dpl_2Yhxu4fMUR9atVRGsgc7AR9FvnM3` READY non-Production. Selected effective identity/scheduling/allocation functions match in isolated Production/Test projects. Stable Test's detailed baseline remains `docs/releases/stable-test-v113.md` on its existing branch; its unchanged functional acceptance is reused.

Read-only Blue Moon audit and source tracing completed; missing model payload/misleading Calendar warning, Combine eligibility, save-state removal and permission-label contrast identified. Reference SDDS Fit-to-RO result reproduced offline; sizing-policy change is not approved. Historical blank hours and exact positive Job-editor failure remain unresolved. Existing dimension parser test passed; wider reconciliation suite blocked by missing local `pdf-lib`, not reported passed. No dependencies installed, builds or deployments run. Report includes proposed recovery, decisions, migration boundaries and targeted future acceptance matrix.

Only report, planning ledger and this register are changed. No application/runtime/schema/data/permission changes; no merge to main; `vercel.json` already disables Git deployments. Remote checkpoint must be independently read back and matched before completion is reported. Existing acceptance `cb58cea`, recovery branches, Stable Test records/URL/PWA and original unfinished catalogue documentation remain retained. Physical printing/scanning still outstanding.

## v1.1.4 controlled maintenance development

Owner authorized Packages A–D from investigation 5efd8ea. [Living development register](v114/DEVELOPMENT.md) records independently recoverable packages, verification, migrations and acceptance readiness. Production release and actual Blue Moon recovery remain held. No main/Stable Test replacement is authorized.

## v1.1.4 maintenance production release — December 15, 2026

- Production serves approved runtime `2bd1488c3d0cb51fa980de4a73d32aea86c97ecc` at `dpl_5jPYvTPHZnr3KVw57J4mops2ER28`, verified Ready, Production and current at the canonical alias. Prior runtime `003f51a6a77b78079f9bea5dd0438086bcf8c730` was verified before release. The exact approved source still displays `v1.1.4-rc.1`.
- Applied the checked-in `20261216003905_v114_production_association.sql` once per environment. Supabase recorded `20261216064116` in Production and `20261216064334` in Stable Test under `v114_production_association`. Both functions were verified in each environment. Match the recorded migration name before any future replay.
- Production read-only smoke returned HTTP 200 for login, Calendar, Jobs and the manifest. The deployment-scoped runtime error query returned no results. Authenticated Production workflow acceptance was not performed during these checks.
- Stable Test branch `development/doorgo-test-environment` synchronized at `ea1d2efed4e05fd2884270a5539bd24c38725461` with its Test-only guards and the two new RPCs in its allowlist. Its existing alias resolves to Ready Preview `dpl_FGh5oqJ1XHgyA3Hba3rqsexBhHiw`. Authenticated Stable Test UI checks remain open.
- Verified retained checkpoints `86bb3779f7e0b8e6b14a9dc3ac39445818de2f02` (acceptance) and `6c7aed9ca0564b5feec313150a6ffbad592114ee` (recovery). Recovery preserves the database, both functions and new records. The rehearsal covered reads and Work Order generation. Editing/resaving through recovery remains unverified.
- No customer records or actual Blue Moon records were edited. Edge Work Order preview passed in acceptance. The ChatGPT in-app PDF pane issue remains recorded. Physical printing, label fit and barcode scanning are deferred to post-release acceptance.

## v1.1.4 post-release maintenance — December 17, 2026

- Owner approved release from Preview `4d9f702f01ead9c54b80791a887d585898d4fa81`. Includes the interior-only 4-13/16-inch stock jamb, stable Calendar refresh status, and compact standard door entry. Saved exterior jamb values and Work Order output were verified in Preview.
- Production runtime `6dd68388be3fec6abea6912d4841a2a421c48944`, deployment `dpl_GxJo7b3M9R866ZZhpYnA7pLPSvDh`, verified Ready / Production / Current at the canonical URL. Login, Calendar, Jobs and PWA manifest read-only smoke requests returned HTTP 200.
- Stable Test runtime `96db41fccc777f436fc0b10bcfc7baf84efd64d1`, deployment `dpl_3RFD9w95JDAKMZmoMN7cTffyVDLi`, verified Ready at the existing Test alias. Retained its separate data and configuration, including the existing Test stylesheet overlay.
- Prior desktop Preview checks passed, including two Calendar refresh cycles without movement, standard and custom interior/exterior entry, and the legacy exterior jamb Work Order. Phone verification and barcode scanning remain open. No migrations or customer record edits. Actual Blue Moon and prior acceptance/recovery checkpoints were untouched.

## Door Intake carry-forward — December 21, 2026

Owner accepted desktop and phone behavior in protected Preview at `0632025949ef05761e97b4efcb9e0a1aeb8485ee`. Production serves implementation commit `b0c010c14ea90cd92b803a306b1cdd328721f993`, deployment `dpl_4K1F59qGNeqSsCkjPJe2wSBx1Uhk`, verified Ready, Production and current on the canonical alias. Read-only HTTP smoke passed for Login, Jobs, New Job and the PWA manifest. No migrations or customer writes. Stable Test deployment was outside the scope of this Production-only release. Previous Production deployment `dpl_Cr1pGpZ4vSidgvNndsCMAbyjsjni` is retained.
