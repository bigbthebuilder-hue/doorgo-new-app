# Offline tests for the new handoff only. All Git, Vercel and HTTP calls are mocked.
$ErrorActionPreference='Stop'
$Fixture = Join-Path ([IO.Path]::GetTempPath()) ('doorgo-handoff-' + [guid]::NewGuid().ToString('N'))
$Original = Get-Location
$global:IncludeBranch=$false
$global:WrongProject=$false
$global:ChangeProtected=$false
$global:BackendCalls=0
$global:FixtureLogouts=0
$global:FailFixtureRead=$false
$oldOS=$env:OS;$oldLocal=$env:LOCALAPPDATA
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
    param($Uri,$Headers,$Method,$UserAgent,$ContentType,$Body)
    if ($UserAgent -cne 'DoorGo-Test-Setup/1.0') {throw 'Missing native administrative user agent'}
    if ($Headers.apikey -like 'sb_secret_*' -and $Headers.ContainsKey('Authorization')) {throw 'Modern secret sent as bearer'}
    if (!$Uri.StartsWith('https://pxklvpkngpyglrgiwmwy.supabase.co/')) { throw 'Unexpected HTTP target' }
    $global:BackendCalls++
    if ($Method -eq 'Post' -and $Uri.EndsWith('/auth/v1/token?grant_type=password')) {
        if ($Headers.apikey -cne 'sb_publishable_local_fixture' -or $Headers.ContainsKey('Authorization')) {throw 'Incorrect login headers'}
        $payload=$Body | ConvertFrom-Json
        $aliases=@('admin','editor-a','editor-b','viewer')
        $idx=[array]::IndexOf($aliases,($payload.email -replace '^doorgo-test-','' -replace '@example.invalid$',''))
        if ($idx -lt 0 -or !$payload.password) {throw 'Unexpected login identity'}
        $id='d0600000-0000-4000-8000-00000000000'+($idx+1)
        return @{access_token=('fixture-'+$id);user=@{id=$id}}
    }
    if ($Method -eq 'Post' -and $Uri.EndsWith('/auth/v1/logout?scope=local')) {$global:FixtureLogouts++;return @{}}
    if ($Uri.EndsWith('/auth/v1/user') -or $Uri -like '*/dg_user_permissions?*' -or $Uri.EndsWith('/rpc/dg_get_native_job')) {
        if ($Headers.apikey -cne 'sb_publishable_local_fixture' -or $Headers.Authorization -notlike 'Bearer fixture-*') {throw 'Authenticated fixture requests require user tokens and public key'}
        $id=$Headers.Authorization.Substring('Bearer fixture-'.Length)
        if ($Uri.EndsWith('/auth/v1/user') -and $Method -eq 'Get') {return @{id=$id;app_metadata=@{doorgo_test=$true}}}
        if ($Uri -like '*/dg_user_permissions?*' -and $Method -eq 'Get') {return @(@{permission_key='jobs';access_level=$(if($id.EndsWith('4')){'view'}else{'use'})})}
        if ($Uri.EndsWith('/rpc/dg_get_native_job') -and $Method -eq 'Post') {
            if ($global:FailFixtureRead) {$global:FailFixtureRead=$false;throw 'Fixture read failure'}
            return @{job=@{internal_job_id='d0610000-0000-4000-8000-000000000001';customer='TEST Fictional Builder'}}
        }
        throw 'Unexpected fixture method'
    }
    if ($Method -ne 'Get') {throw 'Unexpected HTTP mutation'}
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
    $env:OS='Windows_NT';$env:LOCALAPPDATA=Join-Path $Fixture 'local'
    $vault=Join-Path $env:LOCALAPPDATA 'DoorGo-Test-Accounts'
    New-Item -ItemType Directory -Path $vault -Force | Out-Null
    foreach($n in 1..4) {[IO.File]::WriteAllText((Join-Path $vault ('d0600000-0000-4000-8000-00000000000'+$n+'.credential.xml')),'MOCK_ENCRYPTED_CREDENTIAL')}
    function global:Import-Clixml {
        param([string]$LiteralPath)
        $n=[int]([IO.Path]::GetFileName($LiteralPath).Split('.')[0].Substring(35,1))
        $alias=@('admin','editor-a','editor-b','viewer')[$n-1]
        return [Management.Automation.PSCredential]::new(('doorgo-test-'+$alias+'@example.invalid'),(ConvertTo-SecureString 'MOCK_LOCAL_PASSWORD' -AsPlainText -Force))
    }
    $global:BackendCalls=0
    & $backend -VerifyLogin | Out-Null
    if ($global:FixtureLogouts -ne 4 -or $global:BackendCalls -ne 26) {throw 'All four scoped sessions were not verified/signed out'}
    $global:FailFixtureRead=$true
    Assert-Failure {& $backend -VerifyLogin} 'verification failed at'
    if ($global:FixtureLogouts -ne 5) {throw 'A failed fixture read left its created test session open'}
    Write-Output 'PASS: new PowerShell handoff parser/runtime, sanitized output, branch-only scope comparison, wrong-project denial, protected-scope drift denial, missing receipt zero-network gate and pinned Test-only read verification, four optional JWT login/permission/RPC checks, and local session sign-out on success/failure. All external operations mocked.'
} finally {
    $env:OS=$oldOS;$env:LOCALAPPDATA=$oldLocal
    Set-Location $Original
    Remove-Item -LiteralPath $Fixture -Recurse -Force -ErrorAction SilentlyContinue
}
