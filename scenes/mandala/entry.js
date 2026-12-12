  {
    key: 'mandala', cont: ['orient', 'sb'], name: 'DALA62', src: R_MANDALA, cost: 1.6, phoneCost: 4.4,
    // v25: the dive is endless, so the engine's 16-bar fresh visit (which restarted the dive every time) is off.
    // v26: the scene no longer cuts to a new family itself either (that was the owner's "skip"): one family per visit
    evolves: true,
    auto: { tier: 2, kind: 'flat', kal: [6, 8, 0, 12, 16, 5], kalCycle: true, kalZoom: 0.7, bars: 32, transitions: ['kaleido', 'vortex'], fx: { warp: 0.4 },
      notes: 'v12 (v12/b0_kal, kal1, kz05): the rose-window cathedral folds into full medallion mandalas at every fold; in the dive a fold centres the set as a jewel star (better than the off-centre unfolded dive); 2/3/4 slice the dive blob; kalZoom .5 no fuller than .7' },
    fb: { zoom: -0.002, rot: 0.0015, decay: 0.62, warp: 0.15, echo: 0.2, droste: 0, win: 0.75, key: 0.2, live: 0.4 }, syms: [0, 0, 0, 6, 6, 5, 8, 12, 16, 4, 3], kalZoom: 0.7,
    init: (s) => {
      // the family (power, boundary stretch, preferred period, cathedral cells per ring) comes from dalaSetMotif
      const c = dalaSetMotif({
        mirror: s[2] < .1,
        orient: s[0] * 6.283, sb: s[1],
        ph: 0, T: 0, Z: 0, la: s[1] * 6.283, laT: s[1] * 6.283, bloom: 0,
        cyc: null, cc: null, out: 0, wrap: 0, bars: 0, cutDeep: 1,
        // v26: dust visits sit about half as far outside the locus, so the dust is thicker and less stringy (glass and dust
        // still share the visits half and half)
        glass: s[3] < .5, kAdd: 0, de0: .0009 + .0014 * ((s[1] * 7.31) % 1),
        periodBias: .2 + .2 * s[1],
        // cathedral: stagger, medallion orientation, ring spin pattern
        catS: [0, .5, .25, .5][Math.floor(((s[0] * 5.3 + s[3] * 2.9) % 1) * 4)], catPhi: Math.floor(s[1] * 4) * Math.PI / 2,
        rdE: 1, rdO: [-1, -1, -1, 1, 0][Math.floor(((s[2] * 9.1 + s[0] * 1.7) % 1) * 5)],
        catZ: [1, 1, .5, .3][Math.floor(((s[3] * 6.1 + s[1] * 3.3) % 1) * 4)],
        flow: 0, rotE: 0, rotO: 0, wd: 1, wide: 0, pb: 0 }, s[0], s[1], s[2], s[3]);
      // v26b: high powers (5 and up) always visit the glass: their dust is thin and stringy, their connected sets fat
      if (c.pw >= 5) c.glass = true;
      return c;
    },
    frame(V, F, dt) {
      dalaFrame(V, F, dt);
      // v26: nothing cuts any more (drops and impacts are surges), so the trails no longer have to be cleared on them; the
      // glow echo and trails stay low (pass 28 Nov), so no haze sits over the fine detail
      this.fb.warp = 0.15; this.fb.echo = 0.14; this.fb.decay = 0.56;
    }
  },
