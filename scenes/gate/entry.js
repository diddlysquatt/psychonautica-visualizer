  {
    key: 'gate', cont: ['tw', 'rot', 'hue', 'fh', 'fa', 'fb'], name: 'MUMM3', src: R_GATE, cost: 1.4, phoneCost: 2.6,
    fb: { zoom: 0.002, rot: 0, decay: 0.22, warp: 0.1, echo: 0.08, droste: 0, win: 0.85, key: 0.2, live: 0.5 },   // (10 Dec) short trails and little echo: crisp petals, black gaps
    // Auto folds a quarter of visits into a jewelled mandala (6, 8, 5 were the best folds; the mirror doubles the core)
    syms: [0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 8, 5], kalZoom: 0.7,
    // v12 Auto Show: every fold 5-16 is a full jewelled mandala at kalZoom .7 on all seeds (v12/b0_kal); 2-4 copy the
    // core portal off-centre, so they stay out. Unfolded first: the funnel is the hero
    auto: { tier: 1, kind: 'tunnel', kal: [0, 6, 8, 5, 12, 16], kalCycle: true, kalZoom: 0.7, bars: 32, transitions: ['portal', 'vortex'],
      notes: 'v12: unfolded hero; 6/8/5 jewelled mandalas, 12/16 rose windows; 2/3/4 duplicate the core' },
    init: (s) => {
      // two lattices: golden-angle phyllotaxis (Fibonacci parastichies) or staggered petal rings
      const phy = s[2] < 0.6;
      const fib = [[8, 13], [13, 21], [13, 21], [21, 34]][Math.floor(s[0] * 4)];
      return {
        N: [13, 16, 18, 21, 21, 24, 26, 34][Math.floor(s[0] * 8)], tw: (s[1] - 0.5) * 0.45, stag: phy ? -1 : (s[3] < 0.5 ? 0.5 : 0.381966), fib,
        rot: s[3] * 6.283, hue: s[2] * 0.3, D: 0.34 + s[1] * 0.12, wx: s[3] * 100, bloom: 0, shock: 1, flash: 0, arm: 0,
        // (8 Dec) the bloom: which mix of petal kinds, prints, colour story and arm step (see the shader's gEpH); nS = the first crown that carries it
        ep: Math.floor(s[3] * 640) % 64, nS: 0, epT: 0, Dm: 1, twO: 0,
        // colour family from the visit's seeded randoms (no extra rand() call, so the engine's random stream is untouched)
        ...gateFam(s)
      };
    },
    // one crown rises out of the core per beat (V.trav counts beats); drops bloom the whole flower open
    frame(V, F, dt) {
      const c = V.c;
      const dts = Number.isFinite(dt) && dt > 0 ? Math.min(dt, 0.1) : 0;
      const spd = typeof S !== 'undefined' && Number.isFinite(S.speed) ? S.speed : 1;
      const dose = typeof S !== 'undefined' && Number.isFinite(S.dose) ? S.dose : 1;
      const det = typeof S !== 'undefined' && Number.isFinite(S.detail) ? S.detail : 1;
      const sm = Number.isFinite(F.smooth) ? Math.min(1, Math.max(0, F.smooth)) : 0.75;
      const smK = 0.7 + 0.6 * sm;
      const bLv = typeof BANDS !== 'undefined' && BANDS.lv ? BANDS.lv : null;
      const bOn = typeof BANDS !== 'undefined' && BANDS.on ? BANDS.on : null;
      const ptrX = typeof PTR !== 'undefined' ? (PTR.x || 0) * (PTR.inf || 0) : 0;
      const ptrY = typeof PTR !== 'undefined' ? (PTR.y || 0) * (PTR.inf || 0) : 0;
      c.wx += dts * 0.05 * spd;
      c.tourT = (c.tourT || 0) + dts * spd;
      c.rot += dts * (0.035 + 0.025 * Math.sin(c.tourT * 0.071)) * spd;
      // silky envelopes: bass breathes aperture/bloom, mids roll iridescent waves, snares send velvet ripples, hats glint dew
      const bassTgt = Math.min(1.25, (F.subS ?? F.sub ?? 0) * 0.5 + (F.bassS ?? F.bass ?? 0) * 0.42 + (F.kickS ?? F.kick ?? 0) * 0.28);
      c.bassB = gateSmooth(c.bassB, bassTgt, dts, 0.08 * smK, 0.30 * smK);
      c.buildS = gateSmooth(c.buildS, F.build || 0, dts, 0.18 * smK, 0.38 * smK);
      const midIn = (F.midS ?? F.mid ?? 0) * 0.65 + (bLv ? ((bLv[2] || 0) * 0.45 + (bLv[3] || 0) * 0.55) * 0.35 : (F.mid || 0) * 0.35);
      c.midE = gateSmooth(c.midE, Math.min(1.15, midIn), dts, 0.10 * smK, 0.36 * smK);
      c.midPh = ((c.midPh || 0) + dts * (0.11 + 0.36 * c.midE * dose) * spd) % 1024;
      const hatRaw = Math.max(F.hat || 0, bOn ? Math.max((bOn[6] || 0) * 0.72, (bOn[7] || 0) * 0.85) : 0);
      c.hatT = Math.max((c.hatT || 0) * Math.exp(-dts / 0.24), Math.min(1.1, hatRaw));
      c.hatE = gateSmooth(c.hatE, c.hatT, dts, 0.048, 0.24);
      const imp = F.onImpact ? (F.impactStrength || 0) : 0;
      const dropVal = F.drop || 0;
      const drop = F.onDrop || dropVal > (c.pd || 0) + 0.4 || (imp >= 0.78 && c.shock > 0.85);
      if (drop) {
        if (c.shock > 0.5) { gateDropFamily(V); c.cT = (c.cT || 0) + 1; c.epReq = 1; }
        c.shock = 0;
      }
      c.pd = dropVal;
      c.shock = Math.min(1, c.shock + dts * 0.55);
      c.bloom = gateSmooth(c.bloom, Math.max(dropVal, (F.impact || 0) * 0.32), dts, 0.16, 0.48);
      // snare: debounced so fast DnB ghost hits glide into velvet golden-opal spiral ripples instead of harsh flashes
      if (c.cE === undefined) { c.cE = c.cT || 0; c.sT = 0; c.sR = 0; }
      c.snG = (c.snG === undefined ? 9 : c.snG) + dts;
      c.snRG = (c.snRG === undefined ? 9 : c.snRG) + dts;
      if (c.snPos === undefined) c.snPos = 9;
      if (F.onHit) {
        const hitStr = Math.min(1.1, 0.65 + 0.4 * (F.hit || 0.7));
        if (c.snG > 0.17) {
          c.snG = 0;
          c.sn = ((c.sn || 0) + 1) % 4096;   // v20b: snare counter (which crown in four the hit accents)
          c.snPeak = Math.max(c.snPeak || 0, hitStr);
          c.armT = (c.armT ?? c.arm) + 0.16;
          c.sT += 1;
          if (c.snRG > 0.34 || c.snPos > 1.2) { c.snRG = 0; c.snPos = -3.3; }
        } else {
          c.snPeak = Math.max(c.snPeak || 0, 0.52 * hitStr);
        }
      }
      c.snPeak = (c.snPeak || 0) * Math.exp(-dts / 0.24);
      c.flash = gateSmooth(c.flash, c.snPeak, dts, 0.038, 0.24);
      c.snPos = Math.min(9, c.snPos + dts * (6.2 + 1.4 * c.buildS) * spd);
      const snAlive = c.snPos < 3.4 ? 1 : 0;
      const snTgt = snAlive ? Math.max(c.snPeak, 0.48 * Math.exp(-Math.max(c.snPos + 3.3, 0) * 0.34)) : 0;
      c.snAmp = gateSmooth(c.snAmp, snTgt, dts, 0.045, 0.32);
      // (Dec 4) sub-scenes, one after another (on a new section, else after about half a minute), each eased in over a
      // couple of seconds: 0 the funnel, 1 a wide bloom (the camera pulls back to the corolla), 2 a slow orbit round the
      // throat, 3 a dive between the crowns (leaning in, the crowns rising past faster)
      // (8 Dec) the night (lit by the lantern buds) went with the buds: four sub-scenes now
      if (c.sub === undefined || c.sw.length !== 4) { c.sub = 0; c.subT = 0; c.sw = [1, 0, 0, 0]; c.sec = F.section; c.trX = c.trX || 0; c.orb = c.orb || 0; }
      c.subT += dts * spd;
      const secCh = F.section !== undefined && F.section !== c.sec; c.sec = F.section;
      const phone = typeof MOBILE !== 'undefined' && MOBILE;
      if (!phone) gatePart(c, F, dts * spd, drop, sm);
      else if (c.subForce !== undefined) c.sub = c.subForce % 4;
      else if (c.subT > 30 || (secCh && c.subT > 15)) { c.sub = (c.sub + 1) % 4; c.subT = 0; }
      { const kS = 1 - Math.exp(-dts * (phone ? 1 : spd) / 0.8); for (let i = 0; i < 4; i++) c.sw[i] += ((i === c.sub ? 1 : 0) - c.sw[i]) * kS; }
      const sw = c.sw, ez = (x) => x * x * (3 - 2 * x), wB = ez(sw[1]), wO = ez(sw[2]), wD = ez(sw[3]);
      c.orb += dts * spd * (0.1 + 0.25 * wO);
      c.trX += dts * spd * 3.6 * wD;
      c.rot += dts * 0.05 * wO * spd;
      const vmt = Number.isFinite(V.mt) ? V.mt : 0;
      const vtrav = Number.isFinite(V.trav) ? V.trav : 0;
      // (8 Dec) a new bloom on every section (and on a drop, or after 40 s without one): it starts six crowns down the throat and
      // flows outward crown by crown as they rise; the throat's depth and the spiral's twist ease to the bloom's own over a few seconds
      const trNow = (vtrav + c.trX) % 65536;
      c.epT += dts * spd;
      if (c.nS > trNow + 200) c.nS = 0;
      if ((F.onSection && c.epT > 6) || c.epReq || c.epT > 40) { c.ep = (c.ep + 1) % 64; c.nS = Math.floor(trNow) + 6; c.epT = 0; c.epReq = 0; }
      { const E = gateEpShape(c.ep), kE = 1 - Math.exp(-dts / 2.2); c.Dm += (E.Dm - c.Dm) * kE; c.twO += (E.twO - c.twO) * kE; }
      const tw = c.tw + c.twO + Math.sin(vmt * 0.05) * 0.12 + ptrX * 0.2 + c.buildS * 0.25 + 0.12 * wD;
      const camx = (0.16 * Math.sin(c.wx * 1.3) + 0.06 * Math.sin(c.wx * 3.1)) * (1 - 0.6 * wO) + 0.26 * wO * Math.cos(c.orb) + 0.12 * wD * Math.sin(c.wx * 2.1) + ptrX * 0.08;
      const camy = 0.11 * Math.cos(c.wx * 1.1) * (1 - 0.6 * wO) + 0.22 * wO * Math.sin(c.orb) + ptrY * 0.08;
      // v13: the wheel also turns the flower a little (about 20 deg per halving or doubling of the zoom), so zooming
      // spirals in and out of the funnel instead of matching its own outward flow; exactly c.rot at zoom 1
      const zr = typeof PTR !== 'undefined' && PTR.zoom > 0 ? Math.log(PTR.zoom) : 0;
      // Integer count below 64, layout in the next two bits, half a unit of
      // fractional space for the opening envelope. Phone keeps the plain count.
      const count = phone ? c.N : c.N + 64 * c.front + .5 * ez(c.open);
      V.p1 = [count, tw, c.hue, zr === 0 ? c.rot : c.rot + 0.5 * zr];
      // uP2.z: the bloom, packed as (first crown that carries it) * 64 + its number
      V.p2 = [trNow, c.D * c.Dm * (1 - 0.08 * c.bloom - 0.025 * c.bassB) * (1 + 0.12 * Math.sin(c.tourT * 0.11)), c.nS * 64 + c.ep, 10 + 5 * det];
      // (10 Dec) the kick, eased (a fast rise, a slower fall) so the petals spring open on it without a one-frame jump
      c.kO = gateSmooth(c.kO, Math.min(1.2, (F.kick || 0) * 1.1), dts, 0.035, 0.2);
      V.p3 = [camx, camy, c.stag, c.kO];
      V.p4 = [Math.min(1.2, c.bloom + 0.3 * wB), c.buildS, c.shock, c.flash];
      // spiral arms sweep smoothly, gliding forward on snares and racing during builds
      c.armT = (c.armT ?? c.arm) + dts * (0.11 + 0.8 * c.buildS + 0.55 * c.bassB) * spd;   // (8 Dec) the bass drives waves out along the arms
      c.arm += (c.armT - c.arm) * (1 - Math.exp(-dts / (0.24 * smK)));
      if (c.arm > 1024 && c.armT > 1024) { c.arm -= 1024; c.armT -= 1024; }
      V.p5 = [c.fib[0], c.fib[1], c.arm, 0];
      // lights only: the kick's broadband spectrum surge measured against its own running average (G), so the shader
      // can take the common surge out while each band keeps its shape; a beat-smoothed level; the colour family
      const m = gateBroad(), E = 0.3 + 1.5 * m * m * dose;
      c.eS = c.eS === undefined ? E : c.eS + (E - c.eS) * (1 - Math.exp(-dts / 0.8));
      const lvIn = Number.isFinite(F.level) ? F.level : 0;
      c.lv = c.lv === undefined ? lvIn : c.lv + (lvIn - c.lv) * (1 - Math.exp(-dts / 0.35));
      // A silent arrival has neither spectrum light nor settled auto-exposure.
      // Ease the petal light back to its usual gain as the exposure meter catches up.
      c.arrival = gateSmooth(c.arrival ?? clamp((0.55 - E) * 4, 0, 1), 0, dts, 0.24, 0.24);
      const G = Math.min(1.35, Math.max(0.5, Math.pow(c.eS / Math.max(E, 0.05), GATE_SQUASH))) * (1 + 1.25 * c.arrival);
      if (c.fT) { // the drop's family change lands within about a beat
        const k = 1 - Math.exp(-dts / 0.45);
        c.fh += (c.fT.fh - c.fh) * k; c.fa += (c.fT.fa - c.fa) * k; c.fb += (c.fT.fb - c.fb) * k;
        if (Math.abs(c.fT.fh - c.fh) < 0.5 && Math.abs(c.fT.fa - c.fa) + Math.abs(c.fT.fb - c.fb) < 0.01) c.fT = null;
      }
      if (c.fa + c.fb > 0.001 || c.ts !== undefined) { // follow the family's palette position (eased: no colour pops)
        const hue = typeof D !== 'undefined' && Number.isFinite(D.hue) ? (D.hue + ((F.cent || 0.45) - 0.45) * 0.35) % 1000 : 0;
        const T = gateFamPos(c, hue);
        if (c.ts === undefined) c.ts = T;
        else c.ts += ((((T - c.ts) % 1) + 1.5) % 1 - 0.5) * (1 - Math.exp(-dts / 0.8));
        c.ts = ((c.ts % 1) + 1) % 1;
      }
      V.p5[3] = c.ts || 0;
      // v13 wheel zoom (the user's zoom only, so the kaleidoscope pull-back keeps its jewelled mandalas): zooming out pulls
      // the camera back out of the funnel (dz, up to 5.5 at .15) with only part of it as a plain scale (uz^.6); v21: the
      // funnel turns out to be the heart of one endless flower, ring after ring of ever larger petals (the shader's corolla).
      // Zooming in leans into the funnel (dz down to -.42 at 2.5) on top of the scale. Exactly 0 and 1 at zoom 1.
      const uz = typeof PTR !== 'undefined' && PTR.zoom > 0 ? PTR.zoom : 1;
      const zu = uz < 1 ? Math.min(1, -Math.log(uz) / Math.log(1 / 0.15)) : 0;
      const dz = uz < 1 ? 5.5 * Math.pow(zu, 1.3) : uz > 1 ? -0.42 * Math.min(1, Math.log(uz) / Math.log(2.5)) : 0;
      // v21 beat swells: each kick sends a swell out through the corolla, four rings to the beat (two can be on their way at once).
      // Packed per swell: how far it has travelled (in rings, below 100) + 100 * its strength in twentieths.
      if (!c.swx) { c.swx = [99, 99]; c.swa = [0, 0]; c.swi = 0; c.swg = 9; }
      {
        const dT = vtrav - (c.swt === undefined ? vtrav : c.swt); c.swt = vtrav;
        const adv = Math.min(1.5, Math.max(dT > 0 && dT < 2 ? dT * 2.5 : 0, dts * 2.5 * spd));   // (10 Dec) the rings are wider apart now
        c.swx[0] = Math.min(99, c.swx[0] + adv); c.swx[1] = Math.min(99, c.swx[1] + adv); c.swg += dts;
        if (F.onKick && c.swg > 0.2) { c.swg = 0; c.swi = 1 - c.swi; c.swx[c.swi] = 0; c.swa[c.swi] = Math.round(Math.min(1.2, 0.6 + 0.6 * (F.kick || 0)) * 20); }
      }
      // The desktop drop opens the foreground petals. Keep the existing
      // dive's travel, without crossing the pull-back projection at speed.
      const dzS = phone ? dz + (wB > 0.002 ? 1.15 * wB : 0) - 1.6 * wD
        : dz + Math.min(.7, Math.max(0, dz * 1.6)) * wB;
      V.m2 = new Float32Array([G, c.lv, Math.max(0, c.fa), Math.max(0, c.fb), Math.abs(dzS) < 1e-4 ? 0 : dzS, uz < 1 ? Math.pow(uz, 0.4) : 1, c.sn || 0, c.swx[0] + 100 * c.swa[0], c.swx[1] + 100 * c.swa[1]]);
      // v21 the corolla dances: every drop throws it one place outward (c.cT counts, c.cE follows within a beat), every snare turns its rings smoothly a notch (c.sT, c.sR)
      c.cE += ((c.cT || 0) - c.cE) * (1 - Math.exp(-dts / 0.24));
      c.sR += (c.sT - c.sR) * (1 - Math.exp(-dts / (0.18 * smK)));
      // (10 Dec) no wrap any more: the funnel's crowns turn by the same count with other petal numbers, so a wrap would snap them
      if (c.sR > 60000) { c.sR -= 60000; c.sT -= 60000; }
      V.m1 = new Float32Array([c.cE, c.sR, c.cT || 0, c.bassB, c.midPh, c.midE, c.snPos, c.snAmp, c.hatE]);
    }
  },
