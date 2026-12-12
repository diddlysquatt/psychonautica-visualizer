const R_HOSHI = `
// HOSHI 88: a superflat smiling cosmos. Original kawaii space characters (ringed planets with banded bodies, chubby
// layered stars, ray-crowned suns, porthole rockets, saucers) with crisp ink outlines and glossy eyes.
// Unlike SOL / UMI (flat parallax packing) the cosmos has real depth: characters are depth-sorted billboards.
// Families: ORRERY (a tilted solar system: every orbit is a rainbow conveyor belt carrying tiny star-folk, planets
// step one slot per beat, alternate orbits counter-rotate, the front half of each orbit passes in front of a singing
// spectrum sun), GALAXY (a more face-on spiral: every orbit turns the same way with Kepler speeds through rigidly
// turning colour arms, a star-faced core), PARADE (perspective rows on a cosmic checker floor marching left/right in
// alternate rows toward a giant spectrum sun sinking on the horizon). Orbit / row k sings band k mod 8 (orbit 0 = sub).
// Zoomed out, giant smiling ringed planets made of hundreds of characters float over the system.
// uP1 [trav beats (+build extra), mt, kick env, snare flash]   uP2 mouths [air, harmony, low lead, lead vocal]
// uP3 [wipe radius, build, breakdown, drop flash]   uP4 [famA, vsA, event+progress, colour shift]
// uP5 [famB, vsB, trav, bar blink]   uM1, uM2: the six palette colours (linear)
vec3 hoC(float i){float k=floor(i+.5);k-=6.*floor(k/6.);
  return uM1*clamp(1.-abs(k-vec3(0.,1.,2.)),0.,1.)+uM2*clamp(1.-abs(k-vec3(3.,4.,5.)),0.,1.);}
const vec3 HOINK=vec3(.014,.006,.04);
const vec3 HOCR=vec3(1.95,1.85,1.65);
float hoAt(float y,float x){float ax=abs(x),ay=abs(y),t=min(ax,ay)/max(max(ax,ay),1e-20),s=t*t;
  float r=((-.0464964749*s+.15931422)*s-.327622764)*s*t+t;r=mix(r,1.5707963-r,step(ax,ay));r=mix(r,3.1415927-r,step(x,0.));return r-2.*r*step(y,0.);}
vec4 hoH(vec2 id,float L){return fract(sin(vec4(dot(id,vec2(127.1,311.7)),dot(id,vec2(269.5,183.3)),dot(id,vec2(419.2,371.9)),dot(id,vec2(113.5,271.9)))+L*7.31)*43758.545);}
float hoEl(vec2 p,vec2 ab){float k0=length(p/ab),k1=length(p/(ab*ab));return k0*(k0-1.)/max(k1,1e-5);}
float hoA(float d,float e){return clamp(.5-.5*d/e,0.,1.);}
float hoBack(float x){x=min(x/.42,1.)-1.;return 1.+2.70158*x*x*x+1.70158*x*x;}
float hoBand(float b){return dot(uB1,step(abs(vec4(b)-vec4(0.,1.,2.,3.)),vec4(.5)))+dot(uB2,step(abs(vec4(b)-vec4(4.,5.,6.,7.)),vec4(.5)));}
float hoOn(float b){return dot(uO1,step(abs(vec4(b)-vec4(0.,1.,2.,3.)),vec4(.5)))+dot(uO2,step(abs(vec4(b)-vec4(4.,5.,6.,7.)),vec4(.5)));}
// five-point star pointing up, outer radius r, inner ratio rf
float hoStar(vec2 p,float r,float rf){
  const vec2 k1=vec2(.809016994,-.587785252),k2=vec2(-.809016994,-.587785252);
  p.x=abs(p.x);p-=2.*max(dot(k1,p),0.)*k1;p-=2.*max(dot(k2,p),0.)*k2;p.x=abs(p.x);p.y-=r;
  vec2 ba=rf*vec2(-k1.y,k1.x)-vec2(0.,1.);float h=clamp(dot(p,ba)/dot(ba,ba),0.,r);
  return length(p-ba*h)*sign(p.y*ba.x-p.x*ba.y);
}
// nearest point of a hex lattice (neighbour distance 1): xy = offset, zw = id
vec4 hoHex(vec2 u){vec4 hc=floor(vec4(u,u-vec2(.5,.8660254))/vec2(1.,1.7320508).xyxy)+.5;
  vec2 a=u-hc.xy*vec2(1.,1.7320508),b=u-(hc.zw+.5)*vec2(1.,1.7320508),v=mix(b,a,step(dot(a,a),dot(b,b)));
  return vec4(v,floor(vec2((u-v).x*2.,(u-v).y/.8660254)+.5));}
float hoHeart(vec2 p){p.x=abs(p.x);vec2 q=p-.5*max(p.x+p.y,0.);
  return mix(sqrt(min(dot(p-vec2(0.,1.),p-vec2(0.,1.)),dot(q,q)))*sign(p.x-p.y),length(p-vec2(.25,.75))-.35355,step(1.,p.y+p.x));}
// a planet's tilted ring (annulus of an ellipse), gradient-corrected distance
float hoRingD(vec2 q,float a){vec2 rq=rot(a)*q;float e=length(rq/vec2(1.,.3)),g=length(vec2(rq.x,rq.y/.09))/max(e,1e-4);
  return (abs(e-.86)-.13)/max(g,.3);}
// v28: the smoothed sub / bass envelope (shared with the shadow generator) and character size / slot spacing for the
// orrery (O) and the galaxy (G): bigger and fewer than before
float hoSb;
#define HOROO 1.18
#define HONO 3.
#define HOROG 1.32
#define HONG 3.75
#if HD>=1
#define HG .5
#else
#define HG 1.
#endif
#if HD>=1
float notchF(float z,float tb){return (step(.5,z)*2.-1.)*tb*TAU/5.+z*TAU;}
#endif
float hoSunD(vec2 q,float n,float ln){float r=length(q),t=1.-2.*abs(fract(hoAt(q.y,q.x)*n/TAU+.5)-.5);
  return min(r-.56,(r-.6-ln*t)*mix(.5,.45,step(.5,ln)));}
// unit silhouettes (movers face +x): 0 ringed planet, 1 star, 2 sun, 4 rocket, 6 saucer (no comets: slot 3 is never drawn)
float hoSil(vec2 q,float ty,float rg,float sa,float aux,float nr,float ln){
#ifdef PHONE
  if(ty<.5)return min(length(q)-.6,mix(1e3,hoRingD(q,sa),rg));
  if(ty<1.5)return hoStar(rot(sa)*q,.95,.5)-.08;
  if(ty<3.5)return hoSunD(q,nr,ln);
  if(ty<5.5){
    vec2 f=rot(-.7)*vec2(q.x+.42,abs(q.y)-.3);
    return min(min(hoEl(q-vec2(.06,0.),vec2(.8,.36)),hoEl(f,vec2(.26,.12))),hoEl(q-vec2(-.78-.12*aux,0.),vec2(.24+.14*aux,.15)));
  }
  return min(min(length(q-vec2(0.,.2))-.33,hoEl(q-vec2(0.,-.1),vec2(.98,.34))),max(abs(q.x)-(.22-(q.y+.2)*.5),max(q.y+.2,-q.y-.45-.5*aux)));
#else
  float d=min(length(q)-.6,mix(1e3,hoRingD(q,sa),rg));
  d=mix(d,hoStar(rot(sa)*q,.95,.5)-.08,step(.5,ty));
  d=mix(d,hoSunD(q,nr,ln),step(1.5,ty));
  vec2 f=rot(-.7)*vec2(q.x+.42,abs(q.y)-.3);
  float rk=min(min(hoEl(q-vec2(.06,0.),vec2(.8,.36)),hoEl(f,vec2(.26,.12))),hoEl(q-vec2(-.78-.12*aux,0.),vec2(.24+.14*aux,.15)));
  d=mix(d,rk,step(3.5,ty));
  // v18 saucer: dome, disc and a tractor beam that the bass pumps longer
  float us=min(min(length(q-vec2(0.,.2))-.33,hoEl(q-vec2(0.,-.1),vec2(.98,.34))),max(abs(q.x)-(.22-(q.y+.2)*.5),max(q.y+.2,-q.y-.45-.5*aux)));
  return mix(d,us,step(5.5,ty));
#endif
}
// kawaii face in face units: big glossy eyes with two glints, happy closed arcs (singing / sleepy), heart eyes,
// star eyes, a wink; cheeks; a smile that opens into a round singing "o" with a tongue
vec3 hoFace(vec3 col,vec2 f,float pf,float mo,float bl,float slp,vec4 h,float lod,float eo){
  float lw=max(.075,1.25*pf),ex=mix(fract(h.w*7.77+h.y*3.1),eo,step(0.,eo)),op=(1.-bl)*(1.-slp);
  float happy=max(step(ex,.16),step(.5,slp)),star=(1.-happy)*step(ex,.36)*step(.15,op),cl=max(happy,step(op,.15));
  col=mix(col,mix(col,vec3(1.9,.35,.6),.62),hoA(length(vec2(abs(f.x)-.58,f.y+.2)/vec2(.17,.11))-1.,pf)*step(.2,h.w)*lod);
  vec2 e=vec2(abs(f.x)-.34,f.y-.14)-vec2(sin(uP1.y*.9+h.y*6.),cos(uP1.y*.7+h.z*6.))*.05*(1.-slp);
  vec2 ea=vec2(abs(f.x)-.34,f.y-.08);
  // one eye distance: glossy oval, happy closed arc (singing / sleepy) or a star eye (events)
  float dE=mix(mix((length(e/vec2(.14,.2*max(op,.08)))-1.)*.14,max(abs(length(ea)-.13)-lw*.5,-ea.y),cl),hoStar(e,.22,.5)-.025-lw*.6,star);
  col=mix(col,HOINK,hoA(dE,pf)*lod);
  col=mix(col,vec3(2.2,1.8,.25)*(1.+.6*uO2.y),hoA(dE+lw*.6,pf)*star*lod);
  col=mix(col,vec3(1.6),hoA(length(e-vec2(.045,.08))-.055,pf)*step(.3,op)*(1.-cl)*(1.-star)*lod);
  // mouth: a closed smile, or a round singing "o" with a tongue
  vec2 m=vec2(f.x,f.y+.3);
  float om=smoothstep(.1,.25,mo),ry=.03+.25*mo,dm=hoEl(m,vec2(.13+.09*mo,ry));
  col=mix(col,mix(vec3(.6,.02,.08),vec3(1.7,.4,.55),hoA(length(m-vec2(0.,-ry*.7))-ry*.55,pf)),hoA(dm,pf)*om*lod);
  col=mix(col,HOINK,hoA(mix(max(abs(length(m-vec2(0.,.2))-.24)-lw*.5,m.y-.12),abs(dm)-lw*.5,om),pf)*lod);
  return col;
}
// v28 a polished giant planet (the flyby of the giant-planet event and the giants riding the outer orbits): a smooth
// banded body with a crisp cel terminator, a cool bounce light, a lit rim and a vinyl gloss; a three-band ring with a
// gap and fine grooves whose shadow falls across the body; a small moon; a small calm face. v = offset / body radius.
vec3 hoGiant(vec3 col,vec2 v,float pq,vec4 hg,float cs,float mt,float sb,float mo,float bl,float fc){
  float ga=-.4+.5*hg.x,r=length(v);vec2 rq=rot(ga)*v;
  const vec3 L3=vec3(-.5,.6,.62);
  float ci=floor(hg.y*6.);vec3 c1=hoC(ci+cs),c2=hoC(ci+cs+2.),c3=hoC(ci+cs+4.);
  // body: bands follow the ring plane, gently wavy, three palette colours, a cream pinstripe on every edge
  float yb=rq.y*3.1+.16*sin(rq.x*2.6+hg.z*6.+mt*.25),bi=floor(yb),bf=fract(yb),m3=bi-3.*floor(bi/3.);
  vec3 bc=mix(c1,mix(c2*.9,c3,step(1.5,m3)),step(.5,m3));
  bc=mix(bc,HOCR*1.05,hoA((.5-abs(bf-.5))/3.1-max(.006,pq*.6),pq)*.85);
  // a storm oval with a cream eye
  vec2 so=(rq-vec2(.36,-.3))/vec2(.21,.12);float sd=length(so);
  bc=mix(bc,mix(c3*1.1,HOCR*1.1,step(sd,.45)),hoA((sd-1.)*.12,pq));
  bc=mix(bc,HOINK,hoA(abs(sd-1.)*.12-max(.005,pq*.5),pq)*.75);
  // the ring's shadow across the body
  vec2 sq=rot(ga)*(v-vec2(.1,-.15));float es=length(sq/vec2(1.,.26));
  bc*=1.-.42*hoA((abs(es-1.62)-.38)*.26,pq)*step(.022,abs(es-1.555));
  // cel shading: sphere normal, a crisp terminator, a cool shadow, a bounce light on the dark edge, a lit rim, gloss
  vec3 N=vec3(v,sqrt(max(1.-r*r,0.)));float dif=dot(N,L3),aaD=pq*2.5+.004,lit=smoothstep(-aaD,aaD,dif-.08);
  vec3 cb=mix(bc*vec3(.38,.34,.66)+vec3(.01,.005,.035),bc,lit);
  cb=mix(cb,mix(c2,vec3(.35,1.1,1.2),.5)*.75,hoA(.9-r,pq)*smoothstep(0.,-.25,dif)*.9);
  cb=mix(cb,HOCR*1.25,hoA(abs(r-.95)-max(.012,pq*.6),pq)*smoothstep(.25,.6,dif)*.85);
  vec2 gq=rot(.7)*(v-vec2(-.4,.47));
  cb=mix(cb,HOCR*1.3,hoA((length(gq/vec2(.2,.085))-1.)*.085,pq)*.92);
  cb=mix(cb,HOCR*1.3,hoA(length(v-vec2(-.64,.2))-.045,pq)*.9);
  // a small calm face low on the body: glossy eyes with glints, cheeks, a smile that opens on the vocals
  vec2 f=(v-vec2(.05,-.18))/.34;float pf=pq/.34;
  vec2 e=vec2(abs(f.x)-.42,f.y-.05);float dE=(length(e/vec2(.15,.21*(1.-.9*bl)+.02))-1.)*.15;
  cb=mix(cb,mix(cb,vec3(1.9,.4,.6),.55),hoA(length(vec2(abs(f.x)-.78,f.y+.22)/vec2(.17,.1))-1.,pf)*fc);
  cb=mix(cb,HOINK,hoA(dE,pf)*fc);
  cb=mix(cb,vec3(1.7),hoA(length(e-vec2(.05,.08))-.06,pf)*step(bl,.5)*fc);
  vec2 m=vec2(f.x,f.y+.3);float ry=.03+.2*mo,dm=hoEl(m,vec2(.12+.07*mo,ry));
  cb=mix(cb,vec3(.55,.03,.08),hoA(dm,pf)*smoothstep(.1,.25,mo)*fc);
  cb=mix(cb,HOINK,hoA(mix(max(abs(length(m-vec2(0.,.18))-.22)-.035,m.y-.1),abs(dm)-.035,smoothstep(.1,.25,mo)),pf)*fc);
  // ring: an inner palette band, a cream band past the gap, an outer accent band; grooves, ink edges
  float e2=length(rq/vec2(1.,.26)),g=length(vec2(rq.x,rq.y/.0676))/max(e2,1e-4),rs=1./max(g,.3),dRg=(abs(e2-1.62)-.38)*rs;
  vec3 rc=mix(mix(c3*1.05,HOCR*.98,step(1.57,e2)),c2,step(1.84,e2))*(1.+.35*sb);
  rc=mix(rc,rc*.6,hoA((abs(fract(e2*14.)-.5)/14.-.004)*rs,pq)*smoothstep(.03,.012,pq)*step(1.6,e2));
  rc=mix(rc,mix(HOINK,rc,.25),hoA((abs(e2-1.545)-.02)*rs,pq));
  rc*=mix(.62,1.,smoothstep(-.1,.2,rq.x*-.5+rq.y*.6+.3));
  float rF=max(step(1.,r),step(rq.y,0.)),ringOn=hoA(dRg,pq)*rF;
  // moon
  float ma=mt*.3+hg.w*TAU;vec2 mv=(v-vec2(cos(ma)*2.25,sin(ma)*.55))/.2;float mr=length(mv),mB=step(0.,sin(ma));
  vec3 mN=vec3(mv,sqrt(max(1.-mr*mr,0.)));float mlit=smoothstep(-.05,.05,dot(mN,L3)-.1);
  vec3 mc=mix(c1*vec3(.4,.36,.66),mix(c1,HOCR,.35),mlit);
  mc=mix(mc,mc*.62,hoA(min(length(mv-vec2(.3,.25))-.22,length(mv-vec2(-.35,-.3))-.16),pq/.2));
  mc=mix(mc,HOINK,hoA(abs(mr-1.)*.2-max(.012,pq*.7),pq));
  float mA=hoA((mr-1.)*.2-max(.012,pq*.7),pq);
  float sh=clamp(.5-.5*dot(v/max(r,1e-3),vec2(-.64,.77)),0.,1.);
  vec3 o=mix(col,mc,mA*mB);
  o=mix(o,cb,hoA(r-1.,pq));
  o=mix(o,HOINK,hoA(abs(r-1.)-max(mix(.01,.03,sh),pq*.8),pq));
  o=mix(o,rc,ringOn);
  o=mix(o,HOINK,hoA(abs(dRg)-max(.014,pq*.8),pq)*rF);
  return mix(o,mc,mA*(1.-mB));
}
#if HD>=1
// V19 DETAIL RANGE (Native and up; HD 0 never sees any of this)
// Per-frame scene values the shadow generator needs (a second, shading-free pass over the same billboards)
float gGRot,gRho0,gSp,gTilt,gYh,gH,gRw,gLg,gZ0,gSw,gTb,gTr,gRate,gGd,gFGal,gFPar,gVsI,gKick,gBsS,gSnE,gBrk,gEBig,gPx,gRh;
vec4 gT,gBE;vec2 gSc;
// is world point p under a character standing above depth zT? 1 = covered. Same generator as the main loop, one hoSil call site
float hoCast(vec2 p,float zT){
  vec2 q=p-gSc,P=vec2(q.x,q.y/gTilt);float rho=length(P),phi=hoAt(P.y,P.x),kp=mix((rho-gRho0)/gSp,(pow(max(rho,1e-4),.3)-.6598)/.0594,gFGal),uH=gYh-p.y;
  float kmin=max(ceil(log(max((gH-2.85*gRw)/max(uH,1e-5)/gZ0,1e-9))/gLg),-16.),kmax=floor(log(max(gH/max(uH,1e-5)/gZ0,1e-9))/gLg);
  float best=max(hoA(length(p-gSc)-gRh*.62,gPx)*step(zT+1e-3,0.)*(1.-gFPar),0.);
  int n=18+int(min(uZoom,0.));
  for(int i=int(min(uZoom,0.));i<n;i++){
    float fi=float(i),ci=floor(fi*.5),par=fi-2.*ci;
    float kk=floor(kp+.5)-4.+ci;vec4 hr=hoH(vec2(kk,3.),gVsI);
    float rc=gRho0+gSp*kk,Ro=gSp*mix(mix(.27,.38,hr.y),mix(.5,.62,hr.y),step(.42,hr.x))*min(1.,.6+.2*max(kk,0.));
    rc=mix(rc,pow(max(.6598+.0594*kk,.05),3.3333),gFGal);Ro=mix(Ro,.092*pow(max(rc,1e-3),.85)*(1.+.25*smoothstep(4.,12.,kk)),gFGal);Ro*=mix(HOROO,HOROG,gFGal);
    float N=max(3.,floor(TAU*max(rc,.01)/(Ro*mix(HONO,HONG,gFGal)))),dirO=mix(gGd*(1.-2.*mod(kk,2.)),gGd,gFGal);
    float ak=mix(dirO*gSw*TAU/N,gGd*gSw*.5*TAU/27.,gFGal)+hr.z*TAU,xo=(phi-ak)*N/TAU,jo=floor(xo+.5);jo+=par*(step(jo,xo)*2.-1.);
    float ph=jo*TAU/N+ak;vec2 cs2=vec2(cos(ph),sin(ph));
    float k=kmin+ci,Zk=gZ0*exp(gLg*k),dirR=gGd*(mod(k,2.)*2.-1.),st=gTb*gRate+fract(k*.618)+(gTr-gTb)*gRate,W=2.3*gRw;
    float hop=sin(PI*min(fract(st)/.42,1.)),off=dirR*W*(floor(st)+hoBack(fract(st))),xr=(p.x*Zk-off)/W,jr=floor(xr+.5);
    jr+=par*(step(jr,xr)*2.-1.);
    float Rr=gRw/Zk,bnd=mod(mix(kk,k,gFPar),8.);vec4 gs4=step(abs(vec4(floor(bnd*.5))-vec4(0.,1.,2.,3.)),vec4(.5));
    float phB=fract(gTb*dot(vec4(1.,1.,1.,2.),gs4)+dot(vec4(0.,.5,.25,.25),gs4)-mix(kk,k,gFPar)*.06+gEBig*ph/TAU);
    float hopB=4.*phB*(1.-phB)*dot(gBE,gs4)*(1.-.7*gBrk),A=Ro*(.5+.3*gEBig)*hopB*(1.-.45*gs4.w);
    vec2 cen=mix(gSc+vec2(cs2.x,cs2.y*gTilt)*(rc+A*mix(1.,clamp(cs2.y*3.,-1.,1.),abs(cs2.y))),vec2((jr*W+off)/Zk,gYh-gH/Zk+Rr*(1.+(.18*hop+.32*hopB)*(1.-gBrk))),gFPar);
    float band=bnd,z=mix(-cs2.y*rc,-Zk,gFPar);
    float R=mix(Ro*(1.-mix(.36,.26,gFGal)*cs2.y)*(1.+.12*gKick*step(band,1.5)+.04*gKick+.2*gBsS*step(abs(band-2.5),1.)+.1*hopB+.05*gSnE),Rr*(1.+.06*gKick+.1*gBsS),gFPar);
    R*=mix(1.,smoothstep(6.,16.,R/gPx),(1.-gFPar)*smoothstep(.55,.3,uZoom));
    float ok=mix(step(-.5,kk)*mix(1.,step(h21(vec2(mod(jo,N),kk)+gVsI*.13),.64),1.-gFGal),step(k,kmax)*step(0.,uH)*step(2.5,Rr/gPx),gFPar)*step(zT+1e-3,z)*step(1.,R/gPx);
    float gIn=fract((ph-2.4*log(max(rc,1e-3))+gGRot)/TAU*2.);float gLn=gFGal*step(.57,gIn)*step(gIn,.96);R*=1.-.37*gLn;ok*=mix(1.,step(.05,gIn)*step(gIn,.47),gFGal)*mix(1.,step(kk,12.5),(1.-gFGal)*(1.-gFPar));
    if(ok<.5)continue;
    vec2 dv=mix(vec2(-cs2.y,cs2.x*gTilt)*dirO,vec2(dirR,0.),gFPar),id=mix(vec2(mod(jo,N),kk),vec2(mod(jr,256.),k),gFPar);id-=256.*floor(id/256.);
    vec4 h=hoH(id,band+gVsI*.37);float ty=dot(step(gT,h.yyyy),vec4(1.));ty=mix(ty,6.,step(3.5,ty)*step(.5,h.z));
    ty=mix(ty,mix(mix(1.,6.,step(.5,h.z)),6.,gFGal),step(abs(ty-3.),.5));
    vec2 v=(p-cen)/max(R,1e-5);
    float mv=step(2.5,ty)*step(ty,4.5),sx=step(0.,dv.x)*2.-1.;
    vec2 qv=rot(-clamp(hoAt(dv.y,abs(dv.x)),-1.1,1.1)*mv)*(v*vec2(mix(1.,sx,mv),1.));
    float sa=mix((h.w-.5)*.9,(step(.5,h.z)*2.-1.)*gTb*TAU/5.+h.z*TAU,step(.5,ty)*step(ty,1.5));
    float d=hoSil(qv,ty,step(.42,h.z),sa,.35+.65*gKick,12.,.34)*R;
    best=max(best,hoA(d,gPx*1.4));
  }
  return best;
}
// printed fine art inside a character (or along a belt): coloured ink in the character's own frame, octaves doubling in
// frequency, each appearing only once its cells are several pixels wide. Staggered, rotated per octave and with cells
// missing at random so it never reads as a screen-door grid. Coverage per octave is capped; the colours are palette inks.
vec3 hoEngrave(vec3 col,vec2 q,float pq,float sd,vec3 a1,vec3 a2,float amt){
  int nO=1+HD+int(min(uZoom,0.));
  for(int o=int(min(uZoom,0.));o<nO;o++){
    float fo=float(o),so=11.*pow(2.,fo),fad=smoothstep(3.2,8.,1./(so*pq));
    if(fad<.004)break;
    vec2 g=rot(.61*fo+sd*5.)*q*so;g.x+=.5*mod(floor(g.y),2.);
    vec2 id=floor(g),f=fract(g)-.5;float hh=h21(id+fo*17.+sd*91.),mt3=mod(fo,3.);
    float d=mix(mix(length(f)-.2,hoStar(f,.42,.5),step(.5,mt3)),max(abs(length(f)-.3)-.05,-f.y-.1),step(1.5,mt3))/so;
    float a=hoA(d,pq)*fad*step(hh,.72)*amt*(.8-.09*fo);
    col=mix(col,mix(a1,a2,step(.5,fract(hh*7.+fo*.5))),a);
  }
  return col;
}
// a far plane of tiny star-folk behind the system: ink-outlined stars, ringed planets and sunbursts with faces once they are big enough
vec3 hoFolk(vec3 col,vec2 p,float L,float px,float cs,float arm,float vsI,float tb){
  float sc=.125*exp(-.40*L);
  vec2 u=(p+vec2(L*.37,L*.23))/sc;vec4 hx=hoHex(u),h=hoH(hx.zw+L*91.,vsI+L);
  if(h.y>.46-.05*L)return col;
  float R=sc*(.13+.13*h.x)*(1.+.25*hoBand(mod(hx.z+L,8.)));if(R/px<1.5)return col;
  vec2 q=(hx.xy-(h.zw-.5)*.3)*sc/R;
  float t=floor(h.w*3.),d=mix(mix(hoStar(rot(notchF(h.z,tb))*q,.95,.5)-.05,min(length(q)-.62,hoRingD(q,h.z*2.-1.)),step(.5,t)),hoSunD(q,9.,.34),step(1.5,t));
  float dep=mix(1.,.72,L/6.);
  vec3 c=hoC(h.x*6.+cs+arm+L)*dep*(1.+.5*hoOn(mod(hx.z+L,8.)));
  float alp=mix(.92,.55,L/6.);
  col=mix(col,mix(HOINK,c*.3,min(L/4.,1.)),hoA(d*R,px)*alp);
  col=mix(col,c,hoA((d+.13)*R,px)*alp);
  if(R/px>7.){float pq=px/R;
    col=mix(col,HOINK,hoA(length(vec2(abs(q.x)-.25,q.y-.1))-.085,pq));
    col=mix(col,HOINK,hoA(max(abs(length(q-vec2(0.,.1))-.2)-.03,q.y+.02),pq));
    if(R/px>16.)col=mix(col,vec3(1.8),hoA(length(vec2(abs(q.x)-.21,q.y-.13))-.03,pq));}
  return col;
}
#endif
// ---- 9 Dec: crowds of little dancing guys, the whirlpool
float hoSeg(vec2 p,vec2 a,vec2 b){vec2 pa=p-a,ba=b-a;return length(pa-ba*clamp(dot(pa,ba)/dot(ba,ba),0.,1.));}
// a little dancing guy in units of its size (feet near y=-.95, head near .7): bodies 0 round blob, 1 star, 2 ringed
// planet, 3 sun; dances 0 hop, 1 both arms up, 2 sway, 3 step and spin (half of them dance on the off-beat). Ink stick
// limbs, an ink outline, a cel shadow, a gloss; eyes from about 6 px, a smile and cheeks from about 10 px; below about
// 3 px only a crisp coloured dot. pr = one pixel in the guy's units, en = how hard they dance.
vec3 hoGuy(vec3 col,vec2 v,float pr,vec4 h,float tb,float en,vec3 bc,vec3 ac){
  float dn=floor(h.y*4.),kd=floor(h.x*4.),bt=tb+.5*step(.6,h.z),bp=fract(bt),e=en*smoothstep(0.,.12,bp)*(1.-bp)*(1.-bp)*1.25,al=mod(floor(bt),2.);
  float d1=step(abs(dn-1.),.5),hp=step(dn,.5);
  v=rot(step(abs(dn-2.),.5)*.3*sin(PI*bt)*en)*(v+vec2(0.,.95))-vec2(0.,.95);
  vec2 B=vec2(0.,.1+(.06+.16*hp)*e),b=v-B;
  float lim=smoothstep(.26,.19,pr),ow=max(.09,1.1*pr)*smoothstep(.3,.2,pr),lr=max(.08,.7*pr);
  float isS=step(abs(kd-1.),.5),isP=step(abs(kd-2.),.5),isU=step(2.5,kd);
  float dB=mix(length(b)-mix(mix(.5,.42,isP+isU),.62,smoothstep(.2,.3,pr)),hoStar(rot(step(abs(dn-3.),.5)*(al*2.-1.)*e*1.2+(h.w-.5)*.5)*b,.68,.5)-.04,isS);
  vec2 rq=rot(-.35+.5*(h.w-.5))*b;float dR=mix(1e3,(abs(length(rq/vec2(.82,.25))-1.)-.2)*.3,isP);
  float dD=min(dR,mix(1e3,hoSunD(b/.74,9.,.3)*.74,isU));
  float up=mix(1.2,1.9,d1)*e,uL=up*mix(1.-al,1.,d1),uR=up*mix(al,1.,d1);
  vec2 sL=B+vec2(-.36,0.),sR=B+vec2(.36,0.);
  float dL=min(min(hoSeg(v,sL,sL+.44*vec2(-cos(uL-.6),sin(uL-.6))),hoSeg(v,sR,sR+.44*vec2(cos(uR-.6),sin(uR-.6)))),
    min(hoSeg(v,B+vec2(-.17,-.3),vec2(-.24,-.92+.2*e*mix(al,.5,hp))),hoSeg(v,B+vec2(.17,-.3),vec2(.24,-.92+.2*e*mix(1.-al,.5,hp)))))-lr;
  col=mix(col,HOINK,hoA(dL,pr)*lim);
  col=mix(col,HOINK,hoA(min(dB,dD)-ow,pr));
  col=mix(col,ac,hoA(dD,pr));
  col=mix(col,mix(bc*vec3(.42,.38,.72)+vec3(.012,.006,.04),bc,smoothstep(-pr,pr,.1-.55*b.x+.62*b.y)),hoA(dB,pr));
  col=mix(col,ac*1.1,hoA(dR,pr)*step(rq.y,0.));
  col=mix(col,HOINK,hoA(abs(dR)-ow*.4,pr)*step(rq.y,0.)*isP*step(pr,.3));
  float fc=smoothstep(.2,.14,pr),fc2=smoothstep(.11,.07,pr);vec2 ee=vec2(abs(b.x)-.16,b.y-.04);
  col=mix(col,HOINK,hoA(length(ee/vec2(1.,1.25))-max(.075,.55*pr),pr)*fc);
  col=mix(col,vec3(1.7),hoA(length(ee-vec2(.025,.045))-.028,pr)*fc2);
  col=mix(col,HOINK,hoA(max(abs(length(b-vec2(0.,.02))-.17)-max(.028,.45*pr),b.y+.06),pr)*fc2);
  col=mix(col,mix(col,vec3(1.9,.4,.6),.6),hoA(length(vec2(abs(b.x)-.3,b.y+.1)/vec2(1.,.7))-.07,pr)*fc2*(1.-isS));
  col=mix(col,HOCR*1.2,hoA(length(rot(.7)*(b-vec2(-.2,.24))/vec2(1.,.5))-.075,pr)*fc*(1.-.5*isS));
  return col;
}
// one layer of a crowd on a log-spiral lattice of the plane (q / tilt). The lattice is conformal, so every cell is a
// square at every radius: the guys shrink smoothly toward the centre (the far end) and the lanes wind inward as spiral
// arms. nA cells round a turn across the lanes, pitch bb (bb*nA a whole number, so the lattice closes round the circle);
// tw winds it tighter; fl moves the guys (y: inward along the lanes, x: round the circle). Presence: dens.y in the arms
// (arm phase aw of arms arms per turn), dens.x between them; bt.x 1 / -1 keeps them on / off the orrery belts.
vec3 hoCrowd(vec3 col,vec2 q,float tilt,float nA,float bb,float rotA,float tw,vec2 fl,float px,float cs,float tb,float en,float seed,float arms,vec2 aw,vec2 dens,vec4 bt,float far,vec3 cool,float glo,float dst,float cIn){
  vec2 P=vec2(q.x,q.y/tilt);float L=log(max(length(P),1e-5)),ph=hoAt(P.y,P.x)+tw*L,k=nA/TAU;
  vec2 ci=floor(vec2((ph+rotA-bb*L)*k,(L+bb*ph)*k)+fl),id=ci-vec2(nA,bb*nA)*floor(ci.x/nA);id=mod(id,512.);
  vec4 h=hoH(id,seed);
  vec2 cc=(ci+.5-fl)/k;
  float phc=(cc.x-rotA+bb*cc.y)/(1.+bb*bb),Lc=cc.y-bb*phc,rC=exp(Lc);phc-=tw*Lc;
  float R=.47/(k*sqrt(1.+bb*bb))*rC*tilt,rp=R/px;
  float aP=fract((id.x+.5)*arms/nA),inA=step(aw.x,aP)*step(aP,aw.y);
  float ub=(rC-bt.y)/bt.z,fb=abs(ub-floor(ub+.5));
  float bm=mix(1.,step(fb,bt.w)*step(-.5,ub)*step(ub,6.4),step(.5,bt.x))*mix(1.,1.-step(fb,bt.w+.06)*step(-.6,ub)*step(ub,6.6),step(bt.x,-.5));
  vec2 cen=vec2(cos(phc),sin(phc)*tilt)*rC;
  float on=step(h.w,mix(dens.x,dens.y,inA))*bm*smoothstep(.6,1.3,rp)*step(cIn,length(cen));
  if(on>.001){
    float dk=far*(1.-smoothstep(-2.4,0.,Lc));
    vec3 bc=hoC(h.z*6.+cs)*glo,ac=hoC(h.z*6.+cs+2.+2.*floor(h.y*2.))*glo;
    bc=mix(bc,cool,.5*dk)*(1.-.4*dk);ac=mix(ac,cool,.5*dk)*(1.-.4*dk);vec2 v=(q-cen)/R;float pr=px/R;
    // dust: a crisp round dot (a four-point twinkle for some), no ink, so the fine end never turns to speckle
    vec2 a4=abs(v-vec2(0.,.1));float dDot=mix(length(v-vec2(0.,.1))-max(.3,.8*pr)*(.55+.45*glo),(a4.x*a4.y*6.+max(a4.x,a4.y)-.55*glo)*.5,step(.8,h.y));
    col=mix(col,mix(hoGuy(col,v,pr,h,tb,en,bc,ac),mix(col,mix(mix(vec3(1.9,1.75,1.4),vec3(1.2,1.6,2.1),step(.45,h.x))*(.75+.3*glo)*(1.-.35*dk),bc*1.25,step(.68,h.z)),hoA(dDot,pr)),dst),on);
  }
  return col;
}
// the whirlpool ground (also the orrery's deep space, dimmer): deep ink space falling away to a far centre, three great
// candy ribbons winding inward (pitch 1.6) with ink keylines, a border stripe carrying a chain of dots that steps inward
// one dot a beat, a main band, a cream pinstripe and an accent stripe. The ribbons are wide at the rim (the giant arm
// crossing the foreground) and finer only toward the far centre, where they merge into their mean colour before they
// could shimmer.
vec3 hoWhirl(vec2 q,float tilt,float px,float cs,float tb,float rotA,float tw,float gain,float mL,float hat){
  vec2 P=vec2(q.x,q.y/tilt);float rho=max(length(P),1e-5),L=log(rho),ph=hoAt(P.y,P.x)+tw*L;
  const float bR=1.6,nR=3.,wR=.6;
  float rr=(ph+rotA-bR*L)*nR/TAU,ri=floor(rr),f=rr-ri,a=f/wR,ri3=ri-3.*floor(ri/3.);
  float pa=px/(rho*tilt)*nR/TAU*1.887,pA=pa/wR,dk=1.-smoothstep(-3.,-.2,L);
  vec3 sp=mix(vec3(.012,.006,.045),vec3(.05,.02,.13),dk*.7)+hoC(ri3*2.+cs+1.)*.2*mL*step(gain,.98);   // (the orrery's gaps glow with the mids; the whirlpool's stay ink)
  vec3 c1=hoC(ri3*2.+cs),c2=hoC(ri3*2.+cs+3.),c3=hoC(ri3*2.+cs+1.);
  float fd=smoothstep(.16,.06,pA);
  vec3 rc=c1*(.72+.5*mL)*mix(1.,1.18,smoothstep(.3,.1,abs(a-.4)));
  // a two-tone print of chevrons pointing inward along the main band, stepping inward one chevron a beat
  float tc=(L+bR*ph)*nR/TAU/(wR*.5)+floor(tb)+hoBack(fract(tb))+abs(a-.485)*2.4,tcf=abs(fract(tc)-.5);
  rc=mix(rc,rc*.68,hoA((.36-tcf)*.5,pA*1.2)*step(.2,a)*step(a,.77)*smoothstep(.1,.04,pA));
  rc=mix(rc,c2*(.85+.3*mL),step(a,.17)*fd);
  rc=mix(rc,HOCR*.95,step(.79,a)*step(a,.85)*fd);
  rc=mix(rc,c3*.9,step(.85,a)*fd);
  rc=mix(rc,HOINK,hoA(min(abs(a-.17),min(abs(a-.79),abs(a-.85)))-max(.012,.7*pA),pA)*fd);
  float td=(L+bR*ph)*nR/TAU/(wR*.25)+floor(tb)+hoBack(fract(tb)),di=floor(td),alt=step(.5,fract(di*.5));
  float dd=length(vec2((td-di-.5)*.25,a-.085))-.055;
  rc=mix(rc,mix(HOCR,c3*1.3,alt)*(1.+1.6*hat*(1.-alt)),hoA(dd,pA)*fd);
  rc=mix(rc,HOINK,hoA(abs(dd)-max(.008,.5*pA),pA)*fd*smoothstep(.1,.05,pA));
  rc=mix(rc*(1.-.5*dk),vec3(.04,.03,.16),.35*dk);
  vec3 o=mix(sp,rc*gain,hoA(max(-f,f-wR),pa));
  o=mix(o,HOINK,hoA(min(min(f,1.-f),abs(f-wR))-max(.012,.9*pa),pa));
  return mix(o,mix(sp,c1*.35*gain,.6),smoothstep(.12,.35,pa));
}
void realm(){
  vec2 p0=scr();
  float wr=uP3.x;
  vec4 C=mix(uP4,uP5,step(length(p0),wr));
  float ev=floor(uP4.z),evp=fract(uP4.z),evb=evp*16.,fam=C.x,vs=C.y,csN=floor(uP4.w/4.),ramp=uP4.w-4.*csN;
  float tr=uP1.x,mt=uP1.y,kick=uP1.z,prA=floor(uP1.w/256.)*.0101,hw0=uP1.w-256.*floor(uP1.w/256.),htA=floor(hw0*.5)*.01,bsS=hw0-2.*floor(hw0*.5),bld=uP3.y,brk=uP3.z,aiA=floor(uP3.w*.5)*.01,dfl=uP3.w-2.*floor(uP3.w*.5),tb=uP5.z;
  float fW=step(2.5,fam),fPar=step(1.5,fam)-fW,fGal=step(.5,fam)-step(1.5,fam);
  // events: 1 heart eyes, 2 spin storm, 3 chorus, 4 giant planet, 5 star shower (stars and saucers, no comets), 6 rocket parade
  float eG=step(abs(ev-4.),.5),eSp=step(abs(ev-2.),.5),eRk=step(abs(ev-6.),.5),eUfo=step(abs(ev-8.),.5),eFly=max(max(step(abs(ev-5.),.5),eRk),eUfo);
  float eBig=step(abs(ev-7.),.5)*smoothstep(0.,1.5,evb)*(1.-smoothstep(13.,16.,evb));
  // v18 bounce: orbit / row groups dance to their own range. Bass groups leap on the beat, mid groups on the off-beat,
  // presence and air groups in double time; every envelope is the smoothed one the JS side already computes
  float eF=fract(uP2.x)/.49,bas=floor(eF*64.)/63.,snE=fract(eF*64.);hoSb=max(bas,.8*uB1.x);
  vec4 bE=max(vec4(max(kick,bas),bsS,prA,min(1.,aiA*1.35)),vec4(eBig));
  float fly=eFly*smoothstep(0.,2.,evb)*(1.-smoothstep(13.,16.,evb));
  float zm=uZoom*(1.+.1*bld);
  vec2 p=p0/zm;float px=1./(uRes.y*zm);
  float vsI=floor(vs*50.);
  float tilt=mix(mix(mix(.4,.52,fract(vs*7.31)),mix(.6,.72,fract(vs*7.31)),fGal)*(1.+.06*sin(mt*.11)),.9,fW);
  float sp=mix(mix(.16,.19,fract(vs*3.17)),mix(.13,.15,fract(vs*3.17)),fGal);
  float rate=1.-.5*step(.75,fract(vs*2.71)),gd=step(.5,fract(vs*4.1))*2.-1.;
  float yh=mix(.04,.16,fract(vs*5.3));
  float sw=floor(tb*rate)+hoBack(fract(tb*rate))+(tr-tb)*rate,notch=floor(tb)+hoBack(fract(tb));
  // v23 spiral: the galaxy's arms turn rigidly with its characters (one slot per beat, eased with overshoot), so a
  // character never changes arm; the other families keep the slow drift
  float gRot=mt*.06*(1.-fGal)-fGal*gd*sw*.5*TAU/27.;
  vec2 sc=vec2(0.,mix(.02,yh,fPar));
  vec2 q=p-sc,P=vec2(q.x,q.y/tilt);float rho=length(P),phi=hoAt(P.y,P.x),rho0=.25,kp=mix((rho-rho0)/sp,(pow(max(rho,1e-4),.3)-.6598)/.0594,fGal);
  float uH=yh-p.y,H=.36,Rw=.105,lg=.22314,Z0=.8;
  float kmin=max(ceil(log(max((H-2.85*Rw)/max(uH,1e-5)/Z0,1e-9))/lg),-16.);
  float kmax=floor(log(max(H/max(uH,1e-5)/Z0,1e-9))/lg);
  // cast thresholds on a hash: planet / star / sun / (old comet slot: drawn as a star or saucer) / rocket
  vec4 T=vec4(.44,.64,.73,.87)*(1.-fGal-fPar)+vec4(.3,.67,.72,.9)*fGal+vec4(.34,.56,.67,.73)*fPar;
  float faceM=0.;
  float tz=-1e9,tTy=0.,tR=1.,tBand=0.,topInk=0.,rimC=0.,rimZ=-1e9,shC=0.,shZ=-1e9,hero=0.,heroSv=0.,tdU=0.;
  vec2 tq=vec2(0.),tc=vec2(0.);vec4 th=vec4(0.);
  // ---- per-pixel candidates that do not depend on the loop: the parade sky floater (drifting planets, stars, suns
  // and saucers behind the sun, bobbing on the beat), the event flyby (star shower / rocket parade: big movers sweep
  // diagonally across the front) and the hero (a spectrum sun; in the parade huge and sinking on the horizon; the
  // galaxy's star-faced core)
  vec2 fdir=mix(vec2(-.89,-.45),vec2(.45,.89),eRk);
  vec4 hx=hoHex((p-vec2(gd*tr*.02,0.))/.22),hS=hoH(hx.zw+50.,vsI);
  float tyS=floor(hS.y*3.99);tyS=mix(tyS,3.,step(2.5,tyS));
  vec2 cenS=p-(hx.xy-(hS.zw-.5)*.25-vec2(0.,(.06+.1*kick)*sin(PI*(tb+hS.x*2.))))*.22;
  vec2 fu=vec2(dot(p0,fdir),dot(p0,vec2(-fdir.y,fdir.x)));
  float lane=floor(fu.y/.36+.5),fx=fu.x-tr*.5-lane*.71,cxf=floor(fx/1.5+.5);
  vec4 hF=hoH(vec2(cxf,lane),77.);
  vec2 lo=vec2(fx-cxf*1.5+(hF.w-.5)*.4,fu.y-lane*.36-(hF.y-.5)*.08)/zm,cenF=p-fdir*lo.x-vec2(-fdir.y,fdir.x)*lo.y;
  float Rh=mix(mix(mix(.14,.12,fGal),.27,fPar),.075,fW)*(1.+.2*kick+.1*hoSb*fPar),nrH=mix(16.,20.,fPar);
  float acH=floor(hoAt(q.y,q.x)*nrH/TAU+.5)*TAU/nrH,svH=spec(.02+.78*(1.-abs(mod(acH+PI*.5,TAU)-PI)/PI));
  // ---- depth-sorted billboards in one loop with one silhouette call: iterations 0..17 are the two nearest slots on the
  // 9 orbits (or parade rows) around the pixel's own, 18 the sky floater, 19 the flyby, 20 the hero. The generator is
  // branch-free and the bound comes from a uniform (always 21): both keep the D3D11 compile small.
  int nA=21+int(min(uZoom,0.));
#ifdef PHONE
  // Keep the same slot order and depth ties. A lower z cannot cover a higher tz
  // even with rim or shadow, since tz only increases. The whirlpool has no rows.
  int first=fW>.5 ? 18 : 0;
  for(int i=first;i<nA;i++){
    float isA=float(i<18),isSky=float(i==18),isFly=float(i==19),isHero=float(i==20);
    vec2 cen,dv=vec2(0.);
    float R,band,z,ty,dl=0.,hopB=0.,ok=1.;
    vec4 h,gs4=vec4(0.);
    if(i<18){
      float ci=float(i/2),par=float(i)-2.*ci;
      float kk=floor(kp+.5)-4.+ci,k=kmin+ci;
      if(fPar>.5){
        if(k>kmax || uH<0.)continue;
      }else if(kk<0. || (fGal<.5 && kk>12.))continue;

      // Keep both coordinates in the parade. Its jump uses the slot angle and
      // mixing the centre, radius and depth gives the original rounding at ties.
      vec4 hr=hoH(vec2(kk,3.),vsI);
      float rc=rho0+sp*kk,Ro=sp*mix(mix(.27,.38,hr.y),mix(.5,.62,hr.y),step(.42,hr.x))*min(1.,.6+.2*max(kk,0.));
      rc=mix(rc,pow(max(.6598+.0594*kk,.05),3.3333),fGal);Ro=mix(Ro,.092*pow(max(rc,1e-3),.85)*(1.+.25*smoothstep(4.,12.,kk)),fGal);Ro*=mix(HOROO,HOROG,fGal);
      float N=max(3.,floor(TAU*max(rc,.01)/(Ro*mix(HONO,HONG,fGal)))),dirO=mix(gd*(1.-2.*mod(kk,2.)),gd,fGal);
      float ak=mix(dirO*sw*TAU/N,gd*sw*.5*TAU/27.,fGal)+hr.z*TAU,xo=(phi-ak)*N/TAU;
      float jo=floor(xo+.5);jo+=par*(step(jo,xo)*2.-1.);
      float ph=jo*TAU/N+ak;
      if(fGal>.5){
        float gIn=fract((ph-2.4*log(max(rc,1e-3))+gRot)/TAU*2.);
        if(gIn<.05 || gIn>.47)continue;
      }else if(fPar<.5 && h21(vec2(mod(jo,N),kk)+vsI*.13)>.64)continue;

      float Zk=1.,Rr=Rw,W=2.3*Rw,dirR=0.,hop=0.,off=0.,jr=0.;
      if(fPar>.5){
        Zk=Z0*exp(lg*k);Rr=Rw/Zk;
        if(Rr/px<2.5)continue;
        dirR=gd*(mod(k,2.)*2.-1.);
        float st=tb*rate+fract(k*.618)+(tr-tb)*rate;
        hop=sin(PI*min(fract(st)/.42,1.));off=dirR*W*(floor(st)+hoBack(fract(st)));
        float xr=(p.x*Zk-off)/W;jr=floor(xr+.5);jr+=par*(step(jr,xr)*2.-1.);
      }
      vec2 cs2=vec2(cos(ph),sin(ph));
      z=mix(-cs2.y*rc,-Zk,fPar);
      if(z<tz)continue;
      float row=mix(kk,k,fPar);
      band=mod(row,8.);
      gs4=step(abs(vec4(floor(band*.5))-vec4(0.,1.,2.,3.)),vec4(.5));
      float phB=fract(tb*dot(vec4(1.,1.,1.,2.),gs4)+dot(vec4(0.,.5,.25,.25),gs4)-row*.06+eBig*ph/TAU);
      hopB=4.*phB*(1.-phB)*dot(bE,gs4)*(1.-.7*brk);
      vec2 id;
      float A=Ro*(.5+.3*eBig)*hopB*(1.-.45*gs4.w);
      cen=mix(sc+vec2(cs2.x,cs2.y*tilt)*(rc+A*mix(1.,clamp(cs2.y*3.,-1.,1.),abs(cs2.y))),vec2((jr*W+off)/Zk,yh-H/Zk+Rr*(1.+(.18*hop+.32*hopB)*(1.-brk))),fPar);
      R=mix(Ro*(1.-mix(.36,.26,fGal)*cs2.y)*(1.+.12*kick*step(band,1.5)+.04*kick+.2*bsS*step(abs(band-2.5),1.)+.1*hopB+.05*snE),Rr*(1.+.06*kick+.1*bsS),fPar);
      R*=mix(1.,smoothstep(6.,16.,R/px),(1.-fPar)*smoothstep(.55,.3,uZoom));
      dv=mix(vec2(-cs2.y,cs2.x*tilt)*dirO,vec2(dirR,0.),fPar);id=mix(vec2(mod(jo,N),kk),vec2(mod(jr,256.),k),fPar);
      dl=mix(rc,length(cen-sc),fPar);
      // Rim fades out by R=3px, shadow by R=6px, so neither reaches d/R>.31.
      // For ellipse axes a>=b, that contour fits in a+.31*(a/b+b/a)/2.
      // At aux=.35+.65*kick the flame fits 1.52+.27*kick and the beam
      // fits 1.32+.37*kick. Pad the largest extent for squash in either axis.
      float stretch=.1*(2.*hopB-dot(bE,gs4)+snE);
      float bound=R*(1.65+.38*kick)*(1.+abs(stretch));
      if(R/px<1. || dot(p-cen,p-cen)>bound*bound)continue;
      id-=256.*floor(id/256.);
      h=hoH(id,band+vsI*.37);
      ty=dot(step(T,h.yyyy),vec4(1.));ty=mix(ty,6.,step(3.5,ty)*step(.5,h.z));
    }else if(i==18){
      if(-2e6<tz)continue;
      ok=fPar*step(hS.x,.72);
      h=hS;ty=tyS;band=mod(hx.z,8.);cen=cenS;z=-2e6;
      R=.22*(.26+.12*hS.z)*(1.+.08*hoBand(band));
    }else if(i==19){
      ok=step(.001,fly)*step(hF.z,.62);
      h=hF;ty=mix(mix(3.,4.,eRk),6.,eUfo);band=7.;cen=cenF;z=1e6;
      R=.12*(.8+.4*hF.x)*fly/zm;dv=fdir;
    }else{
      z=mix(0.,-1e6,fPar);
      if(z<tz)continue;
      // The central sun reaches .6 plus ray length, the star reaches 1.03.
      // The hero has a rim but no shadow or squash.
      float ray=(.12+.9*svH)*(1.+.5*bld+.4*kick);
      float reach=Rh*(1.1+ray)+2.3*px;
      if(dot(q,q)>reach*reach)continue;
      h=vec4(.13,.5,.5,fract(vs*7.13));ty=mix(2.,1.,fGal);band=0.;cen=sc;R=Rh;
    }
    // Retain the visibility weight in the final distance mix for matching rounding.
    if(ok<.5)continue;
    ty=mix(ty,mix(1.,6.,step(.50,h.z)),step(abs(ty-3.),.5));
#else
  for(int i=0;i<nA;i++){
    float fi=float(i),ci=floor(fi*.5),par=fi-2.*ci,isSky=step(17.5,fi)*step(fi,18.5),isFly=step(18.5,fi)*step(fi,19.5),isHero=step(19.5,fi),isA=step(fi,17.5);
    // orbit kk: a tilted circle of N slots; the whole orbit steps one slot per beat (eased, with overshoot)
    float kk=floor(kp+.5)-4.+ci;
    vec4 hr=hoH(vec2(kk,3.),vsI);
    float rc=rho0+sp*kk,Ro=sp*mix(mix(.27,.38,hr.y),mix(.5,.62,hr.y),step(.42,hr.x))*min(1.,.6+.2*max(kk,0.));
    rc=mix(rc,pow(max(.6598+.0594*kk,.05),3.3333),fGal);Ro=mix(Ro,.092*pow(max(rc,1e-3),.85)*(1.+.25*smoothstep(4.,12.,kk)),fGal);Ro*=mix(HOROO,HOROG,fGal);
    float N=max(3.,floor(TAU*max(rc,.01)/(Ro*mix(HONO,HONG,fGal)))),dirO=mix(gd*(1.-2.*mod(kk,2.)),gd,fGal);
    float ak=mix(dirO*sw*TAU/N,gd*sw*.5*TAU/27.,fGal)+hr.z*TAU,xo=(phi-ak)*N/TAU,jo=floor(xo+.5);jo+=par*(step(jo,xo)*2.-1.);
    float ph=jo*TAU/N+ak;vec2 cs2=vec2(cos(ph),sin(ph));
    // parade row k on the floor plane (perspective, rows spaced geometrically), marching one cell per beat
    float k=kmin+ci,Zk=Z0*exp(lg*k),dirR=gd*(mod(k,2.)*2.-1.),st=tb*rate+fract(k*.618)+(tr-tb)*rate,W=2.3*Rw;
    float hop=sin(PI*min(fract(st)/.42,1.)),off=dirR*W*(floor(st)+hoBack(fract(st))),xr=(p.x*Zk-off)/W,jr=floor(xr+.5);
    jr+=par*(step(jr,xr)*2.-1.);
    float Rr=Rw/Zk;
    // v18: a ballistic leap, the phase delayed orbit by orbit so each kick ripples outward through the system
    float bnd=mod(mix(kk,k,fPar),8.);vec4 gs4=step(abs(vec4(floor(bnd*.5))-vec4(0.,1.,2.,3.)),vec4(.5));
    float phB=fract(tb*dot(vec4(1.,1.,1.,2.),gs4)+dot(vec4(0.,.5,.25,.25),gs4)-mix(kk,k,fPar)*.06+eBig*ph/TAU);
    float hopB=4.*phB*(1.-phB)*dot(bE,gs4)*(1.-.7*brk)*isA;
    float A=Ro*(.5+.3*eBig)*hopB*(1.-.45*gs4.w);
    vec2 cen=mix(sc+vec2(cs2.x,cs2.y*tilt)*(rc+A*mix(1.,clamp(cs2.y*3.,-1.,1.),abs(cs2.y))),vec2((jr*W+off)/Zk,yh-H/Zk+Rr*(1.+(.18*hop+.32*hopB)*(1.-brk))),fPar);
    float band=mod(mix(kk,k,fPar),8.),z=mix(-cs2.y*rc,-Zk,fPar);
    float R=mix(Ro*(1.-mix(.36,.26,fGal)*cs2.y)*(1.+.12*kick*step(band,1.5)+.04*kick+.2*bsS*step(abs(band-2.5),1.)+.1*hopB+.05*snE),Rr*(1.+.06*kick+.1*bsS),fPar);
    R*=mix(1.,smoothstep(6.,16.,R/px),(1.-fPar)*smoothstep(.55,.3,uZoom));
    vec2 dv=mix(vec2(-cs2.y,cs2.x*tilt)*dirO,vec2(dirR,0.),fPar),id=mix(vec2(mod(jo,N),kk),vec2(mod(jr,256.),k),fPar);
    float ok=mix(step(-.5,kk)*mix(1.,step(h21(vec2(mod(jo,N),kk)+vsI*.13),.64),1.-fGal),step(k,kmax)*step(0.,uH)*step(2.5,Rr/px),fPar),dl=mix(rc,length(cen-sc),fPar);
    // v23 spiral: galaxy characters sit only on the two arms (deep space between them)
    float gIn=fract((ph-2.4*log(max(rc,1e-3))+gRot)/TAU*2.);float gLn=fGal*step(.57,gIn)*step(gIn,.96);R*=1.-.37*gLn;ok*=mix(1.,step(.05,gIn)*step(gIn,.47),fGal)*(1.-fW)*mix(1.,step(kk,12.5),(1.-fGal)*(1.-fPar));
    id-=256.*floor(id/256.);
    vec4 h=hoH(id,band+vsI*.37);
    float ty=dot(step(T,h.yyyy),vec4(1.));ty=mix(ty,6.,step(3.5,ty)*step(.5,h.z));   // v18: half the rockets are saucers
    // select the extra candidates
    h=h*isA+hS*isSky+hF*isFly+vec4(.13,.5,.5,fract(vs*7.13))*isHero;
    ty=ty*isA+tyS*isSky+mix(mix(3.,4.,eRk),6.,eUfo)*isFly+mix(2.,1.,fGal)*isHero;
    ty=mix(ty,mix(1.,6.,step(.50,h.z)),step(abs(ty-3.),.5));
    band=band*isA+mod(hx.z,8.)*isSky+7.*isFly;
    R=R*isA+.22*(.26+.12*hS.z)*(1.+.08*hoBand(mod(hx.z,8.)))*isSky+.12*(.8+.4*hF.x)*fly/zm*isFly+Rh*isHero;
    cen=cen*isA+cenS*isSky+cenF*isFly+sc*isHero;
    z=z*isA-2e6*isSky+1e6*isFly+mix(0.,-1e6,fPar)*isHero;
    ok=ok*isA+fPar*step(hS.x,.72)*isSky+step(.001,fly)*step(hF.z,.62)*isFly+isHero;
    dv=mix(dv,fdir,isFly);dl=dl*isA+length(cen-sc)*isSky;
#endif
    vec2 v=(p-cen)/max(R,1e-5);
    // movers (rockets) point along their motion; mirrored, never upside down; drops and the spin storm spin the rest
#ifdef PHONE
    float mv=step(2.5,ty)*step(ty,4.5),sx=step(0.,dv.x)*2.-1.;
    // Rockets only follow the velocity. Other silhouettes only spin, rock and squash.
    vec2 qv;
    if(mv>.5){
      qv=rot(-clamp(hoAt(dv.y,abs(dv.x)),-1.1,1.1))*(v*vec2(sx,1.));
    }else{
      float spn=TAU*(smoothstep(0.,1.,1.-dfl)+eSp*isA*smoothstep(0.,1.,clamp(evb*.45-dl*2.,0.,1.)))*(1.-isHero)*(1.-isFly);
      qv=rot(spn*(step(.5,h.z)*2.-1.))*v;
      float rk=((.04+.24*bsS)*sin(PI*tb+step(.5,h.x)*PI)+.12*aiA*step(abs(ty-1.),.5)*sin(TAU*tb*2.+h.y*TAU))*(1.-.75*isHero)*(1.-isFly);
      float sq=.1*(2.*hopB-dot(bE,gs4)*isA)+.1*snE*isA;
      qv=(rot(rk)*qv)/vec2(1.-.6*sq,1.+sq);
    }
#else
    float mv=step(2.5,ty)*step(ty,4.5),sx=step(0.,dv.x)*2.-1.;
    vec2 qv=rot(-clamp(hoAt(dv.y,abs(dv.x)),-1.1,1.1)*mv)*(v*vec2(mix(1.,sx,mv),1.));
    float spn=TAU*(smoothstep(0.,1.,1.-dfl)+eSp*isA*smoothstep(0.,1.,clamp(evb*.45-dl*2.,0.,1.)))*(1.-isHero)*(1.-isFly);
    qv=rot(spn*(1.-mv)*(step(.5,h.z)*2.-1.))*qv;
    // v18: the mids rock everyone side to side (a head-bob on the two-beat), squash on landing and stretch at the top of a leap
    float rk=((.04+.24*bsS)*sin(PI*tb+step(.5,h.x)*PI)+.12*aiA*step(abs(ty-1.),.5)*sin(TAU*tb*2.+h.y*TAU))*(1.-.75*isHero)*(1.-isFly)*(1.-mv);
    float sq=(.1*(2.*hopB-dot(bE,gs4)*isA)+.1*snE*isA)*(1.-mv);
    qv=(rot(rk)*qv)/vec2(1.-.6*sq,1.+sq);
#endif
    float sa=mix((h.w-.5)*.9,mix((step(.5,h.z)*2.-1.)*notch*TAU/5.+h.z*TAU,gd*notch*TAU/5.,isHero),step(.5,ty)*step(ty,1.5));
    float rg=step(.42,h.z)*(1.-isFly),aux=.35+.65*kick;
    float d=hoSil(qv,ty,rg,sa,aux,mix(12.,nrH,isHero),mix(.34,(.12+.9*svH)*(1.+.5*bld+.4*kick),isHero))*R;
    d=max(d,mix(-1e3,uH,max(isSky,isHero*fPar)));
    d=mix(1e3,d,ok*step(1.,R/px));
    float w=mix(min(max(mix(.06,.045,fPar)*R,1.1*px),.3*R),max(.0035,1.3*px),isHero)*mix(1.,mix(.6,1.65,clamp(.5-.5*dot(v,vec2(-.64,.77))/max(length(v),.01),0.,1.)),1.-fPar),fade=max(smoothstep(3.,9.,R/px),isHero);
    if(step(d,0.)*step(tz,z)>.5){tz=z;tTy=ty;tR=R;tBand=band;tq=qv;tc=mix(cen,p,isFly);th=h;hero=isHero;tdU=d/max(R,1e-5);topInk=(1.-hoA(d+w,.7*px))*fade;}
    else{float rc2=clamp(.5-d/px,0.,1.)*fade;if(step(.01,rc2)*step(rimZ,z)>.5){rimZ=z;rimC=rc2;}
      float s=hoA(d-.14*R,px)*smoothstep(6.,14.,R/px)*(1.-isHero);if(step(.01,s)*step(shZ,z)>.5){shZ=z;shC=s;}}
  }
  heroSv=svH;
  // contrails behind the flybys: a chain of puffy smoke clouds behind the rocket parade (22 Nov: no comet ribbons)
#ifdef PHONE
  if(eRk>.5 && fly>=.001 && hF.z<=.62){
#else
  {
#endif
    float RF=.12*(.8+.4*hF.x)*fly/zm;vec2 qv=vec2(lo.x,lo.y*sign(fdir.x))/max(RF,1e-5);
    float pc=floor(qv.x/.75+.5);
    vec2 pq2=vec2(qv.x-pc*.75,qv.y+.08*sin(pc*2.3+mt*2.));
    float dT=max(length(pq2)-(.3+.08*sin(pc*1.7))*(1.+.04*pc),max(qv.x+1.,-qv.x-9.))*RF;
    dT=mix(1e3,dT,step(.001,fly)*step(hF.z,.62)*step(1.,RF/px)*eRk);
    if(step(dT,0.)*step(tz,1e6-1.)>.5){tz=1e6-1.;tTy=5.;tR=RF;tBand=7.;tq=qv;tc=p;th=hF;hero=0.;tdU=dT/max(RF,1e-5);topInk=1.-hoA(dT+max(.045*RF,1.1*px),.7*px);}
    else{float rc2=clamp(.5-dT/px,0.,1.);if(step(.01,rc2)*step(rimZ,1e6-1.)>.5){rimZ=1e6-1.;rimC=rc2;}}
  }
  // per-character values recomputed from the hash and type (fewer values carried through the loop)
  vec4 h0=th;
  float tdl=length(tc-sc),tRg=step(.42,h0.z),tAux=mix(.35+.65*kick,eRk,step(abs(tTy-5.),.5));
  float tSa=mix((h0.w-.5)*.9,mix((step(.5,h0.z)*2.-1.)*notch*TAU/5.+h0.z*TAU,gd*notch*TAU/5.,hero),step(.5,tTy)*step(tTy,1.5));
  // ================= colour the top shape once =================
  vec3 col;
  float gnd=step(tz,-1e8);
  vec4 h=th,h2=fract(h.yzwx*13.17+h.x*3.1);
  float dls=mix(tdl,length(p-sc),gnd),cs=csN+step(dls*1.1+.02,ramp);
  // galaxy colour arms: two arms turning rigidly (the stars travel through them at their own Kepler speed)
  vec2 Pc=mix(tc-sc,q,gnd)/vec2(1.,tilt);float mOr0=(1.-fPar-fW)*(1.-fGal),lv0=hoBand(0.);
  float arm=fGal*2.*floor(2.*fract((hoAt(Pc.y,Pc.x)-2.4*log(max(length(Pc),.02))+gRot)/TAU));
  float cDir=0.,wRot=gd*sw*TAU/48.,wWnd=gd*(.55*bld+.3*hoSb);vec2 qW=q*(1.-.05*kick*fW);
  if(gnd>.5){
   if(fW>.5){col=hoWhirl(qW,tilt,px,cs,tb,wRot,wWnd,1.,clamp(max(uB1.z,uB1.w),0.,1.),htA);}else{
    // one ground for all families: a band coordinate u (orbit / floor row / sky ring) whose bands are ribbons in the
    // band's colour (brightness = its band level, flash on its onset), over deep space (orbit plane), a cosmic checker
    // floor (parade) or a sunburst sky, with star dust twinkling with the air band
    float mO=1.-fPar,mF=fPar*step(p.y,yh),mS=fPar-mF,Z=H/max(uH,1e-5);
    float mOr=mO*(1.-fGal),u=(mO*kp+mF*log(max(Z/Z0,1e-6))/lg+mS*(length(q)*7.-tb*.5))*(1.-.5*mOr),fw=max(fwidth(u),1e-4);
    float ki=floor(u+.5),fk=u-ki+.04*mF,band=mod(ki,8.),lv=hoBand(band),on=hoOn(band);
    float dir=mix(gd*(1.-2.*mod(ki,2.)),gd,fGal)*mO+gd*(mod(ki,2.)*2.-1.)*mF,dsk=mix(1.,step(-.5,ki)*step(ki,6.5),mOr);cDir=dir;
    // background: deep space (+ galaxy arms), checker floor, sunburst sky
    float sa=(phi-2.4*log(max(rho,.02))+gRot)/TAU*2.,af=fract(sa),afw=max(min(fwidth(sa),fwidth(hoAt(-P.y,-P.x)/TAU*2.))*7.,1e-4);
    vec3 gc=mix(hoC(uP2.x),hoC(uP2.x+3.),.12)*(.95+.25*uB1.x);
    // v28 orrery: deep space is a dark ink of the palette's coolest colour, so the rainbow belts and the characters pop
    // (the mids lift the orrery's deep space toward its palette colour: dark at rest)
    gc=gc*(.2+.42*clamp(max(uB1.z,uB1.w),0.,1.)*(1.-fGal))+vec3(.014,.007,.045);
    if(mOr>.5)gc=hoWhirl(q,tilt,px,cs+3.,tb,gRot-gd*sw*TAU/60.,0.,.3+.6*clamp(max(uB1.z,uB1.w),0.,1.),clamp(max(uB1.z,uB1.w),0.,1.),htA);
    // v28 galaxy ground: a deep indigo space (violet toward the core) with a teal dust lane; each arm a flat nebula of three
    // layered ink forms with clean edges and a fine light line on each edge, carrying seven streams of fine stars that
    // turn with the arm; dotted orbits that sing their band; a stepped superflat core with eight star spikes.
    // The sub / bass breathes the core, widens and lights the arms and swells the orbit dots.
    if(fGal>.5){
      float fa=afw/7.,L=log(max(rho,.02)),ar=floor(sa),aC=fract(sa)-.26;aC-=floor(aC+.5);
      float wob=.035*sin(L*5.3+ar*2.1+mt*.05)+.02*sin(L*11.+ar*4.),cf=smoothstep(rho0*.6,rho0*1.7,rho);
      vec3 g0=mix(vec3(.09,.035,.2),vec3(.025,.015,.085),smoothstep(.2,2.4,rho));
      // between the arms: a faint violet dust form, the teal dust lane and two fine filaments, dark at rest and lit by
      // the mids (and a little by the kick)
      float mL=clamp(.6*uB1.w+.5*uB1.z+.3*kick,0.,1.);
      g0=mix(g0,vec3(.045,.022,.13)*(.6+2.2*mL),hoA(abs(abs(aC)-.5+.03*sin(L*6.+ar*2.))-.2*cf,fa));
      g0=mix(g0,vec3(.006,.05,.07)*(1.+3.5*mL),hoA(abs(abs(aC)-.5+.04*sin(L*4.+ar*3.))-.075*cf,fa)*.9);
      g0=mix(g0,vec3(.45,.38,1.)*(.12+1.1*mL),hoA(min(abs(abs(aC)-.46+.05*sin(L*9.+ar*5.)),abs(abs(aC)-.55+.04*sin(L*7.-ar*3.+1.)))-fa*.6,fa)*cf*.8);
      float aW=(.2+.05*sin(L*3.+ar))*(1.+.3*hoSb)*cf;
      float n1=abs(aC+wob)-aW,n2=abs(aC+wob*1.5+.015)-aW*.62,n3=abs(aC+wob*2.1-.01)-aW*.3;
      float am=mod(ar,2.)*3.,ab=.75+.25*hoSb+.3*kick;
      // the arm layers sing the chord range: low-mid, mid and high-mid light the outer, middle and inner layer
      g0=mix(g0,mix(hoC(cs+am+3.),vec3(.06,.03,.2),.55)*.5*(ab+.45*uB1.z),hoA(n1,fa));
      g0=mix(g0,mix(hoC(cs+am+4.),vec3(.06,.03,.2),.35)*.55*(ab+.45*uB1.w),hoA(n2,fa));
      g0=mix(g0,hoC(cs+am+5.)*.62*(ab+.4*uB2.x),hoA(n3,fa));
      float eM=min(min(abs(n1),abs(n2)),abs(n3));
      g0=mix(g0,vec3(.012,.006,.04),hoA(eM-fa*1.1,fa)*cf);
      g0=mix(g0,vec3(.7,.6,1.2)*(.6+.6*hoSb),hoA(abs(n1+fa*2.2)-fa*.5,fa)*.5*cf);
      // star streams
      float sC=(aC+wob*1.3)/.042,jl=floor(sC+.5),inS=step(abs(jl),4.)*cf;
      float Lq=L*26.+h11(jl+ar*9.)*7.,li=floor(Lq),hS=h21(vec2(jl+ar*13.,li)),lj=fract(hS*31.)*.6+.2;
      vec2 wv=vec2(PI*(sC-jl)*.042+2.4*(Lq-li-lj)/26.,(Lq-li-lj)/26.);
      float dR=(.005+.008*fract(hS*7.))*(1.+.4*hoSb),pxr=px/(max(rho,.02)*tilt),vD=smoothstep(.6,1.6,dR/pxr);
      vec3 sCol=mix(mix(vec3(2.,1.7,1.15),vec3(.85,2.,1.45),step(.7,fract(hS*5.))),vec3(2.1,.95,1.3),step(.9,fract(hS*5.)));
      sCol*=.5+.4*uB2.w+.45*hoSb+.3*uHat;
      g0=mix(g0,sCol,hoA(length(wv)-dR,pxr)*step(hS,.45)*inS*vD);
      g0=mix(g0,sCol*.45,(1.-vD)*hoA(abs(sC-jl)*.042-fa*.5,fa)*inS*.3);
      // dotted orbits, one per character orbit, lit by the orbit's band
      float rcG=pow(max(.6598+.0594*ki,.05),3.3333),nD=max(floor(TAU*rcG/.05),6.),ai=(phi+gRot)*nD/TAU;
      vec2 od=vec2((ai-floor(ai+.5))*TAU*rcG/nD,rho-rcG);float dr=(.0026+.0022*lv+.003*hoSb)*(1.+.4*on),pxo=px/tilt;
      g0=mix(g0,vec3(.6,.5,1.3)*(.32+.5*lv+.7*on+.6*hoSb),hoA(length(od)-dr,pxo)*smoothstep(.7,1.6,dr/pxo)*.85*smoothstep(rho0*.8,rho0*1.4,rho));
      // the core: stepped flat bands (violet halo, coral, gold, cream) with ink seams, eight spikes stepping on the beat
      float Rc=.24*(1.+.24*hoSb+.05*kick),cb=length(q)/Rc,pc=px/Rc;
      float ck=abs(fract((hoAt(q.y,q.x)+gd*notch*TAU/16.)*8./TAU)-.5)*2.;
      vec3 cc=mix(mix(vec3(.32,.05,.34),vec3(1.15,.28,.28),step(cb,.78)),mix(vec3(1.5,.85,.18),vec3(2.,1.8,1.3),step(cb,.38)),step(cb,.58))*(1.+.35*hoSb);
      g0=mix(g0,cc,hoA(cb-1.-.34*pow(max(1.-ck,0.),5.),pc*1.5));
      g0=mix(g0,mix(g0,vec3(.05,.01,.1),.75),hoA(min(min(abs(cb-.38),abs(cb-.58)),abs(cb-.78))-pc*.6,pc)*step(cb,.8));
      gc=g0;
    }
    vec2 tl=vec2(p.x*Z/(Rw*1.15),u*2.);
    float far=smoothstep(.15,.4,fw*2.5);
    vec3 fc=mix(hoC(ki+cs+1.),hoC(ki+cs+4.),mod(floor(tl.x)+floor(tl.y),2.))*(.8+.15*uB1.x);
    vec2 tf=abs(fract(tl)-.5);
    fc=mix(fc,mix(fc,vec3(.06,.02,.16),.6),hoA(.5-max(tf.x,tf.y)-.03,fw*2.5)*(1.-far));
    fc=mix(fc,hoC(ki+cs)*(.9+.5*lv),far);
    vec3 sk=hoC(ki+cs+2.)*mix(.68,.92,mod(floor((hoAt(q.y,q.x)+mt*.03)*16./TAU),2.))*(.85+.25*lv);
    gc=mix(mix(gc,fc,mF),sk,mS);
    // ribbons: orbits are conveyor belts with cream pinstripes and tiny star-folk stepping with the orbit; floor rows are
    // rainbow belts with rollers turning with the march
    vec4 gb=step(abs(vec4(floor(band*.5))-vec4(0.,1.,2.,3.)),vec4(.5));
    float phG=fract(tb*dot(vec4(1.,1.,1.,2.),gb)+dot(vec4(0.,.5,.25,.25),gb)-ki*.06);
    float bw=(mO*.3+mF*.2)*(.85+.5*4.*phG*(1.-phG)*dot(bE,gb)+.25*hoSb*mO+.35*kick*mO),belt=hoA(abs(fk)-bw,fw)*(1.-mS)*(1.-fGal)*dsk;
    vec3 bc=hoC(ki+cs+arm+mF*clamp(floor((fk+.2)/.1),0.,3.))*(.9+.5*lv+.8*on+.55*prA+.45*kick*mO);
    bc=mix(bc,hoC(ki+cs+3.)*(.5+.4*lv+.5*on+.7*clamp(max(uB1.z,uB1.w),0.,1.)),step(bw*.72,abs(fk))*mOr*smoothstep(.12,.05,fw));
    // 9 Dec mids: the orrery's belts glide toward the next palette colour with the chords and vocals
    bc=mix(bc,hoC(ki+cs+arm+1.)*(.95+.5*lv+.8*on),.55*clamp(max(uB1.z,uB1.w),0.,1.)*mOr*step(abs(fk),bw*.72));
    bc=mix(bc,HOINK,hoA(abs(abs(fk)-bw*.72)-max(.006,.6*fw),fw)*mOr*smoothstep(.12,.05,fw));

    float rc=max(rho0+sp*ki,.02),N2=floor(TAU*rc/(sp*.3)),ua=mix(phi*N2/TAU,p.x*Z/(Rw*.6),mF)-dir*mix(sw,2.*(floor(tb*rate+fract(ki*.618))+hoBack(fract(tb*rate+fract(ki*.618)))),mF)+ki*.37,cl=floor(ua+.5);
    vec2 lu=vec2((ua-cl)*mix(TAU*rc/N2,Rw*.6/Z,mF),fk*mix(sp,.35/Z,mF))/(mix(sp,.35/Z,mF)*.1);
    float lw=fw/.1,lr=length(lu),lt=1.-2.*abs(fract(hoAt(lu.y,lu.x)*5./TAU+.25-dir*notch*.2)-.5);
    float ds=mix((lr-.5-.45*lt)*.6,lr-.45,mF);
    float tiny=smoothstep(.5,.15,lw)*step(h21(vec2(cl,ki)),.85)*mF;
    vec3 sfc=mix(mix(hoC(cl+ki+cs+3.)*1.4,HOCR,.4)*(1.+.8*on),HOCR,mF);
    bc=mix(bc,mix(HOINK,sfc,hoA(ds+.18,lw)),hoA(ds,lw)*tiny);
    bc=mix(bc,HOINK,hoA(length(vec2(abs(lu.x)-.2,lu.y-.05))-.09,lw)*tiny*smoothstep(.2,.08,lw)*mO);
#if HD>=1
    bc=hoEngrave(bc,vec2(ua*.3,u),fw,h21(vec2(ki,3.)),hoC(ki+cs+arm+2.)*(.95+.3*lv),hoC(ki+cs+arm+4.)*(.95+.3*lv),.6*(1.-fGal));
#endif
    float foilBand=clamp(log2(max(uDetail,.5))+1.,0.,4.)*.25;
    float backing=.5+.5*cos(TAU*(u*2.+.08*sin(ua*3.)));
    bc*=1.+(backing-.5)*.36*foilBand*(1.-smoothstep(.045,.23,fw));
    col=mix(gc,bc,belt);
    col=mix(col,mix(col*.35,vec3(.06,.02,.16),.6),max(hoA(abs(abs(fk)-bw)-mix(.012,max(.02,.8*fw),mOr),fw)*mix(smoothstep(.1,.04,fw),smoothstep(.3,.14,fw)*dsk,mOr)*(1.-mS)*(1.-fGal),hoA((.5-abs(fract(u)-.5))/7.-.0025,px)*mS));
    // v28 a belt of tiny stars far out (the far view's middle ring), stepping with the system
    {float bR0=mix(2.35,2.1,fGal),bd=rho-bR0,nB=floor(TAU*bR0/.06),ai=(phi+gRot)*nB/TAU-gd*sw*.25,ci=floor(ai+.5),ri=floor(bd/.075+.5);
     vec4 hb=hoH(vec2(ci,ri+40.),vsI);
     vec2 bq=vec2((ai-ci+(hb.x-.5)*.5)*TAU*bR0/nB,bd-ri*.075-(hb.y-.5)*.035);
     float bs=(.007+.016*hb.z*hb.z)*(1.+.3*uB2.w+.25*hoSb),pxb=px/tilt;vec2 a4=abs(bq)/bs;
     float vb=step(hb.w,.62)*step(abs(ri),2.5)*(1.-fPar)*(1.-belt)*smoothstep(.6,1.5,bs/pxb);
     col=mix(col,mix(vec3(2.,1.7,1.1),vec3(.9,1.9,1.5),step(.65,hb.x))*(.8+.5*uB2.w),hoA((a4.x*a4.y*3.+max(a4.x,a4.y)-1.)*bs,pxb)*vb);}
    // star dust (orbit plane and sky)
    float sdn=mix(mix(26.,16.,fPar),8.,fGal);vec2 sg=mix(P*26.,p*16.,fPar)*sdn/mix(26.,16.,fPar);vec2 si=floor(sg);vec2 sf=sg-si-.5;float sh=h21(si+7.);
    float tw=step(.75-.2*uB2.w+.21*fGal,sh)*(.3+.9*clamp(uB2.w*1.3+uO2.w+.6*uHat,0.,1.))*(1.-mF)*(1.-belt)*(1.-mOr);
    vec2 aq=abs(sf-(fract(sh*vec2(17.,31.))-.5)*.4);
    float dst=(aq.x*aq.y*30.+max(aq.x,aq.y)-(.2+.12*uB2.w)*tw)/sdn;
    col=mix(col,vec3(2.1,2.,1.8),hoA(dst,mix(px/tilt,px,fPar))*step(.01,tw));
#if HD>=1
    if((1.-mF)*(1.-belt)*fPar>.5){int nFL=HD+1+int(min(uZoom,0.));
      for(int fl=int(min(uZoom,0.));fl<nFL;fl++)col=hoFolk(col,p,float(fl),px,cs,arm,vsI,tb);}
#endif
   }
   // 9 Dec crowds (orrery, galaxy, whirlpool): three layers drawn far to near. Galaxy: dancers fill the two arms, bright
   // and dense in the arm core, fine dust between; whirlpool: processions on the three ribbons streaming inward, dust in
   // the gaps; orrery: a conveyor of dancers on every belt, processions and dust spiralling inward in the gaps.
   if(fPar<.5){
     float enC=(.55+.6*max(kick,bas))*(1.-.6*brk),stp=floor(tb)+hoBack(fract(tb));
     vec3 coolC=mix(vec3(.05,.03,.2),vec3(.03,.06,.2),fGal);
     for(int i=int(min(uZoom,0.));i<3;i++){
       float li=2.-float(i),l0=step(li,.5),l2=step(1.5,li),oB=mOr0*l0;
       float nA=mix(mix(mix(mix(60.,30.,l0),120.,l2),mix(mix(40.,20.,l0),100.,l2),fGal),56.,oB),bb=mix(mix(1.6,2.4,fGal),0.,oB),ar=mix(3.,2.,fGal);
       vec2 aw=mix(vec2(.03,.57),vec2(.04,.47),fGal);
       vec2 dn=mix(mix(mix(vec2(0.,.42),vec2(0.,.6),l0),vec2(.42,.25),l2),mix(mix(vec2(.03,.5),vec2(0.,.72),l0),vec2(.14,.55),l2),fGal);
       dn=mix(dn,vec2(.88),oB);dn=mix(dn,vec2(.22,.3),mOr0*l2);dn.y*=mix(1.,.75,mOr0*(1.-l0));
       vec4 bt=vec4(mOr0*(l0*2.-1.),rho0,2.*sp,.33);
       vec2 fl=mix(vec2(0.,stp*mix(1.,.5,l2)),vec2(cDir*sw,0.),oB);
       float rA=mix(mix(mix(wRot,gRot,fGal),gRot-gd*sw*TAU/60.,mOr0),0.,oB),tW=wWnd*fW;
       col=hoCrowd(col,mix(q,qW,fW),tilt,nA,bb,rA,tW,fl,px,cs+li,tb,enC*mix(1.,.6,l2),11.+7.*li+vsI,ar,aw,dn,bt,mix(1.,.5,mOr0),coolC,(1.+.15*lv0)*(1.+(1.8*htA+.9*uB2.w)*l2),l2,mix(mix(.2,.3,fGal),.09,fW));
     }
   }
  }else{
    float mo=clamp(1.7*(hoBand(tBand)-.4),0.,1.)*.7+.6*hoOn(tBand);
    mo=max(mo*(.6+.4*h2.x),uP2.w*step(.55,h2.z)*step(.08,tR));
    mo=clamp(mo+.3*bld,0.,1.)*(1.-.5*brk);
    float tbl=fract(mt*.11+h2.y*7.);
    float bl=max(1.-smoothstep(0.,.012,abs(tbl-.5)),uP5.w);
    float fl=1.+.7*hoOn(tBand)*(.5+.5*h2.y)+.25*dfl;
    float pq=px/tR,lod=smoothstep(7.,15.,tR/px),w=max(.04,1.3*pq),ik=smoothstep(.13,.07,pq);
    mo=mix(mo,clamp(uP2.w+.25*bld+.3*kick,0.,1.),hero);lod=max(lod,hero);fl=mix(fl,1.+.3*uO1.x,hero);
    float act=step(tdl*.3,evp)*(1.-step(.55+tdl*.3,evp));
    float eo=mix(mix(-1.,.6,hero),mix(.22,.1,step(2.5,ev)),act*step(.5,ev)*step(ev,3.5)*(1.-eSp)*step(.5,ev));
    vec3 base=hoC(h.x*6.+cs+arm)*fl;
    vec3 acc=hoC(h.x*6.+cs+arm+2.+floor(h2.w*3.))*fl,acc2=hoC(h.x*6.+cs+arm+4.+floor(h2.z*2.))*fl,cr=HOCR*fl;
    vec2 q=tq,fq=q/.4;float fs=.4,fm=1.,sty=h2.w,nP=1.-fPar,rvz=nP*smoothstep(32.,64.,tR/px);
    float r=length(q);
#if HD>=1
    float zz=smoothstep(120.*HG,210.*HG,tR/px);
#else
    float zz=smoothstep(120.,210.,tR/px)*mix(1.,smoothstep(1.3,2.,uZoom),hero);
#endif
    // nested layers that follow the silhouette inward (three colours with ink seams): the layered rings inside every
    // character come from the silhouette distance the depth pass already found
    float lu=-tdU/.14,lk=floor(lu);
    vec3 lay=mix(mix(base,acc,step(.5,lk)),mix(cr*.92,acc2,step(.5,sty)),step(1.5,lk));
    lay=mix(lay,mix(lay,HOINK,.8),hoA(abs(fract(lu+.5)-.5)*.14-w*.3,pq)*step(.5,lu)*lod*ik);
    // every character type is shaded (straight-line code compiles far faster on D3D11 than a branch chain), then selected
    vec3 cA=vec3(0.);vec2 fqA=vec2(0.);float fsA=0.,fmA=0.;
    {float wT=step(tTy,.5);vec3 col=vec3(0.);vec2 fq=q/.4;float fs=.4,fm=1.;
      // ringed planet: wavy latitude bands (rainbow or two-tone), a ringed storm eye, a shine; a three-band ring that
      // passes behind the body on the far side
      float yb=q.y*3.6+.16*sin(q.x*8.+mt*1.1+h.z*6.)+.5,bi=floor(yb);
      vec3 bc=mix(hoC(h.x*6.+cs+arm+bi)*fl,mix(base,acc,mod(bi,2.)),step(.4,sty));
      bc=mix(bc,mix(bc,HOINK,.8),hoA((.5-abs(fract(yb)-.5))/3.6-w*.3,pq)*lod*ik);
      bc=mix(bc,bc*bc/max(max(bc.r,max(bc.g,bc.b)),.05)*.55,hoA(length(vec2((fract(q.x*9.+.5*bi)-.5)/9.,(fract(yb)-.5)/3.6))-.015,pq)*zz);
      float sd=length((q-vec2(.2,-.22))/vec2(.17,.1));
      bc=mix(bc,mix(acc2,cr,step(.5,fract(sd*2.))),hoA((sd-1.)*.1,pq)*lod*step(h2.y,.55));
      bc=mix(bc,cr,hoA(length((q-vec2(-.24,.3))/vec2(.17,.08))-1.,pq*6.)*.8*lod);
      {vec2 sq2=rot(tSa)*(q-vec2(.07,-.09));float es2=length(sq2/vec2(1.,.3));bc*=1.-.42*hoA((abs(es2-.86)-.13)*.3,pq)*tRg*nP*lod*step(r,.6);}
      vec2 rq=rot(tSa)*q;float e=length(rq/vec2(1.,.3)),dR=hoRingD(q,tSa);
      vec3 rcl=mix(mix(cr*.95,acc,step(.82,e)),acc2,step(.91,e))*(1.+.7*prA);
      rcl=mix(rcl,rcl*rcl/max(max(rcl.r,max(rcl.g,rcl.b)),.05)*.6,hoA(abs(fract(e*36.)-.5)/36.-.0035,pq)*zz);
      {float ra=hoAt(rq.y/.3,rq.x),rk2=floor(ra*30./TAU+.5);
       rcl=mix(rcl,HOCR*(1.+1.2*prA)*fl,hoA(length(vec2((ra-rk2*TAU/30.)*.865,(e-.865)*.6))-.013,pq)*zz);}
      rcl=mix(rcl,HOINK,ik*hoA(abs(dR)-w*.5,pq));
      float ringOn=hoA(dR-w*.5,pq)*tRg*max(step(.6,r),step(rq.y,0.));
      col=mix(bc,rcl,ringOn);
      fs=.4;fm=hoA(r-.6+w,pq)*(1.-ringOn);
      cA+=col*wT;fqA+=fq*wT;fsA+=fs*wT;fmA+=fm*wT;}
    {float wT=step(abs(tTy-1.),.5);vec3 col=vec3(0.);vec2 fq=q/.4;float fs=.4,fm=1.;
      // chubby star: nested star layers, cream tip dots that glint with the hats
      vec2 sq=rot(tSa)*q;float kt=floor(hoAt(sq.x,sq.y)*5./TAU+.5)*TAU/5.;
      {float sa5=hoAt(q.y,q.x),sk5=floor(sa5*56./TAU);
       lay=mix(lay,cr*(.95+1.1*uHat*mod(sk5,2.)),hoA(max(abs(fract(lu)-.5)*.14-.0055,(abs(fract(sa5*56./TAU)-.5)-.27)*r*TAU/56.),pq)*max(zz,rvz)*step(lu,2.5));}
      lay=mix(lay,mix(vec3(1.75,1.15,.32),HOCR,.3)*fl,hoA(-tdU-.055,pq)*nP*lod);
      lay=mix(lay,HOINK,hoA(abs(-tdU-.055)-max(.008,pq*.5),pq)*nP*lod*ik);
      col=mix(lay,cr*(1.+1.5*uO2.z+.8*uHat),hoA(length(sq-vec2(sin(kt),cos(kt))*.68)-.075,pq)*lod);
      fs=.34;
      cA+=col*wT;fqA+=fq*wT;fsA+=fs*wT;fmA+=fm*wT;}
    {float wT=step(abs(tTy-2.),.5);vec3 col=vec3(0.);vec2 fq=q/.4;float fs=.4,fm=1.;
      // sun: rays in alternating colours with a light spine (the hero's rays are the spectrum), a banded disc rippling
      // outward one band per beat, a golden face disc
      float a=hoAt(q.y,q.x),n=mix(12.,mix(16.,20.,fPar),hero),kr=floor(a*n/TAU+.5);
      col=mix(base,acc,mod(kr,2.))*(1.+1.3*heroSv*hero);
      col=mix(col,mix(col,cr,.45),hoA(abs(a-kr*TAU/n)*r-.025*r,pq)*step(.6,r));
      col=mix(col,cr*(1.+.9*uHat),hoA(length(vec2((a-kr*TAU/n)*r,(fract(r*11.-tb*.5)-.5)/11.))-.011,pq)*step(.62,r)*zz);
      float rb=(.56-r)/.07+tb*.5,rk=mod(floor(rb),2.);
      vec3 dc=mix(mix(acc2,cr*.9,rk),mix(base,acc2,rk),step(.5,sty));
      dc=mix(dc,mix(dc,HOINK,.8),hoA((.5-abs(fract(rb)-.5))*.07-w*.25,pq)*lod);
      col=mix(col,dc,hoA(r-.56,pq));
      col=mix(col,mix(vec3(2.,1.55,.3),vec3(2.1,1.9,1.55),step(.6,h2.z))*fl,hoA(r-.38,pq));
      col=mix(col,HOINK,ik*max(hoA(abs(r-.38)-w*.5,pq),hoA(abs(r-.56)-w*.4,pq)*step(.5,r)));
      col=mix(col,mix(HOINK,acc2,.35),hoA(length(vec2((fract(a*32./TAU)-.5)*TAU/32.*.345,r-.345))-.009,pq)*zz);
      fs=.36;fm=hoA(r-.38,pq);
      cA+=col*wT;fqA+=fq*wT;fsA+=fs*wT;fmA+=fm*wT;}
    {float wT=step(abs(tTy-4.),.5);vec3 col=vec3(0.);vec2 fq=q/.4;float fs=.4,fm=1.;
      // rocket: three-layer flame, fins, a two-tone body with a red nose seam, a porthole with the face inside
      vec2 f=rot(-.7)*vec2(q.x+.42,abs(q.y)-.3);float dfn=hoEl(f,vec2(.26,.12)),db=hoEl(q-vec2(.06,0.),vec2(.8,.36));
      float fr=length((q-vec2(-.78-.12*tAux,0.))/vec2(.24+.14*tAux,.15));
      col=mix(mix(hoC(cs+1.)*1.6,vec3(2.3,1.9,.6),hoA((fr-.7)*.15,pq)),vec3(2.6,2.4,2.),hoA((fr-.38)*.15,pq))*(1.+.7*uO2.z+.4*uHat);
      col=mix(col,acc2,hoA(dfn,pq));
      vec3 bc=mix(base,acc,step(.5,q.x));
      bc=mix(bc,cr,step(abs(q.x+.27),.06));
      bc=mix(bc,HOINK,max(hoA(abs(abs(q.x+.27)-.06)-w*.3,pq),hoA(abs(q.x-.5)-w*.3,pq))*ik*lod);
      bc=mix(bc,cr*1.05,hoA(length(vec2(q.x-.42,(fract(q.y*10.)-.5)/10.))-.012,pq)*zz);
      {vec2 rv=vec2(min(min(abs(q.x+.205),abs(q.x+.335)),abs(q.x-.44)),(fract(q.y/.09)-.5)*.09);
       bc=mix(bc,mix(HOINK,cr,.3),hoA(length(rv)-.017,pq)*rvz);bc=mix(bc,cr*1.25,hoA(length(rv+vec2(.006,-.006))-.006,pq)*rvz);
       bc=mix(bc,mix(bc,HOINK,.7),hoA(abs(abs(q.y)-.17)-max(.006,pq*.5),pq)*step(q.x,-.335)*nP*lod);}
      vec2 pc=q-vec2(.12,.02);float pr=length(pc);
      bc=mix(bc,mix(cr,mix(vec3(.6,1.5,2.1),cr,.25)*fl,hoA(pr-.21,pq)),hoA(pr-.27,pq));
      bc=mix(bc,HOINK,ik*max(hoA(abs(pr-.27)-w*.4,pq),hoA(abs(pr-.21)-w*.35,pq)));
      bc=mix(bc,mix(HOINK,acc2,.3),hoA(length(vec2((fract(hoAt(pc.y,pc.x)*12./TAU)-.5)*TAU/12.*.24,pr-.24))-.008,pq)*zz);
      col=mix(col,bc,hoA(db,pq));
      col=mix(col,HOINK,ik*max(hoA(abs(db)-w*.5,pq),hoA(abs(dfn)-w*.5,pq)*step(0.,db)));
      fq=pc/.2;fs=.2;fm=hoA(pr-.21,pq);
      cA+=col*wT;fqA+=fq*wT;fsA+=fs*wT;fmA+=fm*wT;}
    {float wT=step(abs(tTy-5.),.5);vec3 col=vec3(0.);vec2 fq=q/.4;float fs=.4,fm=1.;
      // contrail: puffy cream smoke clouds behind the rockets
      col=mix(HOCR*.95,mix(HOCR,vec3(.7,1.,1.9),.35),hoA(tdU+.12,pq));fm=0.;
      cA+=col*wT;fqA+=fq*wT;fsA+=fs*wT;fmA+=fm*wT;}
    {float wT=step(5.5,tTy);vec3 col=vec3(0.);vec2 fq=q/.4;float fs=.4,fm=1.;
      // saucer: striped beam, a disc with a ring of lights that chase on the hats, a glass dome with the pilot face
      float bx=abs(q.x)/max(.2-(q.y+.2)*.45,.02),bs=fract(q.y*7.+mt*5.);
      col=mix(mix(hoC(cs+3.),cr,.5),cr*1.2,step(.5,bs))*(.8+.7*kick);
      col=mix(col,mix(col,HOINK,.75),hoA(abs(bx-1.)*.2-w*.4,pq)*lod);
      float dD=hoEl(q-vec2(0.,-.1),vec2(.98,.34));
      vec3 dsc=mix(base,acc,step(q.y,-.08));
      float la=floor((q.x+.95)/.19),lx=(fract((q.x+.95)/.19)-.5)*.19;
      dsc=mix(dsc,mix(hoC(la+cs),cr*1.3,step(.5,fract(la*.5+tb*2.)))*(1.+1.4*uO2.z+uHat),hoA(length(vec2(lx,q.y+.16))-.06,pq)*lod);
      dsc=mix(dsc,mix(dsc,HOINK,.7),hoA(abs(abs(lx)-.095)-max(.006,pq*.5),pq)*step(q.y,-.09)*nP*lod);
      dsc=mix(dsc,mix(HOINK,cr,.3),hoA(length(vec2((fract(q.x/.065)-.5)*.065,q.y+.02))-.013,pq)*rvz);
      col=mix(col,dsc,hoA(dD,pq));
      col=mix(col,HOINK,ik*hoA(abs(dD)-w*.5,pq));
      float dG=length(q-vec2(0.,.2))-.33;
      col=mix(col,mix(acc2,mix(vec3(.55,1.4,2.),cr,.3),.75),hoA(dG,pq));
      col=mix(col,HOINK,ik*hoA(abs(dG)-w*.5,pq)*step(-.02,q.y-.1));
      col=mix(col,cr*1.3,hoA(abs(length(q-vec2(0.,.2))-.295)-.014,pq)*step(q.x,-.04)*step(.24,q.y)*nP*lod);
      fq=(q-vec2(0.,.2))/.24;fs=.24;fm=hoA(dG+.06,pq);
      cA+=col*wT;fqA+=fq*wT;fsA+=fs*wT;fmA+=fm*wT;}
    col=cA;fq=fqA;fs=max(fsA,.05);fm=fmA;faceM=fm*lod;
#if HD>=1
    {float fmask=1.-fm*(1.-smoothstep(.85,1.1,length(fq)))*lod;
     col=mix(col,hoEngrave(col,q,pq,h.y,acc,acc2,.7),fmask*(1.-hero)*fPar);
     // printed trim: a thin line of the accent colour just inside the outline
     col=mix(col,acc2,hoA(abs(tdU+.11)-max(.012,pq*.6),pq)*smoothstep(10.,22.,tR/px)*.75*fmask*(1.-hero));}
#endif
#if HD<1
    col=mix(col,acc2,hoA(abs(tdU+.11)-max(.012,pq*.6),pq)*zz*.75*(1.-fm*(1.-smoothstep(.85,1.1,length(fq)))*lod)*(1.-hero)*step(tTy,4.5));
#endif
    // v13 zoom-in ornament: on big characters (from ~55 px radius, full at ~110 px) a fine print of glitter dots in the
    // character's own colours resolves, so zooming in reveals more detail instead of a magnified fill
    float mz=smoothstep(55.*HG,110.*HG,tR/px)*(1.-hero)*step(tTy,4.5)*fPar;
    if(mz>.002){vec2 g=q*vec2(14.,12.)+vec2(.5*floor(q.y*12.),0.);float dg=length(fract(g)-.5)/14.-.012;
      col=mix(col,col*1.4+acc2*.12,hoA(dg,pq)*mz*.75);}
    // v13 zoomed out (orrery / galaxy): characters smaller than a few pixels take their orbit's colour, so the system
    // reads as rainbow rings made of star-folk instead of confetti (cross-fades in from zoom .55 to .25)
    col=mix(col,hoC(tBand+cs+arm)*(.95+.5*hoBand(tBand))*clamp(dot(col,vec3(.3,.5,.2))/max(dot(base,vec3(.3,.5,.2)),.05),.6,1.3),
      (1.-smoothstep(3.,11.,tR/px))*(1.-hero)*(1.-fPar)*smoothstep(.55,.25,uZoom)*.9);
    // Foil press along the figure silhouette. Keep faces clear and fade the dot pitch below two pixels.
    float pressDepth=clamp(log2(max(uDetail,.5))+1.,0.,4.)*.25*fPar;
    float stampPhase=(q.x+.35*q.y)*24.+sin(q.y*7.);
    float stamp=.5+.5*cos(stampPhase), apron=smoothstep(.05,.24,-tdU)*(1.-smoothstep(.30,.52,-tdU));
    float clearFace=1.-fm*(1.-smoothstep(.78,1.13,length(fq)));
    col=mix(col,col*.72+acc2*.34,apron*pressDepth*clearFace*(.35+.65*stamp)*(1.-smoothstep(.035,.15,pq)));
    // v28 toy finish (orrery and galaxy): cel shading from a light at the upper left. Planets and suns are spheres; stars,
    // rockets and saucers are inflated from their silhouette. A crisp terminator into a cool shadow, a bounce light of an
    // accent colour along the dark edge, a thin lit rim on the light side, a vinyl gloss with a second small glint.
    {float pol=(1.-fPar)*(1.-step(abs(tTy-5.),.5))*smoothstep(4.,10.,tR/px);
     const vec3 L3=vec3(-.5,.6,.62);
     float dIn=clamp(-tdU,0.,1.),hI=smoothstep(0.,.3,dIn);
     vec2 wv=(p-tc)/max(tR,1e-5),sqS=rot(tSa)*q;float e0=hoStar(sqS,.95,.5);
     vec2 gS=rot(-tSa)*vec2(hoStar(sqS+vec2(.01,0.),.95,.5)-e0,hoStar(sqS+vec2(0.,.01),.95,.5)-e0);
     vec2 gn=mix(wv/max(length(wv),1e-4),gS/max(length(gS),1e-7),step(abs(tTy-1.),.5));
     float rr=length(wv),isR=max(step(tTy,.5)*step(rr,.6),step(abs(tTy-2.),.5)*step(rr,.56));
     vec3 N=mix(normalize(vec3(gn*(1.-hI)*1.3,hI+.12)),vec3(wv/.6,sqrt(max(1.-rr*rr/.36,0.))),isR);
     float dif=dot(N,L3),aaD=pq*3.+.01,lit=smoothstep(-aaD,aaD,dif-.1);
     float kf=1.-.7*fm*(1.-smoothstep(.85,1.1,length(fq)));
     col=mix(col,col*vec3(.4,.36,.68)+vec3(.012,.006,.04),(1.-lit)*pol*kf);
     col=mix(col,mix(acc2,vec3(.35,1.1,1.25),.45)*.8,hoA(dIn-.07,pq)*smoothstep(.02,-.3,dif)*pol*.85);
     col=mix(col,col*1.25+HOCR*.35,hoA(abs(dIn-.05)-max(.013,pq*.6),pq)*smoothstep(.3,.65,dif)*pol*.85);
     float sp=dot(N,vec3(-.28,.34,.9)),aaS=pq*1.5+.002;vec2 gq=rot(.7)*(wv-vec2(-.22,.27));
     col=mix(col,HOCR*1.25,mix(smoothstep(.975-aaS,.975+aaS,sp)*step(.05,dIn),max(hoA((length(gq/vec2(.12,.05))-1.)*.05,pq),hoA(length(wv-vec2(-.38,.1))-.03,pq)),isR)*pol*.9*kf);
     col=mix(col,mix(hoC(uP2.x),vec3(.05,.025,.15),.6)*.6,fGal*(1.-hero)*(1.-smoothstep(.12,.85,tdl))*.38);}
    col=mix(col,hoFace(col,fq,pq/fs,max(mo,step(0.,eo)*step(eo,.2)*(.3+.6*max(uP2.w,kick))),bl,brk,h,lod,eo),fm);
    col=mix(hoC(tBand+cs)*(.9+.5*hoBand(tBand)),col,mix(1.,smoothstep(3.,10.,tR/px),fPar*(1.-hero)));
    // v23c: characters riding the dust lane are a quieter value of their colours
    col*=1.-.38*fGal*(1.-hero)*step(tz,1e5)*step(.55,fract((hoAt(Pc.y,Pc.x)-2.4*log(max(length(Pc),.02))+gRot)/TAU*2.));
  }
  // drop shadows and ink: small, far characters get a deep indigo seam (never a brown net), big ones black ink
  col=mix(col,col*.55+vec3(.02,.01,.06),.6*shC*step(tz,shZ));
#if HD>=1
  {gGRot=gRot;gRho0=rho0;gSp=sp;gTilt=tilt;gYh=yh;gH=H;gRw=Rw;gLg=lg;gZ0=Z0;gSw=sw;gTb=tb;gTr=tr;gRate=rate;gGd=gd;gFGal=fGal;gFPar=fPar;gVsI=vsI;gKick=kick;gBsS=bsS;gSnE=snE;gBrk=brk;gEBig=eBig;gPx=px;gRh=Rh;gT=T;gBE=bE;gSc=sc;
   float rcv=(1.-gnd*fPar*step(yh,p.y))*(1.-fW);
   float hsR=mix(clamp(tR,.02,.12),mix(.055,Rw/max(H/max(uH,1e-5),1.),step(p.y,yh)*fPar),gnd);
   int nS=int(float(HD==1?5:HD==2?8:HD==3?12:HD==4?20:34)*clamp(uDetail/float(HD==1?2.:HD==2?3.:HD==3?4.5:HD==4?6.5:10.),.5,1.6));
   float sh=0.;
   if(rcv>.5&&tz<9e5){
     vec2 L=vec2(.62,.78);
     for(int i=int(min(uZoom,0.));i<nS;i++){float fi=float(i)+.5,ra=sqrt(fi/float(nS)),an=fi*2.39996;
       vec2 off=(L+vec2(cos(an),sin(an))*ra*.22)*hsR*.42;
       sh+=hoCast(p+off,tz);}
     sh/=float(nS);
   }
   col=mix(col,col*.5+vec3(.02,.01,.06),.62*sh*(1.-.75*faceM));}
#endif
  float ink=max(topInk,rimC*step(tz,rimZ));
  col=mix(col,mix(mix(col,vec3(.07,.025,.2),.75),HOINK,smoothstep(10.,26.,tR/px)*(1.-gnd)),ink);
  // ---- v28 giants (orrery and galaxy): the giant-planet event is a polished giant that flies across the frame (off the
  // centre, at most about a third of the picture at the home framing); four more ride the far orbits, stepping on the beat,
  // and peek in at the edges until the camera pulls back. One giant per pixel, one call.
  float gCv=0.;
  {float gfp=evb/16.,gsd=step(.5,fract(vs*9.7))*2.-1.,RgF=.21*sqrt(uZoom/.6)*(1.+.05*kick);
   vec2 cF=vec2(gsd*mix(-1.6,1.6,gfp),(.2+.05*sin(PI*gfp))*(step(.5,fract(vs*5.9))*2.-1.));
   vec2 vJ=(p0-cF)/RgF;float pqJ=1./(uRes.y*RgF),bJ=mix(1e3,length(vJ),eG*step(.001,evp));
   vec4 hJ=vec4(fract(vs*3.3),fract(vs*7.7),fract(vs*1.9),fract(vs*4.3));float fJ=1.;
   for(int i=int(min(uZoom,0.));i<4;i++){float fi=float(i);vec4 hg=hoH(vec2(fi,9.),vsI);
     float rG=1.95+.95*fi+.25*hg.x,Rg=(.26+.1*hg.y+.05*fi)*(1.+.05*hoSb),th=hg.z*TAU-gd*sw*TAU/(36.+10.*fi);
     vec2 vv=(p-sc-vec2(cos(th),sin(th)*tilt)*rG)/Rg;float dn=length(vv),s=step(dn,min(bJ,2.6))*(1.-fPar);
     bJ=mix(bJ,dn,s);vJ=mix(vJ,vv,s);pqJ=mix(pqJ,px/Rg,s);hJ=mix(hJ,hg,s);fJ=mix(fJ,step(.35,hg.w),s);}
   gCv=step(bJ,2.7)*hoA(length(vJ)-1.,pqJ);
   if(bJ<2.7)col=hoGiant(col,vJ,pqJ,hJ,cs,mt,hoSb,clamp(uP2.w+.3*kick,0.,1.),uP5.w,fJ);}
  // ---- v13 air / hats: a holographic sticker sheen, thin bands of light gliding diagonally over the cosmos; brightness =
  // the air level and the hat activity (light only: it lifts the colour underneath, its strongest channel most, so hue and saturation stay)
  col+=1.3*aiA*smoothstep(.55,1.,sin(dot(p0,vec2(2.3,-1.4))*9.-uTime*2.6))*col*col/max(max(col.r,max(col.g,col.b)),.05);
  // ---- hat sparkles: four-point stars pop over the cosmos on the hats / air onsets
  {
    float sgS=mix(mix(7.,4.6,fGal),10.,fW);vec2 sg=p0*sgS;vec2 si=floor(sg);vec2 sf=sg-si-.5;vec4 sh4=fract(h21(si+floor(tb*2.)*7.13)*vec4(1.,13.7,71.3,313.1));
    sf-=(sh4.xy-.5)*.5;
    float sz=(.16+.26*sh4.z)*(1.+.5*uB2.w+.3*htA)*clamp(htA*1.3+uO2.w+1.4*uB2.w,0.,1.)*step(.45-.3*uB2.w-.1*htA+.15*fGal,sh4.w)*(.75+.25*sin(uTime*7.+sh4.z*40.));
    vec2 aq=abs(sf);float ds=(aq.x*aq.y*30.+max(aq.x,aq.y)-sz*.75)/sgS;
    col=mix(col,mix(hoC(floor(sh4.z*6.))*2.2,vec3(2.2,2.1,1.8),clamp(1.-4.5*max(aq.x,aq.y)/(sz*.75+1e-3),0.,1.)),hoA(ds,1./uRes.y)*step(.001,sz)*(1.-.9*faceM)*(1.-.85*gCv));
  }
  // ---- drop / phrase wipe: a big-bang hoop of rainbow bands with a ring of star spikes on its leading edge
  if(step(1e-3,wr)*step(wr,1.6)>.5){
    float e=length(p0)-wr,x=(e+.1)/.02,pw=1./(uRes.y*.02);
    col=mix(col,hoC(floor(x)+cs)*1.5,hoA(abs(x-2.5)-2.5,pw));
    col=mix(col,HOINK,smoothstep(pw*1.5,0.,abs(fract(x+.5)-.5)-.04)*step(abs(x-2.5),3.));
  }
  // v13: a touch more chroma so the added light (sheen, sparkles, lit belts) never pales the cosmos
  col=mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,1.1)*1.06;
  fragColor=vec4(max(col,0.),0.);
}
`;
