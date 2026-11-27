const R_ABYSS = `
/* ABYSS: a living neon reef in the deep sea. Terraces of sculpted coral (sea fans, staghorn, sea roses, brain coral with
   mushroom corals, table coral, bubble-tip anemones) on basalt banks, canyon walls, a whale, manta rays, two hunting
   anglerfish whose lanterns light what is near them, schools of neon fish, a turtle with her little ones, glass jellies.
   Music: the bass current bends the coral and carries the schools (swX, from JS), the kick sends light racing along the
   reef and every bell contracts, the snare rolls a ring of light and makes the schools dart, the hats spark the plankton
   and the fins, the mids run colour through the reef; an arrival or a section changes the place (mood, palette, a glide
   to a new district of the reef). Every heavy routine has ONE call site (D3D compile cost). */
int abZ;
#if HD<1
#define AB0 0
#define AB_FN 8
#define AB_VOL 0
#define AB_MD 8
#define AB_NT 3
#else
#define AB0 min(int(uTime),0)
#define AB_FN 11
#define AB_MD 10
#define AB_NT 4
#if HD>=4
#define AB_VOL 40
#elif HD>=2
#define AB_VOL 24
#else
#define AB_VOL 16
#endif
#endif
#define abT uP1.y

float abZf,abD,abAA,abPulse,abAge,abBeat,abHP,abHat,abTp,abCp,abSpin,abBend,abSoft,abSnW,abDart;
vec3 abC1,abC2,abC3,abC4;
vec3 abP0,abP1,abP2,abP3;
vec2 abL1S,abL2S;
float abL1R,abL2R,abL1I,abL2I;
vec3 abLureCol;

float abG(float z){return (1.+abD/max(z,1e-3))/max(abZf,1e-3);}
// pushing in past home aims the camera down at the reef: the zoom pivots on a point near the bottom of the frame, so close
// framings show the coral and the life around it instead of open water (abGH: a layer's scale at the home framing, .45)
vec2 abS0;float abPiv;
float abGH(float z){return (1.+.3161/max(z,1e-3))/.6871;}
vec2 abM(float z,float g){return abS0*g+vec2(0.,abPiv*(abGH(z)-g));}
vec3 abBow(float h){vec3 c=clamp(abs(fract(h+vec3(0.,2.,1.)/3.)*6.-3.)-1.,0.,1.);return c*c*(3.-2.*c);}
mat4x3 abPal(vec4 h){
  vec4 r=clamp(abs(fract(h)*6.-3.)-1.,0.,1.),g=clamp(abs(fract(h+2./3.)*6.-3.)-1.,0.,1.),b=clamp(abs(fract(h+1./3.)*6.-3.)-1.,0.,1.);
  r=r*r*(3.-2.*r);g=g*g*(3.-2.*g);b=b*b*(3.-2.*b);
  return mat4x3(vec3(r.x,g.x,b.x),vec3(r.y,g.y,b.y),vec3(r.z,g.z,b.z),vec3(r.w,g.w,b.w));
}
vec3 abFlowCol(float t){
  vec3 a=max(uPa+uPb*cos(TAU*(uPc*t+uPd+uHue)),0.);
  vec3 b=.5+.5*cos(TAU*(t*.85+uHue+vec3(0.,.333,.667)));
  return mix(a,b,.52);
}
vec3 abJewel(float t){
  vec3 c=abBow(t+uHue*.35);
  float lime=max(c.g-max(c.r,c.b),0.);
  c=mix(c,vec3(c.r*.85,c.g*.86,min(1.,c.b+.52*lime)),lime*.78);
  return clamp(c*1.06,0.,1.);
}
float abLine(float d,float w,float aa){float ia=1./max(aa,1e-5);return clamp((max(w,aa*.5)-d)*ia+.5,0.,1.)*min(w*2.*ia,1.);}
float abDot(float d,float r,float aa){float ia=1./max(aa,1e-5),k=min(r*1.667*ia,1.);return clamp((max(r,aa*.6)-d)*ia+.5,0.,1.)*k*k;}
float abHair(float d,float w,float aa){return abLine(d,min(w,aa*.95),aa);}
float abEll(vec2 p,vec2 r){float k0=length(p/max(r,vec2(1e-4))),k1=length(p/max(r*r,vec2(1e-6)));return k0*(k0-1.)/max(k1,1e-5);}
float abSmin(float a,float b,float k){float h=clamp(.5+.5*(b-a)/max(k,1e-4),0.,1.);return mix(b,a,h)-k*h*(1.-h);}
float abSeg(vec2 p,vec2 a,vec2 b){vec2 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/max(dot(ba,ba),1e-5),0.,1.);return length(pa-ba*h);}
float abSegT(vec2 p,vec2 a,vec2 b,out float t){vec2 pa=p-a,ba=b-a;t=clamp(dot(pa,ba)/max(dot(ba,ba),1e-5),0.,1.);return length(pa-ba*t);}
float abPulseAt(float t){return smoothstep(0.,.095,t)*exp(-max(t-.095,0.)*3.8);}
// Real asymmetric medusa contraction wave: brisk 32% neuromuscular power stroke + smooth 68% passive elastic recoil (C1 periodic!)
float abJellyWave(float ph){float s=fract(ph);return smoothstep(0.,.32,s)*(1.-smoothstep(.32,.98,s));}
vec2 abUp(float v){return vec2(floor(v)/4096.,fract(v));}

float abArc(vec2 p,vec2 a,vec2 b,vec2 c,out float tOut){
  vec2 m=.25*a+.5*b+.25*c;
  float t0,t1;
  float d0=abSegT(p,a,m,t0),d1=abSegT(p,m,c,t1);
  tOut=mix(.5+t1*.5,t0*.5,step(d0,d1));
  return min(d0,d1);
}

// Live 3D directional lighting cast by BOTH prowling anglerfish esca lanterns onto corals, reefs, bubbles & fish
vec3 abLanternEval(vec2 sPt,float zPt,vec3 N){
  // (light falls off with distance; the surface turned toward the lantern takes more of it)
  vec2 d1=(sPt-abL1S)/max(abL1R,1e-3),d2=(sPt-abL2S)/max(abL2R,1e-3);
  vec2 dz=abs(zPt-vec2(1.65,2.35))*.58;
  vec3 L1=vec3(-d1,.85+dz.x),L2=vec3(-d2,.95+dz.y);
  vec2 r2=vec2(dot(d1,d1)+dz.x*dz.x+.42,dot(d2,d2)+dz.y*dz.y+.52);
  vec2 df=max(vec2(dot(N,L1)*inversesqrt(dot(L1,L1)),dot(N,L2)*inversesqrt(dot(L2,L2)))*.72+.28,0.);
  vec2 w=vec2(abL1I,abL2I*.78)/max(r2,.25);
  return abLureCol*dot(w,df*df)*.9;
}

vec2 abHex(vec2 p){
  vec2 r=vec2(1.,1.73205),h=r*.5;
  vec2 a=mod(p,r)-h,b=mod(p-h,r)-h;
  vec2 gv=mix(b,a,step(dot(a,a),dot(b,b)));
  vec2 id=p-gv;
  vec2 q=abs(gv);
  return vec2(.5-max(dot(q,normalize(r)),q.x),h21(floor(id*2.+.5)));
}

float abLace(vec2 p,float aa){
  vec2 w=p+.32*sin(p.yx*2.4+vec2(0.,1.5));
  float a=abs(sin(w.x*3.1)+sin(w.y*3.1));
  float b=abs(sin((w.x+w.y)*2.2)-cos((w.x-w.y)*2.2));
  return abHair(min(a,b)*.16,.009,aa)*smoothstep(.05,.008,aa);
}

float abSacredFold(vec2 p,float px,float sd){
  vec2 z=p,c=vec2(.74+.10*sin(sd*6.3+abT*.019),.52+.10*cos(sd*4.1-abT*.015));
  float ds=1.,best=1e3,bw=px,live=1.;
  // (no break: a level whose detail is under a pixel just stops counting; break and continue are slow to compile)
  for(int i=0;i<AB_MD+abZ;i++){
    float r2=max(dot(z,z),1e-4);
    z=abs(z)/r2-c;
    ds=min(ds/r2,1e6);
    float pw=px*ds;
    live*=step(pw,.15);
    float t=min(abs(length(z)-.50),abs(max(abs(z.x)*.866+abs(z.y)*.5,abs(z.y))-.46));
    float lt=step(t,best)*live;
    best=mix(best,t,lt);bw=mix(bw,pw,lt);
  }
  return smoothstep(bw*1.65+.0022,0.,best);
}

vec2 abSparkMotes(vec2 p,float sc,vec2 drift,float seed,float px,float dens){
  vec2 g=p*sc+drift+seed*19.;
  vec2 id=floor(g),f=fract(g)-.5;
  float hh=h21(id+seed);
  vec2 o=(fract(hh*vec2(57.31,91.73))-.5)*.46;
  float d=length(f-o);
  float r=.0085+.015*fract(hh*13.),aa=px*sc*1.1;
  return vec2(abDot(d,r,aa)*step(hh,dens),fract(hh*31.7));
}

// Rising iridescent glossy underwater bubbles catching both oceanic caustics AND warm Anglerfish esca glints
vec3 abBubbles(vec2 p,vec2 sPt,float zPt,float sc,float tUp,float seed,float px,float dens){
  vec2 g=p*sc-vec2(0.,tUp)+seed*17.;
  vec2 id=floor(g),f=fract(g)-.5;
  float hh=h21(id+seed);
  vec3 bOut=vec3(0.);
  if(hh<=dens){
  float wob=.16*sin(abT*(1.35+hh*1.8)+id.y*2.3+id.x*4.1);
  vec2 o=vec2(wob+(fract(hh*37.1)-.5)*.32,(fract(hh*73.9)-.5)*.44);
  vec2 q=f-o;
  float rad=.032+.058*fract(hh*19.)*(1.+.14*uB1.y+.14*abPulse);
  float d=length(q)-rad,aa=px*sc*1.1;
  if(d<=aa*3.){
  float inB=clamp(.5-d/max(aa,1e-5),0.,1.);
  float rn=clamp(length(q)/max(rad,1e-4),0.,1.);
  float hz=sqrt(max(.04,1.-rn*rn));
  vec3 N=normalize(vec3(q/max(rad,1e-4),hz));
  float fres=pow(max(rn,1e-4),2.6);
  float rim=abHair(abs(d),.009,aa);
  float spec=abDot(length(q-vec2(-.32,.36)*rad),rad*.24,aa);
  float spec2=abDot(length(q-vec2(.30,-.34)*rad),rad*.12,aa);
  vec3 irid=abFlowCol(hh*.8+rn*.5+abT*.04);
  vec3 lant=vec3(0.);
#if HD>=2
  lant=abLanternEval(sPt,zPt,N);
#endif
  vec3 bCol=irid*(fres*.40+rim*(.70+1.35*abHat+.88*uB2.z))
           +vec3(.92,.98,1.)*(spec*1.42+spec2*.72)
           +lant*(fres*.95+rim*1.15+.22);
  bOut=bCol*(.62+.54*uB1.z+.95*abSnW)*inB;
  }}
  return bOut;
}

#if HD>=1
// the maker's mark: rows of photophores in a 5 x 7 lattice, ten groups of 6 columns (p.x 0..60, p.y 0..7): 1 where a light sits
float abSeal(vec2 p){
  const float C[60]=float[60](49.,73.,73.,73.,70.,0.,64.,64.,127.,64.,64.,0.,62.,65.,65.,65.,62.,0.,127.,32.,16.,8.,127.,0.,127.,73.,73.,73.,65.,0.,127.,65.,65.,65.,62.,0.,0.,0.,0.,0.,0.,0.,63.,72.,72.,72.,63.,0.,127.,72.,72.,72.,48.,0.,127.,73.,73.,73.,65.,0.);
  float v=C[int(clamp(p.x,0.,59.))];
  return mod(floor(v*exp2(-floor(clamp(p.y,0.,6.)))),2.)*step(0.,p.x)*step(p.x,59.999)*step(0.,p.y)*step(p.y,6.999);
}
#endif
vec2 abLureOffset(float jaw,float swimPh){
  float bobY=.05*sin(swimPh*.85)+.026*uB1.z*sin(swimPh*1.7);
  float bobX=.026*cos(swimPh*.65)-.045*jaw;
  return vec2(.84+bobX,.05+bobY);
}

/* ============================================================================
   1. CORAL COLONIES: six kinds in ONE loop-free routine (Direct3D compiles every loop unrolled, so there is no loop
      here: fans and anemones fold the angle onto their nearest arm, the sea rose picks its petal tier by radius, the
      table coral its nearest plate; every kind sets a coverage, a normal and colours, and one lighting pass shades them)
      0 sea fan   1 staghorn   2 sea rose (oblique cup on a stalk)   3 brain coral with its grooves   4 table coral
      5 bubble-tip anemone. The colony's frame: base at the origin, up +y, about one unit tall, |x| < .84.
   ============================================================================ */
vec4 abReefColony(vec2 q,float kind,float h,float aa,float sway,float kwv,vec3 lantTint){
  vec4 ko=vec4(equal(vec4(kind),vec4(0.,1.,2.,3.)));
  float k4=step(3.5,kind)*step(kind,4.5),k5=step(4.5,kind);
  vec3 kA=vec3(ko.x,ko.y,k5);                         // the three arm kinds
  float arms=ko.x+ko.y+k5;
  vec3 cMain=abJewel(h*.88+abT*.018),cAlt=abJewel(h*.88+.38+abT*.018);
  vec3 cGold=mix(abP2,vec3(1.,.9,.52),.52),cDeep=mix(vec3(.008,.013,.042),cMain*.2,.45);
  float tw=step(.44,fract(h*7.3+floor(abHP*2.)*.5));
  float kw=min(kwv,1.);
  // the current bends the colony above its base (the table coral and the brain coral stand stiff)
  q.x-=sway*q.y*q.y*(.6*ko.x+.45*ko.y+.75*k5+.3*k4);

  // ARMS: sea fan, staghorn, anemone. The angle is folded onto the nearest arm; the arm is a capsule along its ray
  float y0=dot(kA,vec3(.02,.03,.1));
  vec2 c=q-vec2(0.,y0);
  float r=length(c);
  float a=atan(c.x,max(c.y+.03,1e-3));
  a-=(.2*sin(r*7.-abTp*1.5+h*6.)*k5+.12*sin(r*4.6+h*6.)*ko.x)*r;
  float nA=dot(kA,vec3(9.,6.,11.)),ap=dot(kA,vec3(1.05,1.12,.95))+.001;
  float ai=clamp(floor((a/ap*.5+.5)*(nA-1.)+.5),0.,max(nA-1.,0.));
  float hA=fract(sin(ai*23.7+h*57.3)*43.7);
  float aA=(ai/max(nA-1.,1.)*2.-1.)*ap+(hA-.5)*.12;
  float snap=1.-k5*(.34*kw+.3*abDart);                // anemone crowns snap shut on the kick, flinch on the snare
  float L=dot(kA,vec3(.86,.8,.74))*(.72+.28*hA)*(1.-.22*abs(aA)/ap)*snap;
  float da=(a-aA)*r,t=clamp(r/max(L,.05),0.,1.);
  float w=mix(dot(kA,vec3(.024,.056,.03)),dot(kA,vec3(.007,.03,.012)),t);
  float dArm=length(vec2(da,max(r-L,0.)))-w;
  float covA=clamp(.5-dArm/max(aa,1e-5),0.,1.)*step(-.05,c.y)*arms;
  float nxA=clamp(da/max(w,.004),-1.,1.);
  float pf=mix(18.,26.,ko.y),pc=(fract(r*pf+hA*3.)-.5)/pf;
  float polyp=abDot(length(vec2(abs(da)-w*mix(1.25,.25,ko.y),pc)),mix(.011,.008,ko.y),aa)*step(.15,t)*step(t,.97)*(ko.x+ko.y);
  float tip=abDot(length(vec2(da,r-L)),.022+.012*k5+.008*ko.y,aa)*(ko.y+k5);
  float net=ko.x*abHair(abs(sin(r*30.+a*8.)+cos(a*14.-r*16.))*.025,.0042,aa)*step(abs(a),ap)*step(r,.8)*step(.05,c.y);
  float column=k5*clamp(.5-abEll(q-vec2(0.,.055),vec2(.3,.11))/max(aa,1e-5),0.,1.)*step(-.03,q.y);

  // SEA ROSE: a stalk and an oblique cup of two petal tiers (the tier is picked by radius)
  float breath=1.+.1*uB1.y+.16*kw-.08*abDart;
  float dSt=abEll(q-vec2(0.,.09),vec2(.1*(1.-.3*clamp(q.y/.2,0.,1.)),.17));
  vec2 bq=vec2(q.x,(q.y-.3)*1.46);
  float rr=length(bq),ar=atan(bq.y,bq.x+1e-6),nP=7.+2.*step(.5,fract(h*4.));
  float Ro=.27*breath*(1.+.18*cos(ar*nP+h*6.)),Ri=.15*breath*(1.+.17*cos(ar*nP+PI/nP+h*6.));
  float inner=step(rr,Ri);
  float covR=ko.z*max(clamp(.5-(rr-Ro)/1.46/max(aa,1e-5),0.,1.),clamp(.5-dSt/max(aa,1e-5),0.,1.));
  float rn=clamp(rr/max(Ro,.02),0.,1.);
  vec2 rdir=bq/max(rr,1e-4);
  vec3 Nr=vec3(-rdir*.6*rn,sqrt(max(.14,1.-.5*rn*rn)))+vec3(0.,.35,0.)*step(rr,Ro);
  float veinR=abHair(abs(fract(ar*nP/TAU+.5)-.5)*TAU/nP*rr,.004,aa);
  float edgeR=smoothstep(.04,0.,abs(rr-Ro)/1.46)+smoothstep(.03,0.,abs(rr-Ri)/1.46);

  // BRAIN CORAL: a dome with a maze of grooves (their slope bends the light)
  vec2 bd=q/vec2(.58,.42);
  float lb=length(bd),h3=sqrt(max(.04,1.-min(lb*lb,.98)));
  float covD=ko.w*clamp(.5-(lb-1.)*.42/max(aa,1e-5),0.,1.)*step(-.03,q.y);
  vec2 sp=bd*mix(1.,1.36,1.-h3)*vec2(18.,15.);
  float wx=2.3*sin(sp.y*.95+h*7.),wy=2.1*sin(sp.x*.92-h*5.);
  float mz=sin(sp.x+wx)+sin(sp.y+wy);
  vec2 mg=vec2(cos(sp.x+wx),cos(sp.y+wy));
  vec3 Nd=normalize(vec3(bd*.8+mg*.12*sign(mz),h3));
  float groove=abHair(abs(mz)*.022,.0055,aa);
  float sulcus=1.-smoothstep(.08,1.1,abs(mz));

  // TABLE CORAL: a stem and the nearest of three stacked plates
  float tier=clamp(floor((q.y-.19)/.155+.5),0.,2.);
  vec2 pcen=vec2(.13*sin(h*9.+tier*2.1),.19+.155*tier),pq=q-pcen;
  float wR=.47-.085*tier,hR=.07-.006*tier,angP=atan(pq.y*2.6,pq.x+1e-6);
  float ruf=1.+.07*cos(angP*9.+tier*2.3+h*7.)+.03*sin(angP*15.-tier*1.7);
  float rp2=length(pq/vec2(wR*ruf,hR*ruf));
  float dStem=abEll(q-vec2(0.,.12),vec2(.095*(1.-.3*clamp(q.y/.25,0.,1.)),.2));
  float covP=k4*max(clamp(.5-(rp2-1.)*hR/max(aa,1e-5),0.,1.),clamp(.5-dStem/max(aa,1e-5),0.,1.)*.95);
  vec2 pdir=pq/vec2(wR,hR);
  vec3 Np=vec3(pdir.x*.34,.76+pdir.y*.22,sqrt(max(.18,1.-.36*min(rp2*rp2,1.))));
  float rings=abHair(abs(fract(min(rp2,1.)*4.5-abTp*.2)-.5)/4.5,.0055,aa);
  float lip=smoothstep(.035,0.,abs(rp2-1.)*hR);

  // one lighting pass
  float cov=max(max(covA,column),max(covR,max(covD,covP)));
  vec3 N=normalize(arms*vec3(nxA*.88,.25,sqrt(max(.06,1.-nxA*nxA)))+ko.z*Nr+ko.w*Nd+k4*Np+vec3(0.,0.,.001));
  vec3 keyL=vec3(-.358,.777,.518);
  float diff=max(dot(N,keyL)*.74+.26,0.);
  float spec=pow(max(dot(N,vec3(-.21,.45,.87)),0.),18.);
  float rim=pow(1.-clamp(N.z,0.,1.),2.2);
  float ao=smoothstep(-.02,.2,q.y);
  float wave=.5+.5*cos((r*arms+(1.-arms)*q.x*1.2)*9.-abTp*2.6+h*5.);wave*=wave;
  vec3 alb=mix(cMain,cAlt,arms*(t*.8+.15*hA)+ko.z*(inner*.6+rn*.3)+ko.w*.35*wave+k4*(tier*.34+rp2*.3));
  alb=mix(alb,cGold*.9,ko.z*inner*.5);
  vec3 lit=mix(cDeep,alb*(.3+.78*diff),.25+.75*ao)*(1.-.62*sulcus*ko.w)
    +mix(alb,vec3(1.),.5)*spec*(.35+1.1*uB2.z)
    +mix(alb,cAlt,.45)*rim*(.4+.85*uB1.z*wave+1.2*kw+1.1*uB2.z)
    +lantTint*(.45*diff+.6*spec);
  // light of its own: mids roll through the grooves, rings and veins; the kick lights it; hats and snare sparkle the
  // polyps and tips
  lit+=mix(cAlt,cGold,.42)*(groove*ko.w+rings*k4+veinR*ko.z*.8)*(.5+1.6*uB1.z*(.45+.55*wave)+1.6*kw+1.1*uHit);
  lit+=mix(cGold,abP3,.45)*(lip*k4+edgeR*ko.z)*(.7+2.*abHat*tw+1.6*uHit+1.3*kw);
  float spark=polyp+tip;
  vec3 em=lit*cov;
  em=mix(em,mix(cGold,vec3(1.,.96,.84),.4)*(.9+3.4*abHat*tw+2.4*uHit+1.6*kw),min(spark,1.)*.92);
  em+=mix(cMain,cAlt,.5)*net*(.45+1.1*uB1.z+1.1*kw);
  em=mix(em,mix(cDeep,cMain*(.34+.66*diff),.3+.7*smoothstep(-.02,.15,q.y))*(1.+.45*uB1.y),column*(1.-covA));
  return vec4(em,clamp(max(cov,spark*.9),0.,1.));
}

/* ============================================================================
   2. THE WHALE
   ============================================================================ */
vec4 abWhale(vec2 q,float aa){
  float u=q.x;
  float swimWave=(.066+.024*uB1.x)*sin(u*2.3-abT*1.60);
  float fl=swimWave*smoothstep(.25,-.95,u);
  q.y-=fl;
  float x01=clamp((u+1.22)/2.38,0.,1.);
  float topH=.215*pow(max(sin(x01*PI),1e-4),.60)*mix(.34,1.14,smoothstep(0.,.68,x01));
  float hump=.048*exp(-pow((u+.32)/.14,2.));
  float dorsalFin=.082*exp(-pow((u+.38+.04*max(q.y-.16,0.)*8.)/.055,2.))*step(0.,q.y-.10);
  float botH=.185*pow(max(sin(x01*PI),1e-4),.74)*mix(.30,1.22,smoothstep(0.,.62,x01));
  float yc=-.022*u+.014*u*u;
  float dBody=max(max(q.y-(yc+topH+hump+dorsalFin),(yc-botH)-q.y),max(-1.22-u,u-1.14));
  dBody=abSmin(dBody,abEll(q-vec2(.14,yc+.01),vec2(1.04,.205)),.085);
  float tub=0.;
#if HD>=2
  tub=.014*pow(.5+.5*sin(u*34.),4.)*smoothstep(.52,.78,u)*smoothstep(1.12,.96,u)*step(yc,q.y);
#endif
  dBody-=tub;

  vec2 fq=vec2(u+1.20,abs(q.y-yc));
  vec2 f1=fq-vec2(-.05,.13);f1=vec2(f1.x*.74+f1.y*.67,-f1.x*.67+f1.y*.74);
  float dFluke=abEll(f1,vec2(.055,.195));
  dFluke=max(dFluke,-(length(fq-vec2(-.15,0.))-.055));

  float wingStroke=.10*sin(abT*1.32);
  float tP,tF;
  float dFin=abArc(q,vec2(.40,-.06),vec2(.08,-.31+wingStroke*.5),vec2(-.32,-.50+wingStroke),tP)-mix(.078,.020,pow(max(tP,1e-4),.75));
  dFin-=.011*pow(.5+.5*sin(tP*24.),3.)*smoothstep(.08,.25,tP)*smoothstep(.98,.80,tP);
  float dFarFin=1e3;
#if HD>=2
  dFarFin=abArc(q,vec2(.46,-.04),vec2(.32,-.20-wingStroke*.3),vec2(.14,-.30-wingStroke*.5),tF)-mix(.048,.014,tF);
#endif

  float dMain=abSmin(min(dBody,dFluke),dFin,.045);
  float inFar=clamp(.5-dFarFin/max(aa,1e-5),0.,1.);
  float inMain=clamp(.5-dMain/max(aa,1e-5),0.,1.);

  vec3 em=vec3(0.);float cov=0.;
#if HD>=2
  if(u<-.85){
    float wk=exp(-abs(q.y-yc)*9.)*smoothstep(-.85,-1.25,u)*smoothstep(-1.75,-1.28,u);
    float twk=.5+.5*sin(u*22.+abT*4.2);
    em+=mix(abP0,abP3,.5)*wk*(.14+.22*twk+.30*abHat);
  }
#endif
  if(inFar>.001){
    em=mix(em,mix(vec3(.014,.045,.11),abP0*.25,.42),inFar*.85);
    cov=max(cov,inFar*.78);
  }
  if(inMain>=.001){

  float vN=clamp((q.y-(yc-botH))/max(topH+botH,.05),0.,1.);
  float depth3=sqrt(max(.04,1.-pow(clamp(1.+dMain/.20,0.,1.),2.)));
  float spec=pow(max(dot(normalize(vec3((u-.1)*.25,vN-.35,depth3)),normalize(vec3(.22,.72,.66))),0.),16.);
  float caust=0.;
#if HD>=2
  caust=.5+.5*sin(u*11.+sin(q.y*16.+abT*.85)*1.5)*sin(q.y*13.-u*7.5+abT*.6);
  caust=pow(max(caust,1e-4),2.8);
#endif

  vec3 sky=mix(vec3(.22,.78,1.),abP0,.44);
  vec3 jewel=abFlowCol(u*.28+vN*.22+abT*.022);
  vec3 dors=mix(vec3(.008,.024,.068),mix(vec3(.028,.115,.26),jewel*.34,.32),vN*.62+depth3*.38);
  vec3 vent=mix(vec3(.018,.068,.145),vec3(.085,.24,.38),depth3*.72);
  vec3 wBase=mix(vent,dors,smoothstep(.18,.58,vN));
  wBase+=sky*caust*smoothstep(.24,.95,vN)*(.40+.36*uB2.z+.28*uB1.x);
  wBase+=mix(sky,vec3(1.),.48)*spec*(.38+.38*uB2.z);

  float merY=yc+topH*.30+.024*sin(u*4.8-abTp*1.1);
  float mer1=abHair(abs(q.y-merY),.0048,aa)*smoothstep(1.00,.52,u)*smoothstep(-1.12,-.66,u);
  float kPulse=exp(-pow((u-(1.1-abAge*2.8))*2.8,2.))*abBeat*step(0.,abAge);
  float mouthL=0.;
#if HD>=2
  float dMouth=abSeg(q,vec2(.52,yc-.022),vec2(1.12,yc+.012));
  mouthL=abHair(dMouth,.0055,aa);
#endif

  float inBelly=smoothstep(.0,-.038,dBody)*smoothstep(.98,.52,u)*smoothstep(.14,.38,u)*smoothstep(yc-.02,yc-.085,q.y);
#if HD>=2
  float pleatPhase=(q.y-(yc-botH*.84)+.035*u)*36.;
  float pleatShadow=smoothstep(.18,.48,abs(fract(pleatPhase)-.5))*inBelly;
  wBase*=(1.-.34*pleatShadow);
#endif

  float inWing=clamp(.5-dFin/max(aa,1e-5),0.,1.)*step(q.y,yc-.04);
  float wingGlow=smoothstep(.06,.0,abs(dFin))*inWing*(.35+.65*smoothstep(.15,.95,tP));
  float wingMarble=0.;
#if HD>=2
  wingMarble=pow(.5+.5*sin(q.x*18.+q.y*12.+abT*.5)*cos(q.x*11.-q.y*15.),3.)*inWing;
#endif

  vec2 wg=q*18.,wo=(fract(h21(floor(wg)+4.7)*vec2(57.3,91.7))-.5)*.44;
  float spotM=abDot(length(fract(wg)-.5-wo),.017,aa*18.)*step(h21(floor(wg)+4.7),.34);
  float rim=abHair(abs(dMain),.0065,aa)*smoothstep(.18,.88,vN);

  vec3 colW=wBase*(.96+.34*uB1.x+.24*uB1.y)
    +mix(sky,jewel,.38)*rim*(.72+.80*uB2.z+.48*uB1.x+.65*abSnW)
    +mix(abP3,jewel,.5)*mer1*(.55+1.70*uB1.z+2.1*kPulse+1.25*abSnW)
    +mix(sky,abP3,.45)*(wingGlow*.38+wingMarble*.45)*(.65+1.1*uB1.z+1.2*abHat)
    +vec3(.004,.010,.028)*mouthL*.75
    +mix(abP3,vec3(.82,1.,.98),.45)*spotM*smoothstep(.0,-.02,dMain)*(.75+2.7*uB1.x+1.6*abHat+1.5*abSnW);

  vec2 eP=vec2(.64,yc-.018);
  float dEye=length(q-eP);
  colW=mix(colW,vec3(.004,.010,.024),abDot(dEye,.013,aa)*.92);
  colW+=mix(sky,vec3(.85,.98,1.),.55)*abDot(length(q-(eP+vec2(.004,.004))),.0045,aa)*1.6;

  em=mix(em,colW,inMain);
  cov=max(cov,inMain*.90);
  }
  return vec4(em,cov);
}

/* ============================================================================
   3. MANTA RAYS
   ============================================================================ */
vec4 abManta(vec2 q,float aa,float ph,vec3 cMain,vec3 cGlow,vec3 cSpark){
  float flap=sin(ph-abs(q.x)*1.8);
  float wingY=.08*flap*pow(max(clamp(abs(q.y)/.85,0.,1.),1e-4),1.25);
  vec2 qp=vec2(q.x-wingY*.35,q.y);
  float ay=abs(qp.y);
  float leadX=.52-.82*pow(max(ay,1e-4),.88)+.06*sin(ay*5.);
  float trailX=-.46+.36*pow(max(ay,1e-4),.72)-.10*sin(ay*3.8);
  float dWing=max(max(qp.x-leadX,trailX-qp.x),ay-.96);
  float dBody=abEll(qp-vec2(.12,0.),vec2(.44,.22));
  float dHorns=abEll(vec2(qp.x-.58,abs(qp.y)-.135),vec2(.16,.048));
  float tailY=.065*smoothstep(-.35,-1.55,qp.x)*sin(qp.x*5.2+ph*1.35);
  float dTail=max(abs(qp.y-tailY)-mix(.026,.004,clamp((-.38-qp.x)/1.18,0.,1.)),max(qp.x+.36,-1.58-qp.x));
  float dM=min(abSmin(abSmin(dWing,dBody,.08),dHorns,.05),dTail);
  float inM=clamp(.5-dM/max(aa,1e-5),0.,1.);

  vec3 em=vec3(0.);float cov=0.;
  float dVort=abs(abs(qp.y)-.92)-.018;
#if HD>=2
  float vort=exp(-max(dVort,0.)*26.)*smoothstep(-.22,-1.45,qp.x)*smoothstep(-1.75,-1.25,qp.x);
  em+=mix(cGlow,cSpark,.4)*vort*(.22+.40*abHat+.34*uB2.z);
#endif

  if(inM>=.001){

  float h3=sqrt(max(.04,1.-pow(clamp(1.+dM/.22,0.,1.),2.)));
  // Real 3D undulating wing hydrofoil normal + sunlit ocean caustic shimmer
  float wingTilt=flap*.42*pow(max(clamp(ay/.92,0.,1.),1e-4),1.1);
  vec3 N=normalize(vec3(.22*qp.x,sign(qp.y)*wingTilt*.85+.18,h3));
  vec3 keyL=normalize(vec3(.25,.68,.68));
  float diff=max(dot(N,keyL)*.72+.28,0.);
  float spec=pow(max(dot(N,normalize(keyL+vec3(0.,0.,1.))),0.),16.);
  float caust=0.;
#if HD>=2
  caust=pow(max(.5+.5*sin(qp.x*12.+sin(qp.y*14.+abT*.85))*sin(qp.y*12.-abT*.65),1e-4),2.8);
#endif
  vec3 base=mix(vec3(.006,.012,.04),cMain*(.14+.34*diff),.2+.6*h3);
  base+=cGlow*caust*diff*(.1+.2*uB2.z);

  float chev=abHair(abs(qp.x-.08+ay*.55),.018,aa)*step(.12,ay)*step(ay,.72);
  float chev2=abHair(abs(qp.x+.12+ay*.42),.011,aa)*step(.18,ay)*step(ay,.65);
  float spine=abHair(abs(qp.y),.012,aa)*step(-.38,qp.x)*step(qp.x,.46);
  // Subtle ventral gill-slit bioluminescent lines tucked near the cephalic base
  float gills=0.;
#if HD>=2
  gills=abHair(abs(fract(qp.x*16.)-.5)/16.,.005,aa)*step(.16,ay)*step(ay,.28)*step(-.04,qp.x)*step(qp.x,.24);
#endif
  float spots=abDot(length(fract(vec2(qp.x*7.,ay*7.))-.5),.12,aa*7.)*step(.14,ay)*step(ay,.78)*step(-.28,qp.x)*step(qp.x,.26);
  float tailBeads=0.;
#if HD>=2
  tailBeads=abDot(length(vec2(fract(qp.x*9.)-.5,(qp.y-tailY)*9.)),.18,aa*9.)*step(qp.x,-.45);
#endif
  float kWave=exp(-pow((qp.x-(.55-abAge*2.6))*3.4,2.))*abBeat*step(0.,abAge);
  vec3 colM=base*(.86+.36*uB1.x)+mix(cMain,vec3(1.),.48)*spec*(.36+.38*uB2.z)
    +cGlow*(chev+chev2*.75+spine*.85+gills*.55)*(.70+1.75*uB1.z+2.0*kWave+1.15*abSnW)
    +cSpark*(spots+tailBeads)*(.68+2.9*abHat+1.9*uHit)
    +mix(cMain,cGlow,.5)*abLine(abs(dM),.010,aa)*(.78+1.0*uB2.z+1.05*uHit);
  em=mix(em,colM,inM);
  cov=max(cov,inM*.92);
  }
  return vec4(em,cov);
}

/* ============================================================================
   4. ANGLERFISH
      Enhanced with: scalloped iridescent fin-ray webbing & pearl tips, cranial
      brow & dorsal spines, operculum/cheek bioluminescent filigree, glassy
      3D esca capsule + wispy trailing lantern tendrils + living scene lighting!
   ============================================================================ */
#if HD<2
// the anglerfish up to Native: the same animal with less ornament (body, hinged jaw, glass fangs, eye, fins with rays,
// lateral line, the rod and its lantern); the full one (Cinema and up: pectoral fin, tendrils, spines, filigree) is below
vec4 abAngler(vec2 q,float aa,float jaw,float chomp,float swimPh,vec3 cRim,vec3 cNeon,vec3 cLure,vec3 cHat){
  vec3 em=vec3(0.);float cov=0.;
  vec2 lurePos=abLureOffset(jaw,swimPh);
  float dLure=length(q-lurePos);
  float lurePulse=.88+.54*uB1.z+.95*uHit+.78*abHat+.7*chomp+.42*abPulse;
  vec3 lureCol=mix(cLure,vec3(1.,.96,.76),.44+.22*uHit);
  float tailMask=smoothstep(.08,-.86,q.x);
  vec2 qw=vec2(q.x,q.y-(.056+.034*abPulse)*tailMask*tailMask*sin(q.x*5.2+swimPh*1.25));
  float tx=-.7-qw.x,tf=clamp(tx/.48,0.,1.);
  float dTail=max(abs(qw.y)-(.068+.39*pow(max(tf,1e-4),.64)),max(-tx,tx-.49));
  float dt0=clamp((qw.x+.7)/.78,0.,1.);
  float dDors=max(max(qw.y-(.21+.226*sin(dt0*PI)),.12-qw.y),max(-.7-qw.x,qw.x-.08));
  float dFin=min(dTail,dDors);
  float finIn=clamp(.5-dFin/max(aa,1e-5),0.,1.);
  float rays=abHair(abs(fract(atan(qw.y,qw.x+.35+1e-6)*14.+qw.x*3.2)-.5)/14.,.0052,aa);
  em+=finIn*(mix(cRim,cNeon,.5)*(.16+.34*uB1.z)+mix(cHat,vec3(1.),.36)*rays*(.56+1.95*abHat+.95*uHit))
     +mix(cNeon,cHat,.38)*abHair(abs(dFin),.0075,aa)*(.74+1.05*uB2.z+1.3*abHat);
  cov=finIn*.58;
  float tPed;
  float dTorso=abSmin(abEll(q-vec2(.04,.065),vec2(.35,.265)),abEll(q-vec2(-.1,-.05),vec2(.35,.23)),.14);
  dTorso=abSmin(dTorso,abSegT(qw,vec2(-.16,-.01),vec2(-.76,.01),tPed)-mix(.172,.042,tPed),.13);
  vec2 jp=vec2(.04,-.085),qj=q-jp;
  float ja=.14+.76*jaw,cj=cos(ja),sj=sin(ja);
  vec2 qJaw=vec2(qj.x*cj-qj.y*sj,qj.x*sj+qj.y*cj);
  float tJ;
  float dJaw=abArc(qJaw,vec2(0.),vec2(.22,-.038),vec2(.44,.07),tJ)-mix(.09,.032,tJ);
  float mUp=.055+.125*jaw+.07*qj.x-.12*qj.x*qj.x;
  float dMouth=max(max(qj.y-mUp,.03-qJaw.y),max(.01-qj.x,qj.x-.47));
  float dBody=abSmin(max(dTorso,-dMouth),dJaw,.032);
  float bodyIn=clamp(.5-dBody/max(aa,1e-5),0.,1.);
  float inMouth=clamp(.5-dMouth/max(aa,1e-5),0.,1.)*step(.02,qj.x)*(1.-bodyIn);
  em=mix(em,vec3(.006,.003,.02)+mix(cNeon,cLure,.55)*(.1+.34*jaw+.7*chomp),inMouth);cov=max(cov,inMouth*.95);
  float fu=clamp(floor((qj.x-.067)/.066),0.,5.),fxU=.1+.066*fu;
  vec2 bU=jp+vec2(fxU,.051+.125*jaw+.07*fxU-.12*fxU*fxU);
  float ftU,ftL;
  float dfU=abSegT(q,bU,bU+vec2(-.04,-(.034+.012*fu)*(.8+.28*jaw)),ftU)-mix(.012,.0014,ftU);
  float fl=clamp(floor((qJaw.x-.056)/.068),0.,5.),fxL=.09+.068*fl,uL=clamp(fxL/.43,0.,1.);
  vec2 bL=vec2(fxL,.032+.042*uL-.025*sin(uL*PI));
  float dfL=abSegT(qJaw,bL,bL+vec2(-.046,.04+.0176*fl),ftL)-mix(.013,.0014,ftL);
  float fang=clamp(.5-min(dfU,dfL)/max(aa,1e-5),0.,1.)*step(.06,qj.x)*step(qj.x,.55);
  if(bodyIn>.001){
    float dn=1.-clamp(-dBody/.25,0.,1.),hz=sqrt(max(.02,1.-dn*dn));
    vec2 Lv=lurePos-q;
    float at=1./(1.+2.4*dot(Lv,Lv)),fres=(1.-hz)*(1.-hz);
    vec3 lit=mix(vec3(.008,.013,.038),cRim*.2,.28*hz)*(.46+.54*hz)
      +lureCol*at*(.5+.5*hz)*(.74+.56*lurePulse)
      +cRim*fres*smoothstep(-.1,.3,q.y)*(.8+.68*uB2.z+.48*uB1.x)+mix(cNeon,cRim,.4)*fres*(.28+.44*uB1.y);
    float latY=.028+.068*sin(qw.x*3.9+1.);
    float kWave=exp(-pow((qw.x-(.35-abAge*2.6))*3.6,2.))*abBeat*step(0.,abAge);
    lit+=cNeon*abHair(abs(qw.y-latY),.009,aa)*smoothstep(.24,.06,qw.x)*smoothstep(-.76,-.52,qw.x)*(.82+2.1*uB1.z+2.5*kWave+1.85*chomp);
    lit+=mix(cRim,lureCol,at*.75)*abHair(abs(dBody),.0085,aa)*(.66+.76*uB2.z+uHit+.78*chomp);
    float dEye=length(q-vec2(.198,.125));
    vec3 eye=vec3(.004,.008,.022)+mix(cLure,cHat,.35)*abLine(abs(dEye-.039),.01,aa)*(1.35+1.42*uB1.z+1.62*uHit+1.82*jaw)
      +vec3(1.,.98,.92)*abDot(length(q-vec2(.215,.14)),.01,aa)*2.15;
    lit=mix(lit*(1.-.78*clamp(.5-(dEye-.068)/max(aa,1e-5),0.,1.)),eye,clamp(.5-(dEye-.053)/max(aa,1e-5),0.,1.));
    em=mix(em,lit,bodyIn);cov=max(cov,bodyIn*.97);
  }
  em=mix(em,mix(vec3(.78,.95,1.),lureCol,.36+.34*mix(ftL,ftU,step(dfU,dfL)))*(.86+.68*lurePulse+1.1*uHit+1.3*jaw),fang*.95);
  cov=max(cov,fang*.95);
  float sT;
  float dSt=abArc(q,vec2(.12,.26),vec2(.53,.5+.05*sin(swimPh*.85)),lurePos,sT);
  float stC=abLine(dSt,mix(.016,.0065,sT),aa);
  float run=exp(-pow((sT-fract(abHP*1.25+abT*.48))*5.2,2.));
  em=mix(em,mix(cRim,lureCol,sT*.8)*(.7+.78*uB1.z+2.25*run*(.48+abHat+abPulse)),stC*.92);cov=max(cov,stC*.88);
  float bulb=clamp(.5-(dLure-.06)/max(aa,1e-5),0.,1.),bn=clamp(dLure/.06,0.,1.);
  em+=lureCol*(bulb*(.52+.44*lurePulse+.55*bn*bn)+abHair(abs(dLure-.082),.007,aa)*(.68+1.1*uB1.z+1.4*uHit))
     +vec3(1.,.98,.9)*(abDot(dLure,.03*(1.+.26*abPulse+.36*uHit),aa)*(1.75+1.05*lurePulse)+abDot(length(q-lurePos-vec2(-.02,.022)),.012,aa)*1.55);
  cov=max(cov,bulb*.7);
  return vec4(em,clamp(cov,0.,.98));
}
#else
vec4 abAngler(vec2 q,float aa,float jaw,float chomp,float swimPh,vec3 cRim,vec3 cNeon,vec3 cLure,vec3 cHat){
  vec3 em=vec3(0.);float cov=0.;
  vec2 lurePos=abLureOffset(jaw,swimPh);
  float dLure=length(q-lurePos);
  float lurePulse=.88+.54*uB1.z+.95*uHit+.78*abHat+.70*chomp+.42*abPulse;
  vec3 lureCol=mix(cLure,vec3(1.,.96,.76),.44+.22*uHit);

  float tailMask=smoothstep(.08,-.86,q.x);
  float bodyWave=(.056+.034*abPulse)*tailMask*tailMask*sin(q.x*5.2+swimPh*1.25);
  vec2 qw=vec2(q.x,q.y-bodyWave);

  // Scalloped tail fan, sweeping dorsal sail & anal fin with carved concave scallops between fin rays
  float tx=-.70-qw.x;
  float tf=clamp(tx/.48,0.,1.);
  float fanH=.068+.39*pow(max(tf,1e-4),.64);
  float finAngT=atan(qw.y,max(tx,.02));
  float rayPhaseT=finAngT*9.5;
  float scallopT=1.-.10*pow(max(abs(sin(rayPhaseT)),1e-4),1.6);
  float notch=smoothstep(.03,.26,abs(qw.y))*(.11*tf);
  float dTailFin=max(abs(qw.y)-fanH*scallopT,max(-tx,tx-.49+notch));

  float dt0=clamp((qw.x+.70)/.78,0.,1.);
  float rayPhaseD=dt0*18.+swimPh*.4;
  float topArch=.21+.24*sin(dt0*PI)*.94+.036*sin(rayPhaseD);
  float dDorsal=max(max(qw.y-topArch,.15*(1.-.45*(1.-dt0))-qw.y),max(-.70-qw.x,qw.x-.08));

  float da0=clamp((qw.x+.66)/.58,0.,1.);
  float botArch=-.15-.19*sin(da0*PI)-.024*sin(da0*15.-swimPh*.3);
  float dAnal=max(max(botArch-qw.y,qw.y+.11*(1.-.3*(1.-da0))),max(-.66-qw.x,qw.x+.08));

  float dBackFin=min(dTailFin,min(dDorsal,dAnal));
  float backFinIn=clamp(.5-dBackFin/max(aa,1e-5),0.,1.);
  {
    float finAng=atan(qw.y,qw.x+.35+1e-6);
    float rayCell=fract(finAng*14.+qw.x*3.2)-.5;
    float rays=abHair(abs(rayCell)/14.,.0052,aa);
    // Iridescent oil-slick translucency across inter-ray webbing + glowing pearl tips at ray ends
    float tipProx=smoothstep(.09,.0,abs(dBackFin));
    float pearlTip=0.;
#if HD>=2
    pearlTip=abDot(length(vec2(rayCell/14.,dBackFin+.012)),.012,aa)*step(-.035,dBackFin)*step(dBackFin,.025);
#endif
    vec3 iridWeb=cNeon;
#if HD>=2
    iridWeb=abFlowCol(finAng*.45+qw.x*.6-abT*.04);
#endif
    vec3 fc=mix(mix(cRim,cNeon,.45+.4*sin(qw.x*5.5-abTp)),iridWeb,.34);
    float lureWash=1./(1.+2.6*dLure*dLure);
    em+=backFinIn*(fc*(.16+.34*tipProx+.34*uB1.z)+lureCol*lureWash*.26
      +mix(cHat,vec3(1.),.36)*rays*(.56+1.95*abHat+1.0*uB2.w+.95*uHit));
    em+=mix(cNeon,cHat,.38)*abHair(abs(dBackFin),.0075,aa)*(.74+1.05*uB2.z+1.30*abHat);
    em+=mix(lureCol,vec3(1.,.96,.88),.45)*pearlTip*(.95+2.2*abHat+1.5*uHit);
    cov=max(cov,backFinIn*.58);
  }

  // Sculpted 3D cranial armor, brow spines, dorsal ridge & muscular peduncle
  float dHead=abEll(q-vec2(.04,.065),vec2(.35,.265));
  float dBelly=abEll(q-vec2(-.10,-.05),vec2(.35,.23));
  float tPed;
  float dPed=abSegT(qw,vec2(-.16,-.01),vec2(-.76,.01),tPed)-mix(.172,.042,pow(max(tPed,1e-4),.85));
  float dTorso=abSmin(abSmin(dHead,dBelly,.14),dPed,.13);
  dTorso=abSmin(dTorso,abEll(q-vec2(.11,.295),vec2(.16,.062)),.075);
  dTorso=abSmin(dTorso,abEll(q-vec2(.22,.195),vec2(.11,.048)),.05);
  // Subtle sculpted cranial supra-orbital brow horns & dorsal spine ridges
#if HD>=2
  float dBrowSpine=abSeg(q,vec2(.14,.255),vec2(.05,.355))-.016;
  float dDorsSpine=abSeg(qw,vec2(-.14,.215),vec2(-.24,.305))-.014;
  dTorso=abSmin(dTorso,min(dBrowSpine,dDorsSpine),.026);
#endif

  vec2 jawPivot=vec2(.04,-.085);
  float jawAng=.14+.76*jaw;
  float cj=cos(jawAng),sj=sin(jawAng);
  vec2 qj=q-jawPivot;
  vec2 qJaw=vec2(qj.x*cj-qj.y*sj,qj.x*sj+qj.y*cj);
  float tJ;
  float dLowerJaw=abArc(qJaw,vec2(0.,0.),vec2(.22,-.038),vec2(.44,.070),tJ)-mix(.090,.032,pow(max(tJ,1e-4),.85));

  vec2 qUpper=q-jawPivot;
  float mouthUpperY=.055+.125*jaw+.07*qUpper.x-.12*qUpper.x*qUpper.x;
  float jawLipY=-.025*sin(clamp(qJaw.x/.43,0.,1.)*PI)+.042*clamp(qJaw.x/.43,0.,1.)+.032;
  float dMouthCavity=max(max(qUpper.y-mouthUpperY,jawLipY-qJaw.y),max(.01-qUpper.x,qUpper.x-.47));
  float inMouth=clamp(.5-dMouthCavity/max(aa,1e-5),0.,1.)*step(.02,qUpper.x);

  float dBodyCarved=max(dTorso,-dMouthCavity);
  float dBody=abSmin(dBodyCarved,dLowerJaw,.032);
  float bodyIn=clamp(.5-dBody/max(aa,1e-5),0.,1.);

  {
    float mMask=inMouth*(1.-step(.99,bodyIn));
    float throatDepth=clamp((.43-qUpper.x)/.43,0.,1.);
    vec3 throatCol=vec3(.006,.003,.020)+mix(cNeon,cLure,.55)*exp(-throatDepth*2.0)*(.20+.68*jaw+1.35*chomp)
                  +lureCol*exp(-dLure*2.4)*(.30+.44*jaw);
    em=mix(em,throatCol,mMask);
    cov=max(cov,mMask*.95);
  }

  float fangMask=0.,fangTip=0.;
  {
    float inFZone=step(.06,qUpper.x)*step(qUpper.x,.55)*step(abs(qUpper.y),.46);
    float fiU=clamp(floor((qUpper.x-.067)/.066),0.,5.),fnU=fiU/5.;
    float fxU=.10+.066*fiU,uLipY=.055+.125*jaw+.07*fxU-.12*fxU*fxU;
    vec2 bU=jawPivot+vec2(fxU,uLipY-.004);
    float flU=(.034+.060*pow(max(fnU,1e-4),.85)*(.78+.22*sin(fiU*2.3)))*(.80+.28*jaw);
    float ftU,ftL;
    float dfU=abSegT(q,bU,bU+vec2(-.040,-flU),ftU)-mix(.012,.0014,pow(max(ftU,1e-4),.62));
    float fiL=clamp(floor((qJaw.x-.056)/.068),0.,5.),fnL=fiL/5.;
    float fxL=.09+.068*fiL,lLipY=-.025*sin(clamp(fxL/.43,0.,1.)*PI)+.042*clamp(fxL/.43,0.,1.)+.032;
    vec2 bL=vec2(fxL,lLipY);
    float flL=.040+.088*pow(max(fnL,1e-4),1.25)*(.84+.16*cos(fiL*2.7));
    float dfL=abSegT(qJaw,bL,bL+vec2(-.046,flL),ftL)-mix(.013,.0014,pow(max(ftL,1e-4),.62));
    fangMask=clamp(.5-min(dfU,dfL)/max(aa,1e-5),0.,1.)*inFZone;
    fangTip=mix(ftL,ftU,step(dfU,dfL));
  }

  if(bodyIn>.001){
    float depthN=clamp(-dBody/.25,0.,1.);
    float hz=sqrt(max(.02,1.-(1.-depthN)*(1.-depthN)));
    vec2 gCenter=normalize(q-vec2(-.05,.02)+vec2(1e-4));
    // Sculpted 3D micro-ridge normal perturbation along dorsal spine & cheek crest
    float dorsalBump=0.;
#if HD>=2
    dorsalBump=exp(-pow((qw.y-.19)/.06,2.))*sin(qw.x*26.)*.14;
#endif
    vec3 N=normalize(vec3(gCenter*(1.-depthN*.78)+vec2(0.,dorsalBump),max(hz,.22)));

    vec3 Lvec=vec3(lurePos-q,.30-hz*.18);
    float Ldist=length(Lvec);
    vec3 Ldir=Lvec/max(Ldist,1e-4);
    float atten=1./(1.+2.4*Ldist*Ldist);
    float diffLure=max(0.,dot(N,Ldir)*.74+.26);
    vec3 Hvec=normalize(Ldir+vec3(0.,0.,1.));
    float specLure=pow(max(dot(N,Hvec),0.),26.)*atten;

    float fres=pow(max(1.-clamp(N.z,0.,1.),1e-4),2.2);
    float topRim=smoothstep(-.2,.85,N.y)*fres;

    vec3 skinBase=mix(vec3(.008,.013,.038),cRim*.20,.28*hz);
    float lace=0.;
#if HD>=2
    lace=abLace(qw*4.8,aa*4.8);
#endif
    vec3 lit=skinBase*(.46+.54*hz)
      +mix(cRim,cNeon,.5)*lace*(.24+.54*uB1.z+.46*chomp)
      +lureCol*diffLure*atten*(.74+.56*lurePulse)
      +mix(lureCol,vec3(1.),.58)*specLure*(1.12+.88*lurePulse)
      +cRim*topRim*(.80+.68*uB2.z+.48*uB1.x)
      +mix(cNeon,cRim,.4)*fres*(.28+.44*uB1.y);

    // Intricate curved operculum gill-plate & glowing bioluminescent cheek filigree
    float gillR=length(q-vec2(.14,-.02));
    float gillSlits=0.;
#if HD>=2
    gillSlits=abHair(abs(fract((gillR-.155)*34.)-.5)/34.,.0055,aa)
      *step(.14,gillR)*step(gillR,.23)*step(q.x,.04)*step(-.13,q.y)*step(q.y,.12);
#endif
    float opercRim=abHair(abs(gillR-.215),.0065,aa)*step(q.x,.05)*step(-.14,q.y)*step(q.y,.14);
    float cheekFil=0.;
#if HD>=2
    cheekFil=abHair(abs(sin((q.x-.12)*38.+sin(q.y*30.)*1.6))*.024,.0048,aa)
      *smoothstep(.16,.04,length(q-vec2(.12,.02)))*smoothstep(.048,.012,aa);
#endif
    lit+=mix(cRim,cHat,.45)*(gillSlits+opercRim*.75)*(.88+2.4*uB1.y+1.35*uB1.x+1.70*chomp);
    lit+=mix(cNeon,lureCol,.52)*cheekFil*(.55+1.45*uB1.z+1.25*jaw);

    // 3D dorsal spine-ridge glowing catchlight studs running along the upper spine
    float dStudPhase=qw.x*11.5;
    float dStud=0.;
#if HD>=2
    dStud=abDot(length(vec2((fract(dStudPhase+.5)-.5)/11.5,qw.y-(.20-.06*qw.x))),.010,aa)
      *smoothstep(.10,-.06,qw.x)*smoothstep(-.68,-.48,qw.x);
#endif
    lit+=mix(lureCol,cRim,.45)*dStud*(.75+1.8*abHat+1.2*uB2.z);

    float latY=.028+.068*sin(qw.x*3.9+1.0);
    float latLine=abHair(abs(qw.y-latY),.009,aa)*smoothstep(.24,.06,qw.x)*smoothstep(-.76,-.52,qw.x);
    float spots=0.;
#if HD>=2
    float spPhase=qw.x*13.5;
    float spIdx=floor(spPhase+.5);
    float spOff=.058*sin(spIdx*2.3);
    float dSpot=length(vec2((fract(spPhase+.5)-.5)/13.5,qw.y-(latY+spOff)));
    spots=abDot(dSpot,.013,aa)*smoothstep(.20,.02,qw.x)*smoothstep(-.74,-.52,qw.x);
#endif
    float latWave=.5+.5*cos(qw.x*9.5+abTp*3.6);latWave*=latWave;
    float kWave=exp(-pow((qw.x-(.35-abAge*2.6))*3.6,2.))*abBeat*step(0.,abAge);
    float chompSurge=chomp*exp(-pow((qw.x-(.35-(1.-chomp)*1.3))*3.0,2.));

    lit+=cNeon*latLine*(.82+2.1*uB1.z+1.40*latWave*uB1.w+2.5*kWave+1.85*chompSurge);
    lit+=mix(cHat,cLure,.45)*spots*(.68+3.3*abHat+2.0*uHit+2.4*kWave);
    lit+=cLure*exp(-dot(q-vec2(-.08,-.06),q-vec2(-.08,-.06))*11.)*(.20*uB1.x+.78*chomp);
    lit+=mix(cRim,lureCol,atten*.75)*abHair(abs(dBody),.0085,aa)*(.66+.76*uB2.z+1.0*uHit+.78*chomp);

    // Abyssal wet-cornea predatory eye with layered glowing iris & dual catchlights
    vec2 eyePos=vec2(.198,.125);
    float dEye=length(q-eyePos);
    float eyeSocket=clamp(.5-(dEye-.068)/max(aa,1e-5),0.,1.);
    float eyeBall=clamp(.5-(dEye-.053)/max(aa,1e-5),0.,1.);
    float irisOuter=abLine(abs(dEye-.039),.010,aa);
    float irisInner=abLine(abs(dEye-.024),.006,aa);
    float pupil=clamp(.5-(dEye-.019)/max(aa,1e-5),0.,1.);
    float catchlight=abDot(length(q-(eyePos+vec2(.017,.015))),.010,aa);
    float catch2=0.;
#if HD>=2
    catch2=abDot(length(q-(eyePos+vec2(-.016,-.014))),.0055,aa);
#endif
    vec3 eyeCol=vec3(.004,.008,.022)+mix(cLure,cHat,.35)*irisOuter*(1.35+1.42*uB1.z+1.62*uHit+1.82*jaw)+cNeon*irisInner*(.95+1.30*abHat);
    eyeCol=mix(eyeCol,vec3(.002,.003,.008),pupil*.96)+vec3(1.,.98,.92)*catchlight*2.15+lureCol*catch2*1.35;
    lit=mix(lit,lit*.20,eyeSocket*.78);
    lit=mix(lit,eyeCol,eyeBall);

    em=mix(em,lit,bodyIn);
    cov=max(cov,bodyIn*.97);
  }

  // Translucent glassy bioluminescent fangs (brighter toward razor tips, refracting the esca glow!)
  vec3 fangCol=mix(vec3(.78,.95,1.),lureCol,.36+.34*fangTip)*(.86+.68*lurePulse+1.10*uHit+1.30*jaw);
  em=mix(em,fangCol,fangMask*.95);
  cov=max(cov,fangMask*.95);

#if HD>=2
  // Scalloped iridescent pectoral fin with pearl-tipped rays
  vec2 pq=q-vec2(-.04,-.065);
  float flap=-.38+.36*sin(swimPh*1.45)+.20*abPulse;
  float cf=cos(flap),sf=sin(flap);
  pq=vec2(pq.x*cf+pq.y*sf,-pq.x*sf+pq.y*cf);
  float pAng=atan(pq.y,pq.x+.02+1e-6);
  float dPec=abEll(pq-vec2(-.095,0.),vec2(.146,.072*(1.-.08*abs(sin(pAng*6.)))));
  float pecIn=clamp(.5-dPec/max(aa,1e-5),0.,1.);
  {
    float pCell=fract(pAng*10.)-.5;
    float pray=abHair(abs(pCell)/10.,.0048,aa);
    float pPearl=0.;
#if HD>=2
    pPearl=abDot(length(vec2(pCell/10.,dPec+.009)),.009,aa)*step(-.025,dPec)*step(dPec,.018);
#endif
    vec3 pecCol=mix(cRim,cNeon,.5)*(.22+.44*uB1.z)+cHat*pray*(.60+2.05*abHat+1.12*uHit);
    em=mix(em,em*.50+pecCol,pecIn*.72)+cRim*abHair(abs(dPec),.0065,aa)*(.68+.95*abHat)
       +mix(lureCol,vec3(1.),.45)*pPearl*(.90+1.8*abHat);
    cov=max(cov,pecIn*.56);
  }
#endif

  // Flexing organic illicium fishing rod with luminous neural pulses racing toward the esca
  float stalkT;
  float dStalk=abArc(q,vec2(.12,.26),vec2(.53,.50+.05*sin(swimPh*.85)),lurePos,stalkT);
  float stalkCov=abLine(dStalk,mix(.016,.0065,stalkT),aa);
  float rodRun=exp(-pow((stalkT-fract(abHP*1.25+abT*.48))*5.2,2.));
  vec3 rodCol=mix(cRim,lureCol,stalkT*.80)*(.70+.78*uB1.z+2.25*rodRun*(.48+abHat+abPulse));
  em=mix(em,rodCol,stalkCov*.92);
  cov=max(cov,stalkCov*.88);

  // Sculpted 3D translucent glass esca lantern bulb + internal plasma filament + wispy trailing esca tendrils
  vec2 lq=q-lurePos;
  if(length(lq)<.48){
    float aLq=atan(lq.y,lq.x+1e-6);
#if HD>=2
    // Primary glowing lower esca filaments (5 gracefully undulating tendrils)
    float ft=clamp(floor((aLq+2.46)/.42),0.,4.);
    float ang=-2.25+.42*ft+.16*sin(swimPh*1.65+ft*1.7);
    vec2 dirT=vec2(cos(ang),sin(ang)),perT=vec2(-dirT.y,dirT.x);
    float along=dot(lq,dirT),len=.19+.062*sin(ft*2.3);
    float inTen=step(0.,along)*step(along,len);
    float s0=clamp(along/max(len,.01),0.,1.);
    float wv=dot(lq,perT)-.024*s0*sin(along*28.-swimPh*3.1+ft*2.);
    float tc=abHair(abs(wv),.0062*(1.-.65*s0),aa)*inTen;
    float tPearl=abDot(length(lq-dirT*len),.011,aa);
    em+=mix(lureCol,cHat,s0)*tc*(1.-.64*s0)*(.95+2.15*abHat+1.45*uHit+1.10*chomp)
       +vec3(1.,.96,.84)*tPearl*(.72+1.65*abHat+1.2*uHit);

    // Secondary delicate wispy trailing esca streamer tendrils sweeping backward in the anglerfish wake
    float trX=-lq.x;
    float trS=clamp(trX/.34,0.,1.);
    float inTr=step(.04,trX)*step(trX,.34);
    float wTr1=lq.y-(.035*sin(trX*18.-swimPh*2.8)+.042*trS);
    float wTr2=lq.y-(-.032*cos(trX*16.-swimPh*2.5+1.1)-.038*trS);
    float wisps=0.;
#if HD>=2
    wisps=(abHair(abs(wTr1),.0048*(1.-.6*trS),aa)+abHair(abs(wTr2),.0045*(1.-.6*trS),aa))*inTr*(1.-.68*trS);
#endif
    em+=mix(lureCol,cNeon,.42)*wisps*(.78+1.65*abHat+1.1*uB1.z+.95*chomp);
#endif

    // 3D blown-glass lantern bulb capsule + glossy refraction highlight + orbiting bioluminescent spores
    float lanternRing=abHair(abs(dLure-.082),.007,aa)*(.68+1.10*uB1.z+1.40*uHit);
    float bulb=clamp(.5-(dLure-.060)/max(aa,1e-5),0.,1.);
    float bulbRn=clamp(dLure/.060,0.,1.);
    float bulbFres=pow(max(bulbRn,1e-4),2.2);
    float bulbSpec=abDot(length(lq-vec2(-.020,.022)),.012,aa);
    float core=abDot(dLure,.030*(1.+.26*abPulse+.36*uHit),aa);
#if HD>=2
    float orbA=aLq-abT*2.3;
    float snapA=floor(orbA*5./TAU+.5)*TAU/5.+abT*2.3;
    float orbR=.122+.018*sin(snapA*3.+abT*2.1);
#endif
    float orbSpark=0.;
#if HD>=2
    orbSpark=abDot(length(lq-vec2(cos(snapA),sin(snapA))*orbR),.0115,aa)*(.65+1.95*abHat+1.3*uHit);
#endif
    em+=lureCol*(bulb*(.52+.44*lurePulse+bulbFres*.55)+lanternRing)
       +mix(cHat,vec3(1.),.45)*orbSpark
       +vec3(1.,.98,.90)*(core*(1.75+1.05*lurePulse)+bulbSpec*1.55);
    cov=max(cov,bulb*.70);
  }
  return vec4(em,clamp(cov,0.,.98));
}
#endif

/* ============================================================================
   5. NEON FISH (six species, one routine)
      0: Celestial Veil-Tail Betta    1: Imperial Moorish Idol Bannerfish
      2: Deep-Sea Dragonfish          3: Psychedelic Plume Lionfish
      4: Swirling Mandarinfish        5: Stained-Glass Butterfly Discus
   ============================================================================ */
vec4 abFish(vec2 f,float sp,float aa,float swimPh,vec3 cBody,vec3 cVeil,vec3 cSpark,float kickWave,vec3 lantGlow){
  float s0=step(abs(sp-0.),.5),s1=step(abs(sp-1.),.5),s2=step(abs(sp-2.),.5);
  float s3=step(abs(sp-3.),.5),s4=step(abs(sp-4.),.5),s5=step(abs(sp-5.),.5);

  float rear=smoothstep(.26,-1.22,f.x);
  float wave=(.050+.032*abPulse)*rear*rear*sin(f.x*6.0+swimPh)+.018*rear*rear*rear*sin(f.x*11.+swimPh*1.35);
  vec2 q=vec2(f.x,f.y-wave);

  vec2 fb=q-vec2(.09,0.);
  float bl=s0*.36+s1*.29+s2*.44+s3*.32+s4*.35+s5*.31;
  float bx=clamp(fb.x/max(bl,.01),-1.,1.);
  float noseT=smoothstep(1.,.48,bx);
  float tailT=mix(.24,1.08,smoothstep(-1.,.28,bx));
  float bhBase=s0*.135+s1*.265+s2*.102+s3*.158+s4*.155+s5*.250;
  float discShape=sqrt(max(.08,1.-bx*bx*.86))*(1.-.22*max(bx,0.));
  float bh=bhBase*mix(tailT*(.52+.48*noseT),discShape,s1+s5);
  float dB=abEll(fb,vec2(bl,max(bh,.024)));
  dB=mix(dB,abSmin(dB,abEll(q-vec2(.39,-.01),vec2(.11,.042)),.05),s1+s5);

  float tx0=-(s0*.19+s1*.16+s2*.29+s3*.18+s4*.20+s5*.17);
  float tLen=s0*1.04+s1*.56+s2*.60+s3*.58+s4*.56+s5*.52;
  float tx=clamp((tx0-q.x)/tLen,0.,1.);
  float tRuffle=1.+.10*sin(atan(q.y,max(tx0-q.x,.02))*14.+swimPh)*(s0+s3+s4);
  float outerH=(.032+(s0*.34+s1*.25+s2*.20+s3*.24+s4*.22+s5*.26)*pow(max(tx,1e-4),.62)*(1.-.15*tx*tx))*tRuffle;
  float yNorm=clamp(abs(q.y)/max(outerH,.01),0.,1.);
  float backCut=mix(.46+.54*pow(max(yNorm,1e-4),1.4),.90-.18*yNorm*yNorm,s3+s4+s5);
  float dFan=max(abs(q.y)-outerH,max(q.x-tx0,(tx0-tLen*backCut)-q.x));

  float tipC=.29*pow(max(tx,1e-4),.70)+.030*sin(tx*11.-swimPh);
  float veilEdge=s0*abHair(abs(abs(q.y)-tipC),.008*(1.-.52*tx),aa)*step(q.x,tx0)*step(-1.28,q.x)*smoothstep(1.02,.80,tx);

  float fx=clamp((.18-q.x)/.82,0.,1.);
  float sailH=(s0*.24+s1*.28+s2*.11+s3*.16+s4*.22+s5*.22)*sin(fx*PI)*pow(max(fx,1e-4),.42)*(1.+.10*sin(fx*18.-swimPh)*s0);
  float dDor=max(max(q.y-(bh*.74+sailH),bh*.62-q.y),max(q.x-.18,-.66-q.x));
  float dVen=max(max(-(bh*.72+sailH*.78)-q.y,q.y+bh*.62),max(q.x-.12,-.62-q.x));

  float dWhip=1e3;
#if HD>=2
  float wt=clamp((.06-q.x)/1.12,0.,1.);
  float wy=.25+.24*sin(wt*2.3)+.060*wt*sin(wt*7.5-swimPh*1.25);
  dWhip=max(abs(q.y-wy)-mix(.028,.004,wt),max(q.x-.06,-1.10-q.x))+(1.-s1)*1e3;
#endif

  float dPlume=1e3;
#if HD>=2
  if(s3>.5){
    vec2 lq=q-vec2(.04,.02);
    float lr=length(lq),la=atan(lq.y,lq.x+1e-6);
    float nPl=11.;
    float pCell=fract(la*nPl/TAU+.5)-.5;
    float pDist=abs(pCell)*TAU/nPl*lr;
    float pLen=.44+.12*sin(floor(la*nPl/TAU+.5)*2.4+swimPh*.4);
    float inArc=step(.10,lr)*step(lr,pLen)*step(.22,abs(la));
    float spW=mix(.026,.004,clamp((lr-.10)/max(pLen-.10,.05),0.,1.))*(1.+.28*sin(lr*42.));
    dPlume=max(pDist-spW,max(.10-lr,lr-pLen))+(1.-inArc)*1e3;
  }
#endif

  float dBarb=1e3;
#if HD>=2
  dBarb=abSeg(q,vec2(.44,-.06),vec2(.52,-.24+.03*sin(swimPh)))-.008+(1.-s2)*1e3;
#endif

  float dVeil=min(min(dFan,min(dDor,dVen)),min(dWhip,min(dPlume,dBarb)));

  float bodyIn=clamp(.5-dB/max(aa,1e-5),0.,1.);
  float veilIn=clamp(.5-dVeil/max(aa,1e-5),0.,1.)*(1.-bodyIn);
  vec3 em=vec3(0.);float cov=0.;

  float boxFade=smoothstep(1.,.48,max(abs(f.x)/1.44,abs(f.y)/.68));
  float wakeM=0.;
#if HD>=2
  wakeM=exp(-abs(q.y)*12.)*smoothstep(-.25,-.95,q.x)*smoothstep(-1.42,-1.0,q.x)*boxFade;
#endif
  em+=mix(cVeil,cSpark,.5)*wakeM*(.16+.34*abHat+.26*uB1.z)*(1.-bodyIn);

  if(veilIn>.001||veilEdge>.001){
    float tailFade=smoothstep(-1.26,-.16,q.x);
    float angRay=atan(q.y,q.x+.10+1e-6);
    float rays=abHair(abs(fract(angRay*18.)-.5)/18.,.0042,aa);
    float lionBands=mix(1.,.22+1.45*step(.5,fract(length(q-vec2(.04,.02))*18.)),s3);
    float edge=abHair(abs(dVeil),.009,aa)*(1.-bodyIn);
    vec3 vc=mix(cVeil,cSpark,clamp((-.18-q.x)*.9,0.,1.));
    em+=(vc*lionBands*(.30+.40*uB1.z+.50*kickWave+rays*(.56+2.2*abHat+.95*uB2.w+.90*uHit))+lantGlow*.52)*veilIn*(.50+.50*tailFade);
    em+=mix(vc,cSpark,.45)*(edge+veilEdge*.95)*(.80+1.75*abHat+1.30*uHit+.90*kickWave);
    cov=max(cov,veilIn*.62);
  }

  if(bodyIn>.001){
    float h3=sqrt(max(.03,1.-pow(clamp(1.+dB/max(bh,.035),0.,1.),2.)));
    float top=smoothstep(-.85,.95,q.y/max(bh,.02));
    float spec=pow(max(h3*.75+top*.35,0.),14.);
    vec3 bc=mix(vec3(.004,.006,.022),cBody*(.24+.48*top+.40*h3),.20+.80*h3)+cVeil*(1.-top)*.22;
    bc+=mix(cBody,cSpark,.55)*kickWave*(.52+.34*h3)+mix(cBody,vec3(1.),.44)*spec*.34+lantGlow*(.42+.75*h3+.65*spec);

    float scPat=0.;
#if HD>=2
    scPat=abHair(abs(sin(fb.x*32.+fb.y*16.)*sin(fb.x*32.-fb.y*16.))*.04,.005,aa)*smoothstep(.05,.014,aa);
#endif
    bc+=mix(cVeil,cSpark,.55)*scPat*(.28+.62*uB2.z+.50*abHat);

    float stripe=abHair(abs(q.y-.01-.018*sin(bx*2.6)),.020,aa)*smoothstep(.94,.52,abs(bx))*s0;
    float zebra=abLine(abs(fract(q.x*4.8+.25)-.5)/4.8,.054,aa)*s1;
    float phx=fract(q.x*15.+.5)-.5;
    float phot=abDot(length(vec2(phx/15.,q.y+bh*.46)),.020,aa)*step(abs(fb.x),.36)*s2;
    float headLamp=0.;
#if HD>=2
    headLamp=abDot(length(q-vec2(.44,.01)),.038,aa)*s2;
#endif
    float tiger=abLine(abs(fract(q.x*9.5)-.5)/9.5,.024,aa)*s3;
    float paisley=0.,facet=0.;
#if HD>=2
    paisley=abHair(abs(sin(fb.x*16.+2.2*sin(fb.y*18.+abTp*.5))+sin(fb.y*16.-1.8*cos(fb.x*14.)))*.04,.010,aa)*s4;
    facet=abHair(abs(fract(length(fb*vec2(1.,1.35))*7.2-abTp*.4)-.5)/7.2,.012,aa)*s5;
#endif
    float dOc=length(fb-vec2(-.16,.07));
    float ocellusRing=0.;
#if HD>=2
    ocellusRing=abLine(abs(dOc-.058),.013,aa)*s5;
#endif
    float ocellusCore=abDot(dOc,.042,aa)*s5;

    bc+=mix(cVeil,cSpark,.52)*(stripe+paisley*1.35+facet*1.15)*(1.15+2.15*uB1.z+1.20*uB1.w+1.50*kickWave+1.20*uHit);
    bc=mix(bc,vec3(.006,.005,.020)+cVeil*(1.10+1.90*uB1.z+1.30*uHit),zebra*.90);
    bc=mix(bc,vec3(.010,.005,.022)+cSpark*(1.00+1.60*uB1.z),tiger*.85);
    bc=mix(bc,vec3(.005,.004,.018),ocellusCore*.94);
    bc+=mix(cSpark,vec3(1.,.86,.25),.55)*ocellusRing*(1.35+1.80*abHat+1.45*uHit);
    bc+=mix(cSpark,vec3(1.,.95,.70),.32)*(phot*(.94+3.4*abHat+2.5*uHit)+headLamp*(1.42+1.60*uB2.z+1.35*uHit));

#if HD>=2
    vec2 pp=fb-vec2(.04,-.03);
    float pfA=-.35+.32*sin(swimPh*1.5);
    pp=vec2(pp.x*cos(pfA)+pp.y*sin(pfA),-pp.x*sin(pfA)+pp.y*cos(pfA));
    float pec=clamp(.5-abEll(pp-vec2(-.055,0.),vec2(.085,.040))/max(aa,1e-5),0.,1.);
    bc=mix(bc,bc*.42+mix(cVeil,cSpark,.58)*(.62+.88*abHat),pec*.72);
#endif

    float farBoost=smoothstep(.045,.11,aa);
    bc+=cBody*abHair(abs(dB),.011,aa)*(1.02+.92*uB2.z+1.30*uHit+.82*kickWave+farBoost*.82);
    bc+=cVeil*farBoost*top*(.26+.48*kickWave+.40*abHat);
    float eyeX=.09+bl*.64;
    float ed=length(q-vec2(eyeX,.025+bh*.14));
    bc=mix(bc,vec3(.006,.012,.030),abDot(ed,.025,aa)*.95);
    bc+=mix(cSpark,vec3(1.),.4)*abHair(abs(ed-.027),.0055,aa)*1.0+vec3(1.)*abDot(length(q-vec2(eyeX+.007,.031+bh*.14)),.007,aa)*1.3;
    em=mix(em,bc,bodyIn);
    cov=max(cov,bodyIn*.94);
  }
  return vec4(em,clamp(cov,0.,.96));
}

/* ============================================================================
   6. SEA TURTLE
   ============================================================================ */
float abHydroWing(vec2 q,vec2 root,float ang,float len,float wid,float arch){
  float c=cos(ang),s=sin(ang);
  vec2 r=q-root;
  vec2 p=vec2(r.x*c+r.y*s,-r.x*s+r.y*c);
  float t=clamp(p.x/max(len,1e-4),0.,1.);
  float curve=arch*sin(t*PI*.88)*len;
  float chord=wid*pow(t+.08,.36)*pow(max(1.-t,1e-4),.62)*1.42;
  return max(abs(p.y-curve)-chord,max(-p.x,p.x-len));
}

vec4 abSeaTurtle(vec2 q,float aa,float st,vec3 cRim,vec3 cVein,vec3 cGlow){
  vec3 em=vec3(0.);float cov=0.;
  float nearAng=-2.66+.38*st;
  float farAng=-2.40+.44*st;
  float fore=.88+.14*cos(st*1.3);

#if HD>=2
  float dFar=abHydroWing(q,vec2(.30,.06),farAng,.78*fore,.145,.16);
  float cFar=clamp(.5-dFar/max(aa,1e-5),0.,1.);
  vec3 fSkin=mix(vec3(.008,.040,.062),cRim*.30,.46)+cRim*abHair(abs(dFar),.010,aa)*.45;
  em=mix(em,fSkin,cFar);
  cov=max(cov,cFar*.85);
#endif

  float dRear=abHydroWing(q,vec2(-.72,-.05),-2.88+.14*st,.42,.095,.05);
  float x01=clamp((q.x+.94)/1.82,0.,1.);
  float topProfile=.30*pow(max(sin(x01*PI),1e-4),.76)*(.84+.30*x01);
  float botProfile=-.10*pow(max(sin(x01*PI),1e-4),.65);
  float dShell=max(max(q.y-topProfile,botProfile-q.y),max(-.94-q.x,q.x-.88));
  dShell=abSmin(dShell,abEll(q-vec2(-.02,.04),vec2(.88,.24)),.08);
  dShell=max(dShell,botProfile-.03-q.y);

  float tN;
  float dNeck=abSegT(q,vec2(.72,-.005),vec2(1.04,.05),tN)-mix(.098,.074,tN);
  float dHead=abEll(q-vec2(1.18,.060),vec2(.205,.108));
  float dHeadAll=abSmin(dNeck,dHead,.064);

  float cRear=clamp(.5-dRear/max(aa,1e-5),0.,1.);
  float cShell=clamp(.5-dShell/max(aa,1e-5),0.,1.);
  float cHead=clamp(.5-dHeadAll/max(aa,1e-5),0.,1.)*(1.-cShell);

  vec3 rCol=mix(vec3(.010,.048,.068),cRim*.36,.38)+cRim*abHair(abs(dRear),.009,aa)*.48;
  em=mix(em,rCol,cRear);cov=max(cov,cRear*.88);

  float caust=0.;
#if HD>=2
  caust=pow(max(.5+.5*sin(q.x*11.+sin(q.y*13.+abT*.85))*sin(q.y*12.-abT*.65),1e-4),2.8);
#endif

  if(cHead>.001){
    float hTop=smoothstep(-.07,.15,q.y);
    float scV=0.;
#if HD>=2
    scV=abHair(abs(sin(q.x*38.)*sin(q.y*38.))*.04,.005,aa)*smoothstep(.04,.012,aa);
#endif
    vec3 hd=mix(vec3(.022,.112,.148),cRim*.65,.40+.48*hTop)
      +cRim*caust*hTop*.24
      +cVein*scV*.46
      +cRim*abHair(abs(dHeadAll),.011,aa)*(.70+.78*hTop+.68*uB2.z);
    float ed=length(q-vec2(1.25,.082));
    hd=mix(hd,vec3(.004,.008,.018),abDot(ed,.031,aa)*.95)
      +cVein*abHair(abs(ed-.033),.0055,aa)*.90
      +vec3(.92,.99,1.)*abDot(length(q-vec2(1.262,.094)),.010,aa)*1.85;
    em=mix(em,hd,cHead);cov=max(cov,cHead*.95);
  }
  if(cShell>.001){
    float vDom=clamp((q.y-botProfile)/max(topProfile-botProfile,.05),0.,1.);
    float h3=sqrt(max(.04,1.-pow(clamp(1.+dShell/.23,0.,1.),2.)));
    float fres=pow(1.-h3,2.);
    float spec=pow(max(h3*.70+vDom*.45,0.),14.);
    // the plates: a hex lattice bent over the dome and warped so the plates differ in size, big down the ridge
    vec2 hexUV=vec2(q.x*3.7,asin(clamp(vDom*1.7-.75,-1.,1.))*2.3);
    hexUV+=vec2(.28*sin(hexUV.y*1.1+q.x*2.),.22*sin(hexUV.x*.9+1.3));
    hexUV.x*=mix(.62,1.,smoothstep(.35,.9,abs(q.x)));
    vec2 hx=abHex(hexUV);
    float vein=abHair(abs(hx.x),.015,aa*3.4)*smoothstep(.07,.24,vDom);
    float innerRing=0.;
#if HD>=2
    innerRing=abHair(abs(hx.x-.16),.012,aa*3.4)*smoothstep(.12,.32,vDom);
#endif
    float midWave=.5+.5*cos(q.x*5.2-abTp*2.6+hx.y*4.);midWave*=midWave;
    vec3 jewel=abFlowCol(hx.y*.45+.45+abT*.02);
    vec3 sh=mix(vec3(.008,.036,.060),mix(vec3(.02,.30,.36),jewel*.52,.50),vDom*.75+.25*h3);
    sh+=cRim*caust*smoothstep(.20,.92,vDom)*(.30+.28*uB2.z)+mix(cRim,vec3(1.),.5)*spec*.28;
    sh+=jewel*innerRing*(.44+1.20*uB1.z*midWave+.70*uB1.w);
    sh+=cVein*vein*(.68+1.70*uB1.z*midWave+.84*uB1.w+1.20*uHit);
    sh+=cRim*abHair(abs(dShell),.012,aa)*(.68+1.22*vDom)*(.74+.82*uB2.z+.96*uHit);
    sh+=cRim*fres*smoothstep(.18,.9,vDom)*(.46+.56*uB2.z);
    sh+=cGlow*smoothstep(.24,0.,vDom)*(.20+.44*uB1.y);
    em=mix(em,sh,cShell);cov=max(cov,cShell*.96);
  }

  float dNear=abHydroWing(q,vec2(.35,-.02),nearAng,1.02*fore,.172,.18);
  float cNear=clamp(.5-dNear/max(aa,1e-5),0.,1.);
  if(cNear>.001){
    float h3f=sqrt(max(.06,1.-pow(clamp(1.+dNear/.15,0.,1.),2.)));
    float scLine=0.;
#if HD>=2
    scLine=abHair(abs(sin(q.x*28.+q.y*12.)*cos(q.y*26.-q.x*10.))*.04,.005,aa)*smoothstep(.048,.012,aa);
#endif
    float fRim=abHair(abs(dNear),.011,aa);
    float shJoint=smoothstep(.0,.14,length(q-vec2(.35,-.02)));
    vec3 flCol=mix(vec3(.010,.054,.078),vec3(.04,.38,.48),.40+.44*h3f)*(.62+.38*shJoint);
    flCol+=cRim*caust*h3f*.26;
    flCol+=cVein*scLine*(.38+.92*uB1.z+.64*abHat);
    flCol+=cRim*fRim*(.86+.92*uB2.z+1.08*uHit)+cGlow*(.08+.22*uB1.y);
    em=mix(em,flCol,cNear);cov=max(cov,cNear*.96);
  }

#if HD>=2
  vec2 tipN=vec2(.35,-.02)+vec2(cos(nearAng),sin(nearAng))*.95*fore;
  vec2 tipF=vec2(.30,.06)+vec2(cos(farAng),sin(farAng))*.72*fore;
  float dW1=abSeg(q,tipN,tipN-vec2(.66,.06*sin(abT*3.)));
  float dW2=abSeg(q,tipF,tipF-vec2(.52,-.05*sin(abT*3.+1.2)));
  float tBox=smoothstep(1.,.55,max(abs(q.x)/2.18,abs(q.y)/1.45));
  em+=mix(cRim,cVein,.38)*(exp(-dW1*16.)+.65*exp(-dW2*18.))*tBox*(.20+.40*abHat+.26*uB2.z)*(1.-cov);
#endif

  return vec4(em,clamp(cov,0.,1.));
}

/* ============================================================================
   7. GLASS JELLIES (bell jellies and the comb jelly)
      - Traveling neuromuscular contraction wave from apex down to bell rim
      - Lower margin curls smoothly INWARD on jet stroke, unfurls gracefully
        wide open during 68% passive elastic mesogleal recoil!
      - Luminous toroidal PER vortex ring pulsing smoothly behind the rim
      - Phase-lagged hydrodynamic tentacles & billowing silky oral veils
      0: Crystal Moon Bell          1: Golden Lion's Mane (Dense Filaments)
      2: Deep-Sea Crown Atolla      3: Prismatic Rainbow Comb Ctenophore
   ============================================================================ */
vec4 abJelly(vec2 q,float sp,float h,float jPh,float jAmp){
  float aa=abAA;
  vec4 o=vec4(equal(vec4(sp),vec4(0.,1.,2.,3.)));
  vec3 em=vec3(0.);float al=0.;
  float sharp=smoothstep(.06,.018,aa);

  // Traveling contraction wave phases along the medusa bell (apex leads, lower margin lags by 0.16 cycle!)
  float cApex=abJellyWave(jPh)*jAmp;
  float cRim=abJellyWave(fract(jPh-.16))*jAmp;
  float recoil=clamp(1.-cRim,0.,1.);

  if(o.w<.5){
    // Volume-conserving dome elongation + traveling inward margin tuck
    float W0=dot(o.xyz,vec3(1.04,1.16,.88))*(1.-.13*cApex);
    float H=dot(o.xyz,vec3(.58,.50,.86))*(1.+.22*cApex-.05*cRim);
    float E=W0*dot(o.xyz,vec3(.17,.15,.20))*(1.-.30*cRim);

    // Scalloped margin lappets gently fluttering along the lower rim
    float lappet=.026*cos(q.x/max(W0,.05)*12.+abSpin*1.6+jPh*TAU)*smoothstep(.26,-.06,q.y)*step(abs(q.x),W0*1.16);
    vec2 qb=vec2(q.x,q.y-lappet);

    // Coordinate-space traveling-wave bell skirt deformation:
    // Relaxed bell flares gracefully outward (+0.11); contracting margin curls smoothly INWARD (-0.36)
    float ynRaw=clamp(qb.y/max(H,.04),0.,1.);
    float cLocal=abJellyWave(fract(jPh-(1.-ynRaw)*.16))*jAmp;
    float skirtFactor=max(1.+(.11-.36*cLocal)*pow(max(1.-ynRaw,1e-4),1.55),.48);
    float wMargin=W0*max(1.+(.11-.36*cRim),.48);
    vec2 qDef=vec2(qb.x/skirtFactor,qb.y);

    float dD=max(abEll(qDef,vec2(W0,H)),-qb.y);
    float dM=abEll(qb,vec2(wMargin,E));
    float dB=min(dD,dM);
    float inb=clamp(.5-dB/max(aa,1e-5),0.,1.),up=inb*step(0.,qb.y);
    float yn=ynRaw;
    float hw=max(W0*skirtFactor*sqrt(max(1.-yn*yn,0.)),.03);
    float xn=clamp(qb.x/hw,-1.,1.),pf=asin(xn);
    float k0=min(length(qDef/vec2(W0,H)),1.);
    float fres=1.-sqrt(max(1.-k0*k0,0.));

    // Subtle luminous toroidal PER vortex ring expelled below the rim during jet & recoil
    float vAge=fract(jPh-.30);
#if HD>=2
    if(vAge<.68&&q.y<.0&&q.y>-1.65){
      float vEnv=sin(clamp(vAge/.68,0.,1.)*PI)*(1.-vAge)*jAmp;
      float vY=-E-.14-vAge*1.08;
      float vRx=W0*(.60+.54*vAge),vRy=max(E*(.95+.55*vAge),.06);
      float dVort=abs(abEll(q-vec2(0.,vY),vec2(vRx,vRy)));
      float vGlow=exp(-dVort*18.)*vEnv;
      em+=mix(abC1,abC4,.45)*vGlow*(.22+.18*uB1.z+.16*abSoft);
    }
#endif

    // Blown-glass 3D translucent mesogleal dome (refractive cavity, subsurface rim dispersion & dual glass highlights!)
    float subBell=0.;
#if HD>=2
    subBell=clamp(.5-max(abEll(qDef-vec2(0.,.045),vec2(W0*.80,H*.74)),-qb.y)/max(aa,1e-5),0.,1.);
#endif
    vec2 gH1=(qDef-vec2(-W0*.36,H*.64))/vec2(W0*.25,H*.16);
    vec2 gH2=(qDef-vec2(W0*.42,H*.36))/vec2(W0*.16,H*.24);
    float glassSpec=exp(-dot(gH1,gH1)*3.8)*up;
    float glassSpec2=0.;
#if HD>=2
    glassSpec2=exp(-dot(gH2,gH2)*4.4)*up*.48;
#endif
    vec3 bellTint=mix(abC1,abC2,yn*.62+.22*o.y);
    vec3 rimDisp=mix(abC1,abC4,.38*pow(max(fres,1e-4),1.8));
    em+=bellTint*up*(.028+.54*pow(max(fres,1e-4),2.3)+.075*yn)*(.74+.38*abSoft);
    em+=mix(abC3,abC2,.44)*subBell*(.062+.16*uB1.z+.18*cApex)*smoothstep(.92,.18,k0);
    em+=mix(vec3(1.),abC1,.22)*(glassSpec+glassSpec2)*(.6+1.5*uB2.z+.74*abHat);
    al=inb*(.18+.54*pow(max(fres,1e-4),1.55));

    em+=rimDisp*abHair(abs(dD),.009,aa)*step(-.02,qb.y)*(.8+.68*cApex+.48*abSnW+1.2*uB2.z);
    float lip=abHair(abs(dM),.011,aa);
    em+=mix(abC1,abC4,.42)*lip*mix(.28,1.,step(qb.y,0.))*(.74+.88*cRim+.58*uHit);

    // Atolla Crown Jelly (o.z) rotating coronal alarm ring
    if(o.z>.5){
      float cRing=abLine(abs(qb.y-H*.52),.017,aa)*up;
      float alarm=.5+.5*cos(pf*8.-abHP*TAU*2.);alarm*=alarm;alarm*=alarm;
      em+=mix(abC4,vec3(1.,.26,.44),.5)*cRing*(.65+2.5*alarm*(abHat+uHit+.4));
    }

    // Fine dendritic gastrovascular radial canals pulsing outward along the contracting bell
    float nC=dot(o.xyz,vec3(16.,12.,14.));
    float cl=pf*nC/PI+.5*h+abSpin*nC/PI;
    float cu=abs(fract(cl)-.5)*PI/nC*hw;
    float waveRun=exp(-pow((1.-yn-fract(jPh*1.2))*4.2,2.))*jAmp;
    em+=mix(abC2,abC4,min(waveRun,1.))*abHair(cu,.0046,aa/max(sqrt(max(1.-xn*xn,0.)),.18))*up*smoothstep(.98,.78,yn)*(.38+.62*yn)*(.22+.65*uB1.w+.44*uB1.z+1.85*waveRun)*mix(.5,1.,sharp);

    // Sculpted 4-leaf glowing neon horseshoe gonads + pulsing manubrium core jewel
    float gk=floor((pf-abSpin)/1.5708+.5)*1.5708+abSpin;
    vec2 gq=vec2(qb.x-hw*.52*sin(gk),(qb.y-.38*H)*1.22);
    float gd=abs(length(gq)-.155*W0);
    float gon=(abLine(gd,.025*W0,aa)+.42*exp(-gd/max(.055*W0,1e-3)))*smoothstep(-.15,.45,cos(gk))*up;
    em+=mix(abC3,abC4,.28)*gon*dot(o.xyz,vec3(.78,1.25,.65))*(.54+2.2*uB1.z+1.20*uB1.w+1.05*uHit);
    vec2 cq=(qb-vec2(0.,.26*H))/vec2(.30*W0,.30*H);
    em+=mix(abC3,vec3(1.,.94,.72),.25)*exp(-dot(cq,cq)*2.8)*inb*(.16+.40*cApex+.32*uB1.y+.24*uB1.x);

    // Marching luminous rim margin pearls anchored to the real inward-curling bell margin wMargin
    float nM=dot(o.xyz,vec3(24.,20.,16.));
    float am=asin(clamp(qb.x/max(wMargin,.01),-1.,1.)),ph=mix(PI-am,am,step(qb.y,0.));
    float st=TAU/nM,pd=(floor((ph-abSpin)/st)+.5)*st+abSpin;
    float dd=length(qb-vec2(wMargin*sin(pd),-E*cos(pd)));
    float mch=.5+.5*cos(pd*3.-abHP*TAU);mch*=mch;mch*=mch;
    em+=abC4*abDot(dd,.029*W0*(1.+.60*uHit),aa)*(.38+.62*smoothstep(-.4,.4,cos(pd)))*(.58+mch*(3.2*abHat+1.2*uB2.w)+.58*uB2.z+4.4*uHit);

    if(q.y<.05&&q.y>-3.10&&abs(q.x)<W0*2.05){
      // HYDRODYNAMIC PHASE-LAGGED TENTACLES: streamline inward during jet, billow outward in silky S-waves on recoil
      float L=dot(o.xyz,vec3(1.88,2.28,2.68))*(1.+.10*cApex);
      float v0=-q.y,t0=clamp(v0/max(L,.05),0.,1.);
      float cLag0=abJellyWave(fract(jPh-.16-t0*.46))*jAmp;
      float spread0=1.-.28*cLag0*t0+.18*(1.-cLag0)*t0;
      float curlBase=.16*t0*t0*sin(v0*2.5-jPh*TAU+h*6.)+.065*t0*sin(v0*5.2-abTp*1.5)+.46*abBend*t0*t0*L;
      // one rank of threads, the nearest thread found by folding (no loop: Direct3D compiles loops unrolled)
      {
        float fl=0.;
        float nStr=10.+4.*o.y;
        float uEst=(q.x-curlBase*(1.+.12*fl))/max(wMargin*.88*spread0,.02);
        float ft=clamp(floor((uEst+1.)*(nStr*.5)+.5),0.,nStr);
        float u0=(ft-nStr*.5)/(nStr*.5+.1);
        float anchorX=wMargin*.88*u0;
        float anchorY=-E*sqrt(max(0.,1.-u0*u0*.85));
        float v=anchorY-q.y;
        float lk=L*(.66+.34*fract(sin(ft*17.3+fl*9.1+h*43.)*51.7));
        float inT=step(0.,v)*step(v,lk);
        float t=clamp(v/max(lk,.01),0.,1.);
        float cLag=abJellyWave(fract(jPh-.16-t*.46))*jAmp;
        float spread=1.-.28*cLag*t+.18*(1.-cLag)*t;
        float curl=.16*t*t*sin(v*2.5-jPh*TAU+ft*1.1+fl*2.2+h*6.)+.068*t*sin(v*5.4-abTp*1.55+ft*2.0)+.46*abBend*t*t*lk;
        float xk=anchorX*spread+curl;
        float covT=abHair(abs(q.x-xk),mix(.013,.0036,t)*(1.-.20*fl),aa)*inT;
        float bead=0.;
#if HD>=2
        bead=abDot(length(vec2(q.x-xk,(fract(v*6.2-abHP*1.8+ft*.4)-.5)/6.2)),.0155*(1.-.55*t),aa)*inT;
#endif
        float bd=.5+.5*cos((t*3.0-abHP)*TAU+ft*1.4);bd*=bd;bd*=bd;
        float waveT=exp(-pow((t-fract(jPh-.14))*4.5,2.))*jAmp;
        vec3 tc=mix(abC2,abC4,min(bd*abHat*1.3+waveT*.85+uHit*.55+fl*.32,1.));
        em+=tc*covT*(1.-.72*t)*(.42+1.45*waveT+1.85*uHit+2.3*bd*abHat+.52*uB2.w);
        em+=mix(abC4,vec3(1.),.38)*bead*(1.-.65*t)*(.48+3.0*abHat*bd+2.0*uHit+1.4*waveT);
        al=max(al,covT*.28*(1.-.64*t));
      }

#if HD>=2
      // OVERLAPPING RUFFLED LACY SILK ORAL ARMS lagging smoothly behind the medusa's jet wake
      float La=dot(o.xyz,vec3(1.18,1.48,1.98));
      float va=-q.y-.01;
      float inR=step(0.,va)*step(va,La);
      float tr=clamp(va/max(La,.01),0.,1.);
      float cLagR=abJellyWave(fract(jPh-.18-tr*.42))*jAmp;
      float ribShift=.40*abBend*tr*tr*La+.14*tr*sin(va*2.8-jPh*TAU+h*5.);
      float spW=max(.17*wMargin*(1.-.26*cLagR*tr+.14*(1.-cLagR)*tr),.02);
      float rIdx0=clamp(floor((q.x-ribShift)/spW+1.5)-1.,-1.,1.);
      for(int ri=0;ri<2+abZ;ri++){
        float fr=clamp(rIdx0+float(ri)*mix(-1.,1.,step(rIdx0*spW,q.x-ribShift)),-1.,1.);
        float cx=fr*spW+ribShift+.044*tr*sin(va*4.8-jPh*TAU+fr*2.2);
        float wd=.090*wMargin*(1.-.48*tr)*(1.+.34*sin(va*14.+fr*2.5+abTp)+.16*cos(va*26.-abTp*1.2));
        float d=abs(q.x-cx);
        float fill=clamp((wd-d)/max(aa,1e-5)+.5,0.,1.)*inR;
        float edge=abHair(abs(d-wd),.0068,aa)*inR;
        float centerFold=abHair(d,.005,aa)*fill;
        vec3 rc=mix(abC3,abC1,.34+.34*tr);
        em+=(rc*fill*(.22+.26*uB1.z)+mix(rc,abC4,.45)*(edge+centerFold*.6)*(.50+1.05*uB1.z+.90*uHit+.92*abHat))*(1.-.60*tr);
        al=max(al,fill*.30*(1.-.54*tr));
      }
#endif
    }
  }
#if HD>=2
  else{
    // 3: PRISMATIC RAINBOW CTENOPHORE (COMB JELLY) WITH UNDULATING BIOMECHANICAL PULSATION
    vec2 eq=vec2(q.x,q.y-.30);
    float ry=.84*(1.+.10*cApex),rx=.56*(1.-.09*cRim)*(1.+.14*eq.y/max(ry,.05));
    float dE=abEll(eq,vec2(rx,ry)),inb=clamp(.5-dE/max(aa,1e-5),0.,1.);
    float k0=min(length(eq/vec2(rx,ry)),1.),fres=1.-sqrt(max(1.-k0*k0,0.));
    vec2 gSpec=(eq-vec2(-rx*.35,ry*.45))/vec2(rx*.24,ry*.24);
    float spec=exp(-dot(gSpec,gSpec)*3.5)*inb;
    em=abC1*inb*(.06+.44*fres*fres)*(.78+.32*abSoft)+abC1*abLine(abs(dE),max(.011,aa*.6),aa)*.88+vec3(.9,.98,1.)*spec*.65;
    al=inb*(.26+.44*fres);
    float yn=clamp(eq.y/max(ry,.05),-1.,1.),sw=max(rx*sqrt(max(1.-yn*yn,0.)),.03),pf=asin(clamp(q.x/sw,-1.,1.));
    vec2 lb=(vec2(PI-pf,pf)-abSpin)/TAU*8.+.5,ld=abs(fract(lb)-.5)*TAU/8.*sw;
    float pl=fract(eq.y*13.-abCp*2.0-jPh*2.0),plate=smoothstep(0.,.15,pl)*smoothstep(.72,.45,pl);
    vec3 bow=abBow(eq.y*.92-abCp*.44+floor(lb.y)*.14+h);
    float rows=(abLine(ld.y,.032,aa)+.35*abLine(ld.x,.022,aa))*smoothstep(.96,.72,abs(yn))*inb;
    em+=mix(bow,abC4,.16)*rows*(.38+1.45*plate)*(.68+1.50*abHat+.85*uB2.w+.56*uO2.w);
    em+=abC3*(abLine(abs(q.x),.014,aa)*smoothstep(.9,.35,abs(yn))*.48+exp(-dot(eq-vec2(0.,-.22),eq-vec2(0.,-.22))*24.)*.52)*inb*(.70+.92*uB1.y);
    if(q.y<-.18&&q.y>-2.55){
      float tv=-q.y-.18,tt=clamp(tv/2.3,0.,1.);
      float sideX=mix(-.24,.24,step(0.,q.x))+(.20*tt*sin(tv*2.5-jPh*TAU+h*5.)+.38*abBend*tt*tt);
      float dt=abs(q.x-sideX);
      float mainT=abHair(dt,.009*(1.-.6*tt),aa);
      float tentilla=0.;
#if HD>=2
      tentilla=abHair(abs(fract(tv*12.)-.5)/12.,.004,aa)*smoothstep(.12,.0,dt);
#endif
      em+=mix(abBow(tt*.9-abCp*.3+h),abC4,.3)*(mainT+tentilla*.7)*(1.-.7*tt)*(.58+1.75*abHat+1.15*uHit);
    }
  }
#endif
  return vec4(em,clamp(al,0.,.92));
}

vec3 abMiniJelly(vec2 q,float aa,float jPh,float kp){
  float cA=max(abJellyWave(jPh),kp),cR=max(abJellyWave(fract(jPh-.16)),.85*kp);
  float W=1.-.18*cA,H=.54*(1.+.20*cA),E=.15*W*(1.-.26*cR);
  float yn=clamp(q.y/max(H,.05),0.,1.);
  float sk=max(1.+(.09-.30*max(abJellyWave(fract(jPh-(1.-yn)*.16)),kp))*pow(max(1.-yn,1e-4),1.5),.52);
  float dD=max(abEll(vec2(q.x/sk,q.y),vec2(W,H)),-q.y),dM=abEll(q,vec2(W*max(1.+(.09-.30*cR),.52),E)),dB=min(dD,dM);
  float inb=clamp(.5-dB/max(aa,1e-5),0.,1.);
  float rim=abLine(abs(dB),max(.07,aa*.6),aa);
  vec2 cq=q-vec2(0.,.16);
  float core=exp(-dot(cq,cq)*8.5)*inb;
  float big=smoothstep(.24,.09,aa);
  float wave=.16*sin(q.y*3.8-jPh*TAU);
  float tx=abs(fract((q.x-wave)*2.6+.5)-.5)/2.6;
  float th=abLine(tx,.045,aa)*step(q.y,-E*.5)*clamp(1.+q.y/1.15,0.,1.)*step(abs(q.x),W*.88)*big;
  return vec3(rim+inb*.04,core,th*.65);
}

void realm(){
  abZ=int(step(1e9,uDetail));
  float zm=max(uZoom,.05);
  float zLo=step(zm,1.);
  abZf=mix(pow(zm,.3),pow(zm,.47),zLo);
  abD=mix(.62*(pow(zm,-.7)-1.),.6*(abZf/zm-1.),zLo);
  vec2 s=scr();
  float pxs=1./max(uRes.y,1.);
  abS0=s;abPiv=-.44*smoothstep(.45,1.5,zm);

  float swim=uP1.x;
  vec2 ktk=abUp(uP1.z);
  float kT=ktk.x*10.,kAmp=ktk.y*1.5;
  float chA=floor(uP1.w/16.),chB=floor(mod(uP1.w,16.)/4.),chT=fract(uP1.w);
  vec4 chW=mix(vec4(equal(vec4(chA),vec4(0.,1.,2.,3.))),vec4(equal(vec4(chB),vec4(0.,1.,2.,3.))),chT);

  // packed pairs; a sign carries a direction (abyssSgn in helpers.js)
  vec2 u21=abUp(uP2.x),u23=abUp(uP2.z),u24=abUp(abs(uP2.w)-1.);
  float lo=u21.x;abHat=u21.y;
  float fclk=uP2.y;
  abHP=u23.x;float snR=u23.y*4.;
  float snA=u24.x,burst=u24.y,dDir=sign(uP2.w);

  vec2 a1Pos=uP3.xy;
  vec2 a1jc=abUp(uP3.z),a1dp=abUp(abs(uP3.w)-1.);
  float a1Jaw=a1jc.x,a1Chomp=a1jc.y,a1Dir=sign(uP3.w),a1PreyVis=a1dp.x,rush=a1dp.y*1.2;

  vec2 a1PreyPos=uP4.xy;
  vec2 a2pc=abUp(uP4.z),whU=abUp(abs(uP4.w)-1.);
  float a2PreyProg=a2pc.x,a2Chomp=a2pc.y;
  float whaleX=(whU.x-.5)*14.,whaleDir=sign(uP4.w),surge=whU.y;

  abTp=uP5.x;abCp=uP5.y;
  vec2 tPosU=abUp(uP5.z),tDirSt=abUp(abs(uP5.w)-1.);
  vec2 turtlePos=vec2((tPosU.x-.5)*8.,(tPosU.y-.5)*3.);
  float turtleDir=sign(uP5.w),turtleStroke=(tDirSt.x-.5)*2.;
  // the current: a signed swing of the water (bass sets how far, each kick throws it the other way)
  float swX=(tDirSt.y-.5)*3.;

  // palette hues and the three dancers' stroke phases
  vec2 h01=abUp(uM1[0].x),h23=abUp(uM1[0].y);
  vec2 jp0=abUp(uM1[0].z),jp1=abUp(uM1[1].x),jp2=abUp(uM1[1].y);
  float reefX=uM1[1].z;
  vec2 cam=vec2(.04*sin(abT*.067+uSeed.w*6.),.028*sin(abT*.041+1.));
  vec2 a2Pos=uM1[2].xy;
  vec2 a2dj=abUp(abs(uM1[2].z)-1.);
  float a2Dir=sign(uM1[2].z),a2Jaw=a2dj.x,hatF=a2dj.y/1.4;
  // snare: the schools dart and turn as one; dart rises over about .15 s and fades
  float snT=snR/1.38,dX=snT/.15,dart=snA*dX*exp(1.-dX),dartV=snA*(1.-dX)*exp(1.-dX);

  float sub=uB1.x,bass=uB1.y,mid=uB1.z,hat=max(max(uB2.w,uHat*.65),hatF);
  float pulse0=kAmp*abPulseAt(kT);
  abPulse=pulse0;abAge=max(kT,0.);abBeat=kAmp;

  float g15=abG(1.5);
  vec2 p=abM(1.5,g15);
  float bd=length(p);
  float hn=.04*sin(uHue*TAU);
  {
    // Subtle living spatial ocean-current hue tide (NO harsh radial wipes!)
    float curTide=.024*sin(s.x*1.4+s.y*1.1-abT*.055)+.016*cos(s.y*1.8-s.x*.9+abT*.041);
    mat4x3 pm=abPal(vec4(h01.x,h01.y,h23.x,h23.y)+hn+curTide);
    abP0=pm[0];abP1=pm[1];abP2=pm[2];abP3=pm[3];
  }

  // Compute BOTH anglerfish esca lantern screen positions EARLY so reefs, bubbles & fish react to their light
  abLureCol=mix(abP2,vec3(1.,.95,.74),.44+.22*uHit);
  {
    float gA1=abG(1.65),scA1=.26;
    float swm1=abT*4.2+swim*.16;
    vec2 lo1=abLureOffset(a1Jaw,swm1);
    vec2 lp1=a1Pos+vec2(lo1.x*a1Dir,lo1.y)*scA1;
    abL1S=(lp1-cam*.48/1.65-vec2(0.,abPiv*(abGH(1.65)-gA1)))/max(gA1,1e-4);
    abL1R=scA1/max(gA1,1e-4)*1.35;
    abL1I=.85+.45*mid+.75*uHit+.58*abHat+.85*a1Chomp;

    float gA2=abG(2.35),scA2=.21;
    float swm2=abT*3.7+2.4+swim*.12;
    vec2 lo2=abLureOffset(a2Jaw,swm2);
    vec2 lp2=a2Pos+vec2(lo2.x*a2Dir,lo2.y)*scA2;
    abL2S=(lp2-cam*.48/2.35-vec2(0.,abPiv*(abGH(2.35)-gA2)))/max(gA2,1e-4);
    abL2R=scA2/max(gA2,1e-4)*1.35;
    abL2I=.80+.42*mid+.68*uHit+.52*abHat+.80*a2Chomp;
  }

  float snDist=abs(bd-snR);
  float snRing=snA*exp(-snDist*snDist*14.);
  abSnW=min(snA*exp(-snDist*snDist*2.2),1.4);
  abDart=dart;

  /* ==========================================================================
     LAYER 0: THE WATER (mood colours, caustic net, midnight glyph, light shafts)
     ========================================================================== */
  vec2 pw=abM(3.6,abG(3.6));
  float ambWave=.5+.5*sin(abT*.047+pw.x*.4);
  vec3 bgCathedral=mix(vec3(.004,.012,.044),vec3(.016,.048,.142),smoothstep(-.75,.95,pw.y));
  vec3 bgReef=mix(vec3(.005,.022,.046),vec3(.014,.056,.126),smoothstep(-.75,.95,pw.y));
  vec3 bgVortex=mix(vec3(.004,.005,.024),vec3(.018,.010,.058),smoothstep(-.8,.9,pw.y));
  vec3 bgTwilight=mix(vec3(.006,.026,.072),vec3(.022,.084,.188),smoothstep(-.75,.95,pw.y));
  vec3 col=(chW.x*bgCathedral+chW.y*bgReef+chW.z*bgVortex+chW.w*bgTwilight)*(1.18+.28*sub+.24*bass);
  col+=mix(abP0,abP1,ambWave)*.014*smoothstep(-.6,.9,pw.y);

  // caustic light netting high in the water: thin, faint lines that brighten with the bass and ride the current (it was a
  // veil over the whole picture; now it stays in the water above the reef and keeps the ink dark)
#if HD>=2
  {
    vec2 cp=vec2(pw.x+.06*swX,pw.y)*2.1+vec2(0.,abT*.065);
    vec2 cp2=cp+vec2(sin(cp.y*1.9+abT*.17),cos(cp.x*1.7-abT*.13))*.58;
    float cA=abs(sin(cp2.x*2.6+sin(cp2.y*2.4+abT*.22))+sin(cp2.y*2.8-sin(cp2.x*2.1-abT*.19)));
    float web=exp(-cA*9.)*smoothstep(-.35,.75,pw.y);
    vec3 webCol=abFlowCol(cp2.x*.16-cp2.y*.12+abT*.034+uHue);
    col+=webCol*web*(.02+.1*bass+.05*sub+.12*pulse0)*(1.-.7*lo);
  }
#endif

  // midnight: a sacred-geometry glyph of living light deep in the water behind everything, only in the midnight mood; its
  // filigree lights with the mids and flashes with the kick
#if HD>=1
  if(chW.z>.02){
    vec2 vp=abM(4.2,abG(4.2));
    float vr=length(vp),va=atan(vp.y,vp.x+1e-6)+.08*sin(abT*.021);
    float symA=abs(fract(va*6./TAU+.5)-.5)*TAU/6.;
    vec2 vFold=vec2(cos(symA),sin(symA))*vr;
    float vFil=abSacredFold(vFold*2.3+vec2(abT*.042,.04*sin(abT*.033)),abG(4.2)*pxs*2.3,uSeed.x+.27);
    float vGain=.55*chW.z*smoothstep(.05,.46,vr)*exp(-vr*.6);
    vec3 vCol=abFlowCol(vr*.45-abT*.055+symA*.5);
    col+=vCol*vFil*vGain*(.05+.22*mid+.4*pulse0+.25*abSnW);
  }
#endif

  // Gently drifting sunlit turquoise-violet caustic light shafts
  {
    vec2 shD=pw-vec2(.44*sin(abT*.037)-cam.x*.25,1.9+.18*cos(abT*.027));
    vec2 shR=.5+.5*sin(vec2(shD.x/max(-shD.y,.05))*vec2(28.,16.)+vec2(abT*.15,1.3-abT*.11));
    float shafts=(pow(shR.x,4.)*.64+pow(shR.y,3.)*.48)*smoothstep(-.55,.82,pw.y)*smoothstep(1.85,1.05,pw.y)*smoothstep(.2,.42,zm);
    vec3 rayCol=mix(abP0,abFlowCol(shD.x*.3+abT*.028),.48);
    float rayMod=.85+.18*sin(abT*.051+1.2);
    col+=rayCol*shafts*rayMod*(.08+2.3*uB2.z+.4*uB2.w+.22*abHat)*(chW.w*1.32+chW.x*.96+chW.y*.74+chW.z*.38);
  }

  /* ==========================================================================
     LAYER 0.5: FAR REEF TOWERS. Three ranges of coral towers recede into the deep behind the lit reef: irregular,
     tapering, leaning spires of varied height and width with a shoulder spire now and then, dark deep blue with a crisp
     maze of grooves and ribbing in teal (the brain coral's maze), polyp lights, and a small lit growth on a flank. The
     nearest range is a little lighter than the farthest so the three separate; they stay dark (no haze, no glow). No loop
     inside the loop: each range finds its one tower by cell.
     ========================================================================== */
  for(int fl=0;fl<3+abZ;fl++){
    float ff=float(fl),fn=ff*.5,dz=mix(30.,11.,fn),g=abG(dz),ax=g*pxs;
    vec2 fp=abM(dz,g)-cam*(1.2/dz)+vec2(reefX*.999+abT*.012*(ff-1.),0.);
    float base=mix(-.42,-.6,fn)+.16*sin(fp.x*.7+ff*2.1+uSeed.x*5.)+.06*sin(fp.x*1.9-ff);
    float cwS=mix(.78,.52,fn),cxS=fp.x/cwS,ci=floor(cxS),fx=(fract(cxS)-.5)*cwS;
    float hs=h11(ci*3.17+ff*11.3+uSeed.w*7.),hs2=fract(hs*7.13),hs3=fract(hs*3.71);
    float H=mix(1.1,.78,fn)*(.3+.7*hs2)*step(.18,hs),W=cwS*(.13+.15*hs3);
    float y=fp.y-base,t=clamp(y/max(H,.01),0.,1.);
    float xc=fx-(hs-.5)*.4*H*t*t;                                  // leaning
    float wy=W*pow(1.-t,.6)*(1.+.2*sin(y*9.+hs*20.)+.1*sin(y*23.+hs*7.))+.012;   // tapering, knobbly
    float sg=mix(-1.,1.,step(.5,hs3)),sx=xc-sg*W*.95,t2=clamp(y/max(H*.5,.01),0.,1.);
    float w2=(W*.5*pow(1.-t2,.6)+.008)*step(.45,hs2);              // a shoulder spire on one side
    float dIn=min(fp.y-base,min(max(abs(xc)-wy,y-H),max(abs(sx)-w2,y-.5*H)));
    float m=clamp(.5-dIn/max(ax,1e-5),0.,1.);
    // the surface: the brain coral's maze, ribbing up the tower, polyp lights
    float S=mix(9.,14.,fn);
    vec2 sp=fp*S;
    float mz=sin(sp.x+2.3*sin(sp.y*.95+hs*7.))+sin(sp.y+2.1*sin(sp.x*.92-hs*5.));
    float groove=abHair(abs(mz)/(1.7*S),.0022,ax);
    float rib=abHair(abs(fract(y*S*.45)-.5)/(S*.45),.0016,ax)*step(0.,y)*step(dIn,-.01);
    vec3 fill=mix(vec3(.018,.048,.11),vec3(.04,.11,.23),fn)*(.65+.5*smoothstep(-.3,.6,y))*(1.-.35*lo)*(1.+1.7*uB2.z);
    vec3 teal=mix(vec3(.03,.13,.17),vec3(.06,.26,.32),fn);
    fill+=teal*(groove*(.55+1.6*mid)+rib*.35)*(1.+.8*surge+1.4*uB2.z+1.2*kAmp*exp(-kT*3.));
    vec2 pl=abSparkMotes(fp,S*.55,vec2(0.),2.3+ff*5.,ax,.3);
    fill+=mix(abP3,abP1,step(.5,pl.y))*pl.x*(.12+.1*fn)*(1.+3.*abHat*step(.5,pl.y)+1.4*uB2.z);
    col=mix(col,fill,m);
    // a small lit growth (an anemone tuft) on one flank of the tower
    float yg=H*(.3+.45*hs3),tg=yg/max(H,.01);
    vec2 gq=vec2(xc-sg*(W*pow(1.-tg,.6)+.01),y-yg);
    // (a bulb on a short stalk with two side fronds; no atan)
    float gr=length(gq);
    float tuft=(abDot(gr,.012+.006*fn,ax)+abHair(abs(gq.x*sg+gq.y*.3)-.0,.0025,ax)*step(-.05,gq.y)*step(gq.y,0.)
      +abHair(abs(abs(gq.x)-.6*max(gq.y,0.)),.002,ax)*step(0.,gq.y)*step(gq.y,.035))*step(.2,hs)*step(.3,H);
    float kr=exp(-pow(abs(s.x)-kT*(1.4+.4*ff),2.)*10.)*kAmp*exp(-kT*.6);
    col+=mix(abP2,abP3,hs2)*tuft*(.35+.25*fn)*(1.+2.*abHat+1.5*kr+.8*mid);
    // the crest: a dim teal hairline that a pulse of light runs along on the kick
    col+=teal*2.*abHair(abs(dIn),.003,ax)*(.25+.3*bass+2.*kr+1.2*uB2.z+1.5*abSnW+.6*mid)*(1.-.5*lo);
  }

  /* ==========================================================================
     LAYER 1: THE WHALE
     ========================================================================== */
  {
    float zW=7.4,gW=abG(zW),scW=.92;
    vec2 pW=abM(zW,gW)-cam*.35/zW;
    vec2 qw=(pW-vec2(whaleX,.48+.08*sin(abT*.16)))/scW;
    qw.x*=whaleDir;
    if(abs(qw.x)<1.80&&abs(qw.y)<.72){
      vec4 wh=abWhale(qw,gW*pxs/scW);
      float wFade=.74+.26*(chW.w+chW.x);
      wFade*=smoothstep(1.8,1.62,abs(qw.x))*smoothstep(.72,.6,abs(qw.y));
      col=col*(1.-wh.a*.78*wFade)+wh.rgb*wFade*.94;
    }
  }

  /* ==========================================================================
     LAYER 2: CANYON WALLS (Cinema and up)
     ========================================================================== */
#if HD>=2
  for(int tl=0;tl<2+abZ;tl++){
    float ft=float(tl);
    float zt=mix(13.5,8.2,ft),gt=abG(zt),ax=gt*pxs;
    float cliffBreath=.10*sin(abT*.041+ft*1.7);
    vec2 tp=abM(zt,gt)-cam*(1.2/zt)+vec2(0.,cliffBreath+.14*chW.y-.10*chW.z);
    float x=abs(tp.x);
    float widen=mix(1.42,1.76,ft)+.16*chW.w+.20*chW.z-.10*chW.y+.08*sin(abT*.033+ft);
    float edge=widen+.24*clamp(tp.y,-1.,1.4)
      +.22*sin(tp.y*1.45+ft*2.7)+.09*sin(tp.y*3.9-ft*4.1)+.03*sin(tp.y*9.2);
    float d=x-edge;
    float m=clamp(d/max(ax,1e-5)+.5,0.,1.)*smoothstep(2.1,1.3,tp.y);
    if(m>0.||d>-.22){
      float shelf=smoothstep(.48,.96,sin(tp.y*2.9+ft*2.1));
      float rockDepth=exp(-max(d,0.)*2.2);
      float coralLace=0.;
#if HD>=2
      coralLace=abLace(vec2(x*2.2,tp.y*2.2),ax*2.2);
#endif
      vec3 cCliff=abFlowCol(tp.y*.22+ft*.3+abT*.022);
      vec3 rock=mix(vec3(.004,.009,.028),vec3(.016,.042,.092),rockDepth*.55+shelf*.35)*mix(.62,1.,ft);
      rock+=cCliff*coralLace*exp(-max(d,0.)*2.0)*(.16+.54*mid+.38*uB1.w+.54*abSnW);
      rock+=mix(abP1,abP0,.5)*shelf*exp(-max(d,0.)*4.2)*(.14+.50*bass+.46*mid);
#if HD>=2
      vec2 pol=abSparkMotes(vec2(x,tp.y),11.+4.*ft,vec2(0.),5.2+ft*3.,ax,.34);
      rock+=mix(abP3,abP2,step(.5,pol.y))*pol.x*exp(-max(d,0.)*2.2)*(.58+3.4*abHat*step(.45,pol.y)+2.0*uHit);
#endif
      float kClimb=exp(-pow((s.y+.55-kT*1.9)*5.2,2.))*kAmp;
      float softRim=exp(-abs(d)*16.)*(.13+.24*sub+1.25*kClimb+.85*abSnW)*(.42+.58*shelf);
      float fade=mix(.58,.94,ft);
      col=mix(col,rock,m*fade)+mix(abP0,abP3,min(kClimb,1.))*softRim*fade;
    }
  }
#endif

  /* ==========================================================================
     LAYER 3: THE REEF (three banks, two beds of coral each)
              (Layered rock normals, overhang crevices, contact AO & live lantern light!)
     ========================================================================== */
  // the two front-most coral colonies under this pixel: position in the colony, kind, seed / pixel size, sway, kick
  // light, cell fade / bank depth, bed, cell x, depth; and how much of each the nearer banks leave visible
  vec4 cA0=vec4(0.),cA1=vec4(0.),cA2=vec4(0.),cB0=vec4(0.),cB1=vec4(0.),cB2=vec4(0.);
  float visA=1.,visB=1.;
  // far to near: each bank, then its two beds of coral, in ONE loop (layer = k/2, bed = k%2): loops nested in loops
  // are slow to compile on Direct3D
  for(int k=0;k<6+abZ;k++){
    int rl=k/2,cp=k-rl*2;

    float frl=float(rl),lf=frl*.5;
    float dz=mix(8.6,3.4,lf),g=abG(dz),ax=g*pxs;
    // reefX: the camera's glide along the reef to a new district (a section or an arrival), with parallax by depth
    vec2 rp=abM(dz,g)-cam*(1.1/dz)+vec2(reefX+abT*mix(.020,.050,lf)*mix(-1.,1.,step(mod(frl,2.),.5)),0.);
    float baseFloor=mix(-1.14,-1.35,lf)+.12*chW.y-.10*chW.z+.04*sin(abT*.039+frl);
    float flankLift=smoothstep(.42,2.7,abs(rp.x))*mix(.64,.28,lf);
    float sA=rp.x*1.15+lf*4.2+uSeed.x*6.,sB=rp.x*2.7-lf*2.5,sC=rp.x*6.4+lf*5.;
    float ridgeH=mix(.34,.15,lf)*(.5+.5*sin(sA))
               +mix(.16,.07,lf)*(.5+.5*cos(sB))
               +mix(.05,.025,lf)*(.5+.5*sin(sC));
    float dRidgeDx=mix(.34,.15,lf)*.5*1.15*cos(sA)
                  -mix(.16,.07,lf)*.5*2.7*sin(sB)
                  +mix(.05,.025,lf)*.5*6.4*cos(sC);
    float crestY=baseFloor+flankLift+ridgeH;
    float rd=rp.y-crestY;
    float rm=clamp(.5-rd/max(ax,1e-5),0.,1.);

    // kick: a pulse of living light races out along the reef from the middle (near banks faster), a bright front and a
    // fading wake behind it
    float kwDist=abs(s.x)-kT*mix(1.1,2.2,lf);
    float kwv=kAmp*(exp(-kwDist*kwDist*16.)+.45*smoothstep(0.,-.5,kwDist)*exp(-kT*2.2))*exp(-kT*.5);
    vec3 rCol=abFlowCol(abs(rp.x)*.18+lf*.28+abT*.022);
    vec3 fogCol=mix(vec3(.005,.018,.048),abP0*.08,.35);

    if(cp==0){
    // this bank stands in front of every colony picked so far
    visA*=1.-.96*rm;visB*=1.-.96*rm;
    if(rm>.001){
      float dn=clamp(-rd/max(.45+ridgeH,.2),0.,1.);
      // Sculpted 3D terraced volcanic basalt strata & crag rock normals
      float strata=sin(rp.y*16.+sin(rp.x*4.5+frl)*1.4);
      float crag=0.;
#if HD>=2
      crag=sin(rp.x*9.5+cos(rp.y*11.+frl*2.)*1.2)*cos(rp.y*8.5-rp.x*5.2);
#endif
      float ledgeShadow=smoothstep(.35,-.55,strata)*smoothstep(.04,.22,dn);
      vec3 rockN=normalize(vec3(-dRidgeDx*.65+crag*.28,.72+strata*.22,.56));
      vec3 keyL=normalize(vec3(-.35,.78,.52));
      float rDiff=max(dot(rockN,keyL)*.72+.28,0.);
      float rSpec=0.;
#if HD>=2
      rSpec=pow(max(dot(rockN,normalize(keyL+vec3(0.,0.,1.))),0.),16.);
#endif

      // Subtle glowing coralline mineral veins tucked in rock fissures + live sunlit caustic wash
      float gs=mix(6.,11.,lf);
      // the veins: a meandering net whose distance is its value over its gradient, so the line stays a crisp hairline at
      // every zoom (it was a soft glowing band that grew fat close up)
      float vA=rp.x*gs*2.6+2.*sin(rp.y*gs*2.3+frl*2.),vB=rp.y*gs*2.4+1.8*sin(rp.x*gs*2.-frl);
      float mz=sin(vA)+sin(vB);
      vec2 mzG=cos(vA)*vec2(gs*2.6,4.6*gs*cos(rp.y*gs*2.3+frl*2.))+cos(vB)*vec2(3.6*gs*cos(rp.x*gs*2.-frl),gs*2.4);
      float fissure=abHair(abs(mz)/max(length(mzG),gs),.0032,ax);
      float chWave=.5+.5*cos(abs(rp.x)*2.4-abTp*1.6+lf*2.2);chWave*=chWave;
      vec3 rCol2=mix(abP1,rCol.brg,.55);
      float rockCaust=0.;
#if HD>=2
      rockCaust=pow(max(.5+.5*sin(rp.x*7.5+sin(rp.y*9.+abT*.85))*sin(rp.y*8.-abT*.65),1e-4),2.8)*max(rockN.y,0.);
#endif
      vec3 rockLant=vec3(0.);
#if HD>=1
      rockLant=abLanternEval(s,dz,rockN);
#endif

      vec3 basalt=mix(vec3(.004,.009,.025),mix(vec3(.014,.032,.068),rCol*.20,.45),rDiff*exp(-dn*2.2));
      basalt*=(1.-.48*ledgeShadow);
      // zoomed far out, the face of the bank shows its veins and polyps all the way down (a reef wall, not a dark band)
      float farZ=1.-smoothstep(.2,.45,zm),dnF=mix(1.,.25,farZ);
      vec3 bank=basalt*(1.+.5*bass+1.6*surge)
        +mix(rCol,rCol2,chWave)*fissure*exp(-dn*2.4*dnF)*(1.+.7*farZ)*(.1+1.6*mid*chWave+.3*uB1.w+3.2*kwv+.82*abSnW+.9*surge)
        +mix(abP0,rCol,.42)*rockCaust*exp(-dn*2.0)*(.22+.30*uB2.z)
        +mix(rCol,vec3(.85,.95,1.),.45)*rSpec*exp(-dn*2.6)*(.24+.28*uB2.z)
        +rockLant*exp(-dn*1.8)*.85;
      vec2 pp=abSparkMotes(rp,mix(7.,13.,lf),vec2(0.),6.1+frl*4.,ax,.34);
      bank+=mix(abP3,abP2,step(.5,pp.y))*pp.x*exp(-dn*1.6*dnF)*(1.+farZ)*(.48+3.2*abHat*step(.45,pp.y)+2.2*uHit+1.6*kwv);
      // Natural atmospheric deep-ocean depth haze separating far, mid & foreground reef terraces
      bank=mix(bank,fogCol,(1.-lf)*.46);
      col=mix(col,bank,rm*.96);
    }
    // Soft top-lit coralline crest catchlight (natural volumetric rim instead of hard flat neon wire!)
    vec3 crestLant=vec3(0.);
#if HD>=2
    crestLant=abLanternEval(s,dz,normalize(vec3(-dRidgeDx*.5,.85,.35)));
#endif
    vec3 crestCol=mix(rCol,abP2,min(kwv,1.));
    col+=(crestCol*(.1+.6*bass+.8*surge+2.2*kwv+.78*abSnW+.3*mid)+crestLant*.42)*exp(-abs(rd)*30.)*mix(.46,1.,lf);

    }
    // the bed of coral colonies (two beds per bank, offset by half a cell): only PICK the colony here (cheap); the two
    // front-most colonies that cover this pixel are drawn after the loop, one coral routine call each, dimmed by the
    // nearer banks that stand in front of them
    float cw=mix(.58,.41,lf);
    {
      float fcp=float(cp);
      float cid=floor((rp.x+fcp*cw*.5)/cw);
      float ch=h11(cid*2.37+frl*13.7+fcp*31.3+uSeed.y*9.);
      float bx=(cid+.5-fcp*.5+.18*(fract(ch*19.)-.5))*cw;
      float bFlank=smoothstep(.42,2.7,abs(bx))*mix(.64,.28,lf);
      float bH=mix(.34,.15,lf)*(.5+.5*sin(bx*1.15+lf*4.2+uSeed.x*6.))
              +mix(.16,.07,lf)*(.5+.5*cos(bx*2.7-lf*2.5))
              +mix(.05,.025,lf)*(.5+.5*sin(bx*6.4+lf*5.));
      float by=baseFloor+bFlank+bH-.026-fcp*.034;
      // a colony is held to its cell and fades over the last stretch of it, so it is never cut off by a hard edge
      float scC=min(mix(.46,.30,lf)*(.78+.44*fract(ch*11.))*mix(1.06,.90,fcp),cw*.6);
      vec2 cq=(rp-vec2(bx,by))/scC;
      float cu=fract((rp.x+fcp*cw*.5)/cw),cellF=smoothstep(0.,.1,min(cu,1.-cu));
      float aoBase=exp(-dot(cq/vec2(.44,.16),cq/vec2(.44,.16))*2.4)*rm*smoothstep(.16,.02,cq.y)*cellF;
      col*=(1.-.36*aoBase*mix(.55,1.,lf));
      // the colony's own extent (by kind), not a generous box: where three boxes overlapped, the farthest colony was
      // dropped and showed as a hollow rectangle
      float kdC=floor(fract(ch*6.31+fcp*.41)*6.);
      vec4 kq=vec4(equal(vec4(kdC),vec4(2.,3.,4.,5.)));
      vec2 ext=mix(vec2(.9,.95),vec2(.42,.6),kq.x);ext=mix(ext,vec2(.62,.46),kq.y);ext=mix(ext,vec2(.55,.62),kq.z);ext=mix(ext,vec2(.85,.9),kq.w);
      if(abs(cq.x)<ext.x&&cq.y<ext.y&&cq.y>-.08){
        // the coral dances: the bass current bends every colony the same way at once, with a sway of its own on the bar
        float swy=(.34*swX+(.03+.05*mid)*sin(TAU*uBarPh+bx*.8+fcp*1.4))*mix(.75,1.,lf);
        cB0=cA0;cB1=cA1;cB2=cA2;visB=visA;visA=1.;
        cA0=vec4(cq,kdC,fract(ch*29.+fcp*.37));
        cA1=vec4(ax/scC,swy,kwv,cellF*smoothstep(ext.x,ext.x-.08,abs(cq.x))*smoothstep(ext.y,ext.y-.1,cq.y)*smoothstep(-.08,-.05,cq.y));
        cA2=vec4(lf,fcp,bx,dz);
      }
    }
  }
  // the picked colonies, far one first
  for(int ci=0;ci<2+abZ;ci++){
    float fi=float(ci);
    vec4 c0=mix(cB0,cA0,fi),c1=mix(cB1,cA1,fi),c2=mix(cB2,cA2,fi);
    float vis=c1.w*mix(visB,visA,fi);
    if(vis>.001){
      vec3 cLant=vec3(0.);
#if HD>=1
      cLant=abLanternEval(s,c2.w,normalize(vec3(c0.x*.5,.65,.62)));
#endif
      vec4 cr=abReefColony(c0.xy,c0.z,c0.w,c1.x,c1.y,c1.z,cLant)*vis;
      float fz=mix(.66,1.,c2.x)*mix(.92,1.04,c2.y);
      float midBand=.5+.5*cos(c2.z*1.6-abTp*2.4+c2.x*1.7);
      vec3 fogCol=mix(vec3(.005,.018,.048),abP0*.08,.35);
      vec3 tintedC=mix(fogCol*.3*cr.a+cr.rgb*vec3(.66,.86,1.12)*fz,cr.rgb*fz,c2.x)*(1.+.25*surge+2.3*mid*midBand+1.1*min(c1.z,1.)+.5*abSnW);
      col=col*(1.-cr.a*.92)+tintedC;
    }
  }

  /* ==========================================================================
     THE WHALE FALL. The skeleton of a great whale lies on the near reef, the one warm landmark: a curving spine of
     vertebrae, ribs bowed over amber bacterial mats, the long jaws, every bone furred with glowing bacteria. It breathes
     with the bass; on every kick a run of light travels the spine from tail to skull. Beside it, in the light of the
     mats, a row of photophores spells the maker's mark (Native and up). It lies in one district of the reef and
     slides away when the camera glides on.
     ========================================================================== */
  {
    float dzw=3.1,gw=abG(dzw),ax=gw*pxs;
    float sdw=mix(-1.,1.,step(.5,uSeed.z));
    float wx0=mod(reefX+abT*.03+3.,10.)-5.+sdw*(.6+uSeed.x*.5);
    vec2 ww=abM(dzw,gw)-cam*1.1/dzw-vec2(-wx0,-1.36);
    vec2 w=ww/1.25;ax/=1.25;
    w.x*=-sdw;
    if(w.x>-2.6&&w.x<2.6&&w.y>-.35&&w.y<1.){
      vec3 bac=mix(abP1,vec3(.25,1.,.85),.45),amb=mix(abP2,vec3(1.,.55,.15),.6);
      float breath=.55+.9*sub+.6*bass+.35*pulse0;
      vec2 mq=w/vec2(2.1,.28);
      float mat=exp(-dot(mq,mq))*(.6+.4*sin(w.x*7.+sin(w.x*2.3)*2.));
      vec3 wcol=amb*mat*.12*breath;
      float sx=clamp(w.x,-2.,1.),sh=.5+.14*sin((sx+2.)*1.05)-.46*smoothstep(-.9,-2.,sx),tap=mix(1.,.45,smoothstep(-.6,-2.,sx));
      float vb=abs(fract(w.x/.085)-.5)*.085;
      float onS=step(w.x,1.)*step(-2.05,w.x);
      float spine=smoothstep(.03*tap+ax,0.,abs(w.y-sh))*onS;
      float vert=abDot(length(vec2(vb,w.y-sh)),.03*tap,ax)*onS;
      float u=w.x+.12*sin(PI*clamp(w.y/max(sh,.05),0.,1.)),ri=floor(u/.17+.5);
      float ribOn=step(-6.,ri)*step(ri,4.)*step(0.,w.y)*step(w.y,sh);
      float rib=smoothstep(.022+ax,0.,abs(u-ri*.17))*ribOn*smoothstep(sh*(.15+.5*smoothstep(-2.,-6.,ri)),sh*(.3+.5*smoothstep(-2.,-6.,ri)),w.y);
      float jx=clamp((w.x-.85)/1.35,0.,1.);
      float jaw=max(smoothstep(.026+ax,0.,abs(w.y-(.06+.2*sin(PI*jx)*(1.-.3*jx)))),smoothstep(.02+ax,0.,abs(w.y-(.04+.1*sin(PI*jx)))))*step(.85,w.x)*step(w.x,2.2);
      float skull=smoothstep(.02+ax,-.02,abEll(w-vec2(.92,.2),vec2(.3,.2)))*.6;
      float bone=max(max(spine,vert),max(max(rib,jaw),skull));
      float kr=(w.x+2.1-kT*5.5)*2.5,run=exp(-kr*kr)*kAmp;
      float side2=.5+.5*sin(w.y*40.+w.x*9.);
      wcol+=mix(vec3(.5,.62,.75)*.2,bac*.6,.5+.3*side2)*bone*(.35+.4*breath+2.4*run);
      wcol+=bac*.05*exp(-abs(w.y-sh)*10.)*onS*breath;
      vec2 mo=abSparkMotes(w,26.,vec2(0.,-abT*.05),7.7,ax,.5);
      wcol+=mix(bac,amb,step(.5,mo.y))*mo.x*exp(-dot(mq,mq)*.6)*(.35+3.*abHat*step(.6,mo.y)+1.5*uB2.w);
#if HD>=1
      vec2 sq=(ww-vec2(sdw*.9,-.42))/vec2(.03,.022);
      if(sq.x>-1.&&sq.x<61.&&sq.y>-1.&&sq.y<8.){
        float lit=abSeal(sq)*clamp(.5-(length(fract(sq)-.5)-.28)*.03/(ax*1.25*2.4),0.,1.);
        wcol+=amb*lit*(.16+.12*breath);
      }
#endif
      col=col*(1.-.6*min(bone,1.))+wcol;
    }
  }

  /* ==========================================================================
     LAYER 4: FAR JELLIES, BUBBLES, PLANKTON
     ========================================================================== */
  for(int l=0;l<2+abZ;l++){
    float lf=float(l),z=7.8-2.0*lf,g=abG(z),iz=1./z;
    vec2 pz=abM(z,g)+cam*iz*.45;
    vec2 WH=vec2(1.10*iz);
    // Column-consistent rise speed (independent of y -> ZERO popping across vertical cell borders!)
    float colX=floor(pz.x/WH.x);
    float colSpd=1.+floor(h11(colX*3.17+lf*7.1)*2.);
    vec2 off=vec2(0.,(swim*colSpd*.046)*WH.y);
    vec2 cid=floor((pz-off)/WH);
    float hh=h21(mod(cid,vec2(64.,256.))+lf*13.7+uSeed.x*11.);
    float sz=WH.y*.078*(.7+.35*fract(hh*7.));
    vec2 pd=(cid+.5)*WH+off+(vec2(fract(hh*31.),fract(hh*17.))-.5)*(WH-5.*sz);
    float vis=step(hh,.30+.16*(1.-min(abZf,1.))+.10*burst);
    vec2 q=(pz-pd)/sz;
    if(vis>.5&&abs(q.x)<1.35&&q.y<.95&&q.y>-1.35){
      q=rot((fract(hh*5.3)-.5)*.38)*q;
      float jPhM=fract(swim*(.34+.16*fract(hh*3.1))*.55+hh*7.3);
      // every bell of the far field contracts on the kick (the far layer a moment later)
      float kpM=kAmp*abPulseAt(kT-.06*(1.-lf))*(.7+.3*fract(hh*3.));
      vec3 mi=abMiniJelly(q,g*pxs/sz,jPhM,kpM)*smoothstep(1.35,1.2,abs(q.x))*smoothstep(.95,.82,q.y)*smoothstep(-1.35,-1.2,q.y);
      vec3 cc=abFlowCol(hh*.7+abT*.02);
      float small=mix(.22,1.,smoothstep(.45,.1,g*pxs/sz));
      float lit=(.5+.55*mid+1.1*uB2.z+1.2*uHit+1.35*abSnW+1.25*abHat+.6*abJellyWave(jPhM)+1.8*kpM);
      col=col*(1.-.22*mi.x)+(cc*(mi.x*lit+mi.z*(.48+.92*abHat))+abP2*mi.y*(.22+.42*bass+.75*abJellyWave(jPhM)))*vec3(.58,.80,1.15)*small;
    }
  }

  // Rising iridescent bubble curtains catching warm golden Anglerfish lantern highlights
  for(int bl=0;bl<2+abZ;bl++){
    float fb=float(bl),zb=4.2-1.5*fb,gb=abG(zb);
    vec2 sb=abM(zb,gb)+cam*.32/zb+vec2(.07*swX,0.);
    col+=abBubbles(sb,s,zb,mix(5.2,3.4,fb),abT*mix(.40,.64,fb)+swim*.030,fb*7.3+2.1,gb*pxs,.26)*mix(.58,.92,fb);
  }

  for(int l=0;l<3+abZ;l++){
    float lf=float(l),gl=abG(5.2-1.3*lf);
    vec2 sl=abM(5.2-1.3*lf,gl)+vec2(.05*swX*(1.+lf),0.);
    vec2 m=abSparkMotes(sl,30.-5.*lf,cam*(1.+lf)*1.2+vec2(abT*(.014+.008*lf),abT*(.036+.018*lf)),lf*4.7+1.9,gl*pxs,.18+.04*lf);
    vec3 pc=abFlowCol(m.y*.75+lf*.22+abT*.028);
    float dep=mix(.50,1.,lf*.5);
    col+=m.x*pc*dep*(.3+max(hat,abHat)*5.4*step(.38,m.y)+snRing*2.8+abSnW*1.8+.58*uB2.w+2.2*uB2.z);
  }

  /* ==========================================================================
     LAYER 4.5: MANTA RAYS
     ========================================================================== */
  vec4 mP=vec4(0.);float mF=-1.,mAA=0.;     // the manta under this pixel (local x y, phase, which); pixel size
  for(int mi=0;mi<2+abZ;mi++){
    float fmi=float(mi);
    float zM=mix(3.6,2.55,fmi),gM=abG(zM),scM=mix(.24,.30,fmi);
    vec2 pM=abM(zM,gM)+cam*.45/zM;
    float mDir=mix(1.,-1.,fmi);
    // FIXED world-space span (100% independent of gM / uZoom -> ZERO speed-up or teleport on zoom!)
    float spanM=5.4;
    // Wrap-seamless phase rate (exact integer multiple of 1/4096 matching c.fc % 4096!)
    float phM=fract(fclk*(36./4096.)+.18+.52*fmi+uSeed.x*.4);
    float mx=mDir*mix(-spanM,spanM,phM);
    float my=mix(.36,-.08,fmi)+.22*sin(mx*.48+fmi*2.6+abT*.16);
    float dyM=.22*.48*cos(mx*.48+fmi*2.6+abT*.16);
    vec2 dm=pM-vec2(mx,my);
    if(abs(dm.x)<scM*1.85&&abs(dm.y)<scM*1.18){
      dm.x*=mDir;
      float pit=atan(dyM*mDir,1.)*.55;
      float cm=cos(pit),sm=sin(pit);
      vec2 qm=vec2(dm.x*cm+dm.y*sm,-dm.x*sm+dm.y*cm)/scM;
      mP=vec4(qm,abT*2.6+fmi*3.1,fmi);mF=smoothstep(1.85,1.65,abs(dm.x)/scM)*smoothstep(1.18,1.,abs(dm.y)/scM);mAA=gM*pxs/scM;
    }
  }
  if(mF>0.){
    vec3 mMain=abJewel(.62+.31*mP.w+abT*.022),mGlow=abJewel(.45+.31*mP.w+abT*.022);
    vec4 mc=abManta(mP.xy,mAA,mP.z,mMain,mGlow,abP3);
    mc*=mF;
    col=col*(1.-mc.a*.88)+mc.rgb*mix(vec3(.70,.86,1.12),vec3(1.),mP.w);
  }

  /* ==========================================================================
     LAYER 5: LURE LIGHT AND CHOMP BURSTS
     ========================================================================== */
  for(int ai=0;ai<2+abZ;ai++){
    float isH1=step(.5,float(ai));
    float zA=mix(2.35,1.65,isH1),gA=abG(zA),scA=mix(.21,.26,isH1);
    vec2 pA=abM(zA,gA)+cam*.48/zA;
    vec2 posA=mix(a2Pos,a1Pos,isH1);
    float dirA=mix(a2Dir,a1Dir,isH1);
    float jawA=mix(a2Jaw,a1Jaw,isH1);
    float chmA=mix(a2Chomp,a1Chomp,isH1);
    float swmA=mix(abT*3.7+2.4+swim*.12,abT*4.2+swim*.16,isH1);
    vec2 loA=abLureOffset(jawA,swmA);
    vec2 lp=posA+vec2(loA.x*dirA,loA.y)*scA;
    float dl=length(pA-lp)/scA;
    float lPulse=.88+.54*mid+1.05*uHit+.80*abHat+1.05*chmA+.42*pulse0;
    vec3 lCol=mix(abP2,vec3(1.,.96,.78),.44+.22*uHit);
    vec3 tint=mix(vec3(.74,.86,1.10),vec3(1.),isH1);
    col+=(mix(abP2,abP0,.35)*exp(-dl*6.)*(.05+.06*lPulse)+lCol*exp(-dl*12.)*(.35+.35*lPulse))*tint;
    // Sparkling marine-snow plankton illuminated inside the lantern's warm golden halo
#if HD>=2
    if(dl<2.2){
      vec2 spM=abSparkMotes(pA,22.,vec2(-abT*.04,abT*.05),9.3+isH1*4.,gA*pxs,.38);
      col+=lCol*spM.x*exp(-dl*1.6)*(.85+1.4*abHat+.8*lPulse)*tint;
    }
#endif
    if(chmA>.01){
      vec2 chCenter=posA+vec2(.56*dirA,.02)*scA;
      vec2 cq=(pA-chCenter)/scA;
      float cr=length(cq);
      float ringR=.10+(1.-chmA)*1.24;
      float ring=exp(-pow((cr-ringR)*11.,2.))*chmA;
      float angC=atan(cq.y,cq.x+1e-6);
      float spk=pow(.5+.5*cos(angC*12.+chmA*10.),7.)*exp(-abs(cr-ringR*.80)*8.5)*chmA;
      col+=(mix(abP2,abP1,.35)*ring*1.95+mix(abP3,vec3(1.),.48)*spk*2.65)*tint;
    }
  }

  /* ==========================================================================
     LAYER 6: EIGHT RIBBON SCHOOLS AND THE TWO BAIT FISH
     ========================================================================== */
  {
    // the second hunter's bait fish (the first one's comes from JS)
    vec2 lo2=abLureOffset(a2Jaw,abT*3.7+2.4+swim*.12);
    vec2 p2Dest=a2Pos+vec2(lo2.x*a2Dir,lo2.y)*.21+vec2(a2Dir*.045,.01*sin(abT*4.));
    vec2 p2Start=a2Pos+vec2(a2Dir*1.15,.15);
    vec2 p2Pos=mix(p2Start,p2Dest,a2PreyProg)+vec2(0.,sin(a2PreyProg*PI)*.12);
    float p2Vis=smoothstep(.02,.18,a2PreyProg)*step(.01,a2PreyProg);
    vec3 preyB=abJewel(.06+abT*.03),preyV=abJewel(.56+abT*.03);
    // eight schools, each a long ribbon of many fish that follows its lane's wave, plus the two bait fish. The loop only
    // finds the front-most fish under this pixel (cheap); it is drawn once after the loop
    float fBest=1e3;
    vec4 fA=vec4(0.),fB=vec4(0.),fC=vec4(0.);   // local x y, species, pixel size / swim phase, colour, kick light, prey / fog, z, vis
    for(int idx=0;idx<10+abZ;idx++){
      float fi=float(idx),isPrey=step(7.5,fi),isP1=step(8.5,fi);
      float fsl=min(fi,7.);
      float pairIdx=floor(fsl*.5),pairSign=mix(-1.,1.,step(mod(fsl,2.),.5));
      float zLane=mix(3.4,1.45,fract(fsl*.37+.18));
      float z=mix(zLane,mix(2.35,1.65,isP1),isPrey);
      float g=abG(z),ax=g*pxs;
      vec2 pz=abM(z,g)+cam*.48/z;
      // the lane: a wave the whole ribbon follows; the school's leader crosses on the fish clock
      float span=5.2,freqTicks=floor((60.+12.*pairIdx+8.*(1.+pairSign))+.5);
      float laneY=mix(-.6,.86,fsl/7.)+.05*sin(fsl*2.1+uSeed.x*6.);
      float waveAmp=.16+.06*sin(abT*.043+fsl);
      float ph=fract(fclk*(freqTicks/4096.)+.137*fsl);
      float lead=pairSign*mix(-span,span,ph);
      float jink=dDir*mix(1.,-1.,step(.5,fract(fsl*.5+.25)));
      vec2 ride=vec2(.11*swX+pairSign*.09*dart,.13*jink*dart);
      float fsz=(.05+.02*fract(fsl*.71))*mix(.8,1.3,smoothstep(3.4,1.45,zLane));
      float Ls=1.5+.9*fract(fsl*.53+.2),th0=fsz*(2.2+1.6*fract(fsl*.29));
      // along the lane (u: behind the leader, 0 .. Ls) and across it (v: off the wave)
      float px=pz.x-ride.x,u=(lead-px)*pairSign;
      float pathY=laneY+waveAmp*sin(px*.72+pairIdx*1.57+abT*.2*pairSign)+.06*cos(px*1.4-abT*.15)+ride.y;
      float slope=waveAmp*.72*cos(px*.72+pairIdx*1.57+abT*.2*pairSign)-.084*sin(px*1.4-abT*.15);
      float v=pz.y-pathY,uu=clamp(u/Ls,0.,1.);
      float th=th0*(.35+.65*sin(PI*uu))*(1.+.3*sin(u*3.1+fsl));
      vec2 cs=vec2(fsz*1.9,fsz*1.15);
      vec2 cid=floor(vec2(u,v)/cs),cf=fract(vec2(u,v)/cs)-.5;
      float hf=h21(cid+fsl*17.3+uSeed.y*11.);
      vec2 jit=(vec2(fract(hf*13.),fract(hf*29.))-.5)*vec2(.4,.36)+vec2(.08*sin(abT*.9+hf*40.),.12*sin(abT*1.3+hf*23.));
      vec2 fl=(cf-jit)*cs;                             // from this cell's fish, in lane units
      float inS=step(0.,u)*step(u,Ls)*step(abs((cid.y+.5)*cs.y),th)*step(.3,hf);
      // the bait fish: the angler's lure draws them in
      vec2 preyPos=mix(p2Pos,a1PreyPos,isP1);
      float preyVis=mix(p2Vis,a1PreyVis,isP1),preyDir=mix(-a2Dir,-a1Dir,isP1);
      float pfz=mix(.088,.102,isP1);
      vec2 dq=mix(vec2(-fl.x,fl.y),(pz-preyPos)*vec2(preyDir,1.),isPrey);
      float fs=mix(fsz*(.85+.3*fract(hf*7.)),pfz,isPrey);
      float vis=mix(inS,step(.01,preyVis)*preyVis,isPrey);
      if(vis>.01&&abs(dq.x)<fs*1.48&&abs(dq.y)<fs*.72&&z<fBest){
        fBest=z;
        float pitch=(1.-isPrey)*(atan(slope*pairSign,1.)*.5+.9*jink*dartV);
        float cp=cos(pitch),sp2=sin(pitch);
        vec2 fLocal=vec2(dq.x*cp+dq.y*sp2,-dq.x*sp2+dq.y*cp)/fs;
        float spFish=mix(mod(fsl+floor(uSeed.z*6.)+floor(hf*1.6),6.),0.,isPrey);
        float cIdx=fract(fsl*.31+spFish*.19+hf*.09+abT*.022+uHue);
        // the kick: a flash runs through the school from the leader back
        float kw=mix(exp(-pow((uu-kT*1.6)*4.,2.))*kAmp+.5*pulse0+.6*rush,pulse0*.75+mix(a2Jaw,a1Jaw,isP1)*.75,isPrey);
        fA=vec4(fLocal,spFish,ax/fs);
        fB=vec4(abT*5.8+hf*30.+fsl*4.,cIdx,kw,isPrey);
        fC=vec4(smoothstep(1.7,3.3,zLane)*(1.-isPrey),z,vis*smoothstep(1.48,1.3,abs(dq.x)/fs)*smoothstep(.72,.6,abs(dq.y)/fs),isP1);
      }
    }
    if(fBest<1e3){
      float isPrey=fB.w;
      vec3 cBody=mix(abJewel(fB.y),preyB,isPrey),cVeil=mix(abJewel(fB.y+.41),preyV,isPrey),cSpk=mix(abJewel(fB.y+.72),vec3(1.,.95,.72),isPrey);
      vec3 fishLant=vec3(0.);
#if HD>=1
      fishLant=abLanternEval(s,fC.y,normalize(vec3(fA.x*.35,fA.y*.55,.76)));
#endif
      vec4 fc=abFish(fA.xy,fA.z,fA.w,mix(fB.x,abT*8.,isPrey),cBody,cVeil,cSpk,fB.z,fishLant);
      vec3 tint=mix(vec3(1.),vec3(.66,.84,1.16),fC.x*.45);
      col=col*(1.-fc.a*fC.z*.86)+fc.rgb*tint*fC.z*mix(1.18-.2*fC.x,1.38,isPrey);
    }
  }

  /* ==========================================================================
     LAYER 7: THE TURTLE AND HER LITTLE ONES
     ========================================================================== */
  // the turtle and her little ones paddling after her (they stroke twice as fast, a little behind and around her)
  {
    float zT=2.15,gT=abG(zT);
    vec2 pT=abM(zT,gT)+cam*.45/zT;
    vec3 cRim=mix(vec3(.22,.92,1.),abP0,.45);
    vec3 cVein=mix(abP2,abP3,.42);
    vec4 tP=vec4(0.);float tF=-1.;
    for(int ti=0;ti<AB_NT+abZ;ti++){
      float fi=float(ti),bb=step(.5,fi);
      float scT=mix(.24,.075+.012*fi,bb);
      float stT=mix(turtleStroke,sin(asin(clamp(turtleStroke,-1.,1.))*2.+fi*1.3),bb);
      vec2 tPos=turtlePos+bb*vec2(-turtleDir*(.32+.17*fi+.03*sin(abT*.4+fi)),.1*(mod(fi,2.)*2.-1.)-.03+.035*sin(abT*.5+fi*2.))+vec2(.03*swX,.012*stT);
      vec2 rT=pT-tPos;
      if(abs(rT.x)<scT*2.3&&abs(rT.y)<scT*1.5){
        rT.x*=turtleDir;
        float pit=.055*cos(abT*1.5+fi)-.03*stT;
        float ct=cos(pit),st2=sin(pit);
        rT=vec2(rT.x*ct+rT.y*st2,-rT.x*st2+rT.y*ct)/scT;
        tP=vec4(rT,gT*pxs/scT,stT);tF=smoothstep(2.3,2.05,abs(rT.x))*smoothstep(1.5,1.3,abs(rT.y));
      }
    }
    if(tF>0.){
      vec4 tc=abSeaTurtle(tP.xy,tP.z,tP.w,cRim,cVein,abP1);
      tc*=tF;
      col=col*(1.-tc.a*.92)+tc.rgb;
    }
  }

  /* ==========================================================================
     LAYER 8: SEVEN RISING JELLIES AND THE THREE DANCERS
              (FIXED WORLD-SPACE SPANS + REAL PULSED MEDUSA KINEMATICS!)
     ========================================================================== */
  // the loop only finds the two front-most jellies under this pixel; they are drawn after it, far one first
  vec4 jA0=vec4(0.),jA1=vec4(0.),jA2=vec4(0.),jB0=vec4(0.),jB1=vec4(0.),jB2=vec4(0.);
  float jzA=1e3,jzB=1e3;
  for(int ii=0;ii<10+abZ;ii++){
    float fi=float(ii),dn=step(6.5,fi),di=fi-7.;
    vec4 hv=fract((fi*vec4(.618,1.31,2.17,.93)+uSeed*vec4(7.,5.,3.,9.))*.1031);hv*=hv+33.33;hv*=hv+hv;hv=fract(hv);
    float z=mix(3.3-.24*fi,1.3-.11*di,dn);
    float g=abG(z);
    vec2 pz=abM(z,g)+cam*.48/z;
    float sz,head,bend=0.,vis=1.,jPh=0.,jAmp=.75;vec2 pos;
    if(dn<.5){
      sz=.1*(.82+.38*hv.w);
      // Individual natural biomechanical swim cycle (~2.0-2.6s), completely independent of uZoom
      float jFreq=.36+.14*hv.z;
      float jClock=swim*(floor(jFreq*1024.+.5)/1024.)*.58+hv.y*12.;
      jPh=fract(jClock);
      jAmp=.68+.24*hv.w;
      // Smooth non-backtracking pulsed ascent integral (surges forward on jet contraction, glides during recoil!)
      float pulsed=floor(jClock)+jPh+.064*sin(TAU*(jPh-.28))+.016*sin(2.*TAU*(jPh-.26));
      float ph=fract(hv.y+pulsed/26.);
      // FIXED world-space vertical span & horizontal lanes (100% decoupled from g / uZoom!)
      float spanY=2.65;
      float spreadX=((fi+.5)/7.-.5)*2.*1.98+(hv.w-.5)*.34;
      float baseHead=(hv.x-.5)*.46;
      float meander=.14*sin(ph*TAU*1.5+fi*2.1+abT*.18);
      head=baseHead+meander;
      bend=-.32*cos(ph*TAU*1.5+fi*2.1+abT*.18);
      float latDrift=.18*sin(ph*TAU+fi*2.1);
      pos=vec2(spreadX+latDrift,0.)+vec2(sin(baseHead),cos(baseHead))*(ph-.5)*spanY*2.;
      vis=clamp(min(ph,1.-ph)*14.,0.,1.);
    }else{
      vec3 dd3=uM2[0]*step(di,.5)+uM2[1]*step(.5,di)*step(di,1.5)+uM2[2]*step(1.5,di);
      vec2 jpa=jp0*step(di,.5)+jp1*step(.5,di)*step(di,1.5)+jp2*step(1.5,di);
      vec2 ab=abUp(dd3.z);
      pos=dd3.xy;
      head=(ab.x-.5)*TAU;
      bend=(ab.y-.5)*2.0;
      jPh=jpa.x;
      jAmp=max(jpa.y,.45);
      // the three dancers swim close to the lens: big glass bells
      sz=(.3+.08*di)*(.92+.14*hv.w);
    }
    vec2 dl=(pz-pos)/sz;
    vec2 ua=vec2(sin(head),cos(head)),ra=vec2(ua.y,-ua.x);
    vec2 q=vec2(dot(dl,ra),dot(dl,ua));
    if(vis>=.01&&q.y<=1.32&&q.y>=-3.15&&abs(q.x)<=2.2&&z<jzB){
#if HD>=2
      float spc=floor(hv.x*4.);
#else
      float spc=floor(hv.x*3.);  // the comb jelly swims at Cinema and up
#endif
      spc=mix(spc,mod(di+floor(uSeed.y*4.),3.),dn);
      vec4 n0=vec4(q,spc,hv.y),n1=vec4(jPh,jAmp,bend,g*pxs*(1.+.1*max(z-2.,0.))/sz);
      vec4 n2=vec4(abT*(.09+.09*hv.w)+hv.x*6.,fract(fi*.618034+hv.z*.19+uSeed.z*.7+abT*.016+uHue),smoothstep(1.5,3.4,z)*(1.-dn),vis*smoothstep(1.32,1.15,q.y)*smoothstep(-3.15,-2.9,q.y)*smoothstep(2.2,2.,abs(q.x)));
      if(z<jzA){jB0=jA0;jB1=jA1;jB2=jA2;jzB=jzA;jA0=n0;jA1=n1;jA2=n2;jzA=z;}
      else{jB0=n0;jB1=n1;jB2=n2;jzB=z;}
    }
  }
  for(int ji=0;ji<2+abZ;ji++){
    float fj=float(ji);
    vec4 j0=mix(jB0,jA0,fj),j1=mix(jB1,jA1,fj),j2=mix(jB2,jA2,fj);
    float jz=mix(jzB,jzA,fj);
    if(jz<1e3){
      abBend=j1.z;abAA=j1.w;abSpin=j2.x;abSoft=1.-.55*lo;
      float jHue=j2.y;
      abC1=abJewel(jHue);abC2=abJewel(jHue+.3);abC3=abJewel(jHue+.58);abC4=mix(abJewel(jHue+.78),vec3(1.,.96,.88),.24);
      vec4 cr=abJelly(j0.xy,j0.z,j0.w,j1.x,j1.y);
      float fz=j2.z,vis=j2.w;
      vec3 deep=mix(vec3(1.),vec3(.6,.8,1.16),fz*.45);
      float gain=(1.+.42*burst+.34*sub+1.15*abSnW+.9*snRing)*mix(1.,.82,fz);
      vec3 e=cr.rgb*gain*deep;
      e/=1.+.46*max(e.r,max(e.g,e.b));
      col=col*(1.-cr.a*vis)+e*vis;
    }
  }

  /* ==========================================================================
     LAYER 9: THE TWO ANGLERFISH
     ========================================================================== */
  abPulse=pulse0;abAge=max(kT,0.);abBeat=kAmp;
  vec3 cRimA=mix(abP0,abFlowCol(abT*.02+.12),.35);
  vec3 cNeoA=mix(abP1,abFlowCol(abT*.02+.52),.35);
  vec4 aP=vec4(0.),aQ=vec4(0.);float aF=-1.;   // the anglerfish under this pixel: local x y, pixel size, which; jaw, chomp, swim
  for(int ai=0;ai<2+abZ;ai++){
    float isH1=step(.5,float(ai));
    float zA=mix(2.35,1.65,isH1),gA=abG(zA),scA=mix(.21,.26,isH1);
    vec2 pA=abM(zA,gA)+cam*.48/zA;
    vec2 posA=mix(a2Pos,a1Pos,isH1);
    float dirA=mix(a2Dir,a1Dir,isH1);
    float jawA=mix(a2Jaw,a1Jaw,isH1);
    float chmA=mix(a2Chomp,a1Chomp,isH1);
    float swmA=mix(abT*3.7+2.4+swim*.12,abT*4.2+swim*.16,isH1);
    vec2 da=pA-posA;
    if(abs(da.x)<scA*1.58&&abs(da.y)<scA*.94){
      da.x*=dirA;
      float pit=.045*sin(swmA*.45)+.085*jawA-.045*chmA;
      float cp=cos(pit),sp2=sin(pit);
      aP=vec4(vec2(da.x*cp+da.y*sp2,-da.x*sp2+da.y*cp)/scA,gA*pxs/scA,isH1);
      aQ=vec4(jawA,chmA,swmA,smoothstep(1.58,1.42,abs(da.x)/scA)*smoothstep(.94,.82,abs(da.y)/scA));aF=1.;
    }
  }
  if(aF>0.){
    vec4 ag=abAngler(aP.xy,aP.z,aQ.x,aQ.y,aQ.z,cRimA,cNeoA,abP2,abP3);
    ag*=aQ.w;
    col=col*(1.-ag.a*mix(.86,.96,aP.w))+ag.rgb*mix(vec3(.74,.86,1.10)*.90,vec3(1.),aP.w);
  }

#if HD>=1
  if(chW.w+chW.x+chW.y*.35>.05){
    int nV=min(int(4.+uDetail*7.),AB_VOL);
    float vs=0.;
    for(int v=AB0;v<nV;v++){
      float fv=(float(v)+.5)/float(nV),dz=mix(1.3,8.5,fv*fv),gv=abG(dz);
      vec2 pv=abM(dz,gv)-cam*.45/dz,dq=pv-vec2(.36*sin(abT*.037),2.1);
      vec2 rs=.5+.5*sin(vec2(dq.x/max(-dq.y,.03))*vec2(28.,14.)+vec2(abT*.11+dz*.05,1.-abT*.08-dz*.04));
      vs+=(rs.x*rs.x*rs.x*.65+rs.y*rs.y*.45)*smoothstep(-1.3,.9,pv.y)*exp(-dz*.15);
    }
    float vq=min(max(vs/float(nV)-.18,0.)*2.2,.5)*smoothstep(.3,.95,abZf);
    col+=mix(abP0,vec3(.08,.38,.92),.45)*vq*vq*(.26+.36*bass+1.05*uB2.w)*.17*(chW.w+chW.x*.72+chW.y*.32);
  }
#endif

  // Crisp bioluminescent snare shockwave ring
  col+=mix(abP2,abP0,.42)*snRing*.28;

  // Deep-sea vignette & hue-preserving HDR highlight compression
  float vg=dot(s*vec2(.76,1.06),s*vec2(.76,1.06));
  col*=1.-.28*vg*sqrt(sqrt(max(vg,0.)));
  col*=1./(1.+.35*uDrop*uDrop);
  float cm=max(max(col.r,col.g),col.b);
  col*=mix(1.,(1.+.42*max(cm-1.,0.))/max(cm,1e-4),step(1.,cm));
  fragColor=vec4(max(mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,1.16),0.),0.);
}
`;
