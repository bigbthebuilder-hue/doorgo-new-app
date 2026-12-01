# DoorGo - Windows PowerShell Vercel handoff

## Start here

Run only Groups 1-3 now, in the VS Code **PowerShell terminal on your Windows computer**. These groups authenticate the local CLI and inspect the existing project. They do not change hosted databases, environment variables, deployments or protection. Send only the final safe summary/table from Group 3. Stop there for the isolation review.

Do not run commands in VS Code's Open File dialog. Do not paste `PS C:\...>` prompts or `>>` continuation prompts. Keep each group together in the same terminal. This handoff resumes the published `e0a250d44d69c2c9882374f2a4629443c48cc729` checkpoint; subsequent handoff/documentation commits are descendants, not a reconstruction. A new empty local checkout preserves existing development folders.

No further Vercel login attempts will run in the ChatGPT workspace. The local Windows login uses your normal browser; never send a password, API token, Supabase key, .env file or raw API response in chat. Do not use PowerShell transcription or CLI --debug/--verbose while entering secrets.

| You run locally | Assistant can complete independently |
| --- | --- |
| Windows Vercel login; read-only scope/project checks | Verify Git checkpoint, package integrity, SQL dependency compatibility and collision checks through read-only Supabase access |
| Five branch-specific variable additions after the gate | After reviewing Group 3: perform only the approved Personal schema/account setup, then verify and publish a nonsecret hosted-readiness receipt |
| Explicit isolated Preview deployment after the second gate | Maintain recovery/docs; inspect safe deployment results and perform available authenticated regressions once access exists |
| Normal protected Preview browser login, physical phone/tablet checks | Prepare acceptance cases, investigate reported failures without touching production |

## Group 1 - fresh recovery checkout (local files only)

```powershell
Set-Location $HOME
$DoorGoFolder = Join-Path $HOME 'DoorGo-hosted-test-handoff'
if (Test-Path $DoorGoFolder) { throw 'This folder already exists. Stop; do not overwrite it.' }
git clone --single-branch --branch development/doorgo-test-environment https://github.com/bigbthebuilder-hue/doorgo-new-app.git $DoorGoFolder
if ($LASTEXITCODE -ne 0) { throw 'Clone failed. Stop.' }
Set-Location $DoorGoFolder
```

```powershell
git merge-base --is-ancestor e0a250d44d69c2c9882374f2a4629443c48cc729 HEAD
if ($LASTEXITCODE -ne 0) { throw 'Recovery checkpoint missing. Stop.' }
git status --short --branch
node --version
```

Use Node 20.9 or newer; Node 24 was used for the existing verification. Do not run npm ci, application tests or a local build just for this handoff; those checks are already complete.

## Group 2 - local authentication only

```powershell
npx.cmd --yes vercel@68.0.0 whoami --json
```

If it reports logged out, run this on **your Windows computer**, approve its fresh browser/device request, and wait until the terminal reports success:

```powershell
npx.cmd --yes vercel@68.0.0 login
```

Then confirm:

```powershell
npx.cmd --yes vercel@68.0.0 whoami --json
```

Do not reuse an old device code from this chat. No authentication tokens are requested in chat. Do not use --temporary or accept a replacement project.

## Group 3 - read-only existing-project and environment verification

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Vercel_ReadOnly.ps1'
```

The helper uses GET requests only. It checks the exact project/team, production branch and canonical production deployment; records only safe metadata and checksums under ignored `.vercel/`; and displays branch variable names/scopes without values. CLI 68.0.0 flags were checked against its actual help (older CLI documentation uses different positional syntax).

Expected identity:

| Item | Required |
| --- | --- |
| Project | doorgo-new-app / prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR |
| Team | bigbthebuilder-hues-projects / team_EiLSrOlgkflbOxSYjQzSqWZk |
| Production | READY, main, abd9ed1e0e1eb7695a91af53c676b01e89046719 |
| Development | development/doorgo-test-environment, descendant of e0a250d |
| Automatic Git deployment | Disabled for the development branch |

**STOP HERE NOW.** Send the `READ-ONLY CHECKS PASSED` summary and branch-variable table. If the command fails, send only its short error, not raw API output. If production has legitimately advanced, the assistant must review the new baseline rather than weakening the check. An existing local baseline must be compared with `-Compare`, not overwritten.

The helper does not create `.vercel/project.json`, call link/create, pull secret files, change deployment protection or use a protection-bypass token. All future CLI commands explicitly name the existing project and team. Do not run `vercel env ls --json` or `vercel api ...` by hand and paste the raw result; readable values can be present.

## Gate A - assistant review and approved Test backend setup

There are **no database or Vercel mutation commands in Groups 1-3**. Before going further, the assistant must confirm project identity, current production/protection metadata and the five variable scopes from Group 3. Any existing variable specifically assigned to this branch must be reviewed; do not overwrite or remove it automatically.

Read-only Supabase checks at preparation found: zero dg_ relation/type/routine collisions and zero reserved account ID/email collisions in Personal; approximately 21.9 MB database size; all 139 source routine definitions matching the reviewed package; 41 production DoorGo tables and no atomic wrapper installed in Commercial. These findings are not evidence that the Test backend is installed.

After the Group 3 isolation review, the assistant can use the existing Supabase connection for the approved scoped Personal baseline, four synthetic accounts, fixtures and atomic wrapper. It must recheck collisions at execution, preserve shared Auth settings/default privileges/other apps, and publish `supabase/development/hosted-readiness.json` only after actual hosted verification. That file must identify Personal ref `pxklvpkngpyglrgiwmwy` and verify schema, atomic wrapper and fixture accounts. It is intentionally absent now. It must contain no keys/passwords/customer data. No broad migration replay/reset and no Commercial migrations.

## Current next step - verify installed backend and four signed-in users

The four Auth identities are independently confirmed. Synthetic fixtures and the transactional save extension are installed only in Personal. Database role, permission, atomic rollback and stale-save checks passed; Auth records and shared default privileges remained unchanged. The connector did not establish overlapping writer execution, so true simultaneous-user acceptance remains open.

Pull the published readiness receipt and run the owner-computer verification:

```powershell
git pull --ff-only origin development/doorgo-test-environment
if ($LASTEXITCODE -ne 0) { throw 'Pull failed. Stop.' }
```

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Verify_Test_Backend.ps1' -VerifyLogin
```

The helper asks invisibly for Personal's publishable key and server-only secret/service-role key. It imports the already-created DPAPI credential files locally, logs in the four synthetic users, checks each own Jobs permission and synthetic-job RPC read with that user's actual JWT, then signs out only the sessions it created (local scope). No password/token is displayed or saved; no order, account configuration, shared Auth setting or Vercel setting is changed. These are real login/session checks, not a claim that the entire operation is read-only. The default mode without -VerifyLogin remains read-only.

Expected summary starts `PERSONAL TEST BACKEND VERIFIED: four synthetic JWT logins...`. Share only that short result. Do not add Vercel variables or deploy until it passes and the protection/scope snapshot is captured. No application tests/builds or account-creation rerun is required for this step.

## Completed account creation - retained instructions (do not repeat)

The owner has now verified Vercel identity, protection and Production abd9ed1 through local CLI. The Personal-only schema baseline has been applied and verified. Do not repeat the schema setup or run Group 4/5 yet.

From the existing clean Windows checkout, update the preserved branch:

```powershell
git pull --ff-only origin development/doorgo-test-environment
if ($LASTEXITCODE -ne 0) { throw 'Pull failed. Preserve local files and stop.' }
```

Obtain the **server-only secret/service-role key from Personal app files**, project ref pxklvpkngpyglrgiwmwy (Project Settings > API Keys). This is obtaining the execution credential, not repeating the completed Auth settings review. Never use Commercial's key and never send a key in chat.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Create_Test_Accounts.ps1'
```

Before normal provisioning, run the corrected read-only connection mode and send its short result:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Create_Test_Accounts.ps1' -CheckConnection
```

This mode asks for the key locally and makes only the pinned Personal profile GET; it returns before Auth account creation. Keep the existing local receipt. No key rotation or security-setting change is required for this compatibility fix.

Enter that key only at the helper's hidden local prompt. The helper pins Personal's URL, validates the key role and the schema receipt, GET-checks all four exact account IDs before POST, and creates only the approved .invalid synthetic accounts with confirmed emails (no invitations or email sends). It never lists/edits/deletes unrelated users or changes shared Auth settings.

Strong unique passwords are generated on your PC and exported as Windows DPAPI-protected PSCredential files under `%LOCALAPPDATA%\DoorGo-Test-Accounts`, outside the repository and every recovery archive. Only the same Windows user/computer can decrypt them. A local creation nonce proves ownership on retries. Credentials are stored before each API create; a lost response can be recovered by re-running without resetting an account. Unknown/mismatched existing accounts cause a stop before any new creates. Keep this local folder; do not upload it or paste raw diagnostics. Actual Windows DPAPI/API execution remains to be confirmed on your PC; the helper's interruption, collision and repeat-run paths passed mocked PowerShell verification.

Send only the success summary. Then the assistant will independently verify the four IDs/markers, apply synthetic fixtures and the atomic extension, and publish the final hosted-readiness receipt. Only after that receipt and Group 4 pass may the five Vercel variables be added. No Preview can be deployed yet.

Later login access: the public aliases are doorgo-test-admin@example.invalid, doorgo-test-editor-a@example.invalid, doorgo-test-editor-b@example.invalid and doorgo-test-viewer@example.invalid. Their passwords are not present in Git, chat or ZIP. Use the encrypted local PSCredential files for an owner-controlled handoff when the protected Preview is ready; do not copy encrypted credential files to another PC expecting them to decrypt there. Share credentials through your own approved password manager if two-computer acceptance needs them.

## Group 4 - obtain verified readiness and check the real Test endpoint

**Do not run yet.** Run only after the assistant confirms the scoped backend setup and publishes its verified receipt. No new implementation/testing is required merely to pull that receipt.

```powershell
git pull --ff-only origin development/doorgo-test-environment
if ($LASTEXITCODE -ne 0) { throw 'Pull failed. Preserve local files and stop.' }
if (Test-Path '.\.vercel\doorgo-readonly-baseline.json') {
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Vercel_ReadOnly.ps1' -Compare
} else {
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Vercel_ReadOnly.ps1'
}
```

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Verify_Test_Backend.ps1' -VerifyLogin
```

The second helper requires the published readiness receipt, prompts invisibly for **Personal app files** keys, verifies the pinned provider and four identities, and with -VerifyLogin checks real synthetic JWT logins/permissions/RPC reads and signs out only those new sessions. It makes no job or account-configuration changes; session creation/sign-out is intentional. All keys/passwords/tokens stay on the owner PC. Never enter Commercial keys. The owner must obtain keys directly from Personal's Dashboard; do not send them here. Shared Auth settings remain as already reviewed.

## Group 5 - add the five branch-only Vercel settings

**Do not run yet.** Gate A and Group 4 must have passed, and the assistant must have reviewed any pre-existing branch variables. These commands deliberately have no --force/update/remove option: an existing-variable conflict must stop for review. Each add targets only Preview plus the exact development branch; no general Preview or Production values are edited.

First URL (not a secret):

```powershell
'https://pxklvpkngpyglrgiwmwy.supabase.co' | npx.cmd --yes vercel@68.0.0 env add SUPABASE_URL --environment preview --git-branch development/doorgo-test-environment --project prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR --scope bigbthebuilder-hues-projects --no-sensitive --yes
if ($LASTEXITCODE -ne 0) { throw 'Add failed. Stop; do not overwrite an existing variable.' }
```

Server-only key: enter the same verified **Personal** service/secret key at the local hidden CLI value prompt, never on the command line:

```powershell
npx.cmd --yes vercel@68.0.0 env add SUPABASE_SERVICE_ROLE_KEY --environment preview --git-branch development/doorgo-test-environment --project prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR --scope bigbthebuilder-hues-projects --sensitive
if ($LASTEXITCODE -ne 0) { throw 'Add failed. Stop.' }
```

Server anon compatibility setting: enter the verified Personal **publishable/anon** key, not the service key:

```powershell
npx.cmd --yes vercel@68.0.0 env add SUPABASE_ANON_KEY --environment preview --git-branch development/doorgo-test-environment --project prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR --scope bigbthebuilder-hues-projects --sensitive
if ($LASTEXITCODE -ne 0) { throw 'Add failed. Stop.' }
```

Browser URL (not a secret):

```powershell
'https://pxklvpkngpyglrgiwmwy.supabase.co' | npx.cmd --yes vercel@68.0.0 env add NEXT_PUBLIC_SUPABASE_URL --environment preview --git-branch development/doorgo-test-environment --project prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR --scope bigbthebuilder-hues-projects --no-sensitive --yes
if ($LASTEXITCODE -ne 0) { throw 'Add failed. Stop.' }
```

Browser key: enter the same verified Personal **publishable/anon** key. Never put a service/secret key in this field:

```powershell
npx.cmd --yes vercel@68.0.0 env add NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY --environment preview --git-branch development/doorgo-test-environment --project prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR --scope bigbthebuilder-hues-projects --sensitive
if ($LASTEXITCODE -ne 0) { throw 'Add failed. Stop.' }
```

Run one small block at a time. If a command fails after earlier adds succeeded, **do not rerun all five**, use --force, delete broad scopes or deploy. Send only the failed variable name and short error so the partial branch-only state can be reconciled safely. Do not add email keys, system identity variables, production aliases or development-local overrides. Public publishable keys are designed to reach the browser; sensitive storage does not make them server secrets. The service key must remain server-only.

## Group 6 - verify scopes and unchanged Production/protection

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Vercel_ReadOnly.ps1' -Compare -RequireTestVariables
```

**STOP for Gate B review before deployment.** Share only the safe summary/table. It must show exactly one record for each of the five names with `preview` as its sole target and the exact development branch. Checksums must match the original Production/other-scope records and protection. System identity variables must be available from Vercel; never fake `VERCEL_PROJECT_ID`, `VERCEL_ENV` or `VERCEL_GIT_COMMIT_REF` to make a failed build pass. A missing/unknown system-variable setting requires explicit review.

## Group 7 - explicit isolated Preview only

**Do not run yet.** Run after Gate B review. No unrestricted automatic deployment is enabled. From the same clean, verified development checkout:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Vercel_ReadOnly.ps1' -Compare -RequireTestVariables
if ($LASTEXITCODE -ne 0) { throw 'Pre-deploy isolation check failed. Stop.' }
$DoorGoBranch = (git branch --show-current).Trim()
if ($DoorGoBranch -cne 'development/doorgo-test-environment') { throw 'Wrong branch. Stop.' }
$DoorGoHead = (git rev-parse HEAD).Trim()
```

```powershell
npx.cmd --yes vercel@68.0.0 deploy . --environment preview --project prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR --scope bigbthebuilder-hues-projects --meta "githubCommitRef=$DoorGoBranch" --meta "githubCommitSha=$DoorGoHead" --yes
if ($LASTEXITCODE -ne 0) { throw 'Preview failed. Stop; do not change identity guards, protection or Production.' }
```

This uploads the clean local source to the existing project; metadata records the actual Git branch/SHA. Deployment identity still comes independently from Vercel system variables. Early application guards reject incorrect project, branch, build/runtime identity or inherited Live URLs. CLI versus Git-source provenance can differ: verify the resulting deployment metadata before acceptance. If the platform does not supply the expected Git branch identity, stop and investigate the deployment's provenance rather than supplying fake system variables.

Do not use --prod, --temporary, --create-if-missing, promote, rollback, link-to-new-project or a replacement Vercel project. Do not use --verify or create a protection-bypass secret; retain existing Deployment Protection. Do not redeploy older Preview versions or change main. The development branch's automatic-deployment hold remains false.

## Group 8 - read-only deployment verification and practical acceptance

Paste only the new Preview URL (not an authorization URL/token) at the local prompt:

```powershell
$DoorGoPreview = Read-Host 'New isolated Preview URL'
$DoorGoPreviewUri = [uri]$DoorGoPreview
if ($DoorGoPreviewUri.Scheme -cne 'https' -or $DoorGoPreviewUri.Host -notlike '*.vercel.app' -or $DoorGoPreviewUri.Host -ceq 'doorgo-new-app.vercel.app') { throw 'Unexpected Preview URL. Stop.' }
npx.cmd --yes vercel@68.0.0 inspect $DoorGoPreview --scope bigbthebuilder-hues-projects
```

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Vercel_ReadOnly.ps1' -Compare -RequireTestVariables
```

Send the Preview URL and normal inspect summary. Confirm Ready + Preview + correct existing project + actual development SHA. Open it normally through existing Vercel protection; do not disable protection for testing. A stable branch URL can be used only after confirming its assignment to this isolated Preview. No custom domain/DNS changes are required.

Remaining acceptance: Test banner/title and separate installed PWA; four test-account permissions; synthetic-only jobs; saving quantities and identifiers atomically; failed saves and conflicting revisions; two independent sessions; no real email/Google changes; MC-01 preservation; phone portrait/keyboard/Done behavior; tablet orientations; desktop intake; labels/work orders/individual IDs; requested phone screenshots. Share credentials only through an approved secure handoff outside chat/Git/recovery archives. No real customer orders are used.

## Rollback / stop conditions

A failed readiness/scope/project check means stop before deployment. A failed Preview means leave Production and older previews alone. Application/database rollback remains in `docs/development-environment-recovery.md` and `supabase/development/rollback.sql`; it is scoped, marker-guarded and uses no CASCADE. Do not run it without reviewing the actual hosted state and target. For partial Vercel variable changes, remove or correct only exact branch records that this setup created, after review; never remove an entire Preview or Production scope. No blanket rollback command is provided because IDs and created records do not exist yet.

## Verification status and references

The existing application implementation, schema compile, atomic-save regressions, TypeScript/lint and optimized build are already verified at the preserved checkpoint. This handoff does not rerun them. New PowerShell helpers were parsed and exercised under PowerShell 7.5.4 on Linux with mocked Vercel/Supabase responses; actual Windows PowerShell 5.1 execution remains a manual check; real Windows CLI behavior and authenticated project access require Groups 1-3. No hosted mutation or deployment is claimed by this document.

CLI flag source: actual `vercel@68.0.0` help for project inspect, api, env add/list, deploy and inspect. Official references: https://vercel.com/docs/cli/env, https://vercel.com/docs/environment-variables, https://vercel.com/docs/projects/deploy-from-cli. Branch-specific Preview values override general Preview values; Production is a separate target. Readable values can appear in JSON env listings, so helpers project metadata only and never print raw values.

### Secret-key HTTP compatibility correction

Modern sb_secret_ keys are sent in apikey only; legacy service-role JWTs retain the bearer header. Administrative requests explicitly identify the real native PowerShell tool as DoorGo-Test-Setup/1.0 instead of the cmdlet browser-style default. Supabase documents that opaque keys used as bearer tokens and browser-class user agents can produce 401. This does not prove a particular supplied key is valid: the read-only connection mode must pass on the owner PC. Invalid/revoked/wrong-project keys still fail, and no fallback weakens the Personal URL or identity constraints. See [correction](releases/supabase-secret-key-http-fix.md).
