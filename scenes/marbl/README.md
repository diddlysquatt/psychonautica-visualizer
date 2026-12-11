# MARBL (`marbl`)

Paper marbling (Turkish ebru and Japanese suminagashi) played live by the music. Ink drops land in a bath and are raked by combs and styluses into veins, roses, flowers and birds; every step is computed exactly, so the pattern stays crisp however old it is. The live bath is one sheet in an endless gallery of marbled prints (whole plates, octagons, triangles, chevrons, trapezoids and diamond bands, each in a narrow black mount, engraved with fine white ornament where the camera is close enough to draw it crisply), all being marbled on the beat. Globes covered in marbled prints of their own rise out of the paper and hover over the prints beside the live one.

## How it moves with the music
- Kick: an ink drop falls, lands and splashes in the bath.
- Snare: a comb or stylus stroke is pulled through the inks.
- Band onsets: a sharp onset in any band from low-mid to air drops that band's ink into its own colour well; a sharp low-mid accent (a bass stab, a tom, a chord) pulls a flower or a rose through the newest drop.
- Hats: each hat rains on the live bath (10 Dec): a scatter of fine drops whose rings run out through the inks, bending the marbling a little and catching a thin light; the rain dies away within a second when the hats stop. Each hat also sprinkles droplets (larger since 10 Dec, the newest spray flashing on the hat), more when the air band is busy; gold leaf and fine stones glitter with the highs. Hat light (the hidden fine rims, the droplet twinkle, the gold leaf, the inlay hairlines and the mounts' pearls and seeds) holds at full strength through the start of each hat's decay, so a hat reads as a crisp flicker rather than a single frame.
- Tone: the choice of ink follows how bright or dark the track is.
- Builds: a fine comb rocks back and forth on every snare, harder as the build rises.
- Drops: a fresh bath (new palette, recipe and formation) is poured over the old one, sometimes with a torn-paper collage on top, and the whole gallery is re-poured.
- Quiet music: with no kicks the marbler keeps working slowly on the beat grid.
- Spheres: they turn with the beat clock (each its own way and speed), the bass lifts them a little, each is lit by its own band, the lead puts a glint on them and the hats and the air light an oil-on-water sheen round their rims. Their prints marble along on the beat like the rest of the gallery.
- The camera pans across the gallery most of the time, one leg on a downbeat every bar or two; a strong bass pushes the glide a little faster and lowers the camera a touch.
- Hats and the air: the white pearls and seeds of every mount flash, the spheres' rims glint.
- Impacts and drops: a re-pour front runs out across the gallery and every print it passes becomes another.

## The camera (26 Nov 2026)
The owner: never back off "to infinity", only a slight tilt, more panning across the prints and over the big spheres. So:
- It never retreats. Below zoom about .6 the zoom the shader uses is eased (smooth and monotone: the square root of zoom squared plus .05), so the widest zoom .15 shows what .27 would: about three rows of large prints with the globes large among them, never a field of small repeats. During a pan the camera rises at most a quarter above the framing.
- Only a slight tilt: the pitch stays under about .3 rad (17 degrees), the head turns by at most .08 rad. No horizon, no hallway, no ceiling of prints any more (that code is gone).
- Mostly panning: it rests over the live print for 5 to 16 s, then goes out on one of three pans (all on critically damped springs, so there is never a jerk):
  - the aisle: glides forward over 8 or 10 rows, weaving from side to side over the prints and the globes beside them, and comes down on the live print's twin further on (the gallery is endless);
  - the globe row: the same glide along one of the two rows of globes, passing over one globe after another;
  - the wall: drifts sideways from print to print (sometimes a row up or down), holding a bar or two over each, then glides home.
- The globes rise for nearly every pan. A globe the camera passes close over sinks a little so the lens never cuts into it.

## The spheres
In every other row of prints, on each side of the walk, the hash puts a globe seven times in ten, of its own size and height. Each is covered in a print of its own (wrapped mirrored, equal area), drawn with an ink outline and a soft shadow on the prints under it. They rise out of the paper some bars into a visit, on a new section of the song and for nearly every pan of the camera, and on a later section they come down and melt back into the prints (8 Dec, see below). A rise: the print's marbling swirls in toward a spot and a ring ripple runs in through it; the print swells there into a low bulge of its own paint (continuous with the print where it meets it, lit as the print is at the waterline, so there is no edge); the globe's own marbling spreads over the bulge from the middle out in tongues with an ink edge while the bulge rounds into a ball sitting in the print; the ball lifts off slowly on a neck of the print's paint (a waisted column with a wide foot, streaked upward and twisting) that thins, pinches and draws back; the globe eases to its hover. A return runs the same way backwards: it comes down slowly, settles and flattens, its paint gives way to the print's from the rim in, the bulge sinks, the marbling swirls round the spot and a ring ripple (a bright crest and a dark trough) runs out through it, and the swirl settles. The rise starts at the same moments in the music as before, but (10 Dec) it runs on a steady clock of its own, about 7.5 s from the first stir to the hover, each globe a little after the last, and every stage has its own easing: the marbling gathers and the paper dimples toward the spot (about 1.5 s), the bulge's footprint widens evenly out of the dimple (1.7 s), it stands up into a ball (0.8 s), it is drawn up slowly on its neck and stretches tall, the neck pinches, the ball jiggles (stretch, squash, settle in about a second) while a ring runs out through the print where the neck snapped back, and it is pulled up on a soft spring that overshoots its hover by a tenth and settles. The globe's own paint spreads over the bulge over about three seconds instead of half of one. On the way down it squashes and wobbles where its paint meets the print's, and the ring runs out from there. A globe the camera passes close over flattens instead of sinking. They are kept over the prints to the left and right of the walk, so they frame the live print instead of covering it.

## Framings (Auto Show)
- far (`0.25`, shows what .34 would): the live print with its neighbours and the globes.
- home (`0.4`, shows what .46 would): the live print large among its neighbours.
- close (`0.9`): the live print fills the frame; brief.
- kaleidoscope: folds in about 30% of visits; best folds 6, 8, 12; acceptable 2 (only during a pan) and 16. The Auto Show waits during a pan's first 4 s and while it lands.

## Cost
Medium (`cost: 1.3`). From Native quality up (`#if HD>=1`) the ink is never flat: every ink carries a marbled figure of its own, and the detail it is drawn with doubles between Native and the top tier. The spheres are traced against at most eight rows of globes per pixel and sampled through the same single print sampler as the gallery.

## Fixed (22 Nov 2026)
- Black paintings: a gallery print that replays the live bath a step or two behind it skipped the bath's pour right after a new pour landed, traced nothing and showed one flat sheet of the palette's first ink (the deepest one, near black in most palettes). The lag now never reaches past the pour. Not a loading effect.

## Pass of 5 Dec 2026: black mounts, melting globes
- The owner did not like the gilt mounts of 4 Dec. The mounts are black again, still half the old width and still filling
  every gap (the octagon corners stay small prints of their own). On the black, fine white engraving: a hairline fillet on
  every print and a meeting rule between mounts, and down the middle of each print's half of the gutter one of four small
  motifs, chosen per print: a pearl chain, a running scroll with a seed in every loop, a lozenge chain, a twisted cord. Every
  plate corner carries a small white rosette. Hats flash the pearls and seeds, the snare runs a sheen along the white, the kick
  lifts the fillet, the mids breathe a faint blue into the black. Far away it fades to near black.
- The globes no longer clip through the paintings when they go back down: they melt into them (see The spheres).
- Kept from the 4 Dec pass: the half-width gutter, the filled octagon corners and the hat light held through each hat's decay.
- Compile + first draw (D3D11): HD 0 8.6 s before, 8.0 s after; HD 1 9.7 s after. Response (HD 0, before / after): sub 73.2 / 71.3,
  mids 59.4 / 58.3, highs 50.2 / 49.0, kick 47.5 / 47.3, snare 93.5 / 91.8, hats 20.3 / 19.2 (the gilt's big bevel and rope
  glints answered a little more than the fine white engraving does).

## Pass of 8 Dec 2026: black borders, natural rise and return
- The owner: the borders read grey zoomed out; "just have them be black borders". The grey had three causes: the white engraving's
  hairlines, too thin to draw, were dimmed to their coverage and still added up, plus a far average of a tenth of the white; the
  bath's blue caustics showed through the black; and the shard rim's white glow lay on the black and grew as the camera backed off.
  Now the black is black at every distance; the engraving is drawn only where its finest motif spans about six pixels (zoom about
  1.3 and closer at 1080p, about 2 at 648p), in full white lines at least 1.5 px wide, and fades to plain black, never grey. The rim
  glow and the hat glints along the edges stay on the print's side. Border brightness (mean of 255, 1152x648, HD 0), before / after:
  zoom .15 45.8 / 2.1, .3 39.8 / 1.2, home .4 37.4 / 0.9, close .9 40.7 / 0.7.
- The owner: make the spheres going in and out more natural. See The spheres: bulge, neck, own paint spreading over it, swirl and
  ring ripple through the print's marbling; no clipping through the paper and no puddle of foreign paint any more.
- Compile + first draw (D3D11, a heavily shared GPU tonight, so the spread is wide): HD 0 18.0 s before, 22.3 s after in the full
  checks, but 10.6 to 20.3 s after against 13.4 to 20.4 s before in the same harness runs; HD 1 15.8 s after. No growth beyond the
  noise: the neck test was added to the globe loop and the puddle code went. Response (HD 0, before / after): sub 71.3 / 70.8, mids
  58.3 / 57.9, highs 49.0 / 48.3, kick 47.3 / 47.2, snare 91.8 / 91.9, hats 19.2 / 15.4 (the far grey of the engraving flashed on
  the hats; that grey is gone).

## Pass of 10 Dec
- The one-frame black disc at a re-pour is gone. On the first frame of a pour the new ink's front ring was wider than the whole
  pour, so the whole disc took the bath's deepest ink (nearly black) for a frame. Now a pour opens from a point (helpers.js
  marblEase.pour and the gallery prints' own pours) and the front ring is never wider than half the pour.
- Spheres: their own clock in seconds with staged easing, a dimple, swelling, stretching, a pinch, a jiggle, a ring and a soft
  overshoot (see The spheres). The cap is drawn while its centre is still under the paper, so it grows instead of popping in.
- Hats: a rain of fine rings on the live bath, and larger, flashing sprinkles.
- Borders: true black at every zoom from 0.15 to 2.5 and in 6-, 8- and 12-fold folds (mean luma of the mount 0.2 to 1.1 of 255,
  at HD 0 1152x648 and at HD 1 1080p).
- Compile + first draw (D3D11): HD 0 8.7 s (base 8.3 s in the same session), HD 1 14.8 s in the check, 11.6 s against 12.4 s
  for base in the frame-time probe. Frame time at HD 1 1080p: 5.3 to 6.6 ms, against 5.3 to 6.9 ms for base. Response at HD 0:
  sub 71.2, mids 59.1, highs 46.4, kick 47.5, snare 92.0, hats 16.0. At 648p against base on the same day: hats 13.3 / 14.7,
  highs 42.9 / 41.6.

- The neck is mostly hidden: the camera looks nearly straight down, so a globe hides its own neck except for the foot and on
  globes well to the side. The bulge now shows from the start of the rise, but the moment the globe's own paint
  covers it still reads in about 0.4 s.
- The first draw on Direct3D at HD 0 is about 8 s, at the phone budget (it was the same before this pass); the op-inversion loop in mbSample is where the cost is.
- The hats answer is still small (16 per cent of the picture at the check's size, 14.7 at 648p, against 19 before 8 Dec): the rain
  rings are fine lines on purpose, so as not to crowd the marbling.
- Under a 12-fold kaleidoscope some prints' dark drops pair up across the mirror.
- The dancing motions of the sheet move the whole print and may read as sway.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
