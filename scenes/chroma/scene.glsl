const R_CHROMA = `
/* SUC1NT: the conformal maps carry overlapping leaves out of the whorls and
   around one another. A golden-angle echeveria grows at each source. The arms
   hold trailing chains of smaller rosettes, beads and palette bands. */
// fourteen colour families, each one plant colour: x = base hue, y = hue swing, z = the accent the tips blush toward,
// w = the flower colour (all in turns). The colours are computed, not looked up: no table is indexed inside a loop
// (on Direct3D an indexed table read in the leaf loop is slow to compile), only the two families of a formation, once.
// (Dec 4) a garden palette: greens, blue-greys, dusty pinks and purples, no red or magenta family. y holds the hue swing (fraction)
// and how muted the family is (whole part: 0 vivid to 3 powdery), so the blue-greys and sages read chalky beside the jades and plums.
const vec4 CHF[14]=vec4[14](
  vec4(0.5600,3.0550,0.9300,0.9300)  /* glaucous blue-grey */,
  vec4(0.4200,1.0600,0.0800,0.1400)  /* jade */,
  vec4(0.9550,2.0400,0.7900,0.1300)  /* dusty rose */,
  vec4(0.7600,2.0550,0.1200,0.1400)  /* lavender */,
  vec4(0.3000,3.0500,0.0300,0.1200)  /* sage */,
  vec4(0.4800,1.0500,0.1300,0.9300)  /* deep teal */,
  vec4(0.8150,1.0500,0.0200,0.1600)  /* plum */,
  vec4(0.2700,0.0450,0.9000,0.1600)  /* lime */,
  vec4(0.6200,2.0500,0.0800,0.9300)  /* slate blue */,
  vec4(0.9700,1.0400,0.7500,0.1400)  /* blush pink */,
  vec4(0.2200,2.0400,0.0200,0.9300)  /* olive green */,
  vec4(0.4400,2.0500,0.9300,0.9500)  /* mint */,
  vec4(0.7200,1.0550,0.1400,0.1500)  /* deep violet */,
  vec4(0.5000,3.0500,0.0600,0.9000)  /* powder blue-green */);
// (Dec 8) the accents (z) were nearly all pink, so every tip, glint and highs push blushed pink and most frames read as one
// pink family: now the greens blush gold, orange or red at the tips, the pinks violet, the purples gold, as real stressed
// succulents do, and the colours are a little less powdery (the owner: "don't solve the colour thing by making it muted")
#define CH0 min(int(uTime),0)
const float CH_GA=.381966011;
vec2 chMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
vec2 chDiv(vec2 a,vec2 b){return vec2(a.x*b.x+a.y*b.y,a.y*b.x-a.x*b.y)/max(dot(b,b),1e-9);}
vec3 chHR(vec3 c,float a){const vec3 k=vec3(.57735);float cs=cos(a);return max(c*cs+cross(k,c)*sin(a)+k*dot(k,c)*(1.-cs),0.);}
vec4 chFam(int p){return CHF[clamp(p,0,13)];}
// (Dec 4) two companions per family from the other colour groups (greens, blue-greys, pinks, purples), so one bed is never one colour
// (Dec 9, the lead: "pink still leads when the palette itself is pink") the pinks' companions are now a vivid lime and a slate blue
// or deep violet, so a pink bed always shows pink, its green or blue partner and two more hue families, over dark soil
const ivec2 CHC[14]=ivec2[14](ivec2(2,6),ivec2(0,12),ivec2(7,8),ivec2(0,4),ivec2(12,2),ivec2(9,4),ivec2(11,0),ivec2(8,13),ivec2(4,1),ivec2(7,12),ivec2(3,5),ivec2(6,0),ivec2(4,13),ivec2(9,1));
// hue, saturation, value to linear colour (the square-ish curve stands in for the sRGB decode)
vec3 chHSV(float h,float s,float v){vec3 k=clamp(abs(fract(h+vec3(0.,2./3.,1./3.))*6.-3.)-1.,0.,1.);vec3 c=v*mix(vec3(1.),k,s);return c*c*(.6+.4*c);}
// the family's ramp: one cycle every six steps, from a deep saturated tone to a light one, the hue swinging a little
vec3 chRamp(vec4 F,float t){
  float a=TAU*t/6.,c=cos(a-1.9),mu=floor(F.y);
  return chHSV(F.x+1.3*fract(F.y)*sin(a),(.54-.1*c)*(1.-.17*mu),(.85+.13*c)*(1.+.04*mu));
}
vec3 chAcc(vec4 F){return chHSV(F.z,.58,1.);}
vec3 chFlw(vec4 F){return chHSV(F.w,.62,1.);}
// mix two colours keeping their chroma: a linear mix loses up to half its chroma half way between two hues,
// so the deviation from grey is pushed back out (a green leaf blushing red passes through gold, never through mud)
vec3 chMixC(vec3 a,vec3 b,float f){
  vec3 m=mix(a,b,f);
  float lm=dot(m,vec3(.3333));
  return max(lm+(m-lm)*(1.+.9*f*(1.-f)),0.);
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
  if(kind==4||kind==16)return ChSpecies(55,vec2(.86,.78),.73,.57,.42);  // aeonium (16: the near-black glossy aeonium)
  // (pass 28 Nov) five more real kinds: agave and the spiral aloe (Aloe polyphylla) have long pointed blades on the golden angle,
  // pachyphytum fat powdered "moonstones", crassula leaves in crossed pairs (decussate, not the golden angle), dudleya chalk-white straps
  if(kind==6)return ChSpecies(21,vec2(1.42,.66),.30,.00,.72); // agave
  if(kind==7)return ChSpecies(34,vec2(1.12,.96),.28,.00,.95); // spiral aloe
  if(kind==8)return ChSpecies(19,vec2(.80,1.06),.50,1.0,1.22); // pachyphytum
  if(kind==9)return ChSpecies(14,vec2(.74,1.26),.46,.88,.62); // crassula
  if(kind==10)return ChSpecies(31,vec2(1.32,.74),.44,.30,.96); // dudleya
  // (Dec 5) more real kinds: the paddle plant (Kalanchoe thyrsiflora: big round flat paddles in crossed pairs, red margins)
  // and Haworthia cooperi (fat rounded leaves with glassy windows at the tips); 11, 12 and 15 are drawn by chOdd
  if(kind==13)return ChSpecies(16,vec2(.80,1.85),.55,1.0,.25); // paddle plant
  if(kind==14)return ChSpecies(26,vec2(.76,1.08),.64,1.0,1.35); // haworthia cooperi
  return ChSpecies(35,vec2(1.,1.),.60,.00,1.);                 // echeveria
}

// (pass 28 Nov) the rosette kinds in one list: 0-4 as before, 5 is the cactus, so 5-15 map to the kinds 6-16
// (Dec 5: sixteen kinds; 11 lithops, 12 string of pearls, 13 paddle plant, 14 haworthia cooperi, 15 euphorbia columns, 16 black aeonium)
int chK(int i){i=i%16;return i<5?i:i+1;}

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
  wax*=(1.+snare*mix(-.92,1.+1.7*tip,alternate))*(1.-.26*snare*snare);
  wax=mix(wax,mix(blush,body,.18)*(1.05+.65*tip),snare*alternate*tip*.68);
  float raking=smoothstep(-.71,.71,light.y+.58*across);
  float mids=smoothstep(.06,.63,uP4.z);
  wax=chHR(wax,mids*mix(-.5,.16,raking)+.75*snare*(2.*alternate-1.));
  wax*=1.+mids*(.9*raking-.30*keel+.2);
  float presence=smoothstep(.1,.72,uP4.w);
  wax*=1.+(1.3*hi+.6*presence)*mix(-.74,.87,wall);
  // highs: the leaves blush toward their accent from the walls in, and the accent itself brightens
  // (pass 2 Dec) the highs push the colour toward the accent only at the tips (they used to turn whole leaves red, and a
  // loud garden became one red carpet); instead they light a wet specular streak along the raking wall, which glows
  wax=mix(wax,acc*(.85+.8*tip)*(.7+.3*mature),hi*(.3+.45*tip)*(.5+.5*wall));
  wax=chHR(wax,.45*hi*(2.*alternate-1.));
  wax+=mix(body,vec3(1.,.97,.9),.55)*sheen*hi*(1.6+2.*wall)*mature;
  float glintTravel=.91*s+.14*smoothstep(-.32,.32,across)-.78*uP5.w;
  float reflected=.5+.5*cos(TAU*(glintTravel-.19+.16*side));
  float fire=max(hats,hatAfterglow*.8)*(.36+.64*reflected);
  wax*=1.+fire*mix(-.69,.81,alternate);
  wax=mix(wax,blush*(.39+.50*mature),fire*(.38+.39*wall));
  wax*=1.+hatAfterglow*mix(-.72,.75,reflected);
  // Farina collects in the broad part of the leaf. A transient wipes the
  // dust off that part of the lamina before it fades back in.
  float dustFold=.55+.17*sin(9.*s-2.3*across)+.16*sin(5.7*across+1.1);
  float scrub=smoothstep(.0,.92,s+.33*side)*(1.-.74*wave)*(1.-.66*hi);
  float farina=(.18+.27*float(kind==2)+.22*float(kind==8)+.42*float(kind==10))*dustFold*scrub*(1.-.78*tip);
  vec3 powderColour=mix(wax*1.18,vec3(.39,.47,.53),.43+.19*float(kind==2||kind==10));
  wax=mix(wax,powderColour,farina);
  float teeth=1.-smoothstep(.08,.23,abs(fract(s*17.)-.5));
  float stipple=(1.-smoothstep(.08,.30,abs(fract(4.*side+s*7.)-.5)))*teeth;
  float aloe=float(kind==3||kind==7)*(1.-smoothstep(.025,.083,px));
  float edgeTeeth=smoothstep(.78,.99,side)*teeth;
  wax=mix(wax,mix(blush,vec3(.67,.77,.47),.59),aloe*(.32*stipple*float(kind==3)+.53*edgeTeeth));
  // (pass 28 Nov) the agave's dark hooked teeth down both margins and its long terminal spine
  { float tooth=smoothstep(.70,.96,side)*(1.-smoothstep(.12,.38,abs(fract(s*9.)-.5)))*smoothstep(.18,.38,s),spine=smoothstep(.88,.99,s)*(1.-smoothstep(.12,.55,side));
    wax=mix(wax,ink*2.2+blush*.22,float(kind==6)*clamp(.85*tooth+.95*spine,0.,1.)*(1.-smoothstep(.03,.09,px))); }
  // (Dec 5) Haworthia cooperi: the tip of every fat leaf is a clear window, lit through by the highs and the kick's swell
  wax=mix(wax,body*.42*(.8+1.9*hi+.9*wave)+vec3(.11,.19,.17),float(kind==14)*smoothstep(.42,.72,s)*.86);

  {
  // Dew: a few clear drops sit in the trough. On hats and highs their glints flare
  // into small four-point stars, each drop on its own beat of the twinkle.
  {
    vec2 wv=q*vec2(3.1,3.6)+vec2(.37,.11);
    float dh=h21(floor(wv)+seed*.37);
    float starVis=1.-smoothstep(.07,.22,px);
    if(min(min(dh-.72,starVis-.01),min(.78-side,min(s-.22,.90-s)))>0.){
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
  float keelC=(1.-smoothstep(.006,.006+px*1.5,abs(q.y)))*smoothstep(.15,.4,s)*(1.-smoothstep(.78,.93,s))*(1.-float(kind==3||kind==8||kind==9||kind==13||kind==14));
  wax*=1.-.32*keelC*(1.-smoothstep(.012,.04,px));
#if HD>=1
  float fine=(1.-smoothstep(.004,.022,px))*smoothstep(.5,1.7,uDetail);
  if(fine>.01){
    float grain=h21(floor(q*163.)+seed);
    float bloom=.45+.22*sin(q.x*18.+seed)*sin(q.y*29.+1.7*seed);
    // Follow the taper of the leaf. A rib has a shaded groove and a fine
    // light-facing side, fading together before the pitch falls below 3 px.
    float vein=fract((q.y*(1.11-.18*s+.24*tip)+.012*sin(9.*s))*34.)-.5;
    float ribs=smoothstep(.12,.30,s)*(1.-smoothstep(.78,.98,side))*(1.-smoothstep(.005,.010,px));
    float furrow=1.-smoothstep(.035,.145+px*10.,abs(vein));
    float ridge=1.-smoothstep(.02,.14+px*8.,abs(vein-.21*light.y));
    wax*=1.+fine*(.12*(grain-.5)+.19*(bloom-.45)+ribs*(.15*ridge-.33*furrow));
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
  // (Dec 8) the kick's swell and the bass also light the rolled lip of every leaf: a bright edge on the beat parts the forms
  lip*=.89+.28*rolled+2.2*hats*glint+.42*uP4.w+.60*snare*alternate+1.5*hi+1.6*wave+1.2*min(uP3.y,1.)+.8*mids;
  vec3 trans=mix(wax*1.11,lip*(.95+.32*wall),.73);
  wax=mix(wax,trans,rim*min(1.,.080/px));
  float snap=snare*snare;
  vec3 strike=mix(body*.07,blush*(1.17+.71*tip),alternate);
  wax=mix(wax,strike,snap*(.62+.3*tip+.27*rim));
  // (Dec 8) the ink outline at least about 1.5 px wide at the plant sizes of a home view (it fades out far off, never a flood of ink)
  float lwI=max(.016,.7*px),line=(1.-smoothstep(lwI-px,lwI+px,margin))*min(1.,.06/px);
  // With only a few pixels across a leaf, the tip, flash and farina share one
  // footprint. Let its own body colour carry the plant across the wide shot.
  float small=(1.-smoothstep(.20,.50,uZoom))*smoothstep(.045,.22,px);
  wax=mix(wax,body*(.64+.22*mature+.34*wave+.18*band),.43*small);
  return mix(wax,ink,line*.94);
}

vec3 chSun(vec3 col,vec2 z,int lay){
  { // pass 1 Dec (owner: "much more spectacular"): dappled light, as through leaves overhead, drifts slowly over the whole garden;
    // the bass (smoothed) deepens the dapple, so the light pools and breathes with it
    vec2 cz=z*4.2+vec2(uTime*.09,-uTime*.07);
    float c1=sin(cz.x*1.7+sin(cz.y*2.1+uTime*.21))+sin(cz.y*1.9+sin(cz.x*1.3-uTime*.17));
    float dap=smoothstep(.5,1.9,c1);
    // (pass 2 Dec) real sun and shade: between the pools the garden falls into cool shade, in the pools it is sunlit and
    // warm, so the flat carpet gets light, depth and a place for the eye to go
    float pool=smoothstep(-1.2,1.1,c1+.6*sin(cz.x*.37-cz.y*.29+uTime*.05));
    // the music breaks the sun through: the bass and the kick lift the shade toward full light, the mids a little
    float lift=clamp(.95*uB1.y+1.3*uKick+1.*uB1.z+.5*uB1.x+.5*uB2.z+.4*uB2.x+.9*uHit+.5*uHat,0.,.6);
    lift=max(lift,smoothstep(.4,.95,dot(col,vec3(.3333))));   // what glows white-hot (blooms, wax highlights) is its own light: the shade passes it by (2 Dec round 4: by mean channel, so a saturated red or green leaf no longer counts as a glow and slips the shade)
    col*=mix(mix(vec3(.6,.66,.62),vec3(1.05),lift),vec3(1.2,1.1,.98)*(1.+1.*uKick+.25*uB1.y+.25*uB1.z+.5*uHit+.4*uHat),pool)*(1.+(.12+.45*uB1.y+.5*uKick)*dap);
  }
  float lum=dot(col,vec3(.2126,.7152,.0722));
  // (pass 2 Dec) far off the plants melt into one sheet of colour: deepen the gaps between them back toward ink, more the
  // further out the view, so the carpet keeps its clumps and its dark between them (the lit parts are untouched)
  // The chain of whorls already has dark lanes between the drifts. Keep
  // the lower garden visible through those lanes when the plants close.
  float recession=(1.-smoothstep(.20,.55,uZoom))*(.70-.94*float(lay==2));
  col*=1.-recession*(1.-smoothstep(.03,.32,lum));
  // Bounce light off the slate in the display beds, below the lit leaf faces.
  col*=1.+.78*float(lay==7)*(1.-smoothstep(.08,.32,lum));
  // (Dec 8, owner: "it's all just blending together into the same blah") at every zoom the half-lit gaps between plants sink
  // toward ink, and the bright, loud parts get their chroma back instead of lightening to pastel (no muting)
  // the music lifts the ink a little on the beat (the kick and the low end most, the mids and highs some), so the gaps breathe
  float gk=clamp(.9*uKick+.75*uB1.y+.55*uB1.x+.5*uB1.w+.4*uB1.z+.45*uB2.z+.45*uHat+.6*uHit,0.,1.);
  col*=mix(1.,.45+.55*smoothstep(.05,.24,lum),.5*(1.-.65*gk));
  lum=dot(col,vec3(.2126,.7152,.0722));
  col=max(lum+(col-lum)*(1.04+.32*smoothstep(.3,.75,lum)),0.);
  // (pass 2 Dec) a soft shoulder instead of a hard clamp at 1: lit sheen, dew and tips may now rise to about 1.8, so the
  // engine's bloom makes them glow and the garden gets real highlights instead of a flat ceiling
  float mxc=max(col.r,max(col.g,col.b));
  return col*(mxc>1.?(1.+.8*(mxc-1.)/(1.+mxc-1.))/mxc:1.);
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

#ifdef PHONE
// One plant in each staggered cell, plus the mother. In each tier of a
// rosette only the leaf facing this pixel can cover it. Keep the species'
// silhouettes, the wave clocks, the palette and the accents on the lips.
vec3 chPocket(vec2 p,vec4 M,out vec4 A,out vec4 B){
  int code=int(M.x+.5),lay=code&7;
  A=chFam((code>>12)&15); B=chFam(int(M.y/16.)&15);
  float zoom=uZoom*(1.+.018*uP3.x+.22*uP3.w);
  vec2 z=rot(M.z)*p/zoom;
  float px=1./(zoom*uRes.y);
  vec2 origin=lay<4?chRosetteOrigin(z,lay,M.w):vec2(0.);
  float density=lay==6?2.8:3.65;
  vec2 grid=z*density;
  float cellPx=px*density;
  // The argument of the log jumps by one full turn at the cut. Wind
  // the grid by whole columns and use the same seed on either bank.
  float winding=0.;
  if(lay<4||lay==5){
    vec2 deriv;float flip;
    float turns=lay==5?12.:16.;
    int wind=((code>>16)&3)-1;
    winding=float(wind);
    vec2 axis=vec2(1.,-winding)/TAU;
    if(lay==5){
      vec2 d=z+vec2(1e-6,0.);
      grid=turns*chMul(axis,chLog(d));
      deriv=turns*chMul(axis,chDiv(vec2(1.,0.),d));
    }else grid=chMap(z+vec2(1e-7,0.),lay,M.w,turns,axis,deriv,flip);
    grid.x-=uP2.x*.125;
    cellPx=px*length(deriv);
  }else if(lay==4)grid=rot(-.48*length(z))*grid;
  if(lay!=6&&lay!=7)grid.x+=.5*mod(floor(grid.y+.5),2.);
  vec2 site=floor(grid+.5), bed=grid-site;
  float h=h21(vec2(site.x-winding*site.y,mod(site.y,lay==5?12.:16.))+floor(M.w*17.));
  float dist=length(bed);
  vec3 col=mix(vec3(.02,.008,.01),vec3(.104,.052,.048),h*.5+.45*vnoise(z*55.));
  if(lay==6){
    float rim=1.-smoothstep(.015,.017+cellPx,abs(dist-.45));
    col+=chRamp(B,h*6.)*rim*(.32+.28*bed.y);
  }
  vec2 light=vec2(cos(uP3.z),sin(uP3.z));
  for(int plant=CH0;plant<2;plant++){
    bool hero=plant==1;
    float size=hero?(lay<4?.35:.295):.355;
    vec2 pos=(hero?z-origin:bed)/size;
    float r=length(pos), pixel=(hero?px:cellPx)/size;
    if(r>1.55||pixel>.45)continue;
    float seed=hero?M.w:h*TAU;
    int kind=hero?((code>>3)&7):int(h*10.);
    ChSpecies sp=chSpecies(kind);
    float blade=float(kind==3||kind==6||kind==7);
    if(hero)sp.roundness=max(sp.roundness,.42);
    float th=atan(pos.y,pos.x+1e-7);
    float spin=seed+uP2.y*(hero?.43:1.);
    float lag=hero?0.:.3*h;
    int band=int(mod(floor(seed*4.),8.));
    float level=uM2[band/3][band%3];
    bool swap=(uP5.x>=0.&&length(p)*1.1<uP5.x)!=(!hero&&h>.45);
    vec4 base=swap?B:A,partner=swap?A:B;
    float vis=1.-smoothstep(.065,.36,pixel);
    if(!hero)vis*=1.-smoothstep(.445,.5,dist);
    col*=1.-.8*vis*(1.-smoothstep(1.05,1.55,r));
    // Work inward, so young tiers cast a dark lip across the older ones.
    for(int j=CH0;j<6;j++){
      float age=1.-float(j)*.18;
      vec2 wave=chWave(lag+.33*age);
      float root=age*(.88+.083*wave.x+.06*level+.055*uP3.y-.15*uP3.w);
      float len=(.17+.34*age)*(1.+.22*wave.x+.13*uP3.y);
      if(abs(r-root)>1.1*len+pixel)continue;
      float n=floor(4.+age*(5.+float(sp.count)*.086));
      float turn=spin+float(j)*2.399963+(1.-age)*(.2+.5*uP4.z)*sin(uP2.y);
      float a=turn+floor((th-turn)*n/TAU+.5)*TAU/n;
      vec2 dir=vec2(cos(a),sin(a));
      vec2 q=vec2(dot(pos,dir)-root,dot(pos,vec2(-dir.y,dir.x)));
      vec2 scale=vec2(len*mix(1.,sp.proportion.x,.6),.10+6.8*root/n);
      q/=scale;
      vec3 leaf=chLeaf(q,sp,blade);
      float aa=pixel/min(scale.x,scale.y), d=leaf.x;
      if(d>.18+aa)continue;
      vec4 family=age>.6&&hero?partner:base;
      if(hero&&age<.25)family=vec4(base.w,.06,base.z,base.w);
      float tone=.86+.23*seed+1.36*age+wave.y-2.+.46*wave.x;
      vec3 local=vec3(.74*dot(light,dir)+.42*wave.x,.74*dot(light,vec2(-dir.y,dir.x)),.67);
      vec2 snap=clamp((uP4.xy-.06*age)/.05,0.,1.)*exp(-max(uP4.xy-.06*age,0.)*2.3);
      vec3 ink=chShade(q,leaf,aa,family,chAcc(family),tone,local,level,wave.x,max(snap.x,snap.y),
                       hero?.75:mod(float(j),2.),uM2[2].z,max(uHat,uO2.w),kind,sp.cup,seed+float(j));
      float side=clamp(q.y/leaf.z,-1.,1.);
      ink*=(.6+.52*smoothstep(0.,.45,leaf.y))*(.83+.28*side*local.y+.34*sqrt(1.-side*side));
      float shadow=(1.-smoothstep(.0,.14+aa,d))*vis;
      col*=1.-.79*shadow;
      col=mix(col,ink,vis*(1.-smoothstep(-.025-aa,-.025+aa,d)));
    }
    float bud=.074+.034*uKick+.046*uP5.z;
    float jewel=1.-smoothstep(bud-pixel,bud+pixel,r);
    col=mix(col,chFlw(base)*(.7+.28*cos(8.*th+spin)+uHat),vis*jewel);
  }
  return chSun(col,z,lay);
}
#else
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

// (Dec 5, owner: "more variety on the succulents themselves, use actual succulents as inspiration") three kinds that are not
// whorls of leaves: 11 lithops (living stones), 12 string of pearls, 15 a clump of euphorbia columns. pos is in plant radii.
// Returns the colour and its cover; sh is the contact shadow on what lies below. One call site (chRosette).
vec4 chOdd(vec2 pos,float px,float phase,vec4 pal,float t,vec3 light,float hi,float hats,float band,vec2 wv,float seed,float lag,int kind,out float sh){
  float breathe=min(uP3.y,1.);
  vec2 sn2=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
  float snr=max(sn2.x,sn2.y);
  vec3 body=chRamp(pal,t+wv.y),acc=chAcc(pal),ink=body*.03+vec3(.006,.004,.006);
  vec3 col=vec3(0.);float A=0.;sh=0.;
  float hs=fract(seed*.7548777+.31);
  vec3 hl=normalize(light+vec3(0.,0.,1.));
  // (Dec 8) the chicks are drawn by chRing now (in the plant loop, never clipped)
  if(kind==11){
    // Lithops: three to six stones pressed together in a clump, each split across by its fissure. The top of a stone is a
    // dark translucent window broken by opaque islands, with rust-red channels on some, the margin marbled stone.
    // Music: the kick's wave swells the stones and lights the windows from within, the highs make the windows glow,
    // a snare flashes the fissures of alternate stones, hats glint on the islands, and on a drop a daisy opens in every fissure.
    float n=3.+floor(hs*4.);
    float best=9.,second=9.,bk=0.,bR=.4;vec2 bv=vec2(0.);
    for(int k=CH0;k<6;k++){
      float fk=float(k);
      if(fk>=n)break;
      float hk=fract(hs*13.1+fk*.618);
      float ak=phase+fk*2.39996,dk=.6*sqrt((fk+.35)/n);
      float Rk=(.36+.12*hk)*(1.33-.06*n)*(1.+.08*wv.x+.05*breathe);
      vec2 v=pos-dk*vec2(cos(ak),sin(ak));
      float dn=length(v)/Rk;
      sh=max(sh,1.-smoothstep(1.,1.35,dn));
      if(dn<best){second=best;best=dn;bk=fk;bR=Rk;bv=v;}else second=min(second,dn);
    }
    float pe=px/bR;
    A=1.-smoothstep(1.-pe,1.+pe,best);
    if(A>0.){
      float hk=fract(hs*13.1+bk*.618);
      vec2 w=rot(phase*1.7+bk*1.9)*bv/bR;     // the stone's own frame: the fissure runs along x
      float rr=min(length(w),1.),fd=abs(w.y);
      float hgt=sqrt(max(1.-rr*rr,0.));
      // the two lobes roll down into the fissure and round off at the sides
      vec3 nrm=normalize(vec3(w*.9+vec2(0.,(w.y<0.?-.6:.6)*(1.-smoothstep(0.,.32,fd))),hgt+.3));
      float lit=.32+.85*max(dot(nrm,light),0.);
      vec3 stoneC=mix(body,vec3(.46,.41,.34)*(.85+.3*hk),.68-.2*hk);   // tan, ochre, grey or olive stone with a trace of the family's tint
      vec3 c=stoneC*lit*(.78+.3*hgt);
      // the window, with islands of opaque stone in it
      vec2 wc=w*4.2+vec2(seed,bk*3.7);
      vec2 wi=floor(wc),wf=fract(wc)-.5;
      float ih=h21(wi+bk*7.1),ir=.13+.15*fract(ih*3.3);
      float isl=(1.-smoothstep(ir-pe*4.2,ir+pe*4.2,length(wf-.3*(vec2(ih,fract(ih*7.))-.5))))*step(.38,ih);
      float win=(1.-smoothstep(.58,.82,rr+.09*sin(w.x*5.+seed)*sin(w.y*4.)))*smoothstep(.05,.13,fd)*(1.-isl);
      vec3 glow=chMixC(chRamp(pal,t+3.)*vec3(.45,.6,.55),acc,.2)*(.28+1.5*hi+1.1*wv.x+.25*band);
      c=mix(c,glow*(.55+.5*lit),win*.9);
#if HD>=1
      // rust channels on half the stones (Native up)
      float cl=abs(sin(w.x*6.5+2.2*sin(w.y*5.+seed*3.)+bk));
      float chan=(1.-smoothstep(.07,.07+pe*9.,cl))*step(.5,hk)*(1.-smoothstep(.5,.8,rr))*(1.-smoothstep(.04,.12,px));
      c=mix(c,acc*vec3(.75,.42,.32)*lit,chan*.75);
#endif
      c+=vec3(1.,.95,.85)*isl*step(.72,fract(ih*5.3+floor(uP5.w*3.)*.31))*hats*.9;
      c+=vec3(.9,.9,.85)*pow(max(dot(nrm,hl),0.),18.)*(.25+.5*hi);
      c*=1.-.45*smoothstep(.72,1.,rr);
      // the fissure, and the crease where two stones press together
      float fis=1.-smoothstep(.03,.03+pe*1.5,fd);
      c=mix(c,mix(ink,acc*1.5,snr*mod(bk,2.)),fis*.95);
      c=mix(c,ink,(1.-smoothstep(0.,.07+pe,second-best))*.9);
      c=mix(c,ink,(1.-smoothstep(0.,1.8*pe,1.-best))*.85);
      // on a drop a daisy opens out of the fissure, white or gold
      float fo=uP5.z;
      if(fo>.02){
        float fr=length(w)/(.56*fo),fa=atan(w.y,w.x+1e-7);
        float pet=.62+.38*sqrt(abs(cos(fa*7.+bk)));
        float fl=1.-smoothstep(pet-pe/fo,pet+pe/fo,fr);
        vec3 fc=mix(vec3(1.,.97,.9),vec3(1.,.78,.28),step(.5,hk))*(.65+.35*lit)*(.8+.3*pet);
        fc=mix(fc,vec3(.95,.55,.12),1.-smoothstep(.16,.24,fr));
        c=mix(c,fc,fl);
      }
      col=c;
    }
  }
  else if(kind==12){
    // String of pearls: a mound of green pearls packed in the middle and seven strands trailing out in loose spirals,
    // each pearl with its clear window stripe and a small point. Music: the mids sway the strands, the bass swells the
    // pearls, the kick's wave runs out along the strands pearl by pearl, a snare flashes alternate strands, the highs
    // light the windows, hats glint.
    float r=length(pos);
    float pr=.13*(1.+.14*breathe+.1*wv.x);
    vec2 lv=vec2(9.),dir=vec2(1.,0.);float ps=pr,rj=0.,sid=0.,stem=0.;
    if(r<.8){
      vec2 hx=vec2(.29,.5023);
      vec2 c1=hx*floor(pos/hx+.5),c2=hx*floor((pos-.5*hx)/hx+.5)+.5*hx;
      vec2 pc=dot(pos-c1,pos-c1)<dot(pos-c2,pos-c2)?c1:c2;
      if(length(pc)<.62){lv=pos-pc;dir=pc/max(length(pc),1e-3);rj=length(pc);sid=h21(pc*9.+seed);}
    }
    {
      const float K=1.1,NS=6.,SK=1.4866;
      float th=atan(pos.y,pos.x+1e-7);
      float wig=(.04+.16*uP4.z)*sin(1.2*r-2.*uP2.y+hs*6.);   // a gentle sway (a steep one would shear the pearls)
      float u=(th-phase-wig-K*log(max(r,.05)))*NS/TAU;
      float si=floor(u+.5),fu=u-si,sm=mod(si,NS);
      float hS=h21(vec2(sm,seed)),Ls=1.1+.4*hS;
      float across=fu*TAU/NS*r/SK,s0=r*SK+fu*TAU/NS*r*K/SK,spc=2.25*pr;
      float jj=floor(s0/spc+.5+.5*hS),sj=(jj-.5*hS)*spc,rr2=sj/SK;
      float taper=1.-.4*smoothstep(Ls-.45,Ls,rr2);
      vec2 l2=vec2(s0-sj,across);
      stem=(1.-smoothstep(.012,.012+px,abs(across)))*step(.6,r)*step(r,Ls);
      if(rr2>.7&&rr2<Ls&&length(l2)/taper<length(lv)/ps){lv=l2;ps=pr*taper;rj=rr2;sid=sm+.5;dir=vec2(1.,0.);}
    }
    float pe=px/ps;
    float d=length(lv)/ps;
    sh=max(1.-smoothstep(1.,1.45,d),.6*stem);
    A=max(1.-smoothstep(1.-pe,1.+pe,d),stem*.9);
    if(A>0.){
      vec3 c=mix(vec3(.04,.07,.03),body*.3,.5);   // the thread
      float pa=1.-smoothstep(1.-pe,1.+pe,d);
      vec2 n2=lv/ps;
      vec3 nrm=vec3(n2,sqrt(max(1.-dot(n2,n2),0.)));
      float lit=.3+.9*max(dot(nrm,light),0.);
      float wk=chWave(lag+.3*rj).x;
      vec3 pc=chMixC(body,vec3(.32,.56,.26),.55)*lit*(.85+.25*nrm.z)*(1.+1.3*wk+.3*band);
      float alt=mod(floor(sid),2.);
      pc*=1.+snr*mix(-.5,1.1,alt);
      // the window: a clear stripe across each pearl, glowing with the highs
      vec2 ld=vec2(dot(n2,dir),dot(n2,vec2(-dir.y,dir.x)));
      float wn=(1.-smoothstep(.07,.07+pe,abs(ld.y+.15*ld.x)))*(1.-smoothstep(.7,.85,d));
      pc=mix(pc,chMixC(body*.35,acc,.3)*(.6+1.8*hi),wn*.8);
#if HD>=1
      pc=mix(pc,ink,(1.-smoothstep(.09,.09+pe,length(ld-vec2(.86,0.))))*.8);
#endif
      pc+=vec3(1.,.97,.9)*pow(max(dot(nrm,hl),0.),22.)*(.35+1.6*hats*step(.55,fract(rj*3.7+sid*.37+floor(uP5.w*3.)*.29)));
      pc=mix(pc,ink,(1.-smoothstep(.0,.16+pe,1.-d))*.7);
      col=mix(c,pc,pa);
    }
  }
  else{
    // Euphorbia: a clump of four to seven columns of three, four or five angles seen from above, the taller over the
    // shorter, each casting its shadow. Pale chevrons band the ribs, paired thorns run down the crests and a tuft of small
    // leaves sits at the tip. Music: the kick's wave lights the chevrons from the tip outward, the bass swells the columns,
    // a snare flashes the thorns of alternate columns, hats run glints up the crests, the highs light the leaf tufts.
    float n=3.+floor(hs*3.);
    float bH=-1.,bk=0.,bu=0.,bRr=0.,bN=4.,bD=1.,bL=1.;vec2 bv=vec2(0.);
    for(int k=CH0;k<7;k++){
      float fk=float(k);
      if(fk>=n)break;
      float hk=fract(hs*11.3+fk*.618);
      float ak=phase+fk*2.39996,dk=.68*sqrt((fk+.2)/n);
      float Rk=(.3+.15*hk)*(1.+.05*breathe+.06*wv.x);
      float hgt=.35+.65*fract(hk*7.1);
      vec2 v=pos-dk*vec2(cos(ak),sin(ak));
      float nr=3.+floor(fract(hk*3.7)*3.);
      float u=(atan(v.y,v.x+1e-7)-phase-fk)*nr/TAU,fu=fract(u)-.5;
      float af=2.*abs(fu),prof=Rk*(1.-.58*af);
      float lv=length(v),d=lv-prof;
      sh=max(sh,1.-smoothstep(0.,.14,length(v+light.xy*.2*hgt)-prof));
      if(d<px&&hgt>bH){bH=hgt;bk=fk;bv=v;bu=u;bRr=lv/prof;bN=nr;bD=d;bL=lv;}
    }
    if(bH>0.){
      A=1.-smoothstep(-px,px,bD);
      float fu=fract(bu)-.5,rr=clamp(bRr,0.,1.);
      vec2 rad=bv/max(bL,1e-5),tg=vec2(-rad.y,rad.x);
      float facet=sin(TAU*fu);
      vec3 nrm=normalize(vec3(rad*(.25+.75*rr)-tg*facet*.7*smoothstep(.05,.3,rr),1.));
      float lit=(.28+.95*max(dot(nrm,light),0.))*(1.15-.45*rr);
      vec3 skin=chRamp(pal,t-1.2)*lit;
      // chevrons: pale bands pointing out along the ribs; the kick's wave lights them band by band from the tip
      float cv=rr*3.4-1.5*abs(fu),ci=floor(cv),cf=fract(cv);
      float chev=smoothstep(.05,.16,cf)*(1.-smoothstep(.34,.48,cf))*smoothstep(.15,.3,rr)*(1.-smoothstep(.02,.06,px));
      float cw=chWave(lag+.12*ci).x;
      skin=mix(skin,chMixC(vec3(.72,.76,.6),body,.3)*lit*(.85+1.3*cw),chev*.75);
      // a bright crest line on every angle, an ink valley between
      float arc=fu*TAU*bL/bN;
      float crest=1.-smoothstep(0.,.008+1.5*px,abs(arc));
      float run=.5+.5*cos(TAU*(2.2*rr-1.3*uP5.w+bk*.37));
      skin+=mix(body,vec3(1.,.95,.85),.5)*crest*(.25+1.4*hats*run*run*run)*smoothstep(.2,.4,rr);
      float vd=(.5-abs(fu))*TAU*bL/bN;
      skin=mix(skin,ink,(1.-smoothstep(.004,.004+1.5*px,vd))*smoothstep(.1,.3,rr)*.9);
#if HD>=1
      // paired thorns down each crest (Native up)
      float ta=bL/.085,tj=floor(ta)+.5;
      vec2 td=vec2((ta-tj)*.085,abs(arc)-.022);
      float th=(1.-smoothstep(.011-px,.011+px,length(td)))*step(.25,rr)*(1.-smoothstep(.03,.08,px));
      skin=mix(skin,mix(vec3(.08,.03,.02),acc*1.6,snr*mod(bk,2.)),th*.95);
#endif
      // the leaf tuft at the tip
      float tuft=1.-smoothstep(.1,.18+px,rr+.05*cos(bu*TAU*2.));
      skin=mix(skin,chMixC(vec3(.4,.62,.22),acc,.3)*(.7+.5*lit)*(1.+1.3*hi),tuft);
      skin=mix(skin,ink,(1.-smoothstep(0.,2.*px,-bD))*.92);
      col=skin;
    }
  }
  return vec4(col,A);
}

// (Dec 9, the lead: "the little flowers are flat cartoon shapes next to richly shaded succulents") one petal of a small flower:
// x signed distance to its edge, y throat (0) to tip (1), z across (-1..1), w the distance from the midrib. The width runs from
// an ellipse (a round petal) to a lance (a pointed one). la is the light in the petal's own frame (along, across).
vec4 chPet(vec2 f,float ai,float r0,float W,float pnt,out vec2 la,vec3 light){
  vec2 d=vec2(cos(ai),sin(ai)),pp=vec2(-d.y,d.x);
  float al=dot(f,d),ac=dot(f,pp),s=(al-r0)/(1.-r0),sc=clamp(s,0.,1.),s2=min(sc+.03,1.);
  float w=W*mix(2.*sqrt(max(sc*(1.-sc),0.)),2.6*sqrt(sc)*(1.-sc),pnt);
  float w2=W*mix(2.*sqrt(max(s2*(1.-s2),0.)),2.6*sqrt(s2)*(1.-s2),pnt);
  float dw=clamp((w2-w)/(.03*(1.-r0)),-5.,5.);
  la=vec2(dot(light.xy,d),dot(light.xy,pp));
  return vec4(max((abs(ac)-w)*inversesqrt(1.+dw*dw),max(r0-al,al-1.)),s,ac/max(w,1e-3),ac);
}
// its colour: throat to tip, cupped (the side toward the light lit, the base in the cup's shade), a midrib vein, fine
// striations close up, a lighter rolled tip, a thin ink edge of its own so overlapping petals part
vec3 chPetC(vec4 p,float pe,vec3 cT,vec3 cP,vec2 la){
  float s=clamp(p.y,0.,1.),x=clamp(p.z,-1.,1.),fine=1.-smoothstep(.02,.06,pe);
  vec3 c=chMixC(cT,cP,smoothstep(.02,.72,s));
  c*=(.82+.34*x*la.y+.16*(s-.4)*la.x-.14*(1.-x*x))*(.55+.45*smoothstep(0.,.32,s));
  c*=1.+.3*smoothstep(.62,.95,s)*(1.-abs(x));
  float vein=(1.-smoothstep(.012,.012+1.2*pe,abs(p.w)))*smoothstep(.06,.25,s)*(1.-smoothstep(.6,.92,s))*(1.-smoothstep(.05,.12,pe));
  c=mix(c,cT*.45,vein*.7);
  c*=1.-.16*fine*(1.-smoothstep(.1,.32,abs(fract(x*2.+.5)-.5)*2.))*smoothstep(.15,.4,s);
  float lw=max(.02,1.1*pe);
  return mix(c,cT*.07,(1.-smoothstep(lw-pe,lw+pe,-p.x))*.85*(1.-smoothstep(.1,.2,pe)));
}
// two neighbouring petals of one whorl: the earlier lies over the later (a pinwheel, as real five-petalled flowers fold), and
// casts a soft cupped shadow on it. Returns the colour and the cover; dS the whorl's signed edge distance.
vec4 chWhorl(vec2 f,float n,float sp,float r0,float W,float pnt,float pe,vec3 cT,vec3 cP,vec3 light,out float dS){
  float u=(atan(f.y,f.x+1e-7)+sp)*n/TAU,i0=floor(u);
  vec2 lA,lB;
  vec4 pA=chPet(f,i0*TAU/n-sp,r0,W,pnt,lA,light),pB=chPet(f,(i0+1.)*TAU/n-sp,r0,W,pnt,lB,light);
  float aA=1.-smoothstep(-pe,pe,pA.x),aB=1.-smoothstep(-pe,pe,pB.x);
  vec3 cB=chPetC(pB,pe,cT,cP,lB)*(1.-.5*(1.-smoothstep(0.,.16,pA.x)));
  dS=min(pA.x,pB.x);
  return vec4(mix(cB,chPetC(pA,pe,cT,cP,lA),aA),max(aA,aB));
}
// (Dec 8) one small flower or chick, f in its own radius units. (Dec 9) shaded like the garden around it, in six kinds:
// 0 a chick (two whorls of pointed leaves), 1 a five-pointed star flower with a dark eye and five stamens, 2 a daisy of two
// whorls of rays round a domed gold disc of florets, 3 a cluster of bells (round buds that open into five-lobed bells with a dark
// throat on the snare), 4 a cactus bloom (two whorls of glossy pointed petals, a pale throat, a tuft of stamens round a green
// star stigma), 5 an ice-plant fringe (two whorls of fine rays round a white throat and a ring of yellow stamens).
// Every petal has a gradient from throat to tip, a midrib, a cupped shadow where it lies under its neighbour and its own thin ink
// edge; the flower has an ink outline at least about 1.5 px wide, a small cast shadow (sh) and, on some, a dew drop that flares
// into a four-point star on the hats. Fine cuts fade out when the flower is only a few pixels across (no speckle far out).
vec4 chBloom(vec2 f,float pe,int k,vec3 c1,vec3 c2,vec3 light,float open,float spark,float spin,out float sh){
  float r=length(f),a=atan(f.y,f.x+1e-7)+spin,dl=1.-smoothstep(.07,.18,pe);
  vec3 col=c1,ink=vec3(.006,.004,.007);
  vec2 lr=f/max(r,1e-5);
  float dS=r-1.,A=0.;
  if(k==0){
    float R=1.;
    float l1=fract(a*9./TAU)-.5,l2=fract(a*9./TAU+.5)-.5;
    float e1=1.-.84*abs(l1)*dl,e2=.62*(1.-.84*abs(l2)*dl);
    R=e1;
    float inner=1.-smoothstep(e2-pe,e2+pe,r);
    vec3 cc1=mix(c1*.5,c2,smoothstep(.55,1.,r/e1))*(.8+.3*cos(TAU*l1));
    vec3 cc2=mix(c1*1.05,c2*1.1,smoothstep(.5,1.,r/e2))*(.85+.25*cos(TAU*l2));
    col=mix(cc1,cc2,inner)*(.8+.3*dot(lr,light.xy)*smoothstep(.1,.9,r));
    col=mix(col,c1*.06,(1.-smoothstep(0.,1.6*pe,abs(r-e2)))*.7*dl);
    col=mix(col,c1*.06,(1.-smoothstep(.0,.05+pe,abs(abs(l1)-.5)*r*1.5))*step(e2,r)*.7*dl);
    dS=(r-R)*.8;
  } else if(k==3){
    // seven bells: the nearest of the middle one and the six round it
    float b=floor(a*6./TAU+.5),ba=b*TAU/6.;
    vec2 bc=.56*vec2(cos(ba),sin(ba)),fr=vec2(cos(spin)*f.x-sin(spin)*f.y,sin(spin)*f.x+cos(spin)*f.y);
    vec2 d1=(fr-bc)/.4,d0=fr/.42;
    bool ctr=dot(d0,d0)<dot(d1,d1);
    vec2 dv=ctr?d0:d1;
    float dd=length(dv),th=atan(dv.y,dv.x+1e-7)+3.*b;
    float op=smoothstep(.45,.95,open),lob=1.-.1*op*(1.-cos(5.*th))*dl,bpe=pe/.4;
    vec3 n=vec3(dv,sqrt(max(1.-dd*dd,0.)));
    vec3 bcol=ctr?c2:c1;
    vec3 bud=bcol*(.32+.9*max(dot(n,light),0.))+vec3(1.,.97,.9)*pow(max(dot(n,normalize(light+vec3(0.,0.,1.))),0.),20.)*.8;
    // the open bell from above: the lit lobes of the rim, ribs between them, a dark throat, a pale stamen in the heart
    float q=dd/lob;
    vec3 bell=chMixC(bcol*.12,bcol*1.15,smoothstep(.12,.8,q))*(.75+.35*dot(normalize(dv+1e-5),light.xy)*smoothstep(.4,1.,q));
    bell=mix(bell,bcol*.25,(1.-smoothstep(.0,.09+bpe,abs(fract(th*5./TAU)-.5)*q*1.4))*smoothstep(.3,.6,q)*dl*.6);
    bell=mix(bell,vec3(1.,.93,.7),(1.-smoothstep(.1,.16+bpe,dd))*dl);
    col=mix(bud,bell,op);
    dS=(dd-lob)*.4;
    // a fine ink seam between the bells
    col=mix(col,ink,(1.-smoothstep(.0,1.5*bpe,abs(length(d0)-length(d1))*.5))*.6*dl);
  } else {
    // the petal flowers: n petals per whorl, petal half width W, 0 round to 1 pointed, disc radius rc, the inner whorl's size
    float n=5.,W=.42,pnt=.72,rc=.2,in2=0.,ns=5.,rs=.36;
    vec3 cT=chMixC(c2*.5,c1*.6,.3),cP=c1*1.1;
    if(k==2){n=13.;W=.14;pnt=.12;rc=.3;in2=.86;ns=0.;cT=mix(vec3(1.,.97,.92),c1,.62)*.62;cP=mix(vec3(1.,.97,.92),c1,.3)*1.1;}
    if(k==4){n=9.;W=.3;pnt=.55;rc=.17;in2=.66;ns=13.;rs=.3;cT=chMixC(vec3(1.,.9,.62),c1,.35);cP=c1*1.15;}
    if(k==5){n=21.;W=.09;pnt=.3;rc=.2;in2=.7;ns=13.;rs=.24;cT=vec3(.95,.93,.86);cP=c1*1.15;}
    float sz=.74+.26*open,fp=1.-smoothstep(2.,4.,.55*TAU/n/max(pe,1e-4));
    vec2 g=f/sz;
    float pg=pe/sz,d1,d2=1.;
    vec4 o=chWhorl(g,n,spin,rc*.6,W,pnt,pg,cT,cP,light,d1);
    if(in2>0.){
      vec4 o2=chWhorl(g/in2,n,spin+PI/n,rc*.6/in2,W*1.1,pnt,pg/in2,chMixC(cT,cP,.25),cP*1.08,light,d2);
      o.rgb=mix(o.rgb*(1.-.45*(1.-smoothstep(0.,.14,d2*in2))),o2.rgb,o2.a);
      o.a=max(o.a,o2.a);d1=min(d1,d2*in2);
    }
    // seen small, a whorl of fine petals blends to its average: a disc with a scalloped edge, never speckle
    float avgR=.86-.08*pnt;
    o=mix(o,vec4(chMixC(cT,cP,.6)*(.85+.25*dot(lr,light.xy)*r),1.-smoothstep(avgR-pg,avgR+pg,length(g))),fp);
    d1=mix(d1,length(g)-avgR,fp);
    col=o.rgb;dS=d1*sz;A=o.a;
    // the dark eye of the star flower; the domed centre: lit from the light, with florets in crossing spirals close up
    if(k==1)col=mix(col,c2*.16,(1.-smoothstep(rc*1.15,rc*1.6+pe,r))*smoothstep(rc*.9,rc*1.2,r));
    vec3 dn=normalize(vec3(f/rc*.85,sqrt(max(1.-r*r/(rc*rc),.05))));
    vec3 discC=(k==2?vec3(1.,.68,.14):(k==4?vec3(.55,.8,.3):(k==5?vec3(1.,.86,.2):c2*.5)))*(.35+.95*max(dot(dn,light),0.));
    float flor=(.5+.5*cos(8.*a+TAU*r/rc*3.))*(.5+.5*cos(13.*a-TAU*r/rc*3.));
    discC*=1.-.4*(1.-flor)*(1.-smoothstep(.015,.04,pe));
    discC+=vec3(1.,.97,.85)*pow(max(dot(dn,normalize(light+vec3(0.,0.,1.))),0.),24.)*.6;
    float inD=1.-smoothstep(rc-pe,rc+pe,r);
    col=mix(col,discC,inD);
    A=max(A,inD);dS=min(dS,r-rc);
    col=mix(col,ink,(1.-smoothstep(.0,1.4*pe,abs(r-rc)))*.75*dl);
    // stamens: a filament out from the disc to a pollen-gold anther, on the star flower, the cactus bloom and the ice plant
    if(ns>0.){
      float sa=fract(a*ns/TAU+.5)-.5,sx=abs(sa)*TAU/ns*r;
      float fil=(1.-smoothstep(.012,.012+pe,sx))*step(rc*.8,r)*step(r,rs)*float(k!=5);
      float an=1.-smoothstep(.045,.045+pe,length(vec2(sx,r-rs)));
      col=mix(col,vec3(.95,.9,.7),fil*.8*dl);
      col=mix(col,mix(vec3(1.,.8,.2),vec3(.3,.15,.02),smoothstep(.02,.05,length(vec2(sx,r-rs)))),an*dl);
      if(k==4){float st=abs(fract(a*5./TAU)-.5)*2.;col=mix(col,vec3(.4,.85,.35),(1.-smoothstep(.06+.05*st,.08+.05*st+pe,r))*dl);}
    }
  }
  if(k==0||k==3)A=1.-smoothstep(-pe,pe,dS);
  // the outline
  col=mix(col,ink,(1.-smoothstep(.9*pe,1.9*pe,-dS))*.92);
  // dew: a clear drop on one petal of some flowers; the hats flare it into a white four-point star
  vec2 dc=.6*vec2(cos(spin*.37+2.1),sin(spin*.37+2.1));
  vec2 dq=(f-dc)/.12;
  float dd=length(dq),dewOn=step(.45,fract(spin*3.7))*step(dd,1.2)*dl;
  if(dewOn>0.){
    float bead=1.-smoothstep(1.-pe/.12,1.+pe/.12,dd);
    vec3 drop=col*(.7+.5*smoothstep(.2,1.,dd))+vec3(.25,.3,.35)*smoothstep(.6,1.,dd);
    drop=mix(drop,vec3(1.,.98,.92)*1.4,1.-smoothstep(.15,.4,length(dq-vec2(-.35,.35))));
    col=mix(col,mix(drop,col*.3,(1.-smoothstep(.0,.25,abs(dd-1.)))*.5),bead*A);
  }
  float st=(1.-smoothstep(.0,.03+pe,abs(f.x-dc.x)))*(1.-smoothstep(.0,.8*spark,abs(f.y-dc.y)))+(1.-smoothstep(.0,.03+pe,abs(f.y-dc.y)))*(1.-smoothstep(.0,.8*spark,abs(f.x-dc.x)));
  col=mix(col,vec3(1.,.98,.9)*1.7,clamp(max(st,1.-smoothstep(.0,.16,length(f-dc)))*spark*A,0.,1.));
  // a small cast shadow on the ground, away from the light
  sh=(1.-smoothstep(.75,1.3,length(f+light.xy*.28)))*1.25;
  return vec4(col,A);
}

// (Dec 8, owner: "it has these little flowers going around it. Make sure those don't get cut off... maybe a bit more variety")
// The companions round a plant: the chicks round every sempervivum and, round the mother plant, a ring of small flowers and
// chicks in one of four arrangements (a ring of two alternating kinds, a garland of big and small on a zigzag, pairs, or mixed
// sizes). v is in the parent's radius units. Each companion is held inside its own sector and inside the plant's reach, so it is
// never cut by a neighbour or a cell. Music: the kick's swell runs round the ring companion by companion, the bass breathes them,
// a snare pops alternate ones open and flicks them round, hats sparkle a new third each time, the ring turns against the mother.
vec4 chRing(vec2 v,float pr,float phase,vec4 pal,vec4 palB,vec3 light,float hi,float hats,float lag,float seed,float t,float hero,out float sh){
  sh=0.;
  float hs=fract(seed*.7548777+.31);
  float N=hero>.5?8.+floor(hs*5.):5.+floor(hs*3.);
  float sty=hero>.5?floor(fract(hs*7.13)*4.):0.;
  float ph=phase-2.*hero*uP2.y;
  float u=(atan(v.y,v.x+1e-7)-ph)*N/TAU,si=floor(u+.5),fu=u-si;
  float sub=sty==2.?sign(fu+1e-5):0.;
  float hc=h21(vec2(mod(si,N)*2.+sub,seed)),alt=mod(si,2.);
  float ca=ph+(si+.3*sub)*TAU/N;
  float Rr=hero>.5?1.62+(sty==1.?.1*(2.*alt-1.):0.)+.05*hc:1.42+.08*hc;
  float cr=hero>.5?(sty==1.?mix(.27,.17,alt):(sty==3.?mix(.16,.27,hc):(sty==2.?.19:.23))):.2+.07*hc;
  cr=min(cr,(sty==2.?.19:.46)*TAU*Rr/N/1.3);
  vec2 wv=chWave(lag+.35*fract(si/N));
  vec2 sn=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
  float pop=max(sn.x,sn.y)*alt;
  cr*=1.+.22*wv.x+.07*min(uP3.y,1.);
  vec2 cd=vec2(cos(ca),sin(ca));
  vec2 f=(v-Rr*cd)/cr;
  int k=0;
  vec3 c1,c2;
  if(hero>.5){
    float kA=floor(hs*6.),kB=mod(kA+1.+floor(fract(hs*5.3)*5.),6.);   // (Dec 9) six kinds
    float kk=sty==0.?mix(kA,kB,alt):(sty==1.?mix(kA,3.,alt):(sty==2.?mix(kA,kB,step(0.,sub)):floor(hc*6.)));
    // (Dec 9) a sempervivum in the middle (hero 2) keeps its offsets: every other companion is a chick on a stolon
    if(hero>1.5)kk=mix(kk,0.,alt);
    k=int(kk);
    float cp=fract(hc*3.1+hs);
    c1=cp<.3?chHSV(pal.w,.78,1.):(cp<.55?chHSV(palB.w+.04,.75,1.):(cp<.75?vec3(.95,.92,.86):chHSV(fract(pal.x+.5),.7,1.)));
    c2=chHSV(cp<.55?palB.z:pal.w,.75,.9);
    if(k==0){c1=chRamp(pal,t+.4);c2=chMixC(c1,chAcc(pal),.55);}
  } else {
    k=hc<.22?(hc<.08?4:(hc<.15?5:1)):0;
    c1=chRamp(pal,t+.4);c2=chMixC(c1,chAcc(pal),.55);
    if(k==1){c1=chHSV(pal.w,.72,1.);c2=c1;}
  }
  float spark=hats*step(.62,fract(hc*7.7+floor(uP5.w*3.)*.37));
  float bsh;
#ifdef PHONE
  // The shifted shadow ends before 1.6. A petal fits in (1,.43),
  // expanded by (1,sqrt(26)) pixels from chPet's slope limit.
  // Keep the runner below even when the bloom cannot reach this pixel.
  vec4 b=vec4(0.);
  bsh=0.;
  if(length(f)<max(1.6,1.1+5.3*pr/cr))
    b=chBloom(f,pr/cr,k,c1,c2,light,.55+.45*max(pop,smoothstep(.2,.8,wv.x)),spark,hc*6.+1.2*pop+.6*wv.x,bsh);
#else
  vec4 b=chBloom(f,pr/cr,k,c1,c2,light,.55+.45*max(pop,smoothstep(.2,.8,wv.x)),spark,hc*6.+1.2*pop+.6*wv.x,bsh);
#endif
  b.rgb*=(1.+.5*wv.x+.45*hi)*(1.+.6*pop);
  // the chicks hang on runners from their mother
  float runner=0.;
  if(hero<.5||(hero>1.5&&k==0)){
    runner=(1.-smoothstep(.022-pr,.022+pr,length(v-cd*clamp(dot(v,cd),.8,Rr))))*step(length(f),4.);
    b.rgb=mix(mix(c1*.3,vec3(.2,.1,.06),.5),b.rgb,b.a);
    b.a=max(b.a,runner*.9);
  }
  sh=.5*bsh;
  return b;
}

// Draw youngest first. Transmission carries the edge coverage and contact
// shadow down to older leaves, and an opaque leaf hides the rest of the bowl.
vec4 chRosette(vec2 p,float radius,float px,float phase,vec4 pal,vec4 palB,
               vec3 light,float hi,float hats,vec2 origin,float wipe,float blendOrigin,
               float tone,int kind,float armBand,bool flowering,float lag,float mother){
  vec2 pos=p/radius;
  float r=length(pos), pixel=px/radius;
  // (Dec 9) a haworthia as the centre plant is the window haworthia (fat leaves with glassy tips)
  if(mother>.5&&kind==3)kind=14;
  ChSpecies sp=chSpecies(kind);
  // (Dec 8, owner: "the succulent in the center part, make that one better, make it way better") the mother plant is the hero:
  // twice the leaves (narrower) in the same golden spiral, so many tiers read; heart, middle and rim in three colour families;
  // a lit ridge, a darker cupped base, a crisp coloured margin inside an ink outline at least 1.5 px wide, an accented tip and
  // fine stipple close up; deep contact shadows so every leaf parts from the one below; a faceted jewel in the heart.
  bool hero=mother>.5&&kind!=5;
  // (Dec 9, the lead: "reads a little like a dahlia close up") fleshier: fewer, broader leaves with a rounded-triangular tip
  int cnt=hero?min(int(float(sp.count)*1.3),89):sp.count;
  float blade=float(kind==3||kind==6||kind==7);
  if(hero){sp.proportion.y*=1.14;sp.roundness=max(sp.roundness,.42*(1.-blade));sp.cup*=.8;}
  float last=float(cnt-1);
  float bu=uP3.y,breathe=min(bu,1.),shut=clamp(uP3.w,0.,1.);
  float spectrum=uM2[int(armBand/3.)][int(mod(armBand,3.))];
  float keyHat=smoothstep(.02,.34,uM1[2][2]);
  float wash=tone+.35*max(uP3.x,0.)+.25*keyHat;
  vec3 pigment=vec3(0.);
  float through=1.;
  if(hero){
    // the jewel: a faceted drop in the family's flower colour; the kick swells it, the highs light it, hats flash its facets
    vec2 jw=chWave(lag);
    float jr=.1*(1.+.3*jw.x+.1*breathe),jd=r/jr,jp=pixel/jr;
    float jv=(1.-smoothstep(.3,.6,jp))*blendOrigin;
    if(jd<1.5&&jv>0.){
      float th=atan(pos.y,pos.x+1e-7)-1.5*phase;
      float fs=fract(th*8./TAU)-.5,fa=(floor(th*8./TAU)+.5)*TAU/8.+1.5*phase;
      float crown=smoothstep(.44,.5,jd);
      vec3 nrm=normalize(vec3(vec2(cos(fa),sin(fa))*.9*crown,1.));
      vec3 jc=chHSV(pal.w,.9,1.);
      vec3 col=jc*(.3+max(dot(nrm,light),0.))*(1.+.8*jw.x+.5*hi)*(1.-.35*crown*step(0.,fs));
      col+=vec3(1.,.97,.9)*pow(max(dot(nrm,normalize(light+vec3(0.,0.,1.))),0.),30.)*(.6+1.2*hats);
      col=mix(col,jc*.08,(1.-smoothstep(.0,1.3*jp,(.5-abs(fs))*TAU/8.*jd))*crown*.8);
      col=mix(col,jc*.08,(1.-smoothstep(.0,1.3*jp,abs(jd-.47)))*.8);
      vec2 sq=pos/jr+vec2(.3,-.3);
      float star=(1.-smoothstep(.0,.06+jp,abs(sq.x)))*(1.-smoothstep(0.,.9,abs(sq.y)))+(1.-smoothstep(.0,.06+jp,abs(sq.y)))*(1.-smoothstep(0.,.9,abs(sq.x)));
      col=mix(col,vec3(1.,.98,.92)*1.7,clamp(star*hats,0.,1.));
      col=mix(col,vec3(.006,.004,.008),(1.-smoothstep(.9*jp,1.9*jp,1.-jd))*.95);
      float ja=(1.-smoothstep(1.-jp,1.+jp,jd))*jv;
      pigment=col*ja;
      through=(1.-ja)*(1.-.7*(1.-smoothstep(1.,1.4,jd))*jv);
    }
  }
  if(flowering&&min(min(uP5.y-.06,.037-pixel),1.57-r)>0.){
    vec4 stalk=chFlowers(pos,pixel,phase,pal,blendOrigin*smoothstep(.05,.25,uP5.y));
    pigment+=through*stalk.rgb;
    through*=stalk.a;
  }
  if(kind==5){
    vec4 cc=chCactus(pos,pixel,phase,pal,wash+.5*spectrum,light,hi,hats,spectrum,chWave(lag),1.,tone*7.13+armBand*.37,mother);
    float ca=cc.a*blendOrigin,csh=(1.-smoothstep(.98,1.25,r/1.32))*blendOrigin;
    pigment=cc.rgb*ca;
    through=(1.-ca)*(1.-.5*csh*(1.-ca));
    cnt=0;
  }
  // Visit each leaf together across neighbouring pixels. Starting at a
  // different index per pixel scatters the expensive shading across iterations.
  float tiny=(1.-smoothstep(.20,.50,uZoom))*smoothstep(.012,.060,pixel);
#ifdef PHONE
  // Derive the accent from the selected family at the hit. This keeps
  // two RGB triples out of the leaf loop's live state.
#else
  vec3 accA=chAcc(pal),accB=chAcc(palB);   // the tip accents, once per plant rather than once per leaf
#endif
  float hcut=hero?.3:.2;
  for(int index=CH0;index<89;index++){
    if(max(float(index-cnt)+.5,.001+.012*tiny-through)>0.)break;
    bool dcs=kind==9||kind==13;
    float n=float(index),nd=dcs?floor(n*.5)*2.:n,age=nd/last;
    float born=(.017+.49*sqrt(age)+.493*age)*mix(1.,.87,blade);
    float size=(.205+.37*born)*mix(1.,1.24,blade);
    if(abs(r-born)>1.8*size+.3*born+.16)continue;
    float angle=phase+(dcs?floor(n*.5)*1.5707963+mod(n,2.)*3.1415927:2.39996323*n);
    // the hero: the mids wind the young tiers of the spiral round against the old ones and let them go
    if(hero)angle+=(1.-age)*(.2+.5*uP4.z)*sin(uP2.y);
    vec2 dir=vec2(cos(angle),sin(angle));
    float along=dot(pos,dir),across=dot(pos,vec2(-dir.y,dir.x));
    if(max(abs(across)-1.05*size*sp.proportion.y-pixel,max(born*.7-.91*size*sp.proportion.x-along,along-born*1.3-1.9*size*sp.proportion.x))>0.)continue;
    vec2 wave=chWave(.33*age+lag);
    float rolling=uP4.z*sin(TAU*age-2.*uP2.y);
    // (Dec 9) the bass opens and closes the rosettes in a wave that travels out through the garden, bed to bed, once a beat
    float bw=breathe*(.55+.45*cos(TAU*(uBeat-1.3*lag-.25*age)));
    float open=(1.+.52*wave.x+.20*breathe+.42*bw+.16*spectrum*age+.18*rolling)*(1.-.30*shut*age);
    vec2 hit=clamp((uP4.xy-.06*age)/.05,0.,1.)*exp(-max(uP4.xy-.06*age,0.)*2.3);
    open*=1.+.22*max(hit.x,hit.y)*(.5+.5*age);
    float root=born*(1.+.10*wave.x+.10*breathe+.05*spectrum+.07*rolling)*(1.-.34*shut*(1.-.4*age));
    float psi=length(origin+dir*(root*radius))*max(uZoom,.05)*1.1;
    float grow=1.-smoothstep(0.,.13,wipe*1.4-psi);
    if(wipe<=0.)grow=1.;
    if(grow<.015)continue;
    vec2 scale=size*sp.proportion*grow*vec2(open,1.09+.09*wave.x+.10*breathe);
    scale.x=min(scale.x,max(.32,(1.79-root)/.75));
    vec2 q=vec2(along-root,across)/scale;
    // the hero: a snare flicks the tips, alternate leaves the other way
    if(hero)q.y-=.4*max(hit.x,hit.y)*(2.*mod(n,2.)-1.)*max(q.x,0.)*max(q.x,0.);
    vec3 leaf=chLeaf(q,sp,blade);
    float d=leaf.x,pg=pixel/min(scale.x,scale.y);
    if(d>hcut+pg)continue;
    float shadow=1.-smoothstep(-.033,hcut+pg,d);
    float a=(1.-smoothstep(-pg,pg,d))*blendOrigin;
    float weight=through*a;
    through*=(1.-a)*(1.-(hero?.8:.62+.17*sp.cup)*shadow*shadow*blendOrigin);
    if(weight<=.009*tiny)continue;
    // (Dec 9) a plant only a few pixels across loses its own heart-to-rim contrast: it reads as one rosette of colour, so a drift
    // of them reads as one patch from far away instead of speckle
    float gradient=(1.36*age+.20*rolling)*(1.-.75*smoothstep(.015,.05,pixel));
    float t=wash+gradient+wave.y-2.+.46*wave.x;
#ifdef PHONE
    vec4 palNow=pal;
    bool swap=uP5.x>=0.&&psi<uP5.x;
    if(hero){
      palNow=(age>.5)!=swap?palB:pal;
      if(age<.14)palNow=vec4(pal.w,.06,pal.z,pal.w);
    }
    else if(swap)palNow=palB;
    vec3 accNow=chAcc(palNow);
#else
    vec4 palNow=pal;vec3 accNow=accA;
    bool swap=uP5.x>=0.&&psi<uP5.x;
    if(hero){
      // heart, middle and rim: the heart's tiers in the family's own flower colour, the middle in the family, the rim in the partner
      bool outer=(age>.5)!=swap;
      palNow=outer?palB:pal;accNow=outer?accB:accA;
      if(age<.14){palNow=vec4(pal.w,.06,pal.z,pal.w);accNow=accA;}
    }
    else if(swap){palNow=palB;accNow=accB;}
#endif
    vec3 localLight=vec3(dot(light.xy,dir)+.42*wave.x,dot(light.xy,vec2(-dir.y,dir.x)),light.z);
    vec3 wax=chShade(q,leaf,pg,palNow,accNow,t,localLight,spectrum,wave.x,max(hit.x,hit.y),hero?.75:mod(n,2.),hi,hats,kind,sp.cup,n+floor(phase*71.));
    // (Dec 5) the black aeonium: the older leaves near-black plum (the leaf's own sheen stays as gloss), a green heart
    if(kind==16)wax*=mix(vec3(1.),vec3(.27,.19,.33),smoothstep(.1,.4,age));
    if(hero){
      float s=leaf.y,ac=clamp(q.y/leaf.z,-1.,1.),mg=-d;
      // (Dec 9) flesh: the upper face is a low plump dome across the leaf, lit on the side toward the light and darker in the cupped
      // base; a broad soft matte highlight (the waxy bloom, a little cool); a blush of the margin colour creeping in from the edge
      float lx=localLight.y,dome=sqrt(max(1.-ac*ac,0.)),tk=smoothstep(.55,.85,s);
      wax*=(.52+.48*smoothstep(.0,.45,s))*(.68+.34*ac*lx+.32*dome);
      float bh=exp(-4.5*(ac-.42*lx)*(ac-.42*lx))*smoothstep(.18,.5,s)*(1.-smoothstep(.78,.97,s));
      wax=mix(wax,vec3(dot(wax,vec3(.3333)))*1.3+vec3(.035,.045,.06),bh*.36);
      float fo=1.-smoothstep(.1,.25,pg);
      float lw=max(.024,1.05*pg),wallW=(.05+.13*tk)*fo+lw;
      wax=chMixC(wax,accNow*(.8+.5*s),.26*(1.-smoothstep(wallW,wallW+.05,mg))*smoothstep(.45,.9,s));
      // the keel of the underside meets the tip: a soft V crease on the face where the leaf folds toward it
      wax*=1.-.35*fo*(1.-smoothstep(.0,.03+1.5*pg,abs(q.y)))*smoothstep(.72,.95,s);
      // the leaf's thickness: past a lit lip line, its rounded side wall shows as a band hugging the margin, widest at the tip,
      // in the blushed margin colour, lit where it faces the light; the kick's swell lights these walls tier by tier
      float nl=mix(sign(ac)*lx,localLight.x,tk);
      vec3 edgeC=chMixC(chRamp(palNow,t+1.)*.75,accNow,.1+.25*tk)*(.55+.6*max(nl,0.))*(1.+1.7*wave.x+.8*hi+.5*breathe);
      float sideB=fo*(1.-smoothstep(wallW-pg,wallW+pg,mg))*smoothstep(.1,.3,s);
#if HD>=1
      // Round the coloured wall from the ink outline up to the rolled lip.
      float relief=smoothstep(.5,1.8,uDetail)*(1.-smoothstep(.010,.044,pg));
      float bevel=clamp((mg-lw)/max(wallW-lw,pg),0.,1.);
      float crest=1.-smoothstep(.02,.16+pg/max(wallW-lw,pg),abs(bevel-.71+.13*nl));
      edgeC*=1.+relief*(-.55+.60*smoothstep(.0,.64,bevel)+.24*crest-.23*smoothstep(.8,1.,bevel));
      float seam=1.-smoothstep(.003,.012+pg,abs(mg-wallW-.019));
      wax*=1.-.48*relief*seam*smoothstep(.18,.46,s);
#endif
      wax=mix(wax,edgeC,sideB);
      wax=mix(wax,wax*1.25+edgeC*.35+.04,fo*(1.-smoothstep(.0,1.3*pg+.01,abs(mg-wallW)))*smoothstep(.2,.5,s)*.8);
      // dew along the margins: hats light a new third of the beads each time
      float dk=floor(s*6.),dhh=h21(vec2(dk,n));
      vec2 dv=vec2((fract(s*6.)-.5)/6.*1.29*scale.x/scale.y,mg-wallW-.045);
      float dr=max(.045,1.3*pg),dew=fo*(1.-smoothstep(dr-pg,dr+pg,length(dv)))*step(.5,dhh)*smoothstep(.2,.35,s)*(1.-smoothstep(.85,.92,s));
      wax=mix(wax,mix(edgeC,vec3(1.,.98,.92)*1.6,clamp(hats*step(.55,fract(dhh*7.+floor(uP5.w*3.)*.37))+.25,0.,1.)),dew);
#if HD>=1
      // A dark contact edge, a transmitted crescent and the reflected light.
      vec2 bead=dv/dr,ld=vec2(localLight.x,-sign(ac)*lx);
      float rimD=smoothstep(.47,.95,length(bead));
      float glint=1.-smoothstep(.09,.29+pg/dr,length(bead-.54*ld));
      vec3 drop=wax*(.76-.46*rimD+.78*rimD*max(-dot(bead,ld),0.));
      wax=mix(wax,mix(drop,vec3(1.,.97,.89),glint*(.66+.30*hi)),dew*relief);
#endif
      // fine stipple close up (fades before it could speckle)
      float stp=1.-smoothstep(.012,.03,pg);
      if(stp>0.){vec2 sg=q*vec2(24.,34.);float sh2=h21(floor(sg)+n);wax*=1.-stp*.3*(1.-smoothstep(.15,.28,length(fract(sg)-.5)))*step(.5,sh2)*smoothstep(.25,.6,s)*(1.-sideB);}
      wax=mix(wax,vec3(.004,.003,.006),(1.-smoothstep(lw-pg,lw+pg,mg))*.96*fo);
    }
    // the outer, older leaves lie lower and in the shade of the younger ones: each rosette darkens toward its rim,
    // so neighbouring plants are parted by depth and ink, not only by hue
    pigment+=wax*weight*(1.-(hero?.3:.24)*(1.-.7*smoothstep(.015,.05,pixel))*smoothstep(.45,1.,age))*(1.+.5*bw*(.4+.6*age));
  }
  return vec4(pigment,through);
}

// Bead leaves sit on a stem that follows the mapped row. Small pebbles in the
// open soil have the same footprint fade as the finest beads.
vec3 chGround(vec2 z,vec2 g,float pg,float px,vec4 pal,float t,vec3 under,float visible,vec2 zc,float carpet,float bed){
  vec2 grit=z*10.;
  vec2 stoneId=floor(grit),stone=fract(grit)-.5;
  float speck=h21(stoneId);
  stone-=vec2(speck-.5,fract(speck*11.1)-.5)*.34;
  // pebbles: rounded stones, lit from the garden's light, each in its own ink of shadow
  // pebbles of different sizes and shapes, not a grid of dots
  float prad=.1+.17*fract(speck*7.3);
  float pr=length((rot(speck*9.)*stone)*vec2(1.,1.2+.5*fract(speck*3.1)));
  float pebble=(1.-smoothstep(prad,prad+.03+px*10.,pr))*step(.62,speck)*(1.-smoothstep(.1,.4,px*10.))*(1.-bed);
  float pshade=(1.-smoothstep(prad,prad+.14,pr))*step(.62,speck)*(1.-bed);
  // The slate dressing still catches indirect light between closed plants.
  vec3 soil=mix(vec3(.035,.022,.016),vec3(.064,.058,.067),bed)*(1.+.28*speck)*(1.-.6*pshade);
  float y=g.y-.24*cos(PI*g.x);
  float stem=fract(y+.5)-.5;
  float stemMask=1.-smoothstep(.012,.027+pg,abs(stem));
  float node=floor(g.x*4.);
  float hold=.087+.029*h21(vec2(node,floor(y+.5)));
  vec2 b=vec2((fract(g.x*4.)-.5)*.31,stem-(.10+.01*cos(node*17.))*mix(-1.,1.,mod(node,2.)));
  float beadR=length(b*vec2(.92,1.25));
  float bead=1.-smoothstep(hold-pg,hold+pg,beadR);
  float recess=(1.-smoothstep(hold,hold+.065,beadR))*(1.-bead);
  float tiny=(1.-smoothstep(.044,.13,pg))*(1.-bed);
  vec3 shoot=chRamp(pal,t);
  soil=mix(soil,mix(vec3(.36,.32,.27),shoot*.4,.2)*(.7+.5*fract(speck*5.7))*(1.-.5*smoothstep(.0,prad,length(stone+vec2(.3,-.25)*prad))),pebble);
  float roundness=sqrt(max(1.-pow(min(beadR/hold,1.),2.),0.));
  float slash=1.-smoothstep(.035,.16,abs(b.x+.28*b.y+.017));
  float glint=clamp(uHat+uM1[2][2],0.,1.);
  vec3 pea=shoot*(.22+.57*roundness+.21*slash)*(1.+.55*uP3.y+.45*glint*slash);
  soil*=1.-.62*recess*tiny;
  soil=mix(soil,mix(shoot*.37,vec3(.17,.095,.033),.40),stemMask*.73*tiny);
  soil=mix(soil,pea,bead*tiny);
  // far out the under-garden is finer than a pixel: the ground takes its average colour, cell by cell,
  // so the gaps of a wide view read as a dense carpet of small plants, never as black voids
  float ch=h21(floor(zc)),ch2=fract(ch*7.13);
  vec3 rug=shoot*mix(1.,.6,step(.6,ch2))*(.42+.38*ch)*(1.+.75*uP3.y);
  soil=mix(soil,rug,carpet*.9);
  // (Dec 5) the gaps are dark and nearly neutral so the plants stand out (the brief): the carpet and stems keep a trace of their family's hue
  soil=mix(vec3(dot(soil,vec3(.3,.5,.2))),soil,.7)*mix(1.,.9,max(carpet,stemMask*tiny));
  // the kick's swell runs through the ground too, and a snare lifts the beads: the soil between plants is never dead
  vec2 gw=chWave(.1*sqrt(length(z)));
  vec2 gs2=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
  soil+=vec3(dot(shoot,vec3(.3,.5,.2)))*.05*uP3.y*(1.-carpet);   // (Dec 5) the dark gaps lift faintly with the bass, grey not olive
  float vine=max(stemMask,bead)*tiny*(1.-carpet);
  soil*=1.+.6*gw.x*(1.-.75*vine)+.6*max(gs2.x,gs2.y)*bead*tiny;
  // (Dec 5, round 5: a wash of the family's colour on every kick turned the ground dark olive in loud passages) the swell now
  // lights the grit instead: about half the small stones of the soil flash a cool grey and the rest stays dark
  float grit2=step(.42,fract(speck*13.7))*(1.-smoothstep(.2,.36,length(stone)))*(1.-pebble)*(1.-bed);
  soil+=vec3(.27,.27,.26)*gw.x*grit2*(1.-carpet)+vec3(dot(shoot,vec3(.3,.5,.2)))*.05*gw.x;
  // on loud kicks the vines and beads in the gaps hold their colour but drain toward grey, so the gaps never go khaki
  soil=mix(soil,vec3(dot(soil,vec3(.3,.5,.2))),.35*clamp(gw.x,0.,1.)*vine);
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
// (Dec 4 round 3) pots of five shapes: round, a rounded square, a hexagon, a fluted round and an octagon, each turned its own way.
// The mother pot in the middle stays round. The measure is 1 on the rim for every shape, so rim, ornament and soil follow it.
float chPotM(vec2 d,float h,float R){
  float k=floor(fract(h*23.7)*5.);
  if(R>.5||k<.5)return length(d);
  d=rot(fract(h*31.1)*TAU)*d;
  vec2 a=abs(d);
  if(k<1.5)return pow(pow(a.x,4.)+pow(a.y,4.),.25)*1.06;
  if(k<2.5)return max(a.x*.866+a.y*.5,a.y)*1.05;
  if(k<3.5)return length(d)*(1.+.045*cos(12.*atan(d.y,d.x+1e-9)));
  return max(max(a.x,a.y),(a.x+a.y)*.7071)*1.04;
}
vec3 chPotGeo(vec2 z,vec2 c,float R,float h,out vec2 d,out vec2 off){
  float hgt=fract(h*13.3),S=R*(1.+.045*chWave(.1*sqrt(length(c))).x);
  off=vec2(.42,-.9)*mix(min(R*(.1+.28*hgt),max(.37-R,0.)+.03),.1,step(.5,R));
  d=z-c;
  if(fract(h*3.3)>.8&&R<.5){d=rot(h*TAU*7.)*d;d.y/=.84;}
  return vec3(chPotM(d,h,R)/S,chPotM(z-c+off,h,R)/S,S);
}

// (Dec 4 round 2) garden paths: in the golden bed two, in the ringed bed three, curving out from the centre like the arms of a
// slow spiral. x is the signed distance to the nearest path's middle line, y the distance along it, z the path's half width (0 off the path)
vec3 chPath(vec2 z,int lay,float al){
  if(lay!=4&&lay!=5)return vec3(9.,0.,0.);
  float r=length(z),th=atan(z.y,z.x+1e-9),k=lay==4?2.:3.,c=lay==4?-1.7:1.2;
  float s=(th*k+c*log(max(r,.04)))/TAU+al*3.1;
  float f=fract(s+.5)-.5;
  float d=r*f*TAU/k/sqrt(1.+c*c/(k*k));   // signed: the two sides of the path
  float w=(lay==4?.15:.13)*smoothstep(.38,.8,r);
  return vec3(d,r*sqrt(1.+c*c/(k*k))/(lay==4?.21:.19)+7.*floor(s+.5),w);
}
// (Dec 8) the display garden's bed at a point: xy its centre, z its half size (.6 a whole bed, .3 a half, .15 a quarter).
// Every bed edge lies on the .3 grid, so the little flowers on the kerbs can ask which beds meet at a grid point.
vec3 chBedAt(vec2 z,float al){
  vec2 cl=floor(z/1.2+.5),c=cl*1.2;float hf=.6;
  if(dot(cl,cl)>.5&&h21(cl+floor(al*17.)+.5)<.68){
    hf*=.5;c+=(step(c,z)-.5)*2.*hf;
    if(h21(c*7.3+floor(al*17.))<.4){hf*=.5;c+=(step(c,z)-.5)*2.*hf;}
  }
  return vec3(c,hf);
}
vec3 chWall(vec2 p,vec4 M,vec3 under,float wipe){
  int c0=int(M.x+.5);
  int lay=c0&7,pal=(c0>>12)&15,spiral=((c0>>16)&3)-1,bandK=1+((c0>>18)&3),armI=(c0>>20)&3;
  int poleKind=((c0>>3)&7)%5,mK=(c0>>3)&7,motherKind=mK==5?7:(mK==6?6:(mK==7?10:poleKind));   // (pass 28 Nov) no plain barrel dome as the mother: the spiral aloe, the agave or the dudleya instead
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
  // (Dec 5, owner: "another pattern for it to go off of") the display garden: a grid of stone-kerbed beds split like a quilt
  // into large beds, halves and quarters, each bed planted in rows with ONE kind of succulent (now and then two in a
  // checker), so every kind reads on its own; the mother plant has the middle bed. Far out it is a patchwork of colours.
  float bedH=0.,bedHalf=.6,bedN=1.,bedSp=1.,bedLv=0.;vec2 bedC=vec2(0.),bedMin=vec2(0.);
  if(lay==7){
    vec3 bb=chBedAt(z,al);
    bedC=bb.xy;bedHalf=bb.z;bedLv=bedHalf<.2?2.:(bedHalf<.4?1.:0.);
    bedH=h21(bedC*3.1+floor(al*17.)+.7);
    bedN=bedLv<.5?4.:(bedLv<1.5?2.+step(.5,bedH):1.+step(.7,bedH));
    float inner=bedHalf-.05;
    bedSp=2.*inner/bedN;bedMin=bedC-inner;
  }
  vec3 pigment=vec3(0.);
  float through=1.;
  // (Dec 5) lithops, string of pearls and euphorbia are drawn once per pixel after the plant loop (a deferred job: the
  // candidate nearest its own middle is kept with what lay above it, and laid back in its place in the order); far cheaper
  // to compile than a third kind of plant inside the loop
  float oM=1e9,oR=1.,oPx=1.,oPh=0.,oTone=0.,oBand=0.,oLag=0.,oVis=0.,oT=1.,oLift=1.;vec2 oQ=vec2(0.);vec4 oF=vec4(0.);vec3 oP=vec3(0.);int oKind=-1;
  // Work youngest/highest plants first. The two candidates on each side of a
  // staggered row remain in the search across its seam, including during kicks.
  // The under-garden: a lit carpet of medium rosettes and small pups seen in the gaps. It is further away,
  // so a zoom moves it less than the bed above it. Two staggered grids; grid A over grid B and
  // even columns over odd ones, the same in every pixel.
  float zbS=pow(zm,.24),sb=.17;
  float farD=1.-smoothstep(.2,.5,zm);
  vec2 zb=z*zbS;
  // Only the two nearest pots or six neighbours on rings precede the carpet.
  int sites=9-7*int(lay==6)-3*int(lay==5);
#ifdef PHONE
  // Only one layout supplies neighbours. Keep its data live across the leaf loop
  // instead of carrying the grids, pots and spiral basis together.
  vec4 layoutA,layoutB;
  if(lay==6){layoutA=pA;layoutB=pB;}
  else if(lay==7){layoutA=vec4(bedMin,bedSp,bedN);layoutB=vec4(bedC,bedH,bedHalf);}
  else if(lay==5){layoutA=vec4(rk0,thz,0.,0.);layoutB=vec4(0.);}
  else if(lay==4){layoutA=vec4(vi0,vj0,vF1,vF2);layoutB=vec4(vN,0.,0.,0.);}
  else{layoutA=vec4(fp,flp,side);layoutB=vec4(g,pxw,0.);}
  for(int slot=CH0;slot<14;slot++){
#else
  for(int slot=CH0;slot<14;slot++){
#endif
    if(min(through,cover)<.001)break;
    if(lay==7&&slot>4)break;
    int i=slot+int(slot>sites)*(9-sites);
    if(i>=14)break;
    vec2 q=z-origin,center=origin;
    float radius=garden?(lay==6?.42:.31):.41,pixel=px,phase=al+.30*float(spE);
    float tone=.86+.23*al,armBand=mod(floor(al*7.),8.),spin=1.,lag=0.,lift=1.,alt=0.;
    float visible=cover,dH=-1.,dF=-1.;
    bool flowering=true;
    int kind=motherKind;
    if(i>=10){
      if(potIn<=1.-px/potR)break;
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
      kind=chK(int(floor(h2*16.))+poleKind+2);
      if(fract(h*7.31)<.16)kind=5;
      phase=h*TAU;
      tone=3.+1.6*h+.35*floor(length(site)*2.2)-1.4*gB;
      alt=1.;
      armBand=mod(cx+ci.y,8.);
      spin=-1.;
      lag=.15+.10*sqrt(length(site));
      lift=mix(1.,.82,gB)*(1.-.5*(1.-smoothstep(1.,1.32,potIn)))*(1.-.46*farD*float(lay!=2));
      flowering=false;
      visible*=smoothstep(1.-px/potR,1.+px/potR,potIn);
      visible*=1.-smoothstep(.07,.24,pixel/radius);
      if(max(dot(q,q)-3.7249*radius*radius,.002-visible)>0.)continue;
    }
    else if(i>0&&lay==6){
#ifdef PHONE
      vec4 pp=i==1?layoutA:layoutB;
#else
      vec4 pp=i==1?pA:pB;
#endif
      if(pp.z<.01||pp.z>.5)continue;
      {
        float h=pp.w,h2=fract(h*17.37);
        center=pp.xy;q=z-center;
        kind=chK(int(floor(h2*16.))+poleKind);
        if(fract(h*7.31)<.28)kind=5;
        // the plant spills over its rim (leaves reach past the pot onto the neighbours)
        radius=pp.z*.6*(.85+.35*h2);
        float pring=floor(length(center)/1.55+.35);
        phase=h*TAU;tone=1.25*pring+.9*fract(h*3.1)+2.;alt=step(.5,fract(h*2.9));armBand=mod(floor(h*8.),8.);
        spin=mix(1.,-1.,alt);lag=.1*sqrt(length(center));flowering=h>.7;
        visible*=1.-smoothstep(.15,.50,pixel/radius);
        if(max(dot(q,q)-3.7249*radius*radius,.002-visible)>0.)continue;
      }
    }
    else if(i>0&&lay==7){
      // the four plants round this pixel (a plant reaches less than one grid step), in one fixed order by the parity of
      // their grid cell, so a leaf lies over or under its neighbour the same way in every pixel
#ifdef PHONE
      vec2 bedMin=layoutA.xy,bedC=layoutB.xy;
      float bedSp=layoutA.z,bedN=layoutA.w,bedH=layoutB.z,bedHalf=layoutB.w;
      float m=float(i-1);
#else
      float m=float(i-1);
#endif
      vec2 b0=floor((z-bedMin)/bedSp-.5);
      vec2 gi=b0+mod(vec2(mod(m,2.),floor(m*.5))-b0,2.);
      if(min(min(gi.x,gi.y),bedN-1.-max(gi.x,gi.y))<0.)continue;
      center=bedMin+(gi+.5)*bedSp;
      if(length(center)<.3)continue;   // the mother plant's place
      float h=h21(gi+bedC*5.7+floor(al*17.)),h2=fract(h*17.37);
      kind=chK(int(floor(bedH*16.)+7.*step(fract(bedH*9.1),.3)*mod(gi.x+gi.y,2.)));
      // music: every kick turns the plants of a bed one leaf on (alternate beds the other way); a snare punches the plants
      // of alternate beds open
      float bA=mod(floor(bedC.x*4.+.5)+floor(bedC.y*4.+.5),2.);
      vec2 snb=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
      radius=bedSp*mix(.43,.4,step(bedN,1.5))*(.92+.16*h2)*(1.+.12*mix(snb.x,snb.y,bA));
      // (Dec 8) a plant at the side of its bed is kept small enough that its leaves and chicks stop short of the bed's edge:
      // the pixels of the next bed never draw it, so a larger plant was cut off straight along the kerb
      { vec2 ce=abs(center-bedC);radius=min(radius,(bedHalf-max(ce.x,ce.y)-.006)/1.86); }
      q=z-center;
      phase=h*TAU+.8*uP2.x*mix(1.,-1.,bA);
      tone=2.+1.1*bedLv+1.7*fract(bedH*5.3)+.3*h2;
      alt=step(.5,fract(bedH*7.3));
      armBand=mod(gi.x+3.*gi.y,8.);
      spin=mix(1.,-1.,mod(gi.x+gi.y,2.));
      lag=.10*sqrt(length(center));
      flowering=h>.75;
      visible*=1.-smoothstep(.15,.50,pixel/radius);
      if(max(dot(q,q)-3.7249*radius*radius,.002-visible)>0.)continue;
    }
    else if(i>0&&garden){
      // one global order: inner plants first, so a leaf is over or under its neighbour the same way in every pixel
      float h,ringKind=-1.,ringSet=0.;
      if(lay==4){
#ifdef PHONE
        float vi0=layoutA.x,vj0=layoutA.y,vF1=layoutA.z,vF2=layoutA.w,vN=layoutB.x;
        float m=float(i-1);
#else
        float m=float(i-1);
#endif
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
          lift=mix(1.,.45-.21*farD,mAmt*(1.-inLeaf));
          radius*=mix(1.,mix(.66,1.08,inLeaf),mAmt);
        }
        armBand=mod(n,8.);
        spin=mix(1.,-1.,mod(n,2.));
        lag=.10*sqrt(rn);
      } else {
#ifdef PHONE
        float rk0=layoutA.x,thz=layoutA.y;
        float m=float(i-1),k=rk0+floor(m/2.)-1.;
#else
        float m=float(i-1),k=rk0+floor(m/2.)-1.;
#endif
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
        ringKind=mod(k*3.+mod(j,2.)*2.*step(4.,k),6.);ringSet=mod(floor(k*.5),2.);
        armBand=mod(k,8.);
        spin=dir;
        lag=.10*sqrt(R);
      }
      float h2=fract(h*17.37);
      kind=chK(int(floor(h2*16.))+poleKind);
      if(fract(h*7.31)<.18)kind=5;
      if(ringKind>=0.)kind=ringKind>4.5?5:chK(int(ringKind)+poleKind+5*int(ringSet));
      else{if(h<.20)radius*=.66;
      if(h>.86)radius*=1.12;}
      flowering=h>.8;
      q=z-center;
      phase=h*TAU;
      visible*=1.-smoothstep(.15,.50,pixel/max(radius,1e-4));
      if(max(max(1e-3-radius,dot(q,q)-3.7249*radius*radius),.002-visible)>0.)continue;
    }
    else if(i>0){
#ifdef PHONE
      vec2 fp=layoutA.xy,g=layoutB.xy;
      float flp=layoutA.z,side=layoutA.w,pxw=layoutB.z;
      float row=floor(g.x+.5)+float((i-1)/3)-1.;
#else
      float row=floor(g.x+.5)+float((i-1)/3)-1.;
#endif
      float offset=.24*mix(1.,-1.,mod(row,2.));
      float j=floor(g.y-offset+.5)+float((i-1)%3)-1.;
      vec2 id=vec2(mod(row,16.),mod(j,N/pitch.y));
      float h=h21(id+floor(al*17.));
      float h2=fract(h*17.37);
      // (Dec 9, the lead: "at distance the beds should resolve into designed drifts of colour with dark soil paths between")
      // the rows are planted in drifts of four rows by three plants, one kind and one colour family to a drift, with a path of
      // dark soil (an unplanted column) between neighbouring drifts and smaller plants on the drift's outer row; inside a drift
      // the colour runs light at its heart to deep at its rim, so far off each drift reads as one big rosette
      vec2 dI=floor(id/vec2(4.)),dl=mod(id,vec2(4.));
      if(dl.y>2.5)continue;
      dH=h21(dI+floor(al*17.)+.5);
      kind=chK(int(floor(dH*16.))+poleKind);
      if(fract(dH*7.31)<.12)kind=5;
      if(h<.15)kind=chK(int(floor(h2*16.))+poleKind);
      vec2 site=vec2(row,j+offset)+vec2(h-.5,h2-.5)*.16;
      q=(g-site)*pitch;
      radius=1.66+.55*h2;   // a little smaller than the row pitch, so dark soil and bead stems show between the plants
      if(h<.23)radius*=.8;
      if(h>.86)radius*=1.065;
      if(dl.x>2.5)radius*=.7-.15*farD;
      radius*=1.-.2*farD*step(.5,abs(dl.y-1.));   // far off, the plants beside a path stand back from it so the path reads
      if(kind==3)radius=min(radius,2.30);
      flowering=h>.8;
      pixel=pxw;
      visible*=1.-smoothstep(.15,.50,pixel/radius);
      if(max(dot(q,q)-3.7249*radius*radius,.002-visible)>0.)continue;
      vec2 d=chDiv(vec2(side*q.x,q.y),fp);d.y*=flp;
      center=z-d;
      phase=.9*al+h*TAU;
      float dc=length((dl-vec2(1.5,1.))/vec2(1.5,1.));
      tone=6.*fract(dH*3.7)+(1.5+2.5*farD)*dc+.2*h2*(1.-farD)+.15*(reg*id.x/16.+around*id.y*pitch.y/N);
      // Shade each drift as a group, holding its inner plants together and
      // keeping the smaller outer ones a step below them.
      lift=1.-.68*farD*smoothstep(.43,1.30,dc);
      // the families rotate over neighbouring drifts (two in five the bed's family, two its partner, one a companion), never by chance,
      // so no stretch of beds is all one colour
      float fi=mod(dI.x+2.*dI.y,5.);
      alt=step(1.5,fi)*step(fi,3.5);
      dF=step(3.5,fi);
      armBand=mod(id.x,8.);
      spin=mix(1.,-1.,mod(id.x+id.y,2.));
      lag=.06*length(id-vec2(8.,0.));
    }
    // a mother barrel cactus stands smaller than a mother rosette: a cactus that size is one plain dome filling the view
    if(i==0&&kind==5)radius*=.62;
    // (pass 28 Nov) the owner's word: no plant taller than a third of the frame at home (zoom .6, where the frame is 1.67 garden units tall):
    // a plant's leaves reach about 1.85 radii, so no plant's radius is over .15 garden units (its place in the bed stays where it was)
    // and the cacti (seen from above, a large one is a plain striped dome) stay small: a plant set to be a cactus larger than about
    // a twentieth of the frame grows as one of the new detailed kinds instead
    { float zr=radius*px/max(pixel,1e-9),zc=i==0?.175:.15;if(zr>zc)radius*=zc/zr;   // (Dec 8) the hero a little larger
      if(kind==5&&zr>.07&&!(i==0&&lay==6))kind=chK(int(fract(phase*.731)*5.)+5); }
    if(dot(q,q)>(i==0?4.8:3.7249)*radius*radius)continue;
    if(i>0){vec3 pc=chPath(center,lay,al);if(abs(pc.x)<pc.z+.3*radius)continue;}
    vec4 fA=mix(FA,FB,alt),fB=mix(FB,FA,alt);
    { float cq=fract((lay==7?bedH*9.7:phase)*.6180339+.37);ivec2 cc=CHC[clamp(alt>.5?palB:pal,0,13)];
      if(dF>=0.)cq=dF>.5?mix(.1,.3,step(.5,fract(dH*5.3))):.9;
      if(i>0&&cq<.42)fA=chFam(cq<.21?cc.x:cc.y); }
    if(kind==11||kind==12||kind==15){
      float mtr=dot(q,q)/(radius*radius);
      if(mtr<oM){oM=mtr;oKind=kind;oQ=q;oR=radius;oPx=pixel;oPh=phase+spin*uP2.y;oF=fA;oTone=tone;oBand=armBand;oLag=lag;oVis=visible;oP=pigment;oT=through;oLift=lift;}
      continue;
    }
    float mtr=dot(q,q)/(radius*radius);
    if(i>0||mtr<3.42){
      vec4 plant=chRosette(q,radius,pixel,phase+spin*uP2.y,fA,fB,light,hi,hh,center,wipe,visible,tone,kind,armBand,flowering,lag,float(i==0));
      pigment+=through*plant.rgb*lift;
      through*=plant.a;
    }
    // (Dec 8) the companions: a sempervivum's chicks and the mother plant's ring of small flowers, drawn right under the plant's own
    // leaves and over everything below it, in every pixel they cover (they were a deferred job that a stone or a pearl nearby
    // could win, which cut them off)
    if((kind==1||i==0)&&mtr>.81&&through>.002&&visible>.002){
      float rsh;
      vec4 rg=chRing(q/radius,pixel/radius,phase+spin*uP2.y,fA,fB,light,hi,hh,lag,tone*7.13+armBand*.37+float(i==0)*al*3.1,tone,float(i==0)*(1.+float(kind==1)),rsh);
      float ra=rg.a*visible;
      pigment+=through*rg.rgb*ra*lift;
      through*=(1.-ra)*(1.-.5*rsh*visible*(1.-ra));
    }
  }
  if(through>.001){
    float t=baseTone+uP2.z+.9*uP3.y;
    vec4 gF=FA;
    if(uP5.x>=0.&&psi<uP5.x)gF=FB;
    target=chGround(z,g,pxw/pitch.y,px,gF,t,target,cover,zb/(sb*vec2(1.,1.732)),lay==7?0.:smoothstep(.05,.2,px*zbS/.07)*(lay<4?.35:1.),float(lay==7));   // (Dec 9) in the flowing beds the far carpet stays dark, so the paths between drifts read
    if(lay==7){
      // the beds: two in three are top-dressed with grey grit or blue-grey crushed slate (dark, so the plants stand out),
      // and every bed has a kerb of bevelled slate blocks with inked joints. The kick's wave lights grit and kerbs ring by
      // ring from the middle, a snare flashes the kerbs of alternate beds, the highs wet the stone, hats glint in the mica.
      vec2 lb=z-bedC;
      float e=bedHalf-max(abs(lb.x),abs(lb.y)),kw=.045;
      vec2 kwv=chWave(.1*sqrt(length(z)));
      float dress=fract(bedH*4.7);
      if(dress>.2&&e>kw-px){
        vec2 gq=z*55.;float gh=h21(floor(gq));
        float gv=(1.-smoothstep(.12+.2*fract(gh*5.1),.3+.2*fract(gh*5.1),length(fract(gq)-.5-.4*(vec2(gh,fract(gh*7.))-.5))))*step(.35,fract(gh*3.3));
        vec3 grit=mix(vec3(.12,.12,.11),vec3(.08,.085,.11),step(.6,dress))*(.55+.9*gh)*(1.+.9*kwv.x+.3*uP3.y+1.2*hi);
        grit+=vec3(.75,.8,.85)*step(.78,fract(gh*11.3+floor(uP5.w*3.)*.37))*clamp(uHat,0.,1.);   // hats glint in the grit, a new third each time
        target=mix(target,target*.6+grit*mix(gv,.4,smoothstep(.25,.6,px*55.)),cover);
      }
      if(e<kw+px){
        float alongK=abs(lb.x)>abs(lb.y)?lb.y:lb.x;
        float blk=floor(alongK/.13+.5),bf=alongK-blk*.13;
        float hb=h21(vec2(blk,bedH*31.));
        float jd=min(min(e,kw-e),.065-abs(bf));
        vec3 kc=mix(vec3(.05,.055,.065),vec3(.08,.075,.07),hb)*(.7+.5*smoothstep(0.,.018,jd));
        vec2 sn3=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
        float bAlt=mod(floor(bedC.x*4.+.5)+floor(bedC.y*4.+.5),2.);
        kc*=1.+.8*kwv.x+.4*uP3.y+2.4*mix(sn3.x,sn3.y,bAlt)+1.6*hi*smoothstep(-.02,.03,(lb.x+lb.y)*.3+jd);
        kc*=1.2/(1.+1.4*max(kc.r,max(kc.g,kc.b)));
        kc+=vec3(.9,.95,1.)*step(.985,h21(floor(z*240.)))*clamp(.5*hi+uHat,0.,1.)*.7;
        kc=mix(kc,vec3(.008,.007,.006),(1.-smoothstep(.3*px,1.5*px,jd))*.9);
        target=mix(target,kc,(1.-smoothstep(kw-px,kw+px,e))*cover);
      }
      // (Dec 8) little flowers on the kerbs: on the points of a .15 grid that lie on a kerb (where the beds on either side differ),
      // in four arrangements chosen per stretch of garden: flowers at the corners only, a garland at every point (big at the
      // corners, alternating kinds between), spaced flowers, or a close ring of small buds. Each flower stays inside its own
      // grid square, and both beds of a kerb draw the same flower, so none is cut off. Music: the kick's wave swells them ring by
      // ring from the middle, the bass breathes them, a snare pops alternate ones open, hats sparkle a third, the mids turn them.
      {
        vec2 mi=floor(z/.15+.5),M=mi*.15,par=mod(mi,2.);
        if(par.x*par.y<.5&&length(z-M)<.075){
          vec3 b1=chBedAt(M+vec2(.01,.01),al),b2=chBedAt(M+vec2(-.01,.01),al),b3=chBedAt(M+vec2(.01,-.01),al),b4=chBedAt(M+vec2(-.01,-.01),al);
          float onK=step(.001,length(b1-b2)+length(b1-b3)+length(b1-b4));
          float junc=(1.-par.x)*(1.-par.y),ai=par.x>.5?mi.x:mi.y;
          float hst=h21(floor(mi/8.)+floor(al*17.)+3.3),sty=floor(hst*4.),hk=h21(mi+floor(al*17.)*.37);
          float show=onK*(sty<.5?junc:(sty>1.5&&sty<2.5?max(junc*.0,step(mod(ai,4.),1.5)*(1.-junc)):1.));
          if(show>.5){
            float sz=junc>.5?.05:(sty<1.5?mix(.039,.03,step(2.,mod(ai,4.))):(sty<2.5?.04:.029));
            float kq=floor(hk*4.),kf=sty<.5?kq+1.+step(1.5,kq):(sty<1.5?(junc>.5?mix(1.,4.,step(.5,hst)):mix(mix(2.,5.,step(.5,fract(hst*3.3))),3.,step(2.,mod(ai,4.)))):(sty<2.5?2.*floor(hk*2.99):mix(3.,5.,mod(ai+mi.x+mi.y,2.))));   // (Dec 9) six kinds
            vec2 fw=chWave(.1*sqrt(length(M)));
            vec2 fsn=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
            float falt=mod(mi.x+mi.y,4.)<1.5?1.:0.,fpop=max(fsn.x,fsn.y)*falt;
            sz*=1.+.22*fw.x+.06*min(uP3.y,1.);
            float cp=fract(hk*5.3+hst);
            vec3 c1=cp<.3?chHSV(FA.w,.78,1.):(cp<.55?chHSV(FB.w+.05,.75,1.):(cp<.75?vec3(.95,.93,.88):chHSV(fract(FA.x+.5),.7,1.)));
            vec3 c2=chHSV(FB.z,.75,.9);
            if(kf<.5){c1=chRamp(FB,2.+3.*hk);c2=chMixC(c1,chAcc(FB),.55);}
            float bsh;
            vec4 bl=chBloom((z-M)/sz,px/sz,int(kf),c1,c2,light,.6+.4*max(fpop,fw.x),hh*step(.66,fract(hk*7.7+floor(uP5.w*3.)*.37)),hk*6.+uP2.y*mix(1.,-1.,falt)+fpop,bsh);
            bl.rgb*=(1.+.5*fw.x+.4*hi)*(1.+.6*fpop);
            float fv=(1.-smoothstep(.16,.36,px/sz))*cover;
            target=mix(target*(1.-.5*bsh*fv),bl.rgb,bl.a*fv);
          }
        }
      }
    }
    { vec3 pt=chPath(z,lay,al);
      if(pt.z>0.&&abs(pt.x)<pt.z+6.*px){
        // flagstones laid along the path in pale weathered stone, fine gravel in the joints, an inked kerb on each side
        float ac=pt.x/max(pt.z,1e-4),u=pt.y;
        float row=floor(u),fu=fract(u)-.5,hs=h21(vec2(row,floor(al*17.)));
        // some rows are one broad slab, others two smaller stones side by side, each a little turned and of its own size
        float two=step(.4,hs),sideS=two*sign(ac+1e-5);
        float hk=h21(vec2(row,sideS+floor(al*17.)+5.));
        vec2 sq=vec2(fu-(hk-.5)*.08,ac*.5-sideS*.24-(hs-.5)*.1);
        sq=rot((hk-.5)*.25)*sq;
        vec2 sw=abs(sq)-mix(vec2(.33+.08*hs,.38),vec2(.27+.12*hk,.15+.05*hk),two);float sd=length(max(sw,0.))+min(max(sw.x,sw.y),0.)-.09;
        sd*=pt.z*1.6;
        float flag=1.-smoothstep(-px,px,sd+.012*pt.z);
        float gr=h21(floor(z*240.)),gr2=h21(floor(z*240.)+3.1);
        vec2 gw2=chWave(.1*sqrt(length(z)));
        // slate and blue-grey flags with now and then a warm sandstone one, mottled, each with a lit and a shaded bevel
        float sk=fract(hs+hk*1.7);
        vec3 stoneC=mix(mix(vec3(.13,.14,.16),vec3(.19,.19,.20),sk),vec3(.22,.18,.14),step(.82,fract(hk*5.3)));
        stoneC*=.88+.14*sin(z.x*53.+3.*sin(z.y*41.))*sin(z.y*47.+hk*9.);
        float bev=smoothstep(-.06*pt.z,0.,sd),lit=dot(normalize(sq+1e-5),vec2(-.6,.8));
        stoneC*=(1.+bev*(.9*lit-.15))*(1.+.9*gw2.x+.8*uP3.y);
        // a snare lights every other row of stones in turn, the highs wet the stone (a cool sheen across each slab), the hats glint in the mica
        vec2 sn2=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
        stoneC*=1.+3.6*mix(sn2.x,sn2.y,mod(row,2.))+2.8*hi*(.4+.6*smoothstep(-.3,.4,sq.x+sq.y));
        stoneC*=1.5/(1.+1.1*max(stoneC.r,max(stoneC.g,stoneC.b)));   // a loud passage lights the stones, never to white
        stoneC+=vec3(.9,.95,1.)*step(.97-.06*hi,gr)*flag*clamp(hi+uHat,0.,1.)*.8;
        vec3 gravel=mix(vec3(.035,.035,.03),vec3(.05,.10,.04),step(.6,gr))*(.6+.8*gr)*(1.+.6*gw2.x)+vec3(.2,.24,.17)*(.04+.22*uP3.y+.2*gw2.x+.7*max(sn2.x,sn2.y)+.3*hi)*(.5+gr)+vec3(.6,.65,.7)*step(.93,gr2)*clamp(hi*1.3,0.,1.)*.35;
        vec3 pathC=mix(gravel,stoneC,flag);
        float edge=1.-smoothstep(.6*px,1.8*px,abs(abs(pt.x)-pt.z));
        float inP=1.-smoothstep(pt.z-px,pt.z+px,abs(pt.x));
        target=mix(target,pathC,inP*cover);
        target=mix(target,vec3(.008,.007,.006),edge*cover*.85);
      }
    }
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
        vec3 glaze=chRamp(gp,gt+3.)*(.8+.45*uP3.y+.6*potW.x),paint=mix(chFlw(gp),chAcc(gp),step(.5,fract(potH*9.1)))*(.75+.25*fract(potH*5.7));glaze=mix(vec3(dot(glaze,vec3(.3333))),glaze,.55);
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
        { // pass 1 Dec (owner: "much more spectacular"): the soil of every pot is a top dressing of polished glass pebbles laid
          // in rings round the plant, the two inks of the pot set in spiral arms (a mosaic mandala in each pot, where a dark
          // disc was). Each pebble is a lit dome with a highlight, dark grout between. The music: the mids turn alternate rings
          // against each other, the bass swells the pebbles, the kick's wave lights them ring by ring from the plant outward,
          // the snare flashes alternate rings, the hats glint a few
          float K=9.,rw=.62/K,rk=floor(rr/rw),rc=(rk+.5)*rw;
          float Nk=max(floor(TAU*rc/rw*.92),5.),dirK=mod(rk,2.)*2.-1.;
          float ua=th/TAU*Nk+dirK*uP2.x*.6/(1.+.2*rk)+.5*mod(rk,2.)+potH*7.,ui=floor(ua);
          vec2 pq=vec2((fract(ua)-.5)*TAU*rc/Nk,rr-rc)/rw;
          float pbr=.42*(1.+.12*uB1.y+.08*uB1.x),pd=length(pq);
          float pe=1.-smoothstep(pbr-ppx/rw,pbr+ppx/rw,pd);
          float arms=3.+2.*floor(fract(potH*4.3)*3.),arm=mod(ui*arms/Nk+rk*.38+potH*5.,1.);
          vec3 pcol=chMixC(glaze,paint,step(.5,arm));
          pcol=chMixC(pcol,chRamp(gp,gt+.5+rk*.17),.35*step(.82,fract(arm*3.)));
          vec3 pn=normalize(vec3(pq/pbr*.8,sqrt(max(1.-pd*pd/(pbr*pbr),0.))));
          float pl=.25+.95*max(dot(pn,light),0.),ps=pow(max(dot(pn,normalize(light+vec3(0.,0.,1.))),0.),24.);
          float pk=chWave(.1*sqrt(length(potC))+.22*rr).x;
          float sn=max(clamp(uP4.x/.05,0.,1.)*exp(-uP4.x*3.24),clamp(uP4.y/.05,0.,1.)*exp(-uP4.y*3.24))*mod(rk,2.);
          float hg=hh*step(.86,fract(ui*.618+rk*.31+floor(uP5.w*4.)*.27));
          vec3 pv=pcol*pl*(.55+.9*pk*smoothstep(.15,0.,abs(fract(rk*.37-uP3.y)-.5)-.2)+.7*pk+.8*sn)+vec3(1.,.96,.9)*(ps*(.5+1.2*hh)+1.4*hg*exp(-pd*pd*20.));
          soil=mix(soil*(.7+.3*smoothstep(.4,.6,pd)),pv,pe*(1.-smoothstep(.06,.12,ppx/rw*.3)));
          soil=mix(soil,pcol*.22,smoothstep(.06,.12,ppx/rw*.3));   // far out: the pebbles' average colour, no shimmer
        }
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
  if(oKind>0){
    float osh,spec=uM2[int(oBand/3.)][int(mod(oBand,3.))];
    float wash=oTone+.35*max(uP3.x,0.)+.25*smoothstep(.02,.34,uM1[2][2]);
    // the stones, pearls and columns swell on the kick's wave and with the bass, and punch on a snare, as the rosettes do
    // (not the chicks, which sit at the edge of their mother's reach)
    vec2 owv=chWave(oLag),osn=clamp(uP4.xy/.05,0.,1.)*exp(-uP4.xy*3.24);
    float oS=oR*(1.+(1.-float(oKind==1)-.7*float(oKind==12))*(.13*owv.x+.07*min(uP3.y,1.)+.08*max(osn.x,osn.y)));   // pearl strands reach far: less
    vec4 oc=chOdd(oQ/oS,oPx/oS,oPh,oF,wash+.5*spec,light,hi,hh,spec,owv,oTone*7.13+oBand*.37,oLag,oKind,osh);
    float ca=oc.a*oVis;
    col=oP+oT*oc.rgb*ca*oLift+(1.-ca)*(1.-.55*osh*oVis*(1.-ca))*(col-oP);
  }
  return chSun(col,z,lay);
}

// Moths: pollinators flying through the garden in lanes, alternate lanes the other way. On every beat each
// one hops up (it grows a little and its shadow slides away below it); hats beat the wings; highs light the
// eyespots; the wings carry the garden's two palettes. One moth per lane slot, so one candidate per pixel.
#endif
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
#ifdef PHONE
    // The shadow is already applied. While visible, pq < .14 and open >= .3,
    // so even the wing fringe stays within 1 + .14/.3 of the body.
    if(dot(q,q)>2.25)return col;
    vec3 m=chMothShape(q,open);
#else
    vec3 m=chMothShape(q,open);
#endif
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

#ifdef PHONE
void realm(){
  vec2 p=scr();
  vec4 M=vec4(uM1[0],uM1[1].x),next=vec4(uM1[1].yz,uM1[2].xy);
  // A fine moving front selects a single bed even on a drop.
  if(uP2.w>0.&&length(p)<uP2.w*1.4+.025*sin(14.*atan(p.y,p.x+1e-7)))M=next;
  vec4 A,B;
  vec3 col=chPocket(p,M,A,B);
  col=chMoths(p,col,A,B);
  fragColor=vec4(chHR(col,.13*sin(uHue*TAU)),0.);
}
#else
// pass 1 Dec (owner: "keep making it more spectacular"): fireflies over the garden. Two layers of glowing motes drift above
// the plants (the far layer smaller, slower and less moved by the zoom, so the garden gains depth). Each mote breathes on its own;
// the bass and the kick swell them, the highs brighten them all, and every hat flashes a different third of them.
vec3 chMotes(vec2 p,vec3 col,vec4 pal,vec4 palB){
  float zm=max(uZoom,.05),t=mod(uMT,3600.);
  vec3 add=vec3(0.);
#if HD>=1
  const int NL=2;
#else
  const int NL=1;
#endif
#ifdef PHONE
  for(int L=0;L<NL;L++){
#else
  for(int L=CH0;L<NL;L++){
#endif
    float fl=float(L),zl=pow(zm,mix(1.,.6,fl)),sc=mix(3.2,5.2,fl);
    float px=sc/(uRes.y*zl),lf=smoothstep(.07,.03,px);   // pulled far out the motes thin away (never speckle)
    vec2 z=rot(uSeed.y*TAU+1.3+fl*2.1)*p/zl*sc+vec2(t*.05,t*.031)*(1.-.4*fl)+vec2(.35*uP2.z,0.);
    vec2 b=floor(z-.5);
#ifdef PHONE
    for(int i=0;i<2;i++)for(int j=0;j<2;j++){
#else
    for(int i=CH0;i<2;i++)for(int j=CH0;j<2;j++){
#endif
      vec2 c=b+vec2(float(i),float(j));
      float h=h21(c+fl*41.7+uSeed.zw*19.);
      if(h<.3){   // (pass 2 Dec) half as many, finer: they had become a pink haze over everything
        float h2=fract(h*17.3),h3=fract(h*29.1);
        vec2 mc=c+.5+.15*vec2(sin(t*(.5+.6*h2)+h*TAU),cos(t*(.4+.5*h3)+h2*TAU));
        float d=length(z-mc);
        float r=.032*(1.+.6*uB1.x+.8*uKick)*(.7+.6*h3);
        float fh=step(.66,fract(h*7.7+floor(uMT*4.)*.37))*uHat;
        float tw=.5+.5*sin(t*(1.1+h2)+h*20.);
        float br=(.5+.6*tw)*(1.+2.*uB2.z+3.*fh+1.2*uKick)*mix(1.,.65,fl);
        float core=exp(-d*d/(r*r*.4+px*px*.6)),halo=exp(-d/(r*1.4))*smoothstep(.22,.1,d);
        vec3 mcol=mix(chFlw(h2<.5?pal:palB),vec3(1.,.97,.85),.45);
        add+=mcol*br*(2.4*core+.45*halo)*lf;
      }
    }
  }
  return col+add*(1.-.6*clamp(col,0.,1.));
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
  {int c0=int(MA.x+.5);col=chMoths(p,col,chFam((c0>>12)&15),chFam(int(MA.y/16.)&15));col=chMotes(p,col,chFam((c0>>12)&15),chFam(int(MA.y/16.)&15));}
#if HD>=1
  // averaging fine wire, ink and enamel inside a pixel greys it a little: give the chroma back so the detail tiers stay as saturated as High
  {float lm=dot(col,vec3(.2126,.7152,.0722));col=max(lm+(col-lm)*(HD>=2?1.12:1.07),0.);float mx=max(col.r,max(col.g,col.b));col*=mx>1.?1./mx:1.;}
#endif
  float hr=.13*sin(uHue*TAU),hc=cos(hr),hs=sin(hr),h3=(1.-hc)/3.,hq=hs*.57735;
  fragColor=vec4(max(mat3(hc+h3,h3+hq,h3-hq,h3-hq,hc+h3,h3+hq,h3+hq,h3-hq,hc+h3)*col,0.),0.);
}
#endif
`;
