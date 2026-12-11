# ESCHR (`eschr`)

A dancing temple city drawn as an isometric heightfield, endless in every direction: twenty-one kinds of monument (ziggurats, a great screw, hypostyle
halls, sunken theatres, needle fields, cross cathedrals, hanging terraces, walled rings with gates, the endless stair,
stepwells, spiral minarets, cube lattices and the newer kinds below), each on its own site, with houses, gardens, canals and bridges between
them and tiny robed walkers on the paving and stairs. Every building stands for good: nothing sinks into the ground or
swaps into another building. New buildings arrive because the camera glides on over the city.

## How it moves with the music
- Every building dances from its own footing, always (it stretches up and settles back, never below the ground):
- Bass: heaves the big blocks as a wave that travels across the city (a delay line of the smoothed bass, so far sites
  answer a moment later than near ones), and telescopes the tiers inside each monument as a ripple. The canals and
  the foot of every wall glow with the low end; rings open on the water with sub onsets.
- Kick: flashes the gold, the walls and the windows, and swells the city a little (rising fast, settling over about
  0.6 s).
- Snare: one quarter of the city lights up on each snare, the next quarter on the next, each building
  a little late in its own way, like a crowd. A bar of light sweeps the city on a diagonal; the paving and flagstone tones turn a step.
- Mids: drive the pistons, the screw, the gates and every other storey's light, trading places each beat.
- Highs and hats: raise the needles and flicker windows; blossoms and lanterns open on the highs.
- Houses: each house dances on its own frequency band and lights with its own quarter.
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

## Pass of 4 Dec 2026: four new kinds of monument
A quarter of the sites are now one of four new kinds, in the same stone, gold and ink, so the twelve older kinds repeat
less often:
- **The stupa.** A banded, stepped dome on a square terrace with a gold spire and a small stupa at each corner; the rings
  ripple with the mids and the spire rises with the highs.
- **The labyrinth.** Walls on a grid of small rooms, each walled on one of two sides so the paths wind, a walled rim with
  four gates and a gold pavilion in the middle; the walls swell in a ring that runs out from the middle with the bass.
  Half are hedge, half are cut in stone.
- **The citadel.** A square curtain wall with round corner towers and gate towers, a crenellated ring wall round a
  great round keep with a gold crown, and barracks and gardens in the ward; the corner towers pump on their own bands.
- **The sundial.** A round dial on a stepped drum with twelve gold hour lines and a great wedge gnomon; the hour line
  of the beat rises with the mids and the gnomon leans up with the bass. Since 5 Dec the hour lines are spokes two cells
  across that stand a little prouder of the face, each ends in a raised stone stud on the rim, and a gold hub sits under
  the gnomon, so the dial reads as a twelve-point star from the home framing.
- Response numbers (HD0, before / after): sub 45.3 / 45.7, mids 25.0 / 25.8, highs 25.5 / 26.4, kick 74.0 / 74.7,
  snare 25.0 / 26.2, hats 26.7 / 28.1.

## Pass of 5 Dec 2026: five impossible buildings and events on the sections
More than a quarter of the sites are now one of five new kinds in Escher's spirit, so the city repeats far less (21 kinds
in all; the twelve oldest take about half the sites, the four of 4 Dec a quarter):
- **The folding casket.** A great stone cube with gilt edges and a stepped lid on a terrace of paving and garden bands,
  a small gilt cube in each corner. On a new section half the caskets unfold while the other half fold back: the lid
  sinks, the four walls fall open outward like the net of a cube and lay out their painted inner faces (accent diamonds
  with gold studs that flare on the kick), and a stepped gold shrine rises inside. Closed, the walls lean out a little
  with the bass.
- **The turning tower.** Five square tiers stacked on a terrace, each turned against the one below; they turn a step on
  every beat (odd tiers one way, even the other) and on a new section each makes an eighth of a turn of its own, from
  the foot up. Bass stretches it, mids ripple the tiers, the gold spire rises with the highs.
- **The uphill cascade.** Round terraces of stone and garden climbing to a basin, four water channels over their steps, and
  the water runs UP: foam crests run in toward the top and every fall on a riser pours upward. The mids speed the
  water, the bass telescopes the terraces, a gold fountain leaps with the highs.
- **The court of stairs.** Sixteen flights in a walled court, each climbing a different way, some blocks towers, a gold
  obelisk in the middle. On a new section the flights rearrange one after another, each tilting round to climb a new
  way. Flights heave on the bass, parapets rise with the mids.
- **The nested gates.** Four square walls one inside the other, each taller than the one round it; every face carries a
  great arch with a smaller arch inside it and a smaller one inside that, light at the end. The walls rise in turn on the
  bass, the voussoirs light with the mids, the innermost light with the highs and the kick.
- Events: a new section, a drop, or sixteen bars without either, starts one (it plays out over five beats).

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
- The sundial reads as a gold star in a drum from the home framing, but its face is mostly covered by the spokes, so
  the dial plate itself barely shows.
- Every judgement was made from still frames, not from real-time playback.

## 9 Dec 2026: the skip fixed
The owner saw buildings change for under a second and snap back. Causes found and removed: the snare hop (a quarter of
the city leapt up to 40% taller and back in 0.4 s, and a punch could cut a hop off in mid-air), the soloist and
call-and-answer figures (performers dropped out in 0.15 s and new ones jumped in, every two to four beats), the tide
(flooded and drained in a fraction of a second when the breakdown reading wobbled round 0.5), the impact lift (the whole
city 20% taller in one frame), the bass wave's heading (jumped to a new direction on sections), the casket, stair and
tower events (a new one could start before the last had finished, snapping parts back), the paving tones (cut to a new
colour on every snare) and a height threshold at 1.25 (a terrace crossing it jumped). Now: the snare lifts its quarter
10% and lights it; the figures change performers every eight beats, fading over about a second each way; the breakdown is
latched (on above 0.6, off below 0.35, held 4 s) and the tide drains over seconds; the impact lift rises over a quarter
second; the wave's heading turns over about two seconds; an event waits until the last has played out; paving tones fade;
the threshold is a smooth band.

## 9 Dec 2026 (2): lights may snap, shapes may not
The kick used to punch every building up and back down in about a third of a second (up to 7% of its height, 20% with
the bass it fed). Now the kick is a light plus a small swell (at most 5% of a building's height) that settles over 0.6 s,
and everything that moves a building (the bass, mids and highs pumps, the air band) rises fast and settles over 0.6 s,
scaled so the average height is unchanged. The snare's quarter no longer hops, it only lights. The shapes' beat dance
(terraces, rings, shafts) turns an eighth of a turn a beat instead of a quarter, so no part rises on one beat and falls
straight back on the next; the sundial's raised hour slides round instead of popping. Window, paving and gold lights
still change on the beat. The seven new kinds of 8 Dec were tried on top and do not fit the frame-time limit yet (see
work/pass-2026-12-09/eschr/).

## Files
`scene.glsl` (shader), `helpers.js` (palettes and packing), `entry.js` (the scene object), `scene.json` (name, credits,
Auto Show rows).
