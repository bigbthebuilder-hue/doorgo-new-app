# Optional selling price — local implementation and release gate

Historical local compatibility evidence, based on production `d5b32a95ee41a38075ab0f3d2e5e12ab3839601b`. Subsequent hosted, visual and physical acceptance passed and the owner authorized independent production release on 2026-12-07. See the [current production release record](optional-selling-price-production.md). The local-only statements below describe the original test stage; the permanent rollback requirements remain in force.

## Approved behaviour

One optional selling price per unit is edited in Door Input or Job Lines. Blank means no price; zero is an explicit $0.00. Canonical decimal text has two decimal places, is nonnegative, and is bounded at 9,999,999.99. There is no tax, discount, currency conversion, line total, inventory system or generic template mechanism. Price does not carry into the next new-door default. Duplication and individual separation retain the value but reset the new identity's conflict baseline. Whole-line and inline edits persist through the existing explicit Job save.

The existing 4 × 6 generator adds one prominent price paragraph only when a price is present. Existing customer, SO/DoorGo reference, product descriptions, quantity selection, optional notes and both barcode encodings remain intact. Unpriced sample images match `d5b32a9` pixel for pixel. Frame-only samples use the existing Frame Only description, not a speculative new configuration selector. Work-order rows, frame geometry, production hours and scheduling ignore selling price.

## Why JSON-only was unsafe

The archived production adapter's ordinary notes save omits unknown price JSON for Interior/Exterior × Prehung/Slab Only. Read-only Commercial routine inspection confirmed the old aggregate save preserves only the four identifier/barcode keys, not price. The offline probe is pinned to the archived production commit, not the modified working code. No production priced records were created or lost during that probe.

## Prepared database extension

`supabase/migrations/20261207000000_protect_optional_selling_prices.sql` adds NO tables or columns, rewrites NO historical rows, and retains existing routine signatures/ACLs. It patches only `dg_create_native_job` and `dg_update_native_job`, and adds authenticated Jobs Use capability reader `dg_selling_price_contract()` returning 1. Existing transactional wrapper and label CAS routines are unchanged.

Stored price: `dg_native_job_lines.glass_calc.sellingPrice`, a canonical string. No metadata means unpriced. The adapter extracts price before exposing geometry and separately retains the server-returned `sellingPriceExpected` baseline in application state; that baseline is not stored as manufacturing data.

Initial creation uses validated price JSON. Subsequent changes use transient `glass_calc.sellingPriceChange = {expected, value}` within the existing aggregate payload. The database removes this envelope before storage. The expected value must equal the locked current price; null explicitly clears. Omitting the envelope preserves the current stored price. Raw JSON omission, replacement or null is not a clear instruction. New clients check the capability BEFORE a priced create/update, including clearing a prior price; without it no priced write occurs.

After the original authentication/profile/job lock and revision checks, the patched writer locks the job's existing lines. Legacy ordinary edits retain price. Legacy quantity/status changes to priced lines, omitted active priced lines, or unapproved raw price assignments fail closed. Price-aware operations supply explicit per-line expectations. Each newly merged source must have receiving quantity increases at the same final price, including the unpriced group when a priced job is involved. Distinct prices cannot silently be redistributed by consolidation. Existing line identity, ownership, archive/tombstone, quantity, barcode/individual-ID CAS and transaction checks remain authoritative.

A later barcode conflict rolls back prior aggregate, price, quantity and trigger changes. No helper flag, client-controlled GUC, service key or permission bypass is introduced. Existing old clients may show their generic save error for blocked structural edits; they cannot silently lose prices. The new client shows price-specific conflict/review messages.

## Local evidence and reproducible commands

- `node scripts/verify-selling-price-legacy-compatibility.mjs` reproduces the old omission using archived `d5b32a9` sources, with no network or database.
- `node scripts/verify-selling-price.mjs`: canonical values and invalid prices; automatic/manual matching; split and retained IDs; actual adapter capability gate, expected/value JSON, fresh reopen, explicit clear and failed save; unchanged frame geometry, work-order rows and estimated hours.
- `node scripts/verify-door-label-save-contract.mjs` and `node scripts/verify-door-entry-consolidation.mjs`: existing adapter, barcode/label/ID saves and line workflows.
- `DOORGO_LOCAL_PGLITE_MODULE=/absolute/path/to/pglite/dist/index.js node scripts/verify-selling-price-database.mjs`: real disposable PostgreSQL execution, no hosted URL/credential. Uses the preserved `c31fa773d3f12c58833fea4dab4cdf0767cf1191` baseline/catalog/fixtures via read-only `git show`, leaving test infrastructure out of this production feature branch. If that fixture commit is not present, fetch that exact development checkpoint before running; the runner itself performs no network access. Install PGlite 0.3.14 outside application dependencies or reuse the existing development-validation installation.
- The database test covers omission vs clear; aware increase/split/same-price merge; rejected different-price merge and ambiguous legacy edits; stale revision/price; invalid amounts; failure after aggregate during barcode CAS; unchanged line rows/table columns across migration; preserved ACLs; viewer denial; actual unscheduled priced quote creation; application-rollback payload safety. It then explicitly clears all synthetic prices before verifying local restoration of the captured original function definitions.
- `DOORGO_CHROMIUM_PATH=/path/to/chromium npx playwright test -c playwright-selling-price.config.ts --workers=1`: desktop 1600, tablet 900 and phone 390 inline edits, final Save consolidation, remount/reopen, no horizontal overflow and failed-save retry. Four browser tests passed.
- `npx tsc --noEmit`; `npm run build`: passed. Build used local-only placeholder keys against the Personal URL, not production credentials; no authenticated database calls. Initial runner failures from a missing system Chromium binary and cross-worktree node_modules symlink were resolved locally, without dependency or application configuration changes.
- `DOOR_LABEL_BROWSER=/path/to/chromium node scripts/generate-selling-price-label-review.mjs`: actual generator, 8 cases / 9 pages, every page exactly 288 × 432 pt, no unintended continuation, clipping or details/barcode overlap. Three unpriced configurations match production pixels; all barcode SVG symbols match production. The review includes priced/unpriced prehung, slab-only and frame-only; two identified copies; zero/no barcode/DoorGo reference; long identity/notes and a high price.
- Independent ZXing decoding of all PDF pages rasterized at 203 dpi recovered all 16 expected Code 128 symbols. This is not physical printer/scanner acceptance. Run the committed raster verifier with externally installed PyMuPDF, Pillow and zxing-cpp.

Limitations: PostgreSQL tests use a disposable single-connection engine with local Auth stand-ins (and a SHA-256 compatibility shim for pgcrypto); they do not certify hosted Auth, real concurrent sessions or two physical devices. Browser saves use the existing synthetic transport; actual database transaction coverage is separate. No hosted acceptance is claimed.

## Stock quote workflow

The real create RPC saved a Draft named TEST Stock Doors Quote with a numeric quote/SO reference, price and a nonzero shop-hours estimate, without a Shop Date or dated Production booking. Saving can therefore retain the quote without allocating dated production capacity. Do not set Shop Date, delivery/pickup dates or schedule it merely to print labels. This does not disable normal scheduling for jobs intentionally scheduled later. No special customer-name rule or stock inventory is added.

## Safe release sequence — NOT authorization to execute

1. Review this feature diff and exact migration against current production; preserve the current production deployment and effective definitions, owners and ACLs of the two patched routines. Check version/signatures/anchors and stop on drift. No broad migration replay or historical record export.
2. Obtain explicit permission to apply ONLY this migration to Personal Apps. Verify pinned project `pxklvpkngpyglrgiwmwy` and retain other applications, RLS and Auth settings. Apply it before any priced hosted save.
3. Prepare a separate protected preview from the production feature plus a separate test-only isolation overlay. Verify the independent deployment/branch identity, all five Personal connection variables, TEST indicator/PWA identity, external-send restrictions and a narrowly updated test RPC allowlist for `dg_selling_price_contract`. Do not weaken the current guard, enable unrestricted automatic deployment, reuse production credentials or modify the existing Test alias/deployment.
4. Complete hosted price and transaction checks, visual acceptance and physical print/scanning. Only then request explicit production release authorization.
5. With that later authorization, install the independently compatible database protection before deploying the feature. Old unpriced production jobs remain unchanged. New application price writes require the capability. No unrelated development branch merge is needed.

## Rollback

Roll the application back first and KEEP the price-protection migration installed. Old applications may not display price, but normal edits retain it; unsafe structural edits are rejected. Never remove the database protection while priced records exist. The optional SQL-restoration preflight blocks when any stored price or migration-only transient data exists. Only after an explicitly approved preservation/removal procedure may the previously captured exact routine definitions/owners/ACLs be restored and the capability function dropped. That exceptional SQL restoration must use one reviewed transaction with a lock on the DoorGo line table, recheck that no prices remain under the lock, and remove the capability atomically with routine restoration; a separate earlier preflight is not race-free authorization. Retire price-aware writers first. Do not delete jobs, clear prices in bulk, reset the database or replay historical migrations as rollback.
