# DoorGo Testing and Release Discipline

## Test priorities
Automated coverage should be strongest around:
- canonical configuration parsing and legacy compatibility
- repeated sidelight/transom calculations
- slab, jamb-leg, frame, and cut calculations
- B.P. finished-opening behavior
- hinge normalization and printing
- preflight states and acknowledgements
- identifier and filename precedence
- permissions and absence of manager fallback
- production booking capacity, reserve, override, and duplicate prevention
- scheduling move safety and anchor protection
- PDF pagination and omitted-line regressions

## Change process
1. Confirm branch, checkpoint, and clean/dirty state.
2. Define goal, rules, out-of-scope items, and definition of done.
3. Inspect current implementation and existing tests.
4. Implement the smallest coherent change.
5. Run targeted tests, then broader tests appropriate to the risk.
6. Review the diff for unrelated changes and duplicated logic.
7. Provide manual acceptance steps.
8. Commit only when requested.
9. Do not push, merge, deploy, migrate, or perform hosted writes without explicit approval.

## Risk-based review
Use a separate review pass for:
- calculations
- permissions
- scheduling or hosted writes
- migrations and RLS
- PDF generation
- authentication
- destructive or irreversible operations

## Manual acceptance
Where relevant, test:
- desktop and phone layouts
- light and dark themes
- dedicated light print output
- read-only versus use permissions
- draft and confirmed states
- saved, dirty, and save-failure states
- preview, download, print, and future Send consistency when Send is implemented
- realistic multi-line door jobs and edge configurations

## Visual refinement acceptance

For the 28 November 2026 visual branch, follow the [release proposal](visual-refinement/RELEASE.md). Before production approval review actual screenshots, functional-colour/source checks, production-build results and explicitly separated baseline test failures. Use `node scripts/verify-visual-refinement.mjs`, `node scripts/verify-startup-browser.mjs`, and the startup/visual Playwright configurations. The latter use fictional component fixtures; the built-route check uses isolated localhost configuration and no hosted service.

Check desktop/tablet/phone, existing/fresh PWA installations, Android/Apple mask/touch artwork, resumed sessions, mandatory password routing, network failure/retry and clean white print/PDF output. Physical installation and authenticated checks cannot be replaced by static token assertions. Keep manifest identity and URL stable, preserve storage/sessions, and do not force reload active edits to refresh branding. No database migration belongs to this release.

The approved visual release was committed, merged and production-verified at `fb9db8b` via PR #9. Live authenticated read paths, preserved sessions, exact Calendar colour comparison and rendered saved-work-order PDF passed. Additional print selection passed 12 scenarios; its one saved-preview fixture failure also reproduces at b630431. Historical failures were not repaired. Physical Android/Apple/printer verification remains explicitly unavailable. See the [release record](visual-refinement/release-acceptance/STATUS.md).

## MC-01 dedicated phone Calendar — acceptance candidate

Prepared on `feature/mc01-phone-calendar` from production fb9813a. Not committed, pushed or deployed. Review `docs/mc01/REVIEW.md`, its eight actual fixture screenshots and `docs/mc01/TEST-RESULTS.json` before release authorization. Scope: phone Calendar presentation/state, shared capacity-aware Calendar date editing and existing authorized site-field projection. Tablets/desktops retain their full Calendar; no database migration, dependency change, branding correction or manufacturing calculation change.

Acceptance evidence: 13 phone browser passes, 66 existing Calendar-suite passes, two baseline-reproduced Note/PDF fixture failures, and one intermittent observer failure that passed three isolated reruns. The operational-permission verifier's Next revalidatePath context failure also reproduces at baseline. Dedicated server capacity and seven existing auth/session contract groups passed, as did lint (two existing warnings), type-check and optimized build. Physical-device and authorized authenticated live-save checks remain explicitly manual. Do not deploy before visual and functional acceptance.

MC-01 final phone header candidate: 14 focused phone checks and 11 selected Calendar navigation/layout/refresh regressions pass. Same-viewport before/after evidence confirms 101px additional booking space in portrait (10→12 full rows at 360×800; 11→13 at 390×844), and 3→4 full rows in 844×390 landscape. Primary screenshots and density evidence are under `docs/mc01/`; secondary-control testing covers Search/Layers, date jump, Day information, Needs Attention/Documents and synchronization status. The original acceptance stop remains in force: no production deployment before final approval.

MC-01 release authorization: the user accepted the final implementation/header and authorized commit, publication and production deployment. The earlier acceptance stop is satisfied. Follow the controlled [MC-01 release record](releases/mc01-mobile-calendar.md) and [release register](releases/README.md). Physical phone testing and live authenticated booking edits remain post-release user acceptance.

MC-01 production result: PR #10 merged as `4d672624e6865effc5907ccf1f240684bf4a5b64`; Vercel runtime deployment `Nq85jQaXCstnXUiMvs3WGAzoixgn` was Ready / Production / Current. Read-only authenticated Calendar/account/saved-job navigation passed after reload. No records or permissions were changed. Physical phone/PWA and live authenticated booking-edit checks remain user acceptance; see the release record for evidence and limitations. Earlier candidate statements above are historical checkpoints.
