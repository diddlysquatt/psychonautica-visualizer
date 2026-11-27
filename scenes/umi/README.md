# UMI POP (`umi`)

One enormous whirlpool in a superflat smiling sea. Thousands of little squid, with fewer fish, octopi, pufferfish,
starfish, bubbles, turtles and rays among them, pour down it: big near the rim, smaller and countless toward the eye,
and it never runs out, because the funnel is a log-polar lattice (each ring holds the same number of creatures, so
they shrink with the radius forever). Seven depth layers (ten and more at Native) turn and drain at their own rates.
The arms are the boldest thing in the frame: dense streams of fully lit little squid wearing their arm's colour, with
ragged edges made of creatures. Between the arms is the funnel wall, a calmer layer in formation: the deep layers'
creatures stand in rows along the spiral (no jitter, one size), in two cool row colours at under half the arms' light,
so the rows show the funnel's shape going down; below a few pixels they become tidy beads on those rows. Inside the
funnel it is creatures all the way down (no sea pattern behind them). Halo rings of lit creatures keep riding down into
the eye, so the centre is never a hole. Outside the
whirlpool's rainbow rim the flat pop sea of the earlier versions goes on (reef, schools of fish, the rise), with
schools of giant fish made of fish when you pull back.

The little squid: a rounded mantle with fins at the tip, six arms (two long ones with clubs), big glossy eyes,
cheeks, a singing mouth; spots, stripes or a two-tone tip; a few wear a party hat, a bow or a flower; about one in
fifty is gold with a crown. Down to a few pixels across they keep their two eyes and arms a pixel wide. They swim tip
first along the flow; the other creatures stay near upright and lean into it.

## Formations (each visit starts in one; sections, drops and phrases bring the next)
- SPIRAL: two to four broad arms.
- RINGS: rings round the funnel, alternate rings swimming opposite ways.
- MAELSTROM: five to seven tight arms, turning and draining faster.
- BLOOM: curved petals that pinch into a chain of blossoms; the swarm rises out of the eye instead of draining.
Arm edges are feathered (each creature has its own edge). A new formation rolls down the funnel behind a rainbow ring
with a foam crest (fast on a drop); the ring thins and fades before it reaches the eye. Each comes with a new colour
world (eight six-colour palettes).

## How it moves with the music
- Beat: the whole sea strokes one notch per beat (eased, with a little overshoot): rotation and the drain down the funnel.
- Kick: every kick sends a ring of puffed-up creatures, flashing to one bright colour, down the funnel (two can run at
  once); the funnel also pulls in a notch, the arms thicken and the puffers inflate.
- Bass: breathes the back layers and fattens the arms.
- Chords (low mids): swell the middle layers and wind the arms tighter.
- Snare: the whole swarm twirls once round with a squeezed grin, in a wave running out from the eye; a wave of colour
  steps out from the centre with a bright crest; everything puffs a little.
- Hats: blink a share of the eyes, twinkle alternate rows of the wall half a beat apart, pop a few small brief sparkles.
- Highs / air: half the swarm glows; fine sunlight caustics over the creatures.
- Singing: each size class sings its own band (lead, harmony, bassline, air) on vocal syllables.
- Builds: everything swims faster and the chorus event sings. Events: heart eyes, a card-turn wave, the chorus.

## Camera
Zoom is one camera move in one world. Zoomed out (0.15 to 0.3) the whole whirlpool shows inside the flat sea with its
giant fish; at home the funnel fills the frame; zooming in past about 0.75 the view also drifts slowly off the eye onto
the funnel wall (the drift direction turns very slowly), so at 2.5 you are among individual creatures with their
faces and prints. The scene adds only a small zoom breath on builds. Auto Show: far 0.24, home 0.55, close 1.6.
Folds: 12 (a squid mandala) and 8 best, 6 and 16 acceptable, in about 20% of visits.

## Cost
Medium (`cost: 1.2`). Thousands of creatures come from repetition in log-polar cells: every pixel evaluates one
creature per layer. Native quality and above (`#if HD>=1`) add finer layers behind the seven, screentone and print
ornament on every body, finer wave engraving, and several samples of the picture per pixel.

## Known weak points
- In the band-response test, snare, highs and hats score below the 22 Nov version (the calm wall changes less in
  absolute brightness than the old edge-to-edge bright carpet, and the sparkles are now a small hats-only touch).
- Pastel palettes can still look a little pale in places (pale share about 2%).
- Creatures straddling the rim are cut by it (hidden under the rainbow band and foam, mostly).

## Files
`scene.glsl` (shader), `helpers.js` (palettes, formation changes, events), `entry.js` (the scene object),
`scene.json` (name, credits, Auto Show rows).
