// ECH0 helpers (Claude; built 22 Nov 2026, rebuilt as a feedback machine 25 Nov 2026). Every top-level name starts
// with "ech0". rand() / pick() only. All mutable state lives on V.c.
// The tunnel is the engine's window path (fb.win): where the shader writes alpha > 0 the compose pass shows
//   hueRot(prevFrame(rot(ea) * wl * .5), .5) * .9      with wl = fragWin.xy * 2 - 1,  ea = .4 + .25 sin(TIME * .11)
// so the shader writes wl = 2 rot(-ea) T(p): the previous frame is fetched at T(p), and the whole picture nests inside
// itself once per frame. T is a mix of warp fields (zoom, star pull, vortex, ripple, kaleidoscope fold, liquid flow,
// a wandering vanishing point); each "preset" below is one mix of them plus the shapes that feed it. Sections choose
// a new preset and the fields glide into it, so the same frame machine keeps drawing new pictures.
// Full-frame mode: when the engine has the opt-in full-frame nest (FB_WIN_FULL; see ENGINE-NOTE.md of the 25 Nov pass)
// the shader writes fragWin = (T, 2 + hue turn, 1) and the whole screen feeds back, with the fade and the hue turn per
// copy computed here from the frame time. Up to three wells pull the past in; "layouts" place them. Without it the
// scene runs in the disc mode above (the tunnel inside the aperture), the version of the first 25 Nov round.

// emblem families: [lobes, profile 0 flower / 1 star / 2 polygon / 3 crown / 4 vesica, lobe depth]
const ech0Families = [[6, 0, .30], [5, 1, .42], [8, 0, .22], [4, 2, .5], [7, 1, .36], [3, 2, .5], [9, 3, .26], [6, 3, .3],
  [12, 0, .14], [5, 4, .36], [8, 4, .28], [10, 1, .28], [7, 3, .3], [5, 0, .34]];
// palettes: three hues 0..1 (line, accent, spark); -1 = follow the engine palette
const ech0Pals = [[.92, .52, .13], [.36, .80, .08], [.58, .95, .15], [.0, .47, .70], [.13, .60, .85], [.48, .03, .77],
  [.80, .33, .10], [-1, -1, -1]];
// presets: the warp field mix and what feeds it.
// [twist rad/s, star, star lobes (0 = the emblem's), swirl, ripple, fold, fold count (0 = twice the lobes), flow,
//  wander, speed, orbiters, spokes, glitter, affinity: 0 bass-heavy / 1 bright / 2 dense,
//  outside: 0 the near end of the tunnel (magnified) / 1 the tunnel turned inside out (a mirror globe)]
const ech0Presets = [
  [.55, 0, 0, 0, 0, 0, 0, 0, 0, 1, .6, 0, .5, 0, 0.8],      // 0 tunnel: the plain spiral
  [.30, .5, 0, 0, .1, 0, 0, 0, 0, 1, .3, 1, .6, 1, 0.6],    // 1 star bloom: lobes run ahead, the deep copies grow spikes
  [.45, 0, 0, 1.4, 0, 0, 0, 0, 0, .9, 1, 0, .5, 0, 1],   // 2 vortex: the centre turns faster, orbiters wind into arms
  [.22, .1, 0, 0, 0, 1, 0, 0, 0, 1, 1, .6, .7, 1, 1],     // 3 kaleido: every copy folds into a snowflake
  [.35, .12, 0, 0, .75, 0, 0, 0, 0, 1, .4, .8, .6, 1, 0.8], // 4 ripple: the depth breathes in rings
  [.25, 0, 0, .25, 0, 0, 0, 1, 0, .85, .8, .3, .8, 2, 0.5], // 5 liquid: per-pixel flow, the past melts
  [.45, 0, 0, .2, .1, 0, 0, 0, 1, 1.1, .7, .4, .5, 0, 0.3], // 6 wander: the vanishing point walks, the tunnel bends
  [.25, .5, 4, 0, 0, 0, 0, 0, 0, 1, .5, 1, .5, 2, 0.7],    // 7 square: a four-way pull
  [-.6, 0, 0, .55, 0, .8, 0, .25, 0, 1, 1, .2, .8, 2, 1], // 8 snowflake vortex
  [.30, .3, 3, 0, 0, 0, 0, .6, .6, 1, .6, .6, .6, 1, 0.4]   // 9 drift: three-way pull with a sideways current
];
// layouts of the full-frame mode: [well spread, hero scale, second well, third well, off-centre radius, persistence of a
// copy per 1/60 s]. In the disc mode only 0 and 4 are used.
const ech0Layouts = [
  [0, 1, 0, 0, 0, .8],       // 0 centre: one well, the hero round it
  [0, .8, 0, 0, .34, .8],    // 1 off-centre: the well and the hero walk to one side on the bar lines
  [.44, .6, 1, 0, 0, .79],   // 2 twin wells turning round each other (the second twists the other way)
  [.36, .48, 1, 1, 0, .78],  // 3 three wells
  [0, .52, 0, 0, 0, .7]      // 4 the ring world takes over: a small hero, short echoes
];
const ech0Keys = ['tw', 'star', 'starN', 'swirl', 'rip', 'fold', 'foldN', 'flow', 'wand', 'spd', 'orb', 'spk', 'gl', 'aff', 'inv'];

// two values in [-2, 2] in one float (11 + 12 bits); two values in [0, 1] likewise
function ech0Pack2(a, b) {
  const u = Math.round(clamp((a || 0) * 0.25 + 0.5, 0, 1) * 2047);
  return u + 0.0005 + clamp((b || 0) * 0.25 + 0.5, 0, 1) * 0.999;
}
function ech0Pack01(a, b) { return ech0Pack2(a * 4 - 2, b * 4 - 2); }
// three values in [0, 1] as bytes of one float; two values in [-2, 2] at 12 bits each
function ech0Pack3(a, b, c) {
  const q = (x) => Math.round(clamp(x || 0, 0, 1) * 255);
  return q(a) * 65536 + q(b) * 256 + q(c);
}
function ech0Pack12(a, b) {
  const q = (x) => Math.round(clamp((x || 0) * 0.25 + 0.5, 0, 1) * 4095);
  return q(a) * 4096 + q(b);
}
// is the engine's full-frame nest there?
function ech0Full() { return typeof FB_WIN_FULL !== 'undefined' && FB_WIN_FULL ? 1 : 0; }
function ech0PickLayout(c) {
  if (!c.full) { c.lay = c.lay === 0 && rand() < 0.3 ? 4 : 0; return; }
  let k = c.lay; for (let t = 0; t < 8 && k === c.lay; t++) k = Math.floor(rand() * ech0Layouts.length);
  c.lay = k;
}

// choose the next preset: a fresh one that suits what the new section sounds like, never one of the last two
function ech0PickPreset(c, F) {
  const lo = F.secLow ?? 0.33, hi = F.secHigh ?? 0.33, dn = F.secDense ?? 0.5;
  const aff = [lo, hi, dn];
  let tot = 0; const w = [];
  for (let i = 0; i < ech0Presets.length; i++) {
    const bad = i === c.pre || i === c.prePrev;
    const x = bad ? 0 : 0.35 + aff[ech0Presets[i][13]] * 1.6;
    w.push(x); tot += x;
  }
  let r = rand() * tot, k = 0;
  while (k < w.length - 1 && r >= w[k]) { r -= w[k]; k++; }
  c.prePrev = c.pre; c.pre = k;
}

function ech0Init(s) {
  const fi = Math.floor(s[0] * ech0Families.length) % ech0Families.length, fam = ech0Families[fi];
  const pi = Math.floor(s[1] * ech0Pals.length) % ech0Pals.length;
  const pre = Math.floor(s[2] * ech0Presets.length) % ech0Presets.length, P = ech0Presets[pre];
  const c = {
    fam: fi, n: fam[0], prof: fam[1], depth: fam[2], pinch: 1, swap: 1,
    pal: pi, palFrom: pi, palT: 1,
    pre, prePrev: -1, dir: s[3] < .5 ? 1 : -1, hold: 0,
    v: 1.4, rotT: s[3] * 6.283, rot: s[3] * 6.283, wrot: s[0] * 6.283, orbPh: s[1] * 6.283, orbT: s[1] * 6.283,
    wandPh: s[2] * 6.283, wandT: s[2] * 6.283, starGate: 1, foldGate: 1, starNow: P[2] || fam[0], foldNow: P[6] || 2 * fam[0],
    full: ech0Full(), lay: 0, wph: s[1] * 6.283, wphT: s[1] * 6.283, kp: 0, snV: 0, snDir: 1,
    punch: 0, hatE: 0, hs: 0, hsE: 0, mote: s[3] * 50, tb: -1, br: 0, brT: 0, gain: 2, wv: new Array(16).fill(0), kw: 1, ka: 0, lurch: 0, wind: 0
  };
  for (let i = 0; i < ech0Keys.length; i++) c['w_' + ech0Keys[i]] = P[i];
  c.lay = c.full ? Math.floor(s[3] * 4.99) % 4 : 0;
  const Lo = ech0Layouts[c.lay]; c.L = Lo.slice();
  return c;
}

// 16 points of the live waveform (first 3/4 of the engine's 256-sample trace), auto-gained and eased, so the emblem's
// big shape follows the sound without per-frame jitter; in near silence a slow breath of three sines keeps it alive
function ech0Wave(c, dt, sm) {
  const pts = new Array(16).fill(0); let ss = 0;
  if (typeof specBytes !== 'undefined' && specBytes && specBytes.length >= 448) {
    for (let k = 0; k < 16; k++) {
      let a = 0; for (let i = 0; i < 12; i++) a += specBytes[256 + k * 12 + i] - 128;
      a /= 12 * 128; pts[k] = a; ss += a * a;
    }
  }
  const rms = Math.sqrt(ss / 16);
  c.gain = ease(c.gain, Math.min(6, 0.42 / Math.max(rms, 0.05)), dt, 0.6);
  const quiet = clamp(1 - (rms - 0.01) / 0.05, 0, 1);
  const ph = c.wrot;
  for (let k = 0; k < 16; k++) {
    const u = k / 15;
    const br = 0.35 * Math.sin(u * 6.283 + ph * 1.7) + 0.2 * Math.sin(u * 12.566 - ph * 1.1);
    const tgt = clamp(pts[k] * c.gain, -1.6, 1.6) * (1 - 0.6 * quiet) + br * quiet;
    c.wv[k] = ease(c.wv[k], tgt, dt, 0.1 + 0.05 * sm);
  }
}

function ech0Frame(V, F, dt) {
  const c = V.c, TAU = 6.283185307;
  const fr = dt > 0 ? Math.min(dt, 0.1) : 1 / 60;
  const sm = clamp(F.smooth ?? 0.75, 0, 1);
  const bass = clamp(F.bassS ?? F.bass ?? 0, 0, 1.5), mid = clamp(F.midS ?? F.mid ?? 0, 0, 1.5);
  const kickS = clamp(F.kickS ?? F.kick ?? 0, 0, 1.5);
  const tens = clamp(F.tensionS ?? F.tension ?? 0, 0, 1), swell = clamp(F.swell ?? 0, 0, 1), drop = clamp(F.drop ?? 0, 0, 1);
  const imp = F.impactStrength ?? 0, conf = clamp(F.beatConf ?? F.conf ?? 0, 0, 1);
  ech0Wave(c, dt, sm);

  // a section or a real arrival: the lobes close, the emblem family swaps, they open again (0.36 s), and the tunnel
  // glides into a new preset; a strong arrival also changes the palette and lurches the tunnel forward
  const big = F.onImpact && imp >= 0.45;
  if ((F.onSection || big || F.onDrop) && c.swap >= 1 && c.hold <= 0) {
    let f = c.fam; for (let t = 0; t < 8 && f === c.fam; t++) f = Math.floor(rand() * ech0Families.length);
    c.fam = f; c.swap = 0; c.dir = -c.dir; c.hold = 2.5;
    ech0PickPreset(c, F); ech0PickLayout(c);
    if (imp >= 0.6 || F.onDrop || rand() < 0.35) {
      c.palFrom = c.pal; c.palT = 0;
      c.pal = (c.pal + 1 + Math.floor(rand() * (ech0Pals.length - 1))) % ech0Pals.length;
    }
    c.lurch = Math.max(c.lurch, 0.5 + 0.8 * Math.max(imp, F.onDrop ? 1 : 0.3));
  } else if (F.onPhrase && c.hold <= 0 && rand() < 0.5) {
    ech0PickPreset(c, F); c.hold = 2;   // a phrase line sometimes turns the tunnel into its next shape on its own
  }
  c.hold = Math.max(0, c.hold - fr);
  if (c.swap < 1) {
    c.swap = Math.min(1, c.swap + (dt > 0 ? fr / 0.36 : 0));
    if (c.swap >= 0.5) { const fm = ech0Families[c.fam]; c.n = fm[0]; c.prof = fm[1]; c.depth = fm[2]; }
  }
  c.pinch = c.swap < 1 ? Math.pow(Math.cos(Math.PI * c.swap), 2) : 1;
  if (c.palT < 1) c.palT = Math.min(1, c.palT + (dt > 0 ? fr / 1.2 : 0));

  // the preset's fields glide (about 1.2 s; faster on a big arrival so the change lands with it)
  const P = ech0Presets[c.pre], gT = c.hold > 1.6 && imp >= 0.45 ? 0.35 : 1.1 + 0.4 * sm;
  for (let i = 0; i < ech0Keys.length; i++) {
    if (i === 2 || i === 6 || i === 13) continue;
    c['w_' + ech0Keys[i]] = ease(c['w_' + ech0Keys[i]], P[i], dt, gT);
  }
  // lobe counts of the star pull and the fold cannot glide: the field fades out, the count changes, it fades back in
  const sN = P[2] || c.n, fN = P[6] || Math.min(2 * c.n, 16);
  c.starGate = ease(c.starGate, sN === c.starNow ? 1 : 0, dt, 0.18);
  if (c.starGate < 0.04) c.starNow = sN;
  c.foldGate = ease(c.foldGate, fN === c.foldNow ? 1 : 0, dt, 0.18);
  if (c.foldGate < 0.04) c.foldNow = fN;

  // the layout glides (wells slide apart or together, the hero grows or shrinks; quicker on a big arrival)
  const Lt = ech0Layouts[c.lay];
  for (let i = 0; i < 6; i++) c.L[i] = ease(c.L[i], Lt[i], dt, gT * 0.9);

  // snare: the emblem steps half a lobe round (eased), the colours step, a crossfire of chords flashes inside the
  // tunnel (shader), and the whole echo field gets a twist kick, alternating direction: the past swirls round once
  if (F.onHit) {
    c.rotT += Math.PI / c.n * (rand() < 0.5 ? 1 : -1); c.hs = (c.hs + 0.09) % 1;
    c.brT -= Math.PI / c.n;            // and every ornament ring turns half a lobe back
    c.snDir = -c.snDir; c.snV = c.snDir * (2.8 + 2.2 * clamp(F.hit ?? 0, 0, 1));
  }
  c.snV *= Math.exp(-fr / 0.13);
  c.hsE = ease(c.hsE, c.hs, dt, 0.05);
  if (c.hsE > c.hs + 0.5) c.hsE -= 1;
  c.rot = ease(c.rot, c.rotT, dt, 0.09 + 0.08 * sm);
  if (Math.abs(c.rotT) > 100) { const w = Math.floor(c.rotT / TAU) * TAU; c.rotT -= w; c.rot -= w; }

  // beats: the ornament rings and the orbiters step round (eased: a punch, not a drift), alternating direction;
  // on bars the vanishing point of the wander preset takes a step
  const tb = Math.floor(V.trav || 0);
  if (tb !== c.tb) {
    if (c.tb >= 0) {
      c.brT += (Math.PI / c.n) * 0.5;
      c.orbT += (TAU / Math.max(c.n, 3)) * 0.5 * c.dir * (0.6 + 0.6 * mid);
      if (tb % 4 === 0) c.wandT += 1.3 + rand() * 1.6;
      c.wphT += 0.22 * c.dir;              // the wells step round each other on the beat
    }
    c.tb = tb;
  }
  c.br = ease(c.br, c.brT, dt, 0.08 + 0.1 * sm);
  c.orbT += fr * c.dir * (0.25 + 0.5 * mid) * (1 - 0.6 * conf);   // with no beat the orbiters keep moving on their own
  c.orbPh = ease(c.orbPh, c.orbT, dt, 0.1 + 0.1 * sm);
  c.wandPh = ease(c.wandPh, c.wandT, dt, 0.5 + 0.3 * sm);
  c.wphT += fr * 0.12 * c.dir;
  c.wph = ease(c.wph, c.wphT, dt, 0.12 + 0.1 * sm);
  if (Math.abs(c.wphT) > 60) { const w = Math.round(c.wphT / TAU) * TAU; c.wphT -= w; c.wph -= w; }
  if (Math.abs(c.brT) > 60) { const w = Math.round(c.brT / TAU) * TAU; c.brT -= w; c.br -= w; }
  if (Math.abs(c.orbT) > 60) { const w = Math.round(c.orbT / TAU) * TAU; c.orbT -= w; c.orbPh -= w; }
  if (c.wandT > 60) { c.wandT -= TAU * 9; c.wandPh -= TAU * 9; }

  // hats: an envelope held a little longer than the engine's (light only: motes, glitter, the plate, a crinkle)
  c.hatE = Math.max(c.hatE * Math.exp(-fr / 0.11), clamp(F.hat ?? 0, 0, 1.2));

  // kick: a ring is born on the emblem and runs out through the live rings (shader), the tunnel surges
  if (F.onKick) { c.kw = 0; c.ka = clamp(0.6 + 0.6 * (F.kick ?? 0), 0.5, 1.2); }
  if (c.kw < 1) { c.kw = Math.min(1, c.kw + fr * 1.9); if (c.kw >= 1) c.ka = 0; }

  // tunnel pull in log-radius units per second: bass leans on it, the kick surges it, a build holds it back and winds
  // the twist up, the arrival releases it with a lurch
  c.lurch = Math.max(0, c.lurch - fr * 1.6);
  c.wind = ease(c.wind, tens, dt, 0.6);
  const vT = (1.25 + 2.2 * bass + 2.2 * kickS + 0.5 * swell - 0.7 * tens + 1.0 * drop + 2.5 * c.lurch) * c.w_spd;
  c.v = ease(c.v, Math.max(0.75, vT), dt, 0.06 + 0.04 * sm);
  // the motes of the outer world drift into the tunnel at its own pull (cells of log radius; wrapped far out)
  if (dt > 0) c.mote = (c.mote + fr * c.v * 1.1) % 512;
  // per-copy step. The engine copies once per frame and keeps .9 of each copy, so the step is time-based (same speed in
  // seconds) up to 60 fps; above that a pure time step would make the tunnel shallow, so it is shared: at 144 Hz the
  // tunnel runs about 1.4x faster and reaches about 0.7 as deep as at 60 (it was 2.4x faster before).
  // With the full-frame nest the engine fades and turns each copy by what this frame asks, so the step is simply
  // time-based at every frame rate.
  const hf = c.full ? 1 : fr < 1 / 60 ? Math.pow(fr * 60, -0.4) : 1;
  const lr = clamp(c.v * fr * hf, 0.004, 0.13);
  const tw = clamp((c.w_tw * c.dir * (1 + 0.6 * mid + 1.5 * c.wind) + c.snV) * fr * hf, -0.08, 0.08);
  // the punch: bass swells everything, the kick slams it (attack 50 ms, release 180 ms)
  const kRaw = clamp(F.kick ?? 0, 0, 1.2);
  c.kp = ease(c.kp, kRaw, dt, kRaw > c.kp ? 0.05 : 0.18);
  c.punch = ease(c.punch, 0.36 * bass + 0.1 * kickS, dt, 0.06);
  const punch = c.punch + 0.34 * c.kp;
  if (dt > 0) c.wrot = (c.wrot + fr * (0.12 + 0.25 * mid + 0.15 * swell)) % (TAU * 20);
  // the engine turns the nested copy by ea every frame: undo it exactly (same clock as the compose pass)
  const T = typeof TIME !== 'undefined' ? TIME % 36000 : 0;
  const ea = 0.4 + 0.25 * Math.sin(T * 0.11);
  // depth of the echo: below 60 fps the window passes less (.9^(60 dt) per frame) so it fades at the same rate in
  // seconds; bass deepens and brightens the whole stack.
  // Crossfades: the compose pass reads window coordinates from the outgoing scene while the mix is below one half and
  // from the incoming one above it; a scene without windows reports the centre there, which would show a flat patch.
  // So the window closes exactly over the half where the other scene's coordinates rule.
  const trails = (typeof E !== 'undefined' && E.trails != null) ? E.trails : 0.6;
  const uWin = 1.4 * (0.75 + 0.25 * trails);
  const want = c.full
    ? Math.pow(clamp(c.L[5] + 0.08 * clamp(bass, 0, 1), 0, 0.9), fr * 60)
    : Math.pow(0.9, Math.max(0, fr * 60 - 1)) * (0.83 + 0.13 * clamp(bass, 0, 1));
  let aScale = clamp(want / uWin, 0, 1);
  if (typeof D !== 'undefined' && D.nxt && D.cur && D.nxt.R !== D.cur.R) {
    const m = D.mix || 0, side = V === D.cur ? 0.5 - m : V === D.nxt ? m - 0.5 : 0.5;
    const f = clamp(side / 0.2, 0, 1); aScale *= f * f * (3 - 2 * f);
  }

  // palette (a strong arrival glides to a new one over 1.2 s through the hue circle)
  const pa = ech0Pals[c.palFrom], pb = ech0Pals[c.pal], ps = c.palT * c.palT * (3 - 2 * c.palT);
  const hue = (k) => {
    if (pb[k] < 0 || pa[k] < 0) return ps < 0.5 ? pa[k] : pb[k];   // -1: the engine palette
    let d = pb[k] - pa[k]; d -= Math.round(d);
    return (pa[k] + d * ps + c.hsE + 2) % 1;
  };
  // the wander preset's vanishing point (screen units), the fold's turn
  const wd = 0.085 * clamp(c.w_wand, 0, 1);
  let dx = wd * Math.cos(c.wandPh), dy = wd * Math.sin(c.wandPh * 1.37);
  if (c.full) { dx += c.L[4] * Math.cos(c.wandPh * 0.5); dy += c.L[4] * 0.55 * Math.sin(c.wandPh * 0.5); }

  V.p1 = [lr, tw, c.full ? 0.5 * fr * 60 : ea, aScale];
  V.p2 = [clamp(c.w_star, 0, .7) * c.starGate, c.starNow, clamp(c.w_swirl, 0, 1.2), c.rot];
  V.p3 = [c.n, c.depth * c.pinch, 0.05 + 0.42 * mid, clamp(c.hatE, 0, 1.2)];
  V.p4 = [punch, c.kw, c.ka, ech0Pack01(clamp(c.w_orb, 0, 1), clamp(c.w_inv, 0, 1))];
  V.p5 = [clamp(c.w_rip, 0, .8), clamp(c.w_fold, 0, 1) * c.foldGate, c.foldNow, clamp(c.w_flow, 0, 1) * Math.min(fr * 60 * hf, 1.5)];
  const m1 = new Float32Array(9), m2 = new Float32Array(9);
  const wq = (k) => k < 16 ? clamp(c.wv[k] / 3.2 + 0.5, 0, 1) : 0.5;
  for (let k = 0; k < 6; k++) m1[k] = ech0Pack3(wq(3 * k), wq(3 * k + 1), wq(3 * k + 2));
  const sp = c.full ? c.L[0] : 0, hsc = c.L[1];
  m1[6] = c.wph; m1[7] = ech0Pack3(sp / 0.6, hsc, c.full ? c.L[3] : 0); m1[8] = c.prof + 8 * c.full;
  m2[0] = hue(0); m2[1] = hue(1); m2[2] = hue(2);
  m2[3] = c.wrot; m2[4] = c.br; m2[5] = ech0Pack12(dx, dy);
  m2[6] = ech0Pack3(clamp(c.w_spk, 0, 1), clamp(c.w_gl, 0, 1), c.full ? c.L[2] : 0); m2[7] = c.orbPh; m2[8] = c.mote;
  V.m1 = m1; V.m2 = m2;
}
