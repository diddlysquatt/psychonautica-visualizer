  {
  key:'scribe',name:'GL1PH',src:R_SCRIBE,cost:1.1,phoneCost:1.4,cont:[],evolves:true,description:'an alchemical codex at the centre of a great gold seal: emblem plates, sigils that draw themselves, drolleries walking the floor, a script nobody can read',
  fb:{zoom:0,rot:0,decay:.1,warp:0,echo:0,droste:0,win:0,key:.05,live:.05},syms:[0,0,0,0,8,6,12,4,2],kalZoom:.8,
  auto:{kal:[0,0,0,2,4,8,6],kalCycle:true,kalZoom:.8,zoom:[.2,1.6],transitions:['kaleido','melt','portal'],kind:'flat',fx:{bloom:.3,chroma:.1,flashes:.2,trails:.3,warp:.15},notes:'An alchemical codex on a great gold seal. Emblem plates (a plant of the unknown herbal, the alembic, Sol, the ouroboros, a drollery, Luna, the green pools, the tree of metals) face a page of invented script. Sigils draw themselves on sections; each strong arrival advances the Work a stage.'},
  init:(s)=>{
    const r=scribeRng(fract(Math.sin(s[0]*12.9898+s[1]*78.233+s[2]*37.719+s[3]*11.13)*43758.5453));
    const A=scribeForm(r,null);
    const dir=r()<.5?-1:1;
    const az0=dir*(.45+.55*r());
    const c={rnd:r,A,B:A,turnR:0,bcur:0,line:0,cell:0,cT:0,fill:-1,closing:false,pass:3,lineT:0,burst:3.2,lens:new Array(36).fill(0),
      hd:0,hdT:0,hdP:5,gl:0,glT:0,glP:2,wall:r()*400,ip:1,is:1+Math.floor(r()*1000),kickA:9,kgap:9,impA:9,impS:0,snA:9,
      pitch:.5,pitchGoal:.5,note:0,beatGap:9,beatSource:0,
      leafBars:2,plateBar:0,hatInk:0,breakInk:0,notes:[0,0,0,0],noteSlot:-1,noteGap:9,
      ten:0,kp:0,kq:0,pgs:0,done:false,rk:0,kc:0,sn:0,sc:0,hw:0,hc:0,fp:0,hgap:9,sgap:9,sigT:-1,sigGap:25+30*r(),sigV:0,lt:r()*6,
      cam:[0,0],camv:[0,0],pp:0,phr:0,secGap:12,sinceTurn:10,plateAge:0,sig:0,hatP:0,
      bassS:0,midS:0,highS:0,energyS:0,kickT:0,kickE:0,snareT:0,snareE:0,hatT:0,hatE:0,
      az:az0,el:.92,azv:0,elv:0,st:0,stA:az0,dir,sinceSt:0,rot:0,rotq:0,pt:0,ptD:3.0,pend:false};
    {const Ly=SCRIBE_LAY[A.lay];for(let l=0;l<36;l++){const C=l<Ly.n?Ly.C(l):19;c.lens[l]=Math.max(2,C-Math.floor(r()*C*.35));}}
    c.line=Math.floor(r()*4);c.cell=c.cT=Math.floor(r()*Math.min(6,SCRIBE_LAY[A.lay].C(c.line)));
    c.deck=scribeDeck(scribeRng(fract(A.al*.000113)),A.plate);
    return c;
  },
  frame(V,F,dt){
    const c=V.c,r=c.rnd;
    dt=clamp(Number.isFinite(dt)?dt:0,0,.25);
    const L=typeof BANDS!=='undefined'?BANDS.lv:null;
    const O=typeof BANDS!=='undefined'?BANDS.on:null;
    const useCue=F.beatConf>.4 && F.tempo>0 && Number.isFinite(F.pulse);
    const bs=60/clamp(useCue?F.tempo:(F.bpm||100),35,240);
    const dose=clamp(Number(S.dose)||0,0,1.5),spd=clamp(Number(S.speed)||0,0,2.5),sm=clamp(F.smooth||0,0,1);
    const silent=!!F.silent;
    const bass=silent?0:(L?Math.max(L[0]||0,L[1]||0):(F.bass||0));
    const mid=silent?0:(L?.5*((L[2]||0)+(L[3]||0)):(F.mid||0));
    const pres=silent?0:(L?Math.max(L[4]||0,(L[5]||0)*.45):(F.mid||0));
    const high=silent?0:(L?Math.max(L[6]||0,L[7]||0,(L[5]||0)*.75):(F.high||0));
    const hatLv=silent?0:(L?Math.max(L[6]||0,L[7]||0):(F.hat||0));
    const zoom=typeof PTR!=='undefined'?clamp(PTR.zoom,.15,2.5):1;
    // ---- glow envelopes (light and colour only; the motion below steps on the hits)
    const dScale=.72+.34*dose;
    const envStep=(cur,tgt,att,rel)=>cur+(tgt-cur)*(1-Math.exp(-dt/(tgt>cur?att:rel)));
    c.bassS=envStep(c.bassS||0,clamp(bass*dScale,0,1),.07,.36);
    c.midS=envStep(c.midS||0,clamp(mid*dScale,0,1),.07,.32);
    c.highS=envStep(c.highS||0,clamp(high*dScale,0,1),.05,.25);
    c.energyS=envStep(c.energyS||0,silent?0:clamp((F.energy||(bass+mid+high)/3)*dScale,0,1),.22,.65);
    const kickOn=silent?0:Math.max(F.onKick?clamp(.58+.42*(F.kick||.65),0,1):0,O?Math.max(O[0]||0,O[1]||0)*.95:0,clamp((F.kick||0)*.82,0,1));
    c.kickT=Math.max((c.kickT||0)*Math.exp(-dt/.3),clamp(kickOn*dScale,0,1));
    c.kickE=envStep(c.kickE||0,c.kickT,.03,.22);
    const snareOn=silent?0:Math.max(F.onHit?.92:0,O?Math.max(O[4]||0,O[5]||0)*.95:0,pres*.5);
    c.snareT=Math.max((c.snareT||0)*Math.exp(-dt/.26),clamp(snareOn*dScale,0,1));
    c.snareE=envStep(c.snareE||0,c.snareT,.03,.2);
    const hatOn=silent?0:Math.max(clamp((F.hat||0)*1.35,0,1),O?Math.max(O[6]||0,O[7]||0)*.95:0,hatLv*.5);
    c.hatT=Math.max((c.hatT||0)*Math.exp(-dt/.2),clamp(hatOn*dScale,0,1));
    c.hatE=envStep(c.hatE||0,c.hatT,.03,.16);
    c.hatInk=c.hatE;
    // Both phase and duration come from the same audible clock. Changing clocks never invents a beat.
    const source=silent?0:useCue?2:(F.conf>.32 && F.bpm>0?1:0);
    const phase=source===2?F.pulse:(F.beat||0);
    c.beatGap+=dt;
    const onBeat=source!==0 && source===c.beatSource && phase<c.pp-.5 && c.beatGap>.48*bs;
    if(onBeat)c.beatGap=0;
    c.beatSource=source;c.pp=phase;
    const down=F.onDownbeat||(((F.downConf||0)<.25)&&(F.onBar||F.onSceneBar));
    if(down || F.onSceneBar){c.leafBars=Math.min(5,c.leafBars+1);c.plateBar=(c.plateBar+1)%16;}
    c.breakInk=ease(c.breakInk,clamp((F.breakdown||0)*1.55,0,1),dt,.75);
    c.ten=ease(c.ten,F.tension||0,dt,.45);
    const lay=SCRIBE_LAY[c.A.lay];
    // ---- the main hand (mids): a burst of letters on every beat, more when it is loud; the line ends on the bar line
    const C=lay.C(c.line),c0=c.cell;
    if(c.fill<0){
      const melodicStroke=!source && !silent && F.onNote && c.beatGap>.16;
      if(!c.closing && (onBeat || melodicStroke)){
        const phrase=melodicStroke?.65+1.9*clamp(F.note??.5,0,1):1.4+4.2*Math.pow(c.midS,.8)+2.2*c.ten;
        const k=Math.max(1,Math.round(phrase*Math.min(1,.4+dose)*C/19));
        c.cT=Math.min(C,c.cT+k);c.burst=clamp(k/(.42*bs),2,9);
        if(melodicStroke)c.beatGap=0;
      }
      if(!c.closing)c.cT=Math.min(C,c.cT+dt*(.04+1.5*c.midS*c.midS)*spd);   // the mids keep the pen going between the beats
      c.cell=Math.min(c.cT,c.cell+dt*c.burst*spd);
      c.lineT+=dt;
      if(!c.closing && ((down&&c.cell>=3)||(c.cell>=C-.001&&c.lineT>6.4*bs)||c.lineT>9)){
        const len=Math.min(C,Math.max(1,Math.ceil(c.cell-.001)));
        c.cT=len;c.lens[c.line]=len;c.closing=true;c.burst=Math.max(c.burst,4);
      }
      if(c.closing && c.cell>=c.cT-.02){c.cell=c.cT;c.closing=false;c.fill=0;}
      c.wall+=Math.max(0,c.cell-c0);
    }else{
      const fl=dt/.36;c.fill+=fl;c.wall+=fl*Math.max(0,20-c.lens[c.line]);
      if(c.fill>=1){c.fill=-1;c.closing=false;c.line++;c.cell=c.cT=0;c.lineT=0;if(c.line>=lay.n){c.line=0;c.pass++;c.done=true;}else if(c.sinceTurn>26)c.done=true;}
    }
    // ---- the big hand (bass): a stroke of the headline on every kick. The kick also steps the rings of books, the seal's star, the orbiting
    // medallions and the serpents round (rot), the lamp chase round the shelves (rk) and the small books' page-turn chase (kp)
    c.kgap+=dt;c.kickA=Math.min(9,c.kickA+dt);
    if(!silent && F.onKick && (F.kick||0)>.28 && c.kgap>.14){c.kgap=0;c.kickA=0;c.hdT+=1;c.kq+=.25;c.kc+=1;c.rotq+=1;}
    c.rotq+=dt*.12*c.energyS*spd;   // music with no kick still turns the world, slowly
    scribeSpr(c,'rot',c.rotq,7/(1+.6*sm),dt);   // v28: a softer step (the owner found the motion jerky)
    if(c.rotq>=9072&&c.rot>=9072){c.rotq-=9072;c.rot-=9072;}
    scribeSpr(c,'rk',c.kc,15/(1+.5*sm),dt);if(c.kc>=8&&c.rk>=8){c.kc-=8;c.rk-=8;}
    scribeSpr(c,'kp',c.kq,9/(1+sm),dt);if(c.kq>=512&&c.kp>=512){c.kq-=512;c.kp-=512;}
    c.hdT+=dt*c.bassS*c.bassS*.5*spd;
    c.hd=Math.min(c.hdT,c.hd+dt*8*spd);
    if(c.hd>=21){c.hd-=21;c.hdT-=21;c.hdP++;}
    // ---- the small hand (highs): gloss, runs of it on the hats; each hat steps the gold glints a notch (hw)
    c.hgap+=dt;
    const hatHit=!silent && (F.hat||0)>.5 && c.hatP<.3;
    if(hatHit){c.glT+=4;if(c.hgap>.07){c.hgap=0;c.hc+=.5;}}
    c.hatP=F.hat||0;
    scribeSpr(c,'hw',c.hc,20/(1+.5*sm),dt);if(c.hc>=8&&c.hw>=8){c.hc-=8;c.hw-=8;}
    c.glT+=dt*(.4+30*Math.pow(c.highS,1.3)+22*c.ten)*spd*Math.min(1,.4+dose);
    c.gl=Math.min(c.glT,c.gl+dt*45);
    {const gcap=lay.n*90;if(c.gl>=gcap){c.gl-=gcap;c.glT-=gcap;c.glP++;}}
    c.lt=(c.lt+dt*(.12+1.1*c.midS)*spd)%(Math.PI*2000);
    c.fp=(c.fp+dt*(.02+.9*Math.max(pres,c.highS*.5))*spd)%1;
    // ---- the initial: redrawn by the big hand after an impact or a turn
    if(c.ip<1)c.ip=Math.min(1,c.ip+dt*(.3+.9*c.bassS)*spd);
    // ---- the snare: its age (sigils ignite, serpents strike, rubrics flare) and a half turn of the medallions' sigils and the cable (sn)
    c.impA=Math.min(12,c.impA+dt);c.snA=Math.min(9,c.snA+dt);c.sgap+=dt;
    if(!silent && (F.onHit||(O&&Math.max(O[4]||0,O[5]||0)>.55)) && c.sgap>.12){c.sgap=0;c.snA=0;c.sc+=1;}
    scribeSpr(c,'sn',c.sc,13/(1+.5*sm),dt);if(c.sc>=2&&c.sn>=2){c.sc-=2;c.sn-=2;}
    c.plateAge=(c.plateAge||0)+dt;c.sinceTurn+=dt;c.secGap+=dt;
    // ---- impacts: gold floods the strokes; strong ones bring a new initial; a real drop throws the old opening up in fragments and turns the page
    let imp=F.onImpact?(F.impactStrength||.5):0;
    if(!imp&&F.onDrop&&c.impA>.6)imp=.85;
    let turn=null;
    const free=c.pt<=0 && c.turnR<=0;
    if(imp>0){
      c.impA=0;c.impS=(imp>=.8&&F.onDrop)?2:(imp>=.45?1:.45);
      if(imp>=.45&&c.ip>=1){c.is++;c.ip=0;}
      if(imp>=.8&&F.onDrop&&free&&c.sinceTurn>6){turn={fam:0,lay:.5,pal:1,bor:.6,mode:.8,drop:true,plate:true};}   // 9 Dec: only a real drop throws the page up in fragments
      else if(imp>=.5&&free&&c.sinceTurn>4){turn={fam:0,lay:.6,pal:.7,bor:.5,mode:.5,plate:c.plateAge>8};}   // 9 Dec: a strong impact turns a leaf
    }
    c.noteGap+=dt;
    if(F.onNote && !silent){
      c.pitchGoal=clamp(F.notePos??.5,0,1);
      if(c.noteGap>=.14){
        c.noteSlot=(c.noteSlot+1)%4;
        c.notes[c.noteSlot]=1+Math.round(14*c.pitchGoal);
        c.noteGap=0;
      }
    }
    c.pitch=ease(c.pitch,c.pitchGoal,dt,.19+.18*sm);
    const note=silent?0:clamp((F.note??0)*dose,0,1);
    c.note=ease(c.note,note,dt,note>c.note?.065:.30);
    // ---- sections turn the page: a new spread (script, layout, palette, border) and a new plate on the left
    const dropHold=c.impS>1.5&&c.impA<2.8;
    if(F.onSection&&c.secGap>6&&free&&!dropHold&&!turn&&c.sinceTurn>5){
      c.secGap=0;const lo=F.secLow||0,hi=F.secHigh||0;
      turn={fam:1,lay:lo>.45?.75:.45,pal:hi>.35?.85:.55,bor:.45,mode:.85,plate:c.plateAge>12};
    }
    // a finished page turns on a bar line: a new layout, palette or border (the script and the plate stay until the section changes)
    if(c.done){c.done=false;c.pend=true;}
    if(F.onPhrase){c.phr++;if(c.sinceTurn>16)c.pend=true;}
    if(c.pend&&(down||c.sinceTurn>40)&&free&&!dropHold&&!turn&&c.sinceTurn>8){
      c.pend=false;turn={fam:0,lay:.85,pal:.65,bor:.5,mode:.3};c.pgs++;
    }
    if(turn){
      c.leafBars=2;c.B=c.A;c.A=scribeForm(r,c.A,turn);
      if(!c.deck.length)c.deck=scribeDeck(r,c.B.plate);
      if(turn.plate||c.plateAge>48){c.A.plate=c.deck.pop();c.plateAge=0;}else c.A.plate=c.B.plate;
      c.bcur=c.line*64+Math.floor(c.cell);c.turnR=.001;c.sinceTurn=0;
      if(!turn.drop){c.pt=.001;c.ptD=clamp(2*bs,.95,1.25);}   // 9 Dec: about a second (was 1.8 to 2.8 s)
      c.lvs=(c.lvs||0)+1;
      c.pass++;c.line=0;c.cell=c.cT=0;c.fill=-1;c.closing=false;c.lineT=0;
      if(c.ip>=1){c.is++;c.ip=0;}
      c.goSt=true;
    }
    if(c.pt>0){c.pt+=dt/c.ptD;if(c.pt>=1)c.pt=0;}
    {const tg=.5+.42*Math.sin((c.lvs||0)*.83+(c.pt>0?.83*c.pt:0)-.4);c.stk=(c.stk??tg)+(tg-(c.stk??tg))*(1-Math.exp(-dt/.35));}
    if(c.turnR>0){c.turnR+=dt*(1.5+3/zoom);if(c.turnR>3+16/zoom&&c.pt<=0&&!(c.impS>1.5&&c.impA<2.8)){c.turnR=0;c.B=c.A;}}
    // ---- the seal: once in a while, a span of a finished line resolves into the maker's mark for two seconds
    c.sigGap+=dt;
    if(c.sigT>=0){c.sigT+=dt;if(c.sigT>2.6){c.sigT=-1;c.sigV=0;}}
    else if(c.sigGap>70&&c.turnR<=0&&c.fill>=0&&c.fill<.2&&c.line>0&&c.A.lay!==1&&r()<.5){const l=c.line-1,len=c.lens[l];
      if(len>=8){const st=r()<.5?0:Math.max(0,len-6);c.sigL=l;c.sigC=st;c.sigT=0;c.sigGap=0;}}
    if(c.sigT>=0)c.sigV=1+c.sigL*64+c.sigC+Math.min(c.sigT/3,.999);
    // ---- the camera: it glides between stations (the whole spread, the plate, the great initial, a corner of the border with its serpents,
    // the seal on the floor, a low look across the bowl, the orbiting scroll, the shelves) on sections, page turns and phrase lines; it steps
    // round a notch each bar and drifts a little faster with the energy. Smooth springs, never a wobble, never following the pen.
    {c.sinceSt=(c.sinceSt||0)+dt;
     const go=(F.onSection&&c.sinceSt>9)||(c.goSt&&c.sinceSt>12)||(F.onPhrase&&c.sinceSt>18)||c.sinceSt>30;c.goSt=false;
     if(go){c.st=(c.st+1+Math.floor(r()*7))%8;c.sinceSt=0;if(F.onSection&&r()<.5)c.dir=-c.dir;}
     if(down)c.stA+=.05*c.dir;
     c.stA+=dt*c.dir*(.012+.03*c.energyS)*spd;
     if(c.stA>1000||c.stA<-1000){const w=Math.round(c.stA/(2*Math.PI))*2*Math.PI;c.stA-=w;c.az-=w;}
     const GS=6,ST=[[0,-.25,0,.98],[-.535*GS,0,.28,.92],[.36*GS,1.05,-.22,.96],[.88*GS,.56*GS,.5,.92],[0,-6.6,.18,.78],[0,-1.1,-.36,.62],[-4.6,-4.9,.7,.66],[0,-9.2,0,.68]][c.st];
     c.drift=((c.drift||0)+dt*spd)%10000;const dr=c.drift;
     const g=scribeSS(.55,1.3,zoom),tx=ST[0]*g+.5*Math.sin(dr*.071+1.1),ty=ST[1]*g-GS*.12*(1-g)+.4*Math.sin(dr*.053);   // 9 Dec: the point looked at drifts slowly
     const sw=1.6/(1+sm);
     for(let i=0;i<2;i++){const o={x:c.cam[i],xv:c.camv[i]};scribeSpr(o,'x',i?ty:tx,sw,dt);c.cam[i]=o.x;c.camv[i]=o.xv;}
     const zf=scribeSS(.2,1.6,zoom);
     const elT=clamp(.95-.2*zf+(ST[3]-.9)*g+.06*Math.sin(dr*.047+.6),.55,1.28),azT=c.stA+ST[2]*g+.12*Math.sin(dr*.031);   // 9 Dec: and the eye sways, so near and far slide   // 8 Dec: a little lower (was 1.06 - .24 zf), so the book's depth and the hoops read
     scribeSpr(c,'az',azT,sw,dt);scribeSpr(c,'el',elT,sw,dt);}
    if(c.dbg){const d=c.dbg;if(d.cam){c.cam=d.cam.slice();c.camv=[0,0];}if(d.A)Object.assign(c.A,d.A);if(d.B)Object.assign(c.B,d.B);for(const k of ['line','cell','cT','fill','pass','hd','hdT','gl','glT','ip','turnR','impA','impS','sigV','snA','kickA','pt','az','el','rot'])if(d[k]!=null)c[k]=d[k];}
    // ---- uniforms
    const m1=new Float32Array(9);for(let i=0;i<6;i++){let v=0;for(let k=0;k<4;k++)v+=(c.lens[i*4+k]&31)*Math.pow(32,k);m1[i]=v;}
    for(let i=0;i<4;i++)m1[i]+=1048576*c.notes[i];
    m1[4]+=1048576*(Math.max(c.noteSlot,0)+4*Math.round(3*c.breakInk));
    m1[5]+=1048576*Math.round(15*c.hatInk);
    const fr=(x,m)=>{const v=x/m;return clamp(v-Math.floor(v),0,.9995);};
    const q8=x=>Math.min(255,Math.round(clamp(x,0,1)*255));
    V.p1=[c.line+clamp(c.highS,0,.9995),c.cell,c.pass+fr(c.hw,8),c.fill];
    V.p2=[c.hd,c.hdP+fr(c.sn,2),c.gl,c.glP+fr(c.rk,8)];
    V.p3=[c.wall,Math.min(c.ip,.999)+2*Math.round(clamp(c.stk??.5,0,1)*100),c.lt,c.kickA];
    V.p4=[c.impA,c.impA<6?c.impS*Math.exp(-c.impA*.35):0,c.kp,c.snA];
    V.p5=[c.turnR,c.pt>0?c.pt:0,4096*c.plateBar+512*c.leafBars+Math.floor(c.fp*512)+clamp(c.ten,0,.995),q8(c.kickE)*65536+q8(c.snareE)*256+q8(c.hatE)];
    m1[6]=c.az;m1[7]=c.el;m1[8]=c.rot;V.m1=m1;
    const tone=Math.round(127*c.pitch)+128*Math.round(63*c.note);
    const envPack=(c.is&63)+64*(Math.round(clamp(c.bassS,0,1)*511)+512*Math.round(clamp(c.midS,0,1)*511));
    V.m2=new Float32Array([scribePack(c.A),scribePack(c.B),c.A.al,c.B.al,c.cam[0],c.cam[1],c.sigV,envPack,c.bcur+2048*tone]);
  }
  },
