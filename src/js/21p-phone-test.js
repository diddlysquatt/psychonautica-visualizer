/* ========================= phone self-test ========================== */
/* PHONE SELF-TEST (11 Dec 2026). Opening the visualizer with ?phonetest=1 in the address plays every scene for a few seconds
   (?ptsecs=N, 2 to 20, default 5) to the built-in silent beat (no music file, no sound) and writes down, per scene, how smoothly
   it ran: frames per second, the longest pause between two frames, the picture size the phone governor used and how long the
   scene took to load. The results stay in the browser (localStorage) as it goes, so a scene that kills the page is caught: open
   the same address again and the test notes "stopped the page" for that scene and carries on with the next one (the phone
   crash guard in 07-webgl-core.js also leaves it out of the normal show from then on). At the end one plain table fills the
   screen, big enough for a screenshot, with a button that copies it as text. Nothing here runs without ?phonetest=1. */
const PT_KEY = 'hyperVisualizer.phonetest.v1';
const PT = { secs: clamp(Math.round(Number(qs.get('ptsecs')) || 5), 2, 20), st: null, el: null, token: 0, frames: null, lost: false };
function ptSave() { try { localStorage.setItem(PT_KEY, JSON.stringify(PT.st)); } catch (e) { /* storage blocked: no crash recovery */ } }
function ptLoad() { try { const s = JSON.parse(localStorage.getItem(PT_KEY) || 'null'); return s && s.v === 1 && Array.isArray(s.keys) && s.res && typeof s.res === 'object' ? s : null; } catch (e) { return null; } }
function ptDevice() {
  let r = '';
  try { const e = gl && gl.getExtension('WEBGL_debug_renderer_info'); r = gl ? String(gl.getParameter(e ? e.UNMASKED_RENDERER_WEBGL : gl.RENDERER)) : ''; } catch (e) { r = ''; }
  return (r ? r + ' · ' : '') + 'screen ' + screen.width + ' x ' + screen.height + ' at ' + (window.devicePixelRatio || 1) + 'x';
}
function ptSetting() { return 'Resolution ' + ({ auto: 'Auto', low: 'Low', medium: 'Medium', high: 'High', max: 'Max', ultra: 'Native' }[E.quality] || E.quality) + ', Detail ' + (+E.detail).toFixed(2) + 'x'; }
function ptBox(html) {
  if (!PT.el) {
    PT.el = document.createElement('div'); PT.el.id = 'phoneTest'; PT.el.setAttribute('role', 'dialog'); PT.el.setAttribute('aria-label', 'Phone test');
    document.body.appendChild(PT.el);
  }
  PT.el.className = ''; PT.el.innerHTML = html; PT.el.hidden = false;
  return PT.el;
}
function ptBanner(text) { const el = ptBox('<button type="button" class="pt-stop">' + text + ' · tap to stop</button>'); el.className = 'pt-banner'; el.querySelector('button').onclick = () => ptStop(); }
function ptEsc(t) { return String(t).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c])); }
// one scene's result in plain words
function ptVerdict(r) {
  if (!r) return 'not tested';
  if (r.status === 'crash') return 'stopped the page';
  if (r.status === 'lost') return 'graphics reset';
  if (r.status === 'failed') return 'could not load';
  if (r.status === 'timeout') return 'did not load';
  return r.fps >= 40 ? 'smooth' : r.fps >= 28 ? 'okay' : 'slow';
}
function ptRows() {
  const st = PT.st;
  return st.keys.map((k) => {
    const R = REALMS.find((x) => x.key === k), r = st.res[k], name = R ? R.name : k;
    const ok = r && r.status === 'ok';
    return { name, verdict: ptVerdict(r), fps: ok ? String(r.fps) : '-', worst: ok ? r.worst + ' ms' : '-', size: ok ? r.size : '-', load: r && r.load != null ? r.load + ' s' : '-' };
  });
}
function ptText() {
  const st = PT.st, rows = ptRows();
  return ['Psychonautica phone test, ' + st.date, st.device, st.setting + ', ' + st.secs + ' s per scene', '']
    .concat(rows.map((x) => x.name + ': ' + x.verdict + (x.fps !== '-' ? ', ' + x.fps + ' frames a second, longest pause ' + x.worst + ', picture ' + x.size : '') + (x.load !== '-' ? ', loaded in ' + x.load : '')))
    .join('\n');
}
function ptResults() {
  const st = PT.st, rows = ptRows();
  const n = (v) => rows.filter((x) => x.verdict === v).length;
  const el = ptBox('<div class="pt-card"><h2>Phone test results</h2>'
    + '<p>' + ptEsc(st.device) + '<br>' + ptEsc(st.setting) + ', ' + st.secs + ' seconds per scene</p>'
    + '<p class="pt-sum">' + n('smooth') + ' smooth · ' + n('okay') + ' okay · ' + n('slow') + ' slow · ' + (n('stopped the page') + n('graphics reset')) + ' stopped · ' + (n('could not load') + n('did not load')) + ' did not load</p>'
    + '<table><thead><tr><th>Scene</th><th>Result</th><th>Frames a second</th><th>Longest pause</th><th>Picture size</th><th>Load time</th></tr></thead><tbody>'
    + rows.map((x) => '<tr data-v="' + ptEsc(x.verdict) + '"><td>' + ptEsc(x.name) + '</td><td>' + ptEsc(x.verdict) + '</td><td>' + x.fps + '</td><td>' + x.worst + '</td><td>' + x.size + '</td><td>' + x.load + '</td></tr>').join('')
    + '</tbody></table><p class="pt-keys">Smooth: 40 or more frames a second. Okay: 28 to 40. Slow: under 28.</p>'
    + '<div class="pt-btns"><button type="button" data-a="copy">Copy results</button><button type="button" data-a="again">Run the test again</button><button type="button" data-a="close">Close</button></div><p class="pt-copied" hidden>Copied. Paste it into a message.</p></div>');
  el.className = 'pt-full';
  el.querySelector('[data-a=copy]').onclick = () => {
    const text = ptText(), done = () => { el.querySelector('.pt-copied').hidden = false; };
    const fallback = () => { const ta = document.createElement('textarea'); ta.value = text; ta.setAttribute('readonly', ''); ta.style.cssText = 'position:fixed;top:0;left:0;opacity:0'; document.body.appendChild(ta); ta.select(); try { document.execCommand('copy'); done(); } catch (e) { /* shown below */ } ta.remove(); };
    if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(text).then(done, fallback); else fallback();
  };
  el.querySelector('[data-a=again]').onclick = () => { try { localStorage.removeItem(PT_KEY); } catch (e) { /* blocked */ } location.reload(); };
  el.querySelector('[data-a=close]').onclick = () => { el.hidden = true; };
}
function ptStop() {
  PHONETEST.running = false; PT.token++;
  if (PT.st) { PT.st.cur = null; PT.st.stopped = true; PT.st.done = true; ptSave(); ptResults(); }
}
function ptStart(fresh) {
  if (fresh || !PT.st) {
    const keys = REALMS.filter((R) => !R.gone).map((R) => R.key);
    PT.st = { v: 1, keys, i: 0, res: {}, cur: null, secs: PT.secs, date: new Date(Date.now() - new Date().getTimezoneOffset() * 60000).toISOString().slice(0, 16).replace('T', ' '), device: '', setting: '', done: false };
    ptSave();
  }
  ptBanner('Phone test: starting');
  AU.init();
  startWhenReady(() => { hideSplash(); AU.startVisual(); PHONETEST.running = true; if (!PT.st.device) { PT.st.device = ptDevice(); PT.st.setting = ptSetting(); ptSave(); } ptNext(); });
}
const ptWait = (ms, tok) => new Promise((res) => setTimeout(() => res(tok === PT.token), ms));
// frame intervals from the browser's own animation clock, between start() and stop()
function ptFramesStart() { const f = PT.frames = { dts: [], last: 0, on: true, minPix: Infinity, minSize: '' }; const tick = (t) => { if (!f.on) return; if (f.last) f.dts.push(t - f.last); f.last = t; if (RW * RH < f.minPix) { f.minPix = RW * RH; f.minSize = RW + ' x ' + RH; } requestAnimationFrame(tick); }; requestAnimationFrame(tick); return f; }
async function ptNext() {
  const st = PT.st, tok = ++PT.token;
  if (!st || st.done) return;
  if (st.i >= st.keys.length) { st.done = true; st.cur = null; PHONETEST.running = false; ptSave(); ptResults(); return; }
  const k = st.keys[st.i], ri = REALMS.findIndex((R) => R.key === k), R = REALMS[ri];
  const next = () => { st.i++; st.cur = null; ptSave(); setTimeout(ptNext, 300); };
  if (!R) { st.res[k] = { status: 'failed' }; next(); return; }
  ptBanner('Phone test: scene ' + (st.i + 1) + ' of ' + st.keys.length + ' · ' + R.name);
  st.cur = { k, t: Date.now() }; ptSave(); // if the page dies from here on, the next load records it
  if (R.phoneSkip) guardRetry(R); // the test tries every scene, also one the crash guard skipped before
  PT.lost = false;
  const t0 = performance.now();
  let on = false;
  while (performance.now() - t0 < 150000) {
    if (!(await ptWait(250, tok))) return;
    if (PT.lost) { st.res[k] = { status: 'lost' }; break; }
    if (!glReady) continue;
    if (R.failed) { st.res[k] = { status: 'failed' }; break; }
    if (D.cur && D.cur.ri === ri && !D.nxt) { on = true; break; }
    if (!D.nxt && !(RP.want && RP.want.ri === ri)) goRealm(ri, 0.3, undefined, true);
  }
  if (!on) { if (!st.res[k]) st.res[k] = { status: 'timeout' }; if (PT.lost) { while (!glReady) if (!(await ptWait(500, tok))) return; } next(); return; }
  const load = +((performance.now() - t0) / 1000).toFixed(1);
  if (!(await ptWait(1500, tok))) return; // the phone governor finds its level first
  const f = ptFramesStart();
  if (!(await ptWait(PT.secs * 1000, tok))) { f.on = false; return; }
  f.on = false;
  if (PT.lost) { st.res[k] = { status: 'lost', load }; while (!glReady) if (!(await ptWait(500, tok))) return; next(); return; }
  const d = f.dts.filter((x) => x > 0), sum = d.reduce((a, b) => a + b, 0);
  st.res[k] = { status: 'ok', fps: d.length ? Math.round(1000 * d.length / sum) : 0, worst: d.length ? Math.round(Math.max(...d)) : 0, size: RW + ' x ' + RH, min: f.minSize, detail: +effectiveDetail().toFixed(2), load };
  next();
}
if (PHONETEST.on && !studioWorker) {
  canvas.addEventListener('webglcontextlost', () => { if (PHONETEST.running) PT.lost = true; });
  const old = ptLoad();
  if (old && !old.done) {
    PT.st = old;
    if (old.cur && old.cur.k) { old.res[old.cur.k] = { status: 'crash' }; old.i = Math.max(old.i, old.keys.indexOf(old.cur.k) + 1); old.cur = null; ptSave(); }
    const el = ptBox('<div class="pt-card"><h2>Phone test</h2><p>Carrying on from scene ' + (old.i + 1) + ' of ' + old.keys.length + '.'
      + (Object.values(old.res).some((r) => r.status === 'crash') ? ' The page stopped during the last scene; it is written down as "stopped the page".' : '') + '</p>'
      + '<div class="pt-btns"><button type="button" data-a="go">Carry on</button><button type="button" data-a="stop">Show results so far</button></div><p class="pt-auto">Carrying on by itself in 3 seconds.</p></div>');
    el.className = 'pt-full';
    const go = () => { clearTimeout(PT.auto); ptStart(false); };
    PT.auto = setTimeout(go, 3000);
    el.querySelector('[data-a=go]').onclick = go;
    el.querySelector('[data-a=stop]').onclick = () => { clearTimeout(PT.auto); ptStop(); };
  } else if (old && old.done) { PT.st = old; ptResults(); PT.el.querySelector('.pt-card').insertAdjacentHTML('afterbegin', '<p>The last phone test finished. Run it again for fresh numbers.</p>'); }
  else {
    const el = ptBox('<div class="pt-card"><h2>Phone test</h2><p>This plays every scene for ' + PT.secs + ' seconds to a built-in beat (no sound) and measures how smoothly each one runs on this phone. It takes about '
      + Math.max(3, Math.round(REALMS.length * (PT.secs + 6) / 60)) + ' minutes, longer the first time while scenes load. Keep the screen on and the phone still.</p>'
      + '<p>If a scene stops the page, open this same address again: the test writes that scene down and carries on with the next one.</p>'
      + '<div class="pt-btns"><button type="button" data-a="go">Start the test</button></div></div>');
    el.className = 'pt-full';
    el.querySelector('[data-a=go]').onclick = () => ptStart(true);
  }
}
