# Offline tests for the new handoff only. All Git, Vercel and HTTP calls are mocked.
$ErrorActionPreference='Stop'
$Fixture = Join-Path ([IO.Path]::GetTempPath()) ('doorgo-handoff-' + [guid]::NewGuid().ToString('N'))
$Original = Get-Location
$global:IncludeBranch=$false
$global:WrongProject=$false
$global:ChangeProtected=$false
$global:BackendCalls=0
$ProjectId='prj_SQaNq0iIXyiBrnoX5HFgbDNGZCqR'
$Branch='development/doorgo-test-environment'
$Names=@('SUPABASE_URL','SUPABASE_SERVICE_ROLE_KEY','SUPABASE_ANON_KEY','NEXT_PUBLIC_SUPABASE_URL','NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY')
function global:git {
    $global:LASTEXITCODE=0
    if ($args[0] -eq 'branch') { return 'development/doorgo-test-environment' }
    if ($args[0] -eq 'rev-parse') { return 'e0a250d44d69c2c9882374f2a4629443c48cc729' }
    if ($args[0] -in @('merge-base','status')) { return }
    throw 'Unexpected mocked Git call'
}
function global:npx.cmd {
    $global:LASTEXITCODE=0
    $s=$args -join ' '
    if ($s -match 'whoami') { return '{"loggedIn":true}' }
    if ($s -match '/v9/projects/') {
        $p=@{id=$ProjectId;name='doorgo-new-app';accountId='team_EiLSrOlgkflbOxSYjQzSqWZk';link=@{productionBranch='main'};ssoProtection=@{deploymentType='all_except_custom_domains'};autoExposeSystemEnvs=$true}
        if ($global:WrongProject) {$p.id='wrong'}
        return ($p | ConvertTo-Json -Depth 20 -Compress)
    }
    if ($s -match '/v13/deployments/') {return (@{projectId=$ProjectId;target='production';readyState='READY';id='dpl_production_fixture';meta=@{githubCommitSha='abd9ed1e0e1eb7695a91af53c676b01e89046719'}} | ConvertTo-Json -Depth 20 -Compress)}
    if ($s -match '/v10/projects/.+/env') {
        $protected='SENTINEL_DO_NOT_DISCLOSE'
        if ($global:ChangeProtected) {$protected='changed'}
        $rows=@(@{id='live';key='SUPABASE_URL';target=@('production');type='encrypted';value=$protected;updatedAt=1})
        if ($global:IncludeBranch) {foreach($name in $Names) {$rows+=@{id=$name;key=$name;type='sensitive';target=@('preview');gitBranch=$Branch;value='TEST_NOT_A_SECRET';updatedAt=2}}}
        return (@{envs=$rows} | ConvertTo-Json -Depth 20 -Compress)
    }
    throw 'Unexpected mock Vercel call (mutations are not permitted)'
}
function global:Read-Host { if (($args -join ' ') -match 'publishable') {$value='sb_publishable_local_fixture'} else {$value='sb_secret_local_fixture'}; return (ConvertTo-SecureString $value -AsPlainText -Force) }
function global:Invoke-RestMethod {
    param($Uri,$Headers,$Method,$UserAgent)
    if ($UserAgent -cne 'DoorGo-Test-Setup/1.0') {throw 'Missing native administrative user agent'}
    if ($Headers.apikey -like 'sb_secret_*' -and $Headers.ContainsKey('Authorization')) {throw 'Modern secret sent as bearer'}
    if ($Method -ne 'Get' -or !$Uri.StartsWith('https://pxklvpkngpyglrgiwmwy.supabase.co/')) { throw 'Unexpected HTTP operation' }
    $global:BackendCalls++
    if ($Uri.EndsWith('/auth/v1/settings')) {return @{}}
    if ($Uri -like '*/rest/v1/dg_user_profiles*') {return @(1..4 | ForEach-Object {@{user_id=('d0600000-0000-4000-8000-00000000000'+$_);company_location='DoorGo TEST'}})}
    if ($Uri -like '*/auth/v1/admin/users/*') {return @{id=$Uri.Split('/')[-1];app_metadata=@{doorgo_test=$true}}}
    throw 'Unexpected HTTP endpoint'
}
function Assert-Failure {
    param([scriptblock]$Action,[string]$Pattern)
    $failed=$false
    try { & $Action | Out-Null } catch { if ($_.Exception.Message -notmatch $Pattern) {throw};$failed=$true }
    if (!$failed) {throw "Expected failure matching $Pattern"}
}
try {
    New-Item -ItemType Directory -Path (Join-Path $Fixture 'scripts/development') -Force | Out-Null
    Copy-Item (Join-Path $PSScriptRoot 'DoorGo_Vercel_ReadOnly.ps1') (Join-Path $Fixture 'scripts/development/')
    Copy-Item (Join-Path $PSScriptRoot 'DoorGo_Verify_Test_Backend.ps1') (Join-Path $Fixture 'scripts/development/')
    [IO.File]::WriteAllText((Join-Path $Fixture 'vercel.json'),'{"git":{"deploymentEnabled":{"development/doorgo-test-environment":false}}}')
    $read=Join-Path $Fixture 'scripts/development/DoorGo_Vercel_ReadOnly.ps1'
    $backend=Join-Path $Fixture 'scripts/development/DoorGo_Verify_Test_Backend.ps1'
    $output=(& $read *>&1 | Out-String)
    if ($output.Contains('SENTINEL_DO_NOT_DISCLOSE')) {throw 'Secret leaked'}
    $global:IncludeBranch=$true
    & $read -Compare -RequireTestVariables | Out-Null
    $global:WrongProject=$true
    Assert-Failure {& $read -Compare} 'identity mismatch'
    $global:WrongProject=$false
    $global:ChangeProtected=$true
    Assert-Failure {& $read -Compare} 'changed'
    $global:ChangeProtected=$false
    Assert-Failure {& $backend} 'readiness receipt'
    if ($global:BackendCalls -ne 0) {throw 'Backend contacted before receipt'}
    New-Item -ItemType Directory -Path (Join-Path $Fixture 'supabase/development') -Force | Out-Null
    [IO.File]::WriteAllText((Join-Path $Fixture 'supabase/development/hosted-readiness.json'),'{"projectRef":"pxklvpkngpyglrgiwmwy","atomicWrapperVerified":true,"schemaVerified":true,"fixtureAccountsVerified":true}')
    & $backend | Out-Null
    if ($global:BackendCalls -ne 6) {throw 'Unexpected Test-only GET count'}
    Write-Output 'PASS: new PowerShell handoff parser/runtime, sanitized output, branch-only scope comparison, wrong-project denial, protected-scope drift denial, missing receipt zero-network gate and pinned Test-only read verification. All external operations mocked.'
} finally {
    Set-Location $Original
    Remove-Item -LiteralPath $Fixture -Recurse -Force -ErrorAction SilentlyContinue
}
