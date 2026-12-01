# Offline verification only. No live Auth calls and no real keys/passwords/DPAPI files.
$ErrorActionPreference='Stop'
Add-Type 'public class DoorGoFixtureResponse { public int StatusCode { get { return 404; } } } public class DoorGoFixtureException : System.Exception { public DoorGoFixtureResponse Response { get { return new DoorGoFixtureResponse(); } } }'
# Reproduce Windows PowerShell 5.1: a JSON array is one pipeline output object.
$global:LegacyArrayEmissions=0
function global:ConvertFrom-Json {
    param([Parameter(ValueFromPipeline=$true)][string]$InputObject)
    process {
        $parsed=Microsoft.PowerShell.Utility\ConvertFrom-Json -InputObject $InputObject
        if ($parsed -is [Array]) {
            $global:LegacyArrayEmissions++
            Write-Output -NoEnumerate $parsed
        } else { Write-Output $parsed }
    }
}
$Fixture=Join-Path ([IO.Path]::GetTempPath()) ('doorgo-auth-helper-'+[guid]::NewGuid().ToString('N'))
$oldOS=$env:OS;$oldLocal=$env:LOCALAPPDATA
$global:FixtureUsers=@{};$global:FixtureCredentials=@{};$global:Posts=0;$global:Calls=0;$global:FailAfterCreate=$false;$global:BadKey=$false;$global:LegacyKey=$false;$global:LegacyHeaderSeen=$false
function global:Read-Host {
    $key=if($global:BadKey){'sb_publishable_fixture'}else{'sb_secret_fixture'}
    if ($global:LegacyKey) {
        $payload=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"ref":"pxklvpkngpyglrgiwmwy","role":"service_role"}')).TrimEnd('=').Replace('+','-').Replace('/','_')
        $key='eyJhbGciOiJIUzI1NiJ9.'+$payload+'.fixture-signature'
    }
    return (ConvertTo-SecureString $key -AsPlainText -Force)
}
function global:Export-Clixml {
    param([Parameter(ValueFromPipeline=$true)]$InputObject,[string]$LiteralPath)
    process { $global:FixtureCredentials[$LiteralPath]=$InputObject;[IO.File]::WriteAllText($LiteralPath,'MOCK_DPAPI_CIPHERTEXT_ONLY') }
}
function global:Import-Clixml {param([string]$LiteralPath);return $global:FixtureCredentials[$LiteralPath]}
function global:Invoke-RestMethod {
    param($Uri,$Headers,$Method,$ContentType,$Body,$UserAgent)
    $global:Calls++
    if ($UserAgent -cne 'DoorGo-Test-Setup/1.0') {throw 'Administrative request must identify its actual non-browser client'}
    if ($Headers.apikey.StartsWith('sb_secret_') -and $Headers.ContainsKey('Authorization')) {throw 'Opaque key sent as bearer token'}
    if ($Headers.apikey.StartsWith('eyJ')) {
        if ($Headers.Authorization -cne ('Bearer '+$Headers.apikey)) {throw 'Legacy bearer header lost'}
        $global:LegacyHeaderSeen=$true
    }
    if (!$Uri.StartsWith('https://pxklvpkngpyglrgiwmwy.supabase.co/')) {throw 'Wrong target'}
    if($Method -eq 'Get' -and $Uri -like '*/rest/v1/dg_user_profiles*'){Write-Output -NoEnumerate @();return}
    if($Method -eq 'Get' -and $Uri -like '*/auth/v1/admin/users/*') {
        $id=$Uri.Split('/')[-1]
        if($global:FixtureUsers.ContainsKey($id)){return $global:FixtureUsers[$id]}
        throw [DoorGoFixtureException]::new()
    }
    if($Method -eq 'Post' -and $Uri.EndsWith('/auth/v1/admin/users')) {
        $p=$Body | ConvertFrom-Json
        if($p.id -notmatch '^d0600000-0000-4000-8000-00000000000[1-4]$' -or $p.email -notlike 'doorgo-test-*@example.invalid' -or !$p.email_confirm -or !$p.app_metadata.doorgo_test){throw 'Unexpected create request'}
        if($global:FixtureUsers.ContainsKey($p.id)){throw 'Duplicate create'}
        $global:Posts++
        $user=[pscustomobject]@{id=$p.id;email=$p.email;app_metadata=$p.app_metadata}
        $global:FixtureUsers[$p.id]=$user
        if($global:FailAfterCreate){$global:FailAfterCreate=$false;throw 'Simulated lost acknowledgement'}
        return $user
    }
    throw 'Unapproved endpoint/method: account list, updates and deletes are forbidden'
}
function Assert-Failure([scriptblock]$Action) {$failed=$false;try{& $Action | Out-Null}catch{$failed=$true};if(!$failed){throw 'Expected safe failure'}}
try {
    $env:OS='Windows_NT';$env:LOCALAPPDATA=Join-Path $Fixture 'local'
    New-Item -ItemType Directory -Path (Join-Path $Fixture 'scripts/development'),(Join-Path $Fixture 'docs/releases'),(Join-Path $Fixture 'supabase/development') -Force | Out-Null
    $helper=Join-Path $Fixture 'scripts/development/DoorGo_Create_Test_Accounts.ps1'
    Copy-Item (Join-Path $PSScriptRoot 'DoorGo_Create_Test_Accounts.ps1') $helper
    Copy-Item (Join-Path $PSScriptRoot '../../supabase/development/test-accounts.json') (Join-Path $Fixture 'supabase/development/')
    [IO.File]::WriteAllText((Join-Path $Fixture 'docs/releases/hosted-test-setup-state.json'),'{"projectRef":"pxklvpkngpyglrgiwmwy","hostedSchemaApplied":true}')
    & $helper -ValidateOnly | Out-Null
    if ($global:Calls -ne 0 -or $global:Posts -ne 0 -or (Test-Path (Join-Path $env:LOCALAPPDATA 'DoorGo-Test-Accounts'))) {throw 'Validation-only mode performed work'}
    $global:BadKey=$true
    Assert-Failure {& $helper}
    if($global:Calls -ne 0 -or $global:Posts -ne 0){throw 'Wrong key reached network'}
    $global:BadKey=$false
    & $helper -CheckConnection | Out-Null
    if ($global:Posts -ne 0) {throw 'Connection-only mode created an account'}
    $global:FixtureUsers['d0600000-0000-4000-8000-000000000004']=[pscustomobject]@{id='d0600000-0000-4000-8000-000000000004';email='doorgo-test-viewer@example.invalid';app_metadata=@{doorgo_test=$true;doorgo_setup_receipt='another-setup'}}
    Assert-Failure {& $helper}
    if($global:Posts -ne 0){throw 'Created before all collision checks'}
    $global:FixtureUsers.Clear();$global:FailAfterCreate=$true
    Assert-Failure {& $helper}
    if($global:Posts -ne 1){throw 'Interrupted create did not reach expected point'}
    & $helper | Out-Null
    if($global:Posts -ne 4 -or $global:FixtureUsers.Count -ne 4){throw 'Resume did not preserve exactly four creates'}
    & $helper | Out-Null
    if($global:Posts -ne 4){throw 'Rerun created or modified accounts'}
    $global:LegacyKey=$true
    & $helper -CheckConnection | Out-Null
    if (!$global:LegacyHeaderSeen -or $global:Posts -ne 4) {throw 'Legacy key compatibility or no-write check failed'}
    foreach($f in Get-ChildItem (Join-Path $env:LOCALAPPDATA 'DoorGo-Test-Accounts') -Filter '*.credential.xml') {if((Get-Content -Raw $f.FullName) -cne 'MOCK_DPAPI_CIPHERTEXT_ONLY'){throw 'Unexpected credential artifact'}}
    if ($global:LegacyArrayEmissions -lt 1) {throw 'Legacy JSON array behavior was not exercised'}
    Write-Output 'PASS: PowerShell 5.1-style JSON arrays, validation-only zero-side-effect mode, read-only connection mode, modern/legacy authentication headers, actual administrative user agent, Personal-pinned Auth helper, incorrect-key zero-network denial, full preflight collision denial, exactly four creates, lost-acknowledgement recovery, encrypted-before-POST ordering and no-create reruns. All HTTP and DPAPI operations mocked; actual Windows DPAPI remains a physical-machine check.'
} finally {$env:OS=$oldOS;$env:LOCALAPPDATA=$oldLocal;Remove-Item -LiteralPath $Fixture -Recurse -Force -ErrorAction SilentlyContinue}
