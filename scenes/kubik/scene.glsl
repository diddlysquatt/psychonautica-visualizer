const R_KUBIK = `
// KUB1K v18: a city of hand-made cubes, each with its own character (speakers, faces, lit windows, truchet tiles,
// harlequin, dice, gems, basket weave, flowers), in curated lacquer palettes. One cube (or pillar) per cell of an endless
// grid, traced exactly: a 2D DDA walks the columns and tests one rotated box per column. Nothing in the geometry follows
// raw audio: every movement is a smooth function of a beat-locked phase, event ages in beats and smoothed band levels.
float kuPh,kuS,kuSc,kuLift,kuYaw,kuBass,kuK,kuRoll,kuPix,kuHop,kuCT,kuSq,kuAct,kuSA,kuSM,kuMid;
vec2 kuDir;vec3 kuRo;
// v19: the event channels the cubes answer. Ages are in beats, counters are integers.
// kuKA/kuKB kick hop (two halves of the city), kuSnA snare, kuHatA hat, kuDA drop blast, kuCrA crater (kick impact at kuCr)
float kuKF,kuCamY,kuFA,kuFB,kuCA,kuCB,kuKA,kuKB,kuKC,kuSnA,kuSnC,kuHatA,kuHatC,kuDA,kuDS,kuCrA,kuActI,kuActW,kuBW,kuPat,kuTk,kuYT,kuPalA;
vec2 kuCr,kuPatV,kuArm,kuLV;
float kuMi,kuAi,kuSu,kuPr,kuLM,kuLR,kuLD,kuLMir,kuLBl,kuLA,kuLB,kuLW,kuWP,kuWS,kuWA,kuWC,kuWG;
vec3 kuGnd,kuInk6,kuCream,kuHor,kuL;
// v11: smoothed band springs (sub..air) and per-band onset pops (JS springs), unpacked once per pixel
vec4 kuB0,kuB1,kuP0,kuP1;
#define KU_FLOOR -3.2

// curated inks (sRGB) per palette: five inks, ground, outline, cream
// v27: seven lacquer palettes for painted wood and stone inlay (tiki fire, lacquer, jungle, reef, stone, night, sunset)
const vec3 KUP[56]=vec3[56](
  vec3(0.860,0.220,0.100),vec3(0.960,0.640,0.100),vec3(0.040,0.580,0.440),vec3(0.060,0.420,0.560),vec3(0.120,0.200,0.640),vec3(0.130,0.060,0.040),vec3(0.050,0.020,0.020),vec3(0.990,0.910,0.740),
  vec3(0.800,0.100,0.100),vec3(0.930,0.700,0.180),vec3(0.080,0.640,0.660),vec3(0.140,0.240,0.720),vec3(0.600,0.120,0.440),vec3(0.080,0.050,0.100),vec3(0.030,0.020,0.040),vec3(1.000,0.930,0.800),
  vec3(0.180,0.620,0.220),vec3(0.980,0.760,0.140),vec3(0.950,0.360,0.220),vec3(0.050,0.560,0.560),vec3(0.440,0.180,0.640),vec3(0.050,0.100,0.060),vec3(0.020,0.040,0.030),vec3(0.980,0.950,0.820),
  vec3(0.080,0.700,0.760),vec3(0.980,0.400,0.440),vec3(0.950,0.720,0.260),vec3(0.140,0.200,0.620),vec3(0.420,0.700,0.140),vec3(0.040,0.070,0.150),vec3(0.020,0.030,0.080),vec3(0.960,0.970,0.920),
  vec3(0.160,0.260,0.760),vec3(0.060,0.580,0.380),vec3(0.860,0.300,0.080),vec3(0.920,0.680,0.160),vec3(0.820,0.280,0.480),vec3(0.100,0.080,0.120),vec3(0.040,0.030,0.050),vec3(0.960,0.920,0.840),
  vec3(0.310,0.840,0.910),vec3(0.540,0.360,0.940),vec3(0.890,0.310,0.710),vec3(0.520,0.780,0.240),vec3(0.180,0.480,0.910),vec3(0.060,0.100,0.290),vec3(0.024,0.047,0.141),vec3(0.950,0.980,1.000),
  vec3(0.950,0.440,0.100),vec3(0.800,0.140,0.440),vec3(0.420,0.180,0.720),vec3(0.980,0.780,0.220),vec3(0.060,0.560,0.600),vec3(0.120,0.050,0.140),vec3(0.050,0.020,0.060),vec3(1.000,0.930,0.840));
vec3 kuInk(float pal,float i){vec3 c=KUP[int(pal+.5)*8+int(i+.5)];return c*c;}
vec3 kuI0,kuI1,kuI2,kuI3,kuI4;
vec3 kuP5(float i){i=mod(floor(i+.5),5.);return kuI0*step(i,.5)+kuI1*step(abs(i-1.),.5)+kuI2*step(abs(i-2.),.5)+kuI3*step(abs(i-3.),.5)+kuI4*step(3.5,i);}
vec3 kuHueRot(vec3 r){float h=.12*sin(uHue*TAU),ch=cos(h),sh=sin(h);vec3 k=vec3(.57735);return max(r*ch+cross(k,r)*sh+k*dot(k,r)*(1.-ch),0.);}

float kuEase(float x){x=clamp(x,0.,1.);return x*x*x*(x*(x*6.-15.)+10.);}
// ease-in, then out-back: starts from rest, lands with a ~10% overshoot and settles
float kuBack(float x){x=clamp(x,0.,1.);x=x*x*(3.-2.*x);float e=x-1.;return 1.+2.70158*e*e*e+1.70158*e*e;}
// one beat pulse: rises over .15 beat, settles with a soft springy dip, back to rest before the next cycle
// v23: a punch, then stillness: rises over .15 of the cycle, settles in about a third more (was a springy tail through the whole cycle)
float kuPulse(float u){u=fract(u);float v=max(u-.15,0.);return smoothstep(0.,.12,u)*exp(-20.*v)*cos(8.*v)*smoothstep(1.,.75,u);}
// smoothed band (JS springs), x 0 = sub .. 1 = air
vec4 kuT0(float x){return max(1.-abs(clamp(x,0.,1.)*7.-vec4(0.,1.,2.,3.)),0.);}
vec4 kuT1(float x){return max(1.-abs(clamp(x,0.,1.)*7.-vec4(4.,5.,6.,7.)),0.);}
float kuBand(float x){return dot(kuB0,kuT0(x))+dot(kuB1,kuT1(x));}
float kuPopB(float x){return dot(kuP0,kuT0(x))+dot(kuP1,kuT1(x));}
// raw per-band onsets (light only)
float kuOnB(float x){return dot(uO1,kuT0(x))+dot(uO2,kuT1(x));}
float kuLvB(float x){return dot(uB1,kuT0(x))+dot(uB2,kuT1(x));}

// the pictures the cube tops paint (ink index 0..4 per cell)
// v28: all eight pictures as straight-line arithmetic, both of a cell's pictures (before and after a cascade) picked out with
// masks. ONE copy per shader: the old if-ladder was inlined four times (surface twice, ground, far field), about a third of
// the base-tier compile. The pixel's cell is found once in realm and its two inks handed to the shading as kuFcA / kuFcB.
vec2 kuImg2(vec2 id,vec2 q){
  float r=length(q),a=atan(q.y,q.x);
  vec4 VA=vec4(floor(max(abs(q.x),abs(q.y))/2.),floor(r/2.3),floor((q.x+q.y)/2.5),floor(q.x/3.)+2.*floor(q.y/3.));
  // smiling daisies, one per 20 cells
  vec2 ti=floor((q+10.)/20.),t=q-ti*20.;float rt=length(t),at=atan(t.y,t.x),pi=floor(h21(ti+3.1)*5.);
  vec2 e=vec2(abs(t.x)-1.25,t.y-.9);
  float fc=max(step(length(e),.8),step(abs(length(t-vec2(0,.5))-1.9),.6)*step(t.y,-.3));
  float v6=mix(mix(pi+3.+mod(floor(t.x/2.)+floor(t.y/2.),2.),pi,step(rt,6.6+1.6*cos(8.*at))),pi+2.+2.*fc,step(rt,3.6));
  vec2 tj=floor((q+7.)/14.),tt=q-tj*14.;
  vec4 VB=vec4(floor(a/TAU*5.+r*.17),mod(floor(a/TAU*12.+.5),2.)*2.+floor(r/7.),v6,floor((abs(tt.x)+abs(tt.y))/2.)+tj.x+2.*tj.y);
  vec4 k0=vec4(0.,1.,2.,3.),k1=vec4(4.,5.,6.,7.),h=vec4(.5);
  vec2 o=vec2(dot(VA,step(abs(id.x-k0),h))+dot(VB,step(abs(id.x-k1),h)),dot(VA,step(abs(id.y-k0),h))+dot(VB,step(abs(id.y-k1),h)));
  return mod(o,5.);
}
vec3 kuFcA,kuFcB;
#if HD>=2
vec3 kuCol(float code,vec2 q){return kuInk(floor(code/8.),kuImg2(vec2(mod(code,8.)),q).x);}
#endif

// formation heights: 0 diagonal swell, 1 ripple pond, 2 checker pump, 3 ziggurats (pillars), 4 equalizer rows
// (pillars), 5 spiral, 6 egg crate; v11 wow formations: 7 skyline towers (pillars), 8 cube cloud, 9 grand stepped
// pyramid (pillars). The beat-clock motion is scaled by the music's activity (calm in silence).
float kuForm(float f,vec2 q,float hc){
  // v23: global calm also on the formation waves' size
  float r=length(q),b=.6*(.55+.75*kuBass)*kuAct,P=kuTk*PI*.5,h;
  if(f<.5)h=(1.+b)*sin(.42*(q.x+q.y)-P)+.45*sin(.31*(q.x-q.y)+P*.5);
  else if(f<1.5)h=(1.+1.2*b)*sin(.62*r-P)*1.2/(1.+.03*r);
  else if(f<2.5){float g=mod(floor(q.x)+floor(q.y),2.);h=-.5+(1.15+1.15*b)*kuPulse(kuPh*.5-g*.5-min(r*.004,.08));}
  else if(f<3.5){vec2 t=mod(q+12.,24.)-12.;float n=floor(max(abs(t.x),abs(t.y))/1.5);h=max(7.-n,0.)*.62-1.6+(.35+.9*b)*kuPulse(kuPh-n*.02);}
  else if(f<4.5){float bi=abs(mod(abs(q.x)+.5,16.)-8.)/8.;h=-2.+5.6*pow(kuBand(1.-bi),1.15)+.5*sin(q.y*.45-P);}
  else if(f<5.5)h=(1.+b)*sin(3.*atan(q.y,q.x)+.5*r-kuTk*PI*.25);
  else if(f<6.5)h=1.8*b*sin(.5*q.x-P)*cos(.5*q.y+P*.5);
  else if(f<7.5){
    // v27 totem grove: one cell in seven raises a totem pole of carved storeys, a different face on every storey. It assembles
    // from the ground up as the formation arrives, two storeys a beat, each storey easing up and holding (a ratchet on the
    // beat, never a slide); the plinths between thump with the bass
    float hb=fract(hc*7.31),tw=step(hb,.14),nT=4.+floor(hb/.14*12.);
    float g=max(uP4.z-floor(min(r*kuK,2.)+.5)-.3,0.)*2.,gs=min(nT,floor(g)+kuEase(fract(g)*1.7));
    h=mix(-2.2+.6*b*kuPulse(kuPh*.5-min(r*.004,.08)),(KU_FLOOR+(gs*2.-1.)*kuS*(1.+.15*kuBand(fract(hc*3.7))))/pow(kuSc,.75),tw);
  }
  else if(f<8.5){
    // cube cloud: every cube floats at its own height and bobs slowly
    float hb=fract(hc*5.13);
    h=.8+11.5*hb*hb+1.3*sin(kuTk*PI*.25+hc*TAU)*(.4+.6*kuAct)+.8*b*sin(.3*r-P);
  }
  else if(f<9.5){
    // grand stepped pyramid with a pulse climbing its steps
    vec2 t=mod(q+30.,60.)-30.;float n=floor(max(abs(t.x),abs(t.y))*.9);
    h=max(15.-n,0.)*.68-1.7+(.3+.7*b)*kuPulse(kuPh*.5-n*.012);
  }
  else if(f<10.5){
    // Terraced square citadels with an open courtyard; waves climb the four parapets.
    vec2 z=mod(q+13.,26.)-13.;float e=max(abs(z.x),abs(z.y));
    h=-1.7+8.*smoothstep(4.,7.,e)*(1.-smoothstep(10.,12.,e))+.75*b*sin(e-kuTk*.6872);
  }else if(f<11.5){
    // Interlaced helical ribbons of floating Rubik cubes.
    float an=atan(q.y,q.x),ph=an*2.+r*.32-kuTk*.2945;
    h=3.5+4.2*sin(ph)+1.1*cos(r*.4+kuTk*.1963);
  }
  if(f>11.5&&f<12.5){
    // Aztec terraces wrapped around luminous circular amphitheatres.
    vec2 z=mod(q+18.,36.)-18.;float rr=length(z);
    float seats=clamp(floor((16.-rr)*.8),0.,8.);
    h=-1.8+seats*.85*smoothstep(2.,5.,rr)+.4*b*sin(rr*.65-kuTk*.3927);
  }else if(f>12.5){
    // Two crossing cube waves weave over and under one another like a living basket.
    float lane=mod(floor(q.x/3.)+floor(q.y/3.),2.);
    h=3.2+3.8*sin(mix(q.x,q.y,lane)*.38-kuTk*.2945)+1.4*cos((q.x-q.y)*.24+kuTk*.1963);
  }
  return h;
}
float kuIsPil(float f){return step(2.5,f)*step(f,4.5)+step(6.5,f)*step(f,7.5)+step(8.5,f)*step(f,10.5)+step(11.5,f)*step(f,12.5);}
float kuIsCl(float f){return step(7.5,f)*step(f,8.5);}
// v11 spectrum map: which band (0 sub .. 1 air) a cell plays; mode in kuSM
float kuBx(vec2 c){
  // one band per row of cubes, mirrored (sub .. air .. sub) so all eight bands sit side by side across the screen
  vec2 q=c/kuSq;
  if(kuSM<.5)return abs(mod(q.x+8.,16.)-8.)/7.5;
  if(kuSM<1.5)return abs(mod(length(q)+8.,16.)-8.)/7.5;
  if(kuSM<2.5)return abs(mod((q.x+q.y)*.7071+8.,16.)-8.)/7.5;
  return abs(mod(max(abs(q.x),abs(q.y))+8.,16.)-8.)/7.5;
}
float kuRing(float code,float r){
  float a=mod(code,64.),A=floor(code/64.)*.01,rr=a*11.*kuSq,d=(r-rr)/(1.9*kuSq);
  // v23: the kick ripple runs out faster and is gone within .7 beat (it rolled on for 1.3 beats, so one was always in flight)
  return A*smoothstep(0.,.15,a)*exp(-2.6*a)*smoothstep(.7,.4,a)*exp(-d*d)*1.6;
}

// snare row wave (two in flight): a band of raised cubes sweeping across the rows, gone within a beat
float kuSnare(float code,vec2 c){
  float sa=mod(code,128.),sd=mod(floor(code/128.),4.);
  float sa2=sd*PI*.5;vec2 sv=floor(vec2(cos(sa2),sin(sa2))+.5);
  float xs=(dot(c,sv)-(sa*22.-7.)*kuSq)/(2.2*kuSq);
  // v23: the snare wave crosses in half the time and is gone by .55 beat
  return .75*smoothstep(0.,.08,sa)*smoothstep(.55,.3,sa)*exp(-xs*xs);
}
// v19 motion shapes, all continuous in the age. kuArc is the leap (a soft take-off into a parabola), kuLand the squash
// after it comes down, kuTri a triangle wave for the marching stairs.
// v23: the take-off is eased (smooth over the first .28 of the leap) instead of a kick-off in 1/7 of it, which read as a twitch
float kuArc(float x){x=clamp(x,0.,1.);return 4.*x*(1.-x)*smoothstep(0.,.28,x);}
float kuBounce(float phase){float x=clamp(phase,0.,1.),a=x*(1.-x);return 16.*a*a;}
float kuLand(float y){y=clamp(y,0.,1.);return 4.*y*(1.-y)*(1.-y);}
float kuTri(float x){return abs(fract(x)-.5)*2.;}
// what each kind of cube does to the music: nine rows (speaker, face, tower, pipes, harlequin, dice, gem, weave, flower).
// One row per kind is read from this table, so the whole instrument code is a single straight line for the D3D compiler.
//   x y z w of row 0: leap on kick, snare, hat, mids          row 1: leap on air, presence, sub, squash on landing
//   row 2: grow on snare, air, sub, presence                  row 3: stretch on kick, snare, mids, whole flip on the kick
//   row 4: full twirl on hat, on snare, on snare (half the flock), sub pancake
// v27: written as masks per kind (straight-line arithmetic; the old run-time-indexed table compiled slowly on Direct3D)
struct KuC{vec3 cen,he;float yaw,th,ax,rs,p,pil,bx,sel,sp,mh,ms,hc,tp;};
float kuDa,kuDb,kuDl,kuFF,kuHF;
#ifdef PHONE
// Two conservative height tests in kuCell. A negative half extent signals an empty
// column to the walk. Neither test changes the DDA intervals or the step budget.
float kuRyL,kuDM,kuFlM,kuFar,kuStill,kuPopExtra,kuHM;
float kuPeak(float a,float delay,float duration){
  // Each bounce peaks at half duration. Clamp the peak to the possible ages.
  return kuBounce(clamp(.5*duration,a-delay,a)/duration);
}
#endif
KuC kuCell(vec2 cell,bool lite){
  KuC C;
  vec2 c=cell+.5,q=c/kuSc;
  float r=length(c),hc=h21(mod(cell,512.)*1.37+.7);
  // v29 level of detail by distance from the camera: far away only the per-cube dance (instrument hops, routines, tumbles,
  // the drop blast) fades out, smoothly over a wide ring, so the same cubes run on to the horizon at the same places and
  // heights (formation, spectrum rows, kick rings, snare rows and the bass swell): nothing pops in, nothing is swapped
  float dC=length(c-kuRo.xz),fz=smoothstep(kuDa,kuDb,dC);
  lite=lite||fz>.999;
  // formation morph: a staggered wave out from the centre, smootherstep per cube
  // v23: the stagger is quantised to whole beats and each cube changes within .6 beat, so the morph lands in steps on the beat
  float w=kuEase((uP4.z-floor(min(r*kuK,2.)+.5))/.6);
  // morph: each cube settles onto the floor and rises into the new formation as the staggered front passes (one
  // formation evaluated per cube, which halves the D3D compile of the formation code)
  float fS=mix(kuFA,kuFB,step(.5,w)),sk=abs(2.*w-1.);sk=sk*sk*(3.-2.*sk);
  float h=mix(-2.7,kuForm(fS,q,hc)*pow(kuSc,.75),sk),pil=kuIsPil(fS);
  // v27: in the totem grove only the totems are columns; the cubes between them stand free
  pil*=1.-step(6.5,fS)*step(fS,7.5)*step(.14,fract(hc*7.31));
#ifdef PHONE
  // The stairs can go down as well as up. Fade their signed height and the
  // dance bound together, retaining the full size allowance until lite takes over.
  float stair=.54*kuActW*kuWS*pow(kuSc,.75)*(kuTri((floor((c.x+c.y)*.5)+kuTk)/8.)*4.6-2.1);
  float reach=(lite?kuFar:mix(kuDM+stair,kuStill,fz))+step(fract(hc*53.1+kuHatC*.381),.12)*kuPopExtra;
  // Bound the travelling thump by its exponential envelope. kuHM covers the
  // remaining spectrum, onset, ring, snare and lift contributions.
  float swell=.95*abs(kuBass)*kuSq*exp(-20.*max(fract(kuPh*.5-dC*.0045/kuSq)-.15,0.));
  if(kuRyL>max(h*(1.-.45*min(kuSA,1.))+kuHM+reach+swell,kuFlM)){C.he=vec3(-1.);return C;}
#endif
  // v11: the grid plays the spectrum. Each cell belongs to one band (rows, rings, diagonals or patches); its cube rides
  // that band's smoothed envelope, and a few chosen cubes per band pop up on that band's onsets (smoothed pops).
  float bx=kuBx(c),bv=kuBand(bx),sel=step(fract(hc*13.7),.13);
  h=h*(1.-.45*min(kuSA,1.))+kuSA*(2.95*bv*sqrt(bv)-.65)*pow(kuSc,.75)+sel*kuPopB(bx)*.62*pow(kuSc,.75);
  C.bx=bx;C.sel=sel;
  // kick ripples (three in flight), the snare row wave, builds float the cubes up to staggered heights
  h+=.52*(kuRing(uP3.y,r)+kuRing(uP3.z,r)+kuRing(uP3.w,r));
  h+=.54*(kuSnare(uM1[2][2],c)+kuSnare(uM2[2][2],c));
  // v19: the bass swell is a travelling thump now (a pulse per beat), not a sine sway
  // v23: the whole-field bass thump is the calm floor's biggest heave: .6 of its old height
  // v29: and it rolls: the thump leaves the camera on the beat and runs out across the whole city to the horizon (a crest every
  // two beats, about a hundred cubes a beat), so a bassline is a swell travelling through the field
  h+=.95*kuBass*kuPulse(kuPh*.5-dC*.0045/kuSq)*(1.-.6*pil)*kuSq;
  h+=kuLift*(1.2+3.6*hc*hc);
  float ps=pow(kuSc,.75),hc1=fract(hc*3.7),hc3=fract(hc*9.1);
  float sqz=0.,stc=0.,gro=0.,twirl=0.,flip=0.,ga=1.;
  // lite is the copy compiled for shadow and reflection rays: dance heights and rotations, plus the routines, are skipped there
  // v19: EVERY cube is an instrument. Its kind (the same kind its face is painted with, so a district of speakers is a
  // district that plays the kick) sets which sound it answers and how. (v29: the far cubes keep their kind, so their faces)
#ifdef PHONE
  // Now the pre-dance height is exact. Only surviving columns need a kind.
  if(kuRyL>max(h+reach,kuFlM)){C.he=vec3(-1.);return C;}
#endif
  float hs1=h21(mod(floor((cell+.5)/5.),512.)+13.3),hs2=h21(mod(cell,512.)+41.7);
  float kind=floor(mod(mix(hs1*9.,hs2*30.,step(hs2,.3)),9.));
  C.sp=kind;
  if(!lite){
  float h0=h;
  // Kicks rotate through three groups and two age slots. The counter wraps at 60 to preserve both cycles.
  // Downbeats, impacts and drops move the whole city. L is the latest kick, P the one before.
  float g3=mod(floor(cell.x*kuPatV.x)+floor(cell.y*kuPatV.y),3.),kL=mod(kuKC-1.+60.,60.),kP=mod(kuKC-2.+60.,60.);
  float oL=step(.5,mod(kL,2.)),oP=step(.5,mod(kP,2.)),fA2=mod(kuKF,2.),fB2=floor(kuKF/2.);
  float aL=mix(kuKA,kuKB,oL),aP=mix(kuKA,kuKB,oP),fL=mix(fA2,fB2,oL),fP=mix(fA2,fB2,oP);
  float kAge=min(mix(9.,aL,step(.5,max(fL,step(abs(mod(kL,3.)-g3),.5)))),mix(9.,aP,step(.5,max(fP,step(abs(mod(kP,3.)-g3),.5)))));
  // Ease both ends of the hop so the cubes settle before the next beat.
  const float kickBeats=.80;
  float ka=kAge-.07*hc1,sa=kuSnA-.07*hc1,ha=kuHatA-.06*hc1;
  float hKick=.38*kuBounce(ka/kickBeats),hSn=.33*kuBounce(sa/.78);
  float lnd=kuLand((ka-kickBeats)/.22);
  float eH=kuEase(ha/.55),eS=kuEase(sa/.64),aH=.50*kuBounce(ha/.55);
  float dirH=sign(hc3-.5+1e-4),dirS=step(.5,mod(cell.x+cell.y,2.))*2.-1.;
  vec4 kA=step(abs(kind-vec4(0.,1.,2.,3.)),vec4(.5)),kB=step(abs(kind-vec4(4.,5.,6.,7.)),vec4(.5));float k8=step(7.5,kind);
  vec4 K0=vec4(2.3*kA.x+1.9*kB.y,2.7*kA.y+.9*kB.x,0.,2.3*kA.z),K1=vec4(1.3*kB.z,1.4*k8,-.5*kB.w,.9*kA.x);
  vec4 K2=vec4(.2*kA.y,.25*kB.z,.42*kB.w,.5*k8),K3=vec4(.45*kA.x,.65*kA.y,.8*kA.z,kB.y),K4=vec4(kA.w+kB.z,kB.x,k8,.8*kB.w);
  // v27: the instrument leaps four fifths of their old height (smaller, subtler moves)
  h+=.8*(.3*hKick+K0.x*hKick+K0.y*hSn+K0.z*aH+K0.w*kuMi+K1.x*kuAi+K1.y*kuPr+K1.z*kuSu)*ps;
  sqz=K1.w*lnd+K4.w*kuSu;stc=K3.x*hKick+K3.y*hSn+K3.z*kuMi;gro=K2.x*hSn+K2.y*kuAi+K2.z*kuSu+K2.w*kuPr;
  twirl=.038*(K4.x*sin(TAU*eH)*dirH+K4.y*sin(TAU*eS)*dirS+K4.z*sin(TAU*eS)*step(.5,hc3));flip=.043*K3.w*sin(TAU*kuEase(ka/kickBeats));
  // v19: the choreography. One routine at a time runs across the whole city (the weights are set once per pixel in realm):
  // a leap that runs along some ordering of the city, pistons, marching stairs, a ticking clock arm, craters, or the gasp.
#ifdef PHONE
  float aw=kuActW;
  if(kuLW+kuWP>0.){
    float rw0=mod(floor(dot(c,kuLV)),kuLM);
    if(kuLW>0.){
      float ord=mix(mix(rw0,abs(rw0-kuLM*.5),kuLMir),floor(h21(mod(floor(c/6.),256.)+7.7)*16.),kuLBl);
      float agl=mod(kuPh-floor(ord/kuLR),kuLM/kuLR);
      h+=aw*kuLW*ps*(kuLA+kuLB*kuBand(mix(min(1.,ord/(15.-7.5*kuLMir)),hc1,kuLBl)))*.44*kuBounce(agl/.80);
    }else{
      h+=.42*aw*kuWP*ps*(1.-2.*mod(rw0,2.))*(.55+1.*kuBass)*kuPulse(kuPh-hc1*.04);
    }
  }else if(kuWS>0.){
    h+=stair;
  }else if(kuWA>.5){
    float da=dot(c,kuArm),arm=step(0.,da)*step(abs(dot(c,vec2(kuArm.y,-kuArm.x))),1.6*kuSq);
    h+=aw*ps*arm*(.82+1.9*kuBass)*min(da*.25,1.);
  }else if(kuWC>0.){
    float d=length(c-kuCr)/kuSq,a2=clamp(kuCrA/.7,0.,1.),e=(d-a2*9.)/1.5;
    h+=.53*aw*kuWC*ps*smoothstep(0.,.1,a2)*(1.-a2)*(1.-a2)*(5.*exp(-e*e)-4.5*exp(-d*d*.2));
  }
  ga=mix(1.,.66+.34*smoothstep(.1,.86,min(kuKA,kuKB)),aw*kuWG);
#else
  float aw=kuActW,rw0=mod(floor(dot(c,kuLV)),kuLM);
  float ord=mix(mix(rw0,abs(rw0-kuLM*.5),kuLMir),floor(h21(mod(floor(c/6.),256.)+7.7)*16.),kuLBl);
  // v23: the running leap launches its rows in groups on the beat (kuLR rows per beat leap together), so between beats nothing is in the air
  float agl=mod(kuPh-floor(ord/kuLR),kuLM/kuLR);
  h+=aw*kuLW*ps*(kuLA+kuLB*kuBand(mix(min(1.,ord/(15.-7.5*kuLMir)),hc1,kuLBl)))*.44*kuBounce(agl/.80);
  h+=.42*aw*kuWP*ps*(1.-2.*mod(rw0,2.))*(.55+1.*kuBass)*kuPulse(kuPh-hc1*.04);
  h+=.54*aw*kuWS*ps*(kuTri((floor((c.x+c.y)*.5)+kuTk)/8.)*4.6-2.1);
  if(kuWA>.5){float da=dot(c,kuArm),arm=step(0.,da)*step(abs(dot(c,vec2(kuArm.y,-kuArm.x))),1.6*kuSq);h+=aw*ps*arm*(.82+1.9*kuBass)*min(da*.25,1.);}
  {float d=length(c-kuCr)/kuSq,a2=clamp(kuCrA/.7,0.,1.),e=(d-a2*9.)/1.5;h+=.53*aw*kuWC*ps*smoothstep(0.,.1,a2)*(1.-a2)*(1.-a2)*(5.*exp(-e*e)-4.5*exp(-d*d*.2));}
  ga=mix(1.,.66+.34*smoothstep(.1,.86,min(kuKA,kuKB)),aw*kuWG);
#endif
  // v19: a build sends the cubes into a drum roll that doubles as it climbs
#ifdef PHONE
  if(kuBW>0.){float u=smoothstep(.45,.85,kuBW),p2=kuPulse(kuPh*2.-hc1*.06),p8=kuPulse(kuPh*4.-hc1*.1);h+=kuBW*(mix(.9*p2,.55*p8,u)*(1.-.5*pil))*ps;}
#else
  {float u=smoothstep(.45,.85,kuBW),p2=kuPulse(kuPh*2.-hc1*.06),p8=kuPulse(kuPh*4.-hc1*.1);h+=kuBW*(mix(.9*p2,.55*p8,u)*(1.-.5*pil))*ps;}
#endif
  // v19: the drop detonates the city: everything is thrown skyward at its own height and spin, then rains back and lands
  {
#ifdef PHONE
    // Even at the maximum delay (1.2) and duration (4.8), the arc, landing
    // and clamp are finished by these ages. Keep the final sin(TAU) residual.
    float x=kuDA>7.93?1.4:clamp((kuDA-1.2*hc3)/(3.2+1.6*hc1),0.,1.4);
    if(kuDA<6.01)h+=kuArc(x)*(1.-.55*pil)*min((2.6+4.1*hc1)*ps,max(kuCamY-h-1.8,0.));
    flip+=.084*step(.5,hc3)*sin(TAU*kuEase(x))*(1.-pil);twirl+=.1*sign(hc1-.5+1e-4)*sin(TAU*kuEase(x))*(1.-pil);
    if(kuDA<7.61)sqz=max(sqz,.9*kuLand((x-1.)*3.));
#else
    float x=clamp((kuDA-1.2*hc3)/(3.2+1.6*hc1),0.,1.4);
    h+=kuArc(x)*(1.-.55*pil)*min((2.6+4.1*hc1)*ps,max(kuCamY-h-1.8,0.));
    flip+=.084*step(.5,hc3)*sin(TAU*kuEase(x))*(1.-pil);twirl+=.1*sign(hc1-.5+1e-4)*sin(TAU*kuEase(x))*(1.-pil);
    sqz=max(sqz,.9*kuLand((x-1.)*3.));
#endif
  }
  // v29: the dance fades with distance (see fz), never cut
  // (heights fade smoothly; the small squash, stretch and spin stop with the dance, past kuDb, where a cube is a few pixels)
  h=mix(h,h0,fz);
  }
  // cascade: each cube rolls a quarter turn (ease-out-back) when the front reaches it, hopping as it goes
#ifdef PHONE
  float p=1.,xm=step(abs(c.y),abs(c.x));
  vec2 rv=vec2(sign(c.x)*xm,sign(c.y)*(1.-xm));
  if(kuCT>0.||uP4.w<2.78){
    float ct=mod(kuCT,4.);
    vec4 cm=step(abs(ct-vec4(0.,1.,2.,3.)),vec4(.5));
    float dl=dot(cm,vec4(r*kuK,(dot(c,kuDir)+18.*kuSq)*kuK*.55,hc*1.7,(abs(c.x)+abs(c.y))*kuK*.8));
    p=clamp((uP4.w-floor(min(dl,2.)+.5))/.77,0.,1.);
    float ha=floor(hc*4.);
    vec2 rH=vec2(step(ha,.5)-step(abs(ha-1.),.5),step(abs(ha-2.),.5)-step(2.5,ha));
    rv=(cm.x+cm.w)*rv+cm.y*kuDir+cm.z*rH;
  }
  C.p=p;
  C.ax=1.-step(.5,abs(rv.x));C.rs=rv.x+rv.y;
  C.th=PI*.5*kuEase(p)*kuRoll;
#else
  float ct=mod(kuCT,4.);
  vec4 cm=step(abs(ct-vec4(0.,1.,2.,3.)),vec4(.5));
  float dl=dot(cm,vec4(r*kuK,(dot(c,kuDir)+18.*kuSq)*kuK*.55,hc*1.7,(abs(c.x)+abs(c.y))*kuK*.8));
  // v23: the cascade rolls in three groups, one per beat, each cube turning within .4 beat, so the field punches on the beat and holds between
  float p=clamp((uP4.w-floor(min(dl,2.)+.5))/.77,0.,1.);
  C.p=p;
  float xm=step(abs(c.y),abs(c.x)),ha=floor(hc*4.);
  vec2 rOut=vec2(sign(c.x)*xm,sign(c.y)*(1.-xm)),rH=vec2(step(ha,.5)-step(abs(ha-1.),.5),step(abs(ha-2.),.5)-step(2.5,ha));
  vec2 rv=(cm.x+cm.w)*rOut+cm.y*kuDir+cm.z*rH;
  C.ax=1.-step(.5,abs(rv.x));C.rs=rv.x+rv.y;
  C.th=PI*.5*kuEase(p)*kuRoll;
#endif
  // v19 flip is a whole number of turns, so a cube always lands on its own face. Pillars stand firm.
  C.th+=TAU*flip*(1.-pil);
  float hs=sin(PI*p);h+=.47*kuHop*hs*hs;
  C.yaw=kuYaw*(1.-2.*mod(cell.x+cell.y,2.))*(1.-pil);
  if(lite){C.th=0.;C.yaw=0.;}
  // v14: the mid band shears the field; v19: a quick twitch on the mid onsets, checker-opposed, instead of a sine sway
  // v20: the checker twitch on mid onsets is gone: it shivered every cube a few degrees many times a bar and read as jitter, not as a move
  C.yaw+=TAU*twirl;
  // the cloud's cubes tumble slowly, each at its own angle
  float cl=kuIsCl(fS)*sk;
  C.yaw+=cl*(hc*TAU+kuTk*(floor(hc*5.)-2.)*.09817);
  // the cube shrinks a little while turned so it never leaves its cell
  if(lite){C.th=0.;C.yaw=0.;}
  C.th*=1.-fz;C.yaw*=1.-fz;
  float ry=abs(cos(C.th))+abs(sin(C.th)),cy=abs(cos(C.yaw)),sy=abs(sin(C.yaw));
  float ex=max(ry*cy+sy,ry*sy+cy);
  // v14: the smoothed bass swells the whole field by 12%; the plaza paving is laid tight so the courtyard reads as a floor
  // v19: squash and stretch keep the volume readable; it can never leave its cell
  // v20: mid onsets pump the size of alternate cubes (a punch in place of the old twitch)
  gro+=.15*kuPopB(.45)*mod(cell.x+cell.y,2.)*(1.-pil);
  float s=min(kuS*(1.+.2*kuBass)*ga*(1.+gro),.485/ex);
  float sy2=s*(1.+stc)*(1.-.62*sqz*(1.-pil)),sx=min(s*(1.-.3*stc+.42*sqz*(1.-pil)),.485/ex);
  // v27: a cube within a few cells of the camera never rises into it (low shots stand among the totems)
  h=min(h,kuRo.y-1.5-sy2+3.*max(length(c-kuRo.xz)-2.5,0.));
  h=max(h,KU_FLOOR+sy2+.25);
  float bot=mix(h-sy2,KU_FLOOR,pil),top=h+sy2;
  C.cen=vec3(c.x,(top+bot)*.5,c.y);C.he=vec3(sx,(top-bot)*.5,sx);C.pil=pil;
  // v19 popcorn: every hat, a new fifth of the cubes spit a little cube out of their tops; it arcs and falls back in
#ifdef PHONE
  C.hc=hc;C.tp=top;C.ms=0.;C.mh=0.;
  if(kuHatA<.501&&mod(kuHatC,2.)>.5){
    float x=clamp((kuHatA-.1*hc1)/.4,0.,1.),on=step(fract(hc*53.1+kuHatC*.381),.12)*step(.001,x)*step(x,.999);
    C.ms=on*(1.-fz)*.15*sqrt(ps)*(1.-.35*x)*smoothstep(0.,.15,x)*smoothstep(1.,.8,x)*(1.-smoothstep(.3,.6,length(vec3(c.x-kuRo.x,kuRo.y,c.y-kuRo.z))*kuPix/(.15*sqrt(ps))));
    C.mh=top+C.ms+.05+1.05*kuBounce(x)*ps;
  }
#else
  {float pa=kuHatA-.1*hc1,x=clamp(pa/.4,0.,1.),on=step(fract(hc*53.1+kuHatC*.381),.12)*step(.5,mod(kuHatC,2.))*step(.001,x)*step(x,.999);
   // v20: the popcorn grows out of the top and shrinks back in (it used to appear and vanish at full size), and is not thrown where it would be under about two pixels:
   // far away it was a field of single bright pixels blinking, most of this realm's measured flicker that was not a cube actually jumping
   C.ms=on*(1.-fz)*.15*sqrt(ps)*(1.-.35*x)*smoothstep(0.,.15,x)*smoothstep(1.,.8,x)*(1.-smoothstep(.3,.6,length(vec3(c.x-kuRo.x,kuRo.y,c.y-kuRo.z))*kuPix/(.15*sqrt(ps))));C.mh=top+C.ms+.05+1.05*kuBounce(x)*ps;C.hc=hc;C.tp=top;}
#endif
  return C;
}

vec2 kuRot(vec2 v,float a){float c=cos(a),s=sin(a);return vec2(c*v.x-s*v.y,s*v.x+c*v.y);}
// world -> cube-local (inverse yaw, then inverse roll)
vec3 kuToLocal(vec3 v,KuC C){
  v.xz=kuRot(v.xz,-C.yaw);
  float b=C.rs*C.th;
  if(C.ax<.5)v.xy=kuRot(v.xy,b);else v.zy=kuRot(v.zy,b);
  return v;
}
vec3 kuToWorld(vec3 v,KuC C){
  float b=-C.rs*C.th;
  if(C.ax<.5)v.xy=kuRot(v.xy,b);else v.zy=kuRot(v.zy,b);
  v.xz=kuRot(v.xz,C.yaw);
  return v;
}
float kuLine(float d,float w,float px){return 1.-smoothstep(w-px*.6,w+px*.6,d);}
// v19 detail range: each level of engraving appears only where its lines are wider than a pixel, so more pixels reveal more of it
// v20: the ladder moved down a tier. Level 1 (ribs, irises, mullions, star cuts, threads, veins) is now part of the phone picture
float kuD1(float px){return 1.-smoothstep(.03,.08,px);}
float kuD2(float px){return 1.-smoothstep(.012,.035,px);}
float kuD3(float px){return 1.-smoothstep(.005,.015,px);}

// v27: carved painted wood. Every side of every cube is a carved tiki face, a different one on each side (six styles of eye,
// brow, nose and mouth); every top is a carved inlay rosette. The paint is the cube's lacquer, the cuts are ink, eyes and
// teeth ivory. The faces live with the music, in paint only (no geometry moves for them): a mood per cube per bar that
// changes behind a blink on the bar line, mouths that sing the mids, eyes that glint with the highs, a snare that startles
// the whole crowd, and in silence they doze.
vec3 kuArt(float sp,vec2 uv,float px,vec3 base,vec3 fc,vec3 c2,vec3 c3,vec3 cream,vec3 ink,float bl,float bo,float hc,float fid,vec2 cell){
  float r=length(uv),ax=abs(uv.x),ay=abs(uv.y),d1=kuD1(px),fr=max(ax,ay);
  float gr=uv.y*8.+1.4*sin(uv.x*2.3+hc*17.)+.5*sin(uv.y*3.1+hc*9.);
  float gw=sin(gr*3.)+.5*sin(gr*7.3+uv.x*4.);
  vec3 c=base*(.9+.2*d1*gw*(1.-.5*step(.8,fr)));
  vec3 cut=ink*1.3+fc*.05,ivory=cream*1.05;
  // the carved border: a raised band round every face with a groove inside it and drilled studs along it
  float along=ay>ax?uv.y:uv.x,bd=step(.8,fr);
  c=mix(c,c*.78,bd);
  c=mix(c,cut,kuLine(abs(fr-.8),.022,px));
  // v28: every tribe carves its own border: drilled studs, painted shark teeth, chevrons, or a double row of shell dots
  // (and on the faces of that last tribe a crest of feathers along the top)
  float tb=mod(floor(hc*4.)+sp,4.),fb=(fr-.8)/.2,tri=abs(fract(along*3.5)-.5)*2.;
  float t0=step(tb,.5),t1=step(.5,tb)*step(tb,1.5),t2=step(1.5,tb)*step(tb,2.5),t3=step(2.5,tb);
  c=mix(c,mix(c2,ivory,.35),kuLine(length(vec2((fract(along*3.5+.5)-.5)/3.5,fr-.9)),.035,px)*d1*t0);
  c=mix(c,c2,kuLine(fb-tri,0.,px*5.)*bd*t1);
#if HD>=1
  c=mix(c,cut,kuLine(abs(fb-tri)*.2,.01,px)*bd*t1*d1);
  c=mix(c,c3,kuLine(abs(fract(along*3.5+abs(fb-.5)*.9)-.5)/3.5,.04,px)*bd*t2*d1);
  c=mix(c,mix(ivory,c3,.25),kuLine(length(vec2((fract(along*7.+.5)-.5)/7.,abs(fr-.9)-.045)),.019,px)*d1*t3);
#endif
  if(fid>1.5&&fid<5.5){
    float st=mod(sp+fid*2.+floor(hc*3.),6.);
    float ph4=kuPh*.25+hc*.06,bar=floor(ph4),ex=floor(h21(cell*.71+vec2(bar*1.37,fid*.11)+.3)*4.);
    float exG=step(.5,ex)*step(ex,1.5),exS=step(1.5,ex)*step(ex,2.5),exW=step(2.5,ex);
    float bt=fract(ph4),blink=smoothstep(0.,.06,bt)*smoothstep(1.,.95,bt);
    float sn=exp(-max(kuSnA,0.)*3.6),doze=1.-smoothstep(.25,.5,kuAct);
    vec2 m=vec2(ax,uv.y);
    // brow: level, raised in a grin, a hard V when it shouts; the snare lifts it
    float tilt=.12*exG-.42*exS+.1*mod(st,2.);
    float by=.52+tilt*(m.x-.36)+.07*sn,brow=max(abs(m.y-by)-.07+.04*m.x,m.x-.72);
    c=mix(c,c2,kuLine(brow,0.,px));
    c=mix(c,cut,kuLine(abs(brow),.02,px));
    // eyes: round, almond, square, ringed, slit or diamond by style; a carved socket, an ivory eye, a pupil that looks round
    vec2 e=m-vec2(.35,.19);
    float ew=.19+.035*mod(st,3.),eh=ew*(1.-.35*step(.5,st)*step(st,1.5)-.45*step(3.5,st)*step(st,4.5));
    float open=blink*mix(1.,.12,doze)*(1.-.85*exW*step(0.,uv.x))*(1.-.4*exG)*(1.+.25*sn);
    float sq=step(1.5,st)*step(st,2.5),dm=step(4.5,st);
    vec2 eq=e/vec2(ew,eh),eo=e/vec2(ew,eh*max(open,.05));
    float nS=mix(mix(length(eq),max(abs(eq.x),abs(eq.y)),sq),(abs(eq.x)+abs(eq.y))*.78,dm);
    float nE=mix(mix(length(eo),max(abs(eo.x),abs(eo.y)),sq),(abs(eo.x)+abs(eo.y))*.78,dm);
    float sock=(nS-1.)*min(ew,eh),eye=(nE-1.)*min(ew,eh*max(open,.05));
    c=mix(c,cut,kuLine(sock,.035,px));
    c=mix(c,mix(c3,ivory,.3),kuLine(abs(sock+.012),.008,px)*step(3.,st)*step(st,3.5)*d1);
    float ine=kuLine(eye,0.,px);
    // v28: half the styles set mother-of-pearl shell in the eye, its sheen running in bands
#if HD>=1
    c=mix(c,mix(ivory,mix(c3,kuCream,.45)*1.15,.38*(.5+.5*sin(30.*e.x+14.*e.y+hc*9.))*step(.5,mod(st+floor(hc*2.),2.)))*(1.+.4*kuHF),ine);
#else
    c=mix(c,ivory*(1.+.4*kuHF),ine);
#endif
    vec2 gz=vec2(sin(kuPh*.39+hc*21.),cos(kuPh*.27+hc*11.))*vec2(.06,.03);
    gz=mix(gz,vec2(sin(kuKC*2.4),cos(kuKC*3.7))*vec2(.07,.03),min(1.,sn*2.));
    vec2 pu=e-gz;float pr=length(pu);
    c=mix(c,c3*(1.+2.2*uB2.z),kuLine(pr,.095*(1.-.25*sn),px)*ine);
    c=mix(c,ink,kuLine(pr,.05*(1.-.3*sn),px)*ine);
    c=mix(c,ivory*(1.2+1.6*kuHF),kuLine(length(pu-vec2(.03,.03)),.02+.02*kuHF,px)*ine*d1);
#if HD>=1
    // v28: a painted mark on the brow (a lozenge or three dots), and the feather crest of the fourth tribe
    {float fh=ax+abs(uv.y-.69)*1.3,md=mod(st+tb,3.);
     c=mix(c,c3,kuLine(fh,.065,px)*step(md,.5));c=mix(c,cut,kuLine(abs(fh-.065),.012,px)*step(md,.5)*d1);
     float dt3=min(length(vec2(ax,uv.y-.73)),length(vec2(ax-.09,uv.y-.66)));
     c=mix(c,mix(c2,ivory,.3),kuLine(dt3,.03,px)*step(.5,md)*step(md,1.5)*d1);
     float fx=fract(uv.x*4.5)-.5,fi=mod(floor(uv.x*4.5),2.);vec2 fq=vec2(fx*2.4,(uv.y-.905)/.085);
     float fe=kuLine(length(fq)-1.,0.,px*12.)*t3*step(.8,uv.y);
     c=mix(c,mix(c2,c3,fi),fe);
     c=mix(c,cut,fe*(kuLine(abs(fx)/4.5,.012,px)+kuLine(abs(length(fq)-1.)*.085,.012,px)));}
#endif
    // nose: a broad carved wedge with two nostrils
    float nose=max(ax-(.075+.42*max(.12-uv.y,0.)),abs(uv.y+.03)-.17);
    c=mix(c,mix(fc,c3,.45)*.9,kuLine(nose,0.,px));
    c=mix(c,cut,kuLine(abs(nose),.016,px)+kuLine(length(vec2(ax-.11,uv.y+.16)),.035,px)*d1);
    // mouth: wide and toothed; it opens with the mids, grins, shouts with the tongue out, and gasps on the snare
    float mw=.44+.1*exG+.06*mod(st,2.),mh=.05+.13*kuMid+.08*bo+.11*exS+.09*sn;
    vec2 mq=vec2(ax,uv.y+.5-.22*exG*ax*ax+.03*exG);
    float rc=mix(.03,mh,step(2.5,st)*step(st,3.5)+exS);
    float mo=length(max(abs(mq)-vec2(mw,mh)+rc,0.))-rc;
    float inm=kuLine(mo,0.,px);
    c=mix(c,mix(cut,kuI4*.35,.4),inm);
    float teeth=step(mh-.075,abs(mq.y))*step(abs(fract(uv.x*(5.+mod(st,3.)))-.5),.36)*step(.1,mh);
    c=mix(c,ivory*(1.+.9*kuHF*step(.5,fract(hc*7.+kuHatC*.618))),inm*teeth*d1);
    c=mix(c,kuI0*1.1,inm*exS*kuLine(length((mq-vec2(0.,-mh*.45))*vec2(1.,1.3)),.13,px));
    c=mix(c,cut,kuLine(abs(mo),.022,px));
    // cheeks: a carved spiral, a moon or bars of paint by style; they blush with this cube's band
    vec2 ch=vec2(ax-.6,uv.y+.14);
    float cr=length(ch),ca=atan(ch.y,ch.x);
    float spi=kuLine(abs(fract(cr*9.-ca/TAU)-.5)/9.,.018,px)*step(cr,.13)*step(mod(st,3.),.5);
    float moon=kuLine(cr,.11,px)*(1.-kuLine(length(ch-vec2(.04,.03)),.09,px))*step(.5,mod(st,3.))*step(mod(st,3.),1.5);
    float bars=kuLine(abs(fract(uv.y*9.+.5)-.5)/9.,.022,px)*step(abs(ch.x),.05)*step(abs(ch.y),.14)*step(1.5,mod(st,3.));
    c=mix(c,c2*(1.+1.3*bl),min(spi+moon+bars,1.));
  }else{
    // top: a carved rosette inlaid in the wood, its petals turning with the beat; the heart glows with this cube's band
    float a=atan(uv.y,uv.x)+kuTk*(hc>.5?.39:-.39),n=4.+2.*mod(sp,4.);
    float pr=.62*(.5+.5*abs(cos(a*n*.5))),rim=kuLine(abs(r-.66),.02,px);
    float pet=kuLine(r-pr,0.,px)*step(.2,r);
    // v29: every other petal catches the hats
    c=mix(c,mix(c2,c3*(1.+.7*kuHF),step(.5,fract(a*n/TAU+.25))),pet*.92);
    c=mix(c,cut,kuLine(abs(r-pr),.02,px)*step(.2,r)+rim);
    c=mix(c,c3,kuLine(length(vec2(ax,ay)-.82),.07,px));
#if HD>=1
    // v28: a ring of inlaid shell teeth round the rosette, the ring's tribe colour alternating, catching light on the hats
    {float w=fract(a*16./TAU),tz=(r-.69)/.11,inT=kuLine(tz-(1.-abs(2.*w-1.)),0.,px*9.)*step(0.,tz)*step(r,.82);
     vec3 sh=mix(kuCream,mix(c2,c3,mod(floor(a*16./TAU),2.)),.45)*(1.+.6*uHat);
     c=mix(c,sh,inT*d1);c=mix(c,cut,kuLine(abs(tz-(1.-abs(2.*w-1.)))*.11,.01,px)*step(0.,tz)*step(r,.82)*d1);}
#endif
    float hrt=kuLine(r,.2+.05*kuHF,px);
    c=mix(c,ivory*(.8+1.6*bl+1.2*kuHF)+fc*bo,hrt);
    c=mix(c,cut,kuLine(abs(r-.2),.02,px)+kuLine(abs(fract(r*14.-a*.0)-.5)/14.,.01,px)*step(r,.12)*d1);
  }
  return c;
}

float kuTr=0.;   // distance already travelled before this ray (footprint of reflections)
#if HD>=2
// what a reflection sees: a cube's colour, shading, band glow and ink outline, without the painted art (one inline copy of the
// full surface shader per pass would cost several times the compile for detail nobody can read in a lacquer reflection)
vec3 kuLite(vec3 rd,KuC C,vec2 cell,float tH,vec3 lv,vec3 lw,vec3 lt,out vec3 nh,out float tp){
  vec3 nl=-sign(lw)*step(lt.yzx,lt)*step(lt.zxy,lt),q=(lv+lw*tH)/C.he;
  nh=kuToWorld(nl,C);tp=step(.5,nh.y);
  vec2 qc=(cell+.5)/kuSc;
  vec3 fc=mix(kuCol(kuCA,qc),kuCol(kuCB,qc),kuEase(C.p));
  float hc2=h21(mod(cell,512.)*1.37+.7);fc*=.84+.3*fract(hc2*17.3);
  if(C.sp<0.)fc=mix(fc,kuCream,.45)*1.25;
  vec3 an=abs(nl);vec2 uv=an.x>.5?q.zy:(an.y>.5?q.xz:q.xy);
  float tone=(.4+.6*max(dot(nh,kuL),0.))/(.4+.6*max(kuL.y,.01));
  float cb=max(abs(uv.x),abs(uv.y)),px=(tH+kuTr)*kuPix/(C.he.x*max(abs(dot(nh,rd)),.25));
  vec3 base=fc*min(tone,1.15)*(1.+.35*tp*uO1.x);
  base+=fc*kuLine(abs(cb-.8),.045,px)*(.2+.8*kuBand(C.bx));
  return mix(base,kuInk6,kuLine(1.-cb,max(.065,px*1.1),px)*mix(1.,.45,smoothstep(.15,.45,px)));
}
#endif
#if HD>=5
#define KU_NM 9
#elif HD>=4
#define KU_NM 7
#elif HD>=3
#define KU_NM 5
#elif HD>=2
#define KU_NM 3
#elif HD>=1
#define KU_NM 2
#endif
// v19: the column walk, shared by the camera ray and (at HD>=1) every shadow, occlusion and reflection ray.
#define KU0 min(int(uTime),0)
#if HD>=1
#define KU_MS 640
#else
#define KU_MS 220
#endif
bool kuTrace(vec3 ro,vec3 rd,float tMax,float NF,out KuC C,out vec2 cell,out float tH,out vec3 lv,out vec3 lw,out vec3 lt,out float steps,bool wi,out vec3 li,out vec3 ln,out float ltp,bool mi,bool lt1){
  float t0=0.,t1=tMax;
  bool any=true;
  if(abs(rd.y)>1e-5){float tA=(KU_FLOOR-ro.y)/rd.y,tB=(kuYT-ro.y)/rd.y;t0=max(0.,min(tA,tB));t1=min(max(tA,tB),tMax);if(t1<0.)any=false;}
  else if(ro.y>kuYT)any=false;
  C.cen=vec3(0);C.he=vec3(.3);C.yaw=0.;C.th=0.;C.ax=0.;C.rs=1.;C.p=0.;C.pil=0.;C.bx=0.;C.sel=0.;C.sp=0.;C.mh=0.;C.ms=0.;C.hc=0.;C.tp=0.;
  cell=vec2(0);tH=1e9;steps=0.;lv=vec3(0);lw=vec3(0);lt=vec3(0);li=vec3(0);ln=vec3(0,1,0);ltp=0.;
  bool hit=false;
  // v29 (camera rays): the walk goes out to kuDl, the shore, where a row of cubes is about a pixel tall; the lagoon lies beyond
  // (kuFF 2). Past kuDb the cells carry no per-cube dance, so they are cheap and count a third of a step.
  float hzl=length(rd.xz),tF=1e9,tL=1e9,fb=0.;
  if(mi&&hzl>1e-4){tF=(kuDb+1.)/hzl;tL=kuDl/hzl;fb=60.;}
  bool shore=t1>tL;t1=min(t1,tL);
  float tc=t0;
  if(any&&t1>t0){
    vec3 ps=ro+rd*(t0+1e-4);
    vec2 sg=vec2(rd.x>=0.?1.:-1.,rd.z>=0.?1.:-1.),ia=1./max(abs(rd.xz),vec2(1e-6));
    cell=floor(ps.xz);
    vec2 tM=t0+(cell+max(sg,0.)-ps.xz)*sg*ia;
    // v29: the inverse ray for the axis-aligned boxes (popcorn, residents, posts), once per ray instead of once per box
    vec3 rdE=rd+vec3(1e-7)*step(abs(rd),vec3(1e-7)),iR=1./rdE,aR=abs(iR);
    for(int i=KU0;i<KU_MS;i++){
      if(steps>=NF+fb||tc>=t1)break;
      steps+=mix(1.,.3,step(tF,tc));
      float tn=min(min(tM.x,tM.y),t1);
#ifdef PHONE
      kuRyL=ro.y+rd.y*(rd.y<0.?tn:tc);
#endif
      C=kuCell(cell,lt1);
#ifdef PHONE
      if(C.he.x<0.){
          if(tM.x<tM.y){cell.x+=sg.x;tM.x+=ia.x;}else{cell.y+=sg.y;tM.y+=ia.y;}
        tc=tn;
        continue;
      }
#endif
      // cheap reject: the ray's height over this column against the cube's vertical reach (and any popcorn above it)
      float ya=ro.y+rd.y*tc,yb=ro.y+rd.y*tn,ext=C.he.y+(1.-C.pil)*.5*C.he.x+(HD>=1?.5:0.),up=C.ms>0.?C.mh+C.ms-C.cen.y:ext;
      if(max(ya,yb)>C.cen.y-ext&&min(ya,yb)<C.cen.y+max(ext,up)){
        vec3 v=kuToLocal(ro-C.cen,C),w=kuToLocal(rd,C);
        w+=vec3(1e-7)*step(abs(w),vec3(1e-7));
        vec3 m=1./w,nn=m*v,k=abs(m)*C.he,a1=-nn-k,a2=-nn+k;
        float tN=max(max(a1.x,a1.y),a1.z),tF=min(min(a2.x,a2.y),a2.z);
        if(tN<tF&&tN>0.){tH=tN;lv=v;lw=w;lt=a1;hit=true;}
        if(mi&&C.ms>0.){
          // the popcorn cube is axis aligned and always in this column
          vec3 v2=ro-vec3(C.cen.x,C.mh,C.cen.z),w2=rdE;
          vec3 nn2=iR*v2,k2=aR*C.ms,b1=-nn2-k2,b2=-nn2+k2;
          float t2=max(max(b1.x,b1.y),b1.z),tf2=min(min(b2.x,b2.y),b2.z);
          if(t2<tf2&&t2>0.&&t2<tH){
            tH=t2;lv=v2;lw=w2;lt=b1;hit=true;
            C.cen=vec3(C.cen.x,C.mh,C.cen.z);C.he=vec3(C.ms);C.yaw=0.;C.th=0.;C.rs=1.;C.ax=0.;C.pil=0.;C.sel=1.;C.sp=-1.;
          }
        }
#if HD>=1
        // residents: small cubes standing on the top, each bouncing with its own band. They only exist where they are wider
        // than a couple of pixels and while their cube is not tumbling, so they never shimmer and never float.
        if(mi&&C.sp>=0.&&abs(sin(C.th))<.04&&C.pil<.5&&tc*kuPix<.05){
          float yw=C.yaw,cy2=cos(yw),sy3=sin(yw);
          // v29: the loop bound is the residents' count itself (it was 14 with a break: about a sixth of the Native compile)
          for(int m=KU0;m<KU_NM;m++){
            float mi=float(m),hm=fract(C.hc*7.13+mi*.618),aa=mi*2.39996+C.hc*6.,rr=C.he.x*(.25+.5*fract(mi*.381+hm));
            float sz=C.he.x*(.11+.09*hm),hop=(.5*kuBand(hm)+.9*kuArc((kuHatA-.05*mi)/.35))*sz*3.;
            vec2 oo=vec2(cos(aa),sin(aa))*rr;oo=vec2(oo.x*cy2-oo.y*sy3,oo.x*sy3+oo.y*cy2);
            vec3 ce=vec3(C.cen.x+oo.x,C.tp+sz+hop,C.cen.z+oo.y);
            vec3 v3=ro-ce,w3=rdE,nn3=iR*v3,k3=aR*sz,c1=-nn3-k3,c2=-nn3+k3;
            float t3=max(max(c1.x,c1.y),c1.z),tf3=min(min(c2.x,c2.y),c2.z);
            if(t3<tf3&&t3>0.&&t3<tH){tH=t3;lv=v3;lw=w3;lt=c1;hit=true;C.cen=ce;C.he=vec3(sz);C.yaw=0.;C.th=0.;C.rs=1.;C.ax=0.;C.pil=0.;C.sel=0.;C.sp=-2.;C.ms=hm;}
          }
        }
#endif
#if HD>=2
        if(hit&&wi){li=kuLite(rd,C,cell,tH,lv,lw,lt,ln,ltp);}
#endif
        if(hit)break;
      }
      // v29: the post under the cube, from the floor to the cube's base (axis aligned, so cheap; camera rays only)
      {float pb=C.cen.y-C.he.y;
       if(mi&&C.pil<.5&&pb>KU_FLOOR+.02&&min(ya,yb)<pb){
         vec3 pc=vec3(C.cen.x,(pb+KU_FLOOR)*.5,C.cen.z),ph=vec3(C.he.x*.46,(pb-KU_FLOOR)*.5,C.he.x*.46);
         vec3 v2=ro-pc,w2=rdE,nn2=iR*v2,k2=aR*ph,b1=-nn2-k2,b2=-nn2+k2;
         float t2=max(max(b1.x,b1.y),b1.z),tf2=min(min(b2.x,b2.y),b2.z);
         if(t2<tf2&&t2>0.){tH=t2;lv=v2;lw=w2;lt=b1;hit=true;C.cen=pc;C.he=ph;C.yaw=0.;C.th=0.;C.sp=-3.;}
       }}
      if(hit)break;
      if(tM.x<tM.y){cell.x+=sg.x;tM.x+=ia.x;}else{cell.y+=sg.y;tM.y+=ia.y;}
      tc=tn;
    }
  }
  // v29: how a camera ray that found no cube ended: 0 on the floor, 1 out of steps (the far mosaic), 2 at the shore (the lagoon)
  if(mi&&!hit)kuFF=mix(1.,2.*float(shore),step(t1-1e-3,tc));
  return hit;
}

// shade a hit: the whole character of a cube
vec3 kuSurf(vec3 ro,vec3 rd,KuC C,vec2 cell,float tH,vec3 lv,vec3 lw,vec3 lt,out vec3 nw,out float top){
  vec3 nl=-sign(lw)*step(lt.yzx,lt)*step(lt.zxy,lt),q=(lv+lw*tH)/C.he;
  nw=kuToWorld(nl,C);
  vec2 qc=(cell+.5)/kuSc;
  vec3 cA=kuFcA,cB=kuFcB;
  float pe=kuEase(C.p),hc2=h21(mod(cell,512.)*1.37+.7);
  vec3 fc;
  vec2 rv=C.ax<.5?vec2(C.rs,0.):vec2(0.,C.rs);
  float dn=dot(nl.xz,rv);
  // each cube is one colour at rest; while it rolls, the face coming up turns to the next picture first and the
  // old top last, so the field is fully repainted when it lands
  if(kuRoll<.5||C.pil>.01)fc=mix(cA,cB,pe);
  else fc=mix(cA,cB,nl.y>.5?smoothstep(.55,1.,C.p):(dn<-.5?smoothstep(0.,.3,C.p):pe));
  vec3 an=abs(nl);
  // v18: no two neighbours quite the same tone, and one cube in nine wears a stray ink, so a colour region is a mosaic
  // v29: the per-cube tone and stray inks fade on small cubes (a few pixels wide they read as static)
  float lodv=1.-smoothstep(.3,.6,(tH+kuTr)*kuPix/C.he.x);
  {float iv=fract(hc2*17.3);fc*=.84+.3*mix(.5,iv,lodv);fc=mix(fc,kuP5(floor(fract(hc2*7.7)*5.)),step(fract(hc2*29.1),.11)*.92*lodv);}
  // v20: every snare sends a square ring of swapped colour racing out across the city (each cube inside it shows another of the palette's inks)
  {float sr=max(abs(cell.x+.5),abs(cell.y+.5))/kuSq,e=sr-kuSnA*16.;fc=mix(fc,kuP5(mod(floor(hc2*5.)+2.,5.))*1.12,exp(-e*e*.4)*smoothstep(1.2,.6,kuSnA)*step(kuSnA,1.2));}
  // v19 popcorn is a bright little cube in its parent's colour
  if(C.sp<0.&&C.sp>-2.5)fc=C.sp<-1.5?kuP5(floor(C.ms*5.))*1.15:mix(fc,kuCream,.45)*1.25;
  vec2 uv=an.x>.5?q.zy:(an.y>.5?q.xz:q.xy);
  // tall pillars are drawn as stacks of cubes: an outline every cube height down from the top, darker lower down
  float dTop=(C.he.y-(lv.y+lw.y*tH))/C.he.x,tall=step(C.he.x*1.05,C.he.y)*step(an.y,.5)*C.pil;
  if(tall>.5)uv.y=mod(dTop,2.)-1.;
  // v29: the painted faces and band lights hold on to smaller cubes (they used to melt into flat colour at about 12 px a face)
  float px=(tH+kuTr)*kuPix/(C.he.x*max(abs(dot(nw,rd)),.25)),fd=1.-smoothstep(.12,.36,px);
  float tone=(.4+.6*max(dot(nw,kuL),0.))/(.4+.6*max(kuL.y,.01));tone*=1.+.12*step(.5,nw.y);
  // sides lean toward the palette's ground hue as they turn away from the light
  vec3 base=fc*mix(vec3(1.),normalize(kuGnd+.02)*1.75,.34*(1.-tone))*min(tone,1.15)*mix(1.,.62+.38*exp(-dTop*.15),tall);
  top=step(.5,nw.y);
  float cb=max(abs(uv.x),abs(uv.y));
  // v18: paint the cube's character on it. Fades with the face's footprint, so far cubes stay calm and melt into their colour.
  if(C.sp>=0.){
    float sp=C.sp;
    float fid=an.y>.5?(nl.y>.5?1.:6.):(an.x>.5?(nl.x>.5?2.:5.):(nl.z>.5?3.:4.));
    float ipc=mod(floor(h21(mod(cell,512.)+5.5)*5.)+1.,5.);
    vec3 c2=kuP5(ipc),c3=kuP5(mod(ipc+2.,5.));
    if(length(c2-fc)<.12)c2=kuCream*.9;
    // v20: a tall tower is a stack of different storeys: each floor has its own dice, windows and residents, and every third floor is another kind of cube
    if(tall>.5){float fl=floor(dTop*.5);fid=mod(fid-2.+fl,4.)+2.;if(mod(fl+floor(hc2*3.),3.)<.5)sp=mod(sp+1.+floor(hc2*7.),9.);}
    vec3 ar=kuArt(sp,uv,px,base,fc,c2,c3,kuCream,kuInk6,kuBand(C.bx),kuPopB(C.bx),hc2,fid,cell);
    float fa=1.-smoothstep(.24,.52,px);
    base=mix(base,ar*mix(min(tone,1.),1.,.55+.45*top),fa);
    // a real chamfer just inside the outline, lit from above, and the sides darken toward the floor (contact shade)
    float bev=smoothstep(.80,.88,cb)*(1.-smoothstep(.965,1.,cb));
    base*=1.+.34*bev*fa*(.45+.55*max(dot(nw,kuL),0.));
    // the air band makes every top bevel gleam (highs are a different, chrome channel from the mid twist)
    base+=kuCream*kuLine(abs(cb-.885),.030,px)*top*min(uB2.w,1.5)*.5;
    base*=mix(1.,mix(.8,1.,smoothstep(-.95,.25,uv.y)),(1.-top)*(1.-tall));
  }
  // v29 the carved post under every cube: a shaft in the cube's own ink, deepened, ringed with ink every storey-third and banded
  // in a second ink, with a collar under the cube. The rings are counted from the top, so when the cube jumps the shaft slides
  // up out of its socket in the floor (the cube never floats over nothing)
  float isP=step(C.sp,-2.5);
  if(isP>.5){
    float dy=C.he.y-(lv.y+lw.y*tH),pr=(tH+kuTr)*kuPix;
    base=fc*(.62*min(tone,1.1))*(.55+.45*smoothstep(0.,1.2,2.*C.he.y-dy));
#if HD>=1
    float bi=floor(dy*3.2);base=mix(base,kuP5(mod(floor(hc2*5.)+2.+bi,5.))*.5,.35*mod(bi,2.));
    base=mix(base,mix(kuCream,fc,.4)*.9*min(tone,1.1),kuLine(abs(dy-.06),.035,pr));
#endif
    base=mix(base,kuInk6,kuLine(abs(fract(dy*3.2)-.5)/3.2,.022,pr));
  }
  // light: the kick flashes the tops; every cube glows with its own band, its bevel flashes on that band's onsets,
  // and the chosen pop cubes light up white-hot on their band's hits
  float bl=kuBand(C.bx)*(1.-isP),bo=kuOnB(C.bx)*(1.-isP);fd*=1.-isP;
  // v29: the sub lights the whole city a little (every face), the tops most
  base*=1.+top*.28*uO1.x+(.16+.3*top)*min(uB1.x,1.5)+(.1+.6*top)*bl*bl*min(kuSA,1.);
  base+=fc*kuLine(abs(cb-.8),.045,px)*fd*(.25+.9*bl+.8*bo)*(.4+.6*top);
  float cursor=.5+.5*cos(PI*(uv.x-uv.y)-kuPh*2.+C.bx);
  base+=fc*top*fd*kuLine(abs(cb-.73),.018,px)*pow(cursor,5.)*(.13+.66*bl+.29*bo);
  base=mix(base,kuCream*1.4,C.sel*top*min(bo,1.)*.45*fd);
  // hats: a sparkle cross on a scatter of tops (v12: a new scatter every sixteenth, twice as many, the top glows too)
  float sp2=step(h21(mod(cell,512.)*.71+(kuHatC+floor(kuPh*2.))*.123),.16)*top*max(kuHF,uO2.z);
  base+=kuCream*sp2*kuLine(min(abs(uv.x),abs(uv.y))*(1.+cb*2.),.08,px)*2.5+fc*sp2*.35;
  // v12: and every hat rings the inset bevel of half the cubes (a different half each sixteenth), white-hot in their own colour
  float hb=kuHF*step(.5,fract(h21(mod(cell,512.)*.53+2.1)+(kuHatC+floor(kuPh*2.))*.618));
  base=mix(base,fc*1.9+kuCream*.25,hb*kuLine(abs(cb-.8),.07,px)*fd*.9);
  // v13: hats also glaze the whole top of 40% of the cubes (a new 40% each sixteenth) with a glossy sheen in their own
  // colour; the air band runs a shimmer of light across the tops of the field, as wide as the air is loud
  float hE=max(.6*kuHF,uO2.z)*step(.5,fract(h21(mod(cell,512.)*.37+7.3)+(kuHatC+floor(kuPh*2.))*.382));
  base=mix(base,base*1.35+fc*.4,top*hE*.85);
  float airS=max(uB2.w-.35,0.)*2.4,sw=.5+.5*sin(dot(cell,vec2(.23,.17))*1.3-kuPh*PI*.5);
  base+=(fc*.55+kuCream*.25)*top*airS*sw*sw*sw;
  // ink outline on every cube edge (a pixel wide at least; it greys into the fill when tiny)
  // (small cubes: the outline becomes its average ink over the face, so each face is one clean colour between dark gaps)
  float ow=max(.065,px*1.1),ol=mix(kuLine(1.-cb,ow,px)*mix(1.,.45,smoothstep(.15,.45,px)),.3,smoothstep(.3,.6,px));
  return mix(base,kuInk6,ol*mix(1.,.6,tall));
}

// the ground under a ray that found no cube: a soft shadow from the cube above, a pool of its colour, seams the bass lights
vec3 kuGrd(vec3 ro,vec3 rd,KuC C,vec2 cell,float tg){
  vec3 g=ro+rd*tg;
  vec2 gc=g.xz-floor(g.xz)-.5;
  vec2 dc=g.xz-C.cen.xz;
  float sh=0.;
  if(floor(g.xz)==cell){float hh=C.cen.y-C.he.y-KU_FLOOR,bl=.06+.05*hh,dd=max(abs(dc.x),abs(dc.y));sh=(1.-smoothstep(C.he.x-bl,C.he.x+bl,dd))*(.55/(1.+.12*hh));}
  float gpx=(tg+kuTr)*kuPix/max(abs(rd.y),.08);
  float dot0=kuLine(length(gc),.06,gpx)*(1.-smoothstep(.1,.3,gpx));
  vec3 pool=kuFcA;
  float rg=length(g.xz),rw=kuRing(uP3.y,rg)+kuRing(uP3.z,rg)+kuRing(uP3.w,rg);
  vec2 ga=abs(gc);float seam=kuLine(.5-max(ga.x,ga.y),.03,gpx)*(1.-smoothstep(.12,.4,gpx));
  float inset=kuLine(abs(max(ga.x,ga.y)-.36),.012,gpx)*(1.-smoothstep(.08,.25,gpx));
  // the paving is inlaid: a mitred border on each tile, corner studs, and (closer) a fine diamond grain
  float gd1=kuD1(gpx),edge=max(ga.x,ga.y);
  inset+=gd1*(.6*kuLine(abs(edge-.42),.008,gpx)+kuLine(length(ga-.36),.03,gpx));
#if HD>=1
  {float gd2=kuD2(gpx);vec2 dg=abs(fract(vec2(gc.x+gc.y,gc.x-gc.y)*7.)-.5);
   inset+=gd2*.35*kuLine(abs(max(dg.x,dg.y)-.42),.02,gpx*7.);
#if HD>=2
   inset+=kuD3(gpx)*.3*step(length(fract(g.xz*24.)-.5),.14);
#endif
  }
#endif
  // v20: every paving tile is inlaid with an eight-point star (a square over a lozenge) with an ink rim; alternate stars answer alternate kicks
  float stK=mod(floor(g.x)+floor(g.z),2.),stD=min(max(ga.x,ga.y)-.2,(ga.x+ga.y)*.7071-.2),stF=kuLine(stD,0.,gpx)*gd1,stL=kuLine(abs(stD-.035),.012,gpx)*gd1;
  float stA=exp(-3.*(stK<.5?kuKA:kuKB));
  vec3 star=mix(kuI3,pool,.45)*stF*(.16+.2*stK+.9*stA)+kuCream*stL*(.07+.25*stA);
  vec3 g0=star+(kuGnd*2.7+kuHor*.6+kuI4*.05+kuI1*.5*rw)*(1.+.55*uB1.x)*(1.-sh)+pool*(.16+.5*kuBass*kuBass)*exp(-3.2*dot(dc,dc))*(1.-.4*sh)+pool*.14*inset+kuCream*dot0*(.10+.4*uO1.x)+(kuI2*.22+pool*.25)*seam*(.35+.9*kuBass);
  // v29: every cube's post stands in a carved socket: a contact shadow hugging the post, a collar in the second ink between two
  // ink rims (it fades to its average once it is under a pixel)
  {float pw=.46*kuS*(1.+.2*kuBass),dd=max(ga.x,ga.y)-pw;
   g0*=1.-.7*exp(-max(dd,0.)*14.);
#if HD>=1
   g0=mix(g0,mix(kuI2,pool,.4)*(.5+.6*kuBass),kuLine(abs(dd-.06),.045,gpx)*gd1*.85);
#endif
   g0=mix(g0,kuInk6,kuLine(abs(dd-.11),.012,gpx)*gd1);}
  return g0;
}
#if HD>=1
#if HD>=5
#define KU_NS 36
#define KU_NA 30
#define KU_NB 3
#elif HD>=4
#define KU_NS 20
#define KU_NA 16
#define KU_NB 2
#elif HD>=3
#define KU_NS 10
#define KU_NA 10
#define KU_NB 2
#elif HD>=2
#define KU_NS 10
#define KU_NA 12
#define KU_NB 1
#else
#define KU_NS 7
#define KU_NA 10
#define KU_NB 0
#endif
// sun direction samples, a tight golden-angle disc
vec3 kuJit(float i,float n,float rot){float a=i*2.39996+rot,r=sqrt((i+.5)/n)*.11;vec3 t=normalize(cross(kuL,vec3(.23,.97,.11))),b=cross(kuL,t);return normalize(kuL+(t*cos(a)+b*sin(a))*r);}
// occlusion directions over the hemisphere of n
vec3 kuHem(vec3 n,float i,float c,float rot){float a=i*2.39996+rot,r=sqrt((i+.5)/c);vec3 t=normalize(abs(n.y)<.9?cross(n,vec3(0.,1.,0.)):cross(n,vec3(1.,0.,0.))),b=cross(n,t);return normalize(n*(.35+.65*(1.-r))+(t*cos(a)+b*sin(a))*r);}
#endif
// v28 the painted tropical dusk over the cube world. A gradient from the horizon glow (the palette's warmest ink) through a
// dusk band to the night, a carved sun mask low over the hills, two bands of carved scalloped cloud that step along on the
// beat, shell-inlay stars, and on the horizon two ridges of hills with palm silhouettes and tiki torches whose flames leap
// on the kick. All of it in angles, so it stays put as the camera turns; the sun keeps to the shot.
vec3 kuSkM,kuSkT,kuSun;float kuSunAz,kuSunV,kuSunR;
float kuWrap(float a){return a-TAU*floor(a/TAU+.5);}
vec3 kuSkyG(vec3 rd){
  float v=rd.y;
  // the horizon glow sings with the mids
  vec3 c=mix(kuHor*(1.4+.25*uB1.y+.8*uB1.w),kuHor*.75+kuSkM*.5,smoothstep(0.,.025,v));
  c=mix(c,kuSkM,smoothstep(.015,.09,v));
  c=mix(c,kuSkT,smoothstep(.08,.3,v));
  // the night above glows deep blue-violet with the sub
  c+=(kuSkM*.6+kuI4*.04)*uB1.x*smoothstep(.05,.2,v);
  float da=kuWrap(atan(rd.z,rd.x)-kuSunAz),ds=length(vec2(da,v-kuSunV))*.032/kuSunR;
  // the whole dusk breathes with the sub, and a kick flares the glow round the sun (light only)
  return c*(.75+.5*uB1.x)+kuSun*(.05+.03*uB1.y+.12*uO1.x)*exp(-ds*14.);
}
// v28 the lagoon: past the reach of the column walk the cube world stands in still water that mirrors the dusk; the sun lays
// a broken path of glitter across it that brightens with the bass, and ripple lines drift in on the beat
vec3 kuWat(vec3 rd){
  float dep=max(-rd.y,.001),u=atan(rd.z,rd.x),du=kuWrap(u-kuSunAz),s=1./dep;
  // v28c: dark water. It mirrors only what is lit: the sun's glitter path, the torches and the cloud edges, as crisp lines
  // broken by the ripple crests that roll in toward the shore a step each beat
  // v29: the water breathes with the sub (it is a large part of the far view now)
  vec3 c=kuInk6*1.3+kuSkM*(1.+2.*uB1.x)+kuHor*.4*(1.+uB1.x)*exp(-dep*30.);
  c*=min(1.,.075/max(dot(c,vec3(.2126,.7152,.0722)),1e-4));
  float ph=s*.55+kuTk*.25+.12*sin(u*37.+s*.05)+.06*sin(u*91.-s*.1),pp=.55*kuPix*s*s+.003,fv=clamp(1.3-pp*4.,0.,1.);
  float rip=kuLine(abs(fract(ph)-.5),.07,pp)*fv;
  float path=exp(-abs(du)/(.008+dep*.45))*exp(-dep*4.);
  c+=rip*(kuSkM*.9+kuI2*.02)*(.3+.6*kuBass+1.*uB1.w+1.*uB2.z+1.6*kuHF+2.2*exp(-max(kuSnA,0.)*2.2));
  // every kick sends a bright ring out across the lagoon toward the hills
  float kAg=min(kuKA,kuKB),kr=exp(-pow((s-14.-kAg*70.)/(3.+kAg*8.),2.))*exp(-1.8*kAg)*step(kAg,1.4);
  c+=(kuSkM*2.5+kuSun*.3)*kr*(.4+rip);
  // the torches' reflections: a flickering streak under each, leaping with the kick
  {float cu=u*(110./TAU),hp=h21(vec2(floor(cu),4.2)),tx=(fract(cu)-.5)*TAU/110.;
   c+=vec3(1.,.35,.06)*step(.42,hp)*step(hp,.7)*kuLine(abs(tx),.0006+.0006*min(uKick,1.),kuPix)*exp(-dep*35.)*(.25+1.2*rip)*(1.+1.4*uKick);}
  // the lower cloud band's lit edge, mirrored
  {float dr=u+kuTk*.012,sg=dr*30./TAU,hs=h11(floor(sg)),xe=abs(fract(sg)-.5)/(.33+.14*hs);
   c+=kuSun*.5*step(xe,1.)*kuLine(abs(dep-.03),.00035,kuPix)*(.3+rip)*(1.+.8*uB1.x);}
  return c+kuSun*path*(.015+rip*(.55+.7*kuBass+.6*uB2.z+1.5*uHat));
}
vec3 kuSky(vec3 rd){
  vec3 c=kuSkyG(rd);
  float v=rd.y,u=atan(rd.z,rd.x),px=kuPix,du=kuWrap(u-kuSunAz),kk=min(uKick,1.),snc=exp(-max(kuSnA,0.)*2.2);
  // the carved sunburst: the whole dusk is cut into rays fanning from the sun, two tones with an inlaid double ink line between;
  // the bass lifts every other ray and the kick flashes the rest (light only: the rays never move)
  // the bass swells every other ray of the sunburst (it widens into its neighbour), so the whole fan breathes with the sub
  {vec2 d=vec2(du,v-kuSunV);float ra=atan(d.y,d.x),rl=length(d)*.032/kuSunR,w=fract(ra*12./TAU),ri=step(.42+.4*kuBass,w);
   float fall=1./(1.+rl*1.6);
   c*=mix(1.7,.35+.95*uB1.x,ri)*max(1.+fall*(1.1*(1.-ri)*uB1.x+2.2*ri*kk)+1.4*snc*smoothstep(.04,.12,rl)/(1.+rl*4.),.3);
   // a cap on the sky's light that keeps its hue: loud passages make the rays contrast, never flood the sky
   c*=min(1.,.13/max(dot(c,vec3(.2126,.7152,.0722)),1e-4));
   // v29: after the cap the whole dusk breathes with the sub (the cap used to swallow it on loud passages)
   c*=.78+.6*min(uB1.x,1.5);
   // v29: and the beat reads in it after the cap too: kicks flash the alternate rays, the snare the upper sky, the mids lift it
   c*=1.+.75*kk*ri*fall+.55*snc*smoothstep(.06,.3,v)+.3*min(uB1.w,1.5);
   float bd=min(min(w,1.-w),abs(w-.42-.4*kuBass))*TAU/12.*length(d);
   c=mix(c,kuInk6,kuLine(abs(bd-.0011),.00035,px)*smoothstep(.05,.08,rl)*smoothstep(.26,.14,rl)*.85);}
  // shell-inlay stars: a lozenge of mother-of-pearl in a thin ink rim; they twinkle, and the highs throw out sparkle arms
  {vec2 g=vec2(u*(240./TAU),v*38.),gi=floor(g);float hs=h21(gi+vec2(3.1,7.7)),hs2=h21(gi*1.7+.3);
   vec2 q=(fract(g)-.5-(vec2(hs,hs2)-.5)*.6)/vec2(240./TAU,38.),aq=abs(q);
   float sz=.0017+.0024*hs2,on=step(.7,hs)*smoothstep(.04,.1,v),hi=min(uB2.z+.8*uO2.z,1.5),dm=aq.x+aq.y;
   vec3 sh=mix(kuCream,mix(kuI2,kuI1,hs2),.3+.25*sin(hs*30.+uTime*.7));
   float tw=(.6+.4*sin(uTime*(1.3+2.*hs)+hs*40.))*(1.+1.6*kuHF);
#if HD>=1
   c=mix(c,kuInk6,on*kuLine(dm,sz*1.45,px));
#endif
   c=mix(c,sh*(.45+.5*tw+1.1*hi),on*kuLine(dm,sz,px));
#if HD>=1
   c+=sh*on*hi*.7*kuLine(min(aq.x*6.+aq.y,aq.x+aq.y*6.),sz*(1.4+2.6*hi),px);
#endif
  }
  // the carved sun mask, in the cubes' own flat inks with ink between every part: twelve stepped rays of chevron inlay in two
  // inks (they reach out with the bass and burst on drops, and turn a notch every four beats), shell teeth between them, a
  // rim of shark teeth and a band of shell studs, and inside a carved tiki face: brow band, ringed eyes that the snare opens
  // wide, a wedge nose and a mouth that sings with the mids
  {vec2 d=vec2(du,v-kuSunV)/kuSunR;float r=length(d),spx=px/kuSunR,fpx=spx/.76;
   if(r<2.2){
    float a=atan(d.y,d.x)+floor(kuPh*.25)*.2618+.2618*kuBack(fract(kuPh*.25)/.2);
    float sa=a*12./TAU,wc=abs(fract(sa)-.5)*2.,ri=mod(floor(sa),2.);
    float ext=.3*kuBass+.5*kuArc(kuDA/2.4)+.1*kk,rr=(r-1.04)/(.75+ext);
    float wid=.64-.21*floor(clamp(rr,0.,.999)*3.),inR=step(0.,rr)*step(rr,1.)*step(wc,wid);
    vec3 rc=mix(kuI0,kuI2,ri)*1.6,rc2=mix(rc,kuCream*1.1,.55);
    float cv=rr*7.+wc*2.2,cb=mod(floor(cv),2.);
    vec3 col2=mix(rc,rc2,cb);
    col2=mix(col2,kuInk6,kuLine(abs(fract(cv)-.5)*(.75+ext)/7.,.012,spx)*kuD1(spx*.5));
    float eR=min((wid-wc)*.2618*r,min(rr,1.-rr)*(.75+ext));
    col2=mix(col2,kuInk6,kuLine(eR,.045,spx));
    float tth=step(1.,r)*step(.7,wc)*step((r-1.)/.34,(wc-.7)/.3);
    c=mix(c,kuInk6,kuLine(abs(r-1.04),.04,spx));
    c=mix(c,mix(kuCream*1.2,kuI1*1.4,.4)*(1.+1.2*kk),tth);
    c=mix(c,col2*(1.+.8*kuBass),inR);
    float disc=kuLine(r-1.,0.,spx);
    vec3 sc=kuSun*(.92+.1*sin(r*58.));
    float wt=fract(a*28./TAU),tz=(r-.85)/.15;
    sc=mix(sc,mix(kuInk6,kuI0*1.5,kuLine(tz-1.+abs(2.*wt-1.),0.,spx/.15)),kuLine(.85-r,0.,spx));
    sc=mix(sc,kuI2*1.3,kuLine(abs(r-.805),.045,spx));
    sc=mix(sc,kuCream*1.25,kuLine(length(vec2((fract(a*20./TAU)-.5)*.805*TAU/20.,r-.805)),.028,spx));
    sc=mix(sc,kuInk6,kuLine(abs(r-.76),.018,spx)+kuLine(abs(r-.85),.018,spx)+kuLine(abs(r-1.),.035,spx));
    vec2 m=vec2(abs(d.x),d.y)/.76;
    float by=.36-.4*m.x*m.x,brow=kuLine(abs(m.y-by)-.075,0.,fpx)*kuLine(m.x-.66,0.,fpx);
    sc=mix(sc,kuI0*1.35,brow);sc=mix(sc,kuInk6,kuLine(abs(abs(m.y-by)-.075),.018,spx*1.3)*step(m.x,.66));
    float op=1.+.55*snc;vec2 e=(m-vec2(.32,.12))/vec2(.21,.13*op);float en=length(e);
    float ea=fpx/(.13*op);
    sc=mix(sc,kuInk6,kuLine(en-1.,0.,ea));
    sc=mix(sc,kuCream*1.25,kuLine(en-.8,0.,ea));
    sc=mix(sc,kuI2*(1.4+1.6*uB2.z),kuLine(en-.55,0.,ea));
    sc=mix(sc,kuInk6,kuLine(en-.3,0.,ea));
    sc=mix(sc,kuCream*1.5,kuLine(length(e-vec2(.22,.3)),.12,ea));
    float nose=max(m.x-.07-.3*max(.1-m.y,0.),abs(m.y+.08)-.16);
    sc=mix(sc,kuI0*1.1,kuLine(nose,0.,fpx));sc=mix(sc,kuInk6,kuLine(abs(nose),.02,spx*1.3));
    float mh=.05+.14*kuMid+.09*snc,mo=length(max(abs(vec2(m.x,m.y+.47))-vec2(.36,mh)+.04,0.))-.04;
    sc=mix(sc,kuInk6,kuLine(mo-.03,0.,fpx));
    sc=mix(sc,kuCream*1.2,kuLine(mo,0.,fpx)*step(mh-.035,abs(m.y+.47))*kuLine(abs(fract(m.x*8.)-.5)/8.,.0425,fpx));
    sc=mix(sc,kuI0*1.3,kuLine(mo,0.,fpx)*kuLine(length((vec2(m.x,m.y+.47+mh*.4))*vec2(1.,1.6)),.13,fpx)*step(.08,mh));
#if HD>=1
    // cheek chevrons and chin bars, the cube faces' own marks
    sc=mix(sc,kuI2*1.3,kuLine(abs(fract((m.y+.2)*12.+abs(m.x-.58)*7.)-.5)/12.,.022,spx/.76)*step(abs(m.x-.58),.1)*step(abs(m.y+.2),.13));
    sc=mix(sc,kuI0*1.2,kuLine(abs(fract(m.x*9.)-.5)/9.,.02,spx/.76)*step(abs(m.y+.7),.035)*step(m.x,.3));
#endif
    // the mask's light swells with the sub
    c=mix(c,sc*(.42+1.4*uB1.x),disc);
   }}
  // two bands of stepped carved cloud: each cloud a terraced band, one stripe of inlay per terrace (shark teeth or shell dots),
  // ink between the stripes and a lit rim on every step; the snare flashes the stripes, the highs catch the inlay; the bands
  // step along on the beat, one each way
  for(int k=KU0;k<2;k++){
    float fk=float(k),vk=.03+.058*fk,Ns=30.+8.*fk,dr=u+kuTk*.012*(1.-2.*fk)+fk*.37;
    float sg=dr*Ns/TAU,sb=fract(sg)-.5,hs=h11(floor(sg)+fk*31.),cw=.33+.14*hs,xe=abs(sb)/cw;
    float nS=3.+floor(hs*2.99),Hs=.0085,lv=ceil(clamp((1.-xe)*nS,0.,nS));
    float botE=vk,topE=botE+Hs*lv,dT=topE-v,dB=v-botE;
    float dR=mix(1.,fract((1.-xe)*nS)*cw*TAU/(Ns*nS),step(topE-Hs,v));
    float inC=kuLine(-min(min(dT,dB),dR),0.,px)*step(xe,1.)*smoothstep(1.12*kuSunR,1.32*kuSunR,length(vec2(du,v-kuSunV)));
    float fy=dB/Hs,si=floor(fy),fq=fract(fy),s4=mod(si,4.);
    // the belly stripe catches the sun in the palette's warm ink; the terraces above are carved in deepening dusk tones
    vec3 cc=kuSun*.34+kuI0*.08;
    cc=mix(cc,kuSkM*2.4+kuI1*.02,step(.5,s4));cc=mix(cc,kuSkM*1.7+kuI4*.12,step(1.5,s4));cc=mix(cc,kuSkM*1.3+kuI3*.1,step(2.5,s4));
    // the snare flashes the stripes, the mids lift them, and the sub lights the cloud bellies from the sun below
    cc*=.55*(1.+2.2*snc+.9*uB1.w+uB1.x*(.3+1.2*step(s4,.5)));
    // every terrace carries an inlay: a row of gold shark teeth or a line of shell dots (phones too; they fade before a pixel)
    float tw=fract(dr*150./TAU+.5*si),tri=step(fq/.6,1.-abs(2.*tw-1.))*step(.5,mod(si+1.,2.));
    float dts=kuLine(length(vec2((fract(dr*200./TAU)-.5)*TAU/200.,(fq-.5)*Hs)),.0009,px)*step(.5,mod(si,2.));
    cc=mix(cc,mix(kuSun*.5,kuCream*.6,.4)*(1.+1.2*uB2.y+1.5*uHat),max(tri*kuD1(px*25.),dts)*.85);
    cc=mix(cc,kuInk6,kuLine(min(fq,1.-fq)*Hs,.00035,px)*step(.5,fy));
    cc=mix(cc,kuInk6,kuLine(min(min(dT,dB),dR),.0007,px));
    cc+=kuSun*(.5+.6*uB2.y)*kuLine(abs(dT-.0012),.00035,px);
    c=mix(c,cc,inC);
  }
  // the hills: a far range of stepped pyramids in the haze (their step edges catch the light, brighter with the highs); a near
  // ridge in ink with a carved band of shark teeth, totem poles of stacked heads whose eyes glow, and tiki torches
  {float fr=.008+.004*sin(3.*u+1.3)+.002*sin(7.*u+.4);
   float pc=u*(70./TAU),pq=floor(pc),ph=h11(pq+5.3),x0=abs(fract(pc)-.5)*TAU/70.;
   float hw=.017+.011*ph,Hp=(.01+.012*ph)*step(.3,ph),xe=x0/hw,lvp=ceil(clamp((1.-xe)*5.,0.,5.))/5.;
   float top0=max(fr,fr+Hp*lvp);
   c=mix(c,(mix(kuHor,kuSkM,.55)*.8+kuSun*.04)*(.7+.9*uB1.x+1.8*uB2.z+.8*snc),kuLine(v-top0,0.,px));
   c+=kuSun*(.3+1.2*uB2.z)*kuLine(abs(v-top0),.00045,px);
   float nr=.006+.0035*sin(5.*u+.2)+.002*sin(13.*u+1.7)+.001*sin(37.*u);
   float cu=u*(110./TAU),ci=floor(cu),hp=h21(vec2(ci,4.2)),uc=(ci+.5)*TAU/110.;
   float base=.006+.0035*sin(5.*uc+.2)+.002*sin(13.*uc+1.7)+.001*sin(37.*uc)-.001;
   vec2 pp=vec2((fract(cu)-.5)*TAU/110.,v-base);
   float isP=step(hp,.42),isT=step(.42,hp)*step(hp,.7);
   float sil=kuLine(v-nr,0.,px);
   vec3 hc=(kuInk6*.7+kuSkM*.3)*(1.+1.5*uB1.x);
   float zy=(nr-v)/.0032,zz=fract(u*260./TAU),nt=step(0.,zy)*step(zy,1.)*step(zy,1.-abs(2.*zz-1.));
   hc=mix(hc,(kuSun*.22+kuI0*.05)*(.6+.7*uB1.x),nt);
   hc=mix(hc,kuInk6,kuLine(abs(zy-1.)*.0032,.00035,px));
   // totems: heads stacked .0055 high, each with a flared brow, wings on the top head, two glowing eyes
   float Ht=.016+.012*fract(hp*7.),y=pp.y,sy=fract(y/.0055),tw0=.0021;
   float tid=tw0*(1.+.5*step(.6,sy)*step(sy,.85))*(1.+1.4*step(Ht-.0035,y));
   float tot=isP*kuLine(abs(pp.x)-tid,0.,px)*step(0.,y)*step(y,Ht);
   sil=max(sil,tot);
   sil=max(sil,isT*kuLine(abs(pp.x),.0007,px)*step(0.,y)*step(y,.012));
   c=mix(c,hc,sil);
   c+=kuSun*.35*kuLine(abs(v-nr),.0005,px)*(1.-tot);
   c+=kuSun*.3*tot*kuLine(abs(abs(pp.x)-tid),.0003,px);
   c=mix(c,kuI1*(1.3+1.6*kk)+vec3(.3,.08,0.),tot*kuLine(length(vec2(abs(pp.x)-tw0*.5,(sy-.42)*.0055)),.00055,px)*step(y,Ht-.0035));
   // the torch flame leaps on the kick (light, so it may snap) and licks between kicks
   vec2 fq=pp-vec2(0.,.0125);float hF=.0055*(1.+1.4*uKick+.6*uHat+.25*sin(uTime*11.+ci*3.)),yf=fq.y/hF;
   float wp=.0024*(1.+.5*uKick)*sqrt(max(1.-yf,0.))*smoothstep(-.4,0.,yf);
   float fo=isT*kuLine(abs(fq.x)-wp,0.,px)*step(yf,1.)*step(-.4,yf),fc2=isT*kuLine(abs(fq.x)-wp*.45,0.,px)*step(yf,.55)*step(-.25,yf);
   c=mix(c,vec3(1.,.3,.04)*1.6,fo);
   c=mix(c,vec3(1.,.75,.25)*2.,fc2);
   c+=isT*vec3(1.,.38,.08)*(.12+.25*uKick)*exp(-dot(fq,fq)/.00004);}
  return c;
}

void realm(){
  kuPh=uP3.x;
  kuBass=uM2[0][0];kuLift=uM2[0][1];kuYaw=uM2[0][2];kuS=uM2[1][0];kuSc=uM2[1][2];kuK=uM2[2][0];kuHop=uM2[2][1];
  kuSq=sqrt(kuSc);kuRoll=0.;
  kuAct=floor(uM2[1][0])/1000.;kuS=fract(uM2[1][0]);
  kuSM=mod(uP5.z,4.);kuSA=floor(uP5.z/4.)/100.;
  {vec3 a=floor(uM1[0]*.25),b=floor(uM1[1]*.25);vec2 d=floor(uM1[2].xy*.25);
   kuB0=vec4(uM1[0]-4.*a,uM1[1].x-4.*b.x);kuB1=vec4(uM1[1].yz-4.*b.yz,uM1[2].xy-4.*d);
   kuP0=vec4(a,b.x)/250.;kuP1=vec4(b.yz,d)/250.;}
  // v19 event channels, see kubikFrame for the packing
  {float v=uP4.x;kuFA=mod(v,16.);v=floor(v/16.);kuHatA=mod(v,1024.)/200.;kuHatC=floor(v/1024.);
   v=uP4.y;kuFB=mod(v,16.);v=floor(v/16.);kuSnA=mod(v,1024.)/200.;kuSnC=floor(v/1024.);
   v=uP5.x;kuCA=mod(v,64.);v=floor(v/64.);kuDA=mod(v,1024.)/100.;kuDS=floor(v/1024.);
   v=uP5.y;kuCB=mod(v,64.);v=floor(v/64.);kuKC=mod(v,64.);v=floor(v/64.);kuActI=mod(v,16.);kuPat=floor(v/16.);
   v=uP5.w;kuCT=mod(v,32.);v=floor(v/32.);kuCrA=mod(v,256.)/128.;v=floor(v/256.);kuCr=vec2(floor(v/32.),mod(v,32.))-16.;
   v=uM2[1][1];kuKF=floor(v/1048576.);v-=kuKF*1048576.;kuKA=floor(v/1024.)/200.;kuKB=mod(v,1024.)/200.;
   kuActW=floor(uM1[2][2]/512.)/63.;kuBW=floor(uM2[2][2]/512.)/63.;}
  kuRoll=step(15.5,kuCT);
  // v29: the hats' own envelope (a hat, then a decay over about a quarter beat) for the small hat details
  kuHF=max(uHat,exp(-kuHatA*5.));
  {float p5=mod(kuPat,5.);kuPatV=p5<.5?vec2(1.,1.):(p5<1.5?vec2(0.,1.):(p5<2.5?vec2(1.,0.):(p5<3.5?vec2(.5,.5):vec2(.25,.5))));}
  {float k=floor(kuPh*2.)+kuBack(fract(kuPh*2.)/.5);kuArm=vec2(cos(k*TAU/16.),sin(k*TAU/16.));}
  // the routine's parameters: 1 sequencer, 6 block party, 7 row leaps are the same running leap with different numbers
  {float ai=kuActI;kuLV=mod(kuPat,2.)<.5?vec2(1.,0.):vec2(0.,1.);
   kuLM=16.;kuLR=2.;kuLD=1.7;kuLMir=0.;kuLBl=0.;kuLA=1.2;kuLB=3.8;kuLW=0.;kuWP=0.;kuWS=0.;kuWA=0.;kuWC=0.;kuWG=0.;
   if(ai<1.5){kuLW=step(.5,ai);kuLR=4.;kuLD=2.2;}
   else if(ai<2.5)kuWP=1.;
   else if(ai<3.5)kuWS=1.;
   else if(ai<4.5)kuWA=1.;
   else if(ai<5.5)kuWC=1.;
   else if(ai<6.5){kuLW=1.;kuLBl=1.;kuLA=2.9;kuLB=1.7;}
   else if(ai<7.5){kuLW=1.;kuLMir=1.;kuLD=1.5;kuLA=1.5;kuLB=2.6;}
   else kuWG=1.;}
  // v19: formation waves take a hard step on each beat, so the field punches instead of swaying
  // v23: the whole step, eased over .4 beat with a small overshoot, then the field holds still until the next beat
  // v23: ONE GLOBAL CALM: the clock of all continuous motion (formation waves, cloud bob and tumble, marching stairs) runs at half rate
  kuTk=.5*(floor(kuPh)+kuBack(fract(kuPh)/.4));
  kuMid=kuBand(.45);kuMi=kuPopB(.42);kuAi=kuPopB(.9);kuSu=kuPopB(.05);kuPr=kuPopB(.62);
  float dI=mod(floor(kuCT/4.),4.);
  kuDir=dI<.5?vec2(1.,0.):(dI<1.5?vec2(-1.,0.):(dI<2.5?vec2(0.,1.):vec2(0.,-1.)));
  vec2 p=scr();
  vec3 ro=uP1.xyz,ta=uP2.xyz,fw=normalize(ta-ro),rt=normalize(cross(fw,vec3(0,1,0))),up=cross(rt,fw);
  float cr=cos(uP2.w),sr=sin(uP2.w);
  vec3 rt2=rt*cr+up*sr;up=up*cr-rt*sr;
  vec3 rd=normalize(p.x*rt2+p.y*up+uP1.w*fw);
  kuPix=1./(uRes.y*uP1.w);kuCamY=ro.y;kuRo=ro;
#ifdef PHONE
  // Load the inks and set up the sky after tracing to keep them out of the loop.
#else
  kuPalA=floor(kuCA/8.);
  kuGnd=kuInk(kuPalA,5.);kuInk6=kuInk(kuPalA,6.);kuCream=kuInk(kuPalA,7.);
  kuI0=kuInk(kuPalA,0.);kuI1=kuInk(kuPalA,1.);kuI2=kuInk(kuPalA,2.);kuI3=kuInk(kuPalA,3.);kuI4=kuInk(kuPalA,4.);
  // light from the upper left of the view, so the two visible sides always read as two tones
  // v27: and from behind the camera, so the carved faces on the sides the camera sees are lit
  kuL=normalize(-rt*.5+vec3(0,.9,0)-fw*.6);
  // v27: the dusk takes the palette's bluest deep ink, so the distance is cool and the painted cubes stay warm against it
  // v28: the horizon glows with the palette's warmest ink (the fog of the far field is the same glow, so the world runs into
  // the dusk), the band above takes the palette's deepest cool ink, and the night above that is the ground ink
  {vec3 w0=kuI0,w1=kuI1,w2=kuI2;float s0=w0.r-w0.b,s1=w1.r-w1.b,s2=w2.r-w2.b;
   vec3 hw=s1>s0?w1:w0;hw=s2>max(s0,s1)?w2:hw;
   vec3 cl=kuI4.b-kuI4.g>kuI3.b-kuI3.g?kuI4:kuI3;
   hw*=.085/max(dot(hw,vec3(.2126,.7152,.0722)),.01);
   kuHor=(hw+kuGnd*.5)*(1.+.3*uB1.x);
   kuSkM=mix(hw,cl,.6);kuSkM*=.032/max(dot(kuSkM,vec3(.2126,.7152,.0722)),.005);
   // v29: the night above is a deep dusk violet, never black (the high-sky shots showed a black band)
   kuSkT=kuGnd*.9+cl*.12+kuSkM*.85;
   kuSun=mix(kuI1,kuCream,.3);kuSun*=.85/max(dot(kuSun,vec3(.2126,.7152,.0722)),.05);
   // v29: the sun mask grows with the lens like a real sun (about a seventh of the frame tall in the standard shot, a third
   // or more in the long-lens hero shot) and sits on the horizon, its face clear of the ridge and the totems (a large one rises
   // from behind the skyline); its place across the frame follows the heading, so it drifts as the camera turns and each shot
   // frames it differently; when the shot puts the horizon high it sinks just enough to keep its crown in frame. A kick
   // punches it a touch bigger.
   float foc=uP1.w,pit=asin(clamp(-fw.y,-1.,1.)),Rs=.072*clamp(pow(foc/1.66,.9),.7,3.3),asp=uRes.x/uRes.y;
   float lim=max(.5*asp-1.15*Rs,0.),xs=clamp(.52*sin(atan(fw.z,fw.x)+TAU*uSeed.y),-lim,lim);
   kuSunR=Rs/foc*(1.+.05*exp(-4.*min(kuKA,kuKB)));
   kuSunV=max(min(mix(max(1.15*kuSunR,kuSunR+.032),.85*kuSunR,smoothstep(.11,.18,Rs)),atan((.462-Rs)/foc)-pit),-.5*kuSunR);
   kuSunAz=atan(fw.z,fw.x)+atan(xs*cos(pit)/foc);}
#endif
  float wow=max(max(kuIsPil(kuFA)*step(6.5,kuFA),kuIsPil(kuFB)*step(6.5,kuFB)),max(kuIsCl(kuFA),kuIsCl(kuFB)));
  float pz=pow(kuSc,.75);
  kuYT=(4.8+kuSA*3.6+2.4+wow*10.*(1.+1.4*kuLift))*pz+6.5+5.*kuLift+1.6*kuHop+3.*kuPopB(.3);
  // v19: head room for the leaps; the drop blast only claims it while it flies
  kuYT+=(3.9+5.5*kuActW+.9*kuBW)*pz;
  kuYT=max(kuYT,kuDA<7.9?min(kuYT+22.*pz,ro.y+2.):0.);
  float N=80.+70.*uDetail;
  // v29 the far city: past kuDa the per-cube dance fades (gone by kuDb), and at kuDl (from the
  // camera) the city meets the lagoon (where a row of cubes is about .9 px tall at 540p; not tied to the render size, so the
  // engine's resolution changes never move the shore; at most 140, inside the walk's reach on a diagonal, so a ray always
  // meets the shore before it runs out of steps). Fixed per frame from the camera height and lens, so they never jitter.
  kuFF=0.;kuDa=34.*kuSq+.6*max(ro.y-8.,0.);kuDb=kuDa*1.6+10.;kuDl=min(clamp(sqrt(max(ro.y+1.,1.)*uP1.w*600.),kuDb+20.,900.),140.);
#ifdef PHONE
  // Upper bounds only. The exact height, orientation and intersection still
  // decide every hit. Instrument rows are mutually exclusive, as are routines.
  {vec4 b=max(kuB0,kuB1),bp=max(kuP0,kuP1);
   float bmx=max(max(b.x,b.y),max(b.z,b.w)),ab=abs(kuBass);
   float k=.38*max(kuPeak(kuKA,.07,.8),kuPeak(kuKB,.07,.8)),s=.33*kuPeak(kuSnA,.07,.78);
   float D=.8*pz*(.3*k+max(max(2.3*k,2.7*s),max(2.3*kuMi,max(1.3*kuAi,1.4*kuPr))));
   // Row starts and periods are whole beats. Only the current fractional
   // beat can be in the .8-beat leap. Stairs are accounted for per cell.
   D+=kuActW*pz*(kuLW*(kuLA+kuLB*bmx)*.44*kuBounce(fract(kuPh)/.8)+.42*kuWP*(.55+ab)+kuWA*(.82+1.9*ab)+.53*kuWC*5.*(1.-clamp(kuCrA/.7,0.,1.)));
   D+=kuBW*.9*pz+6.7*pz*step(kuDA,6.01);
   // Half-width is at most .485, squash never increases the height.
   // Include the walk's half-width allowance or the entire popcorn arc,
   // whichever reaches higher, and leave .04 for floating point error.
   float sy=.485*(1.+max(max(.45*k,.65*s),.8*kuMi));
   float pop=(kuHatA<.501&&mod(kuHatC,2.)>.5)?.3*sqrt(pz)+.05+1.05*pz*kuPeak(kuHatA,.1,.4):0.;
   kuPopExtra=max(0.,pop-.2425);
   float pad=.2425+.04,hop=.47*max(kuHop,0.)*step(uP4.w,2.8);
   kuFar=.485+pad+hop;kuStill=sy+pad+hop;kuDM=kuStill+D;
   kuFlM=KU_FLOOR+2.*sy+.25+pad+kuPopExtra;
   // Sample each ring at its crest. For snare rows the envelope bounds the Gaussian.
   float rings=kuRing(uP3.y,mod(uP3.y,64.)*11.*kuSq)+kuRing(uP3.z,mod(uP3.z,64.)*11.*kuSq)+kuRing(uP3.w,mod(uP3.w,64.)*11.*kuSq);
   float sa=mod(uM1[2][2],128.),sb=mod(uM2[2][2],128.);
   kuHM=.52*rings+.54*.75*(smoothstep(.55,.3,sa)+smoothstep(.55,.3,sb))+4.8*max(kuLift,0.)
       +pz*(kuSA*(2.95*bmx*sqrt(bmx)-.65)+.62*max(max(bp.x,bp.y),max(bp.z,bp.w)));}
#endif
  KuC C;vec2 cell;float tH,steps;vec3 lv,lw,lt;
  bool hit=false;
#if HD>=1
  // v28: ONE call site of the column walk for the camera ray and every shadow, occlusion and reflection ray (the second inline
  // copy of the walk was two thirds of the Native compile). Pass 0 is the camera ray; its surface is shaded after the loop, and
  // the light it receives (f0) multiplies that colour. Later surfaces (reflections) bring their own colour from the walk.
  vec3 acc=vec3(0.),Cs=vec3(0.),Nn=vec3(0.,1.,0.),Pp=ro,Vv=rd;
  vec3 F0=vec3(1.);float Tt=1.,vis=0.,ao=0.,kr=0.,lit=0.,rot=HD>=3?fract(dot(gl_FragCoord.xy,vec2(.7549,.5698)))*TAU:0.;
  vec3 shd=mix(vec3(.74),normalize(kuGnd+.02)*1.25,.35);
  int nu=KU0,bn=KU0;
  float NFs=min(N,50.+25.*uDetail),NFr=max(60.,N*.45);
  for(int j=KU0;j<300;j++){
    int ty=3;vec3 dd=rd,org=ro;float tM=1e5,NF=N;
    if(j>0){
      NF=NFs;org=Pp+Nn*.016;
      if(nu>=KU_NS+KU_NA){
        vec3 fsv=mix(shd,vec3(1.),vis/float(KU_NS))*mix(.76,1.,ao/max(float(KU_NA),1.));
        if(bn==0)F0=fsv;else acc+=Tt*Cs*fsv;
        if(bn>=KU_NB||kr<.01)break;
        ty=1;dd=reflect(Vv,Nn);NF=NFr;
      }else if(nu<KU_NS){ty=0;dd=kuJit(float(nu),float(KU_NS),rot);}
      else{ty=2;dd=kuHem(Nn,float(nu-KU_NS),float(KU_NA),rot);tM=2.5;}
    }
    if(ty<3&&ty!=1&&dot(dd,Nn)<=0.){
      // below the surface: this face's own tone already says it is turned from the light, so it counts as unshadowed
      if(ty==0)vis+=1.;else ao+=1.;
      nu++;
    }else{
      KuC Ci;vec2 cei;float tHi,sti;vec3 lvi,lwi,lti,lci,lni;float lpi;
      bool hi=kuTrace(org,dd,tM,NF,Ci,cei,tHi,lvi,lwi,lti,sti,ty==1,lci,lni,lpi,ty==3,ty<3);
      if(ty==3){
        hit=hi;C=Ci;cell=cei;tH=tHi;lv=lvi;lw=lwi;lt=lti;steps=sti;
        float te=-1.,fnn=1.;
        if(hi){Nn=kuToWorld(-sign(lwi)*step(lti.yzx,lti)*step(lti.zxy,lti),Ci);te=tHi;fnn=max(abs(dot(Nn,rd)),.15);kr=step(.5,Nn.y)*(.07+.5*pow(1.-max(dot(Nn,-rd),0.),5.));}
        else if(rd.y<0.){te=(mix(KU_FLOOR,-.2,step(.5,kuFF))-ro.y)/rd.y;fnn=max(abs(rd.y),.15);kr=.16+.6*pow(1.-max(-rd.y,0.),5.);}
        if(!(te>0.&&te*kuPix/fnn<.6))break;
        lit=1.;Pp=ro+rd*te;
      }
      else if(ty==0){vis+=hi?0.:1.;nu++;}
      else if(ty==2){ao+=hi?0.:1.;nu++;}
      else{
#if HD>=2
        Tt*=kr;vis=0.;ao=0.;nu=KU0;bn++;Vv=dd;
        if(hi){Cs=lci;Pp=org+dd*tHi;Nn=lni;kr=lpi*(.07+.5*pow(1.-max(dot(lni,-dd),0.),5.));}
        else if(dd.y<0.){float tg=(KU_FLOOR-org.y)/dd.y;Cs=kuGnd*2.7+kuCol(kuCA,(cei+.5)/kuSc)*.22;Pp=org+dd*tg;Nn=vec3(0.,1.,0.);kr=.16+.6*pow(1.-max(-dd.y,0.),5.);}
        else{Cs=kuSkyG(dd);nu=KU_NS+KU_NA;kr=0.;vis=float(KU_NS);ao=float(KU_NA);}
#endif
      }
    }
  }
#else
  {vec3 u1,u2;float u3;hit=kuTrace(ro,rd,1e5,N,C,cell,tH,lv,lw,lt,steps,false,u1,u2,u3,true,false);}
#endif
#ifdef PHONE
  float tEnd=-1.,fn=1.,wat=0.,tq=0.,wW=0.;
  if(!hit&&rd.y<0.){tq=(mix(KU_FLOOR,-.2,step(.5,kuFF))-ro.y)/rd.y;wW=step(1.5,kuFF);}
  kuPalA=floor(kuCA/8.);
  kuGnd=kuInk(kuPalA,5.);kuInk6=kuInk(kuPalA,6.);kuCream=kuInk(kuPalA,7.);
  kuI0=kuInk(kuPalA,0.);kuI1=kuInk(kuPalA,1.);kuI2=kuInk(kuPalA,2.);kuI3=kuInk(kuPalA,3.);kuI4=kuInk(kuPalA,4.);
  kuL=normalize(-rt*.5+vec3(0,.9,0)-fw*.6);
  {vec3 w0=kuI0,w1=kuI1,w2=kuI2;float s0=w0.r-w0.b,s1=w1.r-w1.b,s2=w2.r-w2.b;
   vec3 hw=s1>s0?w1:w0;hw=s2>max(s0,s1)?w2:hw;
   vec3 cl=kuI4.b-kuI4.g>kuI3.b-kuI3.g?kuI4:kuI3;
   hw*=.085/max(dot(hw,vec3(.2126,.7152,.0722)),.01);
   kuHor=(hw+kuGnd*.5)*(1.+.3*uB1.x);
   kuSkM=mix(hw,cl,.6);kuSkM*=.032/max(dot(kuSkM,vec3(.2126,.7152,.0722)),.005);
   kuSkT=kuGnd*.9+cl*.12+kuSkM*.85;
   kuSun=mix(kuI1,kuCream,.3);kuSun*=.85/max(dot(kuSun,vec3(.2126,.7152,.0722)),.05);
   float foc=uP1.w,pit=asin(clamp(-fw.y,-1.,1.)),Rs=.072*clamp(pow(foc/1.66,.9),.7,3.3),asp=uRes.x/uRes.y;
   float lim=max(.5*asp-1.15*Rs,0.),xs=clamp(.52*sin(atan(fw.z,fw.x)+TAU*uSeed.y),-lim,lim);
   kuSunR=Rs/foc*(1.+.05*exp(-4.*min(kuKA,kuKB)));
   kuSunV=max(min(mix(max(1.15*kuSunR,kuSunR+.032),.85*kuSunR,smoothstep(.11,.18,Rs)),atan((.462-Rs)/foc)-pit),-.5*kuSunR);
   kuSunAz=atan(fw.z,fw.x)+atan(xs*cos(pit)/foc);}
  vec3 col=kuHor,wcol=kuHor;
  if(wW>0.)wcol=kuWat(rd);
  {vec2 pc=hit?cell:floor((ro+rd*tq).xz);
   vec2 im=kuImg2(vec2(mod(kuCA,8.),mod(kuCB,8.)),(pc+.5)/kuSc);kuFcA=kuInk(floor(kuCA/8.),im.x);kuFcB=kuInk(floor(kuCB/8.),im.y);}
#else
  vec3 col=kuHor,wcol=kuHor;
  // v29: how a ray that found no cube ends (kuFF from the walk): on the floor; past the shore (rows of cubes finer than a
  // pixel there) in the lagoon, which carries its own detail at any distance (ripple lines, the sun's path, torch streaks);
  // or, out of steps (very tall formations, builds), on the city's mean surface drawn as its own averaged colour
  float tEnd=-1.,fn=1.,wat=0.,tq=0.,wW=0.;
  if(!hit&&rd.y<0.){tq=(mix(KU_FLOOR,-.2,step(.5,kuFF))-ro.y)/rd.y;wW=step(1.5,kuFF);}
  if(wW>0.)wcol=kuWat(rd);
  {vec2 pc=hit?cell:floor((ro+rd*tq).xz);
   vec2 im=kuImg2(vec2(mod(kuCA,8.),mod(kuCB,8.)),(pc+.5)/kuSc);kuFcA=kuInk(floor(kuCA/8.),im.x);kuFcB=kuInk(floor(kuCB/8.),im.y);}
#endif
  vec3 nw=vec3(0.,1.,0.);float top=1.;
  if(hit){
    col=kuSurf(ro,rd,C,cell,tH,lv,lw,lt,nw,top);
    tEnd=tH;fn=max(abs(dot(nw,rd)),.15);
  }else if(rd.y<0.&&kuFF>.5){
    // the walk ran out of steps: the ray meets the field's mean surface
    col=kuHor;cell=floor((ro+rd*tq).xz);wat=1.;
    tEnd=tq;fn=max(abs(rd.y),.15);
  }else if(rd.y<0.){
    col=kuGrd(ro,rd,C,cell,tq);
    tEnd=tq;fn=max(abs(rd.y),.15);
  }else{
    col=kuSky(rd);
  }
#if HD>=1
  if(lit>.5)col=col*F0+acc;
#endif
  if(tEnd>0.){
    float fp=tEnd*kuPix/fn,hd=tEnd*length(rd.xz);
    vec2 fcl=hit?cell:floor((ro+rd*tEnd).xz);
    // v29: cubes under two pixels average into their own colour (the per-cube tone fades out first, so it never sparkles), with
    // the ink seams between them until those are finer than a pixel; where the walk ran out (rare) the city's mean surface
    vec3 mos=mix(kuFcA,kuGnd,.22)*(1.01+.42*(fract(h21(mod(fcl,512.)*1.37+.7)*17.3)-.5)*(1.-smoothstep(.3,1.2,fp)))*(1.+.35*uO1.x);
    {vec2 gq=abs(fract((ro+rd*tEnd).xz)-.5);mos*=1.-.6*kuLine(.5-max(gq.x,gq.y),.1,fp*1.5)*(1.-smoothstep(.3,.8,fp));}
    col=mix(col,mos,max(smoothstep(.55,1.3,fp),wat));
    // v29: the music runs through the far city as travelling light, never as single cells blinking: the bass swell's crest (the
    // same one that lifts the cubes) rolls out to the shore and every kick sends a bright crest racing after it
    float kAg=min(kuKA,kuKB),fzL=smoothstep(kuDa*.4,kuDb,hd);
    col*=1.+fzL*(1.6*exp(-pow((hd-(20.+kAg*240.)*kuSq)/(26.*kuSq),2.))*exp(-1.5*kAg)*step(kAg,1.5)+.7*kuBass*kuPulse(kuPh*.5-hd*.0045/kuSq));
    // dusk: the distance takes on the horizon's glow (a coloured haze, never a pale one, and light); the haze thins on the kick
    // and with the bass, so the beat opens up the distance; it is dark ink in silence and deepens into violet with the bass
    col=mix(col,mix(mix(kuInk6*1.8+kuSkM*.7,kuSkM*2.3+kuI4*.05,min(uB1.y*1.2,1.)),kuHor*.9,exp(-abs(rd.y)*160.))*min(.65+1.1*uB1.y+.35*uB1.w,1.6)+col*.45,(1.-exp(-max(tEnd-35.*kuSq,0.)*.007/kuSq))*.3*smoothstep(.9,.3,abs(rd.y))*(1.-.7*min(uKick,1.)));
    col=mix(col,wcol,wW);
  }
  // a touch more chroma before the tone map keeps the inks as saturated as the flat colours they are
  col=max(mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,1.32),0.)*(1.62+.35*uDrop);
  fragColor=vec4(kuHueRot(max(col,0.)),0.);
}
`;
