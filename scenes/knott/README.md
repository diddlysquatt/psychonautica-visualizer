# KN0TT (`knott`)

Living neon knotwork. Glowing tube bands weave over and under each other on square, triangle and hexagon lattices, at several scales at once: small tiles nest inside larger ones, and a giant knot made of the small weave runs through the whole picture. Ten palettes (four added in the 22 Nov evening pass: jewel box, copper and lagoon, acid candy, deep sea) and five band looks (neon tube, Celtic ribbon, rope braid, chain, cloisonne) give each visit and each phrase its own material. Round medallions frame parts of it. Where two giant bands cross, a faceted clamp holds them: four enamel spokes cut with ink keylines, a ring of sixteen studs and an engraved four-loop knot interlaced round a centre stud.

## How it moves with the music
- Beat: each beat a wave of tiles turns a quarter, one group sweeping across the screen, so the knot keeps re-routing itself.
- Kick: pulses the thickness of the bands, surges the light flowing along them, and sends comets along the giant strands.
- Bass: breathes the zoom and lights the giant knot with the bassline; swells and pinches run along every strand against the light, surging on each beat (the strands dance).
- Kick (collars): the comet lights the engraved collars at the tile joints as it runs through them.
- Kick (clamps): lights the engraved loops in the crossing clamps; the spectrum lights their stud rings.
- Snare: adds cascades of turning tiles and flashes the rails; over and under swap on the hit.
- Mids and vocal range: ripple echo waves off the strands and make the crossings glow.
- Hats and highs: flick the cabochons in the collars and the jewels of the cloisonne cells; light the beads racing along the cores as a steady glitter, flick short crisp glints along the rim of every tube, and twinkle a third of the tiles (brighter in their own colours, never painted flat).
- Builds: pull back to many smaller, thinner, hotter knots, and the medallions close.
- Strong arrivals (`F.onImpact` 0.6 and up) land the same as a drop, so music without dance drops still gets them; a new section of the song (`F.onSection`) wipes in a new set of tile types and turns one group of the giant knot on the cue itself (never twice within two bars).
- Drops: spring back to big bold tiles in a hue-contrasting palette. Odd drops switch the tiling family behind a radial wipe, even drops re-space the medallions; every drop wipes in a new band look (neon tube, Celtic ribbon, rope braid, chain or cloisonne) and re-routes the giant knot. Each phrase also picks gold or silver for the metalwork.

## Framings (Auto Show)
- far (`0.2`): the giant knot shows as a woven tube of the small weave, with medallions across the field.
- home (`0.38`): dense knotwork at several scales.
- close (`0.65`): the bands large enough to show their strands, studs and fittings.
- kaleidoscope: folds in about 45% of visits; best folds 8, 12; acceptable 2 (the four-way mirror), 1 (the left-right mirror), 16. Every fold stays full of knotwork.

## Cost
Medium (`cost: 1.2`). Native quality and above (`#if HD>=1`) add fibre lines and a specular crest on each strand, yarns wound round the cords, an inlaid pinstripe down each band, tiny knots woven through the dark gaps (one more level per tier) and finer facets on the bosses.

## Close up (22 Nov 2026 evening pass)
The big tubes at zoom 1 and closer are drawn at their own scale instead of washed over:
- Every tile joint of a big band is bound by an engraved collar: an enamel setting with a cabochon, an engraved groove, a rounded metal ridge with a row of studs and a lit crest. It also hides the seam where two tiles' patterns meet (the rope's old weak point).
- Neon and ribbon tubes carry two interlaced wavy pinstripes (guilloche) down each shoulder.
- The cord lashings are drawn as turns of cord with ink between them (they were flat, three-pixel-soft blocks), and grow less with the mids up close.
- The comet, the flow pulses and the snare's crossing glow light the tube's own drawing up close instead of painting broad washes of colour over it.
- A higher band's contact shadow is at most six pixels long (it was a soft gradient across half a tile that stopped at the tile edge).
- The engraved scales fade out on big tubes, where they only mottled the colour; the gap filigree stays a fine crisp wire once its cells are big (it was a wide translucent ghost ring).
- The finer split layer fades out between zoom 0.9 and 1.3 (it was 1.15 to 1.7): at 1.2 its half-transparent tubes were ghosts over the big ones.
- Cloisonne look: each band is a row of enamel lozenges in gold or silver wire, two alternating enamels, deep enamel in the corners, a jewel in each lozenge.

## Sharpness (22 Nov 2026 pass)
Every tube has an ink keyline at least a pixel wide at every size (it used to be a sub-pixel fraction of the band, so small knots ran together); band edges are anti-aliased over about a pixel instead of two; the woven thread on the cords is a narrow crisp thread with a keyline instead of a wide soft ribbon; the engraved scales are crisp cut lines; the Native-up reflection no longer smears the tube edges; the hat twinkle no longer paints whole tiles one flat colour; the spine of the giant bands is an inked channel with a hot core line; the rosettes on the triangle and hex lattices no longer show aliased stripes.

## Known weak points
- Snare and low-mid response are low at the default zoom.
- The chain look is the plainest close up.
- Compile + first draw on Direct3D 11 went up in this pass: about 4.8 s at HD 0 and 7.9 s at HD 1 (from 3.5 and 6.4); HD 1 is near the 8 s line.
- In cloisonne phrases only the coarsest knot is enamelled; the finer knots under it are plain glass tubes.
- The inside of the giant band is the softest part of the picture at far zooms.
- A medallion can land on a low-contrast knot and read as a plain disc.
- On triangle lattices the flow has no single direction, so comets meet head-on at some joints.
- The plaited panels need a 1080p screen or larger to show.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
