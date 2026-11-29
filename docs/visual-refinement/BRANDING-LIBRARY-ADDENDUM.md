# DoorGo artwork-16 supplement

Revision: `doorgo-v2-offwhite-2026-11-28`. Status: implementation reviewed and approved; deployed to DoorGo through PR #9 at production merge fb9db8b.

This DoorGo-specific supplement accompanies Application-Branding-Phase1-Master.zip. The user explicitly authorized removing DoorGo's dark outer surround and preparing transparent internal artwork. That exception does not alter other applications' artwork/background rules or the unchanged DoorGo master.

The source in this supplement is byte-identical to `Application-Branding-Phase1/apps/doorgo/original/DoorGo Embossed App Icon.png` in the existing master archive. SHA-256: `625ea56adeb3e674fcbd26e3697a84263699dec9ae651951e56cba441f24c122`. The archive and standalone original were compared directly. Preserve the existing master archive and other app assets.

Use pinned repository copies under public/brand/v2; no runtime dependency on the central archive. The preparation script records exact masks and resampling; no redraw, recolouring or generated replacement was used. Transparent internal mark preserves the three geometric raised blocks; opaque installation files retain the original pale tile on an off-white surrounding field. All maskable art is inside the central 40%-radius safe circle; measured maximum non-background radius is about 184px on the 512px canvas (limit 204.8px).

The prepared supplement contains original/, png/, pwa/, apple/, favicon/, internal/, provenance and the reproduction script. General outputs include 16/32/48/64/128/256/1024; Apple 152/167/180; ordinary PWA 192/512; separate maskable 192/512; ICO 16/32/48 and transparent internal 256. The ICO is for browser use; no DoorGo native Windows executable or notification badge is introduced.

Implementation screenshots and acceptance results live in DoorGo's visual refinement review package. Finalized-asset acceptance and production deployment were separately authorized by the user. Production verification and remaining physical-device limits are recorded in the accompanying release evidence. Once reviewed, record this revision alongside the central master without replacing its untouched original. No canonical Phase1 asset or other app was modified in this task.
