const R_KAMI = `
// Four paper families per row, seven inks per palette.
const vec4 KPL[42]=vec4[42](
  vec4(16737070.,2179974.,5755569.,8473566.),vec4(16754015.,2326125.,1535841.,13283578.),vec4(16774113.,16737568.,16511196.,13215226.),
  vec4(16629152.,14170657.,12574158.,9989355.),vec4(16773848.,16508099.,16773848.,16773860.),vec4(2827368.,1645646.,2698094.,3022191.),vec4(16398624.,4444073.,11241713.,16746283.),
  vec4(16607130.,3550072.,2080460.,3751595.),vec4(16756681.,8337815.,1335681.,9938941.),vec4(16774135.,16757028.,16774886.,10204927.),
  vec4(16299468.,15559708.,12314088.,6387439.),vec4(16773848.,16773322.,16773848.,16773622.),vec4(3415636.,1839942.,2175077.,1776996.),vec4(16134506.,16738473.,16746677.,16761143.),
  vec4(16757785.,1132190.,16738464.,637050.),vec4(16769131.,2518247.,13841274.,9696454.),vec4(16777203.,16732961.,16774120.,13828072.),
  vec4(16636311.,15348506.,16761814.,7789999.),vec4(16773848.,16771275.,16773848.,16777200.),vec4(3940445.,533601.,5118306.,609599.),vec4(16732974.,16765476.,2806271.,16746012.),
  vec4(230281.,4267101.,15773498.,13580654.),vec4(3389609.,7415412.,11560977.,16684472.),vec4(15794168.,16746029.,16775139.,16760792.),
  vec4(10018000.,14700579.,16177057.,15492249.),vec4(16773848.,16770492.,16773848.,16773617.),vec4(470845.,1771822.,3941662.,5181233.),vec4(16737617.,3205306.,9525238.,3071446.),
  vec4(5487615.,16733819.,10914047.,3136946.),vec4(12708351.,16751280.,14141183.,10549729.),vec4(16773848.,16767285.,16774399.,15728632.),
  vec4(13427711.,16555798.,14864895.,9824975.),vec4(16773848.,16774865.,16773848.,16773848.),vec4(2371443.,7474498.,3874955.,545354.),vec4(16738473.,6965247.,16756263.,16733819.),
  vec4(16075807.,1261877.,16367932.,6236021.),vec4(16748110.,2457174.,13732123.,10969792.),vec4(16773338.,16750363.,16774879.,14394871.),
  vec4(16429703.,15097373.,15651740.,10774231.),vec4(16773848.,16771264.,16773848.,16773076.),vec4(4068914.,796448.,5122331.,2886714.),vec4(16765220.,16732974.,3515239.,16746029.));

const vec4 KMS[68]=vec4[68](vec4(8424602.,9217247.,9211148.,262400.),vec4(6584880.,7080197.,8421377.,459008.),vec4(6195800.,8132770.,5932052.,131584.),vec4(5146786.,8813726.,8421376.,8.),vec4(5146786.,8813164.,8421376.,8.),vec4(9733840.,11413528.,9995545.,66048.),vec4(14004788.,2654336.,9995546.,328192.),vec4(14333660.,11400879.,9995544.,459776.),vec4(13744398.,950400.,9995546.,459776.),vec4(6327442.,9195236.,8031492.,196608.),vec4(9604174.,14977742.,8031492.,196608.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(10779824.,4988428.,10779657.,262400.),vec4(5799482.,5382668.,5799441.,262400.),vec4(3447724.,4511360.,5410326.,131072.),vec4(1746504.,3462784.,5410358.,524800.),vec4(8161224.,5801088.,8421378.,0.),vec4(10780760.,5275776.,8421378.,66048.),vec4(5667920.,3965056.,5931022.,196608.),vec4(5667888.,5512204.,5931021.,196608.),vec4(11041996.,5381132.,11041797.,196608.),vec4(11443902.,10793680.,11179032.,393478.),vec4(12362448.,10537428.,11179032.,393222.),vec4(12691148.,10864838.,11179032.,590336.),vec4(11053804.,9222264.,11179032.,327700.),vec4(12357618.,9222258.,11179064.,459276.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(11707038.,14556180.,11704857.,393472.),vec4(10385578.,5645848.,10385417.,262400.),vec4(6718616.,8421504.,8421378.,131072.),vec4(9210000.,6326400.,8421378.,0.),vec4(10912324.,4751488.,8421378.,66048.),vec4(6451242.,6435360.,6451213.,262400.),vec4(4297260.,2916480.,8421378.,524800.),vec4(10648250.,5776920.,10648069.,196608.),vec4(12622436.,4749184.,11704858.,328192.),vec4(12363442.,14949908.,11704857.,393728.),vec4(12365491.,14487049.,11704857.,590848.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(6983826.,9459936.,8425484.,262400.),vec4(6063644.,10100336.,5669908.,131328.),vec4(3835164.,9510264.,5669908.,524800.),vec4(8160184.,5800064.,8421378.,0.),vec4(10258260.,4748416.,8421378.,66560.),vec4(10390198.,10102816.,10783769.,66048.),vec4(12492608.,3440768.,10783770.,328192.),vec4(13279947.,10083740.,10783768.,459776.),vec4(6459286.,9389282.,8425476.,196608.),vec4(9867076.,14841574.,8425476.,196864.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.),vec4(0.,0.,3.,0.));

// KMS: 16 part rows per animal (crane, fox, hare, dove); the dove rows were rebuilt on 26 Nov (before that the dove drew nothing)
// KAMI 9: a papercraft procession. Origami cranes, foxes, hares and doves stream through diagonal paper bands
// (each band a strip of coloured paper laid over the one above it, with a scalloped deckle edge that pulses with that
// band's slice of the spectrum). Every animal is folded paper: angular parts split into fan facets, each lit by its
// own tilt (light / shadow per facet), with ink creases; facets hold flower mosaics, feather veins and smaller animals
// (animals inside animals); heads stay smooth cream with a face.
// Bands: crane = highs/air (wing flaps), fox = mids (gallop), hare = kick + low-mids (hop), dove = bass (swell, beat).
// uP1 [trav, mt, kick env, snare fold wave]      uP2 [route A, route B, wipe, palette blend]
// uP3 [palette A, palette B, build, snare lift]  uP4 [event+progress, hero progress, hero type, burst progress]
// uP5 band travel per type (crane, fox, hare, dove)
// uM1 [phase crane, fox, hare | dove, env crane, env fox | env hare, env dove, fold]
// uM2 [hop height, sparkle spin, type shift | direction, hat twinkle, confetti | flip, mandala, unfold]
const vec3 KMINK=vec3(.010,.008,.030);
// v20 detail scale: close-up ornament appears by pixel footprint; Native and up resolve it sooner (KZ, KY, KW widen the gates)
#if HD>=1
#define KZ 2.
#define KY 1.5
#define KW 4.
#else
#define KZ 1.
#define KY 1.
#define KW 1.
#endif
vec2 kmF6(vec2 p){p=abs(p);const vec2 k=vec2(-.8660254,.5);p-=2.*min(dot(k,p),0.)*k;return p;}
vec4 kmH(vec2 id,float s){return fract(sin(vec4(dot(id,vec2(127.1,311.7)),dot(id,vec2(269.5,183.3)),dot(id,vec2(419.2,371.9)),dot(id,vec2(113.5,271.9)))+s*7.31)*43758.545);}
int kmPid=0;
// palette colour; near-white paper (creams) is lifted into HDR so it reaches the screen as warm cream, not grey
vec3 kmP(float b,float k){vec4 row=KPL[kmPid*7+int(k)];
  int v=int(dot(row,vec4(equal(vec4(b),vec4(0.,1.,2.,3.)))));vec3 c=vec3(ivec3(v>>16,v>>8,v)&255)*(.97/255.);
  return c*(1.+1.1*smoothstep(.55,.92,min(min(c.r,c.g),c.b)));}
vec4 kmOh(float t){return vec4(equal(vec4(t),vec4(0.,1.,2.,3.)));}
float kmA(float d,float e){return clamp(.5-d/e,0.,1.);}
float kmBloom(vec2 p,float r){p=abs(p);const vec2 k=vec2(-.8660254,.5);p-=2.*min(dot(k,p),0.)*k;return length(p-vec2(0.,r*.6))-r*.42;}
float kmLeaf(vec2 p,float r,float d){p=abs(p);float b=sqrt(r*r-d*d);return ((p.y-b)*d>p.x*b)?length(p-vec2(0.,b)):length(p-vec2(-d,0.))-r;}
// gait tables per type: group amplitudes (near limb / wing, far limb / wing, tail, head), phase offsets, frequency
const mat4 KGA=mat4(.62,.55,.12,.10,.62,.62,.22,.07,.55,-.70,.12,.20,.66,.55,.16,.08);
const mat4 KGO=mat4(0.,.08,.2,.35,0.,.38,.13,0.,0.,0.,.1,.17,0.,.05,.18,0.);
const mat4 KGF=mat4(1.,1.,1.,1.,1.,1.,1.,2.,1.,1.,1.,1.,1.,1.,1.,2.);
float kmTri(vec2 p,vec2 p0,vec2 p1,vec2 p2){
  vec2 e0=p1-p0,e1=p2-p1,e2=p0-p2,v0=p-p0,v1=p-p1,v2=p-p2;
  vec2 q0=v0-e0*clamp(dot(v0,e0)/max(dot(e0,e0),1e-9),0.,1.);
  vec2 q1=v1-e1*clamp(dot(v1,e1)/max(dot(e1,e1),1e-9),0.,1.);
  vec2 q2=v2-e2*clamp(dot(v2,e2)/max(dot(e2,e2),1e-9),0.,1.);
  float s=step(0.,e0.x*e2.y-e0.y*e2.x)*2.-1.;
  vec2 d=min(min(vec2(dot(q0,q0),s*(v0.x*e0.y-v0.y*e0.x)),vec2(dot(q1,q1),s*(v1.x*e1.y-v1.y*e1.x))),vec2(dot(q2,q2),s*(v2.x*e2.y-v2.y*e2.x)));
  return -sqrt(d.x)*(step(0.,d.y)*2.-1.);
}
float kmEl(vec2 p,vec2 r){float k0=length(p/r),k1=length(p/(r*r));return k0*(k0-1.)/max(k1,1e-5);}
// folded-paper body: a hexagon pointed along x (front / back tips, flat top and belly) in the part's ellipse frame
float kmHex(vec2 p){const vec3 k=vec3(-.8660254,.5,.5773503);p=abs(p);p-=2.*min(dot(k.xy,p),0.)*k.xy;p-=vec2(clamp(p.x,-k.z*.88,k.z*.88),.88);return length(p)*sign(p.y);}
// tapered capsule from a (radius ra) to b (radius rb)
float kmCap(vec2 p,vec2 a,vec2 b,float ra,float rb){
  vec2 ax=b-a;float h=max(length(ax),1e-4);ax/=h;p-=a;p=vec2(abs(dot(p,vec2(-ax.y,ax.x))),dot(p,ax));
  float bb=(ra-rb)/h,aa=sqrt(max(1.-bb*bb,0.)),k=dot(p,vec2(-bb,aa));
  return mix(mix(dot(p,vec2(aa,bb))-ra,length(p-vec2(0.,h))-rb,step(aa*h,k)),length(p)-ra,step(k,0.));
}
// painter accumulation: x union distance, y top part, w its tone; tc = part centre, part-local pixel
void kmPut(inout vec4 r,inout vec4 tc,float d,float id,float tone,vec2 cen,vec2 lq){if(d<0.){r.yzw=vec3(id,-d,tone);tc=vec4(cen,lq);}r.x=min(r.x,d);}
// one origami animal (0 crane, 1 fox, 2 hare, 3 dove), facing +x, about 2.2 x 1.6 units, from a few clean shapes:
// paper parts are angular (triangles, tapered capsules, hexagon bodies), the head is a smooth cream oval.
// Parts: 0 body, 1 chest / neck, 2 tail / haunch, 3 near limb or wing, 4 far limb or wing, 5 head, 6 ear,
// 7 muzzle / beak / legs, 8 tail tip, 9 inner ear. Returns x union distance, y part, w tone (0 main, 1 shade,
// 2 cream, 3 dark, 4 accent).
#ifdef PHONE
// Each bit is one KMS row, in painter order. Test four swept boxes at a
// time, using -minX, -minY, maxX, maxY. Each box covers the joint arc
// from -angles to +angles (endpoints and axis extrema), rounded out to
// hundredths after adding the edge width and .004 slack. For capsules
// allow at least .112 radius, for hexagons use 1.02 times the larger
// radius. Stretch the AA / shadow margin by the axis ratio on scaled parts.
// The fox's clipped tip and muzzle use their parents' boxes. Keep these
// bounds in sync with KMS. Outside the stored gait range test every row.
int kmBits(vec2 q,vec4 left,vec4 bottom,vec4 right,vec4 top,vec4 pad){
  vec4 misses=max(max(-q.x-left,-q.y-bottom),max(q.x-right,q.y-top));
  return int(dot(step(misses,pad),vec4(1.,2.,4.,8.)));
}
int kmParts(vec2 q,int ty,vec4 ga,float pw,float reach){
  int mask=0,full;vec4 angles;
  if(ty==0){ // crane
    angles=vec4(.96,.86,.19,.16);full=2047;
    mask|=kmBits(q,vec4(.35,.92,1.09,.53),vec4(-.01,.32,.05,-.03),vec4(.91,-.16,-.32,.37),vec4(.99,.06,.47,.33),vec4(reach));
    mask|=kmBits(q,vec4(.53,-.08,-.63,-.80),vec4(.23,.07,-.26,-.31),vec4(.37,.98,1.06,1.24),vec4(.11,.66,.73,.65),reach*vec4(1.00,1.00,1.30,1.00))<<4;
    mask|=kmBits(q,vec4(-.68,1.03,1.03,-99.),vec4(-.43,.10,.08,-99.),vec4(.93,.41,.57,-99.),vec4(.70,1.11,1.11,-99.),vec4(reach))<<8;
  }else if(ty==1){ // fox
    angles=vec4(.86,.86,.31,.10);full=8191;
    mask|=kmBits(q,vec4(1.05,1.23,1.23,.56),vec4(.67,.28,.28,.45),vec4(-.14,-.26,-.26,.48),vec4(.10,.80,.80,.59),reach*vec4(1.00,2.53,2.53,2.28));
    mask|=kmBits(q,vec4(-.13,.65,1.11,-.20),vec4(.23,.27,.73,.71),vec4(.59,-.16,-.20,1.07),vec4(.23,.22,.15,.08),reach*vec4(1.11,1.34,1.00,1.00))<<4;
    mask|=kmBits(q,vec4(-.42,-.56,-.62,-.32),vec4(-.27,-.26,-.33,.15),vec4(.66,.83,.78,1.14),vec4(.83,.89,.74,.48),vec4(reach))<<8;
    mask|=(mask&2048)<<1;
  }else if(ty==2){ // hare
    angles=vec4(.56,.71,.13,.21);full=1023;
    mask|=kmBits(q,vec4(-.10,.66,.26,-.19),vec4(.56,.36,.30,.17),vec4(.70,.14,.50,.57),vec4(.04,.44,.46,.21),reach*vec4(1.00,1.19,1.50,1.06));
    mask|=kmBits(q,vec4(1.01,.75,-.22,-.37),vec4(.77,-.06,.60,.03),vec4(-.17,-.51,.84,.90),vec4(.23,.30,.06,.55),reach*vec4(1.00,1.00,1.00,1.39))<<4;
    mask|=kmBits(q,vec4(-.22,-.25,-99.,-99.),vec4(-.24,-.31,-99.,-99.),vec4(.78,.77,-99.,-99.),vec4(1.12,1.05,-99.,-99.),vec4(reach))<<8;
  }else{ // dove
    angles=vec4(1.06,.90,.26,.14);full=1023;
    mask|=kmBits(q,vec4(.88,1.05,1.02,.52),vec4(.02,.31,.23,.45),vec4(.39,-.35,-.68,.44),vec4(1.06,.41,.32,.51),reach*vec4(1.00,1.00,1.00,2.10));
    mask|=kmBits(q,vec4(-.06,-.18,-.42,-.70),vec4(.15,.03,-.10,-.19),vec4(.50,.68,.82,.96),vec4(.29,.40,.52,.40),reach*vec4(1.17,1.00,1.24,1.00))<<4;
    mask|=kmBits(q,vec4(1.03,1.03,-99.,-99.),vec4(.12,.05,-99.,-99.),vec4(.43,.71,-99.,-99.),vec4(1.19,1.19,-99.,-99.),vec4(reach))<<8;
  }
  return (any(greaterThan(abs(ga),angles))||pw>.112)?full:mask;
}
vec4 kmAnim(vec2 q,int ty,vec4 ga,float pw,out vec4 tc,float reach){
  vec4 r=vec4(1e3,-1.,0.,0.);tc=vec4(0.,0.,q);
  // Both the cutout and its shadow use these four joints. Select a
  // sine/cosine pair instead of branching between seven matrices per part.
  vec4 jointC=cos(ga)-1.,jointS=sin(ga);
  float dp=1e3;
  int bits=kmParts(q,ty,ga,pw,reach);
  // Consume the lowest bit first. A single set bit is an exact power of
  // two, so its float exponent gives the part index without a search.
  for(int j=0;bits!=0 && j<13;j++){
    int k=(floatBitsToInt(float(bits & -bits))>>23)-127;
    bits&=bits-1;
#else
vec4 kmAnim(vec2 q,int ty,vec4 ga,float pw,out vec4 tc,float mx){
  vec4 r=vec4(1e3,-1.,0.,0.);tc=vec4(0.,0.,q);
  // Both the cutout and its shadow use these four joints. Select a
  // sine/cosine pair instead of branching between seven matrices per part.
  vec4 jointC=cos(ga)-1.,jointS=sin(ga);
  float dp=1e3;int n=16+int(min(uZoom,0.))+int(min(1.,mx));
  for(int k=0;k<n;k++){
#endif
    vec4 P=KMS[ty*16+k];
    ivec3 i0=ivec3(int(P.x))>>ivec3(16,8,0)&255,i1=ivec3(int(P.y))>>ivec3(16,8,0)&255,i2=ivec3(int(P.z))>>ivec3(16,8,0)&255,i3=ivec3(int(P.w))>>ivec3(16,8,0)&255;
    int st=i2.z&3,gr=(i2.z>>2)&7;if(st==3)break;
    vec2 A=vec2(i0.xy-128)*.01,B=vec2(ivec2(i0.z,i1.x)-128)*.01,C=vec2(i1.yz-128)*.01,pv=vec2(i2.xy-128)*.01;
    vec4 joint=step(abs(vec4(1.5,3.5,5.,6.)-float(gr)),vec4(.5));
    float co=1.+dot(jointC,joint),si=dot(jointS,joint)*(2.*float(gr==2||gr==4)-1.);
    mat2 M=mat2(co,si,-si,co);
    vec2 lq=pv+M*(q-pv),cen=A;float d;
    if(st==0){d=kmTri(lq,A,B,C);cen=(A+B+C)/3.;}
    else if(st==1){d=kmCap(lq,A,B,max(float(i1.y)*.0025,pw),max(float(i1.z)*.0025,pw*.85));cen=(A+B)*.5;}
    else{vec2 e=rot(-C.x*PI)*(lq-A),rr=vec2(ivec2(i0.z,i1.x))*.0025;d=i3.x==5?kmEl(e,rr):kmHex(e/rr)*min(rr.x,rr.y);}
    d-=float(i3.z)*.0025;d=mix(d,max(d,dp),float((i2.z>>5)&1));dp=d;
    kmPut(r,tc,d,float(i3.x),float(i3.y),cen,lq);
  }
  return r;
}
// band coordinates for route rid (0 diagonal, 1 river, 2 twin vortex, 3 spiral, 4 rings, 5 sunburst), variant vs.
// returns (u along, v across, J = band units per world unit), all in band widths
// (Dec 5) the chevron (bands bending down to the centre and back up in a V) is gone; route 2 is a twin vortex: a double
// spiral whose bands stream out of one eye and wind into the other. Spirals wind either way (mirrored by the variant).
// kmNM: slots and bands per turn of a centred route (whole numbers keep every spiral seamless)
vec2 kmNM(float rid,float vs){
  float f=step(.5,fract(vs*2.9)),Nc=mix(mix(3.,8.,step(3.5,rid)),0.,step(4.5,rid))+f*mix(1.,2.,step(3.5,rid))*step(rid,4.5);
  float mc=mix(1.,3.,step(4.5,rid))*(1.-step(3.5,rid)*step(rid,4.5));
  Nc=mix(Nc,2.+f,step(1.5,rid)*step(rid,2.5));                     // twin vortex: 2 or 3 slots a turn
  mc+=step(2.5,rid)*step(rid,3.5)*step(.55,fract(vs*4.7));            // spiral: one or two families of arms
  return vec2(Nc,mc);
}
vec3 kmRoute(vec2 p,float rid,float vs,float W,float mt){
  float an=mix(.17,.36,fract(vs*7.13)),sg=step(.3,fract(vs*3.71))*2.-1.;
  vec2 d=vec2(cos(an),sg*sin(an)),n=vec2(-d.y,d.x);
  float u=dot(p,d),v=dot(p,n);
  v+=mix(.035,.17,step(.5,rid))*step(rid,1.5)*sin(u*mix(2.3,1.55,step(.5,rid))/W*.3+mt*.12+vs*6.)*W/.3;
  float J=1./W;
  if(rid>1.5){
    vec2 nm=kmNM(rid,vs);float A=nm.x*2.4/TAU,B=4.*nm.y/TAU;
    // the centre wanders slowly (whole periods over the 628-unit mt clock, so it never jumps); the spiral's hand is mirrored
    vec2 pc=p-.16*vec2(sin(mt*.05+vs*9.),cos(mt*.04+vs*5.));pc.y*=sg;
    float L,a,Jr;
    if(rid<2.5){
      // twin vortex: bipolar coordinates round two eyes on a slowly turning axis
      float ax=mt*.02+vs*6.283,ea=mix(.45,.6,fract(vs*5.3))*pow(max(uZoom,.1),-.8);vec2 e=ea*vec2(cos(ax),sin(ax));   // (the eyes part as the view widens, so the outer bands never grow huge)
      vec2 z1=pc-e,z2=pc+e;float r1=max(length(z1),1e-4),r2=max(length(z2),1e-4);
      L=log(r1/r2);a=atan(z1.y,z1.x)-atan(z2.y,z2.x);Jr=2.*ea/(r1*r2);
    }else{
      float r=max(length(pc),1e-4);L=log(r);a=atan(pc.y,pc.x)+mt*.01;Jr=1./r;
    }
    u=B*L+A*a;v=-A*L+B*a+.5;J=length(vec2(A,B))*Jr;
    return vec3(u,v,J);
  }
  return vec3(u/W,v/W,J);
}
// v20 wagara: the classic printed papers as regular lattices (one cell = 1), each returned as the distance to its ink:
// 0 asanoha (hemp-leaf stars), 1 shippo (linked circles), 2 kikko (tortoise-shell hexagons with a seed at every corner),
// 3 tatewaku (rising steam: paired wavy lines), 4 uroko (scales: alternate triangles filled), 5 yagasuri (arrow feathers)
float kmSeg(vec2 p,vec2 b){return length(p-b*clamp(dot(p,b)/dot(b,b),0.,1.));}
float kmWag(vec2 q,float k,float lw){
  if(k<2.5||(k>3.5&&k<4.5)){
    if(k>.5&&k<1.5)return min(abs(length(fract(q)-.5)-.5),abs(length(fract(q+.5)-.5)-.5))-lw;
    // triangular lattice (side 1): skew coordinates, which half of the rhombus, offset from that triangle's centroid
    vec2 sk=vec2(q.x-q.y*.57735,q.y*1.1547),f=fract(sk);float up=step(1.,f.x+f.y);
    vec2 d=f-mix(vec2(1./3.),vec2(2./3.),up);d=vec2(d.x+d.y*.5,d.y*.8660254)*(1.-2.*up);d.x=abs(d.x);
    float de=.288675-max(-d.y,.8660254*d.x+.5*d.y);
    if(k<.5)return min(de,min(kmSeg(d,vec2(.5,-.288675)),kmSeg(d,vec2(0.,.57735))))-lw;
    if(k>3.5)return mix(lw-de,de+lw,up);
    return min(min(kmSeg(d,vec2(0.,-.288675)),kmSeg(d,vec2(.25,.144338)))-lw,min(length(d-vec2(.5,-.288675)),length(d-vec2(0.,.57735)))-.13);
  }
  if(k<3.5){float i=floor(q.x+.5);return abs(q.x-i-.2*sin(PI*q.y)*(mod(i,2.)*2.-1.))*.85-lw;}
  float sx=fract(q.x)-.5,v=q.y+abs(sx)*1.2*(mod(floor(q.x),2.)*2.-1.);
  return min((abs(fract(v)-.25)-.25)*.6,abs(sx)-lw);
}
#if HD>=1
// V19 DETAIL RANGE (Native and up; HD 0 never sees any of this)
// chiyogami printing: octaves of small motifs (scattered blossoms, asanoha stars, seigaiha scales) that double in frequency and
// appear only when each cell is several pixels wide; coloured ink only, coverage capped, cells missing at random, rotated per octave
vec3 kmPrint(vec3 col,vec2 q,float pq,float sd,vec3 a1,vec3 a2,float amt){
  int nO=1+HD+int(min(uZoom,0.));
  for(int o=int(min(uZoom,0.));o<nO;o++){
    float fo=float(o),so=16.*pow(2.,fo),fad=smoothstep(3.,7.5,1./(so*pq));
    if(fad<.004)break;
    vec2 g=rot(.73*fo+sd*5.)*q*so;g.x+=.5*mod(floor(g.y),2.);
    vec2 id=floor(g),f=fract(g)-.5;float hh=h21(id+fo*19.+sd*83.),m3=mod(fo,3.);
    float d=mix(mix(kmBloom(f,.34),abs(length(f)-.34)-.06,step(.5,m3)),max(abs(f.x)+abs(f.y)-.3,-max(abs(f.x),abs(f.y))+.12),step(1.5,m3))/so;
    col=mix(col,mix(a1,a2,step(.5,fract(hh*5.+fo*.5))),kmA(d,pq)*fad*step(hh,.7)*amt*(.85-.08*fo));
  }
  return col;
}
#endif
// Draw the centre flower at 32% of its former size, including the phone occlusion mask.
const float kmFlowerInv=1./.32;
// (9 Dec) one petal of a ring of N (sector angle sN) folded round the centre: vesica of half-length bb along the radius;
// returns (distance, petal-local x across, y along)
vec3 kmPetal(vec2 pp,float a0,float sN,float bb,float rr,float dd){
  float an=atan(pp.y,pp.x)+a0,am=mod(an+sN*.5,sN)-sN*.5,lr=length(pp);
  vec2 lq=vec2(lr*sin(am),lr*cos(am)-bb);
  return vec3(kmLeaf(lq,rr,dd),lq);
}
void realm(){
  vec2 p0=scr();
  float tr=uP1.x,mt=uP1.y,kick=uP1.z,bld=uP3.z,burst=uP4.w,swv=uP1.w;
  float fan=smoothstep(0.,.19,burst)*(1.-smoothstep(.21,.94,burst));
  float ev=floor(uP4.x),evp=fract(uP4.x);
  float zm=uZoom*(1.+.05*bld);
  vec2 p=p0/zm;float px=1./(uRes.y*zm);
  // ---- route wipe: a diagonal page-turn crease sweeps across; behind it the new route
  float wp=uP2.z,sd=dot(p0,vec2(.93,.37))+.2*sin(p0.y*5.+wp*3.),fr=wp*2.4-1.25,useB=step(sd,fr)*step(wp,1.59);
  float RR=mix(uP2.x,uP2.y,useB),rid=floor(RR),vs=fract(RR);
  float sdP=dot(p0,vec2(-.9,.42))+.035*sin(p0.x*7.-p0.y*3.),frP=uP2.w*2.7-1.35;
  kmPid=int(mix(floor(uP3.x),floor(uP3.y),step(sdP,frP)));
  // zoomed out, the bands widen (in world units) faster than the view shrinks them: more bands and many more animals
  // fill the frame while every animal stays big enough to read
  float W=mix(.27,.36,fract(vs*5.31))*pow(min(zm,1.),-.48)*pow(max(zm,1.),-.22);
  // bass: the whole sheet of paper rolls, a slow travelling swell whose height is the smoothed bass envelope
  {float bph=uM1[1].x*TAU*.5,ba=.004+.026*uM1[2].y;   // (6 Dec) half the swing: the whole sheet lurched on every beat
  p+=ba*vec2(sin(p0.y*3.1+bph),sin(p0.x*2.7-bph*.8))/zm;}
  vec3 rt=kmRoute(p,rid,vs,W,mt);
  float u=rt.x,v=rt.y,pxb=px*rt.z,spir=step(1.5,rid);
  vec2 nmR=kmNM(rid,vs);float Nc=nmR.x,mc=nmR.y;
  float perA=mix(240.,Nc,spir*step(.5,Nc)),perD=perA*4.,perBand=mix(256.,4.*mc,spir*step(.5,mc));
  float tsh=floor(uM2[0].z),dirS=sign(uM2[1].x);
  // (9 Dec) packed state: kick lift, snare flip (turned families as bits, the family turning now, its crease front)
  float kL=fract(uP3.x),flCode=abs(uM2[1].x)-1.,flBits=mod(flCode,16.),flTy=mod(floor(flCode/16.),5.)-1.,flDir=floor(flCode/80.);
  float flF=fract(uP3.y);
  vec4 envs=vec4(uM1[1].y,uM1[1].z,uM1[2].x,uM1[2].y);
  vec4 ons=vec4(max(uO2.z,uO2.w),max(uO1.w,uO2.x),max(uO1.z,kick*.6),max(uO1.x,uO1.y));
  // ---- which band: the band below is in front; its top edge is a scalloped deckle that rises with its band's
  // envelope (bump to bump variation = its slice of the spectrum, in light)
  float b=floor(v),fv=v-b;
  float tyB=mod(tsh-b+1.,4.);
  vec4 ohB=kmOh(tyB);
  float flo=dot(ohB,vec4(.70,.45,.24,.0)),fhi=dot(ohB,vec4(1.,.70,.45,.24));
  // Each strip rides its own rail. Use the same displacement on both sides of
  // a boundary, including the part of a foreground animal above its strip.
  float view=.13*sin(mt*.1+vs*TAU)+.095*log(zm);
  vec4 rail=view*vec4(-.52,.72,-.85,.39);
  float uS=(u-dot(ohB,rail))*2.6,cS=floor(uS),xS=fract(uS)*2.-1.;
  float fq=mix(flo,fhi,abs(fract(cS/24.)*2.-1.)),sq0=spec(fq);
  float sn=max(1.25*uP3.w,step(0.,swv)*exp(-max(swv,0.)*2.6));
  // (9 Dec) every band stands at its own height over the band behind (hF: the front band's), lifts further on the kick,
  // and the hats flutter its deckle edge
  float hF=kmH(vec2(mod(b-1.,perBand),5.3),61.).x;
  float bmp=(.03+(.15+.08*ohB.w)*dot(ohB,envs)*(.6+.4*fract(cS*.618))+.111*sn+.12*kick+.086*kL*(.5+hF)
    +.03*uM2[1].y*sin(u*17.+uM2[1].y*7.+b*2.3))*sqrt(max(1.-xS*xS,0.));
  float rimB=0.;
  if(fv<bmp){b-=1.;fv+=1.;rimB=1.;}
  float ty=mod(tsh-b,4.);
  vec4 oh=kmOh(ty);
  float slide=dot(oh,rail);
  u-=slide;
  float pos=dot(oh,uP5),env=dot(oh,envs);
  float bandOn=dot(oh,ons);
  float bH=mod(b,perBand);
  // ---- band paper: colour, soft light, fibres
  // (9 Dec) snare: a family of bands turned over shows the other side of its paper; the family turning now flips behind
  // a crease sweeping across the picture
  float pb=mod(floor(flBits/exp2(ty)+.01),2.),flS=1e3;
  if(abs(ty-flTy)<.5){float fa=flDir*1.5708+.6;vec2 fd2=vec2(cos(fa),sin(fa));
    flS=dot(p0,fd2)+.03*sin(dot(p0,vec2(-fd2.y,fd2.x))*7.)-mix(-1.15,1.15,flF*flF*(3.-2.*flF));
    pb=mix(pb,1.-pb,step(flS,0.));}
  // (its other side is the same paper dyed deep, printed in its own colour: light against dark, never a new hue flooding)
  vec3 bg0=kmP(ty,0.);
  vec3 bg=mix(bg0,pow(bg0,vec3(1.4))*.72,pb),dc=mix(kmP(ty,1.),bg0,pb),cLt=kmP(ty,4.),cDk=kmP(ty,5.),cAc=kmP(ty,6.);
  float pxl=pxb,dlod=smoothstep(.05,.015,pxl);
  float zo=smoothstep(.0036*KZ,.0026*KZ,pxl);
  vec3 col=bg*(1.1-.1*fv+.1*bandOn);
  col*=1.+.05*(vnoise(vec2(u,fv)*38.)-.5)*smoothstep(.03,.012,pxl);
  // (9 Dec) a turned band's paper is printed on its other side in its own colour (dots, checks or stripes), so two turned
  // families never read as one colour; far away the print fades to a tint
  if(pb>.5){vec2 dq=vec2(u,fv)*5.;dq.x+=.5*mod(floor(dq.y),2.);vec2 dg=fract(dq)-.5;float k3=mod(ty,3.),cpx=pxl*5.;
    float dd=(k3<.5?length(dg)-.21:(k3<1.5?max(abs(dg.x),abs(dg.y))-.19:abs(fract(dq.x*.5+dq.y*.5)-.5)-.15))/5.;
    vec3 own=bg0*(1.1-.1*fv);float fz=smoothstep(.2,.1,cpx);
    col=mix(mix(col,own,.3*(1.-fz)),own,kmA(dd,pxl*1.2)*fz);}
  // washi detail, static in band coordinates (it never shimmers): the strip is pleated (alternate light / shade
  // panels between soft creases), and zooming in shows a faint printed kanoko pattern
  float zd=smoothstep(.013,.005,pxl);
  {float pu=u*.5+.42*fv+.3*b,pf=fract(pu),pd=min(pf,1.-pf)/.5;float side=step(.5,fract(pu*.5));
   // (9 Dec) the bass opens the pleats like a fan: each panel tilts further (light across it) and the folds deepen
   col*=1.+(.065+.31*sn+.12*envs.w)*(side*2.-1.)*smoothstep(0.,.08,abs(pf-.5)*2.)+(1.+sn+1.8*uHit)*(.08-.17*side)*kmA(abs(pf-.5)*2.-.009,pxl*3.)
     +.3*envs.w*(pf-.5)*(side*2.-1.);
   vec2 kq=vec2(u*7.+.5*mod(floor(fv*7.),2.),fv*7.),kg=fract(kq)-.5;
   float hbW=fract(bH*.37+ty*.21+.11);
#if HD>=1
   float wgt=zo;
#else
   float wgt=zd*smoothstep(1.05,1.7,zm);
#endif
   col=mix(col,mix(col,dc,.55),wgt*.5*kmA(abs(length(kg)-.26)-.06,pxl*7.)*step(hbW,.4));
   // v20: the other bands are printed with a wagara of their own
   if(hbW>.4&&wgt>.003)col=mix(col,mix(col,dc,.55),wgt*.5*kmA(kmWag(vec2(u,fv)*10.,floor((hbW-.4)*9.999),.035)*.1,pxl));}
  // seigaiha: a printed wave-scale pattern over the band paper; the mids run a band of light along it
  if(pxl<.03){vec2 sq=vec2(u-pos*.12,fv)*7.;float rw=floor(sq.y),sd=9.;
   for(int j=0;j<3;j++){float ry=rw+1.-float(j),oe=mod(ry,2.)*.5;vec2 c=vec2(floor(sq.x+oe)+.5-oe,ry-.1);float d=length(sq-c);if(d<.72)sd=d;}
   float ri=abs(fract(sd*4.)-.5)/4.,sa=step(sd,1.)*smoothstep(.03,.012,pxl);
   float wv=.5+.5*sin(u*1.7-uM1[0].y*TAU+b*2.);
   col*=1.+sa*kmA(ri-.01,pxl*7.)*(-.07+.4*envs.y*wv*wv);}
  // kirigane: foil flecks in the paper of every band; they glint with the highs/air and a changing half of them
  // twinkles with the hats
  {vec2 fq=vec2(u,fv)/.085,fg=floor(fq);vec4 hk=kmH(fg+b*13.,29.);
   vec2 fl=rot(hk.z*6.28)*(fract(fq)-.5-(hk.xy-.5)*.5);float fs=.13+.12*hk.w;
   float dd=(abs(fl.x)+abs(fl.y)*1.7-fs)*.085;
   float hsp=uM2[1].y,tw=step(.5,fract(hk.w*5.3+floor(tr*2.)*.5));
   float gl=.1+1.6*envs.x*(.55+.45*sin(hk.x*20.+mt*.6))+3.*hsp*tw;
   col=mix(col,mix(mix(cAc,vec3(1.3,.95,.35),.6),cLt*1.15,step(.6,hk.y))*(.8+gl),kmA(dd,pxl*1.2)*step(hk.z,.36)*smoothstep(.022,.009,pxl)*min(1.,.12+gl*.55));}
#if HD>=1
  {int nF=min(HD,3)+int(min(uZoom,0.));
   for(int fi=int(min(uZoom,0.));fi<nF;fi++){float ff=float(fi),cs=.052*pow(.62,ff);
    vec2 fq=vec2(u,fv)/cs+ff*7.3,fg=floor(fq);vec4 hk=kmH(fg+b*13.+ff*31.,37.);
    vec2 fl=rot(hk.z*6.28)*(fract(fq)-.5-(hk.xy-.5)*.5);
    float dd=(abs(fl.x)+abs(fl.y)*1.7-(.14+.1*hk.w))*cs,gl=.2+1.4*envs.x*(.55+.45*sin(hk.x*20.+mt*.6))+2.2*uM2[1].y*step(.5,fract(hk.w*5.3+floor(tr*2.)*.5));
    col=mix(col,mix(mix(cAc,vec3(1.3,.95,.35),.6),mix(cAc,dc,.5),step(.6,hk.y))*(.85+gl),kmA(dd,pxl*1.2)*step(hk.z,.14-.02*ff)*smoothstep(1.2,4.,cs/pxl)*min(1.,.2+gl*.5));}}
#endif
  float isCl=oh.x+oh.w;
  // sun (sky band): concentric paper rings, rays = spectrum
  if(oh.x>.5){vec4 hs=kmH(vec2(bH,7.),1.);
   vec2 sc=vec2(hs.x*3.-1.5-pos*.04,.6);vec2 sq=vec2(u,fv)-sc;float L=length(sq);
   float ang=atan(sq.y,sq.x),af=ang/TAU*20.+.5,ai=floor(af),sv=spec(.05+.9*abs(fract(ai/20.)*2.-1.));
   float ray=L-(.33+.16*sv+.04*kick)*(1.-.55*abs(fract(af)*2.-1.));
   float m1=oh.x*step(abs(sq.x),1.);
   col=mix(col,mix(cAc,dc,.3),kmA(ray,pxl*1.5)*m1*.9);
   col=mix(col,dc*1.1,kmA(L-.3,pxl*1.5)*m1);
   float rg=fract(L*16.-tr*.5);col=mix(col,mix(dc,cLt,.5),kmA(L-.3,pxl*1.5)*m1*smoothstep(.45,.55,rg)*smoothstep(1.,.9,rg)*.55*dlod);}
  // bottom frieze: layered cloud scallops (crane, dove) or leafy sprigs with blossoms (fox, hare), drifting slowly
  // Only the foot of a strip receives this cutout. The rear cloud shelf
  // travels with the print, the forward shelf with the hanging decorations.
  if(fv<.62+pxl){float fu=u-pos*.3-.22*view;
   if(isCl>.5){
   for(int ly=0;ly<2;ly++){float fl=float(ly),cw=mix(.3,.22,fl);
     float cx=fu+(.45-.8*fl)*view,fc0=floor(cx/cw);float best=1e3;
     for(int k=-1;k<=1;k++){float ck=fc0+float(k);vec4 hk=kmH(vec2(mod(ck,perD),bH+fl*31.),3.);
       vec2 cc=vec2((ck+.5+(hk.x-.5)*.5)*cw,mix(.1,.0,fl)+.05*hk.y);best=min(best,length(vec2(cx,fv)-cc)-mix(.085,.065,fl)-.035*hk.z-.1*envs.w);}
     best=min(best,fv-mix(.08,.02,fl));
     vec3 fcl=mix(mix(bg,cLt,.2),mix(dc,cLt,.15),fl);
     col*=1.-.39*kmA(best-.018,.052+pxl);
     col=mix(col,fcl,kmA(best,pxl*1.5));
     col=mix(col,mix(fcl,bg,.45),kmA(abs(best+.022)-.005,pxl*1.5)*dlod);
     col=mix(col,mix(fcl,bg,.45),kmA(min(abs(best+.046),abs(best+.068))-.0022,pxl)*zo*.8);}
   }else{
   float pw=.3,pc0=floor(fu/pw);
#ifdef PHONE
   // Keep the plant and flower loops rolled on D3D. Zoom is positive.
   for(int k=-1+int(min(uZoom,0.));k<=1;k++){float ck=pc0+float(k);vec4 hk=kmH(vec2(mod(ck,perD),bH),4.);
#else
   for(int k=-1;k<=1;k++){float ck=pc0+float(k);vec4 hk=kmH(vec2(mod(ck,perD),bH),4.);
#endif
     float ht=.16+.24*hk.y,bx=(ck+.5+(hk.x-.5)*.5)*pw;vec2 l=vec2(fu-bx,fv-.02);
     l.x-=.06*sin(l.y*6.+hk.z*6.)*l.y/ht+.03*sin(tr*PI*.5+hk.w*6.)*l.y;
     float st=max(abs(l.x)-.007,max(-l.y,l.y-ht));
     float lf=1e3;for(int j=0;j<5;j++){float fj=float(j),sg=mod(fj,2.)*2.-1.;vec2 lp=l-vec2(0.,ht*(.2+.17*fj));lp=rot(sg*(1.05-.1*fj))*lp;lp.y-=.05;lf=min(lf,kmLeaf(lp,.07,.05)*1.);}
     vec3 pcl=mix(dc,cDk,.25+.4*step(.5,hk.w));
     col=mix(col,pcl,kmA(min(st,lf),pxl*1.4));
     col=mix(col,mix(pcl,cLt,.35),kmA(max(abs(l.x)-.003,abs(l.y-ht*.55)-ht*.45),pxl*1.4)*dlod*.7);
     vec2 bl=l-vec2(0.,ht+.02);float rB=(.05+.05*envs.w)*(1.+.55*sn),pr=length(bl),pet=kmBloom(rot(tr*.2)*bl,rB);
     float hb=step(.4,hk.z);col=mix(col,cAc*(1.+.5*sn),kmA(pet,pxl*1.3)*hb);col=mix(col,cLt,kmA(pr-.013,pxl*1.3)*hb);
     col=mix(col,mix(cAc,cDk,.5),kmA(abs(pet+rB*.17)-.0017,pxl)*hb*zo);
     col=mix(col,cLt,kmA(length(kmF6(rot(tr*.2)*bl)-vec2(0.,rB*.46))-.0036,pxl)*hb*zo);
     col=mix(col,mix(cAc,cDk,.3),kmA(pr-.0055,pxl)*hb*zo);}}}
  // free deco: sparkles (spin with the hats: a twirl, not a flash), leaves and blossoms in the gaps, parallax
  {float hat=uM2[1].y;vec2 dq=vec2(u-pos*.5,fv)/.4,dcl=floor(dq);vec4 hd=kmH(vec2(mod(dcl.x,perD*1.5),bH+dcl.y*17.),5.);
   vec2 l=(fract(dq)-.5-(hd.yz-.5)*.45)*.4;float k=hd.x;
   vec2 al=abs(rot(uM2[0].y*(step(.5,hd.w)*2.-1.)+hd.w*6.)*l);float spk=(sqrt(al.x)+sqrt(al.y))-sqrt(.06+.17*hat*(.5+hd.w)+.1*sn);
   col=mix(col,mix(cLt,vec3(1.8,1.6,1.15),.55*hat),kmA(spk*.12,pxl*1.2)*step(k,.33)*dlod);
   col=mix(col,mix(cLt,dc,.3),kmA(min(al.x,al.y)-.0011,pxl)*step(spk*.12,-.007)*step(k,.33)*zo*.8);
   col=mix(col,mix(cAc,vec3(1.3,.95,.35),.6)*(1.+.8*hat),kmA(abs(spk*.12+.0048)-.0013,pxl)*step(k,.33)*zo);
   // pinwheels: folded four-blade windmills, spun by the mids phase, swelling with the mids
   if(k>.33&&k<.47){vec2 pv=rot((uM1[0].y*TAU*.7+hd.w*6.)*(step(.5,hd.w)*2.-1.))*l;float pa=atan(pv.y,pv.x)/(PI*.5),pf=fract(pa),pl=length(pv);
    float prd=(.07+.04*envs.y)*mix(1.,.34,pf);
    vec3 pc=mix(mix(cAc,dc,step(.5,fract(hd.w*5.))),cLt,step(pf,.5))*(1.+.35*envs.y);
    col=mix(col,KMINK*2.,kmA(pl-prd-.007,pxl*1.2)*dlod);col=mix(col,pc,kmA(pl-prd,pxl*1.2)*dlod);col=mix(col,KMINK,kmA(pl-.01,pxl*1.2)*dlod);col=mix(col,vec3(1.7,1.6,1.4),kmA(length(pv-vec2(-.003,.003))-.0035,pxl)*zo);}
   vec2 sl=rot((hd.w-.5)*2.4)*l;
   float lf=min(min(kmLeaf(sl-vec2(0.,.05),.1,.072),kmLeaf(rot(1.1)*(sl+vec2(.03,.02)),.085,.062)),kmLeaf(rot(-1.)*(sl+vec2(-.035,.01)),.075,.055));
   float isL=step(.47,k)*step(k,.62);
   col=mix(col,mix(dc,cDk,.3*step(.5,fract(hd.w*7.))),kmA(lf,pxl*1.2)*isL*dlod);
   col=mix(col,mix(cLt,dc,.45),kmA(abs(lf+.011)-.0015,pxl)*isL*zo*.85);
   float rF=.075*(1.+.55*sn),pr=length(l),pet=kmBloom(rot(tr*.15+hd.w*3.)*l,rF);
   float isB=step(.62,k)*step(k,.8);
   col=mix(col,cAc*(1.+.5*sn),kmA(pet,pxl*1.2)*isB*dlod);
   col=mix(col,cLt,kmA(pr-.019,pxl*1.2)*isB*dlod);
   // v20: a close look finds the blossom's inset petal line, six stamens and its eye; the snare pops every blossom open
   col=mix(col,mix(cAc,cDk,.5),kmA(abs(pet+rF*.16)-.0018,pxl)*isB*zo);
   col=mix(col,cLt,kmA(length(kmF6(rot(tr*.15+hd.w*3.)*l)-vec2(0.,rF*.45))-.0042,pxl)*isB*zo);
   col=mix(col,mix(cAc,cDk,.3),kmA(pr-.008,pxl)*isB*zo);}
  // paper butterflies: they flutter along every band, wings beat on the highs phase, they open out with the highs and
  // catch the hats
  {float hat=uM2[1].y;vec2 bq=vec2(u-pos*.85,fv)/.6,bc=floor(bq);vec4 hb=kmH(vec2(mod(bc.x,perA*4.),bH+bc.y*11.),41.);
   vec2 lb=(fract(bq)-.5-(hb.yz-.5)*.45)*.6+.018*vec2(sin(tr*1.3+hb.x*9.),cos(tr*1.7+hb.y*9.));
   float sz=(.03+.04*hb.w)*smoothstep(hb.x*.8,hb.x*.8+.3,envs.x+.3*hat)*step(hb.y,.7);
   if(sz>.004&&dot(lb,lb)<sz*sz*5.){lb=rot(hb.z*1.6-.8)*lb;float fl=.28+.72*abs(sin(TAU*(uM1[0].x*1.3+hb.w)));
    vec2 wq=vec2(abs(lb.x)/fl,lb.y)/sz;float wd=min(length(wq-vec2(.58,.22))-.52,length(wq-vec2(.42,-.42))-.36)*sz*fl;
    wd=min(wd,max(abs(lb.x)-sz*.07,abs(lb.y)-sz*.62));
    vec3 wc=mix(mix(cAc,cLt,step(.5,hb.z)),kmP(mod(ty+1.,4.),6.),step(.7,hb.w))*(1.+.5*envs.x+.9*hat);
    col=mix(col,KMINK,kmA(wd-.006,pxl*1.2));col=mix(col,wc,kmA(wd,pxl*1.2));
    col=mix(col,mix(KMINK,wc,.5),kmA(abs(wd+sz*.15)-max(sz*.03,.0013),pxl)*zo);}}
  // bunting: paper pennants strung under each band's top edge; the mids swing them and pull them long, the spectrum lights them
  if(fv>.62&&fv<1.+pxl){float bw=.2,ru=u-pos*.15-.46*view,ci=floor(ru/bw),lu=ru-(ci+.5)*bw;vec4 hf=kmH(vec2(mod(ci,perA*12.),bH),47.);
   // The hats pull alternate pennants taut in opposite directions. The
   // smoothed envelope moves the tips, the transient catches just one face.
   float hs=uM2[1].y,alt=mod(ci,2.)*2.-1.;
   float xn=lu/(bw*.5),ys=.95-(.035+.032*hs)*(1.-xn*xn);
   float sw=(.012+.05*envs.y)*sin(TAU*uM1[0].y*.8+ci*1.3)+.029*hs*alt;
   float L=.04+.07*envs.y+.015*hf.x+.035*sn+.097*hs;
   // Signed distances to the string and the two straight cuts.
   float down=ys-fv,foldX=lu*L-down*sw;
   float fd=max(-down,(abs(foldX)-.075*(L-down))/length(vec2(L,.075-sign(foldX)*sw)));
   float lit=step(0.,foldX*alt);
   vec3 fcl=mix(mix(cAc,cLt,step(.5,hf.y)),cDk,step(.8,hf.y))*(1.+.8*spec(.04+.9*fract(ci*.137)));
   fcl*=1.+hs*(lit-.58)+.6*uHat*lit;
#if HD>=1
   float stitch=dlod*clamp(.7*uDetail,0.,1.);
   col*=1.-.46*kmA(fd-.013-.016*hs,.036+pxl)*stitch;
   fcl=mix(fcl,vec3(1.4,.83,.29),kmA(abs(foldX)/L-.003,pxl)*stitch*(.35+.65*hs));
#endif
   col=mix(col,KMINK,kmA(fd-.004,pxl*1.2)*dlod);col=mix(col,fcl,kmA(fd,pxl*1.2)*dlod);
   col=mix(col,fcl*.68,kmA(abs(fract((ys-fv)/.022+.25)-.5)*.022-.0035,pxl)*zo*step(fd,-.005)*step(.5,hf.z));
   col=mix(col,fcl*.68,kmA(abs(fd+.012)-.0017,pxl)*zo*step(hf.z,.5));
   col=mix(col,KMINK*2.,kmA(abs(fv-ys)-.0035,pxl*1.2)*dlod);
   // stitches along the string (the hats light them)
   col=mix(col,vec3(1.7,1.6,1.4)*(.65+.9*uM2[1].y),kmA(max(abs(fv-ys)-.0015,abs(fract(ru/.02)-.5)*.02-.005),pxl)*zo);}
  // (9 Dec) hats: small cut-paper flakes spring out of the front band's deckle edge (cut from its paper) and drop back
  {float hs=uM2[1].y;
   if(hs>.03&&rimB<.5&&fv<bmp+.32){float cw=.19,ci=floor(u/cw);vec4 hq=kmH(vec2(mod(ci,perA*16.),bH*3.+1.),71.);
    float lift=hs*(.45+.8*hq.y)*step(.3,hq.x),sz=.062*smoothstep(.04,.32,lift);
    vec2 fc=vec2((ci+.32+.36*hq.z)*cw,bmp+.015+.19*lift);mat2 fRm=rot(hq.w*6.28+lift*(hq.z-.5)*9.);
    vec2 fl=fRm*(vec2(u,fv)-fc),fl2=fRm*(vec2(u,fv-.03-.05*lift)-fc);
    // a cut triangle or a square (cheap shapes)
    float sq=step(.6,hq.y);vec2 a1=abs(fl),a2=abs(fl2);
    float dF=mix(max(a1.x*.866+fl.y*.5,-fl.y)-sz*.45,max(a1.x,a1.y)-sz*.7,sq);
    float dS=mix(max(a2.x*.866+fl2.y*.5,-fl2.y)-sz*.45,max(a2.x,a2.y)-sz*.7,sq);
    vec3 fcl=kmP(mod(ty+1.,4.),step(.5,hq.z)*6.);
    col=mix(col,col*.45,.6*kmA(dS,pxl*1.3)*dlod);
    col=mix(col,KMINK,kmA(dF-pxl*.9,pxl)*dlod);col=mix(col,fcl*(.78+.56*step(0.,fl.x)+.52*uHat),kmA(dF+pxl*.4,pxl)*dlod);}}
  // A tight contact line at the cut, then a penumbra that broadens with
  // separation. Measure from the actual crest, even over the clouds.
  {float gap=fv-bmp-rimB;
   float reach=(.075+.082*hF)*(1.+.78*kL+.28*envs.w);
   float shade=1.-smoothstep(.22*reach,1.58*reach+pxl,gap);
   col*=mix(vec3(1.),vec3(.30,.27,.45),shade*(1.-rimB));
#if HD>=1
   // An inset ply of the same dyed stock shows its cut edge under the lip.
   float ply=dlod*clamp(uDetail*.65,0.,1.)*rimB;
   float edge=gap+.047+.012*hF;
   col*=1.-ply*(.36*kmA(-edge,pxl)+.24*kmA(abs(edge)-.005,pxl));
   col=mix(col,cLt,.46*ply*kmA(abs(edge+.009)-.003,pxl));
#endif
  }
  // the snare's turning crease: ahead of it the paper lifts and shows its cream back folding over; the flap's shadow
  // falls on the turned paper behind
  if(flS<.3){float pxS=1./uRes.y,fw=.049+.032*uP3.w;
   float turn=clamp(flS/fw,0.,1.);
   col*=1.-.68*smoothstep(-1.4*fw,0.,flS)*step(flS,0.);
   vec3 back=mix(dc*.48,cLt,smoothstep(.0,.75,turn))*(.72+.38*turn+.22*uHit);
   col=mix(col,back,kmA(abs(flS-fw*.5)-fw*.5,pxS));
   col=mix(col,KMINK,kmA(min(abs(flS),abs(flS-fw))-pxS*.9,pxS));}
  // shadow of the front band's paper edge, and the front band's rim lit by its spectrum slice
  col*=1.-(.37+.26*envs.w)*kmA(fv-bmp-.011,.04+pxl)*(1.-rimB);
  col=mix(col,mix(cLt,vec3(1.7,1.55,1.3),.4+.4*envs.x)*(.9+.8*sq0+.6*envs.x+.42*uKick),kmA(abs(fv-1.-bmp+.014)-.007-.004*envs.x-.009*kL,pxl*1.2)*rimB*min(1.,.25+.75*sq0+.6*envs.x+.64*uKick));
  // snare fold wave: a crease of light sweeps along every band, the paper lifting ahead of it
  float uF=mix(-6.,6.,swv/1.2);
  // (the lit face of the crease leads, its shaded face trails)
  {float du=u-uF-.7*b,kb=kmA(du,pxb*2.);col*=1.+step(0.,swv)*mix(.52*exp(-du*du*.5),-.34*exp(min(du,0.)*4.),kb);}
  // mandala event: three thin scalloped paper garlands behind the wheeling animals; the scene stays visible between them
  {float mnd=uM2[2].y;if(mnd>0.){float md=max(mnd*.55,.03),rr=length(p)/md,an=atan(p.y,p.x);
    float rg=abs(fract(rr/.3)-.5)*.3-.0035-.006*cos(an*24.);
    col=mix(col,mix(cLt,vec3(1.6,1.45,1.1),.4),kmA(rg,px/md*1.2)*step(rr,.9)*smoothstep(.02,.12,mnd));}}
  // ---- procession: the band is a row of slots 2.4 band widths apart: a hero animal in each slot and, in the gap
  // between two heroes, an upper and a lower follower (mid-size or small), so no two animals of a band overlap.
  // Candidates: 0-1 the nearest gap's lower / upper follower (behind), 2 the nearest hero, 3 the front band's nearest
  // hero poking up into this band, 4 the drop hero / mandala, 5 the small animals inside the top facet
  vec4 tTc=vec4(0.);float tId=0.,tT=-1.,tTone=0.,tTy=0.,tPq=1.,tI=-1.,tAx=0.,tLo=.02,tFold=0.,tOn=0.;vec4 tH=vec4(0.);
  float inCov=0.,inIn=0.;
  float hp=uP4.y,hty=floor(uP4.z),hero=step(0.,hp),uf=uM2[2].z,hat=uM2[1].y;
#if HD>=1
  int nX=HD==1?2:HD==2?3:HD==3?4:HD==4?5:7;
#else
  int nX=0;
#endif
#ifdef PHONE
  // Only skip the procession where an opaque petal will replace it.
  // Its antialiased rim and shadows still need the layers underneath.
  bool covered=false;
  {float blp=fract(uP4.z);
   if(blp>0.){float bkd=floor(fract(uM2[0].z)*4.),R=.39*(1.+.03*kL);
    vec2 bp=p0*kmFlowerInv;
    float rp=length(bp);
    if(rp<R*1.05+.03){
     for(int ri=int(min(uZoom,0.));ri<3;ri++){float fi=float(ri);
      float N=bkd<.5?8.:(bkd<1.5?5.:14.-2.*fi),wq=bkd<.5?.36:(bkd<1.5?.5:.2);
      float op=smoothstep(.02+.07*fi,.3+.06*fi,blp)*(1.-smoothstep(.86-.05*fi,.98-.05*fi,blp));
      float L=R*(1.-.24*fi)*op,bb=max(L*.5,1e-3),w=bb*wq*(.55+.45*op),rr=(bb*bb/w+w)*.5,dd=(bb*bb/w-w)*.5;
      float sN=TAU/N,a0=mt*.025*(mod(fi,2.)*2.-1.)+fi*sN*.5+(1.-op)*.6;
      if(op>=.02 && kmPetal(bp,a0,sN,bb,rr,dd).x<0.){covered=true;break;}
     }
    }
   }
  }
  int nA=covered?0:8+nX+int(min(uZoom,0.));
#else
  int nA=8+nX+int(min(uZoom,0.));
#endif
  vec4 kmSw=vec4(.2*envs.x,0.,0.,.38*envs.w);
  for(int i=0;i<nA;i++){
    float fi=float(i)-2.-float(nX);
#if HD==0
    // More paper is visible around the smaller flower. Skip empty hero
    // slots and faces that cannot contain a miniature (same tests as pres).
    if(fi==4. && hero<.5 && uM2[2].y<=0.)continue;
    if(fi==5. && (tT<0. || tT==5. || tT==7. || tT==9.))break;
#endif
    float isSm=step(fi,-.5),isG=step(-.5,fi)*step(fi,1.5),isL=step(1.5,fi)*step(fi,2.5),isFr=step(2.5,fi)*step(fi,3.5),isH=step(3.5,fi)*step(fi,4.5),isI=step(4.5,fi);
    float kk=fi;
    float bb=b-isFr,tyC=mod(tsh-bb,4.);
    vec4 ohC=kmOh(tyC);
    float posC=dot(ohC,uP5+rail)-slide+view*(.24+.64*(isL+isFr)-.42*isSm),envC=dot(ohC,envs);
    // slot width 2.4 band widths: whole slots per spiral turn keep the spirals seamless
    float slot=mix(2.4,.8,isSm),off=.5*(fi+2.)*isSm,x=(u-posC)/slot+off,c=floor(x+.5),gi=c+step(c,x),cell=mix(c,gi,isG),per=mix(perA,perA*3.,isSm);
    vec4 h=kmH(vec2(mod(cell,per),mod(bb,perBand)),1.+3.*isG+kk);
    // a gap follower is mid-size (55%) or small; small ones sit a little off the gap centre
    float isF=isG*step(.55,h.z),isM=isG-isF;
    float sc=mix(mix(.64*(1.+.1*step(.6,h.w)),mix(.29+.03*h.w,.18+.03*h.w,isF),isG),.115+.035*h.w,isSm)*(1.+dot(ohC,kmSw)+(.18*(isL+isFr)+.1*(isG+isSm))*kick);
    float uc=mix((c+(h.y-.5)*.04)*2.4,(gi-.5)*2.4+(h.y-.5)*mix(.1,.5,isF),isG)*(1.-isSm)+isSm*(c-off+(h.y-.5)*.3)*.8+posC;
#ifdef PHONE
    // The ordinary slots have radius sqrt(2.4) in q, plus the full horizontal throw.
    if(fi<3.5 && (h.x>mix(mix(.95,.82,isG),.75,isSm) || abs(u-uc)>sc*(1.55+.47*fan)))continue;
#endif
    float cm=mod(cell,per),ph=dot(ohC,vec4(uM1[0].x,uM1[0].y,uM1[0].z,uM1[1].x))-(cm*.15+kk*.3*isG)*(1.-ohC.z);
    // hares: one bound per beat, all together, as high as the kick
    // A bound begins and ends on the ground; the landing carries less
    // height than the launch. Followers land a little behind their leader.
    float foot=fract(ph-.13*isG*h.w),arc=sin(PI*foot);
    float hop=uM2[0].x*ohC.z*arc*arc*(1.17-.34*foot)*mix(1.,.55,isG+isSm);
    float vc=mix(mix(mix(.46,.5,ohC.x),mix(.28,.73,kk)+.04*(h.w-.5),isG),mix(.2,.86,fi+2.)+.05*(h.w-.5),isSm)+hop+.04*ohC.x*sin(TAU*ph+1.6)+(.13*(isL+isFr)+.1*isG+.07*isSm)*kick*(1.-ohC.z)+dot(ohC,vec4(.1*envs.x*(1.-isG-isSm),0.,0.,.14*envs.w));
#if HD>=1
    if(fi<-2.5){vc=.13+.74*fract(-fi*.381+mod(bb,7.)*.19)+hop;sc*=.82-.05*(-fi-3.);}
#endif
    // The kick springs the leaders off the strip. On arrival each slot
    // throws its paper along a different arc and catches it on the way down.
    vec2 throwDir=vec2(.94*(h.x-.5),.18+.22*h.y);
    vec2 q=(vec2(u-uc,fv+isFr-vc-.068*kL*(isL+isFr))/sc-throwDir*fan);
    float pq=pxb/sc,typ=tyC,pres=step(h.x,mix(mix(.95,.82,isG),.75,isSm));
#if HD>=1
    if(fi<-2.5)pres*=step(h.y,.6-.05*(-fi-3.));
#endif
    if(isH>.5){vec2 hc=vec2(dirS*mix(-1.9,1.9,hp),-.12+.2*abs(sin(PI*tr)));q=(p-hc)/.44;pq=px/.44;typ=hty;pres=hero;
      float mnd=uM2[2].y;if(mnd>0.){
        // mandala: three rings of animals (cranes, then foxes, then hares) wheel round the centre, alternate rings
        // counter-rotating, each animal facing along its ring
        float rr=length(p)/max(mnd*.55,.03),rk=clamp(floor(rr/.3),0.,2.),Nr=4.+4.*rk,sN=TAU/Nr;
        float an=atan(p.y,p.x)+(mod(rk,2.)*2.-1.)*tr*.12,am=mod(an+sN*.5,sN)-sN*.5;
        vec2 pr=rr*vec2(cos(am),sin(am))-vec2((rk+.55)*.3,0.);q=vec2(pr.y,-pr.x)/(.155+.02*rk);pq=px/max(mnd*.55,.03)/(.155+.02*rk);
        pres=step(.02,mnd)*step(rr,.9);typ=rk;}}
    if(isI>.5){float cs=.36;vec2 g0=floor(tTc.zw/cs);vec4 hi=kmH(g0+tT*7.+tId,9.);q=(tTc.zw-(g0+.5)*cs-(hi.yz-.5)*.05)/.14;pq=tPq/.14;typ=mod(tTy+step(.7,hi.x),4.);
      pres=step(0.,tT)*step(.5,abs(tT-5.))*step(.5,abs(tT-7.))*step(.5,abs(tT-9.))*step(hi.w,.85);ph=tr*.5+hi.w;}
    if(dirS<0.&&isI<.5)q.x=-q.x;
    // snare fold wave (the animal folds shut along its vertical crease as the wave passes) and the turnaround event
    // (every animal flips over like a card); past 90 degrees the paper back shows
    float fo=1.45*step(0.,swv)*smoothstep(3.2,0.,abs(uF+.7*bb-uc))*(1.-isH)
      *smoothstep(0.,.09,swv)*(1.-smoothstep(1.12,1.3,swv));
    float cf=cos((PI*uM2[2].x+fo)*(1.-isI));q.x=q.x/max(abs(cf),.06)*sign(cf+1e-4);
    // tiny animals (zoomed out) fade into flat colour instead of aliasing
    float lod=smoothstep(.13,.07,pq);
    if(pres*lod<.5||dot(q,q)>2.4)continue;
    vec4 ohT=kmOh(typ);int ity=int(typ);
    // gait amplitude follows each band's own range: cranes flap with the highs, foxes gallop with the mids, doves beat
    // with the bass (the hares' hop is above)
    vec4 ga=(KGA*ohT)*sin(TAU*(ph*(KGF*ohT)+KGO*ohT))*dot(ohT,vec4(.18+1.35*envC,.3+1.05*envC,1.,.25+1.35*envC))*(1.-.5*isF);
    vec2 ef=vec2(uM2[1].z*ohT.x*(1.-isI-isH),clamp(uM1[2].z*1.5-.5*fract(cm*.17+kk*.31),0.,1.)*(1.-isI));
    // fold event: the animal flips over like a card (showing the paper back); confetti: the crane is cut into
    // squares that tumble apart and fly back together
    float cfl=cos(PI*ef.y),bk=max(step(cfl,0.),step(cf,0.));q.y=.2+(q.y-.2)/(sign(cfl+1e-4)*max(abs(cfl),.04));
    if(ef.x>0.){vec2 gc=floor(q*2.6);vec4 hs=kmH(gc,13.);vec2 cc=(gc+.5)/2.6;
      q=cc+rot((hs.x-.5)*9.*ef.x)*(q-cc)-(cc*1.3+vec2(hs.y-.5,hs.z+.2))*ef.x*1.3+vec2(0.,1.1*ef.x*ef.x);}
    // unfold (drops, refold event): a folded paper square turns edge-on like a card and the animal opens out of it,
    // staggered along the procession
    float sqA=clamp(uf*1.7-.7*fract(h.w*7.3+cm*.13),0.,1.)*(1.-isI)*(1.-isH),sqS=abs(1.-2.*sqA);
    q.x/=max(mix(1.,sqS,step(.001,sqA)),.05);
    // One distance sample for the shadow. The smallest cutouts sit close to
    // the sheet, the leaders stand proud and cast a wider, softer silhouette.
    float lift=.77+.47*(isL+isFr)+1.18*kL+.48*isH;
    vec2 so=vec2(.055,.087)*lift;
    float blur=max(pq*1.3,.098*lift);
    vec4 tc=vec4(0.),a=vec4(0.);
    // Resolve the face first. Only a narrow strip around its silhouette
    // can see the offset shadow. Keep one call site for both samples.
#ifdef PHONE
    int samples=(isI>.5||pq>.09)?1:2;
    for(int ps=int(sqA>.5)*2;ps<samples;ps++){
#else
    for(int ps=int(sqA>.5)*2;ps<2;ps++){
#endif
      vec4 local;
#ifdef PHONE
      // Test each footprint at its own point. A face miss no longer rules
      // out a shadow, so the face boxes only need their antialiasing margin.
      float reach=ps==1?.5*blur:.6*pq;
      vec4 part=kmAnim(q-so*float(ps),ity,ga,pq*1.1,local,reach+.001);
#else
      vec4 part=kmAnim(q-so*float(ps),ity,ga,pq*1.1,local,1.);
#endif
      if(ps==0){
        a=part;tc=local;
#ifdef PHONE
        if(a.x<-.6*pq)break;
#else
        if(isI>.5||pq>.09||a.x<-.6*pq||a.x>.13*lift+.65*blur)break;
#endif
      }else col*=mix(vec3(1.),vec3(.24,.20,.36),kmA(part.x,blur));
    }
    if(sqA>.5){vec2 bq=rot(.785+fan*(h.z-.5)*3.4)*(q-vec2(0.,.25));a=vec4(max(abs(bq.x),abs(bq.y))-.4-.13*fan,0.,0.,0.);tc=vec4(0.,.25,bq);}
    if(isI>.5){inCov=kmA(a.x,pq);inIn=kmA(a.x+max(.035,pq*.9),pq);continue;}
    float cov=kmA(a.x,pq*1.2);if(cov<=0.)continue;
    float onB=dot(ohC,ons)*(1.-isH);
    vec3 fc=mix(kmP(typ,2.+a.w),vec3(1.9,1.8,1.62),.55*bk)*(1.+.3*onB+.3*hat*isG);
    // Printed washi paper: broad diagonal stripes and star-fold inlays remain readable on tiny animals.
    float paper=sin((tc.z+tc.w)*20.+typ*2.1),paperLod=1.-smoothstep(.025,.08,pq);
    fc=mix(fc,kmP(typ,4.)*.8,.18*paperLod*smoothstep(.25,.75,paper));
    float fibre=.5+.5*cos((tc.z*.72-tc.w)*19.+tc.y*3.);
    fc*=1.+paperLod*(fibre-.5)*(.08+.15*onB)*(1.-.6*bk);
    float lo=max(.016,pq*1.1);
    fc=mix(fc,mix(fc*.62,mix(KMINK,fc*.2,.42),smoothstep(.05,.02,pq)),kmA(-a.x-lo,pq));
    col=mix(col,fc,cov);
    if(cov>.5){tTc=tc;tT=a.y;tTone=a.w;tTy=typ;tPq=pq;tI=fi;tId=fi+mod(cell,97.)*.137;tAx=a.x;tLo=lo;tH=h;tFold=bk+ef.x;tOn=onB+.45*hat*isG+.44*uKick*(isL+isFr)+.33*uHit;}
  }
  // ---- the top animal's paper: angular parts fold into a fan of facets around an off-centre fold point; each facet
  // is lit by its own tilt (a band onset swings the light, so the facets flash and seem to fold open), ink creases
  // between them; dark facets hold a blossom-and-leaf mosaic or small animals, light ones feather veins, a diamond
  // lattice, a leaf mosaic or small animals. Heads, muzzles and inner ears stay smooth paper with a face.
  if(tT>=0.){
    float pq=tPq,part=tT,smo=step(4.5,part)*step(part,5.5)+step(6.5,part)*step(part,7.5)+step(8.5,part);
    vec2 tP=tTc.zw;vec4 hf=kmH(vec2(part,tId*3.+tH.x*17.),19.);
    vec2 o=tP-tTc.xy-(hf.xy-.5)*.14;
    float N=mix(6.,4.,step(2.5,part)),ro=hf.z*6.28,swd=TAU/N,an=atan(o.y,o.x)+ro,si=floor(an/swd),loc=an-(si+.5)*swd;
    float crs=length(o)*sin(.5*swd-abs(loc));
    vec4 hs=kmH(vec2(si+7.,part+tId*7.),23.);
    float shd=.8+.34*cos((si+.5)*swd-ro-2.3-mt*.03-2.6*tOn)+.1*(hs.z-.5);
    float tone=tTone;
    if(smo<.5&&tone<.5)tone=(hs.x<.3&&part<2.5)?3.:(hs.x>.86?4.:(hs.x>.62?1.:0.));
    float dark=step(2.5,tone)*step(tone,3.5);
    float wing=step(2.5,part)*step(part,4.5)*(step(tTy,.5)+step(2.5,tTy));
    float fk=mix(hs.y,.3+.12*hs.y,wing*(1.-dark)),tiny=step(fk,mix(.12,.42,dark))*(1.-smo);
    vec3 cS=kmP(tTy,3.),cL=kmP(tTy,4.),cA=kmP(tTy,6.),cM=kmP(tTy,2.),cD=kmP(tTy,5.);
    vec3 f=mix(mix(mix(mix(cM,cS,step(.5,tone)),cL,step(1.5,tone)),cD,step(2.5,tone)),cA,step(3.5,tone));
    f=mix(f,mix(cA,vec3(1.,.55,.62),.45),step(8.5,part));
    float cs=.11;vec2 g=floor(tP/cs),l=tP-(g+.5)*cs;vec4 hm=kmH(g+si*3.+tId,11.);
    float isLf=step(.72,hm.y),fl=smoothstep(4./KY,8./KY,cs/pq);
    vec2 lr=rot(hm.w*6.28)*l;
    float m=kmA(mix(kmBloom(lr,cs*.42),kmLeaf(lr,cs*.42,cs*.31),isLf),pq*1.2),ctr=kmA(length(l)-cs*.1,pq*1.2)*(1.-isLf);
    vec3 pc=mix(mix(cA,cL,step(.33,hm.x)),cM,step(.66,hm.x));pc=mix(pc,mix(cS,cA,.35),isLf);
    vec3 mos=mix(mix(f,pc,m),cD,ctr);
    f=mix(f,mix(mix(f,pc,.22),mos,fl),dark*(1.-tiny));
    vec3 lpc=mix(mix(cA,mix(cD,cA,.35),step(.5,hm.x)),mix(cS,cD,.55),isLf);
    f=mix(f,mix(f,lpc,m*fl*.9),step(.62,fk)*step(fk,.86)*(1.-dark)*(1.-smo));
    float an2=fract(si*.61+tH.z)*3.14;vec2 dr=vec2(cos(an2),sin(an2));
    float st=dot(tP,dr)*15.+abs(dot(tP,vec2(-dr.y,dr.x)))*9.,ln=abs(fract(st)-.5)/15.;
    float isV=step(.25,fk)*step(fk,.45)*(1.-dark)*(1.-smo),fv2=smoothstep(4./KY,8./KY,.067/pq);
    float lnw=max(.006,pq*.8);f=mix(f,mix(cS,cA,.55),kmA(ln-lnw,pq)*isV*fv2*.006/lnw);
    vec2 dg=abs(fract(rot(.785)*tP*11.)-.5);
    f=mix(f,mix(cS,cA,.55),kmA((dg.x+dg.y-.22)/11.,pq)*step(.45,fk)*step(fk,.6)*(1.-dark)*fv2*.85*(1.-smo));
    // small animals inside the facet: cream with an accent outline on dark paper, dark ink ones on light paper
    f=mix(f,mix(cA,cD,1.-dark),inCov*tiny);f=mix(f,mix(cL,mix(cD,cS,.25),1.-dark),inIn*tiny);
    // folded paper: per facet light, the crease between facets, a soft cast of the head fold, fibre grain
    {float wz=smoothstep(.0045*KW,.003*KW,pq)*(1.-smo)*(1.-tiny)*(1.-dark)*(step(.86,fk)+step(.6,fk)*step(fk,.62));
     if(wz>.003)f=mix(f,mix(f,mix(cS,cA,.5),.6),kmA(kmWag(rot(hs.w*6.28)*tP/.055,floor(hs.z*5.999),.04)*.055,pq)*wz);}
    // Folded fan and river paper stocks alternate by individual animal.
    float printMix=smoothstep(.44,2.15,uDetail)*smoothstep(.026,.009,pq)*(1.-smo);
    if(printMix>.005 && (part<.5 || wing>.5)){
      vec2 paper=tP*(3.2+floor(tH.x*3.));
      float fanPhase=length(vec2(fract(paper.x)-.5,fract(paper.y)-.05))*3.;
      float riverPhase=paper.y+.25*sin(TAU*paper.x+tH.z*4.);
      float reed=abs(fract(mix(fanPhase,riverPhase,step(.52,tH.y))+.5)-.5);
      f=mix(f,mix(f,cA,.66),printMix*(1.-smoothstep(.035,.035+pq*8.,reed))*.67);
    }
    f*=mix(shd,1.,smo*.75)*(1.+.3*tOn);
    f*=mix(1.,.95+.1*step(0.,dot(o,vec2(.5,-.86))),step(4.5,part)*step(part,5.5));
    float lw=max(.005,pq*.75);f=mix(f,f*.7,kmA(crs-lw,pq)*.85*min(1.,.006/lw)*(1.-smo));
    f*=1.+.06*(vnoise(tP*55.)-.5)*smoothstep(.02,.008,pq);
    // zoomed in, the paper shows itself: a fine printed chiyogami pattern on plain facets and a light ridge beside
    // each crease (the mountain fold catches the light)
    float zq=smoothstep(.014*KY,.005*KY,pq);
    if(zq>0.){
      float c2=.06;vec2 g2=floor(tP/c2),l2=tP-(g2+.5)*c2;vec4 h2=kmH(g2+si,31.);
      float pr2=mix(kmBloom(rot(h2.x*6.28)*l2,c2*.34),length(l2)-c2*.12,step(.55,h2.y));
      f=mix(f,mix(f,mix(cL,cS,step(.5,tone)*.6),.55),kmA(pr2,pq)*zq*(1.-dark)*(1.-smo)*step(h2.z,.7)*step(fk,.25));
      f=mix(f,f*1.28+.05,kmA(abs(crs-lw*2.6)-lw*.7,pq)*zq*(1.-smo)*.8);
    }
    col=mix(col,f,kmA(tAx+tLo,pq));
    // the cut paper edge catches a thin highlight just inside the ink outline when zoomed in
    col=mix(col,col*1.2+.04,kmA(abs(tAx+tLo+pq*2.)-pq*.8,pq)*zq*.75);
    // face: a glossy eye with a glint, cheek blush, nose and a small smile (fox, hare)
    vec4 ohF=kmOh(tTy);float onH=step(4.5,part)*step(part,7.5)*step(tFold,.05)*step(tI,8.);
    vec2 ep=vec2(dot(ohF,vec4(.86,.71,.72,.655)),dot(ohF,vec4(.52,.25,.31,.345))),np=vec2(dot(ohF,vec4(0.,1.07,.885,0.)),dot(ohF,vec4(0.,.12,.215,0.)));
    // Eyes blink at independent intervals, as the head and body keep moving.
    float winkPhase=fract(mt*(.108+.044*tH.y)+tH.x*5.+tId*.18);
    float blink=1.-smoothstep(.003,.022,abs(winkPhase-.5));
    float er=dot(ohF,vec4(.038,.05,.05,.042));
    vec2 eye=tP-ep;eye.y/=1.-.80*blink;
    col=mix(col,mix(col,vec3(1.,.45,.55),.55),kmA(length((tP-ep-vec2(-.035,-.1))/vec2(1.,.62))-.055,pq*1.5)*onH*(1.-ohF.x));
    col=mix(col,KMINK,kmA(length(eye)-er,pq)*onH);
    col=mix(col,vec3(1.6),kmA(length(eye-vec2(.015,.018))-er*.38,pq)*onH);
    float nf=ohF.y+ohF.z;
    col=mix(col,KMINK,kmA(length((tP-np)/vec2(1.,.8))-.028,pq)*onH*nf);
    vec2 sp=tP-np-vec2(-.06,-.05);float sm=max(abs(length(sp)-.05)-max(.006,pq*.5),sp.y);
    col=mix(col,mix(KMINK,col,.3),kmA(sm,pq)*onH*nf);
  }
  // ---- (9 Dec) big moment: a paper flower opens at the centre (lotus, star or chrysanthemum: three rings of
  // folded petals, each petal creased down its middle, printed, white cut edge, ink line, a hard shadow on what lies
  // below); the outer ring opens first, the whole flower glides open over about 2 s, holds, and folds shut
  {float blp=fract(uP4.z);
   if(blp>0.){float bkd=floor(fract(uM2[0].z)*4.),pxS=kmFlowerInv/uRes.y,R=.39*(1.+.03*kL);
    vec2 bp=p0*kmFlowerInv;
    float rp=length(bp);
    if(rp<R*1.05+.03){
#ifdef PHONE
     for(int ri=int(min(uZoom,0.));ri<3;ri++){float fi=float(ri);
#else
     for(int ri=0;ri<3;ri++){float fi=float(ri);
#endif
      float N=bkd<.5?8.:(bkd<1.5?5.:14.-2.*fi),wq=bkd<.5?.36:(bkd<1.5?.5:.2);
      float op=smoothstep(.02+.07*fi,.3+.06*fi,blp)*(1.-smoothstep(.86-.05*fi,.98-.05*fi,blp));
      float L=R*(1.-.24*fi)*op,bb=max(L*.5,1e-3),w=bb*wq*(.55+.45*op),rr=(bb*bb/w+w)*.5,dd=(bb*bb/w-w)*.5;
      float sN=TAU/N,a0=mt*.025*(mod(fi,2.)*2.-1.)+fi*sN*.5+(1.-op)*.6;
      vec3 pcl=kmP(mod(fi+bkd+tsh,4.),fi<1.5?6.:4.);
      // the ring's hard shadow, then the ring (shadow and ring are the same petal shape, the shadow moved down-right)
      {vec3 dS=kmPetal(bp-vec2(.012,-.02)*(1.+.6*fi)*(1.+1.2*kL),a0,sN,bb,rr,dd);
       col=mix(col,col*vec3(.24,.20,.36),.84*kmA(dS.x,pxS*1.5+.021*op*(1.+kL))*step(.02,op));}
      {vec3 dP=kmPetal(bp,a0,sN,bb,rr,dd);float d=dP.x;vec2 lq=dP.yz;
        vec3 f=pcl*mix(.78,1.12,step(0.,lq.x))*(1.+.25*kL);
        // a printed paper (linked circles, polka dots or chevrons by ring), faded out when its cells get small
        float cl=bb*.2,pk=mod(fi+bkd,3.);vec2 gq=lq/cl+fi*3.,gf=fract(gq)-.5;
        float wg=(pk<.5?min(abs(length(gf)-.5),abs(length(fract(gq+.5)-.5)-.5))-.05:(pk<1.5?length(gf)-.18:abs(fract(gq.y+abs(gf.x))-.5)-.13))*cl;
        f=mix(f,mix(f,kmP(mod(fi+bkd+tsh+1.,4.),5.),.55),kmA(wg,pxS)*smoothstep(4.,9.,cl/pxS)*.8);
        f=mix(f,f*.62,kmA(abs(lq.x)-pxS*.8,pxS)*step(0.,-d));
        f=mix(f,vec3(1.5,1.45,1.35),kmA(abs(d+pxS*2.2)-pxS*.8,pxS));
        f=mix(f,KMINK,kmA(abs(d)-pxS*.9,pxS));
        col=mix(col,f,kmA(d-pxS*1.6,pxS)*step(.02,op));}}
     // the heart: a cream disc with six ink stamens
     float hr=.055*smoothstep(.1,.35,blp)*(1.-smoothstep(.85,.97,blp)),dh=rp-hr;
     float hon=step(.002,hr);col=mix(col,KMINK,kmA(dh-pxS*1.2,pxS)*hon);col=mix(col,kmP(tsh,4.)*1.1,kmA(dh+pxS*.6,pxS)*hon);
     col=mix(col,KMINK,kmA(length(kmF6(rot(mt*.1)*bp)-vec2(0.,hr*.5))-hr*.13,pxS)*step(.002,hr));}}}
#if HD>=1
  // A rosette of folded paper kites flies out of the same centre as the
  // blossom. Each sector has a different reach, fold angle and landing time.
  // Keep each silhouette inside its sector, including the cast shadow.
  if(burst<1.){
    float cut=clamp(uDetail*.7,0.,1.),pxS=1./uRes.y;
    vec2 paper=p0*vec2(.73,1.);
    float ang=(atan(paper.y,paper.x+1e-7)+.42*burst+uSeed.y*TAU)*(18./TAU);
    float id=mod(floor(ang),18.),j=fract(id*.618+uSeed.z);
    float flight=clamp((burst-.045*j)*(1.+.22*j),0.,1.);
    float open=1.-pow(1.-flight,4.),r=(.36+.32*j)*open;
    float size=(.64+.36*cut)*smoothstep(.0,.1,flight)*(1.-smoothstep(.51,.99,flight));
    float span=max(.001,min(.095,r*.23)*size);
    float a=(fract(ang)-.5)*(TAU/18.);
    vec2 q=length(paper)*vec2(cos(a),sin(a))-vec2(r,0.);
    float roll=sin(9.*flight+id*2.);
    q.y+=.23*roll*q.x;
    float wing=.23+.26*abs(roll);
    float d=abs(q.x)*wing+abs(q.y)-span*wing;
    float shade=abs(q.x+.018*open)*wing+abs(q.y-.011*open)-span*wing;
    vec3 dye=kmP(mod(id+tsh,4.),6.);
    vec3 face=mix(dye*.48,mix(dye,cLt,.18),step(0.,q.y));
    face*=1.+.17*sign(q.x);
    face=mix(face,cLt,kmA(abs(q.y)-.0014,pxS)*cut);
    float vis=smoothstep(pxS,5.*pxS,span)*cut;
    col*=1.-.54*kmA(shade,.027+pxS)*vis;
    col=mix(col,KMINK,kmA(d-.002,pxS)*vis);
    col=mix(col,face,kmA(d,pxS)*vis);
  }
#endif
  // ---- the wipe: a page-turn crease with the cream back of the paper
  {float dw=(sd-fr)/max(zm,.3);float pg=step(wp,1.59);
   col=mix(col,col*.55,smoothstep(.06,0.,dw)*step(0.,dw)*pg);
   col=mix(col,vec3(1.,.95,.88),kmA(abs(dw+.012)-.012,.002)*pg);
   col=mix(col,KMINK,kmA(abs(dw)-.0015,.002)*pg);}
  col=mix(col,vec3(1.1,1.05,.95),kmA(abs(sdP-frP)-.002,.003)*step(uP2.w,.999)*step(.001,uP2.w));
  col*=1.035;
  // paper should glow to the corners: offset most of the composite's vignette
  col*=1./max(1.-.3*dot(p0,p0),.5);
  // global hue nudge
  float hu=.08*sin(TAU*uHue),ch=cos(hu),shh=sin(hu);vec3 kq=vec3(.57735);
  col=col*ch+cross(kq,col)*shh+kq*dot(kq,col)*(1.-ch);
  // a little extra saturation: the procession is denser now, and its cream paper must not wash the bands out
  col=max(mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,1.38),0.);
  fragColor=vec4(col,0.);
}
`;
