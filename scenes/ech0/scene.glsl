/* ECH0 (Claude; rebuilt 10 Dec 2026): three little flower figures dance in front of a great rose-window flower, and
   their silhouette echoes outward, one echo per beat, as thick enamel bands with black between: the scene's name.
   Units: the flower's radius is 1; at the home framing it is about a fifth of the frame height.
   LIVE: the flower (petal layers that open and close, rings that counter-rotate, a kick pulse running out of the
   heart) and, in front of it, the three dancers (flower heads on stems, leaf arms, little feet).
   ECHOES: echo n is the silhouette of flower + dancers (in the dancers' pose of its beat) scaled by exp(sc * age),
   turned, folded, bloomed or swung by the current BEHAVIOUR. A pixel tests the few echoes whose scale band can reach
   it (from the log of its radius); the newest one it hits is dressed as enamel (two tones, bevel, keylines, an
   ornament row by the kind of its beat, hat glitter).
   uP1..uP5 = echo buffer: slot n mod 20 stores beat kind, hats, loudness, hop, hue, behaviour and direction
   uM1 = (travel, flower ring phase, echo turn), (open|lean, hop|arms, flutter|highs), (kick punch|bass, mids|pulse, pulse pos)
   uM2 = (enamel hue offset, left lean, middle lean), (right lean, routine, growth), (mirror|canon, dancer hue, head twirl) */
const R_ECH0 = `
float eT,eR1,eER,eOpen,eA,eH,eAR,eFL,eHI,eKP,eBR,eWA,eWP,eSc,eMw,eCw,eDh,eSpin;
vec2 e0Pk(float v){return vec2(floor(v/4096.),mod(v,4096.))/4095.;}
vec3 e0Hue(float h){vec3 c=clamp(abs(fract(h+vec3(0.,2.,1.)/3.)*6.-3.)-1.,0.,1.);return c;}
// the echo buffer: slot k mod 20 of uP1..uP5, picked with masks (no run-time array index)
float e0Ring(float k){
  float s=mod(k,20.);
#ifdef PHONE
  // Select one quartet first. Only four comparisons remain for its lane.
  vec4 v=mix(uP1,uP2,step(4.,s));
  v=mix(v,uP3,step(8.,s)); v=mix(v,uP4,step(12.,s)); v=mix(v,uP5,step(16.,s));
  return dot(v,step(abs(vec4(0.,1.,2.,3.)-mod(s,4.)),vec4(.5)));
#else
  return dot(uP1,step(abs(vec4(0.,1.,2.,3.)-s),vec4(.5)))+dot(uP2,step(abs(vec4(4.,5.,6.,7.)-s),vec4(.5)))
    +dot(uP3,step(abs(vec4(8.,9.,10.,11.)-s),vec4(.5)))+dot(uP4,step(abs(vec4(12.,13.,14.,15.)-s),vec4(.5)))
    +dot(uP5,step(abs(vec4(16.,17.,18.,19.)-s),vec4(.5)));
#endif
}
// ink keyline then fill: inside d < kl is ink, inside d < 0 the fill
void e0Put(inout vec3 col,float d,vec3 f,float kl,float px){
  // Linear pixel coverage for both edges of the keyline, at every tier.
  vec2 cover=clamp(.5+(vec2(kl,0.)-d)*(.66/px),0.,1.);
  col=col*(1.-cover.x)+f*cover.y;
}
// the lean of dancer i (-1, 0, 1) at dance phase ph: they hit it on the beat, back and forth. Unison; mirror (the outer
// pair opposite, the middle one bobs); canon (a third of a beat apart)
float e0Lean(float i,float ph){
  float s=cos(PI*(ph-eCw*(i+1.)/3.));
  s=s*(1.5-.5*s*s);
  return eA*s*mix(1.,i,eMw);
}
// the kick pulse at echo age k (it leaves the heart at -1 and runs out along the echoes)
float e0Wv(float k){float x=(k-eWP)/1.1;return eWA*exp(-x*x);}

#if HD>=1
// Shade the enamel across its curved face. The paired incisions follow the
// taper of each petal and disappear before the two edges merge in a pixel.
float e0Fine;
void e0Petal(inout vec3 c,vec2 uv,float d,float b,float px){
  float scale=b/px,depth=-d/b;
  float side=abs(uv.y);
  float line=side-.42*(1.-1.5*uv.x*uv.x);
  float fine=e0Fine*clamp((scale-8.)/13.,0.,1.);
  vec2 lines=clamp(.5+(.023-abs(line-vec2(0.,.061)))*(.5*scale),0.,1.);
  float carve=fine*clamp(min(side-.04,depth-.18)*7.,0.,1.);
  float face=.47+.53*smoothstep(0.,.48,depth)-.27*uv.y;
  c*=mix(1.,face,e0Fine)*(1.-.8*lines.x*carve);
  c=mix(c,vec3(1.),.21*lines.y*carve);
}
// The index either side of the angle wrap belongs to the same petal.
float e0Index(float k,float count){return k-count*step(.5*count,k);}
// Round off a midrib along its local axis at native resolution.
float e0Rib(vec2 p,float start,float end,float w,float px){
  float d=length(vec2(p.x-clamp(p.x,start,end),p.y));
  return clamp(.5+(w-d)*(.66/px),0.,1.);
}
// A small domed inset, with a dark seat and a reflection on its upper left.
vec3 e0Jewel(vec3 c,vec2 p,float px){
  float f=e0Fine*clamp((1./px-2.)*.25,0.,1.);
  vec2 s=p-vec2(-.29,.36);
  float tone=clamp(1.28+.34*p.y-dot(p,p),.18,1.25);
  c*=mix(1.,tone,f);
  return mix(c,vec3(1.),.68*f*clamp(1.38-dot(s,s)*18.,0.,1.));
}
#endif

// ---------------- the great flower (behind the dancers)
void e0Flower(inout vec3 col,vec2 q,float px,float kl){
  q/=1.+.06*eKP;
  float r=length(q),th=atan(q.y,q.x+1e-7);
  float hb=eDh+.55;
  float wave=(r-(eWP+1.)*1.1)/.1,pulse=eWA*exp(-wave*wave);
  float lit=1.+.88*pulse+.25*eBR;
  // the window: deep jewel ground, engraved spokes
  vec3 g=e0Hue(hb+.5)*.07;
#if HD>=1
  g*=1.+1.2*smoothstep(.75,.95,abs(fract(th*48./TAU)*2.-1.))*smoothstep(5.,10.,r*TAU/48./px);
#endif
  e0Put(col,r-1.03,g,kl,px);
  // outer petals: twelve, turning slowly one way; they open with the mids
  float op=eOpen;
  float sa=TAU/12.,a1=th+eR1*.22,k1=floor(a1/sa+.5),t1=a1-k1*sa;
  vec2 p1=vec2(r*cos(t1),r*sin(t1));
#if HD>=1
  k1=e0Index(k1,12.);
#endif
  float o1=op+.3*max(0.,sin(k1*TAU/6.-uBarPh*TAU));   // a wave of opening runs round the ring once a bar
  float A1=.27*(.78+.32*o1),B1=.13*(.6+.6*o1);
  float d1=(length((p1-vec2(.72,0.))/vec2(A1,B1))-1.)*B1;
  vec3 c1=e0Hue(hb+.04*sin(k1))*mix(.4,1.12,smoothstep(.5,.95,p1.x))*lit;
  c1=mix(c1,mix(e0Hue(hb+.06),vec3(1.),.35)*1.35*lit,smoothstep(.012+px,.012-px,abs(d1+.024))*.85);   // the enamel lip
#if HD>=1
  c1=mix(c1,e0Hue(hb+.5)*1.3*lit,e0Rib(p1,.52,.9,.007,px));
  vec4 enamel=vec4((p1-vec2(.72,0.))/vec2(A1,B1),d1,B1);
#else
  c1=mix(c1,e0Hue(hb+.5)*1.3*lit,smoothstep(.007+px,.007-px,abs(p1.y))*step(.52,p1.x)*step(p1.x,.9));
#endif
  e0Put(col,d1,c1,kl,px);
  // second layer: twelve between them, the other way
  float a2=th-eR1*.3,k2=floor(a2/sa)+.5,t2=a2-k2*sa;
  vec2 p2=vec2(r*cos(t2),r*sin(t2));
  float A2=.2*(.8+.3*op),B2=.105*(.6+.55*op);
  float d2=(length((p2-vec2(.56,0.))/vec2(A2,B2))-1.)*B2;
  vec3 c2=e0Hue(hb+.33)*mix(.45,1.15,smoothstep(.38,.74,p2.x))*lit;
  c2=mix(c2,mix(e0Hue(hb+.33),vec3(1.),.4)*1.3*lit,smoothstep(.01+px,.01-px,abs(d2+.018))*.8);
#if HD>=1
  enamel=mix(enamel,vec4((p2-vec2(.56,0.))/vec2(A2,B2),d2,B2),step(d2,kl+px));
#endif
  e0Put(col,d2,c2,kl,px);
  // inner petals: eight, turning faster
  float sb=TAU/8.,a3=th+eR1*.5,k3=floor(a3/sb+.5),t3=a3-k3*sb;
  vec2 p3=vec2(r*cos(t3),r*sin(t3));
  float A3=.16*(.8+.3*op),B3=.1*(.65+.5*op);
  float d3=(length((p3-vec2(.41,0.))/vec2(A3,B3))-1.)*B3;
  vec3 c3=e0Hue(hb+.62)*mix(.5,1.2,smoothstep(.27,.55,p3.x))*lit;
#if HD>=1
  c3=mix(c3,vec3(1.,.95,.85)*1.3*lit,e0Rib(p3,.32,.53,.005,px));
  enamel=mix(enamel,vec4((p3-vec2(.41,0.))/vec2(A3,B3),d3,B3),step(d3,kl+px));
#else
  c3=mix(c3,vec3(1.,.95,.85)*1.3*lit,smoothstep(.005+px,.005-px,abs(p3.y))*step(.32,p3.x)*step(p3.x,.53));
#endif
  e0Put(col,d3,c3,kl,px);
#if HD>=1
  // Only the front petal can show its engraving. Shade all three ranks here.
  if(enamel.z<px)e0Petal(col,enamel.xy,enamel.z,enamel.w,px);
#endif
  // a toothed ring counter-rotating round the heart
  float tz=1.-abs(fract((th-eR1*1.3)*16./TAU)*2.-1.);
  float d4=max(abs(r-.235)-.03-.035*tz,-(r-.19));
  vec3 ring=e0Hue(hb+.18)*(.8+.4*tz)*lit;
#if HD>=1
  // A recessed facet on each of the sixteen teeth.
  float inset=abs(r-.239)+.035*(1.-tz);
  float edge=clamp(.5+(.003-abs(inset-.026))*(.66/px),0.,1.);
  float metal=e0Fine*clamp((.04/px-3.)/7.,0.,1.);
  ring*=mix(1.,clamp(.38-26.*d4,.38,1.)*(1.-.8*edge),metal);
  ring=mix(ring,vec3(1.),.34*metal*clamp(1.8-100.*inset,0.,1.));
#endif
  e0Put(col,d4,ring,kl,px);
  // the heart: an eight-point star with a jewel
  float st=pow(abs(cos(4.*(th-eR1*.8))),5.);
  float d5=r-.17*(.62+.38*st);
  vec3 c5=e0Hue(hb+.85)*mix(1.25,.55,r/.17)*(1.+.8*pulse+.3*eKP);
  vec3 jewel=mix(e0Hue(hb+.42),vec3(1.),.35)*(1.3+.6*eKP);
#if HD>=1
  c5*=mix(1.,(.48+.52*st)*(.42+.75*smoothstep(0.,.021,-d5)),e0Fine);
  jewel=e0Jewel(jewel,q/.055,px/.055);
#endif
  e0Put(col,d5,c5,kl,px);
  e0Put(col,r-.055,jewel,kl*.7,px);
  // the bead rim: forty beads turning, lit by the highs, a twinkle on the hats
  float nb=40.,ab=(th-eR1*.6)*nb/TAU,cb=fract(ab)-.5;
  float d6=length(vec2(cb*TAU*.98/nb,r-.98))-.026;
  // Five-bead groups pass the glint around the rim without random flicker.
  float tw=(.5+.5*cos(floor(ab)*(TAU/5.)-eR1*7.))*uHat;
  vec3 bead=e0Hue(hb+.25)*(.75+.9*eHI+1.2*tw)*lit;
#if HD>=1
  bead=e0Jewel(bead,vec2(cb*TAU*.98/nb,r-.98)/.026,px/.026);
#endif
  e0Put(col,d6,bead,kl*.8,px);
}

// ---------------- the dancer nearest to q (they never reach into each other's lane)
#define E0DX 1.2
#define E0YF -2.3
#define E0HH 1.32
#define E0HR .48
#define E0C vec2(0.,-.7)
void e0Dancer(inout vec3 col,vec2 q,float px,float kl){
  float l0=e0Lean(-1.,eT),l1=e0Lean(0.,eT),l2=e0Lean(1.,eT);
  float x0=-E0DX+l0*.2,x1=l1*.2,x2=E0DX+l2*.2;
  float sel=step((x0+x1)*.5,q.x)+step((x1+x2)*.5,q.x);
  float i=sel-1.,m1=step(.5,sel),m2=step(1.5,sel);
  float L=mix(mix(l0,l1,m1),l2,m2);
  float xi=i*E0DX;
  float ph=eT-eCw*(i+1.)/3.;
  float sw=cos(PI*ph);
  float bob=.1*eMw*(1.-abs(i))*sw*sw;
  float hop=eH*.3;
  vec2 fb=vec2(xi,E0YF+hop);
  vec2 hc=vec2(xi+L*.28,fb.y+E0HH-.08*eKP-.06*abs(L)-bob);
  float hr=E0HR*(1.+.06*eBR);
  float hd=eDh+sel*.37;
  // Neither the stem nor the upraised arms can reach above this line.
  if(q.y<fb.y+1.22+kl+px){
    // feet: two little shoes stepping in turn (both tucked on a hop)
    float sf=q.x<xi?-1.:1.;
    float lift=.1*max(0.,sin(PI*ph)*sf)+.04*eH;
    vec2 fc=vec2(xi+sf*.16,fb.y-.04+lift);
    vec2 fv=(q-fc)/vec2(.16,.08);
    float dF=(length(fv)-1.)*.08;
    vec3 cf=e0Hue(hd+.5)*mix(.3,.9,smoothstep(-.6,.6,fv.y));
    cf=mix(cf,e0Hue(hd+.5)*1.5,smoothstep(.1,.0,abs(length(fv-vec2(sf*.25,.25))-.35))*.6);
    e0Put(col,dF,cf,kl,px);
    // the stem, bending with the lean, ringed with nodes
    float y0=fb.y,y1=hc.y-.12;
    float tt=clamp((q.y-y0)/(y1-y0),0.,1.);
    float xs=xi+L*.28*tt*tt,sl=2.*L*.28*tt/(y1-y0);
    float ws=.09-.02*tt;
    float ac=(q.x-xs)/sqrt(1.+sl*sl);
    float dS=max(abs(ac)-ws,max(y0-q.y,q.y-y1));
    vec3 cs=e0Hue(.31+.04*i)*mix(1.15,.4,smoothstep(-ws,ws,ac));
    cs=mix(cs,e0Hue(.2)*1.4,smoothstep(.012+px,.012-px,abs(ac+ws*.45))*.7);
    cs*=1.-.6*smoothstep(.012+px,.012-px,abs(fract(tt*3.+.5)-.5)*(y1-y0)/3.);
    e0Put(col,dS,cs,kl,px);
    // a leaf arm on each side: they swing with the dance, fly up on the snare, flutter on the hats
    float ya=y0+.4*(y1-y0),xa=xi+L*.28*.16;
    float sa=q.x<xa?-1.:1.;
    float al=.38+1.05*eAR+.34*sin(PI*ph)*sa+.12*eFL*sin(uTime*16.+sel*2.+sa);
    vec2 dl=vec2(sa*cos(al),sin(al)),v=q-vec2(xa,ya);
    float lu=dot(v,dl),lw=dot(v,vec2(-dl.y,dl.x))*sa;
    float ln=.5*(1.+.1*eAR),lx=clamp(lu/ln,0.,1.);
    float hw=.14*pow(max(0.,sin(PI*lx)),.75);
    float dL=max(abs(lw)-hw,max(-lu,lu-ln));
    vec3 cl=e0Hue(.27+.05*sa)*mix(1.2,.45,smoothstep(-.08,.1,lw));
    cl=mix(cl,e0Hue(.18)*1.5,smoothstep(.009+px,.009-px,abs(lw))*step(.04,lu)*step(lu,ln*.88));
    cl*=1.-.45*smoothstep(.006+px,.006-px,abs(fract(lu*9.-abs(lw)*6.)-.5)*.11)*step(.02,abs(lw))*smoothstep(.009,.004,px);
    e0Put(col,dL,cl,kl,px);
  }
  // the head: a flower that tilts with the lean and twirls on the snare
  float n=mix(mix(6.,8.,m1),7.,m2);
  vec2 hq=rot(-L*.45+eSpin*(.7+.3*i))*(q-hc);
  float r=length(hq);
  if(r>hr*1.3+2.*(kl+px))return;   // outside the longest fluttering petal, including its keyline
  float th=atan(hq.y,hq.x+1e-7),sa2=TAU/n;
  float kk=floor(th/sa2+.5),tl=th-kk*sa2;
#if HD>=1
  kk=e0Index(kk,n);
#endif
  float fl=1.+.105*eFL*sin(kk*2.4+uTime*15.+sel*1.7);
  vec2 pp=vec2(r*cos(tl),r*sin(tl));
  float pa=.44*hr*fl,pb=.27*hr;
  vec2 pe=(pp-vec2(.58*hr*fl,0.))/vec2(pa,pb);
  float dP=(length(pe)-1.)*pb;
  vec3 cp=e0Hue(hd+.03*sin(kk*1.7))*mix(.4,1.2,smoothstep(.2*hr,.95*hr,pp.x));
  cp=mix(cp,mix(e0Hue(hd+.06),vec3(1.),.35)*1.4,smoothstep(.016+px,.016-px,abs(dP+.03))*.85);   // the enamel lip
#if HD>=1
  cp=mix(cp,e0Hue(hd+.5)*1.2,e0Rib(pp,.3*hr,.88*hr*fl,.012,px));
#else
  cp=mix(cp,e0Hue(hd+.5)*1.2,smoothstep(.012+px,.012-px,abs(pp.y))*step(.3*hr,pp.x)*step(pp.x,.9*hr*fl));
#endif
  cp*=1.-.4*smoothstep(.006+px,.006-px,abs(fract((pp.x-abs(pp.y)*1.7)/hr*7.)-.5)*hr/7.)*step(.025,abs(pp.y))*step(dP,-.05)*smoothstep(.01,.004,px);
#if HD>=1
  // Keep the existing herringbone veins under the raised rim.
  cp*=mix(1.,.48+.52*smoothstep(0.,.055,-dP)-.22*pe.y,e0Fine);
#endif
  e0Put(col,dP,cp,kl,px);
  float k2=floor(th/sa2)+.5,t2=th-k2*sa2;
  vec2 p2=vec2(r*cos(t2),r*sin(t2));
  float qa=.27*hr,qb=.16*hr;
  float dQ=(length((p2-vec2(.4*hr,0.))/vec2(qa,qb))-1.)*qb;
  vec3 cq=e0Hue(hd+.5)*mix(.5,1.25,smoothstep(.15*hr,.62*hr,p2.x));
  cq=mix(cq,mix(e0Hue(hd+.5),vec3(1.),.4)*1.3,smoothstep(.012+px,.012-px,abs(dQ+.022))*.8);
#if HD>=1
  e0Petal(cq,(p2-vec2(.4*hr,0.))/vec2(qa,qb),dQ,qb,px);
#endif
  e0Put(col,dQ,cq,kl,px);
  // the seed disc: two families of spirals cross into a lattice of seeds (fades to its tone when small)
  float lr=log(max(r,1e-3)/hr);
  float sd=cos(13.*th+24.*lr)*cos(21.*th-24.*lr);
  float sv=smoothstep(4.,9.,r*TAU/21./max(px,1e-5));
  vec3 cd=e0Hue(hd+.14)*mix(.95,mix(.3,1.35,smoothstep(-.1,.4,sd)),sv)*(1.+.3*eKP);
#if HD>=1
  // A dark seat around the lattice and a light-catching tip on each seed.
  float seat=smoothstep(.15,.26,r/hr);
  cd*=mix(1.,(1.-.65*seat)*(1.-.36*sv*(1.-abs(sd))),e0Fine);
  cd=mix(cd,vec3(1.),.28*e0Fine*sv*smoothstep(.78,.99,sd));
#endif
  e0Put(col,r-.26*hr,cd,kl,px);
}

#ifndef PHONE
// One stamp for the tiny dancers travelling in the inlay and the four
// flowers rooted in the corners. Local +y points along the stem.
void e0Sprout(inout vec3 col,vec2 p,float px,float id,float hue,float corner,float dance){
  float side=step(1.5,id),odd=mod(id,2.);
  float tilt=.2*dance;
  vec2 h=p-vec2(tilt,.3+.49*corner+.11*eH-.055*eKP);
  float arm=abs(h.x-tilt*min(h.y*.5,0.));
  float leaf=abs(h.y+1.31-arm*(.49+.34*eAR)) + 1.26*(arm-.34)*(arm-.34)-.14;
  float stem=max(arm-.073,max(h.y,-1.73-2.*corner-h.y));
  float shoes=length(vec2(arm-.16,(h.y+1.69-.10*sign(h.x)*dance)*1.6))-.163+corner;
  vec3 fill=e0Hue(hue);
  e0Put(col,min(min(leaf,stem),shoes),mix(vec3(.16,.85,.031),fill.gbr,step(shoes,0.)),.084,px);
  // Round bells, pinks with notched tips, a star and a sunburst.
  float r=length(h);
  float a=atan(h.y,h.x+1e-7)+.25*dance+.1*eSpin;
  float lobe=.5+.5*cos(a*(5.+id+side*(2.+odd)));
  float tip=.59+.42*lobe*(1.+(1.-1.6*side)*(1.-lobe))-.09*odd*pow(lobe,5.);
  float d=r-tip;
  vec3 pet=fill*(.68+.5*lobe+.18*h.y);
  pet=mix(pet,vec3(1.),.35*clamp(1.8-21.*abs(d+.09),0.,1.));
  float crown=r-.56+.16*lobe;
  pet*=clamp(12.*crown,0.,1.);
  pet=mix(pet,(1.-fill)*(1.2-.57*lobe),clamp(-19.*crown,0.,1.));
  h.y*=1.-2.*side*corner;  // keep the smiles upright on both upper diagonals
  float eyes=length(vec2(abs(h.x)-.105,(h.y-.045)*(.66+.22*eH)))-.038;
  float grin=max(abs(h.y+.14-3.4*h.x*h.x)-.026,abs(h.x)-.108);
  vec3 face=vec3(1.12,.73+h.y,.026)*clamp(.5+min(eyes,grin)/px,0.,1.);
  pet=pet*clamp(22.*(r-.29),0.,1.)+face*clamp(22.*(.267-r),0.,1.);
  e0Put(col,d,pet,.11,px*1.35);
}
#endif

void realm(){
  eT=uM1[0][0];eR1=uM1[0][1];eER=uM1[0][2];
  vec2 u;
  u=e0Pk(uM1[1][0]);eOpen=u.x;eA=u.y*1.5;
  u=e0Pk(uM1[1][1]);eH=u.x;eAR=u.y;
  u=e0Pk(uM1[1][2]);eFL=u.x;eHI=u.y*1.5;
  u=e0Pk(uM1[2][0]);eKP=u.x;eBR=u.y*1.5;
  u=e0Pk(uM1[2][1]);eWA=u.y*1.2;
  eWP=uM1[2][2];
  eSc=max(uM2[1][2],.12)*(1.-.042*eBR);   // the bass breathes the whole field
  u=e0Pk(uM2[2][0]);eMw=u.x;eCw=u.y;
  eDh=uM2[2][1];eSpin=uM2[2][2];

  // The wheel bottoms out at .15. Blend in another 56% of the world
  // below home, including the pixel footprint. At the far stop only
  // ~18 of our twenty stored beats are needed even at 16:9.
  float U=.37*mix(.64,1.,smoothstep(.15,.55,uZoom));
#ifdef PHONE
  // On a tall screen fit all three heads at home. Release to the same
  // macro view on a pinch in. Keep the far corners inside the history.
  U*=mix(clamp(1.1*uRes.x/uRes.y,.5,1.),1.,smoothstep(.55,1.35,uZoom));
#endif
  // the camera looks at the middle of the group; close up it drifts slowly between the flower's heart and the dancers
  float cz=smoothstep(.9,2.4,uZoom);
  vec2 q=scr()/(uZoom*U)+mix(E0C,vec2(.55*(uVar.y-.5),mix(-.2,-1.05,uVar.x)),cz);
  float px=1./(uRes.y*uZoom*U);
#if HD>=1
  e0Fine=smoothstep(.4,2.35,uDetail);
#endif
  float kl=clamp(1.8*px,.022,.048);   // keep a sliver of colour inside distant petals
  float rq=length(q);
  vec3 col=vec3(.006);

  // ---------------- the echoes: test the few whose scale band can reach this pixel; the newest one hit is in front
#ifndef PHONE
  float chorus=uM2[1].y;
  vec2 pos=vec2(0.);
  float size=0.,kind=0.,hue=0.,corner=0.,dance=0.;
#endif
  float hit=0.,hT=0.,hK=0.,hN=0.,hD=0.,hA=0.,hR=0.,hW=.08,hW0=.08;
  vec2 qc=(q-E0C)*(1.-.024*eKP);
  float rc=length(qc);
  // The rose window is opaque. Elsewhere walk the same candidates front to
  // back and stop at the first hit, including its black border.
  if(rc>.95&&rq>1.03-px){
    float Lq=log(rc);
    // Start just outside the greatest possible silhouette instead of
    // walking empty candidates. Rotation and radius are shared by all.
#ifdef PHONE
    // The outer skirt reaches 2.12. Allow for a 0.275 relative stroke
    // and the largest petal stretch. log(2.12 / .725 / .84) < 1.25.
    float front=min(floor(eT),floor(eT-(Lq-1.25)/eSc));
#else
    float front=min(floor(eT),floor(eT-(Lq-1.35)/eSc));
#endif
    float phase=atan(qc.y,qc.x)+PI*.5+eER;
    for(int j=0;j<9;j++){
      float n=front-float(j),kc=eT-n;
      float lr=Lq-eSc*kc;
      if(lr<=-.45)break;
      float D=e0Ring(n);
      // this echo's behaviour: twist, fold (count), petal bloom (count), swing
      float b=mod(floor(D/262144.),8.);
      vec4 mb=step(abs(b-vec4(1.,2.,3.,4.)),vec4(.5));float m5=step(abs(b-5.),.5);
      float fo=mb.y+m5;
      float hop=mod(floor(D/256.),16.)/15.,ty=mod(D,4.),dr=1.-2.*floor(D/2097152.);
      float tw=dot(mb,vec4(.3,.06,.1,0.))*dr-.16*m5*dr,fn=6.-3.*m5,pe=.16*mb.z+.07*m5,pn=8.-mb.z+m5,sn=mb.w;
      float parity=1.-2.*mod(n,2.);
      float pr=exp(lr),pa=phase+tw*kc;
      if(sn>.5){
        vec2 swing=pr*vec2(sin(pa),-cos(pa))-min(kc,1.)*vec2(.5*uM2[0].z*parity,.14*sin(mod(n,1200.)*1.7));
        pr=length(swing);
        pa=atan(swing.y,swing.x)+PI*.5;
      }
      float sec=TAU/fn;
      pa=mix(pa,abs(mod(pa+sec*.5,sec)-sec*.5),fo);   // the echo folds into a mandala (whole echoes only: no seam)
      pr*=1.+pe*min(kc,2.)*.5*cos(pn*pa+kc*.8);
      vec2 ql=pr*vec2(sin(pa),-cos(pa))+E0C;
      // the silhouette of this echo: the scalloped flower, a skirt under the dancers, the nearest dancer's head and
      // body in the pose of its beat, all melted together
      // cos(12a) by doubling cos(6a). Only the middle and the near
      // outside dancer can contribute. Evaluate both capsules together.
      float rr=dot(ql,ql),c2=2.*ql.x*ql.x/max(rr,1e-8)-1.;
      float c6=c2*(4.*c2*c2-3.);
      float dF=sqrt(rr)-(.955+.09*c6*c6);
      float right=step(0.,ql.x);
      vec2 lean=parity*vec2(uM2[0].z,mix(uM2[0].y,uM2[1].x,right));
      vec2 ax=ql.x-vec2(0.,E0DX*(2.*right-1.)),ay=vec2(ql.y-E0YF-hop*.3);
      vec2 bx=.28*lean,by=E0HH-.06*abs(lean);
      vec2 proj=clamp((ax*bx+ay*by)/(bx*bx+by*by),0.,1.);
      vec2 dx=ax-proj*bx,dy=ay-proj*by,body=dx*dx+dy*dy;
      float dB=sqrt(min(body.x,body.y))-.2;
      vec2 hx=ax-bx,hy=ay-by;
#ifdef PHONE
      // Same six, eight and seven lobes, without two inverse angles per
      // candidate. cos(7a) = 2 cos(4a) cos(3a) - cos(a).
      vec2 rrH=hx*hx+hy*hy;
      vec2 ch=hx*inversesqrt(max(rrH,vec2(1e-8))),ch2=2.*ch*ch-1.;
      vec2 ch4=2.*ch2*ch2-1.;
      float ch3=ch.y*(2.*ch2.y-1.);
      vec2 scallop=vec2(2.*ch4.x*ch4.x-1.,mix(2.*ch3*ch3-1.,2.*ch4.y*ch3-ch.y,right));
      vec2 head=sqrt(rrH)-E0HR*(1.1+.14*scallop);
#else
      vec2 head=sqrt(hx*hx+hy*hy)-E0HR*(1.1+.14*cos(vec2(8.,6.+right)*atan(hy,hx+1e-7)));
#endif
      float dH=min(head.x,head.y);
      vec2 kq=ql-vec2(clamp(ql.x,-1.15,1.15),-1.95);
      float dK=length(kq)-.42;
      float dd=min(min(dH,dB),dK);
      float hm=clamp(.5+.5*(dd-dF)/.35,0.,1.);
      float dS=mix(dd,dF,hm)-.35*hm*(1.-hm);
      float rel=dS/max(pr,.6);
      float wb0=.085+.016*step(1.5,ty)*step(ty,2.5);
      float wb=wb0*(1.+.18*e0Wv(kc)+.19*eBR)*(.18+.82*smoothstep(0.,.44,kc));
      float t=(rel-.095)/wb;
      float on=step(abs(t),1.2)*(1.-fo*step(pr,1.1));   // a folded echo shows only its outer ring
      if(on>.5){
        hit=1.;hT=t;hK=kc;hN=n;hD=D;hA=pa;hR=pr;hW=wb;hW0=wb0;
        break;
      }
    }
  }
  // ---------------- dress the front echo as enamel: keylines, a light lip, two tones, an inlaid ornament row
  if(hit>.5){
    float D=hD;
    float ty=mod(D,4.),ht=mod(floor(D/4.),4.)/3.,ld=mod(floor(D/16.),16.)/15.,hu=floor(D/4096.)/63.+uM2[0][0];
    float t=hT,pt=px/(max(rc,.5)*hW);
    float wv=e0Wv(hK);
    vec3 c1=e0Hue(hu),c2=1.-c1;
    float lit=(.9+.25*ld)*(1.+.62*wv);
    vec3 bc=c1*mix(1.15,.46,smoothstep(-.8,.9,t))*lit;
    // The light runs along the inlay. Only the inlay flexes, never the silhouette.
    float gleam=cos(12.*hA-7.*eR1+2.*mod(hN,1200.));
    float spk=min(uHat,.65)*(.5+.5*gleam)*(.65+.35*ht);
    bc*=1.+.85*spk*(1.-smoothstep(-.6,.4,t));
    bc=mix(bc,mix(c1,vec3(1.),.5)*(1.2+.5*eHI)*lit,smoothstep(.06+pt,.06-pt,abs(t+.84)));   // the light lip
    bc=mix(bc,vec3(.004),smoothstep(.05+pt,.05-pt,abs(t-.78)));                              // a dark pinstripe
    // the ornament row: beads (kick), teeth (snare), scallops (bass), a cord (no drums)
    // Hats on alternate beats stretch the snare stitching. Spacing stays fixed at birth.
    float tooth=1.6+.54*ht*mod(hN,2.);
    float Wt=mix(mix(mix(1.5,tooth,step(.5,ty)),1.25,step(1.5,ty)),3.-.52*ht,step(2.5,ty));
    float N=floor(TAU/(Wt*hW0)+.5);
    float W=TAU/(N*hW),uu=hA*N/TAU,cu=fract(uu)-.5,x=cu*W;
    float v=t+.02+.16*eFL*gleam;
    float oB=min(length(vec2(x,v))-.34,abs(v)-.07);                          // beads on a string
    float oT=(abs(v-.42*(abs(cu)*4.-1.))-.15)*.8;                            // a zigzag
    float oS=max(abs(length(vec2(x,v+.38))-.56)-.11,-(v+.38));               // a lace of scallops
    float oC=abs(abs(v)-.34*abs(sin(uu*TAU)))-.12;                           // a twisted cord
    float dO=mix(mix(mix(oB,oT,step(.5,ty)),oS,step(1.5,ty)),oC,step(2.5,ty));
#ifndef PHONE
    // Marquise links on one in four echoes, each set into the
    // same dark seat as the original cord. Choice travels with the echo.
    float link=abs(abs(v)+2.1*cu*cu-.44)-.077;
    float gem=abs(v)+abs(cu)*1.62-.19;
    float motif=mod(floor(D/262144.)+hN,4.);
    dO=mix(dO,min(link,gem),step(2.5,motif));
#endif
    float cpx=max(rc,.5)*TAU/N/px;
    float fo=smoothstep(4.,10.,cpx);
    vec3 oc=c2*mix(1.3,.6,smoothstep(-.4,.5,t))*(1.+1.35*spk)*lit;
    vec3 bo=bc;
    e0Put(bo,dO,oc,.12,pt);
    bo=mix(bo,mix(c2,vec3(1.),.6)*1.4*lit,smoothstep(.05+pt,.05-pt,abs(dO+.12))*.7*step(dO,0.));   // a bright rim in the inlay
    bc=mix(bc,bo,fo);
#if HD>=1
    // engraving in the dark side of the body, close up
    float eg=smoothstep(.07+pt,.07-pt,abs(fract(uu*4.+t*1.5)-.5)*.6)*smoothstep(.45,.6,t)*step(t,.72);
    bc*=1.-.5*eg*smoothstep(14.,30.,cpx);
    // Bevel the existing inlay and cut a second, finer line along its seat.
    float fine=e0Fine*smoothstep(16.,40.,cpx);
    float seat=clamp(.5+(.018-abs(dO-.204))*(.66/pt),0.,1.);
    float edge=smoothstep(-.095,.0,dO)*(1.-smoothstep(.105,.17,dO));
    bc*=1.-fine*(.64*seat+.56*edge+.42*smoothstep(.85,1.,abs(t)));
#endif
#ifndef PHONE
    // Seat the riders in the two broad scallops under the dancers and
    // two more on the rose. Use the echo radius for their height, so a
    // bend in the keyline cannot stretch a stem across half the ribbon.
    float angle=abs(mod(hA+PI,TAU)-PI),top=step(PI*.5,angle);
    float across=min(angle,PI-angle)-.32;
    vec2 seatPos=vec2(across,hR*.52-.52*mix(1.954,1.862,top));
    float width=hW*.65;
    float fade=clamp((1./pt-6.)*.12,0.,1.)*mod(hN+top,2.);
    if(abs(across)<1.5*width){
      size=fade;
      pos=seatPos/width;
      kind=mod(ty+top+2.*step(0.,sin(hA)),4.);
      hue=hu+.35+.065*kind;
      dance=sin(PI*(eT-.35*hK));
      bc*=1.-.91*fade*(1.-smoothstep(1.07,1.55,abs(pos.x)))*(1.-smoothstep(.73,.96,abs(t)));
    }
#endif
    float a=smoothstep(1.+pt,1.-pt,abs(t));
    col=mix(col,bc,a*smoothstep(0.,.24,hK));
  }
#ifndef PHONE
  // Root a different flower in each diagonal. Pairs trade the lead on
  // section changes, and retire as the camera comes in for a close-up.
  vec2 screen=scr(),edge=.5*uRes/uRes.y-abs(screen);
  float radius=mix(.050,.089,smoothstep(.15,.55,uZoom))*(1.-smoothstep(.68,1.,uZoom));
  float stampPx=px/(max(rc,.5)*hW*.65);
  if(max(edge.x,edge.y)<3.85*radius){
    float id=step(0.,screen.x)+2.*step(0.,screen.y);
    float lead=sin(.5*PI*(chorus+id));
    float beat=PI*(eT+id*.5+.32*lead);
    float scale=radius*(.97+.08*lead);
    vec2 st=.707107*vec2(edge.x-edge.y,edge.x+edge.y)/scale;
    st.y-=1.85+.27*lead+.16*cos(beat);
    if(abs(st.x)<1.5&&st.y<2.2){
      size=smoothstep(3.,9.,scale*uRes.y);
      pos=st;
      kind=id;
      hue=eDh+.245*id+.08*lead;
      corner=1.;
      dance=sin(beat);
      stampPx=1./(scale*uRes.y);
    }
  }
  if(size>0.){
    vec3 art=col;
    e0Sprout(art,pos,stampPx,kind,hue,corner,dance);
    col=mix(col,art,size);
  }
#endif
  // ---------------- the flower and the dancers
  if(rq<1.16)e0Flower(col,q,px,kl);
  if(q.y<-.34+.30*eH+px&&abs(q.x)<2.1+px&&q.y>-2.49-px)e0Dancer(col,q,px,kl);
  fragColor=vec4(col,0.);
}
`;
