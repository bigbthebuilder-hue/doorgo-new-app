#Requires -Version 5.1
# Creates only the four approved synthetic accounts in Personal. No SQL or Vercel writes.
[CmdletBinding()]
param([switch]$ValidateOnly,[switch]$CheckConnection)
$ErrorActionPreference='Stop'
if ($env:OS -cne 'Windows_NT') { throw 'Run on your Windows computer: credential protection requires Windows DPAPI.' }
$Root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$State=Get-Content -Raw (Join-Path $Root 'docs/releases/hosted-test-setup-state.json') | ConvertFrom-Json
if ($State.projectRef -cne 'pxklvpkngpyglrgiwmwy' -or $State.hostedSchemaApplied -ne $true) { throw 'Personal-only schema receipt is missing. Stop.' }
$Base='https://pxklvpkngpyglrgiwmwy.supabase.co'
$UserAgent='DoorGo-Test-Setup/1.0'
# Explicit foreach handles Windows PowerShell 5.1's non-enumerated JSON array output.
$DefinitionsRoot=Get-Content -Raw (Join-Path $Root 'supabase/development/test-accounts.json') | ConvertFrom-Json
$Definitions=@(foreach($entry in $DefinitionsRoot) { $entry })
$Aliases=@('admin','editor-a','editor-b','viewer')
if ($Definitions.Count -ne 4) { throw 'Unexpected account definitions.' }
for($i=0;$i -lt 4;$i++) {
    $expectedId='d0600000-0000-4000-8000-00000000000'+($i+1)
    if ($Definitions[$i].id -cne $expectedId -or $Definitions[$i].email -cne ('doorgo-test-'+$Aliases[$i]+'@example.invalid')) { throw 'Account allowlist mismatch.' }
}
if ($ValidateOnly) {
    Write-Host 'ALLOWLIST CHECK PASSED: exactly four approved synthetic accounts. No key prompt, files, network calls or account changes.'
    return
}
$Vault=Join-Path $env:LOCALAPPDATA 'DoorGo-Test-Accounts'
$ReceiptPath=Join-Path $Vault 'creation-receipt.json'
if (!(Test-Path $Vault)) { New-Item -ItemType Directory -Path $Vault | Out-Null }
if (Test-Path $ReceiptPath) {
    $Journal=Get-Content -Raw $ReceiptPath | ConvertFrom-Json
    if ($Journal.projectRef -cne 'pxklvpkngpyglrgiwmwy' -or !$Journal.setupNonce) { throw 'Unexpected local receipt. Stop; do not delete it.' }
} else {
    $Journal=[pscustomobject]@{projectRef='pxklvpkngpyglrgiwmwy';setupNonce=[guid]::NewGuid().ToString();createdIds=@()}
    [IO.File]::WriteAllText($ReceiptPath,($Journal | ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
}
function Read-ServerKey {
    $secure=Read-Host 'Personal app files server-only secret/service-role key (hidden; never send in chat)' -AsSecureString
    $ptr=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr);$secure.Dispose() }
}
function Assert-ServerKey([string]$Value) {
    if ($Value.StartsWith('sb_secret_')) { return }
    if (!$Value.StartsWith('eyJ')) { throw 'A server secret/service-role key is required, not a publishable key.' }
    $part=$Value.Split('.')[1].Replace('-','+').Replace('_','/')
    while ($part.Length % 4) { $part+='=' }
    $payload=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($part)) | ConvertFrom-Json
    if ($payload.ref -cne 'pxklvpkngpyglrgiwmwy' -or $payload.role -cne 'service_role') { throw 'Wrong project or key role. Stop.' }
}
function Get-TestUser([string]$Id) {
    if (@($Definitions.id) -cnotcontains $Id) { throw 'Unapproved Auth ID.' }
    try { return (Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base+'/auth/v1/admin/users/'+$Id) -Headers $Headers -Method Get) }
    catch {
        $response=$_.Exception.Response
        if ($response -and [int]$response.StatusCode -eq 404) { return $null }
        throw 'Cannot verify the approved Auth account. No automatic reset/delete is permitted.'
    }
}
function Assert-OwnedAccount($User,$Definition) {
    if ($User.id -cne $Definition.id -or $User.email -cne $Definition.email -or $User.app_metadata.doorgo_test -ne $true -or $User.app_metadata.doorgo_setup_receipt -cne $Journal.setupNonce) { throw 'Existing account is not proven owned by this setup. Stop; no changes made to it.' }
    $credentialFile=Join-Path $Vault ($Definition.id+'.credential.xml')
    if (!(Test-Path $credentialFile)) { throw 'Encrypted credentials are missing. Stop; do not reset the account.' }
    $saved=Import-Clixml -LiteralPath $credentialFile
    if ($saved -isnot [Management.Automation.PSCredential] -or $saved.UserName -cne $Definition.email) { throw 'Local credential identity mismatch.' }
}
$Stage='validating the Personal server key'
$ServerKey=$null;$Headers=$null;$Password=$null;$Body=$null
try {
    $ServerKey=(Read-ServerKey).Trim()
    if (!$ServerKey) { throw 'Server key missing.' }
    Assert-ServerKey $ServerKey
    # Opaque secret keys authenticate through apikey, not a JWT bearer header.
    $Headers=@{apikey=$ServerKey}
    if ($ServerKey.StartsWith('eyJ')) { $Headers.Authorization='Bearer '+$ServerKey }
    # Confirm key ownership against the pinned Test backend before any account creation.
    $Stage='checking the pinned Personal backend'
    $profileRoot=Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base+'/rest/v1/dg_user_profiles?select=user_id') -Headers $Headers -Method Get
    $profiles=@(foreach($profile in $profileRoot) { $profile })
    if (@($profiles | Where-Object { @($Definitions.id) -cnotcontains $_.user_id }).Count) { throw 'Unexpected DoorGo profiles. Stop.' }
    if ($CheckConnection) {
        Write-Host 'PERSONAL BACKEND CONNECTION PASSED. Read-only check only; no accounts created or changed.'
        return
    }
    # Preflight every exact ID first. Never list, modify, delete or adopt unrelated users.
    $Existing=@{}
    foreach($definition in $Definitions) {
        $Stage='checking approved Auth ID '+$definition.id
        $user=Get-TestUser $definition.id
        if ($user) { Assert-OwnedAccount $user $definition;$Existing[$definition.id]=$true }
        elseif (@($Journal.createdIds) -contains $definition.id) { throw 'A previously verified account is missing. Stop; do not recreate it automatically.' }
    }
    foreach($definition in $Definitions) {
        if ($Existing.ContainsKey($definition.id)) { continue }
        $credentialFile=Join-Path $Vault ($definition.id+'.credential.xml')
        if (Test-Path $credentialFile) {
            $credential=Import-Clixml -LiteralPath $credentialFile
            if ($credential.UserName -cne $definition.email) { throw 'Pending credential identity mismatch.' }
        } else {
            $bytes=New-Object byte[] 24
            $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
            try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
            $Password=[Convert]::ToBase64String($bytes)+'aA1!'
            $securePassword=ConvertTo-SecureString $Password -AsPlainText -Force
            $credential=[Management.Automation.PSCredential]::new($definition.email,$securePassword)
            # Persist DPAPI-protected recovery before POST, so a lost response cannot lose the password.
            $credential | Export-Clixml -LiteralPath $credentialFile
            $Password=$null
        }
        $Password=$credential.GetNetworkCredential().Password
        $Body=@{id=$definition.id;email=$definition.email;password=$Password;email_confirm=$true;app_metadata=@{doorgo_test=$true;doorgo_setup_receipt=$Journal.setupNonce}} | ConvertTo-Json -Depth 8 -Compress
        $Stage='creating approved Auth ID '+$definition.id
        $created=Invoke-RestMethod -UserAgent $UserAgent -Uri ($Base+'/auth/v1/admin/users') -Headers $Headers -Method Post -ContentType 'application/json' -Body $Body
        Assert-OwnedAccount $created $definition
        $Journal.createdIds=@($Journal.createdIds)+@($definition.id)
        [IO.File]::WriteAllText($ReceiptPath,($Journal | ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
        $Password=$null;$Body=$null
    }
    $Stage='verifying the four final account identities'
    foreach($definition in $Definitions) { Assert-OwnedAccount (Get-TestUser $definition.id) $definition }
    Write-Host 'FOUR SYNTHETIC TEST AUTH ACCOUNTS VERIFIED.'
    Write-Host 'Target: Personal app files (pxklvpkngpyglrgiwmwy). No invitations, email sends, existing-user updates or deletions.'
    Write-Host 'Passwords are encrypted for your Windows user under LOCALAPPDATA\DoorGo-Test-Accounts, outside this repository.'
    Write-Host 'Send only this success summary. Do not share the key, credential files or local creation receipt.'
} catch {
    $status=''
    if ($_.Exception.Response) { $status=' (HTTP '+[int]$_.Exception.Response.StatusCode+')' }
    throw ('Test account provisioning stopped at '+$Stage+$status+'. Keep the local encrypted credentials/receipt. Do not reset/delete accounts or share keys/raw diagnostics. Report this short error; retry is limited to accounts proven owned by the receipt.')
} finally { $ServerKey=$null;$Headers=$null;$Password=$null;$Body=$null }
