// T3RM helpers. This code shares one scope with the engine and every other scene, so EVERY top-level name
// starts with "termcity". Randomness only through the engine's rand() / pick() (seeded in offline renders).

// The city's formations. kT: tube curvature (the city wraps round the avenue), kR: roll curvature (the street ahead
// rises and rolls back over your head), piv: how far ahead the roll starts (m), tw: twist along the tube (rad / m),
// fl: flare (the towers open outward with height). Every change between them is a smooth change of curvature, so
// the city bends from one into the next.
const termcityForms = [
  { n: 'canyon', kT: 0, kR: 1 / 700, piv: 380, tw: 0, fl: .000012 },
  { n: 'roll', kT: 0, kR: 1 / 230, piv: 210, tw: 0, fl: .000008 },
  { n: 'tube', kT: 1 / 170, kR: 1 / 3000, piv: 2400, tw: 0, fl: 0 },
  { n: 'spiral', kT: 1 / 150, kR: 1 / 3000, piv: 2400, tw: .0035, fl: 0 },
  { n: 'foldbox', kT: 0, kR: 1 / 170, piv: 170, tw: 0, fl: .00002 },
  { n: 'rolltube', kT: 1 / 240, kR: 1 / 200, piv: 240, tw: .0012, fl: .000006 },
  { n: 'bloom', kT: 0, kR: 1 / 1400, piv: 600, tw: 0, fl: .00005 }
];
// the fold-over journey bends the city tight around the camera, one of these each time: the street rolling up
// 220 m ahead and back over the top, the city wrapped into a tube, a tube that also rolls ahead, a twisting tube.
// The camera stays down inside it, among the tower faces, so everything in frame is close enough to read.
// (8 Dec, owner: "the center spiral thing is ruined... It used to be so good in the center where it was going and they
// would twist up"; "it goes to static on both sides... the thing where it's flipping around now in circles, the
// horizon just looks like this dirty thing going across") The 5-6 Dec ascent (static, the look back at the upside-down
// city, the roll-over) is gone: it had taken the fold-over journey's place. The fold-over is back as it was on 2 Dec.
// the heights of the elevated rails (one every 160 m along the city, 40 of them), as the shader works them out
function termcityH11(p) { p = (p * .1031) % 1; if (p < 0) p += 1; p *= p + 33.33; p *= p + p; return p % 1; }
const termcityFoldForms = [
  { kT: 0, kR: 1 / 220, piv: 220, tw: 0, fl: .000006 },
  { kT: 1 / 170, kR: 1 / 3000, piv: 2400, tw: 0, fl: 0 },
  { kT: 1 / 210, kR: 1 / 230, piv: 240, tw: .001, fl: .000004 },
  { kT: 1 / 160, kR: 1 / 3000, piv: 2400, tw: .003, fl: 0 }
];

// The camera's shots. h: height at zoom 1 (m), p: pitch, y: yaw (signed by the side of the avenue), f: lens,
// pf: how much height tilts the view down, x: how far toward a facade (signed by side), zk: how strongly zooming
// out lifts the camera. helpers glide between them.
const termcityShots = [
  { n: 'canyon', h: 36, p: 0, y: 0, f: 1, pf: 1, x: 0, zk: 1.45 },
  { n: 'vista', h: 170, p: -.04, y: .85, f: .85, pf: .2, x: 0, zk: .55 },
  { n: 'facade', h: 24, p: .08, y: .5, f: 1.1, pf: .6, x: 13, zk: 1.3 },
  { n: 'shaft', h: 90, p: -1.38, y: 0, f: .95, pf: 0, x: 0, zk: 1.1 },
  { n: 'lookup', h: 6, p: .82, y: .1, f: .85, pf: 0, x: 4, zk: 1.2 },
  // over the middle of the avenue looking down the road of flowing words, and up the street where it rolls skyward
  { n: 'street', h: 32, p: -.42, y: 0, f: .9, pf: .35, x: 0, zk: 1.2 },
  // (4 Dec) up at the height of the elevated rail, so a train crosses the avenue close by, just overhead
  { n: 'train', h: 40, p: .3, y: .12, f: .95, pf: 0, x: 0, zk: .35 },
  // (4 Dec) turned to look down a cross street: the travel glides to the next crossing and holds there
  { n: 'cross', h: 15, p: -.05, y: 1.5708, f: .95, pf: .25, x: 0, zk: .9 }
];
const termcityShotNames = termcityShots.map((s) => s.n);

function termcityInit(s) {
  const fi = [0, 1, 6][Math.floor(s[0] * 3) % 3]; // every visit starts in a readable formation
  const F0 = termcityForms[fi];
  const sch = Math.floor(s[1] * 5) % 5;
  const x0 = (s[3] - .5) * 6;
  const sh0 = [0, 5, 0][Math.floor(s[3] * 3) % 3];
  const S0 = termcityShots[sh0];
  return {
    form: fi, kT: F0.kT, kR: F0.kR, piv: F0.piv, tw: F0.tw, fl: F0.fl, formBars: 0,
    schA: sch, schB: sch, schT: 1,
    shot: sh0, sh: { h: S0.h, p: S0.p, y: 0, f: S0.f, pf: S0.pf, x: 0, zk: S0.zk }, shotSide: s[2] < .5 ? -1 : 1, shotBars: 0, prevShot: 0,
    impAge: 9, impS: 0,
    scr: 0, slip: 0, slipT: 0, slipSeed: 1 + Math.floor(s[2] * 90), col: 0, colT: 0, arms: 0,
    z: 1000 * s[2], lastTrav: null, flow: 40 * s[2], hatT: 50 * s[3], walk: 0, term: 30 * s[1],
    camX: x0, camXT: x0, yaw: 0, pitch: .03, lastBar: -1, bd: 0,
    // the fold-over journey: 0 none, 1 rising, 2 over the top, 3 dropping back in
    rise: 0, riseA: 0, riseBars: 0, riseBeat: 0, sinceRise: 12, riseP: 0,
    // towers that show and dissolve upward: phase 0 whole .. 1 gone, its target, the beat it began, which towers
    dis: 0, disT: 0, disMode: 0, disBeat: 0, disSeed: 1 + Math.floor(s[1] * 60), sinceDis: 6,
    // (4 Dec) night rain: its strength, eased, and its own clock; the close train and the cross street (eased)
    rain: s[0] > .7 ? 1 : 0, rainT: s[0] > .7 ? 1 : 0, rainC: 0, trainA: 0, crossA: 0, crossZ: null, trainZ: null, zcP: 0,
    railSide: -1,
    // (5 Dec) the Easter egg: about once a minute or two, for a few seconds, the near signs read STONED APE
    ape: 0, apeT: 0, apeNext: 45 + 50 * s[3]
  };
}

// a new shot: never the same twice in a row; the street, the overhead shaft and the canyon most often; the vista
// only where the city is open enough to see across it; the look up is a short visit that always ends looking down
function termcitySetShot(c, n) {
  if (n == null) {
    const F0 = termcityForms[c.form], open = F0.kT === 0 && F0.kR <= 1 / 600;
    do { n = pick([0, 0, 5, 5, 5, 3, 3, 3, 1, 2, 4, 6, 6, 7, 7]); if (n === 1 && !open) n = 5; } while (n === c.shot);
  }
  if (n === c.shot) return;
  c.prevShot = c.shot; c.shot = n; c.shotSide = rand() < .5 ? -1 : 1; c.shotBars = 0;
  // the cross street: how far ahead the next crossing is (its middle, at least 40 m on)
  if (n === 7) { const qz = c.z; c.crossZ = 80 * Math.ceil((qz + 40 - 8) / 80) + 8; }
  // the train: the travel glides to 45 m short of the next elevated rail (at least 30 m on) and nearly stops there
  if (n === 6) { const qz = c.z; c.trainZ = 160 * Math.ceil((qz + 75 - 8) / 160) + 8 - 45; }
  // looking down the road from over the middle of it: often the road ahead then rolls up and runs straight up
  if (n === 5 && !c.rise && termcityForms[c.form].kR < 1 / 300 && rand() < .55) { c.form = pick([1, 4, 1, 5]); c.formBars = 0; }
}
function termcitySetScheme(c, neon) { let n; do { n = neon ? pick([0, 1, 2, 3, 3, 4]) : pick([0, 1, 2, 4, 0, 1, 2]); } while (n === c.schB); c.schA = c.schT >= .5 ? c.schB : c.schA; c.schB = n; c.schT = 0; }
function termcitySetForm(c, n) {
  if (n == null) do { n = Math.floor(rand() * termcityForms.length); } while (n === c.form);
  c.form = n; c.formBars = 0;
  // a tube leaves no room for the vista: look down the street instead
  if (c.shot === 1 && (termcityForms[n].kT > 0 || termcityForms[n].kR > 1 / 600)) termcitySetShot(c, 5);
}
function termcityStartRise(c, beat) {
  c.rise = 1; c.riseBars = 0; c.riseBeat = beat; c.sinceRise = 0; c.riseP = 0;
  c.riseForm = Math.floor(rand() * termcityFoldForms.length);
  if (c.schB !== 0 && c.schB !== 2) termcityFoldScheme(c);
}
// the fold comes in the brightest neon schemes: mostly cyber (cyan, magenta, yellow), sometimes phosphor
function termcityFoldScheme(c) { let n; do { n = pick([2, 2, 2, 0]); } while (n === c.schB && n !== 2); c.schA = c.schT >= .5 ? c.schB : c.schA; c.schB = n; c.schT = 0; }
function termcityStartDissolve(c, beat) { c.disMode = 1; c.disBeat = beat; c.sinceDis = 0; c.disSeed = 1 + Math.floor(rand() * 60); }

// zoom as the engine will give it to the shader this frame (the offline harnesses only have PTR.zoom)
function termcityZoom(V) {
  try { if (typeof realmZoom === 'function') return realmZoom(V); } catch (e) { /* the harness has no engine */ }
  try { if (typeof PTR !== 'undefined' && PTR && Number.isFinite(PTR.zoom)) return PTR.zoom; } catch (e) { /* none */ }
  return 1;
}

// THE CAMERA. It is built in the flat city (before any bending), always inside the avenue corridor: |x| <= 17 m
// (the towers stand at 25 m or more), between 4.5 m and the fold's own ceiling, and behind the roll. Then the
// position and the view are carried through the tube bend into the bent world, so whatever shape the city takes,
// the camera is still in its avenue (the twist is counted from the camera, so it never turns a tower onto it).
// Zooming out lifts the camera (and pulls it back along the avenue when the fold leaves no more room above);
// zooming in moves it along its own line of sight and narrows the lens, never sideways.
function termcityCamera(c, z, kT, kR, piv, fl, kick) {
  const S = c.sh, sm = (a, b, x) => { const t = Math.min(1, Math.max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t); };
  const cl3 = (x, a, b) => Math.min(b, Math.max(a, x));
  const lz = Math.log2(Math.max(z, .05)), fr = cl3((1 - z) / .85, 0, 1), cl = sm(1, 2.5, z);
  const rR = 1 / Math.max(kR, 1e-4), rT = 1 / Math.max(kT, 1e-4);
  const cap = Math.max(12, Math.min(.85 * rR, .5 * rT));
  const wantH = Math.max(S.h, 1) * Math.pow(2, -(lz < 0 ? S.zk : .8) * lz);
  let camH = cl3(wantH, 4.5, cap);
  // the fold-over journey lifts the camera toward the fold's ceiling, whatever the zoom
  camH += (Math.max(camH, .42 * cap) - camH) * c.riseA;
  const xs = cl3(Math.log2(wantH / cap), 0, 3) * (1 - c.riseA);
  const pf = cl3(Math.log2(camH / 30) / 4.3 + .12 * xs, 0, 1) * S.pf * (1 - c.riseA);
  const pitch = cl3(c.pitch + S.p - .56 * pf, -1.42, 1.42);
  const yaw = c.yaw + S.y;
  // (5 Dec, owner: "larger field of view") every lens about a fifth wider
  // (6 Dec, owner: "when it looks left or right, it has a longer field of view") turned sideways the lens widens, up to
  // about a quarter wider looking straight down a cross street
  const sideW = 1 - .25 * Math.min(1, Math.abs(Math.sin(yaw)) * 1.15);
  const focal = sideW * .8 * (1 + (.78 - 1) * fr) * (1 + .55 * cl) * Math.pow(2, -.38 * xs) * Math.max(S.f, .3) * (1 - .12 * c.riseA);
  let x = cl3(c.camX + S.x, -17, 17), y = camH * (1 - .035 * kick), zc = -90 * xs;
  const capY = cap;
  y = cl3(y, 4.5, capY);
  const sy = Math.sin(yaw), cy = Math.cos(yaw), cp = Math.cos(pitch), spp = Math.sin(pitch);
  const fw = [sy * cp, spp, cy * cp];
  // zoom in: a dolly along the line of sight, stopped short of the avenue's walls, the street, the ceiling, the roll
  let s = 34 * cl;
  if (fw[0] > 1e-4) s = Math.min(s, Math.max(0, 12 - x) / fw[0]); else if (fw[0] < -1e-4) s = Math.min(s, Math.min(0, -12 - x) / fw[0]);
  if (fw[1] < -1e-4) s = Math.min(s, (y - 4.5) / -fw[1]); else if (fw[1] > 1e-4) s = Math.min(s, (capY - y) / fw[1]);
  if (fw[2] > 1e-4) s = Math.min(s, Math.max(0, piv - 120 - zc) / fw[2]);
  s = Math.max(0, s);
  x += s * fw[0]; y += s * fw[1]; zc += s * fw[2];
  // (5 Dec, owner: "the camera always flies through the trains (be a bit above or below, never through)"): near each
  // elevated rail (one every 160 m, 46 to 62 m up) the camera keeps well under it or well over it, on the side it was
  // on when it came near; it eases out of the way over the 100 m before the rail and back after it
  // (8 Dec, owner: "the trains are kind of getting cut off in parts too, and the camera still flies through the train
  // tracks all the time": it kept only 10 m under the rail, inside the 25 m round the lens where the rail and the trains
  // were cut away, so a rail passing overhead opened up round the camera. Now it keeps 18 m under or 20 m over, and the
  // shader cuts nothing beyond 7 m: the rail and its trains are always whole)
  {
    const fz = c.z + zc, kk = Math.floor((fz - 8) / 160 + .5), dz = fz - 8 - 160 * kk;
    const trk = ((kk % 40) + 40) % 40, yT = 46 + 16 * termcityH11(trk * 1.37 + .5);
    const w = 1 - sm(30, 100, Math.abs(dz));
    if (w < .01) c.railSide = y > yT + .5 ? 1 : -1;
    let side = c.railSide;
    if (side > 0 && yT + 20 > capY) side = -1;
    const yA = side < 0 ? Math.min(y, yT - 18) : Math.max(y, yT + 20);
    y += (yA - y) * w;
  }
  // the view: forward, and up turned with it
  const up = [-spp * sy, cp, -spp * cy];
  // into the bent world: the flare first (towers open outward with height), then the tube
  // (high up, the flare is held back: seen from above, towers leaning out are walls, and walls are streaks)
  const flU = fl / (1 + (y / 240) * (y / 240));
  const yy = Math.max(y, 0), f = flU * yy * yy, g = 1 + f / (1 + f / 1.5);
  const xb = x * g, r = rT - y, ph = xb / rT, sp = Math.sin(ph), cph = Math.cos(ph);
  const ro = [r * sp, rT - r * cph, zc];
  const R = (v) => [v[0] * cph - v[1] * sp, v[0] * sp + v[1] * cph, v[2]];
  return { ro, fw: R(fw), up: R(up), focal, fl: flU, flat: [x, y, zc], cap: capY, camH: y };
}

function termcityFrame(V, F, dt) {
  const c = V.c;
  const bass = F.bassS ?? F.bass ?? 0, mid = F.midS ?? F.mid ?? 0, tension = F.tensionS ?? F.tension ?? 0;
  const kickS = F.kickS ?? F.kick ?? 0, hit = F.hit ?? 0, hat = F.hat ?? 0, trav = V.trav || 0, spd = S.speed ?? 1;
  const big = F.onImpact && (F.impactStrength ?? 0) >= .45;
  const beat = F.beatClock ?? trav;

  // ---- snare: the tiers of the towers slip sideways (a fresh pattern each time), letters scramble into runes
  if (F.onHit) {
    c.scr = Math.max(c.scr, .5 + .4 * hit);
    if (c.slip < .08) c.slipSeed = 1 + Math.floor(rand() * 90);
    c.slipT = Math.max(c.slipT, .55 + .45 * hit);
  }
  c.scr = Math.max(c.scr * Math.exp(-dt / .11), .4 * tension * tension);
  c.slipT *= Math.exp(-dt / .16);
  c.slip += (c.slipT - c.slip) * (1 - Math.exp(-dt / .04));
  // ---- impact: COLLAPSE. Towers drop and spring back, a new formation, new colours (a wave of flipping, flaring
  // glyphs runs out through the city from the camera). After a rise, the impact is the drop back into the city.
  if (big) {
    c.colT = Math.max(c.colT, .5 + .5 * F.impactStrength);
    if (c.rise === 1 && c.riseBars < 3) termcityFoldScheme(c); else termcitySetScheme(c, F.impactStrength >= .8);
    c.impAge = 0; c.impS = .6 + .4 * F.impactStrength;
    // (a drop that comes before the camera is up does not cut the journey short: it plunges on the next phrase)
    if (c.rise === 2 || (c.rise === 1 && c.riseBars >= 3)) { c.rise = 3; c.riseBars = 0; termcitySetForm(c, pick([0, 6, 0])); termcitySetShot(c, pick([0, 5])); }
    else if (!c.rise) { termcitySetForm(c); if (F.impactStrength >= .6) termcitySetShot(c); }
    c.camXT = (rand() * 2 - 1) * 4;
  } else if (F.onSection) {
    // (during the fold-over a new section keeps to the full-strength neon schemes)
    if (c.rise === 1 || c.rise === 2) termcityFoldScheme(c); else termcitySetScheme(c, false);
    if (!c.rise) { termcitySetForm(c); termcitySetShot(c); }
    c.camXT = (rand() * 2 - 1) * 4;
    // (4 Dec) night rain comes and goes with the sections, about a third of them
    c.rainT = rand() < .35 ? 1 : 0;
    if (!c.rise && c.disMode === 0 && c.sinceDis >= 4) termcityStartDissolve(c, beat);
  }
  c.impAge = Math.min(c.impAge + dt, 9);
  // (9 Dec) time since the last kick: a bright line of characters runs up the street from the camera on each kick
  c.kAge = F.onKick ? 0 : Math.min((c.kAge ?? 9) + dt, 9);
  c.colT *= Math.exp(-dt / .5);
  c.col += (c.colT - c.col) * (1 - Math.exp(-dt / .1));
  const barI = F.barIndex ?? Math.floor(trav / 4);
  if (barI !== c.lastBar) {
    c.lastBar = barI; c.formBars++; c.shotBars++; c.riseBars++; c.sinceRise++; c.sinceDis++;
    // ---- the fold-over journey: up through the city (a lift on every beat), over the top where the street rolls
    // up and back overhead, then a plunge back down into a wide-open city
    // (pass 1 Dec, owner: the high curved view over the skyscrapers "just have that happen more often": at most once every
    // 12 bars on a build, and on a phrase after 20 bars without a build; it was 24 and 40)
    if (c.rise === 0 && c.sinceRise >= 12 && (tension > .3 || (F.onPhrase && c.sinceRise >= 20))) termcityStartRise(c, beat);
    else if (c.rise === 1 && c.riseBars >= 4) { c.rise = 2; c.riseBars = 0; }
    else if (c.rise === 2 && (c.riseBars >= 4 && (F.onPhrase || c.riseBars >= 6) && tension < .3)) { c.rise = 3; c.riseBars = 0; termcitySetForm(c, pick([0, 6, 0])); termcitySetShot(c, pick([0, 5])); }
    else if (c.rise === 3 && c.riseBars >= 2) c.rise = 0;
    // a look up is a short visit: after four bars the camera comes back down and looks down on the street
    if (c.shot === 4 && c.shotBars >= 4) termcitySetShot(c, 3);
    // shots change every 8 to 16 bars, so one view never lasts long
    else if (!c.rise && c.shotBars >= 8 && (F.onPhrase || c.shotBars >= 16)) termcitySetShot(c);
    // a high-energy phrase bends the city into another formation; so does a long stay in one
    if (!c.rise && F.onPhrase && tension < .3 && (((F.energy ?? 0) > .7 && rand() < .5) || c.formBars >= 16)) termcitySetForm(c);
    // towers dissolve upward now and then on a phrase, more often in a breakdown
    if (!c.rise && c.disMode === 0 && F.onPhrase && c.sinceDis >= (c.bd > .5 ? 4 : 12)) termcityStartDissolve(c, beat);
  }
  c.schT = Math.min(1, c.schT + dt / 1.4);

  // ---- the dissolve: a stepped climb on the beat (two bars), held two bars, then the towers build back (two bars)
  if (c.disMode) {
    const b = beat - c.disBeat;
    c.disT = b < 8 ? Math.floor(b + 1) / 8 : b < 16 ? 1 : b < 24 ? 1 - Math.floor(b - 15) / 8 : 0;
    if (b >= 25) { c.disMode = 0; c.disT = 0; }
  }
  c.dis += (c.disT - c.dis) * (1 - Math.exp(-dt / .12));

  // ---- the formation, eased; the build curls it in on itself, bass makes it breathe and opens the towers outward
  const Fm = c.rise === 1 || c.rise === 2 ? termcityFoldForms[c.riseForm || 0] : termcityForms[c.form], k = 1 - Math.exp(-dt / (c.rise === 3 ? .8 : 1.3));
  c.kT += (Fm.kT - c.kT) * k; c.kR += (Fm.kR - c.kR) * k; c.piv += (Fm.piv - c.piv) * k; c.tw += (Fm.tw - c.tw) * k; c.fl += (Fm.fl - c.fl) * k;
  const t2 = tension * tension;
  // (never tighter than a 160 m radius: the towers are built for a big city, a tight curl only crushes them)
  const kR = Math.min(1 / 160, c.kR * (1 + .2 * bass) + t2 / 260);
  const piv = Math.max(150, c.piv + (170 - c.piv) * Math.pow(tension, 1.3) - 12 * kickS);
  const kT = c.kT * (1 + .12 * bass);
  // the twist turns the city round the tube's axis, so it only means anything in a tube
  const tw = (c.tw + .002 * tension * Math.sin(trav * .25)) * Math.min(1, c.kT * 200);
  const fl0 = c.fl * (1 + 1.6 * bass) + .000012 * bass + .000006 * kickS;
  c.arms += (Math.min(1, kickS * 1.4 + (F.drop ?? 0) * .5) - c.arms) * (1 - Math.exp(-dt / .07));

  // ---- travel: 5.5 m per beat (V.trav surges on the beat); in a breakdown the camera glides on and looks around
  c.bd += (((F.breakdown ?? 0) > .5 ? 1 : 0) - c.bd) * (1 - Math.exp(-dt / 1.5));
  const dtr = c.lastTrav == null ? 0 : Math.max(0, Math.min(2, trav - c.lastTrav));
  c.lastTrav = trav;
  // (4 Dec) the close train and the cross street, eased in over about two seconds
  c.trainA += ((c.shot === 6 && !c.rise ? 1 : 0) - c.trainA) * (1 - Math.exp(-dt / 1.6));
  c.crossA += ((c.shot === 7 && !c.rise ? 1 : 0) - c.crossA) * (1 - Math.exp(-dt / 1.2));
  c.rain += (c.rainT - c.rain) * (1 - Math.exp(-dt / 2.2));
  c.rainC = (c.rainC + dt * (1 + .6 * (F.high ?? 0)) * spd) % 1000;
  // at the cross street the travel glides to the crossing and holds; beside the train it slows to half
  let mv = (dtr * 5.5 + dt * 9 * c.bd) * spd * (1 - c.crossA) * (1 - .85 * c.trainA);
  // (the target is held as a place in the city, so the camera's own moves while the shot glides in do not shift it)
  const left = (zt) => { const d = (((zt - c.z - (c.zcP || 0)) % 6400) + 6400) % 6400; return d > 3200 ? 0 : d; };
  if (c.shot === 7 && c.crossZ != null) mv += left(c.crossZ) * (1 - Math.exp(-dt / 1.1)) * spd;
  if (c.shot === 6 && c.trainZ != null) mv += left(c.trainZ) * (1 - Math.exp(-dt / 1.3)) * spd;
  c.z = (c.z + mv) % 6400;
  c.flow = (c.flow + dt * (5 + 20 * mid + 25 * kickS) * spd) % 36000;
  c.term = (c.term + dt * (1.2 + 3 * mid + 6 * kickS) * spd) % 4096;
  c.hatT = (c.hatT + dt * (.4 + 7 * hat) * spd) % 1000;
  c.walk = (c.walk + dt * spd) % 1000;
  // code walls scroll one line per beat, snapping onto it
  const fb = trav - Math.floor(trav), scroll = (Math.floor(trav) + Math.min(1, fb * 5) ** .5) % 4096;
  // ---- the look: drift across the avenue between sections, a slow weave; the build lifts your eyes to the fold
  c.camX += (c.camXT - c.camX) * (1 - Math.exp(-dt / 2.5));
  const pitchT = .03 + .05 * (c.kR > 1 / 300 ? 1 : 0) + .14 * tension - .02 * kickS;
  c.pitch += (pitchT - c.pitch) * (1 - Math.exp(-dt / .6));
  c.yaw = .06 * Math.sin(trav * .19) + .025 * Math.sin(trav * .51) * mid + .3 * c.bd * Math.sin(trav * .11);

  // ---- the rise, eased: up in a lift on every beat, a plunge back in on the drop
  if (c.rise === 1) c.riseP = Math.min(1, Math.floor(beat - c.riseBeat + 1) / 14);
  else if (c.rise === 2) c.riseP = 1;
  else c.riseP = 0;
  c.riseA += (c.riseP - c.riseA) * (1 - Math.exp(-dt / (c.rise === 3 || c.rise === 0 ? .55 : .3)));
  // ---- the Easter egg: about once every minute or two, for five seconds, the near signs read STONED APE
  c.apeNext -= dt;
  if (c.apeNext <= 0) { c.apeNext = 60 + 60 * rand(); c.apeT = 5; }
  c.apeT = Math.max(0, c.apeT - dt);
  c.ape += ((c.apeT > 0 ? 1 : 0) - c.ape) * (1 - Math.exp(-dt / .15));
  // the shot, glided: every number eases over about three seconds, so a change of shot is one long camera move;
  // over the top of the fold the camera looks up the rolling street and over it
  const S0 = termcityShots[c.shot], ks = 1 - Math.exp(-dt / 3);
  const tgt = { h: S0.h, p: S0.p, f: S0.f, pf: S0.pf, zk: S0.zk, y: S0.y * c.shotSide, x: S0.x * c.shotSide };
  if (c.rise === 1 || c.rise === 2) { tgt.p = c.rise === 2 ? .55 : .16; tgt.y = 0; tgt.x = 0; tgt.f = .85; tgt.h = Math.min(tgt.h, 40); }
  for (const k2 of ['h', 'p', 'f', 'pf', 'zk', 'y', 'x']) c.sh[k2] += (tgt[k2] - c.sh[k2]) * ks;

  const cam = termcityCamera(c, termcityZoom(V), kT, kR, piv, fl0, kickS);
  c.zcP = cam.flat[2];
  const schCode = c.schA * 8 + c.schB + .999 * c.schT;
  V.p1 = [c.z, kT, kR, piv];
  V.p2 = [tw, cam.fl, c.dis, c.term];
  V.p3 = [kickS, Math.min(1, c.scr), Math.min(1, c.slip), Math.min(1, c.col)];
  V.p4 = [scroll, c.flow, c.impAge, schCode];
  V.p5 = [c.disSeed, c.hatT, c.walk, c.arms];
  // uM1: slip seed, lens, rise, impact strength; uM2: the camera (forward, up, position) in the bent world
  // [2] the fold-over (the city lights up, the haze clears); [4] rain, [5] its clock, [6] the close train;
  // [7] the time since the last kick (the street's kick line); [8] the Easter egg (fraction; the whole part is a spare seed)
  const m1 = new Float32Array(9); m1[0] = c.slipSeed; m1[1] = cam.focal; m1[2] = c.riseA; m1[3] = c.impS; m1[4] = c.rain; m1[5] = c.rainC; m1[6] = c.trainA;
  m1[7] = c.kAge ?? 9; m1[8] = 4 + Math.min(.999, c.ape);
  const m2 = new Float32Array(9); m2.set(cam.fw, 0); m2.set(cam.up, 3); m2.set(cam.ro, 6);
  for (let i = 0; i < 9; i++) { if (!Number.isFinite(m1[i])) m1[i] = 0; if (!Number.isFinite(m2[i])) m2[i] = 0; }
  if (m2[0] === 0 && m2[1] === 0 && m2[2] === 0) m2[2] = 1;
  if (m2[3] === 0 && m2[4] === 0 && m2[5] === 0) m2[4] = 1;
  V.m1 = m1; V.m2 = m2;
  for (const p of [V.p1, V.p2, V.p3, V.p4, V.p5]) for (let i = 0; i < 4; i++) if (!Number.isFinite(p[i])) p[i] = 0;
}
