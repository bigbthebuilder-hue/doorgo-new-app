# DoorGo v1.1.0 — hosted-isolation checkpoint

## R05 — v1.1.0 hosted-isolation continuation, December 11, 2026

This section supersedes earlier next-step statements only. Product decisions remain locked. VER-01 is released, DG-06 is closed, and DG candidate c06af27/runtime c958454 remains unchanged. The current task authorizes isolated acceptance and compatible fallback, not Production release or actual customer corrections.

### Recovered and verified
- Workspace maintenance removed the previous checkout. Recovered the repository through a normal Git clone; no implementation was restarted. Verified remote main 2715d5be414378916dec977978697170d17022ae and candidate c06af271a9b9708bdde0a0a0ca48955d04317b6f.
- Prepared a separate continuation branch feature/dg110-hosted-acceptance from c06af27. Its inherited vercel.json disables automatic Git deployments. The original candidate and existing VER branches are not advanced by this continuation.
- Recovered the exact expanded two-schema reproduction patch from the current remote feature/ver01-visible-version checkpoint 22751bea9dfba41cbeb5777d2d3df25104fc008a. SHA-256 e2aa93f45f530b027da355cc8b3deae900b7bab4d1422504651466dd8c82031b. Copied unchanged into this continuation branch. Prior successful local coexistence evidence is reused; the suite was not rerun.
- Vercel read-only verification: Production canonical URL resolves to dpl_CY3mdYh19trgqfcGVCXiiMu3BFNt, READY, Production, main 2715d5b. Stable Test deployment dpl_BcQuAybqfknEWBPPrjytx2dGELFM is READY at 00683d8. Existing VER Preview dpl_EuFXe2HGYpLFeCWWNbdggwKYfdpE is READY at d754d57; its stable Preview alias remains assigned. No pointer or environment value changed. Stable Test alias assignment was not independently rechecked in this continuation.

### New scoped hosted findings — Personal Apps only
- Verified project pxklvpkngpyglrgiwmwy (Personal app files), ACTIVE_HEALTHY, PostgreSQL 17.11.0.003. No dg_acceptance schema exists.
- 43 public DoorGo tables; all have RLS enabled, none FORCE RLS. This does not certify every policy or privileged function.
- DoorGo foreign keys outside DoorGo public tables reference only auth.users. No custom trigger is attached to auth.users. Scoped DoorGo/production/calendar function inspection found auth.uid as the only explicitly named auth/storage/vault/net object.
- No DoorGo table default explicitly names public objects; no DoorGo trigger uses a non-public trigger function; no inspected DoorGo policy expression explicitly names public objects. Qualified public function bodies still require reviewed remapping; unqualified references and dynamic SQL still require review before provisioning.
- Existing unique single-open-booking predecessor index remains installed. Candidate managed-allocation objects have not been installed.
- Captured public function/grant, noninternal trigger and index definition fingerprint: 223d2b750a112e9be6b996bfce78380a. This is a metadata baseline, not a row-data snapshot or exhaustive dependency/security proof.

### Blocking access prerequisite
The Supabase connector has SQL/catalog access but no Data API configuration-management tool. The postgres session returns no pgrst.db_schemas setting and no effective SET privilege for that parameter. This does not establish the actual configured exposed-schema list. Dashboard navigation redirects to Supabase sign-in. No dashboard account session is available in the current browser.

Before provisioning, obtain a dashboard session and read the existing Exposed schemas configuration. Review the additive acceptance-schema change without removing existing entries or changing shared search paths, roles, Auth or other application settings. Verify exact API routing and unavailable-schema rejection; do not infer API exposure from schema creation or grant success. Do not add public-wrapper RPCs or use public tables as a workaround. Any required browser confirmation for materially expanding API access must be handled at that concrete action.

### Stages not yet executed
- Stage 1 remains incomplete: no schema provisioning, synthetic records, isolated client integration, hosted grant/security proof or API smoke verification.
- Stage 2 remains incomplete: no compatible retained-schema fallback application has been prepared, deployed or rehearsed. Stable Test is not a compatible fallback. Preserve adopted allocation identities, hours, signed adjustments, revisions and audit; never delete records or run destructive downgrade after adoption.
- Stage 3 has not started: no candidate migration, acceptance Preview, PostgreSQL contention/stale-revision/atomic/retry test, synthetic Crown Isle recovery or authenticated candidate browser acceptance. Do not describe the existing VER Preview as a v1.1.0 candidate.

### Resume sequence
1. Complete Supabase dashboard sign-in; read and preserve current API configuration. Continue existing dependency, grant, trigger/default, dynamic-reference and shared-Auth boundary review. Select and enforce the acceptance schema with no public fallback in every authenticated/trusted client.
2. Prepare schema-only isolated predecessor storage with synthetic-only records and unchanged-public fingerprints; do not copy customer records or mutate shared Auth accounts. Disable or constrain shared Auth/account mutation and outbound email for acceptance.
3. Prepare and demonstrate compatible retained-schema fallback before candidate hosted adoption. Reuse frozen candidate behavior, but verify an independently usable fallback application and preserved identities/history.
4. Apply the candidate migration chain only to acceptance objects. Deploy a distinct protected v1.1.0 prerelease Preview on a separate branch, preserving stable Test and VER-01.
5. Run the established consolidated suite, independent-session PostgreSQL contention, revision/atomic-save/retry checks, synthetic Crown Isle recovery and authenticated browser checks. Stop for owner acceptance; no Production release or actual customer correction.

### Controls and usage
Starting owner-reported allowance: five-hour 99%, weekly 49%, credits 0. Ending counters are unavailable; no consumption percentages inferred. No purchases. No hosted schema, data, Auth, API configuration, environment, deployment or other-app writes occurred. Documentation and exact patch preservation only; no application runtime change, so no TypeScript/build/application suite was repeated. Whitespace and exact patch hashes checked. Prior evidence remains prior evidence, not new hosted acceptance.


## Resumed after dashboard sign-in

Dashboard configuration verified: public and graphql_public exposed; literature_private not exposed; extra search path public/extensions; automatic new-table exposure enabled. No API setting changed during inspection. Dedicated acceptance routing/side-effect guards and reproducible schema preparation are now implemented locally. TypeScript, routing contracts, scoped lint and production build passed. Public-table row/count fingerprints captured before provisioning. Schema provisioning/API grant checks, fallback, candidate migrations and hosted tests remain next.


## R05 resumed — isolated predecessor provisioned; schema grant awaiting approval

Supersedes the earlier dashboard sign-in blocker. Owner returned control after successful Supabase dashboard sign-in. The current API exposes public and graphql_public, not literature_private; extra search path is public/extensions. Automatic new-table exposure is enabled. None of these settings was changed.

### Implementation and preservation
- Dedicated acceptance clients now require the acceptance marker, pin Personal Apps URL, explicitly select dg_acceptance and use a separate Auth cookie. Production, stable Test and missing/mismatched configuration fail closed. No client public fallback exists.
- This acceptance branch disables shared account administration/password mutations and outbound work-order email. Normal login/logout and candidate accounting remain. It adds the approved version navigation with v1.1.0-alpha.1, a synthetic-data banner and distinct PWA identity. No Preview has been deployed.
- Runtime preparation remotely preserved at 17481a22c91eca6070543462287b3ed1240df7fd, tree 62c0c8dd344e009dd01c1d4e809396adecf08791, exact local/remote equality verified. Original candidate c06af27/runtime c958454 remains unchanged. A later checkpoint records the additional PWA identity/boundary verifier and these findings.
- Reproducible offline preparation: scripts/acceptance/prepare-isolated-storage.mjs derives the exact SHA-256-verified c31fa77 synthetic baseline using the already-passing schema remapping and known prerequisite sequence. Generated SQL remains in an ignored private directory; it is not a destructive production rollback package.

### Authorized hosted work completed
- Applied Personal Apps migration 20261211194054_doorgo_v110_isolated_acceptance_predecessor and 20261211194113_doorgo_v110_isolated_acceptance_prerequisites. These create/prepare only dg_acceptance; they do not install any of the three candidate production-accounting migrations.
- Seeded the established fictional job, capacity and four synthetic profiles using four existing Auth identities. No new Auth identity, password change or customer copy. The shared auth.users table was not mutated.
- 43 acceptance tables, all RLS-enabled. Zero public-qualified acceptance function bodies; zero acceptance foreign keys/trigger functions/default expressions/type dependencies/function search paths pointing to public. Only external FK target auth.users; reviewed explicit external function dependencies auth.uid/extensions helpers. Catalog checks are scoped, not an exhaustive security certification.
- Public row counts and content fingerprints for all 43 DoorGo tables exactly match the pre-provisioning capture. Public function/grant, trigger and index fingerprint remains 223d2b750a112e9be6b996bfce78380a. Other-app rows were not read/copied/mutated. No public operational object changed.
- Schema USAGE remains denied to authenticated, service_role, anon and PUBLIC. An actual authenticated-role query was denied as intended. The schema has not been added to the exposed API list.

### Automatic approval rejection — exact remaining gate
Automatic approval review rejected GRANT USAGE ON SCHEMA dg_acceptance TO authenticated,service_role because the initial brief did not explicitly name these recipients and permissions. No grant executed and no migration-history entry exists for that rejected request. The attempted transaction would retain denial for PUBLIC/anon, require exactly the four synthetic profiles, reject public function references, and notify PostgREST to reload its schema cache. It does not grant table writes, broad function execution, role membership or access to public tables. An explicit approval question for these exact schema grants is pending. Do not retry or indirectly bypass the rejection without the requested approval.

### Verification and remaining stages
- TypeScript PASS; acceptance routing contract PASS for missing/wrong mode, wrong project and Production rejection; scoped lint PASS after correcting the browser client directive to remain first. Boundary verifier PASS for disabled Auth/mail mutation, all four client factories, separate PWA identity and Git automatic-deployment hold. Production build PASS before final PWA-only change; final build is recorded in the run report.
- No local manufacturing/SQL-suite repetition: unchanged c958454 domain logic and prior two-schema results reused. No real PostgreSQL contention, stale-save/atomic/retry candidate suite or synthetic Crown Isle recovery has yet run on the hosted candidate, because candidate migrations have not been applied.
- Stage 1 remains incomplete at the explicitly blocked schema grant and API routing verification. Stage 2 compatible retained-schema fallback is NOT yet prepared/deployed/rehearsed. Stage 3 has not begun; no v1.1.0 Preview link or owner-acceptance readiness is claimed.
- Sensitive Vercel variables cannot be read back through the connector; no sensitive key was printed, rotated or copied. Branch-scoped Personal Apps server configuration still requires a verified provisioning route before deployment. Do not inherit Commercial Apps credentials or repurpose the VER Preview branch to bypass configuration.
- Resume from this schema/checkpoint, not from schema creation: obtain grant approval, complete API boundary checks and branch-specific configuration, establish compatible fallback, then candidate-only isolated migrations and established hosted acceptance. Keep Production/customer/Crown Isle holds.


## R05 current continuation — grant verified, isolated candidate hosted, real-owner authorization blocked

This section supersedes earlier pending-schema-grant and no-Preview statuses. Resumed exactly from 7f41b1a. No original candidate investigation or product decision was restarted.

### Completed isolation and access controls
- Owner explicitly approved schema USAGE for existing authenticated/service_role roles. Applied only that scoped grant; PUBLIC/anon remain denied. Table ACLs, function ACLs and RLS hash before/after grant identical: 8b8ecd0a6ec86a3642c9269892eb59f1. Real nonmember Auth identity denied own-profile/job-table/native-job RPC access; synthetic authorized editor allowed own-profile/RPC access. Final-schema nonmember denial also passed after candidate migration.
- Added dg_acceptance to exposed schemas alongside unchanged public/graphql_public. Extra search path public/extensions and other Data API settings preserved. Anonymous acceptance request returned 401/42501; nonexistent acceptance schema returned 406/PGRST106, demonstrating no API public fallback.
- Owner separately approved reusing the existing Personal Apps service-role credential only in the two new branch-scoped Vercel Preview secret variables. Correct project/role verified; no rotation. Existing Test/VER-01/Production variables not edited. Four branch-scoped nonsecret settings added per new branch. Credential appeared in the private browser accessibility trace during entry despite masking; acknowledged to owner. No key value is included in source, reports or downloadable evidence. Local client-build service-role JWT scan found zero occurrences.

### Independent retained-schema fallback
- Branch recovery/dg110-compatible-acceptance, source/runtime 98495443dccb51e6349b4bf225ca908d4faeafb5, tree 4267aaa3274a823ef69bb1774a839a4410bd6482. Exact fetched/local tree verified. Distinct v1.1.0-alpha.1-fallback identity and PWA. Accounting/routing/side-effect guards inherited from c958454/7f41b1a, no downgrade or schema deletion. Local production build and boundary verifier PASS.
- Protected immutable fallback deployment dpl_9v7QKzfueiw8kdESTQD5Li2zkum4 is READY, Preview, source 9849544. Stable URL: https://doorgo-new-app-git-recovery-782cad-bigbthebuilder-hues-projects.vercel.app . Immutable URL: https://doorgo-new-gmowlw0yt-bigbthebuilder-hues-projects.vercel.app . Independent branch credentials verified as Personal Apps. No automatic Git deployment.
- Browser shows distinct fallback synthetic-data banner and login. Authenticated adopted-record loading/mutation rehearsal is NOT verified. Existing v1.0.0/stable Test is NOT the fallback. Preserve current schema/identities/revisions/history; no destructive SQL rollback executed.

### Isolated candidate migrations and hosted suite
Applied only schema-remapped candidate SQL in dg_acceptance, preserving public tables/functions:
1. 20261211202642_doorgo_v110_acceptance_prevent_completed_resurrection.
2. 20261211202737_doorgo_v110_acceptance_managed_production_allocations.
3. 20261211203056_doorgo_v110_acceptance_consolidated_production_hours.
Scoped grant migration: 20261211201612_doorgo_v110_acceptance_schema_authenticated_access.

- Hosted completed-save preservation/no-resurrection test PASS.
- Managed suite PASS: split/partial/move/start/reopen, predecessor carry/checkpoint compatibility, integrity, permissions, failed adoption and synthetic Crown Isle recovery. Carry/checkpoint cases ran before the consolidated retirement migration, not as revived live workflows.
- Consolidated suite PASS: signed adjustments/recalculation, confirmations, deferred-invariant atomic rollback, stale full saves, repeated saves, quotation/additional scheduling, completed protection, Shop Time revision guard and server-derived adoption-metadata retry behavior.
- Synthetic Crown Isle recovery rerun against final consolidated schema PASS: one canonical outstanding 11-hour allocation, calculated 11/adjustment 0, stable canonical identity/date/order, retained experimental/completion audit, unchanged delivery/lines/prices. No actual Crown Isle UUID/customer record used.
- Hosted connector sessions do not retain temporary helpers. Initial managed batch failed because pg_temp.save_completed_test was absent; verified zero plans/events from that failed batch, then reran with self-contained helpers and PASS. New offline prepare-hosted-suite.mjs preserves this adaptation and explicitly targets synthetic dg_acceptance; it does not execute migrations/tests or reset records.

### Real PostgreSQL contention and retry evidence
- Sequential stale allocation revision rejection and committed retry-identity behavior passed against real PostgreSQL.
- Two connector requests did not produce observable pg_stat_activity overlap; do not call that an exact simultaneous-lock test. One competing fixture had previously lost its permission in denial tests and was rejected; no change was made to widen its grants.
- Independent dashboard SQL session locked the synthetic native-job row. Concurrent allocation RPC from the connector hit its configured bounded lock timeout while locking that row. Verified zero receipt for the failed command and unchanged date: no partial move.
- After holder released, retrying the same command committed exactly once; duplicate retry returned the same result, retained IDs/calculated hours/signed adjustment and one audit receipt. This proves real independent-session lock contention, rollback and idempotent retry. The observer's separate pg_stat_activity snapshot was empty; no unobserved wait graph is claimed.

### Protected candidate Preview
- Deployment dpl_EYun1tcWpvZ4XtUpbhf9Rkeq1cWf READY, Preview, source/runtime 7f41b1ad7034b4c57c0e7798dec06bdde757db17, version v1.1.0-alpha.1.
- Stable URL: https://doorgo-new-app-git-feature-42b9e6-bigbthebuilder-hues-projects.vercel.app . Immutable URL: https://doorgo-new-60mwxerft-bigbthebuilder-hues-projects.vercel.app . Existing project SSO protection all_except_custom_domains retained. No stable Test/VER-01 alias replaced.
- Browser verified correct distinct acceptance title/banner and sign-in page. Authenticated Calendar/Jobs/layout/drag/print/fallback operation remain unverified. This is not owner-ready acceptance or a release approval.

### Genuine remaining blocker — automatic review rejected real-owner acceptance authorization
The four established synthetic Auth profiles are authorized in dg_acceptance. Owner's existing stable-Test administrator is not among them. Exactly one existing nonfixture, active/setup-complete Test administrator was identified read-only; no email/password/Auth change.

Proposed scoped migration would extend only the five dg_acceptance test-account allowlist constraints to that existing identity, create a synthetic-labeled acceptance profile and administration assignment there, and leave shared Auth/public permissions/other apps untouched. Automatic approval review rejected it because a real-identity access change was not explicitly authorized. The migration did not run; profiles remain exactly four, and no rejected-owner migration history entry exists. No workaround attempted. Explicit approval for this existing Test administrator's acceptance-only authorization is required before normal-credential authenticated browser/fallback rehearsal. Do not silently substitute/reset another account.

### Final preservation and practical limits
Public DoorGo table row/count fingerprints unchanged across all 43 public DoorGo tables. Public function/grant/trigger/index fingerprint remains 223d2b750a112e9be6b996bfce78380a. All acceptance tables have RLS enabled, no inspected function-body public reference, and zero unbalanced adopted plans. Production remains READY/Production/Current at 2715d5b; stable Test READY at 00683d8; VER-01 Preview READY at d754d57. Main and original candidate c06af27 untouched. Other applications not modified. No purchases, outbound email, credential rotation, production migration/release or customer/Crown Isle correction.

Reuse passed builds/TypeScript/routing/domain evidence for unchanged source. New helper generator scoped lint/whitespace passed. Ending usage counters unavailable; do not infer allowance consumption. Resume after explicit owner-identity approval: authorize only that existing Test administrator in acceptance, complete authenticated candidate/fallback/browser suite and remaining practical checks, then stop for owner acceptance. Do not reapply migrations, recreate schema or rerun completed investigations.


## Existing Test administrator authorized; metadata-read integration correction

Owner explicitly approved the existing stable-Test administrator identity in dg_acceptance. Applied acceptance-only allowlist/profile/administration assignment, then projected effective module grants through the existing dg_refresh_effective_module_grants function (initial eligibility probe exposed that direct assignment inserts do not project automatically). Owner-role job RPC and nonmember denial checks passed; shared Auth/password/public permissions unchanged. Secure normal browser sign-in succeeded. Calendar then failed at production allocation metadata reads: service_role has no SELECT on dg_native_jobs, by intentional predecessor ACL. Prepared bounded server-only read RPC plus shared adapter in board/hour-review/allocation-adoption callers; no table grant broadening. Candidate/fallback need the same runtime fix before rehearsal can complete.


## R05 final continuation — practical owner acceptance ready

This supersedes the earlier authorization blocker. Owner explicitly approved the existing stable-Test administrator in dg_acceptance. Only that acceptance profile, assignment and five fixture allowlists changed; existing effective-grant projection was invoked. Shared Auth/passwords/public permissions unchanged. Normal secure sign-in succeeded independently on candidate and fallback origins.

Runtime candidate 6285527f4cb4338ef22d940c5e0c853b75505199, v1.1.0-alpha.2, deployment dpl_DPJh1f5zFjCfHkeXVEQZ6PrAesmX READY Preview. Fallback 886a91b50e16fefff80baaaa5ff78a941410f506, v1.1.0-alpha.2-fallback, dpl_5WToiYVa4LBZXGiiBPciZo2a9tdd READY Preview. Stable protected branch URLs retained; no other alias replaced.

Authenticated Calendar exposed two defects. The direct native-job SELECT was replaced by bounded service-only metadata RPC/adapter in both applications; existing table ACLs and RLS retained. Targeted TypeScript/adapter/lint/build checks and service-only SQL role tests passed. An omitted predecessor sales-eligibility prerequisite left sales_staff absent and the roster RPCs owner-only. Acceptance-only repair added the original boolean default false and restored authenticated EXECUTE on exactly dg_load_sales_staff(boolean) and dg_save_sales_staff(uuid,bigint,boolean,uuid), matching public predecessor ACLs; PUBLIC/anon remain denied. The isolation generator now includes the original 20261204020000 prerequisite in sequence. No public migration applied.

Browser evidence: candidate Calendar loaded; synthetic canonical allocation cd20357d-3b5f-4e20-9280-781213d9ec19 edited 11 to12h, M/Hr displayed calculated11 + adjustment1 =12. Fallback read the same identity and metadata, then saved 12 to11h. Candidate Calendar and Production Board subsequently read11h. Final synthetic job revision18, calculated11, adjustment0, same canonical allocation/date. No schema downgrade/deletion occurred; history remains. Existing SQL stale/concurrency/atomicity/retry/recovery evidence reused rather than repeated.

New valid synthetic TEST Browser Acceptance job DG-000009 (58d66229-7bb6-4021-aaa0-a615b12361f8) created/saved through browser, revision1, calculated0.25h. Saved work-order one-page PDF rendered. Label preview showed DG-000009, TEST-A1, TEST Shaker and123.45 price. The older SQL fixture intentionally has invalid nominal dimensions; work-order preflight correctly blocked that fixture, so it was not used as document-success evidence. Its saved synthetic calculated11h is deliberately different from current line-derived0.25h; opening its editor previews current recalculation and does not persist it without Save. Owner should use DG-000009 for ordinary intake/output acceptance and TEST Allocation Save Guard for allocation/history checks.

Admin loaded; account creation correctly unavailable in acceptance. Production Board rendered the retained date-only read view and11h allocation. No claim of physical phone/PWA or printer testing. Empty synthetic sales roster and unknown synthetic capacity are fixture limits, not copied staff/customer data. No outbound message sent.

Final read-only comparison: counts and deterministic row-content fingerprints of all43 public DoorGo tables exactly unchanged. All acceptance tables retain RLS; anon schema USAGE false; metadata RPC authenticated EXECUTE false/service_role true. Owner roster RPC passed; authenticated nonmember denied roster RPC and profile visibility. Earlier full nonmember record denial remains valid. Production/customer/actual Crown Isle holds remain. No other applications or purchases changed.

Ready for practical owner acceptance on protected candidate: https://doorgo-new-app-git-feature-42b9e6-bigbthebuilder-hues-projects.vercel.app/calendar . Fallback rehearsal URL: https://doorgo-new-app-git-recovery-782cad-bigbthebuilder-hues-projects.vercel.app/calendar . Sign in with existing stable-Test administrator. Review synthetic scheduling/allocation edits, calculated versus adjusted hours, job save/reopen and outputs; test own phone/PWA and physical printer. This readiness is not production authorization. Ending usage counters unavailable.
