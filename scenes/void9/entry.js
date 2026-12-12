  {
    key: 'void9', name: 'VOID 9', src: R_VOID9, cost: 2.2, phoneCost: 4.4, cont: [], continuousJourney: true,
    description: 'endless stained-glass cathedral', kalZoom: 0.62,
    fb: { zoom: 0, rot: 0, decay: 0.16, warp: 0, echo: 0, droste: 0, win: 0, key: 0.1 }, syms: [0, 0, 0, 0, 4, 5, 6, 6, 8, 8, 12, 3],
    auto: { kal: [0, 8, 6, 4, 12, 3, 5], kalCycle: true, kalZoom: 0.62, transitions: ['portal', 'leak'], bars: 32, tier: 2, kind: '3d',
      // (v15b flicker) the engine's hands-off framing tour stays gentle here. This realm's zoom moves the CAMERA
      // (trail back along the route + rise over the cutaway + cut plane), so a tour that swept 0.65..1.3 scrubbed the
      // camera up to 8 beats along its own route and magnified the nave every 12 s, which measures as flicker.
      // The user's wheel still owns the full 0.15..2.5 range; only the automatic tour is bounded.
      zoom: [0.78, 0.98],   // (Nov 22) under the zoom journey (it starts at 1.04): the automatic framing never takes it
      notes: 'v12: 8/6/4 best, 12/3/5 good; 16 and 2 dropped (16 goes dark at the centre, 2 cuts the nave diagonally); the journey continues through reseeds' },
    init: (s) => {
      const fam = Math.floor(s[0] * 4) % 4, f = VOID9_FAM[fam], pal = Math.floor(s[1] * 6) % 6;
      const shot = Math.floor(s[2] * 9) % 9, side = s[3] < 0.5 ? 1 : -1, rv = f.k * 2;
      const at = f.ya + Math.sqrt(Math.max(0.5 * f.ka - 0.25, 0)), apex = f.ys + Math.sqrt(Math.max(rv * rv - (rv - 2) * (rv - 2), 0));
      const c = { fam, famA: fam, famB: fam, fmT: 1, mood: 0, nextMorph: 20 + Math.floor(s[3] * 16), ev: 0, evA: 0, evB: 0, ya: f.ya, ys: f.ys, rv, ka: f.ka, t0: at + 0.25, apex, Ly: VOID9_LY, seed: Math.floor(s[2] * 3) % 3,
        side, pet: [12, 16, 8, 12][Math.floor(s[3] * 4) % 4], legs: [], b0: 0, mode: 0,
        palA: pal, palB: pal, pm: 1, bars: 0, shot, shotT: 1, shotN: 0, hold: -1, dropN: Math.floor(s[0] * 3) % 3,
        mvA: 1, mvDir: 1, grow: 0, burst: 0, burstT: 0, kick: 0, hitW: 9, kickW: 9, glass: 0.6, spin: s[0] * 6.283, pd: 0, lastLeg: null };
      c.air=0;c.airV=0;c.lowA=0;c.lowV=0;c.unf=1;c.unP=0;c.unT=0;c.tps=Math.floor(s[1]*8)%8;
      // (v24) the viewpoint director: seconds since the last viewpoint change, when the clock forces the next one, pending climb / dive
      c.rN=1;c.rT=40;c.rNx=18;c.vpT=0;c.vpNext=10+6*s[3];c.vpN=0;c.want=null;c.roofT0=-1e9;c.roofN=0;c.lowDone=0;c.shT=0;c.noV=false;
      const t = void9Shot(c, 0);
      c.cam = t.slice(); c.camV = [0, 0, 0, 0, 0, 0];
      return c;
    },
    // one bay (one gilded transverse arch) per beat; a crossing every 2 bars where the route goes straight on, turns
    // left or right, climbs a lantern into the level above or dives a well into the level below (builds climb,
    // breakdowns dive, drops climb when they can); every 4 bars a new camera shot; drops swap the glass and play one
    // of three moves (barrel roll, sideways sweep, vault rise). Zooming out pulls the camera back along the nave and up
    // toward the vault and widens the lens.
    frame(V, F, dt) {
      const c = V.c, bps = (F.bpm > 0 ? F.bpm : 120) / 60, inf = Number.isFinite(PTR.inf) ? PTR.inf : 0, B = V.trav;
      const sdt = Math.min(Math.max(Number.isFinite(dt) ? dt : 1 / 60, 0), 0.1);
      c.Bnow = B;
      c.grow = ease(c.grow, F.build, sdt, F.build > c.grow ? 0.8 : 1.8);
      c.mode = F.build > 0.45 ? 1 : F.breakdown > 0.6 ? 2 : 0;
      const dropEdge = F.onDrop || (F.drop > 0.85 && c.pd < 0.5); c.pd = F.drop;
      // (v11) a new shot only changes the target: the pose follows it through a spring (an interrupted change used to
      // restart from a standstill, which stopped the camera dead in one frame)
      const newShot = (k) => { c.shot = k; c.shotN++; c.shT = 0; };
      if (!c.cont0) { c.cont0 = 1; void9Continue(c, B); }
      void9Leg(c, B);
      if (dropEdge) {
        c.shB = 4;
        c.burstT = 1; c.palB = (c.palA + 1 + Math.floor(rand() * 5)) % 6; c.pm = 0;
        c.mvA = 0; c.mvDir = rand() < 0.5 ? -1 : 1; c.dropN = (c.dropN + 1) % 3; c.mvUp = c.cam[3] > 0.6 ? -0.6 : 1;
        newShot(void9Next(c));
        // (v24) no forced re-plan here any more (it turned the route on most drops on the top level, where it cannot climb): the
        // viewpoint director below takes the drop as its cue
      }
      c.burstT *= Math.exp(-sdt * 1.15);
      c.burst = ease(c.burst, c.burstT, sdt, 0.14);
      { const kT = clamp((F.kick || 0) * S.dose, 0, 1.5);
        c.kick = ease(c.kick || 0, Math.max(kT, (c.kick || 0) * Math.exp(-sdt * 3.8)), sdt, kT > (c.kick || 0) ? 0.045 : 0.28); }
      if (F.onHit && c.hitW > 0.45) c.hitN = ((c.hitN || 0) + 1) % 16;   // (Dec 8) which quarters of the city flash their glass on this snare
      c.hitW = (F.onHit && c.hitW > 0.45) ? 0 : Math.min(c.hitW + sdt * 1.45, 9);
      c.kickW = (F.onKick && c.kickW > 0.35) ? 0 : Math.min(c.kickW + sdt * 0.85, 9);
      c.glass = ease(c.glass, 0.38 + 0.82 * F.mid, sdt, 0.24);
      // (v11) light shafts: sub and bass (levels and onsets) pour coloured light down through the windows; builds thicken
      // them, phrase events and drops make them blaze. Light only, so it may hit fast (60 ms attack, 350 ms release).
      const bl = 0.5 * ((BANDS.lv[0] || 0) + (BANDS.lv[1] || 0)), bon = Math.max(BANDS.on[0] || 0, BANDS.on[1] || 0);
      c.evSh = ease(c.evSh || 0, c.shB > 0 ? 1 : 0, sdt, 0.9);
      // (Dec 4) the air band thins the shafts into a glitter of light too (a little: they stay the low end's)
      const hl = 0.5 * ((BANDS.lv[6] || 0) + (BANDS.lv[7] || 0));
      const shT = ((0.12 + 1.3 * bl * bl + 0.45 * hl * hl + 0.45 * bon) * (1 + 0.75 * c.evSh) + 0.45 * c.grow + 0.65 * c.burst) * S.dose;
      c.sh = ease(c.sh || 0, shT, sdt, shT > (c.sh || 0) ? 0.10 : 0.48);
      // blackout (a phrase event, and half of one in breakdowns): the stone and haze go dark, only glass, lamps and
      // shafts burn; the rainbow cascade spins the arches' rainbow along the nave for two bars
      c.bk = ease(c.bk || 0, c.bkB > 0 ? 0.65 : F.breakdown > 0.6 ? 0.32 : 0, sdt, 0.45);
      c.rc = (c.rc || 0) + sdt * bps * 0.22 * (c.rcB > 0 ? 1 : 0) * (0.55 + 0.45 * F.kick);
      // phrases: a new glass palette every 8 bars (and on every new level), a new camera shot every 4 bars
      if ((F.onBar || F.onSceneBar)) {
        c.bars++;
        if (c.bkB > 0) c.bkB--; if (c.shB > 0) c.shB--; if (c.rcB > 0) c.rcB--; if (c.airB > 0) c.airB--;
        if (c.bars % 64 === 36 && F.build < 0.3 && !(c.airB > 0) && void9Mod(Math.sin(c.bars * 12.9898 + c.seed * 78.233) * 43758.5453, 1) < 0.5) c.airB = 4;   // (own hash: the route's random stream is untouched)
        // (v11) phrase events, every 8 bars outside builds: a blackout nave, a shaft storm or a rainbow cascade
        if (c.bars % 8 === 4 && F.build < 0.3) { const r = rand(); if (r < 0.16) c.bkB = 2; else if (r < 0.38) c.shB = 4; else if (r < 0.56) c.rcB = 2; }
        if (c.bars % 8 === 0 && c.pm >= 1) { c.palB = (c.palA + 1 + Math.floor(rand() * 5)) % 6; c.pm = 0; }
        if (c.bars % 4 === 0 && !dropEdge && !((c.shT || 0) < 6)) newShot(void9Next(c));   // (v24) a shot is held at least 6 s
        // (v12) a new route mood every 16 bars; the nave morphs into another family every 24-40 bars (over 4 bars)
        if (c.bars % 16 === 8) c.mood = Math.floor(rand() * 4);
        if (c.bars >= (c.nextMorph ?? 1e9) && (c.fmT ?? 1) >= 1 && F.build < 0.3) { c.famA = c.famB ?? c.fam; c.famB = (c.famA + 1 + Math.floor(rand() * 3)) % 4; c.fmT = 0; c.nextMorph = c.bars + 24 + Math.floor(rand() * 16); }
        // (v12) set pieces, 4 bars: 1 procession (the windows ignite bay by bay down the nave), 2 gold ascension (bands of
        // gold light rise up the whole elevation), 3 negative nave (the stone glows as glass, the glass goes dark)
        if (c.evB > 0) c.evB--;
        if (c.bars % 8 === 0 && !c.evB && !c.bkB && !c.shB && !c.rcB && F.build < 0.3 && rand() < 0.42) { c.ev = 1 + Math.floor(rand() * 3); c.evB = 4; }
      }
      if (dropEdge && !c.evB && rand() < 0.35) { c.ev = 1 + Math.floor(rand() * 3); c.evB = 4; }
      // (the set piece comes on phrases only: a drop already has its own moves)
      c.evA = ease(c.evA || 0, c.evB > 0 ? 1 : 0, sdt, c.evB > 0 ? 0.6 : 0.8);
      if (!(c.evB > 0) && c.evA < 0.01) c.ev = 0;
      if ((c.fmT ?? 1) < 1) c.fmT = Math.min(1, c.fmT + sdt * bps / 20);
      void9Fam(c);
      if (c.hold >= 0 && c.shot !== c.hold) newShot(c.hold);
      c.onTop = void9At(c, B).p[1] > -0.5;
      // (v23) the halls' low shots are never carried up onto the top level (a fixed swap: no rand(), the route stream is untouched)
      if (c.onTop && (c.shot === 12 || c.shot === 13)) newShot(c.shot === 12 ? 0 : 2);
      // (v24) VIEWPOINT DIRECTOR. The viewpoints (the city, above the roofs, the descent, the halls, low among the piers) used to change
      // only by chance (a dive at 1 in ~40 crossings on the top level) and on a fixed clock (the roof at 40 s), so most visits never
      // left the city. Now every visit moves on: on a musical cue (a drop, a new section, a phrase with a confident beat) once the
      // present viewpoint has had 9 s, or on its own clock (12 to 20 s after the last change, at the next bar, or at once without a
      // beat). From the city: the first change rises above the roofs, the next dives down a lantern (the route steers to one); in the
      // halls: first down among the piers (a low shot), then up again (or deeper from the first hall). All of them are travelled.
      {
        const bt = F.conf > 0.35 && F.bpm > 40 && !F.silent, hs = (n) => void9Mod(Math.sin(n * 12.9898 + c.seed * 78.233 + 3.1) * 43758.5453, 1);
        c.vpT = (c.vpT || 0) + dt; c.tourT = c.tourT || 0;
        const lvC = c.camLv ?? 0;
        if (c.lvSeen === undefined) c.lvSeen = lvC;
        if (lvC !== c.lvSeen) { c.lvSeen = lvC; c.vpT = 0; c.lowDone = 0; c.want = null; c.vpNext = 12 + 8 * hs(++c.vpN); c.vpWhy = 'arrive' + lvC; }
        const tpR = c.tourT - c.roofT0, roofOn = tpR < 17, vAhead = c.legs.some((L) => L.tb + L.T > B && (L.kind === 'U' || L.kind === 'D'));
        c.noV = roofOn || c.vpT < 14 || !!c.want || !!c.jOn;   // (Nov 22) the zoom journey owns the route while the wheel is in
        const cue = dropEdge ? 'drop' : F.onSection ? 'section' : F.onPhrase && bt ? 'phrase' : '';
        let go = '';
        // nothing new while the camera rises or hangs above the roofs; on its way back down only the dive may be planned (so the descent
        // follows the roof view without a long wait in the city)
        if (!c.jOn && tpR >= 11 && !c.want && !vAhead && (!roofOn || (c.onTop && (c.camLv ?? 0) >= 0))) {
          if (cue && c.vpT > 9) go = cue;
          else if (c.vpT > c.vpNext && (!bt || F.onBar || F.onDownbeat || c.vpT > c.vpNext + 4)) go = 'clock';
        }
        if (go) {
          const replan = () => { const i = c.legs.findIndex((L) => L.tb > B); if (i > 0) c.legs.length = i; };
          let act = '';
          if (c.onTop && lvC >= 0) {
            if (!roofOn && (c.roofN === 0 || tpR > 75)) { c.roofT0 = c.tourT; c.roofN++; act = 'roof'; }
            else { c.want = 'D'; replan(); act = 'dive'; }
          } else if (!c.onTop && lvC < 0) {
            if (!c.lowDone) { c.lowDone = 1; newShot(c.shotN % 2 ? 12 : 13); act = 'low'; }
            else { c.want = lvC <= VOID9_LOW || hs(c.vpN + 0.5) < 0.65 ? 'U' : 'D'; replan(); act = c.want === 'U' ? 'climb' : 'dive'; }
          }
          if (act) { c.vpT = 0; c.vpNext = 12 + 8 * hs(++c.vpN); c.vpWhy = go + ':' + act; }
        }
        // shots change every 4 bars; without bars (no beat) on their own clock
        c.shT = (c.shT || 0) + dt;
        if (c.shT > 18 && (!bt || F.onBar)) newShot(void9Next(c));
      }
      // (v25) THE CITY RISES: a rise event (a new section, a drop, a strong impact, or a slow clock: 12-20 s, on a bar) deals the skyline
      // anew (shader v9Rise: keeps pushed up on the top level, keeps rising out of / sinking into the cut in the cutaway); at least 5 s apart
      { c.rT = (c.rT ?? 40) + sdt; const btR = F.conf > 0.35 && F.bpm > 40 && !F.silent;
        const cueR = dropEdge || F.onSection || (F.onImpact && (F.impact || 0) > 0.65);
        if ((cueR && c.rT > 10) || (c.rT > (c.rNx ?? 18) && (!btR || F.onBar || c.rT > c.rNx + 5))) {
          c.rN = ((c.rN ?? 1) + 1) % 16; c.rT = 0; c.rNx = 18 + 10 * void9Mod(Math.sin(c.rN * 7.13 + c.seed * 3.7) * 43758.5453, 1); } }
      // (v23) the banners: on a new section they roll up to their rods and drop again bearing new arms (fast up, a falling drop)
      if (F.onSection && !(c.unP > 0)) c.unP = 1;
      if (c.unP === 1) { c.unf = Math.max(0, (c.unf ?? 1) - dt * 4); if (c.unf <= 0) { c.unP = 2; c.unT = 0; c.tps = ((c.tps || 0) + 1) % 8; } }
      else if (c.unP === 2) { c.unT += dt; const u = Math.min(1, c.unT / 0.8); c.unf = u * u; if (u >= 1) c.unP = 0; }
      if (F.breakdown > 0.6 && c.shot !== 3 && c.shot !== 1 && c.shot !== 7 && !c.onTop) newShot(3);
      // smoothed heading: yaw and pitch averaged over a beat so turns ease in and out
      let yaw = 0, pitch = 0;
      // zoom: below 1 the camera trails further back along its own route (up to 22 bays: the same view the route had
      // that many beats ago, so it is always inside the cathedral and turns smoothly), rises to gallery height and
      // widens the lens; above 1 the lens narrows. The trail is eased so a fast wheel never whips the camera.
      // (v13 zoom contract) every zoom term is applied after the springs, straight from the engine's zoom spring, so the
      // picture stops when the hand stops. Below ~0.5 a second stage begins: the vault is sliced away by a cut plane
      // that descends from above, the camera rises through it and tilts down, and at 0.15 the whole building is seen
      // from above as a glowing cutaway plan (naves, crossings, lantern shafts and wells into the levels below).
      // a very short critically damped pre-filter (settles in ~0.1 s) only rounds off the engine spring's start, whose
      // acceleration step would otherwise jolt a camera that moves 20 bays over the zoom range
      // (v15) the wheel owns the wide view again: below 1 the camera trails back along its own route and rises over the
      // cutaway plan, above 1 the lens goes telephoto. Every term is applied after the springs, so the picture stops when
      // the hand stops (the v14 build had made zoom optical only, which left the framing almost unchanged on a zoom
      // gesture: the sweep measured 67 % of zoom steps with no visible change).
      const zl = Math.log(clamp((PTR.zoom || 1) * (V.kz ?? 1), 0.1, 4));
      if (c.zl == null || !Number.isFinite(c.zl)) { c.zl = zl; c.zv = 0; }
      { const zx = [c.zl], zv = [c.zv]; void9Spring(zx, zv, [zl], 40, Math.min(dt, 0.1)); c.zl = zx[0]; c.zv = zv[0]; }
      const zm = Math.exp(c.zl), zU = clamp((1 - zm) / 0.85, 0, 1);
      // (Nov 22) THE ZOOM JOURNEY. Past 1.04 the wheel no longer narrows the lens onto one spot (the old end of the range sat
      // squashed against a single arch): it leads the camera forward along its own route, which is laid out as a cycle of shafts
      // while the wheel is in (helpers: void9JWant). Every step of the wheel is a step along the path, the same path forward and
      // back: down a lantern shaft, through the great hall, up the next shaft and out into the citadel on the far side (at about
      // 2.2, which a mirrored or folded view still reaches), and on along it to 2.5. Arming lays the cycle out beyond the visible
      // window (the lead is still about 0 then); back under 1.035 the cycle ahead is dropped and the route goes its own way again.
      // The Auto Show's framing stays under 1 (scene.json close .9), so its camera never takes the journey.
      const zJ0 = 1.04, zJ1 = 2.2;
      if (!c.jOn && zm > zJ0 + 0.005) {
        c.jOn = true; c.want = null;
        const i = c.legs.findIndex((L) => L.tb > B + 9); if (i > 0) c.legs.length = i;
        let n = 0, dL = null, uL = null;
        for (const L of c.legs) if (L.tb + L.T > B && L.kind === 'D' && !dL) dL = L;
        while (n++ < 40) { const L = void9Push(c); if (L.kind === 'D' && !dL) dL = L; if (L.kind === 'U' && Math.round(L.C[1] / c.Ly) + 1 >= 0 && (dL || L.C[1] < -0.5)) { uL = L; break; } }
        // (Nov 23) the wheel is shared out by stage, not by beats: the approach to the lantern, the drop down the shaft, the hall, the
        // climb, the citadel on the far side each get their own stretch of the wheel (the shafts the longest), so a sweep is a voyage
        // (each stretch's share is its length in beats times a weight: the shafts 2.4, the hall and the far citadel 1.4, the approach 1)
        const keys = [0], ws = [0];
        const add = (b, w) => { const kk = Math.max(b - B, keys[keys.length - 1] + 0.5); ws.push(ws[ws.length - 1] + (kk - keys[keys.length - 1]) * w); keys.push(kk); };
        if (uL && dL && dL.tb < uL.tb) { add(dL.tb + 2, 1); add(dL.tb + dL.T - 2, 2.4); add(uL.tb + 2, 1.4); add(uL.tb + uL.T - 2, 2.4); add(uL.tb + uL.T + 6, 1.4); }
        else if (uL) { add(uL.tb + 2, 1); add(uL.tb + uL.T - 2, 2.4); add(uL.tb + uL.T + 6, 1.4); }
        else add(B + 60, 1);
        c.jK = keys; c.jUs = ws.map((w) => w / ws[ws.length - 1]); c.jL = keys[keys.length - 1];
      } else if (c.jOn && zm < zJ0 - 0.005) {
        c.jOn = false;
        const i = c.legs.findIndex((L) => L.tb > B + 9); if (i > 0) c.legs.length = i;
        c.vpT = Math.min(c.vpT || 0, 6);
      }
      const jU = clamp(Math.log(zm / zJ0) / Math.log(zJ1 / zJ0), 0, 1), jX = clamp(Math.log(zm / zJ1) / Math.log(2.5 / zJ1), 0, 1);
      let lead = 0;
      if (c.jOn) {
        const K = c.jK || [0, c.jL || 40], U = c.jUs || [0, 1];
        let i = 1; while (i < U.length - 1 && jU > U[i]) i++;
        const f = clamp((jU - U[i - 1]) / Math.max(U[i] - U[i - 1], 1e-3), 0, 1);
        lead = K[i - 1] + (K[i] - K[i - 1]) * f + 8 * jX;
      }
      // (v13) set piece "over the roofs": now and then (a phrase or a drop) the camera itself rises out through the
      // opened vault for 4 bars, sees the glowing plan of the cathedral from above and dives back in. It uses the same
      // continuous pose as the zoom-out (the realm's own move, independent of the user's zoom; the trail stays the user's)
      c.tourT=(c.tourT||0)+dt*S.speed;
      // (v15) the roof tour is a rare set piece, not the home view. The old schedule spent about two thirds of every
      // visit above the roofs or descending through them, where the realm reads as a tiled model and none of the
      // arches, glass or light is on screen. A visit now opens inside the nave and climbs out once every 170 s
      // (a 4 s rise, 7 s above the roofs, a 4 s dive back in; all boundaries are still C2 smooth).
      const ss=(a,b,x)=>{const u=clamp((x-a)/(b-a),0,1);return u*u*u*(u*(6*u-15)+10);};
      const tp=c.tourT-c.roofT0, roof=c.jOn?0:ss(0,4,tp)*(1-ss(13,17,tp));   // (v24) started by the viewpoint director (was a fixed 40 s / 110 s clock); (Nov 22) not during the zoom journey
      { const x = [c.air || 0], v = [c.airV || 0]; void9Spring(x, v, [roof], 1.3, Math.min(dt, 0.1)); c.air = clamp(x[0], 0, 1); c.airV = v[0]; }
      const zo = 1 - (1 - zU) * (1 - 0.97 * c.air);   // (a smooth union: a max() kinked the camera when the two crossed)
      // (Nov 22) wider than the Auto Show's far view (.2) the camera keeps rising over the city and tilts a little more onto it, down
      // to the wheel's end (.15) and on through the extra pull-back a fold adds (.135; .11 in the 2 to 4 folds), so a mirrored or
      // folded view can scroll out and see more of the city.
      const zX = Math.pow(clamp((0.2 - zm) / 0.09, 0, 1), 1.5);
      // (v23) while a hall low shot (12, 13) is held, the first stage of the zoomed-out pose (centred at gallery height) gives way to it, so the
      // Auto Show's home framing comes down among the piers for those shots. Through a spring (C1 smooth); never in the cutaway stage
      { const x = [c.lowA || 0], v = [c.lowV || 0]; void9Spring(x, v, [(c.shot === 12 || c.shot === 13) && !c.onTop ? 1 : 0], 1.9, Math.min(dt, 0.1)); c.lowA = clamp(x[0], 0, 1); c.lowV = v[0]; }
      const lowK = c.lowA * (1 - void9Smooth((zo - 0.62) / 0.18));
      const wC = void9Smooth((zo - 0.62) / 0.18), uB = clamp((zo - 0.7) / 0.3, 0, 1), sB = uB * uB * (2 - uB), sP = void9Smooth((zo - 0.66) / 0.26) * 0.75 + 0.25 * uB * uB, zs = void9Smooth(zo * (1 - 0.8 * lowK));
      c.trail = 22 * Math.pow(zU, 1.2) * (1 - 0.55 * sB);
      const Bc = Math.max(B - c.trail, c.legs[0].tb + 0.6) + lead, yw = 0.25 * (1 + 2.5 * zs);
      for (let k = -2; k <= 2; k++) { const a = void9At(c, Bc + k * yw); pitch += a.pitch / 5; }
      // (v24) the heading over a much wider window (was +-2.5 x yw): a quarter turn now eases in and out over about a bar and a half
      const hY = 1.0 * (1 + 0.5 * zs);
      yaw = void9YawW(c, Bc, hY);
      // heading rate (rad/s) for the bank: the camera leans into a turn in proportion to how fast it is turning, like a glider
      c.bR = ease(c.bR ?? 2, Math.min(8, Math.max(0, (B - (c.Bp ?? B)) / Math.max(dt, 1e-3))), dt, 0.5); c.Bp = B;
      const yRs = (void9YawW(c, Bc + 0.5, hY) - void9YawW(c, Bc - 0.5, hY)) * c.bR;
      const A = void9At(c, Bc), L = A.L;
      c.camLv = Math.round(A.p[1] / c.Ly);
      // (Nov 22) a new glass palette on a new level is read at the route's present, so scrubbing the zoom journey back and forth
      // through a shaft never deals palettes
      { const Lp = void9At(c, B).L; if (Lp !== c.lastLeg) { if (c.lastLeg && (c.lastLeg.kind === 'U' || c.lastLeg.kind === 'D') && c.pm >= 1) { c.palB = (c.palA + 1 + Math.floor(rand() * 5)) % 6; c.pm = 0; } c.lastLeg = Lp; } }
      if (c.pm < 1) { c.pm = Math.min(1, c.pm + sdt * bps / (c.burstT > 0.3 ? 1.4 : 4.5)); if (c.pm >= 1) c.palA = c.palB; }
      const ms = clamp(Number(S.motionSmooth) || 0, 0, 1);
      const tg = void9Shot(c, B);
      // (v19) the shots over the wall tops are for the top level only: cap their height (and steer away from them) from a few beats
      // before the route leaves it until a little after it is back
      let opn = true;
      for (let k = -2; k <= 7; k++) { const a = void9At(c, Bc + k), v = a.L.kind === 'U' || a.L.kind === 'D'; if (a.p[1] < -0.5 || (v && a.s > a.L.sA - 3 && a.s < a.L.sB + 3)) { opn = false; break; } }
      if (!opn) { tg[1] = Math.min(tg[1], c.ys - 1.0); tg[3] = Math.min(tg[3], 0.4); }
      // (v13) a high shot never rides a climb or dive into a level whose arch tunnels would then have to pull it down
      // fast (the rare lurch): near a vertical leg its height target stays under the tunnels' opening
      if (!c.camV) c.camV = [0, 0, 0, 0, 0, 0];
      // (v24) the shot's look-aside angle has its own slow spring (settles in ~3 s, was ~0.9 s with the rest of the pose) and is
      // bounded to 0.9 rad, so a new shot never swings the view round: it drifts there while the camera travels on
      { const y0 = c.cam[2], v0 = c.camV[2];
        void9Spring(c.cam, c.camV, tg, 5.5 - 3 * ms, sdt);
        const x = [y0], v = [v0]; void9Spring(x, v, [clamp(tg[2], -0.9, 0.9)], 1.6 - 0.5 * ms, sdt); c.cam[2] = x[0]; c.camV[2] = v[0]; }
      let [lat, hgt, yawO, pitO, foc, roll] = c.cam;
      // lateral offsets fade out round turns and shafts; the camera stays in the nave or in the shaft
      const att = void9Smooth(A.away / 2);
      lat *= att;
      // drop move over 6 beats: barrel roll, sideways sweep or vault rise (in turn)
      // (v24) over 12 beats (was 6), and no whole barrel roll any more: a slow bank out and back instead; the sideways look is smaller
      c.mvA = Math.min(1, c.mvA + dt * bps / 12);
      const mv = void9Smooth(c.mvA), arc = Math.sin(Math.PI * mv);
      let rollD = 0;
      if (c.dropN === 0) roll += c.mvDir * 0.22 * arc;
      else if (c.dropN === 1) yawO += c.mvDir * 0.45 * arc;
      else { pitO += 0.9 * arc * (c.mvUp ?? 1); foc *= 1 - 0.2 * arc; }   // (v11) direction fixed at the drop (it flipped mid-move)
      roll += 0.04 * Math.sin(B * Math.PI / 16);
      // (v15) bank into the corners: the camera leans into a quarter turn like a bird instead of sliding round flat.
      // The bank is a smooth bump over the arc (zero at both ends of every leg), and it rides the same view spring as
      // the rest, so it can never step. Light and view angles only; the path itself is untouched.
      // (v24) the bank follows the eased heading's turn rate (smooth, zero between turns, at most ~14 degrees), with a slight dip of the nose
      const bank = 0.24 * Math.tanh(yRs / 0.6);
      roll += bank * (1 - 0.5 * zs); pitO -= 0.05 * Math.abs(bank) / 0.24;
      // now and then, passing straight under a lantern, the camera gazes up the shaft and turns a full circle
      let spinY = 0;   // (v11) a whole turn, added after the zoom scaling below (scaled, it left a fraction of a turn that snapped back)
      // (v13) the spin is an event in time: it is read at the route's present (B), never at the zoom trail, so zooming
      // can never replay or scrub it
      const A0 = Bc === B ? A : void9At(c, B), L0 = A0.L;
      if (L0.spin) { const u = clamp((A0.s - 0.3) / 7.4, 0, 1), bump = Math.pow(Math.sin(Math.PI * u), 2) * (1 - zs); pitO += (1.45 - pitO) * bump; spinY = L0.spin * 6.2832 * void9Smooth(u); lat *= 1 - bump; }
      hgt += 0.8 * c.grow;
      // rise a little over the balustrade of a lantern well
      if (L.lant) hgt = Math.max(hgt, 0.35 + 0.45 * void9Smooth(2.4 - Math.hypot(A.p[0] - L.C[0], A.p[2] - L.C[2])));
      const pv = Math.abs(A.pitch) / (Math.PI / 2), tf = A.L.kind === 'S' ? 0 : A.p[3];
      const pull = 0;
      const hd = VOID9_DIR[tf < 0.5 ? L.d : L.g];
      const vert = pv > 0.5, sg = L.kind === 'D' ? -1 : 1;
      // far out the camera hangs centred at gallery height, so the whole elevation from the mirror floor to the vault
      // fills the wide lens and the nave runs away into the haze
      yawO += spinY; roll += rollD;
      const cy = A.yaw;   // right vector from the unsmoothed heading keeps offsets inside the nave
      const P = A.p;
      let x = P[0] - Math.cos(cy) * lat, y = P[1] + hgt, z = P[2] + Math.sin(cy) * lat;
      if (vert) y -= sg * pull; else { x -= hd[0] * pull; z -= hd[1] * pull; }
      // inside an arch tunnel the camera stays within the arches' opening. The cap is continuous in time: it is the
      // tunnel's top plus 1.6 units per beat of route time to the nearest tunnel entry ahead or exit behind (found by
      // sampling the camera's own future and past positions and bisecting the boundary), so the camera glides down
      // before a tunnel and back up after it
      { // absolute cap height for the camera at route time b (none while the route climbs or dives)
        // (v11) a sample's cap is carried over relative to its own route point, with the height difference to the camera's
        // route point taken modulo the world's 8-level period: samples beyond the level wrap (or across a climb) used to
        // return another level's cap, which pulled the camera ~12 units up into a vault for a few frames
        const per = 8 * c.Ly, wrapD = (d) => d - per * Math.round(d / per);
        const capAt = (a, px, pz) => { if (a.p[4] > 0) return 1e3; const lv = Math.round(a.p[1] / c.Ly), top = void9TunCap(c, px, pz, lv); const dh = wrapD(a.p[1] - A.p[1]); return top > 999 || Math.abs(dh) > 0.9 * c.Ly ? 1e3 : A.p[1] + dh + lv * c.Ly - a.p[1] + top + 0.6 * Math.max(0, Math.abs(dh) - 1); };
        const latC = lat * (1 - zs);   // (v13) the cap is found where the camera will really be (centred when zoomed out)
        const camAt = (b) => { const a = void9At(c, b), t = a.p[3] < 0.5 ? a.L.d : a.L.g, h = VOID9_DIR[t];
          return capAt(a, a.p[0] - Math.cos(a.yaw) * latC - h[0] * pull, a.p[2] + Math.sin(a.yaw) * latC - h[1] * pull); };
        const lim = A.p[1] + 30;
        let cap = Math.min(vert ? 1e3 : capAt(A, P[0] - Math.cos(cy) * latC, P[2] + Math.sin(cy) * latC), lim);
        for (const dir of [1, -1]) {
          let lo = 0, hi = -1, top = lim;
          for (let k = 1; k <= 24; k++) { const b = Bc + dir * k * 0.25; if (b < c.legs[0].tb) break; const v = camAt(b); if (v < 1e3) { hi = k * 0.25; top = v; break; } lo = k * 0.25; }
          if (hi > 0) { for (let it = 0; it < 6; it++) { const m = (lo + hi) / 2, v = camAt(Bc + dir * m); if (v < 1e3) { hi = m; top = v; } else lo = m; } cap = Math.min(cap, top + 1.6 * (hi < 1 ? hi * hi / 2 : hi - 0.5)); }
        }
        // eased (rounds the kink between leaving one tunnel and approaching the next), never more than 0.3 above the cap
        c.capS = Math.min(c.capS == null || Math.abs(c.capS - cap) > 20 ? cap : ease(c.capS, cap, dt, 0.15), cap + 0.3);
        if (y > c.capS - 2.1) y = c.capS - 1.1 - Math.exp(-(y - c.capS + 2.1));
        // (v11) the camera's offset from its route point follows a spring (the route itself is exact and smooth); the
        // tunnel cap is applied to the sprung height as well, so the camera never enters an arch
        const oT = [x - P[0], y - P[1], z - P[2]];
        if (!c.oX) { c.oX = oT.slice(); c.oV = [0, 0, 0]; }
        // near the cap the vertical spring stiffens smoothly (up to x3), so a descending cap never catches the camera
        const omO = 9 - 5 * ms, nearC = clamp((P[1] + c.oX[1] - (c.capS - 3)) / 2, 0, 1);
        const hx = [c.oX[0], c.oX[2]], hv = [c.oV[0], c.oV[2]], yx = [c.oX[1]], yv = [c.oV[1]];
        void9Spring(hx, hv, [oT[0], oT[2]], omO, sdt); void9Spring(yx, yv, [oT[1]], omO * (1 + 2 * nearC * nearC * (3 - 2 * nearC)), sdt);
        c.oX = [hx[0], yx[0], hx[1]]; c.oV = [hv[0], yv[0], hv[1]];
        // (v13) the zoomed-out pose is blended in after the spring: centred over the route point at gallery height, then
        // rising through the cut to just under the next floor (the cut below it); the tunnel cap is released once the
        // tunnel rings have thinned away (shader, same zoom span)
        const tfT = void9Smooth((P[1] + 0.9 * c.Ly) / (0.7 * c.Ly));
      const hZ = c.t0 + 1.4 + (22 + 20 * tfT - c.t0 - 1.4) * sB + (16 + 20 * tfT) * zX * sB, cR = void9Smooth((zo - 0.7) / 0.18);
        x = P[0] + c.oX[0] * (1 - zs); y = P[1] + c.oX[1] + (hZ - c.oX[1]) * zs; z = P[2] + c.oX[2] * (1 - zs);
        { const m = c.capS - 0.35, u = (m - y) / 0.3, yc = m - 0.3 * (u > 30 ? u : Math.log1p(Math.exp(u))); y = yc + (y - yc) * cR; } }   // smooth soft-min: no kink
      const pitA = pitch + 0.1 * (1 - pv) - 0.08 * c.grow + PTR.y * inf * 0.04;
      pitch = pitch + pitO * (1 - pv) - 0.08 * c.grow + PTR.y * inf * 0.04;
      // (Nov 22) zoomed in, the lens only narrows a little (to 1.12x at 2.5): the journey carries the zoom, not a telephoto
      foc = (foc * (1 + 0.12 * clamp(Math.log(Math.max(zm, 1)) / Math.log(2.5), 0, 1)) *(1 - 0.5 * zo * (1 - 0.5 * lowK) + 0.2 * sB) * (1 - 0.1 * zX)) * (1 + 0.25 * c.grow) * (1 - 0.12 * c.burst);
      c.spin = (c.spin + sdt * bps * 0.045 * (1 + 2.2 * c.burst)) % 6.2832;
      const mix = c.pm < 1 ? void9Smooth(c.pm) : 0;
      // (v11) view angles through a spring too; targets are unwrapped to the spring's own turn so a completed barrel roll
      // or lantern spin (a whole turn) never unwinds
      const TAU = 6.283185307, aT = [yaw + yawO + PTR.x * inf * 0.12, clamp(pitch, -1.5, 1.5), roll];
      if (!c.aX) { c.aX = aT.slice(); c.aV = [0, 0, 0]; }
      for (const i of [0, 2]) aT[i] += TAU * Math.round((c.aX[i] - aT[i]) / TAU);
      void9Spring(c.aX, c.aV, aT, 10 - 5.5 * ms, sdt);
      // (v13) zoomed-out view angles, unsprung: the route's heading (averaged over a wider window), pitch tilting down
      // onto the cutaway plan in the second stage; blended in after the spring
      const tfV = void9Smooth((P[1] + 0.9 * c.Ly) / (0.7 * c.Ly));
      const aZ = [yaw + spinY + PTR.x * inf * 0.12, pitA + (-1.12 + 0.55 * tfV - 0.16 * zX - pitA) * sP, rollD], aF = [0, 0, 0];
      // unwrapped against their own previous values (both are continuous; a completed spin or roll restarts at 0)
      if (!c.aZ) c.aZ = [aZ[0] + TAU * Math.round((c.aX[0] - aZ[0]) / TAU), 0, aZ[2] + TAU * Math.round((c.aX[2] - aZ[2]) / TAU)];
      for (const i of [0, 2]) { aZ[i] += TAU * Math.round((c.aZ[i] - aZ[i]) / TAU); c.aZ[i] = aZ[i]; }
      for (let i = 0; i < 3; i++) aF[i] = c.aX[i] + (aZ[i] - c.aX[i]) * zs;
      V.p1 = [x, y, z, foc];
      V.p2 = [aF[0], clamp(aF[1], -1.55, 1.55), aF[2], zm > 1 && zo < 0.01 ? -0.5 * Math.min(1, (zm - 1) / 1.5) : zo + 0.3 * zX];   // (v13) negative: zoomed in (Nov 22: half, the haze thins a little down the shafts)
      V.p3 = [c.grow, c.burst, Math.min(c.hitW, 9) + 16 * (c.hitN || 0), c.kick];   // (Dec 8) snare age + 16 x snare count
      // rainbow phase: per palette, eased through palette fades, drifting slowly along with the global hue
      const rp = [0.0, 0.62, 0.05, 0.45, 0.9, 0.3], ra = rp[c.palA], rb = rp[c.palB], rd = ((rb - ra + 1.5) % 1) - 0.5;
      // uP4.w: rainbow phase (fraction) + 60 x blackout (integer part; the shader only reads the phase through fract)
      // (v25) uP4.x: vault radius + 4 x centiseconds since the last rise event; uP5.x: kick wave age + 16 x rise event count
      V.p4 = [c.rv + 4 * Math.min(3000, Math.round((c.rT ?? 40) * 100)), c.ya, c.ys, (((ra + rd * mix) + 0.05 * Math.sin(B * Math.PI / 64) + c.rc) % 1 + 1) % 1 + Math.round(60 * clamp(c.bk, 0, 1)) + 64 * (c.ev || 0) + 256 * Math.round(31 * clamp(c.evA || 0, 0, 1))];   // (v12) + set piece kind and amount
      // (v13) uP5.w: the cut plane's height (1e4 = none); the level height is a shader constant now
      { const cut = P[1] + 3 * c.Ly + (c.ys + 0.4 - 3 * c.Ly) * wC, tfC = void9Smooth((P[1] + 0.9 * c.Ly) / (0.7 * c.Ly)), cutT = cut + (120 - cut) * tfC;
        V.p5 = [Math.min(c.kickW, 9) + 16 * ((c.rN ?? 1) % 16), c.spin, c.glass, wC > 0 && cutT < 119 ? cutT : 1e4]; }
      const pc = void9Colour(c.palA, c.palB, mix, 0.3 * Math.sin(((typeof D !== 'undefined' && Number.isFinite(D.hue)) ? D.hue : 0) * 6.2832));
      // the engine brightens the whole frame on a drop: hold this realm's colours back so the flash stays coloured, not white
      const dk = 1 / (1 + 0.5 * F.drop * F.drop);
      for (let i = 0; i < 15; i++) pc[i] *= dk;
      V.m1 = pc.subarray(0, 9);
      // uM2[2]: aisle vault ratio, route seed + 4 x rose petals, light shaft gain
      // (v18) smoothed bass: the one signal geometry may follow (attack 120 ms, release 400 ms), packed in the seed's fraction
      { const sb = clamp(Math.max(F.bass * 0.85, F.kick), 0, 1); c.smB = ease(c.smB || 0, sb, sdt, sb > (c.smB || 0) ? 0.14 : 0.45); }
      // (v23) uM2[2][2] = shaft gain (0..15.9) + 16 x (20 x banner unfurl + 21 x banner set)
      V.m2 = new Float32Array([pc[9], pc[10], pc[11], pc[12], pc[13], pc[14], c.ka, c.seed + 4 * c.pet + clamp(c.smB * 0.98, 0, 0.98), clamp(c.sh, 0, 15.9) + 16 * (Math.round(20 * clamp(c.unf ?? 1, 0, 1)) + 21 * ((c.tps || 0) % 8))]);
      c.dbg = 'f' + (c.famA ?? c.fam) + '>' + (c.famB ?? c.fam) + ' m' + (c.mood || 0) + ' ev' + (c.ev || 0) + ' sh' + c.shot;
      // (v11) the live journey, for a reseeded visit to pick up (void9Continue)
      if (!VOID9_J || VOID9_J.c === c || void9Tick() - VOID9_J.fc > 3) VOID9_J = { c, B, fc: void9Tick() };
    }
  },
