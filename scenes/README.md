# scenes/

One folder per scene. The build tools read every folder here; a folder whose name starts with `_` (the
template) is built only when you name it. A new folder is picked up automatically: no list to edit.

## What is in a scene folder

| File | Needed | What it is |
|---|---|---|
| `scene.glsl` | yes | JavaScript declaring the GLSL shader as a template string, ``const R_<KEY> = `...`;``. Defines `void realm()`. |
| `helpers.js` | yes (may be empty) | Top-level JavaScript helpers. Every top-level name starts with the key. |
| `entry.js` | yes | The scene object `{ key, name, src, fb, syms, init, frame, ... },` (ends with a comma). |
| `scene.json` | yes | `key`, `name`, `description`, `author`, `license`, `builtin`, and the Auto Show rows `show` and `auto`. |
| `README.md` | for the collection | What it is, how it moves with the music, its framings, its weak points. |
| `thumb.jpg` | for the collection | The home framing, from `check-out/<key>/thumb.jpg` after the check. |

Every field is explained in [docs/SCENE-CONTRACT.md](../docs/SCENE-CONTRACT.md). To start a new scene, copy
`_template/` with `python tools/new-scene.py <key> "NAME"` (walk-through:
[docs/MAKE-A-SCENE.md](../docs/MAKE-A-SCENE.md)).

## The scenes

The name people see, then the key (the folder name, used in links: `?scenes=<key>`). Each folder's README
says how the scene is built. The built-in scenes are large (40 to 165 kB of code each); for reading, start with
`_template/` (10 kB, commented line by line), then `ech0/`, the smallest built-in one.

| Name | Key | What it is |
|---|---|---|
| ABYSS | `abyss` | a living neon reef in the deep sea |
| BOXX 7 | `boxx` | an endless dive through boxes, each opening onto a different world |
| CAR0M | `carom` | a brass marble machine trading volleys of porcelain, a ruby riding the lift |
| Elf | `cathedral` | machine elves and recursive vaults |
| SUC1NT | `chroma` | a garden of succulent rosettes and cacti, with moths |
| CR0AK | `croak` | a choir of poison dart frogs on springy reeds; a tiny gold frog takes the bass |
| CYMA | `cyma` | a temple of singing sand, crossed by travelling sound waves |
| ECH0 | `ech0` | a neon waveform emblem fed back into itself: a tunnel of its own echoes |
| ESCHR | `eschr` | a living temple city of terraces, screws and pistons |
| ISOBAR | `flux` | liquid screenprint contour fields |
| BB1LY | `foam` | porous fractal chambers |
| MUMM3 | `gate` | a neon chrysanthemum funnel |
| HOSHI 88 | `hoshi` | a superflat smiling cosmos |
| L1M1T | `hypr` | hyperbolic jewel tilings |
| KAMI 9 | `kami` | an origami animal procession |
| KLNN | `klnn` | Kleinian curl architecture |
| KN0TT | `knott` | living neon knotwork |
| KUB1K | `kubik` | a world of carved tiki cubes dancing to the horizon |
| LED 06 | `lattice` | hyperbolic LED honeycombs |
| DALA62 | `mandala` | a living jewelled mandala |
| MARBL | `marbl` | liquid marbling played live |
| BOOMB0X | `merc` | a cartoon sound-system wall of little music machines |
| OPTIK | `optik` | neon op-art on black paper |
| DIAT0M | `petri` | a living microscope slide |
| GL1PH | `scribe` | an alchemical codex on a great gold seal |
| SOL 70 | `sol` | superflat flower power |
| GUILL0 | `spiro` | engraved neon banknotes |
| SWARM | `swarm` | a murmuration of light among ringed worlds |
| T3RM | `termcity` | an endless city of skyscrapers built from tiny characters |
| TESS4 | `tess` | neon four-dimensional wireframes |
| TYK3S | `tykes` | interlocking clockwork machine elves, laughing |
| UMI POP | `umi` | an enormous whirlpool of little squid, pouring down forever |
| VOID 9 | `void9` | an endless stained-glass cathedral |
