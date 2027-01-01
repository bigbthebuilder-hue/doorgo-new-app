# DoorGo dedicated business installation v1

The deployment owner uses a fresh dedicated Supabase project, separate Auth, and a protected DoorGo deployment. For handoff, provide the app URL, the administrator's first sign-in instructions, and the [admin setup guide](ADMIN-SETUP.md).

1. Confirm the project reference in that project's dashboard. The [read-only preflight](check-dedicated-target.sql) should show an empty candidate. Keep the project unused during installation. Use a full Git checkout with the pinned objects in `scripts/pilot/prepare-blank-schema.mjs`, including the Stable Test schema-only source. The installer verifies its baseline hash and excludes fixture rows. A single-branch checkout also needs the remote history for `development/doorgo-test-environment`.
2. Install with Node and `psql`. Supply the target database password via `PGPASSWORD` and the trusted Supabase CA path via `PGSSLROOTCERT`. Run `node scripts/pilot/dedicated-v1.mjs install <project-ref>`. The installer constructs the direct project host, requires TLS hostname verification, refuses the two known shared projects, and checks Auth and application objects before creating anything. Direct connection requires a network with access to that endpoint. The SQL is transactional. Expose only the installed DoorGo schema `dg_blank_pilot` to the Data API as needed for the app.
3. Create the first Admin in the dedicated project's Supabase Auth dashboard. Complete the account's password and email confirmation through the normal Auth flow. With just that confirmed account in the project, set `DOORGO_FIRST_ADMIN_ID`, `DOORGO_FIRST_ADMIN_NAME`, and `DOORGO_FIRST_ADMIN_LOCATION`. Run `node scripts/pilot/dedicated-v1.mjs first-admin <project-ref>`. It binds the existing Auth UUID to the business-local profile and applies effective grants. It refuses an incorrect installation marker, additional or unconfirmed Auth identities, or an existing profile or Job.
4. Configure the protected deployment with `NEXT_PUBLIC_DOORGO_ENVIRONMENT=dedicated-business`, `NEXT_PUBLIC_DOORGO_DEDICATED_PROJECT_REF=<project-ref>`, `NEXT_PUBLIC_SUPABASE_URL=https://<project-ref>.supabase.co`, and the project's `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`. Use the dedicated app origin for Auth callbacks and email setup. The app checks the URL against the configured project reference and uses a project-specific cookie. Leave trusted service-role and outbound email credentials unset. Calendar, Production Planning, shared-account administration, and outbound email remain gated.
5. Rehearse with fictional data on an isolated installation. Confirm signed-in Admin access, unassigned-user denial, an empty Jobs list, first Job creation and reopen, and a Work Order with the configured business name. Check both order-number sources. Commission customer accounts and use a clean dataset for handoff.

## Rehearsal record

The v1 installation and first-admin scripts ran against disposable PostgreSQL with Supabase roles and Auth functions simulated. The real DoorGo RPCs verified settings, unassigned denial, numbering from 1, retry, a numeric overlap, an alphanumeric ERP value, and Job reopen. Hosted dedicated Auth, TLS connectivity, Data API configuration and the end-to-end dedicated browser flow still require a fresh dedicated project. The shared Blank Pilot uses its existing project pin and remains a separate rehearsal path.

## Calendar layers for future business rollout

When Calendar is enabled for a dedicated business, derive its salesperson layers from that business's configured sales roster. An active salesperson should have a layer before their first booking. Use stable staff IDs for new layer assignments and preserve access to historical bookings when salespeople are renamed or leave. Keep an Unassigned layer for bookings without a salesperson.

Keep the existing default colours and personal colour preferences. Deliveries, Customer Pickups, Notes, Staff Away, and Closures / Special Days remain built-in layers driven by their existing record types.

Verify with an empty Calendar and a configured sales roster, then add a production booking, delivery, pickup, and note. Confirm each lands on the expected layer and existing personal colour preferences continue to work. This is a future Calendar rollout requirement.

### Candidate implementation (not enabled)

The separate [003 Calendar candidate](003-calendar-salesperson-layers-candidate.sql) is guarded for disposable-local rehearsal and is **not** included in the v1 installation script. Calendar remains gated. Do not execute the candidate against the existing Blank Pilot or any shared project. See the [architecture reference](../../docs/architecture/05-calendar-and-production-workflows.md#blank-pilot-candidate-business-salesperson-layers) for identity matching, preference compatibility and local checks. A future release requires an explicitly reviewed migration, Calendar capability/grants and protected isolated deployment configuration.

## Archived Work Order export rehearsal

The developer-only **Export All Work Orders** action is covered by
`tests/pilot-archive-export/archived-work-order-export.spec.tsx`. Run
`playwright test -c playwright-pilot-archive-export.config.ts` with a
disposable PGlite entry point (`DOORGO_PGLITE_ENTRY`), Chromium (optionally
`DOORGO_CHROMIUM_PATH`), `unzip`, and `pdftotext` available. The test installs
the pinned schema in memory and grants the existing archive RPC only in that
disposable database. The simulated developer session exercises the real
repository, export action, route, PDF generation and browser downloads; it
does not use hosted authentication or a hosted database.

Verified locally: fictional DG-000001 was saved, edited to
`ARCHIVE FINAL NOTE ORANGE LANTERN 8421`, and archived at revision 3;
DG-000002 was a separate active control. The ordinary Jobs listing excluded
the archived Job; the export requested its PDF exactly once. The downloaded
ZIP contained exactly two distinct PDFs, the archived PDF opened and showed
the fictional business, Job reference, customer and final note rather than
the earlier draft, and the downloaded summary reported
`Exported 2 of 2 saved Jobs across 1 ZIP files.` Unauthenticated,
non-developer and Production export requests were rejected. The export and
compression/splitting code is unchanged from the passing 5965909 checkpoint.

Hosted verification remains deferred. The existing Blank Pilot deliberately
hides the Job archive control and its v1 installer does not grant the archive
RPC. Do not enable either on that pilot for this check and do not use
DG-000007 or other existing fixtures. In a separately approved, protected
isolated configuration with archive capability, sign in as the authorized
developer, create and save a fictional Job, final-save a distinctive note,
archive that Job, then open Admin (`/manager`) and use **Export All Work
Orders**. Download the ZIP and summary, open that Job's PDF, and confirm the
reference, final saved note, and exactly one occurrence. This is not a
release authorization.
