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
