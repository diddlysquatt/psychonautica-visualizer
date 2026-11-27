const R_CHROMA = `
/* SUC1NT: the conformal maps carry overlapping leaves out of the whorls and
   around one another. A golden-angle echeveria grows at each source. The arms
   hold trailing chains of smaller rosettes, beads and palette bands. */
// fourteen colour families, each one plant colour: x = base hue, y = hue swing, z = the accent the tips blush toward,
// w = the flower colour (all in turns). The colours are computed, not looked up: no table is indexed inside a loop
// (on Direct3D an indexed table read in the leaf loop is slow to compile), only the two families of a formation, once.
const vec4 CHF[14]=vec4[14](
  vec4(0.5556,0.0722,0.9167,0.1111)  /* glaucous blue */,
  vec4(0.4167,0.0667,0.1444,0.1389)  /* jade */,
  vec4(0.9389,0.0556,0.0694,0.1333)  /* wine */,
  vec4(0.7556,0.0667,0.9167,0.1444)  /* lavender */,
  vec4(0.1167,0.0500,0.9722,0.8889)  /* sunburst gold */,
  vec4(0.5056,0.0556,0.7083,0.1444)  /* deep teal */,
  vec4(0.8667,0.0611,0.0556,0.1333)  /* plum */,
  vec4(0.3167,0.0500,0.0417,0.9167)  /* lime */,
  vec4(0.6278,0.0556,0.8056,0.1389)  /* sapphire */,
  vec4(0.0222,0.0500,0.1250,0.1444)  /* coral */,
  vec4(0.0667,0.0389,0.9167,0.8889)  /* copper */,
  vec4(0.4583,0.0556,0.2917,0.1333)  /* mint */,
  vec4(0.7083,0.0556,0.8889,0.9444)  /* violet */,
  vec4(0.9778,0.0389,0.1111,0.1389)  /* crimson */);
#define CH0 min(int(uTime),0)
const float CH_GA=.381966011;
vec2 chMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
vec2 chDiv(vec2 a,vec2 b){return vec2(a.x*b.x+a.y*b.y,a.y*b.x-a.x*b.y)/max(dot(b,b),1e-9);}
vec3 chHR(vec3 c,float a){const vec3 k=vec3(.57735);float cs=cos(a);return max(c*cs+cross(k,c)*sin(a)+k*dot(k,c)*(1.-cs),0.);}
vec4 chFam(int p){return CHF[clamp(p,0,13)];}
// hue, saturation, value to linear colour (the square-ish curve stands in for the sRGB decode)
vec3 chHSV(float h,float s,float v){vec3 k=clamp(abs(fract(h+vec3(0.,2./3.,1./3.))*6.-3.)-1.,0.,1.);vec3 c=v*mix(vec3(1.),k,s);return c*c*(.6+.4*c);}
// the family's ramp: one cycle every six steps, from a deep saturated tone to a light one, the hue swinging a little
vec3 chRamp(vec4 F,float t){
  float a=TAU*t/6.,c=cos(a-1.9);
  return chHSV(F.x+1.3*F.y*sin(a),.87-.13*c,.85+.14*c);
}
vec3 chAcc(vec4 F){return chHSV(F.z,.82,1.);}
vec3 chFlw(vec4 F){return chHSV(F.w,.85,1.);}
// mix two colours keeping their chroma: a linear mix loses up to half its chroma half way between two hues,
// so the deviation from grey is pushed back out (a green leaf blushing red passes through gold, never through mud)
vec3 chMixC(vec3 a,vec3 b,float f){
  vec3 m=mix(a,b,f);
  float lm=dot(m,vec3(.3333));
  return max(lm+(m-lm)*(1.+1.6*f*(1.-f)),0.);
}
vec2 chLog(vec2 d){return vec2(.5*log(max(dot(d,d),1e-12)),atan(d.y,d.x));}
// the conformal maps. Every one is the logarithm of a Mobius map (of z, or of exp(iz)), so its derivative is never zero and it has no pole:
// The flowing rows keep their local shape. Residues are lattice vectors, so there is no seam.
vec2 chFar(float al){return (1.08+.3*fract(al*5.3))*vec2(cos(al),sin(al));}
vec2 chMap(vec2 z,int lay,float al,float N,vec2 cR,out vec2 fp,out float flp){
  flp=1.;
  vec2 L=vec2(0.),dL=vec2(1.,0.);const vec2 one=vec2(1.,0.);
  if(lay==0){vec2 d=z-.3*vec2(cos(al),.6*sin(al));L=chLog(d);dL=chDiv(one,d);}                                   // one whorl
  else if(lay==1){float a=.8+.3*fract(al*3.7);vec2 d1=z-vec2(a,0.),d2=z+vec2(a,0.);L=chLog(d1)-chLog(d2);dL=chDiv(one,d1)-chDiv(one,d2);}   // source and sink
  else if(lay==2){float k=min(.8+.2*fract(al*3.7),1.2*max(uZoom,.05));vec2 zz=z*k;float y0=zz.y;zz.y=2.3-abs(mod(zz.y+2.3,9.2)-4.6);flp=abs(zz.y-y0)>1e-3?-1.:1.;float ch=cosh(zz.y),sh=sinh(zz.y);        // a chain of alternating whorls (mirrored far from its axis)
    vec2 s=vec2(sin(zz.x)*ch,cos(zz.x)*sh),c=vec2(cos(zz.x)*ch,-sin(zz.x)*sh);L=chLog(s)-chLog(c);dL=k*(chDiv(c,s)+chDiv(s,c));}
  else{vec2 d=z-chFar(al);L=chLog(d);dL=chDiv(one,d);}                                                            // a great fan: the whorl stands outside the frame
  fp=N*chMul(cR,dL);
  return N*chMul(cR,L);
}
// A concave width profile gives the leaf two convex sides. The shoulder is past
// the middle, and the two slopes meet tangentially there and close at the tip.
struct ChSpecies {
  int count;
  vec2 proportion;
  float shoulder;
  float roundness;
  float cup;
};

ChSpecies chSpecies(int kind){
  if(kind==1)return ChSpecies(47,vec2(1.04,.81),.54,.02,1.16); // sempervivum
  if(kind==2)return ChSpecies(23,vec2(.91,1.23),.64,.86,1.08); // graptopetalum
  if(kind==3)return ChSpecies(13,vec2(1.24,.88),.35,.00,.88); // haworthia
  if(kind==4)return ChSpecies(55,vec2(.86,.78),.73,.57,.42);  // aeonium
  return ChSpecies(35,vec2(1.,1.),.60,.00,1.);                 // echeveria
}

// Return signed edge distance, base-to-tip position and width at that position.
vec3 chLeaf(vec2 q,ChSpecies sp,float blade){
  float t=(q.x+.57)/1.29;
  float shoulder=t-sp.shoulder;
  float bend=max(-shoulder/sp.shoulder,shoulder/(1.-sp.shoulder));
  float profile=1.-bend*bend;
  float curve=sqrt(max(profile,0.));
  float spoon=curve*min(clamp((1.-t)*15.,0.,1.)+.18*curve,1.);
  float spear=max(min(.22+t*2.94,(1.-t)*1.71),0.);
  float width=.43*mix(mix(profile,spoon,sp.roundness),spear,blade);
  float slope=.86*bend*mix(1./sp.shoulder,1./(1.-sp.shoulder),step(0.,shoulder))/1.29;
  float side=(abs(q.y)-width)*inversesqrt(1.+slope*slope);
  return vec3(max(side,max(-.57-q.x,q.x-.72)),clamp(t,0.,1.),max(width,.015));
}

// Contact darkening is evaluated before this leaf covers the older surfaces.
// Its narrow ink edge and rolled lip follow the same analytic silhouette.
vec3 chShade(vec2 q,vec3 leaf,float px,vec4 pal,vec3 acc,float t,vec3 light,
             float band,float wave,float snare,float alternate,float hi,float hats,int kind,float cup,float seed){
  float s=leaf.y, across=clamp(q.y/leaf.z,-1.,1.);
  float side=abs(across), wall=side*side;
  float keel=1.-smoothstep(.04,.76,side);
  float mature=smoothstep(.08,.57,s);
  float tip=smoothstep(.70,.985,s);
  float pigment=smoothstep(.42,.87,s+.17*wall);
  float hatAfterglow=smoothstep(.02,.34,uM1[2][2]);
  t+=.92*snare;
  vec3 body=chRamp(pal,t);
  float lm=dot(body,vec3(.2126,.7152,.0722));
  body*=mix(1.,.22/max(lm,1e-3),step(lm,.22)*.72);
  // the tips blush toward the family's accent (stress colour), the way real echeverias redden at the margins
  vec3 blush=mix(chRamp(pal,t+1.22),acc*(.55+.45*dot(body,vec3(.3333))),.62);
  blush*=mix(1.,.45,float(kind==1));
  vec3 ink=mix(vec3(.007,.004,.009),body*.08,.50);
    float bf=pigment*(.26+.28*band);
  vec3 wax=chMixC(body,blush,bf+(1.-bf)*tip*(.74+.20*hi));
  // Steep walls catch the raking light. The broad trough shades toward the
  // keel, with a shaded base beneath the young leaves at the heart.
  float face=(.31+.59*mature+cup*(.19*wall-.28*keel))*
    (.89+.29*light.x*(2.*s-1.)+.38*light.y*across+.21*wave*side);
  float sheen=(1.-smoothstep(.08,.60,abs(across-.54*light.y-.19)))*mature*(1.-.73*tip);
  vec3 bloomTone=mix(wax,vec3(dot(wax,vec3(.2126,.7152,.0722))),.26);
  wax=wax*face+bloomTone*(.35*sheen+.11*wall*mature);
  wax*=(.91+.69*uP3.y)*(1.+1.1*wave)*(.89+.40*band*band);
  wax*=(1.+snare*mix(-.86,.51+1.28*tip,alternate))*(1.-.26*snare*snare);
  wax=mix(wax,mix(blush,body,.18)*(1.05+.65*tip),snare*alternate*tip*.68);
  float raking=smoothstep(-.71,.71,light.y+.58*across);
  float mids=smoothstep(.06,.63,uP4.z);
  wax=chHR(wax,mids*mix(-.62,.12,raking));
  wax*=1.+mids*(.53*raking-.30*keel+.105);
  float presence=smoothstep(.1,.72,uP4.w);
  wax*=1.+(.45*hi+.46*presence)*mix(-.74,.87,wall);
  // highs: the leaves blush toward their accent from the walls in, and the accent itself brightens
  wax=mix(wax,acc*(.5+.6*tip)*(.7+.3*mature),hi*(.28+.36*mature)*(.5+.5*wall));
  float glintTravel=.91*s+.14*smoothstep(-.32,.32,across)-.78*uP5.w;
  float reflected=.5+.5*cos(TAU*(glintTravel-.19+.16*side));
  float fire=max(hats,hatAfterglow*.8)*(.36+.64*reflected);
  wax*=1.+fire*mix(-.69,.81,alternate);
  wax=mix(wax,blush*(.39+.50*mature),fire*(.38+.39*wall));
  wax*=1.+hatAfterglow*mix(-.55,.52,reflected);
  // Farina collects in the broad part of the leaf. A transient wipes the
  // dust off that part of the lamina before it fades back in.
  float dustFold=.55+.17*sin(9.*s-2.3*across)+.16*sin(5.7*across+1.1);
  float scrub=smoothstep(.0,.92,s+.33*side)*(1.-.74*wave)*(1.-.66*hi);
  float farina=(.18+.27*float(kind==2))*dustFold*scrub*(1.-.78*tip);
  vec3 powderColour=mix(wax*1.18,vec3(.39,.47,.53),.43+.19*float(kind==2));
  wax=mix(wax,powderColour,farina);
  float teeth=1.-smoothstep(.08,.23,abs(fract(s*17.)-.5));
  float stipple=(1.-smoothstep(.08,.30,abs(fract(4.*side+s*7.)-.5)))*teeth;
  float aloe=float(kind==3)*(1.-smoothstep(.025,.083,px));
  float edgeTeeth=smoothstep(.78,.99,side)*teeth;
  wax=mix(wax,mix(blush,vec3(.67,.77,.47),.59),aloe*(.32*stipple+.53*edgeTeeth));

  {
  // Dew: a few clear drops sit in the trough. On hats and highs their glints flare
  // into small four-point stars, each drop on its own beat of the twinkle.
  {
    vec2 wv=q*vec2(3.1,3.6)+vec2(.37,.11);
    float dh=h21(floor(wv)+seed*.37);
    float starVis=1.-smoothstep(.07,.22,px);
    if(min(min(dh-.80,starVis-.01),min(.78-side,min(s-.22,.90-s)))>0.){
      vec2 du=(fract(wv)-.5-.30*(vec2(fract(dh*13.1),fract(dh*7.7))-.5))/vec2(3.1,3.6);
      float dr=.042+.03*fract(dh*29.3);
      float dd=length(du*vec2(1.,1.15));
      float bead=(1.-smoothstep(dr-px,dr+px,dd))*(1.-smoothstep(.04,.10,px));
      float rimD=smoothstep(dr*.55,dr,dd);
      vec3 drop=wax*(.55+.35*rimD)+vec3(.30,.36,.40)*rimD*(.4+.6*hi);
      float spot=1.-smoothstep(dr*.18,dr*.42,length(du-vec2(-.35,.35)*dr));
      drop=mix(drop,vec3(1.,.98,.92)*1.3,spot*(.55+.45*hats));
      wax=mix(wax,drop,bead);
      float beat=.5+.5*cos(TAU*(1.3*uP5.w+7.*dh));
      float flare=smoothstep(.15,.9,clamp(.85*hats+1.1*hi,0.,1.3)*beat*beat);
      float arm=dr*(.8+3.4*flare),wd=max(.007,px*.8);
      vec2 ad=abs(du);
      float star=(1.-smoothstep(wd*.4,wd,ad.y))*(1.-smoothstep(0.,arm,ad.x))+(1.-smoothstep(wd*.4,wd,ad.x))*(1.-smoothstep(0.,arm*.8,ad.y));
      star=max(star,1.-smoothstep(0.,dr*(.3+.7*flare),dd));
      wax=mix(wax,vec3(1.,.97,.88)*1.5,clamp(star*flare,0.,1.)*starVis);
    }
  }

  // the keel: a crisp crease down the middle of every leaf on every tier, so the big leaves of a close view have a line to read by
  float keelC=(1.-smoothstep(.006,.006+px*1.5,abs(q.y)))*smoothstep(.15,.4,s)*(1.-smoothstep(.78,.93,s))*(1.-float(kind==3));
  wax*=1.-.32*keelC*(1.-smoothstep(.012,.04,px));
#if HD>=1
  float fine=(1.-smoothstep(.004,.022,px))*smoothstep(.5,1.7,uDetail);
  if(fine>.01){
    float grain=h21(floor(q*163.)+seed);
    float bloom=.45+.22*sin(q.x*18.+seed)*sin(q.y*29.+1.7*seed);
    float vein=abs(fract((q.y*(1.11-.18*s)+.012*sin(9.*s))*34.)-.5);
    float ribs=(1.-smoothstep(.035,.14+px*12.,vein))*smoothstep(.12,.30,s)*(1.-smoothstep(.83,1.,side));
    wax*=1.+fine*(.19*(grain-.5)+.19*(bloom-.45)-.21*ribs);
    float mucro=smoothstep(.925,.975,s)*(1.-smoothstep(.12,.34,side))*float(kind!=2);
    wax=mix(wax,blush*.16,fine*mucro*.85);
    float silk=abs(fract(s*28.+q.y*9.)-.5);
    wax=mix(wax,mix(body,vec3(.65,.66,.47),.45),float(kind==1)*fine*
      (1.-smoothstep(.025,.12,silk))*smoothstep(.59,.94,side)*.51);
    vec2 water=q*vec2(7.5,9.)+vec2(.43,.24);
    float dropId=h21(floor(water)+seed);
    if(min(min(dropId-.88,.84-side),min(s-.20,.86-s))>0.){
      vec2 waterUV=fract(water)-.5-vec2(.15,-.19)*(fract(13.1*dropId)-.5);
      vec2 dome=waterUV/(.13+.18*fract(dropId*23.1));
      float dist=length(dome*vec2(1.,1.18));
      float bead=(1.-smoothstep(.88,1.08,dist))*fine;
      float backLight=smoothstep(.62,.99,dist)*clamp(.5-.9*dome.y,0.,1.);
      vec2 glintCenter=vec2(-.27+.47*hats*(2.*fract(glintTravel)-1.),.34);
      float mirror=1.-smoothstep(.10,.37,length(dome-glintCenter));
      vec3 throughWater=wax*(.62+.53*backLight)+.24*backLight*powderColour;
      throughWater+=vec3(.72,.86,.91)*mirror*(.45+.52*hats);
      wax=mix(wax,throughWater,bead);
    }
  }
#endif
  }
  float margin=-leaf.x;
  float rings=abs(fract(8.8*margin+.29)-.5);
  float bands=(1.-smoothstep(.08,.30,rings))*smoothstep(.08,.15,margin)*(1.-smoothstep(.022,.065,px));
  wax=mix(wax,wax*.51+ink*.17,bands*(.24-.11*float(kind==2)));
  float rim=(1.-smoothstep(.025-px,.066+px,margin))*smoothstep(.15,.64,s);
  float glintAt=fract(glintTravel);
  float glint=smoothstep(0.,.035,glintAt)*(1.-smoothstep(.04,.26,glintAt));
  vec3 lip=mix(body,blush,.25+.58*tip)*(1.06+.36*light.y*across+.25*tip);
  float rolled=1.-smoothstep(.012,.061,abs(margin-.043));
  lip*=.89+.28*rolled+1.59*hats*glint+.42*uP4.w+.50*snare*alternate+.8*hi;
  vec3 trans=mix(wax*1.11,lip*(.95+.32*wall),.73);
  wax=mix(wax,trans,rim*min(1.,.080/px));
  float snap=snare*snare;
  vec3 strike=mix(body*.07,blush*(1.17+.71*tip),alternate);
  wax=mix(wax,strike,snap*(.62+.3*tip+.27*rim));
  float line=(1.-smoothstep(.016-px,.016+px,margin))*min(1.,.038/px);
  return mix(wax,ink,line*.94);
}

vec2 chWave(float delay){
  vec4 x=clamp((uP1-delay)/.23,0.,1.);
  vec4 passed=x*x*(3.-2.*x);
  vec4 swell=4.*x*(1.-x);
  return vec2(max(max(swell.x,swell.y),max(swell.z,swell.w)),dot(passed,vec4(1.))+uP2.z);
}

// Select the source of the same formation that carries the flowing rows.
// In the chain the sources repeat by pi (the intervening poles are sinks).
vec2 chRosetteOrigin(vec2 z,int lay,float al){
  if(lay==0)return .3*vec2(cos(al),.6*sin(al));
  if(lay==1)return vec2((.8+.3*fract(al*3.7))*mix(-1.,1.,step(0.,z.x)),0.);
  if(lay==2){
    float k=min(.8+.2*fract(al*3.7),1.2*max(uZoom,.05));
    return vec2(PI*floor(z.x*k/PI+.5),4.6*floor(z.y*k/4.6+.5))/k;
  }
  return chFar(al);
}

// Stalks project out of the crown along a fixed direction. The same position
// carries a bud during the build and an open flower after the drop.
vec4 chFlowers(vec2 p,float px,float phase,vec4 pal,float cover){
  vec2 axis=vec2(cos(phase),sin(phase));
  vec2 q=vec2(dot(p,vec2(-axis.y,axis.x)),dot(p,axis));
  float rise=uP5.y,open=uP5.z;
  float height=1.13*rise;
  vec3 stalkInk=vec3(.013,.024,.007),stalkLight=vec3(.29,.46,.076);
  float k=clamp(q.y/max(height,.02),0.,1.);
  float bend=.22*k*k;
  float trunk=max(abs(q.x-bend)-mix(.023,.009,k),max(-q.y,q.y-height));
  float a=(1.-smoothstep(-px,px,trunk))*.92;
  vec3 col=mix(stalkInk,stalkLight,1.-smoothstep(.011,.019,abs(q.x-bend-.005)))*a;
  vec3 petal=chFlw(pal),blush=chAcc(pal);
  // the three threads in a small loop; the flower itself is drawn once, for the nearest of the three
  float bj=0.,br=99.,bs=.002;vec2 bf=vec2(0.);
  for(int i=CH0;i<3;i++){
    float j=float(i),start=height*(.27+.27*j);
    float side=mix(-1.,1.,mod(j,2.));
    vec2 root=vec2(.22*(.27+.27*j)*(.27+.27*j),start);
    vec2 link=rise*vec2(side*(.26-.050*j),.23);
    vec2 spoke=q-root;
    float t=clamp(dot(spoke,link)/max(dot(link,link),1e-5),0.,1.);
    float d=length(spoke-t*link);
    float thread=(1.-smoothstep(.013-px,.013+px,d))*.91;
    col=mix(col,stalkLight*.61,thread);
    a=mix(a,1.,thread);
    vec2 f=spoke-link;
    float size=max(rise*(.062+(.145+.019*j)*open),.002);
    float r=length(f)/size;
    if(r<br){br=r;bj=j;bf=f;bs=size;}
  }
  if(br<1.10+px/bs){
    float j=bj,size=bs,r=br;vec2 f=bf;
    // petal angle from the unit vector (Chebyshev, no atan): five rays, turned by the flower's index
    vec2 u=f/max(length(f),1e-6);
    float cj=cos(j),sj=sin(j),c=u.x*cj+u.y*sj;
    float c5=c*(16.*c*c*c*c-20.*c*c+5.),x=max(.5+.5*c5,0.);
    float rays=x*sqrt(sqrt(x));
    float edge=mix(.86,.59+.42*rays,open);
    float flower=(1.-smoothstep(edge-px/size,edge+px/size,r))*.96;
    float shadow=(1.-smoothstep(edge,edge+.14,r))*(1.-flower);
    col*=1.-.38*shadow;
    float fold=.62+.33*rays+.14*dot(u,vec2(.9553,.2955));
    vec3 colour=mix(petal,blush,smoothstep(.25,.94,r))*(.53+.42*fold);
    float centre=1.-smoothstep(.11,.24,r);
    colour=mix(colour,vec3(.97,.73,.16),centre*(.28+.72*open));
    float x2=x*x,x4=x2*x2,groove=x4*x4*x4*x2;
    colour*=1.-.34*groove*smoothstep(.10,.34,r)*(1.-smoothstep(.45,.89,r))*open;
    float anther=1.-smoothstep(.037,.063,length(vec2(r-.20,sqrt(max(2.-2.*c5,0.))*.066)));
    colour=mix(colour,petal*.41,anther*open*.71);
    colour*=1.-.62*smoothstep(edge-.11,edge-.055,r);
    col=mix(col,colour,flower);
    a=mix(a,1.,flower);
  }
  return vec4(col*cover,1.-a*cover);
}

// One cluster of six spines round an areole: tapered needles. Three mirror folds bring the point into the
// sector of its nearest spine (no atan).
float chSpine(vec2 dv,float L,float px,float rotA){
  float c=cos(rotA),sn=sin(rotA);
  vec2 q=vec2(dv.x*c+dv.y*sn,dv.y*c-dv.x*sn);
  const vec2 n=vec2(-.5,.8660254);
  q.y=abs(q.y);q-=2.*max(dot(q,n),0.)*n;
  q.y=abs(q.y);q-=2.*max(dot(q,n),0.)*n;
  q.y=abs(q.y);q-=2.*max(dot(q,n),0.)*n;
  q.y=abs(q.y);
  float w=max(.007*(1.-q.x/L),0.)+.0012;
  return (1.-smoothstep(w-px,w+px,q.y))*step(0.,q.x)*(1.-smoothstep(L*.8,L,q.x));
}

// A cactus seen from above: a ribbed dome (5 broad flecked ribs, 8, 13 or 21), a row of
// areoles down every crest, each with its star of spines, and a woolly crown ringed with
// small flowers that sit as buds and open on the drop. p is in units of the plant radius.
vec4 chCactus(vec2 p,float px,float phase,vec4 pal,float t,vec3 light,float hi,float hats,float band,vec2 wv,float vis,float seed,float mother){
  p/=1.32;px/=1.32;
  float r=length(p),a=atan(p.y,p.x+1e-7);
  float hs=fract(seed*.7548777+.31);
  // rib counts are Fibonacci numbers; a big mother barrel carries 21 or 34 ribs, never a few broad stripes
  float nr=5.+8.*step(.22,hs)+8.*step(.6,hs);
  nr=mix(nr,21.+13.*step(.5,hs),mother);
  float star=(1.-step(.22,hs))*(1.-mother);
  float open=1.+.09*wv.x+.07*uP3.y-.10*clamp(uP3.w,0.,1.);
  float u=(a-phase)*nr/TAU;
  float fu=fract(u)-.5;
  float crest=cos(TAU*fu);
  float R=.98*open*(1.-mix(.035,.12,star)*(.5-.5*crest)*smoothstep(.15,.7,r));
  float d=r-R;
  float al=(1.-smoothstep(-px,px,d))*vis;
  float sh=(1.-smoothstep(0.,.24,d))*vis;
  // one colour family per plant: the skin is the family's ramp, the crown and crests lighten toward its accent
  vec3 body=chRamp(pal,t+wv.y);
  vec3 blush=mix(body*1.3,chAcc(pal),.22+.1*fract(seed*3.3));
  vec3 col=vec3(0.);
  if(al>0.){
    float rr=clamp(r/R,0.,1.);
    float hgt=sqrt(max(1.-rr*rr,0.));
    vec2 rad=p/max(r,1e-4),tg=vec2(-rad.y,rad.x);
    // every rib catches the light on one flank and falls into shade on the other
    float arc=fu*TAU*r/nr;
    // where the ribs are finer than a few pixels their facets fade to the dome's average, never to moire
    float ribVis=smoothstep(2.5*px,6.*px,TAU*r/nr);
    // rounded ribs (a barrel, not a folded paper parasol): the tilt grows from the crest to a sharp valley
    float facet=sin(PI*fu);
    float slope=mix(.55,.9,star)*smoothstep(.06,.4,rr)*(1.-1.6*abs(fu)*abs(fu))*ribVis;
    vec3 n=normalize(vec3(rad*rr*.9-tg*facet*slope,hgt+.3));
    float lit=.3+.95*max(dot(n,light),0.);
    float groove=.5-.5*crest;
    // tubercles: the rib swells a little round each areole, so a crest reads as a row of knuckles
    float spA=mix(.15,.115,step(12.,nr))*mix(1.,.62,mother);
    float knuckle=.5+.5*cos(TAU*(r/spA-.5*mod(floor(u),2.)));
    vec3 skin=mix(blush,body,smoothstep(.0,.75,rr))*(1.+.3*mother);
    col=skin*lit*(.68+.45*hgt)*(1.-.55*groove*groove)*(.9+.12*knuckle*smoothstep(.2,.5,rr))*(.88+.38*band)*(1.+.7*wv.x);
    col=mix(col,blush*lit*.8,.25*smoothstep(.7,1.,rr));
    // a thin bright line on the crest where the two facets meet
    col+=blush*.12*(1.-smoothstep(.0,.004+1.5*px,abs(arc)))*smoothstep(.2,.5,rr)*max(dot(rad,light.xy)*.5+.6,0.)*ribVis;
    // a crisp ink line down every rib valley: the eye reads the ribs by it
    float vd=(.5-abs(fu))*TAU*r/nr;
    col=mix(col,body*.03,(1.-smoothstep(.005,.005+1.5*px,vd))*smoothstep(.1,.25,rr)*.95*ribVis);
    // hats: glints run up the crests; snare: alternate ribs flash, the others duck
    float run=.5+.5*cos(TAU*(2.5*rr-1.3*uP5.w+.37*floor(u)));
    col+=mix(blush,vec3(1.,.9,.7),.4)*smoothstep(.55,1.,crest)*hats*run*run*.9;
    vec2 sh2=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
    float snr=max(sh2.x,sh2.y),altR=mod(floor(u),2.);
    col*=1.+snr*mix(-.55,.9,altR);
    col=mix(col,blush*1.2,snr*altR*smoothstep(.5,1.,rr)*.5);
#if HD>=1
    // star cactus: flecks of white wool over the broad ribs
    vec2 fv=vec2(u*3.,r*21.),ff=fract(fv)-.5;
    float fh=h21(floor(fv)+seed);
    float fl=(1.-smoothstep(.17,.30,length(ff*vec2(1.,1.4))))*step(.42,fh)*(1.-smoothstep(.025,.07,px))*star;
    col=mix(col,vec3(.55,.55,.5)*lit,fl*.7);
#endif
    // the woolly crown
    float cw=1.-smoothstep(.13,.19,r);
    float fz=.5+.5*sin(a*17.+r*60.);
    col=mix(col,mix(blush*.5,vec3(.62,.5,.42),.55)*(.55+.45*fz)*lit,cw*.85);
    col=mix(col,body*.04,(1.-smoothstep(px*.5,px*1.5+.012,-d))*.92);
  }
  col*=al;
  float A=al;
  // areoles down the crest: tufts of wool, each with a star of spines drawn past the rim
  float sp=mix(.15,.115,step(12.,nr))*mix(1.,.62,mother);
  float ac=phase+(floor(u)+.5)*TAU/nr;
  vec2 cd=vec2(cos(ac),sin(ac));
  // the areoles of neighbouring ribs sit half a step apart, as on a real cactus: a lattice, not rows of spokes
  float ko=.5*mod(floor(u),2.);
  float k0=clamp(floor(dot(p,cd)/sp+.5-ko)+ko,1.,floor(R*.97/sp));
  vec2 av=p-k0*sp*cd;
  float sv=(1.-smoothstep(.12,.40,px/sp))*vis;
  float wl=(1.-smoothstep(.017-px,.017+px,length(av)))*sv;
  float glint=.5+.5*cos(TAU*(uP5.w*1.3+k0*.37+floor(u)*.21));
  col=mix(col,mix(vec3(.5,.46,.42),vec3(1.,.85,.6),hats*glint)*(.7+.6*hi),wl*.88);
  A=max(A,wl*.92);
  // the spines are drawn on every tier: a cactus without its spines is a striped ball
  // a mother barrel's spines are long and thin and cross their neighbours' into a mesh, as on a golden barrel
  float L=(.068+.03*step(12.,nr))*mix(1.,1.75,mother)*(1.+.7*hats+.25*hi);
  if(sv>.01&&r<R+L+.02){
    float sm=chSpine(av,L,px,phase*1.7+k0)*sv*(1.-smoothstep(.06,.16,px/sp));
    vec3 needle=mix(vec3(1.,.74,.32),blush*1.2,.45)*(.75+1.1*hats*glint*glint+.7*hi*glint);
    col=mix(col,needle,sm*.95);
    A=max(A,sm*.95);
  }
  // crown flowers: buds by default, open on the drop
  {
    // the crown flowers open on the drop, and every snare pops them half open for a moment
    vec2 snF=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*4.);
    float fo=clamp(uP5.z+.25*step(.7,hs)+.6*max(snF.x,snF.y),0.,1.);
    float fN=mix(6.,11.,mother);
    float fk=floor(a/(TAU/fN)+.5);
    float fa=fk*TAU/fN;
    vec2 fdir=vec2(cos(fa),sin(fa)),fd=p-.17*fdir;
    float fs=(.04+.07*fo)*mix(1.,.6,mother);
    float fl=length(fd),fr=fl/fs,fc=dot(fd,fdir)/max(fl,1e-5);
    float c5=fc*(16.*fc*fc*fc*fc-20.*fc*fc+5.);
    float edge=mix(.8,.55+.45*sqrt(max(.5+.5*c5,0.)),fo);
    float fm=(1.-smoothstep(edge-px/fs,edge+px/fs,fr))*vis;
    vec3 petal=chFlw(pal)*(.6+.5*(1.-fr))*(1.+.6*hi);
    petal=mix(petal,vec3(1.,.8,.2),(1.-smoothstep(.15,.3,fr))*fo);
    col=mix(col,petal,fm);
    A=max(A,fm);
  }
  return vec4(col/max(A,.002),A);
}

// Draw youngest first. Transmission carries the edge coverage and contact
// shadow down to older leaves, and an opaque leaf hides the rest of the bowl.
vec4 chRosette(vec2 p,float radius,float px,float phase,vec4 pal,vec4 palB,
               vec3 light,float hi,float hats,vec2 origin,float wipe,float blendOrigin,
               float tone,int kind,float armBand,bool flowering,float lag,float mother){
  vec2 pos=p/radius;
  float r=length(pos), pixel=px/radius;
  ChSpecies sp=chSpecies(kind);
  float last=float(sp.count-1),blade=float(kind==3);
  float bu=uP3.y,breathe=min(bu,1.),shut=clamp(uP3.w,0.,1.);
  float spectrum=uM2[int(armBand/3.)][int(mod(armBand,3.))];
  float keyHat=smoothstep(.02,.34,uM1[2][2]);
  float wash=tone+.35*max(uP3.x,0.)+.25*keyHat;
  vec3 pigment=vec3(0.);
  float through=1.;
  if(flowering&&min(min(uP5.y-.06,.037-pixel),1.57-r)>0.){
    vec4 stalk=chFlowers(pos,pixel,phase,pal,blendOrigin*smoothstep(.05,.25,uP5.y));
    pigment=stalk.rgb;
    through=stalk.a;
  }
  if(kind==5){
    vec4 cc=chCactus(pos,pixel,phase,pal,wash+.5*spectrum,light,hi,hats,spectrum,chWave(lag),1.,tone*7.13+armBand*.37,mother);
    float ca=cc.a*blendOrigin,csh=(1.-smoothstep(.98,1.25,r/1.32))*blendOrigin;
    pigment=cc.rgb*ca;
    through=(1.-ca)*(1.-.5*csh*(1.-ca));
    sp.count=0;
  }
  // Younger leaves cannot reach beyond this conservative radial bound.
  float inner=max((r/1.3-.47)/2.08,0.);
  int first=int(floor(inner*inner*last));
  vec3 accA=chAcc(pal),accB=chAcc(palB);   // the tip accents, once per plant rather than once per leaf
  for(int i=CH0;i<55;i++){
    int index=first+i;
    if(max(float(index-sp.count)+.5,.001-through)>0.)break;
    float n=float(index),age=n/last;
    float born=(.017+.49*sqrt(age)+.493*age)*mix(1.,.87,blade);
    float size=(.205+.37*born)*mix(1.,1.24,blade);
    if(abs(r-born)>1.8*size+.3*born+.16)continue;
    float angle=phase+2.39996323*n;
    vec2 dir=vec2(cos(angle),sin(angle));
    float along=dot(pos,dir),across=dot(pos,vec2(-dir.y,dir.x));
    if(max(abs(across)-1.05*size*sp.proportion.y-pixel,max(born*.7-.91*size*sp.proportion.x-along,along-born*1.3-1.9*size*sp.proportion.x))>0.)continue;
    vec2 wave=chWave(.33*age+lag);
    float rolling=uP4.z*sin(TAU*age-2.*uP2.y);
    float open=(1.+.52*wave.x+.26*breathe+.16*spectrum*age+.18*rolling)*(1.-.30*shut*age);
    float root=born*(1.+.10*wave.x+.10*breathe+.05*spectrum+.07*rolling)*(1.-.34*shut*(1.-.4*age));
    float psi=length(origin+dir*(root*radius))*max(uZoom,.05)*1.1;
    float grow=1.-smoothstep(0.,.13,wipe*1.4-psi);
    if(wipe<=0.)grow=1.;
    if(grow<.015)continue;
    vec2 scale=size*sp.proportion*grow*vec2(open,1.09+.09*wave.x+.10*breathe);
    scale.x=min(scale.x,max(.32,(1.79-root)/.75));
    vec2 q=vec2(along-root,across)/scale;
    vec3 leaf=chLeaf(q,sp,blade);
    float d=leaf.x,pg=pixel/min(scale.x,scale.y);
    if(d>.16+pg)continue;
    float shadow=1.-smoothstep(-.033,.16+pg,d);
    float a=(1.-smoothstep(-pg,pg,d))*blendOrigin;
    float weight=through*a;
    through*=(1.-a)*(1.-(.49+.17*sp.cup)*shadow*shadow*blendOrigin);
    if(a<=0.)continue;
    float gradient=1.36*age+.20*rolling;
    float t=wash+gradient+wave.y-2.+.46*wave.x;
    vec2 hit=clamp((uP4.xy-.06*age)/.05,0.,1.)*exp(-max(uP4.xy-.06*age,0.)*3.24);
    vec4 palNow=pal;vec3 accNow=accA;
    if(uP5.x>=0.&&psi<uP5.x){palNow=palB;accNow=accB;}
    vec3 localLight=vec3(dot(light.xy,dir)+.42*wave.x,dot(light.xy,vec2(-dir.y,dir.x)),light.z);
    vec3 wax=chShade(q,leaf,pg,palNow,accNow,t,localLight,spectrum,wave.x,max(hit.x,hit.y),mod(n,2.),hi,hats,kind,sp.cup,n+floor(phase*71.));
    // the outer, older leaves lie lower and in the shade of the younger ones: each rosette darkens toward its rim,
    // so neighbouring plants are parted by depth and ink, not only by hue
    pigment+=wax*weight*(1.-.16*smoothstep(.5,1.,age));
  }
  return vec4(pigment,through);
}

// Bead leaves sit on a stem that follows the mapped row. Small pebbles in the
// open soil have the same footprint fade as the finest beads.
vec3 chGround(vec2 z,vec2 g,float pg,float px,vec4 pal,float t,vec3 under,float visible,vec2 zc,float carpet){
  vec2 grit=z*10.;
  vec2 stoneId=floor(grit),stone=fract(grit)-.5;
  float speck=h21(stoneId);
  stone-=vec2(speck-.5,fract(speck*11.1)-.5)*.34;
  // pebbles: rounded stones, lit from the garden's light, each in its own ink of shadow
  // pebbles of different sizes and shapes, not a grid of dots
  float prad=.1+.17*fract(speck*7.3);
  float pr=length((rot(speck*9.)*stone)*vec2(1.,1.2+.5*fract(speck*3.1)));
  float pebble=(1.-smoothstep(prad,prad+.03+px*10.,pr))*step(.62,speck)*(1.-smoothstep(.1,.4,px*10.));
  float pshade=(1.-smoothstep(prad,prad+.14,pr))*step(.62,speck);
  vec3 soil=vec3(.035,.022,.016)*(1.+.28*speck)*(1.-.6*pshade);
  float y=g.y-.24*cos(PI*g.x);
  float stem=fract(y+.5)-.5;
  float stemMask=1.-smoothstep(.012,.027+pg,abs(stem));
  float node=floor(g.x*4.);
  float hold=.087+.029*h21(vec2(node,floor(y+.5)));
  vec2 b=vec2((fract(g.x*4.)-.5)*.31,stem-(.10+.01*cos(node*17.))*mix(-1.,1.,mod(node,2.)));
  float beadR=length(b*vec2(.92,1.25));
  float bead=1.-smoothstep(hold-pg,hold+pg,beadR);
  float recess=(1.-smoothstep(hold,hold+.065,beadR))*(1.-bead);
  float tiny=1.-smoothstep(.044,.13,pg);
  vec3 shoot=chRamp(pal,t);
  soil=mix(soil,mix(vec3(.36,.32,.27),shoot*.4,.2)*(.7+.5*fract(speck*5.7))*(1.-.5*smoothstep(.0,prad,length(stone+vec2(.3,-.25)*prad))),pebble);
  float roundness=sqrt(max(1.-pow(min(beadR/hold,1.),2.),0.));
  float slash=1.-smoothstep(.035,.16,abs(b.x+.28*b.y+.017));
  float glint=clamp(uHat+uM1[2][2],0.,1.);
  vec3 pea=shoot*(.22+.57*roundness+.21*slash)*(1.+.36*uP3.y+.45*glint*slash);
  soil*=1.-.62*recess*tiny;
  soil=mix(soil,mix(shoot*.37,vec3(.17,.095,.033),.40),stemMask*.73*tiny);
  soil=mix(soil,pea,bead*tiny);
  // far out the under-garden is finer than a pixel: the ground takes its average colour, cell by cell,
  // so the gaps of a wide view read as a dense carpet of small plants, never as black voids
  float ch=h21(floor(zc)),ch2=fract(ch*7.13);
  vec3 rug=shoot*mix(1.,.6,step(.6,ch2))*(.42+.38*ch)*(1.+.5*uP3.y);
  soil=mix(soil,rug,carpet*.9);
  // the kick's swell runs through the ground too, and a snare lifts the beads: the soil between plants is never dead
  vec2 gw=chWave(.1*sqrt(length(z)));
  vec2 gs2=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
  soil*=1.+.8*gw.x+.6*max(gs2.x,gs2.y)*bead*tiny;
  soil+=shoot*.24*gw.x;   // the swell itself shows as a ring of the family's colour running out across the ground
  return mix(under,soil,visible);
}

// The nursery: one pot per cell of a hex lattice (cells .75 apart). Sizes come in clusters, a few cells stay
// empty, each pot is pushed off its cell centre as far as its size allows, so the pot never leaves its cell.
// The centre cell holds the mother's big pot and its six neighbours make room for it.
vec4 chPotAt(vec2 c,float al){
  float h=h21(c*3.7+floor(al*17.)),pr=length(c);
  float field=fract(sin(dot(floor(c*.45+al),vec2(1.7,9.2)))*43.7);
  float R=mix(.25,.365,clamp(.6*field+.5*fract(h*5.3)-.05,0.,1.))*step(.08,fract(h*7.7));
  vec2 ctr=c+max(.37-R,0.)*fract(h*9.1)*vec2(cos(h*19.),sin(h*19.));
  float mom=step(pr,.1);
  return vec4(mix(ctr,vec2(0.),mom),mix(R*(1.-step(pr,.9)),.66,mom),h);
}

// One formation. Layouts 0-3: the conformal maps carry the rows (the pole rosette
// is in world space and overlaps the mapped bed). Layouts 4-5 are gardens in world
// space, so zooming out shows more and more of them: 4 is a phyllotactic garden,
// a whole bed of rosettes set on the golden angle like the leaves of one giant
// rosette; 5 is rings of rosettes round a mother plant, alternate rings turning
// against each other. Both draw inner plants over outer ones in one global order.
// A pot's outline in this pixel: x = rim distance (1 at the rim; tilted pots are ellipses), y = side-wall
// distance (the body shows below the rim, more for a taller pot), z = the pot's size with the kick's punch.
vec3 chPotGeo(vec2 z,vec2 c,float R,float h,out vec2 d,out vec2 off){
  float hgt=fract(h*13.3),S=R*(1.+.045*chWave(.1*sqrt(length(c))).x);
  off=vec2(.42,-.9)*mix(min(R*(.1+.28*hgt),max(.37-R,0.)+.03),.1,step(.5,R));
  d=z-c;
  if(fract(h*3.3)>.8&&R<.5){d=rot(h*TAU*7.)*d;d.y/=.84;}
  return vec3(length(d)/S,length(z-c+off)/S,S);
}

vec3 chWall(vec2 p,vec4 M,vec3 under,float wipe){
  int c0=int(M.x+.5);
  int lay=c0&7,pal=(c0>>12)&15,spiral=((c0>>16)&3)-1,bandK=1+((c0>>18)&3),armI=(c0>>20)&3;
  int poleKind=((c0>>3)&7)%5,motherKind=((c0>>3)&7)==5?5:poleKind;
  float H=.433,zm=max(uZoom,.05),ang=M.z,al=M.w;
  int palB=int(M.y/16.)&15;
  vec4 FA=chFam(pal),FB=chFam(palB);
  bool garden=lay>=4;
  float N=64.;
  if((c0>>22)==1&&lay!=2)N=128.;
  if(garden)N=32.;
  vec2 z=rot(ang)*p/zm/(1.+.018*uP3.x+.22*uP3.w);
  bool twin=lay==1;
  int spE=spiral;
  if(twin||lay==2||garden)spE=0;
  vec2 cR=vec2(1.,-float(spE)*2.*H)/TAU;
  vec2 fp;float flp=1.;
  vec2 w;
  if(garden){vec2 L=chLog(z);w=N*chMul(cR,L);fp=N*chMul(cR,chDiv(vec2(1.,0.),z));}
  else w=chMap(z,lay,al,N,cR,fp,flp);
  float side=1.;
  if(twin){side=mix(1.,-1.,step(0.,w.x));w.x=-abs(w.x);}
  vec2 pitch=vec2(8.*H,4.);
  vec2 g=mod(w-vec2(uP2.x*H,0.),vec2(128.*H,N))/pitch;
  float px=1./(uRes.y*zm),pxw=px*max(length(fp),1e-6);
  vec2 origin=garden?vec2(0.):chRosetteOrigin(z,lay,al);
  float reg=3.*(1.+step(3.,float(bandK)));
  float around=6.*float(armI<2);
  float baseTone=reg*(g.x/16.)+around*(g.y*pitch.y/N);
  float psi=length(z)*zm*1.1;
  float cover=1.;
  if(wipe>0.)cover=1.-smoothstep(-.09,.10,wipe*1.4-psi);
  vec3 target=vec3(.022,.009,.008);
  if(under.x>=0.)target=under;
  float hh=max(max(uO2.z,uO2.w),uHat),hi=clamp(uM2[2][2],0.,1.);
  vec3 light=normalize(vec3(cos(uP3.z),sin(uP3.z),.9));
  // garden set-up, once per pixel. Vogel: rosette n sits at radius c(n+s)^b, angle n times the golden angle;
  // the two Fibonacci steps that are shortest here span the local lattice, which is solved for the nearest plants.
  float gs=uP2.x,rz=length(z),thz=atan(z.y,z.x+1e-9);
  float vc=.145,vb=.56,vF1=2.,vF2=3.,vN=0.,vi0=0.,vj0=0.;
  float arms=mix(8.,13.,float(armI&1))+8.*float(armI>>1),megaN=mix(8.,6.,float(armI>>1)),megaTw=mix(.16,-.16,float(armI&1));
  if(lay==4){
    float np=pow(max(rz,1e-4)/vc,1./vb)-gs;
    vN=floor(np);
    float ns=max(np+gs,1.);
    float a=vc*vb*pow(ns,vb-1.);
    float kf=max(floor(log(sqrt(TAU*ns/(2.236*vb))*2.236)/.481212),3.);
    vF1=floor(pow(1.618034,kf)/2.236068+.5);vF2=floor(pow(1.618034,kf+1.)/2.236068+.5);
    float e1=vF1*CH_GA-floor(vF1*CH_GA+.5),e2=vF2*CH_GA-floor(vF2*CH_GA+.5);
    vec2 B1=vec2(vF1*a,TAU*e1*rz),B2=vec2(vF2*a,TAU*e2*rz);
    float dth=thz-TAU*fract(vN*CH_GA);dth-=TAU*floor(dth/TAU+.5);
    vec2 P=vec2((np-vN)*a,dth*rz);
    float det=B1.x*B2.y-B1.y*B2.x;
    vi0=floor((P.x*B2.y-P.y*B2.x)/det+.5);vj0=floor((B1.x*P.y-B1.y*P.x)/det+.5);
  }
  float rd=.36,rk0=floor(rz/rd+.5);
  // the nursery: glazed pots on a hex lattice. Far out their glazes draw a mandala of rings and sectors.
  vec2 potC=vec2(0.);float potH=0.,potR=.33,potIn=9.;
  vec4 pA=vec4(0.),pB=vec4(0.);
  if(lay==6){
    vec2 hx=vec2(.75,1.299);
    vec2 c1=hx*floor(z/hx+.5),c2=hx*floor((z-.5*hx)/hx+.5)+.5*hx;
    bool near1=dot(z-c1,z-c1)<dot(z-c2,z-c2);
    vec2 cA=near1?c1:c2,cB=near1?c2:c1;
    if(dot(z,z)<.55)cA=vec2(0.);
    pA=chPotAt(cA,al);pB=chPotAt(cB,al);
    potC=pA.xy;potR=max(pA.z,1e-3);potH=pA.w;
    {vec2 dd,oo;vec3 gq=chPotGeo(z,potC,potR,potH,dd,oo);potIn=min(gq.x,gq.y);}
    // the plants of the two nearest pots, in one global order (higher hash first)
    if(pB.w>pA.w){vec4 tq=pA;pA=pB;pB=tq;}
  }
  vec3 pigment=vec3(0.);
  float through=1.;
  // Work youngest/highest plants first. The two candidates on each side of a
  // staggered row remain in the search across its seam, including during kicks.
  // The under-garden: a lit carpet of medium rosettes and small pups seen in the gaps. It is further away,
  // so a zoom moves it less than the bed above it. Two staggered grids; grid A over grid B and
  // even columns over odd ones, the same in every pixel.
  float zbS=pow(zm,.24),sb=.17;
  vec2 zb=z*zbS;
  for(int i=CH0;i<14;i++){
    if(min(through,cover)<.001)break;
    if(lay==5&&i>6&&i<10)continue;
    vec2 q=z-origin,center=origin;
    float radius=garden?(lay==6?.42:.31):.41,pixel=px,phase=al+.30*float(spE);
    float tone=.86+.23*al,armBand=mod(floor(al*7.),8.),spin=1.,lag=0.,lift=1.,alt=0.;
    float visible=cover;
    bool flowering=true;
    int kind=motherKind;
    if(i>=10){
      // the carpet: grid A holds medium rosettes and cacti, grid B the small pups in the gaps between them
      float m=float(i-10),gB=step(1.5,m),sc=mix(.27,.15,gB);
      vec2 cell=sc*vec2(1.,1.732),off=vec2(.5)*gB;
      vec2 u=zb/cell-off,ci=floor(u+.5);
      float cx2=ci.x+mix(-1.,1.,step(ci.x,u.x));
      float ev=mix(ci.x,cx2,mod(ci.x,2.)),od=mix(cx2,ci.x,mod(ci.x,2.));
      float cx=mix(ev,od,mod(m,2.));
      float h=h21(vec2(cx,ci.y)+gB*vec2(91.,37.)+floor(al*17.));
      float h2=fract(h*17.37);
      vec2 site=(vec2(cx,ci.y)+off+.18*(vec2(h,h2)-.5))*cell;
      center=site/zbS;
      radius=(.36+.10*h2)*sc/zbS;
      q=z-center;
      kind=(int(floor(h2*5.))+poleKind+2)%5;
      if(fract(h*7.31)<.16)kind=5;
      phase=h*TAU;
      tone=3.+1.6*h+.35*floor(length(site)*2.2)-1.4*gB;
      alt=1.;
      armBand=mod(cx+ci.y,8.);
      spin=-1.;
      lag=.15+.10*sqrt(length(site));
      lift=mix(1.,.82,gB)*(1.-.5*(1.-smoothstep(1.,1.32,potIn)));
      flowering=false;
      visible*=smoothstep(1.-px/potR,1.+px/potR,potIn);
      visible*=1.-smoothstep(.07,.24,pixel/radius);
      if(max(dot(q,q)-3.7249*radius*radius,.002-visible)>0.)continue;
    }
    else if(i>0&&lay==6){
      if(i>2)continue;
      vec4 pp=i==1?pA:pB;
      if(pp.z<.01||pp.z>.5)continue;
      {
        float h=pp.w,h2=fract(h*17.37);
        center=pp.xy;q=z-center;
        kind=(int(floor(h2*5.))+poleKind)%5;
        if(fract(h*7.31)<.28)kind=5;
        // the plant spills over its rim (leaves reach past the pot onto the neighbours)
        radius=pp.z*.6*(.85+.35*h2);
        float pring=floor(length(center)/1.55+.35);
        phase=h*TAU;tone=1.25*pring+.9*fract(h*3.1)+2.;alt=step(.5,fract(h*2.9));armBand=mod(floor(h*8.),8.);
        spin=mix(1.,-1.,alt);lag=.1*sqrt(length(center));flowering=h>.8;
        visible*=1.-smoothstep(.15,.50,pixel/radius);
        if(max(dot(q,q)-3.7249*radius*radius,.002-visible)>0.)continue;
      }
    }
    else if(i>0&&garden){
      // one global order: inner plants first, so a leaf is over or under its neighbour the same way in every pixel
      float h,ringKind=-1.;
      if(lay==4){
        float m=float(i-1);
        float di,dj;
        // the nine Fibonacci offsets sorted by index: (-1,-1)(0,-1)(-1,0)(1,-1)(0,0)(-1,1)(1,0)(0,1)(1,1)
        di=dot(vec4(-1.,0.,-1.,1.),step(abs(vec4(0.,1.,2.,3.)-m),vec4(.5)))+dot(vec4(0.,-1.,1.,0.),step(abs(vec4(4.,5.,6.,7.)-m),vec4(.5)))+step(7.5,m);
        dj=dot(vec4(-1.,-1.,0.,-1.),step(abs(vec4(0.,1.,2.,3.)-m),vec4(.5)))+dot(vec4(0.,1.,0.,1.),step(abs(vec4(4.,5.,6.,7.)-m),vec4(.5)))+step(7.5,m);
        float n=vN+(vi0+di)*vF1+(vj0+dj)*vF2;
        float ns=n+gs;
        if(ns<1.5)continue;
        float rn=vc*pow(ns,vb),tn=TAU*fract(n*CH_GA);
        center=rn*vec2(cos(tn),sin(tn));
        float area=TAU*vb*vc*vc*pow(ns,2.*vb-1.);
        radius=.45*sqrt(1.1547*area)*smoothstep(1.5,6.,ns);
        h=h21(vec2(n,floor(al*17.)));
        tone=6.*fract(n/arms)+.25*fract(h*7.3);
        alt=step(0.,sin(3.*tn+2.2*log(max(rn,.05))));
        // Far out the whole bed is one giant rosette: each plant takes the colour of the giant leaf
        // it stands in, heart to tip, and the plants between giant leaves sit lower, smaller and darker.
        float mAmt=smoothstep(.9,2.4,rn);
        if(mAmt>0.){
          float lr=log(rn);
          vec2 mw=vec2(lr*megaN/(TAU*1.35),tn*megaN/TAU+megaTw*lr*megaN/TAU);
          float mrow=floor(mw.x),mst=.5*mod(mrow,2.);
          float mcol=floor(mw.y+mst);
          vec2 mf=vec2(fract(mw.x),fract(mw.y+mst)-.5);
          // the echeveria outline of chLeaf, written out (shoulder .6): inside where |y| is under the width
          float mb=max((.6-mf.x)/.6,(mf.x-.6)*2.5);
          float inLeaf=step(abs(mf.y)*1.05,.43*(1.-mb*mb));
          float mt=.85*mrow+6.*fract(mcol*.381966)+1.5*mf.x;
          alt=mix(alt,mod(mcol+mrow,2.),step(.5,mAmt));
          tone=mix(tone,mix(mt+3.,mt,inLeaf)+.2*fract(h*7.3),mAmt);
          lift=mix(1.,.45,mAmt*(1.-inLeaf));
          radius*=mix(1.,mix(.66,1.08,inLeaf),mAmt);
        }
        armBand=mod(n,8.);
        spin=mix(1.,-1.,mod(n,2.));
        lag=.10*sqrt(rn);
      } else {
        float m=float(i-1),k=rk0+floor(m/2.)-1.;
        if(k<1.)continue;
        float R=rd*k+.06,Mk=2.*floor(PI*k+.5);
        float dir=mix(1.,-1.,mod(k,2.));
        float turn=dir*gs/Mk;
        float a=(thz/TAU-turn)*Mk,j0=floor(a);
        // even slots over odd ones: the ring weaves the same way all round
        float j=j0+mod(j0+mod(m,2.),2.);
        float tn=TAU*(j/Mk+turn);
        center=R*vec2(cos(tn),sin(tn));
        h=h21(vec2(k*37.+mod(j,Mk),floor(al*17.)));
        radius=(.40*rd)*(1.-.16*mod(j,2.));
        tone=1.45*k+.55*mod(j,2.);
        alt=step(.5,fract(k*.618+.3));   // the two families fall on the rings irregularly, never a plain stripe pattern
        ringKind=mod(k*3.+mod(j,2.)*2.*step(4.,k),6.);
        armBand=mod(k,8.);
        spin=dir;
        lag=.10*sqrt(R);
      }
      float h2=fract(h*17.37);
      kind=(int(floor(h2*5.))+poleKind)%5;
      if(fract(h*7.31)<.18)kind=5;
      if(ringKind>=0.)kind=ringKind>4.5?5:(int(ringKind)+poleKind)%5;
      else{if(h<.20)radius*=.66;
      if(h>.86)radius*=1.12;}
      flowering=h>.86;
      q=z-center;
      phase=h*TAU;
      visible*=1.-smoothstep(.15,.50,pixel/max(radius,1e-4));
      if(max(max(1e-3-radius,dot(q,q)-3.7249*radius*radius),.002-visible)>0.)continue;
    }
    else if(i>0){
      float row=floor(g.x+.5)+float((i-1)/3)-1.;
      float offset=.24*mix(1.,-1.,mod(row,2.));
      float j=floor(g.y-offset+.5)+float((i-1)%3)-1.;
      vec2 id=vec2(mod(row,16.),mod(j,N/pitch.y));
      float h=h21(id+floor(al*17.));
      float h2=fract(h*17.37);
      kind=(int(floor(h2*5.))+poleKind)%5;
      if(fract(h*7.31)<.15)kind=5;
      vec2 site=vec2(row,j+offset)+vec2(h-.5,h2-.5)*.16;
      q=(g-site)*pitch;
      radius=1.66+.55*h2;   // a little smaller than the row pitch, so dark soil and bead stems show between the plants
      if(h<.23)radius*=.61;
      if(h>.86)radius*=1.065;
      if(kind==3)radius=min(radius,2.30);
      flowering=h>.86;
      pixel=pxw;
      visible*=1.-smoothstep(.15,.50,pixel/radius);
      if(max(dot(q,q)-3.7249*radius*radius,.002-visible)>0.)continue;
      vec2 d=chDiv(vec2(side*q.x,q.y),fp);d.y*=flp;
      center=z-d;
      phase=.9*al+h*TAU;
      tone=reg*id.x/16.+around*id.y*pitch.y/N+.24*h2;
      alt=mod(floor(id.x/2.),2.);
      armBand=mod(id.x,8.);
      spin=mix(1.,-1.,mod(id.x+id.y,2.));
      lag=.06*length(id-vec2(8.,0.));
    }
    // a mother barrel cactus stands smaller than a mother rosette: a cactus that size is one plain dome filling the view
    if(i==0&&kind==5)radius*=.62;
    if(dot(q,q)>3.7249*radius*radius)continue;
    vec4 fA=mix(FA,FB,alt),fB=mix(FB,FA,alt);
    vec4 plant=chRosette(q,radius,pixel,phase+spin*uP2.y,fA,fB,light,hi,hh,center,wipe,visible,tone,kind,armBand,flowering,lag,float(i==0));
    pigment+=through*plant.rgb*lift;
    through*=plant.a;
  }
  if(through>.001){
    float t=baseTone+uP2.z+.9*uP3.y;
    vec4 gF=FA;
    if(uP5.x>=0.&&psi<uP5.x)gF=FB;
    target=chGround(z,g,pxw/pitch.y,px,gF,t,target,cover,zb/(sb*vec2(1.,1.732)),smoothstep(.05,.2,px*zbS/.07));
    if(lay==6){
      // the pot: a glazed rim with painted ornament that ticks round one motif per kick, the inner wall, the soil
      vec2 d,potOff;
      vec3 gq=chPotGeo(z,potC,potR,potH,d,potOff);
      float rr=gq.x,potRB=gq.y,potS=gq.z,th=atan(d.y,d.x+1e-9),ppx=px/potS;
      float aR=1.-smoothstep(1.-ppx,1.+ppx,rr),aB=1.-smoothstep(1.-ppx,1.+ppx,potRB);
      float a=max(aR,aB)*cover;
      target*=1.-.62*(1.-smoothstep(1.,1.32,min(rr,potRB)))*cover;
      if(a>0.){
        vec2 potW=chWave(.1*sqrt(length(potC)));
        float pr=length(potC),pth=atan(potC.y,potC.x+1e-9);
        float ring=floor(pr/1.55+.35);
        float sec=floor((pth/TAU+.5)*(6.+3.*ring)+.5*ring);
        float potAlt=mod(ring+sec,2.),potT=1.25*ring+.9*fract(sec*.618)+.2*potH;
        vec4 gp=mix(FA,FB,potAlt);
        float gt=potT+potW.y+.4*potW.x;
        vec3 glaze=chRamp(gp,gt)*(.8+.45*uP3.y+.6*potW.x),paint=mix(chFlw(gp),chAcc(gp),step(.5,fract(potH*9.1)))*(.75+.25*fract(potH*5.7));
        vec2 rad=d/max(length(d),1e-6);
        float rimP=clamp((rr-.76)/.24,0.,1.);
        vec3 n=normalize(vec3(rad*(-cos(PI*rimP)),.25+sin(PI*rimP)));
        float lit=.28+.85*max(dot(n,light),0.);
        float spec=max(dot(n,normalize(light+vec3(0.,0.,1.))),0.);spec*=spec;spec*=spec;spec*=spec;spec*=spec;spec*=spec;
        float pb=floor(mod(potH*8.,8.));
        float pband=uM2[int(pb/3.)][int(mod(pb,3.))];
        float M=20.+8.*floor(potH*3.);
        float u=th*M/TAU+uP2.x*mix(1.,-1.,potAlt);
        vec2 o=vec2((fract(u)-.5)*TAU*.88/M,rr-.88);
        float st=floor(fract(potH*3.7)*4.);
        float mDot=1.-smoothstep(.026-ppx,.026+ppx,length(o));
        float mChev=(1.-smoothstep(.014-ppx,.014+ppx,abs(o.y+.05-abs(o.x)*1.3)))*step(abs(o.y),.085);
#if HD>=1
        float mScal=(1.-smoothstep(.013-ppx,.013+ppx,abs(length(o-vec2(0.,-.075))-.085)))*step(-.075,o.y);
        float mLoz=1.-smoothstep(.05-ppx,.05+ppx,abs(o.x)*1.7+abs(o.y));
        float orn=dot(vec4(mDot,mChev,mScal,mLoz),step(abs(vec4(0.,1.,2.,3.)-st),vec4(.5)));
#else
        float orn=mix(mDot,mChev,mod(st,2.));
#endif
        orn*=(1.-smoothstep(.025,.07,ppx))*step(.76,rr);
        float lines=max(1.-smoothstep(.009,.009+ppx,abs(rr-.785)),1.-smoothstep(.009,.009+ppx,abs(rr-.972)))*(1.-smoothstep(.03,.08,ppx));
        float glint=.5+.5*cos(TAU*(uP5.w+fract(u/M)*3.+potH));
        vec3 rim=glaze*lit;
        rim=mix(rim,paint*(.55+.5*lit)*(.6+1.2*pband+.8*hi*glint+.6*potW.x),orn);
        rim=mix(rim,glaze*.05,lines*.9);
        rim+=vec3(1.,.95,.88)*spec*(.35+.9*hh);
        // snare: alternate pots flash their glaze; hats: a glint runs round each rim
        vec2 ph2=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
        float psn=max(ph2.x,ph2.y);
        rim*=1.+psn*mix(-.5,.85,potAlt);
        float run=.5+.5*cos(TAU*(th/TAU*3.-1.5*uP5.w+potH));
        rim+=paint*hh*run*run*run*smoothstep(.8,.9,rr)*(1.-smoothstep(.95,.99,rr))*.9;
        // inner wall: shaded on the side away from the light
        float wallL=.12+.42*max(dot(-rad,light.xy),0.);
        vec3 wall=glaze*wallL*(.5+.5*smoothstep(.62,.76,rr));
        vec3 soil=vec3(.04,.022,.014);
#if HD>=1
        // soil with a top dressing of coloured grit
        vec2 gg=d/potS*15.,gf=fract(gg)-.5;
        float gh=h21(floor(gg)+potH*31.);
        float peb=(1.-smoothstep(.22,.42,length(gf)))*step(.45,gh)*(1.-smoothstep(.05,.14,ppx*15.));
        soil*=.85+.5*gh;
        soil=mix(soil,mix(paint,glaze,gh)*.3*(.6+.6*gh),peb);
#endif
        soil*=.45+.55*smoothstep(.62,.40,rr);
        vec3 pc=mix(soil,wall,smoothstep(.62-ppx,.64+ppx,rr));
        pc=mix(pc,rim,smoothstep(.76-ppx,.76+ppx,rr));
        pc=mix(pc,glaze*.04,(1.-smoothstep(ppx*.5,ppx*1.5+.012,1.-rr))*.9);
        // the side wall below the rim (the pot's height), lit from the side, with a painted band
        vec2 bd=normalize(z-potC+potOff+1e-6);
        vec3 wallOut=glaze*(.16+.62*max(dot(bd,light.xy),0.))*(.65+.35*smoothstep(.5,1.,potRB));
        wallOut=mix(wallOut,paint*.75,(1.-smoothstep(.03,.05+ppx,abs(potRB-.78)))*.85);
        wallOut=mix(wallOut,glaze*.04,(1.-smoothstep(ppx*.5,ppx*1.5+.012,1.-potRB))*.9);
        pc=mix(wallOut,pc,aR);
        target=mix(target,pc,a);
      }
    }
  }
  vec3 col=pigment+through*target;
  float lum=dot(col,vec3(.2126,.7152,.0722));
  col=max(lum+(col-lum)*1.18,0.);
  return col/max(1.,max(col.r,max(col.g,col.b)));
}

// Moths: pollinators flying through the garden in lanes, alternate lanes the other way. On every beat each
// one hops up (it grows a little and its shadow slides away below it); hats beat the wings; highs light the
// eyespots; the wings carry the garden's two palettes. One moth per lane slot, so one candidate per pixel.
vec3 chMothShape(vec2 q,float open){
  float yy=abs(q.y)/open;
  float rho=length(vec2(q.x,yy)),th=atan(yy,q.x);
  float sF=clamp((th-.18)/1.36,0.,1.),sH=clamp((th-1.3)/1.62,0.,1.);
  float sc=1.-.05*(.5+.5*cos(th*26.));
  float RF=pow(sin(PI*sF),.55)*(1.-.2*sF)*sc,RH=.74*pow(sin(PI*sH),.5)*sc;
  float body=length(vec2(max(abs(q.x+.05)-.36,0.),q.y))-.05;
  return vec3(min(min(rho-RF,rho-RH)*open,body),rho-RF,rho-RH);
}
vec3 chMoths(vec2 p,vec3 col,vec4 pal,vec4 palB){
  float zm=max(uZoom,.05),px=1./(uRes.y*zm);
  vec2 z=rot(uSeed.x*TAU+.7)*p/zm;
  float row=floor(z.y/1.35+.5),dir=mix(1.,-1.,mod(row,2.));
  float hr=h21(vec2(row,7.3)+uSeed.yz*13.);
  float v=(.17+.08*hr)*dir,T=mod(uMT,3600.)*v;
  float k=floor((z.x-T)/1.75+.5);
  float h=h21(vec2(k,row)+uSeed.yz*17.),h2=fract(h*13.7);
  float lift=(1.-uBeat)*(1.-uBeat)*smoothstep(0.,.07,uBeat)*(.35+.65*clamp(1.5*uLevel,0.,1.));
  float sz=.155*(.85+.3*h2)*(1.+.2*lift);
  float fade=step(.4,h)*(1.-smoothstep(.06,.14,px/sz));
  if(fade>.01){
    float ph=mod(uMT,3600.)*(.8+.4*h2)+h*TAU;
    vec2 c=vec2((k+.3*(h2-.5))*1.75+T,row*1.35+.3*sin(ph));
    vec2 hv=normalize(vec2(v,.3*(.8+.4*h2)*cos(ph)));
    float hatF=smoothstep(.02,.4,uM1[2][2]);
    float flap=.5+.5*cos(TAU*(uTime*(2.+.5*h2)+h));
    float open=mix(.95,.3,flap*(.35+.65*hatF));
    vec2 so=vec2(.5,-.7)*sz*(.45+1.3*lift);
    vec2 d=z-c-so;
    vec2 sq=vec2(dot(d,hv),dot(d,vec2(-hv.y,hv.x)))/sz;
    col*=1.-.55*fade*(1.-smoothstep(.55,1.05,length(sq*vec2(1.15,.95/open))));
    d=z-c;
    vec2 q=vec2(dot(d,hv),dot(d,vec2(-hv.y,hv.x)))/sz;
    vec3 m=chMothShape(q,open);
    float pq=px/sz;
    float a=(1.-smoothstep(-pq,pq,m.x))*fade;
    if(a>0.){
      float yy=abs(q.y)/open,rho=length(vec2(q.x,yy)),th=atan(yy,q.x);
      float hind=step(0.,m.y)*step(m.z,0.);
      vec4 wp=h2<.5?pal:palB;
      float t0=6.*fract(h*3.1)+uP2.z;
      vec3 cA=chRamp(wp,t0+2.2*hind),cB=chAcc(wp);
      vec3 wing=mix(cA,chFlw(wp),.3*smoothstep(.1,.9,rho))*(.36+.3*open);   // dusky wings: a moth, not a cartoon butterfly
#if HD>=1
      float vn=abs(fract(th*2.8)-.5)*rho;
      wing*=1.-.55*(1.-smoothstep(.012,.024+pq,vn))*smoothstep(.15,.4,rho);
      // dark border with a row of pale spots
      float edge=max(-m.y*(1.-hind),-m.z*hind);
      float border=1.-smoothstep(.12,.15+pq,edge);
      vec2 sv=vec2((fract(th*4.5)-.5)*rho*1.4,edge-.075);
      float spot=(1.-smoothstep(.028,.028+pq,length(sv)))*border;
      wing=mix(wing,cB*.06,border*.92);
      wing=mix(wing,vec3(1.,.9,.7)*(.7+.6*uHigh),spot);
#else
      float border=1.-smoothstep(.12,.15+pq,max(-m.y*(1.-hind),-m.z*hind));
      wing=mix(wing,cB*.06,border*.92);
#endif
      // eyespots: hindwing and forewing tip
      vec2 e1=vec2(q.x,yy)-.42*vec2(cos(2.15),sin(2.15)),e2=vec2(q.x,yy)-.66*vec2(cos(.72),sin(.72));
      float er=min(length(e1)/.11,length(e2)/.075);
      vec3 eye=mix(cB*(1.+1.6*uHigh),vec3(.02),step(.45,er)*(1.-step(.68,er)));
      eye=mix(eye,vec3(1.,.95,.85),1.-step(.22,er));
      wing=mix(wing,eye,1.-smoothstep(1.-pq*8.,1.,er));
      wing=mix(wing,wing*.08,1.-smoothstep(.02,.045+pq,abs(min(m.y,m.z))));
      // body and antennae
      float b=length(vec2(max(abs(q.x+.05)-.36,0.),q.y))-.05;
      vec3 bc=mix(vec3(.05,.03,.04),cB*.5,.5+.5*cos(q.x*60.));
      wing=mix(wing,bc,1.-smoothstep(-pq,pq,b));
      col=mix(col,wing,a);
    }
    vec2 an=vec2(q.x-.32,abs(q.y));
    vec2 ad=vec2(.84,.54);
    float at=clamp(dot(an,ad),0.,.5);
    float ant=(1.-smoothstep(.012,.012+pq,length(an-at*ad)))*fade;
    ant=max(ant,(1.-smoothstep(.035,.035+pq,length(an-.5*ad)))*fade);
    col=mix(col,vec3(.03,.02,.03),ant*step(.3,q.x));
  }
  return col;
}

void realm(){
  vec2 p=scr();
  vec4 MA=vec4(uM1[0][0],uM1[0][1],uM1[0][2],uM1[1][0]),MB=vec4(uM1[1][1],uM1[1][2],uM1[2][0],uM1[2][1]);
  float wp=uP2.w;
  // one chWall call site; the loop runs the formations under a wipe and, at the top tiers, the sub-pixel samples
  bool needB=wp>0.&&length(p)<wp*1.4+.14;
  int nP=wp>0.?2:1;
#if HD>=2
  // sub-pixel samples of the whole picture from Cinema up: 5, Insane 7, Extreme 10, Offline 15 (at the tier's own Detail).
  // Native draws one sample: every edge is already anti-aliased by its own pixel footprint, and one sample stays sharper.
  int nSS=clamp(int(uDetail*1.4+1.25),1,HD>=5?16:(HD>=4?10:(HD>=3?7:5)));
  vec3 acc=vec3(0.);
  for(int ss=CH0;ss<nSS;ss++){
    float fs=float(ss)+.5,a0=fs*2.399963;vec2 po=nSS>1?vec2(cos(a0),sin(a0))*sqrt(fs/float(nSS))*.7/uRes.y:vec2(0.);
    vec3 col=vec3(-1.);
    for(int k=CH0;k<nP;k++){
      if(k==0&&nP>1&&!needB)continue;
      col=chWall(p+po,(k==0&&nP>1)?MB:MA,col,k==0?0.:wp);
    }
    acc+=col;
  }
  vec3 col=acc/float(nSS);
#else
  // the base tier: one sample, so no sample loop around the formations
  vec3 col=vec3(-1.);
  for(int k=CH0;k<nP;k++){
    if(k==0&&nP>1&&!needB)continue;
    col=chWall(p,(k==0&&nP>1)?MB:MA,col,k==0?0.:wp);
  }
#endif
  {int c0=int(MA.x+.5);col=chMoths(p,col,chFam((c0>>12)&15),chFam(int(MA.y/16.)&15));}
#if HD>=1
  // averaging fine wire, ink and enamel inside a pixel greys it a little: give the chroma back so the detail tiers stay as saturated as High
  {float lm=dot(col,vec3(.2126,.7152,.0722));col=max(lm+(col-lm)*(HD>=2?1.12:1.07),0.);float mx=max(col.r,max(col.g,col.b));col*=mx>1.?1./mx:1.;}
#endif
  float hr=.13*sin(uHue*TAU),hc=cos(hr),hs=sin(hr),h3=(1.-hc)/3.,hq=hs*.57735;
  fragColor=vec4(max(mat3(hc+h3,h3+hq,h3-hq,h3-hq,hc+h3,h3+hq,h3+hq,h3-hq,hc+h3)*col,0.),0.);
}
`;
