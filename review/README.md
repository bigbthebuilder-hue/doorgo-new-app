# Isolated interface review fixtures

Rebuild from repository root with `node node_modules/vite/bin/vite.js build --config review/vite.config.ts`. Generated files live in public/interface-review; open /interface-review/index.html on the protected isolated Preview.

Actual Calendar, Job editor, Jobs list, allocation controls, Glass Measure and Shop Time components run against the existing component-test adapters. Fixtures contain fictional records only. All transports are local shims; no Supabase/database/auth or outbound message client is bundled. This is presentation/interaction evidence, not evidence of real saves or real-device usability. The landing page renders each screen in a real320/390/768/1365px iframe, so media queries run at that width; desktop frames are scaled for review only. Review links are not added to operational navigation.

The generated fixture bundle is checkpointed for reproducible protected visual review. Do not mistake fixture responses for hosted production functionality or publish this development-only review as an approved Production release.
