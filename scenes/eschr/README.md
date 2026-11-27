# ESCHR (`eschr`)

A dancing temple city drawn as an isometric heightfield, endless in every direction: ziggurats, a great screw, hypostyle
halls, sunken theatres, needle fields, cross cathedrals, hanging terraces, walled rings with gates, the endless stair,
stepwells, spiral minarets and cube lattices, each on its own site, with houses, gardens, canals and bridges between
them and tiny robed walkers on the paving and stairs. Every building stands for good: nothing sinks into the ground or
swaps into another building. New buildings arrive because the camera glides on over the city.

## How it moves with the music
- Every building dances from its own footing, always (it stretches up and settles back, never below the ground):
- Bass: heaves the big blocks as a wave that travels across the city (a delay line of the smoothed bass, so far sites
  answer a moment later than near ones), and telescopes the tiers inside each monument as a ripple. The canals and
  the foot of every wall glow with the low end; rings open on the water with sub onsets.
- Kick: punches the whole city up a little.
- Snare: one quarter of the city hops on each snare, the next quarter on the next, each building a little late in its
  own way, like a crowd. A bar of light sweeps the city on a diagonal; the paving and flagstone tones turn a step.
- Mids: drive the pistons, the screw, the gates and every other storey's light, trading places each beat.
- Highs and hats: raise the needles and flicker windows; blossoms and lanterns open on the highs.
- Houses: each house dances on its own frequency band and hops with its own quarter.
- Beat: stairs, screws, chaser lights and walkers all move on one stepped beat clock (a step in the first half of each
  beat, rest in the second).
- Phrases: five dance figures, one per eight-bar phrase (waves on a diagonal, soloists, call and answer on a
  chessboard of sites, rings out of the middle of the view); the figure's sites dance hardest, the rest still dance.
- Sections: a new palette, a new dance figure, the bass wave turns to a new direction, and the camera swings to a new
  heading.
- Drops: everyone dances, the walkers stop and jump with their arms up, the city stands up taller, the palette
  changes, the tide runs out and the camera swings onto a new heading. Breakdowns can raise the tide into a lagoon.

## Colour
Eight curated palettes, crossfaded keeping chroma. Each site is cut from one of four quarries of the palette (accent
A, accent B, both, or the palette's stone), so a view always holds several colours that belong together. Tops are
lit, the two wall faces stepped darker, with ink at every drop and seam.

## Camera
A smooth, continuous glide over the endless city: a heading that wanders a little and swings 25 to 70 degrees to a new
one at sections and drops, eased over several seconds; speed set so the city crosses the screen at the same pace at
any zoom, a little faster when the music is loud.

## Framings (Auto Show)
- far (`0.22`): the endless city. home (`0.42`): a district of monuments, streets and canals. close (`1.5`): short
  visits among single monuments; the walkers are clear here and the second half of the crowd comes out.
- kaleidoscope: folds in about 25% of visits; best fold 1 (the left-right mirror); acceptable 2 (the four-way mirror).

## Cost
Every tier walks the view ray once, then asks the same cell function for a handful of points: eight (HD 0) or twelve
(HD 1) up the sun line for the cast shadow, the four neighbours for edges and ink, and from HD 1 a few up the mirror
line on the canals. A second sample runs only on edges and is shaded plainly; the full shading runs once per pixel.
Native (`#if HD>=1`) adds a second, finer architecture on the columns (parapets, hipped roofs, finials, shrubs, lamp
posts, moored boats), the canal reflection and carved stonework.

## Known weak points
- Cast shadows are found by sampling points up the sun line, so a far, thin blocker can be missed and very long
  shadows end softly.
- The camera does not change height (the isometric view is fixed); variety of view comes from heading and zoom.

## Files
`scene.glsl` (shader), `helpers.js` (palettes and packing), `entry.js` (the scene object), `scene.json` (name, credits,
Auto Show rows).
