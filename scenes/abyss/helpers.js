// ABYSS v10 palettes: 4 vivid jewel-neon hues per palette, 3 palettes per mood (12 palettes total)
// Roles: [electric cool primary, psychedelic secondary neon, warm molten gold/coral heart, acid spark accent]
// Mood 0: Cathedral Trench  |  Mood 1: Biolume Coral Reef  |  Mood 2: Midnight Abyssal Mandala  |  Mood 3: Twilight Leviathan Sanctuary
const ABYSS_PALS = [
  [0.52, 0.86, 0.10, 0.34], [0.48, 0.78, 0.06, 0.56], [0.56, 0.91, 0.13, 0.30],
  [0.49, 0.92, 0.11, 0.28], [0.54, 0.83, 0.05, 0.38], [0.44, 0.88, 0.14, 0.72],
  [0.50, 0.82, 0.08, 0.30], [0.76, 0.47, 0.05, 0.32], [0.53, 0.89, 0.12, 0.68],
  [0.55, 0.46, 0.10, 0.84], [0.50, 0.62, 0.07, 0.33], [0.58, 0.86, 0.13, 0.44]
];

function abyssZPal(ch, cur) {
  const base = Math.max(0, Math.min(3, ch | 0)) * 3;
  const k = base + (Math.floor(rand() * 3) % 3);
  return k === cur ? base + ((k - base + 1 + (Math.floor(rand() * 2) % 2)) % 3) : k;
}

function abyssPack(a, b) {
  a = Math.max(0, Math.min(0.9997, Number.isFinite(a) ? a : 0));
  b = Math.max(0, Math.min(0.9995, Number.isFinite(b) ? b : 0));
  return Math.floor(a * 4096) + b;
}

// a packed pair with a direction in its sign: dir < 0 gives -(1 + v), otherwise 1 + v (the shader reads abs() - 1)
function abyssSgn(dir, v) {
  return (dir < 0 ? -1 : 1) * (1 + v);
}

// the bell's contraction wave (mirrors abJellyWave in the shader) and the inverse of its rising half, so a kick can start a
// stroke from wherever the bell is without a jump
function abyssJellyWaveJS(ph) {
  const s = ph - Math.floor(ph), a = Math.max(0, Math.min(1, s / 0.32)), b = Math.max(0, Math.min(1, (s - 0.32) / 0.66));
  return a * a * (3 - 2 * a) * (1 - b * b * (3 - 2 * b));
}
function abyssInvSmooth(w) {
  const x = Math.max(0, Math.min(1, w));
  return 0.5 - Math.sin(Math.asin(1 - 2 * x) / 3);
}

function abyssQuintic(t) {
  const x = Math.max(0, Math.min(1, t));
  return x * x * x * (x * (x * 6 - 15) + 10);
}

// CYMA-style asymmetric attack/release smoother (time constants in seconds)
function abyssSmoothAR(cur, target, dt, atk, rel) {
  const tau = target > cur ? atk : rel;
  const a = 1 - Math.exp(-Math.max(0, dt) / Math.max(tau, 1e-4));
  return cur + (target - cur) * a;
}

// Shortest-arc circular hue interpolation in [0, 1)
function abyssLerpHue(a, b, t) {
  let d = ((b - a) % 1 + 1.5) % 1 - 0.5;
  const h = (a + d * t) % 1;
  return h < 0 ? h + 1 : h;
}

function abyssPulse(t) {
  if (t < 0) return 0;
  const x = Math.min(1, t / 0.095);
  return x * x * (3 - 2 * x) * Math.exp(-Math.max(t - 0.095, 0) * 3.8);
}

function abyssCircDist(a, b) {
  const d = Math.abs(((a - b) % 1 + 1) % 1);
  return d > 0.5 ? 1 - d : d;
}

// Real biomechanical medusa (Aurelia / sea nettle) thrust curve across cycle phase ph in [0, 1):
// Primary neuromuscular jet propulsion peaks near ph=0.28; Passive Energy Recapture (PER)
// stopping-vortex secondary glide peaks gently near ph=0.54; smooth weightless coast until 1.0.
function abyssJellyThrust(ph) {
  const dJet = abyssCircDist(ph, 0.28);
  const dPer = abyssCircDist(ph, 0.54);
  const jet = Math.exp(-(dJet * dJet) / (0.108 * 0.108));
  const per = 0.38 * Math.exp(-(dPer * dPer) / (0.165 * 0.165));
  return jet + per;
}

function abyssWrap(a) {
  return a - Math.PI * 2 * Math.floor((a + Math.PI) / (Math.PI * 2));
}

function abyssHash(x) {
  const s = Math.sin(x * 12.9898 + 78.233) * 43758.5453;
  return s - Math.floor(s);
}

// Continuous organic oceanic drift waypoints for the 3 hero glass jellyfish.
// Never snaps between discrete formations — smoothly evolves via incommensurate harmonic currents!
function abyssJellyWaypoint(i, t, seed) {
  const s = seed * 6.283185;
  const lane = i - 1;
  const morph = 0.5 + 0.5 * Math.sin(t * 0.065 + s * 0.7);
  const orbitA = t * (0.24 + 0.04 * i) + i * 2.0944 + s * 0.3;
  const xLiss = 0.92 * Math.sin(orbitA * 0.85) + 0.26 * Math.cos(t * 0.17 + i * 1.9 + s);
  const yLiss = 0.34 * Math.sin(orbitA * 1.35 + 0.6) + 0.14;
  const xTri = lane * 0.88 + 0.24 * Math.sin(t * 0.31 + i * 2.1 + s);
  const yTri = (i === 1 ? 0.30 : 0.04) + 0.18 * Math.cos(t * 0.27 + i * 1.4 + s);
  return [
    xTri + (xLiss - xTri) * morph,
    yTri + (yLiss - yTri) * morph
  ];
}

// palette change over dur seconds (quintic), starting from wherever a running change has got to
function abyssDriftPalette(c, nextPal, dur) {
  if (c.palT < 1) {
    const e = abyssQuintic(c.palT);
    const cur = [0, 1, 2, 3].map(k => abyssLerpHue(c.palCur[k], ABYSS_PALS[c.palB][k], e));
    c.palCur = cur;
  } else {
    c.palCur = ABYSS_PALS[c.palB].slice();
  }
  c.palA = c.palB;
  c.palB = nextPal;
  c.palT = 0;
  c.palDur = dur || (13 + rand() * 5);
}

// change the mood of the place (the water, the light, its palettes) over dur seconds: about 2 s on an arrival, 4 to 5 s
// on a new section
function abyssDriftMood(c, nextCh, dur) {
  if (c.chT < 1) c.chA = c.chB;
  c.chB = ((nextCh % 4) + 4) % 4;
  c.chT = 0;
  c.chDur = dur || 4;
  c.chCool = 7.0;
  c.since = 0;
  abyssDriftPalette(c, abyssZPal(c.chB, c.palB), c.chDur * 0.8);
}

// Continuous hunter anglerfish — strictly wraps only well past widest viewport (|x| > 3.85), NEVER disappears!
function abyssMakeAngler(seed, startPhase, dir, yBase, startX) {
  return {
    phase: startPhase,
    pt: 0,
    dir: dir,
    x: startX,
    y: yBase,
    yBase: yBase,
    vx: dir * 0.24,
    vy: 0,
    jaw: 0.10,
    chompFlash: 0,
    huntCount: 0,
    seed: seed,
    preyX: startX + dir * 0.95,
    preyY: yBase + 0.10,
    preyVis: startPhase === 1 ? 0.85 : 0,
    preyProg: startPhase === 1 ? 0.28 : 0,
    preyDir: -dir,
    preyStartX: startX + dir * 1.15,
    preyStartY: yBase + 0.12
  };
}

function abyssStepAngler(ag, F, dt, sp, beatEnergy, sc) {
  const easeK = (cur, tgt, rate) => cur + (tgt - cur) * (1 - Math.exp(-Math.max(0, dt) * rate));
  const spd = sp * (0.90 + 0.24 * beatEnergy);
  ag.pt += dt * spd;
  ag.chompFlash = Math.max(0, ag.chompFlash - dt * 1.05);

  const lureOffX = ag.dir * 0.84 * sc;
  const lureOffY = 0.05 * sc;
  let targetVx = ag.dir * 0.28;
  let targetY = ag.yBase + 0.075 * Math.sin(ag.pt * 1.05 + ag.seed * 6.28);
  let targetJaw = 0.08 + 0.08 * beatEnergy;

  if (ag.phase === 0) {
    // Cruise smoothly into prime open-water stalking corridor
    const stalkX = -ag.dir * (0.38 + 0.26 * abyssHash(ag.huntCount * 2.7 + ag.seed * 13.1));
    const dist = (stalkX - ag.x) * ag.dir;
    targetVx = ag.dir * Math.max(0.22, Math.min(0.44, 0.19 + Math.max(0, dist) * 0.32));
    ag.preyVis = easeK(ag.preyVis, 0, 4.5);
    ag.preyProg = easeK(ag.preyProg, 0, 4.5);
    if (dist <= 0.10) {
      ag.phase = 1;
      ag.pt = 0;
      const h = abyssHash(ag.huntCount * 3.17 + ag.seed * 19.3);
      ag.preyStartX = ag.x + ag.dir * (1.15 + 0.30 * h);
      ag.preyStartY = ag.y + (h - 0.5) * 0.34;
      ag.preyX = ag.preyStartX;
      ag.preyY = ag.preyStartY;
      ag.preyDir = -ag.dir;
      ag.preyVis = 0.02;
      ag.preyProg = 0.02;
    }
  } else if (ag.phase === 1) {
    // LURE: poised predatory hover while curious glowing bait fish swims right up to the Esca!
    const lureDur = 4.1;
    const u = Math.min(1, ag.pt / lureDur);
    targetVx = ag.dir * (0.04 + 0.04 * u);
    targetY = ag.yBase + 0.042 * Math.sin(ag.pt * 1.5 + ag.seed * 5.0);
    const moveU = Math.min(1, u / 0.80);
    const approach = abyssQuintic(moveU);
    const destX = ag.x + lureOffX + ag.dir * (0.19 * sc) + Math.sin(ag.pt * 3.8) * 0.016;
    const destY = ag.y + lureOffY + 0.020 * Math.sin(ag.pt * 3.2);
    const arcY = Math.sin(moveU * Math.PI) * (ag.preyStartY >= ag.y ? 0.13 : -0.13);
    const wantPX = ag.preyStartX + (destX - ag.preyStartX) * approach;
    const wantPY = ag.preyStartY + (destY - ag.preyStartY) * approach + arcY;
    ag.preyX = easeK(ag.preyX, wantPX, 6.2);
    ag.preyY = easeK(ag.preyY, wantPY, 6.2);
    ag.preyDir = -ag.dir;
    ag.preyVis = easeK(ag.preyVis, Math.min(1, u * 4.5), 6.5);
    ag.preyProg = 0.04 + 0.93 * approach;
    targetJaw = 0.09 + 0.36 * abyssQuintic(Math.max(0, (u - 0.48) / 0.52));
    if (u >= 0.88 && (F.onKick || F.onHit || u >= 1.0)) {
      ag.phase = 2;
      ag.pt = 0;
    }
  } else if (ag.phase === 2) {
    // FLUID PREDATORY COIL, SUCTION-LUNGE & CHOMP!
    const strikeDur = 1.05;
    const u = Math.min(1, ag.pt / strikeDur);
    if (u < 0.16) {
      // Subtle predatory crouch/coil before lunging forward
      const cu0 = abyssQuintic(u / 0.16);
      targetVx = -ag.dir * (0.06 * cu0);
      targetJaw = 0.44 + 0.24 * cu0;
      ag.preyX = easeK(ag.preyX, ag.x + lureOffX * 0.82, 7.5);
      ag.preyY = easeK(ag.preyY, ag.y + lureOffY * 0.65, 7.5);
      ag.preyVis = 1.0;
      ag.preyProg = 0.98;
    } else if (u < 0.44) {
      // Smooth hydrodynamic lunge & suction pull into glowing jaws
      const lu = (u - 0.16) / 0.28;
      const sL = Math.sin(lu * Math.PI * 0.5);
      targetVx = ag.dir * (0.86 * sL * sL);
      targetJaw = 0.68 + 0.32 * sL;
      ag.preyX = easeK(ag.preyX, ag.x + lureOffX * (0.62 - 0.38 * lu), 10.5);
      ag.preyY = easeK(ag.preyY, ag.y + lureOffY * (0.5 - 0.4 * lu), 10.5);
      ag.preyVis = Math.max(0, 1.0 - Math.max(0, (lu - 0.68) / 0.32));
      ag.preyProg = 0.99;
    } else {
      if (ag.chompFlash < 0.02 && ag.preyProg > 0.5) {
        ag.preyVis = 0;
        ag.preyProg = 0;
        ag.chompFlash = 1.0;
        ag.huntCount++;
      }
      const cu = (u - 0.44) / 0.56;
      const easeOut = 1 - abyssQuintic(cu);
      targetVx = ag.dir * (0.30 + 0.34 * easeOut);
      targetJaw = Math.max(0.06, 1.0 - abyssQuintic(Math.min(1, cu * 2.4)) * 0.94);
    }
    if (ag.pt >= strikeDur) {
      ag.phase = 3;
      ag.pt = 0;
    }
  } else {
    // GLIDE continuously ALL THE WAY OFF-SCREEN before looping cleanly from the opposite side
    targetVx = ag.dir * 0.38;
    targetJaw = 0.08 + 0.08 * beatEnergy;
    ag.preyVis = 0;
    ag.preyProg = 0;
    const exitBound = 3.85;
    if (ag.x * ag.dir > exitBound) {
      ag.dir = -ag.dir;
      const h = abyssHash(ag.huntCount * 7.13 + ag.seed * 31.7 + 1.1);
      // Keep hunters in prime open-water corridor well clear of the bottom reef!
      ag.yBase = -0.04 + 0.48 * h;
      ag.x = -ag.dir * (exitBound - 0.06);
      ag.y = ag.yBase;
      ag.phase = 0;
      ag.pt = 0;
    }
  }

  ag.vx = easeK(ag.vx, targetVx, ag.phase === 2 ? 8.5 : 3.8);
  const wantVy = (targetY - ag.y) * 1.9;
  ag.vy = easeK(ag.vy, wantVy, 4.2);
  ag.x += ag.vx * dt;
  ag.y += ag.vy * dt;
  ag.jaw = easeK(ag.jaw, targetJaw, ag.phase === 2 ? 15.0 : 5.8);
}
