const R_SPIRO = `
// GUILL0 (spiro): an uncut sheet of neon banknotes. Every line family is the iso-line set of an explicit polar
// (medallions) or linear (borders, friezes, bands) field, so hundreds of crisp lines cost a few sines per pixel.
// Coverage is measured in pixels (analytic partials of each family times the screen derivatives of the zone
// coordinates): a family whose spacing drops under ~2.5 px melts into its mean tone (no aliasing, no moire). Hubs hold
// engraved emblems (a turning globe, a faceted star) whose tone comes from line WIDTH; microtext runs
// around rims, frames and gutters; latent images (a hidden star, discs, a quatrefoil, diamonds) surface in the
// engraving with the vocal range; holographic foil strips shimmer with the highs. Zooming out reveals the sheet:
// notes of every layout in 3x3 blocks between wide engraved bands, detail continuing to the pixel.
// Music: 8 bands (smoothed in JS for geometry, raw for light) drive ring lobes inside-out bass..treble; kick = a ring of
// light riding outward; snare = counter-rotation jolt; hats/air = glints on lines and foil; build = camera push-in and
// ring pulses; breakdown = the camera pulls back over the sheet; drop = a radial wipe into a new design.
// Structure for fast D3D compiles: layouts only compute geometry; one medallion call, one zone loop, one emblem, one
// microtext and one foil evaluation per pixel; derivatives are taken once, outside any flow control.
vec3 spc0,spc1,spc2,spc3,spc4;
float spLW,spPx,spHat,spHp,spLA,spKW,spHS,spPump=1.,spPS,spDt=1.,spFM=0.,spSd=0.;vec3 spPC;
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
  for(int k=0;k<4;k++){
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
    float t=g.toff+stf*.09+ff*.3+mix(mix(ug*.004,v*.15,kn),.12*sin(ul*TAU/M),lcf)+.09*midE;
    float cv2=spLine(u,length(fv*J.xy+fX*J.zw));
    float gg=smoothstep(.45,1.,cos(3.*X-spHp+floor(u+.5)*2.39996));
    float la=lf*spLA;
    cs+=cv2*min(I,1.);cv2*=I*(1.+.9*la);
    o+=cv2*mix(spCol(t+g.cy*sin(X+uP3.y*TAU)),spc4*1.2+.08,.6*min(la,1.))*(1.+spHat*4.*gg);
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
  float br=max(.0019,.85*spPx)*(1.+.9*spBand(6.));
  vec2 bo=vec2((fract(f+.5)-.5)*pitch,dy)/br;float b=length(bo);
  float sh=.4+.9*max(dot(vec3(bo,sqrt(max(1.-b*b,0.))),vec3(Ll*.75,.66)),0.);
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
  float kb=uP2.y*exp(-pow((rho0-uP2.x)/.1,2.));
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
  rs=vec4(dy,(th*Nb-psA)/TAU,TAU*base*R/max(Nb,1.),max(mix(.0027,.0042,isZ),1.4*spPx));
  float l=isZ*spCov(abs(abs(dy)-max(.0085,3.*spPx))/spPx)*.8;
  float ci=mod(float(j)+floor(spH(sd,9.7)*5.),5.);   // each ring takes one palette colour
  vec4 cw=vec4(equal(vec4(ci),vec4(0,1,2,3)));
  rc=mix(spc0*cw.x+spc1*cw.y+spc2*cw.z+spc3*cw.w+spc4*float(ci>3.5),vec3(1.),.3);
  rc=mix(rc,mix(vec3(1.,.64,.14),vec3(1.,.12,.32),.35*sin(th*4.+uP1.x)),.3*uP2.w)*1.45*(1.+2.8*uP2.w+.6*spHat);   // (v21) the snare: a gold-ruby flare
  vec3 o=rc*l;
  // (v21) the kick: a gold crest riding out across the rings
  {float kd2=(rho0-uP2.x)/.036;o+=uP2.y*exp(-kd2*kd2)*(1.-isR)*(1.-isH)*mix(vec3(1.,.66,.14),spCol(th/TAU+uP3.y),.42)*(.75+.55*smoothstep(.2,.8,kb));}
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
// engraved emblem (a banknote vignette). Tone comes from the WIDTH of the engraved lines (lit = wide), never from
// blur; the relief normal and line widths come from screen derivatives, so this runs at the top level for every pixel
// (masked by the caller). e: emblem coords (outline near |e|=.9), th: its angle. ty < .34: a turning globe (latitude
// lines; meridians cross-hatch the lit side); .34-.67: the note's mascot, a grinning SUN engraved in guilloche
// (spSun); otherwise a faceted N-point star over a sunburst (facets hatched along their axis and parallel to their
// edges). All are computed and selected (no flow control).
// one engraved line family: u in line units, wl line width (fraction of the spacing), pxu line units per pixel;
// lines too fine for the pixels melt into their mean tone
// (v21) one engraved line family for the sun: u in line units, lw line width as a fraction of the pitch (the tone), w line
// units per pixel. Crisp while the pitch holds about 4 px; finer, it settles to a little under its mean tone (no moire).
float spEL(float u,float lw,float w){float d=abs(fract(u+.5)-.5);return mix(lw*.8,smoothstep(lw*.5+w*.55,lw*.5-w*.55,d),smoothstep(.3,.18,w));}
// (v21) THE SUN: a sun within a sun, engraved like the vignette of a banknote. Everything is line work whose WIDTH carries
// the light (intaglio relief), on ink. Outer sun: sinuous flame rays hatched along their length (bass and the kick stretch
// them), faceted straight rays between them (mids), each seated on a small nested rosette jewel (highs), a fan of hairline
// rays whose length is the spectrum, a beaded rim, and a domed disc of rose-engine rings. Inner sun: a ring of small
// counter-turning flame rays round the face. The face is a relief (dome, cheeks, nose, brow) engraved in contour lines that
// bend over it, with almond eyes (engraved iris, pupil, glint), brows that jump on the snare, halftone blush, a grin that
// opens on the kick and sings with the mids, and a wink on the hats. f: -1..1 over the cameo (ray tips near .95), px: f
// units per pixel, nr: primary rays, sp: turn (in rays), wk/ws: wink amount and side, sd: seed. One call site.
vec3 spSun(vec2 f,float px,float nr,float sp,float wk,float ws,float sd){
  px=max(px,1e-5);
  float r=length(f)+1e-5,th=spAt(f.y,f.x);
  float bB=spBand(1.),bM=spBand(3.),bH=spBand(6.),kk=min(uP2.y,1.2),sn=uP2.w;
  vec3 gold=mix(vec3(1.,.6,.12),spc2,.12),pale=mix(vec3(1.,.88,.55),spc4,.15),rose=mix(vec3(1.,.16,.3),spc0,.3);
  vec2 ax=f/r;float ls=clamp(dot(vec2(-ax.y,ax.x),vec2(-.62,.78))*2.5,-1.,1.);   // which side of a ray faces the light
  vec3 col=vec3(0.);
  // primary flame rays
  float ra=th*nr/TAU+sp,ri=floor(ra+.5),af=(ra-ri)*TAU/nr;
  float tip=.89+.07*bB+.05*kk,tt=clamp((r-.58)/max(tip-.58,.01),0.,1.);
  float xa=r*(af+.075*sin(r*15.-uP1.x*1.4+ri*1.9)*tt),hw=.1*pow(1.-tt,.8)*(1.+.3*kk*(1.-tt));
  float sdP=max(abs(xa)-hw,max(.58-r,r-tip)),mP=smoothstep(px,-px,sdP),s=xa/max(hw,1e-4);
  float hP=spEL(s*3.5+.5,mix(.1,.74,clamp(.5+.5*s*ls+.3*(1.-abs(s)),0.,1.)),3.5*px/max(hw,1e-3));
  col+=mP*hP*mix(gold,mix(spc0,spc2,mod(ri,2.)),.42)*(.95+.55*bB+.7*kk)+smoothstep(1.4*px,.35*px,abs(sdP))*step(.582,r)*pale*(.7+.6*kk);
  // faceted straight rays between them
  float ra2=ra+.5,ri2=floor(ra2+.5),af2=(ra2-ri2)*TAU/nr,xa2=r*af2;
  float tip2=.78+.09*bM+.04*sn,hw2=.05*(1.-clamp((r-.725)/max(tip2-.725,.01),0.,1.));
  float sdS=max(abs(xa2)-hw2,max(.725-r,r-tip2)),mS=smoothstep(px,-px,sdS)*(1.-mP);
  float hS=spEL(r/.016,mix(.12,.75,.5+.42*sign(xa2)*ls),px/.016);
  col+=mS*(hS*mix(spc1,pale,.3)*(.85+.8*bM+.6*sn)+smoothstep(1.2*px,.2*px,abs(xa2))*pale*.8)
      +smoothstep(1.3*px,.3*px,abs(sdS))*(1.-mP)*step(.725,r)*mix(spc1,pale,.5)*.75;
  // hairline crown: a fan of fine rays whose length follows the spectrum (bass at the top, treble at the bottom)
  float Nh=nr*6.,uh=th*Nh/TAU+sp*6.,wh=Nh/(TAU*r)*px,Lh=.7+.08*spH(floor(uh+.5),sd)+.2*spBand(abs(th)/PI*7.)+.03*spHat;
  float hl=(1.-smoothstep(.3,1.,abs(fract(uh+.5)-.5)/max(wh,1e-5)))*smoothstep(.5,.28,wh)*step(.59,r)*smoothstep(Lh,Lh-.025,r);
  col+=hl*(1.-mP)*(1.-mS)*mix(spc3,pale,.45)*(.85+1.2*bH+1.3*spHat);
  // a nested rosette jewel at the root of each straight ray
  vec2 rq=vec2(r-.665,xa2);float pR=px/.048,rr=length(rq)/.048,rt=spAt(rq.y,rq.x);
  float mR=smoothstep(1.+pR,1.-pR,rr)*(1.-mP);
  float lR=spEL(rr*4.+.18*sin(6.*rt+sp*TAU*2.+ri2*2.4)*min(rr*2.,1.),.34,4.*pR)*step(.5,rr*4.);
  float jw=smoothstep(.3+pR,.3-pR,rr),gl=smoothstep(.14,.04,length(rq/.048-vec2(-.1,.12)));
  col=col*(1.-mR)+mR*(lR*spPick(ri2+floor(sd*5.))*(.75+1.1*bH+1.4*spHat)+jw*mix(spPick(ri2+2.),pale*1.3,gl)*(.8+1.4*bH+1.8*spHat));
  // beaded rim: lit pearls between two rules
  float pN=3.*nr,pa=(fract(th*pN/TAU-sp*1.5+.5)-.5)*TAU/pN;vec2 pv=vec2(pa*r,r-.553)/.017;float pl=length(pv),pP=px/.017;
  float pS=.3+.8*max(dot(vec3(pv,sqrt(max(1.-pl*pl,0.))),vec3(-.5,.62,.6)),0.)+smoothstep(.32,.12,length(pv-vec2(-.32,.38)))*(1.+2.*spHat);
  col+=smoothstep(1.+pP,1.-pP,pl)*smoothstep(.6,.3,pP)*pS*mix(gold,pale,.4)*(1.+.6*bH)
      +(smoothstep(1.3*px,.3*px,abs(r-.528))+smoothstep(1.3*px,.3*px,abs(r-.578)))*gold*(1.+.8*kk+.6*sn);
  // the disc: rose-engine rings on a dome, and the inner sun's small flame rays turning the other way
  vec2 fn=f/.525;float litD=clamp(dot(vec3(fn,sqrt(max(1.-dot(fn,fn),0.))),vec3(-.5,.62,.6)),0.,1.);
  float dD=spEL(r/.0125+.35*sin(2.*nr*th-sp*TAU*1.5),mix(.06,.55,litD),px/.0125*1.2);
  float nI=nr+4.,rb=th*nI/TAU-sp*1.6,rib=floor(rb+.5),afI=(rb-rib)*TAU/nI;
  float tipI=.49+.02*bB+.02*kk,ttI=clamp((r-.405)/max(tipI-.405,.01),0.,1.);
  float xi=r*(afI+.06*sin(r*40.+uP1.y*2.+rib)*ttI),hwI=.05*pow(1.-ttI,.85);
  float sdI=max(abs(xi)-hwI,max(.4-r,r-tipI)),mI=smoothstep(px,-px,sdI);
  float hI=spEL(r/.011,mix(.15,.8,clamp(.5+.5*xi/max(hwI,1e-4)*ls,0.,1.)),px/.011);
  float inD=smoothstep(.525+px,.525-px,r)*step(.4,r);
  col+=inD*((1.-mI)*dD*mix(gold,spc3,.45)*.7+mI*hI*mix(mix(vec3(1.,.42,.08),rose,mod(rib,2.)),gold,.3)*(1.+.6*kk+.4*bB)
      +smoothstep(1.3*px,.3*px,abs(sdI))*pale*.7);
  col+=smoothstep(1.6*px,.4*px,abs(r-.404))*pale*1.1;   // the rim of the face
  // THE FACE (face units: radius 1)
  float pxu=px/.4,ru=r/.4;vec2 u=f/.4;
  if(ru<1.03){
    float pf=1.+.25*kk;
    vec2 c1=u-vec2(.5,-.24),c2=u-vec2(-.5,-.24),cn=u-vec2(0.,-.02);
    float g1=exp(-dot(c1,c1)/.055)*.3*pf,g2=exp(-dot(c2,c2)/.055)*.3*pf,gn=exp(-dot(cn,cn)/.012)*.24,by=u.y-.44,gb=exp(-by*by/.01)*.12;
    float sz=sqrt(max(1.-ru*ru,.03));
    vec2 gH=-u/sz*.8-(c1*g1+c2*g2)*(2./.055)-cn*gn*(2./.012)-vec2(0.,by*gb*(2./.01));
    float H=.8*sz+g1+g2+gn+gb,litF=clamp(dot(normalize(vec3(-gH*.5,1.)),vec3(-.5,.6,.62)),0.,1.);
    // contour engraving: lines across the face that bend over its relief, wide where it is lit; a ring family in the highlights
    float eA=spEL((u.y+.3*H)/.07,mix(.22,.86,litF),length(vec2(0.,1.)+.3*gH)/.07*pxu);
    float eB=spEL((ru-.1*H)/.1,.55*smoothstep(.6,.95,litF),pxu/.1*1.3);
    vec3 fc=max(eA,eB)*mix(gold,pale,.25+.75*litF*litF)*(1.15+.4*bB);
    // halftone blush
    float bl=max(smoothstep(.26,.08,length(c1)),smoothstep(.26,.08,length(c2)));
    float dt=length(fract(u/.06+.5)-.5)*.06-.027*bl;
    fc=mix(fc,rose*(1.+.7*kk),.9*step(.001,bl)*mix(.5*bl,smoothstep(pxu,-pxu,dt),smoothstep(2.5,4.5,.06/pxu)));
    // eyes: almond (two arcs), engraved iris, pupil, glint; the winking side closes to a happy arc
    float op=(1.+.3*sn)*(1.-smoothstep(.35,.65,wk*step(0.,u.x*ws)));
    vec2 e=vec2(abs(u.x)-.34,u.y-.16);
    float ea=.2,b1=max(.15*op,.012),b2=max(.1*op,.008),R1=(ea*ea+b1*b1)/(2.*b1),R2=(ea*ea+b2*b2)/(2.*b2);
    float dU=length(e-vec2(0.,b1-R1))-R1,dL=length(e-vec2(0.,R2-b2))-R2,oE=step(.25,op);
    float mE=smoothstep(pxu,-pxu,max(dU,dL))*oE;
    vec2 ic=e-vec2(.05*sin(uP1.x*.8)*sign(u.x+1e-5),.025*sin(uP1.y*.6+1.)-.01);
    float ir=length(ic),irR=.1*(1.-.08*sn),puR=.045*(1.-.3*sn+.15*kk);
    float iL=spEL(spAt(ic.y,ic.x)*18./TAU,.45,18./(TAU*max(ir,.02))*pxu);
    vec3 eyeC=pale*.4*(.5+.5*spEL(e.y/.035,.45,pxu/.035));
    eyeC=mix(eyeC,mix(spc1,spc3,.5)*(.45+iL)*(1.+.8*bH),smoothstep(irR+pxu,irR-pxu,ir));
    eyeC=mix(eyeC,vec3(.01),smoothstep(puR+pxu,puR-pxu,ir))+vec3(1.,.95,.85)*1.4*smoothstep(.022+pxu,.022-pxu,length(ic-vec2(-.035,.04)));
    fc=mix(fc,eyeC,mE);
    float lid=(smoothstep(.022+pxu,.022-pxu,abs(dU+.004))*step(-.01,e.y)+.6*smoothstep(.01+pxu,.01-pxu,abs(dL))*step(e.y,.01))*step(abs(e.x),ea+.01)*oE;
    float arc=smoothstep(.024+pxu,.024-pxu,abs(length(e-vec2(0.,-.1))-.19))*step(-.03,e.y)*(1.-oE);
    fc=mix(fc,pale*1.25,max(lid,arc));
    // some sections the sun wears engraved shades: dark lenses with a glint raked across them, a gold rim and bridge
    float shd=step(.72,fract(sd*7.31+uSection*.618));
    float sdL=length(max(abs(e-vec2(0.,.01))-vec2(.15,.07),0.))-.07,mL=smoothstep(pxu,-pxu,sdL)*shd;
    float rk=step(.6,fract((u.x+u.y*.8)/.09-uP1.x*.3))*smoothstep(.12,.02,abs(fract((u.x+u.y*.8+.05)/.36)-.5)-.08);
    fc=mix(fc,mix(vec3(.01,.008,.03),pale*1.2,rk*(.5+1.5*spHat)),mL);
    fc=mix(fc,gold*1.3,shd*max(smoothstep(.02+pxu,.02-pxu,abs(sdL)),smoothstep(pxu,-pxu,max(abs(u.x)-.15,abs(u.y-.2)-.02))));
    // brows (they jump on the snare), engraved across
    float bx=abs(u.x)-.34,sdBr=max(abs(u.y-(.43+.08*sn+.03*kk-1.6*bx*bx+.06*bx))-.03*(1.-smoothstep(.05,.22,abs(bx))),abs(bx)-.22);
    fc=mix(fc,pale*(.55+.55*spEL(bx/.02,.55,pxu/.02)),smoothstep(pxu,-pxu,sdBr));
    // nose: one curved stroke
    vec2 nq=u-vec2(.05,-.02);
    fc=mix(fc,pale*.95,smoothstep(pxu,-pxu,max(max(abs(length(nq)-.1)-.016,nq.x-.02),nq.y-.04)));
    // the grin: opens on the kick, sings with the mids; teeth, tongue, one bold rule round the lips, dimples
    float W=.47+.05*kk,om=.05+.17*bM+.17*kk+.06*sn,yc=-.33+.75*u.x*u.x,en=1.-min(u.x*u.x/(W*W),1.),yu=yc+om*.28*en,yl=yc-om*en;
    float sdM=max(max(yl-u.y,u.y-yu)/sqrt(1.+2.25*u.x*u.x),abs(u.x)-W);
    float te=smoothstep(yu-.05-pxu,yu-.05+pxu,u.y);
    vec3 mc=mix(rose*.2,pale*(.45+.4*smoothstep(.004,.01+pxu,abs(fract(u.x/.075+.5)-.5)*.075)),te);
    mc=mix(mc,mix(rose,vec3(1.,.45,.55),.5)*(.9+.5*bM),smoothstep(.13+pxu,.13-pxu,length(u-vec2(.04*sin(uP1.x),yl+.07)))*(1.-te));
    fc=mix(fc,mc,smoothstep(pxu,-pxu,sdM));
    vec2 dq=vec2(abs(u.x)-W-.02,u.y+.33-.75*W*W);
    fc+=pale*(1.2*smoothstep(.02+pxu,.02-pxu,abs(sdM))*step(abs(u.x),W+.02)+.9*smoothstep(.012+pxu,.012-pxu,abs(length(dq)-.05))*step(0.,dq.x));
    col+=fc*smoothstep(1.+pxu,1.-pxu,ru);
  }
  return col;
}
// (v19) the boss the emblem sits on: engine-turned sunburst rays and rose rings, in the dark parts only
vec3 spBoss(vec2 e,float th,float pu,float sd){
  float r=length(e)+1e-4;vec2 er=e/r;vec4 Jr=vec4(er*pu,vec2(-er.y,er.x)*pu/r);
  float hs=spH(sd,3.9),Nr=floor(5.+hs*4.)*24.,Rn=floor(4.+hs*5.);
  // two counter-wound spirals crossing in an engine-turned lattice, and lobed rose rings over them
  float s1=.26+.1*hs,u1=th/TAU+s1*r,u2=th/TAU-s1*r+uP1.x*.02;
  float ra=spHair(Nr*u1,Nr*length(Jr.zw/TAU+s1*Jr.xy))+spHair(Nr*u2,Nr*length(Jr.zw/TAU-s1*Jr.xy));
  float ri=spFL(r,th,20.,Rn*2.,.016+.02*hs,-uP1.y,0.,Jr);
  vec3 o=(ra*mix(spc3,spc4,.3)*.2+ri*mix(spc2,spc1,.5)*.2);
#if HD>=1
  for(int k=SPK0;k<SPNF+2;k++){
    float fk=float(k),hk=spH(sd+fk,fk+1.3);
    float rk=spFL(r,th,20.*(2.+fk*1.1),Rn*(fk+2.),.0035/(1.+.5*fk),(mod(fk,2.)*2.-1.)*uP1.x*(.4+fk*.2)+hk*TAU,0.,Jr);
    o+=rk*spCol(hk+fk*.17)*.11;
  }
#endif
  return o*smoothstep(.885,.915,r)*(1.+.9*uO1.x+.8*uB1.x+.9*uB2.z+.8*uO2.w);   // only the band outside the disc: the disc stays black
}
vec3 spEmb(vec2 e,float th,float ty,float a,float sd){
  float r=length(e)+1e-5,pu=max(length(vec2(dFdx(e.x),dFdy(e.x))),1e-5),sp=max(3.6*pu,.04),g0=step(ty,.34),gS=step(.34,ty)*step(ty,.67);
  vec2 s=e/.88;float nz=sqrt(max(1.-dot(s,s),.004));vec3 n0=vec3(s,nz);
  float i=floor(fract(sd*7.13)*2.999),sa=TAU/(5.+i+step(1.5,i));   // 5, 6 or 8 points
  float th2=th+a*.25,aa=th2-floor(th2/sa+.5)*sa;
  vec2 lp=r*vec2(cos(aa),abs(sin(aa)))-vec2(.9,0.),dd=normalize(.42*vec2(cos(sa*.5),sin(sa*.5))-vec2(.9,0.));
  float sdd=lp.x*dd.y-lp.y*dd.x;
  // relief height, outline (m > 0 inside) and the two engraved fields (the sun reuses the globe's disc outline)
  float g1=max(g0,gS),h=mix(max(-sdd,0.)*1.6,nz*.88,g1),m=mix(-sdd,.88-r,g1);
  float u1=mix(r*sin(aa)/sp,asin(clamp(dot(n0,vec3(.26,.93,.26)),-1.,1.))*max(3.,floor(.88/sp)),g0);
  float u2=mix(sdd/sp,(spAt(dot(n0,vec3(.963,-.269,0.)),dot(n0,vec3(.0699,.2504,-.9655)))+a)*clamp(floor(2.75/sp)*2.,6.,48.)/TAU,g0);
  float kS=th*1.9099+a*.12,afS=(fract(kS)-.5)*.5236;   // the sun: wavy face rings and ray hatching
  u1=mix(u1,r/sp+.22*sin(th*9.+a*.3),gS);u2=mix(u2,r*afS/(sp*.75),gS);
  vec3 n=normalize(vec3(-dFdx(h)/pu,-dFdy(h)/pu,1.)),L=vec3(-.48,.6,.64);
  float sh=clamp(dot(n,L),0.,1.);
  vec2 w=vec2(length(vec2(dFdx(u1),dFdy(u1))),length(vec2(dFdx(u2),dFdy(u2))));
  vec2 d=abs(fract(vec2(u1,u2)+.5)-.5),lw=vec2(mix(.08+.14*gS,.58+.2*gS,sh),mix(.62*smoothstep(.5,.95,sh),.62,gS));
  vec2 c=mix(lw,smoothstep(lw*.5+w*.7,lw*.5-w*.7,d),smoothstep(.36,.22,w));
  float inm=smoothstep(-pu,pu,m);
  vec3 col=inm*(c.x*mix(spc3,spc1,sh)*1.2+c.y*mix(spc2,vec3(1.),.35))*(1.+.8*uO1.x+.5*uB1.x*sh*sh);
  col*=1.-gS;   // (v21) the sun itself is drawn by spSun, once per pixel, in realm()
  // (v19) a hairline a third of the pitch, engraved in the dark gaps once the pixels allow (zoom in: the emblem keeps going)
  float hgap=(1.-max(c.x,c.y))*(1.-smoothstep(.04,.26,dot(col,vec3(.33))))*(1.-gS);vec2 hd=abs(fract(vec2(u1,u2)*3.+.5)-.5),wh=w*3.;
  vec2 hc=(vec2(1.)-smoothstep(vec2(.05),wh*1.15+.05,hd))*smoothstep(vec2(.36),vec2(.16),wh);
  col+=inm*hgap*(hc.x*mix(spc3,spc1,sh)+hc.y*spc2)*.26*(1.-.4*gS);
#if HD>=1
  // a further hairline, nine to the pitch, in Native and above
  vec2 hd9=abs(fract(vec2(u1,u2)*9.+.5)-.5),wh9=w*9.;
  vec2 hc9=(vec2(1.)-smoothstep(vec2(.05),wh9*1.2+.05,hd9))*smoothstep(vec2(.36),vec2(.16),wh9);
  col+=inm*hgap*(hc9.x*spc1+hc9.y*spc3)*.09;
#endif
  return col+spCov(abs(m)/pu)*mix(spc4,vec3(1.),.3)*1.3;
}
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
float spPrint(vec2 p){float s=sin(p.x*9.+spSd*9.)+sin(p.y*13.+spSd*5.)+.5*sin((p.x+p.y)*17.+spSd*13.);return smoothstep(HD>=1?.45:.95,HD>=1?.75:1.25,s);}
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
vec3 spBg(vec2 p){
  vec3 base=mix(spc3,spc0,.5+.5*sin(p.x*.9+p.y*.4))*.012*(1.+1.3*spBand(1.));   // faint iris printing
  float bgb=spBand(1.),k=TAU/.21,a=.026*(1.+2.5*bgb),sp=max(HD>=2?.0175:.0125,5.*spPx*SPQ);
  float l=spLine((p.y+a*sin(p.x*k+uP1.x))/sp,spPx*length(vec2(a*k*cos(p.x*k+uP1.x),1.))/sp);
  vec3 pc=mix(spc2,spc4,.5+.5*sin(p.x*1.1+p.y*.6+uP3.y*TAU));
  vec3 c=base+l*(.26+.34*bgb)*smoothstep(.0034,.0018,spPx)*pc;
  // (v19) paper: a second, widely spaced wave family crossing the first. The paper stays black between the lines; finer ground
  // printing is confined to islands (spPrint), so large areas of deep black always remain, at every tier.
  float k2=TAU/.35,a2=.02*(1.+1.8*spBand(3.)),l2=spHair((p.x+a2*sin(p.y*k2-uP1.y))/.0135,spPx*length(vec2(a2*k2*cos(p.y*k2-uP1.y),1.))/.0135);
  float pm=spPrint(p);
  c=mix(c,spc3*(1.+1.1*uB1.x),l2*.3*pm);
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
  // (v21) the engraving breathes: lines swell with the kick and the bass
  spDt=clamp(uDetail,1.,16.);spPx=max(1./(uRes.y*Zm),1e-5);spLW=(1.2+(.9*spKW+.3*clamp(uM1[0][1],0.,1.))*smoothstep(.2,.45,Zm))*pow(SPSS,.5);   spHat=max(uHat,uO2.w);spHp=uP3.z;spLA=clamp(uM1[2][2]+.5*uO2.x*uM1[2][2]+.25*uO2.x,0.,1.2);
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
  spSd=sd;vec3 col=spBg(p*.86+vec2(.31,-.17));float so=0.,soT=0.,sDy=1.,sF=0.,sP=1.,sO=0.,sI=0.;vec2 sL=vec2(0.,1.);
  float br=clamp(uP1.z,.84,1.1);
  vec2 aq=abs(q),sq=step(0.,q)*2.-1.,ab=abs(xs)-1.5*NP;
  bool mOn=false;vec2 mq=q;float mR=.1,msd=nsd,mdir=1.,mh=1.,mhub=0.,mP=1.;
  // strip zone parameters: v across (0..1), X along (radians), width, period, band, colour offset, fade, design scale
  float zv=.5,zX=0.,zw=.1,zc=1.,zb=0.,zt=0.,zf=0.,zds=1.,zcy=.12,zps=1.;int zz=20;
  vec3 mt=vec3(0.,-1.,1.);float mtS=0.;
  const float W=.878,H=.478;
  float fx=9.,fw=.034,inN=0.,kbS=0.,upM=1.;vec3 nl=vec3(0.);
  float sunW=0.,sunPx=1.,sunNr=12.,sunSp=0.,sunG=1.,sunSd=0.;vec2 sunF=vec2(0.);   // (v21) the sun job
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
    kbS=uP2.y*exp(-pow((aq.x/W-uP2.x*.7)/.06,2.));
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
      col*=.2;upM=0.;
      float pitch=clamp((W-fi-.024)/2.63,.08,.33);
      float fsp=max(.0105,4.4*spPx*SPQ),fk=clamp(floor(q.x/pitch+.5),-2.,2.),bnd=spBand(fk+3.);
      vec2 ctr=vec2(fk*pitch,min(.046,pitch*.16)*(mod(fk,2.)*2.-1.)*(1.+.75*bnd));
      vec2 da=q-ctr;float ra=length(da)+1e-4,ta=spAt(da.y,da.x);
      // nested petal outlines u = N r / Rf(theta), two strands half a petal apart
      float Rg=max(.025,min(pitch*.4*min(br,1.),(H-abs(ctr.y)-fi-.014)/1.27)),e=.25+.6*bnd,kg=4.+floor(spH(nsd+fk,3.3)*5.),Ng=max(2.,floor(Rg/fsp)),ct=cos(kg*(ta+uP1.x*(1.-2.*mod(fk,2.))));
      float R1=Rg*(1.-.5*e+.5*e*ct),R2=Rg*(1.-.5*e-.5*e*ct),g1=Ng*ra/R1,g2=Ng*ra/R2,inF=step(ra,Rg*1.12),rq=length(q);
      float lA=spLine(mix(rq/fsp+.3*sin(q.x*9.+q.y*5.+uTime*.2),g1,inF),mix(1.05,Ng*1.15*fsp/R1,inF)*spPx/fsp)*mix(1.,step(g1,Ng+.5),inF);
      float lB=spLine(g2,Ng/R2*spPx*1.15)*step(g2,Ng+.5)*inF;
      float fade=smoothstep(.02,.06,min(W-aq.x,H-aq.y)-fi),kb=(ra/Rg-uP2.x)*8.3;
      // (v19) filigree: a finer petal family between the petals and fine rings on the ground around them
      float kf=kg*2.+1.,ctf=cos(kf*(ta-uP1.x*.5)),Rf=Rg*(.74+.26*ctf*(.55+.45*bnd)),uf=Ng*2.*ra/Rf,lfi=spHair(uf,Ng*2.3/Rf*spPx*1.15)*step(uf,Ng*2.+.5)*inF;
      float lgr=spHair(rq/(.5*fsp)+.5*sin(q.x*14.-q.y*9.-uTime*.13),spPx/(.5*fsp)*1.05)*(1.-inF);
      float rv=(ra-Rg*1.1)/(Rg*.13),rm=step(0.,rv)*step(rv,1.),Mr=floor(TAU*Rg*1.16/max(.0075,3.8*spPx*SPQ));
      float reed=spLine(ta/TAU*Mr+rv*(1.+2.5*bnd)*(1.-2.*mod(fk,2.)),Mr/TAU/ra*spPx*1.25)*rm;
      lA*=1.-rm*(1.-inF);lgr*=1.-rm;
      nl+=(reed*spPick(fk+3.)*(.45+1.1*bnd)+spCov(abs(ra-Rg*1.245)/spPx)*.55*spc4)*fade;
      float reg=spCov(abs(ra-Rg*1.205)/spPx);
      float hand=.5+.5*cos(ta*6.+uMT*.46*(1.-2.*mod(fk,2.)));
      nl+=mix(spc4,spPick(fk+1.),hand)*reg*fade*(.12+.46*bnd*hand);
      nl+=(lfi*spPick(fk+1.)*(.5+.5*bnd)*gl0(bnd)+lgr*.2*spc3)*fade;
      float gl=mix(.6,.55+.9*bnd+1.2*uP2.y*max(1.-kb*kb*.4,0.),inF);   // the kick ring rides out through each flower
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
      // (v21) five suns at the hearts of the flowers (drawn once per pixel by spSun, below)
      float cameoR=Rg*.78;
      sunW=1.-smoothstep(cameoR-spPx,cameoR+spPx,ra);sunF=da/cameoR;sunPx=spPx/cameoR;sunNr=10.+2.*mod(fk+2.,3.);
      sunSp=(1.-2.*mod(fk,2.))*uP1.x*.14;sunG=(.8+.25*bnd)*fade;sunSd=fract(nsd+fk*.31);
      // the hubs: a jewel per flower, and a fine stem ring under each
      nl+=(spCov(abs(ra-Rg*1.08)/spPx)*.6*spc4)*fade;
    }else if(lay<.5){
      // one grand medallion holding an emblem, two satellite rosettes counter-rotating beside it
      mOn=true;mR=.278*br;mP=br;mh=1.19;mhub=1.;fx=.6*side;
      vec2 sq2=q-vec2(sq.x*.58,0.);
      if(length(q)>mR*1.03&&length(sq2)<.18){float ps2=br*(1.+.3*spBand(4.+2.*side*sq.x));mP=ps2;mq=sq2;mR=.135*ps2;msd=fract(nsd+.61);mdir=-1.;mh=1.08;mhub=0.;}
    }else if(lay<1.5){
      // tiled medallions: rows slide in opposite directions, neighbours counter-rotate like gears.
      // sub 0: big and small alternate; sub 1: a hero emblem medallion holds the centre and the passing satellites
      // shrink around it; sub 2: both. The tile scale breathes per phrase (uP5.y).
      float ts=clamp(uP5.y,.83,1.17),py=(H-fi)*.66,pp=.37*ts,row=clamp(floor(q.y/py+.5),-1.,1.),rd=1.-2.*step(.5,mod(row,2.));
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
  if(mOn){o+=spMedGeo(mq,thq,mR,msd,mdir,mh,mhub,gm,occ,mtm,rs,rc);if(mtm.y>=0.){mt=mtm;mtS=0.;}}
  // one bead-chain separator per pixel: the medallion's ring or the strip's, whichever is nearer
  float ur=float(mOn&&(sI<=0.||abs(rs.x)<abs(sDy)));
  float sl=spSep(mix(sDy,rs.x,ur),mix(sF,rs.y,ur),mix(sP,rs.z,ur),mix(sO,rs.w,ur),mix(sL,vec2(.48*sin(thq)+.6*cos(thq),.6*sin(thq)-.48*cos(thq)),ur));
  sl*=1.+.75*(uB2.z+uB2.w)+1.8*spHat+.7*uP2.w+.5*uP2.y;o+=sl*ur*rc;so+=sl*(1.-ur)*sI;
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
#if HD>=1
  // (v19) the top zone is evaluated at many analytic sub-pixel taps from Native up: crossing hairlines and ornament resolve cleanly
  vec4 Jg=vec4(dFdx(g.v),dFdy(g.v),dX);vec3 zs=vec3(0.);
  for(int si=SPK0;si<SPNS;si++){
    float fi=float(si)+.5;vec2 t0=vec2(fract(fi*.7548)-.5,fract(fi*.5698)-.5);SpG g2=g;g2.v+=dot(t0,Jg.xy);g2.X+=dot(t0,Jg.zw);
    zs+=spZone(g2,Jg);
  }
  o+=zs/float(SPNS)*step(.003,g.fade)*(1.-hub);
#else
  o+=spZone(g,vec4(dFdx(g.v),dFdy(g.v),dX))*step(.003,g.fade)*(1.-hub);
#endif
  float ety=spH(msd,6.6);ety=mix(ety,.5,step(1.5,lay)*step(lay,3.5)*mhub*step(.25,ety));   // banknote/triptych heroes: mostly the sun mascot
  vec3 emb=spEmb(mq/max(gm.wid,1e-3),thq,ety,uP1.y*mdir*.7,msd)*(1.+.25*uB1.x+.7*uO1.x);
  o+=hub*emb;
  o+=hub*spBoss(mq/max(gm.wid,1e-3),thq,spPx/max(gm.wid,1e-3),msd)*(1.-smoothstep(.02,.22,dot(emb,vec3(.33))));
  o=o*(1.-spPS)+spPC;
  col=col*(1.-.8*occ)*(1.-.6*shd)+so*(1.-occ)*mix(spCol(soT+uP3.y+.12*(uB1.z+uB1.w)),vec3(1.,.7,.24),.22*uP2.w)*(1.+2.6*uP2.w+2.*uP2.y+.9*spHat+.4*uB2.z)+o+nl*(1.+1.2*uP2.w);   // (v21) frames flare gold on the snare
  // (v21) THE SUN, one evaluation per pixel: the hub emblem of a medallion (when its emblem is the sun) or a garden flower
  {float gSh=hub*step(.34,ety)*step(ety,.67),hw0=max(gm.wid,1e-3)*.88;
   if(gSh>.5){sunF=mq/hw0;sunPx=spPx/hw0;sunW=smoothstep(1.+sunPx,1.-sunPx,length(sunF));sunNr=12.;sunSp=uP1.x*mdir*.08;sunG=1.+.25*uB1.x;sunSd=msd;}
   if(sunW>.002){float k3=floor(uP3.y);col=mix(col,spSun(sunF,sunPx,sunNr,sunSp,mod(k3,16.)/15.,step(15.5,k3)*2.-1.,sunSd)*sunG,sunW);}}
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
    float msk=smoothstep(.2,.3,rb/Rb)*smoothstep(1.02,.94,rb/Rb),kr=uP2.y*exp(-pow((rb/Rb-uP2.x*.3)/.07,2.));
    vec3 lc=(spCol(rb*.35+uP3.y+.5)*l1*(.5+.5*bl+.5*uB2.z+.4*uB2.w+1.2*kr)+spc4*l2*min(2.*kr,1.))*(1.-inN);
    col=max(col,lc*fz*msk*.95);   // (max: the rosette fills the paper between the notes' lines, never washes them)
    // the rosette's rim: a rule that flashes on the kick
    col+=fz*spCov(abs(rb-Rb)/spPx)*spc4*(1.2+2.5*uP2.y);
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
  // (v21) security threads: metallic ribbons on their own nearer plane (they slide against the notes as the camera moves).
  // They weave: in the windows they lie on top, bevelled, with engraved dashes and a glint the hats send along them;
  // between the windows they run under the print, seen only through the dark of the paper. Bass swells their wave, the
  // snare lights them.
  {vec2 pt=p*1.12+vec2(.37,.21);float tpx=spPx*1.12;
   for(int k=0;k<2;k++){
     float fk=float(k),S=mix(3.4,4.3,fk),an=mix(.43,-.64,fk);vec2 nT=vec2(cos(an),sin(an)),tT=vec2(-nT.y,nT.x);
     float dA=dot(pt,nT),cl=floor(dA/S+.5),al=dot(pt,tT)+(1.-2.*fk)*uMT*.04,hw=.013;
     float dd=dA-cl*S+.016*(1.+1.6*spBand(1.))*sin(al*7.+cl*2.1+uP1.y);
     float m=smoothstep(hw+tpx,hw-tpx,abs(dd))*smoothstep(.35,1.,hw/tpx),win=step(.4,fract(al/.31+cl*.37+fk*.5));
     float a=dd/hw,dash=step(abs(a),.5)*step(.45,fract(al/.017))*smoothstep(.3,.6,.017/tpx*.5);
     float gl=smoothstep(.05,.0,abs(fract(al*.4-uP3.z*.05+fk*.3)-.5))*(.4+2.2*spHat);
     vec3 tc=spCol(al*.6+cl*.31+fk*.5)*(.5+.55*(.5-.5*a))*(1.-.75*dash)*(1.+.9*uP2.w+.6*uB2.z)+mix(spc4,vec3(1.),.4)*(smoothstep(.62,.9,abs(a))*.9+gl);
     float und=m*(1.-win)*(1.-smoothstep(.04,.2,dot(col,vec3(.2126,.7152,.0722))));   // under the print: only in the dark
     col=mix(col,tc,m*win)+tc*und*.45;
   }}
  // (v18) the kick: a soft wave of light crossing the whole note (a moving ring, never a full-frame flash)
  {float kd=(length(q)/.9-uP2.x*.28)/.19;col*=1.+(.26+.46*smoothstep(.2,.7,Zm))*uP2.y*exp(-kd*kd);
   col+=uP2.y*exp(-kd*kd*6.)*mix(vec3(1.,.68,.18),spCol(spAt(q.y,q.x)/TAU+uP3.y),.45)*.2*inN;}   // its crest: a thin gold ring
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
