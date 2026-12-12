// OPTIK (v4 — 25 Nov 2026): sixteen living liquid-neon op-art illusions on deep obsidian velvet, morphing along seven
// travelling fronts on musical arrivals with organic full-body musical dancing (zero gimmicky camera or step jerks).
// 0 CURRENT, 1 VEGA, 2 VORTEX, 3 MOIRE, 4 NEST, 5 TUNNEL, 6 QUASI, 7 HYPER, 8 FRET, 9 CAUSTIC, 10 ZEBRA, 11 BLOCKS,
// 12 DOTS, 13 SPIRAL, 14 CHEVRON, 15 WARP. Floating asymmetric optical portals frame contrasting harmonic realities.
const optikNM = 20, optikNP = 16;   // motifs, curated neon ink sets (8 Dec: 16, three of them with no cyan at all)
// (28 Nov, Claude) four classic illusion families added: 16 RINGS (mids), 17 CAFE (snare), 18 SNAKES (highs), 19 FRASER (bass)
const optikNV = [8, 8, 8, 8, 6, 12, 8, 8, 16, 16, 16, 8, 16, 16, 16, 16, 16, 16, 16, 8];   // variants per motif (decoded in shader)
const optikFluid = [0, 2, 3, 6, 9, 10, 13, 14];  // signature fluid / caustic / hypnotic contour motifs
const optikStruct = new Set([5, 7, 8, 11, 17]);      // architectural / labyrinthine motifs (avoid back-to-back)
// asymmetric portals: mode 1..5 (swirl, inverted, macro lens, micro jewel, dial) + 6 x shape 0..5 + 36 x spacing 0..2
function optikWin() {
  if (rand() < .55) return 0;   // (5 Dec: windows in under half the visits now; the relief forms lead)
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
// (8 Dec 2026, Claude) the ink sets come in three colour families: worlds with no cyan at all (jungle, acid,
// royal), cool worlds led by violet, cyan and magenta, and the warm-against-turquoise sets. Every new set comes from
// ANOTHER family than the one on screen, so a change of inks is always a change of colour world
// (9 Dec 2026, Claude) sixteen designed ink sets with their lead ink in eight families (0 cobalt, 1 emerald, 2 yellow,
// 3 orange, 4 turquoise, 5 violet, 6 magenta, 7 red; see oPal in the shader). The sets come from a shuffle bag; a set
// whose lead family is the one on screen (or, for magenta and red, half the time at all) goes back under the bag, so two
// worlds in a row never share a lead and magenta and red lead only now and then
const optikLead = [0, 1, 2, 3, 4, 5, 6, 7, 0, 1, 2, 3, 4, 5, 0, 5];
function optikNextPal(c) {
  const cur = optikLead[c.p] ?? -1;
  for (let k = 0; k < 24; k++) {
    if (!c.pbag || !c.pbag.length) { c.pbag = []; for (let i = 0; i < optikNP; i++) c.pbag.splice(Math.floor(rand() * (c.pbag.length + 1)), 0, i); }
    const p = c.pbag.pop(), L = optikLead[p];
    if (L !== cur && (L < 6 || rand() < .5 || k > 16)) return p;
    c.pbag.unshift(p);
  }
  return (c.p + 1) % optikNP;
}
// (5 Dec 2026, Claude) relief moods (0 DOMES, 1 WELLS, 2 PYRAMIDS, 3 RIPPLES, 4 WHIRLS, 5 SWELLS) from a shuffle bag
// (6 Dec 2026, Claude) three more: 6 TORI, 7 GEMS, MORPH (every form its own mood, morphing through them all)
// (8 Dec 2026, Claude) four more: 8 PLEATS (folded paper), 9 SPIKES (leaning cones in a field of studs), 10 WEAVE
// (ribbons over and under), 11 TERRACES (round stepped ziggurats); MORPH is 12 now
const optikNR = 13, optikOpen = [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12];
function optikNextRelief(c) {
  for (let k = 0; k < 4; k++) {
    if (!c.rbag || !c.rbag.length) { c.rbag = []; for (let i = 0; i < optikNR; i++) c.rbag.splice(Math.floor(rand() * (c.rbag.length + 1)), 0, i); }
    const r = c.rbag.pop(); if (r === 5 && rand() < .5) continue;   // SWELLS (no forms) comes up less often
    if (r !== c.rm) return r;
  }
  return (c.rm + 1) % optikNR;
}
const optikDbg = -1;   // (testing only: >= 0 steps the relief moods every 2 s; -1 in the show)
function optikCode(m, v, p, w) { return m + 32 * v + 512 * p + 8192 * (w || 0); }
function optikInit(s) {
  const m = Math.floor(s[0] * optikNM) % optikNM, v = Math.floor(s[2] * optikNV[m]) % optikNV[m], p = Math.floor(s[1] * optikNP) % optikNP;
  const a = s[3] * Math.PI * 2, cr = (s[2] - .5) * .35, w = s[1] > .28 ? 1 + Math.floor(s[3] * 107) % 107 : 0;
  return {
    m, v, p, w, A: optikCode(m, v, p, w), B: optikCode(m, v, p, w), nm: m, nv: v, np: p, nw: w, pr: -1, spd: 1, st: 0, fa: 0,
    spin: s[0] * 6, spDir: s[2] > .5 ? 1 : -1,
    lt: null, b: [.3, .3, .3, .3, .3, .3, .3, .3], bV: [.3, .3, .3, .3, .3, .3, .3, .3],
    W: .25, WV: .25, hi: .25, hiV: .25, shimmer: 0,
    flow: Math.floor(s[1] * 10) * 20, sw: 0, swV: 0, swDir: s[2] > .5 ? 1 : -1,
    sn: 0, snV: 0, snWave: 3, lastSn: -9, t: 0,
    rings: [[9, 0], [9, 0], [9, 0]], hat: 0, imp: 0, ten: 0, tenV: 0, sa: s[0] * 6.28,
    drift: s[2] * 25, irid: s[1] * 3, eng: .32, engV: .32, spark: 0, seedPh: s[0] * 6.28 + s[3] * 3.14,
    rm: optikOpen[Math.floor(s[3] * 12) % 12], rn: 0, rt: -1, rSince: 0, rbag: null, wvT: 20, snN: 0, snP: 0, fbag: null,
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
  // (28 Nov, Claude) the owner asked for about half the pace: every clock below runs at half its old rate
  c.flow += dT * (.16 + .72 * mid + .22 * note) + dt * (.08 + .14 * mid);
  if (c.flow > 200) c.flow -= 200;
  c.drift += dt * (.19 + .22 * c.eng) + dT * (.045 + .07 * mid);   // (10 Dec: the warping a notch calmer)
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
    // (8 Dec) every snare snaps a third of the forms a quarter turn (the next third on the next snare)
    c.snN = (c.snN + 1) % 192;
  }
  if (c.snN < c.snP - 96) c.snP -= 192;
  c.snP += (c.snN - c.snP) * ex(4.5);   // (10 Dec: softer again: the snare's quarter turn of a third of the forms eases in)
  lp2('sn', snRaw * Math.min(1.25, dz), 10.0, 2.4);
  c.snWave = Math.min(c.snWave + dt * (1.8 + 1.0 * c.eng), 3.0);
  // portal dials turn smoothly with travel and gentle baseline life, reversing gracefully on sections
  if (F.onSection) c.spDir = -c.spDir;
  c.spin += (dT * (.08 + .26 * mid) + dt * .04) * c.spDir;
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
  // Let a run of hats catch the satin threads and curl their edges after the glint.
  // Leave headroom for sustained highs and keep this out of the travel clocks.
  c.shimmer += (c.hat - c.shimmer) * ex(c.hat > c.shimmer ? 9 : 3.8);
  const silk = c.hi + .24 * c.shimmer * Math.max(0, Math.min(1, dz) - c.hi);
  const imp = F.onImpact ? c1(F.impactStrength) : 0;
  c.imp = Math.max(c.imp * Math.exp(-dt * 1.5), imp);
  // continuous iridescent 3-ink color current + crystalline prism sparkle
  c.irid += dt * (.026 + .022 * c.eng) + dT * (.012 + .036 * mid) + imp * .045 + c.sn * dt * .11;
  if (c.irid > 100) c.irid -= 100;
  c.spark = Math.max(c.spark * Math.exp(-dt * 8.5), c.hat * .88, c.sn * .75, F.onKick ? .62 * c1(F.kick) : 0);
  // tension softly widens framing; arrival breathes back into center
  lp2('ten', c1(F.tensionS ?? F.tension ?? F.build ?? 0), 1.3, 5.5);
  // camera: silky continuous curved glide & gentle organic banking (zero discrete bar-step turns or tilts!)
  c.ca += dt * (.0375 * Math.sin(c.t * .085 + c.seedPh) + .024 * Math.cos(c.t * .055 - c.seedPh * 1.3) + .0275 * c.sw * .35);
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
  c.caO += (c.caT - c.caO) * ex(.55);
  lp2('crO', c.crT, 1.3, 1.3);
  if (Math.abs(c.crT) > TAU * 4) { const k = Math.round(c.crT / TAU) * TAU; c.crT -= k; c.crO -= k; c.crOV -= k; }
  if (Math.abs(c.caT) > TAU * 4) { const k = Math.round(c.caT / TAU) * TAU; c.caT -= k; c.caO -= k; }
  const cs = dT * (.0275 + .0225 * mid) + dt * .011;
  c.cam[0] += Math.cos(c.ca + c.caO) * cs; c.cam[1] += Math.sin(c.ca + c.caO) * cs;
  for (let i = 0; i < 2; i++) if (Math.abs(c.cam[i]) > 400) c.cam[i] -= Math.sign(c.cam[i]) * 400;
  const crTarget = .19 * Math.sin(c.t * .045 + c.seedPh * 2.1) + .09 * Math.sin(c.t * .08 - c.seedPh) + .05 * c.sw;
  lp2('cr', crTarget, .7, .7);
  // musical pacing: crisp travelling fronts on impacts, sections and phrases; never stalls past ~15s on one motif
  c.since += dt * (Number(S.speed) || 1); c.gap += dt;
  const go = (m, v, p, w, fast, style) => {
    const changed = m !== c.m;
    c.nm = m; c.nv = v; c.np = p; c.nw = w; c.B = optikCode(m, v, p, w); c.pr = 0; c.st = style; c.fa = rand() * TAU;
    c.spd = fast ? 1 / .95 : style === 4 ? 1 / Math.max(2.0, beatS * 5) : 1 / Math.max(1.6, beatS * 5);
    if (changed) c.since = 0; c.gap = 0;
  };
  // (8 Dec 2026, Claude) WORLDS: on sections and strong arrivals (and after about 26 s at the latest) the relief mood, the
  // colour family and the motif change together: a front runs out from the view centre, the forms ahead of it sink into
  // the wall, the motif re-prints figure by figure as it passes and the new forms rise behind it
  c.rSince += dt * (Number(S.speed) || 1);
  if (c.pr < 0 && c.rt < 0 && ((F.onSection && c.rSince > 6) || (imp >= .45 && c.rSince > 5) || c.rSince > 26)) {
    c.rn = optikNextRelief(c); c.rt = 0; c.rSince = 0;
    const m = optikNextMotif(c);
    go(m, Math.floor(rand() * optikNV[m]), optikNextPal(c), optikWin(), false, 0);
    c.spd = 1 / 2.6;
  }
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
      } else if (rand() < .6) {
        go(c.m, optikPickOther(optikNV[c.m], c.v), rand() < .55 ? optikNextPal(c) : c.p, rand() < .55 ? optikWin() : c.w, false, pick([1, 4, 5, 3, 6]));
      }
    } else if (c.since > 18) {   // (10 Dec: 15 -> 18 s, a notch calmer)
      const m = optikNextMotif(c);
      go(m, Math.floor(rand() * optikNV[m]), rand() < .85 ? optikNextPal(c) : c.p, optikWin(), false, Math.floor(rand() * 7));
    } else if (bar && c.gap > 10 && rand() < .22) {
      go(c.m, optikPickOther(optikNV[c.m], c.v), optikNextPal(c), rand() < .5 ? optikWin() : c.w, false, pick([4, 6, 1, 2]));
    } else if (imp > 0 && c.rings[0][0] > .15) {
      c.rings.pop(); c.rings.unshift([0, 1.2]);
    }
  }
  // (relief moods change only with a whole world now, above; the front takes about 3.4 s to cross the view)
  // (6 Dec) impacts and sections send a wave out from the view centre that pops every form and spins its world once
  c.wvT = Math.min(c.wvT + dt * (Number(S.speed) || 1), 20);
  if ((imp >= .3 || F.onSection) && c.wvT > 1.8) c.wvT = 0;
  if (c.rt >= 0) { c.rt += dt / 3.4; if (c.rt >= 1) { c.rm = c.rn; c.rt = -1; } }
  if (c.pr >= 0) { c.pr += dt * c.spd; if (c.pr >= 1) { c.m = c.nm; c.v = c.nv; c.p = c.np; c.w = c.nw; c.A = c.B; c.pr = -1; } }
  const R = c.rings;
  V.p1 = [c.A, c.pr >= 0 ? c.B : c.A, c.pr >= 0 ? c.pr : -1, c.snP];
  V.p2 = [c.cam[0], c.cam[1], c.cr + c.crO, 1 + .22 * c1(c.ten) - .06 * c1(c.W) * Math.min(1.2, dz)];
  V.p3 = [c.W, c.flow, c.sw, c.sn];
  V.p4 = [c.b[0], c.b[1], c.b[2], c.b[3]];
  V.p5 = [c.b[4], c.b[5], c.b[6], c.b[7]];
  V.m1 = new Float32Array([R[0][0], ringA(R[0]), R[1][0], ringA(R[1]), R[2][0], ringA(R[2]), c.hat * Math.min(1.3, dz), silk, Math.floor(c.wvT * 50) + Math.min(c.imp, .999)]);
  // holographic sheen sweeps gracefully across the canvas once every two bars, turning smoothly each pass
  const sw4 = (((V.trav || 0) % 8) + 8) % 8 / 8;
  if (sw4 < (c.sw4 ?? 0)) c.sa += .9 + rand() * .8;
  c.sw4 = sw4; if (c.sa > 100) c.sa -= 20 * Math.PI;
  if (optikDbg >= 0) { c.rm = c.rn = (optikDbg + Math.floor((c.t + 1) / 2)) % optikNR; c.rt = -1; }
  const rT = c.rt >= 0 ? c.rt : 0;
  V.m2 = new Float32Array([c.st + 8 * c.rm + 128 * (c.rt >= 0 ? c.rn : c.rm) + .998 * rT, -1.3 + 2.6 * sw4, c.sa, c.spin, c.snWave, c.drift, c.irid, c1(c.eng), c.spark * Math.min(1.25, dz)]);
}
