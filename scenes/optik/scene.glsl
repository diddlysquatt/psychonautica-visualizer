const R_OPTIK = `
// OPTIK (v4.1 — 25 Nov 2026). Living liquid-neon op-art on deep obsidian velvet: an asymmetric, seam-free, ever-breathing
// optical canvas where sculpted 3D cylindrical glass ribbons, caustic interference pools, and glowing crystal monoliths
// dance naturally to every layer of the music, morphing along seven travelling fronts on musical arrivals.
//   0 CURRENT  Riley liquid-silk waves: counter-flowing undulating rows with glossy crests and harmonic cross-swells
//   1 VEGA     sculpted 3D crystal Vasarely spheres breathing in size with Fresnel refraction halos and swirling bands
//   2 VORTEX   silky counter-turning liquid whirlpools with drifting luminous eyes and coiled spiral currents
//   3 MOIRE    organic curved liquid interference fringes rolling over breathing 3D velvet hills and nested contours
//   4 NEST     breathing 3D neon glass pyramids, diamonds and cones swaying in wave choreography with glowing ridges
//   5 TUNNEL   spiraling luminous tubular portals plunging into swaying vanishing points with sculpted bevel seams
//   6 QUASI    iridescent liquid-crystal rosettes and quasi-crystal stars from three to six rotating plane waves
//   7 HYPER    C-infinity periodic hyperbolic saddle portals with continuously twisting liquid streamlines and focal cores
//   8 FRET     curved Art-Nouveau neon labyrinth coils with softly flexing squircle contours and jeweled hubs
//   9 CAUSTIC  liquid-mercury acoustic interference lenses & orbiting prism wavefronts with glowing caustic ridges
//  10 ZEBRA    flowing multi-octave liquid-marble topographic silk contours with iridescent hills and drifting eyes
//  11 BLOCKS   undulating Escher crystal monoliths on a liquid hex wave with nested diamond ripples and glowing bevels
//  12 DOTS     glossy 3D Vasarely crystal orbs with gently swirling luminous gem-dot constellations over each crown
//  13 SPIRAL   hypnotic coiled liquid-neon vortex springs in breathing bezel medallions over undulating silk waves
//  14 CHEVRON  3D folded iridescent accordion-silk waves and breathing counter-spinning BLAZE sunburst medallions
//  15 WARP     grand log-polar hyperspace portal rushing from an asymmetric figure-8 wandering vanishing point
// Asymmetric living space: orbiting magnifying & curling optical lenses, diagonal sweeping S-currents, continent-scale
// world swells, wide 3-ink harmonic ocean currents, and floating asymmetric crystalline portals.
// uP1 = (code A, code B, front progress or -1, front angle); code = motif + 16 x variant + 256 x palette + 4096 x win
// uP2 = (camera x, camera y, camera roll, view scale)  uP3 = (sub/bass W, mid flow, mid swirl, snare prism bloom)
// uP4, uP5 = the eight smoothed band levels            uM1 = kick mercury swells (age, amp) x3, hats, highs, impact
// uM2[0] = (front style, bar sheen pos, sheen angle)   uM2[1] = (portal dial spin, snare sheen pos, organic drift)
// uM2[2] = (iridescence drift, musical energy, prism sparkle)
const float oP=.045,oPc=.1111;
float oF,oG,oX,oC,oS,oS2,oL,oPx,oDt,oSp,oRm,oJ;
// smooth periodic 8-band sampler (continuous wrap across band 7 <-> band 0 so zero cell or contour seams ever appear)
float oBand(float i){
  float m=mod(i,8.);
  vec4 d0=min(abs(m-vec4(0.,1.,2.,3.)),8.-abs(m-vec4(0.,1.,2.,3.)));
  vec4 d1=min(abs(m-vec4(4.,5.,6.,7.)),8.-abs(m-vec4(4.,5.,6.,7.)));
  return dot(max(1.-d0,0.),uP4)+dot(max(1.-d1,0.),uP5);
}
float oAtan(vec2 v){return atan(v.y,abs(v.x)+abs(v.y)<1e-5?1e-5:v.x);}
// twelve curated 3-ink neon jewel sets (sRGB -> linear), picked with a one-hot sum (no branch chain), each balancing
// warm fire/gold/coral against electric cyan/turquoise and ultraviolet/magenta: 0 laser, 1 ultra, 2 ember, 3 miami,
// 4 toxic, 5 inferno, 6 plasma, 7 rave, 8 coral, 9 tango, 10 ruby-aqua, 11 ice-fire. Zero plain blue, yellow, or green.
mat3 oPal(float P){
  vec4 a=max(1.-abs(P-vec4(0.,1.,2.,3.)),0.),b=max(1.-abs(P-vec4(4.,5.,6.,7.)),0.),e=max(1.-abs(P-vec4(8.,9.,10.,11.)),0.);
  vec3 c0=a.x*vec3(1.,0.,.22)+a.y*vec3(.64,.08,1.)+a.z*vec3(1.,.56,.04)+a.w*vec3(1.,.08,.62)
         +b.x*vec3(0.,.98,.92)+b.y*vec3(1.,.56,.04)+b.z*vec3(.66,.04,1.)+b.w*vec3(1.,.04,.56)
         +e.x*vec3(1.,.46,.28)+e.y*vec3(1.,.56,.05)+e.z*vec3(1.,.02,.14)+e.w*vec3(0.,.94,1.);
  vec3 c1=a.x*vec3(1.,.56,.02)+a.y*vec3(1.,0.,.65)+a.z*vec3(.62,.04,1.)+a.w*vec3(0.,.95,1.)
         +b.x*vec3(.68,.04,1.)+b.y*vec3(1.,.04,.26)+b.z*vec3(0.,.92,1.)+b.w*vec3(0.,.94,.96)
         +e.x*vec3(0.,.94,1.)+e.y*vec3(1.,.06,.74)+e.z*vec3(0.,.92,.88)+e.w*vec3(1.,.46,.04);
  vec3 c2=a.x*vec3(0.,.92,1.)+a.y*vec3(0.,.96,.92)+a.z*vec3(0.,.90,.86)+a.w*vec3(1.,.56,.04)
         +b.x*vec3(1.,.12,.32)+b.y*vec3(.18,.88,1.)+b.z*vec3(1.,.16,.68)+b.w*vec3(1.,.56,.04)
         +e.x*vec3(.68,.08,1.)+e.y*vec3(0.,.92,.96)+e.z*vec3(1.,.56,.04)+e.w*vec3(.74,.06,1.);
  return mat3(pow(max(c0,0.),vec3(2.2)),pow(max(c1,0.),vec3(2.2)),pow(max(c2,0.),vec3(2.2)));
}
// vibrancy-preserving neon blend: keeps complementary transitions electric without muddying into grey or green,
// while letting turquoise, gold, and cyan hold full luminous clarity (zero red-pink takeover)
vec3 oMix(vec3 a,vec3 b,float t){
  vec3 m=mix(a,b,t);
  float mn=min(m.r,min(m.g,m.b)),opp=clamp(mn*2.6,0.,1.);
  vec3 br=vec3(max(a.r,b.r),min(a.g,b.g)*.55,max(a.b,b.b));
  vec3 c=mix(m,br,.56*opp*4.*t*(1.-t));
  float mx=max(max(c.r,c.g),max(c.b,1e-4));
  float tg=mix(max(max(a.r,a.g),a.b),max(max(b.r,b.g),b.b),t);
  return c*mix(1.,tg/mx,.68);
}
// crisp 3-ink harmonic cycle with jewel plateaus so all three neon inks command equal vivid territory across the frame
// (25 Nov, Claude: one blend per call instead of three, picked by a one-hot mask; shorter blends so each ink holds a
// wide flat plateau and the frame reads as separate colour families instead of one smeared wash)
vec3 oGrad(mat3 P,float g){
  float f=fract(g)*3.;
  vec3 e=max(1.-abs(floor(f)-vec3(0.,1.,2.)),0.);
  return oMix(e.x*P[0]+e.y*P[1]+e.z*P[2],e.x*P[1]+e.y*P[2]+e.z*P[0],smoothstep(.34,.66,fract(f)));
}
// box-filtered pulse train (period 1, on for fract(x)<d) against a pixel of width w
float oIP(float x,float d){return floor(x)*d+min(fract(x),d);}
float oPulse(float x,float d,float w){w=max(w,1e-4);return mix((oIP(x+.5*w,d)-oIP(x-.5*w,d))/w,d,smoothstep(.5,1.,w));}
// stripes that never melt into grey: where a stripe falls under ~5 px, pairs merge into one (an octave coarser)
float oStripe(float x,float d,float w){
  float L=clamp(log2(max(w,1e-5)/.2),0.,3.),L0=floor(L),s=exp2(-L0),t=smoothstep(.55,1.,L-L0);
  return mix(oPulse(x*s,d,w*s),oPulse(x*s*.5,d,w*s*.5),t);
}
float oBar(float x,float hw,float w){w=max(w,1e-4);return clamp((hw-abs(x))/w+.5,0.,1.)*min(1.,2.*hw/w);}
// sculpted optical detail by footprint for one field:
// x = multi-scale glowing hairlines in dark velvet gaps (1, 3, 7 per valley as gaps widen)
// y = 3D cylindrical neon tube shading (+ fine glowing refractive flutes when zoomed in)
// z = incandescent plasma hot core along ribbon spine (or gem center when dt=1)
// w = luminous silhouette rim (catches sweeping bar sheen, snare prism waves, hi-hat glints and kick swells)
float oBl;
vec4 oDet(float x,float d,float w,float hk,float dt){
  float f=fract(x),in_=step(f,d),u=mix((f-d)/max(1.-d,1e-3),f/max(d,1e-3),in_);
  float span=mix(1.-d,d,in_)/max(w,1e-4),pw=1./max(span,1e-3),hw=max(.5*pw,.016)*(1.+1.7*hk);
  float h=smoothstep(3.6,7.5,span)*oBar(u-.5,hw,pw);
  h=max(h,smoothstep(18.,28.,span)*oBar(abs(u-.5)-.25,hw*.78,pw));
  h=max(h,smoothstep(46.,70.,span)*oBar(abs(abs(u-.5)-.25)-.125,hw*.62,pw));
  float rc=mix(abs(2.*u-1.),u,dt);
  float roundP=sqrt(max(1.-rc*rc,0.));
  float flute=smoothstep(14.,28.,span)*oBar(abs(rc)-.58,hw*1.1,pw)*.20
             +smoothstep(38.,62.,span)*oBar(abs(rc)-.34,hw*.85,pw)*.13;
  // (25 Nov, Claude) engraved double contours cut in black inside wide inks (the 22 Nov line work, back under the tube
  // shading): close up every ribbon is drawn, not airbrushed
  float eg=smoothstep(12.,22.,span)*oBar(abs(u-.5)-.37,hw*.85,pw);
  eg=max(eg,smoothstep(34.,52.,span)*oBar(abs(u-.5)-.29,hw*.65,pw))*(1.-dt);
  float cyl=mix(1.,.52+.58*roundP+flute,smoothstep(2.4,7.5,span))*(1.-.86*eg*in_);
  float cu=max(1.-rc,0.),core=smoothstep(3.8,10.,span)*pow(cu,2.4);
  float ed=mix(min(u,1.-u),1.-u,dt);
  float rim=smoothstep(2.2,.35,ed*span);
  // tight saturated velvet neon light-bleed hugging ribbon and gem edges inside the dark obsidian valleys (25 Nov,
  // Claude: narrower, and worked out here from the same numbers instead of a second function)
  oBl=(1.-in_)*exp(-mix(min(u,1.-u),u,dt)*10.)*smoothstep(3.2,10.,span);
  return vec4(h*(1.-in_),cyl,core*in_,rim*in_);
}
// dual-harmonic silky longitudinal satin-silk veins gliding along curved 3D ribbons (awakened richly by highs)
// (25 Nov, Claude: the veins were soft sine bands that smeared the inks at close range; now they are crisp, box-filtered
// satin threads of the same rhythm: a main thread and a finer one at twice the rate; the highs widen both)
float oVein(float y,float w,float drift,float hi){
  float x1=y-drift/TAU,p1=max(w,1e-5),x2=y*2.+drift*.65/TAU,p2=2.*max(w,1e-5);
  float hw=.042*(1.+1.1*hi);
  float t1=oBar(fract(x1)-.5,max(hw,.6*p1),p1);
  float t2=oBar(fract(x2)-.5,max(.55*hw,.6*p2),p2);
  // threads only once a crossing period is ~14 px or more: close-range detail, not a plaid at home framing
  return smoothstep(.07,.035,p1)*(.46*t1+.24*smoothstep(.06,.03,p2)*t2)*(1.+.6*hi);
}
void oMotif(vec2 q,float code){
  float m=mod(code,16.),v=mod(floor(code/16.),16.),W=uP3.x,dr=uM2[1].z;
  float b0=mod(v,2.),b1=mod(floor(v/2.),2.),b2=mod(floor(v/4.),2.),b3=floor(v/8.);
  // far away (a pixel covers much of a figure) the busiest fields thin cleanly instead of aliasing into static
  float lod=smoothstep(.007,.022,oPx);
  oF=0.;oG=0.;oX=0.;oC=0.;oS=1.;oS2=-1.;oL=.3;oDt=0.;oSp=0.;oRm=0.;
  // oJ: what oF would add with its whole-turn jump line moved elsewhere (see the footprint in realm)
  oJ=0.;
  if(m<.5){
    // 0 CURRENT: silky Riley liquid-neon waves — C1-continuous across every row seam (zero horizontal cut lines!)
    vec2 r=mix(q,vec2(q.y,-q.x),b0);
    float crossWave=.11*sin(r.x*.85+dr*.52)+.06*cos(r.x*1.55-dr*.38);
    r.y+=crossWave*(.5+.6*W);
    float row=floor(r.y+.5),ry=r.y-row,sg=mod(row,2.)*2.-1.;
    float L=oBand(r.y*2.4+r.x*.45);
    float ec=cos(PI*ry),env=ec*ec;
    // asymmetric swell variant (b2=1) still vanishes C1-smoothly (value & slope 0) at ry = +-0.5
    float envS=mix(env,env*(.76+.48*sin(PI*ry)),b2);
    float lam=mix(.62,.43,b1)*(1.+.20*sin(row*1.7+dr*.25));
    float A=(.085+.12*W*(.35+.9*L))*envS;
    float ph=TAU*(r.x/lam+.42*sin(r.x*1.1+row*2.3+dr*.3))-sg*uP3.y*1.2566+row*2.1;
    float wvDisp=sin(ph)+.22*sin(ph*2.+row*1.3+uP3.z*.75);
    oF=(r.y+A*wvDisp)/(oP*1.25);
    oG=r.x/oPc+.34*env*sin(ph);
    float cr=cos(ph);
    oC=.24*r.y+.18*env*sin(ph*.5+dr*.2)+.08*r.x+.12*envS;
    oS=.74+.28*cr*envS;
    oSp=pow(max(cos(ph-.45),0.),3.8)*envS*(.7+.52*L);
    oRm=.26*envS*(.45+.75*L);oL=L;
  }
  if(abs(m-1.)<.5){
    // 1 VEGA: glossy 3D crystal Vasarely spheres — cell-local terms masked strictly inside sphere (zero tile seams!)
    float rw=floor(q.y+.5);vec2 qq=q-vec2(.5*mod(rw,2.)*b0,0.);
    vec2 cid=floor(qq+.5),l=qq-cid;
    float Lc=oBand(cid.x+3.*cid.y),Lg=oBand(q.x+2.3*q.y),par=mod(cid.x+cid.y,2.);
    float cellPh=cid.x*1.7+cid.y*2.3;
    l-=.022*vec2(sin(dr*.58+cellPh),cos(dr*.49-cellPh*.8));
    float R=.425+.025*sin(dr*.64+cellPh)+.014*min(W,1.3)*Lc;
    float r2=dot(l,l),u=max(1.-r2/(R*R),0.),zn=sqrt(u);
    float spM=smoothstep(0.,.18,u);
    float k=clamp((.38+.50*W)*(.5+.8*Lc),0.,.86)*mix(1.,par*2.-1.,b1);
    vec2 lw=rot((.28*uP3.z+.18*sin(dr*.45+cellPh))*u*(par*2.-1.))*l*(1.-k*u);
    vec2 g=q-l+lw;g=mix(g,vec2(g.x+g.y,g.y-g.x)*.7071,b2);
    // (26 Nov, Claude: the swirl terms from the angle's double and quadruple, built from the unit vector: no atan)
    vec2 un=lw/max(length(lw),1e-4);float c2a=un.x*un.x-un.y*un.y,s2a=2.*un.x*un.y,c4a=c2a*c2a-s2a*s2a,s4a=2.*s2a*c2a;
    float P4=uP3.z*1.3+dr*.6,P2=dr*.4;
    float spFlow=mix(g.y/(oP*1.26)+.38*sin(g.x*TAU*.75-uP3.y*.48+dr*.3),
                     sqrt(r2)/(oP*1.12)+.22*(s4a*cos(P4)+c4a*sin(P4))+.08*(par*2.-1.)*un.y,
                     b2*smoothstep(0.,.14,u));
    oF=spFlow-uP3.y*.58;oG=g.x/(oPc*1.06)+.25*spM*(s2a*cos(P2)+c2a*sin(P2))-uP3.y*.28;
    vec3 n=vec3(l/max(R,1e-3),zn);
    vec3 lDir=normalize(vec3(-.5+.14*sin(dr*.35),.62,.6)),hDir=normalize(lDir+vec3(0.,0.,1.));
    float litM=spM*min(abs(k)*2.1+.44,1.);
    float lit=pow(max(dot(n,lDir),0.),1.15);
    oS=mix(.64,.34+.94*lit,litM);
    oSp=pow(max(dot(n,hDir),0.),15.)*litM*(1.25+.62*Lc);
    oRm=pow(max(1.-zn,0.),2.3)*smoothstep(0.,.16,u)*(.88+.58*Lc);
    oC=.46*(1.-zn)*spM+.20*par*spM+.09*(q.x+q.y)+.12*spM*dot(n.xy,vec2(.7,.7))+.06*spM*sin(cellPh+dr*.4);
    oL=mix(Lg,Lc,spM);
  }
  if(abs(m-2.)<.5){
    // 2 VORTEX: silky counter-turning liquid whirlpools — C1-continuous across every cell border (zero tile borders!)
    vec2 cid=floor(q),l=q-cid-.5;
    float cellPh=cid.x*2.1-cid.y*1.7;
    vec2 sn=sin(PI*q);float sw=sn.x*sn.y,asw=abs(sw),w2=mix(sw*asw,sw*sw,b1);
    float vMask=smoothstep(0.,.24,asw);
    vec2 vOff=.055*asw*vec2(sin(dr*.55+cellPh),cos(dr*.47+cellPh*.9));
    vec2 lc=l-vOff;
    float Lc=oBand(cid.x+3.*cid.y),Lg=oBand(q.x+2.3*q.y),L=mix(Lg,Lc,vMask);
    float th=((2.5+2.2*W)*(.52+.8*L)+2.0*uP3.z+.35*sin(dr*.5+cellPh))*w2;
    vec2 lr=rot(th)*lc+vOff,g=cid+.5+lr;
    float sq=max(abs(lr.x),abs(lr.y)),cr=length(lc);
    float sna=lr.y/max(length(lr),1e-4);   // sin of the eye's angle, without an atan
    // seamless spiral rings: (1.-asw) equals 1.0 continuously on every border while coiling cleanly inside each eye.
    // (26 Nov, Claude: the coil's angle comes from cos(PI*g), which winds once round every eye, alternating
    // direction like the gears, and is continuous across the cell borders, so a whole number of arms needs no fade
    // and leaves no seam on the atan line)
    vec2 cg=cos(PI*g);
    float spiralW=(1.-asw)*9.2-oAtan(cg)/TAU*mix(2.,4.,b1)-uP3.y*.72;
    oJ=-mix(2.,4.,b1)*b0*(1.-b2)*step(cg.y,0.);
    oF=mix(mix((g.x+g.y)*.7071/oP+.28*sin((g.x-g.y)*4.+dr*.4)-uP3.y*.45,spiralW,b0),sq/oP-uP3.y,b2);
    oG=(g.x-g.y)*.7071/(oPc*1.18)+.21*vMask*sna;
    oC=.48*asw+.11*vMask*sna+.10*(q.x+q.y);
    oS=(.74+.32*cos(th*1.6+oAtan(lc))*vMask)*smoothstep(.008,.06,cr);
    oSp=pow(max(asw,0.),1.75)*(.55+.45*sin(th*2.-uP3.y))*(.78+.58*L);
    oRm=exp(-cr*6.8)*vMask*(.80+.58*L)+.24*sw*sw;oL=L;
  }
  if(abs(m-3.)<.5){
    // 3 MOIRE: organic curved liquid interference fringes rolling over breathing 3D velvet hills (100% seamless)
    vec2 r=mix(q,vec2(q.y,-q.x),b1);
    float L=oBand(r.x+2.5*r.y);
    vec2 rCurv=r+vec2(.11*sin(r.y*1.65+dr*.52),.13*cos(r.x*1.45-dr*.44))*(.65+.55*W);
    vec2 qb=rot(.055+.065*b2+.055*uP3.z+.045*sin(dr*.36))*rCurv;
    vec2 sn=sin(PI*rCurv+vec2(dr*.32,-dr*.26));
    float hill=mix(sn.x*sn.y,.5*(cos(TAU*rCurv.x+dr*.4)+cos(TAU*rCurv.y-dr*.35))*.5,b0);
    float bf=(.14+.22*W)*hill;
    float dl=(qb.y+bf-rCurv.y)/(oP*2.25)-uP3.y*.16,fz=fract(dl*.5);
    float zs=smoothstep(.40,.5,fz)-smoothstep(.90,1.,fz);
    float fold=smoothstep(.04,.35,zs)*(1.-smoothstep(.65,.96,zs));
    oF=rCurv.y/(oP*1.48)+.55*zs-uP3.y*.54;oG=rCurv.x/oPc+.45*hill;
    oC=bf*1.5+.36*zs+.10*(rCurv.x-rCurv.y);
    oS=.76+.32*hill*sign(bf+1e-4)*min(abs(bf)*6.,1.);
    oSp=(.38*max(hill,0.)+.72*fold)*(.58+.52*L);
    oRm=.40*fold+.24*max(hill,0.);oL=L;
  }
  if(abs(m-4.)<.5){
    // 4 NEST: breathing 3D neon glass pyramids, diamonds & cones — smooth valley bevels across cell borders
    vec2 cid=floor(q+.5),l=q-cid;float par=mod(cid.x+cid.y,2.);
    float n=max(abs(l.x),abs(l.y))*2.,inC=smoothstep(1.,.72,n);
    float Lc=oBand(cid.x+3.*cid.y),Lg=oBand(q.x+2.3*q.y),L=mix(Lg,Lc,inC);
    vec2 dv=cid-uP2.xy;float dl=length(dv);
    float wPh=cid.x*1.15+cid.y*.85;
    vec2 sway=.095*(.55+.65*W)*vec2(sin(dr*.62+wPh),cos(dr*.51-wPh*.9));
    vec2 o=dv/max(dl,1e-3)*min(dl*.42,1.)*(.09+.14*W)*(.5+.8*Lc)*mix(1.,-1.,b2)+sway;
    vec2 d=l-o*(1.-n);
    float nv=mod(v,3.);
    vec3 nm=max(1.-abs(nv-vec3(0.,1.,2.)),0.);
    float ds=nm.x*max(abs(d.x),abs(d.y))+nm.y*(abs(d.x)+abs(d.y))*.7071+nm.z*length(d);
    float fCurv=.024*(.6+.6*W)*(1.-n)*sin(oAtan(d)*4.+uP3.z*1.2+ds*9.-dr*.7);
    oF=(ds+fCurv)/oP-uP3.y;oG=(q.x-q.y)/(oPc*.8)+fCurv*4.;
    vec2 fx=mix(vec2(0.,sign(d.y)),vec2(sign(d.x),0.),step(abs(d.y),abs(d.x)));
    vec2 nr=nm.x*fx+nm.y*sign(d)*.7071+nm.z*d/max(length(d),1e-3);
    float lit=dot(nr,vec2(-.58,.81))*inC;
    float ridge=nm.x*exp(-abs(abs(d.x)-abs(d.y))*20.)+nm.y*exp(-min(abs(d.x),abs(d.y))*20.)+nm.z*exp(-length(d)*8.5);
    oS=(.72+.38*lit*(.48+.52*min(length(o)*8.,1.)))*(.7+.3*(1.-n*.4));
    oSp=(.48*max(lit,0.)+.66*exp(-ds*7.2)*inC)*(.62+.52*L);
    oRm=ridge*(.58+.48*L)*smoothstep(.02,.12,ds)*inC+.38*exp(-ds*9.5);
    oC=.56*ds+.24*par*inC+.12*inC*dot(nr,vec2(.7,-.7))+.09*(q.x-q.y);oL=L;
  }
  if(abs(m-5.)<.5){
    // 5 TUNNEL: spiraling luminous tubular portals plunging into swaying vanishing points with sculpted bevel seams
    vec2 cid=floor(q+.5),l=q-cid;float par=mod(cid.x+cid.y,2.);
    float nv=mod(v,3.),tw=mod(floor(v/3.),2.),ck=mod(floor(v/6.),2.);
    vec3 nm=max(1.-abs(nv-vec3(0.,1.,2.)),0.);
    float n0=pow(max(pow(max(abs(l.x),1e-4),3.2)+pow(max(abs(l.y),1e-4),3.2),1e-6),.3125)*2.,dp0=-log(max(n0,1e-3));
    float inT=smoothstep(.98,.80,n0);
    float Lc=oBand(cid.x+3.*cid.y),Lg=oBand(q.x+2.3*q.y),L=mix(Lg,Lc,inT);
    vec2 dv=cid-uP2.xy;float dl=length(dv);
    float cPh=cid.x*1.5-cid.y*1.3;
    vec2 sway=.085*vec2(sin(dr*.55+cPh),cos(dr*.46+cPh*.8));
    vec2 l2=l+(dv/max(dl,1e-3)*min(dl*.38,1.)*(.11+.1*W)+sway)*(1.-min(n0,1.));
    float twistAmt=(.20+.34*tw)*dp0*(.38+.30*uP3.z+.26*W+.14*sin(dr*.4+cPh))*(par*2.-1.);
    vec2 lr=rot(twistAmt)*l2;
    vec2 ld=mix(lr,vec2(lr.x+lr.y,lr.y-lr.x)*.7071,nm.y);
    vec2 al=abs(ld);float sx=step(al.y,al.x);
    float n=mix(pow(max(pow(max(al.x,1e-4),2.8)+pow(max(al.y,1e-4),2.8),1e-6),.357)*2.,length(lr)*2.,nm.z);
    float dp=-log(max(n,1e-3));
    float tq=mix(ld.x/max(al.y,1e-4),ld.y/max(al.x,1e-4),sx);
    float rn=mix(4.,6.,b3);
    // (26 Nov, Claude) the corkscrew runs on a coordinate that goes once round the corridor's walls (8 per turn,
    // continuous at every corner; the raw wall slope jumped by 2 at two corners and tore the rungs there), with a
    // whole number of turns, and round corridors wind whole turns of the angle: no seam anywhere
    float tw8=mix(mix(6.+tq,2.-tq,step(0.,ld.y)),mix(4.-tq,tq,step(0.,ld.x)),sx);
    float cork=(par*2.-1.)*mix(mix(4.,10.,ck)*.125*tw8,mix(2.,4.,ck)*oAtan(lr)/TAU,nm.z);
    oF=dp*(3.2+1.25*W*L)+cork-uP3.y*1.55;
    float jT=step(4.,tw8),jR=step(lr.y,0.);
    oJ=(par*2.-1.)*mix(-mix(4.,10.,ck)*jT,mix(2.,4.,ck)*jR,nm.z);
    oG=mix(tw8,oAtan(lr)/TAU*8.,nm.z)*rn*.5;
    vec2 fx=mix(vec2(0.,sign(ld.y)),vec2(sign(ld.x),0.),sx);
    fx=mix(fx,vec2(fx.x-fx.y,fx.x+fx.y)*.7071,nm.y);
    fx=mix(fx,lr/max(length(lr),1e-4),nm.z);
    float wl=.72+.34*dot(fx,vec2(-.58,.81));
    float vpGlow=exp(-n*4.8)*(.78+.56*L);
    float seam=(1.-nm.z)*exp(-abs(al.x-al.y)*18.)*smoothstep(.96,.76,n0);
    oS=wl*(.34+.66*smoothstep(0.,.58,n))*smoothstep(.98,.92,n0);
    oSp=(pow(max(dot(fx,vec2(-.58,.81)),0.),2.)*smoothstep(.1,.7,n)*(.58+.46*L)+vpGlow*.38)*inT;
    oRm=(vpGlow*.86+seam*.54)*inT;
    oC=dp*.28+.08*(q.x+q.y)+.12*inT*dot(fx,vec2(.8,.6))-uP3.y*.06;oL=L;
  }
  if(abs(m-6.)<.5){
    // 6 QUASI: iridescent liquid-crystal rosettes and quasi-crystal stars from three to six rotating plane waves
    float nd=3.+mod(v,4.),k=TAU/mix(1.15,.85,b2),f=0.,f2=0.;
    float rotDrift=.09*uP3.z+.06*sin(dr*.28);
    // (25 Nov, Claude: no break in the loop, the unused waves are weighted out; same picture, lighter on Direct3D)
    for(int j=0;j<6;j++){
      float aj=float(j)*PI/nd+.3+rotDrift,sj=mod(float(j),2.)*2.-1.,on=step(float(j)+.5,nd);
      float pj=dot(q,vec2(cos(aj),sin(aj)));
      f+=on*cos(k*pj+sj*(uP3.y*.65+W*1.15));
      f2+=on*cos(k*1.12*pj-sj*uP3.y*.45+1.7+dr*.3);
    }
    float fn=f/nd,fn2=f2/nd;
    oL=oBand(f*1.4+6.);
    oF=f*1.72*(1.-.45*lod);oG=f2*1.72*(1.-.45*lod);
    oC=fn*.48+fn2*.26+.08*nd;
    oS=.74+.34*clamp(fn*1.35,-1.,1.);
    oSp=pow(max(abs(fn),0.),2.1)*(1.05+.55*oL);
    oRm=pow(max(fn,0.),2.5)*.76+.24*fn2*fn2;
  }
  if(abs(m-7.)<.5){
    // 7 HYPER: C-infinity periodic hyperbolic saddle lattice — mathematically zero tile seams at every scale!
    float L=oBand(q.x+2.3*q.y);
    float K=mix(2.6,3.8,b1)*(1.+.26*W*(.5+L))*(1.-.42*lod);
    vec2 qp=q+.06*vec2(sin(q.y*PI+dr*.52),cos(q.x*PI-dr*.44));
    float cx=cos(TAU*qp.x),cy=cos(TAU*qp.y),sx=sin(TAU*qp.x),sy=sin(TAU*qp.y);
    float u=(cx-cy)*K,w=2.*sx*sy*K;
    float sad=(cx-cy)*.68;
    // glowing radiant cores smoothly centered at every saddle & dual saddle (pure trig, zero floor!)
    float coreA=pow(max(.25*(1.+cx)*(1.+cy),0.),4.),coreB=pow(max(.25*(1.-cx)*(1.-cy),0.),4.);
    float core=coreA+coreB;
    float asym=exp(-abs(sx*sy)*8.)*(1.-.4*core);
    float twA=.48*uP3.z+.36*W+.38*sin(qp.x*1.3+qp.y*1.1+dr*.46);
    float hRot=u*cos(twA)+w*sin(twA);
    float hFlow=mix(mix(u,abs(w),b0),hRot,mix(.48,1.,1.-b2));
    oF=hFlow-uP3.y*.60;oG=mix(w,u,b0)*.65-uP3.y*.22;
    oC=.44*sad+.26*(coreA-coreB)+.11*(qp.x+qp.y);
    oS=(.72+.36*clamp(sad,-1.,1.))*(.74+.26*(1.-.5*core));
    oSp=(pow(max(abs(sad),0.),2.)*.62+core*.92)*(.64+.52*L);
    oRm=core*(.82+.48*L)+asym*.34;oL=L;
  }
  if(abs(m-8.)<.5){
    // 8 FRET: sculpted Art-Nouveau curved neon labyrinth coils — boundary-safe flexing medallions (zero tile seams!)
    vec2 cid=floor(q+.5),l=q-cid;float par=mod(cid.x+cid.y,2.);
    float boxN=max(abs(l.x),abs(l.y))*2.,inF=smoothstep(.98,.72,boxN);
    float Lc=oBand(cid.x+3.*cid.y),Lg=oBand(q.x+2.3*q.y),L=mix(Lg,Lc,inF);
    float chir=mix(1.,par*2.-1.,b0),arms=1.+b1,cPh=cid.x*1.4-cid.y*1.9,rC=length(l);
    // rotational flex vanishes smoothly at cell edge (boxN -> 1) so borders never tear
    float flexA=(.28*sin(dr*.50+cPh)+.36*uP3.z+.22*W*Lc)*smoothstep(1.,.22,boxN)*chir;
    vec2 lf=rot(flexA)*l;
    vec2 af=abs(lf);
    float squircle=pow(max(pow(max(af.x,1e-4),2.5)+pow(max(af.y,1e-4),2.5),1e-6),.4)*2.;
    float n=mix(squircle,(af.x+af.y)*1.36,b2);
    float t=fract((oAtan(lf)-mix(2.3562,3.1416,b2))/TAU);
    float wv=smoothstep(.94,.70,n);
    oF=n*mix(8.5,11.5,b3)+chir*arms*wv*t-uP3.y*.64;oG=(q.x+q.y)/oPc+t*14.*wv;
    vec2 fx=mix(vec2(0.,sign(lf.y)),vec2(sign(lf.x),0.),step(af.y,af.x));
    float lit=dot(fx,vec2(-.58,.81))*inF;
    float corner=mix(exp(-abs(af.x-af.y)*18.),exp(-min(af.x,af.y)*18.),b2)*inF;
    oS=(.72+.32*lit*(.55+.55*W))*(.68+.32*(1.-n*.38))*smoothstep(1.,.88,boxN);
    oSp=(.48*max(lit,0.)+.68*exp(-rC*9.0))*inF*(.62+.48*L);
    oRm=corner*.44+exp(-rC*9.5)*(.76+.50*L);
    oC=.48*n+.24*par*inF+.20*t*wv+.09*(q.x-q.y);oL=L;
  }
  if(abs(m-9.)<.5){
    // 9 CAUSTIC: liquid-mercury acoustic interference lenses & orbiting prism wavefronts with iridescent caustic ridges
    float t=dr*.44+uP3.y*.16,tw=.65+.75*W;
    vec2 qr=(q-uP2.xy)*mix(.92,1.28,b3);
    vec2 c0=vec2(-.58*cos(t*.67)+.22*sin(t*.43),.36*sin(t*.79+.4));
    vec2 c1=vec2(.60*cos(t*.53+1.3),-.38*sin(t*.71+.9));
    vec2 c2=vec2(.22*sin(t*.89+2.2),.50*cos(t*.61-1.1));
    vec2 pool=fract(q*.48+.15*vec2(sin(q.y*1.25+t),cos(q.x*1.15-t*1.1)))-.5;
    float d0=length(qr-c0),d1=length(qr-c1),d2=length(qr-c2),dp=length(pool);
    float k0=mix(5.0,7.2,b0)*(1.-.38*lod);
    float w0=sin(d0*k0-uP3.y*1.35+tw*sin(d1*2.8+uP3.z*.7));
    float w1=sin(d1*k0*1.16+uP3.y*1.05+tw*cos(d2*2.6-uP3.z*.6));
    float w2=cos(d2*k0*.86-uP3.y*.85+uP3.z*1.1+mix(1.6,3.2,b1)*dp);
    float caust=(w0+w1+w2)*.58;
    float focus=exp(-abs(w0-w1)*2.9)+.68*exp(-abs(w1+w2)*2.7);
    float L=oBand((caust+3.5)*1.8);
    float angC=oAtan(vec2(w0-w2,w1-w0))/TAU;
    oF=caust*mix(3.4,4.8,b2)+.38*sin(dp*TAU*2.-uP3.y*.9)-uP3.y*.42;
    oG=(w0-w1)*mix(2.5,3.7,b2)+angC*3.-uP3.y*.28;
    oX=mix(.36,.64,b1)*smoothstep(.25,1.05,focus)*(1.-.42*lod);
    oC=.34*caust+.12*(w1-w0)/max(length(vec2(w0-w2,w1-w0)),1e-4)+.20*focus+.10*(qr.x-qr.y);
    oS=.68+.36*clamp(caust*.88,-1.,1.)+.18*min(focus,1.2);
    oSp=(pow(max(min(focus,1.3)*.58,0.),2.1)+.48*pow(max(caust*.62,0.),3.))*(.74+.54*L);
    oRm=min(focus,1.3)*.54*(.64+.52*L)+.24*pow(max(1.-dp*2.,0.),2.);
    oL=L;
  }
  if(abs(m-10.)<.5){
    // 10 ZEBRA: flowing multi-octave liquid-marble topographic silk contours with glossy swells & drifting raised eyes
    vec2 r=q*mix(.8,.55,b3),cid=floor(q+.5),l0=q-cid;
    float cPh=cid.x*1.8-cid.y*1.4;
    vec2 l=l0-.065*vec2(sin(dr*.52+cPh),cos(dr*.46+cPh*.8));
    float t=uP3.y*.105+dr*.12,wa=.48+.36*W;
    vec2 wq=r+wa*vec2(sin(r.y*1.7+t+sin(r.x*.9+uP3.z*.4)),sin(r.x*1.5-t*1.3+cos(r.y*1.1-uP3.z*.4)));
    float h=sin(wq.x*1.3)+sin(wq.y*1.1+wq.x*.4)+.62*sin((wq.x-wq.y)*.9+t);
    float L=oBand(h*1.4+4.);
    float eye=b2*exp(-dot(l,l)*7.2)*smoothstep(.49,.18,length(l0));
    h+=eye*(1.35+.82*W*L);
    float k=mix(6.8,9.2,b1);
    float h2=h+b0*.54*sin(wq.x*2.2-wq.y*1.9+t*1.45);
    oF=h2*k-uP3.y*.42;
    oG=(cos(wq.x*1.2-wq.y)+.7*sin(wq.y*.8+wq.x*1.4-t))*k*.4;
    oC=h2*.20+.10*sin(wq.x-wq.y)+.26*eye;
    oS=.74+.32*sin(h2*1.65)+.26*eye;
    oSp=(pow(max(sin(h2*1.65+.6),0.),3.)*.65+eye*(1.05+.55*L))*(.64+.52*L);
    oRm=eye*.84+.28*pow(max(cos(h2*1.2),0.),3.);oL=L;
  }
  if(abs(m-11.)<.5){
    // 11 BLOCKS: undulating Escher crystal monoliths on a liquid hex wave with nested diamond ripples & glowing bevels
    vec2 s=q*mix(1.8,2.4,b3);
    s+=.12*(.55+.65*W)*vec2(sin(q.y*1.35+dr*.58),cos(q.x*1.2-dr*.48));
    vec2 HX=vec2(1.,1.7320508);
    vec2 ha=mod(s,HX)-.5*HX,hb=mod(s-.5*HX,HX)-.5*HX;
    vec2 p=mix(hb,ha,step(dot(ha,ha),dot(hb,hb))),hc=s-p;
    float row=floor(hc.y/.8660254+.5);
    p.y*=mix(1.,mod(row,2.)*2.-1.,b2);
    float A=p.x+1.7320508*p.y,B=-p.x+1.7320508*p.y;
    float top=step(0.,A)*step(0.,B),lf=(1.-top)*step(p.x,0.),rt=(1.-top)*(1.-lf);
    vec2 uv=top*vec2(A,B)+lf*vec2(-2.*p.x,-p.x-1.7320508*p.y)+rt*vec2(2.*p.x,p.x-1.7320508*p.y);
    float uu=mix(uv.x,uv.y,lf),vv=mix(uv.y,uv.x,lf);
    float hPulse=.5+.5*sin(hc.x*1.65+row*2.05+dr*.72);
    float nestD=max(abs(uv.x-.5),abs(uv.y-.5))*2.;
    float silkW=uu+.19*sin(vv*TAU+uP3.y*.85+row+dr*.4);
    oF=mix(mix(silkW,nestD,b0),length(uv-.5)*2.1,b1)*(6.2+.6*hPulse*W)-uP3.y*.58;oG=vv*6.4;
    float L=oBand(hc.x*1.6+row*2.2+64.),k=(.35+.32*W)*(.6+.6*L);
    float eDist=min(min(uv.x,uv.y),min(max(1.-uv.x,0.),max(1.-uv.y,0.)));
    float bevel=exp(-eDist*22.);
    oS=max(top*(1.04+.18*hPulse+.12*(1.-.5*(uv.x+uv.y)))+lf*(.90-.38*k)+rt*(.66-.42*k),.22)*smoothstep(0.,.045,min(uv.x,uv.y));
    float topGlint=pow(max(1.-length(uv-vec2(.35,.35)),0.),2.);
    oSp=top*(.52+.56*topGlint)*(.64+.52*L)+lf*.28*L;
    oRm=bevel*(.88+.58*L)*(.75+.35*hPulse);
    oC=.33*(lf+2.*rt)+.16*(uv.x+uv.y)+.09*row+.05*hc.x+.08*hPulse;oL=L;
  }
  if(abs(m-12.)<.5){
    // 12 DOTS: glossy 3D Vasarely crystal orbs — seamless dot lattice & boundary-safe crown breathing (zero tile seams!)
    float rw=floor(q.y+.5);vec2 qq=q-vec2(.5*mod(rw,2.)*b0,0.);
    vec2 cid=floor(qq+.5),l=qq-cid;
    float Lc=oBand(cid.x+3.*cid.y),Lg=oBand(q.x+2.3*q.y),par=mod(cid.x+cid.y,2.),cPh=cid.x*1.9+cid.y*2.1;
    float R=.455+.025*sin(dr*.62+cPh),r2=dot(l,l),u=max(1.-r2/(R*R),0.),zn=sqrt(u);
    float spM=smoothstep(0.,.18,u);
    float k=clamp((.32+.34*W)*(.48+.8*Lc),0.,.54);
    vec2 ls=rot((.34*uP3.z+.22*sin(dr*.48+cPh))*u*(par*2.-1.))*l;
    vec2 g=(cid+ls*(1.-k*u))*8.6;g=mix(g,vec2(g.x+g.y,g.y-g.x)*.7071,b1)+vec2(.18*sin(dr*.5),uP3.y*.52);
    vec2 f=fract(g)-.5,af=abs(f);
    float dd=mix(mix(length(f),max(af.x,af.y)*1.1,b3),(af.x+af.y)*.78,b2*(1.-b3));
    float rad=.21+(.15+.08*W)*u;
    oF=min(.5*dd/rad,.999);oDt=1.;
    oG=g.y*2.;
    vec3 n=vec3(l/max(R,1e-3),zn);
    vec3 lDir=normalize(vec3(-.5+.14*sin(dr*.38),.62,.6)),hDir=normalize(lDir+vec3(0.,0.,1.));
    oS=mix(.66,.36+.90*pow(max(dot(n,lDir),0.),1.15),spM);
    oSp=pow(max(dot(n,hDir),0.),15.)*spM*(1.18+.56*Lc)+.34*(1.-smoothstep(0.,.24,dd))*spM;
    oRm=pow(max(1.-zn,0.),2.5)*spM*(.78+.52*Lc);
    oC=.46*(1.-zn)*spM+.18*par*spM+.08*(q.x+q.y)+.09*spM*dot(n.xy,vec2(.7,-.7));
    oL=mix(Lg,Lc,spM);
  }
  if(abs(m-13.)<.5){
    // 13 SPIRAL: hypnotic coiled liquid-neon springs in breathing bezel medallions on seamless undulating silk waves
    vec2 cid=floor(q+.5),l=q-cid;float par=mod(cid.x+cid.y,2.),cPh=cid.x*1.9+cid.y*2.3;
    float Lc=oBand(cid.x+3.*cid.y),Lg=oBand(q.x+2.3*q.y);
    float r=length(l),a=oAtan(l)/TAU;
    float arms=1.+b0+2.*b1,ch=mix(1.,par*2.-1.,b2);
    float spi=mix(r*(13.+5.2*W*Lc),log(max(r,1e-3))*(4.5+1.6*W*Lc),b3)+ch*(arms*a-uP3.y+.18*sin(r*12.-dr*.8));
    float mRad=.43+.022*sin(dr*.65+cPh)+.014*min(W,1.3)*Lc;
    float inD=step(r,mRad);
    float bezel=exp(-abs(r-mRad)*44.),hub=exp(-r*12.5)*inD;
    float bgWave=(q.x-q.y)*.7071+.11*sin((q.x+q.y)*1.75-dr*.55);
    oF=mix(bgWave/(oP*1.2)+uP3.y*.54,spi,inD);
    oJ=inD*step(l.y,0.)*ch*arms;
    oG=mix((q.x+q.y)*.7071/oPc,a*arms*8.+r*5.,inD);
    oS=mix(.66,.76+.32*cos(TAU*a-.8+spi*.22),inD)*smoothstep(.005,.02,abs(r-mRad))*smoothstep(.01,.05,r);
    oSp=inD*(.56*pow(max(cos(TAU*a-.7),0.),3.)+.58*hub)*(.66+.52*Lc);
    oRm=bezel*(.68+.46*Lc)+hub*.76;
    oC=mix(.54+.08*(q.x+q.y)+.05*sin(bgWave*3.),.56*r+.095*ch*l.y/max(r,1e-4)+.24*par,inD);
    oL=mix(Lg,Lc,inD);
  }
  if(abs(m-14.)<.5){
    // 14 CHEVRON: 3D folded accordion-silk waves & BLAZE sunburst medallions — zero horizontal row cut lines!
    vec2 r=mix(q,vec2(q.y,-q.x),b0);
    r.y+=.08*sin(r.x*1.2+dr*.48)*(.5+.5*W);
    float row=floor(r.y+.5),ry=r.y-row,sg=mod(row,2.)*2.-1.;
    float L=oBand(r.y*2.4+r.x*.6),env=cos(PI*ry);env*=env;
    float xx=r.x/.34-sg*uP3.y*.38+.12*sin(row*1.4+dr*.4);
    float zz=mix(abs(fract(xx)-.5)*4.-1.,cos(TAU*xx),b1);
    float slope=mix(step(.5,fract(xx))*2.-1.,-sin(TAU*xx),b1);
    float A=(.06+.10*W*(.35+.9*L))*env*mix(1.,sg,b3);
    vec2 cid=floor(q+.5),l=q-cid;float pr=mod(cid.x+cid.y,2.)*2.-1.,rr=length(l),an=oAtan(l)/TAU;
    float cPh=cid.x*1.7-cid.y*2.1;
    float tb=abs(fract(an*mix(12.,16.,b3)+rr*3.2*pr+(uP3.y*.22+.06*uP3.z)*pr)-.5)*4.-1.;
    float LB=oBand(cid.x+3.*cid.y);
    float dRad=.435+.022*sin(dr*.6+cPh);
    float inD=b2*step(rr,dRad);
    oL=mix(L,LB,inD);
    oF=mix((r.y+A*zz)/(oP*1.15),(rr+(.018+.022*W*(.5+LB))*tb*smoothstep(0.,.15,rr))/(oP*.85)-uP3.y*pr,inD);
    oG=mix(r.x/oPc,an*20.,inD);
    float crest=pow(max(abs(zz),0.),2.1)*env;
    oS=mix(.76+.30*slope*env,.74+.34*tb,inD)*mix(1.,smoothstep(.005,.02,abs(rr-dRad-.007))*mix(1.,smoothstep(.015,.06,rr),inD),b2);
    oSp=mix(crest*.78,pow(max(tb,0.),2.)*.78+exp(-rr*11.5)*.64,inD)*(.62+.52*oL);
    oRm=mix(.24*crest,exp(-abs(rr-dRad-.007)*40.)*.68+exp(-rr*10.5)*.72,inD);
    oC=mix(.24*r.y+.15*zz*env+.08*r.x,.66*rr+.24*pr+.07*l.y/max(rr,1e-4),inD);
  }
  if(abs(m-15.)<.5){
    // 15 WARP: grand hypnotic log-polar hyperspace portal rushing from an asymmetric figure-8 wandering focal core
    float t=uP3.y*.068+dr*.18;
    vec2 qc=q-uP2.xy-vec2(.42*sin(t*1.1),.26*sin(t*2.2+.7)),aq=abs(qc);
    vec4 sm=max(1.-abs(mod(v,4.)-vec4(0.,1.,2.,3.)),0.);
    float r=sm.x*length(qc)+sm.y*max(aq.x,aq.y)+sm.z*max(aq.x*.866+aq.y*.5,aq.y)+sm.w*max(max(aq.x,aq.y),(aq.x+aq.y)*.7071);
    float lr=log(max(r,1e-4)),an=oAtan(qc)/TAU;
    float N=mix(18.,26.,b2),K=N/TAU;
    oL=oBand(lr*K*.45+64.);
    float ripple=.16*W*sin(an*TAU*3.+lr*2.-uP3.y*.9);
    float spiralArm=(1.-b3)*(an*mix(6.,10.,b2)+(.48*W+.44*uP3.z)*lr*K*.38);
    oF=lr*K*(1.+.45*b3)+spiralArm+ripple-uP3.y*1.28;
    oJ=(1.-b3)*mix(6.,10.,b2)*step(qc.y,0.);
    oG=an*N+(.48*W+.44*uP3.z)*lr*K;
    float coreG=exp(-r*3.6)*(1.+.68*W);
    oS=(.74+.30*cos(an*TAU*2.-1.+lr*.35))*smoothstep(.012,.18,r);
    oSp=(pow(max(cos(an*TAU*2.-.8+lr*.3),0.),3.)*.68+coreG*.78)*(.62+.52*oL);
    oRm=coreG*.92+.24*(1.-smoothstep(.1,1.2,r));
    oC=lr*.24+.14*sin(an*TAU+lr*.35)-uP3.y*.06;
  }
  oS2=mix(oS2,oS,step(oS2,-.5));
}
// LIVING ASYMMETRIC COMPOSITIONAL PORTALS: floating crystalline optical windows of varied sizes & organic off-center
// placements, each revealing a contrasting harmonic scale, counter-flow, and complementary neon chord inside a glowing
// beveled frame. Bounded strictly inside each cell so zero portal ever clips. w = mode + 6 x shape + 36 x spacing.
float oWe,oWi,oWs,oWb,oWn,oWc;
vec2 oWt(vec2 l,vec4 mm,float sc,float ph,float dir){
  float a1=1.5707963+.20*sin(uM2[1].x*.45+ph);
  return mm.x*(rot(a1)*l)+(mm.y+mm.z)*l*sc+mm.w*(rot(uM2[1].x*dir+ph)*l)+(1.-mm.x-mm.y-mm.z-mm.w)*l;
}
vec2 oWin(vec2 q,float w){
  float md=mod(w,6.),sh=mod(floor(w/6.),6.),pd=mod(floor(w/36.),3.),P=1.+pd,on=step(.5,md);
  vec2 qCell=q/P+.5*step(pd,.5);
  vec2 cid=floor(qCell);
  vec2 l0=(fract(qCell)-.5)*P;
  float hA=h21(cid+vec2(3.17,7.41)),hB=h21(cid.yx+vec2(11.3,2.89)),hC=h21(cid*1.37+vec2(5.2,9.7));
  float cellOn=on*step(.22,hC);
  float dr=uM2[1].z;
  vec2 jOff=((vec2(hA,hB)-.5)*.14+.025*vec2(sin(dr*.48+hA*TAU),cos(dr*.41+hB*TAU)))*P;
  vec2 l=l0-jOff;
  float R=P*.23*mix(.70,1.12,hA)*(1.+.12*min(uP3.x,1.3));
  vec3 sa=max(1.-abs(sh-vec3(0.,1.,2.)),0.),sb=max(1.-abs(sh-vec3(3.,4.,5.)),0.);
  vec2 al=abs(l);float ln=length(l);
  float eye=length(vec2(al.x*.92,al.y*1.38));
  float ds=sa.x*ln+sa.y*max(al.x,al.y)*1.08+sa.z*(al.x+al.y)*.96
          +sb.x*max(al.x*.866+al.y*.5,al.y)*1.08+sb.y*eye+sb.z*(abs(ln-.62*R)+.64*R);
  float sd=ds-R,inn=step(sd,0.)*cellOn,hasIn=step(.44,hA);
  float sd2=ds-.52*R,in2=inn*hasIn*step(sd2,0.);
  oWe=mix(9.,mix(sd,sd2,inn*hasIn*step(abs(sd2),abs(sd))),cellOn);
  oWb=(.020+.011*P)*cellOn;
  oWi=inn+in2;
  vec4 mm=max(1.-abs(md-vec4(1.,3.,4.,5.)),0.);
  float sc=mm.y*mix(.44,.62,hB)+mm.z*mix(1.85,2.45,hB)+(1.-mm.y-mm.z)*mix(.82,1.28,hB);
  float ph=hB*TAU,dir=step(.5,hB)*2.-1.;
  vec2 lt=oWt(l,mm,sc,ph,dir);
  lt=mix(lt,oWt(lt,mm,sc,ph+1.57,-dir),in2);
  oWs=mix(1.,sc,inn)*mix(1.,sc,in2);
  oWn=.5*(inn+in2)*max(1.-abs(md-2.),0.)+.32*inn*(hA-.5);
  // bold complementary chord shift inside every crystalline portal so portals glow in contrasting neon registers
  oWc=(.38+.26*hB)*inn+.28*in2;
  vec2 pShift=inn*vec2(hA-.5,hB-.5)*.72*P;
  return mix(q,q-l0+jOff+lt+pShift,inn);
}
void realm(){
  vec2 sp=scr();
  float W=uP3.x,flow=uP3.y,sw=uP3.z,sn=uP3.w,dr=uM2[1].z;
  // ASYMMETRIC LIVING OPTICAL FIELD: two counter-orbiting magnifying/pinch vortices + sweeping diagonal S-currents
  vec2 c1=vec2(-.44*cos(dr*.29)-.16*sin(dr*.19+1.1),.24*sin(dr*.37+.4));
  vec2 c2=vec2(.46*cos(dr*.26+.65)+.14*cos(dr*.17-.7),-.25*sin(dr*.33+1.3));
  vec2 d1=sp-c1,d2=sp-c2;
  float g1=exp(-dot(d1,d1)*2.2),g2=exp(-dot(d2,d2)*2.6);
  float mag1=(.18+.15*W)*g1,mag2=(.14+.12*W)*g2;
  float crl1=(.11+.22*sw)*g1,crl2=(.13+.24*sw)*g2;
  vec2 lensD=-mag1*d1+crl1*vec2(-d1.y,d1.x)+mag2*d2-crl2*vec2(-d2.y,d2.x);
  float cPh=dr*.62+flow*.18;
  vec2 sCur=vec2(sin(sp.y*2.5+sp.x*.9+cPh)*(.048+.042*W),cos(sp.x*2.1-sp.y*1.1-cPh*.82)*(.052+.046*W));
  // kick: lush chromatic optical pressure swells gliding outward from a drifting focal center like liquid-mercury ripples
  vec2 kOrig=vec2(.26*sin(dr*.34+.5),.16*cos(dr*.27-.4));
  vec2 kVec=sp-kOrig;
  float kDist=length(kVec);
  vec2 kDir=kVec/max(kDist,.04);
  float rs=kDist/.19;
  vec3 rk=rs-vec3(uM1[0].x,uM1[0].z,uM1[1].y)*7.2;
  vec3 kAmp=vec3(uM1[0].y,uM1[1].x,uM1[1].z);
  vec3 kExp=exp(-rk*rk*.68);
  float rg=dot(kAmp,kExp);
  float kSlope=dot(kAmp,-rk*kExp);
  vec2 kWarp=kDir*(.05*kSlope);
  vec2 spW=sp+lensD+sCur+kWarp;
  vec2 qBase=uP2.xy+rot(uP2.z)*(spW/uZoom*uP2.w);
  vec2 wSwell=(.14+.12*W)*vec2(sin(qBase.y*.42+qBase.x*.21+dr*.48),cos(qBase.x*.36-qBase.y*.24-dr*.39));
  vec2 q=qBase+wSwell;
  float px0=max(length(fwidth(q))*.7071,1e-4);
  vec2 qa=oWin(q,floor(uP1.x/4096.));
  float weA=oWe,wbA=oWb,wiA=oWi,wnA=oWn,wcA=oWc;
  oPx=px0*oWs;
  oMotif(qa,uP1.x);
  float JA=oJ;
  float F0=oF+wnA,G0=oG+wnA,X0=oX,C0=oC+wcA,S0=oS,T0=oS2,L0=oL,D0=oDt,SP0=oSp,RM0=oRm;
  float weB=weA,wbB=wbA,wiB=wiA,JB=JA;
  // seven travelling transition fronts: 0 figure-by-figure from centre, 1 across, 2 scalloped iris, 3 venetian slats,
  // 4 morph, 5 scattered figures, 6 spiral sweep; smooth fronts (2, 3, 6) cut with a laser prism seam
  float b=0.,st=uM2[0].x,fp=uP1.z*1.35-.12;
  vec2 fd=vec2(cos(uP1.w),sin(uP1.w)),fn=vec2(-fd.y,fd.x);
  vec2 tc=rot(-uP2.z)*(floor(q)+.5-uP2.xy)*uZoom/uP2.w;
  vec4 s1=max(1.-abs(st-vec4(0.,1.,2.,3.)),0.);vec3 s2=max(1.-abs(st-vec3(4.,5.,6.)),0.);
  float an=oAtan(sp)/TAU,sl=length(sp);
  float dsf=s1.x*length(tc)*1.1+s1.y*(dot(tc,fd)*.55+.6)+s1.z*(sl*1.05+.025*sin(an*TAU*12.+uP1.w))
           +s1.w*(dot(sp,fd)*.5+.48+.22*h11(floor(dot(sp,fn)*7.)+uP1.w))+s2.x*.5+s2.y*h21(floor(q)+uP1.w)*1.15
           +s2.z*(fract(an+uP1.w/TAU)*.6+sl*.55);
  float smf=s1.z+s1.w+s2.z,fw=mix(.1,.008,smf);
  if(uP1.z>=0.){
    vec2 qb=oWin(q,floor(uP1.y/4096.));
    weB=oWe;wbB=oWb;wiB=oWi;
    oPx=px0*oWs;
    float wnB=oWn,wcB=oWc;
    oMotif(qb,uP1.y);
    JB=oJ;
    oF+=wnB;oG+=wnB;oC+=wcB;
    b=mix(smoothstep(fp+fw,fp-fw,dsf),smoothstep(.32,.68,uP1.z),s2.x);
  }
  float ph=mix(F0,oF,b),ps=mix(G0,oG,b),xr=mix(X0,oX,b),gc=mix(C0,oC,b),sh=mix(S0,oS,b),sh2=mix(T0,oS2,b),lv=mix(L0,oL,b);
  float dt=mix(D0,oDt,b),sp3=mix(SP0,oSp,b),rm3=mix(RM0,oRm,b);
  float bs=step(.5,b),we=mix(weA,weB,bs),wb=mix(wbA,wbB,bs),wi=mix(wiA,wiB,bs);
  // snare: velvety elastic harmonic wave breathes smoothly across the silk phase (zero jerky sideways step!)
  ph+=.30*sn*sin(sp.x*2.8-sp.y*2.1+dr*.75)*(1.-.45*dt);
  // kick pressure wave softly refracts ribbon phase & swells tube thickness as it rolls past
  ph+=.16*rg*(1.-dt);
  // (25 Nov, Claude) highs: the stripes themselves ripple, straight in quiet passages and wavy as the cymbals and air come
  // in (a change of shape, not of light); two crossing swells drifting with the mids' flow, in view space so they are
  // continuous over every motif's seams
  float hrp=flow*.9+dr*.5;
  ph+=.30*uM1[2].y*(sin(spW.x*4.+spW.y*1.7+hrp)+sin(spW.y*3.8-spW.x*1.6-hrp*.8))*(1.-dt);
  // (25 Nov, Claude) the ink width answers every part of the music: bass and the figure's own band fatten it, the kick
  // ring swells it as it passes, and the highs add a hair
  float d=clamp(.43+.14*W+.20*rg+.08*lv+.02*uM1[2].y,.32,.68);
  // (26 Nov, Claude) footprint without a one-pixel spike on the jump lines: coils and corridors wind whole turns, so
  // their phase jumps by a whole number on one line (the atan line, one corridor corner); each motif also says what
  // its phase would be with that line moved elsewhere (oJ), and the smaller footprint is right everywhere
  float wf=min(fwidth(ph),fwidth(ph+mix(JA,JB,b))),wg=fwidth(ps);
  float a=mix(oStripe(ph,d,wf),oPulse(ph,d,wf),dt),c=oStripe(ps,d,wg);
  float iA=a*(1.-c*xr),iB=c*xr*(1.-a),iX=a*c*xr;
  mat3 PA=oPal(mod(floor(uP1.x/256.),16.)),PB=oPal(mod(floor(uP1.y/256.),16.));
  float hat=uM1[2].x,hi=uM1[2].y,irid=uM2[2].x,eng=uM2[2].y,spk=uM2[2].z;
  // sweeping holographic bar sheen + snare liquid-prism wave gliding organically across crests and portals
  vec2 sd=vec2(cos(uM2[0].z),sin(uM2[0].z));
  float sb=dot(sp,sd)-uM2[0].y,swp=exp(-sb*sb*8.5);
  vec2 snd=vec2(cos(uM2[0].z+1.15),sin(uM2[0].z+1.15));
  float snb=dot(sp,snd)-uM2[1].y,snSwp=exp(-snb*snb*4.0)*sn;
  // silky longitudinal satin-silk energy veins flowing along curved 3D ribbons (ignited by highs!)
  float vA=oVein(ps,wg,flow*1.45+irid*TAU,hi),vB=oVein(ph,wf,-flow*1.45+irid*TAU,hi);
  // wide 3-ink harmonic ocean current: opposite regions of the canvas shimmer across all three neon jewel inks
  float cField=.42*sp.x*cos(irid*.58)+.36*sp.y*sin(irid*.46)
              +.26*sin(sp.x*2.1-sp.y*1.55+irid*1.25)
              +.24*(g1-g2)+.18*rg+.26*sn*(.45+.55*snSwp)+.36*hi*sin(dot(sp,vec2(2.3,-1.7))+dr*.7)
              // (25 Nov, Claude) the colour families stream across the wall with the mids' flow (flow wraps at 200, so
              // this wraps at a whole number of ink cycles: no jump)
              +.055*flow;
  // in a morph each ribbon transitions ink cleanly without passing through grey
  float bc=mix(b,step(h11(floor(ph)+.37*floor(ps)),b),s2.x);
  float gcA=gc+cField+irid*.22+vA*.12,gcB=gc+cField+irid*.22+.34+vB*.12,gcH=gc+cField+irid*.22+.67;
  // (25 Nov, Claude: the two ink sets are blended before the ramp, three ramps instead of six; bc is 0 or 1 almost
  // everywhere, so the picture is the same)
  mat3 PM=PA*(1.-bc)+PB*bc;
  vec3 kA=oGrad(PM,gcA),kB=oGrad(PM,gcB),kH=oGrad(PM,gcH);
  float macroLit=1.+.11*(g1-g2);
  float lift=(.90+.34*lv+.14*eng+.12*W)*(1.+.50*rg+.14*uM1[2].z)*macroLit;
  float hk=max(hat,hi*.68);
  vec4 dA=oDet(ph,d,wf,hk,dt);
  float blA=oBl;
  vec4 dB=oDet(ps,d,wg,hk,0.);
  float blB=oBl*xr;
  float fl=hat*(.26+1.15*swp)+spk*.18*swp+sn*.18;
  float gl=smoothstep(.82,1.08,sh)*(hat*1.10+hi*.55+snSwp*.85);
  // 3rd-accent prism filament cores & iridescent satin-silk veins (flows cyan/gold/turquoise right along warm ribbons!)
  vec3 hotA=mix(kA*1.38,kH*1.34,.40)+kA*.16;
  vec3 hotB=mix(kB*1.38,kH*1.34,.40)+kB*.16;
  vec3 coreA=mix(kA,hotA,.48*dA.z*(.72+.42*hat+.34*hi));
  vec3 coreB=mix(kB,hotB,.48*dB.z*(.72+.42*hat+.34*hi));
  coreA=mix(coreA,kH*1.18,clamp(vA*(.7+.8*hi),0.,.62));
  coreB=mix(coreB,kA*1.18,clamp(vB*(.7+.8*hi),0.,.62));
  float eA=(sh*lift+.76*gl)*dA.y*(1.+vA*.85+(.32+.38*hat+.24*hi)*dA.z)+fl*(dA.w*1.15+dA.z*.32)+rg*dA.w*.58;
  float eB=(sh2*lift+.76*gl)*dB.y*(1.+vB*.85+(.32+.38*hat+.24*hi)*dB.z)*1.12+fl*(dB.w*1.15+dB.z*.32)+rg*dB.w*.58;
  vec3 paper=vec3(.004,.002,.011)+.010*kH*(.2+.8*eng);
  vec3 col=paper+iA*coreA*eA+iB*coreB*eB;
  // dedicated multi-color prism audio highlights: snare sweeps & hi-hat diamond glints fire in vivid 3rd-accent kH/kB!
  col+=kH*(iA*(snSwp*1.35*(dA.w+.42*dA.z)+hat*swp*1.10*dA.w)+iB*(snSwp*1.35*(dB.w+.42*dB.z)+hat*swp*1.10*dB.w));
  col+=kB*rg*(iA*dA.w+iB*dB.w)*.55;
  // translucent sculpted caustic-crystal overlaps (curved liquid interference ridges only)
  float xCore=.24+.52*dA.z*dB.z+.36*sp3;
  col+=iX*mix(kH,oMix(kA,kB,.5),.42)*xCore*lift*(.55+.45*sh);
  // tight saturated velvet neon light-bleed hugging ribbon edges inside dark obsidian valleys
  float dark=clamp(1.-iA-iB-iX,0.,1.);
  col+=dark*(kA*blA+kB*blB)*(.17+.13*lv+.17*W+.21*rg+.10*eng);
  // 3D glossy glass specular glints & iridescent Fresnel rim / bevel glow in pure saturated accent prism hues!
  vec3 specCol=mix(kH,kB,.35+.25*sin(irid*1.7+sp.x*2.5));
  // (25 Nov, Claude: no grey lift on the glints, they stay the ink's own colour)
  col+=specCol*sp3*(.36+.50*hat+.42*hi+.34*rg+.44*snSwp+.18*spk)*(iA+iB+.45*iX+.14*dark);
  // (25 Nov, Claude) the rim / core glows sit on the inks; in the black gaps only a trace of them, so the gaps stay ink
  // black instead of a glowing veil over the pattern
  col+=mix(kH,kB,.42)*rm3*(.32+.26*lv+.36*hat+.32*hi+.36*rg+.56*sn+.58*snSwp)*(1.-.75*dark);
  float hl=max(dA.x,dB.x*xr)*dark;
  col+=kH*hl*(.32+.84*hi+1.22*hat+.48*snSwp+.28*spk);
  // (25 Nov, Claude) a second, deeper wall behind the inks, seen through the black gaps wherever they are a few pixels wide:
  // a lattice of Vasarely target rings at its own scale, gliding at half the camera's pace (parallax: it zooms less than
  // the front wall), rings swelling with the bass and streaming outward with the mids, in the set's third ink
  vec2 qd=uP2.xy*.55+rot(.62-.45*uP2.z)*(spW/pow(uZoom,.55)*uP2.w)*1.9;
  vec2 ldc=fract(qd)-.5;
  float rdk=9.-2.2*W,rdd=length(ldc)*rdk-flow*.55,wdd=rdk*1.9*uP2.w/(uRes.y*pow(uZoom,.55));
  float ringD=oPulse(rdd,.15+.12*hi,wdd)*smoothstep(.45,.2,wdd)*smoothstep(.5,.36,max(abs(ldc.x),abs(ldc.y)));
  float gapW=min((1.-d)/max(wf,1e-4),mix(1e3,(1.-d)/max(wg,1e-4),xr));
  col+=dark*(1.-hl)*smoothstep(5.,12.,gapW)*ringD*mix(kB,kH,.5)*(.30+.22*lv+.25*rg+.30*hat);
#if HD>=1
  // offset luminous screen-print fringe on the shadow edge of every ribbon when the obsidian valley is wide enough
  // (26 Nov, Claude: plain pulses; the fringe only shows where stripes are 5+ px wide, where oStripe is this pulse)
  float fA=oPulse(ph-1.7*wf,d,wf)*(1.-a)*smoothstep(5.,10.,(1.-d)/max(wf,1e-4));
  float fB=oPulse(ps-1.7*wg,d,wg)*(1.-c)*smoothstep(5.,10.,(1.-d)/max(wg,1e-4))*xr;
  col+=dark*(kB*fA+kA*fB)*(.40+.50*hat+.32*hi)*sh;
#endif
  // luminous optical lens glass sheen inside asymmetric portals
  float wSafe=max(wb,1e-4);
  col+=step(.5,wi)*kH*(.035+.055*sn+.05*snSwp+.045*spk+.045*rg)*smoothstep(-wSafe*4.5,0.,we)*step(we,0.);
  // jewel-like glowing beveled optical portal frames with floating 3D drop shadow and chromatic dispersion halo
  float ae=abs(we),frm=clamp((wb-ae)/px0+.5,0.,1.)*step(.001,wb);
  float wShad=(1.-smoothstep(wSafe,wSafe*2.4,ae))*step(.001,wb)*step(0.,we);
  col*=1.-.44*wShad;
  float hw=max(px0*.55,wb*.13);
  float fl1=oBar(we,hw,px0),fl2=oBar(ae-wb*.62,hw*.6,px0)*smoothstep(3.,7.,wb/px0);
  float dOff=wb*(.28+.18*spk+.14*sn);
  float dAf=oBar(we-dOff,hw*.7,px0),dBf=oBar(we+dOff,hw*.7,px0);
  col=mix(col,paper*.7,frm);
  col+=frm*(mix(kH,kB,.25)*fl1*(1.28+1.35*rg+.88*hat+1.05*snSwp+.50*sn)+kB*fl2*.96);
  col+=frm*(kH*dAf+kB*dBf)*(.38+.78*hat+.68*spk+.72*sn)*smoothstep(2.5,7.,wb/px0);
  col+=step(.001,wb)*exp(-ae/max(wb*.75,1e-4))*kH*(.16+.24*rg+.20*hat+.28*sn+.26*snSwp)*(1.-frm);
#if HD>=1
  // close up, a portal bezel gains extra refractive moulding hairlines and luminous jewel beads
  float fl3=oBar(ae-wb*.36,hw*.45,px0)*smoothstep(8.,14.,wb/px0);
  vec2 wq2=fract(q*7.)-.5;
  float bd=smoothstep(.2,.12,length(wq2))*oBar(ae-wb*.82,wb*.1,px0)*smoothstep(10.,16.,wb/px0);
  col+=frm*(kB*fl3*.78+kH*bd*(.60+1.20*hat+.50*hi+.42*spk));
#endif
  // smooth fronts cut old from new with a glowing laser prism seam and soft luminous aura
  float gs=s1.z*1.05+s1.w*.5+s2.z*length(vec2(.6/(TAU*max(sl,.02)),.55));
  float eR=abs(dsf-fp)*uRes.y/max(gs,1e-3),rim=smf*step(0.,uP1.z)*step(uP1.z,.97);
  col=mix(col,paper*.6,rim*smoothstep(5.5,2.4,eR));
  col+=rim*(mix(kH,kB,.25)*1.62*smoothstep(1.8,.45,eR)+kH*.54*exp(-eR*.28));
  // chroma-preserving soft HDR ceiling: keeps blazing neon hue saturation intact with 0.0% pale washout on loud peaks
  float pk=max(col.r,max(col.g,col.b));
  float ex=max(pk-2.05,0.);
  col*=(pk-ex+ex/(1.+ex*.72))/max(pk,1e-4);
  fragColor=vec4(col,0.);
}`;
