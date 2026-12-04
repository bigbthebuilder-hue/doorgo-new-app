# Uses the existing owner-authenticated CLI. No secrets or settings are read/changed.
$ErrorActionPreference = 'Stop'
$ExpectedBranch = 'development/doorgo-test-environment'
if ((git branch --show-current).Trim() -cne $ExpectedBranch) { throw 'Wrong branch. Stop.' }
if (git status --porcelain) { throw 'Working tree must be clean. Stop.' }
$Head = (git rev-parse HEAD).Trim()
$Hold = Get-Content -Raw 'vercel.json' | ConvertFrom-Json
if ($Hold.git.deploymentEnabled.$ExpectedBranch -ne $false) { throw 'Automatic deployment hold missing. Stop.' }
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Vercel_ReadOnly.ps1' -Compare -RequireTestVariables
if ($LASTEXITCODE -ne 0) { throw 'Isolation verification failed. Stop.' }
if (!(Test-Path 'node_modules\typescript\bin\tsc')) {
    & npm.cmd ci
    if ($LASTEXITCODE -ne 0) { throw 'Dependency install failed. Stop.' }
}
& node.exe scripts/verify-door-entry-consolidation.mjs
if ($LASTEXITCODE -ne 0) { throw 'Consolidation regression failed. Nothing deployed.' }
& node.exe scripts/verify-door-label-save-contract.mjs
if ($LASTEXITCODE -ne 0) { throw 'Label/persistence regression failed. Nothing deployed.' }
& npx.cmd tsc --noEmit
if ($LASTEXITCODE -ne 0) { throw 'TypeScript failed. Nothing deployed.' }
$env:DOORGO_FINAL_SAVE_CACHE_RUN = [guid]::NewGuid().ToString('N')
Write-Host 'Starting an isolated fresh final-save component registry; existing diagnostics are preserved.'
& npx.cmd playwright test -c playwright-final-job-save.config.ts final-job-save.spec.tsx --workers=1 --headed
if ($LASTEXITCODE -ne 0) { throw 'Targeted browser verification failed. Nothing deployed. Send the test error only.' }
if ((git rev-parse HEAD).Trim() -cne $Head -or (git status --porcelain)) { throw 'Source changed during checks. Stop.' }
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Vercel_ReadOnly.ps1' -Compare -RequireTestVariables
if ($LASTEXITCODE -ne 0) { throw 'Final isolation verification failed. Nothing deployed.' }
$DeployOutput = @(& npx.cmd --yes vercel@68.0.0 deploy . --environment preview --project prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR --scope bigbthebuilder-hues-projects --meta "githubCommitRef=$ExpectedBranch" --meta "githubCommitSha=$Head" --yes)
if ($LASTEXITCODE -ne 0) { throw 'Preview deployment failed. Do not change identity guards or Production.' }
$PreviewUrls = @($DeployOutput | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '\Ahttps://doorgo-new-[a-z0-9]+-bigbthebuilder-hues-projects\.vercel\.app/?\z' } | Sort-Object -Unique)
if ($PreviewUrls.Count -ne 1) { throw 'No unique Test Preview URL was returned. No alias changed.' }
$TestHost = 'doorgo-test-bigbthebuilder-hues-projects.vercel.app'
& npx.cmd --yes vercel@68.0.0 alias set $PreviewUrls[0] $TestHost --scope bigbthebuilder-hues-projects
if ($LASTEXITCODE -ne 0) { throw 'Preview deployed, but the stable Test alias could not be updated.' }
Write-Host "Stable DoorGo Test: https://$TestHost"
Write-Host "Verified Test Preview source: $Head"
