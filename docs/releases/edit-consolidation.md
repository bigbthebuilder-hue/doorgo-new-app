# Automatic consolidation after editing — 2026-12-01

Baseline: development/doorgo-test-environment at 1fdcf49352c6134ca1634fa0459bd93723627c36.
Existing isolated Preview: dpl_6RCtA27QYa7fDrtm2QziijLUPN4w (owner-confirmed Ready).
Production remains main / abd9ed1; no production operations are authorized.

Root cause: commitEditor called addOrConsolidateDoor for creation but only replaceDoorLineById for edits. Whole-line and separated-copy corrections therefore skipped consolidation.

Correction: editOrConsolidateDoor reuses existing equivalence, capacity and manual-merge handling after validated edits. The earliest entry retains identity. Merged records, active copy IDs, retained history, quantity, product codes/SKUs and diagram preference survive. Different Product Codes remain separate, including case differences under the existing exact matching rule. No broader matching changes, new schema or fixture repair are included.

Verification: domain and actual output-generator checks, adapter save/reopen, local PostgreSQL atomic rollback/conflict regressions, scoped ESLint, TypeScript and optimized local Test build. Local build uses deliberately invalid synthetic keys and makes no authenticated hosted claims. The first build without explicit local Test identity was correctly rejected; it passed with documented local-only settings. Browser tests are prepared but not executed successfully here: Playwright binary absent, system wrapper points to missing binary, and Chromium download returns HTTP 403. Vercel connector read-only project request still returns 404. No workspace login retried.

Next: owner runs the committed Windows verify/deploy helper. It gates Preview deployment on targeted browser tests and unchanged isolation settings. Send safe test summary and Preview URL; actual correction deployment and hosted acceptance remain pending until verified.

Existing owner acceptance (earlier Preview): synthetic admin login/banner, app-entered automatic merge, different Product Code separation, save/reopen of quantities and IDs, label/work-order printing, individual swing separation. These are not repeated or claimed as acceptance of this new correction. Original seeded fixture has noncanonical dimensions/missing prep; use app-created synthetic jobs and preserve it for diagnosis. No unrelated fixture/data repair in this change.

Rollback: keep earlier isolated Preview; redeploy a reviewed earlier development checkpoint only if necessary. Do not promote/modify Production, change environment scopes, remove protection, replay migrations or reset Personal. No database rollback applies to this app-only correction.

## Owner-local browser attempt and harness correction

The owner ran 70f273a: isolation, domain/output checks and TypeScript passed. Both browser tests timed out before the edit action because Playwright defaulted to 1280px, where the existing 768–1440px tablet CSS hides the Job Lines pane while Door Input is selected. This was a harness viewport error, not evidence of failed consolidation. The deployment gate stopped correctly; nothing deployed. Tests now explicitly use 1600×900 and require Job Lines visibility before interaction. Rerun only the existing targeted verify/deploy helper. This correction changes no app code, matching rules, database or deployment settings. Browser results and Preview release remain pending.

### Second owner-local run

At 287902b the individual swing split/restore browser test passed. Whole-line editing reached Edit but timed out looking for the visible text Door Style as its accessible name. The existing input explicitly has aria-label="Door Type"; the test now uses that actual accessible name (as existing entry tests do). No application/accessibility label change is included. Isolation, domain/output checks and TypeScript passed again; the gate prevented deployment. Whole-line browser acceptance remains pending.

### Third owner-local run

At d3bfce5 the whole-line browser flow consolidated to quantity 4, verified all active/retained IDs and Merged status, and remounted one active line. Its final visibility assertion was ambiguous between the desktop summary and hidden mobile quantity control. The assertion now targets only the desktop article paragraph beginning Qty 4 · Est. shop hours. Individual split/restore passed again; the deployment gate stopped. No application changes are included, and a clean browser/deployment rerun remains required.
