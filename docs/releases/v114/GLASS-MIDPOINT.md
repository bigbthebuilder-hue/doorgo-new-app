# v1.1.4-rc.1 glass midpoint correction

Calculated glass that lands on an odd thirty-second rounds up one thirty-second for the glass order. The structured sidelight stores that provenance so the saved rough opening, frame cuts and slab sizing use the original dimension. Existing sixteenth dimensions and explicit inputs retain their validation. The 4-13/16-inch stock jamb remains available.

The 107-inch synthetic SDDS Fit to RO fixture passed the shared dimension function, local aggregate save and reopen, and generated Work Order projection. It has equal 13-7/8-inch sidelights, 105-inch header and sill and no slab width cut. The saved PDF workflow suite passed. An older general Work Order document fixture returned Glass Detail Needed where it expected Complete on both the baseline and correction.

The separate synthetic walkthrough for SO 9999414 passed save/reopen, matching-hours booking association, PDF download and label preview. The in-app embedded PDF pane was blank. Regular browser rendering, physical printing, printed label fit and barcode scanning are open.

Hosted testing found that tabbing past the rounded sidelight field silently took width authority and shifted the saved RO. An untouched midpoint field now preserves the committed RO on blur. Explicit glass-width changes still take width authority. The 83-inch height independently warns about jamb/extension requirements; the hosted verification fixture uses 81-3/4 inches to avoid that unrelated warning.

The hosted Work Order preflight exposed a projection where the structured glass rounding flag was unavailable. Frame geometry now recovers that exact midpoint only when the committed RO, the slab core, and all rounded glass widths agree. The focused save/reopen test drops the flag before document generation and asserts that no inactive slab cut appears.
