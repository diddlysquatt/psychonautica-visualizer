# T3RM (`termcity`)

An endless city of skyscrapers made of text, which bends, glitches, folds over itself and collapses with the
music. (Until 26 Nov 2026 it was called T3RM C1TY; the key is still `termcity`.) Towers up to 400 m tall line a
wide avenue, every surface written in bright neon characters over black. Much of the writing is an invented
script (each tower has its own alphabet of 40 runes); since 5 Dec other towers write in Greek, Cyrillic, Hebrew and
Arabic, Devanagari and Hangul, or katakana and kanji; some is scrambled letters and symbols, and some comes from
a lexicon of 128 invented words, hex and code punctuation. Nothing on screen reads as a sentence, and there are
no captions or overlays.

Since 12 Dec 2026, the writing changes size with perspective. Close up, the road carries the original words
and figures. Farther along it, shorter pink and cyan codes run over black lanes. On the towers, fewer letters
fit across each face as it turns away. Both surfaces use the same 5×7 terminal font at distance. The rows and
columns change scale independently, blending as they go. When even one character no longer fits, its light
falls away to a faint texture. Hats advance individual characters and mids scroll the rows.

At HD 1 and above on desktop, look beside the trains for express lifts on the lower tower faces. The digits
count floors, the chevron points the way and the doors part at each end of the run. Landing lights follow
the hi-hats.

## Pass of 10 Dec 2026: the street's writing reads
His note ("I'm still not seeing a lot of the letters or numbers on the main street. It still shows up weird there. I
didn't want you to change it around"). Only the writing on the road changed; the lanes, lane lines, road light, glow,
towers, camera and music are as they were.
- **Why it was weird:** the road's letters lay on their sides in rows running along the lanes. Seen down the street
  the road is squeezed along its length, so they thinned to strips (the colour bars), and the 9 Dec stand-ins (big
  words along the lanes, stretched columns, headings) cross-faded into big chunky stretched blocks.
- **Now:** the road is written the way a road is painted: lines of words and figures across each half of the road,
  read left to right from the ride, every letter upright up the street and 2.4 times as long as it is wide, so the
  perspective squares it up. Bold box-filtered letters (1.4 m wide on the avenues, 1.1 m on cross streets, lines
  4.3 m apart, every line written, words cut short where a narrow road has no room) from the walls' lexicon, with
  figures; they survive the red / blue fringe. Where they get under about a pixel a dot, the same writing takes over
  at one and a half times the width and three times the length; past that each line is a faint dash of word light,
  then the lane's even glow. Mids flow the lines (right half away, left half toward you),
  the snare scrambles letters, hats flicker characters, the kick line still runs up the street.

## Pass of 9 Dec 2026: the street
His note ("the street in the center... it's just straight color bars for the most part. If you zoom in all the way,
then it will go to the text sometimes"). Only the road changed; the towers, camera, twist, colours and sky are as
they were.
- **Why it was bars:** the road's small letters (0.62 m) are only drawn while a letter is at least about five pixels
  tall and wide. Up the street, and at the low angle of the ride (where the road is squeezed along its length), that
  limit came within a few metres of the camera, and past it each row of letters became an even strip of light: the
  coloured planks.
- **Writing at every distance now.** Where the small letters get too small, the road is written larger, the size
  chosen from the pixel's footprint on the road and cross-faded, with no dot thinner than about a pixel and a half:
  big words running along each lane (letters 2.3 m across the lane, twice as long along it); then one column of
  painted road letters, numerals and chevrons per lane, upright along the street and drawn four times as long as
  they are wide, so the driver's-eye perspective squares them up (bold strokes); then headings across the whole
  half road, five times as long, that read from far up the street. Only past those does a lane become an even light.
- **A lit road of writing:** the road body is darker, the writing glows on it in each lane's colour of the scheme
  (leaning to the home blue), and a faint blue light under the writing breathes with the bass.
- **Music on the street:** the big words scroll with the fine ones (mids and kick); the painted letters drift slowly
  the way their lane runs; on every kick a bright line of characters runs up the street from the camera (about 230 m
  a second); hats flicker single characters; the bass swells the glow. (`helpers.js` now passes the time since the
  last kick in the spare `uM1` slot.)

## Pass of 8 Dec 2026
From his notes after watching the 6 Dec file ("the center spiral thing is ruined"; "the entire thing just kind of
became a shit show"; "I don't want to revert it back because there are a lot of good things going on with it"). Not
an overhaul: the 2 Dec centre and rise came back, the things he named were fixed, the rest stays.
- **The centre twist is back.** The 5-6 Dec ascent is gone whole: the climb above the roofs, the static closing in on
  both sides, the look back at the upside-down city with its dirty far line, and the roll-over. It had taken the
  fold-over journey's place; the fold-over (the street ahead curling up into the sky and the city twisting up and over
  the camera) now comes as often as it did on 2 Dec. The far end of every street, tube and spiral is the 2 Dec far end
  again: where the rays run out, the towers they reached show as bands of their floors in their own colours, so the
  far city winds round the twist into the middle in streaks of light (the 5-6 Dec even haze is gone).
- **The street reads as a street.** One steady letter size everywhere (no more doubling and halving as the camera moves
  in and out, no stretched letters, no giant letters, no strips of lanes stepping size at different distances: that
  was the "broken mirror"). From the middle line out the road is laid out in traffic lanes 3.2 m wide: three straight
  rows of small flowing letters (0.62 m tall) and a dashed lane line, with a solid line in the accent colour each
  side of the median and brighter kerbs. The road surface is lit (an even light of the district's colour), clearly
  brighter than the dark walks. Far off each row of letters melts into an even strip of its own light, so the lanes
  run on as straight lines of light to the vanishing point.
- **Towers defined, no glitch.** The 6 Dec writing that grew up to 64 times larger and up to 8 times wider on far and
  edge-on walls (letters floors tall, smeared into streaks: the "giant glitch") is gone. Each tower keeps one letter
  size; where its letters fall under about five pixels they are drawn as what a line of text is from afar, a thin
  lit row broken where the words break, then an even row, then the wall's even glow, all filtered over the pixel so
  nothing turns to speckle. Far writing is in its tower's one colour, about two towers in five lead with the
  district's next colour, each tower has its own body value, and the outlines are about a pixel and a half wide (they
  were 0.6 of a pixel, which turns to speckle at 0.6 scale), so neighbours stand apart.
- **Trains whole, never flown through.** The camera kept only 10 m from a rail, and the rail and its trains were cut
  away 25 m round the lens: a rail passing overhead opened up round the camera and trains lost pieces. The camera now
  keeps 18 m under or 20 m over every rail (easing over 100 m before it), and only a 7 m safety cut is left, which
  never shows (checked over a simulated half hour at every zoom: never nearer than 13 m to any rail, train or station).
  The guideway is lit all over: lit flanks, a deck in the district's colours with a bright strip along each edge, the
  rails and sleepers, the strip underneath; train hulls carry a little colour too. No black bars.
- **The blue glow back, calmer, not gritty** (his later note: "the last number of updates tried to do too much with it,
  or it was too much intensity... don't make it so dark... Before it had this really cool blue glow and vibe"). Blue is
  the home colour again: the bodies of the towers glow a deep blue between their lit words, the rain towers are the
  bright blue of 26 Nov, the air is blue (far off every district drifts toward blue), and the warm word colours
  (amber, red, yellow) are a little quieter than the cool ones, accents rather than walls. The picture is lighter than
  6 Dec (mean light about that of 26 Nov and 2 Dec, not the dark 6 Dec) but with black between the lights. Where
  neighbouring pixels fall at very different depths (towers thinner than a pixel, far down the twist) writing and
  outlines give way to the wall's even light, and the far end's bands of floors are box filtered, so there is no dot
  noise or dither.
- Kept: the words and scripts, the rare STONED APE, the word bands round the round tanks, the lit foreground, the wider
  view sideways, the fold-over journey, the colossi on the avenue, the trains, the moods.

## Pass of 6 Dec 2026
From his notes ("I like where it's at in a lot of ways, but it needs to be dialed back"). Kept: the twisting city
going up, the trains, the many scripts, the round tops with words, the rare STONED APE, the rise above the roofs and its static.
- **No big lit circle in front.** The rings of far writing round the vanishing point (5 Dec) are gone; where the rays
  run out the city melts into an even light of the scheme's two lead colours (never black), with faint level rungs on
  the mids. The Auto Show no longer folds T3RM into a kaleidoscope (`show.k.p` 0): a fold of the near towers made a
  big glowing ring in the middle of the picture. (A fold chosen by hand still works.)
- **No glass anywhere.** The glass panes at the top of the rise are gone (the rise and its static stay, the top is two
  bars now, and the look up at the city overhead is clear of static). The road between its letters was lit in each word's own colour, a patchwork of coloured tiles that read
  as broken glass up close: it is now one even dim light. Giant road letters are only written where they are under
  about 60 pixels tall (closer, their dots were big flat tiles), the strips of lanes step size at nearly the same
  distance, and the walks are plain (no paving joints).
- **Words, never blobs.** The towers now pick the size of their writing the way the road does: where letters would
  fall under about seven pixels they double (up to 64 times, so far towers are written in letters floors tall), and
  where a wall is seen edge-on they are drawn long along the line. Writing too small even then fades out instead of
  turning into bars, blocks or flat colour; the coarse "marks" are gone everywhere. The road takes its letter size
  from the ground's own frame, not the noisy screen footprint. Big letters on a pane tower run over its panes.
- **Lit foreground.** Tower bodies carry a little of their colour, more near the camera, breathing with the bass.
- **Looking left or right** the lens widens (up to a quarter, straight down a cross street) and the haze thins, so
  the view reaches much further.
- **Massive: the colossi.** One tower every 23 blocks (368 m) along the camera's own avenue, on one side or the other
  by turns, and one block in thirty elsewhere, is a colossus 560 to 680 m tall (as far as the fold allows), so one is
  in view down the street most of the time. Its outline is lit and seen from far further than other towers' (the bass,
  the low mids and the kick swell it), and its crown carries rings of light that the bass and the kick pulse.
- (8 Dec: the look back, the roll-over and the static are gone with the whole ascent.) **The look back** (round 2, replacing the look straight up, where every tower was seen end-on as a radial smear):
  as the camera climbs into the middle of the curl the city sinks to half the curl's radius (only the colossi still
  reach toward the camera), then the camera turns round to look back along the avenue: the city below and the city
  hanging upside down overhead, both seen from the side with their writing, melting a few hundred metres off into a
  mist of the scheme's colours, brightest where the two meet; only the colossi keep their lit outlines up there.
  On about half of the ascents it then rolls right over, a full slow turn, so the two cities change places.
- **More music in the light:** every tower's outlines and ledges swell with the bass and the kick, and the letters
  with the sub, the bass and the mids.
- **The fold-over journey back** (my reading of "bring back the cool thing"): the 5 Dec rise came every 36 bars and
  crowded out the fold-over journey (the city rolling and twisting overhead as the camera climbs) to about half as
  often. The rise now comes about every 56 bars, so the fold-over is back near its old frequency.

## Pass of 5 Dec 2026
The new writing of 4 Dec stays (the road's long letters, giant-letter lanes, figures, the rail details, the moods). What
changed, from his notes:
- **No more black.** Where the rays run out (the far end of every street, the far end of a tube or a spiral, which
  was a black hole in the middle of the picture) the city now goes on as a tunnel of far writing: rings of lit marks
  in the scheme's two lead colours with black between them, flowing out from the vanishing point as the camera
  travels, wound round by the twist (so a spiral shows its turn all the way in), flipping on the hats, swelling with
  the kick, the bass and the mids; at the very middle they melt into an even light of the same colours. The distance
  fade is lighter and goes to a dim colour, not to black. The road keeps a dim glow of its own writing between the
  letters, and the sidewalks and the median are dark paving with fine joints instead of a flat black.
- **Never through the trains.** (8 Dec: 18 m under or 20 m over.) Near each elevated rail the camera keeps 10 m under it or 11 m over it (on the side it
  was on when it came near), easing out of the way over the last 70 m and back after.
- **Wider lens:** every shot about a fifth wider, wider still on the ascent.
- **Many scripts:** 64 new glyphs: Greek, Cyrillic, Hebrew, Arabic, Devanagari, Hangul. Each tower writes in its own
  script (three in eight keep their invented runes; the rest Greek, Cyrillic, Hebrew and Arabic, Devanagari and
  Hangul, or katakana and kanji); three in ten scrambled characters come from any of them; the road's script lanes
  take one each.
- **STONED APE:** about once every minute or two, for five seconds, the near ticker bands, rooftop signs, the words
  round the rooftop tanks and the road's giant letters read STONED APE, slowly enough to read. (The old fast flashes
  on random billboards are gone.)
- **Round tops with words:** the rooftop tanks are on two roofs in five now, a third of them tall round stacks, and
  between the hoops a line of words runs round each, every line its own way, on the terminal clock.
- **More building detail:** fins down most pane towers (dark, with a fine lit line down each edge that the kick and the
  low mids light) and a row of small lamps along every floor slab that the hats chase.
- (8 Dec: the ascent is gone.) **THE ASCENT** (6 Dec: now every 56 bars or so, without the glass panes) (his old favourite, "the camera keeps going up above all the buildings... static on both sides...
  a single big curve and lots of glitchy glass-pane stuff... a real DMT kind of feel"), now a regular part: about ten
  bars into every visit, then about every 36 bars. The city bends into one wide curl (the street rolls up 330 m ahead
  and comes back over the top, 840 m up). Four bars: the camera rises a step on every beat, right up into the middle of
  the curl, above every roof, the lens widening. Three bars at the top: static closes in from both sides (grey and the
  scheme's colours, rows torn sideways, flecks on the hats), leaving the middle clear for the one big curve of the
  city ahead, and the picture breaks into glass panes along six lines, pane by pane on the beat, each pane turning or
  mirroring its own piece of the city, the lines closing in toward the middle; their edges flash on the hats and
  the kick, a snare knocks them askew. Five bars (6 Dec: now the look back, above): the camera tilts up to the city hanging overhead (his "go all the way
  up and look up, with the city there on top too"); on about half of the ascents it keeps turning, a full slow flip
  over backwards. Then it plunges back down into a canyon or bloom city (a drop at the top plunges it early).
- Note: `scene.glsl` was edited directly again (as in the passes since 28 Nov); the new glyphs come from
  `work/pass-2026-12-05/termcity/intl.py`.

## Pass of 4 Dec 2026
- **Sharper streets:** the road's letters no longer smear into blurry patches and coloured blocks. The road works
  out exactly how large each letter is on screen, rays that skim the road now land on it instead of giving up as
  flat colour, and letters stretch along the road so they stay readable further off; where they would be too small
  there are fewer, bigger letters. The road has no red/blue split of its own and no coloured lane backgrounds, and
  its letters are a little dimmer at rest so the glow does not blur them (they flash back up on the kick, bass and
  hats).
- **More kinds of street writing:** one group of lanes in five is a single lane of giant letters, one runs figures
  and one katakana, beside the flowing words.
- **The rail in detail:** sleepers and two running rails on top, overhead wires on gantries every 60 m (always about
  a pixel and a half wide), red and green signals the hats switch, and on one line in three a station with platforms
  and a lit canopy. About half the train windows show a passenger's head and shoulders.
- **Rooftops:** water tanks with glowing hoops, signs standing on roof edges, antennas on more of the tall towers,
  each with a blinking red lamp.
- **Three new moods:** night rain (the city a little darker, slanting rain in three depths lit by the highs and the
  hats), a close train view (the camera pulls up 45 m short of an elevated rail, level with it, and nearly stops while
  trains cross), and a view straight down a cross street (the camera glides to the next crossing, turns and holds).
- Unchanged: the trains, the camera's own moves, the fold-over and everything else.

## Pass of 2 Dec 2026
- The elevated rail now reads from above as well as below: a lit strip runs along its top and underside with lamp dots under
  it, chased by a light on the beat and lifted by the kick, the bass and the highs.
- Three trains now run on each line instead of one (the second step of the pass made that true: a train every 187 m), so one is over the street more often than not; each has neon strips along its roof and
  belly and underlights every couple of metres that the bass, the kick and the hats flash.
- The train bellies glow in the district's colours with wider neon strips, so a train crossing overhead reads from the street.
- The hats now flick the tower outlines and flip more letters, and light the rail's underside.
- Unchanged: the towers, the text, the black sidewalks, the camera and the rest of the music map.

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
  - **the streets:** traffic lanes 3.2 m wide, each three straight rows of small flowing characters (letters
    0.62 m tall in rows 0.8 m apart) and a dashed lane line; each lane its own speed and way, lit by its band of
    the spectrum; three lanes in five run words, the others figures or a script. (10 Dec) Replaced on the road by lines
    of upright words and figures across each half road (see the pass of 10 Dec).
- **Tiny text** (0.2 to 0.3 m): the panes of the pane towers.

Every facade is stacked from blocks of different kinds of text, so each tower carries a different mix.
Level of detail is by pixel size (since 8 Dec): up close a letter is LED dots, then a solid pixel font, always at
its own size. Under about five pixels a line of writing becomes a thin lit row broken where the words break, then an
even row, then the wall's even glow (on the road, faint dashes of word light, then the lane's glow), all box filtered, so far
writing never aliases into speckle and never turns into letters floors tall. Far towers get dark outlines, so the
city reads as countless separate blocks.

Little stick figures, 3.6 m tall, walk the streets with a clear gait, a few stand on rooftops, and the ones
standing still throw their arms up on the kick.

## Towers that dissolve upward

Now and then (on a section change, on a phrase every 12 bars or so, every 4 bars in a breakdown) a third of the
towers come apart from the top down: floor by floor they lift off, drift upward, shrink and scatter inside their
own lot, burning brighter and flashing on the kick. It climbs a step per beat for two bars, holds two bars, then
the towers build back over two bars.

## How it moves with the music

- **Bass:** the towers open outward like a flower, the fold breathes, the avenue towers stretch with their own
  band of the spectrum, the edges glow, and the blue light under the street's writing breathes.
- **Kick:** the towers jump, the letters punch brighter, the city ahead lunges toward you, the camera dips a
  little, dissolving towers flash, the dancers throw their arms up, and a bright line of characters runs up the
  street from the camera.
- **Snare:** the tiers of the towers slip sideways, whole lines of text slip by a few characters, letters
  scramble into runes, and there is a short red/blue split (not on the road).
- **Hats:** glyphs flip, ticker lines run, panes flash, characters sparkle, and single characters of the
  street's big writing flicker.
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
Every 8 to 16 bars, and on each section, it glides over about three seconds into one of eight shots:

- **Canyon:** between the giants, looking down the avenue.
- **Street:** over the middle of the avenue, looking down the road of flowing words; often the road ahead then
  rolls up and runs straight up into the sky (the shot bends the city into a roll about half the time).
- **Shaft:** straight down onto the street and its people (picked as often as the street and the canyon).
- **Vista:** high, looking level across the skyline. Only in an open city; if the city closes into a tube the
  camera switches to the street.
- **Facade pass:** close along one wall, where the text is large.
- **Look up:** from just above the street. A short visit: after four bars it always comes back and looks down
  the shaft.
- **Train:** level with an elevated rail, 45 m short of it, nearly still while the trains cross close by.
- **Cross street:** at the next crossing, turned to look straight down the cross street.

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

Folded 6 or 8 times by hand it becomes a kaleidoscope of avenues (since 6 Dec the Auto Show does not fold it).

## Quality tiers

The only code that differs by tier is the ray march: HD 0 takes up to 110 steps, HD 1 (Native, desktop Max) 180,
HD 2 (Cinema) about 190. What changes the picture more is the resolution: all the text's level of detail is
chosen by pixel size, so at a lower resolution the city is written in fewer, larger letters, and at a higher one
in more, smaller ones. More steps also let far rays
reach real towers instead of the banded fallback colour of a ray that ran out of steps.

## Cost

- **Compile:** (8 Dec) the check measured about 33 s for the first draw on Direct3D at HD 0 and 36 s at HD 1 (RTX
  5060) while eleven builders shared the machine; the 6 Dec file measured 13 to 14 s on a quieter machine, and this
  pass's first working copy 15 s, so part of the rise is load, not the shader. (Earlier: about 2.7 s on 1 Dec.)
- **Rendering:** one ray march per pixel; the dissolve adds work only inside towers that are dissolving.

## Pass of 28 Nov 2026
The camera is unchanged. What changed:
- **Street letters:** the street writing now picks its letter size by distance, so a letter is never smaller than
  about 9 pixels; where the small letters would get too small, letters twice (and four, eight...) times as large
  cross-fade in. Zoomed out, the streets read as flowing writing again instead of grey streaks.
- **Sidewalks:** black, with a thin dim kerb line along the street edge.
- **Buildings:** darker (the writing on the towers is at about 80% of its old light, the rain towers and the streets
  keep theirs; 60% was tried first but cut the measured response to the music by about a third), and the
  red/blue colour split is taken off the towers, so a tower is one colour family rather than two.
- **A touch of the Matrix:** about a third of the towers are now rain towers (a quarter before), and their falling
  runes are green, with a pale green head on each stream.
- **Outlines:** thinner (about two thirds of the old width) and dimmer. A second style, outlines only along the
  top and down the upper part of the corners, is in the shader as an option (`TC_EDGES 1`) but is off.
- **People:** about half as many. Each walker fades in, walks a few seconds and fades out, and is gone before the
  camera gets near; rooftop figures now pace back and forth along their roof. People are slightly see-through.
- The main street stays level with the cross streets (a raised deck was looked at, but the low camera shots, down to
  6 m, would run into it).

This pass edited `scene.glsl` directly; the changes are listed in `work/pass-2026-11-28/termcity/scene.patch` so they
can be carried into the template before it is next regenerated.

## Pass of 1 Dec 2026
- No more green: the rain and the text are dark blue on black, mixing random letters, numbers and Japanese and
  Chinese characters.
- Black sidewalks along every street and a black median down the middle of the main avenue.
- The text lanes split: on the right half about two thirds of the lines run away from you, on the left half about
  two thirds come toward you.
- The arch blur over the street ahead is fixed.
- Fewer people, more see-through: they stay off the streets except far down, a few stand on rooftops, and each one
  fades out soon after the camera reaches them.
- Now and then the larger billboards flash a fast "Stoned Ape".
- The high curved overview of the whole city comes round more often.
- A sci-fi elevated train runs on a lit rail well below the tower tops, across the highway and the city, with
  numbers along its sides and a light chase that follows the music.
- The towers are a fifth taller, so the city feels even more massive. The twisting light towers and the words stay.
- The music reaches more of the city: the mids and the snare light the towers, the snare flashes every tower's words
  as well as the rain, and the dark rain swells with the bass and flashes on the kick.
- Note: `scene.glsl` was edited directly in the passes of 28 Nov and 1 Dec, so the template in `work/termcity/gen` is
  behind it; port these changes before regenerating.

## Source

`scene.glsl` is generated: a small Python script fills the shader template with the pixel font, the 40-rune
invented script and the 128-word lexicon (all packed into number constants), so edit the template and the font
or word lists, not `scene.glsl` itself.

## Known weak points

- The far end of a street, where the rays run out of steps before reaching a tower, is again (8 Dec) that tower's
  colour in bands of floors, now box filtered, a little toward blue: down the twist it winds into the middle as
  streaks. Far down the twist, where towers are thinner than a pixel, a little fine dust remains.
- (9 Dec) The road is written at every distance now, but very far up the street (past the headings, a few hundred
  metres on the low shots) a lane is still an even light. The headings on the far half of the road, seen across
  the median at a low angle, are big abstract shapes rather than letters.
- Hats move the picture less than before 8 Dec (the far letters that used to double in size and sparkle are rows of
  light now; they twinkle on the hats instead).
- Zoomed far out (0.15 to 0.3), and in the vista, the city is a field of very tall tower walls seen at a steep
  slant; it reads as blocks of writing, but streakier and darker than the near views.
