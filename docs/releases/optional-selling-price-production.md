# Optional selling price — production release

Date: 2026-12-07. The owner confirmed local, hosted, visual and physical acceptance and explicitly authorized this independent production release.

## Approved source and exclusions

Baseline: `d5b32a95ee41a38075ab0f3d2e5e12ab3839601b`. Approved feature source: `5fef1ed5b6dc2076c756576283930db7c29aea0e` (same tested source tree as original local `ed6a344`). It is a direct child of production and contains only optional per-unit price entry/storage, matching, labels, tests and documentation.

No merge from the development or preview branch is involved. Preview environment guards, manifests/PWA changes, connection-check scripts, test credentials, branch-specific Vercel settings and deployment holds are excluded from the production source. Existing production environment settings remain unchanged.

## Database

Verified target: Commercial Apps `lwhrhnfnuutpisfpkadb`, ACTIVE_HEALTHY. Applied only `20261207000000_protect_optional_selling_prices.sql`, SHA256 `94fd099fc3420f0777db5257c6c313dc2b6c3b460a14d081b303b2f6e09c4fe0`, identical to the tested Preview migration.

The pre-migration production create/update definitions exactly matched the tested original routines. After migration, owners/grants of both writers, unrelated public routines, table/RLS/grant metadata and policies were unchanged; job/line counts were unchanged. No tables/columns or historical data rewrites were introduced. A read-only authenticated Jobs Use capability check returned 1; the transaction was rolled back without customer-record changes.

## Application publication and verification

This record accompanies the feature-only main publication. Deployment identifiers and final runtime evidence will be appended after Vercel finishes. Publication must use the existing DoorGo project; no replacement project or production credential changes are needed. Previously completed acceptance tests are not repeated.

Before release, production was READY at `dpl_7P2ptno9eDuWBujaA3xNmtTzi7eB`. Existing DoorGo Test alias was READY at `dpl_BcQuAybqfknEWBPPrjytx2dGELFM` / `00683d834907934b250aab5d709a113f7680e518`. The separate selling-price Preview remains available at its immutable URL and is not promoted as production.

## Permanent rollback rule

Application rollback MUST retain the production selling-price database protection. Legacy ordinary edits preserve prices, while ambiguous priced structural operations fail closed. Never restore the unprotected writers merely to roll back application code. Exceptional SQL restoration requires separately approved preservation/removal, retired price-aware writers, and one reviewed locked transaction proving no prices remain. See [compatibility and rollback procedure](optional-selling-price-compatibility.md).

