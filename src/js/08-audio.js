/* ============================ audio engine ============================ */
function mulberry(a) { return () => { a |= 0; a = (a + 0x6D2B79F5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }

/* The library owns the tracks. AU.list is a view of those same objects, in playback
   order. Browsing another collection never changes the queue until someone hits play. */
const MUSIC = {
  all: [], byId: new Map(), playlists: [], key: 'all',
  album(path) { return path.split(/[\\/]/).at(-2) || 'Singles'; },
  playlist(key) { return this.playlists.find((p) => p.key === key); },
  label(key) { return key.startsWith('a:') ? key.slice(2) : this.playlist(key)?.name || 'all songs'; },
  tracks(key) {
    if (key === 'all') return this.all;
    if (key.startsWith('a:')) return this.all.filter((t) => t.album === key.slice(2));
    return (this.playlist(key)?.ids || []).map((id) => this.byId.get(id)).filter(Boolean);
  },
  // Changing order keeps the current song playing. Removing it advances within
  // the same set. An empty or deleted set releases the queue back to all songs.
  sync(key = this.key, start = null) {
    const current = AU.list[AU.idx], old = AU.idx, playing = AU.mode === 'file';
    let tracks = this.tracks(key);
    if (!tracks.length) { key = 'all'; tracks = this.all; }
    if (this.key !== key || start) { AU.bag = null; AU.hist = []; }
    else if (AU.bag || AU.hist.length) {
      const active = new Set(tracks);
      AU.hist = AU.hist.filter((t) => active.has(t));
      if (AU.bag) {
        const previous = new Set(AU.list);
        AU.bag = AU.bag.filter((t) => active.has(t)).concat(tracks.filter((t) => !previous.has(t)));
      }
    }
    this.key = key;
    AU.list = tracks;
    AU.rev++;
    AU.idx = tracks.indexOf(start || current);
    if (start && AU.idx >= 0) { AU.playIndex(AU.idx, true); return; }
    if (AU.idx < 0 && tracks.length) {
      AU.idx = old >= 0 && old < tracks.length ? old : 0;
      if (playing) { AU.playIndex(AU.idx, true); return; }
    }
    if (!tracks.length && playing) AU.stopAll();
    updateTransport();
  },
  changed() {
    this.sync();
    SAVED_MUSIC.order();
  },
  move(key, from, to) {
    const tracks = this.tracks(key);
    if (!tracks[from] || !tracks[to] || from === to) return;
    const p = this.playlist(key);
    if (p) p.ids.splice(to, 0, p.ids.splice(from, 1)[0]);
    else {
      // In an album only permute the slots belonging to that album.
      const slots = new Set(tracks);
      const order = tracks.slice();
      order.splice(to, 0, order.splice(from, 1)[0]);
      let j = 0;
      this.all = this.all.map((t) => slots.has(t) ? order[j++] : t);
    }
    this.changed();
  },
  remove(item) {
    if (!item) return;
    this.byId.delete(item.id);
    this.all = this.all.filter((t) => t !== item);
    for (const p of this.playlists) p.ids = p.ids.filter((id) => id !== item.id);
    this.sync();
    AU.releaseFile(item);
    if (AU.cur === item) AU.cur = null;
    SAVED_MUSIC.forget(item);
  }
};

/* Only on import, only when no folder is known. Read at most 64 KiB,
   skip large artwork and late metadata. Never decode audio for a tag. */
async function musicAlbumTag(file) {
  if (!/\.(mp3|aac|m4a|mp4|ogg|oga|opus|flac)$/i.test(file.name)) return '';
  try {
    const b = new Uint8Array(await file.slice(0, 65536).arrayBuffer());
    const v = new DataView(b.buffer), u32 = (i) => v.getUint32(i);
    const text = (start, end, encoding = 'utf-8') => new TextDecoder(encoding).decode(b.subarray(start, end)).split('\0')[0].trim().slice(0, 240);
    const sync = (i) => (b[i] << 21) | (b[i + 1] << 14) | (b[i + 2] << 7) | b[i + 3];
    if (text(0, 3) === 'ID3' && (b[3] === 3 || b[3] === 4)) {
      const end = Math.min(b.length, 10 + sync(6)), size = b[3] === 4 ? sync : u32;
      let i = 10;
      if (b[5] & 64) i += size(i) + (b[3] === 3 ? 4 : 0);
      while (i + 10 <= end && b[i]) {
        const n = size(i + 4), next = i + 10 + n;
        if (n <= 0 || next > end) break;
        if (u32(i) === 0x54414c42) { // TALB
          const enc = ['windows-1252', b[i + 11] === 254 ? 'utf-16be' : 'utf-16le', 'utf-16be', 'utf-8'][b[i + 10]];
          return text(i + 11, next, enc);
        }
        i = next;
      }
    } else if (text(4, 8) === 'ftyp') {
      for (let i = 4; i + 20 < b.length; i++) {
        if (b[i] !== 169 || u32(i) !== 0xa9616c62 || u32(i + 8) !== 0x64617461) continue; // ©alb / data
        const end = i + 4 + u32(i + 4);
        if (end <= b.length && end > i + 20 && end <= i - 4 + u32(i - 4)) return text(i + 20, end);
      }
    } else if (['OggS', 'fLaC'].includes(text(0, 4))) {
      for (let i = 4; i + 6 < b.length; i++) {
        if ((b[i] | 32) !== 97 || b[i + 5] !== 61 || text(i, i + 6).toUpperCase() !== 'ALBUM=') continue;
        const n = v.getUint32(i - 4, true);
        if (n > 6 && i + n <= b.length) return text(i + 6, i + n);
      }
    }
  } catch (_) { /* malformed or unavailable metadata */ }
  return '';
}

/* v2 keeps every v1 song in place. The small catalog is updated in the
   same transaction as each blob. Loading a library only reads metadata. */
const MUSIC_DB = 'hypervisualizer-music';
const SAVED_MUSIC = {
  state: 'loading', busy: 0, full: false, persisted: null, ready: null,
  _db: null, _q: Promise.resolve(), _told: false, metaError: false,
  open() {
    if (this._db) return this._db;
    this._db = new Promise((resolve, reject) => {
      const rq = indexedDB.open(MUSIC_DB, 2);
      let blocked = false;
      rq.onupgradeneeded = () => {
        const db = rq.result;
        if (!db.objectStoreNames.contains('meta')) db.createObjectStore('meta', { keyPath: 'k' });
        const catalog = db.createObjectStore('catalog', { keyPath: 'id' });
        if (!db.objectStoreNames.contains('songs')) { db.createObjectStore('songs', { keyPath: 'id' }); return; }
        const cursor = rq.transaction.objectStore('songs').openCursor();
        cursor.onsuccess = () => {
          const c = cursor.result;
          if (!c) return;
          const { id, name, size, at, blob } = c.value;
          if (blob) catalog.put({ id, name, size: size || blob.size, at, album: MUSIC.album(id), modified: blob.lastModified });
          c.continue();
        };
      };
      rq.onerror = () => reject(rq.error || new Error('open failed'));
      rq.onblocked = () => { blocked = true; reject(new Error('blocked')); };
      rq.onsuccess = () => {
        const db = rq.result;
        if (blocked) { db.close(); return; }
        db.onversionchange = () => { db.close(); this._db = null; };
        db.onclose = () => { this._db = null; };
        resolve(db);
      };
    });
    this._db.catch(() => { this._db = null; });
    return this._db;
  },
  run(stores, mode, fn) {
    return this.open().then((db) => new Promise((resolve, reject) => {
      const tx = db.transaction(stores, mode);
      let r;
      tx.oncomplete = () => resolve(r && r.result);
      tx.onabort = () => reject(tx.error || new Error('transaction failed'));
      try { r = fn(tx); } catch (e) { tx.abort(); reject(e); }
    }));
  },
  later(fn) {
    const p = this._q.then(() => this.restored).then(fn);
    this._q = p.catch(() => {});
    return p;
  },
  async restore() {
    try {
      let rows, order, playing;
      await this.run(['catalog', 'meta'], 'readonly', (tx) => {
        rows = tx.objectStore('catalog').getAll();
        order = tx.objectStore('meta').get('order');
        playing = tx.objectStore('meta').get('playing');
      });
      const saved = order.result || {}, last = playing.result || {};
      const imported = MUSIC.all, current = AU.list[AU.idx];
      const byId = new Map(rows.result.sort((a, b) => a.at - b.at).map((r) => [r.id, r]));
      const ids = new Set([...(saved.ids || []), ...byId.keys()]);
      const all = [];
      for (const id of ids) {
        const r = byId.get(id);
        if (!r) continue;
        // A drop can beat the restore. Retain the live object in that case.
        const t = MUSIC.byId.get(id) || { ...r, url: null };
        t.saved = true;
        MUSIC.byId.set(id, t);
        all.push(t);
      }
      MUSIC.all = all.concat(imported.filter((t) => !byId.has(t.id)));
      MUSIC.playlists = (saved.playlists || []).map((p) => ({ ...p, ids: p.ids.filter((id) => MUSIC.byId.has(id)) }));
      this.state = 'ok';
      MUSIC.key = imported.length ? 'all' : last.key || 'all';
      AU.list = MUSIC.tracks(MUSIC.key);
      if (!AU.list.length) { MUSIC.key = 'all'; AU.list = MUSIC.all; }
      AU.idx = AU.list.indexOf(current || MUSIC.byId.get(last.id));
      AU.rev++;
    } catch (e) {
      this.state = 'unavailable';
      console.warn('[HyperVisualizer] saved music unavailable:', e.name || e.message);
    }
    updateTransport();
  },
  askPersist() {
    const st = navigator.storage;
    if (this.persisted !== null || !st || !st.persist) return;
    this.persisted = false;
    Promise.resolve().then(() => (st.persisted ? st.persisted() : false)).then((p) => p || st.persist()).then((p) => { this.persisted = !!p; renderMusicStore(); }).catch(() => {});
  },
  updateAlbum(t) {
    return this.later(() => {
      if (!t.saved || MUSIC.byId.get(t.id) !== t) return;
      const { id, name, size, at, album, modified } = t;
      return this.run(['catalog'], 'readwrite', (tx) => tx.objectStore('catalog').put({ id, name, size, at, album, modified }));
    }).catch((e) => this.failed(e));
  },
  keep(items) {
    if (!items.length) return;
    this.busy += items.length;
    renderMusicStore();
    return this.later(async () => {
      let kept = 0, lost = 0;
      for (const t of items) {
        try {
          if (!MUSIC.byId.has(t.id) || t.saved) continue;
          const f = t.file;
          if (t.album === 'Singles') {
            const tag = await musicAlbumTag(f);
            if (tag && t.album === 'Singles') { t.album = tag; AU.rev++; }
          }
          if (MUSIC.byId.get(t.id) !== t) continue;
          if (this.state !== 'ok' || this.full) { lost++; continue; }
          const row = { id: t.id, name: t.name, size: f.size, at: t.at, album: t.album, modified: t.modified };
          await this.run(['songs', 'catalog'], 'readwrite', (tx) => {
            tx.objectStore('songs').put({ ...row, fname: f.name, type: f.type, blob: f });
            tx.objectStore('catalog').put(row);
          });
          t.saved = true;
          kept++;
          if (t !== AU.cur) t.file = null;
        } catch (e) {
          lost++;
          if (e.name === 'QuotaExceededError' || /quota|space|full/i.test(e.message)) this.full = true;
          else console.warn('[HyperVisualizer] could not keep ' + t.name, e.name);
        } finally { this.busy--; }
      }
      if (kept) { await this.writeOrder(); this.askPersist(); }
      if (lost && !this._told) {
        this._told = true;
        toast(this.state !== 'ok' ? 'Storage blocked. Songs play for this visit only.'
          : (this.full ? 'Storage full. ' : '') + lost + (lost === 1 ? ' song plays' : ' songs play') + ' for this visit only.', 6000);
      }
      renderQueue();
    });
  },
  failed(e) {
    this.metaError = true;
    console.warn('[HyperVisualizer] music changes could not be saved', e.name);
    renderMusicStore();
  },
  playing(tx) {
    tx.objectStore('meta').put({ k: 'playing', key: MUSIC.key, id: AU.list[AU.idx]?.id });
  },
  remember() {
    return this.later(() => this.state === 'ok' && this.run(['meta'], 'readwrite', (tx) => this.playing(tx)))
      .catch((e) => this.failed(e));
  },
  writeOrder() {
    if (this.state !== 'ok') return Promise.resolve();
    const ids = MUSIC.all.filter((t) => t.saved).map((t) => t.id);
    return this.run(['meta'], 'readwrite', (tx) => {
      tx.objectStore('meta').put({ k: 'order', ids, playlists: MUSIC.playlists });
      this.playing(tx);
    }).catch((e) => this.failed(e));
  },
  order() { return this.later(() => this.writeOrder()); },
  forget(item) {
    this.full = this._told = false;
    return this.later(async () => {
      if (item.saved) await this.run(['songs', 'catalog'], 'readwrite', (tx) => {
        for (const store of ['songs', 'catalog']) tx.objectStore(store).delete(item.id);
      });
      await this.writeOrder();
    }).catch((e) => this.failed(e));
  },
  forgetAll() {
    this.full = this._told = false;
    return this.later(async () => {
      if (this.state !== 'ok') return;
      await this.run(['songs', 'catalog', 'meta'], 'readwrite', (tx) => {
        for (const store of ['songs', 'catalog', 'meta']) tx.objectStore(store).clear();
      });
      await this.writeOrder();
    }).catch((e) => this.failed(e));
  },
  bytes() { return MUSIC.all.reduce((n, t) => n + (t.saved ? t.size : 0), 0); },
  // Studio sees the entire library, including songs available only for this visit.
  list() { return Promise.resolve(this.ready).then(() => MUSIC.all.map(({ id, name, size }) => ({ id, name, size }))); },
  file(id) {
    return Promise.resolve(this.ready).then(() => {
      const t = MUSIC.byId.get(id);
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
  const el = document.getElementById('plStore'); if (!el || !$('#library').open) return;
  const n = MUSIC.all.length, kept = MUSIC.all.filter((t) => t.saved).length, loose = n - kept - SAVED_MUSIC.busy, S_ = SAVED_MUSIC;
  let text = '', warn = false;
  if (S_.state === 'loading') text = 'Loading your saved music...';
  else if (S_.state === 'unavailable') { text = 'Storage blocked. Songs and playlists last for this visit only.'; warn = true; }
  else if (!n) text = 'Songs you add stay here for next time.';
  else {
    text = (S_.busy ? 'Saving ' + S_.busy + (S_.busy > 1 ? ' songs' : ' song') + ' for next time... ' : '')
      + (kept ? kept + ' saved here · ' + fmtBytes(S_.bytes()) : '');
    if (loose > 0) { text += ' ' + (S_.full ? 'Storage is full. ' : '') + loose + (loose > 1 ? ' songs play' : ' song plays') + ' for this visit only.'; warn = true; }
  }
  if (S_.metaError) { text += ' Library changes could not be saved.'; warn = true; }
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

