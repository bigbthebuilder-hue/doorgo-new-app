# DoorGo visual audit — 28 November 2026

Production source verified in the signed-in Vercel overview: `b630431e9f2e8dcde83e7ed910216bcb87254ff4`, project `doorgo-new-app`, production branch `main`, deployment `BokZjk3WvTZoJQKtZfMaCfA7jfAb`, domain `https://doorgo-new-app.vercel.app/`. Local isolated branch: `feature/visual-refinement-branding`. The old checkpoint document is historical, not the production baseline.

`colour-inventory.json` records colour literals and utilities throughout app/, components/ and lib/, including functional and output colours. It is an inventory, not a list to replace blindly. `scripts/audit-visual-colors.mjs` regenerates it. Dynamic colour selectors were traced to their source and retained.

| Area | Findings and treatment |
| --- | --- |
| Shared navigation and headers | Keep dimensions, rail/mobile behaviour and navy identity. Central root tokens now own neutral surfaces. Replace the existing product image in place; no extra navigation controls. |
| Jobs, details, Door Input, Job Lines | Keep editable controls white, working surfaces soft white, context/read-only fields blue-grey and selected tab muted blue. Purple comparison fields, blue last-edit/focus fields, green saved-line states and all status controls remain literal functional rules. |
| Calendar | Keep per-salesperson/booking colours in lib/calendar/presentation.ts, delivery/pickup, notes, absence, closures, capacity and drag feedback. Tokenize only ordinary day surface, toolbar, details, menus and overlays. Past/unknown/closed fills are functional and remain unchanged. |
| Production Board, schedule, recovery | Directly inspected ProductionBoardView, WeekSection, Day, BookingCard and route composition. Ordinary white surfaces follow the shared semantic layer. Past/completed grey, today blue, unresolved amber, overload rose and capacity badges remain unchanged. Existing entire-day/move/expansion behaviour is unchanged. |
| Carry Checkpoint | Directly inspected app/production-checkpoints/page.tsx and checkpoint-operation-forms.tsx. Existing panels inherit tokens; ordinary summary panels use the shared stone background. Confirm/remove/revision/history colours, form placement, validation and writes are unchanged. The actual form is exercised in the isolated component harness. |
| Staff Away and capacity | Directly inspected editor, exception and manager components. Mustard/absence and special-day colours stay functional. Manager sections, editor panels and tabs follow root tokens; no permission or capacity changes. |
| Settings/users/account | Shared shell, admin sections and neutral utility surfaces inherit tokens. Access-level states, activation and password controls retain operational meaning. No new auth-provider branding. |
| Login/authentication | Actual production-build login captured at three widths with isolated local configuration. Existing layout and login action retained; product image and neutral background refined. Current live protected routes redirect this browser to login, so authenticated production visuals are unverified. |
| Dialogs/menus/empty/loading/errors | Ordinary surfaces tokenized. Backdrop strengths and warning/error content preserved. Root loading and recoverable route-error UI added; loading bands occur only in that shared startup component. |
| Print/PDF | Existing print rules, work-order PDF generator, customer branding and flat glass-calculator print mark retained. New screen utility mappings are screen-only; print semantic backgrounds reset to white. |
| Theme support | Current production explicitly sets `color-scheme: only light` and disables Tailwind dark utilities. Preserve that policy and existing dormant .dark rules; no new dark theme or preference migration. |

## Palette and contrast

Warm background #F3EFE8; soft surface #FAF9F7; stone panel/toolbar #E8E1D7; secondary #DCE4EA; read-only #E6EBED; selection #B9D4E6; navy/text #142D49; muted text #526174. Exact DoorGo brand blue remains #0878DF. Primary text/selection action blue is deepened to #0560B8 for contrast on stone; existing filled action blue #0369A1 remains. Checked text pairs meet 4.5:1. Functional warning colours were not reinterpreted as decoration.

## Startup investigation

| Stage | Observed source behaviour and limit |
| --- | --- |
| Operating-system PWA splash | OS/browser owns this. Manifest opaque icons and off-white launch colour replace the prior white launch background. Application HTML cannot draw over the OS splash. Physical-device launch/update timing is unverified. |
| Request/proxy/session refresh | proxy.ts awaits Supabase claims before Next renders. The app cannot show its loading HTML before that response phase. This task deliberately does not change auth, cookie or permission behaviour. |
| Initial HTML/rendering | Previously no loading.tsx or error.tsx existed. Root server-renderable loading boundary now delivers product-only fallback while the route suspends. A local optimized-build HTTP/browser check confirms fallback in initial HTML and its removal when login resolves. |
| Authentication/profile/permissions | Page-level current-access calls await user, profile and permissions. Loading boundary covers pending route work after proxy; access checks still gate every protected route. No protected data is included in fallback. |
| Workspace/network loading | Existing local loading states and refresh indicators remain. There is no new timer, fake percentage, minimum splash duration, service worker or storage clearing. |
| Failure | Route errors replace loading with a plain retry/sign-in choice and omit diagnostic detail. Proxy failures precede the React boundary and remain a separate host/auth failure limitation. Root-layout/global and physical offline failures are not certified here. |

Safe performance improvement: small, directly served local branding images avoid an image-optimization request for shell/login/startup; static fallback requires no client initialization, optional font request or protected-data fetch. No unsupported claim is made that hosted auth/network latency was reduced. No authenticated timing measurement was possible.

## Evidence boundaries

Screenshots use actual production components with fictional fixture records, except login which uses the real optimized application route against isolated localhost configuration. Carry Checkpoint screenshot shows its actual entry form, not a recreated design or complete authenticated server page. No production data writes, schema changes, email or credential changes occurred. Android/Apple installation and authenticated session restoration remain release acceptance gates.
