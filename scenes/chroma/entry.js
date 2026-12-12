  {
  key:'chroma',name:'SUC1NT',src:R_CHROMA,cost:0.95,phoneCost:3.2,cont:[],description:'a garden of succulents (rosettes, living stones, string of pearls, euphorbia, paddle plants, cacti) with moths flying through: flowing beds, golden-angle gardens, rings, a nursery of glazed pots and a display garden of kerbed beds round a mother plant, opening, punching and sparkling with the music',evolves:true,
  fb:{zoom:0,rot:0,decay:.12,warp:0,echo:.02,droste:0,win:0,key:.05},syms:[0,0,0,0,8,6,12,16,8,6],kalZoom:.6,
  auto:{kal:[0,8,6,12,16,5],kalCycle:true,kalZoom:.6,transitions:['kaleido','portal','vortex'],kind:'flat',notes:'v20 rebuild'},
  init:(s)=>{
    const r=chromaRng(fract(Math.sin(s[0]*12.9898+s[1]*78.233+s[2]*37.719+s[3]*11.13)*43758.5453));
    return { rnd:r, A:chromaForm(r,null), B:null, w:0, wst:0, st:0, stT:0, stv:0, pour:0, kqv:0, kq:0, bu:0, sa:s[2]*6.28, waves:[9,9,9,9], sn:[9,9], K:0, shot:0, wgap:9, bars:0, turn:-1, wb:1, gl:0, hatP:0, hiS:0, hiE:0, stalk:0, flower:0, flowerFor:0, bandz:new Float32Array(9) };
  },
  frame(V,F,dt){
    const c=V.c, bpm=F.bpm>0?F.bpm:120, bps=bpm/60, L=typeof BANDS!=='undefined'?BANDS.lv:null;
    const db=dt*bps, kdose=(0.4+0.6*S.dose);
    for(let i=0;i<4;i++)c.waves[i]+=dt;
    // Give the alternating tips and painted rims time to catch the snare.
    for(let i=0;i<2;i++)c.sn[i]+=.76*dt;
    c.wgap=(c.wgap||9)+dt; if(F.onKick&&F.kick>.45&&c.wgap>(F.build>.5?.45:.85)){ c.wgap=0; const v=Math.max(...c.waves)>0.5?c.waves.indexOf(Math.max(...c.waves)):0; c.K=(c.K+1)%12; c.waves[v]=-0.001; } if(F.onKick){ c.kqv+=9*Math.min(1.2,.5+F.kick)*S.dose; c.stT+=Math.min(1,0.61+(L?Math.max(L[0],L[1]):F.bass)*0.8)*kdose; }
    if(F.onHit){ const v=c.sn[0]>c.sn[1]?0:1; c.sn[v]=-0.001; }
    { const ht=F.hat||0; if(F.onHat||(ht>0.45&&ht>c.hatP+0.2)) c.gl+=0.23; c.hatP=ht; const hi=L?Math.max(L[6],L[7]):(F.high||0), O=typeof BANDS!=='undefined'?BANDS.on:null; c.gl=(c.gl+dt*(0.1+1.5*hi)*S.speed)%64;
      const glow=c.hatGlow||0,shine=Math.min(1,1.18*ht); c.hatGlow=ease(glow,shine,dt,shine>glow?.04:.22);
      c.hiS=ease(c.hiS,hi,dt,1.5); const tg=clamp(Math.max(O?2*Math.max(O[6],O[7]):0,(hi-c.hiS)*3,0.68*ht)+0.23*hi,0,1)*Math.min(S.dose,1.5); c.hiE=ease(c.hiE,tg,dt,tg>c.hiE?.02:.32); }
    chromaSpr(c,'kq',0,2*Math.PI*2.4,dt); c.kq=clamp(c.kq,-1.2,1.2);
    { const sb=L?Math.max(L[0],L[1]):Math.max(F.sub,F.bass); c.stT+=db*1.1*sb*sb*Math.min(S.dose,1.5); }   // the bass pours the rows; kicks add whole steps on top
    chromaSpr(c,'st',c.stT,12,dt);
    if(c.st>8192&&c.stT>8192){c.st-=8192;c.stT-=8192;}
    const sub=L?Math.max(L[0],L[1]):F.sub, mid=L?0.5*(L[2]+L[3]):F.mid;
    // Keep the lower notes visible between peaks, with the same maximum opening.
    const bassOpen=sub*(.52+.48*sub)*S.dose;
    c.bu=ease(c.bu,bassOpen,dt,bassOpen>c.bu?.06:.24);
    c.pour=(c.pour+dt*(0.06+1.5*mid*mid)*S.speed)%(2*Math.PI);   // (Dec 9) the mids turn the plants faster
    c.sa=(c.sa+dt*(.2+1.7*mid)*S.speed)%(2*Math.PI);
    { const tw=dt*(.014+.05*mid)*S.speed; c.A.ang=(c.A.ang+tw)%(2*Math.PI); if(c.B)c.B.ang=(c.B.ang+tw)%(2*Math.PI); }   // the whole garden turns slowly under the camera, faster with the mids
    if(c.turn>=0){c.turn+=dt; if(c.turn>1.6){c.A.pal=c.A.palB;c.A.palB=chromaMate(c.A.pal,c.rnd);c.turn=-1;}}
    c.lastF=(c.lastF||0)+dt;
    const arrive=(F.onImpact&&(F.impactStrength||0)>.45)||(F.onSection&&c.lastF>12);
    if(F.onDrop||F.drop>.85&&(c.pd||0)<.5||(arrive&&c.lastF>6&&!c.B)){ if(c.B)c.A=c.B; c.B=chromaForm(c.rnd,c.A); c.w=0; c.wb=F.onImpact?1.25:1.8; c.wst=Math.floor(c.rnd()*3); c.bars=0; c.lastF=0; if(F.onDrop||F.onImpact)c.flowerFor=2.5;
      const v=c.waves.indexOf(Math.max(...c.waves)); c.waves[v]=-0.001; }
    c.pd=F.drop;
    if(F.onBar||F.onSceneBar){ c.bars++;
      if(!c.B&&c.bars%8===0){ if(c.bars%16===0&&c.rnd()<.55){ c.B=chromaForm(c.rnd,c.A); c.w=0; c.wb=2.5; c.wst=Math.floor(c.rnd()*3);} else if(c.turn<0) c.turn=0; }
    }
    if(c.B){ c.w+=db/c.wb; if(c.w>=1){c.A=c.B;c.B=null;c.w=0;} }
    c.shot=ease(c.shot,mid*(1.28-.28*mid),dt,.08);
    V.p1=[c.waves[0],c.waves[1],c.waves[2],c.waves[3]];
    V.p2=[c.st,c.pour,c.K,c.B?Math.max(c.w,1e-4):0];
    c.vz=ease(c.vz||0,Math.max(F.build||0,.85*(F.tensionS??F.tension??0))*(.5+.5*Math.min(S.dose,1)),dt,(F.onDrop||F.onImpact)?.05:.5); if((F.impact||0)>.3)c.vz*=Math.exp(-dt*6); if(F.drop>.5)c.vz*=Math.exp(-dt*9);
    // A kick flexes the cups before its wave reaches the tips. The snare
    // briefly turns the light across the leaves and the ceramic glaze.
    const flex=.74*Math.max(c.kq,0)*(1-Math.min(1,c.bu));
    const rake=(F.hitS??F.hit??0)*Math.min(1,S.dose);
    c.rake=ease(c.rake||0,rake,dt,rake>(c.rake||0)?.065+.04*(F.smooth??.75):.23);
    V.p3=[c.kq,c.bu+flex,c.sa+.55*c.rake+.19*c.shot,c.vz];
    { const hm=L?Math.max(L[4],L[5]):F.high; c.hm=ease(c.hm||0,hm*Math.min(S.dose,1.5),dt,hm>(c.hm||0)?.04:.18); }
    V.p4=[c.sn[0],c.sn[1],c.shot,c.hm];
    c.flowerFor=Math.max(c.flowerFor-dt,0);
    const open=clamp(c.flowerFor/.65,0,1);
    c.flower=ease(c.flower,open,dt,open>c.flower?.18:.46);
    const rise=Math.min(1,Math.max(1.55*(F.build||0),.73*(F.tension||0),.98*open));
    c.stalk=ease(c.stalk,rise,dt,rise>c.stalk?.35:.62);
    V.p5=[c.turn,c.stalk,c.flower,c.gl];
    const m=new Float32Array(9); chromaPack(c.A,m,0); chromaPack(c.B||c.A,m,4); m[8]=c.hatGlow; V.m1=m;
    for(let k=0;k<8;k++){ const v=L?L[k]:(k<2?F.bass:k<5?F.mid:F.high); c.bandz[k]=ease(c.bandz[k],v,dt,v>c.bandz[k]?.07:.25); } c.bandz[8]=c.hiE; V.m2=new Float32Array(c.bandz);
  }
  },
