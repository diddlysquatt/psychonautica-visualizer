# src/

The engine, cut into small files so you never have to open the 3 MB built file. **You do not need anything
here to make a scene**: a scene lives in `scenes/<key>/` and never needs an engine change.

- `manifest.json`: the order in which the parts are joined. `tools/build.mjs` (or `build.py`) concatenates them
  and pastes the scenes in at the `//@scene ...` and `/*@scene ...*/` placeholders.
- `shell-head.html`, `style.css`, `shell-body.html`, `shell-tail.html`: the page around the script.
- `js/NN-name.js`: the engine script in order. The files are pieces of ONE function body, not modules: none of
  them loads on its own, and names are shared across all of them (and with every scene).

What each part holds, and how one frame is made: [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md).

Changing the engine: open an issue first; edit the part here, never `dist/`; rebuild with
`node tools/build.mjs . dist/psychonautica-visualizer.html`; run `node tools/check-scene.mjs` on several scenes
of different kinds and watch a full Auto Show cycle. It must keep working offline from a double click, with no
dependencies, and existing scenes must look the same. The sources are kept with LF line ends; the build writes
the file with the line ends recorded in `manifest.json`.
