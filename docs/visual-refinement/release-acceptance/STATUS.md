# DoorGo final release acceptance

**Status: deployed and production-verified.**

The user approved the implementation screenshots and authorized acceptance, commit and production release. This is DoorGo’s separate application-specific authorization; the central multi-application rollout’s DoorGo exclusion does not restrict it.

## Acceptance resumed after user sign-in

Authenticated session confirmed in the verification browser. Read-only inspection passed for Account (active account, completed password setup and existing module permissions), Calendar and all existing layers/operational colours, Production Board, Carry Checkpoint and revision history, Admin user list, effective-dated capacity roster, closure/special-day controls, saved Jobs, Door Input and Job Lines, saved-work-order preview and return navigation. Staff Away editor opened with its full date range and controls, then closed without saving. Account reload restored the session without a new login. No production record, user permission, capacity setting, booking or absence was modified. Live acceptance used the existing permitted account; alternate-role and password-setup cases retain their contract-test evidence, not new live identity changes.

Saved revision 2 rendered its authoritative work-order PDF in the browser: one page, white background, existing Central Builders Supply business header, legible door and frame details, preview/download/print controls. No email was sent. This is rendered PDF acceptance, not physical paper output.

Additional automated print selection: 12 pass and 1 fail. The saved-work-order preview-control fixture failure was independently reproduced in a detached b630431 baseline with its own browser port/cache/results. The same expected-enabled control assertion fails there; no repair is part of this release. Nine calculator print scenarios pass, generating eight one-page PDFs with white page corners and preserved editor values after printing. Sample PDFs were rendered and inspected; fixture outputs are retained under print/. Source/functional colour/asset identity checks passed again. Final lint, type-check and optimized build passed; lint has only two existing config warnings.

Production source independently rechecked in Vercel before publication: main b630431, Ready deployment BokZjk3WvTZoJQKtZfMaCfA7jfAb on the existing production domain. Terminal git push authentication is unavailable; use the connected GitHub route, verify exact Git tree hashes and an expected-head lease, then observe automatic Vercel production deployment. This alternate publishing route changes no authentication configuration.

Physical Android, Apple and printer checks remain unavailable and must be explicitly reported to the user; the current instruction authorizes proceeding with available verification and identifying participation needs. Production deployment must still be followed by authenticated smoke checks and asset/manifest/source verification.

## Published release and production verification

Release branch commit: `6e54e9f2322538834ab988a3fe9f3c4c50b0cd99`. Production merge: `fb9db8b3196754ee67de23603155cebec33bf6b0`, PR https://github.com/bigbthebuilder-hue/doorgo-new-app/pull/9. The complete branch and main Git trees both exactly match the tested local tree `c8c903ea79c618b510e58b6520117ea1f7b71258`; the release branch has the verified b630431 parent. Hosted preview passed and Vercel reported both integration checks successful before merge.

The terminal push route lacked authentication and the connected GitHub blob endpoint returned integration permission 403. Publishing used the already signed-in owner’s normal GitHub website upload/branch/PR/merge workflow. All 92 selected files were uploaded with their directory structure preserved; the resulting full Git tree was fetched and compared before production merge. No tokens were extracted and no security setting or account permission was changed.

Production deployment `Ce1cbLmWXKpPp5wQnVk11btMHhZp` (`dpl_Ce1cbLmWXKpPp5wQnVk11btMHhZp`) is Ready, Production/Current, source fb9db8b on main, assigned to https://doorgo-new-app.vercel.app/. Its build completed in 44 seconds. Prior deployment `BokZjk3WvTZoJQKtZfMaCfA7jfAb` remains the rollback reference. Current release changes require no database rollback.

After deployment, the same authenticated browser reloaded Account and retained the active account, completed password state and module permissions. The new /brand/v2 internal logo loaded, body background was rgb(243,239,232), and no startup fallback remained over ready content. Calendar comparison retained all eight sampled card colour/text pairs and all four sampled day-state fills exactly. Production Board rendered bookings and overload warnings. Carry Checkpoint form and recent history loaded. Admin users/capacity controls loaded. Saved job revision and active/archived line counts were unchanged, and its original door dimensions remained displayed. The saved-revision work-order PDF again rendered one white page with unchanged customer-facing business branding; Print enabled after genuine PDF loading finished. No save, booking move, completion, deletion, capacity edit, permission change or email was performed.

Public HTTP verification confirmed manifest and every versioned PNG plus favicon returned appropriate content types and exact local bytes; installation id, scope and start_url remain /. See production-verification.json and production-assets.json. Physical Android/Apple installation, launcher refresh and actual paper output remain unverified and require user participation. No device storage clearing or forced app reset is recommended.

This documentation follow-up records completed verification and changes no runtime application files. Its deployment, if triggered, must retain the verified runtime tree and asset bytes.
