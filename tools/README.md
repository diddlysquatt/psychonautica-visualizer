# tools/

Run every tool from the repository root. Python tools need Python 3.8+ (standard library only); Node tools
need Node 18+. `-h` prints each tool's own help.

| Tool | What it does |
|---|---|
| `new-scene.py <key> "NAME" [--author ..] [--description ..]` | Copies `scenes/_template/` to `scenes/<key>/` and renames everything to your key. (No Python: `AGENTS.md` says how to copy it by hand.) |
| `build.mjs <root> <out.html> [--scenes a,b]` | Builds the single-file visualizer from `src/` and `scenes/`. `--scenes` makes a small build with only those scenes. |
| `build.py` | The same in Python; both give the same bytes (the pull-request workflow compares them). |
| `check-scene.mjs <key or file.scene.js>` | Static checks, a headless run over a test track, the response to each part of the music, a contact sheet. Needs `npm install` once. See [docs/TESTING.md](../docs/TESTING.md). |
| `pack.py <key>` | Writes `dist/scenes/<key>.scene.js`, the one-file scene pack people add with "+ Scene". See [docs/SCENE-PACKS.md](../docs/SCENE-PACKS.md). |
| `gallery.py [--out DIR]` | Writes the gallery page from every `scenes/*/scene.json` and `thumb.jpg`. |
| `split.py` | Maintainers only: cuts a single-file visualizer back into `src/` and `scenes/`. |
| `_lib.py` | Shared code for the Python tools. |

Outputs go to `dist/` and `check-out/`; neither is part of a scene pull request.
