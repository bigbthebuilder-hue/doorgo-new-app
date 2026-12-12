# v1.1.0 final corrections and release

Owner accepted practical phone core functionality and authorized correction package plus controlled Production release. Baseline main2715d5b; candidate5ff58ad, fallbackc26b7f7. No actual Crown Isle correction or historical bulk recalculation. Physical printing unverified.

Corrections cover production controls/dialogs, hours draft and confirmation, explicit reopen without typed reason, footer/status layout and Calendar navigation. Reopen migration modifies only the allocation function, retains ACL and writes automatic audit description. Acceptance migration and rollback-only complete/reopen audit test passed. First guarded migration rejected an older source pattern; corrected to effective legacy-completion guard before applying.

Production compatibility review: Commercial Apps191 native jobs/413 bookings; managed-plan table absent, sales-eligibility predecessor present, native tables remain RPC-only. Consolidated migration classifies4 past unstamped production bookings as legacy-assumed-completed without changing hours/date/completed_at; no bulk hours recalculation or Crown recovery invocation.

Acceptance-only routing/account/email stubs must NOT be released to Production. Prepare release worktree restoring those infrastructure files to reviewed c06af27 production behavior while retaining approved core/UI/metadata fixes. Preserve independent acceptance branch and retained-schema fallback.
