  {
  key:'abyss',name:'ABYSS',src:R_ABYSS,cost:2.1,cont:[],evolves:true,description:'A living neon reef in the deep sea: sculpted coral that bends with the bass current, schools of neon fish, hunting anglerfish, a turtle and her little ones, glass jellyfish that stroke on the kick',kalZoom:.85,
  fb:{zoom:0,rot:0,decay:.22,warp:0,echo:.03,droste:0,win:0,key:.17,live:.18},syms:[8,6,8,12,6],
  auto:{kal:[0,8,6,12],kalCycle:true,kalZoom:.85,transitions:['melt','leak','vortex'],tier:1,kind:'3d',bars:48,fx:{bloom:.42,trails:.3,warp:.15}},
  init:s=>{
    const ch=[0,1,0,2,3,1,0,2][Math.floor(s[2]*8)%8];
    const pal=ch*3+(Math.floor(s[1]*3)%3);
    const sd=Math.floor(s[2]*997)/10;
    const side=s[3]<.5?-1:1;
    // the three glass dancers: a natural swim cycle of their own, but every kick starts a stroke (in canon or in unison)
    const freqs=[0.44,0.50,0.39];
    const D=[0,1,2].map(i=>{
      const t=abyssJellyWaypoint(i,s[1]*10,s[2]+i*.17);
      const ang=(i-1)*.24*side;
      return {x:t[0],y:t[1],vx:Math.sin(ang)*.06,vy:Math.cos(ang)*.06,a:ang,va:0,b:0,ph:(s[0]+i*.333)%1,freq:freqs[i],amp:.68,seed:s[2]+i*.37,pend:-1};
    });
    const ang1=abyssMakeAngler(s[0],1,side,.08+(s[1]-.5)*.22,-side*.50);
    const ang2=abyssMakeAngler(s[3]+.41,0,-side,.30-(s[0]-.5)*.20,side*1.55);
    return {
      chA:ch,chB:ch,chT:1,chDur:4,chCool:6,lo:ch===2?1:0,since:0,evN:0,
      palA:pal,palB:pal,palT:1,palDur:6,palCur:ABYSS_PALS[pal].slice(),
      sdA:sd,hueDriftT:s[0]*80,
      swim:s[3]*64,fc:s[0]*40,flowE:.25,
      kT:9,kAmp:0,carry:0,
      bass:0,mid:0,high:0,hat:0,hatS:0,lvl:0,brk:0,glow:0,surge:0,
      // the current: a signed swing of the water that the coral, the anemones and the schools ride (bass sets its strength,
      // every kick or bass onset throws it the other way)
      swX:0,swV:0,swDir:side,swCool:0,
      snR:3.99,snA:0,dDir:1,pd:0,burst:0,rush:0,bars:0,hp:0,tp:0,cp:0,camT:s[2]*40,
      // travel along the reef: on a new section the camera glides on to a new district of the reef
      reefX:s[1]*40,reefTo:s[1]*40,reefV:0,
      D,fT:s[1]*12,side,lean:[0,0,0],canon:s[2]<.5?1:0,
      ang1,ang2,
      turtleX:-side*2.05,turtleY:.38+(s[1]-.5)*.20,turtleDir:side,turtlePhase:s[2]*6.28,turtleWait:0,
      whaleX:-side*3.9,whaleDir:side,whaleWait:.6,
      kq:null,ki:0,kb:0,kt:0
    };
  },
  frame(V,F,dt){
    const c=V.c;
    const ez=(x,t,k)=>x+(t-x)*(1-Math.exp(-Math.max(0,dt)*k));
    const sp=S.speed||1,AR=abyssSmoothAR;
    const B=BANDS.lv,O=BANDS.on;
    const lowIn=Math.max(F.bass||0,.9*(F.sub||0));

    // followers: light and colour take the raw levels with a short release; motion takes the smoothed twins
    c.bass=AR(c.bass,lowIn,dt,.03,.2);
    c.mid=AR(c.mid,.55*(F.mid||0)+.45*(B[2]||0),dt,.04,.22);
    c.high=AR(c.high,F.high||0,dt,.03,.16);
    const hatIn=F.hat||0;
    c.hat=AR(c.hat,hatIn,dt,.012,.1);
    c.hatS=AR(c.hatS,hatIn,dt,.03,.2);
    c.lvl=AR(c.lvl,F.levelS??F.level??0,dt,.1,.4);
    c.brk=AR(c.brk,F.breakdown||0,dt,.45,.9);
    c.glow=AR(c.glow,.58*c.bass+.48*c.lvl,dt,.06,.3);
    const lowS=Math.max(F.bassS??F.bass??0,.9*(F.subS??F.sub??0));
    c.surge=AR(c.surge,Math.min(1,1.2*lowS),dt,.06,.3);

    c.kT=Math.min(c.kT+dt,9.99);
    const pulseNow=Math.max(c.kAmp*abyssPulse(c.kT),c.carry*Math.exp(-3.8*c.kT));
    const kick=!!F.onKick;
    if(kick){c.carry=Math.min(pulseNow,1.35);c.kT=0;c.kAmp=Math.min(1.12,.5+.68*(F.kick||0))*(1-.3*c.brk);}
    if(c.kT>2.6&&(F.swell||0)>.15&&(F.beatConf??0)<.3){c.carry=Math.min(pulseNow,1.35);c.kT=0;c.kAmp=.36+.38*(F.swell||0);}

    // the current: every kick (or a bass onset, or the swell when there is no beat) throws the water the other way; the
    // bass sets how far. A sprung swing with a little overshoot: a punch on the beat, loose in between
    c.swCool-=dt;
    const bassOn=(O[0]>.85||O[1]>.85)&&c.swCool<=0;
    // with no kick for a moment the current still swings on every beat (or every bar line when there is no beat at all)
    const bt=F.beat??0,beatWrap=bt<(c.pBeat??0)-.5;c.pBeat=bt;
    if(kick||bassOn||(c.kT>.8&&beatWrap&&c.swCool<=0)||(c.swCool<-1.6&&(F.onSceneBar||F.onBar))){c.swDir=-c.swDir;c.swCool=.22;}
    {
      const tgt=c.swDir*(.28+.72*c.surge)*(kick||c.kT<1.2?1:.75);
      const n=Math.max(1,Math.ceil(dt/.012)),h=dt/n,k=95,d=13*Math.sqrt(Math.max(.3,1-.5*(F.smooth??.75)+.38));
      for(let i=0;i<n;i++){c.swV+=(k*(tgt-c.swX)-d*c.swV)*h;c.swX+=c.swV*h;}
      c.swX=Math.max(-1.4,Math.min(1.4,c.swX));
    }

    // clocks: the far jellies rise in strokes on the kick; the schools surge forward on every kick and rush on an arrival
    const energyIn=Math.min(1,.42*c.lvl+.36*c.bass+.22*c.mid);
    c.flowE=AR(c.flowE,energyIn,dt,.07,.28);
    c.rush*=Math.exp(-dt*.8);
    c.swim=(c.swim+dt*sp*((.3+.25*c.flowE)*(1-.4*c.brk)+2.6*pulseNow))%4096;
    c.fc=(c.fc+dt*sp*((.5+.3*c.flowE)*(1-.3*c.brk)+1.15*pulseNow+.45*c.surge+2.4*c.rush))%4096;

    // snare: a ring of light rolls out through the water, the schools dart and turn as one (alternating ways), anemones flinch
    if(F.onHit){c.snR=0;c.snA=Math.min(1,.62+.5*(F.hit||0));c.dDir=rand()<.5?-1:1;}
    c.snR=Math.min(3.99,c.snR+dt*1.38);
    c.snA*=Math.exp(-dt*1.3);

    c.hp=(c.hp+dt*sp*(.2+2.2*c.hatS))%1000;
    c.tp=(c.tp+dt*sp*(.35+2.4*c.mid)*(1-.28*c.brk))%(Math.PI*20);
    c.cp=(c.cp+dt*sp*(.55+3.2*c.hat+.85*c.high))%(Math.PI*20);

    // music structure: an arrival changes the place (a new mood and its palette, the schools rush, the camera glides on to a
    // new district of the reef); a new section glides on to a new district and may send the whale through
    const drop=F.onDrop||(F.drop||0)>c.pd+.45;
    c.pd=F.drop||0;
    const imp=F.onImpact?Math.max(.1,F.impactStrength||0):(drop?.85:0);
    const sec=!!F.onSection&&imp<.6;
    c.chCool-=dt;c.since+=dt;
    c.hueDriftT=(c.hueDriftT+dt*sp*(.55+.45*c.flowE))%6283.185;
    if(imp>0||sec){
      c.evN++;
      const h1=abyssHash(c.evN*.731+c.sdA*.17),h2=abyssHash(c.evN*1.37+c.sdA*.29),big=imp>=.45;
      c.burst=Math.min(1,Math.max(c.burst,.4+.5*Math.max(imp,sec?.45:0)));
      if(big)c.rush=Math.min(1.2,c.rush+.6+.5*imp);
      if(big||sec){c.reefTo+=(2.6+2.2*h1)*(h2<.5?-1:1);}
      if((big||sec)&&c.chT>=1&&c.chCool<=0){
        const opts=[0,1,2,3].filter(k=>k!==c.chB);
        abyssDriftMood(c,opts[Math.floor(h2*opts.length)%opts.length],big?2.2:4);
      }else if((big||sec)&&c.palT>=1){
        abyssDriftPalette(c,abyssZPal(c.chB,c.palB),big?1.6:3);
      }
      if(sec&&c.whaleWait>0)c.whaleWait=0;
      if(imp>=.35||sec){c.canon=h1<.5?1:0;}
    }
    // steady music with no arrivals still travels: a new district every 16 bars once a place has been home for 30 s
    if(c.chT>=1&&c.since>30&&((F.onBar||F.onSceneBar)&&(c.bars+1)%16===0||c.since>52)){
      c.evN++;
      const opts=[0,1,2,3].filter(k=>k!==c.chB);
      abyssDriftMood(c,opts[Math.floor(abyssHash(c.evN*1.37+c.sdA*.29)*opts.length)%opts.length],5);
      c.reefTo+=3.2*(abyssHash(c.evN*.53)<.5?-1:1);
    }
    if(c.chT<1){c.chT=Math.min(1,c.chT+dt/Math.max(c.chDur,1));if(c.chT>=1)c.chA=c.chB;}
    if(c.palT<1){c.palT=Math.min(1,c.palT+dt/Math.max(c.palDur,1));if(c.palT>=1){c.palA=c.palB;c.palCur=ABYSS_PALS[c.palB].slice();}}
    {const loTarget=(c.chB===2?1:0)*abyssQuintic(c.chT)+(c.chA===2?1:0)*(1-abyssQuintic(c.chT));c.lo=ez(c.lo,loTarget,2.5);}
    c.burst*=Math.exp(-dt*.85);
    // the glide along the reef: a critically damped move (about two seconds), wrapped to keep the numbers small
    {const n=Math.max(1,Math.ceil(dt/.02)),h=dt/n;for(let i=0;i<n;i++){c.reefV+=(6*(c.reefTo-c.reefX)-4.9*c.reefV)*h;c.reefX+=c.reefV*h;}
     if(c.reefX>192&&c.reefTo>192){c.reefX-=128;c.reefTo-=128;}if(c.reefX<-192&&c.reefTo<-192){c.reefX+=128;c.reefTo+=128;}}

    // the dance is dealt on the musical one: every downbeat the dancers lean into a new figure together
    const one=(F.onDownbeat&&(F.downConf??0)>.25)||(!((F.downConf??0)>.25)&&(F.onBar||F.onSceneBar));
    if(one){const k=Math.floor(abyssHash(c.bars*.37+c.sdA+c.evN)*5),sg=c.bars%2?1:-1;
      c.lean=[[0,0,0],[.55,.55,.55],[-.45,0,.45],[.5,-.5,.5],[.35,.15,-.35]][k].map(v=>v*sg);}
    if(F.onBar||F.onSceneBar){c.bars++;if(c.palT>=1&&c.bars%8===0)abyssDriftPalette(c,abyssZPal(c.chB,c.palB),2.5);}

    const engKal=typeof autoActive==='function'&&autoActive('symmetry')&&V.kal;
    if(!engKal&&(typeof E!=='undefined'&&E.symmetry?E.symmetry:S.symmetry)==='auto'){
      if(!c.kq){const o=[8,6,12,8].map((k,i)=>[abyssHash(c.sdA*.731+i*1.37),k]).sort((x,y)=>x[0]-y[0]).map(x=>x[1]);c.kq=[o[0],o[1],0,o[2]];c.ki=0;c.kb=0;c.kt=0;}
      c.kt+=dt;if(F.onBar||F.onSceneBar)c.kb++;
      const len=c.kq[c.ki]?16:8;
      if(((F.onBar||F.onSceneBar)&&c.kb>=len)||c.kt>len*2.6||(drop&&c.kb>=4)){c.ki=(c.ki+1)%c.kq.length;c.kb=0;c.kt=0;}
      V.sym=c.kq[c.ki];
    }
    const nf=(typeof effectiveSym==='function'?effectiveSym(V):V.sym)||0,folded=nf>1;

    const beatEnergy=Math.min(1.1,.42*c.bass+.44*c.lvl+.45*c.flowE);
    abyssStepAngler(c.ang1,F,dt,sp,beatEnergy,.26);
    abyssStepAngler(c.ang2,F,dt,sp,beatEnergy,.21);

    // the sea turtle and her little ones: one stroke a bar (the little ones twice), a push forward on each stroke
    c.turtlePhase=(c.turtlePhase+dt*sp*(1.1+.5*c.flowE+.4*c.surge+2.2*pulseNow))%(Math.PI*200);
    const tStroke=Math.sin(c.turtlePhase+.38*Math.sin(c.turtlePhase));
    if(c.turtleWait>0)c.turtleWait-=dt;
    else{
      const tSpd=(.18+.1*Math.max(0,tStroke)+.05*c.flowE+.12*c.rush)*sp;
      c.turtleX+=c.turtleDir*tSpd*dt;
      c.turtleY+=Math.cos(c.turtlePhase-.4)*.02*dt;
      if(c.turtleX*c.turtleDir>3.85){c.turtleDir=-c.turtleDir;c.turtleX=-c.turtleDir*3.8;c.turtleY=.28+(abyssHash(c.bars*.41+c.sdA)-.5)*.4;c.turtleWait=2.2;}
    }
    // the whale: a long pass now and then, and on a new section if it is resting
    if(c.whaleWait>0)c.whaleWait-=dt;
    else{
      c.whaleX+=c.whaleDir*(.2+.05*c.flowE+.1*c.rush)*sp*dt;
      if(c.whaleX*c.whaleDir>6){c.whaleDir=-c.whaleDir;c.whaleX=-c.whaleDir*5.95;c.whaleWait=9;}
    }

    // the three glass dancers. A kick starts a stroke at once (in canon or in unison): the bell's phase jumps to the point of
    // its contraction it is already at, so the bell never snaps; it then drives forward and glides, steering on the beat
    c.fT=(c.fT+dt*sp*(.24+.14*c.flowE))%(Math.PI*200);
    const phi=Math.PI/(2*Math.max(nf,1));
    for(let i=0;i<3;i++){
      const d=c.D[i];
      if(kick)d.pend=c.canon?.07*i:0;
      let rate=d.freq*(.85+.3*c.flowE)*(1-.22*c.brk);
      if(d.pend>=0){d.pend-=dt;if(d.pend<0){const w=abyssJellyWaveJS(d.ph);d.ph=d.ph<.32?d.ph:.32*abyssInvSmooth(w);d.kick=1;}}
      d.kick=(d.kick||0)*Math.exp(-dt*3);
      if(d.ph<.4)rate+=2.4*d.kick;
      d.ph=(d.ph+dt*sp*Math.max(.18,rate))%1;
      const ampTgt=Math.max(.5,Math.min(1,.55+.3*c.flowE+.2*c.surge+.25*d.kick));
      d.amp=AR(d.amp,ampTgt,dt,.08,.5);
      const th=abyssJellyThrust(d.ph)*d.amp;
      let tx,ty;
      if(folded){const r=[.24,.58,.9][i]*(1+.07*Math.sin(c.fT*.9+i*2.1));tx=r*Math.cos(phi);ty=r*Math.sin(phi);}
      else{const t=abyssJellyWaypoint(i,c.fT,d.seed);tx=t[0];ty=t[1];}
      let sepX=0,sepY=0;
      for(let j=0;j<3;j++){if(j===i)continue;const e=c.D[j],ex=d.x-e.x,ey=d.y-e.y,r=Math.hypot(ex,ey);
        if(r<.68&&r>1e-4){const k=(.68-r)/.68;sepX+=ex/r*k*k*.52;sepY+=ey/r*k*k*.52;}}
      const dx=tx-d.x,dy=ty-d.y,dist=Math.hypot(dx,dy);
      let wantA;
      if(folded)wantA=Math.PI/2-phi;
      else{const toT=Math.atan2(dx,Math.max(dy,-.28)+.38),pull=Math.min(1,dist/.85);
        wantA=Math.max(-1.35,Math.min(1.35,c.lean[i]*.7+.12*c.swX+toT*pull*(1-.3*Math.abs(c.lean[i]))));}
      const errA=abyssWrap(wantA-d.a);
      const maxRate=(.7+2.6*th)*sp;
      const wantVa=Math.max(-maxRate,Math.min(maxRate,errA*1.8));
      d.va=ez(d.va,wantVa,3.5);
      d.a=Math.max(-1.65,Math.min(1.65,d.a+d.va*dt));
      const jetForce=(.05+.62*th)*sp;
      const curX=(dx*(folded?1.15:.26)+sepX+.1*c.swX)*sp,curY=(dy*(folded?1.15:.28)+sepY)*sp;
      const ax=Math.sin(d.a)*jetForce+curX-d.vx*1.85,ay=Math.cos(d.a)*jetForce+curY-d.vy*1.85;
      d.vx+=ax*dt;d.vy+=ay*dt;
      d.x=Math.max(-1.95,Math.min(1.95,d.x+d.vx*dt));
      d.y=Math.max(-1.05,Math.min(1.12,d.y+d.vy*dt));
      const crossFlow=d.vx*Math.cos(d.a)-d.vy*Math.sin(d.a);
      d.b=ez(d.b,Math.max(-.82,Math.min(.82,-d.va*.62-crossFlow*.75-.25*c.swX)),3.2);
    }

    const pe=abyssQuintic(c.palT),PB=ABYSS_PALS[c.palB];
    const hDrift=[.032*Math.sin(c.hueDriftT*.031),.038*Math.sin(c.hueDriftT*.023+1.7),.028*Math.sin(c.hueDriftT*.019+3.4),.04*Math.sin(c.hueDriftT*.029+5.1)];
    const curH=[0,1,2,3].map(k=>(abyssLerpHue(c.palCur[k],PB[k],pe)+hDrift[k]+1)%1);

    // uniforms (pairs of 0..1 values packed two per float by abyssPack; a sign carries a direction: abyssSgn)
    const P=abyssPack,G=abyssSgn,m01=x=>Math.max(0,Math.min(.999,x||0));
    const a1=c.ang1,a2=c.ang2;
    const chCode=c.chA*16+c.chB*4+Math.min(.999,abyssQuintic(c.chT));
    V.p1=[c.swim,V.mt%628.3185,P(c.kT/10,c.kAmp/1.5),chCode];
    V.p2=[P(c.lo,Math.min(1,1.6*c.hatS)),c.fc,P(c.hp%1,Math.min(.999,c.snR/4)),G(c.dDir,P(m01(c.snA),m01(c.burst)))];
    V.p3=[a1.x,a1.y,P(a1.jaw,a1.chompFlash),G(a1.dir,P(a1.preyVis,m01(c.rush/1.2)))];
    V.p4=[a1.preyX,a1.preyY,P(a2.preyProg,a2.chompFlash),G(c.whaleDir,P(c.whaleX/14+.5,c.surge))];
    V.p5=[c.tp,c.cp,P(c.turtleX/8+.5,c.turtleY/3+.5),G(c.turtleDir,P(tStroke*.5+.5,c.swX/3+.5))];
    V.m1=new Float32Array([
      P(curH[0],curH[1]),P(curH[2],curH[3]),
      P(c.D[0].ph,m01(c.D[0].amp)),P(c.D[1].ph,m01(c.D[1].amp)),
      P(c.D[2].ph,m01(c.D[2].amp)),c.reefX,
      a2.x,a2.y,G(a2.dir,P(a2.jaw,m01(c.hat*1.4)))
    ]);
    const dp=d=>[d.x,d.y,P(abyssWrap(d.a)/(Math.PI*2)+.5,m01(d.b*.5+.5))];
    V.m2=new Float32Array([...dp(c.D[0]),...dp(c.D[1]),...dp(c.D[2])]);
  }
  },
