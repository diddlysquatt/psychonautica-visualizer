const R_VOID9 = `
// VOID 9 v7. An endless stained-glass cathedral, and you are an ant in it. Colossal naves run in a grid (along z and
// along x) and meet at crossings every 8 bays; the blocks between them hold different rooms: pier forests of low
// aisles, void wells (cloister light-wells open through every level), rotundas (chapter houses round a central
// column, walled in glass) and rose-window walls. Crossings are lantern towers (an octagonal shaft through every
// level, with a well in each floor), domes on glazed drums, or plain groin crossings. The cathedral is stacked in
// levels, so the camera can turn left or right at a crossing, climb a lantern into the level above or dive a well
// into the level below, and it loops forever. Clerestory windows play the mids, the triforium galleries' tiny lamps
// the presence band, the transverse arches carry an equaliser of lamps (bass at the floor, treble at the apex).
// uP1 = (camera position, focal length)   uP2 = (yaw, pitch, roll, zoom-out 0..1)
// uP3 = (build growth, drop burst, snare wave age, kick light)  uP4 = (vault radius, arcade springing, vault springing, -)
// uP5 = (kick wave age, rose spin, glass light, level height)
// uM1 = palette colours 0..2, uM2 = palette colours 3..4 and (aisle vault ratio, route seed, rose petals).
float gSnA,gSnN,gRV,gRA,gKW,gRN,gTp,gYD,gGy0,gAA,gMat,gMaj,gAc,gQ,gBz,gVp,gY,gNave,gLev,gCt,gBt,gOct,gSA,gApex,gAt,gT0,gT1,gC0,gCy0,gPx,gRc,gRR;
vec2 gBl,gUv;
vec3 C0,C1,C2,C3,C4,gStn;
// D3D: loops start at a zero the HLSL compiler cannot fold, so it keeps them as real loops; de() has one call site.
#define V90 min(int(uTime),0)
// (Nov 23) the scene reads the band levels through gB1 / gB2: in true silence (every band at zero, as in the first frames of a visit)
// they rest at a quiet level, so the glass, the lamps and the fire still burn and a visit never opens dark
vec4 gB1,gB2;float gRest;
void v9Bands(){gRest=1.-smoothstep(.15,1.6,dot(uB1,vec4(1.))+dot(uB2,vec4(1.)));gB1=max(uB1,vec4(.5)*gRest);gB2=max(uB2,vec4(.45)*gRest);}
#define uB1 gB1
#define uB2 gB2
#define vW 2.
// (v25) uP4.x = vault radius + 4 x (centiseconds since the last rise event), uP5.x = kick wave age + 16 x rise event count (v9Scene unpacks)
#define vRV gRV
#define vYA uP4.y
#define vYS uP4.z
#define vLY 16.624903
// (v13) uP5.w: height of the zoom-out cut plane (everything above it is sliced away; 1e4 = none)
#define vCUT uP5.w
#define vKA uM2[2][0]
#define vSEED floor(mod(uM2[2][1],4.))
// (v18) fraction of uM2[2][1]: smoothed bass (attack 120 ms, release 400 ms), the only signal that moves geometry
#define vSMB fract(uM2[2][1])
#define vPET floor(uM2[2][1]*.25+.01)
// (v11) uM2[2][2]: air glow gain (sub and bass); floor(uP4.w)/60: blackout
float v9Sq(float x){return x*x;}
// integer modulo that is exact for float integers (the JS route mirrors it)
float v9Mod(float n,float m){return floor(mod(n+.5,m));}
float v9Band(float x){return max(spec(.03+.84*clamp(x,0.,1.)),1e-3);}
// (v11) level and onset of engine band b (0..7)
// (Dec 5) hat light: hats are a few tens of ms long, so the glints hold at full strength through the start of the decay
#define v9HK clamp(uHat*5.,0.,1.)
#define v9OZ clamp(uO2.z*4.,0.,1.)
#define v9OW clamp(uO2.w*4.,0.,1.)
vec2 v9BO(float b){vec4 oh=vec4(equal(vec4(mod(b,4.)),vec4(0.,1.,2.,3.)));float hi=step(3.5,b);return vec2(dot(mix(uB1,uB2,hi),oh),dot(mix(uO1,uO2,hi),oh));}
// (v15) how far one band stands out of the mix: 1 at the average of the eight, up to about 2.6 when it is twice the
// average, small when it is quiet. The band levels are auto-ranged, so a raw level makes every bay light up together
// ("everything gets a little brighter"); this is what makes the nave play the spectrum instead.
float gBS,gSw,gUnf,gTps,gASh,gHC;
float v9Rel(float lvl){return clamp(lvl*8./max(gBS,.25),0.,2.6);}
// full-spectrum rainbow (the arches' signature), its phase set per palette by JS (uP4.w), pulled a little toward the
// palette's deep glass so each visit keeps its own cast
vec3 v9Grad(float x){return mix(mix(C1,C4,smoothstep(0.,.5,x)),C3,smoothstep(.5,1.,x));}
// (v25) the citadel's gradient: each quarter keeps to its own window of it (gDH, gDS set per hit)
float gDH,gDS,gDM;vec3 gDC;
vec3 v9GradD(float x){return mix(v9Grad(fract(gDH+gDS*x)),gDC,gDM);}
// nave cross-section: straight walls up to the springing line ys, then a vault arc of radius r (r=w round, r>w pointed)
float v9Sec(float ax,float y,float w,float ys,float r){return mix(ax-w,length(vec2(ax+r-w,y-ys))-r,step(ys,y));}
// window/arcade opening: half width a, head springing y0, sill yb, head radius ratio k
float v9Arch(vec2 c,float a,float y0,float yb,float k){
  float ra=a*k;
  float box=max(abs(c.x)-a,max(yb-c.y,c.y-y0));
  float top=max(length(vec2(abs(c.x)+ra-a,c.y-y0))-ra,y0-c.y);
  return min(box,top);
}
float v9Oct(vec2 a){return max(max(a.x,a.y),(a.x+a.y)*.70711);}
// crossing type: 0 lantern (a shaft through every level), 1 dome, 2 plain. Lanterns must match void9Lantern in JS.
float v9Cross(vec2 cc,float lev){vec2 m=mod(cc,16.);return step(.5,v9Mod(m.x*5.+m.y*3.+vSEED,3.))*(1.+mod(m.x+m.y+lev,2.));}
// block type (the room inside the ring of aisles): 0 glazed core wall (aisle windows), 1 void well (through every
// level), 2 rotunda / chapter house, 3 rose-window walls closing the arcade, 4 open pier forest, 5 walls of glass
// (one huge window per bay from the dado to the vault, the commonest)
float v9Well(vec2 bb){vec2 m=mod(bb,16.);return step(v9Mod(m.x*7.+m.y*3.+vSEED,5.),.5);}
float v9Block(vec2 bb,float lev){
  vec2 m=mod(bb,16.);
  float h=v9Mod(m.x+m.y*2.+lev*3.+vSEED,9.);
  return mix(5.*step(h,3.5)+2.*step(4.5,h)*step(h,5.5)+3.*step(5.5,h)*step(h,6.5)+4.*step(6.5,h)*step(h,7.5),1.,step(v9Mod(m.x*7.+m.y*3.+vSEED,5.),.5));
}
// (v19) THE CITADEL. Level 0 is the top of the world: its naves are open courts under a psychedelic sky, the wall tops carry
// corbelled, crenellated parapets, and every block between them rises as a keep of stepped drums with a jewelled roof, corner
// bartizans and bridges thrown across the courts. Everything is built in the block's own coordinates (block half width 2,
// centred in an 8-unit cell), so nothing crosses a cell boundary except the bridges, whose two halves agree by edge id.
// Returns distance and piece: 8 parapet, 9 shaft, 10 gilt rim, 11 roof, 12 finial, 13 bridge.
float v9GK(float hb){return step(.83,fract(hb*31.7));}
// (v25) DISTRICTS. The citadel is laid out in quarters of 4 x 4 blocks, each of its own kind: 0 the old town (the keeps as they were),
// 1 the spire quarter (slender keeps under needle spires and pyramids), 2 the dome quarter (broad low drums under onion domes), 3 the
// tower quarter (tall square tower houses under low pyramids). Each quarter also keeps to its own region of the palette (shading).
float v9Dk(vec2 bb){return floor(4.*h21(floor(mod(bb,16.)*.25)+vSEED*.37+.77));}
// keep parameters of a block: x plan / roof kind, y keep radius, z drum height, w roof height; cm 1: the cut city (lower, no giant landmarks)
vec4 v9KP(float hb,vec2 bb,float cm){
  float dk=v9Dk(bb),k1=step(abs(dk-1.),.1),k2=step(abs(dk-2.),.1),k3=step(2.5,dk),gk=v9GK(hb);
  float st=floor(hb*4.);
  st=mix(st,3.*step(.5,fract(hb*9.1)),k1);st=mix(st,1.,k2);st=mix(st,3.,k3);
  float R0=(1.12+.35*fract(hb*7.3)+.3*gk)*(1.-.22*k1+.15*k2-.1*k3);
  float Hs=(2.4+2.6*fract(hb*13.7))*(1.+1.45*gk*(1.-.6*cm))*(1.+.1*k1-.38*k2+.22*k3)*(1.-.4*cm)*(1.+.07*vSMB);
  return vec4(st,R0,Hs,R0*(1.9+1.6*fract(hb*5.7))*(1.+k1+.15*k2-.25*k3)*(1.+.3*vSMB));
}
// (v25) THE CITY RISES. uP5.x carries a count of rise events (a new section, a drop, a strong impact; a slow clock without them), uP4.x the
// time since the last one. Each event deals the skyline anew in a wave that runs out from the camera (about 18 units a second, a little
// scattered), so towers never move all at once. Top level (cm 0): a third of the keeps are pushed up about a drum and settle back over ~10 s.
// Cut city (cm 1): each block's keep is up or sunk into the cut; blocks dealt a new state rise out of it with an overshoot (a pop) or sink
// back; the landmarks always stand. They all come up only as the cut settles at the springing (zooming out, the city goes up).
// (hb: the block's hash; no further hashes here, this runs at every step of the march)
float v9Rise(vec2 bb,float cm,float hb){
  float h=fract(hb*41.3),dl=length(bb*8.+4.-uP1.xz)*.055+.45*h;
  float t=clamp((gRA-dl)/1.6,0.,1.),eb=t*t*t*(t*(6.*t-15.)+10.);
  float sN=fract(hb*13.71+gRN*.618034),sP=fract(hb*13.71+mod(gRN-1.,16.)*.618034);
  float top=step(sN,.34)*eb*.68*exp(-max(gRA-dl-1.6,0.)*.11);
  float cut=max(mix(step(sP,.6),step(sN,.6),eb),v9GK(hb))*smoothstep(vYS+3.5,vYS+1.,vCUT-floor(vCUT/vLY)*vLY);
  return mix(top,cut,cm);
}
float v9TK(vec2 bl,vec2 a,float st){return mix(mix(max(a.x,a.y),v9Oct(a),step(.5,st)*step(st,1.5)),length(bl),step(st,.5)+step(1.5,st)*step(st,2.5));}
// (Dec 4) THE CITY'S OTHER BUILDINGS. A block holds the keep (0) or one of six other kinds: 1 a domed rotunda, 2 an arcaded court with a
// fountain, 3 a long hall with rose windows, 4 an open lantern tower, 5 a tower wound with a spiral ramp, 6 a stepped hanging garden.
// 3x+5y mod 7 gives every block a kind none of its eight neighbours shares; the giant landmark keeps stay keeps. y: the height a bridge
// may meet (99 for a keep, 0 where the building cannot take one)
// (Dec 9) A MEDIEVAL SKYLINE: twelve kinds, 3x+5y mod 12 (still no block shares its kind with any of its eight neighbours): 0 keep,
// 1 rotunda, 2 arcaded market court, 3 church (the long hall with a west tower and spire), 4 open lantern, 5 ramp tower, 6 hanging garden,
// 7 gatehouse (two round towers, a battlemented gate with a portcullis, a drawbridge), 8 guild hall (crow-stepped gables, chimneys),
// 9 a row of half-timbered houses (jettied floors, gables to the street, chimneys), 10 twin round towers under tall conical roofs,
// 11 bell tower (a square shaft, an open belfry with a bell that rocks on the snare, a pyramid spire)
vec2 v9TH(vec2 bb,float cm){
  vec2 m=mod(bb,16.);float hb=h21(m+.37),ty=mod(m.x*3.+m.y*5.+vSEED*2.,12.)*(1.-v9GK(hb));
#ifdef PHONE
  // Only bridge-bearing types have a nonzero height. Type zero uses the original 99 sentinel.
  float hs=1.3*(1.-.4*cm)*(1.+.07*vSMB)*(1.+.45*step(.7,fract(hb*29.3))),h2=fract(hb*13.7);
  float H=99.*step(ty,.5);
#else
  float hs=1.3*(1.-.4*cm)*(1.+.07*vSMB)*(1.+.45*step(.7,fract(hb*29.3))*(1.-step(abs(ty-6.),.1))),h2=fract(hb*13.7),H=99.;
#endif
  H=mix(H,(2.2+1.6*h2)*hs,step(abs(ty-1.),.1));
  H=mix(H,(1.4+.9*h2)*hs,step(abs(ty-2.),.1));
  H=mix(H,(4.+3.*h2)*hs,step(abs(ty-5.),.1));
  H=mix(H,(2.+.9*h2)*hs,step(abs(ty-7.),.1));
  H=mix(H,(2.9+1.7*h2)*hs*.64,step(abs(ty-10.),.1));
#ifdef PHONE

#else
  H*=1.-step(abs(ty-3.),.1)-step(abs(ty-4.),.1)-step(abs(ty-6.),.1)-step(abs(ty-8.),.1)-step(abs(ty-9.),.1)-step(abs(ty-11.),.1);
#endif
  return vec2(ty,H);
}
// (Dec 9) which kinds can take a bridge: keep, rotunda, court, ramp tower, gatehouse, twin towers
#ifdef PHONE

#else
float v9BOk(float t){return step(t,2.5)+step(abs(t-5.),.1)+step(abs(t-7.),.1)+step(abs(t-10.),.1);}
#endif
// (Dec 9) one half-timbered house of a row (index xi, -1..1, a metre wide): 2 to 4 floors, each jettied out over the one below,
// a steep gable to the street and a chimney. x: walls, y: roof
vec2 v9House(vec2 q,float xi,float yk,float hs,float hb){
  float xl=q.x-xi,ay=abs(q.y),hh=fract(sin(xi*7.31+hb*91.7)*4375.85),Fh=.55*hs,nF=2.+step(.35,hh)+step(.75,hh),Ht=nF*Fh;
  float k=clamp(floor(yk/Fh),0.,nF-1.),k1=min(k+1.,nF-1.),ax=abs(xl)-.48;
  float w=max(max(ax,ay-.56-.08*k),max(k*Fh-yk,yk-(k+1.)*Fh));
  w=min(w,max(max(ax,ay-.56-.08*k1),max(k1*Fh-yk,yk-(k1+1.)*Fh)));
  float Rh=(1.+.35*fract(hh*7.))*hs,rr=(yk-Ht-Rh*(.5-abs(xl))*2.)*.55,dT=.56+.08*(nF-1.);
  w=min(w,max(max(ax,rr+.03),max(ay-dT,Ht-.1-yk)));
  float rf=max(max(rr,-rr-.06),max(max(ay-dT-.1,Ht-.05-yk),abs(xl)-.53));
  // the chimney, on the gable's shoulder
  w=min(w,max(max(abs(xl-.24*sign(hh-.5))-.075,abs(q.y-.28)-.075),max(Ht-yk,yk-Ht-Rh-.45)));
  return vec2(w,rf);
}
#ifdef PHONE
// Consecutive march and normal samples often visit the same block.
// Cache only the block and cut-mode invariants, local to this fragment.
vec2 lastBB=vec2(-1e4);
float lastCm=-1.,lastHash,lastLift,lastType,lastHeight;
vec4 lastKP;
float courtBt;
#endif
#ifdef PHONE
vec2 v9Top(vec2 bl,vec2 bb,float yt,float tw,float well,float cm,float limit){
#else
vec2 v9Top(vec2 bl,vec2 bb,float yt,float tw,float well,float cm){
#endif
  vec2 a=abs(bl);
  float cheb=max(a.x,a.y),uu=mix(bl.x,bl.y,step(a.y,a.x));
#ifdef PHONE
  float hb=lastHash,yk=yt-lastLift;vec4 kp=lastKP;
#else
  float hb=h21(mod(bb,16.)+.37);
  vec4 kp=v9KP(hb,bb,cm);float rz=v9Rise(bb,cm,hb);
  // the keep (drums, rims, roof, finial, spiral) rides up by the rise; parapet, bartizans and bridges stay
  float lift=mix(rz*(kp.z+1.5),(rz-1.)*(3.*kp.z+kp.w+2.4),cm),yk=yt-lift;
#endif
#if HD>=4
  // the art-print tiers: miniature keeps ring the bartizans (a castle on the castle)
  float micro=9.;
  { vec2 tcM=abs(bl)-1.84;float rM=length(tcM),ca2=atan(tcM.y,tcM.x+1e-6);
    float cn=8.,sc=(fract(ca2*cn/TAU)-.5)*TAU/cn,y0=2.6+2.2*fract(hb*3.1);
    vec2 pm=vec2(rM*cos(sc),rM*sin(sc))-vec2(.34,0.);
    float rM2=length(pm),y2=yt-y0+.5;
    float tm=max(rM2-.055,max(-.25-y2,y2-.45));
    float ty2=clamp((y2-.45)/.4,0.,1.);
    micro=min(tm,max((rM2-.08*(1.-ty2))*.75,max(.45-y2,y2-.85)));
  }
#endif
  // the parapet: a corbelled walk that overhangs the court, toothed with merlons
  float cp=(fract(uu*2.+.25)-.5)*.5;
  float par=max(abs(cheb-2.07)-.15,abs(yt)-.3);
  par=min(par,max(max(abs(cheb-2.12)-.1,abs(cp)-.13),max(.2-yt,yt-.68)));
  float cf=(fract(uu*4.)-.5)*.25;
  par=min(par,max(max(abs(cf)-.055,cheb-2.-.22*clamp((yt+.72)/.44,0.,1.)),max(max(-.72-yt,yt+.28),1.95-cheb)));
  // corner bartizans, hung out over the court on cones
  vec2 tc=a-1.84;
  float rT=length(tc),tH=2.6+2.2*fract(hb*3.1);
  float bz=max(rT-.34,max(-.5-yt,yt-tH));
  bz=min(bz,max(rT-.34*clamp((yt+1.35)/.85,0.,1.),max(-1.35-yt,yt+.5)));
  float th=clamp((yt-tH)/1.7,0.,1.);
  float rf=max((rT-.47*(1.-th))*.72,max(tH-yt,yt-tH-1.7));
  float fn=max(rT-max(.016,tw),max(tH+1.6-yt,yt-tH-2.25));
  // the keep: three stepped drums, crenellated at every step, under a roof (cone, onion or pyramid)
#ifdef PHONE
  // Only the keep uses the default shaft, rim, spire and finial. Other blocks replace all four.
  float tyB=lastType,hB=9.,lb=length(bl);
  vec4 tower=vec4(9.);
  if(tyB<.5){
  float st=kp.x,R0=kp.y,Hs=kp.z,rk=v9TK(bl,a,st);
#else
  float st=kp.x,R0=kp.y,Hs=kp.z,rk=v9TK(bl,a,st);
#endif
  float ty=yk/max(Hs,1e-4),k=clamp(floor(ty),0.,2.);
  float sh=max(rk-R0*(1.-.24*k),yk-(k+1.)*Hs);
  sh=min(sh,max(rk-R0*(1.-.24*max(k-1.,0.)),yk-k*Hs));
  float j=clamp(floor(ty),1.,3.),Rj=R0*(1.-.24*(j-1.)),yj=j*Hs,N=max(floor(Rj*14.),1.),cr=(fract(atan(bl.y,bl.x+1e-6)*N/TAU)-.5)*Rj*TAU/N;
  float rim=max(max(abs(rk-Rj-.02)-.09,max(yj-yk,yk-yj-.62)),-max(.11-abs(cr),yj+.32-yk));
#if HD>=1
  // (v20) real string courses: a rounded moulding stands out at every register of every drum
  sh-=.03*smoothstep(.12,.03,abs(fract(yk/.68+.5)-.5)*.68)*step(.1,yk);
#endif
#if HD>=2
  // real fluting of the drums (a ribbed shaft, not paint)
  sh+=.012*smoothstep(tw*3.,tw,.05)*(.5+.5*cos(atan(bl.y,bl.x+1e-6)*N*2.));
#endif
#if HD>=1
  // pepper-pot turrets on every step of the keep (four, folded); at Insane and up a ring of pinnacles between them
  {
    vec2 q2=a-Rj*.7;
    float rq=length(q2),y2=yk-yj,t1=max(rq-.13,max(-.7-y2,y2-.85)),th2=clamp((y2-.85)/.75,0.,1.);
    t1=min(t1,max((rq-.2*(1.-th2))*.75,max(.85-y2,y2-1.6)));
    rim=min(rim,t1);
#if HD>=3
    float ca=(fract(atan(bl.y,bl.x+1e-6)*N/(TAU*2.))-.5)*Rj*TAU*2./N,hp2=clamp((y2-.62)/.55,0.,1.);
    rim=min(rim,max((length(vec2(ca,rk-Rj-.02))-max(.04*(1.-hp2),tw*.6))*.8,max(.62-y2,y2-1.17)));
#endif
  }
#endif
  float y3=3.*Hs+.05,hr=kp.w,hh=clamp((yk-y3)/max(hr,1e-4),0.,1.);
  float pr=mix(1.-hh,1.18*sin(PI*(.18+.82*pow(max(hh,1e-5),.62))),step(.5,st)*step(st,1.5));
  float rk2=max((rk-.56*R0*pr)*.6,max(y3-yk,yk-y3-hr));
#ifdef PHONE
  float fy=y3+hr;
#else
  float fy=y3+hr,lb=length(bl);
#endif
  float fk=min(max(lb-max(.022,tw),max(fy-.15-yk,yk-fy-1.3)),length(vec3(bl,yk-fy-.3))-.13);
  // (Dec 4) one block in seven or so is still a keep; the rest are the other kinds (v9TH), each built from the same pieces so they shade
  // as the keep's do (painted walls, gilt, tiled roofs, finials) and rise and sink with the music as the keeps do
#ifdef PHONE
    tower=vec4(sh,rim,rk2,fk);
  }
  float sh=tower.x,rim=tower.y,rk2=tower.z,fk=tower.w;
#else
  float tyB=v9TH(bb,cm).x,hB=9.;
#endif
  // (Dec 9) the new kinds stand without corner bartizans, so their silhouettes differ from the keeps' at a glance
  { float nB=9.*step(6.5,tyB);bz+=nB;rf+=nB;fn+=nB; }
  if(tyB>.5){
    // (Dec 9b) about one building in three is its neighbourhood's landmark, half as tall again (never the gardens)
    float hs=1.3*(1.-.4*cm)*(1.+.07*vSMB)*(1.+.45*step(.7,fract(hb*29.3))*(1.-step(abs(tyB-6.),.1))),h2=fract(hb*13.7),h4=fract(hb*7.3),an=atan(bl.y,bl.x+1e-6);
    float w9=9.,w10=9.,w11=9.,w12=9.;
    if(tyB<1.5){
      // the rotunda: a drum in a ring of columns under an entablature, a hemispherical dome, a lantern and a finial, on a low podium
      float Rr=1.15+.25*h4,H=(2.2+1.6*h2)*hs,ca=(fract(an*14./TAU)-.5)*TAU/14.*(Rr+.4);
      w9=min(max(lb-Rr,yk-H),max(length(vec2(ca,lb-Rr-.4))-.085,yk-H+.22));
      w9=min(w9,max(lb-Rr-.62,yk-.22));
      w10=max(abs(lb-Rr-.22)-.31,abs(yk-H+.11)-.11);
      w11=max(length(vec2(lb,yk-H))-Rr*1.02,H-yk);
      float yl=H+Rr*.96;
      w10=min(w10,max(lb-.24,max(yl-yk,yk-yl-.5)));
      w11=min(w11,max((lb-.32*(1.-clamp((yk-yl-.5)/.45,0.,1.)))*.7,max(yl+.5-yk,yk-yl-.95)));
      w12=min(max(lb-max(.022,tw),max(yl+.9-yk,yk-yl-1.6)),length(vec3(bl,yk-yl-1.65))-.1);
    }else if(tyB<2.5){
      // the arcaded court: a cloister walk opened in round arches all round, domed towers at its corners, a fountain in the middle
      float Hc=(1.4+.9*h2)*hs,cT=length(a-1.3),Ht=Hc+.75*hs;
      w9=max(max(abs(cheb-1.3)-.25,yk-Hc),-v9Arch(vec2((fract(uu/.62)-.5)*.62,yk),.19,Hc*.55,-1.,1.));
      w9=min(w9,max(cT-.36,yk-Ht));
      w10=max(abs(cheb-1.59)-.05,abs(yk-Hc-.05)-.07);
      w11=max(length(vec2(cT,yk-Ht))-.38,Ht-yk);
      // the cloister walk's lean-to roof, tiled, falling in toward the court
      w11=min(w11,max(max(abs(cheb-1.3)-.29,(yk-Hc-.3+.55*(1.59-cheb))*.87),Hc-.04-yk));
      w12=min(max(cT-max(.02,tw),max(Ht+.3-yk,yk-Ht-.8)),length(vec3(a-1.3,yk-Ht-.82))-.07);
      w10=min(w10,max(abs(lb-.6)-.06,yk-.32));
      w9=min(w9,max(lb-.08,yk-1.05));
      w10=min(w10,max(abs(length(vec2(lb,yk-1.32))-.42)-.035,yk-1.24));
      w12=min(w12,max(lb-.05*(1.-clamp((yk-1.05),0.,1.))-.008,max(1.-yk,yk-2.05)));
    }else if(tyB<3.5){
      // the long hall: walls between buttresses under a steep tiled roof, a gilt rose window in each gable, a fleche on the ridge
      vec2 q=mix(bl,bl.yx,step(.5,fract(hb*3.3))),aq=abs(q);
      float Hw=(1.4+.8*h2)*hs,bx=(fract(q.x/.6+.5)-.5)*.6,f=(yk-Hw-1.15*(1.04-aq.y))*.66;
      w9=max(max(aq.x-1.5,aq.y-.92),yk-Hw);
      w9=min(w9,max(max(max(abs(bx)-.07,aq.y-1.06),aq.x-1.35),yk-Hw+.15));
      w9=min(w9,max(max(aq.x-1.5,f+.1),Hw-.2-yk));
      w11=max(max(f,-f-.12),max(aq.x-1.6,Hw-.12-yk));
      vec2 rw=vec2(q.y,yk-Hw-.42);float rr=length(rw),ra=atan(rw.y,rw.x+1e-6);
      w10=length(vec2(rr-.35,aq.x-1.52))-.045;
      w10=min(w10,max(max(abs(rr-.175)-.175,abs((fract(ra*8./TAU)-.5)*TAU/8.*rr)-.018),abs(aq.x-1.51)-.03));
      w11=min(w11,max((lb-.22*(1.-clamp((yk-Hw-1.)/1.5,0.,1.)))*.7,max(Hw+.9-yk,yk-Hw-2.5)));
      w12=min(max(lb-max(.02,tw),max(Hw+2.4-yk,yk-Hw-3.)),length(vec3(bl,yk-Hw-3.05))-.08);
      // (Dec 9) a church: a square west tower at one end of the nave under a tall octagonal spire, pinnacles at its corners
      { vec2 tq=vec2(q.x+1.36,q.y),at=abs(tq);float Ht=Hw+2.3*hs,Hp=4.6*hs,sp=clamp((yk-Ht)/Hp,0.,1.);
        w9=min(w9,max(max(at.x,at.y)-.44,yk-Ht));
        w10=min(w10,max(max(at.x,at.y)-.5,abs(yk-Ht+.06)-.07));
        w11=min(w11,max((v9Oct(at)-.4*(1.-sp))*.5,max(Ht-yk,yk-Ht-Hp)));
        w12=min(w12,max(length(at-.4)-max(.055*(1.-clamp((yk-Ht)/.7,0.,1.)),tw),max(Ht-.1-yk,yk-Ht-.7)));
        w12=min(w12,max(length(tq)-max(.02,tw),max(Ht+Hp-.1-yk,yk-Ht-Hp-.5))); }
    }else if(tyB<4.5){
      // the open lantern: four posts and a stack of square frames on a podium, a lamp hung inside, a pyramid cap
      float HL=(3.2+2.2*h2)*hs,yc=clamp((yk-HL)/1.4,0.,1.),yl=HL*.52;
      w9=min(max(length(a-.78)-.1,yk-HL),max(cheb-1.15,yk-.35));
      w10=max(max(abs(cheb-.8)-.11,abs(mod(yk+.65,1.3)-.65)-.06),max(.4-yk,yk-HL));
      w11=max((cheb-1.02*(1.-yc))*.7,max(HL-yk,yk-HL-1.4));
      w12=min(length(vec3(bl,yk-yl))-.42,max(lb-max(.02,tw),max(yl-yk,yk-HL)));
      w12=min(w12,max(lb-max(.022,tw),max(HL+1.3-yk,yk-HL-2.1)));
    }else if(tyB<5.5){
      // the ramp tower: a slender shaft wound with a broad spiral ramp and its gilt rail, under a tall cone
      float HS=(4.+3.*h2)*hs,Pp=1.25+.5*fract(hb*21.),yw=mod(yk-an/TAU*Pp+Pp*.5,Pp)-Pp*.5,yc=clamp((yk-HS)/1.8,0.,1.);
      w9=min(max(lb-.62,yk-HS),max(lb-1.5,yk-.4));
      hB=max(max(abs(lb-1.)-.4,abs(yw)-.06)*.8,max(.4-yk,yk-HS));
      w10=max(max(abs(lb-1.37)-.03,abs(yw-.15)-.03)*.8,max(.4-yk,yk-HS));
      w11=max((lb-.9*(1.-yc))*.7,max(HS-yk,yk-HS-1.8));
      w12=min(max(lb-max(.022,tw),max(HS+1.7-yk,yk-HS-2.4)),length(vec3(bl,yk-HS-2.45))-.1);
    }else if(tyB>6.5){
      vec2 q=mix(bl,bl.yx,step(.5,fract(hb*3.3))),aq=abs(q);
      if(tyB<7.5){
        // (Dec 9) the gatehouse: on a podium, two round towers with corbelled rings and conical roofs flank a battlemented gate block;
        // the passage runs through it under a gilt portcullis (it drops a little with the bass), a drawbridge lies across the wall walk
        float Hg=(2.+.9*h2)*hs+.7,Hc=Hg*.74,y2=yk-.7;
        vec2 tq=vec2(aq.x-1.02,q.y);float rt=length(tq);
        w9=min(max(max(aq.x-1.62,aq.y-1.),yk-.7),max(rt-.6,yk-Hg));
        float gb=max(max(aq.x-1.02,aq.y-.7),yk-Hc),pa=v9Arch(vec2(q.x,y2),.4,Hc*.42-.7,-1.,1.);
        w9=min(w9,max(gb,-pa));
        float mq=(fract(q.x*2.5)-.5)*.4,gpr=max(max(aq.x-1.02,abs(aq.y-.63)-.08),max(Hc-.05-yk,yk-Hc-.34));
        w9=min(w9,max(gpr,-max(abs(mq)-.09,Hc+.16-yk)));
        w10=max(abs(rt-.66)-.08,abs(yk-Hg+.14)-.15);
        float pg=min(abs(fract(q.x/.15)-.5)*.15,abs(fract(y2/.17)-.5)*.17)-.017;
        w10=min(w10,max(max(abs(q.y-.5)-.025,pg),max(pa,Hc*.1+.3*vSMB-y2)));
        w11=max((rt-.76*(1.-clamp((yk-Hg)/1.5,0.,1.)))*.7,max(Hg-yk,yk-Hg-1.5));
        w12=max(rt-max(.02,tw),max(Hg+1.4-yk,yk-Hg-1.95));
        // the drawbridge and its two chains up to the towers
        w9=min(w9,max(max(aq.x-.38,abs(q.y-1.62)-.62),abs(yk-.68)-.05));
        vec2 ca=vec2(q.y-.72,y2-Hc*.5+.7),cb=vec2(1.5,.73-Hc*.5);float ch=clamp(dot(ca,cb)/dot(cb,cb),0.,1.);
        w10=min(w10,length(vec2(aq.x-.36,length(ca-cb*ch)))-max(.022,tw));
      }else if(tyB<8.5){
        // (Dec 9) the guild hall: tall walls under a steep roof, crow-stepped gables standing above the roof at both ends with a ball on
        // every step's top, two chimneys on one slope
        float Hw=(1.8+.8*h2)*hs,Rf=1.35*hs,f=(yk-Hw-Rf*(.88-aq.y)/.88)*.55;
        w9=max(max(aq.x-1.42,aq.y-.86),yk-Hw);
        w9=min(w9,max(max(aq.x-1.42,f+.04),Hw-.2-yk));
        float sy=ceil(aq.y/.18)*.18,gt=Hw+Rf*(1.-sy/.88)+.14;
        w9=min(w9,max(max(abs(aq.x-1.4)-.08,aq.y-.9),yk-gt)*.8);
        w11=max(max(f,-f-.1),max(aq.x-1.36,Hw-.1-yk));
        w12=length(vec3(aq.x-1.4,(fract(aq.y/.18)-.5)*.18,yk-gt-.07))-.06+9.*step(.9,aq.y);
        w9=min(w9,max(max(abs(aq.x-.72)-.09,abs(q.y-.42)-.09),max(Hw-yk,yk-Hw-Rf-.3)));
        w10=max(max(aq.x-1.44,aq.y-.88),abs(yk-Hw+.03)-.05);
      }else if(tyB<9.5){
        // (Dec 9) a row of three half-timbered houses, each its own height, with its neighbour taken too so the march never overshoots
        float xi=clamp(floor(q.x+.5),-1.,1.),xn=clamp(xi+sign(q.x-xi),-1.,1.);
        vec2 h0=v9House(q,xi,yk,hs,hb),h1=v9House(q,xn,yk,hs,hb);
        w9=min(h0.x,h1.x);w11=min(h0.y,h1.y);
      }else if(tyB>10.5){
        // (Dec 9) the bell tower : a square shaft to the belfry, four corner posts round the open belfry, a bell
        // hung in it that rocks to one side on each snare and to the other on the next, a cornice and a pyramid spire
        float HL=(3.2+2.2*h2)*hs,yB=HL*.6,yc=clamp((yk-HL)/1.6,0.,1.);
        w9=min(max(cheb-.66,yk-yB),max(cheb-1.15,yk-.35));
        w9=min(w9,max(max(cheb-.7,length(a-.58)-.12),max(yB-yk,yk-HL)));
        w10=max(abs(cheb-.7)-.06,min(abs(yk-yB-.04),abs(yk-HL+.04))-.08);
        w11=max((cheb-.86*(1.-yc))*.7,max(HL-yk,yk-HL-1.6));
        float sdN=mod(gSnN,2.)*2.-1.,bsw=.42*sdN*(2.*smoothstep(0.,.4,gSnA)-1.);
        vec2 bq=vec2(bl.x,yk-HL+.16);bq=vec2(bq.x*cos(bsw)-bq.y*sin(bsw),bq.x*sin(bsw)+bq.y*cos(bsw));
        float bLn=min(HL-yB-.4,.8),bT=clamp(-bq.y/bLn,0.,1.),bR=length(vec2(bq.x,bl.y));
        w12=max((bR-.1-.26*bT*bT)*.8,max(bq.y+.05,-bq.y-bLn));
        w12=min(w12,max(lb-max(.022,tw),max(HL+1.5-yk,yk-HL-2.2)));
      }else{
        // (Dec 9) twin round towers: a tall one and a short one joined by a battlemented curtain wall, each with a corbelled ring under a
        // tall witch-hat roof
        float HA=(2.9+1.7*h2)*hs,HB=HA*.64;
        vec2 cA=q-vec2(-.82,.38),cB=q-vec2(.92,-.42);float rA=length(cA),rB=length(cB);
        w9=min(max(rA-.6,yk-HA),max(rB-.48,yk-HB));
        vec2 bw=vec2(1.74,-.8);float hw=clamp(dot(cA,bw)/dot(bw,bw),0.,1.),cwd=length(cA-bw*hw),Hc=HB*.62;
        w9=min(w9,max(max(cwd-.15,yk-Hc-.3),-max(abs((fract(hw*9.)-.5)/9.*1.91)-.05,Hc+.12-yk)));
        w10=min(max(abs(rA-.66)-.07,abs(yk-HA+.15)-.15),max(abs(rB-.54)-.07,abs(yk-HB+.13)-.13));
        w11=min(max((rA-.8*(1.-clamp((yk-HA)/2.4,0.,1.)))*.65,max(HA-yk,yk-HA-2.4)),max((rB-.64*(1.-clamp((yk-HB)/1.8,0.,1.)))*.65,max(HB-yk,yk-HB-1.8)));
        w12=min(max(rA-max(.02,tw),max(HA+2.3-yk,yk-HA-2.9)),max(rB-max(.02,tw),max(HB+1.7-yk,yk-HB-2.25)));
      }
    }else{
      // the hanging garden: four stepped terraces edged with hedges, a little domed pavilion on top
      float th=.85*hs,kz=clamp(floor(yk/th),0.,3.),jz=clamp(floor(yk/th+.5)-1.,0.,3.),yp=4.*th;
      w9=min(max(cheb-(1.62-.32*kz),yk-(kz+1.)*th),max(cheb-(1.62-.32*max(kz-1.,0.)),yk-kz*th));
      w11=length(vec2(cheb-(1.62-.32*jz)+.13,yk-(jz+1.)*th-.09))-.12;
      w11=min(w11,length(vec3((fract(uu/.46)-.5)*.46,cheb-(1.62-.32*jz)+.17,yk-(jz+1.)*th-.3))-.17+9.*step(2.5,jz));
      w9=min(w9,max(lb-.42,max(yp-.1-yk,yk-yp-.55)));
      w11=min(w11,max(length(vec2(lb,yk-yp-.55))-.46,yp+.55-yk));
      w12=max(lb-max(.022,tw),max(yp+.9-yk,yk-yp-1.6));
    }
    sh=w9;rim=w10;rk2=w11;fk=w12;
  }
  float wo=9.*well;
  sh+=wo;rim+=wo;rk2+=wo;fk+=wo;
  // bridges across the courts: a spoke from each block to the street's midline; both halves of a span share the edge's id
  float zk=1.-smoothstep(.5,.72,max(uP2.w,0.));
#ifdef PHONE
  // A live bridge starts at yb >= 2.2 and its arch drops at most 1.67.
  // A disabled one has the +9 offset and can get no closer than 8.64.
  float br=9.;
  if(limit>8.5||(zk>.02&&lastHeight>=2.4&&min(a.x,a.y)-.36<=limit&&yt>=.52-limit)){
  vec2 dr=sign(bl)*vec2(step(a.y,a.x),1.-step(a.y,a.x));
#else
  vec2 dr=sign(bl)*vec2(step(a.y,a.x),1.-step(a.y,a.x));
#endif
  float eh=h21(mod(bb+max(dr,vec2(0.))+abs(dr)*.31,16.)+.91);
  // (Dec 4) a bridge only joins two buildings that can take it (keeps, rotundas, courts, ramp towers), and no higher than the lower one
#ifdef PHONE
  vec2 nT0=vec2(lastType,lastHeight),nT1=v9TH(bb+dr,cm);
#else
  vec2 nT0=v9TH(bb,cm),nT1=v9TH(bb+dr,cm);
#endif
#ifdef PHONE
  float bOk=step(2.4,min(nT0.y,nT1.y));
#else
  float bOk=v9BOk(nT0.x)*v9BOk(nT1.x)*step(2.4,min(nT0.y,nT1.y));
#endif
  float al=max(a.x,a.y),sd=min(a.x,a.y),yb=min(4.7+3.2*fract(eh*5.3),min(nT0.y,nT1.y)-.2),sp=al-2.;
  float bK=9.*step(eh,.33)+9.*step(zk,.02)+9.*(1.-bOk);
  float yu=yb-.42-1.25*v9Sq(1.-clamp(sp*.5,0.,1.));
#ifdef PHONE
  br=max(max(sd-.36*zk,max(yu-yt,yt-yb)),1.3-al)+bK;
  }
#else
  float br=max(max(sd-.36*zk,max(yu-yt,yt-yb)),1.3-al)+bK;
#endif
#if HD>=1
  // crenellated rails along each bridge; a gatehouse turret where the span meets its block at Cinema and up
  float cq=(fract(al*2.)-.5)*.5;
  br=min(br,max(max(abs(sd-.3)-.05,abs(cq)-.14),max(yb-yt,yt-yb-.3))+bK);
#endif
#if HD>=2
  { float rg=length(vec2(sd,al-1.95));
    br=min(br,max(rg-.34,abs(yt-yb+.3)-.9)+bK);
    float tg2=clamp((yt-yb-.6)/.9,0.,1.);
    br=min(br,max((rg-.46*(1.-tg2))*.75,max(yb+.6-yt,yt-yb-1.5))+bK); }
#endif
  // assemble: nearest piece wins; the piece id is computed without branches
#if HD>=4
  bz=min(bz,micro);
#endif
#if HD>=1
  // (v20) flying buttresses from the corner bartizans up to the keep, bowed like a drawn bow
  { float fu=(a.x+a.y)*.70711,fv=abs(a.x-a.y)*.70711;
    vec2 fA=vec2(2.42,1.5+tH*.22),fB=vec2(R0*.86,Hs*.8+.3+lift),pa=vec2(fu,yt)-fA,ba=fB-fA;
    float fh=clamp(dot(pa,ba)/max(dot(ba,ba),1e-5),0.,1.);pa.y-=2.*fh*(1.-fh)*(.35+.1*Hs);
    par=min(par,max(length(pa-ba*fh)-.075,fv-.075)*.8+wo+9.*cm*step(rz,.95)+9.*step(.5,tyB)); }
#endif
  // (v20) the spiral gallery: a walkway winding up one keep in two, a helter-skelter of lamps
#ifdef PHONE
  float hel;
#else
  float hx=step(.5,fract(hb*11.3)),Pp=1.25+.5*fract(hb*21.),yw=mod(yk-atan(bl.y,bl.x+1e-6)/TAU*Pp+Pp*.5,Pp)-Pp*.5;
  float Rc=R0*(1.-.24*k),hel=max(max(abs(rk-Rc-.06)-.1,abs(yw)-.05)*.85,max(.04-yk,yk-(k+1.)*Hs))+wo+9.*(1.-hx);
#endif
#if HD<1
  hel=9.;
#endif
  hel=mix(hel,hB+wo,step(.5,tyB));
  float d=min(min(par,bz),min(sh,min(rim,min(rf,min(rk2,min(fn,min(fk,min(br,hel))))))));
  float e=d+1e-5,id=8.;
  id=mix(id,9.,step(min(bz,sh),e));
  id=mix(id,10.,step(rim,e));
  id=mix(id,11.,step(min(rf,rk2),e));
  id=mix(id,12.,step(min(fn,fk),e));
  id=mix(id,13.,step(br,e));
  id=mix(id,16.,step(hel,e));
  return vec2(d,id);
}
#if HD>=1
// (v20) the sky fleet: spindle castles float over a third of the blocks, each kept inside its own block's column so no street is ever crossed.
vec2 v9Float(vec3 p,float yt,float tw){
  vec2 cl=floor((p.xz-4.)/16.),lo=p.xz-cl*16.-12.;
  float hf=h21(mod(cl,8.)+.71),r=length(lo),sc=.78+.26*fract(hf*9.1),h=yt-(13.+13.*fract(hf*17.3))-1.2*vSMB;
  // a cheap bounding column first: most samples are far from every floater
  float bnd=max(r-2.5,max(h-8.,-11.-h))+9.*step(hf,.56);
  if(bnd>.6)return vec2(bnd,17.);
  float j=floor(h/.8),Rj=2.25*sc*pow(max(clamp(1.+(j+1.)/(8.*sc),0.,1.),1e-5),.72),Rk=2.25*sc*pow(max(clamp(1.+(j+2.)/(8.*sc),0.,1.),1e-5),.72);
  float hu=max(min(max(r-Rj,abs(h-(j+.5)*.8)-.4),max(r-Rk,abs(h-(j+1.5)*.8)-.4)),max(h,-8.*sc-h));
  float dr=max(r-1.35*sc,max(-h,h-3.4));
  float cr=max(abs(r-1.42*sc)-.09,max(.0-h,h-.4));cr=min(cr,max(abs(r-1.42*sc)-.09,abs(h-3.5)-.14));
  float tt=clamp((h-3.5)/3.,0.,1.),rf=max((r-1.75*sc*sin(PI*(.16+.84*pow(max(tt,1e-5),.62))))*.6,max(3.5-h,h-6.5));
  float fi=min(max(r-max(.03,tw),max(6.4-h,h-7.9)),length(vec3(lo,h-6.9))-.16);
  fi=min(fi,max(r-max(.04,tw),max(-8.*sc-2.2-h,h+8.*sc)));
  fi=min(fi,length(vec3(lo,h+8.*sc+2.2))-.24);
  float bd=min(hu,dr),d=min(min(bd,cr),min(rf,fi))+9.*step(hf,.56),e=d+1e-5;
  float id=17.;
  id=mix(id,10.,step(cr+9.*step(hf,.56),e));
  id=mix(id,18.,step(rf+9.*step(hf,.56),e));
  id=mix(id,12.,step(fi+9.*step(hf,.56),e));
  return vec2(d*.9,id);
}
#endif
#ifdef PHONE
float de(vec3 p,bool cappedStep){
#else
float de(vec3 p){
#endif
  float Ly=vLY,lv=min(floor(p.y/Ly),0.),y=p.y-lv*Ly,lev=mod(lv,8.),top=step(-.5,lv);
  vec2 cc=floor(p.xz*.125+.5),uv=p.xz-cc*8.,a2=abs(uv);
  vec2 bb=floor(p.xz*.125),bl=p.xz-bb*8.-4.;
  // nave frame: distance across the nearest nave, bays counted from the crossing edge
  float ac=min(a2.x,a2.y),q=max(a2.x,a2.y)-vW,s=ac-vW,K=vRV/vW;
  // pixel footprint here: thin mouldings never get thinner than about two pixels, so far silhouettes stay unbroken
  float tw=length(p-uP1.xyz)*gPx,tw9=.9*tw;
#ifdef PHONE
  // Above the courts by more than the nave half-width, the nearest hall term is
  // the wall top until the +9 masks can compete. Only capped march steps can
  // discard larger distances. Keep exact samples for normals, AO and the cut.
  // Only the top and the cutaway use the city. Refresh these parameters
  // once on entering a block, including a change of scale at the cut.
  // Lower halls have d <= 2.25 (the widest recess). Four units below the
  // cut, even its lowest point at vCUT-.9 is already 3.1 units away.
  float cm=(1.-top)*step(vCUT,1e3);
  bool cityInRange=top>.5||(cm>.5&&vCUT-p.y<4.);
  if(cityInRange&&(any(notEqual(bb,lastBB))||cm!=lastCm)){
    lastBB=bb;lastCm=cm;courtBt=v9Block(bb,0.);
    float hb=h21(mod(bb,16.)+.37);
    vec4 kp=v9KP(hb,bb,cm);
    float rz=v9Rise(bb,cm,hb);
    lastHash=hb;lastKP=kp;
    lastLift=mix(rz*(kp.z+1.5),(rz-1.)*(3.*kp.z+kp.w+2.4),cm);
    vec2 typ=v9TH(bb,cm);
    lastType=typ.x;lastHeight=typ.y;
  }
  float d,cheb=max(abs(bl.x),abs(bl.y)),mWell,mRot;
  if(top>.5&&y>=gYD+2.01&&vCUT>1e3&&(cappedStep||y<gYD+8.5)){
    d=min(y-gYD,8.5);gMat=0.;
    mWell=float(courtBt==1.);mRot=0.;
  }else if(top>.5&&vCUT>1e3&&uP1.y>=0.){
    // Open courts have straight walls. The crossing drum and lantern
    // cutouts are narrower than the nave, and cannot extend it here.
    float bt=courtBt,vp=fract(q)-.5;
    bool rose=bt==3.,glass=bt==5.,arcade=!rose&&!glass;
    mWell=float(bt==1.);mRot=0.;
    float ra=.5*vKA,yy=max(y-vYA,0.);
    float mRose=float(rose),mGlass=float(glass),mArc=float(arcade);
    // vKA >= 1, so both offsets are nonnegative. Only one length is needed.
    vec2 f=abs(fract(bl)-.5);
    float ais=max(length(vec2(min(f.x,f.y)+ra-.5,yy))-ra,step(bt,.5)*(1.-cheb)-9.*step(.5,bt));
    // elevation: arcade, a triforium gallery of three openings per bay, a splayed clerestory window
    float tri=max(v9Arch(vec2((fract(q*3.)-.5)/3.,y-gT0),.136,gT1-gT0-.32,0.,1.25),s-.4);
    // (walls of glass use the same splayed embrasure, from the dado to the vault)
    float cle=max(v9Arch(vec2(vp,y),mix(.4,.42,mGlass),mix(gCy0,gGy0,mGlass),mix(gC0,.5,mGlass),K)+.35*max(s,0.),s-mix(.16,.22,mGlass));
    // rose-window walls: a shallow recess behind the piers from the floor to the vault
    float rsw=max(y-vYS+.3,s-.25);
    float A=min(s,min(min(min(ais,tri)+9.*(1.-mArc),cle+9.*(1.-mArc-mGlass)),rsw+9.*(1.-mRose)));
    if(bt==2.)A=min(A,length(vec2(length(bl),max(y-(vYS-.4),0.)))-1.45);
    A=min(A,gYD-y);
    // Keep the well mask and banner mix in their original arithmetic order.
    A=min(A,cheb-.85+9.*(1.-mWell));
    float wall=-A;
    // Pier bases, rails and archivolts
    vec2 gi=clamp(floor(bl+.5),-2.,2.),g=bl-gi;
    float lg=length(g),ag=min(abs(g.x),abs(g.y)),bg=max(abs(g.x),abs(g.y));
    float mi=max(abs(gi.x),abs(gi.y));
    float radius=mi>1.5?(arcade?.13:.075):((bt==2.&&mi<.5)?.26:.1);
    float pr=max(radius*(y>=vYA?.55:1.),tw9);
    float pier=min(lg-pr,length(vec2(ag,bg-pr))-pr*.38);
    pier=min(pier,max(lg-pr-.06,min(abs(y-vYA+.04),abs(y-vYS+.04))-.045));
    pier=min(pier,max(bg-pr-.13,y-.2));
    pier=min(pier,max(lg-pr-.08,y-.3));
    pier=min(pier,length(vec2(lg-pr-.05,y-.34))-.045);
    if((bt==1.&&mi<.5)||(bt==2.&&mi==1.))pier+=9.;
    pier=max(pier,y-gYD+.02);
    float rail=min(abs(v9Oct(a2)-1.62)+9.*step(.5,v9Cross(cc,0.)),abs(cheb-.92)+9.*(1.-mWell));
    pier=min(pier,max(rail-.06,y-.22));
    float bn=max(floor(q+.5),0.),bz=q-bn,maj=step(bn,.5),sc=1.+.4*maj,tz=1.+.5*maj;
    float rib=min(max(abs(bz)-max(.12*tz,tw9),-(s+.12*sc)),max(abs(bz)-max(.07*tz,tw9),-(s+.28*sc)));
    rib=max(rib,max(s-.01,max(vYS-.08-y,y-gYD+.3)));
    float aA=length(vec2(abs(vp)-.5+ra,yy))-ra;
    float arc=max(max(abs(aA-.045)-max(.045,tw9),abs(s+.015)-.055),vYA-.02-y)+9.*(1.-mArc*step(.05,q));
    rib=min(rib,arc);
    float bbq=fract(q*.5)-.5,by1=gT0-.1;
    float ban=max(max(abs(s+.28)-.008,abs(bbq)-.17),max(y-by1,by1-1.75-.45*vSMB-y))+9.*step(q,.02);
    { float bL=by1-(by1-1.)*(.15+.85*gUnf)+.3*vSMB,bfl=v9Sq(clamp((by1-y)/max(by1-1.,.5),0.,1.))*.16*exp(-gSnA*2.6);
      float banH=max(max(abs(s+.28+bfl)-.008,abs(bbq)-.18),max(y-by1,(bL+1.2*(.18-abs(bbq))-y)*.64));
      banH=min(banH,max(length(vec2(s+.28,y-by1-.01))-.022,abs(bbq)-.23));
      ban=mix(banH+9.*step(q,.02),ban,top); }
    float d0=min(min(wall,rib),pier);
    d=min(d0,ban);
    float dd=d+1e-5;
    gMat=mix(mix(0.,2.,step(pier,dd)),1.+3.*step(arc,dd),step(rib,dd));
    gMat=mix(gMat,7.,step(ban,d0));
  }else{
  float ct=v9Cross(cc,lev),bt=v9Block(bb,lev),oc=v9Oct(a2);
#else
  float ct=v9Cross(cc,lev),bt=v9Block(bb,lev),oc=v9Oct(a2);
#endif
  // room masks (branch-free: every shape is computed and switched off with a large offset)
#ifdef PHONE
  float mRose=step(2.5,bt)*step(bt,3.5),mGlass=step(4.5,bt),mArc=1.-mRose-mGlass;
  mRot=step(1.5,bt)*step(bt,2.5);mWell=step(.5,bt)*step(bt,1.5);
#else
  float mRose=step(2.5,bt)*step(bt,3.5),mGlass=step(4.5,bt),mArc=1.-mRose-mGlass,mRot=step(1.5,bt)*step(bt,2.5),mWell=step(.5,bt)*step(bt,1.5);
#endif
  float mLan=step(ct,.5),mDome=step(.5,ct)*step(ct,1.5);
  // (v19) the top level has no vault: its naves are open courts
  float nave=mix(v9Sec(ac,y,vW,vYS,vRV),ac-vW,top);
  // aisles: pointed groin vaults over a unit grid of piers (a glazed core wall closes them in blocks of type 0)
#ifdef PHONE
  vec2 f=abs(fract(bl)-.5);float ra=.5*vKA,yy=max(y-vYA,0.),vp=fract(q)-.5;
#else
  vec2 f=abs(fract(bl)-.5);float ra=.5*vKA,yy=max(y-vYA,0.),vp=fract(q)-.5,cheb=max(abs(bl.x),abs(bl.y));
#endif
  float ais=max(min(length(vec2(f.x+ra-.5,yy)),length(vec2(f.y+ra-.5,yy)))-ra,step(bt,.5)*(1.-cheb)-9.*step(.5,bt));
  // elevation: arcade, a triforium gallery of three openings per bay, a splayed clerestory window
  float tri=max(v9Arch(vec2((fract(q*3.)-.5)/3.,y-gT0),.136,gT1-gT0-.32,0.,1.25),s-.4);
  // (walls of glass use the same splayed embrasure, from the dado to the vault)
  float cle=max(v9Arch(vec2(vp,y),mix(.4,.42,mGlass),mix(gCy0,gGy0,mGlass),mix(gC0,.5,mGlass),K)+.35*max(s,0.),s-mix(.16,.22,mGlass));
  // rose-window walls: a shallow recess behind the piers from the floor to the vault
  float rsw=max(y-vYS+.3,s-.25);
  float A=min(nave,min(min(min(ais,tri)+9.*(1.-mArc),cle+9.*(1.-mArc-mGlass)),rsw+9.*(1.-mRose)));
  // round rooms: a rotunda in its block, or a dome on a drum over its crossing
  float rd=length(vec2(length(mix(uv,bl,mRot)),max(y-mix(gApex+.3,vYS-.4,mRot),0.)))-mix(1.75,1.45,mRot);
  A=min(A,rd+9.*(1.-max(mRot,mDome)));
  // the camera level's floor is not in the field: the march meets it as an exact plane (the mirror bounce)
  A=max(A,-y-9.*step(abs(lv-min(floor(uP1.y/Ly),0.)),.5));
  // (v19) above the wall tops of the top level there is only sky
  A=min(A,gYD-y+1e3*(1.-top));
  // lantern shafts and void wells pass through every level; domes rise over their crossings
  A=min(A,min(oc-1.55+9.*(1.-mLan),cheb-.85+9.*(1.-mWell)));
  float wall=-A;
  // colossal clustered piers on the grid (none inside the wells; a rotunda keeps only its central column)
  vec2 gi=clamp(floor(bl+.5),-2.,2.),g=bl-gi;
  float lg=length(g),ag=min(abs(g.x),abs(g.y)),bg=max(abs(g.x),abs(g.y));
  float mi=max(abs(gi.x),abs(gi.y)),rm=mWell*step(mi,.5)+mRot*step(.5,mi)*step(mi,1.5);
  // above the arcade capitals a pier continues only as a slender vaulting shaft up the nave wall
  float pr=max(mix(mix(.1,.26,mRot*step(mi,.5)),mix(.13,.075,mGlass+mRose),step(1.5,mi))*mix(1.,.55,step(vYA,y)),tw9);
  float pier=min(lg-pr,length(vec2(ag,bg-pr))-pr*.38);
  pier=min(pier,max(lg-pr-.06,min(abs(y-vYA+.04),abs(y-vYS+.04))-.045));
  // (Dec 4) moulded bases: a square plinth, a round sub-base and a torus, so every pier stands on the pavement
  pier=min(pier,max(bg-pr-.13,y-.2));
  pier=min(pier,max(lg-pr-.08,y-.3));
  pier=min(pier,length(vec2(lg-pr-.05,y-.34))-.045)+9.*rm;
  pier=max(pier,top*(y-gYD+.02)-(1.-top));
  // balustrades round the wells in every floor
  pier=min(pier,max(min(abs(oc-1.62)+9.*(1.-mLan),abs(cheb-.92)+9.*(1.-mWell))-.06,y-.22));
  // transverse archivolts at every bay boundary in two stepped orders (the crossing arches are heavier)
  float bn=max(floor(q+.5),0.),bz=q-bn,maj=step(bn,.5),sc=1.+.4*maj,tz=1.+.5*maj;
  float rib=min(max(abs(bz)-max(.12*tz,tw9),-(nave+.12*sc)),max(abs(bz)-max(.07*tz,tw9),-(nave+.28*sc)));
  rib=max(rib,max(nave-.01,vYS-.08-y));
  rib=max(rib,top*(y-gYD+.3)-(1.-top));
  // diagonal and ridge ribs of the vault (the crossing's diagonals run corner to corner); none across shafts and domes
#ifdef PHONE
  // Vault ribs, hanging wheels and portcullises have +9 here on the open level.
  float vr=9.,cor=9.,por=9.;
  if(top<.5||y>gYD+2.01){
    float sv=clamp((y-vYS)/max(gApex-vYS,.01),0.,1.);
    float dg=mix(abs(abs(vp)-.5*(1.-sv))*.75,abs(a2.x-a2.y)*.7071,step(q,0.));
    vr=max(max(min(dg,ac)-max(.05,tw9),abs(nave+.05)-.06),vYS-y);
    vr=max(vr,mLan*(1.6-oc)+mDome*(1.8-length(uv))-(1.-mLan-mDome))+9.*top;
    float cq=(q-.5+gSw)*.5,cqd=abs(cq-floor(cq+.5))*2.,cR=length(vec2(ac,cqd)),cY=gApex-1.15-.35*vSMB;
    cor=length(vec2(cR-.72-.2*vSMB,y-cY))-.024;
    cor=min(cor,length(vec2(cR,y-cY+.62))-.075);
    cor=min(cor,max(cR-.034,cY-y));
    cor=min(cor,length(vec2(cR,y-cY-.34))-.1);
    cor+=9.*step(q,.02)+9.*top;
    float pyy=vYS+.85-.6*vSMB,pdx=abs(fract(ac/.36+.5)-.5)*.36-.024,pdy=abs(fract((y-pyy)/.5+.5)-.5)*.5-.024;
    por=max(max(min(pdx,pdy),pyy-y),max(abs(bz)-.05,nave));
    por=min(por,max(max(pdx+.024*smoothstep(pyy,pyy-.3,y),pyy-.3-y),max(max(abs(bz)-.05,y-pyy),nave)));
    por+=9.*(top+1.-maj);
  }
#else
  float sv=clamp((y-vYS)/max(gApex-vYS,.01),0.,1.);
  float dg=mix(abs(abs(vp)-.5*(1.-sv))*.75,abs(a2.x-a2.y)*.7071,step(q,0.));
  float vr=max(max(min(dg,ac)-max(.05,tw9),abs(nave+.05)-.06),vYS-y);
  vr=max(vr,mLan*(1.6-oc)+mDome*(1.8-length(uv))-(1.-mLan-mDome))+9.*top;
#endif
  // arcade archivolts: a gilt moulding with lamps round every arch of the nave arcade
  float aA=length(vec2(abs(vp)-.5+ra,yy))-ra;
  float arc=max(max(abs(aA-.045)-max(.045,tw9),abs(s+.015)-.055),vYA-.02-y)+9.*(1.-mArc*step(.05,q));
  rib=min(rib,arc);
  // (v15) coronas: a gilt wheel of jewel lamps hangs from the vault down the middle of every second bay, with a pendant
  // jewel beneath it and a fine chain up to the crown. It is the realm's only structure in the air, so a nave reads as a
  // vaulted volume with depth instead of as a tube of rings, and it gives the high and air bands a surface of their own.
  // (the wheel is 0.72 across, so it needs the two-bay window: one corona every two bays)
#ifdef PHONE

#else
  float cq=(q-.5+gSw)*.5,cqd=abs(cq-floor(cq+.5))*2.,cR=length(vec2(ac,cqd)),cY=gApex-1.15-.35*vSMB;
  float cor=length(vec2(cR-.72-.2*vSMB,y-cY))-.024;                 // the wheel
  cor=min(cor,length(vec2(cR,y-cY+.62))-.075);             // the pendant jewel under it
  cor=min(cor,max(cR-.034,cY-y));                          // the chain up into the vault
  cor=min(cor,length(vec2(cR,y-cY-.34))-.1);               // the crown it hangs from
  cor+=9.*step(q,.02)+9.*top;                                     // naves only (not over a crossing or a well)
#endif
  // (v18) banners hang in front of the arcade every second bay; they sway with the smoothed bass only
  float bbq=fract(q*.5)-.5,by1=gT0-.1;
  float ban=max(max(abs(s+.28)-.008,abs(bbq)-.17),max(y-by1,by1-1.75-.45*vSMB-y))+9.*step(q,.02);
  // (v23) in the great halls (lower levels) they are long heraldic hangings on a gilt rod: from under the triforium down to about one unit over
  // the floor, cut to a swallowtail; they roll up and drop again on a new section (gUnf), the smoothed bass lifts the foot, the snare flicks
  // the foot out into the nave. The top level keeps its banners exactly as they were.
  { float bL=by1-(by1-1.)*(.15+.85*gUnf)+.3*vSMB,bfl=v9Sq(clamp((by1-y)/max(by1-1.,.5),0.,1.))*.16*exp(-gSnA*2.6);
    float banH=max(max(abs(s+.28+bfl)-.008,abs(bbq)-.18),max(y-by1,(bL+1.2*(.18-abs(bbq))-y)*.64));
    banH=min(banH,max(length(vec2(s+.28,y-by1-.01))-.022,abs(bbq)-.23));
    ban=mix(banH+9.*step(q,.02),ban,top); }
  // (v19) portcullises hang raised in the great halls' crossing arches, and slam a little lower on every kick (smoothed bass only)
#ifdef PHONE

#else
  float pyy=vYS+.85-.6*vSMB,pdx=abs(fract(ac/.36+.5)-.5)*.36-.024,pdy=abs(fract((y-pyy)/.5+.5)-.5)*.5-.024;
  float por=max(max(min(pdx,pdy),pyy-y),max(abs(bz)-.05,nave));
  por=min(por,max(max(pdx+.024*smoothstep(pyy,pyy-.3,y),pyy-.3-y),max(max(abs(bz)-.05,y-pyy),nave)));
  por+=9.*(top+1.-maj);
#endif
  // (v19) the citadel above the wall tops
  // (v25) ... and THE CUT CITY: in the cutaway (a lower level seen from above, the vaults sliced off) the same keeps stand on the cut blocks,
  // at .6 scale with lower drums, and rise out of the cut / sink back on the music (v9Rise). The same single call: on the top level it is
  // the citadel (sliced by the cut like everything else), below it the cut city (added after the cut, clipped just under it, none over the
  // wells and rotundas)
#ifdef PHONE
  // Resolve hall materials before visiting the skyline. A tie still goes to the city.
  float d0=min(min(wall,rib),min(pier,vr));
  d=min(d0,min(cor,min(ban,por)));
  float dd=d+1e-5;
  gMat=mix(mix(3.*step(vr,dd),2.,step(pier,dd)),1.+3.*step(arc,dd),step(rib,dd));
  gMat=mix(gMat,6.,step(cor,d0));
  gMat=mix(gMat,7.,step(ban,min(d0,cor)));
  gMat=mix(gMat,14.,step(por,min(min(d0,cor),ban)));
  }
  float sK=mix(1.,.6,cm);
#else
  float cm=(1.-top)*step(vCUT,1e3),sK=mix(1.,.6,cm);
#endif
  // (only evaluated where it can exist: the halls away from the cutaway skip the citadel altogether)
  vec2 tT=vec2(9.,8.);
#ifdef PHONE
  // Test the hall's distance against the parts of the citadel that extend below
  // the roof. Keep the full field for cuts, wide footprints and points near a tie.
  // The widest regular foundation reaches 1.80. The keep, dome and stepped
  // eaves use their own bounds. The parapet and corner turrets descend .72 and 1.35.
  // A lower hall can also win closer to the cut. Retain ties and all
  // samples above the clipping plane, including the normal and AO taps.
  bool needCity=cityInRange&&(top>.5||vCUT-.9-p.y<=max(d,0.)+.001);
  float gap=gYD-y-max(d,0.);
  if(gap>.32&&top>.5&&vCUT>1e3&&tw9<.75&&d<3.&&cheb>=1.5){
    float ty=lastType;
    float edge=cheb-1.81;
    if(ty<.5)edge=cheb-lastKP.y;
    else if(ty<1.5)edge=length(bl)-2.021;
    else if(ty>7.5&&ty<8.5)edge=min(edge,(cheb-1.481)*.8);
    bool clearBase=(gap>.73||cheb>d+2.23)&&(gap>1.36||ty>6.5||length(abs(bl)-1.84)>d+.35);
    needCity=!(clearBase&&d<edge-.001);
  }
  if(needCity){
#else
  if(top+cm>.5){
#endif
#ifdef PHONE
    tT=v9Top(bl/sK,bb,mix(y-gYD,(p.y-vCUT)/sK,cm),tw9/sK,max(mWell,mRot*cm),cm,vCUT>1e3?d:1e4);
#else
    tT=v9Top(bl/sK,bb,mix(y-gYD,(p.y-vCUT)/sK,cm),tw9/sK,max(mWell,mRot*cm),cm);
#endif
    tT.x=max(tT.x*sK,mix(-9.,vCUT-.9-p.y,cm));
#if HD>=1
    { vec2 tF2=v9Float(p,y-gYD,tw9);tF2.x+=9.*cm;tT=mix(tT,tF2,step(tF2.x,tT.x)); }
#endif
  }
  float dC=tT.x+9.*(1.-cm);
  tT.x+=9.*(1.-top);
#ifdef PHONE
  gMat=mix(gMat,tT.y,step(tT.x,d));
  d=min(d,tT.x);
#else
  float d0=min(min(wall,rib),min(pier,vr)),d=min(d0,min(cor,min(ban,min(por,tT.x))));
  // material id without branches: 0 wall, 1 transverse arch, 2 pier, 3 vault rib, 4 arcade arch, 5 tunnel arch,
  // 6 corona (added by the same arithmetic: nearest surface wins)
  float dd=d+1e-5;
  gMat=mix(mix(3.*step(vr,dd),2.,step(pier,dd)),1.+3.*step(arc,dd),step(rib,dd));
  gMat=mix(gMat,6.,step(cor,d0));
  gMat=mix(gMat,7.,step(ban,min(d0,cor)));
  gMat=mix(gMat,14.,step(por,min(min(d0,cor),ban)));
  gMat=mix(gMat,tT.y,step(tT.x,min(min(d0,cor),min(ban,por))));
#endif
  // (v13) zoomed far out a horizontal cut slices the building open (a cutaway seen from above)
  d=max(d,p.y-vCUT);
  gMat=mix(gMat,tT.y,step(dC,d));
  return min(d,dC)*.8;
}
// the frame quantities of a point, recomputed once at the hit (writing them inside de() would keep a dozen values
// alive across the march loop, which the D3D compiler pays for dearly)
void v9Frame(vec3 p){
  float lv=min(floor(p.y/vLY),0.);gY=p.y-lv*vLY;gLev=v9Mod(lv,8.);gTp=step(-.5,lv);
  vec2 cc=floor(p.xz*.125+.5);gUv=p.xz-cc*8.;vec2 a2=abs(gUv),bb=floor(p.xz*.125);gBl=p.xz-bb*8.-4.;
  gAc=min(a2.x,a2.y);gQ=max(a2.x,a2.y)-vW;
  gCt=v9Cross(cc,gLev);gBt=v9Block(bb,gLev);gOct=v9Oct(a2);
  gNave=mix(v9Sec(gAc,gY,vW,vYS,vRV),gAc-vW,gTp);
  gVp=fract(gQ)-.5;gBz=gQ-max(floor(gQ+.5),0.);gMaj=1.+.4*step(max(floor(gQ+.5),0.),.5);
  float ra=.5*vKA;gAA=length(vec2(abs(gVp)-.5+ra,max(gY-vYA,0.)))-ra;
}
float v9Lead(float e,float px,float lw){return smoothstep(lw+px,max(lw-px,0.),e);}
// polar glass (rose windows, medallions, oculi): a flower centre, a ring of pointed petals, a ring of roundels and
// a scalloped rim. The rings play the spectrum from band b0 (centre) to b1 (rim).
vec3 v9Rose(vec2 c,float R,float px,float N,float b0,float b1,float ang,float seed){
  float r=length(c)/max(R,1e-4),an=atan(c.y,c.x+1e-6)+ang;
  float sec=TAU/N,ai=floor(an/sec+.5),af=an-ai*sec;
  vec2 pc=vec2(cos(af),sin(af))*r;
  // centre flower, ring of petals, ring of roundels and scalloped rim, selected without branches
  float z0=step(r,.17),z2=step(.58,r),z1=1.-z0-z2;
  float pd=(length(vec2(pc.y/(sec*.16),(pc.x-.37)/.17))-1.)*.13;
  float o=step(.83,r),cl=length(pc-vec2(mix(.705,1.,o),0.)),cd=cl-mix(.095,.13,o);
  // (v20) the ground behind the tracery is a mosaic of small wedge tiles, never a flat field; petals are two-toned with a midrib; roundels ringed
  float rN=15.,ri2=floor(r*rN),sN=max(floor(ri2*5.3),6.),sx=an/TAU*sN,si=floor(sx),th=h21(vec2(ri2,mod(si,sN))+seed);
  float mL=smoothstep(.5,.16,px/(R/rN));
  vec3 mos=mix(C0*.75+C3*.25,mix(mix(mix(C0,C3*.9,step(.34,th)),C1*.85,step(.58,th)),C4*.85,step(.8,th)),mL);
  // (Dec 5) on each hat about a third of the mosaic tiles flash pale gold and every other petal swaps its two colours (a new set each half beat)
  float hT=floor(uTime*2.);
  mos=mix(mos,C2*1.15+.08,v9HK*step(.66,fract(th*11.3+hT*.29))*(.35+.65*mL));
  float pfl=mod(ai,2.)+v9HK*step(.5,fract(ai*.37+hT*.53));
  vec3 ptc=mix(C4,C1,step(mod(pfl,2.),.5)),ptc2=mix(C1,C3,step(mod(pfl,2.),.5));
  vec3 pet=mix(mix(ptc,ptc2,smoothstep(.0,-.05,pd)),C2,smoothstep(.012,.006,abs(pc.y))*step(pd,-.03));
  vec3 rnd=mix(mix(C1,C3,step(cl,.075)),C2,step(cl,.04));
  vec3 col=z0*mix(C2,C4,step(r,.08))+z1*mix(mos,pet,step(pd,0.))
          +z2*mix(mix(mos*.85,rnd,step(cd,0.)),mix(C1,C2,step(cd,0.)),o);
  col=mix(col,mix(C0,C1,.35+.3*step(.5,fract(seed*.37))),smoothstep(.05,.14,px/R));
  float mEr=min(fract(r*rN),1.-fract(r*rN))/rN,mEa=min(fract(sx),1.-fract(sx))*r*TAU/sN,mE=mix(1.,min(mEr,mEa)+.0035,mL);
  float bgd=z1*step(0.,pd)+z2*(1.-o)*step(0.,cd);
  float e=z0*min(abs(r-.08),.17-r)+z1*min(min(abs(pd),min(r-.17,.58-r)),(sec*.5-abs(af))*r)
         +z2*min(min(abs(cd),abs(cl-.075)+step(0.,cd)),min(r-mix(.58,.83,o),mix(.83,1.,o)-r));
  e=min(e,mix(1.,mE,bgd));
  float f=z0*.05+z1*(.12+.6*(r-.17))+z2*mix(.5+.9*(r-.58),.95,o),pid=mix(ai+N*o*z2,-1.,z0);
  float lvl=v9Band(mix(b0,b1,f));
#if HD>=1
  { float mN=N*(HD>=3?12.:6.),mPx=px/max(r*R*TAU/mN,1e-4),mL=smoothstep(.5,.15,mPx);
    float mA=abs(fract(an*mN/TAU)-.5)*2.;
    col*=mix(1.,.72+.56*smoothstep(.15,.6,mA),mL);
    col+=C2*.12*mL*smoothstep(.88,1.,mA)*step(.17,r); }
#endif
  return col*((.42+1.65*lvl*sqrt(max(lvl,0.)))*(.8+.4*h11(pid*.37+floor(r*6.)+seed)))*(1.-v9Lead(e*R,px,min(.006,R*.02))*smoothstep(.2,.06,px/max(R,1e-4)))*step(r,1.);
}
// stained glass: twin lancets of stacked medallions under an oculus, lattice glass around them and in the head.
// c = (along the wall, height). Medallion rows are a spectrum column: bass at the sill, treble at the head.
// rose > .5: the whole opening is one rose window of radius a centred on c = 0.
// (Dec 5) hat light: hats are a few tens of ms long, so the glints hold at full strength through the start of the decay
vec3 v9Glass(vec2 c,float a,float y0,float yb,float K,float px,float seed,float rose){
  float hh=a*sqrt(max(2.*K-1.,.2));
  float la=a*.5-.014;
  vec2 l=vec2(abs(c.x)-a*.5,c.y);
  float y0l=y0-hh*.22;
  float inL=v9Arch(l,la,y0l,yb,K);
  float Lm=la*2.35,k=floor((c.y-yb)/Lm),nR=max(floor((y0l-yb)/Lm),1.);
  vec2 mv=vec2(l.x,c.y-yb-(k+.5)*Lm);
  float mr=la*.8,dm=length(mv)-mr;
  vec2 pc=mv;float pR=mr,pN=8.,b0=k/nR,b1=(k+1.)/nR,pa=h11(k+seed)*6.28;
  float polar=smoothstep(px,-px,dm)*step(k,nR-.5)*smoothstep(px,-px,inL);
  if(rose>.5){pc=c;pR=a;pN=mix(vPET,K,step(1.5,rose));b0=0.;b1=1.;pa=uP5.y*(2.*step(1.,mod(seed,2.))-1.);polar=1.;}
  vec3 pol=v9Rose(pc,pR,px,pN,b0,b1,pa,seed);
  // diamond lattice: in the lights around the medallions, and finer in the spandrels of the head
  float sp=step(0.,inL),cs=la*mix(.62,.36,sp);
  vec2 g=vec2(l.x+c.y,c.y-l.x)/cs;
  vec2 gi=floor(g),gf=fract(g)-.5;
  float hs=h21(gi+seed+sp*7.);
  vec3 col=mix(mix(mix(mix(C3,C1,step(.3,hs)),C4,step(.55,hs)),C0,step(.63,hs)),C0*.37+C1*.25+C3*.3+C4*.08,smoothstep(.3,.8,px/cs));
  float e=min(.5-abs(gf.x),.5-abs(gf.y))*cs*.7071;
  e=mix(e,1.,smoothstep(.25,.6,px/cs));
  e=min(e,abs(inL));
  e=min(e,abs(dm)+step(.5,sp)+step(nR,k));
#if HD>=1
  // finer tesserae inside each diamond and a tiny lead between them, gated on the pixel footprint
  { float cf=cs/3.,fL=smoothstep(.85,.28,px/cf);
    vec2 g3=g*3.,gi3=floor(g3),gf3=fract(g3)-.5;
    float h3=h21(gi3+seed*5.);
    col=mix(col,mix(col*(.62+.8*h3),v9Grad(fract(h3*3.+seed*.2)),.28*step(.6,h3))+C2*.1*step(.84,h3),fL);
    float e3=min(.5-abs(gf3.x),.5-abs(gf3.y))*cf*.7071;
    e=mix(e,min(e,e3+.008),fL);
#if HD>=3
    { float cf2=cf/3.,fL2=smoothstep(.45,.15,px/cf2);vec2 g9=g3*3.,gf9=fract(g9)-.5;
      col*=mix(1.,.82+.36*h21(floor(g9)+seed*3.),fL2);
      e=mix(e,min(e,min(.5-abs(gf9.x),.5-abs(gf9.y))*cf2*.7071+.004),fL2); }
#endif
  }
#endif
  float br=(.55+.25*mix(hs,.5,smoothstep(.3,.8,px/cs))+.35*v9Band((k+.5)/nR))*mix(1.,.6,sp)*mix(.8+.4*h11(hs*26.7+seed*1.9),1.,smoothstep(.3,.8,px/cs));
  // (Nov 23) jewelled, not a sheet of colour: most quarries of the lattice glass are deep and dark, about one in three burns as a jewel,
  // and the leads are heavier, so a wall of glass has ink in it and the medallions stand out of it
  // (Dec 5) hats: a scatter of the dark quarries (about half, a fresh set on each beat) catches light for the hat's instant
  float hq=(1.-step(.62,hs))*step(.5,fract(hs*13.7+floor(uTime*2.)*.381));
  br*=mix(.36+.86*step(.62,hs)*(.75+.5*fract(hs*7.3))+hq*(1.6*v9HK+.8*v9OW),.6+.4*v9HK,smoothstep(.3,.8,px/cs));
  return mix(col*br*(1.-v9Lead(e,px,.011)),pol,polar);
}
// (Dec 8) the city's stone tones: slate, oxblood, deep teal, aubergine, soot
// (Dec 8b) the city's window glass from afar, one family per building: ruby, sapphire, emerald, violet, amber
vec3 v9Jw(float i){return mix(mix(mix(mix(vec3(1.,.1,.16),vec3(.15,.3,1.),step(.5,i)),vec3(.1,.85,.4),step(1.5,i)),vec3(.6,.2,1.),step(2.5,i)),vec3(1.,.6,.1),step(3.5,i));}
// (Dec 9) one stone per quarter: cool slate (old town), dark basalt (spire quarter), warm sandstone (dome quarter), deep teal (tower
// quarter); oxblood brick is the accent one building in six takes
vec3 v9StT(float i){return mix(mix(mix(mix(vec3(.2,.24,.32),vec3(.095,.095,.115),step(.5,i)),vec3(.31,.22,.14),step(1.5,i)),vec3(.065,.26,.26),step(2.5,i)),vec3(.36,.1,.09),step(3.5,i));}
// (Dec 9) each quarter's own two glass jewels: old town ruby and amber, spire quarter sapphire and ice blue, dome quarter emerald and
// jade, tower quarter violet and magenta (the live city's five families, orange, red, blue, green and violet, all kept)
vec3 v9QJ(float dk,float s){
  vec3 a=mix(mix(mix(vec3(1.,.1,.16),vec3(.15,.3,1.),step(.5,dk)),vec3(.1,.85,.4),step(1.5,dk)),vec3(.6,.2,1.),step(2.5,dk));
  vec3 b=mix(mix(mix(vec3(1.,.5,.1),vec3(.2,.68,1.),step(.5,dk)),vec3(.05,.8,.55),step(1.5,dk)),vec3(.95,.18,.7),step(2.5,dk));
  return mix(a,b,s);
}
// (v18) coursed ashlar: x = tone of this block (0..1), y = mortar joint; both fade to their average before they can shimmer
vec2 v9Ash(vec2 u,float px){
  float cw=.085,r=floor(u.y/cw),xo=u.x/.17+.5*mod(r,2.);
  vec2 f=vec2(fract(xo)-.5,fract(u.y/cw)-.5);
  float e=min((.5-abs(f.x))*.17,(.5-abs(f.y))*cw),lod=smoothstep(.02,.006,px);
#if HD>=1
  float fL=smoothstep(.006,.0018,px),nh=h21(floor(u*vec2(53.,91.))+vec2(floor(xo),r));
  return vec2(mix(.5,h21(vec2(floor(xo),r)),lod)+(nh-.5)*.3*fL,smoothstep(.006+px,.0015,e)*lod);
#else
  return vec2(mix(.5,h21(vec2(floor(xo),r)),lod),smoothstep(.006+px,.0015,e)*lod);
#endif
}
// (Dec 8) THE NIGHT OVER THE CITADEL. The owner: "what the hell is that up in the distance... It's just a weird color thing." The marbled
// poster sky, its diamond jewels, its four spectrum halos and the castle band under them (which read as a row of banners at the top of
// the far views) are gone. Now a deep night: near black overhead, the deep glass colour low down, a band of fire-glow on the horizon
// from the city's own fires (it breathes with the bass) and the moonlight round the great rose moon (the moon itself is drawn by the
// glass routine, v9Scene). Below the horizon the same haze, so the far city sinks into it: v9SkyG is also the citadel's fog colour.
// Over it (v9Sky, only where a ray leaves the world): stars that twinkle on the hats, down each street a colossal cathedral far off on
// the horizon whose rose window plays the spectrum ring by ring (the halos' old job), and ranges of far spires, the farther paler and
// plainer, the nearest darkest with a lit window in some towers.
vec3 gMD;
#if HD>=1
#define V9NS 3
#else
#define V9NS 2
#endif
vec3 v9SkyG(vec3 rd){
  float el=rd.y,mA=dot(rd,gMD);
  vec3 s=mix(C0*.07+C3*.02+vec3(.035,.03,.06),C0*.014+vec3(.012,.014,.036),smoothstep(-.02,.6,el));
  s+=(vec3(.5,.18,.06)+C1*.12)*.13*exp(-abs(el-.005)*10.)*(.75+.5*uB1.y);
  s+=(vec3(.45,.5,.7)+C2*.15)*(.04*exp(-max(acos(clamp(mA,-1.,1.))-.17,0.)*5.)+.014*smoothstep(.3,1.,mA));
  return s;
}
vec3 v9Sky(vec3 rd,float snF,vec3 sky){
  float az=atan(rd.x,rd.z+1e-6),el=rd.y,ev=asin(clamp(el,-1.,1.)),pa=max(gPx,.0011);
  // stars: points sized against the pixel, thinning into the horizon glow and the moonlight; a scatter of them twinkles on each hat
  { vec2 sg=vec2(az*38.,ev*38.),si=floor(sg);
    float sh=h21(vec2(mod(si.x,240.),si.y)),spx=pa*38.;
    float sd=length((fract(sg)-.5-.32*(vec2(fract(sh*7.),fract(sh*13.))-.5))*vec2(cos(ev),1.));
    float st=step(.88,sh)*smoothstep(spx*1.7,spx*.35,sd)*smoothstep(.04,.24,el)*(1.-.8*smoothstep(.6,.95,dot(rd,gMD)));
    float tw=.3+.7*fract(sh*7.3)+.5*uB2.w+1.8*v9HK*step(.55,fract(sh*13.1+floor(uTime*4.)*.37))+1.2*v9OW*step(.8,fract(sh*3.7));
    sky+=mix(vec3(.75,.8,1.),C2*.7+.3,step(.75,fract(sh*5.3)))*st*tw*.55; }
  // the far cathedrals: a west front between two towers with spires and a crossing dome behind it, a rose window playing the spectrum
  { float a4=mod(az+PI*.25,PI*.5)-PI*.25,ax=abs(a4);
    float fr=min(max(ax-.11,el-.075),max(ax-.075,el-.075-.06*(1.-ax/.075)));
    float tws=min(max(abs(ax-.095)-.022,el-.15),max(abs(ax-.095)-.022*(1.-clamp((el-.15)/.14,0.,1.)),max(.15-el,el-.29)));
    float cd=min(min(fr,tws),length(vec2(ax,(el-.11)*1.2))-.052);
    float cm=smoothstep(pa,-pa,cd)*smoothstep(-.05,-.004,el);
    vec3 cc=mix(vec3(.004,.004,.009),sky,.35);
    vec2 rc=vec2(a4,el-.06);float rl=length(rc),rr=rl/.032,ra=atan(rc.y,rc.x+1e-6)+uP5.y;
    float ri=floor(rr*4.),sgi=floor(ra*8./TAU),lvl=v9Band(ri*.25+.06);
    vec3 rcol=v9Grad(fract(ri*.27+sgi*.125+.1))*(.22+.85*lvl*sqrt(lvl)+.6*snF*mod(ri,2.)+.5*v9HK*step(.5,fract(sgi*.37+ri*.5+floor(uTime*4.)*.29)));
    float led=min((.5-abs(fract(rr*4.)-.5))*.008,(.5-abs(fract(ra*8./TAU)-.5))*TAU/8.*rl);
    rcol*=1.-.85*smoothstep(pa*1.3,pa*.2,led)*smoothstep(.12,.04,pa/.032);
    cc=mix(cc,rcol,smoothstep(pa,-pa,rl-.032));
    sky=mix(sky,cc,cm);
    // a soft glow round each rose, and a ring of light runs out of it on every kick
    sky+=rcol*.05*exp(-max(rl-.032,0.)*40.)*(1.-cm)+C4*exp(-v9Sq((rl/.032-1.25-gKW*3.)*3.))*exp(-gKW*2.2)*.35*(1.-cm)*step(-.004,el); }
  // the ranges of far spires (the farthest first): needle spires, one in four an onion dome, a low wall of roofs between
  for(int i=V90;i<V9NS;i++){
    float fi=float(V9NS-1-i),M=70.+fi*44.,x=az/TAU*M,id=floor(x+.5),fx=x-id,hs=h21(vec2(mod(id,M)+fi*3.1,fi+.7));
    float pr=TAU/M,ax=abs(fx)*pr;
    float ht=(.012+.06*hs*hs*hs+.016*fract(hs*5.))/(1.+.8*fi),wd=(.1+.14*fract(hs*9.))*pr,cH=ht*(.5+1.2*fract(hs*17.))+.008;
    float body=max(ax-wd,el-ht);
    float spi=max(ax-wd*(1.-clamp((el-ht)/cH,0.,1.)),max(ht-el,el-ht-cH));
    spi=mix(spi,(length(vec2(ax/wd,(el-ht)/(wd*1.5)))-1.)*wd,step(.75,fract(hs*23.)));
    // (Dec 9) between the spires a row of gabled roofs and walls (was a flat low wall), each house its own height, a few windows lit
    float rx=x*4.,rI=floor(rx),rfx=fract(rx)-.5,rh=h21(vec2(mod(rI,M*4.)+fi*5.3,fi+2.1)),rw=pr*.25;
    float wh0=(.004+.005*rh)/(1.+fi),wl=(el-wh0-(.5-abs(rfx))*rw*(.7+.5*fract(rh*7.)))*.8;
    float mk=smoothstep(pa,-pa,min(min(body,spi),wl))*smoothstep(-.05,-.004,el);
    float hwn=step(.6,fract(rh*13.))*smoothstep(pa*1.5,pa*.4,length(vec2(rfx*rw,el-wh0*.55)))*step(fi,1.5);
    vec3 lc=mix(vec3(.004,.004,.009)+C0*.01,sky*.6+C0*.012,clamp(fi*.42,0.,1.));
    float wn=step(fi,.5)*step(.45,fract(hs*29.))*smoothstep(pa*1.6,pa*.4,length(vec2(fx*pr,el-ht*.62)));
    lc+=mix(vec3(1.,.55,.2),v9Grad(fract(rh*3.3)),.6)*hwn*(.25+.3*fract(rh*5.)+1.2*v9HK*step(.6,fract(rh*7.+floor(uTime*4.)*.31)))*(1.-.5*fi);
    lc+=mix(vec3(1.,.55,.2),v9Grad(fract(hs*3.3)),.45)*wn*(.35+.5*fract(hs*11.)+1.4*v9HK*step(.6,fract(hs*7.+floor(uTime*4.)*.31))+.5*uB2.z);
    sky=mix(sky,lc,mk);
  }
  return sky;
}
#if HD>=2
// (v19) a cheap shading of what a reflection ray lands on: enough colour and light to read as the real building in the gilt
vec3 v9RC(vec3 p,vec3 n,float m,vec3 sunD,vec3 rr,float hit,float snF){
  if(hit<.5)return v9Sky(rr,snF,v9SkyG(rr));
  float kd=max(dot(n,sunD),0.)*.8+.25+.25*n.y,top=step(-1.5,p.y);
  vec3 a=gStn*.5,e=vec3(0.);
  if(all(bvec2(m>7.5,m<13.5))){
    if(m<8.5)a=gStn*.55;
    else if(m<9.5)a=v9Grad(fract(p.y*.17+dot(p.xz,vec2(.07,.11))));
    else if(m<10.5){a=C2*.85;e=C2*.2;}
    else if(m<11.5){a=v9Grad(fract(p.y*.31));e=a*.12;}
    else if(m<12.5){a=C2;e=C2*.4;}
    else a=gStn*.5;
  }else if(abs(m-7.)<.5){a=v9Grad(fract(p.y*.2));e=a*.1;}
  else if(m>14.5)a=v9Grad(fract(dot(p.xz,vec2(.13,.07))))*.7;
  return a*(kd*(C2*.5+C4*.35+.35)+(C0*.3+C1*.15)*.6*(.6+.4*n.y))*(1.+.2*top)+e;
}
#endif
void v9Scene(vec2 p){
  v9Bands();
  C0=uM1[0];C1=uM1[1];C2=uM1[2];C3=uM2[0];C4=uM2[1];gStn=mix(vec3(.5,.41,.37),C2,.22);   // (Nov 23) darker, less gilded stone: the colour lives in the glass, banners and fire
  // (v23) down in the great halls (by the camera's height, smooth through the shafts) the stone goes back to the v18 masonry and the
  // final chroma lift back toward v18, so the colour sits in the glass and the carving reads
  gHC=1.-smoothstep(-6.,-1.,uP1.y);gStn=mix(gStn,mix(vec3(.55,.5,.45),C2,.14),gHC);
  gBS=dot(uB1,vec4(1.))+dot(uB2,vec4(1.));gSw=0.;

  // (v25) unpack: vault radius and seconds since the last rise event (uP4.x), kick wave age and rise event count (uP5.x)
  gRV=mod(uP4.x,4.);gRA=floor(uP4.x*.25+1e-4)*.01;gRN=floor(uP5.x/16.+1e-4);gKW=uP5.x-16.*gRN;
  // (Dec 8) uP3.z = snare wave age + 16 x snare count (the count picks which quarters of the city flash their glass)
  gSnN=floor(uP3.z/16.+1e-4);gSnA=uP3.z-16.*gSnN;
  // (Dec 8) the great rose moon hangs low over the citadel, a little off one street's axis; it is the city's key light (moonlight)
  gMD=normalize(vec3(.3,.36,.88));
  // (v23) uM2[2][2] = shaft gain + 16 x (20 x banner unfurl + 21 x banner set)
  { float um=uM2[2][2],uk=floor(um/16.+1e-4);gASh=um-16.*uk;gUnf=mod(uk,21.)*.05;gTps=floor(uk/21.+1e-3); }
  float K=vRV/vW,Ly=vLY;
  gSA=vYS+vRV*acos(clamp((vRV-vW)/max(vRV,1e-4),-1.,1.));
  gApex=vYS+sqrt(max(vRV*vRV-v9Sq(vRV-vW),0.));
  gAt=vYA+sqrt(max(.5*vKA-.25,0.));
  gT0=gAt+.25;gT1=gT0+.85;gC0=gT1+.3;gCy0=vYS-.12-.4*sqrt(max(2.*K-1.,.01));
  gRR=min(1.85,(vYS-.3-gAt)*.5);gRc=vYS-.4-gRR;gGy0=vYS-.15-.42*sqrt(max(2.*K-1.,.01));gYD=vYS+1.45;
  float pw4=floor(uP4.w),grow=uP3.x,burst=uP3.y,zo=max(uP2.w,0.),zi=max(-uP2.w,0.),bk=.45*mod(pw4,64.)/60.,eK=mod(floor(pw4/64.),4.),eA=floor(pw4/256.)/31.;
  float e1=step(abs(eK-1.),.1)*eA,e2=step(abs(eK-2.),.1)*eA,e3=step(abs(eK-3.),.1)*eA;   // (v12) set pieces
  vec3 ro=uP1.xyz;
  float yaw=uP2.x,pit=uP2.y,fov=uP1.w;
  vec3 ww=vec3(cos(pit)*sin(yaw),sin(pit),cos(pit)*cos(yaw));
  vec3 uu=vec3(-cos(yaw),0.,sin(yaw)),vv=cross(uu,ww);
  uu=uu*cos(uP2.z)+vv*sin(uP2.z);vv=cross(uu,ww);
  vec2 lp=p+uLook*vec2(.5,.35);
  vec3 rd=normalize(lp.x*uu+lp.y*vv+fov*ww);
  vec3 rd0=rd,ro0=ro;
  gPx=1./max(uRes.y*fov,1e-3);
  float detail=clamp(uDetail,.5,16.);
  float flY=min(floor(ro.y/Ly),0.)*Ly;
  float tF=rd.y<-1e-4?(flY-ro.y)/rd.y:1e9,tF0=1e9;
  {
    // the polished floor of the camera's level is a mirror, except over the wells
    vec3 fp=ro+rd*min(tF,1e3);vec2 fu=fp.xz-floor(fp.xz*.125+.5)*8.,fb=fp.xz-floor(fp.xz*.125)*8.-4.;
    float lv0=v9Mod(floor(fp.y/Ly+.5),8.);
    if(step(v9Oct(abs(fu)),1.55)*step(v9Cross(floor(fp.xz*.125+.5),lv0),.5)
      +step(max(abs(fb.x),abs(fb.y)),.85)*v9Well(floor(fp.xz*.125))+step(vCUT-.01,flY)>.5)tF=1e9;
  }
  float t=.02+.1*h21(gl_FragCoord.xy),tTot=0.,bounce=0.,hit=0.,mode=0.,tk=0.,e=1e-4;
  vec3 hp=vec3(0.),fpos=vec3(0.),n=vec3(0.,1.,0.),nacc=vec3(0.);
  float ao1=1.,hT=0.;
#ifdef PHONE
  float mHp=0.;
#endif
#ifdef PHONE
  // (phone) a shorter march: the far nave is already deep in the haze, and at phone resolution a looser hit (below) lands sooner
  float tmax=(40.+8.*sqrt(detail))*(1.+1.2*zo),stepN=min(44.+30.*detail+50.*zo,250.);
#else
  float tmax=(55.+12.*sqrt(detail))*(1.+1.2*zo),stepN=100.+60.*detail+80.*zo;
#endif
  vec3 sunD=normalize(mix(vec3(.42,.72,.55),gMD+vec3(0.,.5,0.),1.-gHC));   // (Dec 8) the moon lights the city from a little above where it hangs, so roofs read
#if HD>=1
  // (v19) the detail range. One loop, one de() call site, so the extra rays cost almost nothing to compile: after the hit the same
  // loop runs a real shadow ray (mode 2), a ladder of occlusion taps (mode 3) and, at Cinema and up, a reflection ray with its own normal (modes 4, 5).
  float vEnd=38.,mHit=0.,sres=1.,t2=.02,ns=0.,acc=0.,hk=0.,rHit=0.,rt=.03,rMat=0.,nSh=float(32+HD*28),nAO=float(6+HD*3),nRf=float(HD>=2?HD*44:0),nV=float(HD>=5?90:(HD>=3?HD*12:8+HD*6)),nVm=float(HD>=4?12:(HD>=2?6:3)),vk=0.,vm=0.,vs=0.,vl=1.,vol=0.;
  vec3 shO=vec3(0.),shD=sunD,rO=vec3(0.),rR=vec3(0.,1.,0.),rPos=vec3(0.),rN=vec3(0.,1.,0.),rNa=vec3(0.);
#endif
#if HD>=1
  for(int i=V90;i<9000;i++){
#else
#ifdef PHONE
  for(int i=V90;i<260;i++){
#else
  for(int i=V90;i<1200;i++){
#endif
#endif
    // after the hit the same loop takes the four tetrahedral normal taps, one AO tap and the hit point itself (so the
    // material id is the hit's)
    vec3 tv=vec3(1.-2.*abs(mod(tk,2.)-step(1.5,tk)),2.*step(1.5,tk)-1.,2.*mod(tk,2.)-1.);
#if HD>=1
    if(float(i)>=stepN+1e5*step(.5,mode))break;
    vec3 qq0=mix(hp+mix(e*tv,n*.2*step(tk,4.5),step(3.5,tk)),ro+rd*t,step(mode,.5));
    if(mode>1.5){
      if(mode<2.5)qq0=shO+shD*t2;
      else if(mode<3.5)qq0=hp+n*(.05*pow(1.75,hk));
#if HD>=2
      else if(mode<4.5)qq0=rO+rR*rt;
      else if(mode<5.5)qq0=rPos+e*tv*step(tk,3.5);
#endif
      else qq0=ro0+rd0*vs+sunD*(.25+.55*vm*vm);
    }
    float d=de(qq0);
#else
    if(float(i)>=stepN+1e4*mode)break;
#ifdef PHONE
    // Below this footprint the hit threshold is < 4 even at detail .5. Both
    // the floor comparison and the forward step saturate by de = 4.
    float d=de(mix(ro+rd*t,hp+mix(e*tv,n*.2*step(tk,4.5),step(3.5,tk)),mode),mode<.5&&gPx*(tTot+t)<1.25);
#else
    float d=de(mix(ro+rd*t,hp+mix(e*tv,n*.2*step(tk,4.5),step(3.5,tk)),mode));
#endif
#endif
    if(mode<.5){
#ifdef PHONE
      float tt=tTot+t,thr=max(gPx*tt*2.2/sqrt(detail),2e-5);   // (phone) a hit within about two pixels (gPx follows the render size)
#else
      float tt=tTot+t,thr=max(gPx*tt*.8/sqrt(detail),2e-5);
#endif
      // the camera level's floor is a mirror: when it is the nearest surface, bounce instead of hitting it
      // (Dec 4) only when this step really reaches the floor along the ray: the old test (the height over the floor against the
      // distance bound) let a grazing ray leap past the pier bases and the banners' feet to the plane, which cut them off at the floor
      if(all(bvec3(bounce<.5,tF<1e8,tF-t<min(d,4.)+thr+1e-3)))t=tF;
      else if(d<min(thr+1e3*step(stepN-1.,float(i)),max(thr,.3))){
#ifdef PHONE
        // (phone) the hit's material is kept here, so the extra tap at the hit point itself is not needed
        hit=1.;mode=1.;hp=ro+rd*t;hT=tt;mHp=gMat;
        e=max(gPx*hT*.6,1e-4);continue;
      }
      else t+=min(d*1.2,4.);
#else
        hit=1.;mode=1.;hp=ro+rd*t;hT=tt;
        e=max(gPx*hT*.6,1e-4);continue;
      }
      else t+=min(d,4.);
#endif
      if(all(bvec2(t>=tF,bounce<.5))){bounce=1.;fpos=ro+rd*tF;tF0=tF;tTot=tF;ro=fpos;rd.y=-rd.y;t=max(gPx*tF*.7/sqrt(detail),2e-5)/max(rd.y,.015);tF=1e9;continue;}
#if HD>=1
      if(any(bvec2(tTot+t>tmax,t>(22.+30.*zo)*bounce+1e3*(1.-bounce)))){
        vEnd=mix(min(38.,tF0),min(tF0,mix(tmax,hT,hit)),.0)+.001;
        mode=6.;vk=0.;vm=0.;vl=1.;vs=h21(gl_FragCoord.xy*1.13)*vEnd/nV;continue;
      }
#else
#ifdef PHONE
      if(any(bvec2(tTot+t>tmax,t>(18.+26.*zo)*bounce+1e3*(1.-bounce))))break;
#else
      if(any(bvec2(tTot+t>tmax,t>(22.+30.*zo)*bounce+1e3*(1.-bounce))))break;
#endif
#endif
    }else{
#if HD>=1
      if(mode>1.5){
        if(mode<2.5){
          // the shadow ray: soft by the closest approach, hard when it lands
          sres=min(sres,10.*d/max(t2,.04));
          t2+=clamp(d,.035,2.8);ns+=1.;
          if(d<.0015){sres=0.;ns=nSh;}
          if(any(bvec2(ns>=nSh,t2>26.))){mode=3.;hk=0.;continue;}
          continue;
        }
        if(mode<3.5){
          float ha=.05*pow(1.75,hk);
          acc+=max(0.,(ha-d)/ha)*pow(.72,hk);
          hk+=1.;
          if(hk>=nAO){
#if HD>=2
            mode=4.;rO=hp+n*max(3.*e,.012);rR=reflect(rd,n);rt=.03;ns=0.;
#else
            mode=6.;vk=0.;vm=0.;vl=1.;vs=(h21(gl_FragCoord.xy*1.13)+.0)*vEnd/nV;
#endif
          }
          continue;
        }
#if HD>=2
        if(mode<4.5){
          float tr=max(gPx*(hT+rt)*.9,3e-4);
          if(d<tr){rHit=1.;rPos=rO+rR*rt;mode=5.;tk=0.;rNa=vec3(0.);continue;}
          rt+=min(d*.92,4.);ns+=1.;
          if(any(bvec2(ns>=nRf,rt>48.))){mode=6.;vk=0.;vm=0.;vl=1.;vs=(h21(gl_FragCoord.xy*1.13)+.0)*vEnd/nV;continue;}
          continue;
        }
        if(mode<5.5){
          rNa+=tv*d*step(tk,3.5);
          if(tk>3.5){rMat=gMat;rN=normalize(rNa+vec3(0.,1e-9,0.));mode=6.;vk=0.;vm=0.;vl=1.;vs=(h21(gl_FragCoord.xy*1.13)+.0)*vEnd/nV;continue;}
          tk+=1.;
          continue;
        }
#endif
        // volumetric light: samples along the view ray, each testing the way to the sun, so real shafts fall between the towers
        vl=min(vl,clamp(d/.18,0.,1.));
        vm+=1.;
        if(vm>=nVm){
          vol+=vl;vk+=1.;vm=0.;vl=1.;vs+=vEnd/nV;
          if(vk>=nV)break;
        }
        continue;
      }
#endif
      nacc+=tv*d*step(tk,3.5);n=normalize(nacc+vec3(0.,1e-9,0.));
      ao1=mix(ao1,clamp(d/.2,0.,1.),step(3.5,tk)*step(tk,4.5));
#if HD>=1
      if(tk>4.5){
        // the shadow ray goes to the sun on the open top level, to the nearest bay chandelier in the great halls
        mHit=gMat;
        vec2 hc0=floor(hp.xz*.125+.5),hu=hp.xz-hc0*8.;
        float flv=min(floor(hp.y/vLY),0.),topH=max(step(-.5,flv),step(7.5,gMat)*step(vCUT,1e3));   // (v25) the cut city is lit by the sun too
        vec3 tgt=mix(vec3(floor(hp.x)+.5,flv*vLY+gApex-1.2,hc0.y*8.),vec3(hc0.x*8.,flv*vLY+gApex-1.2,floor(hp.z)+.5),step(abs(hu.x),abs(hu.y)));
        shO=hp+n*max(4.*e,.012);
        shD=normalize(mix(tgt-shO,sunD,topH));
        vEnd=min(min(hT,tF0),38.)+.001;
        t2=.02;sres=1.;ns=0.;mode=2.;continue;
      }
#else
#ifdef PHONE
      if(tk>3.5){gMat=mHp;break;}
#else
      if(tk>4.5)break;
#endif
#endif
      tk+=1.;
    }
  }
#if HD>=1
  if(hit>.5)gMat=mHit;
  ao1=min(ao1,clamp(1.-.32*acc,0.,1.));
#endif
  v9Frame(hp);
  float y=gY,ac=gAc,q=gQ,s=ac-vW,bt=gBt,ct=gCt,vp=gVp;
  vec3 pos=hp;
  // seen in the mirror floor at a grazing angle a pixel covers far more surface: fade fine detail accordingly
  float pxw=hT*gPx*mix(1.,clamp(.2/max(abs(rd0.y),.01),1.,12.),bounce)*inversesqrt(max(abs(dot(n,rd)),.04));
  float relz=length(pos-ro0);
  // aerial perspective: palette haze, thicker low down, brighter looking up toward the lanterns and the vault
  float hzU=smoothstep(-.3,.9,rd0.y);
  // ... and a glow of light far down the nave ahead, where the arches dissolve
  float hg=v9Sq(v9Sq(v9Sq(max(dot(rd0,normalize(vec3(ww.x,1e-3,ww.z))),0.))))*(1.-.8*smoothstep(.8,.95,zo));
  vec3 haze=(C0*(mix(.13,.28,hzU)*clamp(.35/max(dot(C0,vec3(.2126,.7152,.0722)),.05),1.,2.2))+.006+mix(C4,C0,.3)*.3*hg*hg*(.35+.65*smoothstep(-.06,.01,rd0.y))*(1.+.8*uB1.x))*(1.+.6*burst)*(1.-.4*bk);
  haze*=(1.-.55*smoothstep(.6,.95,zo))*.74;   // (Nov 23) seen from above the city's air is a dark dusk, not an orange veil   // (Nov 23) x.74: the far nave sinks into a deeper dusk
  float ext=smoothstep(-1.5,.5,mix(ro0.y,hp.y,hit));
  float snF0=exp(-gSnA*1.65)*smoothstep(0.,.16,gSnA);
  // (Dec 8) the citadel's fog is the night's own smooth gradient (no stars or spires in the fog); a ray that leaves the world sees the sky
  vec3 skG=v9SkyG(rd);
  if(ext>.001)haze=mix(haze,skG,ext);
  vec3 col=haze;
  if(hit<.5&&ext>.001)col=mix(haze,v9Sky(rd,snF0,skG),ext);
  // highs, kick and snare brighten the open sky itself, never the fog
  if(hit<.5)col=col*(1.+ext*min(.35*snF0+.28*uP3.w+.24*uB2.z+.20*uB2.w+.30*uB1.z+.26*uB2.x,.65))+ext*(C1*uB1.w+C3*uB2.y)*.025;
  // a lower level's floor seen down a well, or (v13) the cut face of the zoomed-out cutaway: both shade as floor
  float sfl=hit*step(.5,n.y)*max(step(gMat,.5)*step(y,.015+gPx*hT),step(vCUT-.04-2.*gPx*hT,hp.y)*step(gMat,7.5));
  float hw=exp(-v9Sq((relz-.8-gSnA*7.5)*.62))*exp(-gSnA*.55)*smoothstep(0.,.12,gSnA);   // molten snare wave down the nave
  float pf=pxw;   // pixel footprint used by the moulding and star patterns
  float na=mix(abs(n.x),abs(n.z),step(abs(gUv.x),abs(gUv.y)));
  // windows, one arch test and one glass call for all: clerestory twin lancets, one towering window per bay in the
  // walls of glass, a great rose on the rose-window walls
  float mR=step(2.5,bt)*step(bt,3.5),mG=step(4.5,bt);
  vec2 rc=vec2(q-2.,y-gRc);
  float rose=mR*step(length(rc),gRR)*step(.2,s)*step(-.01,q);
  float isW=(1.-mR)*step(mix(.14,.2,mG),s)*step(mix(gC0-.1,.45,mG),y)*step(y,vYS);
  float ga=mix(mix(.344,.343,mG),gRR,rose),gy0=mix(gCy0,gGy0,mG),gyb=mix(gC0+.056,.577,mG);
  vec2 gc=mix(vec2(vp,y),rc,rose);
  float gsd=mix(floor(q)*1.7+(2.+6.*mG)*3.1+gLev*.7+step(0.,gUv.x-gUv.y)*.5,floor(gBl.x*.1)+floor(gBl.y*.1)*3.,rose);
  float wd=mix(v9Arch(gc,ga+.01,gy0,gyb-.01,K),length(rc)-gRR,rose);
  // glass only on the faces that look into the nave, never smeared along the splayed sides of an embrasure
  float gw=hit*(1.-sfl)*step(gMat,.5)*min(isW+rose,1.)*smoothstep(pxw,-pxw,wd)*smoothstep(.5,.3,na);
  // (v25) the cut face's rose skylight (one per block, seen from above) takes the same glass call: one call site keeps the D3D compile small
  float cutF=sfl*step(vCUT-.04-2.*gPx*hT,hp.y),gpx=pxw,gK=K;
  vec2 cbb=floor(hp.xz*.125),cbl=hp.xz-cbb*8.-4.;float chb=h21(mod(cbb,16.)+.71);
  if(cutF>.5){gc=cbl;ga=1.82;gsd=floor(chb*40.)+1.;gK=mix(vPET,8.,step(.6,fract(chb*5.3)));rose=2.;gpx=hT*gPx*inversesqrt(max(abs(rd0.y),.02));gw=step(length(cbl),1.84);}
  // (Dec 8) THE GREAT ROSE MOON: a ray that leaves the world toward it takes the same single glass call (a rose of twelve petals in the
  // cathedral's own glass, turning with the rose spin, its rings playing the spectrum, its quarries flashing on the hats)
  vec3 mu0=normalize(cross(gMD,vec3(0.,1.,0.))),mv0=cross(mu0,gMD);float mz=dot(rd,gMD);
  vec2 mc=vec2(dot(rd,mu0),dot(rd,mv0))/max(mz,.05);float mrl=length(mc),mOn=(1.-hit)*step(.5,mz)*step(.001,ext)*step(mrl,.26);
  if(mOn>.5){gc=mc;ga=.165;gsd=5.;gK=12.;rose=2.;gpx=gPx;gw=1.;}
  vec3 gE=vec3(0.);
  if(gw>.001)gE=v9Glass(gc,ga,gy0,gyb,gK,gpx,gsd,rose);
  if(mOn>.5){
    float mR=mrl/.165,mpx=gPx/.165,mIn=smoothstep(1.+mpx,1.-mpx,mR);
    vec3 mlc=vec3(.95,.9,.78)*.8+C2*.25;
    vec3 mg=gE*(.3+.22*v9Rel(uB1.x)+.35*v9OZ+.45*snF0)+mlc*.05;
    // a pale gold rim of moonlight round the tracery, a second fine ring outside it, and a ring of light out of the moon on every kick
    float rim=smoothstep(.045+mpx,.02,abs(mR-1.03)),rim2=smoothstep(.012+mpx,0.,abs(mR-1.12))*smoothstep(.15,.05,mpx);
    col=mix(col,mg,mIn*ext);
    col+=(mlc*(rim*.75+rim2*.3)+C4*exp(-v9Sq((mR-1.25-gKW*1.6)*5.))*exp(-gKW*2.)*.5*(1.-mIn))*ext;
  }
  if(hit*(1.-sfl)>.5){
    float ao=.25+.75*ao1;
    // (v23) how much of the v20 paint (pier lozenges, wall diaper) the great halls keep: a third, so the stone, the carving and the gilt read
    float nH=mix(.2,1.,gTp);
    // (v25) the cut city's keeps are lit and shaded as the open citadel's (tpS), never as the halls'
    float ckS=(1.-gTp)*step(vCUT,1e3)*step(7.5,gMat)*step(gMat,16.5),tpS=max(gTp,ckS);
    vec3 lc=ro0+ww*.3-pos;float lcd=length(lc);
    float d2=max(dot(n,lc/max(lcd,1e-5)),0.)/(1.+lcd*lcd*.5);
    vec3 rf=reflect(rd,n);
    float fres=v9Sq(v9Sq(1.-max(dot(n,-rd),0.)));
    vec3 amb=(C0*1.7+C1*.8+C3*.5)*(.15+.08*uP5.z)*(1.35-.5*tpS)*.46+.006;   // (Nov 23) x.62: stone is dark where no light reaches it
    // (Dec 8) over the city it is night: a dim cool sky fill instead of the palette's glow, the moon as the key light (below), little of the
    // glass light and the bays' window light (they belong to the halls); the colour of the city lives in its windows, lamps and fires
    amb=mix(amb,(vec3(.2,.24,.4)+C0*.1)*.5+.015,tpS);
    // the glass light: surfaces facing up and inward catch the coloured glow of the windows
    vec3 sky=(C0*.8+C4*.4)*(.42+.2*uB1.w)*.5*(1.-.65*tpS);
    // little window light reaches back into the aisles: the arcade reads in front of a darker depth
    float deep=exp(-max(s,0.)*.9*step(y,gAt+.3));
    // the camera carries a soft lantern tinted like the gilt and the light, never white
    vec3 light=(amb*ao+sky*ao*(.5+.5*n.y))*deep+(C2*.6+C4*.4+.15)*d2*.6;
    // (v18) the window light: every bay's glass throws its own colour onto the stone and plays that bay's band
    float kf=.8+gKW*11.5,kSw=smoothstep(0.,.12,gKW),nK=exp(-v9Sq((relz-kf)*.26))*exp(-gKW*1.15)*2.35*kSw,nearK=nK+exp(-relz*.3)*uP3.w*.4;
    float snF=exp(-gSnA*1.65)*smoothstep(0.,.16,gSnA);   // velvety snare envelope (no single-frame flash)
    float bayW=floor(mix(pos.z,pos.x,step(abs(gUv.y),abs(gUv.x)))+.5);
    vec2 bA=v9BO(mod(bayW,8.));
    vec3 wc=v9Grad(fract(bayW/12.+gLev*.21));
    float kFill=smoothstep(kf+2.,kf-1.,relz)*exp(-gKW*2.0)*kSw*(.25+.75*mod(bayW,2.));
    vec3 wsh=wc*(.36+.78*v9Rel(bA.x)+.45*bA.y)*(.35+.65*smoothstep(1.,vYS,y))*ao*deep*.27;
    float keyS=1.;
#if HD>=1
    keyS=mix(.08,1.35,clamp(sres,0.,1.));
#endif
    float kD=max(dot(n,sunD),0.);
    light+=wsh*(1.-.75*tpS)+mix(C2*.5+C4*.25+.12,vec3(.5,.56,.8)+C2*.08,tpS)*mix(v9Sq(kD),kD,tpS)*ao*deep*.75*keyS*(1.+1.4*tpS);   // (Nov 23) a dusk sun over the city (x.55)
    // headroom: kick and snare light is strong on dim stone and gentle on stone the mix has already lit, so masonry survives
    float kl=dot(wsh,vec3(.33)),kg=1./(1.+40.*kl*kl);
    light+=(C4*.24+C1*.13+C0*.22)*tpS*ao*(.62+.25*n.y)*.14;   // (Nov 22/23) the open city's colour wash: .75 -> .62 -> x.55, a dusk
    light+=(C4*hw*.75+wc*snF*1.05*(1.-.6*tpS))*1.25*kg*ao;
    // (Nov 22) FIRE-LIGHT. A torch burns on every pier of the great halls a little under the arcade capitals, and braziers burn on the
    // citadel's parapets: each throws a warm pool on the stone round it that flickers on its own; the bass feeds the flames.
    vec3 fireC=mix(vec3(1.,.44,.12),C2,.22);
    float fH=h21(floor(pos.xz+.5)+gLev*1.7),fFl=.72+.28*sin(uTime*(7.+3.*fH)+fH*40.)*sin(uTime*(4.3+2.*fH)+fH*17.);
    vec3 fdv=vec3(gBl-clamp(floor(gBl+.5),-2.,2.),(y-vYA+.8)*.7);
    float fPool=exp(-dot(fdv,fdv)*1.2)*(1.-tpS)+exp(-v9Sq(y-gYD)*.35)*.55*tpS*step(.5,mod(floor(pos.x*.5)+floor(pos.z*.5),2.));
    light+=fireC*fPool*fFl*(.55+.8*v9Rel(uB1.y)+.5*uO1.y+.5*gRest)*ao+(C2*.3+C4*.15+.05)*gRest*.5*ao;
    // (Dec 9) the bass breathes fire light across the city's stone: a warm light from the streets and wall walks that swells with the bass,
    // strongest low on the buildings and under eaves, drifting over the city in slow waves
    { float yB0=mix(y-gYD,(pos.y-vCUT)/.6,ckS);
      light+=fireC*tpS*ao*(.015+.16*v9Rel(uB1.y)*uB1.y)*exp(-max(yB0,0.)*.32)*(.5+.5*sin(dot(pos.xz,vec2(.19,.13))-uTime*.7))*(.7+.6*max(-n.y,0.)); }
    float hK=1.-tpS;
    float nKs=exp(-v9Sq((relz-kf)*.55))*exp(-gKW*1.15)*1.75*kSw;
    vec3 kL=mix(C4,wc,.6)*(nKs*(1.5+.35*hK)+kFill*(2.0-1.4*hK)*.08+uP3.w*(.45-.32*hK)*.1*(.25+.75*mod(bayW,2.)))*.72*kg*ao;
    // soft limit on the light (albedo still multiplies it, so masonry stays visible at the top of a kick)
    light/=1.+1.2*dot(light,vec3(.33));
    // (v23) in the great halls the palette light on the masonry keeps a little over half its chroma (luminance kept), so the stone reads as
    // warm stone and the colour stays in the glass, the banners and the music's own light (kick light is added after this, in full colour)
    light=mix(vec3(dot(light,vec3(.333))),light,mix(.5,.72,tpS));   // (Nov 23) the open city's stone light also keeps only part of its chroma
    // (Dec 8) the city's night exposure: with the pale brick gone from its walls the moonlit stone must carry the forms on its own
    light*=1.+1.6*tpS;
    vec3 gold=C2*.9+.08;
    vec3 gspec=((C4*.5+C2*.5)*v9Sq(max(rf.y,0.))*.8+C2*d2*.8)*(1.-.45*tpS);
    // every material only sets parameters here; the lamps and gilt mouldings are drawn once below
    vec3 alb=vec3(.05),emi=vec3(0.),lcol=C4;float met=0.;
    float lu=0.,lv=1.,lsp=.1,lr=0.,lon=0.,wall=step(gMat,.5);
    float ra=.5*vKA;
    // a tunnel arch is shaded as a transverse arch with the tunnel's own section
    float sYS=vYS,sRV=vRV,sW=vW,sSA=gSA;
    // arc length round the arch (one atan for both the transverse arches and the arcade)
    float isAr=step(3.5,gMat),gat=atan(mix(y-sYS,max(y-vYA,0.),isAr),mix(ac+sRV-sW,abs(vp)-.5+ra,isAr)+1e-6);
    float gS=mix(mix(y,sYS+sRV*gat,step(sYS,y)),ra*gat,isAr);
    // kick: a ring of light chases away from the camera through the arches
    // (v11) the band of this bay (bass to air along the nave), shared by the glass and the transverse arches
    gMat=mix(gMat,15.,step(gMat,.5)*step(.6,n.y)*step(gYD-.4,y));
    if(gMat>7.5){
      // (v19) the citadel: glazed tile, gilt and masonry. Only drums and roofs branch; the rest is branchless (compile time)
      // (v25) the cut city is shaded in the keep's own (.6 scale) space, as de() builds it; lamp sizes go back to world units at the end
      float sKs=mix(1.,.6,ckS);pf/=sKs;
      vec2 blS=gBl/sKs,kbb=floor(pos.xz*.125);
      float yt=mix(y-gYD,(pos.y-vCUT)/sKs,ckS);
      vec2 aa=abs(blS),tc=aa-1.84;
      float hb=h21(mod(kbb,16.)+.37);vec4 kp=v9KP(hb,kbb,ckS);
      float st=kp.x,R0=kp.y,Hs=kp.z,rk=v9TK(blS,aa,st);
      float an=atan(blS.y,blS.x+1e-6),y3=3.*Hs+.05,hr=kp.w,rT=length(tc),isB=step(rT,.5);
      // the keep's own height (it rides up with the rise; parapet, bartizans, bridges, roof walk and the sky fleet do not)
      { float rz=v9Rise(kbb,ckS,hb);
        yt-=mix(rz*(Hs+1.5),(rz-1.)*(3.*Hs+hr+2.4),ckS)*(1.-isB)*step(8.5,gMat)*step(.5,abs(gMat-13.))*step(.5,abs(gMat-15.))*step(gMat,16.5); }
      // each quarter keeps to its own region of the palette (the old town keeps the whole rainbow)
      { float dk=v9Dk(kbb),dh=h21(floor(mod(kbb,16.)*.25)+vSEED*.53+.21);gDS=mix(1.,.24,step(.5,dk));gDH=mix(0.,.76*dh,step(.5,dk));
        // and its own colour: the spire quarter the deep glass, the dome quarter the gold, the tower quarter the third glass
        gDC=mix(mix(C0*1.15+.02,C2,step(1.5,dk)),C3,step(2.5,dk));gDM=.5*step(.5,dk); }
#if HD>=1
      if(gMat>16.5){
        vec2 cl=floor((pos.xz-4.)/16.),lo=pos.xz-cl*16.-12.;
        hb=h21(mod(cl,8.)+.71);yt-=13.+13.*fract(hb*17.3)+1.2*vSMB;rk=length(lo);an=atan(lo.y,lo.x+1e-6);y3=3.5;hr=3.;isB=0.;st=0.;gMat=mix(11.,9.,step(gMat,17.5));
      }
#endif
      float uR=mix(rk,.4,isB),an2=mix(an,atan(tc.y,tc.x+1e-6)*2.+hb*6.,isB),uu=mix(gBl.x,gBl.y,step(aa.y,aa.x));
      // (Dec 9) the box-built kinds (court, church, gatehouse, guild hall, houses, bell tower) take their windows along each flat face; the twin
      // towers round each tower's own axis
      float tyS=v9TH(kbb,ckS).x,isFl=(1.-isB)*(step(abs(tyS-2.),.1)+step(abs(tyS-3.),.1)+step(6.5,tyS)*step(tyS,9.5)+step(10.5,tyS));
      uR=mix(uR,1.,isFl);an2=mix(an2,mix(blS.x,blS.y,step(abs(n.z),abs(n.x))),isFl);
      if(abs(tyS-10.)<.1&&isB<.5){vec2 qT=mix(blS,blS.yx,step(.5,fract(hb*3.3))),cA=qT-vec2(-.82,.38),cB=qT-vec2(.92,-.42),cT=mix(cA,cB,step(length(cB)-.48,length(cA)-.6));uR=length(cT);an2=atan(cT.y,cT.x+1e-6);}
      float isDr=step(8.5,gMat)*step(gMat,9.5);
      vec2 ash=v9Ash(mix(vec2(uu,yt),vec2(an2*uR,yt),isDr),pf);
      // (Dec 8) THE CITY AT NIGHT. The owner: "I don't like the yellow buildings all the time... the colors on the buildings just don't look
      // great." Every building is now dark stone in its quarter's own tone and the colour lives in what is lit. The old town is soot and
      // oxblood, the spire quarter slate, the dome quarter aubergine, the tower quarter deep teal; one building in three takes a neighbouring
      // tone. The kinds differ too: rotundas are pale marble, long halls oxblood brick, ramp towers soot, hanging gardens warm sandstone.
      float dkC=v9Dk(kbb),bh3=fract(hb*5.17);
      float tI=mix(dkC,4.,step(.84,bh3));
      vec3 sT=v9StT(tI);
      sT=mix(sT,vec3(.44,.45,.49),step(abs(tyS-1.),.1));

      sT=mix(sT,vec3(.1,.095,.09),step(abs(tyS-5.),.1));
      sT=mix(sT,vec3(.29,.24,.18),step(abs(tyS-6.),.1));
      // each quarter's glass keeps to two of the palette's jewels (the old town to all four, by building)
      float jq=fract(hb*3.71);
      vec3 gJA=mix(v9QJ(dkC,0.),C1,.15),gJB=mix(v9QJ(dkC,1.),C3,.15);
      gJA=mix(gJA,gJB,step(.8,jq));
      // the music's light over the city: each snare flashes the glass of one quarter in four (a new set on every snare); a wave of hat light
      // runs across the city and the windows inside it twinkle on every hat; the kick sends a ring of light out over the roofs
      vec2 qd=floor(mod(kbb,16.)*.25);
      float snQ=snF*(.25+1.75*step(mod(qd.x+qd.y*3.+gSnN,4.),.5));
      // (Dec 9) the kick lights the quarters in turn (one in four on each beat of the bar); the snare rocks banners and bells to one side
      // and, on the next snare, to the other
      float kQ=uP3.w*step(mod(qd.x*3.+qd.y+floor(uBarPh*4.),4.),.5),snSw=(mod(gSnN,2.)*2.-1.)*(2.*smoothstep(0.,.4,gSnA)-1.);
      float hWv=v9HK*(.35+1.3*smoothstep(.3,.05,abs(fract(dot(pos.xz,vec2(.034,.021))-uTime*.42)-.5)));
      float rKk=exp(-v9Sq((length(pos.xz-ro0.xz)-1.5-gKW*24.)*.3))*exp(-gKW*1.3)*kSw;
      vec3 stn=sT*(.78+.44*ash.x)*(1.-.38*ash.y);
      alb=stn;
      if(isDr>.5){
        // (Dec 8) the drums keep their registers, but in stone: chevrons and twists are carved (a dark cut, a lit chamfer), the blind arcades
        // are windows (a third burning with fire-light, a third stained glass in the quarter's jewels, the rest dark), lozenges and
        // quatrefoils are glass inlays. String courses are pale mouldings with a shadow line, drawn near by only. Far away each register
        // fades to the building's average (dark stone and the soft glow of its windows), so nothing turns to stripes or speckle.
        float Hr=.68,ry=yt/Hr,ri=floor(ry),rf=ry-ri,rq=mod(ri+floor(hb*6.),6.);
        float q0=step(rq,.5),q1=step(.5,rq)*step(rq,1.5),q2=step(1.5,rq)*step(rq,2.5),q3=step(2.5,rq)*step(rq,3.5),q4=step(3.5,rq)*step(rq,4.5),q5=step(4.5,rq);
        float cw=q0*.46+q1*.3+q2*.5+q3*.62+q4*.54+q5*.4;
        float Nc=max(floor(uR*TAU/max(cw,1e-3)),3.);cw=max(uR*TAU/Nc,1e-3);
        float ax=an2*Nc/TAU,ci=floor(ax),cx=(ax-ci-.5)*cw,cy=(rf-.5)*Hr,er;
        vec2 ca=abs(vec2(cx,cy));
        er=(q0+q4)*v9Arch(vec2(cx,cy),mix(.06,cw*.33,q0),mix(.12,.08,q0),mix(-.22,-.24,q0),mix(1.4,1.3,q0))
          +q1*(ca.x/(cw*.46)+ca.y/(Hr*.4)-1.)*min(cw,Hr)*.3+q2*(abs(fract(rf*3.+abs(cx/cw)*2.)-.5)-.24)*Hr*.3
          +q3*(min(length(ca-vec2(cw*.17,0.)),length(ca-vec2(0.,cw*.17)))-cw*.155)+q5*(abs(fract((ax+rf*2.)*2.)-.5)-.22)*cw*.2;
        float tiny=smoothstep(.14,.38,pf/cw),tiny2=smoothstep(.045,.13,pf/Hr);
        // (Dec 9b) past a few pixels every register is a row of plain windows (was its average, a band of flat colour), and only when a
        // window itself is under about two pixels does it become its average
        float wbx=smoothstep(.27+pf/cw,.27-pf/cw,abs(cx/cw))*smoothstep(.3+pf/Hr,.3-pf/Hr,abs(cy/Hr));
        wbx=mix(wbx,.32,smoothstep(.35,.75,pf/cw));
        float ins=mix(smoothstep(pf,-pf,er),wbx,tiny);
        float line=smoothstep(.012+pf,.003,abs(er))*(1.-tiny),cv=(q2+q5)*(1.-tiny);
        alb*=1.-.5*cv*ins;
        alb=mix(alb,sT*1.7+.035,line*cv*.8);
        // each register is one kind of window, so a tower reads as floors of light: fire-lit, stained glass or dark (four windows in five lit)
        float wh=fract(ci*.73+ri*.37+hb*7.),rK=fract(ri*.37+hb*7.13),jh=fract(ri*.29+hb*3.3),lt=step(.2,wh);
        // (Dec 9) fire is the accent, not the wash: one window register in five burns, the glass carries the quarter's colour
        float op=mix(q0+q4,1.,tiny)*ins,fW=op*step(rK,.2)*lt,gW=op*step(.2,rK)*step(rK,.78)*lt+(q1+q3)*ins*(1.-tiny),dW=op*(1.-lt*step(rK,.78));
        vec3 jc=mix(gJA,gJB,step(.5,jh)),jg=jc*jc*.9+jc*.1;
        // the bass meter: the bass lights the windows floor by floor up the tower
        float bF=clamp(v9Rel(uB1.y)*.42+.25*uO1.y,0.,1.)*(3.*Hs/Hr+1.),bMet=smoothstep(.6,-.6,ri+.5-bF);
        float kr=exp(-v9Sq((yt/max(3.*Hs,1.)-gKW*1.4)*4.5))*exp(-gKW*2.3)*kSw;
        float tw=step(.45,fract(wh*13.7+floor(uTime*4.)*.37));
        vec2 wb=v9BO(mod(floor(ci*.5)+ri*3.+hb*8.,8.));
        // stained glass: small diamond quarries in the quarter's two jewels, each its own depth and one in six burning, leaded, with a
        // mullion and transom in the arch windows and a lead line round every inlay; lit by its band and the music. Smaller than a few
        // pixels a quarry is its average
        vec2 qg=vec2(cx+cy,cy-cx)/.07;float qh=h21(floor(qg)+ci*7.+ri*3.),qF=smoothstep(.3,.1,pf/.07)*(1.-tiny);
        vec3 qc=mix(gJA,gJB,step(.5,qh));qc=qc*qc*.9+qc*.1;
        vec3 jq2=mix(jg*.75,qc*(.35+.6*fract(qh*7.3)+.8*step(.84,fract(qh*3.1))),qF);
        float gld=max(smoothstep(.009+pf,.002,min(abs(cx),abs(cy-.035)))*(q0+q4),smoothstep(.014+pf,.004,abs(er)))*(1.-tiny);
        gld=max(gld,smoothstep(.0045+pf,.0008,min(.5-abs(fract(qg.x)-.5),.5-abs(fract(qg.y)-.5))*.07)*qF*.85);
        vec3 gE2=jq2*(.12+.42*v9Rel(wb.x)+.5*wb.y+1.1*snQ+.45*bMet+1.2*kr+.55*hw+1.4*hWv*tw+.3*gRest+1.6*kQ)*(1.-.9*gld)*mix(1.,.5+.75*smoothstep(cw*.34,0.,length(vec2(cx,cy))),(q1+q3)*(1.-tiny))*(1.+1.4*tiny);
        // fire-lit windows, a figure standing against the light in some
        float fk=.62+.38*sin(uTime*(5.+3.*fract(ci*.31))+ci*2.7)*sin(uTime*(3.1+fract(ri*.7))+ri*1.9);
        float fx=cx-.018*sin(uTime*.9+ci*3.3+hb*9.),fgS=step(.62,fract(ci*.53+ri*.29+hb*3.));
        float fig=fgS*max(smoothstep(.034+pf,.026,length(vec2(fx,cy+.015))),smoothstep(pf,-pf,max(abs(fx)-.05,cy+.05)))*(1.-tiny);
        vec3 wfc=mix(vec3(1.,.5,.16),C2,.3)*(.5+.25*q4);
        vec3 fE=wfc*fk*(.4+1.1*v9Rel(uB1.z)+.8*uO1.z+.8*kr+.9*bMet+1.1*hWv*tw+.5*snQ+1.2*kQ+.6*uB2.z)*(1.-.92*fig);
        // dark windows: the bass meter lights them as it climbs; the hats twinkle a few
        vec3 dE=wfc*(.75*bMet+.9*hWv*tw*step(.5,fract(wh*5.3)));
        alb=mix(alb,vec3(.012),min(fW+gW+dW,1.));
        emi+=fE*fW+gE2*gW+dE*dW;
        // the string courses: a pale moulding and the shadow line under it
        float mo=smoothstep(.06+pf/Hr,.025,min(rf,1.-rf))*(1.-tiny2),msh=smoothstep(.06+pf/Hr,0.,abs(rf-.9))*(1.-tiny2)*(1.-mo);
        alb=mix(alb,sT*1.75+.04,mo);alb*=1.-.5*msh;
        // far away: the building's average (dark stone, the soft glow of its windows, the bass meter climbing it, the snare's quarter)
        // (Nov 22) BANNERS GOING ROUND. On one register in four a ring of heraldic banners hangs from the string course and circles the
        // tower (each tower its own speed and way round); they ripple down their length, the bass swings them, the mids light their cloth.
        { float bnR=step(abs(mod(ri+floor(hb*4.),4.)-1.),.1)*(1.-tiny2)*(1.-isFl);
          float bdir=step(.5,fract(hb*13.))*2.-1.,ab=an2+bdir*uTime*(.1+.08*fract(hb*7.))+.06*sin(uTime*.8+hb*5.)*(1.+vSMB)+.14*snSw;
          float nb=max(floor(uR*TAU/.5),4.),bi=floor(ab*nb/TAU),bx=(fract(ab*nb/TAU)-.5)*uR*TAU/nb,by=rf;
          float bx2=bx+.03*sin(by*6.-uTime*(2.6+2.*uB1.w)+bi)*(1.-by)*(1.+1.1*vSMB+1.8*uB1.w+2.5*snF);
          float bsd=max(abs(bx2)-.1,(.07+.15*(1.-abs(bx2)/.1)-by)*.5),cloth=bnR*smoothstep(pf,-pf,bsd)*step(by,.95);
          vec3 bfc=v9GradD(fract(bi*.27+hb*2.3));
          float chg=max(smoothstep(.014+pf,.006,abs(bx2)),smoothstep(.02+pf,.01,abs(by-.62)-.0))*smoothstep(.3,.1,pf/.1);
          alb=mix(alb,mix(bfc*bfc*.75+.02,C2*.9+.05,chg),cloth);met=mix(met,.6*chg,cloth);
          emi=mix(emi,bfc*(.03+.3*v9Rel(uB1.w)+.45*uO1.w)*(1.-chg)+C2*chg*(.1+.8*v9HK),cloth);
          emi+=C2*bnR*smoothstep(.012+pf,.004,abs(by-.955))*(.15+.6*uB2.y); }
        // (Dec 8) a row of lamps on every second string course: the quarter's jewels, a chase running round on the highs, the hats catching a few
        lu=an2*uR;lsp=.17;lv=min(rf,1.-rf)*Hr-.0;lr=.018*(1.-tiny2)*step(.5,mod(floor(ry+.5)+floor(hb*2.),2.));lcol=mix(C2+.15,jc,.5);
        lon=.12+1.2*uB2.w+1.6*v9OW+1.*hw+2.4*v9HK*step(.5,fract(floor(lu/lsp)*.37+floor(uTime*4.)*.29))+2.2*smoothstep(.72,1.,fract(lu/(lsp*7.)-uTime*1.3+hb))*(.25+uB2.z+v9OZ);
        // (Nov 23) THE QUARTERS DIFFER. Spire quarter: the arcade openings that are not lit windows are belfries, a gilt bell in each that
        // swings out on every kick and settles. Tower quarter: one register in six is a ring of clock faces whose minute hand sweeps once a
        // bar and hour hand once a phrase. Dome quarter: swags of lanterns hang round the drums, lit by the highs.
        { float dkK=v9Dk(kbb),isSp=step(abs(dkK-1.),.1),isTw=step(2.5,dkK),isDm=step(abs(dkK-2.),.1);
          float bel=(q0+q4)*ins*(1.-tiny)*isSp*(1.-lt*step(rK,.75));
          float sw=.55*exp(-gKW*1.4)*sin(gKW*7.+ci)*(.4+.6*v9Rel(uB1.y))+.4*snSw;
          vec2 bq=vec2(cx,cy-.09);bq=vec2(bq.x*cos(sw)-bq.y*sin(sw),bq.x*sin(sw)+bq.y*cos(sw));
          float bdn=clamp(-bq.y/.15,0.,1.),bsd=max(abs(bq.x)-(.028+.045*bdn*bdn),max(bq.y-.0,-bq.y-.15));
          bsd=min(bsd,length(bq+vec2(0.,.165))-.016);
          float bell=bel*smoothstep(pf,-pf,bsd);
          alb=mix(alb,C2*.9+.06,bell);met=max(met,bell*.9);emi=mix(emi,C2*(.08+1.6*exp(-gKW*2.)*uP3.w+.5*v9HK),bell);
          float isClk=isTw*step(abs(mod(ri+floor(hb*6.),6.)-3.),.1)*(1.-tiny2);
          float nC=max(floor(uR*TAU/.75),2.),ca=(fract(an2*nC/TAU)-.5)*uR*TAU/nC;vec2 cq=vec2(ca,(rf-.5)*Hr);
          float cr=length(cq),cang=atan(cq.x,cq.y+1e-6),clR=.27;
          float dial=step(cr,clR),ring=smoothstep(.014+pf,.004,abs(cr-clR+.01));
          float tick=step(cr,clR-.02)*step(clR-.07,cr)*smoothstep(.12,.05,abs(fract(cang*12./TAU+.5)-.5)*12.);
          float mA=uBarPh*TAU,hA=uPhrase*TAU;
          vec2 mh=vec2(sin(mA),cos(mA)),hh2=vec2(sin(hA),cos(hA));
          float hand=max(smoothstep(.012+pf,.004,abs(cq.x*mh.y-cq.y*mh.x))*step(0.,dot(cq,mh))*step(cr,clR-.05),
                         smoothstep(.02+pf,.008,abs(cq.x*hh2.y-cq.y*hh2.x))*step(0.,dot(cq,hh2))*step(cr,clR*.55));
          float clk=isClk*dial;
          alb=mix(alb,mix(vec3(.9,.85,.7)*.55,C0*.25,.35),clk);alb=mix(alb,C2*.9+.06,isClk*max(ring,max(tick,hand)*dial));
          emi=mix(emi,vec3(1.,.85,.55)*(.12+.35*v9Rel(uB1.z)+.6*kr)*(1.-max(tick,hand)),clk);
          float swg=isDm*(1.-tiny2)*step(abs(mod(ri+floor(hb*3.),3.)-1.),.1),sx=fract(ax*.5)*2.-1.;
          lu=mix(lu,an2*uR,swg);lsp=mix(lsp,.13,swg);lv=mix(lv,(rf-(.82-.38*(1.-sx*sx)))*Hr,swg);lr=mix(lr,.026,swg);
          lcol=mix(lcol,mix(vec3(1.,.6,.25),v9GradD(fract(floor(an2*uR/.13)*.19)),.45),swg);lon=mix(lon,.4+2.2*uB2.z+1.8*v9OZ+1.2*v9HK,swg); }
        // (Dec 4) the other buildings' own faces: the hanging gardens are curtained with vines in flower (the flowers open with the mids),
        // the long halls' gables carry rose windows of glass lit from within (their band, the snare's bloom)
        { float hsS=1.3*(1.-.4*ckS)*(1.+.07*vSMB)*(1.+.45*step(.7,fract(hb*29.3))*(1.-step(abs(tyS-6.),.1))),h2S=fract(hb*13.7);
          if(abs(tyS-6.)<.1){
            float th=.85*hsS,ry=fract(yt/th),uv2=an2*uR/.11,vi=floor(uv2),vh=h21(vec2(vi,floor(yt/th))+hb*7.);
            float vl=.25+.7*vh,vine=step(1.-ry,vl)*smoothstep(.42,.2,abs(fract(uv2)-.5)+.06*sin(yt*23.+vi))*(1.-smoothstep(.2,.5,pf/.11));
            vine=mix(vine,.7,smoothstep(.2,.5,pf/.11));
            vec3 leaf=mix(vec3(.06,.22,.08),vec3(.22,.5,.16),h21(floor(vec2(uv2*2.,yt/.06))+hb))*(.75+.4*vh);
            float fl2=step(.9,h21(floor(vec2(uv2*1.5,yt/.09))+hb*3.))*step(1.-ry,vl)*(1.-smoothstep(.1,.3,pf/.11));
            vec3 flc=v9GradD(fract(vi*.13+hb*5.+floor(yt/th)*.21));
            alb=mix(alb,mix(leaf,flc*flc*.8+.05,fl2),vine);met*=1.-vine;
            emi=mix(emi,flc*fl2*(.08+.9*v9Rel(uB1.z)+.7*uO1.z)+leaf*(.02+.06*v9Rel(uB1.z)),vine);
          }
          if(abs(tyS-3.)<.1){
            vec2 q=mix(blS,blS.yx,step(.5,fract(hb*3.3)));float Hw=(1.4+.8*h2S)*hsS;
            vec2 rw=vec2(q.y,yt-Hw-.42);float rr=length(rw),ra=atan(rw.y,rw.x+1e-6);
            float gl=smoothstep(pf,-pf,rr-.34)*step(1.45,abs(q.x));
            float seg=floor(ra*8./TAU),rg=floor(rr/.11);
            vec3 gc=v9GradD(fract(seg*.125+rg*.29+hb*3.));
            float lead=smoothstep(.012+pf,.004,min(abs(fract(rr/.11)-.5)*.11,abs(fract(ra*8./TAU)-.5)*TAU/8.*rr))*(1.-smoothstep(.1,.3,pf/.11));
            alb=mix(alb,mix(gc*.1,C2*.8,lead),gl);
            emi=mix(emi,gc*(1.-lead)*(.35+1.4*v9Rel(uB1.w)+1.2*snF+.6*uO1.w),gl);
          }
          if(abs(tyS-9.)<.1){
            // (Dec 9) half-timbered houses: limewashed panels between dark oak posts, a rail at every floor and under the windows, braces in
            // some panels, small leaded windows (one in five burning, most in the quarter's glass, a few dark); each house its own wash
            vec2 qH=mix(blS,blS.yx,step(.5,fract(hb*3.3)));float xH=clamp(floor(qH.x+.5),-1.,1.),hH=fract(sin(xH*7.31+hb*91.7)*4375.85);
            float Fh=.55*hsS,fy=yt/Fh,fI=floor(fy),fr=fract(fy),uP=an2/.2+.5,pI=floor(uP),pr=fract(uP)-.5,tL=smoothstep(.04,.11,pf/.2);
            float dT=min(abs(pr)*.2-.017,min(min(fr,1.-fr)*Fh-.026,abs(fr-.38)*Fh-.012));
            dT=min(dT,abs(fr/.38-(pr+.5))*.07-.011+9.*(1.-step(.62,fract(pI*.37+fI*.61+hH*3.))*step(fr,.38)));
            float wd=max(abs(pr)*.2-.058,abs(fr-.68)*Fh-.1),inW=step(.5,mod(pI+fI,2.))*smoothstep(pf,-pf,wd)*(1.-tL);
            float tim=smoothstep(pf,-pf,dT)*(1.-tL);
            vec3 wash=mix(sT*1.3+.05,mix(vec3(.34,.13,.1),vec3(.17,.22,.32),step(.5,hH)),step(.55,fract(hH*5.)))*(.85+.3*fract(hH*11.));
            vec3 oak=vec3(.045,.03,.02);
            alb=mix(mix(wash,oak,tim),mix(wash,oak,.4),tL);met=0.;
            float wk=fract(pI*.53+fI*.31+hH*7.);
            vec3 qc2=mix(gJA,gJB,step(.5,fract(wk*3.7)));qc2=qc2*qc2*.9+qc2*.1;
            float ld2=smoothstep(.006+pf,.0015,min(abs(pr)*.2,abs(fr-.68)*Fh));
            vec3 wE=mix(qc2*(.45+.6*v9Rel(uB1.w)+1.4*snQ+1.6*kQ),vec3(1.,.5,.16)*(.6+.8*v9Rel(uB1.z)+1.2*kQ),step(wk,.2))*step(wk,.85)
                   *(1.+1.6*hWv*step(.5,fract(wk*13.+floor(uTime*4.)*.37)))*(1.-ld2);
            alb=mix(alb,vec3(.012),inW);
            emi=wE*inW+mix(gJA,gJB,.5)*tL*(.06+.3*kQ+.2*snQ);lr=0.;
          }
        }
      }else if(abs(gMat-11.)<.5){
        // roofs: rows of fish-scale tiles, gilt seams; a ring of light climbs them on the kick
        // (Dec 8) glazed tile in each quarter's own colour (they were rows of the whole palette): the old town vermilion or cobalt, the spire
        // quarter cobalt or slate violet, the dome quarter gold or verdigris, the tower quarter vermilion or verdigris; rotunda domes verdigris
        // or gold, long halls slate. Each row of tiles differs only in tone, so a roof is one colour from afar.
        float ytr=yt-y3,hh=clamp(ytr/max(hr,1e-4),0.,1.),sh=.2,vr=ytr/sh,rw=floor(vr),ur=an*max(rk,.12)/.26+.5*mod(rw,2.);
        vec2 sf=vec2(fract(ur)-.5,fract(vr));
        float sd=length(sf)-.52,lodS=smoothstep(.04,.13,pf);
        float rh=step(.5,fract(hb*7.9)),rI=mix(mix(mix(1.,3.,rh),mix(2.,3.,rh),step(.5,dkC)),mix(mix(2.,0.,rh),mix(0.,1.,rh),step(2.5,dkC)),step(1.5,dkC));   // (Dec 9) no gilt-orange roofs by quarter: old town cobalt or slate violet, spire quarter vermilion or slate violet, dome quarter vermilion or verdigris, tower quarter verdigris or cobalt
        rI=mix(rI,mix(0.,4.,rh),step(abs(tyS-1.),.1));rI=mix(rI,3.,step(abs(tyS-3.),.1));
        vec3 scC=mix(mix(mix(mix(vec3(.08,.33,.26),vec3(.06,.1,.42),step(.5,rI)),vec3(.36,.08,.035),step(1.5,rI)),vec3(.13,.09,.19),step(2.5,rI)),C2*.42+vec3(.04,.025,.01),step(3.5,rI));
        scC*=.86+.28*h11(rw*.73+hb*9.)*(1.-lodS);
        alb=scC*mix(.5+.5*smoothstep(.0,-.3,sd),.78,lodS);
        alb*=1.-(1.-lodS)*.55*smoothstep(.05,.0,abs(sd));
#if HD>=1
        // every scale carries a smaller scale inside it and a gilt pip, gated on the pixel
        { float lS2=smoothstep(.015,.04,pf);
          alb=mix(alb,alb*.6,(1.-lS2)*smoothstep(.02,.0,abs(sd+.2))*.8);
          alb=mix(alb,C2*.9,(1.-lS2)*smoothstep(.07,.05,length(sf-vec2(0.,.62))));
#if HD>=3
          alb*=1.-(1.-smoothstep(.006,.018,pf))*.18*step(.5,fract((sf.x+sf.y)*9.));
#endif
        }
#endif
        float gs=0.;
        { float seam=abs(fract(an*(4.+2.*st)/TAU)-.5)/(4.+2.*st)*TAU*max(rk,.1);
        gs=smoothstep(.035+pf,.01,seam)*smoothstep(.09,.03,pf);
        gs=max(gs,smoothstep(.1+pf,.05,ytr)*smoothstep(.09,.03,pf)); }
        alb=mix(alb,C2*.9+.08,gs*.85);met=gs*.8;
        // (v25) the dome quarter's onions are gilded, banded with rows of enamel scales
        { float gd=step(abs(dkC-2.),.1)*(1.-isB)*step(.5,fract(rw*.25+.1))*step(rI,3.5)*.6;alb=mix(alb,C2*.88+.05,gd*.8);met=max(met,gd*.7); }
        // (Dec 4) the hanging gardens' hedges are leaves, not tiles, starred with flowers that open with the mids
        { float yp=4.*.85*1.3*(1.-.4*ckS)*(1.+.07*vSMB);
          if(abs(tyS-6.)<.1&&yt<yp+.05){
            vec2 lq=vec2(an*max(rk,.3),yt)/.07;float lh=h21(floor(lq)+hb*5.),lod2=smoothstep(.04,.12,pf);
            vec3 leaf=mix(vec3(.06,.22,.08),vec3(.22,.5,.16),mix(lh,.5,lod2));
            float fl3=step(.86,lh)*(1.-lod2);vec3 flc=v9GradD(fract(lh*7.+hb));
            alb=mix(leaf,flc*flc*.8+.05,fl3);met=0.;
            emi=flc*fl3*(.1+1.*v9Rel(uB1.z)+.7*uO1.z)+leaf*(.02+.06*v9Rel(uB1.z));scC*=0.;gs=0.;
          }
        }
        float kr=exp(-v9Sq((hh-gKW*1.4)*4.5))*exp(-gKW*2.3)*kSw;
        // (Dec 8) the tiles no longer glow with the bass in the palette's colours (the windows carry the bass); they catch the kick's rings
        // (one climbing each roof, one running out over all the roofs) and the snare's quarter; the gilt seams glint in the hats' wave
        emi+=scC*(.03+1.5*kr+.25*uP3.w+.5*snQ*(1.-lodS*.4))*(.55+.45*step(sd,0.))+mix(C4,C2,.35)*rKk*(1.1+.6*step(sd,0.));
        emi+=C2*gs*(.08+.8*uB2.w+.9*v9OW+1.6*hWv);
      }else{
        // parapet 8, gilt rim 10, finial 12, bridge 13, portcullis 14, roof walk 15: parameters by arithmetic
        float is8=step(gMat,8.5),is10=step(9.5,gMat)*step(gMat,10.5),is12=step(11.5,gMat)*step(gMat,12.5),is13=step(12.5,gMat)*step(gMat,13.5),is14=step(13.5,gMat)*step(gMat,14.5),is15=step(14.5,gMat)*step(gMat,15.5),is16=step(15.5,gMat);
        float mi=floor(uu*2.+.75),capd=is8*smoothstep(.57-pf,.6+pf,yt),far2=smoothstep(.03,.14,pf),j=clamp(floor(yt/max(Hs,1e-4)),1.,3.),yj=j*Hs;
        // (Dec 8) parapets, merlon caps, frieze and the wall-top paving are the building's own dark stone (they were jewel enamel, and from
        // above every block was ringed with coloured dots on a coloured plot); gilt keeps its gold far away instead of turning to the palette
        vec3 jc=mix(gJA,gJB,step(.5,fract(mi*.19+hb*3.)));
        { vec2 cq2=vec2(uu,yt)/.13;float cq3=mod(floor(cq2.x)+floor(cq2.y),2.),fz=is8*step(abs(yt-.04),.2)*step(1.9,max(aa.x,aa.y))*(1.-smoothstep(.04,.1,pf));
          vec3 fzc=mix(sT*1.45+.02,sT*.4,cq3);alb=mix(alb,fzc,fz); }
        alb=mix(alb,sT*1.35+.03,capd);
        vec3 gld=mix(C2*.85+.08,C2*.6+.03,far2);
        alb=mix(alb,gld,is10+is12);
        // (Nov 22) the portcullises were black iron, and in the mirror their black bars cut across the picture: now gilt bronze, with a
        // jewel lamp at every crossing of the bars from the Medium tier up (bass, the kick's wave)
        alb=mix(alb,C2*.66+.06,is14);
        float tip=is14*smoothstep(vYS+.55-.6*vSMB,vYS+.25-.6*vSMB,y),gs=is13*.5*smoothstep(.015+pf,.004,abs(yt-floor(yt/.45)*.45-.02));
        alb=mix(alb,C2*.9,tip+gs);
        vec2 pv=pos.xz*2.,pi2=floor(pv),pf2=fract(pv)-.5;
        float lodP=smoothstep(.03,.12,pf),pl=is15*step(abs(pf2.x)+abs(pf2.y),.5);
        vec3 pc2=sT*(.45+.3*h11(pi2.x*.13+pi2.y*.71+hb)),rfc=sT*.55;
        alb=mix(alb,mix(pc2,rfc,lodP),is15*mix(pl,.85,lodP));
        met=capd*.3+(is10+is12)*.9*(1.-far2)+is14*.62+tip+gs;
        emi=(jc*jc*.9+jc*.1)*capd*(1.-far2)*(.02+.35*v9Band(mod(mi,8.)/8.)+.8*v9OW*step(.5,fract(mi*.5))+1.6*hWv*step(.5,fract(mi*.5+hb)))
           +(C2+.2)*is12*(1.-far2)*(.25+1.2*uB2.w+1.6*v9OW+2.2*v9HK+1.2*hWv)+C2*tip*(.1+1.4*nearK+.6*uB2.z)
           +mix(C4,C2,.35)*rKk*is15*.6;
        // (Nov 23) the watch: along every wall walk, just inside the parapet, cloaked figures walk the walls both ways, each with a torch that
        // flares on the beat; seen from the home view among the wall tops
        { float wS=gAc-vW,wl=step(.14,wS)*step(wS,.66)*is15,wdir=step(.5,fract(floor(gQ*.125)*.5+hb*3.))*2.-1.;
          float wp=gQ/.75+wdir*uTime*.42+hb*7.,wi=floor(wp),wf=(fract(wp)-.5)*.75,wa=wS-.4;
          float wwho=wl*step(.3,h11(wi*1.3+hb*11.)),wbo=.012*sin(uTime*7.+wi*2.);
          float wb=smoothstep(pf,-pf,(length(vec2(wf/.14,(wa+wbo)/.095))-1.)*.09),wh=smoothstep(pf,-pf,length(vec2(wf-.05*wdir,wa+wbo))-.05);
          alb=mix(alb,mix(C0,C3,step(.5,h11(wi*2.7)))*.3+.012,wwho*max(wb,wh));emi*=1.-wwho*max(wb,wh);
          float wt=wwho*smoothstep(.055+pf,0.,length(vec2(wf+.08*wdir,wa-.1)));
          emi+=vec3(1.,.55,.18)*wt*(1.2+2.*exp(-uBeat*5.)*(.4+.6*uP3.w)+1.2*v9Rel(uB1.y)); }
        // (Nov 22) braziers: every third merlon of the parapets burns, flickering on its own, fed by the bass
        { float bz=capd*step(.8,fract(mi*.37+hb*5.))*(1.-.75*far2),bzf=.6+.4*sin(uTime*(8.+4.*fract(mi*.53))+mi*3.1)*sin(uTime*5.7+hb*20.+mi)+.9*v9HK*step(.5,fract(mi*.71+floor(uTime*4.)*.37))+.5*uB2.z;
          emi=mix(emi,fireC*bzf*(.8+1.8*v9Rel(uB1.y)+1.2*uO1.y+1.6*uP3.w),bz);alb=mix(alb,vec3(.04),bz); }
        // the shared lamp row: on the gilt rims and along the bridges
        lu=an*max(rk,.3);lsp=.24;lv=yt-yj-.12;lr=is10*.03;
        lcol=mix(C2+.15,v9GradD(fract(j*.3+hb)),.7);
        // (Dec 8) the cornice lamps chase round each drum on the highs, and catch the hats' wave
        lon=.3+2.*uB2.y+2.*uO2.y+1.2*hw+2.2*smoothstep(.74,1.,fract(lu/(lsp*6.)-uTime*1.6+hb))*(.2+uB2.z+v9OZ)+1.6*hWv;
#if HD>=1
        // (Nov 22) the portcullis's jewel lamps, one at every crossing of its bars
        { float pyR=(y-vYS-.85+.6*vSMB)/.5;
          lu=mix(lu,gAc+.18,is14);lsp=mix(lsp,.36,is14);lv=mix(lv,(fract(pyR+.5)-.5)*.5,is14);lr+=is14*.042;
          lcol=mix(lcol,v9GradD(fract(floor(gAc/.36)*.17+floor(pyR+.5)*.11)),is14);lon=mix(lon,.35+1.5*v9Rel(uB1.y)+1.3*nearK+.9*uO1.y,is14); }
        // the spiral gallery: a chase of lamps runs up it on the highs; bars of the air band and every hat
        { float Pq=1.25+.5*fract(hb*21.),hw3=mod(yt-an/TAU*Pq+Pq*.5,Pq)-Pq*.5,hch=fract(an*max(rk,.3)/1.1-uTime*1.3);
          lu=mix(lu,an*max(rk,.3),is16);lsp=mix(lsp,.2,is16);lv=mix(lv,hw3,is16);lr=mix(lr,.03,is16);
          lcol=mix(lcol,v9GradD(fract(floor(an*max(rk,.3)/.2)*.07)),is16);lon=mix(lon,.3+2.*uB2.z+2.2*v9HK+2.4*smoothstep(.75,1.,hch)*(uB2.z+uB2.w+v9OZ),is16);
          alb=mix(alb,C2*.8+.06,is16);met=mix(met,.75,is16); }
#endif
#if HD>=1
        { float brL=max(aa.x,aa.y);
        lu=mix(lu,brL,is13);lsp=mix(lsp,.2,is13);lv=mix(lv,min(aa.x,aa.y)-.3,is13);lr+=is13*.025;
        lcol=mix(lcol,v9GradD(fract(floor(brL/.2)*.09)),is13);
        lon=mix(lon,.3+2.2*uB2.z+2.*v9OZ+1.5*hw,is13); }
#endif
      }
      // (Dec 8b) THE CITY FROM FAR, A JEWEL BOX AT NIGHT. Smaller than a floor, a building's walls become the glow of its windows on dark
      // stone: warm fire-light and its glass family (old town ruby or amber, spire quarter sapphire, dome quarter emerald, tower quarter
      // violet, one building in three its neighbour's). The bass fills each tower with light floor by floor, the snare flashes its quarter's
      // glass, the hats' wave runs across, the kick's ring crosses the city.
      { float fF=smoothstep(.1,.22,pf/.68)*step(abs(n.y),.6)*step(gMat,9.5);
        // (Dec 9b) the glass of the quarter (one building in three its second jewel, one in four its neighbour quarter's), so from far the
        // city keeps the live version's families: ruby and amber, sapphire, emerald, violet
        vec3 jw=v9QJ(mod(dkC+step(.75,fract(hb*13.1)),4.),step(.67,fract(hb*7.31)));
        float fs=.1+.22*fract(hb*11.3),bFu=clamp(v9Rel(uB1.y)*.42+.25*uO1.y,0.,1.)*(3.*Hs/.68+1.),bFc=smoothstep(.5,-.5,yt/.68-bFu);
        vec3 fE=vec3(1.,.42,.12)*fs*(.7+.5*v9Rel(uB1.z)+1.6*bFc+.6*hWv)+jw*(1.-fs)*(.75+.5*v9Rel(uB1.w)+1.8*snQ+1.3*bFc+.6*hWv+1.6*kQ)+vec3(1.,.85,.7)*rKk*1.2;
        // (Dec 9) THE FAR CITY AS STONE AND WINDOWS. A far wall is its own dark stone with real windows in it: a window in every bay of every
        // floor, three in four lit (by window, floor and building) and bright, a faint glow of the building's glass on the stone between, so
        // the towers burn as brightly as the live version's jewel glow but as rows of windows; only when a window is under about two pixels
        // does the face take the windows' average. A floor is now and then dark as a whole.
        float wu=mix(uu,an2*uR,isDr)/.46,wv=yt/.68,px=pf/.46,py=pf/.68;
        vec2 wf=abs(vec2(fract(wu)-.5,fract(wv)-.5));
        float wm=smoothstep(.26+px*.7,.26-px*.7,wf.x)*smoothstep(.27+py*.7,.27-py*.7,wf.y);
        wm=mix(wm,.28,smoothstep(.3,.7,px));
        float wl2=step(.25,fract(floor(wu)*.73+floor(wv)*.37+hb*7.));
        wl2=max(wl2,step(.5,fract(floor(wu)*.29+floor(wv)*.61+floor(uTime*4.)*.37))*v9HK);
        float flL=mix(.9,.35+.65*step(.18,fract(floor(wv)*.618+hb*5.3)),smoothstep(1.1,.5,py));
        fE*=(.16+wm*wl2*4.4)*flL*(.8+.45*fract(hb*17.9))*(1.15-.4*clamp(yt/max(3.*Hs,1.),0.,1.))*(.6+.4*smoothstep(.05,.4,abs(dot(n,rd))));
        alb=mix(alb,sT*.8,fF);emi=mix(emi,fE,fF); }
      // (Dec 9b) THE KINDS' OWN LIGHTS, drawn over the far glow so each kind reads from the Auto Show's framings: the bell tower's open belfry
      // burns from inside (brighter with the mids, flaring on the snare), the gatehouse's arch is a wide mouth of fire light, the guild
      // halls' stepped gables are outlined in a line of lamps that the hats run along
      { float hsL=1.3*(1.-.4*ckS)*(1.+.07*vSMB)*(1.+.45*step(.7,fract(hb*29.3))),h2L=fract(hb*13.7);
        vec2 qL=mix(blS,blS.yx,step(.5,fract(hb*3.3))),aL=abs(qL);float cL=max(abs(blS.x),abs(blS.y));
        vec3 fiL=vec3(1.,.46,.14);
        if(abs(tyS-11.)<.1){
          float HL=(3.2+2.2*h2L)*hsL,yB=HL*.6;
          float inB=step(yB-.02,yt)*step(yt,HL-.1)*max(step(cL,.45),step(dot(n.xz,blS),0.)*step(cL,.72));
          emi=mix(emi,fiL*(1.3+1.4*v9Rel(uB1.z)+2.*snF+.8*hWv)*(.6+.4*smoothstep(HL,yB,yt)),inB);
        }
        if(abs(tyS-7.)<.1){
          float Hc=((2.+.9*h2L)*hsL+.7)*.74,inP=step(aL.x,.42)*step(aL.y,.74)*step(.66,yt)*step(yt,.7+Hc*.42-.25)*(1.-step(gMat,8.5));
          emi=mix(emi,vec3(1.,.34,.07)*(.55+.8*v9Rel(uB1.y)+.5*uO1.y+1.*kQ)*(.5+.5*smoothstep(.74,0.,aL.y)),inP);
        }
        if(abs(tyS-8.)<.1){
          float Hw=(1.8+.8*h2L)*hsL,Rf=1.35*hsL,sy=ceil(aL.y/.18)*.18,gt=Hw+Rf*(1.-sy/.88)+.14;
          float dG=min(abs(yt-gt),max(abs(fract(aL.y/.18+.5)-.5)*.18,max(yt-gt,gt-.3*hsL-yt)))+9.*step(.9,aL.y)+9.*step(.16,abs(aL.x-1.4))+9.*step(yt,Hw);
          float lW=.035+.6*pf,ln=smoothstep(lW,lW*.3,dG)*min(1.,.06/max(pf,.06));
          emi+=mix(C2+.1,fiL,.5)*ln*(.9+.8*uB2.w+1.6*v9HK*step(.5,fract(floor(aL.y/.18)*.37+floor(uTime*4.)*.29))+1.2*kQ);
        }
      }
      lu*=sKs;lsp*=sKs;lv*=sKs;lr*=sKs;pf*=sKs;
    }else if(gMat<.5){
      if(gw>.001){
        // window glass, lit from behind; during a build it fills with light from the sill upward
        float fill=mix(1.,smoothstep(.18+.9*grow,.02+.9*grow,(y-gyb)/max(gy0+ga*1.2-gyb,.1))*.85+.15,grow);
        // (v11) every bay's glass plays one of the 8 bands (bass to air along the nave, so the windows passing by read
        // as a spectrum analyser): its level lights the glass, its onset flashes it. A rose window blooms on the
        // hi-mid/presence onsets and a ring of light runs out through it on every snare.
        float rr=length(rc)/max(gRR,1e-4),ring=smoothstep(.18,0.,abs(rr-gSnA*1.1))*max(1.-gSnA*.75,0.)*smoothstep(0.,.14,gSnA);
        float bf=.34*(v9OZ+v9OW)+.22*v9HK+.65*nK+.95*kFill+1.75*snF+1.1*gRest+mix(.58+1.8*v9Rel(bA.x)+.65*bA.y,.85+1.2*(uO2.x+uO2.y)+1.35*uB2.x,rose);
        emi=gE*(1.35+.65*uP5.z)*bf*fill*gw*(1.+.4*burst)*(1.+.9*hw)+C4*ring*1.8*rose*gw;
        alb=vec3(.02);
      }else{
        // painted vault, dome and walls: gold stars on deep glass colour (twinkling on the hats up in the vault)
        float vt=step(vYS+.02,y)*step(n.y,-.15),psc=mix(.2,.16,vt);   // (v15) .32 not .42: exactly 128-periodic in x and z
        vec2 pu=mix(mix(vec2(pos.x,y),vec2(pos.z,y),step(.5,abs(n.x))),pos.xz,vt)/psc,cf=fract(pu)-.5,ka=abs(cf);
        vec2 ash=v9Ash(mix(vec2(pos.x,y),vec2(pos.z,y),step(.5,abs(n.x))),pf);
        vec3 pg=mix(gStn*(.56+.2*ash.x)*(1.-.4*ash.y),C0*.3+.01,vt);
        // (v20) bare wall is never bare: a painted diaper of gilt lattice and jewel quatrefoils over the coursed stone (above the dado)
        vec2 wu=mix(vec2(pos.x,y),vec2(pos.z,y),step(.5,abs(n.x))),dg3=vec2(wu.x+wu.y,wu.y-wu.x)/.34,dgi=floor(dg3),dgf=fract(dg3)-.5,flq=abs(dgf);
        float dk=(1.-vt)*step(abs(n.y),.4)*smoothstep(.6,.25,pf/.24)*smoothstep(.45,.6,y),hd2=h21(mod(dgi,128.)+gLev*3.1);
        float fw=(min(min(length(flq-vec2(.17,0.)),length(flq-vec2(0.,.17)))-.17,length(dgf)-.2))*.24,dl3=(.5-max(flq.x,flq.y))*.24;
        vec3 fillC=mix(mix(C0,C3,.5)*.9+.02,v9Grad(fract(gLev*.13+floor(q)*.17)),step(mod(dgi.x+dgi.y,2.),.5));
        float fin=smoothstep(pf,-pf,fw);
        // (Nov 23) when the diaper is too fine to draw it fades to its own average (dark ground, jewel fill), not to bare lit stone: at
        // low resolution the walls had turned into flat orange
        { float dkS=(1.-vt)*step(abs(n.y),.4)*smoothstep(.45,.6,y);pg*=1.-.34*dkS*(1.-smoothstep(.6,.25,pf/.24))*nH; }
        pg=mix(pg,pg*.6+C0*.06,dk*(1.-fin)*.8*nH);
        pg=mix(pg,fillC*fillC*.85+.01,dk*fin*.62*nH);
        pg=mix(pg,C2*.9+.05,dk*smoothstep(.016+pf,.008,length(dgf)*.24)*.9*mix(.5,1.,gTp));
        pg=mix(pg,C2*.85+.04,dk*max(smoothstep(.011+pf,.003,dl3),smoothstep(.009+pf,.003,abs(fw)))*.85*mix(.5,1.,gTp));
#if HD>=1
        { float t3=smoothstep(.2,.07,pf/.05);vec2 g2=dgf/.08;
          pg*=1.-t3*dk*.22*smoothstep(.14,.06,min(fract(g2.x),fract(g2.y)));
          pg=mix(pg,C2*.9,t3*dk*smoothstep(.022,.014,length(dgf))); }
#endif
        float hs=h21(floor(pu)+gLev*.37);
        float hat=v9OZ+v9OW,st=min(ka.x*.3+ka.y,ka.y*.3+ka.x)-.11*(.7+.6*hs)*mix(step(.5,hs)*.8,1.,vt)*(1.+.45*hat);
        float spx=pf/psc,star=smoothstep(spx,-spx,st)*smoothstep(.2,.07,spx)*vt;
        float tw=.6+(.6+step(.6,hs))*hat*2.2+uB2.z*(.85+1.2*hs)+burst;
        alb=mix(pg,gold,star);met=star;
        emi=C2*star*tw*mix(.12,.5,vt)+(pg*.06+C0*(.5*uB2.x+.3*uO2.x)*vt)*(1.-star)+fillC*fin*dk*(.06*nH+.14*v9Rel(bA.x)+step(.8,hd2)*(.1+1.6*v9HK+1.2*uB2.w+1.5*v9OW));   // (v13) the painted vault breathes with the hi-mids (large smooth light: no shimmer)
        // the snare wave across the vault (v11: the dome's crown oculus, rarely seen, was cut for compile time)
        emi+=C4*vt*hw*.4;
        // tiny lamps along the gallery and clerestory sills, far overhead (the presence band): they set the scale
        float sy=mix(gC0-.05,gT0-.05,step(abs(y-gT0+.05),abs(y-gC0+.05))),up=step(gT0+.5,sy),sm=(1.-vt)*step(.05,s)*step(abs(y-sy),.06);
        lu=q+1./12.;lsp=1./6.;lv=y-sy;lr=.017*sm;lcol=mix(C4,C1,step(.5,fract(floor(q*6.)*.5)));
        lon=.25+2.9*mix(uB2.x,uB2.y,up)+2.4*mix(uO2.x,uO2.y,up)+1.5*hw;
        emi+=C2*smoothstep(.012+pxw,.0,abs(y-sy-.035))*.25*sm;
        // (v18) the triforium gallery glows from within, playing the presence band; the walls overhead catch the snare
        emi+=mix(C1,C4,.4)*step(gT0-.02,y)*step(y,gT1+.02)*smoothstep(.1,.35,s)*(.1+.6*v9Rel(uB2.y)+.9*uO2.y);
        emi+=C4*(uP3.w*.35+nearK*.5+snF*.3)*vt;
        // (Nov 22) THE SHAFTS. A lantern's shaft (the tunnel the zoom journey drops through) was plain painted wall. Now each of its eight
        // faces carries four tiers of stained-glass lancets under oculi to a level, framed in gilt, with gilt ribs at the corners: faces and
        // tiers play the eight bands round and down the shaft, light runs down the ribs on the highs, a ring of lamps under every tier chases
        // round, and every kick drops a ring of light down the shaft ahead of the camera.
        float shf=step(gCt,.5)*step(abs(gOct-1.55),.07)*step(abs(n.y),.5);
        if(shf>.5){
          float sfa=atan(gUv.y,gUv.x+1e-6),sfs=sfa/(TAU/8.),sfi=floor(sfs+.5),sfu=(sfs-sfi)*1.284;
          float sTh=vLY*.25,sty=mod(y,sTh),sti=floor(y/sTh);
          float swd=min(v9Arch(vec2(sfu,sty),.21,sTh-1.15,.55,1.6),length(vec2(sfu,sty-sTh+.62))-.15);
          float sgl=smoothstep(pxw,-pxw,swd),sfar=smoothstep(.02,.06,pxw);
          vec2 sb=v9BO(mod(sfi+sti*3.+gLev*5.,8.));
          vec3 sgc=v9Grad(fract(sfi*.125+sti*.31+gLev*.29+floor(sty*1.5)*.07));
          // a mosaic of jewel quarries (each its own shade) with a roundel medallion every 0.9 up the light, ringed in gold
          vec2 sdq=vec2(sfu+sty,sfu-sty)*4.;sgc=mix(sgc,v9Grad(fract(h21(floor(sdq)+sfi*7.+sti*3.)*.6+sfi*.125)),.45);
          float smy=fract(sty/.9)-.5,smd=length(vec2(sfu,smy*.9))-.15,smm=smoothstep(pxw,-pxw,smd)*step(1.,sty)*step(sty,sTh-1.6);
          sgc=mix(sgc,v9Grad(fract(sfi*.125+sti*.31+.5))*(.8+.6*step(.5,fract(atan(smy,sfu+1e-6)*.955+uTime*.2))),smm);
          float sld=min(abs(fract(sdq.x)-.5),abs(fract(sdq.y)-.5))*.25;sld=mix(sld,abs(smd),step(smd,.04)*step(1.,sty)*step(sty,sTh-1.6));
          float slead=smoothstep(.016+pxw,.006,sld)*(1.-sfar);
          float sfr=smoothstep(.035+pxw,.01,abs(swd+.02)),srib=smoothstep(.05+pxw,.02,.642-abs(sfu));
          float sch=smoothstep(.85,1.,fract(y*.35+uTime*1.1+sfi*.37))*(.4+1.4*uB2.z+.9*v9OZ);
          float sfall=exp(-v9Sq((pos.y-ro0.y+1.5+gKW*10.)*1.3))*exp(-gKW*1.1)*kSw;
          // the stone between the windows goes down to a dark fire-lit masonry, so the glass carries the shaft
          alb=mix(alb*.8,vec3(.02),sgl);alb=mix(alb,gold,max(sfr,srib)*.9);met=max(met,max(sfr,srib)*.8);
          emi=mix(emi*.55,(sgc*sgc*1.2+sgc*.12)*(1.-.85*slead)*(.62+1.35*v9Rel(sb.x)+.85*sb.y+1.0*sfall+.5*hw),sgl);
          emi+=(C2+.15)*srib*sch+C4*sfall*.9*(1.-sgl);
          lu=sfa*1.55;lsp=.2;lv=sty-.28;lr=.03;lcol=v9Grad(fract(sfs*.125+sti*.25+uTime*.1));
          lon=.3+1.8*uB2.w+1.6*v9OW+2.*smoothstep(.8,1.,fract(sfs*.5-uTime*.8));
        }
      }
    }else if(abs(gMat-2.)<.5){
      // colossal clustered piers, gilt annulets and capitals, a ring of light round each plinth (the bass), gilt
      // balustrades round the wells
      vec2 g=gBl-clamp(floor(gBl+.5),-2.,2.);
      float side=mod(floor(gBl.x+.5)+floor(gBl.y+.5),2.);
      float lz=smoothstep(.012+pxw,.012-pxw*.5,abs(fract(y*1.25)-.5)*.8)*smoothstep(.06,.02,pxw);
      float cap=(step(abs(y-vYA+.05),.065)+step(abs(y-vYS+.05),.065))*(.5+.5*smoothstep(.15,.5,abs(fract((g.x-g.y)*13.)-.5)*2.));
      float gm=max(lz,cap);
      // (v13) polychrome piers. From afar (and flying past) they are smooth bands of jewel colour cycling slowly up the
      // shaft; close up or zoomed in, a lattice of lozenges outlined in gold, a gold boss in each, resolves out of them
      // (no fine pattern moves at mid distance, so nothing shimmers). The bass pours light up every pier from its
      // plinth like a level meter with a bright rim riding its top; the kick's ring of light runs along them; the sub
      // lights the plinth rings
      float zp=smoothstep(0.,.45,zi);vec3 pc=mix(C1,C4,smoothstep(.25,.75,abs(fract(y*.08+side*.5+gLev*.1)-.5)*2.));
      float pcj=smoothstep(.006+pxw,.0015,abs(fract(y/.085)-.5)*.085)*smoothstep(.02,.006,pxw);
      alb=gStn*.64*(1.-.4*pcj);
      { float pyb=y*1.25+.5,pbi=floor(pyb),pbf=fract(pyb),pan=atan(g.y,g.x+1e-6)*mix(1.27324,.31831,step(vYA,y)),pu=abs(fract(pan)-.5),pk2=mod(pbi+side,2.);
        float pfa=step(.2,y)*step(y,vYS-.1),pfar=smoothstep(.012,.04,pxw*mix(1.,2.5,step(vYA,y)));
        float pch=abs(fract(pbf*2.+pu*2.)-.5)*2.,plz=pu*2.+abs(pbf-.5)*2.;
        float pq=mix(smoothstep(.5-pxw*20.,.5+pxw*20.,pch),smoothstep(.72+pxw*14.,.72-pxw*14.,plz),pk2);
        vec3 pA=v9Grad(fract(pbi*.23+side*.37+gLev*.11)),pB=mix(C0,C3,.5+.5*cos(pbi*1.7+side))*.5+.01;
        pq=mix(pq,.5,pfar);
        alb=mix(alb,mix(pB,pA*pA*.9+pA*.08,pq),.58*pfa*nH);   // (Nov 23) .58 (was .9): the piers' paint over stone, not a sheet of colour
        float pln=smoothstep(.1+pxw*20.,.04,abs(mix(pch-.5,plz-.72,pk2)))*pfa*(1.-pfar);
        pln*=mix(.25,1.,gTp);   // (v23) in the halls the lattice is a faint gilt tracery on the stone
        alb=mix(alb,gold,pln*.8);gm=max(gm,pln*.6);
#if HD>=1
        { float pfn=(1.-smoothstep(.006,.02,pxw*mix(1.,2.5,step(vYA,y))))*pfa;
          float pl2=smoothstep(.07+pxw*24.,.02,abs(mix(abs(pch-.5)-.26,plz-.4,pk2)))*pfn;
          pl2*=mix(.25,1.,gTp);alb=mix(alb,gold,pl2*.7);gm=max(gm,pl2*.5);
          alb=mix(alb,C2+.1,smoothstep(.13,.09,plz)*pk2*pfn); }
#endif
        emi+=pA*pq*pfa*(.03*nH+(.2*v9Rel(bA.x)*step(.5,pk2)+.4*bA.y+.9*hw)); }   // (Nov 23) the paint glows less with the bands (the glass carries them)
      alb=mix(alb,gold,max(lz,cap));met=gm;
      float hB=.2+(vYA+.2)*uB1.y*sqrt(max(uB1.y,0.)),fill=smoothstep(hB+.3,hB-.3,y)*zp;
      emi+=C2*cap*(.05+.4*uB2.z+1.0*hw)+C4*smoothstep(.02,.0,abs(y-.17))*step(length(g),.4)*(.3+1.4*uB1.x+1.0*uO1.x)
         +pc*fill*(.05*nH+.32*uB1.y+.3*uO1.y)+(C4+C2)*exp(-abs(y-hB)*5.)*uB1.y*.4*zp
         +(C2+.2)*2.*e3*smoothstep(.55,1.,fract(y*.12-uTime*.6+side*.5))*(.3+.7*gm);
      // (Nov 22) the torches: in the great halls four flames ring every pier a little under the arcade capitals, on a gilt cup; each
      // flame licks and flickers on its own, the bass makes them leap, the kick's wave flares them. From afar only their glow remains.
      { float tA=atan(g.y,g.x+1e-6),tcs=mod(tA+PI*.25,PI*.5)-PI*.25,tH=h21(floor(gBl+.5)+gLev*2.3+floor((tA+PI*.25)/(PI*.5))*.31);
        float tfy=(y-vYA+1.05)/(.42+.25*v9Rel(uB1.y)*(.6+.4*fFl)),tfx=tcs*.55+.03*sin(uTime*9.+tH*30.+tfy*4.)*tfy;
        float tw=.075*sqrt(clamp(tfy,0.,1.))*(1.-clamp(tfy,0.,1.))*2.6,tFar=smoothstep(.01,.03,pxw);
        float tFl=(1.-gTp)*step(0.,tfy)*step(tfy,1.)*mix(smoothstep(pxw,-pxw,abs(tfx)-tw),.25*smoothstep(.6,0.,abs(tfx))*smoothstep(1.,.3,tfy),tFar);
        float tCup=(1.-gTp)*step(abs(tcs),.32)*smoothstep(.03+pxw,.0,abs(tfy*.42+.04)-.035);
        alb=mix(alb,gold,tCup);met=max(met,tCup*.8);
        emi+=mix(vec3(1.,.82,.45),fireC,smoothstep(.0,.6,tfy))*tFl*fFl*(1.6+2.2*v9Rel(uB1.y)+1.4*uO1.y+1.5*nearK); }
    }else if(gMat>6.5+9.*gTp){   // (gMat > 7.5 was taken above, so on the top level this falls through to the old banners)
      // (v23) the great halls' hangings: a deep jewel field in a gold-thread border that runs down the sides and round the swallowtail,
      // the arms in gold in the upper part (cross in a ring, star, fleur, tower: which one comes from the hanging and the set), the cloth
      // below them woven per chevron in two tinctures, a woven grain near by. Lit by the hall; each hanging plays one band, its arms glint on
      // that band's onsets and a ripple of light runs down the cloth on the snare.
      float bq=fract(q*.5)-.5,bx=abs(bq),by1=gT0-.1,bL=by1-(by1-1.)*(.15+.85*gUnf)+.3*vSMB,tl=max(by1-bL,.1);
      float hid=h21(floor(pos.xz*.125+.5)+vec2(step(0.,gUv.x)*.37,step(0.,gUv.y)*.61)+step(abs(gUv.y),abs(gUv.x))*.23+gLev*1.3);
      vec3 jw=v9Grad(fract(hid*3.1+gTps*.37));
      vec3 fld=jw*jw*.6+.012,fld2=mix(C0,C3,.5+.5*cos(hid*9.+gTps))*.3+.008;
      float dE=min(min(.18-bx,by1-y),(y-bL-1.2*(.18-bx))*.64);
      float brd=smoothstep(.024+pf,.016,dE)*smoothstep(.003,.008+pf*.5,dE);
      float yk=by1-min(tl*.3,.6);
      vec2 dp=vec2(bq,y-yk)/.12;float ad=abs(dp.x),ty=mod(gTps+floor(hid*4.),4.);
      vec2 s8=abs(dp);
      float d0=min(abs(length(dp)-.78)-.1,max(min(ad,abs(dp.y))-.1,length(dp)-.62));
      float d1=min(max(s8.x,s8.y),(s8.x+s8.y)*.70711)-.58;
      float d2=min(min(length(dp-vec2(0.,.38))-.3,length(vec2(ad-.45,dp.y+.05))-.24),min(max(ad-.09,abs(dp.y+.3)-.45),max(ad-.52,abs(dp.y+.12)-.07)));
      float d3=min(max(ad-.42,abs(dp.y+.12)-.6),max(max(ad-.56,abs(dp.y-.58)-.14),.1-abs(fract(dp.x*1.6+.5)-.5)));
      d3=max(d3,-max(ad-.14,abs(dp.y+.5)-.24));
      float dv=mix(mix(mix(d0,d1,step(.5,ty)),d2,step(1.5,ty)),d3,step(2.5,ty))*.12;
      float dFar=smoothstep(.012,.03,pf);
      float dvI=mix(smoothstep(pf,-pf,dv),.3*step(length(dp),1.),dFar)*step(.03,dE),dvL=smoothstep(.004+pf,.0,abs(dv))*(1.-dFar)*step(.03,dE);
      // per chevron below the arms (faded to the two tinctures' average before it could shimmer)
      float cv=(y+bx*1.2)/.17,chv=mix(step(.5,mod(floor(cv),2.)),.5,smoothstep(.025,.06,pf))*step(y,yk-.16);
      vec3 cl0=mix(fld,fld2,chv*.85);
      float wvn=smoothstep(.012,.004,pf)*(.5+.5*sin(y*260.))*(.6+.4*sin(bq*240.));
      cl0*=(1.+.12*wvn)*(.9+.1*cos(bq*20.));
      float gl=max(brd,step(by1-.012,y));
      alb=mix(mix(cl0,C2*.82+.05,dvI),vec3(.012),dvL);alb=mix(alb,C2*.8+.05,gl);met=max(gl,dvI)*.8;
      vec2 bB=v9BO(mod(floor(hid*8.),8.));
      float rp=exp(-v9Sq((clamp((by1-y)/tl,0.,1.)-gSnA*1.7)*7.))*exp(-gSnA*1.6);
      emi=cl0*(.015+.16*v9Rel(bB.x)+.5*bB.y)*(1.-gl)*(1.-dvI)+C2*dvI*(.06+.9*bB.y+.25*v9Rel(bB.x))+C2*gl*(.04+.3*uB2.z)+(C2*.5+C4*.3+.1)*alb*rp*2.4;
    }else if(gMat>6.5){
      // (v18) banners: a jewel-coloured field, gold borders and a gold roundel, each lit by its own band
      float bq=fract(q*.5)-.5,by=(gT0-.1-y)/1.75,bays=floor(q*.5);
      // (v20) gonfalons: quartered in two jewels with a fine diaper, gilt cross and a lozenge with an eight-point star
      float qt=mod(step(0.,bq)+step(.42,by),2.),bxx=abs(bq),byy=by-.42;
      vec3 bc=v9Grad(fract(bays*.37+gLev*.2)),bc2=mix(C0,C3,.5+.5*cos(bays*2.3+gLev))*.7+.01;
      vec2 dg2=vec2(bq+by*.45,by*.45-bq)/.05;float dif=smoothstep(.6,.2,pxw/.05);
      float dgl=step(.5,mod(floor(dg2.x)+floor(dg2.y),2.));
      vec3 fld=mix(bc,bc2,qt)*(1.+dif*(.22*dgl-.11));
      float sb=max(smoothstep(.016+pxw,.004,abs(bxx-.16))*step(by,.97),smoothstep(.022+pxw,.008,abs(by-.96)));
      float crs=smoothstep(.014+pxw,.004,min(bxx,abs(byy)*.45));
      float lz=(bxx/.12+abs(byy)/.26-1.)*.09;
      vec2 s8=abs(vec2(bq,byy*.45));float stS=min(max(s8.x,s8.y),(s8.x+s8.y)*.70711)-.045;
      float lzI=smoothstep(pxw,-pxw,lz),stI=smoothstep(pxw,-pxw,stS);
      fld=mix(fld,bc2*.45+.01,lzI);
      float gl2=clamp(sb+(crs*(1.-lzI))+smoothstep(.01+pxw,.003,abs(lz))+stI,0.,1.);
      vec2 bB=v9BO(mod(bays*3.+2.,8.));
      float wv=smoothstep(.04,.012,pxw)*(.5+.5*sin(q*150.)*sin(y*150.));
      alb=mix(fld*(.5+.14*wv)+.015,gold,gl2);met=gl2;
      emi=fld*(.02+.2*v9Rel(bB.x)+.6*bB.y)*(1.-gl2)+C2*gl2*(.05+.35*uB2.z)+C2*stI*(.3+1.6*bB.y);
    }else if(gMat>5.5){
      // (v15) the corona: a gilt wheel of twelve jewels hanging from the vault on a fine chain, with a pendant jewel
      // beneath it. The jewels are one lamp row round the wheel (so far away they fade to their average and never
      // speckle). The wheel plays the high and air bands and every hat; the pendant is the sub's own deep jewel.
      float cqd=abs((q-.5+gSw)*.5-floor((q-.5+gSw)*.5+.5))*2.,cR=length(vec2(ac,cqd)),ca=atan(cqd,ac+1e-6),cy=gApex-1.15-.35*vSMB;
      float ringd=length(vec2(cR-.72-.2*vSMB,y-cy)),pend=length(vec2(cR,y-cy+.62)),pj=step(pend,.1);
      lu=ca*.72;lsp=TAU*.72/14.;lv=ringd;lr=.05;
      lcol=mix(C2*1.15+.15,v9Grad(fract(ca/TAU+.5)),.3);
      // (v15) each corona is a level meter for one of the eight bands (consecutive wheels play consecutive bands), so
      // looking down a nave reads as a spectrum: the wheels that belong to the loud band burn, the rest sit low.
      vec2 hb=v9BO(mod(floor((q-.5)*.5)+8.,8.));
      lon=.35+2.*v9Rel(hb.x)+2.*hb.y+1.5*uB2.w+1.5*hw;
      alb=mix(gold*.9,C0*.6+.05,pj);met=mix(.85,.2,pj);
      // the rim glows in its own lamp colour, the pendant burns from inside with the sub, the chain is a gilt line
      emi=lcol*(.03+.1*uB2.w)*(1.-pj)+C2*(.02+.18*uB2.y)+C0*(.5+1.6*uB1.x+1.2*uO1.x)*smoothstep(.1,.02,pend);
    }else{
      // mouldings with lamps, one shared recipe: transverse archivolts and tunnel arches (1: an equaliser, bass at
      // the springing, treble at the apex; outer order painted), vault ribs (3: jewel studs twinkling on the air band)
      // and arcade archivolts (4: the low mids). Far away the lamps merge into their average glow and the rolls keep
      // their jewel colour instead of the gilt.
      float isT=step(gMat,1.5),isR=step(2.5,gMat)*step(gMat,3.5),isA=step(3.5,gMat),fc=step(.6,na)*isT;
      float dw=-gNave,dm=.2*gMaj,far=smoothstep(.015,.06,pf);
      float sv=clamp((y-vYS)/max(gApex-vYS,.01),0.,1.);
      // across a vault rib (its crown line), or across a transverse arch (face: between the orders; soffit: centre)
      float cr=min(mix(abs(abs(vp)-.5*(1.-sv))*.75,abs(abs(gUv.x)-abs(gUv.y))*.7071,step(gQ,0.)),gAc);
      lsp=mix(.08,.07,isA);
      float li=floor(gS/lsp);
      float sn=mix(mix(clamp((li+.5)*lsp/max(sSA,1e-4),0.,1.),sv,isR),fract(li*.123+gLev*.3),isA),lvl=v9Band(sn);
      // the vault ribs keep to the jewel half of the rainbow (cyan, sapphire, violet, magenta), so far overhead they never
      // average to olive
      lu=gS+lsp*.5*isT;
      lv=isT*mix(gBz,dw-dm,fc)+isR*cr+isA*(gAA-.045+step(.6,na));
      lr=mix(mix(.03,.016,isR),.018,isA)*(1.-isT*smoothstep(.3,.1,abs(na-.6)));
      lcol=mix(C2+.1,v9Grad(mix(sn,fract(.5-uP4.w+sv*.35)/.8,isR)),.65);
      lon=isT*(.18+2.0*lvl*sqrt(max(lvl,0.))+.5*(gMaj-1.))+isR*(.7+uB2.w*(1.+sin(gS*40.+uTime*9.))+1.1*v9OW)
         +isA*(.18+1.8*uB1.z+.95*uO1.z*step(.5,fract(li*.5)))+(1.-isR)*nearK+1.2*hw+burst*(1.-isR);
      // (v11) every transverse arch plays its bay's band (as the glass does): the giant rainbow arches along the nave are a
      // spectrum analyser, the bass arches thumping, the treble arches flickering; light only
      float aB=mix(1.,.28+1.4*v9Rel(bA.x)+.9*bA.y,isT);lon*=aB;
      // dark painted rolls (the arcade's are gilt near by); a neon band glows along each row of lamps and far away
      // everything merges into its jewel-coloured average
      float vj=smoothstep(.01+pf,.003,abs(fract(gS/.22)-.5)*.22)*smoothstep(.022,.007,pf);
      alb=gStn*(.6+.12*h11(floor(gS/.22)+gMaj))*(1.-.35*vj);
      float bw=mix(.012,.018,fc),band=mix(smoothstep(bw+pf,bw*.2,abs(lv)),.25,far);
      emi=(C2+.08)*isT*smoothstep(.012+pf,0.,abs(dw-.12*gMaj))*(1.-far)*(.22+.7*uB2.z+1.*nearK)+C2*(.02+.3*hw)*(1.-far)
         +lcol*band*(isT*(.04+.25*lvl+.5*nearK+.6*hw+.5*uP3.w)+isR*(.05+.12*uB2.w)+isA*(.04+.12*uB1.z));
      emi*=aB*mix(1.,.28,gTp);lon*=mix(1.2,.45,gTp);   // (v18) stone mouldings with fine jewel lamps; no neon band
      // (v20) the wall-head pilasters of the citadel are painted with stacked chevrons, like the keeps
      if(gTp>.5){ float cv=y/.3+abs(gBz)*5.,cvi=floor(cv),cvF=smoothstep(.09,.03,pf);
        vec3 cvC=v9Grad(fract(cvi*.19+floor(q)*.13));
        float cvL=smoothstep(.07+pf*3.,.02,min(fract(cv),1.-fract(cv)))*cvF,cvJ=smoothstep(.05+pf,.03,length(vec2(abs(gBz)*.6,(fract(y/.6)-.5)*.6)))*cvF;
        alb=mix(alb,C2*.85,cvL);alb=mix(alb,cvC*cvC,cvJ);met=max(met,cvL*.8);
        emi+=cvC*cvJ*(.1+1.6*v9Rel(bA.x)+1.4*bA.y+1.5*v9HK); }
    }
    // (v12) procession: a block of two bays lit at a time runs down every nave, eight bays per bar
    float prc=smoothstep(.7,1.,fract(floor(mix(pos.z,pos.x,step(abs(gUv.y),abs(gUv.x)))+.5)*.125-uBar)),pk=mix(1.,.15+2.8*prc,e1);
    // gold ascension: bands of gold light rise up the elevation, every lamp turns gold
    float gb=exp(-v9Sq((y-fract(uTime*.3)*(gApex+1.)+.5)*1.3));
    emi=emi*pk+(C2*1.3+.2)*gb*e2*(.4+.6*ao);lon*=pk*(1.+e2);lcol=mix(lcol,C2+.15,.7*e2);
    // shared lamps (with a small halo) and rounded mouldings; a lamp smaller than about two pixels leaves only its
    // average glow, so far rows of lamps never speckle
    float ld=length(vec2((fract(lu/lsp)-.5)*lsp,lv));
    float lvis=step(.001,lr)*smoothstep(.85,.5,pxw/max(lr,1e-4)),lamp=lvis*smoothstep(lr+pxw,lr-pxw,ld);
    alb=mix(alb,min(lcol,vec3(1.))*.5,lamp);met*=1.-lamp;
    // (the average glow is confined to the lamp row's strip, so a fading row never smears into a band)
    emi+=lcol*lon*(lamp*1.15+lvis*exp(-ld/(lr*.9+1e-4))*(1.-lamp)*.3+step(.001,lr)*(1.-lvis)*mix(.3,.4,wall)*smoothstep(lr*mix(2.2,1.6,wall)+pxw,lr*.4,abs(lv)));
    emi+=alb*kL*(1.-lamp);
    // (Nov 23) the colour budget: what a surface reflects (stone, paint, gilt) is held darker and a little greyer than before; what
    // burns (glass, lamps, fire, lit windows, the music's own light) is untouched, so the jewel colour lives in the light sources
    { vec3 rfl=alb*light*(1.-.6*met)+gold*met*(amb*1.5*ao+gspec)*.9+alb*sky*fres*.2*ao;
      // (Dec 8) every building of the city gets a dark outline where its surface turns away from the eye, so neighbours part on ink
      rfl*=mix(1.,.2+.8*smoothstep(.04,.42,abs(dot(n,rd))),tpS*step(7.5,gMat));
      rfl=mix(vec3(dot(rfl,vec3(.2126,.7152,.0722))),rfl,mix(.74,.84,tpS))*mix(.8,.86,tpS);
      col=rfl*(1.-bk); }
    col+=emi*(.3+.7*ao);
    // (Dec 8b) the moon on the city's glazed roofs and spires: a pale glint where the tiles mirror it and a pale edge along each cone
    col+=vec3(.55,.62,.85)*(pow(max(dot(rf,sunD),0.),5.)*.45+fres*kD*.5)*tpS*step(10.5,gMat)*step(gMat,12.5)*ao;
    // (Dec 9b) and a cool rim of moonlight down the edges of the towers and walls that face it, so every silhouette is drawn against the night
    col+=vec3(.42,.5,.85)*(v9Sq(1.-abs(dot(n,rd)))*(.15+.85*kD)*.32)*tpS*step(7.5,gMat)*step(gMat,10.5)*ao;
#if HD>=2
    if(step(.0001,nRf)>.5){
      vec3 rc=v9RC(rPos,rN,rMat,sunD,rR,rHit,snF);
      col+=rc*(met*.75+.05+fres*.5)*(1.-.5*bk);
    }
#endif
    // (v11) shafts of window light (sub and bass): world-fixed slanting beams land on every surface as coloured pools
    // that flare with the bass; one evaluation at the hit, anti-aliased against the pixel footprint
    // height fog: thick near the floor, thin under the vault; window light shines through it
    float hy=max(min(ro0.y-flY,y),0.);
    // (v13) from high above the walls are seen edge-on and their fine glass and mouldings would shimmer as the plan
    // scrolls: the cutaway shows them as calm dusk-lit faces, the plan is drawn by the floors, roofs and outlines
    // (Dec 8) never on the city's buildings: this brick, in the palette's third glass and gold with a joint every .42, was what drew the
    // towers of the far views as pale yellow stacks of paper; the citadel's own walls take it as plain night stone
    float cutFace=smoothstep(.76,.99,zo)*smoothstep(.67,.24,abs(n.y))*(1.-step(7.5,gMat)*tpS);
    float joint=abs(fract(hp.y*2.4)-.5);
    vec3 stone=mix(C0*.12,C3*.37,.28+.48*smoothstep(.38,.49,joint));
    stone+=C2*(.055+.18*hw+.08*uB2.y);
    float row=floor(hp.y*2.4);
    float brick=mix(hp.x,hp.z,step(abs(n.z),abs(n.x)));
    float seam=abs(fract(brick*.78+.5*mod(row,2.))-.5);
    float mortar=(1.-smoothstep(.012,.065,seam))*(1.-smoothstep(.045,.19,hT*gPx));
    stone*=1.-.43*mortar;
    // A chiselled keystone catches the nave light at the head of alternate courses.
    float keystone=abs(fract(brick*.78+.5*mod(row,2.))-.5)+joint*.7;
    stone+=C2*(1.-smoothstep(.15,.19,keystone))*(.15+.26*uB1.z)*(1.-smoothstep(.025,.16,hT*gPx))*smoothstep(.5,3.,uDetail);
    stone+=C3*(1.-smoothstep(.022,.094,abs(joint-.42)))*(.045+.14*uB1.w);
    stone=mix(stone,vec3(.05,.056,.08)*(.45+1.3*kD)+C0*.012+C2*.08*hw,tpS);
    col=mix(col,col*(1.-mix(.39,.12,tpS))+stone,cutFace);
    float fogK=1.-exp(-hT*(.022+.02*grow)*mix(1.,.62,ext)*(1.-.7*zo+.6*smoothstep(.7,.98,zo)*(1.-.75*ext))*(1.-.6*zi)*(.4+.9*exp(-hy*.3)));
    // (Dec 8) over the city the far buildings sink into the night's haze before the march ends, so the city has no far edge
    col=mix(col,haze,max(fogK*(1.-.8*clamp(length(emi),0.,1.)),smoothstep(.42*tmax,.92*tmax,hT)*ext));
  }
  if(max(bounce,sfl)>.5){
    // polished floor: a mirror of the nave (the camera's level) with gold inlay, coloured light pools, the kick runner
    vec3 fq=mix(fpos,hp,sfl);float fT=mix(tF0,hT,sfl);
    float fpx=fT*gPx*inversesqrt(max(abs(rd0.y),.02));
    float fres=1.-abs(rd0.y);fres*=v9Sq(v9Sq(fres));
    vec2 fu=fq.xz-floor(fq.xz*.125+.5)*8.,fa=abs(fu);
    float fac=min(fa.x,fa.y),fal=max(fa.x,fa.y)-vW;
    vec2 g=fq.xz/.64;vec2 gf=fract(g)-.5;   // (v15) .64 not .62: the world is 128 units across, so this pattern is now exactly periodic
    // (v20) the classic eight-point star and cross pavement, with a gilt lead line round every star
    float gsa=max(abs(gf.x),abs(gf.y)),gsb=(abs(gf.x)+abs(gf.y))*.70711,gsd=(min(gsa,gsb)-.27)*.64;
    float dl=abs(gsd);
    float inl=smoothstep(.01+fpx,.01-fpx*.5,dl)*smoothstep(.07,.02,fpx);
    // rainbow light pools thrown by the windows along each wall, a runner of glass tiles down the middle; a wave of
    // light runs out along the runner on every kick
    float fl=smoothstep(.02,.08,fpx),pv=abs(fract(fal)-.5),tzf=fal/.25,inr=step(fac,.5);
    // (v20) lancet pools: the window's own shape thrown on the pavement
    float pool=mix(smoothstep(fpx,-fpx,v9Arch(vec2(fract(fal)-.5,fac-.82),.3,.62,0.,1.5)),.6*smoothstep(.8,1.,fac)*smoothstep(1.98,1.8,fac),fl);
    float run=mix(1.,.75,fl)*smoothstep(.2+fpx,.17-fpx,fac)*mix(smoothstep(.5,.38,abs(fract(tzf)-.5)),.75,fl)*.4;
    float kw=exp(-v9Sq((length(fq.xz-ro0.xz)-.8-gKW*9.5)*.45))*exp(-gKW*1.2)*smoothstep(0.,.12,gKW);
    float ph=floor(fal)*.382+gLev*.13;
    vec3 pc=v9Grad(fract(mix(ph,floor(tzf)*.29,inr*(1.-fl))));
    float dtk=step(0.,gsd);dtk=mix(dtk,.5,smoothstep(.03,.08,fpx));
    vec3 fc=mix(mix(gStn*.34,v9Grad(fract(floor(g.x)*.13+floor(g.y)*.29))*.4,.55),C0*.22+.015,dtk)*(.60+.42*uB1.y)+C2*inl*(.16+.42*uB1.y)+pc*step(0.,fal)*(pool*(.42+.52*uB1.w)+run*(.16+.45*uB1.y+(1.55*kw+.45*burst)*(1.-smoothstep(.7,.9,zo))));
    // (Dec 8) the citadel's courts at night: the paving and its pools sink toward ink, a dark gap between the buildings (the carpet, the
    // markets' lamps, the torches and the processions still burn on it)
    float flT=step(-.5,min(floor((fq.y+.01)/vLY),0.))*(1.-step(vCUT,1e3));fc*=1.-.6*flT;
    // (Dec 8b) the streets at night: a row of lamps down each side of every street, a line of warm light seen from afar; the kick's ring
    // runs out across them
    { float sw=.06+fpx,sL=smoothstep(sw,0.,abs(fac-1.55))*step(.3,fal)*sqrt(min(.16/sw,1.));
      sL*=mix(smoothstep(.3,.12,abs(fract(fal/.5)-.5)),.55,fl);
      float sK=exp(-v9Sq((length(fq.xz-ro0.xz)-1.5-gKW*24.)*.3))*exp(-gKW*1.3)*smoothstep(0.,.12,gKW);
      fc+=vec3(1.,.58,.22)*sL*flT*(1.1+.8*uB2.w+.9*v9HK+2.5*sK); }
    // (v25) the cut blocks were blank dark plots from above (a harlequin that only lit with its band). Each is now a roof seen from above: a
    // great rose skylight lit from the hall below, playing the spectrum ring by ring and turning with the rose spin, in a frame of deep
    // tiles with a gilt border and a jewel boss in each spandrel that flashes on the hats. Blocks differ in petals, turn and band range;
    // the cut city's keeps stand on them (de). Where the cut meets the building's faces the edge is outlined in gold, as before.
    { vec2 cba=abs(cbl);
      float cr=length(cbl),ce=max(cba.x,cba.y),rR=1.82;
      vec3 rs=gE;
      vec2 tq=vec2(cbl.x+cbl.y,cbl.x-cbl.y)/.3;
      vec3 spn=mix(C0*.3+C3*.1+.01,C3*.26+C1*.1+.01,step(.5,mod(floor(tq.x)+floor(tq.y),2.))*smoothstep(.09,.04,fpx))*(.8+.6*v9Rel(uB1.z)+2.6*uB1.x+1.8*uB2.x);
      float bo=length(cba-1.62)-.15;
      spn=mix(spn,v9Grad(fract(chb*2.3+.4))*(.3+1.3*v9HK+1.1*v9OW+.5*hw),smoothstep(fpx,-fpx,bo));
      float gl=max(smoothstep(.035+fpx,.012,abs(cr-rR-.035)),smoothstep(.035+fpx,.012,abs(ce-1.94)))*smoothstep(.1,.04,fpx);
      vec2 cb=v9BO(floor(chb*8.));
      // lit from below as the rose windows are (their own band, onsets, the snare's flash)
      vec3 rf=mix(spn,rs*(1.35+.7*uP5.z)*(1.5+1.2*v9Rel(cb.x)+1.1*cb.y+1.6*snF0+.6*hw+.5*burst+3.2*uB1.x+1.2*uO1.x+2.8*uB2.x+1.*uO2.x),step(cr,rR));
      rf=mix(rf,C2*(.4+.9*uB2.z+.6*hw),gl);
      fc=mix(fc,mix(rf,(C2+C4*.5)*(.35+1.1*v9Rel(cb.x)*.5+.9*cb.y+.5*burst),smoothstep(.998,.9,n.y)*mix(1.,.15,smoothstep(.02,.08,fpx))),step(vCUT-.04-2.*fpx,fq.y)*sfl); }
    // (Nov 23) THE COURTS OF THE CITADEL (top level only). A market fills every second crossing: stalls under striped awnings round the
    // square, a lamp at each corner (lit by the highs). Down the courts, processions walk both ways in two lanes beside the carpet: cloaked
    // figures, each with a torch whose flame flares on the beat. Large enough to read from the home view.
    { float topF=step(-.5,min(floor((fq.y+.01)/vLY),0.))*(1.-step(vCUT,1e3)),fFar=smoothstep(.03,.09,fpx);
      vec2 fcc=floor(fq.xz*.125+.5);float mk=topF*step(.5,mod(fcc.x+fcc.y,2.))*step(fal,0.);
      vec2 sg=fu/1.1,si=floor(sg+.5),sl=sg-si;float notC=step(.5,max(abs(si.x),abs(si.y)));
      float stl=mk*notC*step(max(abs(sl.x)-.36,abs(sl.y)-.28),0.);
      float sh2=h21(si+fcc*3.1),strp=step(.5,fract((mix(sl.x,sl.y,step(.5,sh2)))*6.));
      vec3 awn=mix(v9Grad(fract(sh2*2.7+gLev*.1))*.75,vec3(.85,.78,.62)*.55,strp*(1.-fFar)*.8);
      fc=mix(fc,awn*(.55+.3*uB1.z),stl);
      float lmp=mk*notC*smoothstep(.06+fpx,.03,length(abs(sl)-vec2(.36,.28)));
      fc+=vec3(1.,.7,.35)*lmp*(.5+1.6*uB2.z+1.4*v9OZ);
      float lane=floor((fac-.62)/.5),onL=topF*step(0.,fal)*step(0.,lane)*step(lane,1.5),ldr=mod(lane+fcc.x,2.)*2.-1.;
      float pq2=fal/.62+ldr*uTime*.55+h11(lane+fcc.y*3.)*5.,pi3=floor(pq2),pf3=(fract(pq2)-.5)*.62,pa=fac-.62-(lane+.5)*.5;
      float who=onL*step(.3,h11(pi3*1.7+lane+fcc.x*5.));
      float bob=.012*sin(uTime*7.+pi3*2.);
      float body=smoothstep(fpx,-fpx,length(vec2(pf3/.11,(pa+bob)/.075))-1.),head=smoothstep(fpx,-fpx,length(vec2(pf3-.02*ldr,pa+bob))-.04);
      vec3 cloak=mix(C0,C3,step(.5,h11(pi3*3.1+lane)))*.28+.01;
      fc=mix(fc,cloak,who*max(body,head)*(1.-fFar*.7));
      float tch=who*smoothstep(.05+fpx,.0,length(vec2(pf3-.07*ldr,pa-.09)))*(1.-fFar*.5);
      fc+=vec3(1.,.55,.18)*tch*(.9+1.8*exp(-uBeat*5.)*(.4+.6*uP3.w)+1.2*v9Rel(uB1.y)); }
    fc+=mix(C4,C2,.3)*kw*.5*(1.-sfl);
    // (v20) the carpet: a rosette to every bay in that bay's colour, played by that bay's band; gilt borders; a fringe of beads
    { float cl3=fract(fal)-.5,cr=length(vec2(fac,cl3)),ca3=atan(cl3,fac+1e-6),cs3=mod(ca3+PI/8.,PI/4.)-PI/8.;
      vec2 pt=cr*vec2(cos(cs3),sin(cs3));
      float cFar=smoothstep(.02,.07,fpx),cWd=step(fac,.56)*step(0.,fal)*(1.-sfl);
      float ptl=(length(vec2((pt.x-.23)/.14,pt.y/.075))-1.)*.08,cen=length(vec2(fac,cl3))-.085,brd=abs(fac-.5)-.03,rng=abs(cr-.42)-.012;
      vec3 cc=v9Grad(fract(floor(fal)*.31+gLev*.13)),cc2=mix(C0,C3,.5);
      float cLv=v9Band(mod(floor(fal),8.)/8.+.06);
      vec3 cf=mix(cc2*.42+.008,cc*(.48+1.65*cLv*sqrt(max(cLv,0.))+1.25*kw),smoothstep(fpx,-fpx,ptl));
      cf=mix(cf,C2*(.5+uB2.x*.75),smoothstep(fpx,-fpx,cen));
      cf=mix(cf,C2*.85,max(smoothstep(.006+fpx,.002,abs(ptl)),max(smoothstep(.012+fpx,.0,brd),smoothstep(.004+fpx,.0,rng))));
      vec2 dg4=vec2(fac+cl3,cl3-fac)/.09;
      cf*=1.+.22*smoothstep(.1,.02,fpx/.09)*(mod(floor(dg4.x)+floor(dg4.y),2.)-.5)*step(0.,ptl);
      cf=mix(cf,pc*(.18+.45*uB1.y+1.0*kw),cFar);
      fc=mix(fc,cf,cWd); }
    // (v18) pilgrims: lanes of tiny candle bearers walking both ways along the nave floor. From gallery height they set the
    // scale of the building; they twinkle on the hats and every fifth one flares on the air-band onsets
    float ln=floor(fac*5.),pdr=mod(ln,2.)*2.-1.,pp=fal*4.+pdr*uTime*.5+h11(ln+3.)*3.,pid=floor(pp);
    float pd2=length(vec2((fract(pp)-.5)*.25,(fract(fac*5.)-.5)*.2)),plod=1.-smoothstep(.012,.04,fpx);
    float pil=smoothstep(.03+fpx,.014,pd2)*plod*step(0.,fal)*step(fac,1.92)*step(.35,h11(pid+ln*7.));
    fc+=(C2*1.3+.35)*pil*(.9+1.8*uB2.z+1.2*uB2.y*h11(pid)+1.4*v9OW*step(.8,h11(pid*.7)))+(C2+.1)*(1.-plod)*step(0.,fal)*step(fac,1.92)*.07*(.5+1.8*uB2.z);
    // near grazing the reflected rays run out of steps among the pier bases: blend to the haze there (no speckle)
    float wM=smoothstep(.72,.86,zo),R=(.3+.45*fres)*(1.-sfl)*(1.-wM),rg=smoothstep(.035,.14,abs(rd0.y))*exp(-fT*.025*(1.-.6*zo));
    col=fc+mix(haze*.3,col,rg)*R;
    col=mix(col,haze,1.-exp(-fT*.012*(1.-.7*zo+1.1*smoothstep(.7,.98,zo))*(1.-.6*zi)*(1.3-.4*max(sfl,wM))));
  }
  // (v11) sub and bass light the air: a smooth glow over the haze, deeper with distance (no samples, no grain)
  float aL=min(mix(mix(tmax,hT,hit),tF0,bounce),26.);
#if HD>=1
  // the sun shafts, tinted by the palette; the bass and the kick make them breathe
  float vf=vol/max(nV,1.);
  col+=(C1*.35+C3*.35+C0*.3)*vf*vf*min(vEnd*.03,1.)*(.035+.09*uB1.y+.07*uP3.w)*smoothstep(-1.5,.5,ro0.y);
#endif
  col+=C0*gASh*.26*min(aL*.03,1.)*(1.-smoothstep(.45,.75,zo));
  // (v18) votive sparks rising through the air of the nave: real points in the world, sized against the pixel, twinkling on
  // the air band and flaring on hat onsets (the highs' own layer)
  vec3 spk=vec3(0.);float smk=0.;
  for(int i=V90;i<5;i++){
    float ft=2.5+float(i)*float(i)*1.1;
    if(ft>aL)break;
    vec3 qq=ro0+rd0*ft,cl2=floor(qq/1.6);
    float hsk=h21(cl2.xz+cl2.y*7.);
    vec3 cn=(cl2+.5+.35*vec3(sin(hsk*40.+uTime*.7),cos(hsk*23.+uTime*.5),sin(hsk*77.+uTime*.6)))*1.6;
    vec3 ry=cn-ro0;float dz=dot(ry,rd0),dr=length(ry-rd0*dz),sz=gPx*dz*1.5+.003;
    // (Nov 23) chimney smoke and incense over the citadel: a plume rises from about every second block, leaning and curling in the
    // wind, dark and lit warm from below by the fires; sampled at the same points as the sparks (no extra loop)
    { vec2 sbk=floor(qq.xz*.125);float shh=h21(mod(sbk,16.)+.53);
      // (Dec 9) over the guild halls and the house rows the plume rises from the chimney itself
      float tyP=v9TH(sbk,0.).x,hbP=h21(mod(sbk,16.)+.37),isC=step(abs(tyP-8.5),.6),hhP=fract(sin(hbP*91.7)*4375.85),k9=step(8.5,tyP);
      vec2 cqP=mix(vec2(.72,.42),vec2(.24*sign(hhP-.5),.28),k9);cqP=mix(cqP,cqP.yx,step(.5,fract(hbP*3.3)));
      float ctP=mix((1.8+.8*fract(hbP*13.7))*1.3+2.05,(2.+step(.35,hhP)+step(.75,hhP))*.715+(1.+.35*fract(hhP*7.))*1.3+.15,k9),yh=qq.y-gYD-mix(3.5,ctP,isC);
      vec2 scn=sbk*8.+4.+mix(vec2(1.1,-.8)*(shh-.5),cqP,isC)+vec2(.3,.12)*max(yh,0.)*(.6+.4*sin(uTime*.25+shh*9.));
      float dh=length(qq.xz-scn);
      smk+=max(step(.45,shh),isC)*exp(-dh*dh*2.2/(1.+.2*max(yh,0.)))*smoothstep(0.,1.5,yh)*exp(-max(yh,0.)*.07)*(.55+.45*sin(qq.y*1.2-uTime*1.4+shh*30.)); }
    spk+=v9Grad(fract(hsk*3.1))*step(.55,hsk)*smoothstep(sz*2.2,sz*.4,dr)*step(0.,dz)*(.5+1.8*uB2.w*fract(hsk*17.)+2.5*v9OW*step(.7,fract(hsk*5.)));
  }
  col+=spk*(1.-smoothstep(.45,.75,zo));
  col=mix(col,mix(vec3(.03,.026,.03),vec3(.55,.24,.08)*(.4+.5*uB1.y),.3),clamp(smk*.24,0.,.5)*step(-1.,ro0.y)*(1.-smoothstep(.45,.75,zo)));
  // (Dec 4) the round window onto the next realm that opened at the far end on builds and drops is gone (the owner: a floating
  // circle showing the next scene, to be got rid of)
  // (v15) chroma lift, weighted toward the mid and dark tones (the v14 lift was a flat 1.06): the interior has more
  // shadow than the old aerial view did, and the briefs require mean saturation not to fall
  // (Nov 23) INK. Shadowed stone sinks toward black (under the eaves, down the streets, where no fire or glass reaches) while lit
  // detail keeps its level: a darkening of the low tones only, so the colour of the glass and the fire reads against dark
  { float c0=dot(col,vec3(.2126,.7152,.0722));col*=.55+.45*smoothstep(.015,.26,c0); }
  float cl=dot(col,vec3(.2126,.7152,.0722));
  col=mix(vec3(cl),col,mix(1.16,1.08,gHC)+.12*(1.-smoothstep(.15,.7,cl)))*.9;
  // (Nov 22) never too bright: light above about 1.1 is eased down by scaling the whole colour (the hue stays), so the brightest glass
  // and glow never drown the carving round them; the audio still moves everything under it
  col*=1./(1.+.35*max(cl*.9-1.1,0.));
  fragColor=vec4(max(col,0.),0.);fragWin=vec4(.5,.5,0.,0.);
}
void realm(){v9Scene(scr());}
`;
