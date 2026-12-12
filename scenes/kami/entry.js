  {
  key:'kami',name:'KAMI 9',src:R_KAMI,cost:1.3,phoneCost:1.7,cont:[],description:'origami animal procession',
  fb:{zoom:0,rot:0,decay:.1,warp:0,echo:0,droste:0,win:0,key:.42,live:.05},syms:[0,0,0,3,3,6,6,4,8,5,2],kalZoom:.7,
  auto:{kal:[0,3,6,4,8,5,2],kalCycle:true,kalZoom:.7,transitions:['portal','kaleido','shatter'],kind:'flat',notes:'papercraft procession: diagonal paper bands of origami cranes, foxes, hares and doves; routes re-form on phrases; drops unfold the flock from paper squares'},
  init:s=>{
    const r=kamiRng(s[0]*.731+s[1]*.193+s[2]*.057+s[3]*.011);
    const A={k:[0,1,2,2,3,3,4,5][Math.floor(s[1]*8)%8],vs:r()*.998},p=Math.floor(s[2]*6)%6;
    return {r,A,B:A,wipe:2,wipeSpd:1,pA:p,pB:p,palT:1,palSpd:1,pos:[r()*40,r()*40,r()*40,r()*40],ph:[0,0,0,0],env:[0,0,0,0],
      k:0,kb:0,hH:0,bw:-1,hat:0,sw:-1,snap:0,burst:1,build:0,brk:0,pd:0,bars:0,ev:0,evS:0,evD:6,lt:-1,dir:s[3]<.8?1:-1,tsh:Math.floor(s[0]*4)%4,
      hp:-1,hS:0,hty:1,uf:0,flip:0};
  },
  frame(V,F,dt){
    const c=V.c,ez=(x,t,k)=>x+(t-x)*(1-Math.exp(-Math.max(0,dt)*k)),sm=(a,b,x)=>{const t=Math.min(1,Math.max(0,(x-a)/(b-a)));return t*t*(3-2*t);};
    const ms=Math.min(1,Math.max(0,(typeof S!=='undefined'&&S.motionSmooth!=null)?S.motionSmooth:.75));
    if(c.lt<0)c.lt=V.trav;const dtr=Math.max(0,Math.min(1,V.trav-c.lt));c.lt=V.trav;
    // (6 Dec, owner: "really fast, despite the settings") the procession runs at about half its old pace: travel and gaits
    // are halved, the after-drop double time is softened to about 1.4x, and every clock this scene advances with its own
    // dt (sparkle spin, snare fold wave, page turn, palette fade) follows the Speed setting (dts) like the beat clock does
    const spd=Math.min(2.5,Math.max(0,(typeof S!=='undefined'&&S.speed!=null)?+S.speed||0:1)),dts=dt*spd;
    const dtp=dtr*.5/Math.sqrt(Math.max(1,V.rate||1));
    // the event clock (events, the giant animal, the unfold): beats at about two-thirds pace, after-drop double time softened
    c.et=(c.et||0)+dtr*.65/Math.sqrt(Math.max(1,V.rate||1));
    // band envelopes (geometry: >=60 ms attack, >=200 ms release, softer with the Motion smoothness dial)
    const L=BANDS.lv,tg=[Math.max(L[6],L[7]),.5*(L[3]+L[4]),L[2],Math.max(L[0],L[1])];
    for(let i=0;i<4;i++)c.env[i]=tg[i]>c.env[i]?ez(c.env[i],tg[i],12*(1-.5*ms)):ez(c.env[i],tg[i],4*(1-.5*ms));
    c.k=F.kick>c.k?ez(c.k,F.kick,14*(1-.5*ms)):ez(c.k,F.kick,4.5*(1-.5*ms));
    // hare hop height: the strongest kick of the current beat, eased (the bound starts on the ground, so a new height
    // never jumps)
    const bw=Math.floor(V.trav);if(bw!==c.bw){c.bw=bw;c.kb=0;}c.kb=Math.max(c.kb,F.kick||0);
    c.hH=ez(c.hH,c.kb,(c.kb>c.hH?10:3)*(1-.4*ms));
    c.hat=Math.max(c.hat*Math.exp(-dt*7),F.hat||0);c.hsp=ez(c.hsp||0,c.hat,8);c.spin=((c.spin||0)+dts*(.2+3.2*c.hsp))%62.83;
    c.build=ez(c.build,F.build,2.5);c.brk=ez(c.brk,F.breakdown||0,1.5);
    // (9 Dec, owner: "a bit more oomph") the kick lifts the paper layers toward the camera: a fast rise, then a settle
    // over about 0.6 s (never a snap back); their hard shadows grow with the lift. A build winds the layers up (they
    // stay lifted, waiting); the drop or impact lets them go.
    const lift=F.kickS??F.kick??0,hit=F.hitS??F.hit??0;
    c.kl=ez(c.kl||0,lift,(lift>(c.kl||0)?16:5)*(1-.3*ms));
    c.snap=ez(c.snap,hit,(hit>c.snap?16:5)*(1-.3*ms));
    c.tn=ez(c.tn||0,Math.max(F.tensionS||F.tension||0,c.build),2);
    // snare: one family of bands folds over to the other side of its paper (its other colour) behind a crease that
    // sweeps across the picture in about 1.1 s; it stays turned (one-way) until its turn comes round again
    if(c.ff==null){c.ff=-1;c.fb=0;c.fn=0;c.ft=0;c.fdi=0;}
    if(c.ff<0&&F.onHit){c.ft=c.fn%4;c.fn++;c.ff=0;c.fdi=Math.floor(c.r()*4);}
    if(c.ff>=0){c.ff+=dts/1.1;if(c.ff>=1){c.fb^=1<<c.ft;c.ff=-1;}}
    // big moments: a great paper flower (lotus, star or chrysanthemum) opens at the centre on strong arrivals and
    // drops, glides open over about 2 s, holds, and folds shut again
    if(c.bl==null){c.bl=-1;c.bk=0;c.bsT=-99;}
    const imp=F.onImpact?(F.impactStrength||0):0,bloomGo=(imp>=.45||(F.onSection&&c.r()<.35))&&c.bl<0&&c.et-c.bsT>24;
    if(bloomGo){c.bl=0;c.bk=Math.floor(c.r()*3);c.bsT=c.et;}
    if(c.bl>=0){c.bl+=dts/6.5;if(c.bl>=1)c.bl=-1;}
    // travel (band widths per beat): cranes ride the highs, foxes the mids, hares hop one bound every two beats, doves glide on the bass
    const e=c.env,boost=(1+.5*c.build)*(1-.45*c.brk);
    const h0=(V.trav-dtr)*.5,fr0=h0%1,fr1=fr0+dtr*.5,eh=x=>{const f=x%1,n=x-f;return n+f*f*(3-2*f);};
    const sp=[(.07+.5*e[0])*dtp,(.09+.45*e[1])*dtp,(.13+.3*e[2]+.2*c.hH)*(eh(fr1)-eh(fr0)),(.05+.32*e[3])*dtp];
    for(let i=0;i<4;i++){c.pos[i]=((c.pos[i]+c.dir*sp[i]*boost)%4096+4096)%4096;}
    c.ph[0]=(c.ph[0]+dtp*(.3+.8*e[0])*boost)%1000;c.ph[1]=(c.ph[1]+dtp*(.4+.75*e[1])*boost)%1000;
    c.ph[2]=(c.ph[2]+dtr*.5)%1000;
    // doves (and the bass roll of the sheet) step every two beats (6 Dec; was every beat): each beat's share of the phase is spent mostly at its start
    const eo=x=>{const f=x%1,n=x-f;return n+.45*f+.55*(1-(1-f)*(1-f)*(1-f));};c.ph[3]=(c.ph[3]+(eo(fr1)-eo(fr0))*(.25+.45*e[3]))%1000;
    // snare: a fold wave rolls along the bands (animals fold shut and open as it passes)
    // Let a travelling fold finish before sending another one. The pleats
    // and the turning flap can still answer every intervening snare.
    if(F.onHit&&c.sw<0)c.sw=0;if(c.sw>=0){c.sw+=dts*.85;if(c.sw>1.3)c.sw=-1;}
    // drop: a new route sweeps in, the palette snaps, the whole procession unfolds out of paper squares, a giant
    // animal bounds through
    // (9 Dec) a real drop-strength impact counts as a drop; a new section of the song changes the route
    const drop=(F.onDrop||F.drop>c.pd+.4||imp>=.8)&&c.et-(c.ld==null?-99:c.ld)>4;c.pd=F.drop;if(drop)c.ld=c.et;
    if(!drop&&F.onSection&&c.wipe>=2&&c.bars-(c.rtB==null?0:c.rtB)>=4){kamiNext(c,true,false);c.rtB=c.bars;if(imp>=.6)c.uf=1;}
    if(drop){kamiNext(c,true,true);c.hp=0;c.hS=c.et;c.hty=c.r()<.6?1:Math.floor(c.r()*4);if(c.ev===2||c.ev===5)c.ev=0;c.uf=1;}
    // Folded squares fan out once, then tuck back into their slots. Keep
    // the flight on the Speed clock even if the tempo changes on arrival.
    if(drop||(imp>=.65&&c.burst>=1))c.burst=0;
    c.burst=Math.min(1,c.burst+dts/2.1);
    if(c.hp>=0){c.hp=(c.et-c.hS)/10;if(c.hp>1)c.hp=-1;}
    if(c.ev&&(c.et-c.evS)/c.evD>=1){if(c.ev===3){c.dir=-c.dir;}c.ev=0;}
    if((F.onBar || F.onSceneBar)){c.bars++;
      if(!c.ev&&c.hp<0&&c.bars%8===4&&(c.r()<.6||c.bars<8))kamiStartEv(c,kamiEvPool[Math.floor(c.r()*kamiEvPool.length)],c.et);
      if(c.bars%8===0&&!drop)kamiNext(c,true,false);}
    if(c.wipe<2)c.wipe=Math.min(2,c.wipe+dts*c.wipeSpd*(c.wipe<1.6?1:4));
    if(c.wipe>=1.6)c.A=c.B;
    c.palT=Math.min(1,c.palT+dts*c.palSpd);
    const evp=c.ev?Math.min(.999,Math.max(0,(c.et-c.evS)/c.evD)):0;
    const bell=x=>Math.sin(Math.PI*Math.min(1,Math.max(0,x)));
    const conf=c.ev===1?Math.pow(bell(evp),.8):0,mnd=c.ev===2?sm(0,.2,evp)*(1-sm(.8,1,evp)):0;
    const flip=c.ev===3?sm(.15,.85,evp):0,fold=c.ev===4?.8*bell(evp):0;
    // unfold: 1 -> 0 over three beats after a drop; the refold event folds everything into squares and back
    c.uf=Math.max(0,c.uf-dtp/2.5);const ufv=c.ev===5?Math.min(1,1.25*bell(evp)):c.uf;
    const hop=(.04+.3*c.hH+.1*e[2])*(1-.5*c.brk);
    const A=c.A,B=c.B;
    V.p1=[V.trav%1000,V.mt%628.3185,c.k,c.sw];
    V.p2=[A.k+A.vs,B.k+B.vs,c.wipe>=1.6?2:c.wipe,c.palT];
    // (9 Dec) packed: palette + kick lift (with the build's wind-up), palette + snare flip front, hero type + flower
    // progress, type shift + flower kind, direction x (1 + turned families + 16 * (flipping family + 1) + 80 * crease direction)
    const c01=x=>Math.min(.999,Math.max(0,x));
    V.p3=[c.pA+c01(Math.max(c.kl,.55*c.tn)),c.pB+c01(c.ff),c.build,c.snap];
    V.p4=[c.ev&&c.ev<5?c.ev+evp:0,c.hp,c.hty+(c.bl>=0?c01(Math.max(c.bl,.001)):0),c.burst];
    V.p5=[c.pos[0],c.pos[1],c.pos[2],c.pos[3]];
    V.m1=new Float32Array([c.ph[0],c.ph[1],c.ph[2],c.ph[3],e[0],e[1],e[2],e[3],fold]);
    V.m2=new Float32Array([hop,c.spin,c.tsh+.25*c.bk+.01,c.dir*(1+c.fb+16*(c.ff>=0?c.ft+1:0)+80*c.fdi),Math.min(1,c.hsp*1.3),conf,flip,mnd,ufv]);
  }
  },
