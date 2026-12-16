# v1.1.4 remaining manufacturing decisions

Owner-approved general hierarchy is implemented for new committed edits: preserve specified slabs, adjust genuinely adjustable glass first, and derive RO from direct glass edits. Existing manufacturing allowances and saved historical geometry are unchanged. No tolerance or unequal-glass rule has been introduced.

| Case | Concrete result and current candidate behavior | Owner decision remaining |
| --- | --- | --- |
| Standard fiberglass SDDS, DS347 3/4, 2-1/4 T-bar, 14-1/2 glass each | Derived RO108-5/16. RO107-13/16 produces equal14-1/4 glass, both35-3/4 actual slabs retained, no width cut | No remaining decision for exact representable dimensions |
| Same unit, RO107 with Fit to RO | Equal inverse widths fall halfway between allowed sixteenths. Candidate blocks new committed output/save/print with a review message; retains the entered RO and equal-width draft, no fabricated tolerance or unequal widths. RO107-1/16 yields13-7/8 glass; RO106-15/16 yields13-13/16 glass with unchanged slabs | Decide whether to choose a representable RO, explicitly authorize the existing permitted slab adjustment, or adopt a future different equal-width rule. None is automatic |
| Fixed stock sidelight panels11-3/4 or13-3/4 | RO edits retain product widths. Incompatible fixed dimensions show required RO/review; existing eligible standard-DD inactive/astragal-edge cutting remains available under its original limits | Whether any additional product-specific adjustment is allowed; no stock panel is resized to a new nonstock dimension |
| Explicit custom panel widths | Retained on RO/core/transom edits; incompatible assembly requires review rather than silently changing ordered panel dimensions | Decide whether a future explicit “resize custom panel” command is desirable; not implemented |
| Explicit custom DD slab widths | Kept in the source specification. Adjustable glass can absorb exact representable changes. A fixed-panel/RO edit that would cut the explicitly specified slab is held for review | Whether deliberate additional trimming of a specified custom slab can be authorized in a separate workflow |
| Plain D/DD or assemblies without adjustable glass | Existing Fit-to-RO calculation/cut rules remain; inactive-only DD and astragal-edge restrictions and large-cut review retained | No new allowance authorized. Any extension of product-specific cut permission remains separate |
| Existing saved Fit-to-RO assemblies | Initializing/reopening valid saved specifications does not invoke the new deliberate-edit hierarchy. Three pre-C synthetic historical geometry snapshots compare unchanged | Actual shop acceptance still required; historical records are not bulk recalculated or adopted |

The review marker is unsaved editor state, not a new database column or a historical migration. Shared geometry and line validation block it until a compatible committed edit clears it. A marker cannot be persisted through the normal Job writer. Existing non-Fit equal-width rounding remains unchanged; no new exact-equality rejection is added there.

No actual customer record or Blue Moon recovery was used to settle these cases. These remaining decisions do not block the already preserved A/B checkpoints or the independent document workspace package.
