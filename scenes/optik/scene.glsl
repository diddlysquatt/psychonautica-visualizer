const R_OPTIK = `
// Desktop print relief. Keep the far black grid and the same plates, clocks and three inks.
// At home the bass lifts a crown or sinks a well. Camera travel separates it from its
// rim. Up close the hat-lit beads above the plate cast their own shadows to lower right.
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
// uP1 = (code A, code B, front progress or -1, front angle); code = motif + 32 x variant + 512 x palette + 8192 x win
// uP2 = (camera x, camera y, camera roll, view scale)  uP3 = (sub/bass W, mid flow, mid swirl, snare prism bloom)
// uP4, uP5 = the eight smoothed band levels            uM1 = kick mercury swells (age, amp) x3, hats, highs, impact
// uM2[0] = (front style, bar sheen pos, sheen angle)   uM2[1] = (portal dial spin, snare sheen pos, organic drift)
// uM2[2] = (iridescence drift, musical energy, prism sparkle)
const float oP=.038,oPc=.0952;   // (28 Nov, Claude: about a fifth finer than before)
float oF,oG,oX,oC,oS,oS2,oL,oPx,oDt,oSp,oRm,oJ;
// smooth periodic 8-band sampler (continuous wrap across band 7 <-> band 0 so zero cell or contour seams ever appear)
float oBand(float i){
  float m=mod(i,8.);
  vec4 d0=min(abs(m-vec4(0.,1.,2.,3.)),8.-abs(m-vec4(0.,1.,2.,3.)));
  vec4 d1=min(abs(m-vec4(4.,5.,6.,7.)),8.-abs(m-vec4(4.,5.,6.,7.)));
  return dot(max(1.-d0,0.),uP4)+dot(max(1.-d1,0.),uP5);
}
// (8 Dec: no ?: here, every call of it was a branch on Direct3D)
float oAtan(vec2 v){return atan(v.y,v.x+1e-5*step(abs(v.x)+abs(v.y),1e-5));}
// twelve curated 3-ink neon jewel sets (sRGB -> linear), picked with a one-hot sum (no branch chain), each balancing
// warm fire/gold/coral against electric cyan/turquoise and ultraviolet/magenta: 0 laser, 1 ultra, 2 ember, 3 miami,
// 4 toxic, 5 inferno, 6 plasma, 7 rave, 8 coral, 9 tango, 10 ruby-aqua, 11 ice-fire. Zero plain blue, yellow, or green.
// (9 Dec 2026, Claude) sixteen DESIGNED ink sets, each a lead ink (about half the inked area), a second (about a third)
// and an accent (the rest), on black, five of them with paper white as the accent. The leads are spread over eight
// families (cobalt 0, 8, 14; emerald 1, 9; yellow 2, 10; orange 3, 11; turquoise 4, 12; violet 5, 13, 15; magenta 6;
// red 7), so magenta and red lead one set each instead of most of them; helpers.js never puts two worlds with the same
// lead family one after the other
const vec3 oCO=vec3(.04,.30,1.),oUM=vec3(.24,.10,1.),oEM=vec3(0.,.96,.40),oYE=vec3(1.,.88,0.),oOR=vec3(1.,.40,0.),
  oTQ=vec3(0.,.92,.78),oCY=vec3(0.,.80,1.),oVI=vec3(.58,.06,1.),oMG=vec3(1.,.04,.64),oRD=vec3(1.,.05,.10),
  oWH=vec3(.96,.93,.84),oLM=vec3(.66,1.,.04);
mat3 oPal(float P){
  vec4 a=max(1.-abs(P-vec4(0.,1.,2.,3.)),0.),b=max(1.-abs(P-vec4(4.,5.,6.,7.)),0.),e=max(1.-abs(P-vec4(8.,9.,10.,11.)),0.);
  vec4 f=max(1.-abs(P-vec4(12.,13.,14.,15.)),0.);
  vec3 c0=a.x*oCO+a.y*oEM+a.z*oYE+a.w*oOR+b.x*oTQ+b.y*oVI+b.z*oMG+b.w*oRD
         +e.x*oUM+e.y*oEM+e.z*oYE+e.w*oOR+f.x*oTQ+f.y*oVI+f.z*oCO+f.w*oVI;
  vec3 c1=a.x*oOR+a.y*oVI+a.z*oUM+a.w*oTQ+b.x*oMG+b.y*oYE+b.z*oEM+b.w*oCY
         +e.x*oYE+e.y*oOR+e.z*oVI+e.w*oCO+f.x*oVI+f.y*oOR+f.z*oLM+f.w*oTQ;
  vec3 c2=a.x*oWH+a.y*oYE+a.z*oRD+a.w*oWH+b.x*oYE+b.y*oTQ+b.z*oCO+b.w*oWH
         +e.x*oEM+e.y*oCO+e.z*oOR+e.w*oTQ+f.x*oOR+f.y*oEM+f.z*oOR+f.w*oYE;
  // (10 Dec) the three all-cool sets take a warm accent: 12 turquoise / violet / orange, 14 cobalt / lime / orange,
  // 15 violet / turquoise / yellow, so a cool world still has a warm ink beside its cool ones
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
// (9 Dec 2026, Claude) flat ink fields with HARD edges and a black keyline between them, no blended band: the lead ink
// holds half of every cycle, the second three tenths, the accent the last fifth. oGw = the field's footprint per pixel
// (set by the caller); oKl = the keyline at the nearest ink border (1 on the line, about 1.6 px wide)
float oGw,oKl;
vec3 oGrad(mat3 P,float g){
  float f=fract(g),w=max(oGw,1e-4);
  float s1=clamp((f-.5)/w+.5,0.,1.),s2=clamp((f-.8)/w+.5,0.,1.);
  float dm=min(min(f,1.-f),min(abs(f-.5),abs(f-.8)))/w;
  oKl=clamp(1.3-dm,0.,1.)*smoothstep(.12,.05,w);
  return mix(mix(P[0],P[1],s1),P[2],s2);
}
// box-filtered pulse train (period 1, on for fract(x)<d) against a pixel of width w
float oIP(float x,float d){return floor(x)*d+min(fract(x),d);}
float oPulse(float x,float d,float w){w=max(w,1e-4);return mix((oIP(x+.5*w,d)-oIP(x-.5*w,d))/w,d,smoothstep(.5,1.,w));}
// Pairs merge into one stripe. The ink alternation and the stripe use the same octave.
float oStripe(float x,float d,float w,float L){
  float L0=floor(L),s=exp2(-L0),t=smoothstep(.55,1.,L-L0);
  return mix(oPulse(x*s,d,w*s),oPulse(x*s*.5,d,w*s*.5),t);
}
float oBar(float x,float hw,float w){w=max(w,1e-4);return clamp((hw-abs(x))/w+.5,0.,1.)*min(1.,2.*hw/w);}
// sculpted optical detail by footprint for one field:
// x = multi-scale glowing hairlines in dark velvet gaps (1, 3, 7 per valley as gaps widen)
// y = 3D cylindrical neon tube shading (+ fine glowing refractive flutes when zoomed in)
// z = incandescent plasma hot core along ribbon spine (or gem center when dt=1)
// w = luminous silhouette rim (catches sweeping bar sheen, snare prism waves, hi-hat glints and kick swells)
#if HD>=1
vec2 oEtch;
#endif
vec4 oDet(float x,float d,float w,float hk,float dt){
  float f=fract(x),in_=step(f,d),u=mix((f-d)/max(1.-d,1e-3),f/max(d,1e-3),in_);
  float span=mix(1.-d,d,in_)/max(w,1e-4),pw=1./max(span,1e-3),hw=max(.8*pw,.016)*(1.+1.7*hk);   // (9 Dec: 1.6 px at least)
  float h=smoothstep(3.6,7.5,span)*oBar(u-.5,hw,pw);
  // (9 Dec, second round) one line per gap however wide it is: close up the view is a few broad bands, not a hatch
  float rc=mix(abs(2.*u-1.),u,dt);
  // (9 Dec 2026, Claude) FLAT INK, no airbrush: the round tube shading, the soft hot core and the light bleed in the
  // gaps were gradients that read as a soft sheen close up. Now a wide ink is printed in two flat tones (full in the
  // middle, a hard-edged darker band down each side), its hot core is a flat inlay line, and the gaps stay black
  float side=clamp((rc-.66)/max(2.*pw,1e-4)+.5,0.,1.);
  float flute=0.;
  // (25 Nov, Claude) engraved double contours cut in black inside wide inks (the 22 Nov line work, back under the tube
  // shading): close up every ribbon is drawn, not airbrushed
  float eg=smoothstep(12.,22.,span)*oBar(abs(u-.5)-.37,hw,pw)*(1.-dt);
  float cyl=mix(1.,1.-.36*side+flute,smoothstep(2.4,7.5,span))*(1.-.92*eg*in_);
  float core=smoothstep(3.8,10.,span)*oBar(rc,max(.16,.75*pw),2.*pw);
  float ed=mix(min(u,1.-u),1.-u,dt);
  float rim=clamp(1.7-ed*span,0.,1.);
#if HD>=1
  // Keep the engraved cuts through the glint. Only wide ribbons have room
  // for a fine second-ink lip just inside each cut, clear of the hot core.
  float lip=oBar(abs(u-.5)-.295,max(.009,.8*pw),pw);
  oEtch=vec2(eg,lip*smoothstep(28.,54.,span)*(1.-dt))*in_;
#endif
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
// (9 Dec 2026, Claude) OPEN ARCS: every ring of the ring motifs has a gap at its own angle (odd rings wider), so no
// disc reads as a closed target or an eye; 1 in the gap, anti-aliased by the arc length of a pixel
float oGap(float a,float ri,float sd,float r){
  float g=fract(a-h11(ri*7.31+sd)-.013*uM2[1].z*(mod(ri,2.)*2.-1.)+.5)-.5,hw=mix(.05,.085,mod(ri,2.));
  return clamp((hw-abs(g))*max(r,.02)*TAU/max(oPx,1e-4)+.5,0.,1.)*step(.5,ri);
}
void oMotif(vec2 q,float code){
  float m=mod(code,32.),v=mod(floor(code/32.),16.),W=uP3.x,dr=uM2[1].z;
  float b0=mod(v,2.),b1=mod(floor(v/2.),2.),b2=mod(floor(v/4.),2.),b3=floor(v/8.);
  // far away (a pixel covers much of a figure) the busiest fields thin cleanly instead of aliasing into static
  float lod=smoothstep(.007,.022,oPx);
  oF=0.;oG=0.;oX=0.;oC=0.;oS=1.;oS2=-1.;oL=.3;oDt=0.;oSp=0.;oRm=0.;
  // oJ: what oF would add with its whole-turn jump line moved elsewhere (see the footprint in realm)
  oJ=0.;
  // Each pixel selects just one motif, including during a travelling wipe.
  if(m<4.){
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
                     max(abs(lw.x),abs(lw.y))*1.25/(oP*1.12)+.22*(s4a*cos(P4)+c4a*sin(P4))+.08*(par*2.-1.)*un.y,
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
    oS=.74+.32*cos(th*1.6+oAtan(lc))*vMask;
    oSp=pow(max(asw,0.),1.75)*(.55+.45*sin(th*2.-uP3.y))*(.78+.58*L);
    oRm=.24*sw*sw;oL=L;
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
  }else if(m<7.){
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
    float ds=nm.x*max(abs(d.x),abs(d.y))+nm.y*(abs(d.x)+abs(d.y))*.7071+nm.z*max(max(abs(d.x),abs(d.y)),(abs(d.x)+abs(d.y))*.7071)*1.04;
    float fCurv=.024*(.6+.6*W)*(1.-n)*sin(oAtan(d)*4.+uP3.z*1.2+ds*9.-dr*.7);
    oF=(ds+fCurv)/oP-uP3.y;oG=(q.x-q.y)/(oPc*.8)+fCurv*4.;
    vec2 fx=mix(vec2(0.,sign(d.y)),vec2(sign(d.x),0.),step(abs(d.y),abs(d.x)));
    vec2 nr=nm.x*fx+nm.y*sign(d)*.7071+nm.z*d/max(length(d),1e-3);
    float lit=dot(nr,vec2(-.58,.81))*inC;
    float ridge=nm.x*exp(-abs(abs(d.x)-abs(d.y))*20.)+nm.y*exp(-min(abs(d.x),abs(d.y))*20.)+nm.z*exp(-abs(abs(d.x)-abs(d.y))*20.);
    oS=(.72+.38*lit*(.48+.52*min(length(o)*8.,1.)))*(.7+.3*(1.-n*.4));
    oSp=(.48*max(lit,0.)+.66*exp(-ds*7.2)*inC)*(.62+.52*L);
    oRm=ridge*(.58+.48*L)*smoothstep(.02,.12,ds)*inC;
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
    float n=mix(pow(max(pow(max(al.x,1e-4),2.8)+pow(max(al.y,1e-4),2.8),1e-6),.357)*2.,max(max(abs(lr.x),abs(lr.y)),(abs(lr.x)+abs(lr.y))*.7071)*2.08,nm.z);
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
    float vpGlow=0.;
    float seam=(1.-nm.z)*exp(-abs(al.x-al.y)*18.)*smoothstep(.96,.76,n0);
    // Keep the receding faces lit at a distance, with the black mouth frame intact.
    float farWall=1.-smoothstep(.24,.49,uZoom);
    oS=wl*(.34+.66*smoothstep(0.,.58,n)+.32*farWall)*smoothstep(.98,.92,n0);
    oSp=(pow(max(dot(fx,vec2(-.58,.81)),0.),2.)*smoothstep(.1,.7,n)*(.58+.46*L)+vpGlow*.38)*inT;
    oRm=(vpGlow*.86+seam*.54)*inT;
    oC=dp*.28+.08*(q.x+q.y)+.12*inT*dot(fx,vec2(.8,.6))-uP3.y*.06;oL=L;
  }
  if(abs(m-6.)<.5){
    // 6 QUASI: iridescent liquid-crystal rosettes and quasi-crystal stars from three to six rotating plane waves
    float nd=3.+mod(v,4.),k=TAU/mix(1.15,.85,b2),f=0.,f2=0.;
    float rotDrift=.09*uP3.z+.06*sin(dr*.28);
    vec2 gQ=vec2(0.);
    // (25 Nov, Claude: no break in the loop, the unused waves are weighted out; same picture, lighter on Direct3D)
    for(int j=0;j<6;j++){
#ifdef PHONE
      if(float(j)>=nd)break;
      float aj=float(j)*PI/nd+.3+rotDrift,sj=mod(float(j),2.)*2.-1.,on=step(float(j)+.5,nd);
#else
      float aj=float(j)*PI/nd+.3+rotDrift,sj=mod(float(j),2.)*2.-1.,on=step(float(j)+.5,nd);
#endif
      vec2 ej=vec2(cos(aj),sin(aj));
      float pj=dot(q,ej),aw=k*pj+sj*(uP3.y*.65+W*1.15);
      f+=on*cos(aw);gQ-=on*sin(aw)*ej;
      f2+=on*cos(k*1.12*pj-sj*uP3.y*.45+1.7+dr*.3);
    }
    float fn=f/nd,fn2=f2/nd;
    oL=oBand(f*1.4+6.);
    // (9 Dec 2026, Claude, second round) the bold crystal contours of before, at their old weight, but no closed rings:
    // the phase winds twice round every peak and every saddle (the angle of the field's slope), so each peak is a
    // two-arm spiral whose bands run on out through the saddles, and a slight lean of the field (turning with the
    // style) moves every centre off its partner, so two never sit side by side. Close up the bands open out to a few
    // broad ones.
    float aQ=.3+rotDrift+.6*b1;vec2 eQ=vec2(cos(aQ),sin(aQ));
    float sQ=1.72*(1.-.45*lod)*(1.-.55*smoothstep(1.,2.4,uZoom));
    vec2 gW=gQ*k*sQ+eQ*3.2;
    oF=f*sQ+dot(q,eQ)*3.2+oAtan(gW)/PI;oJ=2.*step(gW.y,0.);
    oG=f*sQ*.5+.25;   // (the satin veins run along the bands, not across them on a second field)
    oC=fn*.62+.08*nd;
    oS=.74+.34*clamp(fn*1.35,-1.,1.);
    oSp=pow(max(abs(fn),0.),2.1)*(1.05+.55*oL);
    oRm=pow(max(fn,0.),2.5)*.76+.24*fn*fn;   // (9 Dec: rim light shapes follow the bands, not a second field)
  }
  }else if(m<10.){
  if(abs(m-7.)<.5){
    // 7 HYPER: C-infinity periodic hyperbolic saddle lattice — mathematically zero tile seams at every scale!
    float L=oBand(q.x+2.3*q.y);
    float K=mix(2.6,3.8,b1)*(1.+.26*W*(.5+L))*(1.-.42*lod);
    vec2 qp=q+.06*vec2(sin(q.y*PI+dr*.52),cos(q.x*PI-dr*.44));
    float cx=cos(TAU*qp.x),cy=cos(TAU*qp.y),sx=sin(TAU*qp.x),sy=sin(TAU*qp.y);
    float u=(cx-cy)*K,w=2.*sx*sy*K;
    float sad=(cx-cy)*.68;
    // glowing radiant cores smoothly centered at every saddle & dual saddle (pure trig, zero floor!)
    // (9 Dec, second round) lozenge cores, not round pupils
    vec2 hA=abs(fract(qp+.5)-.5),hB=abs(fract(qp)-.5);
    float coreA=pow(max(1.-2.4*(hA.x+hA.y)-.6*hA.x,0.),2.),coreB=pow(max(1.-2.4*(hB.x+hB.y)-.6*hB.y,0.),2.);
    float core=coreA+coreB;
    float asym=exp(-abs(sx*sy)*8.)*(1.-.4*core);
    float twA=.48*uP3.z+.36*W+.38*sin(qp.x*1.3+qp.y*1.1+dr*.46);
    float hRot=u*cos(twA)+w*sin(twA);
    float mH=mix(.48,1.,1.-b2),hFlow=mix(mix(u,abs(w),b0),hRot,mH);
    // (9 Dec 2026, Claude, second round) the closed ovals round every portal read as rows of eyes: the phase winds twice
    // round each centre and saddle (the angle of the flow's slope), so every portal is a two-arm spiral and its bands
    // run on through the saddles
    vec2 gu=vec2(-sx,sy),gw=2.*vec2(cx*sy,sx*cy);
    vec2 gH=mix(mix(gu,gw*sign(w),b0),gu*cos(twA)+gw*sin(twA),mH)+vec2(.35,.2);
    oF=hFlow-uP3.y*.60+oAtan(gH)/PI;oJ=2.*step(gH.y,0.);oG=mix(w,u,b0)*.65-uP3.y*.22;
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
    // (8 Dec, Claude) the three sources and the pools sent out closed target rings that paired up into eyes; each is a
    // spiral wave now (one arm, the sources turning different ways), so every centre is a whorl
    vec2 pc=q*.48+.15*vec2(sin(q.y*1.25+t),cos(q.x*1.15-t*1.1));
    float a1=d1*2.8+uP3.z*.7,a2=d2*2.6-uP3.z*.6;
    float p0=d0*k0-uP3.y*1.35+tw*sin(a1)+oAtan(qr-c0);
    float p1=d1*k0*1.16+uP3.y*1.05+tw*cos(a2)-oAtan(qr-c1);
    float p2=d2*k0*.86-uP3.y*.85+uP3.z*1.1+mix(1.6,3.2,b1)*dp+oAtan(qr-c2)+oAtan(sin(TAU*pc));
    float w0=sin(p0),w1=sin(p1),w2=cos(p2);
    float caust=(w0+w1+w2)*.58;
    float focus=exp(-abs(w0-w1)*2.9)+.68*exp(-abs(w1+w2)*2.7);
    float L=oBand((caust+3.5)*1.8);
    // (9 Dec 2026, Claude, second round) the bold caustic contours of before, at their old weight; the small closed
    // loops round the caustic's own peaks are opened: the phase winds twice round each of them (the angle of the
    // caustic's slope, worked out from its three waves), so every peak is a two-arm spiral and the bands run on
    // through the saddles. Close up the bands open out to a few broad ones.
    vec2 v0=qr-c0,v1=qr-c1,v2=qr-c2,n0=v0/max(d0,1e-3),n1=v1/max(d1,1e-3),n2=v2/max(d2,1e-3);
    vec2 t0=vec2(-v0.y,v0.x)/max(d0*d0,1e-3),t1=vec2(-v1.y,v1.x)/max(d1*d1,1e-3),t2=vec2(-v2.y,v2.x)/max(d2*d2,1e-3);
    vec2 gC=cos(p0)*(k0*n0+tw*2.8*cos(a1)*n1+t0)+cos(p1)*(1.16*k0*n1-tw*2.6*sin(a2)*n2-t1)-sin(p2)*(.86*k0*n2+t2);
    float sC=mix(3.4,4.8,b2)*(1.-.5*smoothstep(1.,2.4,uZoom));
    gC=gC*.58*sC+vec2(.9,.5);
    float angC=oAtan(vec2(w0-w2,w1-w0))/TAU;
    oF=caust*sC+.38*sin(dp*TAU*2.-uP3.y*.9)-uP3.y*.42+oAtan(gC)/PI;oJ=2.*step(gC.y,0.);
    oG=(w0-w1)*mix(2.5,3.7,b2)*(1.-.5*smoothstep(1.,2.4,uZoom))+angC*2.-uP3.y*.28;
    oX=mix(.36,.64,b1)*smoothstep(.25,1.05,focus)*(1.-.42*lod);
    oC=.34*caust+.12*(w1-w0)/max(length(vec2(w0-w2,w1-w0)),1e-4)+.20*focus+.10*(qr.x-qr.y);
    oS=.68+.36*clamp(caust*.88,-1.,1.)+.18*min(focus,1.2);
    oSp=(pow(max(min(focus,1.3)*.58,0.),2.1)+.48*pow(max(caust*.62,0.),3.))*(.74+.54*L);
    oRm=min(focus,1.3)*.54*(.64+.52*L);   // (9 Dec: no round light in every pool)
    oL=L;
  }
  }else if(m<14.){
  if(abs(m-10.)<.5){
    // 10 ZEBRA: flowing multi-octave liquid-marble topographic silk contours with glossy swells & drifting raised eyes
    vec2 r=q*mix(.8,.55,b3),cid=floor(q+.5),l0=q-cid;
    float cPh=cid.x*1.8-cid.y*1.4;
    vec2 l=l0-.065*vec2(sin(dr*.52+cPh),cos(dr*.46+cPh*.8));
    float t=uP3.y*.105+dr*.12,wa=.48+.36*W;
    vec2 wq=r+wa*vec2(sin(r.y*1.7+t+sin(r.x*.9+uP3.z*.4)),sin(r.x*1.5-t*1.3+cos(r.y*1.1-uP3.z*.4)));
    float h=sin(wq.x*1.3)+sin(wq.y*1.1+wq.x*.4)+.62*sin((wq.x-wq.y)*.9+t);
    float L=oBand(h*1.4+4.);
    // (6 Dec, Claude: the raised spot in every figure read as an eye; it is a raised diagonal slash now)
    float eye=b2*exp(-(l.x-l.y)*(l.x-l.y)*14.)*smoothstep(.49,.18,length(l0));
    h+=eye*(1.35+.82*W*L);
    float k=mix(6.8,9.2,b1);
    float h2=h+b0*.54*sin(wq.x*2.2-wq.y*1.9+t*1.45);
    // (8 Dec, Claude) every hilltop and hollow of the landscape drew small closed target rings that read as eyes; the
    // contours now wind two turns round the direction of the slope, so every hilltop is a two-armed whorl instead
    // (9 Dec 2026, Claude) the whorls still closed into small target ovals (eyes); the landscape now leans on a steep
    // tilt, so nearly every contour runs through as a long Riley wave band and the few closed ones are long lenses
    float tA=v*.7+.4;
    h2+=dot(wq,vec2(cos(tA),sin(tA)))*1.75;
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
    float bezel=exp(-abs(r-mRad)*44.),hub=0.;
    float bgWave=(q.x-q.y)*.7071+.11*sin((q.x+q.y)*1.75-dr*.55);
    oF=mix(bgWave/(oP*1.2)+uP3.y*.54,spi,inD);
    oJ=inD*step(l.y,0.)*ch*arms;
    oG=mix((q.x+q.y)*.7071/oPc,a*arms*8.+r*5.,inD);
    oS=mix(.66,.76+.32*cos(TAU*a-.8+spi*.22),inD)*smoothstep(.005,.02,abs(r-mRad));
    oSp=inD*(.56*pow(max(cos(TAU*a-.7),0.),3.)+.58*hub)*(.66+.52*Lc);
    oRm=bezel*(.68+.46*Lc)+hub*.76;
    oC=mix(.54+.08*(q.x+q.y)+.05*sin(bgWave*3.),.56*r+.095*ch*l.y/max(r,1e-4)+.24*par,inD);
    oL=mix(Lg,Lc,inD);
  }
  }else if(m<18.){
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
    vec2 cid=floor(q+.5),l=q-cid;float pr=mod(cid.x+cid.y,2.)*2.-1.,r0=length(l);l-=vec2(.16,-.11)*pr*max(.44-r0,0.)/.44;float rr=length(l),an=oAtan(l)/TAU;
    float cPh=cid.x*1.7-cid.y*2.1;
    float tb=abs(fract(an*mix(12.,16.,b3)+rr*3.2*pr+(uP3.y*.22+.06*uP3.z)*pr)-.5)*4.-1.;
    float LB=oBand(cid.x+3.*cid.y);
    float dRad=.435+.022*sin(dr*.6+cPh);
    float inD=b2*step(rr,dRad);
    oL=mix(L,LB,inD);
    oF=mix((r.y+A*zz)/(oP*1.15),(rr+(.018+.022*W*(.5+LB))*tb*smoothstep(0.,.15,rr))/(oP*.85)-uP3.y*pr,inD);
    oG=mix(r.x/oPc,an*20.,inD);
    float crest=pow(max(abs(zz),0.),2.1)*env;
    oS=mix(.76+.30*slope*env,.74+.34*tb,inD)*mix(1.,smoothstep(.005,.02,abs(rr-dRad-.007)),b2);
    oSp=mix(crest*.78,pow(max(tb,0.),2.)*.78,inD)*(.62+.52*oL);
    oRm=mix(.24*crest,exp(-abs(rr-dRad-.007)*40.)*.68,inD);
    oC=mix(.24*r.y+.15*zz*env+.08*r.x,.66*rr+.24*pr+.07*l.y/max(rr,1e-4),inD);
  }
  if(abs(m-15.)<.5){
    // 15 WARP: grand hypnotic log-polar hyperspace portal rushing from an asymmetric figure-8 wandering focal core
    float t=uP3.y*.068+dr*.18;
    vec2 qc=q-uP2.xy-vec2(.42*sin(t*1.1),.26*sin(t*2.2+.7)),aq=abs(qc);
    vec4 sm=max(1.-abs(mod(v,4.)-vec4(0.,1.,2.,3.)),0.);
    float r=sm.x*(aq.x*.82+aq.y*1.1)+sm.y*max(aq.x,aq.y)+sm.z*max(aq.x*.866+aq.y*.5,aq.y)+sm.w*max(max(aq.x,aq.y),(aq.x+aq.y)*.7071);
    float lr=log(max(r,1e-4)),an=oAtan(qc)/TAU;
    float N=mix(18.,26.,b2),K=N/TAU;
    oL=oBand(lr*K*.45+64.);
    float ripple=.16*W*sin(an*TAU*3.+lr*2.-uP3.y*.9);
    float spiralArm=(1.-b3)*(an*mix(6.,10.,b2)+(.48*W+.44*uP3.z)*lr*K*.38);
    oF=lr*K*(1.+.45*b3)+spiralArm+ripple-uP3.y*1.28;
    oJ=(1.-b3)*mix(6.,10.,b2)*step(qc.y,0.);
    oG=an*N+(.48*W+.44*uP3.z)*lr*K;
    float coreG=0.;
    oS=(.74+.30*cos(an*TAU*2.-1.+lr*.35))*smoothstep(.012,.18,r);
    oSp=(pow(max(cos(an*TAU*2.-.8+lr*.3),0.),3.)*.68+coreG*.78)*(.62+.52*oL);
    oRm=coreG*.92+.24*(1.-smoothstep(.1,1.2,r));
    oC=lr*.24+.14*sin(an*TAU+lr*.35)-uP3.y*.06;
  }
  // (28 Nov, Claude) four classic illusion families, each led by its own part of the music
  if(abs(m-16.)<.5){
    // 16 RINGS: counter-rotating checkered rings; the mids turn them, each ring the other way from its neighbours and
    // each figure the other way from the next; every half ring is offset by half a segment (a true checker)
    vec2 cid=floor(q+.5),l=q-cid;float par=mod(cid.x+cid.y,2.)*2.-1.,cPh=cid.x*1.3+cid.y*2.7;
    float Lc=oBand(cid.x+3.*cid.y),Lg=oBand(q.x+2.3*q.y);
    float r=length(l),a=oAtan(l)/TAU;
    float mR=.455+.012*sin(dr*.6+cPh)+.012*min(W,1.3)*Lc,inD=step(r,mR);
    float re=length(l-vec2(.15,.1)*par*max(mR-r,0.)/mR),rr=re*mix(6.,8.,b0)/mR,ri=floor(rr),dir=(mod(ri,2.)*2.-1.)*par;
    inD*=step(1.,rr);
    float S=mix(16.,24.,b1)+4.*floor(ri*.5)*b2;
    // (flow wraps at 200: .05 x 200 x (1 + .25 ri) x S is a whole number of segments, so the wrap never shows)
    float turn=dir*(uP3.y*.05*(1.+.25*ri)+.05*uP3.z*mix(1.,-1.,b3)+.04*sin(dr*.3+cPh));
    float hr=floor(rr*2.);
    oF=mix((q.x-q.y)*.7071/(oP*1.15)+uP3.y*.4,S*(a+turn)+.5*hr,inD);
    oJ=inD*S*step(l.y,0.);
    float hs=abs(fract(rr*2.)-.5);
    oS=mix(.66,(.84+.22*cos(TAU*(a+turn)-.6))*smoothstep(.5,.38,hs)*(1.-oGap(a,ri,cPh,r)),inD)*smoothstep(.005,.02,abs(r-mR));
    oSp=inD*pow(max(cos(TAU*a-.8),0.),4.)*.42*(.6+.5*Lc);
    oRm=exp(-abs(r-mR)*40.)*(.6+.4*Lc);
    oC=mix(.54+.08*(q.x+q.y),.06*ri+.24*(par*.5+.5)+.05*sin(cPh),inD);
    oL=mix(Lg,Lc,inD);
  }
  if(abs(m-17.)<.5){
    // 17 CAFE: the cafe wall: rows of inked and black tiles, each row set off against the next and parted by a thin
    // line of another ink, so the level rows seem to lean into wedges; the snare shoves the rows sideways
    vec2 r=mix(q,vec2(q.y,-q.x),b0);
    float hR=mix(.25,1./3.,b1),row=floor(r.y/hR),ry=r.y/hR-row,sg=mod(row,2.)*2.-1.;
    float off=mix(.5-abs(mod(row,4.)-2.)*.25,mod(row,3.)/3.,b2);
    float shv=.2*uP3.w*sin(row*2.3+dr*.35)+.03*uP3.y*sg*b3+.05*sin(dr*.2+row*.9);
    oF=r.x/(2.*hR)+off+shv;
    float mm=mix(.010,.016,b3),e=min(ry,1.-ry)*hR;
    oG=max(.2*(1.-e/mm),-.25);oX=1.;
    oL=oBand(row*.7+r.x*.3);
    oS=.80+.22*sin(PI*ry);
    oSp=pow(sin(PI*ry),8.)*.25*(.6+.5*oL);
    oC=.16*r.y+.05*r.x+.04*sin(row*1.3);
  }
  }else{
  if(abs(m-18.)<.5){
    // 18 SNAKES: rings of shaded segments, each dark at one end and bright at the other, the shading running one way
    // round a ring and the other way round the next, so the rings seem to creep; the highs deepen the shading and
    // light the bright ends
    vec2 cid=floor(q+.5),l=q-cid;float par=mod(cid.x+cid.y,2.)*2.-1.,cPh=cid.x*2.3-cid.y*1.1;
    float Lc=oBand(cid.x+3.*cid.y),Lg=oBand(q.x+2.3*q.y),hi=uM1[2].y;
    float r=length(l),a=oAtan(l)/TAU;
    float mR=.45+.01*sin(dr*.5+cPh),rr=length(l-vec2(-.12,.13)*par*max(mR-r,0.)/mR)*mix(4.,6.,b0)/mR,ri=floor(rr),dir=(mod(ri,2.)*2.-1.)*par;
    float S=floor(mix(10.,14.,b1)+ri*mix(3.,5.,b2));
    float sg=S*(a+dir*(uP3.y*.03+.03*sin(dr*.25+cPh)))+.5*mod(ri,2.)*b3,f=fract(sg);
    float saw=clamp(mix(f,.5-f,step(0.,dir))*2.,0.,1.);
    float inD=step(r,mR)*step(1.,rr);
    oF=mix((q.x+q.y)*.7071/(oP*1.2)-uP3.y*.3,sg,inD);
    oJ=inD*S*step(l.y,0.);
    float seam=smoothstep(.5,.4,abs(fract(rr)-.5)),dep=.55+.4*min(hi,1.2);
    oS=mix(.66,(1.-dep+1.7*dep*saw*saw)*seam*(1.-oGap(a,ri,cPh,r)),inD)*smoothstep(.005,.02,abs(r-mR));
    oSp=inD*smoothstep(.75,1.,saw)*(.3+.8*hi)*seam;
    oRm=exp(-abs(r-mR)*42.)*(.55+.45*Lc);
    oC=mix(.5+.07*(q.x-q.y),.34*mod(ri,2.)+.08*saw+.2*(par*.5+.5),inD);
    oL=mix(Lg,Lc,inD);
  }
  if(abs(m-19.)<.5){
    // 19 FRASER: the Fraser spiral: big discs of concentric rings, each a twisted cord of slanted strands, that read as
    // one spiral winding inward though every ring is a circle; the bass twists the cords harder
    vec2 cid=floor(q*.5+.5),l=q-cid*2.;
    float par=mod(cid.x+cid.y,2.)*2.-1.,cPh=cid.x*1.7+cid.y*2.9;
    float Lc=oBand(cid.x+3.*cid.y),Lg=oBand(q.x+2.3*q.y);
    float r=length(l),a=oAtan(l)/TAU;
    float mR=.92+.02*sin(dr*.4+cPh),rr=length(l-vec2(.22,-.16)*par*max(mR-r,0.)/mR)*mix(6.,8.,b0)/mR,ri=floor(rr),ry=fract(rr);
    float S=floor(mix(18.,26.,b1)+ri*6.);
    float tw=(.55+.6*min(W,1.3)*(.5+.7*Lc))*par*mix(1.,mod(ri,2.)*2.-1.,b2);
    float cord=S*(a-uP3.y*.01*par)+tw*S*ry/(TAU*max(rr,.5));
    float inD=step(r,mR)*step(1.,rr);
    oF=mix(((q.x-q.y)*.7071+.06*sin((q.x+q.y)*2.-dr*.4))/(oP*1.2)+uP3.y*.45,cord,inD);
    oJ=inD*S*step(l.y,0.);
    float seam=smoothstep(.5,.36,abs(ry-.5));
    oS=mix(.66,(.55+.5*sin(PI*ry))*seam*(1.-oGap(a,ri,cPh,r)),inD)*smoothstep(.006,.025,abs(r-mR));
    oSp=inD*pow(sin(PI*ry),6.)*.45*(.6+.6*Lc);
    oRm=exp(-abs(r-mR)*30.)*(.6+.4*Lc);
    oC=mix(.54+.08*(q.x+q.y),.03*ri+.3*(par*.5+.5)+.05*sin(cPh),inD);
    oL=mix(Lg,Lc,inD);
  }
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
  // Window code zero leaves the wall unchanged.
  if(w==0.){oWe=9.;oWb=0.;oWi=0.;oWs=1.;oWn=0.;oWc=0.;return q;}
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
  // (5 Dec, Claude: the eye-shaped window is an octagon now: no eyes)
  float eye=max(max(al.x,al.y),(al.x+al.y)*.7071)*1.04;
  // (9 Dec, Claude) the disc window is a cushion (rounded square) and the ring window a hexagonal frame: a disc in a disc
  // and a ring round a hole read as eyes
  float hx=max(al.x*.866+al.y*.5,al.y);
  float ds=sa.x*(max(al.x,al.y)*.78+ln*.3)+sa.y*max(al.x,al.y)*1.08+sa.z*(al.x+al.y)*.96
          +sb.x*hx*1.08+sb.y*eye+sb.z*(abs(hx-.62*R)+.64*R);
  float sd=ds-R,inn=step(sd,0.)*cellOn,hasIn=step(.44,hA);
  float sd2=ds-.52*R,in2=inn*hasIn*step(sd2,0.);
  oWe=mix(9.,mix(sd,sd2,inn*hasIn*step(abs(sd2),abs(sd))),cellOn);
  oWb=(.020+.011*P)*cellOn;
  oWi=inn+in2;
  vec4 mm=max(1.-abs(md-vec4(1.,3.,4.,5.)),0.);
  float sc=mm.y*mix(.44,.62,hB)+mm.z*mix(1.85,2.45,hB)+(1.-mm.y-mm.z)*mix(.82,1.28,hB);
  float ph=hB*TAU,dir=step(.5,hB)*2.-1.;
  // The inverted window offsets the inks but its local transform is the identity.
  vec2 lt=l;
  if(md!=2.){
    lt=oWt(l,mm,sc,ph,dir);
    lt=mix(lt,oWt(lt,mm,sc,ph+1.57,-dir),in2);
  }
  oWs=mix(1.,sc,inn)*mix(1.,sc,in2);
  oWn=.5*(inn+in2)*max(1.-abs(md-2.),0.)+.32*inn*(hA-.5);
  // bold complementary chord shift inside every crystalline portal so portals glow in contrasting neon registers
  oWc=(.38+.26*hB)*inn+.28*in2;
  vec2 pShift=inn*vec2(hA-.5,hB-.5)*.72*P;
  return mix(q,q-l0+jOff+lt+pShift,inn);
}
// (5 Dec 2026, Claude) THE RELIEF STAGE: the whole wall is draped over big sculpted forms on a lattice of their own
// (cells of oMs wall units, a big form in every cell and a small one in every gap where four cells meet: circles round
// circles), lit from the top left, with highlights, drop shadows and a neon bezel round every form. Six moods, two
// blended while one turns into the next: 0 DOMES (Vega bulges and dimples), 1 WELLS (funnels that twist down to a
// point), 2 PYRAMIDS (stepped terraces, facet-lit), 3 RIPPLES (rings rolling out of every pool), 4 WHIRLS (raised
// whirlpools), 5 SWELLS (the whole wall folded into long rolling waves). Straight-line arithmetic, one call site.
const float oMs=1.8;
vec3 oRn;
float oRin,oRid,oRrim,oRsh,oRdp,oRcell,oRK,oRR,oRbw,oRpy,oRst,oRdg,oRwv,oRnI,oRho,oRbk,oRout,oRbz;
vec2 oRlr;
#ifndef PHONE
float oContact, oReliefLight, oLead;
#if HD>=1
vec4 oCollar;
#endif
#endif
// mood weights a = (DOMES, WELLS, PYRAMIDS, RIPPLES), b = (WHIRLS, SWELLS, TORI, GEMS), c = (PLEATS, SPIKES, WEAVE,
// TERRACES). Mood 12 is MORPH: every form has a mood of its own and morphs slowly through the ten form moods (held a
// while, then turning into the next), so neighbours differ. The morph clock is the drift clock: 20 x 10 forms per wrap.
void oMW(float m,float hs,out vec4 a,out vec4 b,out vec4 c){
  // Only MORPH needs the per-cell cycle through the ten shapes.
  a=max(1.-abs(m-vec4(0.,1.,2.,3.)),0.);b=max(1.-abs(m-vec4(4.,5.,6.,7.)),0.);c=max(1.-abs(m-vec4(8.,9.,10.,11.)),0.);
  if(m<11.5)return;
  float x=hs*10.+uM2[1].z*.31830989;
  x=mod(floor(x)+smoothstep(.55,1.,fract(x)),10.);
  vec4 da=abs(x-vec4(0.,1.,2.,3.)),db=abs(x-vec4(4.,5.,6.,7.));vec2 dc=abs(x-vec2(8.,9.));
  vec4 ka=max(1.-min(da,10.-da),0.),kb=max(1.-min(db,10.-db),0.);vec2 kc=max(1.-min(dc,10.-dc),0.);
  float mm=step(11.5,m);
  a=mix(a,ka,mm);b=mix(b,vec4(kb.x,0.,kb.y,kb.z),mm);c=mix(c,vec4(kb.w,kc.x,0.,kc.y),mm);
}
// (8 Dec) the cheap part of a mood for the three candidate forms: its outline weights (square pyramid, cut stone) and
// how much its forms stand up (for their shadows); the full weights are looked up once, for the form a pixel is in
vec3 oMO(float m,float hs){
  vec4 lo=max(1.-abs(m-vec4(0.,1.,3.,4.)),0.);
  float up=1.-lo.x*step(hs,.3)-lo.y-lo.z-.4*lo.w-max(1.-abs(m-5.),0.)-max(1.-abs(m-10.),0.);
  vec2 shape=max(1.-abs(m-vec2(2.,7.)),0.);
  if(m<11.5)return vec3(shape,up);
  float x=hs*10.+uM2[1].z*.31830989;x=mod(floor(x)+smoothstep(.55,1.,fract(x)),10.);
  vec2 dx=abs(x-vec2(2.,6.));dx=max(1.-min(dx,10.-dx),0.);
  return vec3(dx,.7);
}
// the outline of a form: round, square (pyramids) or a six / eight sided cut stone (gems), 1 on the rim
float oFm(vec2 l,float pyr,float gem,float n){
  if(gem==0.)return mix(length(l),max(abs(l.x),abs(l.y)),pyr);
#ifdef PHONE
  float sec=TAU/n,a=oAtan(l),r=length(l),pg=r*cos(a-(floor(a/sec)+.5)*sec)/cos(.5*sec);
#else
  // Same polygon support planes for 6, 8 or 12 facets, without three extra
  // polar conversions per pixel in the cut-stone worlds.
  vec2 v=abs(l);
  float r=length(l),hi=max(v.x,v.y),lo=min(v.x,v.y);
  float hex=max(v.x+.57735027*v.y,1.15470054*v.y);
  float pg=mix(hex,hi+.41421356*lo,step(7.,n));
  pg=mix(pg,max(hi+.26794919*lo,.73205081*(hi+lo)),step(10.,n));
#endif
  return mix(mix(r,max(abs(l.x),abs(l.y)),pyr),pg,gem);
}
vec2 oRelief(vec2 q,float mA,float mB,float rt,float A,vec2 Lw){
  float dr=uM2[1].z,fl=uP3.y,swl=uP3.z,zs=uZoom/uP2.w,pxq=max(length(fwidth(q))*.7071,1e-4);
  vec2 Q=q/oMs,id=floor(Q+.5),l=(Q-id)*oMs;
  float hA=h21(id+vec2(7.13,3.37)),hB=h21(id.yx+vec2(1.91,8.73));
  vec2 jB=(vec2(hA,hB)-.5)*.05*oMs,lb=l-jB;
  vec2 sg=vec2(step(0.,l.x),step(0.,l.y))*2.-1.,lc=l-sg*.5*oMs;
  float hC=h21(id*2.+sg+vec2(5.3,2.1));
  // (8 Dec 2026, Claude) THE HUGE FORMS: on a coarse lattice (five cells) every macro cell holds one huge form on top of
  // the wall, and the forms of the lattice round it grow ring by ring away from it, so the far view is composed: a few
  // huge forms, rosettes of medium ones round them, rows of small ones between
  vec2 MC=floor(id/5.+.5);
  float hM=h21(MC+vec2(2.71,6.13)),hMb=h21(MC.yx+vec2(9.1,4.7)),onM=1.;
  vec2 cM=(MC*5.+(vec2(hM,hMb)-.5)*.6)*oMs,lh=q-cM;
  float dmB=length(id*oMs+jB-cM)/oMs,dmC=length(id*oMs+sg*.5*oMs-cM)/oMs;
  float szB=mix(1.,mix(.58,1.12,smoothstep(1.2,2.9,dmB)),onM),szC=mix(1.,mix(.7,1.25,smoothstep(1.2,2.9,dmC)),onM);
  // (8 Dec) WORLD CHANGES: a front runs out from the view centre; ahead of it every form sinks and shrinks into the
  // wall, at the front it turns into the new mood, behind it it rises again (the whole-wall moods change pixel by pixel)
  // At rest Rf is -.2, so all four front tests clamp to -1 and all heights are one.
  float hfB=1.,hfC=1.,hfH=1.,hfP=1.,xB=-1.,xC=-1.,xH=-1.,xP=-1.;
  if(rt>0.){
    float Rf=rt*1.6-.2;
    xB=clamp((Rf-length(id*oMs+jB-uP2.xy)*zs)/.15,-1.,1.);xC=clamp((Rf-length(id*oMs+sg*.5*oMs-uP2.xy)*zs)/.15,-1.,1.);
    xH=clamp((Rf-length(cM-uP2.xy)*zs)/.15,-1.,1.);xP=clamp((Rf-length(q-uP2.xy)*zs)/.15,-1.,1.);
    hfB=smoothstep(0.,1.,abs(xB));hfC=smoothstep(0.,1.,abs(xC));hfH=smoothstep(0.,1.,abs(xH));hfP=smoothstep(0.,1.,abs(xP));
  }
  float wwA=max(1.-min(abs(mA-5.),abs(mA-10.)),0.),wwB=max(1.-min(abs(mB-5.),abs(mB-10.)),0.),sh0=.4-.4*max(wwA,wwB);
  float mFB=mix(mA,mB,step(0.,xB)),mFC=mix(mA,mB,step(0.,xC)),mFH=mix(mA,mB,step(0.,xH));
  vec3 oB=oMO(mFB,hA),oC=oMO(mFC,hC),oH=oMO(mFH,hM);
  float fwB=1.-max(1.-min(abs(mFB-5.),abs(mFB-10.)),0.),fwC=1.-max(1.-min(abs(mFC-5.),abs(mFC-10.)),0.);
  float fwH=(1.-max(1.-min(abs(mFH-5.),abs(mFH-10.)),0.))*onM;
  float mP=mix(mA,mB,step(0.,xP)),swP=max(1.-abs(mP-5.),0.),weP=max(1.-abs(mP-10.),0.),spP=max(1.-abs(mP-9.),0.);
  float cell=1.-swP-weP;
  float Rb=max(oMs*(.33+.10*hA)*szB*mix(sh0,1.,hfB),1e-3),Rc=max(oMs*(.13+.055*hC)*szC*mix(sh0,1.,hfC),1e-3);
  float RH=max(oMs*(.9+.38*hMb)*mix(sh0,1.,hfH),1e-3);
  float nB=6.+2.*step(.5,fract(hA*5.3)),nC=6.+2.*step(.5,fract(hC*5.3)),nH=8.+4.*step(.5,fract(hM*5.3));
  float dB=oFm(lb,oB.x,oB.y,nB)/Rb,dC=oFm(lc,oC.x,oC.y,nC)/Rc,dH=oFm(lh,oH.x,oH.y,nH)/RH;
  float inH=step(dH,1.)*fwH,inB=step(dB,1.)*fwB*(1.-inH);
  vec2 lv=mix(mix(lc,lb,inB),lh,inH),fid=mix(mix(id*2.+sg,id,inB),MC*13.,inH);
  float R=mix(mix(Rc,Rb,inB),RH,inH),hs=mix(mix(hC,hA,inB),hM,inH),u=mix(mix(dC,dB,inB),dH,inH);
  vec4 w1,w2,w3;
  oMW(mix(mix(mFC,mFB,inB),mFH,inH),hs,w1,w2,w3);
  float pyr=w1.z,gem=w2.w,nG=mix(mix(nC,nB,inB),nH,inH),hfF=mix(mix(hfC,hfB,inB),hfH,inH);
  float inF=step(u,1.)*mix(mix(fwC,fwB,inB),fwH,inH),isB=max(inB,inH);
  // (6 Dec) impacts and sections send a wave out from the view centre: as it passes, every form pops up and the world
  // inside it spins one whole turn (and back to where it was), its nested jewel the other way; bezels and beads flare
  float wvP=smoothstep(0.,.5,floor(uM1[2].z)*.018-length(q-lv-uP2.xy)*zs),wv=sin(wvP*PI);
  // each form breathes with its own band of the music
  float Af=min(A*(.72+.5*oBand(hs*8.+fid.x*3.+fid.y*5.)),1.25)*(1.+.5*wv)*hfF;
#ifndef PHONE
  // Finite perspective from the moving camera to this particular centre. The
  // original rim stays put. Depth is signed and vanishes there, even on facets.
  vec2 foot=lv,view=q-lv-uP2.xy;
  float hollow=w1.y+w1.x*step(hs,.3);
  float rise=(1.-2.*hollow-.65*w1.w-.78*w2.z)*inF;
  float height=(.62+.38*min(uP3.x,1.))*hfF;
  lv-=view*(.19*R*height*rise*max(1.-u*u,0.)*inversesqrt(.8+dot(view,view)));
#endif
  float r=length(lv)/R,uu=min(r,1.),uq=min(max(abs(lv.x),abs(lv.y))/R,1.),iu=1./max(uu,1e-4);
  float dim=step(hs,.3),dirS=step(.5,fract(hs*7.))*2.-1.;
  float ru=sqrt(max(1.-uu*uu,.03)),ga=oAtan(lv);
  vec2 rd=lv/max(length(lv),1e-4),tg=vec2(-rd.y,rd.x);
  // DOMES: a bulge drapes the wall as on a sphere (bigger at the crown, packed tight at the rim); a dimple the other way
  float sD=mix(1.,mix(uu*(.64+.36*pow(uu,6.)),sin(uu*1.5708),dim)*iu,min(Af,1.)),gD=(1.-2.*dim)*uu/ru*Af;
  // WELLS: the wall is pulled down into a point, twisting as it falls (the mids wind it harder)
  float sW=pow(max(uu,1e-4),1./(1.+1.5*Af))*iu,tW=dirS*Af*(2.+1.4*min(abs(swl),1.5))*(1.-uu)*(1.-uu)*smoothstep(0.,.3,uu);
  float gW=-2.*(1.-uu)*smoothstep(0.,.35,uu)*Af;
  // PYRAMIDS: square terraces, every riser packing the stripes (3 to 5 steps)
  float ns=3.+floor(hs*3.),kP=min(.55*Af,.68);
  float sP=(uq+kP*sin(TAU*uq*ns)/(TAU*ns))/max(uq,1e-4),gP=(1.+kP*cos(TAU*uq*ns))*.85*Af;
  vec2 dP=mix(vec2(0.,sign(lv.y)),vec2(sign(lv.x),0.),step(abs(lv.y),abs(lv.x)));
  // RIPPLES: waves rolling outward from the middle of every pool with the mids' flow; (8 Dec) a two-armed spiral, not
  // closed rings round a dark middle (big ones read as eyes)
  float rp=uu*TAU*3.+dirS*2.*ga-fl*1.2566-hs*6.;
  float sR=1.+Af*.14*sin(rp)*(1.-uu),gR=-Af*.9*sin(rp)*(1.-uu);
  // WHIRLS: a raised whirlpool, neighbours turning opposite ways
  float tH=dirS*Af*(2.4+1.8*min(abs(swl),1.5))*(1.-uu)*(1.-uu)*smoothstep(0.,.45,uu),sH=1.-.22*Af*(1.-uu),gH=.55*uu/ru*Af;
  // (8 Dec, rebuilt) TORI: a fat glossy ring, the tube from .26 to .98 of the radius, the wall draped over it (packed at
  // both edges as on a round tube) and wound round it like a rope; black candy bands wind round the tube (the mids
  // roll them) and the hole looks down to the wall far below, in shade
  float sT=1.,gT=0.,tT=0.,stT=9.,bkT=0.,onT=0.;
  float tc=clamp((uu-.69)/.29,-1.,1.),tz=sqrt(max(1.-tc*tc,0.));onT=step(.4,uu);
  sT=mix(1.,(.69+.29*mix(tc,tc*(.64+.36*pow(abs(tc),6.)),min(Af,1.)))*iu,onT);gT=tc/max(tz,.18)*Af*.85*onT;
  tT=dirS*Af*(.45+.55*min(abs(swl),1.5))*tz*onT;
  float NT=10.+2.*floor(hs*4.),cbv=ga/TAU*NT+asin(tc)/PI*mix(3.,4.,step(.5,fract(hs*3.7)))*dirS-fl*.1*dirS;
  float arc=TAU*max(uu,.2)*R/NT,cbd=abs(fract(cbv)-.5)*arc;stT=abs(cbd-.2*arc);
  bkT=oBar(cbd,.13*arc,pxq)*onT*step(.12,tz);   // (10 Dec: .2 -> .13, narrower: on a huge torus they were wide black blades)
  // GEMS: cut stones, six or eight facets round a flat table; each facet bends the pattern its own way and the table
  // magnifies it, so the op-art spills from facet to facet like light through a jewel
  float sec=TAU/nG,gk=(floor(ga/sec)+.5)*sec;
  vec2 gd=vec2(cos(gk),sin(gk));
  float gp=dot(lv,gd)/(R*cos(.5*sec)),onG=step(gp,.44);
  float sG=mix(1.,.72,onG),gG=(1.-onG)*1.25*Af;
  // (8 Dec) PLEATS: every form folded like a paper medallion into 8, 12 or 16 pleats; the facets are lit and shaded in
  // turn and the stripes kink at every fold (a neon line runs down each fold)
  float sL=1.,dgL=9.;vec2 gL=vec2(0.),dL=vec2(0.);
  float NP=8.+4.*floor(hs*3.),pa=ga*NP/TAU+.25,pfr=fract(pa),ptri=abs(pfr-.5)*2.-.5,psg=step(.5,pfr)*2.-1.;
  sL=1.-.15*Af*(1.-uu);
  gL=tg*psg*.95*Af*smoothstep(0.,.25,uu)+rd*.4*uu/ru*Af;
  dL=tg*ptri*R*.16*Af*(1.-.6*uu)*smoothstep(0.,.2,uu);
  dgL=abs(fract(2.*pa+.5)-.5)*.5*TAU/NP*length(lv);
  // (8 Dec) SPIKES: every form a tall cone seen from above, its point leaning with the bass (each its own way); in this
  // world the wall between is a field of small studs leaning with it
  vec2 gK=vec2(0.),dK=vec2(0.);
  float sE=1.,gE=0.,stE=9.;
  // the point of a spike (and the top of a terrace stack) leans with the bass, each form its own way
  vec2 ap=vec2(cos(hs*TAU+dr*.3),sin(hs*TAU+dr*.3))*R*(.12+.34*min(uP3.x,1.2))*min(Af,1.);
  float k1=min(length(lv-ap*(1.-uu))/R,1.),k2=min(length(lv-ap*(1.-k1))/R,1.);
  vec2 kv=lv-ap*(1.-k2),kd=kv/max(length(kv),1e-4);
  gK=kd*1.3*Af;dK=(ap*(1.-k2)+kd*R*pow(max(k2,1e-4),.7)-lv)*min(Af,1.);
  // (8 Dec) TERRACES: round stepped towers, four to seven terraces stacked off-centre (the top leaning with the
  // bass), a broad flat top, a neon line on every terrace edge
  float nE=4.+floor(hs*4.),kE=min(.6*Af,.7),ke=max(k2,.3);
  sE=1.-.25*Af*(1.-k2);gE=(1.+kE*cos(TAU*ke*nE))*.85*Af*step(.3,k2);stE=mix(9.,abs(fract(ke*nE+.5)-.5)/nE*R,step(.3,k2));
  dK=mix(dK,(ap*(1.-k2)+kd*R*(ke+kE*sin(TAU*ke*nE)/(TAU*nE))-lv)*min(Af,1.),w3.w);
  gK=mix(gK,kd*gE,w3.w);
  float s=w1.x*sD+w1.y*sW+w1.z*sP+w1.w*sR+w2.x*sH+w2.z*sT+w2.w*sG+w3.x*sL+w3.y+w3.w*sE,tau=w1.y*tW+w2.x*tH+w2.z*tT;
  float wsum=w1.x+w1.y+w1.z+w1.w+w2.x+w2.z+w2.w+w3.x+w3.y+w3.w;
  s=mix(1.,s/max(wsum,1e-3),inF);tau*=inF;
  vec2 grad=(rd*(w1.x*gD+w1.y*gW+w1.w*gR+w2.x*gH+w2.z*gT)+dP*w1.z*gP+gd*w2.w*gG+w3.x*gL+(w3.y+w3.w)*gK)*inF;
  // inside every form the wall is drawn finer (huge forms 1.22x, big 1.35x, small 1.75x, finer still close up) and
  // turned its own way, slowly turning like a dial with the mids; (8 Dec) every snare snaps a third of the forms a
  // quarter turn (the next third on the next snare)
  float K=mix(1.,mix(mix(1.75,1.35,inB),1.22,inH)*(1.+.7*smoothstep(.9,2.5,uZoom)),inF);
  float snT=uP1.w-floor(hs*3.),snap=floor(snT/3.)+smoothstep(0.,1.,min(mod(snT,3.),1.));
  float rf=((hs-.5)*2.2+dirS*uM2[1].x*.4+dirS*TAU*wvP+dirS*1.5707963*snap)*inF;
  vec2 dq=rot(tau+rf)*lv*s*K-lv+(w3.x*dL+(w3.y+w3.w)*dK)*inF;
  // (6 Dec) NESTS: about half the big forms (and every huge one) hold a smaller one (a square or a hexagon, turning like
  // a dial the other way): a raised jewel with the pattern finer again and turned against the form round it
  float hN=mix(hA,hM,inH);
  float nOn=isB*inF*max(step(.4,mix(hB,hMb+.4,inH)),w2.z+w1.y+w1.w)*smoothstep(12.,26.,.4*R/pxq);
  vec2 ln=rot(hN*TAU-dirS*uM2[1].x*.7-dirS*TAU*wvP)*lv,an=abs(ln);
  float dn=mix(max(an.x,an.y),max(an.x*.866+an.y*.5,an.y),step(.5,fract(hN*3.1)))/R,rn=mix(.34+.1*mix(hB,hMb,inH),.3,w2.z);
  float inN=nOn*step(dn,rn),un=min(dn/rn,1.);
  dq=mix(dq,rot(.5*tau-rf-dirS*.8)*lv*(.72+.28*un)*K*1.6-lv,inN);
  grad=mix(grad,rd*un/sqrt(max(1.-un*un,.03))*.7*Af,inN);
  dq+=w2.w*inF*(1.-onG)*gd*(gp-.44)*R*.6*Af;
  // SWELLS: two crossing long waves fold the whole wall (the mids roll them along)
  vec2 e1=vec2(.8,.6),e2=vec2(-.47,.88);
  float p1=dot(q,e1)*TAU/(oMs*1.05)+fl*.5+dr*.2,p2=dot(q,e2)*TAU/(oMs*1.6)-fl*.3,AP=A*hfP;
  dq+=swP*AP*(e1*.42*sin(p1)+e2*.18*sin(p2));
  grad+=swP*AP*(e1*1.5*cos(p1)+e2*.45*cos(p2));
  // (8 Dec) WEAVE: the whole wall woven from two sets of ribbons that pass over and under each other; each set draws
  // the pattern its own way and in its own ink, round as a tube across its width and dipping where it passes under,
  // the under ribbon shaded where the upper one crosses it, the gaps falling away to the wall far below
  float wW=weP,topV=0.,onR=0.,eWh=9.,eWv=9.,shW=0.;
  float Pw=oMs*.42;vec2 f1=vec2(.8660254,.5),f2=vec2(-.5,.8660254);
  float wu=dot(q,f1)/Pw,wz=dot(q,f2)/Pw,iU=floor(wu+.5),jV=floor(wz+.5),fu=wu-iU,fv=wz-jV,hwR=.34*hfP;
  float inHr=step(abs(fv),hwR),inVr=step(abs(fu),hwR),zH=cos(PI*(wu+jV)),zV=-cos(PI*(wz+iU));
  topV=inVr*(1.-inHr*step(zV,zH));onR=max(inHr,inVr);
  float shH=inHr*(1.-topV),cHr=fv/max(hwR,1e-3),cVr=fu/max(hwR,1e-3);
  vec2 gWv=shH*(f2*cHr/max(sqrt(max(1.-cHr*cHr,0.)),.22)*.7+f1*.6*sin(PI*(wu+jV)))
          +topV*(f1*cVr/max(sqrt(max(1.-cVr*cVr,0.)),.22)*.7-f2*.6*sin(PI*(wz+iU)));
  dq+=wW*(topV*(vec2(-q.y,q.x)*.9-q)+onR*(shH*f2*fv+topV*f1*fu)*Pw*(-.35)*min(AP,1.));
  grad+=wW*gWv*min(AP,1.);
  eWh=abs(abs(fv)-hwR)*Pw+9.*inVr*step(zH,zV);eWv=abs(abs(fu)-hwR)*Pw+9.*inHr*step(zV,zH);
  shW=shH*step(zH,zV)*smoothstep(hwR+.22,hwR,abs(fu))+topV*step(zV,zH)*smoothstep(hwR+.22,hwR,abs(fv));
  // the field of studs between the spikes
  float wK=spP*cell*(1.-inF)*min(AP,1.),inK=0.,kr=9.,Pk=oMs*.2;
  vec2 kq=(fract(q/Pk+.5)-.5)*Pk;
  vec2 apk=vec2(cos(dr*.3+.8),sin(dr*.3+.8))*Pk*(.08+.2*min(uP3.x,1.2));
  float kr0=min(length(kq)/(.42*Pk),1.);kr=length(kq-apk*(1.-kr0))/(.42*Pk);inK=step(kr,1.);
  vec2 kn=(kq-apk*(1.-kr))/max(length(kq-apk*(1.-kr)),1e-4);
  grad+=wK*inK*kn*1.2;dq+=wK*inK*(kn*.42*Pk*pow(max(kr,1e-4),.7)+apk*(1.-kr)-kq);
  // (6 Dec) lit the right way round: raised forms stand up into the light from the top left, wells and dimples sink
  oRn=normalize(vec3(grad*.85,1.));
  oRin=max(max(inF,wW*onR),wK*inK);oRid=mix(hs,mix(.1,.7,topV),wW*onR);oRcell=cell;oRK=K;
  oRdp=w1.y*(1.-uu)*(1.-uu)*smoothstep(.03,.3,uu)*min(Af,1.)*inF;
  // the front of a world change flares as it passes (bezels, beads and the lift)
  float wf=step(.001,rt);
  oRwv=max(wv*inF,.3*wf*max((1.-hfF)*inF,.6*(1.-hfP)));   // (9 Dec: a world glides in, no flash)
  oRnI=inN;   // (10 Dec: this sat inside the comment above, so the nests never took their own ink)
  float rmB=abs(dB-1.)*Rb+9.*(1.-fwB)+9.*step(Rb,.04*oMs),rmC=abs(dC-1.)*Rc+9.*(1.-fwC)+9.*step(Rc,.03*oMs);
  float rmH=abs(dH-1.)*RH+9.*(1.-fwH)+9.*step(RH,.04*oMs);
  oRrim=min(min(min(mix(min(rmB,rmC),9.,inH),rmH),mix(9.,abs(dn-rn)*R*.85,nOn)),mix(9.,min(eWh,eWv),step(.5,wW)));
  oRbz=max(cell,wW);
  oRout=cell*(1.-inF)*(1.-wK*inK)+wW*(1.-onR);
  oRho=wW*(1.-onR);
  oRbk=w2.z*inF*bkT*(1.-inN)*min(Af*2.,1.);
  // pyramids and terraces are drawn as ziggurats (a neon line on every terrace edge and along the ridges), gems as cut
  // stones (round the table and down every facet edge), pleats with a line down every fold, tori with their bands edged
  oRpy=(pyr+gem+w3.x+w3.w+w2.z*onT)*inF*min(Af*1.5,1.)*(1.-inN);
  float stP=abs(fract(uq*ns+.5)-.5)/ns*R,stG=abs(gp-.44)*R*cos(.5*sec);
  float dgP=abs(abs(lv.x)-abs(lv.y))*.7071,dgG=mix(9.,length(lv)*abs(sin(ga-floor(ga/sec+.5)*sec)),1.-onG);
  oRst=min(min(mix(9.,stP,step(.5,pyr)),mix(9.,stG,step(.5,gem))),min(mix(9.,stE,step(.5,w3.w)),mix(9.,stT,step(.5,w2.z))));
  oRdg=min(min(mix(9.,dgP,step(.5,pyr)),mix(9.,dgG,step(.5,gem))),mix(9.,dgL,step(.5,w3.x)));
  // the form whose rim is nearest (for the bead rings)
  float nb=step(rmB,rmC),nh=max(step(rmH,min(rmB,rmC)),inH);
  oRlr=mix(mix(lc,lb,nb),lh,nh);oRR=mix(mix(Rc,Rb,nb),RH,nh);
  oRbw=cell*max(1.-pyr-gem-w3.x-w3.w,0.)*mix(.4+.6*nb,1.,nh);
  // drop shadows of the raised forms on the wall below-right (the huge forms cast theirs over the forms round them too)
  float rB=oB.z*hfB,rC=oC.z*hfC,rH=oH.z*hfH*fwH;
  vec2 so=Lw*.17;
  float sB=mix(length(lb+so*Rb),max(abs(lb.x+so.x*Rb),abs(lb.y+so.y*Rb)),oB.x)/Rb;
  float sC=mix(length(lc+so*Rc),max(abs(lc.x+so.x*Rc),abs(lc.y+so.y*Rc)),oC.x)/Rc;
  float sHh=mix(length(lh+so*RH),max(abs(lh.x+so.x*RH),abs(lh.y+so.y*RH)),oH.x)/RH;
  oRsh=max(max(smoothstep(1.08,.86,sB)*rB,smoothstep(1.1,.84,sC)*rC)*(1.-inB)*(1.-step(dC,1.))*(1.-inH),smoothstep(1.06,.9,sHh)*rH*(1.-inH));
  oRsh=max(oRsh*min(A,1.)*cell,wW*shW*.85);
#ifndef PHONE
  dq+=lv-foot;
  // The raised inset occludes the print. Its edge casts a close black cut and
  // a longer shadow behind it. In a well the mouth blocks light on the near wall.
  float face=dot(rd,Lw);
  float flank=clamp(.52-face,0.,1.);
  float inset=nOn*(1.-inN)*(1.-smoothstep(0.,.026+.135*flank*height,dn-rn));
  float throat=hollow*inF*(1.-inN)*height;
  float lip=smoothstep(.69,1.,uu)*clamp(.4+face,0.,1.);
  oContact=max(inset*(.69+.25*flank),throat*(.78*lip+.86*(1.-uu)));
  oContact=max(oContact,.7*oRsh);
  oReliefLight=clamp(dot(oRn.xy,Lw)*1.34,-1.,1.)*oRin;
  // Light the whole plate as a unit. Anchoring to its centre rather than
  // shading the screen keeps its face coherent through a fold or camera move.
  float focus=1.-smoothstep(.18,1.55,dot(view,view)/(.092/(zs*zs)+R*R));
  oLead=inF*hfF*focus*(.54+.46*isB)*(1.-.66*throat);
  oLead+=wW*onR*mix(.25,.88,shH*step(zV,zH)+topV*step(zH,zV));
#if HD>=1
  // Cut inward from the bezel. A whole number of flutes meets on the angle seam.
  // The smaller setting turns against the outer one. Use the actual footprint on
  // each ring so a small inset loses the fine cuts before its parent does.
  float count=(32.+8.*floor(4.*hs))*(1.-.5*inN);
  float teeth=ga*(count/TAU)+dirS*(1.-2.*inN)*fl*.25;
  float pitch=TAU*length(lv)/count;
  oCollar=vec4(teeth,pitch,face*(1.-2.*hollow*(1.-inN)),inF*hfF);
#endif
#endif
  return q+dq;
}
// (9 Dec 2026, Claude) THE GREAT DESIGN: every world lays one large op-art structure over the whole wall, in which
// figure and ground swap (the stripes print the other way round inside every other band or cell, with a black keyline
// on every border). From far out it is the composition: big bright bands or cells against dimmed ones; at home one or
// two of its borders cross the view; close up you are inside one band. Six designs, one per world (from the relief
// mood), the old one morphing into the new one while a world changes:
//   0 RILEY: long wave bands sweeping the whole frame, the bass swelling the waves
//   1 LOZENGES: nested lozenges nesting off-centre (each one shifted further), the bass pushing them further out of true
//   2 FAN: an interference fan, arcs bowing between two points far off the view
//   3 TUNNEL: a checker tunnel (log-polar checks) round a point off the middle, the checks rushing in with the mids
//   4 BULGE: a Vasarely checker swelling over a great sphere, the bass bulging it
//   5 TILING: a checker whose cells morph slowly between squares and rhombi
// returns (band coordinate F, cell coordinate G, |grad F|, |grad G| per wall unit); G and its gradient are 0 for banded designs
vec4 oMac(vec2 p,float ty,float hs,float W,float ph){
  vec4 a=max(1.-abs(ty-vec4(0.,1.,2.,3.)),0.);vec2 b=max(1.-abs(ty-vec2(4.,5.)),0.);
  float th=hs*TAU,dr=uM2[1].z;
  vec2 e1=vec2(cos(th),sin(th)),e2=vec2(-e1.y,e1.x);
  float u=dot(p,e1),v=dot(p,e2);
  // RILEY
  float wR=1.25+.35*fract(hs*7.),kR=.62+.2*fract(hs*3.),AR=(.32+.34*min(W,1.3))*wR,cR=cos(u*kR+dr*.21);
  float FR=(v+AR*sin(u*kR+dr*.21)*(.75+.25*sin(u*.23+dr*.1)))/wR;
  float gR=sqrt(1.+AR*AR*kR*kR*cR*cR)/wR;
  // LOZENGES (eccentric: the linear term shifts every nested contour further than the last)
  float wL=.95+.3*fract(hs*5.),eL=.24+.2*min(W,1.3);
  float FL=(abs(u)*.72+abs(v)+eL*u+.22*v)/wL;
  float gL=length(vec2(.72*sign(u)+eL,sign(v)+.22))/wL;
  // FAN (arcs through two points; the angle jumps by a whole number of even bands, so the swap never seams)
  vec2 f1=p-e1*4.2-e2*2.6,f2=p+e1*3.6+e2*1.8;
  float r1=max(dot(f1,f1),1e-3),r2=max(dot(f2,f2),1e-3),NF=16.;
  float FF=(oAtan(f1)-oAtan(f2))*NF/TAU;
  float gF=NF/TAU*length(vec2(-f1.y,f1.x)/r1-vec2(-f2.y,f2.x)/r2);
  // TUNNEL (log-polar checks round a point off the middle)
  vec2 tp=p-e1*1.1;float tr=max(length(tp),1e-3),NT=14.;
  float FT=log(tr)*NT/TAU,GT=oAtan(tp)*NT/TAU+.08*dr,gT=NT/TAU/tr;
  // BULGE
  vec2 bc=p-e2*1.4;float bk=(.3+.3*min(W,1.3))*exp(-dot(bc,bc)*.09),wB=1.05;
  vec2 pb=p-bc*bk;
  float gB=(1.-.6*bk)/wB;
  // TILING (the cell axes turn against each other: squares, rhombi, squares)
  float mo=.42*sin(dr*.13+hs*9.);
  vec2 t1=rot(mo)*e1,t2=rot(-mo)*e2;float wT=1.15;
  float F=a.x*FR+a.y*FL+a.z*FF+a.w*FT+b.x*dot(pb,e1)/wB+b.y*dot(p,t1)/wT;
  float G=a.w*GT+b.x*dot(pb,e2)/wB+b.y*dot(p,t2)/wT;
  float gf=a.x*gR+a.y*gL+a.z*gF+a.w*gT+b.x*gB+b.y/wT,gg=a.w*gT+b.x*gB+b.y/wT;
  return vec4(F+ph*(1.-.5*a.w),G+ph*.5*a.w,gf,gg);
}
void realm(){
  vec2 sp=scr();
  float W=uP3.x,flow=uP3.y,sw=uP3.z,sn=uP3.w,dr=uM2[1].z;
  // ASYMMETRIC LIVING OPTICAL FIELD: two counter-orbiting magnifying/pinch vortices + sweeping diagonal S-currents
  vec2 c1=vec2(-.44*cos(dr*.29)-.16*sin(dr*.19+1.1),.24*sin(dr*.37+.4));
  vec2 c2=vec2(.46*cos(dr*.26+.65)+.14*cos(dr*.17-.7),-.25*sin(dr*.33+1.3));
  vec2 d1=sp-c1,d2=sp-c2;
  float g1=exp(-dot(d1,d1)*2.2),g2=exp(-dot(d2,d2)*2.6);
  float mag1=(.10+.08*W)*g1,mag2=(.08+.07*W)*g2;   // (5 Dec: about half, so the relief reads)
  float crl1=(.06+.13*sw)*g1,crl2=(.07+.14*sw)*g2;
  vec2 lensD=-mag1*d1+crl1*vec2(-d1.y,d1.x)+mag2*d2-crl2*vec2(-d2.y,d2.x);
  float cPh=dr*.62+flow*.18;
  vec2 sCur=vec2(sin(sp.y*2.5+sp.x*.9+cPh)*(.026+.024*W),cos(sp.x*2.1-sp.y*1.1-cPh*.82)*(.028+.026*W));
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
  vec2 wSwell=(.08+.07*W)*vec2(sin(qBase.y*.42+qBase.x*.21+dr*.48),cos(qBase.x*.36-qBase.y*.24-dr*.39));
  vec2 q0=qBase+wSwell;
  // (5 Dec 2026, Claude) uM2[0].x = front style + 8 x relief mood A + 128 x mood B + blend A -> B (fraction)
  float st=mod(floor(uM2[0].x),8.),mA=mod(floor(uM2[0].x/8.),16.),mB=floor(uM2[0].x/128.),mt=fract(uM2[0].x);
  vec3 Lv=normalize(vec3(-.55,.62,.58));
  vec2 Lw=rot(uP2.z)*Lv.xy;
  // relief height: the bass lifts every form, the kick pops it, the kick ring lifts what it passes, the snare jolts it
  float RA=clamp(.48+.58*min(W,1.2)+.44*uM1[0].y+.32*rg+.24*sn,0.,1.4);   // (8 Dec: the bass moves the height further)
  vec2 q=oRelief(q0,mA,mB,mt,RA,Lw);
  float px0=max(length(fwidth(q))*.7071,1e-4),pxR=max(length(fwidth(q0))*.7071,1e-4);
  // (9 Dec 2026, Claude) the great design of this world (and the next one, morphing into it while the world changes),
  // anchored off the middle of the view; the mids slide its bands, (10 Dec: the snare no longer swaps figure and ground)
  // the kick's pressure ring and the lenses ripple it with the wall
  float hMA=h11(mA*3.7+.4),hMB=h11(mB*3.7+.4),phM=flow*.08;
  vec2 pM=q0-uP2.xy-rot(uP2.z)*vec2(.62,-.38)/uZoom*uP2.w;
  // The design is invisible at home. Only a change of world needs a second print.
  vec4 M=vec4(0.);
  if(uZoom<.5){
    M=oMac(pM,mod(mA*5.+4.,6.),hMA,W,phM);
    if(mA!=mB)M=mix(M,oMac(pM,mod(mB*5.+4.,6.),hMB,W,phM),smoothstep(.1,.9,mt));
  }
  float dMF=min(fract(M.x),1.-fract(M.x))/max(M.z*pxR,1e-5);
  float dMG=mix(1e4,min(fract(M.y),1.-fract(M.y))/max(M.w*pxR,1e-5),step(1e-4,M.w));
  // (9 Dec, second round) the great design belongs to the far view: it fades in below zoom .5, so the home and close
  // views keep the motif's own bold bands whole
  float sM=smoothstep(10.,22.,1./max(max(M.z,M.w)*pxR,1e-5))*smoothstep(.5,.3,uZoom);
  // (10 Dec) no snare wipe any more: every snare swapped figure and ground along a front sweeping diagonally across
  // the far view, which flashed big bands from bright to dark ("flashing through diagonally"); the swap holds still now
  float polM=mod(floor(M.x)+floor(M.y),2.)*sM;
  float klM=clamp(1.45+1.1*uM1[2].x+.0014*uRes.y*sM-min(dMF,dMG),0.,1.)*sM;   // the hats thicken the keylines
  // seven travelling transition fronts: 0 figure-by-figure from centre, 1 across, 2 scalloped iris, 3 venetian slats,
  // 4 morph (fine slats changing one by one), 5 scattered figures, 6 spiral sweep; smooth fronts (2, 3, 6) cut with a
  // laser prism seam. (5 Dec, Claude) every pixel draws ONE motif, the old or the new one, so the shader holds one copy
  // of the twenty motifs instead of two: half the compile, and a lighter frame while a change runs
  // (8 Dec: the front's angle comes from a hash of the new code; the fourth slot carries the snare count now)
  float b=0.,dsf=0.,fp=uP1.z*1.35-.12,sl=length(sp);
  vec4 s1=max(1.-abs(st-vec4(0.,1.,2.,3.)),0.);vec3 s2=max(1.-abs(st-vec3(4.,5.,6.)),0.);
  float smf=s1.z+s1.w+s2.z;
  if(uP1.z>=0.){
    float fa=h11(mod(uP1.y,4096.)*.0137+.3)*TAU;
    vec2 fd=vec2(cos(fa),sin(fa)),fn=vec2(-fd.y,fd.x);
    vec2 tc=rot(-uP2.z)*(floor(q)+.5-uP2.xy)*uZoom/uP2.w;
    float an=oAtan(sp)/TAU;
    dsf=s1.x*length(tc)*1.1+s1.y*(dot(tc,fd)*.55+.6)+s1.z*(sl*1.05+.025*sin(an*TAU*12.+fa))
             +s1.w*(dot(sp,fd)*.5+.48+.22*h11(floor(dot(sp,fn)*7.)+fa))+s2.y*h21(floor(q)+fa)*1.15
             +s2.z*(fract(an+fa/TAU)*.6+sl*.55);
    float fw=mix(mix(.1,.3,s1.x),.008,smf);   // (9 Dec: figure by figure, slower)
    b=mix(smoothstep(fp+fw,fp-fw,dsf),step(h11(floor(dot(sp,fn)*34.)+fa)*.9+.05,uP1.z),s2.x);
  }
  float bs=step(.5,b)*step(0.,uP1.z),code=mix(uP1.x,uP1.y,bs);
  vec2 qa=oWin(q,floor(code/8192.));
  float we=oWe,wb=oWb,wi=oWi,wn=oWn,wc=oWc;
  oPx=px0*oWs;
  oMotif(qa,code);
  float ph=oF+wn,ps=oG+wn,xr=oX,gc=oC+wc,sh=oS,sh2=oS2,lv=oL,dt=oDt,sp3=oSp,rm3=oRm,J=oJ;
  // snare: velvety elastic harmonic wave breathes smoothly across the silk phase (zero jerky sideways step!)
  ph+=.30*sn*sin(sp.x*2.8-sp.y*2.1+dr*.75)*(1.-.45*dt);
  // kick pressure wave softly refracts ribbon phase & swells tube thickness as it rolls past
  ph+=.16*rg*(1.-dt);
  // (25 Nov, Claude) highs: the stripes themselves ripple, straight in quiet passages and wavy as the cymbals and air come
  // in (a change of shape, not of light); two crossing swells drifting with the mids' flow, in view space so they are
  // continuous over every motif's seams
  float hrp=flow*.9+dr*.5;
  ph+=.45*uM1[2].y*(sin(spW.x*4.+spW.y*1.7+hrp)+sin(spW.y*3.8-spW.x*1.6-hrp*.8))*(1.-dt);   // (10 Dec: .55 -> .45, calmer)
  // (25 Nov, Claude) the ink width answers every part of the music: bass and the figure's own band fatten it, the kick
  // ring swells it as it passes, and the highs add a hair
  float d=clamp(.56+.17*W+.24*rg+.08*lv+.07*uM1[2].y,.42,.78);   // (9 Dec, second round: bolder ink)
  // (9 Dec, second round) a figure changing motif glides: its bands thin to fine lines, the new motif prints in fine
  // lines and swells to full weight, instead of a hard cut
  if(uP1.z>=0.)d*=mix(.18,1.,smoothstep(.05,.8,abs(b-.5)*2.));
  // (9 Dec) figure and ground swap inside the figure bands of the great design: the stripes print the other way round
  ph-=d*polM;ps-=d*polM;d=mix(d,1.-d,polM);
  // far out the figure of the design prints ink-heavy (the black lines thin, not below about 1.5 px at 1080p) and its ground falls back
  float zf=smoothstep(.46,.17,uZoom)*sM;
  d=mix(d,mix(min(d,.57),max(d,.76),polM),zf);
  // (26 Nov, Claude) footprint without a one-pixel spike on the jump lines: coils and corridors wind whole turns, so
  // their phase jumps by a whole number on one line (the atan line, one corridor corner); each motif also says what
  // its phase would be with that line moved elsewhere (oJ), and the smaller footprint is right everywhere
  float wf=min(fwidth(ph),fwidth(ph+J)),wg=fwidth(ps);
  // At the far end merge pairs a little sooner, especially on the ground.
  // Limit the duty against the surviving stripe. Using the original, tiny period
  // forced both figure and ground to 50% ink on the most tightly packed forms.
  float merge=zf*(1.-dt);
  vec2 oct=clamp(log2(max(vec2(wf,wg),1e-5)/.2)+merge*(.95-.35*polM),0.,3.);
  float minInk=min(1.6*wf*exp2(-oct.x*merge),.5);
  d=clamp(d,minInk,1.-minInk);
  // Only crossing inks need the second stripe and its engraving. Keep both phase derivatives above.
  float a=mix(oStripe(ph,d,wf,oct.x),oPulse(ph,d,wf),dt),c=0.;
  if(xr>0.)c=oStripe(ps,d,wg,oct.y);
  float iA=a*(1.-c*xr),iB=c*xr*(1.-a),iX=a*c*xr;
  // The front already chose a single motif code for this pixel, including its inks.
  mat3 PM=oPal(mod(floor(code/512.),16.));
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
              +.24*(g1-g2)+.18*rg+.26*sn*(.45+.55*snSwp)+.56*hi*sin(dot(sp,vec2(2.3,-1.7))+dr*.7)
              // (25 Nov, Claude) the colour families stream across the wall with the mids' flow (flow wraps at 200, so
              // this wraps at a whole number of ink cycles: no jump)
              +.055*flow;
  // (5 Dec) every relief form takes its own ink family
  gc+=oRin*floor(oRid*3.)/3.+oRnI*.34;
  // (9 Dec, second round) the bands of the great design run through all three inks of the set
  gc+=sM*mod(floor(M.x),3.)*.34;
  // (9 Dec, second round) the colour follows the bands: band after band the ink alternates, lead and another (the step
  // lands in the black gap, where a band begins; two steps make a whole cycle, so a coil that winds a whole number of
  // turns, always an even number of bands, shows no seam), and the slow colour field over the wall is half as steep, so the
  // inks change band by band, not as blobs laid across the bands; merged far-out stripes keep one ink each
  float sLm=exp2(-floor(oct.x+.3)),sLmB=exp2(-floor(oct.y+.3));
  float bnA=mod(floor(ph*sLm),2.)*.5,bnB=mod(floor(ps*sLmB),2.)*.5;   // (the same steps modulo a whole ink cycle)
  // (10 Dec) where even the merged bands fall under about three pixels (packed rims of domes and tori, small forms far
  // out) the band-by-band ink step would change ink from pixel to pixel (speckle): it fades out there by footprint
  bnA*=smoothstep(.7,.33,wf*sLm);bnB*=smoothstep(.7,.33,wg*sLmB);
  float cHalf=-.5*(.42*sp.x*cos(irid*.58)+.36*sp.y*sin(irid*.46)+.26*sin(sp.x*2.1-sp.y*1.55+irid*1.25)+.24*(g1-g2));
  bnA*=1.-zf;bnB*=1.-zf;   // far out the design's own bands carry the inks
  float gcA=gc+cField+cHalf+irid*.22+vA*.12+bnA,gcB=gc+cField+cHalf+irid*.22+.34+vB*.12+bnB,gcH=gc+cField+cHalf+irid*.22+.67+bnA;
  oGw=fwidth(gcA);
  vec3 kA=oGrad(PM,gcA);float klI=oKl;
  vec3 kB=oGrad(PM,gcB),kH=oGrad(PM,gcH);
  float macroLit=1.+.11*(g1-g2);
  float lift=(1.+.34*lv+.14*eng+.12*W)*(1.+.50*rg+.14*fract(uM1[2].z)+.35*oRwv)*macroLit;
  float hk=max(hat,hi*.68);
  vec4 dA=oDet(ph,d,wf,hk,dt);
#if HD>=1
  vec2 etchA=oEtch;
  oEtch=vec2(0.);
#endif
  vec4 dB=vec4(0.);
  if(xr>0.)dB=oDet(ps,d,wg,hk,0.);
  float fl=hat*(.4+.85*swp)+spk*.14*swp+sn*.18;   // (10 Dec: the hats' edge flash a notch softer, no strobing)
  float gl=smoothstep(.82,1.08,sh)*(hat*1.10+hi*.55+snSwp*.85);
  // 3rd-accent prism filament cores & iridescent satin-silk veins (flows cyan/gold/turquoise right along warm ribbons!)
  vec3 hotA=mix(kA*1.38,kH*1.34,.40)+kA*.16;
  vec3 hotB=mix(kB*1.38,kH*1.34,.40)+kB*.16;
  vec3 coreA=mix(kA,hotA,.48*dA.z*(.72+.42*hat+.34*hi));
  vec3 coreB=mix(kB,hotB,.48*dB.z*(.72+.42*hat+.34*hi));
  coreA=mix(coreA,kH*1.18,clamp(vA*(.7+.8*hi),0.,.62));
  coreB=mix(coreB,kA*1.18,clamp(vB*(.7+.8*hi),0.,.62));
  float eA=(sh*lift+.76*gl)*dA.y*(1.+vA*.85+(.32+.85*hat+.42*hi)*dA.z)+fl*(dA.w*1.15+dA.z*.32)+rg*dA.w*.58;
  float eB=(sh2*lift+.76*gl)*dB.y*(1.+vB*.85+(.32+.85*hat+.42*hi)*dB.z)*1.12+fl*(dB.w*1.15+dB.z*.32)+rg*dB.w*.58;
  vec3 paper=vec3(.004,.002,.011)+.010*kH*(.2+.8*eng);
  vec3 col=paper+iA*coreA*eA+iB*coreB*eB;
  // dedicated multi-color prism audio highlights: snare sweeps & hi-hat diamond glints fire in vivid 3rd-accent kH/kB!
  col+=kH*(iA*(snSwp*1.35*(dA.w+.42*dA.z)+hat*swp*1.10*dA.w)+iB*(snSwp*1.35*(dB.w+.42*dB.z)+hat*swp*1.10*dB.w));
  col+=kB*rg*(iA*dA.w+iB*dB.w)*.55;
  // translucent sculpted caustic-crystal overlaps (curved liquid interference ridges only)
  if(xr>0.){
    float xCore=.24+.52*dA.z*dB.z+.36*sp3;
    col+=iX*mix(kH,oMix(kA,kB,.5),.42)*xCore*lift*(.55+.45*sh);
  }
  float dark=clamp(1.-iA-iB-iX,0.,1.);
  // 3D glossy glass specular glints & iridescent Fresnel rim / bevel glow in pure saturated accent prism hues!
  vec3 specCol=mix(kH,kB,.35+.25*sin(irid*1.7+sp.x*2.5));
  // (25 Nov, Claude: no grey lift on the glints, they stay the ink's own colour)
  // (9 Dec, Claude) glints and rim lights are printed as hard-edged flat shapes (a threshold of the old soft light),
  // not airbrushed glows: no sheen
  // (the highs and the kick grow the glint shapes, the bass and the kick the rim shapes: the light changes shape, not blur)
  float spQ=clamp((sp3-.5+.22*hi+.1*rg)/max(fwidth(sp3),.004)+.5,0.,1.),rmQ=clamp((rm3-.55+.12*hi+.12*W+.15*rg)/max(fwidth(rm3),.004)+.5,0.,1.);
  col+=specCol*spQ*.62*(.36+.50*hat+.42*hi+.34*rg+.44*snSwp+.18*spk)*(iA+iB+.45*iX);
  // (25 Nov, Claude) the rim / core glows sit on the inks; in the black gaps only a trace of them, so the gaps stay ink
  // black instead of a glowing veil over the pattern
  col+=mix(kH,kB,.42)*rmQ*.55*(.32+.26*lv+.36*hat+.32*hi+.36*rg+.56*sn+.58*snSwp)*(1.-dark);
  float hl=max(dA.x,dB.x*xr)*dark;
  col+=kH*hl*(.32+1.1*hi+1.5*hat+.48*snSwp+.28*spk);
  // (25 Nov, Claude) a second, deeper wall behind the inks, seen through the black gaps wherever they are a few pixels wide:
  // a lattice of Vasarely target rings at its own scale, gliding at half the camera's pace (parallax: it zooms less than
  // the front wall), rings swelling with the bass and streaming outward with the mids, in the set's third ink
  vec2 qd=uP2.xy*.55+rot(.62-.45*uP2.z)*(spW/pow(uZoom,.55)*uP2.w)*1.9;
  vec2 ldc=fract(qd)-.5;
  float rdk=9.-2.2*W,rdd=length(ldc)*rdk-flow*.55,wdd=rdk*1.9*uP2.w/(uRes.y*pow(uZoom,.55));
  rdd=((abs(ldc.x)+abs(ldc.y))*.8+.22*ldc.x)*rdk-flow*.55;   // (9 Dec) off-centre lozenges, not target rings
  float ringD=oPulse(rdd,.16+.2*hi,wdd)*smoothstep(.45,.2,wdd)*smoothstep(.5,.36,max(abs(ldc.x),abs(ldc.y)));
  float gapW=min((1.-d)/max(wf,1e-4),mix(1e3,(1.-d)/max(wg,1e-4),xr));
  col+=dark*(1.-hl)*smoothstep(3.5,8.,gapW)*ringD*mix(kB,kH,.5)*(.34+.3*lv+.22*W+.4*rg+.36*hat+.3*hi);
  // offset luminous screen-print fringe on the shadow edge of every ribbon when the obsidian valley is wide enough
  // (26 Nov, Claude: plain pulses; the fringe only shows where stripes are 5+ px wide, where oStripe is this pulse)
  // (9 Dec: in the base tier too, a crisp misregistered second print in the next ink, now that the gaps have no glow)
  float fA=oPulse(ph-1.7*wf,d,wf)*(1.-a)*smoothstep(5.,10.,(1.-d)/max(wf,1e-4));
  float fB=0.;
  if(xr>0.)fB=oPulse(ps-1.7*wg,d,wg)*(1.-c)*smoothstep(5.,10.,(1.-d)/max(wg,1e-4))*xr;
  col+=dark*(kB*fA+kA*fB)*(.40+.55*hat+.45*hi+.15*W+.2*rg)*sh;
  // (5 Dec 2026, Claude) the relief light: forms lit from the top left, a glossy highlight that the hats, highs and
  // snare glint on, wells darkening toward their depth, drop shadows on the wall, and a neon bezel round every form
  vec3 Lw3=vec3(Lw,Lv.z);
  float shd=(.2+1.4*max(dot(oRn,Lw3),0.))/(.2+1.4*Lv.z)*(1.-.4*oRdp);
  float spec=pow(max(dot(oRn,normalize(Lw3+vec3(0.,0.,1.))),0.),16.)*smoothstep(.03,.3,length(oRn.xy));
  // (9 Dec, Claude) the forms are modelled in four flat tones with hard edges (shade, half shade, lit, full light), like
  // a screen print, and their highlight is a hard-edged flat glint: crisp close up instead of a soft sheen
  float fwS=max(fwidth(shd),.01);
  shd=.54+.22*clamp((shd-.6)/fwS+.5,0.,1.)+.24*clamp((shd-.9)/fwS+.5,0.,1.)+.22*clamp((shd-1.12)/fwS+.5,0.,1.);
  spec=clamp((spec-.45)/max(fwidth(spec),.01)+.5,0.,1.)*.8;
  // the flat wall between the forms lies back in shade (with a contact moat round every form), so the forms stand out;
  // (8 Dec) far out it falls deeper still, so from far away the forms stand as separate shapes on dark paper
  float outF=oRout;
#ifndef PHONE
  // Keep the four printed steps, with a directional falloff across each one.
  shd*=1.08+.46*oReliefLight;
#endif
  col*=shd*(1.-.5*oRsh)*max(1.-outF*max(.5-.14*W-.22*sn-.16*snSwp,.14)-outF*.3*smoothstep(.05*oMs,.0,oRrim)
       -outF*.12*smoothstep(.42,.17,uZoom),.03);   // (10 Dec: .32 -> .12, the far view was too dark)
  // (8 Dec) the hole of a torus and the gaps of the weave look down to the wall far below
  col*=1.-.62*oRho;
  // A broad glint catches the printed ridges, leaving the cuts between them dark.
  float glossInk=1.55-dark*(1.1+.37*smoothstep(.65,1.4,uZoom));
  col+=mix(kH,kA,.3)*spec*glossInk*(.6+1.6*hat+.7*hi+.5*rg+.6*snSwp)*oRin;
  // (6 Dec) a second, coloured light from the lower right picks out the shaded side of every form in the set's other
  // inks, so each form is modelled in two colours of light
  float bnc=max(dot(oRn,normalize(vec3(-Lw,.4))),0.);
  bnc=clamp((bnc-.55)/max(fwidth(bnc),.01)+.5,0.,1.)*.4;
  col+=(kB*.62+kH*.25)*bnc*clamp(iA+iB+iX,0.,1.)*oRin*(.32+.25*W+.2*rg);
#if HD>=1
  // Print onto the relief, underneath all its bezels and windows.
  float detailInk=smoothstep(.35,.85,uZoom)*smoothstep(.35,1.8,uDetail);
  vec2 etch=detailInk*(iA*etchA+iB*oEtch);
  col=mix(col,paper,.86*etch.x);
  col=mix(col,kH*shd*(.86+.35*hi+.32*hat),.82*etch.y);
#ifndef PHONE
  // Close inside broad ribbons, the centre line opens into linked lozenges.
  // The mids feed the links along the silk. The highs open the dark setting.
  float link=ps*.5+.125*flow+.35*dot(qa,vec2(1.,.7));
  float span=d/max(wf,1e-4),linkPx=max(fwidth(link),1e-4);
  float facet=abs(fract(link)-.5);
  float tip=abs(fract(ph)/d-.5)*4.5+facet;
  float tipPx=linkPx+4.5/span;
  float openCut=.5+.5*cos(dr*.48+uSeed.x*TAU);
  float inlay=iA*detailInk*(1.-dt)*smoothstep(21.,44.,span)*(1.-smoothstep(.03,.08,linkPx));
  float bezel=oBar(tip,.29+.13*hi,tipPx);
  float enamelCut=oBar(tip,.10+.14*openCut,tipPx);
  col=mix(col,mix(paper,kH*shd*(1.+.64*hat),enamelCut),bezel*inlay*(.74+.26*openCut));
#endif
#endif
#ifndef PHONE
  col*=1.-oContact;
  // The small forms stay legible but leave a quiet interval around the lead.
  // Let the inset and the top strip of a crossing catch the moving light.
  float front=clamp(oLead+.33*oRnI,0.,1.);
  // Keep the wall responsive at home. Only pull back the smaller marks when
  // there are enough plates in view to compete with the great design.
  col*=1.+front*(.29+.12*eng+.17*snSwp)-zf*(.18*oRcell+.16*oRout);
#endif
  float bzD=oBar(oRrim,max(.009*oMs,pxR*.85),pxR)*oRbz,bzL=oBar(oRrim,max(.0022*oMs,pxR*.8),pxR)*oRbz;
  float bzO=oBar(oRrim-.016*oMs,max(.001*oMs,pxR*.8),pxR)*oRcell*outF;
  col=mix(col,paper,bzD*.94);
  // (8 Dec) black candy bands round the tori
  col=mix(col,paper,oRbk*.66);   // (10 Dec: a deep shade band, the pattern still showing through, not an empty black blade)
#if HD>=1 && !defined(PHONE)
  // A milled inner lip. Section changes bring another cut, from oblique
  // notches to a folded chevron. The snare travels across its polished edge.
  float width=.014+.005*min(W,1.)+.006*oLead;
  float edge=(oRrim-.014)/width,edgePx=pxR/width;
  float reliefCut=oCollar.w*smoothstep(.55,1.6,uDetail)*smoothstep(3.,10.,width/pxR);
  float cutPhase=mix(cos(1.6*mA),cos(1.6*mB),smoothstep(.12,.88,mt));
  float chase=smoothstep(-.6,.6,sin(dr*.46+cutPhase+oRid*TAU));
  float tooth=oCollar.x+.58*mix(edge,abs(edge-.5),chase);
  float toothPx=pxR/max(oCollar.y,1e-4)+.58*edgePx;
  float facets=oBar(fract(tooth)-.5,.055+.045*hi,toothPx)*(1.-smoothstep(.14,.31,toothPx));
  float trim=oBar(edge-.92,.08,edgePx),cove=oBar(edge-.5,.5,edgePx);
  float polish=.76+.61*oCollar.z+.24*snSwp+.3*hat;
  vec3 metal=mix(PM[1],PM[0],step(.5,oRid));
  // A short bright bevel on the light side, a narrow return on the dark side.
  // Leave both edges intact across the grooves so the silhouette reads first.
  float bevel=oBar(edge-.18-.13*oCollar.z,.07,edgePx);
  vec3 rail=metal*polish*(.21+.48*edge+.18*oLead)*(1.-.86*facets);
  rail=mix(rail,metal*(.8+polish),bevel);
  rail=mix(rail,PM[2]*(.48+polish),trim);
  col=mix(col,rail,cove*reliefCut*.98);
  klI*=1.-cove*reliefCut;
#endif
  if(oRpy>0.){
    float pyL=max(oBar(oRst,max(.0016*oMs,pxR*.8),pxR)*step(.03*oMs,oRrim),oBar(oRdg,max(.0022*oMs,pxR*.8),pxR))*oRpy;
    col=mix(col,paper,oBar(oRst,.0055*oMs,pxR)*step(.03*oMs,oRrim)*oRpy*.85);
    col+=pyL*mix(kH,kB,step(.5,fract(oRid*5.)))*(.9+1.9*hat+.6*rg+.4*hi);
  }
  // a ring of ringed beads round every form: a light chases round it with the mids' flow, the hats twinkle them
#ifndef PHONE
  float beadCover=0.;
#endif
  // A bead radius of one pixel or less fades to zero.
  if(oRbw>0. && pxR<.0105*oMs){
    float bAn=oAtan(oRlr)/TAU,bN=floor(TAU*(oRR+.028*oMs)/(.055*oMs)),bI=floor(bAn*bN+.5);
    float bAa=bI/bN*TAU,bRo=oRR+.028*oMs;
#ifdef PHONE
    float bDs=length(oRlr-bRo*vec2(cos(bAa),sin(bAa))),bRr=.0105*oMs;
    float bDot=oBar(bDs,bRr*.55,pxR),bRing=oBar(bDs-bRr*.92,max(bRr*.14,pxR*.8),pxR);
    float bDk=oBar(bDs,bRr*1.25,pxR);
#else
    vec2 bead=oRlr-bRo*vec2(cos(bAa),sin(bAa));
    float bRr=.0105*oMs;
#endif
    float bCh=exp(-fract(bI/bN*2.-flow*.16-oRid)*5.),bTw=h11(bI*1.7+oRid*31.+floor(uTime*3.));
    bCh=step(.45,bCh);   // (9 Dec) a chase of lit and unlit beads, not a smeared glow
    oRbw*=smoothstep(1.,2.2,bRr/pxR);   // (9 Dec) far out the beads fade instead of sparkling into static
    float bLit=.45+.9*bCh+.9*hat*step(.55,bTw)+.25*hi+1.6*oRwv;
#ifdef PHONE
    col=mix(col,paper,bDk*oRbw*.9);
    col+=oRbw*(bDot*mix(kA,kH,step(.5,fract(bI*.5)))*bLit*1.2+bRing*kB*(.5+.5*hat));
#else
    // Beads have their own continuous body and a contrasting wire setting.
    // Use the same light as the relief, rotated into wall space with the camera.
    vec2 bp=bead/bRr;
    float br=length(bp),aa=pxR/bRr;
    float bz=sqrt(max(1.-br*br,0.));
    float lam=max(dot(bp,Lw)+bz*Lv.z,0.);
    float pin=oBar(length(bp-.55*Lw),.22,aa);
    float ring=oBar(br-1.06,max(.085,.65*aa),aa);
    float beadShadow=1.-smoothstep(.86,1.48,length(bp+.61*Lw));
    vec3 enamel=mix(PM[0],PM[1],step(.5,fract(bI*.5)));
    vec3 pearl=enamel*(.15+1.65*lam*lam)*(.72+.62*bLit);
    pearl=mix(pearl,PM[2]*(1.65+.8*hat),pin);
    col=mix(col,paper,oRbw*max(.86*beadShadow,oBar(br,1.26,aa)));
    col=mix(col,pearl,oRbw*oBar(br,.83,aa));
    col+=PM[2]*ring*oRbw*(.35+.5*hat+.46*max(-dot(bp,Lw),0.));
    beadCover=oRbw*oBar(br,1.26,aa);
#endif
#if HD>=1
    float bN2=bN*2.,bI2=floor(bAn*bN2+.5),bA2=bI2/bN2*TAU,bR2=oRR+.052*oMs;
    float bD2=length(oRlr-bR2*vec2(cos(bA2),sin(bA2)));
    col+=oRbw*oBar(bD2,bRr*.3,pxR)*kH*(.4+.8*hat*step(.5,h11(bI2+oRid*13.+floor(uTime*4.)))+.5*bCh);
#endif
  }
  col+=bzL*mix(kB,kH,.5)*(1.1+1.9*hat+.8*rg+.6*snSwp+.3*hi+2.2*oRwv)+bzO*kH*(.5+.9*hat+.4*hi);
  // luminous optical lens glass sheen inside asymmetric portals
  if(wb>0.){
    float wSafe=max(wb,1e-4);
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
#if HD>=1
    // close up, a portal bezel gains extra refractive moulding hairlines and luminous jewel beads
    float fl3=oBar(ae-wb*.36,hw*.45,px0)*smoothstep(8.,14.,wb/px0);
    vec2 wq2=fract(q*7.)-.5;
    float bd=smoothstep(.2,.12,length(wq2))*oBar(ae-wb*.82,wb*.1,px0)*smoothstep(10.,16.,wb/px0);
    col+=frm*(kB*fl3*.78+kH*bd*(.60+1.20*hat+.50*hi+.42*spk));
#endif
  }
  // smooth fronts cut old from new with a glowing laser prism seam and soft luminous aura
  if(uP1.z>=0. && smf>0.){
    float gs=s1.z*1.05+s1.w*.5+s2.z*length(vec2(.6/(TAU*max(sl,.02)),.55));
    float eR=abs(dsf-fp)*uRes.y/max(gs,1e-3),rim=smf*step(0.,uP1.z)*step(uP1.z,.97);
    col=mix(col,paper*.6,rim*smoothstep(5.5,2.4,eR));
    col+=rim*mix(kH,kB,.25)*1.62*smoothstep(1.8,.45,eR);
  }
  // (9 Dec 2026, Claude) paper grain in the inks close up (fixed to the wall, faded out before it could shimmer), the
  // black keylines between flat ink fields and round every band and cell of the great design, and from far out the
  // ground of the design falls back so its figure reads as one composition
  if(.00385/px0>2.2){
    float gr=vnoise(q*260.);
    col*=1.-.16*smoothstep(2.2,4.,.00385/px0)*gr*(1.-dark);
  }
#ifndef PHONE
  klI*=1.-beadCover;
#endif
  col=mix(col,paper,max(klI*(1.-dark)*.85,klM*.92));
  col*=1.-.36*zf*(1.-polM);   // (10 Dec: the ground keeps about two thirds, not a quarter: no big black bands far out)
  // chroma-preserving soft HDR ceiling: keeps blazing neon hue saturation intact with 0.0% pale washout on loud peaks
  float pk=max(col.r,max(col.g,col.b));
  float ex=max(pk-2.05,0.);
  col*=(pk-ex+ex/(1.+ex*.72))/max(pk,1e-4);
  fragColor=vec4(col,0.);
}`;
