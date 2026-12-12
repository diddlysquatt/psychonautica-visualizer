  {
    key: 'boxx', name: 'BOXX 7', src: R_BOXX, cost: 1.6, phoneCost: 4.1, cont: [], continuousJourney: true, motionLP: 1,
    description: 'an endless dive through boxes, and each box opens onto a truly different world: a castle at sunset, a neon city, a giant toadstool forest, a clockwork yard of meshing gears, a crystal valley under an aurora, a candy land, a moon base, a pagoda village, a desert of pyramids, the Rubik towers, a circuit-board megacity, a basalt field in lava, a coral reef, a library of giant books, sky islands above the clouds, a snow forest, a cactus fiesta where cactuses built of cubes jump on the kick, and a yard of jack-in-the-boxes that fling their heads up on springs, plus mooncourt observatories, glasshouse gardens, a swinging bellfoundry and an airship harbour; the worlds come in a fresh order every visit, never repeating a run; the bass swells every structure, the kick sends a hop and a ring of light, the mids fill the windows and lanterns, the highs light stars and rims, and pulled right out the camera arcs high over each world and still dives through the next door', kalZoom: 1,
    fb: { zoom: 0, rot: 0, decay: 0.08, warp: 0, echo: 0, droste: 0, win: 0, key: 0.1, live: 0.2 },
    syms: [0],
    auto: { kal: [0], kalCycle: false, kalZoom: 1, transitions: ['portal', 'shatter'], kind: '3d', tier: 1, bars: 48,
      fx: { trails: 0.3, warp: 0.1, bloom: 0.7, chroma: 0.2 },
      notes: 'Unfolded framing follows the doorway all the way into each of the twenty-two worlds.' },
    init: (s) => boxxInit(s),
    frame(V, F, dt) { boxxFrame(V, F, dt); }
  },
