# KLNN (`klnn`)

A journey through a Kleinian fractal tiled into an endless lattice of curling naves and shafts. The stone is set with leaded glass, enamel tiles, neon tracery and necklaces of pearls, in curated jewel palettes; near bays stand in deep colour over dark crevices and far bays dissolve into a glowing atmosphere. A camera director gives the journey destinations, and the music rebuilds the lattice itself as other districts.

## v28 (25 Nov pass)
The 22 Nov version (the one the owner loved) is the base again. A 25 Nov rework had changed it: it replaced all eight palettes with one cyan, gold and amber family, slowed or softened every reaction (drop leap 0.4 s to 1.8 s, snare and kick lights 15 to 40 percent weaker), faded the glass, tracery, pearls and enamel out beyond a few bays, added a wide veil of sunbeams and an axial mist, made the corridors wider, held each camera shot 8 to 12 bars instead of 4, removed the side and vault shots (gaze kept within 25 degrees of the nave), softened the camera springs by half and removed the build corkscrew. That is the "camera just goes through" he saw. Kept from it: camera-up that also works on a climb (so the walker can climb shafts as well as plunge), and the use of impacts and sections (the 22 Nov version only transformed on drops, which many songs never produce).

## The camera (the director)
Held, composed views are the main state; travel is the short connecting move between them (2 to 4 bars).
- Lookout (most of the time, 6 to 8 bars): the camera glides into the next crossing, slows to a stop and faces a subject: a wall of rose windows (held while the kicks punch the windows open and the snare rings cross it), a three-quarter view past the tracery, up through the crossing, or the nave itself framed by its windows (creeping forward). Every 4 bars it turns to the next subject, with a slow turn of the head. An impact does not break a lookout: the window bursts in front of the camera.
- Travel: the nave centred or a glide along a wall (windows framing the view); a sideways shot tracks slowly along the tracery bands.
- Shaft: at the next junction it turns into a shaft and plunges or climbs through the vaults (moderate speed).
- Sprint: rare, two bars, only in a loud stretch.
- A build winds the camera into a corkscrew; afterwards it settles upright. A breakdown idles.
- It moves with the beat: a very small dip on the kick and nod on the snare, through springs (never a shake).
- Zoom: 2.5 narrows the lens and leans the gaze onto the nearer wall; 1 is the scene's own lens; down to 0.6 the lens widens (0.6 to 0.72 used to be a dead zone); below 0.6 the camera rises into the lattice and turns across it.

## How it moves with the music
- Kick: a ring of light runs away down the nave on every beat, brightest on the kick; the rose-window rims punch open a little; the bezels and linework light.
- Snare: a ring of the other edge colour rushes from the far nave at the camera; alternate panes and tiles swap colours; the rims flare.
- Hats: the neon rings, spokes and rings of half the rose windows tick on each sixteenth; the jewel crust twinkles.
- Bass: the fractal breathes (inversion size, rims, the openings in the great discs); the panes glow from behind.
- Mids and highs: the mids drive the linework and light their panes; highs set the glass glittering. Tiles, pearls and cabochons each play their own band of the spectrum.
- Sections: a new district (rose nave, lace, bastion, open crossings, filigree: inversion size, rims, disc thickness) is built from the vanishing point toward the camera behind the sweep of a new palette; sometimes the structure family morphs too (the rose-window nave is home: trumpets and rosettes are short excursions that come back); the camera changes what it is doing.
- Impacts and drops: the inversion leaps through a spring in under half a second, a new district sweeps in fast, the rims flare; travelling, the camera takes a bold new shot.
- Every 16 bars a new palette (always crossing between warm and cool; amethyst, the most purple, only ever opens a visit, and malachite and copper now have mint and aqua light instead of violet); rare eclipses (two bars where the stone goes dark and only the neon burns).

## Framings (Auto Show)
- far (`0.5`): the widest lens with a slight lift.
- home (`0.6`): the journey, at a wide lens.
- close (`1`): the scene's own lens, closer to the tracery and glass.
- kaleidoscope: folds in about 50% of visits; best 6, 8, 12; acceptable 1, 5, 16.
- `evolves: true`: the scene changes its own structure, so the engine does not mutate it.
- Effects: trails 0.3, warp 0.15, bloom 0.55, chroma 0.2 and short feedback trails of its own (the 3D defaults smeared fast travel into streaks).

## Cost
Heavy (`cost: 2.4`). Native quality and above (`#if HD>=1`) add real shadow rays toward the far light, domed glass and enamel with moving highlights, smaller figures nested inside every figure, and at the top tiers a glossy reflection.

## The great hall (switched off, v27)
The shader still holds a "great hall" (`KHALL 1`, an elliptic vault carved through the lattice when zoomed out). Its far walls are a mosaic of flat colour blocks, which is why it stays off; zoomed out, the camera rises into the lattice itself instead. With `KHALL 0` the hall's spare uniforms carry the snare ring's phase (`uM1[1].z`) and the outgoing district's inversion size (integer part of `uP3.z`).

## Known weak points
- The trumpet and rosette families keep soft shading across each rib (lighting, not linework); they are now short excursions.
- Deep down the nave the lattice still reads as fine speckle at mid-distance; the far level of detail now stops earlier there.
- The risen views (zoom below about 0.5) are busy; they are reached only by hand or on the Auto Show's far visits.
- The first frame of a visit can be a dark red before the lights come up.

## Files
`scene.glsl` (shader), `helpers.js` (walker, districts, shots, JavaScript helpers), `entry.js` (the scene object and the director), `scene.json` (name, credits, Auto Show rows).
