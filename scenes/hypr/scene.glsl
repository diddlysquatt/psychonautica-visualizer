// HYPR: Escher "Circle Limit" style {p,q} tilings of the hyperbolic plane, set as jewels in a hyperbolic cathedral.
// Disk views: the screen is a giant macro tiling (eight families) with three nested levels;
// every macro tile holds a round jewel that is the next level down, and every macro vertex a rosette roundel, so
// zooming out reveals rose windows within rose windows. Jewels too small to hold their level become crisp faceted
// gems. The innermost jewels hold the micro tiling. Band and half-plane views map the screen straight into the micro
// tiling. One fold loop walks the macro levels and then the micro tiling (camera = an SU(1,1) Mobius map); the micro
// fold word is replayed through a perfect colouring so neighbours always differ.
// uP1/uP3 tiling A/B: x = p + 16q + 256 motif + 2048 model + 8192 PA + 131072 QA (macro tiling),
//   y = m + 16 x0 + 256 ord(R) + 4096 style, z/w = octal-packed H, R perms
// uP2/uP4 camera SU(1,1) (alpha, beta) for A/B
// uP5 = (wipe radius (screen; <0 none), B.R2, B.R4, snare colour flip + 1024 * deep-ground code)
// uM1 = [light angle, macro angle, B zoom (dive) | mid phase, internal zoom, spin phase | Wythoff point, flipR, kick ring]
// uM2 = [palette classes 0..5 (24-bit integers) | metal accent, A.R2, A.R4]
const R_HYPR = `
vec2 yC(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
vec2 yD(vec2 a,vec2 b){return vec2(a.x*b.x+a.y*b.y,a.y*b.x-a.x*b.y)/max(dot(b,b),1e-24);}
vec2 yJ(vec2 a){return vec2(a.x,-a.y);}
vec2 yN(vec2 a){return a/max(length(a),1e-24);}
float yAth(float x){x=min(x,.9999995);return .5*log((1.+x)/(1.-x));}
float yHd(vec2 a,vec2 b){return 2.*yAth(length(yD(a-b,vec2(1,0)-yC(yJ(b),a))));}
// signed hyperbolic distance from z to the geodesic on the circle (c,r) orthogonal to the unit circle (+ outside)
float yGeo(vec2 z,vec2 c,float r){vec2 d=z-c;return (dot(d,d)-r*r)/(r*max(1.-dot(z,z),1e-7));}
float yLn(float d,float w,float px){float lw=max(w,px*.7);return (w/lw)*clamp((lw-abs(d))/px+.5,0.,1.);}
float yPaleGround(vec3 ground){
  float hi=max(ground.r,max(ground.g,ground.b)),lo=min(ground.r,min(ground.g,ground.b));
  return smoothstep(.16,.30,lo)*(1.-smoothstep(.24,.5,(hi-lo)/max(hi,.01)));
}
vec3 yQ6,yQ7;
vec3 yPc(float h){h=floor(h+.5);return vec3(floor(h/65536.),mod(floor(h/256.),256.),mod(h,256.))/255.;}
// colour class c (0..7; classes 6, 7 are metallic tints of 0, 1), branch-free select
vec3 yK(float c,float m){c=mod(c,m);vec3 d=vec3(mod(c,6.));
  return mix(yPc(dot(uM2[0],step(abs(d-vec3(0,1,2)),vec3(.5)))+dot(uM2[1],step(abs(d-vec3(3,4,5)),vec3(.5)))),yQ6,.45*step(5.5,c));}
float yTh(float x){float e=exp(2.*clamp(x,-12.,12.));return (e-1.)/(e+1.);}
// onset pulse of band b (0 sub .. 7 air)
float yOn(int b){return dot(uO1,vec4(equal(ivec4(b),ivec4(0,1,2,3))))+dot(uO2,vec4(equal(ivec4(b),ivec4(4,5,6,7))));}
int yOct(int v,int i){return (v>>(3*i))&7;}
int yRk(int x,int k,int R1,int R2,int R4){x+=(yOct(R1,x)-x)*(k&1);x+=(yOct(R2,x)-x)*((k>>1)&1);return x+(yOct(R4,x)-x)*(k>>2);}
// tiling geometry (a = pi/p, cd, cr = centre and radius of edge 0's circle, mm = edge midpoint)
vec4 yGeom(float pp,float qq){float a=PI/pp,cb=cos(PI/qq),sa=sin(a);float den=sqrt(max(cb*cb-sa*sa,1e-6));return vec4(a,cb/den,sa/den,(cb-sa)/den);}
float ySv(vec4 G){float c=G.y*cos(G.x);return c-sqrt(max(c*c-1.,0.));}
vec3 yHue(vec3 c,float h){vec3 k=vec3(.57735);float co=cos(h),si=sin(h);return c*co+cross(k,c)*si+k*dot(k,c)*(1.-co);}

// v19: real stones. A convex polytope cut (table, n crown facets, n pavilion facets) ray traced per pixel: refraction in, total
// internal reflection, out through the crown into a dark studio of lamps. The lamps are the eight frequency bands; the body
// colour is Beer-Lambert absorption along the actual path. q = stone frame (girdle inradius 1), n = fold, rt = phase of the crown,
// tl = tilt of the stone toward the viewer, Dv = unit complex turning the world into this tile's frame.
int yZ;float yHt,yHr,yFl,yJl,ySpk;
float yLv(int b){return dot(uB1,vec4(equal(ivec4(b),ivec4(0,1,2,3))))+dot(uB2,vec4(equal(ivec4(b),ivec4(4,5,6,7))));}
vec3 yEnv(vec3 d,vec2 Dv){
  vec2 w=yC(d.xy,yJ(Dv));
  float rg=uM1[0].x*.0795775,a0=atan(w.y,w.x)/TAU+rg,z=d.z;
  // three rings of softboxes; between them the studio is black, so a facet is either dark or on fire
  float tr=z<.0?-1.:(z<.48?0.:(z<.82?1.:2.));
  float a=fract(a0+tr*.0625+1.)*8.,ka=floor(a),f=a-ka-.5;
  int ib=int(ka);
  float wf=smoothstep(.34,.2,abs(f)),wz=tr<.5?smoothstep(.08,.16,z)*smoothstep(.46,.4,z):(tr<1.5?smoothstep(.52,.58,z)*smoothstep(.8,.75,z):1.);
  float lamp=wf*wz*step(-.5,tr);
  float amb=.12+.08*smoothstep(-.3,.5,z);
  float key=smoothstep(.97,.99,dot(normalize(vec3(.42,.3,.86)),vec3(w,z)));
  float g=h21(floor(w*17.+z*7.));
  vec3 c=vec3(amb+key*1.5+(.6+1.15*yLv(ib)+3.4*yOn(ib))*lamp*(tr<1.5?1.:.55));
  c+=vec3(1,.95,.9)*(step(.91,g)*step(.1,z))*(yHt*4.+.6*yFl+.9*uB2.z*uB2.z+.9*uB2.w*uB2.w)*ySpk;
  return c;
}
int ySK;
// black opal: a polished dome; cells of play-of-colour turn with the light and the tile tilt
vec3 yOpal(vec2 q,vec3 tint,float pq,vec2 tl,vec2 Dv){
  float r2=min(dot(q,q),1.);vec3 N=normalize(vec3(q,1.1*sqrt(1.-r2)+.1));
  vec3 Rr=reflect(vec3(tl,-1.),N);
  vec2 cp=q*3.6+tint.rg*17.+tint.b*5.,g=floor(cp),f=cp-g;float bd=1e3,sh=0.,hu=0.;
  for(int j=yZ-1;j<=yZ+1;j++)for(int i=yZ-1;i<=yZ+1;i++){
    vec2 o=vec2(float(i),float(j)),h=vec2(h21(g+o),h21(g+o+37.)),d=o+h-f;float e=dot(d,d);
    if(e<bd){bd=e;sh=h.x;hu=h.y;}
  }
  float ty=sh*6.283+Rr.x*3.+Rr.y*2.,lk=.5+.5*sin(ty+uTime*.25);
  vec3 play=max((.5+.5*cos(TAU*(hu*2.+Rr.xxy*1.1+vec3(0,.33,.67))))*1.5-.5,0.)*smoothstep(.55,.95,lk)*(1.+2.2*yOn(int(sh*7.99))+1.2*yLv(int(sh*7.99)));
  vec3 base_=tint*(.2*tint+.16)*(.6+.8*N.z*N.z)+play*(.45+.75*max(tint,vec3(.25)));
  return base_+yEnv(Rr,Dv)*(.04+.5*pow(1.-N.z,3.))+vec3(1)*smoothstep(.992,.999,dot(Rr,normalize(vec3(.42,.3,.86))))*1.2;
}
#if HD>=5
#define Y_SPC 7
#define Y_SS 4
#define Y_NBH 14
#elif HD>=4
#define Y_SPC 5
#define Y_SS 3
#define Y_NBH 12
#elif HD>=3
#define Y_SPC 3
#define Y_SS 3
#define Y_NBH 10
#elif HD>=2
#define Y_SPC 3
#define Y_SS 2
#define Y_NBH 8
#elif HD>=1
#define Y_SPC 1
#define Y_SS 3
#define Y_NBH 6
#else
#define Y_SPC 1
#define Y_SS 1
#define Y_NBH 4
#endif
vec3 yTrace(vec2 q,float n,float rt,vec3 A,vec3 tint,float pq,vec2 tl,vec2 Dv,float eta){
  const float sb=.5646,cb=.8253,sp=.6517,cp=.7585,TT=.3;
  const float sb2=.32,cb2=.9474,dt2=.255,sp2=.74,cp2=.6726;
  float c1=cos(TAU/n),s1=sin(TAU/n),cs=cos(rt),ss=sin(rt),ch=cos(PI/n),sh=sin(PI/n);
#if HD>=2
  float ce=cos(.5*PI/n),se=sin(.5*PI/n);
#endif
  vec3 v=normalize(vec3(tl,-1.)),o=vec3(q,2.),c=vec3(0);
  float path=0.,F=0.;
#if HD>=2
  vec3 acc=vec3(0);float wt=1.;
#endif
  int NB=yZ+(pq>.16?2:(pq>.06?3:Y_NBH+1));
  bool ex=false;
  for(int b=yZ;b<NB;b++){
    float s=b==yZ?-1.:1.,best=-1e9,dn=v.z,t;vec3 nb=vec3(0,0,1);
    if(dn*s>1e-5){best=-s*(TT-o.z)/dn;}
    vec2 e=vec2(cs,ss);
    for(int k=yZ;k<yZ+int(n);k++){
      vec2 eh=vec2(e.x*ch-e.y*sh,e.y*ch+e.x*sh);
      vec3 nc=vec3(sb*e,cb),np=vec3(sp*eh,-cp),nc2=vec3(sb2*eh,cb2),np2=vec3(sp2*e,-cp2);
      dn=dot(nc,v);if(dn*s>1e-5){t=-s*(sb-dot(nc,o))/dn;if(t>best){best=t;nb=nc;}}
      dn=dot(np,v);if(dn*s>1e-5){t=-s*(sp-dot(np,o))/dn;if(t>best){best=t;nb=np;}}
      dn=dot(nc2,v);if(dn*s>1e-5){t=-s*(dt2-dot(nc2,o))/dn;if(t>best){best=t;nb=nc2;}}
      dn=dot(np2,v);if(dn*s>1e-5){t=-s*(sp2*.97-dot(np2,o))/dn;if(t>best){best=t;nb=np2;}}
#if HD>=2
      // upper girdle facets: pairs that shave the corners between the crown mains
      vec2 g1=vec2(e.x*ce-e.y*se,e.y*ce+e.x*se),g2=vec2(e.x*ce+e.y*se,e.y*ce-e.x*se);
      vec3 ng=vec3(.68*g1,.733);dn=dot(ng,v);if(dn*s>1e-5){t=-s*(.69-dot(ng,o))/dn;if(t>best){best=t;nb=ng;}}
      ng=vec3(.68*g2,.733);dn=dot(ng,v);if(dn*s>1e-5){t=-s*(.69-dot(ng,o))/dn;if(t>best){best=t;nb=ng;}}
#endif
#if HD>=3
      vec3 nl=vec3(.82*g1,-.572);dn=dot(nl,v);if(dn*s>1e-5){t=-s*(.812-dot(nl,o))/dn;if(t>best){best=t;nb=nl;}}
      nl=vec3(.82*g2,-.572);dn=dot(nl,v);if(dn*s>1e-5){t=-s*(.812-dot(nl,o))/dn;if(t>best){best=t;nb=nl;}}
#endif
      e=vec2(e.x*c1-e.y*s1,e.y*c1+e.x*s1);
    }
    t=-s*best;
    if(b==yZ){
      o+=v*t;
      F=.04+.96*pow(1.-clamp(-dot(v,nb),0.,1.),5.);
      c=yEnv(reflect(v,nb),Dv)*F*1.4;
      v=refract(v,nb,1./eta);
    }else{
      t=max(t,0.);o+=v*t;path+=t;
      float cn=dot(v,nb),kk=1.-eta*eta*(1.-cn*cn);
      if(kk<0.)v=reflect(v,nb);
      else{
#if HD>=2
        // the ray splits: part of it leaves through this facet, the rest reflects and shows the next image
        float Fi=.1+.9*pow(1.-cn,5.);vec3 vo=refract(v,-nb,eta);
        acc+=wt*(1.-Fi)*yEnv(vo,Dv)*exp(-A*(.35+path));wt*=max(Fi,.4);v=reflect(v,nb);ex=true;
        if(wt<.07)break;
#else
        v=refract(v,-nb,eta);ex=true;break;
#endif
      }
    }
  }
#if HD>=2
  vec3 e2=(acc+(ex?vec3(0):yEnv(v,Dv)*.6*exp(-A*(.35+path))))*.85,r=c+e2*1.7+tint*tint*.04;
#else
  vec3 tr=exp(-A*(.35+path)),e2=yEnv(v,Dv)*(ex?1.:.6),r=c+e2*tr*1.7+tint*tint*.04;
#endif
#if HD<2
  // a little fake spectral fire off the exit direction (real dispersion from Cinema up)
  r+=(tint+.25)*max(e2.x-.7,0.)*(.5+.5*cos(TAU*(v.x*5.+v.y*3.+vec3(0,.33,.67))))*.8;
#endif
  return r;
}
float ySym;   // 1 in the unfolded frame used by tile materials
float yKx;   // v20: the colour class of the tile whose stone is being drawn (a mixed setting deals a kind of stone to each class)
// ---- v27 (Nov 22): neon fractal designs in place of the gems ----
// The owner: less "arts and crafts" (bedazzled gems, diamonds, plain circles), more futuristic neon fractal design, the
// designs themselves being what repeats into the fractal. Every tile, small jewel and vertex medallion now holds a neon
// mandala drawn on black as light: a hard neon filament along the boundary of a Julia set (a distance estimate, so it stays
// one pixel sharp at every zoom), equipotential contours streaming out of it, stripe-average filaments in its field and
// orbit-trap rings inside it. fam 0: one mandala filling the disc. fam 1 and 2: a ring of smaller mandalas round it (2 adds
// one in every gap), each of which is again a mandala with its own ring, entered down to about 2.5 px. rt turns the ring
// levels alternately (0 keeps them mirror-symmetric, as the vertex medallions need); mat 1: mirror-symmetric (real c).
// Music: bass breathes c, the kick steps the contour phase and fires the filament, mids stream the contours, each arm's
// frequency band lights it, the snare swaps the two colours, the hats light the rings inside.
// v28 (Nov 22 evening): more variety and a clearer hierarchy. yDs is the tiling's design seed (new on most restyles): it picks the
// design language of the whole tiling (the medallions take the next one) and moves every class's recipe, so a section never
// repeats the last one's designs. Four languages, all neon light on ink in the spirit of DALA62:
//   0 halo: the filament with equipotential contours streaming out of it and stripe filaments in its field
//   1 lace: the binary decomposition web, equipotential rings crossed by external rays that double toward the set (rings of
//     leaded cells round the design, as in DALA62's glass), each line one pixel wide at every depth
//   2 ribbons: the stripe-average field lines as lit welts (relief from the true derivative direction, a light, glints)
//   3 stalks: neon cross-stalks where the orbit passes the axes (a circuit of crosses threading in and out of the set)
// Hierarchy: a mandala smaller than about 80 px keeps only its silhouette (filament, inside, rings) in two hues; the full design
// and its third hue come in as it grows. The fine HD 1 engraving (external rays at 8 and 16 per band, half-band contours) shows
// only where its lines sit several pixels apart, so zooming in reveals a second scale of linework.
float yDs,yFs,yMd;
// v29 (Nov 25): the fractals fractal. yGr is the growth of every recursive design: it climbs a step on each beat through the first half
// of the 8-bar phrase and folds back through the second (kick and impacts punch it), so generation after generation of children
// grows out and folds in again with the music. yZp is the Julia's zoom phase: one generation per 8 beats, stepping on the beat.
float yGr,yZp,yTri,yDF,yCpx,yFam0,yBendR,yTr,yTp;vec2 yBendC;   // yTr: -1 for a disc, 1 for a tile face
// yFam0: the seed of a disc's family, the same over the whole disc   // yCpx: the pixel size at the disc's centre (so a disc picks one level of detail, not two halves)   // yDF: how far the dots fill with colour (the beat, the bands)
#if HD>=1
#define Y_CHP 2.5
#define Y_CHD 18.
#define Y_NG 7
#define Y_NZ 6
#define Y_IT 60
#define Y_DG 4
#else
#define Y_CHP 4.
#define Y_CHD 20.
#define Y_NG 5
#define Y_NZ 4
#define Y_IT 40
#define Y_DG 3
#endif
// v29: a ringed dot that carries dots (the owner's "dot system"): an ink disc, a neon ring and a pip; from about 9 px radius its ring
// breaks into k small ringed dots, which get pips of their own as they grow. xy: offset from the dot centre, a: radius, px: pixel size
// (both in the units of xy). Returns (ink cover, neon line, pip); a dot under about 2 px is a plain coloured pip.
// v29b: how much dot number idx of a row swells: the kick pops the dots in a wave that runs along the row as the kick decays, the bass
// and the sub swell them all
float yPopS,yPopK,yPopPh;   // set once per pixel in realm()
float yPop(float idx){return yPopS+yPopK*abs(fract(idx*.125-yPopPh)-.5);}
// v30 (5 Dec): the dot is a fractal of circles round circles (the owner: the designs in the circles "more detailed, more of them,
// more intricate", DALA62's look, "less kitschy": a big dot was a flat cartoon flower). Once a dot's ring of k small dots is large
// enough, each small dot is drawn as a whole dot again (its own ring of k dots and its own centre), and the dot's centre holds a
// smaller copy of the whole dot turned half a step (its ring sits in the gaps), generation after generation down to a few pixels; each
// generation fades in as it grows, and from the second on each dot gets a fine rim (the circle round the circles). The lines alternate
// two hues by generation: .y the first, .w the second. A dot under about 15 px radius looks as before.
vec4 yDot(vec2 xy,float a,float px,float k,out float tm){
  float cov=clamp(.5-(length(xy)-a)/px,0.,1.),W=1.,l0=0.,l1=0.,pip=0.,par=0.,ev=1.;tm=0.;
  for(int i=0;i<Y_DG;i++){
    float r=length(xy),sz=a/max(px,1e-7);
    float an=atan(xy.y,xy.x+1e-9)/TAU*k,j=floor(an+.5),o=(an-j)*TAU/k;
    vec2 v=vec2(r*cos(o)-.68*a,r*sin(o));float b=.19*a,lb=length(v),iS=step(lb,b);
    // the next generation: the small dot the pixel is in, or the centre copy; each fades in as it grows
    float lst=step(float(Y_DG)-1.5,float(i));   // the last generation draws itself whole (no half-grown children left undrawn)
    float fS=iS*smoothstep(4.5,8.,b/px)*(1.-lst),fC=step(r,.44*a)*smoothstep(5.,9.,.44*a/px)*(1.-lst),f=max(fS,fC);
    // v31b (6 Dec round 2: the medallion dots read as craft flowers: filled round petals round a big coloured heart) every generation
    // is linework on ink: a fine rim and a second rim inside it, its ring of k circles drawn as outlines each holding a smaller circle
    // and a jewel pip, a ring of k jewels (tiny ringed beads) in the gaps between them, a fine circle round the centre and a small pip
    float o2=(fract(an)-.5)*TAU/k;vec2 vj=vec2(r*cos(o2)-.68*a,r*sin(o2));float lj=length(vj),jr=.055*a;
    // under about 22 px the k circles would be specks (they read as a flower's round petals): the dot is concentric fine rings
    // with a bead of light on its ring at each child's place instead, and the circles appear as they can be drawn as circles
    float rg=yLn(r-.68*a,.03*a,px)+(yLn(r-.44*a,.02*a,px)*smoothstep(6.,10.,sz)+yLn(r-.22*a,.02*a,px)*smoothstep(9.,14.,sz))*(1.-fC)
      +clamp(.5-(lb-max(.045*a,.55*px))/px,0.,1.)*smoothstep(3.,6.,sz);
    float sub=(yLn(lb-.82*b,.07*b,px)+yLn(lb-.45*b,.05*b,px)*smoothstep(4.,7.,b/px)+clamp(.5-(lb-.13*b)/px,0.,1.)*smoothstep(2.5,5.,b/px))*(1.-fS);
    rg=mix(rg,sub,smoothstep(18.,28.,sz))*smoothstep(2.,4.5,sz)+yLn(r-.95*a,.022*a,px)*smoothstep(5.,9.,sz);
    float sec=(yLn(r-.87*a,.012*a,px)*smoothstep(12.,20.,sz)+yLn(lj-jr,.3*jr,px)*smoothstep(1.4,2.6,jr/px)+yLn(r-.47*a,.012*a,px)*smoothstep(9.,15.,sz)*(1.-fC))*(1.-fS);
    pip+=W*clamp(.5-(lj-.35*jr)/px,0.,1.)*smoothstep(1.,2.,jr/px)*(1.-fS);
    pip+=W*mix(clamp(.5-(r-a)/px,0.,1.)*.2,clamp(.5-(r-.09*a)/px,0.,1.),smoothstep(1.5,3.5,sz))*(1.-fC);   // a smaller pip (a big bright pip read as a cartoon flower's heart)
    l0+=W*(rg*ev+sec*(1.-ev));l1+=W*(rg*(1.-ev)+sec*ev);
    // the music's tint of the ink, by generation: a dot's own ink takes a third of it, the circles inside it (its ring of dots, its
    // centre copy) all of it, theirs a third again, so a tinted dot reads as circles in circles, not a flat sequin
    tm+=W*(1.-f)*mix(mix(mix(1.,.15,smoothstep(3.,8.,sz)),.3,1.-ev),mix(.3,.2,1.-ev),max(iS*smoothstep(1.,3.,b/px),step(r,.44*a)*smoothstep(1.,3.,.44*a/px)));
    if(f<.001)break;
    W*=f;par=1.;ev=1.-ev;
    xy=mix(yC(xy,vec2(cos(PI/k),sin(PI/k))),v,iS);a=mix(.44*a,b,iS);
  }
  tm*=cov;
  return vec4(cov,l0,pip,l1);
}
// v31 (6 Dec, "a bit more loving"): the spandrel beads were a thick flat ring round a flat pip (a sequin). From about 9 px radius a
// bead is now circles round circles in two generations, every line about a pixel: a fine rim, a ring of k small circles each with
// its own inner circle and pip, and in the middle a smaller ring of k circles turned half a step round a pip. Straight arithmetic,
// no loop (the looping dot cost 2.7 s of compile here). .y = first-generation lines, .w = second (the second hue).
vec4 yDot0(vec2 xy,float a,float px,float k){
  float r=length(xy),sz=a/max(px,1e-7);
  float cov=clamp(.5-(r-a)/px,0.,1.);
  float pip=clamp(.5-(r-.26*a)/px,0.,1.);
  float rg=yLn(r-.68*a,.075*a,px);
  float an=atan(xy.y,xy.x+1e-9)/TAU*k,j=floor(an+.5),o=(an-j)*TAU/k,o2=(fract(an)-.5)*TAU/k;
  vec2 v=vec2(r*cos(o)-.66*a,r*sin(o)),v2=vec2(r*cos(o2)-.33*a,r*sin(o2));float b=.21*a,lv=length(v),lv2=length(v2),c=.12*a;
  float fd=smoothstep(8.,14.,sz),fi=smoothstep(5.,9.,b/px),fc=smoothstep(2.2,4.,c/px);
  float g1=yLn(lv-.86*b,.06*b,px)+yLn(r-.95*a,.022*a,px)*fd;
  float g2=yLn(lv-.5*b,.05*b,px)*fi+yLn(lv2-.8*c,.08*c,px)*fc+yLn(r-.48*a,.015*a,px)*fd;
  float pp=clamp(.5-(lv-.18*b)/px,0.,1.)*smoothstep(2.5,5.,b/px)+clamp(.5-(lv2-.2*c)/px,0.,1.)*fc+clamp(.5-(r-.1*a)/px,0.,1.);
  rg=mix(rg,g1,fd)*smoothstep(2.,4.5,sz);
  pip=mix(cov*.75,mix(pip,min(pp,1.),fd),smoothstep(1.5,3.5,sz));
  return vec4(cov,rg,pip,g2*fd);
}
// v32 (8 Dec; the owner: "really dope designs that don't just end up looking like these little flower things", DALA62's fractal
// look, "go all in"). The medallion dots (a ring of circles round a dot: the little flowers) give way to five fractal designs drawn
// as DALA62's bold bands with keylines on ink: 1 a fractal tree branching to the rim, 2 polygons nested inward (each turned half a
// step and streaming outward with the bass), 3 a circle limit (the world's own hyperbolic tiling inside the tile, a star in every
// tile), 4 a Koch lace (every construction level of a snowflake drawn, nested inward), 5 spirals of spirals (a log-polar lattice of
// whirls). Each keeps the disc's fold symmetry (ng-fold, and mirror-symmetric where mr is 1: the vertex medallions), since a disc
// is drawn one fold sector at a time. A design gives d (the distance to its lines, disc units), lv (the generation of the nearest
// line), wq (its band weight) and fz (its footprint: lines fade before their spacing nears a pixel, so a far tile is a clean emblem
// and never speckle), and fine second lines d2 (f2); one shading below. q: point in the unit disc, p: pixel size, sd: the disc's
// class, A B D: its three hues.
#if HD>=1
#define Y_TR 10
#define Y_HY 14
#define Y_KO 6
#else
#define Y_TR 8
#define Y_HY 11
#define Y_KO 5
#endif
vec3 yDes(vec2 q,float p,float dn,float ng,vec3 A,vec3 B,vec3 D,float sd,float mr){
  float tm=uM1[1].x,r0=length(q),d=9.,lv=0.,wq=1.,fz=1.,d2=9.,f2=0.,sl=9.,pf=0.,pc=0.,nI=8.+min(uDetail,0.),N=max(ng*mix(1.,.5,step(8.5,ng)),3.),md=min(yMd,1.),tile=step(0.,yTr);   // (a 10- or 12-fold disc is drawn 5- or 6-fold: its tile needs no more, and 12 polygons crowd)
  // At seven pixels and below only the three-band jewel survives the blend.
  // Skip the entire recursive design where it cannot contribute.
  float tny=1.-smoothstep(7.,14.,1./max(p,1e-6)),hiB=uB2.z+uB2.w;
  vec3 col=vec3(0);
  if(tny<1.){
  // The section counter advances on the section cue. Ease the same family
  // between two spacings, leaving its symmetry, orientation and clock alone.
  float open=(mod(uSection,2.)-.5)*mix(-step(1.5,uSection),step(.5,uSection),smoothstep(0.,.82,uSecAge));
  float rs=(mod(yFs+sd,2.)*2.-1.)*PI/N*(mod(yFs,2.)-smoothstep(0.,1.,clamp(uHit*1.3,0.,1.)))*(1.-mr);
  q=yC(q,vec2(cos(rs),sin(rs)));
  float an0=atan(q.y,q.x+1e-9);
  if(dn<1.5){ // tree: a branching star, its tips reaching the rim (in a tile, the long trunks run into the tile's corners)
    float sa=TAU/N,k=floor(an0/sa+.5);vec2 w=yC(q,vec2(cos(k*sa),-sin(k*sa)));w.y=abs(w.y);
    float th=(.3+.16*fract(sd*.71+floor(yDs)*.37)+.12*open+.22*md*(.6+.4*sin(tm*.8+sd)))*min(1.,7./N),f=.62+.03*sin(tm*.3),L=.3,s=1.;
    w.x-=.12;
    for(int i=0;i<Y_TR;i++){
      if(float(i)>=nI+float(Y_TR-8)||L<2.5*p*s)break;
      float ds=length(w-vec2(clamp(w.x,0.,L),0.))/s,b=step(ds,d);
      lv=mix(lv,float(i),b);d=mix(d,ds,b);
      w.x-=L;w.y=abs(w.y);w=yC(w,vec2(cos(th),-sin(th)))/f;s/=f;
    }
    wq=1.4*pow(f,lv);sl=.3*pow(f,lv);d2=abs(r0-.12);f2=1.;
  }else if(dn<2.5){ // nested polygons, hard-cornered
    float u=2.*fract(uM1[1].z*.2),r=max(r0,1e-5);
    if(tile>.5){
      // in a tile: copies of the tile's own outline nested inward (its corners stay sharp), streaming outward with the bass
      float sg=.66+.043*open+.08*md,ls=log(sg),k0=floor(log(r/.9)/ls+u);
      for(int j=0;j<3;j++){
        float k=k0-1.+float(j),kk=k-u,R=.9*exp(kk*ls),dd=abs(r-R)+9.*step(kk,-.001),b=step(dd,d);
        lv=mix(lv,k,b);d=min(d,dd);fz=mix(fz,smoothstep(1.5,4.,R*(1.-sg)/p)*smoothstep(0.,.4,kk),b);
      }
      sl=.9*exp((lv-u)*ls)*(1.-sg);
    }else{
      // in a disc: N-gons, each turned half a step on the last
      float ce=cos(PI/N),sg=ce*(mix(.8,.7,smoothstep(5.,8.,N))+.12*md+.05*open+.05*sin(tm*.4+sd)),ls=log(sg),k0=floor(log(r/.95)/ls+u);
      for(int j=0;j<3;j++){
        float k=k0-1.+float(j),kk=k-u,R=.95*exp(kk*ls),ph=mod(an0-mod(k,2.)*PI/N,TAU/N)-PI/N;
        float dd=abs(r*cos(ph)-R*ce)+9.*step(kk,-.001),b=step(dd,d);
        lv=mix(lv,k,b);d=min(d,dd);fz=mix(fz,max(smoothstep(1.5,4.,R*(1.-sg)/p),.8*step(kk,1.6))*smoothstep(0.,.4,kk),b);
      }
      sl=.95*exp((lv-u)*ls)*(1.-sg);
    }
    wq=1.3;
  }else if(dn<3.5){ // circle limit {P,Q}: a polygonal tiling inside the tile, alternate cells filled
    float P=N*mix(1.,2.,step(N,4.5)),Q=mix(4.,3.,step(6.5,P));
    vec4 Gh=yGeom(P,Q);float sa=2.*Gh.x,cd=Gh.y,cr=Gh.z,acc=1.,n=0.,go=1.;vec2 z=q;
    for(int i=0;i<Y_HY;i++){
      if(float(i)>=nI+float(Y_HY-8)||go<.5)break;
      float k=floor(atan(z.y,z.x+1e-9)/sa+.5)*sa;z=yC(z,vec2(cos(k),-sin(k)));
      vec2 dz=z-vec2(cd,0.);float qq=max(dot(dz,dz),1e-9),g=go*step(qq,cr*cr)*step(p,.07*acc);
      z=mix(z,vec2(cd,0.)+cr*cr*dz/qq,g);acc*=mix(1.,cr*cr/qq,g);n+=g;go=g;
    }
    float k=floor(atan(z.y,z.x+1e-9)/sa+.5)*sa;z=yC(z,vec2(cos(k),-sin(k)));
    float tz=(cd-cr)/acc,ph=abs(atan(z.y,z.x+1e-9)),rz=length(z);
    d=abs(length(z-vec2(cd,0.))-cr)/acc;lv=n;wq=.8/(1.+.3*n);sl=.9*tz;fz=smoothstep(3.,7.,tz/p);
    float sr=(.42+.12*md+.14*open)*(cd-cr);
    d2=abs(rz*cos(mod(ph,.5*sa)-.25*sa)-sr*cos(.25*sa))/acc;f2=smoothstep(7.,14.,tz/p);
    pf=smoothstep(3.,8.,tz/p);pc=mod(n,2.);   // every cell a tinted pane (the generations alternate two hues): a tiling of polygons, not a ring of holes
    float kg=n-(1.-uKick)*5.,kp=exp(-kg*kg)*uKick;wq*=1.+1.2*kp;
  }else if(dn<4.5){ // Koch lace: a jagged snowflake nested inward (in a tile, p-fold: its points on the tile's corners)
    N=mix(N,yTp,tile);
    float R=.86+.052*open,kN=max(0.,floor(log(max(r0,1e-6)/(.46*R))/log(.42)+1.)),ps=pow(.42,kN),ra=kN*PI/N;
    vec2 w=yC(q,vec2(cos(ra),-sin(ra)))/ps;
    float sa=TAU/N,k=floor(atan(w.y,w.x+1e-9)/sa+.5)*sa;w=yC(w,vec2(cos(k),-sin(k)));
    float h=R*sin(PI/N),s=1.;vec2 uv=vec2(w.y,w.x-R*cos(PI/N))/h,nn=vec2(-.8660254,.5);
    for(int i=0;i<Y_KO;i++){
      if(float(i)>=nI+float(Y_KO-8)||h*ps<4.*p*s)break;
      float ds=length(uv-vec2(clamp(uv.x,-1.,1.),0.))*h*ps/s,b=step(ds,d);
      lv=mix(lv,float(i)+2.*kN,b);d=mix(d,ds,b);
      uv.x=abs(uv.x)-1./3.;uv-=2.*max(dot(uv,nn),0.)*nn;uv=uv*3.-vec2(1.,0.);s*=3.;
    }
    float lk=lv-2.*kN;sl=h*ps*pow(1./3.,max(lk,0.))*1.5;wq=mix(.6,pow(.62,max(lk-1.,0.)),step(.5,lk))*mix(1.,.75,step(.5,kN));fz=mix(.6,1.,step(.5,lk));
    d2=abs(length(w)-R)*ps;f2=smoothstep(4.,8.,R*ps/p*sin(PI/N));
  }else{ // spirals: N bold arms one way, finer ones the other (a log-polar lattice), flowing out with the bass
    float N1=N*max(1.,floor(8./N)),N2=N*(mod(sd+floor(yDs),2.)*2.-1.),dn2=N1*N1+N2*N2;
    vec2 e1=TAU*vec2(N2,N1)/dn2,e2=vec2(-e1.y,e1.x);
    float r=max(r0,1e-5);vec2 w=vec2(log(r),an0+.13*open*log(r))-fract(uM1[1].z*.3)*e1;
    float dtm=e1.x*e2.y-e1.y*e2.x,sc=(w.x*e2.y-w.y*e2.x)/dtm,tc=(e1.x*w.y-e1.y*w.x)/dtm,m=length(e1),cpx=m*r/p;
    d=abs(fract(tc+.5)-.5)*m*r;lv=floor(tc+.5);sl=m*r;wq=2.2;fz=smoothstep(3.,7.,cpx);
    d2=abs(fract(sc+.5)-.5)*m*r;f2=smoothstep(6.,12.,cpx);
  }
  // v33 (round 2: "bold banded fractals, not hairlines"): each line is a fat band of saturated colour with a bright hairline on top,
  // ink, a second band either side in the other hue, ink, and a keyline in the third (DALA62's bands); the bass and the kick swell the
  // bands, the hats and the highs light the keylines and the hairlines (and lift the bands a little)
  // Leave a trough between neighbouring generations even at full bass.
  float bw=min(.04*wq*(1.+.15*fract(sd*.3+floor(yDs)*.13)),.112*sl)*(1.+.6*uB1.x+.39*uB1.y+.32*uKick),   // (a band never fills its cell)
   hw=max(bw,.75*p),g=max(.36*hw,1.1*p),rm=step(1.5*p,bw),li=mod(lv,2.),h2=.51*hw,o2=hw+g+h2;
  vec3 c1=mix(A,B,li),c2=mix(B,A,li);
  float core=yLn(d,hw,p)*(.58+.42*clamp(1.-d*d/(hw*hw),0.,1.)),b2=yLn(d-o2,h2,p)*rm,key=yLn(d-(o2+h2+.8*g+.6*p),.6*p,p)*rm,hair=yLn(d,.45*p,p)*step(3.*p,hw);
  float pulse=sqrt(max(uKick,0.)),kr=(r0-1.15*(1.-pulse))/.21,kp=exp(-kr*kr)*pulse,fin=1.+(.8*yHr+.3*uB2.w)*smoothstep(1.,4.,lv);
  // Keep the highlight on the lip of the band, clear of the ink channel.
  float halo=clamp(1.-abs(d-hw)/(.7*g),0.,1.)*rm*(1.-core);
  col=(c1*core*(1.2+.42*md+.58*yHr+.39*hiB)+c2*b2*(.89+.38*md+.24*uB1.y+.54*yHr+.33*hiB)+c1*halo*(.3*hiB+.6*yHr)+(D*key*(.7+2.4*yHr+1.2*hiB)+mix(c1,vec3(1),.24)*hair*(.2+2.*yHr+.9*hiB))*fin)*fz*(1.+1.5*kp);
  col+=mix(D,c1,.4)*yLn(d2,.6*p,p)*f2*(.25+1.2*yHr+.3*md+.2*hiB)*(1.-core)*(1.-b2)*(1.+kp);
  col+=mix(c2,D,pc)*pf*(1.-core)*(1.-b2)*(.3+.15*uB1.y);
#if HD>=1
  // Inset a hairline in an ink cut along the existing band. The two
  // shoulders separate first. Only a wide cut can carry the inner thread.
  float detail=clamp(.65*log2(1.+uDetail),0.,1.);
  float width=hw/p,cut=d-.66*hw;
  float wide=smoothstep(7.,14.,width)*detail;
  float groove=yLn(cut,(.92+1.3*wide)*p,p)*smoothstep(3.,6.,width)*detail;
  float thread=yLn(cut,.61*p,p)*wide;
  float echo=yLn(abs(d-o2)-.48*h2,.79*p,p)*smoothstep(8.,15.,width)*detail;
  col*=1.-.98*max(groove,echo);
  col=mix(col,c2*(.65+.38*hiB+.52*yHr),thread*fz);
#endif
  // the rim: a bold band along the edge (in a tile, the tile's outline) and a keyline outside it
  float hr=max(.022*(1.+.77*uB1.x+.39*uB1.y+.58*md),.75*p);
  col=col*(1.-yLn(r0-(.975-hr-1.5*p),hr+1.2*p,p))+A*yLn(r0-(.975-hr),hr,p)*(1.1+.58*md+.54*uB1.y+.72*pulse+.46*hiB+.51*yHr)+D*yLn(r0-.99,.6*p,p)*(.7+2.*yHr+.9*hiB);
#if HD>=1
  // A recessed second rim follows the polygon or disc exactly.
  float edge=r0-(.975-1.47*hr);
  float incise=smoothstep(3.5,7.,hr/p)*detail;
  col*=1.-.98*incise*yLn(edge,1.24*p,p);
  col=mix(col,D*(.67+.55*yHr+.24*hiB),incise*yLn(edge-.95*hr,.58*p,p));
#endif
  }
  // far: a tile a few pixels across is a filled jewel of three bands in its own outline (saturated colour, not a speck)
  if(tny>0.){
   vec3 jw=A*yLn(r0-.76,.166,p)*(1.08+.74*uKick+.65*uB1.y+.38*hiB+.55*yHr)+B*yLn(r0-.37,.107,p)*(1.+.65*yMd+.42*hiB)+D*clamp(.5-(r0-.14)/p,0.,1.)*(1.+1.2*yHr);
   col=mix(col,jw,tny);}
  return col;
}
vec3 yFrac(vec2 q,float N,float pq,vec3 tint,float fam,float mat,float rt,float sd){
  // v29: three fractal families: 0 the Julia mandala, 1 a nested star (spokes ending in rings that each hold the star again), 2 rings
  // of rings ending in dot medallions. The design seed picks the family of a tiling's tiles, the vertex medallions and small jewels
  // take others (by level). (Not by colour class: deep in a jewel the class can differ between the sectors of one disc, which split
  // discs into two designs.)
  float F=mod(floor(yDs)+mat+floor(yFam0+.5),3.);
  // v29c: the vertex medallion in its blue ring is mostly one bold Julia flower on black filling the disc (the owner's favourite,
  // 1.png); one time in four it is a ring of rings instead
  float rv=step(.75,fract(floor(yDs)*.618+yFam0*.31+.13)),isM=step(.5,mat),fam0=fam;
  F=mix(F,2.*rv,isM);fam=mix(fam,2.*rv,isM);
  // v29b: every small disc (under about 40 px radius) is a ring of rings, its generations growing with the bass and the phrase, so
  // every disc in view answers the music with its structure; they shrink away as the disc grows past ~40 px into its own design
  float smR=0.;   // v32: small discs are no longer forced to rings of rings (a ring of small circles round a dot: a flower)
  fam=max(fam,2.*step(1.5,F));
  fam=max(fam,2.*step(.001,smR));
  float p=pq,L=0.,cid=sd,lit=1.,ln=0.,dg=N,r0=length(q),kidR=0.,pc=yCpx;
  vec3 lc=vec3(0);
  float fl=step(0.,yTr);   // v33: a tile face filled edge to edge (no rings of children: the design is the whole tile)
  float lmax=step(.5,fam)*min(3.+2.*log2(max(uDetail,1.)),6.)*(1.-fl);
  for(int i=0;i<Y_NG;i++){
    if(L>=lmax)break;
    // v29: each generation of children grows in after the last as yGr climbs, and folds back as it falls
    float gw=clamp(yGr-L,0.,1.);gw=gw*gw*(3.-2.*gw)*mix(1.,smR,step(.001,smR));
    float r=length(q),a=atan(q.y,q.x+1e-9)+rt*(2.*mod(L,2.)-1.);
    float Nl=max(dg,6.)+2.*step(.5,L),sa=TAU/Nl,ss=sin(PI/Nl),ch=cos(PI/Nl);
    float k=floor(a/sa+.5),f=a-k*sa,sg=f<0.?-1.:1.;
    vec2 qs=r*vec2(cos(f),sin(f));
    float R=.75,rr0=min(R*ss*.86,.23),rr=rr0*gw,g0=max((1.+R*R-2.*R*ch-rr0*rr0)/(2.*(1.+rr0-R*ch)),.001),g=g0*.8*step(1.5,fam)*gw;
    vec2 gcn=(1.-g0)*vec2(ch,sg*ss);
    float dR=length(qs-vec2(R,0))-rr,dG=mix(9.,length(qs-gcn)-g,step(1.5,fam));
    // each child's rim: a fine neon ring in the child's colour (it fades as the child shrinks to a few pixels)
    float lf=smoothstep(14.,22.,rr/p);   // v32: a ring of children shows only where each is large enough to hold a design
    vec3 cc=yK(cid+1.+mod(k,2.)+step(dG,0.),6.);
    float rl=yLn(min(abs(dR),abs(dG)),.006,p)*lf;
    // (6 Dec) from about 8 px a child's rim is doubled: a finer second circle just inside it, so each circle round the circle
    // is drawn as a pair of lines (DALA62's echo), not one
    rl=max(rl,.7*yLn(min(abs(dR+.12*rr),abs(dG+.12*g)),.0035,p)*smoothstep(8.,14.,rr/p));
    lc=mix(lc,cc*(1.4+1.6*uKick+.8*uB1.y+1.*(uB2.z+uB2.w)+1.4*yHr+.8*yMd),rl);ln=max(ln,rl);
    kidR=rr*step(Y_CHD*p,rr);   // children too small to draw leave the parent's own dots in place
    if(dR<0.&&rr>Y_CHD*p){q=(qs-vec2(R,0))/rr;p/=rr;pc/=rr;cid+=1.+mod(k,2.);kidR=0.;if(L<.5){float b=mod(k,8.);lit=.75+.8*yLv(int(b))+1.6*yOn(int(b));}}
    else if(dG<0.&&g>Y_CHD*p){q=(qs-gcn)/g;p/=g;pc/=g;cid+=3.;kidR=0.;if(L<.5)lit=.8+1.2*uB2.z+1.*yHt;}
    else break;
    dg=3.+mod(cid,4.);L+=1.;
  }
  if(L>=lmax)kidR=0.;
  float h=fract(sd*.618+fam0*.31+L*.17+yDs*.2137),h2=fract(h*5.13+yDs*.0731+.37),pD=p,rq0=length(q);
  float sty=mod(yDs+mat,4.);
  float m=mod(dg,2.)<.5?dg*.5:dg,S=mix(2.,3.4,max(step(.5,fam0),isM))/pow(.95,m);
  vec2 hr=vec2(cos(PI/(2.*m)),sin(PI/(2.*m)));
  // hierarchy: the full design (contours, lace, ribbons, its third hue) only once the disc is big enough to read it
  float tl=smoothstep(.026,.011,pD);
  // v28: the snare steps every mandala's colours one class on (they stay until the next snare)
  vec3 A=yK(cid+yFs,6.),B=yK(cid+3.+yFs,6.),D=mix(A,yK(cid+1.+yFs,6.),tl);
  A=A*(.25+.75*A);B=B*(.25+.75*B);D=D*(.25+.75*D);
  // snare: the filament and the field swap colours
  {float sw=clamp(uHit*1.6,0.,1.);vec3 t=A;A=mix(A,B,sw);B=mix(B,t,sw);}
  vec3 C=B;
  float inD=smoothstep(1.,.86,r0);   // kept inside the disc: no arcs cut by the tile edge
  float mw=1.+.9*yMd;   // v28: the mids thicken the linework
  float ph=uM1[1].x*.6;
  // v29: a Julia disc under about 40 px radius was a glowing blob (its filigree is sub-pixel): it becomes a dot medallion instead
  float rpx=1./max(pc,1e-6);   // this disc's radius in pixels, measured at its centre
  // v32: each disc deals one design: 0 the Julia mandala (DALA62's kind; large discs only), 1-5 the fractal designs (yDes), 6 the
  // nested star (large discs only). The design seed picks it (new with most restyles, which wipe across the disc as a wave): the
  // tiles of a tiling share one, the small jewels, the vertex medallions and each generation of children take others. (Not by colour
  // class: deep in a jewel the class can differ between the sectors of one disc, which split discs into half one design, half
  // another.) The vertex medallions keep their Julia flower (1.png), one time in four a design.
  // Spirals are not mirror-symmetric, so the medallions (mirrored) take another.
  float trust=0.,dkey=floor(yDs)*3.+mat*5.+yFam0*2.+trust*sd+(cid-sd),dn=mod(dkey,7.);
  dn=mix(dn,rv*(1.+mod(dkey,4.)),isM);
  // v33 (round 2): a tile takes its design by its colour class, so neighbouring tiles always differ (the perfect colouring gives
  // neighbours different classes, and a class is the same over the whole tile); the section's design seed shifts the deal
  dn=mix(dn,1.+mod(floor(cid+.5)+floor(yDs),5.),fl);
  float isJ=step(dn,.5),isK=step(5.5,dn);
  // The edge-to-edge deal above gives tiles 1..5 and vertex brooches 0..4.
  // The remaining discs (kinds 4 and 5) are below 8 px, as are their children.
  // Keep the former large round face paths together, out of the D3D compiler:
  // only those faces could reach design 6 at 40 px or carry a Julia rim row.
#ifdef HYPR_LARGE_ROUND_FACES
  float useK=isK*step(40.,rpx),useJ=isJ*mix(smoothstep(220.,300.,rpx),smoothstep(26.,60.,rpx),isM),useM=1.-useJ-useK;
#else
  float useJ=isJ*isM*smoothstep(26.,60.,rpx),useM=1.-useJ;
#endif
  float dnD=mix(dn,1.+mod(dkey+floor(yDs*.5),5.-isM),isJ+isK);
  dnD=mix(dnD,1.+mod(dkey,4.),step(4.5,dnD)*step(rpx,45.)*(1.-fl));   // small spirals read as a ring of beads (a flower): a small disc takes another design   // v29b: every large disc that is not a nested star is a Julia mandala   // (a wide blend: inside a jewel the scale changes across a disc)
  vec3 col=vec3(0);
  if(useJ>.001){
    vec2 qj=q;float pj=p;
    // v29: the design zooms forever into its own centre (one generation per 8 beats, stepping on each beat), so new rings of the
    // fractal keep unfolding out of the middle and flowing outward; the copy inside is the design turned half a sector, so the loop
    // is seamless. (It used to be a fixed drawing that only changed colour.)
    // v29d: the music moves the flower without changing its look (black ground, one bold flower, nested copies toward the centre):
    // the kick punches its size inside the ring, each snare turns it half a petal with a quick ease, and it dives forever into its own
    // centre (the design's nesting ratio .42, so the loop is exact): petals bud outward from the middle, slowly on their own and faster
    // with the sub and bass (the phase is eased in JS and never runs backward); smaller discs dive more slowly; each disc has its own
    // phase so neighbours never pulse as one sheet
    float hp=PI/(2.*m),zp=fract(uM1[1].z*mix(.6,1.,isM)+log2(max(yCpx,1e-6))*.37);   // each disc its own phase (from its size on screen)
    float zs=pow(.42,zp)/(1.+.1*uKick),za=hp*(mod(yFs,2.)-smoothstep(0.,1.,clamp(uHit*1.3,0.,1.))-zp);
    qj=yC(qj*zs,vec2(cos(za),sin(za)));pj*=zs;
    for(int i=0;i<Y_NZ;i++){
      if(length(qj)>=.42||.42<2.5*pj)break;
      qj=yC(qj/.42,hr);pj/=.42;
    }
    float pJ=pj;
    // c: on the edge of the main cardioid or of the period-2 bulb of the Mandelbrot set (the richest filigree), or near i (a
    // dendrite) or near .285+.01i (spiral arms); real for the mirror-symmetric medallions. v29: c travels along the edge with the
    // phrase (the set morphs: bulbs sprout and shrink, filaments branch) and the bass breathes it
    float th=TAU*fract(h*3.7)+.2*yTri,fb=step(.55,h),fd=step(.82,h);
    vec2 cc1=.5*vec2(cos(th),sin(th))-.25*vec2(cos(2.*th),sin(2.*th)),cc2=vec2(-1.,0.)+.25*vec2(cos(th),sin(th));
    vec2 c=mix(cc1,cc2,fb)*(.965+.014*fract(h*11.3)+.015*uB1.y)+yBendC;   // v29d: the mids bend it (a small loop: the petals swell and pinch, the family stays)   // v29: kept inside the set's edge (outside it the Julia is dust: a flat blob)
    vec2 cc3=mix(vec2(-.01,1.)+.012*vec2(cos(th),sin(th)),vec2(.285,.01)+.006*vec2(cos(th),sin(th)),step(.91,h));
    c=mix(c,cc3*(1.+.006*uB1.y),fd);
    c=mat>.5?vec2(mix(mix(mix(.245,-.755,step(.3,h)),-1.25,step(.55,h)),-1.5437,step(.8,h))-yBendR,0.):c;   // (the bend only moves inward: outward the flower dissolves into dust)   // the medallions keep their 22 Nov flowers (1.png)
    float rq=max(length(qj),1e-6),aq=atan(qj.y,qj.x+1e-9);
    vec2 z=S*exp(m*log(rq))*vec2(cos(m*aq),sin(m*aq));
    vec2 du=vec2(cos((m-1.)*aq),sin((m-1.)*aq));   // the direction of the derivative (its size is dz)
    float dz=S*m*exp((m-1.)*log(rq)),tr=9.,tk=9.,st=.5,st0=.5,n=0.,r2=dot(z,z),sk=2.+floor(h2*4.);
    float IT=min(30.+10.*log2(max(uDetail,1.)),float(Y_IT));
    // v30: DALA62's critical jewels: the first time the orbit enters the disc round the critical point marks a pulled-back copy of that
    // disc (gW: the point in the copy, gWd: its scale), so every lobe of the set holds a jewel, smaller and smaller toward the edge
    float gH=0.,gHi=0.,gWd=1.;vec2 gW=vec2(0);
    for(int i=0;i<Y_IT;i++){
      if(n>=IT||r2>256.)break;
      {float hit=(1.-gH)*step(r2,.0729)*step(.5,n);gW=mix(gW,z/.27,hit);gWd=mix(gWd,dz/.27,hit);gHi=mix(gHi,n,hit);gH=max(gH,hit);}
      dz*=2.*sqrt(r2);du=yN(yC(z,du));
      z=vec2(z.x*z.x-z.y*z.y,2.*z.x*z.y)+c;
      r2=dot(z,z);
      st0=st;st=mix(st,.5+.5*sin(sk*atan(z.y,z.x+1e-9)+ph),.32);
      float idz=1./max(dz,1e-9);
      // the trap rings come from the first steps only (the pulled-back copies of the circle)
      tr=min(tr,abs(sqrt(r2)-.5)*idz+step(4.,n)*9.);
      tk=min(tk,min(abs(z.x),abs(z.y))*idz+step(3.,n)*9.);   // bold crosses from the first steps only (later ones are fur)
      n+=1.;
    }
    float esc=step(256.,r2),lz=.5*log(max(r2,1.0001)),mu=n+1.-log2(max(lz,1e-4)/log(16.));
    float de=.5*sqrt(r2)*lz/max(dz,1e-12),dp=de/pJ;
    float stv=mix(st0,st,fract(mu)),s2=stv*stv*stv;
    // the neon filament on the boundary (about a pixel wide at every zoom), its hue running along the potential
    float fk=mix(.42,1.,smoothstep(.09,.035,pD));   // a small mandala's filament covers only part of each pixel
    float bpx0=1./(1.386*max(dp,1e-3));
    float fil=esc*exp(-dp*dp*2./(mw*mw))*1.3*fk,halo=esc*.02*exp(-dp*.9/mw)*fk;   // v30: a finer filament, a tighter halo (more ink between)
    vec3 FA=mix(A,D,.5+.5*sin(mu*.9+ph));
    // v30: dust finer than a pixel no longer reads as a flat sheet: its glow follows the escape time in bands (DALA62's glittering
    // nebula), evened out where the bands themselves crowd below a pixel
    {float gl=.5+.5*cos(mu*1.9-ph*2.-1.5*uKick);gl*=gl;gl=mix(gl,.4,smoothstep(.35,1.1,bpx0));fil*=mix(1.,.2+.8*gl,smoothstep(1.4,.35,dp));}
    // each arm its own frequency band, spread over the spectrum
    float b8=mod(abs(floor(atan(qj.y,qj.x+1e-9)/TAU*2.*m+.5))*3.+5.,8.),bl=.7+.8*yLv(int(b8))+1.8*yOn(int(b8));
    vec3 cj=FA*(fil*(1.6+1.6*uKick+1.4*yHr+.6*(uB2.z+uB2.w)+.8*uB1.x+1.4*yMd)+halo*(1.+1.2*(uB2.z+uB2.w)+1.5*yHr+2.5*uHit))*bl;
    float near=exp(-de*4.)*esc*smoothstep(1.5,5.,dp)*inD;
    float bpx=1./(1.386*max(dp,1e-3)),apx=.5*lz/max(dp,1e-3);   // one pixel in units of the potential bands / of the angle of z
    float ex=esc*inD*tl;
    if(sty<.5){
      // halo: equipotential contours round the set, streaming outward with the mids and stepping on the kick
      float cl=smoothstep(.08,.02,abs(fract(mu*.5-ph-.6*uKick)-.5));
      cj+=B*cl*near*(.9+1.6*yMd+.9*uB2.y)*bl*(.35+.65*tl);
      float cl2=smoothstep(.07,.02,abs(fract(mu*.5-ph-.6*uKick+.5)-.5));
      cj+=mix(B,D,.5)*cl2*near*2.2*yHr*tl;
      // v30: the stripe crests are drawn as fine rungs (one line per escape band) instead of a broad wash
      float rg2=clamp(1.-abs(fract(mu+.5)-.5)/max(bpx,1e-4),0.,1.)*smoothstep(.35,.15,bpx);
      cj+=mix(A,B,.5)*smoothstep(.6,.92,stv)*rg2*exp(-de*6.)*esc*(.8+2.8*(uB2.z+uB2.w))*tl;
    }else if(sty<1.5){
      // lace: rings at every band edge crossed by external rays that double toward the set (DALA62's leaded glass), each a pixel
      // wide; light runs out along the rings with the mids. v29: the faint checker in the cells is gone (ink between the leads)
      float eq=abs(fract(mu+.5)-.5),K=4.*exp2(floor(h2*2.)),an=atan(z.y,z.x)/TAU*K,ea=abs(fract(an+.5)-.5)*TAU/K;
      float lq=clamp(.6+.6*yMd-eq/max(bpx,1e-4),0.,1.)*smoothstep(.3,.12,bpx),lr=clamp(1.2-ea/max(apx,1e-5),0.,1.)*smoothstep(2.,5.,TAU/K/max(apx,1e-5));
      float fo=exp(-de*1.6),fr2=exp(-de*7.),wv=.55+.45*cos(TAU*(mu*.25-ph*.5));
      cj+=ex*(fo*B*lq*(1.2+1.2*uKick+1.6*yMd)*wv+fr2*D*lr*(1.+1.2*uB2.y+1.5*yHr))*bl;
    }else if(sty<2.5){
      // ribbons: the field lines as lit welts (DALA62's relief): the set is a ridge, the stripes low ribs on its slope
      vec2 u=yN(yC(z,yJ(du)));
      float nO=1./(1.+dp*.04),slope=1.5*exp(-dp*.07)+.5*(stv-.5)*nO;
      vec3 Nn=normalize(vec3(u*slope,1.)),Lt=normalize(vec3(cos(uM1[0].x),sin(uM1[0].x),.75));
      float dif=max(dot(Nn,Lt),0.),spc=pow(max(dot(reflect(-Lt,Nn),vec3(0,0,1)),0.),40.);
      vec3 alb=mix(B,D,.5+.5*cos(mu*.55+ph));
      float rib=smoothstep(.7,.93,stv),fo2=exp(-de*2.5);   // v30: narrower welts, deeper ink between (DALA62's v25)
      rib*=1.-.7*clamp(1.-abs(fract(mu*2.+.5)-.5)/max(2.*bpx,1e-4),0.,1.)*smoothstep(.3,.12,2.*bpx);   // v30: engraved across every half band
      cj+=ex*fo2*(alb*rib*(.06+1.2*nO*(.85+.4*uB2.x))*(.25+.95*dif)+mix(alb,vec3(1),.3)*spc*nO*rib*(.5+1.6*yHr+.6*uB2.w))*bl;
    }else{
      // stalks: neon crosses where the orbit grazes the axes, threading out of the set; the hats light them
      float tkp=tk/pJ;
      cj+=esc*inD*(mix(D,B,.4)*exp(-tkp*tkp*1.6)*(.9+.9*uB2.z+1.2*yHr)*exp(-de*6.))*bl*tl;
    }
#if HD>=1
    // the second scale: fine external rays (8 and 16 per band) and half-band contours, engraved on the near field
    {float K1=8.,ra=atan(z.y,z.x)/TAU,eg=0.;
     for(int j=0;j<2;j++){float e1=abs(fract(ra*K1+.5)-.5)*TAU/K1;eg+=clamp(1.-e1/max(apx,1e-5),0.,1.)*smoothstep(3.,8.,TAU/K1/max(apx,1e-5));K1*=2.;}
     float hc=abs(fract(mu*2.+.5)-.5);eg+=clamp(1.-hc/max(2.*bpx,1e-4),0.,1.)*smoothstep(.25,.08,bpx);
     eg=min(eg,1.)*ex*exp(-de*9.);cj=cj*(1.-.3*eg)+mix(A,B,.5)*eg*(.2+.5*uB2.w+.5*yHr);}
#endif
    // v30: DALA62's echo lines: the level sets of the distance to the set, one per octave from 3 to about 400 px, fine deep-toned lines
    // on the ink that ring every lobe and merge into ever larger copies of its outline further out; they stream outward with the mids
    // and step on the bass (only where the field is dark, so they never lift the lit work)
    {float lq=log2(max(dp,1e-3))-ph*.5-.3*uB1.y,fwq=1.4427/max(dp,1e-3);
     float eln=(1.-smoothstep(.5*fwq,1.2*fwq,fract(lq)))*smoothstep(8.,14.,dp)*(1.-smoothstep(160.,420.,dp))*esc*inD;   // from 8 px out (closer in the octaves are too narrow: they filled as bands)
     vec3 ec=mix(B,D,fract(floor(lq)*.382));
     cj+=ec*eln*(.3+.55*yMd+.45*uB1.y+.5*yHr+.6*uHit+.3*uB2.z)*(1.-smoothstep(.04,.2,dot(cj,vec3(.3,.5,.2))))*bl;}
    // v30: the jewels (see the loop): every pulled-back copy of the critical disc is a neon medallion on ink: a rim, a ring of beads
    // (circles round the circle), an inner ring and a pip, and from about 40 px an inversion-fold engraving between (orn, the
    // engine's ornament, as DALA62 engraves its gems). Each generation (orbit step mod 3) takes its own colour and its own band (bass,
    // mids, highs) and flares on that band's onsets; the kick lights the rims, the hats the beads.
    if(gH>.5){
      float jr=length(gW),jfw=max(pJ*gWd,1e-6),jpx=1./jfw,ja=atan(gW.y,gW.x+1e-9),K=6.+2.*floor(h2*3.);
      float jv=smoothstep(3.5,8.,jpx)*inD*smoothstep(.99,.9,rq0)*(1.-esc);
      float gj=mod(gHi+floor(yFs*.5),3.);vec3 gs=vec3(step(gj,.5),step(abs(gj-1.),.5),step(1.5,gj));
      vec3 jc=A*gs.x+B*gs.y+D*gs.z,jc2=B*gs.x+D*gs.y+A*gs.z;
      float jb=dot(gs,vec3(.8*uB1.y+.4*uB1.x+1.3*max(uO1.x,uO1.y),yMd+1.3*max(uO1.z,uO1.w),uB2.z+.6*uB2.w+1.3*max(uO2.y,uO2.z)));
      float jcv=clamp(.5-(jr-1.)/jfw,0.,1.);
      // every line about a pixel wide at any size (lines in jewel units smeared into filled rings on the mid-sized ones)
      float rimL=yLn(jr-.93,.6*jfw,jfw)*smoothstep(5.,9.,jpx);
      float in1=yLn(jr-.56,.5*jfw,jfw)*smoothstep(12.,20.,jpx);
      float o2=(fract(ja/TAU*K)-.5)*TAU/K;vec2 pv=jr*vec2(cos(o2),sin(o2))-vec2(.76,0.);
      float bd=yLn(length(pv)-.105,.5*jfw,jfw)*smoothstep(18.,30.,jpx)+clamp(.5-(length(pv)-.035)/jfw,0.,1.)*smoothstep(30.,45.,jpx);
      float jp=clamp(.5-(jr-.13)/jfw,0.,1.)*smoothstep(5.,10.,jpx);   // (the size is measured per pixel: a pip that grew on small ones filled wedges of large ones)
      float eng=0.;
      if(jpx>32.&&jr<.5){eng=orn(gW*2.4+vec2(.17,.31),jfw*2.4,sd*.37+gHi*.13)*smoothstep(.15,.22,jr)*smoothstep(.5,.44,jr)*smoothstep(32.,60.,jpx);}
      cj=cj*(1.-jcv*jv*smoothstep(3.,6.,jpx))+jv*(jc*(rimL*(1.3+1.5*jb+1.1*uKick+.6*uHit)+in1*(.8+1.2*yHr+.6*jb))
        +jc2*(bd*(.9+1.8*yHr+.8*uB2.w+.6*jb)+eng*(.45+.9*yMd+.6*jb))+mix(jc,jc2,.5)*jp*(1.+1.4*jb+.8*uKick))*(.8+.4*bl);
    }
    // inside the set: ink with crisp rings where the orbit passes a trap circle (one pixel wide at every depth), lit by the hats
    float trp=tr/pJ;
    cj+=(1.-esc)*C*(.4+.9*yHr)*exp(-trp*trp*2.)*smoothstep(.05,.02,pD);
    // v29: the zoomed design fades out toward the rim (it no longer ends inside the disc), where the rim's rows of dots take over
    col+=cj*useJ*smoothstep(.99,mix(.8,.93,isM),rq0);   // the medallion's flower fills its disc
  }
#ifdef HYPR_LARGE_ROUND_FACES
  if(useK>.001){
    // v29 nested star: dg spokes from a hub ring end in rings, and each ring holds the star again (turned half a sector, smaller),
    // generation after generation; the generations grow out one after another with yGr (the newest one's spokes extend from its
    // hub and its rings open), each line a pixel wide at every depth, ink between. Each generation takes its own colour and band;
    // the kick flashes the newest, the hats light the pips at the tips, the mids thicken the lines.
    float Nf=max(dg,5.),sec=TAU/Nf,kr=.5*sin(.5*sec),Rt0=.76-kr;
    vec2 w=yC(q,vec2(cos(.5*rt),sin(.5*rt)));
    float sc=1.,dl=9.,lv=0.,dt=9.,gN=0.,lvV=1.;
    for(int i=0;i<Y_NZ;i++){
      float gi=clamp(yGr+2.2-float(i),0.,1.);gi=gi*gi*(3.-2.*gi);
      // a generation only while its rings are a few pixels across, fading in as they grow (finer ones read as a flat fill); the first
      // always draws
      if(float(i)>.5&&(gi<.02||kr*sc<3.*p))break;
      float vi=max(smoothstep(3.,9.,kr*sc*gi/p),step(float(i),.5));
      float an=atan(w.y,w.x+1e-9);an=abs(mod(an+.5*sec,sec)-.5*sec);w=length(w)*vec2(cos(an),sin(an));
      float Rt=Rt0*gi,hub=.17;
      float ds=length(w-vec2(clamp(w.x,hub,max(Rt-kr*gi,hub)),0.));   // the spoke, from the hub ring to its tip ring
      float dr=abs(length(w-vec2(Rt,0.))-kr*gi);                       // the ring at the tip
      float dc=abs(length(w)-hub)+step(.5,float(i))*9.;                // the hub ring (the first generation's only)
      float dq=abs(length(w)-Rt)+9.*step(gi,.98);                       // a faint polygon circle through the tips once grown
      float d=min(min(ds,dr),min(dc,dq*1.6))*sc;
      lv=mix(lv,float(i),step(d,dl));lvV=mix(lvV,vi,step(d,dl));dl=min(dl,d);
      float tp=(length(w-vec2(Rt,0.))-.2*kr*gi)*sc;
      dt=min(dt,tp+9.*(1.-vi));
      gN=float(i)+gi;
      w=yC((w-vec2(Rt,0.))/kr,vec2(cos(.5*sec),sin(.5*sec)));sc*=kr;
    }
    float lvc=mod(lv+floor(sd+.5),3.);
    vec3 kc=mix(mix(A,B,step(.5,lvc)),D,step(1.5,lvc));
    float bK=mod(lv*3.+2.,8.),blk=.7+.9*yLv(int(bK))+1.8*yOn(int(bK));
    float newest=smoothstep(1.,0.,gN-1.-lv);   // the newest generation flashes on the kick
    float lnK=yLn(dl,.55*p*mw,p),glK=exp(-dl*dl/(p*p)*.35)*.12;   // a tight glow (a wide one summed into a flat fill)
    col+=kc*(lnK*(1.2+1.2*yMd+.6*uB1.x+1.2*(uB2.z+uB2.w))+glK)*lvV*blk*(1.+1.6*uKick*newest)*useK;
    col+=mix(kc,D,.5)*clamp(.5-dt/p,0.,1.)*(.7+2.4*yHr+.8*uB2.w)*useK;
  }
#endif
  if(useM>.001){
    vec3 Dk=yK(cid+1.+yFs,6.);Dk=Dk*(.25+.75*Dk);
    col+=yDes(q,p,dnD,dg,A,B,Dk,trust*sd+(cid-sd)+3.*yFam0,isM)*useM*smoothstep(1.,.975,rq0);   // (its shape from what is the same over the whole disc: a jewel's class can differ by sector)
  }
  // v29: the dot system in the disc, one dot per pixel (one call): in a dot medallion its centre dot (a ringed dot carrying a ring of
  // dots) or one of the ring of dg ringed dots round it; in every disc without children at its edge, the rows of ringed dots lining
  // the inside of the rim, each row half the size of the last toward the rim. The medallion's ring turns with the mids and its centre
  // dot swells with the bass; each rim row plays a band and light runs round the rows with the mids; the hats light the pips.
#ifdef HYPR_LARGE_ROUND_FACES
  if(useJ>.001){float Nd=max(dg,6.),an=atan(q.y,q.x+1e-9),aM=an/TAU*Nd-uM1[1].x*.15*rt+.5*mod(yFs,2.),j=floor(aM+.5),o=(aM-j)*TAU/Nd;
   // a medallion under about 26 px radius is just its centre dot, larger (its ring of dots would be specks)
   // inside a ring of children only the centre dot shows, grown to fill the middle (the flower in its ring of rings)
   float hk=step(.02,kidR),sm=max(step(rpx,26.),hk),aC=mix(.34,mix(.8,.47,hk),sm)*min(yPop(0.),1.25),aR=min(.2,.6*sin(PI/Nd)*.9);
   float di=.955-rq0,pt0=.085,ix=max(0.,-floor(log2(max(di/pt0,1e-8)))),pt=pt0*exp2(-ix),rr=.955-1.5*pt,Nm=2.*max(dg,3.);
   float cnt=Nm*max(1.,floor(TAU*rr/pt/Nm+.5)),t=(an/TAU+.5)*cnt+.5*mod(yFs,2.);   // the snare steps the rim rows half a place
   float inRim=step(.785,rq0)*step(0.,di)*(1.-sm)*(1.-isM*(1.-rv)),inC=max(step(rq0,.4),sm);
   vec2 xy=mix(mix(vec2(rq0*cos(o)-.6,rq0*sin(o)),q,inC),vec2((fract(t)-.5)*TAU*rr/cnt,rq0-rr),inRim);
   float ra=mix(mix(aR*yPop(j),aC,inC),.36*pt*yPop(floor(t)),inRim),kk=mix(mix(8.,Nd,inC),6.,inRim);
   float wD=inRim*useJ*smoothstep(1.,2.2,.72*pt/p)*smoothstep(.12,.05,kidR);   // v32: the medallion dots (the flowers) are gone; the rim rows line the Julia discs
   if(wD>.001){
     float tmD;vec4 dd=yDot(xy,ra,p,kk,tmD)*wD;tmD*=wD*mix(.4,.5,inRim);   // (round 2) a medallion's dots barely fill: linework
     // (6 Dec) the music's colour fill of the dots is about a fifth of what it was: small discs were filled coloured petals round a
     // heart (a craft flower); now every dot is circles drawn in light on ink (DALA62), and the rims pulse with the bass and the snare
     float bj=mix(mod(j*3.+5.,8.),mod(ix*2.+3.,8.),inRim),blj=.7+.8*yLv(int(bj))+1.8*yOn(int(bj));
     float chs=mix(1.,.55+.45*cos(TAU*(floor(t)/cnt*3.-uM1[1].x*.4)),inRim);
     vec3 rc=mix(mix(mix(B,D,mod(j+floor(uM1[1].x*1.5),2.)),A,inC),mix(B,A,mod(ix,2.)),inRim);   // the mids re-colour the ring as they turn it
     float gL=mix(1.2+1.6*yMd+.9*uKick*inC,1.+1.6*yMd,inRim)+1.8*yHr+1.5*uHit,gP=.7+2.4*yHr+.6*uB1.x+.8*uB1.y+.9*uKick+1.4*yMd+1.*uHit+1.3*uB2.z;
     vec3 rc2=mix(mix(A,B,inC),D,inRim);   // v30: the second hue of the dot's generations
     gL*=1.+.5*uKick+.4*uB1.y+.3*yMd+.4*uHit+.3*yHr+.2*uB2.z;gP*=1.+.4*uKick+.3*uB1.y+.3*uHit+.4*yHr;
     col=col*(1.-dd.x)+rc*tmD*yDF*mix(.22,.14,smoothstep(1.5,3.,ra/p))*(1.+.6*uB1.y+.4*uB1.x+1.1*uHit+.4*yMd+.3*uB2.z)+((rc*dd.y+rc2*dd.w)*(gL+2.2*(uB2.z+uB2.w)+1.2*uKick)*(1.+.6*uB1.x+.6*uB1.y+1.*uHit)*mix(1.,blj,1.-inC)*chs+mix(rc,D,.5)*dd.z*(gP+1.2*uB2.w));
   }}
#endif
  col=col*lit;
  col=mix(col,lc,ln);
  return col;
}
// agate: a slice through a banded nodule. Each band is one frequency band (the rind is the sub, the heart the air), and the
// hollow at the heart is lined with crystals that glitter with the hats
// the banded body of the agate at q; d = the distance field the bands follow
vec3 yAgC(vec2 q,float n,vec3 tint,float sd,float pq,out float d){
  // qs: the position wound n times round the centre and mirrored, so the banding has the symmetry of the tile and no seams
  float r=length(q),a=atan(q.y,q.x),ca=cos(a*n),c2=cos(2.*a*n);vec2 qs=r*vec2(ca,c2)*.42+vec2(r*.9,0.)+sd;
  float wob=.09*ca*sin(sd*5.)+.04*c2*cos(sd*3.)+.2*(vnoise(qs*2.6)-.5);
#if HD>=2
  // detail range: finer and finer folds in the banding, one octave per two steps of the count of the tier
  {float am=.05,fq=6.;for(int i=yZ;i<yZ+Y_NBH/2;i++){wob+=am*(vnoise(qs*fq+float(i-yZ)*7.)-.5);am*=.55;fq*=2.1;}}
#endif
  d=r+wob*(.35+.65*r);float b=d*17.-uKick,bi=floor(b),bf=b-bi,h=h21(vec2(bi,sd)),h2=fract(h*7.31);
  int bnd=int(clamp(7.-bi*.47,0.,7.));
  vec3 tb=tint*(.3+.7*tint);
  vec3 c0=mix(tb*(.16+.84*h*h),tb.gbr*(.85+.3*h2),step(.8,h));   // v20b: the accent bands are a second saturated hue, not milk
  c0=mix(c0,mix(tb*tb,tb.brg,.25)*.16,step(h,.16));
  float fine=1.+.3*sin(b*TAU*4.)*smoothstep(.03,.01,pq);
#if HD>=2
  fine*=1.+.12*sin(b*TAU*17.+wob*30.)*smoothstep(.006,.002,pq);
#endif
  return c0*(.45+.55*smoothstep(0.,.12,bf)*smoothstep(1.,.85,bf))*fine*(.75+1.1*yLv(bnd)+2.2*yOn(bnd)+.7*uKick+step(.5,h)*(2.2*sqrt(yHt)+.8*yFl))
    +mix(tint,vec3(1),.7)*step(.7,h21(vec2(bi,mod(floor(a/TAU*n*8.),8.))+sd+floor(uTime*5.)))*step(bf,.3)*smoothstep(.04,.015,pq)*(3.2*yHt+yFl);
}
vec3 yAgate(vec2 q,float n,vec3 tint,float pq,vec2 tl,vec2 Dv){
  float sd=tint.r*17.+tint.g*29.+tint.b*5.+yKx*3.7,d;
  vec3 col=yAgC(q,n,tint,sd,pq,d);
#if HD>=2
  // detail range: the slice is translucent. The banding is seen through its depth: layers (bounces x wavelengths of the tier) lie
  // one behind the other, shifted by the tilt and the lamp, and deeper layers are dimmer
  {vec2 off=(yC(vec2(cos(uM1[0].x),sin(uM1[0].x)),Dv)*.5-tl*3.)*.03;int NT=Y_NBH*Y_SPC*3/2;vec3 ac=col*(float(NT)*.55);float aw=float(NT)*.55,d2;
    for(int j=yZ;j<yZ+NT;j++){float t=(float(j-yZ)+1.)/float(NT),w=.7*(1.-.8*t);ac+=yAgC(q+off*t*ySym,n,tint,sd,pq,d2)*w;aw+=w;}
   col=ac/aw;}
#endif
  vec2 cp=vec2(length(q)*15.,atan(q.y,q.x)/TAU*n*2.),g=floor(cp),gf=fract(cp)-.5;float gh=h21(vec2(g.x,mod(g.y,2.))+sd),tw=step(.55,fract(gh*9.7+floor(uTime*3.+gh*5.)*.37));
  vec3 dz=mix(tint*.2,tint*1.2+.12,gh)*(.3+.5*fract(gh*3.3)+tw*(1.6*yHt+.6*yFl+.8*uB2.w))*(.55+.9*smoothstep(.5,.1,max(abs(gf.x)+.6*abs(gf.y),abs(gf.y))));
  col=mix(col,dz,smoothstep(.25,.19,d));
  vec3 Rr=reflect(vec3(tl,-1.),normalize(vec3(-q*.18,1.)));
  return col*(1.+.25*smoothstep(.6,1.,dot(Rr,normalize(vec3(.42,.3,.86)))))+vec3(1)*smoothstep(.985,.999,dot(Rr,normalize(vec3(.42,.3,.86))))*.5;
}
vec3 yStone(vec2 q,float n,float rt,vec3 tint,float pq,vec2 tl,vec2 Dv,float opening){
  // stone kinds drawn here: 0 faceted (ray traced), 1 black opal, 4 agate (2 and 3 are the fractal fills, 5 and 6 mixed sets:
  // resolved by the caller, which sets ySK to the kind of this tile)
  int sk=ySK;
  if(sk==1){
#if HD>=2
    // detail range: the opal has depth. Its play of colour is gathered from layers through the dome (samples x wavelengths x 9
    // of the tier), each with its own parallax and its own place inside the pixel
    vec3 ro=vec3(0);int NT=Y_SS*Y_SPC*9;
    for(int j=yZ;j<yZ+NT;j++){float h=float(j-yZ)+.5,t=h/float(NT);
      ro+=yOpal(q+(pq<.3?pq*vec2(fract(h*.7548)-.5,fract(h*.5698)-.5):vec2(0))+tl*.3*t,tint,pq,tl,Dv)*(1.-.5*t);}
    return ro/(float(NT)*.75);
#else
    return yOpal(q,tint,pq,tl,Dv);
#endif
  }
  if(sk>1){
    vec3 r2=vec3(0);ySpk=0.;
#if HD>=2
    for(int ss=yZ;ss<yZ+Y_SS;ss++){
      float h=float(ss-yZ)+.5;vec2 jq=q+(pq<.3?pq*vec2(fract(h*.7548)-.5,fract(h*.5698)-.5):vec2(0));
      r2+=yAgate(jq,n,tint,pq,tl,Dv);
    }
    r2/=float(Y_SS);
#else
    r2=yAgate(q,n,tint,pq,tl,Dv);
#endif
    ySpk=1.;return r2*1.3/max(max(r2.r,max(r2.g,r2.b)),1.3);
  }
  vec3 A=-log(clamp(tint,.04,1.))*(.42+.3*smoothstep(.5,0.,dot(tint,vec3(.33)))),r=vec3(0);
#if HD>=2
  vec3 ws=vec3(0);
  for(int ss=yZ;ss<yZ+Y_SS;ss++){
    float h=float(ss-yZ)+.5;vec2 jq=q+(pq<.3?pq*vec2(fract(h*.7548)-.5,fract(h*.5698)-.5):vec2(0));
    for(int i=yZ;i<yZ+Y_SPC;i++){
      float t=(float(i-yZ)+.5)/float(Y_SPC);
      vec3 wl=clamp(1.-abs(vec3(.17,.5,.83)-t)*3.,0.,1.);
      r+=yTrace(jq,n,rt,A,tint,pq,tl,Dv,1.72+.06*t)*wl;ws+=wl;
    }
  }
  r/=max(ws,vec3(.01));
#elif HD>=2
  for(int ss=yZ;ss<yZ+Y_SS;ss++){
    float h=float(ss-yZ)+.5;
    r+=yTrace(q+(pq<.3?pq*vec2(fract(h*.7548)-.5,fract(h*.5698)-.5):vec2(0)),n,rt,A,tint,pq,tl,Dv,1.75);
  }
  r/=float(Y_SS);
#else
  r=yTrace(q,n,rt,A,tint,pq,tl,Dv,1.75);
#endif
  vec3 sm=tint*(.48+.76*yJl+1.02*uB2.z+.84*uB2.w)*(.74+.37*step(0.,sin(atan(q.y,q.x)*n+rt)))+tint*yFl*.5;
  // A short reflection follows the lip of the cut. Leave the interior to the traced facets.
  vec2 lip=abs(q);
  float edge=smoothstep(.57,1.,length(q));
  float cut=max(max(lip.x,lip.y),.735*(lip.x+lip.y));
  float sheen=yLn(cut-.52,.032,pq)*(1.-smoothstep(-.25,.2,q.x+.75*q.y));
  float stratum=.5+.5*cos((q.y+.24*q.x+.042*sin(q.x*7.))*24.);
  float inclusion=smoothstep(.76,.98,stratum)*(1.-smoothstep(.025,.092,pq))*(1.-edge);
  r*=1.-.13*inclusion;
  sm+=tint*inclusion*(.035+.13*uB1.w);
  sm+=mix(tint,yQ6,.26)*(.3+.4*uKick)*sheen;
  float weight=max(r.r,max(r.g,r.b));
  r*=1./max(weight*.83,1.);
  r=mix(r*.79+sm*.22,sm*.56,.38*edge)+mix(tint,yQ6,.22)*sheen*(.08+.38*uB2.z+.62*yHt);
  // Keep the cut readable when an opening wipe exposes a single bright face.
  if(opening>0.){
    float a=fract((atan(q.y,q.x+1e-8)-rt)*n/TAU+.5);
    float bevel=abs(a-.5)*2.,crown=length(q)*(.8+.2*bevel);
    float cutPlane=.30+.55*abs(bevel-smoothstep(.55-pq,.55+pq,crown));
    float lip=yLn(crown-.55,.02,pq);
    r=mix(r,(r*.19+tint*.18)*cutPlane+mix(tint,yQ6,.17)*lip*(.17+.22*uKick+.29*yHt),opening);
  }
  return r;
}

// v29: the room a face dot centred at zc (tile frame) has: how far its centre lies from every line of the web (the tile edges with
// their grout, the face outlines, the straps); below 0 where the centre falls in the mandala's own face. One call site.
float yRoom(vec2 zc,int motif,float style,vec4 G,float sv,float inR,float mp,float grout,float ign){
  float a=G.x,cd=G.y,cr=G.z,mm=G.w;
  vec2 ea=vec2(cos(a),sin(a)),zz=vec2(zc.x,abs(zc.y));
  zz=mix(zz,2.*dot(zz,ea)*ea-zz,step(0.,ea.x*zz.y-ea.y*zz.x));   // past the mirror at angle a: reflect back
  float dEc=abs(yGeo(zz,vec2(cd,0),cr))-1.3*grout+9.*ign;
  // star strapwork (motif 1): clear of the straps, and not in the central star
  float tt0=.6+.06*style;vec2 P0=vec2(mm,0.),nr=vec2(cos(tt0),sin(tt0));float tt=(1.-mm*mm)/(2.*mm*nr.x);
  vec2 cP=P0+tt*nr;float rP=abs(tt);
  float dP=yGeo(zz,cP,rP),dM=yGeo(zz,yJ(cP),rP),dS=yGeo(yC(vec2(cos(2.*a),sin(2.*a)),yJ(zz)),cP,rP);
  float rS=mix(-1.,min(min(abs(dP),abs(dM)),abs(dS))-.105*inR,step(.5,step(dP,0.)+step(dM,0.)));
  // Wythoff faces (motifs 0, 3): outside the centre face (the mandala's), clear of the face outlines
  float ws=mod(mp,1024.)/1023.;vec2 ce=vec2(cd,0);
  vec2 W=(ce+cr*normalize(mix(vec2(-1,0),sv*ea-ce,ws)))*(1.-floor(mp/1024.)/1023.);
  float ww=dot(W,W)+1.,g1=ww/(2.*W.x),g2=ww/(2.*dot(W,ea)),q1=sqrt(max(g1*g1-1.,0.)),q2=sqrt(max(g2*g2-1.,0.));
  vec2 c3=vec2(1./cd,(ww*.5-W.x/cd)/max(W.y,1e-4));float r3=sqrt(max(dot(c3,c3)-1.,0.));
  float d1=yGeo(zz,vec2(g1,0),q1),d2=yGeo(zz,g2*ea,q2),d3=yGeo(zz,c3,r3);
  float rW=min(max(-d1,-d2),abs(d3))-.012*inR;
  return min(mix(rW,rS,float(motif==1)),dEc);
}
float yRimPx,yRimRel,yDim,yCam,yLoad;vec3 yGlow;
// v33: a tile face filled edge to edge. The ray from the tile centre along u (folded into the half sector) meets the curve lying b
// inside the geodesic circle (c, r) (|c|^2 - r^2 = 1; b in yGeo's units) at t: returns (t, dt/dangle), or t = 9 if it misses
vec2 yRay(vec2 u,vec2 c,float r,float b){
  float uc=dot(u,c),br=b*r,ds=uc*uc-1.+br*br,sq=sqrt(max(ds,1e-9));
  return mix(vec2(9.,0.),vec2(uc-sq,(1.-uc/sq)*(u.x*c.y-u.y*c.x))/(1.+br),step(0.,uc)*step(0.,ds));
}
// Only the radius and slope on the current ray enter the band footprint.
// The shape selector needs just the sign of yTr, so skip the extra corner rays.
vec2 yFace(vec2 zz,vec2 c1,float r1,vec2 c2,float r2,float b){
  vec2 u=yN(zz+vec2(1e-7,0.));
  vec2 A1=yRay(u,c1,r1,b),A2=yRay(u,c2,r2,b),At=A1.x<A2.x?A1:A2;
  return vec2(At.x,abs(At.y)/max(At.x,1e-6));
}
vec3 yRender(vec2 p,float px,vec4 meta,vec4 cam,vec2 rr,float opening){
  int i0=int(meta.x+.5),i1=int(meta.y+.5);
  int P=i0&15,Q=(i0>>4)&15,motif=(i0>>8)&3,md=(i0>>11)&3;
  int m=i1&15,x0=(i1>>4)&15,ordR=max((i1>>8)&15,1),style=(i1>>12)&15,mo=(i1>>16)&1,vw=(i1>>17)&3;ySK=(i1>>19)&7;
  // Reserve space for the lights when the mix is loud. The dome packs several
  // rows into a few pixels even in quiet passages, so always protect its ink.
  yLoad=max(float(vw==2),smoothstep(.025,.43,uLevel));
  yDs=float((i0>>21)&7)+8.*float((i1>>22)&3);
  int fl=int(uP5.w+.5),dk=fl>>10;yFs=float(fl&1023);
  yQ6=yPc(uM2[2].x);yQ7=vec3(float(dk>>8),float((dk>>4)&15),float(dk&15))*.004;
  float th=uM1[0].y;
  vec4 G=yGeom(float(P),float(Q));
  float inR=2.*yAth(G.w);
  // the cathedral's macro tiling {PA,QA} (eight families)
  vec4 GA=yGeom(float((i0>>13)&15),float((i0>>17)&15));
  float iA=2.*yAth(GA.w),rhoA=yTh(.44*iA),rhoV=mo==1?ySv(GA):rhoA;
  float inRM=iA,rho=mo==1?rhoV:yTh(.4675*iA);
  float mir=0.;yDim=0.;yRimRel=9.;yCam=1e5;yJl=.45+.3*uB1.x;
  vec2 z,Dr=vec2(1,0),w;float ph;int lev=0;
  float zf=1./(px*uRes.y);
  if(vw==1){
    // tunnel: the band wrapped round the view axis (conformal log-polar). Four mirrored sectors; the band's two limit lines are
    // the spokes, and following the band is flying down the shaft
    float N=4.,c=N*.5,r0=max(length(p),1e-5);
    w=vec2(-c*log(r0),-c*atan(p.y,p.x));
    float pw=px*c/r0;
    float j=floor(w.y/PI+.5);w.y-=j*PI;
    mir=mod(j,2.);w.y*=1.-2.*mir;
    yRimPx=(abs(w.y)-1.5707963)/pw;
    w.x=clamp(w.x,-40.,40.);
    z=vec2(sinh(w.x),sin(w.y))/(cosh(w.x)+cos(w.y));ph=pw/max(cos(w.y),1e-7);
    Dr=yC(yN(vec2(1,0)-yC(z,z)),-yN(yJ(p)));
  }else if(md==2){
    // band model. Zooming out bends the frieze with a Mobius map (every horizontal line becomes a circle through one
    // point below), so the band becomes a circular frieze inside nested mirrored circular friezes, all touching there
    float kb=.075*smoothstep(1.,.2,zf);
    vec2 zt=p*3.653,g=vec2(1.+kb*zt.y,-kb*zt.x);
    w=yD(zt,g);
    float pw=px*3.653/max(dot(g,g),1e-6);
    float j=floor(w.y/PI+.5);w.y-=j*PI;
    mir=mod(j,2.);w.y*=1.-2.*mir;
    yDim=abs(j);yRimPx=(abs(w.y)-1.5707963)/pw;
    w.x=clamp(w.x,-40.,40.);
    z=vec2(sinh(w.x),sin(w.y))/(cosh(w.x)+cos(w.y));ph=pw/max(cos(w.y),1e-7);
    Dr=yC(yN(vec2(1,0)-yC(z,z)),yN(yJ(yC(g,g))));
  }else if(md==3){
    // half-plane cathedral: the horizon is the bottom of a huge disk (radius Rs on screen); zooming out shrinks the disk
    // until the whole rose window shows. T moves the screen centre to the disk centre for the camera.
    float Rs=.5*pow(max(zf,.05)/.15,2.6),Rp=Rs/zf,yhp=(-.36-.09*clamp((1.-zf)/.85,0.,1.))/zf;
    vec2 u=(p-vec2(0.,yhp+Rp))/Rp,u0=vec2(0.,-1.-yhp/Rp);
    float uu=dot(u,u);
    yRimPx=(sqrt(uu)-1.)*Rp/px;
    mir=step(1.,uu);yDim=mir;u/=max(uu,1.);
    vec2 g=vec2(1,0)-yC(yJ(u0),u);
    z=yD(u-u0,g);ph=2.*px/Rp/max(uu,1.)/max(1.-dot(u,u),1e-7);
    Dr=yN(yJ(yC(g,g)));
  }else{
    // jewel cathedral: three macro levels; each macro tile holds a round jewel, the next level down
    float Rt=(md==0?.3:.46)/(rhoV*rhoV*rhoV);
    z=p/Rt;float q2=dot(z,z);
    if(vw==2){
      // the dome: the ray from the floor centre, elevated view, reaches the hemisphere model of the plane; stereographically that
      // is the disk. Below the horizon the same ceiling is seen in the polished floor.
      // v20: pulled back, the dome used to smear into radial streaks toward the horizon; most of a pull-back is now taken out again
      vec2 pd=p*pow(min(zf,1.),.62);pd=pd/(1.+.75*length(pd));
      vec3 rd=normalize(vec3(pd.x,pd.y*.74+.67,.74-pd.y*.67));
      float hor=rd.z;mir=step(hor,0.);yDim=mir*.75;
      z=rd.xy/(1.+abs(hor));
      px=max(length(dFdx(z)),length(dFdy(z)));
      Rt=1.;q2=dot(z,z);
      Dr=yN(dFdx(z));
    }
    if(q2>1.){z/=q2;px/=q2;mir=1.;yDim=.7;q2=1./q2;}
    q2=min(q2,.999);
    ph=2.*px/Rt/(1.-q2);lev=q2>.998?9:3;
    yRimPx=(sqrt(q2)-1.)/(ph*(1.-q2)*.5);
    vec2 cl=vec2(cos(th*.35+2.1),sin(th*.35+2.1));
    z=yC(z,cl);Dr=yC(Dr,cl);
  }
  // one fold loop: macro levels (enter a jewel = next level), then the micro tiling (colour word kept as a stack)
  vec4 FG=lev>0?GA:G;
  // tp: a tracked point - the macro origin while in the cathedral, then the screen centre (camera space) in the tiling
  vec2 tp=vec2(0);
  int n=0,nM=0,n1=0,n2=0,wa=0,wb=0,wc=0;
  int nMax=int(min(30.,20.+6.*uDetail));
  bool cam0=lev==0;float kind=3.;
  // a single exit at the top: kind leaves 3 when a result is found, lev jumps to 9 when the fold gives up
  for(int i=0;i<64;i++){
    if(lev>8||kind!=3.)break;
    if(cam0){
      // entering the micro tiling: apply the camera (an SU(1,1) Mobius map)
      cam0=false;
      if(ph>1.6*inR)kind=4.;
      vec2 dq=yC(yJ(cam.zw),z)+yJ(cam.xy);
      z=yD(yC(cam.xy,z)+cam.zw,dq);Dr=yC(Dr,yN(yJ(yC(dq,dq))));
      tp=yD(cam.zw,yJ(cam.xy));
      FG=G;n=0;wa=0;wb=0;wc=0;
    }else if(lev>0&&(ph>1.3*inRM||nM>14))lev=9;
    else{
      float fk=1.+FG.w*FG.w;
      float k=floor(atan(z.y,z.x)/(2.*FG.x)+.5);
      vec2 e=vec2(cos(2.*FG.x*k),-sin(2.*FG.x*k));
      z=yC(z,e);Dr=yC(Dr,e);tp=yC(tp,e);
      vec2 dz=z-vec2(FG.y,0);
      float pk=floor(PI/FG.x+.5);int km=int(mod(k,pk<8.5?pk:float(ordR))+.5);   // (v33) reduce by p (R^p is the identity in every colouring): split tiles came from the ordR reduction
      if(dot(dz,dz)>=FG.z*FG.z){
        float r=length(z),ez=ph*(1.-r*r)*.5;
        vec2 zb=vec2(z.x,abs(z.y)),vtb=ySv(FG)*vec2(cos(FG.x),sin(FG.x)),ub=yD(zb-vtb,vec2(1,0)-yC(yJ(vtb),zb));
        bool inB=mo==1&&dot(ub,ub)<yTh(.11*iA)*yTh(.11*iA);
        if(lev==0)kind=0.;
        else if(mo==1?inB:r>=rho){kind=2.;yRimPx=(r-rho)/ez;yRimRel=(r-rho)/rho;}
        else{
          // enter the jewel, oriented so that the way home (the macro origin) points down
          if(mo==1){yCam=min(yCam,(yGeo(z,vec2(FG.y,0),FG.z)-.016*iA)/ph);}
          vec2 rt=mix(yC(yJ(yN(tp)),vec2(0,-1)),yJ(e),float(nM==0));
          int l3=int(lev==3);n2=n2*(1-l3)+nM*(l3+2*int(lev==2));n1+=(nM-n1)*int(lev==1);
          z=yC(z,rt)/rho;Dr=yC(Dr,rt);
          // a jewel only a few pixels across stays a crisp faceted gem (kind 5) instead of melting into a glow
          kind=rho<8.*ez?5.:3.;
          ph=2.*ez/rho/max(1.-dot(z,z),1e-6);
          lev--;nM=0;tp=vec2(0);
          float tl=mix(th*float(lev),.9-.6*th,float(lev==2));vec2 cl=vec2(cos(tl),sin(tl));
          z=yC(z,cl);Dr=yC(Dr,cl);
          cam0=lev==0;yRimPx=(length(z)-1.)/(ph*(1.-dot(z,z))*.5);
        }
      }else if(lev==0&&n>=nMax)lev=9;
      else{
        vec2 dn=vec2(fk,0)-2.*FG.w*z;
        Dr=yN(yC(Dr,-yJ(yC(dn,dn))));
        z=yD(vec2(2.*FG.w,0)-fk*z,dn);
        tp=yD(vec2(2.*FG.w,0)-fk*tp,vec2(fk,0)-2.*FG.w*tp);nM++;
        wc=(wc<<3)|((wb>>27)&7);wb=((wb<<3)&0x3fffffff)|((wa>>27)&7);wa=((wa<<3)&0x3fffffff)|km;
        n++;
      }
    }
  }
  vec3 deep=yQ7,acc=mix(yQ6,yQ6.yzx,uB2.z*.15);
  // jewel spectrum: the main jewel plays the sub, each ring of jewels outward plays a higher band
  int bi=min(kind>1.5&&kind<2.5?nM+(lev==1?0:3*(3-lev)):n1+3*n2,7);
  if(md<2)yJl=bi==0?uB1.x:(bi==1?uB1.y:clamp(spec(.08+.12*float(bi))*1.4,0.,1.));
  int jg=md<2?n1+2*n2:0;
  float lod=kind<.5?ph/inR:9.;
  // limit glow: tiles smaller than a few pixels melt into the luminous boundary
  float glowK=smoothstep(.7,2.4,lod),onJ=yOn(bi);
  float fm=float(max(m,1));vec3 jc=yK(float(jg),fm);
  vec3 glowC=mix(jc*(.3+.7*jc)*1.1,acc,.04+.1*uB2.w)*(.55+.6*yJl)*(1.+.5*uKick+.2*min(uDrop,1.));
  yGlow=glowC*(1.+1.5*onJ);
  vec3 col=glowC*(kind>3.5?1.:.35)*(1.-.5*min(yDim,1.));
  float gM=0.,gN=8.,gRt=0.,gPq=1.,gG=1.,gFr=0.,gMat=-1.,gFam=-1.;vec2 gQ=vec2(0),gTl=vec2(0);vec3 gT=vec3(.5),gF=vec3(0);
  // v27: a jewel whose tiling is too fine to draw is a fractal disc (it was a plain glowing disc with a cut-stone crown)
  if(kind>3.5&&kind<4.5){
    gM=1.;gQ=z/.985;gN=8.;gT=jc;gPq=ph*max(1.-dot(z,z),.02)*.5/.985;yCpx=ph*.5/.985;yFam0=1.;gFr=1.;gRt=uM1[1].x*.3;yKx=float(jg);
    gG=.85+.6*yJl+.5*uKick+.3*uHit;
  }
  float la=uM1[0].x,kick=sqrt(max(uKick,0.));
  vec2 Ls=vec2(cos(la),sin(la)*(1.-2.*mir));
  vec3 L=normalize(vec3(yC(Ls,yN(Dr))*.85,.62)),Hv=normalize(L+vec3(0,0,1));
  // the stone is ray traced at one call site below: each branch only says what to draw there
  vec3 base=vec3(0),alt=vec3(0),cO=vec3(0),vertexLight=vec3(0);
  float dl=0.,dsh=1.,mg=0.,es=0.,onb=0.,ring=0.,dC=0.,dE=0.,dV=0.,lp=ph,grout=0.,hat=0.,band=0.,de=0.,fC=0.,fR=1.,b1=0.,df=0.,sp=0.,recess=0.,vg=0.,vertexDrive=0.;
  if(kind>1.5&&kind<2.5){
    // macro tracery between the jewels: dark stone glowing in the jewel colour (luminance-balanced), a neon rib along
    // the macro edges (bass, kick, highs), a lit bezel set with pearls (air), and a rosette roundel at every vertex
    vec3 c1=yK(float(jg+nM)+floor(yFs*.5),fm);c1*=.3/(.1+dot(c1,vec3(.2126,.7152,.0722)));
    float r=length(z),rJ=(mo==1?.88:.935)*inRM,dJ=2.*yAth(r)-rJ,dE2=yGeo(z,vec2(FG.y,0),FG.z),bz=.055*inRM,bu=clamp(dJ/bz,0.,1.),pr=4.*bu*(1.-bu);
    float lt=.5+.5*dot(z/max(r,1e-6),vec2(cos(la),sin(la)));
    col=deep*2.+c1*.17*exp(-dJ/(.2*inRM));
    // gold lace in the spandrels between the jewels (rows of beaded arcs round each jewel; denser at the higher tiers)
    float lW=.09*inRM,lR=abs(mod(dJ+.5*lW,lW)-.5*lW);
    float lc=yLn(lR,.009*inRM*(1.+.8*yMd),ph)*step(.11*inRM,dJ);
#if HD>=1
    float spk=abs(fract(atan(z.y,z.x)/(2.*FG.x)*14.+.5)-.5);lc+=yLn(spk*FG.x*.5*min(1.,r/max(rho,.01)),.006*inRM,ph)*smoothstep(.05,.2,dJ/inRM);
#endif
    col+=mix(mix(acc,c1,.75),c1.gbr,uHit)*lc*(.45+1.12*uB2.x+.7*uKick+.30*max(yJl-.45,0.)+1.4*uHit+1.4*yMd);   // v28: the snare flashes the spandrel lace in a second hue
    col+=mix(acc,c1,.7)*yLn(dE2,.0045*inRM,ph)*(.25+1.2*uB1.y+1.2*kick+.8*uO2.z+1.2*yMd);
    // Dyadic bead courses. The largest row is set away from the bezel; both
    // its radius and radial pitch halve at each step towards the populated pane.
    // Logarithmic lookup costs one row evaluation at any magnification.
    float di=abs(dJ),pitch0=.076*inRM;
    col=mix(col,mix(acc,c1,.75)*(.56+.42*lt),yLn(dJ,.0055*inRM,ph));
    // v29: one course of larger dots further out in the spandrel (the owner: more of the dot system, all in)
    if(dJ>0.&&di<4.*pitch0&&ph<pitch0){
      float ix=max(-1.,-floor(log2(max(di/pitch0,1.e-8))));
      float pitch=pitch0*exp2(-ix),radius=.37*pitch,diamPx=2.*radius/ph;
      if(diamPx>.63){
        // An integer pitch count across a fundamental sector closes the row at
        // the fold seam. Circumference changes as the course approaches the bezel.
        float circumference=2.*FG.x*sinh(rJ+1.5*pitch);
        float count=max(1.,floor(circumference/pitch+.5)),along=circumference/count;
        float ang=atan(z.y,z.x)/(2.*FG.x)+.5,stagger=.5*mod(ix,2.);
        radius*=min(yPop(floor(ang*count+stagger)),1.3);   // v29b: the kick pops the course in a wave
        vec2 xy=vec2((fract(ang*count+stagger)-.5)*along,di-1.5*pitch);
        float sd=length(xy)-radius,cover=clamp(.5-sd/ph,0.,1.);
        // Preserve the area of the last roughly one-pixel bead. Subpixel rows
        // vanish continuously into the dark ground, never into a coloured band.
        // Keep a whole dot in the open space between ribs. Testing the center once
        // per dot avoids a semicircle when the two pane borders approach each other.
        float dotAngle=((floor(ang*count+stagger)+.5-stagger)/count-.5)*2.*FG.x;
        float dotR=yTh(.5*(rJ+1.5*pitch));
        vec2 dotCenter=dotR*vec2(cos(dotAngle),sin(dotAngle));
        float room=yGeo(dotCenter,vec2(FG.y,0.),FG.z)-radius;
        float vis=smoothstep(.64,1.18,diamPx)*smoothstep(.005*inRM,.005*inRM+max(.6*ph,.16*radius),room);
        float nx=xy.x/max(radius,ph*.5),ny=xy.y/max(radius,ph*.5);
        float key=clamp(.58-.21*nx+.34*ny,0.,1.);
        vec3 bead=mix(mix(acc,c1,.65),mix(c1,c1.gbr,.43),.43+.35*cos(ix*1.72+la));   // (v33) mostly the jewel's own colour: the accent (often lavender) led the far views   // v28: the second tone is the neon accent (was a pale glass highlight)
        // v27: large dots are neon rings round a bright pip on a dark disc (no glassy highlight: less "bedazzled"); small ones
        // stay plain coloured dots
        // v29: the large ones are dots that carry dots: their ring breaks into a ring of small ringed dots (yDot), which get pips of
        // their own as they grow; the hats light the pips
        float big=smoothstep(4.,8.,diamPx);vec4 dd=yDot0(xy,radius,ph,8.);
        col=mix(col,mix(bead*(.52+.5*key+.21*yJl+.35*yMd+.32*uB1.x),bead*(.04+yDF*mix(1.,.1,smoothstep(1.5,4.,radius/ph))),big),vis*cover);
        col+=mix(mix(bead,c1,dd.w/max(dd.y+dd.w,1e-4)),bead.gbr,uHit)*((1.5+.8*yJl+.8*uKick+2.*uHit+1.8*yMd+1.3*(uB2.z+uB2.w)+1.8*yHr)*(dd.y+dd.w*.9)+(1.3+.6*yJl+2.4*yHr+.8*uKick+1.*uB2.w+1.2*uB2.z+1.2*yMd)*dd.z)*vis*big;
      }
    }
    // The vertex brooch: a cut rosette in a halo of smaller stones, on dark enamel.
    float sv=ySv(FG),cq=FG.y*sin(FG.x)/FG.z,sq=sqrt(max(1.-cq*cq,1e-4));
    vec2 vt=sv*vec2(cos(FG.x),sin(FG.x)),zz=vec2(z.x,abs(z.y));
    vec2 u=yC(yD(zz-vt,vec2(1,0)-yC(yJ(vt),zz)),-yJ(vt)/sv);
    float Ru=mo==1?yTh(.11*inRM):yTh(.36*(2.*yAth(sv)-rJ));
    float uu=length(u),tv=uu/Ru,pv=ph*max(1.-uu*uu,.02)*.5/Ru;
    float wk=clamp((1.01-tv)/pv+.5,0.,1.)*smoothstep(1.5,4.,Ru*2./ph);
    if(wk>.001){
      float rl=lev==3?uB1.w:(lev==2?uB2.x:uB2.y),ro=yOn(6-lev);
      float drive=.74+.65*rl+.78*kick+.45*uHit;
      vec3 cv=mix(jc.gbr,acc,.14),gold=mix(acc,vec3(1.,.86,.55),.25);
      vec3 ink=deep*.95+cv*.034,rc=ink;
      float Aw=asin(sq),tht=asin(clamp(abs(u.y)/max(uu,1e-6),0.,sq));
      float ns=max(floor(Aw*.7/.25+.5),1.),cs=tht/Aw*ns;

      // A cut shoulder with a dark keyline and lozenges incised in the metal.
      float shoulder=clamp(.5+(tv-.874)/pv,0.,1.);
      float groove=yLn(tv-.905,.012,pv)+yLn(tv-.972,.011,pv);
      float tooth=abs(fract(cs*3.)-.5)*Aw/ns*.31;
      float cut=clamp(.5+(.027-tooth-abs(tv-.939))/pv,0.,1.);
      // v27: the shoulder is dark with its grooves and lozenges drawn in neon (it was gold metal)
      vec3 metal=ink*1.6+cv*.05;
      rc=mix(rc,mix(metal,cv*(1.3+.8*rl+1.2*kick),clamp(groove*.9+cut*.7,0.,1.)),shoulder);

      // v27: inside the shoulder, a fractal medallion (it was a ring of cut stones round a star: "a circle with the circles around
      // it", bland). Packed discs in gold cloisonne with the symmetry of the vertex (N a multiple of its fold, every level
      // mirror-symmetric), so the pieces drawn from each side of the fold meet. Its level's band and the kick drive it.
      float NQ=float((i0>>17)&15);NQ*=NQ<5.5?2.:1.;
      rc=mix(rc,cv*(1.2+.6*rl+.8*kick),yLn(tv-.87,.009,pv));
      gM=wk*clamp(.5+(.862-tv)/pv,0.,1.);gQ=u/(Ru*.862);gN=NQ;gRt=0.;gT=mix(jc,cv,.3);gPq=pv/.862;yCpx=gPq/max(1.-uu*uu,.02);yFam0=float(lev);gFr=1.;gMat=1.;gFam=mod(float(lev+jg),3.);
      yKx=float(jg+2*lev);gG=drive;gF=mix(jc,acc,.23)*ro*.7*(yLn(tv-.3,.012,pv)+yLn(tv-.19,.009,pv));   // (round 2) the onset flash is two fine rings (it was a filled
      // yellow disc: the heart of a craft flower)
      col=mix(col,rc,wk);
    }
  }else if(kind<.5){
    int Hp=int(meta.z+.5),Rp=int(meta.w+.5),R2=int(rr.x+.5),R4=int(rr.y+.5);
    // replay the fold word (newest step first) through the colouring
    int x=x0;
    for(int j=0;j<30;j++){
      if(j>=n)break;
      int km=wa&7;wa=(wa>>3)|((wb&7)<<27);wb=(wb>>3)|((wc&7)<<27);wc>>=3;
      x=yRk(yOct(Hp,x),km,Rp,R2,R4);
    }
    float a=G.x,cd=G.y,cr=G.z,mm=G.w,sv=ySv(G);
    dl=2.*yAth(length(tp));
    // snare: the colour classes step on by one, tile by tile, in a wave running out from the centre
    float fR2=mod(uM1[2].y,64.);
    int fi=(fl&1023)-int(step(fR2,dl))+jg;
    float fw=(dl-fR2)/.6;fw=exp(-fw*fw)*step(fR2,14.);
    base=yK(float(x+fi),fm)*(1.+.8*fw);alt=yK(float(x+fi+1),fm);
    band=clamp(dl/5.4,0.,1.);es=spec(.03+.9*band);onb=yOn(int(band*7.99));
    float rp=uM1[2].z;ring=(dl-floor(rp/128.)/128.)/1.02;ring=exp(-ring*ring)*mod(rp,128.)/90.;
    float r2=dot(z,z),r=sqrt(r2);dC=2.*yAth(r);
    dE=yGeo(z,vec2(cd,0),cr);
    float sg=sign(z.y+1e-9);
    vec2 vt=sv*vec2(cos(a),sg*sin(a));dV=length(z-vt)*2./(1.-sv*sv);
    lp=ph;float mph=uM1[1].x;
    grout=.03*inR+.008*inR*kick;
    // the hat envelope (60 ms attack / 0.3 s hold, from JS). v27: it was read from uQa, which the engine uses for its palette,
    // so the hats never arrived; it now comes from its packed copy in uM1 (see realm())
    hat=yHr;
    // v29: the vertex light is a tight neon node (it was a wide soft star glow over the web)
    {float rN=.026*inR*(1.+1.3*hat+1.1*kick+.4*uB2.w+.3*uB1.y+.9*uHit+.5*yMd);vg=max(clamp(.5-(dV-rN)/lp,0.,1.),.45*exp(-dV/(.01*inR)));}
    // v29 (Nov 25): the dot system in the faces, in place of the echo-line chevrons (the "weird vector design patterns" the owner wants
    // gone). Rows of ringed dots on circles round the tile centre (converging on its inscribed circle) and round each vertex
    // (converging on the circle through the edge midpoints), each row half the size of the last as it nears its limit circle, so the
    // rows read as a fractal, with a big ringed dot (carrying its own dots) on every vertex. Rows and dot counts keep every mirror of
    // the tiling; a dot is drawn only where it fits whole between the lines of the web (tested at its centre), shrinking to fit.
    vec2 zz0=vec2(z.x,abs(z.y)),Vv=sv*vec2(cos(a),sin(a)),dOv=-vec2(cos(a),sin(a)),Mv=vec2(mm,0.);
    float mpW=motif==0?993.:uM1[2].x,rV=yHd(Vv,Mv);
    // the limits: fixed circles round the vertex (a third of the way to the edge midpoints) and bands half the inradius wide; the room
    // test below still fits every dot into its face (v29c: measuring each face here cost two more face tests and 2 s of compile)
    float rFV=.35*rV,rFM=.5*inR;
    float dVh=yHd(zz0,Vv),inV=step(dVh,rFV);
    // round the vertex: rows on circles (angle from the line to the tile centre, a mirror)
    vec2 uo=yC(yD(zz0-Vv,vec2(1,0)-yC(yJ(Vv),zz0)),yJ(dOv));
    float thV=atan(uo.y,uo.x+1e-9),sgV=sign(thV+1e-9);
    // along the edge: Fermi coordinates about the edge through M (offset o from it, arc s along it from M)
    vec2 um=yD(zz0-Mv,vec2(1,0)-mm*zz0);float uu=dot(um,um);
    float oE=asinh(2.*abs(um.x)/max(1.-uu,1e-6)),sE=acosh(max(cosh(2.*yAth(sqrt(uu)))/cosh(oE),1.));
    float Rl=mix(rFM,rFV,inV),rho=mix(oE,dVh,inV),nearE=(1.-inV)*step(rho,.5*Rl);
    float di=mix(Rl-rho,rho,nearE),pt0=mix(.333,.2,inV)*Rl;
    float ix=max(0.,-floor(log2(max(di/pt0,1e-8)))),pt=pt0*exp2(-ix),rrw=mix(Rl-1.5*pt,1.5*pt,nearE);
    // Below this row pitch fdV is zero. Skip the face tests and dot recursion
    // together, including the large interior of a tile beyond its last row.
    vec4 fdD=vec4(0);float fdT=0.,fdRow=0.,fdGL=0.,fdGP=0.,fdGF=0.;
    if(pt>.8*lp){
    float nb=2.*float(Q),circ=TAU*sinh(rrw),cn=nb*max(1.,floor(circ/(pt*nb)+.5));
    float sno=.5*mod(yFs,2.)*(1.-inV*step(2.*pt0,di));   // v29b: each snare steps the rows half a place (dots into the gaps); they stay till the next
    float tq=mix(sE*cosh(rrw)/pt,abs(thV)/TAU*cn,inV)+sno,al=mix(pt,circ/cn,inV);
    vec2 fdXY=vec2((fract(tq)-.5)*al,rho-rrw);float fdA=.37*pt;
    float cen=inV*step(2.*pt0,di);
    fdXY=mix(fdXY,rho*yN(yC(uo,vec2(cos(PI/nb),-sin(PI/nb)))+vec2(1e-7,0)),cen);fdA=mix(fdA,.45*Rl,cen);rrw*=1.-cen;
    float tc=(floor(tq)+.5-sno)/cn*TAU;
    vec2 uc=yC(yTh(.5*rrw)*vec2(cos(tc),sgV*sin(tc)),dOv);
    vec2 zcV=yD(uc+Vv,vec2(1,0)+yC(yJ(Vv),uc));
    vec2 bq=vec2(0.,sign(um.y+1e-9)*yTh(.5*(floor(tq)+.5-sno)*pt/cosh(rrw))),w0=vec2(sign(um.x+1e-9)*yTh(.5*rrw),0.);
    vec2 ucE=yD(w0+bq,vec2(1,0)+yC(yJ(bq),w0));
    vec2 zc=mix(yD(ucE+Mv,vec2(1,0)+mm*ucE),zcV,inV);
    float roomC=yRoom(zc,motif,float(style),G,sv,inR,mpW,grout,cen);
    fdA=min(fdA*yPop(floor(tq)+3.*ix),.92*roomC-.4*lp);
    float fdV=step(.5*lp,fdA)*smoothstep(.8,1.6,pt/lp);
    fdD=yDot(fdXY,max(fdA,1e-6),lp,mix(8.,nb,cen),fdT)*fdV;fdT*=fdV;
    fdRow=ix+3.*cen;float fdCh=.6+.4*cos(TAU*(floor(tq)*mix(.11,3./cn,inV)-mph*.5));
    fdGL=(.8+1.6*yMd+.8*yOn(int(mod(fdRow*2.+1.,8.)))+.6*uB1.x+2.2*uHit+1.4*(uB2.z+uB2.w)+.6*kick+1.8*hat)*fdCh;fdGP=.6+2.8*hat+1.2*uB2.w+1.3*uB2.z+1.1*kick+.8*uB1.y+1.4*yMd+1.*uHit;fdGF=yDF*mix(.22,.14,smoothstep(1.5,3.,fdA/lp))*(1.+.6*uB1.y+.4*uB1.x+1.1*uHit+.4*yMd+.3*uB2.z);
    }
    vertexDrive=.35+(3.5*hat+1.6*uB2.z)*(.45+.55*smoothstep(.15,.7,band))+2.*uO2.w+1.3*kick+.6*uB1.y;
    vertexLight=mix(acc*1.3,vec3(1),.22-.12*hat);
    vec2 fcA=vec2(2,0),fcB=vec2(2,0);float frA=1.7,frB=1.7,fbz=0.;   // v33: the two circles bounding the design's face in the half sector, and its inset
    if(motif==1){
      // STAR: interlaced hankin strapwork through every edge midpoint, stained glass between the straps.
      // The reflected bands have two layers of falloff. Give the star's coloured
      // shoulders and the fine line over each strap enough weight in that view.
      float bandView=float(md==2);
      float tt0=.6+.06*float(style);
      vec2 P0=vec2(mm,0.),nr=vec2(cos(tt0),sin(tt0)),zz=vec2(z.x,abs(z.y));float tt=(1.-mm*mm)/(2.*mm*nr.x);
      vec2 cP=P0+tt*nr;float rP=abs(tt);
      float dP=yGeo(zz,cP,rP),dM=yGeo(zz,yJ(cP),rP),dS=yGeo(yC(vec2(cos(2.*a),sin(2.*a)),yJ(zz)),cP,rP);
      vec2 ea=vec2(cos(a),sin(a));float ec=dot(ea,cP),dP0=length(z-P0);
      bool nearM=dP0<.5*length(P0-ea*min(ec-sqrt(max(ec*ec-1.,0.)),sv));
      float cnt=step(dP,0.)+step(dM,0.);
      float gl=mix(1.,.72+.28*sin(dE/inR*70.+mph)*sin(dC/inR*46.),smoothstep(.09,.02,lp/inR));
      col=cnt<.5?base*(.75+.25*cos(dC/inR*9.-mph*2.))*(.75+1.6*es*smoothstep(.5*inR,0.,dC))+base*.9*exp(-dC/(.12*inR))*(.4+es*2.)
        :vec3(0);
      if(cnt>.5){
        // v29: the petals and the crossing diamonds are ink holding the dot system (rows of ringed dots, see above), each strap casting
        // a thin neon glow on them. (v28 drew them with echo-line chevrons; before that they were flat glossy fills.)
        float isA=float(cnt<1.5&&dS<0.&&dP<0.),isD=step(1.5,cnt);
        vec3 pc=mix(mix(base,alt,isA),acc,isD);
        float sg2=min(abs(dP),abs(dM));
        col=deep*1.4+pc*(.06+.14*bandView+.1*uHit+.48*exp(-sg2/(.026*inR)))+pc*.3*exp(-dV/(.1*inR))*isA
          +acc*(.35+.9*uB1.z)*exp(-dP0*2./(1.-mm*mm)/(.1*inR))*isD;
        col=col*(1.-fdD.x)+pc*fdT*fdGF+(mix(pc,mix(alt,acc,.3),mod(fdRow,2.))*fdD.y+mix(alt,pc,mod(fdRow,2.))*fdD.w)*fdGL+mix(pc,acc,.5)*fdD.z*fdGP;
      }
      float sw=.075*inR,ow=.03*inR;
      // over/under: near the midpoint crossing one strap is on top, near the vertex star the other
      bool up=z.y>=0.;
      float dU=nearM?(up?dP:dM):(up?dS:dP),dO=nearM?(up?dM:dP):(up?dP:dS);
      vec3 sc=mix(acc,base,.28+.16*bandView);
      float thread=(.012+.017*bandView)*inR,shoulder=.16+.28*bandView;
      float f=yLn(dU,sw,lp);
      col=mix(col,deep*.5,yLn(dU,sw+ow,lp));
      col=mix(col,sc*(shoulder+.52*pow(max(1.-abs(dU)/sw,0.),3.))*(1.+.8*kick+1.2*onb),f);
      col=mix(col,mix(base,sc,.4)*(1.7+.9*uB2.x+.8*kick),yLn(dU,thread,lp)*f);
      f=yLn(dO,sw,lp);
      col=mix(col,deep*.5,yLn(dO,sw+ow,lp));
      col=mix(col,sc*(shoulder+.52*pow(max(1.-abs(dO)/sw,0.),3.))*(1.+.8*kick+1.2*onb),f);
      col=mix(col,mix(base,sc,.4)*(1.7+.9*uB2.x+.8*kick),yLn(dO,thread,lp)*f);
      gM=step(cnt,.5)*(1.-max(yLn(dU,sw+ow,lp),yLn(dO,sw+ow,lp)));
      float nC=float(P<5?2*P:P);
      gQ=z/(mm*.92);gN=nC;gRt=mph*.3;gT=base;gPq=ph*max(1.-r2,.02)*.5/(mm*.92);yCpx=ph*.5/(mm*.92);yFam0=0.;yKx=float(x);
      fcA=cP;frA=rP;fcB=2.*dot(cP,ea)*ea-cP;frB=rP;fbz=sw+ow;   // the central star: inside the straps (and their mirror images)
      vec2 dUq=yN(Dr);
      gTl=.14*tp+yC(vec2(cos(float(x)*2.4),sin(float(x)*2.4))*.1+vec2(.1*ring,.06*uHit),dUq);
      gG=(.92+.75*es+.3*uB1.z)*(1.+.9*onb)*(1.+.2*kick+.45*uHit+.9*fw);
    }else{
      // JEWEL (motif 0) and WYTHOFF (motif 3): the uniform tilings of {p,q} from the Wythoff point W in the triangle
      // (centre, edge midpoint, vertex). Centre faces are ray traced stones in the perfect colouring; vertex and edge faces
      // take a colour by their own distance from the screen centre: concentric rings that play the spectrum.
      float mp=motif==0?993.:uM1[2].x,ws=mod(mp,1024.)/1023.;vec2 ea=vec2(cos(a),sin(a)),ce=vec2(cd,0);
      vec2 W=(ce+cr*normalize(mix(vec2(-1,0),sv*ea-ce,ws)))*(1.-floor(mp/1024.)/1023.),zz=vec2(z.x,abs(z.y));
      float ww=dot(W,W)+1.,g1=ww/(2.*W.x),g2=ww/(2.*dot(W,ea)),q1=sqrt(max(g1*g1-1.,0.)),q2=sqrt(max(g2*g2-1.,0.));
      vec2 c3=vec2(1./cd,(ww*.5-W.x/cd)/max(W.y,1e-4));float r3=sqrt(max(dot(c3,c3)-1.,0.));
      float d1=yGeo(zz,vec2(g1,0),q1),d2=yGeo(zz,g2*ea,q2),d3=yGeo(zz,c3,r3);
      fC=step(0.,d1)*step(0.,d2);float fM=(1.-fC)*step(d1,0.)*step(0.,d3);
      de=mix(mix(min(abs(d2),-d3),min(-d1,d3),fM),min(d1,d2),fC);
      float rf=min(g1-q1,g2-q2);fR=2.*yAth(rf);
      float bev=smoothstep(0.,.22*inR,de);
      vec3 kn=normalize(vec3(-mix(normalize(vt),vec2(1,0),fM)*mix(.55,.4,fM),.84));
      float kd=max(dot(kn,L),0.),k4=kd*kd;k4*=k4;
      float gl=mix(1.,.75+.25*sin(de/inR*64.)*sin(dC/inR*40.+mph),smoothstep(.09,.02,lp/inR));
      // Measure the old pane under its broad reflection and vertex light.
      float shine=k4*k4*(1.+3.*uO2.x);
      // v29: the vertex and edge faces are ink holding the dot system (rows of ringed dots, see above) with a neon lip along the
      // outline. (v28 drew them with echo-line chevrons, the "vector designs" the owner wants gone; before that a glossy pane.)
      vec3 fcN=mix(mix(mix(jc,base,.55),acc,.25),mix(alt,acc,.15),fM);   // the class colour: the snare's colour wave steps the dots too
      vec3 pane=deep*1.4+fcN*(.06+.04*kd*bev+.12*uHit)*(.8+.4*smoothstep(0.,.3*inR,de))+fcN*.5*exp(-de/(.018*inR))*(.6+.6*kd)+mix(acc,fcN,.5)*shine*.2;
      pane=pane*(1.-fdD.x)+fcN*fdT*fdGF+(mix(fcN,mix(alt,acc,.3),mod(fdRow,2.))*fdD.y+mix(alt,fcN,mod(fdRow,2.))*fdD.w)*fdGL*(.85+.3*kd)+mix(fcN,acc,.5)*fdD.z*fdGP;
      float pale=yPaleGround(pane+vertexLight*vg*vertexDrive);
      recess=(1.-fC)*(1.-fM)*max(pale,.6);
      cO=pane;
      b1=.13*fR;
      // the bezel: a gold wire with a bead of light rolling round it
      float u=clamp((de-grout)/(b1-grout),0.,1.)*2.2-1.1;
      vec3 nrm=normalize(vec3(sin(u),0.,cos(u)));
      df=max(dot(nrm,L),0.);sp=pow(max(dot(nrm,Hv),0.),70.);
      // v28: the rail is cut into dashes (six a sector) that run round with the mids, wherever they are a few pixels long
      dsh=mix(1.,smoothstep(.05,.11,abs(fract(atan(z.y,z.x)/a*3.+mph*.5)-.5)),smoothstep(3.,7.,a*fR/3./lp));
#if HD>=1
      // milgrain beads along the gold wire; finer rows of beads at the higher tiers
      float sa=atan(z.y,z.x)/a,Nb=HD>=3?16.:(HD>=2?12.:8.),spc=2.*a*fR/Nb,mb=.5+.5*cos(sa*Nb*PI);mb*=mb;mb*=mb;
      mg=mb*smoothstep(2.5,7.,spc/lp)*smoothstep(.55,.15,abs(de-.55*b1)/max(b1,1e-3));
#endif
      float pz=ph*max(1.-r2,.02)*.5/(rf*.875);
      float nC=float(P<5?2*P:P);
      if(mod(float(x),2.)>.5&&nC<7.)nC*=2.;
      vec2 dU=yN(Dr);
      gM=fC*step(b1,de);gQ=z/(rf*.875)*(1.+.22*ring);gN=nC;gRt=mph*.3;gT=base;gPq=pz;yCpx=pz/max(1.-r2,.02);yFam0=0.;yKx=float(x);
      fcA=vec2(g1,0.);frA=q1;fcB=g2*ea;frB=q2;fbz=b1;   // the centre face: inside its bezel
      gTl=.14*tp+yC(vec2(cos(float(x)*2.4),sin(float(x)*2.4))*.1+vec2(.1*ring,.06*uHit),dU);
      gG=(.92+.75*es+.3*uB1.z)*(1.+.9*onb)*(1.+.2*kick+.45*uHit+.9*fw);gF=base*onb*.12;
    }
    // Light the passing generation of panels along with its rail.
    gG*=1.+.6*ring;
    // v33 (8 Dec, round 2: "the tile IS the design"): the design fills its face edge to edge. It is drawn at q = z / T, T the distance
    // from the tile centre to the face's inner edge along this ray, so the design's rim is the face's outline and its circles become
    // copies of it (it was a disc inscribed in the face, a medallion in an empty black tile). The footprint grows where T turns fast
    // (toward the corners); the size that picks the level of detail (yCpx) stays the inscribed one, the same over the whole tile.
    {vec2 F=yFace(vec2(z.x,abs(z.y)),fcA,frA,fcB,frB,fbz);float kr=1.+.09*ring;
     gQ=z/F.x*kr;gPq=ph*max(1.-r2,.02)*.5/F.x*min(sqrt(1.+F.y*F.y),2.5)*kr;yTr=1.;yTp=float(P);}
  }else if(kind>4.5){
    // a stone only a few pixels across: the table flashes on its band's onset
    float pz=ph*max(1.-dot(z,z),.05)*.5;
    gM=1.;gQ=z/.97;gN=8.;gT=jc;gPq=pz/.97;yCpx=gPq/max(1.-dot(z,z),.05);yFam0=1.;yKx=float(jg);gFr=1.;gRt=uM1[1].x*.3;
    gG=(.85+.6*yJl+.75*uKick+.45*uHit);gF=mix(acc,jc,.4)*1.3*onJ*smoothstep(.55,.2,length(z));   // v28: a neon flash (it was a white gem sparkle)
  }
  vec3 gC=vec3(0);
  if(gM>.002){
    // v27: the kind of fill in this tile (mixed sets deal one to each colour class). Kinds 2 and 3 are the neon fractal
    // mandalas (one, or a ring of them); the cut stones (0 faceted, 1 opal, 4 agate) are rarer now and turn into a mandala
    // as they shrink, in place of a small round gem
    int sk=ySK;if(sk>4){int kc=int(mod(yKx,3.));sk=sk==5?(kc==1?3:2):(kc==1?2:3);}
    float fw=max(gFr,max(float(sk==2||sk==3),sk==0?smoothstep(.1,.26,gPq):smoothstep(.05,.15,gPq)));
    vec3 sC=vec3(0);
    // v29: the cut stones (kinds 0, 1, 4) are no longer dealt since Nov 22 (only 2, 3, 5, 6 are), so fw is always 1 here: their call
    // was dead code that doubled the D3D compile, and is gone (yStone and its helpers stay in the file, uncalled)
    if(fw>.001){
      float mt=max(gMat,0.),fa=gFam<0.?(sk==3?1.+mod(yKx,2.):0.):gFam;
      sC=mix(sC,yFrac(gQ,gN,gPq,gT,fa,mt,gRt,yKx),fw);
    }
    gC=sC*gG+gF;
  }
  if(kind>3.5)col=gC*(1.-.5*min(yDim,1.)*step(kind,4.5));
  else if(kind>1.5)col=mix(col,gC,gM);
  else if(kind<.5){
    if(motif==1)col=mix(col,gC,gM);
    else{
      // v28: the bezel is a neon rail: a dark channel with a bright core line in dashes and fine lit edges; the milgrain (HD 1) are
      // neon pips (it was a gold rope with a white highlight)
      vec2 rq2=vec2(clamp((de-grout)/(b1-grout),0.,1.)*2.2-1.1,0.);
      vec3 rc2=mix(acc,alt,.25);
      float core=exp(-rq2.x*rq2.x*7.)*dsh,edg=exp(-(abs(rq2.x)-.95)*(abs(rq2.x)-.95)*40.);
      vec3 gd=deep*1.5+rc2*(.04+core*(.6+.9*uB1.y+.9*kick)+edg*(.18+.3*df+.4*hat))+mix(rc2,vec3(1),.25)*core*sp*.5+rc2*mg*(.5+.9*hat+.5*uB2.w)*1.4;
      col=mix(gd,gC,gM);
      col*=1.-.75*yLn(de-b1,.012*inR,lp);
      col=mix(cO,col,fC);
      dE=mix(min(de,dE),de,fC);
    }
    float fz=smoothstep(.16,.5,lod),ge=yLn(dE,grout,lp);
    col=mix(mix(col,base*.62+acc*.05,fz),deep,ge);
    // Bass and kicks light a thin line in the grout; the kick ring lights the generation it is passing.
    col+=mix(acc,base,.55)*yLn(dE,.011*inR,lp)*(1.65*kick+2.*ring+.84*uB1.y+.9*uO1.y+hat+.2*uB2.w+yMd)*(1.-fz*.5);
    // Hats and air light the vertices. Recessed panes keep a small, tinted glint.
    col+=mix(vertexLight*vg,mix(base,acc,.55)*vg*vg*vg,recess)*vertexDrive;
    col*=(1.-.25*smoothstep(2.,6.,dl))*(.72+.5*yJl);
    col=mix(col,mix(glowC*.55+base*.4,base*.62+acc*.05,.5*(1.-glowK)),glowK);
    if(yDim>.5)col=md==3?mix(col*.22+deep+mix(base,acc,.3)*ge*.7+acc*vg*.25,glowC*.5,glowK):col*(.8+.12*float(md==2))/(1.+.1*yDim);
  }
  float seamTone=1.-smoothstep(.035,.19,de/max(inR,.0001));
  // Leave room for simultaneous lights on the dark ground. Protect the thin star rails
  // in the band view, and leave the bright linework and bead cores at full strength.
  float shade=1.-smoothstep(.045,.53,dot(col,vec3(.2126,.7152,.0722)));
  col*=(1.-.16*seamTone)*(1.-.47*yLoad*shade*(1.-.9*float(md==2&&motif==1)));
  float lum=max(col.r,max(col.g,col.b));
  col*=1./(1.+.21*max(lum-1.05,0.));
  return col;
}

void realm(){
  yDs=0.;yFs=0.;yCpx=1.;yFam0=0.;yTr=-1.;yTp=4.;yMd=clamp(.7*uB1.z+.7*uB1.w+.4*uB2.x,0.,1.6);ySK=0;yKx=0.;ySym=1.;ySpk=1.;yZ=int(step(1e9,uDetail));yHr=clamp(floor(uM1[2].y/64.+.001)*.01,0.,1.);yHt=yHr*yHr;yFl=uO2.w;
  // v29: the growth of the fractals: beats through the 8-bar phrase, each one a quick step (on the beat) then held; up through the
  // first half, back down through the second, punched by the kick and by impacts
  {float bp=fract(uPhrase)*32.,bs=floor(bp)+smoothstep(0.,.3,fract(bp));
   yTri=1.-abs(bs/16.-1.);
   yBendR=.014*yMd*(.5+.5*sin(uM1[1].x*1.7));yBendC=.006*yMd*vec2(cos(uM1[1].x*1.7),sin(uM1[1].x*1.7));   // the mids' bend of the Julia constant
   yPopS=1.+.33*uKick+.5*uB1.y+.25*uB1.x+.6*yMd+.7*uHit+.3*yHr+.2*(uB2.z+uB2.w);yPopK=1.54*uKick;yPopPh=1.6*(1.-uKick);
   yGr=.7+3.*yTri+.6*uKick+.4*min(uImpact,1.)+.7*uB1.y+.25*uB1.x+.6*yMd+.5*uHit;
   // the dots' ink takes a deep tint of their colour on the kick, the bass, the mids, the highs, the hats and the snare (capped low, so
   // the ring and the pip stay brighter than it: the dot keeps its structure)
   yDF=min(.04+1.8*uKick+.8*uB1.y+.3*uB1.x+1.1*yMd+1.1*uB2.z+.7*uB2.w+1.*yHr+1.6*uHit,.5);}   // only on dots too small to show a ring
  float zm=max(uZoom,.05)*max(uM1[1].y,.05);
  vec2 sp=scr();
  float d=length(sp);
  float uB=step(d,uP5.x);
  // the dive: inside the window the new world is drawn at its own zoom (it becomes the full view as the dive ends)
  float zb=zm*mix(1.,uM1[0].z,uB),px=1./(uRes.y*zb);
  float fd=abs(d-uP5.x)*uRes.y,front=clamp(2.5-fd*.5,0.,1.)*step(0.,uP5.x);
  float opening=uB*(1.-smoothstep(.18,.48,uP5.x));
  vec3 col=yRender(sp/zb,px,mix(uP1,uP3,uB),mix(uP2,uP4,uB),mix(uM2[2].yz,uP5.yz,uB),opening);
  {vec3 fc=mix(yQ6,yPc(uM2[0].x),.5);fc=max(fc-.6*min(fc.r,min(fc.g,fc.b)),0.);col=mix(col,fc*1.6/max(max(fc.r,max(fc.g,fc.b)),.05),min(front,1.)*.85);}
  // jewel / limit rims: a crisp neon line with a short halo, brighter with the jewel's own band
  // Keep a narrow crest when several bands are playing. Overlapping one-pixel
  // halos otherwise cover the small circles all the way to their centres.
  float rim=exp(-abs(yRimPx)*(.8333333+.65*yLoad))*.9/(1.+yDim)+(exp(-max(yRimRel,0.)/.03)*.1+exp(-max(yRimRel,0.)/.15)*.021)*step(0.,yRimPx);
  // v28: the snare's shock front, a ring of brighter linework running out from the centre (about a second to the edge)
  {float fR=mod(uM1[2].y,64.)*.075,sk2=(d-fR)/.09;col*=1.+1.5*exp(-sk2*sk2)*smoothstep(3.6,1.5,fR)*step(fR,4.3);}
  // Each snare steps the rim tone. The outer bead courses answer at half that rate.
  float hueStep=.23*mod(yFs,3.)*(1.-.85*yLoad);
  float drive=.32+.8*yJl+.45*uKick+1.1*yHt+1.2*uHit;
  col+=mix(yGlow,yGlow.gbr,hueStep+.48*uHit)*rim*(drive+(.62-.56*yLoad)*(yMd+uB1.x));
  // v19 mosaic: the pane edges, a gold came with a dark line each side, lit on kicks and snares
  vec3 yAcc=yQ6;   // v28: neon (was mixed toward gold)
  col=mix(col,yQ7*2.,clamp(1.2-yCam,0.,1.));
  col=mix(col,yAcc*(.55+.5*uKick+.5*uHit)+yGlow*(.3+uKick),clamp(.5-yCam-1.4*abs(yCam/1.4),0.,1.));
  fragColor=vec4(max(yHue(col,sin(uHue*TAU)*.3),0.),0.);
}
`;
