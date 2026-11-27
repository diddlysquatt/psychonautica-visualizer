# GUILL0 (`spiro`)

An uncut sheet of neon banknotes. Hundreds of crisp engraved lines form guilloche medallions, borders, friezes and bands on black paper; the hubs hold engraved emblems (a turning globe, a faceted star, and the scene's mascot: a sun within a sun with a smiling face), microtext runs round the rims, serial numbers tick in the corners of every note, holographic foil crosses the notes and metallic security threads weave over and under the whole sheet.

## What is in it
- **The sun** (hub of the banknote and triptych portraits, often of the others, and the heart of each flower in the spirograph garden). An outer sun: sinuous flame rays hatched along their length so they read in relief, faceted straight rays between them, a small nested rosette jewel at the root of each, a fan of hairline rays whose length is the spectrum, a beaded rim and a domed disc of rose-engine rings. Inside it a smaller sun: a ring of counter-turning flame rays round a face engraved like a banknote portrait (contour lines that bend over cheeks, nose and brow, wide where the light falls), with almond eyes (engraved iris, pupil, glint), brows, halftone blush, a toothy grin and dimples.
- **Five layouts**: one grand medallion with two satellites; tiled medallions sliding like gears; the banknote (ribbon, portrait, rosette, foil); the triptych; the spirograph garden (five sun flowers on a routed bus).
- **The sheet**: notes in 3x3 blocks between wide engraved bands; zoomed far out each block carries a giant rosette.
- **Layers**: the paper lies on a farther plane and the security threads on a nearer one, so the three slide against each other as the camera moves; the threads weave (bevelled metal with engraved dashes in their windows, a line of deep ink under the print between them).
- **Colour worlds**: eight neon palettes, three banknote ink worlds (greenback emerald and gold, imperial violet and gold, rose and copper) and the engine's live palette.

## How it moves with the music
- Spectrum: eight bands drive the lobes of the rings, bass at the inside and treble at the outside; the crown of teeth round a medallion and the sun's hairline crown are live equalisers.
- Bass: the sun's flame rays stretch and sway, the threads' wave swells, the medallion rings lift.
- Mids: the sun's straight rays grow and its mouth sings; the rings' colour drifts.
- Highs: rosette jewels, hairline rays, bead chains and glints.
- Kick: a ring of light rides out from the hub and across the note; the sun grins wide, puffs its cheeks and its rays flare.
- Snare: a counter-rotation jolt of the rings and a flash on the engraving; the sun's brows jump and its eyes widen.
- Hats: glints and twinkling stars; the serial numbers tick; now and then the sun winks, one eye then the other.
- Vocals and leads: latent images hidden in the engraving surface.
- Builds: the camera pushes in, the tiles tighten, the rings pulse on a subdividing beat.
- Breakdowns: the camera pulls back over the sheet.
- Drops, impacts and new sections: a wipe (radial, press or blinds) re-engraves the sheet with a new layout and palette. Every eight bars a new variation sweeps in.

## Framings (Auto Show)
- far (`0.35`): the sheet, notes of every layout in blocks.
- home (`0.5`): one note with the sheet at its edges.
- close (`0.95`): the medallion and its sun, line by line.
- The realm camera (`uP1.w`) only pulls back in breakdowns and tours and pushes in on builds; the user zoom is a pure scale of the same world.
- Effect levels: low bloom, almost no prism split, no liquid warp, short trails (the line work stays crisp).

## Cost
Light (`cost: 1`). Line weights are held in display pixels, so a higher tier (`#if HD>=1`) adds new lines between the old ones rather than thickening them; at the base tier no line family is drawn finer than 5 px a line (finer, it settles to a dark tone). The sun is evaluated once per pixel, from one call site. RTX 5060, D3D11, compile + first draw measured back to back against the 25 Nov version: HD 0 6.0 s (was 7.3), HD 1 12.5 s (was 14.1).

## Known weak points
- Hats move the picture less than in the 25 Nov version (which brightened every engraved line on every hat); the hats now wink the sun, tick the serials, sweep a band of sheen and glint the lines.
- Fully zoomed out on a small canvas the notes are tiny and busy; some palettes read mostly warm there.
- The sun's face is small at home framing at 540p; it is meant to be read at 1080p and on close-ups.

## History
- 25 Nov 2026: a rework replaced the smiling sun with a geometric "third eye" medallion, filled the black paper with glows and halos and added a whole-frame flash on the hats. This pass restored the 22 Nov engraving, rebuilt the sun as a sun within a sun with the face back, and kept the better parts of that edit (safer maths, the kick crest, the snare flare).

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers and palettes), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
