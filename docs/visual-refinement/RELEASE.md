# DoorGo visual refinement - release proposal

**Status: approved, committed, deployed and production-verified. Physical-device checks remain explicitly unverified.**

Baseline: production `b630431e9f2e8dcde83e7ed910216bcb87254ff4`; local branch `feature/visual-refinement-branding`; no commit, push, merge, deployment, migration or hosted operational write performed. Vercel production project/domain/branch are recorded in [AUDIT.md](AUDIT.md). Prepared asset revision: `doorgo-v2-offwhite-2026-11-28`.

## Result to review

Warmer shared neutral surfaces, soft-white work areas, restrained stone/blue-grey contrast and unchanged navigation/layout. The original artwork-16 master hash was verified against both the individual original and the central Phase1 archive. Versioned opaque PWA, separate maskable, Apple, PNG favicon and ICO assets plus a transparent internal mark are prepared. The flat print mark is intentionally retained. A streamed server-renderable startup fallback and recoverable route error replace empty pending content; no timers, misleading percentages or auth changes.

Screenshots are from actual source components at 1440, 820 and 390 pixels. Four before/after sets cover Jobs/Door Input, Calendar, Production Board and the actual Carry Checkpoint entry form. Startup and optimized-build login have three after screenshots each. Existing fixtures use fictional records; these are not authenticated production screenshots. Mobile Job Lines and operational dialogs also retain coverage in the existing regression set. Live protected Production Board and Carry Checkpoint redirected this session to login; the complete authenticated server pages remain unverified.

## Checks actually completed

| Check | Result |
| --- | --- |
| npm ci | Passed; lockfile/dependencies unchanged |
| npm run lint | Passed, 0 errors; 2 existing anonymous-default-export warnings in Calendar config files |
| npx tsc --noEmit | Passed |
| npm run build | Passed, optimized Next.js 16.2.10 build |
| node scripts/verify-visual-refinement.mjs | Passed: literal functional-colour rules, selected auth/PDF sources unchanged, manifest installation identity, PNG dimensions/opacity, internal alpha, ICO RGBA frames, maskable safe circle, text contrast, no startup timer/progress |
| Startup component browser tests | 4 passed: 3 viewports, reduced motion, icon bytes and safe retry |
| Visual screenshot component tests | 12 passed after changes, same 12 passed against production source for before screenshots |
| Calendar stability regression | 12 passed, including narrow Needs Attention controls and move/edit behaviour |
| Optimized-build HTTP/browser check | Passed with isolated localhost Supabase configuration: streamed fallback in initial HTML, removed when login resolves, protected checkpoint redirect, real image/manifest URLs, login at 3 widths |
| Existing broad browser selection | 36 passed, 17 failed |
| Same browser selection on untouched b630431 | Same 36 passed and same 17 failed; exact failing-test names compared in regression-comparison.json |
| Capacity contract, board capacity, Calendar presentation, glass unit builder, hinge contract | All 5 verifier commands passed |
| Historic desktop-shell static verifier | Failed on an unchanged outdated Jobs grid assertion; baseline also fails there. Only its approved-logo expectation was updated in this branch. |
| Historic light-theme/card-click static verifier | Fails on missing prefers-color-scheme media expectation; production baseline also fails identically and explicitly uses light-only policy |
| Auth runtime contracts | All 7 passed: access matrix, redirect, messages, login, logout, password setup and public environment |
| Historic Phase2F-C1 auth static gate | Fails on its historic RPC restriction on current application source; baseline also fails. Auth source and actual runtime contract checks are separately verified. |
| Diagram-preference contract | Fails on enabled saved-preference row group; identical failure reproduced at production baseline. No PDF/geometry source changed. |

The browser selection was: desktop-shell, light-theme, door-line-comparison, glass-calculator-print and shop-date-capacity specs. Baseline failure parity establishes no newly failing test in this selection; it is not a claim that those 17 workflows are healthy. Broadly repairing historical expectations or business logic is outside this visual scope. A failed verifier initially left generated JavaScript that ESLint scanned; that temporary output was removed before final lint. Initial browser-download/runtime setup and ICO encoding failures were corrected before the passing final runs.

## Remaining release gates

Review the actual screenshot PDF, palette/assets and implementation diff. Review the unchanged-baseline test failures and decide whether existing evidence is sufficient or a separate test-maintenance task is required. Do not characterize this branch as an all-green regression release.

Before production approval, use a suitable authenticated test session to verify existing/restored sessions, mandatory-password routing, permissions and complete Calendar/Production Board/Carry Checkpoint/Staff Away/Admin workflows. Check real delayed-network startup and route-error recovery. On Android and Apple, inspect ordinary/maskable/touch icons in a fresh installation and an existing installation; check standalone launch, safe update, preserved session/data and launcher refresh. Full OS splash timing, authenticated startup timing and physical-device icon propagation are unverified. No service worker, offline caching or forced reload was introduced. Do not clear storage as an icon-refresh remedy.

Print the standalone calculator and a realistic saved work-order PDF. Automated print checks and unchanged PDF source are supporting evidence, not physical print acceptance.

## Proposed release sequence after approval

1. Recheck production/main and any changes since b630431. Reconcile only approved visual changes on the reviewed baseline and rerun affected checks. Preserve unrelated work.
2. Pin the reviewed screenshot/assets revision and confirm acceptance of remaining gates. Confirm the reviewed DoorGo supplement in the central branding library; preserve its original and other apps.
3. Only with separate explicit authorization, commit/publish the reviewed isolated change and follow DoorGo's existing main/Vercel release path. No SQL or environment/auth changes are part of this release.
4. Confirm the deployed source SHA, stable production domain, manifest/icon content types, startup/login and authenticated operational/print smoke checks.
5. If rollback is needed, restore Vercel's previously approved production deployment `BokZjk3WvTZoJQKtZfMaCfA7jfAb` and the prior application revision. No database rollback is needed. Keep old asset URLs available and allow OS launcher caches to update naturally.

Do not deploy merely because the visual direction was approved. Implementation screenshots, test results and this proposal still require review and production-release approval.

## Final acceptance authorization received

The user approved the implementation review and authorized commit/deployment once required checks pass, with no unrelated historical-test repairs. See [current acceptance checkpoint](release-acceptance/STATUS.md). Deployment approval no longer needs to be requested again; authenticated acceptance is presently blocked on secure sign-in, and physical-device checks require user participation.

Authenticated and print acceptance has now resumed and passed for the available account and rendered outputs; see the latest acceptance checkpoint. Remaining physical-device checks are explicitly unavailable rather than silently treated as passed. Historical failures are retained unchanged under the user’s release instruction.

Published through PR #9 at production merge `fb9db8b3196754ee67de23603155cebec33bf6b0`. Vercel production deployment `Ce1cbLmWXKpPp5wQnVk11btMHhZp` is Ready and assigned to the existing domain. Available authenticated/session/colour/PDF checks passed after deployment. See [completed release evidence](release-acceptance/STATUS.md). Historical baseline failures remain unchanged.
