  {
  key:'croak',name:'CR0AK',src:R_CROAK,
  description:'A choir of poison dart frogs trades solos on springy reeds. A tiny gold frog takes the bass.',
  shadowRecovery:.38,cost:1.25,phoneCost:0.56,screenMotion:0,
  fb:{zoom:0,rot:0,decay:.09,warp:0,echo:.015,droste:0,win:0,key:.105,live:.07},
  syms:[0,0,0,2],kalZoom:.82,evolves:true,
  init:croakInit,
  frame(V,F,dt){ croakFrame(V,F,dt); }
  },
