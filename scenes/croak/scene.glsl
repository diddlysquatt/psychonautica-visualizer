/* CR0AK | a bass solo in the flooded bromeliads
   Near bank of five dart frogs, smaller answering rank behind it. Each pool reflects
   its own choir. Pull back through more banks, push in to the eye and throat lacquer.
   The head and folded limbs are separate rounded volumes with a shared wet key light.
   Bass and sub stretch the throat, mids articulate vowels, highs unfurl the rushes,
   hats pass an eyelid wave. Kicks bend both reeds. Snares release a tucked pair of
   legs. The build compresses the knees, an impact shifts the rear rank one place,
   and a section hands the solo to a neighbour. Home 1, far .56, close 1.38.
   P1 bass, mid, high, kick. P2 hat, snare, spring age, blink age.
   P3 crossing age, strength, completed crossings, solo x. P4 blink row, breath, phrase, build.
   P5 fold, shuffle, hat clock, lean. M1 holds the five arrangement weights, answering
   side, kick compression, impact envelope and snare swing. M2 carries entry light and hat phase. */
const R_CROAK = `
const vec3 ink=vec3(.002,.0009,.006);
const vec3 pearl=vec3(1.28,1.34,1.38);

float sq(float x){return x*x;}
float d2(vec2 p){return dot(p,p);}
// Linear coverage over a pixel footprint. The same ramp also softens small glints.
float cover(float d,float w){return clamp(.5-.62*d/w,0.,1.);}
float oval(vec2 p,vec2 r){return (length(p/r)-1.)*min(r.x,r.y);}
float stick(vec2 p,vec2 a,vec2 b){
  vec2 u=b-a;
  return length(p-a-u*clamp(dot(p-a,u)/max(dot(u,u),.00001),0.,1.));
}
float joinD(float a,float b,float k){
  float h=max(k-abs(a-b),0.);
  return min(a,b)-h*h*.25/k;
}
void coat(inout vec3 dst,vec3 pigment,float d,float line,float px){
  dst=mix(dst,ink,cover(d-line,px));
  dst=mix(dst,pigment,cover(d,px));
}
float scallop(vec2 p,float px){
  return cover(oval(p,vec2(.042,.014)),px);
}

#if HD>=1
// The grains are fixed on the skin. The highlight rolls over them as the
// chorus leans, so a held note can travel over a still cheek without crawl.
float polish(){return smoothstep(.63,1.08,uDetail);}
vec3 lacquer(vec3 c,vec2 uv,float seed,float px,float face){
  vec2 g=uv*43.+seed*47.;
  float k=h21(floor(g));
  vec2 v=fract(g)-.5+.28*(fract(k*vec2(31.,13.))-.5);
  float amount=polish()*(1.-smoothstep(.09,.31,px*43.));
  float grain=cover(length(v)-.19-.136*k,px*43.);
  float track=uv.x+.136*sin(8.*uv.y+seed)+.21*sin(TAU*uP4.z+seed*7.)-.1*uP5.w;
  float light=exp(-58.*track*track);
  vec3 glint=mix(vec3(.26,.47,.53),vec3(1.03,.82,.46),uP1.z);
  vec3 wet=c*(.974+.051*k-.15*grain);
  wet+=glint*(.016+.164*light)*grain*(.22+.78*k);
  wet+=glint*.18*light*face*smoothstep(.05,.184,uv.y);
  return mix(c,wet,amount);
}

// The two lenses sit on opposite sides of a tangent. Shade only the one
// on this side of it. Each has its own lip, refraction and pin reflections.
void dewPair(inout vec3 col,vec2 p,float r,float px){
  float small=step(.052,-dot(p,vec2(.5,.866)));
  p+=small*vec2(.04,.07);
  r=mix(r,.016,small);
  vec2 a=p/r;
  float z=length(a);
  vec3 lens=col*(.65-.48*a.y)+vec3(.018,.087,.104);
  lens+=vec3(.14,.41,.28)*cover(abs(z-.81)-.09,px/r)*smoothstep(.1,.8,-a.y);
  lens+=pearl*(cover(length(a-vec2(-.28,.34))-.22,px/r)+.6*cover(length(a-vec2(.093,.53))-.089,px/r));
  col=mix(col,mix(lens,ink,.65*smoothstep(.81,1.,z)),cover(z-1.,px/r)*polish());
}
#endif

// 0 gold, 1 strawberry, 2 violet, 3 lime, 4 emerald, 5 azure, 6 bumblebee,
// 7 orange, 8 midnight with blue legs, 9 mint on bronze.
float isKind(float f,float k){return 1.-step(.5,abs(f-k));}
vec3 pigment(float f){
  vec4 a=1.-step(vec4(.5),abs(f-vec4(1.,2.,3.,4.)));
  vec4 b=1.-step(vec4(.5),abs(f-vec4(5.,6.,7.,8.)));
  return vec3(dot(a,vec4(1.07,.365,.47,.008))+dot(b,vec4(.004,1.12,1.23,.019)),
              dot(a,vec4(.063,.032,.98,.79))+dot(b,vec4(.459,.945,.284,.061)),
              dot(a,vec4(.061,1.04,.012,.366))+dot(b,vec4(1.06,.012,.013,.139)))
         +isKind(f,0.)*vec3(1.04,.788,.012)+isKind(f,9.)*vec3(.166,.98,.696);
}

// A single marking field spans each pair of thighs and forearms.
vec3 skin(vec2 p,float family,float id,vec3 base,float amount,float px){
  vec2 q=p*vec2(6.6,7.7)+vec2(id*9.,id*4.);
  q+=.136*sin(q.yx*2.34+id);
  vec2 u=fract(q)-.5;
  float h=h21(floor(q)+id*42.);
  u+=.29*(fract(h*vec2(73.1,21.7))-.5);
  float spot=cover(length(u*vec2(.84,1.08))-.137-.216*h,px*7.8)*smoothstep(.11,.33,h);
  float stripe=isKind(family,6.);
  float streak=sin(mix(29.*p.x,21.*p.y+2.2*abs(p.x),stripe)+sin(p.y*18.+id*25.)+id*26.);
  float ribbon=cover(streak+.18-.29*stripe,px*26.);
  float marble=cover(streak*.58+sin(31.*p.y+3.*sin(p.x*17.+id*9.))+.24,px*47.);
  float pink=isKind(family,2.), mint=isKind(family,9.), jeans=isKind(family,8.);
  float mask=spot*mix(.52,1.,step(.5,family));
  mask=mix(mask,ribbon,isKind(family,3.)+pink+stripe+jeans);
  mask=mix(mask,marble,isKind(family,4.)+mint);
  vec3 dark=vec3(.009,.005,.021)+pink*vec3(1.16,.012,.31)+mint*vec3(.34,.099,.025)+jeans*vec3(.018,.33,1.25);
  return mix(base,dark,mask*amount);
}

// Thumb-sized adhesive pads in a fan. The digits change angle together in flight.
void digits(inout vec3 col,vec2 p,vec3 hue,float px){
  float i=clamp(floor(p.x/.058+.5),-1.,1.);
  vec2 c=vec2(.058*i,-.050+.018*i*i);
  vec2 a=p-c;
  float b=stick(p,vec2(i*.017,.026),c);
  float d=joinD(b-.018,length(a)-.031,.012);
  vec3 pad=hue*(.48+.52*cover(d+.013,.014))+.078*hue.brg;
  pad+=vec3(.13,.14,.15)*cover(abs(d+.008)-.003,px)*smoothstep(-.006,.012,a.y);
  pad+=.68*pearl*cover(length(a-vec2(-.009,.012))-.008,px);
  coat(col,pad,d,.007,px);
}

// The palm and heel mirror as a pair. The back thigh and foot form a folded Z.
void legs(inout vec3 col,vec2 q,vec3 hue,vec3 markings,float fly,float px){
  vec2 p=vec2(abs(q.x),q.y);
  vec2 knee=vec2(.374+.048*fly,.258+.038*fly);
  vec2 heel=vec2(.285+.06*fly,.072-.09*fly);
  vec2 foot=vec2(.395+.050*fly,.045-.114*fly);
  vec2 v=rot(-.80)*(p-mix(heel,knee,.55));
  float thigh=oval(v,vec2(.186,.105));
  float shank=stick(p,knee,heel)-.071;
  float d=joinD(min(thigh,shank),stick(p,heel,foot)-.042,.035);
  vec3 c=markings;
  c*=.25+.6*smoothstep(0.,.082,-d)+.14*cover(-p.y+.2,.09);
  c+=vec3(.09,.16,.23)*cover(abs(d+.014)-.006,px)*smoothstep(.34,.46,p.x);
#if HD>=1
  c=lacquer(c,q,.38,px,0.);
#endif
  c+=.54*pearl*scallop(v-vec2(.074,.063),px);
  coat(col,c,d,.012,px);
  digits(col,rot(.22)*(p-foot),hue,px);
}

// Oblique key and a reflected strip of sky. A closed lid follows the eye turret.
void eyes(inout vec3 col,vec2 p,vec2 look,float blink,vec3 hue,float id,float px){
  float w=.128, lid=max(.026,1.-blink);
  float close=blink* (.018-2.*p.x*p.x);
  vec2 e=vec2(p.x,(p.y-close)/lid);
  float d=length(e)-w;
  float aa=px/lid;
  vec2 g=p-look*.79;
  float r=length(g);
  vec3 iris=mix(vec3(.9,.32,.036),vec3(.015,.62,.65),smoothstep(.4,.68,id));
  iris=mix(iris,hue,.32)*(.75-4.1*p.y);
#if HD>=1
  float a=atan(g.y,mix(.00001,g.x,step(.00001,abs(g.x))));
  iris*=.89+.11*sin(47.*a+sin(a*8.))*smoothstep(.75,1.5,uDetail);
#endif
  float dI=length(p)-.115;
  vec3 eye=mix(ink,iris*mix(.18,1.24,smoothstep(-.06,.07,-p.y)),cover(dI,px));
  eye+=.48*pearl*cover(abs(dI+.004)-.003,px)*smoothstep(.033,.125,-p.y);
  eye=mix(eye,vec3(.0012,.0006,.003),cover(length(g*vec2(.96,1.055))-.091,px));
  eye+=vec3(.07,.14,.25)*smoothstep(.005,.088,p.y)*cover(r-.103,px);
  eye+=vec3(.12,.23,.34)*cover(abs(r-.094)-.004,px)*smoothstep(.04,.1,-p.y);
#if HD>=1
  look+=.015*vec2(sin(TAU*uP4.z+id),uP1.y-.5)*polish();
  eye+=vec3(.1,.24,.35)*cover(abs(r-.091)-.004,px)*smoothstep(.036,.082,g.y)*polish();
#endif
  eye+=pearl*(1.18*cover(length(p-look*.63-vec2(-.037,.048))-.034,px)+.79*cover(length(p-look*.63-vec2(.023,.068))-.014,px));
  eye+=vec3(.45,.77,1.)*cover(length(p-look*.63-vec2(.041,-.052))-.010,px);
  col=mix(col,ink,cover(d-.009,aa));
  col=mix(col,eye,cover(d+.003,aa)*(1.-smoothstep(.72,.97,blink)));
  float lash=stick(vec2(p.x,p.y+1.9*p.x*p.x),vec2(-.092,.016),vec2(.092,.016))-.012;
  col=mix(col,ink,cover(lash,px)*smoothstep(.72,.96,blink));
}

// A broad smile, a dropped jaw and a round piping vowel share the same corners.
void mouth(inout vec3 col,vec2 p,float sing,float pipe,float id,float px){
  float w=mix(.165+.044*id,.078,pipe);
  float u=clamp(p.x/w,-1.,1.);
  float arch=(.035+.025*id)*(1.-pipe);
  float y=p.y+.065-arch*u*u+.023*u*(id-.5);
  float halfH=.006+sing*(.059+.017*pipe);
  float v=abs(y+(.35-.54*pipe)*halfH)-halfH*sqrt(max(0.,1.-u*u));
  float d=length(vec2(p.x-u*w,max(v,0.)))-.0075;
  d=mix(d,oval(vec2(p.x,y-.008),vec2(.082,.064+.016*sing)),smoothstep(.78,1.,pipe));
  vec3 throat=vec3(.069,.001,.022)*(.64-.46*u*u);
  vec2 t=vec2((p.x+.022*(1.-pipe))/w,(y+(.99-.54*pipe)*halfH)/halfH);
  vec3 tongue=mix(vec3(.62,.023,.082),vec3(1.,.127,.25),smoothstep(-.4,.55,t.y));
  throat=mix(throat,tongue,cover(length(t*vec2(1.3,1.26))-1.,px/halfH)*smoothstep(.13,.4,sing));
  col+=vec3(.14,.055,.03)*cover(abs(d-.015)-.004,px)*step(y,0.);
  coat(col,throat,d,.007,px);
}

// Air sac. Its rim is lit from below through a thin membrane, with arcing pleats.
void sac(inout vec3 col,vec2 q,vec3 hue,float air,float gold,float px){
  float r=.077+air*(.242+.085*gold);
  vec2 b=(q-vec2(0.,.339+.063*air))/vec2(r,r*.94);
  float l=length(b),z=sqrt(max(0.,1.-l*l));
  vec3 hot=mix(vec3(1.0,.218,.041),vec3(1.15,.68,.022),gold);
  vec3 fruit=mix(hue,hot,.33+.57*gold);
  vec3 shade=fruit*(.16+.91*z-.31*b.y-.16*b.x)+vec3(.088,.023,.028);
  float amber=smoothstep(.15,1.,l)*(.5+.5*b.y);
  shade=mix(shade,vec3(.97,.246,.029),.92*gold*amber);
  shade+=vec3(.55,.45,.208)*sq(max(z-.26*b.y-.12*b.x,0.))*(.36+.28*air);
  shade*=.31+.69*smoothstep(-.88,-.44,-b.y);
  shade+=vec3(.17,.067,.077)*smoothstep(.56,1.,l)*smoothstep(.3,.95,b.x);
  shade+=vec3(.39,.24,.085)*smoothstep(.53,.81,-b.y)*smoothstep(.27,.64,z);
  shade*=1.-.22*smoothstep(.76,1.,l);
  float glint=cover(oval(rot(-.66)*(b-vec2(-.57,.38)),vec2(.24,.073)),px/r);
  shade+=vec3(1.28,1.42,1.02)*glint+.82*pearl*cover(length(b-vec2(-.39,.57))-.055,px/r);
  shade+=vec3(.68,.77,.56)*cover(abs(l-.9)-.019,px/r)*smoothstep(.12,.7,-b.y);
#if HD>=1
  float rib=sin(27.*b.x/(.56+.54*z)+.6*b.y);
  float veins=smoothstep(.24,.85,l)*smoothstep(.72,1.5,uDetail);
  shade.g+=.055*rib*veins;
  shade+=vec3(.39,.24,.18)*cover(abs(l-.833)-.009,px/r)*smoothstep(.46,.74,b.x);
  vec2 bead=b-vec2(.604,-.237);
  float dew=length(bead);
  vec3 lens=shade*(.76-4.*bead.y)+pearl*.73*cover(length(bead-vec2(-.019,.029))-.016,px/r);
  shade=mix(shade,lens,cover(dew-.072,px/r)*veins);
  shade+=vec3(.48,.2,.08)*cover(oval(rot(.42)*(b-vec2(.25,-.65)),vec2(.25,.048)),px/r);
#endif
  coat(col,shade,(l-1.)*r,.012,px);
}

// The eyes sit proud of the skull. Face markings thin out over the muzzle.
void frog(inout vec3 col,vec2 q,float family,float id,float air,float voice,
          float tilt,vec2 look,float blink,float fly,float chub,float hold,float px){
  vec3 hue=pigment(family);
  float gold=1.-step(.5,family);
  vec3 limb=mix(hue,vec3(.009,.112,1.12),isKind(family,1.)+isKind(family,8.));
  vec2 m=vec2(abs(q.x),q.y);
  float sway=look.x*.53;
  float chin=.493+air*(.147+.132*gold)+voice*.062+.047*id;
  vec2 p=rot(tilt)*(q-vec2(sway,chin));
  // Low broad cheeks, button faces, round domes and a much smaller golden head.
  p.x*=mix(1.116-.157*chub,1.,gold);
  p.y*=mix(.89+.232*chub,.976,gold);
  p.x*=1.+.09*clamp(p.y,-.2,.2);
  float side=sign(p.x);
  vec2 s=vec2(abs(p.x),p.y);
  vec2 e=vec2(p.x-side*(.223+.034*chub),p.y-.115-.017*id);
  float skull=oval(p,vec2(.41,.25-.047*chub));
  float brow=length(e)-.166;
  float d=joinD(skull,brow,.086);
  // The same pixel sees either cheek or body. Evaluate the spots and
  // streaks once, then reuse the result on the limb behind the ink outline.
  float face=1.-step(.006,d);
  float mask=smoothstep(.111,.209,length(p*vec2(1.,1.53)))*(.6+.4*smoothstep(-.08,.07,p.y));
  vec3 markings=skin(mix(q,p+vec2(0.,.4),face),family,id,
                     mix(limb,hue,face),mix(1.,mask,face),px);
  if(q.y<.56){
    legs(col,q,limb,markings,fly,px);
    float torso=oval(q-vec2(0.,.328),vec2(.285+.06*chub,.29+.026*chub));
    coat(col,hue*(.22+.42*cover(torso+.07,.08)),torso,.009,px);
  }
  vec2 palm=vec2(.174+(.071+.093*gold)*air+.214*fly,.044+fly*(.365+.102*sign(q.x)));
  float grip=hold*step(0.,q.x)*(1.-fly);
  palm=mix(palm,vec2(.339,.304),grip);
  if(q.y<.8){
    vec2 elbow=vec2(.27+.109*air*gold+.072*fly,.228+.068*fly);
    float arm=joinD(stick(m,vec2(.21,chin-.075),elbow)-.069,stick(m,elbow,palm)-.054,.034);
    vec3 a=markings*(.31+.66*smoothstep(.0,.056,-arm));
    a+=.56*pearl*cover(length(m-elbow-vec2(.028,.019))-.014,px);
    coat(col,a,arm,.01,px);
  }
  sac(col,q,hue,air,gold,px);
  if(grip>.001){
    float stem=q.x-.311-.107*q.y;
    coat(col,vec3(.16,.65,.078)*(.75-11.*stem),max(abs(stem)-.04,abs(q.y-.367)-.389),.008,px);
  }
  digits(col,rot(.15-1.77*fly-1.42*grip)*(m-palm),limb,px);

  if(d<.025+px){
    float z=sqrt(max(0.,1.-d2(p/vec2(.442,.243))));
    vec3 a=markings;
    float edge=smoothstep(.0,.075,-d);
    float under=smoothstep(.0,.056,length(e)-.12);
    a*= (.42+.62*z+.68*p.y-.32*p.x)*(.46+.54*edge)*(.5+.5*under);
    a+=hue*(.064+.24*cover(brow-skull,.05))*smoothstep(-.1,.21,p.y);
    a+=vec3(.098,.112,.152)*smoothstep(.036,.16,p.y)*(1.-smoothstep(-.13,.13,p.x))*edge;
    a+=hue.bgr*.132*smoothstep(.08,.17,-p.y)*edge;
    // Cool bounce at the lower jaw, bright cuts round the lobes and above the nose.
    a+=vec3(.058,.11,.18)*cover(abs(d+.016)-.006,px)*smoothstep(.03,.15,-p.y);
    a+=pearl*.66*cover(abs(d+.025)-.008,px)*smoothstep(.158,.256,p.y)*(1.-smoothstep(-.055,.065,e.x));
    a+=pearl*.48*scallop(rot(-.13)*(p-vec2(-.048,.151)),px);
    a+=vec3(.29,.16,.081)*cover(length(p-vec2(.021,.155))-.011,px);
    vec2 cheek=s-vec2(.279,-.065);
    a=mix(a,vec3(1.,.081,.13),.66*cover(oval(cheek,vec2(.066,.03)),.018+px));
    a+=.46*pearl*cover(length(cheek-vec2(.027,.005))-.009,px);
    vec2 nose=rot(.55)*(s-vec2(.046,.016));
    a+=vec3(.19,.14,.064)*cover(length(nose+vec2(0.,.009))-.014,px);
    a=mix(a,ink,cover(oval(nose,vec2(.010,.016)),px));
#if HD>=1
    a=lacquer(a,p,id,px,1.);
    vec2 dew=(p-vec2(-.12,.102))*vec2(1.,1.26);
    float drop=length(dew);
    vec3 lens=a*(.76-19.*dew.y)+pearl*.74*cover(length(dew-vec2(-.006,.009))-.0048,px);
    a=mix(a,lens,cover(drop-.018,px)*smoothstep(.7,1.5,uDetail));
    // Dew on the brow and a little elliptical caustic over the far cheek.
    vec2 browDrop=e+vec2(.076,-.124);
    a+=pearl*.63*cover(oval(rot(-.42)*browDrop,vec2(.019,.007)),px);
    a+=pearl*.5*cover(length(browDrop-vec2(.028,.013))-.006,px);
    a+=vec3(.27,.23,.22)*cover(oval(cheek+vec2(.015,.003),vec2(.019,.006)),px);
#endif
    coat(col,a,d,.013,px);
    eyes(col,e,look,blink,hue,id,px);
    mouth(col,p,voice,smoothstep(.5,.85,id)*smoothstep(.19,.76,voice),id,px);
  }
}

// Tapered blades. The two halves catch different colours and share a vein.
void blade(inout vec3 col,vec2 p,float w,float len,float bend,vec3 c,float px){
  float t=clamp(p.y/len,0.,1.);
  float x=p.x+bend*t*t;
  float width=w*(.025+4.*t*(1.-t));
  float d=max(abs(x)-width,max(-p.y,p.y-len));
  vec3 a=c*(.37+.45*t+.31*step(0.,x));
#if HD>=1
  float v=x/width;
  a+=c*(.21*abs(v)-.05);
  float ribs=abs(fract(10.*t-.64*abs(v))-.5);
  a*=1.-.26*cover(ribs-.06,.05+px*15.)*smoothstep(.06,.48,abs(v));
#endif
  a+=c*.51*cover(abs(x)-.005,px);
#if HD>=1
  a+=c*.44*cover(abs(d+.008)-.003,px);
#endif
  coat(col,a,d,.007,px);
}

// Stained indigo foliage, curled fiddleheads, and bioluminescent flower spikes.
vec3 grove(vec2 p,float bank,float px){
  float h=smoothstep(.24,2.35,p.y);
  vec3 col=mix(vec3(.037,.009,.077),vec3(.118,.032,.17),h);
  float idx=floor(p.x/.68), seed=h21(vec2(idx,bank+2.63));
#ifdef PHONE
  vec3 sky=vec3(.17,.18,.41);
#else
  vec3 sky=pal(.3+.073*idx);
#endif
  // Silhouettes of large overlapping leaves behind the perches.
  vec2 f=vec2(fract(p.x/.94+.24)-.5,p.y-.024);
  float g=h21(vec2(floor(p.x/.94+.24),bank+.3));
#if HD>=1
  vec3 farLeaf=mix(vec3(.037,.14,.179),vec3(.234,.046,.132),g);
  blade(col,vec2(abs(f.x)-.054,f.y),.14,1.4+g*.97,-.32,farLeaf,px);
  blade(col,f,.16,1.93+.54*g,.095,farLeaf*.67,px);
#elif !defined(PHONE)
  blade(col,f,.241,1.91+.45*g,.072,vec3(.042,.121,.152),px);
#endif
  vec2 b=vec2((fract(p.x/.68)-.5)*.68,p.y-1.08+.17*seed+.188*uP1.w-.142*uP1.x+.096*uP2.y);
  vec3 tint=mix(vec3(.019,.215,.261),vec3(.284,.042,.226),seed);
  vec2 q=vec2(abs(b.x),b.y);
  blade(col,b-vec2(.0,.11),.094,1.09+.28*seed,.15-.3*seed,tint*.94,px);
  blade(col,q-vec2(.045,.1),.102,.81+.33*seed,-.217,tint*1.12,px);
  vec2 stem=b-vec2(.1,0.);
  float tip=.70+.175*seed+.322*uP1.z;
  stem.x+=.119*sin(4.*stem.y+seed*3.);
  float d=max(abs(stem.x)-.011,stem.y-tip);
  col=mix(col,tint*1.37,cover(d,px));
  vec2 bud=stem-vec2(0.,tip);
  float bead=length(bud);
  vec3 light=mix(vec3(.078,.79,.97),vec3(1.,.28,.074),seed);
  light=mix(light,sky,.17);
  float blossom=.018+.058*uP1.z;
#if HD>=1
  vec2 bract=vec2(abs(bud.x)-.047,bud.y+.046);
  float petal=oval(rot(.72)*bract,vec2(.028,.062));
  col=mix(col,light*(.26+.29*cover(petal+.013,.012)),cover(petal,px));
#endif
  col=mix(col,light*(.64+.46*uHigh+.47*uHat),cover(bead-blossom,px));
  col+=pearl*.75*cover(length(bud-vec2(-.013,.012))-.009,px);
#if HD>=1
  // Little chains of calyces growing down the flowering stem.
  float k=clamp(floor(-bud.y/.095),1.,5.);
  vec2 pip=vec2(bud.x*(mod(k,2.)*2.-1.)-.037,bud.y+(k+.45)*.095);
  float sepal=oval(rot(-.8)*pip,vec2(.052,.016));
  col=mix(col,light*(.43-.057*k),cover(sepal,px));
  col+=light*.64*cover(length(pip-vec2(.026,.019))-.01,px)*smoothstep(.7,1.5,uDetail);
#endif
#if HD>=1
  vec2 dewPoint=b-vec2(-.051,.952+.21*seed);
  dewPair(col,dewPoint,.029+.016*seed,px);
#endif
  col+=light*.16*exp(-bead*21.);
#if HD>=1
  vec2 m=p*vec2(4.,5.);
  float r=h21(floor(m)+bank);
  vec2 local=fract(m)-.5+.52*(fract(vec2(17.,54.)*r)-.5);
  float l=length(local);
  col+=mix(vec3(1.,.39,.04),vec3(.042,.65,1.),r)*smoothstep(.32,.82,r)*
       (.26+.43*uHigh+.77*uHat)*cover(l-.033-.032*r,px*5.);
#endif
  return col;
}

// The same function seats the toes and bends the rush. Each section changes
// its profile, from a skewed duet to two antiphonal banks to a single rostrum.
float bow(float x,float row,float bank){
  float principal=1.-step(.5,abs(bank));
  float centre=principal*exp(-3.7*x*x);
  float curve=cos((3.06-.34*row)*x+.79*bank);
  float side=clamp(x,-1.,1.);
  float choir=uM1[0].y*uM1[1].z*side;
  float dais=centre*(.067+.078*uP5.y+.112*uM1[1].y);
  float arch=.314+.065*curve+dais;
  arch+=.077*choir-.072*side*uM1[0].x-.08*(1.-centre)*uM1[1].x;
  float tier=1.097+.064*curve-.089*choir+.059*uM1[0].z-.096*uM1[1].x;
  float y=mix(arch,tier,row);
  y-=(.151+.035*curve+.057*row)*uP1.w;
  y+=.067*uP1.y*sin(4.5*x+row*3.+TAU*uP4.y)+.064*uP1.x*row;
  y+=.068*uP5.w*side*(1.-2.*row);
  // Rest the back toes on the fold. The lower singers settle by the
  // water so that their heads stay clear of the line even on the snare.
  return mix(y,.108+.967*row,uP5.x);
}
void reed(inout vec3 col,vec2 q,float row,float bank,float perch,float px){
  float y=q.y-perch+.028;
  float i=floor(q.x),rnd=h21(vec2(i+row,bank+.4));
  float side=2.*step(.5,rnd)-1.;
  vec2 b=vec2(side*(fract(q.x)-.5),y);
  vec3 jade=mix(vec3(.008,.36,.165),vec3(.14,.54,.024),rnd);
  if(abs(b.x)<.396 && abs(b.y)<.65){
    float k=clamp(1.06*uP1.z+.163*uP2.x,0.,1.);
    // Upper and lower blades meet under the reed. A pixel sees only one.
#ifdef PHONE
    blade(col,vec2(b.x+.028,b.y),.074,.22+.39*k,-.084-.24*k,jade,px);
#else
    float down=step(b.y,0.);
    blade(col,vec2(b.x+.028-.068*down,abs(b.y)),.074+.01*down,
          .22+.39*k-down*(.07+.23*k),-.084-.24*k+down*(.245+.399*k),
          jade*(1.-.31*down),px);
#endif
    vec2 tip=b-vec2(.056+.24*k,.22+.39*k);
    float drop=length(tip);
    col=mix(col,vec3(.38,.65,.035)*(.57+uHigh),cover(drop-.031,px));
    col+=pearl*.9*cover(length(tip-vec2(-.009,.014))-.01,px);
#if HD>=1
    vec2 dew=b-vec2(-.026+.37*(.084+.24*k),.614*(.22+.39*k));
    dewPair(col,dew,.031+.019*rnd,px);
#endif
  }
  float r=.046-.01*row;
  float v=y/r;
  vec3 rush=mix(vec3(.001,.038,.061),vec3(.149,.52,.065),smoothstep(-.96,.85,v));
  rush*=.83+.17*cos(16.*v+sin(q.x*9.));
  rush+=vec3(.21,.32,.05)*cover(abs(v-.68)-.069,px/r);
  float joint=abs(b.x+.04);
  rush=mix(rush,vec3(.048,.17,.039),.85*cover(joint-.031,px));
  rush+=vec3(.25,.18,.027)*cover(abs(joint-.026)-.005,px);
  coat(col,rush,abs(y)-r,.011,px);
}

#if HD>=1
// Pairs of wing cases on gold-green fireflies. The high register wakes them
// and the hat envelope picks out the two white tips.
void lanterns(inout vec3 col,vec2 p,float bank,float px){
  vec2 cell=p*vec2(1.73,2.06);
  float seed=h21(floor(cell)+bank+uSeed.z*8.);
  float ph=TAU*(seed+uP4.y);
  vec2 a=(fract(cell)-.5)*vec2(.578,.485);
  a-=vec2(.114*cos(ph),.064*sin(2.*ph)+.067*sin(TAU*uP4.z+seed*15.));
  vec2 wing=vec2(abs(a.x)-.016,a.y-.01);
  float body=length(a);
  float flick=cover(oval(rot(-.55)*wing,vec2(.017,.007)),px);
  float light=polish()*smoothstep(.16,.62,seed)*(.38+.62*uP1.z)*(.73+.24*sin(ph*3.));
  vec3 gold=mix(vec3(.53,1.05,.19),vec3(1.17,.52,.036),seed);
  col+=light*(gold*(.21*exp(-41.*body)+1.53*cover(body-.011,px))+
              pearl*(.36+.49*uHat)*flick);
}
#endif

// One index per actor, unchanged through the lane hand-off. The first pool
// is the only one with a gold singer. Other banks have their own spacing and cast.
void realm(){
  vec2 p=scr()/uZoom;
  float portrait=1.-smoothstep(.48,1.28,uRes.x/uRes.y);
  float size=mix(2.98,3.31,portrait)*mix(pow(uZoom,.44),1.,smoothstep(.42,1.,uZoom));
  p*=size;
  p.x*=1.+.16*portrait;
  float px=(.72+.11*portrait)*size/(uZoom*uRes.y);
  p.y+=.976-.076*portrait+.1*uP5.x;
  float bend=smoothstep(1.55,4.6,length(p-vec2(0.,.84)));
  p.y+=bend*(.205*sin(p.x*.965+.42*p.y)+.064*sin(p.x*1.94-.26*p.y));
  float bank=floor((p.y+.786)/3.35);
  float home=isKind(bank,0.);
  float pool=h11(bank+uSeed.w*13.);
  p.y-=bank*3.35;
  p.x+=bank*1.387+3.*pool*(1.-home);
  float depth=max(-p.y,0.);
  float time=TAU*uP4.y;
  float wave=sin(61.*depth+3.4*p.x+time)+.47*sin(133.*depth-7.5*p.x-2.*time);
  vec2 q=p;
  if(depth>0.){
    float chop=smoothstep(.018,.41,depth);
    q.y=depth*2.09+(.009+.004*uP1.w)*wave*chop;
    q.x+=(.014*wave+.004*sin(depth*167.-time))*chop;
  }
  float duet=uM1[0].x,banks=uM1[0].y,canon=uM1[0].z;
  float hush=uM1[1].x,solo=uM1[1].y,side=uM1[1].z;
  float kick=uM1[2].x,accent=uM1[2].y;
  // The stems fan out with breath and recoil about their roots on the kick.
  float tail=uM1[2].z, breath=uP1.x-.34;
  vec2 jungle=q;
  jungle.x+=sin(2.24*q.x+bank+.39)*(breath*.147-.215*kick+.115*tail)*smoothstep(.0,1.42,q.y);
  vec3 col=grove(jungle,bank,px);
  float age=uP3.x;
  float traverse=smoothstep(.114,1.019,age);
  float ranks=1.+step(.277,q.y);
#if HD>=1
  if(q.y>1.39 && uDetail>.63)ranks=3.;
#endif
  // Keep a single call site for the character painter. The same scene plays
  // on the phone with the close two ranks, even in a tight fold.
  int limit=int(ranks-step(1.94,q.y));
  for(int j=0;j<limit;j++){
    float layer=ranks-1.-float(j);
    float row=min(layer,1.), farRow=step(1.5,layer);
    vec2 stage=q;
#if HD>=1
    float distant=0.;
    if(farRow>.5){
      stage=(q-vec2(.136,1.336))/.53;
      distant=polish()*(1.-smoothstep(.004,.012,px));
    }
#endif
    // Shift each reed, feet and attached heads together before choosing a seat.
    // A shared lean can cross a boundary without shearing the face at its edge.
    float height=stage.y-mix(.294,1.114,row);
    float direction=1.-2.*row;
    float wind=.079*uP5.w+.092*tail*direction+.086*kick*direction;
    stage.x-=wind*smoothstep(-.068,.51,height);
    stage.x-=(.052*kick+.035*tail-.058*breath)*sin(1.67*stage.x+1.13*row);
    vec3 trees=col;
    float spacing=1.+(1.-home)*(.29*pool-.156);
    float room=home*(-.145+.222*uP5.y+.078*solo+.107*kick);
    float offset=room*(1.-row);
    float sway=(.056*uP5.w+.104*uM2[0].z+.125*uP1.z*sin(TAU*uP4.z+row)
                 +(.145*tail+.213*kick)*direction+.114*uP1.y+.099*breath*direction)*(1.-hush);
    float seat=mix(1.034-.074*portrait,.873+.059*canon,row)*spacing;
    float stagger=-.442+.087*sin(uSeed.z*TAU+bank*4.);
    float shift=row*(traverse+stagger+.175*banks*side+.184*breath);
    // Leave the centre between seats while the four-way mirror is active.
    float alignRow=uP5.x*row;
    stage.x=mix(stage.x,q.x,alignRow);
    shift=mix(shift,traverse-.5,alignRow);
    sway*=1.-alignRow;
    float centerX=stage.x-sway;
    float lane=floor((centerX-sign(centerX)*offset)/seat-shift+.5);
    float x=(lane+shift)*seat+sign(lane)*offset+sway;
    float index=mod(lane-row*uP3.z+210.,420.)-210.;
    float local=mod(index+3.,7.)-3.;
    float hero=isKind(index,0.)*(1.-row)*home;
    float id=h21(vec2(index+uSeed.x*12.,layer+bank*8.7+uSeed.z*5.));
    float kindSeed=mod(index+floor(pool*7.)+3.*layer,9.);
    float front=1.+mod(index-step(.5,index),5.);
    float back=1.+mod(2.+4.*index,10.);
    back=mix(back,6.,isKind(back,1.));
    back=mix(back,8.,isKind(back,5.));
    float family=mix(1.+kindSeed,mix(front,back,row),home*(1.-farRow)*(1.-step(2.5,abs(index))));
    family=mix(family,0.,hero);
    float pair=(1.-farRow)*(isKind(lane,-1.)*(1.-row)+isKind(lane,1.)*row);
    float answering=.5+.5*side*clamp(x,-1.,1.);
    float section=1.-.83*duet*(1.-pair)-.72*banks*(1.-answering)-.69*solo*(1.-hero);
    float singing=clamp(section+.38*accent,0.,1.);
    float dream=isKind(mod(index,6.),2.)*row*(1.-farRow);
    float hug=isKind(mod(index,8.),6.)*(1.-row);
    float peek=isKind(mod(index,9.),2.)*(1.-row);
    float awake=(1.-hush*(1.-hero))*(1.-dream*(1.-canon));
    float chub=fract(id*11.3+.19*family);
    float note=.5+.5*cos(time+id*TAU);
    float call=.5+.5*sin(TAU*uP5.z-1.16*index+row*2.43);
    float chatter=call*min(1.,2.5*uP2.x)*awake;
    float singer=.49+.51*smoothstep(.15,.86,.47*note+.17*sin(index*2.+TAU*uP4.z)+.26*row+.22);
    float reply=smoothstep(.07,.66,uP1.y)*singer*awake;
    float air=clamp(.038+.061*note+uP1.x*(.51+.198*(1.-row)+.51*id)*(.312+.705*singing)+.071*chatter,0.,1.);
    float goldAir=.078+.164*note+uP1.x*(1.25-.92*duet-.64*banks)+.31*solo+.26*hush;
    air=mix(air*awake,clamp(goldAir,.07,1.),hero);
    float voice=clamp(.026*note+(reply*1.22+.64*chatter)*singing+.59*hero*air,0.,1.)*awake;

    // The scout lands before the last voice in the canon. Identity travels
    // with the performer. Triggering a leap does not reset an unfinished arc.
    float scout=isKind(mod(lane+3.,7.),3.);
    float lead=age-(1.-scout)*(.17+.124*id+.051*mod(index,3.));
    float flight=smoothstep(.094,.717,lead);
    float jump=4.*flight*(1.-flight)*row;
    float crouch=smoothstep(-.014,.094,lead)*(1.-smoothstep(.094,.202,lead));
    crouch+=smoothstep(.62,.717,lead)*(1.-smoothstep(.717,.821,lead));
    float spring=smoothstep(.021,.48,uP2.z);
    float pop=4.*spring*(1.-spring)*(1.-smoothstep(0.,.15,age)*(1.-smoothstep(.86,1.14,age)))*awake;
    float bounce=pop*(.168+.106*id+.091*scout*row)*(1.-.92*hero);
    float arc=jump*(.173+.172*uP3.y)*(.87+.124*id+.082*scout);
    float floorY=bow(x,row,bank);
    float settle=uP5.x*(1.-row);
    float foot=floorY+(bounce+arc)*(1.-.72*farRow-settle);
    float fly=clamp(jump+pop*(.4+.6*row*scout),0.,1.);
    float scale=mix(.937,.754,row)*(.874+.11*id);
    float tiny=isKind(mod(index+layer*3.,8.),4.)*(1.-hero);
    scale*=spacing*(1.-.174*tiny-.075*portrait*(1.-row));
    scale=mix(scale,.536+.038*solo,hero);
    scale*=(1.-.119*fly)*(1.-.41*settle);
    float asleep=max(hush*(1.-hero),dream*(1.-canon))*(1.-fly);
    float turn=clamp((uP3.w-x)*1.45,-1.,1.);
    float pulse=sin(id*TAU+index*1.93);
    float compression=.981-.124*crouch*row-.08*uP4.w-.164*kick-.155*asleep;
    compression+=.088*air+.084*reply+.056*chatter+.125*uP2.y*awake;
    compression+=.097*(pair*duet+answering*banks)-.059*peek;
    vec2 f=(stage-vec2(x,foot))/scale;
    float perch=bow(stage.x,row,bank);
    float contact=clamp((perch-floorY)/scale,-.097,.097);
    f.y-=contact*(1.-fly)*(1.-smoothstep(.019,.34,f.y));
    f.y-=(compression-1.)*.568*smoothstep(-.12,.554,f.y);
    float lean=(.047*turn+.041*(chatter-.4*uP2.x)*pulse+.033*asleep)*(1.-fly);
    f.x-=lean*smoothstep(.04,.56,f.y);
    f=rot(.215*fly*(.44+scout*.56))*(f-vec2(0.,.35))+vec2(0.,.35);
    float tilt=.121*turn+.221*(id-.5)+.176*sin(time+index)*reply+.086*jump+
               (.193*uP1.z+.194*chatter+.153*uP2.y+.13*breath)*pulse+.12*uP5.w+.151*asleep;
    tilt=.48*sin(tilt*2.14);
    vec2 look=vec2(.041*turn,.021*(hero-row)+.019*fly);
    float delay=mod(index*mix(1.,-1.,step(1.5,uP4.x))+2.+2.*row,6.)*.077;
    float blink=1.-smoothstep(.027,.111,abs(uP2.w-delay-.142));
    blink=max(asleep,blink*(1.-.88*max(hero,fly)));
    float pixel=px*(1.+.887*farRow);
    if(abs(stage.y-perch)<.69)reed(col,stage,row,bank,perch,pixel);
    if(abs(f.x)<.609 && abs(f.y-.49)<.731){
      vec3 before=col;
      frog(col,f,family,id,air,voice,tilt,look,blink,fly,chub,hug,pixel/scale);
      float band=spec(.06+.88*(local+3.)/6.);
      float shine=(1.-.146*row)*(.94+.184*band+.12*uHat+.16*uHit+.14*uBass);
      shine*=.836+.286*section+.107*air+.19*hero-.104*asleep;
      col=mix(before,col*shine,step(.00001,length(col-before)));
      if(peek>.5){
        vec2 leaf=(stage-vec2(x,floorY))/scale-vec2(.084,-.039);
        blade(col,leaf,.176,.59+.115*uP1.z,-.198,vec3(.022,.51,.19),px/scale);
      }
    }
#if HD>=1
    if(farRow>.5){
      col=mix(trees,col*vec3(.53,.59,.78),distant*.82*step(.00001,length(col-trees)));
    }
    if(j==0)lanterns(col,q,bank,px);
#endif
  }
  if(depth>0.){
    vec3 lake=vec3(.094,.012,.119)+vec3(.024,.007,.06)*(.5+.5*wave);
    float ripple=.79+.132*wave+.11*sin(252.*depth+sin(9.*p.x)+time);
    col=mix(lake,col,(.71-.347*smoothstep(.068,.79,depth))*ripple);
    float ring=length(vec2(fract(p.x+.5)-.5,(depth-.164)*4.1));
    float radius=.32+.08*sin(time)+.084*uP1.w;
    float rippleD=abs(ring-radius)-.008;
    col+=vec3(.15,.274,.33)*cover(rippleD,px*3.);
    col+=vec3(.24,.093,.11)*cover(abs(depth-.012)-.004,px)*smoothstep(-.65,.94,sin(p.x*18.));
  }
  float shore=1.-smoothstep(.0,.19,min(p.y+.786,2.564-p.y));
  col=mix(col,vec3(.044,.009,.076),shore);
  fragColor=vec4(max(col,0.)*uM2[0].x,0.);
}`;
