#Requires -Version 5.1
# READ ONLY. Prompted credentials are used in memory only; no configuration or deployment.
[CmdletBinding()]
param()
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
$publicKey = $null; $serverKey = $null; $headers = $null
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
    $result = @{projectRef='pxklvpkngpyglrgiwmwy';readOnlyProviderCheck=$true;checkedUtc=[DateTime]::UtcNow.ToString('o')}
    $directory = Join-Path $Root '.vercel'
    if (!(Test-Path $directory)) { New-Item -ItemType Directory -Path $directory | Out-Null }
    [IO.File]::WriteAllText((Join-Path $directory 'doorgo-backend-provider-check.json'),($result | ConvertTo-Json),[Text.UTF8Encoding]::new($false))
    Write-Host 'PERSONAL TEST BACKEND VERIFIED READ-ONLY. No credentials saved; no records or Vercel settings changed.'
} catch {
    # Do not echo the HTTP request or credential-bearing headers.
    throw 'Test backend verification failed. Stop and report this summary only; do not share keys or raw request diagnostics.'
} finally {
    $publicKey=$null; $serverKey=$null; $headers=$null
}
