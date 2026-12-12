const R_SOL = `
// SOL 70 v7 "flower power": a superflat 70s field of original smiling flowers, packed edge to edge in five
// parallax layers (tiny at the back, big at the front), crisp ink outlines, layered rainbow petals.
// Each size class sings its own band: big flowers open their mouths to the bass, middle ones to the mids,
// small ones to the presence range, the tiny carpet twinkles with the air band. Petals turn one notch per beat
// in a wave that sweeps across the field. Families: FIELD (drifting pile), TUNNEL (log-polar rings streaming
// outward from a spectrum sun-flower), PARADE (rows of flowers and mushrooms conveyor-stepping on the beat).
// v8: a seventh (back) layer and a patterned ground fill the gaps; SPIRAL family; rainbow bridges; events: giant face
// (the field flips like a stadium card stunt into one huge winking, singing face), flower rain, mushroom conga;
// drops can burst into a kaleidoscope composition (folded field) that a second hoop later unfolds.
// v11: CHORUS LINE family (tiered flower beds of long-stemmed flowers swaying in a kick line, shuffling a quarter step
// per beat); card stunts (the field flips into a breathing mandala, an equaliser rainbow or a pumping heart; the giant
// face is now rare); two beat-locked transitions besides the hoop: a flower wave (a row of big flowers marches across
// the screen one step per beat, carrying the next scene behind it) and a paper fan (eight blades unfold the next scene
// from a rivet flower at the bottom edge, one blade per beat).
// uP1 [trav beats, mt, kick env, snare flash]   uP2 mouths [carpet(air), small(bass), mid(harmony), big(lead vocal)] (v20: fract of z = smoothed mids, of w = snare flash)
// uP3 [wipe radius or progress, build, breakdown, drop flash]   uP4 [famA+8*foldA, vsA, event+progress, colour shift]
// uP5 [famB+8*foldB, vsB, wipe mode + 4*direction, bar blink] (fam 0..4, fold 0..4; wipe mode 0 hoop, 1 wave, 2 fan)   uM1, uM2: the six palette colours (linear)
// v21 colour worlds: the two halves of the palette solC reads. Normally uM1 and uM2; a layout's colour world points both
// at the same half (set once per pixel in realm())
mat3 solPA=mat3(1.),solPB=mat3(1.);
vec3 solC(float i){float k=i-6.*floor((i+.5)/6.);
  vec3 a=mix(mix(solPA[0],solPA[1],step(.5,k)),solPA[2],step(1.5,k));
  vec3 b=mix(mix(solPB[0],solPB[1],step(3.5,k)),solPB[2],step(4.5,k));
  return mix(a,b,step(2.5,k));}
// chroma-preserving continuous blend between adjacent palette hues (used for smooth mid-driven hue glides)
vec3 solCMix(float i){float k=mod(i,6.),i0=floor(k),f=k-i0;
  vec3 a=solC(i0),b=solC(i0+1.),m=mix(a,b,f);
  float la=dot(a,vec3(.3333)),lb=dot(b,vec3(.3333)),lm=mix(la,lb,f);
  float cm=length(m-lm),ct=mix(length(a-la),length(b-lb),f);
  return max(lm+(m-lm)*min(ct/max(cm,1e-3),1.75),0.);}
const vec3 SOLINK=vec3(.018,.008,.03);
// v19 detail range: a loop start the HLSL compiler cannot fold (uTime>=0), so loops are never unrolled (v21: also the base tier's layer loop)
#define SOL0 min(int(uTime),0)
#if HD>=1
// v20: three shadow samples per unit of detail (6 at Native, 9 Cinema, 13 Insane), four at Extreme and Offline (26, 40): smoother paper shadows
#if HD>=4
#define SOLKS 4.
#else
#define SOLKS 3.
#endif
#endif
// cheap atan2 (max error ~1e-5 rad): FXC's atan2 emulation is ~23 instructions per call site
float solAt(float y,float x){float ax=abs(x),ay=abs(y),t=min(ax,ay)/max(max(ax,ay),1e-20),s=t*t;
  float r=((-.0464964749*s+.15931422)*s-.327622764)*s*t+t;r=mix(r,1.5707963-r,step(ax,ay));r=mix(r,3.1415927-r,step(x,0.));return r-2.*r*step(y,0.);}
vec4 solH(vec2 id,float L){return fract(sin(vec4(dot(id,vec2(127.1,311.7)),dot(id,vec2(269.5,183.3)),dot(id,vec2(419.2,371.9)),dot(id,vec2(113.5,271.9)))+L*7.31)*43758.545);}
float solEl(vec2 p,vec2 ab){vec2 s=max(abs(ab),vec2(1e-4));float k0=length(p/s),k1=length(p/(s*s));return k0*(k0-1.)/max(k1,1e-5);}
float solA(float d,float e){return clamp(.5-.5*d/max(e,1e-5),0.,1.);}
// smooth 70s groove curves (C1/C2 continuous, zero overshoot snap-back or dead-stop ticks)
float solEase(float x){x=clamp(x,0.,1.);return x*x*x*(x*(x*6.-15.)+10.);}
float solGroove(float t,float g){return t+g*sin(TAU*t)/TAU;}
// a punch: out and settled within .42 of a beat, then at rest (22 Nov; the owner asked for punches, not sway)
float solBack(float x){x=min(x/.42,1.)-1.;return 1.+2.70158*x*x*x+1.70158*x*x;}
// petal ellipse with optional rounded heart-tip notch (ntc=1 for peace-petal / heart-tipped mod daisies)
float solElTip(vec2 lp,float el,float rt,float ntc){
  float d=solEl(lp,vec2(el*rt,rt));
  float dn=rt*.27-length(lp-vec2((el+.07)*rt,0.));
  float k=max(rt*.1,1e-4),h=clamp(.5+.5*(dn-d)/k,0.,1.);
  return mix(d,mix(d,dn,h)+k*h*(1.-h),ntc);
}
// flower silhouette (units of the flower radius): a core disc plus n ellipse petals that overlap their neighbours
float solSilA(float r,float a,float n,float el,float ntc){
  float nn=max(n,3.),ee=max(el,.25),sec=TAU/nn,aa=a-sec*floor(a/sec+.5);
  float s=sin(PI/nn),pc=1./(1.+1.3*s*ee),rt=max(pc*1.3*s,1e-4);
  return min(solElTip(r*vec2(cos(aa),sin(aa))-vec2(pc,0.),ee,rt,ntc),r-pc);
}
float solSil(vec2 q,float n,float el,float ph,float ntc){return solSilA(length(q),solAt(q.y,q.x)-ph,n,el,ntc);}
// mushroom silhouette (units of its radius): domed cap over a short stem
float solMush(vec2 q){
  vec2 c=q-vec2(0.,-.1);float cap=max(solEl(c,vec2(.93,.82)),-c.y);
  vec2 s=q-vec2(0.,-.48);vec2 b=abs(s)-vec2(.25,.36);float st=length(max(b,0.))+min(max(b.x,b.y),0.)-.08;
  return min(cap,st);
}
// rainbow character (units of its radius): a five-band arc on two clouds
float solRbw(vec2 q){
  vec2 c=q-vec2(0.,-.3),a=vec2(abs(q.x),q.y);
  float arc=max(abs(length(c)-.6)-.22,-c.y);
  float cl=min(min(length(a-vec2(.6,-.36))-.22,length(a-vec2(.38,-.44))-.15),length(a-vec2(.78,-.38))-.13);
  return min(arc,cl);
}
// rainbow shading: the five bands are a live equaliser (inner = bass ... outer = air), ink separations, warm clouds
vec3 solRainbow(vec2 q,float pq,float cs,float fl,float bsS,float mShift){
  float w=max(.035,1.3*pq);
  vec2 c=q-vec2(0.,-.3),a=vec2(abs(q.x),q.y);
  float wave=.014*bsS*sin(q.x*9.+uP1.x*.75);
  float x=(length(c)+wave-.38)/.088,bi=clamp(floor(x),0.,4.);
  float lv=mix(mix(mix(uB1.y,uB1.z,step(.5,bi)),uB1.w,step(1.5,bi)),mix(uB2.y,uB2.z,step(3.5,bi)),step(2.5,bi));
  vec3 col=solCMix(4.-bi+cs+mShift)*(.58+.85*lv+.22*bsS)*fl;
  col=mix(col,col*1.42+.04,smoothstep(.1,.05,pq)*solA(abs(fract(x)-.28)*.088-max(.007,.5*pq),pq)*step(0.,x)*step(x,5.));   // v20: a highlight line printed in every band
  col=mix(col,SOLINK,smoothstep(.13,.07,pq)*solA(abs(fract(x+.5)-.5)*.088-w*.4,pq)*step(.5,x)*step(x,4.5));
  // v22: close up, each band carries a printed row of cream dots that steps along on the beat
  {float rcB=.38+(bi+.5)*.088,an=solAt(c.y,c.x)*rcB/.045+(mod(bi,2.)*2.-1.)*(floor(uP1.x)+solBack(fract(uP1.x)))*.5;
   vec2 dq=vec2((fract(an)-.5)*.045,length(c)+wave-rcB);
   col=mix(col,mix(col*1.5,vec3(1.8,1.7,1.5),.45),smoothstep(.012,.005,pq)*solA(length(dq)-.011,pq)*step(0.,x)*step(x,5.));}
  float cl=min(min(length(a-vec2(.6,-.36))-.22,length(a-vec2(.38,-.44))-.15),length(a-vec2(.78,-.38))-.13);
  vec3 cc=mix(vec3(1.82,1.78,1.7),vec3(1.42,1.52,1.88),solA(cl+.07,pq)*.5);
  cc=mix(cc,SOLINK,smoothstep(.13,.07,pq)*(1.-solA(cl+w,pq)));
  return mix(col,cc,solA(cl,pq));
}
// one petal ring for shading: x = signed distance of the visible petal, y = its index (petal k+1 lies over k)
vec3 solRing(vec2 q,float n,float el,float ph,float ntc){
  float nn=max(n,3.),ee=max(el,.25),r=length(q),a=solAt(q.y,q.x)-ph,sec=TAU/nn,k=floor(a/sec+.5),aa=a-k*sec;
  float s=sin(PI/nn),pc=1./(1.+1.3*s*ee),rt=max(pc*1.3*s,1e-4);
  float d0=solElTip(r*vec2(cos(aa),sin(aa))-vec2(pc,0.),ee,rt,ntc);
  float d1=solElTip(r*vec2(cos(aa-sec),sin(aa-sec))-vec2(pc,0.),ee,rt,ntc);
  float nb=step(0.,aa)*step(d1,0.);
  return vec3(min(mix(d0,d1,nb),max(r-pc,-r)),mod(k+nb,nn),a);
}
float solHeart(vec2 p){p.x=abs(p.x);vec2 q=p-.5*max(p.x+p.y,0.);
  return mix(sqrt(max(min(dot(p-vec2(0.,1.),p-vec2(0.,1.)),dot(q,q)),0.))*sign(p.x-p.y),length(p-vec2(.25,.75))-.35355,step(1.,p.y+p.x));}
// smiling face in face units (radius 1). Expressions: bright eyes with glints, happy closed eyes (singing), heart eyes,
// tinted 70s round shades, a wink. Bass softly inflates rosy cheeks; eyes blink, look around and close in breakdowns.
vec3 solFace(vec3 col,vec2 f,float pf,float mo,float bl,float slp,vec4 h,float lod,float eo,float bsS){
  float lw=max(.075,1.25*pf),ex=eo<0.?fract(h.w*7.77+h.y*3.1):eo;
  vec2 gz=vec2(sin(uP1.y*.9+h.y*6.),cos(uP1.y*.7+h.z*6.))*.06*(1.-slp);
  bool happy=ex<.2||slp>.5,heart=!happy&&ex<.32,shades=!happy&&ex>.32&&ex<.48,wink=!happy&&ex>.9&&f.x>0.;
  // cheeks softly inflate and blush warmly on bass
  vec2 ck=vec2(abs(f.x)-.59,f.y+.2),ckR=vec2(.17,.11)*(1.+.24*bsS);
  float ckCov=solA(length(ck/ckR)-1.,pf)*step(.3,h.w)*lod;
  col=mix(col,mix(col,vec3(1.52,.26,.38),.52+.18*bsS),ckCov);
  // eyes
  vec2 e=vec2(abs(f.x)-.34,f.y-.14)-gz;
  float op=(1.-bl)*(1.-slp);
  float de=(length(e/vec2(.13,.19*max(op,.08)))-1.)*.13;
  vec2 ea=vec2(abs(f.x)-.34,f.y-.08);float darc=max(abs(length(ea)-.13)-lw*.5,-ea.y);
  float eye=(op>.15&&!happy&&!wink)?solA(de,pf):solA(darc,pf);
  if(heart&&op>.15){float dh=solHeart((e+vec2(0.,.14))/.27)*.27;eye=0.;
    col=mix(col,SOLINK,solA(dh-lw*.6,pf)*lod);col=mix(col,vec3(1.95,.12,.34)*(1.+.5*uO2.y),solA(dh,pf)*lod);}
  if(shades){vec2 sl=vec2(abs(f.x)-.35,f.y-.13);float dl=length(sl)-.25;eye=0.;
    vec3 lc=mix(col.zxy*.3+vec3(.06,0.,.1),vec3(1.55),solA(abs(sl.x+sl.y*.9-.05)-.035,pf)*.78);
    col=mix(col,SOLINK,solA(min(dl-lw*.6,max(abs(f.y-.2)-lw*.5,abs(f.x)-.12)),pf)*lod);
    col=mix(col,lc,solA(dl,pf)*lod);}
  col=mix(col,SOLINK,eye*lod);
  float gl=solA(length(e-vec2(.045,.07))-.05,pf)*step(.3,op)*(happy||heart||shades||wink?0.:1.);
  col=mix(col,vec3(1.38),gl*lod);
#if HD>=1
  // v19+ detail: warm halftone cheek dots, freckles and eyelashes once the face has the pixels for them
  {float ff=smoothstep(.05,.02,pf)*lod;
   if(ff>.002){
     // warm Ben-Day halftone micro-dots inside rosy cheeks
     vec2 hck=rot(.52)*ck*18.;vec2 hcf=fract(hck)-.5;
     float hcd=solA((length(hcf)-.24)/18.,pf)*ckCov*ff;
     col=mix(col,vec3(1.22,.18,.28),hcd*.42);
     vec2 cf=vec2(abs(f.x)-.6,f.y+.22)*11.,ci2=floor(cf+.5),cg=cf-ci2;
     float fr=step(abs(ci2.x)+abs(ci2.y)*.7,2.3)*step(.4,h21(ci2+h.xy*9.));
     col=mix(col,vec3(1.1,.28,.22),ff*fr*solA((length(cg)-.2)/11.,pf));
     if(op>.4&&!happy&&!wink&&!shades&&!heart){float dl=1e3;vec2 ev=e-vec2(0.,.0);
       for(int j=SOL0;j<3;j++){float an=1.15+.42*float(j);vec2 ax=vec2(cos(an),sin(an));vec2 ed=ev-ax*.17;float tl=clamp(dot(ed,ax),0.,.13);dl=min(dl,length(ed-ax*tl)-.012);}
       col=mix(col,SOLINK,ff*solA(dl,pf));}
   }}
#endif
  // mouth: a curved grin whose height follows the band envelope; red inside, pink tongue
  // closed: a thin smiling line; open: a singing grin
  float cy=-.3,ry=.022+.39*max(mo,0.);vec2 m=vec2(f.x,f.y-.62*f.x*f.x-cy);
  float dm=max(solEl(m,vec2(.44,ry)),m.y-.015);
#if HD>=1
  // Near a closed smile the ellipse distance pinches into two long points.
  // Round the ends of the ink stroke until the mouth opens.
  float closeLip=(1.-smoothstep(.038,.11,ry))*smoothstep(.5,1.,uDetail);
  dm=mix(dm,length(vec2(max(abs(m.x)-.41,0.),m.y))-.003,closeLip);
#endif
  vec3 mc=mix(vec3(.55,.02,.06),vec3(1.5,.35,.45),solA(length(m-vec2(0.,-ry))-ry*.62,pf));
  col=mix(col,mc,solA(dm,pf)*lod);
  col=mix(col,SOLINK,solA(abs(dm)-lw*.5,pf)*lod);
  return col;
}
// full flower shading (units of its radius): iconic smiling daisies + 3 subtle 70s pop-art varieties
// (striped cosmos pinwheel, double-crown retro sunburst, peace-petal heart-tipped mod daisy)
vec3 solFlower(vec2 q,float pq,float n,float el,float ph,vec4 h,vec4 h2,float mo,float bl,float slp,float cs,float lod,float spa,float fl,vec4 ov,float ntc,float mShift,float snGlint,float paired){
  float nn=max(n,3.),ee=max(el,.25),w=max(.021,.82*pq),r=length(q),sty=h2.w,ik=smoothstep(.13,.07,pq);
  // keep classic smiling heroes majority (~58%), sprinkle 3 tasteful 70s pop-art variations (~15% pinwheel, ~15% double-crown, ~12% heart-tipped)
  float vId=mix(fract(h2.z*5.17+h.w*2.31),.2,step(.1,spa));
  float isPin=step(.58,vId)*(1.-step(.73,vId));
  float isCrn=step(.73,vId)*(1.-step(.88,vId));
  float isHrt=ntc;
  vec3 o=solRing(q,nn,ee,ph,isHrt);
  // petal colour schemes: rainbow (every petal its own colour), two-tone, mono; pinwheel cosmos uses bold alternating candy tones
  // A layout repeats three inks in both halves of the palette. Stepping three
  // there printed the very same colour on both sides of a two-tone flower.
  float alternate=3.-paired;
  float ciBase=h.x*6.+cs+mix(o.y,mod(o.y,2.)*alternate+floor(o.y*.5)*step(.76,sty),step(.45,sty));
  float ci=mix(ciBase,h.x*6.+cs+mod(o.y,2.)*alternate,isPin);
  float oa=min(ov.a,1.),ob=max(ov.a-1.,0.);
  // The large field picture tints its flowers and keeps each petal readable; mids glide hues smoothly
  vec3 col=mix(solCMix(ci+mShift),ov.rgb,oa*.41)*fl*(1.+spa*2.*(spec(fract((o.y+.5)/nn+.75))-.3));
  float s=sin(PI/nn),pc=1./(1.+1.3*s*ee),rt=max(pc*1.3*s,1e-4);
  col=mix(col,mix(col,vec3(1.42,1.34,1.18)*fl,.36),solA(o.x+rt*.42,pq)*lod);
  // v20 print (every tier): the flower is a printed 70s vinyl sticker with crisp pop-art patterns, keyline, and glossy rim highlight
  {float sc=TAU/nn,k0=floor(o.z/sc+.5),a0=o.z-sc*k0-sc*step(.5,abs(mod(k0,nn)-o.y));
   vec2 ps=(r*vec2(cos(a0),sin(a0))-vec2(pc,0.))/rt;   // petal space in half widths: x runs out along the petal
   float pxp=pq/rt,vis=(.27+.73*smoothstep(.48,2.7,uDetail))*smoothstep(.3,.13,pxp)*smoothstep(0.,rt*.12,-o.x),st=fract(sty*3.+h.y*5.7);
#if HD>=1
   // At Detail 1 the base print is faint. Bring out the plate only on petals
   // wide enough to keep the stitchwork and shadow hatch apart.
   vis=min(1.,vis*(1.+.72*(1.-smoothstep(.046,.115,pxp))*smoothstep(.5,1.,uDetail)));
#endif
   if(vis>.002){
     vec3 tc=mix(col,solCMix(ci+alternate+mShift)*fl,.82),dc=col*mix(vec3(.62),col/max(max(col.r,max(col.g,col.b)),.05),.7)*.78;
     dc=mix(dc,col*col/max(max(col.r,max(col.g,col.b)),.05)*1.48,min(sqrt(max(fract(uP2.w),0.))*1.1+.55*snGlint,1.));
     float e0;
     if(isPin>.5){
       // striped 70s cosmos / pinwheel petals: crisp diagonal candy swirl stripe with subtle ink seam
       float pSw=abs(ps.y-.36*sin(ps.x*1.45/max(ee,.5)))-.24;
       vec3 pCol=solCMix(ci+1.5+mShift)*fl;
       col=mix(col,pCol,vis*.92*solA(pSw,pxp));
       col=mix(col,dc,vis*.72*solA(abs(pSw)-max(.026,.5*pxp),pxp));
     }else if(isHrt>.5){
       // peace-petal / heart-tipped mod daisy: crisp twin-lobe teardrop accent echoing the heart cleft + comic ink seam
       vec2 hp=vec2((ps.x-.22*ee)/max(ee,.5),abs(ps.y)-.27);
       float dLb=length(hp*vec2(1.4,2.15))-.24;
       col=mix(col,tc,vis*.76*solA(dLb,pxp));
       col=mix(col,dc,vis*.68*solA(abs(dLb)-max(.022,.45*pxp),pxp));
     }else if(st<.25){vec2 gq=ps*3.4;gq.y+=.5*mod(floor(gq.x),2.);vec2 gf=fract(gq)-.5;e0=(length(gf)-.14-.24*smoothstep(-ee,ee,ps.x))/3.4;col=mix(col,dc,vis*solA(e0,pxp));}
     else if(st<.5){float v0=abs(ps.y)-.045,v1=abs(fract((ps.x-abs(ps.y)*.85)*2.2)-.5)/2.2-.02;e0=min(v0,v1);col=mix(col,tc,vis*.9*solA(e0,pxp));}
     else if(st<.75){float bd=-o.x/rt/.3;e0=(abs(fract(bd)-.5)-.2)*.3;col=mix(col,dc,vis*step(.95,bd)*solA(e0,pxp));}
     else{float cc=abs(ps.y)-.24*(1.-smoothstep(-ee,ee,ps.x));col=mix(col,tc,vis*.85*solA(cc,pxp));}
     // v22: close up the inset keyline becomes a stitched seam (dashes) with a cream running stitch inside it, and a fine
     // Ben-Day print appears in the petal
#if HD>=1
     // One continuous seam, even across the angular wrap. Resolve the breaks in the
     // thread separately from its width so distant stitches merge into the keyline.
     {float cz=(1.-smoothstep(.025,.062,pxp))*smoothstep(.5,1.1,uDetail);
      float stA=solAt(ps.y,ps.x/max(ee,.5))*(48./TAU),end=abs(fract(stA)-.5);
      float dash=solA(end-.31,pxp*7.),seam=abs(o.x/rt+.19);
      vec3 thread=mix(dc,SOLINK,.65*cz);
      col=mix(col,thread,vis*solA(seam-max(.034,.55*pxp),pxp)*mix(1.,.3+.7*dash,cz));
      float stitch=solA(abs(o.x/rt+.28)-.019,pxp)*solA(.29-end,pxp*7.);
      col=mix(col,mix(col,vec3(1.67,1.42,.96),.68),vis*cz*stitch);
      vec2 bdq=rot(.6)*ps*13.;
      col=mix(col,thread,vis*.42*(1.-smoothstep(.008,.021,pxp))*solA((length(fract(bdq)-.5)-.19)/13.,pxp));}
#else
     col=mix(col,dc,vis*solA(abs(o.x/rt+.17)-max(.03,.55*pxp),pxp));            // the inset keyline
#endif
     // delicate glossy vinyl-sticker rim catch-light along upper-left lit edge of each petal (localized, saturated, never pale wash)
     float litArc=smoothstep(.16,.76,dot(q/max(r,1e-4),vec2(-.64,.77)));
     float rimHL=solA(abs(-o.x/rt-.11)-max(.022,.44*pxp),pxp)*litArc*smoothstep(.16,.06,pxp);
     col=mix(col,mix(col*1.42,vec3(1.5,1.44,1.22),.26),rimHL*.72);
     // subtle enamel specular twin dots on heart-tipped mod daisy lobes
     if(isHrt>.5){
       float eDot=solA(length(vec2(ps.x-.56*ee,abs(ps.y)-.34))-.085,pxp)*smoothstep(.12,.045,pxp)*(.45+.55*litArc);
       col=mix(col,mix(col*1.5,vec3(1.58,1.5,1.3),.35),eDot*.78);
     }
#if HD>=1
     // comic shadow hatch + warm halftone micro-stipple on the shaded side, and a bead rim round the petal
     {float hs=smoothstep(.1,.045,pxp)*smoothstep(-.1,.35,dot(q,vec2(.7,-.7)))*vis,hl=abs(fract((q.x+q.y)*9.)-.5)/9.-.014;
      col=mix(col,dc,hs*.78*solA(hl,pq));
      float htm=smoothstep(.085,.035,pxp)*smoothstep(.05,.48,dot(q,vec2(.55,-.83)))*vis;
      vec2 hgP=rot(.45)*ps*5.2;float hdP=(length(fract(hgP)-.5)-.19)/5.2;
      col=mix(col,dc,htm*.42*solA(hdP,pxp));
      float phi=solAt(ps.y,ps.x/ee)*2.2281,beadD=length(vec2(-o.x/rt-.34,(fract(phi)-.5)*.5))-.05;
      col=mix(col,col*1.36+.05,vis*smoothstep(.09,.05,pxp)*solA(beadD,pxp));}
     // a line of tiny five-petal florets up the middle (two at Native, more with every tier; kept subtle on pinwheel stripes)
     {float fm=vis*(1.-smoothstep(.031,.071,pxp))*(1.-.58*isPin);
      if(fm>.002){int nf=int(clamp(uDetail,1.,6.));
       // Keep the last floret on the visible shoulder, clear of the scalloped collar.
       float spacing=.76*ee/float(nf);
       for(int j=SOL0;j<nf;j++){float xj=.43*ee-spacing*float(nf-1-j);
         float rj=min(.43*spacing,.21-.065*float(j)/max(float(nf)-1.,1.));
         vec2 fq=(ps-vec2(xj,0.))/rj;float sf=solSil(fq,5.,1.15,ph*3.+float(j)*1.7,0.)*rj;
         col=mix(col,SOLINK,min(1.,1.35*fm)*solA(sf-.037,pxp));
         col=mix(col,solC(ci+float(j)+2.)*fl*1.12,fm*solA(sf,pxp));
         col=mix(col,vec3(1.82,1.54,.44),fm*solA(length(fq)-.3,pxp/rj));
#if HD>=4
         // pollen: a ring of specks on every floret
         {float pa3=solAt(fq.y,fq.x)*2.546479,pk=length(vec2(length(fq)-.62,(fract(pa3)-.5)*.48))-.055;col=mix(col,vec3(1.9,1.8,1.52),fm*solA(pk*rj,pxp));}
#endif
       }}}
#endif
   }}
  col=mix(col,col*.27+solC(ci+1.)*.1,ik*(1.-solA(o.x+w,pq)));
  // double-crown retro sunburst blossoms: a layered inner pointed jewel petal crown rotated half a petal out of phase
  if(isCrn>.5){
    float sc2=TAU/nn,sa2=o.z+.5*sc2,kc2=floor(sa2/sc2+.5),a2=sa2-kc2*sc2;
    float pc2=.78/(1.+1.18*s*1.12),rt2=max(pc2*1.18*s,1e-4);
    vec2 lp2=r*vec2(cos(a2),sin(a2))-vec2(pc2,0.);
    float pn=mix(1.,.58,clamp((lp2.x/rt2+.5)*.55,0.,1.));
    float dCr=min(solEl(vec2(lp2.x,lp2.y/pn),vec2(1.12*rt2,rt2))*pn,r-pc2);
    vec3 crC=mix(solCMix(h.x*6.+cs+2.5+mod(kc2,2.)*2.+mShift)*fl,ov.rgb*.82,oa*.35);
    float rib=solA(abs(lp2.y)-max(.016*rt2,.45*pq),pq)*step(-.2*rt2,lp2.x)*step(lp2.x,.72*rt2);
    crC=mix(crC,mix(crC*1.42,vec3(1.52,1.38,1.02),.28),rib*.55*smoothstep(.12,.04,pq/rt2));
    crC=mix(crC,crC*.3+SOLINK*.55,ik*(1.-solA(dCr+w*.92,pq)));
    col=mix(col,crC,solA(dCr,pq));
  }
  // inner ring: scalloped, offset half a petal, contrasting colour with a lighter core
#ifdef PHONE
  float d2=r-.64*(.78+.22*abs(sin(.5*nn*o.z)));
  // Outside the scalloped inner ring its coverage is zero.
  if(solA(d2,pq)>0.){
#else
  float d2=r-.64*(.78+.22*abs(sin(.5*nn*o.z)));
#endif
  vec3 c2=mix(solCMix(h.x*6.+cs+2.+2.*step(.45,sty)+mShift)*fl,ov.rgb*.8,ob);
  c2=mix(c2,mix(c2,vec3(1.28,1.18,1.04),.38),solA(d2+.07,pq)*lod);
  {float gm=min(.72*fract(uP2.z)+.55*sqrt(max(fract(uP2.w),0.))+.48*snGlint,1.);c2=mix(c2,c2*c2/max(max(c2.r,max(c2.g,c2.b)),.05)*1.28,gm)*(1.+.11*gm);}
  c2=mix(c2,c2*.55,smoothstep(.07,.03,pq)*solA(abs(d2+.045)-max(.009,.5*pq),pq));   // v20: inset keyline
#if HD>=1
  {float pl=smoothstep(.05,.015,pq)*smoothstep(.0,.04,-d2);if(pl>.002){float M=3.*nn,lp=abs(fract(o.z*M/TAU)-.5)*TAU/M*r-.0045;c2=mix(c2,mix(c2,SOLINK,.55),pl*solA(lp,pq));
   // Print an ink socket and a cream bead along each scallop, with a narrow shadow
   // just under the face. Keep the pitch integral on five- and seven-petal flowers.
   float fine=pl*(1.-smoothstep(.006,.022,pq))*smoothstep(.5,1.1,uDetail);
   float dt=length(vec2(r-.542,(fract(o.z*nn/TAU)-.5)*TAU*.542/nn));
   c2=mix(c2,SOLINK,fine*.85*solA(dt-.022,pq));
   c2=mix(c2,vec3(1.7,1.48,.91)*fl,pl*solA(dt-.012,pq));
   float hem=abs(d2+.044)-.006;
   c2=mix(c2,SOLINK,fine*.65*solA(hem,pq));
   c2*=1.-fine*.34*solA(r-.43,pq);
  }}
#endif
  c2=mix(c2,c2*.28+solC(ci+2.)*.09,ik*(1.-solA(d2+w,pq)));
#ifdef PHONE
  col=mix(col,c2,solA(d2,pq));
  }
#else
  col=mix(col,c2,solA(d2,pq));
#endif
  // snare starburst glint sparkling cleanly across petal shoulders as the snare wave ripples over the meadow
  if(snGlint>.02){
    vec2 gq=rot(h.z*1.7)*(q-vec2(.47,.51));vec2 ga=abs(gq);
    float gs=(.115+.09*h2.x)*snGlint;
    float dSg=ga.x*ga.y*22.+max(ga.x,ga.y)-gs;
    float sCov=solA(dSg,pq)*smoothstep(.16,.04,pq);
#ifdef PHONE
    if(sCov>0.){
      vec3 sgC=mix(solCMix(ci+2.+mShift)*1.65,vec3(1.92,1.78,1.35),clamp(1.-3.*max(ga.x,ga.y)/max(gs,1e-3),0.,1.));
      col=mix(col,sgC,sCov*.9);
    }
#else
    vec3 sgC=mix(solCMix(ci+2.+mShift)*1.65,vec3(1.92,1.78,1.35),clamp(1.-3.*max(ga.x,ga.y)/max(gs,1e-3),0.,1.));
    col=mix(col,sgC,sCov*.9);
#endif
  }
  // face disc (warm 70s ivory, marigold yellow, or soft coral-pink — vibrant and readable, never clipped pale)
  float df=r-.4;
  vec3 fc=mix(mix(vec3(1.76,1.32,.32),vec3(1.88,1.78,1.54),step(.55,h2.z)),vec3(1.86,1.04,1.12),step(.8,h2.z));
  fc=mix(fc,ov.rgb,ob*.6);
  fc=mix(fc,fc*vec3(.9,.62,.4),smoothstep(.07,.03,pq)*solA(abs(df+.04)-max(.008,.5*pq),pq));   // v20: inset keyline
#if HD>=2
  {float M2=2.*nn+6.,fb=length(vec2(r-.368,(fract(o.z*M2/TAU)-.5)*TAU*.368/M2))-.013;fc=mix(fc,mix(fc,vec3(1.3,.55,.1),.75),smoothstep(.03,.012,pq)*solA(fb,pq));}
#endif
  fc=mix(fc,SOLINK,ik*(1.-solA(df+w,pq)));
  return mix(col,fc,solA(df,pq));
}
// mushroom shading (units of its radius): spotted cap, smiling stem
vec3 solShroom(vec2 q,float pq,vec4 h,float mo,float bl,float cs,float lod,float fl){
  float w=max(.04,1.3*pq);
  vec2 c=q-vec2(0.,-.1);
  vec3 cap=solC(h.x*6.+cs)*fl;
  // cap bands (concentric 70s stripes) and spots
  float bd=length(c/vec2(.93,.82));
  vec2 sp=c*rot(.3)*3.2;vec2 si=floor(sp+.5);vec2 sf=sp-si;float sd=(length(sf)-.24-.08*h21(si+h.zw))/3.2;
  cap=mix(cap,vec3(1.35,1.3,1.2),solA(sd,pq)*step(bd,.8)*lod);
  cap=mix(cap,solC(h.x*6.+cs+3.)*fl,solA((.84-bd)*.8,pq)*lod);cap=mix(cap,SOLINK,smoothstep(.1,.05,pq)*solA(abs(bd-.84)*.8-max(.012,.6*pq),pq)*lod);   // v20: rim band and keyline
  float dcap=max(solEl(c,vec2(.93,.82)),-c.y);
  cap=mix(cap,SOLINK,smoothstep(.13,.07,pq)*(1.-solA(dcap+w,pq)));
  vec2 s=q-vec2(0.,-.48);vec2 b=abs(s)-vec2(.25,.36);float dst=length(max(b,0.))+min(max(b.x,b.y),0.)-.08;
  vec3 stc=vec3(1.75,1.45,1.05);
  stc=mix(stc,vec3(1.75,1.05,.62),solA((abs(fract(s.y*4.5)-.5)-.25)/4.5,pq)*lod*step(s.y,.2));   // v20: striped stem
  stc=mix(stc,SOLINK,smoothstep(.13,.07,pq)*(1.-solA(dst+w,pq)));
  return mix(stc,cap,step(dcap,0.));
}
// v22 ARCH WALL (family 6): a brick wall of semicircular supergraphic rainbow arch sets (radius 2 in tiles 4 x 2, the view
// centre 1.2 above a crown's base). Returns the arc length along the band from the crown, the radius, the band centre radius
// (bands .25 wide) and the height above the tile's base line.
vec4 solArc(vec2 p){vec2 q=p+vec2(0.,1.);float ty=floor(q.y*.5),ox=2.*mod(ty,2.);
  vec2 a=q-vec2(4.*floor((q.x-ox)*.25+.5)+ox,2.*ty);float r=length(a),rc=max(floor(r*4.+.5),.5)*.25;
  return vec4(rc*solAt(a.x,a.y),r,rc,a.y);}
// v22 HILLS (family 5): the rows of a layer roll over hills; the kick punches the hills up
float solHill(float x,float L,float k){return (.15+.07*k)*sin(x*1.2+L*1.9+.4)+.06*sin(x*2.9-L*1.3);}
// v22 LAVA LAMP (family 7): a rising field of soft blobs (value noise rotated off the grid, plus a slow sine wobble)
float solLava(vec2 p,float t){vec2 q=rot(.37)*p*1.8+vec2(0.,-t*.1);
  return .74*vnoise(q)+.13+.13*sin(q.x*2.3+q.y*1.6+t*.13);}
// Compile note: ANGLE unfolds every && / || / ?: into if-blocks, which FXC (D3D11) compiles very slowly; realm() and
// its helpers therefore use float flags with step/mix/min/max instead, and keep real branches only where they skip work.
void realm(){
  vec2 p0=scr();
  solPA=uM1;solPB=uM2;
  vec4 mOp=floor(uP2)*.01;   // v18: uP2 = mouth (int %) + a continuous value in the fraction
  float mS=fract(uP2.z),grv=.32*(1.-.35*clamp(uSmooth,0.,1.));
  float wr=uP3.x,wm=mod(uP5.z,4.),wact=step(1e-3,wr)*step(wr,1.6),fan=step(abs(wm-2.),.5),drip=step(2.5,wm);
  // transitions: hoop (radius wr), flower wave (front glides smoothly along the groove), fan (smoothly unfolding blades)
  float wB=mix(6.,8.,step(1.5,wm)),wst=wr*wB,wpos=clamp(solGroove(wst,grv)/wB,0.,1.);
  float wan=floor(uP5.z/4.)*.7853982;vec2 wdir=vec2(cos(wan),sin(wan));
  float wf=mix(-1.2,1.2,wpos),ws=dot(p0,wdir),wt=dot(p0,vec2(-wdir.y,wdir.x));
  vec2 fq0=p0-vec2(0.,-.58);float fna=solAt(fq0.y,-fq0.x)*2.546479,fbk=floor(fna),fbu=fna-fbk,fbo=solEase(clamp(wst-fbk,0.,1.));
  // v18 melt: the next scene pours down from the top edge in smooth paint drips (each column its own length)
  float dcw=.2,dcx=p0.x/dcw+.5*sin(wan*3.),dck=floor(dcx),dcf=(dcx-dck-.5)*dcw,dch=fract(sin(dck*12.9+wan)*437.58),dcr=dcw*(.27+.17*fract(dch*7.3));
  float dfr=mix(.62,-.68,wpos),dct=dfr-(.05+.42*dch)*min(wpos*5.,1.),dcy=min(p0.y-dct,0.),dca=length(vec2(dcf,dcy))-dcr,dcp=dfr-p0.y,dcg=.07,dcm=clamp(.5+.5*(dcp-dca)/dcg,0.,1.),dcd=-(mix(dcp,dca,dcm)-dcg*dcm*(1.-dcm));
  float inB=mix(mix(step(length(p0),wr),mix(step(ws,wf),step(fbu,fbo),fan),step(.5,wm)),step(0.,dcd),drip)*wact;
  vec4 C=mix(uP4,uP5,inB);
  float ev=floor(uP4.z),evp=fract(uP4.z),evb=evp*16.,fam=mod(C.x,8.),kf=floor(C.x/8.),vs=C.y,csN=floor(uP4.w/4.),ramp=uP4.w-4.*csN,cs=csN+step(.5,ramp),tr=uP1.x,kick=uP1.z,htA=floor(uP1.w*.5)*.01,bsS=uP1.w-2.*floor(uP1.w*.5),dnc=floor(uP3.y*.5),bld=uP3.y-2.*dnc,dnA=floor(uP3.z*.5)*.01,brk=uP3.z-2.*floor(uP3.z*.5),aiA=floor(uP3.w*.5)*.01,dfl=uP3.w-2.*floor(uP3.w*.5),hopA=floor(uP5.w*.5)*.01,blB=uP5.w-2.*floor(uP5.w*.5);
  // families as flags: field, tunnel (or spiral), parade, spiral, chorus line
  // v22: three new places: 5 hills (the chorus-line rows rolling over striped hills under a rayed sun), 6 arch wall
  // (flowers riding supergraphic rainbow arches like conveyors), 7 lava lamp (flowers floating up inside rising blobs)
  float fHil=step(abs(fam-5.),.5),fArc=step(abs(fam-6.),.5),fLav=step(6.5,fam),fSc=fHil+fArc;
  float fCh=step(abs(fam-4.),.5)+fHil,fSpi=step(abs(fam-3.),.5),fPar=step(abs(fam-2.),.5),fFld=1.-step(.5,fam),fTun=step(abs(fam-1.),.5)+fSpi;
  // events (16 beats): 5 giant face, 6 flower rain, 7 mushroom conga
  float eGF=step(abs(ev-5.),.5)+step(7.5,ev)*step(ev,10.5)+step(12.5,ev),eBl=step(abs(ev-11.),.5),eBn=step(abs(ev-12.),.5),pic=max(ev-7.,0.),eR=step(abs(ev-6.),.5),eC=step(abs(ev-7.),.5),emid=step(1.,evb)*step(evb,15.);
  float fRain=eR*emid,fCg=eC*emid*fFld;
  float swz=mix(1.,smoothstep(0.,1.,min(clamp(abs(evb-1.),0.,1.),clamp(abs(evb-15.),0.,1.))),max(eR,eC));
  float gs=eGF*smoothstep(0.,1.5,evb)*(1.-smoothstep(13.,15.,evb));
  // kaleidoscope compositions (drop bursts): the field is folded into kn mirrored sectors and bursts outward
  float kn=4.+2.*kf,sec=TAU/kn,fa=solAt(p0.y,p0.x)+tr*.04,fb=abs(fa-sec*floor(fa/sec)-.5*sec);
  vec2 pc=mix(p0,length(p0)*vec2(cos(fb),sin(fb))*(1.+.6*dfl),step(.5,kf));
  // dances are rigid punches of each flower, one a beat: out and back within .42 of a beat, at rest for the rest of it,
  // alternate rows on alternate sides (owner, v19: "way too wavy"; 25 Nov's continuous sway is undone here)
  float dP=dnA*sin(PI*min(fract(tr)/.42,1.)),dD=1.-2.*mod(floor(tr),2.);
  float dK1=step(abs(dnc-1.),.5),dK2=step(abs(dnc-2.),.5),dK4=step(abs(dnc-4.),.5),dK5=step(abs(dnc-5.),.5),dK7=step(abs(dnc-7.),.5),dK8=step(abs(dnc-8.),.5);
  {float rp=length(pc),srR=fract(uP2.x),srE=fract(uP2.y),sd=rp-srR,sk=max(0.,1.-sd*sd*14.);pc-=pc/(rp+.25)*.068*srE*sk*sk;
   float d3=step(abs(dnc-3.),.5),mk=floor(tr*.5),mf=smoothstep(.75,1.,fract(tr*.5)),ms=vs*40.;
   vec2 bc=mix(vec2(.52*sin(mk*2.4+ms),.26*cos(mk*1.7+ms)),vec2(.52*sin(mk*2.4+2.4+ms),.26*cos(mk*1.7+1.7+ms)),mf)-pc;   // magnifier: holds, then darts
   float be=max(0.,1.-dot(bc,bc)*5.5);pc+=d3*dnA*.42*be*be*bc;}
  float zm=max(uZoom*(1.+.12*bld),.05);
  vec2 p=pc/zm;float px=1./max(uRes.y*zm,1.);
  // the tunnel is the heart of one giant flower: zoomed out, its petal rim and the flower field around it appear
  float pa=solAt(p.y,p.x),dg=1e3;
  if(fTun>.5){float da=pa-tr*.03,dk=da-TAU/12.*floor(da*12./TAU+.5);dg=length(p)-1.9*(.8+.2*sqrt(max(cos(dk*6.),0.)));fTun*=step(dg,0.);}
  fSpi*=fTun;
  float rn0=fRain*(1.-fTun);
  // per-visit variant knobs
  float c0=mix(.064,.082,fract(vs*7.31))   /* v22: every layer 30% larger: fewer, clearer tiny flowers (no speckle at 0.6 scale) */,gr=mix(1.46,1.6,fract(vs*3.17));
  float elB=1.+.75*step(.5,fract(vs*11.7)),wvT=fract(vs*5.93),dang=vs*TAU;
  float rate=1.-.5*step(.6,fract(vs*2.71)),tw=(step(.5,fract(vs*9.1))*2.-1.)*mix(.35,.8,fract(vs*6.7));
  float bri=fFld*step(fract(vs*13.3),.5);
  vec2 ddir=vec2(cos(dang),sin(dang));
  // v21 layouts: in two compositions of three the flowers are arranged into a composition (rings, a sunburst, spiral
  // arms or bands). Inside the pattern the big flowers bloom in one half of the palette; outside it
  // only the small flowers remain, in the other half: two colour worlds and a shape in every frame.
  // The pattern marches one punch a beat; a flower near its edge shrinks to nothing instead of being cut or popping.
  float lay=floor(fract(vs*23.71)*6.),lOn=step(1.5,lay)*(1.-fSpi)*(1.-fSc-fLav);
  float lvT=.5+.13*sqrt(max(fract(uP2.w),0.))-.07*kick-.05*bsS;   // lava: the snare pinches the blobs apart, kick and bass swell them
  // A close fold can show just the valley between blobs. Let the glass fill a little
  // further when the inner shoulder goes dry. Use the same level for silhouettes and colour.
  if(fLav>.5)lvT-=smoothstep(.42,.96,zm)*clamp(.51-solLava(vec2(.22,0.),tr),0.,.36);
  float lR=step(abs(lay-2.),.5),lS=step(abs(lay-3.),.5),lV=step(abs(lay-4.),.5),lB=step(4.5,lay);
  float lP=mix(1.8,2.6,fract(vs*31.3)),lN=mix(5.,8.,step(.5,fract(vs*41.9))),lWarm=step(.5,fract(vs*5.1));
  vec4 lW=vec4(lR/lP,lS*lN+lV*3.,lV*2.4,lB/lP);   // x = lW.x r + lW.y angle/TAU + lW.z log r + lW.w (band axis)
  vec2 lDir=vec2(cos(vs*9.4),sin(vs*9.4));
  float lT=(floor(tr)+solBack(fract(tr)))*mix(.125,.25,step(.5,fract(vs*7.7)))*(step(.5,fract(vs*19.1))*2.-1.),tZ=1.;
  // ---- layered packing: back (tiny) to front (big); keep the topmost covering shape, its ink rim and the rims above it.
  // Parade: field layers, then conveyor belts, then the marching characters on them.
  float tL=-9.,tn=12.,tel=1.,tph=0.,tRs=1.,tMu=0.,ink=0.,sh=0.,tdl=0.,tGs=0.,tArm=0.,tNt=0.;
  vec2 tq=vec2(0.),tcw=vec2(0.);vec4 th=vec4(0.);
  // Hills have two rows and arches one. Neither has a carpet. Spiral has only
  // the carpet and L=2, so finish at that layer even in the shadow passes.
  int first=SOL0+int(5.*fHil+6.*fArc);
#if HD>=1
  // v19: extra carpet layers under the field (down to the pixel footprint) and real paper shadows: each shadow sample is one more
  // packing pass over the layers above this pixel's top layer, offset away from the light, each layer by its height above the receiver
  int solK=int(clamp(1.+floor(1.6*log2(max(uDetail,1.))),0.,6.)),sNS=int(clamp(uDetail*SOLKS,0.,40.)),iS=first-solK*(1-int(fSc));
  float tL0=-9.,occ=0.,paS=pa;vec2 pS=p;
  for(int sP=SOL0;sP<=sNS;sP++){
    float sCov=0.;vec2 sO=vec2(0.);
    if(sP>0){float sag=float(sP)*2.39996,srd=sqrt(max((float(sP)-.5)/max(float(sNS),1.),0.));sO=(vec2(.7,-.7)+.45*srd*vec2(cos(sag),sin(sag)))*.0065;}
  for(int i=iS;i<7+SOL0;i++){
#else
#ifdef PHONE
  // Scan front to back. In the spiral only L=2 and the carpet have positive density.
  int stride=fSpi>.5?3:1,front=fSpi>.5?3:6;
  if(fTun>.5&&gs>=1.){
    // Full card flip shrinks L>=2 to Rl=.001 inside radius .7. N>=5, and
    // the spiral's L=2 has an even longer period vector, so J <= r*TAU/5.
    // Hex radius <= .578 J, with jitter and dancing adding <= .34 J (hpR <= .183).
    float r=max(length(p),1e-6),jMax=r*TAU/5.;
    if((r+.98*jMax)*zm<.699&&max(.001*jMax,1e-4)<1.49*px)front=fSpi>.5?0:2;
  }
  for(int i=front;i>=first;i-=stride){
#else
  for(int i=first;i<7;i++){
#endif
#endif
#ifdef PHONE
    // The loop bounds already account for the spiral.
#else
    if(float(i)>6.-3.*fSpi)break;
#endif
    float L=float(i)-1.;
#if HD>=1
    if(sP>0){if(L<=tL0)continue;float hg=min(L-tL0,3.);p=pS+sO*hg;pa=solAt(p.y,p.x);}
    float Lb=max(L,-1.);
#else
    float Lb=L;
#endif
    float fRow=max(max(fPar,fArc)*step(4.5,L),max(fCg,fCh)*step(3.5,L)),fBelt=fPar*step(abs(L-4.),.5),fBrg=bri*step(abs(L-3.),.5);
    float fRB=fRow+fBelt,fx=step(1.5,L)*(1.-fRB-fBrg),rn=rn0*fx;
    vec2 u=vec2(0.),pv=vec2(0.),pid=vec2(0.);vec4 sp2=vec4(1.,0.,1.,1.);float J=1.,la=0.,roll=0.,hop=0.,lean=0.,sw=0.,rowP=1.,rowK=1.;vec2 aOff=vec2(0.);
    if(fTun>.5){
      // tunnel: log-polar rings; spiral: the lattice is rotated in log-polar space so that the lattice vector
      // (N+k/2, .87k) closes one turn (conformal, round flowers; rows become k-armed spirals; k=0 is the tunnel)
      float N=max(floor(5.*pow(max(gr,1.01),5.-L)+.5),1.),r=max(length(p),1e-6);
      float sr=mix(step(.35,fract(vs*4.3)),-.7,fSpi);
      u=vec2(pa/TAU*N+tr*(.12+.16*(1.-sr))*(fract(L*.5)*4.-1.),(log(r)-tr*.11*sr)*N/TAU);
      float k=floor(N*tw+.5)*fSpi;vec2 P=vec2(N+.5*k,.8660254*k);float pl=max(length(P),1e-4);u*=pl/N;J=r*TAU/pl;
      sp2=vec4(P/pl,pl,max(abs(k),1.));u=vec2(sp2.x*u.x-sp2.y*u.y,sp2.y*u.x+sp2.x*u.y);
    }else if(fRB>.5){
      // belts (alternate sizes), characters march smoothly along the groove, alternate directions; conga: denser rows of dancers
      // chorus line: two tiers of flower beds (back tier smaller), long-stemmed flowers sway fluidly in a joyful 70s groove
      // v22: the arch wall runs the rows round the arch bands (arc length, radius); the hills bend the rows over rolling hills
      vec4 aw=solArc(p);vec2 pr=mix(p,aw.xy,fArc);
      float rs=mix(mix(mix(1.,.62,fCg),mix(.6,.85,L-4.),fCh),.2381,fArc),yy=pr.y+fCg*(L-4.)*.33+fCh*(5.-L)*.2+fHil*solHill(p.x,L,kick);
      float j=floor(yy/max(1.05*rs,1e-4)+.5),yl=yy+.12*rs*(1.-fArc)-j*1.05*rs,jo=fract(j*.5)*2.,hb=max(mix(mix(.34-.09*jo,.4,fCh),.92,fArc)*rs,1e-4);
      float dirR=mix(jo*2.-1.,fract(j*.25)*4.-1.,fArc),st=tr*rate+fract(j*.618034),sp=floor(st)+solBack(fract(st));
      float xx=pr.x/hb-dirR*sp*(1.-.75*fCh-.25*fHil)+j*.37,cx=floor(xx+.5);
      // arches: flowers ride the even bands 2, 4 and 6 (neighbours step opposite ways) and shrink away at the base line;
      // hills: the back layer's rows reach higher than the front layer's, then the sky
      float thc=(pr.x-(xx-cx)*hb)/max(aw.z,.1),th0=aw.x/max(aw.z,.1);
      aOff=aw.z*vec2(sin(thc),cos(thc))-aw.y*vec2(sin(th0),cos(th0));
      rowP=mix(1.,step(1.5,j)*step(j,6.5)*(1.-jo),fArc)*mix(1.,step(j,floor((mix(.45,.1,L-4.)+(5.-L)*.2)/(1.05*rs))),fHil);
      rowK=mix(1.,smoothstep(.03,.15,aw.z*cos(clamp(thc,-1.57,1.57))),fArc);
      hop=sin(PI*min(fract(st)/.42,1.));lean=fCg*dirR*.26*hop;
      // chorus line: every stem kicks out and back upright within the beat, alternate sides, rippling down the line
      float st2=tr*rate-cx*.09*dirR;roll=.058*sin(PI*min(fract(st2)/.42,1.))*(1.-2.*mod(floor(st2),2.));
      sw=roll*fCh;roll=mix((1.-fCg)*dirR*sp,0.,fCh);
      pv=mix(vec2(xx-cx,yl/hb),vec2(xx,(yl/hb+.44)/.13),fBelt);pid=vec2(cx*(1.-fBelt),j);J=hb;
    }else{
      // flower rain: front layers fall in a smooth bouncy groove (monotonic, zero upward snap-back)
      // v22: a clear size hierarchy (every layer 30% larger than before, the front layer's flowers 50% larger and fewer); lava: flowers float up
      float cl=max(c0*pow(max(gr,1.01),L)*(1.+.15*step(4.5,L)),1e-4);la=.5+1.13*L;
      u=rot(la)*(p+vec2(0.,rn*(floor(tr)+solBack(fract(tr)))*(.06+.035*L)-fLav*tr*(.05+.022*L)))/cl+ddir*tr*(.08+.015*L)+vec2(L*3.7,L*1.9);J=cl;
    }
    // nearest hex-lattice point (neighbour distance 1)
    vec4 hc=floor(vec4(u,u-vec2(.5,.8660254))/vec2(1.,1.7320508).xyxy)+.5;
    vec2 a=u-hc.xy*vec2(1.,1.7320508),b=u-(hc.zw+.5)*vec2(1.,1.7320508);
    vec2 v=mix(b,a,step(dot(a,a),dot(b,b))),cc=u-v;
    vec2 id=floor(vec2(cc.x*2.,cc.y/.8660254)+.5);
    // tunnel/spiral: a canonical id per lattice point, so flowers are seamless across the angle wrap
    vec2 sq=vec2(sp2.x*cc.x+sp2.y*cc.y,-sp2.y*cc.x+sp2.x*cc.y);
    id=mix(id,floor(vec2(mod(sq.x,sp2.z),sq.y)*3.+.5),fTun);
    float arm=floor(3.*mod(floor(cc.y/.8660254+.5),sp2.w)/max(sp2.w,1.));
    v=mix(v,pv,fRB);id=mix(id,pid,fRB);
    id-=256.*floor(id/256.);
    vec4 h=solH(id,L+floor(vs*50.));
    // spiral arms: three colour bands wind round the vortex, flowers evenly sized so the rows read
#ifdef PHONE
    h.xy=mix(h.xy,vec2(arm/3.+.01,.97),fSpi);
    float f0=step(float(i),.5)*(1.-fSc-fLav);
    float dens=mix(mix(1.,.6,clamp(L/5.,0.,1.))-.12*step(4.5,L),4.*step(abs(L-2.),.5)-2.,fSpi)*(1.-fSc*(1.-fRow))*(1.-.62*fLav);
    dens=max(max(mix(dens,.9,(fPar+fArc)*fRow),2.*max(fBrg,max(fBelt,max(fCg,fCh)*fRow))),.8*f0);
    if(h.x>dens||rowP<.5)continue;
#else
    h.xy=mix(h.xy,vec2(arm/3.+.01,.97),fSpi);
#endif
    float fSt=fCh*fRow,Rl=mix((.5-.04*fRow)*(.68+.32*h.y)/1.07,.34+.06*h.y,fSt);
    // chorus: the head sits up the stem, bobbing smoothly on the beat and swayed sideways by the stem
    vec2 vc=v;
    float frF=(1.-fRB)*(1.-fBrg),hpN=fract(tr*rate-h.y*.5-.5*mod(L,2.)),hpB=hopA*frF*(1.-fSpi),hpR=max(.5-Rl,0.);
    v-=mix(hpR*(1.0-max(.82*hpB,.65*dnA*(dK1+dK4+dK5+dK8)))*(1.-fSpi)*(h.zw-.5),mix(vec2(0.,Rl-.4-.11*hop),vec2(sw,.95+.07*hop),fCh),fRow);
    v=rot(-la)*v;
    // rigid dances (rows take turns): 1 pop rows (a hop), 5 side-step, 2 twist, 4 squash, 7 petal flex, 8 pump
    float dRow=mod(id.y,2.)*2.-1.,dq=frF*(1.-fSpi)*dP,sRow=dRow*dD,dUp=max(sRow,0.);
    v.y-=hpR*max(hpB*.95*sin(PI*min(hpN*1.6,1.))*(1.-.5*dnA*dK5),.62*dK1*dq*dUp);
    v.x-=hpR*.6*dK5*dq*sRow;
    // rainbow bridge: one giant equaliser rainbow arching over the middle layers, undulating softly on bass
    float bx=p.x+tr*.012;bx-=2.4*floor(bx/2.4+.5);
    float byOff=.24+.035*bsS*sin(tr*.85+bx*2.1);
    v=mix(v,vec2(bx,p.y+byOff)/1.03,fBrg);J=mix(J,1.03,fBrg);Rl=mix(Rl,1.,fBrg);
    vec2 cw=mix(p-v*J,p+aOff,fArc*fRow);
    // layout zone of this flower (by its centre) and its distance to the pattern edge in world units
    float lr=max(length(cw),.03),lf=fract(lW.x*lr+lW.y*solAt(cw.y,cw.x)/TAU+lW.z*log(lr)+lW.w*dot(cw,lDir)-lT),lg=fract(2.*lf);
    float lz=step(lf,.5),ldw=.5*min(lg,1.-lg)/(lW.x+lW.w+(lW.z+lW.y/TAU)/lr+1e-3);
    float dl=mix(length(cw)*.5,dot(cw,ddir.yx*vec2(1.,-1.))*.35+.5,step(.45,wvT));
    float scD=length(cw)*zm-fract(uP2.x),scW=max(0.,1.-scD*scD*14.);
    float blP=fract(evb*.25-dl*.8),blK=eBl*smoothstep(0.,1.,min(evb,16.-evb))*smoothstep(0.,.16,blP)*(1.-solEase(clamp((blP-.16)/.62,0.,1.)));
    Rl*=(1.+.094*kick*mix(Lb/5.,1.,fRow)+.238*bsS*(1.-Lb/5.)*(1.-fRow)+.14*mS*mix(max(0.,1.-abs(L-2.5)/1.7),.6,fRow)+.07*mOp.w*step(3.5,L)+frF*.45*fract(uP2.y)*scW)*(1.-gs*step(1.5,L)*smoothstep(.9,.7,length(cw)*zm))*(1.-.72*frF*blK)*rowK;   // v22: the card stunt shrinks only the flowers inside its disc
    Rl*=mix(1.,swz,max(fCg*fRow,eR*(1.-fTun)*fx))*(1.+dK8*dq*mix(-.24,.1,step(0.,sRow)));
    if(fLav>.5)Rl*=smoothstep(lvT+.01,lvT+.08,solLava(cw,tr));   // v22 lava: flowers live inside the blobs and shrink away at the edge
    Rl=max(mix(Rl,min(Rl,.5),frF*(1.-fSpi))*mix(1.,lz*smoothstep(.1*J,.5*J,ldw),lOn*frF*step(2.5,L)),1e-3);
#ifdef PHONE
    float Rs=max(Rl*J,1e-4),Rp=Rs/max(px,1e-6);
    if(Rp<1.5&&f0<.5)continue;
#else
    float Rs=max(Rl*J,1e-4),Rp=Rs/max(px,1e-6);
#endif
    vec4 h2=fract(h.yzwx*13.17+h.x*3.1);
    float n=mix(8.+2.*floor(h2.x*2.99),5.+floor(h2.x*2.99),step(fract(vs*17.3),.36)*(1.-fSpi));   // v20: in about a third of the visits the flowers are a chunky species with 5 to 7 petals
    float el=mix(elB,mix(1.5,1.,step(1.2,elB)),step(.8,h2.y));
    // smooth beat-groove petal choreography: flows forward on each beat without overshoot snap-back or build-rewind jumps
    float nt=tr*rate-dl,dirL=fract((L+floor(h.x*2.))*.5)*4.-1.;
    float ph=h.z*TAU+dirL*((floor(nt)+solBack(fract(nt)))*(TAU/max(n,3.))+.3*bld*sin(PI*min(fract(tr)/.42,1.))*dD+TAU*smoothstep(0.,1.,1.-dfl))-roll/max(Rl,1e-3)+rn*tr*(h.y-.5)*2.;
    float fMu=fRow*max(fCg,step(h2.z,.4)*(1.-fCh)),fRb=max(fBrg,(1.-fPar)*(1.-fTun)*(1.-fSt)*step(4.5,float(i))*step(h2.z,.1));
    float fNt=(1.-fSpi)*(1.-fMu)*(1.-fRb)*step(.88,fract(h2.z*5.17+h.w*2.31));
    ph+=dirL*TAU*smoothstep(0.,1.,clamp(evp*1.7-dl*.7,0.,1.))*step(abs(ev-4.),.5);
    ph+=dK2*dq*.45*sRow;
    // Every other diagonal opens its corollas first. Mids pedal through the outer petals, bass through the other part of the canon.
    float choir=sin(tr*.785398+floor(id.y*.5)*.56+id.x*.27+h.z*.64);
    float chorus=fFld*(.32+.68*smoothstep(-.7,.65,sin(tr*.105+vs*TAU)));
    el*=1.+dK7*dq*.5*dUp+chorus*choir*(.09+.16*mix(bsS,mS,mod(id.y,2.)));
    ph+=chorus*choir*.17*dirL;
    vec2 qv=rot(lean)*v/max(Rl,1e-3)*(1.+dK4*dq*.1*dD*vec2(1.,-1.));
#ifdef PHONE
    float d=(fMu>.5?solMush(qv):fRb>.5?solRbw(qv):solSil(qv,n,el,ph,fNt))*Rs,dhd=d,dbd=1e3;
#else
    float d=mix(mix(solSil(qv,n,el,ph,fNt),solRbw(qv),fRb),solMush(qv),fMu)*Rs,dhd=d,dbd=1e3;
#endif
    if(fSt>.5){
      // stem (a bent stalk from the bed to the head), a leaf pair and the scalloped flower bed, in cell units
      float tt=clamp(vc.y*.5+.5,0.,1.),ax=abs(vc.x-sw*tt*tt);
      vec2 lp=vec2(ax-.17,vc.y+.2-.45*ax);
      float sc=fract(vc.x)-.5;dbd=vc.y+mix(.65-.28*sc*sc,.1,fHil);
      d=min(d,min(min(ax-.05,(length(lp/vec2(.19,.07))-1.)*.07),dbd)*J);dbd*=J;
    }
    // density per layer (spiral: only the carpet and one clean spiral layer; parade characters 90%, belts, bridge,
    // conga rows always); the back carpet never thins out: below a few pixels its flowers swell into a closed mosaic
    // v22: the back carpet keeps gaps (deep ground shows between), hills and arches have no field layers, lava is sparser
#ifdef PHONE
    // Density and row visibility were tested before animating this cell.
#else
    float f0=step(float(i),.5)*(1.-fSc-fLav);
    float dens=mix(mix(1.,.6,clamp(L/5.,0.,1.))-.12*step(4.5,L),4.*step(abs(L-2.),.5)-2.,fSpi)*(1.-fSc*(1.-fRow))*(1.-.62*fLav);
    dens=max(max(mix(dens,.9,(fPar+fArc)*fRow),2.*max(fBrg,max(fBelt,max(fCg,fCh)*fRow))),.8*f0);
#endif
#if HD>=1
    float fNeg=step(float(i),-.5);f0*=1.-fNeg;
#endif
#ifdef PHONE
    d-=f0*(1.-smoothstep(1.5,4.,Rp))*Rs*1.5;
#else
    float pres=step(h.x,dens)*max(step(1.5,Rp),f0)*rowP;d-=f0*(1.-smoothstep(1.5,4.,Rp))*Rs*1.5;
#endif
#if HD>=1
    pres*=1.-fNeg*step(Rp,4.);
#endif
    d=mix(d,(abs(v.y)-1.+gs)*.13*J,fBelt);qv=mix(qv,v,fBelt);Rs=mix(Rs,J,fBelt);
#ifdef PHONE
    // Only present shapes reach the ink and shadow tests.
#else
    d=mix(1e3,d,step(.5,pres));
#endif
#if HD>=1
    if(sP>0){sCov=max(sCov,solA(d,max(.12*Rs,1.5*px)));continue;}
#endif
    float w=min(max(mix(.045,.075,step(2.5,L))*Rs,1.5*px),.3*Rs);   // v22: bolder ink round the medium and big flowers
    if(d<0.){tArm=fSpi;tL=L;tq=qv;tn=n;tel=el;tph=ph;tRs=Rs;th=h;tdl=dl;tcw=cw;tGs=1.-fRB-fBrg;tNt=fNt;tMu=mix(mix(3.*fRb,1.,fMu),2.,fBelt);
      // chorus stalks: 4 stem / leaf, 5 flower bed (tq = cell coordinates, tph = the bed edge distance for its ink)
#ifdef PHONE
      float sk=fSt*step(0.,dhd);tMu=mix(tMu,4.+step(dbd,0.),sk);tq=mix(tq,vc,sk);tph=mix(tph,dbd,sk);tRs=mix(tRs,J,sk);tel=mix(tel,sw,sk);tn=mix(tn,.95+.07*hop,sk);tNt*=1.-sk;tZ=lz;
      ink=max(ink,(1.-solA(d+w,.7*px))*smoothstep(3.,9.,Rp));
      break;
    }
#else
      float sk=fSt*step(0.,dhd);tMu=mix(tMu,4.+step(dbd,0.),sk);tq=mix(tq,vc,sk);tph=mix(tph,dbd,sk);tRs=mix(tRs,J,sk);tel=mix(tel,sw,sk);tn=mix(tn,.95+.07*hop,sk);tNt*=1.-sk;tZ=lz;ink=(1.-solA(d+w,.7*px))*smoothstep(3.,9.,Rp);sh=0.;}
#endif
    else{ink=max(ink,clamp(.5-d/max(px,1e-6),0.,1.)*smoothstep(3.,9.,Rp));sh=max(sh,solA(d-.16*Rs,px)*smoothstep(6.,14.,Rp));}
  }
#if HD>=1
    if(sP==0)tL0=tL;else occ+=sCov;
    p=pS;pa=paS;
  }
  occ/=max(float(sNS),1.);
#endif
  // ---- big single flowers, one silhouette evaluation per pixel: the tunnel hero (a spectrum sun-flower at the centre,
  // petal lengths are the spectrum, bass at the bottom), or during a transition the row of big flowers riding the
  // flower-wave front (rolling as it marches) / the rivet flower holding the fan at the bottom edge (on top of the hero)
  float hero=0.,od=1e3,ovf=0.;
  float wk=floor(wt/.21+.5),orr=max(mix(mix(.1,.075,mod(wk,2.)),.19,fan)*(1.+.07*kick),1e-3);
  vec2 oc=mix(wdir*wf+vec2(-wdir.y,wdir.x)*wk*.21,vec2(0.,-.58),fan);
  // v18 bouncing band (event 12): big singing flowers hop smoothly across the screen in a playful groove
  float wO=wact*step(.5,wm)*(1.-drip),bnO=eBn*(1.-wO),bsp=(floor(evb)+solBack(fract(evb)))*.335-4.15,bk=clamp(floor((p0.x-bsp)/.62+.5),0.,5.),bht=fract(evb+bk*.2),bhc=cos(PI*bht);
  orr=max(mix(orr,(.2+.03*mod(bk,2.))*(1.+.08*kick+.06*bhc*bhc),bnO),1e-3);oc=mix(oc,vec2(bsp+bk*.62,-.3+.55*4.*bht*(1.-bht)+.05*mOp.y),bnO);wk=mix(wk,bk+2.,bnO);
  float useO=max(wO,bnO)*step(length(p0-oc),mix(orr*1.25,orr*1.02+.035,bnO));
  if(max(fTun,useO)>.5){
    float hr=max(.2*(1.+.06*kick)*(1.-gs),1e-3),R=max(mix(hr,orr/zm,useO),1e-4),hph=mix(tr*.25+TAU*smoothstep(0.,1.,1.-dfl),mix(mix(-wf/orr*.5+wk,wst*.3927,fan),.32*sin(PI*evb+wk),bnO),useO);
    float hn=mix(16.,10.,useO),hel=mix(1.6,1.3,useO);
    vec2 hq=mix(p/hr,(p0-oc)/orr,useO);
    float dh=solSilA(length(hq),solAt(hq.y,hq.x)-hph,hn,hel,0.)*R;od=mix(1e3,dh*zm,useO);
    if(dh<0.){hero=1.;ovf=useO;tArm=0.;tL=5.;tq=hq;tn=hn;tel=hel;tph=hph;tRs=R;tNt=0.;th=mix(vec4(.13,.5,.5,fract(vs*7.13)),vec4(fract(wk*.37+.11+fan*.3),.6,.5,fract(wk*.53+.2)),useO);tMu=0.;tdl=0.;tGs=0.;
      ink=(1.-solA(dh+mix(.012,max(.045*R,1.2*px),useO),.7*px));sh=0.;}
    else{ink=max(ink,clamp(.5-dh/max(px,1e-6),0.,1.)*(1.-useO));sh=max(sh,solA(dh-mix(.03,.12*R,useO),px));}
  }
  // ---- colour the top shape once
  vec3 col;
  float t=uP1.y;
#if HD>=1
  float faceMask=0.;
#endif
#if HD>=1
  float gnd=step(tL,-8.5);
#else
  float gnd=step(tL,-5.);
#endif
  vec4 h=th,h2=fract(h.yzwx*13.17+h.x*3.1);
  // Keep the three spiral arms distinct, with a few rainbow petals in each
  // instead of every blossom sharing the same warm alternating pair.
  h2.w=mix(h2.w,.9,tArm*step(.32,h.w));
  // Offset the back spiral by one ink, so that its petals show through
  // the gaps in a different part of the same palette than the front spiral.
  h.x+=tArm*step(tL,.5)/6.;
  cs=csN+step(tdl*1.2+.02,ramp);
  // macro structure: giant flowers (each petal one colour, a cream face disc with dark eyes and a red mouth that
  // sings) are painted by recolouring the small flowers whose centres fall inside them (and the ground between them).
  // The giant-face event paints one screen-filling face the same way: it winks mid-event and sings the lead.
  float dsg=length(mix(tcw,p,gnd)*zm)/.68,gj=mix(.6*h.y,.3,gnd),fi=clamp(evb-.5-1.6*dsg-gj,0.,1.),fo=clamp(evb-12.-1.6*dsg-gj,0.,1.);
  float gfx=eGF*step(dsg,1.15)*max(tGs,gnd)*(step(.5,fi)-step(.5,fo));
  float gfl=eGF*step(dsg,1.15)*(max(0.,1.-abs(fi-.5)*5.)+max(0.,1.-abs(fo-.5)*5.));
  vec4 ov=vec4(0.);vec3 mtint=vec3(-1.);
  if(max(1.-fTun,gfx)*(1.-hero)>.5){
    vec2 mpos=mix(tcw,p,gnd);
    vec2 mu=rot(.35)*mpos/2.6+vec2(.31,.17);
    vec4 mc=floor(vec4(mu,mu-vec2(.5,.8660254))/vec2(1.,1.7320508).xyxy)+.5;
    vec2 ma=mu-mc.xy*vec2(1.,1.7320508),mb=mu-(mc.zw+.5)*vec2(1.,1.7320508);
    vec2 mq=mix(mb,ma,step(dot(ma,ma),dot(mb,mb)))/.47;
    vec2 mid=floor((mu-mq*.47)*2.+.5);
    float mw=step(h2.y*.999,mix(.9,.55,smoothstep(.45,1.2,uZoom)));
    mq=mix(mq,mpos*zm/mix(.68,.5,step(abs(ev-5.),.5)),gfx);mid=mix(mid,vec2(3.,5.),gfx);   // v22: the rare giant face is a quarter smaller
    float fdr=mix(.38,.62,gfx);
    float mn=8.+2.*floor(h21(mid)*3.),mr=length(mq),mph=tr*.06+h21(mid+.5)*6.;
    float ma2=solAt(mq.y,mq.x)-mph,mk=floor(ma2/(TAU/mn)+.5);
    float inM=step(solSilA(mr,ma2,mn,1.2,0.),0.);
    vec3 mcol=solC(floor(h21(mid)*6.)+cs+mix(mk,3.,step(mr,fdr*mix(1.63,1.25,gfx))));
    vec2 mf=mq/max(fdr,.1);
    float mopen=mix(mOp.w,max(mOp.w,.7*kick),gfx),wk=gfx*step(mf.x,0.)*smoothstep(6.5,7.5,evb)*(1.-smoothstep(9.,10.,evb));
    vec2 ef=(vec2(abs(mf.x),mf.y)-vec2(.36,.2))/vec2(.2,.3*(1.-max(blB,wk)*.92)+.02);
    float mouthM=step(length((mf-vec2(0.,-.3-.06*mopen))/vec2(.55,.06+.26*mopen)),1.)*step(mf.y,-.26+.5*mf.x*mf.x);
    vec3 faceC=mix(mix(vec3(1.9,1.52,.44),vec3(1.7,.06,.12),mouthM),vec3(.05,.02,.1),step(length(ef),1.));
    mcol=mix(mcol,faceC,step(mr,fdr));
    if(pic*gfx>.5){
      // card stunts: breathing mandala, equaliser rainbow, heart on a turning sunburst, or echo star stepping one band a beat
      vec2 sq=mq/.95;float sr=mr/.95,sa=ma2+mph,bt=floor(tr)+solBack(fract(tr));
      float rr=sr*5./(1.+.14*uBass),ri=floor(rr),fr2=fract(rr),nk=6.*max(ri,1.),ro=fract(ri*.5)*2.,pt=fract(sa/TAU*nk+.5*ro+(ro*2.-1.)*bt/nk);
      float pin=step(abs(pt-.5)*2.,.95*sqrt(max(0.,1.-fr2*fr2))-.08);
      // one palette lookup: each picture picks a colour index and brightness, or a fixed colour (sky, cloud, ink, heart)
#ifdef PHONE
      float pm=max(pin,step(ri,.5)),si=ri*2.+3.*(1.-pm),sb=mix(.4,1.1+.5*uB1.y,pm),fx=0.;vec3 fc=vec3(0.);
      // The mandala uses the colours above directly.
      if(pic>1.5){
#else
      float pm=max(pin,step(ri,.5)),si=ri*2.+3.*(1.-pm),sb=mix(.4,1.1+.5*uB1.y,pm),fx=0.;vec3 fc=vec3(0.);
#endif
      vec2 rc=sq-vec2(0.,-.55);float rb=length(rc),bi=floor((rb-.42)/.11),lb=dot(vec4(1.-step(.5,bi),step(.5,bi)-step(1.5,bi),step(1.5,bi)-step(2.5,bi),step(2.5,bi)-step(3.5,bi)),vec4(uB1.yzw,uB2.y))+step(3.5,bi)*uB2.z;
      vec2 ca=vec2(abs(sq.x),sq.y);float cl=min(length(ca-vec2(.62,-.52))-.22,length(ca-vec2(.88,-.58))-.15);
      float band=step(0.,bi)*step(bi,4.)*step(-.55,rc.y),cld=step(cl,0.);
      float r4=step(5.5,pic),r2=step(abs(pic-2.),.5),r3=step(2.5,pic)*(1.-r4);
      si=mix(si,4.-bi,r2);sb=mix(sb,.5+lb,r2);fx=r2*max(1.-band,cld);fc=mix(vec3(.55,1.25,1.9),vec3(1.85,1.8,1.72),cld);
      // v22 heart: smaller (about half the screen height), pumps on the kick, and is never one flat red mass: rings of
      // palette colour march inward one a beat between hot-pink rings, inside an ink rim threaded with cream beads
      float hsz=.6*(1.+.17*kick);vec2 hp=sq/hsz+vec2(0.,.52);float dH=solHeart(hp)*hsz,hIn=step(dH,0.);
      float hring=floor(-dH/.05+bt),hodd=mod(hring,2.),rim=step(abs(dH+.012),.034);
      float hba=fract(solAt(hp.y-.6,hp.x)/TAU*30.+bt*.125),bead=step(length(vec2((hba-.5)*.1,dH+.012)),.017);
      float ray=step(.5,fract(sa/TAU*14.+bt/14.)),ray3=floor(mod(sa/TAU*21.+bt*1.5,3.));   // rays in three colours (no red/green pair)
      si=mix(si,mix(1.+2.*ray3,hring*.5+2.,hIn),r3);sb=mix(sb,mix(mix(.8,1.,ray),1.12,hIn),r3);
      fc=mix(fc,mix(mix(vec3(1.95,.12,.35)*(1.+.35*kick),SOLINK,rim),vec3(1.85,1.7,1.4),bead*rim),r3);fx=mix(fx,max(rim,hIn*(1.-hodd)),r3);
      // v20 (event 13): an echo star: a five-point star whose bands glide smoothly outward on the groove
      {float a5=abs(fract((sa+bt*.21)/TAU*5.)-.5)*TAU/5.,sv=sr*(cos(a5)+2.404*sin(a5))*4.3/(1.+.14*uBass)-bt,sk=floor(sv);
       si=mix(si,sk,r4);sb=mix(sb,.8+.55*uB1.y*step(.5,fract(sk*.5))+.3*kick*step(sv+bt,1.),r4);fx*=1.-r4;}
#ifdef PHONE
      }
      vec3 sc=mix(solCMix(si+cs+.35*mS)*sb,fc,fx);
#else
      vec3 sc=mix(solCMix(si+cs+.35*mS)*sb,fc,fx);
#endif
      mcol=mix(mcol,sc,step(sr,1.));inM=1.;
    }
    ov=vec4(mcol,inM*mix(step(.001,mw)*(1.+smoothstep(.6,.25,uZoom)),2.,gfx));
    mtint=mix(mtint,mcol,inM);
  }
  float lOnP=lOn*(1.-hero)*(1.-gnd)*step(tMu,2.5);   // (the rainbow bridge stays a full rainbow)
  {float zA=lOnP*abs(tZ-lWarm),zB=lOnP*(1.-abs(tZ-lWarm));   // v22: zA: both halves read colours 1, 3, 5; zB: colours 0, 2, 4
   // (alternate colours round the wheel, so each colour world holds three hue families)
   solPA=mat3(mix(mix(uM1[0],uM1[0],zB),uM1[1],zA),mix(mix(uM1[1],uM1[2],zB),uM2[0],zA),mix(mix(uM1[2],uM2[1],zB),uM2[2],zA));
   solPB=mat3(mix(mix(uM2[0],uM1[0],zB),uM1[1],zA),mix(mix(uM2[1],uM1[2],zB),uM2[0],zA),mix(mix(uM2[2],uM2[1],zB),uM2[2],zA));}
  if(gnd>.5){
    // the ground: warm bass-breathing groovy rainbow waves with smooth mid hue shift, never black
    float gb=length(pc+(.026+.024*bsS)*sin(pc.yx*8.5+tr*.42))*11.-tr*.45,gk=floor(gb),gw=14./max(uRes.y,1.);
    float gmShift=.45*mS*sin(gk*.7+tr*.24);
    // v22: deep ink ground between the flowers (navy, aubergine and bottle-green waves, breathing on bass) with one thin
    // palette pinstripe per wave: dark that is still colour
    col=mix(mix(vec3(.012,.02,.12),vec3(.08,.01,.075),step(.5,mod(gk,3.))),vec3(.006,.075,.045),step(1.5,mod(gk,3.)))*(1.+.9*bsS);
    col=mix(col,solCMix(gk+cs+2.+gmShift)*(.62+.3*bsS+.2*uB1.x),solA(abs(fract(gb)-.5)-.07,gw));
    {vec2 hg=rot(.5)*pc*uRes.y/9.;col*=1.-.45*solA((length(fract(hg)-.5)-.12-.3*fract(gb))*9.,1.5);}   // v20: halftone, swelling across each band
    col=mix(col,ov.rgb*.55,step(.5,ov.a)*mix(.6*smoothstep(.7,.3,uZoom)*(1.-fSc-fLav),1.,gfx));
  }else if(tMu>3.5){
    // chorus line stalks: bright green stems with an ink edge, leaves with a pale vein, and the flower bed in palette
    // bands that follow its scallops
    float pq=px/max(tRs,1e-4),tt=clamp(tq.y*.5+.5,0.,1.),ax=abs(tq.x-tel*tt*tt);
    vec2 lr=vec2(ax-.17,tq.y+.2-.45*ax);
    col=mix(vec3(.4,1.4,.22),vec3(.16,.85,.2),solA(ax-.05,pq));
    col=mix(col,vec3(.9,1.6,.55),solA(max(abs(lr.y)-.012,abs(lr.x)-.15),pq)*step(.05,ax));
    col=mix(col,SOLINK,solA(abs(ax-.05)-max(.012,.8*pq),pq)*(1.-smoothstep(.015,.04,pq)));
    float by=-tph/max(tRs,1e-4)/mix(.12,.22,fHil);
    vec3 bc=solC(floor(by)+floor(uP4.w/4.)+2.+3.*step(4.5,tL))*mix(.95,1.18,step(.5,fract(by)));
    if(fHil>.5){
      // v22 hills: printed stripes (light polka dots on one half of each stripe, a dark hatch on the other) fade in close up
      {float hpx=pq*tRs,hz=smoothstep(.01,.004,hpx),hs=step(.5,fract(by));vec2 dq=p*18.;dq.x+=.5*mod(floor(dq.y),2.);
       bc=mix(bc,bc*1.45+.06,hz*hs*solA((length(fract(dq)-.5)-.17)/18.,hpx));
       bc=mix(bc,bc*.45,hz*(1.-hs)*solA(abs(fract((p.x+p.y)*20.)-.5)/20.-.007,hpx));}
      // v22 hills: a winding rainbow road runs over the striped hills, wider toward the front
      float rw=.07+.1*max(.35-p.y,0.),rx=(p.x-.3*sin(p.y*2.3+.8)-.12*p.y)/rw,rb=floor(rx*2.5+2.5);
      vec3 rc=solCMix(rb+cs+.3*mS)*1.25;rc=mix(rc,SOLINK,solA(abs(fract(rx*2.5)-.5)*rw/2.5-.004,pq*tRs)*step(.5,rb)*step(rb,3.5));
      bc=mix(bc,rc,step(abs(rx),1.));bc=mix(bc,SOLINK,solA(abs(abs(rx)-1.)*rw-.006,pq*tRs));}
    bc=mix(bc,mix(bc*.3,SOLINK,.5),solA(abs(fract(by+.5)-.5)*.12-max(.008,.7*pq),pq)*step(.5,by)*(1.-smoothstep(.02,.05,pq)));
    col=mix(col,bc,step(4.5,tMu));
  }else if(abs(tMu-2.)<.5){
    // conveyor belt: rainbow ribbon with rollers that turn with the march
    float pq=px/max(tRs*.13,1e-4),by=tq.y;
    col=solC(floor(by*1.5+1.5)+3.*mod(th.w,2.)+cs)*mix(.85,1.15,step(.5,fract(by*.75+.5)));
    vec2 rq=vec2((fract(tq.x*1.5)-.5)*7.7,by);
    col=mix(col,vec3(1.78,1.68,1.48),solA(length(rq)-.42,pq));
    col=mix(col,SOLINK,solA(abs(length(rq)-.42)-.08,pq));
  }else{
    float ci=clamp(tL-1.,0.,3.),c1=step(.5,ci),c2=step(1.5,ci),c3=step(2.5,ci);
    float mo=mix(mix(mOp.x,mOp.y,c1),mix(mOp.z,mOp.w,c3),c2);
    mo=clamp(mo*(.6+.4*h2.x)+.3*bld,0.,1.);
    float tb=fract(t*.11+h2.y*7.);
    float bl=max(1.-smoothstep(0.,.012,abs(tb-.5)),blB);
    float on=mix(mix(uO2.w,uO1.y,c1),mix(uO2.y,max(uO2.x,uO1.w),c3),c2);
    float fl=1.+.65*on*(.5+.5*h2.y)+.22*dfl+1.1*gfl;
    float pq=px/max(tRs,1e-4),lod=smoothstep(8.,17.,tRs/max(px,1e-6));
    mo=mix(mo,clamp(mOp.w+.25*bld,0.,1.),hero);bl=mix(bl,blB,hero);lod=max(lod,hero);fl=mix(fl,1.+.3*uO1.x,hero);
    vec2 fq=tq/.4;float fs=.4,fm=solA(length(tq)-.4+max(.04,1.3*pq),pq);
    float act=step(tdl*.45,evp)*(1.-step(.55+tdl*.45,evp));
    float eo=mix(-1.,mix(mix(.25,.4,step(1.5,ev)),.1,step(2.5,ev)),act*step(.5,ev)*step(ev,3.5));
    // mids gracefully glide vivid 70s hues across rows; snares ripple smooth sparkling starburst glints across the meadow
    float mShift=.58*mS*sin(tL*1.05+tdl*2.1+tr*.24)*(1.-tArm*.5);
    float sdW=(ramp-tdl*1.2-.06)*4.6;
    float snWave=step(.001,ramp)*step(ramp,1.98)*exp(-sdW*sdW)*(1.-smoothstep(1.65,1.98,ramp));
    if(tMu>2.5){col=solRainbow(tq,pq,cs,fl,bsS,mShift);fm=0.;}
    else if(tMu>.5){col=solShroom(tq,pq,h,mo,bl,cs,lod,fl);fq=(tq-vec2(0.,-.45))/.3;fs=.3;
      vec2 b=abs(tq-vec2(0.,-.48))-vec2(.25,.36);fm=solA(length(max(b,0.))+min(max(b.x,b.y),0.)-.08+max(.04,1.3*pq),pq)*step(tq.y,-.1);}
    else{col=solFlower(tq,pq,tn,tel,tph,h,h2,mo,bl,brk,cs,lod,hero*.55,fl,ov,tNt,mShift,snWave,lOnP);}
#if HD>=1
    // Let stars glide over the print, keeping the eyes and singing mouths legible.
    faceMask=fm*lod*(1.-smoothstep(.64,1.,length(fq)))*smoothstep(.5,1.,uDetail);
#endif
#ifdef PHONE
    if(fm>0.&&lod>0.){
      col=mix(col,solFace(col,fq,pq/fs,max(mo,step(0.,eo)*step(eo,.2)*(.3+.6*max(mOp.w,kick))),bl,brk,h,lod,eo,bsS),fm);
    }
#else
    col=mix(col,solFace(col,fq,pq/fs,max(mo,step(0.,eo)*step(eo,.2)*(.3+.6*max(mOp.w,kick))),bl,brk,h,lod,eo,bsS),fm);
#endif
    // a sub-pixel carpet melts into the giant flowers' colours instead of shimmering
    col=mix(col,mix(mtint,col,step(mtint.x,-.5))*.75,(1.-smoothstep(2.,5.,tRs/max(px,1e-6)))*step(tL,.5));
    // cleaner visual separation between foreground smiling hero flowers and the rainbow/starfield background
    // A lighter face against a dark tinted rim keeps small daisies legible at the wide end.
    float depth=mix(.54,1.12,clamp((tL+1.)/3.65,0.,1.));
    col*=mix(depth*(1.-tArm*(.14+.26*step(tL,.5))),1.,gfx);   // rear spiral is seen between the turns
  }
  // v22 backdrops of the new places, as flat blocks after the colouring chain (cheaper for the D3D compiler)
  if(gnd*fHil>.5){
    // hills sky: deep rays round a big 70s sun (rings of colour that breathe on bass), stepping half a ray each bar
    vec2 sq=p-vec2(0.,.86);float sr=max(length(sq),1e-4),sa=solAt(sq.y,sq.x),rt2=(floor(tr*.25)+solBack(fract(tr*.25)))*.5;
    float ray=solA((abs(fract(sa/TAU*18.+rt2)-.5)-.25)*sr*TAU/18.,px);
    col=mix(vec3(.03,.05,.3),vec3(.2,.025,.19),ray)*(1.+.6*bsS);
    float sR=.22*(1.+.1*bsS+.07*kick),hr=(sr-sR)/.05,hk=floor(hr);
    col=mix(col,solCMix(hk*1.5+cs+.4*mS)*(1.1+.5*uB1.y-.12*hk),step(0.,hr)*step(hr,4.)*solA(abs(fract(hr)-.5)-.3,px/.05));
    vec3 sun=mix(vec3(1.95,1.2,.18),vec3(1.95,.5,.1),step(.5,fract(sr/.028-tr*.5)))*(1.+.25*kick);
    col=mix(col,sun,solA(sr-sR,px));col=mix(col,SOLINK,solA(abs(sr-sR)-.006,px));}
  if(gnd*fArc>.5){
    // arch wall: fat rainbow bands; the bright odd bands are an equaliser (bass inside .. highs outside) with an inner
    // stripe that swells with its band, the kick ring runs out across them band by band; the even bands are deep
    // conveyors for the flowers; beyond the arches a navy polka-dot wallpaper
    vec4 aw=solArc(p);float r=aw.y,bj=floor(r*4.+.5),bf=r*4.+.5-bj,odd=mod(bj,2.),apx=px*4.;
    float lv=spec(.05+bj*.12),wv=fract(uP2.y)*max(0.,1.-abs(bj/7.-fract(uP2.x)*1.1)*5.);
    vec3 bcol=solCMix(floor(bj*.5)*1.5+cs+.3*mS);
    vec3 cA=mix(bcol*.1+vec3(.01,.012,.07),bcol*(.75+.25*bsS),odd);
    cA=mix(cA,mix(bcol*1.45,vec3(1.8,1.7,1.5),.22),solA(abs(bf-.5)-(.06+.3*lv),apx)*odd);
    // a printed daisy chain runs along every bright band (cream daisies with ink centres), stepping on the beat
    {float dsx=aw.x/.11+(odd*2.-1.)*(floor(tr)+solBack(fract(tr)))*.5,dk=floor(dsx+.5);vec2 dq=vec2((dsx-dk)*.11,(bf-.5)*.25);
     float dr=length(dq),dd=dr-.03*(.78+.22*cos(5.*solAt(dq.y,dq.x)+dk));
     float dv=odd*smoothstep(.012,.005,px)*step(.04,abs(fract(dk*.5)-.5));
     cA=mix(cA,SOLINK,dv*solA(dd-.006,px));cA=mix(cA,vec3(1.85,1.75,1.5),dv*solA(dd,px));cA=mix(cA,mix(bcol*.4,SOLINK,.4),dv*solA(dr-.009,px));}
    cA*=1.+1.3*wv;
    cA=mix(cA,SOLINK,solA(.5-abs(bf-.5)-.04,apx));
    cA=mix(cA,mix(vec3(1.95,1.3,.25),vec3(1.95,.6,.15),step(.5,fract(r*40.-tr))),solA(r-.1,px));
    vec2 wq=p*5.;vec2 wi=floor(wq);
    vec3 cW=mix(vec3(.012,.018,.1),solC(floor(h21(wi)*6.)+cs)*.95,solA((length(fract(wq)-.5)-.16)/5.,px));
    col=mix(cW,cA,solA(r-1.875,px));col=mix(col,SOLINK,solA(abs(r-1.875)-.012,px));}
  if(gnd*fLav>.5){
    // lava lamp: soft blobs in palette colours (dark at the rim, bright in the core) on deep aubergine glass with a
    // soft coloured halo; flowers float up inside them
    float lb=solLava(p,tr),lin=smoothstep(lvT-.012,lvT+.012,lb),lg=smoothstep(lvT,lvT+.22,lb);
    vec3 bc=solCMix(floor(3.+2.9*sin(p.x*.9+1.3*sin(p.y*.7-tr*.03)))+cs+.3*mS);
    vec3 outC=vec3(.076,.014,.104)+bc*.13*smoothstep(lvT-.14,lvT,lb);
    col=mix(outC,bc*mix(.22,1.3,lg)*(1.+.35*bsS),lin);}
  col*=1.-.46*sh;
  solPA=uM1;solPB=uM2;
#if HD>=1
  // Give the row of singers a clearer edge over the busy parade carpet.
  float paper=smoothstep(.5,1.25,uDetail);
  col*=1.-.21*paper*fPar*(1.-smoothstep(2.,4.,tL))*(1.-gfx);
  col=mix(col,col*vec3(.55,.5,.75),(.6+.13*paper)*occ*mix(.55,1.,clamp(smoothstep(-1.6,-.6,tL)+gnd,0.,1.))*(1.-hero));   // v19: soft paper shadows from the sheets above
#endif
  // back-layer ink is a rich tint of the flower colour (never a black net); foreground hero flowers get crisp comic ink separation
#if HD>=1
  ink*=mix(.35,1.,clamp(smoothstep(-1.6,-.6,tL)+gnd,0.,1.));   // v19: the extra carpet stays colourful: its ink is thinner
#endif
  // L=2 is the front of the spiral. Give it the same ink as a foreground flower.
  float fgInk=max(max(gnd*.58,.94*tArm),smoothstep(1.4,3.5,tL)*.97);
  col=mix(col,mix(col*.32+solC(cs+th.x*6.+1.)*.07,SOLINK,fgInk),ink*.94);
  col=mix(col,SOLINK,solA(abs(dg+.01)-.022,px));
  col=mix(col,vec3(1.92,1.84,1.68),solA(od-.024,1./max(uRes.y,1.))*eBn*step(0.,od));col=mix(col,SOLINK,solA(abs(od-.026)-.0035,1./max(uRes.y,1.))*eBn);
  // ---- v13 air: a holographic sticker sheen gliding diagonally; tempered over bright faces so they never wash out pale
  {float cMax=max(max(col.r,max(col.g,col.b)),.05);
   col+=.79*aiA*min(1.,uDose)*mix(1.,.22,smoothstep(1.15,1.92,cMax))*smoothstep(.38,1.,sin(dot(p0,vec2(2.3,1.4))*9.-uTime*2.6))*col*col/cMax;}
  // ---- hi-hat sparkles: smooth twinkling four-point mod stars (zero hard pop/teleport; looks great unfolded & 8-fold kaleido)
  {
    float rPx=1./max(uRes.y,1.);
#if HD>=1
    vec3 underStars=col;
#endif
    // primary mod stars
    vec2 sg=p0*7.;vec2 si=floor(sg);vec2 sf=sg-si-.5;
    float tS=tr*.58+h21(si*1.37)*5.3,sCyc=floor(tS),sEnv=sin(PI*fract(tS));sEnv*=sEnv;
    vec4 sh4=fract(h21(si+sCyc*7.13)*vec4(1.,13.7,71.3,313.1));
    vec2 starOffset=(sh4.xy-.5)*.48;
    sf-=starOffset;
    float sz=(.15+.23*sh4.z)*sEnv*(1.+.45*uB2.w+.3*htA)*clamp(htA*1.25+uO2.w+1.25*uB2.w,0.,1.)*step(.42-.28*uB2.w-.12*htA,sh4.w);
    // The point at full hat strength must still fit inside this star's tile.
    sz=min(sz,(.49-max(abs(starOffset.x),abs(starOffset.y)))/.74);
    vec2 aq=abs(sf);float ds=(aq.x*aq.y*30.+max(aq.x,aq.y)-sz*.74)/7.;
    float sp=solA(ds,rPx)*step(.003,sz),spInk=solA(ds-1.25*rPx,rPx)*step(.003,sz);
#ifdef PHONE
    if(spInk>0.||sp>0.){
      float foilFace=clamp(.5+(sf.y-sf.x)/max(sz,.07),0.,1.);
      vec3 stCol=mix(solCMix(sh4.z*6.+cs+.55*mS)*(1.78+.36*foilFace)+solCMix(sh4.z*6.+cs+2.+.55*mS)*foilFace*(.08+.22*htA),vec3(1.98,1.84,1.48),clamp(1.-3.*max(aq.x,aq.y)/(sz*.74+1e-3),0.,1.));
      col=mix(col,SOLINK,spInk*.48);
      col=mix(col,stCol,sp);
    }
#else
    float foilFace=clamp(.5+(sf.y-sf.x)/max(sz,.07),0.,1.);
    vec3 stCol=mix(solCMix(sh4.z*6.+cs+.55*mS)*(1.78+.36*foilFace)+solCMix(sh4.z*6.+cs+2.+.55*mS)*foilFace*(.08+.22*htA),vec3(1.98,1.84,1.48),clamp(1.-3.*max(aq.x,aq.y)/(sz*.74+1e-3),0.,1.));
    col=mix(col,SOLINK,spInk*.48);
    col=mix(col,stCol,sp);
#endif
    // secondary tiny pinpoint four-point mod twinkles responding cleanly to hi-hats
    vec2 sg2=rot(.35)*p0*11.5;vec2 si2=floor(sg2);vec2 sf2=sg2-si2-.5;
    float tS2=tr*.85+h21(si2*2.19+3.7)*6.1,sCyc2=floor(tS2),sEnv2=sin(PI*fract(tS2));sEnv2*=sEnv2;
    vec4 sh5=fract(h21(si2+sCyc2*9.41)*vec4(1.,17.3,59.1,211.7));
    sf2-=(sh5.xy-.5)*.46;
    float sz2=(.11+.15*sh5.z)*sEnv2*clamp(htA*1.4+uO2.w*1.1+uB2.w,0.,1.)*step(.52-.25*htA-.2*uB2.w,sh5.w);
    vec2 aq2=abs(sf2);float ds2=(aq2.x*aq2.y*34.+max(aq2.x,aq2.y)-sz2*.72)/11.5;
    float sp2m=solA(ds2,rPx)*step(.003,sz2);
#ifdef PHONE
    if(sp2m>0.){
      vec3 stCol2=mix(solCMix(sh5.z*6.+cs+1.5+.65*mS)*1.82,vec3(1.95,1.82,1.45),clamp(1.-3.*max(aq2.x,aq2.y)/(sz2*.72+1e-3),0.,1.));
      col=mix(col,stCol2,sp2m*.88);
    }
#else
    vec3 stCol2=mix(solCMix(sh5.z*6.+cs+1.5+.65*mS)*1.82,vec3(1.95,1.82,1.45),clamp(1.-3.*max(aq2.x,aq2.y)/(sz2*.72+1e-3),0.,1.));
    col=mix(col,stCol2,sp2m*.88);
#endif
#if HD>=1
    col=mix(col,underStars,.84*faceMask);
#endif
  }
  // ---- transition edges: one five-band rainbow ribbon (ink separations) along the hoop ring, the flower-wave front
  // (under its marching flowers) or the opening fan blade; the fan also gets folded-paper shading and ink ribs
  if(wact>.5){
    float fr=length(fq0)*.3927,om=1.-ovf,fade=fan*(1.-smoothstep(.85,.98,wr));
    float re=(fna-floor(wst)-solEase(fract(wst)))*fr+1e3*step(8.,wst);
    float bw=mix(.018,mix(.02,.014,fan),step(.5,wm)),x=mix(mix(length(p0)-wr+.09,mix(ws-wf+.05,re,fan),step(.5,wm)),dcd+.05,drip)/bw,pxw=1./max(uRes.y*bw,1e-4);
    col*=1.-.16*inB*step(.5,fbu)*fade;
    col=mix(col,SOLINK,solA(min(fbu,1.-fbu)*fr-1.6/max(uRes.y,1.),1./max(uRes.y,1.))*inB*fade*om);
    float ribbon=solA(abs(x-2.5)-2.5,pxw)*om;
    float along=mix(wt,solAt(p0.y,p0.x)*max(length(p0),.08),step(wm,.5));
    float stitch=along/bw*1.23+tr*.2+uSeed.y*TAU;
    float scallop=abs(x-2.45-.60*sin(stitch))-.16;
    vec3 cloth=solCMix(floor(x)+cs+.35*mS)*1.24;
    cloth=mix(cloth,mix(solC(cs+3.)*1.15,vec3(1.7,1.23,.62),.45),solA(scallop,pxw));
    float bead=length(vec2((fract(stitch/TAU)-.5)*3.8,x-2.45))-.25;
    cloth=mix(cloth,solC(cs+1.)*1.73,solA(bead,pxw));
    col=mix(col,cloth,ribbon);
    col=mix(col,SOLINK,smoothstep(pxw*1.5,0.,abs(fract(x+.5)-.5)-.04)*step(abs(x-2.5),3.)*om);
    col=mix(col,SOLINK,clamp(.5-od*uRes.y,0.,1.)*om);
  }
  fragColor=vec4(max(col,0.),0.);
}
`;
