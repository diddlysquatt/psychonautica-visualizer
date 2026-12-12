  {
  key:'k4t',name:'K4T',src:R_K4T,description:'a cartoon cat city at night seen side-on like a cut-open dolls house: kittens pop out of floorboards, cushions and lids on the beat',
  cost:1.0,phoneCost:2.2,
  // crisp cartoon line work: almost no trails or echo, the engine's own kick zoom and prism kept low
  fb:{zoom:0,rot:0,decay:.1,warp:0,echo:.03,droste:0,win:0,key:.4,live:.1},
  syms:[0,0,0,0,6,8],kalZoom:.9,
  // the scene travels through one seeded city and changes on its own cues: the engine never swaps the visit
  evolves:true,cont:[],
  init:(s)=>k4tInit(s),
  frame(V,F,dt){ k4tFrame(V,F,dt); }
  },
