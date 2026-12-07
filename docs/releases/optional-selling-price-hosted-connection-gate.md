# Selling-price Preview connection gate — 2026-12-07

All five variables were found scoped to `preview/optional-selling-price`; production/Test settings were not changed. The sensitive server value was not retrieved or logged.

Checkpoint `746de9e30ad1bbe9b1aa9936142bcf198ad4c213` adds a read-only secure-build gate: validate environment identity, then GET the pinned Personal Apps Auth admin endpoint for the existing approved synthetic admin account. No account mutation is performed. The gate runs before application compilation through a deployment-only build-command override.

Vercel deployment `dpl_2byKgSeSwWZoiYXToFkeXmK8bjji` reached ERROR. The gate emitted its sanitized failure message and stopped before `npm run build`. The generic result does not distinguish environment preflight failure from server authentication rejection; it is not proof of a bad secret. No retries, browser checks or further hosted writes were attempted after failure. No usable new Preview was published.

Production remains READY at `dpl_7P2ptno9eDuWBujaA3xNmtTzi7eB` / `d5b32a9`. Existing Test alias remains on READY deployment `dpl_BcQuAybqfknEWBPPrjytx2dGELFM` / `00683d8`. No database changes were made during this connection-check task.

The new gate's narrow mocked checks passed for modern secret header handling, authentication rejection, wrong synthetic account and mixed backend rejection. Previously completed feature tests were not repeated. Next diagnosis should distinguish sanitized environment preflight and HTTP-status outcomes without exposing keys, response bodies or account information; do not redeploy until the failure is understood.

## Authorized diagnostic build

Stage-specific diagnostics were committed at `8f82cda95d72fef4af94217390151a760facec6e`. Nine mocked failure cases, safe unexpected-error redaction and a successful response passed without network calls; the isolation contract was unchanged.

Exactly one additional Preview build was initiated: `dpl_524AvWRrL2jCfHM6vZzjKxg4Kgd8`. It stopped before application compilation with: `PERSONAL SERVER CHECK FAILED [isolation_safeguard]: connection key role rejected. Application build stopped.`

This establishes that required environment variables were present, both URLs matched Personal Apps, and deployment identity passed. One of the Supabase keys failed the existing expected role/format guard before any HTTP request. The diagnostic deliberately does not identify a value; the current guard message does not identify which key variable failed. This is not evidence of HTTP credential rejection. No retry, credential changes or database operations followed.

Production and the existing Test alias were rechecked and remain on the same READY deployments listed above. No usable selling-price Preview is available. Correctly identifying the rejected key variable is the remaining diagnostic dependency; do not weaken or bypass the isolation guard.

