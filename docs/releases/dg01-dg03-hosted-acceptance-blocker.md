# CODEX RUN REPORT

2026-12-11 — DG-01/DG-03 isolated hosted acceptance: blocked before migration/deployment.

## Starting state:

Clean `feature/dg01-dg03-production-allocations` at `c95845477aa9c9bb7e0b6d77e93f214f0db8148d`. Remote branch SHA matches exactly. Existing candidate verification is reused; no implementation was restarted and no product decision reopened.

## Files changed:

This blocker record, release register, candidate acceptance record and architecture Chapter 06. Documentation only; candidate runtime, SQL and rollback package unchanged.

## What was implemented:

Read-only environment discovery and attempted provisioning of an isolated Supabase branch named `doorgo-dg01-dg03-isolated-acceptance` from Personal Apps. The tool rejected provisioning with `PaymentRequiredException: Branching is supported only on the Pro plan or above`. No isolated child database was returned. Work stopped at the explicit isolation gate.

The request partially registered default main branching metadata: branch ID `9c2fb602-4477-432b-9053-8cd42cc18865`, name `main`, project/parent ref both `pxklvpkngpyglrgiwmwy`, default=true, status FUNCTIONS_DEPLOYED. This entry was absent from the initial branch list and appeared after the rejected request. It refers to the existing parent project, not an isolated acceptance database. No cleanup, branch deletion, merge, reset or rebase was attempted. No claim is made about undocumented provider-side initialization beyond the returned metadata.

## Tests and checks run:

- Remote candidate SHA via read-only Git `ls-remote` and clean local working-tree verification.
- Vercel project and current production deployment lookup, with Git source information.
- Established DoorGo Test deployment lookup with Git source information.
- Supabase project inventory and development-branch lists for both accessible projects.
- Aggregate read-only Personal Apps query for native-job/production-booking counts and candidate allocation object presence.
- Test-branch environment metadata inspection without decrypting secrets.
- Browser prerequisite inspection only; no browser tests were repeated after the isolation gate failed.

## Tests and checks passed:

| Item | Observed evidence |
| --- | --- |
| Production baseline | `9609f68fc8f163d5a55b7540fa4f81db1fd5385b`, Vercel `dpl_B7BdA8wZRM16tWLktg8q7VUWadtg`, READY, target production |
| Candidate | Remote and local `c95845477aa9c9bb7e0b6d77e93f214f0db8148d` |
| Established DoorGo Test | `00683d834907934b250aab5d709a113f7680e518`, deployment `dpl_BcQuAybqfknEWBPPrjytx2dGELFM`, READY; not replaced or redeployed |
| Vercel protection | Existing project reports SSO protection `all_except_custom_domains`; no setting changed |
| Accessible database projects | Personal Apps `pxklvpkngpyglrgiwmwy`; Commercial Apps `lwhrhnfnuutpisfpkadb`; both ACTIVE_HEALTHY |
| Initial branches | No development branches on either project |
| Personal Apps aggregate snapshot | 11 native jobs, 2 production bookings; `dg_production_plans` and allocation RPC absent |
| Provisioning outcome | No isolated child project returned; subsequent list contains only the existing parent's default-main registration |

Existing local calculation/SQL/adapter/navigation/administration/type/build/whitespace evidence remains as recorded in [candidate evidence](consolidated-production-candidate.md). This attempt does not upgrade local evidence into hosted acceptance.

## Tests and checks failed or skipped:

- Isolated database provisioning failed because the provider requires Pro or above for branching.
- Effective acceptance-database routine/grant/index comparisons, migration prerequisites and rollback captures cannot be completed without an isolated target. No candidate migration was applied to either existing database.
- Protected candidate Preview was not created; there is no owner-acceptance application URL to provide.
- Authenticated browser, independent-session PostgreSQL concurrency, functional acceptance and synthetic Crown Isle recovery against hosted PostgreSQL remain unrun.
- The Chromium prerequisite remains unresolved: launcher `/usr/bin/chromium` ultimately targets an absent browser binary. Setup stopped at the database-isolation gate; no package/dependency change was made.
- Existing unrelated desktop-shell Jobs toolbar assertion failure remains visible and unchanged; no unrelated redesign was attempted.
- Rollback after managed adoption remains local evidence only; no hosted rollback was attempted and no records were deleted.

## Known risks or unresolved questions:

No conclusively isolated acceptance database is available. Existing shared projects must not be treated as disposable merely because one contains test fixtures. Migrating the established test database could break the existing Test application. Production and other applications remain out of scope. Default-main registration metadata from the failed provisioning request is retained without further mutation.

Owner direction is required to provide a separate suitable Supabase project, or enable an eligible plan and approve the relevant branch costs. No subscription upgrade or paid-resource commitment was made. Once available, verify its distinct project reference, schema, Auth/access setup and outbound integrations before any candidate writes.

## Manual checks required:

After isolation is established, execute the existing ordered [hosted acceptance gate](consolidated-production-candidate.md#required-later-hosted-acceptance--separate-authorization), including reviewed migrations and rollback compatibility, exact deployed source, Auth/permissions, competing saves/retries, signed-hour accounting, legacy completion/reopen, allocations/movement/Undo, capacity and retired checkpoint workflows, output integrity, device layouts and synthetic recovery. Physical printer/scanner, PWA and owner workflow checks remain separate.

## Prohibited actions performed:

None. No production migration/deployment, main promotion/merge, customer correction, DG-06 investigation, record deletion or unrelated feature change. The explicitly authorized isolated-branch provisioning attempt produced only the default-main registration metadata described above; the requested isolated branch failed. No application SQL, Auth, permission, environment-variable or existing-deployment write was issued.

## Working-tree state:

Runtime candidate remains `c958454`; this documentation checkpoint follows it on the same feature branch. Final remote preservation status is reported in chat after tree verification. No implementation changes require retesting.

## Recommended next step:

Owner provides an isolated Supabase project or enables/approves a supported branching option. Resume from `c958454` plus this documentation checkpoint; do not repeat completed local verification or migrate the established Test database. Production release remains on hold.
