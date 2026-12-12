  {
  key:'optik',name:'OPTIK',src:R_OPTIK,cost:0.8,phoneCost:1.0,description:'sculpted liquid-neon op-art on obsidian velvet: living optical illusions dancing to the music',
  // crisp sculpted inks: minimal trails/echo and low external live effects so OPTIK's own fluid dance leads
  fb:{zoom:0,rot:0,decay:.1,warp:0,echo:.03,droste:0,win:0,key:.16,live:.10},
  syms:[0,0,0,6,8,12],kalZoom:.9,
  // OPTIK changes its own motif on the music, so the engine never mutates it
  evolves:true,cont:[],
  init:s=>optikInit(s),
  frame(V,F,dt){optikFrame(V,F,dt);}
  },
