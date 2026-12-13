# Overnight interface standardization — development register

Baseline9188574/v1.1.2. Branch feature/interface-standardization. Owner unavailable: no questions, sign-in requests or waits for interaction. All work is a held interface candidate.

## Package1 — shared standard, Calendar/navigation foundation

Added shared semantic SVG registry and Button/ActionGroup/Field primitives. Calendar creation choices are stacked/icon-labelled; retained search appears before booking details and receives focus. Allocation controls are grouped under Schedule (including hours/calculation information) and Production Progress; linked Job/Documents remain separate groups. Sidebar/mobile use central icons, desktop label rail, consistent close/menu controls. No server action/RPC or domain-rule changes.

PASS TypeScript, scoped lint, shared-control SSR/semantic checks, whitespace. Existing mutation/retry/capacity evidence reused because the command construction and rules are unchanged. Component browser execution blocked: missing executable; official Playwright browser download returned403. Do not call that a test pass. Screenshots and live responsive checks remain pending a usable protected review surface.

Outstanding in order: finish Calendar sibling forms/toolbar details; Jobs header/footer/line controls; remaining operational/Admin presentation; synthetic review/screen captures; final build and isolated Preview. No Production/Test/actual record change. Usage counters unavailable; no estimates or purchases.

## Package2 — existing Jobs and operational/Admin presentation

Centralized Calendar item glyphs and date-toolbar icons. Staff Away and operational editor close controls use the shared vocabulary. Jobs list New/Open/menu actions, Job footer/Documents/Job Actions, line Edit/Duplicate/Merge controls use shared icons. Job header grey nesting is flattened with consistent editable/readonly fields; line cards and preview screen controls are compact. Admin tabs gain functional icons and inputs/tab spacing follow the standard. Geometry, field highlighting, status colours, print content, command/validation/permission paths unchanged.

PASS TypeScript, scoped lint(no errors; existing JobHeaderForm useMemo dependency warning), shared-control semantic verifier and whitespace. Browser/screenshots remain pending the isolated synthetic review. No claim of live responsive/physical verification yet. Remaining: build and inspect review fixtures; refine observed overflow; verify hosted acceptance if session/access permits; final build/checkpoints/handoff.
