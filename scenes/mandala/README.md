# DALA62 (`mandala`)

A fractal mandala. The camera dives into a repelling cycle of a Multibrot-family Julia set (z^n + c with c just outside, or for glass visits just inside, the connectedness locus), whose surroundings are leaded like stained glass: field lines, rings of panes, gems and rose windows. Now and then it surfaces to show a whole cathedral wall of medallions round the set.

## The endless dive (v25)
- The dive goes all the way in and never has to turn round. Near a repelling periodic point z0 of period p the set repeats itself: one period of the map z -> z^n + c magnifies the neighbourhood of z0 by the cycle's multiplier lambda (size L, turn arg), so the view one period deeper is the same view, L times smaller and turned by arg.
- The dive keeps its depth Z in e-folds; the screen is z = z0 + lambda^-T (A v) with T = Z / ln L periods. The shader iterates the first p * floor(T) steps as an exact perturbation around the stored cycle points, so precision stays relative to the view however deep it is.
- Once the view is at least ~4000 times below the set (Kw periods, at most 64 deep steps) the dive re-anchors: Z drops by ln L and the deep steps by p. The picture is the same before and after (the linearised copy matches the true one to well under a pixel), and every orbit-counted pattern (gem generations, satellite twinkle, colour on the set) is unwrapped by the re-anchor count, so the arrival is seamless and the dive can go on for ever. Coordinates never grow.
- Dive cycles with multipliers above ~7 are marked down: their copies sit so far apart that the frame showed one small copy in empty field most of each period (why v24 turned the dive round). The camera also leans, in the dive's own turning frame, toward where the dust is (found twice a second, eased).
- The owner's zoom (0.15 .. 2.5) is a plain camera move on top of the dive; pulling the wheel out holds the dive while the hand moves.

## How it moves with the music
- Beat: the dive advances in beat surges; the whole mandala turns a few degrees per beat and the rings stream outward with it.
- Bass: pushes the dive deeper (smoothed), breathes the set (sparser on the bass), swells the scale a little, counter-rotates the rings; with the kick it lengthens the filaments.
- Kick: steps the colour phase so stripes and bands of light slide into the dust, pumps the scale, sends a ring of light through the bands; the girdles of the gems flash.
- Mids: keep the colour phase moving and swell the field-line ribbons back toward full width; the middle generation of gems blooms.
- Snare: steps the mandala round a few degrees, launches a ripple from the set across the field lines, swings the light.
- Hats and highs: lengthen the filaments, choose which satellite gems twinkle, brighten glints and fine engraving.
- Spectrum: each band swells its own generation of gems; outer escape rings carry the bass, rings hugging the set the treble.
- Builds and tension: the dive speeds up while the turn holds still and the picture draws in a little (a held breath); the arrival releases it.
- Arrivals (impact .6 and up): a cut on the beat to another place in the set, landing already deep in its dive; after 16 bars of one family, half of these cuts bring a new family (another power, so another symmetry order; sometimes dust, sometimes stained glass).
- New sections: the mandala swings its turn the other way. After a long dive a new section surfaces to the cathedral half the time (and a family that has played 24 bars is replaced on a bar line while the cathedral is up); otherwise the camera only breathes out two or three times and falls back in where it was. Breakdowns always surface; builds close the cathedral back in.
- Drops: a cut, right on the beat, to a new stretch of the boundary, then a bloom outward from it.

## Colour (v25)
Detail reads through the colour: narrower field-line ribbons with deep ink between them, a tighter filament glow that no longer merges neighbouring grains into one flat blob, a darker on-set colour, less zoomed-out fill, quieter field engraving, gems that fill much of the frame showing more of the detail inside them, and a little less trail and glow echo (cuts clear them harder, so the old frame never lingers as a soft veil). The kick and the bass swell the filaments instead of flooding them with light; the vocal / lead range runs beads of light along the ribbons instead of washing them.

## Framings (Auto Show)
- far (`0.4`): the set small among rings of panes and rose windows (when surfaced), or a wide view of the dive.
- home (`0.7`): the set with its near glass and field lines; deep in the dive, its self-similar copies.
- close (`1.1`): the boundary itself, spiral by spiral.
- kaleidoscope: unchanged rows (`show` in scene.json). A fold centres the dive as a jewel star, and the wall of medallions folds into full mandalas.
- The scene changes its own formation (`evolves: true`), so the engine no longer replaces the visit every 16 bars (that restarted the dive from the top each time).

## Cost
Medium (`cost: 1.6`). Native quality and above (`#if HD>=1`) add painted linework on the glass, cabochon-cut petals and bosses that take the turning light, finer engraving, relief shadows and multi-sampling.

## Known weak points
- The wall of glass is dense: at small sizes a busy frame can read as pattern rather than as roses.
- Where the size of the panes changes, two lattices cross-fade and the roses double for a short stretch; on the higher-power sets the pane size jumps at each band edge.
- As c walks along the boundary the cycle's multiplier can drift above 7 again for a while; the lean toward the dust keeps those frames full, but they are the sparsest of the dive.
- Views inside a slow basin follow polygon-shaped rings and are the least elegant.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers: cycle search, director, dive, cuts), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
