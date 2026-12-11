# DIAT0M (`petri`)

A living psychedelic microscope slide. Darkfield microbiology drawn as superflat folk art: diatoms with ribbed cream frames and jewel chloroplasts, lace-lattice radiolarians with pin-tipped spines, ciliates fringed with beating hairs, chain colonies and star clusters, all cream-outlined over a deep stain ground. It comes as a drifting collage, an arranged Victorian slide of counter-rotating rings, or lanes of swimmers in a current.

## How it moves with the music
- Bass: membranes, nuclei and vacuoles breathe and swell with the bassline.
- Kick: colonies and contractile vacuoles contract, and the central rosette pumps.
- Snare: a wave sweeps outward from the centre and every organism steps one jewel colour.
- Mids: the cytoplasm and organelles stream, faster as the mids rise.
- Hats and highs: the cilia beat with the hats, and the radiolarian spines extend and sparkle with the highs. The slow hat follower peaks low on short hats, so the shader doubles it (capped at full): the cilia sweep, the comb glints, the film nuclei and the hat-lit panels now show on every hat while a busy groove still leaves headroom.
- Vocals and leads: the presence band lights the outer panels of the wheels and extends the star pseudopods.
- Builds: the drift speeds up and the spines reach further.
- Drops and phrases: a new slide spreads from the centre behind a cream membrane front, and the cells just ahead of the front divide. Drops also re-stain the slide and often send a giant organism through or set off a bloom of cell division.

## Nov 26 audit
- A 25 Nov edit darkened the stain grounds, added Pediastrum, Triceratium, dinoflagellates, bubbles and an iris wipe, and replaced the beat-locked drift with a slow glide. Mixing its lighting with the 22 Nov drift lost most of the mids and kick response, and keeping only its darker ground cost 1 to 3 points on four bands while the ground barely shows between the packed organisms. So the scene is the 22 Nov version as it stands above.

## Framings (Auto Show)
- far (`0.45`): the camera stands back from the stack of planes, so more of the deeper ones show.
- home (`0.68`): the slide with its organisms at reading size.
- close (`1.15`): single organisms and their inner anatomy.
- kaleidoscope: folds in about 40% of visits; best folds 12, 8, 16; acceptable 6, 2 (the four-way mirror), 1 (the left-right mirror). When folded, the scene strongly prefers the arranged ring slide, the one that still reads as organisms.

## Cost
Medium (`cost: 1.3`). Native quality and above (`#if HD>=1`) add micro-anatomy: octaves of pores and fine striations that appear only when a cell is several pixels wide. The visible step is from High to Native; the tiers above mostly give cleaner edges.

## Pass of 4 Dec 2026: a detailed centre and more detail in every cell
- The centric wheel (the big wheels on the slide and the arranged slide's centre rosette) is now an engraved, layered shell. Its outer and inner rings of stained-glass panels turn against each other: the outer with the mids' stream, the inner the other way, kicked round by the bass. Every panel holds rows of pores between fine radial ribs, and the hats light a scatter of pores neon. A dark toothed groove between the rings carries three neon comets that run on the highs, the rim is engraved with fine ticks with sparks racing round it on the hats, and a fluted rose with a kick-pumped jewel sits in the middle.
- In the arranged slide the centre rosette is larger, sits in a clear dark moat, and has neon parts orbiting it on two counter-turning tracks: six capsules that swell with the bass and are thrown outward by the kick, and ten sparks that flare on the hats and highs.
- Eight kinds of cell on the slide, each with its own inner detail: pennate (ribbed comb, raphe), radiolarian (lace of pores, spines), centric (as above), ciliate (beating hairs, ribs), chain colony (now a striated jelly sheath with streaming granules), flower cluster (dotted petal cells, now with a vein each), star radiolarian (now with striated arms and a ring of pores round a kick-pumped core) and the small rosette (now a seven-armed spiral shell with beads riding out along the arms). The swimmers behind add eight more, the corkscrew spirillum among them.
- Every cell answers the music more: the hats sweep bands of shimmer across each body, the highs throw white glitter, the snare's colour wave flashes each cell as it passes, and the kick swells the light through each dome.

## Pass of 8 Dec 2026: depth, colour and more music
- **Planes in deep water.** The slide is now a stack of six planes (seven at Native and up) in dark ink water, each holding a few well-spaced cells instead of one packed sheet. Planes differ in cast and size (heroes, the mixed cast, small round folk), and deeper ones are smaller, darker and cooler. Zoom flies the camera through them: nearer planes grow, then slide out to the edges and shrink away as they pass; zooming out shows more of the deeper stack. The camera also sinks slowly through the planes on its own (faster in builds and after drops), the phrase "focus pulls" are now short dives, and a slow sideways drift gives parallax between the planes.
- **The free swimmer dives between the planes**, hidden behind the nearer ones and in front of the deeper ones.
- **Colour.** Each cell wears its own three-colour scheme out of the stain's jewels (magenta, blue, amber; violet and amber; lime, magenta and violet; teal, orange and magenta; ...), drawn with line work in its own accent colour instead of one cream for the whole slide. The tissue is a faint backdrop deep in the water, the rainbow glow round every cell is gone and the slow hue wash is a third as strong, so no one colour floods the frame.
- **Arrangements.** A new section re-arranges the slide: the scattered slide, a lattice (one kind of cell per row, set square), the rings of the arranged slide, the same rings wound into a spiral, or the current.
- **Music.** Kick: a ring of pressure runs out through the planes one after another, near to far, and each cell lights and pumps as it passes. Snare: spines and arms snap in, flower clusters close, some cells swap their colours and the wheels' two rings of panels trade colours for a moment. Mids: light runs along the ribs of the pennates, ciliates and wheels. Hats: single pores sparkle on every cell, on every plane. Bass: bodies swell harder and the centre wheel pumps with the bass as well as the kick. Radiolarians open and close like flowers on their own slow clock.

## Known weak points
- 8 Dec: compile and first draw on Direct3D rose to 13 to 16 s at HD 0 (was about 6 s); the plane loop needs slimming.
- Kick and highs are still the weakest inputs (about 15 per cent of the picture each at the 8 Dec check); hats rose to about 17.
- The 8 Dec version has not yet been checked at Native (HD 1) or on a real song.
- The spiral rosettes are small cells, so their arms only read when zoomed in; while a cell divides, its pattern is mirrored for a moment.
- Not tested on phones; compile times on Windows (Direct3D) varied a lot between runs.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
