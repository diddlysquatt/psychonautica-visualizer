  {
    key: 'lattice', cont: ['er', 'fa'], name: 'LED 06', src: R_LATTICE, cost: 2.4, phoneCost: 1.7,
    fb: { zoom: 0.0018, rot: 0.0004, decay: 0.7, warp: 0.2, echo: 0.45, droste: 0, win: 0.75, key: 0.3, live: 0.5 },
    // Auto folds about one visit in six: 6 and 8 turn the starburst vertices into star mandalas
    syms: [0, 0, 0, 0, 0, 0, 0, 0, 6, 8, 5, 12], kalZoom: 0.7,
    auto: { kal: [0], kalCycle: false, kalZoom: 0.7, transitions: ['melt', 'portal'], notes: 'v12: calmer flight, LED programs, palette families and honeycomb reboots; 0 first (the protected look), 6/8/5 star mandalas best, 12/4/3 good; 16 busy, 2 plain' },
    init: (s) => {
      // compact honeycombs (finite cells and vertices) and paracompact ones whose vertices sit on the sphere at
      // infinity, where the LED tubes converge into endless starbursts
      const c = { L: LED6.rot([s[2] - 0.5, s[3] - 0.5, 0.3], s[1] * 6.283), er: 0.0055 + s[2] * 0.004, fa: 0.8 + s[3] * 0.5, hb: (s[0] * 7.31) % 1, fov: -0.8 - s[3] * 1.2, rip: 9, tgt: null, lt: null, roll: (s[2] - 0.5) * 0.1, faNow: 1, kAmp: 0 };
      // v12: the visit's own director (seeded stream): LED programs, palette families, honeycomb reboots, set pieces
      let sd = Math.floor((s[0] * 0.37 + s[1] * 0.63) * 2147483646) + 11;
      c.dr = () => { sd = (sd * 48271) % 2147483647; return sd / 2147483647; };
      latticeSetHC(c, Math.floor(s[0] * 8), s[1]);
      c.prog = Math.floor(c.dr() * LED6_PROGS); c.progB = c.prog; c.progT = 1; c.bars = 0;
      c.spread = 0.12; c.spreadNow = c.spread; c.hbT = c.hb; c.hbNow = c.hb;   // a visit opens in the classic look
      c.boot = 1; c.bootT = 1; c.reboot = 0; c.nextReboot = 24 + Math.floor(c.dr() * 16);
      c.ev = 0; c.evA = 0; c.evEnd = 0; c.nextEv = 12 + Math.floor(c.dr() * 20);
      c.log = { prog: 0, pal: 0, reboot: 0, ev: 0, sty: 0 };
      // v25 regions: each section of the song has its own lattice character (membrane tiling, bar ornament, ring ornament, colour
      // set, firing pattern). A new one arrives as a wave of light from the far distance and the world behind the wave is the new one
      { const a = 0; c.sty = [a, a]; c.sty0 = a;   // a visit opens in the classic look (region 0)
        c.front = -2; c.styBar = 0; }
      return c;
    },
    frame(V, F, dt) {
      const c = V.c, M = LED6, dr = c.dr || rand;
      if (c.lt === null) c.lt = V.trav;
      const dTr = clamp(V.trav - c.lt, 0, 0.5); c.lt = V.trav;
      // v12: the engine's beat surge of V.trav is averaged out (1.4 s), so the flight glides instead of lurching on every
      // beat, and it is slower: about a quarter of a cell per beat instead of a half
      const trR = dt > 0 ? dTr / dt : 0;
      c.trS = Number.isFinite(c.trS) ? c.trS + (Math.min(trR, 6) - c.trS) * (1 - Math.exp(-dt / 1.4)) : Math.min(trR, 6);
      // --- director: every 8 bars the next LED program fades in over a bar; every 16 bars a palette family; now and then
      // the honeycomb reboots (the lights go out from far to near, a new tiling boots up from near to far); rare set pieces
      if ((F.onBar || F.onSceneBar)) {
        c.bars++;
        if (c.bars % 8 === 0 && c.progT >= 1) {
          let n = Math.floor(dr() * (LED6_PROGS - 1)); if (n >= c.prog) n++;
          if (F.build > 0.3) n = 1;   // a build turns every diode into an equaliser
          if (n !== c.prog) { c.progB = c.prog; c.prog = n; c.progT = 0; c.log.prog++; }
        }
        // v24: every 16 bars the rail changes its way of moving: wander, a corridor of lined-up rings, a slalom; a build runs the corridor
        if (c.rail && (c.bars % 16 === 12 || F.onSection)) { c.rail.mode = [0, 0, 1, 2, 1][Math.floor(dr() * 5)]; c.open = dr() < 0.35 ? 1 : 0; }   // and now and then an open hall
        if (c.rail && F.build > 0.3) c.rail.mode = 1;
        if (c.bars % 16 === 4) { c.hbT += 0.18 + dr() * 0.3; c.spread = [0.12, 0.16, 0.22, 0.14][Math.floor(dr() * 4)]; c.log.pal++; }
        if (!c.reboot && c.bars >= c.nextReboot && F.build < 0.2) { c.reboot = 1; c.bootT = 0; c.nextReboot = c.bars + 32 + Math.floor(dr() * 32); c.log.reboot++; }
        if (!c.ev && c.bars >= c.nextEv && F.build < 0.2 && !c.reboot) { c.ev = 1 + Math.floor(dr() * 3); c.evEnd = c.bars + 4; c.nextEv = c.bars + 20 + Math.floor(dr() * 28); c.log.ev++; }
        if (c.ev && c.bars >= c.evEnd) c.evEnd = -1;
      }
      // Keep the opening district. Remember off-bar sections, even if the
      // previous wave is still crossing the room. Phones keep the bar cue.
      if (!MOBILE && F.onSection && c.bars > 0) c.districtDue = true;
      const barChange = (F.onBar || F.onSceneBar) && (F.onSection || c.bars - c.styBar >= 24);
      if ((barChange || c.districtDue) && c.front <= -1.5 && !c.reboot) {
        const hr = (Math.sin((c.log.sty + 1) * 12.9898 + c.hb * 78.233) * 43758.5453) % 1, h3 = Math.floor(Math.abs(hr) * 3) % 3;
        c.sty = [c.sty[1], (c.sty[1] + 1 + h3) % 4]; c.front = 9.5; c.styBar = c.bars; c.log.sty++;
        c.districtDue = false;
      }
      if (F.onDrop && !c.reboot && dr() < 0.5) { c.reboot = 1; c.bootT = 0; c.log.reboot++; }
      // Accents reach the strips even between bar lines. Fade the existing
      // ripple pattern in and out without advancing the program or palette.
      if ((F.onSection || F.onImpact) && c.bars >= 4) {
        c.accent = F.onImpact ? .6 + .4 * clamp(F.impactStrength || 0, 0, 1) : .68;
      }
      const dsLed = dt * S.speed;
      c.accentNow = ease(c.accentNow || 0, c.accent || 0, dsLed, .07 + .08 * (F.smooth ?? .75));
      c.accent = (c.accent || 0) * Math.exp(-dsLed / 1.15);
      c.progT = Math.min(1, c.progT + dsLed / 1.7);
      // the region front closes in from the far distance (about 7 s); once it has passed the camera the new region is the whole world
      if (c.front > -1.5) c.front -= dt * (1.15 + 0.5 * clamp(Number(F.levelS ?? F.level) || 0, 0, 1)) * S.speed; else { c.front = -2; c.sty[0] = c.sty[1]; }
      // reboot: lights fade out (far first), the new honeycomb is swapped in while dark, then boots up near to far
      if (c.reboot === 1) { c.boot = Math.max(0, c.boot - dt / 0.9); if (c.boot <= 0) { latticeSetHC(c, Math.floor(dr() * 8), dr()); c.reboot = 2; } }
      else if (c.reboot === 2) { c.boot = Math.min(1, c.boot + dt / 2.2); if (c.boot >= 1) c.reboot = 0; }
      const evOn = c.ev && c.evEnd >= 0 ? 1 : 0;
      c.evA += (evOn - c.evA) * (1 - Math.exp(-dt * (evOn ? 1.5 : 1)));
      if (!evOn && c.evA < 0.01) { c.ev = 0; c.evA = 0; }
      c.hbNow += (c.hbT - c.hbNow) * (1 - Math.exp(-dt / 5));
      c.spreadNow += (c.spread - c.spreadNow) * (1 - Math.exp(-dt / 4));
      const H = c.H;
      const msm = clamp(Number(S.motionSmooth) || 0, 0, 1), bassL = clamp(Number(F.bassS ?? F.bass) || 0, 0, 1), lvlL = clamp(Number(F.levelS ?? F.level) || 0, 0, 1);
      { const paceT = 0.5 + 0.25 * bassL * bassL + 0.15 * lvlL + 0.3 * clamp(F.build || 0, 0, 1) - 0.2 * clamp(F.breakdown || 0, 0, 1);
        if (!Number.isFinite(c.pace) || !Number.isFinite(c.paceV)) { c.pace = paceT; c.paceV = 0; }
        if (F.onKick) c.paceV += 7 * (0.6 + 0.4 * Math.min(1, F.kick || 0)) * (1 - 0.35 * msm);   // peaks about half a pace unit above the glide a fifth of a second later, then eases
        const w = 5.5 - 2 * msm, dd = c.pace - paceT, tmp = (c.paceV + w * dd) * dt, e = Math.exp(-w * dt);
        c.pace = clamp(paceT + (dd + tmp) * e, 0.3, 2.2); c.paceV = clamp((c.paceV - w * tmp) * e, -12, 12);
        // a twist about the gaze on every other bar (alternating sides) and a bigger one on a drop. v24: a target angle the roll
        // eases to through a critically damped spring (the old impulse jumped the roll rate); about 0.7 of the old size, the turns bank now
        if (!Number.isFinite(c.twT)) c.twT = 0;
        if ((F.onBar || F.onSceneBar) && c.bars % 2 === 0) c.twT += (c.bars % 4 === 0 ? 1 : -1) * (0.35 + 0.5 * lvlL) * (1 - 0.6 * msm) * 0.4;
        if (F.onDrop) c.twT += (c.twT >= (c.tw || 0) ? 1 : -1) * 0.9 * (1 - 0.6 * msm) * 0.4; }
      // v24 the ride. About half the old pace in cells, so a section takes about twice as long (a kick still surges it).
      const ds = c.trS * dt * H.dCell * 0.12 * c.pace + dt * 0.015 * S.speed;
      let L = c.L;
      const toCam = (X) => M.toBall(M.apply(M.inv(L), X));
      const moveTo = (X) => { const p = toCam(X), r = Math.hypot(p[0], p[1], p[2]); if (r > 1e-9) L = M.mul(L, M.boost(v3.norm(p), 2 * Math.atanh(Math.min(r, 0.999)))); };
      const spring = (x, v, tgt, w) => { const dd = x - tgt, tmp = (v + w * dd) * dt, e = Math.exp(-w * dt); return [tgt + (dd + tmp) * e, (v - w * tmp) * e]; };
      // zoom-in: the camera itself rides ahead along the rail (up to about 0.45 of a cell at 2.5), so it stays on the exact rail
      const zi = clamp(Math.log(Math.max(PTR.zoom || 1, 1)) / Math.log(2.5), 0, 1), Dz = 0.45 * H.dCell * zi * (2 - zi), look = 0.3 * H.dCell;
      // A section can land between two bars. Keep every segment already
      // under the eye or its gaze. The first unused exit is free to turn.
      if (!MOBILE && F.onSection) {
        latticeRoute(c, F);
        const R = c.rail;
        if (R && R.q.length === 2 && R.q[0].len - R.s > Dz + look * (1 + .85 * (c.sight || 0))) {
          latticePlot(H, R.q[1], { route: c.route, prev: R.q[0], camera: L });
          M.railTab(H, R.q[1]);
        }
      }
      if (!c.rail) {
        const f0 = H.faces[Math.floor(dr() * H.faces.length) % H.faces.length];
        c.rail = { q: [M.railMk(H, M.id(), f0, dr, 0)], s: 0, mode: 0 }; c.rail.s = 0.25 * c.rail.q[0].len;
        // set on arrival (lights are out at a reboot, and the first frame of a visit has no past): on the rail, looking along it
        moveTo(M.railAt(H, c, Dz, dr));
        const an = v3.norm(toCam(M.railAt(H, c, Dz + look, dr))), g0 = Math.acos(clamp(an[2], -1, 1));
        if (g0 > 1e-4) L = M.mul(L, M.rot(v3.cross([0, 0, 1], an), g0));
        c.bank = 0; c.bankV = 0; c.tw = c.twT || 0; c.twV = 0;
      }
      if (c.route) {
        const [here, next] = c.rail.q;
        const target = Math.min(here.cruise ?? 1, next?.cruise ?? 1);
        c.cruise = ease(c.cruise ?? 1, target, dsLed, .48 + .45 * msm);
        // See down the wall while sliding sideways. A short sight line
        // would swing the eye into the wall and back on every approach.
        const slide = here.route?.path === 'wall' || next?.route?.path === 'wall';
        c.sight = ease(c.sight || 0, slide ? 1 : 0, dsLed, .68);
      }
      M.railAdv(H, c, c.route ? (S.speed > 0 ? ds * c.cruise : 0) : ds, dr);
      moveTo(M.railAt(H, c, Dz, dr));
      c.roll += (((F.midS ?? F.mid) - 0.35) * 0.04 + PTR.x * 0.08 * PTR.inf - c.roll) * (1 - Math.exp(-dt * 0.4));
      { // the gaze turns into the path: it aims at the rail about a third of a cell ahead (the turn starts before the corner and ends
        // after it) through a short lag; it banks into the turn by the sideways lean of the rail further on (a critically damped spring)
        const sight = look * (1 + .85 * (c.sight || 0));
        const d = v3.norm(toCam(M.railAt(H, c, Dz + sight, dr))), ang = Math.acos(clamp(d[2], -1, 1));
        const d2 = v3.norm(toCam(M.railAt(H, c, Dz + 2.4 * look, dr))), lat = d2[0] - d[0] * v3.dot(d2, d);
        const turn = c.route ? .32 * Math.tanh(ang / .32) * (1 - Math.exp(-dt / (.19 + .08 * msm))) : ang * (1 - Math.exp(-dt / .16));
        if (ang > 1e-7 && (S.speed > 0 || !c.route)) L = M.mul(L, M.rot(v3.cross([0, 0, 1], d), turn));
        if (!Number.isFinite(c.bank)) { c.bank = 0; c.bankV = 0; c.tw = c.twT || 0; c.twV = 0; }
        const bk = spring(c.bank, c.bankV, clamp(-0.95 * lat, -0.42, 0.42), 3), tw = spring(c.tw, c.twV, c.twT || 0, 2.6);
        const dRoll = (bk[0] - c.bank) + (tw[0] - c.tw) + (c.roll * 0.5 + 0.04 * Math.sin(V.mt * 0.07)) * dt;
        c.bank = bk[0]; c.bankV = bk[1]; c.tw = tw[0]; c.twV = tw[1];
        if (Math.abs(dRoll) > 1e-9 && (S.speed > 0 || !c.route)) L = M.mul(L, M.rot([0, 0, 1], dRoll)); }
      const G = M.renorm(H, M.toBall([L[3], L[7], L[11], L[15]]));
      if (G) { L = M.mul(G, L); for (const s of c.rail.q) s.T = M.mul(G, s.T); }
      M.railSnap(H, c);
      c.L = L = M.orth(L);
      c.rip += dt * (2.4 + 3 * F.build) * S.speed;
      if (F.onKick) {
        c.rip = 0;
        c.kAmp = (0.45 + 0.3 * Math.min(1, F.kick)) * (0.3 + 0.7 * S.flashes) * (MOBILE ? 1 : 1.12);
      }
      // membranes thin out on a drop so the view bursts open, thicken through a build
      // v24: an open hall now and then: the membranes thin to about half for a stretch, so the far lattice shows deep and crisp
      c.openNow = (c.openNow || 0) + ((c.open || 0) - (c.openNow || 0)) * (1 - Math.exp(-dt / 2.5));
      c.faNow += ((1 + 0.5 * F.build - 0.5 * F.drop) * (1 - 0.5 * c.openNow) - c.faNow) * (1 - Math.exp(-dt * 1.2));
      V.m1 = new Float32Array([L[0], L[4], L[8], L[1], L[5], L[9], L[2], L[6], L[10]]);
      // v24: peak-hold of the eight bands for the ring instruments (hold 0.45 s, then fall at about a full scale in 1.6 s), 7 bits each
      if (!c.pk) { c.pk = new Array(8).fill(0); c.pkH = new Array(8).fill(0); }
      const lvA = BANDS.lv || [];
      for (let k = 0; k < 8; k++) { const x = clamp(Number(lvA[k]) || 0, 0, 1); if (x >= c.pk[k]) { c.pk[k] = x; c.pkH[k] = 0.45; } else if ((c.pkH[k] -= dt) < 0) c.pk[k] = Math.max(x, c.pk[k] - dt * 0.62); }
      const q7 = (k) => Math.round(clamp(c.pk[k], 0, 1) * 127), p7 = (a, b, d) => q7(a) + 128 * q7(b) + 16384 * (d < 0 ? 0 : q7(d));
      V.p1 = [c.HC[0] * 100 + c.HC[1] * 10 + c.HC[2] + .25 * c.accentNow, p7(0, 1, 2), p7(3, 4, 5), clamp(c.front, -2, 9.5) + 4 + 16 * (c.sty[0] + 4 * c.sty[1])];   // w: region front + 16 x the two region styles (the lens reads the visit's fov from uSeed.w)
      V.p2 = [c.rip, F.beat, c.fa * c.faNow, c.er]; // y: a light pulse runs along every LED strip once per beat
      const LL = latticeLens(V, c.fov);
      const tl = (k) => { const u = c.subs[((k - c.sty0 + 4) % 4 + c.psi) % c.subs.length]; return u[0] * 16 + u[1]; };   // each region style its own membrane tiling
      V.p3 = [tl(c.sty[0]) + 256 * tl(c.sty[1]), p7(6, 7, -1), Math.min(0.99, c.kAmp || 0) + 2 * Math.round(LL[1] * 400), c.hbNow + V.mt * 0.004]; // z: kick comet strength (fraction) + 2 x the wide lens amount (0..400)
      V.p4 = [L[3], L[7], L[11], L[15]];
      V.p5 = [L[12], L[13], L[14], Math.min(c.evA, 0.999) + 2 * (c.ev || 0)];   // w: set piece (amount + 2 x kind)
      // lights only: per-band onsets above the broadband onset, in four pairs (sub+bass .. high+air) for ledOn()
      const o = BANDS.on, om = (o[0] + o[1] + o[2] + o[3] + o[4] + o[5] + o[6]) / 7;
      // Give the local diodes a clearer attack without lifting the glass.
      const oq = (a, b) => clamp((Math.max(o[a], o[b]) - om) * (MOBILE ? 1 : 1.22), 0, 1);
      const pt = c.progT * c.progT * (3 - 2 * c.progT);
      // v20b neurons: a band pair's onset fires a pulse (rate-limited, so pulses stay apart); its age runs in half-edges of travel, faster when the music is loud
      if (!c.na) c.na = [9, 9, 9, 9];
      for (let k = 0; k < 4; k++) { c.na[k] = Math.min(7.99, c.na[k] + dt * S.speed * (1.5 + 0.9 * lvlL));
        if ((Math.max(o[2 * k], o[2 * k + 1]) > 0.45 || (k === 0 && F.onKick) || (k === 3 && (F.hat || 0) > 0.7)) && c.na[k] > 0.6) c.na[k] = 0; }
      const nP = (a, b) => Math.floor(clamp(a, 0, 7.99) * 128) + 1024 * Math.floor(clamp(b, 0, 7.99) * 128);
      V.m2 = new Float32Array([oq(0, 1), oq(2, 3), oq(4, 5), oq(6, 7), LL[0], nP(c.na[0], c.na[1]), nP(c.na[2], c.na[3]),
        c.progB * 8 + c.prog + Math.min(pt, 0.999), Math.round(c.boot * 63) + Math.min(0.99, c.spreadNow * 4)]);
      c.dbg = 'p' + c.prog + ' hc' + c.HC.join('') + ' ev' + c.ev + ' b' + c.boot.toFixed(2);
    }
  },
