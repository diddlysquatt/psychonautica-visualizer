  {
  key:'sol',name:'SOL 70',src:R_SOL,cost:1.25,phoneCost:1.3,cont:[],description:'superflat flower power',
  auto:{kal:[0,6,8,0,12,5,16],kalCycle:false,kalZoom:.75,tier:1,kind:'flat',bars:48,transitions:['shatter','melt','kaleido'],fx:{chroma:.25,bloom:.74},
    notes:'v12: folds re-rendered on 3 seeds (5 added: full flower star). v11: unfolded is the hero view (the realm runs its own hoop / flower-wave / fan transitions and card stunts); 6/8/12 make flower mandalas, 16 a fine rosette; 2/3/5 crop the big front flowers'},
  fb:{zoom:0,rot:0,decay:.1,warp:0,echo:0,droste:0,win:0,key:.08,live:.05},syms:[0,0,0,6,6,8,8,12,16,4],kalZoom:.75,
  init:s=>{
    const s0=s&&Number.isFinite(s[0])?s[0]:.23,s1=s&&Number.isFinite(s[1])?s[1]:.41,s2=s&&Number.isFinite(s[2])?s[2]:.67,s3=s&&Number.isFinite(s[3])?s[3]:.19;
    const r=solRng(s0*.731+s1*.193+s2*.057+s3*.011);
    const A=solComp(r,Math.floor(Math.abs(s1)*8)%8,0),pid=Math.floor(Math.abs(s2)*solPals.length)%solPals.length;
    return {r,A,B:A,wipe:2,wipeSpd:1,bars:0,pd:0,k:0,sn:0,build:0,brk:0,df:0,csN:0,ramp:-1,blT:9,ev:0,evS:0,evD:8,evQ:0,unf:-1,
      mo:[0,0,0,0],wm:0,wmL:-1,wd:0,wT0:0,wt:0,wB:8,wpr:0,trv:0,syl:0,sylH:0,sylB:0,act:0,actH:0,pv:0,ph:0,pvT:0,phT:0,
      bs:0,mS:0,kS:0,ha:0,ai:0,hpA:0,dAmS:0,sr:.95,sA:0,pid,pal:solPals[pid].map(c=>c.slice()),palT:1};
  },
  frame(V,F,dt){
    const c=V.c,d=Number.isFinite(dt)?Math.max(0,Math.min(dt,.1)):0;
    const trav=Number.isFinite(V.trav)?V.trav:0,mt=Number.isFinite(V.mt)?V.mt:0;
    c.trv=trav;
    // rare giant smiley face: per visit (engine realm time, which reseeds do not reset) and across visits (SOL clock)
    const G=solGF,Dg=typeof D!=='undefined'?D:null,cur=!Dg||V===Dg.cur;
    if(cur){G.clock+=d;const rt=Dg&&Number.isFinite(Dg.realmTime)?Dg.realmTime:G.clock;if(rt<G.rt-.5){G.done=false;G.thr=170+100*c.r();}G.rt=rt;}
    const ex=(x,t,k)=>x+(t-x)*(1-Math.exp(-d*k)),sm=(a,b,x)=>{const t=Math.min(1,Math.max(0,(x-a)/(b-a)));return t*t*(3-2*t);};
    const pk=x=>Math.max(0,Math.min(.999,Number.isFinite(x)?x:0));
    const ms=Math.min(1,Math.max(0,(typeof S!=='undefined'&&S&&S.motionSmooth!=null)?S.motionSmooth:(F&&F.smooth!=null?F.smooth:.75))),slow=1-.4*ms;
    const fKick=Math.min(1,Math.max(0,F&&(F.kickS!=null?F.kickS:F.kick)||0));
    const fKickRaw=Math.min(1,Math.max(0,(F&&F.kick)||0));
    const fBuild=Math.min(1,Math.max(0,(F&&F.build)||0));
    const fBrk=Math.min(1,Math.max(0,(F&&F.breakdown)||0));
    const fDrop=Math.min(1,Math.max(0,(F&&F.drop)||0));
    const fHat=Math.min(1,Math.max(0,(F&&F.hat)||0));
    const bConf=(F&&F.beatConf!=null&&Number.isFinite(F.beatConf))?(.45+.55*Math.min(1,Math.max(0,F.beatConf))):1;
    // smooth kick/bass motion envelope (>=70 ms attack, >=215 ms release, scaled by Motion smoothness)
    // the kick pulse is a punch (fast attack on the raw kick, as on 22 Nov); the dances ride a smoothed copy
    const kT=Math.max(fKick,fKickRaw);c.k=ex(c.k||0,kT,kT>(c.k||0)?30:7);
    c.kS=ex(c.kS||0,fKick,(fKick>(c.kS||0)?14:4.5)*slow);
    c.build=ex(c.build||0,fBuild,2.4);c.brk=ex(c.brk||0,fBrk,1.5);
    // singing: mouths open on syllables (band onsets with the broadband hits removed) and close to a smile between
    // phrases (a phrase gate that decays ~2 s after the last syllable). Front flowers sing the lead (low-mid..presence),
    // the next layer the harmony (presence/high), the small ones the bassline, the carpet twinkles with the air.
    const hasB=typeof BANDS!=='undefined'&&BANDS&&BANDS.lv&&BANDS.on;
    const L=hasB?BANDS.lv:[0,0,0,0,0,0,0,0],O=hasB?BANDS.on:[0,0,0,0,0,0,0,0];
    let om=0;for(let i=0;i<8;i++)om+=(O[i]||0);om/=8;
    const dr=Math.max(O[0]||0,O[1]||0,Math.min(O[2]||0,O[6]||0,O[7]||0));
    const vo=Math.max(0,Math.max(O[3]||0,O[4]||0)-.9*dr-.3*om),vh=Math.max(0,(O[5]||0)-.9*dr-.3*om),vb=Math.max(0,(O[1]||0)-.8*om);
    // a syllable candidate waits ~70 ms and is dropped if a drum onset (sub/bass/high/air) follows: kicks and snares
    // light the mid bands a frame before their low/high bands
    if(dr>.45){c.pv=0;c.ph=0;}
    if(vo>.18&&!c.pvT){c.pv=vo;c.pvT=.07;}if(vh>.18&&!c.phT){c.ph=vh;c.phT=.07;}
    if(c.pvT){c.pvT=Math.max(0,c.pvT-d);if(!c.pvT&&c.pv>0){c.syl=Math.max(c.syl,.5+.5*Math.min(1,c.pv*1.6));c.act=Math.min(1.4,c.act+.4);}}
    if(c.phT){c.phT=Math.max(0,c.phT-d);if(!c.phT&&c.ph>0){c.sylH=Math.max(c.sylH,.45+.5*Math.min(1,c.ph*1.6));c.actH=Math.min(1.4,c.actH+.4);}}
    if(vb>.25)c.sylB=Math.max(c.sylB,.4+.5*Math.min(1,vb*1.5));
    const e1=Math.exp(-d*5.5);c.syl*=e1;c.sylH*=e1;c.sylB*=Math.exp(-d*7);c.act*=Math.exp(-d*1.1);c.actH*=Math.exp(-d*1.1);
    const g=sm(.15,.55,c.act),gH=sm(.15,.55,c.actH),voc=Math.max(L[3]||0,L[4]||0,L[5]||0);
    const tg=[.6*(L[7]||0),c.sylB,gH*Math.max(c.sylH,.22*(L[5]||0)),g*Math.max(c.syl,.25*voc)];
    for(let i=0;i<4;i++){const t=Math.min(1,Math.max(0,tg[i]))*(1-.5*c.brk);c.mo[i]=ex(c.mo[i]||0,t,(t>(c.mo[i]||0)?16:9)*slow);}
    // snare: a smooth wave of colour steps and sparkling starburst glints sweeps across the meadow
    if(F&&F.onHit){c.sn=1;if(c.ramp<0||c.ramp>1.35){if(c.ramp>=0)c.csN=(c.csN+1)%6;c.ramp=0;}}
    if(c.ramp>=0){c.ramp+=d*2.2;if(c.ramp>=2){c.csN=(c.csN+1)%6;c.ramp=-1;}}
    c.sn=(c.sn||0)*Math.exp(-d*5.5);
    // drops: new composition and palette, revealed by a neon ring wipe; flowers spin a full turn; kaleidoscope burst or giant face
    const drop=!!(F&&(F.onDrop||fDrop>c.pd+.4));c.pd=fDrop;
    if(drop){solNext(c,true,true);c.df=1;}
    // v21: a new section or an impact brings a new composition, at most once every four bars. v22: a new section or a strong
    // impact (0.45 and up) moves to a new place (family); a weak impact keeps the family with a new layout and palette
    else if(F&&(F.onSection||F.onImpact)&&c.wipe>=2&&c.bars-(c.nB==null?-99:c.nB)>=4)solNext(c,!!(F.onSection||(F.impactStrength||0)>=.45),false);
    // phrases: new palette/variant every 8 bars, new family every 16, a synchronised blink every 4.
    // Surprise events sweep the field; builds call the chorus; giant faces arrive on phrases and after drops.
    if(c.ev&&(trav-c.evS)/Math.max(c.evD,1)>=1)c.ev=0;
    if(!c.ev&&c.build>.55&&c.wipe>=1.6)solStartEv(c,3,trav);
    if(!c.ev&&c.evQ&&c.wipe>=1.6){solStartEv(c,c.evQ,trav);c.evQ=0;}
    if(F&&(F.onBar||F.onSceneBar)){c.bars++;
      if(!c.ev&&cur&&!G.done&&G.rt>=G.thr&&G.clock-G.last>=480&&c.wipe>=1.6&&c.bars%4===1){solStartEv(c,5,trav);G.done=true;G.last=G.clock;}
      else if(!c.ev&&c.bars%8===5&&(c.r()<.6||c.bars<8)){const P=solEvPool[c.B.fam];solStartEv(c,P[Math.floor(c.r()*P.length)],trav);}
      else if(!c.ev&&c.bars%16===10&&c.r()<.45)solStartEv(c,[8,9,10,13][Math.floor(c.r()*4)],trav);
      // v22: every phrase (8 bars) is a new place unless a section changed it in the last four bars
      if(c.bars%8===0&&c.bars-(c.nB==null?-99:c.nB)>=4)solNext(c,true,false);else if(c.unf>=0&&c.bars>=c.unf&&c.wipe>=1.6)solUnfold(c);
      if(c.bars%4===3)c.blT=0;}
    // the hoop runs on its own clock; the flower wave and the fan glide along the groove, with a time fallback when music stops
    if(c.wipe<2){if(c.wm){c.wt+=d;c.wpr=Math.min(1,Math.max(0,(trav-c.wT0)/Math.max(c.wB,1),c.wt/Math.max(c.wB*.9,.1)));c.wipe=c.wpr>=1?2:1.6*c.wpr;}
      else c.wipe=Math.min(2,c.wipe+d*c.wipeSpd);}
    if(c.wipe>=1.6)c.A=c.B;
    c.df*=Math.exp(-d*1.6);
    c.blT+=d;const bl=c.blT>=0&&c.blT<.22?Math.sin(Math.PI*c.blT/.22):0;
    // palette: ease toward the target colours (a drop snaps it under the flash)
    const P=solPals[c.pid%solPals.length];c.palT=Math.min(1,c.palT+d*.8);
    const kp=c.palT>=1?1:(1-Math.exp(-d*(1.6+6*c.df)));
    for(let i=0;i<6;i++)for(let j=0;j<3;j++)c.pal[i][j]+=(P[i][j]-c.pal[i][j])*(c.df>.5?1:kp);
    const w=Math.min(1,Math.max(0,c.wipe)),wr=c.wipe>=1.6?0:(1-(1-w)*(1-w))*1.35;
    const A=c.A,B=c.B,pl=c.pal;
    // smooth bassline envelope (>=85 ms attack, >=275 ms release, slower with Motion smoothness)
    const bt=Math.min(1,Math.max(L[0]||0,L[1]||0,F&&F.bassS!=null?F.bassS*.85:0));
    c.bs=ex(c.bs||0,bt,(bt>(c.bs||0)?11:3.6)*slow);
    // hat activity: each hat adds, a 0.45 s release keeps the sparkle field alive through a hat pattern (light only)
    c.ha=Math.max((c.ha||0)*Math.exp(-d/.45),Math.min(1,fHat*1.2),(O[6]||0)*.9,O[7]||0);
    const trWrap=((trav%3840)+3840)%3840,mtWrap=((mt%628.3185)+628.3185)%628.3185;
    V.p1=[trWrap,mtWrap,pk(c.k),2*Math.round(Math.min(1,Math.max(0,c.ha))*100)+pk(c.bs)];
    // smooth mid envelope for graceful 70s hue glides across rows and stars
    const mt2=Math.min(1,Math.max(L[2]||0,L[3]||0,F&&F.midS!=null?F.midS*.85:0));
    c.mS=ex(c.mS||0,mt2,(mt2>(c.mS||0)?11:3.6)*slow);
    // dance: a new kind every 4 bars (fades out, swaps, fades in), smoothly riding the band that suits it
    const dPick=b=>1+Math.floor(((Math.sin((b+1)*91.73+c.A.vs*417)*43758.5453%1)+1)%1*8);
    if(c.dn==null){c.dn=dPick(0);c.dN=c.dn;c.dF=0;c.dB=-1;}
    if(c.bars!==c.dB){c.dB=c.bars;if(c.bars%4===0){let n=dPick(c.bars);if(n===c.dn)n=1+n%8;c.dN=n;}}
    c.dF=ex(c.dF,c.dN===c.dn?1:0,c.dN===c.dn?2.1:4.6);if(c.dN!==c.dn&&c.dF<.03){c.dn=c.dN;c.dF=0;}
    const dk=c.dn,dEn=dk===2||dk===3?c.bs:dk===4||dk===7||dk===8?Math.max(c.kS,.35*c.bs):c.mS;
    const dAmT=Math.min(1,c.dF*(.42+.72*dEn)*(1-.68*c.brk)*bConf);
    c.dAmS=ex(c.dAmS||0,dAmT,6*slow);
    c.hpA=ex(c.hpA||0,Math.min(1,(.28+.48*c.bs)*(1-.68*c.brk)*bConf+(dk===6?.52*c.dF*bConf:0)),2.8*slow);
    // kick shockwave: one ring at a time; waits until fully dissipated (>=96%) so it is born and dies cleanly at zero
    const SR=.95;c.sr=c.sr==null?SR:c.sr;c.sr=Math.min(SR,c.sr+d*(1.75+.4*slow));
    if(F&&F.onKick&&c.sr>=.96*SR){c.sr=0;c.sA=Math.max(.42,Math.min(1,Math.max(fKick,fKickRaw*.85)));}
    const sp=Math.sin(Math.PI*c.sr/SR),sE=(c.sA||0)*sp*sp*(1-.7*c.brk);
    V.p2=[Math.round(Math.min(1,Math.max(0,c.mo[0]))*100)+pk(c.sr),Math.round(Math.min(1,Math.max(0,c.mo[1]))*100)+pk(sE),Math.round(Math.min(1,Math.max(0,c.mo[2]))*100)+pk(c.mS),Math.round(Math.min(1,Math.max(0,c.mo[3]))*100)+pk(c.sn)];
    c.dnP=[c.dn,c.dAmS];
    const at=Math.min(1,Math.max(L[7]||0,.8*(c.ha||0)));c.ai=ex(c.ai||0,at,at>(c.ai||0)?9:2.8);
    V.p3=[c.wipe>=1.6?0:Math.max(c.wm?c.wpr:wr,1e-4),2*c.dnP[0]+pk(c.build),2*Math.round(Math.min(1,Math.max(0,c.dnP[1]))*100)+pk(c.brk),2*Math.round(Math.min(1,Math.max(0,c.ai))*100)+pk(c.df)];
    V.p4=[A.fam+8*(A.kf||0),A.vs,c.ev?c.ev+pk((trav-c.evS)/Math.max(c.evD,1)):0,c.csN*4+Math.min(3.99,Math.max(c.ramp,0))];
    V.p5=[B.fam+8*(B.kf||0),B.vs,c.wm+4*c.wd,2*Math.round(Math.min(1,Math.max(0,c.hpA))*100)+pk(bl)];
    V.m1=new Float32Array([...pl[0],...pl[1],...pl[2]]);
    V.m2=new Float32Array([...pl[3],...pl[4],...pl[5]]);
  }
  },
