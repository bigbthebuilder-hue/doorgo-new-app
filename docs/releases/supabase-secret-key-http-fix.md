# Supabase secret-key HTTP compatibility correction

The owner reached the first pinned Personal profile GET and received HTTP 401. Provisioning had not reached any Auth POST. The existing local receipt must be kept; no account reset, deletion or key rotation is performed.

Two defects in the native helper can explain this response: opaque sb_secret_ keys were incorrectly sent as Authorization bearer values, and Windows PowerShell defaults to a browser-style Mozilla user agent. Supabase documents API-key-only use for opaque keys and a secret-key browser block. This explains a compatibility path, not proof that the supplied key is valid.

Corrections: send modern secrets as apikey only; retain bearer only for legacy JWT keys; identify this actual native administrative tool as DoorGo-Test-Setup/1.0 on all HTTP requests; trim accidental surrounding key whitespace; add -CheckConnection mode that performs the fixed Personal GET and returns before Auth creation. Personal URL, exact-ID allowlist, nonce ownership checks, DPAPI credential handling, RLS and hosted security settings are unchanged. No live or unrelated application code changes.

Scoped mocked tests passed under PowerShell 7.5.4 for modern/legacy headers, native client identity, connection-only zero POST, legacy JSON-array emission, wrong-key denial, account collision, interrupted-create recovery and safe repeat-run behavior. These tests do not prove acceptance of the owner's actual key. The next step is a Windows -CheckConnection run; share only the safe short result. No secrets are written to Git, chat or recovery packages.

References:
- https://supabase.com/docs/guides/getting-started/api-keys (Known limitations; secret keys and elevated access)
- https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/invoke-restmethod?view=powershell-5.1 (UserAgent parameter)
