const R_UMI = `
// UMI POP: a superflat smiling sea pouring down one enormous whirlpool. Thousands of little squid (with fish, octopi,
// pufferfish, starfish, bubbles, turtles and rays among them) stream in spiral arms down a log-polar funnel: big near
// the rim, smaller and countless toward the eye, forever. Seven depth layers turn at their own rates. Outside the
// whirlpool's rainbow rim the flat pop sea of earlier versions goes on, with schools of giant fish made of fish.
// Formations (families): 0 SPIRAL (2-4 arms), 1 RINGS (lanes of rings swimming alternate ways), 2 MAELSTROM (5-7 tight
// arms, fast), 3 BLOOM (straight petals, the swarm rises out of the eye). A new one rolls down the funnel behind a
// rainbow ring. Kicks send a wave of puffed-up creatures down the funnel; every beat the whole sea strokes one notch.
// uP1 [swim beats (trav + build extra), mt, kick env, chord/hat/bass pack]   uP2 mouths [carpet(air), small(bass), mid(harmony), big(lead)]
// uP3 [wipe (9 = none), build/breakdown pack, kick waves pack, air/drop pack]   uP4 [famA + snare twirl, vsA, event+progress, colour shift]
// uP5 [famB + snare twirl, vsB, trav, bar blink]   uM1, uM2: the six palette colours (linear)
#if HD>=1
#if HD>=5
#define UM_X 6
#define UM_AA 13
#elif HD>=4
#define UM_X 5
#define UM_AA 8
#elif HD>=3
#define UM_X 4
#define UM_AA 5
#elif HD>=2
#define UM_X 4
#define UM_AA 4
#else
#define UM_X 3
#define UM_AA 3
#endif
int umZ;
#endif
vec3 umiC(float i){float k=i-6.*floor((i+.5)/6.);
  vec3 a=k<.5?uM1[0]:(k<1.5?uM1[1]:uM1[2]),b=k<3.5?uM2[0]:(k<4.5?uM2[1]:uM2[2]);return k<2.5?a:b;}
const vec3 UMINK=vec3(.012,.01,.035);
float umiAt(float y,float x){float ax=abs(x),ay=abs(y),t=min(ax,ay)/max(max(ax,ay),1e-20),s=t*t;
  float r=((-.0464964749*s+.15931422)*s-.327622764)*s*t+t;r=mix(r,1.5707963-r,step(ax,ay));r=mix(r,3.1415927-r,step(x,0.));return r-2.*r*step(y,0.);}
vec4 umiH(vec2 id,float L){return fract(sin(vec4(dot(id,vec2(127.1,311.7)),dot(id,vec2(269.5,183.3)),dot(id,vec2(419.2,371.9)),dot(id,vec2(113.5,271.9)))+L*7.31)*43758.545);}
float umiEl(vec2 p,vec2 ab){float k0=length(p/ab),k1=length(p/(ab*ab));return k0*(k0-1.)/max(k1,1e-5);}
float umiA(float d,float e){return clamp(.5-.5*d/e,0.,1.);}
float umiBack(float x){x=min(x/.42,1.)-1.;return 1.+2.70158*x*x*x+1.70158*x*x;}
// a kick wave running down the funnel: k = its progress 0..1, ln = log radius
float umiKw(float ln,float k){float d=(ln-1.15+k*8.2)*1.5;return exp(-d*d)*(1.-k)*step(.001,k)*step(k,.995);}
// ---- silhouettes (units of the character radius)
float umiStar(vec2 p){
  const vec2 k1=vec2(.809016994,-.587785252),k2=vec2(-.809016994,-.587785252);
  p.x=abs(p.x);p-=2.*max(dot(k1,p),0.)*k1;p-=2.*max(dot(k2,p),0.)*k2;p.x=abs(p.x);p.y-=.86;
  vec2 ba=.5*vec2(-k1.y,k1.x)-vec2(0.,1.);float h=clamp(dot(p,ba)/dot(ba,ba),0.,.86);
  return length(p-ba*h)*sign(p.y*ba.x-p.x*ba.y)-.09;
}
// fish facing +x: round body, forked tail that wags about its joint, a dorsal fin
float umiTail(vec2 q,float wag){vec2 t=rot(wag)*(q+vec2(.42,0.));
  float tl=max(max((abs(t.y)+t.x*1.05-.07)*.69,-t.x-.52),t.x-.1);return max(tl,((-t.x-.36)*1.3-abs(t.y))*.61);}
float umiFish(vec2 q,float wag){
  float b=umiEl(q-vec2(.1,0.),vec2(.64,.46));
  float fn=umiEl(rot(.45)*(q-vec2(-.04,.4)),vec2(.3,.13));
  return min(min(b,umiTail(q,wag)),fn);
}
// octopus: domed head and four wavy tentacles that flare out when it jets
vec3 umiOctoT(vec2 q,float fl,float ph){
  float y=-q.y+.02,sp=1.+(.3+.55*fl)*clamp(y,0.,1.);
  float xs=q.x/sp,k=clamp(floor(xs/.29+2.),0.,3.);
  float lx=(xs-(k-1.5)*.29-.07*sin(y*7.-ph+k*1.9)*y)*sp,len=.74+.12*fl;
  return vec3(length(vec2(lx,y-clamp(y,0.,len)))-.13*(1.-.5*clamp(y/len,0.,1.)),lx,y);
}
float umiOcto(vec2 q,float fl,float ph){return min(umiEl(q-vec2(0.,.24),vec2(.6,.54)),umiOctoT(q,fl,ph).x);}
// pufferfish: round, 14 spikes that grow when it puffs up on the kick, a little tail
float umiPuff(vec2 q,float pf){
  float r=length(q),s=1.-abs(fract(umiAt(q.y,q.x)*2.2282)-.5)*2.;
  float d=(r-.6-.08*pf-(.05+.17*pf)*s*s*s)*.8;
  return min(d,umiEl(q-vec2(-.74-.06*pf,0.),vec2(.17,.25)));
}
// the little squid, mantle tip up: x = the rounded mantle, y = the two fins at the tip (they flap with the stroke)
vec2 umiSqM(vec2 q,float fl){
  vec2 f=vec2(abs(q.x),q.y),m=q-vec2(0.,.16);m.x/=1.-.42*clamp(m.y/.55,0.,1.);
  return vec2(umiEl(m,vec2(.36-.04*fl,.55+.05*fl))*.8,umiEl(rot(.62-.4*fl)*(f-vec2(.25,.5)),vec2(.25,.11)));
}
// its six arms (the two long ones end in clubs), trailing below: distance, across, along
float umAW;   // the squid arms' half width in body units (raised for tiny squid so their arms stay a pixel wide)
vec3 umiSqA(vec2 q,float fl,float ph){
  float y=-q.y-.2,sp=1.+(.45+.9*fl)*clamp(y,0.,1.);
  float xs=q.x/sp,k=clamp(floor(xs/.115+3.),0.,5.),kc=k-2.5,lg=step(abs(abs(kc)-1.5),.1);
  float lx=(xs-kc*.115-.08*sin(y*7.5-ph+k*1.4)*y)*sp,len=.44+.22*lg+.08*fl;
  float dA=length(vec2(lx,y-clamp(y,0.,len)))-max(.07*(1.-.45*clamp(y/len,0.,1.)),umAW);
  return vec3(min(dA,length(vec2(lx,y-len))-.095*lg),lx,y);
}
float umiGuest(vec2 q,float ty,float stroke){
  if(ty<6.5){
    // Sea turtle. The two pairs of flippers hinge separately from the stationary shell.
    vec2 v=vec2(q.x,abs(q.y));
    float front=umiEl(rot(.55+.30*stroke)*(v-vec2(.21,.38)),vec2(.11,.24));
    float rear=umiEl(rot(-.68-.13*stroke)*(v-vec2(-.33,.29)),vec2(.10,.17));
    return min(min(front,rear),min(umiEl(q+vec2(.055,0.),vec2(.535,.39)),umiEl(q-vec2(.49,0.),vec2(.22,.19))));
  }
  // Manta, seen from above. The long tail flexes behind its two broad wings.
  float span=abs(q.y),chord=max(0.,1.-span/.83);
  float wing=max(abs(q.x-.02+.23*span-.13*stroke*span*span)-(.053+.46*chord*chord),span-.83);
  float tail=max(abs(q.y-.074*sin((q.x+.3)*5.+stroke))-.032,max(q.x+.20,-.95-q.x));
  return min(wing,tail);
}
float umiSil(vec2 q,float ty,float wag,float fl,float ph,float pf,float sa){
  float d=1e3;
  if(ty>5.5)d=umiGuest(q,ty,wag);
  else if(ty>4.5){vec2 m=umiSqM(q,fl);d=min(min(m.x,m.y),umiSqA(q,fl,ph).x);}
  else{
    d=umiFish(q,wag);
    d=mix(d,umiOcto(q,fl,ph),step(.5,ty));
    d=mix(d,umiPuff(q,pf),step(1.5,ty));
    d=mix(d,umiStar(rot(sa)*q),step(2.5,ty));
    d=mix(d,length(q)-.7,step(3.5,ty));
  }
  return d;
}
float umiHeart(vec2 p){p.x=abs(p.x);vec2 q=p-.5*max(p.x+p.y,0.);
  return mix(sqrt(min(dot(p-vec2(0.,1.),p-vec2(0.,1.)),dot(q,q)))*sign(p.x-p.y),length(p-vec2(.25,.75))-.35355,step(1.,p.y+p.x));}
// kawaii face in face units: two eyes (front) or one big side eye (sd=1, fish); big glossy eyes with two glints,
// happy closed arcs (singing / sleepy), heart eyes, a wink; cheeks; a smile that opens into a round singing "o"
vec3 umiFace(vec3 col,vec2 f,float pf,float mo,float bl,float slp,vec4 h,float lod,float eo,float sd){
  float lw=max(.075,1.25*pf),ex=eo<0.?fract(h.w*7.77+h.y*3.1):eo;
  vec2 gz=vec2(sin(uP1.y*.9+h.y*6.),cos(uP1.y*.7+h.z*6.))*.05*(1.-slp);
  float happy=max(step(ex,.18),step(.5,slp)),heart=(1.-happy)*step(ex,.3),wink=(1.-happy)*step(.9,ex)*step(0.,f.x)*(1.-sd);
  float es=1.+.35*sd;
  vec2 ck=vec2(mix(abs(f.x)-.6,f.x+.05,sd),f.y+.2);
  col=mix(col,mix(col,vec3(1.7,.3,.45),.6),umiA(length(ck/vec2(.17,.11))-1.,pf)*step(.25,h.w)*lod);
  vec2 e=vec2(mix(abs(f.x)-.36,f.x,sd),f.y-.14)/es-gz;
  float op=(1.-bl)*(1.-slp);
  float de=(length(e/vec2(.14,.2*max(op,.08)))-1.)*.14*es;
  vec2 ea=vec2(mix(abs(f.x)-.36,f.x,sd),f.y-.08)/es;float darc=max(abs(length(ea)-.13)-lw*.5/es,-ea.y)*es;
  float cl=max(max(happy,wink),step(op,.15));
  float eye=mix(umiA(de,pf),umiA(darc,pf),cl);
  float hh=heart*step(.15,op);
  float dh=umiHeart((e+vec2(0.,.15))/.3)*.3*es;
  col=mix(col,UMINK,mix(eye,umiA(dh-lw*.6,pf),hh)*lod);
  col=mix(col,vec3(2.,.12,.35)*(1.+.6*uO2.y),umiA(dh,pf)*hh*lod);
  float gl=max(umiA(length(e-vec2(.045,.08))-.055,pf/es),umiA(length(e-vec2(-.05,-.08))-.028,pf/es))*step(.3,op)*(1.-cl)*(1.-hh);
  col=mix(col,vec3(1.5),gl*lod);
  // mouth: closed = small smile; open = round singing "o" with a tongue
  vec2 m=vec2(f.x-.5*sd,f.y+.3+.04*sd);
  float om=smoothstep(.1,.25,mo),ry=.03+.25*mo;
  float dm=umiEl(m,vec2(.13+.09*mo,ry));
  float ds=max(abs(length(m-vec2(0.,.2))-.24)-lw*.5,m.y-.12);
  vec3 mc=mix(vec3(.6,.02,.08),vec3(1.6,.4,.5),umiA(length(m-vec2(0.,-ry*.7))-ry*.55,pf));
  col=mix(col,UMINK,umiA(ds,pf)*(1.-om)*lod);
  col=mix(col,mc,umiA(dm,pf)*om*lod);
  col=mix(col,UMINK,umiA(abs(dm)-lw*.5,pf)*om*lod);
  return col;
}
// print textures (line distance in body units): 0 scales, 1 shippo (interlocking circles), 2 uroko (triangle lattice), 3 yagasuri (arrow chevrons)
float umiPrint(vec2 q,float k,float n){
  vec2 g=q*n;
  if(k<.5){float rw=floor(g.y);return abs(length(vec2(fract(g.x+.5*rw)-.5,fract(g.y)))-.5)/n-.004;}
  if(k<1.5){vec2 f=fract(g*.6)-.5;return min(abs(length(f)-.5),abs(length(abs(f)-.5)-.5))/(n*.6)-.0035;}
  if(k<2.5){vec2 t=g*.8;return min(min(abs(fract(t.y)-.5),abs(fract(t.x*.8660254+t.y*.5)-.5)),abs(fract(t.x*.8660254-t.y*.5)-.5))/(n*.8)-.0035;}
  vec2 a=g*.7;return abs(fract(a.y+abs(fract(a.x)-.5))-.5)/(n*.7)-.006;
}
// the giant fishes' macro cell at world position m: xy = the fish's own coordinates, z = its hash
vec3 umiGq(vec2 m,float gd,float tr){
  vec2 mu=rot(.42)*(m-vec2(gd*tr*.03,0.))/2.4+vec2(.31,.17);
  vec4 mc=floor(vec4(mu,mu-vec2(.5,.8660254))/vec2(1.,1.7320508).xyxy)+.5;
  vec2 ma=mu-mc.xy*vec2(1.,1.7320508),mb=mu-(mc.zw+.5)*vec2(1.,1.7320508);
  vec2 mq=mix(mb,ma,step(dot(ma,ma),dot(mb,mb)));
  vec2 mid=floor((mu-mq)*2.+.5);mq=rot(-.42)*mq/.44*vec2(gd,1.);
  return vec3(mq,h21(mid));
}
#if HD>=1
vec3 umiPic(vec2 p0){
#else
void realm(){
  vec2 p0=scr();
#endif
  // the wipe is a rainbow ring that rolls down the funnel: outside it the new formation, inside it the old one
  float r0=length(p0),pa0=umiAt(p0.y,p0.x);
  float fr=exp(mix(.3,-6.2,clamp((uP3.x+1.45)/2.9,0.,1.)))*(1.+.05*sin(6.*pa0+uP1.y*2.));
  float eW=r0-fr;
  vec4 C=mix(uP4,uP5,step(0.,eW));
  float ev=floor(uP4.z),evp=fract(uP4.z),evb=evp*16.,fam=floor(C.x),twl=fract(C.x),vs=C.y,csN=floor(uP4.w/4.),ramp=uP4.w-4.*csN;
  float tr=uP1.x,tb=uP5.z,kick=uP1.z,lmA=floor(uP1.w/256.)*.0101,hw0=uP1.w-256.*floor(uP1.w/256.),htA=floor(hw0*.5)*.01,bsS=hw0-2.*floor(hw0*.5),mt=uP1.y;
  float bld=floor(uP3.y/128.)*.0101,brk=(uP3.y-128.*floor(uP3.y/128.))*.0101,kw1=floor(uP3.z)*.001,kw2=fract(uP3.z);
  float aiA=floor(uP3.w*.5)*.01,dfl=uP3.w-2.*floor(uP3.w*.5);
  float fRng=step(abs(fam-1.),.5),fMae=step(abs(fam-2.),.5),fBlo=step(abs(fam-3.),.5);
  // the flat sea outside the rim: rings bring the schools, bloom the rise, the others the reef
  float fSch=fRng,fRise=fBlo;
  float eT=step(abs(ev-2.),.5);
  // camera: zoom is a move in one world. Zoomed out the whole whirlpool and the sea round it show; zooming in past the
  // home framing the view also drifts off the eye onto the funnel wall, so the creatures there grow to full size
  float zm=uZoom*(1.+.045*bld);
  float cz=smoothstep(.75,2.5,uZoom),cA=uTime*.031+uSeed.x*TAU;
  vec2 p=p0/zm+vec2(cos(cA),sin(cA))*.34*cz*cz;float px=1./(uRes.y*zm);
  float pa=umiAt(p.y,p.x),rr=length(p);
  const float R0=2.45;
  float inV=step(rr,R0),lnr=log(max(rr,1e-5));
  float c0=mix(.048,.06,fract(vs*7.31)),gr=mix(1.45,1.57,fract(vs*3.17));
  float rate=1.-.4*step(.72,fract(vs*2.71)),gd=step(.5,fract(vs*4.1))*2.-1.;
  // the whirlpool's formation: arm count, how tightly the arms wind, the lattice shear, which way the swarm flows
  float Nb=mix(10.5,13.,fract(vs*5.13)),grV=mix(1.42,1.5,fract(vs*3.71));
  float shr=mix(mix(.12,.25,fMae),.04,fBlo)*(1.-fRng)*(.8+.4*fract(vs*2.9));
  float mA=mix(mix(2.+floor(fract(vs*7.7)*3.),5.+floor(fract(vs*7.7)*3.),fMae),5.+floor(fract(vs*6.1)*2.),fBlo)*(1.-fRng);
  float twA=mix(gd*mix(mix(.42,.85,fMae),.34,fBlo),1.15,fRng)*(1.+.3*lmA);   // the chords wind the arms tighter
  float dsg=1.-2.*fBlo;
  // swim clock: a stroke per beat (eased with overshoot) plus the build's extra distance
  float sw=floor(tb)+umiBack(fract(tb))+tr-tb,fl0=sin(PI*min(fract(tb)/.5,1.));fl0*=fl0;
  // the kick waves warp the funnel as they pass
  float kwP=umiKw(lnr,kw1)+umiKw(lnr,kw2);
  float a1=pa/TAU,lr=(lnr-.07*kwP+.14*kick)/TAU;   // the kick also pulls the whole funnel in a notch
  // the arms ride one shared flow (the middle layer's), so all depths line up into the same arms; each layer's
  // creatures drift through them at their own rate, swelling as they enter an arm and shrinking as they leave
  float aRT=gd*sw*rate*.028*(1.+.6*fMae),aDT=dsg*sw*.017*(1.+.4*fMae);
  // cast weights per family: thresholds on a hash give fish / octopus / puffer / star / bubble
  vec4 T=vec4(.5,.62,.76,.88)*(1.-fSch-fRise)+vec4(1.01,1.02,1.03,1.04)*fSch+vec4(.18,.46,.7,.74)*fRise;
  T=mix(T,vec4(.34,.52,.7,.93),inV);
  float eyeR=0.;
  float tRw=0.,tAm=1.,tHl=0.,tL=-9.,tTy=0.,tRs=1.,tWag=0.,tFl=0.,tPh=0.,tPf=0.,tSa=0.,ink=0.,sh=0.,tdl=0.,tAc=0.,tKb=0.;
  vec2 tq=vec2(0.),tcw=vec2(0.);vec4 th=vec4(0.);
#if HD>=1
  for(int i=umZ;i<7+UM_X;i++){
    float L=float(i-umZ)-1.-float(UM_X),cl=c0*pow(gr,L),dirL=fract(L*.5)*4.-1.;
#else
  for(int i=0;i<7;i++){
    float L=float(i)-1.,cl=c0*pow(gr,L),dirL=fract(L*.5)*4.-1.;
#endif
    float hopL=dirL*(.1+.3*clamp(L/5.,0.,1.))*kick;
    float fLane=fSch*step(.5,L),flip=dirL,J=cl,armM=1.,aci=0.,kb=0.,av=1.,th0=0.,hl=0.,am=1.;
    vec2 u,v,id,mv=vec2(1.,0.);
    if(inV>.5){
      // the whirlpool: a log-polar spiral lattice per layer (N creatures round a ring, S = the spiral shear); each layer
      // turns and drains at its own rate. Arms are carried by the cells, so the creatures ride their arm down
      float N=floor(Nb*pow(grV,5.-L)+.5),S=floor(N*shr+.5)*gd,Sy=S*1.7320508,s2=N*N+Sy*Sy;
      float rotT=fract(gd*sw*rate*(.018+.005*(5.-L))*(1.+.6*fMae)),drT=dsg*sw*(.013+.0016*(5.-L))*(1.+.4*fMae);
      vec2 w=vec2(a1+rotT+L*.137,lr+drT+L*.071);
      u=vec2(N*w.x-Sy*w.y,Sy*w.x+N*w.y);
      vec2 cc;
      if(fRng*step(.5,L)>.5){
        // rings: lanes round the funnel, each swimming its own way, one stroke per beat
        float lh=.84,j=floor(u.y/lh+.5),dj=fract(j*.5)*4.-1.,xs=dj*sw*.2*rate*(.7+.3*fract(j*.618));
        float xx=u.x+xs,cx=floor(xx+.5);
        v=vec2(xx-cx,u.y-j*lh);cc=vec2(cx-xs,j*lh);id=vec2(cx-N*floor(cx/N),j);mv.x=dj;
      }else{
        vec4 hc=floor(vec4(u,u-vec2(.5,.8660254))/vec2(1.,1.7320508).xyxy)+.5;
        vec2 a=u-hc.xy*vec2(1.,1.7320508),b=u-(hc.zw+.5)*vec2(1.,1.7320508);
        v=mix(b,a,step(dot(a,a),dot(b,b)));cc=u-v;
        id=floor(vec2(cc.x*2.,cc.y/.8660254)+.5);id-=floor(id.x/(2.*N))*vec2(2.*N,2.*S);mv.x=gd;
      }
      vec2 wc=vec2(N*cc.x+Sy*cc.y,-Sy*cc.x+N*cc.y)/s2;
      float aC=(wc.x-rotT-L*.137)*TAU,lnc=(wc.y-drT-L*.071)*TAU;
      // arms: whole creatures swell in and shrink out (never pop); bass fattens the arms; deeper layers lag a little
      float aph=mA*(aC/TAU+aRT)+twA*(lnc/TAU+aDT)*TAU+.04*L;av=.5+.5*cos(TAU*aph);th0=.56-.2*fRng-.26*bsS-.14*kick+fBlo*.24*sin((lnc/TAU+aDT)*TAU*2.4);
      // halo rings: every so often a ring of creatures lights up and rides the flow down into the eye, forever
      hl=pow(.5+.5*cos((lnc+aDT*TAU)*3.9),10.);
      aci=floor(aph+.5);aci-=max(mA,1.)*floor(aci/max(mA,1.));
      kb=umiKw(lnc,kw1)+umiKw(lnc,kw2);
      J=rr*TAU/sqrt(s2);
      // from the lattice's own frame to the screen's (mirror, then the local angle of the spiral at the cell)
      v=rot(aC+umiAt(Sy,N)+1.5707963)*vec2(v.x,-v.y);
      mv=-mv.x*vec2(-sin(aC),cos(aC))-dsg*.75*vec2(cos(aC),sin(aC));
    }else if(fLane>.5){
      // lanes: every lane swims its own way (alternating) at its own speed, one stroke per beat
      float lh=.64,yy=p.y/cl+L*.37-hopL,j=floor(yy/lh+.5),dj=fract(j*.5)*4.-1.;
      float xx=p.x/cl-dj*sw*(.7+.3*fract(j*.618))*rate+j*.37,cx=floor(xx+.5);
      v=vec2(xx-cx,yy-j*lh);id=vec2(cx,j);flip=dj;u=vec2(0.);
    }else{
      vec2 dv=mix(vec2(dirL*(.3+.05*L),0.),vec2(.06*dirL,-(.28+.07*L)),fRise);
      u=p/cl-dv*sw*rate+vec2(L*3.7,L*1.9);
      u.y-=hopL;
      vec4 hc=floor(vec4(u,u-vec2(.5,.8660254))/vec2(1.,1.7320508).xyxy)+.5;
      vec2 a=u-hc.xy*vec2(1.,1.7320508),b=u-(hc.zw+.5)*vec2(1.,1.7320508);
      v=mix(b,a,step(dot(a,a),dot(b,b)));vec2 cc=u-v;
      id=floor(vec2(cc.x*2.,cc.y/.8660254)+.5);
    }
    id-=256.*floor(id/256.);
    vec4 h=umiH(id,L+floor(vs*50.));
    h=mix(h,vec4(fract(id.y*.618+L*.31),fract(id.y*.377+L*.53)*.9,.6+.4*fract(id.y*.71),h.w),fLane*(1.-inV)*vec4(1.,step(.15,h.y),1.,0.));
    float ty=dot(step(T,h.yyyy),vec4(1.));
    float guestPick=fract(h.z*73.37+h.w*11.9);
    if(ty<1.5&&guestPick>.72)ty=guestPick>.86?6.:7.;
    // the little squid: most of the whirlpool, a few in the open sea
    if(ty<4.5&&fract(h.w*31.7+h.y*7.3)<mix(.1,.8,inV))ty=5.;
    float sq=step(abs(ty-5.),.5),fish=step(ty,.5);
    float Rl=(.41+.052*fish)*(.62+.38*h.z)*mix(mix(1.,.91,fLane),.95-.22*step(4.5,L)-.08*step(3.5,L),inV);
    if(inV>.5){
      // arms are schools, not stencils: each creature has its own edge, so the arm sides are feathered. The deep layers
      // are the funnel wall itself and fill the whole funnel; the arms gather in the middle and front layers
      armM=smoothstep(th0-.14,th0+.2,av+(h.w-.5)*.3);
      am=armM;
      armM=mix(1.,armM,smoothstep(.5,2.5,L)*(1.-.12*step(3.5,L)));
    }
    // the wall between the arms stands in formation: no jitter, one size, so its rows along the spiral show
    float wq=inV*(1.-am);
    Rl=mix(Rl,(.41+.052*fish)*.86*.9,wq);
    Rl*=armM*(1.+.85*kb+.25*hl);
    vec2 cw=p-v*J;
    if(inV>.5){
      // squid swim tip first along the flow; the others stay near upright, lean into it and face the way they swim
      float fl2=mv.x<0.?-1.:1.,lean=clamp(umiAt(mv.y,abs(mv.x)),-.55,.55);
      v=rot(mix(-fl2*lean,1.5707963-umiAt(mv.y,mv.x),sq))*v;flip=mix(fl2,1.,sq);
    }
    v-=(.5-Rl)*1.1*(h.zw-.5)*(1.-fLane)*(1.-wq);
    v.y+=fLane*(.048*sin(TAU*(tb*.22+h.x))+.086*(h.w-.5));
    v.x+=(1.-fLane)*.057*sin(mt*.43+h.z*TAU+L*.67)*(1.-wq);
    Rl*=(1.+.06*kick*clamp(L/5.,0.,1.)+.16*bsS*(1.-clamp(L/5.,0.,1.))+.2*lmA*clamp(1.-abs(L-3.)/1.6,0.,1.))*(1.+.2*uHit+.12*uHit*step(3.5,ty)*step(ty,5.5));
    Rl=max(Rl,1e-3);
    float Rs=Rl*J,Rp=Rs/px;
    float dl=length(cw)*.5;
    // turnaround event: the creatures flip round like cards in a wave from the centre, and flip back
    float ta=eT*(clamp(evb*.7-dl*2.,0.,1.)-clamp(evb*.7-8.-dl*2.,0.,1.));
    float fx=cos(PI*smoothstep(0.,1.,ta));fx=sign(fx)*max(abs(fx),.08);
    float spin=dirL*TAU*smoothstep(0.,1.,1.-dfl); spin+=.13*sin(PI*tb+h.x*3.)*(.4+.6*kick);
    // snare: a share of the swarm twirls once round
    // snare: the whole swarm twirls once round, in a wave that runs out from the eye
    float twr=clamp(length(cw)*zm/.9,0.,1.);
    spin+=TAU*smoothstep(0.,1.,clamp((twl-.35*twr)/.62,0.,1.))*dirL;
    vec2 qv=rot(spin)*(v/Rl)*vec2(flip/fx,1.);
    float wag=.3*sin(TAU*(tb*2.*rate+h.z))+.12*sin(mt*3.+h.w*6.);
    float fl=fl0*(.6+.4*h.w)+.15*sin(mt*2.+h.x*6.)+.6*kb;
    float ph=mt*2.5+h.z*6.,pf=clamp(kick*(.6+.6*h.w)+.6*kb,0.,1.);
    float sa=dirL*(floor(tb*rate)+umiBack(fract(tb*rate)))*TAU/5.+h.z*TAU;
    umAW=min(.9*px/Rs,.14);
    float d=umiSil(qv,ty,wag,fl,ph,pf,sa)*Rs*min(abs(fx),1.);
    // density per layer; the back carpet never thins out: below a few pixels its characters swell into a mosaic
#if HD>=1
    float f0=step(float(i-umZ),.5);
#else
    float f0=step(float(i),.5);
#endif
    float dens=max(mix(mix(.93,.48,clamp(L/5.,0.,1.)),.79,fLane),max(f0,inV*(1.-smoothstep(.5,1.5,L))));
    float pres=step(h.x,dens)*max(step(1.5,Rp),f0);d-=f0*(1.-smoothstep(1.5,4.,Rp))*Rs*1.5*armM;
    d=mix(1e3,d,step(.5,pres));
    float w=min(max(.04*Rs,1.05*px),.3*Rs);
    if(d<0.){tL=L;tq=qv;tTy=ty;tRs=Rs;th=h;tdl=dl;tcw=cw;tWag=wag;tFl=fl;tPh=ph;tPf=pf;tSa=sa;tAc=aci;tKb=kb;tAm=am;tRw=id.y;tHl=hl*(1.-smoothstep(.06,.4,length(cw)*zm));ink=(1.-umiA(d+w,.7*px))*smoothstep(2.,6.,Rp);sh=0.;}
    else{ink=max(ink,clamp(.5-d/px,0.,1.)*smoothstep(2.,6.,Rp));sh=max(sh,umiA(d-.16*Rs,px)*smoothstep(6.,14.,Rp));}
  }
  // ---- colour the top shape once
  vec3 col;
#if HD>=1
  float gnd=step(tL,-8.5);
#else
  float gnd=step(tL,-5.);
#endif
  vec4 h=th,h2=fract(h.yzwx*13.17+h.x*3.1);
  float cs=csN+step(tdl*1.2+.02,ramp),snc=exp(-pow((ramp-tdl*1.2-.02)*5.,2.))*step(.01,ramp);   // snc: the snare's colour wave crest
  vec2 mpos=mix(tcw,p,gnd);
  // macro structure outside the whirlpool: schools of giant smiling fish are painted by recolouring the small
  // characters whose centres fall inside them, and the ground between them
  vec4 ov=vec4(0.);
  if(inV<.5){
    vec3 G0=umiGq(mpos,gd,tr);vec2 mq=G0.xy;float gh=G0.z,gwag=.25*sin(mt*2.2+gh*6.);
    float inB=step(length((mq-vec2(.15,0.))/vec2(.64,.46)),1.);
    vec2 gt=mq+vec2(-.05+.42,0.);gt.y-=gwag*gt.x;
    float ins=step(abs(gt.y),.07-gt.x*1.05)*step(-.52,gt.x)*step(gt.x,.1)*step((-gt.x-.36)*1.3,abs(gt.y))*(1.-inB);
    float inF=max(max(inB,ins),step(length((rot(.45)*(mq-vec2(.01,.4)))/vec2(.3,.13)),1.));
    vec3 fc=umiC(floor(gh*6.)+cs);
    fc=mix(fc,vec3(1.9,1.8,1.6),step(abs(abs(mq.x+.02)-.3),.07)*step(abs(mq.y),.5));
    fc=mix(fc,fc.brg,max(ins,step(.36,mq.y)*step(abs(mq.x+.04),.32)));
    float mw=step(gh,mix(.95,.6,smoothstep(.45,1.2,uZoom)));
    ov=vec4(fc,inF*mw*mix(.75,1.,smoothstep(.65,.3,uZoom)));
  }
  // the whirlpool's arms at this pixel (the back layer's flow), faded to their mean where they wind finer than a pixel
  float gA=.5;
  if(inV>.5){
    float aph=mA*(a1+aRT)+twA*(lr+aDT)*TAU-.04;
    float apx=px/max(rr,1e-5)*(mA+abs(twA)*TAU);
    gA=mix(.5,.5+.5*cos(TAU*aph),smoothstep(.35,.08,apx));
  }
  if(gnd>.5){
    // the ground: seigaiha, overlapping fans of concentric wave rings; every ring ripples outward one band per beat.
    // In the whirlpool the fans are laid round the funnel and flow down it with the swarm, in deep water between the arms
    vec2 g=p*sqrt(max(zm,.05))/.13+vec2(tr*.05*gd,0.);float gpx=px*sqrt(max(zm,.05))/.13;
    if(inV>.5){g=vec2(a1*54.+gd*sw*.12,lnr*54./TAU+dsg*sw*.2);gpx=px/max(rr,1e-5)*54./TAU;}
    float gR=9.;vec2 gid=vec2(0.);
    for(int k=0;k<5;k++){float j=floor((g.y+1.)*2.)-float(k),xo=fract(j*.5)*2.;
      float cx=floor((g.x-xo)*.5+.5)*2.+xo,dd=length(g-vec2(cx,j*.5)),ins=step(dd,1.);gR=mix(gR,dd,ins);gid=mix(gid,vec2(cx,j),ins);}
    float x=gR*4.-tb*.5,bi=floor(x);
    col=umiC(bi+gid.y*.5+gid.x*.25+cs)*(.52+.3*uB1.x+.25*uO1.x*step(abs(bi-floor(-tb*.5)-1.),.5));
    float gk=smoothstep(.35,.12,gpx*4.);
    col=mix(col,col*.25,umiA(.5-abs(fract(x)-.5)-.06,gpx*4.)*gk);
    col=mix(col,UMINK,umiA(1.-gR-.05,gpx)*gk);
#if HD>=1
    {float xf=gR*float(8+4*HD)-tb*.5,lf=abs(fract(xf)-.5);float k2=smoothstep(.2,.07,gpx*float(8+4*HD));
     col=mix(col,umiC(bi+gid.y*.5+2.)*.72,umiA(lf-.13,gpx*float(8+4*HD))*k2*.5);}
#endif
    if(inV>.5){
      // inside the funnel it is creatures all the way down: the little ground that shows is deep funnel colour
      col=mix(UMINK,umiC(cs+2.).bgr*.14,.4+.3*gA);
    }
    col=mix(col,ov.rgb*.6,step(.5,ov.a)*.6*smoothstep(.7,.3,uZoom));
  }else{
    float ci=clamp(tL-1.,0.,3.),c1=step(.5,ci),c2=step(1.5,ci),c3=step(2.5,ci);
    float mo=mix(mix(uP2.x,uP2.y,c1),mix(uP2.z,uP2.w,c3),c2);
    mo=clamp(mo*(.6+.4*h2.x)+.3*bld,0.,1.);
    float tbl=fract(mt*.11+h2.y*7.);
    // blinks: each its own, the whole sea on the bar, and a share of them on the hats
    float bl=max(max(1.-smoothstep(0.,.012,abs(tbl-.5)),uP5.w),smoothstep(.4,.75,uHat)*step(h2.y,.4));
    float on=mix(mix(uO2.w,uO1.y,c1),mix(uO2.y,max(uO2.x,uO1.w),c3),c2);
    float fl=1.+.7*on*(.5+.5*h2.y)+.25*dfl+.3*lmA*clamp(1.-abs(tL-3.)/1.6,0.,1.)+1.1*tKb+1.2*tHl+.7*uB2.z*step(fract(h2.y*3.1),.5)+.9*snc+.12*tAm*inV;
    float pq=px/tRs,lod=smoothstep(8.,17.,tRs/px),w=max(.04,1.3*pq),ik=smoothstep(.13,.07,pq);
    float act=step(tdl*.45,evp)*(1.-step(.55+tdl*.45,evp));
    float eo=mix(-1.,mix(.25,.1,step(2.5,ev)),act*step(.5,ev)*step(ev,3.5)*(1.-eT));
    // the snare twirlers squeeze their eyes shut in a grin while they spin
    eo=mix(eo,.1,step(.04,twl)*step(twl,.96));
    // in the whirlpool every creature in an arm takes on part of its arm's colour, so the arms read as streams
    // in the whirlpool the creatures in an arm wear its colour: the arms are bold streams, the brightest thing in the frame
    vec3 base=mix(mix(mix(umiC(h.x*6.+cs),umiC(tAc*2.+cs),.72*tAm*inV),umiC(cs+3.)*1.25,.55*clamp(tKb,0.,1.)),ov.rgb,min(ov.a,1.))*fl;
    vec3 acc=umiC(h.x*6.+cs+2.+floor(h2.w*3.))*fl,lite=mix(base,vec3(1.6,1.5,1.35)*fl,.45);
    vec2 q=tq,fq=q/.42;float sd=0.,fm=1.,fs=.42,sty=h2.w;
    if(tTy<.5){
      // fish: tail and fin in the accent colour with fan lines, body with stripes, scales or a belly, a big side eye
      float db=umiEl(q-vec2(.1,0.),vec2(.64,.46));
      vec2 t=rot(tWag)*(q+vec2(.42,0.));
      col=mix(acc,acc*.6,umiA(abs(fract(length(t)*7.)-.5)-.32,pq*7.)*lod)*(1.+.4*uB2.x+.25*uB2.y);
      col=mix(col,UMINK,ik*umiA(abs(db)-w*.5,pq));
      vec3 bc=base;
      float sx=abs(fract(q.x*2.3+.25)-.5)-.13-.07*lmA;          // the cream bands fatten with the chords
      bc=mix(bc,vec3(1.8,1.75,1.6)*fl,umiA(sx,pq*2.3)*step(sty,.34)*step(q.x,.45));
      bc=mix(bc,UMINK,umiA(abs(sx)-w*.6,pq*2.3)*step(sty,.34)*step(q.x,.45)*ik);
      float gy=q.y*6.5,row=floor(gy),gx=q.x*6.5+.5*row;
      float sc=abs(length(vec2(fract(gx)-.5,fract(gy)))-.5)/6.5;
      bc=mix(bc,mix(bc,acc,.7),umiA(sc-.012,pq)*step(.34,sty)*step(sty,.67)*step(q.x,.32)*lod);
      bc=mix(bc,lite,umiA(-q.y-.14+.06*q.x,pq)*.7*step(.34,sty));
      bc=mix(bc,vec3(1.7,1.65,1.5)*fl,umiA(length((q-vec2(-.1,.24))/vec2(.2,.07))-1.-.6*uB2.y,pq*5.)*.6*lod);
      // a gill line and a pectoral fin that flaps on the kick
      {float ga=abs(length(q-vec2(.36,.02))-.34)-w*.35;bc=mix(bc,UMINK,umiA(ga,pq)*step(q.x,.1)*step(abs(q.y-.02),.2)*ik*lod);
       vec2 pv=rot(.75+.55*kick)*(q-vec2(.1,-.1));float dpf=length(vec2(pv.x+.12,abs(pv.y)+.11))-.163;
       bc=mix(bc,mix(acc,lite,.35),umiA(dpf,pq)*lod);bc=mix(bc,UMINK,umiA(abs(dpf)-w*.35,pq)*ik*lod);}
      col=mix(col,bc,umiA(db+w*.5,pq));
      fq=(q-vec2(.34,.04))/.36;fs=.36;sd=1.;fm=umiA(db+w,pq);
    }else if(tTy<1.5){
      // octopus: tentacles with cream suckers, a domed head with spots or stripes and a shine
      vec3 o=umiOctoT(q,tFl,tPh);
      float dh=umiEl(q-vec2(0.,.24),vec2(.6,.54));
      col=base*(.8+.36*uB2.x+.2*uB2.y);
      vec2 su=vec2(o.y,fract(o.z*6.)-.5);
      col=mix(col,vec3(1.7,1.55,1.35)*fl,umiA(length(su/vec2(1.,.9))-(.06+.05*htA)*(1.-.5*o.z),pq)*step(.25,o.z)*lod);
      col=mix(col,UMINK,ik*umiA(abs(dh)-w*.5,pq));
      vec3 hc=base;
      vec2 sp=(q-vec2(0.,.24))*5.;vec2 si=floor(sp+.5);
      hc=mix(hc,mix(hc,acc,.75),umiA((length(sp-si)-.22-.1*h21(si+h.zw))/5.,pq)*step(sty,.5)*step(q.y,.62)*lod);
      hc=mix(hc,acc,umiA(abs(fract(q.y*3.5)-.5)-.2,pq*3.5)*step(.5,sty)*step(q.y,.2)*lod);
      hc=mix(hc,vec3(1.8,1.75,1.65)*fl,umiA(length((q-vec2(-.24,.52))/vec2(.13,.08))-1.-.6*uB2.y,pq*7.)*lod);
      col=mix(col,hc,umiA(dh+w*.5,pq));
      fq=(q-vec2(0.,.12))/.4;fs=.4;fm=umiA(dh+w,pq);
    }else if(tTy<2.5){
      // pufferfish: spikes in the accent colour, creamy belly, spots, round face
      float r=length(q),db=r-.6-.08*tPf;
      col=mix(acc,acc*.55,umiA(-q.x-.7,pq))*(1.+.4*uB2.x+.25*uB2.y);
      col=mix(col,UMINK,ik*umiA(abs(db)-w*.5,pq));
      vec3 bc=mix(base,lite,umiA(-q.y-.22+.1*sin(q.x*9.),pq));
      vec2 sp=q*rot(.4)*6.;vec2 si=floor(sp+.5);
      bc=mix(bc,mix(bc,acc,.8),umiA((length(sp-si)-.16-.1*bsS)/6.,pq)*step(-.15,q.y)*lod);
      bc=mix(bc,vec3(1.8,1.75,1.65)*fl,umiA(length((q-vec2(-.25,.3))/vec2(.13,.07))-1.-.6*uB2.y,pq*7.)*lod);
      col=mix(col,bc,umiA(db+w*.5,pq));
      fq=q/.48;fs=.48;fm=umiA(db+w,pq);
    }else if(tTy<3.5){
      // starfish: lighter inner star, bumpy dots
      vec2 sq=rot(tSa)*q;float ks=1.6-.42*lmA,di=umiStar(sq*ks)/ks;   // the inner star swells with the chords, the bumps with the hats
      col=mix(base,lite,umiA(di,pq));
      col=mix(col,UMINK,umiA(abs(di)-w*.35,pq)*ik*.6);
      vec2 dp=sq*7.;vec2 di2=floor(dp+.5);
      col=mix(col,vec3(1.75,1.6,1.4)*fl,umiA((length(dp-di2)-.18-.14*htA)/7.,pq)*step(0.,di)*lod);
      fq=q/.36;fs=.36;
    }else if(tTy<4.5){
      // bubble: a glassy tinted disc with a ring, a curved shine and (sometimes) a tiny face
      float r=length(q);
      col=mix(mix(base,vec3(1.3,1.6,1.9),.35),mix(base,vec3(1.8,1.9,2.),.6),umiA(abs(r-.62)-.06,pq));
      col=mix(col,vec3(2.2,2.2,2.1)*(1.+.8*uO2.z),umiA(max(abs(r-.48)-.05,q.x+q.y-.1),pq)*umiA(-q.y-q.x*.2-.05,pq)*lod);
      col=mix(col,vec3(2.1,2.1,2.),umiA(abs(r-.62+.34*uHit)-.02-.05*uHit,pq)*min(uHit*1.5,1.));   // every snare pops the bubbles (they swell, a white ring runs out)
      fq=q/.32;fs=.32;fm=step(h2.z,.45);
    }else if(tTy<5.5){
      // the little squid: arms in the accent colour with cream suckers, two long arms with clubs; a rounded mantle with
      // spots, stripes or a two-tone tip, fins at the tip, a shine; a few wear a bow, a flower, a party hat; a rare few are gold
      umAW=min(.9*pq,.14);vec3 sa=umiSqA(q,tFl,tPh);vec2 sm=umiSqM(q,tFl);
      float gold=step(.982,fract(h.y*313.7+h.z*71.1)),ax=fract(h.x*91.7+h.w*17.3);
      vec3 mb=mix(base,vec3(1.75,1.15,.25)*fl,gold),ma=mix(acc,vec3(1.95,1.5,.45)*fl,gold);
      col=mix(mb,ma,.4)*(.82+.3*uB2.x);
      col=mix(col,vec3(1.75,1.6,1.4)*fl,umiA(length(vec2(sa.y,(fract(sa.z*9.)-.5)/9.))-.019*(1.+htA),pq)*step(.12,sa.z)*lod*.9);
      col=mix(col,UMINK,ik*umiA(abs(sa.x)-w*.45,pq)*umiA(sa.x-w,pq));
      vec3 fc=mix(ma,lite,.2);
      col=mix(col,fc,umiA(sm.y+w*.5,pq));
      col=mix(col,UMINK,ik*umiA(abs(sm.y)-w*.5,pq)*umiA(sm.y-w,pq));
      col=mix(col,UMINK,ik*umiA(abs(sm.x)-w*.5,pq));
      vec3 mc=mb;
      vec2 sp=q*vec2(6.,5.);vec2 si=floor(sp+.5);
      mc=mix(mc,mix(mc,ma,.8),umiA((length(sp-si)-.17-.12*h21(si+h.zw))/6.,pq)*step(sty,.34)*step(.24,q.y)*lod);
      mc=mix(mc,ma,umiA(abs(fract(q.y*4.5)-.5)-.17,pq*4.5)*step(.34,sty)*step(sty,.67)*step(.26,q.y)*lod);
      mc=mix(mc,ma*1.05,umiA(.4-q.y+.05*sin(q.x*15.),pq)*step(.67,sty));
      mc=mix(mc,lite,umiA(-q.y+.02-.05*q.x,pq)*.55);
      // party hat: the mantle tip turns into a striped cone with a pompom (a crown on the gold ones)
      float hat=step(ax,.07)*(1.-gold);
      mc=mix(mc,mix(umiC(h.x*6.+cs+3.),vec3(1.85,1.8,1.6),step(.5,fract((q.y-q.x*.6)*7.)))*fl,umiA(.48-q.y,pq)*max(hat,0.)*lod);
      mc=mix(mc,vec3(1.9,1.85,1.75)*fl,umiA(length(q-vec2(0.,.62))-.07,pq)*hat*lod);
      float crown=max(abs(q.y-.5+.06*abs(fract(q.x*7.)-.5))-.06,abs(q.x)-.3);
      mc=mix(mc,vec3(2.,1.65,.4),umiA(crown,pq)*gold*lod);
      // a bow or a flower on the side of the mantle
      vec2 bq=q-vec2(.18,.36);vec2 bw=vec2(abs(bq.x),bq.y);
      float bow=min(umiEl(rot(.5)*(bw-vec2(.07,0.)),vec2(.075,.045)),length(bq)-.03);
      mc=mix(mc,umiC(h.x*6.+cs+4.)*1.3*fl,umiA(bow,pq)*step(.07,ax)*step(ax,.16)*lod);
      mc=mix(mc,UMINK,umiA(abs(bow)-w*.3,pq)*step(.07,ax)*step(ax,.16)*lod*ik);
      vec2 fq2=q-vec2(-.17,.42);float pr=length(fq2),pt=.055+.035*cos(5.*umiAt(fq2.y,fq2.x));
      mc=mix(mc,vec3(1.95,1.8,1.7)*fl,umiA(pr-pt,pq)*step(.16,ax)*step(ax,.24)*lod);
      mc=mix(mc,vec3(2.,1.5,.3),umiA(pr-.025,pq)*step(.16,ax)*step(ax,.24)*lod);
      mc=mix(mc,vec3(1.9,1.85,1.7)*fl,umiA(length((q-vec2(-.17,.5))/vec2(.11,.05))-1.,pq*7.)*.7*lod);
      col=mix(col,mc,umiA(sm.x+w*.5,pq));
      fq=(q-vec2(0.,.1))/.3;fs=.3;fm=umiA(sm.x+w,pq);
    }else{
      if(tTy<6.5){
        float shell=umiEl(q+vec2(.055,0.),vec2(.535,.39));
        col=mix(lite*.78,acc*.66+.10,umiA(q.x-.36,pq));
        vec2 tile=(q+vec2(.055,0.))*vec2(5.8,7.1);
        tile.x+=.5*floor(tile.y);
        vec2 uv=abs(fract(tile)-.5);
        float seam=abs(max(uv.x*.87+uv.y*.5,uv.y)-.36);
        vec3 enamel=mix(base*.64,acc,.24+.22*smoothstep(-.30,.31,q.y));
        enamel=mix(enamel,lite*.80,umiA(seam-.052,pq*6.)*lod);
        col=mix(col,enamel,umiA(shell,pq));
        col=mix(col,UMINK,umiA(abs(shell)-.019,pq)*lod);
        fq=(q-vec2(.53,.01))/.21;fs=.21;sd=1.;fm=umiA(umiEl(q-vec2(.49,0.),vec2(.21,.18)),pq);
      }else{
        float wing=abs(q.y);
        vec3 upper=mix(base*.54,base*1.11,smoothstep(-.5,.4,q.x));
        float band=abs(wing-(.21+.09*sin(q.x*5.)+.04*tWag));
        col=mix(upper,lite*.92,umiA(band-.038,pq)*lod);
        col=mix(col,acc,umiA(abs(wing-.55+.20*q.x)-.054,pq));
        fq=(q-vec2(.16,0.))/.34;fs=.34;fm=umiA(length(q-vec2(.16,0.))-.31,pq);
      }
    }
    // zoom-in ornament: a fine print that only resolves on big characters; each wears one of four prints
    float cloth=clamp(log2(max(uDetail,.5))+.8,0.,4.);
    float mz=smoothstep(19.,46.,tRs/px)*(.18+.20*cloth),pk=floor(h2.z*4.);
    if(mz>.002){
      float fsh=step(tTy,.5),prn=umiPrint(q,pk,15.);
      if(pk<.5)prn=mix(length(fract(q*vec2(13.,11.)+vec2(.5*floor(q.y*11.),0.))-.5)/13.-.011,prn,fsh);
      col=mix(col,mix(col*1.35+acc*.18,col*.55+acc*.3,fsh),umiA(prn,pq)*mz*.8);
    }
#if HD>=1
    { // print work on every body, from a size where it resolves: a screentone in the accent colour on the shadow side, a finer scale or seed net
      float Rpx=tRs/px;
      float st=smoothstep(10.,22.,Rpx);
      if(st>.002){
        float dq=18.+float(HD)*5.;vec2 tg=rot(.6)*q*dq;vec2 ti=floor(tg+.5);float shade=clamp(.5-q.y*.9-q.x*.25,0.,1.);
        float td=(length(tg-ti)-.46*sqrt(shade))/dq;
        vec3 dc=col*col/max(max(col.r,max(col.g,col.b)),.05);col=mix(col,dc*.8,umiA(td,pq)*.6*st*step(.12,shade));
      }
      float ng=smoothstep(24.,48.,Rpx);
      if(ng>.002){
        float gn=26.+float(HD)*8.,scl=umiPrint(q,mod(pk+1.,4.),gn)-.002;
        vec3 dn=col*col/max(max(col.r,max(col.g,col.b)),.05);col=mix(col,mix(dn*.7,acc*.8,.25),umiA(scl,pq)*ng*.5*step(tTy,2.5));
      }
#if HD>=3
      float mg=smoothstep(40.,80.,Rpx);
      if(mg>.002){float gm=60.+float(HD)*14.;vec2 g=q*gm,gi=floor(g+.5);float dd=(length(g-gi)-.2)/gm;col=mix(col,mix(col,base*1.25,.6),umiA(dd,pq)*mg*.45*step(.5,mod(gi.x+gi.y,2.)));}
#endif
    }
#endif
    col=mix(col,umiFace(col,fq,pq/fs,max(mo,step(0.,eo)*step(eo,.2)*(.3+.6*max(uP2.w,kick))),bl,brk,h,lod,eo,sd),fm);
    // tiny squid (a few pixels across) still show their two eyes, so the smallest ones read as squid, not dots
    col=mix(col,UMINK,umiA(length(vec2(abs(q.x)-.13,q.y-.05))-max(.075,.5*pq),pq)*(1.-lod)*smoothstep(2.,3.5,tRs/px)*step(abs(tTy-5.),.5)*fm);
    // creatures smaller than a few pixels take a broad colour instead of shimmering, keeping their own light: in the
    // whirlpool the colour of their arm (so the arms run on as colour down to the eye), outside the rainbow currents
    {float lum=clamp(dot(col,vec3(.3,.5,.2))/max(dot(base,vec3(.3,.5,.2)),.05),.55,1.3);
     float czO=max((1.-smoothstep(2.5,7.,tRs/px))*smoothstep(.75,.35,uZoom),(1.-smoothstep(3.,12.,tRs/px))*smoothstep(.5,.2,uZoom));
     vec2 cm=mpos*.42;float cu=cm.y+.6*sin(cm.x*.8+.3*sin(cm.y*1.3)+mt*.15)-tb*.0625;
     vec3 wc2=mix(umiC(cs+2.),umiC(cs+4.),mod(tRw,2.)).bgr;   // the wall's two cool row colours
     vec3 cc=mix(umiC(floor(cu)+cs),mix(wc2*.5,umiC(tAc*2.+cs),tAm),inV)*lum;
     col=mix(col,cc,mix(czO*.85,(1.-smoothstep(1.2,3.,tRs/px))*.8,inV));}
    // the halo rings stay lit even where the creatures are only a few pixels, so the eye keeps a ring running down into it
    col*=1.+1.4*tHl;
    // a sub-pixel carpet melts into the giant fishes' colours instead of shimmering
    col=mix(col,mix(col,ov.rgb*.8,min(ov.a,1.)),(1.-smoothstep(2.,5.,tRs/px))*step(tL,.5));
    // zoomed out the whole character takes the giant's colour, keeping its own light and ink
    col=mix(col,ov.rgb*clamp(dot(col,vec3(.3,.5,.2))/max(dot(base,vec3(.3,.5,.2)),.05),.45,1.35),min(ov.a,1.)*smoothstep(.75,.3,uZoom)*.85);
    float depth=clamp((tL+1.)/6.,0.,1.);
    vec3 waterInk=mix(vec3(.016,.047,.086),umiC(cs+2.)*.16,.36);
    // the funnel wall between the arms: a calmer layer in formation, its rows in two cool colours at under half the
    // arms' light, so the arms stand out bold and the rows show the funnel's shape going down
    float wl=inV*(1.-tAm);
    vec3 wcol=mix(umiC(cs+2.),umiC(cs+4.),mod(tRw,2.)).bgr*clamp(dot(col,vec3(.3,.5,.2))/max(dot(base,vec3(.3,.5,.2)),.05),.6,1.2);
    // the hats twinkle alternate rows of the wall, half a beat apart, like lights in formation
    col=mix(col,wcol,wl*.65)*mix(1.,.45+.35*uHat*step(.5,mod(tRw+floor(tb*2.),2.)),wl);
    // the arms keep flat, saturated pop colour (no pastel wash)
    col=max(mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,1.+.3*tAm*inV),0.);
    col=mix(waterInk,col,mix(.39+.61*depth,1.,.7*inV));
  }
  col*=1.-.2*sh;
  // back-layer ink is a deep tint of the character colour (crisp but never a black net); front ink stays black
  col=mix(col,mix(col*.5,UMINK,max(gnd,smoothstep(14.,34.,tRs/px))),ink);
  // the whirlpool's rim: a rainbow band with an ink line each side and a crest of foam scallops round the outside
  {float dW=rr-R0,wx=(dW+.12)/.024,wpx=px/.024;
   vec3 rc=umiC(floor(wx)+cs);
   col=mix(col,rc*1.3,umiA(abs(wx-2.5)-2.5,wpx));
   col=mix(col,UMINK,umiA(abs(fract(wx+.5)-.5)-.06,wpx)*step(abs(wx-2.5),3.));
   vec2 fo=vec2(dW-.035,(fract(pa/TAU*150.+gd*sw*.02)-.5)*TAU*R0/150.);float dfo=length(fo)-.034;
   col=mix(col,UMINK,umiA(dfo-.008,px));
   col=mix(col,vec3(2.1,2.15,2.2),umiA(dfo,px));}
  // ---- giant fish, pulled back: everything inside a giant's ink line keeps its own character and light but takes the
  // giant's colours; cream bands, a contrasting tail and fin, a keyline, a big eye that blinks with the sea and a mouth that sings the lead
  {float zo2=smoothstep(.72,.45,uZoom)*(1.-inV);
   if(zo2>.01){
     vec3 G=umiGq(p,gd,tr);vec2 mq=G.xy;float gh=G.z,gA2=zo2*step(gh,mix(.95,.6,smoothstep(.45,1.2,uZoom)));
     float dG=umiFish(mq-vec2(.05,0.),.25*sin(mt*2.2+gh*6.))*1.056;
     if(gA2>.01&&dG<.1){
       float ol=max(.014,1.7*px),stk=max(.011,1.4*px),lum=clamp(dot(col,vec3(.3,.5,.2))/.42,.1,1.35),U=1.056;
       vec3 fc=umiC(floor(gh*6.)+cs);fc=mix(fc,umiC(floor(gh*6.)+cs+1.+floor(th.y*2.)),step(.6,th.x)*.7);
       float dB=umiEl(mq-vec2(.15,0.),vec2(.64,.46))*U,bd=(abs(abs(mq.x+.02)-.3)-.07)*U;
       vec3 bc=mix(fc.brg,mix(fc,vec3(1.9,1.8,1.6),umiA(bd,px)),umiA(dB,px));
       col=mix(col,vec3(1.9,1.85,1.7),umiA(abs(dG-ol-stk*.5)-stk*.5,px)*gA2);
       col=mix(col,bc*lum*(1.+.2*kick),umiA(dG,px)*gA2*.5);
#if HD>=1
       col=mix(col,col*.62,umiA(umiPrint(mq,0.,9.)*U,px)*umiA(dB+.03,px)*step(mq.x,.2)*gA2*.55);
#endif
       col=mix(col,UMINK,max(umiA(abs(dG+ol*.5)-ol*.5,px),max(umiA(abs(dB)-ol*.35,px),umiA(abs(bd)-ol*.3,px)*umiA(dB,px))*umiA(dG,px))*gA2);
       vec2 ef=(mq-vec2(.4,.1))/.15;float eu=.15*U,blk=1.-uP5.w*.92,mo=uP2.w;
       float dE=(length(ef/vec2(1.25,1.25*blk+.05))-1.)*1.25*eu,dP=(length((ef-vec2(.2,0.))/vec2(.66,.86*blk+.03))-1.)*.66*eu;
       col=mix(col,vec3(1.95,1.9,1.8),umiA(dE,px)*gA2);col=mix(col,UMINK,max(umiA(abs(dE)-ol*.5,px),umiA(dP,px))*gA2);
       col=mix(col,vec3(2.1),max(umiA((length(ef-vec2(.42,.36))-.24)*eu,px),umiA((length(ef-vec2(-.02,-.34))-.11)*eu,px))*step(.3,blk)*gA2);
       col=mix(col,mix(col,vec3(1.9,.35,.5),.65),umiA((length((mq-vec2(.36,-.2))/vec2(.1,.06))-1.)*.06*U,px)*gA2);
       float dM=umiEl(mq-vec2(.68,-.13),vec2(.05+.02*mo,.02+.1*mo))*U;
       col=mix(col,vec3(1.5,.05,.14),umiA(dM,px)*gA2);col=mix(col,UMINK,umiA(abs(dM)-ol*.35,px)*gA2);
     }
   }}
  // ---- air / hats: sunlight caustics, a rippling web of light over the whole sea; brightness = air level and hat
  // activity (light only: it lifts the colour underneath, its strongest channel most, so hue and saturation stay)
  {float ca=clamp(aiA*1.5,0.,1.);
   if(ca>.01){vec2 cq=p0*mix(4.,7.,smoothstep(1.,.3,uZoom))+vec2(.15*mt,.1*mt);
     float cv=sin(cq.x*1.9+1.5*sin(cq.y*1.3+mt*.7))+sin(cq.y*2.1+1.5*sin(cq.x*1.2-mt*.6));
     float cl=clamp(1.-abs(cv)*6.,0.,1.);col+=.9*ca*cl*cl*col*col/max(max(col.r,max(col.g,col.b)),.05);}}
  // ---- hat glints: four-point sparkles pop over the water on the hats / air onsets
  {
    vec2 sg=p0*7.;vec2 si=floor(sg);vec2 sf=sg-si-.5;vec4 sh4=fract(h21(si+floor(tb*2.)*7.13)*vec4(1.,13.7,71.3,313.1));
    sf-=(sh4.xy-.5)*.5;
    float sz=(.1+.14*sh4.z)*clamp(uHat*1.4+.6*uO2.w,0.,1.)*step(.62-.2*htA,sh4.w);
    vec2 aq=abs(sf);float ds=(aq.x*aq.y*30.+max(aq.x,aq.y)-sz*.75)/7.;
    col=mix(col,mix(umiC(floor(sh4.z*6.))*1.5,vec3(1.55,1.5,1.35),clamp(1.-3.*max(aq.x,aq.y)/(sz*.75+1e-3),0.,1.)),umiA(ds,1./uRes.y)*step(.001,sz));
  }
  // ---- formation change: a rainbow ring with a foam crest rolls down the funnel, the new sea behind it
  if(uP3.x<5.){
    // it thins as it shrinks and fades out before the eye, so it never sits there as a small circle
    float kf=clamp(fr/.3,.05,1.),xw=(eW+.11*kf)/(.022*kf),pw=1./(uRes.y*.022*kf),rf=smoothstep(.02,.1,fr);
    col=mix(col,umiC(floor(xw)+cs)*1.5,umiA(abs(xw-2.5)-2.5,pw)*rf);
    col=mix(col,UMINK,umiA(abs(fract(xw+.5)-.5)-.05,pw)*step(abs(xw-2.5),3.)*rf);
    float nf=max(floor(fr*40.)*2.,8.);
    vec2 fo2=vec2(eW-.035,(fract(pa0/TAU*nf+mt*.05)-.5)*TAU*fr/nf);float dfo=length(fo2)-min(.034,.4*TAU*fr/nf);
    col=mix(col,UMINK,umiA(dfo-.008,1./uRes.y)*rf);
    col=mix(col,vec3(2.1,2.15,2.2),umiA(dfo,1./uRes.y)*rf);
  }
  // a touch more chroma so the added light (caustics, chord lift) never pales the sea
  col=mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,1.12);
#if HD>=1
  return max(col,0.);
}
void realm(){
  umZ=min(int(uTime),0);
  vec2 p0=scr();vec3 acc=vec3(0.);
  for(int s=umZ;s<UM_AA;s++){
    float fs=float(s-umZ);
    vec2 j=fs<.5?vec2(0.):(vec2(fract(fs*.7548777),fract(fs*.5698403))-.5);
    acc+=min(umiPic(p0+j/uRes.y),vec3(12.));
  }
  acc/=float(UM_AA);acc=max(mix(vec3(dot(acc,vec3(.2126,.7152,.0722))),acc,1.04),0.)*1.05;
  fragColor=vec4(acc,0.);
}
#else
  fragColor=vec4(max(col,0.),0.);
}
#endif
`;
