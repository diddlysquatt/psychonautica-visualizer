const R_LATTICE = `
// LED 06: flying THROUGH a hyperbolic {p,q,r} honeycomb in the Poincare ball. The camera sits at the ball's
// centre; JS moves the world past it with a Lorentz matrix (renormalised by exact honeycomb symmetries, so the
// flight never ends). Cells are folded back to the central cell with the Coxeter mirrors (3 planes + 1 sphere);
// edges are LED tubes, vertices LED bulbs, faces stained-glass membranes that carry their own nested {Ps,Qs}
// hyperbolic tiling. Cells shrink toward the sphere at infinity: an endless regress in every direction.
vec3 hA,hB,hC,hF,hS,hV,hP1,hP2,hE1,hE2,hCp;float hRho,hRc,hRin;
float sCx,sRr,sInr,sP;vec2 sN,sV;vec4 pkA,pkB;   // v24: sP = sides of the membrane tiles; pkA, pkB = peak-hold of the eight bands
// D3D compile cost: the HLSL compiler expands every call site inline and unrolls constant-trip loops. Loops start
// at LED0, a zero it cannot fold (uTime>=0); the membrane shading uses one expansion.
#define LED0 min(int(uTime),0)

vec3 mtr(vec3 x,vec3 a){float ax=dot(a,x),x2=dot(x,x),a2=dot(a,a);return ((1.+2.*ax+x2)*a+(1.-a2)*x)/(1.+2.*ax+a2*x2);}
void hcon(float p,float q,float r){
  hA=vec3(1,0,0);hC=vec3(0,0,1);
  float cp=cos(PI/p),cq=cos(PI/q);
  hB=vec3(-cp,sqrt(max(1.-cp*cp-cq*cq,1e-5)),-cq);
  hF=normalize(cross(hA,hB));if(dot(hF,hC)>0.)hF=-hF;
  vec3 ve=normalize(cross(hB,hC));if(dot(ve,hA)>0.)ve=-ve;
  vec3 me=normalize(cross(hA,hC));if(dot(me,hB)>0.)me=-me;
  float k=abs(dot(hF,hC)),cr=cos(PI/r);
  float D=cr/sqrt(max(cr*cr-k*k,1e-6));hRho=sqrt(D*D-1.);hS=hF*D;
  float e=dot(ve,hS);hV=ve*(e-sqrt(max(e*e-1.,0.)));
  float h=dot(hS,hC);hCp=hS-h*hC;hRc=sqrt(max(hRho*hRho-h*h,0.));
  hP2=hF*(D-hRho);
  float m=dot(me,hS);vec3 P1=me*(m-sqrt(max(m*m-1.,0.)));hP1=P1;
  hE1=normalize(P1-dot(P1,hF)*hF);hE2=cross(hF,hE1);
  hRin=length(mtr(P1,-hP2));
}
void tcon(float P,float Q){
  float A=PI/P,sA=sin(A),cA=cos(A),cB=cos(PI/Q);
  sRr=sA/sqrt(max(cB*cB-sA*sA,1e-4));sCx=sqrt(sRr*sRr+1.);sN=vec2(-sA,cA);sInr=sCx-sRr;
  float t=sCx*cA-sqrt(max(sCx*sCx*cA*cA-1.,0.));sV=vec2(cA,sA)*t;
}
// v14: warm-started Coxeter fold. Along a ray the honeycomb symmetry that carries a sample into the central
// chamber changes only when the ray crosses a cell wall, so the group element is cached in gG (a Lorentz
// matrix, one per pixel) and each sample is mapped by it first. Usually the mapped point is already inside
// the chamber and the loop exits after one test; the few reflections still needed are composed into gG, so
// the cache stays exact - folding any image of w lands on the same chamber point.
mat4 gG;
vec3 gApply(vec3 w){
  float r2=dot(w,w),o=1.+r2;
  vec3 b=gG[3].xyz,c=vec3(gG[0].w,gG[1].w,gG[2].w);
  return (2.*(mat3(gG)*w)+b*o)/max((1.-r2)+2.*dot(c,w)+gG[3].w*o,1e-9);
}
void gComp(vec4 N,vec4 e){ // gG <- R gG, R = I - 2 N transpose(e) (a plane or the face sphere; N.e = 1)
  gG[0]-=2.*N*dot(e,gG[0]);gG[1]-=2.*N*dot(e,gG[1]);gG[2]-=2.*N*dot(e,gG[2]);gG[3]-=2.*N*dot(e,gG[3]);
}
vec3 hFold(vec3 w,float pxs,float pmax,out float bail){
  float x0d=max(1.-dot(w,w),1e-7);bail=0.;
  vec3 x=gApply(w);
  // LED0 is zero. Ceil preserves the old float break test at fractional detail.
  int foldLim=int(ceil(48.+6.*clamp(uDetail,.5,16.)));
  for(int i=0;i<144;i++){
    if(i>=foldLim)break;
    float done=1.,d;
    // The other three mirrors test the flipped point below. If only X flips,
    // it already satisfies all four tests, so there is no need for another pass.
    if(x.x>0.){x.x=-x.x;gG[0].x=-gG[0].x;gG[1].x=-gG[1].x;gG[2].x=-gG[2].x;gG[3].x=-gG[3].x;}
    d=dot(x,hB);if(d>0.){x-=2.*d*hB;done=0.;gComp(vec4(hB,0.),vec4(hB,0.));}
    if(x.z>0.){x.z=-x.z;done=0.;gG[0].z=-gG[0].z;gG[1].z=-gG[1].z;gG[2].z=-gG[2].z;gG[3].z=-gG[3].z;}
    vec3 v=x-hS;float l2=dot(v,v);
    if(l2<hRho*hRho){x=hS+v*(hRho*hRho/max(l2,1e-18));done=0.;gComp(vec4(hS/hRho,1./hRho),vec4(hS/hRho,-1./hRho));
      if(pxs*(1.-dot(x,x))/x0d>pmax){bail=1.;break;}}
    if(done>.5)break;
  }
  return x;
}
vec2 foldS(vec2 z,float pxs,float pmax,out float par,out float bail){
  float z0d=max(1.-dot(z,z),1e-7);par=0.;bail=0.;
  int patternLim=int(ceil(32.+5.*clamp(uDetail,.5,16.)));
  for(int i=0;i<112;i++){
    if(i>=patternLim)break;
    float done=1.;
    if(z.y<0.){z.y=-z.y;par+=1.;done=0.;}
    float dn=dot(z,sN);
    if(dn>0.){z-=2.*dn*sN;par+=1.;done=0.;}
    vec2 v=z-vec2(sCx,0.);float l2=dot(v,v);
    if(l2<sRr*sRr){z=vec2(sCx,0.)+v*(sRr*sRr/max(l2,1e-18));par+=1001.;done=0.;
      if(pxs*(1.-dot(z,z))/z0d>pmax){bail=1.;break;}}
    if(done>.5)break;
  }
  return z;
}
float gDe,gDv,gDf;
float hMap(vec3 xf,float rE,float rV){
  float h=dot(xf,hC);vec3 xp=xf-h*hC;
  float lr=length(xp-hCp)-hRc;gDe=sqrt(h*h+lr*lr);
  gDv=length(xf-hV);
  gDf=length(xf-hS)-hRho;
  return min(gDe-rE,gDv-rV);
}
// Pull the exact tube or bulb normal back through the cached fold and camera.
// The plane through f with normal m lifts to (m,-dot(m,f)) on the hyperboloid.
// Projecting its gradient back to the ball keeps the thin rim stable at grazing angles.
vec3 railNormal(vec3 x,vec3 f,float bulb){
  vec2 r=f.xy-hCp.xy;
  vec3 m=mix(vec3(r*(1.-hRc/max(length(r),1e-7)),f.z),f-hV,bulb);
  float d=dot(m,f);
  vec4 plane=vec4(m,-d)*gG;
  vec3 n=plane.xyz+x*(plane.w+d);
  return n*inversesqrt(max(dot(n,n),1e-20));
}
#if HD<1
float gMK=1.;
#endif
float eK1,eK2,eK3,bootF;   // v12 set pieces (1 rainbow wave, 2 blackout chase, 3 starfield) and the reboot front, set once in lpInit()
#if HD>=1
// v19 detail tiers (Native and up): more remembered membranes, a nested micro lattice in every tile, far diodes glittering in the foam. LATMF membranes are shaded per ray; each generation of micro tiling is one
// loop pass of the same foldS expansion.
#define LATMF (3+2*HD)
float gFine,gPlate;   // resolved instrument and rail detail, ink laid under the current meter
// supersampled multi-hue detail averages toward grey: the final chroma lift grows with the tier so the higher tiers stay as saturated as High
#define LATCH (1.07+.11*float(HD))   // v20: was .14 and .04: measured on the ladder, Offline overshot High
float gMK=1.;   // the deep membranes keep the micro lattice as a whisper: stacked generations of diodes would turn to confetti
// (v25: the marched mirror bounce of v19 is retired: its reflections broke into ragged glass shards beside the bars, and it cost
// about a third of the frame at Native)
#endif
// v20: an LED globe: diodes on the cube-sphere grid of direction n, K to a face edge; f = pixel footprint in cells.
// x = diode coverage, y = the number of the diode (0..1), z = how well the grid is resolved
vec3 ledGlobe(vec3 n,float K,float f){
  vec3 a=abs(n);float m=max(a.x,max(a.y,a.z));vec3 q=n/m;
  vec2 uv=a.x>=m?q.yz:(a.y>=m?q.zx:q.xy);float fid=(a.x>=m?1.:(a.y>=m?2.:3.))*(dot(n,step(vec3(m),a))>0.?1.:-1.);
  vec2 g=uv*K*.5,gi=floor(g),gf=fract(g)-.5;
  float w=smoothstep(.5,.2,f);
  return vec3(smoothstep(.3+f,.3-f,length(gf))*w,h21(gi+fid*17.3),w);
}
float gDr,gGv=0.,gBig=0.;   // v24 gBig: a near bar's detail is on (its glass reflection steps down)   // v23: groove coverage of the bar rail at this pixel (0 elsewhere)
// v25 regions: the world beyond the front (gFr, hyperbolic depth) is region gSB, the world inside it gSA. Each region (0..3) has its own
// colour set, membrane tiling (gTA / gTB), bar ornament, ring ornament and firing pattern. rgF = the wave of light at the front.
float gFr,gSA,gSB,gTA,gTB,gSt=0.;
float rgW(float dh){return smoothstep(gFr-.6,gFr+.6,dh);}
float rgF(float dh){float q=(dh-gFr)*2.2;return exp(-q*q)*step(-1.4,gFr);}
float shellHue(float dh){return uP3.w+dh*fract(uM2[2].z)*.25+eK1*.5*sin(dh*.9-uTime*1.3)+gDr+mix(gSA,gSB,rgW(dh))*.27;}
// Leave the underlying glass and rails lit while the LEDs power down, then up in depth order.
float bootM(float dh){return .38+.62*clamp((bootF-dh)*.7,0.,1.);}
// v12 LED programs (one per 8 bars, crossfading over a bar): the brightness of a diode at position u (0..1) along its
// column k (strips: depth; faces: angle), id = the diode's own number. lpH returns a hue offset.
float snare,hat;
float lpH;vec3 wa,wb;   // program weights, set once per pixel in realm()
void lpInit(){
  // A little more of the decay, with a soft knee on hard hits. These envelopes
  // already carry the viewer's flash and energy settings.
  snare=2.1*uHit/(1.+1.3*uHit);
  hat=2.8*uHat/(1.+1.8*uHat);
  float ek=floor(uP5.w*.5),ea=fract(uP5.w);eK1=step(abs(ek-1.),.1)*ea;eK2=step(abs(ek-2.),.1)*ea;eK3=step(abs(ek-3.),.1)*ea;bootF=floor(uM2[2].z)/63.*16.;
  float y=uM2[2].y,A=floor(y*.125),B=mod(floor(y),8.),bl=fract(y);
  wa=vec3(equal(vec3(A),vec3(0.,1.,2.)))*(1.-bl)+vec3(equal(vec3(B),vec3(0.,1.,2.)))*bl;
  wb=vec3(equal(vec3(A),vec3(3.,4.,5.)))*(1.-bl)+vec3(equal(vec3(B),vec3(3.,4.,5.)))*bl;
}
float ledProg(float u,float k,float id){
  float lev=spec(clamp(.06+k*.11,0.,1.))*.95;
  float eq=.15+1.6*smoothstep(lev+.05,lev-.05,u);                                   // equaliser columns
  float rp=.1+1.6*pow(.5+.5*cos(k*2.6+u*9.-uTime*2.4),6.)*(.7+.6*uB1.y);             // ripples running outward
  float cc=floor(u*14.-uTime*5.);
  float tx=.22+1.4*step(.42,h11(cc*1.37+floor(k*2.)*7.1))*step(mod(cc,5.),3.5);       // a ticker of characters
  float sk=.08+1.8*pow(.5+.5*sin(uTime*1.6+h11(id)*40.),10.)*(.6+.8*uB2.z);          // slow sparkle
  lpH=wa.y*u*.3+wb.x*fract(u*1.5+k*.15-uTime*.4);                                    // meter gradient / colour chase
  // The fractional quarter below the cell code carries a section accent.
  // A ripple already running resolves into meter columns for the accent.
  float program=dot(wa,vec3(1.,eq,rp))+dot(wb,vec3(1.,tx,sk));
  program=mix(program,mix(rp,eq,wa.z),4.*fract(uP1.x));
  return mix(mix(program,.1+1.6*pow(.5+.5*cos(u*9.-uTime*7.),8.),eK2),sk,eK3);
}
// per-band onset at log-spectrum position x (same axis as spec()): four band pairs (sub+bass, low-mid+mid,
// hi-mid+presence, high+air), each minus the broadband onset (from JS in uM2), so a kick that lifts every band does
// not flash everything: only the band that rises above the rest lights its own diodes. Zero in silence.
float ledOn(float x){return dot(max(1.-abs(x*3.-vec4(0.,1.,2.,3.)),0.),vec4(uM2[0],uM2[1].x));}
// Colour guard for the broad light (membrane glass, halos, foam, tube glass). The palette's warm arc
// red -> orange -> yellow -> chartreuse -> green (where blue is the smallest channel, and where dim glass turns
// olive, khaki, mustard or brown) is replaced by the cool arc travelled backwards: orange -> crimson,
// yellow -> violet, chartreuse -> azure. Red and green are fixed points, so the map is continuous, and
// emerald, teal, cyan, blue, violet, magenta and pink pass unchanged. Diodes, gems and filaments keep the palette
// hue, so a visit on the yellow-green arc holds two clear hues instead of sinking into olive.
#define LATSS (HD>=5?4.:(HD==4?3.:(HD==3?2.:(HD==2?1.5:1.))))
float sq(float x){return x*x;}
// v24: a hue turn about the grey axis (a second and third hue family from any palette, even a one-colour one)
vec3 hueR(vec3 c,float a){float ca=cos(a),sa=sin(a);vec3 k=vec3(.57735);return max(c*ca+cross(k,c)*sa+k*dot(k,c)*(1.-ca),0.);}
vec3 un7(float f){float c=floor((f+.5)/16384.);f-=c*16384.;float b=floor((f+.5)/128.);return vec3(f-b*128.,b,c)/127.;}
// v13: the palette crossfade without its chroma guard (cheap to compile): the orb's sky and faint tints in the march
vec3 palQ(float t){return mix(uPa+uPb*cos(TAU*(uPc*t+uPd+uHue)),uQa+uQb*cos(TAU*(uQc*t+uQd+uHue)),uPalT);}
vec3 lgF(vec3 c){
  float mn=min(c.r,min(c.g,c.b)),ch=max(c.r,c.g)-mn;
  float u=step(c.b,min(c.r,c.g))*step(1e-5,ch)*clamp(.5+.5*(c.g-c.r)/max(ch,1e-5),0.,1.),bw=4.*u*(1.-u);
  c-=mn*(.4+.4*bw); // greyed glass (khaki, brown, dusty pink) loses its grey: deeper, cleaner tone
  // u*(.6+.4u): orange -> crimson, yellow -> violet, chartreuse -> azure (well clear of the lime diodes)
  float a=-TAU*u*(.6+.4*u),ca=cos(a),sa=sin(a);vec3 k=vec3(.57735);
  return max(c*ca+cross(k,c)*sa+k*dot(k,c)*(1.-ca),0.)*(1.+.4*bw); // blue reads darker than the yellow it replaces
}
// stained-glass membrane on a cell face: the face's own hyperbolic plane holds a nested {Ps,Qs} tiling
vec4 facePat(vec3 xf,float pxf,float dh,float rip,out float heart,out vec2 hl,out vec3 fill){
  vec3 y=mtr(xf,-hP2);vec2 u=vec2(dot(y,hE1),dot(y,hE2));
  float pu=pxf*1.6*max(1.-dot(y,y),1e-6)/max(1.-dot(xf,xf),1e-6);
  float ru=length(u)/hRin;
  float kS=.9;
  vec2 v=u/(hRin*kS);float vd=max(1.-dot(v,v),1e-6),pv=pu/(hRin*kS);
  // Outside the disc only the average glass and rim survive. Skip the inversions there.
  float par2=0.,bail2=1.;
  vec2 z2=vec2(0.);
  if(ru<=kS)z2=foldS(v,pv,sInr*.5,par2,bail2);
  float p2l=pv*max(1.-dot(z2,z2),1e-6)/vd/sInr;
  float lod2=(1.-bail2)*smoothstep(.3,.08,p2l);
  float dE2=(length(z2-vec2(sCx,0.))-sRr)/sInr;
  float rc2=length(z2)/sInr;
  float dV2=length(z2-sV)/sInr;
  float vr=length(v);                                   // radius inside the face: centre = bass, rim = treble
  float spr=spec(clamp(.1+vr*.85,0.,1.)),onF=ledOn(clamp(.1+vr*.85,0.,1.)); // LED matrix: centre diodes = bass onsets, rim = treble
  // Carry a small colour change along with the kick, from tile to tile.
  float wave=min(rip,1.);
  float hu=shellHue(dh)+.33+.078*wave;
  vec3 lnc=pal(hu+.5+.053*uMid);
  vec3 c=vec3(0.),avg=palQ(hu+.4)*(.06+.35*spr)*.5;
  float a=.08;fill=avg;heart=0.;hl=vec2(0.);
  if(lod2>0.){
  float f2=mod(par2,2.);
  float wedge=atan(z2.y,max(z2.x,1e-9))/(PI/sP);
  vec3 jc=palQ(hu+.1*f2+rc2*.15);
  // faint faceted glass
  float fac=.25+.75*pow(abs(fract(wedge*.5+.5*f2)-.5)*2.,1.5);
  // the glass itself goes out separately as 'fill' (colour-guarded once, in realm()); bw = its remaining weight
  vec3 base=jc*jc*fac*(.09+.14*uB1.w);float bw=1.;
  a=.04+.05*fac;
  float ln=smoothstep(p2l*1.3*LATSS+.02+.012*wave,0.,dE2);
  // Mids pick out alternate edges of the nested tiles. Keep the glass behind them dark.
  float trace=uMid*(.35+1.85*f2)+hat*(.22+1.1*(1.-f2));
  c=mix(c,lnc*(.16+.6*spr+1.7*rip+.85*uB2.y+5.2*snare+trace)*(1.+1.5*eK2),ln*lod2*.7);bw*=1.-ln*lod2*.7;a=mix(a,.2,ln*lod2);
  // LED matrix: a diode at every sub-vertex, a jewel at every sub-tile heart; brightness plays the spectrum
  float dr=(.06+.03*spr)*(1.+.9*eK3);
  float led=smoothstep(dr+p2l*1.2*LATSS,dr*.5,dV2)+exp(-dV2*dV2*80.)*.2;
  float tw=step(.55,h11(par2*1.7+floor(dh*4.)+floor(uTime*2.)*.37));
  float fpm=ledProg(v.y*.5+.5,v.x*4.+4.,par2+floor(dh*4.)*13.);   // the face is an LED panel: columns across, rows up
  vec3 lc=mix(pal(hu+.6+vr*.4+lpH),vec3(1),.1+.3*spr);
  float phosphor=clamp(v.y*.5+.5,0.,1.);
  float headroom=1.-smoothstep(.07,.28,abs(phosphor-clamp(spr*.94,0.,1.)));
  lc=mix(lc,lnc*(.94+.24*onF),headroom*.46);
  // Separate coloured phosphors share a diode's glass envelope.
  float triad=cos(TAU*(v.x*12.+.5*floor(v.y*5.)));
  lc=mix(lc,mix(lc.gbr,lc,triad*.5+.5),.30*smoothstep(.5,3.,uDetail)*(1.-smoothstep(.015,.06,p2l)));
  c+=lnc*ln*lod2*headroom*(.10+.34*spr);
  c+=lc*led*((.4+3.*spr*spr)*fpm+(1.6+3.5*tw)*hat+2.*rip+3.*onF)*lod2;a=max(a,led*lod2*.8);
  // Bass sets the aperture, and the same kick wave reaches each ring in turn.
  float hr=.29+.10*uBass+.05*wave;
  float hg=smoothstep(hr+p2l+.02,hr*.5,rc2);
  float hb=smoothstep(p2l*1.3+.03,0.,abs(rc2-hr));
  vec3 hc=pal(hu+.85+lpH+.06*uKick);
  float gk=abs(fract(wedge)-.5)*2.,tab=smoothstep(hr*.45,hr*.4,rc2);
  float gem=mix(.25+.75*gk*gk,1.3,tab)*(1.-.5*rc2/hr);
  {float rj=rc2/hr,pj=p2l/hr,cutF=smoothstep(.2,.07,pj)*1.,gk2=abs(fract(wedge*2.+.5)-.5)*2.;
   // (brightness-neutral: the star facets average 1, only the two thin rings darken, so the jewel answers its band as before)
   gem*=mix(1.,mix(1.,.72+.84*gk2*gk2,step(.6,rj))*(1.-.5*smoothstep(.05+pj,0.,abs(rj-.6)))*(1.-.4*smoothstep(.04+pj,0.,abs(rj-.27))),cutF);}
  c=mix(c,hc*gem*(.5+.67*uKick+1.5*spr+rip+1.4*uB2.x)*(.5+.5*fpm)*(1.-.85*eK2-.55*eK3),hg*lod2);
  bw*=1.-hg*lod2;
  // The snare catches the cuts, hats pick out opposing tips of the jewel.
  c+=hc*(hb*(.8+3.6*snare+.84*rip)+hg*gk*gk*(1.5*snare+2.3*hat*tw))*lod2;
  a=max(a,max(hg*.7,hb)*lod2);
  {float op=step(par2,999.5)*smoothstep(hr*.8+p2l,hr*.8-p2l,rc2);c*=1.-.9*op;a=mix(a,.04,op);   // v24: the face's centre jewel is an open ring
   c+=hc*smoothstep(p2l*1.3+.025,0.,abs(rc2-hr*.84))*step(par2,999.5)*(.6+.8*spr+.4*uKick)*lod2;}
  c+=palQ(hu+.2)*orn(z2/sInr*1.3+vec2(.25,.1),p2l*1.3,uSeed.y+f2*.3)*(.06+.74*uHigh+.84*uB2.w+2.7*hat+.4*uBuild)*lod2*smoothstep(hr,hr+.25,rc2);
  // v19: the tile itself holds a smaller {Ps,Qs} lattice of diodes (Native up), and from Insane a third generation inside that:
  // the micro lines and diodes are drawn in the tile's own hyperbolic coordinates, so they travel with it and stop at the pixel
  // v20: High and below get one generation too, but only on tiles that are large on screen (a close membrane, or zoomed in),
  // so the normal view is as it was and the plain glass of a near pane now holds a fine lattice of diodes
#if HD>=1
  const float PGM=.22,MQA=1.;
#else
  const float PGM=.062,MQA=.3;   // MQA: at High the micro diodes burn steadily (detail, not more flashing)
#endif
  if(lod2>.02&&rc2>hr+.02&&p2l*.9<PGM){
    vec2 zg=z2/sInr*.9;float pg=p2l*.9,wg=gMK*lod2*smoothstep(hr+.02,hr+.16,rc2)*smoothstep(.0,.05,dE2);
#if HD>=1
    int gens=2+(HD>=3?1:0)+(HD>=5?1:0);
    for(int g=LED0;g<gens;g++){
      if(pg>PGM)break;
#else
    // High has exactly one generation. Avoid a dynamic loop inside the pane loop.
    const int g=0;
    wg*=.65*smoothstep(PGM,PGM*.55,pg);
#endif
      float par3,bail3;
      vec2 z3=foldS(zg,pg,sInr*.45,par3,bail3);
#if HD>=1
      if(bail3>.5)break;
#else
    if(bail3<.5){
#endif
      float p3l=pg*max(1.-dot(z3,z3),1e-6)/max(1.-dot(zg,zg),1e-6)/sInr;
      float d3E=(length(z3-vec2(sCx,0.))-sRr)/sInr,d3V=length(z3-sV)/sInr,rg=length(z3)/sInr;
      float lod3=smoothstep(.26,.08,p3l)*(1.-.45*float(g));
      float ln3=smoothstep(p3l*1.4+.012,0.,d3E);
      float dot3=smoothstep(.13+.7*p3l,.06,d3V);
      float cap3=smoothstep(.32+p3l,.3-p3l,rg);
      float bn3=spec(clamp(.08+.8*vr*(1.+float(g)*.2),0.,1.));
      vec3 cm3=palQ(hu+.12+float(g)*.27+.22*rc2+mod(par3,2.)*.1);
      float cov3=clamp(wg*lod3*max(ln3*.65,dot3*.95),0.,.8);
      c=mix(c,cm3*(.3+1.3*bn3*MQA+.6*rip*MQA+.5*uB2.y*MQA)+cm3*dot3*(.4+1.2*bn3*bn3*MQA+uHat*MQA)*(1.-.45*float(g)),cov3);
      a=max(a,wg*lod3*max(ln3*.35,dot3*.7));
#if HD>=1
      zg=z3/sInr*.86;pg=p3l*.86*max(1.-dot(z3,z3),1e-6);wg*=lod3*(.5+.5*cap3);
#endif
    }
  }
  // v24: round every jewel a fine instrument (was a ring of a few ticks): many thin LED bars on an ink plate, engraved scale
  // marks, peak-hold ticks and an inner beat row. Bar k of a mirror wedge is band k (sub at the mirror line .. air), so the
  // ring is a mirrored circular spectrum; some rings are level meters instead. The face's own centre ring (the one the
  // flight goes through: par2 < 1000, no inversion) is larger, always a spectrum, and its jewel is open: a portal.
  float cen=step(par2,999.5);
  {float iA=smoothstep(.07,.035,p2l)*lod2;
#if HD<1 || defined(PHONE)
   // The innermost beat pip reaches hr-.006-p2l and the longest tick hr+.47+p2l. Allow rounding room.
   if(iA>.001&&rc2>=hr-.007-p2l&&rc2<=hr+.471+p2l){
#else
   // The new socket recess extends .4 + .03 + .078 + .056 beyond hr.
   if(iA>.001&&rc2>=hr-.007-p2l&&rc2<=hr+.565+p2l){
#endif
    float r0=hr+.05+.04*cen,r1=r0+.25+.06*cen,Nb=8.,sa=wedge*Nb,bi=min(floor(sa),7.),bf=fract(sa)-.5;
    // v25 the region's ring ornament: 0 thin bars of seven pips, 1 wide arcs of four (concentric segmented rings), 2 round LED dots, 3 tapered spikes
    vec4 styles=step(abs(vec4(0.,1.,2.,3.)-gSt),vec4(.5));
    float nPp=7.-3.*styles.y,wB=dot(styles,vec4(.2,.42,.35,.32)),tp=.8*styles.w,dt2=styles.z;
    float iK=smoothstep(1.,2.2,.2*(r0+r1)*PI/sP/Nb/max(p2l,1e-6));   // the fine bars where they are at least about 1.5 px wide
    float arcU=max(rc2,.05)*PI/sP/Nb,dA=abs(bf)*arcU;
    vec4 mA=step(abs(vec4(0.,1.,2.,3.)-bi),vec4(.5)),mB=step(abs(vec4(4.,5.,6.,7.)-bi),vec4(.5));
    float lvB=clamp(dot(uB1,mA)+dot(uB2,mB),0.,1.),typ=step(.62,h11(floor(par2/1001.)*3.1+floor(dh*1.3)*7.7+.4))*(1.-cen);
    float lv=mix(lvB*.92+.04,clamp(uLevel*1.1,0.,1.)*step(bi+.5,Nb*clamp(uLevel*1.15,0.,1.))+.04,typ),pk=mix(max(dot(pkA,mA)+dot(pkB,mB),lvB),0.,typ);
    float rr=(rc2-r0)/(r1-r0),pw=p2l/(r1-r0);
    float inR=smoothstep(-pw,pw,rr)*smoothstep(-pw,pw,1.-rr);
    float wBr=wB*arcU*(1.-tp*clamp(rr,0.,1.)),bar=smoothstep(wBr+p2l*.6,wBr-p2l*.6,mix(dA,length(vec2(dA,(fract(rr*nPp)-.5)*(r1-r0)/nPp)),dt2))*inR;
    float pf=fract(rr*nPp),pg=mix(mix(1.,smoothstep(0.,.14+pw*nPp,pf)*smoothstep(1.,.86-pw*nPp,pf),smoothstep(.016,.008,p2l)),1.,dt2);   // the LED pips
    float lit=smoothstep(.5,.5-pw*nPp-.02,floor(rr*nPp)+.5-lv*nPp);
    float pkT=smoothstep(.07+pw,.03,abs(rr-pk))*step(.02,pk)*(1.-typ);
    vec3 cA=hueR(hc,2.1+.5*typ+.11*bi),cB=hueR(lnc,4.2);   // (turned from colours already made: no extra palette expansions)
    vec3 bc=mix(cA,cB,smoothstep(.45,1.,rr))*(.3+.9*lv+.6*uB2.w*step(5.5,bi));
    bc*=1.+hat*(.22+.84*step(4.5,bi));
    float plate=smoothstep(r0-.05-p2l,r0-.03,rc2)*smoothstep(r1+.06+p2l,r1+.04,rc2);
    c*=1.-.8*plate*iA;bw*=1.-.6*plate*iA;
    // where the fine bars do not resolve: three wider bars a wedge (bands 1, 4, 6) of four pips, so a jewel further off keeps its ring of beat bars
    float sc3=wedge*3.,bj=min(floor(sc3),2.),arcC=max(rc2,.05)*PI/sP/3.,ib=floor((bj+.5)*8./3.);
    float lvC=clamp(dot(uB1,step(abs(vec4(0.,1.,2.,3.)-ib),vec4(.5)))+dot(uB2,step(abs(vec4(4.,5.,6.,7.)-ib),vec4(.5))),0.,1.)*.9+.06;
    float barC=smoothstep(.3*arcC+p2l*.7,.3*arcC-p2l*.7,abs(fract(sc3)-.5)*arcC)*inR*(1.-iK);
    float litC=smoothstep(.5,.5-pw*4.-.03,floor(rr*4.)+.5-lvC*4.),pgC=mix(1.,smoothstep(0.,.18+pw*4.,fract(rr*4.))*smoothstep(1.,.82-pw*4.,fract(rr*4.)),smoothstep(.045,.02,p2l));
    vec3 ic=(bc*bar*pg*(.07+1.5*lit)+mix(cB,vec3(1),.45)*bar*pkT*1.1)*iK+mix(cA,cB,.3)*barC*pgC*(.08+1.42*litC);
#if HD>=1
    // A lit lip and a recessed foot on each resolved pip. The backing masks light
    // from the next pane even in the gaps between unlit bars.
    float fine=gFine*iK*(1.-smoothstep(.07,.24,pw*nPp));
    float lip=smoothstep(.54,.86,pf)*(1.-smoothstep(.86,1.,pf));
    ic*=1.+fine*(.62*lip-.33*(1.-smoothstep(.12,.43,pf)));
    gPlate=plate*iA*iK*gFine;
    bw*=1.-.75*gPlate;
#endif
    // engraved scale: a rim line outside, slot ticks on it (a longer one every four), a fine line at the foot
    float rO=r1+.03,bnd=bi+step(0.,bf),maj=step(mod(bnd+.5,4.),1.),rT=rO+.018+.022*maj;
    float tkR=smoothstep(arcU*.05+p2l,0.,(.5-abs(bf))*arcU)*smoothstep(rO-p2l,rO,rc2)*smoothstep(rT+p2l,rT-p2l,rc2);
    float scl=smoothstep(p2l*1.2+.004,0.,abs(rc2-rO))+.6*smoothstep(p2l*1.2+.003,0.,abs(rc2-r0+.012))+.8*tkR;
    // the beat row inside: four pips a wedge light one by one through the bar (beat 1 .. 4), the clock of the music
    float sb=wedge*4.,kb=min(floor(sb),3.),rB=r0-.04,db=length(vec2((fract(sb)-.5)*max(rc2,.05)*PI/sP/4.,rc2-rB));
    float bp=smoothstep(.016+p2l,.011,db)*(.12+1.1*step(kb,floor(uBar*4.))*(1.-.5*fract(uBar*4.)*step(kb,floor(uBar*4.)-.5)));
#if HD>=1 && !defined(PHONE)
    // The mid pair sends a wave out through the gauge. Each band catches
    // the crest in its own colour. The high pair runs round the sockets.
    float midAge=floor(uM2[1].z/1024.)/128.,highAge=floor(uM2[2].x/1024.)/128.;
    float crest=max(0.,1.-abs(midAge-.06*dh-.46*rr)*4.5);
    float chase=max(0.,1.-abs(highAge-.05*dh-.067*bi)*4.);
    float gain=min(1.,gFine*1.65)*gMK;
    ic*=1.+gain*uDose*(crest*(.38+.84*uMid)+chase*(.26+.72*uHigh));
    // A second track outside the engraved ticks. One fixture per pair of
    // bands, cut into the plate instead of lighting up the glass behind it.
    // Chevron, double strip, round socket or kite, in the district's order.
    float fit=gain*iA*(1.-smoothstep(.009,.024,p2l));
    float x=abs(fract(sb)-.5)*arcU*2.,y=rc2-rO-.078;
    float foot=max(.012,min(.057,arcU*.78)),ax=x/foot;
    float chevron=max(x-foot,abs(y+.038*(ax-.5))-.012);
    float strip=max(x-foot,abs(abs(y)-.018)-.010);
    float socket=length(vec2(x,y))-min(foot,.033);
    float kite=abs(y)+.042*ax-.042;
    float sd=dot(styles,vec4(chevron,strip,socket,kite));
    float cover=1.-smoothstep(-p2l,p2l,sd);
    float rim=1.-smoothstep(.0,.006+p2l,abs(sd));
    float well=fit*(1.-smoothstep(.035,.056+p2l,abs(y)));
    float head=max(0.,1.-abs(highAge-.05*dh-.134*kb-.04)*4.);
    vec3 lensCol=mix(cB,hc,.25+.55*head);
    // Resolve a recessed annulus between the central diode and the lens.
    float split=(styles.z+styles.w)*(1.-smoothstep(.003,.006+p2l,abs(sd+.017)))
              *(1.-smoothstep(.003,.011,p2l));
    vec3 lamp=lensCol*cover*(1.-.94*split)*(.24+.68*lv+uDose*head*(1.3+uHigh)+.78*hat)
             +lnc*rim*(.38+.6*snare+.45*wave);
    ic=mix(ic,lamp,well);
    c*=1.-.95*well;bw*=1.-.9*well;
    gPlate=max(gPlate,well);
    a=max(a,well*(.54+.36*cover));
#endif
    c+=(ic+(lnc*scl*(.16+.25*spr+.5*uB2.y+2.6*snare+hat*maj+1.8*uMid*(1.-maj))+mix(hc,vec3(1),.25)*bp*(1.+uHit))*iK)*iA;a=max(a,max(plate*.45,max(max(bar*.8*iK,barC*.7),scl*.5*iK))*iA);
   }}
  // (v13: the recursive micro-lattice inside every tile heart, seen only at detail settings above about 1.5, is retired:
  // its compile budget (a second foldS expansion) pays for the zoomed-out orb and its sky)
  heart=smoothstep(hr+p2l+.02,hr-p2l-.02,rc2)*lod2*step(par2,.5);
  hl=z2/(sInr*hr);
  c*=lod2;fill=base*bw*lod2+avg*(1.-lod2);a=mix(.08,a,lod2);
  }
  c+=lnc*smoothstep(.015+pu/hRin,0.,abs(ru-kS))*(.2+spr+2.2*snare+.75*uB2.z)*.4;   // v12: the face rim rings on the snare
  return vec4(c,a);
}
float glassLayer(float depth){return mix(.38,1.,smoothstep(.10,.50,depth));}
vec3 faceCol(vec4 A,vec4 B,out float heart,out vec2 hl,out vec3 fill){
  // A = folded hit point + pixel footprint, B = (hyperbolic depth, transmittance before it, ripple, ray t)
  vec4 fc=facePat(A.xyz,A.w,B.x,B.z,heart,hl,fill);
  float k=fc.a*uP2.z*smoothstep(.02,.26,B.w)*B.y*1.5*exp(-B.x*.22)*glassLayer(B.w)*bootM(B.x);
  fill*=k*(1.-.8*eK2-.6*eK3);return fc.rgb*k;
}
void realm(){
  // v13: the lens zoom (uM2[1].y, from JS) is the kaleidoscope pull-back times the wheel's zoom-in only: the wheel's
  // zoom-out backs the camera out of the ball instead (below). (The v8 stereographic wide lens is retired: its compile
  // budget pays for the orb.)
  float zL=max(uM2[1].y,.05);
  vec2 p=scr()/zL;p=lens(p);
  // v24: the honeycomb {p,q,r} and the membranes' {Ps,Qs} come packed; uP1.yz and uP3.y carry the bands' peak-hold (7 bits each)
  {float w=uP1.w,sc=floor(w/16.);gFr=w-16.*sc-4.;gSA=mod(sc,4.);gSB=floor(sc/4.);}
  gTA=mod(floor(uP3.x+.5),256.);gTB=floor((uP3.x+.5)/256.);sP=floor(gTA/16.);gSt=gSA;
  hcon(floor((uP1.x+.5)/100.),mod(floor((uP1.x+.5)/10.),10.),mod(floor(uP1.x+.5),10.));tcon(sP,mod(gTA,16.));lpInit();
  {vec3 a=un7(uP1.y),b=un7(uP1.z),cc=un7(uP3.y);pkA=vec4(a,b.x);pkB=vec4(b.yz,cc.xy);}
  float fl=1.15+.2*(-.8-1.2*uSeed.w)-.012*uKick*uDose;   // (the visit's fov comes from its seed)   // v12: a smaller kick lens punch
  vec2 pl=p+uLook*vec2(.4,.3);vec3 rd=normalize(vec3(pl,fl));
  // v20b: pulled back, the lens bends from rectilinear toward equidistant (a fisheye), so a very wide view keeps its cells round to the corners instead of smearing them
  float wide=floor(uP3.z*.5)/400.;
  if(wide>.001){float rl=length(pl),th=mix(atan(rl/fl),rl/fl,wide);rd=vec3(pl/max(rl,1e-5)*sin(th),cos(th));}
  gDr=.34*dot(rd,vec3(.62,.57,.54));
  float pix=1./(uRes.y*zL*fl);
  float rE=uP2.w*.44*(1.+.22*uBass)*(1.-.2*wide),rV=rE*2.1*(1.+.2*uHit);   // v20b: pulled back, the tubes thin, so more of the honeycomb shows through
  // v13 wheel zoom-out: the camera backs straight out of the Poincare ball (Euclidean distance cb behind its centre,
  // uM2[1].z) and the honeycomb is cut at radius rC: the infinite universe of LED cells becomes a crystal orb, cells
  // shrinking toward its rim. At cb = 0 (zoom 1 and in) every expression below is the original one.
  const float cb=0.;vec3 ro=vec3(0.,0.,-cb);
  // Start the fold cache at the camera isometry. One transform per step and the
  // same matrix maps a rail normal back to view space at the hit.
  gG=mat4(vec4(uM1[0],uP5.x),vec4(uM1[1],uP5.y),vec4(uM1[2],uP5.z),uP4);
  vec3 acc=vec3(0.);float T=1.,t=.004,glow=0.,glowT=0.,gV=0.;
  float skipF=0.,nF=0.;
  vec4 fA0=vec4(0),fB0=vec4(0),fA1=vec4(0),fB1=vec4(0),fA2=vec4(0),fB2=vec4(0);
#if HD>=1
  vec4 fAx[LATMF-3],fBx[LATMF-3];
#endif
  float hitK=0.,hitT=0.,hitDh=0.,hitV=0.,hitTr=0.,hitPx=0.;vec3 hitX=vec3(0);
  float det=clamp(uDetail,.5,16.);
#if HD>=1
  gFine=smoothstep(.5,2.5,det);
#endif
  float maxS=48.+56.*det;
  float farEdge=1.-max(2e-7,5e-4/(det*det));
  float orb=0.,rC=mix(farEdge,.8,orb),fT=-1.,fTr=0.;   // v20b: the honeycomb is never cut into an orb
  // far out, the sky around the orb is full of other crystal universes: on a coarse grid of directions, rays that miss
  // the orb but fall inside a smaller orb's disc are handed to a copy of the honeycomb (turned its own way) by moving
  // the ray into that copy's frame. The one march below renders them all (no extra shader code per orb).
  float skyO=0.;vec3 skH=vec3(0.);
  if(false){   // v20b: no satellite orbs, ever
    float b0=dot(ro,rd);
    if(b0*b0-dot(ro,ro)+rC*rC<0.){
      // v20: the directions are gridded on the faces of a cube (4 x 4 a face). The old 3D grid put the centre of some orbs outside
      // their own cell, which cut those orbs into wedges and squares.
      vec3 ad=abs(rd);float am=max(ad.x,max(ad.y,ad.z));vec3 fq=rd/am;
      float fax=ad.x>=am?1.:(ad.y>=am?2.:3.),fsg=dot(rd,step(vec3(am),ad))>0.?1.:-1.;
      vec2 fuv=fax<1.5?fq.yz:(fax<2.5?fq.zx:fq.xy),fci=floor(fuv*2.+2.);
      vec3 gc=vec3(fci,fax*fsg),gh=fract(gc*vec3(.1031,.1030,.0973)+.213);gh+=dot(gh,gh.yxz+33.33);gh=fract((gh.xxy+gh.yzz)*gh.zyx);
      vec2 fcu=(fci+.5+.16*(gh.xy-.5))*.5-1.;
      vec3 od=normalize(fax<1.5?vec3(fsg,fcu):(fax<2.5?vec3(fcu.y,fsg,fcu.x):vec3(fcu,fsg)));float sa=.042+.032*gh.z;skH=gh;
      if(gh.x>.15&&dot(rd,od)>sqrt(1.-sa*sa)){
        float a=gh.y*TAU,c=cos(a),s2=sin(a),b=gh.z*3.,cb2=cos(b),sb=sin(b);mat3 Rr=mat3(c,0.,-s2,0.,1.,0.,s2,0.,c)*mat3(1.,0.,0.,0.,cb2,sb,0.,-sb,cb2);
        ro=-(Rr*od)*(rC/sa);rd=normalize(Rr*rd);skyO=1.;
      }
    }
  }
  float k1=2.*dot(rd,ro),k2=dot(ro,ro);
  // the ray's interval inside the cut ball (from the centre the ray starts inside and leaves at rC)
  float bq=dot(ro,rd),cq=dot(ro,ro)-rC*rC,hq=bq*bq-cq,tIn=-bq-sqrt(max(hq,0.)),tOut=-bq+sqrt(max(hq,0.));
  bool inOrb=hq>0.&&tOut>.004;t=max(t,tIn);float tEnd=inOrb&&skyO<.5?tOut:-1.;   // v20: the small orbs of the sky are not marched (see the globes below)
  // inside the ball near the camera (while it backs out) the cells around the lens are cut away, like a near plane
  t=max(t,.75*cb*(1.-orb)*step(cq,0.));
  if(skyO<.5&&cb>0.)t=max(t,.55*smoothstep(0.,.5,cb)/max(rd.z,.2));
  // The kick travels at its original speed. A longer tail on the circuitry
  // lets it reach the next row of emitters before the current row goes dark.
  float ripD=uP2.x,faB=.07*uP2.z;
  float bl=rE*1.8*clamp(sqrt(det),.7,4.); // LOD: cells melt into the foam once edges drop below this (v24: at the old tube radius, rE*1.5)
  float orbL=0.;bl*=1.+7.*orbL+24.*skyO;   // v13: seen from outside the orb, tubes stay as fine pixel lines
  int marchLim=int(ceil(maxS));
  for(int i=0;i<944;i++){
    if(i>=marchLim||T<.03||t>tEnd)break;
    vec3 x=ro+rd*t;
    float bail;
    float xd=max(1.-(t*(t+k1)+k2),1e-7);
    vec3 xf=hFold(x,pix*t,bl,bail);
    float sc=xd/max(1.-dot(xf,xf),1e-7);
    float pxf=pix*t/sc;
    if(bail>.5||pxf>bl){
      // the honeycomb has melted below the pixel scale: the glittering foam of the sphere at infinity
      fT=t;fTr=T;T=0.;break;   // (its colour is added after the march)
    }
    float d=hMap(xf,rE,rV);
    float dc=d*sc,dfc=gDf*sc;
    // LED halos (Lorentzian), measured in folded (hyperbolic) units so far LEDs get proportionally small halos
    float ge=max(gDe-rE,0.)/(rE*3.),gv=max(gDv-rV,0.)/(rV*1.5);   // v24: the halos keep their old width (the tubes are a third thinner)
    ge=T/(1.+ge*ge*(1.+ge));gv=T/(1.+gv*gv*(1.+gv));
#if HD>=1
    float eps=pix*t*(.82-.05*float(HD));
#else
    float eps=pix*t*1.2;
#endif
    if(dfc>eps*5.)skipF=0.;
    float st=skipF<.5?min(dc,max(dfc,eps*.5)):dc;
    bool faceCrossing=skipF<.5&&dfc<eps;
    float stride=max(st*.85,eps*.3);
    float segment=faceCrossing?eps*2.:(dc<eps?0.:stride);
    segment=max(0.,min(segment,tEnd-t));
    // Integrate halo density along the travelled ray, in local tube-radius units.
    // Extra tracing steps improve geometry rather than inflating foreground bloom.
    float ew=min(segment/max(sc*rE*1.5,eps),8.),vw=min(segment/max(sc*rV*1.5,eps),8.);
    glow+=ge*ew;glowT+=ge*ew*t;gV+=gv*vw;
    if(faceCrossing){
      // membrane crossing: remember it (the pattern is shaded after the march), tint what lies behind
      float dh=2.*atanh(min(t,.99999));   // (exact depth and ripple of the three kept membranes: after the march)
      vec4 fa=vec4(xf,pxf),fb=vec4(0.,T,0.,t);
      if(nF<.5){fA0=fa;fB0=fb;}else if(nF<1.5){fA1=fa;fB1=fb;}else if(nF<2.5){fA2=fa;fB2=fb;}
#if HD>=1
      else if(nF<float(LATMF)-.5){fAx[int(nF)-3]=fa;fBx[int(nF)-3]=fb;}
#endif
      else acc+=T*faB*palQ(shellHue(dh)+.4)*.25*exp(-dh*.22);
      nF+=1.;T*=1.-faB*smoothstep(.0,.06,t)*glassLayer(t);
      skipF=1.;t+=eps*2.;continue;
    }
    if(dc<eps){hitK=1.;hitT=t;hitX=xf;hitPx=pxf;hitTr=T;hitV=step(gDv-rV,gDe-rE);T=0.;break;}
    t+=stride;
  }
  // v13: seen from outside, a ray that crosses the cut orb without meeting a tube ends on its far shell, which glows with
  // the foam of the sphere at infinity (as the far background does from inside), so the orb is a lit glass ball
  if(cb>.0&&inOrb&&skyO<.5&&T>.03&&fT<0.&&hitK<.5){fT=tEnd;fTr=T;T=0.;}
  if(fT>0.){
    // the honeycomb melted below the pixel scale: the glittering foam of the sphere at infinity
    float dh=2.*atanh(min(length(ro+rd*fT),.99999)),dr=(dh-ripD)*2.2;
    float shD=0.;
    if(orbL>.001&&skyO<.5&&fT>tEnd-1e-4){
      // v20: seen from outside, the far skin of the orb is an LED globe: a grid of diodes that fills like an equaliser and twinkles on the hats
      vec3 lg=ledGlobe(normalize(ro+rd*fT),44.,pix*fT/rC*28./max(sqrt(max(hq,0.))/rC,.3));
      float bn=spec(clamp(.05+.9*lg.y,0.,1.));
      // (quieter from inside the ball, at zoom 0.4, where it is the backdrop and not the subject)
      shD=lg.x*(.25+2.4*bn*bn+2.2*uHat*step(.75,lg.y)+1.2*uDose/(1.+dr*dr))*orbL*mix(.25,1.,smoothstep(.75,1.3,cb));
    }
    acc+=fTr*pal(shellHue(dh)+.1)*(.2+.1*spec(clamp(dh/8.,0.,1.))+.1*uDose/(1.+dr*dr)+shD);
#if HD>=2
    // v19: at Cinema and up, the foam of the sphere at infinity resolves into diodes (one finer shell of cells per tier)
    {vec3 frd=rd;float gl=0.;
     for(int s=LED0;s<HD;s++){float cs=70.*pow(1.9,float(s));vec3 g3=frd*cs,gi=floor(g3),gf=fract(g3)-.5;
       vec3 hh=fract(gi*vec3(.1031,.1030,.0973)+float(s)*.37);hh+=dot(hh,hh.yxz+33.33);hh=fract((hh.xxy+hh.yzz)*hh.zyx);
       if(hh.x>.72){float dd=length(gf+(hh.yzx-.5)*.3);float prj=pix*cs*1.3;gl+=smoothstep(.17+prj,.05,dd)*(.3+.7*hh.y)*(.45+1.2*uHat*step(.5,hh.z)+.7*uB2.w*step(.85,hh.y));}}
     acc+=fTr*min(gl,1.)*.45*pal(shellHue(dh)+.1);}
#endif
  }
#ifdef PHONE
  // Finish with the fold matrix before shading the three glass layers.
  vec3 railN=vec3(0.);
  if(hitK>.5){
    hitDh=2.*atanh(min(length(ro+rd*hitT),.99999));
    railN=railNormal(ro+rd*hitT,hitX,hitV);
  }
#else
  if(hitK>.5)hitDh=2.*atanh(min(length(ro+rd*hitT),.99999));
#endif
  // so far acc holds only broad light (foam, far membranes): it joins the fill that is colour-guarded at the end
  vec3 accF=acc*clamp((bootF-9.)*.7,0.,1.);acc=vec3(0.);
  float win=0.,heart;vec2 wl=vec2(0),hl;vec3 fFill;
  // the (up to) three remembered membranes, nearest first, share one faceCol() expansion
#if HD>=1
  float occ=1.;
  for(int k=LED0;k<LATMF;k++){
    if(!(nF>float(k)+.5))break;
    vec4 fa=k==0?fA0:(k==1?fA1:(k==2?fA2:fAx[k-3])),fb=k==0?fB0:(k==1?fB1:(k==2?fB2:fBx[k-3]));
    gMK=k==0?1.:(k==1?.55:(k==2?.3:.12));
#else
  for(int k=LED0;k<3;k++){
    if(!(nF>float(k)+.5)||(k==2&&!(uDetail>.75)))break;
    vec3 layer=vec3(equal(ivec3(k),ivec3(0,1,2)));
    vec4 fa=fA0*layer.x+fA1*layer.y+fA2*layer.z,fb=fB0*layer.x+fB1*layer.y+fB2*layer.z;
    gMK=dot(layer,vec3(1.,.55,.3));
#endif
    fb.x=2.*atanh(min(length(ro+rd*fb.w),.99999));fb.z=uDose/(1.+sq((fb.x-ripD)*1.58));
    {float rw=step(gFr,fb.x),tl=mix(gTA,gTB,rw);sP=floor(tl/16.);tcon(sP,mod(tl,16.));gSt=mix(gSA,gSB,rw);}   // v25: this pane's region
#if HD>=1
    // a nearer pane's ink covers the panes behind it (occ), so stacked membranes never sum toward white; the first panes take the mirror and
    // shadow results of the pass above
    gPlate=0.;
    vec3 fcC=faceCol(fa,fb,heart,hl,fFill);
    fcC*=1.+1.6*rgF(fb.x);acc+=fcC*occ;accF+=fFill*occ;
    float backing=max(.85*gPlate,.19*gFine)*smoothstep(.06,.34,fb.w)*bootM(fb.x);
    occ*=1.-clamp(max(dot(fcC,vec3(.3333))*2.6,backing),0.,.94);
#else
    acc+=faceCol(fa,fb,heart,hl,fFill)*(1.+1.6*rgF(fb.x));accF+=fFill;
#endif
    if(k==0&&fB0.y>.5&&fB0.w>.05){win=heart*fB0.y*glassLayer(fB0.w)*smoothstep(.1,.3,fB0.w);wl=hl;}
  }
  if(hitK>.5){
    // LED tube or bulb: neon core, glassy sheath
    float dh=hitDh;
#ifdef PHONE
    vec3 n=railN;
#else
    vec3 n=railNormal(ro+rd*hitT,hitX,hitV);
#endif
    float fr=clamp(dot(n,-rd),0.,1.),f2=fr*fr,f4=f2*f2; // powers by squaring: cheaper to compile than pow()
    float sp=spec(clamp(dh/8.,0.,1.)),rd2=(dh-ripD)*1.58,rip=uDose/(1.+rd2*rd2),onT=ledOn(clamp(dh/8.,0.,1.)); // strips: near = bass onsets, far = treble
    float railHue=shellHue(dh)+.072*min(rip,1.),nPk=mod(floor(dh*1.7),4.);
    vec3 c,pv=pal(railHue+.5),pulseCol=pal(railHue+.5+.17*nPk);
    // v20b neurons: the age of this shell's pulse (JS, in half-edges of travel), a little later with depth; it fades over a few hops
    vec4 nAg=vec4(mod(uM2[1].z,1024.),floor(uM2[1].z/1024.),mod(uM2[2].x,1024.),floor(uM2[2].x/1024.))/128.;
    float nT=dot(nAg,vec4(equal(vec4(nPk),vec4(0.,1.,2.,3.))))-.07*dh,nAm=step(0.,nT)*exp(-.5*max(nT,0.))*step(nT,7.4)*uDose;
    if(hitV>.5){
      c=mix(pv,vec3(1.),.08+.18*uHit)*(1.+2.*uHit+1.5*rip)*(.16+.84*f4*fr);
      {vec3 dv=normalize(hitX-hV);float vpx=hitPx/max(rV,1e-6);
       float a1=acos(clamp(dot(dv,normalize(hP1-hV)),-1.,1.))*3.2,a2=acos(clamp(dot(dv,normalize(hCp-hV)),-1.,1.))*2.4;
       float w1=vpx*3.2,w2=vpx*2.4,l1=smoothstep(.1+w1*1.5,.03,abs(fract(a1)-.5))*smoothstep(.3,.1,w1),l2=smoothstep(.09+w2*1.5,.03,abs(fract(a2)-.5))*smoothstep(.3,.1,w2);
       float fct=step(.5,fract(a1*.5))*smoothstep(.3,.1,w1);
       c*=(1.-.6*1.*max(l1,l2))*(1.+.3*1.*(fct-.5))*(1.+.14*1.*smoothstep(.3,.1,w1));
       // the pulse fires the node as it leaves and as it lands: its rings light outward from the tube
       float nF=nAm*exp(-sq(min(mod(nT,2.),2.-mod(nT,2.))*3.2-.25*floor(a1)));
       c+=mix(pulseCol,vec3(1),.2)*nF*(.5+1.6*f4)*(1.-.5*max(l1,l2))*1.5*1.;}
    }else{
      // LED strip: diodes along the edge, a pulse chasing from the edge midpoints to the vertices every beat
      vec3 xf=hitX;float h=dot(xf,hC);vec3 vv=normalize(xf-h*hC-hCp);
#if HD>=1
      // View the rail in cross-section. Along a receding bar the view-normal dot
      // alone collapses both inlays into one edge. Project out the axial component.
      float railFine=gFine*(1.-smoothstep(.08,.32,hitPx/rE));
      vec3 eye=gG[3].xyz*(1.-dot(xf,xf))-2.*xf*(gG[3].w-dot(gG[3].xyz,xf));
      vec2 viewR=vec2(dot(eye,vv),eye.z),normR=vec2(length(xf.xy-hCp.xy)-hRc,h);
      float faceR=dot(viewR,normR)*inversesqrt(max(dot(viewR,viewR)*dot(normR,normR),1e-16));
      fr=mix(fr,clamp(faceR,0.,1.),railFine);
      f2=fr*fr;f4=f2*f2;
#endif
      vec3 v1=normalize(hP1-hCp),v0=normalize(hV-hCp);
      float a01=acos(clamp(dot(v0,v1),-1.,1.)),s=acos(clamp(dot(vv,v1),-1.,1.))/max(a01,1e-4);
      float N=5.+floor(2.*sqrt(det)),arc=a01*hRc,dl=smoothstep(.6,.15,hitPx*N/max(arc,1e-4));
      float g=abs(fract(s*N+.5)-.5)*2.;
      float diode=mix(1.,.12+2.1*smoothstep(.28,.065,g),dl);
      // v25 the region's bar ornament: 0 beads, 1 a level meter of dashes from each node (lit as far as the shell's band reaches),
      // 2 beads in two alternating colours, 3 a twisted stripe
      float tS=mix(gSA,gSB,step(gFr,dh));
      if(tS==1.)diode=mix(1.,.08+(.25+2.3*step(1.-s,.12+.88*sp))*smoothstep(.72,.52,g),dl);
      else if(tS>2.5){float lx=length(xf-h*hC-hCp)-hRc;diode=mix(1.,.1+2.*smoothstep(.3,.12,abs(fract(s*N*.5+atan(h,lx)/TAU)-.5)),dl);}
      // v20: the strip is a made thing when seen close: a pair of contact rings at every joint between diodes and fine ribs on the dark
      // glass between them. Both appear only where they are wider than a pixel, so the thin tubes of the normal view are unchanged.
      float gpx=hitPx*N*2./max(arc,1e-4),tbW=smoothstep(.2,.085,hitPx/max(rE,1e-6)),jr=smoothstep(.05+gpx,.02,abs(g-.8))*smoothstep(.4,.15,gpx)*tbW;   // tbW: the tube is at least about ten pixels thick
      float rbx=s*N*9.,rb=smoothstep(.25+gpx*4.5,.12,abs(fract(rbx)-.5))*smoothstep(.16,.055,gpx)*smoothstep(.36,.5,g)*(1.-jr)*tbW;
      float cd=(s-uP2.y)*5.,ch=exp(-cd*cd)*(.6+.3*uKick);
      float spm=ledProg(1.-s,dh,floor(s*N)+17.*floor(dh*3.));
      vec3 ec=pal(railHue+.08*floor(s*N)+lpH+.5*mod(floor(s*N),2.)*step(1.5,tS)*step(tS,2.5));
      float f8=f4*f4,core=f8*f8,rf=1.-fr;rf*=rf;
      float coreD=mix(f8,f2*.67,smoothstep(.16,.55,hitPx/max(rE,1e-6)));   // v25: a thin bar (home zoom) shows its diode pattern over its whole width
      // A thin emissive filament sits inside a dark glass sheath. Segment gaps expose its depth.
      accF+=hitTr*exp(-dh*.18)*(ec*(.018+.035*sp)+pv*rf*rf*.22*(1.+1.6*uHit)); // the dark glass sheath (v12: it glows up on the snare)
      float catchLight=core*core*f8*f2*(.08+.15*uHigh);
      // Keep the centre wire continuous between diodes, including on oblique bars.
      float filament=f8*(.26+.22*sp+.16*rip);
      // The kick is a comet: it leaves the starburst (s=1) and runs out along the diodes to the strip's middle,
      // so the hit travels through the tubes instead of flashing the whole frame
      // ripD counts the ring's travel since the kick (about one unit per beat); far strips launch a little later
      float q=ripD-.03*dh,dq=s-(1.-2.4*q);
      float comet=mod(uP3.z,2.)*uDose*step(0.,q)*exp(-1.5*q)*(exp(-dq*dq*260.)+step(0.,dq)*exp(-dq*5.)*.35);
      // v20b neurons: the pulse of this shell's band. nt counts half-edges travelled (s runs 1 at the node to 0 at the middle of the tube, so the point is at |1 - nt mod 2|)
      float nM=mod(nT,2.),nS=abs(1.-nM),nD=(s-nS)*(1.-2.*step(1.,nM));
      float nPu=nAm*(exp(-nD*nD*240.)+step(0.,nD)*exp(-nD*7.)*.3);
      // v25 the region's firing: 0 one pulse with a tail, 1 a train of three, 2 a long comet, 3 a twin pulse
      if(tS==1.)nPu+=nAm*(exp(-sq(nD-.11)*240.)*.8+exp(-sq(nD-.22)*240.)*.6);
      else if(tS==2.)nPu=nAm*(exp(-nD*nD*40.)*1.1+step(0.,nD)*exp(-nD*3.)*.45);
      else if(tS>2.5)nPu+=nAm*exp(-sq(nD-.07)*500.)*1.2;
      c=ec*(filament+coreD*((.35+1.25*sp)*spm+.9*rip+ch+2.5*snare*dl*mod(floor(s*N),2.)+2.4*hat*dl*step(.55,h11(floor(s*N)*3.7+floor(dh*3.)))+1.6*onT)*diode+catchLight // snare: every other diode
           +(jr*(.1+.5*sp+1.6*onT+.5*rip)+rb*(.16+.35*sp+.6*ch+.5*onT))*(.2+.8*f2))   // v20: rings flash on the onsets of their own band, the beat pulse runs through the ribs
        +mix(pv,vec3(1),.3)*comet*(core*16.+4.*f2*fr)*mix(1.,diode,.6)
        +mix(pulseCol,vec3(1),.1)*nPu*(core*15.+4.*f2*fr+1.2)*mix(1.,diode,.5)*1.;   // v25: +1.2, the pulse lights the whole width of a thin bar
      // v23: the dark body of the bar is a machined rail, not a flat black stroke. Across it (xr: 0 at the centre line, 1 at the silhouette):
      // a recessed centre channel round the filament, a flat face, a bevel with a thin dim highlight along each side; along it, ribs at a
      // fixed pitch (a finer pitch fades in as the bar grows on screen, so wide bars always carry a pattern). Tone on tone in one colour per
      // bar (the hue of the face rims it borders). In the channel a chase of three solid segments travels with the beat (uP2.y, the same
      // phase as the existing chase) and lights with this shell's band and onsets; indicator LEDs at the diode joints fill like a meter.
      vec3 bc=pal(railHue+.83);
      {float tpx=hitPx/max(rE,1e-6),xr=sqrt(max(1.-fr*fr,0.)),gP=smoothstep(1.,.45,tpx)*smoothstep(.97,.9,xr);
       if(gP>.001){
         float ch2=smoothstep(.33+tpx,.29,xr);                                    // the channel
         float q=fract(s*3.-uP2.y),aq=tpx*3./max(a01*hRc/max(rE,1e-6),1e-3);
         float seg=smoothstep(0.,.02+aq,q)*smoothstep(.22+aq,.2,q);                // three evenly spaced solid segments
         vec3 o=bc*seg*ch2*(.12+.8*sp+1.3*onT)*gP;
         float gS=smoothstep(.45,.22,tpx)*gP;
         if(gS>.001){
           // the machined rail, cut to what reads at home zoom: rib grooves across the face at a fixed pitch (every other rib fades in as the
           // bar grows on screen) and one bevel highlight line along each edge, tone on tone in the bar's greyed hue
           float sL=s*a01*hRc/max(rE,1e-6),lv=log2(max(tpx*5.,1.)),P=2.*exp2(floor(lv)),fl=fract(lv);
           float r1=abs(fract(sL/P)-.5)*P,fo=1.-fl*mod(floor(sL/P-.5),2.);
           float rib=smoothstep(.08*P+tpx*1.5,.04*P,r1)*fo;
           float face=smoothstep(.29,.33,xr)*smoothstep(.8,.76,xr),edge=smoothstep(.035+tpx,0.,abs(xr-.78));
           gGv=rib*face*gS;
           float tone=face*.4*(1.-.9*rib)+.32*edge+.05*smoothstep(.76,.8,xr);
           o+=mix(vec3(dot(bc,vec3(.3333))),bc,.55)*tone*(.6+.4*fr)*gS*.55;   // v24: a darker body, so the lit work reads
           // v24: inlaid light channels along both flanks (a third hue family), carrying the node-to-node firing (nPu), a data
           // stream that runs with the level and the beat chase; segment collars at the joints (bright rims, dark band); studs
           float gK=smoothstep(.23,.09,tpx)*gS,arcR=a01*hRc/max(rE,1e-6),slot=arcR/N;
           if(gK>.001){
             vec3 cC=hueR(pv,-2.1);
             float chl=smoothstep(.07+tpx,.035,abs(xr-.56));
             float dsh=smoothstep(.5,.35,abs(fract(sL*.21-uTime*(.5+1.2*uLevel)+.37*floor(dh*1.7))-.5))*(.2+.9*sp);
             o+=cC*chl*(.45+dsh*1.35+3.5*nPu+1.8*onT+1.15*seg)*gK;gBig=gK;
             float cg=abs(g-.9),col=smoothstep(.09+gpx,.07,cg),rim=smoothstep(.016+gpx,0.,abs(cg-.08));
             o=o*(1.-.6*col*gK)+mix(bc,vec3(1),.35)*rim*(.25+.5*sp+.8*onT)*gK;
             float st=length(vec2((g-.45)*slot*.5,xr-.7));
             o+=mix(cC,vec3(1),.5)*smoothstep(.055+tpx,.035,st)*(.12+.86*hat+.5*uB2.z)*gK;
           }
         }
         c+=o;
       }}
      // v26: the bar's own light. With the mirror gone a bar seen close was a dark rail with faint lines; now it is lit tube glass: two
      // bright edge lines along its silhouette (only where the bar is a few pixels wide) and a soft body glow, in the hue between its rims
      // and its filament. They breathe with the shell's band, flare with the neuron pulse as it passes and on the snare; on the hats a
      // scatter of diode slots sparkles along the edges.
      {float xr2=sqrt(max(1.-fr*fr,0.)),tp2=hitPx/max(rE,1e-6),wE=smoothstep(.7,.3,tp2);
       // At grazing incidence the whole profile can sit on the last few percent of the rim.
       float ed=smoothstep(.62,.84,xr2)*(1.-.58*smoothstep(.92,1.,xr2))*wE,bd=(.38+.62*f2)*(1.-.52*wE);
       float sk=step(.6,h11(floor(s*N*2.)*5.1+floor(dh*3.)*1.7))*smoothstep(.4,.1,abs(fract(s*N*2.)-.5));
       vec3 eb=mix(pal(railHue+.08),bc,.26);   // the hue the old mirror gave the bars (the near lattice's own)
#if HD>=1
       // Inset dark seams just inside the twin ridges, with a fine lit shoulder
       // at each socket. Fade both before they shrink below a pixel.
       float bevel=railFine*(1.-smoothstep(.08,.21,tp2));
       float seam=1.-smoothstep(.018,.056+tp2*.64,abs(xr2-.69));
       float socket=(1.-smoothstep(.012,.035+gpx,abs(g-.71)))*(1.-smoothstep(.04,.13,gpx));
       c*=1.-.74*seam*bevel;
       c=mix(c,bc*(.65+.6*sp+.7*onT),socket*bevel*(.35+.6*f2));
       ed*=1.+bevel*(.34-.85*seam);
#ifndef PHONE
       // Repeat the district's sockets in the two flanks of a resolved
       // rail. The node signal runs down one row, the kick runs back.
       float inset=min(1.,gFine*1.65)*(1.-smoothstep(.11,.32,tp2))*(1.-smoothstep(.08,.28,gpx));
       float slotX=abs(g-.45),slotY=xr2-.51;
       vec4 shape=vec4(abs(slotY+.52*(slotX-.14))-.07,abs(abs(slotY)-.088)-.047,
                       length(vec2(slotX*.6,slotY))-.145,abs(slotY)+slotX*.49-.16);
       float cut=dot(shape,step(abs(vec4(0.,1.,2.,3.)-tS),vec4(.5)));
       float pad=(1.-smoothstep(.15,.23+tp2,abs(slotY)))*(1.-smoothstep(.26,.35+gpx,slotX))*inset;
       float lamp=1.-smoothstep(-tp2*.6,.025+tp2*.6,cut);
       c=mix(c,mix(bc,pulseCol,clamp(.25+nPu,0.,1.))*lamp*(.52+.66*sp+1.8*nPu+2.*comet+.82*hat),.88*pad);
#endif
#endif
       c+=eb*(ed*1.68+bd*(.19+.28*wE))*(.64+.86*sp+.8*onT+1.8*snare+2.4*nPu+.6*rgF(dh))+mix(eb,vec3(1),.25)*ed*sk*2.8*hat;}
    }
    // v25: clean glass on the bars instead of the marched reflection: one sharp highlight line from a fixed light, a soft rim in another hue
    {vec3 Lg=normalize(vec3(.46,.72,-.52));float hs=max(dot(reflect(rd,n),Lg),0.),h2=hs*hs,h4=h2*h2,h8=h4*h4,h16=h8*h8,rm=1.-fr;rm*=rm;rm*=rm;
     c+=(mix(pv,vec3(1),.55)*h16*h16*.55+palQ(railHue+.3)*rm*rm*.1)*(1.-.6*hitV)*(1.-.6*gBig);}
    c+=mix(pv,vec3(1),.35)*rgF(dh)*(.4+1.6*f4);   // v25: the wave of a new region lights the bars it passes
    acc+=hitTr*c*exp(-dh*.18)*bootM(dh);
  }
  // Open halls thin the projected lattice. Keep its dim lines and recessed
  // diodes legible through lulls and reboots, before any glass or halos.
  float sparse=max(smoothstep(0.,.34,eK3),1.-smoothstep(.47,.93,uP2.z));
  // Let the rainbow chase and the bass carry the light themselves.
  float reserve=(2.25+2.*(1.-smoothstep(.24,.51,uLevel)))*(1.-smoothstep(.13,.72,uSwell))*sparse;
  reserve*=1.-.78*max(eK1,uBass*uBass);
  reserve=max(reserve,2.2*(1.-smoothstep(1.,4.,bootF)));
  acc*=1.+reserve/(1.+14.*dot(acc,vec3(.2126,.7152,.0722)));
  float gt=glowT/max(glow,1e-6),gdh=2.*atanh(min(length(ro+rd*gt),.99999)),gdr=(gdh-ripD)*2.2;
  accF+=pal(shellHue(gdh)+.1)*glow*.035*(.8+.6*spec(clamp(gdh/8.,0.,1.))+.5*uDose/(1.+gdr*gdr)+.7*uB1.x)*bootM(gdh)*(1.-.7*eK2);
  acc+=mix(pal(uP3.w+.6),vec3(1),.4)*gV*.07*(1.+1.65*snare+1.5*hat)*bootM(1.);
  float cellA=dot(accF+acc,vec3(.2126,.7152,.0722));
  accF+=pal(shellHue(2.4)+.06+.12*rd.y+.1*uB1.w)*(.132+.214*uB1.x+.09*uB1.y)*bootM(3.)*(1.-.58*eK2)/(1.+14.*cellA)*(1.-.85*wide);
  accF*=1.-.38*eK3;
  accF*=1.-.6*gGv;
#if HD>=1
  // The extra panes can colour the gaps through several layers at once.
  // Attenuate the glass as they stack, keeping the actual diodes separate.
  float stack=gFine*smoothstep(1.,4.,nF);
  accF*=1.-.64*stack;
  acc*=1.-.24*stack/(1.+8.*cellA);
#endif
  acc+=lgF(accF)*(.91+.09*uB1.x);
  // v13: seen from outside: a glass rim and an aura on the orb (and on every small orb of the sky), and far diodes
  // twinkling with the hats and the air band between them
  if(orbL>.001){
    vec3 pA=palQ(uP3.w),pB=palQ(uP3.w+.5);
    float bq0=dot(ro,rd),hq0=bq0*bq0-dot(ro,ro)+rC*rC,miss=step(hq0,0.),rim=hq0>0.?sq(sq(1.-sqrt(hq0)/rC)):exp(-max(-hq0,0.)*40./max(dot(ro,ro)*.2,1.));
    vec3 dir=rd*70.,hh=fract(floor(dir)*vec3(.1031,.1030,.0973));hh+=dot(hh,hh.yxz+33.33);hh=fract((hh.xxy+hh.yzz)*hh.zyx);
    float star=step(.7,hh.x)*smoothstep(.3,.08,length(fract(dir)-.5))*(.4+.6*hh.y)*(1.+3.*uHat*step(.6,hh.z)+2.*uB2.w*step(.85,hh.y));
    float nb=min(sq(sin(dot(rd,vec3(2.3,1.1,-1.7))+uTime*.03)*sin(dot(rd,vec3(-.9,3.1,1.3))+1.))*1.5,1.);   // a faint glowing nebula of LED light (v20: capped, the mix ran past its end into a black hole)
    // v20: the sky is deep and saturated (colour-guarded like all broad light; it was a pale khaki wash), the aura hugs the orb, and the
    // limb glows on both sides of the edge, so the outline of the orb is smooth instead of a hard dark cut
    if(hq0>0.)rim=sq(rim)*(1.-sqrt(hq0)/rC);
    vec2 nq=rd.xy/max(rd.z,.25)*2.2;float nf=1.-abs(2.*vnoise(nq*2.+2.5*vnoise(nq*1.3+uTime*.02))-1.);nf*=nf;   // v20: the nebula is filaments, not a flat flood
    vec3 skyC=mix(pA,pB,clamp(nb+.5*nf-.25,0.,1.))*(.05+.32*nb*nb*(.2+1.3*nf*nf))*(1.+.6*uB1.x)*miss+mix(pA,pB,skyO)*exp(-max(-hq0,0.)*8.)*(.08+.1*uB1.x)*miss;
    acc+=(lgF(skyC)+mix(pA,pB,hh.z)*star*.35*miss)*T*orbL+lgF(mix(pA,pB,skyO))*rim*(.4+.6*uB1.x)*(1.-.4*skyO)*(1.+1.5*uKick*skyO)*orbL;
    if(skyO>.5&&hq0>0.){
      // v20: each small orb is an LED globe that plays one band of the spectrum: its diodes fill like an equaliser, the hats twinkle on it
      float mu=sqrt(hq0)/rC;vec3 gn=(ro+rd*(-bq0-sqrt(hq0)))/rC;
      float ga=uTime*.12*(skH.x-.5),gcs=cos(ga),gsn=sin(ga);gn.xz=mat2(gcs,gsn,-gsn,gcs)*gn.xz;
      vec3 lg=ledGlobe(gn,6.,pix*length(ro)/rC*3.8/max(mu,.3));
      float bn=spec(clamp(.04+.9*skH.y,0.,1.)),lit=step(lg.y,.12+1.2*bn);
      vec3 gcl=pal(uP3.w+skH.z+.22*lg.y);
      float head=1.-smoothstep(.018,.12,abs(lg.y-(.12+bn*.82)));
      gcl=mix(gcl,gcl.brg*.67+gcl*.33,head*.40);
      acc+=gcl*lg.x*head*(.20+.50*uO2.x)*orbL;
      acc+=gcl*(lg.x*(.7+1.5*lit*(.35+bn)+1.8*uHat*step(.8,lg.y))+(.07+.14*bn)*(1.-.6*lg.z)+.5*sq(sq(1.-mu)))*(.3+.7*mu)*orbL;
    }
  }
#if HD>=1
  acc=max(mix(vec3(dot(acc,vec3(.2126,.7152,.0722))),acc,LATCH),0.)/(1.+.03*float(HD*HD));
#else
  acc=max(mix(vec3(dot(acc,vec3(.2126,.7152,.0722))),acc,1.07),0.);   // v15: the chroma lift can go negative, clamp it
#endif
  fragColor=vec4(acc,win*.7);
  fragWin=vec4(clamp(wl*.5+.5,0.,1.),0.,1.);
  // Briefly carry the previous lattice through the darkest part of the cell swap.
  if(bootF<2.){
    fragColor.a=1.-smoothstep(.25,2.,bootF);
    fragWin=vec4(scr(),2.,.98);
  }
}
`;
