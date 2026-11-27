# SWARM (`swarm`)

A murmuration of light. Tens of thousands of glowing dots form large three-dimensional sculptures (tori, knots, a galaxy, a helix, a lotus, a vortex, wave sheets, a gyroid labyrinth, a chain of rings, hearts, butterflies, a serpent), alone or split into groups of bodies that orbit, weave and chase each other, in a universe of smaller swarms and ringed worlds.

## The swarm (v26b)
Around the sculptures hangs the swarm itself: a dense cloud of small glass beads in many colours at every depth out to five units, thicker in
streams that wind through the space. It is a second, cheap cell walk (one bead per cell): which cells hold a bead is fixed for the visit and a
bead only moves inside its own cell, so nothing pops or clips. Beads in front of a sculpture are faint and see-through, and the cloud thins
inside the sculpture's own reach, so the sculpture always reads. The shell figures (torus, blob, lotus, vortex, heart) are always drawn as
strings of beads (hoops, meridians, cages, spirals, nets) on every body, never as a dusted solid surface, which read as a soft blob.

## Formations (v27)
Around the sculpture the swarm snaps into a formation of glass beads: a ring system (hoops of beads, each turning the other way), a
three-armed spiral, a rosette (rings whose beads gather into petals), necklaces (big and small beads in turn), a shell (a globe of beads on
lines of latitude round the figure) or a gyroscope (two ring systems crossing). The hoops are tipped toward the lens so they are seen open,
never edge-on, and sized to the figure (never reaching the lens). Every bead is a real ball drawn from one intersection per surface, so
they are crisp at every zoom and cheap. On a section, a drop, a punch, most new phrases and sometimes mid-phrase the old formation folds away
and the next unfurls from the inside out in about half a second. Close in (zoom above about 1) the formation steps back for the sculpture.
The base tier (phones) draws the shell's front half and one ring system of the gyroscope; Native and up draw both.

## At rest (v27)
In silence (before the music starts, between songs) the scene rests lit instead of going nearly black: a slow tide of light runs out
through the sculpture, and the cloud, the formation and the sky are lifted. It follows the engine's idle envelope, so it is gone within
about half a second of the music arriving and nothing changes while music plays.

## How it moves with the music
Each band has its own job on the little balls, in the cloud and on the sculpture:
- Kick: a pulse wave. A shell runs out from the core through the sculpture and the whole cloud, pushing the beads outward, swelling and lighting them.
- Bass (smoothed): breathing. The beads of the cloud and the big dot planets swell and glow with it; the haze of the sky breathes a little.
- Mids: the flock wheels. The whole cloud turns round the figure with the flow, the bodies of a choreography circle each other faster, and the colours travel through everything.
- Snare: clusters burst. Patches of the cloud and of the sculpture (a new set of directions each snare) jump outward and flare, then spring back in about a quarter second.
- Hats: a sparkle front sweeps across the sculpture and the whole cloud on each hat (a new direction each time); the bright stars twinkle.
- Highs: a share of the beads glint with the highs.
- Formation (v27): the mids turn it with the flow, its beads step round on the beat with the carousel, the bass swells them, every kick
  sends a ring of light out through it, hats chase sparkles round the hoops, the highs make some of its beads glint.
- Dances: one or two at a time (a nod on the kick, a spin step on the snare, a lean on the beat, a shiver on the hats, a swell, a ripple), chosen from running tallies of what this music is made of.
- Builds: tension draws the swarm in tight. Set pieces: a vortex that tightens and spins up, or a gyroid ball that grows from its heart outward with the build.
- Impacts and drops: a strong arrival blows the sculpture into a cloud that re-forms as the next one, with a new choreography, palette and camera mode; the vortex bursts and the gyroid blooms to full size on the drop.
- Section changes: a new formation (and often a new sculpture), palette region and dance.

## The backdrop (v26)
Calm and deep: near-black ink, slow aurora ribbons, one band of the far universe with dark dust lanes, and two fixed layers of stars (fine dust and a few bright ones). Nothing in it appears or vanishes with the music, the camera or the zoom: the far swarms fade at every edge, their population is fixed for the visit, the sky cross-fades between palettes instead of switching. The camera's swings are slower and narrower. Folded, a thicker coloured dust and more far swarms fade in for the kaleidoscope to turn into lace.

## Framings (Auto Show)
- far (`0.3`): the figure among the band of smaller swarms and the ringed worlds.
- home (`0.55`): the sculpture and its bodies, seen from a low camera.
- close (`1.2`): the bodies fill the frame and their dots read.
- kaleidoscope: folds in about 30% of visits; best folds 6, 8, 5; acceptable 4, 12. The mirrors and 16 are left out; the scene is unfolded most of the time, and the low looking-up view only exists unfolded.

## Cost
Heavy (`cost: 2.6`). The swarm cloud is a 56-step cell walk. The march has 200 steps at the base tier (65 before, which left the far side of most figures missing). Native quality and above (`#if HD>=1`) add denser figures on a finer lattice, a light per dot from where it sits in its body (the side away from the light falls into shade), cut-glass cloud beads, more far swarms and extra star dust.

## v27 (22 Nov, evening) also
- The cloud's colours run in streams (they were a random colour per bead: confetti); at Native and above a bead seen large has a
  glowing heart of the next hue and is cut glass (facets round a flat table, dark seams, a bright rim).
- The butterflies: four large ones on a ring and three above (21 small ones were dust).
- The big dot worlds are lit from one side (a night side and a bright limb), so they read as round; at Native some of their dots have a
  heart of the next hue. Their saturation line and the cloud's "beads behind the sculpture" line had slipped into comments; both restored.
- Native compiles in about 8 to 10 s instead of about 25 s: the light that was marched through the sculpture per dot (a second copy of the
  whole field) is now worked out from where the dot sits in its body, and the one-pass loops round the whole march and the whole
  picture (one lattice, one sample at Native) are gone. The picture is otherwise the same. The figures' lace collars (only seen close
  in) are now Native and up, to pay for the formations at the base tier.

## v27b (second round, same evening): crisper sculptures
- Colour in clean bands: each band of a form (an eighth of its spectrum coordinate) and each strand is one palette stop, the next band the
  next stop, so a sculpture reads as stripes of colour, not many-coloured grain.
- Rim light: the dots along the edge of each body as seen from the lens catch a bright rim of the next hue, so every form has an outline.
- Strings in rows: along every string the beads are lit in a regular row (bright at the stations, dim between), and the strings stand
  1.35x further apart with dark gaps between them.
- Kicks and snares no longer thicken the strings into grain (the band they loosen is .6 / .8 of what it was: the bulge and the bursts
  still move them); the treble corona sparks are half as many and in the figure's own colour (pale gold read as white specks); band
  onsets flash at about half the strength.
- Bead designs (ringed eye, rosette, pinwheel, target) only on beads four pixels or more across (on smaller ones the second colour was a
  speck); rosette, pinwheel and target are Native and up.
- Butterflies: each wing is a line of beads, an outline just inside its edge plus the eye spot as a ring with a dot at its heart, in
  their own colours; the wing between is open (filled wings read as soft dust: a wing is only about ten dots across).
- Fewer, softer white glints on the figures (they read as specks).
- Figure dots a little larger and fewer (cell .04, was .034).
- Base-tier compile: the formation is drawn before the cloud and takes one palette stop per ring (about a second less to compile);
  the far sky's row of stars (never visible at the base tier) is Native and up.

## Known weak points
- The morph clouds and the butterflies still read softer than the string figures; the figures' own dots are a fine many-coloured grain close up.
- The first frames still ramp up with the engine's exposure, but they now start lit (about 17 luma on the first frame, was 4).
- A few far swarms remain (fewer, smaller and steady).
- After an impact the ring of sparks can look doubled for a moment where the kick's pulse passes through it.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
