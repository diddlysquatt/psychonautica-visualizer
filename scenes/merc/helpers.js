function boomRng(seed){let x=Math.floor((seed%1)*2147483646)+1;return()=>{x=(x*16807)%2147483647;return(x-1)/2147483646;};}
// curated six-colour sound-system palettes (sRGB hex, linearised once); index 9 is the UV night palette
const boomPals=[
  ['ff3b6b','ffb800','fff35c','2ee6d6','3d7bff','b45cff'], // candy stack
  ['ff006e','fb5607','ffbe0b','3a86ff','8338ec','06d6a0'], // block party
  ['f72585','ff9e00','4cc9f0','4361ee','b5179e','c6ff3d'], // club neon
  ['ff595e','ffca3a','8ac926','1982c4','a463ff','ff924c'], // fruit crate
  ['00f5d4','fee440','f15bb5','9b5de5','00bbf9','ff7b00'], // pop tape
  ['ff477e','ff9e00','fcf300','38d000','00b4d8','9d4edd'], // rainbow rig
  ['ff2a6d','05d9e8','fff0a8','ff9f1c','7700ff','01ff89'], // arcade
  ['ff5d8f','ffd23f','5ef38c','3bceac','ee4266','8f5cff'], // bubblegum
  ['ff7a00','ffd60a','e71d36','2ec4b6','5b5bff','ff4fd8'], // sunset system
  ['ff00c8','00ffe1','fff700','7a00ff','ff5400','00a2ff']  // UV night (event)
].map(p=>p.map(hx=>[0,2,4].map(i=>{const v=parseInt(hx.substr(i,2),16)/255;return 1.22*(v<=.04045?v/12.92:Math.pow((v+.055)/1.055,2.4));})).sort((a,b)=>(.2126*a[0]+.7152*a[1]+.0722*a[2])-(.2126*b[0]+.7152*b[1]+.0722*b[2])));
const boomNP=9;
// formations: 0 WALL, 1 PARADE, 2 RINGS, 3 TUNNEL (drops favour the tunnel and the rings)
function boomFam(r,cur,isDrop){
  const w=isDrop?[.15,.1,.3,.45]:[.36,.28,.24,.12];let f=cur;
  for(let t=0;t<6&&f===cur;t++){let x=r(),i=0;while(i<3&&x>w[i]){x-=w[i];i++;}f=i;}
  return f;
}
function boomNext(c,newFam,isDrop){
  c.A=c.wipe<2?c.B:c.A;
  c.B={fam:newFam?boomFam(c.r,c.B.fam,isDrop):c.B.fam,vs:c.r()*.98};
  c.wipe=0;c.wspd=isDrop?1.6:.75;c.wty=Math.floor(c.r()*3);
  let pid=Math.floor(c.r()*boomNP);if(pid===c.pid)pid=(pid+1+Math.floor(c.r()*(boomNP-1)))%boomNP;
  c.pid=pid;c.palT=isDrop?0:.3;
}
// surprise events: 1 stadium wave, 2 chorus, 3 giant boombox, 4 spin storm, 5 UV night (length in beats)
const boomEvPool=[1,1,2,3,3,4,5],boomEvDur=[8,16,8,16,8,16];
function boomStartEv(c,e,trav){c.ev=e;c.evS=trav;c.evD=boomEvDur[e];}
// (9 Dec) THE GAME: a falling-blocks game that plays itself (the tables are in the shader). Per game (gid % 6): boomGN pieces (its short pieces,
// its mid-game long pieces at boomGMid and the finale's long piece). One piece a beat, landing on the beat (two beats after a payoff: the clear,
// then the piece); the finale's long piece waits for a drop, a new section or a strong arrival (at most 8 beats, then the next strong kick, at
// most 16), falls in half a beat, and the finale runs 8 beats. A part never leaves a game unfinished: a game starts only if it fits in what is
// left of the visit (the engine's own clock, read as SOL does), and a game running short of time plays faster and stops waiting.
const boomGN=[38,48,28,58,48,38],boomGMid=[[23],[24,34],[],[24,30,42],[20,28],[21]];
// (10 Dec) a game never starts on an empty well: its first block of rows (mercGNs pieces) rains in at six pieces a beat
const mercGNs=[9,9,9,10,11,9];
// the viewer's Flashes setting (the engine's effective value, 0.8 by default), as 0..7 for the shader: it scales the game's payoff lights
function boomFlashQ(){let v=.8;try{v=typeof E!=='undefined'&&E&&Number.isFinite(E.flashes)?E.flashes:(typeof S!=='undefined'&&Number.isFinite(S.flashes)?S.flashes:.8);}catch(e){v=.8;}
  return Math.round(Math.min(1,Math.max(0,v/.8))*7);}
function boomGBeats(g){return boomGN[g]+boomGMid[g].length+12;}   // a game's length in beats with a short wait (finale included)
function boomGLeft(c,V){   // seconds left in this visit (Infinity if it is not the one on screen or the engine says nothing)
  const Dg=typeof D!=='undefined'?D:null;if(!Dg||V!==Dg.cur||!Number.isFinite(Dg.realmTime))return Infinity;
  let h=0;try{h=(typeof scnHold==='function'?scnHold(V):0)||(typeof realmHoldSeconds==='function'?realmHoldSeconds():0);}catch(e){h=0;}
  return Number.isFinite(h)&&h>0?h-Dg.realmTime:Infinity;}
function boomGPick(c,V,last){   // a game (gid 0..11) that fits in the time left, or -1
  const left=boomGLeft(c,V)-2,bps=Math.max(.8,c.bps||2),ok=[];
  for(let i=0;i<12;i++)if(i%6!==last%6&&boomGBeats(i%6)/bps<=left)ok.push(i);
  return ok.length?ok[Math.floor(c.r()*ok.length)]:-1;}
function boomGame(c,V,F,dtr,drop){
  const G=c.gm,g=G.gid%6,N=boomGN[g],M=boomGMid[g];
  // behind time: the beats this game still needs against the beats left in the visit
  const left=boomGLeft(c,V),bps=Math.max(.8,c.bps||2);
  const need=(G.n<N?N-G.n+M.filter(m=>m>=G.n-1).length+8:8*(1-G.f))+(G.wait?0:2);
  const sp=Number.isFinite(left)?Math.min(3,Math.max(1,need/Math.max(.5,(left-1.5)*bps))):1;
  if(G.wait){G.wb+=dtr;
    if(drop||F.onSection||(F.onImpact&&(F.impactStrength||0)>=.45)||(G.wb>=8&&F.onKick&&(F.kick||0)>.5)||G.wb>=16||sp>1.01){G.wait=0;G.f=.003;G.fast=1;}}
  else if(G.n<N){G.f+=sp*dtr/(G.fast?.5:(G.n<mercGNs[g]?.17:(M.includes(G.n-1)?2:1)));
    if(G.f>=1){G.f=0;G.n++;G.fast=0;if(G.n===N-1){G.wait=1;G.wb=0;}}}
  else{G.f+=sp*dtr/8;
    if(G.f>=1){G.games--;const nx=G.games>0?boomGPick(c,V,G.gid):-1;
      if(nx>=0){G.gid=nx;G.n=0;G.f=0;}
      else{c.gm=null;boomNext(c,true,false);c.gNext=c.bars+40+Math.floor(c.r()*24);return;}}}
  const st=G.gid*64+G.n+Math.min(G.f,.999);
  if(c.A.fam===4)c.A.vs=st/1024;if(c.B.fam===4)c.B.vs=st/1024;
}
