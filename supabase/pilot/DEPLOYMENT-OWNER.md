# DoorGo setup for a separate business

The deployment owner prepares a dedicated Supabase project and a protected deployment from the shared DoorGo codebase. Each business uses its own database and Auth. The business administrator receives an app URL and a commissioned admin account, then follows the [admin setup guide](ADMIN-SETUP.md).

## Rehearsal status

On December 23, 2026 the read-only [dedicated target preflight](check-dedicated-target.sql) returned `STOP_OCCUPIED` for both existing Supabase projects. Both have public application tables and Auth users. No project was created and neither database was modified. The existing shared Test Blank Pilot has already passed admin setup, Job save and reopen, saved Job editing and branded Work Order generation. A clean install into a separate project remains to be rehearsed.

## Deployment owner sequence

1. **Identify the dedicated project.** Use a fresh project designated for this business. Verify its project reference using the dashboard, then run the preflight on that project. Continue only with `EMPTY_CANDIDATE`. The check counts data and schema objects. The dashboard reference identifies the actual target.
2. **Prepare the installation package.** Include only reusable DoorGo schema, generic configuration and the restricted Job, Admin and Business Details capabilities verified in the pilot. The existing `scripts/pilot/prepare-blank-schema.mjs` checks for the current shared Test project and its fixture constraint. A dedicated-project installer must replace that target guard with a check for the explicitly selected empty project and incorporate the pilot grants and later changes in the [checkpoint record](README.md). Keep this package versioned and prove it on an empty database before any business handoff.
3. **Verify the empty installation.** Check RLS and the required routines in the installed schema, confirm no operational data or Auth accounts, and review effective table and function permissions before registering API access. The existing `verify-empty-before-admin.sql` expects `public`. Match the verifier to the schema selected for the dedicated installation.
4. **Provision the first administrator.** Create the account through the dedicated project’s Auth administration flow. Link that Auth identity to a business-local DoorGo profile and permission assignment. Verify the administrator can use settings and Jobs, and that an unassigned account is refused. Account provisioning remains a deployment-owner task.
5. **Configure a protected deployment.** Point browser and server clients to the dedicated project. The current Blank Pilot routing pins the shared Test URL and uses a pilot cookie. Replace the pin with validated deployment-specific routing and use an isolated auth session. Keep privileged credentials out of the browser. Verify that the deployment is not using either existing project’s database.
6. **Test before handing over.** Verify the first admin signs in to an empty Jobs list, enters fictional setup details, saves and reopens a fictional Job, and generates the expected PDF. Verify an unassigned identity cannot read or write business Jobs and that Calendar, Production Planning and outbound email are gated. Use a rehearsal deployment for fictional records so the business starts with a clean dataset.
7. **Hand over the business workspace.** Share the business URL, first sign-in instructions and the [admin setup guide](ADMIN-SETUP.md). Record the deployment, app version, dedicated project reference and verification results alongside the private provisioning record.

Keep the database package and deployment settings per business. Use common app releases so future fixes can be deployed across businesses without maintaining a separate code fork for each one.
