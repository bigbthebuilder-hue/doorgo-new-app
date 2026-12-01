#Requires -Version 5.1
# Default is read-only. Optional -VerifyLogin signs in/out only the four Test accounts; no job/configuration changes.
[CmdletBinding()]
param([switch]$VerifyLogin)
$ErrorActionPreference = 'Stop'
$Base = 'https://pxklvpkngpyglrgiwmwy.supabase.co'
$UserAgent = 'DoorGo-Test-Setup/1.0'
$Expected = @(1..4 | ForEach-Object { 'd0600000-0000-4000-8000-00000000000' + $_ })
$Root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$ReceiptFile = Join-Path $Root 'supabase/development/hosted-readiness.json'
if (!(Test-Path $ReceiptFile)) { throw 'STOP: the assistant has not published a verified hosted-backend readiness receipt. No keys are needed yet.' }
$Receipt = Get-Content -Raw $ReceiptFile | ConvertFrom-Json
if ($Receipt.projectRef -cne 'pxklvpkngpyglrgiwmwy' -or $Receipt.atomicWrapperVerified -ne $true -or $Receipt.schemaVerified -ne $true -or $Receipt.fixtureAccountsVerified -ne $true) { throw 'Invalid or incomplete hosted-backend receipt.' }
function Read-InMemoryValue([string]$Prompt) {
    $secure = Read-Host $Prompt -AsSecureString
    $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer); $secure.Dispose() }
}
function Assert-TestKey([string]$Value,[string]$Role) {
    $prefix = if ($Role -eq 'anon') { 'sb_publishable_' } else { 'sb_secret_' }
    if ($Value.StartsWith($prefix)) { return }
    if (!$Value.StartsWith('eyJ')) { throw 'Incorrect key type.' }
    $part=$Value.Split('.')[1].Replace('-','+').Replace('_','/')
    while ($part.Length % 4) { $part+='=' }
    $payload=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($part)) | ConvertFrom-Json
    if ($payload.ref -cne 'pxklvpkngpyglrgiwmwy' -or $payload.role -cne $Role) { throw 'Wrong project or key role.' }
}
$Stage='checking Personal API keys and fixture identities'
$publicKey = $null; $serverKey = $null; $headers = $null; $password=$null; $loginBody=$null; $session=$null; $userHeaders=$null
try {
    $publicKey = Read-InMemoryValue 'Personal app files publishable key (hidden; never paste in chat)'
    $serverKey = Read-InMemoryValue 'Personal app files service/secret key (hidden; never paste in chat)'
    if (!$publicKey -or !$serverKey) { throw 'A required key is missing.' }
    Assert-TestKey $publicKey 'anon'
    Assert-TestKey $serverKey 'service_role'
    # Test the public key against the pinned Personal endpoint, not a user-entered URL.
    $null = Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base + '/auth/v1/settings') -Headers @{apikey=$publicKey} -Method Get
    $headers = @{apikey=$serverKey}
    if ($serverKey.StartsWith('eyJ')) { $headers.Authorization='Bearer '+$serverKey }
    $profileRoot = Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base + '/rest/v1/dg_user_profiles?select=user_id,company_location') -Headers $headers -Method Get
    $profiles = @(foreach($profile in $profileRoot) { $profile })
    if ($profiles.Count -ne 4) { throw 'Test profile count is not exactly four.' }
    foreach ($profile in $profiles) {
        if ($Expected -cnotcontains $profile.user_id -or $profile.company_location -cne 'DoorGo TEST') { throw 'Unexpected Test enrollment. Stop.' }
    }
    foreach ($id in $Expected) {
        $user = Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base + '/auth/v1/admin/users/' + $id) -Headers $headers -Method Get
        if ($user.id -cne $id -or $user.app_metadata.doorgo_test -ne $true) { throw 'Test Auth identity marker mismatch.' }
    }
    $sessionsVerified=0
    if ($VerifyLogin) {
        if ($env:OS -cne 'Windows_NT') { throw 'Login checks require the owner Windows DPAPI vault.' }
        $vault=Join-Path $env:LOCALAPPDATA 'DoorGo-Test-Accounts'
        $aliases=@('admin','editor-a','editor-b','viewer')
        for($i=0;$i -lt $Expected.Count;$i++) {
            $id=$Expected[$i]
            $Stage='verifying synthetic login '+$aliases[$i]
            $credentialFile=Join-Path $vault ($id+'.credential.xml')
            if (!(Test-Path $credentialFile)) { throw 'Encrypted local Test credentials missing.' }
            $credential=Import-Clixml -LiteralPath $credentialFile
            if ($credential -isnot [Management.Automation.PSCredential] -or $credential.UserName -cne ('doorgo-test-'+$aliases[$i]+'@example.invalid')) { throw 'Credential identity mismatch.' }
            $session=$null
            try {
                $password=$credential.GetNetworkCredential().Password
                $loginBody=@{email=$credential.UserName;password=$password} | ConvertTo-Json -Compress
                $session=Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base+'/auth/v1/token?grant_type=password') -Headers @{apikey=$publicKey} -Method Post -ContentType 'application/json' -Body $loginBody
                $password=$null;$loginBody=$null
                if (!$session.access_token -or $session.user.id -cne $id) { throw 'Signed-in identity mismatch.' }
                $userHeaders=@{apikey=$publicKey;Authorization=('Bearer '+$session.access_token)}
                $currentUser=Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base+'/auth/v1/user') -Headers $userHeaders -Method Get
                if ($currentUser.id -cne $id -or $currentUser.app_metadata.doorgo_test -ne $true) { throw 'Authenticated user verification failed.' }
                $permissionRoot=Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base+'/rest/v1/dg_user_permissions?select=permission_key,access_level&permission_key=eq.jobs&user_id=eq.'+$id) -Headers $userHeaders -Method Get
                $permissions=@(foreach($permission in $permissionRoot){$permission})
                $expectedAccess=if($i -eq 3){'view'}else{'use'}
                if ($permissions.Count -ne 1 -or $permissions[0].access_level -cne $expectedAccess) { throw 'Authenticated permission mismatch.' }
                $job=Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base+'/rest/v1/rpc/dg_get_native_job') -Headers $userHeaders -Method Post -ContentType 'application/json' -Body '{"p_internal_job_id":"d0610000-0000-4000-8000-000000000001","p_include_archived":false}'
                if ($job.job.internal_job_id -cne 'd0610000-0000-4000-8000-000000000001' -or $job.job.customer -cne 'TEST Fictional Builder') { throw 'Authenticated fixture RPC read failed.' }
                $sessionsVerified++
            } finally {
                if ($session -and $session.access_token) {
                    $null=Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base+'/auth/v1/logout?scope=local') -Headers @{apikey=$publicKey;Authorization=('Bearer '+$session.access_token)} -Method Post
                }
                $password=$null;$loginBody=$null;$session=$null;$userHeaders=$null
            }
        }
    }
    $result = @{projectRef='pxklvpkngpyglrgiwmwy';readOnlyProviderCheck=$true;authenticatedSessionsVerified=$sessionsVerified;checkedUtc=[DateTime]::UtcNow.ToString('o')}
    $directory = Join-Path $Root '.vercel'
    if (!(Test-Path $directory)) { New-Item -ItemType Directory -Path $directory | Out-Null }
    [IO.File]::WriteAllText((Join-Path $directory 'doorgo-backend-provider-check.json'),($result | ConvertTo-Json),[Text.UTF8Encoding]::new($false))
    if ($VerifyLogin) {
        Write-Host 'PERSONAL TEST BACKEND VERIFIED: four synthetic JWT logins, own permissions and fixture RPC reads passed; created sessions signed out locally. No job, account configuration or Vercel settings changed.'
    } else {
        Write-Host 'PERSONAL TEST BACKEND VERIFIED READ-ONLY. No credentials saved; no records or Vercel settings changed.'
    }
} catch {
    # Do not echo the HTTP request or credential-bearing headers.
    throw ('Test backend verification failed at '+$Stage+'. Stop and report this summary only; do not share keys, passwords, tokens or raw request diagnostics.')
} finally {
    $publicKey=$null; $serverKey=$null; $headers=$null; $password=$null; $loginBody=$null; $session=$null; $userHeaders=$null
}
