/* ========================= offline (music video) rendering =========================
   Frame-by-frame, independent of real time: the decoded track is analysed on a virtual clock by an FFT that
   mimics the AnalyserNodes, each frame renders at whatever quality was asked for (however slow), and frames are
   encoded in the page with WebCodecs. Driven by scripts/render-viszualizerrr.mjs. */
function makeFFT(N) {
  const lev = Math.log2(N) | 0, rev = new Uint32Array(N), cos = new Float32Array(N / 2), sin = new Float32Array(N / 2), win = new Float32Array(N);
  for (let i = 0; i < N; i++) { let r = 0; for (let b = 0; b < lev; b++) r |= ((i >> b) & 1) << (lev - 1 - b); rev[i] = r; }
  for (let i = 0; i < N / 2; i++) { cos[i] = Math.cos(2 * Math.PI * i / N); sin[i] = -Math.sin(2 * Math.PI * i / N); }
  for (let i = 0; i < N; i++) win[i] = 0.42 - 0.5 * Math.cos(2 * Math.PI * i / N) + 0.08 * Math.cos(4 * Math.PI * i / N); // Blackman, as AnalyserNode
  const re = new Float32Array(N), im = new Float32Array(N);
  return (x, mag) => {
    for (let i = 0; i < N; i++) { re[rev[i]] = x[i] * win[i]; im[rev[i]] = 0; }
    for (let size = 2; size <= N; size <<= 1) {
      const half = size >> 1, stepT = N / size;
      for (let i = 0; i < N; i += size) for (let j = 0; j < half; j++) {
        const k = j * stepT, a = i + j, b = a + half, tr = re[b] * cos[k] - im[b] * sin[k], ti = re[b] * sin[k] + im[b] * cos[k];
        re[b] = re[a] - tr; im[b] = im[a] - ti; re[a] += tr; im[a] += ti;
      }
    }
    for (let i = 0; i < N / 2; i++) mag[i] = Math.hypot(re[i], im[i]) / N;
  };
}
function fakeAnalyser(N, smoothing) {
  const fft = makeFFT(N), buf = new Float32Array(N), mag = new Float32Array(N / 2), sm = new Float32Array(N / 2);
  const take = () => { const end = Math.round(OFF.clock * OFF.sr); for (let i = 0; i < N; i++) { const j = end - N + i; buf[i] = j >= 0 && j < OFF.pcm.length ? OFF.pcm[j] : 0; } };
  return {
    fftSize: N, frequencyBinCount: N / 2,
    getFloatFrequencyData(out) { take(); fft(buf, mag); for (let i = 0; i < N / 2; i++) { sm[i] = smoothing * sm[i] + (1 - smoothing) * mag[i]; out[i] = sm[i] > 0 ? 20 * Math.log10(sm[i]) : -200; } },
    getFloatTimeDomainData(out) { take(); out.set(buf.subarray(0, out.length)); }
  };
}
const OFFLINE = {
  async load(bytes, opts) {
    opts = opts || {};
    // frame-by-frame renders may visit any realm: wait until every realm is prepared (normally already true)
    while (glReady && !realmsSettled() && !PREPARE.error) await new Promise((r) => setTimeout(r, 30));
    if (!AU.init()) throw new Error('no audio');
    const reuse = !!OFF.buffer && bytes === OFF.buffer;
    const ab = bytes instanceof ArrayBuffer ? bytes : bytes.buffer;
    const buf = reuse ? OFF.buffer : await AU.ctx.decodeAudioData(ab.slice(0));
    const pcm = reuse ? OFF.pcm : new Float32Array(buf.length);
    if (!reuse) {
      for (let c = 0; c < buf.numberOfChannels; c++) {
        const data = buf.getChannelData(c);
        for (let i = 0; i < data.length; i++) pcm[i] += data[i] / buf.numberOfChannels;
      }
    }
    OFF.buffer = opts.keepAudio ? buf : null;
    AU.stopAll(); clearInterval(AU.fastTimer); AU.resetAnalysis(); CUE_VIS.section = 0; CUE.secCount = 0;
    OFF.on = true; OFF.pcm = pcm; OFF.sr = buf.sampleRate; OFF.clock = 0; OFF.tick = 0;
    AU.anaF = fakeAnalyser(1024, 0); AU.anaS = fakeAnalyser(4096, 0.5); AU.mode = 'offline';
    rand = mulberry(opts.seed ?? 1234567);
    journeyRand=mulberry((opts.seed ?? 1234567)^0x51f15e7d);
    Object.assign(D, { cur: null, nxt: null, upcoming: null, queue: null, peek: null, mix: 0, history: [], bag: [], cycle: 0,
      spin: 0, spinT: 0, mutN: 0, tc: [0, 0], barsIn: 0, timeIn: 0, realmBars: 0, realmTime: 0,
      lastMut: 0, phraseBase: 0, symRot: 0, symRotT: 0, hue: rand(), palFrom: 0, palTo: 0,
      palFromObj: null, palT: 1, palDur: 4, barCount: 0, lastStyle: -1, hurry: false });
    for (const R of REALMS) { delete R._kalLast; delete R._kalOut; delete R._zFirst; delete R._zEnd; }
    const first = opts.first ?? 0;
    D.cur = makeVisit(first); resetRealmBag(first); WAVES.length = 0; HOLE.fill(0);
    Object.assign(PTR, { x: 0, y: 0, tx: 0, ty: 0, px: 0, py: 0, vx: 0, vy: 0, lx: 0, ly: 0,
      sx: 0, sy: 0, hold: 0, inf: 0, press: 0, active: 0, down: false, downT: 0, lastMove: -99,
      lastTap: -9, latched: false, dragged: false, pinch0: 0, zoom0: .8, zoom: .8, zoomT: .8, grav: 0 });
    PTR.pts.clear();
    // Feedback and exposure are state too. A repeat render with the same seed must start from black.
    for (const target of [RT.A, RT.B, RT.N, ...RT.fb, ...RT.down, ...RT.up, RT.hi]) if (target) clearTarget(target);
    for (const target of RT.expo) { gl.bindFramebuffer(gl.FRAMEBUFFER, target.fbo); gl.clearColor(0.47, 0, 0, 1); gl.clear(gl.COLOR_BUFFER_BIT); }
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    hideSplash(); setMinimal(true); document.body.classList.add('clean-embed-mode');
    $('#splash').style.display = 'none';
    viewMotionReset(); smoothReset(); FLOW.t = 0; FLOW.breath = 0; FOLD.visit = null; AUTO.fx = null; PULSE_LP.x = PULSE_LP.y = 0;
    // Offline sessions are independent performances, including camera springs and continuous-route custody.
    ZOOMS.v=0;ZOOMS.push=0;ZOOMS.pushT=-9;
    autoZoomReset();
    VOID9_J=null;
    TIME = 0; RTIME = 0; FHIST.length = 0; for (const e of SPEC_RING.buf) e.t = -1e9; Object.assign(EXPO_FAST, { until: -1e9, ref: false, was: false, end: -1e9, w: 0 });
    return buf.duration;
  },
  // render frame n of a video at fps; analysis runs LOOK ahead of the frame, exactly as in live playback
  frame(n, fps, analyseOnly, offset = 0) {
    OFF.skip = !!analyseOnly;
    const target = n / fps + offset + LOOK;
    while (OFF.tick + 0.01 <= target + 1e-9) { OFF.tick += 0.01; OFF.clock = OFF.tick; AU.fastTick(); }
    OFF.clock = target;
    step(1 / fps);
    return { realm: D.cur ? D.cur.R.name : '', bpm: +F.bpm.toFixed(1), drop: F.onDrop };
  },
  enc: null, chunks: [], err: '',
  async startEncoder(o) {
    if (!glReady) throw new Error('Prepare the visualizer before starting an encoder');
    resize(); // size explicitly, without advancing audio, travel or feedback
    if (!window.VideoEncoder) throw new Error('WebCodecs VideoEncoder is not available');
    const cfg = { codec: o.codec, width: canvas.width, height: canvas.height, bitrate: o.bitrate, framerate: o.fps, latencyMode: 'quality' };
    if (/^avc1/.test(o.codec)) cfg.avc = { format: 'annexb' };
    const sup = await VideoEncoder.isConfigSupported(cfg);
    if (!sup.supported) throw new Error('encoder config not supported: ' + o.codec);
    this.chunks = []; this.err = '';
    this.enc = new VideoEncoder({ output: (ch) => { const d = new Uint8Array(ch.byteLength); ch.copyTo(d); this.chunks.push({ key: ch.type === 'key', ts: ch.timestamp, d }); }, error: (e) => { this.err = String(e); } });
    this.enc.configure(cfg);
    return { width: cfg.width, height: cfg.height };
  },
  async encode(n, fps) {
    const vf = new VideoFrame(canvas, { timestamp: Math.round(n * 1e6 / fps), duration: Math.round(1e6 / fps) });
    this.enc.encode(vf, { keyFrame: n % (fps * 2) === 0 }); vf.close();
    while (this.enc.encodeQueueSize > 6) await new Promise((r) => setTimeout(r, 2));
    if (this.err) throw new Error(this.err);
  },
  async finish() { await this.enc.flush(); this.enc.close(); },
  // hand encoded chunks to the driver (base64 keeps the CDP transfer simple)
  take() {
    const out = this.chunks.map((c) => { let s = ''; const d = c.d; for (let i = 0; i < d.length; i += 0x8000) s += String.fromCharCode.apply(null, d.subarray(i, i + 0x8000)); return { key: c.key, ts: c.ts, b64: btoa(s) }; });
    this.chunks = []; return out;
  }
};

/* ============================ RECORDING STUDIO ENGINE ============================ */
const STUDIO_FORMAT = 'psychonautica-studio';
const STUDIO_FOLDS = [['auto', 'Auto'], ['0', 'Off'], ['1', 'Left–right mirror'], ['2', 'Four-way mirror'],
  ...[3, 4, 5, 6, 8, 12, 16].map(n => [String(n), n + '-fold'])];
const STUDIO_TRANSITIONS = [['auto', 'Auto'], ...TRANS];
const STUDIO_QUALITIES = [['auto', 'Adaptive'], ['low', 'Low'], ['medium', 'Medium'], ['high', 'High'],
  ['ultra', 'Native'], ['cinema', 'Cinema'], ['insane', 'Insane'], ['extreme', 'Extreme'], ['offline', 'Offline']];
const STUDIO_SIZES = [['640x360', '360p'], ['1280x720', '720p'], ['1920x1080', '1080p'],
  ['1080x1920', '1080 × 1920 · Portrait'], ['2560x1440', '1440p'], ['3840x2160', '4K']];
const STUDIO_LENGTHS = [[15, '15 s'], [30, '30 s'], [60, '1 min'], [90, '1.5 min'], [120, '2 min'], [180, '3 min'], [300, '5 min']];
/* A cue's look (2026-11-26). Each picture setting of the Controls panel may be set per cue; a setting the cue leaves
   out is Auto: the Auto Show's own choice for the keys it drives, the plain default for the others. Settings glide to
   the cue's values over its blend time. palette: 'auto' or a palette number; zoom: 'auto' (the camera tour) or a held
   framing from the scene's own row; variation: 'keep' continues the same picture of the same scene (only the look
   changes), 'new' (default, as before) starts a fresh variation through the transition. */
const STUDIO_LOOK_KEYS = ['dose', 'reactivity', 'flashes', 'speed', 'motionSmooth', 'colorSpeed', 'saturation', 'trails', 'warp', 'bloom', 'chroma'];
const STUDIO_LOOK_RANGE = { dose: [0, 2], reactivity: [.3, 2.5], flashes: [0, 1], speed: [0, 2.5], motionSmooth: [0, 1], colorSpeed: [0, 6],
  saturation: [0, 1.6], trails: [0, 1], warp: [0, 1.5], bloom: [0, 1.6], chroma: [0, 1.5] };
const STUDIO_ZOOMS = [['auto', 'Auto (camera tour)'], ['far', 'Wide'], ['home', 'Normal'], ['close', 'Close']];
const STUDIO_PALETTES = [['auto', 'Auto'], ...PALETTES.map((pal, i) => [String(i), pal.name])];
const STUDIO_BLENDS = [.25, .5, 1, 1.25, 1.5, 2, 3, 4, 6, 8];
function studioLibrary() {
  return REALMS.flatMap((r, i) => r.gone || r.pack && !(r.pack.text || r.pack.src) ? [] :
    [{i, key:r.key, name:r.name, pack:r.pack?.text || r.pack?.src || null}]);
}
function studioCatalog() { return new Map(studioLibrary().map(r => [r.key, r])); }
function studioNumber(value, min, max, label, integer = false) {
  if (!Number.isFinite(value) || value < min || value > max || (integer && !Number.isInteger(value))) {
    throw new Error(label + ' must be ' + min + '–' + max + '.');
  }
  return value;
}
function studioChoice(value, options, label) {
  if (!options.some(([key]) => key === value)) throw new Error('Select a valid ' + label + '.');
  return value;
}
// An edit keeps the full song timeline. The renderer receives only the shot
// playing at In and the cue changes strictly inside the selected range.
function studioRangeCues(rows,start,end) {
  if (!rows.length) return [];
  let first=0;
  while (first+1 < rows.length && rows[first+1].at <= start) first++;
  const selected=[{...rows[first], at:start}];
  for (let i=first+1; i<rows.length && rows[i].at<end; i++) selected.push(rows[i]);
  return selected;
}
function studioReadCue(cue,index,catalog,lo,hi) {
  if (!cue || !catalog.has(cue.scene)) throw new Error('Scene unavailable at cue ' + (index + 1) + '.');
  const read = { at:studioNumber(cue.at,lo,hi,'Cue time'), scene:cue.scene,
    fold:studioChoice(cue.fold,STUDIO_FOLDS,'cue fold'),
    transition:studioChoice(cue.transition,STUDIO_TRANSITIONS,'cue transition'),
    duration:studioNumber(cue.duration,.05,8,'Transition length') };
  // the look fields are optional: a project from before them reads exactly as it did
  if (cue.look !== undefined) {
    if (!cue.look || typeof cue.look !== 'object' || Array.isArray(cue.look)) throw new Error('Cue ' + (index + 1) + ' has damaged settings.');
    const look = {};
    for (const key of Object.keys(cue.look)) {
      const range = STUDIO_LOOK_RANGE[key];
      if (!range) throw new Error('Cue ' + (index + 1) + ' has an unknown setting (' + key + ').');
      look[key] = studioNumber(cue.look[key], range[0], range[1], 'Cue ' + (index + 1) + ' ' + ((CONTROLS.find((c) => c.key === key) || { label: key }).label)); // the panel's own name (Beat pickup, not reactivity)
    }
    if (Object.keys(look).length) read.look = look;
  }
  if (cue.palette !== undefined && studioChoice(String(cue.palette), STUDIO_PALETTES, 'cue palette') !== 'auto') read.palette = String(cue.palette);
  if (cue.zoom !== undefined && studioChoice(cue.zoom, STUDIO_ZOOMS, 'cue camera') !== 'auto') read.zoom = cue.zoom;
  if (cue.variation !== undefined && studioChoice(cue.variation, [['new'], ['keep']], 'cue variation') === 'keep') read.variation = 'keep';
  return read;
}
// 'keep' only means something after a cue of the same scene; anywhere else the cue starts a fresh visit as before
function studioTidyCues(cues) {
  cues.forEach((cue, i) => { if (cue.variation === 'keep' && (i === 0 || cues[i - 1].scene !== cue.scene)) delete cue.variation; });
  return cues;
}
function studioProject(value) {
  const studioSceneByKey = studioCatalog();
  if (!value || value.format !== STUDIO_FORMAT || value.version !== 1) throw new Error('Choose a Recording Studio project (.studio.json).');
  const track = value.audio;
  if (!track || typeof track.name !== 'string' || !track.name.trim() || track.name.length > 256) throw new Error('The project needs a song.');
  const duration = studioNumber(track.duration, .05, 24 * 3600, 'Song length');
  const start = studioNumber(value.start, 0, duration, 'In point');
  const end = studioNumber(value.end, 0, duration, 'Out point');
  const seed = studioNumber(value.seed, 0, 4294967295, 'Seed', true);
  const sceneSeconds = studioChoice(value.sceneSeconds, STUDIO_LENGTHS, 'Auto Show scene length');
  const transition = studioChoice(value.transition, STUDIO_TRANSITIONS, 'Auto Show transition');
  const mode = studioChoice(value.mode, [['auto'], ['directed']], 'show mode');
  let packKeys;
  if (value.packKeys !== undefined) {
    if (!Array.isArray(value.packKeys) || value.packKeys.some(key => typeof key !== 'string' || !studioSceneByKey.get(key)?.pack))
      throw new Error('Install the scene packs used by this project in Scenes > Edit, or supply each pack to the local renderer.');
    packKeys = [...new Set(value.packKeys)];
  }
  let sceneKeys;
  if (value.sceneKeys !== undefined) {
    if (!Array.isArray(value.sceneKeys) || !value.sceneKeys.length || value.sceneKeys.length > studioSceneByKey.size
      || new Set(value.sceneKeys).size !== value.sceneKeys.length || value.sceneKeys.some(key => !studioSceneByKey.has(key))) {
      throw new Error('This scene collection includes a scene outside this build. Open the project in the matching visualizer.');
    }
    sceneKeys = [...value.sceneKeys];
  }
  const s = value.output || {};
  const output = {
    width: studioNumber(s.width, 64, 4096, 'Width', true),
    height: studioNumber(s.height, 64, 4096, 'Height', true),
    fps: studioNumber(s.fps, 15, 60, 'Frame rate', true),
    quality: studioChoice(s.quality, STUDIO_QUALITIES, 'render quality'),
    detail: studioNumber(s.detail, .5, 4, 'Detail'),
  };
  if (output.width % 2 || output.height % 2) throw new Error('Width and height must be even.');
  if (end - start + 1e-8 < 1 / output.fps) throw new Error('Select a song range at least one video frame long.');
  if (!Array.isArray(value.cues) || value.cues.length > 1000) throw new Error('A project can contain up to 1,000 cues.');
  if (mode === 'directed' && !value.cues.length) throw new Error('Add a first scene.');
  let previousFrame = -1;
  const cues = value.cues.map((cue, i) => {
    const read = studioReadCue(cue,i,studioSceneByKey,start,end);
    const at = read.at;
    const frame = Math.ceil((at - start) * output.fps - 1e-8);
    if ((i === 0 && at !== start) || frame <= previousFrame || at >= end || (i > 0 && frame >= studioFrameCount(start, end, output.fps))) {
      throw new Error('Start the first cue at In and place later cues on different frames before Out.');
    }
    previousFrame = frame;
    return read;
  });
  studioTidyCues(cues);
  return { format: STUDIO_FORMAT, version: 1, audio: { name: track.name, duration }, mode, start, end, seed, sceneSeconds, transition, cues, output, ...(sceneKeys ? {sceneKeys} : {}), ...(packKeys?.length ? {packKeys} : {}) };
}
function studioFrameCount(start, end, fps) { return Math.max(1, Math.ceil((end - start) * fps - 1e-8)); }
function studioPinFold(visit, fold) {
  if (!visit || !visit.kal) return;
  if (fold === 'auto') { // back to the Auto Show's own fold plan (only a visit a cue pinned has to change)
    if (visit._studioPinned) { visit.kal = autoKalPlan(visit); visit._studioPinned = false; }
    return;
  }
  const n = Number(fold);
  Object.assign(visit.kal, { on: false, fold: n, seq: [n === 1 ? 0 : n], i: 0, t: 0, bars: 0,
    minT: Infinity, maxT: Infinity, keen: n > 0, phase: n ? 'fold' : 'open', n: n ? 1 : 0 });
  visit._studioPinned = true;
}
// the value the Auto Show gives an effect key right now (as autoUpdate computes it)
function studioAutoValue(key) {
  const fx = AUTO.fx, top = { trails: 1, warp: 1.5, bloom: 1.6, chroma: 1.5, flashes: DEFAULTS.flashes, colorSpeed: 6 };
  return fx && Number.isFinite(fx[key]) ? clamp(fx[key], 0, top[key]) : Number(STUDIO.base.S[key]);
}
const studioSmooth = (u) => u * u * (3 - 2 * u);
// a cue's look: settings start gliding toward the cue's values (or back to Auto) over `dur` seconds (0: at once)
function studioApplyLook(cue, t, dur) {
  const base = STUDIO.base, look = cue.look || {}, glide = [];
  for (const key of STUDIO_LOOK_KEYS) {
    const autoKey = AUTO_KEYS.includes(key), own = look[key] !== undefined;
    const toAuto = !own && autoKey && !base.manual.has(key);
    const to = own ? look[key] : toAuto ? null : Number(base.S[key]);
    const from = autoKey ? Number(E[key]) : Number(S[key]);
    if (!toAuto && autoKey) AUTO.manual.add(key);
    if (toAuto && !AUTO.manual.has(key)) continue; // already the Auto Show's
    glide.push({ key, from: Number.isFinite(from) ? from : Number(base.S[key]), to, toAuto });
  }
  STUDIO.glide = { t0: t, dur: Math.max(0, dur), keys: glide };
  studioGlide(t);
  // palette: a held palette fades in over the blend (at least the engine's usual 1.5 s)
  const pal = cue.palette ?? 'auto';
  if (pal !== 'auto') {
    S.palette = pal; AUTO.manual.add('palette');
    if (D.palTo !== Number(pal)) { if (dur > 0) setPalette(Number(pal), Math.max(1.5, dur)); else { D.palTo = Number(pal); D.palT = 1; D.palFromObj = null; } }
  } else if (base.manual.has('palette')) S.palette = base.S.palette;
  else { AUTO.manual.delete('palette'); S.palette = base.S.palette; }
  AUTO.seen.palette = S.palette;
}
function studioGlide(t) {
  const g = STUDIO.glide; if (!g || !g.keys.length) return;
  const u = g.dur > 0 ? clamp((t - g.t0) / g.dur, 0, 1) : 1, e = studioSmooth(u);
  for (const item of g.keys) {
    const to = item.toAuto ? studioAutoValue(item.key) : item.to;
    S[item.key] = u >= 1 && item.toAuto ? STUDIO.base.S[item.key] : lerp(item.from, to, e);
    if (u >= 1 && item.toAuto) AUTO.manual.delete(item.key);
    AUTO.seen[item.key] = S[item.key];
  }
  if (u >= 1) g.keys = [];
}
// a cue's camera: 'auto' hands the framing back to the Auto Show's camera tour; a held framing glides there and stays
function studioApplyZoom(cue, visit, t, dur) {
  const want = cue.zoom || 'auto';
  if (want === 'auto') {
    if (S.cameraMode === 'hold') { S.cameraMode = STUDIO.base.S.cameraMode; AUTOZ.visit = null; } // arrives home again, then tours
    STUDIO.cam = null; return;
  }
  S.cameraMode = 'hold';
  const z = showOf(visit.R).z, to = clamp(z[want === 'far' ? 0 : want === 'close' ? 2 : 1], ZOOM_MIN, ZOOM_MAX), from = PTR.zoomT;
  if (!(dur > 0)) { PTR.zoomT = PTR.zoom = to; ZOOMS.v = 0; STUDIO.cam = null; return; }
  STUDIO.cam = { from, to, t0: t, dur: Math.max(dur * 1.5, 2.5, Math.abs(Math.log(to / from)) * 7) };
}
function studioCamera(t) {
  const c = STUDIO.cam; if (!c) return;
  const u = clamp((t - c.t0) / c.dur, 0, 1);
  PTR.zoomT = Math.exp(lerp(Math.log(c.from), Math.log(c.to), studioSmooth(u)));
  if (u >= 1) STUDIO.cam = null;
}
const STUDIO = {
  project: null, first: null, nextCue: 1, origin: 0, next: 0,
  validate: studioProject,
  prepare(value) {
    if (PREPARE.requested) throw new Error('Open a new render session to change project settings.');
    const p = STUDIO.project = studioProject(value);
    const studioScenes = studioLibrary(), studioSceneByKey = studioCatalog();
    STUDIO.catalog = studioSceneByKey;
    const directed = OFF.directed = p.mode === 'directed';
    const chosen = directed ? [...new Set(p.cues.map(c => studioSceneByKey.get(c.scene).i))]
      : p.sceneKeys ? p.sceneKeys.map(key => studioSceneByKey.get(key).i) : null;
    if (!directed) {
      SCN.mode = 'shuffle'; SCN.only = new Set(p.sceneKeys || studioScenes.map(r => r.key)); SCN.linkSecs = 0; SCN.rev++;
    }
    PREPARE.only = chosen || studioScenes.map(r => r.i);
    const pool = chosen || studioScenes.map(r => r.i);
    STUDIO.first = directed ? pool[0] : pool[Math.floor(mulberry(p.seed)() * pool.length)];
    Object.assign(S, { autoShow: true, favMode: 'all', sceneDuration: directed ? 0 : p.sceneSeconds,
      journeyMinutes: 0, symmetry: 'auto', transition: directed ? 'auto' : p.transition, hud: false,
      quality: p.output.quality, detail: p.output.detail });
    AUTO.manual.delete('symmetry');
    for (const key of ['quality', 'detail', 'transition']) {
      AUTO.manual.add(key); AUTO.seen[key] = S[key]; E[key] = S[key];
    }
    // every load starts from these settings, so a render (or a preview seek) never inherits a previous cue's look
    STUDIO.base = { S: Object.fromEntries([...STUDIO_LOOK_KEYS, 'palette', 'cameraMode'].map(k => [k, S[k]])), manual: new Set(AUTO.manual) };
    prepareVisualizer('full');
  },
  get progress() {
    const scenes = preparationScenes();
    return { ready: scenes.filter(R => R.ready).length, total: scenes.length, done: glReady,
      error: PREPARE.error, failed: scenes.filter(R => R.failed).map(R => R.name) };
  },
  async load(bytes, keepAudio = false) {
    if (!glReady || gl.isContextLost()) throw new Error('The render session needs a working WebGL context.');
    const p = STUDIO.project;
    const missing = preparationScenes().filter(R => R.failed || (R.hd || 0) !== wantedHD());
    if (missing.length) throw new Error('Unable to prepare ' + missing.map(R => R.name).join(', ') + ' at this quality.');
    const duration = await OFFLINE.load(bytes, { seed: p.seed, first: STUDIO.first, keepAudio });
    if (Math.abs(duration - p.audio.duration) > .4 || p.end > duration + .1) {
      throw new Error('This song length differs from the saved project. Select the original track.');
    }
    STUDIO.origin = Math.floor(p.start * p.output.fps);
    STUDIO.next = 0;
    STUDIO.nextCue = 1;
    // back to the settings the session started with, then the opening cue's look at once
    const base = STUDIO.base;
    for (const [k, v] of Object.entries(base.S)) { S[k] = v; AUTO.seen[k] = v; }
    for (const k of [...STUDIO_LOOK_KEYS, 'palette']) if (base.manual.has(k)) AUTO.manual.add(k); else AUTO.manual.delete(k);
    STUDIO.glide = null; STUDIO.cam = null;
    if (OFF.directed) {
      studioPinFold(D.cur, p.cues[0].fold);
      studioApplyLook(p.cues[0], p.start, 0);
      studioApplyZoom(p.cues[0], D.cur, p.start, 0);
    }
    return duration;
  },
  frame(n, fps, skip) {
    const p = STUDIO.project;
    const t = p.start + (n - STUDIO.origin) / fps;
    if (OFF.directed) {
      while (STUDIO.nextCue < p.cues.length && p.cues[STUDIO.nextCue].at <= t + 1e-8) {
        const i = STUDIO.nextCue++, cue = p.cues[i];
        const ri = STUDIO.catalog.get(cue.scene).i;
        const available = (p.cues[i + 1]?.at ?? p.end) - t;
        const blend = clamp(cue.duration, 1 / fps, Math.max(1 / fps, available));
        let visit;
        if (cue.variation === 'keep') {
          // the same picture goes on: only its look changes (the visit queued or fading in, else the one on screen)
          visit = D.queue?.[4] || D.nxt || D.cur;
          if (cue.fold !== 'auto' || visit._studioPinned) studioPinFold(visit, cue.fold);
        } else {
          visit = makeVisit(ri);
          studioPinFold(visit, cue.fold);
          D.upcoming = visit; // incoming scene informs the automatic transition picker
          const style = cue.transition === 'auto' ? pickStyle('phrase') : TRANS.findIndex(([key]) => key === cue.transition);
          goRealm(ri, cue.duration, style, true, visit);
          D.dur = style === 7 ? 1 / fps : blend;
        }
        studioApplyLook(cue, t, blend);
        studioApplyZoom(cue, visit, t, blend);
      }
      studioGlide(t); studioCamera(t);
    }
    STUDIO.next = n + 1;
    return OFFLINE.frame(n, fps, skip, p.start - STUDIO.origin / fps);
  },
};

/* ============================ MP4 WRITER (2026-11-26) ============================
   A small ISO-BMFF muxer for the in-page export: one video track (H.264 or VP9) and one audio track (AAC or Opus).
   Samples are written as they come out of the encoders, straight after an mdat header; the sample tables (moov) follow
   at the end and the mdat size is patched in last. out.append(bytes) writes at the running end of the file,
   out.patch(pos, bytes) rewrites earlier bytes. */
function studioMp4(out, v, a) {
  const enc = new TextEncoder();
  const cat = (parts) => { let n = 0; for (const p of parts) n += p.length; const r = new Uint8Array(n); let o = 0; for (const p of parts) { r.set(p, o); o += p.length; } return r; };
  const bytes = (n, fill) => { const b = new Uint8Array(n), d = new DataView(b.buffer); fill(d); return b; };
  const u8 = (x) => Uint8Array.of(x & 255), u16 = (x) => bytes(2, d => d.setUint16(0, x)), u32 = (x) => bytes(4, d => d.setUint32(0, x >>> 0));
  const i32 = (x) => bytes(4, d => d.setInt32(0, x)), u64 = (x) => bytes(8, d => { d.setUint32(0, Math.floor(x / 4294967296)); d.setUint32(4, x >>> 0); });
  const str = (s) => enc.encode(s), zeros = (n) => new Uint8Array(n);
  const box = (type, ...parts) => { const body = cat(parts.flat()); return cat([u32(body.length + 8), str(type), body]); };
  const full = (type, version, flags, ...parts) => box(type, u8(version), u8(flags >> 16), u16(flags & 0xffff), ...parts);
  const table = (type, version, rows, kinds) => { // a FullBox holding a count and rows of 32-bit fields ('u' / 's' signed)
    const w = kinds.length, body = new Uint8Array(rows.length * 4), d = new DataView(body.buffer);
    for (let i = 0; i < rows.length; i++) { if (kinds[i % w] === 's') d.setInt32(i * 4, rows[i]); else d.setUint32(i * 4, rows[i] >>> 0); }
    return full(type, version, 0, u32(rows.length / w), body);
  };
  const matrix = [0x10000, 0, 0, 0, 0x10000, 0, 0, 0, 0x40000000].map(u32);
  const desc = (d) => d ? (d instanceof ArrayBuffer ? new Uint8Array(d) : new Uint8Array(d.buffer, d.byteOffset, d.byteLength)).slice() : null;
  const tracks = [];
  const track = (kind, timescale, info) => { const t = { kind, id: tracks.length + 1, timescale, info, dur: [], size: [], sync: [], cto: [], chunks: [], end: -1, desc: null, first: null }; tracks.push(t); return t; };
  const V = track('video', v.fps * 1000, v), A = a ? track('audio', a.sampleRate, a) : null;
  // ftyp, then an mdat with a 64-bit size patched at the end
  const head = cat([box('ftyp', str('isom'), u32(512), str('isom'), str('iso2'), str(/^avc/.test(v.codec) ? 'avc1' : 'iso6'), str('mp41')),
    u32(1), str('mdat'), u64(0)]);
  const mdatAt = head.length - 16;
  out.append(head);
  function sample(t, chunk, meta, dur, cto) {
    if (!t.desc && meta?.decoderConfig?.description) t.desc = desc(meta.decoderConfig.description);
    const data = new Uint8Array(chunk.byteLength); chunk.copyTo(data);
    const at = out.pos;
    if (t.end === at && t.chunks.length) t.chunks[t.chunks.length - 1].n++; else t.chunks.push({ off: at, n: 1 });
    out.append(data); t.end = out.pos;
    t.size.push(data.length); t.dur.push(dur); t.cto.push(cto);
    if (chunk.type === 'key') t.sync.push(t.size.length);
  }
  const frameUnits = 1000;
  return {
    video(chunk, meta) { // decode order; the presentation time comes from the timestamp (no B-frames expected, but kept correct)
      const pts = Math.round(chunk.timestamp * v.fps / 1e6) * frameUnits, dts = V.size.length * frameUnits;
      sample(V, chunk, meta, frameUnits, pts - dts);
    },
    audio(chunk, meta) {
      if (A.first === null) A.first = chunk.timestamp;
      const n = chunk.duration ? Math.round(chunk.duration * a.sampleRate / 1e6) : /^mp4a/.test(a.codec) ? 1024 : 960;
      sample(A, chunk, meta, n, 0);
    },
    get frames() { return V.size.length; },
    finish() {
      const mdatEnd = out.pos;
      const total = (t) => t.dur.reduce((x, y) => x + y, 0);
      const movieMs = Math.max(...tracks.map(t => Math.round(total(t) * 1000 / t.timescale)));
      const runs = (list) => { const r = []; for (const x of list) { if (r.length && r[r.length - 1][1] === x) r[r.length - 1][0]++; else r.push([1, x]); } return r.flat(); };
      const trak = (t) => {
        const ms = Math.round(total(t) * 1000 / t.timescale), video = t.kind === 'video';
        const tkhd = full('tkhd', 0, 3, u32(0), u32(0), u32(t.id), u32(0), u32(ms), zeros(8), u16(0), u16(video ? 0 : 1), u16(video ? 0 : 0x100), u16(0),
          ...matrix, u32(video ? v.width * 65536 : 0), u32(video ? v.height * 65536 : 0));
        let entry;
        if (video) {
          const codecBox = /^avc/.test(v.codec) ? box('avcC', t.desc || new Uint8Array(0))
            : full('vpcC', 1, 0, u8(Number(v.codec.split('.')[1]) || 0), u8(Number(v.codec.split('.')[2]) || 31), u8((8 << 4) | (1 << 1)), u8(1), u8(1), u8(1), u16(0));
          const name = zeros(32);
          entry = box(/^avc/.test(v.codec) ? 'avc1' : 'vp09', zeros(6), u16(1), u16(0), u16(0), zeros(12), u16(v.width), u16(v.height),
            u32(0x480000), u32(0x480000), u32(0), u16(1), name, u16(0x18), u16(0xffff), codecBox, box('pasp', u32(1), u32(1)));
        } else if (/^mp4a/.test(a.codec)) {
          // AudioSpecificConfig from the encoder, or the plain AAC-LC one
          const rates = [96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000], si = Math.max(0, rates.indexOf(a.sampleRate));
          const asc = t.desc && t.desc.length ? t.desc : Uint8Array.of((2 << 3) | (si >> 1), ((si & 1) << 7) | (a.channels << 3));
          const dcd = cat([u8(0x40), u8(0x15), zeros(3), u32(a.bitrate), u32(a.bitrate), u8(0x05), u8(asc.length), asc]);
          const es = cat([u16(0), u8(0), u8(0x04), u8(dcd.length), dcd, u8(0x06), u8(1), u8(0x02)]);
          entry = box('mp4a', zeros(6), u16(1), zeros(8), u16(a.channels), u16(16), u16(0), u16(0), u32(a.sampleRate * 65536 >>> 0),
            full('esds', 0, 0, u8(0x03), u8(es.length), es));
        } else {
          // Opus: the pre-skip from the encoder's OpusHead when it gives one
          const head = t.desc && t.desc.length >= 19 ? t.desc : null, preSkip = head ? head[10] | (head[11] << 8) : 312;
          entry = box('Opus', zeros(6), u16(1), zeros(8), u16(a.channels), u16(16), u16(0), u16(0), u32(48000 * 65536 >>> 0),
            box('dOps', u8(0), u8(a.channels), u16(preSkip), u32(a.sampleRate), u16(0), u8(0)));
        }
        const stbl = [full('stsd', 0, 0, u32(1), entry), table('stts', 0, runs(t.dur), 'uu')];
        if (t.cto.some(x => x !== 0)) stbl.push(table('ctts', 1, runs(t.cto), 'us'));
        if (video) stbl.push(table('stss', 0, t.sync, 'u'));
        stbl.push(full('stsz', 0, 0, u32(0), u32(t.size.length), bytes(t.size.length * 4, d => t.size.forEach((s, i) => d.setUint32(i * 4, s)))));
        const stsc = []; t.chunks.forEach((c, i) => { if (!stsc.length || stsc[stsc.length - 2] !== c.n) stsc.push(i + 1, c.n, 1); });
        stbl.push(table('stsc', 0, stsc, 'uuu'));
        stbl.push(full('co64', 0, 0, u32(t.chunks.length), bytes(t.chunks.length * 8, d => t.chunks.forEach((c, i) => { d.setUint32(i * 8, Math.floor(c.off / 4294967296)); d.setUint32(i * 8 + 4, c.off >>> 0); }))));
        // AAC encoders start with priming samples: an edit list skips them when the encoder says how many (a negative first timestamp)
        const skip = !video && t.first < 0 ? Math.round(-t.first * t.timescale / 1e6) : 0;
        const edts = skip ? [box('edts', full('elst', 0, 0, u32(1), u32(Math.round((total(t) - skip) * 1000 / t.timescale)), i32(skip), u16(1), u16(0)))] : [];
        const minf = box('minf', video ? full('vmhd', 0, 1, zeros(8)) : full('smhd', 0, 0, zeros(4)),
          box('dinf', full('dref', 0, 0, u32(1), full('url ', 0, 1))), box('stbl', ...stbl));
        const mdia = box('mdia', full('mdhd', 0, 0, u32(0), u32(0), u32(t.timescale), u32(total(t)), u16(0x55c4), u16(0)),
          full('hdlr', 0, 0, u32(0), str(video ? 'vide' : 'soun'), zeros(12), str(video ? 'Video\0' : 'Sound\0')), minf);
        return box('trak', tkhd, ...edts, mdia);
      };
      const moov = box('moov', full('mvhd', 0, 0, u32(0), u32(0), u32(1000), u32(movieMs), u32(0x10000), u16(0x100), zeros(10), ...matrix, zeros(24), u32(tracks.length + 1)),
        ...tracks.filter(t => t.size.length).map(trak));
      out.append(moov);
      out.patch(mdatAt + 8, u64(mdatEnd - mdatAt));
    }
  };
}

/* Studio's isolated preview. The audio clock drives the same cue scheduler as the offline renderer. */
function studioDownload(blob, name) {
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url; link.download = name;
  document.body.appendChild(link); link.click(); link.remove();
  setTimeout(() => URL.revokeObjectURL(url), 60000);
}
function studioError(error) { return error instanceof Error ? error.message : String(error); }
function studioFormatTime(time) {
  const cs = Math.max(0, Math.round((Number(time) || 0) * 100));
  return Math.floor(cs / 6000) + ':' + ((cs % 6000) / 100).toFixed(2).padStart(5, '0');
}
// Take the peak of every source channel in each equal-duration interval.
// A short snare between display samples, or a stereo hit with opposite phase,
// still gets a marker at its actual position in the song.
function studioAudioPeaks(buffer) {
  if (!buffer || !buffer.length) return [];
  const bins = Math.min(512,buffer.length), peaks = new Array(bins).fill(0);
  for (let ch=0; ch<buffer.numberOfChannels; ch++) {
    const samples=buffer.getChannelData(ch);
    let start=0;
    for (let i=0;i<bins;i++) {
      const end=Math.floor((i+1)*samples.length/bins);
      let peak=peaks[i];
      for (let j=start;j<end;j++) peak=Math.max(peak,Math.abs(samples[j]));
      peaks[i]=Math.min(1,peak);
      start=end;
    }
  }
  return peaks;
}
function initStudioWorker() {
  document.body.classList.add('studio-worker');
  const toolbar = $('#studioWorkerTools'), play = $('#studioWorkerPlay'), record = $('#studioWorkerRecord');
  window.addEventListener('drop', e => { e.preventDefault(); e.stopImmediatePropagation(); }, true);
  const notify = (type, data = {}) => window.parent.postMessage({ studio: type, ...data }, '*');
  const note = (text, level = '') => notify('status', { text, level });
  let initialized = false, busy = false, cursor = 0, audio = null, capture = null, raf = 0, locator = 0;
  let p, previewSize, previewQ = 'high', captureLimit = '', exporting = null;
  let tickFrame = -1;
  let lastReport = -Infinity;
  const bytesLimit = 120 * 1024 * 1024;
  const enable = () => {
    play.disabled = busy || !!capture;
    play.textContent = audio ? 'Pause' : 'Play';
    record.textContent = capture ? 'Stop & save' : 'Record clip';
    record.disabled = busy || (!capture && !!captureLimit);
    record.title = captureLimit;
  };
  const setCursor = (time, state, scene) => notify('cursor', { time, state, scene });
  function previewDimensions(out) {
    const scale = Math.min(1, 960 / out.width, 540 / out.height);
    return { width: Math.max(2, Math.round(out.width * scale / 2) * 2),
      height: Math.max(2, Math.round(out.height * scale / 2) * 2) };
  }
  function bitrate() {
    const { width, height, fps } = p.output;
    return Math.round(clamp(width * height * fps * .13, 1.6e6, 36e6));
  }
  function stopAudio() {
    cancelAnimationFrame(raf);
    if (!audio) return;
    try { audio.stop(); } catch (_) { /* source may have reached Out */ }
    audio.disconnect();
    audio = null;
  }
  function stop(save = true) {
    stopAudio();
    if (capture && capture.mr.state !== 'inactive') {
      capture.save = save;
      capture.mr.stop();
    }
    setCursor(cursor, 'paused');
    enable();
  }
  async function drawAt(time, size, forceReset = false) {
    const { fps } = p.output;
    const n = STUDIO.origin + Math.min(studioFrameCount(p.start, p.end, fps) - 1,
      Math.max(0, Math.floor((time - p.start) * fps + 1e-8)));
    OFF.size = size;
    if (forceReset || n <= tickFrame) { await STUDIO.load(OFF.buffer, true); tickFrame = -1; }
    for (let i = STUDIO.next; i <= n; i++) {
      STUDIO.frame(i, fps, i < n - 5);
      if (i < n - 5 && i % 80 === 79) await new Promise(resolve => setTimeout(resolve, 0));
    }
    tickFrame = n;
    return D.cur.R.name;
  }
  function makeCapture(source) {
    // Copy while the WebGL back buffer is still valid. Some MediaRecorder implementations
    // drop the video track when a manually paced WebGL canvas is captured directly.
    const picture = document.createElement('canvas');
    picture.width = canvas.width; picture.height = canvas.height;
    const draw = picture.getContext('2d', { alpha: false });
    const video = picture.captureStream(p.output.fps);
    const dest = AU.ctx.createMediaStreamDestination();
    source.connect(dest);
    const tracks = [...video.getVideoTracks(), ...dest.stream.getAudioTracks()];
    let mediaRecorder;
    try {
      const mimeType = ['video/webm;codecs=vp8,opus', 'video/mp4;codecs=avc1.640034,mp4a.40.2', 'video/webm', 'video/mp4'].find(t => MediaRecorder.isTypeSupported(t));
      mediaRecorder = new MediaRecorder(new MediaStream(tracks), { ...(mimeType ? { mimeType } : {}),
        videoBitsPerSecond: bitrate(), audioBitsPerSecond: 192000 });
    } catch (error) {
      tracks.forEach(t => t.stop()); throw error;
    }
    const take = { mr: mediaRecorder, tracks, chunks: [], bytes: 0, save: true, partial: false, dest, source, frames: 0 };
    const release = () => { take.tracks.forEach(t => t.stop()); try { take.source.disconnect(take.dest); } catch (_) {} };
    const finish = () => {
      release();
      capture = null;
      notify('capture-state', { active: false });
      if (!take.save || !take.bytes) note('No video was saved.', 'error');
      else {
        const kind = take.mr.mimeType || 'video/webm';
        const ext = /mp4/i.test(kind) ? 'mp4' : 'webm';
        const name = p.audio.name.replace(/\.[^.]+$/, '').replace(/[\\/:*?"<>|]/g, '_');
        studioDownload(new Blob(take.chunks, { type: kind }), name + '-visualizer' + (take.partial ? '-partial' : '') + '.' + ext);
        note((take.partial ? 'Saved a partial clip.' : 'Saved ' + ext.toUpperCase() + '.') + ' ' + take.frames + ' frames drawn.');
      }
      enable();
    };
    mediaRecorder.onstop = finish;
    mediaRecorder.ondataavailable = (event) => {
      if (!event.data.size) return;
      take.chunks.push(event.data); take.bytes += event.data.size;
      if (take.bytes > bytesLimit && mediaRecorder.state !== 'inactive') { take.partial = true; stop(); }
    };
    mediaRecorder.onerror = () => {
      take.partial = true;
      if (mediaRecorder.state !== 'inactive') stop();
    };
    take.requestFrame = () => { draw.drawImage(canvas, 0, 0); take.frames++; };
    try { mediaRecorder.start(500); } catch (error) { release(); throw error; }
    return take;
  }
  async function run(recording) {
    if (busy) return;
    if (capture || (audio && !recording)) { stop(); return; }
    if (recording && captureLimit) return;
    if (recording) stopAudio();
    busy = true; enable();
    if (recording) notify('capture-state', { active: true });
    try {
      await AU.ctx.resume();
      if (AU.ctx.state !== 'running') throw new Error('Allow audio playback, then try again.');
      if (recording || cursor >= p.end) cursor = p.start;
      const offset = cursor;
      const end = Math.min(p.end, OFF.buffer.duration);
      if (end <= offset) throw new Error('Move the playhead before Out.');
      const size = recording ? p.output : previewSize;
      note(recording ? 'Preparing capture at ' + size.width + ' × ' + size.height + '…' : 'Preparing playback…');
      await drawAt(offset, size, recording);
      const source = AU.ctx.createBufferSource();
      source.buffer = OFF.buffer;
      source.connect(AU.ctx.destination);
      audio = source;
      if (recording) capture = makeCapture(source);
      // Leave just enough time for the first picture to enter the encoder before the sound.
      const when = AU.ctx.currentTime + .04;
      source.start(when, offset, end - offset);
      capture?.requestFrame();
      lastReport = -Infinity;
      const { fps } = p.output;
      const last = STUDIO.origin + studioFrameCount(p.start, p.end, fps) - 1;
      note(recording ? 'Recording in real time. Keep this tab visible.' : 'Playing selection.');
      const advance = () => {
        if (!audio) return;
        try {
          if (gl.isContextLost()) throw new Error('The preview graphics context was lost.');
          const now = AU.ctx.currentTime;
          cursor = clamp(offset + now - when, offset, end);
          const target = Math.min(last, STUDIO.origin + Math.floor((cursor - p.start) * fps + 1e-8));
          let scene = D.cur.R.name;
          if (target > tickFrame) {
            for (let n = STUDIO.next; n <= target; n++) scene = STUDIO.frame(n, fps, n !== target).realm;
            tickFrame = target;
            capture?.requestFrame();
          }
          if (cursor - lastReport >= .1) { setCursor(cursor, recording ? 'recording' : 'playing', scene); lastReport = cursor; }
          if (now >= when + end - offset) { cursor = end; stop(); if (!recording) note('Reached Out.'); return; }
          raf = requestAnimationFrame(advance);
        } catch (error) { if (capture) capture.partial = true; stop(); note(studioError(error), 'error'); }
      };
      raf = requestAnimationFrame(advance);
    } catch (error) { stop(false); note(studioError(error), 'error'); }
    finally { if (recording && !capture) notify('capture-state', { active: false }); busy = false; enable(); }
  }
  /* ---- Make video: frame by frame at the output size and quality, encoded here, written by the editor page ---- */
  // a yield that background tabs do not slow down (timers there can be held back for up to a minute)
  const tick = () => new Promise(resolve => { const c = new MessageChannel(); c.port1.onmessage = () => { c.port1.close(); resolve(); }; c.port2.postMessage(0); });
  const exportBitrate = (w, h, fps) => Math.round(clamp(w * h * fps * .16, 3e6, 80e6));
  async function pickVideo(width, height, fps) {
    const bitrate = exportBitrate(width, height, fps), avc = { avc: { format: 'avc' } };
    const vp9 = width * height * fps > 534e6 ? 'vp09.00.61.08' : 'vp09.00.51.08';
    for (const [codec, extra] of [['avc1.640034', avc], ['avc1.4d0034', avc], ['avc1.42e034', avc], [vp9, {}]]) {
      const cfg = { codec, width, height, bitrate, framerate: fps, latencyMode: 'quality', ...extra };
      try { if ((await VideoEncoder.isConfigSupported(cfg)).supported) return cfg; } catch (_) { /* try the next */ }
    }
    return null;
  }
  async function pickAudio(sampleRate, numberOfChannels) {
    if (!window.AudioEncoder) return null;
    for (const codec of ['mp4a.40.2', 'opus']) {
      if (codec === 'opus' && sampleRate !== 48000) continue;
      const cfg = { codec, sampleRate, numberOfChannels, bitrate: 192000 };
      try { if ((await AudioEncoder.isConfigSupported(cfg)).supported) return cfg; } catch (_) { /* try the next */ }
    }
    return null;
  }
  // build the scenes in use at a quality tier (Cinema and up compile richer shaders; the preview uses a lighter tier)
  async function useQuality(q, report) {
    S.quality = q; E.quality = q; AUTO.manual.add('quality'); AUTO.seen.quality = q;
    HD_NOW = wantedHD(); HDS.want = HD_NOW;
    const want = HD_NOW, scenes = preparationScenes(), deadline = performance.now() + 30 * 60e3;
    for (;;) {
      const done = scenes.filter(R => R.failed || (R.hd || 0) === want || R.hdFail === want).length;
      if (report) report(done, scenes.length);
      if (done === scenes.length) break;
      if (performance.now() > deadline) throw new Error('Building the scenes at this quality took too long. Choose a lower render quality.');
      if (!gl.isContextLost()) prepareInBackground();
      await new Promise(resolve => setTimeout(resolve, 30));
    }
    const bad = scenes.filter(R => !R.failed && (R.hd || 0) !== want);
    if (bad.length) throw new Error(bad.map(R => R.name).join(', ') + ' cannot be drawn at this render quality on this graphics card. Choose a lower render quality.');
  }
  function exportError(error) {
    const text = studioError(error);
    if (gl.isContextLost() || /context/i.test(text)) return 'The graphics card reset during the render. Try a lower render quality or a smaller size.';
    if (/allocat|memory|GPU target/i.test(text)) return 'The graphics card ran out of memory at this size and render quality. Choose a lower render quality or a smaller size.';
    return text;
  }
  // the file goes to the editor page in pieces of up to 4 MiB; it confirms what it has written, so memory stays small
  function makeOut() {
    const o = { pos: 0, stage: new Uint8Array(4 << 20), fill: 0, base: 0, sent: 0 };
    const post = (pos, data) => window.parent.postMessage({ studio: 'export-data', pos, data }, '*', [data]);
    o.flush = () => { if (!o.fill) return; const data = o.stage.slice(0, o.fill).buffer; post(o.base, data); o.sent += o.fill; o.base += o.fill; o.fill = 0; };
    o.append = (b) => {
      for (let i = 0; i < b.length;) {
        const n = Math.min(b.length - i, o.stage.length - o.fill);
        o.stage.set(b.subarray(i, i + n), o.fill); o.fill += n; i += n;
        if (o.fill === o.stage.length) o.flush();
      }
      o.pos += b.length;
    };
    o.patch = (pos, b) => { o.flush(); post(pos, b.slice().buffer); };
    return o;
  }
  async function exportVideo() {
    for (let i = 0; i < 600 && busy && !capture && !exporting; i++) await new Promise(resolve => setTimeout(resolve, 50)); // a preview seek finishing
    if (!initialized || busy || capture || exporting) { notify('export-end', { ok: false, text: 'The preview is busy. Try again in a moment.' }); return; }
    stopAudio(); busy = true; enable(); toolbar.hidden = true;
    const job = exporting = { cancel: false, acked: 0, wake: null };
    const { width, height, fps } = p.output, frames = studioFrameCount(p.start, p.end, fps);
    let venc = null, aenc = null, failed = null, wakeQ = null;
    const stopped = () => { if (job.cancel) throw new Error('cancelled'); if (failed) throw failed; if (gl.isContextLost()) throw new Error('context lost'); };
    const progress = (phase, done, total) => notify('export-progress', { phase, done, total });
    try {
      if (!window.VideoEncoder || !window.VideoFrame) throw new Error('This browser cannot make video files. Use a current Chrome or Edge.');
      const vcfg = await pickVideo(width, height, fps);
      if (!vcfg) throw new Error('This browser cannot make ' + width + ' × ' + height + ' video at ' + fps + ' fps. Choose a smaller size.');
      const src = OFF.buffer, channels = Math.min(2, src.numberOfChannels), rate = src.sampleRate;
      const acfg = await pickAudio(rate, channels);
      progress('scenes', 0, 1);
      await useQuality(p.output.quality, (done, total) => { stopped(); progress('scenes', done, total); });
      OFF.size = { width, height };
      await STUDIO.load(OFF.buffer, true); tickFrame = Infinity;
      resize();
      const out = makeOut();
      const mux = studioMp4(out, { codec: vcfg.codec, width, height, fps },
        acfg && { codec: acfg.codec, sampleRate: acfg.sampleRate, channels: acfg.numberOfChannels, bitrate: acfg.bitrate });
      const fail = (what) => (e) => { failed = failed || new Error('The ' + what + ' encoder stopped: ' + studioError(e)); wakeQ?.(); };
      venc = new VideoEncoder({ output: (c, m) => { try { mux.video(c, m); } catch (e) { failed = failed || e; } }, error: fail('video') });
      venc.configure(vcfg); venc.ondequeue = () => wakeQ?.();
      if (acfg) {
        aenc = new AudioEncoder({ output: (c, m) => { try { mux.audio(c, m); } catch (e) { failed = failed || e; } }, error: fail('sound') });
        aenc.configure(acfg); aenc.ondequeue = () => wakeQ?.();
      }
      const queueDrop = () => new Promise(resolve => { wakeQ = resolve; setTimeout(resolve, 50); });
      // the song from In, in step with the frames (silence past its end)
      const s0 = Math.round(p.start * rate), samples = Math.round(frames / fps * rate);
      const planes = Array.from({ length: channels }, (_, c) => src.getChannelData(c));
      let fed = 0;
      const feed = (until) => {
        until = Math.min(samples, Math.round(until * rate));
        while (aenc && fed < until) {
          const n = Math.min(4096, until - fed), data = new Float32Array(n * channels);
          for (let c = 0; c < channels; c++) {
            const a = Math.min(s0 + fed, planes[c].length), b = Math.min(s0 + fed + n, planes[c].length);
            data.set(planes[c].subarray(a, b), c * n);
          }
          const chunk = new AudioData({ format: 'f32-planar', sampleRate: rate, numberOfFrames: n, numberOfChannels: channels, timestamp: Math.round(fed * 1e6 / rate), data });
          aenc.encode(chunk); chunk.close(); fed += n;
        }
      };
      // the show from the top of the song up to In (the music analysis, the director, the camera), the last 3 s drawn
      for (let n = 0; n < STUDIO.origin; n++) {
        STUDIO.frame(n, fps, n < STUDIO.origin - 3 * fps);
        if (n % 120 === 119) { stopped(); progress('warm', n + 1, STUDIO.origin); await tick(); }
      }
      let lastNote = 0;
      for (let k = 0; k < frames; k++) {
        stopped();
        STUDIO.frame(STUDIO.origin + k, fps, false);
        const vf = new VideoFrame(canvas, { timestamp: Math.round(k * 1e6 / fps), duration: Math.round(1e6 / fps) });
        venc.encode(vf, { keyFrame: k % (fps * 2) === 0 }); vf.close();
        feed((k + 1) / fps + .5);
        while (venc.encodeQueueSize > 2 || (aenc && aenc.encodeQueueSize > 24)) { await queueDrop(); stopped(); }
        while (out.sent - job.acked > (48 << 20)) { await new Promise(resolve => { job.wake = resolve; }); stopped(); }
        const now = performance.now();
        if (now - lastNote > 250 || k === frames - 1) { lastNote = now; progress('frames', k + 1, frames); await tick(); }
      }
      feed(frames / fps);
      await venc.flush(); if (aenc) await aenc.flush();
      stopped();
      mux.finish(); out.flush();
      notify('export-end', { ok: true, frames, bytes: out.pos, sound: !!acfg, codec: vcfg.codec + (acfg ? ' + ' + acfg.codec : '') });
    } catch (error) {
      notify('export-end', { ok: false, cancelled: job.cancel, text: job.cancel ? '' : exportError(error) });
    } finally {
      for (const e of [venc, aenc]) { try { if (e && e.state !== 'closed') e.close(); } catch (_) { /* already closed */ } }
      exporting = null;
      try { await useQuality(previewQ); } catch (_) { /* the next preview load reports it */ }
      OFF.size = previewSize; tickFrame = Infinity;
      busy = false; enable(); toolbar.hidden = false;
      seek(cursor, true);
    }
  }
  async function seek(time, quiet = false) {
    if (!initialized || capture || busy || !Number.isFinite(time)) return;
    stopAudio();
    busy = true; enable();
    cursor = clamp(time, p.start, Math.min(p.end, OFF.buffer.duration));
    try { setCursor(cursor, 'paused', await drawAt(cursor, previewSize)); if (!quiet) note('Preview ready.'); }
    catch (error) { note(studioError(error), 'error'); }
    finally { busy = false; enable(); }
  }
  // Record clip films the preview as it plays; Make video has none of these limits (it renders frame by frame)
  function computeLimit() {
    captureLimit = '';
    if (!window.MediaRecorder || !canvas.captureStream) captureLimit = 'Real-time recording is unavailable here. Use Make video.';
    else if ((p.end - p.start) * (bitrate() + 192000) / 8 > bytesLimit) captureLimit = 'Too long to record in real time. Use Make video.';
    else if (p.output.width * p.output.height > 1920 * 1080 || (QUALITY[p.output.quality] || 1) > 1) captureLimit = 'Above 1080p or above Native quality, use Make video.';
    else if (MOBILE && p.output.quality === 'ultra') captureLimit = 'Native quality: use Make video on this device.';
  }
  // A change to the cues, their looks or In / Out that needs no other scenes is taken over at once (no new preparation)
  async function update(data) {
    for (let i = 0; i < 100 && busy && !exporting && !capture; i++) await new Promise(resolve => setTimeout(resolve, 50));
    try {
      if (!initialized || busy || capture || exporting) throw new Error('busy');
      const next = studioProject(data.project), ready = new Set(PREPARE.only || []);
      const same = next.mode === 'directed' && p.mode === 'directed' && JSON.stringify(next.output) === JSON.stringify(p.output) &&
        next.audio.name === p.audio.name && next.audio.duration === p.audio.duration;
      if (!same || !next.cues.every(c => ready.has(STUDIO.catalog.get(c.scene)?.i))) throw new Error('different scenes');
      stopAudio();
      p = next; computeLimit();
      STUDIO.project = studioProject({ ...next, output: { ...next.output, quality: previewQ } });
      STUDIO.first = STUDIO.catalog.get(next.cues[0].scene).i;
      tickFrame = Infinity; enable();
      notify('updated', { ok: true, limit: captureLimit });
      seek(clamp(Number(data.cursor) || cursor, p.start, p.end));
    } catch (_) { notify('updated', { ok: false }); }
  }
  async function prepare(data) {
    if (initialized || busy) return;
    busy = true;
    try {
      if (!(data.file instanceof File)) throw new Error('Select a song.');
      // Executable scenes come exclusively from the sandboxed document the editor created.
      // The project and messages carry only clip data and scene keys.
      const installed = document.getElementById('stInstalledScenes');
      if (installed) for (const source of JSON.parse(installed.textContent))
        await addSceneText(source, { persist:false, verify:false, replace:true });
      p = studioProject(data.project);
      cursor = clamp(Number(data.cursor) || p.start, p.start, p.end);
      previewSize = previewDimensions(p.output);
      computeLimit();
      const previewQuality = previewQ = (QUALITY[p.output.quality] || 1) > 1 || (MOBILE && p.output.quality === 'ultra') ? 'high' : p.output.quality;
      STUDIO.prepare({ ...p, output: { ...p.output, quality: previewQuality } });
      const deadline = performance.now() + 12 * 60 * 1000;
      let lastStatus = '';
      while (!STUDIO.progress.done) {
        const state = STUDIO.progress;
        if (state.error) throw new Error(state.error);
        if (performance.now() > deadline) throw new Error('Scene preparation timed out.');
        const status = 'Preparing scenes · ' + state.ready + ' / ' + state.total;
        if (status !== lastStatus) { note(status); lastStatus = status; }
        await new Promise(resolve => setTimeout(resolve, 100));
      }
      await STUDIO.load(await data.file.arrayBuffer(), true);
      const scene = await drawAt(cursor, previewSize);
      toolbar.hidden = false;
      initialized = true;
      notify('prepared', { peaks: studioAudioPeaks(OFF.buffer), limit: captureLimit });
      setCursor(cursor, 'paused', scene);
      note('Preview ready.');
    } catch (error) { notify('failed', { text: studioError(error) }); }
    finally { busy = false; enable(); }
  }
  play.addEventListener('click', () => run(false));
  record.addEventListener('click', () => run(true));
  window.addEventListener('message', e => {
    if (e.source !== window.parent || !e.data) return;
    if (e.data.studio === 'load') prepare(e.data);
    if (e.data.studio === 'seek') seek(e.data.time);
    if (e.data.studio === 'stop') stop();
    if (e.data.studio === 'update') update(e.data);
    if (e.data.studio === 'export') exportVideo();
    if (e.data.studio === 'export-cancel' && exporting) { exporting.cancel = true; exporting.wake?.(); }
    if (e.data.studio === 'export-ack' && exporting) { exporting.acked = e.data.bytes; exporting.wake?.(); }
  });
  document.addEventListener('visibilitychange', () => {
    if (document.hidden && audio) { if (capture) capture.partial = true; stop(); note('Preview paused when the tab was hidden.'); }
  });
  notify('worker-ready');
}

/* The editor holds the draft and the file. A change of scenes or video settings disposes the isolated renderer; a change
   of cues, looks or In / Out is handed to it as it is. Make video asks it to render the file and writes what it sends:
   through the browser's save dialog straight to disk where the browser allows it, else as one download at the end. */
function initStudioUI() {
  const dialog = $('#studioDialog'), screen = $('#stScreen'), status = $('#stStatus');
  const seek = $('#stSeek'), cues = $('#stCues'), wave = $('#stWave'), ctx = wave.getContext('2d');
  const theme = getComputedStyle(dialog);
  const waveColors = {
    range: theme.getPropertyValue('--active-fill').trim(),
    peaks: theme.getPropertyValue('--active-line').trim(),
    cue: theme.getPropertyValue('--accent').trim(),
    cursor: theme.getPropertyValue('--text').trim()
  };
  const inPoint = $('#stIn'), outPoint = $('#stOut'), size = $('#stSize'), fps = $('#stFps'), quality = $('#stQuality'), detail = $('#stDetail');
  const mode = $('#stMode'), seconds = $('#stSceneSeconds'), transition = $('#stTransition'), seed = $('#stSeed');
  const editor = $('#stEdit'), output = $('#stOutput'), close = $('#stClose'), open = $('#stOpen'), save = $('#stSave');
  const preview = $('#stPreview'), plan = $('#stPlan'), empty = $('#stEmpty'), make = $('#stMake'), saved = $('#stSaved');
  const exportBox = $('#stExport'), exportBar = $('#stExportBar'), exportText = $('#stExportText');

  const collection = $('#stCollection');
  let collectionKeys = null;
  function liveKeys() {
    const eligible = scnPlayable().map(i => REALMS[i]);
    const favs = S.favMode === 'favs' ? eligible.filter(r => S.favs.includes(r.key)) : [];
    const selected = favs.length ? favs : eligible;
    if (selected.some(r => r.pack && !(r.pack.text || r.pack.src))) throw new Error('Add the shareable file for this scene to use it in Studio.');
    return selected.map(r => r.key);
  }
  collection.addEventListener('change', () => {
    try {
      collectionKeys = collection.value === 'live' ? liveKeys() : null;
      edited(true); tell(collectionKeys ? collectionKeys.length + ' scenes in this show.' : '');
    } catch (error) { collectionKeys = null; collection.value = 'all'; tell(studioError(error), 'error'); }
  });
  let audioFile = null, track = null, start = 0, end = 0, cursor = 0, rows = [], peaks = [];
  let worker = null, workerJob = null, workerReady = false, fit = null, locked = false, loadId = 0, exportJob = null;
  const expanded = new Set();
  const tell = (text, level = '') => { status.dataset.level = level; status.textContent = text; };
  const randomSeed = () => crypto.getRandomValues(new Uint32Array(1))[0];
  const stem = (name) => name.replace(/\.[^.]+$/, '').replace(/[\\/:*?"<>|]/g, '_');
  function options(select, entries, selected) {
    for (const [value, title] of entries) select.add(new Option(title, value));
    select.value = String(selected);
  }
  options(size, STUDIO_SIZES, '1920x1080');
  options(quality, STUDIO_QUALITIES, 'high');
  options(seconds, STUDIO_LENGTHS, 30);
  options(transition, STUDIO_TRANSITIONS, 'auto');
  seed.value = String(randomSeed());
  function selectValue(select, value, title = value) {
    if (![...select.options].some(o => o.value === String(value))) select.add(new Option(title, value));
    select.value = String(value);
  }
  function resetWorker() {
    if (fit) { fit.disconnect(); fit = null; }
    if (worker) worker.remove();
    worker = null;
    workerJob = null;
    workerReady = false;
    screen.classList.remove('st-loaded');
    empty.hidden = false;
  }
  // all: the scenes or the video settings changed, so the preview has to be prepared again
  function edited(all) {
    if (!worker) return;
    if (all || !workerReady) { resetWorker(); tell('Settings changed. Prepare the preview to see them.'); return; }
    try { send({ studio: 'update', project: project(), cursor }); }
    catch (error) { tell(studioError(error), 'error'); }
  }
  const number = input => input.value === '' ? NaN : Number(input.value);
  const library = () => studioLibrary();
  // the cue in effect at a song time (the opening cue before the first change)
  function cueAt(time) { let found = rows[0]; for (const cue of rows) { if (cue.at <= time + 1e-8) found = cue; else break; } return found; }
  function makeCue(at, key) {
    return { at, scene: key || (studioCatalog().has(D.cur?.R.key) ? D.cur.R.key : library()[0].key), fold: 'auto', transition: 'dissolve', duration: 1.25 };
  }
  function withinSelection(cue) { return cue === opening || (cue.at > start && cue.at < end); }
  let opening = null;
  function findOpening() {
    opening = rows[0] || null;
    for (const cue of rows) { if (cue.at > start) break; opening = cue; }
  }
  function project() {
    const [width, height] = size.value.split('x').map(Number);
    const catalog = studioCatalog();
    const selected = studioRangeCues(rows,start,end);
    const used = mode.value === 'directed' ? selected.map(c => c.scene) : collectionKeys || [...catalog.keys()];
    const packKeys = [...new Set(used.filter(key => catalog.get(key)?.pack))];
    return studioProject({ format: STUDIO_FORMAT, version: 1, audio: track, start, end, packKeys,
      mode: mode.value, seed: number(seed), sceneSeconds: number(seconds), transition: transition.value,
      ...(mode.value === 'auto' && collectionKeys ? {sceneKeys: collectionKeys} : {}),
      cues: selected, output: { width, height, fps: number(fps), quality: quality.value, detail: number(detail) } });
  }
  function drawTimeline() {
    const { width, height } = wave;
    ctx.clearRect(0, 0, width, height);
    if (!track) return;
    const x = time => clamp(time / track.duration, 0, 1) * width;
    ctx.fillStyle = waveColors.range;
    ctx.fillRect(x(start), 0, x(end) - x(start), height);
    ctx.fillStyle = waveColors.peaks;
    const w = width / Math.max(1, peaks.length);
    for (let i = 0; i < peaks.length; i++) {
      const h = 1 + Math.sqrt(peaks[i]) * (height - 24);
      ctx.fillRect(i * w, (height - 12 - h) / 2, Math.max(1, w - 1), h);
    }
    if (mode.value === 'directed') {
      ctx.fillStyle = waveColors.cue;
      for (const cue of rows.filter(withinSelection)) {
        const keep = cue.variation === 'keep'; // a change of look within a scene: a lighter, shorter mark
        ctx.globalAlpha = keep ? .55 : 1;
        ctx.fillRect(x(Math.max(start,cue.at)), keep ? 10 : 0, 2, height - (keep ? 21 : 11));
      }
      ctx.globalAlpha = 1;
    }
    ctx.fillStyle = waveColors.cursor;
    ctx.fillRect(Math.min(width - 2, x(cursor)), 0, 2, height - 7);
  }
  function cueFrame(at) { return Math.ceil((at-start)*number(fps)-1e-8); }
  function hasCueFrame(at,except) {
    const frame=cueFrame(at);
    return rows.some(c=>c!==except && c.at>start && c.at<end && cueFrame(c.at)===frame);
  }
  function canAddAtCursor() {
    return !!track && rows.length<1000 && cursor>start && cursor<end &&
      cueFrame(cursor)>0 && cueFrame(cursor)<studioFrameCount(start,end,number(fps)) && !hasCueFrame(cursor,null);
  }
  function markCurrent() {
    const can = canAddAtCursor();
    for (const b of [$('#stAdd'), $('#stAddLook')]) { b.disabled = !can || locked; b.title = can ? '' : 'Move the playhead to a free spot between In and Out.'; }
    const current = cursor < start || cursor >= end ? -1 : rows.reduce((found, cue, i) => withinSelection(cue) && cursor + 1e-8 >= cue.at ? i : found, -1);
    [...cues.children].forEach((li, i) => { li.dataset.current = String(i === current); });
    $('#stPrevCue').disabled = !rows.some(c => withinSelection(c) && Math.max(start,c.at) < cursor - .001);
    $('#stNextCue').disabled = !rows.some(c => withinSelection(c) && Math.max(start,c.at) > cursor + .001);
  }
  function setPlayhead(time) {
    cursor = clamp(time, 0, track?.duration ?? 0);
    seek.value = String(cursor);
    $('#stClock').textContent = studioFormatTime(cursor);
    drawTimeline(); markCurrent();
  }
  function syncButtons() {
    const available = !!track;
    for (const el of [seek, inPoint, outPoint, $('#stMarkIn'), $('#stMarkOut')]) el.disabled = !available;
    preview.disabled = preview.hidden = !audioFile;
    $('#stPreviewChoose').hidden = !!audioFile;
    save.disabled = plan.disabled = !available || locked;
    make.disabled = !available || !audioFile || locked;
    make.title = !audioFile && available ? 'Choose the song first.' : '';
    close.disabled = open.disabled = locked;
    editor.disabled = output.disabled = locked;
    $('#stEmptyTitle').textContent = !audioFile ? 'No song selected' : 'Preview the selection';
    const loaded = AU.cur?.file;
    $('#stCurrentSong').hidden = !loaded || audioFile === loaded;
    markCurrent();
  }

  /* ---- cues ---- */
  const lookControl = (key) => CONTROLS.find(c => c.key === key) || { label: key, min: STUDIO_LOOK_RANGE[key][0], max: STUDIO_LOOK_RANGE[key][1], step: .01 };
  const lookText = (key, value) => { const c = lookControl(key); return c.fmt ? c.fmt(value) : String(+value.toFixed(2)); };
  const blendText = (v) => String(+(+v).toFixed(2)) + ' s';
  function lookSummary(cue) {
    const parts = [];
    if (cue.variation === 'keep') parts.push('same picture');
    for (const key of STUDIO_LOOK_KEYS) if (cue.look?.[key] !== undefined) parts.push(lookControl(key).label + ' ' + lookText(key, cue.look[key]));
    if (cue.palette && cue.palette !== 'auto') parts.push(PALETTES[Number(cue.palette)].name);
    if (cue.zoom && cue.zoom !== 'auto') parts.push('camera ' + STUDIO_ZOOMS.find(z => z[0] === cue.zoom)[1].toLowerCase());
    return parts.join(' · ');
  }
  // what the person has dialled in on the live Controls panel (settings the Auto Show still owns stay Auto)
  function liveLook(cue) {
    const look = {};
    for (const key of STUDIO_LOOK_KEYS) {
      const autoKey = AUTO_KEYS.includes(key), value = Number(S[key]);
      if ((autoKey && autoActive(key)) || !Number.isFinite(value)) continue;
      if (!autoKey && Math.abs(value - DEFAULTS[key]) < 1e-6) continue;
      look[key] = clamp(value, ...STUDIO_LOOK_RANGE[key]);
    }
    if (Object.keys(look).length) cue.look = look; else delete cue.look;
    if (!autoActive('palette') && S.palette !== 'auto' && PALETTES[Number(S.palette)]) cue.palette = String(S.palette); else delete cue.palette;
    if (!autoActive('symmetry') && STUDIO_FOLDS.some(([k]) => k === String(S.symmetry))) cue.fold = String(S.symmetry);
  }
  function commit(redraw = true) {
    studioTidyCues(rows);
    edited(); if (redraw) drawRows(); drawTimeline(); markCurrent();
  }
  function lookPanel(cue, i) {
    const box = document.createElement('div');
    box.className = 'st-look';
    const top = document.createElement('div');
    top.className = 'st-look-top';
    const choose = (label, entries, value, apply, tip) => {
      const wrap = document.createElement('label'), el = document.createElement('select');
      options(el, entries, value); el.dataset.f = label;
      if (tip) wrap.title = tip;
      el.addEventListener('change', () => { apply(el.value); commit(); });
      wrap.append(label, el); top.append(wrap); return el;
    };
    if (i > 0 && rows[i - 1].scene === cue.scene) {
      choose('Picture', [['new', 'Fresh variation'], ['keep', 'Keep the same picture']], cue.variation || 'new',
        v => { if (v === 'keep') cue.variation = 'keep'; else delete cue.variation; },
        'Keep: the scene goes on and only its look changes. Fresh: a new variation of the scene comes in through the transition.');
    }
    choose('Palette', STUDIO_PALETTES, cue.palette || 'auto', v => { if (v === 'auto') delete cue.palette; else cue.palette = v; });
    choose('Camera', STUDIO_ZOOMS, cue.zoom || 'auto', v => { if (v === 'auto') delete cue.zoom; else cue.zoom = v; });
    const grid = document.createElement('div');
    grid.className = 'st-sets';
    for (const key of STUDIO_LOOK_KEYS) {
      const c = lookControl(key), own = cue.look?.[key] !== undefined;
      const row = document.createElement('div');
      row.className = 'st-set'; row.dataset.auto = String(!own);
      const name = document.createElement('span'); name.textContent = c.label;
      const range = document.createElement('input');
      const value = own ? cue.look[key] : DEFAULTS[key];
      Object.assign(range, { type: 'range', min: c.min, max: c.max, step: c.step, value: String(c.unmap ? c.unmap(value) : value) });
      range.dataset.f = 'set-' + key;
      range.setAttribute('aria-label', c.label + ' for cue ' + (i + 1));
      const shown = document.createElement('output'); shown.textContent = own ? lookText(key, value) : '';
      const auto = document.createElement('button');
      auto.type = 'button'; auto.textContent = 'Auto'; auto.setAttribute('aria-pressed', String(!own));
      auto.title = own ? 'Back to Auto' : 'Auto: the show decides';
      const read = () => { const x = Number(range.value); return clamp(c.map ? c.map(x) : x, ...STUDIO_LOOK_RANGE[key]); };
      setFill(range);
      range.addEventListener('input', () => { shown.textContent = lookText(key, read()); setFill(range); row.dataset.auto = 'false'; auto.setAttribute('aria-pressed', 'false'); });
      range.addEventListener('change', () => { cue.look = { ...(cue.look || {}), [key]: read() }; commit(); });
      auto.addEventListener('click', () => {
        if (cue.look?.[key] === undefined) return;
        delete cue.look[key]; if (!Object.keys(cue.look).length) delete cue.look; commit();
      });
      row.append(name, range, shown, auto); grid.append(row);
    }
    const actions = document.createElement('div');
    actions.className = 'st-look-actions';
    const act = (text, tip, run, disabled = false) => {
      const b = document.createElement('button'); b.type = 'button'; b.textContent = text; b.title = tip; b.disabled = disabled;
      b.addEventListener('click', () => { run(); commit(); }); actions.append(b);
    };
    act('Copy from live controls', 'Use the look you set in the visualizer\'s Controls panel (Auto stays Auto)', () => liveLook(cue));
    act('Same as previous cue', 'Copy the previous cue\'s settings, palette and camera', () => {
      const prev = rows[i - 1];
      if (prev.look) cue.look = { ...prev.look }; else delete cue.look;
      for (const k of ['palette', 'zoom']) if (prev[k]) cue[k] = prev[k]; else delete cue[k];
    }, i === 0);
    act('All Auto', 'Every setting back to Auto', () => { delete cue.look; delete cue.palette; delete cue.zoom; });
    box.append(top, grid, actions);
    return box;
  }
  function drawRows() {
    findOpening();
    const active = document.activeElement && cues.contains(document.activeElement) ? document.activeElement : null;
    const focus = active ? [active.closest('.st-cue')?.dataset.i, active.dataset.f] : null;
    const sceneList = library().map(r => [r.key, r.name]);
    const frag = document.createDocumentFragment();
    for (const [i, cue] of rows.entries()) {
      const row = document.createElement('li');
      row.className = 'st-cue'; row.dataset.i = String(i);
      const keep = cue.variation === 'keep';
      const field = (el, key, label) => {
        el.dataset.field = el.dataset.f = key;
        el.setAttribute('aria-label', label + ' for cue ' + (i + 1));
        el.addEventListener('change', () => {
          const value = el.type === 'number' ? number(el) : key === 'duration' ? Number(el.value) : el.value;
          if (el.type === 'number' && (!Number.isFinite(value) || value < Number(el.min) || value > Number(el.max))) {
            el.value = String(cue[key]); tell(label + ' is outside the allowed range.', 'error'); return;
          }
          if (key === 'at' && (value<=0 || value>=track.duration || rows.some(c => c!==cue && Math.abs(c.at-value)<1e-8))) {
            el.value=String(cue.at); tell('Choose a distinct time inside the song.', 'error'); return;
          }
          if (key === 'at' && value>start && value<end) {
            if (cueFrame(value)>=studioFrameCount(start,end,number(fps)) || hasCueFrame(value,cue)) {
              el.value=String(cue.at); tell('This cue needs its own video frame.', 'error'); return;
            }
          }
          cue[key] = value;
          if (key === 'at') rows = [rows[0], ...rows.slice(1).sort((a, b) => a.at - b.at)];
          commit();
        });
        const wrap = document.createElement('label');
        wrap.dataset.cue = key;
        wrap.append(({at:'Time (s)',scene:'Scene',fold:'Kaleidoscope',transition:'Transition',duration:'Blend'})[key], el);
        row.append(wrap); return el;
      };
      const at = document.createElement('input');
      Object.assign(at, { type: 'number', className: 'st-at', value: +cue.at.toFixed(3), min: 0, max: track.duration, step: '.01' });
      field(at, 'at', 'Song time');
      at.disabled = i === 0;
      if (i === 0) at.title = 'The opening scene.';
      if (cue === opening && cue.at < start) row.title = 'This scene is already playing at In.';
      for (const [key, title, data] of [['scene','Scene',sceneList], ['fold','Kaleidoscope',STUDIO_FOLDS], ['transition','Transition',STUDIO_TRANSITIONS]]) {
        const el = document.createElement('select'); options(el, data, cue[key]); field(el, key, title);
      }
      const blend = document.createElement('select');
      options(blend, STUDIO_BLENDS.map(v => [String(v), blendText(v)]), '');
      selectValue(blend, String(cue.duration), blendText(cue.duration));
      field(blend, 'duration', 'Blend time');
      blend.title = keep ? 'How long the look takes to change' : 'How long the transition takes';
      const trans = row.querySelector('[data-field=transition]');
      if (i === 0 || keep) {
        trans.disabled = true; trans.selectedIndex = -1;
        trans.title = i === 0 ? 'The opening scene has no incoming transition.' : 'Same picture: only the look changes.';
      }
      if (i === 0 || (!keep && cue.transition === 'cut')) { blend.disabled = true; blend.selectedIndex = -1; }
      if (!withinSelection(cue)) { row.classList.add('st-outside'); row.title = 'This cue is outside the selection.'; }
      const more = document.createElement('button');
      more.type = 'button'; more.className = 'st-more'; more.dataset.f = 'more';
      const isOpen = expanded.has(cue), summary = lookSummary(cue);
      more.textContent = 'Look'; more.setAttribute('aria-expanded', String(isOpen)); more.dataset.set = String(!!summary);
      more.title = 'Settings, palette and camera for this part';
      more.addEventListener('click', () => { if (expanded.has(cue)) expanded.delete(cue); else expanded.add(cue); drawRows(); });
      const remove = document.createElement('button');
      remove.type = 'button'; remove.className = 'st-remove'; remove.textContent = '×'; remove.disabled = i === 0; remove.dataset.f = 'remove';
      remove.setAttribute('aria-label', 'Remove cue ' + (i + 1));
      remove.addEventListener('click', () => { rows.splice(i, 1); expanded.delete(cue); commit(); syncButtons(); });
      row.append(more, remove);
      if (summary && !isOpen) { const sum = document.createElement('small'); sum.className = 'st-sum'; sum.textContent = summary; row.append(sum); }
      if (isOpen) row.append(lookPanel(cue, i));
      frag.append(row);
    }
    cues.replaceChildren(frag); markCurrent();
    if (focus && focus[0] !== undefined) cues.querySelector('.st-cue[data-i="' + focus[0] + '"] [data-f="' + focus[1] + '"]')?.focus();
  }
  function syncRange() {
    const d = track?.duration ?? 0;
    seek.max = inPoint.max = outPoint.max = String(d);
    inPoint.value = track ? String(+start.toFixed(2)) : ''; outPoint.value = track ? String(+end.toFixed(2)) : '';
    $('#stLength').textContent = track ? studioFormatTime(end - start) + ' selected' : '';
    $('#stSong').textContent = track?.name || 'No song selected';
    $('#stSongLength').textContent = studioFormatTime(d);
    $('#stRandom').hidden = mode.value !== 'auto';
    $('#stDirected').hidden = mode.value !== 'directed';
    syncButtons(); drawRows(); setPlayhead(cursor);
  }
  function changeRange(a, b) {
    if (!track || !Number.isFinite(a) || !Number.isFinite(b) || a < 0 || b > track.duration || b - a < 1 / number(fps)) {
      tell('Choose In and Out within the song. The selection must contain a frame.', 'error'); syncRange(); return;
    }
    start = a; end = b; syncRange(); edited();
  }
  async function readDuration(file) {
    const url = URL.createObjectURL(file);
    const media = new Audio();
    try {
      return await new Promise((resolve, reject) => {
        const timer = setTimeout(() => reject(new Error('Could not read the song length.')), 12000);
        media.preload = 'metadata';
        media.onloadedmetadata = () => { clearTimeout(timer); resolve(media.duration); };
        media.onerror = () => { clearTimeout(timer); reject(new Error('This browser could not open the audio file.')); };
        media.src = url;
      });
    } finally { media.removeAttribute('src'); media.load(); URL.revokeObjectURL(url); }
  }
  // the song's outline for the timeline straight away (the preview sends the same later)
  async function readPeaks(file, id) {
    try {
      const decoded = await new OfflineAudioContext(1, 1, 22050).decodeAudioData(await file.arrayBuffer());
      if (id === loadId && audioFile === file) { peaks = studioAudioPeaks(decoded); drawTimeline(); }
    } catch (_) { /* the preview draws it */ }
  }
  async function chooseFile(file) {
    if (!file || locked) return;
    const id = ++loadId;
    tell('Reading song…');
    try {
      const duration = studioNumber(await readDuration(file), .05, 24 * 3600, 'Song length');
      if (id !== loadId) return;
      const match = track && !audioFile;
      if (match && Math.abs(track.duration - duration) > .4) throw new Error('Choose the song used by this project (' + studioFormatTime(track.duration) + ').');
      resetWorker(); audioFile = file; peaks = [];
      if (!match) { start = 0; end = duration; rows = [makeCue(0)]; expanded.clear(); }
      track = { name: file.name, duration };
      end = Math.min(end, duration);
      cursor = start; syncRange(); tell('');
      readPeaks(file, id);
    } catch (error) { if (id === loadId) tell(studioError(error), 'error'); }
  }
  /* ---- saved songs (offered by the music library when it is there) ---- */
  const savedMusic = () => typeof SAVED_MUSIC !== 'undefined' ? SAVED_MUSIC : window.SAVED_MUSIC;
  async function refreshSaved() {
    const lib = savedMusic();
    if (!lib || typeof lib.list !== 'function') { saved.hidden = true; return []; }
    try {
      const list = await lib.list();
      saved.replaceChildren(new Option('Saved songs…', ''), ...list.map(s => new Option(s.name, s.id)));
      saved.hidden = !list.length; saved.value = '';
      return list;
    } catch (_) { saved.hidden = true; return []; }
  }
  saved.addEventListener('change', async () => {
    const lib = savedMusic(), id = saved.value; saved.value = '';
    if (!lib || !id) return;
    try { chooseFile(await lib.file(id)); } catch (_) { tell('That saved song could not be opened.', 'error'); }
  });
  function openProject(p) {
    resetWorker(); ++loadId; expanded.clear();
    const matched = audioFile?.name === p.audio.name && Math.abs((track?.duration ?? 0) - p.audio.duration) <= .4;
    if (!matched) { audioFile = null; peaks = []; }
    track = p.audio; start = p.start; end = p.end; cursor = start;
    rows = p.timeline || (p.cues.length ? [{...p.cues[0],at:0},...p.cues.slice(1)] : [makeCue(0)]);
    collectionKeys = p.sceneKeys || null; collection.value = collectionKeys ? 'live' : 'all';
    mode.value = p.mode; seconds.value = String(p.sceneSeconds); transition.value = p.transition; seed.value = String(p.seed);
    selectValue(size, p.output.width + 'x' + p.output.height, p.output.width + ' × ' + p.output.height);
    selectValue(fps, p.output.fps, p.output.fps + ' fps');
    quality.value = p.output.quality; detail.value = String(p.output.detail);
    syncRange(); tell(matched ? 'Project loaded.' : 'Choose the original audio file to preview.');
    if (!matched) refreshSaved().then(list => { // the project's song may be among the saved ones
      const hit = list.find(s => s.name === p.audio.name);
      if (hit && !audioFile) savedMusic().file(hit.id).then(chooseFile, () => {});
    });
  }
  function saveProject(forRender) {
    try {
      const p = project();
      if (!forRender && (start > 0 || end < track.duration)) p.timeline = rows.map(c => ({...c}));
      studioDownload(new Blob([JSON.stringify(p, null, 2) + '\n'], { type: 'application/json' }), stem(p.audio.name) + '.studio.json');
      if (forRender) showCommand();
      tell(forRender ? 'Render plan downloaded.' : 'Project saved.');
    } catch (error) { tell(studioError(error), 'error'); }
  }
  function showCommand() {
    let keys = [];
    if (track) { try { keys = project().packKeys || []; } catch (_) { /* no plan yet */ } }
    $('#stCommandText').value = 'node scripts/render-viszualizerrr.mjs --studio "project.studio.json" --audio "song.wav" --out "video.mp4"' +
      keys.map(k => ' --scene-pack "' + k + '.scene.js"').join('');
  }
  function preparePreview() {
    try {
      workerJob = { studio: 'load', project: project(), file: audioFile, cursor };
      const { width, height } = workerJob.project.output;
      const frame = document.createElement('iframe');
      frame.title = 'Studio preview';
      frame.setAttribute('sandbox', 'allow-scripts allow-downloads');
      const url = new URL(location.href);
      url.search = '?studio-worker=1&clean=1'; url.hash = '';
      const files = (workerJob.project.packKeys || []).map(key => studioCatalog().get(key).pack);
      if (files.length) frame.srcdoc = studioPackedPage(files); else frame.src = url.href;
      worker = frame; screen.appendChild(frame);
      fit = new ResizeObserver(() => {
        const scale = Math.min(screen.clientWidth / width, screen.clientHeight / height);
        frame.style.width = Math.floor(width * scale) + 'px';
        frame.style.height = Math.floor(height * scale) + 'px';
      });
      fit.observe(screen);
      empty.hidden = true; screen.classList.add('st-loaded'); tell('Opening preview…');
    } catch (error) { tell(studioError(error), 'error'); return false; }
    return true;
  }
  function send(data) { worker?.contentWindow?.postMessage(data, '*'); }

  /* ---- Make video ---- */
  const minutes = (s) => s < 90 ? Math.max(5, Math.round(s / 5) * 5) + ' s' : s < 5400 ? Math.round(s / 60) + ' min' : (s / 3600).toFixed(1) + ' h';
  const megabytes = (b) => b >= 1e9 ? (b / 1e9).toFixed(2) + ' GB' : (b / 1e6).toFixed(1) + ' MB';
  const clock = (s) => studioFormatTime(s).replace(/\.\d+$/, '');
  function exportShow(text, fraction) {
    exportBox.hidden = false; exportText.textContent = text;
    if (fraction === null) exportBar.removeAttribute('value'); else exportBar.value = clamp(fraction, 0, 1);
  }
  function holdPage(e) { e.preventDefault(); e.returnValue = ''; }
  async function makeVideo() {
    if (exportJob || locked) return;
    let p;
    try { p = project(); } catch (error) { tell(studioError(error), 'error'); return; }
    if (!audioFile) { tell('Choose the song first.', 'error'); return; }
    if (!window.VideoEncoder) { tell('This browser cannot make video files. Use a current Chrome or Edge.', 'error'); return; }
    const part = start > 0 || end < track.duration ? ' ' + clock(start).replace(':', 'm') + 's' : '';
    const name = stem(p.audio.name) + part + '.mp4';
    let writable = null, fileName = name;
    if (typeof window.showSaveFilePicker === 'function') {
      try {
        const handle = await window.showSaveFilePicker({ suggestedName: name, types: [{ description: 'MP4 video', accept: { 'video/mp4': ['.mp4'] } }] });
        writable = await handle.createWritable(); fileName = handle.name;
      } catch (error) {
        if (error && error.name === 'AbortError') { tell('No video was started.'); return; }
        writable = null; // no save dialog here: the finished video downloads instead
      }
    }
    exportJob = { name: fileName, writable, fps: p.output.fps, head: null, blobs: [], pending: [], pendingBytes: 0, end: 0,
      queue: Promise.resolve(), error: null, waiting: false, started: performance.now(), t0: 0, d0: 0, length: p.end - p.start };
    locked = true; syncButtons(); window.addEventListener('beforeunload', holdPage);
    exportShow('Getting ready…', null);
    if (workerReady) send({ studio: 'export' });
    else { exportJob.waiting = true; if (!worker && !preparePreview()) finishExport({ ok: false, text: 'The preview could not open.' }); }
  }
  function exportData(m) {
    const job = exportJob; if (!job) return;
    const bytes = new Uint8Array(m.data);
    job.queue = job.queue.then(async () => {
      if (job.error) return;
      try {
        if (job.writable) await job.writable.write({ type: 'write', position: m.pos, data: bytes });
        else if (m.pos === job.end) {
          // kept until the end, gathered into blobs as it goes (the browser may keep those on disk)
          if (!job.head) job.head = bytes;
          else { job.pending.push(bytes); job.pendingBytes += bytes.length; }
          if (job.pendingBytes > (64 << 20)) { job.blobs.push(new Blob(job.pending)); job.pending = []; job.pendingBytes = 0; }
        } else if (job.head && m.pos + bytes.length <= job.head.length) job.head.set(bytes, m.pos);
        else throw new Error('The video file could not be put together.');
        if (m.pos === job.end) { job.end += bytes.length; send({ studio: 'export-ack', bytes: job.end }); }
      } catch (error) {
        job.error = error; send({ studio: 'export-cancel' });
      }
    });
  }
  function exportProgress(m) {
    const job = exportJob; if (!job) return;
    if (status.textContent) tell('');
    if (m.phase === 'scenes') exportShow('Building the scenes at ' + quality.selectedOptions[0].text + ' quality · ' + m.done + ' / ' + m.total, m.total ? m.done / m.total * .05 : 0);
    else if (m.phase === 'warm') exportShow('Playing the song up to In · ' + Math.round(100 * m.done / m.total) + '%', .05 * m.done / m.total);
    else {
      const now = performance.now();
      if (!job.t0) { job.t0 = now; job.d0 = m.done; }
      const rate = (m.done - job.d0) / Math.max(1e-3, (now - job.t0) / 1000), left = rate > 0 ? (m.total - m.done) / rate : 0;
      exportShow('Making video · ' + Math.floor(100 * m.done / m.total) + '% · ' + clock(m.done / job.fps) + ' of ' + clock(m.total / job.fps) +
        (m.done - job.d0 > job.fps && left > 0 ? ' · about ' + minutes(left) + ' left' : ''), m.done / m.total);
    }
  }
  async function finishExport(m) {
    const job = exportJob; if (!job) return;
    await job.queue;
    const ok = m.ok && !job.error;
    try {
      if (ok && job.writable) { exportShow('Saving…', 1); await job.writable.close(); }
      else if (ok) studioDownload(new Blob([job.head, ...job.blobs, ...job.pending], { type: 'video/mp4' }), job.name);
      else if (job.writable) await job.writable.abort();
    } catch (error) { if (ok) job.error = error; }
    exportJob = null; locked = false; exportBox.hidden = true;
    window.removeEventListener('beforeunload', holdPage);
    syncButtons();
    const took = (performance.now() - job.started) / 1000;
    if (ok && !job.error) tell('Saved "' + job.name + '" · ' + megabytes(job.end) + ' · ' + clock(job.length) +
      ' of video, made in ' + minutes(took) + '.' + (m.sound ? '' : ' This browser could not add the sound.'), m.sound ? '' : 'error');
    else if (job.error) tell('The video could not be saved: ' + studioError(job.error) + ' Check the space on the drive and try again.', 'error');
    else if (m.cancelled) tell('Cancelled. No video was saved.');
    else tell(m.text || 'The video could not be made.', 'error');
  }
  make.addEventListener('click', makeVideo);
  $('#stCancel').addEventListener('click', () => {
    if (!exportJob) return;
    exportShow('Stopping…', null);
    if (exportJob.waiting) finishExport({ ok: false, cancelled: true }); else send({ studio: 'export-cancel' });
  });

  window.addEventListener('message', e => {
    const m = e.data;
    if (!worker || e.source !== worker.contentWindow || !m) return;
    if (m.studio === 'worker-ready') { if (workerJob) { send(workerJob); workerJob = null; } }
    else if (m.studio === 'prepared') {
      workerReady = true; peaks = m.peaks; drawTimeline();
      if (exportJob?.waiting) { exportJob.waiting = false; send({ studio: 'export' }); }
    }
    else if (m.studio === 'failed') { resetWorker(); if (exportJob) finishExport({ ok: false, text: m.text }); else tell(m.text, 'error'); }
    else if (m.studio === 'updated') { if (!m.ok) { resetWorker(); tell('Prepare the preview to see this change.'); } }
    else if (m.studio === 'status') {
      if (exportJob?.waiting && /^Preparing scenes/.test(m.text)) exportShow(m.text + ' · first time only, this can take a few minutes', null);
      else if (!exportJob || exportJob.waiting) tell(m.text, m.level);
    }
    else if (m.studio === 'cursor') {
      setPlayhead(m.time);
      $('#stClock').title = m.scene || '';
    } else if (m.studio === 'capture-state') {
      locked = m.active;
      syncButtons();
    } else if (m.studio === 'export-data') exportData(m);
    else if (m.studio === 'export-progress') exportProgress(m);
    else if (m.studio === 'export-end') finishExport(m);
  });
  $('#studioBtn').addEventListener('click', () => {
    if (REC.session) { toast('Stop live recording before opening Studio.'); return; }
    studioDialogOpen = true;
    if (AU.out) AU.out.gain.value = 0;
    syncRange(); refreshSaved(); dialog.showModal();
  });
  function restoreLive() {
    if (!studioDialogOpen) return;
    studioDialogOpen = false; resetWorker(); ++loadId;
    if (AU.out) AU.out.gain.value = S.volume;
    $('#studioBtn').focus();
  }
  function closeStudio() {
    if (exportJob) { tell('Cancel the video before closing.'); return; }
    if (locked) { tell('Stop and save the clip before closing.'); return; }
    dialog.close(); restoreLive();
  }
  close.addEventListener('click', closeStudio);
  dialog.addEventListener('cancel', e => { e.preventDefault(); closeStudio(); });
  dialog.addEventListener('close', restoreLive);
  for (const button of [$('#stChoose'), $('#stPreviewChoose')]) button.addEventListener('click', () => $('#stAudioFile').click());
  $('#stCurrentSong').addEventListener('click', () => chooseFile(AU.cur?.file));
  $('#stAudioFile').addEventListener('change', e => { chooseFile(e.target.files[0]); e.target.value = ''; });
  open.addEventListener('click', () => $('#stProjectFile').click());
  async function importProject(file) {
    if (!file || locked) return;
    const id = ++loadId;
    try {
      if (file.size > 1024 * 1024) throw new Error('Choose a Studio project under 1 MiB.');
      await Promise.all([SCN.restored, PACKS.restored]);
      const data = JSON.parse(await file.text());
      const next = studioProject(data);
      if (data.timeline !== undefined) {
        // Validate the editable song independently from the playable selection.
        if (!Array.isArray(data.timeline) || !data.timeline.length || data.timeline.length > 1000)
          throw new Error('The song timeline needs between 1 and 1,000 cues.');
        const catalog=studioCatalog();
        next.timeline=studioTidyCues(data.timeline.map((cue,i) => {
          const read=studioReadCue(cue,i,catalog,0,next.audio.duration);
          if ((i===0 && read.at!==0) || (i>0 && read.at<=data.timeline[i-1].at) || read.at>=next.audio.duration)
            throw new Error('Place song cues in time order before the end of the track.');
          return read;
        }));
      }
      if (id === loadId) openProject(next);
    } catch (error) { if (id === loadId) tell(studioError(error), 'error'); }
  }
  $('#stProjectFile').addEventListener('change', e => { importProject(e.target.files[0]); e.target.value = ''; });
  for (const event of ['dragenter', 'dragover', 'dragleave', 'drop']) dialog.addEventListener(event, e => {
    e.preventDefault(); e.stopPropagation();
    const file = event === 'drop' && e.dataTransfer?.files[0];
    if (!file || locked) return;
    if (/\.json$/i.test(file.name)) importProject(file);
    else chooseFile(file);
  });
  save.addEventListener('click', () => saveProject(false));
  plan.addEventListener('click', () => saveProject(true));
  $('#stAdvanced').addEventListener('toggle', () => { if ($('#stAdvanced').open) showCommand(); });
  $('#stCommandText').addEventListener('focus', e => e.target.select());
  preview.addEventListener('click', preparePreview);
  function jumpCue(forward) {
    const visible = studioRangeCues(rows,start,end);
    const cue = forward ? visible.find(c => c.at > cursor + .001) : visible.reverse().find(c => c.at < cursor - .001);
    if (cue) { setPlayhead(cue.at); send({studio:'seek',time:cue.at}); }
  }
  $('#stPrevCue').addEventListener('click', () => jumpCue(false));
  $('#stNextCue').addEventListener('click', () => jumpCue(true));
  seek.title = 'Left and right arrows move one frame. Shift moves one second.';
  seek.addEventListener('keydown', e => {
    if (!track || (e.key !== 'ArrowLeft' && e.key !== 'ArrowRight') || e.ctrlKey || e.metaKey || e.altKey) return;
    e.preventDefault(); e.stopPropagation();
    const dir=e.key==='ArrowLeft'?-1:1, rate=number(fps), pos=(cursor-start)*rate;
    const frame=dir>0 ? Math.floor(pos+1e-8)+1 : Math.ceil(pos-1e-8)-1;
    setPlayhead(e.shiftKey ? cursor+dir : start+frame/rate);
    send({studio:'seek',time:cursor});
  });
  seek.addEventListener('input', () => setPlayhead(number(seek)));
  seek.addEventListener('change', () => send({ studio: 'seek', time: cursor }));
  inPoint.addEventListener('change', () => changeRange(number(inPoint), end));
  outPoint.addEventListener('change', () => changeRange(start, number(outPoint)));
  $('#stMarkIn').addEventListener('click', () => changeRange(cursor, end));
  $('#stMarkOut').addEventListener('click', () => changeRange(start, cursor));
  mode.addEventListener('change', () => { edited(true); syncRange(); });
  for (const el of [size, quality, detail, seconds, transition, seed]) el.addEventListener('change', () => edited(true));
  fps.addEventListener('change', () => { edited(true); markCurrent(); });
  $('#stReshuffle').addEventListener('click', () => { seed.value = String(randomSeed()); edited(true); });
  // New scene here: the scene after the one playing at the playhead. Change look here: the same picture goes on.
  function addCue(sameScene) {
    if (!canAddAtCursor()) { tell('Move the playhead to a free spot between In and Out.', 'error'); return; }
    const now = cueAt(cursor), list = library(), at = list.findIndex(r => r.key === now.scene);
    const cue = makeCue(cursor, sameScene ? now.scene : list[(at + 1) % list.length].key);
    if (sameScene) { cue.variation = 'keep'; cue.fold = now.fold; cue.duration = 2; expanded.add(cue); }
    rows.push(cue); rows = [rows[0], ...rows.slice(1).sort((a, b) => a.at - b.at)];
    commit(); syncButtons();
    cues.children[rows.indexOf(cue)]?.querySelector(sameScene ? '.st-look select, .st-look input' : '[data-field=scene]')?.focus();
  }
  $('#stAdd').addEventListener('click', () => addCue(false));
  $('#stAddLook').addEventListener('click', () => addCue(true));
  syncRange();
}
