/* ============================ audio engine ============================ */
function mulberry(a) { return () => { a |= 0; a = (a + 0x6D2B79F5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }

/* ============================ saved music ============================
   The songs the person adds (Files, a folder, drag and drop, "my music" on the enter screen) are kept in this browser,
   so the next visit opens with the same list in the same order. AU.list (09-music-cues.js) stays the one music list;
   this mirrors it. IndexedDB 'hypervisualizer-music': store 'songs' holds one row per song { id, name, fname, type,
   size, at, blob } and is never rewritten; store 'meta' holds { k: 'order', ids } (the saved songs in list order).
   Every access is guarded: when storage is blocked or full the songs still play for this visit, and the Music panel
   says plainly that they could not be kept.
   For the Recording Studio: SAVED_MUSIC.list() -> Promise of [{ id, name, size }] (the music list, in his order) and
   SAVED_MUSIC.file(id) -> Promise of a File. */
const MUSIC_DB = 'hypervisualizer-music';
const SAVED_MUSIC = {
  state: 'loading', // 'loading' | 'ok' | 'unavailable'
  busy: 0, // songs being written right now
  full: false, // the browser refused a song for lack of space during this visit
  persisted: null, // the browser's answer to "keep this storage" (true, false, or null when it cannot be asked)
  ready: null, // resolves once the saved songs are in AU.list (or storage is known to be unavailable)
  _db: null, _q: Promise.resolve(), _told: false,
  open() {
    if (this._db) return this._db;
    this._db = new Promise((resolve, reject) => {
      let rq; try { rq = indexedDB.open(MUSIC_DB, 1); } catch (e) { reject(e); return; }
      rq.onupgradeneeded = () => { const db = rq.result; ['songs', 'meta'].forEach((n, i) => { if (!db.objectStoreNames.contains(n)) db.createObjectStore(n, { keyPath: i ? 'k' : 'id' }); }); };
      rq.onerror = () => reject(rq.error || new Error('open failed')); rq.onblocked = () => reject(new Error('blocked'));
      rq.onsuccess = () => { const db = rq.result; db.onversionchange = () => { db.close(); this._db = null; }; db.onclose = () => { this._db = null; }; resolve(db); };
    });
    this._db.catch(() => { this._db = null; });
    return this._db;
  },
  run(stores, mode, fn) { // one transaction; resolves with fn's request result when it has committed
    return this.open().then((db) => new Promise((resolve, reject) => {
      let tx, r;
      try { tx = db.transaction(stores, mode); r = fn(tx); } catch (e) { reject(e); return; }
      tx.oncomplete = () => resolve(r && r.result);
      tx.onerror = tx.onabort = () => reject(tx.error || (r && r.error) || new Error('transaction failed'));
    }));
  },
  later(fn) { const p = this._q.then(() => this.ready).then(fn); this._q = p.catch(() => {}); return p; }, // writes run one at a time, after the restore
  restore() {
    if (typeof indexedDB === 'undefined' || !indexedDB) { this.state = 'unavailable'; return Promise.resolve(); }
    let rows = [], order = null;
    return this.run(['songs', 'meta'], 'readonly', (tx) => {
      const a = tx.objectStore('songs').getAll(), b = tx.objectStore('meta').get('order');
      a.onsuccess = () => { rows = a.result || []; }; b.onsuccess = () => { order = b.result; };
      return null;
    }).then(() => {
      this.state = 'ok';
      const byId = new Map(rows.map((r) => [r.id, r])), ids = (order && Array.isArray(order.ids) ? order.ids : []).filter((id) => byId.has(id));
      rows.slice().sort((x, y) => (x.at || 0) - (y.at || 0)).forEach((r) => { if (!ids.includes(r.id)) ids.push(r.id); }); // a song whose order write was lost still comes back, at the end
      const have = new Set(AU.list.map((t) => t.id)), items = [];
      for (const id of ids) {
        const r = byId.get(id); if (!r || !r.blob || have.has(id)) continue;
        const file = r.blob instanceof File ? r.blob : new File([r.blob], r.fname || r.name || 'song', { type: r.type || r.blob.type || '' });
        items.push({ id, name: r.name || file.name.replace(/\.[^.]+$/, ''), url: null, file, saved: true });
      }
      if (items.length) { AU.list.unshift(...items); if (AU.idx >= 0) AU.idx += items.length; AU.rev++; }
    }).catch((e) => { this.state = 'unavailable'; console.warn('[HyperVisualizer] saved music unavailable:', e && (e.name || e.message)); })
      .then(() => { if (typeof updateTransport === 'function') updateTransport(); });
  },
  askPersist() {
    const st = navigator.storage;
    if (this.persisted !== null || !st || !st.persist) return;
    this.persisted = false;
    Promise.resolve().then(() => (st.persisted ? st.persisted() : false)).then((p) => p || st.persist()).then((p) => { this.persisted = !!p; renderMusicStore(); }).catch(() => {});
  },
  keep(items) { // new songs in AU.list: write each in its own transaction, so a full disk keeps the ones that fitted
    items = items.filter((t) => t && t.file && !t.saved); if (!items.length) return Promise.resolve();
    this.busy += items.length; renderMusicStore();
    return this.later(async () => {
      let kept = 0, lost = 0;
      for (const t of items) {
        if (this.state !== 'ok' || this.full || !AU.list.includes(t)) { lost += AU.list.includes(t) ? 1 : 0; this.busy--; continue; }
        try {
          const f = t.file;
          await this.run(['songs'], 'readwrite', (tx) => tx.objectStore('songs').put({ id: t.id, name: t.name, fname: f.name, type: f.type, size: f.size, at: Date.now(), blob: f }));
          if (AU.list.includes(t)) { t.saved = true; kept++; } else await this.run(['songs'], 'readwrite', (tx) => tx.objectStore('songs').delete(t.id)); // removed while it was being written
        } catch (e) {
          lost++;
          if (e && (e.name === 'QuotaExceededError' || /quota|space|full/i.test(String(e.message)))) this.full = true;
          else console.warn('[HyperVisualizer] could not keep ' + t.name + ':', e && (e.name || e.message));
        }
        this.busy--;
      }
      if (kept) { await this.writeOrder(); this.askPersist(); }
      if (lost && !this._told) {
        this._told = true;
        toast(this.state !== 'ok' ? 'This browser is not letting the page keep songs, so they play for this visit only.'
          : this.full ? 'Browser storage is full, so ' + (lost > 1 ? lost + ' songs' : 'a song') + ' could not be kept for next time. ' + (lost > 1 ? 'They still play' : 'It still plays') + ' now.'
          : (lost > 1 ? lost + ' songs' : 'A song') + ' could not be kept for next time. ' + (lost > 1 ? 'They still play' : 'It still plays') + ' now.', 6000);
      }
      renderMusicStore();
    }).catch(() => { this.busy = 0; renderMusicStore(); });
  },
  writeOrder() {
    if (this.state !== 'ok') return Promise.resolve();
    const ids = AU.list.filter((t) => t.saved).map((t) => t.id);
    return this.run(['meta'], 'readwrite', (tx) => tx.objectStore('meta').put({ k: 'order', ids })).catch((e) => console.warn('[HyperVisualizer] could not save the music order:', e && (e.name || e.message)));
  },
  order() { return this.later(() => this.writeOrder()); },
  forget(item) {
    if (!item || !item.saved) return Promise.resolve();
    item.saved = false; renderMusicStore();
    return this.later(() => this.run(['songs'], 'readwrite', (tx) => tx.objectStore('songs').delete(item.id)).then(() => this.writeOrder()))
      .catch((e) => console.warn('[HyperVisualizer] could not forget ' + item.name + ':', e && (e.name || e.message)));
  },
  forgetAll() {
    this.full = false; this._told = false;
    return this.later(() => this.state === 'ok' && this.run(['songs', 'meta'], 'readwrite', (tx) => { tx.objectStore('songs').clear(); tx.objectStore('meta').clear(); return null; }))
      .catch((e) => console.warn('[HyperVisualizer] could not clear the saved music:', e && (e.name || e.message))).then(renderMusicStore);
  },
  bytes() { return AU.list.reduce((n, t) => n + (t.saved && t.file ? t.file.size : 0), 0); },
  // the Recording Studio's view: the music list in his order (saved songs, and any that play for this visit only)
  list() { return Promise.resolve(this.ready).then(() => AU.list.map((t) => ({ id: t.id, name: t.name, size: t.file ? t.file.size : 0 }))); },
  file(id) {
    return Promise.resolve(this.ready).then(() => {
      const t = AU.list.find((x) => x.id === id);
      if (t && t.file) return t.file;
      return this.run(['songs'], 'readonly', (tx) => tx.objectStore('songs').get(id)).then((r) => {
        if (!r || !r.blob) throw new Error('No saved song with id ' + id);
        return r.blob instanceof File ? r.blob : new File([r.blob], r.fname || r.name || 'song', { type: r.type || '' });
      });
    });
  }
};
window.SAVED_MUSIC = SAVED_MUSIC;
function fmtBytes(n) { return n >= 1e9 ? (n / 1e9).toFixed(1) + ' GB' : n >= 1e6 ? (n / 1e6).toFixed(n >= 1e8 ? 0 : 1) + ' MB' : Math.max(1, Math.round(n / 1e3)) + ' kB'; }
// The line under the music list: how many songs are kept and how much space they take, or plainly why they are not.
function renderMusicStore() {
  const el = document.getElementById('plStore'); if (!el) return;
  const n = AU.list.length, kept = AU.list.filter((t) => t.saved).length, loose = n - kept - SAVED_MUSIC.busy, S_ = SAVED_MUSIC;
  let text = '', warn = false;
  if (S_.state === 'loading') text = 'Loading your saved music...';
  else if (S_.state === 'unavailable') { text = n ? 'This browser is not letting the page keep songs, so these play for this visit only.' : ''; warn = !!n; }
  else if (!n) text = 'Songs you add stay here for next time.';
  else {
    text = (S_.busy ? 'Saving ' + S_.busy + (S_.busy > 1 ? ' songs' : ' song') + ' for next time... ' : '')
      + (kept ? 'Kept in this browser: ' + kept + (kept > 1 ? ' songs, ' : ' song, ') + fmtBytes(S_.bytes()) + '.' : '');
    if (loose > 0) { text += ' ' + (S_.full ? 'Storage is full: ' : '') + loose + (loose > 1 ? ' songs play' : ' song plays') + ' for this visit only.'; warn = true; }
  }
  el.textContent = text.trim(); el.hidden = !el.textContent; el.classList.toggle('warn', warn);
  el.title = S_.state === 'ok' && kept ? (S_.persisted ? 'The browser has agreed to keep them.' : 'The browser keeps them unless you clear its site data or the disk runs very low.') : '';
}

/* A song bundled into the page: none today. To ship one later (only music the owner made or holds the rights to), set
   BUNDLED_SONG = { name: 'Title', type: 'audio/mpeg', data: '<the file as base64>' }. With no saved music, "enter" then
   plays it; it joins the list for that visit and is not copied into the browser's storage. */
const BUNDLED_SONG = null;
function bundledSong() {
  const b = BUNDLED_SONG; if (!b || !b.data) return null;
  try { const s = atob(b.data), u = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) u[i] = s.charCodeAt(i); return new File([u], b.name || 'Song', { type: b.type || 'audio/mpeg' }); }
  catch (e) { console.warn('[HyperVisualizer] the bundled song could not be read:', e); return null; }
}

/* Plays a decoded AudioBuffer with the same surface as an <audio> element (paused, currentTime, duration, play, pause).
   Used when the page's sandbox refuses to stream blob: media into an <audio> element. */
function makeBufferPlayer(ctx, dests, onEnded) {
  let buf = null, src = null, startedAt = 0, offset = 0, playing = false;
  const stopSrc = () => { if (src) { src.onended = null; try { src.stop(); } catch (e) { /* not started */ } src.disconnect(); src = null; } };
  return {
    load(b) { stopSrc(); buf = b; offset = 0; playing = false; },
    get paused() { return !playing; },
    get duration() { return buf ? buf.duration : NaN; },
    get currentTime() { return playing ? Math.min(ctx.currentTime - startedAt, buf.duration) : offset; },
    set currentTime(t) { const was = playing; stopSrc(); playing = false; offset = clamp(t, 0, buf ? buf.duration : 0); if (was) this.play(); },
    play() {
      if (!buf || playing) return Promise.resolve();
      src = ctx.createBufferSource(); src.buffer = buf; dests.forEach((d) => src.connect(d));
      src.onended = () => { if (playing) { playing = false; offset = 0; onEnded(); } };
      startedAt = ctx.currentTime - offset; src.start(0, offset); playing = true; updateTransport();
      return Promise.resolve();
    },
    pause() { if (!playing) return; offset = ctx.currentTime - startedAt; playing = false; stopSrc(); updateTransport(); },
    stop() { stopSrc(); playing = false; offset = 0; }
  };
}

/* Silent mode (no sound at all; what "enter" opens when there is no music yet, and the phone fallback when sound is
   blocked). Fake AnalyserNodes (same surface the offline renderer's fakeAnalyser uses) whose spectra
   are synthesised from a 140 BPM pattern: kick, offbeat bass, clap on 2 and 4, hats, a lead, then every 32 bars an
   8-bar breakdown (pad and a rising sweep, no kick) and a drop. Precomputed per-bin band shapes keep it cheap. */
function makeSynthAnalyser(N, sr, t0) {
  const bins = N / 2, hz = sr / N, lf = new Float32Array(bins);
  for (let i = 0; i < bins; i++) lf[i] = Math.log2(Math.max(i, 0.5) * hz);
  const band = (c, w) => { const a = new Float32Array(bins), l = Math.log2(c); for (let i = 0; i < bins; i++) { const d = (lf[i] - l) / w; a[i] = Math.exp(-d * d); } return a; };
  const KICK = band(55, 0.75), BASS = band(110, 0.6), CLAP = band(1800, 0.9), HAT = band(10000, 0.55), LEAD = band(900, 1.0), PAD = band(450, 1.3);
  const state = () => {
    const t = Math.max(0, nowS() - t0), beat = t * 140 / 60, cyc = (beat / 4) % 32, brk = cyc >= 24, ph = beat % 1, q = (beat * 4) % 1, n16 = Math.floor(beat * 4) % 4;
    return { t, brk, rise: brk ? (cyc - 24) / 8 : 0, kick: brk ? 0 : Math.exp(-ph * 9), bass: brk || n16 === 0 ? 0 : Math.exp(-q * 5),
      clap: !brk && Math.floor(beat) % 2 === 1 ? Math.exp(-ph * 14) : 0, hat: Math.exp(-((beat * 2) % 1) * 16) * (brk ? 0.4 : 1) + 0.4 * Math.exp(-q * 22),
      lead: brk ? 0 : (0.5 + 0.5 * Math.sin(t * 1.7)) * Math.exp(-q * 4) };
  };
  return {
    fftSize: N, frequencyBinCount: bins,
    getFloatFrequencyData(out) {
      const e = state(), k = 0.6 * e.kick * e.kick, b = 0.08 * e.bass, c = 0.03 * e.clap, h = 0.005 * e.hat, l = 0.008 * e.lead, pd = e.brk ? 0.012 : 0.002;
      const sweep = e.brk ? Math.log2(300 * Math.pow(8000 / 300, e.rise)) : 0, sw = 0.02 * e.rise * e.rise;
      for (let i = 0; i < Math.min(bins, out.length); i++) {
        let p = 2e-8 + k * KICK[i] + b * BASS[i] + c * CLAP[i] + h * HAT[i] + l * LEAD[i] + pd * PAD[i];
        if (sw > 0) { const d = (lf[i] - sweep) / 0.35; p += sw * Math.exp(-d * d); }
        out[i] = 10 * Math.log10(p);
      }
    },
    getFloatTimeDomainData(out) {
      const e = state();
      for (let i = 0; i < out.length; i++) { const s = e.t + i / sr; out[i] = 0.6 * e.kick * Math.sin(6.2832 * 52 * s) + 0.15 * (e.brk ? 1 : e.bass) * Math.sin(6.2832 * 110 * s); }
    }
  };
}

class Onset {
  constructor(n, minGap) { this.h = new Float32Array(n); this.i = 0; this.minGap = minGap; this.last = -9; this.filled = 0; }
  push(x, now, k, floor) {
    const h = this.h, n = h.length;
    let m = 0; for (let i = 0; i < n; i++) m += h[i]; m /= n;
    let v = 0; for (let i = 0; i < n; i++) { const d = h[i] - m; v += d * d; }
    const thr = m + k * Math.sqrt(v / n) + floor;
    h[this.i] = x; this.i = (this.i + 1) % n; if (this.filled < n) this.filled++;
    if (this.filled > 8 && x > thr && now - this.last > this.minGap) { this.prevLast = this.last; this.last = now; return clamp((x - thr) / (thr + 1e-3), 0, 1); }
    return -1;
  }
  reject() { this.last = this.prevLast; } // a vetoed onset must not start the refractory window
}

/* FA = what the analyser hears right now; F = what the visuals show, delayed by the output latency so pulses
   land when the sound leaves the speakers (matters a lot on Bluetooth). */
const mkFeatures = () => ({
  sub: 0, bass: 0, mid: 0, high: 0, level: 0, kick: 0, hit: 0, hat: 0, subN: 0, bassN: 0, midN: 0, highN: 0, levelN: 0,
  beat: 0, bar: 0, beatClock: 0, barIndex: 0, bpm: 0, conf: 0, drop: 0, build: 0,
  onKick: false, onHit: false, onDrop: false, onBar: false, silent: true, idle: 1, breakdown: 0, cent: 0.45,
  // v22 music structure cues (see CUE): continuous values, then the ones that follow delivered events
  energy: 0, energyTrend: 0, swell: 0, swellDir: 0, tension: 0, novelty: 0, bright: 0.5, sustain: 0, secLow: 0.33, secMid: 0.33, secHigh: 0.33, secDense: 0, secBright: 0.5, secEnergy: 0,
  beatConf: 0, tempo: 0, meter: 4, downConf: 0, barPhase: 0, pulse: 0, barBeat: 0, phrasePos: 0,
  impact: 0, impactStrength: 0, note: 0, notePos: 0.5, section: 0, sectionAge: 0, sectionSeed: 0, onSection: false, onImpact: false, onDownbeat: false, onPhrase: false, onNote: false
});
const FA = mkFeatures(), F = mkFeatures();
const FKEYS = ['sub', 'bass', 'mid', 'high', 'level', 'subN', 'bassN', 'midN', 'highN', 'levelN', 'kick', 'hit', 'hat', 'beat', 'bar', 'beatClock', 'barIndex', 'bpm', 'conf', 'drop', 'build', 'silent', 'idle', 'breakdown', 'cent'];
FKEYS.push('energy', 'energyTrend', 'swell', 'swellDir', 'tension', 'novelty', 'bright', 'sustain', 'secLow', 'secMid', 'secHigh', 'secDense', 'secBright', 'secEnergy', 'beatConf', 'tempo', 'meter', 'downConf', 'barPhase', 'pulse', 'barBeat', 'phrasePos'); // v22
const FEV = ['onKick', 'onHit', 'onDrop', 'onBar'];
const FHIST = [];
const DROP_EVENTS = [];
const LOOK = 0.18;
// Delayed spectrum: analysis runs LOOK ahead of what is heard, so spectrum-driven light used to brighten before each kick.
const SPEC_RING = { buf: Array.from({ length: 64 }, () => ({ t: -1e9, b: new Uint8Array(NB * 2) })), head: 0 };
function specDelay(now, audible) {
  const R = SPEC_RING, w = R.buf[R.head]; w.t = now; w.b.set(specBytes); R.head = (R.head + 1) % R.buf.length;
  if (now - audible < 1e-3) return;
  let best = null;
  for (const e of R.buf) if (e.t <= audible + 1e-4 && (!best || e.t > best.t)) best = e;
  if (best) specBytes.set(best.b);
}
function syncVisualFeatures() {
  const now=nowS(),L=AU.latency(),audible=now-L,snap={t:now};
  // the spectrum is analysed ahead of the speakers too: show the snapshot that is audible now, like the features
  specDelay(now,audible);
  for(const k of FKEYS)snap[k]=FA[k];
  for(const k of FEV)snap[k]=FA[k];
  snap.onDrop=false; // drops travel in their own event queue; continuous samples keep their capture times
  FHIST.push(snap);
  const ev={onKick:false,onHit:false,onDrop:false,onBar:false};let last=null;
  while(FHIST.length&&FHIST[0].t<=audible+1e-4){last=FHIST.shift();for(const k of FEV)ev[k]=ev[k]||last[k];}
  if(last)for(const k of FKEYS)F[k]=last[k];
  while(DROP_EVENTS.length&&DROP_EVENTS[0].t<=audible+1e-4){
    const event=DROP_EVENTS.shift();ev.onDrop=ev.onBar=true;
    // An event can fall between held feature samples. Publish its anchor, never a future clock value.
    F.beatClock=event.anchor;F.beat=F.bar=0;F.barIndex=event.index;
    F.drop=F.kick=1;F.build=0;
  }
  Object.assign(F,ev);
  cueDeliver(audible); // v22: section / impact / downbeat / phrase / note events and what follows them
  AU.visualClockHigh=Math.max(AU.visualClockHigh||0,F.beatClock);
  if(FHIST.length>240)FHIST.splice(0,FHIST.length-240);
}

