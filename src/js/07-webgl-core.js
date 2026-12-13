/* ============================= WebGL core ============================= */
const canvas = $('#stage');
let gl = null;
const spStatus = $('#spStatus');
let HALF = false, PAR = null, vao = null, MAXTEX = 4096;
// ADRENO FIX: PACKED = realm targets are the single RGBA32UI packed attachment. The start-up self-test (gpuSelfTest)
// clears it if the packed round trip is wrong on this GPU; realms then render into an ordinary float target and the
// feedback pass reads FS_FEEDBACK_FLOAT (colour only; realm "windows" are switched off). ?packed=0 forces it (testing).
let PACKED = qs.get('packed') !== '0';
const GPU_TEST = { stage1: null, stage2: null, text: '' };
function getExtensions() {
  HALF = !!(gl.getExtension('EXT_color_buffer_float') || gl.getExtension('EXT_color_buffer_half_float'));
  gl.getExtension('OES_texture_float_linear');
  PAR = gl.getExtension('KHR_parallel_shader_compile');
  // ENGINE v26: the GPU time of a frame, for the desktop Max controller only (a phone never asks for it)
  GT.ext = MOBILE ? null : gl.getExtension('EXT_disjoint_timer_query_webgl2'); GT.live = []; GT.free = []; GT.ms = [];
  MAXTEX = Math.min(gl.getParameter(gl.MAX_TEXTURE_SIZE) || 4096, gl.getParameter(gl.MAX_RENDERBUFFER_SIZE) || 4096, 16384);
  vao = gl.createVertexArray();
  // MOBILE: some mobile drivers expose a colour-buffer extension yet refuse an RGBA16F framebuffer; probe one and fall
  // back to 8-bit targets (the uPack paths) instead of failing every allocation later.
  if (HALF) {
    const t = gl.createTexture(), f = gl.createFramebuffer();
    gl.bindTexture(gl.TEXTURE_2D, t); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA16F, 4, 4, 0, gl.RGBA, gl.HALF_FLOAT, null);
    gl.bindFramebuffer(gl.FRAMEBUFFER, f); gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, t, 0);
    if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE) { HALF = false; console.warn('[HyperVisualizer] RGBA16F targets unsupported; using 8-bit targets.'); }
    gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.deleteFramebuffer(f); gl.deleteTexture(t);
  }
}

function fmt() { return HALF ? { i: gl.RGBA16F, f: gl.RGBA, t: gl.HALF_FLOAT } : { i: gl.RGBA8, f: gl.RGBA, t: gl.UNSIGNED_BYTE }; }
function texFor(w, h, wrap) {
  const F = fmt();
  const tex = gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D, tex);
  gl.texImage2D(gl.TEXTURE_2D, 0, F.i, w, h, 0, F.f, F.t, null);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, wrap || gl.CLAMP_TO_EDGE);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, wrap || gl.CLAMP_TO_EDGE);
  return tex;
}
// packed = a realm target: ONE RGBA32UI attachment holding half-float colour + window mask and the window coordinates
// (written by REALM_MAIN_PACKED, unpacked by the feedback pass). One attachment instead of two keeps ANGLE D3D11 from
// compiling every realm a second time, synchronously, at its first draw.
function makeTarget(w, h, wrap, packed) {
  packed = !!packed && PACKED; // ADRENO FIX fallback: no integer realm targets
  const F = fmt();
  const tex = gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D, tex);
  if (packed) gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA32UI, w, h, 0, gl.RGBA_INTEGER, gl.UNSIGNED_INT, null);
  else gl.texImage2D(gl.TEXTURE_2D, 0, F.i, w, h, 0, F.f, F.t, null);
  const filter = packed ? gl.NEAREST : gl.LINEAR; // integer textures are never filtered; the feedback pass samples by hand
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, filter);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, filter);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, wrap || gl.CLAMP_TO_EDGE);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, wrap || gl.CLAMP_TO_EDGE);
  const fbo = gl.createFramebuffer();
  gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
  gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, tex, 0);
  const ok = gl.checkFramebufferStatus(gl.FRAMEBUFFER) === gl.FRAMEBUFFER_COMPLETE;
  gl.bindFramebuffer(gl.FRAMEBUFFER, null);
  if (!ok || !tex || !fbo) { gl.deleteTexture(tex); gl.deleteFramebuffer(fbo); throw new Error('GPU could not allocate ' + w + ' × ' + h + '. Choose a lower resolution.'); }
  return { tex, fbo, w, h, packed: !!packed };
}
// clear any target to black (integer targets need clearBuffer; gl.clear on them is an error)
function clearTarget(t, rgba) {
  gl.bindFramebuffer(gl.FRAMEBUFFER, t.fbo);
  if (t.packed) gl.clearBufferuiv(gl.COLOR, 0, new Uint32Array(4));
  else { gl.clearColor(...(rgba || [0, 0, 0, 0])); gl.clear(gl.COLOR_BUFFER_BIT); }
}
function freeTarget(t) { if (t) { gl.deleteTexture(t.tex); gl.deleteFramebuffer(t.fbo); } }

let vsObj = null;
const programs = [];
function compileShader(type, src) { const s = gl.createShader(type); gl.shaderSource(s, src); gl.compileShader(s); return s; }
function makeProgram(name, src) {
  const fs = compileShader(gl.FRAGMENT_SHADER, src);
  const p = gl.createProgram();
  gl.attachShader(p, vsObj); gl.attachShader(p, fs); gl.linkProgram(p);
  const P = { name, p, fs, src, ok: null, L: Object.create(null) };
  // Without KHR, even LINK_STATUS can synchronously drain the command
  // buffer. Wait for submission to reach the GPU before asking the driver.
  // A fence only covers submitted work, not deferred first-draw compilation.
  if (MOBILE && !PAR) {
    P.linkFence = gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE, 0);
    gl.flush();
  }
  programs.push(P);
  return P;
}
function programDone(P) {
  if (PAR) return gl.getProgramParameter(P.p, PAR.COMPLETION_STATUS_KHR);
  if (P.linkFence) {
    if (gl.clientWaitSync(P.linkFence, 0, 0) === gl.TIMEOUT_EXPIRED) return false;
    gl.deleteSync(P.linkFence); P.linkFence = null;
  }
  return true;
}
function finalizeProgram(P) {
  if (P.ok !== null) return P.ok;
  P.ok = !!gl.getProgramParameter(P.p, gl.LINK_STATUS);
  if (!P.ok) {
    const log = (gl.getShaderInfoLog(P.fs) || '') + (gl.getProgramInfoLog(P.p) || '');
    const numbered = P.src.split('\n').map((l, i) => String(i + 1).padStart(4) + ' ' + l).join('\n');
    P.log = log; // ENGINE v24: kept so a scene pack can report why it was refused
    console.error('[HyperVisualizer] shader "' + P.name + '" failed:\n' + log + '\n' + numbered);
  }
  return P.ok;
}
function loc(P, n) { let l = P.L[n]; if (l === undefined) { l = gl.getUniformLocation(P.p, n); P.L[n] = l; } return l; }
const u1 = (P, n, x) => { const l = loc(P, n); if (l) gl.uniform1f(l, x); };
const u2 = (P, n, x, y) => { const l = loc(P, n); if (l) gl.uniform2f(l, x, y); };
const u3 = (P, n, v) => { const l = loc(P, n); if (l) gl.uniform3f(l, v[0], v[1], v[2]); };
const u4 = (P, n, v) => { const l = loc(P, n); if (l) gl.uniform4f(l, v[0], v[1], v[2], v[3]); };
const ui = (P, n, x) => { const l = loc(P, n); if (l) gl.uniform1i(l, x); };
const um3 = (P, n, m) => { const l = loc(P, n); if (l) gl.uniformMatrix3fv(l, false, m); };
function bindTex(unit, tex) { gl.activeTexture(gl.TEXTURE0 + unit); gl.bindTexture(gl.TEXTURE_2D, tex); }
function drawTo(target, w, h, realm) {
  gl.bindFramebuffer(gl.FRAMEBUFFER, target ? target.fbo : null); gl.viewport(0, 0, w, h);
  // Scissor keeps the same full-size framebuffer, gl_FragCoord and derivatives. It only bounds each draw.
  // https://developer.mozilla.org/en-US/docs/Web/API/WebGLRenderingContext/scissor
  // Shorter submissions help extreme renders coexist with display-driver scheduling; no OS limits change.
  const forced = realm && Number.isFinite(DBG.tileSize) ? Math.max(0, Math.floor(DBG.tileSize / 2) * 2) : null;
  const tile = forced !== null ? forced : realm && (OFF.on || effectiveDetail() > 2.5) && w * h > 2e6 ? 512 : 0;
  if (!tile) { gl.drawArrays(gl.TRIANGLES, 0, 3); return; }
  gl.enable(gl.SCISSOR_TEST);
  try {
    for (let y = 0; y < h; y += tile) {
      for (let x = 0; x < w; x += tile) {
        gl.scissor(x, y, Math.min(tile, w - x), Math.min(tile, h - y)); gl.drawArrays(gl.TRIANGLES, 0, 3);
      }
      gl.flush();
    }
  } finally { gl.disable(gl.SCISSOR_TEST); }
}

let PG = {};
let glReady = false;
// Realm programs write ONE packed RGBA32UI target (see makeTarget): the two outputs COMMON declares become plain
// globals and REALM_MAIN_PACKED packs them. COMMON and REALM_MAIN themselves stay as they are for the realm tools.
const COMMON_PACKED = COMMON.replace('layout(location=0) out vec4 fragColor;', 'vec4 fragColor;')
  .replace('layout(location=1) out vec4 fragWin;', 'vec4 fragWin;\nlayout(location=0) out highp uvec4 fragPack;' + HALF_GLSL);
const REALM_MAIN_PACKED = `
void main(){fragColor=vec4(0.);fragWin=vec4(.5,.5,0.,0.);realm();fragPack=uvec4(hvPack(fragColor.rg),hvPack(fragColor.ba),hvPack(fragWin.xy),hvPack(fragWin.zw));}`; // ADRENO FIX: manual half packing
// ADRENO FIX fallback (PACKED false): the realm writes fragColor only into a float target; fragWin becomes a global.
const COMMON_FLOAT = COMMON.replace('layout(location=1) out vec4 fragWin;', 'vec4 fragWin;');
// v19 detail range. HD is a compile-time tier for the realm shaders: 0 for Auto, Low, Medium, High and every phone, 1 Native,
// 2 Cinema, 3 Insane, 4 Extreme, 5 Offline. Code a realm gates with #if HD>=n costs lower tiers nothing, in compile time or GPU.
// Runtime detail (uDetail) also rises with the resolution tier, so Native and above draw more, not just the same at more pixels.
// ENGINE v26 (sharp): 'max' is the desktop Max preset: HD 1 detail at an adaptive render scale (see MAX_SCALES). A phone never
// gets it (the Max preset there stays 'high', exactly as before; wantedHD() is 0 on a phone whatever the setting).
const HD_BY_QUALITY = { max: 1, ultra: 1, cinema: 2, insane: 3, extreme: 4, offline: 5 };
const DETAIL_BY_QUALITY = { ultra: 2, cinema: 3, insane: 4.5, extreme: 6.5, offline: 10 };
function wantedHD() { return MOBILE ? 0 : (HD_BY_QUALITY[E.quality] || 0); }
let HD_NOW = 0;
// PHONE (11 Dec 2026): on a phone (MOBILE) every realm also gets '#define PHONE 1' (after the version line), so a scene can keep a
// lighter path for phones only with '#ifdef PHONE'. Desktop sources are byte-for-byte what they were (nothing is added there).
const realmSourceAt = (R, hd) => { let s = PACKED ? COMMON_PACKED + R.src + REALM_MAIN_PACKED : COMMON_FLOAT + R.src + REALM_MAIN; if (hd) s = s.replace('\n', '\n#define HD ' + hd + '\n'); return MOBILE ? s.replace('\n', '\n#define PHONE 1\n') : s; };
const realmSource = (R) => realmSourceAt(R, HD_NOW);
const HDS = { want: 0, t: 0 };
/* ENGINE v26 (sharp): a change of tier never takes a scene away. Until now every realm off screen was deleted on a tier change
   and the autopilot could only wait on the scene on screen while the 29 others recompiled one by one (minutes at HD 1 on
   D3D11). Now each ready realm keeps showing its current program while its program at the new tier links in the background
   (one at a time, through the same link / settle / warm-draw pipeline as the first preparation, the scene on screen and the
   next one first), and swaps in only once it has drawn once behind a fence: no frozen or black frame while HD 1 compiles.
   realmTier(R): the tier this realm should have (HD_NOW, or lower when the Max controller gave up on HD 1 for it: R.hdCap).
   A tier that fails to link for a realm is remembered (R.hdFail) and not retried; the realm keeps the tier it has. */
function realmTier(R) { return R.hdCap == null || E.quality !== 'max' ? HD_NOW : Math.min(HD_NOW, R.hdCap); } // a Max cap never limits Native and above
function needsRetier(R) { if (!R || !R.ready || !R.P || R.failed || R.gone || R.Pnext) return false; const t = realmTier(R); return (R.hd || 0) !== t && R.hdFail !== t; }
function nextRetier(firstOnly) {
  for (const V of [D.cur, D.upcoming, D.nxt, D.peek]) if (V && needsRetier(REALMS[V.ri])) return V.ri;
  if (firstOnly) return -1;
  for (let i = D.bag.length - 1; i >= 0; i--) if (needsRetier(REALMS[D.bag[i]])) return D.bag[i];
  for (let i = 0; i < REALMS.length; i++) if (needsRetier(REALMS[i])) return i;
  return -1;
}
function retierPending() { return REALMS.some(needsRetier); }
function hdUpdate() {
  if (OFF.on || MOBILE) return;
  const want = wantedHD(), now = performance.now();
  if (want !== HDS.want) { HDS.want = want; HDS.t = now; }
  if (want !== HD_NOW && now - HDS.t > 600) { HD_NOW = want; if (HD_NOW && E.quality === 'max') maxMemApply(); } // stepping through the menu does not start a compile per item
}
const FS_FEEDBACK_FLOAT = FS_FEEDBACK.replace('uniform highp usampler2D uA,uB,uN;', 'uniform highp sampler2D uA,uB,uN;')
  .split('highp usampler2D t').join('highp sampler2D t')
  .replace(/vec4 colAt\(highp sampler2D t,vec2 i,vec2 n\)\{[^\n]*\}/, 'vec4 colAt(highp sampler2D t,vec2 i,vec2 n){vec4 c=texelFetch(t,mirrorTexel(i,n),0);return vec4(c.rgb,0.);}')
  .replace(/vec4 winAt\(highp sampler2D t,vec2 i,vec2 n\)\{[^\n]*\}/, 'vec4 winAt(highp sampler2D t,vec2 i,vec2 n){return vec4(.5,.5,0.,0.);}');
const POST_NAMES = ['feedback', 'bloomDown', 'bloomUp', 'upscale', 'composite', 'shadowComposite', 'exposure'];
// mode 'fast' (a person pressing enter): the app opens once the post programs and the first realm are ready and the
// other realms prepare in the background. mode 'full' (HyperVisualizer.prepare(), tools, offline renders): ready
// only when every realm is.
const PREPARE = { requested: false, error: '', mode: 'fast', queue: [], compileIndex: 0, finalized: false, displayDone: false, started: 0, timings: [], displayStarted:0, displayFence:null, displayMs:0,displayIndex:0,displayTargets:null,displayStepStarted:0,displayTimings:[], firstMs: 0 };
// Realm preparation, a two-stage pipeline with one realm in each stage:
//  1. link: one program at a time; KHR_parallel_shader_compile keeps it on the driver's worker threads, off the page
//     and off the GPU process' main thread, so live frames keep coming.
//  2. settle + warm: a pause after linking (the driver finishes its own compile on its threads; a draw issued straight
//     away waits for it inside the GPU process and stalls every frame, ~0.45 s for the biggest realms on D3D11), then
//     one draw into a 2x2 packed target behind a fence.
// A realm is selectable (R.ready) only after both. RP.want is a realm the person asked for: it jumps the queue and
// opens once ready.
const RP = { link: -1, linkUp: false, settle: [], cur: -1, curUp: false, fence: null, target: null, want: null, first: 0 };
function dropProgram(P) { const k = programs.indexOf(P); gl.deleteProgram(P.p); gl.deleteShader(P.fs); if (k >= 0) programs.splice(k, 1); }
function realmReady(ri) { const R = REALMS[ri]; return !!(R && R.ready); }
function preparationScenes() { return PREPARE.only ? PREPARE.only.map(i => REALMS[i]) : REALMS; }
function realmsSettled() { return preparationScenes().every((R) => R.ready || R.failed); }
function realmPrepBusy() { return RP.link >= 0 || RP.settle.length > 0 || RP.cur >= 0; }
function buildPrograms() {
  programs.length = 0;
  Object.assign(PREPARE,{queue:[],compileIndex:0,finalized:false,displayDone:false,started:performance.now(),timings:[],displayStarted:0,displayFence:null,displayMs:0,displayIndex:0,displayTargets:null,displayStepStarted:0,displayTimings:[],firstMs:0});
  if (RP.fence) gl.deleteSync(RP.fence);
  Object.assign(RP, { link: -1, linkUp: false, settle: [], cur: -1, curUp: false, fence: null, target: null, want: null });
  vsObj = compileShader(gl.VERTEX_SHADER, VS);
  HD_NOW = wantedHD(); HDS.want = HD_NOW;
  REALMS.forEach(R => { R.P = null; R.Pnext = null; R.P0 = null; R.hd = 0; R.hdFail = undefined; R.ready = false; R.failed = false; });
  guardApply(); // PHONE CRASH GUARD: scenes that stopped the page on this phone stay out (until the person tries one again)
  if (HD_NOW && E.quality === 'max') maxMemApply(); // ENGINE v26
  PG = {};
  for (const [key,name,src] of [['fb','feedback',PACKED?FS_FEEDBACK:FS_FEEDBACK_FLOAT],['down','bloomDown',FS_DOWN],['up','bloomUp',FS_UP],['easu','upscale',FS_EASU],['comp','composite',FS_COMPOSITE],['shadowComp','shadowComposite',FS_SHADOW_COMPOSITE],['expo','exposure',FS_EXPO]]) {
    PREPARE.queue.push({ name, src, assign:P=>{ PG[key]=P; } });
  }
}
// scenes that take long to compile on Direct3D (about 45 s up to 3.5 minutes at HD 1), quickest first: they are prepared after
// every other scene, in this order, so one slow scene never holds up the quick ones (10 Dec 2026)
const PREP_LAST = ['tykes', 'gate', 'knott', 'void9', 'k4t', 'chroma', 'scribe', 'merc'];
function nextRealmToPrepare() {
  const selected = PREPARE.only;
  const open = (i) => i >= 0 && i < REALMS.length && !REALMS[i].ready && !REALMS[i].failed && !REALMS[i].P;
  if (selected) return selected.find(open) ?? -1;
  if (RP.want && open(RP.want.ri)) return RP.want.ri;
  if ((!MOBILE || !glReady) && open(RP.first)) return RP.first;
  for (const vi of SCN.verify) if (open(vi)) return vi; // ENGINE v24: a scene pack waiting for its compile check
  if (MOBILE && PREPARE.mode !== 'full') return mobileNextToPrepare(open);
  // the order autopilot will visit them; scenes that take minutes to compile (PREP_LAST) wait until every other one is ready,
  // unless one is on screen, next, or picked by hand (handled above and by RP.first)
  const soon = (i) => open(i) && !PREP_LAST.includes(REALMS[i].key);
  for (let i = D.bag.length - 1; i >= 0; i--) if (soon(D.bag[i])) return D.bag[i];
  for (let i = 0; i < REALMS.length; i++) if (soon(i)) return i;
  for (const key of PREP_LAST) { const i = REALMS.findIndex((R) => R.key === key); if (open(i)) return i; }
  for (let i = 0; i < REALMS.length; i++) if (open(i)) return i;
  return -1;
}
/* MOBILE: lazy realm preparation. Phones compile big shaders slowly, often on the page's own thread (Safari has no
   KHR_parallel_shader_compile) and with little GPU memory, so only the realm on screen plus MOBILE_AHEAD realms the
   playlist will show next are prepared; anything else compiles when it is picked (RP.want), and at most MOBILE_KEEP
   realm programs stay linked (the least recently shown one is released). A realm that fails is skipped (R.failed). */
function mobileNextToPrepare(open) {
  if (glReady && D.cur) {
    // A test advances in table order via RP.want. Its shuffle bag is unrelated
    // to the test. Compiling a random entry mid-sample made cheap scenes look
    // slow. When browsing manually, also give rapid picks a longer quiet period.
    if (PHONETEST.running || guardShowing() || (!E.autopilot && D.timeIn < 5)) return -1;
  }
  if (!D.cur) { // nothing on screen yet: if the first realm failed, try the cheapest remaining one
    if (REALMS.some((R) => (R.ready || R.P) && !R.failed)) return -1; // one is ready or still in flight
    let best = -1; REALMS.forEach((R, i) => { if (open(i) && (best < 0 || (R.cost || 2) < (REALMS[best].cost || 2))) best = i; });
    return best;
  }
  let ahead = 0;
  for (let i = D.bag.length - 1; i >= 0; i--) {
    const ri = D.bag[i], R = REALMS[ri];
    if (ri === D.cur.ri || R.failed) continue;
    if (R.ready || R.P) { if (++ahead >= MOBILE_AHEAD) return -1; continue; }
    if (open(ri)) return ri;
  }
  return -1;
}
function mobileEvictRealm() {
  if (!MOBILE || PREPARE.mode === 'full' || REALMS.filter((R) => R.P).length < MOBILE_KEEP) return;
  const keep = new Set([D.cur, D.nxt, D.upcoming, D.peek].filter(Boolean).map((V) => V.ri));
  if (RP.want) keep.add(RP.want.ri); if (D.queue) keep.add(D.queue[0]); [RP.link, RP.cur].forEach((ri) => keep.add(ri)); RP.settle.forEach((x) => keep.add(x.ri));
  for (let i = D.bag.length - 1, n = 0; i >= 0 && n < MOBILE_AHEAD; i--) if (REALMS[D.bag[i]].ready && !keep.has(D.bag[i])) { keep.add(D.bag[i]); n++; }
  let victim = -1;
  REALMS.forEach((R, i) => { if (R.P && R.ready && !keep.has(i) && (victim < 0 || D.history.lastIndexOf(i) < D.history.lastIndexOf(victim))) victim = i; });
  if (victim < 0) return;
  const R = REALMS[victim], k = programs.indexOf(R.P);
  gl.deleteProgram(R.P.p); gl.deleteShader(R.P.fs); if (k >= 0) programs.splice(k, 1);
  R.P = null; R.ready = false; markRealmStates();
}
/* The phone journal records one suspect. Prefer a real draw (including during
   a background link) over a warm-up. On a crossfade choose the costlier draw,
   breaking ties in favour of the arriving scene. No writes on steady frames. */
const PHONE_KEY = 'hyperVisualizer.phone.v1', PHONE_BUILD = '2026-12-13.2';
const phoneStore = { run: [], bad: Object.create(null), b: Object.create(null), rate: 0 };
const GUARD = { live: new Map(), showKey: '', showT: 0, showN: 0, crashed: [], told: false, checkAt: 0 };
function phoneStoreSave() {
  if (!MOBILE) return;
  try { localStorage.setItem(PHONE_KEY, JSON.stringify({ v: 2, build: PHONE_BUILD, run: phoneStore.run, bad: phoneStore.bad, b: phoneStore.b, rate: phoneStore.rate })); } catch (e) { /* storage blocked */ }
}
function guardDraw() {
  if (!glReady || !splashGone || !D.cur) return null;
  const other = D.nxt || D.peek;
  return other && phoneCostOf(other.R) >= phoneCostOf(D.cur.R) ? other.R : D.cur.R;
}
function guardSuspect() {
  const R = guardDraw();
  if (R) return { k: R.key, ph: 'show' };
  for (const [k, ph] of GUARD.live) if (ph === 'compile') return { k, ph };
  return null;
}
function guardWrite() {
  const x = !document.hidden && GUARD.live.size ? guardSuspect() : null;
  phoneStore.run = x ? [x] : []; phoneStoreSave();
}
function guardMark(R, ph) { if (!MOBILE || !R || GUARD.live.get(R.key) === ph) return; GUARD.live.set(R.key, ph); guardWrite(); }
function guardClear(R) { if (MOBILE && R && GUARD.live.delete(R.key)) guardWrite(); }
function guardShowing() { return GUARD.live.get(GUARD.showKey) === 'show'; }
function guardBad(key, why) {
  const old = phoneStore.bad[key];
  phoneStore.bad[key] = { n: old ? old.n + 1 : 1, why, t: Date.now() };
  phoneStoreSave();
}
function guardCooling(x) {
  // One automatic probationary visit after 24 hours. A second failure
  // lengthens the cooling-off period. Success clears the failure history.
  const age = Date.now() - x.t;
  return age >= 0 && age < (x.n > 1 ? 3 : 1) * 86400000;
}
function guardApply() {
  if (!MOBILE) return;
  GUARD.live.clear(); GUARD.showKey = '';
  for (const R of REALMS) {
    const x = phoneStore.bad[R.key];
    R.phoneSkip = x && guardCooling(x) ? x.why : null;
    if (R.phoneSkip) R.failed = true;
  }
}
function guardRetry(R) {
  if (!R || !R.phoneSkip) return;
  delete phoneStore.bad[R.key]; R.phoneSkip = null; R.failed = false; phoneStoreSave(); markRealmStates();
}
function guardTick(dt) {
  if (!MOBILE || OFF.on) return;
  const V = D.nxt || D.cur, key = V ? V.R.key : '';
  if (TIME >= GUARD.checkAt) {
    GUARD.checkAt = TIME + 60;
    for (const R of REALMS) if (R.phoneSkip && !guardCooling(phoneStore.bad[R.key])) {
      R.phoneSkip = null; R.failed = false; markRealmStates();
    }
  }
  if (key !== GUARD.showKey) {
    if (guardShowing()) GUARD.live.delete(GUARD.showKey);
    GUARD.showKey = key; GUARD.showT = 0; GUARD.showN = 0;
    if (V) guardMark(V.R, 'show'); else guardWrite();
  } else if (key && guardShowing()) {
    GUARD.showT += dt; GUARD.showN++;
    if (!D.nxt && GUARD.showT > 2.5 && GUARD.showN > 20) {
      delete phoneStore.bad[key]; guardClear(V.R);
    } else if (!document.hidden && phoneStore.run[0]?.k !== guardDraw()?.key) guardWrite();
  }
  if (!GUARD.told && GUARD.crashed.length && splashGone) {
    GUARD.told = true;
    const R = REALMS.find(r => r.key === GUARD.crashed[0]);
    if (R && R.phoneSkip) toast('Graphics stopped during ' + R.name + '. Skipping it for now. Tap it in the scene list to retry.', 7000);
  }
}
if (MOBILE) {
  let m = null; try { m = JSON.parse(localStorage.getItem(PHONE_KEY) || 'null'); } catch (e) { /* unavailable */ }
  if (m && typeof m === 'object') {
    // Keep learned budgets across releases. Never import old blame or unfinished work.
    if (m.b && typeof m.b === 'object') for (const k of Object.keys(m.b)) { const v = Number(m.b[k]); if (SCN_KEY_RE.test(k) && v > 0 && v <= 4) phoneStore.b[k] = v; }
    phoneStore.rate = Number.isFinite(Number(m.rate)) ? clamp(Number(m.rate), 0, 60) : 0;
    if (m.build === PHONE_BUILD && m.v === 2) {
      for (const [k, x] of Object.entries(m.bad || {})) {
        if (SCN_KEY_RE.test(k) && x && Number.isFinite(x.t) && Date.now()-x.t < 7*86400000)
          phoneStore.bad[k] = { n: x.n > 1 ? 2 : 1, t: x.t, why: x.why || 'crash' };
      }
      const run = Array.isArray(m.run) ? m.run.filter(x => x && typeof x.k === 'string' && SCN_KEY_RE.test(x.k)) : [];
      const x = run.find(x => x.ph === 'show') || run[0];
      if (x) { GUARD.crashed.push(x.k); guardBad(x.k, x.ph === 'compile' ? 'compile' : 'show'); }
    }
  }
  phoneStoreSave(); guardApply();
  document.addEventListener('visibilitychange', guardWrite);
  window.addEventListener('pagehide', () => { phoneStore.run = []; phoneStoreSave(); });
  window.addEventListener('pageshow', guardWrite);
}
// Advance realm preparation by one step of each stage. Returns true when it progressed without waiting on the GPU.
// DBG.prep logs state changes and slow steps (start time, change, time on the page's thread) for hitch hunting.
function realmPrepState() { return (RP.link >= 0 ? 'link ' + REALMS[RP.link].key : '') + (RP.settle.length ? ' settle ' + RP.settle.map((x) => REALMS[x.ri].key).join(',') : '') + (RP.cur >= 0 ? ' warm ' + REALMS[RP.cur].key : ''); }
function stepRealmPrep() {
  const t = performance.now(), before = realmPrepState();
  const out = stepRealmPrepInner(), ms = performance.now() - t, after = realmPrepState();
  if (before !== after || ms > 20) { (DBG.prep = DBG.prep || []).push([Math.round(t), before + ' > ' + after, Math.round(ms)]); if (DBG.prep.length > 300) DBG.prep.shift(); }
  return out;
}
function stepRealmPrepInner() {
  let progressed = false;
  // stage 2b: a warm-up draw in flight
  if (RP.cur >= 0) {
    const ri = RP.cur, R = REALMS[ri], status = gl.clientWaitSync(RP.fence, 0, 0);
    if (status !== gl.TIMEOUT_EXPIRED) {
      gl.deleteSync(RP.fence); RP.fence = null; RP.cur = -1; progressed = true;
      if (RP.curUp) { // ENGINE v26: a new tier for a ready realm: swap it in now that it has drawn once (or drop it and keep the old one)
        RP.curUp = false; const Pn = R.Pnext; R.Pnext = null;
        if (Pn && status !== gl.WAIT_FAILED && R.P) { if ((R.hd || 0) === 0 && !R.P0) R.P0 = R.P; else dropProgram(R.P); R.P = Pn; R.hd = R.nextHd; } // the warmed HD 0 program is kept: a way back that costs nothing
        else if (Pn) { dropProgram(Pn); R.hdFail = R.nextHd; }
        PREPARE.timings.push({ key: R.key, ms: Math.round(performance.now() - R.upT0), linkMs: Math.round(R.upLinkMs), at: Math.round(performance.now()), hd: R.hd || 0, retier: true });
        markRealmStates();
      } else {
        if (status === gl.WAIT_FAILED) {
          R.failed = true;
          if (MOBILE && R.P) { dropProgram(R.P); R.P = null; }
        } else R.ready = true;
        guardClear(R);
        PREPARE.timings.push({ key: R.key, ms: Math.round(performance.now() - R.prepT0), linkMs: Math.round(R.linkMs), at: Math.round(performance.now()), hd: R.hd || 0 });
        realmStateChanged(ri);
      }
    }
  }
  // stage 2a: the next settled realm draws once (the person's choice first)
  if (RP.cur < 0 && RP.settle.length) {
    const wi = RP.want ? RP.settle.findIndex((x) => x.ri === RP.want.ri) : -1, item = RP.settle[wi > 0 ? wi : 0];
    if (performance.now() >= item.at) {
      RP.settle.splice(RP.settle.indexOf(item), 1); progressed = true;
      const ri = item.ri, R = REALMS[ri];
      // Exercise the actual packed scene pipeline once, without changing visits or seeded output. The shader sees a
      // 1280x720 frame (the draw covers its corner), so it runs its usual per-pixel work.
      if (!RP.target) RP.target = makeTarget(2, 2, gl.MIRRORED_REPEAT, true);
      const savedRand = rand, old = R.P;
      // ENGINE v26: a new tier draws with the realm's own live visit when it is on screen (its frame() is not run twice)
      const live = item.up ? [D.cur, D.nxt, D.upcoming, D.peek].find((V) => V && V.R === R) : null;
      try {
        if (item.up) { if (!R.Pnext) throw new Error('tier program missing'); R.P = R.Pnext; }
        rand = mulberry(0x51f15e7d + ri);
        if (live) { gl.bindVertexArray(vao); renderRealm(live, RP.target, [1280, 720]); }
        else {
          const V = makeVisit(ri), quiet = Object.assign({}, F, { onKick: false, onHit: false, onDrop: false, onBar: false });
          V.R.frame(V, quiet, 0); gl.bindVertexArray(vao); renderRealm(V, RP.target, [1280, 720]);
        }
        RP.fence = gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE, 0); gl.flush(); RP.cur = ri; RP.curUp = !!item.up;
      } catch (error) {
        if (item.up) { console.warn('[HyperVisualizer] realm "' + R.key + '" HD ' + R.nextHd + ' warm-up failed; it keeps HD ' + (R.hd || 0) + ':', error); if (R.Pnext) dropProgram(R.Pnext); R.Pnext = null; R.hdFail = R.nextHd; }
        else { console.error('[HyperVisualizer] realm "' + R.key + '" failed to start:', error);
          R.startError = String(error && error.message || error); R.failed = true;
          if (MOBILE && R.P) { dropProgram(R.P); R.P = null; }
          guardClear(R); realmStateChanged(ri); } // ENGINE v24: startError
      } finally { rand = savedRand; if (item.up) R.P = old; gl.bindFramebuffer(gl.FRAMEBUFFER, null); }
    }
  }
  // stage 1: link
  if (RP.link >= 0) {
    const ri = RP.link, R = REALMS[ri];
    if (RP.linkUp) { // ENGINE v26: a ready realm's program at its new tier
      if (!R.Pnext) { RP.link = -1; RP.linkUp = false; progressed = true; }
      else if (programDone(R.Pnext)) {
        RP.link = -1; RP.linkUp = false; progressed = true; R.upLinkMs = performance.now() - R.upT0;
        if (!finalizeProgram(R.Pnext)) { dropProgram(R.Pnext); R.Pnext = null; R.hdFail = R.nextHd; }
        else RP.settle.push({ ri, up: true, at: performance.now() + Math.min(3000, 300 + 0.25 * R.upLinkMs) });
      }
    } else if (programDone(R.P)) {
      RP.link = -1; progressed = true; R.linkMs = performance.now() - R.prepT0;
      if (!finalizeProgram(R.P)) {
        // ENGINE v26: a realm that fails at HD 1 or above is tried once more at HD 0 before it is given up
        if ((R.hd || 0) > 0) { dropProgram(R.P); R.P = null; R.hdFail = R.hd; R.hdCap = 0; R.hd = 0; }
        else { R.failed = true; guardClear(R); realmStateChanged(ri); if (MOBILE && R.P) { dropProgram(R.P); R.P = null; } }
      }
      // the settle pause scales with the link time; before the app opens nothing is waiting on frames, so none
      else RP.settle.push({ ri, at: performance.now() + (glReady ? Math.min(3000, 300 + 0.25 * R.linkMs) : 0) });
    }
  }
  // ENGINE v26: a realm whose tier is HD 0 again (the Max controller capped it, or the person left Max) and that kept its warmed
  // HD 0 program swaps back at once, no compile
  for (const R of REALMS) if (R.P0 && R.ready && !R.Pnext && (R.hd || 0) > 0 && realmTier(R) === 0) { dropProgram(R.P); R.P = R.P0; R.P0 = null; R.hd = 0; progressed = true; }
  // On a phone the warm draw and fence also own the slot. Never submit
  // another program on the tick that retired the last one.
  if (RP.link < 0 && (!MOBILE || (!progressed && !realmPrepBusy()))) {
    // ENGINE v26: the scene on screen (and the next one) at the wrong tier come first, then realms not prepared yet, then
    // every other ready realm at the wrong tier
    let up = nextRetier(true), ri = -1;
    if (up < 0) { ri = nextRealmToPrepare(); if (ri < 0) up = nextRetier(false); }
    if (ri >= 0) {
      mobileEvictRealm();
      if (MOBILE && PREPARE.mode !== 'full' && REALMS.filter(r => r.P).length >= MOBILE_KEEP) return progressed;
      const R = REALMS[ri];
      // ENGINE v26: every realm is prepared at HD 0 first when the tier is higher (except for tools: mode 'full'), so the whole
      // playlist is there within the usual time and a scene picked by hand shows within seconds; its HD 1 program follows in the
      // background, and the HD 0 one is kept as the instant way back (R.P0)
      const want = realmTier(R), tier = want > 0 && (PREPARE.mode !== 'full' || R.hdFail === want) ? 0 : want;
      guardMark(R, 'compile'); // PHONE CRASH GUARD: on disk before the driver sees the shader
      R.prepT0 = performance.now(); R.P = makeProgram(R.key, realmSourceAt(R, tier)); R.hd = tier; RP.link = ri; progressed = true;
    } else if (up >= 0) {
      const R = REALMS[up]; R.upT0 = performance.now(); R.nextHd = realmTier(R);
      R.Pnext = makeProgram(R.key, realmSourceAt(R, R.nextHd)); RP.link = up; RP.linkUp = true; progressed = true;
    }
  }
  if (!realmPrepBusy() && RP.target) { freeTarget(RP.target); RP.target = null; }
  return progressed;
}
function realmStateChanged(ri) {
  scnVerified(ri); // ENGINE v24: a scene pack passed or failed its compile check
  markRealmStates();
  const w = RP.want;
  if (!w || w.ri !== ri) return;
  RP.want = null;
  if (REALMS[ri].ready && glReady && D.cur) goRealm(ri, w.dur, w.style);
  else if (REALMS[ri].failed) toast(REALMS[ri].name + ' could not be prepared on this GPU.');
}

/* spectrum texture: row 0 = log spectrum, row 1 = waveform */
const NB = 256;
const specBytes = new Uint8Array(NB * 2);
let specTex = null;
function makeSpecTex() {
  specTex = gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D, specTex);
  gl.pixelStorei(gl.UNPACK_ALIGNMENT, 1);
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.R8, NB, 2, 0, gl.RED, gl.UNSIGNED_BYTE, specBytes);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
}

/* render targets */
let W = 0, H = 0, RW = 0, RH = 0;
const RT = { A: null, B: null, N: null, hi: null, fb: [null, null], cur: 0, down: [], up: [], expo: [null, null], ei: 0 };
const BLOOM_LEVELS = 5;
function allocTargets(rw, rh) {
  // Commit the whole new set atomically. A failed extreme allocation must leave the last valid scene intact.
  const created = [], make = (...args) => { const t = makeTarget(...args); created.push(t); return t; };
  try {
    const next = { A: make(rw, rh, gl.MIRRORED_REPEAT, true), B: make(rw, rh, gl.MIRRORED_REPEAT, true),
      N: make(Math.max(1, Math.round(rw / 3)), Math.max(1, Math.round(rh / 3)), gl.MIRRORED_REPEAT, true),
      fb: [make(rw, rh), make(rw, rh)], down: [], up: [] };
    let w = rw, h = rh;
    for (let i = 0; i < BLOOM_LEVELS; i++) {
      w = Math.max(1, w >> 1); h = Math.max(1, h >> 1);
      next.down.push(make(w, h)); next.up.push(i < BLOOM_LEVELS - 1 ? make(w, h) : null);
    }
    const keep = RT.fb[RT.cur];
    if (keep) {
      gl.bindFramebuffer(gl.READ_FRAMEBUFFER, keep.fbo); gl.bindFramebuffer(gl.DRAW_FRAMEBUFFER, next.fb[0].fbo);
      gl.blitFramebuffer(0, 0, keep.w, keep.h, 0, 0, rw, rh, gl.COLOR_BUFFER_BIT, gl.LINEAR);
    }
    [RT.A, RT.B, RT.N, ...RT.fb, ...RT.down, ...RT.up].forEach(freeTarget);
    Object.assign(RT, next, { cur: 0 }); RW = rw; RH = rh;
  } catch (error) { created.forEach(freeTarget); throw error; }
  finally { gl.bindFramebuffer(gl.FRAMEBUFFER, null); }
}

