# AGENTS.md

You are a coding agent and someone has asked you for a scene ("make me a scene that does X"), to get this
running, or to change this project. This page is the map and the rules. It is short on purpose: read it all,
then the two docs it points to. (`CLAUDE.md` only points here; this file is the single source of truth.)

## What this is

The Psychonautica visualizer: an audio-reactive WebGL2 music visualizer that runs from ONE HTML file with no
dependencies (`dist/psychonautica-visualizer.html`, works from a double click, offline). It travels through
**scenes**: full-screen GLSL shaders, each with a small JavaScript part that turns the music into smooth
numbers. Its Auto Show runs everything hands-off: which scene, for how long, the camera distance, the
kaleidoscope, the transitions. People add scenes of their own; that is what this repository is for.

The single file is BUILT from small files, so you never need to open anything large.
In the code a scene is called a "realm" (`REALMS`, `goRealm`); it is the same thing.

## Get it running (first five minutes)

```
git clone https://github.com/diddlysquatt/psychonautica-visualizer.git
cd psychonautica-visualizer
node tools/build.mjs . dist/psychonautica-visualizer.html   # builds the whole visualizer (Node 18+, nothing to install)
npm install                                                 # once: Playwright, needed only by the check tool
node tools/check-scene.mjs _template                        # sheet in check-out/template/ (no underscore)
```

To show the person the result, tell them to double-click the built `.html` file (or open it in a browser).
There is no server and no build step beyond that one command. Python 3.8+ can build too
(`python tools/build.py ...`, same bytes). Run every command from the repository root.

## Map

```
AGENTS.md                 this page
docs/MAKE-A-SCENE.md      walk-through, smallest example, checklist  <- read first
docs/SCENE-CONTRACT.md    everything a scene receives and must do    <- read before writing scene code
docs/ART-DIRECTION.md     what makes a scene belong here, what gets it sent back
docs/PITFALLS.md          what fails or compiles slowly (Windows!), NaN, washout, phones
docs/TESTING.md           the check tool, line by line, and what it cannot see
docs/SCENE-PACKS.md       one-file scenes people can add; docs/PLAYLISTS.md  scene sets, order, links
docs/ARCHITECTURE.md      the engine in one page (only needed for engine work)
scenes/<key>/             one folder per scene: scene.glsl, helpers.js, entry.js, scene.json, README.md, thumb.jpg
scenes/_template/         a small complete commented scene: copy it (tools/new-scene.py does)
src/                      the engine in parts (manifest.json, shell-*.html, style.css, js/NN-name.js)
tools/                    new-scene.py, build.py / build.mjs, check-scene.mjs, pack.py, gallery.py, split.py
dist/                     built output (never edit by hand)
```

## The rules

1. **A scene lives in its own folder and nowhere else.** Never edit `src/` or another scene to make yours
   work. A scene never needs an engine change. Never edit `dist/` by hand.
2. **Follow the contract exactly** (`docs/SCENE-CONTRACT.md`): the GLSL inside the `R_<KEY>` backticks defines
   `void realm()` and contains no further backtick or `${`; all state in `V.c`; `rand()` never `Math.random()`; every top-level JavaScript name
   starts with the scene key; no NaN; divide your coordinates by `uZoom` and stay full and lit from zoom
   0.15 to 2.5; the base quality tier stays light, extras go under `#if HD>=1`; respect the viewer's
   settings (contract section 12: anything you move with your own `dt` clock is multiplied by `S.speed`).
3. **The music must be visible, and the scene must transform with it.** Bass, mids and highs each drive
   something different; something changes structure on `F.onImpact` / `F.onSection`; motion is smooth and
   on the beat.
4. **Look at what you made.** Run the check, open the contact sheet image, and judge it against
   `docs/ART-DIRECTION.md` (washout, one hue flooding, dark frames, speckle and sway are the usual
   failures). A passing check is not a good scene. Say honestly what is still weak.
5. **Original work only.** No copied shaders, no recreations of other people's art, characters or games,
   no bundled music. The scene only draws: no network, storage, DOM access, timers or `eval`.
6. **Files are UTF-8 with LF line ends.** Keep the scene key, the folder name and `key:` in `entry.js` equal.

## Commands (run from the repository root)

```
python tools/new-scene.py <key> "NAME" --author "..." --description "..."   # start from the template
node tools/build.mjs . dist/<key>.html --scenes <key>     # small build with one scene (or: python tools/build.py ...)
node tools/check-scene.mjs <key>                          # checks + check-out/<key>/sheet.jpg   (needs: npm install)
python tools/pack.py <key>                                # dist/scenes/<key>.scene.js, the shareable pack
node tools/build.mjs . dist/psychonautica-visualizer.html # the whole visualizer (new scene folders join automatically)
python tools/gallery.py                                   # gallery/index.html from scenes/*/scene.json
```

The key is 2 to 24 lowercase letters / digits, starting with a letter. **No Python?** Building and checking
need only Node. To start a scene without `new-scene.py`, copy `scenes/_template/` to `scenes/<key>/` and in
its files replace `R_TEMPLATE` with `R_<KEY>` (upper case), every `template` name prefix (`templateInit`,
`templateFrame`, `templateCounts`) with your key, `key:'template'` and `name:'TEMPLATE'` with yours, and in
`scene.json` set `key`, `name`, `author`, `description` and `"builtin": false`. Packing needs Python.

## The loop

1. Read `docs/MAKE-A-SCENE.md`, then `docs/SCENE-CONTRACT.md`. Look at `scenes/_template/` and at one or
   two built-in scenes near your idea (each has a `README.md`; `scenes/README.md` lists them all, and
   `ech0` is the smallest built-in one). Built-in scenes are large; read the parts you need, not all of it.
2. `new-scene.py`, build, run the check once before changing anything.
3. Write down the design (idea, scale, colour, music map, transformation, framing), then code in small steps.
4. Check, LOOK at `check-out/<key>/sheet.jpg`, fix, repeat. Compare the response numbers before and after
   each change: they must not fall. On Windows add `--gl hardware` for a real compile time.
5. Fill in `scene.json` and `README.md`, copy `check-out/<key>/thumb.jpg` into the scene folder, make the pack.
6. To contribute: one pull request adding one folder `scenes/<key>/` (`CONTRIBUTING.md`).

When you report back to the person: what the scene is, what each part of the music drives, the check's
result line and compile time, where the built file is so they can watch it, and what is still weak.

## Engine work

Only when asked for it. Read `docs/ARCHITECTURE.md` and `src/README.md`; edit the part in `src/js/`;
rebuild; run the check on several scenes of different kinds and watch a full Auto Show cycle. The
single-file build must keep working offline from a double click, with no dependencies, and existing scenes
must look the same afterwards.
