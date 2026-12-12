# v1.1.0 final corrections and release

Owner accepted practical phone core functionality and authorized correction package plus controlled Production release. Baseline main2715d5b; candidate5ff58ad, fallbackc26b7f7. No actual Crown Isle correction or historical bulk recalculation. Physical printing unverified.

Corrections cover production controls/dialogs, hours draft and confirmation, explicit reopen without typed reason, footer/status layout and Calendar navigation. Reopen migration modifies only the allocation function, retains ACL and writes automatic audit description. Acceptance migration and rollback-only complete/reopen audit test passed. First guarded migration rejected an older source pattern; corrected to effective legacy-completion guard before applying.

Production compatibility review: Commercial Apps191 native jobs/413 bookings; managed-plan table absent, sales-eligibility predecessor present, native tables remain RPC-only. Consolidated migration classifies4 past unstamped production bookings as legacy-assumed-completed without changing hours/date/completed_at; no bulk hours recalculation or Crown recovery invocation.

Acceptance-only routing/account/email stubs must NOT be released to Production. Prepare release worktree restoring those infrastructure files to reviewed c06af27 production behavior while retaining approved core/UI/metadata fixes. Preserve independent acceptance branch and retained-schema fallback.

Final acceptance candidate635cd1e/tree41a4dd4. Nine component tests passed at390/768/1365px and reduced340px height; TypeScript, lint(no errors), build, whitespace passed. Reopen SQL test rolled back its mutations and verified automatic audit event. Production package restores exactly15 acceptance-only layout/manifest/navigation/auth/mail/client files to reviewed c06af27 behavior and sets v1.1.0. Existing normal cookie/public-schema/server configuration is retained; no environment/credential changes. Final migration order: completed-resurrection guard, managed allocation package, consolidated hours, bounded metadata read, optional reopen reason.

Retained-schema rollback: never run destructive rollback SQL after adoption. Preserve runtime886a91b/c26b7f7 recovery checkpoint. A Production-compatible source wrapper must restore the same15 infrastructure files to c06af27; configure existing Production variables, deploy as Production only if rollback is needed. Keep migrations/data/history in place; do not restore v1.0.0 runtime after managed adoption.
