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
