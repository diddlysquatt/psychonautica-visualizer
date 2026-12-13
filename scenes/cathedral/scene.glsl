const R_CATHEDRAL = `
#ifndef FILK
#define FILK 1.
#endif
#ifndef JWK
#define JWK 1.
#endif
// ELF — seeded exploration through a self-similar gothic temple with room-anchored jewelled residents.
// Open rooms only. 0.0 keeps the original dark stone, 1.0 keeps the full reflected light.
const float STONE_LIGHT = 0.66;

// Every level of the fractal is the same cell: a pointed-arch nave along z, a pointed-arch aisle along x and
// an octagonal light shaft along y, with period 2, repeated at 1/3 scale per level about the origin. The temple
// is therefore exactly invariant under x -> x/3. The Explorer route visits real naves, shafts and coarser
// chapels without a fixed shrink/forward/down/left camera cycle.
// uP1 = camera pos + scale, uM1 = camera basis, uP2 = (material phase, hue, resident clock, shaft light),
// uP3..uP5 = elves 0-2 (pos + size), uM2 = elves 3-5 (pos).
#if HD>=1
#define ELLN (9+4*HD)
#endif
#if HD>=1
#define ELNS (10+8*HD)
#define ELNR (24+22*HD)
#define ELLAMP (3+2*min(HD-1,2)+2*max(HD-3,0))
#endif
float gKG,gSG,gHG,gFt,gT,gLodWidth,gD2,gLv,gKd,gSc,gSh,gSig,gVt,gVast,gWk,gBt,gBr;
// D3D compile cost: the HLSL compiler expands every de() call site inline (cost grows faster than linearly) and
// unrolls constant-trip loops. Loops start at ELF0, a zero it cannot fold (uTime>=0), and the distance queries
// are gathered into four de() sites: march, surface taps, light visibility and reflection (the former bounce pass is gone).
// Samples, order and arithmetic of the remaining sites are unchanged.
#define ELF0 min(int(uTime),0)
// Curated jewel palettes for the architecture (the elves keep the global palette): deep stone, luminous accent
// (seams, lamps), glass (shafts, jewels, the beat ring) and gold (ribs, bezels, engraved medallions).
// uP2.x = palA*8 + palB + crossfade; uHue only turns them a little.
vec3 gStoneC,gAccC,gGlassC,gGoldC,gSA,gAA,gGA,gOA,gSB,gAB,gGB,gOB;
vec3 elfHueRot(vec3 c,float a){vec3 k=vec3(.57735);float co=cos(a);return max(c*co+cross(k,c)*sin(a)+k*dot(k,c)*(1.-co),0.);}
// the palette crossfade at one point: mm 0 = the old palette, 1 = the new one
void elfPalMix(float mm){gStoneC=mix(gSA,gSB,mm);gAccC=mix(gAA,gAB,mm);gGlassC=mix(gGA,gGB,mm);gGoldC=mix(gOA,gOB,mm);}
// (pass 25 Nov) eight stained-glass sets, one per section of the song. Each stone has a rich tone of its own that the glass answers
// (the stone's hue is always opposite the accent, which draws the seams, so no section is one hue), the accent and the glass are two jewels, the gold is warm metal.
// No neon lime, no hot pink flood, no grey-violet.
void elfPalSet(float id,out vec3 s,out vec3 a,out vec3 g,out vec3 o){
    if(id<.5){s=vec3(.05,.13,.17);a=vec3(1.,.32,.10);g=vec3(.16,.44,1.);o=vec3(1.,.70,.30);}         // teal-slate stone, sapphire glass, vermilion
    else if(id<1.5){s=vec3(.03,.12,.21);a=vec3(1.,.56,.10);g=vec3(.08,.82,.52);o=vec3(1.,.80,.42);}   // deep sea-blue stone, emerald glass, amber
    else if(id<2.5){s=vec3(.17,.14,.06);a=vec3(.14,.78,.86);g=vec3(.95,.16,.26);o=vec3(1.,.66,.28);}   // olive bronze, ruby glass, teal
    else if(id<3.5){s=vec3(.04,.15,.17);a=vec3(.20,.86,1.);g=vec3(.92,.12,.30);o=vec3(1.,.84,.52);}   // deep teal stone, ruby glass, ice seams, gold
    else if(id<4.5){s=vec3(.05,.15,.09);a=vec3(1.,.62,.14);g=vec3(.24,.68,1.);o=vec3(1.,.78,.40);}    // forest stone, ice glass, amber
    else if(id<5.5){s=vec3(.03,.07,.22);a=vec3(1.,.44,.10);g=vec3(.10,.74,.90);o=vec3(1.,.80,.34);}   // navy stone, turquoise glass, flame
    else if(id<6.5){s=vec3(.22,.10,.05);a=vec3(.22,.92,.56);g=vec3(.18,.44,1.);o=vec3(1.,.74,.32);}   // sienna stone, sapphire glass, emerald
    else{s=vec3(.03,.15,.12);a=vec3(1.,.30,.10);g=vec3(.50,.36,1.);o=vec3(1.,.86,.56);}               // deep jade stone, flame seams, amethyst glass
    s=mix(vec3(dot(s,vec3(.3,.5,.2))),s,.72);
    float ha=.3*sin(TAU*uHue);
    s=elfHueRot(s,ha);a=elfHueRot(a,ha);g=elfHueRot(g,ha);o=elfHueRot(o,ha);
}
void elfPalette(){
  float code=floor(uP2.x),m=smoothstep(0.,1.,fract(uP2.x));
  for(int j=ELF0;j<2;j++){
    float id=mix(floor(code/8.),mod(code,8.),float(j));
    vec3 s,a,g,o;elfPalSet(id,s,a,g,o);
    if(j==0){gSA=s;gAA=a;gGA=g;gOA=o;}else{gSB=s;gAB=a;gGB=g;gOB=o;}
  }
  elfPalMix(m);
}
// the recursive vault colours its levels in turn: accent, glass, gold, and a blend (the cycle steps every 8 beats)
vec3 elfLvC(float l){
  float c=mod(floor(l+.5)+floor(gBt/8.),4.);
  vec3 low=mix(gAccC,gGlassC,step(.5,c));
  vec3 high=mix(gGoldC,(gAccC+gGlassC)*.575,step(2.5,c));
  return mix(low,high,step(1.5,c));
}
float archIn(vec2 q,float w,float f){float h=abs(q.x);return min(2.*w-length(vec2(h+w,max(q.y,0.))),q.y+f);}
float octIn(vec2 q){q=abs(q);return .2713-max(max(q.x,q.y),(q.x+q.y)*.70711);}
float ribD(float x,float r0){x=abs(x)-r0;return mix(1.,abs(mod(x+.1775,.355)-.1775),step(-.06,x));}
// (8 Dec, rebuilt 9 Dec) THE GREAT PLACES ARE ROOMS. Every 25 to 35 s the route director (JS) lays a straight run of six steps through
// the temple and opens a great room round it, centred on the run and long along it, so the camera goes down its middle and looks along
// its length: a domed rotunda (3), a forest of columns (4), a bottomless well (5), a canyon (6) or a great nave (7). The room is a world-
// sized hole joined to the explorer's own level of the lattice (holes only grow, so the route stays clear) and the finer levels lace its
// walls; ribs, galleries, columns and bridges stand in it as stone of the room only. gPC = centre, gPA = 1 when the long axis is x,
// gPO = how open (0 to 1 over a few seconds: the walls draw back), gPK = kind. The branch on gPO is on uniforms only.
float gAW,gAK,gPO,gPK,gPA;vec3 gPC;
vec3 elfRoomQ(vec3 p){vec3 q=p-gPC;return gPA>.5?q.zyx:q;}
float elfRoom(vec3 p){
  vec3 q=elfRoomQ(p);
  float o=smoothstep(0.,1.,gPO),fl=1.+.035*uBass,y=q.y,r=length(q.xz),k=gPK;   // the bass flexes the walls, ribs and arches
  vec2 a=abs(q.xz);
  float h,ft=9.,free=9.;   // h: inside the room (+); ft: carved features (ribs, galleries) where they meet the walls; free: free-standing stone
  float L=(k>6.5?63.:54.)*o;
  if(k<3.5){   // rotunda: an octagon 108 across, a floor far below, a dome with an oculus open to the sky, ribs at the corners, two galleries
    float R=54.*o*fl,ro=max(max(a.x,a.y),(a.x+a.y)*.70711);
    h=min(R-length(vec2(ro,max(y-16.*o,0.))),y+30.*o);
    h=max(h,min(8.*o-r,y-12.*o));
    ft=min(abs(mod(atan(q.z,q.x)-.3927,.7854)-.3927)*r-1.2*fl,min(abs(y-3.*o),abs(y+15.*o))-.55);
  }else if(k<4.5){   // forest of columns: a hall 96 wide under a flat vault, four rows of columns (none beside the route), ribs across the vault
    vec2 c2=mod(p.xz+9.,18.)-9.;
    h=min(min(L-a.y,48.*o-a.x),min(y+26.*o,24.*o-y));
    free=max(length(c2)-(1.9*fl+1.7*smoothstep(15.*o,24.*o,y)+1.3*smoothstep(-17.*o,-26.*o,y)),12.-a.x);
    ft=max(min(abs(c2.x),abs(c2.y))-.7*fl,24.*o-3.-y);
  }else if(k<5.5){   // well: bottomless, 80 across, a gallery every 24 up and down, ribs, two bridges crossing it at different depths
    float R=40.*o*fl;
    h=R-r;
    ft=min(abs(mod(y+12.,24.)-12.)-.5,abs(mod(atan(q.z,q.x),.5236)-.2618)*r-.9*fl);
    free=min(max(max(abs(q.z-8.)-1.4,abs(y+8.)-.55),r-R-1.),max(max(abs(q.z+16.)-1.6,abs(y+40.)-.7),r-R-1.));
  }else if(k<6.5){   // canyon: a slot 48 wide, endless above and below, buttresses, ledges, bridges overhead and underfoot
    h=min(L-a.y,24.*o*fl-a.x);
    ft=min(abs(mod(q.z+9.,18.)-9.)-.8*fl,abs(mod(y+10.,20.)-10.)-.45);
    free=min(max(abs(q.z+22.)-1.5,abs(y+9.)-.55),max(abs(q.z-26.)-1.5,abs(y-15.)-.55));
  }else{   // great nave: 68 wide, a pointed vault 80 high, a floor far below, a rib across the vault every 18, a gallery along both walls
    float W=34.*o*fl;
    h=min(min(2.*W-length(vec2(a.x+W,max(y-14.*o,0.))),y+24.*o),L-a.y);
    ft=min(abs(mod(q.z+9.,18.)-9.)-.9*fl,abs(y-5.*o)-.5);
  }
  h=min(h,max(h-2.2,ft));
  // each end wall is a facade: a great pointed portal round the hallway's door, recessed 8 deep, and a round window above it
  if(k>3.5&&k<4.5||k>5.5){float zz=a.y-L;
    h=max(h,min(min(18.*o-length(vec2(a.x+9.*o,max(y-6.*o,0.))),8.-zz),y+8.*o));
    h=max(h,min(9.*o-length(vec2(q.x,y-30.*o)),3.-zz));}
  return min(h,free);
}
float de(vec3 p,bool material,bool primary){
  float d=-1.,d2=-1.;
  float m=max(abs(p.x),max(abs(p.y),abs(p.z)));
  // Near the origin the two coarsest levels are solid (38/81 < .47).
  // Enter at the identical third scale, keeping the level IDs for the glass.
  int first=2*int(m<38.);
  float s=(1.+4.*float(first))*(1./243.);
  float opening=gLodWidth/max(gT,gSig*.02);
  // bridges and spiral stairs of the great levels (solid added back into the carved space)
  float bd=1e9,be=0.,bl=0.,bs=1.;
  gSh=0.;if(material){gAW=0.;gAK=0.;}
  float hR=-99.,cs=0.;
  if(gPO>.001){hR=elfRoom(p);cs=gPO*smoothstep(-9.,-3.,hR)*(1.-smoothstep(1.,2.,uZoom));}   // uniform branch: only while a place is open; cs: the room's walls are calm
#ifdef PHONE
  // Once this sample leaves the solid centre, every finer level is outside it.
  while(first<25 && m*s<=.47){first++;s*=3.;}
  for(int i=first;i<25;i++){
    // Past the room and the near shaft samples, no remaining opening
    // can have clearance greater than .297/s.
    if(primary && !material && i>3 && gT>gSig*.02 && d*s>.298)break;
    {
#else
  for(int i=ELF0+first;i<25;i++){
    if(m*s>.47){ // coarser levels are solid near the origin, so they are skipped there
#endif
      vec3 v=mod(p*s,2.)-1.;
      // the hole width (.6/s) against the pixel footprint: holes open smoothly once they span a couple of pixels
      float fd=clamp(opening/s-1.,0.,1.);
      // a point well outside both the nave (|x| < .297) and aisle (|z| < .245) footprints of this level has none of
      // its space, shafts or bridges nearby: the level is skipped (about 40 % of all level evaluations)
      vec2 av=abs(v.xz);
      // (8 Dec) only the explorer's own level (and the next finer through a dive) can hold a place: the test is the same for every
      // pixel, so the other levels pay nothing for the places
      float qP=float(i==3),ahx=mix(-9.,hR*s,qP);   // 3^3 / 243 = 1/9, the room level
      if(min(av.x-.297,av.y-.245)<.06||ahx>-.25){
      const vec2 widths=vec2(.297,.2452);
      float height=max(v.y,0.);
      vec2 side=av+widths;
      vec2 arches=min(2.*widths-sqrt(side*side+height*height),v.y+vec2(.3779,.3396));
      float a=max(arches.x,ahx),b=arches.y,c=octIn(v.xz);
#ifdef PHONE
      // The march still gathers shaft light below. Only the hit needs the room palette.
      if(material && primary && i==3){
#else
      if(primary && i==3){
#endif
        gAW=gPO*smoothstep(-.06,.02,ahx-max(max(arches.x,b),c));
        gAK=gPK;
      }
      // transverse ribs: arch-shaped bands standing proud of the vaults, flanking every crossing
      a=min(a,max(max(a-.045,ribD(v.z,.29)-.028),-.3-v.y));
      b=min(b,max(max(b-.04,ribD(v.x,.33)-.024),-.27-v.y));
      float c0=c;
      c=min(c,max(c-.035,ribD(v.y,.36)-.022));
      float sh=(1.-fd)*.32;
      if(primary)gSh=max(gSh,smoothstep(0.,.1,c-sh)*fd);
      float hi=(max(a,max(b,c))-sh)/s;
      // (9 Dec) the walls, ribs and columns of a great room are calm stone: the finer levels do not riddle them with pores (its own level
      // keeps its arcades of doorways, the coarser levels their great naves)
      if(s>.2)hi=mix(hi,-2.,cs);
      // d2 = runner-up among this level and coarser ones only, so creases outline real edges, not the
      // ever-present finer pores
      if(hi>d){
        if(material){
          float mi=(max(min(a,b),min(max(a,b),c))-sh)/s;
          d2=max(d2,max(d,mi));gLv=float(i)-5.;gSc=s;
          gKd=step(a,max(b,c))*(1.+step(b,c));
        }
        d=hi;
      }
      if(s<.05){
        // the great levels (27x and coarser): a cross of bridges spans every shaft well at floor height
#if HD>=2
        float cl0=min(abs(v.x),abs(v.z)),ra0=max(abs(v.x),abs(v.z)),yb0=abs(v.y+.355),pa0=fract(ra0*11.)-.5,rr0=length(v.xz);
        float arm=cl0-.04+.004*(1.-smoothstep(.006,.011,yb0)),slab=yb0-.022+.005*(1.-smoothstep(.024,.03,cl0))*smoothstep(.45,.38,abs(pa0))*smoothstep(.07,.082,rr0);
        float dk=max(max(arm,slab),mix(-1.,.0125-length(vec2(cl0,pa0/11.)),step(abs(floor(ra0*11.)-1.),.5)));
        dk=max(min(dk,max(rr0-.062+.5*max(yb0-.02,0.),yb0-.036)),-c0);
#else
        float arm=min(abs(v.x),abs(v.z))-.04,slab=abs(v.y+.355)-.022;
        float dk=max(max(arm,slab),-c0);
#endif
        float bb=dk/s;
        if(bb<bd){bd=bb;if(material){be=abs(arm-slab)/s;bl=float(i)-5.;bs=s;}}
      }
      }
      // After the room level there are no more bridges. The largest possible
      // finer arch has clearance .297/(3*s). Secondary rays can stop once
      // it cannot win. Only the primary ray still accumulates shaft light.
      if(!primary && i>=3 && d*s>=.1)break;
      if(fd<1.)break;
    }
    s*=3.;
  }
  if(material){
    float bridge=float(bd<d);
    gD2=mix(d2,bd-be,bridge);gLv=mix(gLv,bl,bridge);gSc=mix(gSc,bs,bridge);
    gKd=mix(gKd,2.,bridge);gBr=bridge;
  }
  return min(d,bd);
}
// tetrahedron offsets k.xyy, k.yyx, k.yxy, k.xxx (k = (1,-1)) of the former nor()
vec3 elfTetra(int i){return vec3(float(((i+3)>>1)&1),float((i>>1)&1),float(i&1))*2.-1.;}
// Material hierarchy follows actual bay/arch coordinates at the camera's adjacent scales.
// Fine cells remain resolved geometry, with quieter diffuse pigment and rougher highlights.
float gRibL;   // (v25) the hairline mouldings along both edges of every transverse rib (elfStone writes it; K = the pixel footprint)
vec3 elfStone(vec3 p,float lev,float lr0,float K,out float fine,out float trim,out float inner){
  fine=smoothstep(.5,3.5,lev+lr0);trim=0.;inner=0.;gRibL=0.;
  float coarse=floor(-lr0),phase=fract(-lr0),blend=smoothstep(0.,1.,phase);
  for(int j=ELF0;j<2;j++){
    float l=coarse+float(j),w=mix(1.-blend,blend,float(j)),scale=pow(3.,l);
    vec3 v=mod(p*scale,2.)-1.;
    float a=archIn(v.xy,.297,.3779),b=archIn(v.zy,.2452,.3396),c=octIn(v.xz);
    float hi=max(a,max(b,c)),shell=1.-smoothstep(.03,.22,abs(hi));
    // depth inside the great walls: the niches and windows cut into them are lit from within
    inner+=w*smoothstep(.10,.38,-hi);
    float rib=ribD(mix(v.x,v.z,float(a>b)),mix(.33,.29,float(a>b)));
    float raised=1.-smoothstep(.02,.06,rib);
    trim+=w*shell*raised;
    {float pl=K*scale,rl=mix(rib,ribD(v.y,.36),float(c>max(a,b)));gRibL+=w*smoothstep(.2,.08,abs(hi))*smoothstep(pl*1.5,pl*.3,abs(rl-.045))*smoothstep(.03,.01,pl);}
  }
  // Deep enamel in the stone family, with a warmer material for the raised ribs.
  vec3 stone=gStoneC*(.24-.12*fine);
  return mix(stone,gGoldC*.095,trim*(1.-.7*fine));
}
vec3 elfP(int k){return k==0?uP3.xyz:k==1?uP4.xyz:k==2?uP5.xyz:k==3?uM2[0]:k==4?uM2[1]:uM2[2];}
// the residents' characters are cast in JS (base 6 in the low part of uP2.z): every room keeps the resident it always had
// (same hash as before), and the visiting elves of an encounter are cast so that a group is never six twins
float elfCharacter(int i){return min(mod(floor(mod(uP2.z,46656.)/pow(6.,float(i))+.001),6.),5.);}
// packet per pair of residents: fade0 + 256 fade1 (8 bits each) + 65536 (greet0 + 16 greet1) (4 bits each)
float elfFade(int i){
 float packet=i<2?uP3.w:(i<4?uP4.w:uP5.w);
 return (i%2)==0?mod(packet,256.)/255.:floor(mod(packet,65536.)/256.)/255.;
}
float elfGreet(int i){
 float g=floor((i<2?uP3.w:(i<4?uP4.w:uP5.w))/65536.);
 return (i%2)==0?mod(g,16.)/15.:floor(g/16.)/15.;
}
float elfW(int k){return (.82+.22*h11(elfCharacter(k)*7.13+1.7))*(1.+.12*clamp(uHit,0.,1.5));}
// Six room-anchored residents inhabit the recursive temple. No origin-scaled duplicate figures
// are teleported during room recycling; their original character designs remain unchanged.
vec3 elfPos(int i){return elfP(i);}
float elfR(int i){return max(.036*9.*elfW(i),1e-5);}   // (8 Dec) half the size they were
vec3 elfC(float fk){return pal(fk*.23+.07+uP2.y);}
// ---- a machine elf, drawn in its own billboard plane (q: body radius ~ .55, y up). rgb = light, a = cover ----
float sdStar(vec2 p,float r,float n,float m){
  float an=PI/n,en=PI/m;vec2 acs=vec2(cos(an),sin(an)),ecs=vec2(cos(en),sin(en));
  float bn=mod(atan(p.x,p.y),2.*an)-an;
  p=length(p)*vec2(cos(bn),abs(sin(bn)));p-=r*acs;p+=ecs*clamp(-dot(p,ecs),0.,r*acs.y/ecs.y);
  return length(p)*sign(p.x);
}
float sdSeg(vec2 p,vec2 a,vec2 b){vec2 pa=p-a,ba=b-a;return length(pa-ba*clamp(dot(pa,ba)/dot(ba,ba),0.,1.));}
vec3 gemFacet(vec2 q,float r,float k,float px,out float edge){
  // a brilliant-cut jewel: 8 sectors x 3 rings, each facet lit by a slowly wheeling light
  float an=atan(q.y,q.x),lq=length(q),l=lq/r;
  float N=8.,ring=step(.34,l)+step(.62,l);
  float off=.5*float(ring==1.);
  float sec=floor(an/TAU*N+.5+off)-off,ac=sec/N*TAU;
  float da=abs(fract(an/TAU*N+.5+off)-.5)*TAU/N*lq;
  float dr=min(abs(l-.34),abs(l-.62))*r;
  edge=smoothstep(px*1.5,0.,min(da*step(.34,l),dr));
  float tl=ring*.42;
  vec3 n=normalize(vec3(cos(ac)*tl,sin(ac)*tl,1.));
  vec3 L=normalize(vec3(cos(uTime*.9+k*2.),sin(uTime*.7+k),1.1));
  float b=.12+.88*pow(max(dot(n,L),0.),4.)+.25*h11(sec+ring*9.+k*31.);
  return pal(k*.23+sec*.061+ring*.29+uP2.y)*b;
}
float rune(vec2 g,float h,float px);
vec4 elfDraw(vec2 q,float k,float px,float face,float greet,float bow,vec2 par,vec3 Ld,out vec2 eyeq,out float eyem){
  float hk=h11(k*7.13+1.7),kb3=mod(floor(k+.5),3.);
  q*=vec2(1.)+vec2(-.12,.12)*float(kb3==1.)+vec2(.1,-.1)*float(kb3==2.);
  q*=vec2(1.+.06*uKick,1.-.08*uKick);                              // the kick squashes the whole figure for an instant
  float det=smoothstep(.07,.03,px);   // small on screen: drop the fine jewellery instead of letting it fizz
  float cf=cos(face);
  q.x=(q.x-sin(face)*.12)/max(abs(cf),.35);           // turning: the figure narrows and its features slide
  float bob=sin(uTime*3.+k*2.)*.025-.05*exp(-5.*uBeat)-.055*bow;q.y-=bob;
  vec3 col=vec3(0.);
  float ax=abs(q.x);
  // halo: two counter-turning star polygons and a wheel of jewels, spinning with the hats
  vec2 hq=q-vec2(0.,.3)+par*.34;float hr=length(hq),ha=atan(hq.y,hq.x);   // the halo floats behind the body
  float N=5.+2.*floor(hk*4.);
  float spinSign=2.*float(hk>.5)-1.;
  float spin=(uTime*(.4+.5*hk)+uMT*uBuild*.6)*spinSign+uMT*.031;
  // the two star polygons share one sdStar() expansion
  float s1=0.,s2=0.;
  for(int si=ELF0;si<2;si++){
    float b=float(si);
    float sd=sdStar(rot(mix(spin,-spin*1.3+.3,b))*hq,mix(1.22+.08*uHat,.98,b),N*(1.+b),mix(2.3,3.2,b));
    s1+=sd*(1.-b);s2+=sd*b;
  }
  float halo=smoothstep(px*1.6,0.,abs(s1))+smoothstep(px*1.6,0.,abs(s2))*.55;
  float da=TAU/(N*2.),dai=floor((ha+spin*.7)/da+.5);
  vec2 dq=hq-1.06*vec2(cos(dai*da-spin*.7),sin(dai*da-spin*.7));
  float dot1=length(dq);
  // The figure's eleven palette colours share one pal() expansion. Their arguments are the original ones;
  // the body-eye sector, pupil offset and iris radius are only computed earlier.
  float bn=atan(q.y,q.x),bsec=floor(bn/TAU*8.)+.5,bac=bsec/8.*TAU;
  vec2 gzb=vec2(h11(mod(uP2.z,46656.)+k*3.1)-.5,h11(mod(uP2.z,46656.)*1.3+k*5.7)-.5);
  gzb*=1.-greet; // greeting: every eye looks straight at the visitor
  vec2 gz=gzb,eq=q-vec2(0.,.02)+par*.17,iq=eq-gz*vec2(.16,.05);   // the eye sits on the front of the ball: it slides toward the viewer's side
  float ir=length(iq);
  vec3 c50=vec3(0.),c00=c50,c25=c50,c60=c50,c40=c50,c15=c50,c30=c50,cDot=c50,cBec=c50,cBell=c50,cIris=c50;
  for(int pi=ELF0;pi<11;pi++){
    float i=float(pi);
    vec4 lo=vec4(equal(vec4(i),vec4(0.,1.,2.,3.))),hi=vec4(equal(vec4(i),vec4(4.,5.,6.,7.)));
    vec4 extra=vec4(equal(vec4(i),vec4(7.,8.,9.,10.)));
    float off=dot(lo,vec4(.5,0.,.25,.6))+dot(hi,vec4(.4,.15,.3,0.));
    float arg=(off*.23+.07+uP2.y)*float(pi<7)+dot(extra,vec4(dai*.09+.3,bsec*.125,.9,.45+ir*2.));
    vec3 c=pal(k*.23+arg);
    // (pass 25 Nov) masked sums instead of an eleven-way if/else chain: same colours, far less work for the D3D compiler
    if(pi==0)c50=c;else if(pi==1)c00=c;else if(pi==2)c25=c;else if(pi==3)c60=c;else if(pi==4)c40=c;else if(pi==5)c15=c;
    else if(pi==6)c30=c;else if(pi==7)cDot=c;else if(pi==8)cBec=c;else if(pi==9)cBell=c;else cIris=c;
  }
  col+=c50*halo*(.45+.9*uHat+.6*uKick);
  col+=cDot*(smoothstep(.045+px,.045-px,dot1)*2.2+exp(-dot1*30.)*.5);
  col+=c00*exp(-hr*2.4)*(.24+.16*bow);
  // arms: two waving tendrils with glowing hands
  // greeting: both arms wave overhead, swinging with the beat
  float wv=mix(sin(uTime*4.+k)*.5+uMid*.6,.9+.6*cos(uBeat*TAU),greet);
  vec2 aq=vec2(ax,q.y);
  float tx=clamp((ax-.45)/.75,0.,1.);
  // in the workshop the elves are at work: both arms swing up through the beat and strike down on the kick, the hands
  // flashing at the strike (a greeting elf stops work to wave)
  float work=gWk*(1.-greet),lift=work*(1.15*smoothstep(0.,.8,uBeat)*(1.-smoothstep(.86,1.,uBeat))-.3),swg=(.25+.35*wv)*(1.-work);
  // (v25) dancing: on every beat one arm flicks up (left and right in turn, each elf on its own count), the other drops a little
  float dnc=(1.-work)*(1.-greet)*exp(-3.5*uBeat)*mix(-.15,.6,float(step(0.,q.x)==mod(floor(gBt)+k,2.)));
  lift+=dnc;
  float ay=.05+tx*swg*sin(tx*3.+uTime*2.+k)+tx*tx*(.4*uHit+lift);
  float arm=abs(q.y-ay)-mix(.045,.012,tx);
  float armM=smoothstep(.35,.43,ax)*step(ax,1.2);
  vec2 hand=vec2(1.2,.05+swg*sin(3.+uTime*2.+k)+.4*uHit+lift);
  float armCover=smoothstep(px*1.5,0.,arm)*armM;
  float hd=length(aq-hand);
  col+=c60*(smoothstep(.07+px,.07-px,hd)*3.+exp(-hd*14.)*.8*(1.+3.*work*(1.-smoothstep(0.,.25,uBeat))));
  // spinning-top point below
  float tip=sdSeg(q,vec2(0.,-.45),vec2(0.,-1.05))-mix(.12,.0,clamp((-q.y-.45)/.6,0.,1.));
  float tipM=smoothstep(px,-px,tip);
  // body: faceted gem
  float bd=length(q)-.55;
  float bM=smoothstep(px,-px,bd);
  // body and head gems share one gemFacet() expansion
  vec2 hq2=q-vec2(.10*sin(face),.8-.18*bow)+par*.09;
  float e1=0.,e2=0.;vec3 g1=vec3(0.),g2=vec3(0.);
  for(int gi=ELF0;gi<2;gi++){
    float b=float(gi),eg;
    vec3 gg=gemFacet(mix(q,hq2.yx,b),mix(.55,.27,b),k+3.*b,px,eg);
    g1+=gg*(1.-b);e1+=eg*(1.-b);g2+=gg*b;e2+=eg*b;
  }
  // a wheel of small eyes on the outer facets, all looking the same way
  vec2 bc=.42*vec2(cos(bac),sin(bac)),bq=q-bc;
  bq=vec2(dot(bq,vec2(-sin(bac),cos(bac))),dot(bq,vec2(cos(bac),sin(bac))));
  float bal=length(vec2(bq.x,bq.y*1.9))-.062;
  float beM=smoothstep(px,-px,bal)*bM;
  float bpr=length(q-bc-gzb*.035);
  vec3 bec=mix(vec3(1.4,1.35,1.25),cBec*1.8,smoothstep(.04,.03,bpr))*smoothstep(.012,.02+px,bpr);
  g1=mix(g1,bec,beM*det);
  // head: smaller gem with two little eyes
  float hdd=length(hq2)-.27;
  float hM=smoothstep(px,-px,hdd);
  // cap: two curling horns with bells
  vec2 crown=vec2(abs(hq2.x),hq2.y);
  vec2 cq=crown-vec2(.12,.18);
  float th=clamp(cq.y/.55,0.,1.);
  vec2 hc=vec2(.32*th*th+.1*sin(th*5.+uTime*2.)*th,th*.55);
  float horn=length(cq-hc)-mix(.09,.015,th);
  horn=max(horn,-cq.y-.05);
  float cM=smoothstep(px,-px,horn)*step(-.05,cq.y);
  vec2 bell=vec2(.12,.18)+vec2(.32+.1*sin(5.+uTime*2.),.55);
  float bl=length(crown-bell);
  col+=cBell*(smoothstep(.06+px,.06-px,bl)*2.5+exp(-bl*16.)*.6)*(1.+2.*uHat);
  float cover=max(max(bM,hM),max(cM,tipM));
  // a thin ink outline round the silhouette (about 1.5 render pixels) keeps the figure crisp against bright stone and
  // through the upscale at lower render resolutions
  float od=min(min(bd,hdd),min(max(horn,-cq.y-.05),tip));
  float ink=smoothstep(px*1.25,px*.45,od)*(1.-cover);
  // (v20c) volume: both gems are balls under one light (lit side, deep shade, a hard glint), the head drops a shadow on the body's crown, the horns
  // are round in section, the tip has a lit and a dark flank
  {vec3 nb=vec3(q/.55,0.),nh=vec3(hq2/.27,0.);nb.z=sqrt(max(1.-dot(nb.xy,nb.xy),0.));nh.z=sqrt(max(1.-dot(nh.xy,nh.xy),0.));
   vec3 glint=mix(gGoldC,gGlassC,.39)+vec3(.48);
   g1=(g1*(.23+1.05*max(dot(nb,Ld),0.))+c60*.32*max(dot(nb,vec3(-Ld.xy,.2)),0.))
      *(1.-.65*smoothstep(.37,.13,length(hq2+vec2(0.,.27))))+glint*pow(max(reflect(-Ld,nb).z,0.),29.)*1.2*det;
   g2=g2*(.25+1.15*max(dot(nh,Ld),0.))+c60*.32*max(dot(nh,vec3(-Ld.xy,.2)),0.)
      +glint*pow(max(reflect(-Ld,nh).z,0.),23.)*det;}
  vec3 body=g1*bM+c40*(.45+.75*smoothstep(0.,-.05,horn))*cM*(1.-bM)+c15*tipM*(1.-bM)*(.4+.6*clamp(-q.y-.45,0.,1.))*(.5+.8*smoothstep(-.07,.07,q.x*sign(Ld.x+1e-4)));
  body=mix(body,g2,hM);
  body+=vec3(1.,.95,.9)*(e1*bM+e2*hM)*.5*det;
  // rim light so the silhouette reads against the dark
  body+=c30*smoothstep(-.06,0.,bd)*bM*1.2+c30*smoothstep(-.04,0.,hdd)*hM;
  col=mix(col,body*1.3,cover);
  // eyes: a great almond eye in the body, two in the head; pupils dart to a new place on every hit
  float blink=step(.96,fract(uTime*.31+hk*7.));
  float ew=.3,eh=.17*(1.-blink*.9);
  // almond: intersection of two discs
  float rr=(ew*ew+eh*eh)/(2.*eh);
  float alm=max(length(eq-vec2(0.,eh-rr)),length(eq+vec2(0.,eh-rr)))-rr;
  float eM=smoothstep(px,-px,alm);
  vec3 eyeC=mix(vec3(1.,.97,.9)*1.6,cIris*2.2,smoothstep(.115+px,.115-px,ir));
  eyeC*=smoothstep(.035,.05+px,ir*(1.+.4*uKick));
  eyeC+=vec3(2.)*smoothstep(.022+px,.022-px,length(iq-vec2(.03,.03)));
  col=mix(col,eyeC,eM);
  eyeq=iq/.11;eyem=eM*smoothstep(.115+px,.115-px,ir)*smoothstep(.02,.05,ir);
  vec2 sq=crown-vec2(.1,.02);
  float se=length(sq*vec2(1.,1.6))-.055*(1.-blink);
  float sir=length(sq-gz*.03);
  col=mix(col,mix(vec3(2.),vec3(0.),smoothstep(.03,.02,sir)),smoothstep(px,-px,se));
  // The shaded tendrils cross the foreground, over the body and behind their glinting hands.
  float armShade=.55+.75*smoothstep(-.028,.028,q.y-ay);
  col=mix(col,c25*armShade+c60*.16,armCover);
  cover=max(cover,armCover);
  // a ring of glyphs orbits a greeting elf like a comet trail; a snare throws it outward and lights it up.
  // The glyphs change on every beat (the elf is speaking).
  float gAmt=clamp(greet*.85+.8*uHit*uHit,0.,1.)*smoothstep(.06,.025,px);
  if(gAmt>.01){
    float gsp=spin*.5,cell=TAU/10.,ai=floor((atan(q.y,q.x)-gsp)/cell+.5),ac=ai*cell+gsp;
    vec2 gl=q-vec2(cos(ac),sin(ac))*(1.3+.28*uHit);
    gl=vec2(dot(gl,vec2(-sin(ac),cos(ac))),dot(gl,vec2(cos(ac),sin(ac))));
    float tail=pow(fract(ai/10.-uTime*.35*spinSign),2.);
    float gm=rune(gl/.12,ai+floor(uBar*4.)*7.+k*13.,px/.12*1.5)*step(max(abs(gl.x),abs(gl.y)),.13);
    col+=mix(cDot,c60,tail)*gm*(.25+1.6*tail)*gAmt*1.6;
  }
  col=mix(col,vec3(.015,.01,.03),ink*.9);
  return vec4(col,max(max(cover,eM),ink*.9));
}
// Stable far-to-near order of actual candidate billboard planes, bounded to eighteen layers.
// The insertion sort usually handles only the few figures overlapping this ray.
// v14: the plane data it already computes (depth, radius, billboard coords) is passed out in pk[] so the
// compositing loop does not have to evaluate elfPos/elfR/depth/q a second time.
int elfLayerOrder(vec3 ro,vec3 rd,vec3 ww,vec3 uu,vec3 vv,float surfaceT,out int ids[6],out vec4 pk[6]){
  int count=0;
  float invRay=1./max(dot(rd,ww),1e-4);
  for(int i=ELF0;i<6;i++){
    if(elfFade(i)<.002)continue;
    vec3 E=elfPos(i),EP=E-ro;
    float depth=dot(EP,ww)*invRay;
    if(depth<=0.||depth>=surfaceT)continue;
    float R=elfR(i)*(1.+.14*smoothstep(510.,46.,dot(EP,EP)));
    vec3 X=ro+rd*depth-E;vec2 q=vec2(dot(X,uu),dot(X,vv))/R;
    if(dot(q,q)>=3.)continue;
    int slot=count;
    for(int j=ELF0;j<6;j++){
      if(slot<=0)break;
      if(depth<=pk[slot-1].x)break;
      ids[slot]=ids[slot-1];pk[slot]=pk[slot-1];slot--;
    }
    ids[slot]=i;pk[slot]=vec4(depth,R,q);count++;
  }
  return count;
}
// a little mirror-symmetric rune: up to six strokes on a 3x3 grid, chosen by the hash h
float rune(vec2 g,float h,float px){
  g.x=abs(g.x);float d=1e3;
  for(int i=ELF0;i<6;i++){
    float fi=float(i);
    if(h11(h*7.31+fi*3.17)>.5){
      float vert=float(i==3),diag=float(i==5);
      float ay=.6*(float(i==0)+2.*diag-step(2.,fi));
      float by=.6*(float(i==0)+vert+float(i==4)-float(i==2)-diag);
      vec2 a=vec2(.6*vert,ay),b=vec2(.6*float(i!=4),by);
      d=min(d,sdSeg(g,a,b));
    }
  }
  return smoothstep(.055+px,.055-px,d);   // (pass 25 Nov) finer strokes: engraved, not painted
}
float elfLine(float d,float width,float px){
  return (1.-smoothstep(max(0.,width-px),width+px,abs(d)))*min(1.,width/max(px,1e-6));
}
// The bay's own coordinates carry all three orders of inlay.
vec4 elfInlay(vec2 q,float px,vec3 style,float flatFace,float rib,out vec3 frieze){
  float u=(q.x+1.)*.5*(2.+floor(style.x*3.));
  vec2 arch=vec2(abs(fract(u)-.5)*.78,(q.y+.27)*1.47);
  vec2 top=vec2(arch.x,max(arch.y,0.));
  float kind=floor(style.y*4.);
  float pointed=length(top+vec2(.29,0.))-.58;
  float roundHead=length(top)-.29;
  float trefoil=min(length(top-vec2(0.,.12))-.184,length(top-vec2(.113,.037))-.182);
  float ogee=length(vec2(top.x+.29+.10*top.y,top.y*.84))-.58;
  float profile=mix(mix(pointed,ogee,step(.5,kind)),mix(trefoil,roundHead,step(2.5,kind)),step(1.5,kind));
  profile=max(profile,-arch.y-.097);
  float tracery=max(elfLine(profile,.009,px),.60*elfLine(profile+.030,.006,px));
  float glaze=(1.-smoothstep(-.045,-.010,profile))*step(.58,style.z);
  vec2 lead=abs(fract(vec2(u*4.+q.y*3.,u*4.-q.y*3.))-.5);
  float cameo=elfLine(max(lead.x,lead.y)-.47,.014,px*7.)*glaze;
  // Interlocking eight-sided tiles on the floors and vault webs.
  vec2 tile=abs(fract((q+1.)*(1.5+.5*step(.5,style.x)))-.5)*2.;
  float diamond=(tile.x+tile.y)*.70711;
  float oct=max(max(tile.x,tile.y),diamond);
  float girih=max(elfLine(oct-.64,.016,px*3.),.70*elfLine(diamond-.48-.12*style.y,.012,px*3.));
  // Crossed ribbons in the cornice and on the piers.
  float rail=mix(q.y+.168,fract(q.y*4.+style.z)-.5,rib*.76);
  vec2 braid=abs(fract(vec2(u*3.+rail*5.,u*3.-rail*5.))-.5);
  float weave=elfLine(mix(braid.x,braid.y,step(.5,fract(u*6.))),.077,px*9.);
  weave*=1.-smoothstep(.030,.073,abs(rail));
  vec2 joint=vec2(abs(fract(u)-.5)*.78,abs(q.y+.16+flatFace*.26));
  float boss=elfLine(length(joint-vec2(.052,.047))-.060,.008,px)*mix(.42,1.,rib);
  float row=1.-smoothstep(.023,.032,abs(q.y+.17));
  frieze=vec3((fract(u*5.)-.5)*2.,(q.y+.17)*43.,row*(1.-flatFace));
  float fine=0.;
#if HD>=1
  // Beaded leads and a finer engraved lace inside the big profiles.
  vec2 dd=abs(fract(vec2(u*15.+q.y*20.,u*15.-q.y*20.))-.5);
  float lace=elfLine(max(dd.x,dd.y)-.38,.027,px*29.);
  float pip=1.-smoothstep(.11,.18,length(dd));
  fine=max(lace*.66,pip)*max(glaze,.56)*smoothstep(.025,.004,px*inversesqrt(clamp(uDetail,1.,16.)));
  fine*=1.-smoothstep(.006,.023,px);
#endif
  return vec4(mix(tracery,girih,flatFace),max(max(weave,boss),cameo),glaze*(1.-flatFace),fine);
}
// emission of the glowing seams at a surface point (de() must have just been called there)
// lv, d2, sc: de()'s gLv, gD2, gSc at that point
vec3 seamGlowP(float d,float t,float lr0,float K,float lv,float d2,float sc){
  float foot=gFt*t,lr=lv+lr0,ab=lv+K,e2=d-d2;
  float wpx=.6/(sc*foot);  // on-screen width of the opening, in pixels: small ones fade out instead of fizzing
  // the soft halo only on near stone: on far walls nearly coplanar faces of two levels would flood with it
  // v14 clarity: a crisper core and a weaker, tighter halo. The old wide halo was the bright veil that crossed the
  // walls between the actual creases, so the architecture reads more clearly at the same seam brightness.
  float seam=(smoothstep(foot*1.22,0.,e2)+.22*exp(-e2/(foot*1.95))*(1.-smoothstep(1.,2.5,lv+lr0))*exp(-t/gSig*.28)*(1.-gVast))*smoothstep(8.,40.,wpx)*(.5+.5*exp(-t/(gSig*(10.+24.*gVast))));   // (pass 25 Nov) far seams keep half their line: crisp, not a veil
  // each level of the fractal sings its own band of the spectrum: the great arches the bass, the fine tracery the highs
  float sp=spec(clamp((lr+1.)/6.,0.,1.));
  float wv=t/gSig-1.2-uBeat*9.;float wave=exp(-wv*wv*10.)*(1.-.6*uBeat)*smoothstep(0.,.12,uBeat);   // a pulse of light runs down the nave on every beat
  // v12: hats and the air band sparkle the fine tracery (it otherwise sits dim behind the great arches)
  // v14: the tracery responds to hats/air from one level coarser and about 45 % harder, so the highest sounds draw
  // bright line work over the fine cells instead of a barely visible shimmer
  float hierarchy=mix(1.,.07+3.15*max(uHat,gHG)+.9*max(uB2.z+uB2.w-.6,0.)+.21*uHigh*uDose,smoothstep(.35,2.8,lr));
  hierarchy=mix(hierarchy,max(hierarchy,.55),gVt); // the recursive vault: every level of the recursion is drawn
  // the great arches are drawn in the accent colour, the fine tracery shifts toward the glass colour
  vec3 scol=mix(gAccC,gGlassC,mix(.65*smoothstep(.5,2.5,lr),step(.5,fract(lr*.5+.01)),gVt));
  // the recursive vault: every level of the recursion burns in a hue of its own and a pulse of light flows inward
  // through the levels, one level every two beats
  if(gVt>.01){scol=mix(scol,elfLvC(lv)*1.3,gVt*.85);hierarchy*=1.+gVt*(3.5*exp(-5.*fract(gBt*.5-lr*.5))+.4);}
  // onsets per band: the sub lights the great arches, the low-mids the camera's own level, the hi-mids the tracery
  float on=mix(mix(uO1.x,uO1.z,smoothstep(-.5,.5,lr)),uO2.x,smoothstep(.5,1.5,lr));
  // v12: the kick flares the great arches, the snare the middle tracery, the low-mids and mids swell the camera's
  // own level (light only; geometry never moves with the audio)
  float lA=1.-smoothstep(.3,1.3,lr),lM=smoothstep(.2,1.,lr)*(1.-smoothstep(1.8,2.8,lr));
  return scol*seam*hierarchy*(1.06+2.5*sp*sp*uDose+2.*wave*(.15+uKick)+1.2*on*uDose+3.*min(uDrop,1.)+.75*uBuild
    +(3.7*uKick+3.*uBass*uDose)*lA+(5.*uHit+3.*uMid*uDose)*lM+2.*max(uB1.z+uB1.w-.7,0.)*(1.-lA));
}
// v14: the analytic in-scattered elf glow (a per-ray atan integral over all six residents) is gone. It was a dim
// additive veil (5 % of a palette colour) that the engine's bloom already provides around the bright figures; A/B
// renders of the same seeds are indistinguishable apart from slightly cleaner stone, and it cost 216 fxc
// instructions. The elves still light the stone and each other (the elf light loop below is untouched).
void realm(){
  // zooming in narrows the lens; zooming out is done in JS (the camera pulls back and the lens widens, uP1.w)
  vec2 p=scr()/max(uZoom,1.);
  // the camera basis carries the explorer's scale (|forward| = scale/9, it shrinks through the recursive vault);
  // the right vector is free for the room theme, the vastness of the space and the beat count
  float ks=max(length(uM1[2]),1e-3),sig=9.*ks;gSig=sig;
  // (8 Dec) the open place: p2.z = six characters (base 6) + 46656 * (block offset from the camera's block (0..26) + 27 * kind index),
  // p2.w carries how open it is above the beam and the paint
  // (9 Dec) the open room: p2.z = six characters (base 6) + 46656 * (1 + the room's floor of nodes), m1 col 0 carries the centre's x (and
  // the kind and axis) above the theme code, and its z above the vastness; p2.w carries how open it is above the beam and the paint
  { float pc=floor(uP2.z/46656.),X=floor(uM1[0].x/64.),Z=floor(uM1[0].y/256.);
    gPO=floor(uP2.w/1024.)/255.*step(.5,pc);gPA=mod(floor(X/64.),2.);gPK=3.+floor(X/128.);
    gPC=vec3((mod(X,64.)-27.)*9.,(2.*(pc-5.)+.92)*9.,(Z-27.)*9.); }
  vec3 ro=uP1.xyz;
  elfPalette();
  vec3 ww=uM1[2]/ks,vv=uM1[1]/ks,uu=cross(ww,vv);
  vec3 TH=uM1[0];
  float thc=mod(floor(TH.x),64.),thm=smoothstep(0.,1.,fract(TH.x)),thA=floor(thc/8.),thB=mod(thc,8.);
  vec4 themes=mix(vec4(equal(vec4(thA),vec4(1.,2.,3.,4.))),vec4(equal(vec4(thB),vec4(1.,2.,3.,4.))),thm);
  float wCr=themes.x,wWk=themes.y,wGd=themes.z,wVt=themes.w;
  gVt=wVt;
  float quiet=smoothstep(.3,.8,fract(TH.y)),vast=clamp(mod(floor(TH.y),256.)/255.,0.,1.)*(1.-.8*wVt),beats=TH.z;gVast=vast;gWk=wWk;gBt=beats;
  vec2 lp=p+uLook*vec2(.5,.35);
  // p1.w = lens + 4 * (kick glow + 64 snare glow + 4096 hat glow), 6 bits each (the after-glow of the hits, eased in JS)
  float pk1=floor(uP1.w/4.),fl=clamp(uP1.w-4.*pk1,.5,1.6); // eased in JS: narrows through a build, opens on the drop and when zoomed out
  gKG=mod(pk1,64.)/63.;gSG=mod(floor(pk1/64.),64.)/63.;gHG=floor(pk1/4096.)/63.;
  vec3 rd=normalize(lp.x*uu+lp.y*vv+fl*ww);
  gFt=1.25/(uRes.y*max(uZoom,1.)*fl);
  float beam=mod(uP2.w,4.),paint=mod(floor(uP2.w/4.),256.)/255.;
  // the camera's own scale, in levels; in the great halls (and zoomed out) the light hierarchy shifts one level coarser,
  // so the hall's own architecture carries the light and the thousands of small cells on its far walls recede
  float lr0=log(sig)/log(3.)+1.1*vast;
  float det=clamp(uDetail,.5,16.),zoW=clamp((1.-uZoom)/.6,0.,1.);
  gLodWidth=.6/(gFt*max(.75,2.2/sqrt(det))*clamp(uRes.y/680.,1.,1.6));
  // in the great halls (and zoomed out) the view reaches much further through thinner haze
  float tmax=(16.+min(det,8.))*sig*(1.+3.*vast),t=.005*sig,d=1.,vol=0.;
  bool surface=false;
#ifdef PHONE
  // Stop at a subpixel hit. Distant openings below the footprint are solid.
  gLodWidth*=.76;
  float steps=min((35.+32.*det)*(1.+.35*vast),96.);
#else
  float steps=min(90.*det*(1.+.4*vast),1536.);
#endif
  float K=0.;
  // Receding bays retain their enamel colour in the shadows. Glass carries the light down the shafts.
  vec3 stoneH=gStoneC/max(max(gStoneC.r,gStoneC.g),max(gStoneC.b,1e-3));
  vec3 hazeV=stoneH*mix(.008,.024,smoothstep(-.6,.8,rd.y))+gGlassC*.004;
  vec3 fogc=mix(gStoneC*.012+stoneH*.008*quiet,hazeV,vast);
  // the recursive vault: the depths blaze with light and the nested arches stand against it in silhouette
  fogc=mix(fogc,elfHueRot(gGlassC,gBt*TAU/64.)*.07,wVt);
  vec3 col=fogc;
  vec3 skyC=gGlassC; // glass colour, shared by the lantern, oculi, bezels and shafts
  vec3 pos=vec3(0.),nn=vec3(0.),nw=vec3(0.),stone=vec3(0.),sg=vec3(0.),an=vec3(0.);
  vec2 suv=vec2(0.),jq=vec2(0.);
  float br=0.,lv=0.,shv=0.,lvS=0.,d2S=0.,sc=1.,kd=0.,ab=0.,lr=0.,foot=0.,oc=0.,ocW=0.,hs=0.,fineStone=0.,specHierarchy=1.,head=0.,crease=0.;
  float mqO=0.,mqL=0.,mqC=0.,dA=0.,sAm=0.,tAm=0.,rsI=0.,gAm=0.,diL=0.,diP=0.;vec3 mqT=vec3(0.),rsC=vec3(0.);
  float pxs=0.,jr=0.,jrad=.13,jw=0.,jh=0.,rf=0.,jflat=0.,innerS=0.,trimS=0.;
  vec3 lantern=vec3(0.),lampDir=vec3(0.),bay=vec3(0.),nave=vec3(0.);float lampDist=1.,lampDif=0.;
  vec3 bayStyle=vec3(0.);
  float bayHash=0.,ARW=0.,winQ=1.;
#if HD>=1
  float shA[ELLAMP];for(int li0=ELF0;li0<ELLAMP;li0++)shA[li0]=1.;float shRes=1.,rflHit=0.,rTH=0.,rLvH=0.,rD2H=0.,rDH=0.,rBrH=0.;vec3 rDirH=vec3(0.),rPosH=vec3(0.),rnH=vec3(0.,1.,0.);
#endif
#ifdef PHONE
  for(int i=ELF0;i<97;i++){
#else
  for(int i=ELF0;i<1536;i++){
#endif
    if(float(i)>steps)break;
#ifdef PHONE
    gT=t;d=de(ro+rd*t,false,true);
#else
    gT=t;d=de(ro+rd*t,true,true);
#endif
#if HD==0
    // Take more of the known clearance out in the open. Retain the fine
    // approach for silhouettes, the narrow ribs and both faces of a bridge.
    float st=d*mix(.85,.93,step(3.*gFt*t,d));
#else
    float st=d*.85;
#endif
    vol+=gSh*min(st,.2*sig)/sig;
#ifdef PHONE
    if(d<gFt*t*max(.46,.72/sqrt(det))){surface=true;break;}
#else
    if(d<gFt*t*max(.16,.35/sqrt(det))){surface=true;break;}
#endif
    if(t>tmax)break;
    t+=st;
  }
  // a ray that ran out of steps grazing a silhouette is on that surface, not a hole into the black
  if(!surface&&t<tmax&&d<gFt*t*3.)surface=true;
  if(!surface){
#if HD>=1
    // (v20b) beyond the last arch the night is a far wall of leaded quarries in deep jewel glass, never a black hole
    vec2 e=vec2(atan(rd.z,rd.x+1e-7),atan(rd.y,max(length(rd.xz),1e-6)))*28./PI,ab2=vec2(e.x+e.y,e.x-e.y),qf=abs(fract(ab2)-.5);
    float qh=h21(floor(ab2)+floor(uP2.x)),ql=.5-max(qf.x,qf.y),qp=28.*gFt*1.5;
    vec3 qc=mix(mix(stoneH,gGlassC,step(.4,qh)),mix(gAccC,gGoldC,step(.8,qh)),step(.6,qh));
    col=mix(fogc,qc*qc*(.07+.1*qh+.5*spec(fract(qh*7.3))*uDose*step(.6,qh))*smoothstep(.03,.03+qp,ql),(1.-vast)*(1.-wVt));
#else
    col=mix(fogc,stoneH*stoneH*.1,(1.-vast)*(1.-wVt));
#endif
  }
  // (pass 25 Nov) a new palette sweeps down the nave: the stone near the camera turns first, the far end last
  float panelSize=mod(mod(floor(uP2.x),8.),3.);
  float pm=smoothstep(0.,1.,fract(uP2.x));
  if(pm>0.){
    float front=smoothstep(0.,1.,pm*2.6-1.6*clamp(t/(sig*(8.+16.*vast)),0.,1.));
    elfPalMix(front);
#if HD>=1
    // The new scale of inlay travels with the section's colour wave. The two
    // existing courses trade coverage, faster on the impact, without a cut.
    panelSize=mix(mod(floor(uP2.x/8.),3.),panelSize,front);
#endif
  }
  if(surface){
    // the march's last de() call was at this very point (gT=t), so its globals describe the surface
#ifdef PHONE
    // Resolve all surface properties at the last distance sample. On a
    // grazing ray that ran out of steps, t has already advanced past gT.
    pos=ro+rd*t;
    de(ro+rd*gT,true,true);
#else
    pos=ro+rd*t;
#endif
    lv=gLv;shv=gSh;sc=gSc;kd=gKd;lvS=lv;d2S=gD2;br=gBr;
    // (8 Dec) every great place and hallway variant has a colour family of its own: another of the eight curated jewel sets (chosen by
    // the kind of place and the section's set) takes over as its walls open, so a frame holds the hallway's family and the place's
    if(gAW>.001){
      vec3 s2,a2,g2,o2;elfPalSet(mod(mod(floor(uP2.x),8.)+1.+mod(gAK*3.,7.),8.),s2,a2,g2,o2);
      float m=gAW*.85;gStoneC=mix(gStoneC,s2,m);ARW=gAW;gAccC=mix(gAccC,a2,m);gGlassC=mix(gGlassC,g2,m);gGoldC=mix(gGoldC,o2,m);
    }
    // surface taps share one de() expansion: 0-3 normal, 4-7 wide normal, 8.. occlusion
    hs=.3/sc;
    float ftn=gFt*t;vec4 nTap=vec4(0.);vec2 nE=vec2(1.,-1.);
#if HD>=1
    // v19 (Native and up): the one de() expansion of the surface taps also marches the lantern's shadow ray and a mirror ray with its own normal.
    // A small state machine advances through normal taps, occlusion, shadow, mirror, mirror normal; loop bound ELNS + ELNR grows with the tier.
    int phase=0,oK=1,ti=0,shIt=0,rIt=0,ls=0;float shT=0.,shDist=1.,shR=1.;vec3 shDir=vec3(0.),rOr=pos,rTapV=vec3(0.);vec4 rTapW=vec4(0.);
    for(int j=ELF0;j<26+(ELLAMP+1)*ELNS+ELNR;j++){
      if(phase==5)break;
      vec3 q=pos;float h=0.,w=0.;
      if(phase==0){q=pos+elfTetra(j-4*(j/4))*(j<4?ftn*.5:ftn*3.);}
      else if(phase==1){h=hs*float(oK)*.2;w=1./float(oK);q=pos+nn*h;}
      else if(phase==2){
        if(shIt==0){
          vec3 LV=ls==0?ro+(uu*.03+vv*.04)*sig-pos:(floor(pos*sc*.5)*2.+1.)/sc+(vec3(0.,.38,0.)+(kd<.5?vec3(0.,0.,1.):vec3(1.,0.,0.))*(float(ls-1)-.5*float(ELLAMP-1))*2.)/sc-pos;
          shDist=max(length(LV),1e-6);shDir=LV/shDist;shT=ftn*8.;shR=1.;
        }
        q=pos+nn*ftn*2.+shDir*shT;gT=t+shT;
      }
      else if(phase==3){q=rOr+rDirH*rTH;gT=t+rTH;}
      else{q=rPosH+elfTetra(ti)*gFt*(t+rTH)*1.5;}
      float dj=de(q,true,false);
      if(phase==0){
        int m=j-4*(j/4);
        nTap=mix(nTap,vec4(dj),vec4(equal(vec4(float(m)),vec4(0.,1.,2.,3.))));
        if(m==3){vec3 nj=normalize(nE.xyy*nTap.x+nE.yyx*nTap.y+nE.yxy*nTap.z+nE.xxx*nTap.w+1e-9);if(j==3)nn=nj;else nw=nj;}
        if(j==7)phase=1;
      }else if(phase==1){
        oc+=clamp(1.-dj/h,0.,1.)*w;ocW+=w;oK++;
        if(float(oK)>min(12.,3.+det))phase=2;
      }else if(phase==2){
        shR=min(shR,clamp(11.*dj/max(shT,1e-6),0.,1.));shT+=max(dj*.9,shT*.05+ftn);shIt++;
        if(dj<ftn*.3)shR=0.;
        if(dj<ftn*.3||shT>shDist*.95||shIt>=ELNS){
          if(ls==0)shRes=shR;else shA[ls-1]=shR;
          ls++;shIt=0;
          if(ls>ELLAMP){rDirH=reflect(rd,nn);rOr=pos+nn*ftn*3.;rTH=ftn*6.;phase=3;}
        }
      }else if(phase==3){
        float eR=gFt*(t+rTH)*.4;
        if(dj<eR&&rIt>0){rflHit=1.;rPosH=q;rLvH=gLv;rD2H=gD2;rDH=dj;rBrH=gBr;phase=4;}
        else{rTH+=dj*.85;rIt++;if(rTH>tmax||rIt>=ELNR)phase=5;}
      }else{
        rTapW=mix(rTapW,vec4(dj),vec4(equal(vec4(float(ti)),vec4(0.,1.,2.,3.))));
        ti++;
        if(ti==4){rnH=normalize(nE.xyy*rTapW.x+nE.yyx*rTapW.y+nE.yxy*rTapW.z+nE.xxx*rTapW.w+1e-9);phase=5;}
      }
    }
#else
    for(int j=ELF0;j<20;j++){
      vec3 tp=vec3(0.),q;float h=0.,w=0.;
      if(j<8){tp=elfTetra(j-4*(j/4));q=pos+tp*(j<4?ftn*.5:ftn*3.);}
      else{int k=j-7;if(float(k)>min(12.,3.+det))break;h=hs*float(k)*.2;w=1./float(k);q=pos+nn*h;}
      float dj=de(q,false,false);
      if(j<8){int m=j-4*(j/4);nTap=mix(nTap,vec4(dj),vec4(equal(vec4(float(m)),vec4(0.,1.,2.,3.))));if(m==3){vec3 nj=normalize(nE.xyy*nTap.x+nE.yyx*nTap.y+nE.yxy*nTap.z+nE.xxx*nTap.w+1e-9);if(j==3)nn=nj;else nw=nj;}}
      else{oc+=clamp(1.-dj/h,0.,1.)*w;ocW+=w;}
    }
#endif
    // the surface frame: crease, occlusion, material, lantern direction, inlay coordinates
    crease=smoothstep(.01,.15,1.-dot(nn,nw));
    ab=lv+K;lr=lv+lr0;foot=gFt*t;
    oc=clamp(1.-oc/max(ocW,1e-6),0.,1.);
    // a physical lantern stays within the camera path's proven clearance; it is thrown forward down the path
    lantern=ro+(uu*.03+vv*.04)*sig;
    stone=elfStone(pos,lv,lr0,foot,fineStone,trimS,innerS);trimS*=1.-.7*fineStone;
    innerS*=1.-ARW;   // (8 Dec) the material's recess depth is the plain cell's: in the great places their walls are not recesses
    specHierarchy=mix(1.,.45,fineStone);
    head=max(dot(nn,-rd),0.);
    vec3 toLantern=lantern-pos;lampDist=max(length(toLantern),foot);lampDir=toLantern/lampDist;
    lampDif=max(dot(nn,lampDir),0.);
    // self-similar bay lamps hang in real scene coordinates at the scale of the level that made the surface
    vec3 roomId=floor(pos*sc*.5);
    bay=(roomId*2.+1.)/sc;
    bayHash=h11(dot(roomId,vec3(1.71,9.37,4.13))+ab*1.7);
    bayStyle=fract(bayHash*vec3(3.7,11.1,27.3));
    nave=vec3(step(.5,kd),0.,1.-step(.5,kd));
    an=abs(nn);
    vec3 q3=pos*sc*3.;
    suv=mix(mix(q3.xy,q3.xz,float(an.y>an.z)),q3.yz,float(an.x>max(an.y,an.z)));
    pxs=foot*sc*3./max(abs(dot(nn,rd)),.25);
    jq=mod(suv+1.,2.)-1.;jr=length(jq);
    jflat=smoothstep(.96,.995,max(an.x,max(an.y,an.z)));
    // (8 Dec) the lit recesses and the gilded rib bands were flat fills of one colour (the big plain blobs in the old frames): now they are
    // leaded glass and gilt tesserae, a
    // lattice of diamond quarries about 14 pixels across (the finer course fading in as they grow), each quarry its own brightness,
    // black leads about 1.5 px between
    { float qL=log(2./max(pxs,1e-5)/14.)*.910239,qn=max(floor(qL),0.),qf=qL<0.?0.:smoothstep(.15,.85,fract(qL)),qk=pow(3.,qn);
      vec2 g1=suv*.5*qk,d1=vec2(g1.x+g1.y,g1.x-g1.y),d3=d1*3.,f1=abs(fract(d1)-.5),f3=abs(fract(d3)-.5);
      float qp=pxs*.5*qk*1.4142,e1=(.5-max(f1.x,f1.y))/qp,e3=(.5-max(f3.x,f3.y))/(qp*3.);
      float b1=.35+.65*h21(floor(d1)+ab*5.),b3=.35+.65*h21(floor(d3)+ab*5.+3.1);
      winQ=mix(b1*smoothstep(.6,1.5,e1),min(b3,b1+.3)*smoothstep(.6,1.5,e3)*smoothstep(.6,1.5,e1),qf); }
    trimS*=.25+.75*winQ;
    jw=smoothstep(jrad+.035+pxs,jrad+.035-pxs,jr)*smoothstep(.1,.035,pxs)*jflat;
    jh=h21(floor((suv+1.)*.5)+ab*7.);
    jw*=step(.4,jh)*(1.-br);
    // polished obsidian floors mirror the seams and the elves' light
    rf=smoothstep(.8,.97,nn.y)*(.3+.6*pow(max(1.-head,0.),4.))*(1.-jw)*(1.-br);   // (pass 25 Nov) the bridges' glass is not polished floor: no mirror wash over it
    // Marquetry: the existing star has a gilt outline, an inset strand and a small four-petal rosette.
    // Enamel shows between the strands, and the joints and corner tesserae still mark the panel.
    { // (pass 25 Nov) every section re-tiles the marquetry: the new palette brings its own panel size (one of three)
      float lk=clamp(log(.03*(1.+.75*panelSize)/max(pxs,1e-5))*.91024,0.,5.),m0=floor(lk),mf=smoothstep(.15,.85,lk-m0),mq=jflat*(1.-ARW)*(1.-smoothstep(1.4,2.3,lr))*(1.-.6*fineStone)*(1.-br);
      float sA=0.,gA=0.,tA=0.;
      float baseScale=pow(3.,m0),openPhase=clamp(uBeat*1.8-fract(t/sig*.35)*.8,0.,1.);
      for(int j=ELF0;j<2;j++){
        float k=baseScale*(1.+2.*float(j)),px=pxs*k,fz=smoothstep(.09,.04,px)*mix(1.-mf,mf,float(j))*mq;
        // Neither course can show on bridges, curved faces, or subpixel panels.
        if(fz==0.)continue;
        vec2 qk=suv*k+1.,q=mod(qk,2.)-1.,ja=abs(q);float r=length(q),th=h21(floor(qk*.5)+ab*7.+k);
        float s8=min(max(ja.x,ja.y),(ja.x+ja.y)*.70711)-.46,cd=(2.-ja.x-ja.y)*.70711-.15,gv=1.-max(ja.x,ja.y);
        vec2 petal=ja-vec2(.059,.047);
        // Keep the petal ring in squared distance. Its width is converted at the ring radius.
        float rosette=abs(dot(petal,petal)-.003844)*8.064516;
        vec2 lines=smoothstep(vec2(.020)+px,vec2(.006),
          vec2(min(abs(s8+.074),rosette),min(abs(s8),1.36*abs(r-.2))));
        sA+=fz*lines.x;
        gA+=fz*smoothstep(.035+px,.012,gv);tA+=fz*(th-.5);
        mqL+=fz*max(lines.y,.62*lines.x);
        // (v25) the rose opens: a ring runs out from the hub (r .2) to the star's points (r .46) through the beat; panels farther down the
        // nave open later
        float sIn=smoothstep(px,-px,max(s8,.2-r));
        mqO+=fz*sIn*smoothstep(.012+px,.002,abs(r-.2-.3*openPhase))*(1.-openPhase);
        float cm=fz*smoothstep(px,-px,cd);mqC+=cm;
        mqT+=cm*mix(gAccC,gGlassC,step(.5,fract(th*7.7)))*(1.+1.5*uHat*step(.45,fract(th*3.3))+1.1*uB2.y*uDose+.7*uO2.y);
#if HD>=1
        // (v20b) ROSE WINDOWS. Every block of three by three panels may hold a leaded rose: a gold hub, eight inner and eight outer panes in the
        // palette's three pure colours, black leads between them. On walls they are the windows the night cathedral is lit by, on floors the light
        // they throw. Each pane burns steadily and plays its own band of the spectrum on top.
        { vec2 qw=suv*k/3.+1.,w2=mod(qw,2.)-1.;float wr=length(w2),wp=px/3.,wh=h21(floor(qw*.5)+ab*3.+k*.37);
          float ring=step(.5,wr),af=atan(w2.y,w2.x)/TAU*8.+.5*ring,pi2=floor(af),pf=.5-abs(fract(af)-.5);
          float lead=min(min(abs(wr-.2),abs(wr-.5)),min(abs(wr-.82),pf*.785*wr+step(wr,.2)));
          float on=fz*step(.34,wh)*smoothstep(.85+wp,.85-wp,wr),pane=smoothstep(.016+.4*wp,.022+1.6*wp,lead);
          float ci=mod(pi2+ring+floor(wh*9.),3.),bn=spec(fract((pi2+ring*8.)/16.+wh)*.8+.1);
          vec3 pc=wr<.2?gGoldC:(ci<.5?gAccC:(ci<1.5?gGlassC:gGoldC));
          // Native and up: every pane of a rose is leaded into quarries, each a shade of its own, and the hub carries a ring of eight pips
          { float f2=smoothstep(.03,.01,wp);vec2 rq=vec2(af*2.+wr*13.,af*2.-wr*13.);
            pane*=1.-.5*f2*step(.2,wr)*smoothstep(.09+wp*14.,.03,min(abs(fract(rq.x)-.5),abs(fract(rq.y)-.5)));
            pane*=1.+.5*f2*(h21(floor(rq)+wh*9.)-.5);
            pane*=1.-.6*f2*smoothstep(.035+wp,.02,length(vec2(wr-.12,(fract(af)-.5)*.785*wr))); }
          rsC+=on*pane*pc*(.5+.5*smoothstep(.2,.8,wr)+1.5*bn*bn*uDose+.6*uKick*step(wr,.2)+1.6*uHit*step(.5,fract(wh*5.)));rsI+=on*(1.-pane); }
#endif
#if HD>=1
        // Native and up: a second, finer order inside each star (a ring of sixteen darts) and a beaded joint
        { float fl2=smoothstep(.05,.018,px)*fz,a16=abs(fract(atan(q.y,q.x)*8./PI)-.5)*2.,dr=abs(r-.3)-.05*(1.-a16);
          dA+=fl2*sIn*smoothstep(px,-px,dr);
          mqL+=.6*fl2*sIn*smoothstep(.008+px,.002,abs(dr));
          gA+=.5*fl2*step(gv,.07)*step(.5,fract((ja.x>ja.y?q.y:q.x)*12.));
          // (v20b) the painted ground of every panel is diapered: a lozenge lattice in ink with a pip of light in each lozenge
          { vec2 dq=vec2(q.x+q.y,q.x-q.y)*4.,df=abs(fract(dq)-.5);float dg=fl2*(1.-sIn)*step(.1,gv);
            diL+=dg*smoothstep(.44-px*5.,.48,max(df.x,df.y));diP+=dg*smoothstep(.13+px*4.,.07,length(df)); } }
#endif
      }
      // The inset strands take the lighter stone. The joints keep their carved shadow.
      stone=mix(stone,stone*2.+gGlassC*.021,sA);sAm=sA;tAm=tA;gAm=max(min(gA,1.),min(rsI,1.));
      stone*=(1.+.5*tA)*(1.-.55*min(gA,1.))*(1.-.7*min(rsI,1.));
#if HD>=1
      stone*=1.-.45*min(dA,1.);
#endif
    }
    // (light visibility at extreme detail was dropped: its de() expansion paid for the bridges of the great halls)
  }
  if(surface){
    float floorFace=smoothstep(.5,.9,nn.y),vaultFace=smoothstep(.15,.7,-nn.y);
    // Enamel in shadow. Floors carry less diffuse colour than walls, and ribs catch more of the lamps.
    stone=mix(stone,gGlassC*.035+stone*.48,wCr);
    stone*=mix(1.-.37*floorFace-.17*vaultFace,1.25,trimS);
    col=stone*(.21+.12*quiet)*(.25+.75*oc);
    // workshop: warm forge light pools on the floors; garden: a soft glow of moss light
    col+=(gGoldC*.028*wWk+mix(gAccC,gGlassC,.5)*.034*wGd)*floorFace*oc;
    // the great halls are lit from above: glass-coloured skylight down the shafts falls on the upward faces and
    // a dim accent bounce on the walls, so the colossal spaces read as volumes and not as a black void
    col+=vast*gGlassC*(.009+.028*floorFace*shv)*(.35+.65*oc)*(.6+.4*uB1.x);
    if(vast>.02){
      // the vaults overhead glow like gilded domes, a mosaic of tiles breathing with the sub
      float dn=smoothstep(-.15,-.75,nn.y),tl=min(abs(fract(suv.x*.5)-.5),abs(fract(suv.y*.5)-.5));
      float tile=mix(1.,.45+.55*smoothstep(pxs*.5,pxs*1.5,tl-.02),smoothstep(.25,.08,pxs));
      col+=vast*mix(gGoldC,gGlassC,.3)*dn*tile*(.020+.13*uB1.x+.18*uO1.x)*(.35+.65*oc);
      // the deep openings of the colossal walls are lit galleries: thousands of small warm lights
      col+=vast*gAccC*innerS*smoothstep(.5,.12,oc)*(.11+.59*uB1.z+.5*uO1.z)*mix(1.,.35,smoothstep(.04,.012,pxs));   // (8 Dec) dimmer when near: the leaded windows carry it
    }
    // the elf workshop is lit by warm forge light
    vec3 lampColour=mix(mix(vec3(1.),skyC,.35),mix(gGoldC,vec3(1.),.2),.85*wWk);
    // the lantern follows the level and the sub; it dims through a build so the lines carry the tension
    // v12: the snare flares the lantern down the path
    float lampEnergy=(.30+.14*quiet*(1.-vast)+1.05*uLevel+2.3*uSub*uSub*uDose+.7*uB1.x+.6*uBass*uDose+1.35*uHit+1.4*uKick)*(1.-.4*uBuild);
    // the lantern throws its light down the path: walls brushing past the camera stay dim, the corridor ahead glows
    float lampAtt=(.2+.8*smoothstep(.2*sig,1.2*sig,lampDist))/(1.+lampDist*lampDist/(sig*sig*2.))*(.2+.8*smoothstep(.3,.85,dot(-lampDir,ww)));
#if HD>=1
    lampAtt*=mix(.18,1.,shRes);
#endif
    vec3 rfl=reflect(rd,nn);
    float lampSpec=pow(max(dot(rfl,lampDir),0.),28.);
    // gilded trim is metal: little diffuse, a broad gold sheen
    float metal=trimS*(1.-fineStone);
    col+=lampColour*lampEnergy/(1.+.3*lampEnergy)*lampAtt*1.15*(stone*lampDif*1.9+lampSpec*.10*specHierarchy+gGoldC*gGoldC*metal*(pow(max(dot(rfl,lampDir),0.),8.)*.6+.22*pow(1.-head,3.)));
    // lit windows: the recesses deep inside the great walls glow in the glass colour, breathing with the mids
    float winGlow=innerS*smoothstep(.6,1.3,lr)*(1.-smoothstep(1.7,2.3,lr))*smoothstep(.8,.35,oc);
    winGlow*=winQ;
    col+=mix(gGlassC,gAccC,.25)*winGlow*(.12+.3*uHigh);
    // daylight falling down the oculi pools on the floors beneath them
    col+=skyC*.25*smoothstep(0.,1.,nn.y)*shv*oc*(.3+beam)*(1.-.8*smoothstep(-1.5,-2.5,lv));
    // the elves light the stone
    for(int i=ELF0;i<6;i++){
      vec3 E=elfPos(i),L=E-pos;float ld2=dot(L,L);
      if(ld2>576.)continue;
      float ld=sqrt(max(ld2,1e-12)),es=elfR(i)*19.4;   // (8 Dec) the halved elves keep their old reach of light
      float att=elfFade(i)*smoothstep(576.,324.,ld2)/(1.+ld2/(es*es*.05));
      float dif=max(dot(nn,L/ld),0.);
      float spc=pow(max(dot(rfl,L/ld),0.),40.);
      {float eh=dot(L,nn),el=length(L-nn*eh),eR=es*.1;col*=1.-.6*elfFade(i)*smoothstep(eR*1.25,eR*.3,el)*smoothstep(eR*6.,eR*.7,eh)*step(0.,eh);}
      col+=elfC(elfCharacter(i))*(dif*.65+spc*1.2*specHierarchy)*att*(.5+.35*uHit);
    }
    // coloured lamps reflect partly in their own colour (a polished, slightly neutral stone)
    vec3 stoneN=mix(stone,vec3(max(stone.r,max(stone.g,stone.b))*.8),.5);
#if HD>=1
    for(int lamp=ELF0;lamp<ELLAMP;lamp++){
      float li=float(lamp)-.5*float(ELLAMP-1);
#else
    for(int lamp=ELF0;lamp<3;lamp++){
      float li=float(lamp)-1.;
#endif
      vec3 source=bay+(vec3(0.,.38,0.)+nave*li*2.)/sc;
      vec3 toL=source-pos;float ld=max(length(toL),1e-6);vec3 L=toL/ld;
      float att=1./(1.+ld*ld*sc*sc*8.);
#if HD>=1
      att*=mix(.22,1.,shA[lamp]);
#endif
      float dif=max(dot(nn,L),0.);
      float band=spec(clamp((lr+1.)/6.+.12*float(lamp),0.,1.));
      // only some bays are lit (a hash per lamp), so the vaults fall into pools of light and deep shadow;
      // the low-mids swell the pools
      float lh=h11(dot(floor(source*sc+.5),vec3(1.71,9.37,4.13))+ab*3.1);
      float energy=(.14+.14*quiet*(1.-vast)+.6*uLevel+1.6*band*band*uDose+.3*uB1.z+.35*min(uDrop,1.)+.9*uKick)*(1.-.7*fineStone)*smoothstep(.22,.53,lh);
      energy*=1./(1.+.4*energy);vec3 lc=mix(mix(gAccC,gGlassC,step(.5,1.-abs(float(lamp)-1.))),gGoldC,.45+.35*step(.62,lh));   // (pass 25 Nov) warm lamps: two jewel lights no longer sum to a violet cast on the stone
      float glossy=pow(max(dot(rfl,L),0.),32.);
      col+=lc*att*energy*(stoneN*dif*4.2+glossy*.22*specHierarchy)+gGoldC*gGoldC*mix(lc,vec3(1.),.5)*att*energy*metal*sqrt(glossy)*1.4;
      // crystal grotto: the stone is dark glass, every lamp leaves a sharp glassy highlight
      col+=wCr*lc*att*energy*pow(max(dot(rfl,L),0.),12.)*.8;
    }
    // a thin ring of glass-coloured light runs down the nave on every beat (the bass sets its strength)
    float rv=t/sig-1.2-uBeat*9.,ringL=exp(-rv*rv*90.)*(1.-.7*uBeat)*smoothstep(0.,.12,uBeat);
    col+=mix(gGlassC,vec3(1.),.15)*ringL*(.03+.2*uKick+.15*uB1.y+.12*min(uDrop,1.))*(.3+.7*head)*(1.-.6*fineStone);
    // Existing marquetry takes more colour in quiet passages. Its joints and leads keep their depth.
    {
      float hb=bayHash;
      float bayRead=smoothstep(4.,12.,2./(sc*foot)),shade=(.48+.52*oc)*(1.-.77*gAm);
      vec3 panel=mix(stoneH,mix(gGlassC,gAccC,step(0.,tAm)),.13+.22*abs(tAm));
      float value=(.013+.014*hb)*(1.-.45*floorFace-.2*vaultFace)*(1.-.65*vast);
      vec4 band=vec4(uB1.x,max(uB1.z,uB1.w),uB1.y,max(uB2.x,uB2.y));
      vec4 strike=vec4(1.2*uKick,.6*uO1.z,1.3*uKick,1.1*uHat);
      vec4 bins=vec4(1.,step(.4,hb),step(.6,hb),step(.8,hb));
      bins.xyz-=bins.yzw;
      float pulse=.4*min(dot(band,bins)*uDose,1.)+min(dot(strike,bins)+2.2*uHit*step(.5,fract(hb*13.)),1.6);
#if HD>=1
      shade*=(1.-.5*min(diL,1.))*(1.+.55*min(diP,1.));
#endif
      col+=panel*shade*bayRead*(value*(.72+quiet)+sAm*(.025+.029*quiet+.075*pulse))*(1.-.5*wVt);
      col+=mix(gGoldC,gAccC,step(.5,fract(dot(pos,vec3(1.))*sc*13.5)))*trimS*(.037+.3*uHat)*(.3+.7*oc);
      // The bass rolls down the nave through lit panels, and the kick picks out the landing of that wave.
      // Leave the glazed joints between panels in shadow through the pulse.
      float litPanel=bayRead*shade*(.25+.75*max(sAm,trimS))*(.35+.65*head);
      vec3 bounce=mix(gGlassC,gAccC,step(.5,hb));
      col+=bounce*litPanel*(.29*quiet*pulse+.14*uSub*uBass+.25*uKick*(.3+.7*ringL)+.10*uHit);
    }
    col*=1.-.25*wCr;
    // Roll off diffuse light by its strongest channel so red and blue stone cannot overpower the inlays.
    float shoulder=.23+.10*uKick+.06*uHit;
    col*=shoulder/(shoulder+max(col.r,max(col.g,col.b)));
    // (pass 25 Nov) THE WINDOWS FLARE WITH THE MIDS: the lit recesses deep in the great walls open in their glass colour with the mids,
    // and on the snare every other bay's windows flash. Added after the roll-off so the music's light is not squeezed flat.
    col+=mix(gGlassC,gAccC,.3*step(.5,fract(bayHash*3.1)))*winGlow*(1.55*uMid*uDose+.76*uB1.w*uDose+.9*max(uB1.z+uB1.w-.7,0.)+1.1*uHit*step(.5,fract(bayHash*7.3)));
    // In quiet passages the painted bays carry the light. Their joints keep a dark glaze.
    float hush=quiet*paint;
    float glazeBay=bayHash;
    vec3 glaze=mix(mix(stoneH,gAccC,.35),mix(gGlassC,gGoldC,.23),.25+.55*glazeBay);
    col+=glaze*hush*(.12+.10*glazeBay+.10*sAm)*(.58+.42*oc)*(1.-.57*gAm)
      *(.77+.23*head)*(1.-.30*floorFace-.18*vaultFace);
    col+=rsC*.24*(.25+.75*oc)*(1.-wGd*.6);
    float presence=max(uB2.x+uB2.y-.24,0.);
    col+=skyC*(jw*.34+innerS*shv*.17+min(mqC,1.)*.46+.20*winGlow+.34*max(sAm,mqL))*presence;
    float grazing=pow(1.-abs(dot(nn,rd)),2.);
    float recess=clamp(.7-.58*oc,0.,.65);
    // The ground follows the real stone relief: light on lamp-facing planes and the arrises,
    // with occlusion holding the niches, floor joints and the underside of the vault in shadow.
    float exposed=oc*(.48+.52*oc)*(1.-.68*floorFace-.29*vaultFace)*(1.-.56*hush);
    float arris=crease*(.5+.5*grazing);
    col+=(stoneH*(.044+.039*lampDif*lampAtt+.055*arris)+skyC*arris*(.045*presence+.055*uHit))*exposed;
    // (9 Dec) THE HIGHS SPARKLE ON THE EDGES: every arris of the stone carries small gold and glass glints that twinkle in place (each its
    // own slow phase, no flicker) and strike with the high band and the air
    { vec2 gc=floor(suv*1.5+ab*3.);float gh=h21(gc),tw=.5+.5*sin(uMT*4.+gh*40.);
      col+=mix(gGoldC,mix(gGlassC,vec3(1.),.3),step(.6,gh))*arris*step(.8,gh)*tw*(.03+.45*uHigh*uDose+.4*max(uB2.z+uB2.w-.5,0.)+.4*uO2.z+.9*uHat)*(.4+.6*oc); }
    col*=1.-.25*recess;
    col+=mix(gStoneC,gGlassC,.38)*grazing*(.011+.32*uB1.w+.075*uB1.z)*(1.-recess)*(1.-.37*wGd*vast);
#if HD>=1
    // Chisel hatching crosses the pale side of each stone along its length.
    float cutPhase=dot(pos,vec3(1.6,.55,1.2))*sc*18.;
    float chisel=smoothstep(.52,.93,cos(cutPhase+1.2*sin(pos.y*sc*5.)));
    col*=1.-chisel*.21*(1.-recess)*smoothstep(.5,2.5,uDetail)*(1.-smoothstep(.012,.09,sc*foot))*(1.-br);
#endif
    // (pass 25 Nov) THE BRIDGES (the owner's "plus signs"). A cross of bridges spans every great shaft; from above it is a plus. Their carving
    // used to be drawn at one fixed size, a chain of hairlines one deck-width apart, so a near bridge was a big plain plate of stone with thin
    // edging next to the fine ornament everywhere else. Now the deck, the underside and the sides are paved with leaded stained glass that is
    // self-similar like the temple: every panel holds a jewel figure (quatrefoil, star or lozenge) in deep enamel with black leads and a gold
    // bead, and the ground round the figure is paved again with panels a third the size, down to a few pixels. Whatever the distance or zoom,
    // the panels on screen are 8 to 90 pixels across, like the marquetry round them. Music: the beat's pulse runs out along the arms lighting
    // the enamel, the bass glows in the big panels, the hats strike the beads, the snare flashes alternate figures.
    if(br>.5){
      vec3 bv=mod(pos*sc,2.)-1.;float bpx=foot*sc/max(abs(dot(nn,rd)),.2);
      float ra=max(abs(bv.x),abs(bv.z)),yb=bv.y+.355,isX=step(ra,.04);
      float fU=smoothstep(.45,.75,-nn.y),fS=clamp(1.-smoothstep(.45,.75,nn.y)-fU,0.,1.),isS=step(.5,fS);
      float bL=dot(col,vec3(.2126,.7152,.0722)),lit=.35+3.2*bL;
      float run=exp(-6.*fract(ra*2.5-uBeat))*smoothstep(0.,.1,uBeat);
      // face coordinates: across the arm (0 .. width) and along it; the crossing square is paved in its own grid
      float acr=mix(mix(bv.z,bv.x,step(abs(bv.x),abs(bv.z))),yb,isS),hw=mix(.04,.022,isS);
      vec2 fc=mix(vec2(acr+hw,ra),bv.xz+.04,isX*(1.-isS));
      vec3 ground=col*.3+gStoneC*.02+mix(gGlassC,gAccC,.5)*.03,bc=ground;float cover=1.,pAcc=0.;
      // (10 Dec) the ground between the figures is deep ink, not the lit stone (whose coarse blocks of light showed through as a pale
      // chequer where a large figure's lead faded)
      // (10 Dec) THE LOW-RES PLUS. The coarsest course was fixed at .08 (one panel across the deck) and the finer courses paved only the
      // ground round each figure, so near the camera a figure was one flat pane 200 to 2000 px wide with a soft radial glow and a soft bead:
      // a magnified texture next to the footprint-sized ornament of the walls. Now the coarsest course follows the pixel footprint (its panels
      // stay under about 700 px; a course that grows past about 550 px fades into the next), every finer course also paves INSIDE the figures in a
      // shade of their own glass (a big medallion is itself leaded into smaller jewels, down to about 5 to 9 px), the enamel is cut into
      // flat facets with crisp edges and the bead is a set stone with a spark.
      float bLv=max(0.,log(.08/(bpx*250.))*.910239),bN=floor(bLv),bFo=smoothstep(.7,.95,fract(bLv));
      // edges are smoothed over the mean of the two footprints of a tilted face, not the long one (that blurred a bridge seen at a slant)
      // gFt already allows a 1.25 pixel footprint. A shorter filter on the
      // cut edges keeps the small nested stones separate, even on a slope.
      float bpe=.72*foot*sc/max(sqrt(abs(dot(nn,rd))),.45);
      float P=.08*pow(3.,-bN),pIn=0.;vec3 pEn=gGlassC;
      for(int o=ELF0;o<5;o++){
        float fo=float(o),pq=bpx/P,pe=bpe/P,vR=smoothstep(.2,.09,pq),v0=vR*(1.-bFo*step(fo,.5)),vis=v0*cover;
        if(vR*cover<.004)break;   // (a top course that has faded out must not end the paving: that left a pale band of bare stone)
        vec2 g=fc/P,id=floor(g),q=fract(g)-.5,aq=abs(q);
        float h=h21(id+(fo+bN)*17.31+floor(ab*3.)*5.),kind=floor(h*3.);
        float sq=max(aq.x,aq.y),dm=(aq.x+aq.y)*.70711;
        // the figure: a quatrefoil, an eight-point star or a lozenge
        vec2 pf=vec2(max(aq.x,aq.y),min(aq.x,aq.y));
        float qfl=min(length(pf-vec2(.17,0.))-.15,sq-.13);
        float st8=min(max(sq,dm*1.08)-.30,max(sq*1.25,dm)-.30);
        float fig=mix(mix(qfl,st8,step(.5,kind)),(aq.x+aq.y)-.38,step(1.5,kind));
        // inside a larger figure the finer course draws only its figures' outlines (no panel grid), thinner and in a deep shade of that glass
        float lw2=mix(.030,.019,pIn)+.6*pe,inF=smoothstep(pe,-pe,fig);
        float lead=max(1.-smoothstep(lw2-pe,lw2+pe,abs(fig)),(1.-smoothstep(lw2-pe,lw2+pe,.5-sq))*(1.-pIn));
        // enamel: its own jewel colour, or inside a larger figure a shade of that figure's glass (so the big medallion still reads)
        float hc=fract(h*7.13+(fo+bN)*.37);   // same enamel when this course becomes the coarsest
        vec3 en=mix(mix(gGlassC,gAccC,step(.34,hc)),mix(gGoldC,gGlassC,.35),step(.67,hc));
        en=mix(en,pEn*(.7+.6*fract(h*3.7)),.7*pIn);
        // the enamel is cut like a gem: sixteen flat facets (quadrant, octant, inner and outer ring), each its own light, edges 1 px wide
        float sx=smoothstep(-pe,pe,q.x)*2.-1.,sy=smoothstep(-pe,pe,q.y)*2.-1.,so=smoothstep(-pe,pe,aq.x-aq.y)*2.-1.,rg=smoothstep(-pe,pe,max(sq,dm)-.2)*2.-1.;
        float heart=clamp(.56+.17*sx-.12*sy+.1*so*sx*sy-.17*rg,0.,1.);
        float onRun=run*(.35+uKick);
        vec3 glass=en*(lit*(.05+.12*heart)+.10+.12*heart+.26*heart*(onRun+.45*uB1.x*uDose*step(fo,.5)+.9*uHit*step(.6,fract(h*5.3))))*(1.+.25*pIn);
        float bR=length(q),bead=1.-smoothstep(.075-pe,.075+pe,bR);
        vec3 beadC=gGoldC*(.06+.5*bL+1.6*uHat*step(.5,fract(h*11.7)));
        // a bead big enough to see is a gold collet round a cut stone of another glass, with a spark that the hats strike
        float gem=(1.-smoothstep(.05-pe,.05+pe,bR))*smoothstep(.045,.02,pq),spk=1.-smoothstep(.013-pe,.013+pe,length(q-vec2(-.017,.017)));
        beadC=mix(beadC,mix(gAccC,gGlassC,step(.5,fract(h*5.1)))*(.12+.3*lit*(.6+.4*sx*sy))+gGoldC*spk*(.35+1.4*uHat),gem);
        float ld=lead*smoothstep(.16,.06,pq);
        vec3 here=mix(mix(ground,glass,inF),mix(vec3(.004,.003,.006),pEn*.1,pIn),ld*.92);
#if HD>=1
        // Two lips on a wide strip of lead. Keep the groove between them
        // black, and retire the pair before a tilted strip gets too small.
        float relief=smoothstep(.5,2.5,det)*(1.-smoothstep(.007,.021,pq));
        float lip=elfLine(abs(fig)-.57*lw2,.0015+.46*pe,.82*pe);
        vec3 rim=mix(en*.48,gGoldC*gGoldC,inF)*(.14+.16*heart+.12*min(lit,1.));
        here=mix(here,rim,ld*lip*relief*(1.-.45*pIn));
        // The raised setting catches light on its upper left and casts a
        // thin shadow where it meets the gem. Use the existing facet axes.
        float seat=elfLine(bR-.054,.004,pe);
        beadC*=(1.+relief*(.33*(sy-sx)+.18*so*sx*sy)*(1.-gem))*(1.-.76*relief*seat);
#endif
        here=mix(here,beadC,bead*inF);
        bc=mix(bc,here,vis);
        pAcc+=vis;
        // the next, three-times finer course paves the ground round this figure and (in the figure's own glass) the figure itself, but
        // not across its leads or its bead
        cover*=1.-v0*max(ld,bead*inF);
        pEn=mix(pEn,en,inF*v0);pIn=mix(pIn,1.,inF*v0);
        ground=bc;P/=3.;
      }
      // far away (panels under a few pixels) the deck keeps the mean tone of its glass instead of a flat plate
      bc=mix(col*.5+mix(gGlassC,gAccC,.5)*(.06+.05*lit),bc,min(pAcc,1.));
      // gilt kerbs along both edges of the deck and along the top and foot of the sides
      float kerb=mix(.04-abs(acr),.022-abs(yb),isS),kw=bpx*1.2;
      bc=mix(bc,gGoldC*(.06+.6*bL+.25*run*uKick),(1.-smoothstep(kw*.5,kw*1.5,abs(kerb-.003)))*(1.-isX*(1.-isS)));
      col=bc;
    }
  }
  // (the floor's reflection march was retired in v8: its de() expansion paid for the light of the great halls; the
  // polished floors keep a glossy sheen of the haze and the lamps' highlights)
  if(surface)sg=seamGlowP(d,t,lr0,K,lvS,d2S,sc)*crease;
  sg=mix(sg,gGoldC*dot(sg,vec3(.2126,.7152,.0722))*.9,.75*br)*(1.-.45*br);   // (v25) bridges: gilt, quieter edges
  if(surface){
    // workshop: the great seams are conduits, energy runs along them in dashes that tick with the beat
    vec3 cw=pos/sig;float dash=step(.45,fract(dot(cw,nave)*.8+cw.y*.37-beats*.25-.25*smoothstep(0.,.3,uBeat)));
    sg*=mix(1.,.25+1.5*dash,wWk*(1.-smoothstep(.5,2.,lr)));
    col+=sg; // intrinsic seam emission is independent of ambient occlusion
    // (v25) THE ARCHES LIGHT IN PROCESSION. Hairline mouldings run along both edges of every transverse rib. They count the bar: on the first
    // beat the mouldings of the first arches ahead of the explorer light, on the second the next ones, and so on down the nave; the kick sets
    // how hard. The snare lights every other rib's mouldings, a different half on every bar. Lines only: the broad stone of the ribs stays deep.
    { float rT=t/sig*1.1*clamp(uZoom,.3,1.),rStep=step(abs(floor(rT)-floor(uBar*4.)-1.),.5)*exp(-2.6*uBeat);
      float rPar=step(.5,fract(floor(dot(pos,nave)*sc/.355+.5)*.5+floor(gBt*.25)*.5)),rm=gRibL*(1.-.6*fineStone)*smoothstep(-1.5,-.3,lr)*(1.-wVt);
      col+=mix(gGoldC,gAccC,rPar)*rm*(.12+1.2*uB1.x*uDose+1.*uBass*uDose+rStep*(.6+2.6*uKick)+1.1*uHit*rPar)*(.4+.6*oc); }
    col+=mix(gGlassC,gAccC,step(0.,tAm))*min(mqO,1.)*(.25+2.6*uKick+.8*uO1.x)*(.3+.7*oc)*(1.-wGd*.6);
    // v14: one polar angle of the inlay coordinates serves the garden flowers, the seal runes and the cog teeth
    float jAng=atan(jq.y,jq.x);
    float medR=.64,medT=mix(.7,.4,wWk);
    // engraved gold seals on some jewel nodes of the flat walls and floors (in the workshop: turning cogs, more of them)
    float sealSel=jflat*step(medT,fract(jh*5.31))*smoothstep(.11,.04,pxs)*(1.-br);
    float medM=smoothstep(medR+pxs,medR-pxs,jr)*sealSel;
    float lumC=dot(col,vec3(.2126,.7152,.0722));
    // (v20) the marquetry's gilt hairlines are ink in the gilding's colour (never added light); the corner tesserae are small lights for the highs
    col=mix(col,gGoldC*(.05+.55*lumC+.2*oc),mqL*.55*(1.-wGd*.6));
    col=mix(col,mqT/max(mqC,1e-3)*(.07+.5*lumC),min(mqC,1.)*.8);
    // (v25) the stars no longer flood with the kick: their outlines light in turn as the beat's pulse runs down the nave, the fill only tints
    float mqW=t/sig-1.2-uBeat*9.,mqCh=exp(-mqW*mqW*3.)*smoothstep(0.,.12,uBeat)*(1.-.5*uBeat);
    col+=(mix(gAccC,gGlassC,step(0.,tAm))*(sAm*(.1*uKick+.05*uB1.x*uDose)+min(mqL,1.)*mqCh*(.5+1.3*uKick))+gGoldC*min(mqL,1.)*(1.98*uHit+5.*max(uHat,gHG)+.5*max(uB2.z+uB2.w-.5,0.)*step(0.,tAm)+.9*uMid*uDose*step(tAm,0.)))*(.3+.7*oc)*(1.-wGd*.6);
    vec3 frieze=vec3(0.);
    float workPx=pxs/3.;
    if(workPx<.125&&lr<2.4&&br<.5){
      vec2 course=mod(suv/3.+1.,2.)-1.;
      float flatFace=step(max(an.x,an.z),an.y);
      vec4 ornament=elfInlay(course,workPx,bayStyle,flatFace,trimS,frieze);
      float inkRead=smoothstep(.11,.034,workPx)*smoothstep(2.4,1.1,lr)*(1.-.62*gAm);
      float faceShade=.43+.57*oc;
      vec3 inlay=mix(gGoldC,gAccC,.69*step(.50,bayStyle.x));
      vec3 glass=mix(gGlassC,gGoldC,.45*step(.77,bayStyle.z));
      float lead=ornament.x*inkRead;
      float band=ornament.y*inkRead*smoothstep(.050,.012,workPx);
      col=mix(col,col*.56,ornament.z*inkRead*.27);
      col+=faceShade*(inlay*lead*(.075+.41*uB1.x*uDose+mqCh*(.23+.8*uKick))
        +glass*band*(.145+1.2*uHat+.33*uB2.y*uDose+.32*uHit));
      col+=glass*ornament.w*inkRead*(.050+.6*uHat+.24*uB2.w)*faceShade;
      frieze.z*=inkRead*smoothstep(.033,.009,workPx);
    }
    // jewel inlays on the nodes that stay solid at every finer level: cabochons with a gold bezel
    vec3 jc=mix(gGlassC,gAccC,step(.5,fract(jh*3.7)));
    float core=smoothstep(jrad+pxs,jrad-pxs,jr);
    float dome=sqrt(max(1.-jr*jr/(jrad*jrad),0.));
    vec2 hl=jq-vec2(-.035,.04);
    float jbr=(.15+.85*dome)*(.25+1.6*spec(.15+jh*.75)*uDose+1.2*uHat*step(.6,jh)+.8*uB2.w+1.6*uKick*step(.5,fract(jh*2.+floor(gBt)*.5)))+2.5*smoothstep(.035,.0,length(hl));
    vec3 bez=gGoldC*.3*(.3+.7*head);
    col=mix(col,JWK*mix(bez,jc*jbr*1.5,core),jw*(1.-wGd));
    // garden of light: the nodes bloom into five-petalled flowers that open with the mids, joined by swaying vines
    if(wGd>.01){
      float fa=jAng,open=.75+.45*uB1.w;
      float pr=jr-(.14+.26*open*pow(abs(cos(fa*2.5+jh*6.)),.6));
      float pet=smoothstep(pxs,-pxs,pr)*jflat*step(.12,jh)*smoothstep(.16,.06,pxs);
      vec3 fc=mix(gAccC,gGlassC,smoothstep(.0,.35,jr))*(1.+1.4*uB1.w+.8*uO1.w);
      fc=mix(fc*(.6+.6*smoothstep(.0,.35,jr)),vec3(1.,.95,.8)*2.,smoothstep(.07+pxs,.07-pxs,jr));
      col=mix(col,fc,pet*wGd);
      // curtains of light: luminous strands hang down the walls in rows, leaves alternating along them (filled almonds
      // with a lighter midrib and an ink rim), drops of light sliding down them; they sway with the mids. On far walls
      // the curtains melt into their mean glow instead of fizzing.
      float wallF=1.-smoothstep(.45,.75,abs(nn.y));
      float gk=9./(sig*1.05);vec2 vq=vec2(an.x>an.z?pos.z:pos.x,pos.y)*gk;
      float vpx=foot*gk/max(abs(dot(nn,rd)),.25),si=floor(vq.x),sh=h11(si*3.71+floor(vq.y*.07)*1.3);
      float lx=fract(vq.x)-.5-.07*sin(vq.y*.8+uTime*1.2+sh*6.)*(1.+.6*uB1.w);
      float yi=floor(vq.y*2.6),sd=lx>0.?1.:-1.,lh=h11(yi*1.31+si*7.7+sd);
      float hang=step(.1,sh)*step(.12,fract(vq.y*.06+sh*3.1));
      vec2 lv0=vec2(lx-sd*.15,vq.y-(yi+.5)/2.6),lp=vec2(.66*lv0.x-sd*.751*lv0.y,sd*.751*lv0.x+.66*lv0.y);
      const float ew=.2,eh=.08;
      float ld=max(length(lp+vec2(0.,.2088)),length(lp-vec2(0.,.2088)))-.2888;
      float lm=smoothstep(vpx,-vpx,ld)*step(.06,lh)*hang;
      float rim=smoothstep(vpx*1.6,vpx*.4,abs(ld+vpx*.6));
      float rib=smoothstep(vpx*1.1,vpx*.2,abs(lp.y))*step(abs(lp.x),ew*.8);
      float dropL=exp(-14.*fract(vq.y*.25+uTime*.55+sh*7.));
      vec3 leafC=mix(gGlassC,gAccC,step(.55,sh)*.85+.1*lh)*(.25+.45*(1.-abs(lp.y)/eh)*smoothstep(-ew,ew*.3,lp.x*sd)+.25*rib)*(.45+.75*uB1.w+.5*uO1.w)*(1.+.8*dropL);
      leafC=mix(leafC,vec3(.008,.012,.01),rim*.8);
      float nearF=smoothstep(.08,.03,vpx),fol=nearF*wGd*(1.-pet)*wallF;
      float stem=smoothstep(vpx*1.2,vpx*.2,abs(lx)-.007)*(1.-lm)*hang*smoothstep(.07,.03,vpx);
      col=mix(col,leafC,lm*fol);
      col+=mix(gGlassC,gGoldC,.35)*stem*fol*(.2+.5*uB1.w+1.4*dropL*(.4+uO1.w));
      col+=gGlassC*.014*(.5+1.2*uB1.w)*(1.-nearF)*wGd*(1.-pet)*wallF*(.4+.6*oc);
    }
    // crystal grotto: facet glints that twinkle with the high band, and finer cells glowing like geodes
    // v14: the glints now exist on the stone of every theme (sparser and weaker outside the grotto), so the high band
    // and the hats are visible all along the journey and not only in one of the five regions
    {
      vec2 gq=suv*2.,gi=floor(gq);float gh=h21(gi+ab*3.);
      vec2 gf=fract(gq)-.5;float star=min(abs(gf.x)+abs(gf.y)*6.,abs(gf.y)+abs(gf.x)*6.);
      float gp=pxs*2.,gsh=smoothstep(.14+gp,.16-gp,star)*smoothstep(.3,.06,gp)*(1.-br);
      float airW=.11+1.05*uHat+.85*max(uB2.z+uB2.w-.9,0.);
      col+=mix(gGlassC,vec3(1.),.4)*(smoothstep(.6,1.,gh)*gsh*(.6+3.*uB2.z*uDose+2.5*uO2.z+3.*uHat)*wCr
        +smoothstep(.82,1.,gh)*gsh*airW*(1.-wCr)+smoothstep(.06,.2,gh)*gsh*(4.*max(uHat,gHG)+1.5*uO2.z)*(1.-wCr))*(.4+.6*head);
      col+=gGlassC*(.06*fineStone+.12*innerS*smoothstep(.5,1.5,lr))*(.4+uB2.y)*wCr*oc;
    }
    vec2 rg=vec2(0.);float rh=0.,rpx=1.,rAmt=0.,rj=0.,rMode=0.;
    if(medM>0.){
      float ra=mod(jAng+PI/8.,PI/4.)-PI/8.;
      rg=(vec2(sin(ra),cos(ra))*jr-vec2(0.,.4))/.13;rh=floor(jh*16.)+ab*5.;rpx=pxs/.13*1.5;rAmt=medM;rMode=1.;
    }
    if(nn.y>.9&&kd<1.5){
      vec3 cv=mod(pos*sc,2.)-1.;
      vec2 fq2=kd<.5?cv.xz:cv.zx;
      float tile=.125,tw=tile/sc/(foot/max(nn.y*abs(rd.y),.15));
      if(abs(fq2.x)<tile*.5&&tw>3.){
        rj=floor((fq2.y+1.)/tile);
        rg=vec2(fq2.x,mod(fq2.y+1.,tile)-tile*.5)/(tile*.5)*1.15;rh=rj+ab*16.;rpx=2.4/tw;rAmt=smoothstep(3.,8.,tw);rMode=2.;
      }
    }
    if(rMode==0.&&frieze.z>.001){
      rg=frieze.xy;rh=floor(suv.x*17.)+floor(bayHash*23.);rpx=max(.040,workPx*32.);rAmt=frieze.z;rMode=3.;
    }
    // seals and rune strips belong to the explorer's own scale: on the colossal walls they would be giant shards
    rAmt*=smoothstep(-1.2,-.4,lr);
    // (pass 25 Nov) and near a wall they would be big flat gold glyphs: a glyph more than about 45 pixels across gives way to the
    // marquetry and inlay, which are chosen by pixel size and keep the wall's ornament at the scale of everything round it
    float rFz=smoothstep(.035,.065,rpx);rAmt*=rFz;
    if(rMode>0.&&rAmt>0.){
      float rn=rune(rg,rh,rpx)*rAmt;
      if(rMode<1.5){
        float fil=max(rn*step(abs(rg.y),1.),smoothstep(pxs*1.5,0.,abs(jr-medR+.035)-.005)*medM*rFz);
        col+=FILK*gGoldC*fil*(.04+.8*lumC+1.1*uHit*uHit+.6*uB2.x*wWk);
      }else if(rMode<2.5){
        float band=spec((rj+.5)/16.);
        col+=mix(gAccC,gGlassC,rj/15.)*rn*(.1+2.8*band*band*band*uDose);
      }else{
        col+=gGoldC*rn*(.095+.45*uHit+.50*uHat)*(.35+.65*oc);
      }
    }
    if(wWk>.01){
      // workshop cogs round the seals: sixteen trapezoid teeth with sloped flanks and rounded roots, drawn as a
      // one-pixel gold outline over a polished body with a rim track and rivets; they tick round with the beat
      float cogM=smoothstep(medR+.14+pxs,medR+.14-pxs,jr)*sealSel*smoothstep(-1.2,-.4,lr)*smoothstep(.006,.012,pxs);
      float can=jAng,ca=can+(beats+smoothstep(0.,.35,uBeat))*PI/8.*(fract(jh*9.1)>.5?1.:-1.);
      float fa=fract(ca/TAU*16.),tr=min(fa-.1,.9-fa)/.22,tp=clamp(tr,0.,1.);
      float kk=step(0.,tr)*step(tr,1.)*.065/.22*16./(TAU*max(jr,.1)),gd=(jr-medR-.05-.065*tp)/sqrt(1.+kk*kk);
      float edge=smoothstep(pxs*1.2,pxs*.2,abs(gd));
      float body=smoothstep(pxs*.6,-pxs*.6,gd)*step(medR+.004,jr);
      // v14: the polished body is a flat dark gold now (the wheel sheen and the rim track were below a pixel of
      // contrast at the cog's one-pixel line weight)
      col=mix(col,gGoldC*gGoldC*(.05+.13*lumC),body*cogM*wWk*.85);
      col+=gGoldC*edge*cogM*wWk*(.18+1.2*lumC+.8*uB2.x+.9*uO1.y);
    }
#if HD>=1
    // v19: engraved filigree on the flat masonry, in the gilding's own colour at limited coverage (ink, never added light), one finer pass from Insane
    if(jflat>.5&&lr>-.4&&br<.5){
      float cf=smoothstep(-.4,.4,lr)*(1.-jw)*(1.-.5*fineStone);
      vec2 ou=mod(suv*1.5+1.,2.)-1.;float opx=pxs*1.5;
      for(int oi=ELF0;oi<(HD>=3?2:1);oi++){
        if(opx>.08)break;
        float ol=orn(ou*1.9+jh*vec2(.3,.7),opx*1.9,jh+float(oi)*.37);
        vec3 inkC=(oi==0?gGoldC:mix(gGlassC,gGoldC,.4))*(.05+.32*oc+.55*lumC+.5*uB2.x*step(.5,fract(jh*2.3)));
        col=mix(col,inkC,ol*cf*(oi==0?.5:.35));
        ou=mod(ou*3.1+.5,2.)-1.;opx*=3.1;
      }
    }
#endif
#if HD>=1
    // v19: the mirror ray's landing point, shaded in light: its stone, its lantern pool and its seams, in the palette's own colours (never white)
    {
      float fres=pow(1.-head,4.),rw=max(rf,(.05+.55*fres)*(1.-.75*fineStone)*(1.-jw)*(1.-.85*br));
      if(rflHit>.5){
        float rt=t+rTH,rft=gFt*rt,rlr=rLvH+lr0,rhd=max(dot(rnH,-rDirH),0.);
        vec3 toL=ro+(uu*.03+vv*.04)*sig-rPosH;float ldL=max(length(toL),1e-6);
        vec3 rc=gStoneC*(.2+.3*rhd)+stoneH*.12*max(dot(rnH,toL/ldL),0.)/(1.+ldL*ldL/(sig*sig*2.))*(.3+1.05*uLevel+1.05*uHit);
        float e2R=rDH-rD2H,seamR=smoothstep(rft*2.,0.,e2R)*(1.-smoothstep(.2,1.2,rlr-1.));
        vec3 sc2=mix(gAccC,gGlassC,.65*smoothstep(.5,2.5,rlr));
        rc+=sc2*seamR*(.9+2.2*spec(clamp((rlr+1.)/6.,0.,1.))*uDose+1.6*uKick+1.4*uHit);
        rc=mix(rc,fogc,1.-exp(-rTH/sig*.25));
        col=mix(col,col*.65+rc,clamp(rw,0.,.75)*(.45+.55*oc));
      }else{
        col+=fogc*rw*.5*oc;
      }
    }
#endif
    col+=(fogc+mix(gGlassC,gAccC,.3)*.018)*rf*oc;
    // aerial perspective: in the great halls distant walls fall back into luminous haze, layer behind layer
    // the recursive vault: dark stone, every surface rimmed in the hue of its level of the recursion
    // and a wave of light washes over one level after the next, inward, every two beats
    // (pass 25 Nov, round 2) THE BUILDING PLAYS THE MUSIC. Each part of the music has its own job across the whole frame, on the
    // architecture's own panels (the jewel lattice of the face), on all of its light (stone, seams, gilt, inlay), the ink between stays dark:
    //  kick  - every panel pops a step brighter, alternate panels taking the accent on alternate beats;
    //  bass  - the floors and the stained glass swell from within (glass light pooling on the floors, the walls' glaze deepening);
    //  mids  - the vaults and the upper walls glow in the accent colour, the lit recesses open;
    //  snare - every other bay flashes in its glass colour (the sparks along the tracery are in the seams and the gilt);
    //  hats  - (further down) the glitter of jewel glints all over the stone.
    // (8 Dec) in a great place the broad faces are calm, dark stone: the music's panels and the glass glow fall back on them and the
    // ornament stays on the edges, ribs and columns, so the size of the space shows at a glance
    float calm=ARW*max(jflat,.85*step(2.5,gPK)*step(gPK,3.5))*(1.-.8*smoothstep(1.,2.2,uZoom));   // (9 Dec) the rotunda's curved faces are calm too; close up the wall's ornament returns
    {
      float floorFace=smoothstep(.5,.9,nn.y),vaultFace=smoothstep(.15,.7,-nn.y);
      // (8 Dec) THE PANELS ARE LEADED GLASS AT ANY DISTANCE. They used to be one size per level of the stone (a near wall or a far colossal
      // face was a few huge flat blocks of glass colour that flashed whole). Now a panel bigger than about 50 pixels is divided in three
      // (and again), the finer course fading in as the camera comes closer, every pane is framed by a black lead about 1.5 px wide and the
      // glass panes carry a leaded lozenge, so the beat's checkerboard is a lattice of small lit panes, never big plain shapes.
      float pL=max(0.,log(2./max(pxs,1e-5)/50.)*.910239),pn=floor(pL),pf=smoothstep(.1,.9,fract(pL)),pk=pow(3.,pn);
      vec2 gA=suv*.5*pk,gB=gA*3.,fA=abs(fract(gA)-.5),fB=abs(fract(gB)-.5);
      float phA=h21(floor(gA)+ab*3.1),phB=h21(floor(gB)+ab*3.1+7.3),ph2=mix(phA,phB,pf);
      float alt=abs(mix(step(.5,phA),step(.5,phB),pf)-mod(floor(gBt),2.));
      float lum=dot(col,vec3(.2126,.7152,.0722)),lit2=(.35+.65*oc)*(1.-.5*wVt);
      float glassP=mix(step(.45,phA),step(.45,phB),pf),snb=step(.4,fract(bayHash*5.7+ph2*.3));
      float paneInk;
      { float ppx=pxs*pk*.5,eA=(.5-max(fA.x,fA.y))/ppx,eB=(.5-max(fB.x,fB.y))/(ppx*3.);   // distance to the pane's edge, in pixels
#if HD>=1
        // Fade two fixed diamonds by coverage. Blending coordinates made
        // the lead bend and blur as the next set of panes came into view.
        vec2 pitch=ppx*vec2(1.,3.);
        vec2 dist=abs(vec2(fA.x+fA.y,fB.x+fB.y)-.36)/pitch;
        vec2 loz=(1.-smoothstep(vec2(.32),vec2(.99),dist))*(1.-smoothstep(vec2(.045),vec2(.12),pitch));
        float lead=max(max(1.-smoothstep(.42,1.14,eA),(1.-smoothstep(.42,1.14,eB))*pf),mix(loz.x,loz.y,pf)*glassP);
#else
        float loz=abs(mix(fA.x+fA.y,fB.x+fB.y,pf)-.36)/(ppx*mix(1.,3.,pf));
        float lead=max(max(1.-smoothstep(.75,1.5,eA),(1.-smoothstep(.75,1.5,eB))*pf),(1.-smoothstep(.6,1.3,loz))*glassP*smoothstep(.12,.045,ppx*mix(1.,3.,pf)));
#endif
        paneInk=lead*smoothstep(.3,.08,ppx)*(1.-br)*(1.-.5*wVt); }
#if HD==0
      col*=1.-.72*paneInk;
#endif
      // kick: the panels of this beat's half pop (a step of their own light, in the accent and gold), the other half next beat
      float kG=max(uKick,gKG)*(1.-.7*calm),sG=max(uHit,gSG)*(1.-.7*calm),kp=kG*alt;glassP*=1.-.75*calm;
      col*=1.+1.89*kp-.32*kG*(1.-alt)+1.49*sG*snb-.28*sG*(1.-snb);col+=(mix(gAccC,gGoldC,.4*glassP)*(.035+.35*lum)*kp)*lit2;
      // the stained glass of the walls glows from within all the time, two jewels a wall (no section is dull stone with small marks)
      // (9 Dec) three families a wall and deep ink between: the glass panes alternate glass, accent and gold, and a share of the plain
      // panes is dark enamel (a wall of glowing ruby panes was a salmon-pink flood)
      col+=mix(mix(gGlassC,gAccC,step(.66,ph2)),gGoldC*.8,step(.86,ph2))*(.035+.16*lum)*glassP*(1.-floorFace)*(.5+.5*oc)*(1.-.5*wVt);
      float inkR=max(ARW,.85*smoothstep(0.,1.,gPO));   // (9 Dec) the deep ink belongs to the open rooms; the hallways stay full walls of jewel colour
      col*=1.-mix(.18,.62,inkR)*(1.-step(.3,ph2))*(1.-br)*smoothstep(.3,.08,pxs*pk*.5);
      // (9 Dec) no wall is one hue: of the lit panes, about one in five takes the accent's hue and one in eight the gold's (at the pane's
      // own brightness), so every palette shows three families on its walls with ink between (the ruby sets were salmon-pink floods)
      { const vec3 LW=vec3(.2126,.7152,.0722);float pf2=smoothstep(.3,.08,pxs*pk*.5)*(1.-br),lc0=dot(col,LW);
        vec3 tA=gAccC/max(dot(gAccC,LW),.12),tG=gGoldC/max(dot(gGoldC,LW),.12);
        float cA=step(.52,ph2)*(1.-step(.72,ph2)),cG=step(.72,ph2)*(1.-step(.84,ph2));
        col=mix(col,lc0*mix(tA,tG,cG)*mix(1.,.85,inkR),(cA+cG)*.8*pf2*(1.-.5*floorFace)); }
      // bass and sub: the glass panels and the floors swell from within
      col+=(mix(gGlassC,gStoneC,.3)*(.016+.26*lum)*glassP*(1.-floorFace)+mix(gGlassC,gGoldC,.25)*floorFace*.043)*(.6*uSub+.5*uBass+.5*uO1.x)*uDose*lit2;
      // Sustained mids pick out the underside of each arch and its trim.
      col+=gAccC*max(vaultFace,trimS)*.105*(uMid+.32*uO1.z)*uDose*lit2*(1.-.7*calm);
      // snare: every other bay flashes in its glass colour
      col+=mix(gGlassC,gAccC,step(.5,fract(bayHash*11.3)))*(.043+.31*lum)*(sG+.5*uO1.w)*snb*lit2;
      // The metal dividers sit in front of the luminous glass. Keep the kick
      // and the backlight inside their panes on the brightest passages too.
#if HD>=1
      // As the stone recedes, keep its dark joints off the luminous inlay.
      float edge=max(max(sg.r,sg.g),max(sg.b,max(jw,max(sAm,mqL))));
      float cover=1.-.65*gPO*(1.-STONE_LIGHT)*smoothstep(.03,.24,edge);
      col*=1.-mix(.72,.88,smoothstep(.5,2.,det))*paneInk*cover;
#endif
      // the music's light never washes the stone out: a soft knee on the brightest light only
      {float lm=max(col.r,max(col.g,col.b));col*=1./(1.+.5*max(lm-.6,0.));}
      col*=1.-mix(.60,.42,STONE_LIGHT)*calm;
#if HD>=1
      // Reflected glass light on stone facing into the open room. Let the
      // carving, window leads and occlusion cast their own shadows in it.
      float bounce=gPO*(1.-br)*(.26+.74*oc)*(.55+.45*head)*(1.-paneInk);
      col+=mix(stoneH,mix(gGlassC,gAccC,ph2),.50)*bounce*(.084+.086*ph2)*(1.-smoothstep(.04,.22,lum))*STONE_LIGHT;
#endif
      // (8 Dec) no neon wall: saturated pink, magenta and vermilion light is a step deeper and a little less saturated (gold is untouched)
      {float ws=smoothstep(.3,.7,(col.r-col.g)/max(col.r,1e-3))*smoothstep(.05,.25,col.r)*smoothstep(.1,.35,col.b/max(col.r,1e-3));col*=1.-mix(.25,.7,inkR)*ws;}   // (9 Dec) pink and magenta walls sink to deep raspberry (no grey salmon); vermilion and orange untouched
    }
    vec3 lvc=elfLvC(lv);float lvPulse=exp(-3.*fract(gBt*.5-lr*.5));
    col=col*(1.-.5*wVt)+wVt*lvc*(pow(1.-head,3.)*.26+lvPulse*(.04+.18*uB1.y+.22*uO1.y)*(.3+.7*head))*(.4+.6*oc);
    col=mix(col*1.7,fogc,1.-exp(-t/sig*mix(.068/(1.+3.8*vast),mix(.042,.018,vast),quiet)));
    // (9 Dec) in a great room the far walls sink into deep ink with distance (the depth reads at a glance; no pale veil)
    col*=1.-mix(.60,.50,STONE_LIGHT)*max(ARW,gPO*vast)*smoothstep(25.,150.,t);
#ifdef DBGV
    col=DBGV;
#endif
  }
#if HD>=1
  // (v20) THE LANTERNS. The bay lamps that light the stone were invisible; now each one is a jewelled cage lantern hanging under the apex of its
  // crossing, at the explorer's own scale and the two finer ones, so every nave is a receding avenue of lights. They are real points of the temple
  // (the lattice of cell centres, which is always open space), hidden by the stone in front of them, and each burns with its own bay's light:
  // its level's band of the spectrum, the kick, the snare. Analytic spheres: no distance queries.
  {
    float lg=log(sig)/log(3.),lf=-lg,l0=floor(lf);
    for(int j=ELF0;j<3;j++){
      float l=l0+float(j),x=l-lf,w=smoothstep(-1.,-.55,x)*(1.-smoothstep(1.35,2.,x)),s=pow(3.,l),R=.03/s;
      if(w>.001)for(int k=ELF0;k<ELLN;k++){
        float ts=(float(k)+.55)*1.55/s;
        if(ts>t+.3/s)break;
        vec3 P=(ro+rd*ts)*s,C=floor(P*.5)*2.+1.;C.y=floor((P.y-.38)*.5)*2.+1.38;
        vec3 oc3=C/s-ro;float b=dot(oc3,rd),d2=dot(oc3,oc3)-b*b,h=sqrt(max(d2,0.))/R;
        if(b>0.&&b<t&&h<3.2){
          float px=gFt*b/R,lh=h11(dot(floor(C+.5),vec3(1.71,9.37,4.13))+l*3.1),lit=.12+.88*smoothstep(.35,.55,lh);
          float band=spec(clamp((x+1.)/6.+.12*fract(lh*5.),0.,1.));
          float en=lit*(.3+.6*uLevel+1.9*band*band*uDose+1.*uKick+.8*uHit*step(.5,fract(lh*3.)))/(1.+.8*uDrop);
          vec3 lc=fract(lh*7.3)<.5?gGlassC:gAccC;
          float th=b-sqrt(max(R*R-d2,0.));vec3 N=(ro+rd*th-C/s)/R;
          float ang=atan(N.z,N.x),mer=abs(fract(ang*4./PI)-.5)*2.,lat=abs(N.y),fac=max(dot(N,-rd),0.);
          float fine=smoothstep(.5,.15,px);
          float rib=max(max(smoothstep(.8-px,.93,mer),smoothstep(.07+px,.02,abs(lat-.46))),step(.84,lat))*fine;
          vec3 pane=mix(lc,mix(lc,gGoldC,.5),step(.5,fract(floor(ang*4./PI)*.5)))*(.16+min(en,2.2)*(.35+1.1*fac*fac));
#if HD>=1
          // each pane is leaded into a little lattice of quarries
          { float f2=smoothstep(.2,.06,px);vec2 qd=vec2(ang*8./PI+N.y*5.,ang*8./PI-N.y*5.);
            pane*=1.-.45*f2*smoothstep(.1,.03,min(abs(fract(qd.x)-.5),abs(fract(qd.y)-.5)));
            pane*=1.+.3*f2*(h21(floor(qd)+lh*9.)-.5); }
#endif
          vec3 body=mix(pane,gGoldC*gGoldC*(.1+.5*fac)*(.35+.3*min(en,1.5)),rib);
          float nf=smoothstep(.25/s,.8/s,b),fg=exp(-b/sig*.09/(1.+3.5*vast)),vis=w*nf*smoothstep(2.6,.9,px)*smoothstep(.05,.028,1.25/(px*uRes.y));
          float mask=smoothstep(1.+px,1.-px,h);
          col=mix(col,mix(fogc,body,fg),mask*vis);
          // a tight halo and, on the hats, a four-ray glint
          vec3 q3=oc3-rd*b;float qx=dot(q3,uu)/R,qy=dot(q3,vv)/R;
          col+=lc*fg*vis*(1.-mask)*en*(.16*exp(-(h-1.)*2.6)+.5*uHat*step(.5,lh)*exp(-abs(qx*qy)*30.)*exp(-h*1.1));
        }
      }
    }
  }
#endif
  // the great halls: stained light falls down the great shaft in coloured curtains, a rose window of sixteen panes
  // each singing its own band of the spectrum, a pulse of light falling on every beat. The hall is the coarsest of the
  // three levels above the explorer whose shaft holds the camera; the ray's chord through it is sampled evenly (no
  // noise, no new distance queries), and the last sample is the surface itself, which the light pools on.
  if(vast>.02){
    vec3 beams=vec3(0.),pool=vec3(0.);
    float mR=max(abs(ro.x),max(abs(ro.y),abs(ro.z))),s=1./(3.*sig),hl=0.;
    for(int L=ELF0;L<2;L++){float s2=s/3.;vec2 v2=mod(ro.xz*s2,2.)-1.;if(mR*s2>.47&&length(v2)<.27){s=s2;hl+=1.;}}
    vec2 ax=(floor(ro.xz*s*.5)*2.+1.)/s,o=ro.xz-ax,dd=rd.xz;
    float R=.26/s,qa=dot(dd,dd),qb=dot(o,dd),qc=dot(o,o)-R*R,disc=qb*qb-qa*qc,t0=0.,t1=-1.;
    if(disc>0.&&qa>1e-6){float sq=sqrt(disc);t0=max((-qb-sq)/qa,0.);t1=min((-qb+sq)/qa,t);}
    const int paneSamples=8+8*min(HD,1);
    for(int j=ELF0;j<paneSamples+1;j++){
      bool sf=j==paneSamples;
      if(sf&&!surface||!sf&&t1<=t0)continue;
      vec3 P=sf?pos:ro+rd*mix(t0,t1,(float(j)+.5)/float(paneSamples));
      vec2 v=mod(P.xz*s,2.)-1.;float r=length(v)/.2713;
      float sf16=atan(v.y,v.x)/TAU*16.,si=floor(sf16),fy=P.y*s*.5;
      float lit=step(.36,h11(si*1.7+floor(fy)*5.3+hl*11.));
      float wedge=smoothstep(sf?.31:.34,sf?.25:.12,abs(fract(sf16)-.5));
      float band=spec(fract(si/16.)*.84+.08);
      float ci=mod(si+hl,4.);
      vec3 bc=mix(gAccC,gGlassC,mod(ci,2.));
      bc=mix(bc,bc*mix(vec3(1.,.8,.8),vec3(.8,1.,1.),mod(ci,2.)),step(1.5,ci))+gGoldC*.2*float(ci==2.);
      vec3 e=bc*lit*wedge*(.35+1.4*band*band*uDose)*(1.+1.8*exp(-9.*fract(fy+uBeat))+.45*uMid+.4*uBass)*(.45+.55*min(r,1.))*(sf?1./(1.+4.*max(r-1.,0.)*max(r-1.,0.)):step(r,1.)*(t1-t0)*s/float(paneSamples));
      if(sf)pool=e;else beams+=e;
    }
    col+=vast*(beams*(1.7-.65*wGd)*(1.-.6*zoW)*(1.-.7*gPO)+pool*(.012+.42*stone)*(.4+.6*oc)*(1.-.9*ARW));
  }
  // (9 Dec) LIGHT FALLS FROM ABOVE IN THE GREAT ROOMS: a shaft through the rotunda's oculus and down the well, sheets of light between the
  // ribs of the great nave, between the columns of the forest and down the canyon. Analytic (no distance queries): a shaft is a soft
  // cylinder (the ray's nearest approach to its axis), a sheet a row of soft bars on a plane the ray crosses; where they reach the floor
  // they pool. The bass swells them and on every beat a pulse of light runs down the room's length.
  if(gPO>.001){
    vec3 rq=elfRoomQ(ro),rv=gPA>.5?rd.zyx:rd;float o=smoothstep(0.,1.,gPO),k=gPK,bl=0.,pool=0.;
    vec3 pq=elfRoomQ(pos);float ff=surface?smoothstep(.5,.9,nn.y):0.;
    if(k<3.5||(k>4.5&&k<5.5)){
      float a2=max(dot(rv.xz,rv.xz),1e-4),tc=clamp(-dot(rq.xz,rv.xz)/a2,0.,t),R=(k<3.5?7.:9.)*o;vec3 P=rq+rv*tc;
      bl=exp(-dot(P.xz,P.xz)/(R*R))*smoothstep(6.,30.,tc)*smoothstep(.7*R,2.2*R,length(rq.xz))*min(R*1.77/sqrt(a2),40.)*(.45+.55*smoothstep(-30.,40.,P.y))*(1.+.8*exp(-4.*fract(-P.y/30.+uBeat)));
      pool=exp(-dot(pq.xz,pq.xz)/(R*R*1.6));
    }else{
      float xs=k<4.5?18.:k<6.5?11.:22.;
      for(int j=ELF0;j<2;j++){
        float sx=float(j)*2.-1.,tx=(sx*xs-rq.x)/(abs(rv.x)<1e-4?1e-4:rv.x);
        if(tx>0.&&tx<t){vec3 P=rq+rv*tx;float g=exp(-pow((mod(P.z+9.,18.)-9.)/2.3,2.));
          bl+=g*smoothstep(6.,30.,tx)*min(2.6/max(abs(rv.x),.065),40.)*(.4+.6*smoothstep(-26.*o,50.*o,P.y))*(1.+1.2*exp(-4.*fract(-P.z/36.+uBeat)));}
      }
      pool=exp(-pow(abs(pq.x)-xs,2.)/8.)*exp(-pow((mod(pq.z+9.,18.)-9.)/2.6,2.));
    }
    // (9 Dec) THE CHOIR: on each gallery of the great nave a row of thirteen small singers stands on a lit balcony edge, a lamp in each
    // hood; a ripple of hops runs along the row on every beat. Analytic figures on the gallery's front plane (no distance queries),
    // hidden by any stone in front of them.
    if(k>6.5){
      vec3 rg=normalize(vec3(rv.z,0.,-rv.x)+vec3(1e-4,0.,0.));float yb=5.5*o;
      for(int j=ELF0;j<2;j++){
        float sx=float(j)*2.-1.,xg=sx*30.9*o,tx=(xg-rq.x)/(abs(rv.x)<1e-4?1e-4:rv.x);
        // the lit balcony edge
        if(tx>0.&&tx<t){vec3 P=rq+rv*tx;if(abs(P.z)<63.*o-4.)col+=mix(gGoldC,gGlassC,.3)*o*.55*exp(-abs(P.y-yb+.15)/max(.12,gFt*tx*1.2))*(.6+.5*uBass+.4*exp(-4.*fract(-P.z/36.+uBeat)));}
        // the singers: cards that face the camera (seen from down the nave they would be edge-on on the gallery's plane)
        for(int i=ELF0;i<13;i++){
          float id=float(i)-6.,hop=.45*exp(-7.*fract(uBeat+id*.077+sx*.25))*(.4+.8*uKick);
          vec3 C=vec3(xg,yb+hop,id*4.6*o),oc=C-rq;float b=dot(oc,rv);
          if(b<=.5||b>=t)continue;
          vec3 Q=rq+rv*b-C;vec2 u=vec2(dot(Q,rg),Q.y);
          if(abs(u.x)>1.2||u.y<-.3||u.y>3.)continue;
          float px=gFt*b*1.2;
          float dH=length(u-vec2(0.,1.6))-.4,dR=max(abs(u.x)-.62*(1.-u.y/2.1),max(-u.y,u.y-1.4)),dT=max(abs(u.x)-.32*(1.-(u.y-1.75)/.8),max(1.75-u.y,u.y-2.55));
          float d0=min(min(dH,dR),dT),m=smoothstep(px,-px,d0)*o;
          vec3 robe=mix(mix(gAccC,gGoldC,.3),gGlassC,mod(id+sx,2.))*.85,rim=gGoldC*smoothstep(.1+px,0.,abs(d0))*1.1;
          col*=1.-.75*o*smoothstep(.3+px,0.,max(d0,0.));   // a dark outline, so each singer reads against the lit wall
          vec3 lamp=mix(gGoldC,gGlassC,.3)*smoothstep(.3+px,0.,length(u-vec2(0.,1.55)))*(.8+.8*uHat+.7*exp(-6.*fract(uBeat+id*.077)));
          col=mix(col,robe+rim+lamp,m);
        }
      }
    }
    vec3 lc=mix(gGoldC,gGlassC,.4);   // no white: the light never sums toward a pale veil
    col+=lc*o*(bl*.013*(.55+.9*uBass+.5*uSub)*(1.-.4*zoW)*(1.-smoothstep(1.,2.,uZoom))+pool*ff*ARW*(.18+.35*uBass)*(.4+.6*oc));
  }
  // light pouring down the shafts, scattered by the incense in the air
  col+=skyC*(1.-exp(-vol*(.020-.006*wGd)*(.25+beam+1.1*uBass+.75*uB1.x+.5*uMid)))*(.4+.8*max(rd.y,0.))*(1.-.55*zoW);
  // v12: motes of light hang in the incense (two shells round the camera, cells fixed in the world, so they drift
  // past with parallax): the hats strike them, the air band keeps them twinkling. Light only, dark in silence.
  // v14: the air band (the top two bands) now lifts them as hard as the hats do and the core is a little broader, so
  // the highest sounds are visible as drifting sparks rather than a faint shimmer
  {float hz=2.*uHat+.95*max(uB2.z+uB2.w-.8,0.);
#if HD>=1
   if(hz>.01)for(int m=ELF0;m<2+2*HD;m++){
#else
   if(hz>.01)for(int m=ELF0;m<2;m++){
#endif
     float ts=sig*(1.1+1.7*float(m)),cs=sig*.16;
     if(ts<t){vec3 P=(ro+rd*ts)/cs,ci=floor(P),f=fract(P)-.5;float hh=h11(dot(ci,vec3(1.71,9.37,4.13)));
#if HD>=1
      if(m>=2&&hh<.95)hh=0.;
#endif
       float dm=length(f-rd*dot(f,rd)),pxm=gFt*ts/cs;
#if HD>=1
       col+=gGlassC*step(.8,hh)*(.95*smoothstep(.055+pxm,.055-.5*pxm,dm)+.3*exp(-dm/(.04+pxm)))*smoothstep(.3,.06,pxm)*hz*(m>=2?.7:1.9)*(1.+.3*sin(uMT*7.+hh*60.));}}}
#else
       col+=mix(gGlassC,vec3(1.),.3)*step(.8,hh)*(.95*smoothstep(.055+pxm,.055-.5*pxm,dm)+.3*exp(-dm/(.04+pxm)))*smoothstep(.3,.06,pxm)*hz*(1.9+.55*sin(uMT*7.+hh*60.));}}}
#endif
  // the engine brightens the whole frame on a drop (and a little through a build); the stone takes that back so
  // the drop reads as blazing coloured lines on dark stone instead of a washed-out flash
  col*=1./(1.+1.10*uDrop*uDrop+.3*uBuild);
  // Lift the dark end of the room's curve. The bright end stays fixed.
  { float lt=dot(col,vec3(.2126,.7152,.0722)),rI=max(ARW,.85*smoothstep(0.,1.,gPO));col*=mix(mix(.93,mix(.36,.77,STONE_LIGHT),rI),1.,smoothstep(.035,.23,lt)); }
  // jewel tones: the many coloured lights of the brighter halls would otherwise mix toward pastel on the stone
  // (pastel tones are lifted most, colours that are already pure hardly at all)
  {float pm=min(col.r,min(col.g,col.b)),px2=max(col.r,max(col.g,col.b)),pk=.62*smoothstep(.3,.75,pm/max(px2,1e-4))*smoothstep(.12,.5,px2);
   col=(col-pm*pk)*(px2/max(px2-pm*pk,1e-4));}
  float cmx=max(col.r,max(col.g,col.b)),csat=(cmx-min(col.r,min(col.g,col.b)))/max(cmx,1e-4);
  col=max(mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,mix(1.55,1.2,csat)),0.)*1.1;   // (pass 25 Nov) the stone keeps its quiet ground; the jewels keep their fire
#if HD>=1
  // supersampled multi-hue tracery averages toward grey and lifts the blacks: the higher tiers keep the saturation and the darks of High
  col=max(mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,1.+.03*float(HD)),0.);
  {float vm=max(col.r,max(col.g,col.b));col*=smoothstep(.004,mix(.03+.006*float(HD),.018,gPO*STONE_LIGHT),vm);}
#endif
  // the elves themselves, composited by depth rather than character identity
  float win=0.;vec2 wq=vec2(0.);
  // (pass 25 Nov) far-to-near without arrays: each layer takes the farthest resident nearer than the last one drawn (a selection
  // over six planes; no indexed arrays, which cost the D3D compiler dearly)
  float lastD=1e9;
  for(int layer=ELF0;layer<6;layer++){
    int i=-1;vec4 pkl=vec4(-1.);
    {float invRay=1./max(dot(rd,ww),1e-4);
     for(int c=ELF0;c<6;c++){
       if(elfFade(c)<.002)continue;
       vec3 E=elfPos(c),EP=E-ro;float depth=dot(EP,ww)*invRay;
       if(depth<=0.||depth>=t||depth>=lastD||depth<=pkl.x)continue;
       float R=elfR(c)*(1.+.14*smoothstep(510.,46.,dot(EP,EP)))*(1.+1.5*gPO*smoothstep(150.,700.,dot(EP,EP)));   // (9 Dec) far elves in a great room are drawn larger (still small)
       vec3 X=ro+rd*depth-E;vec2 qq=vec2(dot(X,uu),dot(X,vv))/R;
       if(dot(qq,qq)>=3.)continue;
       i=c;pkl=vec4(depth,R,qq);
     }}
    if(i<0)break;
    lastD=pkl.x;
    int k=i;
    float fk=elfCharacter(i);
    float tE=pkl.x,R=pkl.y;vec2 q=pkl.zw;
    float px=tE*gFt/R;
    float greet=elfGreet(i);
    vec2 eq;float em;
    // (v20c) each elf has a way of flying: every other beat it darts to a new spot beside its place (fast out, then it hangs there), and now and
    // then it tumbles once right round through a beat. Greeting elves hold still.
    vec3 E=elfPos(i),EP=E-ro;
    float dist2=dot(EP,EP);
    float notice=smoothstep(170.,12.,dist2),bow=smoothstep(23.,3.1,dist2);
    float face=sin(uMT*.5+fk*2.4)*1.1*(1.-smoothstep(0.,.35,uHit))*(1.-max(greet,.94*notice));
    vec2 par=clamp(vec2(dot(EP,uu),dot(EP,vv))/max(dot(EP,ww),1e-5),-.7,.7);
    float bh=h11(fk*3.7+float(i)*1.3),bn=gBt*.5+bh,bf=fract(bn),bi0=floor(bn);
    q-=mix(vec2(h11(bi0*1.7+fk*9.1),h11(bi0*2.3+fk*4.7)),vec2(h11(bi0*1.7+1.7+fk*9.1),h11(bi0*2.3+2.3+fk*4.7)),1.-pow(1.-bf,4.))*.4*(1.-greet)-.2*(1.-greet);
    float tumA=TAU*smoothstep(0.,.75,fract(gBt))*step(.82,h11(floor(gBt)*5.3+fk*2.9))*(1.-max(greet,.98*notice))*(2.*step(.5,bh)-1.);
    q=rot(tumA)*q;
    vec3 Lw=floor(E/18.)*2.+vec3(1.,1.38,1.)-E/9.;
    vec3 Ld=normalize(vec3(rot(tumA)*vec2(dot(Lw,uu),dot(Lw,vv)),max(-dot(Lw,ww),.34)));
    vec4 e=elfDraw(q,fk,px,face,greet,bow,par,Ld,eq,em);
    float residentFade=elfFade(i);e.rgb*=residentFade;e.a*=residentFade;em*=residentFade;
    float fog=exp(-tE/sig*.08);
#if HD>=1
    // At partial light, keep the wall from tinting translucent edges.
    // Restore a little of the figure's own light at the same time.
    float shade=gPO*(1.-STONE_LIGHT),spill=shade*STONE_LIGHT;
    col*=1.-2.*spill*min(1.,4.*e.a);
    fog*=1.+.02*shade+.24*spill;
#endif
    col=mix(col,e.rgb*fog,e.a)+e.rgb*(1.-e.a)*fog;
    win*=1.-clamp(e.a,0.,1.); // a nearer opaque figure also hides a farther eye window
    if(i==0&&px<.02){win=max(win,em);wq=eq;}
  }
  // the far end of the nave opens onto the whole image again (nested window)
  float far=smoothstep(.55,1.,t/tmax);
  if(far>win&&dot(ww,rd)>.0){win=far*.85;wq=lp/.35;}
  fragColor=vec4(col,win);fragWin=vec4(wq*.5+.5,0.,1.);
}`;
