# TESS4 (`tess`)

Neon line art of four-dimensional shapes: the tesseract, the 16-cell, the 24-cell, the 5-cell, duoprisms and linked great circles. They turn in four dimensions and are projected down to the screen as crisp glowing wireframes, nested in shells, standing as a hero with satellites, scrolling in a grid, or rushing past in a fly-through. Behind them stands a colossal lattice of giant polytopes, and behind that a quasicrystal of five line families with stained-glass panes between them.

## How it moves with the music
- Bass: drives the speed of the 4D rotation and breathes the 4D perspective, so the inner cell swells through the outer one.
- Kick: a smoothed rotation impulse, alternating between two rotation planes, plus a body pulse and shockwaves of light.
- Snare: a flash front sweeps across the 4D body from a random direction.
- Mids: each family of edges lights with its own mid band.
- Hats and highs: vertices throw crisp sparks on high and air onsets; the beads of the light trains (crisp discs) and the vertex rings swell with the hats; the hat envelope drives the glitter and glints.
- Mid bands also set the thickness of their own edge families, so an edge family visibly fattens when its band comes in.
- Spectrum: in the grid formation each column is a frequency; a spectrum ring sits in the background.
- The stained glass and the quasicrystal behind (v26b): the panes rest as deep, dark jewel colours under the lines (darkest right behind the hero) and a whole ring or band comes up only when its band hits: the kick's shockwave lights a ring of panes, a snare lights the band between the lit bands, a mid or upper-mid onset or accent lights the lit band, and upper-mid onsets make single panes glint; each falls back within a beat. Hit panes fade out when the view is far out. Each of the five line families thickens with its own band, the kick thickens the lines it crosses, and light dashes run along each family's lines with its band.
- Mids (shape and motion, v26b): the colossal web and the nest's shells breathe in size with the mids and upper mids, each edge family's strands thicken with their band, the beads travel along their strands as their band rises and falls, the light rays from the hero reach further, and the quasicrystal breathes out from the centre.
- Beat: the nest grows one shell every two beats (faster in builds), and the grid scrolls half a cell per beat.
- Builds and breakdowns: builds accelerate the rotation and push in a touch; breakdowns calm it and pull the view back so the colossal lattice comes into view.
- Arrivals (v26, the engine's `onImpact`, any genre): drop strength (0.6 and up) does what a drop does; a strong arrival bursts the body and re-forms it with new polytopes; a light one is a punch (rotation whip, body pump, shockwave). A new section (`onSection`) turns the palette and usually the rotation choreography.
- Drops: the shape explodes (half the time into a cloud of vertex sparks) and the formation, polytopes, palette and rotation planes all change. Rotation planes also change on phrases.

## Look (v26)
Crisp line work over deep ink, at the 22 Nov weight (v26b restored the hero's and the shells' line width, the beads' size and the spectrum spokes): narrow halos that only flare on hits, beads as hard-edged pearls, half the luminous fill and a tighter hero bloom, and the Auto Show runs this scene with low trails (0.3), bloom (0.5) and colour split (0.14) so the lines are not smeared. Every palette now holds a warm and a cool family (ice, aurora and solar each got an opposite fourth colour). Eleven rotation choreographies (two new: corkscrew, rocking) and 23 polytope sets.

## Camera
The engine's zoom ladder (show row below) over one world: zoomed out, the colossal lattice and the quasicrystal fill the frame (far layers move less, so nothing shrinks to mush); zoomed in, the hero's cut-stone vertices, engraved rails and diamond collars. The scene's own camera: vista phrases and breakdowns pull back to about half, builds push in a touch; formations move the hero (centred, twins, off-centre) at a beat-scaled ease.

## Framings (Auto Show)
- far (`0.3`): the colossal lattice of giant polytopes behind the figure, with light trains on its edges.
- home (`0.5`): the formation whole.
- close (`0.9`): the hero polytope and its edge detail.
- kaleidoscope: folds in about 55% of visits; best folds 6, 8, 12; acceptable 16, 1 (the left-right mirror), 2 (the four-way mirror).

## Cost
Heavy (`cost: 2`). The higher tiers (`#if HD>=1`) draw extra instances with the same loop: a nest of thin companion polytopes round the hero, further constellation polytopes, and finer copies of the shapes.

## Known weak points
- At Native and above the hero's interior is a dense web of companions and strings; it is cleaner at the High setting.
- The grid formation zoomed out is a busy crossing of wireframes with little hierarchy.
- The stained-glass rings behind the lines are bold; at loud mids a lit band is a strong shape.
- The background cells are irregular polygons, so a single cell looks like a shard.
- The check track's ink is a little lower than on 22 Nov (27% against 31%): the bolder strands and pearls, and the glass lighting on hits.
- Silence is fairly dark. In loud passages with a warm palette the frame can still lean to one red family, the cool lines being the second.
- The busiest loud moments (a drop with the glass lit) are dense; the line work stays crisp but the hierarchy is weak.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
