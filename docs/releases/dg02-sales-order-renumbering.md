# DG-02 — Sales Order renumbering (prepared locally)

Production release authorized and verified on 2026-12-10. The local preparation/pending-authorization statements below describe the earlier implementation stage and are superseded by [production release evidence](dg02-production.md). Hosted acceptance is preserved at checkpoint 455e1a6; owner accepted independent-browser revision protection. Actual Vectis correction remains for the owner through normal header Save; no real job was changed by the release.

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

The existing normal header payload, including older clients, gains the database correction. Application changes only explain conflict/review errors. Apply only after hosted approval and target-definition review. Reuse established Personal Apps isolation through a separate Preview overlay; keep test infrastructure out of this production feature branch and preserve the existing Test alias. No new public RPC allowlist entry is needed. No hosted changes are authorized by this local preparation.

## Verification results

- `node scripts/verify-dg02-adapter.mjs` — passed: normal Save, corrected SO/unchanged PO payload, all four safe error paths.
- `DOORGO_LOCAL_PGLITE_MODULE=/absolute/path/to/pglite/dist/index.js node scripts/verify-dg02-database.mjs` — passed in disposable PostgreSQL. Reuses preserved synthetic baseline/catalog `c31fa773...`, atomic-label and permanent selling-price migrations. Runner accepts no hosted URL/credential and makes no network requests.
- Database cases: synthetic `21904` → `2044820`, PO `21904`, January 7 delivery; IDs/quantity/individual IDs/barcodes/price retained; completed production/delivery preserved without replacement; old audit preserved/new audit appended; stale revision and late barcode-CAS complete rollback; Job/Calendar/portion conflicts; linked-clear rejection; same-family backorder preservation/cross-family refusal; viewer and direct-helper denial. Migration does not rewrite existing Job rows. Existing writer, price and identity definitions/ACLs are compared unchanged.
- `npx tsc --noEmit --pretty false` — passed.
- `npm run build -- --webpack` — passed using placeholder keys and unreachable localhost URLs, no production credentials. No dependency changes.

The local database uses established synthetic Auth stand-ins; PGlite serializes connections. Hosted authentication, independent PostgreSQL-session concurrency and real browser Save/reopen are not claimed. Previously completed acceptance suites/root-cause investigations were not repeated.

## Remaining acceptance and rollout

After approval: verify/apply the migration to isolated Personal Apps, prepare a protected Preview with the established branch/project/database guards, and test synthetic normal header Save/reopen, conflicts and two-session races. Preserve the existing DoorGo Test alias. Production migration/deployment and correction of actual Vectis remain separately unauthorized.

## Rollback

Application rollback may retain this compatible migration. If DG-02 database rollback is authorized, restore only the captured pre-DG-02 synchronization definitions in one reviewed transaction, drop the renumber trigger, then its private helper, retaining owners/grants. Do not reverse approved data or delete audit history. Never remove/replace permanent selling-price protection or writers as part of DG-02 rollback.

## Model metadata

The execution interface does not expose the actual model identifier or reasoning-effort setting. Neither is inferred. No sub-agents were used.
