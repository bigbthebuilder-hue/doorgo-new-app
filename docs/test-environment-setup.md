# DoorGo isolated development environment

## Approved direction and checkpoint 1
Production remains on Commercial Apps. Only the development branch may use Personal app files. Main, existing deployments and shared Auth settings remain unchanged. The branch disables its own automatic Git deployment; the early Next configuration rejects inherited Production credentials before compilation. Vercel access remains a separate unresolved blocker. No hosted database or Auth changes have been made.

The complete application tree from preserved checkpoint `720423ea335c6ad04d09056b2230ba4aad47caf1` is retained, including mobile entry, MC-01 and transactional saves. Original unpublished history is preserved in `docs/checkpoints/preserved-720423e.bundle` (requires public main prerequisite `abd9ed1e0e1eb7695a91af53c676b01e89046719`). GitHub API transport creates new commit metadata; it does not claim to reproduce original commit hashes.

Further milestones: catalog-derived scoped baseline, synthetic fixtures, guarded clients, separate Test identity, offline verification, recovery ZIP. Deliver ZIP before hosted infrastructure work. No blanket migration replay, shared defaults changes, customer copying, main merge or production deployment.

## Reconstructed complete preparation

See [recovery and controlled setup](development-environment-recovery.md) for exact files, five environment scopes, manual findings already supplied, local commands, compatibility limits and rollback. Source metadata, generated SQL, synthetic fixtures and account definitions are tracked under `supabase/development/`. No hosted changes performed during reconstruction.
