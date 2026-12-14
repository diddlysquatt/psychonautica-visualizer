const R_MERC = `
// BOOMB0X: an old-school hip-hop cartoon sound system. A wall of ink-outlined little fantasy music machines (drum machines, turntables,
// DAW screens, sequencers, oscilloscopes, reel decks, VU bridges, samplers, modular racks...) among speaker cabinets, cassettes, records,
// boomboxes, VU amps, mixers, synths and chrome music notes. Every object plays one frequency band (the wall is a spectrum: bass on the
// left, air on the right, or bass at the bottom / inner rings / spokes in the other formations).
// Formations: WALL (column pairs step up / down on the beat, some pillars hold still), PARADE (rows step left /
// right), RINGS (counter-rotating rings of characters round a giant woofer face), TUNNEL (log-polar: an endless
// conformal tunnel of characters flowing out of the vanishing point). Sizes nest 2x2 / 1 / 1/2 / 1/4 cells.
// The tile backgrounds form a giant mosaic picture (stadium cards): a giant smiling face, a bullseye, a heart or a
// sunburst, which reads as one enormous composition when zoomed out.
// uP1 [beat clock, extra scroll, kick env, snare colour wave csN*4+ramp]   uP2/uP3 smoothed bands 0..7
// uP4 [comp A fam+vs, comp B fam+vs, wipe progress + 4*wipe type + 16*(trick progress*255 + 256*trick kind), sing + 2*floor(snare hop*64) + 256*floor(hat*64)]
// uP5 [build + 2*floor(kick age*240) + 1024*bass punch(0..31), breakdown + 2*floor(snare age*120) + 512*mid punch(0..31),
//      drop flash + 2*floor(groove clock*2048), event+prog + 8*mid step(0..15)]
// uM1, uM2: six palette colours (linear)
const vec3 BXK=vec3(.018,.008,.04);
#define BMSING mod(uP4.w,2.)
#define BMSN (mod(floor(uP4.w*.5),128.)/64.)
#define BMHAT (floor(uP4.w/256.)/64.)
#define BMGRV (floor(mod(uP5.z,4096.)*.5)/2048.)
#define BMSNA (floor(mod(uP5.y,512.)*.5)/120.)
// (26 Nov) the bass punch (throws the machines out of the wall), the mid punch (lights the screens) and the mid step counter (jumps them on)
#define BMBP (floor(uP5.x/1024.)/31.)
#define BMMP (floor(uP5.y/512.)/31.)
#define BMMS floor(mod(uP5.w,128.)/8.)
// (10 Dec) how quiet it is (1 = silence, smoothed in entry.js): quiet passages lift the studio light
#define BMQT (floor(uP5.w/128.)/31.)
// (27 Nov) the last channel of each palette matrix carries a packed value in its integer part (see entry.js): mod 4 gives the colour back
#define BMTH (floor(uM2[2].z*.25)/1023.*1.7-.4)
#define BMMSE (floor(uM1[2].z*.25)/32.)
vec3 bxC(float i){float k=floor(i+.5);k-=6.*floor(k/6.);
  return mat3(uM1[0],uM1[1],vec3(uM1[2].xy,mod(uM1[2].z,4.)))*clamp(1.-abs(k-vec3(0.,1.,2.)),0.,1.)+mat3(uM2[0],uM2[1],vec3(uM2[2].xy,mod(uM2[2].z,4.)))*clamp(1.-abs(k-vec3(3.,4.,5.)),0.,1.);}
float bxA(float d,float e){return clamp(.5-.5*d/max(e,1e-5),0.,1.);}
vec4 bxH(vec2 p,float L){vec4 q=fract(vec4(p.xyxy+L*vec4(.13,.71,.37,.53))*vec4(.1031,.1030,.0973,.1099));
  q+=dot(q,q.wzxy+33.33);return fract((q.xxyz+q.yzzw)*q.zywx);}
#ifdef PHONE
// Keep all sixteen moving cabinets and their live faces. Compiling the
// separate fourteen-part close-up models can stall the first draw for seconds.
#define BX_LITE 1
// Tiny fillets on lettering and controls. Keep the large rounded frames circular.
float bxBox(vec2 p,vec2 b,float r){
  vec2 q=abs(p)-b;
  if(r<=.010)return max(max(q.x,q.y),.70710678*(q.x+q.y)+.41421356*r);
  q+=r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;
}
#else
float bxBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
#endif
float bxSeg(vec2 p,vec2 a,vec2 b){vec2 pa=p-a,ba=b-a;return length(pa-ba*clamp(dot(pa,ba)/max(dot(ba,ba),1e-6),0.,1.));}
// (v25) chrome / brushed metal tinted by a palette colour: v > 0 is the sky side of the reflection (light rising toward the top), v < 0 the dark
// ground just under a sharp horizon
// (v27) branch-free: every inlined copy of a ?: is an if / else block for the Windows compiler
vec3 bxMetal(float v,vec3 t){float a=mix(.09+.4*(1.-smoothstep(-.9,-.08,v)),.6+.72*smoothstep(0.,.8,v),step(1e-7,v));return a*mix(vec3(.84,.86,.94),t*.85,.38);}
float bxBand(float b){return dot(uP2,step(abs(vec4(b)-vec4(0.,1.,2.,3.)),vec4(.5)))+dot(uP3,step(abs(vec4(b)-vec4(4.,5.,6.,7.)),vec4(.5)));}
// (Dec 5) the two air bands' onsets (the hats) are a few tens of ms long: they hold at full strength through the start of the decay
float bxOn(float b){return dot(uO1,step(abs(vec4(b)-vec4(0.,1.,2.,3.)),vec4(.5)))+dot(min(uO2*vec4(1.,1.,4.,4.),max(uO2,1.)),step(abs(vec4(b)-vec4(4.,5.,6.,7.)),vec4(.5)));}
// ink outline (outside the fill, width lw) then the fill
vec3 bxL(vec3 c,float d,vec3 f,float lw,float pf,float ik){c=mix(c,BXK,bxA(d-lw,pf)*ik);return mix(c,f,bxA(d,pf));}
// stepped beat motion: one step per beat, eased with continuous velocity; the Motion smoothness dial blends toward a
// constant glide
float bxEase(float t,float sm){float f=fract(t),x=clamp(f/.72,0.,1.),e=x*x*x*(x*(x*6.-15.)+10.);return mix(floor(t)+e,t,sm);}
// (v25) mouth in face units (origin at the mouth): a closed crooked smirk, or (singing) a wide squared mouth with a bar of teeth along the top
// (a gold grill on some), opening with the vocal
vec3 bxMouth(vec3 col,vec2 m,float pf,float mo,float lw,float lod,float sd){
  float om=smoothstep(.08,.24,mo),rx=.13+.05*mo,ry=.025+.2*mo,sk=1.-2.*step(.5,fract(sd*3.3));
  vec2 mc=m-vec2(0.,-ry*.55);float dm=bxBox(mc,vec2(rx,ry*.55+.012),min(.06,ry*.5+.012));
  vec3 tc=mix(vec3(1.85,1.25,.32),vec3(1.55,1.5,1.4),step(.4,fract(sd*1.9)));
  float tth=step(ry*.55+.012-.045,mc.y)*(1.-bxA(abs(fract(mc.x*20.+.5)-.5)/20.-.006,pf)*.8);
  col=mix(col,mix(mix(vec3(.16,.012,.035),vec3(1.2,.25,.34),bxA(length(mc+vec2(0.,ry*.5))-ry*.45,pf)*.7),tc,tth),bxA(dm,pf)*om*lod);
  float x=clamp(m.x,-.19,.19),yc=-.02+.65*x*x+.07*sk*x,ds=length(vec2(m.x-x,(m.y-yc)/sqrt(1.+pow(1.3*x+.07*sk,2.))))-lw*.55;
  ds=min(ds,bxSeg(m,vec2(.19*sk,.017),vec2(.225*sk,.055))-lw*.45);
  return mix(col,BXK,bxA(mix(ds,abs(dm)-lw*.5,om),pf)*lod);
}
// (v25) faces with attitude, not kawaii (in face units, radius ~1): either shades (two tilted dark lenses on a bridge, a dark glass that mirrors
// the face colour, a sharp glint that flashes on the hats) or heavy-lidded almond eyes with a slanted lid and a pupil looking aside (the lid
// drops to blink; in a chorus they close into content arcs). No cheeks, no glossy toy eyes.
vec3 bxFace(vec3 col,vec2 f,float pf,float mo,float bl,float md,float lod,float sd,float ey){
  lod*=1.-smoothstep(.05,.11,pf);
  if(lod<=0.)return col;
  float lw=max(.06,1.1*pf);
  if(ey>.5){
    // 60% two tilted lenses on a bridge, 40% one wraparound visor; both nod with the kick and glint on the hats
    float vz=step(.6,fract(sd*2.37));
    vec2 g=f-vec2(0.,.1+.035*uP1.z),e=rot(-.16*(1.-vz))*vec2(abs(g.x)-.37*(1.-vz),g.y);
    float dl=bxBox(e+vec2(0.,mix(.02*e.x,.25*e.x*e.x,vz)),vec2(mix(.24,.6,vz),mix(.13,.115,vz)),.1),db=bxSeg(g,vec2(-.15,.06),vec2(.15,.06))-.03;
    col=mix(col,BXK,bxA(min(dl-lw*.9,db),pf)*lod);
    vec3 gl=mix(vec3(.018,.014,.04),col*.5+vec3(.05,.03,.09),smoothstep(-.1,.12,e.y+.35*e.x)*.6);
    gl=mix(gl,vec3(1.75,1.7,1.6),bxA(abs(e.x+e.y*.8+.05)-.022-.012*BMHAT,pf)*step(dl,0.)*(.55+.45*BMHAT));
    col=mix(col,gl,bxA(dl,pf)*lod);
  }
  return bxMouth(col,f-vec2(0.,-.36),pf,mo,lw,lod,sd);
}
// (v25) the chip grounds are sound-system panels, not candy prints: slotted grille, perforated hex mesh, turned ring grooves, woven grille cloth,
// square perforation. Dark holes / slots in the chip's metal, faded to their mean below the pixel footprint (so far out they read as a deep tone)
vec3 bxTile(vec2 q,float pf,float k,vec3 a,vec3 b,vec3 gw){
  float d,fq,cv;
  if(k<1.){fq=7.;d=max((abs(fract(q.y*fq)-.5)-.16)/fq,abs(q.x)-.38);cv=.25;}
  else if(k<2.){fq=9.;vec2 g=vec2(1.,1.732),u=mod(q*fq,g)-.5*g,v=mod(q*fq+.5*g,g)-.5*g;d=(sqrt(min(dot(u,u),dot(v,v)))-.3)/fq;cv=.33;}
  else if(k<3.){fq=7.;d=(abs(fract(length(q)*fq)-.5)-.13)/fq;cv=.26;}
  else if(k<4.){fq=8.;d=(min(abs(fract((q.x+q.y)*fq)-.5),abs(fract((q.x-q.y)*fq)-.5))-.11)/fq;cv=.42;}
  else{fq=8.;vec2 g=fract(q*fq)-.5;d=(max(abs(g.x),abs(g.y))-.27)/fq;cv=.29;}
  vec3 m=mix(a,b,.2),hc=m*.16+BXK*.6+gw;
  return mix(mix(m,hc,cv),mix(m,hc,bxA(d,pf)),1.-smoothstep(.15,.4,pf*fq));
}
// (10 Dec) THE FILLER PANELS: far out the chips with no machine (the alleys and the sky above the towers, the dark blocks of the parade
// and the rings) are lit panels of the hi-fi wall instead of black holes: k 0 speaker cloth with a lit maker's strip, 1 a perforated grille
// backlit by its band, 2 a meter bridge (two LED ladders that read their band, green to amber to red), 3 a patch bay (two rows of jacks,
// two cables). q: chip-local (face half size hb), pe: a pixel in those units, lc: the chip's lamp colour, lv / on: its band's level / onset
vec3 bxPanel(vec2 q,vec2 hb,float pe,float k,vec3 lc,float lv,float on,float sd){
  vec2 f=hb-.06;float fd=bxBox(q,f,.03);
  vec3 c=vec3(.02,.021,.027)+lc*.02;
  vec3 pl=vec3(.05,.052,.06)+lc*.035;
  if(k<.5){
    // speaker cloth: a fine weave (faded to its mean when it gets small), lit from below, a maker's strip along the foot
    vec2 w=q*38.;float wv=.5+.5*cos(w.x*3.14159)*cos(w.y*3.14159),wf=1.-smoothstep(.15,.4,pe*38.);
    pl=(lc*.13+vec3(.035,.035,.045))*(1.15-.5*(q.y/hb.y*.5+.5))*mix(1.,.75+.5*wv,wf);
    pl=mix(pl,lc*(.5+.9*lv)+.04,bxA(bxBox(q-vec2(-f.x*.45,-f.y+.06),vec2(f.x*.4,.022),.01),pe));
  }else if(k<1.5){
    // perforated grille, backlit in the lamp colour by the band
    float fq=9.;vec2 g=vec2(1.,1.732),a=mod(q*fq,g)-.5*g,b=mod(q*fq+.5*g,g)-.5*g;float hd=(sqrt(min(dot(a,a),dot(b,b)))-.3)/fq;
    vec3 hole=lc*(.1+.55*lv+.3*on);pl=vec3(.085,.09,.1);
    pl=mix(mix(pl,hole,.33),mix(pl,hole,bxA(hd,pe)),1.-smoothstep(.15,.4,pe*fq));
  }else if(k<2.5){
    // meter bridge: two LED ladders reading the band, the top segments amber then red; a lit window between them
    pl=vec3(.03,.032,.04);
    for(int i=0;i<2;i++){float y=mix(.32,-.32,float(i))*f.y,x=(q.x+f.x*.9)/(f.x*1.8);float sg=floor(clamp(x,0.,.999)*10.),lt=step(sg+.5,(lv+.12*float(i)*on)*10.);
      vec3 lcol=mix(mix(vec3(.25,1.6,.5),vec3(1.8,1.2,.15),step(6.5,sg)),vec3(1.9,.25,.15),step(8.5,sg));
      float seg=bxA(bxBox(vec2((fract(x*10.)-.5)*f.x*.18,q.y-y),vec2(f.x*.06,f.y*.17),.008),pe)*step(abs(x-.5),.5);
      pl=mix(pl,mix(lcol*.07+vec3(.01),lcol,lt),seg);}
    pl=mix(pl,lc*(.25+.6*lv),bxA(bxBox(q,vec2(f.x*.5,f.y*.07),.005),pe));
  }else{
    // patch bay: two rows of jacks on a brushed plate, two cables looping between them
    pl=vec3(.07,.073,.082)*(.85+.3*smoothstep(-f.y,f.y,q.y));
    float jx=(q.x+f.x*.84)/(f.x*1.68)*6.,ji=clamp(floor(jx),0.,5.);vec2 jq=vec2((jx-ji-.5)*f.x*.28,abs(q.y)-f.y*.42);
    float jd=bxBox(jq,vec2(.024),.008);
    pl=mix(pl,vec3(.16,.165,.18),bxA(jd,pe));pl=mix(pl,vec3(.008),bxA(jd+.011,pe));
    pl=mix(pl,lc*(.4+.8*on),bxA(length(jq-vec2(0.,.034))-.007,pe)*step(abs(q.x),f.x*.86)*step(.5,fract(ji*.37+sd+floor(lv*3.)*.31)));
    float cx=(sd-.5)*f.x,cb=abs(length((q-vec2(cx,0.))/vec2(f.x*.5,f.y*.42))-1.)*f.y*.42;
    pl=mix(pl,vec3(.01),bxA(cb-.017,pe)*step(q.y,0.));pl=mix(pl,mix(lc,lc.zxy,step(.5,sd))*(.55+.4*lv),bxA(cb-.01,pe)*step(q.y,0.));
  }
  c=mix(c,pl,bxA(fd,pe));
  return mix(c,vec3(.12,.125,.14)+lc*.05,bxA(abs(fd)-.006,pe)*.7);
}
// v19 detail range (HD>=1 only). All of it costs the phone tiers nothing. Every term fades out before its period reaches a pixel.
#define BM0 min(int(uTime),0)
#if HD>=5
#define BMSS 4.
#elif HD==4
#define BMSS 3.
#elif HD==3
#define BMSS 2.
#elif HD==2
#define BMSS 1.5
#else
#define BMSS 1.
#endif
float bxFade(float pf,float per){return 1.-smoothstep(.22,.5,pf/max(per,1e-5));}
float bxDots(vec2 q,float fq,float r,float pf){vec2 g=vec2(1.,1.732),a=mod(q*fq,g)-.5*g,b=mod(q*fq+.5*g,g)-.5*g;
  return bxA((sqrt(min(dot(a,a),dot(b,b)))-r)/fq,pf)*bxFade(pf,1./fq);}
float bxPrint(vec2 q,float rows,float pf,float sd){float w=bxFade(pf,1./rows);if(w<=0.)return 0.;float y=q.y*rows,r=floor(y),sx=q.x*rows*.9+sd*9.+r*3.3,
  sg=step(.32,fract(sx*.7+.3*fract(r*.37)))*step(.18,fract(sx*2.3+r));return w*sg*bxA((abs(fract(y)-.5)-.17)/rows,pf);}
// (v27) THE MACHINES: fourteen kinds of little fantasy music machine on one metal chassis. The six display decks (sequencer / meter
// bridge, oscilloscope, reel display, patch bay, knob bank: types 0-5) plus a twin VU meter bridge, a drum machine, a reel-to-reel, a
// speaker stack, a turntable, a DAW screen, a modular rack and a sampler with a jog wheel (6-13). Every machine carries a strip of LEDs
// that fires on the hats; many wear a sticker (star, bolt, crown, record badge) and some a spray tag in fat bubble letters.
// Knobs are one shared "job": each machine only says where its knob row / grid sits, the knob itself is drawn once.
// (28 Nov) THE CHIP'S DECOR: every machine is a 3D model now, so its LED strip (eight LEDs that fire on the hats), its enamel badge and its
// spray tag (Native up) sit on the chip it stands on: the strip along the chip's top lip, the badge in a top corner, the tag along the foot
vec3 bxDecor(vec3 col,vec2 q,float model,float px,vec3 lit,vec3 alt,float phase,float sR){
  float metal=fract(model*.618+.12);vec3 black=vec3(.013,.018,.028);
  // the hat strip: eight LEDs along the top edge; a pattern that changes every sixteenth fires on the hats, the rest on the top bands
  {float li=clamp(floor((q.x+.24)/.06),0.,7.);vec2 lq=vec2(q.x+.24-(li+.5)*.06,q.y-.428);
   float pat=step(.42,fract(li*.37+floor(phase*4.)*.61+metal*3.));
   float hon=clamp(BMHAT*1.4*pat+.8*clamp(bxOn(6.+mod(li,2.)),0.,1.)*(1.-pat),0.,1.);
   hon=max(hon,.85*step(li+.5,8.*clamp(.45*bxBand(5.)+.75*max(bxBand(6.),bxBand(7.)),0.,1.)));   // (10 Dec) and the strip is the highs' level meter
   vec3 lc2=mix(mix(vec3(.3,1.9,.6),vec3(2.1,1.4,.15),step(4.5,li)),vec3(2.2,.3,.2),step(6.5,li));
   float lr=length(lq);
   col=mix(col,black,bxA(lr-.0175,px));
   col=mix(col,mix(lc2*.08+black,lc2,hon),bxA(lr-.0125,px));
   col=mix(col,vec3(1.8),bxA(length(lq-vec2(-.003,.004))-.0035,px)*(.25+.75*hon));}
  // a badge over a top corner: a star, a lightning bolt, a crown or a record badge. (26 Nov) A small enamel badge with a polished metal rim
  // and a crisp glint, set square on the case (it was a big tilted paper sticker: the toy look)
  if(fract(model*.377+metal*1.7)<.7){
    vec2 sp=rot(.12*(fract(model*1.37)-.5))*(q-vec2(mix(-.37,.37,sR),.37))/.8;
    float st=floor(fract(model*.53+.1)*4.),sl=length(sp),tri=abs(fract(atan(sp.x,sp.y)/TAU*5.)-.5)*2.;
    float dBo=min(min(bxSeg(sp,vec2(.022,.06),vec2(-.022,-.002)),bxSeg(sp,vec2(-.022,-.002),vec2(.022,.004))),bxSeg(sp,vec2(.022,.004),vec2(-.018,-.062)))-.014;
    float dCr=max(bxBox(sp-vec2(0.,-.008),vec2(.062,.042),.004),(sp.y-.004-.05*(1.-abs(fract(sp.x/.06+.5)-.5)*2.))*.7);
    float dS=dot(vec4((sl-mix(.028,.066,tri*tri))*.7,dBo,dCr,abs(sl-.045)-.017),step(abs(vec4(st)-vec4(0.,1.,2.,3.)),vec4(.5)))*.8,spx=px;
    vec3 sc4=mix(mix(lit,alt,step(.5,fract(model*.29))),vec3(2.,1.45,.3),step(.6,fract(model*.83)));
    sc4=sc4*sc4/max(max(sc4.r,max(sc4.g,sc4.b)),.2);
    col=mix(col,black*.5,bxA(dS-.008,spx));
    col=mix(col,bxMetal(sp.y*14.-sp.x*6.+.2,sc4)*1.1,bxA(dS-.0055,spx));
    col=mix(col,sc4*(.75+.45*smoothstep(-.05,.05,sp.y)),bxA(dS,spx));
    col=mix(col,vec3(1.7,1.65,1.6),bxA(abs(sp.x+sp.y*.5+.01)-.0035,spx)*step(dS,-.002)*.55);
  }
#if HD>=1
  // a spray tag along the foot: three fat bubble letters leaning forward, white outline, ink line, a drop shadow, a drip
  if(fract(model*.61+metal)<.55){
    vec2 gq=q-vec2(mix(-.17,.08,fract(model*.47)),-.415);gq.x+=.35*gq.y;
    float li=clamp(floor(gq.x/.07+1.5),0.,2.);vec4 lh=bxH(vec2(li,model),41.);
    vec2 lq=vec2(gq.x-(li-1.)*.07,gq.y+.004*sin(li*2.1+model));vec2 lb=vec2(.026,.022+.004*lh.x);
    float dL=bxBox(lq,lb,.013);
    float hole=mix(bxBox(lq-vec2(0.,.002),vec2(.0045,.009),.004),bxBox(lq-vec2(.018,(lh.z-.5)*.016),vec2(.016,.005),.003),step(.5,lh.y));
    dL=mix(dL,max(dL,-hole),step(.2,lh.w));
    dL=min(dL,mix(1.,bxBox(lq-vec2(.006,-.024-.008*lh.z),vec2(.0035,.006+.008*lh.z),.0035),step(abs(li-1.),.5)));
    vec3 gc=mix(lit,alt,step(.5,fract(model*.19)))*1.5+.06;
    col=mix(col,black*.4,bxA(bxBox(lq-vec2(.007,-.007),lb,.013),px)*.8);
    col=mix(col,vec3(1.5,1.45,1.4),bxA(dL-.009,px));
    col=mix(col,black,bxA(dL-.0045,px));
    col=mix(col,mix(gc,gc*.5,smoothstep(.015,-.025,lq.y)),bxA(dL,px));
    col=mix(col,vec3(1.7),bxA(abs(lq.y-.01)-.003,px)*step(dL,-.005)*step(lq.x,0.)*.7);
  }
#endif
  return col;
}
// The ring formation's centre: a giant coaxial monitor. This draws its round surround, trim ring, bolts and level strips; the 3D
// monitor stands in it (bxHifi kind 15) and the crown sits on its crest.
// (28 Nov) the gold crown badge (a jewelled band; the jewels flash on the kick and the snare) on the crest of the giant monitor
vec3 bxCrown(vec3 col,vec2 cq,float cpx,float hit,float kk){
  vec3 black=vec3(.009,.013,.022);
  {
   float dCr=max(bxBox(cq-vec2(0.,-.008),vec2(.062,.042),.004),(cq.y-.004-.05*(1.-abs(fract(cq.x/.06+.5)-.5)*2.))*.7);
   col=mix(col,black,bxA(dCr-.01,cpx));
   col=mix(col,vec3(2.,1.45,.3)*(.6+.45*smoothstep(-.05,.05,cq.y)),bxA(dCr,cpx));
   vec2 tq2=vec2(cq.x-clamp(floor(cq.x/.06+.5),-1.,1.)*.06,cq.y-.058);
   col=mix(col,black,bxA(length(tq2)-.016,cpx));col=mix(col,vec3(2.,1.45,.3)*(.8+.4*smoothstep(-.01,.01,tq2.y)),bxA(length(tq2)-.0085,cpx));
   col=mix(col,vec3(1.15,.7,.1),bxA(abs(cq.y+.034)-.0075,cpx)*step(dCr,-.002));
   float jx=cq.x-clamp(floor(cq.x/.03+.5),-1.,1.)*.03;
   col=mix(col,mix(vec3(.4,.04,.06),vec3(2.3,.3,.25),max(hit,kk)),bxA(length(vec2(jx,cq.y+.034))-.0055,cpx));
   col=mix(col,vec3(1.9),bxA(abs(cq.y-.022+.3*cq.x)-.003,cpx)*step(dCr,-.004)*.6);}
  return col;
}
vec3 bxMonitor(vec2 p,float px,float seed,vec3 lacquer,vec3 accent,vec3 lamp){
  float r=length(p),a=atan(p.y,p.x),bass=clamp(.62*bxBand(0.)+.38*bxBand(1.),0.,1.3);
  float hit=clamp(BMSN+.3*bxOn(3.),0.,1.);
  float detail=clamp(log2(max(uDetail,.5))+.8,0.,4.);
  vec3 black=vec3(.009,.013,.022),metal=mix(vec3(.29,.34,.39),lacquer,.19);
  float side=.5+.5*cos(a-2.25), lip=bxA(abs(r-.932)-.020,px);
  vec3 col=mix(black*.6,metal*(.32+.56*side),bxA(r-.975,px));
  col=mix(col,black+lacquer*.043,bxA(r-.886,px));
  col+=mix(metal,accent,.36)*lip*(.30+.48*side);
  float surround=.750+.024*bass+.03*BMBP, freq=8.+mod(floor(seed),3.)*4.;
  float roll=(r-surround)/.112;
  float bead=bxA(abs(r-surround)-.107,px);
  col=mix(col,black*(1.+side)+metal*(.13+.22*sqrt(max(0.,1.-roll*roll)))*(.47+.53*side),bead);
  float radial=clamp(r/max(surround-.09,.1),0.,1.), cp=.24+.025*bass;
  vec3 fabric=mix(black*2.3,lacquer*.31+.023,.30+.56*radial*radial);
  float ribs=cos(a*freq+.24*sin(radial*4.))*(.12+.15*bass)*radial*radial;
  fabric*=.70+.52*side+.20*bass*(1.-radial)+ribs;
  if(detail>.05&&px<.024){
    float corr=sin(r*(60.+floor(detail)*19.)-.86*bass)*smoothstep(.34,.53,r);
    fabric*=1.+.13*corr*(1.-smoothstep(.006,.022,px));
  }
  col=mix(col,fabric,bxA(r-surround+.101,px));
  // (v27) the cone works: crisp radial pleats, and a bright ring that rides out across it on every kick
  float kk=uP1.z,cr=surround-.101;
  col=mix(col,black,bxA(abs(fract(a/TAU*freq*2.)-.5)*TAU/(freq*2.)*r-.0025,px)*step(cp,r)*step(r,cr)*bxFade(px,r*TAU/(freq*2.))*.55);
  float rk=abs(r-mix(cr,cp+.02,kk));
  col=mix(col,accent*1.5+.04,bxA(rk-.009,px)*smoothstep(.05,.4,kk)*step(cp,r)*step(r,cr));
  col+=accent*.35*exp(-rk*rk*900.)*kk*step(cp,r)*step(r,cr);
  // (26 Nov) the bass punch throws a ring the other way, out from the cap to the surround
  col=mix(col,lamp*1.3+.03,bxA(abs(r-mix(cr,cp+.03,1.-BMBP))-.006,px)*smoothstep(.1,.5,BMBP)*step(cp,r)*step(r,cr));
  // (v27) the dust cap is a chrome phase plug that mirrors the room (a horizon of light across it) with fine spun rings, and a gold crown
  // badge in the middle (a jewelled band; the jewels flash on the kick and the snare) that pops on the kick: no plain disc
#if HD>=1
  // (v27) eight chrome bolts round the trim ring
  {vec2 bq=vec2((fract(a/TAU*8.+.0625)-.5)*TAU/8.*r,r-.932);float bl2=length(bq);
   col=mix(col,black,bxA(bl2-.022,px));col=mix(col,bxMetal(bq.y/.02+.3,lacquer)*.9,bxA(bl2-.016,px));
   col=mix(col,black,bxA(max(abs(bq.x+bq.y)-.003,bl2-.012),px)*.8);}
#endif
  // Stereo level strips are inset in the two shoulders, each keyed to its own frequency range.
  float row=floor((a+PI)/TAU*48.),sector=mod(row+4.,24.);
  float tick=bxA(abs(r-.833)-.012,px)*bxA(abs(fract((a+PI)/TAU*48.)-.5)-.32,px*8.);
  float range=clamp(bxBand(a<0.?2.:5.),0.,1.),onLed=step(sector,4.+10.*range)*step(sector,13.);
  col+=tick*mix(accent,lamp,smoothstep(7.,12.,sector))*(.09+onLed*(.57+.40*hit));
  return col;
}
#if HD>=1
// (v25) the printed collage's little gear (Native and up): silhouettes only, one body and two features per kind, tone on tone
vec3 bxMini(vec3 col,vec2 q,float ty,float pf,vec3 c1,vec3 c2,vec3 c3,float e){
  float lw=max(.03,1.1*pf),db,d1,d2;
  if(ty>4.5&&ty<5.5){db=min(length((q-vec2(-.09,-.17))/vec2(.17,.125))-1.,(bxBox(q-vec2(.06,.06),vec2(.024,.22),.02))/.125)*.125;d1=bxSeg(q,vec2(.06,.28),vec2(.19,.13))-.032;d2=1.;}
  else{
    vec2 bb=mix(vec2(.36,.42),vec2(.42,.28),step(.5,ty));bb=mix(bb,vec2(.42,.42),step(1.5,ty));bb=mix(bb,vec2(.45,.26),step(2.5,ty));bb=mix(bb,vec2(.42,.38),step(3.5,ty));
    db=bxBox(q,bb,.05);
    if(ty<.5){d1=length(q+vec2(0.,.075))-.25*(1.+.2*e);d2=min(length(q+vec2(0.,.075))-.11,length(q-vec2(0.,.29))-.06);}
    else if(ty<1.5){d1=bxBox(q-vec2(0.,.035),vec2(.355,.18),.03);d2=length(vec2(abs(q.x)-.13,q.y))-.06;}
    else if(ty<2.5){d1=length(q)-.4;d2=length(q)-.15;}
    else if(ty<3.5){d1=length(vec2(abs(q.x)-.25,q.y+.1))-.13*(1.+.2*e);d2=bxBox(q-vec2(0.,.11),vec2(.27,.058),.02);}
    else if(ty<4.5){d1=bxBox(q-vec2(0.,.15),vec2(.31,.16),.05);d2=length(vec2(abs(q.x)-.2,q.y+.25))-.075;}
    else if(ty<6.5){float fx=q.x+.375-(clamp(floor((q.x+.375)/.15),0.,4.)+.5)*.15;d1=bxBox(vec2(fx,q.y-.08),vec2(.009,.17),.007);d2=bxBox(vec2(fx,q.y-.08+.15-.3*e),vec2(.047,.028),.01);}
    else if(ty<7.5){vec2 g=q+.34-(clamp(floor((q+.34)/.17),0.,3.)+.5)*.17;d1=bxBox(g,vec2(.067),.018);d2=1.;}
    else{d1=bxBox(vec2(q.x+.4-(clamp(floor((q.x+.4)/.1),0.,7.)+.5)*.1,q.y+.125),vec2(.044,.105),.012);d2=length(vec2(abs(q.x)-.3,q.y-.14))-.05;}
  }
  col=bxL(col,db,c1,lw,pf,.75);
  col=bxL(col,d1,c2,lw*.6,pf,.75);
  return bxL(col,d2,c3,lw*.6,pf,.75);
}
#endif
// the giant mosaic picture behind the wall (stadium cards): palette index for a cell centre w, mode m
// palettes are sorted by luminance in JS (0 darkest .. 5 lightest). fx = 1 where the picture keeps fixed colours,
// ink = 1 where the cell must be pure ink (outlines, pupils, mouth), so the picture reads as a drawing at any zoom
float bxMacro(vec2 w,float m,float tb,float au,out float dk,out float fx,out float ink){
  // (v13/v14) zoomed out the giant pictures play too: the face sings and blinks, the bullseye's rings are pushed out by
  // the bass, the heart beats on the kick, the sunburst swings on the snare (au = the zoom-out weight: at zoom 1 nothing
  // moves)
  float bb=.5*(uP2.x+uP2.y)*au;
  dk=0.;fx=0.;ink=0.;float r=length(w),k;
  if(m<1.){
    // At a distance the wall becomes one patch station, with two displays and eight meter banks.
    k=1.+mod(floor(r*1.6-tb*.125-1.5*bb),4.);
    float box=bxBox(w,vec2(2.42,1.87),.18);
    if(box<0.){
      fx=1.;k=5.;dk=.58;
      vec2 panel=vec2(abs(w.x)-1.16,w.y-.39);
      float bezel=bxBox(panel,vec2(.83,.72),.08);
      if(bezel<0.){
        float bin=clamp(floor((panel.x+.78)*5.1),0.,7.);
        float level=clamp(bxBand(bin),0.,1.);
        k=panel.y<-.59+1.16*level?1.+mod(bin,4.):2.;
        dk=panel.y<-.59+1.16*level?.05:.55;
        if(fract((panel.x+.78)*5.1)>.79)ink=1.;
      }
      if(w.y<-.61&&w.y>-1.43&&abs(w.x)<1.98){
        float pad=floor((w.x+1.98)*2.02), lit=step(abs(pad-floor(fract(tb*.25)*8.)),.5);
        k=1.+mod(pad,4.);dk=1.-.78*lit;ink=step(.78,fract((w.x+1.98)*2.02));
      }
      if(box>-.095)ink=1.;
    }
  }else if(m<2.){
    k=floor(r*2.-tb*.25-2.*bb);
  }else if(m<3.){
    vec2 p=w/(2.6*(1.+.18*uP1.z*au))+vec2(0.,.45);p.x=abs(p.x);vec2 qh=p-.5*max(p.x+p.y,0.);
    float dh=mix(sqrt(min(dot(p-vec2(0.,1.),p-vec2(0.,1.)),dot(qh,qh)))*sign(p.x-p.y),length(p-vec2(.25,.75))-.35355,step(1.,p.y+p.x));
    fx=step(dh,0.);
    k=dh<0.?(dh<-.09?4.:0.):1.+mod(floor((w.x+w.y)*1.2-tb*.125),2.);
  }else{
    k=floor(atan(w.y,w.x)/TAU*14.+r*.35-tb*.0625+.6*BMSN*au);
    if(r<.9){k=5.;fx=1.;}
  }
  return k;
}
// ---- (27 Nov) THE HI-FI: the machines as real 3D models. Every model is a handful of simple solids (boxes, drums, cones, domes, rods)
// that one analytic ray per pixel hits (no march), shaded under one studio light in the scene's own palette. They share ONE set of
// helpers (ray casts, view, studio, metal, case finishes, knobs, screws, cones, meters, glass, grilles) and ONE call site (bxHifi):
// a tile's kind picks its parts (a flat ladder on j = kind*16 + part) and its materials (a flat ladder on a global material id,
// m = kind*20 + local; local 1 case, 2 faceplate, 3 feet in every model). Shared "jobs" (knob, cone, meter, grille, glass) are filled
// in by the materials and drawn once. Kinds: 0 loudspeaker, 1 turntable, 2 valve amplifier, 3 reel-to-reel, 4 boombox.
// A model takes a pose (yaw, pitch, roll, pop toward the viewer with a contact shadow), a look (case, trim and light colours and a
// finish: 0 lacquer, 1 brushed metal, 2 smoked acrylic, 3 ink: the scene's flat colour steps and ink outline on the 3D form) and live
// parts the music drives (two vec4s, read per kind). Out: premultiplied colour and coverage.
struct BxPart{vec3 c,b;mat3 ax;int k,m;float tp;};
struct BxHit{float t,a,e;vec3 p,n;int m;};
mat2 bxR2(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
#ifdef PHONE
// Fit a linear AA ramp to the cubic edge. Same midpoint, within .031 coverage.
float bxE(float d,float px){return clamp(.5-1.151*d/px,0.,1.);}
#else
float bxE(float d,float px){return 1.-smoothstep(-px*.55,px*.55,d);}
#endif
float bxAg(vec2 p){return atan(p.y,p.x+1e-8);}
#if HD>=1
// Finish work fades with its projected size as well as the viewer's Detail setting.
float bxFinish(float footprint){return (1.-smoothstep(.17,.48,footprint))*clamp(uDetail*.5,0.,1.);}
#endif
#ifdef PHONE
// Keep the engraved line width and the .34 average beyond the pixel limit.
float bxLn(float x,float pt,float px){
  float f=abs(fract(x/pt+.5)-.5),w=px/pt,s=.14+min(.23,w);
  return mix(.34,clamp(.5+1.266*((.10-f)/s+.5),0.,1.),clamp(.5+4.52*(.34-w),0.,1.));
}
#else
float bxLn(float x,float pt,float px){float f=abs(fract(x/pt+.5)-.5);return mix(.34,1.-smoothstep(.10,.24+min(.23,px/pt),f),1.-smoothstep(.20,.48,px/pt));}
#endif
vec3 bxSf(vec3 v){return mix(vec3(-1.),vec3(1.),step(vec3(0.),v))*max(abs(v),vec3(1e-7));}
BxPart bxPB(vec3 c,vec3 b,int m){return BxPart(c,b,mat3(1.),0,m,1.);}
BxPart bxPD(vec3 c,float r,float h,int m){return BxPart(c,vec3(r,r,h),mat3(1.),1,m,1.);}
BxPart bxPU(vec3 c,float r,float h,int m){BxPart s=bxPD(c,r,h,m);s.ax=mat3(1.,0.,0.,0.,0.,-1.,0.,1.,0.);return s;}
BxPart bxPR(vec3 a,vec3 b,float r,int m){vec3 z=normalize(b-a),x=normalize(cross(mix(vec3(0.,0.,1.),vec3(0.,1.,0.),step(.9,abs(z.z))),z));
  return BxPart((a+b)*.5,vec3(r,r,length(b-a)*.5),mat3(x,cross(z,x),z),1,m,1.);}
// reel flange: three windows
float bxAper(vec2 p){float a=bxAg(p),sc=floor(a/2.094395+.5)*2.094395;vec2 v=bxR2(-sc)*p-vec2(.104,0.);return (.999-length(v/vec2(.042,.061)))*.042;}
// one primitive: k 0 box (bevelled normals), 1 drum / frustum (taper), 2 ellipsoid, 3 frustum open at its wide mouth. A padded slab or
// quadric gives coverage just outside the silhouette; e keeps the signed distance to the part's own silhouette (the ink line uses it)
void bxCast(vec3 ro,vec3 rd,BxPart s,float px,inout BxHit hit){
  vec3 o=(ro-s.c)*s.ax,d=rd*s.ax,b=s.b,iv=1./bxSf(d);
  float t=100.,edge=1.,pad=px*.52;
  vec3 n=vec3(0.,0.,1.),p=vec3(0.);
  if(s.k==0||s.k==4||s.k==5||s.k==7){
    vec3 v=-o*iv,k=(b+pad)*abs(iv),lo=v-k,hi=v+k;
    t=max(max(lo.x,lo.y),lo.z);
    float exitT=min(min(hi.x,hi.y),hi.z);bool slopeFace=false;
    if(s.k==4){float den=d.z+s.tp*d.y,off=o.z+b.z-s.tp*(b.y-o.y),clip=(-off-pad)/bxSf(vec3(den)).x;
      if(den>0.){slopeFace=clip>t;t=max(t,clip);}else exitT=min(exitT,clip);}
    vec2 corner=vec2(0.);float octT=-100.,rw=b.x+b.y-s.tp;
    if(s.k==5){vec2 u=vec2(o.x+o.y,o.x-o.y),v=vec2(d.x+d.y,d.x-d.y),iv2=1./bxSf(vec3(v,1.)).xy;vec2 a=(-u)*iv2,w=(rw+pad*1.4142)*abs(iv2);vec2 ent=a-w;octT=max(ent.x,ent.y);exitT=min(exitT,min(a.x+w.x,a.y+w.y));corner=ent.x>ent.y?vec2(1.,1.)*sign(-v.x):vec2(1.,-1.)*sign(-v.y);t=max(t,octT);}
    float trapT=-100.;vec3 tn=vec3(0.,0.,1.);if(s.k==7){vec2 v=vec2(d.x,-d.x)+s.tp*d.y,off=vec2(o.x,-o.x)+s.tp*(o.y+b.y)-b.x-pad;vec2 ts=-off/bxSf(vec3(v,1.)).xy;vec2 ent=mix(ts,vec2(-100.),step(vec2(0.),v)),ext=mix(vec2(100.),ts,step(vec2(0.),v));trapT=max(ent.x,ent.y);exitT=min(exitT,min(ext.x,ext.y));t=max(t,trapT);tn=normalize(vec3(ent.x>ent.y?1.:-1.,s.tp,0.));}
    if(t<=exitT){
      p=o+t*d;vec3 bev=clamp(b*.3,vec3(.001),vec3(.008)),g=max(abs(p)-b+bev,vec3(0.))/bev;
      n=normalize(sign(p)*max(g,vec3(1e-7)));vec3 dl=abs(p)-b;
      edge=max(min(dl.x,dl.y),min(max(dl.x,dl.y),dl.z));if(s.k==5){float diag=(abs(p.x)+abs(p.y)-rw)*.7071;if(t==octT){n=vec3(corner*.7071,0.);edge=max(max(dl.x,dl.y),dl.z);}else edge=max(edge,diag); }if(s.k==7){if(t==trapT){n=tn;edge=max(dl.y,dl.z);}else edge=max(edge,(abs(p.x)+s.tp*(p.y+b.y)-b.x)/sqrt(1.+s.tp*s.tp));}if(slopeFace){n=normalize(vec3(0.,-s.tp,-1.));edge=max(dl.x,dl.y);}
    }
  }else if(s.k==6){
    // Quadratic bowed centreline, with a circular jacket. Project the ray twice onto the
    // bowed depth, then intersect the local tangent cylinder. The finite end has a signed edge.
    float iz=1./bxSf(d).z,hx=max(b.x,.001),u=clamp((o.x-d.x*o.z*iz)/hx,-1.,1.);
    u=clamp((o.x+d.x*(b.z*(1.-u*u)-o.z)*iz)/hx,-1.,1.);
    float arc=1.-u*u;vec3 cp=vec3(u*hx,-s.tp*arc,b.z*arc),v=normalize(vec3(hx,2.*s.tp*u,-2.*b.z*u));
    vec3 delta=o-cp,vr=d-v*dot(d,v),qr=delta-v*dot(delta,v);float qa=max(dot(vr,vr),1e-7),qb=dot(qr,vr),disc=qb*qb-qa*(dot(qr,qr)-(b.y+pad)*(b.y+pad));
    if(disc>=0.){t=(-qb-sqrt(disc))/qa;p=o+d*t;vec3 nr=p-cp-v*dot(p-cp,v);n=normalize(nr+vec3(0.,0.,1e-8));
      edge=max(length(qr-vr*qb/qa)-b.y,abs(p.x)-hx);}

  }else if(s.k==8){
    // Rectangular strap swept along y=tp*(x*x/hx^2-1). Two quadratic side walls,
    // two end planes and a planar front/back. All four quadratic roots are tested together.
    float invX=1./max(b.x*b.x,1e-7),a=-s.tp*d.x*d.x*invX,j=d.y-2.*s.tp*o.x*d.x*invX;
    vec2 c0=o.y-s.tp*(o.x*o.x*invX-1.)+vec2(-b.y-pad,b.y+pad),disc=j*j-4.*a*c0,root=sqrt(max(disc,vec2(0.)));
    vec4 tt=vec4(-j-root,-j+root)/bxSf(vec3(2.*a)).x;
    if(abs(a)<1e-6)tt=vec4(-c0,-c0)/bxSf(vec3(j)).x;
    vec4 xx=o.x+d.x*tt,zz=o.z+d.z*tt,ok=step(vec4(0.),tt)*step(abs(xx),vec4(b.x+pad))*step(abs(zz),vec4(b.z+pad))*step(vec4(0.),disc.xyxy);
    tt=mix(vec4(100.),tt,ok);float ts=min(min(tt.x,tt.y),min(tt.z,tt.w));
    if(ts<99.){t=ts;p=o+d*t;float side=sign(p.y-s.tp*(p.x*p.x*invX-1.));n=normalize(vec3(-2.*s.tp*p.x*invX*side,side,0.));edge=max(abs(p.x)-b.x,abs(p.z)-b.z);}
    float tc=(-sign(d.z)*b.z-o.z)*iv.z;vec3 pc=o+d*tc;float ddy=abs(pc.y-s.tp*(pc.x*pc.x*invX-1.))-b.y,cap=max(abs(pc.x)-b.x,ddy);
    if(tc>0.&&tc<t&&cap<pad){t=tc;p=pc;n=vec3(0.,0.,-sign(d.z));edge=cap;}
    tc=(-sign(d.x)*b.x-o.x)*iv.x;pc=o+d*tc;cap=max(abs(pc.y)-b.y,abs(pc.z)-b.z);
    if(tc>0.&&tc<t&&cap<pad){t=tc;p=pc;n=vec3(-sign(d.x),0.,0.);edge=cap;}

  }else if(s.k==9){
    // Rectangular, open flared horn. The four independent planes meet a smaller rear throat.
    vec2 sl=(1.-s.tp)*b.xy/(2.*b.z),rw=b.xy+sl*(o.z-b.z);
    vec4 vel=vec4(d.x,-d.x,d.y,-d.y)-sl.xxyy*d.z,off=vec4(o.x,-o.x,o.y,-o.y)-rw.xxyy;
    vec4 tt=-off/(mix(vec4(-1.),vec4(1.),step(vec4(0.),vel))*max(abs(vel),vec4(1e-7)));
    vec4 zz=o.z+d.z*tt,hh=vec4(b.y,b.y,b.x,b.x)+sl.yyxx*(zz-b.z);
    vec4 transverse=abs(vec4(o.y,o.y,o.x,o.x)+vec4(d.y,d.y,d.x,d.x)*tt)-hh;
    vec4 ok=step(vec4(0.),tt)*step(abs(zz),vec4(b.z+pad))*step(transverse,vec4(pad));
    tt=mix(vec4(100.),tt,ok);float ts=min(min(tt.x,tt.y),min(tt.z,tt.w));
    if(ts<99.){t=ts;p=o+d*t;bool xside=min(tt.x,tt.y)<min(tt.z,tt.w);
      n=normalize(xside?vec3(-sign(p.x),0.,sl.x):vec3(0.,-sign(p.y),sl.y));if(dot(n,d)>0.)n=-n;
      edge=max(abs(p.z)-b.z,xside?abs(p.y)-(b.y+sl.y*(p.z-b.z)):abs(p.x)-(b.x+sl.x*(p.z-b.z)));}
    float tc=(-b.z-o.z)*iv.z;vec3 pc=o+d*tc;vec2 dr=abs(pc.xy)-b.xy*s.tp;float cap=max(dr.x,dr.y);
    if(tc>0.&&tc<t&&cap<pad){t=tc;p=pc;n=vec3(0.,0.,1.);edge=cap;}

  }else if(s.k==2){
    vec3 u=o/(b+pad),v=d/(b+pad);float a=dot(v,v),j=dot(u,v),h=j*j-a*(dot(u,u)-1.);
    if(h>=0.){t=(-j-sqrt(h))/a;p=o+d*t;n=normalize(p/(b*b));edge=pad-sqrt(max(h,0.)/a)*min(b.x,b.y);}
  }else{
    float sl=(1.-s.tp)*b.x/(2.*b.z),rad=b.x+sl*(o.z-b.z)+pad;
    float a=dot(d.xy,d.xy)-sl*sl*d.z*d.z,j=dot(o.xy,d.xy)-rad*sl*d.z,h=j*j-a*(dot(o.xy,o.xy)-rad*rad);
    float den=bxSf(vec3(a)).x,rt=sqrt(max(0.,h));
    vec2 rr=(-j+vec2(-rt,rt))/den;rr=vec2(min(rr.x,rr.y),max(rr.x,rr.y));
    if(h>=0.){
      float ts=rr.x;
      if(ts<0.||abs(o.z+d.z*ts)>b.z+pad)ts=rr.y;
      vec3 ps=o+d*ts;
      if(ts>0.&&abs(ps.z)<=b.z+pad){t=ts;p=ps;n=normalize(vec3(ps.xy,-sl*length(ps.xy)));edge=max(abs(ps.z)-b.z,pad-rt/max(length(d.xy)+abs(sl*d.z),.001));}
    }
    float sd=mix(1.,-1.,step(0.,d.z));if(s.k==3)sd=-1.;
    float tc=(sd*b.z-o.z)*iv.z;vec3 pc=o+d*tc;
    float dc=length(pc.xy)-b.x*mix(s.tp,1.,sd*.5+.5);
    if(tc>0.&&tc<t+.000001&&dc<pad){t=tc;p=pc;n=vec3(0.,0.,sd);edge=dc;}
  }
  // cut-outs: the loudspeaker's baffle holes and woofer ring, the reel flange's windows
  // (grouped by kind: a part only tests its own kind's cut-outs)
#ifdef PHONE
  // Cut-outs can only raise edge. Skip them when this hit already lost.
  if(t>0.&&t<hit.t&&edge<pad){
  int mk=s.m/20;
#else
  int mk=s.m/20;
#endif
  if(mk==0){
    if(s.m==1||s.m==2){if(n.z>.3){vec2 bf=p.xy+s.c.xy;
    float hole=max(.193-length(bf-vec2(0.,-.093)),.089-length(bf-vec2(-.071,.228)));edge=max(edge,max(hole,.048-length(bf-vec2(-.116,-.393))));}}
    if(s.m==7)edge=max(edge,s.b.x*.881-length(p.xy));
  }
  if(mk==3){
    if(s.m==68)edge=max(edge,bxAper(p.xy));
  }
  if(mk==8){
    if(s.m==166)edge=max(edge,.0078-length(p.xy));
  }
  if(mk==9){
    if(s.m==185)edge=max(edge,.0242-length(p.xy-vec2(.086,0.)));
  }
  if(mk==10){
    if((s.m==201||s.m==202)&&n.z>.24){vec2 g=p.xy+s.c.xy;edge=max(edge,-bxBox(g-vec2(0.,.002),vec2(.299,.100),.038));edge=max(edge,max(.0145-length(vec2(abs(g.x)-.202,g.y+.202)),.010-length(vec2(abs(g.x)-.123,g.y+.191))));} 
    if(s.m==206){float rad=length(p.xy),a=bxAg(p.xy);edge=max(edge,(.024-.0074*smoothstep(-.20,.38,cos(6.*a)))-rad);}
    if(s.m==207)edge=max(edge,max(.015-length(vec2(abs(p.x)-.202,p.y+.026)),.010-length(vec2(abs(p.x)-.123,p.y+.015))));
  }
  if(mk==11){
    if(s.m==222){float notch=.058-length(p.xy-vec2(.254,0.));edge=max(edge,notch);}
    if(s.m==224||s.m==225)edge=max(edge,.0056-length(p.xy));
    if(s.m==227)edge=max(edge,.074-length(p.xy-vec2(.246,0.)));
  }
  if(mk==12){
    if(s.m==248)edge=max(edge,-bxBox(p.xy,vec2(.319,.081),.006));
  }
  if(mk==15){
    if((s.m==301||s.m==302)&&n.z>.25){vec2 u=p.xy+s.c.xy;edge=max(edge,max(.232-length(u-vec2(0.,.043)),.0475-length(vec2(abs(u.x)-.163,u.y+.247))));}
    if(s.m==304)edge=max(edge,.204-length(p.xy));
    if(s.m==305){float r=length(p.xy);float section=-p.x-.036+.27*p.y;edge=max(edge,min(section,r-.064));}
    if(s.m==309)edge=max(edge,-bxBox(p.xy,vec2(.084,.042),.0018));
    if(s.m==313)edge=max(edge,.237-length(p.xy));
    if(s.m==308)edge=max(edge,-bxBox(p.xy,vec2(.077,.036),.002));
  }
#ifdef PHONE
  if(edge<pad)hit=BxHit(t,bxE(edge,px),edge,p,s.ax*n,s.m);
  }
#else
  if(t>0.&&t<hit.t&&edge<pad)hit=BxHit(t,bxE(edge,px),edge,p,s.ax*n,s.m);
#endif
}
mat3 bxView(vec4 po){
  float sy=sin(po.x),cy=cos(po.x),sp=sin(po.y),cp=cos(po.y),sr=sin(po.z),cr=cos(po.z);
  vec3 x=vec3(cy,0.,sy),z=vec3(-sy,0.,cy),y=vec3(0.,cp,0.)-sp*z;
  return mat3(cr*x-sr*y,sr*x+cr*y,cp*z+vec3(0.,sp,0.));
}
// (10 Dec) NO MACHINE CUT BY ITS CHIP: how far a kind's model (its case and everything that stands proud of it) reaches on the screen in
// its pose, in the model's own units (bxHifi's q), so the caller can scale it to fit its chip with a margin while it tilts, pops and bounces
vec2 bxFitE(int K,vec4 po){
  vec3 b=vec3(.305,.505,.252),c=vec3(0.);float cpi=0.;
  if(K==1){b=vec3(.5,.2,.35);c=vec3(0.,.05,0.);cpi=.81;}
  if(K==2){b=vec3(.49,.27,.25);c=vec3(0.,.06,0.);cpi=.18;}
  if(K==3)b=vec3(.458,.473,.195);
  if(K==4){b=vec3(.51,.3,.17);c=vec3(0.,.055,0.);}
  if(K==5){b=vec3(.438,.238,.15);cpi=-.32;}
  if(K==6){b=vec3(.434,.243,.146);cpi=-.26;}
  if(K==7){b=vec3(.454,.193,.145);cpi=-.27;}
  if(K==8){b=vec3(.441,.234,.143);cpi=-.06;}
  if(K==9){b=vec3(.427,.258,.147);cpi=-.26;}
  if(K==10){b=vec3(.406,.261,.132);cpi=.025;}
  if(K==11){b=vec3(.54,.27,.06);c=vec3(.08,0.,0.);cpi=-.015;}
  if(K==12){b=vec3(.449,.188,.165);cpi=-.095;}
  if(K==13){b=vec3(.44,.154,.196);cpi=.4;}
  if(K==14){b=vec3(.3,.32,.14);cpi=.28;}
  if(K==15){b=vec3(.327,.369,.195);cpi=.11;}
  vec4 cam=po;cam.y+=cpi;mat3 vw=bxView(cam);
  vec3 lc=c*vw;vec2 h=vec2(dot(abs(vw[0]),b),dot(abs(vw[1]),b));
  return (abs(lc.xy)+h)*2.45/max(2.45-lc.z-dot(abs(vw[2]),b),1.)*(1.+.23*po.w);
}
// the studio the machines reflect: a strip light, a window, and a rim in the scene's light colour (not a fixed orange)
vec3 bxStu(vec3 r,vec3 ll){
  float w0=r.x+.54*r.y+.44,s=exp(-abs(r.y-.37-.18*r.x)*10.),w=smoothstep(.02,.08,w0)*(1.-smoothstep(.46,.51,w0))*smoothstep(-.26,-.2,r.y);
  return vec3(.05,.06,.09)+vec3(.54,.62,.77)*s+vec3(.55,.6,.68)*w+ll*.55*exp(-abs(r.x-.71)*13.);
}
vec3 bxMtl(vec3 n,vec3 r,vec3 tn,vec3 p,float px,vec3 ll){
  r=normalize(r+vec3(.43*p.x,.81*p.y+.26*p.x,.16));
  float gr=(bxLn(p.y+p.z*.27,.003,px)-.34)*.085,st=exp(-abs(r.y+.21*r.x+p.y*.35-.22)*5.);
  return tn*(.24+.52*max(n.y+.32*n.z,0.)+st*.72+gr)+bxStu(r,ll)*(.22+.3*st);
}
// case finishes: 0 lacquer (deep colour, clear-coat reflection), 1 brushed metal, 2 smoked acrylic (the inside shows through)
vec3 bxCase(vec3 lb,vec3 lt,vec3 ll,float fin,vec3 n,vec3 r,vec3 p,vec3 ray,float px,vec3 mt){
  r=normalize(r+vec3(p.x*.83,.85*p.y+.28*p.x,.14));
  float gz=pow(1.-abs(n.z),2.);
  // (Dec 4) candy lacquer: a deeper, more saturated body, the studio reflection tinted by it, and one crisp clear-coat streak across the face
  float mxl=max(lb.r,max(lb.g,lb.b));vec3 lbd=lb*mix(vec3(1.),lb/max(mxl,.04),.5);
  vec3 lac=lbd*(.26+.55*max(n.y+.52*n.z,0.)+.14*r.y)+bxStu(r,ll)*(.05+.28*gz)*mix(vec3(1.),lbd/max(mxl,.04)*1.3,.5)
    +vec3(.85,.9,1.)*(.7*exp(-pow((r.x*.7+r.y-.28)*14.,2.))+.18*exp(-pow((r.x*.7+r.y-.05)*5.,2.)))*abs(n.z);
  vec3 met=mt*mix(vec3(1.),lb/max(lt,vec3(.04)),.59);
  vec2 inn=p.xy+.041*ray.xy/max(.23,abs(ray.z));
  float fn=bxLn(inn.x,.043,px)*bxE(abs(inn.y+.025)-.13,px);
  vec3 smk=lb*.26+lt*(.12+.16*fn)+ll*.3*fn*exp(-abs(inn.y)*12.)+bxStu(r,ll)*(.12+.2*gz);
  return mix(mix(lac,met,clamp(fin,0.,1.)),smk,clamp(fin-1.,0.,1.));
}
vec3 bxGlass(vec3 u,vec3 r,vec2 p,float a){
  float bd=abs(dot(r,vec3(.71,.47,.16))+1.9*p.x+.87*p.y-.44);
  return mix(u,u*vec3(.73,.83,.87)+vec3(.19,.27,.33)*(exp(-bd*12.)+.34*exp(-abs(bd-.18)*38.)),a);
}
vec3 bxKnob(vec3 p,vec3 n,vec3 r,float rad,float ang,vec3 lt,vec3 ll,float px){
  float a=bxAg(p.xy),rr=length(p.xy)/rad;
  vec3 m=bxMtl(n,r,lt,p,px,ll);
  m*=.73+.27*(1.-bxLn(a*rad,.007,px))*(1.-abs(n.z));
  m+=lt*.36*bxE(abs(rr-.92)*rad-.0018,px);
  vec2 dr=vec2(sin(ang),cos(ang));
  return mix(m,ll*1.3,abs(n.z)*bxE(bxSeg(p.xy,dr*rad*.37,dr*rad*.81)-rad*.065,px));
}
vec3 bxScrew(vec2 p,vec3 c,vec3 tr,float px){
  float r=length(p),a=bxE(r-.0065,px)*(1.-smoothstep(.002,.006,px));
  vec2 u=bxR2(.48)*p;float sl=bxE(min(abs(u.x),abs(u.y))-.0008,px)*bxE(r-.0046,px);
  return mix(c,tr*(.43+.43*exp(-abs(r-.0054)*850.)-.4*sl),a);
}
float bxLed(float d,float r,float px){return .22*bxE(d-r*1.48,px)+.78*bxE(d-r,px);}
vec3 bxScr(vec2 p,vec3 c,float pt,float px){return mix(c,vec3(.06,.07,.09),.43*max(bxLn(p.x+p.y*.18,pt,px),bxLn(p.y-p.x*.18,pt,px)));}
vec3 bxMeter(vec2 uv,float nd,float lamp,vec3 tr,vec3 ll,float px){
  vec2 pv=vec2(0.,-.54),v=uv-pv;
  float rd=length(v),a=atan(v.x,v.y+1e-7),reach=1.-smoothstep(.7,1.02,length(uv));
  vec3 pap=mix(vec3(.31,.188,.082),mix(vec3(.98,.7,.31),ll*1.1+.1,.35),(.25+.71*lamp)*reach);
  pap*=.87+.13*smoothstep(-.7,.6,uv.y);
  pap=mix(pap,mix(vec3(.094,.063,.035),vec3(.62,.11,.039),smoothstep(.42,.55,a)),bxE(abs(rd-1.04)-.018,px)*bxE(abs(a)-.82,px));
  float tk=max(bxLn(a,.101,px)*bxE(abs(rd-.956)-.059,px),bxLn(a,.202,px)*bxE(abs(rd-.919)-.091,px))*bxE(abs(a)-.828,px);
  pap=mix(pap,vec3(.095,.073,.052),tk);
  float sw=mix(-.8,.8,nd);vec2 tp=pv+.99*vec2(sin(sw),cos(sw));
#if HD>=1
  // A second, shorter graduation inside the scale and the recessed rim of the pivot.
  float etch=bxFinish(px/.16);
  float fine=bxLn(a+.0505,.101,px)*bxE(abs(rd-.992)-.027,px)*bxE(abs(a)-.81,px);
  pap*=1.-etch*max(.64*fine,.78*bxE(abs(rd-.092)-.02,px));
#endif
  pap*=1.-.32*bxE(bxSeg(uv-.025,pv,tp)-.021,px);
  float needle=.016;
#if HD>=1
  // Keep the mid-driven needle legible through the meter lamp at normal viewing distance.
  needle+=bxFinish(px/.45)*clamp(.72*px-.016,0.,.052);
#endif
  pap=mix(pap,vec3(.103,.036,.017),bxE(bxSeg(uv,pv,tp)-needle,px));
  return mix(pap,tr*.59,bxE(length(v)-.082,px));
}
vec3 bxCone(vec2 hp,float rad,float mv,float rk,vec3 r,vec3 lt,vec3 ll,float px){
  float u=length(hp)/rad,an=bxAg(hp);
  vec3 c=mix(vec3(.065,.08,.095),lt*.67,.43)*(.22+.39*(.5+.5*cos(an-2.2+mv*.9))+.3*mv);
  c*=.83+.17*bxLn(u*rad,.012,px);
  c=mix(c,vec3(.035,.041,.047)+bxStu(r,ll)*.084,exp(-pow(abs(u-.89)*13.,2.)));
  // (9 Dec) the kick's ring: a crisp bright band that runs from the dust cap (rk = 1 on the kick) out to the surround as it fades
  float ku=u-mix(.98,.24,rk);c+=(ll*2.1+lt*.45)*rk*(.35+.65*rk)*(exp(-ku*ku*260.)+.25*exp(-ku*ku*30.));
  // (9 Dec, round 2) a coloured diaphragm: concentric rings in the lamp colour on dark, glowing with the cone's travel and flaring from the dust cap
  // out to the rim on the kick (everything inside the running ring lights)
  float rgp=mix(.5,.5+.5*cos(u*rad*150.),1.-smoothstep(.3,.8,px*150./6.2832));
  c+=ll*rgp*step(u,.95)*(.05+.22*mv+1.1*rk*step(u,mix(.98,.24,rk)+.02));
#if HD>=1
  // Rolled surround and pressed ribs. Leave negative space inside the moving kick ring.
  float cut=bxFinish(px/.028),lip=u-.823;
  float rib=bxLn(u*rad,.021,px)*smoothstep(.29,.46,u);
  // A narrow dark return follows the moving light, even when the kick fills the diaphragm.
  float wake=bxE((abs(ku+.088)-.037)*rad,px)*rk;
  c*=1.-cut*max(.82*wake,max(.53*rib,.69*bxE((abs(lip)-.031)*rad,px)));
  c=mix(c,lt*(.17+.51*max(0.,cos(an-2.2))),cut*bxE((abs(lip-.046)-.012)*rad,px));
#endif
  return mix(c,lt*(.24+.62*max(0.,cos(an-2.2))),bxE(abs(u-.982)*rad-.0024,px));
}
// the reel deck's front monitor: the cone seen through its round opening, under a grille
vec3 bxCue(vec3 base,vec2 p,vec3 ray,float rad,float dv,float px,vec3 tr){
  float ap=bxE(length(p)-rad,px);
  if(ap>0.){
    float sl=.55-.28*dv,k=ray.z/sl,b=dot(p,ray.xy)-rad*k,c=dot(p,p)-rad*rad;
    float t=-c/max(.0001,b+sqrt(max(0.,b*b-(dot(ray.xy,ray.xy)-k*k)*c)));
    vec2 v=p+ray.xy*t;vec3 n=normalize(vec3(-sl*v/max(length(v),.0001),1.));
    vec3 pap=tr*(.16+.38*max(0.,dot(n,vec3(-.55,.68,.46))));
    pap=mix(pap,tr*.49,bxE(length(v)-rad*.26,px));
    base=mix(base,bxScr(p,pap,rad*.19,px),ap);
  }
  return base;
}
// a valve's glass: cylinder wall and an ellipsoidal shoulder, back to front
void bxValve(vec3 ro,vec3 rd,mat3 vw,vec3 ce,float rad,float heat,float big,float lim,float px,vec3 ll,inout vec3 c,inout float al){
  vec3 o=ro-ce;float a=dot(rd.xz,rd.xz),b=dot(o.xz,rd.xz),ds=b*b-a*(dot(o.xz,o.xz)-rad*rad);
  float t=99.;vec3 p=vec3(0.),n=vec3(0.,0.,1.);
  if(ds>=0.){float tc=(-b-sqrt(ds))/max(a,1e-6);vec3 pc=o+rd*tc;if(tc>0.&&pc.y<=0.&&pc.y>-.115-.057*big){t=tc;p=pc;n=normalize(vec3(pc.x,0.,pc.z));}}
  vec3 dm=vec3(rad,rad*.73,rad),u=o/dm,v=rd/dm;
  float aa=dot(v,v),bb=dot(u,v),h=bb*bb-aa*(dot(u,u)-1.);
  if(h>=0.){float td=(-bb-sqrt(h))/aa;vec3 pd=o+rd*td;if(td>0.&&td<t&&pd.y>=0.){t=td;p=pd;n=normalize(pd/(dm*dm));}}
  if(t<min(lim,98.)){
    vec3 r=reflect(normalize(rd),n)*vw;
    float fr=pow(max(0.,1.-abs(dot(n,normalize(rd)))),2.6),st=exp(-abs(r.x+.19*r.y-.36)*19.)+.51*exp(-abs(r.x+.26*r.y+.57)*34.);
    float ft=bxE(abs(p.y+.109+.057*big)-.004,px),sv=clamp(p.y/max(rad,.001)*1.71-.28,0.,1.);
    float op=clamp(.075+.47*fr+.32*st+.27*sv+.17*ft,.025,.83);
    vec3 sh=vec3(.06,.11,.13)+bxStu(r,ll)*(.31+.91*sv)+vec3(.5,.69,.76)*st;
    sh+=mix(vec3(.037,.17,.78),ll,.4)*big*smoothstep(.64,.97,heat)*(.32+.68*fr);
    sh+=vec3(.52,.113,.022)*heat*exp(-abs(r.x+.23)*6.)*(1.-smoothstep(-.12,.04,p.y));
    op*=smoothstep(0.,px*1.2,rad*(1.-abs(dot(n,normalize(rd)))+.2));
    float tt=op+al*(1.-op);c=(sh*op+c*al*(1.-op))/max(tt,1e-5);al=tt;
  }
}
// (9 Dec) set per tile before each machine is drawn: bxDF the snare's display flash (its row or its travelling flash), bxKR the kick's run
// (1 on the kick, gone in about 0.3 s). The dark windows behind meters, ladders and screens catch them (and the mid punch) in the lamp colour
float bxDF,bxKR,bxHT,bxHS,bxMD,bxHI,bxSlab;
vec3 bxWB(vec3 ll){return vec3(.014)+ll*(.07*bxDF+.04*bxKR+.04*BMMP);}
// (9 Dec) a small-tile LED ladder: x runs 0 to 1 along it, lit up to lv (the last two segments white-hot). The gaps between the segments fade out
// when a segment gets too small to draw, so far out it is a solid lit bar (no speckle)
vec3 bxLad(vec3 c,float x,float lv,float n,float on,vec3 ll,float pe){
  float sg=floor(clamp(x,0.,.999)*n),gp=mix(1.,bxE(abs(fract(x*n)-.5)-.32,pe*n),1.-smoothstep(.5,1.,pe*n*3.)),lt=step(sg+.5,lv*n);
  return mix(c,mix(vec3(.02,.022,.026)+ll*(.07+.3*bxDF+.1*bxKR),mix(ll*1.25,vec3(1.5,1.45,1.35),step(n-2.5,sg)),lt),on*gp);
}
// q: position in the model's units (case centre at 0, about 1 unit across), aa: one pixel in those units, K: kind, po: yaw, pitch, roll,
// pop, lb / lt / ll: case, trim, light colours, fin: finish, lA / lB: live parts (per kind, see bxScene), gl: hat glint on the bevels
#ifdef PHONE
bool bxMay(vec3 c,vec3 b,vec2 crossPt,vec2 slope,float foot){
  vec2 d=abs(crossPt+slope*c.z-c.xy);
  return all(lessThanEqual(d,b.xy+foot+abs(slope)*(b.z+foot)));
}
#endif
vec4 bxHifi(vec2 q,float aa,int K,vec4 po,vec3 lb,vec3 lt,vec3 ll,float fin,vec4 lA,vec4 lB,float gl){
  // finish: 0 lacquer, 1 brushed metal, 2 smoked acrylic (fractions blend); 3 to 4 the ink style over lacquer, 3 full ink, 3.5 half way
  float iW=step(2.99,fin)*clamp(4.-fin,0.,1.);fin*=1.-step(2.99,fin);
  float sc=1.+.23*po.w,px=max(aa/sc,1e-5);vec2 sq=q/sc;
  vec3 dim=vec3(.28,.48,.152);vec2 shd=dim.xy;float cpi=0.;int parts=11;
  if(K==1){parts=14;dim=vec3(.49,.075,.34);shd=vec2(.49,.3);cpi=.81;}
  if(K==2){parts=14;dim=vec3(.48,.136,.23);shd=vec2(.48,.2);cpi=.18;}
  if(K==3){parts=9;dim=vec3(.433,.448,.095);shd=dim.xy;}
  if(K==4){parts=10;dim=vec3(.5,.22,.12);shd=dim.xy;}
  if(K==5){parts=8;dim=vec3(0.413,0.213,0.05);shd=vec2(0.412,0.207);cpi=-.32;}
  if(K==6){parts=7;dim=vec3(0.409,0.218,0.046);shd=vec2(0.397,0.205);cpi=-.26;}
  if(K==7){parts=10;dim=vec3(0.429,0.168,0.045);shd=vec2(0.415,0.157);cpi=-.27;}
  if(K==8){parts=14;dim=vec3(0.416,0.209,0.043);shd=vec2(0.405,0.195);cpi=-.06;}
  if(K==9){parts=10;dim=vec3(0.402,0.233,0.047);shd=vec2(0.39,0.221);cpi=-.26;}
  if(K==10){parts=14;dim=vec3(0.381,0.236,0.032);shd=vec2(0.371,0.224);cpi=.025;}
  if(K==11){parts=7;dim=vec3(0.387,0.248,0.019);shd=vec2(0.339,0.231);cpi=-.015;}
  if(K==12){parts=8;dim=vec3(0.424,0.163,0.065);shd=vec2(0.419,0.155);cpi=-.095;}
  if(K==13){parts=11;dim=vec3(0.415,0.129,0.096);shd=vec2(0.406,0.12);cpi=.40;}
  if(K==14){parts=13;dim=vec3(0.272,0.291,0.106);shd=vec2(0.236,0.045);cpi=.28;}
  if(K==15){parts=14;dim=vec3(0.302,0.344,0.095);shd=vec2(0.292,0.328);cpi=.11;}
  // the contact shadow on the chip: it spreads and softens as the machine is thrown out of the wall
  float soft=.03+.1*po.w;
  vec2 sh=abs(bxR2(-po.z)*(q-vec2(.014,-.021)-vec2(.05,-.07)*po.w))-shd*vec2(.93,.92);
  if(K==14)sh=abs(bxR2(-po.z)*(q-vec2(.014,-.021)-vec2(.05,-.07)*po.w)-vec2(0.,-.237)*sc)-shd*vec2(.93,.92);
  float shadow=(.5-.12*po.w)*(1.-smoothstep(-soft,soft*1.7,length(max(sh,0.))+min(max(sh.x,sh.y),0.)));
  vec4 res=vec4(0.,0.,0.,shadow);
  // early out: outside the model's bounding sphere (seen in perspective) only the shadow is drawn
  float rb=length(dim)*1.12;if(K==2)rb=.6;
  if(K==5)rb=.603;
  if(K==6)rb=.600;
  if(K==7)rb=.591;
  if(K==8)rb=.598;
  if(K==9)rb=.601;
  if(K==10)rb=.572;
  if(K==11)rb=.595;
  if(K==12)rb=.582;
  if(K==13)rb=.576;
  if(K==14)rb=.536;
  if(K==15)rb=.600;
  vec4 cam=po;cam.y+=cpi;mat3 vw=bxView(cam);
  vec3 ro=vw*vec3(0.,0.,2.45),rd=vw*vec3(sq/2.45,-1.);
  // SMALL TILES (the model under about 70 px): one bevelled box in the model's pose with its face drawn in a few strokes, its kind
  // still clear (woofers, a record, meters and valves, reels, the boombox's twin cones and tuner)
  float slabPx=bxSlab;   // (10 Dec) .016 on the wall, larger for the game's pieces (see bxScene). (28 Nov) the full model from about 70 px across: below that the small-tile version (frame budget)
#ifdef BX_LITE
  slabPx=0.;
#endif
  if(px>=slabPx&&dot(sq,sq)<rb*rb){
    vec3 oc=vec3(0.,mix(0.,-.08,step(1.5,float(K))*step(float(K),2.5)),0.),iv=1./bxSf(rd),v=(oc-ro)*iv,kk=(dim+px*.4)*abs(iv),lo=v-kk,hi=v+kk;
    float t=max(max(lo.x,lo.y),lo.z),t1=min(min(hi.x,hi.y),hi.z);
    if(t<t1){
      vec3 pp=ro+t*rd-oc;float fc=step(max(lo.x,lo.y),lo.z),tp=step(max(lo.x,lo.z),lo.y);vec2 uv=pp.xy;if(K==1)uv=vec2(pp.x,-pp.z);
      vec3 cc=mix(lb,lt*.8,step(.5,fin)*step(fin,1.5))*(.24+.32*max(fc,tp))+lt*.05;float pe=px,slabCoverage=1.;
      // (9 Dec) bigger lit parts: a big woofer whose dust cap and travelling ring fire on the kick, the cone breathing with the bass
#ifdef PHONE
      // Skip unrelated small faces in groups of four machine kinds.
      if(K<8){
        if(K<4){
#endif
      if(K==0){float w=length(uv-vec2(0.,-.11)),wr=.232*(1.+.05*lA.x);
        cc=mix(cc,vec3(.03,.035,.045)+ll*.05*lA.x,bxE(w-wr,pe));cc=mix(cc,lt*.5,bxE(abs(w-wr)-max(.009,pe*.6),pe));
        {float rgp=mix(.5,.5+.5*cos(w*110.),1.-smoothstep(.3,.8,pe*110./6.2832));cc+=ll*rgp*bxE(w-wr*.95,pe)*(.06+.3*lA.x+1.2*lB.w*step(w,mix(wr*.94,.075,lB.w)));}
        cc+=ll*(1.7*bxE(abs(w-mix(wr*.94,.075,lB.w))-max(.013,pe*.7),pe)+.35*bxE(w-mix(wr*.94,.075,lB.w),pe))*lB.w+ll*.12*lA.x*bxE(w-wr,pe);
        cc=mix(cc,lt*.45+ll*(.2+1.2*lB.w),bxE(w-.068*(1.+.5*lA.x),pe));
        cc=mix(cc,lt*.35+ll*.5*lA.y,bxE(length(uv-vec2(-.09,.25))-.095,pe));cc=mix(cc,ll*(.5+.6*lA.z),bxE(length(uv-vec2(.135,.34))-.05,pe));}
      if(K==1){float w=length(uv-vec2(-.102,.011));cc=mix(cc,vec3(.03,.04,.06)+ll*.15*lA.w,bxE(w-.3,pe));cc=mix(cc,lb*.9+ll*.2,bxE(w-.09,pe));
        cc=mix(cc,lt*.9,bxE(bxSeg(uv,vec2(.31,.2),vec2(.05,.05))-.012,pe));}
      // (9 Dec) one wide twin LED meter window (no pair of round windows), slammed by the kick
      if(K==2){vec2 g=uv-vec2(-.17,-.055);float win=bxE(bxBox(g,vec2(.215,.058),.01),pe)*fc;cc=mix(cc,bxWB(ll),win);
        cc=bxLad(cc,(g.x+.2)/.4,mix(lB.x,lB.y,step(g.y,0.)),12.,win*bxE(abs(abs(g.y)-.024)-.017,pe),mix(vec3(.9,.5,.18),ll,.45)*(.6+.5*lB.z),pe);
        cc=mix(cc,lt*.8,bxE(length(uv-vec2(.29,-.06))-.075,pe)*fc);}
      // (9 Dec) NO FACE: a big reel on the left, a small one high on the right, the lit tape counter under the small reel and a wide twin LED
      // ladder at the foot (the old pair of equal reels over a strip read as two eyes and a mouth)
      if(K==3){float rs=step(.07,uv.x);vec2 rq=uv-mix(vec2(-.165,.13),vec2(.255,.265),rs);float rR=mix(.21,.125,rs),rr=length(rq),pk=rR*mix(.42,.9,mix(1.-lA.z,lA.z,rs));
        cc=mix(cc,lt*.14+vec3(.02),bxE(rr-rR,pe));cc=mix(cc,vec3(.15,.07,.028),bxE(rr-pk,pe));
        cc=mix(cc,vec3(.008),bxE(-bxAper(bxR2(mix(lA.x,lA.y,rs))*rq*(.17/rR)*1.05)*(rR/.17),pe)*step(pk,rr)*step(rr,rR));
        cc=mix(cc,lt*.75,bxE(abs(rr-rR)-max(.009,pe*.6),pe));cc=mix(cc,lt*.3,bxE(rr-.16*rR,pe));
        vec2 cq=uv-vec2(.255,.065);cc=mix(cc,bxWB(ll),bxE(bxBox(cq,vec2(.12,.042),.006),pe));cc=mix(cc,ll*(.3+.9*lB.w)+.12*lB.z,bxE(bxBox(cq,vec2(.094,.022),.004),pe));
        vec2 lq=uv-vec2(0.,-.265);float lw=bxE(bxBox(lq,vec2(.38,.075),.01),pe);cc=mix(cc,bxWB(ll),lw);
        cc=bxLad(cc,(lq.x+.35)/.7,mix(lB.x,lB.y,step(lq.y,0.)),14.,lw*bxE(abs(abs(lq.y)-.031)-.021,pe),ll,pe);}
      // (9 Dec) bigger woofers with the kick ring, the tape door between them, twin LED ladders across the top
#ifdef PHONE
        }else{
#endif
      if(K==4){float w=length(vec2(abs(uv.x)-.315,uv.y+.045)),wr=.15*(1.+.06*lA.x);
        cc=mix(cc,vec3(.03,.035,.045),bxE(w-wr,pe));cc=mix(cc,lt*.48,bxE(abs(w-wr)-max(.007,pe*.6),pe));
        {float rgp=mix(.5,.5+.5*cos(w*120.),1.-smoothstep(.3,.8,pe*120./6.2832));cc+=ll*rgp*bxE(w-wr*.95,pe)*(.06+.3*lA.x+1.2*lB.z*step(w,mix(wr*.92,.05,lB.z)));
         vec2 gm=abs(fract(uv*26.)-.5);float msh=mix(.3,smoothstep(.36,.3,max(gm.x,gm.y)),1.-smoothstep(.3,.8,pe*26.));
         cc+=ll*msh*(1.-bxE(w-wr*1.08,pe))*bxE(abs(uv.y+.045)-.2,pe)*(.04+.5*lB.z+.15*lA.x)*fc;}
        cc+=ll*(1.7*bxE(abs(w-mix(wr*.92,.05,lB.z))-max(.011,pe*.7),pe)+.35*bxE(w-mix(wr*.92,.05,lB.z),pe))*lB.z+ll*.12*lA.x*bxE(w-wr,pe);
        cc=mix(cc,lt*.4+ll*(.2+1.2*lB.z),bxE(w-.045*(1.+.6*lA.x),pe));
        vec2 dq=uv-vec2(0.,-.05);cc=mix(cc,bxWB(ll),bxE(bxBox(dq,vec2(.11,.075),.008),pe));cc=mix(cc,ll*(.2+.6*lB.w)+lt*.1,bxE(bxBox(dq-vec2(-.012,.03),vec2(.075,.014),.003),pe));
        vec2 tq=uv-vec2(0.,.152);float tw=bxE(bxBox(tq,vec2(.45,.034),.008),pe);cc=mix(cc,bxWB(ll),tw);
        cc=bxLad(cc,abs(tq.x)/.43,mix(lB.x,lB.y,step(0.,tq.x)),11.,tw*bxE(abs(tq.y)-.02,pe),ll,pe);}
      // (9 Dec) the faders jump on the snare; two tall LED ladders (kick and EQ) instead of two square lamps
      if(K==5){float x=clamp(floor((uv.x+.35)/.14+.5),0.,3.);vec2 f=uv-vec2(-.35+.14*x,-.035);cc=mix(cc,vec3(.012),bxE(bxBox(f,vec2(.012,.11),.006),pe));
        cc=mix(cc,lt,bxE(bxBox(f-vec2(0.,.06*sin(x+lA.y)+.08*(lA.x-.4)),vec2(.042,.014),.004),pe));
        vec2 mq=uv-vec2(.245,-.01);float mw=bxE(bxBox(mq,vec2(.105,.175),.01),pe);cc=mix(cc,bxWB(ll),mw);
        cc=bxLad(cc,(mq.y+.16)/.32,mix(lA.z,lA.w,step(0.,mq.x)),10.,mw*bxE(abs(abs(mq.x)-.045)-.03,pe),ll,pe);}
      // (9 Dec) the screen is a bigger spectrum of the real bands
      if(K==6){vec2 v=uv-vec2(-.13,0.);vec2 cell=clamp(floor(v/vec2(.083,.075)+2.),vec2(0),vec2(3));vec2 f=v-(cell-1.5)*vec2(.083,.075);cc=mix(cc,lt*.60+ll*(.37+.6*lA.z),bxE(bxBox(f,vec2(.033,.026),.006),pe));
        vec2 s2=uv-vec2(.235,.03);float sw=bxE(bxBox(s2,vec2(.14,.095),.008),pe),bx=(s2.x+.125)/.25,hh=.02+.15*clamp(.1+.85*bxBand(floor(clamp(floor(bx*6.),0.,5.)*1.4))+.3*lB.x,0.,1.);cc=mix(cc,bxWB(ll),sw);
        cc=mix(cc,ll*1.25,sw*mix(1.,bxE(abs(fract(bx*6.)-.5)-.3,pe*24.),1.-smoothstep(.5,1.,pe*72.))*bxE(abs(s2.y+.08-hh*.5)-hh*.5,pe)*step(abs(s2.x),.125));}
      if(K==7){vec2 keyp=uv-vec2(.025,-.064);cc=mix(cc,vec3(.83),bxE(bxBox(keyp,vec2(.350,.074),.004),pe));cc=mix(cc,vec3(.012),bxE(bxBox(vec2(abs(fract(keyp.x/.165+.5)-.5)*.165,keyp.y-.031),vec2(.024,.036),.002),pe)*bxE(abs(keyp.x)-.213,pe));cc=mix(cc,ll,bxE(bxBox(uv-vec2(.248,.078),vec2(.092,.022),.003),pe));}
#ifdef PHONE
        }
      }else{
        if(K<12){
#endif
      if(K==8){float i=clamp(floor((uv.x+.32)/.13+.5),0.,5.);float x=uv.x+.32-.13*i;cc=mix(cc,lt*.58,bxE(bxBox(vec2(x,uv.y),vec2(.052,.15),.004),pe));cc=mix(cc,vec3(.012),bxE(length(vec2(x,uv.y-.07))-.023,pe));float t=clamp((uv.x+.30)/.58,0.,1.);cc=mix(cc,ll,bxE(abs(uv.y+.005+.10*sin(t*3.14159))-.011,pe)*step(abs(uv.x),.30));}
      if(K==9){cc=mix(cc,lt*.62,bxE(length(uv-vec2(.195,-.015))-.13,pe));cc=mix(cc,ll,bxE(bxBox(uv-vec2(-.16,.124),vec2(.16,.046),.007),pe));vec2 v=uv-vec2(-.17,-.075);vec2 i=clamp(floor(v/vec2(.102,.077)+1.),vec2(0.),vec2(1.));cc=mix(cc,lt,bxE(bxBox(v-(i-.5)*vec2(.102,.077),vec2(.038,.026),.003),pe));}
      // (9 Dec) NO FACE: the window sits off centre with tape packs of different size at different places, one hub ringed and one plain, the lit
      // label off to the left with a chrome tab on the right
      if(K==10){float cw0=bxE(bxBox(uv-vec2(.02,-.01),vec2(.262,.085),.025),pe),rs=step(.02,uv.x);vec2 cq=vec2(uv.x-mix(-.13,.17,rs),uv.y+.01);float pk=mix(.05,.085,mix(1.-lA.y,lA.y,rs));
        cc=mix(cc,vec3(.03,.032,.04)+lt*.07,cw0);cc=mix(cc,vec3(.19,.09,.035),bxE(length(cq)-pk,pe)*cw0);
        cc=mix(cc,vec3(.02),bxE(length(cq)-.022,pe));cc=mix(cc,lt*.5,bxE(abs(length(cq)-.022)-max(.004,pe*.5),pe)*rs);
        cc=mix(cc,ll*.95+.05,bxE(bxBox(uv-vec2(-.07,.16),vec2(.21,.03),.004),pe));cc=mix(cc,lt*.55,bxE(bxBox(uv-vec2(.25,.16),vec2(.045,.03),.004),pe));}
      if(K==11){vec2 g=uv;float sx=.080+.108*lA.x;float disc=bxE(length(g-vec2(sx,0.))-.216,pe),card=bxE(bxBox(g+vec2(.12,0.),vec2(.216),.005),pe);cc=mix(vec3(.014),ll,bxE(length(g-vec2(sx,0.))-.067,pe));cc=mix(cc,lb*.87+lt*.13,card);cc+=lt*.76*bxE(abs(g.x+.46*g.y+.085)-.022,pe)*card;cc+=lt*.69*(1.-card)*bxE(length(g-vec2(sx,0.)-.036*vec2(cos(lA.y),sin(lA.y)))-.012,pe);slabCoverage=max(card,disc);}
      // (9 Dec) eight bars of the real bands
#ifdef PHONE
        }else{
#endif
      if(K==12){vec2 s2=uv-vec2(0.,.026);cc=mix(cc,bxWB(ll),bxE(bxBox(s2,vec2(.322,.09),.008),pe));
        float bx=(s2.x+.3)/.6,hh=.02+.14*clamp(.1+.85*bxBand(clamp(floor(bx*8.),0.,7.))+.3*lA.y,0.,1.);
        cc=mix(cc,ll*(1.1+.5*lA.y),mix(1.,bxE(abs(fract(bx*8.)-.5)-.3,pe*13.3),1.-smoothstep(.5,1.,pe*40.))*bxE(abs(s2.y+.075-hh*.5)-hh*.5,pe)*step(abs(s2.x),.3));}
      // (9 Dec) NO PAIR: one big backlit needle meter on the left and an LED ladder on the right
      if(K==13){vec2 g=uv-vec2(-.13,0.);float vw=bxE(bxBox(g,vec2(.205,.088),.022),pe);
        cc=mix(cc,mix(vec3(.62,.5,.3),ll*1.2+.1,.3)*(.45+.55*clamp(lA.x+.4*lA.z,0.,1.2)),vw);
        float an=mix(-.9,.9,clamp(lA.x,0.,1.05));cc=mix(cc,vec3(.009),vw*bxE(bxSeg(g,vec2(0.,-.075),vec2(0.,-.075)+.15*vec2(sin(an),cos(an)))-max(.007,pe*.5),pe));
        vec2 lq=uv-vec2(.25,0.);float lw=bxE(bxBox(lq,vec2(.12,.09),.008),pe);cc=mix(cc,bxWB(ll),lw);
        cc=bxLad(cc,(lq.x+.1)/.2,lA.y,7.,lw*bxE(abs(lq.y)-.06,pe),ll,pe);}
      if(K==14){float lift=.042*lA.x;vec2 g=uv-vec2(0.,lift);float head=bxE((length((g-vec2(-.11,-.087))/vec2(.099,.055))-1.)*.055,pe);float stem=bxE(bxSeg(g,vec2(-.03,-.073),vec2(-.03,.145))-max(.018,.64*pe),pe);float flag=bxE(bxSeg(g,vec2(-.031,.145),vec2(.135,.184))-.030,pe);float pl=bxE(bxBox(uv-vec2(0.,-.235),vec2(.217,.027),.009),pe);cc=mix(lt*.96+ll*.16,lb*.67,pl);cc+=ll*(.29+.82*lA.y)*bxE(abs(uv.y+.235)-max(.005,.49*pe),pe)*pl;slabCoverage=max(max(head,stem),max(flag,pl));}
      if(K==15){vec2 u=uv-vec2(0.,.042);float e=length(u);cc=mix(cc,vec3(.012),bxE(e-.219,pe));cc=mix(cc,lt*.69+ll*.39*lA.z,bxE(abs(e-.202)-.018,pe));cc=mix(cc,lt,bxE(bxBox(u,vec2(.176,.019),.004),pe));cc=mix(cc,vec3(.009),bxE(bxBox(u,vec2(.079,.035),.004),pe));cc=mix(cc,ll,bxE(length(uv-vec2(.154,-.243))-.025,pe));}
#ifdef PHONE
        }
      }
#endif
      // (9 Dec, round 2) every machine has a strip of LEDs along the foot of its face: the mids fill it from the left like a meter, the hats
      // twinkle the rest (a new set every sixteenth)
      if(K!=11&&K!=14&&K!=1){vec2 lq=vec2((uv.x+dim.x-.06)/(2.*dim.x-.12),uv.y+dim.y-.042);float sg=floor(clamp(lq.x,0.,.999)*12.);
        float ln=bxE(abs(lq.y)-.016,pe)*step(abs(lq.x-.5),.5)*fc*mix(1.,bxE(abs(fract(lq.x*12.)-.5)-.3,pe*12.),1.-smoothstep(.5,1.,pe*36.));
        float tw=bxHT*step(.45,fract(sin(sg*12.9898+bxHS*78.233)*43758.5453)),ml=step(sg+.5,12.*bxMD),mh=step(11.5-sg,5.*bxHI);
        // (10 Dec) the highs light it from the right end inward in a cool white (a stereo strip: mids from the left, air from the right)
        cc=mix(cc,mix(vec3(.02,.022,.026)+ll*(.08+1.*ml+1.3*tw)+vec3(.35)*tw,mix(ll,vec3(.8,1.1,1.4),.6)*1.25,mh),ln);}
      cc+=ll*gl*.5*(1.-fc);
      {vec3 dl=abs(pp)-dim;cc=mix(cc,mix(BXK+ll*.6*bxKR,lt*.5+ll*(.08+.6*bxKR),(1.-smoothstep(.06,.16,dot(lb,vec3(.2126,.7152,.0722))))*(1.-.5*iW)),(.55+.45*iW)*(1.-smoothstep(px*.5,px*1.5,-max(min(dl.x,dl.y),min(max(dl.x,dl.y),dl.z)))));}
      float cv=clamp((t1-t)/max(px,.001),0.,1.);
      cv*=slabCoverage;res=vec4(cc*cv,cv+(1.-cv)*res.a);
    }
    // the amplifier's four valves stand above its chassis: glowing glass capsules
    if(K==2){float vi=clamp(floor(sq.x/.198+2.),0.,3.),vb=step(1.,abs(vi-1.5)),vx=sq.x-(vi-1.5)*.198,vt=.2+.06*vb;
      float dv=length(vec2(vx,max(abs(sq.y-.14-.5*(vt-.2))-(vt-.06)*.5,0.)))-.035-.012*vb,va=bxE(dv,px);
      vec3 vc=mix(vec3(.08,.1,.14),mix(vec3(1.,.4,.1),ll,.35)*(.5+dot(lA,1.-step(vec4(.5),abs(vec4(vi)-vec4(0.,1.,2.,3.))))*lB.w),exp(-abs(vx)*40.));
      res=mix(res,vec4(vc,1.),va*(1.-step(.99,res.a)));
    }
  }
#ifndef BX_LITE
  // (28 Nov) a tight early out before the full model: the ray must meet the kind's bounding box (case plus what stands proud of it:
  // valves, handle, platter and arm, a drawn-out record), so the empty corners of a tile and the space round a wide, low machine skip
  // the part loop. This is what keeps a wall of sixteen kinds of model inside the frame budget.
  vec3 cbh=dim+vec3(.025,.025,.1),cbc=vec3(0.);
  if(K==1){cbh=vec3(.5,.2,.35);cbc=vec3(0.,.05,0.);}
  if(K==2){cbh=vec3(.49,.27,.25);cbc=vec3(0.,.06,0.);}
  if(K==4){cbh=vec3(.51,.3,.17);cbc=vec3(0.,.055,0.);}
  if(K==11){cbh=vec3(.54,.27,.06);cbc=vec3(.08,0.,0.);}
  if(K==14){cbh=vec3(.3,.32,.14);}
  cbh+=px*2.;
  vec3 civ=1./bxSf(rd),cv0=(cbc-ro)*civ,cvk=cbh*abs(civ),clo=cv0-cvk,chi=cv0+cvk;
  float inBox=step(max(max(clo.x,clo.y),clo.z),min(min(chi.x,chi.y),chi.z));
  if(px<slabPx&&inBox>.5&&dot(sq,sq)<rb*rb){
    float iz=1./bxSf(rd).z;vec2 fr=(ro+rd*((dim.z-ro.z)*iz)).xy;
    // per-kind selectors: each kind computes only its own (the kind is the same across a tile, so the branch is coherent)
    float asd=mix(-1.,1.,step(0.,fr.x));mat3 UPM=mat3(1.,0.,0.,0.,0.,-1.,0.,1.,0.);mat3 WBM=UPM;mat2 wb=bxR2(.021*lB.x*cos(lA.x));WBM[1].yz=wb*WBM[1].yz;WBM[2].yz=wb*WBM[2].yz;
    float up=0.;float sdv=0.;float srad=0.;float sbk=0.;vec2 sce=vec2(0.);
    vec2 deck=vec2(0.);vec3 hub=vec3(0.);vec3 piv=vec3(0.);vec3 tip=vec3(0.);vec3 pt=vec3(0.);vec3 elb=vec3(0.);vec2 hd=vec2(0.);mat3 hax=mat3(1.);
    vec3 nk=vec3(0.);float aid=0.;float ax0=0.;float abg=0.;float aht=0.;float arad=0.;float afs=0.;
    float rrt=0.;vec2 rhub=vec2(0.);float rpk=0.;mat2 tn=mat2(1.);mat3 TNM=mat3(1.);
    vec3 bdv=vec3(0.);float bmy=0.;float kI=0.;
    vec2 mixTop=vec2(0.);float mixI=0.;float mixX=0.;float mixF=0.;float mixRow=0.;float mixMeter=0.;
    vec2 drTop=vec2(0.);vec2 drId=vec2(0.);vec2 drC=vec2(0.);float drPress=0.;float drI=0.;float drX=0.;float drDown=0.;
    vec2 syTop=vec2(0.);float syW=0.;float syX=0.;float syB=0.;float syBX=0.;float syD=0.;float syNote=0.;float syBD=0.;float syBlack=0.;vec4 syNotes=vec4(0.);vec4 syDepth=vec4(0.);float syPress=0.;float syBP=0.;float syCol=0.;float syRow=0.;float syWheel=0.;float sySl=0.;
    vec2 mdTop=vec2(0.);float mdI=0.;float mdX=0.;float mdRow=0.;float mdP=0.;float mdT=0.;float mdJ=0.;float mdHalf=0.;vec3 mdC0=vec3(0.);vec3 mdE0=vec3(0.);vec3 mdC1=vec3(0.);vec3 mdE1=vec3(0.);vec3 mdC2=vec3(0.);vec3 mdE2=vec3(0.);vec3 mdC3=vec3(0.);vec3 mdE3=vec3(0.);
    vec2 smTop=vec2(0.);vec2 smId=vec2(0.);vec2 smPad=vec2(0.);float smPow=0.;float smBit=0.;vec2 smHub=vec2(0.);vec2 smCup=vec2(0.);
    float ctRight=0.;float ctSide=0.;vec2 ctH=vec2(0.);float ctPack=0.;
    mat2 foRot=mat2(1.);vec2 foSleeve=vec2(0.);vec2 foDisc=vec2(0.);
    vec2 scTop=vec2(0.);float scI=0.;float scX=0.;
    float vuX=0.;float vuNeedle=0.;
    float noLift=0.;vec3 noLeft=vec3(0.);vec3 noRight=vec3(0.);vec3 noL=vec3(0.);vec3 noR=vec3(0.);
    vec2 coHub=vec2(0.);vec2 coHorn=vec2(0.);float coBack=0.;float coA=0.;vec2 coRay=vec2(0.);float coFin=0.;
#ifdef PHONE
      // Skip unrelated poses in groups of four machine kinds.
    // Keep the tone arm, note stems and monitor in the original arithmetic order.
    // The remaining poses are evaluated in the individual model branches below.
      if(K<8){
        if(K<4){
#endif
    if(K==0){up=step(.128,fr.y);sdv=mix(lA.x,lA.y,up);srad=mix(.214,.1,up);sbk=mix(.072,.113,up)+sdv*mix(.076,.033,up);sce=mix(vec2(0.,-.093),vec2(-.071,.228),up);}
    if(K==1){deck=(ro+rd*((.1-ro.y)/bxSf(rd).y)).xz;hub=vec3(-.102,0.,-.011);piv=vec3(.309,.162,-.2);tip=vec3(.309-.443*sin(.365+.51*lA.y),.151+.072*lA.z,-.2+.442*cos(.365+.51*lA.y));pt=normalize(tip-piv);elb=mix(piv,tip,.71)+vec3(.031,.018,.014);hd=normalize(pt.xz);hax=mat3(vec3(hd.y,0.,-hd.x),vec3(0.,1.,0.),vec3(hd.x,0.,hd.y));}
    if(K==2){nk=ro+rd*((.064-ro.z)*iz);aid=clamp(floor(nk.x/.198+2.),0.,3.);ax0=(aid-1.5)*.198;abg=step(1.,abs(aid-1.5));aht=.125+.056*abg;arad=.039+.015*abg;afs=mix(-1.,1.,step(ax0,nk.x));}
    if(K==3){rrt=step(0.,fr.x);rhub=vec2(asd*.203,.212);rpk=sqrt(mix(.075*.075,.16*.16,mix(1.-lA.z,lA.z,rrt)));tn=bxR2(mix(lA.x,lA.y,rrt));TNM=mat3(vec3(tn[0],0.),vec3(tn[1],0.),vec3(0.,0.,1.));}
#ifdef PHONE
        }else{
#endif
    if(K==4){bdv=vec3(asd*.302,-.051,.116);bmy=ro.y-rd.y*ro.z*iz;kI=clamp(floor((ro.x+rd.x*(.142-ro.z)*iz)/.037+3.),0.,5.);}
    if(K==5){mixTop=ro.xy+rd.xy*((.075-ro.z)*iz);mixI=clamp(floor((mixTop.x+.348)/.063+.5),0.,7.);mixX=-.348+.063*mixI;mixF=-.145+.135*clamp(.21+.53*lA.x+.25*sin(lA.y+mixI*1.57),0.,1.);mixRow=clamp(floor((mixTop.y-.059)/.052+.5),0.,2.);mixMeter=mix(.206,.324,step(.265,mixTop.x));}
    if(K==6){drTop=ro.xy+rd.xy*((.069-ro.z)*iz);drId=clamp(floor((drTop-vec2(-.269,-.025))/vec2(.103,.094)+.5),vec2(0),vec2(3,1));drC=vec2(-.269,-.025)+drId*vec2(.103,.094);drPress=lA.z*exp(-4.*abs(lA.y-drId.x-4.*drId.y));drI=clamp(floor((drTop.x+.344)/.0455+.5),0.,15.);drX=-.344+.0455*drI;drDown=exp(-3.4*abs(drI-lA.x));}
    if(K==7){syTop=ro.xy+rd.xy*((.065-ro.z)*iz);syW=clamp(floor((syTop.x+.327)/.035),0.,20.);syX=-.3095+.035*syW;syB=clamp(floor((syTop.x+.327)/.035-.5),0.,19.);syBX=-.292+.035*syB;syD=mod(syW,7.);syNote=12.*floor(syW/7.)+2.*syD-step(3.,syD);syBD=mod(syB,7.);syBlack=12.*floor(syB/7.)+2.*syBD-step(3.,syBD)+1.;syNotes=floor(lA);syDepth=clamp(fract(lA)/.49,0.,1.);syPress=clamp(dot(syDepth,1.-step(vec4(.51),abs(syNotes-syNote))),0.,1.);syBP=clamp(dot(syDepth,1.-step(vec4(.51),abs(syNotes-syBlack))),0.,1.);syCol=clamp(floor((syTop.x+.341)/.048+.5),0.,7.);syRow=step(.103,syTop.y);syWheel=step(-.374,syTop.x);sySl=clamp(floor((syTop.x-.068)/.020+.5),0.,3.);}
#ifdef PHONE
        }
      }else{
        if(K<12){
#endif
    if(K==8){mdTop=ro.xy+rd.xy*((.073-ro.z)*iz);mdI=clamp(floor((mdTop.x+.326)/.107+.5),0.,6.);mdX=0.;mdRow=step(.080,mdTop.y);mdP=floor(lA.w);mdT=smoothstep(.18,.86,fract(lA.w));mdJ=clamp(floor((mdTop.y+.109)/.060+.5),0.,2.);mdI=clamp(mdI-step(mdTop.x,(-.389+.1112*(mdI)+.023*sin(1.79*(mdI))))+step((-.389+.1112*(mdI+1.)+.023*sin(1.79*(mdI+1.))),mdTop.x),0.,6.);mdX=(.5*((-.389+.1112*(mdI)+.023*sin(1.79*(mdI)))+(-.389+.1112*((mdI+1.))+.023*sin(1.79*((mdI+1.))))));mdHalf=.5*((-.389+.1112*(mdI+1.)+.023*sin(1.79*(mdI+1.)))-(-.389+.1112*(mdI)+.023*sin(1.79*(mdI))))-.0022;mdC0=vec3((.5*((-.389+.1112*(0.)+.023*sin(1.79*(0.)))+(-.389+.1112*((0.+1.))+.023*sin(1.79*((0.+1.)))))),.011,.086);mdE0=vec3(mix((.5*((-.389+.1112*(4.+floor(2.99*fract((mod(mdP+0.,7.)+.5)*.382)))+.023*sin(1.79*(4.+floor(2.99*fract((mod(mdP+0.,7.)+.5)*.382)))))+(-.389+.1112*((4.+floor(2.99*fract((mod(mdP+0.,7.)+.5)*.382))+1.))+.023*sin(1.79*((4.+floor(2.99*fract((mod(mdP+0.,7.)+.5)*.382))+1.)))))),(.5*((-.389+.1112*(4.+floor(2.99*fract((mod(mdP+1.+0.,7.)+.5)*.382)))+.023*sin(1.79*(4.+floor(2.99*fract((mod(mdP+1.+0.,7.)+.5)*.382)))))+(-.389+.1112*((4.+floor(2.99*fract((mod(mdP+1.+0.,7.)+.5)*.382))+1.))+.023*sin(1.79*((4.+floor(2.99*fract((mod(mdP+1.+0.,7.)+.5)*.382))+1.)))))),mdT),-.109,.086+.027*sin(3.14159*mdT));mdC1=vec3((.5*((-.389+.1112*(2.)+.023*sin(1.79*(2.)))+(-.389+.1112*((2.+1.))+.023*sin(1.79*((2.+1.)))))),-.049,.086);mdE1=vec3(mix((.5*((-.389+.1112*(4.+floor(2.99*fract((mod(mdP+1.,7.)+.5)*.382)))+.023*sin(1.79*(4.+floor(2.99*fract((mod(mdP+1.,7.)+.5)*.382)))))+(-.389+.1112*((4.+floor(2.99*fract((mod(mdP+1.,7.)+.5)*.382))+1.))+.023*sin(1.79*((4.+floor(2.99*fract((mod(mdP+1.,7.)+.5)*.382))+1.)))))),(.5*((-.389+.1112*(4.+floor(2.99*fract((mod(mdP+1.+1.,7.)+.5)*.382)))+.023*sin(1.79*(4.+floor(2.99*fract((mod(mdP+1.+1.,7.)+.5)*.382)))))+(-.389+.1112*((4.+floor(2.99*fract((mod(mdP+1.+1.,7.)+.5)*.382))+1.))+.023*sin(1.79*((4.+floor(2.99*fract((mod(mdP+1.+1.,7.)+.5)*.382))+1.)))))),mdT),.011,.086+.027*sin(3.14159*mdT));mdC2=vec3((.5*((-.389+.1112*(4.)+.023*sin(1.79*(4.)))+(-.389+.1112*((4.+1.))+.023*sin(1.79*((4.+1.)))))),.011,.086);mdE2=vec3(mix((.5*((-.389+.1112*(0.+floor(2.99*fract((mod(mdP+2.,7.)+.5)*.382)))+.023*sin(1.79*(0.+floor(2.99*fract((mod(mdP+2.,7.)+.5)*.382)))))+(-.389+.1112*((0.+floor(2.99*fract((mod(mdP+2.,7.)+.5)*.382))+1.))+.023*sin(1.79*((0.+floor(2.99*fract((mod(mdP+2.,7.)+.5)*.382))+1.)))))),(.5*((-.389+.1112*(0.+floor(2.99*fract((mod(mdP+1.+2.,7.)+.5)*.382)))+.023*sin(1.79*(0.+floor(2.99*fract((mod(mdP+1.+2.,7.)+.5)*.382)))))+(-.389+.1112*((0.+floor(2.99*fract((mod(mdP+1.+2.,7.)+.5)*.382))+1.))+.023*sin(1.79*((0.+floor(2.99*fract((mod(mdP+1.+2.,7.)+.5)*.382))+1.)))))),mdT),-.109,.086+.027*sin(3.14159*mdT));mdC3=vec3((.5*((-.389+.1112*(6.)+.023*sin(1.79*(6.)))+(-.389+.1112*((6.+1.))+.023*sin(1.79*((6.+1.)))))),-.049,.086);mdE3=vec3(mix((.5*((-.389+.1112*(0.+floor(2.99*fract((mod(mdP+3.,7.)+.5)*.382)))+.023*sin(1.79*(0.+floor(2.99*fract((mod(mdP+3.,7.)+.5)*.382)))))+(-.389+.1112*((0.+floor(2.99*fract((mod(mdP+3.,7.)+.5)*.382))+1.))+.023*sin(1.79*((0.+floor(2.99*fract((mod(mdP+3.,7.)+.5)*.382))+1.)))))),(.5*((-.389+.1112*(0.+floor(2.99*fract((mod(mdP+1.+3.,7.)+.5)*.382)))+.023*sin(1.79*(0.+floor(2.99*fract((mod(mdP+1.+3.,7.)+.5)*.382)))))+(-.389+.1112*((0.+floor(2.99*fract((mod(mdP+1.+3.,7.)+.5)*.382))+1.))+.023*sin(1.79*((0.+floor(2.99*fract((mod(mdP+1.+3.,7.)+.5)*.382))+1.)))))),mdT),-.049,.086+.027*sin(3.14159*mdT));}
    if(K==9){smTop=ro.xy+rd.xy*((.066-ro.z)*iz);smId=clamp(floor((smTop-vec2(-.281,-.164))/vec2(.069,.052)+.5),vec2(0.),vec2(3.));smPad=vec2(-.281,-.164)+smId*vec2(.069,.052);smPow=exp2(smId.x+4.*smId.y);smBit=mix(mod(floor(floor(lB.z)/smPow),2.),mod(floor(lB.y/smPow),2.),clamp(lB.w,0.,1.));smHub=vec2(.195,-.013);smCup=smHub+bxR2(lB.x)*vec2(.086,0.);}
    if(K==10){ctRight=step(0.,fr.x);ctSide=2.*ctRight-1.;ctH=vec2(.153*ctSide,.003);ctPack=sqrt(mix(.060*.060,.110*.110,mix(1.-lA.y,lA.y,ctRight)));}
    if(K==11){foRot=bxR2(-.155);foSleeve=foRot*vec2(-.069-.061*lA.x,0.);foDisc=foSleeve+foRot*vec2(.155+.140*lA.x,.006);}
#ifdef PHONE
        }else{
#endif
    if(K==12){scTop=ro.xy+rd.xy*((.090-ro.z)*iz);scI=clamp(floor((scTop.x+.251)/.088+.5),0.,5.);scX=-.251+.088*scI;}
    if(K==13){vuX=mix(-.156,.156,step(0.,fr.x));vuNeedle=mix(-.80,.80,mix(lA.x,lA.y,step(0.,fr.x)));}
    if(K==14){noLift=.060*lA.x;noLeft=vec3(-.141,-.122+noLift,0.);noRight=vec3(.093,-.082+noLift,0.);noL=vec3(-.083,.146+noLift,0.);noR=vec3(.152,.207+noLift,0.);}
    if(K==15){coHub=vec2(0.,.043);coHorn=vec2(.010,.053);coBack=.021+.055*lA.x;coA=floor(bxAg(fr-coHub)/.785398+.5)*.785398;coRay=vec2(cos(coA),sin(coA));coFin=clamp(floor((ro.y+rd.y*((.153-ro.z)*iz)-coHorn.y)/.009+.5),-1.,1.);}
#ifdef PHONE
        }
      }
#endif
    float jacketShadow=1.;
    BxHit h=BxHit(100.,0.,1.,vec3(0.),vec3(0.,0.,1.),0);
#ifdef PHONE
    // Build only this machine once. Each part writes two constant slots, so the
    // ray loop below has no 16-way model dispatch or per-part selection ladder.
    // BX_P(slot, material, primitive, axes, centre, half-size, taper).
    // Sizes.w packs 9 material bits, 4 primitive bits and the axes (exact in highp).
    // Rods and straps store their endpoint instead of half-size. Centre.w carries
    // rod radius, key or spindle angle, or the ordinary taper.
    vec4 centres[14],sizes[14];
    // Test the ray at the centre plane against the box plus the possible
    // drift across half its depth. The margin covers AA and rounding.
    // Keep the remaining complex axes unconditionally, including cable shadows.
    int mask=0;
    vec2 slope=rd.xy*iz,crossPt=ro.xy-slope*ro.z;float foot=.004+px*1.7;
#define BX_P(I,M,T,A,C,B,W) centres[I]=vec4(C,W);sizes[I]=vec4(B,float(M+(T+A*16)*512))
    // Supply coordinates for unused slots, whose bits are masked out below.
#define BX_EMPTY(I) centres[I]=sizes[I]=vec4(0.)
#define BX_KEEP(I,C,B) mask|=(1<<(I))*int(bxMay(C,B,crossPt,slope,foot))
    // Mark ordinary boxes here and do the same ray test once per slot, below.
    int ordinary=0;
#define BX_TEST(I,M,T,A,C,B,W) BX_P(I,M,T,A,C,B,W);ordinary|=1<<(I)
#define BX_UP(I,M,T,A,C,B,W) BX_P(I,M,T,A,C,B,W);BX_KEEP(I,C,(B).xzy)
#define BX_TURN(I,M,T,A,C,B,W) BX_P(I,M,T,A,C,B,W);BX_KEEP(I,C,vec3(vec2(length((B).xy)),(B).z))
#define BX_ROD(I,M,T,A,C,B,W) BX_P(I,M,T,A,C,B,W);BX_KEEP(I,((C)+(B))*.5,abs((C)-(B))*.5+(W))
    // The headshell rotates in xz. Keys pivot about the back edge by at most
    // .19 radians. Allow for the full key length in z and the thickness in y.
#define BX_HEAD(I,M,T,A,C,B,W) BX_P(I,M,T,A,C,B,W);BX_KEEP(I,C,vec3(length((B).xz),(B).y,length((B).xz)))
#define BX_KEY(I,M,T,A,C,B,W) BX_P(I,M,T,A,C,B,W);BX_KEEP(I,C,(B)+vec3(0.,.19*(B).z,.38*(B).y))
#define BX_ALWAYS(I,M,T,A,C,B,W) BX_P(I,M,T,A,C,B,W);mask|=1<<(I)
    // A cone may flare past its front plane by pad times its slope. The
    // steepest (boombox) is .77*.131/.018 < 5.61, so 4 pixels covers
    // the radial pad plus the flare (.52 * (1 + 5.61)), even on a close-up.
#define BX_CONE(I,M,T,A,C,B,W) BX_P(I,M,T,A,C,B,W);mask|=(1<<(I))*int(bxMay(C,B,crossPt,slope,.004+4.*px))
    if(K<8){
      if(K<4){
        if(K<2){
          if(K<1){
            // 0 LOUDSPEAKER: three-way, woofer and midrange cones, silk dome, reflex port, level window and knob
            BX_TEST(0,1,0,0,vec3(0.),vec3(.28,.475,.152),1.);
            BX_TEST(1,2,0,0,vec3(0.,0.,.154),vec3(.265,.457,.007),1.);
            BX_TEST(2,7,1,0,vec3(sce,.177),vec3(srad,srad,.015),1.);
            BX_CONE(3,8,3,0,vec3(sce,(.19+sbk)*.5),vec3(srad*.946,srad*.946,(.19-sbk)*.5),.235);
            {float r=srad*(.278+.046*sdv);BX_TEST(4,9,2,0,vec3(sce,sbk+.009),vec3(r,r,srad*.181),1.);}
            BX_CONE(5,10,3,0,vec3(-.116,-.393,.09),vec3(.054,.054,.081),.5);
            BX_TEST(6,11,1,0,vec3(.109,.333,.172),vec3(.049,.049,.011),1.);
            BX_TEST(7,12,2,0,vec3(.109,.333,.181+.008*lA.z),vec3(.038,.038,.019),1.);
            BX_TEST(8,13,1,0,vec3(.164,-.386,.181),vec3(.026,.026,.016),1.);
            BX_TEST(9,14,0,0,vec3(.031,-.388,.164),vec3(.062,.017,.008),1.);
            BX_TEST(10,3,0,0,vec3(asd*.177,-.48,0.),vec3(.056,.016,.102),1.);
            BX_EMPTY(11); BX_EMPTY(12); BX_EMPTY(13);
          }else{
            // 1 TURNTABLE: plinth, strobe platter, record, tone arm with headshell and stylus, start key, pitch knob (no dust cover)
            BX_TEST(0,21,0,0,vec3(0.,-.011,0.),vec3(.49,.072,.342),1.);
            BX_TEST(1,22,0,0,vec3(0.,.06,0.),vec3(.473,.007,.326),1.);
            BX_UP(2,25,1,1,hub+vec3(0.,.096,0.),vec3(.306,.306,.028),1.);
            BX_ALWAYS(3,26,1,5,hub+vec3(0.,.127,0.),vec3(.295,.295,.0035),1.);
            BX_UP(4,27,1,1,hub+vec3(0.,.138,0.),vec3(.008,.008,.011),1.);
            BX_UP(5,28,1,1,vec3(piv.x,.109,piv.z),vec3(.046,.046,.043),1.);
            BX_ROD(6,29,0,2,piv-pt*.098,piv-pt*.043,.035);
            BX_ROD(7,30,0,2,piv-pt*.052,elb,.008);
            BX_ROD(8,30,0,2,elb,tip+vec3(0.,.012,0.),.006);
            BX_HEAD(9,31,0,3,tip+vec3(0.,.001,0.),vec3(.016,.012,.036),1.);
            if(deck.x>.17){BX_UP(10,32,1,1,vec3(.355,.084,.223),vec3(.039,.039,.021),1.);}else{BX_TEST(10,33,0,0,vec3(-.394,.082,.249),vec3(.043,.018,.022),1.);}
            BX_UP(11,23,1,1,vec3(sign(deck.x)*.366,-.093,sign(deck.y)*.235),vec3(.041,.041,.016),1.);
            BX_HEAD(12,35,0,3,tip+vec3(0.,-.013,.003),vec3(.011,.006,.019),1.);
            BX_ROD(13,36,0,2,tip+vec3(.003,-.014,.01),tip+vec3(-.002,-.021,-.001),.0015);
          }
        }else{
          if(K<3){
            // 2 VALVE AMPLIFIER: chassis, two transformer cans, four valves on sockets (fins, filament coil, wire), twin meters, volume knob, switch
            BX_TEST(0,41,0,0,vec3(0.,-.08,0.),vec3(.48,.128,.227),1.);
            BX_TEST(1,42,0,0,vec3(0.,-.083,.225),vec3(.467,.11,.008),1.);
            BX_TEST(2,45,0,0,vec3(asd*.211,.145,-.112),vec3(.155,.098,.077),1.);
            BX_TEST(3,46,0,0,vec3(asd*.211,.061,-.112),vec3(.168,.018,.09),1.);
            BX_UP(4,47,1,1,vec3(ax0,.072,.064),vec3(arad*1.12,arad*1.12,.021),1.);
            BX_TEST(5,48,0,0,vec3(ax0+afs*arad*.49,.092+aht*.43,.064),vec3(arad*.25,aht*.4,arad*.49),1.);
            BX_UP(6,49,1,1,vec3(ax0,.096+aht*.43,.064),vec3(arad*.24,arad*.24,aht*.42),1.);
            BX_UP(7,50,1,1,vec3(ax0,.102+step(.14,nk.y)*aht*.76,.064),vec3(arad*.77,arad*.77,.0036),1.);
            BX_TEST(8,51,0,0,vec3(mix(-.319,-.122,step(-.22,fr.x)),-.072,.237),vec3(.084,.068,.014),1.);
            BX_TEST(9,52,1,0,vec3(.292,-.083,.255),vec3(.078,.078,.037),1.);
            BX_ROD(10,53,0,2,vec3(.079,-.096,.244),vec3(.079,-.121+.059*lB.w,.294),.008);
            BX_TEST(11,54,1,0,vec3(.079,-.096,.238),vec3(.021,.021,.009),1.);
            BX_TEST(12,43,0,0,vec3(asd*.334,-.218,.014),vec3(.061,.014,.119),1.);
            BX_ROD(13,55,0,2,vec3(ax0+afs*.01,.097,.064+arad*.21),vec3(ax0+afs*.005,.099+aht*.8,.064+arad*.27),.0021);
          }else{
            // 3 REEL-TO-REEL: case, faceplate, two reels with tape packs, meters, tape guides, counter, transport lever, knobs
            BX_TEST(0,61,0,0,vec3(0.),vec3(.433,.441,.095),1.);
            BX_TEST(1,62,0,0,vec3(0.,0.,.095),vec3(.417,.428,.006),1.);
            if(fr.y>-.01){BX_TEST(2,65,1,0,vec3(rhub,.113),vec3(.185,.185,.008),1.);}else{BX_TEST(2,63,0,0,vec3(asd*.292,-.45,.006),vec3(.068,.012,.073),1.);}
            if(fr.y>0.){BX_TEST(3,66,1,0,vec3(rhub,.128),vec3(rpk,rpk,.013),1.);}else{BX_TEST(3,70,1,0,vec3(asd*.204,-.224,.116),vec3(.097,.097,.015),1.);}
            if(fr.y>.009){BX_TEST(4,68,1,4,vec3(rhub,.149),vec3(.183,.183,.004),1.);}else{BX_TEST(4,69,1,0,vec3(asd*.279,-.029,.139),vec3(.023,.023,.024),1.);}
            if(fr.y>0.){BX_TEST(5,71,1,0,vec3(rhub,.16),vec3(.042,.042,.013),1.);}else{BX_TEST(5,72,0,0,vec3(0.,-.069,.127),vec3(.104,.046,.03),1.);}
            BX_TEST(6,73,0,0,vec3(asd*.058,-.364,.128+.014*lA.w),vec3(.043,.019,.026),1.);
            BX_TEST(7,74,1,0,vec3(asd*.348,-.363,.126),vec3(.033,.033,.023),1.);
            BX_TEST(8,69,1,0,vec3(asd*.13,-.08,.134),vec3(.014,.014,.021),1.);
            BX_EMPTY(9); BX_EMPTY(10); BX_EMPTY(11); BX_EMPTY(12); BX_EMPTY(13);
          }
        }
      }else{
        if(K<6){
          if(K<5){
            // 4 BOOMBOX: case, handle on two posts, aerial, twin woofers with dust caps, tape door with reels, tuner, knobs, keys, meters
            BX_TEST(0,81,0,0,vec3(0.,-.015,0.),vec3(.49,.204,.108),1.);
            BX_TEST(1,82,0,0,vec3(0.,-.016,.106),vec3(.477,.19,.006),1.);
            if(bmy>0.){BX_ROD(2,84,0,2,vec3(asd*.286,.18,-.036),vec3(asd*.286,.214,-.127),.015);}else{BX_TEST(2,83,0,0,vec3(asd*.347,-.226,.008),vec3(.058,.013,.084),1.);}
            BX_TEST(3,85,0,0,vec3(0.,.214,-.127),vec3(.298,.017,.017),1.);
            BX_ROD(4,86,0,2,vec3(-.423,.176,-.077),vec3(-.081,.347,-.076),.0044);
            if(abs(fr.x)<.15){BX_TEST(5,90,0,0,vec3(0.,-.055,.122),vec3(.141,.096,.012),1.);}else{BX_TEST(5,87,1,0,bdv,vec3(.139,.139,.006),1.);}
            if(abs(fr.x)<.135){BX_TEST(6,95,1,0,vec3(asd*.063,-.042,.136),vec3(.028,.028,.0017),1.);}else{BX_CONE(6,88,3,0,bdv+vec3(0.,0.,.018+.004*lA.x),vec3(.131,.131,.019-.01*lA.x),.23);}
            if(abs(fr.x)<.19){BX_TEST(7,94,0,0,vec3(asd*.078,.054,.118),vec3(.063,.012,.004),1.);}else{BX_TEST(7,89,2,0,bdv+vec3(0.,0.,.013+.02*lA.x),vec3(.042,.042,.017),1.);}
            BX_TEST(8,91,0,0,vec3(0.,.126,.118),vec3(.451,.034,.008),1.);
            if(fr.y>-.06){BX_TEST(9,92,1,0,vec3(asd*.207,.053,.13),vec3(.025,.025,.015),1.);}else{BX_TEST(9,93,0,0,vec3((kI-2.5)*.037,-.174,.129-.012*lB.w*step(abs(lA.z-kI),.5)),vec3(.0168,.013,.014),1.);}
            BX_EMPTY(10); BX_EMPTY(11); BX_EMPTY(12); BX_EMPTY(13);
          }else{
            // 5 M1X · eight-channel desk
            BX_TEST(0,101,4,0,vec3(0.),dim,.15);
            BX_TEST(1,102,0,0,vec3(0,0,.052),vec3(.399,.199,.0045),1.);
            BX_TEST(2,104,0,0,vec3(asd*.399,0,.019),vec3(.014,.215,.047),1.);
            BX_TEST(3,105,0,0,vec3(mixX,mixF,.071),vec3(.023,.013,.010),1.);
            BX_TEST(4,106,1,0,vec3(mixX,.059+.052*mixRow,.072),vec3(.018,.018,.014),1.);
            BX_TEST(5,107,0,0,vec3(mixMeter,.116,.067),vec3(.054,.055,.010),1.);
            BX_TEST(6,108,0,0,vec3(.266,-.15+.15*lB.y,.073),vec3(.052,.015,.013),1.);
            BX_TEST(7,103,0,0,vec3(asd*.324,-.197,-.043),vec3(.052,.021,.019),1.);
            BX_EMPTY(8); BX_EMPTY(9); BX_EMPTY(10); BX_EMPTY(11); BX_EMPTY(12); BX_EMPTY(13);
          }
        }else{
          if(K<7){
            // 6 DR4M · pressure sequencer
            BX_TEST(0,121,4,0,vec3(0.),dim,.13);
            BX_TEST(1,122,0,0,vec3(0,0,.049),vec3(.395,.192,.004),1.);
            BX_TEST(2,124,5,0,vec3(drC,.071-.018*drPress),vec3(.044,.038,.018),.009);
            BX_TEST(3,125,5,0,vec3(drX,-.142,.064-.010*drDown),vec3(.017,.020,.009),.004);
            BX_TEST(4,126,0,0,vec3(.222,.072,.058),vec3(.111,.064,.007),1.);
            BX_TEST(5,127,1,0,vec3(.231,-.048,.068),vec3(.034,.034,.018),1.);
            BX_TEST(6,123,0,0,vec3(asd*.342,-.184,-.050),vec3(.047,.017,.012),1.);
            BX_EMPTY(7); BX_EMPTY(8); BX_EMPTY(9); BX_EMPTY(10); BX_EMPTY(11); BX_EMPTY(12); BX_EMPTY(13);
          }else{
            // 7 SYNTH · three-octave keyboard
            BX_TEST(0,141,4,0,vec3(0.),dim,.12);
            BX_TEST(1,142,0,0,vec3(0,.083,.047),vec3(.412,.074,.005),1.);
            BX_TEST(2,144,0,0,vec3(.039,-.074,.045),vec3(.373,.080,.005),1.);
            BX_KEY(3,145,5,7,vec3(syX,-.069,.063),vec3(.0166,.073,.012),.155*syPress);
            if(abs(syBD-2.)>.4&&abs(syBD-6.)>.4){BX_KEY(4,146,5,7,vec3(syBX,-.030,.080),vec3(.0104,.042,.016),.19*syBP);}else{BX_EMPTY(4);}
            BX_TEST(5,147,1,0,vec3(-.341+.048*syCol,.074+.058*syRow,.068),vec3(.016,.016,.012),1.);
            BX_TEST(6,148,0,0,vec3(.268,.089,.057),vec3(.121,.051,.005),1.);
            BX_TEST(7,149,2,0,vec3(mix(-.395,-.355,syWheel),-.074,.058),vec3(.013,.050,.044),1.);
            BX_TEST(8,143,0,0,vec3(asd*.362,-.135,-.049),vec3(.043,.020,.013),1.);
            BX_TEST(9,150,0,0,vec3(.068+.020*sySl,.099+.028*sin(lB.y+sySl),.058),vec3(.007,.005,.004),1.);
            BX_EMPTY(10); BX_EMPTY(11); BX_EMPTY(12); BX_EMPTY(13);
          }
        }
      }
    }else{
      if(K<12){
        if(K<10){
          if(K<9){
            // 8 M0DULAR · seven-module patch rack
            BX_TEST(0,161,0,0,vec3(0.),dim,1.);
            BX_TEST(1,164,0,0,vec3(0.,sign(fr.y)*.192,.051),vec3(.405,.013,.015),1.);
            BX_TEST(2,162,0,0,vec3(mdX,0.,.049),vec3(mdHalf,.178,.005),1.);
            if(mdRow<.5||mod(mdI,3.)<1.5){BX_TEST(3,165,1,0,vec3(mdX+.011*mdRow,.050+.066*mdRow,.070),vec3(.019+.005*mdRow,.019,.014),1.);}else{BX_EMPTY(3);}
            BX_TEST(4,166,1,0,vec3(mdX,-.109+.060*mdJ,.064),vec3(.014,.014,.009),1.);
            BX_ALWAYS(5,168,6,6,mdC0,mdE0,.046+.011*sin(lA.z+0.));
            BX_ALWAYS(6,169,6,6,mdC1,mdE1,.046+.011*sin(lA.z+1.));
            BX_ALWAYS(7,170,6,6,mdE2,mdC2,.046+.011*sin(lA.z+2.));
            BX_ALWAYS(8,171,6,6,mdE3,mdC3,.046+.011*sin(lA.z+3.));
            BX_TEST(9,172,1,0,(abs(fr.x-mdC0.x)<abs(fr.x-mdE0.x)?mdC0:mdE0)-vec3(0.,0.,.006),vec3(.0105,.0105,.0125),1.);
            BX_TEST(10,172,1,0,(abs(fr.x-mdC1.x)<abs(fr.x-mdE1.x)?mdC1:mdE1)-vec3(0.,0.,.006),vec3(.0105,.0105,.0125),1.);
            BX_TEST(11,172,1,0,(abs(fr.x-mdC2.x)<abs(fr.x-mdE2.x)?mdC2:mdE2)-vec3(0.,0.,.006),vec3(.0105,.0105,.0125),1.);
            BX_TEST(12,172,1,0,(abs(fr.x-mdC3.x)<abs(fr.x-mdE3.x)?mdC3:mdE3)-vec3(0.,0.,.006),vec3(.0105,.0105,.0125),1.);
            if(mod(mdI,3.)>1.5){BX_TEST(13,173,0,0,vec3(mdX,.117,.058),vec3(mdHalf*.83,.030,.004),1.);}else{BX_EMPTY(13);}
          }else{
            // 9 S4MPL · flywheel sampler
            BX_TEST(0,181,4,0,vec3(0.),dim,.13);
            BX_TEST(1,182,0,0,vec3(0,0,.048),vec3(.390,.220,.005),1.);
            BX_TEST(2,184,1,0,vec3(smHub,.058),vec3(.142,.142,.007),1.);
            BX_TEST(3,185,1,8,vec3(smHub,.075),vec3(.127,.127,.014),lB.x);
            BX_CONE(4,186,3,0,vec3(smCup,.081),vec3(.024,.024,.007),.64);
            BX_TEST(5,187,0,0,vec3(-.151,.131,.060),vec3(.193,.068,.007),1.);
            BX_TEST(6,188,5,0,vec3(smPad,.071-.011*smBit),vec3(.027,.021,.011),.005);
            BX_TEST(7,189,1,0,vec3(.330,.164,.069),vec3(.030,.030,.015),1.);
            BX_TEST(8,190,0,0,vec3(.195,-.180,.055),vec3(.122,.014,.006),1.);
            BX_TEST(9,183,0,0,vec3(asd*.321,-.192,-.047),vec3(.042,.019,.016),1.);
            BX_EMPTY(10); BX_EMPTY(11); BX_EMPTY(12); BX_EMPTY(13);
          }
        }else{
          if(K<11){
            // 10 C60 · open-window cassette
            BX_TEST(0,201,5,0,vec3(0.),dim,.020);
            BX_TEST(1,202,5,0,vec3(0,0,.032),vec3(.371,.225,.004),.016);
            BX_TEST(2,204,0,0,vec3(0.,.003,-.020),vec3(.306,.106,.004),1.);
            BX_TEST(3,205,1,0,vec3(ctH,-.007),vec3(ctPack,ctPack,.010),1.);
            BX_TEST(4,206,1,8,vec3(-.153,.003,.007),vec3(.042,.042,.016),1.);
            BX_TEST(5,206,1,8,vec3(.153,.003,.007),vec3(.042,.042,.016),1.);
            BX_TEST(6,207,7,0,vec3(0.,-.176,.038),vec3(.235,.054,.009),.42);
            BX_CONE(7,208,3,0,vec3(ctSide*.202,-.202,.030),vec3(.016,.016,.011),.71);
            BX_TEST(8,209,5,0,vec3(0.,.149,.038),vec3(.305,.039,.0025),.013);
            BX_TEST(9,210,1,0,vec3(ctSide*.276,-.059,.000),vec3(.013,.013,.012),1.);
            BX_CONE(10,208,3,0,vec3(ctSide*.123,-.191,.010),vec3(.0098,.0098,.018),.60);
            BX_ROD(11,211,0,2,vec3(ctSide*.076,-.062,-.013),vec3(ctSide*.044,-.047,-.008),.0022);
            BX_TEST(12,211,0,0,vec3(0.,-.047,-.008),vec3(.045,.0022,.0022),1.);
            BX_TEST(13,212,0,0,vec3(0.,-.051,-.005),vec3(.018,.005,.004),1.);
          }else{
            // 11 FOLIO · record and foil sleeve
            BX_TURN(0,221,0,8,vec3(foSleeve,-.015),vec3(.236,.236,.007),-.155);
            BX_TURN(1,222,0,8,vec3(foSleeve,.014),vec3(.236,.236,.0037),-.155);
            BX_TEST(2,224,1,8,vec3(foDisc,0.),vec3(.224,.224,.004),lA.y);
            BX_TEST(3,225,1,8,vec3(foDisc,.005),vec3(.069,.069,.0018),lA.y);
            BX_TURN(4,226,0,8,vec3(foSleeve+foRot*vec2(-.230,0.),0.),vec3(.005,.234,.015),-.155);
            BX_TURN(5,226,0,8,vec3(foSleeve+foRot*vec2(0.,sign(fr.y)*.231),0.),vec3(.232,.004,.016),-.155);
            BX_TURN(6,227,0,8,vec3(foSleeve+foRot*vec2(.007,0.),.010),vec3(.232,.226,.0016),-.155);
            BX_EMPTY(7); BX_EMPTY(8); BX_EMPTY(9); BX_EMPTY(10); BX_EMPTY(11); BX_EMPTY(12); BX_EMPTY(13);
          }
        }
      }else{
        if(K<14){
          if(K<13){
            // 12 SCAN · six-program display deck
            BX_TEST(0,241,0,0,vec3(0.),dim,1.);
            BX_TEST(1,242,0,0,vec3(0,0,.065),vec3(.411,.149,.004),1.);
            BX_TEST(2,244,5,0,vec3(0.,.037,.077),vec3(.333,.095,.004),.011);
            BX_TEST(3,245,1,0,vec3(scX,-.104,.085),vec3(.019,.019,.011),1.);
            BX_TEST(4,246,1,0,vec3(.286,-.101,.087),vec3(.033,.033,.017),1.);
            BX_TEST(5,247,0,0,vec3(asd*.392,0.,.072),vec3(.018,.143,.005),1.);
            BX_TEST(6,243,0,0,vec3(asd*.327,-.147,-.060),vec3(.045,.018,.014),1.);
            BX_TEST(7,248,5,0,vec3(0.,.037,.082),vec3(.334,.095,.007),.012);
            BX_EMPTY(8); BX_EMPTY(9); BX_EMPTY(10); BX_EMPTY(11); BX_EMPTY(12); BX_EMPTY(13);
          }else{
            // 13 BALLISTIC · twin moving-coil bridge
            BX_TEST(0,261,0,0,vec3(0.),dim,1.);
            BX_TEST(1,262,0,0,vec3(0,0,.096),vec3(.401,.120,.005),1.);
            BX_TEST(2,264,1,0,vec3(vuX,0.,.108),vec3(.112,.112,.011),1.);
            BX_TEST(3,265,1,0,vec3(vuX,0.,.118),vec3(.102,.102,.004),1.);
            BX_ALWAYS(4,266,8,6,vec3(asd*.351,-.077,.137),vec3(asd*.351,.077,.137),.022*asd);
            BX_TEST(5,266,0,0,vec3(asd*.351,sign(fr.y)*.077,.116),vec3(.014,.013,.022),1.);
            BX_TEST(6,267,1,0,vec3(asd*.300,.069,.108),vec3(.012,.012,.006),1.);
            BX_TEST(7,268,2,0,vec3(vuX,-.052,.125),vec3(.006,.006,.005),1.);
            BX_TEST(8,263,0,0,vec3(asd*.316,-.125,-.066),vec3(.049,.014,.027),1.);
            BX_TEST(9,269,0,0,vec3(vuX,-.069,.124),vec3(.031,.0048,.0012),1.);
            BX_ROD(10,270,0,2,vec3(vuX,-.0513,.124),vec3(vuX,-.0513,.124)+vec3(.09405*vec2(sin(vuNeedle),cos(vuNeedle)),0.),.00155);
            BX_EMPTY(11); BX_EMPTY(12); BX_EMPTY(13);
          }
        }else{
          if(K<15){
            // 14 LEGATO · beamed chrome pair
            BX_TEST(0,281,5,0,vec3(0.,-.241,0.),vec3(.251,.042,.105),.018);
            BX_TEST(1,285,5,0,vec3(0.,-.239,0.),vec3(.254,.004,.108),.019);
            BX_TURN(2,284,2,8,noLeft,vec3(.079,.046,.048),.43);
            BX_TURN(3,284,2,8,noRight,vec3(.077,.045,.047),.43);
            BX_ROD(4,284,0,2,noLeft+vec3(.059,.013,0.),noL,.012);
            BX_ROD(5,284,0,2,noRight+vec3(.059,.013,0.),noR,.012);
            BX_ALWAYS(6,284,8,6,noL,noR,-.022);
            BX_ROD(7,286,0,2,vec3(-.142,-.201,-.014),noLeft+vec3(0.,-.013,-.014),.010);
            BX_UP(8,287,1,1,vec3(-.142,-.199,-.014),vec3(.027,.027,.011),1.);
            BX_TEST(9,283,0,0,vec3(asd*.181,-.278,0.),vec3(.040,.013,.059),1.);
            BX_ALWAYS(10,288,8,6,noL+vec3(0.,.020,.017),noR+vec3(0.,.020,.017),-.022);
            BX_ROD(11,289,0,2,noL-vec3(0.,.022,0.),noL+vec3(0.,.005,0.),.014);
            BX_ROD(12,289,0,2,noR-vec3(0.,.024,0.),noR+vec3(0.,.005,0.),.014);
            BX_EMPTY(13);
          }else{
            // 15 AXIAL · cutaway coaxial monitor
            BX_TEST(0,301,5,0,vec3(0.),dim,.036);
            BX_TEST(1,302,5,0,vec3(0,0,.095),vec3(.288,.329,.008),.030);
            BX_TEST(2,304,1,0,vec3(coHub,.122),vec3(.238,.238,.016),1.);
            BX_CONE(3,305,3,0,vec3(coHub,(.139+coBack)*.5),vec3(.211,.211,(.139-coBack)*.5),.255);
            BX_TEST(4,306,2,0,vec3(coHub,coBack+.009),vec3(.061+.010*lA.x,.060+.009*lA.x,.029),1.);
            if(coRay.x<-.10&&coRay.y>-.80){BX_ROD(5,307,0,2,vec3(coHub+.038*coRay,.043),vec3(coHub+.224*coRay,.113),.010);}else{BX_EMPTY(5);}
            BX_TEST(6,308,5,0,vec3(coHorn,.149),vec3(.207,.017,.010),.011);
            BX_TEST(7,309,5,0,vec3(coHorn,.170),vec3(.096,.054,.015),.012);
            BX_TEST(8,310,9,0,vec3(coHorn,.164),vec3(.084,.042,.025),.30);
            BX_TEST(9,311,0,0,vec3(coHorn+vec2(0.,.009*coFin),.148+.009*lA.y),vec3(.034,.0022,.0030),1.);
            BX_CONE(10,312,3,0,vec3(asd*.163,-.247,.077),vec3(.048,.048,.043),.48);
            BX_TEST(11,313,1,0,vec3(coHub,.140),vec3(.245,.245,.003),1.);
            {float top=step(coHorn.y,fr.y);vec2 a=mix(vec2(-.0928,-.1674),vec2(-.018,.110),top),b1=mix(vec2(-.048,-.001),vec2(.0258,.272),top);BX_ROD(12,314,0,2,vec3(a,.151),vec3(b1,.151),.0042);}
            if(fr.y<-.266){BX_TEST(13,303,0,0,vec3(asd*.194,-.338,-.037),vec3(.050,.012,.055),1.);}else{BX_TEST(13,315,1,0,vec3(coHub,-.056),vec3(.230,.230,.006),1.);}
          }
        }
      }
    }
#undef BX_EMPTY
#undef BX_P
#undef BX_KEEP
#undef BX_TEST
#undef BX_UP
#undef BX_KEY
#undef BX_HEAD
#undef BX_TURN
#undef BX_ROD
#undef BX_CONE
#undef BX_ALWAYS
    // Only an ordinary slot can contribute its bit. Other shapes keep their
    // special bounds above. Visit the surviving parts in the same order.
#define BX_BIT(I) (int(bxMay(centres[I].xyz,sizes[I].xyz,crossPt,slope,foot))<<(I))
    int boxes=BX_BIT(0)|BX_BIT(1)|BX_BIT(2)|BX_BIT(3)|BX_BIT(4)|BX_BIT(5)|BX_BIT(6)
             |BX_BIT(7)|BX_BIT(8)|BX_BIT(9)|BX_BIT(10)|BX_BIT(11)|BX_BIT(12)|BX_BIT(13);
#undef BX_BIT
    mask|=ordinary&boxes;
    for(int iter=BM0;iter<14;iter++){
      if(mask==0)break;
      // Consume the lowest set bit first, preserving tie order for coplanar hits.
      int i=(floatBitsToInt(float(mask & -mask))>>23)-127;mask &= mask-1;
      vec4 cp=centres[i],sz=sizes[i];vec3 c=cp.xyz,b=sz.xyz,e=b;
      int flags=int(sz.w),m=flags&511;float pk=float((flags>>9)&15),ax=float(flags>>13),tp=cp.w,ang=cp.w;
      // Restore the cross sections shared by cables, handles, note beams and keys.
      if(ax==2.){b.x=cp.w;tp=1.;}
      if(ax==6.)b=m==266?vec3(0.,.010,.012):(m==284?vec3(0.,.029,.017):(m==288?vec3(0.,.0025,.002):vec3(0.,.0069,.030)));
      if(ax==7.)tp=m==145?.0024:.003;
      if(ax==8.)tp=1.;
      // Spin the cassette hubs at the same stage as the original part loop.
      if(m==206){if(i==4)ang=lA.x+.65*(lA.y-.5)*sin(lA.x*.33);else ang=lA.x*.96-.65*(lA.y-.5)*sin(lA.x*.33);}
#else
    // Stop after this machine's last part. The remaining slots in the common 14-part loop are empty.
    for(int i=BM0;i<14;i++){
      if(i>=parts)break;
      int j=K*16+i;
      // one part: centre c, half size b (a rod runs from c to e with radius b.x), primitive pk (0 box, 1 drum, 2 ellipsoid, 3 frustum
      // open at its wide mouth), taper tp, axes ax (0 as is, 1 standing up, 2 rod, 3 along the tone arm, 4 turned with the reel,
      // 5 the record's wobble), material m. The ladder only sets numbers; the part is built and cast once below.
      vec3 c=vec3(0.),b=vec3(.001),e=vec3(0.);float pk=0.,ax=0.,tp=1.,ang=0.;int m=0;
      // 0 LOUDSPEAKER: three-way, woofer and midrange cones, silk dome, reflex port, level window and knob
      if(K==0){
      if(j==0){b=vec3(.28,.475,.152);m=1;}
      if(j==1){c=vec3(0.,0.,.154);b=vec3(.265,.457,.007);m=2;}
      if(j==2){c=vec3(sce,.177);b=vec3(srad,srad,.015);pk=1.;m=7;}
      if(j==3){c=vec3(sce,(.19+sbk)*.5);b=vec3(srad*.946,srad*.946,(.19-sbk)*.5);pk=3.;tp=.235;m=8;}
      if(j==4){float r=srad*(.278+.046*sdv);c=vec3(sce,sbk+.009);b=vec3(r,r,srad*.181);pk=2.;m=9;}
      if(j==5){c=vec3(-.116,-.393,.09);b=vec3(.054,.054,.081);pk=3.;tp=.5;m=10;}
      if(j==6){c=vec3(.109,.333,.172);b=vec3(.049,.049,.011);pk=1.;m=11;}
      if(j==7){c=vec3(.109,.333,.181+.008*lA.z);b=vec3(.038,.038,.019);pk=2.;m=12;}
      if(j==8){c=vec3(.164,-.386,.181);b=vec3(.026,.026,.016);pk=1.;m=13;}
      if(j==9){c=vec3(.031,-.388,.164);b=vec3(.062,.017,.008);m=14;}
      if(j==10){c=vec3(asd*.177,-.48,0.);b=vec3(.056,.016,.102);m=3;}
      }
      // 1 TURNTABLE: plinth, strobe platter, record, tone arm with headshell and stylus, start key, pitch knob (no dust cover)
      if(K==1){
      if(j==16){c=vec3(0.,-.011,0.);b=vec3(.49,.072,.342);m=21;}
      if(j==17){c=vec3(0.,.06,0.);b=vec3(.473,.007,.326);m=22;}
      if(j==18){c=hub+vec3(0.,.096,0.);b=vec3(.306,.306,.028);pk=1.;ax=1.;m=25;}
      if(j==19){c=hub+vec3(0.,.127,0.);b=vec3(.295,.295,.0035);pk=1.;ax=5.;m=26;}
      if(j==20){c=hub+vec3(0.,.138,0.);b=vec3(.008,.008,.011);pk=1.;ax=1.;m=27;}
      if(j==21){c=vec3(piv.x,.109,piv.z);b=vec3(.046,.046,.043);pk=1.;ax=1.;m=28;}
      if(j==22){c=piv-pt*.098;e=piv-pt*.043;b.x=.035;ax=2.;m=29;}
      if(j==23){c=piv-pt*.052;e=elb;b.x=.008;ax=2.;m=30;}
      if(j==24){c=elb;e=tip+vec3(0.,.012,0.);b.x=.006;ax=2.;m=30;}
      if(j==25){c=tip+vec3(0.,.001,0.);b=vec3(.016,.012,.036);ax=3.;m=31;}
      if(j==26){if(deck.x>.17){c=vec3(.355,.084,.223);b=vec3(.039,.039,.021);pk=1.;ax=1.;m=32;}else{c=vec3(-.394,.082,.249);b=vec3(.043,.018,.022);m=33;}}
      if(j==27){c=vec3(sign(deck.x)*.366,-.093,sign(deck.y)*.235);b=vec3(.041,.041,.016);pk=1.;ax=1.;m=23;}
      if(j==28){c=tip+vec3(0.,-.013,.003);b=vec3(.011,.006,.019);ax=3.;m=35;}
      if(j==29){c=tip+vec3(.003,-.014,.01);e=tip+vec3(-.002,-.021,-.001);b.x=.0015;ax=2.;m=36;}
      }
      // 2 VALVE AMPLIFIER: chassis, two transformer cans, four valves on sockets (fins, filament coil, wire), twin meters, volume knob, switch
      if(K==2){
      if(j==32){c=vec3(0.,-.08,0.);b=vec3(.48,.128,.227);m=41;}
      if(j==33){c=vec3(0.,-.083,.225);b=vec3(.467,.11,.008);m=42;}
      if(j==34){c=vec3(asd*.211,.145,-.112);b=vec3(.155,.098,.077);m=45;}
      if(j==35){c=vec3(asd*.211,.061,-.112);b=vec3(.168,.018,.09);m=46;}
      if(j==36){c=vec3(ax0,.072,.064);b=vec3(arad*1.12,arad*1.12,.021);pk=1.;ax=1.;m=47;}
      if(j==37){c=vec3(ax0+afs*arad*.49,.092+aht*.43,.064);b=vec3(arad*.25,aht*.4,arad*.49);m=48;}
      if(j==38){c=vec3(ax0,.096+aht*.43,.064);b=vec3(arad*.24,arad*.24,aht*.42);pk=1.;ax=1.;m=49;}
      if(j==39){c=vec3(ax0,.102+step(.14,nk.y)*aht*.76,.064);b=vec3(arad*.77,arad*.77,.0036);pk=1.;ax=1.;m=50;}
      if(j==40){c=vec3(mix(-.319,-.122,step(-.22,fr.x)),-.072,.237);b=vec3(.084,.068,.014);m=51;}
      if(j==41){c=vec3(.292,-.083,.255);b=vec3(.078,.078,.037);pk=1.;m=52;}
      if(j==42){c=vec3(.079,-.096,.244);e=vec3(.079,-.121+.059*lB.w,.294);b.x=.008;ax=2.;m=53;}
      if(j==43){c=vec3(.079,-.096,.238);b=vec3(.021,.021,.009);pk=1.;m=54;}
      if(j==44){c=vec3(asd*.334,-.218,.014);b=vec3(.061,.014,.119);m=43;}
      if(j==45){c=vec3(ax0+afs*.01,.097,.064+arad*.21);e=vec3(ax0+afs*.005,.099+aht*.8,.064+arad*.27);b.x=.0021;ax=2.;m=55;}
      }
      // 3 REEL-TO-REEL: case, faceplate, two reels with tape packs, meters, tape guides, counter, transport lever, knobs
      if(K==3){
      if(j==48){b=vec3(.433,.441,.095);m=61;}
      if(j==49){c=vec3(0.,0.,.095);b=vec3(.417,.428,.006);m=62;}
      if(j==50){if(fr.y>-.01){c=vec3(rhub,.113);b=vec3(.185,.185,.008);pk=1.;m=65;}else{c=vec3(asd*.292,-.45,.006);b=vec3(.068,.012,.073);m=63;}}
      if(j==51){pk=1.;if(fr.y>0.){c=vec3(rhub,.128);b=vec3(rpk,rpk,.013);m=66;}else{c=vec3(asd*.204,-.224,.116);b=vec3(.097,.097,.015);m=70;}}
      if(j==52){pk=1.;if(fr.y>.009){c=vec3(rhub,.149);b=vec3(.183,.183,.004);ax=4.;m=68;}else{c=vec3(asd*.279,-.029,.139);b=vec3(.023,.023,.024);m=69;}}
      if(j==53){if(fr.y>0.){c=vec3(rhub,.16);b=vec3(.042,.042,.013);pk=1.;m=71;}else{c=vec3(0.,-.069,.127);b=vec3(.104,.046,.03);m=72;}}
      if(j==54){c=vec3(asd*.058,-.364,.128+.014*lA.w);b=vec3(.043,.019,.026);m=73;}
      if(j==55){c=vec3(asd*.348,-.363,.126);b=vec3(.033,.033,.023);pk=1.;m=74;}
      if(j==56){c=vec3(asd*.13,-.08,.134);b=vec3(.014,.014,.021);pk=1.;m=69;}
      }
      // 4 BOOMBOX: case, handle on two posts, aerial, twin woofers with dust caps, tape door with reels, tuner, knobs, keys, meters
      if(K==4){
      if(j==64){c=vec3(0.,-.015,0.);b=vec3(.49,.204,.108);m=81;}
      if(j==65){c=vec3(0.,-.016,.106);b=vec3(.477,.19,.006);m=82;}
      if(j==66){if(bmy>0.){c=vec3(asd*.286,.18,-.036);e=vec3(asd*.286,.214,-.127);b.x=.015;ax=2.;m=84;}else{c=vec3(asd*.347,-.226,.008);b=vec3(.058,.013,.084);m=83;}}
      if(j==67){c=vec3(0.,.214,-.127);b=vec3(.298,.017,.017);m=85;}
      if(j==68){c=vec3(-.423,.176,-.077);e=vec3(-.081,.347,-.076);b.x=.0044;ax=2.;m=86;}
      if(j==69){if(abs(fr.x)<.15){c=vec3(0.,-.055,.122);b=vec3(.141,.096,.012);m=90;}else{c=bdv;b=vec3(.139,.139,.006);pk=1.;m=87;}}
      if(j==70){pk=1.;if(abs(fr.x)<.135){c=vec3(asd*.063,-.042,.136);b=vec3(.028,.028,.0017);m=95;}else{c=bdv+vec3(0.,0.,.018+.004*lA.x);b=vec3(.131,.131,.019-.01*lA.x);pk=3.;tp=.23;m=88;}}
      if(j==71){if(abs(fr.x)<.19){c=vec3(asd*.078,.054,.118);b=vec3(.063,.012,.004);m=94;}else{c=bdv+vec3(0.,0.,.013+.02*lA.x);b=vec3(.042,.042,.017);pk=2.;m=89;}}
      if(j==72){c=vec3(0.,.126,.118);b=vec3(.451,.034,.008);m=91;}
      if(j==73){if(fr.y>-.06){c=vec3(asd*.207,.053,.13);b=vec3(.025,.025,.015);pk=1.;m=92;}
        else{c=vec3((kI-2.5)*.037,-.174,.129-.012*lB.w*step(abs(lA.z-kI),.5));b=vec3(.0168,.013,.014);m=93;}}
      }
      // 5 M1X · eight-channel desk
      if(K==5){
      if(j==80){b=dim;pk=4.;tp=.15;m=101;}
      if(j==81){c=vec3(0,0,.052);b=vec3(.399,.199,.0045);m=102;}
      if(j==82){c=vec3(asd*.399,0,.019);b=vec3(.014,.215,.047);m=104;}
      if(j==83){c=vec3(mixX,mixF,.071);b=vec3(.023,.013,.010);m=105;}
      if(j==84){c=vec3(mixX,.059+.052*mixRow,.072);b=vec3(.018,.018,.014);pk=1.;m=106;}
      if(j==85){c=vec3(mixMeter,.116,.067);b=vec3(.054,.055,.010);m=107;}
      if(j==86){c=vec3(.266,-.15+.15*lB.y,.073);b=vec3(.052,.015,.013);m=108;}
      if(j==87){c=vec3(asd*.324,-.197,-.043);b=vec3(.052,.021,.019);m=103;}
      }
      // 6 DR4M · pressure sequencer
      if(K==6){
      if(j==96){b=dim;pk=4.;tp=.13;m=121;}
      if(j==97){c=vec3(0,0,.049);b=vec3(.395,.192,.004);m=122;}
      if(j==98){c=vec3(drC,.071-.018*drPress);b=vec3(.044,.038,.018);pk=5.;tp=.009;m=124;}
      if(j==99){c=vec3(drX,-.142,.064-.010*drDown);b=vec3(.017,.020,.009);pk=5.;tp=.004;m=125;}
      if(j==100){c=vec3(.222,.072,.058);b=vec3(.111,.064,.007);m=126;}
      if(j==101){c=vec3(.231,-.048,.068);b=vec3(.034,.034,.018);pk=1.;m=127;}
      if(j==102){c=vec3(asd*.342,-.184,-.050);b=vec3(.047,.017,.012);m=123;}
      }
      // 7 SYNTH · three-octave keyboard
      if(K==7){
      if(j==112){b=dim;pk=4.;tp=.12;m=141;}
      if(j==113){c=vec3(0,.083,.047);b=vec3(.412,.074,.005);m=142;}
      if(j==114){c=vec3(.039,-.074,.045);b=vec3(.373,.080,.005);m=144;}
      if(j==115){c=vec3(syX,-.069,.063);b=vec3(.0166,.073,.012);pk=5.;ax=7.;ang=.155*syPress;tp=.0024;m=145;}
      if(j==116){if(abs(syBD-2.)>.4&&abs(syBD-6.)>.4){c=vec3(syBX,-.030,.080);b=vec3(.0104,.042,.016);pk=5.;ax=7.;ang=.19*syBP;tp=.003;m=146;}}
      if(j==117){c=vec3(-.341+.048*syCol,.074+.058*syRow,.068);b=vec3(.016,.016,.012);pk=1.;m=147;}
      if(j==118){c=vec3(.268,.089,.057);b=vec3(.121,.051,.005);m=148;}
      if(j==119){c=vec3(mix(-.395,-.355,syWheel),-.074,.058);b=vec3(.013,.050,.044);pk=2.;m=149;}
      if(j==120){c=vec3(asd*.362,-.135,-.049);b=vec3(.043,.020,.013);m=143;}
      if(j==121){c=vec3(.068+.020*sySl,.099+.028*sin(lB.y+sySl),.058);b=vec3(.007,.005,.004);m=150;}
      }
      // 8 M0DULAR · seven-module patch rack
      if(K==8){
      if(j==128){b=dim;m=161;}
      if(j==129){c=vec3(0.,sign(fr.y)*.192,.051);b=vec3(.405,.013,.015);m=164;}
      if(j==130){c=vec3(mdX,0.,.049);b=vec3(mdHalf,.178,.005);m=162;}
      if(j==131){if(mdRow<.5||mod(mdI,3.)<1.5){c=vec3(mdX+.011*mdRow,.050+.066*mdRow,.070);b=vec3(.019+.005*mdRow,.019,.014);pk=1.;m=165;}}
      if(j==132){c=vec3(mdX,-.109+.060*mdJ,.064);b=vec3(.014,.014,.009);pk=1.;m=166;}
      if(j==133){c=mdC0;e=mdE0;b=vec3(0.,.0069,.030);tp=.046+.011*sin(lA.z+0.);ax=6.;pk=6.;m=168;}
      if(j==134){c=mdC1;e=mdE1;b=vec3(0.,.0069,.030);tp=.046+.011*sin(lA.z+1.);ax=6.;pk=6.;m=169;}
      if(j==135){c=mdE2;e=mdC2;b=vec3(0.,.0069,.030);tp=.046+.011*sin(lA.z+2.);ax=6.;pk=6.;m=170;}
      if(j==136){c=mdE3;e=mdC3;b=vec3(0.,.0069,.030);tp=.046+.011*sin(lA.z+3.);ax=6.;pk=6.;m=171;}
      if(j==137){c=abs(fr.x-mdC0.x)<abs(fr.x-mdE0.x)?mdC0:mdE0;c.z-=.006;b=vec3(.0105,.0105,.0125);pk=1.;m=172;}
      if(j==138){c=abs(fr.x-mdC1.x)<abs(fr.x-mdE1.x)?mdC1:mdE1;c.z-=.006;b=vec3(.0105,.0105,.0125);pk=1.;m=172;}
      if(j==139){c=abs(fr.x-mdC2.x)<abs(fr.x-mdE2.x)?mdC2:mdE2;c.z-=.006;b=vec3(.0105,.0105,.0125);pk=1.;m=172;}
      if(j==140){c=abs(fr.x-mdC3.x)<abs(fr.x-mdE3.x)?mdC3:mdE3;c.z-=.006;b=vec3(.0105,.0105,.0125);pk=1.;m=172;}
      if(j==141){if(mod(mdI,3.)>1.5){c=vec3(mdX,.117,.058);b=vec3(mdHalf*.83,.030,.004);m=173;}}
      }
      // 9 S4MPL · flywheel sampler
      if(K==9){
      if(j==144){b=dim;pk=4.;tp=.13;m=181;}
      if(j==145){c=vec3(0,0,.048);b=vec3(.390,.220,.005);m=182;}
      if(j==146){c=vec3(smHub,.058);b=vec3(.142,.142,.007);pk=1.;m=184;}
      if(j==147){c=vec3(smHub,.075);b=vec3(.127,.127,.014);pk=1.;ax=8.;ang=lB.x;m=185;}
      if(j==148){c=vec3(smCup,.081);b=vec3(.024,.024,.007);pk=3.;tp=.64;m=186;}
      if(j==149){c=vec3(-.151,.131,.060);b=vec3(.193,.068,.007);m=187;}
      if(j==150){c=vec3(smPad,.071-.011*smBit);b=vec3(.027,.021,.011);pk=5.;tp=.005;m=188;}
      if(j==151){c=vec3(.330,.164,.069);b=vec3(.030,.030,.015);pk=1.;m=189;}
      if(j==152){c=vec3(.195,-.180,.055);b=vec3(.122,.014,.006);m=190;}
      if(j==153){c=vec3(asd*.321,-.192,-.047);b=vec3(.042,.019,.016);m=183;}
      }
      // 10 C60 · open-window cassette
      if(K==10){
      if(j==160){b=dim;pk=5.;tp=.020;m=201;}
      if(j==161){c=vec3(0,0,.032);b=vec3(.371,.225,.004);pk=5.;tp=.016;m=202;}
      if(j==162){c=vec3(0.,.003,-.020);b=vec3(.306,.106,.004);m=204;}
      if(j==163){c=vec3(ctH,-.007);b=vec3(ctPack,ctPack,.010);pk=1.;m=205;}
      if(j==164){c=vec3(-.153,.003,.007);b=vec3(.042,.042,.016);pk=1.;ax=8.;ang=lA.x+.65*(lA.y-.5)*sin(lA.x*.33);m=206;}
      if(j==165){c=vec3(.153,.003,.007);b=vec3(.042,.042,.016);pk=1.;ax=8.;ang=lA.x*.96-.65*(lA.y-.5)*sin(lA.x*.33);m=206;}
      if(j==166){c=vec3(0.,-.176,.038);b=vec3(.235,.054,.009);pk=7.;tp=.42;m=207;}
      if(j==167){c=vec3(ctSide*.202,-.202,.030);b=vec3(.016,.016,.011);pk=3.;tp=.71;m=208;}
      if(j==168){c=vec3(0.,.149,.038);b=vec3(.305,.039,.0025);pk=5.;tp=.013;m=209;}
      if(j==169){c=vec3(ctSide*.276,-.059,.000);b=vec3(.013,.013,.012);pk=1.;m=210;}
      if(j==170){c=vec3(ctSide*.123,-.191,.010);b=vec3(.0098,.0098,.018);pk=3.;tp=.60;m=208;}
      if(j==171){c=vec3(ctSide*.076,-.062,-.013);e=vec3(ctSide*.044,-.047,-.008);b.x=.0022;ax=2.;m=211;}
      if(j==172){c=vec3(0.,-.047,-.008);b=vec3(.045,.0022,.0022);m=211;}
      if(j==173){c=vec3(0.,-.051,-.005);b=vec3(.018,.005,.004);m=212;}
      }
      // 11 FOLIO · record and foil sleeve
      if(K==11){
      if(j==176){c=vec3(foSleeve,-.015);b=vec3(.236,.236,.007);ax=8.;ang=-.155;m=221;}
      if(j==177){c=vec3(foSleeve,.014);b=vec3(.236,.236,.0037);ax=8.;ang=-.155;m=222;}
      if(j==178){c=vec3(foDisc,0.);b=vec3(.224,.224,.004);pk=1.;ax=8.;ang=lA.y;m=224;}
      if(j==179){c=vec3(foDisc,.005);b=vec3(.069,.069,.0018);pk=1.;ax=8.;ang=lA.y;m=225;}
      if(j==180){c=vec3(foSleeve+foRot*vec2(-.230,0.),0.);b=vec3(.005,.234,.015);ax=8.;ang=-.155;m=226;}
      if(j==181){c=vec3(foSleeve+foRot*vec2(0.,sign(fr.y)*.231),0.);b=vec3(.232,.004,.016);ax=8.;ang=-.155;m=226;}
      if(j==182){c=vec3(foSleeve+foRot*vec2(.007,0.),.010);b=vec3(.232,.226,.0016);ax=8.;ang=-.155;m=227;}
      }
      // 12 SCAN · six-program display deck
      if(K==12){
      if(j==192){b=dim;m=241;}
      if(j==193){c=vec3(0,0,.065);b=vec3(.411,.149,.004);m=242;}
      if(j==194){c=vec3(0.,.037,.077);b=vec3(.333,.095,.004);pk=5.;tp=.011;m=244;}
      if(j==195){c=vec3(scX,-.104,.085);b=vec3(.019,.019,.011);pk=1.;m=245;}
      if(j==196){c=vec3(.286,-.101,.087);b=vec3(.033,.033,.017);pk=1.;m=246;}
      if(j==197){c=vec3(asd*.392,0.,.072);b=vec3(.018,.143,.005);m=247;}
      if(j==198){c=vec3(asd*.327,-.147,-.060);b=vec3(.045,.018,.014);m=243;}
      if(j==199){c=vec3(0.,.037,.082);b=vec3(.334,.095,.007);pk=5.;tp=.012;m=248;}
      }
      // 13 BALLISTIC · twin moving-coil bridge
      if(K==13){
      if(j==208){b=dim;m=261;}
      if(j==209){c=vec3(0,0,.096);b=vec3(.401,.120,.005);m=262;}
      if(j==210){c=vec3(vuX,0.,.108);b=vec3(.112,.112,.011);pk=1.;m=264;}
      if(j==211){c=vec3(vuX,0.,.118);b=vec3(.102,.102,.004);pk=1.;m=265;}
      if(j==212){c=vec3(asd*.351,-.077,.137);e=vec3(asd*.351,.077,.137);b=vec3(0.,.010,.012);tp=.022*asd;ax=6.;pk=8.;m=266;}
      if(j==213){c=vec3(asd*.351,sign(fr.y)*.077,.116);b=vec3(.014,.013,.022);m=266;}
      if(j==214){c=vec3(asd*.300,.069,.108);b=vec3(.012,.012,.006);pk=1.;m=267;}
      if(j==215){c=vec3(vuX,-.052,.125);b=vec3(.006,.006,.005);pk=2.;m=268;}
      if(j==216){c=vec3(asd*.316,-.125,-.066);b=vec3(.049,.014,.027);m=263;}
      if(j==217){c=vec3(vuX,-.069,.124);b=vec3(.031,.0048,.0012);m=269;}
      if(j==218){c=vec3(vuX,-.0513,.124);e=c+vec3(.09405*vec2(sin(vuNeedle),cos(vuNeedle)),0.);b.x=.00155;ax=2.;m=270;}
      }
      // 14 LEGATO · beamed chrome pair
      if(K==14){
      if(j==224){c=vec3(0.,-.241,0.);b=vec3(.251,.042,.105);pk=5.;tp=.018;m=281;}
      if(j==225){c=vec3(0.,-.239,0.);b=vec3(.254,.004,.108);pk=5.;tp=.019;m=285;}
      if(j==226){c=noLeft;b=vec3(.079,.046,.048);pk=2.;ax=8.;ang=.43;m=284;}
      if(j==227){c=noRight;b=vec3(.077,.045,.047);pk=2.;ax=8.;ang=.43;m=284;}
      if(j==228){c=noLeft+vec3(.059,.013,0.);e=noL;b.x=.012;ax=2.;m=284;}
      if(j==229){c=noRight+vec3(.059,.013,0.);e=noR;b.x=.012;ax=2.;m=284;}
      if(j==230){c=noL;e=noR;b=vec3(0.,.029,.017);pk=8.;tp=-.022;ax=6.;m=284;}
      if(j==231){c=vec3(-.142,-.201,-.014);e=noLeft+vec3(0.,-.013,-.014);b.x=.010;ax=2.;m=286;}
      if(j==232){c=vec3(-.142,-.199,-.014);b=vec3(.027,.027,.011);pk=1.;ax=1.;m=287;}
      if(j==233){c=vec3(asd*.181,-.278,0.);b=vec3(.040,.013,.059);m=283;}
      if(j==234){c=noL+vec3(0.,.020,.017);e=noR+vec3(0.,.020,.017);b=vec3(0.,.0025,.002);pk=8.;tp=-.022;ax=6.;m=288;}
      if(j==235){c=noL-vec3(0.,.022,0.);e=noL+vec3(0.,.005,0.);b.x=.014;ax=2.;m=289;}
      if(j==236){c=noR-vec3(0.,.024,0.);e=noR+vec3(0.,.005,0.);b.x=.014;ax=2.;m=289;}
      }
      // 15 AXIAL · cutaway coaxial monitor
      if(K==15){
      if(j==240){b=dim;pk=5.;tp=.036;m=301;}
      if(j==241){c=vec3(0,0,.095);b=vec3(.288,.329,.008);pk=5.;tp=.030;m=302;}
      if(j==242){c=vec3(coHub,.122);b=vec3(.238,.238,.016);pk=1.;m=304;}
      if(j==243){c=vec3(coHub,(.139+coBack)*.5);b=vec3(.211,.211,(.139-coBack)*.5);pk=3.;tp=.255;m=305;}
      if(j==244){c=vec3(coHub,coBack+.009);b=vec3(.061+.010*lA.x,.060+.009*lA.x,.029);pk=2.;m=306;}
      if(j==245){if(coRay.x<-.10&&coRay.y>-.80){c=vec3(coHub+.038*coRay,.043);e=vec3(coHub+.224*coRay,.113);b.x=.010;ax=2.;m=307;}}
      if(j==246){c=vec3(coHorn,.149);b=vec3(.207,.017,.010);pk=5.;tp=.011;m=308;}
      if(j==247){c=vec3(coHorn,.170);b=vec3(.096,.054,.015);pk=5.;tp=.012;m=309;}
      if(j==248){c=vec3(coHorn,.164);b=vec3(.084,.042,.025);pk=9.;tp=.30;m=310;}
      if(j==249){c=vec3(coHorn+vec2(0.,.009*coFin),.148+.009*lA.y);b=vec3(.034,.0022,.0030);m=311;}
      if(j==250){c=vec3(asd*.163,-.247,.077);b=vec3(.048,.048,.043);pk=3.;tp=.48;m=312;}
      if(j==251){c=vec3(coHub,.140);b=vec3(.245,.245,.003);pk=1.;m=313;}
      if(j==252){float top=step(coHorn.y,fr.y);vec2 a=mix(vec2(-.0928,-.1674),vec2(-.018,.110),top),b1=mix(vec2(-.048,-.001),vec2(.0258,.272),top);c=vec3(a,.151);e=vec3(b1,.151);b.x=.0042;ax=2.;m=314;}
      if(j==253){if(fr.y<-.266){c=vec3(asd*.194,-.338,-.037);b=vec3(.050,.012,.055);m=303;}else{c=vec3(coHub,-.056);b=vec3(.230,.230,.006);pk=1.;m=315;}}
      }
#endif
      mat3 A=mat3(1.);
      if(abs(ax-1.)<.5)A=UPM;
      if(abs(ax-2.)<.5){vec3 z=normalize(e-c+vec3(0.,1e-6,0.)),x=normalize(cross(mix(vec3(0.,0.,1.),vec3(0.,1.,0.),step(.9,abs(z.z))),z));A=mat3(x,cross(z,x),z);b=vec3(b.x,b.x,length(e-c)*.5);c=(c+e)*.5;pk=1.;}
      if(abs(ax-3.)<.5)A=hax;
      if(abs(ax-4.)<.5)A=TNM;
      if(ax>4.5)A=WBM;
      if(ax==7.){float cs=cos(ang),sn=sin(ang);A=mat3(1,0,0,0,cs,sn,0,-sn,cs);c.yz+=vec2(1.-cs,-sn)*b.y;}
      if(ax==6.){vec3 x=normalize(e-c+vec3(1e-7,0.,0.)),y=normalize(cross(vec3(0.,0.,1.),x));A=mat3(x,y,cross(x,y));b.x=.5*length(e-c);c=(c+e)*.5;}
      if(K==8&&pk==6.){vec2 plane=(ro+rd*((.054-ro.z)*iz)).xy;vec2 g=((vec3(plane,.054)-c)*A).xy;float u=clamp(g.x/max(.001,b.x),-1.,1.),arc=1.-u*u;vec2 sh=g-vec2(b.x*u+.005+.004*arc,-tp*arc-.008-.014*arc);jacketShadow=min(jacketShadow,.47+.53*smoothstep(.003,.019+.006*arc,length(sh)));}
      if(ax==8.){mat2 spin=bxR2(ang);A=mat3(vec3(spin[0],0.),vec3(spin[1],0.),vec3(0.,0.,1.));}
      if(m>0)bxCast(ro,rd,BxPart(c,b,A,int(pk),m,tp),px,h);
    }
    vec3 c=vec3(0.);float al=0.;
    if(h.m>0){
      vec3 p=h.p,pos=ro+rd*h.t,n=h.n*vw,r=reflect(normalize(rd),h.n)*vw;int m=h.m,L=m-20*(m/20);al=h.a;
      vec3 mt=bxMtl(n,r,lt,p,px,ll);c=mt;
      if(L==1||L==2){c=bxCase(lb,lt,ll,fin,n,r,p,rd,px,mt);al*=1.-.12*clamp(fin-1.,0.,1.);
        // the hats catch the bevels: a glint along the case's machined edges in the light colour
        c+=ll*gl*1.1*pow(1.-abs(n.z),3.)*step(abs(n.y),.97);}
      if(L==3)c=vec3(.029,.034,.039)+vec3(.044)*pow(1.-abs(n.z),3.);
      // shared jobs, filled in below and drawn once
      float kR=0.,kA=0.;vec3 kN=n,kTr=lt,kLi=ll;vec2 sP=vec2(1.);float cR=0.,cM=0.;vec2 mU=vec2(0.);float mN=0.,mW=0.,mS=1.,mL=0.;
      // Machined reveal and broad reflected strip for the new faceplates.
      if(L==1||L==2){
        vec2 fp=pos.xy,fd=dim.xy;float fz=h.n.z;
        if(K==1){fp=vec2(pos.x,-pos.z);fd=dim.xz;fz=h.n.y*step(.5,abs(h.n.y));}
        if(K==2)fp.y+=.08;
        vec2 ed=fd-abs(fp);float rim=min(ed.x,ed.y);
        float face=max(fz,0.),field=.5+.5*tanh(3.2*fp.y+1.5*fp.x+.51*r.y);
        float broad=exp(-pow((fp.y+.44*fp.x+.16*r.y-.06)*5.4,2.));
        c*=.54+.39*field+.23*broad;
        if(L==2){c=mix(c,mt*(.48+.28*field),.12);if(K>=5)sP=abs(pos.xy)-dim.xy+vec2(.034,.032);}
        c=mix(c,mt*.75,face*bxE(abs(rim-.018)-.0015,px));c+=ll*.11*face*broad;
#if HD>=1
        // The inside of the metal reveal catches a thin reflection opposite its shadow.
        float polish=face*bxFinish(px/.018);
        float bevel=clamp(.48+1.2*(fp.y-fp.x)+.18*r.x,0.,1.);
        c*=1.-.67*polish*bxE(abs(rim-.024)-.0031,px);
        c=mix(c,mt*(.42+.68*bevel),polish*bxE(abs(rim-.013)-.0019,px));
        c*=1.+.115*polish*(bxLn(fp.y+.05*fp.x,.008,px)-.34);
#endif
        c*=1.-.35*bxE(abs(p.z+.012)-.002,px)*(1.-face);
        float bev=1.-max(abs(h.n.x),max(abs(h.n.y),abs(h.n.z)));c+=(lt*.42+ll*.1)*smoothstep(.03,.22,bev)*(1.-.6*iW);
      }

      // --- loudspeaker
#ifdef PHONE
      // Skip unrelated materials in groups of four machine kinds.
      if(K<8){
        if(K<4){
#endif
      if(K==0){
      if(m==1)c*=1.-.13*bxLn(p.z,.02,px)*bxE(abs(p.y+.024)-.38,px)*step(.265,abs(p.x));
      if(m==2){c=mix(c,lb*.55+.13*mt,.52);sP=abs(p.xy)-vec2(.245,.432);c*=.61+.39*smoothstep(.02,.042,length(p.xy-vec2(.168,-.389)));
        c=mix(c,lt*.87,bxE(bxBox(p.xy-vec2(.161,.248),vec2(.037,.0014),.001),px));}
      if(m==7){float u0=step(.128,pos.y),rd0=mix(.214,.1,u0),u=length(p.xy)/rd0,an=bxAg(p.xy);
        c=mix(vec3(.039,.047,.055),lt*.33,(.17+.83*max(0.,cos(an-2.)))*sin(clamp((u-.875)/.123,0.,1.)*3.14159));
        c=mix(c,mt*.92,bxE(abs(u-.986)*rd0-.0021,px));c=mix(c,vec3(.024,.029,.035),bxE(abs(sin(an*4.))*.97*rd0-.0032,px)*bxE(abs(u-.966)*rd0-.0035,px));}
      if(m==8){float u0=step(.128,pos.y);cR=mix(.214,.1,u0)*.946;cM=mix(lA.x,lA.y,u0);}
      if(m==9){c=mix(vec3(.049,.06,.072),mt*.61,.3+.25*abs(r.x));c+=vec3(.058,.061,.066)*exp(-abs(r.y+.16)*7.)+ll*.9*lB.w*lB.w;}
      if(m==10){float th=clamp((p.z+.081)/.162,0.,1.);c=vec3(.01,.014,.019)+lt*.11*th*th+ll*(.13+.6*lA.w)*bxE(length(p.xy)-.017,px)*bxE(p.z+.078,px);
        c=mix(c,mt*.57,bxE(abs(length(p.xy)-.054)-.0017,px));}
      if(m==11)c=mt*.85;
      if(m==12)c=mix(vec3(.078,.09,.1),mix(lt,ll,.5*lA.z)*(.62+.4*lA.z),.35+.56*abs(n.y));
      if(m==13){kR=.026;kA=.3+lA.y*3.9;}
      if(m==14){c=mix(mt*.34,vec3(.013,.026,.031),bxE(bxBox(p.xy,vec2(.057,.012),.004),px));
        c=mix(c,ll*(.47+.9*lA.w),max(bxLed(length(p.xy-vec2(-.042,0.)),.0051,px),.53*bxLn(p.x,.0065,px)*bxE(bxBox(p.xy-vec2(.008,0.),vec2(.027*clamp(lA.x+.15,0.,1.),.003),.001),px)));}
      }
      // --- turntable
      if(K==1){
      if(m==21)c=mix(c,mt*.76,bxE(abs(p.y+.029)-.004,px));
      if(m==22){sP=abs(p.xz)-vec2(.452,.302);c*=.64+.36*smoothstep(.03,.056,length(p.xz-vec2(.361,.228)));
        c*=.66+.34*smoothstep(.296,.331,length(p.xz-vec2(-.102,-.011)));c=mix(c,lt,bxLn(p.z,.009,px)*bxE(abs(p.x-.408)-.004,px)*bxE(abs(p.z-.213)-.045,px));}
      if(m==25){float a=bxAg(p.xy);c=mix(mt*.27,mt*(.86+lA.w*.6)+ll*.25*lA.w,bxLn((a-lA.x)*.306+.004*floor(p.z/.011),.016,px)*bxLn(p.z,.011,px));}
      if(m==26){
        float rr=length(p.xy),a=bxAg(p.xy),trk=1.-smoothstep(.0007,.0028,px),gv=.5+.5*cos(rr*3200.+.26*sin(a-lA.x));
        vec2 rdl=p.xy/max(rr,1e-4);vec3 hw=normalize(normalize(vec3(-.57,.88,.33))-normalize(rd));
        float fan=exp(-abs(dot(normalize(vec3(-rdl.y,0.,-rdl.x)+vec3(1e-5,0.,0.)),hw))*6.8),ld=bxE(abs(fract(rr*27.+.03)-.5)*.037-.0011,px);
        c=vec3(.016,.023,.034)+mix(vec3(.28,.39,.49),ll,.3)*fan*(.66+.34*gv*trk);c*=.65+.9*lA.w;
        c+=ll*(.68*lA.w*lA.w)*bxE(abs(rr-.254)-.038,px)*pow(max(0.,dot(rdl,vec2(-.78,-.626))),3.);
        c*=1.-.39*ld;c+=vec3(.012)*gv*trk;
        vec2 lbq=bxR2(-lA.x)*p.xy;vec3 stk=mix(lb*.8,lt*.84,bxE(lbq.x+.35*lbq.y-.015,px));
        stk=mix(stk,ll*.9,bxE(abs(length(lbq-vec2(.037,0.))-.016)-.0027,px));
        stk=mix(stk,vec3(.055,.051,.051),bxLn(lbq.y,.0055,px)*bxE(bxBox(lbq+vec2(.021,.016),vec2(.028,.011),.0008),px));
        c=mix(c,stk,bxE(rr-.089,px));c=mix(c,mt*.5,bxE(abs(rr-.093)-.0014,px));}
      if(m==28||m==29)c=mt*(.72+.28*bxLn(p.z,.007,px));
      if(m==31){c=mix(mt*.69,lb*.23,step(.002,-p.y));c=mix(c,ll*.95,bxE(abs(p.z-.016)-.004,px));sP=vec2(abs(p.x)-.009,p.z+.017);}
      // the cartridge in the light colour, so the stylus end reads apart from the headshell at wall size
      if(m==35)c=mix(ll*.7+.04,lt*.9,bxE(abs(p.z+.009)-.0024,px));
      if(m==36)c=lt*1.1;
      if(m==32){kR=.039;kA=lA.y*3.8-1.9;kN=h.n.xzy;}
      if(m==33)c=mix(c,mix(vec3(1.3,.22,.041),ll*1.3,.5)*(.32+lA.w),bxE(bxBox(p.xz,vec2(.033,.014),.006),px));
      }
      // --- valve amplifier (lA: the four valves' heat, lB: left / right meter, volume, power)
      if(K==2){
      float vh=dot(lA,1.-step(vec4(.5),abs(vec4(clamp(floor(pos.x/.198+2.),0.,3.))-vec4(0.,1.,2.,3.))))*lB.w;
      if(m==41)c=mix(c,bxScr(p.zy,c,.008,px),bxE(bxBox(vec2(p.z,p.y+.03),vec2(.144,.056),.012),px)*step(.45,abs(p.x)));
      if(m==42){c*=.55+.45*smoothstep(.067,.113,length(p.xy-vec2(.299,-.009)));sP=abs(p.xy)-vec2(.448,.09);
        c=mix(c,lt*.91,bxLn(bxAg(p.xy-vec2(.292,0.))*.092,.012,px)*bxE(abs(length(p.xy-vec2(.292,0.))-.091)-.0035,px));
        c=mix(c,ll*(.42+.73*lB.w),bxLed(length(p.xy-vec2(.08,.062)),.006,px));}
      if(m==45){c=mt*.21+lb*.17;c=mix(c,mt*.66,bxE(abs(abs(p.x)-.121)-.003,px));c*=.85+.15*bxLn(p.y,.009,px);}
      if(m==46)c=mt*(.32+.43*bxLn(p.y,.0051,px));
      if(m==47)c=mix(vec3(.031,.029,.037),mt*.84,bxE(abs(p.z-.014)-.0048,px));
      if(m==48){float f0=bxLn(p.y,.009,px);c=mt*(.2+.1*f0)+vec3(.39,.087,.019)*vh*(.25+.38*f0);c=mix(c,vec3(.046,.023,.018),bxE(abs(p.x)-.0031,px)*bxE(abs(p.y)-.028,px)*.82);}
      if(m==49){c=mix(vec3(.062,.048,.041),mix(vec3(.93,.3,.089),ll,.25)*(.37+vh*1.3),.25+.75*bxLn(p.z+bxAg(p.xy)*.00071,.0045,px));c*=.76+.24*clamp(1.-abs(n.z),0.,1.);}
      if(m==55)c=mix(vec3(.39,.069,.014),vec3(2.4,1.,.22),vh);
      if(m==50)c=mt*.65+vec3(.19,.056,.015)*vh;
      if(m==51){mU=p.xy/vec2(.078,.062);mS=.065;mN=mix(lB.x,lB.y,step(-.22,pos.x));mW=bxE(bxBox(p.xy,vec2(.078,.062),.007),px);mL=lB.z;c=mt*.79;}
      if(m==52){kR=.078;kA=lB.z*4.8-2.4;}
      if(m==53)c=mt*.9;
      if(m==54)c=mt*.59;
      }
      // --- reel-to-reel (lA: left / right reel angle, wind, lever; lB: left / right meter, lamp)
      if(K==3){
      float rrr=step(0.,pos.x),rang=mix(lA.x,lA.y,rrr);
      if(m==62){c=mix(mt*.72,c,.43);sP=abs(p.xy)-vec2(.399,.409);if(h.n.z>.5)c=bxCue(c,p.xy-vec2(0.,-.225),rd,.042,lB.x,px,lt);
        c*=.64+.36*smoothstep(.029,.049,length(vec2(abs(p.x)-.35,p.y+.367)));
        c=mix(c,vec3(.018,.027,.032),max(.7*bxE(abs(p.y+.118)-.0016,px),bxLn(p.x,.012,px)*bxE(abs(p.y+.38)-.012,px)*bxE(abs(abs(p.x)-.208)-.069,px)));
        c=mix(c,ll*(.5+lB.z),bxLed(length(vec2(abs(p.x)-.348,p.y+.288)),.0053,px));}
      if(m==65)c=mt*.44;
      if(m==66)c=mix(vec3(.22,.094,.042),lb*.4,.25)*(.76+.32*bxLn(length(p.xy),.0027,px));
      if(m==68){c=mt*(.83+.19*cos(2.*bxAg(p.xy)+rang+1.1))*(.87+.13*bxLn(length(p.xy),.0019,px));
        c=mix(c,lt*1.21,bxE(abs(bxAper(p.xy))-.0013,px));c=mix(c,lb*.5,bxE(abs(length(p.xy)-.17)-.0018,px));}
#if HD>=1
      if(m==68){
        float rad=length(p.xy),mach=bxFinish(px/.02);
        // Recessed turned rings on the reel flange, with a satin lip round the hub.
        c*=1.-.68*mach*bxE(min(abs(rad-.154),abs(rad-.046))-.0032,px);
        c=mix(c,lt*(.64+.32*cos(bxAg(p.xy)+rang-2.)),mach*bxE(abs(rad-.039)-.0024,px));
      }
#endif
      if(m==69)c=mt*(.6+.32*bxLn(p.z,.0035,px));
      if(m==70){float r0=bxBox(p.xy,vec2(.085,.06),.012);c=mix(mt,vec3(.032,.033,.031),bxE(r0-.005,px));mU=p.xy/.085;mS=.085;mN=mix(lB.x,lB.y,rrr);mW=bxE(r0,px);mL=lB.w;}
      if(m==71){kR=.042;kA=rang;}
      if(m==72){c=mt*.59;c=mix(c,lb*.3,bxE(bxBox(p.xy,vec2(.092,.033),.008),px));sP=vec2(abs(p.x)-.079,p.y);}
      if(m==73)c=mix(mt,lb*.5,bxE(bxBox(p.xy,vec2(.035,.013),.003),px));
      if(m==74){kR=.033;kA=lA.w*2.1-1.;}
      }
      // --- boombox (lA: cone, reels, pressed key, tuner; lB: left / right meter, knob, key press)
#ifdef PHONE
        }else{
#endif
      if(K==4){
      float bsd=step(0.,pos.x);
      if(m==81&&abs(h.n.x)>.72)c=mix(c,lb*.13+.029*lt,bxLn(p.z,.015,px)*bxE(bxBox(p.zy-vec2(0.,-.059),vec2(.078,.034),.009),px)*.7);
      if(m==82){sP=abs(p.xy)-vec2(.46,.177);c*=.58+.42*smoothstep(.016,.042,length(vec2(abs(p.x)-.209,p.y-.065)));
        c=mix(c,lt,bxLn(p.x,.01,px)*bxE(abs(p.y-.072)-.0013,px)*bxE(abs(abs(p.x)-.108)-.046,px)*(1.-smoothstep(.0015,.005,px)));}
      if(m==85)c=mix(mt,vec3(.047,.05,.055)*(.72+.13*bxLn(p.x,.007,px)),1.-smoothstep(.18,.19,abs(p.x)));
      if(m==86)c=mt*(.68+.32*step(.12,fract(p.z*10.)));
      if(m==87)c=mt*.78;
      if(m==88){cR=.131;cM=lA.x;}
      if(m==89)c=mt*.38+ll*.9*lB.z*lB.z;
      if(m==90){
        // the tape door: the cassette sits a little behind the window, so it shifts against the frame as the box turns
        vec2 g=p.xy-vec2(0.,.013)+.03*rd.xy/max(.3,abs(rd.z));
        c=mix(mt*.58,vec3(.013,.019,.023),bxE(max(abs(g.x)-.119,abs(g.y)-.055),px));
        vec2 hb=g-vec2(mix(-.063,.063,step(0.,g.x)),0.);float d0=length(hb),a=bxAg(hb)+lA.y;
        c=mix(c,vec3(.32,.165,.076)*(.78+.22*bxLn(d0,.0028,px)),bxE(d0-.044,px));
        c=mix(c,lt*(.71+.26*cos(a*3.)+.17*bxLn(d0,.006,px)),bxE(d0-.029,px));
        c=mix(c,vec3(.018,.022,.024),max(bxE(abs(sin(a*3.))*.02-.0055,px)*bxE(abs(d0-.018)-.005,px),bxE(d0-.008,px)));
        c=mix(c,ll*.68,bxE(bxSeg(g,vec2(-.061,-.041),vec2(.064,-.041))-.001,px));
        c=mix(c,lt*.63,bxE(abs(p.y+.066)-.003,px)*bxE(abs(p.x)-.108,px));
        c=mix(c,lt*.87,max(bxE(abs(length(g-vec2(sign(g.x)*.091,-.032))-.004)-.0012,px),bxLn(p.x,.0041,px)*bxE(abs(p.y+.078)-.0017,px)*bxE(abs(p.x+.057)-.051,px)));
        sP=abs(p.xy)-vec2(.132,.085);}
      if(m==91){float t0=clamp(p.x/.85+.5,0.,1.);c=mix(vec3(.019,.027,.03),ll*(.32+.5*lB.w),smoothstep(-.028,.026,p.y));
        c=mix(c,lt*.9,max(bxLn(p.x,.037,px)*bxE(abs(p.y-.006)-.013,px),bxLn(p.x,.0074,px)*bxE(abs(p.y-.01)-.006,px)));
        c=mix(c,mix(vec3(1.15,.19,.034),ll*1.4,.4),bxE(abs(t0-lA.w)*.85-max(.0033,px*.6),px));}
      if(m==92){kR=.025;kA=lA.x*4.7-2.35;}
      if(m==93){float kI=floor(pos.x/.037+3.),pr=lB.w*step(abs(lA.z-kI),.5);c=mix(mt*(.56+.3*step(-.007,p.y)),ll*1.2+.05,pr*.8);}
      if(m==94){float t0=clamp(p.x/.126+.5,0.,.999),k0=floor(t0*10.);
        c=mix(vec3(.022,.028,.032),mix(ll,vec3(.96,.23,.045),smoothstep(6.,9.,k0)),bxE(abs(fract(t0*10.)-.5)*.0126-.0047,px)*smoothstep(k0-.4,k0+.4,10.*mix(lB.x,lB.y,bsd))*bxE(abs(p.y)-.006,px));}
      if(m==95){float a=bxAg(p.xy)+lA.y,d0=length(p.xy);c=mt*(.7+.18*cos(3.*a)+.12*bxLn(d0,.0016,px));
        c=mix(c,vec3(.019,.024,.028),max(bxE(d0-.007,px),bxE(abs(sin(3.*a))*.017-.0032,px)*bxE(abs(d0-.018)-.0055,px)));c=mix(c,lt*1.12,bxE(abs(d0-.0245)-.0009,px));}
      }
      // M1X · eight-channel desk
      if(K==5){
      if(m==102){vec2 u=pos.xy;float ix=clamp(floor((u.x+.348)/.063+.5),0.,7.),cx=-.348+.063*ix;float master=step(.137,u.x),dx=u.x-mix(cx,.266,master);
        float lane=bxE(bxBox(vec2(dx,u.y+.009),vec2(mix(.027,.078,master),.182),.006),px);c=mix(c,c*.65+mt*.045,lane);
        c=mix(c,vec3(.008),bxE(bxBox(vec2(dx,u.y+.075),vec2(.005,.084),.003),px));c+=lt*.65*bxLn(u.y,.013,px)*bxE(abs(dx+.014)-.003,px)*bxE(abs(u.y+.076)-.078,px);
        float seg=clamp(floor((u.y+.143)/.029+.5),0.,4.);vec2 led=vec2(u.x-cx-.021,u.y+.143-.029*seg);
        if(master<.5){c=mix(c,ll*(.045+1.2*smoothstep(seg,seg+.75,lB.x*4.8+.45*sin(ix+lA.y))),bxE(bxBox(led,vec2(.004,.0063),.001),px));
        c=mix(c,mix(lt*.22,ll,step(abs(lB.z-ix),.49)),bxE(bxBox(vec2(u.x-cx,u.y+.179),vec2(.015,.005),.002),px));}
        float fy=mix(-.145+.135*clamp(.21+.53*lA.x+.25*sin(lA.y+ix*1.57),0.,1.),-.15+.15*lB.y,master);
        c*=.57+.43*smoothstep(.001,.012,bxBox(vec2(dx-.004,u.y-fy+.009),vec2(mix(.023,.052,master),.014),.004));
        float rack=bxE(bxBox(u-vec2(.264,-.088),vec2(.082,.082),.008),px);c+=lt*.24*rack*bxLn(u.y,.014,px)*bxE(abs(abs(u.x-.266)-.038)-.008,px);c*=1.-.46*bxE(abs(dx)-.021,px)*bxE(abs(u.y-.109)-.078,px);vec2 pot=vec2(u.x-cx,u.y-.059-.052*clamp(floor((u.y-.059)/.052+.5),0.,2.));float d=length(pot);c*=1.-.64*bxE(length(pot-vec2(.005,-.008))-.020,px)*(1.-master);c+=lt*.46*(1.-master)*bxE(abs(d-.0218)-.001,px)*bxLn(bxAg(pot)*.0218,.008,px);float jack=length(vec2(abs(u.x-.266)-.038,u.y-.014));c=mix(c,mt*.93,bxE(jack-.010,px)*master);c=mix(c,vec3(.006),bxE(jack-.0056,px)*master);float peak=length(vec2(abs(u.x-.266)-.059,u.y-.042));c+=ll*(.35+.6*lB.w)*bxLed(peak,.0035,px);float nameplate=bxBox(u-vec2(.266,-.178),vec2(.060,.009),.002);c=mix(c,mt*.48,bxE(nameplate,px));c=mix(c,vec3(.016),bxLn(u.x,.006,px)*bxE(abs(u.y+.178)-.0022,px)*bxE(abs(u.x-.246)-.025,px));}
      if(m==104){c=mt*(.51+.24*abs(n.x))+lb*.09;c*=.91+.09*bxLn(p.y+p.z*.4,.005,px);c=mix(c,lt*.79,bxE(abs(p.x)-.002,px));}
      if(m==105){c=mt*(.66+.35*n.z);c=mix(c,vec3(.012),bxE(abs(p.y)-.004,px));c+=ll*.68*bxE(abs(p.y)-.0011,px);c+=lt*.36*bxE(abs(abs(p.y)-.009)-.0018,px);}
      if(m==106){kR=.018;kA=lA.y*.37+mixI*.83+mixRow*.71;kTr=mix(lt*.24,lb*.72,.60)+lt*.16*step(1.5,mixRow);kLi=mix(ll,vec3(.84),.18);float rim=bxE(abs(length(p.xy)-.0158)-.0012,px);kTr=mix(kTr,lt*1.12,rim);kTr*=.57+.43*smoothstep(-.009,.004,p.z);}
      if(m==107){mU=p.xy/vec2(.048,.048);mS=.048;mN=mix(lA.z,lA.w,step(.265,pos.x));mL=.39+.24*lB.w;mW=bxE(bxBox(p.xy,vec2(.048),.007),px);c=mt*.38;}
      if(m==108){c=mt*.94;c=mix(c,vec3(.01),bxE(abs(p.y)-.004,px));c+=ll*.82*bxE(abs(p.y)-.0014,px);}
      }
      // DR4M · pressure sequencer
      if(K==6){
      if(m==122){vec2 u=pos.xy;float z=bxBox(u-vec2(-.115,.022),vec2(.211,.095),.008);c=mix(c,c*.25+mt*.055,bxE(z,px));c=mix(c,mt*.24,bxE(abs(z+.003)-.001,px));c*=1.-.54*bxE(bxBox(u-drC-vec2(.005,-.010),vec2(.046,.040),.006),px);
 float ix=clamp(floor((u.x+.344)/.0455+.5),0.,15.);c+=lt*.42*bxLn(u.x,.0055,px)*bxE(abs(u.x+.344-ix*.0455)-.013,px)*bxE(abs(u.y+.177)-.002,px);
 float lamp=length(vec2(fract((u.x-.122)/.030+.5)*.030-.015,u.y-.158));c+=ll*(.35+.85*lB.z)*bxLed(lamp,.004,px)*step(.11,u.x)*step(u.x,.33);float rail=bxBox(vec2(u.x,u.y+.142),vec2(.371,.031),.004);c=mix(c,mix(mt*.21,lb*.18,.44),bxE(rail,px));c+=lt*.36*bxE(abs(rail+.003)-.001,px);float trim=bxBox(u-vec2(-.119,.155),vec2(.200,.015),.002);c=mix(c,mt*.31,bxE(trim,px));c+=lt*.48*bxLn(u.x,.012,px)*bxE(abs(u.y-.155)-.003,px)*bxE(abs(u.x+.13)-.16,px);vec2 dial=u-vec2(.231,-.048);float radius=length(dial);c+=lt*.52*bxLn(bxAg(dial)*.041,.006,px)*bxE(abs(radius-.042)-.004,px);c*=1.-.48*bxE(length(dial-vec2(.005,-.009))-.035,px);float rib=bxBox(u-vec2(-.357,.029),vec2(.017,.088),.004);c=mix(c,mt*.24,bxE(rib,px));c=mix(c,vec3(.007),bxLn(u.y+.21*u.x,.014,px)*bxE(abs(u.x+.357)-.011,px)*bxE(abs(u.y-.029)-.079,px));}
      if(m==124){vec2 a=p.xy/vec2(.044,.038);float belly=max(0.,1.-dot(a,a)*.55),lip=bxE(abs(bxBox(p.xy,vec2(.040,.034),.006))-.0016,px);c=vec3(.019)+lt*(.024+.066*belly+.10*max(n.y,0.))+lb*.038*belly;c+=lt*.16*lip; c=mix(c,ll*(.36+.75*belly),drPress*.78);c+=ll*.65*bxE(bxBox(p.xy-vec2(-.024,.024),vec2(.007,.0019),.001),px);vec2 g=p.xy/vec2(.044,.038);float bevel=bxE(abs(length(g*vec2(.82,1.))-.78)-.024,px/.038);c*=.87+.13*smoothstep(-.7,.75,g.y+.33*g.x);c+=lt*.025*bevel*(1.-smoothstep(.001,.0032,px));c+=ll*.21*drPress*bxE(abs(abs(p.y)-.030)-.0016,px);float track=bxBox(p.xy-vec2(.0,-.026),vec2(.023,.0014),.001);c+=ll*(.06+.92*drPress)*bxE(track,px);}
      if(m==125){c=mix(mt*.26,ll*1.4,drDown);c+=lt*.32*bxE(abs(p.y-.013)-.0015,px);c=mix(c,vec3(.014)+lt*.17,step(.44,drDown)*0.+.58*(1.-drDown));c+=ll*.52*drDown*bxE(abs(p.y+.005)-.006,px);c+=mix(ll,vec3(.90),.4)*drDown*.69*bxE(abs(p.y)-.006,px);}
      if(m==126){vec2 u=p.xy;float aperture=bxBox(u,vec2(.102,.054),.005);float ix=clamp(floor((u.x+.089)/.012),0.,14.);float ht=.012+.058*clamp(.1+.8*bxBand(floor(ix*.534))+.3*lB.x*abs(sin(ix*.83+lA.w)),0.,1.);float bars=bxE(abs(fract((u.x+.089)/.012)-.5)*.012-.0046,px)*bxE(abs(u.y+.037-ht*.5)-ht*.5,px);c=mix(mt*.39,vec3(.008)+ll*(.05+.05*bxDF+.02*bxKR+.98*bars)*(.84+.16*bxLn(u.y,.005,px)),bxE(aperture,px));c+=ll*.27*bxE(abs(p.y+.041)-.001,px)*bxE(abs(p.x)-.093,px);}
      if(m==127){kR=.034;kA=lB.y*4.8-2.4;kTr=mix(lt,lb,.40);kTr=mix(lt*.37,lb*.20,.5)+.22*lt*bxE(abs(length(p.xy)-.029)-.0012,px);vec2 hand=vec2(sin(kA),cos(kA));kLi=ll*.8+vec3(.40);kTr+=lt*.48*bxE(bxSeg(p.xy,.009*hand,.024*hand)-.003,px);}
      }
      // SYNTH · three-octave keyboard
      if(K==7){
      if(m==142){vec2 u=pos.xy;float ix=clamp(floor((u.x-.068)/.020+.5),0.,3.);vec2 f=u-vec2(.068+.020*ix,.099);c=mix(c,vec3(.009),bxE(bxBox(f,vec2(.002,.042),.001),px));c=mix(c,mt+.17*ll,bxE(bxBox(f-vec2(0.,.028*sin(lB.y+ix)),vec2(.007,.005),.001),px));vec2 rot=u-vec2(-.341+.048*syCol,.074+.058*syRow);c*=1.-.55*bxE(length(rot-vec2(.004,-.005))-.018,px);c+=lt*.54*bxLn(bxAg(rot)*.020,.006,px)*bxE(abs(length(rot)-.020)-.0018,px);float plate=bxBox(u-vec2(-.166,.103),vec2(.202,.047),.006);c=mix(c,c*.43+mt*.055,bxE(plate,px));c+=lt*.32*bxE(abs(plate+.002)-.001,px);float left=bxBox(u-vec2(-.395,.092),vec2(.012,.043),.003);c=mix(c,vec3(.012),bxE(left,px));c+=ll*.85*bxLn(u.y,.011,px)*bxE(left+.004,px)*smoothstep(.04,.09+.04*sin(lB.x),u.y);float ledge=bxBox(u-vec2(-.374,-.074),vec2(.041,.063),.007);c*=.43+.57*(1.-bxE(ledge,px));c+=lt*.28*bxE(abs(ledge)-.0014,px);}
      if(m==144){c=vec3(.007)+lt*.023;}
      if(m==145){float side=1.-max(h.n.z,0.);float lip=bxE(abs(p.y+.066)-.003,px);c=mix(vec3(.77)+lt*.10,lt*.32+vec3(.08),.68*side+.17*smoothstep(.025,.073,p.y));c*=1.-.28*lip;c*=.76+.16*smoothstep(-.08,.06,p.y)+.08*n.y;c+=lt*.14*bxE(abs(p.y+.060)-.0016,px);c=mix(c,ll*.77+vec3(.2),syPress*.17);float bi=clamp(floor((pos.x+.327)/.035-.5),0.,19.),bd=mod(bi,7.);vec2 keyShadow=pos.xy-vec2(-.289+.035*bi,-.034);if(abs(bd-2.)>.4&&abs(bd-6.)>.4)c*=.56+.44*smoothstep(-.001,.004,bxBox(keyShadow,vec2(.011,.044),.004));c*=.75+.25*smoothstep(-.010,.006,-p.y+.069);c+=ll*.42*syPress*bxE(abs(p.y+.068)-.002,px);float sh=.5+.5*cos(10.*pos.x+4.*pos.y+r.x);c*=.91+.09*sh;}
      if(m==146){c=vec3(.009)+mt*(.15+.36*(1.-abs(h.n.z)));c+=lt*.25*bxE(abs(p.y+.035)-.0015,px);c+=ll*syBP*.13;c+=lt*.16*bxE(abs(p.x+.007)-.001,px);float sheen=exp(-pow((p.y+.026*r.y+.017)*46.,2.));c+=lt*(.045+.17*sheen)*max(h.n.z,0.);c+=ll*.53*syBP*bxE(abs(p.y+.031)-.0021,px);}
      if(m==147){kR=.016;kA=lB.y+syCol*.67+syRow;kTr=mix(lb*.54,lt*.45,syRow);kTr+=lt*.62*bxE(abs(length(p.xy)-.0133)-.0013,px);}
      if(m==148){vec2 u=p.xy;float win=bxE(bxBox(u,vec2(.112,.042),.004),px);float ang=38.*u.x+lB.x;float wave=.024*mix(sin(ang),sin(ang)+.27*sin(ang*3.),lB.w);float trace=abs(u.y-wave)/(1.+.6*abs(cos(ang)));c=mix(mt*.52,vec3(.006)+ll*(.036+.04*bxDF+.02*bxKR+.051*(bxLn(u.x,.027,px)+bxLn(u.y,.018,px))+.94*bxE(trace-.0019,px)+.17*exp(-trace*142.)),win);c+=lt*.31*bxE(abs(bxBox(p.xy,vec2(.114,.044),.005))-.001,px);c+=ll*.39*bxLed(length(p.xy-vec2(.105,-.037)),.0018,px);}
      if(m==149){float angle=atan(p.y/.050,p.z/.044)+2.9*mix(lB.z,lB.w,syWheel);c=vec3(.012)+mt*(.08+.17*bxLn(angle*.041,.009,px));c+=ll*.60*bxE(abs(sin(angle))*.045-.0024,px);c+=ll*.48*bxE(abs(sin(angle))*.044-.003,px);}
      if(m==150){c=mt*.72+ll*.19*bxE(abs(p.y)-.0017,px);}
      }
      // M0DULAR · seven-module patch rack
#ifdef PHONE
        }
      }else{
        if(K<12){
#endif
      if(K==8){
      if(m==161){c*=.69;}
      if(m==162){vec2 u=p.xy;float stripe=bxE(bxBox(u-vec2(0.,.157),vec2(.040,.008),.002),px);c*=.42+.37*fract(mdI*.618);c+=lb*(.09+.25*fract(mdI*.382));c=mix(c,mt*.40,stripe);c+=lt*.55*stripe*bxLn(u.x,.005,px);vec2 j=u-vec2(0.,-.109+.06*mdJ);c*=.44+.56*smoothstep(.014,.024,length(j-vec2(.003,-.003)));float led=length(vec2(u.x-.030,u.y-.012));c+=ll*(.28+.91*lB.x+.45*lB.y*abs(sin(lA.x+mdI)))*bxLed(led,.0045,px);
 float groove=bxBox(vec2(u.x+.030,u.y+.05),vec2(.004,.063),.001);c=mix(c,vec3(.012),bxE(groove,px));c+=lt*.42*bxLn(u.y,.014,px)*bxE(groove+.001,px);c=mix(c,mt*.28+c*.18,step(.5,mod(mdI,3.))*step(mod(mdI,3.),1.5)*.85);float bore=length(pos.xy-vec2(mdX,-.109+.060*mdJ));c=mix(c,vec3(.003)+lt*.035,bxE(bore-.011,px));vec2 signet=u-vec2(-.006,-.151);c+=ll*(.22+.54*lB.y+.29*sin(mdI+lA.x))*bxE(bxBox(signet,vec2(.021,.003),.002),px);float etch=bxE(abs(u.x+.78*mdHalf)-.001,px);c+=lt*.28*etch*bxE(abs(u.y)-.139,px);float scale=bxLn(bxAg(u-vec2(.011,.116))*.031,.006,px)*bxE(abs(length(u-vec2(.011,.116))-.030)-.0022,px);c+=lt*.51*scale*step(mod(mdI,3.),1.5);}
      if(m==164){c=mt*.72;sP=vec2(fract((pos.x+.326)/.107+.5)*.107-.0535,p.y);c*=.65+.35*smoothstep(-.010,.010,p.y);sP=vec2(pos.x-mdX,p.y);}
      if(m==165){kR=.019+.005*mdRow;kA=lA.y+mdI*.87+mdRow;kTr=mix(lb*.36,lt,.43+.28*mdRow);kTr=mix(lt*.43,lb*.33,mod(mdI,2.));kTr+=lt*.69*bxE(abs(length(p.xy)-kR*.81)-.0014,px);kTr+=lt*.19*max(n.y,0.);}
      if(m==166){float rr=length(p.xy);c=mt*(.64+.39*bxE(abs(rr-.011)-.0016,px));c=mix(c,vec3(.004),bxE(rr-.008,px));c+=ll*.19*bxE(abs(rr-.007)-.0011,px);c=mix(c,mt*.73,bxE(abs(length(p.xy)-.012)-.0017,px));}
      if(m==168){c=lb*(.34+.50*max(n.y+.53*n.z,0.))+mt*.15;float tracer=pow(max(0.,dot(n,normalize(vec3(-.41,.59,.70)))),13.);c+=mix(lt,ll,.37)*(.11+.19*tracer)*tracer;}
      if(m==169){c=ll*(.34+.55*max(n.y+.55*n.z,0.))+mt*.09;float tracer=pow(max(0.,dot(n,normalize(vec3(-.41,.59,.70)))),13.);c+=mix(lt,ll,.37)*(.11+.19*tracer)*tracer;}
      if(m==170){c=lt*(.24+.61*max(n.y+.60*n.z,0.))+lb*.19;float tracer=pow(max(0.,dot(n,normalize(vec3(-.41,.59,.70)))),13.);c+=mix(lt,ll,.37)*(.11+.19*tracer)*tracer;}
      if(m==171){c=mix(ll,lb,.54)*(.29+.68*max(n.y+.51*n.z,0.))+mt*.09;float tracer=pow(max(0.,dot(n,normalize(vec3(-.41,.59,.70)))),13.);c+=mix(lt,ll,.37)*(.11+.19*tracer)*tracer;}
      if(m==172){c=mt*.68;c*=.55+.45*bxLn(p.z,.004,px);c=mix(c,vec3(.016)+lb*.19,bxE(abs(p.z-.009)-.004,px));c+=lt*.43*bxE(abs(p.z+.007)-.0013,px);c+=ll*.30*bxE(abs(p.z-.006)-.0013,px);}
      if(m==173){vec2 u=p.xy;float d=bxBox(u,vec2(mdHalf*.77,.024),.004),v=u.y-.012*sin(79.*u.x+lA.x+.7*mdI)*(.55+.45*lB.y);c=mix(mt*.64,vec3(.008)+ll*(.035+.88*bxE(abs(v)-.0017,px)+.07*bxLn(u.x,.011,px)),bxE(d,px));}
      }
      // S4MPL · flywheel sampler
      if(K==9){
      if(m==182){vec2 u=pos.xy;float dock=bxBox(u-vec2(-.177,-.085),vec2(.151,.110),.012);c=mix(c,c*.29+mt*.10,bxE(dock,px));c+=lt*.48*bxE(abs(dock+.004)-.0016,px);c*=.52+.48*smoothstep(.124,.145,length(u-smHub-vec2(.005,-.008)));c+=lt*.48*bxLn(bxAg(u-smHub)*.147,.008,px)*bxE(abs(length(u-smHub)-.149)-.003,px);vec2 sig=u-vec2(.149,.178);float tag=bxBox(sig,vec2(.088,.013),.002);c=mix(c,mt*.29,bxE(tag,px));c+=lt*.78*bxLn(sig.x,.009,px)*bxE(abs(sig.y)-.002,px)*bxE(abs(sig.x)-.056,px);float spine=bxBox(u-vec2(.008,-.074),vec2(.019,.107),.004);c=mix(c,mt*.23,bxE(spine,px));float si=clamp(floor((u.y+.153)/.018+.5),0.,8.);vec2 l=u-vec2(.008,-.153+.018*si);c=mix(c,ll*(.06+smoothstep(si,si+.6,(5.+3.*sin(lA.x*6.283)))),bxE(bxBox(l,vec2(.009,.004),.001),px));c*=.56+.44*smoothstep(.001,.008,bxBox(u-smPad-vec2(.004,-.006),vec2(.028,.022),.005));}
      if(m==184){c=vec3(.012)+mt*.28;c+=ll*.56*bxE(abs(length(p.xy)-.136)-.0016,px);}
      if(m==185){float rad=length(p.xy),ang=bxAg(p.xy),v=abs(n.z);float grain=bxLn(rad,.0034,px),wedge=pow(abs(cos(bxAg(pos.xy-smHub)-.42-r.y*.74)),9.);c=mt*(.12+.68*wedge+.115*grain)+lb*.10;c*=.48+.52*mix(bxLn(ang*.127,.006,px),1.,v);c+=lt*.69*bxE(abs(rad-.122)-.0017,px);c+=ll*.57*bxE(bxSeg(p.xy,vec2(-.116,0.),vec2(-.096,0.))-.002,px);c*=.79+.21*bxE(rad-.105,px);c+=lt*.37*bxE(abs(rad-.106)-.0012,px);float cut=abs(bxBox(p.xy-vec2(-.032,0.),vec2(.019,.002),.001));c=mix(c,vec3(.02),bxE(cut-.001,px));}
      if(m==186){float rr=length(p.xy)/.024,band=pow(abs(n.y+.30*n.x),2.);c=vec3(.009)+mt*(.085+.42*band+.13*rr)+lt*.25*bxE(abs(rr-.90)*.024-.0012,px);}
      if(m==187){vec2 a=p.xy/vec2(.182,.055);float x=a.x*.5+.5,win=bxE(bxBox(p.xy,vec2(.182,.055),.006),px),row=sign(a.y);float amp=.065+(.036+.32*pow(abs(sin(8.*x+1.7*lA.w)*cos(3.*x+lA.w)),1.7))*abs(sin(101.*x+2.*sin(15.*x+lA.w)+row*.62));
 float w=bxE((abs(a.y-row*.45)-amp)*.055,px);float region=step(min(lA.y,lA.z),x)*step(x,max(lA.y,lA.z));vec3 crt=vec3(.008)+ll*(.025+.04*bxDF+.02*bxKR+.074*region+.045*bxLn(p.x,.024,px));crt+=mix(ll,lt,.39+.32*row)*w*(.83+.21*sin(lA.x*6.283));
 crt=mix(crt,lt*.87+.09,bxE(min(abs(x-lA.y),abs(x-lA.z))*.364-.0013,px));crt=mix(crt,ll*1.27+.24,bxE(abs(x-lA.x)*.364-.0021,px));c=mix(mt*.44,crt,win);float line=bxE(abs(abs(a.y)-.45)*.055-.0007,px);c+=lt*.14*line*win;float ticks=bxLn(x*.364,.012,px)*bxE(abs(a.y+.9)*.055-.002,px);float xa=min(abs(x-lA.y),abs(x-lA.z));float flag=bxE((xa-.021*max(0.,(a.y-.57)/.36))*.364,px)*step(.57,a.y);c=mix(c,lt*.92,win*max(.44*ticks,flag));}
      if(m==188){float shell=bxE(bxBox(p.xy,vec2(.022,.017),.005),px);c=vec3(.015)+mt*.16+mix(lb*.19,ll*(1.15),smBit)*shell;c+=lt*.20*bxE(abs(p.y-.015)-.001,px);float rr=bxBox(p.xy,vec2(.0215,.0155),.003);c+=lt*.25*bxE(abs(rr)-.001,px);c*=.78+.22*smoothstep(-.021,.019,p.y);}
      if(m==189){kR=.030;kA=4.6*clamp(fract(lB.z)/.49,0.,1.)-2.3;kTr=mix(lb*.42,lt,.4);kTr=mix(lt*.43,lb*.38,.4)+lt*.58*bxE(abs(length(p.xy)-.026)-.0015,px);kLi=ll+.23;}
      if(m==190){c=mix(mt*.41,vec3(.004),bxE(bxBox(p.xy,vec2(.111,.006),.003),px));c+=lt*.70*bxE(abs(p.y+.006)-.001,px)*bxE(abs(p.x)-.096,px);}
      }
      // C60 · open-window cassette
      if(K==10){
      if(m==201){float seam=bxE(abs(p.z+.002)-.0024,px);c=mix(c,vec3(.005),seam*(1.-abs(h.n.z)));c+=lt*.43*bxE(abs(p.z-.003)-.0013,px)*(1.-abs(h.n.z));}
      if(m==202){vec2 u=pos.xy;float win=bxBox(u-vec2(0.,.002),vec2(.302,.103),.039);c=mix(c,mt*.78,bxE(abs(win)-.002,px));float belt=bxBox(u-vec2(0.,.148),vec2(.317,.047),.008);c=mix(c,c*.23+mt*.11,bxE(belt,px));sP=abs(u)-vec2(.342,.202);c+=lt*.35*bxLn(u.x,.009,px)*bxE(abs(u.y+.122)-.0025,px)*bxE(abs(u.x)-.268,px);float crest=bxBox(u-vec2(.319,-.127),vec2(.014,.021),.003);c=mix(c,mt*.40,bxE(crest,px));c+=lt*.48*bxLn(u.y,.007,px)*bxE(crest+.004,px);float rim=bxBox(u,vec2(.362,.215),.012);c*=1.-.26*bxE(abs(rim)-.0018,px);}
      if(m==204){c=vec3(.006)+mt*(.019+.047*bxLn(p.x+p.y*.42,.019,px));float index=bxLn(p.x,.021,px)*bxE(abs(p.y-.082)-.004,px)*bxE(abs(p.x)-.093,px);c+=lt*.65*index;}
      if(m==205){float rad=length(p.xy),an=bxAg(p.xy);float ribbon=pow(abs(cos(an+1.11+.72*r.y)),7.);c=(lt*.22+lb*.12)*(.28+.52*ribbon)+mt*(.03+.085*bxLn(rad,.0029,px));c=mix(c,lt*.46,bxE(abs(rad-ctPack+.0017)-.0012,px));}
      if(m==206){float rad=length(p.xy),ag=bxAg(p.xy);c=mix(mt*.58,vec3(.65)+lt*.23,bxE(rad-.034,px));c*=.80+.20*smoothstep(-.3,.8,h.n.y+h.n.z*.5);c=mix(c,vec3(.018)+lb*.10,bxE(abs(rad-.029)-.0024,px)*bxE(abs(sin(ag*3.))-.32,px));c+=lt*.53*bxE(abs(rad-.038)-.0014,px);}
      if(m==207){c=mt*.30+lb*(.38+.23*max(n.y+.36*n.z,0.));c*=.84+.16*bxLn(p.y,.007,px);sP=p.xy-vec2(0.,.003);float dial=bxBox(p.xy-vec2(0.,-.026),vec2(.053,.010),.004);c=mix(c,vec3(.011),bxE(dial,px));c+=lt*.36*bxLn(p.x,.009,px)*bxE(dial+.003,px);float ridge=bxE(abs(abs(p.x)-.082)-.0017,px)*bxE(abs(p.y+.003)-.031,px);c+=lt*.38*ridge;}
      if(m==208){c=mt*.26+vec3(.006);}
      if(m==209){c=mix(mt*.55,lt*.54+vec3(.15),.55);float rule=bxE(abs(fract(p.y/.012+.5)-.5)*.012-.00055,px)*bxE(abs(p.x-.052)-.217,px);c=mix(c,lb*.16,rule*.78);c=mix(c,lb*.76,bxE(bxBox(p.xy+vec2(.244,0),vec2(.034,.029),.003),px));vec2 mark=p.xy+vec2(.244,0.);c+=lt*.81*bxE(min(abs(mark.y-.48*mark.x),abs(mark.y-.48*mark.x-.010))-.0017,px)*bxE(bxBox(mark,vec2(.019,.018),.001),px);float edge=bxBox(p.xy,vec2(.303,.037),.002);c*=.80+.20*smoothstep(-.001,.004,-edge);}
      if(m==210){c=mt*.64;c=mix(c,vec3(.008),bxE(length(p.xy)-.004,px));c+=lt*.31*bxE(abs(length(p.xy)-.009)-.001,px);}
      if(m==211){c=mt*.90+lt*.23;}
      if(m==212){c=vec3(.016)+lt*.11*(.52+.43*bxLn(p.x,.003,px));}
      }
      // FOLIO · record and foil sleeve
      if(K==11){
      if(m==221){c=mix(c,lt*.19,.37);}
      if(m==222){vec2 u=p.xy;float face=abs(h.n.z);float rad=length((u-vec2(-.178,.104))*vec2(.80,1.));float rays=bxE(abs(fract(rad/.038+.5)-.5)*.038-.0058,px);float poster=bxE(bxBox(u,vec2(.216),.001),px);
 vec3 dye=mix(lb*.13,lb*(.60+.26*smoothstep(-.21,.22,u.y-.37*u.x)),smoothstep(-.145,.145,u.x+u.y*.7));vec3 foil=mt*(.40+.48*exp(-pow(4.8*(u.y+.71*u.x-r.y*.27),2.)))+ll*.15;
 dye=mix(dye,c*(.58+.30*smoothstep(-.18,.16,u.y+.26*u.x)),.43);float az=bxAg(u-vec2(-.178,.104));foil*=.47+.59*pow(abs(cos(az+.72*r.y-.39*r.x)),3.);foil+=ll*.19*bxE(abs(fract(rad/.038+.5)-.5)*.038-.0013,px);dye=mix(dye,foil,rays*bxE(u.y-.123+.29*u.x,px));float cut=bxE(abs(u.x+.55*u.y-.059)-.022,px);dye=mix(dye,mix(ll*.37,mt*.73+.23*ll,smoothstep(-.16,.18,u.y+.73*r.y)),cut);
 dye*=.92+.08*bxLn(u.y+.20*u.x,.003,px);c=mix(c,dye,face*poster);c+=lt*.54*bxE(abs(bxBox(u,vec2(.219),.001))-.001,px);vec2 print=u-vec2(.128,.165);float field=bxE(bxBox(print,vec2(.061,.023),.002),px);c=mix(c,lb*.16,field);c+=lt*.64*bxLn(print.x,.007,px)*bxE(abs(print.y-.005)-.002,px)*field;c+=ll*.51*bxE(bxBox(print+vec2(.018,.011),vec2(.031,.0015),.001),px);}
      if(m==224){float rad=length(p.xy),ag=bxAg(pos.xy-foDisc);float wedges=pow(abs(cos(ag+.42+.94*r.y)),12.),groove=bxLn(rad+.0004*sin(bxAg(p.xy)*2.),.0022,px);float band=bxE(abs(rad-.151)-.0021,px)+bxE(abs(rad-.194)-.0014,px);c=vec3(.006)+mt*(.038+.57*wedges)*(.62+.44*groove)+ll*.065*wedges;c*=1.-.53*band;c+=lt*.27*bxE(abs(rad-.221)-.001,px);float trail=bxE(abs(rad-.2065)-.0013,px);c+=mt*.14*trail*bxE(abs(sin(bxAg(p.xy)*.5+.82))-.28,px);float az2=bxAg(p.xy);c+=mt*.17*pow(abs(cos(ag-.62+.55*r.y)),23.)*bxLn(rad,.0035,px);c=mix(c,lt*.49,bxE(abs(rad-.212)-.0009,px)*bxE(abs(az2-.43)-.052,px));}
      if(m==225){float rad=length(p.xy);float split=bxE(p.x+.63*p.y-.009,px);c=mix(lb*.85,ll*.68,split);c=mix(c,mt*.72,bxE(abs(rad-.059)-.0018,px));float pin=bxBox(p.xy-vec2(.025,0.),vec2(.020,.006),.002);c=mix(c,vec3(.009),bxE(pin,px)*bxLn(p.y,.0036,px));float id=bxBox(p.xy+vec2(.027,.017),vec2(.017,.009),.001);c=mix(c,lt*.86,bxE(id,px)*bxLn(p.y,.004,px));c+=lt*.66*bxE(bxBox(p.xy-vec2(0.,.042),vec2(.022,.0024),.001),px);}
      if(m==226){c=lt*(.24+.24*bxLn(p.z,.004,px))+lb*.12;c*=.65+.35*bxE(abs(p.z)-.004,px);}
      if(m==227){c=mix(lt*.58,lb*.26,.46)*(.83+.17*bxLn(p.y+.17*p.x,.003,px));c*=.71+.29*smoothstep(-.019,.006,p.x-.223);}
      }
      // SCAN · six-program display deck
#ifdef PHONE
        }else{
#endif
      if(K==12){
      if(m==241){if(h.n.y>.42){vec2 v=vec2(abs(fract(p.x/.021+.5)-.5)*.021,p.z+.003);float vent=bxE(bxBox(v,vec2(.0035,.031),.002),px)*bxE(abs(p.x)-.302,px);c=mix(c,vec3(.009)+lt*.031,vent);}}
      if(m==242){vec2 u=pos.xy;float shelf=bxBox(u-vec2(0.,-.103),vec2(.341,.037),.007);c=mix(c,c*.42+mt*.065,bxE(shelf,px));c+=lt*.43*bxE(abs(shelf)-.0015,px);vec2 kk=u-vec2(scX,-.104);c*=.48+.52*smoothstep(.019,.027,length(kk-vec2(.004,-.005)));c+=lt*.54*bxLn(bxAg(kk)*.024,.006,px)*bxE(abs(length(kk)-.024)-.002,px);float ix=clamp(floor((u.x+.251)/.088+.5),0.,5.);vec2 lamp=u-vec2(-.251+.088*ix,-.0685);float on=1.-smoothstep(0.,1.,abs(mod(lA.x-ix+3.,6.)-3.));c=mix(c,ll*(.055+1.18*on),bxE(bxBox(lamp,vec2(.014,.0027),.002),px));float id=bxBox(u-vec2(-.314,-.102),vec2(.013,.023),.002);c=mix(c,mt*.27,bxE(id,px));c+=lt*.62*bxLn(u.y,.008,px)*bxE(id+.004,px);}
      if(m==244){vec2 uv=p.xy/vec2(.319,.081)*.5+.5;float ap=bxE(bxBox(p.xy,vec2(.319,.081),.006),px),t=lA.z,v=clamp(lA.y,0.,1.),md=mod(floor(lA.x)+step(uv.x,smoothstep(.10,.90,fract(lA.x))),6.);
 vec3 face=vec3(.004)+lb*.034+ll*(.04*bxDF+.02*bxKR+.02*BMMP);float sig=0.,accent=0.;
 if(md<.5){vec2 g=uv*vec2(16,4),i=floor(g),f=(fract(g)-.5)*vec2(.0399,.0405);float cell=bxE(bxBox(f,vec2(.016,.013),.002),px);float note=step(.05,sin(i.x*2.49+i.y*4.07));float pos=mod(floor(t*2.)+smoothstep(.70,1.,fract(t*2.)),16.);float col=1.-smoothstep(.08,.92,abs(mod(i.x-pos+8.,16.)-8.));sig=cell*(.050+.72*note*(.42+.58*v));accent=col*(.24+.71*cell)+.38*cell*note*step(2.5,i.y);sig*=1.-.29*step(2.5,i.y); }
 else if(md<1.5){float a=uv.x*15.+t;float wave=.50+(.07+.30*v)*(sin(a)+.24*sin(2.9*a+.4));float line=abs(uv.y-wave)*.162/(1.+.55*abs(cos(a)));sig=bxE(line-.0018,px)+.22*exp(-line*119.);vec2 tick=abs(fract(p.xy/vec2(.039,.026)+.5)-.5)*vec2(.039,.026);accent=.17*bxE(min(tick.x,tick.y)-.00068,px); }
 else if(md<2.5){float x=floor(uv.x*23.),am=.84*clamp(.08+.72*bxBand(floor(x*.348))+.3*v*abs(sin(x*1.1+t*.9)),0.,1.);float bar=bxE(abs(fract(uv.x*23.)-.5)*.0277-.0101,px);sig=bar*bxE((uv.y-.08-am)*.162,px)*step(.075,uv.y)*(.72+.28*bxLn(p.y,.010,px));accent=bar*bxE(abs(uv.y-.12-am)*.162-.002,px);}
 else if(md<3.5){vec2 g=vec2(uv.x*5.+t*.25,uv.y*5.);float row=floor(g.y),x=g.x+row*.61,len=.30+.58*fract(sin(floor(x)*3.7+row*5.)*17.8);vec2 f=vec2((fract(x)-len*.5)*.1276,(fract(g.y)-.5)*.0324);float event=bxE(bxBox(f,vec2(len*.059,.010),.002),px);sig=event*(.28+.50*fract(row*.57)+.19*v);accent=event*(.16+.40*mod(row,2.))+event*bxLn(f.x,.008,px)*.26+bxE(abs(uv.x-.37)*.638-.0015,px);}
 else if(md<4.5){vec2 g=uv*vec2(8,2),i=floor(g),f=(fract(g)-.5)*vec2(.0798,.081);float a=2.35*sin(.43*t+i.x*.61+i.y)*(.65+.35*v);float r=length(f);sig=bxE(abs(r-.024)-.0018,px)*(.23+.72*step(bxAg(f),a));accent=bxE(bxSeg(f,vec2(0),.021*vec2(cos(a),sin(a)))-.0017,px);}
 else{vec2 g=uv*vec2(16,5),i=floor(g),f=(fract(g)-.5)*vec2(.0399,.0324);float on=smoothstep(.28,.48,sin(i.x*1.27+i.y*2.81+t*.54));sig=bxLed(length(f),.005,px)*(.10+on*(.48+.52*v));accent=.13*bxE(abs(f.y)-.0011,px)*step(abs(i.y-mod(floor(t),5.)),.1)+.21*bxE(abs(f.x)-.0011,px)*step(abs(i.x-mod(floor(t*1.7),16.)),.1);}
 face+=vec3(.015)*bxE(abs(uv.y-.055)*.162-.0006,px);face+=mix(ll,ll*.62+lt*.37,.35*uv.y)*sig+mix(lt,lb,.29)*accent*1.21;face*=.95+.05*bxLn(p.y,.0034,px);c=mix(mt*.36,face,ap);}
      if(m==245){kR=.019;kA=lA.z*.24+scI*.71;kTr=mix(lt*.34,lb*.46,mod(scI,2.));kTr+=lt*.63*bxE(abs(length(p.xy)-.016)-.0011,px);}
      if(m==246){kR=.033;kA=lA.w*4.8-2.4;kTr=mt*.65;kTr=mix(lt*.33,lb*.36,.67)+lt*.58*bxE(abs(length(p.xy)-.029)-.0015,px);vec2 hand=vec2(sin(kA),cos(kA));kTr+=lt*.53*bxE(bxSeg(p.xy,hand*.009,hand*.026)-.0027,px);kLi=ll+vec3(.16);}
      if(m==247){c=mt*.55;sP=vec2(p.x,abs(p.y)-.121);c=mix(c,vec3(.012),bxE(bxBox(p.xy,vec2(.003,.069),.002),px));c+=lt*.40*bxE(abs(p.x+.011)-.001,px)*bxE(abs(p.y)-.105,px);c*=.84+.16*smoothstep(-.135,.13,p.y+.03*r.y);}
      if(m==248){float rim=bxBox(p.xy,vec2(.319,.081),.006);c=mt*(.27+.53*exp(-abs(rim-.005)*400.))+lb*.12;c+=lt*.42*bxE(abs(rim-.002)-.001,px);float join=bxE(abs(abs(p.x)-.308)-.0009,px)*bxE(abs(abs(p.y)-.087)-.003,px);c*=1.-.42*join;}
      }
      // BALLISTIC · twin moving-coil bridge
      if(K==13){
      if(m==261){if(h.n.y>.3){vec2 v=vec2(abs(fract(p.x/.020+.5)-.5)*.020,abs(fract((p.z+.009)/.020+.5)-.5)*.020);float band=bxE(bxBox(p.xz,vec2(.310,.067),.012),px);float bore=length(v);c+=lt*.25*bxE(abs(bore-.0069)-.0009,px)*band;c=mix(c,vec3(.004)+lt*.027,bxE(bore-.0056,px)*band);}if(h.n.y>.3){float seam=bxBox(p.xz,vec2(.327,.074),.010);c*=.54+.46*(1.-bxE(abs(seam)-.0015,px));c+=lt*.36*bxE(abs(seam+.0035)-.0009,px);}}
      if(m==262){vec2 u=pos.xy;float cut=bxBox(u,vec2(.282,.116),.013);c=mix(c,c*.30+mt*.077,bxE(cut,px));c+=lt*.59*bxE(abs(cut+.003)-.0014,px);float d=length(u-vec2(vuX+.004,-.006));c*=.47+.53*smoothstep(.104,.121,d);sP=abs(u)-vec2(.389,.102);float spine=bxBox(u,vec2(.024,.088),.004);c=mix(c,mt*.30,bxE(spine,px));float seg=clamp(floor((u.y+.062)/.018+.5),0.,7.);vec2 bar=vec2(abs(u.x)-.008,u.y+.062-.018*seg);c=mix(c,ll*(.04+.79*smoothstep(seg,seg+1.,8.*mix(lA.x,lA.y,step(0.,u.x)))),bxE(bxBox(bar,vec2(.004,.005),.001),px));float axis=bxE(abs(abs(u.x)-.3)-.017,px)*bxE(abs(u.y+.053)-.012,px);c+=lt*.43*bxLn(u.x,.008,px)*axis;float h=clamp((u.y+.008)/.077,-1.,1.),hx=asd*(.351+.022*(1.-h*h))+.006;float shade=length(u-vec2(hx,.077*h-.008))-.010;c*=.58+.42*smoothstep(-.002,.013,shade);}
      if(m==264){float rad=length(p.xy);c=mt*(.36+.48*smoothstep(.102,.112,rad));c+=lt*.47*bxE(abs(rad-.1085)-.0013,px);c*=.88+.12*bxLn(bxAg(p.xy)*.11,.005,px);float az=bxAg(p.xy);c+=lt*.39*pow(abs(cos(az-.60+r.x*.29)),8.)*bxE(abs(length(p.xy)-.1095)-.002,px);}
      if(m==265){float rad=bxBox(p.xy,vec2(.1,.068),.012);c=mt*.19;mU=p.xy/.095;mS=.095;mW=bxE(rad,px);mN=mix(lA.x,lA.y,step(0.,pos.x));mL=.55+.20*mix(lA.z,lA.w,step(0.,pos.x));}
      if(m==266){c=mt*(.34+.38*max(n.z,0.));c+=lt*.52*bxE(abs(abs(p.y)-.0075)-.0013,px);c*=.85+.15*bxLn(p.x,.0045,px);}
      if(m==267){float d=length(p.xy),peak=mix(lA.z,lA.w,step(0.,pos.x));c=mix(mt*.42,vec3(.014)+ll*(.14+1.52*peak),bxLed(d,.0076,px));c+=vec3(.29)*peak*bxE(d-.0039,px);}
      if(m==268){c=mt*.62+lt*.22*max(n.y,0.);}
      if(m==269){c=mix(lt*.37,vec3(.052),bxE(bxBox(p.xy,vec2(.027,.0034),.001),px));c+=lt*.66*bxLn(p.x,.0045,px)*bxE(abs(p.y)-.001,px);}
      if(m==270){c=vec3(.012)+mt*(.045+.13*max(n.y,0.));c+=lb*.33*smoothstep(.020,.045,p.z);}
      }
      // LEGATO · beamed chrome pair
      if(K==14){
      if(m==281){float line=abs(p.y-.028);c=mix(c,mt*.67,bxE(line-.0011,px));float plate=bxE(bxBox(vec2(p.x-.078,p.y-.013),vec2(.057,.009),.003),px)*step(.65,h.n.z);c=mix(c,mt*.43,plate);c+=lt*.61*bxLn(p.x,.007,px)*plate*bxE(abs(p.y-.013)-.002,px);float f=bxE(bxBox(vec2(p.x+.106,p.y+.013),vec2(.057,.004),.001),px)*step(.65,h.n.z);c=mix(c,mt*.33,f);float border=bxBox(vec2(p.x,p.y),vec2(.241,.034),.006);c*=.66+.34*(1.-bxE(abs(border)-.0015,px)*abs(h.n.z));c+=lt*.25*bxE(abs(border+.003)-.0008,px)*abs(h.n.z);if(h.n.y>.38){vec2 top=p.xz;float island=bxBox(top,vec2(.228,.083),.015),shine=exp(-pow((top.x*.54+top.y+.13*r.y-.034)*11.,2.));c*=.36+.52*shine+.17*smoothstep(-.18,.23,top.x);c+=mt*.16*shine;c=mix(c,mt*.60,bxE(abs(island)-.0016,px));sP=abs(top)-vec2(.208,.065);}}
      if(m==284){vec3 view=normalize(r+vec3(.58*pos.x,.72*pos.y+.23*pos.x,0.));if(pos.y>noL.y-.030&&abs(h.n.z)>.8){float t=clamp((pos.x-noL.x)/(noR.x-noL.x),0.,1.),bow=mix(noL.y,noR.y,t)+.088*t*(1.-t);view=normalize(view+vec3(.38*(t-.5),4.6*(pos.y-bow),0.));}vec3 env=bxStu(view,ll);float rail=exp(-abs(view.y+.14*view.x-.11)*25.);c=lt*(.055+.16*max(n.y,0.))+(vec3(.37)+lt*.89)*env*(.72+.19*max(n.z,0.))+mt*.11+lt*.44*rail;float glancing=pow(1.-clamp(abs(dot(normalize(rd),h.n)),0.,1.),2.8);c+=lt*.16*glancing;float line=exp(-abs(view.x+.51*view.y+.60)*44.);c+=lt*.20*line;}
      if(m==285){c=mt*.16+ll*(.12+1.20*lA.y);c*=.41+.59*bxE(abs(p.y)-.0023,px);}
      if(m==286){c=mix(mt*.37,mt*.91,bxLn(p.z,.009,px));c+=lt*.35*bxE(abs(p.z)-.0019,px);}
      if(m==287){c=mt*.62+lt*.41*bxE(abs(length(p.xy)-.022)-.0015,px);float rim=abs(length(p.xy)-.018);c=mix(c,vec3(.019)+lt*.12,bxE(rim-.0013,px));}
      if(m==288){c=mt*.48+lt*(.42+.36*smoothstep(-.09,.13,p.x));}
      if(m==289){c=mt*.62+lt*.23*bxLn(p.z,.006,px);c+=lt*.39*bxE(abs(p.z+.008)-.0012,px);}
      }
      // AXIAL · cutaway coaxial monitor
      if(K==15){
      if(m==301){c*=.80+.20*max(n.y,0.);c+=lt*.42*bxE(abs(p.z-.071)-.0015,px)*(1.-abs(h.n.z));if(abs(h.n.x)>.65){vec2 g=p.zy;float recess=bxBox(g,vec2(.062,.261),.014);c=mix(c,c*.43+mt*.06,bxE(recess,px));c+=lt*.28*bxE(abs(recess+.003)-.001,px);c*=.86+.14*bxLn(p.y,.019,px)*bxE(recess,px);}}
      if(m==302){vec2 u=pos.xy;float r0=length(u-coHub);c=mix(c,c*.30+mt*.12,bxE(bxBox(u-vec2(0.,.037),vec2(.267,.264),.032),px));c+=lt*.47*bxE(abs(r0-.253)-.0017,px);float pr=length(vec2(abs(u.x)-.163,u.y+.247));c=mix(c,mt*.48,bxE(abs(pr-.050)-.004,px));sP=abs(u)-vec2(.256,.294);float plate=bxBox(u-vec2(0.,-.264),vec2(.060,.018),.005);c=mix(c,mt*.34,bxE(plate,px));c+=lt*.70*bxLn(u.x,.008,px)*bxE(abs(u.y+.264)-.004,px)*bxE(abs(u.x)-.039,px);vec2 local=u-coHub;float a=bxAg(local),at=floor(a/.785398+.5)*.785398;vec2 boss=local-.253*vec2(cos(at),sin(at));if(length(boss)<.014){sP=boss;c=mix(c,mt*.37,bxE(length(boss)-.0095,px));}float reflection=exp(-pow((u.y+.69*u.x+.17*r.y-.05)*5.3,2.));c*=.73+.27*reflection;c+=lb*.045*reflection;vec2 panel=u-vec2(0.,-.264);float j=clamp(floor(panel.x/.008+.5),-4.,4.);c+=ll*.49*smoothstep(j+4.,j+4.8,9.*lA.z)*bxE(bxBox(panel-vec2(j*.008,0.),vec2(.0021,.0035),.0008),px);}
      if(m==304){float rad=length(p.xy),v=clamp((rad-.204)/.034,0.,1.);float roundness=sin(v*3.14159);vec2 dir=p.xy/max(rad,.001);vec3 roll=normalize(vec3(dir*(-cos(3.14159*v)),.23+roundness));c=vec3(.009)+lt*(.026+.25*pow(max(dot(roll,normalize(vec3(-.54,.72,.48))),0.),3.));c+=mt*.15*bxE(abs(rad-.236)-.0014,px);c+=vec3(.023)*roundness*roundness*(.3+.7*lA.x);}
      if(m==305){cR=.211;cM=lA.x;}
      if(m==306){c=vec3(.010)+mt*(.10+.41*max(n.y+.39*n.z,0.));c*=.79+.21*bxLn(p.x-p.y,.004,px);}
      if(m==307){c=mt*(.28+.43*max(n.y+.44*n.z,0.))+lb*.09;c+=lt*.23*bxE(abs(p.x)-.0015,px);}
      if(m==308){c=mt*.44+lt*.12*max(n.z,0.);float slot=bxBox(vec2(abs(p.x)-.142,p.y),vec2(.033,.004),.003);c=mix(c,vec3(.007),bxE(slot,px));sP=vec2(abs(p.x)-.187,p.y);float lip=bxE(abs(abs(p.y)-.012)-.0009,px);c+=lt*.26*lip*bxE(abs(p.x)-.185,px);}
      if(m==309){c=mt*.46+lb*.18;float lip=bxBox(p.xy,vec2(.087,.045),.003);c+=lt*.64*bxE(abs(lip)-.0015,px);sP=abs(p.xy)-vec2(.087,.045);}
      if(m==310){c=vec3(.006)+mt*(.12+.43*max(dot(n,normalize(vec3(-.62,.54,.53))),0.));float fold=bxE(abs(p.z+.004)-.0015,px);c+=lt*.16*fold;float q=abs(p.z+.017);c+=lt*.20*bxE(q-.0010,px);}
      if(m==311){c=mt*.23+lt*(.20+.53*lA.y)+ll*(.05+.81*lA.y);}
      if(m==312){c=vec3(.004)+mt*(.07+.39*smoothstep(-.043,.036,p.z)*max(n.y,0.));c+=lt*.26*bxE(abs(p.z-.038)-.0013,px);float d=length(p.xy);c+=lt*.18*bxE(abs(d-.025)-.0016,px)*step(-p.z,.041);float depth=bxE(abs(p.z+.043)-.0023,px);c+=lt*.096*depth*bxLn(p.x+p.y*.37,.008,px);}
      if(m==313){float ang=bxAg(p.xy),a=fract((ang-lA.w)/6.28318+1.);float seg=bxE((abs(fract(a*42.)-.5)-.36)*.036,px),lit=1.-smoothstep(lA.z-.014,lA.z+.014,a);c=vec3(.008)+mt*.12+mix(ll,ll*.86+vec3(.11),seg)*seg*(.035+1.14*lit);}
      if(m==314){c=mt*.65+lt*.16*max(n.y,0.);}
      if(m==315){float rad=length(p.xy),theta=bxAg(p.xy);c=vec3(.007)+mt*(.027+.10*bxE(abs(sin(theta*4.))*.20-.015,px));c+=lt*.12*bxE(abs(rad-.189)-.0025,px);}
      }
#ifdef PHONE
        }
      }
#endif
      if(K==8&&(L==1||L==2))c*=jacketShadow;
      // the jobs
      if(sP.x<.5)c=bxScrew(sP,c,lt,px);
      if(kR>0.)c=bxKnob(p,kN,r,kR,kA,kTr,kLi,px);
      if(cR>0.){c=bxCone(p.xy,cR,cM,mix(lB.w,lB.z,step(3.5,float(K))),r,lt,ll,px);
        if(K==0){float u=length(p.xy)/cR,az=bxAg(p.xy);c=mix(c,lt*(.36+.32*cos(az-1.9)),exp(-abs(u-(.27+.17*cM))*14.)*(.34+.54*cM));
          c*=.89+.23*(bxLn(p.x+p.y,.004,px)+bxLn(p.x-p.y,.004,px))*.5;}}
      if(m==305){float rad=length(p.xy),an=bxAg(p.xy);float rib=exp(-abs(rad-(.088+.049*lA.x))*96.);c*=.60+.52*max(0.,cos(an-2.08+.64*lA.x));c+=lt*(.12+.34*lA.x)*rib;c+=mt*.12*bxLn(rad,.008,px);vec2 shadow=pos.xy-coHorn-vec2(.007,-.010);float sh=min(bxBox(shadow,vec2(.195,.018),.011),bxBox(shadow,vec2(.092,.050),.008));c*=.49+.51*smoothstep(-.001,.018,sh);}
      if(mW>0.)c=mix(c,bxMeter(mU,mN,mL,lt,ll,px/mS),mW);
      // ink (finish 3, the in-between style): the scene's flat colour steps on the 3D form and an ink line round every part
      if(iW>0.){float lv=dot(c,vec3(.2126,.7152,.0722));vec3 hu=c/max(max(c.r,max(c.g,c.b)),1e-3);
        vec3 bn=lb/max(max(lb.r,max(lb.g,lb.b)),1e-3);hu=mix(hu,bn,mix(.3,.85,step(float(L),2.5)*step(.5,float(L))));
        // (10 Dec) the flat colour steps no longer swallow the model: they lie over its own shading at a third, so knobs, cones, grooves and
        // screens keep their value steps; the ink line round every part stays
        c=mix(c,hu*mix(.16,mix(.55,1.05,step(.3,lv)),step(.07,lv))*(.55+.45*smoothstep(0.,.25,lv)),iW*.32);
        c=mix(c,BXK,iW*(1.-smoothstep(max(.0045,px*.9),max(.0045,px*.9)+px,-h.e)));}
    }
    float tS=(mix(.208,.158,step(3.5,float(K)))-ro.z)*iz;
    // the grilles: the loudspeaker's tweeter mesh, the boombox's perforated woofer grilles
    if(K==15)tS=(.149-ro.z)*iz;
    if((K==0||K==4||K==15)&&tS>0.&&tS<h.t){vec2 g=(ro+rd*tS).xy;float rS=.045,pS=.0041,meshWeight=1.;
      if(K==4){g=vec2(abs(g.x)-.302,g.y+.051);rS=.13;pS=.0052;g*=1.-.09*lA.x*(1.-smoothstep(0.,rS,length(g)));}else if(K==15){g-=vec2(0.,.043);rS=.226;pS=.0064;meshWeight=bxE(g.x+.036-.27*g.y,px)*(1.-bxE(bxBox(g-vec2(.010,.010),vec2(.084,.042),.002),px));}else g-=vec2(.109,.333);
      c=mix(c,bxScr(g,c,pS,px),meshWeight*bxE(length(g)-rS,px));
      if(K==15){vec2 loom=bxR2(.27)*g/pS,cell=abs(fract(loom+.5)-.5);float lod=1.-smoothstep(.19,.48,px/pS),weft=bxE((min(cell.x,cell.y)-.135)*pS,px);float pick=cos(3.14159*loom.x)*cos(3.14159*loom.y);vec3 yarn=lt*(.13+.14*(.5+.5*pick)*lod)+vec3(.009);c=mix(c,yarn,mix(.37,weft*.82,lod)*meshWeight*bxE(length(g)-rS,px));}}
    if(K==3){float tp=(.134-ro.z)*iz;
      if(tp<h.t){vec2 g=(ro+rd*tp).xy;float rt=step(0.,g.x);g.x=abs(g.x);
        float pk=sqrt(mix(.075*.075,.16*.16,mix(1.-lA.z,lA.z,rt)));vec2 hb=vec2(.203,.212),ro0=vec2(.279,-.029),dl=ro0-hb;
        float ln=length(dl),k=(pk-.023)/ln;vec2 dr=dl/ln,nm=dr*k+vec2(-dr.y,dr.x)*sqrt(max(0.,1.-k*k));
        float d=min(min(bxSeg(g,hb+nm*pk,ro0+nm*.023),bxSeg(g,ro0+vec2(.01,-.02),vec2(.132,-.094))),bxSeg(g,vec2(.132,-.094),vec2(0.,-.093)));
        float tpe=bxE(d-.0027,px);c=mix(c,mix(vec3(.42,.207,.08),lb*.6,.3)*(.78+.36*bxE(d-.001,px)),tpe);al=max(al,tpe);}}
    if(K==10){float tt=(.004-ro.z)*iz;vec2 v=(ro+rd*tt).xy;float side=step(0.,v.x),pk=sqrt(mix(.060*.060,.110*.110,mix(1.-lA.y,lA.y,side)));v.x=abs(v.x);vec2 h0=vec2(.153,.003),guide=vec2(.276,-.059),d=guide-h0,dr=normalize(d);float rel=(pk-.013)/length(d);vec2 nr=rel*dr+sqrt(max(0.,1.-rel*rel))*vec2(dr.y,-dr.x);float line=min(bxSeg(v,h0+pk*nr,guide+.013*nr),bxSeg(v,vec2(0.,-.072),vec2(.276,-.072)));if(tt<h.t)c=mix(c,mix(lt,lb,.49)*(.60+.38*bxE(line-.0006,px)),bxE(line-.0021,px));}
    // glass over the windows: the loudspeaker's level window, the amplifier's meters, the reel deck's meters, the boombox's tuner and door
    vec3 glassNormal=vec3(0.,0.,1.);float zG=.208;if(K==2)zG=.254;if(K==3)zG=.1345;if(K==4)zG=mix(.131,.143,step(fr.y,.085));
    if(K==5)zG=.079;
    if(K==6)zG=.068;
    if(K==7)zG=.065;
    if(K==8)zG=.065;
    if(K==9)zG=.071;
    if(K==10)zG=.040;
    if(K==12)zG=.092;
    if(K==13)zG=.124;
    float tG=(zG-ro.z)*iz;vec2 g=(ro+rd*tG).xy,gp=g;float gw=0.;
    if(K==0)gw=bxE(bxBox(g-vec2(.031,-.388),vec2(.06,.014),.004),px);
    if(K==2)gw=bxE(bxBox(g-vec2(mix(-.319,-.122,step(-.22,g.x)),-.072),vec2(.078,.061),.007),px);
    if(K==3){gp=vec2(abs(g.x)-.204,g.y+.224);gw=bxE(length(gp)-.086,px);}
    if(K==4)gw=max(bxE(bxBox(g-vec2(0.,.126),vec2(.443,.028),.004),px),bxE(bxBox(g-vec2(0.,-.042),vec2(.119,.055),.003),px));
    if(K==5){gp=g-vec2(mix(.206,.324,step(.265,g.x)),.116);gw=bxE(bxBox(gp,vec2(.048),.007),px);}
    if(K==6){gp=g-vec2(.222,.072);gw=bxE(bxBox(gp,vec2(.102,.054),.005),px);}
    if(K==7){gp=g-vec2(.268,.089);gw=bxE(bxBox(gp,vec2(.112,.042),.004),px);}
    if(K==8){gp=g-vec2(mdX,.117);gw=bxE(bxBox(gp,vec2(mdHalf*.77,.024),.004),px)*step(1.5,mod(mdI,3.));}
    if(K==9){gp=g-vec2(-.151,.131);gw=bxE(bxBox(gp,vec2(.182,.055),.006),px);}
    if(K==10){gp=g-vec2(0.,.002);gw=bxE(bxBox(gp,vec2(.299,.100),.038),px);}
    if(K==12){gp=g-vec2(0.,.037);gw=.79*bxE(bxBox(gp,vec2(.319,.081),.006),px);}
    if(K==13){gp=g-vec2(vuX,0.);gw=bxE(length(gp)-.099,px);}
    // the mids backlight the windows (meters, tuner, tape door, level window): THE SCREENS
    float gm=lA.y;if(K==2)gm=lB.z;if(K==3)gm=lB.w;if(K==4)gm=lB.x;
    if(K==7)gm=.025;
    if(K==8)gm=.03;
    if(K==9)gm=.04;
    if(K==10)gm=.045;
    if(K==12)gm=.03;
    if(K==13)gm=.035;
    if(K==13){vec3 b=vec3(.100,.100,.026),o=ro-vec3(vuX,0.,.122),v=rd/b,u=o/b;float ab=dot(v,v),bb=dot(u,v),dd=bb*bb-ab*(dot(u,u)-1.);gw=0.;if(dd>=0.){float t=(-bb-sqrt(dd))/ab;vec3 p=o+t*rd;if(t>0.&&p.z>=0.){tG=t;gp=p.xy;glassNormal=normalize(p/(b*b));gw=(.40+.20*pow(1.-abs(dot(glassNormal,normalize(rd))),2.))*bxE(length(p.xy)-.100,px);if(t<h.t)c+=lt*.14*pow(1.-abs(dot(glassNormal,normalize(rd))),3.);}}}
    if(gw>0.&&tG>0.&&tG<h.t){
      float lamp=gw*.3*clamp(gm+.8*clamp(lB.w*step(float(K),.5)+lB.z*step(abs(float(K)-4.),.5),0.,1.),0.,1.6);
#if HD>=1
      // Backlight the scale and display, leaving the printed ink and needles in front of the light.
      lamp*=mix(1.,.08+.92*smoothstep(.055,.34,max(c.r,max(c.g,c.b))),bxFinish(px/.031));
#endif
      c=bxGlass(c+ll*lamp,reflect(normalize(rd),glassNormal)*vw,gp,gw*(1.-iW*.6));
    }
    // the valves' glass, back to front
    if(K==2){for(int v=BM0;v<4;v++){float vi=mix(float(v),3.-float(v),step(ro.x,0.)),vb=step(1.,abs(vi-1.5));
      bxValve(ro,rd,vw,vec3((vi-1.5)*.198,.205+.057*vb,.064),.044+.017*vb,dot(lA,1.-step(vec4(.5),abs(vec4(vi)-vec4(0.,1.,2.,3.))))*lB.w,vb,h.t,px,ll,c,al);}}
    res=vec4(c*al,al+shadow*(1.-al));
  }
#endif
  return res;
}
// (9 Dec) THE GAME TABLES, generated by work/pass-2026-12-09/merc-game/gen.py: six games of 3 to 6 four-row blocks, each tiled with the six
// short pieces (one column left open), a drop order, a long piece whenever the stack nears the top, and the finale. bxGI: the pieces of
// all games from bxGIo[g]: type | rot<<3 | x<<5 | y<<9 | h<<14 (y: row from the well floor before any clear; h: the stack height once it
// lands). bxGC: per game (from bxGCo[g]) and row, five cells of piece numbers (6 bits, 63 empty) for columns 0-4 and 5-9. bxGNn: pieces
// per game. bxGM: the mid-game long pieces (999 = none). bxGO: per piece type and turn, its four cells and its one or two machines.
const int bxGIo[6]=int[6](0,38,86,114,172,220),bxGCo[6]=int[6](0,16,36,48,72,92),bxGNn[6]=int[6](38,48,28,58,48,38);
const int bxGI[258]=int[258](49414,49309,49386,49260,49185,66220,66802,66593,66669,100546,100386,100483,133770,133387,134308,133722,133686,134398,168061,184582,184515,184355,201356,131080,135722,136274,136419,135894,170210,170147,203546,202845,202797,203410,203885,203986,203809,133128,32770,32897,66058,65654,66101,66686,65761,65750,66782,100445,100397,116758,116898,116986,134174,184326,182954,183506,183393,184422,184485,184549,184394,201238,131368,135925,135861,136274,169985,170190,170109,170061,187070,203509,133416,138305,138381,138241,188550,188483,205386,205025,205938,204806,205014,205334,206046,135464,49157,49317,49370,49221,49414,66069,66326,66133,66738,100609,100413,100365,100526,117441,134317,134205,134157,134401,167997,167949,168162,168099,201386,201924,201493,201729,201793,131208,49413,66325,65565,65678,65654,66214,66686,66049,116997,115742,116801,133909,133249,133301,133121,134158,134206,184581,183437,184485,184389,184427,184326,201397,131304,135957,135702,136286,169985,186629,116968,120989,120941,120918,138005,138241,138401,138334,188677,188573,188525,205589,135400,140449,139266,139826,139798,140382,174337,174237,208129,207532,206954,206881,206870,207902,207986,137448,49158,49414,66070,65634,65731,66180,66166,66724,116742,133654,132338,133230,133732,133373,133325,134270,134397,134349,184326,201238,131144,135421,135331,135267,135786,135902,136338,186373,116808,120062,120933,137845,137409,137749,137398,137478,138430,138006,188422,205334,204930,204908,205057,205046,205498,205933,206078,135240,49349,49380,49218,66170,66756,66325,66134,65542,66070,100573,117013,133829,133222,133158,134381,133130,133750,168033,168189,166930,201484,131240,135370,135197,136402,135683,170178,169057,168973,186470,186650,203466,202781,204018,203308,203286,203382,133288);
const ivec2 bxGC[108]=ivec2[108](ivec2(17580311,8257),ivec2(51134743,532549),ivec2(52457943,1581381),ivec2(136344023,102261064),ivec2(187212453,220500555),ivec2(205300773,221549259),ivec2(205321253,288678796),ivec2(205325349,289739662),ivec2(306795903,323831058),ivec2(374691391,324093650),ivec2(375752255,325691094),ivec2(426087999,443135702),ivec2(528349247,477218653),ivec2(528615487,510777185),ivec2(562710847,511326305),ivec2(579488063,512637154),ivec2(17563648,404251073),ivec2(17580034,404251073),ivec2(51134594,404779461),ivec2(85213442,404783621),ivec2(153391755,573883148),ivec2(153657995,573887248),ivec2(306766539,573903888),ivec2(306766734,574952528),ivec2(323838927,794121492),ivec2(324625367,795170452),ivec2(325936087,795170452),ivec2(460174807,795186842),ivec2(511309596,1064687454),ivec2(528348956,1065748318),ivec2(613300581,1065748512),ivec2(613300581,1065752868),ivec2(647920363,1067883302),ivec2(664701677,1067883302),ivec2(715295469,1069206310),ivec2(715819885,1069214634),ivec2(453783552,68165697),ivec2(454832448,68690049),ivec2(454832448,68690433),ivec2(454848837,102269448),ivec2(1059627659,153404172),ivec2(1059631819,153408332),ivec2(1060959184,289723214),ivec2(1060963344,289727374),ivec2(1061758099,340870485),ivec2(1061762259,407983446),ivec2(1063888473,408778134),ivec2(1063888473,409040342),ivec2(51388546,98499),ivec2(51388871,16875845),ivec2(68194759,16875846),ivec2(102273609,17137990),ivec2(203989902,136438604),ivec2(203989902,186770252),ivec2(306246607,186770253),ivec2(306250767,187557010),ivec2(357647766,289842387),ivec2(357909914,424060371),ivec2(458573210,424060371),ivec2(460175002,426157527),ivec2(528619292,494376927),ivec2(545396508,578263008),ivec2(629545187,578263332),ivec2(630610147,579574052),ivec2(664980268,647756263),ivec2(681761582,698087912),ivec2(800512878,698088171),ivec2(801045422,698874603),ivec2(835935606,818150513),ivec2(886267254,818150515),ivec2(953384374,852229363),ivec2(954433015,852229368),ivec2(51200000,17056003),ivec2(51986434,17842501),ivec2(85540866,19427781),ivec2(102318210,170435015),ivec2(187548168,221565835),ivec2(204325385,221832076),ivec2(204587529,272696399),ivec2(255705673,272962639),ivec2(392098962,357914006),ivec2(392361107,358966679),ivec2(409138323,493196890),ivec2(442692819,494261914),ivec2(511440603,596510754),ivec2(528218203,597035042),ivec2(528218203,597051554),ivec2(528480353,630606116),ivec2(682097062,715831848),ivec2(698874279,715832104),ivec2(699922855,783203116),ivec2(767031783,784001837),ivec2(34087367,17039381),ivec2(50880968,84152341),ivec2(51143112,84951061),ivec2(51929608,85213461),ivec2(204526415,170168933),ivec2(205575119,170177253),ivec2(205575375,170451685),ivec2(272708819,238609125),ivec2(289764823,306783679),ivec2(289764953,307324351),ivec2(460166748,340886975),ivec2(460179228,341935679),ivec2(494274592,510240447),ivec2(496109731,511289343),ivec2(496117923,512096255),ivec2(613558499,562436095));
const ivec4 bxGM[6]=ivec4[6](ivec4(23,999,999,999),ivec4(24,34,999,999),ivec4(999,999,999,999),ivec4(24,30,42,999),ivec4(20,28,999,999),ivec4(21,999,999,999));
const ivec2 bxGO[28]=ivec2[28](ivec2(12816,192),ivec2(51264,528),ivec2(12816,192),ivec2(51264,528),ivec2(20800,288),ivec2(20800,288),ivec2(20800,288),ivec2(20800,288),ivec2(9488,152752),ivec2(22592,152976),ivec2(25876,148660),ivec2(38164,151953),ivec2(25872,169120),ivec2(20868,279828),ivec2(25872,164005),ivec2(20868,282897),ivec2(9492,168097),ivec2(38208,283920),ivec2(9492,165028),ivec2(38208,278805),ivec2(6208,148880),ivec2(25920,147636),ivec2(38168,156049),ivec2(25104,153776),ivec2(38160,147857),ivec2(8512,151728),ivec2(38976,157072),ivec2(25172,149684));
// ======== (9 Dec) THE GAME: a falling-blocks game that plays itself, every piece made of the wall's own gear ========
// Nothing is decided here: the six games are constant tables made offline (gen.py, see the README), and frame() sends one number,
// game * 64 + piece + the piece's progress. Pieces below the current one have landed, the current one slides, turns and drops on the
// sixteenths and lands on the beat. The stack climbs to a row or two under the top before a long piece clears the four bottom rows: they
// blink on the sixteenths, flash white-hot, burst into their trim colours, and the rows above tumble down and bounce. The finale's long piece
// falls on the same clock as the other long pieces, then the same in eighths, bigger: the score spins up, the cabinet's lights chase, the wall around it
// flashes, and what is left falls out through the floor. The cabinet stands in the real wall (dimmed, still playing); far out, cabinets stand
// in the wall side by side and above each other, each playing another game (mirrored or not) on the same clock.
struct BxG{vec3 col,lb,lt,ll,bc;vec4 po,h;vec2 q;float am,K,band,fl,bl,fin,wl,wf;};
BxG bxG0(){BxG G;G.col=vec3(0.);G.lb=G.col;G.lt=G.col;G.ll=G.col;G.bc=G.col;G.po=vec4(0.);G.h=vec4(.5);G.q=vec2(9.);G.am=1.;G.K=0.;G.band=0.;G.fl=0.;G.bl=0.;G.fin=0.;G.wl=0.;G.wf=0.;return G;}
// which machine fills a w x h block of cells: tall = speaker tower, 4 long = twin VU bridge or display deck, 3 long = synth / deck / bridge,
// 2 x 2 = monitor or reel deck, 2 long = amplifier / mixer / drum machine / modular / sampler / boombox, 1 x 1 = reel deck / monitor / turntable / cassette
const float bxGK2[6]=float[6](2.,5.,6.,8.,9.,4.),bxGK1[4]=float[4](3.,15.,1.,10.),bxGK3[3]=float[3](7.,12.,13.);
float bxGKind(float w,float hh,float r){
  float K=bxGK1[int(floor(r*3.99))];
  if(w>1.5)K=bxGK2[int(floor(r*5.99))];
  if(hh>1.5)K=mix(3.,15.,step(r,.6));
  if(w>2.5)K=bxGK3[int(floor(r*2.99))];
  if(w>3.5)K=mix(12.,13.,step(r,.5));
  if(hh>w+.5)K=0.;
  return K;
}
// Keep three colours on the cabinet, but let the stack use all six. The extra step every ten pieces
// breaks up repeats across rows. Use the same id from preview through landing and the burst.
vec3 bxGCol(int g,float piece){return bxC(float(g)+piece+floor(piece*.1));}
const ivec3 bxGPs[6]=ivec3[6](ivec3(0,1,2),ivec3(3,4,5),ivec3(0,2,4),ivec3(1,3,5),ivec3(1,2,4),ivec3(5,0,3));
vec3 bxGTrim(int g,float h){ivec3 s=bxGPs[g];float i=float(s.x);if(h>.333)i=float(s.y);if(h>.667)i=float(s.z);return bxC(i);}
int bxGCell(int g,int row,int c){ivec2 v=bxGC[bxGCo[g]+row];int w=v.x,sh=6*c;if(c>4){w=v.y;sh-=30;}return (w>>sh)&63;}
bool bxGHas(int o,ivec2 c){int cw=bxGO[o].x;bool r=false;for(int i=0;i<4;i++){int v=(cw>>(4*i))&15;if((v&3)==c.x&&(v>>2)==c.y)r=true;}return r;}
vec2 bxGSize(int o){int cw=bxGO[o].x;ivec2 m=ivec2(0);for(int i=0;i<4;i++){int v=(cw>>(4*i))&15;m=max(m,ivec2(v&3,v>>2));}return vec2(m+1);}
// a seven-segment digit: q in [-.5,.5] x [-1,1]; returns (lit, unlit) coverage
vec2 bxSeg7(vec2 q,int d,float pe){
  int m=63;if(d==1)m=6;else if(d==2)m=91;else if(d==3)m=79;else if(d==4)m=102;else if(d==5)m=109;else if(d==6)m=125;else if(d==7)m=7;else if(d==8)m=127;else if(d==9)m=111;
  q.x-=.12*q.y;vec2 r=vec2(0.);
  for(int i=0;i<7;i++){vec2 c=vec2(0.,.9);vec2 b=vec2(.3,.07);
    if(i==1){c=vec2(.4,.45);b=b.yx*vec2(1.,1.15);}if(i==2){c=vec2(.4,-.45);b=b.yx*vec2(1.,1.15);}if(i==3)c=vec2(0.,-.9);
    if(i==4){c=vec2(-.4,-.45);b=b.yx*vec2(1.,1.15);}if(i==5){c=vec2(-.4,.45);b=b.yx*vec2(1.,1.15);}if(i==6)c=vec2(0.);
    float a=bxA(bxBox(q-c,b,.06),pe);if(((m>>i)&1)==1)r.x=max(r.x,a);else r.y=max(r.y,a);}
  return r;}
// a slim LED ladder in cell units: x across, y up from 0 to len; level lv (0..1); lit in colour lc, the top segments white-hot
vec3 bxGLad(vec3 col,vec2 q,float len,float lv,vec3 lc,float pe){
  float n=18.,sg=floor(clamp(q.y/len,0.,.999)*n),y=(sg+.5)/n*len,on=step(sg+.5,lv*n);
  float d=bxBox(q-vec2(0.,y),vec2(.13,.5*len/n-.06),.025);
  lc=mix(lc*1.5+.06,vec3(2.,1.9,1.7),step(.86,sg/n));
  col=mix(col,vec3(.006,.006,.009),bxA(bxBox(q-vec2(0.,len*.5),vec2(.22,len*.5+.1),.06),pe));
  return mix(col,mix(lc*.07+.008,lc*(1.-.55*smoothstep(.06,.15,pe)),on),bxA(d,pe)*step(0.,q.y)*step(q.y,len));}   // far out the meters dim
BxG bxGame(vec2 p,float px,float st,float tb,float kick){
  BxG G=bxG0();
  // the well is 10 x 13 cells; at the home distance it fills about 85% of the frame's height
  const float CS=.084;float pc=px/CS;
  vec2 cu=p/CS+vec2(5.,6.5);
  // (10 Dec) far out the cabinets stand in a brick bond (every other row half a cabinet along) with more wall between them, so a few big
  // games read as separate machines, not a grid of copies
  float kcy=floor((cu.y+1.75)/17.5),kox=12.*mod(kcy,2.);
  vec2 kc=vec2(floor((cu.x+7.+kox)/24.),kcy),cl=cu+vec2(kox,0.)-kc*vec2(24.,17.5);
  float gid0=floor(st/64.),n0=floor(st-gid0*64.),f=clamp(st-gid0*64.-n0,0.,.999);
  float gidF=mod(gid0+kc.x*5.+kc.y*7.+144.,12.);int g=int(mod(gidF,6.));float mir=step(5.5,gidF);
  int n=int(n0),N=bxGNn[g],o0=bxGIo[g];ivec4 mm=bxGM[g];
  // the other cabinets play other games of other lengths on the same clock: they start over when theirs is done, and when the
  // game on show reaches its finale they all play theirs with it
  if(g!=int(mod(gid0,6.))){if(n>=bxGNn[int(mod(gid0,6.))])n=N;else n-=(N+1)*(n/(N+1));}
  // which payoffs are done, which one is running (ck), and the shift of the rows already cleared under the current piece (nAb)
  int clrDone=0,ck=-1,nm=0,nAb=0;float fc=0.;
  for(int k=0;k<4;k++){int m=mm[k];if(m<999){nm++;if(n>m+1)clrDone++;if(n>m)nAb++;if(n==m+1){ck=k;fc=clamp(f*2.,0.,1.);}}}
  bool fz=n>=N;
  // a payoff's phases (fraction of its beat, or of the finale's eight beats): blink, white-hot, burst, the tumble and bounce
  float bE=.42,hE=.52,vE=.68,dS=.7,dE=1.,bC=2.;
  if(fz){ck=nm;clrDone=nm;fc=f;bE=.25;hE=.31;vE=.44;dS=.45;dE=.66;bC=4.;}
  float hS=0.;if(n>0)hS=float((bxGI[o0+min(n,N)-1]>>14)&31);
  float tens=smoothstep(8.5,12.,hS)*(1.-float(fz));
  // (10 Dec) THE LANDING THUMP: the piece that just landed (and the rain of the opening rows) jolts the stack, flashes the cabinet's trim and
  // throws a line of light out sideways along the surface it hit
  float lnd=float(n>0&&n<=N&&ck<0)*exp(-f*8.);
  float blk=step(.5,fract(fc/bE*bC))*step(fc,bE)*float(ck>=0);
  float bst=float(ck>=0)*step(hE,fc)*exp(-9.*max(fc-hE,0.)/(vE-hE));
  float hot=float(ck>=0)*step(bE,fc)*step(fc,hE);
  // the viewer's Flashes setting (frame() sends it, 0..1) scales every payoff light
  float fg=floor(uP5.z/4096.)/7.;
  G.wf=(hot+bst)*mix(.45,1.,float(fz))*fg;
  vec4 hk=bxH(kc,41.);
  // ---- the cabinet: a slim dark case round the well, two pods (score, next piece), a trim line in the game's first colour
  float dO=bxBox(cl-vec2(5.,6.225),vec2(6.05,7.15),.45);
  float dSc=bxBox(cl-vec2(-2.85,11.9),vec2(1.85,.8),.3),dNx=bxBox(cl-vec2(12.85,11.3),vec2(1.85,1.55),.3);
  float dIn=min(dO,min(dSc,dNx));
  G.wl=step(0.,dIn);
  // A clearing bank leaves a soft light on the frame. Follow the actual number of pieces
  // left after the tumble, so the reflection recedes as the opening rows land.
  float cleared=float(clrDone)+smoothstep(hE,dE,fc);
  float load=max(0.,float(n)+f-10.*cleared);
  load*=1.-float(fz)*smoothstep(.68,.9,fc);
  float relight=(1.-smoothstep(2.5,30.5,load))*(.7+.3*fg);
  vec3 cab=bxGTrim(g,.1);
  vec3 rail=vec3(.21,.45,.66)+.32*cab;
  vec3 edge=rail*relight*(.96+.41*smoothstep(.66,1.,uZoom));
  if(dIn>=0.){
    // The rim reflects only on nearby wall tiles. G.bc is unused for pieces outside the case.
    G.bc=edge*(1.-smoothstep(0.,3.9,dIn));
    return G;
  }
  vec3 nxc=bxGCol(g,float(n+1)),cuc=bxGCol(g,float(n));
  vec3 col=vec3(.026,.028,.036)+cab*.01;
  float chs=.5+.5*sin(atan(cl.y-6.2,cl.x-5.)*7.-tb*9.);
  col+=edge*(.48+.42*chs-.74*dIn);
  col=mix(col,cab*(.35+.25*kick+.6*lnd+(chs+.3)*G.wf+.5*relight)+.03,bxA(abs(dIn+.14)-.045,pc));
  float dW=bxBox(cl-vec2(5.,6.5),vec2(5.,6.5),.04);
  col=mix(col,vec3(.12,.125,.14)+cab*.05+.48*edge,bxA(dW-.12,pc));
  // Black cloth, faint perforations and a low band trace. Keep the peak marks crisp.
  if(dW<pc){vec2 gq=cl*5.;gq.x+=.5*mod(floor(gq.y),2.);float pf5=pc*5.,gh=bxA(length(fract(gq)-.5)-.27,pf5)*(1.-smoothstep(.2,.5,pf5));
   float ci=clamp(floor(cl.x),0.,9.),cb=floor(ci*.8),lvC=clamp(bxBand(cb)+.25*bxOn(cb),0.,1.),wy=clamp(cl.y/13.,0.,1.);
   vec3 ccl=bxGTrim(g,fract(ci*.37+.1));
   vec3 plate=(vec3(.042,.044,.054)+cab*.02)*(1.2-.45*wy)*(.9+.2*kick);
   vec2 ce=abs(fract(cl)-.5);
   float chn=bxA(ce.x-.36,pc),rise=lvC*13.,gl=(1.-smoothstep(rise-.6,rise+.2,cl.y))*(.2+.8*smoothstep(rise-2.5,rise,cl.y));
   vec3 wc=(plate+ccl*chn*(.01+.065*gl+.07*lnd))*(1.-.45*gh);
   wc+=ccl*.9*bxA(abs(cl.y-rise)-.05,pc)*chn*smoothstep(.02,.1,lvC);
   // When the side rails are cropped away, the last clear leaves one soft moving reflection.
   float sweep=.35*smoothstep(1.5,2.2,uZoom)*(1.-smoothstep(2.,11.,load))*(.7+.3*fg);
   wc+=rail*sweep*(1.-smoothstep(.15,2.1,abs(cl.y-3.1-.32*load)));
   wc+=vec3(.12,.012,.006)*tens*(.5+.5*kick)*exp(-.2*(13.-cl.y));
   col=mix(col,wc,bxA(dW,pc));}
  // The grille covers the interior. Only the surrounding frame needs the counter, meters and lamps.
  if(dW>=-pc){
  // the score on a tape counter: four amber digits; a payoff spins it up
  {vec2 sq=cl-vec2(-2.85,11.9);float dS2=bxBox(sq,vec2(1.55,.58),.1);col=mix(col,vec3(.008,.006,.004),bxA(dS2,pc));
   float scF=float(min(n,N))*15.+400.*float(clrDone);
   if(ck>=0&&!fz)scF+=400.*smoothstep(hE,dE,fc);
   if(fz)scF+=1500.*smoothstep(.25,.7,fc);
   int sc=int(scF);float spn=float(ck>=0)*step(hE,fc)*step(fc,mix(dE,.7,float(fz)));
   if(abs(sq.x)<1.45&&abs(sq.y)<.55){float di=floor((sq.x+1.4)/.56);int dv=sc;for(int i=0;i<4;i++)if(float(i)<4.-di)dv/=10;dv-=10*(dv/10);
     vec2 s7=bxSeg7(vec2(fract((sq.x+1.4)/.56)-.5,sq.y/.42),dv,pc/.42);col=mix(col,vec3(.1,.05,.01),s7.y);
     col=mix(col,mix(vec3(2.,1.05,.25)*(.85+.3*BMSN),vec3(2.2,1.9,1.3),spn),s7.x);}}
  // two slim ladders beside the well: lows in the falling piece's colour, highs in the next piece's
  col=bxGLad(col,cl-vec2(-.53,.2),12.6,clamp(bxBand(1.)+.3*kick+.3*tens+G.wf+.48*relight,0.,1.),cuc,pc);
  col=bxGLad(col,cl-vec2(10.53,.2),12.6,clamp(bxBand(5.)+.4*BMHAT+.3*tens+G.wf+.48*relight,0.,1.),nxc,pc);
  // the next-piece window
  {vec2 nq=cl-vec2(12.85,11.3);float dN=bxBox(nq,vec2(1.5,1.3),.12);col=mix(col,vec3(.006,.007,.012),bxA(dN,pc));
   int nx=n+1;if(nx<N&&dN<0.){int t=bxGI[o0+nx]&7;vec2 sz=bxGSize(t*4);vec2 cq=nq/.6+sz*.5;ivec2 ic=ivec2(floor(cq));
    if(cq.x>=0.&&cq.y>=0.&&cq.x<sz.x&&cq.y<sz.y&&bxGHas(t*4,ic)){vec2 fq=fract(cq)-.5;
     float dc=bxBox(fq,vec2(.4),.08);col=mix(col,nxc*(.35+.25*BMHAT)+.02,bxA(dc,pc/.6));col=mix(col,nxc*1.3+.15,bxA(abs(dc+.05)-.04,pc/.6));
     col=mix(col,vec3(.01),bxA(length(fq)-.16,pc/.6));col=mix(col,nxc*.8,bxA(abs(length(fq)-.16)-.03,pc/.6));}}}
  // a row of LEDs along the base: the hats twinkle them; in a payoff they chase
  {float lx=cl.x+.75,li=floor(lx/.5);vec2 lq=vec2(fract(lx/.5)-.5,(cl.y+.47)/.5);
   float tw=BMHAT*step(.5,fract(sin(li*12.9898+mod(floor(tb*4.),64.)*78.233+kc.x*3.1)*43758.5453));
   float chL=step(.62,fract(li/6.-fc*mix(6.,22.,float(fz))))*float(ck>=0);
   vec3 lcl=bxGTrim(g,fract(li*.37));
   col=mix(col,mix(vec3(.02,.018,.03),lcl*(1.6+1.2*chL)+.2,max(tw,chL)),bxA(length(lq)-.2,pc/.5)*step(0.,lx)*step(lx,11.5));}
  }
  // ---- the pieces (logical coordinates: the well mirrored for half the games)
  vec2 lp=vec2(mix(cl.x,10.-cl.x,mir),cl.y);
  float hit=0.,fall=0.,tum=0.;int pid=-1,o=0;vec2 loc=vec2(0.);
  // the falling piece: in from the top, a slide and a turn or two on the sixteenths, then the drop, landing on the beat
  if(n<N&&lp.y<13.){
    float ff=f;if(ck>=0)ff=f*2.-1.;
    if(ff>=0.){
      int inf=bxGI[o0+n],t=inf&7,rT=(inf>>3)&3,xT=(inf>>5)&15,yv=(inf>>9)&31;
      // The four-cell machine is already upright in its open column. Skip the turns and cell lookups.
      if(t==0){
        vec2 bar=lp-vec2(float(xT),9.*(1.-ff));
        if(bar.x>=0.&&bar.x<1.&&bar.y>=0.&&bar.y<4.){hit=1.;fall=1.;pid=n;o=rT;loc=bar;}
      }else{
        float yT=float(yv-4*nAb);
        vec4 hp=bxH(vec2(float(g)*5.+float(n),7.),47.);
        int d=int(floor(hp.x*4.))-1;if(t==1)d=0;
        int r0=(rT-d+8)-4*((rT-d+8)/4);
        float fq=(floor(ff*4.)+smoothstep(0.,.35,fract(ff*4.)))/4.,a=clamp(fq/.5,0.,1.),tu=float(d)*clamp(fq/.4,0.,1.);
        int rd=r0+int(floor(tu+.5))+8;rd-=4*(rd/4);float res=tu-floor(tu+.5);
        vec2 s0=bxGSize(t*4+r0),sz=bxGSize(t*4+rd);
        float x0=floor(5.-s0.x*.5+floor(hp.y*3.)-1.),xm=x0+floor((float(xT)-x0)*a+.5),b=clamp((fq-.5)/.5,0.,1.);
        float ym=mix(13.4-1.*a,yT,b*b);
        vec2 rel=rot(res*PI*.5)*(lp-vec2(xm,ym)-sz*.5)+sz*.5;ivec2 ic=ivec2(floor(rel));
        if(rel.x>=0.&&rel.y>=0.&&rel.x<sz.x&&rel.y<sz.y&&bxGHas(t*4+rd,ic)){hit=1.;fall=1.;pid=n;o=t*4+rd;loc=rel;}
      }
    }
  }
  // the landed stack: after a clear the rows above tumble down four rows and bounce; in the finale what is left falls out through the floor
  float vy=lp.y+4.*float(clrDone),bt=clamp((fc-dS)/(dE-dS),0.,1.);
  float dd=mix(bt*bt/.3025,1.-.18*abs(sin((bt-.55)/.45*2.*PI))*(1.-(bt-.55)/.45),step(.55,bt));
  if(ck>=0)vy+=4.*dd;
  vy+=.1*lnd+.05*kick*(.5+.5*clamp(lp.y/13.,0.,1.));   // (10 Dec) the landing jolts the stack; (round 2) the kick bounces it, the top rows most
  if(fz){float w=clamp((fc-.74)/.2,0.,1.);vy+=16.*w*w;}
  if(hit<.5&&lp.x>=0.&&lp.x<10.&&lp.y>=0.&&lp.y<13.&&vy<float(4*(nm+3))){
    int row=int(floor(vy)),c=int(floor(lp.x)),q=bxGCell(g,row,c);
    bool clr=ck>=0&&row<4*(ck+1);
    if(q<63&&q<n){
      vec4 qh=bxH(vec2(float(g)*9.+float(q),3.),45.);
      if(clr&&fc>hE){
        // the burst: each cleared cell throws out a ring and rays in its piece's trim colour, round a white core
        float t=(fc-hE)/(vE-hE+.08);vec2 bq=vec2(fract(lp.x),fract(vy))-.5;float r=length(bq),an=atan(bq.y,bq.x);
        vec3 pcq=bxGCol(g,float(q));float fd=max(1.-t,0.);
        float ray=pow(max(cos(an*5.+qh.y*6.28),0.),10.)*step(r,.62*t+.06)*smoothstep(.1,.25,r);
        float ring=exp(-pow((r-.6*t)/.06,2.));
        col+=(pcq*2.4*(ray+.8*ring+.25)*fd*fd+vec3(2.2,2.,1.7)*exp(-r*9.)*fd*fd*fd)*step(t,1.)*(.35+.65*fg);
      }else{int inf=bxGI[o0+q];hit=1.;pid=q;o=(inf&7)*4+((inf>>3)&3);loc=vec2(lp.x-float((inf>>5)&15),vy-float((inf>>9)&31));
        // the cleared rows blink and flash in their own trim colour; a thin white-hot band runs up through them (the only white)
        if(clr){float wb=hot*smoothstep(.2,.06,abs(vy-4.*float(ck)-4.*clamp((fc-bE)/(hE-bE),0.,1.)))*fg;
          G.bl=max(max((.6*blk+.2*BMSN*step(fc,bE))*fg,.7*hot*fg),wb);G.bc=mix(bxGCol(g,float(q))*1.7+.06,vec3(2.4,2.3,2.1),wb);}
        else if(ck>=0&&bt>0.&&bt<1.)tum=(qh.w-.5)*.5*sin(PI*min(bt/.55,1.))+.06*sin(bt*30.)*(1.-bt)*step(.55,bt);}
    }
  }
  // (10 Dec) the landing's line of light runs out sideways along the surface the piece hit, in the piece's colour (drawn over the machines)
  if(lnd>.01){int inf=bxGI[o0+n-1],t=inf&7;vec2 sz=bxGSize(t*4+((inf>>3)&3));
    float xc=float((inf>>5)&15)+sz.x*.5,yb=float((inf>>9)&31)-4.*float(clrDone)+.07*lnd,w=sz.x*.5+.2+3.2*(1.-lnd);
    float sa=lnd*exp(-pow((lp.y-yb)/.075,2.))*(1.-smoothstep(w-.8,w,abs(lp.x-xc)))*step(0.,lp.x)*step(lp.x,10.);
    G.bl=.9*sa;G.bc=bxGCol(g,float(n-1))*2.2+.08;}
  if(hit>.5){
    int inf=bxGI[o0+pid],t=inf&7;
    vec4 hp=bxH(vec2(float(g)*9.+float(pid),3.),45.);
    ivec2 ic=ivec2(floor(loc));int rw=bxGO[o].y,ri=0;vec4 R=vec4(0.,0.,1.,1.);
    for(int i=0;i<2;i++){int v=(rw>>(10*i))&1023;vec4 rr=vec4(float(v&3),float((v>>2)&3),float((v>>4)&7),float((v>>7)&7));
      if(rr.z>.5&&float(ic.x)>=rr.x&&float(ic.x)<rr.x+rr.z&&float(ic.y)>=rr.y&&float(ic.y)<rr.y+rr.w){R=rr;ri=i;}}
    vec2 rc=R.xy+R.zw*.5,rq=rot(tum)*(loc-rc),rs=R.zw;
    // the piece's body: a dark case panel with a trim line in the piece's own colour (every machine of a piece shares it)
    vec3 pcol=bxGCol(g,float(pid));
    float dR=bxBox(rq,rs*.5-.05,.1);
    // (10 Dec) each machine of a piece has a body of its own: a deep lacquer in the piece's colour, black lacquer, a deep lacquer of another
    // hue, brushed metal or cream, so the pieces are as rich as the wall's machines (no flat ink fills)
    // (10 Dec, round 2) the stack is the brightest thing in the cabinet: most machines are lacquered in their piece's own colour (a deep and
    // a light lacquer), a few are that colour's tint over brushed metal or black lacquer, so each piece reads as one colour and as machines
    float cz=hp.y;vec3 cs=pcol*.43+.052;
    cs=mix(cs,pcol*.48+vec3(.155,.163,.18),step(.45,cz));cs=mix(cs,mix(vec3(.42,.43,.46),pcol*.8,.4),step(.7,cz));cs=mix(cs,pcol*.12+.02,step(.86,cz));
    float land=float(pid==n-1&&ck<0)*exp(-f*7.);
    vec3 tr=pcol*(.55+.5*land+.3*kick+.6*G.wf)+.03;tr=mix(tr,vec3(1.,.12,.06)*.9,.45*tens);
    col=mix(vec3(.009,.011,.018),pcol*.22+.043,bxA(dR,pc));
#if HD>=1
    // Carry the cabinet's grille into the recessed piece trays. Relieve the flat trim against black.
    float mill=bxFinish(pc*14.);
    vec2 bevelDir=rq/(rs*.5);
    float edgeLight=clamp(.5+.52*(bevelDir.y-bevelDir.x),0.,1.);
    vec2 holes=fract(rq*9.)-.5;
    float cloth=bxA(length(holes)-.27,pc*9.)*smoothstep(.12,.19,-dR);
    col*=1.-mill*max(.54*cloth,.74*bxA(abs(dR+.087)-.013,pc));
    tr*=1.+mill*(edgeLight-.55)*.76;
    tr=mix(tr,pcol*.67+vec3(.32,.35,.38),mill*edgeLight*bxA(abs(dR+.028)-.006,pc));
#endif
    float rim=.024;
    if(t==0){rq=vec2(rq.y,-rq.x);rs=rs.yx;rim+=.015*fall;tr=mix(tr,2.*pcol+.06,fall);}
    col=mix(col,tr*1.15,bxA(abs(dR+.04)-rim,pc));
    rq.x*=1.-2.*mir;
    float K=bxGKind(rs.x,rs.y,fract(hp.z*7.+float(ri)*.37));
    G.po=vec4(.2*(hp.z-.5)+.05*sin(tb*.5+hp.x*6.),-.08,0.,clamp(.35*land+.15*fall+.12*kick,0.,.4));
    // (10 Dec) every machine fits its part of the piece with a margin in its pose at full pop (it was cut at the edge when it popped)
    vec2 E=bxFitE(int(K+.5),vec4(G.po.xyz,.4))+vec2(0.,.1*step(abs(K-2.),.5)),sc=(rs*.5-.075)/E;sc=min(sc,sc.yx*1.45);
    G.q=rq/sc;if(K>1.5&&K<2.5)G.q.y+=.06;
    G.am=pc/min(sc.x,sc.y);G.K=K;G.h=hp;
    G.lb=cs;G.lt=mix(vec3(.74,.76,.8),pcol,.3);G.ll=mix(pcol*1.03+.07,vec3(1.1,.14,.06),.44*tens);
    G.fin=step(.7,cz)*step(cz,.86)+2.*step(.93,hp.w);
    G.fl=1.2*land+.9*G.wf;   // the stack's lamps and screens flash with a payoff, in their own colours
  }
  G.band=floor(clamp(cl.x/10.,0.,.999)*8.);
  G.col=col;
  return G;
}
vec3 bxScene(vec2 p0){
  float x5=mod(uP5.x,1024.),tb=uP1.x,ext=uP1.y,kick=uP1.z,kA=floor(x5*.5),bld=x5-2.*kA,brk=mod(uP5.y,2.),dfl=mod(uP5.z,2.);kA/=240.;
  float ev=mod(floor(uP5.w),8.),evp=fract(uP5.w),csN=floor(uP1.w/4.),ramp=uP1.w-4.*csN,bp=BMBP;
  float z16=mod(uP4.z,16.),wty=floor(z16/4.),wp=z16-4.*wty,tkr=floor(uP4.z/16.),tkK=floor(tkr/256.),tkP=(tkr-256.*tkK)/255.,asp=uRes.x/uRes.y,px0=1./uRes.y;
  // ---- transition between compositions A (outside / before) and B: circle burst, curtain drop, diagonal sweep
  float dW;
  if(wty<.5)dW=length(p0)-wp*.75;
  else if(wty<1.5){float sx=floor(p0.x*8.+50.);dW=(.62-(wp*.75-.12*h11(sx+3.))*1.6)-p0.y+.025*cos(fract(p0.x*8.)*TAU);}
  else dW=dot(p0,vec2(.6,.8))+1.05-wp*1.15;
  float useB=wp>=1.999?1.:step(dW,0.);
  float C=mix(uP4.x,uP4.y,useB),fam=floor(C),vs=fract(C);
  bool gm=fam>3.5;   // (9 Dec) THE GAME (see bxGame): the wall's code below still runs (cheaply) and its one model call draws the game's machines
  float vsI=floor(vs*97.),sm=max(clamp(uSmooth,0.,1.)*.6,.85*mod(uP5.y,2.));
  float bb=.5*(uP2.x+uP2.y);
  float zm=uZoom*(1.+.08*bld+.04*bb+.022*kick);
  vec2 p=(p0-vec2(0.,.022*bb-.012*uP1.z))/zm;float px=px0/zm;
  // (10 Dec) THE GAME IS BIG: the cabinet has its own zoom. At home the well is about 86% of the frame's height (was 76%), far out about
  // half of it (it was a sixth: a wall of little wells), so zoomed out there are a few big games at most; close up the view sinks toward the
  // stack (the first three rows still visible at zoom 2.5) so the pieces are in the frame, not the empty top of the well
  BxG gG=bxG0();
  if(gm){float lz=log(max(uZoom,.05)/.7),zg=.86/1.092*exp(lz*mix(.38,.8,smoothstep(-.25,.35,lz)))*zm/uZoom;
    vec2 pg=(p0-vec2(0.,.022*bb-.012*uP1.z))/zg-vec2(0.,3.55*.084*smoothstep(.8,2.35,uZoom));
    gG=bxGame(pg,px0/zg,(C-4.)*1024.,tb,kick);}
  // round the cabinet the real wall plays on, dimmed and without its HD seam and collage extras (it flashes with the game's payoffs)
  bool gWl=false;if(gm&&gG.wl>.5){gm=false;gWl=true;fam=0.;vs=fract(.37+.13*floor((C-4.)*16.));vsI=floor(vs*97.);}
  // a drop blows the outgoing formation outward and spins it away while the new one wipes in
  float blow=(1.-useB)*min(dfl*1.6,1.)*wp;p*=1./(1.+1.6*blow*blow);p=rot(blow*1.2)*p;
  // (v14) the wall is a physical surface, not a picture: the bass barrels it toward the viewer, every kick sends a
  // ripple running out through the chips, and the mids twist it
  float rw=length(p),wsc=1.+.055*bb*exp(-rw*rw*2.6)+.04*kick*exp(-rw*rw*1.7);
  p*=wsc+.022*kick*sin(rw*20.-uTime*13.)*exp(-rw*1.3);
  p=rot(.045*(bxBand(3.)-.5)*exp(-rw*rw*2.)*exp(-rw*1.2))*p;
  // (v14) the wall's scale is part of the composition: some visits are big chunky characters, some are fine dense mosaic
  float G=.25;
  // ---- layout: cell-local q, cell world size s, hash h, size level, cell centre cw, band
  vec4 h=vec4(0.);vec2 qc=vec2(0.),cw=vec2(0.),u=vec2(0.),id=vec2(0.);float s=G,ss=G,lvl=1.,band=0.,hero=0.,march=0.,sc=0.,off=0.,N=1.;
  // (v14) how many 2x2 hero characters this composition has is part of its look: 6-30% of the wall is giant
  // (8 Dec) SCALE: fewer splits and more 2x2 heroes, so the home framing shows big machines among the small ones (a size hierarchy)
  float gP=(.12+.2*fract(vs*3.1))*step(fam,1.5),sP=(.18+.22*fract(vs*5.7))*(1.-.3*step(2.5,fam)),sP2=(.14+.18*fract(vs*8.3))*step(fam,2.5);
  float r=max(length(p),1e-5),th=atan(p.y,p.x),R0=.3;
  if(fam<1.5){
    // WALL (column pairs step up / down) or PARADE (row pairs march left / right)
    u=p/G;if(fam>.5)u=u.yx;
    float pc=floor(u.x*.5);vec4 hc=bxH(vec2(pc,vsI),1.);
    float rate=mix(mix(.25,.5,step(.2,hc.x)),1.,step(.55,hc.x)),dir=mod(pc,2.)*2.-1.;
    march=step(.5,fam);rate=max(rate,.5*march);
    sc=dir*(mix(bxEase(tb*rate,sm),tb*rate,march)+ext*rate);
    u.y+=sc;id=floor(u);
  }else if(fam<2.5){
    // RINGS: counter-rotating rings of characters (inner = bass) round a giant woofer face
    float k=floor((r-R0)/G);hero=step(k,-.5);
    N=max(6.,floor(TAU*(R0+(k+.5)*G)/G+.5));
    float rate=mix(.5,1.,step(.3,bxH(vec2(k,vsI),1.).x)),dir=mod(k,2.)*2.-1.;
    off=dir*(bxEase(tb*rate,sm)+ext*rate);
    u=vec2(th/TAU*N+off,(r-R0)/G);id=vec2(mod(floor(u.x),N),k);
  }else{
    // TUNNEL: conformal log-polar tunnel, rows flow outward, alternate rows step round, spokes = bands
    N=floor(8.+6.*fract(vs*7.3));
    u=vec2(-th/TAU*N,log(r)*N/TAU-tb*.25-ext);
    u.x+=(mod(floor(u.y),2.)*2.-1.)*bxEase(tb*.5,sm);
    id=vec2(mod(floor(u.x),N),floor(u.y));ss=r*TAU/N;
  }
  // shared cell lookup: a 2x2 giant (wall only), else the cell, split into quarters and sixteenths by hash
  qc=fract(u)-.5;h=bxH(id,3.+vsI);s=ss;
  vec2 sb=floor(u*.5);vec4 hs=bxH(sb+vec2(17.,0.),2.+vsI);
  // (Dec 4) WIDE CHIPS: in the wall and the parade a row of a 2x2 block can be one chip two tiles wide, for the long machines (mixer, drum
  // machine, synth, modular, sampler, display deck, VU bridge). The two cells already move together (same column pair / same row).
  float wide=0.;vec2 hbx=vec2(.5),fu=u*.5-sb;float axW=step(.5,fam),rk=floor(mix(fu.y,fu.x,axW)*2.);
  vec4 hw=bxH(sb*2.+mix(vec2(0.,rk),vec2(rk,0.),axW)+vec2(31.,7.),4.+vsI);
  float pW=(.24+.18*fract(vs*6.1))*step(fam,1.5);
  if(hs.x<gP){qc=u*.5-sb-.5;s=2.*ss;h=hs;lvl=0.;}
  else if(hw.x<pW&&ss/px>10.){qc=mix(vec2(fu.x-.5,(fract(fu.y*2.)-.5)*.5),vec2((fract(fu.x*2.)-.5)*.5,fu.y-.5),axW);s=2.*ss;h=hw;lvl=1.;wide=1.;}
  else if(h.x<sP&&ss/px>28.){vec2 g=step(0.,qc);qc=qc*2.-(g-.5);s*=.5;id=id*2.+g;h=bxH(id,5.+vsI);lvl=2.;
    if(h.x<sP2&&ss/px>56.){g=step(0.,qc);qc=qc*2.-(g-.5);s*=.5;h=bxH(id*2.+g,7.+vsI);lvl=3.;}}
  vec2 uc=u-qc*(s/ss);
  if(fam<1.5){uc.y-=sc;cw=(fam>.5?uc.yx:uc)*G;if(fam>.5)qc=qc.yx;if(wide>.5)hbx=vec2(.5,.25);
    band=clamp(floor(mix((cw.x*zm/asp+.5),(cw.y*zm+.5),fam)*8.),0.,7.);}
  else if(fam<2.5){qc.x=-qc.x;float tc=(uc.x-off)/N*TAU;cw=(R0+uc.y*G)*vec2(cos(tc),sin(tc));band=mod(floor(uc.y),8.);}
  else{cw=p/r*exp((uc.y+tb*.25+ext)*TAU/N);band=mod(floor(uc.x),8.);}
  float rowI=floor(uc.y);
  // hero (decided before colouring): the giant woofer face in the rings, or the giant boombox event
  float gg=step(abs(ev-3.),.5)*smoothstep(0.,.1,evp)*(1.-smoothstep(.9,1.,evp))*step(fam,1.5);
  float S=max(1.25*gg,.01);vec2 qh=(p-vec2(0.,-.03+.02*sin(PI*tb)))/S;
  vec2 hq=qh-vec2(0.,.255);
  float giant=step(.01,gg)*step(bxBox(qh-vec2(0.,-.01),vec2(.5,.34),.06),0.),hz=max(hero,giant);
  if(hero>.5){h=bxH(vec2(vsI,1.),9.);band=0.;cw=vec2(0.);}
  float pf=px/s;
  // ---- tile colours: palette index from the giant mosaic (or the hash), stepped by the snare colour wave
  float dsc=length(cw*zm),shift=csN+step(dsc,ramp*1.1)*step(.001,ramp);
  // (8 Dec) COLOUR BELONGS TO THE MACHINE: each tile's lamp colour is one of four hue families of the palette, picked by the tile's hash (not
  // by its column, band or the mosaic), so the wall is a scatter of lit machines on dark, never bands or zones of one colour
  float lkI=floor(fract(h.z*5.71+h.x*2.93+h.w*1.37)*4.),lkX=floor(vs*6.)+lkI+step(1.5,lkI);vec3 lmp=bxC(lkX+shift);
  float dk=0.,fx=0.,ikm=0.,mi=0.;if(!gm)mi=bxMacro(cw/wsc,floor(fract(vs*4.7)*4.),tb,1.-smoothstep(.2,.55,zm),dk,fx,ikm);
  dk*=1.-smoothstep(.3,.7,zm);
  float ci=fam>2.5?mod(rowI,6.):mi;
  float mz=(1.-smoothstep(.2,.55,zm))*step(fam,2.5);
  mz*=1.-hero;dk*=1.-hero;
  ci=mix(mix(ci,floor(h.z*6.),step(.82+.2*mz,h.w)*(1.-dk)*(1.-fx*mz))+shift*(1.-fx*mz),shift+2.,hero);
  float c2o=floor(h.w*3.);c2o=1.+c2o+step(1.5,c2o);
  vec3 c1=bxC(ci),c2=bxC(ci+c2o),c3=bxC(ci+5.-floor(h.y*2.)*step(c2o,3.5));
  // (v25) the chips behind the gear are a deep tone of their colour (the gear carries the bright colour; ink and deep tone between), full
  // colour only where they form the giant mosaic picture far out
  // (9 Dec) far out the chips stay dark too (a city of sound systems at night): the mosaic picture lives in the machines' lamps (see ll below)
  vec3 bgA=mix(lmp*.055+vec3(.016,.016,.021),c1*.105+vec3(.048,.051,.064),mz)*mix(1.,.35,dk),bgB=mix(bxC(lkX+2.+shift)*.035+vec3(.01,.01,.013),c1*.067+vec3(.032,.035,.046),mz)*mix(1.,.35,dk);
  vec3 c1m=c1*mix(1.,.3,dk);   // (9 Dec) the mosaic colour itself, for the lamps far out
  {float vd=step(.42,fract(h.x*7.31+h.y*3.17));c1=mix(c1,mix(c1*.26+BXK,mix(c1,vec3(1.12),.62),vd),.85*mz);}
  if(dk>.5){c1=c1*.25+BXK;c2*=.35;c3*=.4;}
  if(giant>.5){float cj=csN+step(.001,ramp)+4.;c1=bxC(cj);c2=bxC(cj+2.);c3=bxC(cj+4.);band=1.;}
  float night=step(abs(ev-5.),.5)*smoothstep(0.,.06,evp)*(1.-smoothstep(.94,1.,evp));
  bgA*=1.-.45*night;
  // kick: the background breathes light outward from the centre
  bgA*=1.+.55*uO1.x*exp(-dsc*1.5)+.33*kick;
  // (v13) the whole wall is a level meter: every band lights its own tiles from the bass end up to its level (WALL:
  // columns rise from the floor, PARADE: rows run in from the left, RINGS: each ring fills up like a cup,
  // TUNNEL: each spoke lights outward from the centre), with a white-hot cap on top; unlit tiles sink back
  float sAg=BMSNA,snU=fam<1.5?abs(mix(cw.x*zm/asp,cw.y*zm,fam))*2.:acos(clamp(cw.y/max(length(cw),1e-3),-1.,1.))/PI;
  float snF=exp(-pow((snU-sAg*2.6)*3.2,2.))*exp(-sAg*2.2)*step(sAg,1.9)*(1.-hero);
  // (v25) THE SNARE HITS THE WALL: every meter jumps up a notch on the snare (the column tops leap and fall back), the chip frames flash
  // where the travelling flash passes, and the cones punch (see the woofer)
  float cwF=exp(-pow((dsc-ramp*1.1)*5.,2.))*step(.001,ramp)*(1.-.4*ramp)*(1.-hero);   // (v25) the snare's colour wave has a lit front: chips flare as it passes
  float snH=max(max(.7*BMSN,snF),.8*cwF)*(1.-hero);
  float lvB=bxBand(band),mv=fam<1.5?mix(cw.y*zm,cw.x*zm/asp,fam)+.5:(fam<2.5?.5+.5*cw.y/max(length(cw),1e-3):dsc*.85),thr=.04+lvB+.3*BMSN;
  float tsz=mix(G*zm,.07,step(1.5,fam)),lit=clamp((thr-mv)/tsz+.5,0.,1.)*(1.-hero),cap=lit*clamp(1.5-(thr-mv)/tsz,0.,1.);
  // (v14) the kick's shockwave is a wide ring of light that crosses the whole frame in screen space, and every block
  // it passes swells out of the wall
  float kd=length(p0),kx=(kd-.05-.62*kA)*6.5,kw=exp(-kx*kx)*exp(-kA*1.6)*step(kA,1.99)*min(1.,kA/.07);
  // (9 Dec) THE KICK BOUNCE: every machine jumps on the kick (up in about 40 ms, back down past its rest with a small overshoot, settled in about
  // 0.5 s), a little later the further it stands from the centre, so the jump runs out with the shockwave. kRg runs each cone's bright ring from
  // the dust cap to the surround (about 0.3 s) and slams the meters
  float kAl=kA-.09*dsc,kOn=step(kA,1.9)*step(0.,kAl),bnc=kOn*smoothstep(0.,.04,kAl)*exp(-kAl*5.)*cos(kAl*8.),kRg=kOn*clamp(1.-kAl/.32,0.,1.);
  vec3 lc=mix(lmp,bxC(band+shift+1.),.2*mz)*mix(1.3,1.8,mz);
  bgA*=1.+mix(.35,.7,mz)*cap+mix(.5,.6,mz)*kw;bgB*=1.+mix(.3,.6,mz)*cap+mix(.4,.5,mz)*kw;
  float ik=1.-smoothstep(.07,.26,pf)*(.2+.2*mz),lod=1.-smoothstep(.03,.06,pf);
  // (v14) RELIEF: every tile is an extruded block standing in the wall. The level meter lifts it, the kick's
  // shockwave rolls through as a swell, a slow wave travels over the wall with the low mids, the snare bounces it,
  // and a drop blows the whole wall out into a cloud of floating blocks.
  float wv=sin(dot(cw,vec2(1.6,1.0))-tb*1.9+vs*6.2832)*(1.+bxBand(2.));
  float burst=min(dfl*1.6,1.)*wp*(.2+.8*h.w);
  float throwOut=max(BMTH,0.),air=clamp(.86*uHigh+.34*bxOn(5.),0.,1.);
  float lift=clamp(.9*lit+.85*kw+.17*(wv*.5+.5)+.3*BMSN+2.3*burst+.55*bp+.42*throwOut+.72*kick,0.,2.4);
  float gap=min(max(.062*(1.-.3*min(lift,1.5)),1.4*pf),.12),kq=.5/max(.5-gap,1e-3);
  vec2 qv=qc*kq;float pv=pf*kq;vec2 hbv=vec2(.5,mix(.5,(.25-gap)*kq,wide));
  // (v25) the meter, the kick's shockwave and the snare light the chip from behind: its perforations glow in the band's light colour, so the
  // level meter reads as backlit grilles while the metal stays a deep tone
  vec3 col=vec3(0.);if(!gm)col=bxTile(qv,pv,floor(h.y*5.),bgA,bgB,lc*(.06*lit+.5*cap+.3*kw+1.1*snH)*(1.-mz)*.12);
  // (v14) the block is a rounded chip: its face is a rounded square, the seam and the corners are the dark wall behind
  float dgv=-bxBox(qv,hbv,.05);
  // the seam: the dark wall behind, lit from the top left and in shadow at the bottom right of each block
  float sl2=clamp(.5+.75*(qc.y-qc.x),0.,1.);
  col=mix(col,mix(BXK*.55,BXK*1.5+c1*.035,sl2),1.-smoothstep(-pf*.8,pf*.5,dgv));
  // the lip: a wide lit bevel on the top and left edges, a narrow dark one on the bottom and right; both grow as the
  // block stands out of the wall, which is what makes the level meter read as depth rather than as brightness
  float bev=min(.033+.055*min(lift,1.5),.07),bw=bev*.72,sl=clamp(.5+.9*(qv.y-qv.x),0.,1.);   // (9 Dec) a thinner lip that grows less
  // (v25) the lip is a lacquered metal frame: a deep frame body, a crisp lit edge on the top / left outer rim, a dark shadow side, an ink
  // line where it meets the face. The meter, the kick and the snare light the edge (not the whole lip), so it reads as a lit bevel
  float htw=BMHAT*step(.5,fract(h.x*5.31+h.y*2.17+floor(tb*4.)*.618));
  // (v20b) THE CHASE. On every beat a hop runs through the formation like a running light: round each ring (four hops a turn, alternate rings the other
  // way), up the wall's columns, along the parade's rows, out along the tunnel. The row's own band sets how high they jump, so a ring bounces like a level
  // meter. A hop is a punch (up in a thirtieth of a beat, back down within the beat), not a sway.
  float chU=fam<1.5?(mix(cw.y,cw.x,fam)*zm+.5)*2.5:(fam<2.5?(uc.x-off)/N*4.*(mod(rowI,2.)*2.-1.):uc.y*.25),chF=fract(tb-chU);
  float chase=min(chF*30.,1.)*exp(-5.5*chF)*(.3+.7*clamp(lvB,0.,1.))*(1.-.6*brk)*(1.-hz);
  // (9 Dec) THE TRIM FIRES IN RUNS: the lip lights with the running chase (as loud as the highs and the mid punch), the kick's travelling shockwave
  // ring and the snare's travelling flash, never the whole wall at once
  // tRn: a light that runs along each row (round each ring), two runs a beat, its tail fading behind it; rSn: every other row (ring) on the snare
  float trU=fam<1.5?(mix(cw.x*zm/asp,cw.y*zm,fam)+.5)*3.:chU,tRn=exp(-1.1*fract(trU-tb*4.)),trG=mix(.7,1.,tRn);
  float rrw=fam<1.5?floor(cw.y*zm*5.+.5):rowI,rSn=BMSN*step(.5,mod(rrw+csN,2.))*(1.-hz),snT=max(snF,.8*cwF);
  // (9 Dec, round 2) on the snare every other row's trim flips to another colour of its palette (with its lamps, see llS); on the kick the trim flashes
  // white-hot, running outward with the bounce
  vec3 lmT=mix(lmp,lmp.zxy*1.1+.02,smoothstep(.12,.4,rSn));
  vec3 lipL=bgA*1.16+bgB*.16+vec3(.3)*kRg*(1.-.75*mz)+lmT*(.06+trG*(.9*clamp(bxOn(4.)+bxOn(5.),0.,1.)+.62*BMMP+.56*BMHAT)+tRn*(.6*clamp(bxBand(4.)+bxBand(5.)+BMMP,0.,1.)+1.15*air)+1.1*kick+.57*throwOut+1.5*kw+.61*snH+.8*rSn+.76*htw)*(1.-.75*mz)
    +vec3(.03,.031,.036)+(lc*.08*kw+cap*.42)*(1.-.6*mz)+lmT*.4*BMQT,lipD=bgA*.1+BXK*.5;
  // (10 Dec) the lip and its lit edge belong to the chip's face only: they used to paint the seam outside the chip too, so every chip stood in
  // a broad band of saturated colour (the colour that drowned the machines); the seam is deep ink again and the trim a crisp line
  float onF=smoothstep(-pv*.6,pv*.4,dgv);   // (10 Dec, round 2) no flash of the seam on hits either: it brought the colour band back on every kick
  float inB=(1.-smoothstep(bw,bw+pv*1.2,dgv))*onF,edg=(1.-smoothstep(pv*.5,pv*.5+max(bw*.3,pv*.9),dgv))*smoothstep(.42,.75,sl)*onF;
  col=mix(col,mix(lipD,bgA*.72+bgB*.1,sl)*(1.+.1*lift+.35*kw),inB);
  // (26 Nov) the hats catch the lit edges: on each hat half the chips (a new half every sixteenth) flick their top / left edge white-hot
  col=mix(col,(lipL*1.15+lc*.12*snH+.04)*(1.+.25*lift+.5*kw+1.6*snH),edg*inB);
  col=mix(col,lipL*1.6+vec3(.75,.72,.68),bxA(abs(dgv-pv*.5-max(.004,pv*.6))-max(.004,pv*.6),pv)*smoothstep(.42,.75,sl)*htw*onF);
  col=mix(col,BXK,bxA(abs(dgv-bw)-pv*.45,pv)*.55*step(pv,.03));
  // (the meter's leading edge gets a white-hot lip: see lipL below)
  // (Dec 4) THE WELL: the face of the chip is a deep black recess the machine stands in, the lit lip keeps the colour (the old contrast)
  float rcs=smoothstep(bw,bw+.03,dgv)*(1.-hz)*(1.-mz);
  // the well is lit from inside like a cabinet: the bass, the kick, the throw and the mid punch breathe a light in the tile's colour up its
  // walls, the level meter, the kick ring and the snare's flash fill it with the band light
  vec3 gwl=lc*min(.12*lit+1.*cap+.8*kw+2.6*snH+.5*BMHAT+.9*htw+.9*bp+.8*BMMP+.45*kick+1.3*kRg+.1*bb,1.8)*(1.-mz)*.1;   // (9 Dec) capped: loud passages no longer flood the wells   // (8 Dec) a deep glow, not a flood: a fifth of before
  // (8 Dec) the well's light is a BACKLIGHT behind the machine: bright round its silhouette, fading to black toward the chip's edge
  // Past the Auto close framing a single recess can occupy most of the view. Light its metal,
  // leaving the perforations, seams and contact shadows intact.
  vec3 closeFill=vec3(.126,.135,.159)*smoothstep(1.35,2.5,uZoom);
  vec3 wel=vec3(0.);if(!gm)wel=bxTile(qv*1.15,pv*1.15,floor(h.y*5.),(bgA*.45+.006)*(1.+1.2*BMQT)+closeFill,
    (bgB*.45+.006)*(1.+1.2*BMQT)+closeFill,gwl*(.06+.94*smoothstep(.1,.3,dgv-bw)));
  float rim=exp(-max(dgv-bw,0.)*12.);
  col=mix(col,wel+rim*gwl*.15,rcs);
  float pvT=pv,pfT=pf,lodT=lod,sT=s,colK=1.;   // the tile's own values (the hero branch below overwrites pv, pf, lod and s)
  // ---- the object in this cell
  if(gm){h=gG.h;band=gG.band;}
  float tyR=fract(h.y*7.31+h.z*3.1),pr=floor(fract(vs*11.3)*9.);
  float tyA=mix(mix(mix(0.,3.,step(.4,tyR)),2.,step(.7,tyR)),6.,step(.87,tyR)),tyC=mix(5.,1.,step(.24,tyR));
  tyC=mix(tyC,0.,step(.4,tyR));tyC=mix(tyC,2.,step(.56,tyR));tyC=mix(tyC,4.,step(.68,tyR));tyC=mix(tyC,7.,step(.78,tyR));tyC=mix(tyC,8.,step(.9,tyR));
  float ty=mix(tyA,mix(floor(tyR*9.),tyC,step(1.5,lvl)),step(.5,lvl));
  ty=mix(ty,pr,step(h.w,.22)*step(lvl,1.5)*step(.5,lvl));
  if(h.x<.72) ty=9.+floor(fract(h.w*17.31+h.y*8.127)*42.);
  float e=clamp(bxBand(band)+kick*.45*step(band,1.5),0.,1.3),on=bxOn(band);
  // events: 1 stadium wave, 2 chorus, 3 giant boombox, 4 spin storm, 5 night
  float wave=0.;
  if(abs(ev-1.)<.5){float wx=mix(-1.4,1.4,fract(evp*2.))*asp*.5;wave=exp(-pow((cw.x*zm-wx)*3.5,2.));}
  float chorus=step(abs(ev-2.),.5)*smoothstep(0.,.08,evp)*(1.-smoothstep(.9,1.,evp));
  float mo=max(max(BMSING*step(.35,h.y),smoothstep(.4,.95,e)*.75*step(h.y,.35)),max(wave,chorus*max(BMSING,.45)));
  float md=max(step(.93,h.x),max(step(.5,wave),chorus*step(.5,h.z)));
  float ph=fract(uTime*.21+h.w*13.),bl=1.-smoothstep(0.,.025,abs(ph-.5));
  vec2 q=qv;float rnd=0.,sd=h.z*7.+h.w;
  // (v20b) THE CHASE: see the trim above. (v20b) THE SNARE TRAVELS. Each snare sends a crisp flash through the tiles, one tile after the next: from the middle column outward on the wall, from
  // the middle row on the parade, from the top round both sides in the rings and the tunnel. A tile it reaches stands out of the wall and its lip lights.
  col*=1.+snF*(2.2-1.2*mz)+cwF*(1.1-.6*mz);   // (v25) the travelling snare lights each deep chip up to its full colour as it passes (the gear on it keeps the .7 below)
  // (10 Dec) the moves below are kept as one scale qS and one offset qB (q = qv * qS + qB, then the trick's turn trR and flip trF), so the
  // model can be fitted into its chip once its kind and pose are known (see bxFitE); a wide chip is half as tall, so its hops are halved
  vec2 qS=vec2(1.),qB=vec2(0.);float wy=mix(1.,.5,wide),trR=0.,trF=1.;
  qB.y+=(-.06*wave-march*.07*pow(sin(PI*(tb+h.x)),2.))*wy;{float g1=1.+.08*wave+.06*e*step(ty,4.5);qS/=g1;qB/=g1;}
  // every character squashes on the kick (wider, shorter) and springs back
  {vec2 sk=vec2(1.-.105*uP1.z,1.+.148*uP1.z);qS*=sk;qB*=sk;}
  qB.y-=.11*bnc*wy;   // (9 Dec) the kick bounce (see kAl above)
  // (v27) THE TRICK (drop, strong arrival, new section): a wave out from the centre, each machine spins round once, flips like a card or
  // jumps with a twist, and lands back on its rest pose
  if(tkP>0.&&hz<.5){float tt=clamp(tkP*1.7-.7*clamp(dsc*.8,0.,1.),0.,1.),te=tt*tt*(3.-2.*tt),dir=sign(h.z-.5+1e-3);
    qB.y-=.16*sin(PI*te)*step(.5,tkK)*wy;
    if(tkK<.5)trR=TAU*te*dir;
    else if(tkK<1.5){float cf=cos(TAU*te);trF=sign(cf+1e-4)*max(abs(cf),.04);}
    else trR=.5*sin(TAU*te)*dir;}
  // (v13) every character hops on the snare (a smoothed envelope) and swells as the kick's ring passes
  qB.y-=(.11*BMSN*(1.-.5*step(4.5,ty))+.12*chase)*wy;{float g2=1.+.22*kw+.07*chase+.1*snF+.13*throwOut;qS/=g2;qB/=g2;}   // (26 Nov) the bass punch throws every machine out of the wall
  q=rot(trR)*(qv*qS+qB);q.x/=trF;
  if(hz>.5){sd=1.7;q=mix(p/.624,qh,giant);s=mix(.624,S,giant);pf=px/s;pv=pf;ty=giant>.5?3.:9.+mod(floor(vs*37.),42.);rnd=0.;e=clamp(bxBand(band)+kick*.5,0.,1.3);
    on=bxOn(band)+hero*bxOn(1.);lod=1.;ik=1.;mo=max(BMSING,mix(smoothstep(.3,.9,bxBand(3.))*.8,.3,giant));md=chorus*hero;colK=mix(.5,1.,giant);}
  {
#if HD>=1
    // each collage level is two offset lattices, so the little characters overlap as a printed collage; tone on tone, so the tile's main icon stays clear.
    // (v25) the collage prints silhouettes of the gear (bxMini), so the full character function is compiled once, outside this loop
    int nL=dgv>bw&&!gm&&!gWl?2*int(min(float(HD),1.+1.3*log2(max(uDetail,1.)))):0;float mSd=h.z+h.y*3.,mE=bxBand(band);
    for(int i=BM0;i<nL;i++){
      float lev=floor(float(i)*.5),lay=float(i)-2.*lev,n=6.*pow(4.,lev),ppf=pvT*n,mpx=8.+6.*float(HD),vis=1.-smoothstep(.75,1.25,ppf*mpx);
      if(vis<=0.)break;
      vec2 cell=(qv+.5)*n+(lay*.5+.13*lev)*vec2(1.,.7),id2=floor(cell);
      vec4 hm=bxH(id2+mSd*37.+lay*5.,11.+float(i));
      if(hm.x>=mix(.62,.4,lay))continue;
      float sc2=mix(.84,.66,lay);
      vec3 o=bxMini(col,(cell-id2-.5)/sc2,floor(hm.y*9.),ppf/sc2,mix(bgA,bgB,hm.z)*1.12+.02,bgA*1.55+.05,bgB*1.45+.04,mE);
      o=mix(o,bgA*(.3+1.25*dot(o,vec3(.2126,.7152,.0722))),.72);col=mix(col,o,vis*.9);
    }
#endif
    // (v25) a jewel LED set in the chip's corner instead of a cartoon sparkle: dark lens at rest, fires in the tile's colour on the hats
    vec2 tq=qv-(hbv-.09)*sign(h.zw-.5);float tw=min(max(bxOn(6.+step(.5,h.z)),1.15*BMHAT),1.)*step(.3,h.y)+.12*step(.9,h.y),tl2=length(tq);
    col=mix(col,BXK,bxA(tl2-.043,pvT)*step(.3,h.y)*lodT);
    col=mix(col,mix(lc*.12+BXK,lc*1.15+.1,tw),bxA(tl2-.03,pvT)*step(.3,h.y)*lodT);
    col=mix(col,vec3(1.6),bxA(length(tq-vec2(-.01,.012))-.009,pvT)*step(.3,h.y)*lodT*(.3+.7*tw));
    // (v19) where this tile meets a tile of another colour field (mosaic ring, heart, ray, tunnel row) the edge gets a heavier
    // ink line, so the rings read as separate shapes. Decided per edge from the neighbour's centre.
    {float mzE=max(mz,.8*step(2.5,fam))*float(!gm);
     if(mzE>.01){vec2 aq=abs(qc);float axs=step(hbx.x-aq.x,hbx.y-aq.y),dNb=min(hbx.x-aq.x,hbx.y-aq.y),rB;
      if(fam>2.5)rB=1.-axs;
      else{vec2 nd=axs>.5?vec2(sign(qc.x),0.):vec2(0.,sign(qc.y)),nc;
       if(fam<1.5)nc=cw+nd*sT*2.*hbx;
       else{float cr=max(length(cw),1e-3);vec2 er=cw/cr;nc=cw+(er*nd.y-vec2(-er.y,er.x)*nd.x)*sT;}
       float a0,a1,a2,na=bxMacro(nc/wsc,floor(fract(vs*4.7)*4.),tb,1.-smoothstep(.2,.55,zm),a0,a1,a2);
       rB=step(.5,abs(mod(floor(mi+.5)-floor(na+.5)+3.,6.)-3.));}
      col=mix(col,BXK*.5,rB*mzE*bxA(dNb-max(.03,1.4*pfT),pfT));}}
    col*=colK;
    // (28 Nov) EVERY KIND IS A 3D MODEL (bxHifi). The tile's kind picks its model; the display decks become one deck with six screen
    // programs. Machines: 0-5 decks (12: step grid, scope, LED matrix, patch bay -> modular rack 8, rotary bank, bar meter), 6 twin VU
    // bridge 13, 7 drum machine 6, 8 reel-to-reel 3, 9 speaker stack 0, 10 turntable 1, 11 DAW screen 12 (lanes), 12 modular rack 8,
    // 13 sampler 9. Characters: speaker 0, cassette 10, record 11, boombox 4, VU amp 2, music notes 14, mixer 5, pad sequencer 6,
    // synth 7. The ring centre is the giant coaxial monitor 15, with the crown on its crest.
    float K=12.,prog=0.;
    if(ty>8.5){float mk=mod(ty-9.,14.);prog=mk;
      if(abs(mk-2.)<.5)prog=5.;
      if(abs(mk-5.)<.5)prog=2.;
      if(abs(mk-3.)<.5)K=8.;
      if(abs(mk-6.)<.5)K=13.;
      if(abs(mk-7.)<.5)K=6.;
      if(abs(mk-8.)<.5)K=3.;
      if(abs(mk-9.)<.5)K=0.;
      if(abs(mk-10.)<.5)K=1.;
      if(abs(mk-11.)<.5)prog=3.;
      if(abs(mk-12.)<.5)K=8.;
      if(abs(mk-13.)<.5)K=9.;
      // the chip's decor: the machine's LED strip, badge and spray tag (Native up)
      if(hz<.5&&wide<.5&&!gm&&!gWl)col=bxDecor(col,qv,ty-9.,pvT,c2,c3,tb,step(h.z,.5));}
    else{K=0.;
      if(abs(ty-1.)<.5)K=10.;
      if(abs(ty-2.)<.5)K=11.;
      if(abs(ty-3.)<.5)K=4.;
      if(abs(ty-4.)<.5)K=2.;
      if(abs(ty-5.)<.5)K=14.;
      if(abs(ty-6.)<.5)K=5.;
      if(abs(ty-7.)<.5)K=6.;
      if(abs(ty-8.)<.5)K=7.;}
    // (Dec 4) long machines take the wide chips; square chips (and the giants, the rings, the tunnel) mostly take the square machines
    {float wK=step(.5,step(abs(K-5.),.5)+step(abs(K-6.),.5)+step(abs(K-7.),.5)+step(abs(K-8.),.5)+step(abs(K-9.),.5)+step(abs(K-12.),.5)+step(abs(K-13.),.5));
     float rh=fract(h.w*23.17+h.x*5.31),rs=fract(rh*9.71);
     if(wide>.5&&wK<.5){float k7=floor(rs*7.);K=k7<4.5?k7+5.:k7+7.;prog=floor(fract(rh*3.3)*6.);}
     else if(wide<.5&&wK>.5&&(lvl<1.5||fam>1.5)&&rh<.85){float k8=floor(rs*8.);K=k8<4.5?k8:(k8<6.5?k8+5.:14.);}}
    float mon=hero*(1.-giant);
    if(mon>.5){col=bxMonitor(p/R0,px/R0,vsI,c1,c2,c3);K=15.;}
    if(gm){K=gG.K;prog=floor(gG.h.y*6.);}
    {
      int Ki=int(K+.5);
      // scale: the model, thrown at full pop with its tilt, still fits its chip; the amplifier sits a little lower (its valves stand tall)
      float KS=1.1;if(Ki==11||Ki==15)KS=1.16;if(Ki==0)KS=1.32;if(Ki==1)KS=1.36;if(Ki==2)KS=1.28;if(Ki==3)KS=1.26;if(Ki==4)KS=1.45;if(Ki==14)KS=1.1;
      vec2 qm=q*KS;float am=pv*KS;if(Ki==2)qm.y+=.06;
      if(giant>.5){qm=(qh-vec2(0.,-.03))*1.08;am=px/S*1.08;}
      if(mon>.5){qm=p/R0*.62;am=px/R0*.62;}
      // pose: the wall seen by one camera (machines off centre show their side), a little variety per machine, and THE THROW: the bass
      // spring throws each machine out of the wall (pop) with a real tilt of its own (direction per machine), and it settles with an overshoot.
      // The mids step them: each mid onset turns every machine from one lean to the other (about 4 degrees, eased over about 60 ms, then held)
      float thr=BMTH,thp=max(thr,0.);vec2 sp=cw*zm;if(fam>1.5)sp=vec2(0.,length(sp));   // rings, tunnel: the tile's own up points away from the centre
      vec2 dt=vec2(sign(h.z-.5)*(.55+.45*h.y),sign(h.w-.5)*(.5+.5*h.x));
      vec4 po=vec4(clamp(.42*sp.x+.2*(h.z-.5)+.61*thr*dt.x+.075*cos(PI*BMMSE)*sign(dt.x),-.8,.8),clamp(-.42*sp.y+.14*(h.w-.5)+.44*thr*dt.y,-.8,.8),0.,clamp(1.05*thp+.36*kw+.2*snF+.12*chase+.65*kick,0.,.9));
      if(giant>.5)po=vec4(.24*cos(PI*bxEase(tb*.5,sm))+.3*thr,.12+.2*thr,0.,clamp(.5*thp+.35*kick,0.,1.));
      if(mon>.5)po=vec4(.14*cos(PI*bxEase(tb*.5,sm))+.2*thr,.06+.16*thr,0.,clamp(.45*thp+.3*kick,0.,.8));
      // (10 Dec) NO MACHINE CUT BY ITS CHIP: the model is scaled so that, in its pose, it stays inside its chip's face with a margin: at rest
      // with room for a good pop (Er), and at every moment with its real pop, hop, bounce and turn (Ed). A wide chip is half as tall, so its
      // machine leans and pops less
      if(wide>.5)po.yw*=.6;
      if(hz<.5&&!gm){
        vec2 A=hbv-.014,c0=clamp(-qB/qS,-.3*A,.3*A);qB=-c0*qS;
        // Pop is a uniform scale in bxFitE. Project the box once for both limits.
        vec2 base=bxFitE(Ki,vec4(po.xyz,0.)),margin=vec2(0.,.08*float(Ki==2));
        vec2 Er=base*(1.+.23*max(po.w,.55))+margin,Ed=base*(1.+.23*po.w)+margin;
        float cr=abs(cos(trR)),sr=abs(sin(trR));Ed=vec2(cr*Ed.x+sr*Ed.y,sr*Ed.x+cr*Ed.y);
        // (10 Dec, round 2) in motion (pop, throw, hop) the machine may grow out over its chip's seam up to its own cell's edge, so the bass
        // throw still shows as a bigger machine (it was cancelled by the fit); at rest too it may reach over the seam, never past its cell
        vec2 A2=hbv+gap*kq-.012;
        vec2 nb=Er/A2,nd=Ed/(qS*max(A2-abs(c0),.05));
        KS=max(KS,max(max(nb.x,nb.y),max(nd.x,nd.y)));
        q=rot(trR)*(qv*qS+qB);q.x/=trF;qm=q*KS;am=pv*KS;if(Ki==2)qm.y+=.06;}
      // look: the case a deep, rich tone of the tile's colour, chrome trim tinted by its accent, lamps and LEDs in its light colour. Finish by
      // tile: a third of the tiles are the in-between style (half of them full ink, half a half-way blend of ink over lacquer), the rest
      // full material (lacquer, brushed metal, smoked acrylic)
      float l1=dot(c1,vec3(.2126,.7152,.0722)),fs=fract(h.y*13.7+h.w*3.3);
      float fin=mix(mix(3.,3.5,step(.17,fs)),step(.62,fs)+step(.84,fs),step(.34,fs));
      if(mon>.5)fin=0.;
      vec3 lb=max(mix(vec3(l1),c1,1.25),0.)*(.84-.42*smoothstep(.25,.85,l1)),lt=mix(vec3(.72,.75,.82),c2*.9,.5),ll=mix(c3,lc*.55,.45)+.03;
      // (8 Dec) VALUE STRUCTURE: the cases are dark or neutral (black lacquer, charcoal, deep navy, cream, brushed metal) with a few lacquered
      // colour cases as accents, so the LIT parts carry the colour: meters, LEDs, screens, cones, tape windows, lamps in the machine's own
      // lamp colour. Chrome trim stays chrome. Far out (the mosaic picture) the cases take the mosaic colour back.
      {float cz=fract(h.x*7.77+h.z*4.13+h.w*2.31);
       // (10 Dec) EACH MACHINE ITS OWN BODY: black lacquer, charcoal, deep navy, oxblood, deep teal, cream, brushed metal or a colour accent,
       // each a step lighter than before so the case shows its form (bevels, panel lines, knobs) and neighbours differ in hue and in value
       vec3 cs=mix(vec3(.032,.032,.04),vec3(.088,.09,.1),step(.18,cz));
       cs=mix(cs,vec3(.026,.048,.135),step(.32,cz));
       cs=mix(cs,vec3(.14,.028,.035),step(.44,cz));
       cs=mix(cs,vec3(.022,.095,.08),step(.54,cz));
       cs=mix(cs,vec3(.4,.35,.26),step(.63,cz));
       cs=mix(cs,vec3(.3,.31,.34),step(.73,cz));
       cs=mix(cs,bxC(lkX+3.+shift)*.5,step(.89,cz));   // (9 Dec) a few colour accents, a little deeper
       if(fin<2.99)fin=mix(fin,1.,step(.73,cz)*step(cz,.89));
       // (9 Dec) far out the cases stay dark and the chrome stays chrome; the lamps take the mosaic picture's colour, so the giant picture is
       // drawn by the lit parts alone
       lb=mix(cs,lb,.12*mz);lt=mix(mix(vec3(.74,.76,.8),lmp*.9,.16),lt,.3*mz);ll=mix(lmp*1.05+.03,c1m*.9+.025,mz);}
      if(gm){qm=gG.q;am=gG.am;po=gG.po;lb=gG.lb;lt=gG.lt;ll=gG.ll;fin=gG.fin;}
      // High notes travel down the metal edges with the chase. Hats pick out individual machines.
      float gl=max(max(BMHAT*step(.5,fract(h.x*5.31+h.y*2.17+floor(tb*4.)*.618)),.6*on),max(.85*kRg,.86*air*tRn));
      // live parts: each machine plays the band that drives its tile (e, on), the bass throw pumps cones and throws, the mid step steps
      // reels, keys, pads, programs and routing, the hats light strobes, domes, lamps and glints
      vec4 lA=vec4(0.),lB=vec4(0.);float msE=BMMSE,grv=BMGRV,mid=max(bxBand(2.),bxBand(3.)),cone=clamp(.12+.6*e+.45*kick+.45*thp+.3*bb,0.,1.),tri=abs(fract(tb/64.+sd)*2.-1.);
      float hat=BMHAT,mse0=floor(msE+.5),cf=clamp(msE-mse0+1.,0.,1.),b2=bxBand(2.),b3=bxBand(3.);
#ifdef PHONE
      // Skip unrelated music controls in groups of four machine kinds.
      if(Ki<8){
        if(Ki<4){
#endif
      if(Ki==0){lA=vec4(cone,clamp(.55*mid+.45*BMMP,0.,1.),max(hat,bxBand(7.)),clamp(.2+.7*e+.5*on,0.,1.2));lB.w=kick;}
      if(Ki==1){lA=vec4(TAU*grv*(1.+floor(fract(sd*3.1)*2.))+BMSN*sin(BMSN*14.)*1.4,tri,.15*BMSN,clamp(.2+.5*e+.9*max(hat,on),0.,1.3));lB.x=BMSN;}
      if(Ki==2){lA=clamp(.15+.95*vec4(e,bxBand(mod(band+1.,8.)),bxBand(mod(band+2.,8.)),bxBand(mod(band+3.,8.)))+.3*on,0.,1.2);
        lB=vec4(clamp(.4*e+.75*b2,0.,1.),clamp(.4*e+.75*b3,0.,1.),clamp(.25+.85*mid+.6*BMMP,0.,1.3),clamp(.72+.4*kick+.2*on,0.,1.3));}
      if(Ki==3){float ra=-(TAU*grv*1.3+msE*PI);lA=vec4(ra,ra+1.1,abs(fract(tb/128.+sd)*2.-1.),BMMP);
        lB=vec4(clamp(.4*e+.75*b2,0.,1.),clamp(.4*e+.75*b3,0.,1.),max(hat,on),clamp(.25+.85*mid+.6*BMMP,0.,1.3));}
#ifdef PHONE
        }else{
#endif
      if(Ki==4){lA=vec4(cone,TAU*grv*2.,mod(mse0,6.),.1+.8*tri);lB=vec4(clamp(.3*e+.8*b2+.3*BMMP,0.,1.),clamp(.3*e+.8*b3+.3*BMMP,0.,1.),kick,BMMP);}
      // 5 mixer: fader throw and ladders with the tile's band, bank phase and muted channel on the mid step, VUs on low / high mids, master on the throw
      if(Ki==5){lA=vec4(clamp(e,0.,1.),msE*1.3,clamp(.3*e+.8*b2,0.,1.),clamp(.3*e+.8*b3,0.,1.));lB=vec4(clamp(e+.3*on+.6*BMMP,0.,1.),thp,mod(mse0*3.,8.),hat);}
      // 6 drum machine: the running step on the beat, the struck pad on the mid step, pad travel on the throw and the kick, spectrum with the band
      if(Ki==6){lA=vec4(mod(floor(tb*4.),16.),mod(mse0*3.,8.),clamp(max(thp,.8*kick),0.,1.),TAU*grv*2.);lB=vec4(clamp(e+.2*on+.6*BMMP,0.,1.),clamp(mid+.4*BMMP,0.,1.),hat,0.);}
      // 7 synth: four held notes (36 rests): the mid step plays a melody, the band, the throw and the hats each hold a note while they sound
      if(Ki==7){lA=vec4(mod(mse0*5.,24.)+.49*BMMP,mix(36.,floor(e*18.)+6.+.49*e,step(.18,e)),mix(36.,2.+.49*thp,step(.12,thp)),mix(36.,31.+.49*hat,step(.12,hat)));
        lB=vec4(TAU*grv*2.,msE*.8,thp,hat);}
      // 8 modular rack: lamp wave and cable sway on the groove, knobs and patch routing on the mid step, gates on the hats, signal with the band
#ifdef PHONE
        }
      }else{
        if(Ki<12){
#endif
      if(Ki==8){lA=vec4(TAU*grv*2.,msE*.7,TAU*grv+2.*thr,mod(msE,7.));lB=vec4(hat,clamp(e+.3*on+.6*BMMP,0.,1.),0.,0.);}
      // 9 sampler: playhead on the groove, loop on low / high mids, shape and pad pattern on the mid step (crossfading), jog with the throw
      if(Ki==9){float m0=floor(fract(sin((mse0+sd*7.)*12.9898)*43758.5453)*65535.),m1=floor(fract(sin((mse0-1.+sd*7.)*12.9898)*43758.5453)*65535.);
        lA=vec4(fract(grv*4.),clamp(.4*b2,0.,1.),clamp(.6+.4*b3,0.,1.),mod(msE,16.));lB=vec4(TAU*grv*2.+thp*1.5,m0,m1+.49*clamp(e,0.,1.),cf);}
      // 10 cassette: reels on the groove (faster with the band) and the throw, tape winds over the mid steps
      if(Ki==10)lA=vec4(TAU*grv*(1.5+e)+thp*.8,abs(fract(msE/24.)*2.-1.),0.,0.);
      // 11 record in its sleeve: drawn out on the throw and the mid punch, turning on the groove
      if(Ki==11)lA=vec4(clamp(.12+.55*thp+.25*BMMP,0.,1.),TAU*grv*1.2,0.,0.);
      // 12 display deck: its program, amplitude with the band, the running clock on the groove and the mid step, encoder on hats and throw
      // Each section cues the next display program. Mid onsets keep stepping its playhead.
#ifdef PHONE
        }else{
#endif
      if(Ki==12)lA=vec4(prog+mod(uSection,6.)+floor(msE*.25)+smoothstep(.75,1.,fract(msE*.25)),clamp(e+.25*on+.7*BMMP,0.,1.),16.*grv+msE,max(hat,thp));
      // 13 twin VU bridge: needles on low / high mids with the band, peak lamps on the throw and the hats
      if(Ki==13)lA=vec4(clamp(.4*e+.75*b2+.3*BMMP,0.,1.),clamp(.4*e+.75*b3+.3*BMMP,0.,1.),thp,hat);
      // 14 chrome note pair: lifted by the throw and the snare hop, its plinth lamp with the band and the hats
      if(Ki==14)lA=vec4(clamp(.8*thp+.6*BMSN,0.,1.),max(clamp(e,0.,1.),hat),0.,0.);
      // 15 giant monitor: woofer on the bass and the throw, horn shimmer on the hats, rim level with the bass, its ring steps on the mids
      if(Ki==15)lA=vec4(clamp(.2+.55*e+.45*thp+.3*kick,0.,1.),max(hat,bxBand(7.)),clamp(e,0.,1.2),msE*PI*.25);
#ifdef PHONE
        }
      }
#endif
      // (8 Dec) the music's light lives in the lamps: the kick, the bass, the mid punch, the hats' glint, the highs' onsets and the snare drive
      // the machine's lamp colour (meters, LEDs, screens, cone rings, the rim reflection), and the dark case only catches a little of it
      // (9 Dec) PUNCH THROUGH THE HARDWARE: the kick slams the needle meters and LED ladders and runs a bright ring over every cone from the dust
      // cap to the surround (kRg); the snare jumps the mixers' faders and EQ ladders and the display decks' screens
      if(Ki==0)lB.w=kRg;
      if(Ki==2||Ki==3)lB.xy=min(lB.xy+.8*kRg,1.05);
      if(Ki==4){lB.xy=min(lB.xy+.8*kRg,1.05);lB.z=kRg;}
      if(Ki==5){lA.x=clamp(lA.x+.45*BMSN,0.,1.);lA.zw=min(lA.zw+.8*kRg,1.05);lB.x=clamp(lB.x+.5*kRg+.45*BMSN,0.,1.);}
      if(Ki==6)lB.x=clamp(lB.x+.5*kRg,0.,1.);
      if(Ki==12)lA.y=clamp(lA.y+.45*kRg+.4*BMSN,0.,1.);
      if(Ki==13)lA.xy=min(lA.xy+.8*kRg,1.05);
      // (9 Dec) the snare flashes the displays of every other row of machines (the rows swap every other snare) in their own palette colour, and
      // the travelling flash lights the lamps it passes; the kick slams every lamp as its shockwave passes
      float dsp=max(rSn,snT);
      float mus=.75*bb+.88*uKick+.48*kick+.84*BMMP+.81*gl+.72*clamp(bxOn(4.)+bxOn(5.),0.,1.)+1.03*BMSN;
      bxDF=dsp;bxKR=kRg;bxHT=BMHAT;bxHS=mod(floor(tb*4.),64.)+h.x*17.;bxMD=clamp(.75*mid+.65*BMMP+.3*bxOn(3.),0.,1.);bxHI=clamp(.72*air+.75*max(bxBand(6.),bxBand(7.)),0.,1.);
      // (9 Dec, round 2) THE SNARE FLIPS THE ROW: every other row (ring) of machines turns its lamps, screens and cone rings to another colour of its palette
      vec3 llS=mix(ll,ll.zxy*1.1+.02,smoothstep(.12,.4,rSn));
      bxSlab=.016;
      if(gm){llS=ll;dsp=gG.fl;bxDF=dsp;col=gG.col;bxSlab=.032;}   // (10 Dec) the game's machines are full models from about 31 px a unit
      float qt=BMQT;   // (10 Dec) quiet passages: the lamps idle a little brighter and the studio light lifts, so the wall stays readable
      // (10 Dec) the lamps' music drive has a soft knee: a hit still lights them, but a pile of hits no longer burns every screen, meter and
      // cone into one flat sheet of colour (their content and shading stay readable)
      float lmx=.6*mus+1.*dsp+1.*kRg+.6*htw+.35*thp+.2*bb;
      vec4 mdl=bxHifi(qm,am,Ki,po,lb,lt,llS*(.8+1.25*(1.-exp(-lmx/1.25))+.5*qt),fin,lA,lB,gl);
      col=mdl.rgb*(.92+.24*mus+.9*qt)*(gm?1.5:1.)+(1.-mdl.a)*col*(1.+.6*qt);   // (10 Dec, round 2) the game's machines a step brighter than the wall's   // the kick's light catches the machines as it breathes through the chips; each mid onset lights them up (THE SCREENS), the hats glint half of them, the highs' onsets and the snare flash them
      if(mon>.5){float kk=uP1.z;col=bxCrown(col,(p/R0-vec2(0.,.71))*.42*(1.-.14*kk),px/R0*.42,clamp(BMSN+.3*bxOn(3.),0.,1.),kk);}
    }
  }
  // (9 Dec) FAR OUT, A CITY OF SOUND SYSTEMS AT NIGHT: the machines group into towers and stacks with dark gaps between them. In the wall every
  // column pair is a tower whose height is its own plus its band's level (the skyline is a spectrum) and some column pairs are dark alleys; in
  // the parade and the rings blocks of machines go dark. Only from about zoom 0.5 down, so the home framing is untouched
  if(mz>.01&&hz<.5){vec2 i0=floor(u);float gpF;
    if(fam<.5){vec4 ht=bxH(vec2(floor(i0.x*.5),vsI),21.);gpF=max(step(ht.y,.14),step(.62+.3*ht.x+.3*clamp(bxBand(band),0.,1.),cw.y*zm+.5));}
    else gpF=step(bxH(vec2(floor(i0.x/3.),floor(i0.y/2.)),vsI+23.).x,.24);
    // (10 Dec) no black holes: those chips hold a lit filler panel (speaker cloth, grille, meter bridge, patch bay: see bxPanel), dimmer than
    // the machines so the skyline still reads, their lip a little darker
    float pw=gpF*mz;
    if(pw>.002){vec4 hp4=bxH(i0+vec2(3.,9.),vsI+31.);float pb=floor(hp4.y*8.);
      vec3 pnl=bxPanel(qv,hbv,pvT,floor(hp4.x*4.),lmp,clamp(bxBand(pb),0.,1.),clamp(bxOn(pb),0.,1.),hp4.z);
      col=mix(col,mix(col*.6,pnl,smoothstep(bw,bw+pvT*1.5,dgv)),pw);}}
  // (v20b) RING METERS. In the rings every seam between two rings is a circular level meter for the ring inside it: a chain of lamps that fills from
  // twelve o'clock down both sides as that ring's band rises (green, amber, red at the bottom), with a white-hot peak lamp at the tip. One band per
  // ring, so the whole formation reads as a spectrum. Crisp lamps on ink, no glow; drawn where a lamp is at least a few pixels across.
  if(fam>1.5&&fam<2.5){
    float rbv=(r-R0)/G,kb=floor(rbv+.5),drb=(rbv-kb)*G,vm=(1.-smoothstep(.0034,.0052,px*BMSS))*step(.5,kb);
    if(vm>0.&&abs(drb)<.03){
      float rB=R0+kb*G,nb=2.*floor(PI*rB/.046+.5),ab=atan(p.x,p.y)/TAU*nb,bi=floor(ab+.5),bp=abs(bi)/(nb*.5),lvM=clamp(bxBand(mod(kb-1.,8.))+.7*kRg,0.,1.)*1.04;
      vec2 mq=vec2((ab-bi)*TAU*rB/nb,drb);float dm=bxBox(mq,vec2(.012,.005),.002),onM=step(bp,lvM),tipM=onM*step(lvM-2.2/nb,bp);
      vec3 mc=mix(mix(vec3(.25,1.8,.55),vec3(2.,1.35,.15),smoothstep(.45,.62,bp)),vec3(2.1,.3,.2),smoothstep(.72,.86,bp));
      col=mix(col,BXK,bxA(dm-max(.0045,1.2*px),px)*vm);
      col=mix(col,mix(mix(mc*.13+BXK,mc,onM),vec3(2.2,2.1,1.9),tipM),bxA(dm,px)*vm);
      col=mix(col,vec3(2.2),bxA(length(mq-vec2(-.003,.0035))-.0028,px)*vm*onM*.8);
    }
  }
#if HD>=2
  // (v20b) Cinema and up: every chip is screwed to the wall: a slotted screw in each corner of its face
  if(hz<.5&&dgv>bw&&!gm&&!gWl){vec2 cs=abs(qv)-hbv+.065;float fsc=bxFade(pv*BMSS,.07),cr2=length(cs);
    col=mix(col,BXK,bxA(cr2-.024,pv)*fsc);col=mix(col,mix(bgA,vec3(1.6,1.55,1.4),.6),bxA(cr2-.017,pv)*fsc);
    vec2 cr3=rot(h.x*6.+h.y*3.*sign(qv.x))*cs;col=mix(col,BXK,bxA(abs(cr3.y)-.0035,pv)*step(abs(cr3.x),.013)*bxFade(pv,.02));
    col=mix(col,vec3(2.),bxA(length(cs-vec2(-.006,.007))-.004,pv)*bxFade(pv,.02)*.7);}
#endif
#if HD>=1
  // (v20b) Native and up: BADGES. Between every two characters of a ring (a column, a row, a spoke) a small part of the rig is riveted over the seam:
  // a jewel lamp that fires with its band, a knob that turns with it, a mini record on the groove clock, a cross-head bolt. They belong to the seam, not
  // to either tile, so their colour and band come from the seam's own hash. Drawn only where one is at least a dozen pixels across.
  if(hz<.5&&!gm&&!gWl){
    vec2 bu=fam<1.5?vec2(fract(u.x)-.5,fract(u.y+.5)-.5):vec2(fract(u.x+.5)-.5,fract(u.y)-.5),bid=floor(fam<1.5?vec2(u.x,u.y+.5):vec2(u.x+.5,u.y));
    float pb=px/ss,vb=(1.-smoothstep(.014,.024,pb*BMSS))*(1.-step(lvl,.5)*step(.5,mod(bid.y,2.)));
    vec4 hb4=bxH(fam>1.5?vec2(mod(bid.x,N),bid.y):bid,13.+vsI);
    vb*=step(hb4.x,.39)*(1.-wide);
    if(vb>0.){
      // A short connector bridging the seam: two contacts and an inset signal slit.
      // These follow the joints and leave the instrument faces clear.
      vec2 slot=fam<1.5?bu:bu.yx;
      float frame=bxBox(slot,vec2(.046,.112),.020),innerSlot=bxBox(slot,vec2(.016,.077),.008);
      vec3 casing=mix(BXK,vec3(.32,.36,.40),.55),tint=bxC(floor(hb4.w*6.)+csN);
      float bnd=floor(hb4.z*8.),level=clamp(bxBand(bnd),0.,1.);
      col=mix(col,col*.37,bxA(frame-.015,pb)*vb);
      col=mix(col,casing,bxA(frame,pb)*vb);
      col=mix(col,BXK+tint*(.15+.74*level+.33*bxOn(bnd)),bxA(innerSlot,pb)*vb);
      col+=tint*.25*bxA(abs(abs(slot.y)-.085)-.006,pb)*step(abs(slot.x),.032)*vb;
    }
  }
#endif
  // (v13/v14) tiles above their band's level sit flat in the wall and dim; tiles below it stand out and shine
  // Keep the unlit part of the distant meter legible during a wipe.
  if(!gm)col*=mix(mix(.78+.18*mz,1.,hz),1.07+.09*mz,lit)*(1.+.13*lift)*(1.+.05*kick)*(1.+.16*chase+.7*snF);   // (v19) the beat's light is multiplied into each tile instead of glowing over its neighbours
  else col=mix(col,gG.bc,clamp(gG.bl,0.,1.));   // (9 Dec) the game's clearing rows blink and flash white-hot
  if(gWl){
    col=mix(vec3(dot(col,vec3(.3,.5,.2))),col,.8+.2*min(gG.wf,1.))*min(.78+.15*mz+.22*gG.wf,1.);
    col+=gG.bc*(.14+min(1.6*col,vec3(.54)));
  }   // a payoff lights it back up to its own colours, never paler
  // ---- transition hoop: an ink-edged rainbow band on the boundary
  if(wp<1.999){float bw=.022,dB=abs(dW+bw)-bw;
    col=mix(col,BXK,bxA(dB-max(.004,px0),px0));
    col=mix(col,bxC(floor((dW+2.*bw)/(2.*bw)*3.)+shift)*1.5+.15,bxA(dB,px0));}
  col*=1.+.15*dfl;
  col=mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,1.14);   // (v13/v14) keeps the chroma up under the meter's light and the bevels
  col=mix(col,col*vec3(.9,.95,1.15),.3*brk);
  // (v19) the exposure is pinned high (fb.key), so this gain leaves the final picture the same while every plain
  // saturated fill sits under the engine's bloom threshold: only real highlights glow, colours stop washing into each other
  col=max(col,0.);col/=max(1.,max(col.r,max(col.g,col.b))/2.05);
  return col*.67;
}
void realm(){
#if HD>=2
  // (v27) from Cinema up every pixel is sampled several times inside its own footprint: the art-print tiers. Native draws one sample (its
  // edges are anti-aliased analytically): the second sample doubled the Native compile on Windows and the frame cost for no visible gain
  int nS=HD>=5?9:HD+1;vec3 acc=vec3(0.);
  for(int i=BM0;i<nS;i++){vec2 o=fract(vec2(.7548776662,.56984029)*(float(i)+.5))-.5;acc+=bxScene(scr()+o/uRes.y);}
  fragColor=vec4(acc/float(nS),0.);
#else
  fragColor=vec4(bxScene(scr()),0.);
#endif
}
`;
