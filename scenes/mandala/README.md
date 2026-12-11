# DALA62 (`mandala`)

A fractal mandala. The camera dives into a repelling cycle of a Multibrot-family Julia set (z^n + c with c just outside, or for glass visits just inside, the connectedness locus), whose surroundings are leaded like stained glass: field lines, rings of panes, gems and rose windows. Now and then it surfaces to show a whole cathedral wall of medallions round the set.

## Scene one: polish (v27, 10 Dec 2026)
DALA62 is now the first scene of the menu and the Auto Show. A polish, no redesign; camera, motifs and music map unchanged.
- **Crisp clusters.** The filaments' light falls off as a Gaussian core instead of an exponential tail: a strand keeps its
  width (about 1.5 px at 1152x648) and stops crisply, so the dust clusters no longer carry a soft fuzzy halo.
- **Less speckle.** Where the dust is finer than a pixel, a strand's light is partly its average over the pixel instead of
  a hit-or-miss sample, the field colour under that dust no longer follows the (noisy) escape time, and satellite gems
  under about a pixel across no longer twinkle as single dots.
- **The wide bands have something to look at.** A band field wider than about 12 px holds four finer bands (and each of those
  four more when wide enough), every one with a fine lead line, a thin lit inlay on its dim side and its own glow toward the
  set; alternate fine bands are cut from a second ink, and the set's rays cross them faintly. All lines are faded out by their
  pixel footprint. Lines and bands only, no closed cells (so a fold still cannot make eyes of them).
- **Quiet passages.** In a quiet passage or silence (absolute loudness low) the set's filaments and the glass get a raised
  floor; loud passages are unchanged.
- **Music.** Hats flash a few of the fine bands' inlays along their whole length; the kick lights the fine lead of the wide
  bands.
- The very first frame of an offline render (the check's "t 0.0 s" tile) is dark because the engine starts its feedback
  and exposure meter from black; a fifth of a second later the scene is full (lit about 90 %).
- Check of 10 Dec (RTX 5060, D3D11): compile and first draw 2.4 s HD 0, 4.3 s HD 1, 2.2 s at 1152x648; GPU time at 1920x1080
  Max 20.2 ms (was 19.8), HD 0 unchanged. Bands sub 76, mids 74, highs 68, kick 56 (was 65: the halo the kick used to swell
  is gone), snare 68, hats 17 (was 15).

## Full frame, one journey, no skips (v26, 8 Dec 2026)
The owner's notes of 8 Dec: mostly black frames (worst under the kaleidoscope), the coloured circles drowning the detail,
the dust looking stringy, the camera zooming in and straight back out, and "a weird skip thing where it suddenly changes
a bit of the scene". What changed:
- **The outside is stained glass.** The field round the set was lit only within about 25 px of it, so a view with the set
  small (the surface, a pull-back, a fold) was black. Now the whole outside is panes between the set's equipotentials (two
  or three per escape band, so they shrink toward the set and the field has structure at every zoom), cut along the field
  lines into cells, each pane glowing toward the set with dark lead round it: deep colour, darker than the boundary, never
  black. The old background echo lines stay close to the set, where they ring each grain of dust.
- **No cuts.** The skip was the scene's own cuts: an impact (and, before it, a drop) jumped c to another stretch of the
  boundary in one frame, a family change swapped the whole set on a bar line, and a lost cycle froze c and let it jump
  when the camera reached the surface. Now an impact or a drop is a surge (the walk along the boundary rushes on for a few
  seconds and a wave of colour runs out through the panes); a lost cycle steps c back to where the cycle held and turns the
  walk round. A new family comes with the scene's next visit.
- **One continuous dive.** No more surfacing to the cathedral, breathing out on sections or blooming out to the surface
  after a drop, and the Auto Show row no longer sends the camera on close and far excursions (`show`: z .64 / .7 / .77,
  no close-ups, no far visits; it only drifts a few per cent round home). A visit starts one and a half to three periods
  deep, so its first frame is full; a multiplier that winds a whole turn is put back on its principal value with the
  orientation taking up the difference, invisibly. The turn of the dive is held to a gentle rate that follows the music
  (a quiet passage turns at about a third of the rate of a loud one). The cathedral still opens round the set if the view
  ever reaches past it.
- **Fatter sets, smaller circles.** Glass visits (the connected set with stained-glass basins) sit two thirds of the way
  across their bulb (spirals and nested trees) and look for a ray through a bulb instead of settling in the plain main body;
  dust visits sit about half as far outside the locus, so the dust is thicker. The dive prefers cycles whose copies sit
  close together (multiplier under about 4.5), so the frame is full of the set's copies rather than one copy in open
  field. Dust gems are cut from a disc a little over half the old size, their rims are thin crisp lines and their glass
  covers only a narrow bevel, so the field and the set show through them. Gems are no longer cut on the zoom steps of the
  dive (they shifted one generation at each re-anchor, a small skip of their own).
- **Music.** Bass widens and brightens the pane glow and pulls dust visits toward the locus (the trees thicken and unfold);
  the kick sends a wave of colour outward from the set through the bands (it used to run inward); drops and impacts send a
  bigger one; the snare's ripple lights the lead as it passes; the mids drive the walk along the boundary (the set breathes
  and changes shape); hats keep the glints and the filament sparkle.

## Folds, bands and colour journeys (v26b, 8 Dec 2026)
- **The fold is fed.** The engine's kaleidoscope shows only the wedge between angle 0 and pi/n round the screen centre.
  Under a fold the scene scores candidate views (the present centre or the cycle point, each turned in steps of 22.5
  degrees up to a quarter turn either way) by how much of that exact wedge is set or filigree, a few candidates per frame, and eases to a
  clearly better one (held at least four seconds, turning at most a quarter radian a second). CPU estimate on four seeds,
  6-fold at home: set and filigree 0.14 to 0.49 of the folded frame before, about 0.6 (glass visits 0.8 to 0.95) after;
  at zoom 0.15 one seed went from 0.01 to 0.56.
- **Panes are a filler.** No cells any more, only flowing bands along the equipotentials (three or four per escape band),
  a soft lead, and a hue that flows from band to band, so a fold can no longer mirror a single pane into a pair of eyes.
  Their colour is a deep jewel version of the palette (saturated; gold deepens to amber instead of olive).
- **Fat, banded states.** The cycle search prefers multipliers between about 3 and 4.5, and the walk along the boundary
  turns round when the multiplier drifts above 8 or below 2.4. Powers 5 and up always visit the glass (their dust is thin).
- **Colour journey.** The whole colour wheel turns slowly through a visit (about a fifth of it a minute, a further step on
  each new section), so every visit passes through at least two hue families.
- **Hats** make a scatter of fine grains in the dust flash.

## The endless dive (v25)
- The dive goes all the way in and never has to turn round. Near a repelling periodic point z0 of period p the set repeats itself: one period of the map z -> z^n + c magnifies the neighbourhood of z0 by the cycle's multiplier lambda (size L, turn arg), so the view one period deeper is the same view, L times smaller and turned by arg.
- The dive keeps its depth Z in e-folds; the screen is z = z0 + lambda^-T (A v) with T = Z / ln L periods. The shader iterates the first p * floor(T) steps as an exact perturbation around the stored cycle points, so precision stays relative to the view however deep it is.
- Once the view is at least ~4000 times below the set (Kw periods, at most 64 deep steps) the dive re-anchors: Z drops by ln L and the deep steps by p. The picture is the same before and after (the linearised copy matches the true one to well under a pixel), and every orbit-counted pattern (gem generations, satellite twinkle, colour on the set) is unwrapped by the re-anchor count, so the arrival is seamless and the dive can go on for ever. Coordinates never grow.
- Dive cycles with multipliers above ~7 are marked down: their copies sit so far apart that the frame showed one small copy in empty field most of each period (why v24 turned the dive round). The camera also leans, in the dive's own turning frame, toward where the dust is (found twice a second, eased).
- The owner's zoom (0.15 .. 2.5) is a plain camera move on top of the dive; pulling the wheel out holds the dive while the hand moves.

## How it moves with the music
- Beat: the dive advances in beat surges; the whole mandala turns a few degrees per beat and the rings stream outward with it.
- Bass: pushes the dive deeper (smoothed), breathes the set (v26: dust thickens toward the locus on the bass, glass leans toward its bulb's rim), widens and brightens the glow of the outside panes, swells the scale a little, counter-rotates the rings; with the kick it lengthens the filaments.
- Kick: steps the colour phase so stripes and bands of light slide into the dust, pumps the scale, sends a wave of colour out from the set through the bands and panes (v26: outward); the thin girdles of the gems flash.
- Mids: drive the walk of c along the boundary (v26: the set breathes and changes shape with the mids), keep the colour phase moving and swell the field-line ribbons back toward full width; the middle generation of gems blooms.
- Snare: steps the mandala round a few degrees, launches a ripple from the set across the field lines (it lights the panes' lead as it passes), swings the light.
- Hats and highs: lengthen the filaments, choose which satellite gems twinkle, brighten glints and fine engraving; v26b: each hat flashes a scatter of the finest grains in the dust.
- Spectrum: each band swells its own generation of gems; outer escape rings carry the bass, rings hugging the set the treble.
- Builds and tension: the dive speeds up while the turn holds still and the picture draws in a little (a held breath); the arrival releases it.
- Arrivals (impact .6 and up): v26: a surge, no longer a cut: the walk along the boundary rushes on for a few seconds and a wave of colour runs out through the panes.
- New sections: the mandala swings its turn the other way (v26: no more surfacing to the cathedral or breathing the camera out and back in).
- Drops: v26: the biggest surge (a flash of colour running out from the set through every band, the walk rushing on); no cut and no bloom back to the surface.

## Colour (v25)
Detail reads through the colour: narrower field-line ribbons with deep ink between them, a tighter filament glow that no longer merges neighbouring grains into one flat blob, a darker on-set colour, less zoomed-out fill, quieter field engraving, gems that fill much of the frame showing more of the detail inside them, and a little less trail and glow echo (cuts clear them harder, so the old frame never lingers as a soft veil). The kick and the bass swell the filaments instead of flooding them with light; the vocal / lead range runs beads of light along the ribbons instead of washing them.

## Calmer pass (2026-11-28)
- Pace: at default settings the dive, the turn, the beat pulses and the colour cycling rest at about half their old speed, so the music swells the motion instead of jolting it. Energy still scales both pace and brightness: at the lowest setting the dive drifts slowly and the light rests; at the highest it is about as lively as before.
- Fewer fine lines: the faint echo outlines in the background come one per octave instead of every half octave (and dimmer), and the engraving is about a third fainter, so the lines that remain are the ones that trace the set (field lines, orbit loops, ring edges).
- Less blue: the blue and violet left in the dark field between the lines is pulled toward the scene's teal and green; palettes whose set is blue keep it.
- Glow: a soft ceiling on the brightest pixels keeps fine edges sharp when Glow is at 80 to 100%; the Auto Show's own glow is a little lower.

## Framings (Auto Show)
- v26: home `0.7` only (`z: [.64, .7, .77]`, no close-ups `c: 0`, no far visits `w: 0`): the Auto Show no longer zooms
  in on the boundary and straight back out; it only drifts a few per cent round home while the dive does the travelling.
- The wheel still works as a camera in the same world: pulled out to 0.15 the boundary and its stained-glass field fill
  the frame; pushed in to 2.5 it is the boundary spiral by spiral.
- kaleidoscope: unchanged rows (`show` in scene.json). A fold centres the dive as a jewel star; v26: the stained-glass
  field round it folds into rings of panes, so a folded frame is full even where the set is small.
- `evolves: true`: the engine does not replace the visit every 16 bars (that restarted the dive). v26: one family per visit; the next visit brings the next family.

## Cost
Medium (`cost: 1.6`). Native quality and above (`#if HD>=1`) add painted linework on the glass, cabochon-cut petals and bosses that take the turning light, finer engraving, relief shadows and multi-sampling.
v26 adds one pane block in the escape branch (no loop, a few dozen operations per pixel). Check of 8 Dec (RTX 5060,
D3D11, `--gl hardware`): compile and first draw 2.4 s at HD 0, 7.4 s at HD 1, 2.5 s at 1152x648.

## Known weak points
- Under a fold the view can take a few seconds to find a rich wedge after the fold arrives or the dive moves on.
- A fold can still mirror curved bands into petals or lenses (4-fold and 12-fold at zoom 0.4 are the weakest), and a
  4-fold can show the set as one medallion in a field of bands for a few seconds.
- Quiet build-ups just before a drop are the darkest frames (about 40 to 45 per cent lit on the demo song): dense dust
  with dark lead between it.
- The cathedral wall of medallions is now seen only if the wheel pulls far past the set; the Auto Show no longer
  surfaces to it.
- One family per visit: a long visit keeps its set (the walk along the boundary and the music change its shape).
- Very dense dust in a calm passage is fine grain at 1080p and could speckle on a small window.
- Views inside a slow basin follow polygon-shaped rings and are the least elegant.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers: cycle search, director, dive), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
