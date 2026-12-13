  {
  // ECH0 (Claude, 22 Nov 2026; rebuilt 10 Dec 2026 as "three flower dancers and their echo"): three little flower
  // figures dance in front of a great rose-window flower, and their silhouette echoes outward one beat at a time as thick
  // enamel bands (see helpers.js). No window path: the echo is drawn, not fed back, so every band stays crisp.
  key:'ech0',name:'ECH0',src:R_ECH0,description:'Three flower dancers and a rose window send enamel echoes out to the beat. Little flowers ride the bands and four more dance in from the corners on desktop.',
  cost:1,phoneCost:0.7,
  fb:{zoom:0,rot:0,decay:0,warp:0,echo:.02,droste:0,win:0,key:.14,live:.10},
  syms:[0,0,0,6,8,12],kalZoom:.9,
  // the same as the auto row in scene.json, for builds where that row does not reach the engine's table
  auto:{tier:3,kind:'tunnel',kal:[0,6,8],bars:32,transitions:['dissolve','portal'],zoom:[.15,2.2],fx:{trails:.2,warp:.04,bloom:.35,chroma:.1}},
  evolves:true,cont:[],
  init:(s)=>ech0Init(s),
  frame(V,F,dt){ ech0Frame(V,F,dt); }
  },
