# DoorGo release register

This register links release-specific evidence; source and deployment records establish actual hosted state.

| Release | Application baseline / source | Status / evidence |
| --- | --- | --- |
| Approved visual refinement | fb9db8b; documentation fb9813a | [Production verification](../visual-refinement/release-acceptance/STATUS.md) |
| MC-01 dedicated phone Calendar | fb9813a → 4d67262 (PR #10) | Deployed; runtime Ready / Production / Current verified. Physical phone/live-edit acceptance pending. [Release record](mc01-mobile-calendar.md) |
| Mobile door entry and line consolidation | abd9ed1; development branch `feature/mobile-door-entry-consolidation` | Local implementation/testing; preview blocked on isolated backend; no production authorization. [Decisions](mobile-door-entry-consolidation.md), [atomic save proposal](atomic-native-job-save.md) |

Earlier release evidence remains in the existing release documents; this register does not retroactively certify unverified historical deployments.

- 2026-11-30 — Isolated DoorGo Test preparation reconstructed from 720423e; [recovery/setup](../development-environment-recovery.md). Development branch only, automatic deployment held; no Production release or hosted database change. Vercel access and authenticated/device acceptance remain pending.
- Isolated Test continuation — Windows Vercel handoff prepared; current workspace CLI authentication stopped. Initial commands are read-only; hosted setup/configuration/Preview remain gated. See [handoff](../DoorGo_Windows_Vercel_Handoff.md). Application baseline e0a250d preserved; no production release.

- 2026-12-01 — Personal-only DoorGo Test schema baseline applied and verified; 41 RLS tables/139 routines. Auth/fixtures/atomic extension and Preview remain pending. No Production or Vercel changes. [State](hosted-test-setup-state.json).

- 2026-12-01 — Personal Test fixtures and atomic extension installed; hosted SQL verification passed. Owner JWT login, Vercel branch configuration/Preview and simultaneous-browser/device acceptance remain pending. [Verification](hosted-test-backend-verification.json). No Production changes.

- 2026-12-01: [Automatic consolidation after edits](edit-consolidation.md): scoped app correction, targeted regression results and owner-local Preview deployment gate; Production unchanged.

- 2026-12-01: [Unsaved indicator and final Save consolidation](final-job-save.md): explicit Save/Save & Exit merge, atomic inline label batch, targeted test/deployment gate; Test only.
