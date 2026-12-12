  {
  key:'cathedral',continuousJourney:true,cont:['hue'],name:'Elf',src:R_CATHEDRAL,cost:2.6,phoneCost:5.1,kalZoom:.8,
  fb:{zoom:0,rot:0,decay:.24,warp:.02,echo:.06,droste:0,win:.45,key:.2,live:.6},syms:[0,0,0,0,0,6,8,12,8,6,4,5],
  // v12 Auto Show (v12/b0_kal, 3 seeds x 2 times at kalZoom .8): 6/8 are full stained-glass rose windows on every seed,
  // 12/5/4/16 good, unfolded is the journey with the elves; 2 slices the corridors, 3 is uneven
  auto:{kal:[6,8,0,12,5,4,16],kalCycle:true,kalZoom:.8,tier:2,kind:'3d',bars:32,transitions:['portal','leak'],fx:{trails:.4,bloom:.35},
    notes:'v12: great in kaleidoscope; 6/8 best, 12/5/4/16 good, unfolded keeps the elves and the journey'},
  init:seed=>elfTourInit(seed),
  // test hooks (route fast-forward for review renders)
  tools:{tick:(c,fr,dt)=>elfTourResidentTick(c,fr,dt),step:(c,dt,a,t)=>elfTourStep(c,dt,a,t),de:p=>elfDE(p),at:(c,d)=>elfTourAt(c,d)},
  frame(V,F,dt){
    const c=V.c,ed=Math.max(0,dt);
    // Travel is locked to the beat: V.trav already runs double-time after a drop, half-time in breakdowns and
    // faster through a build; on top, each beat gives a smooth forward surge (velocity peaks just after the kick).
    if(c.lt==null)c.lt=V.trav;
    const dtr=Math.max(0,Math.min(.5,V.trav-c.lt));c.lt=V.trav;
    const calm=Math.max(0,Math.min(1,Number(S.motionSmooth)||0));
    const surge=1+.1*(1-.6*calm)*Math.cos(2*Math.PI*((F.beat||0)-.12))*Math.min(1,(F.conf||0)*1.5);
    if(F.drop>.6&&c.lastDrop<=.6){
      // the drop: a burst of speed down the nave and a new jewel palette, while the lamps flare in its colours
      c.boostT=1;if(c.palM>0)c.palA=c.palB;c.palN++;c.palB=(c.palA+1+c.palN%6)%8;c.palM=.001;c.palRate=2.2;c.palBeats=0;
    }
    c.lastDrop=F.drop;
    // (pass 25 Nov) an arrival in the music (impact) lunges the explorer forward, scaled by its strength; a new section of the
    // song brings a new jewel palette (a slow crossfade), so the colours follow the song's chapters
    if(F.onImpact)c.boostT=Math.max(c.boostT,.25+.75*(F.impactStrength||0));
    if(F.onSection&&!(F.drop>.6)){if(c.palM>0)c.palA=c.palB;c.palN++;c.palB=(c.palA+1+c.palN%6)%8;c.palM=.001;c.palRate=F.onImpact?1.4:.5;c.palBeats=0;}
    c.boostT*=Math.exp(-ed/1.6);c.boost+=(c.boostT-c.boost)*(1-Math.exp(-ed*3.5));
    c.palBeats+=dtr;
    if(c.palBeats>80&&c.palM===0){c.palN++;c.palB=(c.palA+1+c.palN%6)%8;c.palM=.001;c.palRate=.25;c.palBeats=0;}
    if(c.palM>0){c.palM+=ed*c.palRate;if(c.palM>=1){c.palA=c.palB;c.palM=0;}}
    // the user's zoom: zoomed out, the director prefers the great halls and the camera pulls back and up
    const zm=Math.max(.1,Math.min(4,((typeof PTR!=='undefined'&&PTR.zoom)||1)*(V.kz??1)));
    c.bigPref=.3+.3*(.5+.5*Math.sin(V.trav*.017+V.seed[2]*6.28));   // v13: zoom no longer steers the route toward the great halls (zoom is a camera move only)
    c.diving=!!(c.segs[0]&&c.segs[0].dive);
    // meeting a resident, the explorer slows down to look (the beat lock is kept: only the rate dips); in the great
    // halls it glides faster, so a crossing of the colossal spaces still takes only a few bars
    // (pass 25 Nov) pacing: the explorer travels briskly between the sights and glides slowly through them (round a dome, over
    // a bridge, along a gallery, up a shaft), so the journey has destinations and held views instead of one constant drift
    {const s0=c.segs[0],k=s0&&s0.kind,pw=s0&&s0.dive?1:k==='hall'?.82:k==='bridge'?.7:k==='spiral'?.95:s0&&s0.room?1.05:s0&&s0.look?.78:1.14;
     c.pace=c.pace==null?pw:c.pace+(pw-c.pace)*(1-Math.exp(-ed*.9));}
    const advRaw=ELF_BEAT_DIST*dtr*surge*(1+1.4*c.boost)*(1-.22*(c.meet||0))*(1+.5*c.vastS)*(1+.7*(c.plIn||0))*c.pace;   // (8 Dec) .5 (was .9): the great places are seen, not rushed through
    // v11: the speed is low-passed per second (tempo changes, drops and meetings glide instead of lurching) and a
    // cruise floor keeps the explorer moving through quiet passages and when the beat clock stalls
    const vWant=Math.max(ed>0?advRaw/ed:0,ELF_BEAT_DIST*.9*(1+.5*c.vastS)*(1+.7*(c.plIn||0))*c.pace);
    c.vS=c.vS==null?vWant:c.vS+(vWant-c.vS)*(1-Math.exp(-ed*(2-1.3*calm)));
    const adv=c.vS*ed;
    // gaze phrases: in the second half of every eight bars the camera looks toward the nearest resident ahead
    const ph=(V.trav/32)%1;c.lookWant=Math.max(.85*(c.meet||0),Math.max(0,Math.min(1,Math.min((ph-.45)*8,(.97-ph)*8))));c.trav=V.trav;
    c.buildS=(c.buildS||0)+((F.build||0)-(c.buildS||0))*(1-Math.exp(-ed*1.5));
    const fr=elfTourStep(c,dt,adv,S.speed*(1+1.4*c.boost)*(1+.6*c.buildS));
    // v11: ride lower in the corridors (it hugged the ceiling), only where the stone below leaves room
    {const lw=1-Math.min(1,Math.abs(fr.f[1])*1.4),d0=elfDE(fr.p),q=[fr.p[0],fr.p[1]-.11*fr.sig,fr.p[2]],ok=elfDE(q)>=.6*d0?1:0;
     c.low=(c.low||0)+(lw*ok-(c.low||0))*(1-Math.exp(-ed*.8));fr.p=[fr.p[0],fr.p[1]-.11*fr.sig*c.low,fr.p[2]];}
    if(c.reinit){c.reinit=0;if(c.camS){c.camS=c.camS.map(x=>x*3);c.camV=c.camV.map(x=>x*3);} // the hop re-expresses the world 3x larger about the origin: the spring keeps going
      elfTourResidents(c,{p:fr.p,f:fr.f},true);for(const e of c.inhabitants)e.fade=0;c.plOpen=0;}
    // (9 Dec) the great room ahead opens as the explorer comes within about 26 units of its entry (the walls draw back over a few seconds,
    // never a cut; a new section of the song or a drop on the way in throws it open at once) and closes once the camera has left it
    {c.plQ=c.plQ||[];let pl=c.plQ[0];
     const sNow=(c.shiftLen||0)+c.along;   // how far the explorer has come along the route
     if(pl&&pl.done&&c.plQ[1]&&!c.diving){const n=c.plQ[1];if(sNow>n.sIn-24){c.plQ.shift();pl=n;c.plOpen=0;}}
     let tgt=0,rate=.8,al=-1e9;
     if(pl&&!c.diving){
       al=elfTourDot(elfTourAdd(fr.p,pl.C,-1),pl.d);
       const alC=c.camS?elfTourDot(elfTourAdd(c.camS,pl.C,-1),pl.d):al;
       if(!pl.t0&&sNow>pl.sIn-20)pl.t0=c.age||1e-3;
       if(pl.t0&&(pl.piece?sNow>pl.sOut+10:sNow>pl.sOut+4&&alC>pl.half+2)||pl.t0&&(sNow>pl.sOut+40||(c.age||0)-pl.t0>(pl.piece?60:40)))pl.done=1;
       tgt=pl.t0&&!pl.done?1:0;rate=tgt?((F.onSection||F.drop>.6&&c.lastDrop2<=.6)&&c.plOpen<.5?2.4:.8):1.2;
       if(tgt&&!pl.staged){pl.staged=1;elfPlaceEvent(c,pl);}
     }
     c.lastDrop2=F.drop;
     c.plOpen=(c.plOpen||0)+(tgt-(c.plOpen||0))*(1-Math.exp(-ed*rate));
     if(pl&&pl.done&&c.plOpen<.004){c.plQ.shift();c.plOpen=0;c.plLast=c.age||0;pl=null;}
     c.pl=pl||null;
     c.plIn=pl?c.plOpen*Math.max(0,Math.min(1,(Math.min(sNow-pl.sIn,pl.sOut-sNow)+4)/12)):0;}
    // how vast the space around the explorer is (in its own size): from the naves (0) to the colossal halls (1)
    const vs=Math.max(Math.max(0,Math.min(1,(elfDE(fr.p)/fr.sig-.45)/2.2)),.6*(c.plIn||0));c.vastS+=(vs-c.vastS)*(1-Math.exp(-ed*.8));
    const camRaw=elfTourPull(c,fr,zm,ed);
    // v11: a critically damped spring on the camera position rounds the corners of the route (no kinks); it resets
    // at a dive hop (the world is re-expressed 3x bigger) or any jump larger than the explorer's own size
    if(!c.camS||Math.hypot(camRaw[0]-c.camS[0],camRaw[1]-c.camS[1],camRaw[2]-c.camS[2])>fr.sig*9){c.camS=camRaw.slice();c.camV=[0,0,0];}
    {const w=(13-5*calm)*(.5+.5*Math.min(1,Math.max(0,(zm-.15)/.6))),h=Math.min(ed,.05);for(let i=0;i<3;i++){c.camV[i]+=(w*w*(camRaw[i]-c.camS[i])-2*w*c.camV[i])*h;c.camS[i]+=c.camV[i]*h;}}
    // (9 Dec) the camera never grazes the stone: wherever the spring rounds a corner or the pull-back lags, it is eased out along the
    // stone's gradient to at least 0.07 of the explorer's size (the route itself keeps 0.067)
    {const m=.07*fr.sig,e=.02*fr.sig;
     for(let it=0;it<4;it++){const d0=elfDE(c.camS);if(d0>=m)break;
       const g=[0,1,2].map(k=>{const a=c.camS.slice(),b=c.camS.slice();a[k]+=e;b[k]-=e;return elfDE(a)-elfDE(b);}),gl=Math.hypot(...g);
       if(gl<1e-9)break;c.camS=c.camS.map((x,k)=>x+g[k]/gl*(m-d0)*1.05);}
     // a thin wall the gradient cannot resolve: toward the explorer (always clear) until clear
     if(elfDE(c.camS)<m)for(const u of [.15,.3,.5,.75,1]){const q=c.camS.map((x,k)=>x+(fr.p[k]-x)*u);if(elfDE(q)>=m||u===1){c.camS=q;c.camV=c.camV.map(x=>x*.5);break;}}}
    const cam=c.camS.slice();
    // a build narrows the lens (tension), the drop throws it wide; zooming out widens it a little (never a fisheye)
    // the recursive vault throws the lens wide (the rabbit hole)
    c.diveW=(c.diveW||0)+((c.diving?1:0)-(c.diveW||0))*(1-Math.exp(-ed*1.2));
    c.fl+=(.94+.34*c.buildS-.16*c.boost-.22*c.diveW-c.fl)*(1-Math.exp(-ed*2.5));
    c.beam+=(.35+.7*F.build+.4*F.drop+.4*F.sub-c.beam)*(1-Math.exp(-ed*3));
    // (v20b) how quiet the passage is (exact exponential steps, stable at any dt): it comes up within a tenth of a second when the level falls,
    // as fast as the lamps go down, and leaves over most of a second when the music returns. The painted fill of the stone follows it, so no
    // passage is dark. The raw level stays above about .5 between the kicks of a loud passage, so the fill does not pump against the beat.
    { const lv=F.level??0,qT=1-Math.min(1,Math.max(0,(lv-.4)/.2));if(c.quiet===undefined)c.quiet=1;c.quiet+=(qT-c.quiet)*(1-Math.exp(-ed*(qT>c.quiet?8:1.5))); }
    // Release the painted fill over several frames when the lamps take over.
    const paintLevel=Math.max(0,Math.min(1,((F.level??0)-.14)/.26));
    const paintEnergy=Math.max(0,Math.min(1,((F.energy??0)-.07)/.26));
    const paint=(1-paintLevel*paintLevel*(3-2*paintLevel))*(1-paintEnergy*paintEnergy*(3-2*paintEnergy));
    c.paint=c.paint==null?paint:c.paint+(paint-c.paint)*(1-Math.exp(-ed*5));
    // zoomed out, the lens widens a little; where the stone refuses part of the pull-back the lens widens further, so every
    // step of the zoom wheel shows more of the temple (no dead zone)
    c.missS=(c.missS||0)+((c.pullMiss||0)-(c.missS||0))*(1-Math.exp(-ed*2));
    const zl=(zm<1?Math.pow(zm,.2):1)/(1+.06*c.missS);
    // (pass 25 Nov) the building's after-glow of the hits: kick, snare and hats each leave a light that dies away over a moment
    // (a quarter to a third of a second), packed above the lens in p1.w (6 bits each)
    c.kG=Math.max(F.kick||0,(c.kG||0)*Math.exp(-ed/.3));c.sG=Math.max(F.hit||0,(c.sG||0)*Math.exp(-ed/.32));c.hG=Math.max(F.hat||0,(c.hG||0)*Math.exp(-ed/.14));
    const q6=x=>Math.round(Math.max(0,Math.min(1,x))*63);
    V.p1=[...cam,Math.max(.5,Math.min(1.6,c.fl*zl))+4*(q6(c.kG)+64*q6(c.sG)+4096*q6(c.hG))];
    // the room theme: crystal grotto, elf workshop, garden of light per region of the temple, the vault while diving
    const seg=c.segs[0],tt=seg&&seg.theme!=null?seg.theme:elfRegionTheme(c,fr.p);
    if(c.thM===0&&tt!==c.thB){c.thA=c.thB;c.thB=tt;c.thM=.001;}
    if(c.thM>0){c.thM+=ed*.4;if(c.thM>=1){c.thA=c.thB;c.thM=0;}}
    const vastU=Math.max(0,Math.min(1,c.vastS+.6*(1-Math.min(zm,1)))),ks=fr.sig/9;
    // the camera basis carries the explorer's scale; its right vector (rebuilt in the shader) carries the theme,
    // the vastness of the space and the beat count
    V.m1=new Float32Array([c.thA*8+c.thB+Math.min(c.thM,.999),Math.floor(vastU*255)+.001+.998*Math.min(1,Math.max(0,c.quiet)),(V.trav%256+256)%256,...fr.u.map(x=>x*ks),...fr.f.map(x=>x*ks)]);
    elfTourResidentTick(c,fr,dt);
    const pos=c.inhabitants.map(e=>cathedralYieldResident(c,e,cam,fr));
    const fade=c.inhabitants.map(e=>e.fade),gr=c.inhabitants.map(e=>e.greet||0);
    V.p3=[...pos[0],elfTourPackFade(fade[0],fade[1],gr[0],gr[1])];V.p4=[...pos[1],elfTourPackFade(fade[2],fade[3],gr[2],gr[3])];V.p5=[...pos[2],elfTourPackFade(fade[4],fade[5],gr[4],gr[5])];
    V.m2=new Float32Array([...pos[3],...pos[4],...pos[5]]);
    // (9 Dec) the open room: its centre's x, kind and axis ride above the theme code in m1[0], its z above the vastness in m1[1], its floor of
    // nodes in p2.z above the characters, how open it is in p2.w (all whole numbers, exact in a float)
    let plY=0,plO=0;
    if(c.pl&&c.plOpen>.004){const P=c.pl,xi=Math.round(P.C[0]/9)+27,zi=Math.round(P.C[2]/9)+27;
      if(xi>=0&&xi<64&&zi>=0&&zi<64){V.m1[0]+=64*(xi+64*(P.ax+2*(P.k-3)));V.m1[1]+=256*zi;plY=Math.round((P.C[1]/9-.92)/2)+5;plO=elfTourQ(c.plOpen,255);}}
    V.p2=[c.palA*8+c.palB+Math.min(c.palM,.999),c.hue,elfTourPackChars(c)+46656*plY,Math.min(c.beam,3.99)+4*elfTourQ(c.paint,255)+1024*plO];
  }
},
