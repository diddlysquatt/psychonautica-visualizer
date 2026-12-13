# LED 06 (`lattice`)

A flight through a hyperbolic honeycomb. The edges of the cells are LED tubes, the corners are bulbs, and the faces are stained-glass membranes that carry their own smaller tilings. The cells shrink toward a sphere at infinity, an endless regress in every direction, and the flight never ends.

The flight is a ride (v24, 8 Dec 2026): the camera follows a rail through the centre ring of every face it crosses, meets each face head on and dead straight, and does all of its turning in the open middle of a cell, facing into the turn and banking with it. A section takes about twice as long as before. The rail is rebuilt from the honeycomb's exact symmetries every frame, so it can no longer drift into the tubes (before, rounding drifted it off the honeycomb within a minute or two and the camera flew through bars).

On desktop, a new section of music chooses a straight run, a bank around a column of lights, a spiralling climb, a dive through a lower ring or a glide alongside a wall. The choice takes account of the balance of the bands, the density and the energy of the section. A turn starts at the next free cell, so the ring already in view stays on course. Tetrahedral cells have no opposite face and take the shallowest turns available on a straight run. After twelve bars without a new cue the original flight director takes over again. Phones keep the original ride.

At Native quality and above, the four districts have matching fixtures on the instrument rims and rails. Look for chevrons, double strips, round lenses and diamonds. The mids send a ripple out through the meters. High notes send a chase around the outer sockets, while kicks run along the tubes. The recessed fixtures fade out as they shrink into the distance.

## How it moves with the music
- Kick: the flight surges forward, and a ripple of light restarts from the kick and runs outward along the tubes.
- Snare: flashes the lines of the membranes, the jewel rims, the engraved scales of the ring instruments and every other diode on the bars.
- Hats and highs: twinkle the diodes on the membranes and on the bars and brighten the ornament in the glass.
- Spectrum: the LED matrices on the membranes read the live spectrum, and each of four band pairs fires its own lights on its onsets.
- Ring instruments (v24): round every jewel a circular display of fine LED bars on an ink plate: in each mirror wedge bar k is band k (sub to air), with LED pips, peak-hold ticks that fall slowly, engraved scale marks and an inner beat row that fills through the bar. Some rings are level meters instead. The centre ring of each face, the one the flight goes through, is larger and its jewel is open, a portal.
- Tubes (v25): at the home framing a thin bar shows its diode pattern over its whole width (before, only a sub-pixel core lit), neuron pulses light the whole width, and the hats twinkle some of its diodes. The bar glass has one clean highlight line and a soft rim instead of a marched reflection.
- Bars (v26): with the mirror gone the bars carry their own light: two bright edge lines along a near bar and a soft body glow (in the hue the mirror used to give them), breathing with the band, flaring as the neuron pulse passes and on the snare, with diode slots that sparkle on the hats. The lattice reads close up again without the shards.
- Tubes (v24): a third thinner; close up a dark machined body with inlaid light channels on both flanks (another hue family) that carry the node-to-node firing and a data stream running with the level, segment collars with lit rims at the joints, studs that twinkle on the hats.
- Bars: a small twist about the line of sight on every other bar, alternating sides, eased in and out.
- Regions (v25, 10 Dec 2026): every section of the song (or after 24 bars without one) the ride enters a new region of the lattice. A soft wave of light closes in from the far distance over about eight seconds; behind it the world has the new region's character: its own membrane tiling, colour set, bar ornament (beads; a level meter of dashes lit out from each node as far as the band reaches; beads in two alternating colours; a twisted stripe), ring ornament (thin bars of seven pips; wide arcs of four, so the rings read as concentric segmented meters; round LED dots; tapered spikes) and firing pattern (one pulse with a tail; a train of three; a long comet; a twin pulse). Four regions; a visit opens in the classic one. One continuous world, never a cut.
- Sections (every 16 bars): the rail changes its way of moving (wander, a corridor of lined-up rings, a slalom with a turn in every cell; a build runs the corridor), and now and then an open hall where the membranes thin so the far lattice shows.
- Builds: every diode becomes an equaliser, the ripples run faster and the membranes thicken.
- Drops: the membranes thin out so the view bursts open, with a bigger twist; about half the drops reboot the honeycomb into a new one.

## Framings (Auto Show)
- far, home and close are all `0.55`: the Auto Show never zooms this scene. It flies itself along a rail that threads the open cells. Zooming in with the wheel moves the camera itself ahead along the same rail (it used to jitter back and forth there: the look-ahead lost a little distance at each cell wall).
- kaleidoscope: folds in about 25% of visits; best folds 6, 12; acceptable 1 (the left-right mirror), 2 (the four-way mirror), 8. Folded, the starburst corners become star mandalas; unfolded is the main look.

## Cost
Heavy (`cost: 2.4`). Native quality and above (`#if HD>=1`) add more remembered membranes and a nested micro lattice of diodes in every tile; from the Cinema tier the foam at the sphere at infinity resolves into diodes. (v25: the marched reflection bounce of the Native tier is retired. Its mirror images broke into ragged glass shards beside the bars, and it took about 40% of the frame.)
Measured 10 Dec on the RTX 5060 (D3D11), 1920x1080 HD 1, median / 90th percentile frame time, before (8 Dec) and after: zoom 0.55 17.0 / 18.9 to about 10.5 / 11.5 ms, 1.5 18.8 / 21.3 to about 11 / 11.5 ms, 2.5 20.1 / 24.8 to about 11.5 / 12.5 ms (medians from three runs; one run on a busy machine had a few hitches). The old 2.5 alternated between about 15 ms and 22 to 27 ms as the camera crossed each cell, which on a 60 Hz screen is the "smooth for a second, then choppy" he saw. The camera path itself has no stepping (checked frame by frame at 30 fps, zoom 0.55, 1.5 and 2.5). Compile on D3D11 about 7 to 8 s at HD 0 (was 7.5 s) and 6 to 9 s at HD 1 (was 14 to 21 s); it varies with what else the machine is doing.

## Known weak points
- A kaleidoscope fold at the default zoom can land on a patch of plain near glass or open-cell light and leave a mostly empty frame.
- Folded and zoomed far out, the nebula filaments are large and brighter than intended.
- The globes are simple: a diode grid on a dark ball.
- The reboot and the set pieces were not filmed with the newest elements on screen.
- The ring instruments are mirrored in every wedge (bar k is band k on both sides of a mirror line), and the peak-hold follows the engine's eight smoothed bands, so the ticks fall smoothly rather than snapping.
- Far membranes carry many small instrument rings; in a dense face that is busy.
- The tube's light channels and studs read only close up (zoomed in or passing a bar); at the default zoom a tube is a thin dark line with a lit edge.
- Regions change the lattice's character but not the honeycomb itself (cell shape in the strict sense changes only on a reboot, which still goes through a short blackout).
- The region front is spherical round the camera (it closes in from all sides), not a gate on the rail ahead.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
