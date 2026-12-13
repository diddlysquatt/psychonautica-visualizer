# Psychonautica Visualizer

A music visualizer you can get lost in. Put on your music and it travels by itself through 31 hand-made
scenes that dance to what it hears: endless flowers, stained-glass cathedrals, cities of boxes, swarms,
marbled paper, machine elves. It runs in a browser from one HTML file. No install, no account, nothing sent
anywhere.

It is a gift. Use it at home, at a party, on stage. And if you want a scene that does not exist yet, this
repository is set up so that you, or a coding agent you point at it, can make one.

**Run it now:** <https://psychonautica.net/visualizer/> (launch it or download the one file), or
<https://diddlysquatt.github.io/psychonautica-visualizer/>. **Gallery of scenes:**
<https://diddlysquatt.github.io/psychonautica-visualizer/gallery/>

| | | |
|---|---|---|
| ![SUC1NT](scenes/chroma/thumb.jpg) | ![KUB1K](scenes/kubik/thumb.jpg) | ![SOL 70](scenes/sol/thumb.jpg) |
| ![LED 06](scenes/lattice/thumb.jpg) | ![ESCHR](scenes/eschr/thumb.jpg) | ![MARBL](scenes/marbl/thumb.jpg) |

## Start here: pick what you want to do

| You want to | Do this | Then read |
|---|---|---|
| Just watch it | Open the link above, or double-click `dist/psychonautica-visualizer.html` | "Run it" below |
| Get the code onto your computer | `git clone https://github.com/diddlysquatt/psychonautica-visualizer.git` (or Code > Download ZIP on GitHub) | this page |
| Make a new scene | `python tools/new-scene.py <key> "NAME"`, build, check | [docs/MAKE-A-SCENE.md](docs/MAKE-A-SCENE.md) |
| Have a coding agent make one | Point it at this repository and say what you want | [AGENTS.md](AGENTS.md) (written for it) |
| Share a scene | `python tools/pack.py <key>` makes one file | [docs/SCENE-PACKS.md](docs/SCENE-PACKS.md), [CONTRIBUTING.md](CONTRIBUTING.md) |
| Change the engine | Open an issue first | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) |

Rules that are never broken: a scene lives in its own folder `scenes/<key>/` and never needs an engine
change; the visualizer stays ONE file that works offline from a double click; scenes are original work;
never edit `dist/` by hand (it is built). The full list for scenes is in
[docs/SCENE-CONTRACT.md](docs/SCENE-CONTRACT.md#14-hard-rules).

## Run it

- **Online:** open the link above.
- **Offline:** download `dist/psychonautica-visualizer.html` and double-click it. That one file is the whole
  thing. To build it yourself from the sources: `node tools/build.mjs . dist/psychonautica-visualizer.html`
  (Node 18+) or `python tools/build.py . dist/psychonautica-visualizer.html` (Python 3.8+), from the
  repository folder. Nothing to install for that.
- Choose **my music** or drop songs or a folder anywhere. The first new song plays immediately.
  Without music, **enter** starts a silent beat. You can also use a microphone or share computer audio where supported.
- **Library** (**M**) lets you play all songs, one album or a playlist. Albums use the parent
  folder, then a readable album tag, then Singles. Choose **new playlist** and select songs, or use
  **+** beside any song. In a playlist, **×** only removes membership. In all songs or an album,
  removing a song deletes the browser copy after confirmation. Originals on your device stay put.
  The library and last playing choice are local to this browser. Keep your originals in case storage is cleared.
- Use **[** and **]** for songs, **G** for controls, **H** to hide or show the interface and **?** for
  all shortcuts. On a phone, hold the picture for controls. Auto Show chooses scenes and effects for you.
- **Make a video:** the Studio button opens the Recording Studio: pick a song, lay out which scene plays
  when, with which transition and settings, and render the video right in the page.
 
- It needs a browser with WebGL2 (any current Chrome, Edge, Firefox or Safari). It runs on phones; a
  computer with a graphics card shows far more detail (Controls > Quality: Max, or "advanced" beside it
  for Native, Cinema and the other fixed steps).
- A note on comfort: scenes flash and move with the music. The Flashes control turns that down, and the
  visualizer starts calmer if your system asks for reduced motion.

## Make it yours

Open Controls > Scenes > Edit to switch scenes on and off, put them in your own order, give each its own
length, save that as a playlist, or copy a link that opens the visualizer on your set. Add a scene someone
else made with **add pack** and find it again under **added**. Details: [docs/PLAYLISTS.md](docs/PLAYLISTS.md),
[docs/SCENE-PACKS.md](docs/SCENE-PACKS.md).

## Make a scene

A scene is a small folder: one GLSL shader and a few lines of JavaScript that turn the music into numbers.
You do not have to read the engine.

```
python tools/new-scene.py aurora "AURORA"                # start from the template
node tools/build.mjs . dist/aurora.html --scenes aurora  # a small build with only your scene: open it
npm install
node tools/check-scene.mjs aurora         # checks, and a contact sheet to look at
python tools/pack.py aurora                              # one file you can share
```

- Start here: [docs/MAKE-A-SCENE.md](docs/MAKE-A-SCENE.md)
- Everything a scene receives and must do: [docs/SCENE-CONTRACT.md](docs/SCENE-CONTRACT.md)
- What makes a scene belong: [docs/ART-DIRECTION.md](docs/ART-DIRECTION.md)
- What goes wrong: [docs/PITFALLS.md](docs/PITFALLS.md) · Testing: [docs/TESTING.md](docs/TESTING.md)
- Working with a coding agent? Point it at [AGENTS.md](AGENTS.md). It is written for that.

Every built-in scene is in [`scenes/`](scenes/) with its source and a README, so there are 31 worked
examples to learn from ([scenes/README.md](scenes/README.md) lists them).

## Share a scene

- **Just share it:** `tools/pack.py` makes one `.scene.js` file. Post it in
  [Discussions](https://github.com/diddlysquatt/psychonautica-visualizer/discussions); anyone can add it
  with "+ Scene". (A scene pack is code: only add packs from people you trust.)
- **Into the collection:** open a pull request that adds your scene's folder. It is reviewed, built into
  the visualizer and shown in the gallery. See [CONTRIBUTING.md](CONTRIBUTING.md).

Questions, ideas, things you made with it: the
[Discussions](https://github.com/diddlysquatt/psychonautica-visualizer/discussions) board is the forum.
Bugs: [Issues](https://github.com/diddlysquatt/psychonautica-visualizer/issues).

## How the repository is laid out

```
dist/psychonautica-visualizer.html   the visualizer, built (never edit it by hand)
scenes/<key>/                        one folder per scene (shader, JavaScript, scene.json, README, thumb)
scenes/_template/                    the starting point for a new scene
src/                                 the engine, in small parts
tools/                               build, new-scene, check-scene, pack, gallery
docs/                                the guides
gallery/                             the scene gallery page (generated)
```

Each of `scenes/`, `src/`, `tools/` and `docs/` has a short README saying what is in it.

The single file is built from `src/` and `scenes/` by `tools/build.py` or `tools/build.mjs` (same result;
use Python 3.8+ or Node 18+). Nothing else is needed to build. [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
describes the engine in one page.

## Licence

Copyright Stoned Ape / Psychonautica and contributors.

The code (the engine and the scenes) is released under the MIT License: see [LICENSE](LICENSE) and
[NOTICE.md](NOTICE.md). In plain words: use it, change it, share it and sell it, for anything, including
paid VJ work, shows and videos. Just keep the licence notice with copies of the code.

**What you make with it is yours.** Videos, recordings, live visuals and screenshots made with the
visualizer belong to whoever made them.

## Credits

Made by Stoned Ape / Psychonautica, with a lot of help from AI coding agents. Scenes in `scenes/` name
their authors in `scene.json`.
