
  {
    key:'eschr',name:'ESCHR',src:R_ESCHR,cost:2,phoneCost:2.4,cont:[],description:'living temple city: terraces, screws and pistons that move to the music',
    fb:{zoom:0,rot:0,decay:.05,warp:0,echo:0,droste:0,win:0,key:.05,live:.1},syms:[0,0,0,0,6,5,3,8,4,12],kalZoom:.9,
    auto:{kal:[0],kalCycle:false,kalZoom:.9,bars:40,kind:'3d',tier:1,transitions:['portal','leak'],fx:{warp:0,chroma:.06,trails:.1,bloom:.3,flashes:.2},
      notes:'v18: close up, the architecture itself moves with the music'},
    init:s=>{
      const pal=Math.floor(s[0]*ESCHR_PALS);
      return{palA:pal,palB:pal,pm:1,t:0,flow:0,cx:s[1]*4000,cy:s[2]*4000,hats:0,hatAge:1,flC:0,flP:1,bars:0,k:0,hit:0,eB:0,eM:0,eH:0,eA:0,hist:[],hi:0,ht:0,sB:0,sM:0,sH:0,lastD:0,lastT:-99,
        // v21: a beat clock of our own and the stepped clock made from it, the dance figure, the drop envelope, stature, tide, heading (v24: an angle), the cheer, the mark
        bc:0,bi:0,stI:0,go:1,st:0,wv:s[3],fig:Math.floor(s[2]*97)%5,figW:0,phr:0,seg:-1,chP:s[3],amp:0,all:0,dT:9,sT:9,stat:.4,wl:-1.3,tide:0,tideB:-99,
        bo:0,cheerT:0,evN:0,evP:.999,evB:0,bd:0,bdT:0,imE:0,wa:-1,ha:.6+(Math.floor(s[1]*97)%4)*Math.PI/2,haT:.6+(Math.floor(s[1]*97)%4)*Math.PI/2,spd:3.2,wd:Math.floor(s[2]*7)%4,rd:0,pd:1,sgA:1,sgN:Math.floor(s[0]*4),sgT:24+s[3]*16};
    },
    frame(V,F,dt){
      const c=V.c,sm=x=>x*x*(3-2*x),ex=t=>1-Math.exp(-dt/t),L=BANDS.lv;
      const follow=(cur,tg,up,dn)=>cur+(tg-cur)*(1-Math.exp(-dt/((tg>cur)?up:dn)));
      c.t+=dt*S.speed;
      c.eB=follow(c.eB,Math.max(L[0],L[1]),.07,.28);c.eM=follow(c.eM,.5*(L[2]+L[3]),.08,.3);
      c.eH=follow(c.eH,.5*(L[4]+L[5]),.07,.26);c.eA=follow(c.eA,.95*.5*(L[6]+L[7]),.07,.6);
      c.sB=follow(c.sB||0,c.eB,1.2,1.2);c.sM=follow(c.sM||0,c.eM,1.2,1.2);c.sH=follow(c.sH||0,c.eH,1.2,1.2);
      c.flow+=dt*(.25+.9*c.eM);c.k=follow(c.k,Math.min(1,F.kick),.06,.24);c.kS=follow(c.kS||0,Math.min(1,F.kick),.06,.6);c.hi=follow(c.hi||0,Math.min(1,F.hit),.06,.24);c.ht=follow(c.ht||0,Math.min(1,F.hat),.06,.22);
      const live=Math.min(1,3*Math.max(F.level,c.eB,c.eM,c.eH,c.eA,c.k,c.hi,c.ht)),pump=(x,s,on)=>Math.min(1,Math.max(0,(6*(x-s)+on)*live));
      const pB=pump(c.eB,c.sB,1.9*Math.max(0,c.kS-.24)),pM=pump(c.eM,c.sM,1.5*Math.max(0,c.hi-.18)),pH=pump(c.eH,c.sH,1.5*Math.max(0,c.ht-.18));c.hit+=(Math.min(1,F.hit)-c.hit)*ex(.09);
      c.hatAge=Math.min(.999,c.hatAge+dt/.6);if(F.hat>.4&&c.hatAge>.3){c.hats=(c.hats+1)%4000;c.hatAge=0;}
      if(F.onHit&&c.flP>=.6){c.flC=(c.flC+1)%4000;c.flP=0;}c.flP=Math.min(1,c.flP+dt/.8);
      // 9 Dec (2): shapes may not snap back. Everything that moves a building rises fast and settles over at least 0.6 s; the kick's own
      // punch is a light (c.k) plus a small swell (c.kS) that settles the same way. The targets are scaled so the slower settle keeps the
      // same average height
      c.gB=follow(c.gB||0,.8*Math.min(1,pB+.5*c.kS),.13,.6);c.gM=follow(c.gM||0,.92*pM,.12,.6);c.gH=follow(c.gH||0,.89*pH,.1,.6);
      c.hist.push([c.t,c.gB]);if(c.hist.length>220)c.hist.shift();
      const delays=[0,.09,.18,.27,.36,.45,.54,.63].map(d=>{const T=c.t-d,h=c.hist;for(let i=h.length-1;i>0;i--){if(h[i-1][0]<=T){const a=h[i-1],b=h[i],f=(T-a[0])/Math.max(b[0]-a[0],1e-5);return a[1]+(b[1]-a[1])*Math.min(1,f);}}return h[0][1];});
      // v21 the beat. This clock never runs backwards; it is pulled gently onto the beat phase the engine hears. The stepped clock st takes one eased step
      // in the first half of each beat and rests in the second: stairs, screws, chasers and walkers all move on it. It holds while the walkers cheer, and in
      // silence it steps every other beat.
      // w3 the ENGINE v22 cues: an arrival of drop strength (F.onImpact >= .6, any genre) is a drop; a modest one is a punch (the walkers jump, the
      // floors turn, the soloists change); a new section changes the palette and the dance figure (v23: the F.tension lift is out: it covered the dark water lanes)
      const imp=F.onImpact?(F.impactStrength||0):0;
      const bpm=F.bpm>40?F.bpm:110,bar=F.onBar||F.onSceneBar,drop=F.onDrop||F.drop>c.pd+.4||imp>=.6,P=48;c.pd=F.drop;
      let db=dt*bpm/60*S.speed;if(F.conf>.15){const e=F.beatClock-(c.bc+db);db+=(e-Math.round(e))*ex(.18);}
      c.bc+=Math.max(0,db);c.cheerT=Math.max(0,c.cheerT-dt);
      const cheer=Math.min(1,c.cheerT/.7),bi=Math.floor(c.bc),bf=c.bc-bi;
      if(bi!==c.bi){c.bi=bi;c.stI+=c.go;c.go=(cheer>.2||(live<.08&&bi%2))?0:1;}
      c.st=c.stI+c.go*sm(Math.min(1,bf/.5));
      // drops: everyone dances and the walkers jump, the city stands up tall, the palette changes and the camera swings onto a new heading.
      // Nothing is ever rebuilt or sunk: new buildings come into view because the camera travels on over an endless city. The tide goes out on every drop.
      if(bar){c.bars++;if(F.onBar)c.bo=Math.round(c.bc)%4;}                    // bo: where the bar line falls on our beat count
      // v26 the events: on a new section, a drop, or after sixteen bars without one, the caskets fold and unfold, the court's stairs rearrange and the
      // turning towers make a turn of their own; evP is how far the last has played (five beats)
      c.evP=Math.min(.999,c.evP+dt*bpm/300*S.speed);
      const ev=()=>{if(c.evP>=.999){c.evN=(c.evN+1)%64;c.evP=0;c.evB=c.bars;}};
      if(bar&&c.bars-c.evB>=16)ev();
      c.dT+=dt*bpm/240;c.sT+=dt*bpm/240;
      const newPal=()=>{if(c.pm>=1){c.palB=(c.palA+1+Math.floor(rand()*(ESCHR_PALS-1)))%ESCHR_PALS;c.pm=0;}};
      // a turn of the camera: a new heading 25 to 70 degrees either way, eased in over several seconds
      const turn=k=>{c.haT+=(rand()<.5?-1:1)*(.45+.75*rand())*k;};
      if(!drop&&imp>.2){c.cheerT=Math.max(c.cheerT,1.1);if(c.flP>=.6){c.flC=(c.flC+1)%4000;c.flP=0;}}
      if(!drop&&F.onSection&&c.t-c.lastD>4){newPal();ev();if(c.amp>.04)c.figW=1;c.wd=(c.wd+1+Math.floor(rand()*3))%4;turn(1);c.lastT=c.t;}
      if(drop){ev();c.lastD=c.t;c.dT=0;c.cheerT=2.4;c.tide=0;c.sT=0;newPal();c.wd=(c.wd+1+Math.floor(rand()*3))%4;turn(1.2);c.lastT=c.t;}
      else if(c.t-c.lastD>38&&c.t-c.lastT>38){c.lastD=c.t;newPal();turn(.8);c.lastT=c.t;}
      c.pm=Math.min(1,c.pm+dt/5);if(c.pm>=1)c.palA=c.palB;
      const zE=Math.max(.1,PTR.zoom*(V.kz||1));
      const dEnv=c.dT<2?1:Math.max(0,1-(c.dT-2)/2);
      c.all+=(Math.max(dEnv,.55*F.build)-c.all)*ex(.12);
      c.stat=follow(c.stat,clamp(.4+.5*Math.max(0,1-c.sT/8)-.3*F.breakdown,0,1),.3,3);
      // the dance figure, one to a phrase of eight bars, never the same twice running: 0, 1 a wave of performers crossing on one diagonal or the other,
      // 2 soloists (a new handful of sites every eight beats), 3 call and answer (the sites are a chessboard; black monuments, black streets, white monuments,
      // white streets take eight beats each; 9 Dec, were four and two), 4 rings out of the middle of the view.
      // Stepped figures and changes of figure pass through stillness, so nothing pops; breakdowns and silence are still.
      // 9 Dec: the breakdown is latched (on above .6, off below .35, and held at least 4 s either way) so the tide and the dance cannot flick
      c.bdT+=dt;if(c.bdT>4&&(c.bd?F.breakdown<.35:F.breakdown>.6)){c.bd=c.bd?0:1;c.bdT=0;}
      const phr=Math.floor(c.bars/8);if(phr!==c.phr){c.phr=phr;c.figW=1;}
      c.wv+=dt*bpm/480;let want=1;
      if(c.fig<2||c.fig===4)c.chP=c.wv%1;
      else{const n=8,pb=c.bc-c.bo,sg=Math.floor(pb/n);
        if(pb/n-sg>1-2/n||sg!==c.seg)want=0;
        if(sg!==c.seg&&c.amp<.06){c.seg=sg;c.chP=c.fig===3?(sg%4)*.25:rand();want=1;}}
      if(c.figW){want=0;if(c.amp<.04){c.figW=0;let f;do{f=Math.floor(rand()*5);}while(f===c.fig);c.fig=f;c.seg=-1;}}
      if(c.bd||live<.08)want=0;
      c.amp+=(want-c.amp)*ex(want>c.amp?.45:.3);
      // the tide: in breakdowns, and for one phrase now and then, the water rises over the streets and squares and the city stands in a lagoon
      if(bar&&c.bars%8===0){if(!c.tide&&c.bars>=16&&c.bars-c.tideB>=32&&c.dT>6&&rand()<.3){c.tide=1;c.tideB=c.bars;}else if(c.tide&&c.bars-c.tideB>=8)c.tide=0;}
      {const tw=(c.tide||c.bd)?1.34:-1.3;c.wl+=(tw-c.wl)*ex(tw>c.wl?1.6:1.1);}
      // the camera glides on over the endless city: a heading that wanders a little and swings to a new one at sections and drops (eased over
      // seconds, never a jerk), a speed that keeps the city moving across the screen at any zoom and lifts a little when the music is loud
      {c.haT+=dt*.035*Math.sin(c.t*.021+c.chP*6.3);
        c.ha+=(c.haT-c.ha)*ex(3.2);
        const want=3.2*Math.pow(.42/clamp(zE,.12,3),.6)*(.85+.4*Math.min(1,F.level*1.4));
        c.spd+=(want-c.spd)*ex(1.8);}
      const v=S.speed*c.spd;c.cx+=dt*v*Math.cos(c.ha);c.cy+=dt*v*Math.sin(c.ha);
      if(Math.abs(c.cx)>P*3000)c.cx-=Math.sign(c.cx)*P*3000;if(Math.abs(c.cy)>P*3000)c.cy-=Math.sign(c.cy)*P*3000;
      // the mark surfaces once or twice in a visit, on a snare or a bar line, somewhere else each time
      // 9 Dec: the city's lift on an impact rises over a quarter second instead of in one frame; the bass wave's heading turns over seconds
      c.imE=follow(c.imE,F.impact||0,.25,1.2);
      {const wt=.8987+c.wd*Math.PI/2;if(c.wa<0)c.wa=wt;let e=wt-c.wa;e-=2*Math.PI*Math.round(e/(2*Math.PI));c.wa+=e*ex(.8);}
      c.sgA=Math.min(1,c.sgA+dt/1.9);
      if(c.sgA>=1&&c.t>c.sgT&&(F.onHit||bar)){c.sgA=0;c.sgN++;c.sgT=c.t+55+rand()*50;}
      V.p1=[c.t,c.flow,c.st,c.wl];V.p2=[c.cx,c.cy,Math.round(clamp(c.imE,0,1)*4000)+.96*c.sgA,c.evN+Math.min(.999,c.evP)];
      V.p3=delays.slice(0,4);V.p4=delays.slice(4,8);V.p5=[c.gB,c.gM,c.gH,c.eA];
      c.bL=c.bL||new Float32Array(8);for(let i=0;i<8;i++)c.bL[i]=follow(c.bL[i],L[i]||0,.07,.26);
      const qb=x=>Math.round(clamp(x,0,1)*4095),bl=c.bL,pk=(a,b)=>qb(a)+4096*qb(b),q8=x=>Math.round(clamp(x,0,1)*255);
      const wa=((c.wa/(2*Math.PI))%1+1)%1;
      V.m1=new Float32Array([c.k*S.dose,qb(c.hit)+4096*Math.round(wa*4095),32*q8(c.kS*S.dose)+(c.flC%12)*2+Math.min(.999,c.flP),c.hats+c.hatAge,q8(c.chP)+256*q8(c.all)+65536*q8(c.amp),
        q8(cheer)+256*q8(c.stat)+65536*(c.fig+8*c.rd+16*c.wd+64*(c.sgN%4)),pk(bl[0],bl[1]),pk(bl[2],bl[3]),pk(bl[4],bl[5])]);
      V.m2=eschrPack(c.palA,c.palB,sm(c.pm),.12*Math.sin(c.t*.03));V.m2[8]=pk(bl[6],bl[7]);
    }
  },
