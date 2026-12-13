  {
  // The scene object. It is one element of the engine's scene list, so it ends with "}," (keep the comma).
  // key: 2-24 lowercase letters / digits, the same as the folder name. name: what people see (short, stylised).
  // src: the GLSL string from scene.glsl. description: a few words for the scene list.
  key:'termcity',name:'T3RM',src:R_TERMCITY,description:'An endless city of skyscrapers built from tiny characters that folds, glitches and collapses on the beat',
  // cost: rough GPU cost against the other scenes (1 = light, 2.5 = heavy). Phones show light scenes first.
  cost:1.8,phoneCost:2.4,
  // fb: how the engine's feedback pass treats this scene's picture (trails and echo). Crisp line work wants little
  // of it: low decay, no warp, a small echo (leave echo out and you get the engine default 0.7), live low so the engine's own
  // kick zoom and prism split stay gentle. key is the brightness the auto-exposure aims for.
  fb:{zoom:0,rot:0,decay:.1,warp:0,echo:.04,droste:0,win:0,key:.161,live:.14},
  // syms: kaleidoscope folds this scene looks good in (0 = unfolded; repeat a value to make it likelier).
  // kalZoom: framing while folded, as a multiple of the unfolded framing. The Auto Show's own choices come from
  // the "show" row in scene.json; these two are what a person gets when they pick Kaleidoscope: Auto by hand.
  syms:[0,0,0,0,6,8],kalZoom:.9,
  // evolves:true = this scene changes its own formation on the music, so the engine leaves it alone instead of
  // cross-fading into a fresh random variant every few phrases. cont: names of numeric fields in the state that
  // the engine may morph toward a fresh init() (only used when evolves is not set).
  evolves:true,cont:[],
  // init(seed) -> state, frame(V, F, dt): see helpers.js
  init:(s)=>termcityInit(s),
  frame(V,F,dt){ termcityFrame(V,F,dt); }
  },
