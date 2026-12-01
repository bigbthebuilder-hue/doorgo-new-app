"""Create a secret-free tracked-source recovery archive; never include workspace/env files."""
import sys, subprocess, pathlib, json, hashlib, zipfile, re
root=pathlib.Path(__file__).resolve().parents[2]
remote=sys.argv[1]
assert re.fullmatch(r'[0-9a-f]{40}',remote), 'Expected verified remote checkpoint SHA'
out=pathlib.Path(sys.argv[2]).resolve()
files=subprocess.check_output(['git','ls-files','-z'],cwd=root).decode().split('\0')
payload={};excluded=[]
for name in filter(None,files):
    # Historical screenshots/PDF artifacts are unrelated to recovery and may contain private display data.
    if name.startswith('docs/') and pathlib.Path(name).suffix.lower() in {'.png','.jpg','.jpeg','.webp','.pdf'}:
        excluded.append(name);continue
    assert not (name.startswith('.env') and name!='.env.example'), name
    assert not any(p in name.split('/') for p in ['node_modules','.next','.git']),name
    b=(root/name).read_bytes()
    if pathlib.Path(name).suffix.lower() not in {'.png','.ico','.jpg','.jpeg','.webp','.woff','.woff2','.bundle'}:
        s=b.decode('utf-8')
        # Synthetic fixture keys are deliberately invalid, short markers. Actual secrets are never accepted.
        assert not re.search(r'\b(?:sb_secret_|sb_publishable_)[A-Za-z0-9_-]{30,}',s), 'Possible key in '+name
        assert not re.search(r'\beyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{40,}\.[A-Za-z0-9_-]{20,}',s), 'Possible JWT in '+name
        assert ('-----BEGIN '+'PRIVATE KEY-----') not in s, 'Private key in '+name
    payload[name]=b
local=subprocess.check_output(['git','rev-parse','HEAD'],cwd=root).decode().strip()
tree=subprocess.check_output(['git','rev-parse','HEAD^{tree}'],cwd=root).decode().strip()
readme=f'''# DoorGo Test Environment Recovery

Reconstructed from the preserved checkpoint. Personal-only schema, four synthetic Auth accounts, fixtures and atomic extension are installed. SQL-role/rollback checks passed; owner JWT login and Preview acceptance remain pending. No Production release.

## Durable checkpoints
- Application baseline: 720423ea335c6ad04d09056b2230ba4aad47caf1
- Original main prerequisite: abd9ed1e0e1eb7695a91af53c676b01e89046719
- First remote recovery checkpoint: 445ffc26b21513bb816c50dd3cb1c4da83abe1d3
- Second remote recovery checkpoint: f4e133c89567259d02adff6f05bcf58d69291065
- Final verified remote checkpoint: {remote}
- Local verification commit: {local}
- Exact source tree: {tree}
- Branch: development/doorgo-test-environment
- Repository: https://github.com/bigbthebuilder-hue/doorgo-new-app

API publication uses new commit metadata while preserving exact source trees. Original unpublished hashes and history are included in docs/checkpoints/preserved-720423e.bundle. The ZIP has all tracked source needed for recovery, except nonessential historical documentation images/PDFs listed in RECOVERY-CHECKSUMS.json. Public application branding assets remain included. No dependencies, build caches, credentials, local environments or customer database exports are packaged.

## Recovery
1. Prefer a fresh clone of the development branch, then verify HEAD is the final remote checkpoint above. Do not merge main or enable automatic deployments.
2. Alternatively extract this ZIP to a new directory. Check every file against RECOVERY-CHECKSUMS.json with SHA-256 before executing. It is a complete source snapshot and does not need the previous workspace.
3. Read docs/development-environment-recovery.md and docs/releases/test-environment-verification.json. Install npm ci, then npm ci --prefix tools/development-validation --ignore-scripts. Node 24 was used for local verification; Next requires >=20.9.
4. Run the documented offline tests. Use only synthetic local Test settings, never Production credentials. SQL files are not automatically executed by package installation or builds.
5. For original history inspection, fetch the prerequisite main history from GitHub, verify the bundle, then fetch its feature ref into a separate inspection branch. Normal application recovery does not require importing that history.

## Remaining steps and restrictions
Windows CLI access and the exact Vercel project, Production baseline, protection and branch scopes have been verified by the owner. The scoped Personal schema baseline, four synthetic Auth accounts, fixtures and atomic extension are installed. No Production data, Vercel environment variable or deployment has changed. Deliver this package before proceeding with any authorized infrastructure setup. Retain the development-branch deployment hold and existing Vercel protection. Do not reapply the schema baseline. Verify current hosted state from docs/releases/hosted-test-setup-state.json; do not recreate the four accounts or reapply fixtures/atomic migration. Run DoorGo_Verify_Test_Backend.ps1 -VerifyLogin with owner-local encrypted credentials before isolating Preview's five Supabase settings. Keep Commercial/Production values, main, shared Auth settings and other apps untouched. No Production migration or application deployment is authorized.

Hosted Auth, true two-session concurrency, protected Preview, practical phone/tablet acceptance and current browser screenshots are outstanding. Local PostgreSQL tests use one in-memory connection; browser test launch was blocked by missing Chromium. See the verification report for exact limitations and runbook for rollback. No passwords are included: the four generated passwords remain DPAPI-encrypted on the owner Windows computer, outside this archive.
'''
payload['README-RECOVERY.md']=readme.encode()
manifest={'remoteCommit':remote,'sourceTree':tree,'files':{n:hashlib.sha256(b).hexdigest() for n,b in sorted(payload.items())},'excludedNonessentialHistoricalVisuals':excluded}
payload['RECOVERY-CHECKSUMS.json']=(json.dumps(manifest,indent=2)+'\n').encode()
out.parent.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED) as z:
    for n,b in sorted(payload.items()):z.writestr(n,b)
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None
    check=json.loads(z.read('RECOVERY-CHECKSUMS.json'))
    for n,digest in check['files'].items():assert hashlib.sha256(z.read(n)).hexdigest()==digest,n
print(json.dumps({'file':str(out),'bytes':out.stat().st_size,'sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'files':len(payload),'remoteCommit':remote,'sourceTree':tree}))
