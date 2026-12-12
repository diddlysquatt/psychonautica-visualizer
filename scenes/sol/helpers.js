function solRng(seed){const f=Number.isFinite(seed)?(((seed%1)+1)%1):.371;let x=Math.floor(f*2147483646)+1;return()=>{x=(x*16807)%2147483647;return(x-1)/2147483646;};}
// curated six-colour palettes (sRGB hex), linearised once; every palette holds warm and cool accents and runs round the hue
// wheel in order. v22: the layouts paint their two colour worlds from alternate colours (0,2,4 and 1,3,5), so every world
// holds three hue families (the 8 Dec pass: no more red/green Christmas halves or orange-red mush)
const solPals=[
  ['ff2d95','ff8a00','ffe600','5fe000','19b8ff','8c4bff'], // candy shop
  ['ff3b1f','ff9a00','ffd400','b8ff2e','00c2a8','ff4fa3'], // tequila
  ['6a5cff','00e0ff','00c48c','9cff3f','ffd23f','ff5fa2'], // lagoon
  ['b14bff','ff3dcf','ff7a59','ffd447','2bff88','3dd6ff'], // grape soda
  ['c6ff00','00ff9c','00c8ff','ff00c8','ff5a00','ffea00'], // acid
  ['ff6f91','ff9671','ffc75f','f9f871','00c9a7','c493ff'], // sherbet
  ['ff1744','ff9100','ffea00','00e676','2979ff','d500f9'], // primary pop
  ['e83f6f','ff4e00','ff9e00','ffcf3f','2bd9c8','9c2fff'], // sunset 70
  ['ff2a6d','ff9f1c','ffe135','2ec4b6','3a86ff','c77dff'], // mod pop 70
  ['ff3864','ff7b00','ffd000','2ee8b0','4cc9f0','7b2cbf']  // yellow sub
].map(p=>p.map(hx=>[0,2,4].map(i=>{const v=parseInt(hx.substr(i,2),16)/255;return 1.12*(v<=.04045?v/12.92:Math.pow((v+.055)/1.055,2.4));})));
// one composition: family (0 field, 1 tunnel, 2 parade, 3 spiral, 4 chorus line, v22: 5 hills, 6 arch wall, 7 lava lamp),
// variant seed, style seed, kaleidoscope fold (0 none, 1..4 -> 6..12 sectors)
function solComp(r,fam,kf){return {fam,vs:r(),sty:r(),kf:kf||0};}
// v22: the next family comes from a shuffled bag of all eight, so a visit tours every place before any repeats (the parade
// no longer dominates); never the family on screen now
function solFam(c){if(!c.bag||!c.bag.length){const b=[0,1,2,3,4,5,6,7];for(let i=7;i>0;i--){const j=Math.floor(c.r()*(i+1)),t=b[i];b[i]=b[j];b[j]=t;}c.bag=b;}
  let f=c.bag.pop();if(f===c.B.fam&&c.bag.length){const g=c.bag.pop();c.bag.unshift(f);f=g;}return f;}
// drops: 55% burst into a folded kaleidoscope composition (a later hoop unfolds it), otherwise a card-stunt picture
// (mandala, rainbow or heart) follows the wipe. Phrase changes arrive by one of three transitions: the rainbow hoop,
// a flower wave (a marching row of big flowers sweeps the next scene in, one step per beat) or a paper fan (eight
// blades unfold the next scene from the bottom edge, one blade per beat).
function solNext(c,newFam,isDrop){
  c.A=c.wipe<1.6?c.B:c.A;
  const fam=newFam?solFam(c):c.B.fam;
  const kf=(isDrop?c.r()<.55:c.r()<.1)?1+Math.floor(c.r()*4):0;
  c.B=solComp(c.r,fam,kf);c.wipe=0;c.wipeSpd=isDrop?1.9:.8;c.unf=kf?c.bars+(isDrop?4:2):-1;
  // A weaker impact keeps its setting. If it picked the same layout again,
  // use the opposite slot in the six-way layout selector in realm(). The first
  // two slots both mean an even carpet. Leave the seeded sequence untouched.
  if(!newFam && fam<=4 && fam!==3){
    const layout=v=>Math.max(1,Math.floor((v*23.71%1)*6));
    if(layout(c.A.vs)===layout(c.B.vs))c.B.vs+=(c.B.vs<.5?.5:-.5)/23.71;
  }
  // transition style: drops and folded bursts keep the fast hoop; phrase changes pick hoop / wave / fan, never the
  // same one twice running
  let wm=0;if(!isDrop&&!kf){wm=Math.floor(c.r()*4);if(wm===c.wmL)wm=(wm+1+Math.floor(c.r()*3))%4;}
  c.wm=wm;c.wmL=wm;c.wd=Math.floor(c.r()*8);c.wT0=Math.round(c.trv||0);c.wt=0;c.wB=wm===1?6:8;
  if(isDrop&&!kf&&!c.ev&&c.r()<.7)c.evQ=[8,9,10,13][Math.floor(c.r()*4)];
  let pid=Math.floor(c.r()*solPals.length);if(pid===c.pid)pid=(pid+1+Math.floor(c.r()*(solPals.length-1)))%solPals.length;
  c.pid=pid;c.palT=isDrop?0:.35;c.nB=c.bars;
}
// unfold a kaleidoscope composition: the same field, unfolded, revealed by a slower hoop (no palette change)
function solUnfold(c){c.A=c.wipe<1.6?c.B:c.A;c.B=Object.assign({},c.B,{kf:0});c.wipe=0;c.wipeSpd=.9;c.unf=-1;c.wm=0;}
// surprise events per family (ids: 1 heart eyes, 2 shades, 3 chorus, 4 spin storm, 5 giant face, 6 flower rain,
// 7 mushroom conga, 8..10 card stunts: 8 breathing mandala, 9 equaliser rainbow, 10 pumping heart, v18: 11 bloom pop, 12 bouncing band). The giant smiley
// face (5) is not in any pool: it is a rare treat scheduled by solGF (at most once per visit, never in the first
// ~3 minutes of a visit, and at least 8 minutes of SOL watch time apart).
const solEvPool=[[1,2,3,4,6,6,7,7,8,9,10,11,11,12,12,13],[1,2,3,4,8,9,10,11,12,12,13],[1,2,3,4,6,6,8,9,10,11,11,12,12,13],[1,2,3,4,8,10,11,12,12,13],[1,2,4,6,6,8,9,10,11,12,12,13],
  [1,2,3,4,11,12,12],[1,2,3,4,11,12],[1,2,4,6,6,11,12,12]],solEvDur=[8,8,8,8,8,10,16,16,16,16,10,16,16,16];   // v20: 13 echo star; v22: heart and giant face are brief (10 beats)
// v22: the new places (hills, arch wall, lava) have no carpet of tiny flowers to carry a card stunt or the giant face
// (they would paint a flat disc), so there those become the bouncing band of big singing flowers
function solStartEv(c,e,trav){if(c.B.fam>=5&&(e===5||(e>=8&&e<=10)||e===13))e=12;c.ev=e;c.evS=trav;c.evD=solEvDur[e];}
// rare giant-face scheduler, shared by every SOL visit and reseed (reseeds re-run init, so this cannot live in V.c)
const solGF={clock:0,last:-1e9,rt:1e9,done:false,thr:200};
