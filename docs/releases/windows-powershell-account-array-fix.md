# Windows PowerShell 5.1 account-array correction

The owner reported `Unexpected account definitions.` before the helper prompted for a key. No Auth, local vault, Vercel or database writes occur before that check.

The helper previously captured `ConvertFrom-Json` directly inside an array subexpression. Windows PowerShell 5.1 emits the JSON root array as one pipeline object; PowerShell 7 normally enumerates it. The fix assigns the parsed result first and explicitly iterates its entries. The existing exact four-ID/email allowlist remains mandatory. REST profile arrays are normalized the same way in both account provisioning and backend verification.

A new `-ValidateOnly` mode returns after the local schema receipt and exact four-account allowlist checks, before any key prompt, local vault creation or HTTP request. Existing mock tests now reproduce non-enumerated legacy JSON arrays and empty REST arrays; they also assert zero side effects for validation-only execution.

The current executor is unavailable, so these new regression cases have not been executed here. Do not treat source review as a passing Windows runtime test. The next owner command is:

```powershell
git pull --ff-only origin development/doorgo-test-environment
if ($LASTEXITCODE -ne 0) { throw 'Pull failed. Stop.' }
```

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\scripts\development\DoorGo_Create_Test_Accounts.ps1' -ValidateOnly
```

Expected: `ALLOWLIST CHECK PASSED: exactly four approved synthetic accounts.` No key is needed. Send that short result before normal provisioning. No production changes, schema replay, Vercel variable additions or deployment are part of this correction.

GitHub is the authoritative durable recovery source for this fix. The downloadable recovery ZIP at checkpoint 82b7431 predates this correction and must be refreshed when file execution is restored; a fresh clone/pull of this development branch recovers the corrected files without that ZIP.

Primary reference: https://github.com/PowerShell/PowerShell/issues/3424
