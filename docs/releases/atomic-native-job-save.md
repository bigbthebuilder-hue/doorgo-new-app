# Atomic quantities and individual door identifiers — proposed migration

## Authorization and status

Approved for preparation and local tests on 2026-11-29. **Not applied to any hosted database. Production application and production deployment require separate explicit authorization.** Mobile entry remains preview-only pending user acceptance.

## Migration and application contract

`supabase/migrations/20261129000000_atomic_native_job_labels.sql` adds only `dg_update_native_job_with_labels(uuid,bigint,jsonb,jsonb,jsonb)`. No tables, columns, policies or operational rows are changed. The wrapper is SECURITY INVOKER with an empty search path. Only authenticated callers receive EXECUTE; anonymous and service-role calls are not granted. Delegated existing RPCs still enforce active user, business eligibility, Jobs Use, archive state, expected job revision, line payload validation and label compare-and-set.

The wrapper validates its label-change envelope and submitted-line membership, calls the existing aggregate update, applies existing compare-and-set label operations, then returns a fresh authorized aggregate. PostgreSQL commits all operations together or rolls all back, including transactional trigger/history effects. Exceptions propagate; there is no fallback to two sequential client writes. Existing RPC bodies/grants are unchanged. The job revision advances exactly once through the existing update.

Application saves that change both job specifications/quantity and existing label metadata send one RPC with explicit expected label values. Label-only saves retain the existing API and behaviour. Ordinary saves with no label changes retain the old aggregate RPC. New jobs retain existing idempotent creation, which inserts their initial metadata atomically. Missing extension or conflict fails closed and retains editor input. A response lost after commit requires reopen/revision reconciliation; automatic reapplication cannot duplicate quantities.

## Compatibility and identifiers

Existing null/missing label metadata is interpreted by the existing mapper and compare-and-set contract. Product Code and slab SKU remain genuine product distinctions/barcodes. Per-copy location IDs append during consolidation; selected-copy removal/separation keeps remaining active IDs in order and retains removed IDs in inactive positions. No bulk rewrite or reinterpretation of historical records is performed. Old application callers remain supported by the original RPCs.

## Verification

Run `node scripts/verify-atomic-native-job-labels-local.mjs /absolute/test-only/node_modules/@electric-sql/pglite/dist/index.js`. PGlite is installed outside application dependencies. The test constructs a fresh disposable database from the repository's base schema, effective corrected update definition, business-access helper and label migrations; it then applies only the proposed additive wrapper. It exercises real PL/pgSQL transaction failures, quantities and IDs, selected removal/separation/configuration, stale revision and stale-label conflicts, permission and business gates, lost-response retries, product metadata and rollback. It does not certify the complete hosted migration/trigger chain. PGlite interleaves competing edits on one connection; true simultaneous independent-session lock contention remains an isolated hosted/backend acceptance check.

Application tests cover single-RPC routing and no sequential label call for combined saves. Browser checks cover acknowledgement/failure/selection and navigation. Existing sizing/production document regressions remain required.

## Preview dependency and rollout

An authenticated writable preview needs an isolated Supabase development database containing the approved extension and existing DoorGo schema/auth configuration. A Vercel Preview environment pointing at the production Supabase URL cannot test this extension safely without a production migration; stop rather than apply it there. Do not create paid projects/branches or change shared production settings without separate approval. Read-only UI or synthetic component verification does not count as an authenticated transactional preview.

Before hosted application, inspect the target's effective functions, grants, migration baseline and environment isolation. Confirm all three delegated RPCs exist with their expected security and revision/CAS behaviour. Apply to the isolated target only after that target is explicitly authorized. No production SQL or customer-data test is authorized here.

## Rollback

First stop/revert preview callers of the optional wrapper. Then run `scripts/rollback-atomic-native-job-labels.sql` on the separately authorized target. It drops only the new function; old RPCs, stored IDs, quantities, product metadata, history and permissions remain. Do not delete or reverse successfully saved user records. If a client still calls the dropped wrapper, it fails closed rather than performing a partial update.

## Read-only hosted compatibility evidence — 2026-11-29

A catalog-only SELECT against Commercial apps confirmed the existing aggregate, label and read RPCs are postgres-owned SECURITY DEFINER functions with empty search paths and the business/Jobs authorization gates. The aggregate contains the expected revision guard and individual-ID/slab-SKU preservation; the label RPC contains the expected compare-and-set guard. The new wrapper is absent. No operational records were read or written and no migration was applied. Branch discovery returned no development branches; connected project metadata contains no isolated DoorGo preview project. This establishes the expected production predecessor contract, not authorization to change that database or evidence of a configured preview backend.
