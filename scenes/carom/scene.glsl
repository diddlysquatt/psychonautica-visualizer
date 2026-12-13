/* CAR0M. A pair of gilt volutes pours porcelain across a bed
   of bucket wheels. The ruby climbs against the fall. At wide angles the
   outer return appears, close in the wear, damascening and axle teeth show.
   P1 spring load / release / clap / opening at an arrival
   P2 buckets / rollers / pawls / elevator (turns)
   P3 ranks past left and right lip / diverter / tension
   P4 pawl lift / volley / solo / opening of the lower floor
   P5 ruby position / chain phase / return side. M1 marked cups. */
const R_CAROM = `
float px, fine, hand, bay;
const vec3 gold=vec3(1.,.47,.092), honey=vec3(1.,.70,.26);
const vec3 metal=vec3(.23,.39,.57), ink=vec3(.002,.0035,.009);
const vec3 sea=vec3(.008,.34,.42), lapis=vec3(.014,.097,.43);
const vec3 vermilion=vec3(.84,.024,.006), bone=vec3(.95,.78,.48);
const vec2 sun=vec2(-.65,-.76);
float sat(float f){return clamp(f,0.,1.);}
float sq(float f){return f*f;}
#if HD==0 || defined(PHONE)
// Linear pixel coverage for the base tier. Only one reciprocal per pixel.
float invPixel;
float edge(float d){return sat(.5-d*invPixel);}
#else
float edge(float d){return 1.-smoothstep(-.72*px,.72*px,d);}
#endif
float line(float d,float w){return edge(abs(d)-w);}
float rep(float v,float h){return v-h*floor(v/h+.5);}
float arg(vec2 p){return atan(p.y,p.x+1.e-5);}
vec2 unit2(vec2 p){return p*inversesqrt(max(dot(p,p),.00001));}
float box2(vec2 p,vec2 b,float r){
  vec2 d=abs(p)-b+r;
  return length(max(d,0.))+min(max(d.x,d.y),0.)-r;
}
// Work in mirrored coordinates but light both banks from one window.
float lit(vec2 n){return dot(n,vec2(hand*sun.x,sun.y));}
float glare(float x){float a=sat(x);a*=a;a*=a;return a*a;}
vec3 brass(float v,float w){
  float x=.5+.5*cos(5.7*v+w);
  vec3 c=gold*(.135+.24*x+.115*v)+honey*(.5*glare(x)+.81*glare(v));
  return c+vec3(.28,.27,.24)*glare(-v);
}
// A turned bead has a dark reflected belt, a strip light and a warm bounce.
vec3 bead(float t,float light,vec3 base){
  t=clamp(t,-1.,1.);
  float z=sqrt(max(0.,1.-t*t)), l=t*light+.4*z;
  float gl=glare(1.-abs(t+.30*light)*1.18);
#if HD==0 || defined(PHONE)
  return base*(.105+.71*sat(l)+.32*z+.54*glare(-l)-.23*sat(1.4-abs(t*9.-4.)))
       + (base+.32)*(.81*gl+1.22*glare(l));
#else
  return base*(.105+.71*sat(l)+.32*z+.54*glare(-l)-.23*line(t*9.-4.,.95))
       + (base+.32)*(.81*gl+1.22*glare(l));
#endif
}
vec3 fastener(vec2 a,float r,float turn){
  float d=length(a)/r;
#if HD==0 || defined(PHONE)
  vec2 v=rot(turn)*a;
  float cut=max(abs(v.y)-r*.089,abs(v.x)-r*.34);
  vec3 nut=metal*(.72-.54*v.y/r+.47*cos(v.y*.33));
  nut=mix(nut,ink,edge(cut));
  vec3 ring=honey*(.61+.48*lit(unit2(a))+.44*cos(d*16.));
  return mix(mix(ring,ink,edge((d-.56)*r)),nut,edge((d-.45)*r));
#else
  vec3 b=bead((d-.73)*4.,lit(unit2(a)),honey);
  b+=bone*.34*line((d-.82)*r,.9);
  b=mix(b,ink,edge((d-.56)*r));
  vec2 q=rot(turn)*a;
  float cut=max(abs(q.y)-r*.089,abs(q.x)-r*.34);
  vec3 m=metal*(.72-.54*q.y/r+.47*cos(q.y*.33));
  m+=vec3(.35,.45,.52)*line(cut-1.5,.88);
  return mix(b,m*mix(1.,.1,edge(cut)),edge((d-.45)*r));
#endif
}
vec3 glaze(float id){
  vec3 a=mix(vec3(.001,.58,1.12),vec3(1.22,.38,.003),step(.5,id));
  vec3 b=mix(vec3(.002,.78,.41),vec3(1.07,.924,.732),step(2.5,id));
  return mix(a,b,step(1.5,id));
}

// Cut the windows of the blue deck all the way through to a second
// transmission. A larger stand-off from the lens gives the back plate
// its own parallax on the zoom journey and below the parting leaves.
#if HD>=1 && !defined(PHONE)
vec3 transmission(vec2 a){
  vec2 q=a/(1.+.24*uZoom)+vec2(48.+16.*hand,52.);
  vec2 cell=floor((q+vec2(186.,154.))/vec2(372.,308.));
  vec2 b=q-cell*vec2(372.,308.);
  float sense=1.-2.*mod(cell.x+cell.y,2.);
  float d=length(b),h=arg(b)+sense*uP2.y*TAU*.5;
  float tooth=smoothstep(-.24,.37,sin(h*36.));
  float rail=abs(b.x)-167.;
  float link=rep(b.y+uP2.z*154.*sense,22.);
  float key=length(vec2(rail,link));
  vec3 c=ink+metal*.044;
  c=mix(c,gold*(.34+.19*cos(rail*.39)),line(rail,8.));
  c=mix(c,metal*(.53+.31*sin(link*.33)),edge(key-7.4));
  c*=1.-.81*edge(key-3.1);
  vec3 base=mix(sea,vec3(.45,.065,.135),step(0.,sense));
  float l=lit(unit2(b));
  float spoke=abs(sin(h*5.))*(d*.2);
  float w=max(abs(d-84.)-27.,7.-spoke);
  vec3 drum=base*(.47+.33*l+.27*cos(h*10.));
  drum=mix(drum,ink,edge(w));
  drum=mix(drum,gold*(.56+.22*l),line(w,2.5));
  drum=mix(drum,brass(l,.38),line(d-121.,5.));
  drum+=bone*.43*line(d-49.,2.2);
  drum=mix(drum,metal*(.47+.38*tooth),edge(130.-d));
  drum=mix(drum,brass(l,1.7),edge(d-32.));
  float cam=length(b-17.*vec2(cos(uP2.z*TAU),sin(uP2.z*TAU)));
  drum=mix(drum,metal*1.5,edge(cam-10.));
  return mix(c,drum,edge(d-136.-tooth*11.))*(.59+.22*uHigh);
}

// Reflect the actual moving geometry. Project a reflected ray from the
// enamel onto the plane of the wheel faces and the raised feed plate.
// The mirror uses the same centres, opening, spiral, cup pitch and hand
// as the primary view. Broaden the small reflected teeth by footprint.
vec2 mirrorPos, mirrorAxle, mirrorCup;
vec3 mirrorMachine(vec3 r,float sphere,float soft){
  vec2 ray=r.xy*vec2(hand,1.);
  float horizon=max(abs(r.z),.12);
  vec2 at=mirrorPos+ray*((sphere+38.)/horizon);
  at.x=abs(at.x);
  vec2 a=at-mirrorAxle;
  float h=arg(a), d=length(a);
  float t=mod(h-2.76,TAU);
  float band=abs(rep(d-346.+32.*t,32.*TAU));
  float blur=clamp(soft*100./horizon,2.,19.);
  float lip=1.-smoothstep(12.,12.+blur,abs(band-55.));
  vec3 m=vec3(.04,.105,.18)+.71*gold*lip;
  float drum=cos((h+TAU*uP2.y)*26.);
  m=mix(m,honey*(.55+.4*drum),1.-smoothstep(101.,146.,d));
  vec2 b=at-mirrorCup;
  float a0=arg(b)+uP2.x*TAU;
  float cups=length(vec2(length(b)-166.,rep(a0,TAU/16.)*166.));
  m=mix(m,metal*.75,1.-smoothstep(121.,135.,length(b)));
  m=mix(m,gold*1.45,1.-smoothstep(6.,6.+blur,abs(cups-25.)));
  float chain=abs(at.x-30.);
  m=mix(m,honey,1.-smoothstep(6.,6.+blur,chain));
  vec2 p=rot(-.59*(1.-uP1.z))*(at-vec2(289.,mirrorAxle.y+113.));
  float bar=box2(p+vec2(145.,0.),vec2(145.,27.),13.);
  m=mix(m,mix(vermilion,bone,step(-68.,p.x)),1.-smoothstep(0.,blur,bar));
  return m*smoothstep(.13,.38,horizon);
}

// A turned cam and a little crank. The eye at the end of the connecting
// rod is held to the rotating pin. The other end slides in a straight bed.
vec3 escapement(vec3 c,vec2 a,float d,float rev,float l){
  float r=TAU*uP2.y;
  vec2 pin=vec2(cos(r),sin(r))*24.;
  vec2 slide=vec2(pin.x+sqrt(max(0.,sq(47.)-sq(pin.y))),0.);
  vec2 rod=slide-pin;
  vec2 q=a-pin;
  float bar=length(q-rod*sat(dot(q,rod)/2209.));
  float stud=length(q);
  float rim=length(a-.48*pin);
  vec3 hub=mix(metal*.28,brass(l,1.55),edge(rim-30.));
  hub*=1.-.56*line(rim-24.,2.4);
  c=mix(c,hub,edge(d-38.));
  float cut=box2(a-vec2(47.,0.),vec2(29.,10.),4.);
  c=mix(c,ink,edge(cut));
  float spring=rep(6.*(a.x-slide.x)/(89.-slide.x)+a.y*.023+.15*uP4.x,1.);
  float wire=max(abs(spring)*(89.-slide.x)/6.-1.54,max(abs(a.y)-7.,max(a.x-88.,slide.x-a.x)));
  c=mix(c,metal*(.88-.49*sin(a.y*.29)),edge(wire));
  c=mix(c,metal*(.84-.44*sin(a.y*.27)),edge(length(a-slide)-9.));
  c=mix(c,ink,edge(bar-8.));
  c=mix(c,honey*(.83+.45*cos(bar*.79)),edge(bar-5.));
  c=mix(c,bead((stud-8.)*.28,lit(unit2(q)),gold),edge(stud-11.));
  c=mix(c,ink,edge(stud-4.));
  float tooth=abs(rep(rev,TAU/26.))*110.;
  c+=bone*.57*line(tooth-4.5,1.1)*line(d-109.,5.);
  return c;
}
#endif

// Keep only the top sphere. Every marble, including the ruby, gets the
// same optical treatment, once, after the metalwork has been composited.
vec4 ball;
float pigment, roll;
void setBall(vec2 q,float radius,float id,float phase,float special){
  float a=edge(length(q)-radius);
  if(a>0.){
    ball=vec4(q.x*hand,q.y,radius,a);
    pigment=id+8.*special;
    roll=phase;
  }
}
vec3 porcelain(){
  float ruby=step(7.5,pigment);
  float badge=max(0.,pigment-3.)*(1.-ruby);
  vec3 enamel=glaze(pigment);
  vec2 q=ball.xy/max(ball.z,1.);
  float z=sqrt(max(0.,1.-dot(q,q)));
  vec3 n=vec3(q,z);
  float soft=px/max(1.,ball.z);
  float light=dot(n,vec3(-.48,-.62,.615));
  float fres=sq(1.-z), lower=sat(dot(q,vec2(.38,.84)));
  vec3 paint=mix(enamel,vec3(1.4,.002,.021),ruby);
  vec3 r=2.*z*n-vec3(0,0,1);
  if(badge>.5){
    float meridian=abs(dot(n,vec3(.69*cos(roll),.724,.69*sin(roll))));
    vec3 stripe=mix(lapis,sea,step(1.5,badge));
    stripe=mix(stripe,vermilion,step(2.5,badge));
    paint=mix(paint,stripe,1.-smoothstep(.18,.26+soft,meridian));
    paint=mix(paint,gold,1.-smoothstep(.013,.063+soft,abs(meridian-.37)));
  }
  float belt=abs(dot(n,vec3(.69,.414,-.595))+.28);
  if(ruby>.5){
    float worn=.007*sin(64.*q.x+roll)*sin(87.*q.y-roll);
    paint=mix(paint,vec3(.32,.009,.002),.72*(1.-smoothstep(.018,.038+soft,abs(belt-.061)+worn)));
    paint=mix(paint,honey,.76*(1.-smoothstep(.011,.024+soft,belt+worn)));
  }
#if HD>=1 && !defined(PHONE)
  // A paint stripe rotates with the shell, including the chips. Apply
  // it before the window highlights so the clear glaze spans the wear.
  float macro=smoothstep(20.,47.,ball.z/px)*(1.-ruby);
  vec3 axis=vec3(.707*cos(roll*.5),.707,.707*sin(roll*.5));
  float lat=dot(n,axis);
  float chip=h21(floor(vec2(dot(n,vec3(axis.z,0.,-axis.x))*65.,lat*108.)));
  float mark=abs(abs(lat+.22)-.067);
  float edgewear=smoothstep(.04,.48,chip);
  float trace=(1.-smoothstep(.018,.032+soft,mark))*edgewear;
  paint=mix(paint,mix(bone,lapis,step(.6,enamel.g)),macro*trace*.77*fine);
#endif
  vec3 c=paint*(.124+1.21*sat(light+.16)+.32*sat(light)*z+.24*glare(lower+.10));
  c+=paint*paint*.31*sq(lower)*z;
  float sweep=glare(1.-abs(r.y+.35*r.x+.16)*1.6);
  c+=vec3(.23,.26,.31)*sweep*sat(-q.y-.21);
  c+=paint*glare(1.-abs(z-.30)*1.35)*.48*lower;
  c+=.46*paint*glare(1.-1.34*abs(z-.42))*sat(q.y+.29);
  c=mix(c,vec3(.055,.086,.14)+paint*.35,fres*.86);
  // The awning is reflected across the upper hemisphere, with a second,
  // sharper window and the two curving rails at grazing incidence.
  vec2 w=rot(-.36)*(q-vec2(-.325,-.476));
  float d=box2(w,vec2(.214,.103),.070);
  float window=1.-smoothstep(-.031-soft,.028+soft,d);
  float g=glare(1.-dot(w,w)*1.85);
  c+=vec3(.41,.48,.63)*g+vec3(2.3,2.45,2.5)*window;
  c+=vec3(1.34,1.52,1.66)*glare(1.-1.94*length(q-vec2(.081,-.645)));
  c+=vec3(.85,.72,.56)*glare(1.-2.2*length(q-vec2(.54,.57)));
  float rail=abs(r.x+.31*r.y+.13*sin(roll))-.43;
  float rim=smoothstep(.17,.79,-r.z);
  c+=rim*(vec3(.20,.3,.46)+paint*.3)*sat(.42-r.y);
#ifndef PHONE
  c+=mix(vec3(.17,.26,.38),bone,.64)*(.25+.45*ruby)*
    (1.-smoothstep(.012,.042+soft,abs(rail)))*smoothstep(-.22,.68,q.y+.17);
  c+=vec3(.61,.39,.18)*glare(1.-2.1*abs(r.z+.39))*sat(q.y+.17);
#if HD>=1 && !defined(PHONE)
  vec3 reflected=mirrorMachine(r,ball.z,soft);
  float silver=smoothstep(.15,.81,-r.z);
  c=mix(c,reflected+c*.53, (.18+.30*silver+.11*ruby)*fine);
  // Fine glazing, the mullions of the overhead windows and the reflected
  // gold rim of a neighbouring ball. Small features retire by footprint.
  float pinlight=glare(1.-abs(r.z-.235)*1.67);
  float crosslight=glare(1.-abs(r.x+.53-.08*sin(roll))*1.58);
  c+=vec3(.86,.69,.51)*pinlight*crosslight*fine;
  c+=vec3(.13,.16,.26)*fres*(.42+.41*sin(5.*r.y+roll))*fine;
  c+=vec3(.69,.77,1.)*glare(1.-abs(r.y+.78+.13*r.x)*2.)*sat(-q.x-.16)*fine;
  c*=1.-.42*window*fine*(1.-smoothstep(.006,.016+soft,abs(w.x+.078)));
  float pin=abs(dot(n,vec3(.36,.87,-.336))+.38+.17*sin(roll));
  c+=paint*.24*fine*(1.-smoothstep(.004,.024+soft,pin));
#endif
#endif
  return c*(.89+.11*smoothstep(.0,.24,z));
}

// Behind the spill, smaller, darker gears are visible through the spokes.
// Their centers are offset by half a pitch on alternate rows.
vec3 cellar(vec2 p){
  float row=floor((p.y+120.)/252.);
  vec2 a=vec2(rep(p.x+row*139.,278.),rep(p.y-6.,252.));
  float d=length(a), h=arg(a), phase=uP2.x*TAU;
  float s=mod(row,2.)*2.-1.;
  float t=h+phase*s+TAU*uP2.y*.5;
  float l=lit(unit2(a));
  vec3 c=ink+vec3(.004,.008,.016)*(.6+.4*cos(.16*p.y));
  float tooth=smoothstep(.24,.73,cos(t*32.));
  float rim=116.+9.*tooth;
  float spoke=abs(sin(4.*t))*d;
  vec3 steel=vec3(.235,.34,.484);
  vec3 disk=steel*(.71+.25*l+.11*sin(d*.74));
  float slot=max(32.-spoke,abs(d-64.)-23.);
  disk=mix(disk,steel*.23,edge(slot));
  disk+=steel*.88*line(slot,1.6);
  disk*=.48+.52*edge(d-115.);
  disk+=steel*(.84+.59*l)*line(d-104.,2.3);
  disk+=brass(l,1.)*.35*line(d-34.,3.1);
  disk+=sea*.58*line(d-97.,1.45);
  float broach=abs(rep(t,TAU/24.))*93.;
  disk*=1.-.61*edge(length(vec2(broach,d-92.))-3.2);
#ifndef PHONE
  float b=abs(rep(t,TAU/12.))*108.;
  disk+=metal*.51*edge(length(vec2(b,d-110.))-2.6);
  disk+=steel*.8*line(d-rim,1.7);
  disk=mix(disk,fastener(a,23.,t),edge(d-23.));
  disk+=steel*.2*line(d-43.,2.);
#endif
#if HD>=1 && !defined(PHONE)
  if(d>rim-2.*px || slot<2.*px){
    vec3 rear=transmission(p);
    c=mix(c,rear,sat(uDetail));
    disk=mix(disk,rear*.61,edge(slot+2.)*sat(uDetail));
  }
#endif
  c=mix(c,disk,edge(d-rim));
  return c*(.79+.38*sat(.5+.5*sin(p.x*.018+p.y*.01))+.56*uMid+.54*uHigh);
}
// Steel and brass Geneva wheels. The scallop has two radii: a root
// between buckets and a deep round seat with a polished inside wall.
vec3 buckets(vec3 under,vec2 p){
  float outer=step(436.,p.x);
  vec2 a=p-vec2(230.+outer*412.,446.-outer*41.);
  float d=length(a);
  float side=1.-outer*2.;
  float spin=TAU*uP2.x*side+.22*bay;
  float h=arg(a), t=h+spin, l=lit(unit2(a));
  float idx=floor(t*(16./TAU)+.5);
  float th=idx*(TAU/16.)-spin;
  vec2 k=vec2(cos(th),sin(th)), q=a-k*166.;
  float e=length(q), lip=min(d-163.,e-32.);
  float tooth=cos(t*64.);
  vec3 frame=brass(l,.33)*(.94+.28*cos(d*.53));
  float notch=abs(sin(t*4.))*d;
  float window=max(abs(d-83.)-31.,38.-notch);
  vec3 colour=mix(lapis,sea,mod(outer+step(0.,hand)+bay,2.));
  vec3 c=colour*(.82+.63*sat(l)+.32*cos(t*16.))+.042;
  float blade=rep(t,TAU/8.);
  c+=honey*.17*glare(cos(10.*blade))*sat(l+.33);
  c=mix(c,frame,edge(125.-d));
  c=mix(c,frame*1.25,line(window,4.));
  c=mix(c,under*.32,edge(window));
  c=mix(c,bead((d-119.)/6.,l,gold),line(d-119.,6.));
  c=mix(c,bead((d-46.)/8.,l,gold),line(d-46.,8.));
  c=mix(c,fastener(a,36.,spin),edge(d-36.));
  float fillet=max(abs(d-133.)-5.,tooth*5.);
  c=mix(c,metal*(.52+.39*l+.37*cos(64.*t+.8)),edge(fillet));
  float catchAngle=t+(uP2.z-uP2.x)*side*TAU;
  float pawl=abs(rep(catchAngle,TAU/16.))*104.;
  float collar=length(vec2(pawl,d-105.+uP4.x*16.));
  c=mix(c,ink,edge(collar-10.));
  c=mix(c,bead((collar-7.)/3.,l,gold),line(collar-7.,3.));
  c=mix(c,bone*(.72+2.*uHat),edge(collar-4.));
  float cupL=lit(unit2(q));
  vec3 cup=brass(cupL,1.45)*(.92+.45*sat(cupL));
  cup=mix(cup,bead((e-26.)/5.,cupL,honey),line(e-26.,5.));
  cup=mix(cup,brass(-cupL,-.8)*(.18+.47*sat(-cupL)),edge(e-22.));
  cup+=bone*.49*line(e-29.,1.)*sat(cupL+.6);
  c=mix(c,cup,edge(e-32.));
  c=mix(c,gold*(.32+sat(l)),line(lip+1.5,1.6));
#if HD>=1
  float score=abs(rep(t,TAU/48.))*63.;
  c+=honey*.32*fine*edge(length(vec2(d-57.,score))-1.35);
  c*=1.-.67*fine*line(d-139.,1.);
#endif
  // The lower half carries its load away beneath the return.
  float n=mod(idx,16.)+outer+3.*bay;
  ball.w*=smoothstep(-px,px+2.,lip);
  if(mod(n,5.)>.5 && (outer>.5 || mod(n,5.)>1.5)) {
    setBall(q,18.,mod(floor(n*.69)+2.*outer,4.),t,0.);
  }
  under*=.29+.71*smoothstep(-4.,23.,lip);
  return mix(under,c,edge(lip));
}

// A rank moves at constant pitch in the hopper, then accelerates. Invert
// that quadratic at the pixel, and visit just the nearest lanes. The
// shadow uses the same ranks on the lower storey, closing up on landing.
float positionY(float t){return 39.*t+1.46*sq(max(t,0.));}
float rankAt(float y){return 2.*y/(39.+sqrt(1521.+5.84*max(y,0.)));}
float widen(float t){return max(0.,t)*(.082+.0018*max(0.,t));}
vec3 spill(vec3 c,vec2 p,float mouth,float feed){
  float part=71.*uP1.y+65.*uP1.w-17.*uP3.w;
  float divert=hand*uP3.z;
  float stack=sat(-divert);
  float retreat=uP4.z*(170.+75.*step(.5,hand*uP5.w));
  part+=54.*stack+retreat;
  float origin=69.+part;
  // The firing side flares while the other narrows to a loading rack.
  float shot=sat(divert)*uP4.y;
  float spread=43.-34.*stack-16.*uP4.z-15.*shot;
  float offset=28.-part+178.*stack+retreat+167.*shot;
  float y=p.y-mouth;

  float u=rankAt(y);
  float depth=sat(y/508.);
  // Recessed blue enamel raceways. Catch the spheres' shadows on their
  // surface but keep the gear teeth visible beyond the trough.
  float f=widen(u);
  float pitch=39.+spread*f, x0=origin+f*offset;
  float rib=(p.x-x0)/pitch;
  float slot=abs(fract(rib+.5)-.5);
  float plate=max(abs(rib-4.)-4.57,(y-473.)*.01);
  float shadow=sat(.5+.5*cos(rib*TAU));
  vec3 channel=mix(lapis,sea,.5+.36*cos(rib*1.7))*(.25+.44*shadow);
  float stripes=(slot-.44)*pitch;
  channel=mix(channel,brass(lit(vec2(hand,0.)),p.y*.018)*.67,line(stripes,2.));
  // A satin bed, light enough to take a black shadow. The low wheels
  // remain visible in the cutouts at each side and between the cups.
  float recess=edge((plate-.26)*pitch-24.);
  vec3 satin=vec3(.122,.196,.288)*(.85+.27*cos(8.*rib+.005*y));
  float glazing=(1.-.61*smoothstep(336.,470.,y))*(1.-smoothstep(161.,259.,p.y));
  c=mix(c,c*.77+satin,glazing*recess);
  c=mix(c,channel,edge(plate*pitch)*(1.-smoothstep(20.,190.,y)));
  float penumbra=1.;
  vec4 win=vec4(0.);
  float shadeId=0.,turn=0.;
  for(int pass=0;pass<2;pass++){
    float h=sat(1.-sq(depth));
    float projected=float(pass);
    vec2 v=vec2(p.x,y)-projected*vec2(hand*(6.+24.*h),7.+31.*h);
    float r=rankAt(v.y);
    float open=widen(r);
    float idx=(v.x-origin-open*offset)/(39.+spread*open);
#if HD==0 || defined(PHONE)
    float lane=floor(idx);
    for(int j=0;j<=1;j++){
#else
    float lane=floor(idx+.5);
    for(int j=-1;j<=1;j++){
#endif
      float i=lane+float(j);
      float accent=sin(i*3.37+bay*2.41+hand*.8);
      float lag=i*.175+.245*accent+.21*sin(i*1.62);
      float count=feed-lag;
      float n=floor(count-r+.5);
      float t=count-n;
      float flight=smoothstep(-.6,6.,t);
      float grain=h21(vec2(i+hand*13.,mod(n,24.)+bay));
      // Half a rank is the available vertical search radius. Introduce
      // individual timing only once there is room for the whole sphere.
      t+=smoothstep(5.,11.,t)*.21*(grain-.5);
      float x=origin+39.*i+widen(t)*(offset+spread*i);
      x+=flight*(accent*6.+divert*10.+(grain-.5)*10.);
      vec2 q=v-vec2(x,positionY(t));
      float size=18.2+flight*(4.5+3.*grain)-5.*smoothstep(7.,10.,t);
      float dist=length(q);
      float visible=edge(max(-i-.25,i-8.25)*40.);
      visible*=1.-smoothstep(2.1,4.4,i-5.8*(1.-stack))*smoothstep(0.,3.,t);
      // The return and then the cups are put down over these ranks.
      if(pass==1){
        float b=1.-smoothstep(size*.79-px,size*1.11+px,dist);
        penumbra*=1.-.97*visible*b;
      }
      if(pass==0 && dist<size+px && visible>0.){
        win=vec4(q,size,visible);
        float group=floor((n+.66*i+uSeed.y*9.)/3.);
        shadeId=mod(group+floor(i*.57)+bay+step(0.,hand)*2.,4.);
        turn=t*1.7+grain*6.;
      }
    }
  }
  ball.w*=penumbra;
  c*=penumbra;
  if(win.w>0.){
    setBall(win.xy,win.z,shadeId,turn,0.);
    ball.w*=win.w;
  }
  return c;
}

// Brass scroll. The same arc length drives the bead moulding, leaf cuts
// and the loaded trough so all three keep their pitch around the bend.
vec3 scroll(vec3 c,vec2 a,float feed){
  float d=length(a), ang=arg(a), l=lit(unit2(a));
  float t=mod(ang-2.76,TAU);
  float gap=d-346.+32.*t;
  t+=TAU*clamp(floor(.5-gap/(32.*TAU)),-1.,1.);
  float w=d-346.+32.*t;
  float s=t*(346.-16.*t);
  float end=max(-s,s-1716.);
  float field=length(vec2(w,max(0.,end)));
  float chassis=min(field-89.,d-176.);
  float contact=chassis-16.-11.*l;
  c*=.094+.906*smoothstep(-4.,35.,contact);
  ball.w*=smoothstep(-px,px+3.,chassis);
  vec3 ground=brass(l,.33);
  vec3 body=mix(lapis,sea,step(.5,mod(bay+step(0.,hand),2.)));
  float refl=.45+.36*sat(l)+.15*cos(ang*8.);
  vec3 back=body*(refl*.41+.07)+metal*.045;
  float v=abs(w);
  float u=sign(w)*l;
  float etch=abs(rep(s,55.));
  float tooth=(s/55.+13.*uP2.z);
  float pawl=abs(rep(tooth,1.))*55.;
  vec3 band=ground*(1.+.21*sin(v*.11))+.036*bone;
  band=mix(band,bead((v-80.)/8.,u,honey),line(v-80.,8.));
  band=mix(band,ink,line(v-71.,2.6));
  band=mix(band,bead((v-36.)/6.,u,gold),line(v-36.,6.));
  // Inlaid leaves, nested spines, punched dots and alternating bevels.
  vec2 leaf=vec2(etch*.75,v-54.);
  float dart=abs(leaf.y)+.49*etch-9.8;
  float cut=abs(leaf.y)-10.7+6.3*sq(sin(etch*.058));
  float scrollwork=min(dart,abs(cut)-1.08);
  band=mix(band,vec3(.044,.013,.004),edge(scrollwork));
  band=mix(band,body*(1.28+.48*u),edge(dart+2.6));
  band+=honey*.66*edge(length(vec2(etch,leaf.y))-2.2);
  band+=honey*.74*edge(length(vec2(etch-24.,v-54.))-2.8);
  float catches=length(vec2(pawl,v-77.-uP4.x*5.));
  band=mix(band,ink,edge(catches-5.5));
  band=mix(band,bone*(.83+1.6*uHat),edge(catches-3.4));
  float flash=glare(cos(s*.023+uP2.y*TAU*2.));
  // The flutes sweep a moving band of light over the inner brass faces.
  // Map the upper spectrum from the mouth to the eye of the volute.
  float fluting=cos(s*.044+TAU*uP2.y*2.);
  float reflection=sat(.42+.46*fluting+.18*l);
  float top=uHigh*1.09;
#ifndef PHONE
  top=mix(top,spec(.54+.455*sat(s/1650.)),.24);
#endif
  band*=.93+.83*top*reflection;
  band+=bone*top*reflection*line(v-81.,4.)*.85;
  band+=honey*uHat*.87*line(v-69.,2.);
  band+=honey*(.18+.72*uHigh)*flash*line(v-36.,4.);
#if HD>=1
  // Interwoven bright cuts and a recessed fern in each enamel leaf.
  float acanthus=abs(leaf.y)-sin(etch*.115)*5.4;
  float fern=abs(leaf.y)-2.2*abs(sin(etch*.57));
  float hair=abs(acanthus)+.11*etch;
  float knots=line(hair-2.,.67)*line(v-54.,8.);
  band=mix(band,honey*1.12,knots*fine*.76);
  band+=bone*.71*line(fern,.61)*edge(dart+1.9)*fine;
  band+=honey*.42*fine*line(v-47.-2.1*sin(.23*s),.64);
  float milgrain=length(vec2(rep(s,6.),v-69.));
  band=mix(band,bone*.9,edge(milgrain-1.08)*fine);
  float lines=line(v-67.,.76)+line(v-43.,.77);
  band*=1.-.7*lines*fine;
  band+=gold*.76*line(scrollwork-1.1,.8)*fine;
  band*=1.+.092*fine*sin(w*2.2+sin(s*.11));
  float bright=glare(1.-.29*abs(v-84.))+glare(1.-.23*abs(v-39.));
  band+=bone*fine*bright*(.43+.71*glare(u));
#endif
  band=mix(band,ink+body*(.14+.52*sq(w/31.)),edge(v-31.));
  float radius=mix(25.,22.,smoothstep(800.,1470.,s));
  feed+=24.*uP2.x;
  float phase=rep(s+feed*54.,54.);
  vec2 pos=vec2(phase,w);
  band*=.23+.77*smoothstep(14.,30.,length(pos-vec2(4.,-6.*l)));
  float fi=floor((s+feed*54.)/54.+.5);
  float id=mod(floor(fi/3.)+floor(uSeed.x*4.)+bay,4.);
  vec2 radial=unit2(a);
  vec2 point=w*radial+phase*vec2(-radial.y,radial.x);
  if(s>0. && s<1660.)setBall(point,radius,id,feed*TAU/3.+ang,0.);
  float knob=length(a-346.*vec2(cos(2.76),sin(2.76)));
  vec3 pivot=brass(l,.72)*(.75+.24*cos(knob*.38));
  pivot=mix(pivot,body*(.41+.19*sin(knob*.24)),edge(knob-75.));
  pivot=mix(pivot,bead((knob-67.)/6.,l,gold),line(knob-67.,6.));
  pivot+=bone*.7*line(knob-55.,1.4);
  band=mix(band,pivot,edge(s-4.));
  back=mix(back,band,edge(field-87.));
  back=mix(back,bead((chassis+2.)/5.,l,honey),line(chassis+2.,4.));
  c=mix(c,back,edge(chassis));
  return c;
}
// Fluted barrel, steel bearings, ratchet teeth and spring-loaded catches.
vec3 roller(vec3 c,vec2 a,float scale){
  a/=scale;
  float d=length(a), ang=arg(a), l=lit(unit2(a));
  float rev=ang+uP2.y*TAU;
  float grooves=cos(rev*26.);
  float tip=111.+8.*smoothstep(-.16,.35,grooves);
  float spoke=cos(rev*13.);
  float dist=(d-tip)*scale;
  ball.w*=1.-edge(dist-1.);
  c*=.16+.84*smoothstep(-1.,19.,dist);
  vec3 face=brass(l,-.1)*(.95+.54*grooves)+honey*.23*glare(grooves);
  face=mix(face,ink,edge(d-103.));
  float moving=ang-uP2.z*TAU;
  float cat=abs(rep(moving,TAU/13.))*94.;
  float pawl=box2(vec2(cat,d-94.-uP4.x*9.),vec2(8.,8.),3.);
  vec3 light=mix(vec3(.019,.25,.76),sea,step(0.,hand));
  face=mix(face,(.57+.61*uHigh+uHat*1.73)*light,edge(pawl));
  face+=bone*.77*line(pawl,1.35);
  face=mix(face,bead((d-81.)/6.,l,honey),line(d-81.,6.));
  face+=honey*.44*glare(grooves)*line(d-81.,6.);
  face=mix(face,light*(.76+.43*spoke+.23*l)+.038,edge(d-75.));
  face+=honey*.65*line(d-70.,1.3)*smoothstep(-.3,.8,spoke);
  face=mix(face,ink,edge(length(vec2(3.4*sin(rev*13.),d-62.))-2.8));
  face=mix(face,brass(l,.4),line(d-53.,3.));
  face=mix(face,fastener(a,46.,-uP2.y*TAU),edge(d-46.));
  face*=.95+uHigh*(.56+.48*grooves);
  face+=honey*.54*line(d-109.,1.4)*smoothstep(-.52,.91,grooves);
  face+=light*.56*glare(spoke)*line(d-58.,4.);
#if HD>=1 && !defined(PHONE)
  face=mix(face,escapement(face,a,d,rev,l),sat(uDetail));
#endif
  return mix(c,face,edge(dist));
}

// The two padded levers rotate about their outboard pins. Their travel
// stops with both inner faces touching above the chain.
vec3 paddles(vec3 c,vec2 p){
  float a=(.59+.195*hand*uP3.z+.21*uP4.z)*(1.-uP1.z);
  vec2 q=rot(-a)*p;
  float z=-q.x;
  float thick=23.+.022*z;
  float arm=box2(vec2(z-145.,q.y),vec2(145.,thick),16.);
  float d=length(p);
  float cut=min(arm,d-51.);
  float l=lit(unit2(p));
  c*=.13+.87*smoothstep(0.,27.,cut);
  ball.w*=1.-edge(cut);
  vec3 b=bead(q.y/max(9.,thick),-.76,gold);
  b=mix(b,ink,edge(arm+5.5));
  vec3 dye=mix(vermilion,vec3(.005,.52,.41),sat(hand*uP3.z));
  vec3 pad=mix(dye,bone,step(222.,z));
  float chevron=abs(rep(z+abs(q.y)*.74,39.));
  pad=mix(pad,gold*1.22,line(chevron,5.2)*edge(z-211.));
  b=mix(b,pad*(.78-.44*q.y/thick+.48*uHit)+bone*.38*line(q.y+12.,2.1),edge(arm+9.));
  b=mix(b,ink,line(z-224.,3.));
  float studs=length(vec2(rep(z+3.,39.),abs(q.y)-18.));
  b+=honey*.55*edge(studs-2.4)*edge(z-221.);
  b+=vec3(.56,.37,.17)*line(q.y+thick-5.,1.25)*edge(arm+1.);
  b=mix(b,vermilion*(.69+uHit-.36*q.y/thick)+bone*.14*line(q.y+12.,3.),edge(266.-z));
  b=mix(b,brass(l,.5),edge(d-51.));
  b=mix(b,ink,edge(d-43.));
  b=mix(b,fastener(p,38.,a),edge(d-38.));
  return mix(c,b,edge(cut));
}

#if HD>=1 && !defined(PHONE)
// A pair of pierced sprockets sits between the two stretches of chain.
// The moving link pitch at the edge of each wheel sets its angle.
vec3 sprocket(vec3 c,vec2 a,float amount){
  float d=length(a), l=lit(unit2(a));
  float h=arg(a)-uP5.z*(TAU/29.)*uP5.w;
  float edgeD=d-99.-6.*smoothstep(.1,.6,cos(29.*h));
  float cut=max(abs(d-61.)-20.,13.-abs(sin(3.*h))*d);
  float stud=length(vec2(abs(rep(h,TAU/12.))*87.,d-87.));
  float coil=rep(d+5.*h,5.*TAU);
  vec3 b=ink+gold*(.44+.27*l+.16*cos(d*.37));
  b=mix(b,lapis*(.71+.52*l+.24*cos(h*6.)),edge(d-79.));
  b=mix(b,honey*.77,line(cut,3.1));
  b=mix(b,c*.44,edge(cut));
  b=mix(b,bead((d-94.)/4.,l,honey),line(d-94.,4.));
  b=mix(b,ink,edge(stud-5.));
  b=mix(b,bone*(.7+uHat),edge(stud-2.6));
  b=mix(b,ink,edge(d-38.));
  b=mix(b,bead(coil*.28,l,gold),line(coil,4.)*edge(d-35.));
  b=mix(b,metal*(.89+.71*l),edge(d-16.));
  ball.w*=1.-amount*edge(edgeD);
  return mix(c,b,amount*edge(edgeD));
}
#endif
// Unwrap the belt by distance, preserving the same pitch on the two
// bends. Its return branch is revealed as the banks clear for the solo.
vec3 elevator(vec3 c,vec2 p){
  float r=145., h=682.-459.*uP4.z;
  vec2 v=vec2(p.x*hand*uP5.w-r,p.y);
  vec2 q=vec2(v.x,max(abs(v.y)-h,0.));
  float x=abs(length(q)-r);
  float travel=mix(h-v.y,3.*h+PI*r+v.y,step(0.,v.x));
  if(abs(v.y)>h){
    float turn=arg(vec2(-v.x,q.y));
    travel=mix(2.*h+turn*r,4.*h+PI*r+(PI-turn)*r,step(0.,v.y));
  }
  float t=rep(travel-uP5.z*31.,31.);
  float back=smoothstep(-r*.75,r*.42,v.x);
  float hide=back*(1.-smoothstep(.10,.64,uP4.z));
  float tooth=box2(vec2(x-34.,t),vec2(8.,9.),2.);
  float rail=abs(x-26.)-6.;
  float part=min(x-31.,tooth)+hide*75.;
  c*=.081+.919*smoothstep(1.,20.,part);
  ball.w*=1.-edge(part);
  vec3 b=ink+metal*.055;
  float link=box2(vec2(x-8.,t),vec2(6.9,14.7),5.);
  b=mix(b,bead(t/15.,-.7,metal),edge(link));
  float shaft=length(vec2(x-8.,t));
  b=mix(b,bead((shaft-5.)/2.,-.8,honey),line(shaft-5.,2.));
  b=mix(b,ink,edge(shaft-3.));
  b=mix(b,bead((x-26.)/6.,-.6*hand,honey),edge(rail));
  b=mix(b,bead(t/10.,-.74,gold),edge(tooth));
  return mix(c,b,edge(part));
}
vec3 carriage(vec3 c,vec2 p){
  vec2 a=vec2(p.x-uP5.x*hand,p.y-uP5.y);
  float x=abs(a.x),z=a.y;
  float frame=box2(vec2(x,z-7.),vec2(73.,43.),23.);
  float r=length(a);
  float l=lit(unit2(a));
  float ring=r-(65.+3.5*sin(12.*arg(vec2(a.x*hand,z))));
  float border=min(frame,ring)+max(0.,abs(uP5.y)-597.)*1.05+smoothstep(42.,102.,abs(uP5.x))*(1.-smoothstep(.16,.53,uP4.z))*95.;
  c*=.081+.919*smoothstep(1.,20.,border);
  ball.w*=1.-edge(border);
  vec3 b=brass(l,.5)*1.57;
  b=mix(b,ink,line(r-59.,2.3));
  b=mix(b,bead((r-54.)/4.,l,honey),line(r-54.,4.));
  b=mix(b,ink,edge(r-50.));
  vec2 rivet=vec2(x-62.,abs(z-7.)-24.);
  b=mix(b,fastener(rivet,8.,.56),edge(length(rivet)-8.));
  if(r<49.+px){
    setBall(a,49.,0.,uP2.w*TAU*5.,1.);
    ball.w*=edge(border);
  }
  return mix(c,b,edge(border));
}

// Ivory and cobalt stripes distinguish the tracked balls from the crowd.
// The three corresponding wheel pockets stay empty under the tracked pass.
vec3 relay(vec3 c,vec2 p){
  vec2 loc=p;
  vec3 seat=uM1[0];
  float k=0.;
  vec2 d=loc-seat.xy;
  vec2 e=loc-uM1[1].xy;
  float sw=step(dot(e,e),dot(d,d));
  seat=mix(seat,uM1[1],sw); k=sw;
  d=loc-seat.xy;
  e=loc-uM1[2].xy;
  sw=step(dot(e,e),dot(d,d));
  seat=mix(seat,uM1[2],sw); k=mix(k,2.,sw);
  vec2 b=loc-seat.xy;
  float r=20.5*seat.z;
  float shade=smoothstep(r*.45,r+8.,length(b-vec2(4.*hand,8.)));
  c*=.18+.82*shade;
  ball.w*=.18+.82*shade;
  if(r>px*.4 && dot(b,b)<sq(r+px)){
    setBall(b,r,4.+k,k*2.1+TAU*uP2.x*3.,0.);
  }
  return c;
}
vec3 race(vec3 c,vec2 p){
  float d=abs(p.y), lip=d-29.;
  ball.w*=1.-edge(lip);
  vec3 b=bead(p.y/29.,-.77,gold);
  float r=rep(p.x,49.);
  b=mix(b,ink,edge(d-20.));
  float rotator=p.x/49.*TAU+TAU*uP2.y*2.;
  float flute=cos(rotator*6.);
  b=mix(b,metal*(.75+.39*flute-.014*p.y),edge(d-16.));
  b=mix(b,brass(-.77,.28),line(r,4.)*edge(d-21.));
  b+=honey*.53*line(d-24.,1.3);
  return mix(c,b,edge(lip));
}

#if HD>=1 && !defined(PHONE)
// Turn the outside of the oval into a chased blued-steel case. The
// curved rail and the two straight sides share the same cutting pitch.
vec3 rimPlate(vec3 c,vec2 p,float radial){
  float x=max(0.,p.x-864.);
  float s=min(864.,p.x)+753.*arg(vec2(abs(p.y),x));
  float groove=radial-94.;
  float l=lit(unit2(vec2(x,p.y)));
  float notch=abs(rep(s,93.2));
  float boss=length(vec2(notch,groove));
  float leaf=abs(groove)-21.*sq(sin(.03371*notch));
  vec3 b=ink+metal*(.36+.23*l+.08*cos(.2*radial));
  b=mix(b,brass(l,1.4),line(groove,31.));
  b=mix(b,ink,edge(leaf-3.));
  b=mix(b,lapis*(.73+.26*l),edge(leaf+3.));
  b+=honey*.76*line(leaf-6.,1.55);
  b=mix(b,bead((abs(groove)-37.)*.127,l*sign(groove),honey),line(abs(groove)-37.,7.8));
  b=mix(b,fastener(vec2(notch,groove),15.,s*.005),edge(boss-15.));
  float mask=sat(uDetail);
  c*=1.-mask*.64*(1.-smoothstep(151.,320.,radial));
  return mix(c,b,edge(radial-140.)*mask);
}
#endif
// A single oval brass return encircles the entire cabinet. Distance
// round its perimeter clocks the marbles from the upper feeder to both
// outboard drives. No copies of the central pair at the wide limit.
vec3 perimeterBelt(vec3 c,vec2 p){
  const float halfWidth=864., radius=753.;
  vec2 q=vec2(max(0.,p.x-halfWidth),p.y);
  float off=length(q)-radius;
  float dist=abs(off);
  float s=p.x;
  if(p.x>halfWidth)s=halfWidth+radius*arg(vec2(abs(p.y),q.x));
  float halfTurn=2.*halfWidth+PI*radius;
  s=mix(s,halfTurn-s,step(0.,p.y));
  float u=s*88./halfTurn-uP2.x*44.*hand;
  float along=rep(u,1.)*(halfTurn/88.);
  float l=lit(unit2(q))*sign(off);
  vec3 b=ink+lapis*.22;
  b=mix(b,bead((dist-32.)/7.,l,gold),line(dist-32.,7.));
  b=mix(b,brass(l,.5),line(dist-44.,3.));
  b+=honey*.7*edge(length(vec2(along,dist-43.))-3.);
  vec2 n=unit2(q);
  vec2 pos=n*off+vec2(-n.y,n.x)*along;
  float group=floor(floor(u+.5)/2.);
  setBall(pos,19.,mod(group,4.),uP2.x*TAU,0.);
  return mix(c,b,edge(dist-49.));
}
vec3 mainspring(vec3 c,vec2 p,float d){
  // Two different sized winding drums and double spiral springs.
  float h=arg(p), l=lit(unit2(p)), t=h+TAU*uP2.x*hand;
  float tooth=cos(64.*t);
  float casing=d-284.-12.*smoothstep(.15,.55,tooth);
  float winding=rep(d+17.*(h+uP2.x*TAU*hand),17.*PI);
  float slat=abs(sin(t*6.))*d;
  vec3 brassEdge=brass(l,.63);
  vec3 b=mix(sea,lapis,step(0.,hand))*(.44+.27*cos(t*12.));
  b=mix(b,ink,line(winding,17.));
  b=mix(b,bead(winding/9.,l,honey),line(winding,9.));
  b=mix(b,metal*(.47+.4*tooth),edge(255.-d));
  b=mix(b,brassEdge,edge(slat-28.)*edge(d-254.));
  b=mix(b,ink,edge(slat-13.)*edge(d-242.));
  b=mix(b,bead((d-250.)/12.,l,gold),line(d-250.,12.));
  b+=bone*.66*line(d-227.,2.);
  float hole=length(vec2(abs(rep(t,TAU/24.))*269.,d-269.));
  b=mix(b,ink,edge(hole-8.));
  b=mix(b,honey*(.65+uHat),edge(hole-5.));
#if HD>=1 && !defined(PHONE)
  float filigree=line(winding-6.*sin(48.*t+d*.19),1.1);
  b+=bone*.48*filigree*edge(d-222.)*sat(uDetail);
#endif
  // Concentric outriggers keep the return chain centred on the drum.
  float seat=floor(t*24./TAU+.5);
  float an=seat*TAU/24.-TAU*uP2.x*hand;
  vec2 puck=p-199.*vec2(cos(an),sin(an));
  float bore=length(puck);
  b=mix(b,brassEdge,edge(bore-25.));
  b=mix(b,ink,edge(bore-21.));
  setBall(puck,18.,mod(floor(seat/3.)+step(0.,hand),4.),t,0.);
  c*=.22+.78*smoothstep(-8.,32.,casing);
  return mix(c,b,edge(casing));
}

// When the floor parts, light reaches the lower sluice. The two groups
// tumble inwards and recede into opposite sides of its turning bowl.
vec3 sluice(vec3 c,vec2 p,float opening){
  float z=sat((p.y+318.)/577.);
  float throat=opening*(.96-.51*z);
  float lane=(p.x-43.)/max(20.,throat)*6.;
  float slot=floor(lane);
  float along=(p.y+286.)/(37.-7.*z)-uP3.x*1.25+slot*.387;
  vec2 q=vec2((fract(lane)-.5)*throat/6.,rep(along,1.)*(36.-7.*z));
  float r=clamp(throat*.062,6.,16.)*smoothstep(-466.,-417.,p.y)*(1.-smoothstep(199.,237.,p.y));
  vec2 basin=vec2(p.x,(p.y-250.)*1.85);
  float d=length(basin),a=arg(basin)+TAU*uP2.x;
  float teeth=cos(a*32.);
  vec3 bowl=sea*(.63+.38*cos(a*16.));
  bowl=mix(bowl,ink,edge(d-137.));
  bowl=mix(bowl,bead((d-159.)/15.,lit(unit2(basin)),gold),line(d-159.,15.));
  bowl+=metal*.85*line(d-193.-teeth*6.,6.);
  c=mix(.54*c+vec3(.003,.014,.04),bowl,edge(d-215.));
  if(slot>=0. && slot<6. && p.y<237. && p.y> -466.){
    float id=mod(floor(along+.5)+floor(slot*.5)+step(0.,hand),4.);
    setBall(q,r,id,along,0.);
  }
  float lip=opening-p.x;
  vec3 b=bead((lip-11.)/11.,hand*.62,gold);
  b*=.53+.37*cos(.086*p.y+uP2.z*TAU);
  ball.w*=edge(22.-lip);
  return mix(c,b,edge(lip-21.));
}
void realm(){
  float aspect=uRes.x/uRes.y;
  float portrait=1.-smoothstep(.46,1.44,aspect);
  float quiet=uP4.z, fault=uP4.w, volley=uP4.y;
  float power=mix(.688,.16,smoothstep(.32,1.25,uZoom));
  // The quiet framing eases back to show the entire elevator. Its top
  // and bottom bends stay visible through most of the zoom journey.
  power=mix(power,.87,quiet);
  float scale=mix(1000.,1860.,portrait)*pow(uZoom,power);
  // Reserve enough field for the cabinet even during the elevator solo.
  scale=mix(scale,max(scale,1980.*uZoom),1.-smoothstep(.15,.29,uZoom));
  vec2 world=scr()/uZoom*scale*vec2(1.,-1.);
  px=scale/(uRes.y*uZoom);
#if HD==0 || defined(PHONE)
  invPixel=.89/px;
#endif
  fine=(1.-smoothstep(1.4,3.4,px))*smoothstep(.52,1.48,uDetail);
  hand=step(0.,world.x)*2.-1.;
  vec2 deck=vec2(abs(world.x),world.y);
  bay=0.;
  float gap=fault*(283.-.098*clamp(world.y,-500.,500.));
  vec2 p=deck-vec2(gap,0.);
  float dir=hand*uP3.z;
  float waiting=max(0.,-dir);
  float feed=mix(uP3.x,uP3.y,step(0.,hand));
  float spring=52.*uP1.x-33.*uP1.y;
  float mouth=-200.+spring;
  float split=71.*uP1.y+64.*uP1.w;
  ball=vec4(0.); pigment=0.; roll=0.;
  vec3 c=cellar(deck);
  vec3 floorView=c;
  float mount=-282.+spring+waiting*133.-volley*(57.-65.*waiting);
  vec2 axle=p-vec2(564.+split+quiet*143.-waiting*98.,mount);
  float yLift=volley*(98.+hand*uP5.w*47.)+47.*quiet;
  if(max(deck.x-858.,abs(deck.y)-690.)>0.){
    vec2 pod=deck-vec2(1204.,hand*128.);
    if(length(pod)<340.)c=mainspring(c,pod,length(pod));
    float edgeR=length(vec2(max(0.,deck.x-864.),deck.y))-753.;
    if(abs(edgeR)<60.)c=perimeterBelt(c,deck);
#if HD>=1 && !defined(PHONE)
    if(edgeR>48.)c=rimPlate(c,deck,edgeR);
#endif
  }
  if(abs(p.x-846.)<50. && p.y<73.){
    vec2 strut=p-vec2(846.,-229.);
    float coily=rep((strut.y+240.)/(1.+spring*.0017)-.19*strut.x,24.);
    float springD=box2(strut,vec2(38.,268.),18.);
    float coil=max(abs(coily)-7.,springD);
    vec3 rod=bead(strut.x/25.,-.85*hand,metal);
    c=mix(c,rod,edge(abs(strut.x)-24.)*edge(springD));
    c=mix(c,bead(coily/7.,-.87,honey)*(.7+.31*cos(strut.x*.105)),edge(coil));
  }
  if(p.x>=0. && p.y<340.-yLift && p.y> -626. && p.x<911.) c=spill(c,p,mouth,feed);
  if(abs(p.y-341.+yLift)<42. || abs(p.y+623.)<42.){
    float rung=mix(-623.,341.-yLift,step(0.,p.y));
    c=race(c,p-vec2(0.,rung));
  }
  vec2 low=p+vec2(0.,yLift);
  if(p.x>=0. && low.y>171. && low.y<680. && p.x<878.) c=buckets(c,low);
  if(low.x<404. && low.y> -219. && low.y<740.) c=relay(c,low);
  if(length(axle)<502.)c=scroll(c,axle,feed);
  vec2 shaft=axle;
  float size=1.13;
  if(p.y>max(20.,mount+147.)){shaft=p-vec2(794.,147.-yLift*.35);size=.94;}
  if(deck.x>986. && p.x>900.){shaft=deck-vec2(1204.,hand*128.);size=1.35;}
  if(length(shaft)<148.*size)c=roller(c,shaft,size);
  if(p.x<0.){
    ball.w=0.;
    c=sluice(floorView,deck,gap);
  }
  // The belt sits on its own frame above the split. At rest only the
  // lift is in front, with the return side passing behind the scroll.
#if HD>=1 && !defined(PHONE)
  vec2 spindle=vec2(world.x-145.*uP5.w,abs(world.y)-682.+459.*quiet);
  if(quiet>.24 && dot(spindle,spindle)<12769.)
    c=sprocket(c,spindle,smoothstep(.24,.84,quiet)*sat(uDetail));
#endif
  if(deck.x<72.+340.*smoothstep(.0,.11,quiet) && abs(deck.y)<885.)c=elevator(c,deck);
  if(p.y< -49. && p.x<397. && p.x>=0.)c=paddles(c,p-vec2(289.,mouth+31.));
  if(abs(world.x-uP5.x)<106. && abs(world.y-uP5.y)<99. && (quiet>.16 || abs(uP5.x)<78.))c=carriage(c,deck);
#if HD>=1 && !defined(PHONE)
  mirrorPos=deck; mirrorAxle=deck-axle;
  mirrorCup=vec2(230.+gap,446.-yLift);
#endif
  if(ball.w>.001)c=mix(c,porcelain(),ball.w);
#if HD>=1
  float metalMask=(1.-ball.w)*smoothstep(.03,.22,c.r-.56*c.b);
  float softbox=glare(cos(.012*p.x+.009*p.y+TAU*uP2.y*.5));
  c+=c*metalMask*softbox*.27*fine;
#endif
  fragColor=vec4(max(c,vec3(0.)),0.);
}`;
