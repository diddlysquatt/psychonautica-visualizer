# Elf (`cathedral`)

A flight through a self-similar gothic temple: naves, aisles and octagonal light shafts that repeat at one third the scale, level after level. A route director strings together processions down naves, spiral climbs round shafts, orbits of domed crossings, low passes over the bridges that span the great wells and dives into a smaller copy of the temple. Six jewelled elves live in the rooms and greet the camera as it passes.

## Pass of 25 Nov 2026 (what changed)
- The camera, elves and feedback are the 22 Nov version again (an edit of 25 Nov had cut the elves to three, shrunk them, taken their dance off the beat, flattened the travel surge, pushed the route into the great halls and dives most of the time and added a snap that popped the camera); the improvements below are built on the 22 Nov code.
- The bridges (the "plus signs" seen from above) are paved with self-similar leaded stained glass instead of a plain stone plate with hairlines; see below.
- Eight curated stained-glass palettes, one per song section: each stone has a rich tone of its own (teal slate, sea blue, olive bronze, deep teal, forest, deep blue, sienna, jade; seams vermilion, amber, teal, ice, amber, flame, emerald, flame; glass sapphire, emerald, ruby, ruby, ice, turquoise, sapphire, amethyst) whose hue is opposite the accent that draws the seams, and the wall's stained-glass panels glow from within in the glass colour, the lamps are warm (gold-leaning), so two jewel lights never sum to a grey-violet cast. Engraved runes, seals and cogs give way to the pixel-sized marquetry and inlay when they would be more than about 45 pixels across (no big flat gold glyphs on near walls).
- Sharper: far seams keep half their line (the 25 Nov edit faded them with distance, which softened the far arcades), rune and seal strokes are finer.
- Compile time: the elves are composited far to near without indexed arrays (a selection over the six planes), which took several seconds off the Direct3D compile.

## The camera
- The explorer travels briskly between the sights and slows into them: round a dome (held view of the crossing and its vault), over a bridge (eyes on the crossing), up a shaft (eyes on the shaft's axis), along a gallery (looking across the hall). The pace eases in and out over about a second, and every beat still gives a small forward surge, so it is never one constant drift.
- An impact in the music lunges it forward (scaled by its strength); a drop gives the old burst of speed.
- Zoom 0.15 to 1 pulls the camera back and up behind the explorer as far as the stone allows; the route ahead is checked with the camera frame it will have there, so the pull-back retracts before a corner instead of snapping. Where the stone refuses part of the pull-back, the lens widens a little more, so every step of the wheel shows more of the temple. Zoom 1 to 2.5 narrows the lens. Zoomed out, the camera spring is softer (a crane move, not a twitch).
- At a dive's hop (the world re-expressed three times larger) the camera spring keeps going instead of resetting.

## How it moves with the music
Every part of the music has its own large job in the architecture, across the whole frame (the building plays the music; the camera never shakes):
- Kick: the wall panels of this beat's half pop a step brighter in accent and gold while the other half dips (they swap on the next beat); the arches light in procession down the nave (beat n of the bar lights the arches n bands ahead); the marquetry roses open; a ring of light runs down the nave; the beat's pulse runs out along the bridges' glass; the elves hop and land on it.
- Sub and bass: the glass panels of the walls and the floors swell with light from within; the seams of the great arches and the rib mouldings breathe; the lantern swells; the light down the shafts and the coloured beams of the great halls thicken.
- Mids: the vaults glow in the accent colour, the lit windows deep in the great walls open and flare, the seams of the camera's own level swell, the gilt outlines of half the marquetry stars light.
- Snare: every other bay flashes in its glass colour (the rest dims a touch), the windows flash, the gilt of the marquetry strikes, alternate figures of the bridge glass flash, the elves throw their arms up.
- Hats and highs: a glitter of jewel glints over the stone, the fine tracery and the gilt lines twinkle, motes of light spark in the incense, the gold beads of the bridge glass strike, the elves' halos brighten.
- Sections and impacts: a new jewel palette sweeps down the nave (the stone near the camera turns first, the far end last; fast on an impact) and the marquetry re-tiles at the new palette's panel size. Drops: a burst of speed, the lens opens wide.
- Quiet passages: the painted colour of the stone comes up gently as the lamps go down.
- The kick, the snare and the hats leave an after-glow of a quarter to a third of a second (eased in `entry.js` and sent with the lens in `p1.w`, six bits each), so the hits read as light in the stone rather than a one-frame flicker.

## The bridges (the plus signs)
A cross of bridges spans every great shaft at floor height; from above it reads as a plus. Their deck, underside and sides are paved with leaded stained glass: every panel holds a quatrefoil, star or lozenge in deep enamel with black leads and a gold bead, and the ground round each figure is paved again with panels a third the size, down to a few pixels. The panel size follows the pixel footprint, so at any distance and zoom the panels on screen are about 8 to 90 pixels across, like the marquetry around them. Coarse-scale ornament (wall inlay, seals, glints, chisel hatching) no longer lands on the bridges at their own giant scale.

## Framings (Auto Show)
- far (`0.25`): the camera pulls well back and up, the lens widens: the halls read as enormous.
- home (`0.5`): the default view of the journey, about one explorer-length behind.
- close (`1`): the scene's own default lens, riding the route through the naves.
- kaleidoscope: folds in about 40% of visits; best folds 1, 12, 8; acceptable 2, 6, 4. Folded, the vaults read as stained-glass rose windows.

## Cost
Heavy (`cost: 2.6`), among the most expensive built-in scenes, and slow to compile on Windows (Direct3D). Same-run browser compile, 26 Nov (two rounds; this machine swings by 2 s): High (HD 0) 22 Nov 12.4 / 10.6 s, 25 Nov 10.5 / 10.6 s, now 12.2 / 13.8 s; Native (HD 1) 22 Nov 21.9 / 23.1 s, 25 Nov 19.8 / 22.5 s, now 22.8 / 23.4 s. The Microsoft compiler alone: HD 0 8.3 / 7.9 / 8.0 s, HD 1 16.6 / 15.0 / 18.0 s. Rose windows, lanterns, the mirror ray, the far wall of leaded panes and finer star ornament are Native and above (`#if HD>=1`); the bridges are modelled in depth only from the Cinema tier up. The elves (about half of the compile) are composited without indexed arrays.

## Known weak points
- Compile time on Direct3D is the main risk of this scene: still well over the 8 s target, about the same as 22 Nov.
- The kick and the snare pump half the panels against the other half; on a long loud song this is bold by design (each hit changes a large share of the picture).
- The elves are flat figures facing the camera, shaded and layered but not modelled solids.
- At zoom 0.15 the pull-back is often blocked by the naves; the lens makes up for it, but the camera can still come close to the stone on sharp corners.
- A cross of bridges is still a cross from above (it is the geometry); it is now jewelled glass, not a plain plate.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers: route director, camera, residents), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
