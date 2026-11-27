// OPTIK (v4 — 25 Nov 2026): sixteen living liquid-neon op-art illusions on deep obsidian velvet, morphing along seven
// travelling fronts on musical arrivals with organic full-body musical dancing (zero gimmicky camera or step jerks).
// 0 CURRENT, 1 VEGA, 2 VORTEX, 3 MOIRE, 4 NEST, 5 TUNNEL, 6 QUASI, 7 HYPER, 8 FRET, 9 CAUSTIC, 10 ZEBRA, 11 BLOCKS,
// 12 DOTS, 13 SPIRAL, 14 CHEVRON, 15 WARP. Floating asymmetric optical portals frame contrasting harmonic realities.
const optikNM = 16, optikNP = 12;   // motifs, curated neon ink sets
const optikNV = [8, 8, 8, 8, 6, 12, 8, 8, 16, 16, 16, 8, 16, 16, 16, 16];   // variants per motif (decoded in shader)
const optikFluid = [0, 2, 3, 6, 9, 10, 13, 14];  // signature fluid / caustic / hypnotic contour motifs
const optikStruct = new Set([5, 7, 8, 11]);      // architectural / labyrinthine motifs (avoid back-to-back)
// asymmetric portals: mode 1..5 (swirl, inverted, macro lens, micro jewel, dial) + 6 x shape 0..5 + 36 x spacing 0..2
function optikWin() {
  if (rand() < .28) return 0;
  const md = 1 + Math.floor(rand() * 5), sh = Math.floor(rand() * 6), pd = Math.floor(rand() * 3);
  return md + 6 * sh + 36 * pd;
}
function optikPickOther(n, cur) { let v; do { v = Math.floor(rand() * n); } while (v === cur && n > 1); return v; }
// shuffle bag containing all 16 motifs once (with gentle weighting toward fluid/caustic motifs) avoiding back-to-back grids
function optikNextMotif(c) {
  for (let k = 0; k < 6; k++) {
    if (!c.bag || !c.bag.length) {
      c.bag = [];
      for (let i = 0; i < optikNM; i++) c.bag.push(i);
      for (let j = 0; j < 3; j++) c.bag.push(optikFluid[Math.floor(rand() * optikFluid.length)]);
      for (let i = c.bag.length - 1; i > 0; i--) {
        const r = Math.floor(rand() * (i + 1)), tmp = c.bag[i]; c.bag[i] = c.bag[r]; c.bag[r] = tmp;
      }
    }
    const m = c.bag.pop();
    if (m === c.m) continue;
    if (optikStruct.has(c.m) && optikStruct.has(m) && k < 4 && c.bag.length > 0) { c.bag.unshift(m); continue; }
    return m;
  }
  return (c.m + 1) % optikNM;
}
// ink sets come from a shuffle bag of their own so every curated neon pairing gets its turn
function optikNextPal(c) {
  for (let k = 0; k < 3; k++) {
    if (!c.pbag || !c.pbag.length) { c.pbag = []; for (let i = 0; i < optikNP; i++) c.pbag.splice(Math.floor(rand() * (c.pbag.length + 1)), 0, i); }
    const p = c.pbag.pop(); if (p !== c.p) return p;
  }
  return (c.p + 1) % optikNP;
}
function optikCode(m, v, p, w) { return m + 16 * v + 256 * p + 4096 * (w || 0); }
function optikInit(s) {
  const m = Math.floor(s[0] * optikNM) % optikNM, v = Math.floor(s[2] * optikNV[m]) % optikNV[m], p = Math.floor(s[1] * optikNP) % optikNP;
  const a = s[3] * Math.PI * 2, cr = (s[2] - .5) * .35, w = s[1] > .28 ? 1 + Math.floor(s[3] * 107) % 107 : 0;
  return {
    m, v, p, w, A: optikCode(m, v, p, w), B: optikCode(m, v, p, w), nm: m, nv: v, np: p, nw: w, pr: -1, spd: 1, st: 0, fa: 0,
    spin: s[0] * 6, spDir: s[2] > .5 ? 1 : -1,
    lt: null, b: [.3, .3, .3, .3, .3, .3, .3, .3], bV: [.3, .3, .3, .3, .3, .3, .3, .3],
    W: .25, WV: .25, hi: .25, hiV: .25,
    flow: Math.floor(s[1] * 10) * 20, sw: 0, swV: 0, swDir: s[2] > .5 ? 1 : -1,
    sn: 0, snV: 0, snWave: 3, lastSn: -9, t: 0,
    rings: [[9, 0], [9, 0], [9, 0]], hat: 0, imp: 0, ten: 0, tenV: 0, sa: s[0] * 6.28,
    drift: s[2] * 25, irid: s[1] * 3, eng: .32, engV: .32, spark: 0, seedPh: s[0] * 6.28 + s[3] * 3.14,
    cam: [s[3] * 40 - 20, s[0] * 40 - 20], ca: a, cr, crV: cr, caO: 0, caT: 0, crO: 0, crOV: 0, crT: 0, since: 0, gap: 0, bag: null, pbag: null
  };
}
function optikFrame(V, F, dt) {
  const c = V.c, BL = BANDS.lv || [], BO = BANDS.on || [], TAU = Math.PI * 2;
  const c1 = x => clamp(Number.isFinite(x) ? x : 0, 0, 1);
  const dz = clamp(Number(S.dose ?? 1), 0, 2) || 0;
  if (c.lt === null) c.lt = V.trav || 0;
  const dT = clamp(((V.trav || 0) - c.lt) || 0, 0, 1); c.lt = V.trav || 0;
  c.t += dt;
  const beatS = F.bpm > 0 && F.conf > .3 ? 60 / F.bpm : .47;
  // all geometric motion flows through a velvety two-pole low-pass scaled by Motion Smoothness (zero twitch/jerks)
  const msm = clamp(Number(S.motionSmooth) || 0, 0, 1), sr = 1.25 - .55 * msm;
  const ex = r => 1 - Math.exp(-dt * r * sr);
  const lp2 = (k, t, ra, rr) => { const kv = k + 'V', a = ex(t > c[kv] ? ra : rr); c[kv] += (t - c[kv]) * a; c[k] += (c[kv] - c[k]) * a; };
  for (let i = 0; i < 8; i++) { const t = c1(BL[i]), a = ex(t > c.bV[i] ? 11 : 3.2); c.bV[i] += (t - c.bV[i]) * a; c.b[i] += (c.bV[i] - c.b[i]) * a; }
  // sub / bass: smoothly breathes 3D bulge height, asymmetric vortex magnification, ribbon thickness & velvet glow
  const subRaw = c1(.34 * c1(F.bassS ?? F.bass) + .26 * c1(F.subS ?? F.sub) + .22 * c1(BL[0]) + .22 * c1(BL[1]));
  lp2('W', subRaw * Math.min(1.35, dz), 7.5, 2.4);
  // mids / melody: drives silky liquid-ribbon current velocity, counter-rotating vortex curl & gliding 3-ink waves
  const mid = c1(.45 * c1(F.midS ?? F.mid) + .35 * (c.b[2] + c.b[3]));
  const note = c1(F.noteS ?? F.note);
  // highs: awakens glistening satin-silk harmonic veins, luminous obsidian hairlines & crystalline specular flutes
  const hiRaw = c1(.46 * c1(F.high) + .24 * (c.b[4] + c.b[5]) + .28 * (c.b[6] + c.b[7]) + .25 * (c1(BO[4]) + c1(BO[5])));
  lp2('hi', hiRaw * Math.min(1.3, dz), 9.5, 3.2);
  lp2('eng', c1(.36 * c.W + .38 * mid + .26 * c.hi), 4.5, 2.0);
  // always-alive baseline liquid flow + organic breathing phase (eliminates cheap stillness even in quiet intros)
  c.flow += dT * (.32 + 1.45 * mid + .45 * note) + dt * (.16 + .28 * mid);
  if (c.flow > 200) c.flow -= 200;
  c.drift += dt * (.44 + .52 * c.eng) + dT * (.10 + .16 * mid);
  if (c.drift > TAU * 100) c.drift -= TAU * 100;
  // vortex swirl reverses gracefully on musical phrases & sections with smooth elastic tide (zero abrupt bar snaps)
  const bar = F.onBar || F.onSceneBar;
  if (F.onPhrase || F.onSection) c.swDir = -c.swDir;
  const swTarget = c.swDir * (.22 + 1.25 * mid + .35 * note) * Math.min(1.25, dz) + .18 * Math.sin(c.t * .31 + c.seedPh);
  lp2('sw', swTarget, 3.4, 2.4);
  // snare: sumptuous liquid-prism sheen wave & elastic Fresnel contour bloom (zero violent sideways jump or jitter!)
  const snRaw = c1(F.hit);
  if (F.onHit && c.t - c.lastSn > .20) {
    c.lastSn = c.t;
    c.snWave = -1.35;
    c.snV = Math.max(c.snV, (.82 + .28 * snRaw) * Math.min(1.25, dz));
  }
  lp2('sn', snRaw * Math.min(1.25, dz), 10.0, 2.4);
  c.snWave = Math.min(c.snWave + dt * (2.6 + 1.4 * c.eng), 3.0);
  // portal dials turn smoothly with travel and gentle baseline life, reversing gracefully on sections
  if (F.onSection) c.spDir = -c.spDir;
  c.spin += (dT * (.16 + .52 * mid) + dt * .08) * c.spDir;
  if (Math.abs(c.spin) > 100) c.spin -= Math.sign(c.spin) * 20 * Math.PI;
  // kick: lush wide chromatic optical pressure swells gliding outward like ripples on liquid mercury
  const kickPush = F.onKick || (c1(F.kick) > .55 && c.rings[0][0] > .34);
  if (kickPush && c.rings[0][0] > Math.max(.24, beatS * .45)) {
    c.rings.pop();
    c.rings.unshift([0, .72 + .38 * c1(F.kick)]);
  }
  for (const r of c.rings) r[0] = Math.min(r[0] + dt, 9);
  const ringA = r => r[1] * Math.exp(-r[0] * 1.32) * Math.min(1, r[0] * 8) * dz;
  // hi-hats: crisp iridescent diamond micro-highlights & jewel hairlines dancing along curved silk crests
  c.hat = Math.max(c.hat * Math.exp(-dt * 6.5), c1(F.hat), .82 * c1(BO[6]), c1(BO[7]));
  const imp = F.onImpact ? c1(F.impactStrength) : 0;
  c.imp = Math.max(c.imp * Math.exp(-dt * 1.5), imp);
  // continuous iridescent 3-ink color current + crystalline prism sparkle
  c.irid += dt * (.052 + .045 * c.eng) + dT * (.025 + .072 * mid) + imp * .09 + c.sn * dt * .22;
  if (c.irid > 100) c.irid -= 100;
  c.spark = Math.max(c.spark * Math.exp(-dt * 8.5), c.hat * .88, c.sn * .75, F.onKick ? .62 * c1(F.kick) : 0);
  // tension softly widens framing; arrival breathes back into center
  lp2('ten', c1(F.tensionS ?? F.tension ?? F.build ?? 0), 1.3, 5.5);
  // camera: silky continuous curved glide & gentle organic banking (zero discrete bar-step turns or tilts!)
  c.ca += dt * (.075 * Math.sin(c.t * .17 + c.seedPh) + .048 * Math.cos(c.t * .11 - c.seedPh * 1.3) + .055 * c.sw * .35);
  if (Math.abs(c.ca) > TAU * 10) c.ca -= Math.sign(c.ca) * TAU * 10;
  // (25 Nov, Claude) on top of the glide, the 22 Nov phrase choreography comes back, eased: the heading swings to a new
  // course on 4-bar lines and the whole wall turns a tenth of a half-turn on 8-bar lines (steps on the music, loose between)
  if (bar) {
    const bi = (F.sceneBarIndex ?? F.barIndex) | 0;
    // (a hash of the bar number and the visit's seed, not rand(): the rest of the show draws the same numbers as before)
    const hb = k => { const x = Math.sin(bi * 12.9898 + k * 78.233 + c.seedPh * 37.719) * 43758.5453; return x - Math.floor(x); };
    if (bi % 4 === 2) c.caT += (hb(1) < .5 ? -1 : 1) * (.45 + .5 * hb(2));
    if (bi % 8 === 4) c.crT += (hb(3) < .5 ? -1 : 1) * Math.PI / 10;
  }
  c.caO += (c.caT - c.caO) * ex(1.1);
  lp2('crO', c.crT, 2.6, 2.6);
  if (Math.abs(c.crT) > TAU * 4) { const k = Math.round(c.crT / TAU) * TAU; c.crT -= k; c.crO -= k; c.crOV -= k; }
  if (Math.abs(c.caT) > TAU * 4) { const k = Math.round(c.caT / TAU) * TAU; c.caT -= k; c.caO -= k; }
  const cs = dT * (.055 + .045 * mid) + dt * .022;
  c.cam[0] += Math.cos(c.ca + c.caO) * cs; c.cam[1] += Math.sin(c.ca + c.caO) * cs;
  for (let i = 0; i < 2; i++) if (Math.abs(c.cam[i]) > 400) c.cam[i] -= Math.sign(c.cam[i]) * 400;
  const crTarget = .19 * Math.sin(c.t * .09 + c.seedPh * 2.1) + .09 * Math.sin(c.t * .16 - c.seedPh) + .05 * c.sw;
  lp2('cr', crTarget, 1.4, 1.4);
  // musical pacing: crisp travelling fronts on impacts, sections and phrases; never stalls past ~15s on one motif
  c.since += dt * (Number(S.speed) || 1); c.gap += dt;
  const go = (m, v, p, w, fast, style) => {
    const changed = m !== c.m;
    c.nm = m; c.nv = v; c.np = p; c.nw = w; c.B = optikCode(m, v, p, w); c.pr = 0; c.st = style; c.fa = rand() * TAU;
    c.spd = fast ? 1 / .58 : style === 4 ? 1 / Math.max(1.1, beatS * 2.8) : 1 / Math.max(.85, beatS * 2.8);
    if (changed) c.since = 0; c.gap = 0;
  };
  if (c.pr < 0) {
    if (imp >= .42 && c.gap > 2.2) {
      const m = optikNextMotif(c);
      go(m, Math.floor(rand() * optikNV[m]), imp >= .55 || rand() < .65 ? optikNextPal(c) : c.p, optikWin(), true, pick([0, 2, 6, 2]));
    } else if (F.onSection && c.gap > 4.2) {
      const m = optikNextMotif(c);
      go(m, Math.floor(rand() * optikNV[m]), rand() < .85 ? optikNextPal(c) : c.p, optikWin(), false, pick([1, 3, 4, 5, 6, 0]));
    } else if (F.onPhrase && c.gap > 6.5) {
      if (c.since > 11.5) {
        const m = optikNextMotif(c);
        go(m, Math.floor(rand() * optikNV[m]), rand() < .8 ? optikNextPal(c) : c.p, optikWin(), false, pick([2, 3, 4, 6, 1]));
      } else if (rand() < .72) {
        go(c.m, optikPickOther(optikNV[c.m], c.v), rand() < .55 ? optikNextPal(c) : c.p, rand() < .55 ? optikWin() : c.w, false, pick([1, 4, 5, 3, 6]));
      }
    } else if (c.since > 15) {
      const m = optikNextMotif(c);
      go(m, Math.floor(rand() * optikNV[m]), rand() < .85 ? optikNextPal(c) : c.p, optikWin(), false, Math.floor(rand() * 7));
    } else if (bar && c.gap > 9 && rand() < .32) {
      go(c.m, optikPickOther(optikNV[c.m], c.v), optikNextPal(c), rand() < .5 ? optikWin() : c.w, false, pick([4, 6, 1, 2]));
    } else if (imp > 0 && c.rings[0][0] > .15) {
      c.rings.pop(); c.rings.unshift([0, 1.2]);
    }
  }
  if (c.pr >= 0) { c.pr += dt * c.spd; if (c.pr >= 1) { c.m = c.nm; c.v = c.nv; c.p = c.np; c.w = c.nw; c.A = c.B; c.pr = -1; } }
  const R = c.rings;
  V.p1 = [c.A, c.pr >= 0 ? c.B : c.A, c.pr >= 0 ? c.pr : -1, c.fa];
  V.p2 = [c.cam[0], c.cam[1], c.cr + c.crO, 1 + .22 * c1(c.ten) - .06 * c1(c.W) * Math.min(1.2, dz)];
  V.p3 = [c.W, c.flow, c.sw, c.sn];
  V.p4 = [c.b[0], c.b[1], c.b[2], c.b[3]];
  V.p5 = [c.b[4], c.b[5], c.b[6], c.b[7]];
  V.m1 = new Float32Array([R[0][0], ringA(R[0]), R[1][0], ringA(R[1]), R[2][0], ringA(R[2]), c.hat * Math.min(1.3, dz), c.hi, c.imp]);
  // holographic sheen sweeps gracefully across the canvas once per bar, turning smoothly each pass
  const sw4 = (((V.trav || 0) % 4) + 4) % 4 / 4;
  if (sw4 < (c.sw4 ?? 0)) c.sa += .9 + rand() * .8;
  c.sw4 = sw4; if (c.sa > 100) c.sa -= 20 * Math.PI;
  V.m2 = new Float32Array([c.st, -1.3 + 2.6 * sw4, c.sa, c.spin, c.snWave, c.drift, c.irid, c1(c.eng), c.spark * Math.min(1.25, dz)]);
}
