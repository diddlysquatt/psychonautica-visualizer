# GL1PH (`scribe`)

An alchemical codex. A great open book of dark dyed vellum, written in gold, lies at the centre of an enormous gold seal inlaid in
black lacquer, in a bowl whose tiers of shelves rise all round it. Pull back and the seal, a ring of open books and the shelves fill the
view. Come close and you find gilded sigils, a script nobody can read, serpents in the border and small worlds inside the pictures.

## What is in it

- **The book.** One leaf is written in five invented scripts (cursive, square, wheels, wedges, hanging) on ruled bands of jewel glaze
  between gold rules, with an illuminated border. The other leaf is an **emblem plate** in an arch of gems: a night sky over two
  ridges and moonlit water, and one of eight emblems (the lotus in its chalice, the alembic, Sol with his stern face, the ouroboros, a
  relic in its mandorla, Luna over the sea, the green pools, the tree of the seven metals). At Native ten older plates join the rotation.
- **The plates are small worlds.** Every snare throws a falling star across the sky; at Native gilt birds cross in a flock, beating
  their wings on the beat, and the stars twinkle on the hats; the kick bursts the rays (petals, flames, sun rays, glory) and stirs the plant; the
  mids run the water and the elixir.
- **The border serpents** (the owner loves them; never remove them): three chase round the border of every large leaf. They travel a step on
  each kick, the kick lifts their heads, and **every snare makes them strike** off the border, a gold rim flashing round the head. Each
  casts its **shadow** on the vellum, further when it rears.
- **The great initial** is a gilded medallion with a ring of twelve sigils. On one great book in two it is a **historiated initial**: a
  little emblem world lives inside the letter, behind a gold rim.
- **The bookmarks** (Native): two silk ribbons from the head of the book lie across the written leaf and hang over the foot in gold tassels. They
  sway with the bass, flick on the kick, show a ribbed twill close up, crease where they fold over the head and foot, end in a gold knot and fringe, and cast shadows.
- **A hanging lamp** swings over the book with the mids: its warm pool of light wanders across the vellum and the seal, wider with the
  mids, brighter with the bass, a flare on the kick.
- **The plate holds still.** It changes only when the page turns on a new section or a drop (or after about 48 s at most). The page itself
  never moves to the music.
- **Over the book**: nine sigil medallions in orbit; at Native also the Scroll on its rollers, the moths and the crawling relics.
- **The Great Seal on the floor**: a procession of creatures, a graduated ring, 42 enamelled sigil cells, a gold star of five to eight
  points.
- **The shelves** rise in tiers round the bowl: spines with sigil roundels, hanging lamps, grimoires on lecterns in gilt niches, and
  at Native **the alchemist's jars**: in every other bay two glass jars stand on the ledge, and the glowing liquid in each is the level of one band
  of the music, so the jars round the bowl are the spectrum, bubbles rising on the hats.

## Music

Each band has its own job, and the page itself never moves:
- **Kick**: a front of light runs along every gold rule of the text and up the border rules; every gilded letter lights; the rings of
  books, the star, the medallions and the serpents step round a notch; one small book in eight turns its page; the lamps
  round the shelves step in a chase; a gold ring runs out over the seal and off each medallion and climbs the shelves; the sigil cells ignite in a chase; the gold
  of the picture flares; a
  Scroll column lights (Native); the creatures hop; the plate's rays burst; the headline gets a stroke.
- **Snare**: every sigil in the picture ignites white-hot; the serpents strike; every rubric (red words, versals, fillers) flares; a
  hairline whips across the line being written (Native); a vermilion wash runs down the leaf; the cable border steps half a twist;
  the medallions' sigils turn half a turn; every other sigil cell flips its enamel; an enamel ring crosses the seal and climbs the
  shelves; a falling star crosses each plate.
- **Hats**: gold sparks strike off the upper rules (a new scatter each hat); every point of the vellum diaper glints and a band of
  gold steps across it; the lapis brightens; the gems of
  the plate arch light in a chase; the plates' stars twinkle; the jars bubble.
- **Bass** warms the gold and the lamp pool, coils the serpents wider, sways the ribbons and swells the medallions.
- **Mids** run the ink: a band of wet iridescent ink travels across all the written lines; they drive the writing hand (a burst of
  letters each beat, and the pen keeps going between beats), swing and widen the lamp, roll a peacock sheen through the vellum and the
  seal, turn the cool pigments round the colour wheel, open the Scroll and run the water in the plates.
- **Highs** brighten the malachite and the gold points.
- **Spectrum**: the jars on the shelves.
- **Section**: the page turns to a new spread (script, layout, palette, border) and a new plate; the star redraws itself with new
  points; the sigils redraw; the camera moves to a new station.
- **Strong arrival**: the initial grows over the page and the Work advances a stage up every plate. **A real drop** throws the old
  opening up in fragments (Native). The old flight (the moth of plate 11 circling the book, books flying in a breakdown) is at Cinema
  (HD 2) and up, for load time.

## Camera

It glides between eight stations on sections, page turns and phrase lines: the whole spread, the plate, the great initial, a corner of
the border with its serpents, the seal, a low look across the bowl, the orbiting scroll, the shelves. It steps round a notch each bar
and drifts a little faster with the energy. Smooth springs, never a wobble, never following the pen. Zoom 0.15 to 2.5 is a camera
move in the same world (closer views look down a little more steeply so the detail reads).

## Files

- `scene.glsl` draws everything. The sigil, the creature and the plate are each drawn once a pixel, by whichever part set them up.
  Every stroke of every script is one parabolic pen stroke (`scStroke`), one call in the glyph loop: that and loop-free star and
  seal code are what bring the load time back to the 22 Nov level.
- `helpers.js` holds the page geometry and the deck of plates. `entry.js` drives the writing, the hits, the page turns and the camera.
- `scene.json` holds the gallery metadata and the Auto Show framing.
