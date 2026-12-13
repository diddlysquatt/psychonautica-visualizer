  {
    key:'carom', name:'CAR0M', src:R_CAROM,
    description:'Engraved brass scrolls trade volleys of porcelain while a ruby rides the return chain. On impact the floor opens.',
    cost:1.25, phoneCost:1.55, evolves:true, screenMotion:0,
    fb:{zoom:0,rot:0,decay:.027,warp:0,echo:0,droste:0,win:0,key:.204,live:.025},
    syms:[0,0,0,0,6,8], kalZoom:.88,
    init:s=>caromInit(s),
    frame(V,F,dt){ caromFrame(V,F,dt); }
  },
