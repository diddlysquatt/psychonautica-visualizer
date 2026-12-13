/* ============================== quality =============================== */
// Auto keeps one relative cost budget per realm (1 = native resolution at the chosen detail) and spends it in this
// order: resolution down to AUTO_RES_FLOOR of native (barely visible after the EASU upscale), then the fractal detail
// the realm shaders get (an internal multiplier shown in the render info line, never below 0.5x effective), and only
// as a last resort resolution below the floor. Recovery runs the same ladder upward.
// MOBILE: the resolution floor is lower (the EASU upscale hides it on a small, dense screen) and Auto starts from a
// smaller budget (MOBILE_START_BUDGET: ~0.7 resolution at ~0.6x detail) and climbs only if the phone keeps up.
const AUTO_RES_FLOOR = MOBILE ? 0.42 : 0.85, AUTO_START = AUTO_RES_FLOOR * AUTO_RES_FLOOR;
const Q = { scale: 0.75, acc: 0, n: 0, t: 0, ceil: 1, ceilT: 0, realmScale: REALMS.map(() => null), last: 0, lastRi: -1, detailNow: 1 };
if (MOBILE) Q.lastScale = MOBILE_START_BUDGET;
function autoDetailFloor() { return clamp(0.5 / Math.max(0.5, E.detail), 0.03, 1); }
// cost budget -> [resolution scale, detail multiplier]
function budgetSplit(b) {
  const f2 = AUTO_START, dmin = autoDetailFloor();
  if (b >= f2) return [Math.sqrt(b), 1];
  if (b >= f2 * dmin) return [AUTO_RES_FLOOR, b / f2];
  return [Math.max(0.3, Math.sqrt(b / dmin)), dmin];
}
// A realm not measured yet starts from the budget the last realm settled at instead of restarting low and climbing
// through several reallocations on every switch; a slow realm still drops within one measurement window.
function realmStartScale(ri) {
  const previous = Q.lastScale || (MOBILE ? MOBILE_START_BUDGET : AUTO_START);
  return MOBILE ? Math.min(previous, (REALMS[ri]?.cost || 1) >= 2 ? .27 : .42) : previous;
}
// above 1 the frame is rendered larger than the screen and averaged down (supersampling) for recording on big GPUs
const QUALITY = { low: 0.42, medium: 0.58, high: 0.78, ultra: 1.0, cinema: 1.5, insane: 2.0, extreme: 3.0, offline: 4.0 };
const PIXEL_BUDGET = { auto: 8.5e6, low: 8.5e6, medium: 8.5e6, high: 8.5e6, max: 8.5e6, ultra: 36e6, cinema: 36e6, insane: 36e6, extreme: 64e6, offline: 96e6 };
function autoBudget() {
  if (D.nxt || D.peek || !D.cur) return Q.lastScale || AUTO_START; // hold through a crossfade or a peek
  const ri = D.cur.ri;
  if (Q.realmScale[ri] == null) Q.realmScale[ri] = realmStartScale(ri);
  Q.lastRi = ri;
  return (Q.lastScale = Q.realmScale[ri]);
}
function targetScale() {
  if (MOBILE && !OFF.on) return phoneSplit(phoneBudget())[0]; // PHONE GOVERNOR (11 Dec 2026): every setting on a phone
  if (E.quality === 'max') return MOBILE ? QUALITY.high : OFF.on ? (DBG.maxScale || 1) : maxScaleNow(); // ENGINE v26 (a phone: 'high')
  if (E.quality !== 'auto') return QUALITY[E.quality] || 0.75;
  if (OFF.on) return 1; // a virtual clock has no meaningful realtime performance signal
  return budgetSplit(autoBudget())[0];
}
/* ENGINE v26 (sharp) + v27 (sharp first): MAX ON A DESKTOP. The owner runs Max on an RTX 5060 at 1920x1080. Max used to be the
   fixed 'high' tier: 61% of the screen's pixels (scale .78, upscaled) and the phone shader tier HD 0. 'max' separates the two
   decisions: HD 1 detail first, and a render scale chosen per scene, native first:
     HD 1 at scale 1.0 -> .9 -> .8, and only if HD 1 does not fit even at .8:
     HD 0 at scale 1.0 -> .9 -> .8 -> .7 -> .6   (R.hdCap = 0 for that scene: its HD 0 program links in the background and swaps in
                                                  after a warm draw, so nothing stalls; HD 1 is not retried for it in that page).
   v27, 8 Dec ("make sure Max gets as high a resolution as it can without the frame rate going under about 30"): v26 held every
   scene to 60 fps, so on his PC heavy scenes sat at .6-.7 and HD 0 (T3RM 1152 x 546, HD 0, GPU 9-13 ms) when full resolution
   would have cost about 25 ms. Now each scene runs in one of two modes, each with its GPU budget:
     FAST: 85% of a 60 Hz frame, 14.2 ms (or of the display's own interval when that is slower): 60 fps, as v26;
     SLOW: 85% of a 30 fps frame, 28.3 ms: the scene climbs to the highest step that fits, and the frame rate goes where it goes
           between about 30 and 60.
   A scene is FAST while its peak-held cost per pixel says it holds the FAST budget at scale .9 or better at the tier it draws
   (cheap scenes stay at 60 fps at full or near-full resolution, as before), SLOW once that cost at .9 passes the FAST budget,
   and FAST again only when it falls under 85% of it, judged on a slower peak (1% a window, half-life ~80 s; no flapping). The mode is decided before the step in every window, so a
   change of mode never moves the step by itself. Everything tied to the frame follows the mode: the budget, the late-frame line
   (frames over 1.3 x the frame aimed at), the GPU's hard line (.95 of it) and the no-timer thresholds; and the display's interval
   is never learned upward from a SLOW scene's frames (those ~33 ms are the controller's choice, not the display's).
   HD 1 stops at .8 (64% of the pixels): where HD 1 fits 28.3 ms at .7 but not at .8 (HD 1 cost 44-58 ms per full frame), HD 0 at
   1.0 costs 15-24 ms (HD 1 / HD 0 = 2.4-3 in most scenes), so it draws twice the pixels at a higher frame rate, and .7 (49%) is
   the softness he complained about. A scene caps to HD 0 only when HD 1 cannot hold the SLOW budget at .8.
   Measured (work/sharp/fps.md): HD 1 costs 1.5 to 4x the GPU time of HD 0 at the same scale in many scenes, and a scene's cost swings
   2 to 5x with the camera tour and the music, so the controller keeps, per scene and tier, a peak-hold of its cost per pixel
   (decaying ~3% per window, half-life about 25 s) and only steps up when that peak would still fit.
   The signal is the GPU's own time for the frame (EXT_disjoint_timer_query_webgl2, 90th percentile of 1.2 s windows), against the
   mode's budget: down one step per window over 108% of the budget while frames are late (2% of the window) or the GPU passes .95
   of the frame aimed at (15.8 / 31.7 ms), or over 125% in any case (two steps over 150%); up after two windows in a row whose
   peak-held cost still fits under 95% at the next step (two steps when it fits under 85%), 3 s after the last change. In SLOW the
   frames themselves also decide, because there the timer under-reads (measured 8 Dec: windows at a GPU p90 of 22-25 ms still had
   7-19% of their frames at 50 ms): 5% of a window's frames later than 1.3 frames of 30 fps is a step down while the scene's GPU
   time is over the FAST budget (within 60 s of a step up it closes that step like a failed step up: 30 s, 60, 120 ...), and no
   step up while 2% are late. A step up
   that turns out too slow within 12 s closes that step for the scene for 30 s, then 60, 120 ... (no thrashing). Each scene
   remembers its tier and step; a scene not seen yet starts where the last one settled. Without the timer query (some browsers)
   the frame interval decides: FAST as Auto does (slow: > 1/50 s; room: < 1/57 s); a scene that misses 60 fps at .9 or below goes
   SLOW instead of stepping further down (down over 1.2 frames of 30 fps, up under .9 of one) and stays SLOW in that page (with no
   cost to read, a quiet passage at 60 fps says nothing about the next loud one); the same back-off and HD 0 last resort. Every realm is first prepared at HD 0 (fast, as
   Balanced) and keeps that warmed program when its HD 1 one swaps in, so the way back to HD 0 is instant. Crossfades, peeks, the first 1.5 s of a visit and the
   window after a change are not measured. The runtime detail (uDetail) stays at the preset's 1.5x: lowering it saved little.
   Swaps without stutter: a scene's HD 1 program arrives with a cautious first step (see MAX_HD_UP), a scene never measured at HD 1
   starts at .8, and a scene whose own HD 0 cost already rules HD 1 out is capped before HD 1 is ever drawn. */
const MAX_SCALES = [[1, .9, .8, .7, .6], [1, .9, .8]]; // by tier: HD 0, HD 1 (v27: HD 1 stops at .8, see above)
const MAX_RCAS = [0.5, 0.6, 0.7, 0.85]; // see the composite's uSharp
// HD 1 / HD 0 cost per pixel, measured per scene on the RTX 5060: 1.7 (tess) to 5.2 (GL1PH), most 2.4-3. After a tier change the first
// step is picked with a cautious guess (going up: 4.5, so it starts low and climbs instead of stuttering; going down: 2), and a
// scene whose measured HD 0 cost already puts HD 1 30% over the SLOW budget at .8 even at the mild ratio is capped before HD 1 is drawn
const MAX_HD_UP = 4.5, MAX_HD_DOWN = 2, MAX_HD_MILD = 2.4;
const GT = { ext: null, live: [], free: [], ms: [], on: false };
function gpuTimerBegin() {
  if (!GT.ext || MOBILE || OFF.on || E.quality !== 'max' || DBG.noTimer) return null;
  const q = GT.free.pop() || gl.createQuery(); gl.beginQuery(GT.ext.TIME_ELAPSED_EXT, q); return q;
}
function gpuTimerEnd(q) { if (q) { gl.endQuery(GT.ext.TIME_ELAPSED_EXT); GT.live.push(q); } }
function gpuTimerPoll() {
  if (!GT.ext) return;
  while (GT.live.length) {
    const q = GT.live[0];
    if (!gl.getQueryParameter(q, gl.QUERY_RESULT_AVAILABLE)) break;
    const ns = gl.getQueryParameter(q, gl.QUERY_RESULT), disjoint = gl.getParameter(GT.ext.GPU_DISJOINT_EXT);
    GT.live.shift(); GT.free.push(q);
    if (!disjoint && ns > 0) { GT.ms.push(ns / 1e6); GT.on = true; if (DBG.gpuRec) DBG.gpuRec.push(ns / 1e6); }
  }
  if (GT.live.length > 12) GT.free.push(GT.live.shift()); // results that never arrive: recycle the oldest
}
const MXQ = { st: [], last: [1, 1], hold: 1, acc: 0, n: 0, t: 0, dts: [], disp: 1 / 60, log: [], budget: 14.2 };
// ENGINE v27: the frame a mode aims at (s: FAST 60 fps, SLOW 30 fps, either slower when the display is) and its GPU budget (ms)
function maxFrame(slow) { return Math.max(slow ? 1 / 30 : 1 / 60, MXQ.disp); }
function maxBudget(slow) { return 0.85 * maxFrame(slow) * 1000; }
// SLOW once the peak-held cost at scale .9 passes the FAST budget, FAST again under 85% of it; the mode keeps its own peak, decaying
// 1% a window (half-life ~80 s, the steps' peak 3%), so a scene that rises into SLOW gradually does not leave it in every quiet bar
function maxMode(st) { const c = st.mp * .81, f = maxBudget(false); if (c > f) st.slow = true; else if (c < f * .85) st.slow = false; }
function maxState(ri) { // a scene never measured at HD 1 starts there from .8 up
  if (MXQ.st[ri]) return MXQ.st[ri];
  maxMemLoad();
  const R = REALMS[ri], hd = Math.min(1, R.hd || 0), x = MXQ.mem && MXQ.mem.s[R.key];
  return (MXQ.st[ri] = { hd, i: Math.min(x && x[0] === hd ? x[1] : hd ? Math.max(2, MXQ.last[1]) : MXQ.last[0], MAX_SCALES[hd].length - 1), peak: 0, minI: 0, minT: -1e9, fails: 0, chg: -1e9, upT: -1e9, good: 0, bottom: 0, slow: false, mp: 0 });
}
// the highest step of a tier whose predicted cost (cost per pixel x scale^2) fits under f x budget, else its last step
function maxFit(hd, perPix, f, budget) { const L = MAX_SCALES[hd]; for (let i = 0; i < L.length; i++) if (perPix * L[i] * L[i] < budget * f) return i; return L.length - 1; }
// the tier a scene draws now can change under the controller (its HD 1 program arrives, or its HD 0 one after a cap): remap the step
function maxSync(st, R) {
  const hd = Math.min(1, R.hd || 0);
  if (st.hd === hd) return;
  const est = st.peak > 0 ? st.peak * (hd > st.hd ? MAX_HD_UP : 1 / MAX_HD_DOWN) : 0;
  const x = MXQ.mem && MXQ.mem.s[R.key];
  st.hd = hd; st.peak = st.mp = est * .8; if (est > 0) maxMode(st);
  st.i = Math.min(x && x[0] === hd ? x[1] : est > 0 ? maxFit(hd, est, .95, maxBudget(st.slow)) : MXQ.last[hd], MAX_SCALES[hd].length - 1);
  st.minI = 0; st.minT = -1e9; st.fails = 0; st.good = 0; st.bottom = 0; st.chg = TIME;
}
function maxScaleNow() {
  if (D.nxt || D.peek || !D.cur) return MXQ.hold; // hold through a crossfade or a peek
  const st = maxState(D.cur.ri); maxSync(st, D.cur.R);
  return (MXQ.hold = MAX_SCALES[st.hd][st.i]);
}
function maxUpdate(dt) {
  gpuTimerPoll();
  Q.detailNow = 1;
  const ri = D.cur.ri, R = REALMS[ri], st = maxState(ri); maxSync(st, R);
  const reset = () => { MXQ.acc = 0; MXQ.n = 0; MXQ.t = 0; MXQ.dts.length = 0; GT.ms.length = 0; };
  if (D.nxt || D.peek || D.timeIn < 1.5 || TIME - st.chg < 1.2 || MXQ.ri !== ri) { MXQ.ri = ri; reset(); return; }
  MXQ.acc += dt; MXQ.n++; MXQ.t += dt; MXQ.dts.push(dt);
  if (MXQ.t < 1.2) return;
  const avg = MXQ.acc / MXQ.n, dts = MXQ.dts.slice().sort((a, b) => a - b), med = dts[dts.length >> 1];
  const g = GT.ms.slice().sort((a, b) => a - b), g90 = g.length >= 8 ? g[Math.floor(g.length * .9)] : null;
  reset();
  // the display's interval: the fastest window median seen, drifting back up slowly (a 30 Hz power mode is found again); never
  // upward from a SLOW scene's windows (ENGINE v27: its ~33 ms frames are the controller's choice, not the display's)
  MXQ.disp = Math.min(st.slow ? MXQ.disp : MXQ.disp * 1.01, Math.max(1 / 240, med));
  const now = TIME, L = MAX_SCALES[st.hd], last = L.length - 1, s2 = L[st.i] * L[st.i];
  // ENGINE v27: the mode first (from this window's cost too), then everything below against that mode's frame and budget
  if (g90 !== null) { st.peak = Math.max(st.peak * .97, g90 / s2); st.mp = Math.max(st.mp * .99, g90 / s2); maxMode(st); }
  const frame = maxFrame(st.slow), budget = MXQ.budget = maxBudget(st.slow), slowBudget = maxBudget(true);
  const late = dts.filter((x) => x > (st.slow ? frame : MXQ.disp) * 1.3).length / dts.length;
  let down = 0, room = false, up = 1, lateDown = false;
  if (g90 !== null) {
    const pp = g90 / s2;
    // down: one step, two when far over (one window never moves it further: a burst of other GPU work must not throw it to the bottom)
    // over the budget only counts when frames really are late (or the GPU is past .95 of the frame aimed at, or far over)
    if (g90 > budget * 1.25 || (g90 > budget * 1.08 && (late >= .02 || g90 > frame * 950))) down = g90 > budget * 1.5 && st.i + 1 < last && pp * L[st.i + 1] * L[st.i + 1] > budget ? 2 : 1;
    // ENGINE v27: in SLOW the frames have the last word: 5% of a window later than 1.3 frames of 30 fps is a step down while our own
    // GPU load is real (the timer misses the compositor and other GPU work: windows at a GPU p90 of 22-25 ms still had 7-19% of
    // their frames at 50 ms on a 60 Hz screen), and there is no step up while 2% are late
    if (st.slow && !down && late >= .05 && g90 > maxBudget(false)) { down = 1; lateDown = true; }
    room = st.i > 0 && st.peak * L[st.i - 1] * L[st.i - 1] < budget * .95 && !(st.slow && late >= .02);
    if (room && st.i > 1 && st.peak * L[st.i - 2] * L[st.i - 2] < budget * .85) up = 2; // plenty of room: two steps at once
  } else {
    const slow = st.slow ? frame * 1.2 : Math.max(1 / 50, MXQ.disp * 1.25);
    if (avg > slow) down = avg > slow * 1.45 ? 2 : 1; else if (st.slow && late >= .05) { down = 1; lateDown = true; }
    room = st.i > 0 && avg < (st.slow ? frame * .9 : Math.max(1 / 57, MXQ.disp * 1.05)) && !(st.slow && late >= .02);
    // ENGINE v27, no timer, no cost to read: SLOW for the rest of the page once 60 fps fails at .9 or below (a quiet passage at
    // 60 fps says nothing about the next loud one, and SLOW still runs at 60 whenever the GPU keeps up)
    if (!st.slow && down && L[st.i] < .95) { st.slow = true; down = 0; room = false; }
  }
  MXQ.log.push([Math.round(now * 10) / 10, R.key, st.hd, L[st.i], g90 === null ? null : +g90.toFixed(2), +(avg * 1000).toFixed(1), down, room ? 1 : 0, +st.peak.toFixed(1), +late.toFixed(3), st.slow ? 1 : 0]); if (MXQ.log.length > 400) MXQ.log.shift();
  if (down) {
    st.good = 0;
    // HD 1 that cannot hold even the SLOW budget at its lowest step: twice at that step, or twice in a row predicted 30% over it
    // there from any step. The scene drops to HD 0: its kept, warmed HD 0 program swaps back at once (or links in the background)
    const hopeless = g90 !== null && st.hd > 0 && (g90 / s2) * L[last] * L[last] > slowBudget * 1.3;
    if (st.slow && st.hd > 0 && HD_NOW > 0 && R.hdCap == null && (st.i === last || hopeless) && ++st.bottom >= 2) { R.hdCap = 0; st.bottom = 0; maxMemNote(R, { hd: 0, i: 1 }); return; }
    if (!(st.i === last || hopeless)) st.bottom = 0;
    if (now - st.upT < (lateDown ? 60 : 12)) { st.fails++; st.minI = st.i + 1; st.minT = now + 30 * Math.pow(2, st.fails - 1); } // that step up did not hold
    if (st.i < last) { st.i = Math.min(last, st.i + down); st.chg = now; MXQ.last[st.hd] = st.i; }
    return;
  }
  st.bottom = 0;
  // HD 0 on screen, HD 1 still to come for this scene: when HD 0's own peak says HD 1 cannot hold the SLOW budget even at .8, it is
  // never drawn
  const b1 = MAX_SCALES[1][MAX_SCALES[1].length - 1];
  if (g90 !== null && st.hd === 0 && HD_NOW > 0 && R.hdCap == null && st.peak * MAX_HD_MILD * b1 * b1 > slowBudget * 1.3) { R.hdCap = 0; maxMemNote(R, st); }
  if (room && now - st.chg > 3 && (st.i - 1 >= st.minI || now > st.minT)) {
    if (++st.good >= 2) { st.i = Math.max(st.i - up, now > st.minT ? 0 : st.minI); st.good = 0; st.chg = st.upT = now; MXQ.last[st.hd] = st.i; }
  } else st.good = 0;
  if (now - st.chg > 6) { MXQ.last[st.hd] = st.i; if (now - st.chg > 15) maxMemNote(R, st); }
}
// ENGINE v27: the render info line's Max part, in plain words
function maxInfo() {
  const V = D.cur, st = V && MXQ.st[V.ri], e = MXQ.log[MXQ.log.length - 1], ok = !!(e && V && e[1] === V.R.key);
  return 'Max: ' + (RW < W ? Math.round(100 * RW / W) + '% resolution' : 'full resolution') + ', HD ' + ((V && V.R.hd) || 0)
    + (ok && e[4] !== null ? ', GPU ' + e[4] + ' ms' : '') + (ok ? ' (' + Math.round(1000 / e[5]) + ' fps' + (st && st.slow ? ', heavy scene: sharpness first' : '') + ')' : '');
}
// ENGINE v26: what Max learned is remembered for this GPU and screen (a per-viewer convenience in localStorage, every access
// guarded): each scene's tier and step, so a returning visitor's scenes open where they held, and a scene that could not keep HD 1
// does not compile it again (its first visit would otherwise drop frames for a few seconds while it is measured). Every 6th
// opening forgets the caps and measures again, so a session with something else loading the GPU does not decide it for good.
const MAX_MEM_KEY = 'hyperVisualizer.v27.max'; // v27: steps and caps learned under the old 60 fps-only budget are forgotten once
function maxMemSig() {
  try { const e = gl.getExtension('WEBGL_debug_renderer_info'); return String(gl.getParameter(e ? e.UNMASKED_RENDERER_WEBGL : gl.RENDERER)).slice(0, 120) + '|' + screen.width + 'x' + screen.height + '@' + (window.devicePixelRatio || 1); } catch (e) { return '?'; }
}
function maxMemLoad() {
  if (MXQ.mem || MOBILE || !gl) return;
  const sig = maxMemSig(); let m = null;
  try { m = JSON.parse(localStorage.getItem(MAX_MEM_KEY) || 'null'); } catch (e) { m = null; }
  if (!m || m.sig !== sig || typeof m.s !== 'object') m = { sig, n: 0, s: {} };
  m.n = (m.n || 0) + 1; m.retry = m.n % 6 === 0;
  MXQ.mem = m; maxMemSave();
}
function maxMemApply() { // remembered HD 0 caps, before any HD 1 compile is queued for those scenes
  maxMemLoad(); const m = MXQ.mem; if (!m || m.retry) return;
  REALMS.forEach((R) => { const x = m.s[R.key]; if (x && x[0] === 0 && x[2] && R.hdCap == null) R.hdCap = 0; });
}
function maxMemNote(R, st) {
  const m = MXQ.mem; if (!m) return;
  const x = [st.hd, st.i, R.hdCap === 0 ? 1 : 0], o = m.s[R.key];
  if (o && o[0] === x[0] && o[1] === x[1] && o[2] === x[2]) return;
  m.s[R.key] = x; clearTimeout(MXQ.memT); MXQ.memT = setTimeout(maxMemSave, 2000);
}
function maxMemSave() { try { const m = MXQ.mem; if (m) localStorage.setItem(MAX_MEM_KEY, JSON.stringify({ sig: m.sig, n: m.n, s: m.s })); } catch (e) { /* storage blocked */ } }
function qualityUpdate(dt) {
  if (MOBILE && !OFF.on && D.cur) { phoneGovUpdate(dt); return; } // PHONE GOVERNOR (11 Dec 2026)
  if (E.quality === 'max' && !OFF.on && !MOBILE && D.cur) { maxUpdate(dt); return; } // ENGINE v26
  if (OFF.on || E.quality !== 'auto' || !D.cur) { Q.detailNow = 1; return; }
  // the detail multiplier eases (a step in loop counts would pop); resolution changes are discrete anyway
  Q.detailNow = ease(Q.detailNow, budgetSplit(autoBudget())[1], dt, 0.5);
  const ri = D.cur.ri;
  if (Q.sampleRi !== ri) {
    Q.sampleRi = ri; Q.n = Q.t = Q.late = Q.fastWindows = Q.cooldown = 0;
  }
  if (D.nxt || D.peek) { Q.n = Q.t = Q.late = 0; return; }
  Q.n++; Q.t += dt;
  if (dt > 1 / 42) Q.late++;
  Q.cooldown = Math.max(0, Q.cooldown - dt);
  if (Q.t < .85 || Q.n < 5) return;
  const avg = Q.t / Q.n, late = Q.late / Q.n;
  Q.n = Q.t = Q.late = 0;
  let b = Q.realmScale[ri] ?? realmStartScale(ri);
  const minDetail = autoDetailFloor(), low = QUALITY.low ** 2 * minDetail;
  const overloaded = avg > 1 / 46 || late > .24;
  if (overloaded) {
    Q.fastWindows = 0; Q.cooldown = 6;
    // Reach the Low preset's pixel count before accepting a steady 30 Hz display.
    // If even Low misses 30 Hz, keep reducing both workload and pixel count.
    const floor = avg <= 1 / 28 && late > .88 ? low : .09 * minDetail;
    b = Math.min(b, Math.max(floor, b * (avg > .040 ? .52 : .77)));
  } else if (avg < 1 / 55 && late < .08) {
    if (++Q.fastWindows >= 3 && Q.cooldown === 0) {
      b = Math.min(1, b * 1.12); Q.fastWindows = 0;
    }
  } else Q.fastWindows = 0;
  Q.realmScale[ri] = clamp(b, .09 * minDetail, 1);
}

/* PHONE GOVERNOR (11 Dec 2026). On a phone (MOBILE) this replaces the fixed steps and the Auto controller above, at EVERY
   Resolution setting: the owner's S25 Ultra lagged badly on heavy scenes even at Low with Detail at its minimum, because Low was
   a fixed 0.42 scale with nothing watching the frame rate. The setting is now a CEILING (Auto and Native: the whole canvas,
   Low .42, Medium .58, High .78; the canvas itself is capped at 1.5 device pixels per CSS pixel) and the governor keeps the
   frame rate up under it. One cost budget per scene (b = render scale^2 x detail multiplier) is spent in this order:
     resolution down to PHONE_RES_SOFT (Low's own scale), then the scene's detail (uDetail) down to PHONE_DETAIL_MIN, then
     resolution down to PHONE_RES_MIN (a quarter of the canvas each way).
   The signal is the frame interval (phones have no GPU timer): windows of half a second; a window whose median frame is over
   25 ms (under 40 fps) or with 30% of its frames over 25 ms cuts the budget in proportion to how slow it was (a 15 fps window
   cuts it to about 40% at once, so a heavy scene is fixed within about a second); a stall over 250 ms (a compile, the tab
   hiccuping) is not counted. It climbs back by 15% only after two seconds of frames under 19 ms (over 52 fps) and never within
   four seconds of a cut; a climb that has to be undone within six seconds blocks that level for 20 s, then 40, 80 ... so it
   does not hunt. Render sizes are rounded to 1/32 of the canvas, so small budget changes never reallocate the targets.
   A scene not seen yet starts from what this phone has shown it can afford (PHG.rate, learned from the scenes before it and
   remembered in the browser) divided by the scene's phone cost (R.phoneCost: GPU ms for the whole canvas at detail 1, measured
   on the RTX 5060 in phone mode; R.cost stands in when a scene has none), so heavy scenes START low and light ones high.
   The budgets each scene settled at are remembered for the next visit (phoneStore, 07-webgl-core.js). Desktop never runs this. */
const PHONE_RES_SOFT = 0.42, PHONE_RES_MIN = 0.25, PHONE_DETAIL_MIN = 0.35, PHONE_RATE0 = 2.2;
const PHG = { b: Object.create(null), key: '', t: 0, n: 0, dts: [], stall: 0, good: 0, cut: -1e9, climb: -1e9, climbFrom: 0, block: 0, blockT: -1e9, fails: 0, hold: 0, since: 0, log: [] };
function phoneCeil() { const q = E.quality === 'max' ? 'high' : E.quality; return q === 'auto' ? 1 : Math.min(1, QUALITY[q] || 0.75); }
function phoneDetailFloor() { return clamp(PHONE_DETAIL_MIN / Math.max(baseDetail(), 1e-3), 0.05, 1); }
function phoneFloorBudget() { return PHONE_RES_MIN * PHONE_RES_MIN * phoneDetailFloor(); }
function phoneSplit(b) { // cost budget -> [resolution scale, detail multiplier]
  const c = phoneCeil(), soft = Math.min(PHONE_RES_SOFT, c), s2 = soft * soft, dmin = phoneDetailFloor();
  b = clamp(b, phoneFloorBudget(), c * c);
  if (b >= s2) return [Math.min(c, Math.sqrt(b)), 1];
  if (b >= s2 * dmin) return [soft, b / s2];
  return [Math.max(PHONE_RES_MIN, Math.sqrt(b / dmin)), dmin];
}
function phoneCostOf(R) { return R && R.phoneCost > 0 ? R.phoneCost : R && R.cost >= 2 ? 6 : 3; }
// Even a long run of cheap frames on a fast scene cannot authorise
// full resolution on a costly one. Keep headroom for its busier views.
function phoneLimit(R) { return Math.min(phoneCeil() ** 2, 2.5 / phoneCostOf(R)); }
function phoneStart(R) { // what this phone can afford (learned), for this scene's cost
  const m = phoneStore.b && phoneStore.b[R.key];
  if (m > 0) return m;
  return (phoneStore.rate > 0 ? phoneStore.rate : PHONE_RATE0) / phoneCostOf(R);
}
function phoneB(R) { if (!R) return PHONE_RES_SOFT * PHONE_RES_SOFT; let b = PHG.b[R.key]; if (b == null) b = PHG.b[R.key] = phoneStart(R); return clamp(b, phoneFloorBudget(), phoneLimit(R)); }
function phoneBudget() {
  if (!D.cur) return PHG.hold || phoneB(REALMS[RP.first]);
  // a crossfade or a peek renders at the lower of the two scenes' budgets: a heavy scene never comes in at a light one's size
  let b = phoneB(D.cur.R);
  for (const V of [D.nxt, D.peek]) if (V && V.R !== D.cur.R) b = Math.min(b, phoneB(V.R), 3.5 / (phoneCostOf(D.cur.R) + phoneCostOf(V.R)));
  // rounded to 1/32 of the canvas in scale, so a small change in the budget never reallocates the targets
  const sp = phoneSplit(b), q = Math.max(PHONE_RES_MIN, Math.round(sp[0] * 32) / 32);
  return (PHG.hold = q * q * sp[1]);
}
function phoneGovUpdate(dt) {
  const R = D.cur.R, now = TIME;
  Q.detailNow = ease(Q.detailNow, phoneSplit(phoneB(R))[1], dt, 0.5);
  if (PHG.key !== R.key) { PHG.key = R.key; PHG.t = PHG.n = PHG.stall = PHG.good = 0; PHG.dts.length = 0; PHG.since = now; PHG.hadCut = false; PHG.block = 0; PHG.fails = 0; PHG.climb = -1e9; }
  if (D.nxt || D.peek || D.timeIn < 0.6 || now - PHG.cut < 0.6) { PHG.t = PHG.n = 0; PHG.dts.length = 0; return; } // the change settles first
  if (dt > 0.25) { PHG.stall++; return; } // a stall (compile, tab hiccup): not the scene's cost
  PHG.dts.push(dt); PHG.t += dt;
  if (PHG.t < 0.5 || PHG.dts.length < 8) return;
  const d = PHG.dts.slice().sort((a, b) => a - b), med = d[d.length >> 1], late = PHG.dts.filter((x) => x > 0.025).length / PHG.dts.length;
  PHG.t = 0; PHG.dts.length = 0;
  let b = phoneB(R); const floor = phoneFloorBudget(), ceil2 = phoneLimit(R);
  let act = 0;
  if ((med > 0.025 || late > 0.3) && b > floor * 1.001) {
    const f = clamp((1 / 48) / Math.max(med, 1 / 48), 0.4, 0.85) * (med > 0.025 ? 1 : 0.9);
    if (now - PHG.climb < 6 && PHG.climbFrom > 0) { PHG.fails++; PHG.block = PHG.climbFrom; PHG.blockT = now + 20 * Math.pow(2, PHG.fails - 1); } // that climb did not hold
    b = Math.max(floor, b * f); PHG.cut = now; PHG.good = 0; PHG.climbFrom = 0; act = -1;
  } else if (med < 0.0192 && late < 0.03 && b < ceil2 * 0.999) {
    if (++PHG.good >= 4 && now - PHG.cut > 4) {
      const nb = Math.min(ceil2, b * 1.15);
      if (!(PHG.block > 0 && now < PHG.blockT && nb > PHG.block * 1.001)) { PHG.climbFrom = b; b = nb; PHG.climb = now; act = 1; }
      PHG.good = 0;
    }
  } else PHG.good = 0;
  PHG.b[R.key] = b;
  PHG.log.push([Math.round(now * 10) / 10, R.key, +(med * 1000).toFixed(1), +late.toFixed(2), +b.toFixed(3), act, RW + 'x' + RH]); if (PHG.log.length > 300) PHG.log.shift();
  // learning: once a scene has held steady for 6 s, what it settled at tells what this phone affords (a scene that never had to
  // come down only says the phone affords at least that much); the scene's own budget is remembered for its next visit
  if (act < 0) PHG.hadCut = true;
  if (now - PHG.since > 6 && now - PHG.cut > 4 && act === 0) {
    const r = b * phoneCostOf(R), st = phoneStore.b = phoneStore.b || {};
    const rate = clamp(PHG.hadCut ? r : Math.max(phoneStore.rate || 0, r), 0.2, 60);
    if (Math.abs((st[R.key] || 0) - b) > 0.02 * b || Math.abs((phoneStore.rate || 0) - rate) > 0.02 * rate) { st[R.key] = +b.toFixed(4); phoneStore.rate = +rate.toFixed(3); phoneStoreSave(); }
  }
}

// v22: around a scene change the exposure meter's time constant is tau (s) instead of 0.8 (during it and 1.5 s after), and the
// composite's brightness bridge (uBridgeW) holds the picture toward the outgoing scene's screen level: weight 1 through the
// change, then a 2.5 s ease to 0. ref: this frame the meter stores the outgoing scene's level (the change has just begun).
const EXPO_FAST = { until: -1e9, tau: 0.22, ref: false, was: false, end: -1e9, w: 0, out: 2.5 };
function bridgeUpdate() {
  const on = !!D.nxt && D.nxt.R !== (D.cur && D.cur.R); // a reseed of the same scene needs no bridge
  if (on && !EXPO_FAST.was) EXPO_FAST.ref = true;
  if (D.nxt) EXPO_FAST.until = TIME + 1.5;
  if (!on && EXPO_FAST.was) EXPO_FAST.end = TIME;
  EXPO_FAST.was = on;
  const x = clamp((TIME - EXPO_FAST.end) / EXPO_FAST.out, 0, 1);
  EXPO_FAST.w = on ? 1 : 0.5 + 0.5 * Math.cos(Math.PI * x);
}
function resize() {
  let dpr = Math.min(window.devicePixelRatio || 1, MOBILE ? MOBILE_DPR : 2); // MOBILE: lower DPR cap
  // PHONE GOVERNOR: the governor's scale is relative to the 1.5-DPR canvas; while it renders the scene at under half of that
  // canvas (Low, or a heavy scene), the canvas itself drops to 1 device pixel per CSS pixel, so the full-screen passes (the
  // upscale and the composite: a cost no render scale reduces) draw 2.25x fewer pixels. Same scene pixels; back above .6.
  let phoneK = 1;
  if (MOBILE && !OFF.size) {
    const s = targetScale();
    if (!PHG.lowDpr && s < 0.5) PHG.lowDpr = true; else if (PHG.lowDpr && s > 0.6) PHG.lowDpr = false;
    if (PHG.lowDpr && dpr > 1) { phoneK = dpr; dpr = 1; }
  }
  const cw = OFF.size?.width ?? Math.max(1, Math.floor(canvas.clientWidth * dpr));
  const ch = OFF.size?.height ?? Math.max(1, Math.floor(canvas.clientHeight * dpr));
  if (cw !== W || ch !== H) { W = canvas.width = cw; H = canvas.height = ch; }
  // MOBILE: cap the scene's pixel count (render targets are ~60 bytes/pixel in total) to fit phone GPU memory
  const requested = Math.min(1, targetScale() * phoneK), maxPix = Math.min(PIXEL_BUDGET[E.quality] || 8.5e6, MOBILE ? ((QUALITY[E.quality] || 0) > 1 ? MOBILE_PIX_SS : MOBILE_PIX) : Infinity);
  const mts = MAXTEX || 4096;
  const sc = Math.min(requested, Math.sqrt(maxPix / (W * H)), mts / W, mts / H);
  Q.requestedScale = requested; Q.appliedScale = sc;
  Q.limit = sc < requested - 1e-6 ? (W * requested > mts || H * requested > mts ? 'GPU texture limit' : Math.round(maxPix / 1e6) + ' MP budget') : '';
  // Scale both axes together: a texture-size cap must not squash the camera's aspect ratio.
  const rw = Math.max(1, Math.floor(W * sc)), rh = Math.max(1, Math.floor(H * sc));
  if (rw !== RW || rh !== RH) {
    const request = rw + 'x' + rh;
    if (Q.failedRequest === request) { Q.appliedScale = RW / W; if (OFF.on) throw new Error(Q.error || 'GPU target allocation failed'); return; }
    try { allocTargets(rw, rh); Q.error = ''; Q.failedRequest = null; }
    catch (error) {
      Q.error = error.message; Q.failedRequest = request; Q.appliedScale = RW / W;
      if (OFF.on || !RW || !RH) throw error;
      toast(error.message + ' The previous render size is still active.');
    }
  }
  // the EASU upscale target (screen size) whenever the scene renders below native; kept while the screen size holds
  if (RW < W && (!RT.hi || RT.hi.w !== W || RT.hi.h !== H) && Q.hiFailed !== W + 'x' + H) {
    freeTarget(RT.hi); RT.hi = null;
    try { RT.hi = makeTarget(W, H); } catch (error) { Q.hiFailed = W + 'x' + H; } // falls back to a bilinear stretch
  }
}

