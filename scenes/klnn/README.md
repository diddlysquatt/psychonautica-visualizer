# KLNN (`klnn`)

A journey through a Kleinian fractal tiled into an endless lattice of curling naves and shafts. The stone is set with leaded glass, enamel tiles, neon tracery and necklaces of pearls, in curated jewel palettes; near bays stand in deep colour over dark crevices and far bays dissolve into a glowing atmosphere. A camera director gives the journey destinations, and the music rebuilds the lattice itself as other districts.

## v29 (9 Dec pass): six fractal families
The owner's note: "if you can find some more ways to add a bit more variety to it too." The rose-window nave he knows is untouched and is home; the journey now also travels through five other Kleinian families. The group's generators stay (the box reflections and the sphere inversion); what changes is the seed shape the group carries round, and a twist after each inversion:
- 0 rose nave (home): discs and saddles, the stained glass, tracery, pearls and enamel as before.
- 1 Schottky pearls: a thin shell on every inversion sphere, so the lattice is nested beaded spheres. Dress: courses of beads round every sphere, a cabochon jewel at each pole (the fixed points), seed pearls between, and a flat ground whose hue alternates level by level. Palettes nacre (periwinkle, champagne, rose) and black pearl (teal, orchid, gold).
- 2 Apollonian sheets (out of the rotation since the second 9 Dec review, and their dress removed: they read as one hue): a plane through every centre, carried round into gasket walls of circles inside circles. Dress: a packing of circles in circles (big and small), each with an ink ring and a jewel at its heart. Palettes lapis (ultramarine, gold, vermilion) and obsidian fire (red, amber, turquoise).
- 3 Riley chains (out of the rotation since the 9 Dec review; kept in the code for the double spirals): a ring tube on every rim, so the lattice is chains of linked rings. Dress: gold and enamel links, alternate links face-on and edge-on. Palettes emerald and ruby, garnet and ice.
- 4 quasi-Fuchsian curls: the nave twisted after each inversion, so every level curls. Dress: bands winding on one spiral arm, each carrying a line of script (dashes and dots). Palettes peacock, tourmaline.
- 5 double spirals (Grandma's-recipe style): half discs, half rings on a screw (a twist and a slide), so the nesting winds into double spirals. Dress: two-armed spiral bands with script, and chain links. Palettes fire opal, aurora.

How they change (v29c): a new family is chosen when a slow sweep starts (a section of the music, or the 16-bar palette turn) and is built by that sweep's front, from the vanishing point toward the camera over four seconds, together with its palette (never a cut). The nave holds at least 32 seconds; a visit elsewhere lasts about 21 seconds (plus the grow-in) and always comes home, never two other families running; home is about three quarters of the time. The three visited families (pearls, curls, double spirals) come round in a shuffled order. As a new family arrives the camera turns to a new subject. The trumpets and rosettes (the old structure excursions) only happen at home.

Home variations (v29c): home is no longer identical every time it returns. It comes back as one of four versions of the same group, its parameters slid a modest way and glided in over about three seconds: the classic nave, taller pointed vaults (a slide of +.05 along z after each inversion, rims +.05), a rounder domed nave (slide -.05, inversion +.02, rims -.02, discs thicker), and a tighter filigree (inversion +.05, rims -.04, discs thinner). The classic is favoured on a return (40%), and a long stay at home can turn to another version on a section. Two more home palettes join the eight: rose quartz (rose, teal, gold) and citrine (gold, cornflower, emerald). The camera's clearance model carries the same parameters.

Lead's reviews, 9 Dec. Round 2: the Riley chains were out (big flat blobs, empty black, soft gradients); their linked rings and gold links live on inside the double spirals. Round 3: the cure for haze had gone too far (black blotches in the curls, a dead dark centre in the spirals, sheets orange on black only). Now nothing away from home falls into black or haze: where the curls' and spirals' bands get too small, the next-coarser level takes over (bands four times wider, each a flat jewel tone with an ink keyline); where even those are too small, and wherever depth falls away (fog and missed rays alike), the family's backdrop shows: flat jewel bands with ink keylines and a gold thread winding on a log spiral into the vanishing point (six starts for the double spirals, three for the curls, rings for the pearls), finer toward the centre, lifted by the bass. The sheets are out (three strong families beat four uneven ones). The light on the ornament is flat (no soft shading gradients), and the finest fractal level stops a step earlier away from home (no middle-distance speckle).

Music, all families: the kick sends a pulse down the nesting levels in order (big to small, once a beat); each snare turns alternate generations of the dress one notch (odd and even generations opposite ways, gliding over a quarter second); the hats sparkle the smallest level still drawn (beads, jewels, circle hearts, link rims, script); the mids run colour along the chains, courses and bands; the bass still breathes the lace (the openings, the rims and the inversion size) and lights the fills. Every pattern is drawn in the surface's own conformal coordinates and fades out by its size in pixels, so far levels do not speckle.

Framings: every family has the zoom ladder (0.15 risen over the lattice, 0.6 home, 2.5 close) and folds; the pearls and spirals make strong mandalas in a fold. Cost (9 Dec, 1920x1080 at HD 1, median wall time per frame, same run): the classic nave 39.4 ms before, 42.0 after (+6.6%; against the earlier 38.9 baseline +8%); the home variations 41.4 to 43.1; pearls 35.7, curls 43.8, double spirals 43.0. The family code sits behind a uniform branch and the shadow, occlusion and reflection rays use a light copy of the distance estimate without the families' seed shapes, but its presence in the shader still costs home a few percent (measured: about 2 ms from the dress code, 1 to 2 ms from the seed shapes, though neither runs at home). Compile and first draw grew: HD 0 at 1152x648 7.9 s, HD 1 14.5 s (5.4 s and 8.2 s before this round).

Known weak points of v29: the music check's 16-second test track never leaves home, so the families' own music responses were judged by eye on forced frames, not measured; near pearls are big smooth spheres with a flat ground (bold beads, but plainer than the nave); the backdrop is drawn by view direction, so it does not move with the surfaces' own structure; home at HD 1 is still about 7% slower than before the families, and HD 0 first draw is close to the 8 s guide.

## v28 (25 Nov pass)
The 22 Nov version (the one the owner loved) is the base again. A 25 Nov rework had changed it: it replaced all eight palettes with one cyan, gold and amber family, slowed or softened every reaction (drop leap 0.4 s to 1.8 s, snare and kick lights 15 to 40 percent weaker), faded the glass, tracery, pearls and enamel out beyond a few bays, added a wide veil of sunbeams and an axial mist, made the corridors wider, held each camera shot 8 to 12 bars instead of 4, removed the side and vault shots (gaze kept within 25 degrees of the nave), softened the camera springs by half and removed the build corkscrew. That is the "camera just goes through" he saw. Kept from it: camera-up that also works on a climb (so the walker can climb shafts as well as plunge), and the use of impacts and sections (the 22 Nov version only transformed on drops, which many songs never produce).

## Pass of 28 Nov 2026
Nothing in the shader changed in the end. Three things were tried and undone:
- Drifting dust motes in the light, and a domed highlight on the stone at the base tier: neither showed in the renders (well under 1 percent of the picture changed).
- A stronger depth cue (the air thickening beyond the nearest two bays): it showed, but it lowered all six music-response numbers a little (the far bays answer the music too), so it went back out under the rule that those numbers must not fall.
Sub-scenes and bands were already there: five districts of the same fractal room (the lattice is rebuilt by the music), and bass, mids and highs each drive their own part (see How it moves with the music).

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
