# December 11 controlled work packages

Continuation of Development & Release Register Revision 1 and the December 11 Planning & Product Decision Ledger. Production release hold remains. This record supersedes the earlier claim that paid branching is necessarily required; the current blocker is stable-client compatibility.

## Verified starting points

- GitHub main: `9609f68fc8f163d5a55b7540fa4f81db1fd5385b`.
- Consolidated candidate: `c06af271a9b9708bdde0a0a0ca48955d04317b6f`; runtime candidate remains `c95845477aa9c9bb7e0b6d77e93f214f0db8148d`. Existing local verification is reused.
- Stable Test branch: `c31fa773d3f12c58833fea4dab4cdf0767cf1191`; its actual alias `doorgo-test-bigbthebuilder-hues-projects.vercel.app` still resolves to READY deployment `dpl_BcQuAybqfknEWBPPrjytx2dGELFM`, source `00683d834907934b250aab5d709a113f7680e518`.
- Vercel production project remains READY at `dpl_B7BdA8wZRM16tWLktg8q7VUWadtg`. Protection remains `all_except_custom_domains`.
- Workspace maintenance removed the former scratch checkout; recovered through GitHub clone. No uncommitted prior work was available to recover. GitHub connector reports push access; terminal mirror authentication is unavailable. No publishing attempted.

## CP-01 — residual reconciliation and compatibility

Compared actual main/Test application trees, including app, components, lib, middleware and build configuration. Residual differences classify as:

| Difference | Disposition |
| --- | --- |
| Test connection identity, RPC allowlist, host/account guards, email disabling and restricted recipient directory | Intentional isolation; preserve in any acceptance overlay, never merge wholesale |
| Test branding, banner, separate manifest identity, instrumentation and environment gates | Intentional isolation |
| Priced lines/labels, price-aware equivalence and adapter safeguards, split/duplicate price expectations | Newer released main behavior; not missing Test-only mobile features |
| Eight-foot calculator/rate RPC and adapter renumber errors | Newer released main behavior |
| LegacyJobImportReview optional Shop Time/salesperson prop forwarding | Test-only source difference, but no current app consumer; `/jobs/import` redirects to Jobs. Do not reopen retired import UI |
| Remaining door-line geometry imports | Accompany the released eight-foot calculation; no independent Test-only workflow found in this diff |

Effective Personal and Commercial Apps definitions for create/get/update native job are identical after CRLF normalization. Earlier MD5 differences for these routines were line-ending differences, not lost isolation/business guards. Combined Calendar obligation sync and effective-capacity functions are byte-identical. This conclusion is limited to these five routines; other previously listed differences are not blanket-certified.

Personal Apps index `dg_production_one_current_linked_job_idx` has the expected existing single-open predicate. Native-job triggers include identity, renumber, combined Calendar sync, separate fulfillment sync and completed-hours preservation. Booking triggers retain day-order/native-link assignment. RLS is enabled on native jobs, lines and production bookings. Sampled grants: create/update/labels/height-rate loader allow authenticated and deny anon/service_role; internal renumber denies all three; effective-capacity loader permits only service_role among those roles. This is not an exhaustive security audit.

**Compatibility gate fails for shared-record coexistence.** Candidate migration `20261210030000` rejects an old-client Save with `production_hours.updated_client_required` once `production_calculated_hours` exists. Stable Test sends no production model and has no allocation workflow. The managed-booking trigger also intentionally rejects old generic mutations after adoption. Keeping its deployment URL unchanged therefore does not preserve stable Test functionality against adopted records. A second Preview URL on the same tables cannot provide record isolation.

Rollback scripts deliberately refuse destructive downgrade after managed plans/hour history exist. Retaining the schema and redeploying the old client is not a functional rollback for adopted jobs. Do not delete fixtures/history or add permanent compatibility bypasses to force acceptance.

Required continuation: an independently isolated acceptance dataset/schema/database with the existing Test application still connected to its unchanged tables, plus a compatible retained-schema application fallback. A separately provisioned suitable free project is a possible alternative; paid branching is not established as required. No new provider resource, workflow redesign or migration authorized by this record. Branch environment values and complete migration preflight/rollback rehearsal remain pending until a compatible target is selected. No migration was installed on either project.

## DG-01/DG-03 — hosted acceptance held at CP-01

No acceptance deployment or synthetic writes were performed. No customer/Crown Isle correction. Existing candidate arithmetic, SQL, adapter, navigation and administration evidence is reused. Independent sessions, actual PostgreSQL contention, signed adjustment flows, allocation interactions, transition, output/device acceptance and retained-schema rollback remain outstanding. Candidate runtime was not restarted or modified. This is a specific compatibility blocker, not a requirement to purchase branching.

## VER-01 — independent implementation

Production-based local branch `feature/ver01-visible-version`, baseline `9609f68`. Shared DesktopNav renders a small subdued version in desktop/tablet navigation and the existing mobile hamburger. Literal `APP_VERSION` is compiled into the build, with no database dependency or runtime technical panel. Candidate identity is `v1.0.0-rc.1`; production remains unversioned. First production identity remains proposed `v1.0.0`, to assign at authorized release. Distinct released builds must receive distinct identifiers. No branch/SHA/date appears in the UI.

Files: `lib/app-shell/version.ts`, `components/app-shell/DesktopNav.tsx`, `app/globals.css`, `tests/desktop-shell/version.spec.tsx`. Architecture Chapters 01/06 and this register document the dependency and verification boundaries. No business rules or dependencies changed.

Verification: `npm ci`, TypeScript, scoped ESLint, full production build and whitespace checks pass. Four browser cases were prepared at 1440/768/390/320px; component assets compiled, but all cases failed before execution because Chromium is absent. `/usr/bin/chromium` points to a missing executable; official Playwright download returned HTTP 403. No browser assertions passed. Desktop/mobile visual acceptance, installed PWA and deployed-version checks remain outstanding. No deployment was made. Changes remain local and uncommitted; no new remote preservation is claimed.

## DG-06 — read-only investigation complete; owner closure pending

Production `load_effective_daily_capacity('2027-01-01','2028-01-01')` returns 365 days, zero unknown available-hour values, 251 positive-capacity days, minimum 0 and maximum 15.5h. January 1 is closed; January 4–8 return 15.5h. Both projects' effective-capacity function definitions match. The existing function synthesizes missing future days without inserting ledger rows; Calendar/Board consumers call that RPC and normalization accepts native rows.

Authenticated live production Calendar was read using its existing browser session, with no booking or settings actions. January and February 2027 day headers already display capacity: Jan 4 2.5 free, Jan 7 15.5 free, Jan 12 15.5 free, Jan 25–29 15.5 free, Feb 1–5 15.5 free; Jan 1 CLOSED. Thus the reported missing-2027-capacity symptom is not reproducible in this current production session. The 15.5h configured output is observed, not silently replaced with the historical 17h baseline. No root cause for the earlier observation is claimed. Owner should confirm the original affected device/view and expected configured total before closing DG-06. No repair or bulk population is justified by current evidence.

## Safety and completion boundary

No hosted migrations, deployments, environment/settings changes, real customer edits, emails, record deletion, main merge/push or other-application changes occurred. Local VER implementation is separate from the unchanged remote production-accounting candidate. Usage allowance percentages/credits are not exposed in this session; no measurement or purchase is claimed.
