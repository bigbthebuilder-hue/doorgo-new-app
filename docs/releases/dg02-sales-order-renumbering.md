# DG-02 — Sales Order renumbering (isolated hosted acceptance)

Baseline: production `c25fa90f145a3629a7885a1c8b9601f42f7dd6d1`. Branch: `feature/dg02-sales-order-renumbering`. Local implementation complete; isolated hosted acceptance authorized on 2026-12-10. Actual Vectis correction and all production changes remain unauthorized. DG-01/DG-03 are outside scope. Hosted results are tracked separately.

## Existing Save, one transaction

The Job header and aggregate Save protocol are unchanged. A private AFTER UPDATE trigger runs after the existing permission/revision-checked Job update and before synchronization. It locks the linked portions/appointments, serializes target renumber operations, checks conflicting identities, updates the authoritative primary portion/family and Calendar identities, and appends an audit event. IDs, portion membership, door lines, PO, dates and completion markers are not rewritten by the renumber operation.

Existing identity guards remain enabled and unchanged: they validate Calendar identity against the updated portion and Job. No client flag or session-setting bypass is introduced. The helper uses SECURITY DEFINER with an empty search path and no public/anon/authenticated/service-role EXECUTE grant. Parent authentication, business access, Jobs permissions, revisions, selling-price and barcode CAS protections remain authoritative.

Audit uses the existing `dg_calendar_edit_events` store, key `job:<UUID>`, kind `job_identity`: old/new SO, family, revision and portion ID. Existing events/snapshots are preserved. A later line or barcode failure rolls back the header, linked identities and new audit together.

Two narrow synchronization guards prevent a renumber from creating replacement completed appointments when scheduling fields are unchanged. Ordinary Save/completion behavior is unchanged: this does not fix the general DG-03 issue. Explicit scheduling changes still use existing scheduling behavior.

## Production allocations and genuine backorders

The portion/family checks concern genuine BizTrack fulfillment/backorder identities only. They neither count nor create production allocations. Renumbering updates every existing production booking linked to the same internal Job ID; multiple production records do not activate a backorder restriction. Future DG-01 must keep production allocations separate from `dg_fulfillment_order_portions` and replace the existing one-open-production constraint within its own scope. No production splitting or constraint change is implemented here.

## Conservative guards

- Reject target SO conflicts with another Job, active order portion or unrelated nondeleted Calendar identity.
- Reject clearing an established linked order or inconsistent existing links; do not detach records to force success.
- Retain additional backorders' established numbers. Same-family changes may proceed when unambiguous. A cross-family change with additional portions needs a separately reviewed coordinated plan; do not guess replacement backorder SOs.
- Existing immutable legacy-transfer provenance rules are not overridden.
- Errors use existing Save presentation; no new screen or public endpoint.

## Prepared migration and deployment boundary

`supabase/migrations/20261208000000_atomic_sales_order_renumbering.sql` adds one private trigger/helper and narrowly patches the two existing synchronization routines. No new tables/columns or historical rewrites. Unexpected security contracts/source anchors abort the whole migration. Writer signatures, owners/grants, price protection and identity-guard definitions are unchanged.

The existing normal header payload, including older clients, gains the database correction. Application changes only explain conflict/review errors. Hosted test authorization on December 10 allowed the reviewed migration in Personal Apps only. A separate protected Preview overlay keeps test infrastructure out of the production feature commit and preserves the established Test alias. No new public RPC allowlist entry is needed. Production changes remain unauthorized.

## Verification results

- `node scripts/verify-dg02-adapter.mjs` — passed: normal Save, corrected SO/unchanged PO payload, all four safe error paths.
- `DOORGO_LOCAL_PGLITE_MODULE=/absolute/path/to/pglite/dist/index.js node scripts/verify-dg02-database.mjs` — passed in disposable PostgreSQL. Reuses preserved synthetic baseline/catalog `c31fa773...`, atomic-label and permanent selling-price migrations. Runner accepts no hosted URL/credential and makes no network requests.
- Database cases: synthetic `21904` → `2044820`, PO `21904`, January 7 delivery; IDs/quantity/individual IDs/barcodes/price retained; completed production/delivery preserved without replacement; old audit preserved/new audit appended; stale revision and late barcode-CAS complete rollback; Job/Calendar/portion conflicts; linked-clear rejection; same-family backorder preservation/cross-family refusal; viewer and direct-helper denial. Migration does not rewrite existing Job rows. Existing writer, price and identity definitions/ACLs are compared unchanged.
- `npx tsc --noEmit --pretty false` — passed.
- `npm run build -- --webpack` — passed using placeholder keys and unreachable localhost URLs, no production credentials. No dependency changes.

The local database uses established synthetic Auth stand-ins; PGlite serializes connections. Hosted authentication, independent PostgreSQL-session concurrency and real browser Save/reopen are not claimed. Previously completed acceptance suites/root-cause investigations were not repeated.

## Hosted acceptance — December 10, 2026

The exact prepared migration was applied only to Personal Apps (`pxklvpkngpyglrgiwmwy`) after checking target routines and isolation. Existing writer/price contracts, ACLs, unrelated routines, tables/RLS/grants and pre-existing Job/line/Calendar/production row hashes were unchanged. No shared Auth settings, accounts, credentials or environment variables were changed.

Protected Preview: https://doorgo-new-pnatueqq2-bigbthebuilder-hues-projects.vercel.app — Ready, deployment `dpl_2barNE1fNnHo9uGuWHWP1MPA8adA`, source `dbf3c22c40b879440e6a8029fba16af349b7faa3`. Reused the existing protected `preview/optional-selling-price` acceptance lane and its Personal Apps variables; Git automatic deployment stays disabled. The prior immutable selling-price deployment remains available. Established `doorgo-test` alias remains on `dpl_BcQuAybqfknEWBPPrjytx2dGELFM`. Production remains Ready at `c25fa90` / `dpl_nE3bX4shEynUH77Ktq4HXUritBNR`.

The production-only feature tree is preserved in commit `96c8871412e88681fa725bde18378bf3ce0f0fa1`, an ancestor of the safe Preview branch. A raw feature branch ref was not published because its inherited generic Preview settings would not provide the test isolation overlay. Preserve this separation for any future production release.

Authenticated browser acceptance used fresh synthetic Job `bffc9c0e-ce7e-40ce-90c9-7cd695a609e7` (TEST DG02 Vectis - Synthetic), not actual Vectis. Normal header Save changed 21904 to 2044820, and a fresh reload confirmed persistence. PO 21904, January 7 delivery, completed January 5 production booking, all internal IDs, quantities, per-copy/retained identifiers, barcodes, selling price 125.50, geometry and completion history were preserved. The job finishes at SO 2044820, revision 6 after the session tests. A separate synthetic conflict Job owns 9999160; UI validation refused it and the database also rejected it.

Two distinct PostgreSQL sessions under existing Editor A/B identities each tested the same expected revision: one save succeeded and the other returned `native_job.stale_revision`. A deliberately stale real browser session likewise displayed the reload/review conflict message. A late label CAS failure and an SO conflict left the complete Job/link aggregate unchanged. Four successful renumbers appended four audit events; failed saves added none.

The connector serialized parallel requests, including a test that held its transaction for 12 seconds. Therefore **simultaneous lock contention is not certified**. SQL checks used authenticated-role JWT claims, not two independent browser HTTP logins. Remaining manual acceptance: two signed-in browser sessions at the same revision, save competing SO corrections simultaneously, confirm one winner/one reload conflict and unchanged linked identities. Use only the synthetic Job and return it to SO 2044820.

Sanitized evidence is in [dg02-hosted-acceptance.json](dg02-hosted-acceptance.json). Captured pre-migration test synchronization definitions and scoped, unexecuted rollback are in `supabase/rollback/20261208000000_dg02_test_rollback.sql`. No production migration/deployment or actual Vectis correction is authorized. No DG-01/DG-03 implementation was started.

## Rollback

Application rollback may retain this compatible migration. If DG-02 database rollback is authorized, restore only the captured pre-DG-02 synchronization definitions in one reviewed transaction, drop the renumber trigger, then its private helper, retaining owners/grants. Do not reverse approved data or delete audit history. Never remove/replace permanent selling-price protection or writers as part of DG-02 rollback.

## Model metadata

The execution interface does not expose the actual model identifier or reasoning-effort setting. Neither is inferred. No sub-agents were used.
