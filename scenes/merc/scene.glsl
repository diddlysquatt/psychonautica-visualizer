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
#define BMGRV (floor(uP5.z*.5)/2048.)
#define BMSNA (floor(mod(uP5.y,512.)*.5)/120.)
// (26 Nov) the bass punch (throws the machines out of the wall), the mid punch (lights the screens) and the mid step counter (jumps them on)
#define BMBP (floor(uP5.x/1024.)/31.)
#define BMMP (floor(uP5.y/512.)/31.)
#define BMMS floor(uP5.w/8.)
vec3 bxC(float i){float k=floor(i+.5);k-=6.*floor(k/6.);
  return uM1*clamp(1.-abs(k-vec3(0.,1.,2.)),0.,1.)+uM2*clamp(1.-abs(k-vec3(3.,4.,5.)),0.,1.);}
float bxA(float d,float e){return clamp(.5-.5*d/max(e,1e-5),0.,1.);}
vec4 bxH(vec2 p,float L){vec4 q=fract(vec4(p.xyxy+L*vec4(.13,.71,.37,.53))*vec4(.1031,.1030,.0973,.1099));
  q+=dot(q,q.wzxy+33.33);return fract((q.xxyz+q.yzzw)*q.zywx);}
float bxBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float bxSeg(vec2 p,vec2 a,vec2 b){vec2 pa=p-a,ba=b-a;return length(pa-ba*clamp(dot(pa,ba)/max(dot(ba,ba),1e-6),0.,1.));}
// (v25) chrome / brushed metal tinted by a palette colour: v > 0 is the sky side of the reflection (light rising toward the top), v < 0 the dark
// ground just under a sharp horizon
// (v27) branch-free: every inlined copy of a ?: is an if / else block for the Windows compiler
vec3 bxMetal(float v,vec3 t){float a=mix(.09+.4*(1.-smoothstep(-.9,-.08,v)),.6+.72*smoothstep(0.,.8,v),step(1e-7,v));return a*mix(vec3(.84,.86,.94),t*.85,.38);}
float bxBand(float b){return dot(uP2,step(abs(vec4(b)-vec4(0.,1.,2.,3.)),vec4(.5)))+dot(uP3,step(abs(vec4(b)-vec4(4.,5.,6.,7.)),vec4(.5)));}
float bxOn(float b){return dot(uO1,step(abs(vec4(b)-vec4(0.,1.,2.,3.)),vec4(.5)))+dot(uO2,step(abs(vec4(b)-vec4(4.,5.,6.,7.)),vec4(.5)));}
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
vec3 bxInstrument(vec3 col,vec2 q,float model,float px,vec3 body,vec3 lit,vec3 alt,float phase,float energy){
  float metal=fract(model*.618+.12);
#if HD>=1
  float ty=mod(model,14.);
#else
  // the phone tier (HD 0) carries nine kinds (the six decks, the drum machine, the turntable, the DAW screen); the twin VU bridge, the
  // reel-to-reel, the speaker stack, the modular rack, the sampler, the knobs and the spray tags come from Native up: compile time on Windows
  float ty=mod(model,9.);ty+=step(5.5,ty)+2.*step(6.5,ty);
#endif
  vec3 caseColour=mix(body,alt,metal);
  // (26 Nov) less toy, more hardware: a deeper, richer anodised tone (each channel squared against the strongest: jewel, not primary), brushed
  // grain, tighter corners, a thin ink line, a crisp machined chamfer on the case edge, an engraved faceplate seam and real cross-head screws
  vec3 cR=mix(vec3(dot(caseColour,vec3(.2126,.7152,.0722))),caseColour,.84)*.92;
  float d=bxBox(q,vec2(.457,.398),.026), pa=bxBox(q,vec2(.418,.348),.014),mp=BMMP,ms=BMMS;
  // the bass punch opens a contact shadow under the machine as it is thrown out of the wall
  col=mix(col,col*.3,bxA(bxBox(q-vec2(.012,-.018)*(1.+2.6*BMBP),vec2(.457,.398),.026),px+.012*BMBP)*.8*min(1.,BMBP*2.5));
  float gr=mix(1.,.84+.3*h11(floor(q.y*240.)+model*17.),bxFade(px,1./240.));
  // lacquer over the anodised metal: deep at the foot, and a crisp reflected horizon (the room's light) across the upper case
  float hz2=bxA(.13-.12*q.x-q.y,px*1.5);
  col=bxL(col,d,cR*(.12+.22*smoothstep(-.36,.36,q.y)+.22*hz2*(1.-.5*smoothstep(.16,.4,q.y)))*gr,.011,px,1.);
  vec2 nq=q/vec2(.457,.398);float ln=dot(mix(vec2(0.,sign(q.y)),vec2(sign(q.x),0.),step(abs(nq.y),abs(nq.x))),vec2(-.45,.89));
  float hcat=BMHAT*step(.45,fract(model*.37+floor(phase*4.)*.61));
  col=mix(col,mix(cR*.1,(cR*.62+.06)*(1.+1.7*hcat)+.25*hcat,smoothstep(-.2,.6,ln)),bxA(abs(d+.0055)-.004,px));
  // the faceplate trim (a bright line round the faceplate, as on 22 Nov) with an engraved groove just inside it
  col=mix(col,caseColour*.67+.025,bxA(abs(d+.025)-.005,px)*.65);
  col=mix(col,cR*.02,bxA(abs(d+.0335)-.0018,px)*.8);
  if(pa>2.*px) return col;
  {vec2 sq=abs(q)-vec2(.373,.307),sr=rot(model*2.3)*sq;float sl=length(sq);
   col=mix(col,cR*.03,bxA(sl-.02,px));
   col=mix(col,bxMetal((sq.y-.45*sq.x)/.015,body)*.72,bxA(sl-.0145,px));
   col=mix(col,vec3(.015),bxA(min(max(abs(sr.x)-.0021,abs(sr.y)-.0095),max(abs(sr.y)-.0021,abs(sr.x)-.0095)),px)*bxFade(px,.02)*step(sl,.0145));}
  vec3 black=vec3(.013,.018,.028)+caseColour*.08;
  float kk=uP1.z,tag=1.;
  vec2 kn=vec2(0.),ko=vec2(0.),ksp=vec2(.1);float kr=.04;
  if(ty<5.5){
  vec2 f=q-vec2(0.,.085);
  float board=bxBox(f,vec2(.315,.183),.012), show=bxA(board,px);
  float x=clamp((f.x+.30)/.60,0.,.999), y=clamp((f.y+.16)/.32,0.,.999);
  float i=floor(x*12.), band=mod(i+model,8.), x0=abs(fract(x*12.)-.5);
  float ev=clamp(bxBand(band)*.85+.115*energy,0.,1.);
  float on=clamp(bxOn(band),0.,1.2);
  float gauge=bxA(abs(fract(y*8.)-.5)-.065,px*12.)*.27;
  vec3 panel=black*(1.+gauge);
  vec3 accent=mix(lit,alt,step(.48,x));
  if(ty<.5||ty>4.5){
    // Sequencer / meter bridge. Sections have a moving playhead and one live band per column.
    float slot=step(.12,x0)*step(x0,.42), bar=max(step(x0,.42)-slot*.4,0.);
    float hl=step(abs(i-mod(floor(fract(phase*.5)*12.)+ms*3.,12.)),.5);
    float cel=bxA(abs(fract(y*4.)-.5)-.36,px*12.);
    float amp=ty<.5?step(y,.25+.50*ev)*(.44+.65*hl)*cel:step(y,ev)*(.65+.45*hl);
    panel+=accent*bar*amp*(.55+.6*on)*mix(.75,1.23,step(.74,y));
  }else if(ty<1.5){
    // Oscilloscope with a two-channel trace.
    float s=sin(TAU*(x*2.+phase*.53+ms*.25))*(.14+.31*ev+.12*mp), s2=sin(TAU*(x*5.-phase*.26));
    float trace=bxA(abs(y-.5-s*(.64+.24*s2))-.013,px*3.1);
    float echo=bxA(abs(y-.5+.46*s)-.008,px*3.1);
    float sweep=fract(phase*.53-x);
    vec2 grid=abs(fract(vec2(x*8.,y*4.)+.5)-.5);
    // (26 Nov) a crisp engraved graticule (hairlines, not a soft glow)
    float line=bxA(min(grid.x*.075,grid.y*.08)-.0011,px)*bxFade(px,.075)*1.6;
    panel+=lit*(line*.095+trace*exp(-sweep*6.)*(.23+.51*ev));
    panel+=alt*echo*(.08+.23*uO1.w)*exp(-fract(sweep+.42)*5.);
    panel+=lit*trace*(.78+.55*on)+alt*echo*.38;
  }else if(ty<2.5){
    vec2 reel=vec2(abs(f.x)-.154,f.y);
    float radius=length(reel), theta=atan(reel.y,reel.x)+(phase*TAU*.62+ms*2.1)*sign(f.x+1e-5);
    float blades=step(.48,fract(theta*3./PI));
    float banded=bxA(abs(radius-.087)-.016,px);
    panel+=caseColour*bxA(radius-.130,px)*(.28+.26*blades)+alt*banded*(.4+.5*ev);
    panel+=lit*bxA(radius-.041,px)*(.6+.6*on);
    panel+=lit*bxA(abs(f.y+.092)-.009,px)*step(abs(f.x),.259)*.48;
  }else if(ty<3.5){
    // A stereo patch bay with three continuous jump leads and short, labelled jack housings.
    float row=floor(y*3.),laneY=(row+.5)/3.,wave=sin(x*PI);
    vec3 lead=black;
    for(int j=0;j<3;j++){
      float port=(float(j)+.5)/3.,sgn=mod(float(j),2.)*2.-1.;
      float lift=sgn*.13*wave+.036*sin(x*TAU+float(j))*wave;
      float cable=abs(y-port-lift),energ=clamp(bxBand(float(j)*2.+1.)+.6*mp,0.,1.3);
      vec3 stripe=mix(lit,alt,float(j)*.5);
      lead=mix(lead,black*.36,bxA(cable-.038,px*3.4));
      lead=mix(lead,stripe*(.44+.39*energ+.14*wave),bxA(cable-.021,px*3.4));
    }
    panel=mix(panel,lead,step(.09,x)*step(x,.91));
    vec2 port=vec2(min(x,1.-x)-.103,y-laneY);
    float block=bxA(bxBox(port,vec2(.062,.076),.017),px*3.4);
    panel=mix(panel,mix(caseColour*.46,vec3(.75,.82,.82),.40)*(.71+.15*row),block);
    panel=mix(panel,mix(lit,alt,row*.5)*(.31+.67*bxBand(row*2.+1.)),
      bxA(bxBox(port,vec2(.032,.033),.006),px*3.4));
  }else{
    float id=floor(x*4.);
    vec2 knob=vec2(fract(x*4.)-.5,(y-.5)*.56);
    float theta=-2.2+4.4*ev+1.1*mp*(mod(id,2.)*2.-1.), rr=length(knob);
    float line2=bxA(bxSeg(knob,vec2(0.),vec2(sin(theta),cos(theta))*.24)-.027,px*7.);
    panel+=caseColour*bxA(rr-.32,px*7.)*(.28+.33*smoothstep(-.22,.28,knob.y))+accent*line2*(.58+.52*on);
    panel+=alt*bxA(abs(rr-.32)-.026,px*7.)*.43;
  }
  // (26 Nov) the mids play the screens: each mid onset lights the display content up (a punch, gone within the beat)
  panel=panel*(1.+.95*mp)+accent*.05*mp;
  col=mix(col,col*.26,show*.74);
  col=mix(col,panel,show);
  // glass: a crisp diagonal reflection band and a lit hairline along the bezel's top edge
  col=mix(col,col*1.3+.03,bxA(abs(f.x*.5+f.y-.04)-.03,px)*show*.3);
  col=mix(col,cR*.7+.12,bxA(abs(board+.003)-.0015,px)*smoothstep(.05,.17,f.y)*.8);
  // Mechanical transport keys over an engraved lip. Each rocker casts its own seat shadow. (26 Nov) machined: tighter corners, a lit top edge;
  // the mids press them (each mid onset lights the next key along)
  vec2 foot=q+vec2(.00,.205);
  float bank=floor((foot.x+.30)/.122),centre=(bank+.5)*.122-.30;
  if(bank>=0.&&bank<5.&&abs(foot.y)<.071){
    vec2 key=vec2(foot.x-centre,foot.y);
    float seat=bxBox(key,vec2(.052,.047),.005),top=bxBox(key-vec2(-.002,.004),vec2(.043,.038),.004);
    vec3 tint=mix(caseColour*.30+.027,lit*.80,step(3.5,bank));
    tint=mix(tint,lit*1.5+.06,step(abs(bank-mod(ms,5.)),.5)*mp);
    col=mix(col,black,bxA(seat,px));
    col=mix(col,tint*(.55+.43*smoothstep(-.04,.032,key.y)),bxA(top,px));
    col=mix(col,tint*1.25+.07,bxA(abs(key.y-.039)-.0018,px)*step(abs(key.x+.002),.04));
    float glyph=max(abs(key.x)-.012,abs(key.y)-.011);
    glyph=mix(glyph,max(abs(abs(key.x)-.006)-.0028,abs(key.y)-.012),step(.5,bank));
    glyph=mix(glyph,max(abs(key.y)+key.x*.66-.007,-key.x-.011),step(1.5,bank));
    glyph=mix(glyph,length(key)-.010,step(2.5,bank));
    glyph=mix(glyph,abs(key.y)-.003,step(3.5,bank));
    col=mix(col,mix(vec3(.76,.81,.84),alt,.25),bxA(glyph,px)*bxA(top+.012,px)*.86);
  }
#if HD>=1
  }else if(ty<6.5){
    // TWIN VU BRIDGE: two backlit meters whose needles ride the mids (low mid on the left, mid on the right), red peak lamps, four knobs
    float sR=step(0.,q.x),lv=clamp(bxBand(2.+sR),0.,1.);
    vec2 m=vec2(abs(q.x)-.198,q.y-.075);float fc=bxBox(m,vec2(.168,.142),.03);
    col=mix(col,black,bxA(fc-.016,px));
    vec2 mn=m/vec2(.168,.142);
    col=mix(col,mix(vec3(1.45,.92,.34),lit*1.3,.22*metal)*(.42+.5*lv)*(1.-.4*dot(mn,mn)),bxA(fc,px));
    vec2 pv=m-vec2(0.,-.118);float ra=length(pv),aa=atan(pv.x,pv.y),ins=step(fc,-.003)*step(abs(aa),.92);
    vec3 tc=mix(vec3(.04,.02,.02),vec3(1.9,.12,.12),step(.4,aa));
    col=mix(col,tc,bxA(max(abs(fract(aa*3.5+.5)-.5)/3.5*ra-.003,abs(ra-.205)-.017),px)*ins);
    col=mix(col,tc,bxA(max(abs(fract(aa*14.+.5)-.5)/14.*ra-.0016,abs(ra-.197)-.009),px)*ins*bxFade(px,ra/14.));
    col=mix(col,tc,bxA(abs(ra-.186)-.003,px)*ins);
    float na=-.86+1.72*lv;vec2 nd=vec2(sin(na),cos(na));
    col=mix(col,col*.45,bxA(bxSeg(pv-vec2(.007,-.006),vec2(0.),nd*.215)-.005,px)*step(fc,0.));
    col=mix(col,vec3(.05,.02,.03),bxA(bxSeg(pv,vec2(0.),nd*.222)-.0045,px)*step(fc,0.));
    col=mix(col,mix(caseColour*.35,vec3(.6,.62,.66),.45),bxA(max(ra-.05,-pv.y-.004),px)*step(fc,0.));
    col=mix(col,col*1.25+.1,bxA(abs(m.x+.8*m.y+.06)-.012,px)*step(fc,-.01)*.5);
    vec2 lp=m-vec2(.125,.095);
    col=mix(col,black,bxA(length(lp)-.019,px));
    col=mix(col,mix(vec3(.22,.02,.02),vec3(2.4,.3,.2),smoothstep(.72,.86,lv)),bxA(length(lp)-.013,px));
    kn=vec2(4.,1.);ko=vec2(-.27,-.2);ksp=vec2(.18,.1);kr=.044;
#endif
  }else if(ty<7.5){
    // DRUM MACHINE: an LCD with a live spectrum, two knobs, eight rubber pads (the bottom row fires on the kick, the snare, the hats and
    // a percussion band, the top row with the bands); a step light runs over the pads in eighths
    vec2 lq=q-vec2(-.16,.17);float ld=bxBox(lq,vec2(.2,.08),.012);
    col=mix(col,black,bxA(ld-.014,px));
    float lx=clamp((lq.x+.19)/.38,0.,.999),lb=step(abs(fract(lx*16.)-.5),.34)*step(lq.y+.066,.012+.12*clamp(spec(.03+lx*.75),0.,1.));
    vec3 lcd=mix(vec3(.3,.62,.22),lit*.8,.35)*(.3+.12*energy+.32*mp);
    col=mix(col,mix(lcd,lcd*.18,lb),bxA(ld,px));
    col=mix(col,col*.82,bxA(abs(fract(lq.y*90.)-.5)/90.-.0015,px)*bxFade(px,1./90.)*step(ld,0.));
    vec2 pg=clamp(floor((q-vec2(-.36,-.33))/vec2(.18,.15)),vec2(0.),vec2(3.,1.)),pq=q-vec2(-.36,-.33)-(pg+.5)*vec2(.18,.15);
    vec4 pm=step(abs(vec4(pg.x)-vec4(0.,1.,2.,3.)),vec4(.5));
    float trg=mix(dot(vec4(uKick,uHit,uHat,clamp(bxOn(5.),0.,1.)),pm),smoothstep(.35,.85,bxBand(pg.x*2.+1.)),pg.y);
    float run=step(abs(pg.x+4.*pg.y-mod(floor(phase*2.),8.)),.5);
    float pd=bxBox(pq,vec2(.07,.057),.016);
    col=mix(col,black*.5,bxA(bxBox(pq-vec2(.007,-.009),vec2(.07,.057),.016),px)*.8);
    col=mix(col,black,bxA(pd-.008,px));
    vec3 pc=mix(vec3(.32,.33,.36)*(.5+.3*metal)+caseColour*.06,mix(lit,alt,pg.y)*1.75+.08,clamp(trg,0.,1.));
    pc+=vec3(.25,.2,.12)*run;
    col=mix(col,pc*(.72+.38*smoothstep(-.06,.06,pq.y)),bxA(pd,px));
    col=mix(col,pc*1.3+.04,bxA(abs(pd+.013)-.003,px)*.55);
    kn=vec2(2.,1.);ko=vec2(.15,.19);ksp=vec2(.15,.1);kr=.046;tag=0.;
#if HD>=1
  }else if(ty<8.5){
    // REEL-TO-REEL: two big reels turn on the groove clock (the tape winds from one to the other over the bars), the tape runs over the
    // heads, a bar meter per channel (sub and bass)
    float sx=step(0.,q.x)*2.-1.;vec2 rq=vec2(abs(q.x)-.19,q.y-.105);float rr=length(rq);
    float pk=fract(phase/64.+metal),pack=mix(.065,.138,mix(pk,1.-pk,step(0.,q.x)));
    float ang=atan(rq.y,rq.x)+TAU*BMGRV*1.5*sx;
    vec2 aq=vec2(abs(q.x),q.y);
    col=mix(col,vec3(.2,.09,.045),bxA(bxSeg(aq,vec2(.19+pack*.96,.105-pack*.28),vec2(.075,-.135))-.0035,px));
    col=mix(col,black*.5,bxA(length(rq-vec2(.008,-.01))-.162,px)*.7);
    col=mix(col,black,bxA(rr-.165,px));
    col=mix(col,bxMetal(rq.y/.16-.25*rq.x/.16,lit)*.75,bxA(rr-.157,px));
    float hd=max(abs(rr-.1)-.044,(abs(fract(ang/TAU*3.)-.36)-.18)*rr*TAU/3.);
    vec3 tpc=mix(vec3(.3,.14,.06)*(1.+.25*sin(rr*420.)*bxFade(px,.015)),black*.3,smoothstep(pack-px,pack+px,rr));
    col=mix(col,black,bxA(hd-.006,px)*step(rr,.157));
    col=mix(col,tpc,bxA(hd,px));
    col=mix(col,black,bxA(rr-.036,px));col=mix(col,vec3(.72,.74,.78),bxA(rr-.027,px));
    col=mix(col,black,bxA(max(abs(fract(ang/TAU*3.)-.5)*rr*TAU/3.-.005,rr-.026),px)*step(.008,rr));
    vec2 hq=q-vec2(0.,-.145);float hb=bxBox(hq,vec2(.075,.03),.01);
    col=mix(col,black,bxA(hb-.01,px));col=mix(col,bxMetal(-hq.y/.03,alt)*.7,bxA(hb,px));
    col=mix(col,black,bxA(length(vec2(abs(q.x)-.11,q.y+.155))-.014,px));
    float sgx=(abs(q.x)-.03)/.33,si=floor(clamp(sgx,0.,.999)*8.),lvb=clamp(bxBand(step(0.,q.x)),0.,1.);
    float sdg=bxBox(vec2((fract(clamp(sgx,0.,.999)*8.)-.5)*.04125,q.y+.235),vec2(.013,.014),.003);
    vec3 sc3=mix(mix(vec3(.25,1.8,.5),vec3(2.,1.3,.15),smoothstep(3.5,5.5,si)),vec3(2.1,.3,.2),step(6.5,si));
    col=mix(col,mix(sc3*.1+black,sc3,step(si+.5,lvb*8.5)),bxA(sdg,px)*step(0.,sgx)*step(sgx,1.));
  }else if(ty<9.5){
    // SPEAKER STACK: a woofer that pumps on the kick and swells with the sub, a horn whose dome lights on the hats, two bass ports
    float pmp=1.+.17*kk+.07*clamp(bxBand(0.),0.,1.)+.15*BMBP;
    vec2 wq=q-vec2(0.,-.085);float rw=length(wq),R=.19*pmp,lv=dot(wq/max(rw,1e-4),vec2(-.6,.8));
    col=mix(col,black*.5,bxA(length(wq-vec2(.008,-.01))-.235,px)*.7);
    col=mix(col,black,bxA(rw-.232,px));
    col=mix(col,bxMetal(lv*1.2,lit)*.8,bxA(rw-.222,px));
    col=mix(col,black,bxA(rw-.205,px));
    {float an=atan(wq.y,wq.x);vec2 sq=vec2((fract(an/TAU*8.+.0625)-.5)*TAU/8.*.213,rw-.213);col=mix(col,vec3(.9,.9,.95),bxA(length(sq)-.006,px)*bxFade(px,.02));}
    float sr=clamp((rw-R*.8)/(R*.2),0.,1.),roll=sin(sr*PI);
    col=mix(col,vec3(.025,.022,.03)+vec3(.32,.31,.36)*roll*roll*roll*clamp(.35+.65*lv,0.,1.),bxA(rw-R,px));
    float sc=clamp(rw/(R*.8),0.,1.);
    vec3 cone=alt*(.18+.42*(1.-sc))*(.8-.25*lv*sc)+alt*.9*kk*exp(-pow((sc-1.+kk)*6.,2.));
    col=mix(col,cone,bxA(rw-R*.8,px));
    col=mix(col,alt*.1,bxA(abs(fract(atan(wq.y,wq.x)/TAU*32.)-.5)*TAU/32.*rw-.002,px)*step(R*.34,rw)*step(rw,R*.8)*bxFade(px,rw*TAU/32.)*.6);
    vec2 dn=wq/(R*.32);float dsh=clamp(.3+.8*dot(vec3(dn,sqrt(max(0.,1.-dot(dn,dn)))),vec3(-.45,.55,.7)),0.,1.25);
    col=mix(col,black,bxA(rw-R*.32-.006,px));col=mix(col,lit*dsh,bxA(rw-R*.32,px));
    col=mix(col,vec3(1.4),bxA(length(dn-vec2(-.38,.45))-.16,px/(R*.32))*.7);
    vec2 tq=q-vec2(0.,.215);float hd=bxBox(tq,vec2(.15,.058),.045);
    col=mix(col,black,bxA(hd-.012,px));col=mix(col,bxMetal(-tq.y/.06+.2,alt)*.62,bxA(hd,px));
    col=mix(col,black*.6,bxA(bxBox(tq,vec2(.075,.022),.02),px));
    float ht=clamp(max(BMHAT,bxOn(7.)),0.,1.);
    col=mix(col,mix(black+alt*.08,lit*2.+.15,ht),bxA(length(tq)-.017,px));
    vec2 bp=vec2(abs(q.x)-.33,q.y+.27);float bpd=bxBox(bp,vec2(.045,.028),.026);
    col=mix(col,black,bxA(bpd,px));col=mix(col,caseColour*.5,bxA(abs(bpd)-.005,px));
    tag=0.;
#endif
  }else if(ty<10.5){
    // TURNTABLE: the platter turns on the groove clock and scratches on the snare, the tone arm tracks inward over the bars, a pitch fader
    // rides the mids, the start button lights on the kick
    vec2 tq=q-vec2(-.07,-.015);float tr=length(tq);
    float spA=TAU*BMGRV*3.+BMSN*sin(BMSN*13.)*1.3;vec2 rq=rot(-spA)*tq;
    col=mix(col,black*.5,bxA(length(tq-vec2(.01,-.012))-.3,px)*.7);
    col=mix(col,black,bxA(tr-.302,px));
    col=mix(col,bxMetal(tq.y/.29-.2*tq.x/.29,body)*.6,bxA(tr-.292,px));
    col=mix(col,vec3(1.,.95,.9)*.7,bxA(abs(tr-.283)-.005,px)*step(.5,fract(atan(rq.y,rq.x)/TAU*40.))*bxFade(px,.045));
    col=mix(col,vec3(.026,.02,.034)+alt*.02,bxA(tr-.272,px));
    col=mix(col,vec3(.085,.075,.11)+alt*.05,bxA(abs(fract(tr*55.)-.5)/55.-.0022,px)*bxFade(px,1./55.)*step(.105,tr)*step(tr,.27));
    col+=vec3(.22,.21,.26)*pow(abs(cos(atan(tq.y,tq.x)-.75)),18.)*step(.105,tr)*bxA(tr-.27,px);
    col=mix(col,lit*1.05+.02,bxA(tr-.095,px));
    col=mix(col,alt*1.25+.03,bxA(abs(rq.y)-.016,px)*step(tr,.095)*step(.02,tr));
    col=mix(col,black,bxA(abs(tr-.06)-.003,px)*step(tr,.095));
    col=mix(col,vec3(.8,.82,.86),bxA(tr-.011,px));
    vec2 pv=vec2(.31,.24);float ta=mix(.45,.78,fract(phase/128.+metal));vec2 tip=pv+vec2(-sin(ta),-cos(ta))*.37;
    float da=bxSeg(q,pv,tip);
    col=mix(col,black*.4,bxA(bxSeg(q-vec2(.01,-.012),pv,tip)-.011,px)*.6);
    col=mix(col,black,bxA(da-.014,px));col=mix(col,vec3(1.15,1.12,1.18),bxA(da-.008,px));
    vec2 hq=rot(ta)*(q-tip);float hs=bxBox(hq,vec2(.022,.034),.006);
    col=mix(col,black,bxA(hs-.008,px));col=mix(col,alt*1.2+.05,bxA(hs,px));
    col=mix(col,black,bxA(length(q-pv)-.045,px));col=mix(col,bxMetal((q.y-pv.y)/.04,lit)*.8,bxA(length(q-pv)-.037,px));
    vec2 cw2=pv+vec2(sin(ta),cos(ta))*.075;col=mix(col,black,bxA(length(q-cw2)-.03,px));col=mix(col,vec3(.4,.42,.46),bxA(length(q-cw2)-.022,px));
    float fy=-.29+.2*clamp(bxBand(3.),0.,1.);vec2 fq2=q-vec2(.355,0.);
    col=mix(col,black,bxA(bxBox(fq2-vec2(0.,-.19),vec2(.007,.115),.006),px));
    float fc2=bxBox(fq2-vec2(0.,fy),vec2(.03,.018),.006);col=mix(col,black,bxA(fc2-.006,px));col=mix(col,bxMetal((q.y-fy)*30.,lit),bxA(fc2,px));
    vec2 sb=q-vec2(-.36,-.3);float sbd=bxBox(sb,vec2(.035,.026),.006);
    col=mix(col,black,bxA(sbd-.007,px));col=mix(col,mix(vec3(.35),vec3(2.2,.35,.25),clamp(uKick*1.2,0.,1.)),bxA(sbd,px));
    tag=0.;
  }else if(ty<11.5){
    // DAW SCREEN: an arrangement of coloured clips on five lanes scrolls under a fixed playhead; a clip under the playhead plays its
    // lane's band (its waveform swells and its colour lights), five send knobs below
    vec2 sq=q-vec2(0.,.06);float sd2=bxBox(sq,vec2(.39,.205),.018);
    col=mix(col,black,bxA(sd2-.016,px));
    vec3 scr=vec3(.022,.026,.04)+lit*.02;
    float lane=clamp(floor((sq.y+.19)/.076),0.,4.),ly=sq.y+.19-(lane+.5)*.076;
    scr=mix(scr,scr*1.6+.01,step(.5,mod(lane,2.)));
    float hdr=step(sq.x,-.3),sxp=sq.x+phase*.045,cx=fract(sxp*6.);
    vec4 hh=bxH(vec2(floor(sxp*6.),lane+model*7.),31.);
    float cl=step(.32,hh.x)*(1.-hdr),cbox=max(abs(cx-.5)/6.-.077,abs(ly)-.031);
    vec3 cc=bxC(lane+floor(metal*6.)+1.);
    float lb=clamp(bxBand(lane+1.+step(2.5,lane)),0.,1.),ph=1.-smoothstep(0.,.05,abs(sq.x+.04));
    float wv=.025*(.25+.75*clamp(spec(fract(sxp*1.3+lane*.17)*.8+.05),0.,1.))*(1.+.5*lb*ph);
    vec3 clip=cc*(.3+.35*ph*lb)+cc*.9*step(abs(ly),wv);
    scr=mix(scr,clip,bxA(cbox,px)*cl);
    scr=mix(scr,black,bxA(abs(cbox)-.0015,px)*cl*.6);
    scr=mix(scr,cc*.9,bxA(bxBox(vec2(sq.x+.345,ly),vec2(.03,.026),.006),px)*hdr);
    scr=mix(scr,vec3(1.9,1.85,1.7),bxA(abs(sq.x+.04)-.0035,px));
    scr=mix(scr,vec3(.22,.24,.28),bxA(abs(fract(sxp*24.)-.5)/24.-.0012,px)*bxFade(px,1./24.)*step(.19,sq.y));
    scr*=1.+.85*mp;col=mix(col,scr,bxA(sd2,px));
    col=mix(col,col*1.2+.04,bxA(abs(sq.x*.5+sq.y+.1)-.03,px)*step(sd2,0.)*.25);
    kn=vec2(5.,1.);ko=vec2(-.3,-.25);ksp=vec2(.15,.1);kr=.035;
#if HD>=1
  }else if(ty<12.5){
    // MODULAR RACK: a 3 x 3 grid of knobs turned by the bands, a jack field with band lamps, two patch cables slung across the panel
    vec2 ji=vec2(clamp(floor((q.x-.18)/.13+.5),0.,1.),clamp(floor((.2-q.y)/.12+.5),0.,3.)),jp=q-vec2(.18+ji.x*.13,.2-ji.y*.12);
    float jr=length(jp);
    col=mix(col,black,bxA(jr-.034,px));col=mix(col,bxMetal(jp.y/.03-.3*jp.x/.03,lit)*.75,bxA(jr-.028,px));
    col=mix(col,black,bxA(jr-.013,px));
    float jb=mod(ji.x+ji.y*2.,8.);
    col=mix(col,mix(black+alt*.1,alt*1.8+.1,smoothstep(.3,.8,bxBand(jb))),bxA(length(jp-vec2(.045,.035))-.008,px));
    {vec2 a0=vec2(.18,.08),a1=vec2(-.22,-.3);float L=a0.x-a1.x,t=clamp((q.x-a1.x)/L,0.,1.),sg=.16*(1.+.15*kk),yc=mix(a1.y,a0.y,t)-sg*4.*t*(1.-t),
      dy=((a0.y-a1.y)-sg*4.*(1.-2.*t))/L,cd=mix(1.,abs(q.y-yc)/sqrt(1.+dy*dy),step(a1.x,q.x)*step(q.x,a0.x));
     col=mix(col,black,bxA(cd-.017,px));col=mix(col,lit*(.5+.8*clamp(.5+(q.y-yc)/.02,0.,1.)),bxA(cd-.011,px));
     a0=vec2(.31,-.04);a1=vec2(-.02,-.31);L=a0.x-a1.x;t=clamp((q.x-a1.x)/L,0.,1.);sg=.1*(1.+.15*kk);yc=mix(a1.y,a0.y,t)-sg*4.*t*(1.-t);
     dy=((a0.y-a1.y)-sg*4.*(1.-2.*t))/L;cd=mix(1.,abs(q.y-yc)/sqrt(1.+dy*dy),step(a1.x,q.x)*step(q.x,a0.x));
     col=mix(col,black,bxA(cd-.017,px));col=mix(col,alt*(.5+.8*clamp(.5+(q.y-yc)/.02,0.,1.)),bxA(cd-.011,px));}
    kn=vec2(3.,3.);ko=vec2(-.3,.19);ksp=vec2(.13,-.135);kr=.043;tag=0.;
  }else{
    // SAMPLER: a waveform screen with a moving playhead and slice markers, a jog wheel that turns on the groove clock (its centre ring
    // lights on the kick), six knobs
    vec2 sq=q-vec2(0.,.205);float sd2=bxBox(sq,vec2(.37,.07),.014);
    col=mix(col,black,bxA(sd2-.014,px));
    float wx=clamp((sq.x+.36)/.72,0.,1.),amp=.058*(.15+.85*clamp(spec(.04+fract(wx*2.+.13*floor(phase/4.))*.7),0.,1.)),phx=fract(phase*.125);
    vec3 scr=vec3(.02,.03,.05)+alt*.03;
    scr=mix(scr,mix(lit*.5,lit*1.6+.1,step(wx,phx)),bxA(abs(sq.y)-amp,px)*step(abs(sq.y),.06));
    scr=mix(scr,vec3(1.8),bxA(abs(wx-phx)*.72-.002,px));
    scr=mix(scr,alt*1.2,bxA(abs(fract(wx*4.)-.5)*.18-.0012,px)*step(.045,abs(sq.y))*.8);
    scr*=1.+.85*mp;col=mix(col,scr,bxA(sd2,px));
    vec2 jq=q-vec2(-.15,-.1);float jr=length(jq),spin=TAU*BMGRV*2.;
    col=mix(col,black*.5,bxA(length(jq-vec2(.008,-.01))-.19,px)*.7);
    col=mix(col,black,bxA(jr-.19,px));
    col=mix(col,vec3(.06,.06,.07)+vec3(.1)*step(.5,fract((atan(jq.y,jq.x)-spin)/TAU*36.))*bxFade(px,.03),bxA(jr-.182,px));
    col=mix(col,bxMetal((jq.y-.3*jq.x)/.15,body)*.65,bxA(jr-.15,px));
    col=mix(col,black,bxA(abs(fract(jr*40.)-.5)/40.-.0015,px)*step(jr,.15)*step(.06,jr)*bxFade(px,1./40.)*.35);
    vec2 dmp=jq-vec2(cos(spin),sin(spin))*.105;
    col=mix(col,black*.6,bxA(length(dmp)-.024,px));col=mix(col,bxMetal(-dmp.y/.02,body)*.45,bxA(length(dmp)-.018,px));
    col=mix(col,black,bxA(jr-.05,px));
    col=mix(col,mix(lit*.25,lit*2.+.15,clamp(uKick*1.2,0.,1.)),bxA(abs(jr-.035)-.008,px));
    kn=vec2(2.,3.);ko=vec2(.17,.065);ksp=vec2(.15,-.13);kr=.044;tag=0.;
#endif
  }
#if HD>=1
  // the knob job: a rubber skirt with a knurled rim, a metal cap, a lit pointer that turns with the knob's band
  if(kn.x>.5){
    vec2 ki=clamp(floor((q-ko)/ksp+.5),vec2(0.),kn-1.),kq=q-ko-ki*ksp;
    float kd=length(kq),kb=mod(ki.x+ki.y*kn.x+model,8.),ka=-2.3+4.6*clamp(bxBand(kb),0.,1.);
    col=mix(col,black*.45,bxA(length(kq-vec2(.006,-.008))-kr,px)*.7);
    col=mix(col,black,bxA(kd-kr-.007,px));
    col=mix(col,mix(vec3(.05,.05,.06),caseColour*.3,.4)*(.6+.8*clamp(.5+(kq.y-kq.x)/kr*.7,0.,1.)),bxA(kd-kr,px));
    col=mix(col,black,bxA(abs(fract(atan(kq.y,kq.x)/TAU*24.)-.5)*TAU/24.*kd-.0016,px)*step(kr*.66,kd)*bxFade(px,kr*.25)*.7);
    col=mix(col,bxMetal(kq.y/kr*.9-.3*kq.x/kr,lit)*.75,bxA(kd-kr*.64,px));
    col=mix(col,mix(lit,alt,step(.5,fract(kb*.5)))*1.7+.1,bxA(bxSeg(kq,vec2(0.),vec2(sin(ka),cos(ka))*kr*.82)-kr*.12,px)*(.75+.4*clamp(bxOn(kb),0.,1.)));
  }
#endif
  // the hat strip: eight LEDs along the top edge; a pattern that changes every sixteenth fires on the hats, the rest on the top bands
  {float li=clamp(floor((q.x+.24)/.06),0.,7.);vec2 lq=vec2(q.x+.24-(li+.5)*.06,q.y-.322);
   float pat=step(.42,fract(li*.37+floor(phase*4.)*.61+metal*3.));
   float hon=clamp(BMHAT*1.4*pat+.8*clamp(bxOn(6.+mod(li,2.)),0.,1.)*(1.-pat),0.,1.);
   vec3 lc2=mix(mix(vec3(.3,1.9,.6),vec3(2.1,1.4,.15),step(4.5,li)),vec3(2.2,.3,.2),step(6.5,li));
   float lr=length(lq);
   col=mix(col,black,bxA(lr-.0175,px));
   col=mix(col,mix(lc2*.08+black,lc2,hon),bxA(lr-.0125,px));
   col=mix(col,vec3(1.8),bxA(length(lq-vec2(-.003,.004))-.0035,px)*(.25+.75*hon));}
  // a badge over a top corner: a star, a lightning bolt, a crown or a record badge. (26 Nov) A small enamel badge with a polished metal rim
  // and a crisp glint, set square on the case (it was a big tilted paper sticker: the toy look)
  if(fract(model*.377+metal*1.7)<.7){
    float sR=step(.5,fract(model*.71+.3));
    vec2 sp=rot(.12*(fract(model*1.37)-.5))*(q-vec2(mix(-.345,.345,sR),.305))/.8;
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
  if(tag>.5&&fract(model*.61+metal)<.55){
    vec2 gq=q-vec2(mix(-.17,.08,fract(model*.47)),-.31);gq.x+=.35*gq.y;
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
// A single continuous coaxial monitor in the ring formation. The surround, diaphragm and dust cap
// share a centre; the cabinet stays still while the kick deforms only the cone.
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
  vec2 dn=p/cp;float dome=sqrt(max(0.,1.-dot(dn,dn)));
  vec3 cap=bxMetal(dn.y*.9-.35*dn.x+.15,accent)*(.55+.45*dome);
  cap*=1.-.2*bxA(abs(fract(r*95.)-.5)/95.-.0015,px)*bxFade(px,1./95.);
  col=mix(col,black,bxA(r-cp-.012,px));
  col=mix(col,cap,bxA(r-cp,px));
  {vec2 cq=dn*.1*(1.-.14*kk);float cpx=px/cp*.1;
   float dCr=max(bxBox(cq-vec2(0.,-.008),vec2(.062,.042),.004),(cq.y-.004-.05*(1.-abs(fract(cq.x/.06+.5)-.5)*2.))*.7);
   col=mix(col,black,bxA(dCr-.01,cpx));
   col=mix(col,vec3(2.,1.45,.3)*(.6+.45*smoothstep(-.05,.05,cq.y)),bxA(dCr,cpx));
   vec2 tq2=vec2(cq.x-clamp(floor(cq.x/.06+.5),-1.,1.)*.06,cq.y-.058);
   col=mix(col,black,bxA(length(tq2)-.016,cpx));col=mix(col,vec3(2.,1.45,.3)*(.8+.4*smoothstep(-.01,.01,tq2.y)),bxA(length(tq2)-.0085,cpx));
   col=mix(col,vec3(1.15,.7,.1),bxA(abs(cq.y+.034)-.0075,cpx)*step(dCr,-.002));
   float jx=cq.x-clamp(floor(cq.x/.03+.5),-1.,1.)*.03;
   col=mix(col,mix(vec3(.4,.04,.06),vec3(2.3,.3,.25),max(hit,kk)),bxA(length(vec2(jx,cq.y+.034))-.0055,cpx));
   col=mix(col,vec3(1.9),bxA(abs(cq.y-.022+.3*cq.x)-.003,cpx)*step(dCr,-.004)*.6);}
#if HD>=1
  // (v27) eight chrome bolts round the trim ring
  {vec2 bq=vec2((fract(a/TAU*8.+.0625)-.5)*TAU/8.*r,r-.932);float bl2=length(bq);
   col=mix(col,black,bxA(bl2-.022,px));col=mix(col,bxMetal(bq.y/.02+.3,lacquer)*.9,bxA(bl2-.016,px));
   col=mix(col,black,bxA(max(abs(bq.x+bq.y)-.003,bl2-.012),px)*.8);}
#endif
  col+=metal*bxA(abs(r-cp)-.008,px)*(.22+.46*side);
  // Stereo level strips are inset in the two shoulders, each keyed to its own frequency range.
  float row=floor((a+PI)/TAU*48.),sector=mod(row+4.,24.);
  float tick=bxA(abs(r-.833)-.012,px)*bxA(abs(fract((a+PI)/TAU*48.)-.5)-.32,px*8.);
  float range=clamp(bxBand(a<0.?2.:5.),0.,1.),onLed=step(sector,4.+10.*range)*step(sector,13.);
  col+=tick*mix(accent,lamp,smoothstep(7.,12.,sector))*(.09+onLed*(.57+.40*hit));
  return col;
}
// the characters. q: object units (cell = [-.5,.5]^2, up = +y), pf: pixel in q units, e: band envelope (smooth,
// geometry), on: band onset (light), c1 body, c2 accent, c3 detail, ik: ink weight (fades when far), rnd: round hero
vec3 bxObj(vec3 col,vec2 q,float ty,float pf,float e,float on,vec3 c1,vec3 c2,vec3 c3,float lod,float ik,float mo,
           float bl,float md,float sd,float tb,float rnd){
  if(ty>8.5) return bxInstrument(col,q,ty-9.,pf,c1,c2,c3,tb,e);
  float lw=max(.011,1.1*pf),l2=1.-smoothstep(.03,.07,pf);
  vec3 sh=col*mix(.4,.75,smoothstep(.03,.1,pf)),W=vec3(1.8,1.75,1.65)*(1.-.3*smoothstep(.015,.07,pf));vec2 so=vec2(.03,-.036),fq=vec2(9.);float fs=1.,ey=1.;
  float isS=step(ty,.5),isB=step(abs(ty-3.),.5);
  // ---- shared cabinet: drop shadow, ink-outlined body, bevel highlight (all but the notes)
  if(ty<4.5||ty>5.5){
    if(isB>.5){vec2 hq=q-vec2(0.,.255);col=bxL(col,max(abs(bxBox(hq,vec2(.27,.085),.075))-.026,-hq.y),c3,lw*.8,pf,ik);}
    vec3 bb=mix(vec3(.36,.42,.07),vec3(.42,.28,.045),step(.5,ty));bb=mix(bb,vec3(.42,.42,.03),step(1.5,ty));bb=mix(bb,vec3(.45,.26,.06),step(2.5,ty));
    bb=mix(bb,vec3(.4,.41,.05),step(3.5,ty));bb=mix(bb,vec3(.43,.34,.05),step(4.5,ty));bb=mix(bb,vec3(.4,.4,.06),step(6.5,ty));bb=mix(bb,vec3(.44,.28,.045),step(7.5,ty));
    vec2 bq=q-vec2(0.,-.06*isB);
    float db=mix(bxBox(bq,bb.xy,bb.z*.6),length(q)-.46,rnd);
    col=mix(col,sh,bxA(mix(bxBox(bq-so,bb.xy,bb.z*.6),length(q-so)-.46,rnd),pf));
    col=bxL(col,db,mix(vec3(dot(c1,vec3(.2126,.7152,.0722))),c1,.84)*.86,lw,pf,ik);   // (26 Nov) the body a deeper, less candy tone of its colour
    // (v25) materials instead of flat candy fills: lacquered cabinets (a deep tone at the foot, a long diagonal gloss streak and a hairline
    // under it), anodised brushed metal on the amp, the mixer and the synth (fine horizontal grain, a broad vertical sheen)
    if(db<0.){
      float isM=step(3.5,ty)*step(ty,4.5)+step(5.5,ty)*step(ty,6.5)+step(7.5,ty),gy=smoothstep(-.45,.45,q.y),gs=q.x*.75+q.y*.66;
      float lac=(.4+.58*gy+.38*bxA(abs(gs+.17)-.04,pf)*l2+.22*bxA(abs(gs+.05)-.007,pf)*l2)*(.84+.28*bxA(.1-.12*q.x-q.y,pf*1.5));   // (26 Nov) + a reflected horizon
      float br=(.5+.38*gy)*(.84+.32*h11(floor(q.y*150.)+sd*31.)*bxFade(pf,1./150.))+.32*exp(-pow((q.x+.17)*3.2,2.));
      col*=mix(1.,mix(lac,br,isM),1.-smoothstep(-lw*2.,-.005,db));
    }
    col=mix(col,c1*1.35+.03,bxA(abs(db+.03)-lw*.3,pf)*l2*(isS+isB+step(5.5,ty)));
  }
  // ---- shared woofer: the speaker's (one, face on the dust cap) and the boombox's pair behind perforated grilles; pumps with the band and the
  // kick. (v25) Built like real drivers: a chrome trim ring with a horizon of light, a dark rubber surround roll (lit from under in the accent
  // colour on the band's onsets), a shaded paper cone with pleats and a bright ring that rides out across it with the kick, a domed dust cap.
  if(isS+isB>.5){
    vec2 wq=mix(q-vec2(0.,-.075*(1.-rnd)),vec2(abs(q.x)-.25,q.y+.1),isB);
    float ke=uP1.z,R=mix(mix(.25,.37,rnd),.13,isB)*(1.+.22*e+.26*ke+.12*BMSN+.2*BMBP),rw=length(wq),cr=R*.78,lv=dot(wq/max(rw,1e-4),vec2(-.6,.8));
    float cap=cr*mix(.5,.36,isB)*(1.+.2*ke),sc=clamp((rw-cap)/(cr-cap),0.,1.),sr=clamp((rw-cr)/(R-cr),0.,1.),roll=sin(sr*PI);
    // the kick fires a shockwave ring out of every cone
    col=mix(col,c2*1.9+c1*.2,bxA(abs(rw-R*(1.15+1.1*(1.-ke)))-lw*.7,pf)*smoothstep(.05,.5,ke)*ke*ik);
    col=bxL(col,rw-R*1.1,bxMetal(lv*1.3,c2),lw*.8,pf,ik);
    vec3 rub=c2*.06+vec3(.02,.018,.03)+vec3(.34,.33,.38)*roll*roll*roll*clamp(.3+.7*lv,0.,1.);
    col=bxL(col,rw-R,mix(rub,c2*1.6+.08,min(on,1.)*(.35+.55*roll)),lw*.5,pf,ik);
    vec3 cn=c2*(.3+.55*(1.-sc))*(.85-.3*lv*sc)+c2*.7*ke*exp(-pow((sc-1.+ke)*7.,2.));
    col=bxL(col,rw-cr,cn,lw*.45,pf,ik);
    float rl=abs(fract(rw/cr*3.5)-.5)*cr/3.5;
    col=mix(col,c2*.22,bxA(rl-lw*.2,pf)*l2*step(rw,cr-lw)*step(cr*.6,rw)*.8);
    if(rw<cr&&rw>cap){float an=atan(wq.y,wq.x),pl=abs(fract(an/TAU*48.)-.5)*TAU/48.*rw;
      col=mix(col,c2*.2,bxA(pl-.003,pf)*bxFade(pf,rw*TAU/48.)*.6*ik);
#if HD>=2
      pl=abs(fract(rw/cr*18.)-.5)/18.*cr;col=mix(col,c2*.7,bxA(pl-.0015,pf)*bxFade(pf,cr/18.)*.5*ik);
#endif
    }
    vec2 dn=wq/cap;float dsh=clamp(.3+.8*dot(vec3(dn,sqrt(max(0.,1.-dot(dn,dn)))),vec3(-.45,.55,.7)),0.,1.25);
    col=bxL(col,rw-cap,mix(c3*dsh,bxMetal(dn.y-.3*dn.x,c3),isB),lw*.6,pf,ik);
    col=mix(col,c3*.5+vec3(.9,.88,.86),bxA(length(dn-vec2(-.4,.47))-.075,pf/cap)*l2*.8);
    fq=wq/cap;fs=cap;
    if(isB>.5&&rw<R){vec2 g=vec2(1.,1.732),wg=wq/R*9.,ga=mod(wg,g)-.5*g,gb=mod(wg+.5*g,g)-.5*g;
      float hr=bxA((sqrt(min(dot(ga,ga),dot(gb,gb)))-.34)/9.,pf/R);
      col=mix(col,bxMetal((wq.y-.35*wq.x)/R*.9+.15,c1)*.42,mix(.42,1.-hr,bxFade(pf/R,1./9.))*bxA(rw-R+lw*.6,pf));}
#if HD>=1
    if(isS>.5&&rnd<.5&&rw>R){float an=atan(wq.y,wq.x);vec2 bq2=vec2((fract(an/TAU*8.+.0625)-.5)*TAU/8.*rw,rw-R*1.05);
      float fb2=bxFade(pf,.035);col=mix(col,BXK,bxA(length(bq2)-.012,pf)*fb2);col=mix(col,vec3(1.,.98,1.05)*(.5+.6*clamp(.5+lv,0.,1.)),bxA(length(bq2-vec2(-.002,.003))-.0065,pf)*fb2);
      col=mix(col,BXK,bxA(bxSeg(bq2,vec2(-.006,-.006),vec2(.006,.006))-.0014,pf)*bxFade(pf,.012));}
#endif
  }
  if(ty<.5){
    // SPEAKER CABINET: tweeter (air) and corner screws
    if(rnd<.5){vec2 sq=abs(q)-vec2(.29,.355);col=mix(col,BXK,bxA(length(sq)-.02,pf)*l2);
    vec2 tq=q-vec2(0.,.29);float tr=.06*(1.+.35*bxBand(7.)+.9*BMHAT);
    vec2 sa=q-vec2(.29,.355)*vec2(sign(q.x+1e-4),sign(q.y+1e-4));col=mix(col,c1*2.,bxA(bxSeg(sa,vec2(-.012),vec2(.012))-.0025,pf)*bxFade(pf,.018));
    {vec2 lq=vec2(abs(q.x)-.2,q.y-.29);float li=clamp(floor(lq.x/.06+.5),-1.,1.);lq.x-=li*.06;
     float lon=smoothstep(0.,.1,e-(.2+.26*(li+1.))),dl=bxBox(lq,vec2(.017,.026),.007);
     col=mix(col,BXK,bxA(dl-lw*.4,pf)*ik*l2);col=mix(col,mix(c1*.28,mix(vec3(.3,1.9,.6),vec3(2.,.45,.2),(li+1.)*.5),lon),bxA(dl,pf)*l2);}
    // (v25) the tweeter is a chrome horn round a dark silk dome; the hats shimmer across the dome as fine rings running outward
    float tl=length(tq),ht=max(bxOn(7.),BMHAT),rp=mix(.5,.5+.5*cos(tl/tr*28.-uTime*26.),bxFade(pf,tr/5.));
    col=bxL(col,tl-tr,bxMetal(dot(tq/max(tl,1e-4),vec2(-.6,.8))*1.2,c3),lw*.7,pf,ik);
    col=bxL(col,tl-tr*.6,mix(c3*.1+BXK,c2*1.7+.12,ht*(.35+.65*rp)),lw*.4,pf,ik*l2);
    col=mix(col,vec3(1.45,1.42,1.4),bxA(length(tq-vec2(-.2,.25)*tr)-tr*.12,pf)*l2*.8);}
  }else if(ty<1.5){
    // CASSETTE: the reels are its eyes and spin with the low mids, a mouth on the label
    vec2 lq=q-vec2(0.,.035);float dl=bxBox(lq,vec2(.355,.18),.03);
    col=bxL(col,dl,c2,lw*.6,pf,ik);
    col=mix(col,c3,bxA(max(dl,.1-lq.y),pf));
    col=mix(col,BXK,bxA(abs(lq.y-.1)-lw*.3,pf)*l2*step(dl,0.));
    if(dl<0.&&lq.y>.02&&lq.y<.09)col=mix(col,BXK*2.5,.8*bxPrint(lq*vec2(1.2,1.),34.,pf,sd));
    float dw=bxBox(q,vec2(.22,.075),.07);
    col=bxL(col,dw,c3*.15+vec3(.03,.02,.07),lw*.6,pf,ik);
    if(dw<0.)col*=1.-.4*bxA(abs(fract(q.y*26.)-.5)/26.-.012,pf)*bxFade(pf,1./26.);
    vec2 rq=vec2(abs(q.x)-.13,q.y);float rr=length(rq);
    float tpk=abs(fract(tb/96.+sd)*2.-1.);
    col=mix(col,vec3(.5,.22,.12)*(1.+c2*.3),bxA(rr-.06-.03*mix(tpk,1.-tpk,step(0.,q.x))-.008*e,pf)*step(dw,0.));
    {vec2 mb=vec2(lq.x+.3,lq.y-.142);float si=clamp(floor(mb.x/.06),0.,9.),dsg=bxBox(vec2(mb.x-(si+.5)*.06,mb.y),vec2(.021,.015),.004);
     col=mix(col,mix(BXK,mix(c2,vec3(2.,.4,.25),step(7.5,si))*1.5+.1,step(si+.5,e*10.5)),bxA(dsg,pf)*l2*step(dl,-.01));}
    col=bxL(col,rr-.058,W,lw*.5,pf,ik);
    float cx=(rot(-TAU*BMGRV*(1.+floor(fract(sd*5.3)*3.)))*vec2(rq.x*sign(q.x+1e-4),rq.y)).x/max(rr,1e-4),c2x=cx*cx;
    col=mix(col,BXK,bxA(abs(rr-.03)-.009+.008*smoothstep(.55,.95,((32.*c2x-48.)*c2x+18.)*c2x-1.),pf)*l2);
    vec2 bq=q-vec2(0.,-.235);
    col=bxL(col,bxBox(bq,vec2(.23,.045),.015),c1*.75,lw*.6,pf,ik);
    col=mix(col,BXK,bxA(min(length(vec2(abs(bq.x)-.11,bq.y)),length(abs(q)-vec2(.385,.245)))-.017,pf)*l2);
    fq=(q-vec2(0.,-.112))/.09+vec2(0.,-.33);fs=.09;ey=0.;
  }else if(ty<2.5){
    // RECORD on a striped sleeve: grooves, a sheen that turns a quarter per beat, a smiling label
    float st=(abs(fract((q.x-q.y)*4.)-.5)-.17)/4.;
    col=mix(col,c3,bxA(st,pf)*bxA(bxBox(q,vec2(.42,.42),.03)+lw,pf)*(1.-smoothstep(.1,.25,pf*4.)));
    float rr=length(q),dr=rr-.4;
    col=bxL(col,dr,vec3(.04,.028,.07)+c2*.07,lw,pf,ik);
    float gl=abs(fract(rr*44.)-.5)/44.;
    col=mix(col,c2*.3+.05,bxA(gl-.003,pf)*(1.-smoothstep(.2,.45,pf*44.))*step(.17,rr)*bxA(dr+.02,pf)*.75);
#if HD>=1
    if(rr>.165&&rr<.395){float bd=abs(fract((rr-.17)/.225*4.)-.5)/4.*.225;col=mix(col,c2*.1+.03,bxA(bd-.003,pf)*bxFade(pf,.01));
      float gq=110.;for(int i=BM0;i<HD;i++){float gw=abs(fract(rr*gq)-.5)/gq;col=mix(col,c2*(.22-.03*float(i))+.04+.2*spec(rr*2.-.34)*c2,bxA(gw-.0018/(1.+float(i)),pf)*(1.-smoothstep(.2,.45,pf*gq))*.55);gq*=2.5;}}
#endif
    float cx=(rot(-TAU*BMGRV*(1.+floor(fract(sd*3.1)*2.))+BMSN*sin(BMSN*14.)*1.4)*q).x/max(rr,1e-4),c2x=cx*cx,sn=c2x*c2x*c2x*c2x*c2x;
    col=mix(col,c2*1.2+.18,sn*.5*step(.165,rr)*bxA(dr+.012,pf));
    col=bxL(col,rr-.155,c2,lw*.6,pf,ik);
    col=mix(col,c3,bxA(abs(rr-.138)-.01,pf)*l2);
#if HD>=1
    if(rr<.125&&rr>.06){vec2 lr=rot(-TAU*BMGRV*(1.+floor(fract(sd*3.1)*2.)))*q;col=mix(col,BXK*2.,.75*bxPrint(vec2(atan(lr.y,lr.x)*.11,rr),30.,pf,sd));}
#endif
    if(l2>0.){float ta=mix(.06,.6,fract(tb/64.+sd))+.035*uP1.z;vec2 pv=vec2(.37,.37),tip=pv+.36*vec2(-sin(ta),-cos(ta));
      float da=bxSeg(q,pv,tip)-.013,dh=bxBox(rot(-ta)*(q-tip),vec2(.03,.045),.012),dp=length(q-pv)-.055;
      col=mix(col,sh,bxA(bxSeg(q-so*.6,pv,tip)-.013,pf)*l2*.7);
      col=mix(col,BXK,bxA(min(da,min(dh,dp))-lw*.5,pf)*ik*l2);
      col=mix(col,vec3(1.3,1.27,1.36),bxA(da,pf)*l2);col=mix(col,c3,bxA(min(dh,dp),pf)*l2);
      col=mix(col,BXK,bxA(length(q-pv)-.02,pf)*l2);}
    fq=q/.12;fs=.12;
  }else if(ty<3.5){
    // BOOMBOX: a live spectrum display, the tape door is its mouth
    vec2 dq=q-vec2(0.,.11);
    col=bxL(col,bxBox(dq,vec2(.27,.058),.02),vec3(.02,.03,.06)+c3*.08,lw*.6,pf,ik);
    float bi=clamp(floor((dq.x+.25)*24.),0.,11.),bx=(bi+.5)/12.,hb=.012+.085*clamp(spec(.03+bx*.9),0.,1.);
    float dbar=bxBox(vec2(dq.x+.25-(bi+.5)/24.,dq.y+.046-hb*.5),vec2(.013,hb*.5),.004);
    col=mix(col,mix(c2,c3,bx)*1.7+.1,bxA(dbar,pf)*l2*step(abs(dq.x),.255));
    if(abs(dq.x)<.265&&abs(dq.y)<.052)col=mix(col,BXK,bxA(abs(fract(dq.y*96.)-.5)/96.-.0014,pf)*bxFade(pf,1./96.)*.85);
    vec2 mq=q-vec2(0.,-.115);
    col=bxL(col,bxBox(mq,vec2(.07,.07),.02),c3,lw*.5,pf,ik);
    // (v25) the door is a tape deck, not a mouth: a smoked window with two reels turning on the groove clock, a red record lamp on the snare
    {vec2 wq2=mq-vec2(0.,.012);float dw2=bxBox(wq2,vec2(.05,.024),.008);col=bxL(col,dw2,vec3(.03,.025,.05)+c3*.06,lw*.4,pf,ik);
     vec2 rq2=vec2(abs(wq2.x)-.025,wq2.y);float rr2=length(rq2),ra2=atan(rq2.y,rq2.x)+TAU*BMGRV*2.*sign(wq2.x+1e-4);
     col=mix(col,vec3(1.3,1.27,1.25),bxA(abs(rr2-.012)-.003,pf)*step(dw2,0.));
     col=mix(col,vec3(1.3,1.27,1.25),bxA(max(abs(fract(ra2/TAU*3.)-.5)*TAU/3.*rr2-.0018,rr2-.012),pf)*step(dw2,0.)*l2);
     col=bxL(col,length(mq-vec2(.045,-.045))-.009,mix(vec3(.25,.02,.03),vec3(2.2,.25,.2),max(BMSN,.2)),lw*.3,pf,ik*l2);}
    fq=vec2(9.);
#if HD>=1
    {vec2 hv=vec2(abs(q.x)-.27,q.y-.2);float fr2=bxFade(pf,.03);col=mix(col,BXK,bxA(length(hv)-.014,pf)*fr2);col=mix(col,c3*1.6+.1,bxA(length(hv)-.009,pf)*fr2);
     float ti=clamp(floor((q.x+.075)/.03),0.,4.);vec2 tk=vec2(q.x+.075-(ti+.5)*.03,q.y-.027);float dt2=bxBox(tk,vec2(.011,.012),.003),ft2=bxFade(pf,.03);
     col=mix(col,BXK,bxA(dt2-.003,pf)*ft2);col=mix(col,mix(c2,c1*1.6,step(1.5,ti))*1.2,bxA(dt2,pf)*ft2);
     col=mix(col,BXK,bxA(length(tk)-.0042,pf)*bxFade(pf,.01)*.8);}
#endif
    {vec2 kq=vec2(abs(q.x)-.045,q.y+.262);float kr=length(kq),ka=(-2.2+4.4*clamp(e,0.,1.))*sign(q.x+1e-4);
     col=mix(col,BXK,bxA(kr-.028-lw*.4,pf)*ik*l2);col=mix(col,c2,bxA(kr-.028,pf)*l2);
     col=mix(col,BXK,bxA(bxSeg(kq,vec2(0.),vec2(sin(ka),cos(ka))*.022)-.007,pf)*l2);}
  }else if(ty<4.5){
    // VU AMP: the needle swings with its band, knob eyes turn with it, a strip of band LEDs, a grin
    vec2 vq=q-vec2(0.,.15);float dv=bxBox(vq,vec2(.31,.16),.05);
    // (v25) a backlit amber meter face (warm in the middle, falling off to the bezel), brighter as its band rises
    col=bxL(col,dv,mix(vec3(1.5,.95,.36),c3,.12)*(.6+.4*(1.-.75*length(vq/vec2(.31,.16))))*(.82+.3*clamp(e,0.,1.)),lw*.7,pf,ik);
    vec2 pv=q-vec2(0.,-.03);float ra=length(pv),aa=atan(pv.x,pv.y);
    float inA=step(abs(aa),.85)*step(dv,0.)*l2;
    vec3 tc=mix(BXK,vec3(2.,.12,.18),step(.42,aa));
    float tk=min(max(abs(fract(aa*5.625+.5)-.5)/5.625*ra-.006,abs(ra-.24)-.03),abs(ra-.215)-.005);
    col=mix(col,tc,bxA(tk,pf)*inA);
    {float ft=abs(fract(aa*22.5+.5)-.5)/22.5*ra;col=mix(col,tc,bxA(max(ft-.0025,abs(ra-.232)-.014),pf)*inA*bxFade(pf,ra/22.5));
     vec2 pq=q-vec2(0.,-.17);if(dv>0.&&abs(pq.x)<.3&&abs(pq.y)<.035)col=mix(col,BXK*1.8,.6*bxPrint(pq,30.,pf,sd));}
#if HD>=1
    {vec2 sv=abs(vq)-vec2(.275,.125);float fs2=bxFade(pf,.03);col=mix(col,BXK,bxA(length(sv)-.013,pf)*fs2);col=mix(col,vec3(1.5,1.45,1.3),bxA(length(sv)-.009,pf)*fs2);
     col=mix(col,BXK,bxA(bxSeg(sv,vec2(-.006,-.006),vec2(.006,.006))-.0015,pf)*bxFade(pf,.012));
     col=mix(col,col*1.25+.1,bxA(abs(vq.x+vq.y*.6+.12)-.012,pf)*step(dv,-.02)*bxFade(pf,.05)*.5);}
#endif
    float na=-.82+1.64*clamp(.4*e+.75*max(bxBand(2.),bxBand(3.)),0.,1.);   // (v27) the needle rides the mids
    col=mix(col,vec3(.9,.05,.08),bxA(bxSeg(pv,vec2(0.),vec2(sin(na),cos(na))*.27)-.009,pf)*step(dv,0.));
    col=bxL(col,ra-.04,c2,lw*.5,pf,ik*step(dv,0.));
    float li=clamp(floor((q.x+.3)/.075),0.,7.);vec2 lq=vec2(q.x+.3-(li+.5)*.075,q.y+.085);
    // (v25) the band lamps are a row of glass valves: smoked glass, a filament that glows up amber with its band (hotter toward the highs)
    {float gT=smoothstep(.12,.65,bxBand(li)),dT=bxBox(lq,vec2(.021,.036),.019);
     vec3 fil=mix(vec3(2.1,.75,.12),vec3(2.2,.3,.2),li/7.);
     col=bxL(col,dT,mix(vec3(.03,.025,.045)+c3*.05,fil*(.25+.95*gT),exp(-dot(lq/vec2(.013,.03),lq/vec2(.013,.03)))*(.2+.8*gT)),lw*.4,pf,ik*l2);
     col=mix(col,vec3(1.2,1.18,1.2),bxA(bxSeg(lq,vec2(-.011,-.02),vec2(-.011,.02))-.0035,pf)*l2*.5);}
    vec2 kq=vec2(abs(q.x)-.2,q.y+.25);
    col=bxL(col,length(kq)-.075,mix(c3*.22+.012,bxMetal((kq.y-.3*kq.x)/.05,c3)*.85,bxA(length(kq)-.05,pf)),lw*.6,pf,ik);   // (26 Nov) rubber skirt, metal cap
    float ka=(-2.2+4.4*clamp(e,0.,1.))*sign(q.x+1e-4);
    {float kr=length(kq),kan=atan(kq.y,kq.x);if(kr<.075&&kr>.05){float rg=abs(fract(kan/TAU*30.)-.5)*TAU/30.*kr;col=mix(col,BXK,bxA(rg-.0018,pf)*bxFade(pf,kr*TAU/30.)*.7);}}
    col=mix(col,BXK,bxA(bxSeg(kq,vec2(0.),vec2(sin(ka),cos(ka))*.058)-.014,pf)*l2);
    col=mix(col,vec3(1.45,1.4,1.35),bxA(bxSeg(kq,vec2(sin(ka),cos(ka))*.052,vec2(sin(ka),cos(ka))*.072)-.005,pf)*l2);
    fq=(q-vec2(0.,-.27))/.075+vec2(0.,-.33);fs=.075;ey=0.;
  }else if(ty<5.5){
    // MUSIC NOTES: a chubby eighth note (or a beamed pair) that hops with its band, a face on the note head
    q.y+=.04-.08*e;
    float two=step(.5,fract(sd*3.7)),sc=mix(1.,.82,two);
    vec2 h1=mix(vec2(-.09,-.17),vec2(-.19,-.2),two),h2=vec2(.15,-.135);
    vec2 hf=mix(h1,h2,two*step(length(q-h2),length(q-h1)));
    vec2 a1=rot(.4)*(q-hf);
    float x1=h1.x+.15*sc,x2=h2.x+.15*sc,sR=two*step(.5*(x1+x2),q.x);
    vec2 hs=mix(h1,h2,sR);float xs=mix(x1,x2,sR),ytop=.29+.04*sR;
    float dsm=bxBox(q-vec2(xs,(hs.y+ytop)*.5),vec2(.024,(ytop-hs.y)*.5),.02);
    float fl=mix(min(bxSeg(q,vec2(x1,.29),vec2(x1+.13,.13)),bxSeg(q,vec2(x1+.13,.13),vec2(x1+.1,.03)))-.032,bxSeg(q,vec2(x1,.27),vec2(x2,.31))-.045,two);
    float dn=min((length(a1/(vec2(.17,.125)*sc))-1.)*.125*sc,min(dsm,fl));
    col=mix(col,sh,bxA((length((rot(.4)*(q-so-hf))/(vec2(.17,.125)*sc))-1.)*.12,pf));
    // (v25) the notes are polished chrome in the accent colour (a reflected horizon across them), not flat candy
    col=bxL(col,dn,bxMetal((q.y+.06)*3.2-.8*q.x,c2*1.15),lw,pf,ik);
    col=mix(col,vec3(1.4,1.38,1.36),bxA(length(a1-vec2(-.07,.06)*sc)-.022*sc,pf)*l2*.8);
  }else if(ty<6.5){
    // (v20b) MIXER: five faders ride their bands (bass on the left) over engraved scales, a clip lamp over each, a grin under the panel
    float fi=clamp(floor((q.x+.375)/.15),0.,4.),fx0=q.x+.375-(fi+.5)*.15,fbn=floor(fi*1.7+.5),fl=clamp(bxBand(fbn),0.,1.);
    vec2 sq=vec2(fx0,q.y-.08);
    col=mix(col,BXK,bxA(bxBox(sq,vec2(.009,.17),.007),pf)*l2);
    {float tk=abs(fract(sq.y*20.+.5)-.5)/20.;col=mix(col,c1*.3,bxA(max(tk-.004,max(abs(abs(sq.x)-.036)-.013,abs(sq.y)-.165)),pf)*bxFade(pf,.05));}
    float fy=-.15+.3*fl,dc=bxBox(vec2(sq.x,sq.y-fy),vec2(.047,.028),.01);
    col=mix(col,sh,bxA(bxBox(vec2(sq.x,sq.y-fy)-so*.5,vec2(.047,.028),.01),pf)*l2);
    // (v25) fader caps are knurled metal in the accent colour with a lit index line
    col=bxL(col,dc,bxMetal((sq.y-fy)*28.+.25,c2)*(1.-.4*bxA(abs(fract((sq.y-fy)*80.+.5)-.5)/80.-.0025,pf)*bxFade(pf,1./80.)),lw*.6,pf,ik);
    col=mix(col,c2*1.6+.12,bxA(abs(sq.y-fy)-.0045,pf)*step(dc,-.008)*l2);
    col=bxL(col,length(vec2(fx0,q.y-.295))-.02,mix(c1*.25,mix(vec3(.3,1.9,.6),vec3(2.,.45,.2),step(2.5,fi))+.1,smoothstep(.1,.5,max(max(bxOn(fbn),fl-.7),max(.9*uP1.z,BMHAT*step(2.5,fi))))),lw*.4,pf,ik*l2);
    // (v25) two rows of EQ knobs under each fader (rubber, a lit pointer that turns with the channel's band and the next one), in place of the grin
    {float kr0=mix(-.16,-.27,step(q.y,-.215)),kb2=fbn+step(q.y,-.215);vec2 kq=vec2(fx0,q.y-kr0);float kd=length(kq),ka=-2.3+4.6*clamp(bxBand(kb2),0.,1.);
     col=bxL(col,kd-.04,vec3(.04,.035,.06)+c3*.08+vec3(.1)*clamp(.5+kq.y*12.-kq.x*6.,0.,1.),lw*.5,pf,ik);
     col=mix(col,c2*1.5+.1,bxA(bxSeg(kq,vec2(0.),vec2(sin(ka),cos(ka))*.034)-.0065,pf)*l2);
     col=mix(col,BXK,bxA(abs(fract(atan(kq.y,kq.x)/TAU*18.)-.5)*TAU/18.*kd-.002,pf)*step(.03,kd)*step(kd,.04)*bxFade(pf,.015)*.7);}
  }else if(ty<7.5){
    // (v20b) PAD SEQUENCER: sixteen pads; a step light runs through them in eighths of the beat, the programmed pads fire with their band
    vec2 g=clamp(floor((q+.34)/.17),0.,3.),pq=q+.34-(g+.5)*.17;float n=g.x+4.*(3.-g.y),pb=mod(g.y*2.+floor(sd),8.);
    float prog=step(.5,bxH(g+floor(sd*3.),23.).x),run=step(abs(n-mod(floor(tb*2.+sd*16.),16.)),.5),hit=max(prog*clamp(bxOn(pb)+smoothstep(.55,.9,bxBand(pb)),0.,1.),max(step(g.y,.5)*smoothstep(.25,.7,uP1.z),step(2.5,g.y)*step(.5,fract(n*.37+sd))*BMHAT)),dp=bxBox(pq,vec2(.067),.018);
    vec3 pc=mix(mix(mix(BXK+c3*.16,c3*.42,prog),mix(c3,c2,g.y/3.)*1.5+.1,hit),W,run);
    col=mix(col,sh,bxA(bxBox(pq-so*.4,vec2(.067),.018),pf)*l2);
    col=bxL(col,dp,pc,lw*.5,pf,ik);
    col=mix(col,pc*1.4+.06,bxA(abs(dp+.02)-.004,pf)*l2);
    col=mix(col,mix(BXK,vec3(2.,.4,.25),run),bxA(length(pq-vec2(.04,.04))-.009,pf)*bxFade(pf,.03));
  }else{
    // (v20b) SYNTH: eight keys pressed by the spectrum (a pressed key sinks and takes the accent colour), black keys between, a face on the panel
    float ki=clamp(floor((q.x+.4)/.1),0.,7.),kx=q.x+.4-(ki+.5)*.1,kp=smoothstep(.3,.6,spec(.04+ki*.11));
    vec2 kq=vec2(kx,q.y+.125+.014*kp);
    col=bxL(col,bxBox(kq,vec2(.044,.105),.012),mix(W,c2*1.35+.1,kp)*(1.-.35*uP1.z*step(ki,2.5))*(1.+.25*BMHAT*step(4.5,ki)),lw*.5,pf,ik);
    float bi=clamp(floor((q.x+.35)/.1),0.,6.),hasB=1.-step(abs(bi-2.),.5)-step(abs(bi-6.),.5);
    col=mix(col,BXK,bxA(bxBox(vec2(q.x+.35-(bi+.5)*.1,q.y+.07),vec2(.027,.062),.008),pf)*hasB*l2);
    {vec2 dq=vec2(abs(q.x)-.3,q.y-.14);float kr=length(dq),ka=(-2.2+4.4*clamp(e,0.,1.))*sign(q.x+1e-4);
     col=bxL(col,kr-.05,mix(c3*.22+.012,bxMetal((dq.y-.3*dq.x)/.034,c3)*.85,bxA(kr-.034,pf)),lw*.5,pf,ik*l2);col=mix(col,BXK,bxA(bxSeg(dq,vec2(0.),vec2(sin(ka),cos(ka))*.04)-.009,pf)*l2);
     if(kr<.05&&kr>.034){float rg=abs(fract(atan(dq.y,dq.x)/TAU*24.)-.5)*TAU/24.*kr;col=mix(col,BXK,bxA(rg-.0016,pf)*bxFade(pf,kr*TAU/24.)*.7);}}
    fq=(q-vec2(0.,.135))/.085;fs=.085;
  }
  return ty>4.5&&ty<5.5?bxFace(col,fq,pf/fs,mo,bl,md,lod,sd,ey):col;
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
  float vsI=floor(vs*97.),sm=max(clamp(uSmooth,0.,1.)*.6,.85*mod(uP5.y,2.));
  float bb=.5*(uP2.x+uP2.y);
  float zm=uZoom*(1.+.08*bld+.04*bb+.022*kick);
  vec2 p=(p0-vec2(0.,.022*bb-.012*uP1.z))/zm;float px=px0/zm;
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
  float gP=(.06+.24*fract(vs*3.1))*step(fam,1.5),sP=(.3+.32*fract(vs*5.7))*(1.-.3*step(2.5,fam)),sP2=(.22+.25*fract(vs*8.3))*step(fam,2.5);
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
  if(hs.x<gP){qc=u*.5-sb-.5;s=2.*ss;h=hs;lvl=0.;}
  else if(h.x<sP&&ss/px>28.){vec2 g=step(0.,qc);qc=qc*2.-(g-.5);s*=.5;id=id*2.+g;h=bxH(id,5.+vsI);lvl=2.;
    if(h.x<sP2&&ss/px>56.){g=step(0.,qc);qc=qc*2.-(g-.5);s*=.5;h=bxH(id*2.+g,7.+vsI);lvl=3.;}}
  vec2 uc=u-qc*(s/ss);
  if(fam<1.5){uc.y-=sc;cw=(fam>.5?uc.yx:uc)*G;if(fam>.5)qc=qc.yx;
    band=clamp(floor(mix((cw.x*zm/asp+.5),(cw.y*zm+.5),fam)*8.),0.,7.);}
  else if(fam<2.5){qc.x=-qc.x;float tc=(uc.x-off)/N*TAU;cw=(R0+uc.y*G)*vec2(cos(tc),sin(tc));band=mod(floor(uc.y),8.);}
  else{cw=p/r*exp((uc.y+tb*.25+ext)*TAU/N);band=mod(floor(uc.x),8.);}
  float rowI=floor(uc.y);
  // hero (decided before colouring): the giant woofer face in the rings, or the giant boombox event
  float gg=step(abs(ev-3.),.5)*smoothstep(0.,.1,evp)*(1.-smoothstep(.9,1.,evp))*step(fam,1.5);
  float S=max(1.25*gg,.01);vec2 qh=(p-vec2(0.,-.03+.02*sin(PI*tb)))/S;
  vec2 hq=qh-vec2(0.,.255);
  float giant=step(.01,gg)*step(min(bxBox(qh-vec2(0.,-.06),vec2(.45,.26),.06),max(abs(bxBox(hq,vec2(.27,.085),.075))-.026,-hq.y)),.07),hz=max(hero,giant);
  if(hero>.5){h=bxH(vec2(vsI,1.),9.);band=0.;cw=vec2(0.);}
  float pf=px/s;
  // ---- tile colours: palette index from the giant mosaic (or the hash), stepped by the snare colour wave
  float dsc=length(cw*zm),shift=csN+step(dsc,ramp*1.1)*step(.001,ramp);
  float dk=0.,fx=0.,ikm=0.,mi=bxMacro(cw/wsc,floor(fract(vs*4.7)*4.),tb,1.-smoothstep(.2,.55,zm),dk,fx,ikm);
  dk*=1.-smoothstep(.3,.7,zm);
  float ci=fam>2.5?mod(rowI,6.):mi;
  float mz=(1.-smoothstep(.2,.55,zm))*step(fam,2.5);
  mz*=1.-hero;dk*=1.-hero;
  ci=mix(mix(ci,floor(h.z*6.),step(.82+.2*mz,h.w)*(1.-dk)*(1.-fx*mz))+shift*(1.-fx*mz),shift+2.,hero);
  float c2o=floor(h.w*3.);c2o=1.+c2o+step(1.5,c2o);
  vec3 c1=bxC(ci),c2=bxC(ci+c2o),c3=bxC(ci+5.-floor(h.y*2.)*step(c2o,3.5));
  // (v25) the chips behind the gear are a deep tone of their colour (the gear carries the bright colour; ink and deep tone between), full
  // colour only where they form the giant mosaic picture far out
  vec3 bgA=mix(bxC(ci+3.)*.15,c1*.5,mz)*mix(1.,.35,dk),bgB=mix(bxC(ci+2.+floor(h.y*3.))*.1,c1*.4,mz)*mix(1.,.35,dk);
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
  vec3 lc=bxC(band+shift+1.)*1.8;
  bgA*=1.+mix(.35,.7,mz)*cap+mix(.5,.6,mz)*kw;bgB*=1.+mix(.3,.6,mz)*cap+mix(.4,.5,mz)*kw;
  float ik=1.-smoothstep(.07,.26,pf)*(.2+.2*mz),lod=1.-smoothstep(.03,.06,pf);
  // (v14) RELIEF: every tile is an extruded block standing in the wall. The level meter lifts it, the kick's
  // shockwave rolls through as a swell, a slow wave travels over the wall with the low mids, the snare bounces it,
  // and a drop blows the whole wall out into a cloud of floating blocks.
  float wv=sin(dot(cw,vec2(1.6,1.0))-tb*1.9+vs*6.2832)*(1.+bxBand(2.));
  float burst=min(dfl*1.6,1.)*wp*(.2+.8*h.w);
  float lift=clamp(.9*lit+.85*kw+.17*(wv*.5+.5)+.3*BMSN+2.3*burst+.55*bp,0.,2.4);
  float gap=min(max(.042*(1.-.3*min(lift,1.5)),1.15*pf),.1),kq=.5/max(.5-gap,1e-3);
  vec2 qv=qc*kq;float pv=pf*kq;
  // (v25) the meter, the kick's shockwave and the snare light the chip from behind: its perforations glow in the band's light colour, so the
  // level meter reads as backlit grilles while the metal stays a deep tone
  vec3 col=bxTile(qv,pv,floor(h.y*5.),bgA,bgB,lc*(.4*lit+1.1*cap+.6*kw+1.6*snH)*(1.-mz)*.5);
  // (v14) the block is a rounded chip: its face is a rounded square, the seam and the corners are the dark wall behind
  float dgv=-bxBox(qv,vec2(.5),.05);
  // the seam: the dark wall behind, lit from the top left and in shadow at the bottom right of each block
  float sl2=clamp(.5+.75*(qc.y-qc.x),0.,1.);
  col=mix(col,mix(BXK*.55,BXK*1.5+c1*.035,sl2),1.-smoothstep(-pf*.8,pf*.5,dgv));
  // the lip: a wide lit bevel on the top and left edges, a narrow dark one on the bottom and right; both grow as the
  // block stands out of the wall, which is what makes the level meter read as depth rather than as brightness
  float bev=min(.034+.062*min(lift,1.5),.075),bw=bev*.72,sl=clamp(.5+.9*(qv.y-qv.x),0.,1.);
  // (v25) the lip is a lacquered metal frame: a deep frame body, a crisp lit edge on the top / left outer rim, a dark shadow side, an ink
  // line where it meets the face. The meter, the kick and the snare light the edge (not the whole lip), so it reads as a lit bevel
  vec3 lipL=bgA*1.16+bgB*.16+lc*.08*kw+cap*.42,lipD=bgA*.1+BXK*.5;
  float inB=1.-smoothstep(bw,bw+pv*1.2,dgv),edg=(1.-smoothstep(pv*.5,pv*.5+max(bw*.3,pv*.9),dgv))*smoothstep(.42,.75,sl);
  col=mix(col,mix(lipD,bgA*.72+bgB*.1,sl)*(1.+.1*lift+.35*kw),inB);
  // (26 Nov) the hats catch the lit edges: on each hat half the chips (a new half every sixteenth) flick their top / left edge white-hot
  float htw=BMHAT*step(.5,fract(h.x*5.31+h.y*2.17+floor(tb*4.)*.618));
  col=mix(col,(lipL*1.15+lc*.12*snH+.04)*(1.+.25*lift+.5*kw+1.6*snH),edg*inB);
  col=mix(col,lipL*1.6+vec3(.75,.72,.68),bxA(abs(dgv-pv*.5-max(.004,pv*.6))-max(.004,pv*.6),pv)*smoothstep(.42,.75,sl)*htw);
  col=mix(col,BXK,bxA(abs(dgv-bw)-pv*.45,pv)*.55*step(pv,.03));
  // (the meter's leading edge gets a white-hot lip: see lipL below)
  float pvT=pv,pfT=pf,lodT=lod,sT=s,colK=1.;   // the tile's own values (the hero branch below overwrites pv, pf, lod and s)
  // ---- the object in this cell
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
  // (v20b) THE CHASE. On every beat a hop runs through the formation like a running light: round each ring (four hops a turn, alternate rings the other
  // way), up the wall's columns, along the parade's rows, out along the tunnel. The row's own band sets how high they jump, so a ring bounces like a level
  // meter. A hop is a punch (up in a thirtieth of a beat, back down within the beat), not a sway.
  float chU=fam<1.5?(mix(cw.y,cw.x,fam)*zm+.5)*2.5:(fam<2.5?(uc.x-off)/N*4.*(mod(rowI,2.)*2.-1.):uc.y*.25),chF=fract(tb-chU);
  float chase=min(chF*30.,1.)*exp(-5.5*chF)*(.3+.7*clamp(lvB,0.,1.))*(1.-.6*brk)*(1.-hz);
  // (v20b) THE SNARE TRAVELS. Each snare sends a crisp flash through the tiles, one tile after the next: from the middle column outward on the wall, from
  // the middle row on the parade, from the top round both sides in the rings and the tunnel. A tile it reaches stands out of the wall and its lip lights.
  col*=1.+snF*(2.2-1.2*mz)+cwF*(1.1-.6*mz);   // (v25) the travelling snare lights each deep chip up to its full colour as it passes (the gear on it keeps the .7 below)
  q.y+=-.06*wave-march*.07*pow(sin(PI*(tb+h.x)),2.);q=q/(1.+.08*wave+.06*e*step(ty,4.5));
  // every character squashes on the kick (wider, shorter) and springs back
  q*=vec2(1.-.08*uP1.z,1.+.11*uP1.z);
  // (v27) THE TRICK (drop, strong arrival, new section): a wave out from the centre, each machine spins round once, flips like a card or
  // jumps with a twist, and lands back on its rest pose
  if(tkP>0.&&hz<.5){float tt=clamp(tkP*1.7-.7*clamp(dsc*.8,0.,1.),0.,1.),te=tt*tt*(3.-2.*tt),dir=sign(h.z-.5+1e-3);
    q.y-=.16*sin(PI*te)*step(.5,tkK);
    if(tkK<.5)q=rot(TAU*te*dir)*q;
    else if(tkK<1.5){float cf=cos(TAU*te);q.x/=sign(cf+1e-4)*max(abs(cf),.04);}
    else q=rot(.5*sin(TAU*te)*dir)*q;}
  // (v13) every character hops on the snare (a smoothed envelope) and swells as the kick's ring passes
  q.y-=.11*BMSN*(1.-.5*step(4.5,ty))+.12*chase;q/=1.+.16*kw+.07*chase+.1*snF+.06*bp;   // (26 Nov) the bass punch throws every machine out of the wall
  if(hz>.5){sd=1.7;q=mix(p/.624,qh,giant);s=mix(.624,S,giant);pf=px/s;pv=pf;ty=giant>.5?3.:9.+mod(floor(vs*37.),42.);rnd=0.;e=clamp(bxBand(band)+kick*.5,0.,1.3);
    on=bxOn(band)+hero*bxOn(1.);lod=1.;ik=1.;mo=max(BMSING,mix(smoothstep(.3,.9,bxBand(3.))*.8,.3,giant));md=chorus*hero;colK=mix(.5,1.,giant);}
  {
#if HD>=1
    // each collage level is two offset lattices, so the little characters overlap as a printed collage; tone on tone, so the tile's main icon stays clear.
    // (v25) the collage prints silhouettes of the gear (bxMini), so the full character function is compiled once, outside this loop
    int nL=dgv>bw?2*int(min(float(HD),1.+1.3*log2(max(uDetail,1.)))):0;float mSd=h.z+h.y*3.,mE=bxBand(band);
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
    vec2 tq=qv-vec2(.41,.41)*sign(h.zw-.5);float tw=min(max(bxOn(6.+step(.5,h.z)),1.15*BMHAT),1.)*step(.3,h.y)+.12*step(.9,h.y),tl2=length(tq);
    col=mix(col,BXK,bxA(tl2-.043,pvT)*step(.3,h.y)*lodT);
    col=mix(col,mix(lc*.12+BXK,lc*1.15+.1,tw),bxA(tl2-.03,pvT)*step(.3,h.y)*lodT);
    col=mix(col,vec3(1.6),bxA(length(tq-vec2(-.01,.012))-.009,pvT)*step(.3,h.y)*lodT*(.3+.7*tw));
    // (v19) where this tile meets a tile of another colour field (mosaic ring, heart, ray, tunnel row) the edge gets a heavier
    // ink line, so the rings read as separate shapes. Decided per edge from the neighbour's centre.
    {float mzE=max(mz,.8*step(2.5,fam));
     if(mzE>.01){vec2 aq=abs(qc);float axs=step(aq.y,aq.x),dNb=.5-max(aq.x,aq.y),rB;
      if(fam>2.5)rB=1.-axs;
      else{vec2 nd=axs>.5?vec2(sign(qc.x),0.):vec2(0.,sign(qc.y)),nc;
       if(fam<1.5)nc=cw+nd*sT;
       else{float cr=max(length(cw),1e-3);vec2 er=cw/cr;nc=cw+(er*nd.y-vec2(-er.y,er.x)*nd.x)*sT;}
       float a0,a1,a2,na=bxMacro(nc/wsc,floor(fract(vs*4.7)*4.),tb,1.-smoothstep(.2,.55,zm),a0,a1,a2);
       rB=step(.5,abs(mod(floor(mi+.5)-floor(na+.5)+3.,6.)-3.));}
      col=mix(col,BXK*.5,rB*mzE*bxA(dNb-max(.03,1.4*pfT),pfT));}}
    col*=colK;
    if(hero>.5&&giant<.5)col=bxMonitor(p/R0,px/R0,vsI,c1,c2,c3);
    else col=bxObj(col,q,ty,pv,e,on,c1,c2,c3,lod,ik,mo,bl,md,sd,tb,rnd);
  }
  // (v20b) RING METERS. In the rings every seam between two rings is a circular level meter for the ring inside it: a chain of lamps that fills from
  // twelve o'clock down both sides as that ring's band rises (green, amber, red at the bottom), with a white-hot peak lamp at the tip. One band per
  // ring, so the whole formation reads as a spectrum. Crisp lamps on ink, no glow; drawn where a lamp is at least a few pixels across.
  if(fam>1.5&&fam<2.5){
    float rbv=(r-R0)/G,kb=floor(rbv+.5),drb=(rbv-kb)*G,vm=(1.-smoothstep(.0034,.0052,px*BMSS))*step(.5,kb);
    if(vm>0.&&abs(drb)<.03){
      float rB=R0+kb*G,nb=2.*floor(PI*rB/.046+.5),ab=atan(p.x,p.y)/TAU*nb,bi=floor(ab+.5),bp=abs(bi)/(nb*.5),lvM=clamp(bxBand(mod(kb-1.,8.)),0.,1.)*1.04;
      vec2 mq=vec2((ab-bi)*TAU*rB/nb,drb);float dm=bxBox(mq,vec2(.012,.005),.002),onM=step(bp,lvM),tipM=onM*step(lvM-2.2/nb,bp);
      vec3 mc=mix(mix(vec3(.25,1.8,.55),vec3(2.,1.35,.15),smoothstep(.45,.62,bp)),vec3(2.1,.3,.2),smoothstep(.72,.86,bp));
      col=mix(col,BXK,bxA(dm-max(.0045,1.2*px),px)*vm);
      col=mix(col,mix(mix(mc*.13+BXK,mc,onM),vec3(2.2,2.1,1.9),tipM),bxA(dm,px)*vm);
      col=mix(col,vec3(2.2),bxA(length(mq-vec2(-.003,.0035))-.0028,px)*vm*onM*.8);
    }
  }
#if HD>=2
  // (v20b) Cinema and up: every chip is screwed to the wall: a slotted screw in each corner of its face
  if(hz<.5&&dgv>bw){vec2 cs=abs(qv)-vec2(.435);float fsc=bxFade(pv*BMSS,.07),cr2=length(cs);
    col=mix(col,BXK,bxA(cr2-.024,pv)*fsc);col=mix(col,mix(bgA,vec3(1.6,1.55,1.4),.6),bxA(cr2-.017,pv)*fsc);
    vec2 cr3=rot(h.x*6.+h.y*3.*sign(qv.x))*cs;col=mix(col,BXK,bxA(abs(cr3.y)-.0035,pv)*step(abs(cr3.x),.013)*bxFade(pv,.02));
    col=mix(col,vec3(2.),bxA(length(cs-vec2(-.006,.007))-.004,pv)*bxFade(pv,.02)*.7);}
#endif
#if HD>=1
  // (v20b) Native and up: BADGES. Between every two characters of a ring (a column, a row, a spoke) a small part of the rig is riveted over the seam:
  // a jewel lamp that fires with its band, a knob that turns with it, a mini record on the groove clock, a cross-head bolt. They belong to the seam, not
  // to either tile, so their colour and band come from the seam's own hash. Drawn only where one is at least a dozen pixels across.
  if(hz<.5){
    vec2 bu=fam<1.5?vec2(fract(u.x)-.5,fract(u.y+.5)-.5):vec2(fract(u.x+.5)-.5,fract(u.y)-.5),bid=floor(fam<1.5?vec2(u.x,u.y+.5):vec2(u.x+.5,u.y));
    float pb=px/ss,vb=(1.-smoothstep(.014,.024,pb*BMSS))*(1.-step(lvl,.5)*step(.5,mod(bid.y,2.)));
    vec4 hb4=bxH(fam>1.5?vec2(mod(bid.x,N),bid.y):bid,13.+vsI);
    vb*=step(hb4.x,.39);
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
  col*=mix(mix(.78,1.,hz),1.07,lit)*(1.+.13*lift)*(1.+.05*kick)*(1.+.16*chase+.7*snF);   // (v19) the beat's light is multiplied into each tile instead of glowing over its neighbours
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
