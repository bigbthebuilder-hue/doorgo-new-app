# Selling-price protected Preview — hosted verification

Date: 2026-12-07. Visual designs approved; physical printing and barcode scanning remain release gates. No production release authorized.

## Deployment

- Existing Vercel project: `prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR`.
- Preview deployment: `dpl_BTFPiYUUaZ7WJKJ1rXA5dTudu31D`, READY, non-production target.
- Direct URL: https://doorgo-new-g9gc0ma34-bigbthebuilder-hues-projects.vercel.app
- Deployed source: `e7a8c773738a633248b6c106ba2a5b37a1522d55`, `preview/optional-selling-price`.
- Exactly one authorized retry was made after owner replacement of the branch-specific server key. The pre-compilation read-only Personal Apps account lookup PASSED. No key/header/response body was logged. The build then completed.
- Vercel Authentication protection remains enabled, `all_except_custom_domains`. Automatic Git deployment remains disabled for this preview branch. The existing Test alias was not reassigned.

## Hosted checks completed

Real browser sign-in completed through secure credential entry; no password was exposed to the agent or stored in this report. All mutations used only synthetic quote `26e0468a-eb1b-4075-bd92-306cd2f43bbc` / reference `9999987` / customer `TEST Stock Doors - Price Acceptance`.

1. Revision 7 opened with the expected prices and identifiers. Setting a line price to 500.00 saved at revision 8 and survived a full browser reload. A different-price otherwise equivalent line remained separate.
2. A second browser tab opened at revision 7. After revision 8 saved, its stale header edit was rejected with the expected reload/review message. The successful save remained intact. This is a two-tab same-account browser check, not a claim of independent-user browser testing; independent Editor A/B database concurrency had already passed in the earlier scoped checks.
3. Explicit price removal saved at revision 9. The other line's 125.50 price remained intact.
4. Setting equivalent lines to the same 500.00 price consolidated quantities 3 + 1 into 4 at revision 10, preserving all four active individual IDs and retained ID history.
5. Editing one identified door to RH separated it, keeping 500.00 on both resulting lines; revision 11 saved. Restoring LH reconsolidated it at revision 12.
6. Batch label preview contains five labels: four priced prehung copies with distinct IDs, plus one unpriced frame-only label. Every preview label retains customer, SO reference, configuration and both Code128 barcodes. The unpriced label contains no price row. No physical print command was issued.
7. The quote remains Draft with no shop date or fulfillment booking selected. The estimated shop hours remained 1.25 through price changes and separation/reconsolidation. The earlier hosted database check confirmed no dated Production booking for this quote; it was not repeated unnecessarily.
8. Login/runtime identity is DoorGo Test, with persistent TEST ENVIRONMENT / Synthetic data only / External sending disabled indicator. Existing local exact-unpriced-image, print-dimension, barcode decoding, transaction rollback and compatibility checks were not repeated. No emails were sent.

## Preservation and release boundary

Production remains READY at `dpl_7P2ptno9eDuWBujaA3xNmtTzi7eB` / `d5b32a95ee41a38075ab0f3d2e5e12ab3839601b`. Existing DoorGo Test alias remains on READY `dpl_BcQuAybqfknEWBPPrjytx2dGELFM` / `00683d834907934b250aab5d709a113f7680e518`. No production data, environment variables, credentials, authentication settings, database routines or deployments were changed by this retry task. No additional database migration was applied.

The Personal Apps selling-price protection remains a permanent requirement when rolling application code back. Do not restore unprotected writers merely to revert the application. See [compatibility and rollback sequence](optional-selling-price-compatibility.md).

Remaining acceptance: physical 4 x 6 printing and scanning both barcodes on priced and unpriced prehung, slab-only and frame-only samples. User acceptance and explicit production authorization are required before release. Use this separate preview, not the established DoorGo Test alias.
