/* ECH0 (Claude; built 22 Nov 2026, rebuilt 25 Nov 2026 as a feedback machine). A neon emblem traced from the live
   waveform, and the picture fed back into itself every frame. The tunnel is the engine's window path: alpha > 0 shows
   the previous frame at T(p) (see helpers.js), hue-turned by the engine, so the past recedes ring by ring, every copy
   one step round the colour wheel. T(p) is a mix of warp fields chosen per section (zoom, star pull, vortex, ripple,
   kaleidoscope fold, liquid flow, a wandering vanishing point). Several things feed it at once: the aperture emblem,
   the live stack of rings, orbiting glyphs, a crown of spectrum spokes, snare chords, glitter on the hats.
   The live world is a stack of rings, one every factor 1.55 of radius, repeating in a cycle of four:
     0 the waveform emblem   1 a crown of spectrum bars   2 a rosette of small emblems   3 a graticule
   Two modes. With the engine's full-frame nest (FB_WIN_FULL, opt-in, see ENGINE-NOTE in the pass folder) the whole
   screen feeds back: up to three wells pull the past into themselves, and the hero emblem sits on each well. Without
   it the tunnel lives inside the aperture disc in the middle of the screen (the engine only fetches its centre).
   uP1 = (per-copy log step, per-copy twist, full: hue turn per copy / disc: engine turn to undo, window strength)
   uP2 = (star pull, star lobes, swirl, emblem rotation)       uP3 = (lobes, lobe depth, waveform amount, hats held)
   uP4 = (punch, kick ring phase, kick ring strength, orbiters + halo width packed)
   uP5 = (ripple, fold, fold count, flow)
   uM1 = 16 waveform points (3 bytes a float), well phase, (well spread, hero scale, third well), profile + 8 x full
   uM2 = hues A B C, warp phase, beat turn of the rings, first well (packed), (spokes, glitter, second well), orbit phase,
   mote drift */
const R_ECH0 = `
vec4 eV0,eV1,eV2,eV3;
vec2 e0U2(float p){float h=floor(p);return vec2(h/2047.,clamp((p-h-.0005)/.999,0.,1.))*4.-2.;}
vec3 e0U3(float f){float a=floor(f/65536.),r=f-a*65536.,b=floor(r/256.);return vec3(a,b,r-b*256.)/255.;}
vec2 e0U12(float f){float a=floor(f/4096.);return (vec2(a,f-a*4096.)/4095.-.5)*4.;}
float e0Wv(float x){ // x 0..1 along a half lobe: eased waveform (16 points, smooth compact kernel) plus the raw trace
  float t=clamp(x,0.,1.)*15.;
  vec4 d0=t-vec4(0.,1.,2.,3.),d1=d0-4.,d2=d0-8.,d3=d0-12.;
  vec4 w0=max(1.-d0*d0*.4,0.),w1=max(1.-d1*d1*.4,0.),w2=max(1.-d2*d2*.4,0.),w3=max(1.-d3*d3*.4,0.);
  w0*=w0;w1*=w1;w2*=w2;w3*=w3;
  float sm=(dot(w0,eV0)+dot(w1,eV1)+dot(w2,eV2)+dot(w3,eV3))/max(dot(w0+w1+w2+w3,vec4(1.)),1e-3);
  float xr=.002+clamp(x,0.,1.)*.74;
  float raw=(textureLod(uSpec,vec2(xr,.75),0.).r+textureLod(uSpec,vec2(xr+.004,.75),0.).r)-1.;
  return sm*uP3.z+raw*(.003+.006*uHigh);
}
float e0Prof(float t,float dp){ // t 0 = lobe tip .. 1 = valley; unit radius at the tip
  float n=uP3.x;
  float fl=1.-dp*(.5-.5*cos(PI*t));
  float st=1.-dp*1.15*pow(max(t,1e-4),.8);
  float pg=mix(1.,cos(PI/n)/cos((1.-t)*PI/n),min(dp*2.,1.));
  float cr=1.-dp*.75*smoothstep(.3,.7,t)+dp*.12*smoothstep(.12,0.,t);
  float vs=1.-dp*(.56-.44*cos(PI*t)-.14*cos(TAU*t));
  float pf=uM1[2].z-8.*step(7.5,uM1[2].z);
  vec4 w=max(1.-abs(pf-vec4(0.,1.,2.,3.)),0.);
  return dot(vec4(fl,st,pg,cr),w)+vs*max(1.-abs(pf-4.),0.);
}
vec3 e0Hue(float h,float lv){
  vec3 c=clamp(abs(fract(h+vec3(0.,2.,1.)/3.)*6.-3.)-1.,0.,1.);
  c=c*c*(3.-2.*c);
  if(h<-.5){c=pal(lv*.13);c=c*c*1.4;}
  return c;
}
float e0Line(float d,float hw,float px){return clamp((hw-abs(d))/px+.5,0.,1.);}
float e0Dot(float d,float r,float px){return clamp((r-d)/px+.5,0.,1.);}
// where the last frame is fetched so that it nests toward the well at c: zoom and twist (sg turns the twist), star
// pull, swirl, ripple, a crinkle on the hats, and the kaleidoscope fold
vec2 e0Well(vec2 p,vec2 c,float sg,float wr){
  vec2 dq=p-c;
  if(uP5.y>.003){
    float s=TAU/uP5.z,ro=wr*.25;
    float fa=atan(dq.y,dq.x+1e-6)-ro;
    fa=abs(mod(fa+.5*s,s)-.5*s)+ro;
    dq=mix(dq,length(dq)*vec2(cos(fa),sin(fa)),uP5.y);
  }
  float rq=length(dq),tq=atan(dq.y,dq.x+1e-6),lq=log(max(rq,.01));
  float lr=uP1.x*max(1.+uP2.x*cos(uP2.y*(tq-wr*.5))+uP5.x*sin(lq*7.-wr*5.)
    +uP3.w*.35*sin(lq*26.+tq*floor(uP3.x)*2.-wr*9.),.3);   // the hats crinkle the newest copies
  float tw=sg*uP1.y*(1.+uP2.z*clamp(.1/max(rq,.02),0.,3.));
  return c+rot(tw)*dq*exp(lr)-p;
}
void realm(){
  vec3 q0=e0U3(uM1[0].x),q1=e0U3(uM1[0].y),q2=e0U3(uM1[0].z),q3=e0U3(uM1[1].x),q4=e0U3(uM1[1].y),q5=e0U3(uM1[1].z);
  eV0=(vec4(q0,q1.x)-.5)*3.2;eV1=(vec4(q1.yz,q2.xy)-.5)*3.2;eV2=(vec4(q2.z,q3)-.5)*3.2;eV3=(vec4(q4,q5.x)-.5)*3.2;
  float wr=uM2[1].x;
  float full=step(7.5,uM1[2].z);
  vec2 p=scr();

  // ---- the wells: up to three points the past is pulled into (one, in the disc mode), and the hero emblem on each
  vec3 wa=e0U3(uM1[2].y),sg3=e0U3(uM2[2].x);
  float wsp=wa.x*.6,hS=wa.y,s1=sg3.z,s2=wa.z,wph=uM1[2].x;
  vec2 c0=e0U12(uM2[1].z);
  vec2 w0=c0+wsp*vec2(cos(wph),sin(wph));
  float a1=wph+2.0944+1.0472*(1.-s2);
  vec2 w1=c0+wsp*vec2(cos(a1),sin(a1)),w2=c0+wsp*vec2(cos(wph+4.18879),sin(wph+4.18879));
  float d0=length(p-w0),d1=length(p-w1),d2=length(p-w2);
  // the hero belongs to the nearest live well (in the disc mode it stays in the middle of the screen)
  vec2 hc=w0;float hs=1.;
  if(s1>.03&&d1<d0&&(s2<.03||d1<d2)){hc=w1;hs=s1;}
  if(s2>.03&&d2<d0&&d2<d1){hc=w2;hs=s2;}
  hc*=full;hs=mix(1.,hs,full);
  vec2 ph=p-hc;
  float r=length(ph);
  float th=atan(ph.y,ph.x+1e-6);

  // ---- the tunnel map T(p), in screen units: where the previous frame is fetched for this pixel
  vec2 Ti=e0Well(p,w0,1.,wr);
  float zcore=smoothstep(.008,.035,d0);
  if(s1>.001){
    vec2 D1=e0Well(p,w1,-1.,wr+1.7),D2=e0Well(p,w2,1.,wr+3.1);
    float k0=1./(d0*d0+.012),k1=s1/(d1*d1+.012),k2=s2/(d2*d2+.012);
    Ti=(Ti*k0+D1*k1+D2*k2)/(k0+k1+k2);
    zcore*=mix(1.,smoothstep(.008,.035,d1),s1)*mix(1.,smoothstep(.008,.035,d2),s2);
  }
  Ti+=p;
  if(uP5.w>.003){                        // liquid: a smooth swirling current (divergence-free, so lines bend, not smear)
    vec2 fq=Ti*5.+vec2(wr*.7,-wr*.5);
    vec2 sq=sin(fq),cq=cos(fq);
    vec2 fq2=rot(.9)*Ti*8.5-vec2(wr*1.1,wr*.6);
    vec2 sq2=sin(fq2),cq2=cos(fq2);
    vec2 v=vec2(sq.x*cq.y,-cq.x*sq.y)+.5*(rot(-.9)*vec2(sq2.x*cq2.y,-cq2.x*sq2.y));
    Ti+=uP5.w*.002*smoothstep(.02,.2,d0)*v;
  }
  // fetch most of the way to the nearest texel centre of the last frame: a plain bilinear fetch blurs a little every
  // generation and the deep echoes went soft; snapped, they stay crisp lines
  vec2 asp=vec2(uRes.x/uRes.y,1.);
  vec2 tx=(Ti/asp+.5)*uRes-.5;
  Ti=mix(Ti,((floor(tx+.5)+.5)/uRes-.5)*asp,.8);
  // the hero emblem (screen units): in the disc mode it is also the aperture, the seam between the two maps, drawn
  // live on top so the seam always lies under its line; it grows a little as the camera comes in
  float n0=uP3.x,RA=.385*clamp(pow(uZoom/.6,.3),.68,1.12)*(1.+.45*uP4.x)*hS*hs,eA=1.5/uRes.y/max(r,.05);
  float an=fract((th-uP2.w)*n0/TAU),aa=fract((th+eA-uP2.w)*n0/TAU),ab=fract((th-eA-uP2.w)*n0/TAU);
  float at0=1.-abs(2.*an-1.),at1=1.-abs(2.*aa-1.),at2=1.-abs(2.*ab-1.);
  float dpA=uP3.y*.7*(1.+.5*uMid);   // the mids deepen the lobes
  float aw0=e0Wv(at0);
  float pA0=e0Prof(at0,dpA);
  float ac=min(RA*(pA0+.55*aw0),.44);
  float ac1=min(RA*(e0Prof(at1,dpA)+.55*e0Wv(at1)),.44),ac2=min(RA*(e0Prof(at2,dpA)+.55*e0Wv(at2)),.44);
  float JA=inversesqrt(1.+pow((ac1-ac2)/(2.*eA*max(r,.05)),2.));
  float dA=(r-ac)*JA;
  float useO=step(0.,dA);
  float zone;
  if(full>.5){
    // the whole screen nests (the engine fetches T anywhere; beyond the edge it reads black, the live world refills it)
    // deep echoes round the wells; further out the world keeps short trails, so it stays a crisp near layer
    float dm=min(d0,min(mix(9.,d1,step(.03,s1)),mix(9.,d2,step(.03,s2))));
    float sgw=.62*hS;
    zone=zcore*mix(.55+.25*uBass,1.,exp(-dm*dm/(sgw*sgw)));   // the bass carries the echo out over the frame
    fragWin=vec4(Ti,2.+uP1.z,1.);
  }else{
    // disc mode: the engine only fetches inside its central square (radius about .47), so the tunnel lives inside the
    // aperture. Outside it a halo shows the tunnel turned inside out across the line (circle inversion): 1:1 and sharp
    // next to it, fading before the magnification grows; the rest of the frame is crisp live drawing
    float sI=min(ac*ac/max(r*r,1e-4),1.);
    vec2 To=rot(-.5*uP1.y)*p*sI;
    float zO=(.5+.12*smoothstep(.2,.6,uZoom))*smoothstep(ac*(1.08+.16*(e0U2(uP4.w).y*.25+.5)),ac*1.01,r);
    zone=mix(smoothstep(ac+.014,ac+.004,length(Ti))*step(length(Ti),.47)*zcore,zO,useO);
    vec2 T=mix(Ti,To,useO);
    fragWin=vec4(rot(-uP1.z)*T+.5,0.,0.);  // = wl*.5+.5 with wl = 2 rot(-ea) T, so the engine fetches exactly T
  }

  // ---- the live stack, in scene units
  vec2 P=p/uZoom;
  float px=1./(uRes.y*uZoom);
  float rho=max(length(P),1e-4);
  float a=atan(P.y,P.x+1e-6);
  const float R0=.6,LQ=.438255; // log(1.55)
  float L=log(rho/R0)/LQ;
  float j=clamp(floor(L+.5),-6.,8.);
  float Rj=R0*exp(j*LQ);
  float s4=mod(j+40.,4.);
  float out1=step(.5,s4);
  float sty=s4-1.;
  float mult=1.+max(floor(j/4.),0.);
  float n=uP3.x;
  float sgn=mod(j+20.,2.)*2.-1.;
  float ang=a-uP2.w*(1.-out1)-uM2[1].y*sgn*out1/(1.+.5*abs(j))+.5*PI/n*mod(j+20.,2.);
  float u=fract(ang*n/TAU);
  float t=1.-abs(2.*u-1.);
  float front=1.-.6*smoothstep(.5,.4,Rj*1.55*uZoom);
  float shrink=smoothstep(.025,.07,Rj*uZoom); // rings smaller than this are left to the tunnel's own copies
  float kick=uKick,hi=max(uHigh*.85,uP3.w),punch=uP4.x;   // uP3.w: the hats, held a little longer
  float hh=max(hi,max(uO2.z,uO2.w));

  vec3 col=vec3(0.);float cov=0.;
  // inside the aperture everything drawn is copied down the tunnel: there the live world keeps to fine line work
  // (filled dots and thick lines would pile up into blobs), outside it may be bold
  float dK=mix(.5,1.,useO),wC=mix(2.2,7.,useO)*px;
  vec3 cA=e0Hue(uM2[0].x+.05*j,j),cB=e0Hue(uM2[0].y-.04*j,j+3.),cC=e0Hue(uM2[0].z+.03*j,j+6.);
  float wamp=(1.-out1)*(.3+.25*front);
  float dp=uP3.y*(1.-.45*out1)*(1.+.35*uMid);
  float eps=px/rho*1.5;
  float ua=fract((ang+eps)*n/TAU),ub=fract((ang-eps)*n/TAU);
  float ta=1.-abs(2.*ua-1.),tb=1.-abs(2.*ub-1.);
  float sc=Rj*(1.+punch*(1.-.35*out1));
  float Rc=sc*(e0Prof(t,dp)+wamp*e0Wv(t));
  float Ra=sc*(e0Prof(ta,dp)+wamp*e0Wv(ta)),Rb=sc*(e0Prof(tb,dp)+wamp*e0Wv(tb));
  float slope=(Ra-Rb)/(2.*eps*rho);
  float J=inversesqrt(1.+slope*slope);
  float d=(rho-Rc)*J;
  float arc=Rj*TAU/n;
  if(out1<.5){
    float hw=clamp(Rj*.0045,.85*px,wC)*(1.+.7*kick);
    float ln=e0Line(d,hw,px);
    vec3 lc=mix(cA,cB,smoothstep(-.5,.7,e0Wv(t)/max(uP3.z,.05)))*(1.7+1.4*kick);
    col+=lc*ln*front;cov=max(cov,ln);
    float s1=e0Line(d+Rj*(.035+.015*punch),max(.75*px,Rj*.0028),px),s2=e0Line(d+Rj*(.07+.03*punch),max(.75*px,Rj*.0022),px);
    col+=(cB*1.3*s1+mix(cA,cB,.5)*1.0*s2)*front;cov=max(cov,max(s1,s2));
    // pearls gliding along the line, each lobe carrying three
    float NP=3.*n*mult,pc=Rj*TAU/NP;
    float pu=fract(ang*NP/TAU+wr*.4*sgn)-.5;
    float pr=e0Dot(length(vec2(pu*pc*J,d)),max(1.1*px,Rj*(.008+.006*hh)*dK),px)*step(6.*px,pc);
    col+=mix(cC,vec3(1.),.35)*(1.6+1.4*hh)*pr*front;cov=max(cov,pr);
  }
  if(out1>.5&&sty<.5){
    float ln=e0Line(d,max(.75*px,Rj*.0025),px);
    col+=cB*1.4*ln;cov=max(cov,ln);
    float NBR=14.*mult;
    float bx=t*NBR,bi=floor(bx),bf=fract(bx)-.5;
    float sv=spec(.03+(bi+.5)/NBR*.85);
    float bh=min(Rj*(.02+.24*sv*sv*(.5+1.4*uMid)+.05*uMid),Rj*.19);
    float along=d-Rj*.025;
    float slot=arc*.5/NBR;
    float bar=e0Line(bf*slot*J,max(slot*.2*dK,.5*px),px)*clamp(along/px+.5,0.,1.)*clamp((bh-along)/px+.5,0.,1.);
    vec3 bc=mix(cB,cA,smoothstep(0.,1.,along/max(Rj*.2,1e-4)))*(1.2+1.4*sv);
    col+=bc*bar;cov=max(cov,bar);
    float cap=e0Line(bf*slot*J,max(slot*.2,.5*px),px)*e0Line(along-bh-Rj*.012,max(.6*px,Rj*.003),px);
    col+=mix(cC,vec3(1.),.2)*1.6*cap;cov=max(cov,cap);
    float in2=e0Line(d+Rj*.03,max(.65*px,Rj*.0015),px)*step(.5,fract(bx*.5+.25));
    col+=cA*.9*in2;cov=max(cov,in2);
  }
  if(out1>.5&&sty>.5&&sty<1.5){
    float N=3.*n*mult;
    float ca=ang*N/TAU,ci=floor(ca);
    float cang=(ci+.5)*TAU/N;
    vec2 q=vec2(cos(ang),sin(ang))*rho-vec2(cos(cang),sin(cang))*Rj;
    float sr=Rj*sin(PI/N)*.78*(1.+.25*punch+.12*kick);
    float qr=length(q),qa=atan(q.y,q.x+1e-6)+uM2[1].y*2.*sgn+ci;
    float qt=1.-abs(2.*fract(qa*n/TAU)-1.);
    float gr=sr*(e0Prof(qt,uP3.y*.8)+.6*e0Wv(qt));
    float g1=e0Line((qr-gr)*.7,clamp(sr*.02,.7*px,wC),px);
    float g2=e0Line(qr-sr*.38,max(.75*px,sr*.018),px);
    vec3 gc=mix(cA,cB,mod(ci,2.));
    g2*=dK;
    col+=gc*1.6*g1+mix(gc,cB,.6)*1.2*g2;cov=max(cov,max(g1,g2));
    float MB=4.*n,mb=fract(qa*MB/TAU)-.5,mbi=floor(fract(qa/TAU)*MB);
    float msv=spec(.05+fract(mbi/MB*2.)*.8);
    float mh=sr*(.04+.32*msv*(.5+1.2*uMid));
    float mal=qr-sr*.42;
    float mbar=e0Line(mb*TAU/MB*qr,max(.6*px,sr*.03),px)*clamp(mal/px+.5,0.,1.)*clamp((mh-mal)/px+.5,0.,1.);
    mbar*=dK*dK;
    col+=mix(gc,cB,.5)*(1.1+1.2*msv)*mbar;cov=max(cov,mbar);
#if HD>=1
    float sk=e0Line((1.-qt)*PI/n*qr,max(.6*px,sr*.012),px)*step(sr*.38,qr)*step(qr,gr);
    col+=mix(gc,cA,.5)*.9*sk;cov=max(cov,sk);
#endif
    float bead=e0Dot(qr,sr*(.05+.05*hi)*dK,px);
    col+=mix(cC,vec3(1.),.25)*(1.2+1.6*hi)*bead;cov=max(cov,bead);
  }
  if(out1>.5&&sty>1.5){
    float o1=e0Line(d-Rj*.03,max(.75*px,Rj*.002),px),o2=e0Line(d+Rj*.03,max(.75*px,Rj*.002),px);
    col+=cA*1.3*o1+cB*1.3*o2;cov=max(cov,max(o1,o2));
    float NT=24.*mult;
    float tf=fract(t*NT)-.5;
    float tick=e0Line(tf*arc*.5/NT*J,max(.65*px,Rj*.0018),px)*step(abs(d),Rj*.03);
    col+=mix(cA,cB,.5)*(1.+1.5*hi+2.*uP3.w)*tick;cov=max(cov,tick);
#if HD>=1
    float st2=e0Line((fract(t*NT*4.)-.5)*arc*.125/NT*J,max(.5*px,Rj*.001),px)*step(abs(d-Rj*.045),Rj*.012);
    col+=cA*.8*st2;cov=max(cov,st2);
#endif
    // at every lobe tip a turning four-point star in a ring (a compass rose)
    vec2 tq=rot(uM2[1].y*2.*sgn)*vec2(t*arc*.5,d);
    vec2 aq=abs(tq);
    float nr=Rj*(.03+.012*kick)*dK;
    float star=clamp((nr*.3-min(aq.x*.306+aq.y*.952,aq.y*.306+aq.x*.952))/px+.5,0.,1.);
    float ring=e0Line(length(tq)-nr,max(.7*px,Rj*.002),px);
    col+=cC*2.*star+cB*1.4*ring;cov=max(cov,max(star,ring));
  }
  // every ring: the kick stamps a bright outline just outside it (it then travels down the tunnel); the highs and hats
  // light a row of sparks along it; the kick ring born on the emblem runs out through the stack (log radius)
  float kst=e0Line(d-Rj*(.06+.07*kick),max(.9*px,Rj*(.002+.006*kick)),px)*smoothstep(.04,.3,kick);
  col+=mix(cB,cA,.3)*3.*kick*kst;cov=max(cov,kst);
  float kd=L-uP4.y*7.5;
  float kwv=e0Line(d-Rj*.1,max(.9*px,Rj*.006),px)*uP4.z*exp(-kd*kd*1.5)*(1.-.7*uP4.y);
  col+=mix(cC,vec3(1.),.3)*2.8*kwv;cov=max(cov,kwv);
  float sv=fract(t*4.*mult+.5)-.5;
  float sd=length(vec2(sv*arc*.125/mult,d+Rj*.035*(1.-out1)-Rj*.05*out1));
  float sk=e0Dot(sd,px*.7+min(Rj*.016,4.*px)*hh,px)*smoothstep(.04,.25,hh);
  sk*=1.-.6*out1;
  col+=mix(cC,vec3(1.),.25)*2.8*sk;cov=max(cov,sk);
  // between the rings: a lattice of fine spokes and a beaded circle halfway (astrolabe plate), turning with the ring
  float gap=abs(L-j);
  float M=2.*n*mult,spc=rho*TAU/M;
  float spk=e0Line((fract(ang*M/TAU+.5)-.5)*spc,max(.6*px,Rj*.0011),px)*smoothstep(.13,.2,gap)*step(5.*px,spc);
  float mid=e0Line(rho-Rj*exp(.5*LQ*sign(L-j)),max(.6*px,Rj*.0012),px)*step(.5,fract(ang*M*2./TAU));
  // and two fine circles of beads a quarter of the way to the next ring (the plate's engraving)
  float qtr=e0Line(rho-Rj*exp(.27*LQ*sign(L-j)),max(.55*px,Rj*.0009),px)*step(.7,fract(ang*M*4./TAU+.15));
  mid=max(mid,qtr*step(4.*px,spc));
  col+=(mix(cA,cB,.5)*.55*spk+cB*.8*mid)*(.55+1.3*uHigh+.9*uP3.w);cov=max(cov,max(spk,mid)*.7);  // the highs light the plate
  col*=shrink;cov*=shrink;
  // motes: the far layer. Small four-point stars in cells of log radius that drift inward into the tunnel at its own
  // pull; the hats light them
  {
    vec2 mu=vec2(L*2.5+uM2[2].z,ang*36./TAU);
    vec2 mi=floor(mu),mf=fract(mu)-.5;
    float mh=h21(vec2(mod(mi.x,512.),mod(mi.y+36.,36.)));
    vec2 mo=(vec2(fract(mh*31.7),fract(mh*57.3))-.5)*.55;
    float cell=rho*TAU/36./px;
    vec2 mq=(mf-mo)*vec2(LQ/2.5*rho,rho*TAU/36.);
    vec2 am=abs(mq);
    float mr=Rj*.0024*(1.+2.2*hh)+px*.45;
    float ms=clamp((mr-min(am.x*.306+am.y*.952,am.y*.306+am.x*.952))/px+.5,0.,1.)*step(.55,mh)*smoothstep(6.,14.,cell)*useO*smoothstep(.06,.14,gap);
    col+=mix(mix(cC,cA,step(.5,fract(mh*7.))),vec3(1.),.3)*(.45+2.2*hh)*ms;cov=max(cov,ms);
  }

  // ---- the feeders inside the aperture (screen units): what the tunnel is made of besides the rings
  float ps=1./uRes.y;
  vec3 aA=e0Hue(uM2[0].x+.5,0.),aB=e0Hue(uM2[0].y+.5,3.),aC=e0Hue(uM2[0].z+.5,6.);
  float inA=step(r,ac-.04);
  vec2 sg=sg3.xy;                      // spokes, glitter weights
  // orbiters: glyphs on two counter-turning orbits; their echoes wind into spiral arms
  float ow=min((e0U2(uP4.w).x*.25+.5)*1.4,1.);
  if(ow>.01&&inA>.5){
    float K=max(n0,3.),ro=RA*(.5+.16*uMid),oph=uM2[2].y;
    float oa=th-oph,oc=floor(oa*K/TAU+.5),cang=oc*TAU/K+oph;
    vec2 oq=ph-ro*vec2(cos(cang),sin(cang));
    float gs=.008+.006*kick+.003*uMid;
    float o1=e0Line(length(oq)-gs,max(1.1*ps,.0015),ps)+e0Dot(length(oq),max(1.5*ps,gs*.18),ps);
    float ro2=ro*.55,ph2=-oph*1.6+PI/K;
    float oa2=th-ph2,oc2=floor(oa2*K/TAU+.5),cang2=oc2*TAU/K+ph2;
    vec2 oq2=rot(oph*3.)*(ph-ro2*vec2(cos(cang2),sin(cang2)));
    float gs2=gs*.75;
    vec2 aq=abs(oq2);
    float o2=e0Line(max(aq.x,aq.y)-gs2,max(1.*ps,.0013),ps);
    col+=(mix(aA,aC,mod(oc+40.,2.))*1.8*min(o1,1.)+aB*1.6*o2)*ow;cov=max(cov,max(min(o1,1.),o2)*ow);
  }
  // spokes: a crown of spectrum bars round the middle of the tunnel; its copies stack into a spectrum tunnel
  if(sg.x>.02&&inA>.5){
    float NB=4.*n0,bx=fract((th-uP2.w*.5)*NB/TAU+.5)-.5,bi=floor((th-uP2.w*.5)*NB/TAU+.5);
    float sv2=spec(.04+fract(abs(bi)/NB*2.)*.8);
    float r0=RA*.26,bh=RA*(.03+.2*sv2*sv2*(.5+uMid));
    float bar=e0Line(bx*TAU/NB*r,max(.9*ps,r0*TAU/NB*.16),ps)*clamp((r-r0)/ps+.5,0.,1.)*clamp((r0+bh-r)/ps+.5,0.,1.);
    float w=min(sg.x*1.3,1.);
    col+=mix(aB,aC,smoothstep(r0,r0+RA*.2,r))*(1.2+1.2*sv2)*bar*w;cov=max(cov,bar*w);
  }
  // snare: a crossfire of chords between the lobe tips flashes; its copies recede as a stack of stars
  if(uHit>.03&&inA>.5){
    float hA=PI/n0,sec=mod(th-uP2.w,2.*hA);
    float rt=RA*.92;
    float c1=abs(r*cos(sec-hA)-rt*cos(hA)),c2=min(abs(r*cos(sec)-rt*cos(2.*hA)),abs(r*cos(sec-2.*hA)-rt*cos(2.*hA)));
    float ch=max(e0Line(c1,max(.9*ps,.0012),ps),e0Line(c2,max(.9*ps,.001),ps)*.8)*smoothstep(.03,.3,uHit);
    col+=mix(aC,vec3(1.),.2)*2.2*uHit*ch;cov=max(cov,ch);
  }
  // snare burst: rays shoot out from the emblem's lobe tips across the frame as the snare fades (the kick's ring is
  // round and runs through the rings; the snare's burst is straight and runs through everything); the tunnel copies
  // its streaks
  if(uHit>.03){
    float NR=2.*n0,ra=fract((th-uP2.w)*NR/TAU+.5)-.5;
    float reach=ac+(1.25-uHit)*.95;
    float ray=e0Line(ra*TAU/NR*r,max(1.1*ps,.0016),ps)*smoothstep(ac,ac+.03,r)*clamp((reach-r)/.04,0.,1.)*smoothstep(.03,.25,uHit);
    col+=mix(aC,aB,.5)*2.4*uHit*ray;cov=max(cov,ray);
  }
  // glitter: sparks on the hats, at places that change on every sixteenth; each leaves a dotted spiral
  if(sg.y>.02&&hh>.05&&max(inA,full)>.5){   // in the full mode the sparkle covers the whole frame
    vec2 gq=p*22.;
    vec2 gi=floor(gq),gf=fract(gq)-.5;
    float hsh=h21(gi+floor(uTime*8.)*vec2(7.13,3.71));
    vec2 go=(vec2(hsh,fract(hsh*53.7))-.5)*.5;
    float gd=length(gf-go)/22.;
    float on=step(1.-(.2-.1*full)*sg.y*hh,fract(hsh*91.3));
    float sp=e0Dot(gd,.0014+.0024*hh,ps)*on*smoothstep(.05,.3,hh);
    col+=mix(aC,vec3(1.),.4)*2.6*sp;cov=max(cov,sp);
  }

  // ---- the aperture emblem itself (screen units): a bright line, two strands inside it, the kick stamp outside
  {
    float l0=e0Line(dA,max(1.3*ps,.0033*(1.+1.2*kick)),ps);
    float l1=e0Line(dA+.016,max(.85*ps,.0017),ps),l2=e0Line(dA+.032,max(.85*ps,.0014),ps);
    float lk=e0Line(dA-.022-.03*kick,max(.9*ps,.002+.004*kick),ps)*smoothstep(.04,.3,kick);
    float sv2=fract(at0*6.+.5)-.5;
    float sk2=e0Dot(length(vec2(sv2*TAU*ac/(n0*12.),dA-.009)),ps*.8+.006*hh,ps)*smoothstep(.04,.25,hh);
    vec3 la=mix(aA,aB,smoothstep(-.5,.7,aw0/max(uP3.z,.05)))*(1.9+1.5*kick);
    float m0=max(max(l0,l1),max(max(l2,lk),sk2));
    col=mix(col,vec3(0.),m0*.85);
    col+=la*l0+aB*1.4*l1+mix(aA,aB,.5)*1.1*l2+mix(aB,aA,.3)*3.*kick*lk+mix(aC,vec3(1.),.25)*2.8*sk2;
    cov=max(cov,m0);
#if HD>=1
    // Native and up: an overtone strand, the waveform run backwards, weaving across the line; the tunnel braids it
    float acH=min(RA*(pA0+.55*e0Wv(1.-at0)),.44);
    float lH=e0Line((r-acH)*JA,max(.9*ps,.0013),ps)*(1.-l0);
    col+=mix(aC,aB,.4)*1.5*lH;cov=max(cov,lH);
#endif
  }
  float alpha=zone*(1.-min(cov,1.))*uP1.w;
  fragColor=vec4(col,alpha);
}`;
