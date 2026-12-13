const R_SPIRO = `
const float PANEL_STRIPES = 0.33; // 0 = original dark paper, 1 = full round-one stripes.
// GUILL0 (spiro): an uncut sheet of neon banknotes. Every line family is the iso-line set of an explicit polar
// (medallions) or linear (borders, friezes, bands) field, so hundreds of crisp lines cost a few sines per pixel.
// Coverage is measured in pixels (analytic partials of each family times the screen derivatives of the zone
// coordinates): a family whose spacing drops under ~2.5 px melts into its mean tone (no aliasing, no moire). Hubs hold
// engraved 3D emblems (a sun, a globe, a star) that float and tumble with the music; microtext runs
// around rims, frames and gutters; latent images (a hidden star, discs, a quatrefoil, diamonds) surface in the
// engraving with the vocal range; holographic foil strips shimmer with the highs. Zooming out reveals the sheet:
// notes of every layout in 3x3 blocks between wide engraved bands, detail continuing to the pixel.
// Music: 8 bands (smoothed in JS for geometry, raw for light) drive ring lobes inside-out bass..treble; kick = a ring of
// light riding outward; snare = counter-rotation jolt; hats/air = glints on lines and foil; build = camera push-in and
// ring pulses; breakdown = the camera pulls back over the sheet; drop = a radial wipe into a new design.
// Structure for fast D3D compiles: layouts only compute geometry; one medallion call, one zone loop, one emblem, one
// microtext and one foil evaluation per pixel; derivatives are taken once, outside any flow control.
vec3 spc0,spc1,spc2,spc3,spc4;
#if HD>=1
float spFine;
#endif
float spFl=0.;   // 5 Dec: the scene's slow flow clock (0..1, wraps; speed-scaled), which the sun's rays ripple on
float spInkShift,spLW,spPx,spHat,spHp,spLA,spKW,spHS,spPump=1.,spPS,spDt=1.,spFM=0.,spSd=0.,spBu=0.,spPh=0.,spSn=0.,spKr=9.,spKa=0.,spFo=0.,spEc=0.;vec3 spPC;
// (v19) detail range. SPK0 is a zero the compiler cannot fold, so runtime-bounded loops are not unrolled by fxc.
#define SPK0 min(int(uTime),0)
#if HD>=5
#define SPNF 22
#define SPNP 48
#define SPNL 12
#define SPNS 40
#define SPNT 8
#define SPNH 8
#elif HD==4
#define SPNF 14
#define SPNP 28
#define SPNL 9
#define SPNS 32
#define SPNT 8
#define SPNH 7
#elif HD==3
#define SPNF 10
#define SPNP 20
#define SPNL 7
#define SPNS 28
#define SPNT 6
#define SPNH 6
#elif HD==2
#define SPNF 8
#define SPNP 14
#define SPNL 5
#define SPNS 24
#define SPNT 6
#define SPNH 5
#elif HD==1
#define SPNF 6
#define SPNP 9
#define SPNL 3
#define SPNS 16
#define SPNT 6
#define SPNH 5
#else
#define SPNF 0
#define SPNP 0
#define SPNL 0
#define SPNS 1
#define SPNT 1
#define SPNH 0
#endif
// render scale of each tier relative to the display: pitches and line weights are held in DISPLAY pixels, so a higher tier adds
// structure the eye can see rather than lines thinner than a pixel that average into a pale tone
#if HD>=5
#define SPSS 4.
#define SPFL 10.
#elif HD==4
#define SPSS 3.
#define SPFL 7.8
#elif HD==3
#define SPSS 2.
#define SPFL 5.4
#elif HD==2
#define SPSS 1.5
#define SPFL 4.4
#elif HD==1
#define SPSS 1.
#define SPFL 4.2
#else
#define SPSS 1.
#define SPFL 5.
#endif
#define SPQ pow(SPSS,.8)
struct SpG{float v,X,wid,circ,band,toff,psA,psB,fade,cy,ds,lt;int zi;float sd;};
SpG spG0(){return SpG(.5,0.,.1,1.,0.,0.,0.,0.,0.,1.,1.,0.,0,0.);}
// atan(y,x) to ~.002 rad, cheaper than the built-in
float spAt(float y,float x){vec2 a=abs(vec2(x,y));float t=min(a.x,a.y)/max(max(a.x,a.y),1e-6),r=.7854*t-t*(t-1.)*(.2447+.0663*t);
  r=a.y>a.x?1.5708-r:r;r=x<0.?PI-r:r;return y<0.?-r:r;}
float spH(float a,float b){return fract(sin(a*91.3458+b*47.2317)*24634.6345);}
// the 5 palette colours of both designs arrive packed as 8-bit sRGB triplets (JS: spiroPal; hue nudge applied there)
vec3 spU(float f){f=floor(f+.5);vec3 c=vec3(floor(f/65536.),mod(floor(f/256.),256.),mod(f,256.))/255.;return pow(c,vec3(2.2));}
void spSetPal(bool nw){
  spc0=spU(nw?uM2[0][0]:uM2[1][2]);spc1=spU(nw?uM2[0][1]:uM2[2][0]);spc2=spU(nw?uM2[0][2]:uM2[2][1]);
  spc3=spU(nw?uM2[1][0]:uM2[2][2]);spc4=spU(nw?uM2[1][1]:uP5.w);
}
// branchless cyclic blend of the 5 palette colours (smoothstep weights sum to 1)
vec3 spCol(float t){
  float f=fract(t)*5.;vec4 d=abs(f-vec4(0,1,2,3));d=min(d,5.-d);vec4 w=max(1.-d,0.);w=w*w*(3.-2.*w);
  float e=abs(f-4.);e=min(e,5.-e);e=max(1.-e,0.);e=e*e*(3.-2.*e);
  return spc0*w.x+spc1*w.y+spc2*w.z+spc3*w.w+spc4*e;}
// 8 band envelopes smoothed in JS (geometry); uB1/uB2/uO1/uO2 are used raw for light
float spBand(float i){
  int k=int(clamp(i,0.,7.)+.5);
  return dot(uM1[0],vec3(equal(ivec3(k),ivec3(0,1,2))))+dot(uM1[1],vec3(equal(ivec3(k),ivec3(3,4,5))))+dot(uM1[2].xy,vec2(equal(ivec2(k),ivec2(6,7))));}
vec3 spPick(float i){float k=mod(i,5.);vec4 w=vec4(equal(vec4(k),vec4(0,1,2,3)));return spc0*w.x+spc1*w.y+spc2*w.z+spc3*w.w+spc4*step(3.5,k);}
float spCov(float d){return 1.-smoothstep(spLW*.5-.5,spLW*.5+.6,d);}
// u: line index field (lines at integers), w: index units per pixel. Dense families fade to their mean coverage.
float spLine(float u,float w){
  w=max(w,1e-5);
  float d=abs(fract(u+.5)-.5)/w;
  return mix(min(spLW*w,1.)*.12,spCov(d),smoothstep(1.5,3.3,1./w));   // (v19) no glow tail above HD 0: the paper between lines stays black
}
// (v19) hairline: one crisp ~1 px line per unit of u; vanishes (never melts to a tone) when the pixels cannot hold it,
// so fine families appear continuously as the footprint shrinks and nothing shimmers
float spHair(float u,float w){w=max(w,1e-5);float d=abs(fract(u+.5)-.5)/(w*sqrt(SPSS));return (1.-smoothstep(.15,.95,d))*smoothstep(1.6,2.7,1./(w*pow(SPSS,.75)));}
// (v19) one fine guilloche family over zone coordinates: N lines across v, a wave of n lobes (relative amplitude A), shear c
float spFL(float v,float X,float N,float n,float A,float ph,float c,vec4 J){
  float a=n*X+ph+c*v,s=sin(a),k=cos(a);
  return spHair(N*(v+A*s),length(N*(1.+A*k*c)*J.xy+N*A*k*n*J.zw));
}
// (v19) an ornament row through a zone between two rules: pearls, lozenges or clover. rgb to add, .a = how much of the
// line work underneath it knocks out. Cells count whole around the ring, so it never pops; the pearls glint with the hats.
vec4 spOrn(float v,float X,float wid,float circ,float z,float sd,float bd,float tc){
  float ho=spH(sd,z*5.31+1.7),h=min((.17+.05*ho)*wid,.0205);
  float fm=smoothstep(4.5,8.5,h/spPx);
#if HD<1
  if(fm<.003||ho<.16)return vec4(0.);
#endif
  float M=max(6.,floor(circ/max(2.3*h,1e-4))),c=circ/M,cu=X/TAU*M,ci=floor(cu+.5);
  float x=(fract(cu+.5)-.5)*c,y=(v-.5)*wid;
  int ty=int(ho*2.999);
  float hc=fract(ci*.618+sd*5.),ax=abs(x),ay=abs(y);
  float d=length(vec2(x,y))-h*.68;
  if(ty==1)d=(ax/max(c*.52,1e-4)+ay/max(h,1e-4)-.92)*min(c*.52,h)*.72;
  if(ty==2)d=min(length(vec2(ax-h*.36,y)),length(vec2(x,ay-h*.36)))-h*.34;
  float fill=smoothstep(spPx,-spPx,d),edge=1.-smoothstep(.2,1.3,abs(d)/(spPx*pow(SPSS,.5)));
  vec3 cl=spPick(floor(z+ho*5.)),co=cl*edge*1.3;
  // inside: a jewel (pearl: a lit sphere; lozenge: an inner lozenge rule; clover: a centre dot)
  float inr=length(vec2(x+h*.2,y-h*.24))/max(h*.68,1e-4);
  co+=fill*(ty==0?(spCol(tc+hc)*(.2+1.15*exp(-inr*inr*3.))+.22*exp(-inr*inr*14.)):vec3(0.));
  co+=fill*(1.-float(ty==0))*(spCov(abs(d+h*.28)/spPx)*.75*cl+.32*cl);
  co*=(1.+.8*bd+.9*uB2.z+.7*uB2.x)*(1.+4.*spHat*step(hc,.34));
  float rail=spCov(abs(ay-h)/spPx)*.75*(1.+1.3*uB2.w);
  co+=rail*spCol(tc);
#if HD>=1
  // a chain of seed pearls riding each rule, and tiny dots in every interval
  float N2=max(20.,floor(circ/max(.0042,3.2*spPx))),cu2=X/TAU*N2,x2=(fract(cu2+.5)-.5)*circ/N2;
  float d2=length(vec2(x2,ay-h))-max(.0011,.7*spPx);
  co+=(1.-smoothstep(-spPx*.6,spPx*.6,d2))*cl*(.8+1.4*spBand(6.));
#endif
  return vec4(co*fm,fm*max(fill*.9,step(ay,h)*.28));
}
// one zone: two families (the second where the pixels allow), each drawn as two strands. J = screen derivatives of
// the zone coordinates (dv/dx, dv/dy, dX/dx, dX/dy); each family supplies its analytic partials du/dv, du/dX.
vec3 spZone(SpG g,vec4 J){
  float z=float(g.zi),sd=g.sd;
  float h1=spH(sd,z*7.31+2.2),h2=spH(sd,z*3.77+5.9),h3=spH(sd,z*1.93+8.3),h4=spH(sd,z*6.11+.4);
  // (v19) finer pitch at every tier; Native and above may run down to ~3 px and scale with the detail level
  float sp0=.0046*g.ds/pow(max(spDt,1.),.7),sp=max(sp0,SPFL*spPx);
  int t1=int(h1*4.999),t2=int(mod(float(t1)+1.+floor(h2*4.),5.));   // 0 woven, 1 lace, 2 knurl, 3 rope, 4 rose engine
  float N=clamp(floor(g.wid/sp),3.,HD>=1?240.:64.);
  float n1=clamp(floor(g.circ/max(g.wid*(1.4+2.6*h2),1e-4)),2.,48.),n2=mix(n1+1.,n1*2.,step(h3,.5));
  float bd=spBand(g.band),midE=.5*(uB1.z+uB1.w)+.4*(uB2.x+uB2.y);   // (v21) the mids move colour through every zone
  float w2=smoothstep(2.1,3.4,sp0/spPx);   // a second family only when the pixels allow
  float G=1.+step(.5,h4);
  float phA=G*g.psA+h3*TAU,phB=-G*g.psB+h1*TAU;
  vec3 o=vec3(0.);float cs=0.;
  float v=g.v,X=g.X,sv=sin(PI*v),cv=PI*cos(PI*v);
  float Al=.5+.45*bd,s=(v-.5)/max(.5*Al,1e-4),sc=clamp(s,-.9999,.9999),al=asin(sc),sq1=sqrt(max(1.-sc*sc,1e-4));
  float a0k=floor(g.circ/max(3.2*sp,1e-4))/TAU,Nk=max(1.,floor(N*.4)),out1=step(1.,abs(s));
  // An unresolved second family has zero weight for both strands.
  for(int k=SPK0;k<4;k++){
    if(k==2 && w2<=0.)break;
    int f=k/2,st=k-2*f;
    float ff=float(f),stf=float(st),sg=1.-2.*stf;
    int ty=f==1?t2:t1;
    float n=mix(n1,n2,ff),lcf=float(ty==1),kn=float(ty==2),rs=float(ty==4),wv=float(ty==0),rp=float(ty==3)+rs;
    float I=mix(1.25,.9*w2,ff)*(1.-.18*stf)*g.fade*(1.-lcf*out1);
    float M=max(5.,floor(g.circ/max(n*2.4*sp,1e-4))),kl=M/TAU,ul=(mix(al,PI-al,stf)-n*X-phA)*kl;
    // rope and the rose-engine barleycorn share the twisted formula (the barleycorn flips phase every line)
    float A=wv*(.1+.18*bd+.12*midE)+kn*(.08+.2*bd+.1*midE)+(rp-rs)*(.05+.13*bd+.08*midE)+rs*(.42+.3*bd)/N;   // (v21) the mids make the weave dance
    float a0=kn*a0k,Nn=mix(N,sg*Nk,kn),ph=mix(phA,mix(phA,phB,stf),wv+rp),c=((rp-rs)*TAU+rs*PI*N)*sg;
    float aa=n*X+ph+c*v,sa=sin(aa),ca=cos(aa),E=rp+(kn-wv)*sv,Ed=(kn-wv)*cv,ug=a0*X+Nn*(v+A*E*sa);
    float lf=g.lt*(1.-ff);   // latent image: the main family shifts half a line inside the mask
    float u=mix(ug,ul,lcf)+(.14+.36*min(spLA,1.))*lf;   // the shift grows as the image surfaces
    float fv=mix(Nn*(1.+A*(Ed*sa+E*ca*c)),sg*kl/max(.5*Al*sq1,1e-4),lcf);
    float fX=mix(a0+Nn*A*E*ca*n,-n*kl,lcf);
    float t=g.toff+sg*spInkShift+stf*.09+ff*.3+mix(mix(ug*.004,v*.15,kn),.12*sin(ul*TAU/M),lcf)+.11*midE;
    float pitch=length(fv*J.xy+fX*J.zw);
    float cv2=spLine(u,pitch);
#if HD>=1
    // The zone already has subpixel samples. Keep a crisp cut through each broad stroke
    // and let crowded strands settle to darker ink as they approach the pixel limit.
    float across=(fract(u+.5)-.5)/max(pitch,1e-5);
    float shoulder=smoothstep(-.48,.48,sg*across/max(spLW,1.));
    cv2*=mix(1.,mix(1.18,.38,shoulder)*(1.-.52*smoothstep(.27,.61,pitch)),spFine);
#endif
    float gg=smoothstep(.56,1.,cos(3.*X-spHp+floor(u+.5)*2.39996));
    float la=lf*spLA;
    cs+=cv2*min(I,1.);cv2*=I*(1.+.9*la);
    o+=cv2*mix(spCol(t+g.cy*sin(X+uP3.y*TAU)),spc4*1.2+.08,.6*min(la,1.))*(1.+spHat*4.85*gg);
  }
  o/=max(1.,.4+.6*cs);   // crossings stay saturated instead of adding up to white
  o*=1.+.5*bd+.42*uP2.w+.8*spHat+.24*midE+.38*uB1.x;   // (v19) each zone's light follows its own band; the snare, hats and vocal range light every zone
  // (v19) hairlines: a family three times finer in the gaps between the main lines (it arrives with the pixels: zoom in, or
  // run a higher tier, and new lines appear between the old ones instead of the same lines getting wider)
  float ht=1.-.7*min(cs,1.),h5=fract(h1*3.7+h2);
  o=mix(o,spCol(g.toff+.02)*min(g.fade,1.)*(.55+.45*bd+1.3*uB2.z+1.1*uB2.w+.5*uB2.x+.5*uB2.y)*(1.+1.6*uP2.w+2.6*spHat),spFL(v,X,N*3.,2.*n1+floor(h5*5.),.025+.05*h5,phA*2.+h3*TAU,0.,J)*ht*.6);
  {float h9=spFL(v,X,N*9.,3.*n1+2.+floor(h5*7.),.012+.02*h5,-phA*3.+h2*TAU,(h5-.5)*2.,J);
   o=mix(o,spCol(g.toff+.3)*min(g.fade,1.)*(.5+.5*bd+uB2.w+.8*uB2.z+2.*spHat),h9*ht*.5);}
#if HD>=1
  // (v19) extra guilloche families, alternating light and ink so they enrich the zone and never wash it out
  for(int k=SPK0;k<SPNF;k++){
    float fk=float(k),hk=spH(sd+fk*.17,z*2.+fk*1.3),odd=step(.5,mod(fk,3.));   // two of every three families are dark ink
    float Ni=N*(2.1+fk*.62+.7*hk),ni=floor(n1*(.5+1.5*hk))+fk+1.,Ai=.018+.06*fract(hk*5.3)/(1.+.4*fk),ci=(.7+fk*.5)*(hk<.5?-1.:1.);
    float li=spFL(v,X,Ni,ni,Ai,(fk+1.)*(1.-2.*odd)*phA+hk*TAU,ci,J);
    o=mix(mix(o,spCol(g.toff+.03*hk)*min(g.fade,1.),li*ht*.55),o*(1.-li*.78),odd);
  }
#endif
  // (v19) the ornament row
  if(g.fade>.02){
    vec4 orn=spOrn(g.v,g.X,g.wid,g.circ,z,sd,bd,g.toff);
    o=o*(1.-orn.a)+orn.rgb*min(g.fade,1.);
  }
  return o;
}
// (v18) one spirograph pen: a braided rose curve around a medallion (two strands, opposite phase). rho/a/A in radii, px = radii per pixel
vec2 spPen(float rho,float th,float a,float A,float n,float ph,float px,float wp){
  float ag=n*th+ph,s=sin(ag),dr=A*n*cos(ag)/max(rho,.12);
  float d=min(abs(rho-a-A*s),abs(rho-a+A*s))/max(px*sqrt(1.+dr*dr),1e-5);
  float rail=1.-smoothstep(.45,1.25,abs(d-wp)),mid=(1.-smoothstep(.3,1.,d))*step(2.4,wp);
  return vec2(max(rail,mid*.8),1.-smoothstep(wp+.9,wp+1.9,d));   // (v20: rails and a centre hairline, dark ink under the whole ribbon)
}
// double line with a bead chain between; dy in screen units, f = bead phase (beads at integers), pitch in screen units,
// Ll = light direction in the separator's (along, across) frame: the beads are lit little spheres
float spSep(float dy,float f,float pitch,float o,vec2 Ll){
  float l=spCov(abs(abs(dy)-o)/spPx);
  float br=max(.0019,.79*spPx)*(1.+.86*spBand(6.));
  vec2 bo=vec2((fract(f+.5)-.5)*pitch,dy)/br;float b=length(bo);
  float sh=.4+.9*max(dot(vec3(bo,sqrt(max(1.-b*b,0.))),vec3(Ll*.75,.66)),0.);
#if HD>=1
  // A recessed groove around each pearl only where its diameter spans several pixels.
  float resolved=spFine*smoothstep(2.2,4.4,br/(spPx*SPSS));
  float groove=1.-smoothstep(.12,.96,abs(b-.71)*br/(spPx*SPSS));
  float glint=1.-smoothstep(.08,.43,length(bo-Ll*.47));
  sh=mix(sh,sh*(1.-.86*groove)+1.24*glint,resolved);
#endif
  return l+(1.-smoothstep(1.-spPx*.8/br,1.+spPx*.8/br,b))*1.2*sh;
}
// zone boundary j of a medallion: wavy circle
float spBnd(float sd,float c0,int j,int Z,float th,float ps,out float base){
  float fj=float(j),fZ=float(Z),h=spH(sd,fj*3.17+.71),h2=fract(h*7.13+.31),isZ=float(j==Z),is0=float(j==0);
  base=mix(c0,1.,fj/fZ+(h-.5)*.3/fZ*(1.-isZ-is0));
  float bdj=spBand(clamp(fj*1.6,0.,7.));   // (v18) the ring lifts and flares with its band
  float m=floor(mix(4.+h2*16.,14.+h2*22.,isZ));
  float amp=mix((.006+.014*h)*(1.-.4*is0),.011,isZ);
  return base+amp*(1.+2.5*bdj)*sin(m*th+(1.-2.*mod(fj,2.))*ps+h*TAU)+.04*bdj*(1.-isZ);
}
// medallion geometry: draws ring separators and spectrum teeth; returns the zone the pixel lies in through g
// (g.zi<0: the hub, where g.wid carries the emblem radius) and the microtext ring coordinates through mt
vec3 spMedGeo(vec2 q,float th,float R,float sd,float dir,float halo,float hubK,out SpG g,out float occ,out vec3 mt,out vec4 rs,out vec3 rc){
  g=spG0();mt=vec3(0.,-1.,1.);
  float r=length(q)+1e-5,rho0=r/max(R,1e-4);
  float kb=spKa*exp(-pow((rho0-spKr)/.1,2.));
  float rho=rho0-.065*kb,R0=R/max(spPump,1e-4);
  float Rz=min(R0,R0*.00093*uRes.y*uP1.w);   // ring count follows the medallion's size in pixels at the realm camera (v13: not the user zoom, so zooming never re-partitions the rings)
  // (v19) one more ring on the big medallions at every tier, and more again from Native up
  int Z=2+int(step(.055,Rz)+step(.1,Rz)+step(.2,Rz)*floor(spH(sd,5.1)*1.999)+step(.26,Rz)+min(float(HD),3.)*step(.14,Rz)+step(4.5,float(HD))*step(.2,Rz)+.5);
  float psA=uP1.x*dir,c0=mix(.19+.09*spH(sd,1.37),.54+.05*spH(sd,1.37),hubK);
  float cl=0.,cu=halo,bl=0.,bu=halo;int zi=Z;
  for(int j=SPK0;j<11;j++){
    if(j>Z)break;
    cu=spBnd(sd,c0,j,Z,th,psA,bu);
    if(rho<cu){zi=j-1;break;}
    cl=cu;bl=bu;
  }
  float isH=float(zi<0),isR=float(zi==Z);
  cu=mix(cu,halo,isR);bu=mix(bu,halo,isR);
  occ=1.-isR;
  float kl=1.+3.4*kb;
  // ring separator: the nearer boundary (distance in screen units from the radial distance)
  float up=float(zi<0||(zi<Z&&cu-rho<rho-cl)),c=mix(cl,cu,up),base=mix(bl,bu,up);int j=zi+int(up);
  float isZ=float(j==Z),dy=(rho-c)*R,Nb=floor(TAU*base*R0/max(.0105,4.5*spPx*SPQ));
  rs=vec4(dy,(th*Nb-psA)/TAU,TAU*base*R/max(Nb,1.),max(mix(.0027,.0042,isZ),1.38*spPx));
  float l=isZ*spCov(abs(abs(dy)-max(.0085,3.*spPx))/spPx)*.8;
  float ci=mod(float(j)+floor(spH(sd,9.7)*5.),5.);   // each ring takes one palette colour
  vec4 cw=vec4(equal(vec4(ci),vec4(0,1,2,3)));
  rc=mix(spc0*cw.x+spc1*cw.y+spc2*cw.z+spc3*cw.w+spc4*float(ci>3.5),vec3(1.),.29);
  rc=mix(rc,mix(vec3(1.,.64,.14),vec3(1.,.12,.32),.35*sin(th*4.+uP1.x)),.42*uP2.w)*1.43*(1.+2.8*uP2.w+.6*spHat);   // (v21) the snare: a gold-ruby flare
  vec3 o=rc*l;
  // (v21) the kick: a gold crest riding out across the rings
  {float kd2=(rho0-spKr)/.036;o+=spKa*exp(-kd2*kd2)*(1.-isR)*(1.-isH)*mix(vec3(1.,.66,.14),spCol(th/TAU+uP3.y),.42)*(.75+.55*smoothstep(.2,.8,kb));}
  float D=max(cu-cl,1e-3),v=(rho-cl)/D;
  // outside the rim: engraved teeth whose length is the spectrum (bass at the top, treble at the bottom, mirrored),
  // then a microtext ring, then a halo zone that fades out
  float tb=spBand(abs(th)/PI*7.),tN=floor(TAU*R0/max(.0062,3.6*spPx*SPQ)),td=(rho-cl)*R,tl0=.013+.014*spec(abs(th)/PI*.9+.05)+R*.2*tb;   // (v18) the crown of teeth is a real equaliser
  float tl=spLine(tN*th/TAU,tN/TAU/r*spPx)*smoothstep(tl0+.003,tl0,td)*smoothstep(.007,.011,td);
  o+=isR*tl*mix(spc1,spc4,tb)*(.6+1.2*tb+.5*uB2.z);
  float mh=max(.0105,.026*R0),mr=.03+.006*step(.2,R0);
  if(isR>.5&&R0>.12){float nc=max(10.,floor(TAU*(R0+mr)/(mh*.667)/10.)*10.);mt=vec3(fract(th/TAU+.5)*nc*mh*.667,td-mr,mh);}
  float fade=mix(1.-isH,step(1.01,halo)*pow(max(1.-v,0.),1.6)*.55,isR);
  // the medallion plate is a shallow dome lit from the upper left
  float dome=.6+.55*dot(normalize(vec3(q/max(R,1e-4)*.5,1.)),vec3(-.48,.6,.64));
  // latent image hidden in the zones (by seed): a five-point star or a ring of eight discs
  float li=step(.5,spH(sd,8.8)),an=mix(TAU/5.,TAU/8.,li),aa=mod(th-PI*.5+an*.5,an)-an*.5;
  vec2 s2=rho0*vec2(cos(aa),abs(sin(aa)))-vec2(mix(.9,.68,li),0.);
  float ld=mix(s2.x*.3777+s2.y*.926,length(s2)-.15,li);
  g.lt=smoothstep(spPx/R,-spPx/R,ld)*(1.-isR);
  g.v=v;g.X=th;g.wid=mix((bu-bl)*R0,c0*R*.97,isH);g.circ=TAU*(bu+bl)*.5*R0;g.band=mix(clamp(float(zi)*1.6+1.,1.,7.),7.,isR);
  g.toff=float(zi)*.2+spH(sd,9.7);g.psA=psA;g.psB=uP1.y*dir;g.fade=fade*kl*dome;g.cy=.17;g.zi=zi;g.sd=sd;
  rc*=kl*mix(1.,dome,occ);
  // (v18) the spirograph pens: three neon braids drawn over the engraving, one per register (bass: few fat lobes, mids:
  // a tighter star, highs: a fine fast crown), plus a burst of spokes from the hub on the snare
  float pb=spBand(1.),pm=spBand(3.),ph=spBand(6.),px=pow(SPSS,.5)*spPx/max(R,1e-4),sn=uP2.w,hp1=spH(sd,12.7),hp2=spH(sd,14.1),dfp=fract(uP5.x);
  float pk=(1.-isH)*smoothstep(1.34,1.1,rho0)*step(.09,R);
  vec2 p1=spPen(rho0,th,.66+.06*pb,.02+.24*pb+.05*dfp,3.+floor(hp1*4.),psA*.6+hp1*TAU,px,1.6+3.4*pb);
  vec2 p2=spPen(rho0,th,.72,.015+.17*pm+.04*dfp,7.+2.*floor(hp2*4.),-uP1.y*dir+hp2*TAU,px,1.3+2.4*pm);
  vec2 p3=spPen(rho0,th,.92,.008+.09*ph+.03*dfp,17.+3.*floor(hp1*5.),psA*2.3,px,1.+1.4*ph);
  float nS=floor(8.+hp2*9.),aS=(fract(nS*th/TAU+psA*.3+.5)-.5)/nS*TAU*rho0;
  float spoke=(1.-smoothstep(.8,2.,abs(aS)/px))*smoothstep(mix(.5,1.2,1.-sn*sn),.3,rho0)*smoothstep(.0,.25,rho0-c0);
  // composited back to front: each pen has an ink outline, so it reads on top of the engraving without washing it out
  float g1=.4+.75*pb,g2=.36+.75*pm,g3=.3+.85*ph;   // (at rest they recede)
  vec3 pc=spc4*1.5*p1.x*g1;float ps=p1.y*g1;
  pc=pc*(1.-p2.y*g2)+spc1*1.5*p2.x*g2;ps=1.-(1.-ps)*(1.-p2.y*g2);
  pc=pc*(1.-p3.y*g3)+spc3*1.55*p3.x*g3;ps=1.-(1.-ps)*(1.-p3.y*g3);
  spPC=pc*pk+spoke*sn*2.1*mix(spc2,vec3(1.,.7,.2),.45)*pk;spPS=clamp(ps,0.,1.)*pk*.82;
#if HD>=1
  // (v19) a whole set of fine spirograph pens: thin rose curves laid as opaque ink, one palette hue each (every third pen is
  // dark), on its own band. Total pen coverage is capped so they never fill the medallion, and each is resolved at sub-pixel taps.
  float tpx=px*.82,pT=spPx/max(R,1e-4);
  for(int k=SPK0;k<SPNP;k++){
    float fk=float(k),hk=spH(sd+fk*.13,fk*2.3+4.1),bp=spBand(mod(fk*1.7,8.)),aP=.34+.58*fract(hk*3.17+fk*.37),nP=5.+floor(hk*13.)*(1.+floor(fk*.34));
    float aA=.012+.07*fract(hk*9.1)+.16*bp*fract(hk*5.7),pPh=(mod(fk,2.)*2.-1.)*psA*(.7+fk*.25)+hk*TAU,cvP=0.;
    for(int t=SPK0;t<SPNT;t++){
      float ft=float(t)+.5;
      cvP+=spPen(rho0+(fract(ft*.7548)-.5)*pT,th+(fract(ft*.5698)-.5)*pT/max(rho0,.08),aP,aA,nP,pPh,tpx*1.6,0.).x;
    }
    float al=cvP/float(SPNT)*pk*(.42+.38*bp)*(1.-smoothstep(.26,.5,spPS));
    vec3 cP=step(mod(fk,3.),1.5)*spPick(floor(hk*5.))*(.85+.9*bp);
    spPC=spPC*(1.-al)+cP*al;spPS=1.-(1.-spPS)*(1.-al);
  }
#endif
  return o*kl*mix(1.,dome,occ);
}
// (v19) the boss the emblem sits on: engine-turned sunburst rays and rose rings, in the dark parts only
vec3 spBoss(vec2 e,float th,float pu,float sd,float fl){
  float r=length(e)+1e-4;vec2 er=e/r;vec4 Jr=vec4(er*pu,vec2(-er.y,er.x)*pu/r);
  float hs=spH(sd,3.9),Nr=floor(5.+hs*4.)*24.,Rn=floor(4.+hs*5.);
  // two counter-wound spirals crossing in an engine-turned lattice, and lobed rose rings over them
  float s1=.26+.1*hs,u1=th/TAU+s1*r,u2=th/TAU-s1*r+uP1.x*.02;
  float ra=spHair(Nr*u1,Nr*length(Jr.zw/TAU+s1*Jr.xy))+spHair(Nr*u2,Nr*length(Jr.zw/TAU-s1*Jr.xy));
  float ri=spFL(r,th,20.,Rn*2.,.016+.02*hs,-uP1.y,0.,Jr);
  vec3 o=(ra*mix(spc3,spc4,.3)*.2+ri*mix(spc2,spc1,.5)*.2);
#if HD>=1
  // Two fine rules inside the existing bezel with short engine cuts.
  // The tooth spacing is tied to the boss, so a zoom never changes the tooth count.
  float rim=smoothstep(.827,.838,r)*(1.-smoothstep(.864,.875,r));
  float cuts=spHair(Nr*th/TAU+6.*r,Nr*pu/(TAU*max(r,.2)));
  float rules=spCov(abs(abs(r-.851)-.017)/pu);
  vec3 bezel=spFine*smoothstep(52.,125.,1./(pu*SPSS))*
      (mix(spc3,spc1,.5+.5*sin(3.*th+uP1.x))*cuts*rim*.7+spc4*rules*.58);
  for(int k=SPK0;k<SPNF+2;k++){
    float fk=float(k),hk=spH(sd+fk,fk+1.3);
    float rk=spFL(r,th,20.*(2.+fk*1.1),Rn*(fk+2.),.0035/(1.+.5*fk),(mod(fk,2.)*2.-1.)*uP1.x*(.4+fk*.2)+hk*TAU,0.,Jr);
    o+=rk*spCol(hk+fk*.17)*.11;
  }
#endif
  return
#if HD>=1
      bezel+
#endif
      o*max(smoothstep(.885,.915,r),fl)*(1.+3.*fl*(1.-smoothstep(.885,.915,r)))*(1.+.9*uO1.x+.8*uB1.x+.9*uB2.z+.8*uO2.w);   // only the band outside the disc: the disc stays black
  // (v22) except under a fold (fl): there the disc is engraved too, so mirrored hubs never pair up as dark pupils
}
// (v22) THE HUB EMBLEMS are three engraved 3D models: a sun, a globe and a star. Each returns premultiplied ink and
// coverage for a point in its own units (orthographic, camera on +Z), with free pose and live arguments; the scene
// places them in the medallion hubs and the flower hearts, drives them with the music and colours them from its palette.
// Each model has one call site in realm(). The pasted model blocks are kept as delivered (see the README for any edit).
// --- sun model begin
const float asnTau = 6.28318530718;
struct AsnPose { float yaw, pitch, roll; vec2 bob; float scale; };
struct AsnLook { vec3 body, inner, corona, paper; float gold, weight; };
struct AsnLive {
  float time, open, flare, eclipse, nova, spin, arcs;
  vec4 spectrumLo, spectrumHi;
  float bass, kick, snare, hats;
};

mat3 asnX(float a) { float c=cos(a), s=sin(a); return mat3(1,0,0, 0,c,s, 0,-s,c); }
mat3 asnY(float a) { float c=cos(a), s=sin(a); return mat3(c,0,-s, 0,1,0, s,0,c); }
mat3 asnZ(float a) { float c=cos(a), s=sin(a); return mat3(c,s,0, -s,c,0, 0,0,1); }
float asnRule(float distancePx, float width) {
  float outer=.55+.5*width;
  float a=clamp((outer-abs(distancePx))/min(outer,1.),0.,1.);
  return a*a*(3.-2.*a);
}
float asnLines(float index, float footprint, float weight) {
  float f=max(footprint,.00001);
  return asnRule((fract(index+.5)-.5)/f,weight)*(1.-smoothstep(.24,.42,f));
}
float asnSpectrum(float u, vec4 lo, vec4 hi) {
  float f=fract(u)*8.;
  vec4 a=abs(f-vec4(0,1,2,3)), b=abs(f-vec4(4,5,6,7));
  return dot(lo,max(1.-min(a,8.-a),0.))+dot(hi,max(1.-min(b,8.-b),0.));
}
void asnCell(vec3 v,float frequency,out vec3 axis,out float wall) {
  vec3 a=abs(v), signs=mix(vec3(-1),vec3(1),step(vec3(0),v));
  const float phi=1.61803399;
  vec3 A=vec3(0,1,phi),B=A.yzx,C=A.zxy;
  vec3 sides=(a+ .38196601*a.yzx)*.93417236;
  float best=max(sides.x,max(sides.y,sides.z));
  float side=step(dot(a,vec3(.57735027)),best);
  float sx=side*step(best,sides.x),sy=(side-sx)*step(best,sides.y),sz=side-sx-sy;
  vec3 S=C*sx+B*sy+A*sz;
  vec3 T=S*(vec3(1)-2.*vec3(sy,sz,sx));
  vec3 U=mix(A,S,side),V=mix(B,T,side),W=mix(C,B*sx+A*sy+C*sz,side);
  vec3 normal=normalize(U+V+W);
  vec3 p=a*(dot(normal,U)/dot(normal,a))-U;
  vec3 e=V-U,h=W-U;
  vec2 st=vec2(dot(p,e)-.5*dot(p,h),dot(p,h)-.5*dot(p,e));
  vec3 bary=vec3(3.-st.x-st.y,st)*(frequency/3.);
  vec3 cell=floor(bary+.5), delta=bary-cell, ad=abs(delta);
  float mx=step(max(ad.y,ad.z),ad.x),my=(1.-mx)*step(ad.z,ad.y);
  cell-=vec3(mx,my,1.-mx-my)*(dot(cell,vec3(1))-frequency);
  delta=bary-cell;
  float hex=max(delta.x,max(delta.y,delta.z))-min(delta.x,min(delta.y,delta.z));
  wall=mix(hex,length(delta)*1.33,.35);
  axis=normalize((U*cell.x+V*cell.y+W*cell.z)*signs);
}
float asnPitch(vec3 grad,vec3 n,float pixel) {
	return max(.0001,pixel*length(grad.xy-grad.z*n.xy/max(.10,n.z)));
}
vec2 asnFibre(float phase,float pitch,float weight,float aa){
	float cut=asnLines(phase,pitch,.94*weight);
	float split=asnLines(phase+.5,pitch,.78*weight)*smoothstep(360.,690.,2./aa);
	return vec2(max(cut,split*.84),asnLines(phase+.22,pitch,.83*weight));
}
vec2 asnFireCuts(vec2 q,mat3 body,AsnLive live,float rad,float aa,float weight) {
	float time=live.time*(.13+.22*live.spin);
	mat3 cage=body*asnZ(.87)*asnY(-1.8*time-live.snare)*asnX(.48);
	float rr=.84*rad,z2=rr*rr-dot(q,q),depth=-3.;
	mat3 map=cage/rr;
	vec3 p=vec3(0);bool blade=false;
	if(z2>0.){
		for(int j=0;j<2;++j){
			float z=(2.*float(j)-1.)*sqrt(z2);
			vec3 v=vec3(q,z)*map;
			float lane=3.*atan(v.z,v.x+.000001)/asnTau+.89*v.y+.14*sin(3.*v.x+.3*time);
			if(abs(fract(lane+.5)-.5)<.39){p=v;depth=z;}
		}
	}
	mat3 axle=body*asnZ(.63);
	for(int j=0;j<3;++j){
		float k=float(j);
		mat3 frame=axle*asnY(1.37*time+2.094*k)*asnX(.56+.18*k);
		vec3 c=body*vec3(.073,-.045,.024)+frame*vec3(.084,.038*k-.032,0);
		vec3 dims=vec3(.099+.012*k,.291-.022*k,.077)*(2.*rad);
		mat3 m=mat3(frame[0]/dims.x,frame[1]/dims.y,frame[2]/dims.z);
		vec3 o=(vec3(q,0)-c)*m,v=vec3(0,0,1)*m;
		float A=dot(v,v),B=dot(o,v),D=B*B-A*(dot(o,o)-1.);
		if(D>0.){
			float z=(sqrt(D)-B)/A;
			if(z>depth){p=o+z*v;map=m;depth=z;blade=true;}
		}
	}
	if(depth< -2.)return vec2(0);
	vec3 grad;float phase;
	if(blade){
		float bend=5.*p.y+time*.23;
		phase=5.4*p.x+1.3*p.y+.61*sin(bend);
		grad=vec3(5.4,1.3+3.05*cos(bend),0);
	}else{
		float bend=3.*p.x+.3*time;
		phase=15.*atan(p.z,p.x+.000001)/asnTau+4.45*p.y+.7*sin(bend)+.19*sin(7.*p.y-time*.5);
		grad=15.*vec3(-p.z,0,p.x)/(asnTau*max(.025,dot(p.xz,p.xz)))+vec3(2.1*cos(bend),4.45+1.33*cos(7.*p.y-time*.5),0);
	}
	vec3 n=normalize(map*p);
	return asnFibre(phase,asnPitch(map*grad,n*sign(n.z),aa),weight,aa);
}

struct AsnPrint { vec4 ink; float z; };
void asnLay(inout AsnPrint sheet,float z,float cover,vec3 ink) {
  if(cover>.001 && z>=sheet.z) {
	sheet.ink=vec4(ink*cover,cover)+sheet.ink*(1.-cover);
	sheet.z=z;
  }
}
float asnIncise(float d,float pen,float detail,float weight){
	float stripe=asnRule(abs(d)-.19*pen,.78*weight)*smoothstep(3.2,5.9,pen);
	float edges=asnRule(abs(d)-.36*pen,.72*weight)*smoothstep(8.5,13.,pen);
	return max(stripe,edges)*detail;
}
struct AsnArch {vec2 arc; float distancePx,pen,z,cover,id;};
void asnRibbon(vec2 q,vec3 u,vec3 v,float base,float wide,float high,float id,
		float strength,float weight,AsnLive live,float aa,float design,float baseZ,inout AsnArch nearArc,inout AsnArch farArc) {
	vec3 h=cross(u,v);float twist=.70*sin(.36*live.time+id);
	vec2 offsets=vec2(-1.,1.)*(.041+.009*live.flare);
	vec3 du=u*.64+h*twist,dv=v*.81-h*.78;
	vec2 ux=u.x*wide+offsets*du.x,uy=u.y*wide+offsets*du.y;
	vec2 vx=v.x*high+offsets*dv.x,vy=v.y*high+offsets*dv.y;
	vec2 s=q-v.xy*base,det=ux*vy-uy*vx;
	vec2 gu=ux*ux+uy*uy,gv=vx*vx+vy*vy;
	vec2 phase0=.5*atan(2.*(ux*vx+uy*vy),gu-gv+vec2(.0000001));
	vec2 co=cos(phase0),si=sin(phase0);
	vec2 ex=ux*co+vx*si,ey=uy*co+vy*si,bx=vx*co-ux*si,by=vy*co-uy*si;
	vec2 major=sqrt(ex*ex+ey*ey),minor=max(vec2(.00001),sqrt(bx*bx+by*by));
	vec2 X=(s.x*ex+s.y*ey)/major,Y=(s.x*bx+s.y*by)/minor;
	vec2 c=clamp(abs(X)/major,0.,1.),b=sqrt(max(vec2(0),1.-c*c));
	vec2 tx=-major*b,ty=minor*c,rx=major*c-abs(X),ry=minor*b-abs(Y);
	vec2 dt=clamp(-(rx*tx+ry*ty)/max(vec2(.00001),tx*tx+ty*ty-rx*major*c-ry*minor*b),-.35,.35);
	vec2 nc=max(vec2(0),c-b*dt),nb=max(vec2(0),b+c*dt);
	vec2 norm=inversesqrt(max(vec2(.0001),nc*nc+nb*nb));
	c=nc*norm*sign(X);b=nb*norm*sign(Y);
	vec2 x=co*c-si*b,y=si*c+co*b;
	vec2 dx=ux*x+vx*y-s.x,dy=uy*x+vy*y-s.y;
	vec2 px=sqrt(dx*dx+dy*dy)/aa*(2.*step(vec2(1),X*X/(major*major)+Y*Y/(minor*minor))-1.);
	vec2 z=v.z*base+(u.z*wide+offsets*du.z)*x+(v.z*high+offsets*dv.z)*y;
	vec2 pen=weight*design*(2.56+.27*smoothstep(vec2(-.2),vec2(.55),z));
	vec2 keep=step(vec2(baseZ),z)*smoothstep(vec2(.0015),vec2(.016),abs(det))*smoothstep(vec2(-.075),vec2(.03),y);
	vec2 bridge=(1.-smoothstep(.5*pen+.3,.5*pen+1.3*design,abs(px)))*keep;
	int i=bridge.y>.001 && (bridge.x<.001 || z.y>z.x)?1:0;
	if(bridge[i]>.001){
		float feet=.24+.76*smoothstep(.14,.46,y[i]);
		AsnArch arc=AsnArch(vec2(x[i],y[i]),px[i],pen[i],z[i],bridge[i]*strength*feet,id);
		if(arc.z>nearArc.z){farArc=nearArc;nearArc=arc;}
		else if(arc.z>farArc.z){farArc=arc;}
	}
}
void asnOccult(vec2 q,float aa,AsnLook look,AsnLive live,inout AsnPrint sheet) {
  vec2 path=vec2(mix(-1.69,1.69,live.eclipse),.24+.08*sin(3.14*live.eclipse)),g=q-path;
  if(length(g)<.51) {
	mat2 turn=mat2(.906,.423,-.423,.906);
	vec2 size=vec2(.365,.245),v=(g*turn)/size;
	vec4 sx=vec4(1,1,-1,-1),sy=vec4(1,-1,1,-1);
	vec4 plane=(1.-v.x*sx-v.y*sy)/(1.-.24*sx+.19*sy);
	float z=min(min(plane.x,plane.y),min(plane.z,plane.w));
	if(z>0.) {
	  vec2 facet=sign(v-z*vec2(.24,-.19));
	  float pitch=mix(1.2,3.7,smoothstep(90.,270.,2./aa));
	  float hatch=asnLines(pitch*dot(v,vec2(1.+.5*facet.x,facet.y)),aa*5.*pitch,look.weight);
	  float seam=asnRule(min(abs(v.x-.24*z),abs(v.y+.19*z))*.27/aa,.83);
	  asnLay(sheet,.76+.21*z,1.,mix(look.paper,look.corona,max(.43*hatch,.68*seam)));
	}
	vec2 p=g*turn/vec2(.419,.26);
	float a=atan(p.y,p.x+.000001),t=floor(23.*a/asnTau+.5)*asnTau/23.;
	float ring=asnRule((length(p)-1.)*.27/aa,.65);
	float bead=asnRule(length(p-vec2(cos(t),sin(t)))*.29/aa,1.9);
	asnLay(sheet,.76+.24*sin(a),max(.35*ring,bead),look.corona);
	vec2 dir=normalize(-path),k=abs((dir*turn)/size);
	vec2 gem=g-dir/(k.x+k.y);
	float kite=abs(gem.x)*.66+abs(gem.y)*1.08;
	float star=asnRule(min(abs(gem.y+.23*gem.x),abs(gem.x-.31*gem.y))/aa,1.2);
	float shine=max(1.-smoothstep(.023-aa,.023+aa,kite),star*(1.-smoothstep(.019,.092,length(gem))));
	asnLay(sheet,2.,shine,vec3(7.8,5.8,2.8));
  }
}
vec4 asnStamp(vec2 q,float r,float a,float aa,AsnPose pose,AsnLook look,AsnLive live) {
  float rot=.25*pose.roll+.18*sin(pose.yaw)+live.time*.075+.11*live.kick+.075*live.snare;
  float y=max(0.,(r-.39)/.67);
  // 5 Dec: the small sun's seven rays live the same way as the large sun's (see asnSun): bass curl and length, a ripple running
  // out along each ray, a ray now and then easing its curl back or forking at the tip, the tips flickering with the hats
  float ang=a-rot-(.43+.15*live.hats+.2*live.bass)*y*y;
  float index=(ang+.105*sin(3.*ang+.7)+.065*cos(2.*ang))*7./asnTau;
  float id=floor(index+.5);
  float rh=fract(sin(mod(id,7.)*12.9898+5.7)*43758.5453),cyc=fract(spFl*2.+rh);
  float turnR=step(rh,.34)*smoothstep(0.,.08,cyc)*(1.-smoothstep(.22,.3,cyc));
  float forkR=step(.74,rh)*smoothstep(.45,.53,cyc)*(1.-smoothstep(.68,.76,cyc));
  float flk=live.hats*(.5+.5*sin(spHp*2.+rh*37.));
  float len=.974+.10*(.5+.5*cos(id*asnTau*3./7.+.65))+.09*live.bass+.06*flk+.05*live.open;
  float along=clamp((r-.385)/(len-.385),0.,1.);
  float w=(.27+.036*cos(id*asnTau/7.))*pow(1.-along,.76);
  float xs=fract(index+.5)-.5+(.05+.03*live.bass+.03*live.open)*sin(along*5.-spFl*asnTau*3.+id)*sin(3.14*along)-turnR*.3*y*y;
  float dist=(abs(xs)-w)*max(.24,r)*.84;
  if(forkR>.001&&along>.5)dist=min(dist,(abs(xs-forkR*.26*smoothstep(.5,.98,along))-w*(.7-.45*smoothstep(.55,1.,along)))*max(.24,r)*.84);
  float pen=max(aa*.55,.001);
  float flame=(1.-smoothstep(-pen,pen,dist))*(1.-smoothstep(len-aa*.48,len+aa*.48,r))*(1.+.5*flk*smoothstep(.62,.95,along));
  float limb=1.-smoothstep(.462-aa*.67,.462+aa*.67,r);
  float heat=1.-smoothstep(.13,.49,length(q*vec2(.91,1.05)));
  vec3 ember=mix(vec3(1.03,.16,.009),look.body,.10);
  vec3 inner=mix(vec3(1.24,1.11,.83),look.inner,.045);
  vec3 rays=mix(ember,vec3(1.18,.59,.035),.30+.70*(1.-along));
  rays=mix(rays,inner,.45*flk*smoothstep(.7,.98,along));   // on the hats the tips glint toward the white of the core
  return mix(vec4(rays,1)*flame,vec4(mix(ember,inner,heat),1),limb);
}
vec3 asnHub(vec3 n,mat3 body,AsnLook look,AsnLive live,float aa,float rad,float design,float detail) {
	vec3 v=n*body,axis;float wall;
	asnCell(v,2.,axis,wall);
	float clock=live.time*.21,light=dot(n,vec3(-.39,.50,.77));
	float pitch=aa/(rad*.29*max(.25,n.z));
	vec3 u=normalize(cross(axis,vec3(.38,.73,-.57))),w=cross(axis,u);
	vec2 uv=vec2(dot(v-axis,u),dot(v-axis,w))/.29;
	float life=sin(dot(axis,vec3(3.7,-4.6,2.8))-clock);
	float plate=wall+.22*uv.x+.12*sin(4.*uv.x+.64*life);
	float port=mix(.625,1.105,live.open)+.056*life+.14*(light-.40)-.16*live.open*smoothstep(.16,.8,uv.x);
	float aperture=1.-smoothstep(port-.43*pitch,port+.43*pitch,plate);
	float weight=look.weight,pen=weight*design;
	vec3 copper=look.body*(.48+.50*smoothstep(-.15,.78,light));
	float bevel=asnRule((plate-port-.11)/pitch,2.5*pen);
	float outer=asnRule((plate-1.02-.11*uv.x)/pitch,2.55*pen);
	vec3 metal=mix(look.paper,copper,max(bevel,outer*.74));
	if(detail>0. && aperture<1.){
		float bend=.38*uv.y*uv.y-.14*uv.x*uv.y;
		float groove=4.6*(uv.x+bend)+.32*sin(3.*uv.y+life);
		vec3 grad=(1.-.14*uv.y)*u+(.76*uv.y-.14*uv.x+.21*cos(3.*uv.y+life))*w;
		float fp=asnPitch(body*grad,n,aa/(rad*.29))*4.6;
		float cut=asnLines(groove,fp,.85*weight);
		float crossCut=asnLines(4.0*(uv.y-.29*uv.x*uv.x),asnPitch(body*(w-.58*uv.x*u),n,aa/(rad*.29))*4.,.72*weight);
		cut=max(cut,crossCut*smoothstep(.22,.80,1.-n.z));
		float pores=sin(16.*uv.x+1.3*sin(9.*uv.y+clock*.27))+.68*cos(17.*uv.y+.7*sin(6.*uv.x-clock*.36));
		float grain=asnRule((pores-.48)/max(.04,pitch*19.),.78)*smoothstep(415.,720.,2./aa);
		cut=max(cut,grain*.70);
		#if HD>=1
		cut=max(cut,asnLines(2.*groove+.25,fp*2.,.65*weight)*.47*smoothstep(400.,650.,2./aa));
		#endif
		float shoulder=smoothstep(.015,.21,plate-port);
		metal=mix(metal,metal*(.67+.33*cut),detail*shoulder);
		metal=mix(metal,mix(look.paper,copper*.92,cut),detail*.65*shoulder);
		float rimCut=asnRule((plate-port-.11)/pitch-.54*pen,.78*weight);
		metal=mix(metal,look.paper,rimCut*.78*detail);
		float edge=asnRule((plate-port)/pitch-.70,.90*weight);
		float face=clamp(.5+.49*(.75*uv.y-.6*uv.x),0.,1.);
		metal=mix(metal,mix(copper,look.inner,.18)*(1.08+.31*face),edge*detail);
	}
	vec2 dir=normalize(vec2(.86,.52)+.23*vec2(body[1].x,body[0].y));
	float along=dot(n.xy,dir),crosscut=dot(n.xy,vec2(-dir.y,dir.x));
	float swirl=.22*sin(3.9*along-clock)+.094*sin(6.3*along+.32*clock+1.3*crosscut);
	float warp=3.8*(asin(clamp(crosscut,-.999,.999))+swirl)+.21*body[2].z;
	float gap=abs(fract(warp+.5)-.5);
	float cutWidth=mix(.18,.068,smoothstep(-.32,.87,light))*(1.-.38*live.open);
	float nib=clamp(aa/rad*(3.8/max(.26,sqrt(max(0.,1.-crosscut*crosscut)))+2.),.008,.062);
	float fuel=smoothstep(cutWidth,cutWidth+nib,gap);
	fuel=mix(.52+.48*fuel,fuel,smoothstep(60.,103.,2./aa));
	float hot=smoothstep(-.15,.62,light+.12*live.open)*smoothstep(.05,.59-.095*live.open,n.z);
	vec3 heat=mix(look.inner,vec3(1.),.15*hot)*(.53+.65*hot);
	if(detail>0. && aperture>0.){
		vec2 cuts=asnFireCuts(n.xy*rad,body,live,rad,aa,weight);
		float under=2.*warp+.42*sin(4.4*along-1.3*crosscut+clock*.49);
		float footprint=aa/rad*(8.5/max(.28,sqrt(max(0.,1.-crosscut*crosscut)))+4.8);
		vec2 base=asnFibre(under,footprint,weight,aa);
		heat*=1.-detail*(.125+.67*max(cuts.x,.65*base.x));
		heat=mix(heat,mix(look.inner,vec3(1.),.18)*1.22,detail*max(cuts.y,base.y*.80));
		float recess=asnRule((port-plate-.06)/pitch,1.05*pen);
		heat*=1.-recess*detail*(.30+.30*smoothstep(-.45,.6,uv.x-uv.y));
	}
	vec3 stripe=mix(look.paper,copper*.61,smoothstep(.025,.09,gap));
	return mix(metal,mix(stripe,heat,fuel),aperture);
}

vec4 asnSun(vec2 q,float aa,AsnPose pose,AsnLook look,AsnLive live) {
  float scale=max(.001,pose.scale);
  q=(q-pose.bob)/scale;aa=max(aa/scale,.00001);
  float r=length(q);
  AsnPrint sheet=AsnPrint(vec4(0),-5.);
  if(r<1.135+2.*aa) {
	float a=atan(q.y,q.x+.0000001),width=2./aa;
	float design=max(.63,width/150.);
	float detail=smoothstep(175.,375.,width);
	vec4 stamp=vec4(0);
	if(width<60.)stamp=asnStamp(q,r,a,aa,pose,look,live);
	if(width>48.) {
	  look.weight=max(.01,look.weight);
	  float clock=live.time*(.13+.22*live.spin);
	  mat3 body=asnZ(pose.roll)*asnX(pose.pitch)*asnY(pose.yaw+clock);
	  float bearing=.72+pose.roll+.27*sin(.38*clock+pose.yaw);
	  float side=pow(max(0.,cos(a-bearing)),6.)*live.flare;
	  float band=asnSpectrum(a/asnTau-live.time*.011,live.spectrumLo,live.spectrumHi);
	  float sheen=1.-smoothstep(.022,.17,abs(dot(q,vec2(.82,.35))-.65*sin(live.time*.51)));
	  float foil=1.+look.gold*(.43*sheen-.075);
	  look.body*=foil;look.inner*=foil;look.corona*=foil;
	  float y=max(0.,(r-.43)/.64);
	  // 5 Dec: the rays live with the music. The bass curls them further and lengthens them; a slow ripple runs out along
	  // each one on the scene's own clock, deeper with the bass and the mids; every ray in turn, now and then, eases its curl back the other way (one in three)
	  // or puts out a fork near its tip (one in four) for a few seconds; and the hats make the tips flicker, each on its own phase
	  float ang=a-.11*clock-.13*live.kick-.074*live.snare-(.29+.14*band+.21*side+.23*live.hats+.17*live.bass)*y*y;
	  float idx=9./asnTau*(ang+.12*sin(3.*ang)+.075*sin(2.*ang+.86));
	  float fan=floor(idx+.5),x=fract(idx+.5)-.5;
	  float var=.5+.5*cos(fan*asnTau*3./9.+.65);
	  float rh=fract(sin(mod(fan,9.)*12.9898+3.1)*43758.5453),cyc=fract(spFl*2.+rh);
	  float turnR=step(rh,.34)*smoothstep(0.,.08,cyc)*(1.-smoothstep(.22,.3,cyc));
	  float forkR=step(.74,rh)*smoothstep(.45,.53,cyc)*(1.-smoothstep(.68,.76,cyc));
	  float flk=live.hats*(.5+.5*sin(spHp*2.+rh*37.));
	  float len=.77+.19*var+.065*band+.067*side+.10*live.bass+.05*flk+.04*live.open;
	  float v=clamp((r-.423)/(len-.423),0.,1.);
	  float span=(.23+.105*var)*max(.012,1.-v);
	  float d=x+(.065+.042*var+.03*live.bass+.03*live.open)*sin(fan*asnTau*2./9.+v*5.-spFl*asnTau*3.)*sin(3.14*v)-turnR*.34*y*y;
	  float fp=aa*(1.16/max(r,.27)+2.1*y);
	  float pen=look.weight*design*mix(3.05,.59,v*v);
	  float distanceToRail=(abs(d)-span*.72)/fp;
	  float dFork=(abs(d-forkR*.28*smoothstep(.5,.98,v))-span*(.5-.32*smoothstep(.55,1.,v)))/fp;
	  if(forkR>.001&&v>.5)distanceToRail=min(distanceToRail,dFork);
	  float mark=asnRule(distanceToRail,pen)*(1.+.6*flk*smoothstep(.62,.95,v));
	  float incised=.83*asnIncise(distanceToRail,pen,detail,look.weight);
	  float root=smoothstep(.39,.48,r),tip=1.-smoothstep(len-aa*1.3,len+aa*.3,r);
	  mark*=root*tip*(1.-smoothstep(.94,1.,v));
	  vec3 ink=mix(look.body,look.corona,smoothstep(.28,.49,v+.052*clamp(distanceToRail/pen,-.5,.5)));
	  ink=mix(ink,vec3(1.),.3*flk*smoothstep(.7,.98,v));   // the tips glint white on the hats
	  asnLay(sheet,-3.,mark*(.92+.08*live.hats),mix(ink,look.paper,incised));
	  float shoot=fract(idx+1.)-.5;
	  float spur=max(0.,1.-(r-.45)/(.16+.082*var+.055*live.bass));
	  float tongue=shoot+.16*(1.-spur)*sin(5.4*spur+.45*fan);
	  float flame=asnRule((abs(tongue)-.19*spur)/fp,look.weight*design*.82)*step(.001,spur);
	  asnLay(sheet,-2.95,.39*flame*root,look.body);
	  float crest=asnRule((r-(.54+.47*(1.-live.kick)))/aa,look.weight*design)*live.kick;
	  asnLay(sheet,-2.8,crest*.49*root*smoothstep(.12,.86,live.kick)*smoothstep(.07,.19,.29-abs(x)),ink);
	  float shock=r-(.50+.43*live.nova+.037*cos(3.*a-clock));
	  float wave=asnRule(shock/aa,look.weight*design*2.4);
	  asnLay(sheet,-2.55,wave*live.nova*smoothstep(-.26,.38,sin(5.*a-clock)+.4*sin(9.*a)),look.body);
	  float rad=.50+live.nova*.122;
	  if(r<rad){
		vec3 n=vec3(q,sqrt(max(0.,rad*rad-r*r)))/rad;
		asnLay(sheet,n.z*rad,1.,asnHub(n,body,look,live,aa,rad,design,detail));
	  }
	  if(live.eclipse>.025)asnOccult(q,aa,look,live,sheet);
	  AsnArch nearArc=AsnArch(vec2(0),0.,1.,-5.,0.,0.),farArc=nearArc;
	  for(int i=min(0,int(aa));i<5;++i) {
		float id=float(i);
		float longitude=id*2.39996+.32,lat=.88-.278*id;
		float horizontal=sqrt(max(.01,1.-lat*lat));
		vec3 axis=vec3(cos(longitude)*horizontal,lat,sin(longitude)*horizontal);
		vec3 u=body*normalize(cross(axis,vec3(sin(id*.93),1.,cos(id*.93)))),vAxis=body*axis;
		if(i==2) {
		  float phi=-.24+.34*sin(clock*.54);vec2 t=vec2(cos(bearing),sin(bearing));
		  vAxis=vec3(t*cos(phi),-sin(phi));
		  u=vec3(t*(sin(phi)*sin(.57))+vec2(-t.y,t.x)*cos(.57),cos(phi)*sin(.57));
		}
		float main=float(i==2),eruption=live.flare*main;
		float wide=.20+.048*cos(id*1.61)+.083*main;
		float base=sqrt(.244-wide*wide);
		float growth=.5+.5*cos(id*2.1+.40*clock);
		float height=.25+.095*growth+.070*live.arcs+.032*live.kick+.09*main;
		height=mix(height,1.047-base,eruption);
		float strength=clamp(3.+2.*live.arcs-id,0.,1.);
		vec2 extent=wide*abs(u.xy)+height*abs(vAxis.xy)+vec2(.084+3.*aa);
		if(strength>.001 && all(lessThan(abs(q-base*vAxis.xy),extent)))
		  asnRibbon(q,u,vAxis,base,wide,height,id,strength,look.weight,live,aa,design,sheet.z,nearArc,farArc);
	  }
	  for(int j=0;j<2;++j){
		AsnArch arc=farArc;
		if(j==1)arc=nearArc;
		if(arc.cover>.001){
		  float rise=arc.arc.y,p=arc.pen,d=arc.distancePx;
		  float phase=atan(rise,arc.arc.x+.000001);
		  float dash=.90+.10*sin(phase*16.-2.7*live.time+arc.id+live.hats);
		  vec2 hook=vec2(fract(phase*6.8-live.time*.06+arc.id)-.5,d/p+.04);
		  float tiny=asnRule((length(hook*vec2(1.65,1.))-.22)*p,.74)*smoothstep(-.14,.09,hook.x+.6*hook.y)
			  *smoothstep(410.,665.,2./aa)*smoothstep(.55,.93,rise);
		  float cuts=max(asnIncise(d,p,detail,look.weight),tiny*.72);
		  float stroke=asnRule(d,p)*(1.-.83*cuts);
		  vec3 crown=mix(look.inner,vec3(1.),.13)*1.14;
		  vec3 ink=mix(look.body*.81,crown,smoothstep(.1,.90,rise))*dash;
		  asnLay(sheet,arc.z,arc.cover,mix(look.paper,ink,stroke));
		}
	  }
	}
	if(width<60.)sheet.ink=mix(stamp,sheet.ink,smoothstep(48.,60.,width));
  }
  return sheet.ink;
}
// --- sun model end
// --- globe model begin
const float aglTau=6.28318530718;
struct AglPose {float yaw,pitch,roll;vec2 bob;float scale;};
struct AglLook {vec3 body,inner,corona,paper;float gold,weight;};
struct AglLive {float time,spin,tilt,ring,night,open,pulse,sparks;};
mat3 aglX(float a) { float c=cos(a), s=sin(a); return mat3(1,0,0, 0,c,s, 0,-s,c); }
mat3 aglY(float a) { float c=cos(a), s=sin(a); return mat3(c,0,-s, 0,1,0, s,0,c); }
mat3 aglZ(float a) { float c=cos(a), s=sin(a); return mat3(c,s,0, -s,c,0, 0,0,1); }
float aglRule(float distancePx, float width) {
  return 1.-smoothstep(max(0.,width*.5-.45), width*.5+.55,abs(distancePx));
}
float aglLines(float index, float footprint, float weight) {
  float f=max(footprint,.00001);
  return aglRule((fract(index+.5)-.5)/f,weight)*(1.-smoothstep(.24,.42,f));
}

struct AglPlate {float z;vec4 ink;};
void aglPrint(inout AglPlate sheet,float z,float a,vec3 colour){
	if(a>.001 && z>sheet.z){sheet.ink=vec4(colour*a,a)+(1.-a)*sheet.ink;sheet.z=z;}
}
float aglMap(vec3 v){
	vec3 p=v+.13*sin(4.4*v.yzx+vec3(.6,2.5,-1.1))+.071*sin(8.2*v.zxy);
	return sin(dot(p,vec3(3.3,1.8,-2.4)))+.71*sin(dot(p,vec3(1.1,-4.4,2.7))+.9)
		+.41*sin(dot(p,vec3(5.6,4.1,3.6))-.8)+.13*sin(13.*p.x+6.3*p.y-8.1*p.z)+.21*sin(dot(p,vec3(-11.,7.,12.))+.7*sin(8.*p.z))+.084*sin(dot(p,vec3(25.,-14.,17.)))+.045*sin(30.*p.y+18.*p.x+.7*sin(11.*v.z))-.14;
}
float aglPitch(vec3 g,vec3 n,mat3 frame,float px){
	g=frame*g;float z=sign(n.z+.000001)*max(.05,abs(n.z));return max(.0001,px*length(g.xy-n.xy*g.z/(z+.000001)));
}
void aglSurface(vec2 q,float aa,mat3 globe,AglLook ink,AglLive live,float fine,inout AglPlate sheet){
	float rad=.65, closest=-3.,curvature=1.,seam=0.;vec3 material=vec3(0,0,1),normal=material;mat3 materialFrame=globe;
	for(int j=0;j<16;++j){
		float id=float(j/2),a=(id+.5)*aglTau/8.;
		vec3 axis=vec3(cos(a),0,sin(a)), tangent=vec3(-axis.z,0,axis.x);
		vec3 pin=rad*vec3(.46*axis.x,-.888,.46*axis.z);
		float swing=live.open*(.47+.10*sin(id*2.4));
		mat3 hinge=mat3(axis,tangent,vec3(0,-1,0));
		mat3 turn=hinge*aglY(-swing)*transpose(hinge);
		vec3 centre=globe*(pin-turn*pin+.048*axis*live.open);
		vec2 xy=q-centre.xy;float det=rad*rad-dot(xy,xy);
		if(det>0.){
			vec3 n=vec3(xy,(j%2==0?1.:-1.)*sqrt(det))/rad;
			vec3 v=transpose(turn)*transpose(globe)*n;
			float t=dot(v,tangent),r=dot(v,axis);
			float side=r*.382683-abs(t)*.923880;
			float z=centre.z+rad*n.z;
			if(side>=-.00001 && z>closest){
				closest=z;materialFrame=globe*turn;material=v;normal=n;curvature=max(.045,abs(n.z));seam=side;
			}
		}
	}
	if(closest>-2.){
		vec3 v=material;float pix=aa/(rad*curvature);
		float latitude=asin(clamp(v.y,-1.,1.)),longitude=atan(v.z,v.x+.000001);
		float polar=max(.06,length(v.xz)),w=ink.weight;
		float map=aglMap(v);
		vec3 gx=vec3(.002,0,0);
		vec3 dg=vec3(aglMap(v+gx)-map,aglMap(v+gx.yxy)-map,aglMap(v+gx.yyx)-map)*500.;
		float fp=aglPitch(dg,normal,materialFrame,aa/rad);
		float sea=1.-smoothstep(-fp*.45,fp*.45,map);
		vec3 dayAxis=normalize(vec3(.90,.27+.36*sin(live.time*.081),1.45-2.32*live.night));
		float night=live.night*(1.-smoothstep(-.14,.12,dot(normal,dayAxis)));
		float coast=aglRule(map/clamp(fp,.0001,aa*13.),1.23*w);
		float shore=aglLines(map*5.6,fp*5.6,.82*w)*(1.-smoothstep(.28,1.06,abs(map)))*fine*mix(.43,1.,sea);
		float hatchPhase=(v.y+.26*v.x+.091*sin(4.*v.z))*22.;
		float topo=aglLines(hatchPhase+.47*sin(v.x*14.+v.z*10.),aglPitch(vec3(5.72,22.,8.008*cos(4.*v.z))+.47*cos(v.x*14.+v.z*10.)*vec3(14,0,10),normal,materialFrame,aa/rad),.96*w)*(1.-sea)*fine;
		float shortCuts=aglLines(14.*(v.z-.45*v.x),16.*pix,.7*w)*smoothstep(.35,1.2,map)*fine;
		#if HD>=1
		shortCuts=max(shortCuts,aglLines(hatchPhase*1.83,40.*pix,.63*w)*(1.-sea)*fine*.7);
		#endif
		float mer=aglLines(longitude*14./aglTau,2.3*pix/polar,w);
		float par=aglLines(latitude*13./aglTau,2.1*pix,w);
		float grid=max(mer*(1.-.78*night),par*(1.-.70*night));
		float ocean=aglLines(6.*(latitude+.07*sin(3.*longitude+.4*v.x)),6.*pix,w*.88)*sea;
		float currents=aglLines(25.*v.y+2.4*sin(5.*v.x-4.*v.z)+.46*sin(12.*v.z),27.*pix,.79*w)*fine*sea;
		ocean=max(ocean,currents*(.42+.37*sin(3.*v.z+3.*v.y)));
		float city=aglLines(map*1.6-.51,fp*1.6,1.05*w)*aglLines(17.*v.y+8.*v.z,aglPitch(vec3(0,17,8),normal,materialFrame,aa/rad),1.85*w);
		city*=smoothstep(-.1,.22,map);
		vec3 col=max((.6-.33*night)*grid*ink.inner, (.79-.51*night)*ocean*ink.corona);
		col=max(col,ink.body*max(coast,max(shore,max(topo*.80*(1.-.88*night),shortCuts*.62*(1.-night))))*(1.-.62*night));
		col=max(col,night*city*mix(ink.body,vec3(1.,.76,.20),.81)*(1.32+.42*live.sparks));
		col=max(col,aglRule((seam-.019)/max(.001,pix),.74*w)*fine*(.28+.45*live.open)*ink.inner);
		col=max(col,ink.body*aglRule(seam/max(pix,.0001),1.1*w)*(.56+.44*live.open));
		float rim=aglRule((1.-sqrt(max(0.,1.-normal.z*normal.z)))*rad/aa,1.4*w);
		col=max(col,ink.inner*rim);
		aglPrint(sheet,closest,1.,max(ink.paper,col)*mix(.50,1.,step(0.,normal.z)));
	}
}
void aglRibbon(vec2 q,float aa,mat3 frame,AglLook ink,AglLive live,float fine,inout AglPlate sheet){
	vec3 U=frame[0],V=frame[1];float det=U.x*V.y-U.y*V.x;
	vec2 gx=vec2(V.y,-V.x)/det,gy=vec2(-U.y,U.x)/det,p=vec2(dot(q,gx),dot(q,gy));
	float ang=atan(p.y,p.x+.000001),r=length(p),z=dot(p,vec2(U.z,V.z));
	float middle=.777+.020*sin(3.*ang-live.time*.22),w=.047+.014*sin(2.*ang+.43*live.time);
	float d=r-middle,fp=max(.00001,aa*length(p.x*gx+p.y*gy)/max(.09,r));
	if(abs(d)<w+3.*fp){
		float rails=aglRule((abs(d)-w)/fp,1.44*ink.weight);
		float nick=aglRule((abs(d)-w*.74)/fp,.82*ink.weight);
		float x=d/w;
		float weave=aglRule((x-.48*sin(19.*ang+.3*live.time))*w/fp,ink.weight);
		float weft=aglRule((x+.48*sin(19.*ang+.3*live.time))*w/fp,ink.weight);
		float thread=aglLines(ang*83./aglTau+.5*x,aa*19.,.74)*fine;
		float a=1.-smoothstep(w+.5*fp,w+2.1*fp,abs(d));
		float mark=max(rails,max(nick*fine,max(weave,weft*fine)))*float(abs(d)<w+.7*fp);
		mark=max(mark,thread*float(abs(x)<.65)*fine*(.43+.38*live.sparks));
		aglPrint(sheet,z,a*live.ring,mix(ink.paper,mix(ink.corona,ink.body,.15),mark));
	}
}
vec4 aglGlobe(vec2 q,float aa,AglPose pose,AglLook look,AglLive live){
	float scale=max(.001,pose.scale);q=(q-pose.bob)/scale;aa=max(.00001,aa/scale);
	AglPlate sheet=AglPlate(-4.,vec4(0));float r=length(q),width=2./aa;
	if(r<1.20+aa) {
		float w=look.weight,fine=smoothstep(131.,365.,width),clock=live.time*(.105+.18*live.spin);
		vec2 tilted=aglZ(.36+pose.roll)[0].xy;vec2 t=vec2(dot(q,tilted),dot(q,vec2(-tilted.y,tilted.x)));
		if(width<70.){
			float shell=aglRule((r-.61)/aa,1.2*w);
			float mer=aglRule((t.x+.49*t.y*t.y+.1*sin(pose.yaw))/aa,w)*float(r<.61);
			float shore=aglRule((t.y+.14*sin(4.7*t.x+pose.yaw)-.09)/aa,w)*float(r<.61);
			float ring=aglRule((length(t*vec2(1.,2.8))-.85)/(aa*2.),1.2*w)*live.ring;
			float cover=max(1.-smoothstep(.61-aa,.61+aa,r),ring);
			sheet.ink=vec4(max(look.body*max(shore,shell),max(mer*look.inner,ring*look.corona))*min(1.,cover+shell),max(cover,shell));
		}
		if(width>40.){
			vec4 emblem=sheet.ink;sheet=AglPlate(-4.,vec4(0));
			float gleam=1.-smoothstep(.035,.21,abs(q.x+.30*q.y-.64*sin(live.time*.46)));
			look.body=mix(look.body,vec3(1.,.66,.09)*(1.+.30*gleam),look.gold);
			mat3 body=aglZ(pose.roll+.28+.51*live.tilt)*aglX(pose.pitch)*aglY(pose.yaw+clock);
			if(r<1.16)aglSurface(q,aa,body,look,live,fine,sheet);
			mat3 ribbon=aglZ(-.27+pose.roll+.19*sin(clock*.7))*aglX(1.15+.15*sin(clock*.56));
			aglRibbon(q,aa,ribbon,look,live,fine,sheet);
			mat3 orbit=aglZ(.49+pose.roll)*aglX(.98+.14*sin(clock*.64));
			for(int i=0;i<9;++i){
				float id=float(i),a=id*aglTau/9.+.44*clock;
				vec3 c=orbit*vec3(cos(a),sin(a),0)*(.91+.026*sin(a*3.));
				vec2 m=q-c.xy;float radius=(.028+.021*(.5+.5*cos(id*2.7)))*(1.+.16*live.pulse);
				float d=dot(m,m);
				if(d<radius*radius && live.ring>.001){
					float z=sqrt(radius*radius-d);vec3 n=vec3(m,z)/radius;
					float edge=aglRule((sqrt(d)-radius)/aa,1.65*w);
					edge=max(edge,aglRule((m.y+.46*m.x+.17*radius)*.90/aa,1.1*w));
					float cut=aglLines(3.2*(n.y+.38*n.x+.25*n.z),4.*aa/(radius*max(.16,n.z)),w*fine+.65);
					aglPrint(sheet,c.z+z,live.ring,mix(look.paper,look.body,max(edge,cut)));
				}
			}
			sheet.ink=mix(emblem,sheet.ink,smoothstep(40.,70.,width));
		}
	}
	return sheet.ink;
}
// --- globe model end
// --- star model begin
const float astTau=6.28318530718;
struct AstPose {float yaw,pitch,roll;vec2 bob;float scale;};
struct AstLook {vec3 body,inner,corona,paper;float glass,weight;};
struct AstLive {float time;vec2 spin;float stellate,explode,sheen,stepAngle,sparks;};
mat3 astX(float a) { float c=cos(a), s=sin(a); return mat3(1,0,0, 0,c,s, 0,-s,c); }
mat3 astY(float a) { float c=cos(a), s=sin(a); return mat3(c,0,-s, 0,1,0, s,0,c); }
mat3 astZ(float a) { float c=cos(a), s=sin(a); return mat3(c,s,0, -s,c,0, 0,0,1); }
float astRule(float distancePx, float width) {
  return 1.-smoothstep(max(0.,width*.5-.45), width*.5+.55,abs(distancePx));
}
float astLines(float index, float footprint, float weight) {
  float f=max(footprint,.00001);
  return astRule((fract(index+.5)-.5)/f,weight)*(1.-smoothstep(.24,.42,f));
}

struct AstFacet {float depth,id,dist,cover;vec2 uv,gu,gv;vec3 normal;};
float astCross(vec2 a,vec2 b){return a.x*b.y-a.y*b.x;}
vec3 astCuts(AstFacet f,AstLook look,AstLive live,float fine,vec2 q){
	vec2 v=f.uv;float w=look.weight;
	float orientation=dot(f.normal,normalize(vec3(-.52,.71,.61)));
	float day=.5+.5*orientation;
	vec2 direction=vec2(.25+.61*sin(2.25*f.id),1.);
	float u=dot(v,direction), pitch=length(direction.x*f.gu+direction.y*f.gv);
	float grain=9.+3.*floor((1.-day)*2.85);
	float stroke=astLines(u*grain,grain*pitch,w*(.68+.46*day));
	float slow=3.4*v.y+2.35*v.x+.48*sin(4.8*v.x+.51*f.id);
	float wave=astTau*slow+.73*f.id;
	vec2 grad=astTau*(3.4*f.gv+(2.35+2.304*cos(4.8*v.x+.51*f.id))*f.gu);
	float field=23.*u+.62*sin(wave);
	float fpx=length(23.*(direction.x*f.gu+direction.y*f.gv)+.62*cos(wave)*grad);
	float scroll=astLines(field,fpx,.85*w)*fine;
	vec2 h=v-vec2(-.31,.39+.32*sin(f.id));
	float radius=max(.01,length(h)),arcPitch=length(h.x*f.gu+h.y*f.gv)/radius;
	float flute=astLines(14.*radius,14.*arcPitch,.80*w)*fine;
	float panel=smoothstep(.16,.20,v.y)*(1.-smoothstep(.59,.64,v.y));
	float hatch=astLines(15.*(v.x-.4*v.y),15.*length(f.gu-.4*f.gv),.78*w)*smoothstep(.22,.80,1.-day);
	#if HD>=1
	scroll=max(scroll,astLines(field*1.79,fpx*1.79,.66*w)*fine*.78);
	#endif
	float major=astLines(u*4.,4.*pitch,1.14*w);
	float rim=astRule(f.dist,(1.46+.56*day)*w);
	float inset=astRule(f.dist-3.7, .83*w)*fine;
	float clear=smoothstep(1.45,3.2,f.dist);
	vec3 cut=mix(look.inner,look.body,.23+.72*day);
	vec3 ink=cut*max(major,max(stroke,max(scroll*.82,hatch*fine)))*clear;
	ink=max(ink,look.corona*flute*panel*clear*(.47+.37*day));
	vec3 ridge=mix(look.body,look.corona,.27+.37*day);
	ink=max(ink,ridge*max(rim,inset*.69));
	float sheen=1.-smoothstep(.025,.135,abs(dot(q,vec2(.81,-.54))-.52*sin(live.time*.51)));
	float glint=live.sheen*sheen;
	ink=mix(ink,max(ink.r,max(ink.g,ink.b))*mix(look.corona,vec3(1),.65),.84*glint);
	ink*=.73+.32*day+glint*.95+.12*live.sparks*panel;
	return max(look.paper,ink);
}
const vec3 astAxes[6]=vec3[6](
	vec3(0,.5257311,.8506508),vec3(0,-.5257311,.8506508),
	vec3(.5257311,.8506508,0),vec3(-.5257311,.8506508,0),
	vec3(.8506508,0,.5257311),vec3(.8506508,0,-.5257311));
vec4 astMirrors(vec3 p){
	return vec4(p.x+p.y+p.z,p.x-p.y+p.z,p.x+p.y-p.z,p.x-p.y-p.z);
}
mat3 astFrame(int j,mat3 rot){
	vec3 axis=astAxes[j];
	vec3 side=normalize(cross(axis,abs(axis.z)<.2?vec3(0,0,1):vec3(0,1,0)));
	return rot*mat3(axis,side,cross(axis,side));
}
vec3 astOctant(vec3 p){return step(vec3(0),p)*2.-1.;}
AstFacet astSurface(vec2 record,vec2 q,float aa,mat3 rot,vec3 invR,float travel){
	mat3 f=astFrame(int(record.y),rot);
	vec3 origin=transpose(f)*vec3(q,0)*invR, ray=transpose(f)*vec3(0,0,1)*invR;
	vec3 s=astOctant(origin+ray*record.x),nLocal=normalize(s*invR),n=f*nLocal;
	float nz=(n.z<0.?-1.:1.)*max(abs(n.z),.00001);
	float z=record.x-.38*aa/nz;
	vec3 bary=(origin+ray*z-travel*nLocal*invR)*s;
	vec2 slope=-n.xy/nz;
	vec2 gu=(f[1].xy+f[1].z*slope)*(aa*s.y*invR.y);
	vec2 gv=(f[0].xy+f[0].z*slope)*(aa*s.x*invR.x);
	vec3 series=bary/max(vec3(length(gv),length(gu),length(gu+gv)),vec3(.00001));
	float d=min(series.x,min(series.y,series.z));
	vec3 adjacent=n.z-2.*nLocal*vec3(f[0].z,f[1].z,f[2].z);
	float shared=d==series.x?adjacent.x:(d==series.y?adjacent.y:adjacent.z);
	float cover=mix(smoothstep(-.75,.75,d),1.,step(.0001,shared*n.z)*(1.-smoothstep(0.,1.,travel/aa)));
	float id=8.*record.y+dot(step(s,vec3(0)),vec3(4,1,2));
	return AstFacet(z,id,d,cover,bary.yx,gu,gv,n);
}
vec4 astStar(vec2 q,float aa,AstPose pose,AstLook look,AstLive live){
	float scale=max(.001,pose.scale);q=(q-pose.bob)/scale;aa=max(.00001,aa/scale);
	float r=length(q),width=2./aa;vec4 result=vec4(0);
	if(r<1.32+aa){
		float fine=smoothstep(128.,365.,width),clock=live.time;
		if(width<67.){
			float a=atan(q.y,q.x+.000001)-pose.roll-.22*sin(pose.yaw),stepA=astTau/12.;
			float i=floor(a/stepA);vec2 v0=vec2(cos(i*stepA),sin(i*stepA));
			vec2 v1=vec2(cos((i+1.)*stepA),sin((i+1.)*stepA));
			float longR=.62+.23*live.stellate;
			v0*=mix(.31,longR,1.-mod(i,2.));v1*=mix(longR,.31,1.-mod(i,2.));
			vec2 ray=vec2(cos(a),sin(a))*r;
			float inside=astCross(v1-v0,ray-v0)/length(v1-v0);
			float cover=smoothstep(-aa,aa,inside),edge=astRule(inside/aa,1.25*look.weight);
			float hatch=astLines(3.6*(ray.x+.52*ray.y)+.33,4.1*aa,look.weight);
			result=vec4(max(look.corona*edge,max(look.paper,look.body*hatch)*cover),max(edge,cover));
		}
		if(width>38.){
			vec4 emblem=result;result=vec4(0);
			mat3 rot=astZ(pose.roll)*astX(pose.pitch+clock*.12*live.spin.y)*astY(pose.yaw+clock*.21*live.spin.x+live.stepAngle*.22);
			vec3 radii=vec3(.78+.25*live.stellate,.295+.049*live.stellate,.029+.27*live.stellate);
			vec3 invR=1./radii;float travel=.185*live.explode;
			float extent=1.+(travel+.38*aa)*length(invR);
			vec3 inset=travel*normalize(invR);
			vec2 first=vec2(-4.,0.),second=first;
			for(int j=0;j<6;++j){
				mat3 f=astFrame(j,rot);
				vec2 bound=max(abs(f[0].xy)*radii.x,max(abs(f[1].xy)*radii.y,abs(f[2].xy)*radii.z));
				if(all(lessThan(abs(q),bound+travel+aa))){
					vec3 o=transpose(f)*vec3(q,0)*invR,v=transpose(f)*vec3(0,0,1)*invR;
					vec4 den=astMirrors(v),dir=step(vec4(0),den)*2.-1.;
					vec4 inv=dir/max(abs(den),vec4(.000001)),offset=astMirrors(o);
					vec4 hi=(extent*dir-offset)*inv,lo=(-extent*dir-offset)*inv;
					float front=min(min(hi.x,hi.y),min(hi.z,hi.w)),back=max(max(lo.x,lo.y),max(lo.z,lo.w));
					if(front>=back){
						vec3 a=abs(o+v*front)*radii-inset,b=abs(o+v*back)*radii-inset;
						vec2 nearHit=vec2(min(a.x,min(a.y,a.z))>=-.45*aa?front:-4.,float(j));
						vec2 farHit=vec2(min(b.x,min(b.y,b.z))>=-.45*aa?back:-4.,float(j));
						if(nearHit.x<farHit.x){nearHit=farHit;farHit.x=-4.;}
						if(nearHit.x>first.x){
							second=first.x>farHit.x?first:farHit;first=nearHit;
						}else if(nearHit.x>second.x){second=nearHit;}
					}
				}
			}
			if(first.x>-3.){
				AstFacet hit=astSurface(first,q,aa,rot,invR,travel);
				vec3 ink=astCuts(hit,look,live,fine,q);
				if(look.glass>0. && second.x>-3.){
					AstFacet rear=astSurface(second,q,aa,rot,invR,travel);
					float edge=astRule(rear.dist,.74*look.weight);
					float rearHatch=astLines(7.*(rear.uv.x+.36*rear.uv.y),7.*length(rear.gu+.36*rear.gv),.68);
					float wire=max(edge,.48*rearHatch*fine)*rear.cover;
					ink*=1.-.45*look.glass*smoothstep(2.,5.,hit.dist);
					ink=max(ink,mix(look.inner,look.corona,.23)*wire*look.glass*smoothstep(2.,3.6,hit.dist));
				}
				result=vec4(ink*hit.cover,hit.cover);
			}
			result=mix(emblem,result,smoothstep(38.,67.,width));
		}
	}
	return result;
}
// --- star model end
// (v22) scene side of the emblems. Two 12-bit values packed in one uniform float (JS: spiroPack).
vec2 spUnpack(float v){float hi=floor(v/4096.+1e-4);return vec2(hi,v-hi*4096.)/4095.;}
// micro-ornament (v20: pattern, not text): 3x5 cell glyphs along a baseline; m.x along, m.y up from the baseline (0..m.z)
float spMicro(vec3 m){
  float u=max(m.z/6.,1e-5),pxu=u/spPx,cx=m.x/(4.*u),ci=floor(cx),k=mod(ci,10.);
  vec2 gp=vec2((cx-ci)*4.,m.y/u-.5),c=floor(gp);
  float code=dot(vec4(12282.,21845.,10773.,23405.),vec4(equal(vec4(k),vec4(0,1,2,3))))
            +dot(vec4(9682.,19956.,128.,6105.),vec4(equal(vec4(k),vec4(4,5,6,7))))
            +dot(vec2(20613.,32447.),vec2(equal(vec2(k),vec2(8,9))));
  // A tiny mint signature every 24 glyphs. Between impressions the die carries its alien inscription.
  int letter=int(mod(ci+96.,24.));
  const int word[6]=int[6](31087,23407,29847,18727,18727,31599);
  if(letter<6)code=float(word[letter]);
  else if(letter==6||letter==23)code=0.;
  float b=(4.-c.y)*3.+c.x,on=mod(floor(code/exp2(14.-b)),2.)*step(c.x,2.)*step(0.,c.y)*step(c.y,4.);
  vec2 f=gp-c-.5;float d=max(abs(f.x),abs(f.y))-.43;
  return mix(.09+.13*on,on*smoothstep(.6/pxu,-.6/pxu,d),smoothstep(.60,1.55,pxu));
}
// holographic foil: a diffraction rainbow with a fine grating and embossed motifs; it shimmers with the highs and a
// glint runs along it on hat/air onsets. f.x across (-1..1), f.y along (screen units), fw: half width
vec3 spFoil(vec2 f,float fw){
  float my=f.y/max(fw*2.3,1e-4),mi=floor(my+.5);vec2 mq=vec2(f.x,(my-mi)*2.3);
  float mr=length(mq)+1e-4,cx=mq.y/mr,st=mr-(.56+.16*cx*(16.*cx*cx*cx*cx-20.*cx*cx+5.));   // cos 5a as a polynomial
  float mo=spCov(abs(st)*fw/spPx);
  float t=f.y*1.7+f.x*.35+uP3.z*.07+.2*sin(f.y*6.+uP3.y*TAU)+.5*step(st,0.);
  vec3 rb=.5+.5*cos(TAU*(t+vec3(0.,.33,.67)));rb*=rb*1.3;
  float gsp=max(.0045,3.2*spPx*SPQ),gr=spLine((f.y+f.x*fw*.8)/gsp,spPx*1.3/gsp);
  float gl=exp(-pow((fract(f.y*.45-uP3.z*.16)-.5)/.03,2.))*(.5*uHat+1.3*uO2.w+.7*uO2.z);
  return rb*((.3+1.2*uB2.z)*(.55+.7*gr)+mo*(.6+.6*uB2.w))+gl*mix(vec3(1.),rb,.4)*2.2;
}
float gl0(float b){return .6+.9*b;}
// (v19) islands of finer printing in the paper; everywhere else it stays black
float spPrint(vec2 p){float s=sin(p.x*9.+spSd*9.)+sin(p.y*13.+spSd*5.)+.5*sin((p.x+p.y)*17.+spSd*13.);return smoothstep(HD>=1?.45:.69,HD>=1?.75:1.02,s);}
#if HD>=1
// (v19) an under-plate: a lattice of small rosettes printed under everything on the paper, one layer per tier, each finer and
// turned against the last (the same zone engine as the top print, one zone per pixel). Analytic Jacobian (loop-safe).
vec4 spUnder(vec2 p,float P,float sd,float ks){
  vec2 c=floor(p/P+.5),q=p-c*P;float hc=spH(c.x+c.y*17.1+sd*9.,ks+1.7),R=P*(.40+.09*hc),r=length(q)+1e-5,rho=r/R;
  if(rho>1.04||R<16.*spPx*SPSS)return vec4(0.);
  float th=spAt(q.y,q.x),zn=clamp(floor(R/(spPx*pow(SPSS,.75))/6.5),2.,7.),zf=rho*zn,zi=floor(zf),v=zf-zi;
  float ps=uP1.x*(1.-2.*mod(c.x+c.y,2.))*(.6+ks*.15);
  vec4 J=vec4(q/r*zn/R*spPx,vec2(-q.y,q.x)/(r*r)*spPx);
  float a=0.;
  if(rho<1.){
    for(int i=SPK0;i<SPNH;i++){   // hairline families per ring: thin ink, one hue per rosette
      float fi=float(i),h=spH(hc+fi*.7,zi+ks*2.3),N=7.+floor(h*12.),circ=TAU*(zi+.5)/zn*R,n=max(2.,floor(circ/(.026+.02*h)))+fi*3.;
      a=max(a,spFL(v,th,N,n,.06+.11*h,(1.-2.*mod(fi,2.))*ps*(fi+1.)+h*TAU,(fi-1.)*1.6,J));
    }
    a*=smoothstep(1.,.92,rho)*smoothstep(0.,.1,rho);
  }
  float sep=spHair(zf,zn/R*spPx*1.1);
  return vec4(spPick(floor(hc*5.+ks)),max(a,max(sep*.8*step(rho,1.),spHair((rho-1.)*R/spPx,1.)*step(rho,1.02))));
}
#endif
vec3 spBg(vec2 p,float panel){
  vec3 base=mix(spc3,spc0,.5+.5*sin(p.x*.9+p.y*.4))*.017*(1.+1.1*spBand(1.));   // faint iris printing
  float bgb=spBand(1.),k=TAU/.21,a=.026*(1.+2.5*bgb),sp=max(HD>=2?.0175:.0125,5.*spPx*SPQ);
  float l=spLine((p.y+a*sin(p.x*k+uP1.x))/sp,spPx*length(vec2(a*k*cos(p.x*k+uP1.x),1.))/sp);
  vec3 pc=mix(spc2,spc4,.5+.5*sin(p.x*1.1+p.y*.6+uP3.y*TAU));
  // Keep the paper's first engraved wave legible in the quiet gaps between notes.
  float wave=(1.15+.42*bgb-.89*uLevel)*smoothstep(.0048,.0024,spPx);
  // Interpolate the ink in linear light, leaving line pitch and phase alone.
  float dim=panel*(1.-PANEL_STRIPES*PANEL_STRIPES);
  if(PANEL_STRIPES<1.)wave=mix(wave,(.26+.34*bgb)*smoothstep(.0034,.0018,spPx),dim);
  vec3 c=base+l*wave*pc;
  // (v19) paper: a second, widely spaced wave family crossing the first. The paper stays black between the lines; finer ground
  // printing is confined to islands (spPrint), so large areas of deep black always remain, at every tier.
  float k2=TAU/.35,a2=.02*(1.+1.8*spBand(3.)),l2=spHair((p.x+a2*sin(p.y*k2-uP1.y))/.0135,spPx*length(vec2(a2*k2*cos(p.y*k2-uP1.y),1.))/.0135);
  float pm=spPrint(p);
  vec3 crossInk=mix(spc3,spc0,.28)*(1.35+1.1*uB1.x);
  if(PANEL_STRIPES<1.)crossInk=mix(crossInk,spc3*(1.+1.1*uB1.x)*(.3/.38),dim);
  c=mix(c,crossInk,l2*.38*pm);
  float k3=TAU/.17,a3=.008,l3=spHair((p.x+p.y*.6+a3*sin((p.y-p.x)*k3+uP1.x))/.0052,spPx*1.17/.0052);
  c=mix(c,pc*(1.+1.5*spBand(6.)+2.*spHat),l3*.3*pm);
#if HD>=1
  for(int k4=SPK0;k4<SPNF;k4++){
    if(pm<.003)break;
    float fk=float(k4),hk=spH(fk,7.7),ki=TAU/(.11+.2*hk),dd=(.0058/(1.+.25*fk))+.0002,ai=.012*(1.+hk),an=(fk+1.)*1.13,ca=cos(an),sa=sin(an);
    float pa=ca*p.x+sa*p.y,pb=-sa*p.x+ca*p.y;
    float li=spHair((pb+ai*sin(pa*ki+(mod(fk,2.)*2.-1.)*uP1.x))/dd,spPx*length(vec2(ai*ki*cos(pa*ki+uP1.x),1.))/dd);
    c=mix(c,spPick(floor(hk*5.)),li*.3*pm);
  }
#endif
  return c;
}
void realm(){
  // realm camera (JS): uP1.w zoom (pulls back over the sheet in breakdowns and tours, pushes in on builds),
  // uP2.z drift phase along a path over the sheet while pulled back
  float cz=uP1.w,Zm=max(uZoom*cz,1e-4),pull=clamp((.88-cz)*2.6,0.,1.);
  vec2 sc0=scr();
  float ax=.5*uRes.x/max(uRes.y,1.),dw=length(sc0)/max(length(vec2(ax,.5)),1e-4);
  float dfl=uP5.x-2.*floor(uP5.x*.5);
  vec2 p=rot(-uP5.z)*sc0/Zm+pull*vec2(1.75*sin(uP2.z),1.*sin(.71*uP2.z+1.));
  float pk5=floor(uP5.x*.5);spKW=mod(pk5,64.)/63.;spHS=floor(pk5/64.+.001);
  vec2 pzt=spUnpack(uP1.z),bph=spUnpack(uP5.y);spBu=bph.x;spPh=bph.y;spSn=floor(uP3.y)/4095.*TAU;   // (v22) packed: pump + tile scale, burst + phase, snare angle
  vec2 kpk=spUnpack(uP2.x);spKr=9.*kpk.x;spKa=1.2*kpk.y;vec2 foe=spUnpack(uP2.y);spFo=foe.x;spEc=foe.y;   // (v22) .x: the kick ring (radius, strength); .y: the fold amount and the sun transit (both packed)
  // (v21) the engraving breathes: lines swell with the kick and the bass
  spDt=clamp(uDetail,1.,16.);spPx=max(1./(uRes.y*Zm),1e-5);spLW=(1.2+(.9*spKW+.3*clamp(uM1[0][1],0.,1.))*smoothstep(.2,.45,Zm))*pow(SPSS,.5);   spHat=max(uHat,uO2.w);spHp=uP3.z;spFl=fract(uP3.y);spLA=clamp(uM1[2][2]+.5*uO2.x*uM1[2][2]+.25*uO2.x,0.,1.2);
#if HD>=1
  spFine=smoothstep(.5,2.35,uDetail);
#endif
  // Reflections run in opposite colours on the two strands of a cut and along the note frame.
  spInkShift=fract(uP4.w)-.5+.075*spHat;
  // the wipe that sweeps a new design in: radial, a left-to-right press, or venetian blinds
  float wt=floor(uP3.x/16.),wr=uP3.x-16.*wt;
  dw=mix(dw,mix((sc0.x+ax)/(2.*ax),fract((sc0.x+sc0.y)*2.2)*.45+(sc0.x+ax)/(2.*ax)*.55,step(1.5,wt)),step(.5,wt));   // radial, press, blinds
  bool nw=dw<wr;
  float sd=nw?uP4.y:uP4.x,code=nw?uP4.w:uP4.z;
  float lay=floor(code/64.+.001),sub=mod(floor(code/16.+.001),4.);
  spSetPal(nw);
  // the uncut sheet: notes (1.8 x 1 with gutters) in 3x3 blocks, blocks separated by wide engraved bands
  const vec2 NP=vec2(1.8,1.);const float BW=.34;
  vec2 SP=3.*NP+BW,si=floor(p/SP+.5),xs=p-si*SP,ni=clamp(floor(xs/NP+.5),-1.,1.),q=xs-ni*NP,cell=si*3.+ni;
  float ch=h21(cell+vec2(fract(sd*7.7)*31.,7.3)),isC=step(dot(cell,cell),.5);
  lay=mix(floor(ch*5.999),lay,isC);sub=mix(floor(fract(ch*13.1)*2.999),sub,isC);
  float nsd=mix(fract(sd+ch*.618),sd,isC),side=step(.5,fract(ch*5.3+sd*3.1))*2.-1.;
  // (v21) the paper lies on a farther plane: it slides under the notes as the camera moves
  spSd=sd;float so=0.,soT=0.,sDy=1.,sF=0.,sP=1.,sO=0.,sI=0.;vec2 sL=vec2(0.,1.);
  float br=.84+.26*pzt.x;
  vec2 aq=abs(q),sq=step(0.,q)*2.-1.,ab=abs(xs)-1.5*NP;
  bool mOn=false;vec2 mq=q;float mR=.1,msd=nsd,mdir=1.,mh=1.,mhub=0.,mP=1.;
  // strip zone parameters: v across (0..1), X along (radians), width, period, band, colour offset, fade, design scale
  float zv=.5,zX=0.,zw=.1,zc=1.,zb=0.,zt=0.,zf=0.,zds=1.,zcy=.12,zps=1.;int zz=20;
  vec3 mt=vec3(0.,-1.,1.);float mtS=0.;
  const float W=.878,H=.478;
  float fx=9.,fw=.034,inN=0.,kbS=0.,upM=1.;vec3 nl=vec3(0.);
  float jT=-1.,jU=1.,jSd=0.,jDir=1.,jG=1.;vec2 jQ=vec2(0.);   // (v22) the emblem job: type (0 globe, 1 sun, 2 star), centre offset, model unit, seed, turn, gain
  if(max(ab.x,ab.y)>0.){
    // wide band between blocks: a symmetric woven frieze running around the block
    float hz=step(ab.x,ab.y),ed=mix(ab.x,ab.y,hz),al=mix(xs.y,xs.x,hz);
    zv=ed/(BW*.5);zX=al*TAU/.24+uP3.w*TAU*(1.-2.*hz);zw=BW*.5;zc=.24;zb=3.;zt=spH(sd,2.3);zf=.9;zcy=.15;zds=1.4;zz=23;nsd=sd;
    so=(spCov(abs(ed-.004)/spPx)+spCov(abs(ed-.009)/spPx))*1.1;soT=al*.3;
    {float bP=mix(1.67/4.,2.87/7.,hz),bc=floor(al/bP+.5),bpz=1.+.22*spBand(mod(bc+8.,8.));vec2 bq=vec2(al-bc*bP,BW*.5-ed);
     if(length(bq)<.132*bpz){mOn=true;mq=bq;mR=.118*bpz;mP=bpz;msd=fract(sd+.13+mod(bc+8.,3.)*.21);mdir=1.-2.*mod(bc+8.,2.);mh=1.1;mhub=0.;}}
  }else if(aq.x>W||aq.y>H){
    // gutter: crop marks and plate microtext
    vec2 gq=aq-vec2(W,H);float rr=min(gq.x,gq.y);
    so=spCov(abs(gq.x)/spPx)*step(.003,gq.y)*step(gq.y,.012)+spCov(abs(gq.y)/spPx)*step(.003,gq.x)*step(gq.x,.012);
    soT=.3;
    if(rr<0.)mt=gq.y>0.?vec3(q.x+cell.x*1.3+4.,gq.y-.0055,.011):vec3(q.y+cell.y*.9+4.,gq.x-.0055,.011);
  }else{
    inN=1.;
    float e=min(W-aq.x,H-aq.y),hz=step(H-aq.y,W-aq.x),al=mix(-q.y*sq.x,q.x*sq.y,hz);
    const float b0=.009,bw=.044,mt0=.058,mth=.022,fi=.089;
    vec2 cq=q-sq*vec2(W-.064,H-.064);
    kbS=spKa*exp(-pow((aq.x/W-spKr*.7)/.06,2.));
    {float rgt=step(0.,q.x);vec2 sv=vec2(q.x-mix(.035-W+fi,W-fi-.225,rgt),q.y-mix(H-fi-.038,fi-H+.012,rgt));   // (v21) serial numbers (top left, bottom right)
     if(sq.x*sq.y<0.&&sv.x>0.&&sv.x<.19&&sv.y>0.&&sv.y<.026){mt=vec3(sv.x+.0173*spHS+3.,sv.y,.026);mtS=1.;}}
    if(length(cq)<.058){float pc=1.+.10*spBand(3.5+1.5*sq.x+sq.y);mP=pc;mOn=true;mq=cq;mR=.048*pc;msd=fract(nsd+.71);mdir=sq.x*sq.y;mh=1.;}
    else if(e<fi){
      // frame: outer rules, a guilloche border whose waves circulate around the note, a microtext band
      vec2 nO=mix(vec2(sq.x,0.),vec2(0.,sq.y),hz);float bev=.8+.32*dot(nO,vec2(-.6,.75));
      so=(spCov(abs(e-.0028)/spPx)+spCov(abs(e-.006)/spPx)*.7+spCov(abs(e-mt0+.0028)/spPx)+spCov(abs(e-mt0-mth-.0028)/spPx))*bev;
      soT=al*.5;
      if(e>=b0&&e<b0+bw){zv=(e-b0)/bw;zX=al*TAU/.2+uP3.w*TAU;zw=bw;zc=.2;zb=4.;zt=spH(nsd,3.3);zf=bev;zcy=.15;zds=1.2;zz=20;}
      if(e>mt0&&e<mt0+mth)mt=vec3(al+3.,mt0+mth-e,mth);
    }else if(lay>3.5){
      // SPIROGRAPH GARDEN: a row of five nested-petal rosettes, each blooming open with its own band (bass at the left ..
      // air at the right), turning in alternate directions, over a ground of wave rings around the note's centre
      upM=0.;
      float pitch=clamp((W-fi-.024)/2.63,.08,.33);
      float fsp=max(.0105,4.4*spPx*SPQ),fk=clamp(floor(q.x/pitch+.5),-2.,2.),bnd=spBand(fk+3.);
      vec2 ctr=vec2(fk*pitch,min(.046,pitch*.16)*(mod(fk,2.)*2.-1.)*(1.+.75*bnd));
      vec2 da=q-ctr;float ra=length(da)+1e-4,ta=spAt(da.y,da.x);
      // (v22) folded, the flowers away from the fold centre shrink and lose their rims (their hearts turn to stars): a flower
      // disc cut by a mirror line closes into an almond, which can read as an eye
      float fF=spFo*smoothstep(.006,.02,length(p-da-pull*vec2(1.75*sin(uP2.z),1.*sin(.71*uP2.z+1.)))*Zm);
      // nested petal outlines u = N r / Rf(theta), two strands half a petal apart
      float Rg=max(.025,min(pitch*.4*min(br,1.),(H-abs(ctr.y)-fi-.014)/1.27))*(1.-.4*fF),e=.25+.6*bnd,kg=4.+floor(spH(nsd+fk,3.3)*5.),Ng=max(2.,floor(Rg/fsp)),ct=cos(kg*(ta+uP1.x*(1.-2.*mod(fk,2.))));
      float R1=Rg*(1.-.5*e+.5*e*ct),R2=Rg*(1.-.5*e-.5*e*ct),g1=Ng*ra/R1,g2=Ng*ra/R2,inF=step(ra,Rg*1.12),rq=length(q);
      float lA=spLine(mix(rq/fsp+.3*sin(q.x*9.+q.y*5.+uTime*.2),g1,inF),mix(1.05,Ng*1.15*fsp/R1,inF)*spPx/fsp)*mix(1.,step(g1,Ng+.5),inF);
      float lB=spLine(g2,Ng/R2*spPx*1.15)*step(g2,Ng+.5)*inF;
      float fade=smoothstep(.02,.06,min(W-aq.x,H-aq.y)-fi),kb=(ra/Rg-spKr)*8.3;
      // (v19) filigree: a finer petal family between the petals and fine rings on the ground around them
      float kf=kg*2.+1.,ctf=cos(kf*(ta-uP1.x*.5)),Rf=Rg*(.74+.26*ctf*(.55+.45*bnd)),uf=Ng*2.*ra/Rf,lfi=spHair(uf,Ng*2.3/Rf*spPx*1.15)*step(uf,Ng*2.+.5)*inF;
      float lgr=spHair(rq/(.5*fsp)+.5*sin(q.x*14.-q.y*9.-uTime*.13),spPx/(.5*fsp)*1.05)*(1.-inF);
      float rimF=1.-.9*fF;
      float rv=(ra-Rg*1.1)/(Rg*.13),rm=step(0.,rv)*step(rv,1.),Mr=floor(TAU*Rg*1.16/max(.0075,3.8*spPx*SPQ));
      float reed=spLine(ta/TAU*Mr+rv*(1.+2.5*bnd)*(1.-2.*mod(fk,2.)),Mr/TAU/ra*spPx*1.25)*rm;
      lA*=1.-rm*(1.-inF);lgr*=1.-rm;
      nl+=(reed*spPick(fk+3.)*(.45+1.1*bnd)+spCov(abs(ra-Rg*1.245)/spPx)*.55*spc4)*fade*rimF;
      float reg=spCov(abs(ra-Rg*1.205)/spPx)*rimF;
      float hand=.5+.5*cos(ta*6.+uMT*.46*(1.-2.*mod(fk,2.)));
      nl+=mix(spc4,spPick(fk+1.),hand)*reg*fade*(.12+.46*bnd*hand);
      nl+=(lfi*spPick(fk+1.)*(.5+.5*bnd)*gl0(bnd)+lgr*.2*spc3)*fade;
      float gl=mix(.6,.55+.9*bnd+1.2*spKa*max(1.-kb*kb*.4,0.),inF);   // the kick ring rides out through each flower
      nl+=(lA*mix(mix(spc2,spc3,.5+.5*sin(rq*5.-uTime*.1)),spPick(fk+2.),inF)+lB*spPick(fk+4.))*fade*gl*1.05;
      // The five engraved chips share a routed bus. Each sector carries that chip's band to its neighbour.
      float busSide=mod(fk,2.)*2.-1.,busY=.214*busSide;
      vec2 bus=vec2(da.x,q.y-busY);
      float fine=clamp(log2(max(uDetail,.5))+.8,0.,4.);
      float trunk=abs(bus.y)-.0028, diag=abs(abs(bus.x)-(.046+abs(q.y-ctr.y)*.49))*.89-.0023;
      float cut=step(abs(q.y-ctr.y),abs(busY-ctr.y))*step((q.y-ctr.y)*busSide,abs(busY-ctr.y))*step(0.,(q.y-ctr.y)*busSide);
      vec3 copper=spPick(fk+2.);
      float board=1.-smoothstep(-spPx,spPx,min(trunk,cut>.5?diag:1.));
      float drift=fract(da.x/pitch*1.8+abs(bus.y)*2.-uP3.w*.7+fk*.29);
      float charge=pow(max(1.-drift*3.,0.),2.)*(.18+.64*bnd);
      nl+=copper*board*(.19+charge)*fade;
      if(fine>.3){
        float vias=abs(length(vec2(mod(bus.x+.022,.044)-.022,bus.y-.018*busSide))-.005);
        nl+=spc4*(1.-smoothstep(.001,.001+spPx,vias))*.38*fade;
      }
      // (v22) five suns at the hearts of the flowers (the emblem job, below), each lit by its flower's band
      float cameoR=Rg*.78;
      jT=1.;jQ=da;jU=cameoR*.9;jSd=fract(nsd+fk*.31);jDir=1.-2.*mod(fk,2.);jG=(.85+.35*bnd)*fade;
      // the hubs: a jewel per flower, and a fine stem ring under each
      nl+=(spCov(abs(ra-Rg*1.08)/spPx)*.6*spc4)*fade*rimF;
    }else if(lay<.5){
      // one grand medallion holding an emblem, two satellite rosettes counter-rotating beside it
      mOn=true;mR=.278*br;mP=br;mh=1.19;mhub=1.;fx=.6*side;
      vec2 sq2=q-vec2(sq.x*.58,0.);
      if(length(q)>mR*1.03&&length(sq2)<.18){float ps2=br*(1.+.3*spBand(4.+2.*side*sq.x));mP=ps2;mq=sq2;mR=.135*ps2;msd=fract(nsd+.61);mdir=-1.;mh=1.08;mhub=0.;}
    }else if(lay<1.5){
      // tiled medallions: rows slide in opposite directions, neighbours counter-rotate like gears.
      // sub 0: big and small alternate; sub 1: a hero emblem medallion holds the centre and the passing satellites
      // shrink around it; sub 2: both. The tile scale breathes per phrase (uP5.y).
      float ts=.83+.34*pzt.y,py=(H-fi)*.66,pp=.37*ts,row=clamp(floor(q.y/py+.5),-1.,1.),rd=1.-2.*step(.5,mod(row,2.));
      float off=rd*uP3.w*pp+(.5-.5*rd)*.5*pp,xo=q.x+off,cc=floor(xo/pp+.5);
      float tb2=spBand(mod(cc+row*3.,8.));   // (v18) every tile rides its own band, columns bob opposite ways on the bass
      mq=vec2(xo-cc*pp,q.y-row*py+(mod(cc,2.)*2.-1.)*.28*(br-1.)*ts);mh=1.12;
      float tR=.137*br*ts,sz=1.-.4*float(sub!=1.)*step(.5,mod(cc+row,2.));
      float hR=.284*br,hd=length(vec2(cc*pp-off,row*py));
      sz*=mix(1.,smoothstep(hR*1.1,hR*1.1+tR*1.6,hd-tR*.2),step(.5,sub));
      vec2 room=vec2(W-fi,H-fi)-abs(vec2(cc*pp-off,row*py-(mod(cc,2.)*2.-1.)*.28*(br-1.)*ts));
      float rowRoom=py*.5-abs((mod(cc,2.)*2.-1.)*.28*(br-1.)*ts);
      float safeR=max(0.,min(min(room.x,room.y),min(rowRoom,pp*.5))-.004);
      mR=min(tR*sz*(1.+.20*tb2),safeR/1.19);
      msd=fract(nsd+mod(cc+row*2.,3.)*.318);mdir=1.-2.*step(.5,mod(cc+row,2.));
      mOn=mR>.012&&length(mq)<mR*1.16;
      float hz2=step(.5,sub)*step(length(q),hR*1.16);   // inside the hero (exact selects: msd feeds hashes)
      mOn=mOn||hz2>.5;mq=mix(mq,q,hz2);mP=mix(br*(1.+.3*tb2),br,hz2);mR=mR*(1.-hz2)+hR*hz2;mh=1.12+.04*hz2;msd=msd*(1.-hz2)+fract(nsd+.43)*hz2;mdir=mdir*(1.-hz2)-hz2;mhub=hz2;
      fx=.43*side;
    }else{
      // banknote (2): a ribbon between engraved panels, a portrait medallion, a rosette left, foil right
      // triptych (3): one engraved field, the portrait medallion between two counter-rotating rosettes
      float tri=step(2.5,lay),yi=H-fi,pn=step(.125,aq.y);
      zv=mix(mix((q.y+.125)/.25,(aq.y-.125)/(yi-.125),pn),(q.y+yi)/(2.*yi),tri);
      zX=mix(mix(q.x*TAU/.3-uP3.w*PI,q.x*sq.y*TAU/.16+uP3.w*TAU,pn),q.x*TAU/.26+uP3.w*TAU,tri);
      zw=mix(mix(.25,yi-.125,pn),2.*yi,tri);zc=mix(mix(.3,.16,pn),.26,tri);zb=mix(mix(2.,6.,pn),5.,tri);
      zt=spH(nsd,4.4+pn*1.1+tri*2.);zf=mix(mix(.55,.24,pn),.36,tri)*(1.+1.5*kbS);zcy=.1;zds=mix(mix(1.7,2.3,pn),2.1,tri);zz=21+int(pn)+2*int(tri);
      float rp=max(.012,4.5*spPx*SPQ);sDy=aq.y-.125;sF=q.x/rp;sP=rp;sO=.0025;sI=.9*(1.-tri);sL=vec2(-.48,.6*sq.y);
      float Rc=.3*br,sx=mix(-.6,.58*sq.x,tri),ds=length(vec2(q.x-sx,q.y));fx=mix(.6,.3*side,tri);
      if(length(q)<Rc*1.24){mOn=true;mR=Rc;mP=br;mh=1.22;mhub=1.;}
      else if(ds<.2){mOn=true;mq=vec2(q.x-sx,q.y);mR=mix(.15,.17,tri)*br;msd=fract(nsd+.37+.2*step(0.,q.x));mdir=mix(-1.,-sq.x,tri);mh=1.18;mP=br;}
    }
  }
  SpG gs=SpG(zv,zX,zw,zc,zb,zt,uP1.x*zps,uP1.y*zps,zf,zcy,zds,0.,zz,nsd);
  // strips carry a latent row of diamonds
  gs.lt=smoothstep(.06,0.,abs(fract(zX/TAU*.5)-.5)*1.7+abs(zv-.5)*1.6-.62);
  vec3 o=vec3(0.),rc=vec3(0.);float occ=0.;SpG gm=spG0();vec3 mtm=vec3(0.,-1.,1.);vec4 rs=vec4(1.);
  float thq=spAt(mq.y,mq.x);
  spPump=mP;spPC=vec3(0.);spPS=0.;
  // (v22) folded, a small medallion away from the fold centre closes its hub (the rings run in to the middle): one cut by a mirror
  // line would otherwise pair two hubs inside one oval, which can read as a pair of eyes
  float offH=smoothstep(.006,.02,length(p-mq-pull*vec2(1.75*sin(uP2.z),1.*sin(.71*uP2.z+1.)))*Zm),smH=1.-smoothstep(36.,70.,.5*mR/spPx);
  float hcl=spFo*offH*smH*(1.-mhub);mhub-=.55*hcl;
  if(mOn){o+=spMedGeo(mq,thq,mR,msd,mdir,mh,mhub,gm,occ,mtm,rs,rc);if(mtm.y>=0.){mt=mtm;mtS=0.;}}
  // one bead-chain separator per pixel: the medallion's ring or the strip's, whichever is nearer
  float ur=float(mOn&&(sI<=0.||abs(rs.x)<abs(sDy)));
  float sl=spSep(mix(sDy,rs.x,ur),mix(sF,rs.y,ur),mix(sP,rs.z,ur),mix(sO,rs.w,ur),mix(sL,vec2(.48*sin(thq)+.6*cos(thq),.6*sin(thq)-.48*cos(thq)),ur));
  sl*=1.+.75*(uB2.z+uB2.w)+1.8*spHat+.7*uP2.w+.5*spKa;o+=sl*ur*rc;so+=sl*(1.-ur)*sI;
  // the medallion plate sits above the paper and casts a soft shadow to the lower right
  float shd=mOn?smoothstep(1.08,.96,length(mq/max(mR,1e-4)-vec2(.035,-.05)))*(1.-occ):0.;
  // one zone evaluation per pixel (keeps the D3D compile small): the medallion wins inside its rim and in the
  // inner part of its halo; where a strip lies under the halo, the halo fades out by mid-way and the strip takes over
  SpG g=gs;
  if(mOn&&gm.fade>.003&&(occ>.5||gs.fade<.003||gm.v<.5)){
    if(occ<.5&&gs.fade>.003)gm.fade*=smoothstep(.5,.15,gm.v);
    g=gm;
  }
  // derivatives in uniform control flow: zone coordinates (angle wrapped) and the emblem
  vec2 dX=vec2(dFdx(g.X),dFdy(g.X));dX-=TAU*floor(dX/TAU+.5);
  float hub=step(float(gm.zi),-.5)*float(mOn);   // the hub is the emblem's dark boss: no strip shows through
  vec4 Jg=vec4(dFdx(g.v),dFdy(g.v),dX);
  // Derivatives must be taken above, even on bare paper. Only engrave visible zones.
  if(g.fade>=.003 && hub<.5){
#if HD>=1
  // (v19) the top zone is evaluated at many analytic sub-pixel taps from Native up: crossing hairlines and ornament resolve cleanly
    vec3 zs=vec3(0.);
    for(int si=SPK0;si<SPNS;si++){
      float fi=float(si)+.5;vec2 t0=vec2(fract(fi*.7548)-.5,fract(fi*.5698)-.5);SpG g2=g;g2.v+=dot(t0,Jg.xy);g2.X+=dot(t0,Jg.zw);
      zs+=spZone(g2,Jg);
    }
    // Set the bead chain into the print. Preserve a hair of black alongside each rail.
    float seat=1.-smoothstep(rs.w+.35*spPx,rs.w+1.95*spPx,abs(rs.x));
    o+=zs/float(SPNS)*(1.-.88*spFine*seat*ur*smoothstep(4.,11.,g.wid/spPx));
#else
    o+=spZone(g,Jg);
#endif
  }
  float ety=spH(msd,6.6);ety=mix(ety,.5,step(1.5,lay)*step(lay,3.5)*step(.5,mhub)*step(.25,ety));   // banknote/triptych heroes: mostly the sun
  // (v22) the hub: the engine-turned boss band and the bezel rule round the emblem's dark disc; the emblem itself is drawn
  // after the print (below), so the sun's corona may reach out over the first ring
  float hubR=max(mix(.19+.09*spH(msd,1.37),.54+.05*spH(msd,1.37),mhub)*mR*.97,1e-4);vec2 eh=mq/hubR;
  float hfl=.75*spFo*offH*(1.-smH);   // folded and away from the centre: larger hubs get their disc engraved too
  if(hub>.5)o+=spBoss(eh,thq,spPx/hubR,msd,hfl)+spCov(abs(length(eh)-.88)*hubR/spPx)*mix(spc4,vec3(1.),.3)*(1.1+.6*uO1.x)*(1.-hcl);
  if(mOn&&length(eh)<1.45){jT=floor(clamp(ety*3.,0.,2.));jQ=mq;jSd=msd;jDir=mdir;jG=1.-spFo*offH*(1.-smoothstep(36.,70.,2.*hubR/spPx));jU=hubR*mix(.88,mix(1.1,.84,step(1.5,jT)),step(.5,jT));}
  o=o*(1.-spPS)+spPC;
  // The paper under the plates, garden, foil and engraved frames keeps its full weight.
  float panel=inN*upM*(1.-occ)*step(max(aq.x-.789,aq.y-.389),0.)*step(fw+2.*spPx,abs(q.x-fx));
  vec3 col=spBg(p*.86+vec2(.31,-.17),panel)*mix(.2,1.,upM);
  col=col*(1.-.8*occ)*(1.-.6*shd)+so*(1.-occ)*mix(spCol(soT+uP3.y+.12*(uB1.z+uB1.w)+spInkShift),vec3(1.,.7,.24),.22*uP2.w)*(1.+2.6*uP2.w+2.*spKa+.9*spHat+.4*uB2.z)+o+nl*(1.+1.2*uP2.w);   // (v21) frames flare gold on the snare
  // (v22) THE EMBLEM, one evaluation per pixel: a hub of a medallion or the heart of a garden flower holds a 3D sun, globe or
  // star that floats in its hub (a slow tumble driven by the rings' own turning, a drift, a breath on the bass). Their
  // live states carry the music: see the README. Colours come from the palette (the sun takes its warmest ink).
  if(jT>-.5){
    vec2 eq=jQ/jU;float ea=spPx/jU,ew=2./ea,hs=spH(jSd,2.71),bB=spBand(1.),bM=spBand(3.),bH=spBand(6.);
    if(length(eq)<1.36+2.*ea){
      float ya=jDir*uTime*.2+hs*TAU+.35*sin(uP1.x*jDir),pi=.42+.2*sin(uP1.y+hs*5.),ro=.22*sin(uP1.y*jDir+hs*3.)+.1*sin(uTime*.13+hs*9.);
      vec2 bob=vec2(.045*sin(uTime*.37+hs*9.),.035*sin(uTime*.29+hs*4.))*smoothstep(60.,160.,ew);
      float bre=1.+.045*bB+.035*spKW+.06*spBu,eT=spEc,ph2=smoothstep(0.,1.,spPh);
      vec3 cA=spPick(floor(hs*5.)),cB=spPick(floor(hs*5.)+2.),cC=spPick(floor(hs*5.)+4.);
      // folded, a sun away from the fold centre is mirrored into a pair that can read as two eyes: there it eases into a star
      float isS=step(.5,jT)*step(jT,1.5),hc0=length(p-jQ-pull*vec2(1.75*sin(uP2.z),1.*sin(.71*uP2.z+1.)))*Zm;
      float fsw=isS*spFo*smoothstep(.006,.02,hc0);
      vec4 em=vec4(0.),es=vec4(0.);
      if(isS>.5&&fsw<.999){
        // the sun's three inks from the palette. Fire: the lightest, warmest ink, lifted toward white-gold. Body: the richest warm
        // ink of the others, kept darker than the fire. Corona: the accent, the ink whose hue lies farthest from the body's.
        vec3 fi=spc0;float fs=dot(spc0,vec3(.55,.65,-.1)),fx=0.,sk;
        sk=dot(spc1,vec3(.55,.65,-.1));if(sk>fs){fi=spc1;fs=sk;fx=1.;}
        sk=dot(spc2,vec3(.55,.65,-.1));if(sk>fs){fi=spc2;fs=sk;fx=2.;}
        sk=dot(spc3,vec3(.55,.65,-.1));if(sk>fs){fi=spc3;fs=sk;fx=3.;}
        sk=dot(spc4,vec3(.55,.65,-.1));if(sk>fs){fi=spc4;fs=sk;fx=4.;}
        vec3 wm=spc1;float wk=-9.;vec3 c5;
        c5=spc0;sk=max(c5.r,max(c5.g,c5.b))-min(c5.r,min(c5.g,c5.b))+.6*dot(c5,vec3(1.,.3,-.9))-9.*step(abs(fx-0.),.5);if(sk>wk){wm=c5;wk=sk;}
        c5=spc1;sk=max(c5.r,max(c5.g,c5.b))-min(c5.r,min(c5.g,c5.b))+.6*dot(c5,vec3(1.,.3,-.9))-9.*step(abs(fx-1.),.5);if(sk>wk){wm=c5;wk=sk;}
        c5=spc2;sk=max(c5.r,max(c5.g,c5.b))-min(c5.r,min(c5.g,c5.b))+.6*dot(c5,vec3(1.,.3,-.9))-9.*step(abs(fx-2.),.5);if(sk>wk){wm=c5;wk=sk;}
        c5=spc3;sk=max(c5.r,max(c5.g,c5.b))-min(c5.r,min(c5.g,c5.b))+.6*dot(c5,vec3(1.,.3,-.9))-9.*step(abs(fx-3.),.5);if(sk>wk){wm=c5;wk=sk;}
        c5=spc4;sk=max(c5.r,max(c5.g,c5.b))-min(c5.r,min(c5.g,c5.b))+.6*dot(c5,vec3(1.,.3,-.9))-9.*step(abs(fx-4.),.5);if(sk>wk){wm=c5;wk=sk;}
        vec3 hw=normalize(wm-dot(wm,vec3(.333))+1e-4),cl=spc0;float cd=dot(normalize(spc0-dot(spc0,vec3(.333))+1e-4),hw);
        sk=dot(normalize(spc1-dot(spc1,vec3(.333))+1e-4),hw);if(sk<cd){cl=spc1;cd=sk;}
        sk=dot(normalize(spc2-dot(spc2,vec3(.333))+1e-4),hw);if(sk<cd){cl=spc2;cd=sk;}
        sk=dot(normalize(spc3-dot(spc3,vec3(.333))+1e-4),hw);if(sk<cd){cl=spc3;cd=sk;}
        sk=dot(normalize(spc4-dot(spc4,vec3(.333))+1e-4),hw);if(sk<cd){cl=spc4;cd=sk;}
        vec3 inr=mix(fi,vec3(1.,.9,.66),.4+.35*smoothstep(.2,-.3,dot(fi,vec3(1.,.3,-.9))));   // no warm ink: nearer white-gold
        float lI=dot(inr,vec3(.2126,.7152,.0722)),lB=dot(wm,vec3(.2126,.7152,.0722));
        vec3 bdy=wm*min(1.,.62*lI/max(lB,1e-3));   // the body always darker than the fire
        AsnPose sp=AsnPose(ya,pi,ro,bob,bre);
        AsnLook sl=AsnLook(bdy*1.25,inr*1.2,cl*1.35,vec3(0.),0.,1.1);
        AsnLive sv=AsnLive(uTime,clamp(.08+.8*bM+.3*uBuild+.25*spBu,0.,1.),clamp(.08*spKW+.3*bB+.75*spBu,0.,1.),eT,spBu,.3,clamp(.1+.55*bH,0.,1.),
          vec4(uM1[0],uM1[1].x),vec4(uM1[1].yz,uM1[2].xy),bB,spKW,spSn,spHat);
        em=asnSun(eq,ea,sp,sl,sv);
        em.rgb*=1.3+.35*spKW+.4*spHat*step(.5,em.a);
      }
      es=em;
      if(jT<.5){
        AglPose gp=AglPose(ya+spSn,pi*.7,ro,bob*.7,bre);
        AglLook gl=AglLook(cA*1.48,cB*1.32,cC*1.4,vec3(0.),0.,1.22);
        AglLive gv=AglLive(uTime,.3,clamp(.15+.7*bH,0.,1.),1.,ph2,clamp(.1*bM+.15*uBuild+spBu,0.,1.),spKW,clamp(spHat+.4*bH,0.,1.));
        em=aglGlobe(eq,ea,gp,gl,gv);em.rgb*=1.2+.3*spKW;
      }
      if(jT>1.5||fsw>.001){
        AstPose tp=AstPose(ya,pi,ro,bob*.7,bre*mix(1.,.76,isS));
        AstLook tl=AstLook(cA*1.48,cB*1.38,cC*1.42,vec3(0.),ph2,1.24);
        AstLive tv=AstLive(uTime,vec2(.3,.2),clamp(.55+.45*bB,0.,1.),clamp(.14*spKW+spBu,0.,1.),clamp(.25*bH+spHat,0.,1.),spSn/.22,clamp(spHat+.3*bH,0.,1.));
        em=astStar(eq,ea,tp,tl,tv);em.rgb*=1.2+.3*spKW;
        if(isS>.5)em=mix(es,em,fsw);
      }
      col=em.rgb*jG+(1.-em.a*min(jG,1.))*col;
    }
  }
  // (v12) zoomed out, each 3x3 block of notes carries a giant guilloche rosette engraved over it: two rose-engine line
  // families crossing in lace, their lobes blooming with the band of their sector (bass at the top .. air at the
  // bottom, mirrored), turning with the snare jolt, lit by the air band, with the kick ring riding out through it.
  // It is engraved into the paper between the notes' own lines, so the block reads as one big composition of small notes.
  float fz=smoothstep(.34,.16,Zm);
  if(fz>.001){
    float rb=length(xs)+1e-4,tb=spAt(xs.y,xs.x),Rb=1.62,sg=max(.07,11.*spPx*SPQ),sx=abs(tb)/PI*7.;
    vec3 tw0=max(1.-abs(sx-vec3(0.,1.,2.)),0.),tw1=max(1.-abs(sx-vec3(3.,4.,5.)),0.);vec2 tw2=max(1.-abs(sx-vec2(6.,7.)),0.);
    float bl=dot(uM1[0],tw0)+dot(uM1[1],tw1)+dot(uM1[2].xy,tw2),am=(.2+1.*bl)*min(rb/Rb*1.6,1.),kk=floor(8.+5.*spH(sd,2.9));
    float ph=uP1.x*.5,r1=rb/sg,wq=spPx*length(vec2(1./sg,am*kk/rb));
    // (crisp 1.2 px lines with no glow halo; they vanish rather than melt into a haze when too dense)
    float wi=1./max(wq,1e-5),lk=smoothstep(2.5,5.,wi),l1=spCov(abs(fract(r1+am*sin(kk*tb+ph)+.5)-.5)*wi)*lk,l2=spCov(abs(fract(r1+am*sin(kk*tb-ph+PI)+.5)-.5)*wi)*lk;
    float msk=smoothstep(.2,.3,rb/Rb)*smoothstep(1.02,.94,rb/Rb),kr=spKa*exp(-pow((rb/Rb-spKr*.3)/.07,2.));
    vec3 lc=(spCol(rb*.35+uP3.y+.5)*l1*(.5+.5*bl+.5*uB2.z+.4*uB2.w+1.2*kr)+spc4*l2*min(2.*kr,1.))*(1.-inN);
    col=max(col,lc*fz*msk*.95);   // (max: the rosette fills the paper between the notes' lines, never washes them)
    // (Dec 5) the rosette's rim (one thin circle arcing across many notes) was taken out with the threads
  }
  if(mt.y>=0.&&mt.y<=mt.z){float mi=spMicro(mt);col=col*(1.-.8*mtS)+mi*mix(mix(spc1,vec3(1.),.3),mix(spc0,vec3(1.,.15,.2),.55)*1.5,mtS)*(.8+1.6*uB2.y);}
#if HD>=1
  // (v19) the under-plates: rosette lattices printed in the dark of the paper. Paid per pixel, shown only where the print
  // above leaves the paper dark, so the top print stays clean.
  float pmU=spPrint(p)*(1.-occ)*upM,cvU=0.;vec3 uP0=vec3(0.);
  if(pmU>.003){
    for(int ul=SPK0;ul<SPNL;ul++){
      float fl=float(ul);vec4 u=spUnder(rot(.35+fl*1.13)*p+vec2(.13,.09)*(fl+1.),.5*pow(.72,fl),sd,fl);
      float al=u.a*(1.-smoothstep(.3,.6,cvU));   // total ink coverage is capped
      uP0=uP0*(1.-al)+u.rgb*al;cvU=1.-(1.-cvU)*(1.-al);
    }
    float aU=pmU*(1.-smoothstep(.015,.17,dot(col,vec3(.2126,.7152,.0722))));
    col=col*(1.-cvU*aU)+uP0*aU*.8;
  }
#endif
  // holographic foil strip laid over the note
  float fd=abs(q.x-fx);
  if(inN>.5&&fd<fw+spPx*2.){
    float fm=smoothstep(fw+spPx,fw-spPx,fd),fe=spCov(abs(fd-fw)/spPx);
    col=mix(col,spFoil(vec2((q.x-fx)/fw,q.y),fw),.62*fm)+fe*vec3(.9,.85,.8)*.6;
  }
  // (Dec 5) the security threads (long metallic ribbons crossing the whole sheet) were taken out: the owner found them ugly.
  // (v18) the kick: a soft wave of light crossing the whole note (a moving ring, never a full-frame flash)
  {float kd=(length(q)/.9-spKr*.28)/.19;col*=1.+(.26+.46*smoothstep(.2,.7,Zm))*spKa*exp(-kd*kd);
   col+=spKa*exp(-kd*kd*6.)*mix(vec3(1.,.68,.18),spCol(spAt(q.y,q.x)/TAU+uP3.y),.45)*.2*inN;}   // its crest: a thin gold ring
  // (v21) hats: a band of sheen travels diagonally across the engraved inks (the dark paper stays dark)
  col*=1.+spHat*(.42+.8*pow(.5+.5*sin((sc0.x*.85-sc0.y*.65)*8.-spHp*.55),2.))*smoothstep(.03,.16,dot(col,vec3(.2126,.7152,.0722)));
  // (v18) hats: four-point stars twinkling on a seeded lattice; each hat lights a different fifth of the cells
  float stS=max(.09,14.*spPx);vec2 stI=floor(p/stS),stF=p/stS-stI-.5;
  float stH=spH(stI.x+stI.y*57.13,spHS+1.3),stH2=spH(stI.y,stI.x+3.1);
  vec2 stD=abs(stF-(vec2(stH2,fract(stH2*7.7))-.5)*.5)*stS/spPx;
  float stL=(4.+uRes.y*.03)*(.5+.8*uHat);
  float star=exp(-stD.x/stL*2.2-stD.y*.9)+exp(-stD.y/stL*2.2-stD.x*.9)+.8*exp(-dot(stD,stD)*.25);
  col+=star*step(.74,stH)*(uHat+.6*uO2.w+.35*uB2.w)*mix(spc4,vec3(1.),.4)*.75;
  // the drop wipe: a bright engraving front sweeping the new design in
  float fr=step(wr,1.6)*exp(-pow((dw-wr)/.012,2.));
  col+=fr*(mix(spc1,spc3,.5+.5*sin(dw*TAU+uP3.y*TAU))*2.5+.4);
  col*=(1.+dfl*.3)*.8;float lqc=dot(col,vec3(.2126,.7152,.0722));col=max(lqc+(col-lqc)*(HD>=1?1.38+.04*float(HD):1.46),0.);
  // Roll off dense, coincident engravings together to retain their ink hues.
  col*=.82/(1.+.29*max(col.r,max(col.g,col.b)));
  fragColor=vec4(col,0.);
}
`;
