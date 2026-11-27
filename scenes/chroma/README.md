# SUC1NT (`chroma`)

A garden of succulents seen from above, in crisp vector style. Every rosette is a golden-angle whorl of pointed, cupped leaves (echeveria, sempervivum, graptopetalum, haworthia, aeonium), drawn youngest leaf first with a contact shadow on the leaf below, coloured from heart to tip, with a crease down every leaf, farina, rolled lips and dew. Between the rosettes grow barrel and star cacti, moths fly through the garden, and one of the layouts is a nursery of glazed pots. The scene was once called CHROMA; its flowing beds are still here, and three gardens built in world space sit beside them.

## Colour (25 Nov)
- Fourteen colour families, each one plant colour: glaucous blue, jade, wine, lavender, sunburst gold, deep teal, plum, lime, sapphire, coral, copper, mint, violet, crimson. A family's ramp runs from a deep saturated tone to a light one inside a narrow band of hue; the leaf tips blush toward the family's accent (like the red margins of a stressed echeveria), mixed so the colour keeps its chroma and never passes through mud. The colours are computed from four numbers per family, not looked up in a table inside the loops (cheaper to compile on Direct3D).
- Every bed uses two bold, contrasting families (teal and coral, gold and violet, lime and plum, ice blue and copper, sapphire and gold ...; never red beside green), so a frame has two clear colours with dark between the plants, and every visit, layout and section is a different garden. A palette turn swaps in a new partner.
- Pots, cactus skins, crown flowers, the ground carpet and moth wings take their colours from the same two families.

## The plants
- **Rosettes** of five species.
- **Cacti**: seen from above, a ribbed dome with rounded ribs that catch the light on one flank, a crisp ink line in every valley, small swellings (tubercles) under each areole, a woolly crown ringed with small flowers. Rib counts are Fibonacci numbers: 5 (a star cactus with white flecks), 13 or 21; where the ribs become finer than a few pixels they fade to the dome's average instead of shimmering. The areoles of neighbouring ribs sit half a step apart, so the spines form a lattice, not rows of spokes. Every areole carries a star of spines on every tier (before 25 Nov the base tier had none, and a cactus read as a striped ball). When the mother plant is a cactus it is a golden-barrel kind of plant: 21 or 34 ribs, long thin spines crossing into a mesh, eleven crown flowers, and it stands at about two thirds the size of a mother rosette.
- **Moths**: pollinators flying through the garden in lanes, each with its shadow on the plants below; smaller since 25 Nov, with fine eyespots.

## Layouts (a new one lands on drops, strong arrivals and new sections)
- **Flowing beds** (four: one whorl, source and sink, a chain of whorls, a great fan). A conformal map carries staggered rows of plants and trailing bead stems out of a whorl, with a mother plant at the source. The plants sit a little apart so dark soil and stems show between them.
- **Golden garden**: hundreds of plants set on the golden angle round a mother plant. Pull the camera back and the whole bed turns out to be one enormous succulent.
- **Rings**: rings of plants round a mother plant, one species per ring; the two colour families fall on the rings irregularly. Alternate rings turn against each other, one plant-step per kick.
- **Nursery**: glazed pots in the under-garden round the mother plant's big pot, painted rims with fine dots, chevrons, scallops and lozenges.
- Under all of them lies a lit **carpet** with parallax: medium rosettes and cacti on one staggered grid, small pups between them on a finer one, in the bed's second family so they set off the main plants; below that, soil with rounded pebbles of different sizes, each in its own shadow, and trailing bead stems. Large (mother and pot plants), medium (bed and carpet plants) and small (pups) plants share every frame.

## How it moves with the music
- Kick: a swell wave runs out from each heart across the garden and as a ring of colour through the ground, punching the leaves open and stepping the colour; the beds pour one step along their rows, the golden garden grows one step outward, the rings turn one plant, the pots punch and their rims tick round one motif. The cacti swell with the wave.
- Sub and bass: the rosettes and cacti breathe open.
- Mids: the plants turn, alternate ones the other way, the raking light swings round, and the whole garden turns a little faster under the camera.
- Highs and hats: dew drops flare into four-point stars; glints run along the leaf rims and up the cactus crests; spines catch the light one by one; pot rims glint; hats speed up the wing beats.
- Snare: alternate leaves flash their tips, alternate cactus ribs flash, and the cactus crown flowers pop half open.
- Spectrum: each arm, ring, row or pot is one band of the spectrum, and its plants open with that band.
- Builds: the rosettes and cacti close up like buds and flower stalks rise; the arrival throws them open, the crowns flower and a new layout wipes in from the centre.

## Camera
- The Auto Show moves between far `0.2`, home `0.6` and close `1.1`; the scene adds only a slow turn of the whole garden under the camera (one turn in about seven minutes, faster with the mids). No travel, no jumps.
- far: hundreds of plants or pots and the giant rosette they form. home: the mother plant and the plants round it, with soil between them. close: a few plants leaf by leaf.
- kaleidoscope: about 35% of visits; best folds 8, 6; acceptable 12, 16.

## Cost
Compile + first draw on Direct3D 11 (RTX 5060, 25 Nov, a shared machine under heavy load from other renders, measured back to back with the 22 Nov version): base tier 10.6 to 11.2 s against 9.7 to 10.2 s for the 22 Nov version in the quieter pairs, 19.3 s against 19.6 s in a loaded pair (about level; run-to-run noise is about a second); Native (HD 1) 13.2 s against 15.0 s. The 25 Nov version he watched took 32.8 s and 40.1 s. What paid for the new work: the colours are computed instead of read from a table inside the loops, a flower stalk draws its nearest flower once instead of three in a loop, the tip accents are worked out once per plant, and from Native up the picture is no longer drawn four times over for anti-aliasing (every edge is anti-aliased by its own pixel footprint): sharper, and about a quarter of the earlier work per frame at Native. From Cinema up the sub-pixel samples remain. Native also adds leaf veins, tip spines, silk hairs, fine dew, cactus flecks, moth veins and wing spots, more rim ornaments and soil grit.

## Known weak points
- The widest views of the flowing beds (zoom 0.15 to 0.25) still read more as a rich mottle than as designed beds; the gardens and the nursery carry the far views better.
- Base-tier compile is about level with the 22 Nov version, not clearly below it.
- Small cacti seen at a few dozen pixels can still look a little like parasols.
- The nursery reads fairly regular from far away.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
