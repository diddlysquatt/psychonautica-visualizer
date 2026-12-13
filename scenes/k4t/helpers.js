// K4T helpers. Every top-level name starts with "k4t" (one shared scope with the engine and the other scenes).
// The shader draws a cat town at night seen side-on like a cut-open dolls house; this part turns the music into
// the events it needs:
//   three groups of hiding places; each kick opens one group (the one rested longest), the snare shuts the groups
//   that have been open long enough, the auto timer shuts the rest; no kicks for a while -> idle pops on a slow timer.
//   The camera walks right through one district at a time (houses, garden and street, shops, the club, rooftops)
//   and glides on to the next district at each new section of the song (or after a while without one).
//   A drop opens every lid at once and turns the lamps into mirror balls for a few bars; quiet passages put the
//   cats to sleep, turn the lights low and let the camera drift up over the roofs.
const k4tCW = 3, k4tPER = 2400; // column width in storeys; the world repeats every k4tPER columns (a multiple of 30)

// the shader's h21 (COMMON) in 32-bit floats, so the district order here matches the shader's
function k4tH(a, b) {
  const f = Math.fround, fr = x => f(x - Math.floor(x));
  let qx = fr(f(a * f(0.1031))), qy = fr(f(b * f(0.1031))), qz = qx;
  const dd = f(f(f(qx * f(qy + f(33.33))) + f(qy * f(qz + f(33.33)))) + f(qz * f(qx + f(33.33))));
  qx = f(qx + dd); qy = f(qy + dd); qz = f(qz + dd);
  return fr(f(f(qx + qy) * qz));
}
// the district kind of district sb (mirrors kDKind): each lap of five has the five kinds in an order of its own
function k4tDKind(sb, hs) {
  const lap = Math.floor(sb / 5), i = sb - lap * 5;
  return ((i * (1 + Math.floor(hs(lap, 71) * 4)) + Math.floor(hs(lap, 72) * 5)) % 5 + 5) % 5;
}
// which building a column is in (mirrors kDistrict): [kind 0 house 1 street 2 shop 3 club 4 flat roof, column inside,
// width, id, district kind]
function k4tDistrict(col, hs) {
  const sb = Math.floor(col / 6), i = col - sb * 6, dk = k4tDKind(sb, hs);
  let D = [0, i % 3, 3, sb * 3 + Math.floor(i / 3)];
  if (dk === 1) D = [1, i, 6, sb * 3];
  if (dk === 2) D = [2, 0, 1, sb * 7 + i];
  if (dk === 3) D = i < 4 ? [3, i, 4, sb * 3] : [1, i - 3, 6, sb * 3 + 1];
  if (dk === 4) D = [4, i % 2, 2, sb * 3 + Math.floor(i / 2)];
  D.push(dk);
  return D;
}

function k4tInit(s) {
  const col = Math.floor(s[0] * 400) * 6; // the camera starts at the left wall of a district
  return {
    camX: col * k4tCW + 1.2 + s[1] * 0.4, camY: 0.8, spd: 0.16, lt: -1, glide: 0, dAge: 0,
    ao: [9, 9.5, 10], ac: [8, 8.5, 9], kn: [Math.floor(s[2] * 50), Math.floor(s[3] * 50), 7],
    kAge: 9, idleT: 0.6, sAge: 9, sn: Math.floor(s[1] * 60), walk: s[2] * 30, pace: s[2] * 30, runTime: 0, sway: 0, leapAge: 1, sq: 0, dropL: 0, hatLag: 0, hatLight: 0,
    hc: 0, hatUp: 0, near: s[3] * 400, quiet: 0, disco: 0, zm: 1, club: 0, m1: new Float32Array(9), m2: new Float32Array(9), dbg: 0
  };
}

// open one group now (the one closed and rested longest); returns true if a group opened
function k4tOpen(c, all) {
  if (all) { for (let g = 0; g < 3; g++) { c.ao[g] = 0; c.kn[g] = (c.kn[g] + 1) % 997; } return true; }
  let best = -1, bestA = -1;
  for (let g = 0; g < 3; g++) {
    const shut = c.ac[g] < c.ao[g];
    if (shut && c.ac[g] > 0.2 && c.ao[g] > 1.6 && c.ao[g] > bestA) { best = g; bestA = c.ao[g]; }
  }
  if (best < 0) return false;
  c.ao[best] = 0; c.kn[best] = (c.kn[best] + 1) % 997;
  return true;
}

// the height the camera wants at world x: through a house from the ground floor up and back, the shop floor,
// the dance hall, the street, the roofs of the rooftop district; folded: the middle of a lit room or the pavement
// how close the camera comes in each district (the house rooms are framed right at 1; outside it moves in so the
// cats are a good size)
function k4tCamZ(D) {
  return [1.15, 1.6, 1.5, 1.65, 1.65][D[0]]; // 10 Dec: a little closer on the cats everywhere
}
function k4tCamY(x, D, folded, quiet) {
  const col = Math.floor(x / k4tCW);
  let y = 0.62, roof = 3.4;
  if (D[0] === 0) {
    const t = Math.min(1, Math.max(0, (D[1] * k4tCW + (x - col * k4tCW)) / (D[2] * k4tCW)));
    const sn = Math.sin(Math.PI * t);
    y = 0.8 + 1.55 * sn * sn;
    if (folded) y = Math.floor(y - 0.1) + 0.42;
  }
  if (D[0] === 1) y = folded ? 0.3 : 0.5; // the street: pavement kittens low, the ledge cats on the fronts high
  if (D[0] === 2) { y = folded ? 0.42 : 0.3; roof = 3.4; }
  // Keep a fold on the lit floor and the booth stripe when the dancers curl up.
  if (D[0] === 3) { y = folded ? 0.33 : 0.5; roof = folded ? y : 0.8; }
  if (D[0] === 4) y = 3.34;
  return y + (Math.max(y, roof) - y) * quiet * 0.8;
}

function k4tFlashes() { // the viewer's flashes setting as 0..1 (as merc reads it)
  let v = 0.8;
  try { v = typeof E !== 'undefined' && E && Number.isFinite(E.flashes) ? E.flashes : (typeof S !== 'undefined' && Number.isFinite(S.flashes) ? S.flashes : 0.8); } catch (e) { v = 0.8; }
  return Math.min(1, Math.max(0, v / 0.8));
}

function k4tFrame(V, F, dt) {
  const c = V.c, sp = S.speed ?? 1, d = Math.max(0, dt || 0) * sp;
  const bpm = F.bpm || 0, conf = F.conf || 0;
  const beat = bpm > 40 && conf > 0.25 ? Math.min(1, Math.max(0.3, 60 / bpm)) : 0.5;
  // clocks of the three groups
  for (let g = 0; g < 3; g++) { c.ao[g] = Math.min(c.ao[g] + d, 60); c.ac[g] = Math.min(c.ac[g] + d, 60); }
  // a group left open too long shuts by itself
  for (let g = 0; g < 3; g++) if (c.ac[g] > c.ao[g] && c.ao[g] > 1.55) c.ac[g] = 0;
  // the snare shuts every group that has been open long enough, every cat up strikes its other pose,
  // and every light changes colour across the whole frame
  if (F.onHit) {
    for (let g = 0; g < 3; g++) if (c.ac[g] > c.ao[g] && c.ao[g] >= 0.62) c.ac[g] = 0;
    c.sn = (c.sn + 1) % 4096; c.sAge = 0;
  }
  c.sAge = Math.min(c.sAge + d, 9);
  // the kick pops a third of the hiding places; a big arrival or a drop opens every lid at once and turns the
  // lamps into mirror balls for a few bars
  const big = (F.onImpact && (F.impactStrength || 0) >= 0.6) || F.onDrop;
  if (big) { k4tOpen(c, true); c.dropL = 1; c.quiet = 0; }
  else if (F.onKick) k4tOpen(c, false);
  if (F.onKick || big) { c.kAge = 0; c.idleT = 0; }
  c.kAge = Math.min(c.kAge + d, 60);
  // no kicks for a while (quiet passage, no music): pops on a slow timer, and the timer shuts them too
  if (c.kAge > 1.6) {
    c.idleT += d;
    if (c.idleT > (F.silent ? 1.35 : 1.05)) { c.idleT = 0; k4tOpen(c, false); }
  }
  c.dropL = Math.max(0, c.dropL - d / (8 * beat));
  // the hi-hats step the fairy lights, bunting and neon along (a counter on each rising edge of the hat envelope)
  const hat = F.hat || 0;
  if (!c.hatUp && hat > 0.3) { c.hatUp = 1; c.hc = (c.hc + 1) % 4096; c.hatLag++; }
  else if (c.hatUp && hat < 0.18) c.hatUp = 0;
  // The wall follows the same steps, easing the gap to the next row even across a counter wrap.
  const smooth = F.smooth ?? 0.75;
  c.hatLag = ease(Math.min(2, c.hatLag), 0, d, 0.065 + 0.05 * smooth);
  const lit = Math.min(1, hat * 3);
  c.hatLight = ease(c.hatLight, lit, d, lit > c.hatLight ? 0.06 + 0.04 * smooth : 0.24);
  // walking clock in beats (the walkers step in time); a slow walk in silence
  if (c.lt < 0) c.lt = V.trav;
  const dtr = Math.max(0, Math.min(1, V.trav - c.lt)); c.lt = V.trav;
  c.walk = (c.walk + Math.max(dtr, d * 0.9)) % 4000;
  // quiet passages (low loudness, breakdowns, silence) and the disco level (loud sections, the drop)
  const en = F.energyS ?? F.energy ?? 0.5;
  const qt = c.dropL > 0.05 ? 0 : (F.silent ? 1 : Math.min(1, Math.max(F.breakdown || 0, (0.3 - en) / 0.18)));
  c.quiet = ease(c.quiet, qt, dt || 0, c.dropL > 0.3 ? 0.25 : 1.2); // the drop pulls the camera straight back down
  const dt2 = Math.min(1, Math.max(c.dropL, (en - 0.55) / 0.3 + (F.build || 0) * 0.3));
  c.disco = ease(c.disco, dt2, dt || 0, 0.6);
  // the camera: a walking pace through the district that follows the tempo; at a new section (or after a long
  // stay) it glides on to the start of the next district
  let folded = false;
  try { folded = typeof effectiveSym === 'function' && effectiveSym(V) > 0; } catch (e) { folded = false; }
  c.dAge += d;
  const span = 6 * k4tCW;
  if ((F.onSection && c.dAge > 6) || c.dAge > 50) {
    const nx = (Math.floor(c.camX / span) + 1) * span, nD = k4tDistrict(((Math.floor(nx / k4tCW) % k4tPER) + k4tPER) % k4tPER, k4tH);
    c.glide = nx + (nD[0] === 3 ? 4.6 : 1.0); c.dAge = 0;
  }
  // (10 Dec: the walk and the glide are both slower, he asked for a slower pan)
  const here = k4tDistrict(Math.floor(c.camX / k4tCW), k4tH);
  const tgt = (bpm > 40 && conf > 0.25 ? 0.1 * Math.min(1.4, Math.max(0.6, bpm / 120)) : 0.08) * (1 - 0.35 * (F.breakdown || 0)) * (folded ? 0.4 : 1) * (k4tCamZ(here) > 1.62 ? 0.6 : 1);
  if (c.glide > 0) {
    const left = c.glide - c.camX;
    if (left <= 0.05) c.glide = 0;
    else c.spd = ease(c.spd, Math.min(1.3, 0.25 + left * 0.35), dt || 0, 0.9);
  } else c.spd = ease(c.spd, tgt, dt || 0, 1.5);
  c.camX = (c.camX + c.spd * d) % (k4tPER * k4tCW);
  // inside a district the walk stops short of its end, waiting for the next section
  const endX = (Math.floor(c.camX / span) + 1) * span - 1.6;
  if (c.glide === 0 && c.camX > endX) c.camX = endX;
  const cell = Math.floor(c.camX / k4tCW), district = k4tDistrict(cell, k4tH);
  c.camY = ease(c.camY, k4tCamY(c.camX, district, folded, c.quiet), dt || 0, c.glide > 0 ? 0.9 : (c.dropL > 0.3 ? 0.3 : 1.6));
  c.zm = ease(c.zm, k4tCamZ(district), dt || 0, 1.2);
  c.club = ease(c.club, district[0] === 3 ? 1 : 0, d, 1.5);
  // the near strip (fences, lamp posts, bunting) slides past faster than the town
  c.near = (c.near + c.spd * d * 1.6) % 800;
  // the bass squashes and stretches the buildings (moves eased: attack ~80 ms, release ~250 ms)
  const bass = Math.min(1, Math.max(0, (F.bassS ?? F.bass ?? 0) * 0.6 + (F.subS ?? F.sub ?? 0) * 0.4));
  c.sq = ease(c.sq, bass, dt || 0, bass > c.sq ? 0.07 + 0.05 * (F.smooth ?? 0.75) : 0.22);
  V.p1 = [cell, c.camX - cell * k4tCW, c.camY, beat];
  V.p2 = [c.ao[0], c.ao[1], c.ao[2], c.sAge];
  V.p3 = [c.ac[0], c.ac[1], c.ac[2], c.sn];
  V.p4 = [c.kn[0], c.kn[1], c.kn[2], c.walk];
  V.p5 = [c.sq, c.dropL, c.hatLight * (S.dose ?? 1), c.dbg || 0];
  c.m1[0] = c.hc; c.m1[1] = c.near; c.m1[2] = c.quiet; c.m1[3] = c.disco; c.m1[4] = k4tFlashes(); c.m1[5] = c.zm; c.m1[6] = folded ? 1 : 0;
  c.m1[7] = c.club;
  c.m1[8] = (c.hc + 8 - c.hatLag) % 8;
  // Pause each travelling act at rest so a curled kitten stays put.
  const active = Math.max(0, Math.min(1, (.5 - c.quiet) * 6));
  const stride = Math.max(dtr, d * .9) * active;
  c.pace = (c.pace + stride) % 4000;
  c.runTime = (c.runTime + d * active) % 36000;
  c.m2[0] = c.pace;
  c.m2[1] = c.runTime;
  const mid = Math.min(1, Math.max(0, F.midS ?? F.mid ?? 0));
  c.sway = ease(c.sway, mid, d, mid > c.sway ? .07 + .06 * smooth : .24);
  if (F.onKick && c.leapAge >= .36 && d > 0) c.leapAge = 0;
  c.leapAge = Math.min(.36, c.leapAge + d);
  const jump = c.leapAge / .36;
  c.m2[2] = c.sway;
  c.m2[3] = 4 * jump * (1 - jump) * active;
  V.m2 = c.m2;
  V.m1 = c.m1;
}
