  {
    key: 'klnn', cont: ['S', 'R', 'e', 'sa'], name: 'KLNN', src: R_KLNN, cost: 2.4, phoneCost: 4.2, kalZoom: 0.72, evolves: true,
    fb: { zoom: 0.0015, rot: 0, decay: 0.2, warp: 0.04, echo: 0.04, droste: 0, win: 0, key: 0.2 }, syms: [0, 0, 0, 0, 3, 4, 5, 6, 6, 8, 12, 12, 16],
    auto: { kal: [6, 8, 0, 12, 4, 5, 16, 3], kalCycle: true, kalZoom: 0.72, transitions: ['vortex', 'kaleido'], bars: 32, tier: 2, kind: '3d',
      notes: 'v28: a camera director (cruise, arrival at a crossing, rise over the lattice, plunge or climb down a shaft) and districts that rebuild the lattice from the vanishing point on sections' },
    init: (s) => ({
      box: KLNN_BOX[Math.floor(s[0] * KLNN_BOX.length)], S: 0.66 + s[1] * 0.16, R: 0.86 + s[2] * 0.2, e: 0.04 + s[3] * 0.05,
      hu: s[0] * 0.3 - 0.15, wk: s[3] < 0.7 ? 0 : 1, hd: s[2] < 0.5 ? 1 : -1, w: null, lt: null, fw: null, bl: null, sj: 0, roll: 0,
      // structure family (twist / shifted inversion), spatial drift of the architecture, palette pair
      kv: klnnFamily(Math.floor(s[0] * KLNN_BOX.length), (s[1] * 7.31 + s[3] * 3.17) % 1), sa: 0.035 + s[1] * 0.05, ph: s[3] * 6.28,
      pi: Math.floor(s[2] * 8) % 8, pn: klnnNextPal(Math.floor(s[2] * 8) % 8, (s[1] * 3.7 + s[0]) % 1), pm: 0, pgo: 0,
      // camera shots: the visit opens on a seed-chosen composition, not always the centred nave
      shot: [0, 1, 2, 0][Math.floor(((s[0] * 5.13 + s[2] * 2.71) % 1) * 4)], ks: 0,
      // v28 director: mode 0 cruise, 1 arrival (glide into a crossing, stop, look around), 2 sprint (a loud stretch: a rush down the
      // nave), 3 shaft (plunge or climb); bars left in the mode; travel speed; the district being built
      fam: 0, famN: 0, fT: 0, fLast: 0, snC: 0, hv: 0, hvN: 0,
      mode: 0, mB: 3 + Math.floor(s[1] * 3), spd: 1, spd1: 1, launch: 0, dist: Math.floor(s[3] * 5) % 5, Sold: null, snT: 9, snSide: 1, orb: 0,
      hsty: Math.floor(((s[1] * 4.7 + s[3] * 1.3) % 1) * 6), asp: KLNN_ASP[Math.floor(((s[2] * 3.3 + s[0] * 7.1) % 1) * 3)], sn: 0, ht: 0, fl: 0, lastBar: -1
    }),
    frame(V, F, dt) {
      const c = V.c;
      dt = Math.max(dt || 0, 0);
      if (!c.w) c.w = klnnWalker(c.box, c.hd);
      const w = c.w;
      if (c.kv === undefined) c.kv = 0;
      if (c.hv === undefined) { c.hv = 0; c.hvN = 0; }
      if (c.shot === undefined) c.shot = 0;
      if (c.Sold === null || c.Sold === undefined) c.Sold = c.S;
      if (c.Rt === undefined) { c.Rt = c.R; c.et = c.e; c.saT = c.sa; }
      const BL0 = (BANDS && BANDS.lv) || [0, 0, 0, 0, 0, 0, 0, 0];
      // envelopes: lights may snap, geometry and camera only follow these smoothed versions
      const env = (v, x, a, r) => v + (x - v) * (1 - Math.exp(-dt / (x > v ? a : r)));
      c.ks = env(c.ks || 0, F.kick || 0, 0.08, 0.3);
      c.sn = env(c.sn || 0, F.hit || 0, 0.02, 0.28);
      c.hi = env(c.hi || 0, F.high || 0, 0.05, 0.3);
      // per-band envelopes for geometry: sub+bass breathe the big forms, the mids drive the linework
      c.bs = env(c.bs || 0, 0.65 * (F.bass || 0) + 0.35 * (BL0[0] || 0) * (BL0[1] || 0), 0.12, 0.35);
      c.md = env(c.md || 0, 0.5 * (F.mid || 0) + 0.5 * (BL0[2] || 0) * (BL0[3] || 0), 0.05, 0.25);
      // a slower kick envelope for geometry and the camera's step on the beat (attack 90 ms, release 350 ms)
      c.kc = env(c.kc || 0, F.kick || 0, 0.09, 0.35);
      const build = F.build || 0, bdn = F.breakdown || 0, bconf = clamp(F.beatConf ?? 0.6, 0, 1);
      const dropEdge = F.onDrop || ((F.drop || 0) > 0.85 && (c.prevDrop || 0) < 0.5); c.prevDrop = F.drop || 0;
      const imp = F.onImpact ? (F.impactStrength ?? 0.5) : 0;
      // the next palette always comes from the other temperature family, so a visit swings between warm and cool
      const newPal = () => { const P = KLNN_FPAL[c.fam]; c.pn = P ? P[P[0] === c.pi ? 1 : 0] : klnnNextPal(c.pi, rand()); };
      // v29 a new fractal family, chosen as a slow sweep starts (a section, or the 16-bar palette turn) and built by its front:
      // the rose nave is home (at least 12 bars there first); a visit to another family lasts at least 10 bars, then goes home
      // or on to another family, never the same one twice running
      const famPick = () => {
        if (c.famN !== c.fam) return;
        // the five others come round in a shuffled order, so a song sees all of them before any returns
        const other = (x) => {
          if (!c.fBag || !c.fBag.length) c.fBag = KLNN_ROT.filter((g) => g !== x);
          const g = c.fBag.splice(Math.floor(rand() * c.fBag.length), 1)[0];
          return g === x ? other(x) : g;
        };
        let f = c.fam;
        // v29b: the nave holds at least 32 s; a visit elsewhere lasts about 20 to 26 s and always comes home (never two others running)
        if (c.fam === 0) { if (c.fT >= 32 && rand() < 0.8) f = other(0); }
        else if (c.fT >= 20) f = 0;
        // v29c: home comes back as another of its variations (classic, pointed vaults, domed, filigree), and a long stay at home
        // can turn to another variation on a section too, so the nave is never the same twice running
        const hvNext = () => { if (c.hv !== 0 && rand() < 0.4) return 0; let h; do { h = Math.floor(rand() * KLNN_HVP.length); } while (h === c.hv); return h; };
        if (f === c.fam) { if (c.fam === 0 && c.fT >= 16 && rand() < 0.35) c.hvN = hvNext(); return; }
        if (f === 0) c.hvN = hvNext();
        c.famN = f; c.fT = 0; c.kv = 0;
        // the camera turns to a new subject as the new family is built (a lookout holds and lets it arrive in front of it)
        if (c.mode !== 1 && c.mode !== 2) nextShot(true);
        const P = KLNN_FPAL[f]; c.pn = P ? P[Math.floor(rand() * 2)] : klnnNextPal(c.pi, rand());
      };
      const pickFrom = (list, bold) => { let n, k = 0; do { n = list[Math.floor(rand() * list.length)]; k++; } while ((n === c.shot || (bold && n === 0)) && k < 12); c.shot = n; };
      const nextShot = (bold) => pickFrom(c.mode === 1 ? KLNN_LOOK : KLNN_CRUISE, bold);
      // a new structure family (the lattice itself morphs over a few seconds): trumpets and feathers need boxes 2/3 for 2
      const famOK = (f) => f < 2 || c.box === KLNN_BOX[2] || c.box === KLNN_BOX[3];
      // v28b: the rose-window nave (family 0) is home: a visit to the trumpets or rosettes is a short excursion that comes back
      const newFam = () => { if (c.fam || c.famN) { c.kv = 0; return; } if (c.kv !== 0 && rand() < 0.7) { c.kv = 0; return; } let f; do { f = Math.floor(rand() * 3); } while (f === c.kv || !famOK(f)); c.kv = f; };
      // v28 a new district: the inversion size is rebuilt by the palette's sweep front (far first, the camera's bay last), the rims,
      // disc thickness and drift glide to the district's own; fast = an impact (0.8 s sweep), else a section (4 s)
      const startDist = (fast) => {
        if (c.pgo) { c.distPend = Math.max(c.distPend || 0, fast ? 2 : 1); return; }
        let d; do { d = Math.floor(rand() * KLNN_DIST.length); } while (d === c.dist);
        c.dist = d; const D = KLNN_DIST[d], j = rand() - 0.5;
        c.Sold = c.S; c.S = clamp(D[0] + 0.03 * j, 0.62, 0.85); c.Rt = D[1] + 0.04 * j; c.et = D[2]; c.saT = D[3];
        c.pgo = fast ? 2 : 1; c.pm = 0; if (!fast) famPick(); if (c.kv !== 0 ? rand() < 0.8 : rand() < 0.25) newFam();
      };
      if (c.kf === undefined) c.kf = c.kv;
      c.fT = (c.fT || 0) + dt;
      // ---- the director: what the camera is doing, and why ----
      const setMode = (m, bars) => {
        const was = c.mode; c.mode = m; c.mB = bars; c.mAge = 0;
        if (was === 1 && m !== 1) c.launch = 1;            // leaving a lookout: the camera pushes off
        if (m === 1) { c.arrived = 0; c.orbS = rand() < 0.5 ? -1 : 1; pickFrom(KLNN_LOOK, true); }
        else if (was === 1) pickFrom(KLNN_CRUISE, false);
        if (m === 2) pickFrom([0, 1, 2], false);
        if (m === 3) w.force = rand() < 0.62 ? -1 : 1;
      };
      const nextMode = () => {
        // v28b: held, composed views are the main state; travel is the short connecting move between them
        if (c.mode !== 0) { setMode(0, 2 + Math.floor(rand() * 3)); return; }
        const r = rand();
        // no lookout while the music winds up (the camera rides the build instead); a sprint only when the music is loud
        if (r < 0.66 && build < 0.3) setMode(1, 6 + 2 * Math.floor(rand() * 2));
        else if (r < 0.8 && (F.energyS ?? F.levelS ?? 0) > 0.55) setMode(2, 2);
        else setMode(3, 4);
      };
      const bi = (F.sceneBarIndex ?? F.barIndex) | 0;
      if ((F.onBar || F.onSceneBar) && bi !== c.lastBar) {
        c.lastBar = bi; c.mAge = (c.mAge || 0) + 1; 
        if (--c.mB <= 0) nextMode();
        // a new shot every 4 bars: the next flight composition, or in a lookout the next view
        else if (bi % 4 === 0 && build < 0.3 && c.mode !== 2) nextShot(false);
        if (bi % 16 === 8 && c.pgo === 0 && c.pm < 0.05) { c.pgo = 1; famPick(); }
        // a visit to another family ends on its own after about 21 s (the way home is the same 4 s sweep)
        else if (c.fam !== 0 && c.famN === c.fam && c.pgo === 0 && (c.fT || 0) >= 21) { c.pgo = 1; c.pm = 0; famPick(); }
        if (c.eclB > 0) c.eclB--;
        if (bi % 32 === 24 && rand() < 0.3) newFam();
        // rare phrase surprise (not in a build): an eclipse (two bars where the stone goes dark and only the neon burns)
        if (bi % 16 === 0 && build < 0.3 && rand() < 0.14) c.eclB = 2;
      }
      // a section of the music: a new district, and the camera changes what it is doing
      if (F.onSection && !imp) {
        startDist(false);
        if ((c.mAge || 0) >= 3) nextMode();
      }
      // a build ends a lookout: the camera gets going toward the arrival
      if (c.mode === 1 && build > 0.45) setMode(0, 8);
      // a breakdown dims the stone less than a full eclipse, retaining the glass in a fold
      if (bdn > 0.5) c.bdH = 1;
      else if (c.bdH && bdn < 0.3) c.bdH = 0;
      c.impCd = Math.max(0, (c.impCd || 0) - dt);
      if (dropEdge || (imp >= 0.45 && c.impCd <= 0)) {
        // the inversion leaps on an arrival through a spring (the architecture transforms in ~0.4 s, never in one frame), a new
        // district sweeps in fast from the vanishing point, the rims flare, the camera takes a bold new shot or pushes off
        const big = dropEdge || imp >= 0.72;
        c.fl = big ? 1 : 0.6; c.sjT = (rand() < 0.5 ? -1 : 1) * (big ? 0.018 + rand() * 0.022 : 0.012 + rand() * 0.01);
        c.bdH = 0; c.impCd = 3;
        // a lookout holds its subject through an impact (the window bursts open in front of the camera); travel takes a bold new shot
        if (c.mode !== 1) nextShot(true);
        c.launch = Math.max(c.launch || 0, big && c.mode !== 1 ? 0.6 : 0);
        if (c.pgo) { if (c.famN === c.fam) c.pgo = 2; c.distPend = 2; } else startDist(true);
      } else if (imp > 0) { c.fl = Math.max(c.fl || 0, 0.45); c.sjT = (rand() < 0.5 ? -1 : 1) * 0.01; }
      c.kf1 = ease(c.kf1 ?? c.kf, c.kv, dt, 0.6); c.kf = ease(c.kf, c.kf1, dt, 0.6);
      const eT = c.eclB > 0 ? 0.68 : c.bdH ? 0.24 : 0; c.ecl = ease(c.ecl || 0, eT, dt, eT > (c.ecl || 0) ? 0.12 : 0.5);
      c.fl = env(c.fl || 0, 0, 0.01, 0.6);
      // palette (and district): a drop (fast) or a phrase change (slow) sweeps the next one in from the vanishing point
      c.pm = c.pgo ? Math.min(1, c.pm + dt / (c.pgo === 2 ? 0.8 : 4)) : 0;
      if (c.pgo && c.pm >= 1) {
        c.pi = c.pn; c.pm = 0; c.pgo = 0; if (c.famN !== c.fam) c.fLast = c.fam; c.fam = c.famN; c.hv = c.hvN || 0; newPal(); c.Sold = c.S;
        if (c.distPend) { const f = c.distPend === 2; c.distPend = 0; startDist(f); }
      }
      c.R = ease(c.R, c.Rt, dt, 1.6); c.e = ease(c.e, c.et, dt, 1.6); c.sa = ease(c.sa, c.saT, dt, 1.6);
      // v29c: the home variation glides in (the whole lattice slides its parameters over a few seconds, like the structure excursions)
      { const P = KLNN_HVP[c.hvN || 0]; if (!c.hP) c.hP = P.slice(); for (let i = 0; i < 4; i++) { c.hP1 = c.hP1 || c.hP.slice(); c.hP1[i] = ease(c.hP1[i], P[i], dt, 1.1); c.hP[i] = ease(c.hP[i], c.hP1[i], dt, 1.1); } }
      // snare: a ring of light rushes from the far nave toward the camera, and the gaze gives a small nod to one side
      if (F.onHit) { c.snT = 0; c.snSide = -(c.snSide || 1); c.snC = ((c.snC || 0) + 1) % 48; }
      c.snT = Math.min((c.snT ?? 9) + dt, 9);
      const snPh = clamp(c.snT / 0.8, 0, 1);
      // shots: a lookout slowly looks around (an orbit of the gaze) while it holds
      if (c.mode === 1) c.orb = (c.orb || 0) + dt * 0.11 * (c.orbS || 1);
      else c.orb = ease(c.orb || 0, 0, dt, 2);
      const sT = (KLNN_SH[c.shot] || KLNN_SH[0]).slice();
      sT[0] += 0.3 * Math.sin(c.orb); sT[1] += 0.1 * Math.sin(c.orb * 0.7 + 1);
      // two-stage easing gives an S-curve dolly (~2 s) instead of a snap; a lookout turns a little slower (a head turning)
      if (!c.shm || c.shm.length !== 5) { c.shm = sT.slice(); c.shv = sT.slice(); }
      const shTau = c.mode === 1 ? 0.95 : 0.7;
      for (let i = 0; i < 5; i++) { c.shm[i] = ease(c.shm[i], sT[i], dt, shTau); c.shv[i] = ease(c.shv[i], c.shm[i], dt, shTau); }
      // a build winds the camera into a slow corkscrew; afterwards it settles to the nearest upright view
      c.spin = (c.spin || 0) + dt * build * build * 0.9;
      if (build < 0.2) c.spin = ease(c.spin, Math.round(c.spin / Math.PI) * Math.PI, dt, 0.9);
      // ---- travel: counted in beats (0.4 units per beat at cruise), with a will of its own ----
      // cruise rides the energy of the music; a lookout glides into the next crossing and stops there; a rise drifts; a shaft
      // plunge is fast; leaving a lookout or an impact pushes off hard; a build hurries; a breakdown idles
      const q0 = w.pcs[0];
      const toNode = q0 ? Math.max(q0.len - w.s, 0) + (q0.k === 0 && w.pcs[1] && w.pcs[1].k === 1 ? w.pcs[1].len * 0.5 : 0) : 1;
      if (c.mode === 1 && !c.arrived && toNode < 0.25) c.arrived = 1;
      const enS = clamp(F.energyS ?? F.levelS ?? 0.5, 0, 1);
      // a lookout down the nave creeps instead of stopping; a cruise shot looking sideways tracks slowly along the tracery
      const side3 = c.shot === 3 || c.shot === 7;
      let sp = c.mode === 1 ? (c.shot === 0 ? 0.22 : c.arrived ? 0.05 : 0.1 + 0.8 * clamp(toNode / 1.4, 0, 1)) : c.mode === 2 ? 1.15 + 0.25 * enS : c.mode === 3 ? 1.0 : side3 ? 0.4 : 0.7 + 0.3 * enS;
      sp *= (1 + 0.35 * build) * (1 - 0.35 * clamp(bdn, 0, 1)) * (1 + 0.5 * (c.launch || 0));
      c.launch = ease(c.launch || 0, 0, dt, 1.4);
      c.spd1 = ease(c.spd1 ?? 1, sp, dt, 0.55); c.spd = ease(c.spd ?? 1, c.spd1, dt, 0.55);
      if (c.lt === null || c.lt === undefined) c.lt = V.trav;
      klnnAdvance(w, clamp(V.trav - c.lt, 0, 0.5) * 0.4 * c.spd); c.lt = V.trav;
      const a = klnnAt(w, w.s), b = klnnAt(w, w.s + 0.8), g = klnnAt(w, w.s + 1.1), a2 = klnnAt(w, w.s + 0.35);
      const t = a.t, side = [0, 0, 1], mt = V.mt;
      // zoom: the wheel (and the director's far visits) widen the lens down to 0.6 (GLSL); below that the camera rises into the
      // lattice, an ant lifted over a thousand rose windows
      const zm = clamp((PTR && PTR.zoom) || 1, 0.1, 4), zu = clamp((0.6 - zm) / 0.42, 0, 1);
      c.hU = zu * zu * (3 - 2 * zu);
      c.hE = ease(c.hE || 0, c.hev || 0, dt, (c.hev || 0) > (c.hE || 0) ? (c.hup || 1) : 1.6);
      const hallT = Math.max(zu, c.hev || 0);
      c.hA = Math.max(c.hU, c.hE);
      const hR = c.hA > 0.004 ? 21 * Math.pow(c.hA, 1.4) : 0;
      // each time the hall opens from closed the gaze picks a side to turn to
      if (hR < 0.05 && hallT > 0.02 && !c.hOpen) { c.hOpen = 1; c.hsty = Math.floor(rand() * 6); c.asp = KLNN_ASP[Math.floor(rand() * 3)]; c.aspE = c.asp; c.hSide = rand() < 0.5 ? -1 : 1; }
      if (hR < 0.01 && hallT < 0.01) c.hOpen = 0;
      if (c.aspE === undefined) c.aspE = c.asp || 0.65;
      c.aspE = ease(c.aspE, c.asp || 0.65, dt, 2.5);
      w.noDive = hallT > 0.02 || c.hA > 0.02;
      // the hall's axis follows the camera's nave (a shaft descent glides it down); lattice-period shifts are invisible
      const Py = 4 * c.box[1];
      if (c.hY === undefined) c.hY = a.p[1];
      c.hY += Math.round((a.p[1] - c.hY) / Py) * Py; c.hY = ease(c.hY, a.p[1], dt, 0.8);
      const hall = [hR, c.hY, c.aspE];
      // heading follows the path (not the offset camera), so off-axis shots look parallel to the nave
      const k = 1 - Math.exp(-dt * 5);
      const fwR = v3.add(b.p, v3.sc(a.p, -1)), fwT = v3.len(fwR) > 1e-6 ? v3.norm(fwR) : [w.hd, 0, 0];
      c.fw = c.fw ? v3.norm(v3.add(c.fw, v3.sc(v3.add(fwT, v3.sc(c.fw, -1)), k))) : fwT;
      // in the hall the light and the far glow sit at the end of the hall, whatever the path ahead does
      const hw = clamp(hR / 6, 0, 1), blR = v3.add(v3.sc(g.t, 1 - hw), [w.hd * hw, 0, 0]), blT = v3.len(blR) > 1e-6 ? v3.norm(blR) : [w.hd, 0, 0];
      c.bl = c.bl ? v3.norm(v3.add(c.bl, v3.sc(v3.add(blT, v3.sc(c.bl, -1)), 1 - Math.exp(-dt * 2.2)))) : blT;
      let fw = c.fw;
      // v28: camera-up stays well defined on a climb as well as a plunge (the path only turns in the x-y plane)
      const fy = clamp(fw[1], -1, 1), up = [-w.hd * fy, Math.sqrt(Math.max(0, 1 - fy * fy)), 0];
      // the in-plane normal, oriented to the camera's up so "up" offsets always rise on screen
      let nrm = [-t[1], t[0], 0]; if (v3.dot(nrm, up) < 0) nrm = v3.sc(nrm, -1);
      // near a corner the up/down offset shrinks so the inner radius of the turn never folds back on itself
      const q1 = w.pcs[1];
      const turning = (q0 && q0.k === 1) || (q1 && q1.k === 1 && q0.len - w.s < 0.6);
      c.ns = ease(c.ns === undefined ? 1 : c.ns, turning ? 0.35 : 1, dt, 0.5);
      const ptrX = (PTR && PTR.x) || 0, ptrY = (PTR && PTR.y) || 0, ptrI = (PTR && PTR.inf) || 0;
      const sw = 0.09 * Math.sin(mt * 0.31 + c.hu * 9) + c.shv[2] + ptrX * 0.08 * ptrI;
      const sv = (0.07 * Math.sin(mt * 0.23 + 1) + c.shv[3]) * c.ns + ptrY * 0.06 * ptrI;
      // in the hall the camera rises toward the vault and drifts slowly across it (hall frame: y up, z across)
      const hOff = [0, 0.3 * hR * (up[1] < 0 ? -1 : 1), 0.1 * hR * Math.sin(mt * 0.071 + 2)];
      // the inversion breathes with the bass and leaps on a drop, so the architecture itself transforms
      c.sjT = ease(c.sjT || 0, 0, dt, 7); c.sj1 = ease(c.sj1 || 0, c.sjT, dt, 0.18); c.sj = ease(c.sj || 0, c.sj1, dt, 0.18);
      const dose = S.dose ?? 1;
      // the openings in the great discs: their bars' half-width, breathing with the bass (a smoothed envelope: geometry)
      const kBq = Math.round(2000 * (0.018 + 0.05 * c.bs * c.bs * dose)), kBr = kBq * 0.0005;
      const sMod = 0.05 * Math.sin(mt * 0.11) + 0.03 * Math.sin(mt * 0.043 + 2) + c.sj;
      const S0 = clamp(c.S + sMod + c.hP[1], 0.6, 0.86) + 0.014 * c.bs * dose;
      // the district being replaced: what the camera's own bay still is until the sweep front reaches it
      const S0o = clamp(c.Sold + sMod + c.hP[1], 0.6, 0.86) + 0.014 * c.bs * dose;
      // bass swells the rose-window rims (smoothed, so the walls breathe rather than jump); v28: the kick punches them open a little
      const eV = Math.max(c.e + c.hP[3], 0.025), R0 = (c.R + c.hP[2] + 0.05 * Math.sin(mt * 0.083 + 1)) * (1 + 0.11 * c.bs * dose + (c.mode === 1 ? 0.06 : 0.035) * c.kc * dose);
      // clearance: the largest share of the shot's offset that keeps the camera (and the view just ahead) off the walls
      const TAU = 2 * Math.PI, wrap = (x) => ((x % TAU) + TAU) % TAU, ph0 = c.ph + mt * 0.05;
      const ph = [wrap(ph0 + 0.43 * (w.ox || 0) + 0.31 * (w.oy || 0)), wrap(0.7 * ph0 + 0.27 * (w.ox || 0) - 0.37 * (w.oy || 0))];
      const twoS = Math.abs(S0o - S0) > 1e-4;
      const fA = c.fam || 0, fB = c.famN || 0;
      const de = (p) => {
        const d = klnnDE(p, c.box, S0, c.sa, ph, R0, eV, c.kf, hall, kBr, fB, c.hP[0]);
        return twoS || fA !== fB ? Math.min(d, klnnDE(p, c.box, S0o, c.sa, ph, R0, eV, c.kf, hall, kBr, fA, c.hP[0])) : d;
      };
      const clear = (s) => {
        const o = v3.add(v3.add(v3.sc(side, sw * s), v3.sc(nrm, sv * s)), v3.sc(hOff, s));
        return Math.min(de(v3.add(a.p, o)), de(v3.add(a2.p, o)));
      };
      let sc = 1;
      for (const s of [1, 0.8, 0.6, 0.4, 0.2, 0]) { sc = s; if (clear(s) > 0.28) break; }
      c.cs = ease(c.cs === undefined ? sc : c.cs, sc, dt, sc < c.cs ? 0.25 : 1.2);
      const offT = v3.add(v3.add(v3.sc(side, clamp(sw, -.24, .24) * c.cs), v3.sc(nrm, clamp(sv, -.2, .2) * c.cs)), v3.sc(hOff, c.cs));
      // (v11) the camera's offset from the path and its orientation follow critically damped springs, stiffness set
      // by Motion smoothness (0 snappy .. 1 glide): no velocity step anywhere (shot changes, corners, the hall opening)
      const om = 13 - 8 * clamp(Number(S.motionSmooth) || 0, 0, 1), sdt = Math.min(dt, 0.1);
      if (!c.oX) { c.oX = offT.slice(); c.oV = [0, 0, 0]; }
      klnnSpring(c.oX, c.oV, offT, om, sdt);
      // Check the sprung offset too: the moving fractal can close around an otherwise safe shot target.
      const free = de(v3.add(a.p, c.oX));
      if (free < .24) {
        const eye = v3.add(a.p, c.oX), eps = .035, gradient = [0, 1, 2].map(i => { const q = eye.slice(); q[i] += eps; return de(q) - free; });
        const length = Math.hypot(...gradient);
        if (length > 1e-8) { const push = Math.min(dt * .9, .24 - free); for (let i = 0; i < 3; i++) { c.oX[i] += gradient[i] / length * push; c.oV[i] *= Math.exp(-dt * 8); } }
        else { const kk = 1 - Math.exp(-dt * 12); for (let i = 0; i < 3; i++) { c.oX[i] *= 1 - kk; c.oV[i] *= 1 - kk; } }
      }
      const off = c.oX, pos = v3.add(a.p, off);
      let uu = v3.norm(v3.cross(fw, up));
      let vv = v3.cross(uu, fw);
      // the shot's gaze: yaw across the nave, then pitch toward the vault or the floor
      // zoomed out (or risen) the gaze turns across the lattice, onto the wall of a thousand rose windows
      // v28 the camera dances: it dips its head on the kick and nods toward one side on the snare (through the orientation spring)
      const nod = 0.016 * c.kc * bconf * dose, swy = 0.022 * c.sn * (c.snSide || 1) * dose;
      const hy = (c.hA || 0) * 1.22 * (c.hSide || 1), yw = c.shv[0] * (1 - 0.6 * (c.hA || 0)) + hy + swy, pt = c.shv[1] * (1 - 0.6 * (c.hA || 0)) + 0.1 * (c.hA || 0) - nod;
      const cy = Math.cos(yw), sy = Math.sin(yw), cp = Math.cos(pt), sp2 = Math.sin(pt);
      const f1 = v3.add(v3.sc(fw, cy), v3.sc(uu, sy)); uu = v3.add(v3.sc(uu, cy), v3.sc(fw, -sy));
      fw = v3.norm(v3.add(v3.sc(f1, cp), v3.sc(vv, sp2))); vv = v3.norm(v3.add(v3.sc(vv, cp), v3.sc(f1, -sp2)));
      uu = v3.norm(v3.cross(fw, vv)); vv = v3.cross(uu, fw);
      const turnRate = v3.dot(v3.cross(t, b.t), side);
      c.roll = ease(c.roll, -turnRate * 0.15 * w.hd + 0.06 * Math.sin(mt * 0.07), dt, 0.5);
      const rollAll = c.roll + c.shv[4] + c.spin;
      const cr = Math.cos(rollAll), sr = Math.sin(rollAll);
      [uu, vv] = [v3.add(v3.sc(uu, cr), v3.sc(vv, sr)), v3.add(v3.sc(vv, cr), v3.sc(uu, -sr))];
      const qT = [fw[0], fw[1], fw[2], vv[0], vv[1], vv[2]];
      if (!c.qX) { c.qX = qT.slice(); c.qV = [0, 0, 0, 0, 0, 0]; }
      klnnSpring(c.qX, c.qV, qT, om * 1.15, sdt);
      fw = v3.norm(c.qX.slice(0, 3)); uu = v3.norm(v3.cross(fw, c.qX.slice(3, 6))); vv = v3.cross(uu, fw);
      // v13 zoom in: the lens narrows (GLSL) and the gaze leans toward the nearer wall, so the rose windows and their
      // tracery fill the frame instead of a longer view down the same nave (applied after the springs: no lag)
      { const zi = clamp(Math.log(Math.max(zm, 1)) / Math.log(2.5), 0, 1), zq = zi * zi * (3 - 2 * zi);
        c.zSd = ease(c.zSd === undefined ? 1 : c.zSd, v3.dot(off, uu) < 0 ? -1 : 1, dt, 2);
        const za = 0.55 * zq * c.zSd, ca = Math.cos(za), sa = Math.sin(za);
        [fw, uu] = [v3.add(v3.sc(fw, ca), v3.sc(uu, sa)), v3.add(v3.sc(uu, ca), v3.sc(fw, -sa))]; }
      // middle row: the hall (radius, axis y, v28: the snare ring's phase 0..1), camera forward; the shader rebuilds up as right x forward
      V.m1 = new Float32Array([uu[0], uu[1], uu[2], hR, c.hY, snPh + 2 * (c.snC || 0), fw[0], fw[1], fw[2]]);
      V.p1 = [c.box[0], c.box[1], c.box[2], S0];
      V.p2 = [pos[0], pos[1], pos[2], eV];
      // uP3.z: the visit's hue offset (the hue only reads the fraction) plus, as its integer part, the outgoing district's
      // inversion size in 10000ths (the shader rebuilds the near side of the sweep front with it)
      V.p3 = [R0, 8 * c.wk + ph[1], c.hu + Math.round(S0o * 10000), (0.075 - 0.035 * build + 0.03 * bdn) / (1 + 0.09 * hR)];
      // the drop no longer pumps the atmosphere (that was the orange wash): it lights the coloured linework instead
      const drop = F.drop || 0, kick = F.kick || 0;
      // Let the lead and the lamp carry the first quiet instant as exposure settles.
      c.arrival = Math.max(0, (c.arrival ?? 1) - dt * (S.speed ?? 1) * 1.5);
      const light = c.arrival * c.arrival;
      V.p4 = [c.bl[0], c.bl[1], c.bl[2], (0.75 + 0.4 * light + 0.44 * c.bs * dose + 0.3 * build + 0.15 * drop) * (0.7 + 0.3 * dose) * (1 - 0.25 * bdn)];
      // The snare and the two glass bands share the same wires. Let each use
      // the headroom left by the others, so a dense chorus keeps ink between panes.
      const glass = 0.81 * c.md + 0.59 * c.hi - 0.46 * c.md * c.hi;
      const wire = 1.5 * c.sn + (1 - 0.36 * c.sn) * glass;
      V.p5 = [(0.65 + 0.24 * light + 0.25 * kick * dose) * (1 + 0.15 * drop) * (1 - 0.2 * bdn), 0.3 + 0.52 * light + wire * dose + 0.35 * drop, 0.35 + 2.15 * c.hi * dose, (0.25 + 1.2 * kick) * dose + 0.35 * drop];
      // uM2: [palettes pi + 32 pn + 1024 family + 8192 incoming family, eclipse, sweep], [snare, smoothed kick, structure family], [S drift, phase, flash + 2 x bar width]
      V.m2 = new Float32Array([c.pi + 32 * c.pn + 1024 * (c.fam || 0) + 8192 * (c.famN || 0), c.ecl, c.pm, c.sn * dose, c.ks * dose, c.kf + 4 * Math.round((c.hP[0] + 0.1) * 1000), c.sa, ph[0], c.fl + 2 * kBq]);
    }
  },
