# MARBL (`marbl`)

Paper marbling (Turkish ebru and Japanese suminagashi) played live by the music. Ink drops land in a bath and are raked by combs and styluses into veins, roses, flowers and birds; every step is computed exactly, so the pattern stays crisp however old it is. The live bath is one sheet in an endless gallery of marbled prints (whole plates, octagons, triangles, chevrons, trapezoids and diamond bands, each mounted in a gilded fillet), all being marbled on the beat. Globes covered in marbled prints of their own rise out of the paper and hover over the prints beside the live one.

## How it moves with the music
- Kick: an ink drop falls, lands and splashes in the bath.
- Snare: a comb or stylus stroke is pulled through the inks.
- Band onsets: a sharp onset in any band from low-mid to air drops that band's ink into its own colour well; a sharp low-mid accent (a bass stab, a tom, a chord) pulls a flower or a rose through the newest drop.
- Hats: each hat sprinkles droplets, more when the air band is busy; gold leaf and fine stones glitter with the highs.
- Tone: the choice of ink follows how bright or dark the track is.
- Builds: a fine comb rocks back and forth on every snare, harder as the build rises.
- Drops: a fresh bath (new palette, recipe and formation) is poured over the old one, sometimes with a torn-paper collage on top, and the whole gallery is re-poured.
- Quiet music: with no kicks the marbler keeps working slowly on the beat grid.
- Spheres: they turn with the beat clock (each its own way and speed), the bass lifts them a little, each is lit by its own band, the lead puts a glint on them and the hats and the air light an oil-on-water sheen round their rims. Their prints marble along on the beat like the rest of the gallery.
- The camera pans across the gallery most of the time, one leg on a downbeat every bar or two; a strong bass pushes the glide a little faster and lowers the camera a touch.
- Hats and the air: the pearls of every gilded mount flash, the spheres' rims glint.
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
In every other row of prints, on each side of the walk, the hash puts a globe seven times in ten, of its own size and height. Each is covered in a print of its own (wrapped mirrored, equal area), drawn with an ink outline and a soft shadow on the prints under it. They rise out of the paper some bars into a visit, on a new section of the song and for nearly every pan of the camera, and sink back into the prints on a later section. They are kept over the prints to the left and right of the walk, so they frame the live print instead of covering it.

## Framings (Auto Show)
- far (`0.25`, shows what .34 would): the live print with its neighbours and the globes.
- home (`0.4`, shows what .46 would): the live print large among its neighbours.
- close (`0.9`): the live print fills the frame; brief.
- kaleidoscope: folds in about 30% of visits; best folds 6, 8, 12; acceptable 2 (only during a pan) and 16. The Auto Show waits during a pan's first 4 s and while it lands.

## Cost
Medium (`cost: 1.3`). From Native quality up (`#if HD>=1`) the ink is never flat: every ink carries a marbled figure of its own, and the detail it is drawn with doubles between Native and the top tier. The spheres are traced against at most eight rows of globes per pixel and sampled through the same single print sampler as the gallery.

## Fixed (22 Nov 2026)
- Black paintings: a gallery print that replays the live bath a step or two behind it skipped the bath's pour right after a new pour landed, traced nothing and showed one flat sheet of the palette's first ink (the deepest one, near black in most palettes). The lag now never reaches past the pour. Not a loading effect.

## Known weak points
- The first draw on Direct3D at HD 0 is about 10 s, over the 8 s phone budget (it was the same before this pass); the op-inversion loop in mbSample is where the cost is.
- The hats answer is small (a few per cent of the picture): the sprinkles and the pearl flashes are small marks.
- The dancing motions of the sheet move the whole print and may read as sway.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
