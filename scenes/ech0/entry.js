  {
  // ECH0 (Claude, 22 Nov 2026; rebuilt 25 Nov 2026). The tunnel is the engine's window path (fb.win, see helpers.js): no
  // trails of the ordinary kind (decay 0, echo almost none), so the gaps between the nested copies stay ink black.
  key:'ech0',name:'ECH0',src:R_ECH0,description:'Neon waveform emblem fed back into itself: a tunnel of its own echoes with ten warp shapes',
  cost:1,
  fb:{zoom:0,rot:0,decay:0,warp:0,echo:.03,droste:0,win:1.4,key:.14,live:.25},
  syms:[0,0,0,6,8,12],kalZoom:.9,
  // the same as the auto row in scene.json, for builds where that row does not reach the engine's table
  auto:{tier:3,kind:'tunnel',kal:[0,6,8],bars:32,transitions:['dissolve','portal'],zoom:[.3,1.1],fx:{trails:.5,warp:.08,bloom:.55,chroma:.15}},
  evolves:true,cont:[],
  init:(s)=>ech0Init(s),
  frame(V,F,dt){ ech0Frame(V,F,dt); }
  },
