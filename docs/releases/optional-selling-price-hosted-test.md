# Optional selling price — hosted test checkpoint

Date: 2026-12-07. Visual designs approved; physical printing and scanning remain pending. No production release is authorized.

## Recoverable source

- Production baseline: `d5b32a95ee41a38075ab0f3d2e5e12ab3839601b`.
- Feature commit: `5fef1ed5b6dc2076c756576283930db7c29aea0e` (same source tree as locally tested `ed6a344`).
- Separate preview overlay: `efaffc1535d7602c8a0bf40609a0f77998448a68`, branch `preview/optional-selling-price`. The feature is its parent; test infrastructure is outside the production feature commit.
- Automatic Git deployment is disabled by this preview branch's `vercel.json`. The raw feature branch has not been published as a deployable ref, avoiding inherited production-backed Preview credentials.

## Personal Apps database

The reviewed `20261207000000_protect_optional_selling_prices.sql` was applied only to `pxklvpkngpyglrgiwmwy`. No columns or tables were added. Existing create/update routine signatures, owners and grants remain compatible. The new capability RPC requires authenticated Jobs Use permission.

Before/after checks confirmed unchanged existing native door-line rows, table/RLS/permission metadata and unrelated public routines. No Commercial Apps migration was applied.

Hosted tests used a new synthetic stock quote only: job `26e0468a-eb1b-4075-bd92-306cd2f43bbc`, reference `9999987`, customer `TEST Stock Doors - Price Acceptance`. Existing Test jobs were not altered.

Passed through the real database routines and actual adapter-generated inputs:

- Two concurrent database sessions using Editor A/B claims: one save succeeded, the competing revision was rejected.
- Price persistence, quantity increase, individual separation and restoration/reconsolidation, preserving identifiers and retained history.
- Explicit price removal; different-price consolidation rejected; legacy omitted-price saves preserve stored prices.
- Deliberate late barcode conflict rolled back all price/job changes; invalid synthetic split identifier also rolled back completely, then passed with a valid identifier. No application fix was required.
- Viewer/anonymous access denied. These are database-role checks, not a claim of hosted browser authentication.
- Synthetic Draft quote has no shop date and no dated Production bookings.

Local compatibility, TypeScript, build, targeted component and actual output tests were already completed; not repeated unnecessarily. Unpriced prehung/slab/frame label samples were pixel-identical to the production baseline. PDF dimensions and raster barcode decoding passed; physical checks remain outstanding.

## Preview isolation and hosted status

The owner supplied the branch-specific Personal Apps server key securely. The read-only server authentication gate now passes, and the separate protected Preview is READY. All five variables are scoped to `preview/optional-selling-price`; the existing Test branch and production settings remain unchanged. See [hosted verification and physical acceptance gates](optional-selling-price-preview-verification.md) for the direct URL and browser results.

## Permanent rollback requirement

Application rollback must retain the database protection. Restoring the old unprotected routines while any selling prices remain is unsafe. Use the documented restoration preflight and reviewed locked sequence only after proving all prices are absent and all price-capable writers retired. Do not run a database rollback merely to revert application code. See [compatibility and safe release sequence](optional-selling-price-compatibility.md).
