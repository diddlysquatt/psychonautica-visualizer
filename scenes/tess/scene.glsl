const R_TESS = `
// TESS4. Neon line art of four-dimensional polytopes: tesseract, 16-cell, 24-cell, 5-cell, duoprisms (6-6, 4-9, 3-12,
// 8-8 Clifford-torus grid), six of the 600-cell's Hopf great circles and Hopf keyrings (linked great circles on two
// tori).
// Vertices and edges are enumerated procedurally, rotated by a 4D rotation integrated in JS (rotation planes change
// on phrases; bass drives the speed, kicks deliver smoothed impulses), projected 4D -> 3D -> 2D in perspective and
// drawn as analytic lines anti-aliased against the pixel footprint (never thinner than 1.5 px, so they stay crisp
// when upscaled). Edge families light with the mid bands, vertices throw crisp sparks on highs/air onsets.
// Formations: NEST (endless zoom of nested shells), CORE (hero with an inner shell and a satellite ring;
// centred / mirrored twins / off-centre), GRID (columns scrolling up and down, column = frequency) and FLY (a
// honeycomb fly-through: lattice planes of polytopes rushing at the camera).
// Behind everything: a colossal lattice of giant polytopes with light trains on their edges (revealed when the view
// pulls back: mouse zoom below 1, breakdowns and vista phrases), a parallax constellation field with lattice lines,
// nebula, stars, light beams and a spectrum ring.
// uP1 + uM1 = the global 4D rotation G (columns 0-2; column 3 rebuilt)
// uP2 (types a+16b+256c+4096d, form, heroX, heroY) | uP3 (breathe,explode,build,-) | uP4 (snareT,flash,hatPh,1000*kick+shrink)
// uP5 (colours 0-2 packed, travel) | uM2 (src xyz, view zoom, dW, twin, layout+2*ringN, colour 3 packed, pulse)
mat4 tsR,tsG;vec2 tsP,tsQ,tsH;
float tsHotK,tsVrK,tsSpread,tsS,tsDW,tsLW,tsI,tsT,tsEx,tsPx,tsVR,tsSnT,tsFl,tsHp,tsHat,tsHz,tsHzK,tsMir,tsTA,tsTB,tsTC,tsTD,tsForm,tsTw,tsZs,tsPulse,
  tsBst,tsBK,tsAB,tsAM,tsAH,tsAmp,tsHatE,tsRingN,tsLay,tsGc,tsCd,tsSd,tsFlip,tsShr,tsBeadN,tsVRm,tsKH,tsZE,tsLz,tsSpk,tsKick,tsUnf,tsUsc;
vec4 tsSrc,tsBand,tsBOn,tsUA,tsUsh,tsLo,tsKS;vec3 tsAcc,tsLatC,tsHeroC,tsInC;float tsClr;   // (5 Dec) tsInC: the hero's inner shell; tsClr: the clearing round the hero (1 open, 0 in the middle)
vec2 tsWF,tsWA;
// (6 Dec) tsDw: the troupe's dance weights (wave, spiral, breathe); tsStr: the hero's edges drawn as three fine strands
vec3 tsDw;float tsStr,tsBu,tsKc;   // (9 Dec, round 2) tsBu build, tsKc the troupe's eased kick count
// (8 Dec) role colours: the troupe's three groups (one clear hue each, far from the hero's palette); tsRc / tsRc2 the current
// draw's outer and inner colour, tsRk how much they replace the palette gradient
vec3 tsJ0,tsJ1,tsJ2,tsRc,tsRc2;float tsRk;
// (8 Dec) a second shape inside the current draw (a shape within a shape, or its waltz partner): type (-1 none), scale ratio,
// colour, offset from the centre (p units) and its own 4D turn; per-slot copies for the two per-pixel slots (x near, y far)
float tsN2,tsS2,tsT2;vec2 tsO2;vec4 tsA2;
vec4 tsXin,tsXo2;vec3 tsXc0,tsXc1,tsYc0,tsYc1;vec2 tsXrk;float tsGi,tsFlw,tsPw,tsTwi,tsSpn;
// (28 Nov, Claude) the hero is drawn on top: tsCov is how much of this pixel its lines (and a pixel round them) cover
float tsCov,tsCvOn;
#ifndef PHONE
float tsPose;  // slow section offset, -1 .. 1, zero for the original arrangement
#endif
float tsSgn;   // (10 Dec) the signed distance across a hero bar, for its close-up finish
#ifdef PHONE
float tsFOn;   // (phone) 1 when the current draw fills faces (so its edges keep the face parity)
#endif
float tsSq(float x){return x*x;}
// how strongly a kick shockwave front is passing over the point c right now (light and a smoothed size swell)
float tsWv(vec2 c){float l=length(c-tsH);return exp2(-tsSq((l-tsWF.x)*6.))*tsWA.x+exp2(-tsSq((l-tsWF.y)*6.))*tsWA.y;}
// one of the eight shaped bands by index (0 sub, 1 bass, 2-5 low-mid .. presence, 6 high, 7 air): each satellite
// listens to its own band, so the field shows the spectrum, not only the hero
float tsBandOf(float k){k=mod(floor(k),8.);vec4 a=vec4(equal(vec4(k),vec4(0,1,2,3))),b=vec4(equal(vec4(k),vec4(4,5,6,7)));
  return dot(a,vec4(tsLo.xy,tsBand.xy))+dot(b,vec4(tsBand.zw,tsLo.zw));}
vec4 tsE(int i){return vec4(equal(ivec4(i),ivec4(0,1,2,3)));}
vec3 tsHex(int h){vec3 c=vec3(float((h>>16)&255),float((h>>8)&255),float(h&255))/255.;return c*c;}
// the visit's palette (four hand-curated colours, cross-faded and turned by the visit hue and the engine's global hue
// drift in JS) arrives packed as 24-bit ints
vec3 tsK0,tsK1,tsK2,tsK3;mat4x3 tsKM;
// (8 Dec) a vivid colour of hue h, levelled so a blue reads as bright as a yellow
// (9 Dec) a jewel colour of hue h: twelve designed gem colours round the wheel (ruby, fire opal, topaz, peridot, emerald, jade,
// aquamarine, sky sapphire, sapphire, tanzanite, amethyst, rubellite) instead of the plain red-green-blue of a pure hue
const vec3 tsJW[12]=vec3[12](vec3(1.,.165,.333),vec3(1.,.42,.17),vec3(1.,.76,.18),vec3(.72,.9,.18),vec3(.18,.88,.48),vec3(.12,.88,.69),
  vec3(.165,.85,.94),vec3(.165,.61,1.),vec3(.24,.36,1.),vec3(.48,.3,1.),vec3(.75,.3,1.),vec3(1.,.24,.68));
vec3 tsHueC(float h){float x=fract(h)*12.;int i=int(x);vec3 c=mix(tsJW[i],tsJW[(i+1)%12],smoothstep(0.,1.,fract(x)));c*=c*.45+.55;c=max(mix(vec3(dot(c,vec3(.2126,.7152,.0722))),c,1.35),0.);return c*(.6/(.2+dot(c,vec3(.2126,.7152,.0722))));}   // a softer gamma than the palette's: the gem's own tone, not a primary   // (10 Dec, owner: "the colours seem kind of muted") a third more chroma, same hue: jewels, not pastels
void tsPalInit(){
  tsK0=tsHex(int(uP5.x));tsK1=tsHex(int(uP5.y));tsK2=tsHex(int(uP5.z));tsK3=tsHex(int(uM2[2].y));tsKM=mat4x3(tsK0,tsK1,tsK2,tsK3);
  float rh=uM2[0].y;tsJ0=tsHueC(mod(rh,256.)/255.);tsJ1=tsHueC(mod(floor(rh/256.),256.)/255.);tsJ2=tsHueC(floor(rh/65536.)/255.);
}
// cyclic gradient through the four colours: smooth hat weights times the palette matrix (cheap, no indexing),
// with a little chroma lift so the half-way blends never grey out
vec3 tsGrad(float t){
  vec4 w=smoothstep(0.,1.,max(1.-abs(fract(t-vec4(0,.25,.5,.75)+.5)*4.-2.),0.));
  vec3 m=tsKM*w;return max(m+(m-dot(m,vec3(.3333)))*(.15+2.4*(w.x*w.y+w.y*w.z+w.z*w.w+w.w*w.x)),0.);
}
// an edge's colour: the palette gradient, or (troupe) its group's own hue with a little light and shade by edge family
vec3 tsCl(float t){return mix(tsGrad(t),tsRc*(.8+.4*fract(t*2.3)),tsRk);}
// one of the three role colours by index (any integer)
vec3 tsJk(float k){return mat3(tsJ0,tsJ1,tsJ2)*vec3(equal(vec3(mod(floor(k+.5),3.)),vec3(0.,1.,2.)));}
mat4 tsRot(vec4 g){
  vec4 c=cos(g),s=sin(g);
  mat4 D1=mat4(c.x,0,0,s.x, 0,c.y,s.y,0, 0,-s.y,c.y,0, -s.x,0,0,c.x);
  mat4 D2=mat4(c.z,s.z,0,0, -s.z,c.z,0,0, 0,0,c.w,s.w, 0,0,-s.w,c.w);
  return D1*D2;
}
// 4D perspective (eye on +w) -> 3D perspective -> screen. xy local screen, z depth 0..1, w 4D depth
vec4 tsProj(vec4 v){
  vec4 r=tsR*v;
  vec3 q=r.xyz*(tsDW/(tsDW-r.w));
  return vec4(q.xy*(4./(4.-q.z)),clamp(.5+.2*q.z+.32*r.w,0.,1.),r.w);
}
// vertex ring and spark: drawn by every incident edge (at its nearer endpoint) at 1/degree strength, so the sum
// equals one (and they fly apart with their edges in an explosion); no separate vertex loop
void tsVert(vec2 c,float vz,vec3 col,float fl){
  vec2 dq=(tsQ-c)*tsS;float d=length(dq);
  float rr=tsVR*(.45+.9*vz)*(1.+.75*tsHatE+.45*tsSpk);
#ifdef PHONE
  // (phone) exact early out: beyond the spark's reach and the girdle's outer edge every term below is zero
  if(d>max(rr*(1.5+4.6*tsSpk),rr*1.2+tsLW*.55+tsPx)+tsPx)return;
#endif
  float w=tsLW*.55,ang=atan(dq.y,dq.x+1e-7);
  // (8 Dec) the vertex is a small cut gem: a hexagonal girdle turning a twelfth on each beat, a table and star facets inside it
  float gp=uSeed.y*TAU+vz*2.1+(floor(uP5.w)+smoothstep(0.,.3,fract(uP5.w)))*.5236,sa=mod(ang+gp,1.0472)-.5236,dh=d*cos(sa)*1.1547;
  float ring=clamp((w-abs(dh-rr))/tsPx+.5,0.,1.);
  // crisp four-point spark (highs / air): two thin crossed lines
  float spk=clamp((tsPx*.7-min(abs(dq.x),abs(dq.y)))/tsPx+.5,0.,1.)*tsSq(max(0.,1.-d/(rr*(1.5+4.6*tsSpk))))*tsSpk;
  float nd=clamp((rr*.2-d)/tsPx+.5,0.,1.)*.8;   // (8 Dec) the dashed notch ring is gone (it read as a target close up)
  if(rr>tsPx*5.&&d<rr*1.2)nd+=clamp((w*.7-abs(dh-rr*.5))/tsPx+.5,0.,1.)+clamp((w*.6-d*abs(sin(.5236-abs(sa))))/tsPx+.5,0.,1.)*step(rr*.5,dh)*step(dh,rr);
  // The joints are cut stones. Opposite facets trade light as the four
  // dimensional vertex turns; the band of its incident edges tints the cut.
#ifdef PHONE
  if(rr>tsPx*3.2 && d<rr*.79 && uDetail>.55){   // (phone) at the minimum detail the cut is weighted under 1%: skipped
#else
  if(rr>tsPx*3.2 && d<rr*.79){
#endif
    vec2 facet=dq/max(rr,tsPx);
    float phase=(uSeed.y+vz*.27)*TAU,edgeAngle=ang+phase;
    float side=floor(edgeAngle/(TAU/6.));
    vec3 enamel=tsGrad(vz*.5+side*.055+uSeed.z*.4);
    float face=.5+.5*cos((side+.5)*TAU/6.-phase-.9);
    float stone=(1.-smoothstep(.48,.72,length(facet)))*smoothstep(3.2,6.8,rr/tsPx);
    tsAcc+=enamel*(.12+.4*face+.4*fl)*stone*tsI*tsVrK*smoothstep(.42,2.18,uDetail);   // (8 Dec) lighter: a cut gem, not a filled tile
  }
  tsAcc+=col*tsI*tsVrK*((.25+vz)*ring*(.8+2.*fl+3.*tsHatE)+spk*2.2+nd*(.3+.5*vz)*(.5+3.2*tsSpk+1.5*fl));
}
// (9 Dec) THE HERO AS A DESIGNED OBJECT. Its edges are shaped bars (a bright core, a body in the colour of its 4D layer: the outer
// structure, nearer the 4D eye, in the palette's first family, the inner in the second; a black keyline round each), near bars wider
// and brighter and laid over the far ones by a two-layer depth composite per pixel; jewelled vertices; the faces are glass panes
// with an inset lead line. Bass widens the bars, the kick sends a pulse of light through the 4D body (a front sweeping from the outer
// cell to the inner one or back, running along the connecting edges from vertex to vertex), the mids run colour along the bars,
// the hats strike stars from the gems.
vec3 tsTpC,tsBkC,tsFcC,tsSpC;float tsBD,tsTpA,tsBkA,tsTpZ,tsFcA,tsFPar,tsFMin,tsFW,tsBHw,tsBW,tsMph,tsMidX,tsBassX,tsKF,tsKA,tsFk;
void tsLayer(vec3 c,float a,float z){
  // branch-free: a nearer layer takes the top and the old top goes over the back; a farther one goes over the back under the top
  float n=step(tsTpZ,z);vec3 x=mix(c,tsTpC,n);float xa=mix(a,tsTpA,n);
  tsBkC=x+tsBkC*(1.-xa);tsBkA=xa+tsBkA*(1.-xa);tsTpC=mix(tsTpC,c,n);tsTpA=mix(tsTpA,a,n);tsTpZ=mix(tsTpZ,z,n);
}
mat2 tsGR;   // (9 Dec) the gems' turn (a twelfth on each beat), set once per pixel
void tsGem(vec2 c,float vz,float vw,float hw,float pu){
  vec2 dq=tsGR*((tsQ-c)*tsS);float d=length(dq),px=tsPx;
  float R=max(hw*2.1,px*2.4)*(1.+.25*tsSpk+.45*pu),reach=min(R*(1.4+3.*tsSpk),R+tsPx*22.);
  // a hexagonal girdle (no angle function: three dot products), a table and a crown line inside, facets lit from one side
  vec2 qa=abs(dq);float dh=max(qa.x*.866+qa.y*.5,qa.y)*1.1547;
  float al=clamp((R*1.15+px*1.1-dh)/px+.5,0.,1.),ins=clamp((R-dh)/px+.5,0.,1.);
  vec3 gc=mix(tsK3,tsK1,smoothstep(-.22,.22,vw));   // the gem in the accent of its layer
  float face=floor((.5+.5*dot(dq,vec2(.6,.8))/max(d,1e-6))*3.99)/3.;
  float tb=clamp((R*.5-dh)/px+.5,0.,1.),crown=clamp((px*.6-abs(dh-R*.5))/px+.5,0.,1.)*step(px*4.,R);
  vec3 col=gc*(.3+.8*face)*(1.-.6*crown)+tb*(gc*.5+.16)*(1.+1.5*tsSpk)+(gc+.4)*pu*1.4;
#if HD>=1 && !defined(PHONE)
  // Six kite cuts share the girdle's coordinates. The bevels meet the corners
  // of the turning hexagon and the table has a second, recessed hexagonal rim.
  float facet=min(qa.y,abs(.866025*qa.x-.5*qa.y))-.58*(R-dh);
  float cut=clamp(1.14-abs(facet)/px,0.,1.);
  float rim=clamp(1.2-abs(max(qa.x,qa.x*.5+.866025*qa.y)-.32*R)/px,0.,1.);
  float polish=smoothstep(4.,9.,R/px)*smoothstep(.55,1.55,uDetail);
  vec3 bevel=mix(tsK2,tsK0,smoothstep(-.22,.22,vw));
  vec3 jewel=col*(.54+.46*smoothstep(-px,px,facet))*(1.-.88*cut*(1.-tb));
  jewel=mix(jewel,bevel*(.38+face+.7*pu),tb*.6);
  jewel=mix(jewel,gc*(1.4+face),rim);
  col=mix(col,jewel,polish);
#endif
  tsLayer(col*ins*(.5+.65*vz)*min(tsI,2.),al,vz+.03);
  // hats: a crisp four-point star from the gem
  float sk=clamp((px*.65-min(qa.x,qa.y))/px+.5,0.,1.)*tsSq(max(0.,1.-d/reach))*step(R*.9,d);
  tsSpC+=mix(gc,vec3(1.),.5)*sk*tsSpk*smoothstep(.3,.75,vz)*.8;   // only the nearer gems throw stars
}
void tsBar(vec4 A,vec4 B,vec2 ex,float h,float lb,float d,float fam){
  float px=tsPx,z=mix(A.z,B.z,h),w4=mix(A.w,B.w,h);
  // the face test: the edges of one face come in a closed run; each flips the parity where it crosses the ray from the pixel to +x
  float pu=tsKA*exp2(-tsSq((w4-tsKF)*9.));
  float hw=clamp(tsS*(.005+.009*z)*tsBW*tsBD,px*(.8+.6*z),px*10.)*(1.+.45*pu);tsBHw=hw;
  vec4 V=h<.5?A:B;
  if(tsVrK>0.&&length(tsQ-V.xy-ex)*tsS<hw*2.1*(1.7+3.5*tsSpk)+px*24.)tsGem(V.xy+ex,V.z,V.w,hw,tsKA*exp2(-tsSq((V.w-tsKF)*9.)));
  float al=clamp((hw*1.2+px*1.1-d)/px+.5,0.,1.);
  if(al>.003){
  float ins=clamp((hw-d)/px+.5,0.,1.),u=min(d/hw,1.),f=smoothstep(-.22,.22,w4);
  vec3 base=mix(tsK2,tsK0,f),acc=mix(tsK3,tsK1,f);
  // colour runs along the bar on the mids clock (alternate families the other way)
  float sp=fract(h*lb*tsS/(px*42.)-tsMph*(mod(fam,2.)*2.-1.)+fam*.37),sw=.1+.3*tsMidX;
  float st=clamp((sw*.5-abs(sp-.5))*42.+.5,0.,1.);
  vec3 c=mix(base,acc,st*(.45+.55*tsMidX));
  c=c*(.55+.45*(1.-u*u))+(c*.7+.2)*(1.-smoothstep(0.,.45,u))*.8;   // a bright core down the middle
  // (10 Dec) close up, a bar wide enough to hold it gets a turned finish (same width, same shape): rounded shading lit from one side,
  // a fine highlight line off its centre, two engraved grooves along it, thin bands across it and a bright collar near each joint
  {float dk=smoothstep(3.5,7.,hw/px);
   if(dk>.001){
     float us=clamp(tsSgn/hw,-1.,1.),cy=sqrt(max(1.-us*us,0.)),L=lb*tsS,ed=min(h,1.-h)*L;
     float bnd=abs(fract(h*12.+.5)-.5)*L/12.,band=clamp((px*.75-bnd)/px+.5,0.,1.)*smoothstep(8.,16.,L/(12.*px))*step(hw*3.4,ed);
     float grv=clamp((px*.6-abs(abs(us)-.66)*hw)/px+.5,0.,1.),hl=clamp((px*.8-abs(us+.3)*hw)/px+.5,0.,1.);
     float cl=clamp((px*1.1-abs(ed-hw*2.6))/px+.5,0.,1.);
     vec3 cd=c*(.42+.7*cy*(.8-.25*us))*(1.-.6*grv)*(1.-.5*band)+mix(acc,vec3(1.),.45)*(.5*hl+.75*cl);
     c=mix(c,cd,dk);}}
#if HD>=1 && !defined(PHONE)
  // A recessed chain of lozenges in the bar, with opposite lips lit and
  // shadowed. Link count stays fixed on an edge while it foreshortens.
  float span=lb*tsS/12.,along=abs(fract(12.*h)-.5);
  float relief=smoothstep(.55,1.55,uDetail)*smoothstep(10.,22.,span/px)*smoothstep(2.,4.8,hw/px);
  float lip=(along*1.75+u-.56)*hw;
  float groove=clamp(1.55-abs(lip)/px,0.,1.);
  float glint=clamp(1.12-abs(lip+px*1.35)/px,0.,1.);
  vec3 enamel=mix(c,acc*(.8+.55*tsMidX),.72*clamp(-lip/px,0.,1.));
  enamel=mix(enamel,acc*1.8,glint)* (1.-.9*groove);
  c=mix(c,enamel,relief);
#endif
  c=c*(.3+.8*z)*min(tsI,2.)*.6+mix(acc,vec3(1.),.55)*pu*2.4*(1.-smoothstep(.2,1.,u));
  tsLayer(c*ins,al,z);}
}
#ifdef PHONE
// The exponent of the lowest set bit gives the next edge in draw order.
// WebGL 2 has floatBitsToUint but no findLSB. Only called for nonempty masks.
int tsTakeEdge(inout int mask){
  int k=int(floatBitsToUint(float(mask&-mask))>>23u)-127;
  mask=mask&(mask-1);
  return k;
}
// Project opposite points together. The combined perspective divide is
// xy / (1 - w/dW - z/4). Only the broad fill and rejection use this shortcut.
vec4 tsPoles(vec4 r){
  float u=r.w/tsDW+r.z*.25;
  return vec4(r.xy/(1.-u),-r.xy/(1.+u));
}
bool tsCandidate(vec2 A,vec2 B){
  vec2 M=(A+B)*.5;
  A=mix(A,M,tsShr);B=mix(B,M,tsShr);
  vec2 pa=tsQ-A-M*(tsEx+tsBst*tsBK),ba=B-A;
  float h=clamp(dot(pa,ba)/max(dot(ba,ba),1e-9),0.,1.);
  float d0=length(pa-ba*h);
  tsHz+=exp2(-d0*d0*34.);
  float wm=1.+.9*tsBassX+.3*tsKick,wB=min(max(tsLW*2.48*wm,tsPx*.75),tsPx*2.2*wm);
  // Leave room for rounded angles and the second divide in the actual edge.
  return (d0-.002-length(ba)*(abs(tsAB)+tsAH+tsAM))*tsS<=max(wB*4.+tsPx*2.5,tsVrK>0.?tsVR*(2.9+4.8*tsSpk)+tsPx*2.5:0.);
}
// Probe one side of a square. A pane needs all four edges for the layer
// colour and inset. Close to an endpoint's y or the edge itself, force an
// exact replay too (3 and 1-3 both stay nonzero under further parity flips).
bool tsPossible(vec2 A,vec2 B,float band,float gem){
  vec2 M=(A+B)*.5;
  vec2 ex=M*(tsEx+tsBst*tsBK);
  vec2 P=mix(A,M,tsShr)+ex-tsQ,Q=mix(B,M,tsShr)+ex-tsQ;
  vec2 D=Q-P;
  float h=clamp(-dot(P,D)/max(dot(D,D),1e-9),0.,1.);
  if((P.y>0.)!=(Q.y>0.)&&P.x+(Q.x-P.x)*P.y/(P.y-Q.y)>0.)tsFPar=1.-tsFPar;
  float d=length(P+D*h);
  if(min(abs(P.y),abs(Q.y))<.001||d<.001)tsFPar=3.;
  return d<band+length(D)*(abs(tsAB)+tsAH+tsAM)||min(dot(P,P),dot(Q,Q))<gem*gem;
}
#endif
void tsEdge(vec4 a,vec4 b,float fam){
  vec4 A=tsProj(a),B=tsProj(b);
  vec2 M=(A.xy+B.xy)*.5;A.xy=mix(A.xy,M,tsShr);B.xy=mix(B.xy,M,tsShr);
  vec2 ex=M*(tsEx+tsBst*tsBK);
  vec2 pa=tsQ-A.xy-ex,ba=B.xy-A.xy;
  float h=clamp(dot(pa,ba)/max(dot(ba,ba),1e-9),0.,1.);
  // every edge is elastic: the low end bows it, its own mid band bends it into a slow S; the amplitudes come from
  // smoothed envelopes and vanish at the vertices, so the polytope always stays a polytope
#ifdef PHONE
  // (phone) the same edge, rejected early: for line work (not the hero's bars) the face parity and the fill are taken first
  // (the fill from the straight edge, a soft glow the bow hardly moves), then an edge whose straight distance, less the
  // largest bow the strings can reach, is already past the draw radius returns before the bow and the colour are worked out
  float lb=length(ba),sg0=mod(fam,2.)*2.-1.;
  if(tsStr<.5){
    if(tsFOn>.5){vec2 a2=A.xy+ex-tsQ,b2=B.xy+ex-tsQ;
      if((a2.y>0.)!=(b2.y>0.)&&a2.x+(b2.x-a2.x)*a2.y/(a2.y-b2.y)>0.)tsFPar=1.-tsFPar;}
    float d0=length(pa-ba*h);
    tsHz+=exp2(-d0*d0*34.);
    float wm=1.+.9*tsBassX+.3*tsKick,wB=min(max(tsLW*2.48*wm,tsPx*.75),tsPx*2.2*wm);   // the widest this edge's line can be
    if((d0-lb*(abs(tsAB)+tsAH+tsAM))*tsS>max(wB*4.+tsPx*2.5,tsVrK>0.?tsVR*(2.9+4.8*tsSpk)+tsPx*2.5:0.))return;
  }
  float bel=sin(3.14159*h);
  vec4 sel=vec4(equal(vec4(mod(fam,4.)),vec4(0.,1.,2.,3.)));
  float bo=dot(tsBOn,sel),fb=dot(tsBand,sel);
  vec2 v0=pa-ba*h-vec2(-ba.y,ba.x)/max(lb,1e-4)*lb*bel*(sg0*tsAB+tsAH*sin(h*TAU*2.-uMT*3.2+fam)*fb+tsAM*fb*cos(3.14159*h)*sin(uTime*2.3+fam*1.7));
  float dl=length(v0),d=dl*tsS;
  if(tsStr>.5){
    {vec2 a2=A.xy+ex-tsQ,b2=B.xy+ex-tsQ;
     if((a2.y>0.)!=(b2.y>0.)&&a2.x+(b2.x-a2.x)*a2.y/(a2.y-b2.y)>0.)tsFPar=1.-tsFPar;
     tsFMin=min(tsFMin,d);tsFW+=mix(A.w,B.w,h);}
    tsSgn=dot(v0,vec2(-ba.y,ba.x))/max(lb,1e-6)*tsS;tsBar(A,B,ex,h,lb,d,fam);return;}
#else
  float lb=length(ba),bel=sin(3.14159*h),sg0=mod(fam,2.)*2.-1.;
  vec4 sel=vec4(equal(vec4(mod(fam,4.)),vec4(0.,1.,2.,3.)));
  float bo=dot(tsBOn,sel),fb=dot(tsBand,sel);
  vec2 v0=pa-ba*h-vec2(-ba.y,ba.x)/max(lb,1e-4)*lb*bel*(sg0*tsAB+tsAH*sin(h*TAU*2.-uMT*3.2+fam)*fb+tsAM*fb*cos(3.14159*h)*sin(uTime*2.3+fam*1.7));
  float dl=length(v0),d=dl*tsS;
  {vec2 a2=A.xy+ex-tsQ,b2=B.xy+ex-tsQ;   // the face test (see tsBar), for the hero and the dancers
   if((a2.y>0.)!=(b2.y>0.)&&a2.x+(b2.x-a2.x)*a2.y/(a2.y-b2.y)>0.)tsFPar=1.-tsFPar;
   tsFMin=min(tsFMin,d);tsFW+=mix(A.w,B.w,h);}
  if(tsStr>.5){tsSgn=dot(v0,vec2(-ba.y,ba.x))/max(lb,1e-6)*tsS;tsBar(A,B,ex,h,lb,d,fam);return;}
  // edge density: summed over the body it becomes a soft luminous fill
  tsHz+=exp2(-dl*dl*34.);
#endif
  float z=mix(A.z,B.z,h);
  // the family's own band sets how thick this edge is, so a band that comes in visibly fattens its own edges
  float w=clamp(tsLW*(.35+1.25*z*z)*(.8+.75*fb)*(1.+.9*tsBassX+.3*tsKick),tsPx*.75,tsPx*(1.1+1.1*z)*(1.+.9*tsBassX+.3*tsKick));   // (6 Dec) never wider than a few pixels at any zoom: fine line work, close up too
  if(d>max(w*4.+tsStr*tsPx*4.2,tsVrK>0.?tsVR*(2.9+4.8*tsSpk):0.)+tsPx*2.5)return;
  float casc=.5-.25*dot(a+b,tsSrc),fe=tsFl*exp2(-tsSq((tsSnT-casc)*7.));
  float t=tsT+tsSpread*(fam*.25+.42*mix(A.w,B.w,h));
  vec3 col=tsCl(t),hot=mix(col,vec3(1.),.3*tsHotK);   // (10 Dec) .3 (was .55): hot edges keep their hue
  // (9 Dec, round 2) hats: a dancer's vertices sparkle (a crisp bead at each corner that swells with the top end)
  if(tsRk>.85){float vd=length(h<.5?pa:tsQ-B.xy-ex)*tsS;tsAcc+=mix(col,vec3(1.),.6)*tsI*tsSpk*clamp((tsPx*(.9+1.5*tsSpk)-vd)/tsPx+.5,0.,1.)*1.3;}
  if(tsVrK>0.){bool s=h<.5;tsVert((s?A.xy:B.xy)+ex,s?A.z:B.z,mix(col,vec3(1.),.35*tsHotK),fe);}
#ifdef PHONE
  if(d>w*4.+tsPx*2.5)return;   // (phone) a pixel kept only for the joint: the line terms below are all zero this far out
#endif
  float core=clamp((w-d)/tsPx+.5,0.,1.),sep=(w+tsPx*(2.8+.8*z))*tsStr,hx=0.;vec3 hxc=vec3(0.);
  // (6 Dec, owner: "don't make those lines so thick") the hero's edge is a fine centre wire with two hairline strands beside it,
  // so it reads as delicate, engraved line work and still holds its own over the field
  // (6 Dec, second round) at most a 2 px wire, hairline strands about 3.5 px out, clear ink between them at 1080p
  // (8 Dec) the two hairlines wind round the wire as a double helix (a twist every 20 px or so, crawling along the edge with the
  // music's motion clock), the near strand brighter; drawn in the palette's opposite colour, so every hero edge carries two hues
  // (9 Dec) the hero's helix strands are gone: its edges are now bars (tsBar)
  tsCov=max(tsCov,clamp((w+sep+tsPx-d)/tsPx+.5,0.,1.)*tsCvOn);
  // v19: engraved edges. A line wide enough to hold it becomes a hollow double rail (a dark groove down its middle); from Cinema up, ruler ticks stand beside it
  // v20: the rail at every tier
  {
    float wPx=w/tsPx;
    core*=1.-.72*(1.-smoothstep(w*.2,w*.2+tsPx,d))*smoothstep(2.,3.4,wPx);

    // (6 Dec) the ruler ticks beside the wide lines are gone: close up they read as a fat band round every edge
  }
  // On a narrow wire the ferrules read as alternating long enamel links.
  // Resolved wires carry a line of diamond-cut collars astride their rails.
  // The link count is a property of the 4-D edge; rotation only changes the
  // projected width of its links and hence their antialiasing.
#ifdef PHONE
  float railDetail=0.;   // (phone) the collars sit under a tenth of strength at detail 1 and are a pixel or two wide here
#else
  float railDetail=smoothstep(.50,3.1,uDetail);
#endif
  if(railDetail>.002){
    float count=clamp(floor(2.+6.*length(b-a)),3.,12.);
    float linkPx=lb*tsS/max(tsPx*count,.00001);
    float visible=railDetail*smoothstep(2.4,6.5,linkPx)*(1.-tsStr);   // (6 Dec) no collars on the hero's fine wire
    float along=h*count,frac=fract(along);
    float gap=1.-smoothstep(.035,.065+.65/max(linkPx,1.),min(frac,1.-frac));
    float stepShade=.5+.5*cos(TAU*(frac-.18));
    float endFade=smoothstep(0.,.65,min(h,1.-h)*count);
    core*=1.-visible*endFade*(.49*gap+.32*stepShade);
    float width=max(1.7*tsPx,1.36*w);
    float diamond=abs(frac-.5)*2.75+d/width;
    float cov=(1.-smoothstep(.83,1.+tsPx/width,diamond))*visible*endFade;
    vec3 inlay=mix(col.gbr,col,.40+.24*sg0);
    tsAcc+=inlay*cov*tsI*(.48+.69*z+.46*fb);
  }
  float hw=min(w,tsPx*(1.05-.5*tsStr)),halo=exp2(-d*d/(hw*hw*3.));   // (10 Dec, sharper) the glow hugs the line: 1.05 px (was 1.6)   // the halo never spreads wider than a few pixels, so a fat close-up line stays a crisp tube
  // kicks flash one edge family at a time (it moves on with every kick), the others only a little
  float fl=fe*2.2+tsFl*.15+tsKH*dot(sel,tsKS);
  float I=tsI*(1.+2.5*tsShr)*(.18+1.05*z)*(.56+1.25*sqrt(fb))*(1.+.9*bo);
  // light trains run along every edge (one bead on polytopes, many on the colossal lattice); hats/air make them blaze
  float L=length(ba)*tsS,pp=fract(tsHp+casc*1.37+fam*.29+.8*fb);
  float al=(fract(h*tsBeadN-pp+.5)-.5)*L/tsBeadN;
  float bD2=d*d+al*al,bR=w*(1.75+1.2*tsHat+1.1*tsHatE)*(1.-.35*tsStr),bead=(clamp((bR*bR-bD2)/(2.*bR*tsPx)+.5,0.,1.)*.9+exp2(-bD2/(w*w*1.2))*(.15+.7*tsHat))*(.2+3.4*tsHat);
  // A narrow coloured after-image runs along the edge itself and fades
  // before its endpoint. Its direction distinguishes the four string voices.
  float phase=fract(h*tsBeadN-pp);
  float trail=mix(phase,1.-phase,step(.5,sg0));
  float after=exp(-trail*21.)*smoothstep(.03,.15,h)*(1.-smoothstep(.85,.97,h));
  tsAcc+=mix(col,col.gbr,.35)*after*core*tsI*(.09+.68*fb+.56*bo);
  I=min(I,3.2)*(1.+.2*tsStr);   // (6 Dec) a hot edge's glow stays a hairline: a bright halo used to fill to a band 20 px wide close up
  tsAcc+=col*I*(core*(.85+fl)+halo*(.04+.12*bo+.1*fl))+hot*(I*core*(fl*1.3+bo*.9)+bead*tsI*(.6+z))+hxc*hx*I*(.55+.5*fb+.7*fl);
}
// ---- polytopes enumerated by index (one tsEdge call site keeps the D3D compile small) ----
// types: 0 tesseract, 1 16-cell, 2 24-cell, 3 6-6 duoprism, 4 5-cell, 5 a (3,5) torus knot, 6 two linked (2,5) torus knots (5 Dec),
// 7 600-cell Hopf fibres, 8 Hopf keyrings,
// 9 8-8 duoprism, 10 tesseract unfolding into its net, 11 3-12 duoprism (a ring of twelve linked triangles), 12 a (4,7) torus knot (6 Dec)
int tsNE(int ty){return ty==0?32:ty==1?24:ty==2?96:ty==4?10:ty==7||ty==5?120:ty==3||ty==11?72:128;}
// quaternion product (x,y,z = i,j,k; w = real)
vec4 tsQm(vec4 p,vec4 q){return vec4(p.w*q.xyz+q.w*p.xyz+cross(p.xyz,q.xyz),p.w*q.w-dot(p.xyz,q.xyz));}
// unordered axis pair p (0..5) -> (i,j)
ivec2 tsPair(int p){return ivec2(p<3?0:p<5?1:2,p<3?p+1:p<5?p-1:3);}
void tsEdgeOf(int ty,int e,out vec4 a,out vec4 b,out float fam){
  if(ty==4||ty==3||ty==9||ty==5||ty==6||ty>10){
    // two-angle points (cos u, sin u, cos v, sin v)/sqrt2 on the Clifford torus: duoprism rings, and the 5-cell as
    // the torus-knot pentagon + pentagram (the five points (k, 2k) of a 5-5 grid form a regular simplex)
    vec4 an;
    if(ty==4){float k=float(e<5?e:e-5),s=e<5?1.:2.;an=vec4(k,2.*k,k+s,2.*(k+s))/5.;fam=e<5?0.:2.;}
    // (5 Dec, owner: "more intricate and cool, a bit more variety") torus knots on the Clifford torus: one (3,5) knot in 120 segments, or
    // two (2,5) knots woven through each other (64 each); turning in 4D they tie and untie themselves. Four colour families along the curve.
    // (6 Dec) 12: a (4,7) knot in 128 segments, a seven-pointed rosette that winds four times round
    else if(ty<7||ty==12){bool k6=ty==6;float K=ty==5?120.:k6?64.:128.,e2=float(k6?e&63:e),cp=ty==5?3.:k6?2.:4.,cq=ty==12?7.:5.,sh=k6&&e>63?.125:0.;
      an=vec4(cp*e2/K+sh,cq*e2/K,cp*(e2+1.)/K+sh,cq*(e2+1.)/K);fam=mod(floor(e2*8./K)+(sh>0.?1.:0.),4.);}
    else{vec2 pq=ty==3?vec2(6.):ty==11?vec2(3.,12.):vec2(8.);int c=e>>1;float fi=floor((float(c)+.5)/pq.y),fj=float(c)-fi*pq.y;bool ra=(e&1)==0;
      an=vec4(fi,fj,fi+(ra?1.:0.),fj+(ra?0.:1.))/pq.xyxy;fam=ra?mod(fj,2.):2.+mod(fi,2.);}
    an*=TAU;a=vec4(cos(an.x),sin(an.x),cos(an.y),sin(an.y))*.7071;b=vec4(cos(an.z),sin(an.z),cos(an.w),sin(an.w))*.7071;
  }else{
    // circles, point = W + cos t U + sin t V: tesseract = 8 squares, 16-cell = 6 great squares, 24-cell = 16 great
    // hexagons (cosets of the order-6 Hurwitz units), 600-cell fibres = 6 of its 12 Hopf great circles (over
    // icosahedron vertices, drawn smooth), keyrings = 4 smooth Hopf fibres over each of two latitude circles (two nested tori of linked rings)
    vec4 U,V,W=vec4(0.);float t;
    if(ty==0){int q=e>>2,k=e&3,h=q>>2;U=tsE(2*h)*.7071;V=tsE(2*h+1)*.7071;
      W=(vec4(float(q&1),float((q>>1)&1),float(q&1),float((q>>1)&1))-.5)*(h==0?vec4(0,0,1,1):vec4(1,1,0,0));
      t=.7854+float(k)*1.5708;fam=float(2*h+(k&1));}
    else if(ty==1){ivec2 P=tsPair(e>>2);U=tsE(P.x);V=tsE(P.y);t=float(e&3)*1.5708;fam=float(P.x+P.y+(e&1));}
    else if(ty==2){int s=(e*2731)>>16,r=e-s*24,c=(r*10923)>>16;
      U=c==0?vec4(0,0,0,1):tsE(c-1);V=tsQm(U,vec4(s==0?vec3(1,1,1):s==1?vec3(1,-1,-1):s==2?vec3(-1,1,-1):vec3(-1,-1,1),0.)*.57735);
      t=float(r-c*6)*1.0472;fam=float(s);}
    else{
      // fibre f over the direction (th, ph): 600-cell = the icosahedron's pole + its upper ring of five, 20 segments;
      // keyrings = four fibres on each of two latitudes, 16 segments (no nested branches)
      bool sx=ty==7;float K=sx?20.:16.,f=floor((float(e)+.5)/K),k=float(e)-f*K,r=floor(f*.25);
      float th=sx?(f<.5?0.:1.1071487):(r<.5?1.05:2.2),ph=sx?TAU*(f-1.)/5.:TAU*mod(f,4.)*.25+r*.785;
      vec3 n=vec3(sin(th)*cos(ph),sin(th)*sin(ph),cos(th));t=TAU*k/K;fam=sx?mod(f,4.):r*2.+mod(f,2.);
      U=vec4(-n.y,n.x,0.,1.+n.z)/sqrt(max(2.+2.*n.z,1e-4));V=tsQm(U,vec4(0,0,1,0));
    }
    // the next vertex is the same circle turned by the type's constant step (cos/sin precomputed per polytope)
    float c=cos(t),s=sin(t);a=c*U+s*V+W;b=(c*tsCd-s*tsSd)*U+(s*tsCd+c*tsSd)*V+W;
  }
}
void tsNet(int e0,inout vec4 a,inout vec4 b,out float fam){
    // the tesseract unfolding into its net (the Dali cross): every edge is drawn once for each of its three cells,
    // moved with that cell. The base cell (w=-1/2) stays; the six cells around it swing about their shared faces from
    // the w direction into 3D; the w=+1/2 cell rides on the z+ cell and swings twice as far, topping the column
    int j=((e0>>3)&2)+(e0&1)+1+(e0>>5)&3;vec4 m=tsE(j);float sg=sign(dot(a,m));
    vec4 k=vec4(0,0,0,tsUA.y-1.)+sg*tsUA.x*m;
    if(j<3){a+=(a.w+.5)*k;b+=(b.w+.5)*k;}
    else if(sg>0.){a.zw=tsUA.xy+vec2(.5,-.5)+(.5-a.z)*tsUA.zw;b.zw=tsUA.xy+vec2(.5,-.5)+(.5-b.z)*tsUA.zw;}
    a=(a+tsUsh)*tsUsc;b=(b+tsUsh)*tsUsc;fam=mod(float(j)+sg+1.,4.);
  }
// draw one polytope: type, rotation offset angles, centre, scale (screen units per unit radius), half line width,
// intensity, hue offset (globals: tsFlip 0 = G, 1 = G transposed (counter-rotating), 2 = own slow rotation only;
// tsMir mirrors it left/right, tsHzK sets the strength of its luminous fill)
void tsDraw(float type,vec4 off,vec2 C,float S,float lw,float I,float T,bool vr,float spread){
  tsSpread=spread;lw*=tsLz;
  int ty=int(type+.5),ty2=int(tsN2+.5);
  // exact reach of a unit-radius polytope after both perspective divides: max over w of sqrt(1-w^2)*dW/(dW-w)
  float f4=tsDW/sqrt(max(tsDW*tsDW-1.,.1)),bound=f4*4./(4.-min(f4,3.))*(1.+tsEx+tsBst*tsBK+tsAmp)*S*(ty==10?1.25:1.04)+lw*8.+tsPx*(tsStr>.5?45.:3.)+length(tsO2)*1.8;   // (8 Dec) a waltzing pair: the bound reaches both partners
#ifndef PHONE
  // The two perspective divides combine to xy / (1 - w/dW - z/4).
  // Use the phone's conservative unit-sphere bound on desktop wires too.
  // Leave room for the bow, both partners, the fill (1.6 radii) and every
  // spark. Keep the original bounds for bars and the unfolding net.
  if(tsStr<.5&&ty!=10){
    float reach=1.01*inversesqrt(max(.9375-1./(tsDW*tsDW),.01));
    float radius=reach*(tsEx+tsBst*tsBK+sqrt(1.+4.1*tsSq(abs(tsAB)+tsAM+tsAH)));
    float pad=tsPx*(2.6+8.8*(1.+.9*tsBassX+.3*tsKick));
    if(vr)pad=max(pad,lw*tsVRm*(2.9+4.8*tsSpk)+tsPx*2.6);
    bound=min(bound,max(S*1.6,S*radius+pad)+length(tsO2));
  }
#endif
  if(length(tsP-C)>bound||I<.004)return;
  tsS=S;tsQ=(tsP-C+tsO2*.8)/S;tsQ.x*=tsMir;
  tsR=(tsFlip<.5?tsG:tsFlip<1.5?transpose(tsG):mat4(1.))*tsRot(off);
  float spx=S/tsPx;int z0=min(int(uTime),0);
#ifdef PHONE
  int ne=ty==10?96:tsNE(ty);
#else
  // One set of masks for the four solids with closed faces. Share it across
  // edge counts, pane lengths and joint weights instead of branching per field.
  vec4 solid=vec4(equal(ivec4(ty),ivec4(0,1,2,4)));
  vec4 other=vec4(equal(ivec4(ty),ivec4(3,5,7,11)));
  float net=float(ty==10);
  int ne=128-int(dot(solid,vec4(96,104,32,118))+dot(other,vec4(56,8,8,56))+32.*net);
#endif
  float dtT=ty==2?1.0472:ty==7?.314159:ty==8?.392699:1.5708;tsCd=cos(dtT);tsSd=sin(dtT);
  tsLW=max(lw,tsPx*.75);tsI=(ty==10?mix(.34,1.,smoothstep(0.,.25,tsUnf)):1.)*I*sqrt(min(1.,lw/tsLW))*mix(min(1.,sqrt(40./float(ne))),1.,smoothstep(25.,90.,spx));tsT=T;tsVR=lw*tsVRm;tsHz=0.;tsHzK*=smoothstep(15.,70.,spx);
#ifdef PHONE
  tsVrK=vr&&ty!=5&&ty!=6&&ty!=12&&ty!=7&&ty!=8&&tsVR>tsPx*2.5?(ty==1?1./6.:ty==2?.125:ty==7||ty==8?.5:ty==10?mix(.25,.34,tsUnf):.25):0.;
  float sp2=S*tsS2/tsPx;int tyE=ty==10?0:ty,em=ty==10?31:255,ne2=tsN2<-.5||sp2<26.?0:tsNE(ty2),neT=ne+ne2;
#else
  // Only the tesseract, 16-cell and 5-cell are ever used as a partner.
  float sp2=S*tsS2/tsPx;
  int tyE=ty==10?0:ty,em=ty==10?31:255;
  int ne2=int(step(-.5,tsN2)*step(26.,sp2)*(10.+22.*float(ty2==0)+14.*float(ty2==1)));
  int neT=ne+ne2;
#endif
  // (8 Dec) the second shape's frame, set up once outside the edge loop
  mat4 R2=(tsFlip<.5?transpose(tsG):tsG)*tsRot(tsA2);vec2 Q2=(tsP-C-tsO2)/(S*tsS2);Q2.x*=tsMir;float d2=ty2==2?1.0472:1.5708,cd2=cos(d2),sd2=sin(d2);
  float big=smoothstep(22.,90.,spx);tsHotK=.25+.75*big;vec3 acc0=tsAcc;
  // (9 Dec) the hero's composite starts empty; faces are filled for the polytopes whose edges come in closed runs
  tsTpC=vec3(0.);tsBkC=vec3(0.);tsFcC=vec3(0.);tsSpC=vec3(0.);tsTpA=0.;tsBkA=0.;tsTpZ=-9.;tsFcA=0.;tsFPar=0.;tsFMin=1e9;tsFW=0.;tsBHw=tsPx;
  bool bars=tsStr>.5;tsBD=ne>40?.72:1.;   // dense polytopes (24-cell, duoprisms) take slimmer bars
#ifdef PHONE
  int fN=bars||tsRk>.85?(ty<2?4:ty==2?6:ty==4?5:0):0;
  if(bars){tsVrK=vr&&ty!=5&&ty!=6&&ty!=12&&ty!=7&&ty!=8?1.:0.;tsHzK=0.;}
  tsFOn=fN>0?1.:0.;
#else
  int fN=int(float(bars||tsRk>.85)*dot(solid,vec4(4,4,6,5)));
  float joints=float(vr)*float(ty<=4||(ty>=9&&ty<=11));
  float weight=dot(solid,vec4(.25,1./6.,.125,.25))+.25*(other.x+other.w+float(ty==9))+net*mix(.25,.34,tsUnf);
  tsVrK=joints*mix(weight*float(tsVR>tsPx*2.5),1.,tsStr);
  tsHzK*=1.-tsStr;
#endif
  tsFk=(1.-smoothstep(.02,.15,tsEx))*(1.-smoothstep(0.,.05,tsShr))*(1.+.7*tsKick);
#ifdef PHONE
  // Single wire shapes only. Even distant edges can flip a pane's parity, and a
  // partner changes the frame used by the final glow (which ends at radius 1.6).
  if(!bars&&fN==0&&ne2==0&&ty!=10){
    // Both divides together give xy / (1 - w/dW - z/4). Max radius on the
    // unit sphere is 1/sqrt(1 - 1/dW^2 - 1/16). Allow for rounding and the bow:
    // |mix(A,B,h)|^2 <= R^2-h(1-h)|B-A|^2 and sin(pi*h) <= 2 sqrt(h(1-h)).
    float reach=1.01*inversesqrt(max(.9375-1./(tsDW*tsDW),.01));
    float maxR=reach*(tsEx+tsBst*tsBK+sqrt(1.+4.1*tsSq(abs(tsAB)+tsAM+tsAH)));
    float wm=1.+.9*tsBassX+.3*tsKick;
    float pad=tsPx*(2.6+8.8*wm);
    if(tsVrK>0.)pad=max(pad,tsVR*(2.9+4.8*tsSpk)+tsPx*2.6);
    if(length(tsQ)>max(1.6,maxR+pad/S))return;
  }
  // tsJob uses bars only for single shapes, including the unfolding net.
  // Give each edge loop a fixed job. In particular the lattice never has
  // to test for a partner, a glass face, an unfolding net or a hero bar.
  if(bars){
    tsStr=1.;
    int faceEnd=fN-1;   // -1 for no panes, otherwise advance once per closed face
    if(ty==0){
      // The tesseract is eight squares in two perpendicular planes. Test
      // ideal corners with slack for the rounded constants in tsEdgeOf.
      // Keep the full gem test radius, including transparent depth layers.
      float bh=min(max(tsS*.014*tsBW,tsPx*1.4),tsPx*10.)*(1.+.45*tsKA);
      float band=(bh*2.2+tsPx*4.2)/tsS+.0015;
      float gem=(bh*2.1*(1.7+3.5*tsSpk)+tsPx*24.)/tsS+.0015;
      for(int g=z0;g<8;g++){
        bool hi=g>=4;
        vec4 centre=(float(g&1)-.5)*(hi?tsR[0]:tsR[2])+(float((g>>1)&1)-.5)*(hi?tsR[1]:tsR[3]);
        vec4 X=hi?tsR[2]:tsR[0],Y=hi?tsR[3]:tsR[1];
        vec4 p=.5*(X+Y),q=.5*(Y-X);
        vec2 A=tsPoles(centre+p).xy,B=tsPoles(centre+q).xy,C=tsPoles(centre-p).xy,D=tsPoles(centre-q).xy;
        int mask=0;
        if(tsPossible(A,B,band,gem))mask|=1;
        if(tsPossible(B,C,band,gem))mask|=2;
        if(tsPossible(C,D,band,gem))mask|=4;
        if(tsPossible(D,A,band,gem))mask|=8;
        bool pane=tsFPar!=0.;if(pane)mask=15;
        tsFPar=0.;
        for(int i=z0;i<4;i++){
          if(mask==0)break;
          int k=tsTakeEdge(mask);
          vec4 a,b;float fam;
          tsEdgeOf(0,g*4+k,a,b,fam);tsEdge(a,b,fam);
        }
        if(pane&&tsFPar>.5){
          vec3 fc=mix(tsK2,tsK0,smoothstep(-.22,.22,tsFW/float(fN)));
          float ln=clamp((tsPx*.6-abs(tsFMin-tsBHw*2.2-tsPx*3.))/tsPx+.5,0.,1.);
          tsFcC+=fc*(.014+.3*ln)*tsFk*min(tsI,2.)*.6;tsFcA=min(tsFcA+.34,1.);
        }
        tsFPar=0.;tsFMin=1e9;tsFW=0.;
      }
    }else for(int e=z0;e<128;e++){
      if(e>=ne)break;
      vec4 a,b;float fam;
      if(tyE==0)tsEdgeOf(0,e&em,a,b,fam);else tsEdgeOf(tyE,e,a,b,fam);
      if(ty==10)tsNet(e,a,b,fam);
      tsEdge(a,b,fam);
      if(e==faceEnd){
        if(tsFPar>.5){
          vec3 fc=mix(tsK2,tsK0,smoothstep(-.22,.22,tsFW/float(fN)));
          float ln=clamp((tsPx*.6-abs(tsFMin-tsBHw*2.2-tsPx*3.))/tsPx+.5,0.,1.);
          tsFcC+=fc*(.014+.3*ln)*tsFk*min(tsI,2.)*.6;tsFcA=min(tsFcA+.34,1.);
        }
        tsFPar=0.;tsFMin=1e9;tsFW=0.;faceEnd+=fN;
      }
    }
  }else if(ty==2&&ne2==0&&tsRk==0.){
    // 24-cell lattice. One basis per hexagon, same endpoints and edge order as tsEdgeOf.
    tsStr=0.;tsCvOn=0.;tsRk=0.;tsFOn=0.;
    for(int g=z0;g<16;g++){
      int c=g&3,s=g>>2;
      vec4 U=vec4(equal(ivec4(c),ivec4(1,2,3,0)));
      vec4 V=tsQm(U,vec4(s==0?vec3(1,1,1):s==1?vec3(1,-1,-1):s==2?vec3(-1,1,-1):vec3(-1,-1,1),0.)*.57735);
      // Three antipodal pairs cover the hexagon. Keep the fill from all edges.
      vec4 ru=tsR*U,rv=tsR*V;
      vec4 a0=tsPoles(ru),a1=tsPoles(.5*ru+.8660254*rv),a2=tsPoles(-.5*ru+.8660254*rv);
      int mask=0;
      if(tsCandidate(a0.xy,a1.xy))mask|=1;
      if(tsCandidate(a1.xy,a2.xy))mask|=2;
      if(tsCandidate(a2.xy,a0.zw))mask|=4;
      if(tsCandidate(a0.zw,a1.zw))mask|=8;
      if(tsCandidate(a1.zw,a2.zw))mask|=16;
      if(tsCandidate(a2.zw,a0.xy))mask|=32;
      float glow=tsHz;   // tsEdge also adds haze, so restore this sum after shading
      for(int i=z0;i<6;i++){
        if(mask==0)break;
        int k=tsTakeEdge(mask);
        float t=float(k)*1.0472,ct=cos(t),st=sin(t);
        vec4 a=ct*U+st*V,b=(ct*tsCd-st*tsSd)*U+(st*tsCd+ct*tsSd)*V;
        tsEdge(a,b,float(s));
      }
      tsHz=glow;
    }
  }else if(ne2==0&&(ty==7||ty==8)){
    // Likewise for the six 600-cell fibres or the eight keyrings.
    tsStr=0.;tsFOn=0.;tsVrK=0.;tsCvOn=0.;
    bool sx=ty==7;
    int count=sx?6:8,period=sx?20:16;
    for(int group=z0;group<8;group++){
      if(group>=count)break;
      float f=float(group),r=floor(f*.25);
      float th=sx?(f<.5?0.:1.1071487):(r<.5?1.05:2.2),ph=sx?TAU*(f-1.)/5.:TAU*mod(f,4.)*.25+r*.785;
      vec3 n=vec3(sin(th)*cos(ph),sin(th)*sin(ph),cos(th));float fam=sx?mod(f,4.):r*2.+mod(f,2.);
      vec4 U=vec4(-n.y,n.x,0.,1.+n.z)/sqrt(max(2.+2.*n.z,1e-4)),V=tsQm(U,vec4(0,0,1,0));
      // Walk opposite halves of each fibre together. Keep the fill from all edges.
      vec4 ru=tsR*U,rv=tsR*V;
      vec4 pair=tsPoles(ru);
      int halfN=period/2,mask=0;
      for(int k=0;k<10;k++){
        if(k>=halfN)break;
        float t=TAU*float(k+1)/float(period);
        vec4 pair2=tsPoles(cos(t)*ru+sin(t)*rv);
        if(tsCandidate(pair.xy,pair2.xy))mask|=1<<k;
        if(tsCandidate(pair.zw,pair2.zw))mask|=1<<(k+halfN);
        pair=pair2;
      }
      float glow=tsHz;   // tsEdge also adds haze, so restore this sum after shading
      for(int i=z0;i<20;i++){
        if(mask==0)break;
        int k=tsTakeEdge(mask);
        float t=TAU*float(k)/float(period),c=cos(t),s=sin(t);
        vec4 a=c*U+s*V,b=(c*tsCd-s*tsSd)*U+(s*tsCd+c*tsSd)*V;
        tsEdge(a,b,fam);
      }
      tsHz=glow;
    }
  }else{
    // Draw partners in order with a fixed transform per shape. Only the
    // first shape can have panes or vertex gems. Keep the shared 128-edge cap.
    tsStr=0.;tsCvOn=0.;
    for(int j=z0;j<2;j++){
      if(j>0){
        if(ne2==0)break;
        tsS=S*tsS2;tsQ=Q2;tsR=R2;tsCd=cd2;tsSd=sd2;tsT=tsT2;tsRc=tsRc2;tsI*=.85*smoothstep(26.,40.,sp2);tsVrK=0.;
        // No faces or vertex rings on the partner. Its frame still determines
        // the combined haze, even if it misses. Outside 1.6 that haze is zero.
        float reach=1.01*inversesqrt(max(.9375-1./(tsDW*tsDW),.01));
        float maxR=reach*(tsEx+tsBst*tsBK+sqrt(1.+4.1*tsSq(abs(tsAB)+tsAM+tsAH)));
        float pad=tsPx*(2.6+8.8*(1.+.9*tsBassX+.3*tsKick));
        if(length(tsQ)>max(1.6,maxR+pad/tsS))break;
      }
      tsFOn=j==0&&fN>0?1.:0.;
      int n=j==0?ne:min(128-ne,ne2),kind=j==0?ty:ty2,faceEnd=j==0?fN-1:-1;
      for(int e=z0;e<128;e++){
        if(e>=n)break;
        vec4 a,b;float fam;
        // Constant types let the common tesseract and 16-cell skip the other generators.
        if(kind==0)tsEdgeOf(0,e,a,b,fam);
        else if(kind==1)tsEdgeOf(1,e,a,b,fam);
        else tsEdgeOf(kind,e,a,b,fam);
        tsEdge(a,b,fam);
        if(e==faceEnd){
          if(tsFPar>.5)tsAcc+=tsRc*(.03+.3*tsMidX+.04*tsKick)*tsFk*min(tsI,1.2);
          tsFPar=0.;faceEnd+=fN;
        }
      }
    }
  }
#else
  // The closed runs have fixed lengths. Advance one endpoint at a time instead
  // of doing a variable integer division for every edge, even on open shapes.
  int faceEnd=fN-1;
  for(int e=z0;e<128;e++){
    if(e>=neT)break;
    if(e==ne){
      // (8 Dec) the second shape: smaller (or, in the waltz, stepped out beside its partner), turning the other way through its own
      // 4D planes, in the next group's colour, without vertex gems
      tsS=S*tsS2;tsQ=Q2;tsR=R2;tsCd=cd2;tsSd=sd2;tsT=tsT2;tsRc=tsRc2;tsI*=.85*smoothstep(26.,40.,sp2);tsVrK=0.;
    }
    int tyN=e<ne?tyE:ty2;
    vec4 a,b;float fam;tsEdgeOf(tyN,(e<ne?e:e-ne)&em,a,b,fam);if(ty==10)tsNet(e,a,b,fam);
    tsEdge(a,b,fam);
    if(e==faceEnd&&e<ne){
      faceEnd+=fN;
      // a face closed: inside it (odd parity) a pane of glass in its layer's colour with a crisp lead line inset from its edges
      // (9 Dec, round 2) a dancer's faces are flat panes of its colour, brighter with the mids
      if(tsFPar>.5&&!bars){
        float pane=.03+.3*tsMidX+.04*tsKick;
#if HD>=1
        // Cut a fine recessed border into the dancers' flat panes, keeping
        // their linework legible even when the mids light the whole face.
        float lip=tsFMin/tsPx-4.5;
        float rim=clamp(1.3-abs(lip),0.,1.);
        float shade=smoothstep(.55,1.55,uDetail)*smoothstep(28.,68.,spx);
        pane*=1.+shade*(.98*rim-.56*smoothstep(0.,2.,lip));
#endif
        tsAcc+=tsRc*pane*tsFk*min(tsI,1.2);
      }
      if(tsFPar>.5&&bars){vec3 fc=mix(tsK2,tsK0,smoothstep(-.22,.22,tsFW/float(fN)));
        float ln=clamp((tsPx*.6-abs(tsFMin-tsBHw*2.2-tsPx*3.))/tsPx+.5,0.,1.);
        vec3 pane=fc*(.014+.3*ln);
#if HD>=1
        // The same distance used by the lead line describes a second cut
        // inside the glass. Tint the bevel with its own layer's colour.
        float lip=(tsFMin-3.25*tsBHw)/tsPx-6.;
        float rim=clamp(1.1-abs(lip),0.,1.);
        float edge=clamp(1.-abs(lip+2.5)*.45,0.,1.);
        pane+=fc*(.21*rim+.055*edge)*smoothstep(.55,1.55,uDetail)*smoothstep(65.,155.,spx);
#endif
        tsFcC+=pane*tsFk*min(tsI,2.)*.6;tsFcA=min(tsFcA+.34,1.);}
      tsFPar=0.;tsFMin=1e9;tsFW=0.;}
  }
#endif
  float lq=length(tsQ);
  tsAcc+=mix(tsK0,tsK1,.5+.5*cos(TAU*(T+.3*lq)))*(tsHz*tsHzK*tsI/(4.+.25*float(ne)))*smoothstep(1.6,.5,lq)*(.03+.2*tsKick)*min(1.,1./(tsZE*tsZE));
  { vec3 dA=tsAcc-acc0;float lm=dot(dA,vec3(.3333));dA=max(lm+(dA-lm)*mix(1.5,1.28,big),0.);
    float mA=max(dA.r,max(dA.g,dA.b)),lim=mix(.8,3.,big);if(mA>lim)dA*=(lim+(mA-lim)/(1.+1.3*(mA-lim)))/mA;tsAcc=acc0+dA; }
  if(bars){
    vec3 fin=tsTpC+(tsBkC+tsFcC*(1.-tsBkA))*(1.-tsTpA)+tsSpC;float aT=1.-(1.-tsTpA)*(1.-tsBkA);
    if(tsCvOn>.5){tsAcc+=fin;tsCov=max(tsCov,max(aT,.45*tsFcA*tsFk));}else tsAcc=fin+tsAcc*(1.-aT);
  }
}
// designed backdrop: palette wash, drifting nebula, stars, hero bloom and light beams, guide ring, spectrum ring,
// the spectral corona (a big audio sun: filaments = the spectrum, iris = the mids), the bass shockwave and the
// high glitter
vec3 tsBg(vec2 p,float form,float R0,float sx,float hud){
  float px=tsPx;
  // hero frame (mirrored twins fold it so each twin gets its own bloom, beams, corona and rings)
  vec2 pc=p-tsH;pc.x=abs(pc.x)-sx;
  float r=length(pc),a=atan(pc.y,pc.x),N=72.,ai=fract(a/TAU+.25),id=floor(ai*N);
  // the eight shaped bands: tsLo = sub, bass, high, air; tsBand = low-mid, mid, hi-mid, presence
  float bsw=clamp(.55*tsLo.x+1.15*tsLo.y,0.,1.3);                          // the low end
  float mv=clamp(.34*tsBand.x+.5*tsBand.y+.5*tsBand.z+.3*tsBand.w,0.,1.);  // the middle
  float hgh=clamp(.55*tsLo.z+.7*tsLo.w+1.05*tsHat+.55*tsHatE,0.,1.2);     // the top (bands and the hat envelopes)
  // far layers move less with the view zoom (parallax), so pulling back reveals more of them without shrinking to mush
  vec2 ps=p*tsZE,pn=p*pow(tsZE,.8);
  vec3 c1=mix(tsK1,tsK2,.35),c2=mix(tsK3,tsK0,.4),c3=mix(tsK2,tsK3,.45);
  vec3 col=mix(c1,c2,smoothstep(-1.,1.,ps.y*.9+ps.x*.4))*.05+c3*.02*smoothstep(0.,-.7,ps.y);   // v20: the wash is a fifth of what it was: the ground is dark, the lines carry the colour
  // nebula: cheap domain-warped sine clouds (no hashing keeps the compile small)
  vec2 q=pn*2.3+vec2(.05,.03)*uTime;q+=.55*sin(q.yx*1.7+vec2(1.3,.4)-.04*uTime);
  float n=.5+.25*(sin(q.x*1.9+sin(q.y*2.3))+sin(q.y*2.1-1.1+sin(q.x*1.6+.7)));
  float n2=.5+.5*sin(q.x*.8-q.y*.9+2.);
  // (5 Dec, owner: "more detail with the clouds") the clouds get structure at every tier: three ridged octaves of the same warped field
  // draw fine bright filaments along the cloud crests and a second set cuts dark dust lanes through them; each octave fades out before
  // it is finer than a pixel. The mids brighten the filaments, the bass swells the cloud, a kick lights the crests for a moment.
  float fil=0.,dst=0.,thr=0.,thr2=0.;
  { vec2 f=q*1.6+vec2(.3,1.1);f+=.45*sin(f.yx*1.9+vec2(.4,1.7));
    float r1=1.-abs(sin(f.x)*cos(f.y));f=mat2(1.6,1.2,-1.2,1.6)*f+vec2(.7,1.3);f+=.3*sin(f.yx*1.7);
    float r2=1.-abs(sin(f.x)*cos(f.y));vec2 g=mat2(1.6,1.2,-1.2,1.6)*f+vec2(2.1,.4);g+=.25*sin(g.yx*2.3);
    float r3=1.-abs(sin(g.x)*cos(g.y));vec2 dl=mat2(.8,-.6,.6,.8)*f*.9+vec2(1.3,2.7);
    vec2 g4=mat2(1.6,1.2,-1.2,1.6)*g+vec2(.9,2.2);g4+=.2*sin(g4.yx*2.1+uTime*.05);float r4=1.-abs(sin(g4.x)*cos(g4.y));
    float pf=px*2.3*pow(tsZE,-.2);
    fil=pow(r1,7.)*.5+pow(r2,10.)*.45*smoothstep(.35,.1,pf*3.6)+pow(r3,14.)*.4*smoothstep(.35,.1,pf*7.2)+pow(r4,16.)*.38*smoothstep(.35,.1,pf*14.4);
    dst=smoothstep(.55,.95,1.-abs(sin(dl.x+.6*sin(dl.y))*cos(dl.y*.7)))*smoothstep(.35,.1,pf*3.);
    // (8 Dec, owner: "more detail with the clouds") silk threads: the cloud's own streamlines drawn as hairlines in two layers at two
    // angles (where the warped field crosses zero), each fading out before its lines crowd closer than a few pixels; they sit where the
    // cloud is dense, in the troupe's colours, never the hero's
    float s1=sin(f.x*1.3),s2=sin(g.y*.9+1.),w1=fwidth(f.x*1.3),w2=fwidth(g.y*.9);
    thr=clamp(1.2-abs(s1)/(fwidth(s1)+1e-4),0.,1.)*smoothstep(.9,.3,w1)*smoothstep(.42,.8,n)*(.55+.45*sin(f.y*.7+uTime*.07));
    thr2=clamp(1.2-abs(s2)/(fwidth(s2)+1e-4),0.,1.)*smoothstep(.9,.3,w2)*smoothstep(.5,.85,n2)*smoothstep(.3,.6,n); }
  col+=mix(tsJ2,mix(tsJ1,c1,.3),smoothstep(.25,.75,n2))*smoothstep(.26,.8,n)*(.03+(.13*tsKick+.22*tsLo.x+.19*tsFl+.13*mv)*(.35+.65*smoothstep(1.5,.7,tsZE))+.05*smoothstep(.8,.3,tsZE))*(1.-.6*exp(-r*r*7./(tsZs*tsZs)))*(1.-.7*dst)*(.1+1.1*fil*fil)*.06;   // (8 Dec, owner: "it's all blurry") the soft body is all but gone: the cloud is its filaments and threads   // (6 Dec) the cloud body gathers onto its filaments: wisps and veils, not soft blobs (8 Dec: under half, and only on the filaments)
  float fw=fwidth(fil)+1e-4,fcr=clamp(1.25-abs(fil-.62)/fw,0.,1.);   // (8 Dec) filaments as contour lines about 2 px wide at any resolution: a drawn wisp, never a filled or blurred patch
  col+=mix(mix(tsJ1,tsJ2,smoothstep(.3,.8,n2)),tsK3,.25*smoothstep(.5,.9,fil))*(.05*fil*fil+.9*fcr*(.5+.5*fil))*(1.-.85*dst)*smoothstep(.2,.75,n)*(.06+.45*mv+.2*tsLo.x+.14*tsKick)*(1.-.75*exp(-r*r*7./(tsZs*tsZs)))*smoothstep(.12,.4,tsZE+.1);
  col+=(tsJ1*thr+mix(tsJ2,tsK3,.3)*thr2)*(1.-.8*dst)*(.06+.3*mv+.45*tsLo.x+.2*tsKick)*(1.-.85*exp(-r*r*7./(tsZs*tsZs)))*smoothstep(.12,.4,tsZE+.1);
#if HD>=1
  // v19: nebula filaments: more ridged octaves of the same warped field, each one stopping where its wavelength reaches the pixel
  {vec2 f=q;float amp=.5,fq=1.,rg=0.,wA=0.;int oN=int(clamp(2.+1.3*uDetail,0.,14.));
   for(int o=min(int(uTime),0);o<14;o++){
     if(o>=oN)break;
     f=mat2(1.6,1.2,-1.2,1.6)*f+vec2(.7,1.3);f+=.3*sin(f.yx*1.7);fq*=2.;
     float wf=smoothstep(.34,.1,px*fq*2.3);
     rg+=amp*wf*(1.-abs(sin(f.x)*cos(f.y)));wA+=amp;amp*=.62;
   }
   rg=rg/max(wA,1e-3);
   col+=mix(tsJ2,tsJ1,smoothstep(.3,.8,n2))*pow(clamp(rg,0.,1.),7.)*(.12+.12*mv)*smoothstep(.2,.7,n)*(1.-.6*exp(-r*r*7./(tsZs*tsZs)));}
#endif
  // sparse stars, twinkling with the hats. (9 Dec, round 2) They stream outward from the hero: a log-polar field drifting slowly out,
  // pushed further out by the sub (eased), each star a crisp radial streak that lengthens with the push
  {float Ks=18.,u=log(max(r,1e-3))*Ks-uTime*.9-9.*tsBassX,v=ai*112.;vec2 si=floor(vec2(u,v));float sh=h21(si+7.3);
   vec2 so=.25+.5*vec2(sh,fract(sh*7.13));float rS=exp((si.x+so.x+uTime*.9+9.*tsBassX)/Ks),aS=(si.y+so.y)/112.*TAU-1.5708;
   vec2 e=vec2(cos(aS),sin(aS)),dq=pc-rS*e;float al=dot(dq,e),pe=dot(dq,vec2(-e.y,e.x));
   float L=px*(.2+5.*tsBassX)*smoothstep(.05,.5,rS),dd=length(vec2(pe,max(abs(al)-L,0.)));
   col+=mix(c2,vec3(1),.3)*clamp((px*(.9+.6*tsHatE)-dd)/px+.5,0.,1.)*step(.78,sh)*smoothstep(.1,.3,rS*tsZE)*(.25+(1.6*tsHat+1.1*tsHatE)*tsSq(fract(sh*31.7))+1.2*tsLo.w+.7*tsLo.z+1.1*tsBassX);}
#if HD>=1
  // v19: more star layers, each finer, faded out where a star would fall below a pixel; lit by the top end like the first layer
  {int nL=int(clamp(1.+.9*uDetail,0.,10.));
   for(int L=min(int(uTime),0);L<10;L++){
     if(L>=nL)break;
     float fL=float(L)+1.,sk2=38.*pow(tsZE,.7)*pow(1.62,fL);vec2 sg2=p*sk2+vec2(fL*3.1,fL*1.7),si2=floor(sg2);
     float s2=h21(si2+fL*11.),sp2=px*sk2;vec2 so2=.25+.5*vec2(s2,fract(s2*7.13));
     col+=mix(c1,c2,fract(s2*3.3))*smoothstep(1.1*sp2,.15*sp2,length(fract(sg2)-so2))*step(.88,s2)*smoothstep(.42,.14,sp2)*(.16+.9*tsHat*tsSq(fract(s2*31.7))+.3*tsLo.w);
   }}
#endif
  // v20 PENTAGRID. Behind everything, a quasicrystal: five families of parallel lines (de Bruijn's pentagrid, the plane slice of a
  // five-dimensional cubic lattice, so it belongs with the polytopes). Each family is one band (bass, low-mid, mid, high-mid,
  // presence) and brightens with it; on each beat of the bar one family hops a whole cell and lands on itself; dashes of light run
  // along the lines on the highs; the rhombic tiles between the lines carry a faint two-tone parity tint that the mids deepen.
  // It sits deeper than the hero (parallax), is infinite (a pulled-back view is never empty) and is dimmed behind the hero.
  // v26: the mids breathe the whole quasicrystal out from the centre, a few percent on each mid accent.
  {
    float kp=3.3*pow(tsZE,.55)*(1.-.08*mv),bb=uBar*4.,keep=1.-.93*exp(-r*r*6./(tsZs*tsZs)),par=0.,edge=1e9,tid=0.;
    vec2 pg=p*kp+tsH*.3;vec3 pgc=vec3(0.);float wvP=tsWv(p);
#if HD>=1
    int nSc=HD>=3?3:2;
#else
    const int nSc=1;
#endif
    for(int sc=min(int(uTime),0);sc<nSc;sc++){
      float fs=float(sc),ksc=pow(1.618034,fs),vis=fs<.5?1.:smoothstep(.4,.12,px*kp*ksc*3.)*.6/fs;   // finer copies (higher tiers), each a golden ratio smaller, stop at the pixel
      for(int j=min(int(uTime),0);j<5;j++){
        float fj=float(j),an=fj*1.2566371+.3+uP5.w*.003+fs*.31;
        vec2 e=vec2(cos(an),sin(an));
        float hop=fj<3.5?smoothstep(0.,.4,clamp(bb-fj,0.,1.)):fract(uP5.w*.125);
        float x=dot(pg,e)*ksc+.2+.17*fj+hop*(1.-min(fs,1.)),y=dot(pg,vec2(-e.y,e.x))*ksc;
        float fx=floor(x+.5),d=abs(x-fx)/(kp*ksc);
        float bv=tsBandOf(fj+1.),hsh=fract(sin(fx*12.9898+fj*78.233+fs*3.7)*43758.5453);
        float ln=smoothstep(px*1.2,px*.3,d-px*(.12*bv*bv+.45*wvP));   // (8 Dec) at least 1.5 px wide: crisp at 0.6 scale   // (28 Nov, Claude: half the width) (5 Dec: hairlines; the owner: the background lines drown the shape)
        float run=smoothstep(.17,.02,abs(fract(y*.3-tsHp*.22*(hsh-.5)*2.+hsh*7.)-.5))*step(.62,hsh);
        pgc+=tsGrad(fj*.2+.08*hsh+.5)*ln*vis*(.012+.09*bv*bv+.32*wvP+.13*tsBassX)+mix(tsGrad(fj*.2+.08*hsh+.5),vec3(1.),.3)*smoothstep(px*1.2,0.,d-px*.1)*vis*run*(1.2*hgh+.08*bv*bv);   // (2 Dec, Claude) the grid sinks back: dim lines at rest, the shockwave lights them, the dashes run on the highs   // v26b dashes run along each family's lines with its own band too
        if(sc==0){par+=fx;edge=min(edge,d);tid+=fx*(1.7+fj*2.31);}
      }
    }
    // the tiles (stained glass): the cells between the lines light in concentric bands around the hero, every third band at a time, and
    // the lit bands step one band outward on every beat; inside a band the cells alternate two palette colours by the parity of their
    // five strip indices. The mids set how bright. Flat colour, inset from the lines, never under the hero.
    // v26 the glass plays, every pane crisp and flat and sparse: the low end breathes the bands in and out, the kick's shockwave
    // lights a thin ring of panes as it crosses them, a snare flashes a scatter of panes of one colour, the highs and hats make
    // single panes glint
    float bt=uP5.w,bnd=floor(r*3.4/tsZs*(1.-.07*bsw)),cls=mod(bnd-floor(bt),3.),sm=smoothstep(0.,.25,fract(bt));
    float lit=(cls<.5?sm:cls>1.5?1.-sm:0.),ins=smoothstep(px*2.,px*5.,edge),th=fract(sin(tid*.7131+bnd*3.1)*43758.5453);
    float kr=wvP*sqrt(wvP);   // the shockwave front, narrowed
    // v26b the glass rests as deep jewel colour under the lines; a whole ring or band of panes comes up only when its band hits:
    // the kick's ring, the snare's band (the one between the lit bands), the lit bands on a mid or upper-mid onset, and single glints on upper-mid
    // onsets in the other bands
    float tl=.004+(.3*mv+.55*tsMidX+.12*tsBassX+.12*max(max(tsBOn.x,tsBOn.y),max(tsBOn.z,tsBOn.w)))*lit*smoothstep(1.5,.7,tsZE)+(   // (close up the panes are huge: they stay dark)
      1.6*kr+.55*tsFl*step(abs(cls-1.),.5)
      +max(uO2.x,uO2.y)*step(.5,abs(cls-1.))*step(.75,th))*smoothstep(.13,.36,tsZE);   // hit panes fade out far away (no confetti)
    // (2 Dec, Claude) leaded glass, not flat paint: a soft knee on how bright a pane gets, each pane its own depth of tint,
    // light gathering at its lead seams and the middle staying deep
    vec3 gc=tsGrad(.15+.5*mod(par,2.)+bnd*.09);gc=mix(gc*gc*1.25,gc,.35+.3*th);
    float seam=exp(-max(edge-px*5.,0.)*max(kp*9.,1./(px*7.+.006))),tlk=tl*1.7/(1.+1.7*tl);
#if HD>=1 && !defined(PHONE)
    // A cut along the existing pentagrid panes catches light in the gaps
    // between figures. Use the same nearest seam for both sides of the bevel.
    // Keep the lead dark, the glass clear and the accent off the hero.
    float paneD=edge*kp,aa=px*kp;
    float face=abs(paneD-.038);
    // Cap the width in pixels too, so at Native the rims stay finer than the bars.
    float cut=clamp((min(.038,4.6*aa)-face)/min(.014+aa,2.55*aa),0.,1.);
    float lip=clamp(1.15-face/aa,0.,1.);
    vec3 glint=mix(tsJ0,tsJ1,smoothstep(-.54,.54,ps.x+.55*ps.y));
    glint=mix(glint,tsJ2,smoothstep(.1,.6,abs(ps.y-.32*ps.x)));
    float lum=dot(glint,vec3(.2126,.7152,.0722));
    float tint=(.196+.126*lip+.112*clamp(1.-40.*face,0.,1.))/(.045+lum);
    vec3 lens=glint*(tint*cut*smoothstep(.45,1.5,uDetail)*(1.-smoothstep(.018,.06,aa)));
    col=max(col,lens*(.35+.65*tsClr)*(.61+.39*smoothstep(.005,.009,aa)));
#endif
    col+=(pgc+gc*ins*tlk*(.03+.025*th+.6*seam))*keep*(.55+.45*hud)*(.25+.75*tsClr);
  }
  col+=tsLatC*.45*tsClr;
  // ring tick = frequency (bass at the bottom)
  float x=1.-abs((id+.5)/N*2.-1.),sv=spec(.03+x*.9);
  // hero bloom: the low end swells it wider and brighter
  col+=mix(c1,c2,.35*mv)*(.002+.02*tsKick+.012*bsw+.15*tsFl+.012*mv)*exp(-r*r*max(1.,1.5*tsZE*tsZE)*(18.-4.*bsw-4.*tsKick-3.*mv)/(tsZs*tsZs))*(form>1.5?.5:1.);
  {
    // volumetric light beams from the hero, brightness by the four mid/high bands, turning slowly with the beat
    float NR=16.,ra=a/TAU*NR+uP5.w*.0625,ri=mod(floor(ra),NR),rf=fract(ra)-.5;
    float bs=dot(tsBand,max(1.-abs(3.*(1.-abs((ri+.5)/NR*2.-1.))-vec4(0,1,2,3)),0.));
    {float rw=abs(rf)*TAU/NR*r;   // v20: each beam is a crisp ray with a faint core of glow, not a fat wedge of haze
     col+=mix(c1,c2,fract(ri*.37))*(smoothstep(px*1.2,px*.3,rw-px*(.15+1.1*bs*bs))*.5)*smoothstep(.06,.4,r)*exp(-r*(1.3-.45*bs))*(.03+.95*bs+.05*tsKick+.04*bsw+2.6*tsFl)*hud*(.3+.7*tsClr);}   // (5 Dec) thinner and half as bright
    // guide ring at the spectrum ring's base (the finer concentric guides were cut for compile budget)
    col+=c1*.25*smoothstep(px*1.5,0.,abs(r-R0+.006))*hud;
    // spectrum ring: bold segmented bars, mirrored left/right, bass at the bottom; a loud bin reaches far out
    float sv3=clamp((sv-.1)*1.25,0.,1.),len=.01+.17*sv3*sv3,ta=abs(fract(ai*N)-.5)*TAU/N*r,seg=abs(fract((r-R0)/.021)-.5)*.021;
    col+=mix(tsGrad(x*.5),vec3(1.),.25*smoothstep(R0,R0+len,r))*smoothstep(px*1.1,0.,ta-.0028*r/R0)*smoothstep(px,0.,seg-.0085)*smoothstep(px,0.,R0-r)*smoothstep(px,0.,r-R0-len)*(.25+1.*sv3)*hud;   // (5 Dec) finer bars, shorter reach (bold bars under twin heroes read as a beard)
  }
  // ---- kick shockwaves: a crisp polygon front (the ring's symmetry) leaves the hero on every kick, with a soft wake
  // behind it, and lights whatever it passes (satellites, tsWv). Light only.
  {float nw=max(tsRingN,5.),an=a+uP5.w*.2,rp=r*cos(mod(an,TAU/nw)-3.14159/nw)/cos(3.14159/nw);
   for(int i=0;i<2;i++){float f=i==0?tsWF.x:tsWF.y,am=i==0?tsWA.x:tsWA.y;
     float dw=rp-f;
     float dash=smoothstep(-.25,.25,sin(an*nw*5.));
     col+=mix(c1,vec3(1.),.6)*am*dash*smoothstep(px*1.8,0.,abs(dw)-px*.7)*1.3;
     col+=mix(c1,c2,.5)*am*.1*exp(min(dw,0.)*9.)*step(dw,0.);}}
  // ---- high glitter: fine crossed dust (screen space, so it never blurs) that only the highs light
  if(hgh>.02){
    vec2 gq=scr()*46.*pow(tsZE,.12),gi=floor(gq),gf=fract(gq)-.5;
    vec2 dg=gf-(vec2(fract(gi.x*7.13+gi.y*3.71),fract(gi.x*3.71-gi.y*7.13))-.5)*.62;
    float gd=length(dg),tw=.55+.45*sin(uTime*(1.1+1.7*fract(gi.x*.37+gi.y*.73))+gi.x*.7+gi.y*1.3);
    float cr0=smoothstep(.11,0.,min(abs(dg.x),abs(dg.y)))*smoothstep(.3+.25*hgh,0.,gd)*step(.35,fract(gi.x*1.7+gi.y*.9));
    col+=mix(tsK0,tsK2,fract(gi.x*.31+gi.y*.17))*(smoothstep(.1+.12*hgh,0.,gd)*.85+cr0*1.1)*smoothstep(.05,.8,hgh)*tw*(.5+.5*hud)*2.6*(.2+.8*tsClr)*step(.88,h21(gi+5.7));   // (6 Dec) a third of the cells: the full grid of dots read as a dotted screen over everything
  }
  // ---- hat sparks: short radial dashes streaming out of the hero, lit only by the top end
  if(hgh>.02){
    float ag=(a/TAU+.5)*44.,ai2=floor(ag),rw=log(r+.05)*5.2-tsHp*.55+fract(ai2*.37)*9.,ri2=floor(rw),hs=h21(vec2(ai2,ri2)+3.1);
    float cd=abs(fract(ag)-.5-(hs-.5)*.55)*TAU/44.*r,ad=abs(fract(rw)-.5);
    col+=mix(tsGrad(hs),vec3(1.),.12)*step(.55-.2*hgh,hs)*smoothstep(px*1.3,px*.3,cd)*smoothstep(.34,.12,ad)*smoothstep(.1,.28,r)*(.03+2.6*hgh)*(.4+.6*tsClr)*smoothstep(1.25,.45,r/tsZs);   // (5 Dec) round the hero, not over the whole frame
  }
  return col;
}
// per-pixel instances chosen once before the job loop, two slots per formation (x = near layer, y = far layer):
// type, angles, centre, scale, intensity, hue, line width, vertex rings, colour spread, fill strength
vec2 tsXty,tsXS,tsXI,tsXT,tsXlw,tsXvr,tsXsp,tsXhz,tsXfl;vec4 tsXan0,tsXan1,tsXC;
vec2 tsCC;vec4 tsCan;float tsCT,tsCI;
void tsPrep(float form){
  vec2 p=tsP;float br=uP3.x;
  // the colossal lattice: giant polytopes far bigger than the frame, turning slowly on their own, with light trains
  // on their edges and large vertex nodes; it fades in as the view pulls back
  vec2 g=vec2(8.2,7.),ci=floor((p-tsH*.5)/g+.5);float cid=ci.x+7.*ci.y;
  tsCC=ci*g+tsH*.5;tsCan=uP5.w*vec4(.019,.031,.013,.025)+cid*vec4(.9,.4,1.3,.2);tsCT=.5+cid*.13;
  tsCI=1.2*smoothstep(.55,.2,tsZE)*(1.-.3*step(.5,abs(ci.x)+abs(ci.y)))*(.85+.4*tsLo.y);
  tsXlw=vec2(.0013,.001);tsXvr=vec2(1,0);tsXsp=vec2(.45,.35);tsXhz=vec2(.1,.04*tsZE);tsXfl=vec2(0.);tsLatC=vec3(0.);
  tsGi=0.;tsXin=vec4(-1.,.5,-1.,.5);tsXo2=vec4(0.);tsXrk=vec2(0.);tsXc0=tsJ0;tsXc1=tsJ1;tsYc0=tsJ1;tsYc1=tsJ2;
  if(form>1.5&&form<2.5){
    // GRID: a backdrop of large crisp wireframes framing the hero: columns scroll alternately up and down, column =
    // frequency (centre bass, edges treble); cells fade out as they pass behind the hero. Pulled back, cells grow
    // (deeper than the colossal lattice), so the grid never shrinks to mush.
    float cs=tsGc,ci=floor(p.x/cs),dir=mod(ci,2.)<.5?1.:-1.;
    float yo=p.y+dir*uP5.w*.5*cs+(tsLay>.5?mod(ci,2.)*.5*cs:0.);
#ifndef PHONE
    // Move the alternate columns through half a cell to stagger the rows.
    yo+=dir*cs*.24*tsPose;
#endif
    float cj=floor(yo/cs+.5);
    vec2 l=vec2(p.x-(ci+.5)*cs,yo-cj*cs);
    float x=clamp((abs(ci+.5)-.5)/3.,0.,1.),sv=spec(.04+x*.82);
    tsXC.xy=p-l+vec2(0.,.07*cs*tsSq(sin(3.14159*min(fract(uP5.w-.125*abs(ci))*1.8,1.))));   // (6 Dec) the cells dance too: each column hops on the beat, a wave running out from the middle
    tsXty.x=mod(ci+cj,2.)<.5?tsTB:tsTC;
    tsXfl.x=dir<0.?1.:0.;tsXan0=vec4(ci*.6,cj*.45,(ci-cj)*.3,ci*.2);
    tsXS.x=cs*.3*br*(.86+.22*sv);tsXlw.x=.0011;tsXhz.x=.12;tsXsp.x=.75;
    tsXI.x=(.7+1.*sv+1.3*tsWv(tsXC.xy))*smoothstep(.5*cs,.44*cs,max(abs(l.x),abs(l.y)))*smoothstep(.42,.7,length(tsXC.xy-tsH)/tsZs);
    tsXT.x=x*.5+cj*.23+ci*.11;
    tsXc0=tsJk(ci);tsXrk.x=.55;   // (8 Dec) each column in one of the troupe's hues, half over the palette
  }
  // far constellation field: a brick grid of dim polytopes at several depths drifting slowly upward, kept clear of the
  // hero; it sits deeper than the hero, so it moves less with the view zoom (parallax). Pulled back, lattice lines
  // join its cells into a honeycomb.
  float fc=.21*pow(min(tsZE,1.),-.6),kz=pow(tsZE,.5);vec2 q0=p*kz,q=q0+vec2(0.,uP5.w*.03)-tsH*.12;
  float rr=floor(q.y/fc+.5);q.x+=mod(rr,2.)*.5*fc;float cc=floor(q.x/fc+.5);
  vec2 l=q-vec2(cc,rr)*fc;
  float hh=h21(vec2(cc,rr)+17.),h2=fract(hh*7.31+.17),dep=fract(hh*13.7);
  tsXC.zw=(q0-l)/kz;tsXty.y=h2<.45?0.:h2<.8?1.:4.;
  tsXfl.y=hh<.5?0.:1.;tsXan1=vec4(hh,h2,dep,hh*h2)*6.28;
  float bvF=tsBandOf(hh*64.);tsXS.y=fc*(.1+.12*dep)*br/kz*(.92+.28*bvF);tsXT.y=.5+hh*.6;
  // (8 Dec) the far troupe: many tiny dancers, each in one of the three group hues, hopping as a ripple runs out from the hero on
  // every beat (a canon across the whole field) and twinkling with the hats
  {float fh=tsSq(sin(3.14159*clamp(fract(uP5.w-length(tsXC.zw-tsH)*.3)*2.2,0.,1.)));tsXS.y*=1.+.3*fh;tsXC.zw+=vec2(0.,.35*tsXS.y*fh);
   tsYc0=tsJk(floor(h2*3.));tsXrk.y=.85;}
  vec2 hc=tsXC.zw-tsH;hc.x=abs(hc.x)-.42*tsTw;
  float clr=form<.5?smoothstep(.12,.4,length(tsXC.zw)):smoothstep(.42,.68,length(hc)/tsZs);   // (5 Dec) a wider berth round the hero
  tsXI.y=smoothstep(7.,14.,tsXS.y/tsPx)*(1.+.8*tsHatE*step(.6,fract(hh*5.1)))*step(.3,hh)*(.1+.36*dep*dep)*(form>.5&&form<1.5?.55:1.)*(.55+1.2*bvF+2.*tsWv(tsXC.zw)+1.2*tsBassX+.9*tsKick+.8*tsMidX+1.2*tsFl)*clr*(form>1.5&&form<2.5?.6:1.)*(1.4-.4*smoothstep(.2,.85,tsZE))*smoothstep(.5*fc,.4*fc,max(abs(l.x),abs(l.y)));
  float lat=smoothstep(.85,.4,tsZE),ld=min(abs(l.x),abs(l.y))/kz;
  tsLatC=tsK1*lat*(.07+.1*tsBand.x)*clr*smoothstep(tsPx*1.4,0.,ld-tsPx*.25)*smoothstep(.2*fc,.32*fc,length(l));
  // (8 Dec) THE GIANTS: five large dancers close to the camera, round the frame's edge and partly out of it (they move less with the
  // zoom than the world does, so they stay at the edge from zoom 0.15 to 1 and leave the frame closer in). Each is a compound of two
  // 4D shapes, one inside the other, in two of the group hues; they sway with the bar, swell with the sub, and answer every snare
  // with a quarter turn in 4D. A pixel near a giant draws it in the far slot (the tiny far dancers give way there).
  vec2 gC=vec2(0.);float gS=1.,gF=pow(tsZE,.3);
  if(form<1.5||form>2.5){
    vec2 gq=(p-tsH)*tsZE/gF,ge=gq/vec2(1.12,.64);float b=uP5.w,gr0=b*.0078125;
    float gi=floor((atan(ge.y,ge.x+1e-7)/TAU-gr0)*5.+.5),gid=mod(gi,5.),gh=h11(gid*3.7+floor(uSeed.x*64.)),gA=(gi+(gh-.5)*.24)/5.*TAU+gr0*TAU;
    gC=vec2(cos(gA),sin(gA))*vec2(1.12,.64)+.025*vec2(sin(TAU*b*.5+gid*1.7),cos(TAU*b*.25+gid));
    gS=(.085+.035*fract(gh*7.3))*(1.+.14*tsBassX+.18*tsKick+.05*tsFl);   // (9 Dec) smaller: none over about 5% of the frame
    float gd=length(gq-gC)/gS;
    if(gd<2.4*(1.+uP3.y)){
      tsGi=1.;tsXC.zw=tsH+gC*gF/tsZE;tsXS.y=gS*gF/tsZE;
      float gt=mod(gid+floor(uSeed.z*5.),5.),g4=step(3.5,gt);vec4 sel=vec4(equal(vec4(gt),vec4(0.,1.,2.,3.)));
      tsXty.y=dot(sel,vec4(0.,2.,1.,4.))+11.*g4;                       // tesseract, 24-cell, 16-cell, 5-cell, 3-12 duoprism
      tsXin.zw=vec2(dot(sel,vec4(1.,4.,0.,4.))+g4,dot(sel,vec4(.5,.4,.48,.62))+.45*g4);   // ... with a 16-cell, 5-cell, tesseract, 5-cell, 16-cell inside
      float tw=(tsTwi-1.+smoothstep(0.,1.,clamp(tsSnT+.15,0.,1.)))*1.5708,od=mod(gid,2.);
      tsXan1=vec4(gid*1.3+.4,gid*.9,gid*.5,gid*1.7)+vec4(1.-od,0.,0.,od)*tw+vec4(0.,.3,0.,.25)*sin(TAU*b*.125+gid);
      tsXfl.y=od;tsYc0=tsJk(gid);tsYc1=tsJk(gid+1.);tsXrk.y=1.;tsXT.y=gid*.2;tsXlw.y=.0011;tsXvr.y=1.;tsXsp.y=.5;tsXhz.y=0.;
      // never over the hero: a giant fades as the view closes in and the hero grows toward it
      float hr=.62*uP3.x*tsZs*tsZE;
      tsXI.y=(.4+.25*tsLo.x+.2*tsBand.y+.8*tsFl+.5*tsWv(tsXC.zw))*smoothstep(.0,.12,(length(gC)-1.35*gS)*gF-hr);
    }
  }
  if(form<1.5||form>2.5){
    // (6 Dec, owner: "imagine more shapes all around dancing together in the scene") THE TROUPE. Round the hero (NEST: round the
    // nest) stand rings of fine-lined 4D dancers on a log-polar lattice: ten to a ring, each ring 1.86 times wider than the last,
    // so the cells stay as wide as they are deep and the dancers grow toward the frame's edge like a crowd seen in depth. Every pixel
    // finds its one dancer by ring and place (one polytope per pixel, whatever the crowd). The dance, all on the beat:
    // - the rings step round a quarter place per beat with a gliding ease, alternate rings turning against each other;
    // - every dancer hops outward on each beat; in the carousel the hop rolls round the ring as a wave, in the pulse all hop at once;
    // - partners (odd and even places) sway in 4D in mirror image and counter-rotate; the whole troupe turns with the hero's 4D turn;
    // - the spiral turns the rings into arms; the breathe swells the troupe out and back over each bar.
    // The dance changes on new sections and drops (eased in JS); the dancers' shapes change with the polytope set, at a burst's peak.
    // (8 Dec) fourteen to a ring, each ring 1.57 times wider (square cells), so three rings stand round the hero at home and more
    // when the view pulls back. The rings belong to three groups that answer different parts of the music, each in its own hue:
    // the bass ring hops on the beat, the mids ring answers on the off-beat and sways wider with the mids, the hats ring hops a
    // quarter later and draws the dotted paths. The rings flow: a build draws them in toward the hero, a drop throws them out.
    vec2 pc=p-tsH;float N=14.,b=uP5.w,lgG=.4488;
    float rs=(form<.5?.9:.8*tsZs)*(1.-.12*tsBu)*(1.+.09*tsDw.z*(.5-.5*cos(TAU*b*.25))+.16*tsBassX);   // (9 Dec, round 2) the rings breathe outward with the bass
    float u=log(max(length(pc),1e-3)/rs)/lgG+tsFlw,k=floor(u+.5),par=mod(k,2.);
    vec3 gw=vec3(equal(vec3(mod(k,3.)),vec3(0.,1.,2.)));
    float orb=(floor(b)+smoothstep(0.,.55,fract(b))+2.*tsKc)*.25*(par*2.-1.)+.5*k*tsDw.y;   // (9 Dec, round 2) + half a place per kick
#ifndef PHONE
    // Re-space the interlocking rings by up to one place. Moving the cell and its
    // centre together keeps the dancers and their dotted paths in the same slot.
    orb+=tsPose*(.55*(par*2.-1.)+.48*(gw.x-gw.z));
#endif
    float x=atan(pc.y,pc.x+1e-7)/TAU*N-orb,s=floor(x+.5),sid=mod(s,N),dp=mod(s,2.);
    float hp=fract(b-tsDw.x*sid/N*2.-.5*gw.y-.25*gw.z);
    float hop=tsSq(sin(3.14159*min(hp*1.8,1.)))*dot(gw,vec3(.5+.7*clamp(tsLo.y+.6*tsKick,0.,1.),.35+.7*tsBand.y,.3+.8*tsHatE));
    float rc0=rs*exp(lgG*(k-tsFlw)),rc=rc0*exp(lgG*.1*hop),ac=(s+orb+(.07+.12*gw.y*tsBand.y+.16*tsMidX)*sin(TAU*b*.5+dp*3.14159))/N*TAU;
    tsXC.xy=tsH+rc*vec2(cos(ac),sin(ac));
    // the shapes: mostly the light polytopes (they stay line work at a hundred pixels), now and then the set's own; each ring its own mix
    float ti=mod(par*2.+dp+tsTA+3.*tsTB+5.*tsTC+3.*mod(k,3.),8.),tl=tsTB+tsTC*3.;
    float ty=dot(vec4(4.,0.,1.,4.),vec4(equal(vec4(ti),vec4(0,1,2,3))))+dot(vec4(1.,0.,mod(tl,2.)<.5?2.:11.,mod(tl,3.)<.5?3.:0.),vec4(equal(vec4(ti),vec4(4,5,6,7))));
    ty=mix(ty,step(2.5,ty),step(1.5,ty)*step(.5,abs(ty-4.))*step(.13*rc/tsPx,75.));   // (8 Dec, owner: "it's all blurry") under 75 px a 24-cell or duoprism becomes a tesseract or 16-cell: line work, not a knot
    tsXty.x=ty;
    // a shape within the shape: tesseract and 16-cell hold each other, a 5-cell holds a 5-cell; the denser 24-cell and duoprisms stay single
    tsXin.x=ty<.5?1.:ty<1.5?0.:abs(ty-4.)<.5?4.:-1.;
    tsXfl.x=dp;tsXan0=vec4(1.3,.7,2.1,.4)*(par*2.+dp+1.)+vec4(.6,0.,.4,0.)*sin(TAU*b*.5+dp*3.14159)+vec4(0.,.3,0.,.5)*k;
    float bv=tsBandOf(2.+mod(k+dp*2.,5.)),wR=tsWv(tsXC.xy);
    float Sd=.13*rc*(1.+.12*hop+.12*bv+.36*tsKick+(.18+.08*gw.x)*tsBassX+(.12+.2*gw.y)*tsMidX+.16*tsFl);   // (9 Dec) every dancer punches with the kick and swells with the bass
    // the waltz: the inner shape steps out of its partner and the two turn round each other, half a turn per bar, alternate dancers
    // the other way
    float wph=TAU*(b*.125*(dp*2.-1.)+sid*.13);tsXo2.xy=tsPw*.92*Sd*vec2(cos(wph),sin(wph));
    tsXin.y=mix(abs(ty-4.)<.5?.62:.47,1.,tsPw);tsXS.x=Sd*(1.-.4*tsPw);
#ifndef PHONE
    // Adjacent partners turn through opposite planes. Let one core recede into
    // its shell while its neighbour holds, then trade places. Waltzes stay open.
    float hand=tsPose*(dp*2.-1.);
    tsXan0+=vec4(hand,tsPose,-hand,-tsPose)*vec4(.96,.7,1.25,.32);
    tsXin.y*=1.-.28*max(hand,0.)*(1.-tsPw);
#endif
    {float sf=smoothstep(0.,.5,tsSnT+.15),kk=k+tsTwi;vec3 pg=tsGrad(.13*k+.25*dp);
     tsXc0=mix(mix(tsJk(kk-1.),tsJk(kk),sf),pg,.32);tsXc1=mix(mix(tsJk(kk),tsJk(kk+1.),sf),pg,.32);}tsXrk.x=1.;   // (9 Dec, round 2) snare: each dancer takes the next group's colour
    // rings fade in from the hero (a ring flowing in dives into it) and out where the giants stand
    vec2 gq2=(tsXC.xy-tsH)*tsZE/gF;
    tsXI.x=.7*(.55+.6*bv+1.3*wR+.5*hop+1.4*tsBassX*(gw.x+.6)+1.6*tsMidX*(gw.y+.55)+1.6*tsHat*(gw.z+.25)+1.5*tsKick+1.6*tsFl)   // (9 Dec) each ring lights with its own band (bass, mids, hats), the others a little; the kick lights all*smoothstep(.66,.95,rc0/rs)*smoothstep(.98*gF,.74*gF,rc0*tsZE)
      *smoothstep(1.25,2.1,length(gq2-gC)/gS)*(form<.5?.8:1.)*step(form,2.5);
    tsXT.x=.15+.19*k+.5*dp;tsXlw.x=.0011;tsXhz.x=.03;tsXsp.x=.6;tsXvr.x=0.;
    // the hats' dotted paths: behind each dancer a trail of fine dots runs back along its ring toward the dancer behind it
    {float dir=par*2.-1.,tb=fract(-x*dir),dr=length(pc)-rc0,da=(fract(tb/.075+.5)-.5)*.075*lgG*rc0;
     float dot0=smoothstep(tsPx*1.5,tsPx*.4,length(vec2(dr,da)))*smoothstep(.28,.4,tb)*exp(-(tb-.3)*2.6);
     tsAcc+=tsJk(k)*dot0*(.04+1.3*tsHatE+.5*tsLo.w+.3*gw.z)*smoothstep(.66,.95,rc0/rs)*smoothstep(.98*gF,.74*gF,rc0*tsZE)*step(form,2.5);}
  }
}
// draw job j of the current formation; returns false when there are no more jobs
bool tsJob(int j,float form,out float ty,out vec4 an,out vec2 C,out float S,out float lw,out float I,out float T,out float vr,out float sp){
  float br=uP3.x,bu=tsBu;
  vr=0.;C=vec2(0.);ty=tsTA;an=vec4(0.);T=0.;sp=1.;lw=.0016;I=0.;S=.1;tsMir=1.;tsHzK=0.;tsFlip=0.;tsBeadN=1.;tsVRm=3.2;tsKH=0.;tsBK=.4;tsStr=0.;
  tsN2=-1.;tsO2=vec2(0.);tsRk=0.;
  if(j<2){
    // the two per-pixel slots: 0 far layer, 1 near layer
    bool y=j==0;
    ty=y?tsXty.y:tsXty.x;an=y?tsXan1:tsXan0;C=y?tsXC.zw:tsXC.xy;S=y?tsXS.y:tsXS.x;I=y?tsXI.y:tsXI.x;T=y?tsXT.y:tsXT.x;
    lw=y?tsXlw.y:tsXlw.x;vr=y?tsXvr.y:tsXvr.x;sp=y?tsXsp.y:tsXsp.x;tsHzK=y?tsXhz.y:tsXhz.x;tsFlip=y?tsXfl.y:tsXfl.x;
    float yf=y?1.:0.;vec2 in2=mix(tsXin.xy,tsXin.zw,yf);tsN2=in2.x;tsS2=in2.y;tsO2=mix(tsXo2.xy,tsXo2.zw,yf);tsRc=mix(tsXc0,tsYc0,yf);tsRc2=mix(tsXc1,tsYc1,yf);tsRk=mix(tsXrk.x,tsXrk.y,yf);
    tsA2=an.wzyx*1.3+vec4(tsSpn,0.,.7*tsSpn,0.)+vec4(0.,1.,0.,-1.)*TAU*tsMph;tsT2=T+.5;
    return true;
  }
  if(j==2){
    // the colossal lattice (placed in tsPrep); v26b it breathes with the sub, the mids and the upper mids
    tsBK=0.;C=tsCC;ty=tsTD;tsFlip=2.;an=tsCan;S=2.5*(1.+.08*tsLo.x+.12*(tsBand.x+tsBand.y)+.13*(tsBand.z+tsBand.w));lw=.0034;vr=1.;sp=.28;tsBeadN=5.;tsVRm=4.5;tsHzK=.08;T=tsCT;I=tsCI;
    return true;
  }
  if(form<.5||form>2.5&&j>3){
    // NEST: shells born at the centre every two beats, growing outward, alternating polytope families.
    // FLY: the same endless zoom, but every shell is a lattice plane of polytopes (alternate cells counter-rotate, each
    // plane lit by its own band), so the camera flies through a honeycomb (branch-free)
    float z=uP5.w*.5,fz=fract(z),id=floor(z)-float(j-3),fy=step(2.5,form),sbd=dot(tsBand,vec4(equal(vec4(mod(id,4.)),vec4(0.,1.,2.,3.))));
    // v26 each shell swells a little with its own band (shape, not only light)
    S=.018*pow(2.1,float(j-3)+fz)*br*(1.+.28*sbd);
    float m3=mod(id,3.),g=S*6.;ty=m3<.5&&fy<.5?tsTA:m3<1.5?tsTB:tsTC;
    vec2 cl=floor((tsP-tsH)/g+.5)*fy;C=tsH+cl*g;
    tsFlip=mod(cl.x+cl.y+id,2.);an=id*vec4(.7,.4,1.1,.3)+cl.xyxy*vec4(.7,.5,.3,.9);
#ifndef PHONE
    // In NEST and FLY each growing shell keeps its own offset throughout its life.
    an+=tsPose*vec4(m3-1.,.65,1.-m3,.85);
#endif
    lw=.0008+.006*S*exp(-S*S*11.);T=id*.17;sp=.8;tsStr=step(.06,S)*step(S,.3)*(1.-fy);   // (5 Dec) the middle shells carry the weight; the big outer ones thin to hairlines
    I=(1.1+.4*tsKick)*(1.-fy*.0+(1.-fy)*(.75*sbd-.3))*smoothstep(mix(.025,.03,fy),mix(.08,.07,fy),S)*smoothstep(mix(.68,.7,fy),mix(.36,.3,fy),S)
      *(1.+fy*(.6*sbd-.45))
      *mix(1.,smoothstep(.25,.45,length(C-tsH)/tsZs)*smoothstep(3.4,2.4,length(cl)),fy);
    vr=step(.06,S)*step(S,.5);tsHzK=.05*smoothstep(.6,.15,S);
    return S<mix(.68,.7,fy);
  }
  // CORE / GRID: 3 hero, 4 inner shell; FLY: 3 hero. Mirrored twins: each pixel draws the twin on its own
  // side (the hero frame is folded like the backdrop)
  if(j>4)return false;
  float S0=.58*br*(1.-.06*bu)*tsZs,sd=tsTw>.5&&tsP.x<tsH.x?-1.:1.;
  C=tsH+vec2(sd*.42*tsTw,0.);tsMir=sd;
  if(j==3){float hm=.5*(tsBand.x+tsBand.y);S=S0*(1.+.17*tsKick+.14*tsBassX);lw=.0017*(1.+.35*hm+.3*uB2.z);tsStr=1.;I=1.45+.7*tsKick+.5*hm+.35*uB2.z+.45*tsLo.x;vr=1.;tsBK=1.;tsHzK=.02+.3*tsFl;tsKH=.9*max(uO1.x,uO1.y);}
  else{
    // the inner shell is the mids' instrument: it swells and brightens with the mid bands
    float md=.5*(tsBand.x+tsBand.y);
    ty=tsTB;tsFlip=1.;an=vec4(.5,1.,0.,2.);S=S0*(.13+.22*md);   // (9 Dec) a small core inside the hero's inner cell, not a second tangle through it
#ifndef PHONE
    an+=tsPose*vec4(1.4,-.65,.9,.55);
#endif
    tsBK=1.;lw=.0012;I=(.25+.8*md+.3*tsFl)*(1.-uP3.w);T=.5;tsRc=tsK3;tsRk=.7;tsHzK=.06*(.6+.6*md);}
  return true;
}
#if HD>=1
// v19: extra instances per tier, drawn by the same loop. The first ones: a nest of thin companion polytopes round the hero (more of them per tier). Everything else: further constellation
// layers, each finer and deeper than the last, with the same keep-clear of the hero as the first layer
void tsJobX(int x,float form,out float ty,out vec4 an,out vec2 C,out float S,out float lw,out float I,out float T,out float vr,out float sp){
  float fx=float(x),br=uP3.x;
  vr=0.;sp=.7;lw=.0011;tsMir=1.;tsHzK=0.;tsBeadN=1.;tsVRm=3.2;tsKH=0.;tsBK=.25;tsStr=0.;tsFlip=mod(fx,2.);tsN2=-1.;tsO2=vec2(0.);tsRk=0.;
  float nSh=floor(clamp((1.+.8*uDetail)*clamp(1.3-.55*tsZE,.15,1.),0.,18.));   // (6 Dec) close up, where the hero fills the screen, the companions thin out (cost, and a clearer hero)
  if(fx<nSh){
    // the nest of companions: thin polytopes of every type at stepped scales through and beyond the hero, each on its own rotation and band
    float S0=.4*br*(1.-.06*tsBu)*tsZs,sd=tsTw>.5&&tsP.x<tsH.x?-1.:1.,m3=mod(fx,3.);
    C=tsH+vec2(sd*.42*tsTw,0.);tsMir=sd;
    ty=m3<.5?tsTC:(m3<1.5?tsTB:tsTA);an=vec4(1.1,.4,2.,.7)*(fx+1.);
    S=S0*(.62+.13*fx);T=.2+.17*fx;lw=.0009;I=.1*(.4+1.4*tsBandOf(fx+2.))/(1.+.1*fx);
    return;
  }
  float L=fx-nSh+1.,fc=.21*pow(min(tsZE,1.),-.6)*pow(.84,L),kz=pow(tsZE,.5+.06*L);
  vec2 q0=tsP*kz,q=q0+vec2(0.,uP5.w*(.03+.008*L)*(mod(L,2.)*2.-1.))-tsH*max(.12-.015*L,0.);
  float rr=floor(q.y/fc+.5);q.x+=mod(rr,2.)*.5*fc;float cc=floor(q.x/fc+.5);
  vec2 l=q-vec2(cc,rr)*fc;
  float hh=h21(vec2(cc,rr)+17.+L*9.),h2=fract(hh*7.31+.17),dep=fract(hh*13.7);
  C=(q0-l)/kz;ty=h2<.5?0.:(h2<.85?1.:4.);tsFlip=hh<.5?0.:1.;an=vec4(hh,h2,dep,hh*h2)*6.28;
  S=fc*(.14+.14*dep)*br/kz;T=.5+hh*.6+L*.11;lw=.0009;tsRc=tsJk(floor(h2*3.)+L);tsRk=.85;
  vec2 hc=C-tsH;hc.x=abs(hc.x)-.42*tsTw;
  float clr=form<.5?smoothstep(.12,.4,length(C)):smoothstep(.3,.5,length(hc)/tsZs);
  // a polytope only a few pixels wide piles all its edges onto the same pixels and sums to white: each layer appears only once its polytopes are large enough to read
  I=step(.35,hh)/(1.+.1*L)*(.05+.17*dep*dep)*(form>.5&&form<1.5?.6:1.)*(.55+1.1*tsBandOf(hh*64.)+1.2*tsWv(C))*clr*smoothstep(.5*fc,.4*fc,max(abs(l.x),abs(l.y)))*smoothstep(13.,34.,S/tsPx);
}
#endif
void realm(){
  tsZE=uZoom*uM2[1].x;tsBu=mod(uP3.z,256.)/255.;tsKc=floor(uP3.z/256.)/64.;tsGc=.34/pow(tsZE,.72);
  vec2 p=scr()/tsZE;
  tsPx=1./(uRes.y*tsZE);tsP=p;tsPalInit();tsLz=pow(tsZE,-.45);
  // edge families = low-mid, mid, high-mid, presence; their onsets flash them
  // shaped bands from JS (spectrum share x envelope, zero in silence), 6 bits each
  {float a=uM1[2].z,b=uM2[1].y;
   vec4 A=mod(floor(a/vec4(1.,64.,4096.,262144.)),64.)/63.,B=mod(floor(b/vec4(1.,64.,4096.,262144.)),64.)/63.;
   tsBand=vec4(A.xyz,B.x);tsLo=vec4(B.w,A.w,B.yz);}
  tsBassX=tsLo.x;   // (9 Dec) the bass drive from JS (level plus swing), zero in silence
 tsMidX=clamp((.5*(tsBand.x+tsBand.y)-.3)/.7,0.,1.);
  tsBOn=vec4(uO1.z,uO1.w,uO2.x,uO2.y);
  // vertex sparks: the highs and air (envelopes) plus their onsets
  tsSpk=clamp(.5*tsLo.z+1.1*max(max(uO2.x,uO2.y),max(uO2.z,uO2.w))+.6*tsLo.w+(.55+.45*tsBu)*uHat,0.,1.3);
  {float sq=uM2[0].x,fz=uM2[0].z;tsSrc=vec4(vec3(mod(sq,256.),mod(floor(sq/256.),256.),floor(sq/65536.))/255.*2.-1.,0.);tsFlw=mod(fz,4096.)/4095.*6.;tsPw=floor(fz/4096.)/127.;}
  tsSrc.w=sqrt(max(1.-dot(tsSrc.xyz,tsSrc.xyz),0.));tsSpn=uMT*.22;tsDW=mod(floor(uM2[2].x/32.),4096.)/1000.;tsMph=floor(uM2[2].x/131072.)/127.;
  vec4 g0=uP1,g1=vec4(uM1[0],uM1[1].x),g2=vec4(uM1[1].yz,uM1[2].xy);
  tsG=mat4(g0,g1,g2,vec4(-dot(g0.yzw,cross(g1.yzw,g2.yzw)),dot(g0.xzw,cross(g1.xzw,g2.xzw)),-dot(g0.xyw,cross(g1.xyw,g2.xyw)),dot(g0.xyz,cross(g1.xyz,g2.xyz))));
  tsSnT=uP4.x;tsFl=uP4.y;tsHp=uP4.z;tsKick=mod(floor(uP4.w),1000.)*.001;tsShr=fract(uP4.w);tsHat=max(uHat*(.85+.4*tsLo.w),.8*tsLo.w);tsKS=.2+1.5*vec4(equal(vec4(floor(mod(floor(uP4.w),4000.)/1000.)),vec4(0.,1.,2.,3.)));tsTwi=floor(uP4.w/4000.);tsEx=uP3.y;
  tsTA=mod(uP2.x,16.);tsTB=mod(floor(uP2.x/16.),16.);tsTC=mod(floor(uP2.x/256.),16.);tsTD=mod(floor(uP2.x/4096.),16.);tsHatE=floor(uP2.x/65536.)/63.;tsForm=mod(uP2.y,4.);{float d=floor(uP2.y*.25);tsDw=vec3(mod(d,128.)/127.,mod(floor(d/128.),256.)/255.,floor(d/32768.)/127.);}
  {float tw=uM2[1].z,sk=floor(tw*.5);tsTw=mod(tw,2.);vec2 age=vec2(mod(sk,2048.),floor(sk/2048.))/2047.;
    tsWF=(.1+2.1*age*(2.-age))/max(sqrt(tsZE),.4);tsWA=vec2(tsSq(1.-age.x),tsSq(1.-age.y));
    // (9 Dec) the kick's pulse through the 4D body: a front in w from the outer cell to the inner one (alternate kicks back), about 0.6 s
    float ka=min(age.x,age.y);tsKF=(mod(floor(mod(floor(uP4.w),4000.)/1000.),2.)<.5?1.:-1.)*(.85-2.5*ka);tsKA=(1.-ka)*(1.-smoothstep(.5,.75,ka));}
  tsBW=1.+1.2*tsBassX+.35*tsKick;
  {float ga=(floor(uP5.w)+smoothstep(0.,.3,fract(uP5.w)))*.5236+uSeed.y*TAU;tsGR=mat2(cos(ga),sin(ga),-sin(ga),cos(ga));}
  float lr=mod(uM2[2].x,32.);tsLay=mod(lr,2.);tsRingN=floor(lr*.5);tsPulse=mod(uM2[2].z,1024.)/1023.;tsBst=.2*floor(uM2[2].z/1024.)/1023.;
  float form=tsForm,exFade=1./(1.+tsEx*1.5);
#ifndef PHONE
  tsPose=(mod(uM2[2].z,1024.)-512.)/511.;
#endif
  tsH=form>.5?uP2.zw:vec2(0.);tsUnf=uP3.w;
  {float th=tsUnf*1.5708,sm=tsUnf*tsUnf*(3.-2.*tsUnf);tsUA=vec4(sin(th),cos(th),-cos(2.*th),sin(2.*th));tsUsh=vec4(0,0,-.5,.5)*sm;tsUsc=1./(1.+.75*sm);}if(form<.5||form>2.5)tsTw=0.;
  tsZs=mix(1.,.6,tsTw)*(1.-.3*min(length(tsH),.5));
  // string amplitudes: bass/kick bow, mids ripple, highs shiver (fractions of the edge length)
  tsAB=.05*clamp(.6*tsLo.x+.9*tsLo.y,0.,1.)+.09*tsBst/.2;tsAM=.028;tsAH=.013*clamp(.55*uB2.z+.45*uO2.z,0.,1.);tsAmp=.2*(tsAB+.5);
  tsAcc=vec3(0.);tsHeroC=vec3(0.);tsInC=vec3(0.);tsCov=0.;tsCvOn=0.;
  { // (5 Dec, owner: "the lines in the background drown out the big shape in the center") a clearing of ink round the hero: everything
    // behind it (the grid, the glass, the beams, the lattice, the constellation) sinks to a fifth inside the hero's reach and comes back
    // softly beyond it, so the shape stands clear. Twins: each gets its own. NEST has no single hero: a smaller, softer clearing.
    vec2 hc=p-tsH;hc.x=abs(hc.x)-.42*tsTw;float hr=.56*uP3.x*tsZs*(form>.5?1.:.6);
    tsClr=1.-(form>.5?.82:.55)*(1.-.3*tsKick)*exp(-tsSq(tsSq(length(hc)/max(hr,.02))));
  }
  tsPrep(form);
#if HD>=1
  float xg=0.;int jx=0,nX=int(clamp(2.+1.5*uDetail,0.,20.));
  for(int j=min(int(uTime),0);j<29;j++){
#else
  for(int j=min(int(uTime),0);j<9;j++){
#endif
#ifdef PHONE
    // Keep the near constellation, the hero and its inner shell. The distant
    // troupe and the colossal lattice each cost another complete edge walk.
    if(j==0||j==2)continue;
#endif
    float ty,S,lw,I,T,sp,vr;vec4 an;vec2 C;
#if HD>=1
    if(xg<.5&&!tsJob(j,form,ty,an,C,S,lw,I,T,vr,sp))xg=1.;
    if(xg>.5){if(jx>=nX)break;tsJobX(jx,form,ty,an,C,S,lw,I,T,vr,sp);jx++;}
#else
    if(!tsJob(j,form,ty,an,C,S,lw,I,T,vr,sp))break;
#endif
    // (28 Nov, Claude) the owner's word: the background lines at about half width and dimmer; the hero (CORE, GRID and
    // FLY) keeps its thick lines and is kept apart, so it can be laid over everything else at the end
#if HD>=1
    if(xg>.5){lw*=.45;I*=.6;}else
#endif
    if(j<3){float gk=j==0?tsGi:0.;lw*=mix(j==1?1.:.32,1.,gk)/max(tsLz,1.);I*=mix(j==1?(form>1.5&&form<2.5?.5:.8):j==2?.35:.3,1.,gk);}   // (8 Dec) a giant in the far slot keeps its own line and light   // (5 Dec) the far constellation and the colossal lattice: hairlines, dimmer
    float isH=j==3&&form>.5?1.:0.,isI=j==4&&form>.5&&form<2.5?1.:0.;vec3 a0=tsAcc;tsCvOn=isH;
#ifdef PHONE
    if(j==1){tsN2=-1.;tsO2=vec2(0.);tsRk=0.;}
#endif
    tsDraw(ty,an,C,S,lw,I*(j==2?1.:exFade),T,vr>.5,sp);
    if(isH>.5){tsHeroC=tsAcc-a0;tsAcc=a0;}
    if(isI>.5){tsInC=tsAcc-a0;tsAcc=a0;}
    tsCvOn=0.;
  }
  float hud=1.-.75*smoothstep(0.,.5,tsEx);
  // the hero over everything: whatever lies under its lines (background, inner shell, companions) is hidden there
  vec3 col=(tsBg(p,form,.62*uP3.x*tsZs,.42*tsTw,hud)+tsAcc*1.25*(.25+.75*tsClr)+tsInC*1.25)*(1.-.97*tsCov)+tsHeroC*1.4;   // (5 Dec) the hero brighter, its inner shell kept clear of the clearing
  // keep overlaps of different hues from washing toward white: a gentle saturation lift
  {float mC=max(col.r,max(col.g,col.b));col*=mC>1.25?(1.25+.4*(1.-exp(-(mC-1.25)/.4)))/mC:1.;}
#if HD>=1
  fragColor=vec4(max(mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,1.4+.02*float(HD)),0.),0.);   // (10 Dec) 1.4 (was 1.2): more colour
#else
  fragColor=vec4(max(mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,1.4),0.),0.);
#endif
}
`;
