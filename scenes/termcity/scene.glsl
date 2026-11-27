/* T3RM (key termcity; it was T3RM C1TY). Claude, 24-26 Nov 2026, for Stoned Ape. A glitching city of terminals that
   folds and collapses in on itself with the music. Original work: no frames, footage, logo or text of any film.

   Design
   1. Idea: an endless city whose skyscrapers are built from thousands of tiny characters. Window towers carry a
      grid of panes, each a little block of text in an invented script; code towers scroll walls of code a line per
      beat; rain towers stream runes down; blocks of floors on many facades are terminals (lines of words running
      sideways, each line its own way) or text running up and down; rune spines run giant glyphs up the towers;
      ledges glow every eighth floor. Far below, the streets are rivers of small flowing characters, and tiny stick
      people walk them. A third of the towers now and then come apart floor by floor and drift upward, then build
      back.
   2. Scale: zoom 0.15 lifts the camera hundreds of metres over a city that runs to the horizon and curls up into
      the sky; zoom 2.5 moves it along its line of sight until single letters and the people read.
   3. Colour: letters in the syntax colours of one of five schemes over near-black tower bodies (ink between
      colours); each district leads with one colour; edges glow. No haze: distance darkens.
   4. Music: bass = the towers open outward like a flower and the fold breathes; kick = towers jump, letters punch
      brighter, the people dance, dissolving towers flash; snare = tiers slip sideways and letters scramble into
      runes; hats = tickers run and glyphs flip; mids = the street rivers and the terminals run, light chases up
      the rune spines; tension = the city curls in on itself; impact = COLLAPSE (towers drop and spring back, a new
      formation, new colours).
   5. Transformations: seven formations (canyon, roll, tube, spiral, fold-box, roll-tube, bloom) by curvature only,
      so every change is a smooth bend; the fold-over journey (helpers.js) rolls the street up and over the top.
   What frame() sends (see helpers.js):
     uP1 = (travel z, tube curvature, roll curvature, roll pivot distance)
     uP2 = (twist, flare, dissolve phase, terminal clock)
     uP3 = (kick, scramble, slip, collapse)
     uP4 = (scroll in lines, road flow, impact age, scheme code)
     uP5 = (dissolve seed, hat clock, walk clock, dancers' arms)
     uM1 = slip seed [0][0], lens [0][1], rise [0][2], impact strength [1][0]
     uM2 = the camera in the bent world: forward [0], up [1], position [2] */
const R_TERMCITY = `
const vec4 TCA0=vec4(0.,1033774.,509487.,34350.),TCB0=vec4(0.,17969.,15921.,14881.);
const vec4 TCA1=vec4(575023.,492607.,492607.,951854.),TCB1=vec4(15921.,31777.,1057.,31281.);
const vec4 TCA2=vec4(1033777.,135310.,270620.,103729.),TCB2=vec4(17969.,14468.,6440.,17701.);
const vec4 TCA3=vec4(33825.,710513.,708145.,575022.),TCB3=vec4(31777.,17969.,17977.,14897.);
const vec4 TCA4=vec4(509487.,575022.,509487.,459838.),TCB4=vec4(1057.,22837.,17701.,15888.);
const vec4 TCA5=vec4(135327.,575025.,575025.,706097.),TCB5=vec4(4228.,14897.,4433.,10933.);
const vec4 TCA6=vec4(141873.,141873.,139807.,714286.),TCB6=vec4(17962.,4228.,31778.,14899.);
const vec4 TCA7=vec4(135364.,279086.,475663.,305544.),TCB7=vec4(14468.,31812.,15888.,8479.);
const vec4 TCA8=vec4(539711.,492620.,139807.,476718.),TCB8=vec4(14896.,14897.,2114.,14897.);
const vec4 TCA9=vec4(1001006.,0.,6336.,1015808.),TCB9=vec4(6416.,6336.,198.,0.);
const vec4 TCA10=vec4(31744.,1020032.,1030816.,359754.),TCB10=vec4(31.,132.,686.,10591.);
const vec4 TCA11=vec4(139891.,718382.,532610.,0.),TCB11=vec4(26402.,30781.,2184.,31744.);
const vec4 TCA12=vec4(139792.,67720.,270466.,67662.),TCB12=vec4(1058.,8322.,2184.,14402.);
const vec4 TCA13=vec4(270606.,69784.,266371.,6336.),TCB13=vec4(14600.,24708.,3204.,2182.);
const vec4 TCA14=vec4(135300.,279086.,34952.,135300.),TCB14=vec4(4100.,4100.,8322.,4228.);
const vec4 TCA15=vec4(0.,70950.,17732.,690176.),TCB15=vec4(2182.,22837.,0.,8.);
const vec4 TWL0=vec4(5841882.,267019.,140817.,3445910.),TWH0=vec4(0.,20.,0.,0.);
const vec4 TWL1=vec4(1599003.,3196238.,385378.,344783.),TWH1=vec4(0.,0.,0.,0.);
const vec4 TWL2=vec4(5817939.,6313092.,4727637.,4793933.),TWH2=vec4(0.,1.,1.,0.);
const vec4 TWL3=vec4(3166283.,99286.,83610.,7152798.),TWH3=vec4(0.,0.,0.,0.);
const vec4 TWL4=vec4(2367832.,2417487.,3233105.,2928724.),TWH4=vec4(11.,0.,0.,0.);
const vec4 TWL5=vec4(1086422.,902683.,337545.,3462094.),TWH5=vec4(0.,0.,0.,0.);
const vec4 TWL6=vec4(1360665.,6296711.,3965125.,3757382.),TWH6=vec4(0.,0.,0.,0.);
const vec4 TWL7=vec4(71819.,1315984.,5301850.,61711.),TWH7=vec4(0.,12.,8.,0.);
const vec4 TWL8=vec4(4256716.,9537032.,3195222.,70989.),TWH8=vec4(0.,0.,15.,0.);
const vec4 TWL9=vec4(2433747.,372801.,1098694.,4800852.),TWH9=vec4(0.,0.,0.,1.);
const vec4 TWL10=vec4(149156.,3167697.,5317762.,4031054.),TWH10=vec4(0.,0.,0.,0.);
const vec4 TWL11=vec4(54037.,845395.,53775.,5058891.),TWH11=vec4(0.,0.,0.,5.);
const vec4 TWL12=vec4(191406.,3509.,228529.,3120.),TWH12=vec4(0.,0.,0.,0.);
const vec4 TWL13=vec4(2600.,2616.,2470.,3965.),TWH13=vec4(0.,0.,0.,0.);
const vec4 TWL14=vec4(3835.,4095.,3627.,3002.),TWH14=vec4(0.,0.,0.,0.);
const vec4 TWL15=vec4(216051.,2925.,2860.,4030.),TWH15=vec4(0.,0.,0.,0.);
const vec4 TWL16=vec4(4030806.,336465.,1107290.,2163471.),TWH16=vec4(18.,0.,1.,5.);
const vec4 TWL17=vec4(6395019.,4022356.,4792909.,4506579.),TWH17=vec4(0.,0.,705.,0.);
const vec4 TWL18=vec4(4735765.,3675673.,5574978.,3470468.),TWH18=vec4(1.,0.,1.,13.);
const vec4 TWL19=vec4(5300550.,6353671.,4810056.,3977929.),TWH19=vec4(9.,0.,1.,0.);
const vec4 TWL20=vec4(5841866.,3445515.,369996.,4530509.),TWH20=vec4(5.,17.,978.,0.);
const vec4 TWL21=vec4(2449486.,1384591.,3196496.,2180049.),TWH21=vec4(24.,14.,0.,0.);
const vec4 TWL22=vec4(361042.,2163027.,5592212.,3167765.),TWH22=vec4(0.,15.,14.,0.);
const vec4 TWL23=vec4(3743830.,2429271.,5293016.,337049.),TWH23=vec4(0.,0.,0.,0.);
const vec4 TWL24=vec4(2179418.,8918555.,1683868.,647326.),TWH24=vec4(0.,0.,0.,0.);
const vec4 TWL25=vec4(2930850.,9549457.,7136974.,7440086.),TWH25=vec4(0.,0.,0.,0.);
const vec4 TWL26=vec4(337818.,4794059.,9486692.,158118.),TWH26=vec4(0.,0.,0.,0.);
const vec4 TWL27=vec4(191400.,240186.,170537.,195307.),TWH27=vec4(0.,0.,0.,0.);
const vec4 TWL28=vec4(183084.,14380405.,228855.,262143.),TWH28=vec4(0.,0.,0.,0.);
const vec4 TWL29=vec4(191399.,162298.,3641.,159027.),TWH29=vec4(0.,0.,0.,0.);
const vec4 TWL30=vec4(3970561.,4793946.,5559119.,2465867.),TWH30=vec4(17.,15.,0.,17.);
const vec4 TWL31=vec4(3167382.,3495236.,6395345.,2962629.),TWH31=vec4(0.,0.,0.,0.);
vec3 gQ;          // flat-city coordinates of the last point the distance function saw
vec2 gLc,gId;     // its position inside its cell (slip removed) and the cell
vec3 gB;          // half size x, top, half size z of the tier it was nearest to
float gCell;      // 1 when that point was in a building cell, 0 street
float gPer;       // 1 when it was nearest to a person
float gDs;        // how far its tower has dissolved (0 whole)

// ---- font: 64 glyphs, 5x7 dots. Selection by masks (no indexed arrays: fast on Direct3D)
vec2 tcFont(float c){
  float k=floor(c*.25),j=c-4.*k;
  vec4 m=step(abs(vec4(0.,1.,2.,3.)-j),vec4(.5));
  vec2 r=vec2(dot(TCA0,m),dot(TCB0,m))*step(abs(k-0.),.5);
  r+=vec2(dot(TCA1,m),dot(TCB1,m))*step(abs(k-1.),.5);
  r+=vec2(dot(TCA2,m),dot(TCB2,m))*step(abs(k-2.),.5);
  r+=vec2(dot(TCA3,m),dot(TCB3,m))*step(abs(k-3.),.5);
  r+=vec2(dot(TCA4,m),dot(TCB4,m))*step(abs(k-4.),.5);
  r+=vec2(dot(TCA5,m),dot(TCB5,m))*step(abs(k-5.),.5);
  r+=vec2(dot(TCA6,m),dot(TCB6,m))*step(abs(k-6.),.5);
  r+=vec2(dot(TCA7,m),dot(TCB7,m))*step(abs(k-7.),.5);
  r+=vec2(dot(TCA8,m),dot(TCB8,m))*step(abs(k-8.),.5);
  r+=vec2(dot(TCA9,m),dot(TCB9,m))*step(abs(k-9.),.5);
  r+=vec2(dot(TCA10,m),dot(TCB10,m))*step(abs(k-10.),.5);
  r+=vec2(dot(TCA11,m),dot(TCB11,m))*step(abs(k-11.),.5);
  r+=vec2(dot(TCA12,m),dot(TCB12,m))*step(abs(k-12.),.5);
  r+=vec2(dot(TCA13,m),dot(TCB13,m))*step(abs(k-13.),.5);
  r+=vec2(dot(TCA14,m),dot(TCB14,m))*step(abs(k-14.),.5);
  r+=vec2(dot(TCA15,m),dot(TCB15,m))*step(abs(k-15.),.5);
  return r;
}
// rune s (>= 64): an invented glyph built from strokes; about three strokes each, always one stem
vec2 tcRune(float s){
  int n=int(h11(s*1.173+.31)*4095.)&int(h11(s*2.719+1.7)*4095.);
  n|=(1-min(n&7,1))*(1<<int(h11(s*.37+.9)*2.99));
  int a=0,b=0;
  a|=33825*((n>>0)&1);b|=1057*((n>>0)&1);
  a|=541200*((n>>1)&1);b|=16912*((n>>1)&1);
  a|=135300*((n>>2)&1);b|=4228*((n>>2)&1);
  a|=31*((n>>3)&1);
  a|=1015808*((n>>4)&1);
  b|=31744*((n>>5)&1);
  a|=133185*((n>>6)&1);b|=16648*((n>>6)&1);
  a|=139536*((n>>7)&1);b|=1090*((n>>7)&1);
  a|=14670*((n>>8)&1);
  b|=3105*((n>>9)&1);
  a|=768*((n>>10)&1);
  b|=320*((n>>11)&1);
  return vec2(float(a),float(b));
}
// one dot of a glyph: col 0..4, row 0..6 from the top
float tcBit(vec2 ab,float col,float row){
  float inb=step(0.,col)*step(col,4.)*step(0.,row)*step(row,6.);
  float a=row<4.?ab.x:ab.y,k=mod(row,4.)*5.+col;
  // integer bit test: exact on every GPU (float division by powers of two is not, on some)
  return float((int(a)>>int(clamp(k,0.,19.)))&1)*inb;
}
// word w (0..127) of the lexicon: its 8 character codes as two packed floats
vec2 tcWord(float w){
  float k=floor(w*.25),j=w-4.*k;
  vec4 m=step(abs(vec4(0.,1.,2.,3.)-j),vec4(.5));
  vec2 r=vec2(dot(TWL0,m),dot(TWH0,m))*step(abs(k-0.),.5);
  r+=vec2(dot(TWL1,m),dot(TWH1,m))*step(abs(k-1.),.5);
  r+=vec2(dot(TWL2,m),dot(TWH2,m))*step(abs(k-2.),.5);
  r+=vec2(dot(TWL3,m),dot(TWH3,m))*step(abs(k-3.),.5);
  r+=vec2(dot(TWL4,m),dot(TWH4,m))*step(abs(k-4.),.5);
  r+=vec2(dot(TWL5,m),dot(TWH5,m))*step(abs(k-5.),.5);
  r+=vec2(dot(TWL6,m),dot(TWH6,m))*step(abs(k-6.),.5);
  r+=vec2(dot(TWL7,m),dot(TWH7,m))*step(abs(k-7.),.5);
  r+=vec2(dot(TWL8,m),dot(TWH8,m))*step(abs(k-8.),.5);
  r+=vec2(dot(TWL9,m),dot(TWH9,m))*step(abs(k-9.),.5);
  r+=vec2(dot(TWL10,m),dot(TWH10,m))*step(abs(k-10.),.5);
  r+=vec2(dot(TWL11,m),dot(TWH11,m))*step(abs(k-11.),.5);
  r+=vec2(dot(TWL12,m),dot(TWH12,m))*step(abs(k-12.),.5);
  r+=vec2(dot(TWL13,m),dot(TWH13,m))*step(abs(k-13.),.5);
  r+=vec2(dot(TWL14,m),dot(TWH14,m))*step(abs(k-14.),.5);
  r+=vec2(dot(TWL15,m),dot(TWH15,m))*step(abs(k-15.),.5);
  r+=vec2(dot(TWL16,m),dot(TWH16,m))*step(abs(k-16.),.5);
  r+=vec2(dot(TWL17,m),dot(TWH17,m))*step(abs(k-17.),.5);
  r+=vec2(dot(TWL18,m),dot(TWH18,m))*step(abs(k-18.),.5);
  r+=vec2(dot(TWL19,m),dot(TWH19,m))*step(abs(k-19.),.5);
  r+=vec2(dot(TWL20,m),dot(TWH20,m))*step(abs(k-20.),.5);
  r+=vec2(dot(TWL21,m),dot(TWH21,m))*step(abs(k-21.),.5);
  r+=vec2(dot(TWL22,m),dot(TWH22,m))*step(abs(k-22.),.5);
  r+=vec2(dot(TWL23,m),dot(TWH23,m))*step(abs(k-23.),.5);
  r+=vec2(dot(TWL24,m),dot(TWH24,m))*step(abs(k-24.),.5);
  r+=vec2(dot(TWL25,m),dot(TWH25,m))*step(abs(k-25.),.5);
  r+=vec2(dot(TWL26,m),dot(TWH26,m))*step(abs(k-26.),.5);
  r+=vec2(dot(TWL27,m),dot(TWH27,m))*step(abs(k-27.),.5);
  r+=vec2(dot(TWL28,m),dot(TWH28,m))*step(abs(k-28.),.5);
  r+=vec2(dot(TWL29,m),dot(TWH29,m))*step(abs(k-29.),.5);
  r+=vec2(dot(TWL30,m),dot(TWH30,m))*step(abs(k-30.),.5);
  r+=vec2(dot(TWL31,m),dot(TWH31,m))*step(abs(k-31.),.5);
  return r;
}
// character i (0..) of four packed in one float
float tcUnpack(float f,float i){return float((int(f)>>(6*int(i)))&63);}
float tcBand(float i){
  vec4 a=step(abs(vec4(0.,1.,2.,3.)-i),vec4(.5)),b=step(abs(vec4(4.,5.,6.,7.)-i),vec4(.5));
  return dot(uB1,a)+dot(uB2,b);
}
// colour schemes: three roles each. Five schemes; 3 = a hot triad that drifts, 4 = the engine's live palette.
vec3 tcScheme(float s,float role,float h){
  vec3 c;
  if(s<.5)c=role<.5?vec3(.15,1.,.32):role<1.5?vec3(.12,.5,1.):vec3(1.,.18,.72);        // PHOSPHOR: green, blue, magenta
  else if(s<1.5)c=role<.5?vec3(1.,.5,.05):role<1.5?vec3(.1,.78,1.):vec3(1.,.12,.3);    // AMBER: amber, cyan, red
  else if(s<2.5)c=role<.5?vec3(.08,.75,1.):role<1.5?vec3(1.,.1,.6):vec3(1.,.85,.08);   // CYBER: cyan, magenta, yellow
  else if(s<3.5){c=.5+.5*cos(TAU*(uTime*.03+floor(fract(h*7.)*3.)*.3+role*.33+vec3(0.,.33,.67)));c*=c;c/=max(max(c.r,c.g),max(c.b,.05));}
  else c=pal(h*.6+role*.23);
  return c;
}
// ---- the folded city
// bend: physical point (camera at the origin, looking +z) -> flat city coordinates; returns the Lipschitz scale
float tcBend(vec3 P,out vec3 q){
  float sc=1.;
  // tube: the city wraps round the avenue (axis along z at height 1/kT), with a twist along the way
  float kT=max(uP1.y,1e-4),rT=1./kT;
  vec2 d=vec2(P.x,P.y-rT);
  float r=max(length(d),1e-3);
  float ph=atan(d.x,-d.y)+uP2.x*(P.z-uM2[2][2]);   // the twist is counted from the camera
  q.x=ph*rT;q.y=rT-r;q.z=P.z;
  sc=min(sc,max(r*kT,.12));
  // roll: ahead of the pivot the ground rises round a cylinder (axis along x at height 1/kR) and runs back overhead
  float kR=max(uP1.z,1e-4),rR=1./kR,zR=uP1.w;
  float dz=q.z-zR,dy=q.y-rR;
  if(dz>0.){
    float rr=max(length(vec2(dz,dy)),1e-3),a=atan(dz,-dy);
    q.z=zR+a*rR;q.y=rR-rr;sc=min(sc,max(rr*kR,.12));
  }else if(dy>0.){
    q.z=zR+PI*rR-dz;q.y=rR-dy;
  }
  return sc;
}
const vec2 TCPER=vec2(24.,16.);
float tcHeight(vec2 id){
  float h=h21(id*.731+3.7),h2=h21(id+9.1);
  float near=step(abs(id.x+.5),2.);                   // the camera's own avenue is lined with the giants
  float hgt=16.+150.*h*h*h+30.*h2+90.*near*h2*h2+170.*step(.93,h)*h2;
  hgt*=1.+.22*tcBand(mod(id.y,8.))*near;              // avenue towers breathe with their own frequency band
  hgt*=1.+.08*uP3.x*fract(h*13.);                     // kick: the towers jump
  hgt*=1.-.5*uP3.w*step(.5,fract(h*7.3));             // collapse: half of them drop and spring back
  return min(hgt,.78*min(1./max(uP1.z,1e-4),1./max(uP1.y,1e-4)));
}
float tcStreet(vec2 id){return max(max(step(mod(id.x,4.),.5),step(abs(id.x+1.),.5)),step(mod(id.y,5.),.5));}   // the camera's avenue is two cells wide
float tcBox(vec3 p,vec3 b){vec3 w=abs(p)-b;return length(max(w,0.))+min(max(w.x,max(w.y,w.z)),0.);}
float tcCap(vec3 p,vec3 a,vec3 b,float r){vec3 pa=p-a,ba=b-a;float k=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length(pa-ba*k)-r;}
float tcDE(vec3 P){
  vec3 q;
  float sc=tcBend(P,q);
  // flare: the towers open outward with height (the bass breathes it)
  // (it saturates at 2.5x, so far towers are never stretched into slivers)
  float yy=max(q.y,0.),fl=uP2.y,f=fl*yy*yy,g=1.+f/(1.+f/1.5);
  float dg=2.*fl*yy/((1.+f/1.5)*(1.+f/1.5));
  sc/=1.+abs(q.x)*dg/(g*g);
  q.x/=g;
  q.z+=uP1.x;                          // physical x = 0 is the middle of the two-cell avenue
  gQ=q;
  vec2 id=floor(q.xz/TCPER),lc=q.xz-(id+.5)*TCPER;
  id.y=mod(id.y,400.);
  gId=id;
  float st=tcStreet(id),h=tcHeight(id);
  float th=h21(id+1.3),ins=1.4+2.*th*th;
  vec2 hb=TCPER*.5-ins;
  // three tiers (base, setback, crown); on a snare each slips sideways on its own
  float tall=smoothstep(40.,80.,h);
  float y1=mix(h,h*mix(.35,.6,h21(id+5.)),tall),y2=mix(h,h*mix(.62,.85,h21(id+6.)),tall);
  vec2 hb2=hb*mix(1.,.8,tall),hb3=hb*mix(1.,.6,tall);
  float ss=uM1[0][0],sl=uP3.z*2.4;
  vec2 o1=(vec2(h21(id+ss),h21(id*1.3+ss))-.5)*sl,o2=(vec2(h21(id+ss+3.),h21(id*1.7+ss))-.5)*sl,o3=(vec2(h21(id+ss+5.),h21(id*2.1+ss))-.5)*sl;
  float d1=tcBox(vec3(lc.x-o1.x,q.y-y1*.5,lc.y-o1.y),vec3(hb.x,y1*.5,hb.y));
  float d2=tcBox(vec3(lc.x-o2.x,q.y-y2*.5,lc.y-o2.y),vec3(hb2.x,y2*.5,hb2.y));
  float d3=tcBox(vec3(lc.x-o3.x,q.y-h*.5,lc.y-o3.y),vec3(hb3.x,h*.5,hb3.y));
  // an antenna on the tallest
  float hs=step(110.,h)*h*.16;
  float d4=tcBox(vec3(lc.x-o3.x,q.y-h-hs*.5,lc.y-o3.y),vec3(.45,hs*.5+.01,.45))+1e3*step(hs,.5);
  // towers that show and dissolve upward: from the top down they come apart floor by floor, each floor drifting up,
  // shrinking and scattering (inside its own lot), then they build back. A third of the towers, each on its own delay.
  float dsel=step(h21(id*3.71+uP5.x),.36)*(1.-st);
  float du=clamp(uP2.z*1.6-.6*h21(id*5.3+uP5.x),0.,1.)*dsel;
  float d5=1e3;vec3 b5=vec3(0.);vec2 o5=vec2(0.);
  gDs=du;
  if(du>0.){
    float yF=h*(1.-du);
    d1=max(d1,q.y-yF);d2=max(d2,q.y-yF);d3=max(d3,q.y-yF);d4=1e3;
    float mxH=min(700.,.92*min(1./max(uP1.z,1e-4),1./max(uP1.y,1e-4)));
    float P=min(3.6+9.*du,max((mxH-yF)/7.,3.));
    float ys=q.y-yF,k=clamp(floor(ys/P),0.,6.),ly=ys-(k+.5)*P;
    float sk=(1.-(k+1.)/8.)*(1.-.35*du);
    o5=(vec2(h21(id+k*7.1),h21(id*1.7+k*3.3))-.5)*2.*hb*(1.-sk)*.9;
    float own=tcBox(vec3(lc.x-o5.x,ly,lc.y-o5.y),vec3(hb*sk,1.3).xzy)+1e3*step(h*du/3.6+.5,k);
    float inR=step(0.,ys)*step(ys,7.*P);
    d5=mix(max(-ys,ys-7.*P),min(own,P-1.3-abs(ly)),inR);
    b5=vec3(hb.x*sk,yF+(k+.5)*P+1.3,hb.y*sk);
  }
  float m=step(d2,d1);vec3 bb=mix(vec3(hb.x,y1,hb.y),vec3(hb2.x,y2,hb2.y),m);vec2 oo=mix(o1,o2,m);float dm=min(d1,d2);
  m=step(d3,dm);bb=mix(bb,vec3(hb3.x,h,hb3.y),m);oo=mix(oo,o3,m);dm=min(dm,d3);
  m=step(d4,dm);bb=mix(bb,vec3(.45,h+hs,.45),m);dm=min(dm,d4);
  m=step(d5,dm);bb=mix(bb,b5,m);oo=mix(oo,o5,m);dm=min(dm,d5);
  gB=bb;gLc=lc-oo;
  float bx=mix(dm,1e3,st);
  gCell=1.-st;
  // lower bounds of the distance to any building: this cell's walls (neighbours stand at least 1.4 m inside
  // theirs, less a slip), the open length of an avenue or cross street, the height above the tallest tower
  float bound=min(TCPER.x*.5-abs(lc.x),TCPER.y*.5-abs(lc.y))+1.4-.6*sl;
  float av=max(step(mod(id.x,4.),.5),step(abs(id.x+1.),.5))*(TCPER.x*.5+1.4-abs(lc.x)),cs=step(mod(id.y,5.),.5)*(TCPER.y*.5+1.4-abs(lc.y));
  float maxH=min(700.,.92*min(1./max(uP1.z,1e-4),1./max(uP1.y,1e-4)))+6.;
  float dd=max(max(min(bx,bound),max(av,cs)),q.y-maxH);
  dd=min(dd,q.y);
  // the people: stick figures 3.6 m tall (tiny beside the towers, big enough to read as figures), here and there on
  // the streets walking or dancing on the spot, and now and then one on a rooftop. One figure per slot; the slot's
  // bound keeps the march honest, and above head height the figure is only a floor to step down to.
  gPer=0.;
  float pd=1e3,pOn=0.,pw=0.,pph=0.;vec3 pp=vec3(0.);
  float roofP=(1.-st)*step(h21(id*1.91+.7),.3)*step(du,0.);
  if(st>.5){
    pd=q.y-3.9;
    if(q.y<4.3){
      float cx=floor(q.x/6.);
      float wsp=floor(h11(cx*1.73+.3)*6.99)-3.;   // walkers' speed (m/s) along the street; 0 = dancers
      float zz=q.z-wsp*uP5.z,sy=floor(zz/8.);
      vec2 sid=vec2(cx,mod(sy,800.));
      vec2 sl2=vec2(q.x-(cx+.5)*6.,zz-(sy+.5)*8.);
      pd=min(3.-abs(sl2.x),4.-abs(sl2.y))+2.;
      pOn=step(h21(sid*.913+vec2(3.1,uSeed.w*7.)),.045);
      pp=vec3(sl2.x,q.y,sl2.y);pw=wsp;pph=zz*1.6+h21(sid)*6.28;
    }
  }else if(roofP>.5&&q.y>h-1.){
    pd=q.y-h-3.9;
    if(q.y<h+4.3){
      vec2 rp=lc-o3-hb3*vec2(.45,-.35)*sign(h21(id+8.)-.5);
      pd=1e3;                                         // one figure per roof: the cell's own bound covers the rest
      pOn=1.;pp=vec3(rp.x,q.y-h,rp.y);pw=0.;pph=h21(id)*6.28;
    }
  }
  if(pOn>.5){
    float walk=step(.5,abs(pw)),sn=sin(pph),dn=uP5.w*(1.-walk);
    // head: a ring facing the street (an "o"), spine, two legs with a readable gait, two arms (up on the kick)
    float pe=length(vec2(length(pp.xy-vec2(0.,3.3))-.28,pp.z))-.075;
    pe=min(pe,tcCap(pp,vec3(0.,1.85,0.),vec3(0.,2.95,0.),.085));
    pe=min(pe,tcCap(pp,vec3(0.,1.85,0.),vec3(-.32-.22*sn*walk,.45*max(sn,0.)*walk,.35*sn*walk),.08));
    pe=min(pe,tcCap(pp,vec3(0.,1.85,0.),vec3(.32-.22*sn*walk,.45*max(-sn,0.)*walk,-.35*sn*walk),.08));
    vec3 hl=mix(vec3(-.6,1.75+.35*sn*walk,0.),vec3(-.85,3.75,0.),dn),hr=mix(vec3(.6,1.75-.35*sn*walk,0.),vec3(.85,3.75,0.),dn);
    pe=min(pe,tcCap(pp,vec3(0.,2.75,0.),hl,.075));
    pe=min(pe,tcCap(pp,vec3(0.,2.75,0.),hr,.075));
    gPer=step(pe,dd);
    pd=min(pd,pe);
  }
  dd=min(dd,pd);
  // the seam of the roll (mid-air plane behind the pivot) is crossed in modest steps
  float rR=1./max(uP1.z,1e-4);
  dd=min(dd,abs(P.y-rR)+.15*rR);
  return dd*sc*.8;
}
// box-filtered coverage of the bands [0,w) repeating every P under a filter of width a: exact at any distance
float tcStripeI(float x,float P,float w){float k=floor(x/P);return k*w+clamp(x-k*P,0.,w);}
float tcStripe(float x,float P,float w,float a){a=max(a,1e-4);return (tcStripeI(x+.5*a,P,w)-tcStripeI(x-.5*a,P,w))/a;}
// ---- the glyph renderer. ONE call site: (lp: position in the character cell in dots, x 0..6, y 0..9 up;
// code: 0 blank, 1..63 font, 64+ rune; aw: anti-alias width in dots; split: red/blue offset in dots)
// ---- marks: where letters are too small to draw, writing steps down through coarser marks, each a lit bar with
// black around it: words as bars, runs of words, blocks of runs, big blocks. A level shows while its cells are at
// least about five pixels, then hands over to the next. ONE call site. p: position in metres (x along the line of
// text, y across lines), f: its pixel footprint, c: the first cell (a word slot by a line), m: growth per level,
// fc: the hat clock (marks flip with it). Returns (coverage, the visible mark's hash, how far it has stepped down).
vec3 tcMarks(vec2 p,vec2 f,vec2 c,vec2 m,float sd,float fc){
  // the level: how many times the cell must grow before it is at least about seven pixels (0 words .. 3 big blocks);
  // only that level and the next are drawn, blended
  vec2 lg=log2(max(f/(c*.14),vec2(1e-3)))/log2(m);
  float L=clamp(max(lg.x,lg.y),0.,3.999),k=floor(L),w=smoothstep(0.,.63,fract(L));
  vec2 ca=c*pow(m,vec2(k)),cb=ca*m;
  vec2 ia=floor(p/ca),ib=floor(p/cb);
  float ha=h21(ia+sd+k*4.3),hb=h21(ib+sd+k*4.3+4.3),ka=h21(ia*1.3+sd+k*1.7),kb=h21(ib*1.3+sd+k*1.7+1.7);
  // hats flip a share of the marks on and off, each at its own step of the hat clock (fewer at the coarser levels)
  float fa=step(.55+.07*k,ka),fb=step(.62+.07*k,kb);
  float oa=step(.3+.03*k,fract(ha+floor(fc*1.5+ka*5.)*.37*fa)),ob=step(.33+.03*k,fract(hb+floor(fc*1.5+kb*5.)*.37*fb));
  float ga=.68+.04*k,gb=ga+.04;
  float va=oa*tcStripe(p.x,ca.x,ca.x*ga,f.x)*tcStripe(p.y,ca.y,ca.y*(ga+.08),f.y)*(.5+.4*ka);
  float vb=ob*tcStripe(p.x,cb.x,cb.x*gb,f.x)*tcStripe(p.y,cb.y,cb.y*(gb+.08),f.y)*(.5+.4*kb);
  // past the biggest blocks: they too are under a few pixels, and fade to a dark mean
  vb=mix(vb,.1,step(3.,k)*smoothstep(.35,1.,max(f.x/cb.x,f.y/cb.y)));
  return mix(vec3(va,ha,k),vec3(vb,hb,k+1.),w);
}
vec3 tcGlyph(vec2 lp,float code,vec2 aw,float split){
  vec2 ab=tcFont(min(code,63.));
  if(code>63.5)ab=tcRune(code);
  float row=6.-floor(lp.y-1.);
  vec2 f=fract(lp)-.5;
  vec2 a2=max(aw,vec2(.03));
  // big letters are LED dots; as a dot nears a pixel the dots join into solid strokes (a pixel font), so a letter
  // stays a readable shape down to about 6 pixels tall (one and a half dots per pixel)
  float hs=mix(.42,.5,smoothstep(.3,.8,max(a2.x,a2.y)));
  float dx=clamp((hs-abs(f.x))/a2.x+.5,0.,1.),dy=clamp((hs-abs(f.y))/a2.y+.5,0.,1.);
  float cg=floor(lp.x),cr=floor(lp.x-split),cb=floor(lp.x+split);
  vec3 cov=vec3(tcBit(ab,cr,row),tcBit(ab,cg,row),tcBit(ab,cb,row))*dx*dy;
  // letters thinner than a pixel across: each row of dots becomes a streak with the font's average ink for a row
  // (never that one letter's own bits: across a pixel that is several letters, so it would alias into speckle)
  float ra=.42*step(.5,code)*step(1.,lp.y)*step(lp.y,8.);
  cov=mix(cov,vec3(ra*dy),smoothstep(1.5,2.2,a2.x));
  // and lines thinner than a pixel: the average ink of the letter
  float avg=step(.5,code)*.24;
  return mix(cov,vec3(avg),smoothstep(1.5,2.2,a2.y));
}
void realm(){
  vec2 sp=scr();
  float z=uZoom,px=1./uRes.y;
  float scc=uP4.w,sm2=floor(scc),schT=fract(scc)/.999,schA=floor(sm2*.125),schB=sm2-8.*schA;
  // ---- camera. helpers.js builds it (termcityCamera): in the flat city it stays inside the avenue corridor, then it
  // is carried through the bend. Here: forward, up, position, lens.
  vec3 fw=vec3(uM2[0][0],uM2[0][1],uM2[0][2]),up=vec3(uM2[1][0],uM2[1][1],uM2[1][2]),ro=vec3(uM2[2][0],uM2[2][1],uM2[2][2]);
  vec3 rt=normalize(cross(up,fw));
  float focal=max(uM1[0][1],.1),fr=clamp((1.-z)/.85,0.,1.);
  vec3 rd=normalize(sp.x*rt+sp.y*up+focal*fw);
  // ---- march
  float t=.05,tmax=3200.,dl=1.,eh=.002;
  float maxI=110.+20.*log2(max(uDetail,1.));
#if HD>=1
  maxI+=50.;
#endif
  for(int i=0;i<220;i++){
    if(float(i)>=maxI)break;
    float d=tcDE(ro+rd*t);
    eh=(.0011*t+.002)*(1.+3.*float(i)/maxI);       // a ray that grazes a roof is let off as its steps run out
    dl=d/eh;
    if(dl<1.)break;
    t+=d;
    if(t>tmax)break;
  }
  float hit=step(t,tmax);      // a ray that ran out of steps shows what it reached (far city), never a hole
  float conv=1.-smoothstep(1.,2.5,dl);   // ... but only as that tower's average colour: its surface data is not a surface
  vec3 q=gQ;vec2 lc=gLc,id=gId;vec3 bb=gB;
  // ---- what surface
  float onB=gCell*hit*(1.-gPer)*step(.05,q.y);
  float fx=bb.x-abs(lc.x),fz=bb.z-abs(lc.y),fy=bb.y-q.y;
  float isRoof=onB*step(fy,min(fx,fz)),isX=onB*(1.-isRoof)*step(fx,fz),isZ=onB*(1.-isRoof)*(1.-step(fx,fz));
  float isP=hit*gPer,isG=hit*(1.-onB)*(1.-isP),isF=isX+isZ;
  vec3 nF=vec3(sign(lc.x)*isX,isRoof+isG,sign(lc.y)*isZ);
  float cosI=max(abs(dot(rd,nF)),.1);
  // face coordinates (metres), a seed per face and per tower
  vec2 uv=isX>.5?vec2(lc.x>0.?lc.y+bb.z:bb.z-lc.y,q.y):vec2(lc.y<0.?lc.x+bb.x:bb.x-lc.x,q.y);
  float faceW=2.*(isX>.5?bb.z:bb.x);
  float fseed=h21(id+vec2(nF.x*3.1,nF.z*5.7)+11.),tsd=h21(id*1.37+2.);
  // colour districts: each block of the city (between avenues, ten towers long) leads with one colour of the scheme
  float rot=floor(h21(floor(id/vec2(4.,10.))+3.3)*2.99);
  // each tower its own type. 0 code tower (mid-size code scrolling up a line per beat), 1 panes of tiny text with
  // ticker bands, 2 panes and a rune spine of giant glyphs, 3 rain tower (columns of runes streaming down)
  // (code 30%, panes 25%, spine 20%, rain 25%: most towers carry text big enough to read)
  float sh9=h11(tsd*9.1),sty=step(.3,sh9)+step(.55,sh9)+step(.75,sh9);
  float FH=mix(3.3,4.6,h11(tsd*3.3)),BW=mix(1.9,3.8,h11(tsd*5.7));
  float tA=mix(.2,.32,h11(tsd*7.1)),tM=mix(.6,1.05,h11(tsd*4.3));
  if(isRoof>.5){uv=vec2(lc.x+bb.x,lc.y+bb.z);sty=1.;FH=3.;BW=3.;tA=.5;}
  float fl=floor(uv.y/FH);
  // each facade is stacked from blocks of floors, and the code, pane and rain towers give some blocks over to
  // terminals (lines of words running sideways, each line its own way and pace) and to text running up and down
  float zi=floor(uv.y/(FH*floor(mix(5.,12.,h11(tsd*2.9))))),zh=h21(vec2(zi,fseed*41.+3.));
  float zo=isF*(1.-step(1.5,sty)*step(sty,2.5));
  sty=mix(sty,5.,zo*step(zh,.3));
  sty=mix(sty,6.,zo*step(.3,zh)*step(zh,.46));
  float isT=step(4.5,sty)*step(sty,5.5)*isF,isV=step(5.5,sty)*isF,isTV=isT+isV;
  // a ticker band one floor tall every sixth floor of the pane towers (signage you can read from far off)
  float band=step(.5,sty)*step(sty,2.5)*isF*step(abs(mod(fl+floor(tsd*7.),6.)-3.),.5);
  float isW=step(.5,sty)*step(sty,2.5)*onB*(1.-band);
  float isC=step(sty,.5)*isF,isR=step(2.5,sty)*step(sty,3.5)*isF;
  float tx=mix(tA,tM,isC+isR);
  tx=mix(tx,FH,band);
  tx=mix(tx,mix(.42,.8,h11(tsd*6.1+zi*.37)),isTV);
  float laneBand=0.,side2=isG*gCell;
  if(isG>.5){
    // the streets: lanes of flowing characters, each lane one band of the spectrum; avenues run along z, cross
    // streets along x
    vec2 g2=max(step(mod(id.x,4.),.5),step(abs(id.x+1.),.5))>.5?q.xz:q.zx;
    // (lanes of letters 0.8 m tall, each lane its own speed and way)
    // (lanes run in groups of three: a group shares its way, its pace and its band of the spectrum, so far off the
    // road still steps down into blocks of writing that move together)
    float lane=floor(g2.x/.8),lg=floor(lane/3.);
    laneBand=mod(lg,8.);
    tx=.8;sty=4.;fseed=h11(lane*.37+17.);
    uv=vec2(g2.y*(h11(lg*3.1)<.5?1.:-1.)-uP4.y*(.3+1.1*h11(lg)),g2.x);
  }
  if(hit<.5){uv=vec2(atan(rd.x,rd.z),rd.y)*60.;tx=.5;sty=4.;fseed=.37;cosI=1.;}
  vec2 aw=max(fwidth(uv),vec2(1e-4));
  // ---- architecture: dark slabs between floors, panes between mullions, a lit ledge every eighth floor
  float slab=tcStripe(uv.y,FH,.6,aw.y)*isW;
  float belt=tcStripe(uv.y-.5,FH*8.,.1,aw.y)*isF*(1.-band);
  float mull=tcStripe(uv.x,BW,.18,aw.x)*isW;
  float bay=floor(uv.x/BW);
  float wh0=h21(vec2(bay,fl)+fseed*31.);
  float wh=h21(vec2(bay,fl)+fseed*31.+floor(uP4.x/16.+wh0));   // each pane changes once every 16 beats, at its own time
  float farW=smoothstep(.25,.7,max(aw.x/BW,aw.y/FH));
  float dark=step(wh,.1)*isW*(1.-farW),hot=step(.975,wh)*isW*(1.-farW);
  // hats: a scattering of panes flashes on each hat (light may snap; nothing moves)
  float hfl=step(.9,h21(vec2(bay,fl)+fseed*7.+floor(uP5.y*6.)))*uHat*(1.-dark)*isW*(1.-farW);
  // ---- lines and characters (text running up or down the wall reads along the wall's height)
  float cw=tx*6./9.;
  vec2 tuv=mix(uv,vec2(uv.y,-uv.x),isV),awT=mix(aw,aw.yx,isV);
  vec2 cuv=tuv/vec2(cw,tx);
  float ci0=floor(cuv.x);
  // code towers scroll up a line per beat; rain columns stream down, each at its own pace, a step per beat
  float lineV=cuv.y+uP4.x*(isC-isR*(1.+2.*h11(ci0*.37+fseed)));
  float li=floor(lineV);
  float lh=h21(vec2(li,fseed*97.)),lh2=h21(vec2(li*1.3,fseed*31.+2.));
  // tickers (the bands, and some lines of tiny text) run sideways on the hats
  float tk=max(band,step(.86,lh2)*isW);
  cuv.x+=tk*uP5.y*(2.+3.*h11(li*.7))*(h11(li*3.3)<.5?-1.:1.);
  // terminal lines (and the columns that run up or down) scroll on their own clock, mids and kicks drive it
  cuv.x+=isTV*uP2.w*(1.+3.*h11(li*2.3+fseed))*sign(h11(li*1.7+fseed*3.)-.5);
  // snare: whole lines of text slip sideways by a few characters
  cuv.x+=floor((h21(vec2(li,uM1[0][0]))-.5)*9.)*step(.3,uP3.z)*step(.45,h21(vec2(li*.3,uM1[0][0]+1.)))*(1.-isG);
  float ci=floor(cuv.x);
  vec2 lp=vec2(fract(cuv.x)*6.,fract(lineV)*9.);
  float blank=step(lh,.07)*(1.-isG)*(1.-isR)*(1.-band);
  float indent=floor(lh2*4.)*2.*isC,nw=mix(999.,2.+floor(h11(lh*9.)*6.),isC);
  float cc=ci-indent,slot=floor(cc/9.),pos=cc-slot*9.;
  float wseed=h21(vec2(slot+li*13.,fseed*53.));
  float wk=h11(wseed*13.1);
  float okL=mix(1.,step(0.,cc),isC)*step(slot,nw-1.);
  // hats flip glyphs: four in ten characters take a new shape whenever the hat clock passes their own mark
  float hf=floor(uP5.y*2.+h21(vec2(ci,li)+fseed)*7.)*step(.6,h21(vec2(ci*.7,li*1.3)+fseed));
  // the impact wave: a front of flipping, flaring glyphs runs out through the city from the camera
  float iw=exp(-pow((t-uP4.z*420.)/35.,2.))*step(uP4.z,5.)*uM1[1][0]*hit;
  // most words are written in the tower's own invented script (40 runes), some are scrambles of letters and
  // symbols, a few come from the lexicon (nonsense syllables, hex, punctuation)
  vec2 wf=tcWord(floor(wseed*128.));
  float lexc=tcUnpack(pos<3.5?wf.x:wf.y,mod(pos,4.))*step(pos,7.5);
  float rnd=1.+floor(h21(vec2(ci,li)+fseed*5.+hf)*62.99);
  float run=64.+floor(h21(vec2(ci*1.31,li*.77)+fseed*3.+hf)*40.)+floor(tsd*500.)*40.;
  // (terminals: half lexicon words, the rest runes and scrambles)
  float wkL=mix(step(.9,wk),step(wk,.5),isTV);
  float code=mix(wk<.6?run:rnd,lexc,wkL);
  code=mix(code,mix(run,rnd,step(.8,wk)),isTV*(1.-wkL));
  code*=okL*mix(step(pos,2.5+floor(h11(wseed*7.)*5.99)),1.,wkL)*(1.-blank);
  // rain: every column carries streams of runes with gaps between them, brightest at the leading glyph
  float rph=fract((li+h11(ci*1.3+fseed)*40.)/(8.+floor(h11(ci*.71+fseed)*10.)));
  // (columns thinner than a pixel show their average, never a streak per column)
  float lodR=smoothstep(.3,1.,awT.x/cw);
  code=mix(code,run,isR);
  float rHead=mix(1.,mix(step(.35,rph)*(.25+1.5*(1.-smoothstep(.35,1.,rph))),.6,lodR),isR);
  // snare scrambles letters into runes; the impact wave flips everything it passes
  float sh=h21(vec2(ci,li)+floor(uTime*24.)*.37+fseed);
  code=mix(code,64.+floor(sh*3000.),step(sh,uP3.y*.7+step(.3,iw))*step(.5,code));
  float spark=step(1.-uHat*.08-uO2.w*.04,h21(vec2(ci*1.1,li)+floor(uP5.y*7.)))*step(.5,code);
  // ---- colour: each word its own syntax colour, led by the district's colour
  float wh2=h21(vec2(slot,li)+fseed*7.);
  float role=mod((wh2<.62?0.:wh2<.88?1.:2.)+rot,3.);
  vec3 tcol=mix(tcScheme(schA,role,wh2+tsd),tcScheme(schB,role,wh2+tsd),schT);
  vec3 tint=mix(tcScheme(schA,rot,tsd),tcScheme(schB,rot,tsd),schT);
  vec3 acc=mix(tcScheme(schA,mod(rot+2.,3.),.3+tsd),tcScheme(schB,mod(rot+2.,3.),.3+tsd),schT);
  // words smaller than a couple of pixels take the district's average colour (no rainbow speckle far away)
  vec3 tavg=mix(tint,acc,.3);
  float lodW=smoothstep(.25,.9,max(awT.x/(5.*cw),awT.y/tx));
  tcol=mix(tcol,tavg,lodW);
  // ---- the rune spine: giant glyphs, six to twelve storeys each, stacked up the middle of a facade; every lit dot
  // of a glyph is made of tiny letters
  // Most roofs carry a line of the same giant glyphs, readable from the vista and down the shaft.
  float rW=2.*bb.x,roofS=isRoof*step(h21(id*2.3+.4),.65);
  float D=mix(min(mix(2.2,4.,h11(fseed*9.1)),faceW/6.),min(rW/6.5,9.),isRoof);
  vec2 su=vec2(uv.x-mix(faceW,rW,isRoof)*.5+2.5*D,uv.y-mix(20.,D,isRoof))/D;
  float sgi=floor(su.y/9.);
  float sIn=(step(1.5,sty)*step(sty,2.5)*isF+roofS)*step(0.,su.x)*step(su.x,5.)*step(0.,su.y)*step(uv.y,mix(bb.y-10.,2.*bb.z-D,isRoof));
  vec2 sab=tcRune(64.+floor(h11(sgi*.37+fseed*13.+floor(uP5.y*.25+h11(sgi)))*40.)+floor(tsd*500.)*40.);
  float sbit=tcBit(sab,floor(su.x),6.-floor(su.y-sgi*9.-1.))*sIn;
  vec2 sf=abs(fract(su)-.5);
  float sfar=smoothstep(.5,1.5,max(aw.x,aw.y)/D);
  float sdot=mix(sbit*clamp((.44-max(sf.x,sf.y))*D/max(aw.x,aw.y)+.5,0.,1.),.3*sIn,sfar);
  float sgl=.8+1.3*smoothstep(.75,1.,fract(sgi*.21-uP4.y*.015));   // mids run a chase of light up the spine
  // ---- edges: tower corners and the tops of the tiers; the band is at least as wide as the hit point is uncertain
  float edU=isX*fz+isZ*fx+isRoof*fx,edV=isF*abs(fy)+isRoof*fz;
  vec2 ew=max(aw*.9,vec2(eh*1.6));
  float ed=min(edU/ew.x,edV/ew.y)+(1.-onB)*1e3;
  // (far off, an outline a pixel or two wide on every one of thousands of towers is only speckle: it fades out first)
  float edge=onB*clamp(1.-ed,0.,1.)*exp(-t*.0018)*smoothstep(7.,20.,min(mix(faceW,2.*bb.x,isRoof)/ew.x,mix(bb.y,2.*bb.z,isRoof)/ew.y));
  // ---- one glyph call
  vec2 awd=awT/vec2(cw,tx)*vec2(6.,9.);
  vec3 cov=tcGlyph(lp,code,awd,uP3.y*.9);
  // words under a pixel or two across, lines under a pixel tall: an even glow of text (word by word they alias into
  // speckle); letters of two to four pixels keep their words, softened so they do not read as hard dashes
  // where the writing is too small to draw, the marks take over, black between them. On the road (letters under
  // about four pixels): words as bars, runs of words, blocks, big blocks. On a facade (only once whole words are
  // under a couple of pixels): lit and dark panes, then blocks of panes and of floors, on the facade's own grid.
  float gL=mix(max(smoothstep(.8,1.4,awT.y/tx),smoothstep(.45,.9,awT.x/(9.*cw))),max(smoothstep(.5,1.,awT.y/tx),smoothstep(.18,.3,awT.x/cw)),isG);
  // (the snare slides whole rows of marks sideways and flips a share of them, as it slips and scrambles the letters)
  vec2 mc=mix(vec2(BW,FH),vec2(9.*cw,tx),isG);
  float mrow=floor(uv.y/mc.y);
  vec2 mpos=uv+vec2(floor((h21(vec2(mrow,uM1[0][0]))-.5)*5.)*mc.x*step(.3,uP3.z)*step(.4,h21(vec2(mrow*.7,uM1[0][0]+2.))),0.);
  vec3 mk=tcMarks(mpos,aw,mc,mix(vec2(3.,2.),vec2(3.),isG),fseed*17.+tsd*5.,uP5.y+2.*uP3.y);
  cov=mix(cov,vec3(mk.x*mix(mix(.45,.8,smoothstep(150.,450.,t)),1.,isG)),gL);
  // far marks take the colours of their district, one or the other per mark
  tcol=mix(tcol,mix(mix(tavg,tint,isG),acc,step(.66,mk.y)),gL*mix(1.,step(.5,mk.z),isG));
  // ---- light: bright neon letters over black
  // (a dissolving tower burns brighter, and flashes on the kick)
  float dsv=gDs*onB;
  float br=(2.1+.7*uKick+.5*uP3.w+2.5*iw)*(.75+.25*cosI)*(1.+dsv*(.9+1.2*uKick))*(1.+.35*uM1[0][2]);   // (the fold-over lights the city up)
  vec3 txt=(tcol*cov*rHead*(1.+1.6*hfl)+tint*(.07+.12*hfl)*isW)*br*mix(1.,.06,dark)*mix(1.,.9,farW*isW);
  txt=mix(txt,acc*(.32-.3*cov.g)*br,hot);                      // a lit pane: dark letters on colour
  txt*=(1.-slab)*(1.-mull);
  txt=mix(txt,acc*(.12+1.7*min(cov.g,.6))*br*sgl,sdot);        // the rune spine over everything
  txt+=spark*tcol*2.*cov.g*(1.-slab)*(1.-smoothstep(.5,1.2,max(awd.y/9.,awd.x/6.)));
  vec3 col=tint*(.012+.02*slab)*hit+txt;
  // hats: half the lit ledges flash on each hat, a fresh half each time (they read from any distance)
  float bsel=step(.5,h21(vec2(floor((uv.y-.5)/(FH*8.)),floor(uP5.y*6.))+fseed*3.));
  col+=tint*belt*(1.4+.7*uKick+4.5*uHat*bsel);
  col+=tint*edge*(.7+.8*uBass);
  // streets: lane brightness is that lane's band of the spectrum; sidewalks are dark tiles
  if(isG>.5){
    float tiles=max(tcStripe(q.x,2.,.06,aw.x),tcStripe(q.z,2.,.06,aw.y));
    col=mix((txt+tcol*.05*br*(1.-gL))*(.3+1.5*tcBand(laneBand)),tint*(.01+.06*tiles),side2);
  }
  // the people: crisp strokes, hot in the accent colour, brighter on the kick
  if(isP>.5)col=mix(acc,vec3(1.),.45)*(1.8+.8*uKick);
  // far towers stand apart: their outlines turn dark with distance (black between the blocks of the city)
  col*=1.-.8*onB*clamp(1.5-min(edU/aw.x,edV/aw.y),0.,1.)*smoothstep(120.,420.,t);
  // a ray that ran out of steps: that tower's colour in lit and dark bands of floors, never one flat colour
  col=mix(tavg*(.18+.25*step(.4,h21(id+3.1)))*(.35+.65*step(.35,fract(q.y/(4.*FH)+h21(id))))*(1.+.3*uKick),col,conv);
  // distance fades toward a dim glow of the district's colour (never a white haze, never a black hole); the sky is
  // that colour with a faint script in it
  vec3 fogc=tavg*.06;
  // (over the top of the fold the air clears: the city curved overhead is the view)
  float fog=(1.-exp(-t*mix(.0012,.0008,fr)*(1.+.4*uTension)))*.7*(1.-.6*uM1[0][2]);
  col=mix(col,fogc,fog*hit);
  if(hit<.5)col=fogc+txt*.08;
  fragColor=vec4(max(col,0.),0.);
}`;
