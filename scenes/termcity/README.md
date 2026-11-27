# T3RM (`termcity`)

An endless city of skyscrapers made of text, which bends, glitches, folds over itself and collapses with the
music. (Until 26 Nov 2026 it was called T3RM C1TY; the key is still `termcity`.) Towers up to 400 m tall line a
wide avenue, every surface written in bright neon characters over black. Most of the writing is an invented
script (each tower has its own alphabet of 40 runes), some is scrambled letters and symbols, and some comes from
a lexicon of 128 invented words, hex and code punctuation. Nothing on screen reads as a sentence, and there are
no captions or overlays.

## Text at every size

- **Giant glyphs:** rune spines, glyphs six to twelve storeys tall stacked up a facade, each lit dot made of
  tiny letters. They change shape as the hats run on. Most roofs carry a line of them too.
- **Signage:** ticker bands one floor tall, every sixth floor of the pane towers, running sideways on the hats.
- **Mid-size text** (letters 0.4 to 1 m):
  - code towers, whose indented code scrolls up a line per beat;
  - rain towers, whose columns of runes stream down, each column at its own pace, a step per beat;
  - **terminals:** on code, pane and rain towers, blocks of 5 to 12 floors are given over to terminal screens,
    lines of words running sideways, each line its own way and its own pace (mids and kicks drive them), about
    half of the words from the lexicon;
  - **text running up and down:** other blocks carry lines of text turned on their side, scrolling up or down;
  - **the streets:** 60 lanes of small flowing characters across the avenue (letters 0.8 m tall), running in
    groups of three: each group its own speed and way, lit by its band of the spectrum.
- **Tiny text** (0.2 to 0.3 m): the panes of the pane towers.

Every facade is stacked from blocks of different kinds of text, so each tower carries a different mix.
Level of detail is by pixel size, and every level still reads as writing with black between, never an even
colour. Up close a letter is LED dots, then a solid pixel font. When letters get too small to draw, the writing
steps down through coarser **marks**, each a lit bar with black around it, each level shown only while its marks
are at least about seven pixels: on the road, words as bars, then runs of words, then blocks, then big blocks
(so the road stays a field of lit writing all the way to the horizon and up where it rolls into the sky); on a
facade, once whole words are under a couple of pixels, lit and dark panes, then blocks of panes and of floors on
the facade's own grid. Far towers get dark outlines, so the city reads as countless separate blocks. The marks
flip on the hats and slide row by row on the snare, like the letters they stand for.

Little stick figures, 3.6 m tall, walk the streets with a clear gait, a few stand on rooftops, and the ones
standing still throw their arms up on the kick.

## Towers that dissolve upward

Now and then (on a section change, on a phrase every 12 bars or so, every 4 bars in a breakdown) a third of the
towers come apart from the top down: floor by floor they lift off, drift upward, shrink and scatter inside their
own lot, burning brighter and flashing on the kick. It climbs a step per beat for two bars, holds two bars, then
the towers build back over two bars.

## How it moves with the music

- **Bass:** the towers open outward like a flower, the fold breathes, the avenue towers stretch with their own
  band of the spectrum, and the edges glow.
- **Kick:** the towers jump, the letters punch brighter, the city ahead lunges toward you, the camera dips a
  little, dissolving towers flash, and the dancers throw their arms up.
- **Snare:** the tiers of the towers slip sideways, whole lines of text slip by a few characters, letters
  scramble into runes, and there is a short red/blue split.
- **Hats:** glyphs flip, ticker lines run, panes flash and characters sparkle.
- **Mids:** the street rivers flow, the terminal lines run, and a chase of light climbs the rune spines.
- **Build (tension):** the street ahead rolls up and over your head (never tighter than a 160 m radius), and
  the fold-over journey starts.
- **Impact (the drop):** COLLAPSE. Half the towers drop and spring back, a front of flipping, flaring glyphs runs
  out through the city from the camera, and the city bends into a new formation with new colours. If the camera
  is up on the fold, the impact is its plunge back in.
- **New section:** a new formation, a new colour scheme, a new shot, and often a dissolve.

There are seven formations: canyon, roll, tube, spiral, fold-box, roll-tube and bloom. Every change between them
is a smooth bend.

## Camera

The camera travels down the avenue at 5.5 m per beat (it surges on the beat) and glides on through breakdowns.
Every 8 to 16 bars, and on each section, it glides over about three seconds into one of six shots:

- **Canyon:** between the giants, looking down the avenue.
- **Street:** over the middle of the avenue, looking down the road of flowing words; often the road ahead then
  rolls up and runs straight up into the sky (the shot bends the city into a roll about half the time).
- **Shaft:** straight down onto the street and its people (picked as often as the street and the canyon).
- **Vista:** high, looking level across the skyline. Only in an open city; if the city closes into a tube the
  camera switches to the street.
- **Facade pass:** close along one wall, where the text is large.
- **Look up:** from just above the street. A short visit: after four bars it always comes back and looks down
  the shaft.

**The fold-over journey** (on a build, at most once every 24 bars, and at least every 40 bars or so; about a
quarter of the time): the city bends tight around the camera, each time one of four ways: the street rolling up
220 m ahead and back over the top, the city wrapped into a tube, a tube that also rolls ahead, or a twisting tube.
The camera stays down inside it, rising in a step on every beat only to about two fifths of the way to the fold's
ceiling, among the tower faces, looking along the avenue as the city ahead rolls up; for the hold (four to six
bars) it looks up into the city bending over it. Everything in frame is close enough to read. The fold comes in
the brightest neon schemes (mostly cyber: cyan, magenta, yellow; sometimes phosphor), the city lights up by a
third and the distance haze clears. On the drop (or the next phrase) it plunges back down into a wide-open
canyon or bloom city. A drop that arrives before the camera is up does not cut the journey short.

**Zoom** (0.15 to 2.5): zooming out lifts the camera, and where the fold leaves no more room above, pulls it back
along the avenue and widens the lens. Zooming in moves the camera along its own line of sight and narrows the
lens; it never turns or slides sideways.

**Why it cannot hit a building:** the camera is built in `helpers.js` (`termcityCamera`) in the flat city, before
any bending: always inside the avenue corridor (at most 17 m from its middle; the towers start at 25 m), between
4.5 m and the fold's ceiling, and behind the roll. The zoom-in move along the line of sight stops 12 m short of
the corridor's edge. Then the position and the view are carried through the tube bend, and the twist of the
spiral formations is counted from the camera's own position, so no formation can turn a tower onto it. The
shader only receives the result (`uM2`). It was proved with a checker that replays the helpers over a long
synthetic song for every shot, formation and zoom and measures the distance to the nearest building with a copy of
the city's geometry: no frame came closer than 9 m to a tower.

Folded 6 or 8 times it becomes a kaleidoscope of avenues.

## Quality tiers

The only code that differs by tier is the ray march: HD 0 takes up to 110 steps, HD 1 (Native, desktop Max) 180,
HD 2 (Cinema) about 190. What changes the picture more is the resolution: all the text's level of detail is
chosen by pixel size, so at a lower resolution more of the city is drawn as coarse marks (bars and blocks of
writing), and at a higher one the same towers and road show words and letters. More steps also let far rays
reach real towers instead of the banded fallback colour of a ray that ran out of steps.

## Cost

- **Compile:** about 2.7 s for the first draw on Direct3D at HD 0 and at HD 1 (RTX 5060), against about 1.8 s
  for the 25 Nov version measured back to back.
- **Rendering:** one ray march per pixel; the dissolve adds work only inside towers that are dissolving.

## Source

`scene.glsl` is generated: a small Python script fills the shader template with the pixel font, the 40-rune
invented script and the 128-word lexicon (all packed into number constants), so edit the template and the font
or word lists, not `scene.glsl` itself.

## Known weak points

- Zoomed far out (0.15 to 0.3), and in the vista, the city is a field of very tall tower walls seen at a steep
  slant; it reads as blocks of writing, but streakier and darker than the near views.
