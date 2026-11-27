# ECH0

What it is: our take on the effect classic music visualizers are remembered for, the picture feeding back into
itself. A crisp neon emblem traced live from the music's waveform sits on a "well"; the past is pulled into the well
as a tunnel of its own earlier copies, each a step further round the colour wheel, ink black between the lines.
Around it lies a crisp live world: a stack of rings, one every factor 1.55 of radius, repeating in a cycle of four
(the waveform emblem with gliding pearls, a crown of spectrum bars, a rosette of small emblems, a graticule with a
compass star at every lobe tip), an engraved astrolabe plate of fine spokes and bead circles between the rings, and
star motes drifting inward. Counts double every four rings out, so zooming out shows more of the world.

The feedback is a machine with ten warp "presets" and five "layouts", and the music's sections move it from one to
the next, so minutes of watching keep drawing new pictures.

## Two modes

- **Full frame** (the engine's full-frame nest: `fragWin.z >= 2`, see `docs/SCENE-CONTRACT.md` section 3; the
  scene checks the engine constant `FB_WIN_FULL`): the whole screen feeds back. Up to three wells pull
  the past in, the hero emblem sits on each one, and the live world everywhere leaves trails that flow into them:
  near layer = the live rings, middle = their recent copies, far = the deep tunnel in each well. Echoes are deepest
  round the wells and shorter further out (the bass carries them out over the frame), so the outer world stays crisp.
  The fade and the hue turn of each copy follow the frame time, so the speed and depth are the same at 30, 60 and
  144 Hz.
- **Disc** (any engine without the patch): the engine only fetches the middle of the previous frame, so the tunnel
  lives inside the hero emblem in the middle of the screen (the aperture), with a narrow inverted halo outside it and
  the live world around. Layouts there: centre and "ring world takes over". Above 60 fps the tunnel runs about 1.4x
  faster than at 60 (engine limit).

The scene picks the mode itself (`typeof FB_WIN_FULL`). It never writes the full-frame flag to an engine that lacks it.

## How the feedback works

Where the shader writes alpha > 0 the compose pass shows a copy of the previous frame fetched at `T(p)`. Full frame:
`fragWin = (T, 2 + hue turn, 1)`, the copy's fade is in the alpha. Disc: `fragWin.xy = rot(-ea) T + .5` (undoing the
engine's own turn), fade .9 and hue .5 per frame by the engine. The live lines write alpha 0, so they sit on top.

- `T(p)` per well: zoom with a twist (alternating direction between wells); a star pull; a vortex; a ripple along log
  radius; a crinkle on the hats; a kaleidoscope fold applied to every copy; then a liquid current over the frame. With
  several wells the pulls are blended by distance (smoothly, no seams). Each preset is one mix of these; the fields
  glide into the next preset over about 1.2 s (faster on a big arrival). Lobe counts of the star pull and the fold
  fade out, change and fade back in, so nothing jumps.
- Layouts (full frame): centre; off-centre (the well and the hero walk to one side on bar lines); twin wells turning
  round each other; three wells; the ring world takes over (small hero, short echoes). Wells slide apart or together
  and heroes grow or shrink over about a second.
- Sharpness: the fetch point is pulled 80% of the way to the nearest texel centre, so the deep copies stay crisp lines.
  Inside the hero the live world keeps to fine line work (filled dots and thick lines would pile up into blobs); each
  well has a small black core.
- Crossfades: the compose pass reads window coordinates from the outgoing scene while the mix is below one half and
  from the incoming one above it; ECH0 closes its window over exactly that half (reading `D.cur / D.nxt / D.mix`).

## The presets (chosen on each section to suit what it sounds like; never one of the last two)

tunnel (plain spiral), star bloom, vortex, kaleido (every copy folded into a snowflake), ripple, liquid, wander
(the vanishing point walks on bar lines), square (four-way pull), snowflake vortex, drift (three-way pull with a
sideways current). Each also sets how strongly the orbiters, the spectrum spokes and the glitter feed the tunnel.
Bass-heavy sections lean to tunnel / vortex / wander, bright ones to star / kaleido / ripple, dense ones to liquid /
square / snowflake.

## Music map

- Waveform: 16 points of the live trace, auto-gained and eased, shape the emblems; in near silence a slow breath of
  three sines keeps them alive.
- Bass and sub: the hero and the whole ring world swell, the tunnel pulls faster, the echo runs deeper and (full
  frame) spreads out over the frame.
- Kick: everything punches in size (attack 50 ms, release 180 ms), the hero line thickens, every ring stamps an
  outline that travels down the tunnel, a ring is born on the emblem and runs out through the whole world, the tunnel
  surges.
- Snare: a burst of straight rays shoots out from the hero's lobe tips across the frame, a crossfire of chords flashes
  inside it, the hero steps half a lobe one way and every ornament ring half a lobe the other, the colours step, and
  the echo field gets a twist kick (alternating direction).
- Mids: the waveform's reach and the depth of every lobe, the spectrum crowns and the crowns inside the satellites,
  the orbiters' radius.
- Highs: light the engraved plate between the rings, sparks along the rings and the hero.
- Hats: sparkle across the frame (full frame) or inside the tunnel (disc), the star motes twinkle and grow, the
  graticule ticks flash, the newest copies crinkle.
- Beats: the ornament rings, the orbiters and the wells step round on every beat; with no beat they keep moving.
- Section, or an arrival of 0.45 and up: the lobes close and open on a new emblem family, the twist reverses, the
  feedback glides into a new preset and a new layout; strong arrivals also change the palette and make the tunnel
  lurch forward. A phrase line sometimes changes the preset on its own. A build holds the tunnel back and winds the
  twist up; the arrival releases it.

Variety per visit (seed): emblem family, palette (seven three-hue sets or the engine palette), starting preset and
layout, twist direction.

## Camera

No travel of its own: the camera is the zoom. Framings: far 0.3, home 0.55, close 1.1 (`show` in scene.json). Zoom
moves through the ring world as a camera in one world and scales the hero by about 0.7x (out) to 1.12x (in). Folds:
6 and 8 (12 acceptable), framed 10% wider.

Check numbers (25 Nov, Direct3D, 480x270): full frame compile 2.2 s (HD 0) / 2.3 s (HD 1), ink 54%, pale 0.3%; disc
compile 1.9 s / 2.4 s, ink 66%, pale 0.7%.

Known weak points: in loud passages the twin and three-well layouts can tangle (trails of the moving ring world cross
between wells); the deep copies near a well can pile toward pastel; bass and snare change less of the picture than in
the 22 Nov version (whose magnified outer echo covered the whole frame in light); in the disc mode the frame is
emptier and the 144 Hz speed-up remains.
