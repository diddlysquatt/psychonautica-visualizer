# SWARM (`swarm`)

A murmuration of light. Tens of thousands of glowing dots form large three-dimensional sculptures (tori, knots, a galaxy, a helix, a lotus, a vortex, wave sheets, a gyroid labyrinth, a chain of rings, hearts, butterflies, a serpent), alone or split into groups of bodies that orbit, weave and chase each other, in a universe of smaller swarms and ringed worlds. Round them a figure of dotted rings turns from tunnel to cage, rose window, atom, helix, galaxy disc and crown.

## Pass of 9 Dec 2026: the ring figure, murmuration turns
The owner liked the 8 Dec round ("I like it a lot"); still owed were "more exciting things". Nothing was removed.
- The ring figure: round the sculpture, which is its nucleus, turns a figure of twenty dotted rings (sixteen at the base tier), about
  three quarters of the frame high at home: a tunnel whose rings run away behind the creature, a cage of latitudes and turning
  meridians, a rose window standing behind it, an atom (three sets of orbits each turning on its own axis), a double helix winding
  round it (a stack of tilted rings whose tilt winds round), a galaxy disc ringing it like a planet's rings (the inner rings turning
  faster, a two-armed wave of light winding through them), a crown of nested arcs over it. The beads are fine and many (about a hundred
  on the outer rings), their sizes varying a little along each ring, so the figure looks made of the swarm. Where the creature's own
  dots screen the ray no bead is drawn: the rings pass behind it and never cover its body. On a section or a drop, or after 30 to 40 s
  (the first change after 16 to 20 s), the rings fly one after another into the next figure over 2.5 to 3.5 s: never a cut. Folded,
  the beads are capped in size and the centre is kept clear for the jewel. Every other ring wears the opposite colour family. Music: the
  bass breathes the rings and swells the beads, every kick runs a pulse of light from ring to ring, the snare flips the spin of every
  other ring, the hats sparkle single beads, the mids run the colour round each ring.
- How it is drawn: each ring exactly (the ray meets the ring's plane once, the nearest of its bead slots is found from the angle, that
  bead is drawn by closest approach), only inside the figure's bounding sphere. No cell walk, no search.
- Murmuration turns: a dark band (birds edge-on: dimmed to an eighth, smaller) followed by a bright band (broadside: three times as
  bright, larger) sweeps right through the flocks with every figure change, on the middle of each phrase and on punches. The mids wave
  of 8 Dec stays under it.
- The sparkle dust of 8 Dec is about 30% larger and brighter and less uneven, so it reads as crisp points instead of a dim haze.
- Tried and not kept: figures drawn as dense strands of points inside the flock walk, and the three flocks steered into figures, with
  leaders and bass streams (the strands cost 40 to 80% frame time; the steering read too weakly to pay for itself). The code is kept in
  work/pass-2026-12-09/swarm/ (scene.figwalk.glsl, scene.steer-streams.glsl, r1/).

## Pass of 8 Dec 2026: more points, murmuration waves
The owner: "It needs more dots going around, though, and more exciting things." Nothing was removed.
- Sparkle dust: every occupied cell of the bead cloud and of the three wheeling flocks now holds three finer points besides its
  bead (up to four times the points, for no extra cell walk). Each is a crisp round point of at least about 1.5 px, dimmer than the
  beads and in the next colour of the palette, sized and faded by depth like them; they swell with the kick ring, the snare bursts
  and the hat sparkle front.
- Murmuration waves: bright bands (birds broadside) and dark bands (edge-on) sweep through the cloud and the flocks like starlings
  turning; the mids set how strong they are, the motion clock how fast they travel.
- Tried and not kept (frame time): a separate great flock in figures (ring ribbon, double helix, sphere of rings, wave sheet, galaxy,
  tunnel, two flocks passing through each other) that re-formed when the sculpture morphs, with comets and bass streams. It cost 40
  to 100% more frame time at Native for a change that read weakly; the code is kept in work/pass-2026-12-08/swarm/ (scene.v1.glsl: the full flock; scene.v4-comets.glsl: comets and streams only).

## Pass of 5 Dec 2026
- The dots: the big four-pointed star beads in the cloud are gone (they read as tacky crosses), and so are the flat, same-size
  discs. Every cloud bead is now a fine glowing point (a bright heart, a soft halo of its own light), most tiny and a few
  larger, from dim to bright, fainter the further behind the figure they lie. Their colours follow the streams of the cloud
  instead of changing bead by bead. Native no longer cuts large beads into faceted gems. At the base tier the figure's large
  beads are plain glass (the ringed-eye design is Native and up).
- The flocks: three new flocks of fine bright points wheel round the sculpture and reach well past it (about three times the
  figure's size): two leaning, wavy orbits whose points travel in arcs and clumps, and a vortex of three spiral arms winding out
  from the figure. Only the flock's density moves through fixed points (they swell as a clump arrives and fade as it leaves),
  so nothing pops. Mids drive the flow, the bass breathes the orbits wider, the kick pushes a pulse out through them, a snare
  bursts patches outward, the hats sweep a sparkle across them, a build draws them in tight, the drop blows them far out.
  Each flock is one colour of the palette.
- The worlds: four great ringed worlds (six at Native) now hang at fixed places in the sky of the visit, one of them a giant.
  They used to be placed round the camera's own heading and faded out in a cone behind the figure, so they slid about and
  vanished as the camera turned; and anything behind the figure was blacked out by its silhouette. Now they are always
  behind the swarm in depth: the figure's dots and the cloud pass in front of them and the world shows through the gaps,
  only a little dimmed. They are drawn as globes of glass pearls in rows of latitude with weather belts, one great storm
  that winds its rows into a spiral, lit from one side (a night crescent, a bright limb), with rings of pearl lanes in two
  tones, two dark divisions, the globe's shadow across the rings and the rings' shadow on the globe. They are much larger
  than before. Music: the mids drift the rows and grow the storm, the bass turns each globe a notch and breathes the rings
  out, every kick runs a band of light over the globe and a ripple through the lanes, a snare ruffles the lanes, the hats
  and highs glint single pearls.
- Compile time: the galaxies are drawn from one call site now, which paid for part of the new work. Direct3D compile and
  first draw: base tier 8.2 s before, 9.8 s after; Native 11.6 s before, 10.8 s after.

## Pass of 2 Dec 2026
- The black sky between the galaxies is gone: glowing emission nebulae fill it, clouds of two palette colours with
  bright rims, cut by dark dust lanes. They drift very slowly; each kick makes their rims flare and the bass brightens
  them.
- Stars crowd where the nebulae are thick, so the clouds read as star-forming regions rather than flat mist.
- Unchanged: the figures, the formations, the galaxies, the music map and the camera.

## Pass of 1 Dec 2026
- More, smaller balls: the figures are drawn from a finer grid of smaller dots, and the drifting cloud holds about
  twice as many, smaller beads.
- Cooler designs: dots pick up their inner patterns from a smaller size, and one bead in six in the cloud is a
  four-pointed star that glints with the hats.
- A new backdrop: a pointillist spiral galaxy made of dust, with dark lanes, a bright core that swells with the
  bass, arms that turn with the mids, a ring that runs out on the kick and stars that twinkle on the hats. Two
  small galaxies sit elsewhere in the sky on every tier, and Ultra adds a fourth.
- The formations round the sculpture use beads about two thirds the size, packed closer, with seven hoops where
  there were five, so each formation holds about twice as many beads and reads as fine beadwork.
- Unchanged: the colours, the music map and the camera.

## Pass of 28 Nov 2026
- The formation rings (the hoops, rosettes, spirals and necklaces of beads round the sculpture) use beads half the size, so they read as fine dotted lines; the smaller beads burn a little brighter, so the formation keeps its light.
- Whole-figure motion: the helix now cartwheels end over end in the picture plane (about once a minute at rest, faster in a build), never turning its end toward the lens. Every figure drifts along a slow curved path across the frame and a little out into depth and back; the butterflies and the serpent fly that path all the way. Folded, everything stays at the centre as before.
- Tried and undone: a gimbal of three dotted hoops turning inside the hollow figures (torus, knot, sphere of rings). Even at twice the first size it did not show in the renders, so it was taken out rather than add cost for nothing.
- The ringed worlds are finer and feel vaster: a third more lines of dots and half again as many ring lanes (so each dot is smaller against the globe), cloud belts of brighter and dimmer dots round each world, one great storm (a ring of bright dots round a dark eye) and a dark division in the rings.
- Kept: every sculpture, the dots-of-light look, the colours, the camera and the framings.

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
