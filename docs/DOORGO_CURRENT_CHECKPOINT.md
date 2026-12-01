# DoorGo Current Checkpoint

## Current approved development — 2026-11-30

`development/doorgo-test-environment` preserves 720423e mobile/consolidation/atomic work and reconstructs isolated Test preparation. See [recovery runbook](development-environment-recovery.md) and [verification results](releases/test-environment-verification.json). GitHub checkpoints are published incrementally with branch auto-deployment disabled. Production/main and hosted data remain unchanged. The historical checkpoint below is retained for context, not current deployment authority.


## Windows hosted-Test continuation

Use [Windows PowerShell handoff](DoorGo_Windows_Vercel_Handoff.md), Groups 1-3 only initially. Current workspace Vercel authentication is stopped. The e0a250d application checkpoint is preserved; only handoff scripts/documentation and new offline handoff checks are added. Hosted writes/configuration/deployment stay gated on read-only project/isolation review. See [new helper verification](releases/windows-vercel-handoff-verification.json).

## Development state
- Branch: `feature/native-job-intake-glass-unit-builder`
- Previous governance checkpoint: `e06f2fcc6658a8d643ae4c73bda3a43574079d5f`
- This document records the documentation checkpoint with commit subject `Record J3C controlled email acceptance`.
- Nothing has been pushed, merged, deployed or migrated, and no hosted operational data was written.
- J3C Send is implemented locally with mocked runtime coverage and a production-isolated Playwright React component harness. Headless and headed Chromium scenarios passed, and human visual acceptance passed for desktop/narrow layout, Preview/Download/Print/Send controls, the compact Send panel, recipient selection and confirmation, dirty-state blocking, warning/blocker handling, loading, success/failure/partial/retry feedback, toast clarity, remaining on the current work order, and overflow safety. Hosted recipient-directory acceptance passed through the local application using read-only access to Supabase project `lwhrhnfnuutpisfpkadb` for the single existing active `jobs=use` manager account. J3C controlled local real-email acceptance is complete after the deterministic-PDF and punctuation repair in `e06f2fcc6658a8d643ae4c73bda3a43574079d5f` and one successful controlled reacceptance. Preview/Production configuration and all production enablement remain pending; no production send workflow is active.

Codex must verify all of the above against the repository before relying on it.

## Completed and manually accepted in this checkpoint
- Exterior Glass Unit Builder
- Canonical configuration parser/resolver
- Repeated left/right sidelights
- Transoms
- Single-sidelight latch-side swing behavior
- SD/DS/SDS/SDDS legacy compatibility
- DSS, DSSS, SSD, SSSD and transom variants
- Repeated glass and panel calculations
- Ordered live diagrams
- Slab width and height editing
- 7'0" and 8'0" exterior doors default Prep to Multipoint/MULTI
- Progressive Leave Glass Detail Needed workflow
- Canonical configuration display in compact intake
- Grouped repeated sidelights on work orders
- Reserved right-side work-order diagram space
- Corrected jamb-leg rule:
  - inswing = final slab height + 2 1/4"
  - outswing = final slab height + 2"
  - taller RO does not lengthen jamb legs
  - extra transom RO affects transom height only
- J3C human visual acceptance through the headed Playwright component harness
  - minor non-blocking polish deferred: simplify user-facing saved-revision wording
  - minor non-blocking polish deferred: consider adjusting the mobile toast position to reduce overlap
- J3C hosted recipient-directory acceptance through the local DoorGo application
  - normal authentication, active profile and explicit `jobs=use` access passed
  - manager status was present but did not provide permission authority
  - Preview, Download, Print and Send controls were available
  - exactly one expected active login recipient appeared with the correct display name and authoritative login email
  - no unexpected recipient, manual email entry, browser-visible service-role value, unrestricted Auth Admin data or environment secret appeared
  - no hosted application-data write, provider request or email occurred
  - the ignored synthetic local fixture includes `NON-PRODUCTION TEST – DO NOT BUILD OR SCHEDULE` and is not part of this checkpoint
  - `jobs=view`, `jobs=none`, manager-only, inactive requester/recipient, email-less recipient, multiple-recipient and hosted multi-page cases were not reproducible with the single-account directory; existing runtime and Playwright coverage remains their evidence
- J3C controlled local real-email acceptance
  - the first controlled delivery succeeded but exposed differing PDF metadata timestamps and destructive U+2013 sanitization
  - commit `e06f2fcc6658a8d643ae4c73bda3a43574079d5f` made saved-revision PDF generation deterministic and punctuation-safe
  - exactly one repaired reacceptance email was sent to the sole controlled DoorGo account through Resend's provider-controlled test sender
  - DoorGo displayed `Sent to 1 recipient.` and remained on DG-000006's work-order screen
  - sender, subject, fixed body and attachment filename matched the J3C contract; no warnings or blockers were present
  - the fresh J3B Download, local revision-pinned J3C attachment and received attachment were each 4,413 bytes with SHA-256 `EEE945F6FFE482023003441E249B32CBB549FDBAE6A6E24A11721FBB47777520`
  - `NON-PRODUCTION TEST – DO NOT BUILD OR SCHEDULE` rendered visibly with the correct U+2013 en dash
  - DG-000006 remained revision 5 and no job, line, production, fulfillment, scheduling, Calendar, document, paperwork or hosted operational data changed

Manual acceptance passed. Minor visual polish is deferred.

## Immediate product direction
- Close complete native workflows before opening broad new feature areas.
- J3C local human visual acceptance, single-account hosted recipient-directory acceptance and controlled local real-email acceptance are complete. A permanent DoorGo-owned sender-domain decision and all push/Preview/merge/hosted-configuration/Production boundaries remain unfinished.
- DoorGo email identity must remain independent from Central Builders. The controlled acceptance used Resend's provider-controlled test sender and did not use an `@centralbuilders.ca` sender, Central Builders DNS changes or an Outlook mailbox connection. A permanent DoorGo-owned domain or subdomain and optional customer-branded sender domains are future work.
- Keep hosted writes disabled until the relevant end-to-end replacement workflow is approved and verified.
- Add durable repository guidance and automated regression coverage before substantial new domain work.

## Branding checkpoint
- Product name: `DoorGo`
- Descriptor: `Door Shop Operations`
- Tagline: `Measure. Build. Schedule.`
- Approved logo direction: simplified T/SD mark with navy transom, narrow navy sidelight, larger blue door, crisp geometry, and only a very slight corner radius.
- No handle hole.

## Final job-save refinement — 2026-12-01

Continue from accepted 653da5c: [final-save refinement](releases/final-job-save.md) implements the approved amber dirty indicator and final consolidation on Save/Save & Exit with atomic multi-line metadata. Local regression/build results are separate from owner-local browser and Preview acceptance. Use the committed Final Job Save Windows helper; do not change Production or database structure. The branch automatic-deployment hold remains disabled.
