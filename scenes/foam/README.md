# BB1LY (`foam`)

An endless dive through a self-similar foam of glassy bubble sheets. The walls carry rose windows (each one a petal rose, a spiral vortex or a sunburst of rays), lace, jewelled hearts with bezel rings, engraved rims (a hairline inside every rim with ink between) and tiny six-circle rosettes in the hearts of the large windows, lit by lanterns hidden in the gaps; the camera threads those gaps down into ever smaller levels and stops now and then to look at a wall of windows. Three related structures (foam, lattice, lace) grow out of one another during a visit. Small bubbles are jewels on ink: lit from the middle, dark toward the limb, with a spark at the centre on the highs.

Colour worlds (each two or three families with deep ink between, the lace and bezels a third of the way to the world's accent metal, so the windows sit in a setting): DEEP SEA (navy, teal, cyan, gold windows), EMBER (red, orange, gold, teal windows), EMERALD (emerald, sea green, violet, amber windows), ICE AND CORAL (ice, sky, coral, tangerine, mint windows), SAPPHIRE AND RUBY (sapphire, violet, ruby, gold windows), ACID (green, lime, violet, orange windows). Drops, sixteen-bar phrases and every new section move to the next world; the order alternates cool and warm.

## How it moves with the music
- Travel: the dive is locked to the music's pace through smoothed levels; it eases rather than lurching on each beat, and slows in breakdowns and while the camera looks at something.
- Bass: the whole foam swells on it (every bubble in view, on a slow spring), the big walls' lace and bezels light with it, the bezel ring round every heart rides outward on its spring, the crease rings thicken, and a band of light goes out through the depth every two beats.
- Kick: every bubble in view swells a step and settles (about 50 ms in, 250 ms out), the petals of every rose window open, the spirals and sunbursts are thrown a quarter pane round and back, the sunburst ring pushes out, and a thin ring runs from each heart to its rim. None of it moves the camera.
- Snare: sends a shell of light out through the foam, strikes the bezel rings, and kicks the spirals and sunbursts round a notch.
- Mids: the lace, the petals opening, the spirals winding tighter, the sunbursts' inner ring.
- Highs and hats: a spark in every small bubble, a thin ring flashing inside each small bubble's edge (hats and the presence band), star glints, pins in the windows' hearts, the finest lace.
- Builds: the route always dives, the lens narrows on the gap being threaded and the lace pulses on the eighths.
- Drops: the palette snaps to the next curated one behind a white-hot front of light, often a new structure grows out of the old one, and the windows' tracery family moves on a notch (it also moves at every new section, cross-fading over about three seconds).
- Phrases: every sixteen bars a palette crossfades in behind a softer front; rare events come between (a blackout where only the lines burn, a chase of colour stepping on every kick, x-ray glass, a sudden rise into a vast chamber).

## Camera
- It flies itself: window to window through the foam, with routes that change every eight bars (dive, cruise, rise, skim). Turning is an eased angular velocity; nothing is driven by a beat directly.
- Looking at things: every few bars the view turns (a soft two-second spring, at most about sixty degrees) to a stretch of wall seen nearly face on a few bubble-sizes away, closes in a little on it and dwells for two or three bars while the dive slows, then turns back to the way ahead. A drop sends the eye back at once.
- Zoom: in (above 1) is a narrower lens. Out (below 1) backs the eye a few bubble-sizes along the open path behind it (straight back and a little up, never through a sheet) and widens the lens into a stereographic fisheye, about 210 degrees across at 0.15, so the chamber curves round the eye. The old zoom-out swung the eye between eleven directions four times a second and stood it behind the walls with a near clip that cut them open; those cut sheets were the smeared layers floating over the picture.

## Framings (Auto Show)
- far (`0.3`): a wide fisheye of the chamber.
- home (`0.5`): the dive between the sheets, rose windows on the walls ahead.
- close (`0.8`): nearer the plain lens; lace and medallions large.
- Auto Show often folds these walls into rose windows. The preferred counts are 6, 12 and 8, with 4, 2 and 1 also available in its fold plan.

## Removed 8 Dec 2026 (owner's request: nothing floats over the foam)
The soap bubbles that drifted round the gap lanterns, the lanterns' drawn orbs (a core in a ring with eight turning rays), and the ring of lanterns with spokes to its centre (builds, drop bursts and a rare event). The lanterns still light the foam; their music went into the foam (lace pulse on builds, jewel rings on the hats).

## Polish 10 Dec 2026 (final pass before launch)
- Quiet and silence: nearly all of the foam's light is music-driven (the eight bands, the spectrum, the level), so the first frames of a song showed black windows with only their lines. While the overall level is low every band has a floor (0.45 in silence, gone by level 0.4), and the spectrum and the windows' inputs have floors too (the creases, seams and rims still take the raw spectrum, so the dust between the pearls does not light up). Side effect: the check's band numbers, measured against silence at level zero, fell for mids, highs, snare and hats.
- The milky veil: the fills kept only 55% of their colour (a grey-down meant to let the lines lead), the ICE AND CORAL world's ice was a pastel, the camera lantern was nearly white, and every tiny bubble's crease, its soft four-pixel halo and the silhouette sheen all rode the loud spectrum, so in a busy passage the pearls sat in a lilac haze. Fills now keep 80% of their colour a step deeper, the ice is a clear cyan, the lantern is tinted, the band light on creases belongs to the larger caps, the halo is half as wide and the sheen gain is lower.
- Small lattice lines: a disk's rim line never goes under about 1.6 pixels (it thickens with the footprint, with a one-pixel edge) and fades out by footprint before the disk is too small to hold it, so far lattice no longer shimmers into speckle.

## Cost
Heavy (`cost: 2.7`), the highest of the built-in scenes. High (HD 0) draws the bezel claws, the braid and the flutes where they are large enough to stay crisp, and one more level of nested medallions. Native quality and above (`#if HD>=1`) add the milled bezel edge, dentils and seed beads, a reflection bounce, marched shadows from the gap lanterns and soft shadow and occlusion from the camera lantern; the tiers above Native supersample.

## Known weak points
- The LACE species can show a wide sheet of lace in one colour.
- A held look at a wall can still carry a hitch of well under a degree now and then.
- Bubbles under about 30 pixels are plain jewels, with no motif.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
