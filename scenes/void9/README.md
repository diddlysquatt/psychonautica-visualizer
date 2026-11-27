# VOID 9 (`void9`)

An endless stained-glass cathedral, and you are an ant in it. Colossal naves run in a grid and meet at crossings; the blocks between them hold pier forests, light-wells, rotundas and rose-window walls. The cathedral is stacked in levels joined by lantern towers and wells, and its top level is a citadel of open courts under a psychedelic sky.

## How it moves with the music
- Beat: the camera passes one bay (one gilded arch) per beat. Every two bars it reaches a crossing and goes straight on, turns, climbs a lantern into the level above or dives a well into the level below.
- Spectrum: the clerestory windows play the mids, the tiny lamps of the galleries play the presence band, and each transverse arch carries an equaliser of lamps with bass at the floor and treble at the apex.
- Sub and bass: pour shafts of coloured light down through the windows.
- Kick and snare: each sends a wave of light along the nave.
- The portcullises in the halls' crossing arches are gilt bronze with a jewel lamp at every crossing of the bars (bass and the kick's wave light them); they were black iron, and their black bars cut across the mirror.
- Hats and highs: sparkle the stars and jewels of the sky and the fine lamps.
- Builds: the route climbs and the light shafts thicken.
- Breakdowns: the route dives, and the stone goes half dark so that glass, lamps and shafts carry the picture.
- Drops: the glass changes, the shafts blaze, and the camera plays one of three moves in turn (a barrel roll, a sideways sweep, a rise to the vault).
- Phrases: a new camera shot every four bars and a new glass palette every eight; now and then a blackout nave, a storm of shafts, a rainbow cascade along the arches, or a flight out over the roofs.

## Dark, fire-lit, jewel colour in the light (Nov 23)
- The colour lives in what burns: stained glass, lamps, fire, lit windows, banners, the music's own light. Stone, paint and gilt reflect a darker, slightly greyer light, the city has a dusk sun and a night sky, the far air is a dark dusk, and the lowest tones sink toward black, so the carving reads against ink (the check's ink went from 13% to about 38%).
- The kick's light on the stone is now only its narrow travelling ring: the broad wash behind it painted every wall orange on every kick and was most of the old flood.
- The lattice glass is jewelled: most quarries deep, about one in three burning, heavier leads; the medallions stand out of it. The painted walls and piers glow less with the bands (the glass carries them).
- In true silence (and the first frames of a visit) the band levels the scene reads rest at a quiet level, so a visit opens lit.

## Life and variety (Nov 22-23)
- The quarters differ: in the spire quarter the arcade openings that are not lit windows are belfries whose gilt bells swing out on every kick and settle; in the tower quarter one register in six is a ring of clock faces whose minute hand sweeps once a bar and hour hand once a phrase; in the dome quarter swags of lanterns hang round the drums, lit by the highs; the old town keeps its painted registers.
- Every second crossing of the citadel's courts is a market: stalls under striped awnings, a lamp at each corner (highs). Processions of cloaked torch-bearers walk the courts in two lanes, and the watch walks every wall walk inside the parapet; their torches flare on the beat.
- Chimney smoke and incense rise from about every second block over the citadel, leaning in the wind, dark and lit warm from below.
- The banners circling the towers ripple with the mids and swing with the bass; the braziers flare on the kick.

## Life, fire and the shafts (Nov 22)
- The citadel lives: about half the keeps' arcade openings are windows burning with fire-light from within (each flickers on its own; the low mids feed them), some with a figure standing against the light; on one register in four a ring of heraldic banners circles the tower (each its own speed and way round), rippling, swung by the bass, their cloth lit by the mids; every third merlon of the parapets carries a burning brazier (bass).
- The great halls are fire-lit: four torches on gilt cups ring every pier under the arcade capitals, each flickering on its own and leaping with the bass, and each throws a warm pool of light on the stone round it.
- The lantern shafts (the tunnel the zoom journey drops through) are towers of stained glass: four tiers of lancets per level on each of the eight faces, a mosaic of jewel quarries with gold-ringed roundels, gilt frames and ribs, dark masonry between. Faces and tiers play the eight bands round and down the shaft, light runs down the ribs on the highs, a ring of lamps under every tier chases round, and every kick drops a ring of light down the shaft ahead of the camera.
- Colour is held back a little: less chroma lift over the open city, a darker colour wash on its stone, a calmer resting glow on the keeps' painted registers, and a soft knee that eases only the brightest light (hue kept).

## Zoom: a journey (Nov 22)
- Zooming out (below 1) works as before: the camera trails back along its route, rises over the vault, and the vault is cut away until the city is seen from above. Below the wheel's own end (which a mirrored or folded view reaches) it keeps rising over the city a little further and tilts onto it, so a folded view can scroll out and see more.
- Zooming in (above 1.04) no longer narrows the lens onto one arch. The wheel leads the camera forward along its own route, which is laid out as a cycle of shafts while the wheel is in: it steers to the nearest lantern, drops straight down the shaft into the great hall, climbs the next lantern and comes out among the citadel's towers on the far side (at about 2.2, which a mirrored view still reaches), then flies on through the citadel (to 2.5). The wheel is shared out by stage, not by beats: the shafts get the longest stretch, then the hall and the far citadel, then the approach, so a sweep is a voyage; a drop heading along a street comes out turned onto the lantern's own column, so the climb is at the next crossing. The same path forward and back, so the wheel scrubs down and up through the worlds; zoom back under 1.04 and the route goes its own way again, and the next zoom-in lays out a new path.
- The Auto Show's framing stays under 1 (close `0.9`), so its camera never takes the journey.
- (Nov 26 camera audit) A 25 Nov edit had replaced this camera with a slow, optical-only one: travel at about 0.6 of a bay per beat, the zoom journey and the cutaway gone (zoom 0.15 and 0.2 looked the same as home), shots and viewpoint changes held twice as long, drop moves halved, the first roof flight removed. The 22 Nov camera, route and zoom code (`entry.js` camera part, `helpers.js`) is back exactly as above; that edit's light and music envelopes (kick, shafts, glass, blackout, palette fades, the calmer city-rise cadence) and its shader changes are kept.

## Framings (Auto Show)
- far (`0.2`): the camera rises above a cutaway of the building and tilts down, so most of the cathedral is in view.
- home (`0.5`): pulled back along the nave and up toward the vault, with a wider lens.
- close (`0.9`): near the scene's own ride down the nave.
- kaleidoscope: folds in about 30% of visits; best folds 1 (the left-right mirror) and 8; acceptable 2 (the four-way mirror), 4, 6, 12.

## Cost
Heavy (`cost: 2.2`), with one of the longest shaders of the built-in scenes; first draw at the base tier on Windows (Direct3D) is near the project's limit and varies a lot. The shader has many blocks gated behind the higher tiers (`#if HD>=1`), including miniature ornament on the citadel's towers at the top tiers.

## Known weak points
- Warm palettes fill the frame with red and orange.
- The rose-window wall on a close pass at a snare is a large red field.
- The wide view over the citadel is busy from frame to frame.
- Compile time on Direct3D is over the 8 s guide (about 14 to 18 s on the test machine, noisy) and was before this pass too.
- The zoom journey has to reach a lantern first (one crossing in three along a street), so the first part of the wheel can still fly a few crossings through the citadel before the drop.
- New building kinds are only drawn in the paint and on the floors (bells, clocks, lanterns, markets, figures); there are no new solid shapes (aqueducts, gatehouses, lantern trees), which would cost compile time and frame rate. The figures are small from the higher citadel shots.
- In the low-resolution check sheet some lit walls still read as flat orange; at full resolution their pattern and dark ground show.
- Seen from far above while the route is in the halls, the cut halls can read as a flat coloured plan rather than a city.
- Camera clearance past the great keeps and the floating castles was reasoned from the geometry, not traced.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
