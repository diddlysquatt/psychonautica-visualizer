# SOL 70 (`sol`)

Superflat 1970s flower power: a field of original smiling flowers packed edge to edge in parallax layers, tiny at the back and big at the front, with crisp ink outlines and layered rainbow petals. The field can be a drifting pile, a tunnel of rings streaming out of a sun-flower, a spiral, a parade of flowers and mushrooms, or a chorus line of long-stemmed flowers. Three more places were added on 8 Dec: **hills** (the long-stemmed flowers stand on rolling striped hills crossed by a winding rainbow road, under a deep rayed sky and a big ringed 70s sun), an **arch wall** (a brick wall of fat supergraphic rainbow arches; flowers and mushrooms ride three of the bands like conveyors, stepping one place a beat, neighbours in opposite directions; navy polka-dot wallpaper between the arches) and a **lava lamp** (soft palette blobs rising through deep aubergine glass, the flowers floating up inside them and shrinking away at the blob edges).

Rotation (8 Dec): every phrase (8 bars) and every new section or strong impact (0.45 and up) moves to a new place, drawn from a shuffled bag of all eight, so a visit tours every place before any repeats (about one place every 15 s at 128 BPM; a weak impact keeps the place with a new layout and palette). Before, the family changed only every 16 bars or on a drop, so a song often stayed on one or two places (the parade or chorus line) for minutes.

Ink (8 Dec): the ground between the flowers is deep navy, aubergine and bottle green with a thin palette pinstripe; the back carpet keeps gaps; the back layers are deep jewel tones and the front bright; the medium and big flowers have bolder ink; the front layer's flowers are 40% bigger and fewer (a few big, some medium, a carpet of tiny).

Layouts (25 Nov pass; colour worlds changed 8 Dec): in about two compositions of three (a composition lasts 8 bars or until the next section), the pile, the tunnel and the field behind the parade and the chorus line are arranged into a composition: rings, a sunburst, spiral arms or bands. Inside the pattern the big flowers bloom in one half of the palette; outside it only the small and medium flowers remain, in the other half. Since 8 Dec the two worlds are alternate palette colours (0, 2, 4 and 1, 3, 5 round the hue wheel), so each world holds three hue families; before, each was three neighbouring hues (a red-orange-yellow world read as one orange mush, some palettes as Christmas red and green). So those frames hold two colour worlds, a clear shape at the wide zoom and a change of scale between big and small. The pattern marches one punch a beat; a flower near its edge shrinks to nothing rather than being cut. The other compositions, and the spiral always, keep the even carpet.

Flower varieties (added 25 Nov): besides the classic smiling daisy, some flowers are striped pinwheels, double-crown sunbursts or heart-tipped mod daisies.

## How it moves with the music
- Singing: the flowers open their mouths on vocal syllables. The front flowers sing the lead, the next layer the harmony, the small ones the bassline, and the tiny carpet at the back twinkles with the air band.
- Beat: petals turn one notch per beat in a wave that sweeps across the field; parade rows and the chorus line step on the beat.
- Kick: a shockwave ring crosses the field, one at a time.
- Bass: the bassline breathes the back layers.
- Snare: a wave of colour sweeps the field, every flower's petals stepping round by one palette colour.
- Hats: keep a field of sparkles alive through a hat pattern.
- Dances: a new kind of dance every four bars, each riding the band that suits it.
- Builds and phrases: builds call the chorus line; surprise events sweep the field (flower rain, a mushroom conga, card stunts where the field flips into a mandala, an equaliser rainbow, a pumping heart or, rarely, one giant winking face). Since 8 Dec the heart is about half the screen high, pumps on the kick, is filled with rings of palette colour that march inward one a beat between hot-pink rings, has an ink rim threaded with cream beads, and lasts 10 beats instead of 16; the giant face is a quarter smaller and also lasts 10 beats; on the three new places the card stunts and the giant face become the bouncing band of big singing flowers (with no carpet of tiny flowers there, a stunt would paint a flat disc); a card stunt shrinks only the flowers inside its disc, so the big flowers stay round it.
- New places (8 Dec): hills bounce on the kick and the sun's colour rings breathe on bass, its rays step half a ray each bar; on the arch wall the bright bands are an equaliser (bass inside, highs outside) whose inner stripe swells with its band and the kick ring runs outward band by band; in the lava lamp the snare pinches the blobs apart and the kick and bass swell them.
- Drops: a new composition and palette behind a neon ring wipe, every flower spinning a full turn; about half the drops burst into a folded, kaleidoscopic composition that a later ring unfolds.
- New sections and impacts: a new composition of the same family (new layout, palette and transition), at most once every four bars. Otherwise compositions change every 8 bars and the family every 16.
- Mids: hues glide between neighbouring palette colours and the inner petal rings glow. Snare: a starburst glint rides the colour wave. Bass: cheeks swell and blush.
- Motion rule: everything that moves on the beat is a punch (out and settled within the first part of the beat, then still), never a continuous sway. The 25 Nov edit had turned the dances, the parade march, the chorus-line kick and the petal notch into smooth sways and added an orbit to every flower; those were put back to punches on 25-26 Nov because the owner had asked for less "wavy" motion (v19).

## Framings (Auto Show)
- far (`0.25`): the whole packed field, layer behind layer.
- home (`0.55`): the field with the front flowers' faces readable.
- close (`1.1`): the big front flowers and the print on their petals; this scene takes close-ups often.
- Camera: the scene has no camera of its own; zoom divides the coordinates, so 0.15 to 2.5 is one continuous move over the same field (at 0.15 the layouts show as several rings, rays or bands). The 25 Nov edit did not change the zoom maths or the `show` / `auto` rows.
- kaleidoscope: folds in about 20% of visits; best fold 12; acceptable 16, 6 and 1 (the left-right mirror). The scene also folds itself on some drops.

## Cost
Medium (`cost: 1.25`). Compile + first draw on Direct3D, HD 0, 8 Dec under a heavily shared GPU queue: the live 26 Nov version 5.6 s, this version 9.7 to 13.9 s across runs (the three new places' backdrops are the main cost; moving them out of the colouring chain cut about a fifth on the CPU compile timer). It is over the 8 s guide for the base tier; the next cut to try is a cheaper lava field inside the layer loop. Native quality and above (`#if HD>=1`) add a comic shadow hatch and a bead rim on the flowers, lines of tiny florets up the petals, and more samples for smoother paper shadows.

## Close-up detail (8 Dec)
Every tier: the rainbow characters and bridges carry a printed row of cream dots in each band (stepping on the beat); the arch wall's bright bands carry a printed daisy chain; the hill stripes carry light polka dots and a dark hatch. These fade in by pixel footprint, so they never turn to speckle when small. Native and above: the inset petal keyline turns into a stitched seam with a cream running stitch inside it, and a fine Ben-Day dot print appears in the petals.
Sizes (8 Dec): every flower layer is 30% larger than before (fewer, clearer tiny flowers at 0.6 render scale), the minimum ink rim is 1.5 px.

## Known weak points
- The 8 Dec places (hills, arch wall, lava lamp) were judged from check sheets and short song renders, not watched for minutes. The lava blobs come from value noise and can show slightly straight edges; the arch wall's flowers are a little wedge-shaped on the innermost flower band.
- Compile time grew with the three new places (see Cost).
- The layouts were judged on stills and short song renders, not watched for minutes.
- The motion of several dances was judged from the code and from motion traces, not watched in live playback; the punchy dances may read as twitchy.
- The contour-stripe petal style is the busiest of the four and can read as rings on small flowers.
- A vertical colour seam was once reported at the widest zoom and was not investigated.
- At small sizes the steps between quality tiers are slight.
- Not tested on phones.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
