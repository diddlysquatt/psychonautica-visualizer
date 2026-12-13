// ECH0 helpers (Claude; rebuilt 10 Dec 2026 as "three flower dancers and their echo"). Every top-level name starts with
// "ech0". rand() only. All mutable state lives on V.c.
// The picture: a great rose-window flower in the centre, three little flower figures dancing in front of it, and their
// silhouette (flower + dancers) echoing outward as thick enamel bands, one echo born per beat.
// c.tr counts echoes (the engine's beat clock, eased and capped, with a slow clock from the mids for ambient music).
// When it passes a whole number an echo is born with the dancers' pose of that moment (they hit
// their lean on the beat), what the beat sounded like (kind, hats, loudness, the snare hop) and its own hue; it is
// packed into slot k mod 20 of the buffer uP1..uP5 and the shader draws echo k from it until it leaves the frame.
// Six ECHO BEHAVIOURS (how the echoes turn, fold, bloom or swing) change on sections and strong arrivals (at most every
// 12 s, at least every 40 s). Each echo carries the behaviour of its birth, so a new one flows out from the dancers and
// the old one is carried away: no echo ever changes shape on screen. The dancers change their routine (unison, mirror,
// canon) and the palette step changes with it.

const ech0NR = 20;
// Behaviours in shader order. The last column sets growth in log radius per echo.
const ech0Beh = [
  [0.00, 0, 6, 0.00, 8, 0, 0.27],   // 0 BLOOM: plain nested echoes flowing straight out
  [0.30, 0, 6, 0.00, 8, 0, 0.23],   // 1 SPIRAL: each echo turns a step, the bumps of the dancers wind into arms
  [0.06, 1, 6, 0.00, 8, 0, 0.27],   // 2 MANDALA: the echoes fold six ways into a mandala of dancers
  [0.10, 0, 6, 0.16, 7, 0, 0.28],   // 3 BLOSSOM: the echoes bloom into petal waves
  [0.00, 0, 6, 0.00, 8, 1, 0.24],   // 4 SWING: the echoes swing with the dance, a snake of copies
  [-0.16, 1, 3, 0.07, 9, 0, 0.26]   // 5 TRIAD: three-fold, one arm per dancer, turning the other way
];
const ech0Steps = [0.13, 0.19, 0.29, 0.38, 0.62, 0.71, 0.81];

// kind 0..3, hats 0..3, loudness 0..1, hop 0..1, hue 0..1, behaviour 0..5, turn direction -> one float (22 bits, exact)
function ech0Pack(ty, ht, ld, hp, hu, bh, dr) {
  return (ty | 0) + 4 * (ht | 0) + 16 * Math.round(clamp(ld, 0, 1) * 15) + 256 * Math.round(clamp(hp, 0, 1) * 15)
    + 4096 * (Math.round(clamp(hu - Math.floor(hu), 0, 1) * 63) % 64) + 262144 * (bh | 0) + 2097152 * (dr < 0 ? 1 : 0);
}
// two values 0..1 at 12 bits each in one float
function ech0Pk(a, b) { return Math.round(clamp(a || 0, 0, 1) * 4095) * 4096 + Math.round(clamp(b || 0, 0, 1) * 4095); }
function ech0Other(n, cur) { let k = cur; for (let t = 0; t < 8 && k === cur; t++) k = Math.floor(rand() * n); return k; }

function ech0Init(s) {
  const b0 = Math.floor(s[2] * ech0Beh.length) % ech0Beh.length, B = ech0Beh[b0];
  const c = {
    tr: 20 + s[0] * 8, lt: null, rate: 0, tint: 0, accent: 0, ring: new Float32Array(20),
    aK: 0, aH: 0, aT: 0, aB: 0, aL: 0, aHop: 0,
    hue: s[1], hs: ech0Steps[Math.floor(s[3] * ech0Steps.length) % ech0Steps.length],
    beh: b0, bT: 0, chorus: s[0] * 4, chorusT: s[0] * 4, sc: B[6],
    mode: Math.floor(s[0] * 3) % 3, mw: 0, cw: 0,
    r1: s[1] * 6.283, er: 0, erT: 0, dir: s[3] < .5 ? 1 : -1,
    amp: .45, hop: 0, arm: 0, fl: 0, kp: 0, br: 0, me: 0, hi: 0, open: .5,
    wA: 0, wP: 99, spin: 0, spinT: 0, dh: s[2], dhT: s[2], hp: 0
  };
  c.mw = c.mode === 1 ? 1 : 0; c.cw = c.mode === 2 ? 1 : 0;
  // a full field from the first frame: twenty echoes of mixed kinds, each a step round the colour wheel
  for (let i = 0; i < 20; i++) {
    const k = Math.floor(c.tr) - 19 + i, r = rand();
    c.ring[((k % 20) + 20) % 20] = ech0Pack(r < .25 ? 1 : r < .45 ? 2 : r < .9 ? 0 : 3, Math.floor(rand() * 4), .5 + .5 * rand(), r < .25 ? .6 : 0, c.hue + (i - 19) * c.hs, c.beh, c.dir);
  }
  return c;
}

function ech0Frame(V, F, dt) {
  const c = V.c, TAU = 6.283185307;
  const fr = clamp(dt, 0, .1), soft = F.smooth ?? .75;
  const spd = (typeof S !== 'undefined' && S && S.speed != null) ? S.speed : 1;
  const bass = clamp(F.bassS ?? F.bass ?? 0, 0, 1.5), mid = clamp(F.midS ?? F.mid ?? 0, 0, 1.5), high = clamp(F.highS ?? F.high ?? 0, 0, 1.5);
  const sub = clamp(F.subS ?? F.sub ?? 0, 0, 1.5), lvl = clamp(F.levelS ?? F.level ?? 0, 0, 1.5);
  const kick = clamp(F.kick ?? 0, 0, 1.2), hit = clamp(F.hit ?? 0, 0, 1.2), hat = clamp(F.hat ?? 0, 0, 1.2);
  const kickS = clamp(F.kickS ?? F.kick ?? 0, 0, 1.2);
  const hitS = clamp(F.hitS ?? hit, 0, 1.2);
  const tens = clamp(F.tensionS ?? F.tension ?? 0, 0, 1), imp = F.impactStrength ?? 0;

  // ---- what happens during this beat goes into the echo born at its end
  c.aK = Math.max(c.aK, kick); c.aH = Math.max(c.aH, hit); c.aT = Math.max(c.aT, hat); c.aB = Math.max(c.aB, bass);
  c.aL = Math.max(c.aL, lvl); c.aHop = Math.max(c.aHop, c.hop);

  // Ignore the director's double-time boost. Ease the beat surge and cap the
  // actual advance, even after a dropped frame. Ambient music still moves.
  const vt = V.trav || 0, step = fr * spd;
  const d = c.lt == null ? 0 : vt - c.lt;
  c.lt = vt;
  const beats = step > 0 && d >= 0 && d < 1.5 ? d / (step * Math.max(1, V.rate || 1)) : 0;
  const target = Math.min(2.35, Math.max(beats, .3 + .7 * mid));
  c.rate = ease(c.rate, target, fr, .065 + .09 * soft);
  const k0 = Math.floor(c.tr);
  c.tr += step * c.rate;
  const k1 = Math.floor(c.tr);
  if (k1 > k0) {
    for (let k = Math.max(k0 + 1, k1 - 2); k <= k1; k++) {
      // A snare tail can cover a whole run of kicks. After two teeth, let the
      // low accent through. Keep the choice on the band for its entire life.
      const teeth = c.ring[(k + 19) % ech0NR] % 4 === 1 && c.ring[(k + 18) % ech0NR] % 4 === 1;
      const snare = c.aH >= 0.4 && !(teeth && c.aK >= 0.3);
      const ty = snare ? 1 : (c.aB >= 0.6 && c.aK >= 0.35) ? 2 : c.aK >= 0.3 ? 0 : 3;
      c.hue = (c.hue + c.hs) % 1;
      c.ring[((k % 20) + 20) % 20] = ech0Pack(ty, Math.min(3, Math.round(c.aT * 3)), 0.35 + 0.65 * clamp(c.aL * 1.3, 0, 1), c.aHop, c.hue, c.beh, c.dir);
    }
    c.aK = 0; c.aH = 0; c.aT = 0; c.aB = 0; c.aL = 0; c.aHop = c.hop;
  }
  if (c.tr > 1200) c.tr -= 1200;   // 1200 echoes: whole turns of the buffer and of the dance's two-beat sway

  // ---- a new echo behaviour, dance routine and palette step on a section or a real arrival (at most every 12 s;
  // with no cue, on a bar after 40 s)
  const cue = F.onSection || (F.onImpact && imp >= 0.5) || F.onDrop;
  const barNow = !!(F.onBar || F.onSceneBar);
  c.bT += step;
  if ((cue && c.bT >= 12) || (barNow && c.bT >= 40) || c.bT >= 50) {
    c.beh = ech0Other(ech0Beh.length, c.beh); c.bT = 0;
    c.mode = ech0Other(3, c.mode);
    c.hs = ech0Steps[ech0Other(ech0Steps.length, ech0Steps.indexOf(c.hs))];
    c.dhT += 0.2 + 0.6 * rand();
    c.dir = -c.dir;
    c.chorusT += 1;
    c.wA = Math.max(c.wA, 1); c.wP = -1;
  }
  // the growth of the field glides to the behaviour's (everything else rides on each echo)
  c.chorus = ease(c.chorus, c.chorusT, step, .72);
  if (c.chorusT > 20) { c.chorusT -= 20; c.chorus -= 20; }
  c.sc = ease(c.sc, ech0Beh[c.beh][6], dt, 1.5);
  c.mw = ease(c.mw, c.mode === 1 ? 1 : 0, dt, 0.6); c.cw = ease(c.cw, c.mode === 2 ? 1 : 0, dt, 0.6);
  c.dh = ease(c.dh, c.dhT, dt, 1.2);
  if (c.dhT > 50) { c.dhT -= 50; c.dh -= 50; }

  // ---- the dancers: sway on the beat (bigger with bass and kick), a hop and arms up on the snare, petals flutter on hats
  c.amp = ease(c.amp, 0.4 + 0.45 * clamp(0.6 * bass + 0.5 * kickS + 0.3 * lvl, 0, 1), dt, 0.4);
  const hopT = clamp(hitS * 1.2, 0, 1);
  c.hop = ease(c.hop, hopT, dt, hopT > c.hop ? 0.06 + .035 * soft : 0.24);
  const armT = clamp(hitS + 0.45 * kickS, 0, 1);
  c.arm = ease(c.arm, armT, dt, armT > c.arm ? 0.07 : 0.3);
  // Let short hats catch the inlay immediately in the shader, but ease
  // the corresponding bend of the leaves, petals and ornament.
  const flutter = clamp(1.65 * (F.hatS ?? hat), 0, 1);
  c.fl = ease(c.fl, flutter, dt, flutter > c.fl ? 0.06 + 0.025 * soft : 0.2 + 0.08 * soft);
  if (step && (F.onHit || (hit > .5 && c.hp <= .5))) c.spinT = c.spin + .64 * c.dir;
  c.hp = hit;
  c.spin += clamp(ease(0, c.spinT - c.spin, step, .15 + .08 * soft), -2.8 * step, 2.8 * step);
  // Head gearing is 0.4, 0.7 and 1.0, so only ten full turns wrap invisibly.
  if (Math.abs(c.spin) > 10 * TAU) { const w = Math.sign(c.spin) * 10 * TAU; c.spinT -= w; c.spin -= w; }

  // ---- the flower: rings counter-rotate (faster with the highs), petals open with the mids, pulses on the kick
  if (dt > 0) c.r1 = (c.r1 + fr * spd * (0.12 + 0.58 * c.hi)) % (TAU * 50);
  c.open = ease(c.open, clamp(0.2 + 0.85 * mid, 0, 1), dt, 0.35);
  c.kp = ease(c.kp, kickS, dt, kickS > c.kp ? .065 + .045 * soft : .24);
  c.br = ease(c.br, Math.max(bass, sub), dt, 0.25);
  c.me = ease(c.me, mid, dt, 0.35);
  c.hi = ease(c.hi, high, dt, 0.3);
  // every kick sends a pulse out of the heart, through the flower's rings and on out along the echoes
  if (step && F.onKick) { c.wA = Math.max(c.wA * 0.5, clamp(0.55 + 0.6 * bass, 0, 1.1)); c.wP = -1; }
  if (dt > 0) c.wP = Math.min(c.wP + step * 3.8, 99);
  c.wA *= Math.exp(-step / 1.1);

  // Steer by angular velocity. A roll holds a turn without winding up a
  // backlog of snare impulses. The whole field shares one periodic angle.
  const turn = .026 + .105 * c.hi + .095 * c.me + .08 * tens + .21 * c.arm;
  c.erT = ease(c.erT, c.dir * Math.min(.32, turn), fr, .12 + .12 * soft);
  c.er = (c.er + step * c.erT) % TAU;

  // Sustained tones dye the enamel. Let the drums change the inlay colour
  // over several beats instead of punching the entire picture forward.
  c.accent = ease(c.accent, .42 * c.kp + .38 * c.hop + .14 * c.fl, fr, .48);
  c.tint = ease(c.tint, .18 * c.br - .16 * c.me + .15 * c.hi + c.accent, fr, .42);

  // ---- uniforms
  const R = c.ring;
  V.p1 = [R[0], R[1], R[2], R[3]]; V.p2 = [R[4], R[5], R[6], R[7]]; V.p3 = [R[8], R[9], R[10], R[11]];
  V.p4 = [R[12], R[13], R[14], R[15]]; V.p5 = [R[16], R[17], R[18], R[19]];
  const m1 = new Float32Array(9), m2 = new Float32Array(9);
  m1[0] = c.tr; m1[1] = c.r1; m1[2] = c.er;
  m1[3] = ech0Pk(c.open, c.amp / 1.5); m1[4] = ech0Pk(c.hop, c.arm); m1[5] = ech0Pk(c.fl, c.hi / 1.5);
  m1[6] = ech0Pk(c.kp, c.br / 1.5); m1[7] = ech0Pk(c.me / 1.5, c.wA / 1.2); m1[8] = clamp(c.wP, -1, 99);
  // At integral beats the three leans only change sign. Share their
  // magnitudes across every candidate of every fragment.
  m2[0] = c.tint;
  for (let j = 0; j < 3; j++) {
    const v = Math.cos(Math.PI * c.cw * j / 3);
    m2[j + 1] = c.amp * v * (1.5 - .5 * v * v) * (1 + (j - 2) * c.mw);
  }
  m2[4] = c.chorus; m2[5] = c.sc;
  m2[6] = ech0Pk(c.mw, c.cw); m2[7] = c.dh + c.tint; m2[8] = c.spin;
  V.m1 = m1; V.m2 = m2;
}
