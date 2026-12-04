#Requires -Version 5.1
[CmdletBinding()]
param([switch]$Compare, [switch]$RequireTestVariables)
$ErrorActionPreference = 'Stop'
$ProjectId = 'prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR'
$TeamId = 'team_EiLSrOlgkflbOxSYjQzSqWZk'
$Scope = 'bigbthebuilder-hues-projects'
$Branch = 'development/doorgo-test-environment'
$Checkpoint = 'e0a250d44d69c2c9882374f2a4629443c48cc729'
$Names = @('SUPABASE_URL','SUPABASE_SERVICE_ROLE_KEY','SUPABASE_ANON_KEY','NEXT_PUBLIC_SUPABASE_URL','NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY')
$Root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
Set-Location $Root
function Invoke-DoorGoVercelJson {
    param([string[]]$Arguments)
    $errorFile = [IO.Path]::GetTempFileName()
    $previousPreference = $ErrorActionPreference
    try {
        # Windows PowerShell 5.1 treats native stderr warnings as error records.
        $ErrorActionPreference = 'Continue'
        $lines = @(& npx.cmd --yes vercel@68.0.0 @Arguments 2> $errorFile)
        $nativeCode = $LASTEXITCODE
        $ErrorActionPreference = $previousPreference
        if ($nativeCode -ne 0) { throw ('Read-only CLI failed at ' + ($Arguments[0..([Math]::Min(1,$Arguments.Count-1))] -join ' ') + '. Stop; no hosted changes were made. Do not paste raw API responses.') }
        return (($lines -join "`n") | ConvertFrom-Json)
    } finally {
        $ErrorActionPreference = $previousPreference
        Remove-Item -LiteralPath $errorFile -Force -ErrorAction SilentlyContinue
    }
}
function Get-DoorGoDigest {
    param($Value)
    $json = ConvertTo-Json -InputObject $Value -Depth 60 -Compress
    $hash = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($hash.ComputeHash([Text.Encoding]::UTF8.GetBytes($json)))).Replace('-','').ToLowerInvariant() }
    finally { $hash.Dispose() }
}
$currentBranch = (& git branch --show-current).Trim()
if ($LASTEXITCODE -ne 0 -or $currentBranch -cne $Branch) { throw 'Wrong Git branch. Stop.' }
& git merge-base --is-ancestor $Checkpoint HEAD
if ($LASTEXITCODE -ne 0) { throw 'Recovery checkpoint is not an ancestor. Stop.' }
if (@(& git status --porcelain).Count -ne 0) { throw 'Working tree contains changes. Preserve them and stop.' }
$hold = Get-Content -Raw vercel.json | ConvertFrom-Json
if ($hold.git.deploymentEnabled.$Branch -ne $false) { throw 'Development automatic-deployment hold is missing.' }
$who = Invoke-DoorGoVercelJson -Arguments @('whoami','--json')
if ($who.loggedIn -eq $false) { throw 'CLI is logged out. Complete login locally; do not send a token.' }
$project = Invoke-DoorGoVercelJson -Arguments @('api',("/v9/projects/{0}" -f $ProjectId),'--scope',$Scope)
if ($project.id -cne $ProjectId -or $project.name -cne 'doorgo-new-app' -or $project.accountId -cne $TeamId) { throw 'Existing project/team identity mismatch.' }
if ($project.link.productionBranch -cne 'main') { throw 'Unexpected production branch. Stop for review.' }
$production = Invoke-DoorGoVercelJson -Arguments @('api','/v13/deployments/doorgo-new-app.vercel.app','--scope',$Scope)
if ($production.projectId -cne $ProjectId -or $production.target -cne 'production' -or $production.readyState -cne 'READY') { throw 'Production baseline could not be verified.' }
$productionSha = $production.meta.githubCommitSha
if (!$productionSha -and $production.gitSource) { $productionSha = $production.gitSource.sha }
if ($productionSha -cne 'd5b32a95ee41a38075ab0f3d2e5e12ab3839601b') { throw 'Production has moved from the reviewed baseline. Stop for review; do not deploy.' }
$all = Invoke-DoorGoVercelJson -Arguments @('api',("/v10/projects/{0}/env?decrypt=false" -f $ProjectId),'--scope',$Scope)
if ($null -eq $all.envs) { throw 'Unexpected environment-variable response shape.' }
$rows = @($all.envs)
$branchRows = @($rows | Where-Object { $_.gitBranch -ceq $Branch -and @($_.target) -contains 'preview' })
$protectedRows = @($rows | Where-Object { !($_.gitBranch -ceq $Branch -and @($_.target) -contains 'preview' -and $Names -ccontains $_.key) } | Sort-Object id)
# Values are held only in process memory and hashed. They are never displayed or written.
$protectedDigest = Get-DoorGoDigest -Value $protectedRows
$protectionDigest = Get-DoorGoDigest -Value @($project.ssoProtection,$project.passwordProtection,$project.trustedIps,$project.link.productionBranch)
$branchMetadata = @($branchRows | Sort-Object key | Select-Object id,key,type,target,gitBranch,updatedAt)
$report = [ordered]@{
    projectId=$ProjectId; projectName=$project.name; teamId=$TeamId; branch=$Branch
    recoveryCheckpoint=$Checkpoint; inspectedHead=(& git rev-parse HEAD).Trim()
    productionCommit=$productionSha; productionDeployment=$production.id
    productionReady=$production.readyState
    systemEnvironmentVariables=$project.autoExposeSystemEnvs
    ssoProtection=$project.ssoProtection; passwordProtectionEnabled=($null -ne $project.passwordProtection)
    protectedEnvironmentDigest=$protectedDigest; deploymentProtectionDigest=$protectionDigest
    branchVariables=$branchMetadata; checkedUtc=[DateTime]::UtcNow.ToString('o')
}
$folder = Join-Path $Root '.vercel'
if (!(Test-Path $folder)) { New-Item -ItemType Directory -Path $folder | Out-Null }
$baseline = Join-Path $folder 'doorgo-readonly-baseline.json'
$advanceProductionBaseline = $false
if ($Compare) {
    if (!(Test-Path $baseline)) { throw 'Initial read-only baseline is missing.' }
    $before = Get-Content -Raw $baseline | ConvertFrom-Json
    if ($before.projectId -cne $ProjectId -or $before.protectedEnvironmentDigest -cne $protectedDigest -or $before.deploymentProtectionDigest -cne $protectionDigest) { throw 'Another environment scope or protection settings changed. Stop for review.' }
    if ($before.productionCommit -cne $productionSha -or $before.productionDeployment -cne $production.id) {
        # One reviewed Production transition for the accepted Shop Time, Calendar capacity and salesperson release.
        $advanceProductionBaseline = $before.productionCommit -ceq '663d051c7f1a30ac73910380b70bdb6ee43d4940' -and
            $productionSha -ceq 'd5b32a95ee41a38075ab0f3d2e5e12ab3839601b' -and $production.id -ceq 'dpl_7P2ptno9eDuWBujaA3xNmtTzi7eB'
        if (!$advanceProductionBaseline) { throw 'Production deployment differs from the reviewed baseline. Stop for review.' }
    }
} elseif (Test-Path $baseline) {
    throw 'Read-only baseline already exists. Use -Compare; do not overwrite it.'
} else {
    [IO.File]::WriteAllText($baseline,($report | ConvertTo-Json -Depth 20),[Text.UTF8Encoding]::new($false))
}
if ($RequireTestVariables) {
    foreach ($name in $Names) {
        $match = @($branchRows | Where-Object { $_.key -ceq $name })
        if ($match.Count -ne 1 -or @($match[0].target).Count -ne 1 -or $match[0].target[0] -cne 'preview') { throw "Missing, duplicate or mixed-target branch variable: $name" }
    }
    if ($project.autoExposeSystemEnvs -eq $false) { throw 'System deployment identity variables are disabled. Stop; do not spoof them.' }
}
if ($advanceProductionBaseline) {
    [IO.File]::WriteAllText($baseline,($report | ConvertTo-Json -Depth 20),[Text.UTF8Encoding]::new($false))
    Write-Host 'Local baseline advanced to the verified Shop Time, Calendar capacity and salesperson release.'
}
Write-Host 'READ-ONLY CHECKS PASSED. No hosted settings, data or deployments changed.'
Write-Host "Project: $($project.name) | $ProjectId | $TeamId"
Write-Host "Git recovery: $Checkpoint | inspected: $($report.inspectedHead)"
Write-Host "Production: $productionSha | $($production.readyState)"
Write-Host "Deployment protection (SSO): $($project.ssoProtection | ConvertTo-Json -Compress)"
Write-Host "System env auto-exposure: $($project.autoExposeSystemEnvs)"
$branchMetadata | Format-Table key,type,target,gitBranch -AutoSize
Write-Host 'Only this summary/table is safe to share. Do not share raw API responses or local .env files.'
