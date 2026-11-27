# BOXX 7 (`boxx`)

An endless dive through boxes. Each box stands in the middle of its own small world, and its door opens onto the next world at one tenth the scale: a castle at sunset, a neon city, a toadstool forest, a clockwork yard, a crystal valley under an aurora, a candy land, a moon base, a pagoda village, a desert of pyramids, Rubik towers, a circuit-board city, a basalt field in lava, a coral reef, a library of giant books, sky islands, a snow forest, a cactus fiesta and a jack-in-the-box yard. Four more destinations complete the 22-world rotation. The moonlit castle rearranges the towers around observatories, glasshouses enclose a winter garden, bells swing between bronze piers, and striped airships hang over a harbour. Each entrance takes you into the next world's ground and sky. The live shuffle carries its remaining worlds into later visits.

## How it moves with the music
- Kick: a hop and a ring of light run out through the world, and the height wave of the stacks steps half a turn, so rows that stood tall sink as their neighbours rise.
- Bass: the bassline swells and lifts every structure; builds lift the city further, breakdowns lower it.
- Mids: fill the windows and lanterns, like an equaliser spread over the whole city.
- Snare: stacks burst apart and settle again.
- Hats and highs: lids and flaps flip open, the avenue's chase lights step forward one place per hat, and stars, sparks and rims light up.
- Dive speed: about one world per four bars on the beat, faster when the music is loud, slower when it is quiet.
- Drops, strong arrivals and section changes: a drop crashes the camera through the next door and bursts everything wide; arrivals and section changes re-form the height wave into a new figure (rings, rows, columns or diagonals).
- Phrase lines (sometimes, when not pulled out): the camera pulls back out of the world, half a level or a whole one, so the world shows as a box in the one around it, then dives back in. It is one timed move: up over five beats, a beat to look, down over eight.
- City: a third of the windows burn all night in three colours, neon tubes run up the middle of the faces and their dashes climb on the beat, and each tower has a neon crown on the highs.
- Candy land: the lollipop and gumdrop swirls turn and the cane stripes climb on every second beat; sugar crystals glint on the hats.
- Lava field: every basalt column top is a dark crusted platform ringed by a molten lip that flares with the kick; only some joints in the sides glow.

## Framings (Auto Show)
- far (`0.15`): the world sits as a plate in a city of boxes that runs to the horizon under its own sky.
- home (`0.4`): the world, its skyline and its sky.
- close (`0.9`): the fine work: windows, friezes and the details of the buildings.
- Auto Show keeps the doorway and horizon unfolded throughout the dive. The hinged door completes its swing early in the approach.

## The camera through the doors (Nov 22)
- The camera always looks a little further down its own path, so the next doorway stays in the middle of the picture at every zoom (zoomed in, the narrow lens used to let the doorway slide off the top of the frame).
- Pulled out, the arc over the world is a glide: its height is capped by the distance still to fly to the door (steeper far from the door, about 40 degrees and then level for the last stretch, so the far view still rises high over the world), so the camera comes down early and lines up with the opening instead of dropping onto the lid at the last moment.
- Zoomed in, the camera rides a little less low, so it passes through the lower middle of the doorway rather than just over the sill.
- The zoom never changes the travel: it only moves the camera inside the current world.

## Cost
Medium (`cost: 1.6`). The shader is long and its compile on Windows (Direct3D) is fragile: small changes inside the outer march can make the base tier compile many times slower. More detail is gated behind the Native quality tier and above (`#if HD>=1`).

## Known weak points
- The far ground of every world fades into the horizon by its distance from the eye (it used to fade from the point where the ray left the world's walls, which showed the walls as a block cut into the moon's horizon).
- Far away, each Rubik cube face settles into one colour instead of a confetti of sticker cells.
- Several worlds use a distant skyline of stacked boxes. Compare the mushroom and snow silhouettes when changing their backdrops. The moon base uses an open lunar horizon and omits the city outskirts.
- The sky islands world is loud and busy in pink, orange and violet.
- Hats are the weakest band: they change only one or two percent of the frame.
- The circuit-board world is the darkest.
- The repaint on a section change was written but not seen landing on a real section change.
- Never hold very close (about 2.5): the view becomes a wall of the box face.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
