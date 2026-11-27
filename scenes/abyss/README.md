# ABYSS (`abyss`)

A living neon reef in the deep sea, in ink-dark water. Three ranges of coral towers recede into the deep behind the lit reef:
irregular, tapering, leaning spires in dark deep blue with a teal maze and ribbing, polyp lights and small lit tufts on
their flanks, the nearest range a little lighter so the three separate; in front, three basalt reef banks climb out of the dark, veined with living light and covered in coral of six
kinds: sea fans, staghorn, sea roses, brain coral, table coral and bubble-tip anemones. On the near reef lies a whale
fall, the skeleton of a great whale furred with glowing bacteria over amber mats (with the maker's mark in photophores
beside it, Native and up). A whale glides past high up; manta rays cross; two anglerfish hunt with glowing lures (a bait
fish swims up to the lure and is snapped up on the beat); eight long ribbon schools of neon fish of six species swim
through, always upright, the way they go; a sea turtle crosses with her little ones paddling after her; small jellies
rise through the far water and three big glass dancers swim close to the lens. Bubbles and plankton drift in the
current. Four moods of the place (the trench, the reef, midnight, the twilight) each with their own water and palettes.

Rebuilt on 25-26 Nov 2026 on top of the 25 Nov version: the caustic web
and the sacred-geometry glyph that veiled the picture are gone from the water (the glyph is a faint deep thing in the
midnight mood only, Native and up), coral is never cut off by hard edges, the glow halos are gone, the reef veins are
crisp hairlines; the turtle's little ones, the whale fall and the maker's mark from 22 Nov are back; the far ranges, the
big near jellies and the ribbon schools give back the depth and scale of 22 Nov.

## How it moves with the music

- **Bass / sub: the current.** The water swings like a dance: every kick (or bass onset) throws it the other way and
  the bass sets how far. All the coral bends with it at once, the schools are carried sideways, the bubbles and the
  plankton drift with it, the dancers lean into it. The reef banks glow with the surge.
- **Kick:** a pulse of living light races out along every reef bank from the middle (near banks faster) through its
  veins and crests and flashes the colonies it passes; the anemones snap shut and spring open, the sea roses open; every jelly bell contracts
  (the three dancers stroke and drive forward, in canon or in unison); the schools surge forward and a flash runs
  through them; the cliff rims climb with light; the turtle family pushes forward.
- **Snare:** a ring of light rolls out through the water; every school darts and turns as one (each its own way) and
  the anemones and sea roses flinch.
- **Hats:** the plankton and the polyps on the reef spark, the fin rays and photophores flicker, the lure tendrils.
- **Mids:** bands of colour energy roll along the reef through every colony and its veins, the brain coral grooves,
  the fish stripes.
- **Highs:** the light shafts and the plankton glitter, sheen on the fish, the bubbles' rims.
- **Downbeat:** the dancers lean into a new figure.
- **Section / arrival:** the place changes: the camera glides on along the reef to a new district (2 to 5 units of
  reef in about two seconds), the mood and its palettes change (about 2 s on an arrival, 4 s on a section), the schools
  rush, and a resting whale sets off on a new section. Steady music with no arrivals still travels every 16 bars.

## Camera, framings and folds

Far (0.2) shows the reef and the far ranges to the horizon with the whale high above; home (0.45) the reef with the life above it;
pushing in past home aims the camera down at the reef (the zoom pivots on a point near the bottom of the frame), so
close (0.95) and 2.5 show coral colonies and the animals among them instead of open water. A slow drift of its own.
Folded (8, 6, 12) the dancers hold one ray of the kaleidoscope.

## Quality tiers and compile cost

Direct3D (every Windows browser) first compiles a shader with all its loops unrolled and its branches flattened; when
that fails it starts again another way, which is what made the 25 Nov version take a minute. So the expensive parts
are loop-free and drawn once per pixel: the six corals are one parameterised routine (arms found by folding the angle,
the sea rose's tier by radius, the table coral's nearest plate), and the reef, the schools, the jellies, the turtles,
the anglerfish and the mantas each first pick the one or two animals under the pixel with a cheap test and then draw
only those. Compile + first draw is back near the 22 Nov figures on both tiers.

- **Base tier (phones; desktop Auto / High):** the whole scene: reef, far ranges, whale fall, whale, mantas,
  anglerfish, schools, turtles, jellies, plankton, bubbles, light shafts, every music response.
- **Native (desktop Max) and up:** adds the lantern light the anglerfish throw on the reef and the fish, the maker's
  mark, the midnight glyph and volumetric light shafts.
- **Cinema and up:** adds the finest ornament (the full anglerfish with pectoral fins, tendrils, spines and filigree;
  the fish's whips, plumes and scale lattice; the comb jelly and the oral arms; the whale's far fin and wake; the
  turtle's far flipper and scales; the canyon walls and the caustic net).
