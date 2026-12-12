
const R_ESCHR = `
// ESCHR v26: the dancing city. A true isometric heightfield walked cell by cell, endless and varied. Twenty-one kinds of
// monument stand on a site grid; every building stands for good (nothing sinks or swaps) and dances from its own footing:
// the bass heaves the big blocks as a wave that crosses the city (a delay line of the smoothed bass), the kick punches
// everything up, each snare makes one quarter of the city hop in turn, mids drive pistons, the screw and the gates, highs
// raise the needles and flicker the windows. One walk loop, one cell function.
vec3 cSt,cSh,cAA,cAB,cWa,cG1,cG2,cPv;
// the choreography, set once per pixel in realm(): gCa/gCb the dance figure (every site has a phase; sites near the figure's phase dance hardest),
// gAmp its strength, gSt the city's stature, gWl the tide, gPp/gPx the size of the walkers. gWd the way the bass wave travels, gHt the time since the
// last snare (s), gHg the quarter of the city that hops on it, gKk the kick, gHF the tallest a house can stand
vec2 gWd;float gFz,gHi,gAmp,gSt,gWl,gPp,gPx,gCh,gHt,gHg,gKk,gHF;vec4 gCa,gCb;
float esPf(vec2 sid,float hs,float dC,float eg){
  float cp=fract(dot(sid,gCa.xy)+hs*gCa.z+dC*gCa.w+eg*gCb.x-gCb.y+.5);
  return max(gCb.z,gAmp*clamp(2.5-abs(cp-.5)*gCb.w,0.,1.));
}
// the mason's mark: a 5x7 face, cell by cell (p.x 0..60, p.y 0..7 from the foot); with ms a small cap stands after it
float esMk(vec2 p,float ms){
  float ok=step(0.,p.x)*step(p.x,71.99)*step(0.,p.y)*step(p.y,6.99);p=clamp(p,vec2(0.),vec2(71.5,6.5));
  float ci=floor(p.x/6.),cx=floor(p.x)-ci*6.,r=6.-floor(p.y);
  vec4 a=step(abs(ci-vec4(0.,1.,2.,3.)),vec4(.5)),b=step(abs(ci-vec4(4.,5.,6.,7.)),vec4(.5)),d=step(abs(ci-vec4(8.,9.,10.,11.)),vec4(.5));
  float g=dot(a,vec4(0.,1.,2.,3.))+dot(b,vec4(4.,5.,-1.,6.))+dot(d,vec4(7.,4.,-1.,8.));        // the stone that stands in each of the twelve places
  ok*=step(-.5,g)*step(cx,4.5)*max(step(g,7.5),ms);
  vec4 ga=step(abs(g-vec4(0.,1.,2.,3.)),vec4(.5)),gb=step(abs(g-vec4(4.,5.,6.,7.)),vec4(.5));float gc=step(7.5,g);
  float hi=dot(ga,vec4(508430.,1020036.,476721.,583347.))+dot(gb,vec4(1032734.,1001009.,476735.,1001022.))+gc*491199.;   // rows 0 to 3, five bits each
  float lo=dot(ga,vec4(1086.,4228.,17966.,17969.))+dot(gb,vec4(16927.,17982.,17969.,16912.))+gc*4238.;                    // rows 4 to 6
  return ok*mod(floor((r<3.5?hi:lo)/exp2((r<3.5?3.-r:6.-r)*5.+4.-cx)),2.);
}
vec4 gBa,gBb;float esBand(float i){return i<4.?dot(gBa,step(abs(i-vec4(0,1,2,3)),vec4(.5))):dot(gBb,step(abs(i-vec4(4,5,6,7)),vec4(.5)));}
vec3 esUnpack(float f){float a=floor(f/65536.),b=floor(f/256.);return vec3(a,b-256.*a,f-256.*b)/255.;}
float esS(float a,float b,float x){float t=clamp((x-a)/(b-a),0.,1.);return t*t*(3.-2.*t);}
float esB(float k){
#ifdef PHONE
  // Select the adjacent pair in one of the two bass history vectors. Only pair 3 straddles them.
  float x=clamp(k,0.,1.)*6.999,i=floor(x),f=x-i;
  vec4 a=i<4.?uP3:uP4;
  float j=mod(i,4.);
  vec2 v=j<2.?(j<1.?a.xy:a.yz):(j<3.?a.zw:vec2(a.w,uP4.x));
  return mix(v.x,v.y,f);
#else
  float x=clamp(k,0.,1.)*6.999,i=floor(x),f=x-i;vec4 m=step(abs(i-vec4(0,1,2,3)),vec4(.5)),n=step(abs(i-vec4(4,5,6,7)),vec4(.5));
  vec4 m1=step(abs(i+1.-vec4(0,1,2,3)),vec4(.5)),n1=step(abs(i+1.-vec4(4,5,6,7)),vec4(.5));
  return mix(dot(m,uP3)+dot(n,uP4),dot(m1,uP3)+dot(n1,uP4),f);
#endif
}
// v20 tessellations for flat tops, in world units: st 1 tumbling blocks (three-tone rhombille), 2 twelve-point stars set in hexagons, 3 basketweave.
// Returns the tone (0..2) and the distance to the nearest joint (world units)
float esHx(vec2 v){v=abs(v);return max(v.x,v.x*.5+v.y*.8660254);}
vec2 esTess(vec2 p,float st,float sc){
  vec2 g=p*sc;
  if(st>2.5){
    vec2 i=floor(g),f=g-i;float o=mod(i.x+i.y,2.),al=o>.5?f.x:f.y;
    return vec2(mix(o,2.,step(max(abs(f.x-.5),abs(f.y-.5)),.14)),min(min(min(f.x,1.-f.x),min(f.y,1.-f.y)),min(abs(al-.5),abs(max(abs(f.x-.5),abs(f.y-.5))-.14)))/sc);
  }
  vec4 hc=floor(vec4(g,g-vec2(.5,.8660254))/vec2(1.,1.7320508).xyxy)+.5;
  vec2 a=g-hc.xy*vec2(1.,1.7320508),b=g-(hc.zw+.5)*vec2(1.,1.7320508),v=dot(a,a)<dot(b,b)?a:b;
  float hd=esHx(v),eb=.5-hd,r=length(v);
  if(st<1.5){
    vec3 dd=vec3(dot(v,vec2(.8660254,.5)),dot(v,vec2(-.8660254,.5)),-v.y);float mx=max(dd.x,max(dd.y,dd.z)),md=dd.x+dd.y+dd.z-mx-min(dd.x,min(dd.y,dd.z));
    return vec2(dd.x>=mx?0.:(dd.y>=mx?1.:2.),min(eb,(mx-md)*.5773503)/sc);
  }
  float sd=min(hd,esHx(vec2(v.x*.8660254-v.y*.5,v.x*.5+v.y*.8660254)))-.34;
  return vec2(step(sd,0.)+step(r,.15),min(min(eb,abs(sd)),abs(r-.15))/sc);
}
// a hop: 1 for the quarter of the city (g 0..3) whose turn it is, a quick rise and fall just after the snare, each a little late in its own way
float esHop(float g,float off){return step(abs(mod(floor(g)-gHg+8.,4.)),.5)*sin(3.14159*clamp((gHt-off)/.44,0.,1.));}
// the site cache. Everything in esCell that depends only on the site (48 x 48 cells) is worked out once when a walk enters a site, not on
// every cell: its kind, dance phase, dance stretch eDn and its CEILING: the highest any column of it can stand this frame (per-kind bounds gK*,
// set once per pixel from the music in realm(), times the stretch, plus a margin for walkers and crowns). A ray above a site's ceiling jumps
// straight down to it, or out of the site.
vec2 eSid;float eHs,eHb,eHc,eDC,eKind,eR,ePf0,ePf1,eCeil,eCeilF,eDn;vec4 gK0,gK1,gK2,gK3,gK4;float gT,gK5,gEv,gEp;
#ifdef PHONE
// Extra bounds for the cell walk only. The original ceilings still determine every ray jump.
float eBound;
vec2 eTurn;
void esSite(vec2 sid){
#else
void esSite(vec2 sid){
#endif
  eSid=sid;eHs=h21(sid+uSeed.xy*91.);eHb=fract(eHs*17.3);eHc=fract(eHs*37.7);
  vec2 dS=abs(sid+.5-uP2.xy/48.);eDC=max(dS.x,dS.y);                            // rings out of the middle of the view are square, like the city
  eKind=floor(eHs*12.);eR=15.+eHb*6.;
  float kp=fract(eHs*38.71);
  if(kp<.25)eKind=12.+floor(fract(eHs*91.7)*4.);                               // a quarter of the sites are the four kinds of 4 Dec
  else if(fract(eHs*47.11)<.37)eKind=16.+floor(fract(eHs*53.3)*5.);            // (5 Dec) and more than a quarter the five impossible ones: twenty-one in all
#ifdef PHONE
  ePf0=esPf(sid,eHs,eDC,0.);
#else
  ePf0=esPf(sid,eHs,eDC,0.);ePf1=esPf(sid,eHs,eDC,1.);
#endif
  // the dance of the whole site: the bass wave reaches it late or early by where it stands along gWd, the kick, its quarter's hop
  float wk=abs(fract(dot(sid+.5,gWd)*.29+eHs*.11)*2.-1.);
  eDn=1.+.36*esB(wk)+.05*gKk;                                  // 9 Dec (2) the kick a small eased swell, the snare a light only
#ifdef PHONE
  vec4 heights=eKind<8.?(eKind<4.?gK0:gK1):(eKind<12.?gK2:(eKind<16.?gK3:gK4));
  float hk=eKind>19.5?gK5:dot(step(abs(mod(eKind,4.)-vec4(0,1,2,3)),vec4(.5)),heights);
#else
  float hk=dot(step(abs(eKind-vec4(0,1,2,3)),vec4(.5)),gK0)+dot(step(abs(eKind-vec4(4,5,6,7)),vec4(.5)),gK1)+dot(step(abs(eKind-vec4(8,9,10,11)),vec4(.5)),gK2)+dot(step(abs(eKind-vec4(12,13,14,15)),vec4(.5)),gK3)
    +dot(step(abs(eKind-vec4(16,17,18,19)),vec4(.5)),gK4)+step(19.5,eKind)*gK5;
#endif
  hk+=step(eKind,.5)*(eR*1.35+1.)*gT;                                            // the ziggurat's stair is as tall as its own site is wide
  // two ceilings: the monument in the middle (inside eR+1 of the centre) and the ring of houses and streets round it
#ifdef PHONE
  eCeil=max(min(hk*eDn,48.),gWl)*1.02+1.6;eCeilF=max(gHF*eDn,gWl)*1.02+1.6;
  // Inside the monument g2 is constant. Bound its local bass by the loudest delay tap.
  // The centre (r <= 2) is always tested, so the tallest central spires need no allowance here.
  float g=.45+.55*ePf0,mb=max(max(max(uP3.x,uP3.y),max(uP3.z,uP3.w)),max(max(uP4.x,uP4.y),max(uP4.z,uP4.w)))*g;
  float t=(1.+.6*mb)*gSt,em=uP5.y*(.25+.75*g),eh=uP5.z*g;
  eBound=60.;eTurn=vec2(1.,0.);
  if(eKind==4.)eBound=(1.+.6*eh)*(1.+.3*mb); // needle multiplier, completed per block
  if(eKind==6.)eBound=26.4*t*eDn;            // at most eleven hanging terraces
  if(eKind==13.)eBound=max(4.+2.*em,3.+4.*mb+1.6*em)*t*eDn; // rim or hedge
  if(eKind==16.)eBound=((10.7+2.2*em)*t+2.+2.*eh)*eDn;     // lid, walls or shrine
  if(eKind==17.){
    float lv=2.2*g*max(max(uP5.x,uP5.y),max(uP5.z,uP5.w));
    eBound=(19.8+1.2*em+lv)*t*eDn;
    eTurn=vec2((eR-1.5)*.68*1.43,3.1*t*eDn); // padded outer half-diagonal and height per tier
  }
#else
  eCeil=max(min(hk*eDn,48.),gWl)*1.02+1.6;eCeilF=max(gHF*eDn,gWl)*1.02+1.6;
#endif
}
// the column on cell c: x height, y material, z tier, w salt. Materials: 0 water 1 paving 2 house 3 stone 4 stair
// 5 pillar 6 gold 7 garden 8 needle
#ifdef PHONE
// Both the walk and the lighting taps have already selected this site.
vec4 esCell(vec2 c,vec2 sid){
  vec2 q=c+.5-(sid+.5)*48.,aq=abs(q);
#else
vec4 esCell(vec2 c){
  const float P=48.;
  vec2 cc=c+.5,sid=floor(cc/P),q=cc-(sid+.5)*P,aq=abs(q);
  if(any(notEqual(sid,eSid)))esSite(sid);
#endif
  float hs=eHs,hb=eHb,hc=eHc,dC=eDC,kind=eKind,r=max(aq.x,aq.y),l=length(q);
  float R=eR,d=R-r,h=.25,m=1.,t=0.,s=hs;
#ifdef PHONE
  // Streets, canals and houses never need the monument's angle, band interpolation or dance.
  if(r>=21.5){
    h=-1.2;m=0.;
    if(r>21.5&&min(aq.x,aq.y)<2.2){h=.5;m=1.;}
  }else if(r>R+1.){
    vec2 blk=floor(q/3.),bq=q-blk*3.;float bh=h21(blk+sid*7.+3.);
    float sb=step(1.,min(bq.x,bq.y));
    if(sb>.5&&bh>.2){
      float b4=mod(bh*7.,4.),lv=b4<1.?uP5.x:b4<2.?uP5.y:b4<3.?uP5.z:uP5.w;
      h=(1.+bh*5.)*(1.+(.45+.7*bh)*lv);m=bh>.72?7.:2.;t=floor(bh*4.);s=bh;
    }
  }else if(d>0.){
    float ang0=(abs(kind-2.)<.5||abs(kind-10.)<.5)?atan(q.y,q.x)/6.2831853+.5:0.;
    float g2=.45+.55*ePf0,sq=uP1.z*1.5707963,sqG=uP1.z*.7853982;
    float bass=esB(l/30.)*g2,eM=uP5.y*(.25+.75*g2),eH=uP5.z*g2,tall=(1.+.6*bass)*gSt;
    h=1.1;m=3.;
    // Dispatch in groups of four, keeping the original column formulas.
    if(kind<7.5){
    if(kind<3.5){
    if(kind<.5){ // ziggurat: telescoping terraces with a central stair on each face
#else
  float ang0=(abs(kind-2.)<.5||abs(kind-10.)<.5)?atan(q.y,q.x)/6.2831853+.5:0.;
  float g2=.45+.55*mix(ePf0,ePf1,step(d,0.)),sq=uP1.z*1.5707963,sqG=uP1.z*.7853982;               // everyone dances; the figure's performers hardest. sq is the beat-stepped clock; sqG (9 Dec) the slower
  // one the shapes dance on: an eighth of a turn a beat, so no part rises on one beat and falls straight back on the next
  float bass=esB(l/30.)*g2,eM=uP5.y*(.25+.75*g2),eH=uP5.z*g2,eA=uP5.w*g2,tall=(1.+.6*bass)*gSt;
  // the fringe of every site: houses and gardens on a street grid, each house on its own band
  vec2 blk=floor(q/3.),bq=q-blk*3.;float bh=h21(blk+sid*7.+3.),edge=step(21.5,r);
  if(r>R+1.&&edge<.5){
    float sb=step(1.,min(bq.x,bq.y));
    if(sb>.5&&bh>.2){
      float b4=mod(bh*7.,4.),lv=b4<1.?uP5.x:b4<2.?uP5.y:b4<3.?uP5.z:uP5.w;
      h=(1.+bh*5.)*(1.+(.45+.7*bh)*lv);m=bh>.72?7.:2.;t=floor(bh*4.);s=bh;
    }
  }
  if(edge>.5){h=-1.2;m=0.;t=0.;}
  if(r>21.5&&min(aq.x,aq.y)<2.2){h=.5;m=1.;}
  if(d>0.){
    h=1.1;m=3.;
    if(kind<.5){ // ziggurat: telescoping terraces with a central stair on each face
#endif
      float tr=floor(d/2.4);t=tr;h=(tr*2.6+2.+1.8*eM*sin(tr*1.7+sqG))*tall;m=3.+step(.5,fract(tr*.5))*3.;
      if(min(aq.x,aq.y)<1.6){h=(d*1.35+1.)*tall;m=4.;}
      if(d>R-3.6){h+=4.+7.*eH;m=6.;}
    }else if(kind<1.5){ // hypostyle hall
      vec2 pq=mod(q+60.,3.2);float pillar=step(pq.x,1.)*step(pq.y,1.);t=floor((R-d)/3.);
      float ph=sin(l*.6+sq*.5+t);
      h=mix(1.6,9.+4.*ph*eM+4.*bass,pillar);m=mix(1.,5.,pillar);if(d>R-3.){h=max(h,12.+7.*bass);m=6.;}
    }else if(kind<2.5){ // the screw: a twisting helical ramp
      float ring=floor(l/3.),ang=ang0;t=ring;
      float tw=abs(2.*fract(ang+ring*.21+uP1.z*.0416667*(mod(ring,2.)*2.-1.))-1.);
      h=(3.+tw*(13.+ring*.5))*tall;m=3.+mod(ring,2.);if(l<3.){h=18.*tall;m=6.;}
    }else if(kind<3.5){ // sunken theatre with an island shrine
      float tr=floor(r/2.2);t=tr;h=(tr*1.5+1.4*eM*sin(tr*1.3-sqG))*tall+.5;m=3.+step(.5,fract(tr*.5))*4.;
      if(r<4.){h=-.6;m=0.;}if(l<2.){h=11.+8.*bass;m=6.;}
#ifdef PHONE
    }}else{
    if(kind<4.5){ // needles
#else
    }else if(kind<4.5){ // needles
#endif
      vec2 nb=floor(q/5.),nq=q-nb*5.-2.5;float nh=h21(nb+sid*3.),rn=max(abs(nq.x),abs(nq.y)),st=floor(2.5-rn);t=st;s=nh;
      h=1.2;m=1.;if(rn<2.){float tw=(6.+nh*nh*14.)*(1.+.6*eH)*(1.+.3*bass);h=tw*(.45+st*.27)+st*1.5;m=rn<.8?8.:(rn<1.5?3.:6.);}
    }else if(kind<5.5){ // cross cathedral with corner towers
      float a=min(aq.x,aq.y),b=max(aq.x,aq.y);t=floor(a);
      h=2.;m=3.;if(a<4.5){h=(11.-a*1.4)*tall;m=5.+step(1.,a);}
      if(l<4.5){h=16.*tall;m=6.;}
      vec2 tq=aq-vec2(R*.62);if(max(abs(tq.x),abs(tq.y))<2.2){h=(14.+6.*fract(hb*5.))*tall;m=6.;}
    }else if(kind<6.5){ // hanging terraces
      float v=sin(q.x*.31+hs*6.)+sin(q.y*.27+hb*6.)+sin((q.x+q.y)*.19+hc*6.)+1.5;
      float tr=floor(v*2.5);t=tr;h=max(tr*2.4,.5)*tall;m=mod(tr,2.)<.5?7.:3.;if(v<.25){h=-.6;m=0.;}
    }else if(kind<7.5){ // concentric walls with gates that open with the mids
      float ring=floor(r/2.6);t=ring;
      float wall=step(mod(ring,2.),.5),gw=mix(1.,6.,eM);
      h=mix(1.2,(7.+ring*1.1)*tall,wall);m=mix(1.,3.,wall);
      if(min(aq.x,aq.y)<gw&&wall>.5){h=1.2;m=4.;}
      if(r<3.5){h=(12.+4.*bass);m=6.;}
#ifdef PHONE
    }}}else if(kind<15.5){if(kind<11.5){
    if(kind<8.5){ // v20 the endless stair: four flights that all climb and still close into a ring. The last landing stands 14 cells nearer and 14 higher
#else
    }else if(kind<8.5){ // v20 the endless stair: four flights that all climb and still close into a ring. The last landing stands 14 cells nearer and 14 higher
#endif
      // than the first, exactly on the line of sight, so in this projection it lands on it
      vec2 a=floor(q+12.);
      vec4 mk=step(vec4(0.,20.5,13.5,13.5),a.xxxx)*step(a.xxxx,vec4(23.5,23.5,23.5,16.5))*step(vec4(0.,0.,20.5,13.5),a.yyyy)*step(a.yyyy,vec4(2.5,23.5,23.5,23.5));
      vec4 sv=(clamp(vec4(a.x-2.,16.+a.y,57.-a.x,61.-a.y),vec4(0.,18.,36.,40.),vec4(18.,36.,40.,44.))+1.)*mk;
      float sA=max(max(sv.x,sv.y),max(sv.z,sv.w))-1.,lnd=min(step(abs(sA),.1)+dot(step(abs(vec4(sA)-vec4(18.,36.,40.,44.)),vec4(.1)),vec4(1.)),1.);
      float on=step(0.,sA),lo=min(a.x,a.y),hi=max(a.x,a.y);
      float pool=(1.-on)*step(3.5,lo)*step(hi,20.5)*step(lo,12.5);                                              // the pool in the court
      float bed=(1.-on)*(1.-pool)*max(step(24.5,hi),step(lo,-1.5))*step(mod(a.x+40.,4.),1.5)*step(mod(a.y+40.,4.),1.5);   // garden beds round the cloister
      float pav=step(max(abs(a.x-8.),abs(a.y-9.)),1.4);
      h=mix(mix(mix(mix(.8,1.5+.5*eM,bed),.3,pool),3.+sA*.3181818,on),4.5+2.*eH,pav);
      m=mix(mix(mix(mix(1.,7.,bed),0.,pool),mix(4.,6.,lnd),on),6.,pav);t=on*floor(sA*.25);
    }else if(kind<9.5){ // v20 stepwell: an inverted pyramid of double flights sunk into a mesa, a pool at the bottom
      float tr=min(floor(r*.5),7.),u=mix(q.x,q.y,step(aq.y,aq.x)),zz=abs(fract(u/8.+.25*tr)-.5)*2.,fl=step(1.,mod(floor(r),2.))*step(r,14.);t=tr;
      float rim=step(d,1.6),pl=1.-step(3.,r);
      h=mix((1.2+tr*1.6+fl*floor(zz*4.+.5)*.4)*(1.+.25*bass)+rim*(1.+1.5*eH),.3,pl);m=mix(mix(mix(1.,mix(3.,4.,fl),1.-step(14.,r)),3.,rim),0.,pl);
    }else if(kind<10.5){ // v20 spiral minaret: one stair winding up a cone to a gold spire, turning with the mids
      float ring=floor(l/2.4),ang=fract(ang0+uP1.z*.0125);t=ring;
      float cn=step(ring,5.5),sp2=1.-step(1.8,l);
      h=mix(mix(1.1,(3.+(5.-ring)*4.4+floor(ang*20.)*.22)*tall,cn),31.*tall,sp2);m=mix(mix(1.,4.,cn),6.,sp2);
    }else if(kind<11.5){ // v20 cube lattice: stacks of cubes in three tones stepping along the diagonal; every stack is a piston on its own band
      vec2 b=floor((q+60.)/3.);float k3=mod(b.x-b.y+60.,3.),bh2=h21(b+sid*5.);t=k3;s=bh2;
      float lv=g2*dot(uP5,step(abs(floor(mod(bh2*7.,4.))-vec4(0.,1.,2.,3.)),vec4(.5)));
      h=(2.+k3*3.+3.*step(.7,bh2))*(1.+.5*lv*bh2)*tall;m=3.+2.*step(.5,k3)+step(1.5,k3);
#ifdef PHONE
    }}else{
    if(kind<12.5){ // v25 the stupa: a stepped dome on a square terrace, banded, a gold spire on top and a small stupa at each corner;
#else
    }else if(kind<12.5){ // v25 the stupa: a stepped dome on a square terrace, banded, a gold spire on top and a small stupa at each corner;
#endif
      // the dome's rings ripple with the mids and the spire rises with the highs
      float Rd=R*.62,dm=sqrt(max(Rd*Rd-l*l,0.)),tr=floor(dm/1.5);t=tr;
      h=1.8+1.6*step(r,Rd+2.5);m=3.;
      if(l<Rd){h=(3.8+tr*1.5+1.7*eM*sin(tr*1.9+sqG)+.8*bass)*tall;m=mod(tr,2.)<.5?3.:5.;}
      if(l<1.6){h=(3.8+Rd+4.+5.*eH)*tall;m=6.;}
      vec2 cq=aq-vec2(R*.78);float cl=length(cq);
      if(cl<2.6){h=(2.+1.4*sqrt(max(6.76-cl*cl,0.))+(cl<.8?2.5+2.*eH:0.))*tall;m=cl<.8?6.:3.;}
    }else if(kind<13.5){ // v25 the labyrinth: hedges on a grid of three-cell rooms, each room walled on one of two sides (so the paths wind), a walled rim
      // with four gates and a gold pavilion in the middle; the hedges swell in a ring that runs out from the middle with the bass.
      // Half the labyrinths are cut in stone instead of hedge
      vec2 g=floor((q+60.)/3.),gq=q+60.-g*3.;float hx=h21(g+sid*11.);
      float wall=max(hx<.5?step(gq.y,1.):step(gq.x,1.),step(gq.x,1.)*step(gq.y,1.));t=floor(l/6.);s=hx;
      float stn=step(.5,hb);
      h=mix(1.3,(3.+(2.6+1.4*stn)*bass*(.55+.45*sin(l*.45-sqG))+1.6*eM*step(.5,fract(hx*3.7)))*tall,wall);m=mix(1.,mix(7.,5.,stn),wall);
      if(r>R-1.5){h=(4.+2.*eM)*tall;m=3.;if(min(aq.x,aq.y)<1.6){h=1.;m=4.;}}
      if(r<3.5){h=1.4;m=1.;}if(l<1.8){h=(7.+4.*eH)*tall;m=6.;}
    }else if(kind<14.5){ // v25 the citadel: a square curtain wall with a round tower at each corner and a pair at each gate, a crenellated
      // ring wall inside round a great round keep with a gold crown, and barracks and gardens in the ward. The corner towers pump on their own
      // bands, the keep on the bass, the crown rises with the highs
      float Rw=R-2.5,bx=max(aq.x,aq.y),an=atan(q.y,q.x);t=0.;
      vec2 b=floor((q+60.)/6.),bq=q+60.-b*6.-3.;float bh2=h21(b+sid*13.);s=bh2;
      h=1.2;m=1.;
      if(bx<Rw-2.5&&l>8.5&&max(abs(bq.x),abs(bq.y))<2.){if(bh2>.72){h=1.6+1.1*bh2+.6*eM;m=3.;t=1.;}else if(bh2>.4){h=1.5+.5*eM*bh2;m=7.;t=1.;}}
      if(abs(l-6.6)<.75){h=(1.9+.6*bass)*tall+.25*step(.5,fract(an*2.546479));m=3.;t=2.;if(abs(q.y)<1.2&&q.x>0.){h=1.2;m=4.;}}
      if(l<4.2){float cr=step(3.2,l)*step(.5,fract(an*1.909859));h=(4.4+1.6*bass+.8*eM)*tall+.3*cr;m=l<3.2?5.:3.;t=3.;
        if(l<1.4){h=(4.4+1.6*bass+.8*eM)*tall+1.6+1.4*eH;m=6.;}}
      if(abs(bx-Rw)<.8){h=(1.8+.7*bass)*tall+.25*step(.5,fract((aq.x+aq.y)*.5));m=3.;t=4.;if(min(aq.x,aq.y)<1.4){h=1.2;m=4.;}}
      vec2 cq=aq-vec2(Rw);float tc=length(cq),qi=step(0.,q.x)+2.*step(0.,q.y);
      float lvC=g2*dot(uP5,step(abs(qi-vec4(0.,1.,2.,3.)),vec4(.5)));
      if(tc<2.7){h=(3.6+1.8*lvC+.5*bass)*tall+.3*step(1.8,tc)*step(.5,fract(atan(cq.y,cq.x)*1.27324));m=tc<1.8?5.:3.;t=5.;if(tc<.9){h+=1.2+1.2*eH;m=6.;}}
      vec2 gq=vec2(min(aq.x,aq.y)-2.4,bx-Rw);
      if(length(gq)<1.5){h=(3.+1.2*eM)*tall+.3*step(1.,length(gq));m=5.;t=6.;}
    }else if(kind<15.5){ // v25 the sundial: a round dial on a stepped drum with twelve gold hour lines and a great wedge gnomon; the hour line of the beat
      // rises with the mids, the gnomon leans up with the bass
      float Rd=R-2.,sg=hb<.5?1.:-1.;h=1.2;m=1.;
      if(l<Rd+1.5){h=1.9;m=4.;}
      if(l<Rd){float an=atan(q.y,q.x)/6.2831853+.5,hr=floor(an*12.+.5),la=abs(fract(an*12.+.5)-.5)*l*.5236;t=hr;
        // (Dec 5) readable from the home view: a lawn dial (the paving and the gold were the same warm tone in most palettes), the
        // twelve gold hour lines wider (a spoke two cells across) and a little prouder, a raised stone stud for each on the rim, a gold hub
        float lift=(1.+.9*eM+.6*bass)*tall;h=2.4*lift;m=7.;
        if(la<.85&&l>3.){h=(2.95+2.4*eM*max(0.,1.-abs(mod(hr-uP1.z+6.,12.)-6.)))*lift+1.5*eH;m=6.;}
        if(l>Rd-1.6){h=3.2*lift;m=3.;if(la<1.4&&l<Rd-.4){h=3.6*lift+.8*eH;}}
        if(l<3.){h=3.3*lift;m=6.;}}
      float gx=q.x*sg;
      if(abs(q.y)<1.1&&gx>-1.&&gx<Rd*.72){h=(2.4+(Rd*.72-gx)*1.25*(1.+.25*bass))*tall;m=gx<.5?6.:3.;}
#ifdef PHONE
    }}}else{
#else
    }
    if(kind>15.5){                                                                 // v26 the five impossible kinds, flat (one if each)
#endif
    if(abs(kind-16.)<.5){ // v26 the folding casket: a great stone cube on a terrace. On a new section half the caskets unfold while the other half fold
      // back up: the lid sinks in, the four walls fall open outward like the net of a cube and lay out their painted inner faces, and a stepped gold
      // shrine rises inside. Closed, the walls lean out a little with the bass; open, the shrine's steps ripple with the mids, its spire with the highs
      float a=6.,w=1.3,L=min(R-a-1.5,9.);
      float st=mod(gEv+floor(hb*2.),2.),pr=esS(0.,1.,clamp((gEp-hc*.3)/.7,0.,1.)),o=mix(1.-pr,pr,st);
      float th=clamp(o*1.5707963+.34*bass*(1.-o),.0002,1.5706),sn=sin(th),cs=cos(th);
      // the terrace: square bands of paving and garden round the casket, a small gilt cube in each corner that pumps with the mids
      // the garden bands are planters two cells square, each pumping on its own band like the cube lattice; the bands swell outward with the bass
      vec2 pb2=floor(q*.5);float ph2=h21(pb2+sid*7.),lvP=g2*dot(uP5,step(abs(floor(ph2*4.)-vec4(0.,1.,2.,3.)),vec4(.5)));
      float rim=step(R-1.6,r);h=mix(1.3+(.5+2.4*lvP+.9*bass*(.5+.5*sin(r*.9-sqG)))*step(a+.5,r)*step(.5,mod(floor(r*.5),2.))+.5*eM*(.5+.5*sin(r*.7+sqG)),1.9,rim);
      m=mix(1.+6.*step(.5,mod(floor(r*.5),2.))*step(a+.5,r),3.,rim);
      vec2 cq=abs(aq-(a+R)*.5);float cm=max(cq.x,cq.y),cb=step(cm,1.99),cg=step(cm,.89);
      h=mix(h,(3.2+1.6*eM)*tall+cg*(1.+1.5*eH),cb);m=mix(m,mix(5.,6.,cg),cb);t=40.*cb*(1.-cg);
      vec2 xp=aq-a,inF=step(-w*cs-.001,xp)*step(xp,vec2(L*sn+.01))*step(aq.yx,vec2(a));
      vec2 hv=min((xp*cs+w)/sn,vec2(L*cs+w*sn))*inF;float hfl=max(hv.x,hv.y);
      float fl=step(.05,hfl),ed=fl*step(a-w-.01,min(aq.x,aq.y)),op=step(.75,th);     // the walls (gilt edges on the closed cube)
      h=mix(h,max(hfl,.9)*(1.+.12*eM*(1.-o))*tall+.4+(.5+1.5*eH)*(1.-o)*ed,fl);m=mix(m,mix(3.+2.*op,6.,ed),fl);t=mix(t,mix(floor(max(xp.x,xp.y)*.5),40.,op),fl);
      // inside: a stepped lid, sinking, and the shrine, rising
      float lid=(L-.7+.7*step(a-w-.5,r)+floor(max(a-w-.5-r,0.))*(.55+.5*eM))*(1.-esS(0.,.45,o)),sh2=(1.6+(a-w-r)*1.15+.9*eM*sin(r*1.3+sqG)*o)*esS(.25,1.,o);
      float sw2=step(lid,sh2),inn=1.-step(a-w*cs,r),bo=step(r,1.49);
      h=mix(h,max(lid,max(sh2,1.))*tall+.4+bo*(1.5+2.*eH)*mix(.6,1.,sw2),inn);m=mix(m,mix(3.+3.*sw2*step(.5,fract(r*.5)),6.,bo),inn);t=mix(t,floor(r),inn);
    }
    if(abs(kind-17.)<.5){ // v26 the turning tower: a square terrace and five square tiers stacked on it, each turned against the one below; on every
      // beat they turn a step, odd tiers one way and even tiers the other, and on a new section each tier makes an eighth of a turn of its own, one
      // after another from the foot up. The tiers stretch with the bass, a lit storey climbs with the mids, the gold spire rises with the highs
      float cnt=step(r,R-1.5),s0=(R-1.5)*.68;
#ifdef PHONE
      for(int i=0;i<5;i++){
        float fi=float(i);
        if(l>s0*1.43*(1.-fi*.17))break; // outside this square at any angle, and all smaller ones
        float sg=mod(fi,2.)*2.-1.,ev=gEv+esS(0.,1.,clamp((gEp-fi*.1)/.5,0.,1.));
#else
      for(int i=0;i<5;i++){float fi=float(i),sg=mod(fi,2.)*2.-1.,ev=gEv+esS(0.,1.,clamp((gEp-fi*.1)/.5,0.,1.));
#endif
        float an=sg*(uP1.z*.19635+ev*.7854)+fi*.35+hs*6.2831853,cA=cos(an),sA=sin(an);
        vec2 qr=vec2(cA*q.x+sA*q.y,cA*q.y-sA*q.x);
        cnt+=step(max(abs(qr.x),abs(qr.y)),s0*(1.-fi*.17));}
      float lvT=g2*dot(uP5,step(abs(mod(cnt+floor(hb*4.),4.)-vec4(0.,1.,2.,3.)),vec4(.5)));        // each tier stretches on its own band
      t=cnt;h=(1.2+cnt*3.1+(1.2*eM*sin(cnt*1.3+sqG)+2.2*lvT)*step(1.5,cnt))*tall;m=5.-2.*mod(cnt,2.);
      float spr=step(5.5,cnt)*step(l,1.49);h+=spr*(4.+5.*eH);m=mix(m,6.,spr);
    }
    if(abs(kind-18.)<.5){ // v26 the uphill cascade: round terraces climbing to a basin at the top, four channels of water running over their steps, and
      // the water runs UP: ripples climb the channels and every fall on a riser pours upward (see the shading). Gardens on alternate terraces; the
      // terraces telescope with the bass, the mids speed the water, a gold fountain in the basin leaps with the highs
      float Rc=R-1.,k=floor(max(Rc-l,0.)/2.),kt=floor((Rc-3.6)/2.)+1.,ch=min(aq.x,aq.y),lift=(1.+.3*bass)*tall;
      k=min(k,kt);t=k;float lvK=g2*dot(uP5,step(abs(mod(k,4.)-vec4(0.,1.,2.,3.)),vec4(.5)));
      h=(1.3+k*1.5+1.3*lvK)*lift;m=3.+4.*mod(k,2.);                              // each terrace ring rises on its own band
      float pf=step(Rc,l);h=mix(h,.7,pf);m*=1.-pf;t=mix(t,20.,pf);                // the pool round the foot
      float chn=step(ch,1.59)*(1.-pf)*step(3.,l);h-=.5*lift*chn;m*=1.-chn;t+=20.*chn;  // the four channels
      float bs=step(l,3.59),rc2=step(3.,l),hb2=(1.3+kt*1.5)*lift-.4;                // the basin and its rim
      h=mix(h,hb2+.8*rc2,bs);m=mix(m,3.*rc2,bs);t=mix(t,kt+20.*(1.-rc2),bs);
      float fn=step(l,.99);h=mix(h,hb2+1.+(2.+4.*eH)*tall,fn);m=mix(m,6.,fn);
    }
    if(abs(kind-19.)<.5){ // v26 the court of stairs: sixteen flights in a square court, each climbing one of four ways between parapets, so the stairs run
      // up every which way like a drawing that cannot be built. On a new section the flights rearrange one after another, each tilting round to climb a
      // new way. Flights heave on the bass, parapets rise with the mids, some blocks are towers, a gold obelisk in the middle rises with the highs
      vec2 bq=q+14.,bi=floor(bq/7.),bf=bq-bi*7.;
      float bh=h21(bi+sid*17.),base=(.9+floor(bh*4.)*1.1)*(1.+.4*bass)+2.*g2*dot(uP5,step(abs(floor(fract(bh*5.3)*4.)-vec4(0.,1.,2.,3.)),vec4(.5)));
      float k0=floor(h21(bi+sid+gEv*3.1)*4.),k1=floor(h21(bi+sid+gEv*3.1-3.1)*4.);
      float pb=esS(0.,1.,clamp((gEp-fract(bh*7.3)*.5)/.4,0.,1.));
      vec4 us=floor(vec4(bf,7.-bf));
      float u0=dot(us,step(abs(k0-vec4(0,1,2,3)),vec4(.5))),u1=dot(us,step(abs(k1-vec4(0,1,2,3)),vec4(.5)));
      float bd=min(min(bf.x,bf.y),min(7.-bf.x,7.-bf.y));
      float inC=step(max(aq.x,aq.y),13.99),pp=step(bd,.99),tw=step(.86,bh);
      h=mix(1.2,mix(mix(base+.6+mix(u1,u0,pb)*.9,base+4.6+1.4*eM*step(.5,fract(bh*3.7)),pp),base+8.,tw)*tall,inC);
      m=mix(1.,mix(4.-pp,3.,tw),inC);t=inC*mix(mix(floor(bh*4.),5.,pp),6.,tw);
      float ob=step(l,1.59);h=mix(h,(14.+3.*eH)*tall,ob);m=mix(m,6.,ob);
    }
    if(kind>19.5){ // v26 the nested gates: four square walls one inside the other, each taller than the one round it, every face carrying a great arch with a
      // smaller arch inside it and a smaller one inside that (drawn in the shading), corner towers, a gold obelisk in the middle. The walls rise in
      // turn from the middle out with the bass; the arches light with the mids and the highs
      float sp=(R-2.)*.25,kr=floor(r/sp+.5),dw=abs(r-kr*sp);
      float wl=step(.5,kr)*step(kr,4.5)*step(dw,.75),ct=wl*step(kr*sp-1.25,min(aq.x,aq.y));
      h=mix(1.2,(3.5+(4.-kr)*2.4+1.8*g2*dot(uP5,step(abs(mod(kr+floor(hb*4.),4.)-vec4(0.,1.,2.,3.)),vec4(.5))))*(1.+.35*esB(kr*.18)*g2)*tall+ct*(1.4+.8*eH),wl);
      m=mix(7.-6.*mod(kr,2.),mix(3.,5.,ct),wl);t=wl*mix(30.+kr,kr,ct);
      float ob=step(l,1.59);h=mix(h,(15.+3.*eH)*tall,ob);m=mix(m,6.,ob);
    }
    }
  }
  h=h>0.?min(h,44.):h;
  if(h<gWl){h=gWl;m=0.;}else h=min(h*mix(1.,eDn,esS(1.2,1.3,h)),48.);                      // the tide covers what stands below it; what stands dances from its footing
  return vec4(h,m,t,s);
}
// Tiers. Every tier walks the view ray once per sample and then asks the same cell function for a handful of taps: ES_NSH points up the sun
// line for the cast shadow (spaced S0 + j S1 + j j S2), the four neighbours for edges and ink, and from HD 1 ES_NRF points up the mirror line on
// the canals. The edge samples (ES_AA) only run where the first one found an edge. HD 1 and up add a second, finer architecture on the columns
// (parapets, hipped roofs, finials, shrubs, lamp posts, moored boats) walked as a grid inside each column, and carved stonework.
#if HD>=5
#define ES_M 16.
#define ES_AA 8
#define ES_NSH 20
#define ES_NRF 10
#elif HD>=4
#define ES_M 16.
#define ES_AA 6
#define ES_NSH 18
#define ES_NRF 9
#elif HD>=3
#define ES_M 8.
#define ES_AA 4
#define ES_NSH 16
#define ES_NRF 8
#elif HD>=2
#define ES_M 8.
#define ES_AA 3
#define ES_NSH 14
#define ES_NRF 7
#elif HD>=1
#define ES_M 4.
#define ES_AA 2
#define ES_NSH 12
#define ES_NRF 6
#else
#define ES_M 4.
#define ES_AA 2
#define ES_NSH 8
#define ES_NRF 0
#endif
#if HD>=1
#define ES_S0 .35
#define ES_S1 .55
#define ES_S2 .06
#define ES_IT 280
#else
#define ES_S0 .45
#define ES_S1 .8
#define ES_S2 .08
#define ES_IT 224
#endif
#if HD>=1
#define ES_CR 1.4
// what stands on top of column cd at sub cell s (0..M-1): x height above the column top, y kind (1 stone 2 gold 3 shrub 4 roof 5 lamp 6 hull 7 mast 8 spire)
vec2 esCrown(vec2 c,vec2 s,vec4 cd,vec4 dr,float M,float amp){
  vec2 uv=(s+.5)/M,q=uv-.5,gs=c*M+s;
  float mat=cd.y,ring=max(abs(q.x),abs(q.y))*2.,len=length(q)*2.,hc=h21(c+cd.w*37.),h=0.,k=0.;
  if(mat<.5){ // water: moored boats
    if(hc>.93&&cd.z<19.5){float al=step(.5,fract(hc*91.));vec2 bq=al>.5?q:q.yx;
      if(abs(bq.x)<.44&&abs(bq.y)<.17){h=.14+.1*step(abs(bq.x),.3);k=6.;}
      if(max(abs(bq.x+.05),abs(bq.y))<1.05/M){h=1.15;k=7.;}
    }
  }else if(mat<1.5){ // paving: lamp posts and urns on a street rhythm
    float pk=mod(c.x+floor(cd.w*9.),3.)+mod(c.y,3.);
    if(pk<.5&&ring<2.1/M){h=.85;k=5.;}
    else if(hc>.86&&ring<.45){h=.16+.2*(1.-ring*2.);k=3.;}
  }else if(mat<2.5){ // hipped roofs, stepped; a chimney on some
    h=max(.62*(1.-ring)+.06,0.);k=4.;
    if(hc>.7&&max(abs(q.x-.26),abs(q.y+.22))<1.05/M){h=.9;k=1.;}
  }else if(mat<4.5){ // stone: parapets, merlons along every edge that drops
    vec4 fl=vec4(1.-uv.x,uv.x,1.-uv.y,uv.y);
    float e=min(min(mix(1e3,fl.x,dr.x),mix(1e3,fl.y,dr.y)),min(mix(1e3,fl.z,dr.z),mix(1e3,fl.w,dr.w)));
    if(e<1.02/M||e<.26){float mer=step(1.,mod(floor(gs.x*.5)+floor(gs.y*.5),2.));
      h=e<1.02/M?.22+.3*mer:.2;k=1.;}
    if(mat>3.5)h=max(h,0.);
    if(hc>.9&&len<.5){h=max(h,1.25*(1.-len*1.8)+.1);k=2.;}
  }else if(mat<5.5){ // pillar capitals
    if(ring<.72){h=.2;k=1.;}if(ring<.38){h=.4;k=2.;}
  }else if(mat<6.5){ // gold: a stepped finial, a jewel on top
    h=1.3*max(1.-len*1.5,0.)+.14*step(ring,.86);k=2.;if(len<.16)k=8.;
  }else if(mat<7.5){ // gardens: shrubs of little leaf columns
    float sb=h21(gs+3.3),tuft=smoothstep(.75,.25,len+.3*h21(c+7.));
    h=(.12+.55*sb*sb)*max(tuft,.32);k=3.;
    if(hc>.62&&len<.2){h=max(h,1.15*(1.-len*3.));k=3.;}
  }else{ // needle: a spire with a lantern cap
    h=1.3*max(1.-ring*1.25,0.);k=8.;
  }
  return vec2(h*amp,k);
}
#endif
// a column's own colour: its material, a little salt, and the stone of its district's quarry
vec3 esBase(float mat,float salt,float tier,vec2 hcell){
  // gardens are one curated leaf green with a breath of the canal (a garden mixed with a warm accent went brown)
  vec3 base=mix(cSt,cAA,step(4.5,mat)*step(mat,5.5)*.8);
  base=mix(base,cPv,step(abs(mat-1.),.5));
  base=mix(base,cAB*.7+cSt*.3,step(abs(mat-2.),.5)*.5);
  base=mix(base,cG1*(1.1+.45*uP5.w+.4*uP5.z),step(abs(mat-6.),.5));
  base=mix(base,cWa*.6+cAA*.4,step(abs(mat-8.),.5));
  base=mix(base,vec3(.16,.6,.3)*.78+cWa*.22,step(abs(mat-7.),.5));
  base*=.9+.2*h11(salt*13.+tier*3.);
  // v24 districts: every site is cut from one of four quarries of the palette (accent A, accent B, the two together, or the palette's own
  // stone), so a view always holds several colours that belong together and no one hue floods the frame. The pigment keeps the stone's value.
  vec2 district=floor((hcell+.5)/48.);
  float dye=h21(district+uSeed.zw*23.),role=floor(fract(dye*4.61)*4.);
  vec3 pigment=role<.5?cAA:(role<1.5?cAB:cG2);
  // a yellow or lime accent quarries the canal's blue instead: yellow and lime walls go olive in shade (a mix of the two accents went grey)
  pigment=max(step(.1,min(pigment.r,pigment.g)-pigment.b-.25),step(.45,pigment.g-pigment.b)*step(.4,pigment.r))>.5?cWa*1.25:pigment;
  float tint=(role<2.5?.6+.25*dye:.12)*(1.+.12*sin(tier*.9+dye*TAU))*step(2.5,mat)*step(mat,5.5);
  base=mix(base,pigment*max(dot(base,vec3(.24,.67,.09)),.4)/max(dot(pigment,vec3(.24,.67,.09)),.16),tint);
  return base;
}
void realm(){
  int X0=min(int(uTime),0);
  vec2 s0=scr(),s=s0/uZoom;
  cSt=esUnpack(uM2[0].x);cSh=esUnpack(uM2[0].y);cAA=esUnpack(uM2[0].z);cAB=esUnpack(uM2[1].x);
  cWa=esUnpack(uM2[1].y);cG1=esUnpack(uM2[1].z);cG2=esUnpack(uM2[2].x);cPv=esUnpack(uM2[2].y);
  gBa=vec4(mod(uM1[2].x,4096.),floor(uM1[2].x/4096.),mod(uM1[2].y,4096.),floor(uM1[2].y/4096.))/4095.;gBb=vec4(mod(uM1[2].z,4096.),floor(uM1[2].z/4096.),mod(uM2[2].z,4096.),floor(uM2[2].z/4096.))/4095.;
  float vh=24.,pxW=vh/(uRes.y*uZoom);
  {float mA=uM1[1].y,mB=uM1[1].z,mi=floor(mB/65536.),fig=mod(mi,8.),dr=mod(floor(mi/16.),4.);
   vec3 ua=vec3(mod(mA,256.),mod(floor(mA/256.),256.),floor(mA/65536.))/255.;
   float wA=floor(uM1[0].y/4096.)/4095.*6.2831853;gWd=vec2(cos(wA),sin(wA));gHi=mod(uM1[0].y,4096.)/4095.;
   gCa=fig<.5?vec4(.155,.195,.1,0.):fig<1.5?vec4(.195,-.155,.1,0.):fig<2.5?vec4(0.,0.,1.,0.):fig<3.5?vec4(.5,.5,0.,0.):vec4(0.,0.,.08,.24);
   vec2 ek=fig<1.5?vec2(.06,16.):fig<2.5?vec2(.37,14.):fig<3.5?vec2(.25,15.):vec2(.05,14.);
   gCb=vec4(ek.x,ua.x,ua.y,ek.y);gAmp=ua.z;gSt=(.8+.5*mod(floor(mB/256.),256.)/255.)*(1.+.2*floor(uP2.z)/4000.);gWl=uP1.w;gCh=mod(mB,256.)/255.;
   gPp=esS(.24,.15,pxW);gPx=esS(.66,1.24,uZoom);
   gFz=mod(uM1[0].z,32.);gKk=floor(uM1[0].z/32.)/255.;gHt=fract(gFz)*.8;gHg=mod(floor(gFz)*.5,4.);
   gEv=floor(uP2.w);gEp=fract(uP2.w);}                                          // v26 the events: how many there have been, how far the last has played
  // this frame's height bound for each kind of monument (see esCell: the music can only raise a column so far), for the houses, and the city's ceiling
  float gTop;
  {float mB=max(max(max(uP3.x,uP3.y),max(uP3.z,uP3.w)),max(max(uP4.x,uP4.y),max(uP4.z,uP4.w))),eMx=uP5.y,eHx=uP5.z,mP=max(max(uP5.x,uP5.y),max(uP5.z,uP5.w)),T=(1.+.6*mB)*gSt;
   gT=T;gK0=vec4(4.+7.*eHx,12.+7.*mB+4.*eMx,20.5*T,max((13.5+1.4*eMx)*T+.5,11.+8.*mB));
   gK1=vec4(20.*(1.+.6*eHx)*(1.+.3*mB)+3.,20.*T,26.4*T,max(15.8*T,12.+4.*mB));
   gK2=vec4(17.,14.*(1.+.25*mB)+1.+1.5*eHx,31.*T,11.*(1.+.5*mP)*T);
   gK3=vec4(25.*T+1.+5.*eHx*T,max((7.+4.*eHx)*T,(4.6+2.6*mB)*T)+1.,13.*(1.+.55*mP)*T+5.,30.*T+2.);
   // v26 the casket, the turning tower, the uphill cascade, the court of stairs, the nested gates
   gK4=vec4(max((10.5+2.*eMx)*T+1.3+1.2*eHx,(7.+.9*eMx)*T+1.9+2.*eHx),(19.8+1.2*eMx)*T+4.+5.*eHx,(15.4*(1.+.3*mB)+2.+4.*eHx)*T,max((4.2*(1.+.4*mB)+8.)*T,(14.+3.*eHx)*T))+.3;
   gK5=max((10.7+1.8*mP)*(1.+.35*mB)*T+1.4+.8*eHx,(15.+3.*eHx)*T)+.3;gK4+=vec4(1.5*eMx+1.5*eHx,2.2*mP,1.3*mP*1.3,2.*mP)*T;
   gHF=6.*(1.+1.15*mP)*1.35;
   float dnM=1.+.36*mB+.05*gKk;
   vec4 mk=max(max(max(max(gK0+vec4(29.4*T,0,0,0),gK1),gK2),max(gK3,gK4)),vec4(gK5));gTop=min(max(max(max(mk.x,mk.y),max(mk.z,mk.w)),gHF)*dnM,48.)*1.03+1.8;eSid=vec2(-1e6);}
  float fgK=mod(floor(uM1[1].z/65536.),8.),sgA=fract(uP2.z)/.96,sgC=floor(uM1[1].z/4194304.);
  const vec3 Rv=vec3(.70710678,-.70710678,0.),Uv=vec3(-.40824829,-.40824829,.81649658),Dv=vec3(-.57735027,-.57735027,-.57735027);
  vec3 sunD=normalize(vec3(-.5,.62,.75));
  vec3 acc=vec3(0.);float nS=0.,sh0=1.;
  // the first sample's hit, kept for the one full shading after the sample loop
  vec3 kP=vec3(0.),kN=vec3(0.,0.,1.),kR=vec3(0.);vec4 kH=vec4(0.),kNb=vec4(0.),kF=vec4(0.);vec2 kC=vec2(0.),kSub=vec2(0.);float kKd=0.,kTp=0.;
  for(int ss=X0;ss<ES_AA;ss++){
    float fs=float(ss-X0);
    // the first sample a little to one side, the second to the other (apart across vertical edges and both slopes of the city); more (HD 2+) spread over the pixel
    vec2 jit=fs<1.5?vec2(.2,.32)*(fs*2.-1.):vec2(fract(fs*.7548777)-.5,fract(fs*.5698403)-.5);
    vec2 wp=(s+jit/(uRes.y*uZoom))*vh;
    vec3 ro=vec3(uP2.xy,0.)+Rv*wp.x+Uv*wp.y,rd=Dv;
    ro+=rd*(gTop-ro.z)/rd.z;
    float uf=fract(ro.x-ro.y),aaf=step(min(uf,1.-uf),.5*pxW*1.41421356);   // near a line where column corners stand
    vec3 cp=ro,hitP=ro,roP=ro,w1=vec3(0.,0.,-99.),w2=w1;vec4 hit=vec4(0.);vec2 cell=floor(ro.xy),hcell=cell;
    float ph=0.,sh=1.,tc=0.,gz=-9.,pH=-9.;vec4 fgC=vec4(0.),nbh=vec4(0.);int tj=0,tN=ES_NSH+4;
    vec3 dt=abs(1./max(abs(rd),1e-5)),sgn=sign(rd);
    vec2 nx=(cell+.5+sgn.xy*.5-ro.xy)/rd.xy;
    vec3 nrm=vec3(0,0,1);
#if HD>=1
    float cKind=0.,cTop=0.;vec2 cSub=vec2(0.);vec3 rfl=mix(cWa*1.25+cG2*.1,cG2*.9+cAA*.2,.65);
#endif
#ifdef PHONE
    // Walk first. Keep the original remaining iteration budget for lighting the first sample.
    int left=0;
    for(int i=X0;i<ES_IT;i++){
      float te=min(nx.x,nx.y),zx=cp.z+rd.z*(te-tc);
      {
#else
    for(int i=X0;i<ES_IT;i++){
      float te=min(nx.x,nx.y),zx=cp.z+rd.z*(te-tc),tz=0.;
      vec2 qc=cell;
      if(ph>.5){
        // after the hit, the taps: the sun line, the four neighbours, the mirror line on water
        float fj=float(tj);
        if(tj<ES_NSH){float d=ES_S0+fj*(ES_S1+fj*ES_S2);vec3 pt=hitP+nrm*.03+sunD*d;qc=floor(pt.xy);tz=pt.z;}
        else if(tj<ES_NSH+4){float k=fj-float(ES_NSH);qc=hcell+(k<1.5?vec2(k<.5?1.:-1.,0.):vec2(0.,k<2.5?1.:-1.));}
        else{float d=.7+(fj-float(ES_NSH+4))*1.9;vec3 pt=hitP+vec3(Dv.xy,-Dv.z)*d;qc=floor(pt.xy);tz=pt.z;}
      }else{
#endif
        vec2 walkSite=floor((cell+.5)/48.);
        if(any(notEqual(walkSite,eSid)))esSite(walkSite);
        // above everything this site can hold: jump to where the ray comes down to the site's ceiling, or straight out of the site
        // (positions are taken relative to the current cell: the city's coordinates run to 1e5, where a float has no room for the small offsets)
        vec2 pc=ro.xy-(eSid*48.+24.)+rd.xy*tc;float Bx=eR+1.,inB=step(max(abs(pc.x),abs(pc.y)),Bx),cl=mix(eCeilF,eCeil,inB);
        if(cp.z>cl){
          vec2 ta=(-Bx-pc)/rd.xy,tb=(Bx-pc)/rd.xy,tlo=min(ta,tb),thi=max(ta,tb),te2=(sign(rd.xy)*24.-pc)/rd.xy;
          float tI=max(tlo.x,tlo.y),tO=min(thi.x,thi.y),tBox=inB>.5?tO:(tI<tO&&tI>0.?tI:1e9);
          float tn=tc+min(rd.z<-1e-4?(cp.z-cl)/(-rd.z):1e9,min(tBox,min(te2.x,te2.y))+.002);
          if(tn>te+1e-4){tc=tn;cp.z=ro.z+rd.z*tn;cell+=floor(ro.xy-cell+rd.xy*tn);nx=(cell+.5+sgn.xy*.5-ro.xy)/rd.xy;continue;}
        }
      }
#ifdef PHONE
      // A miss must also clear walkers (1.33), the AA band and the previous-height test.
      // Keep the same floating-point steps, including across skipped columns.
      vec2 q=cell+.5-(eSid+.5)*48.,aq=abs(q);
      float r=max(aq.x,aq.y),bound=eBound;
      if(eKind==4.){
        vec2 nb=floor(q/5.),nq=abs(q-nb*5.-2.5);
        float nh=h21(nb+eSid*3.),rn=max(nq.x,nq.y),st=floor(2.5-rn);
        bound=rn<2.?((6.+nh*nh*14.)*eBound*(.45+st*.27)+st*1.5)*eDn:1.2;
      }
      // Subtract only tiers whose enclosing circles cannot reach this cell.
      if(eKind==17.)bound-=clamp(floor((length(q)/eTurn.x-1.)/.17+5.),0.,5.)*eTurn.y;
      bool street=r>=21.5||(r>=eR&&r<=eR+1.);
      // Inside this inset the next step stays under the same ceiling. It descends at most
      // one unit, so a hit there necessarily clears the skipped top by more than .05.
      bool clearTop=r>2.&&r<eR-.75&&zx<=eCeil&&zx>max(bound,gWl)+1.6;
      if(pxW<1.&&(clearTop||(street&&zx>max(gWl,.5)+1.5))){
        // At a street the next step can change sites or jump. Retain its exact previous height.
        pH=street?max(gWl,r>21.5&&min(aq.x,aq.y)<2.2?.5:(r>=21.5?-1.2:.25)):-9.;
        cp.z=zx;tc=te;
        if(nx.x<nx.y){cell.x+=sgn.x;nx.x+=dt.x;}else{cell.y+=sgn.y;nx.y+=dt.y;}
        continue;
      }
      vec4 cd=esCell(cell,eSid);
#else
      vec4 cd=esCell(qc);
      if(ph>.5){
        float fj=float(tj);
        if(tj<ES_NSH){if(cd.x>tz){sh=fj*.55/float(ES_NSH);tj=ES_NSH-1;}}                  // in shadow; a far blocker leaves a lighter one
        else if(tj<ES_NSH+4)nbh+=cd.x*step(abs(fj-float(ES_NSH)-vec4(0,1,2,3)),vec4(.5));
#if HD>=1
        else if(cd.x>tz){                                                                  // the city, upside down in the canal
          float rm=cd.y,rwu=fract(floor(tz*.5)*.37+qc.x*.31+qc.y*.17);
          vec3 rb=mix(cSt,cAA,step(4.5,rm)*step(rm,5.5)*.8);
          rb=mix(rb,cG1*1.1,step(abs(rm-6.),.5));rb=mix(rb,cAB*.7+cSt*.3,step(abs(rm-2.),.5)*.6);rb=mix(rb,vec3(.16,.6,.3)*.78+cWa*.22,step(abs(rm-7.),.5));
          rfl=mix(rb*.8,rb*.4+mix(cG1,cG2,rwu)*(.7+.9*uP5.y),step(.55,fract(tz*.5))*step(.4,rwu)*step(3.,cd.x));tj=tN-1;
        }
#endif
        tj++;if(tj>=tN)break;
        continue;
      }
#endif
      // the people of the city: tiny walkers on every third row and column of paving, flagstone and stair. Here the view ray only notes the last two
      // walkable tops it skims (a walker can only be seen over a top the ray leaves less than a walker's height above); they are looked at after the walk
      if(step(cd.x+1.33,zx)+step(1.9,abs(cd.y-2.5))+step(abs(cd.y-2.),.5)<.5){w2=w1;w1=vec3(cell,cd.x);}
#if HD>=1
      if(cp.z>cd.x&&zx<cd.x+ES_CR&&cd.x>-1.45){
        float t0=tc;if(cp.z>cd.x+ES_CR)t0=tc+(cd.x+ES_CR-cp.z)/rd.z;
        vec4 drq=vec4(0.);
        if(cd.y>2.5 && cd.y<4.5){
          vec4 nbq=vec4(0.);
          for(int k=X0;k<4;k++){float fk=float(k-X0);vec2 o=fk<1.5?vec2(fk<.5?1.:-1.,0.):vec2(0.,fk<2.5?1.:-1.);nbq+=esCell(cell+o).x*step(abs(fk-vec4(0,1,2,3)),vec4(.5));}
          drq=step(nbq+.35,vec4(cd.x));
        }
        float M=ES_M,amp=esS(.9,2.6,1./(M*pxW));
        vec3 e0=ro+rd*t0;vec2 si=clamp(floor((e0.xy-cell)*M),vec2(0.),vec2(M-1.));
        vec2 idn=abs(1./rd.xy)/M,nb2=((si+.5+sgn.xy*.5)/M+cell-ro.xy)/rd.xy;
        float tq=t0,lastX=step(abs(tc-(nx.x-dt.x)),abs(tc-(nx.y-dt.y))),hitC=0.,topC=0.,kC=0.;vec3 nC=vec3(0.,0.,1.);
        for(int m=X0;m<int(2.*M)+2;m++){
          vec2 cw=esCrown(cell,si,cd,drq,M,amp);
          float tn=min(min(nb2.x,nb2.y),te),zex=ro.z+rd.z*tn,top=cd.x+cw.x;
          if(cw.x>.003&&zex<top){
            float zen=ro.z+rd.z*tq;
            if(zen>top){tq+=(top-zen)/rd.z;nC=vec3(0.,0.,1.);}else nC=lastX>.5?vec3(1.,0.,0.):vec3(0.,1.,0.);
            topC=top;kC=cw.y;hitC=1.;break;
          }
          if(tn>=te-1e-5)break;
          if(nb2.x<nb2.y){si.x+=sgn.x;tq=nb2.x;nb2.x+=idn.x;lastX=1.;}else{si.y+=sgn.y;tq=nb2.y;nb2.y+=idn.y;lastX=0.;}
          if(si.x<0.||si.y<0.||si.x>M-.5||si.y>M-.5)break;
        }
        if(hitC>.5){
          hitP=ro+rd*tq;nrm=nC;hit=cd;hcell=cell;cKind=kC;cTop=topC;cSub=si;ph=1.;aaf=1.;
          tj=0;if(ss>X0){sh=sh0;break;}
          continue;
        }
      }
#endif
      if(zx<cd.x){
        float tp=tc;
        if(cp.z>cd.x){tp=tc+(cd.x-cp.z)/rd.z;nrm=vec3(0,0,1);aaf=max(aaf,step(abs(tp-tc)*.8165,.6*pxW)*step(pH,cd.x-.05));}
        else{nrm=abs(tc-(nx.x-dt.x))<abs(tc-(nx.y-dt.y))?vec3(1,0,0):vec3(0,1,0);aaf=max(aaf,step((cd.x-cp.z)*.8165,.6*pxW));}
        hitP=ro+rd*tp;hit=cd;hcell=cell;ph=1.;aaf=max(aaf,step(cd.x+.05,gz));              // an edge sample only where a top we skimmed stands over this one
#ifdef PHONE
        left=ES_IT-i-1;break;
#else
        tj=0;if(ss>X0){sh=sh0;break;}                                                        // an edge sample takes the first one's shadow and no taps
#endif
#if HD>=1
        if(cd.y<.5&&nrm.z>.5)tN=ES_NSH+4+ES_NRF;
#endif
        continue;
      }
      if(max(zx-cd.x,0.)*.8165<.6*pxW)gz=max(gz,cd.x);
      pH=cd.x;cp.z=zx;tc=te;
      if(nx.x<nx.y){cell.x+=sgn.x;nx.x+=dt.x;}else{cell.y+=sgn.y;nx.y+=dt.y;}
#ifdef PHONE
    }
    // Same eight sun taps and four neighbours, in order. Edge samples reuse the first shadow.
    if(ss==X0){
      for(int j=X0;j<ES_NSH+4;j++){
        if(left<=0)break;
        left--;
        float fj=float(j),tz=0.;vec2 qc;
        if(j<ES_NSH){
          float d=ES_S0+fj*(ES_S1+fj*ES_S2);
          vec3 pt=hitP+nrm*.03+sunD*d;qc=floor(pt.xy);tz=pt.z;
        }else{
          float k=fj-float(ES_NSH);
          qc=hcell+(k<1.5?vec2(k<.5?1.:-1.,0.):vec2(0.,k<2.5?1.:-1.));
        }
        vec2 sid=floor((qc+.5)/48.);
        if(any(notEqual(sid,eSid)))esSite(sid);
        // Keep the material live here too. On Vulkan a height-only esCell compiles
        // differently from the view walk and changes pixels. Water is already at least gWl.
        vec4 tap=esCell(qc,sid);
        float hh=tap.y==0.?max(gWl,tap.x):tap.x;
        if(j<ES_NSH){
          if(hh>tz){sh=fj*.55/float(ES_NSH);j=ES_NSH-1;}
        }else nbh+=hh*step(abs(fj-float(ES_NSH)-vec4(0,1,2,3)),vec4(.5));
      }
    }else sh=sh0;
#else
    }
#endif
    // v21 the walker the ray noted: is one standing on either of the two tops just now (the nearer top first)? It stands in the plane through its own spot
    // that faces the view. Walkers take one short step on every beat; on a drop they stop and jump with their arms up. Every second one only comes out
    // when you push in, and they all shrink away when the view is far out
    vec4 wq=vec4(0.);
    for(int k=X0;k<2;k++){
      vec3 wc=k==X0?w2:w1;vec2 lm=mod(wc.xy,3.);float ax=step(.5,lm.y),lh=h11(mix(wc.y,wc.x,ax)*.731+ax*5.3+.17);
      float vs=step(.22,fract(lh*13.7))*(step(.5,lh)*2.-1.)*(.14+.2*fract(lh*29.1)),sp=3.+floor(fract(lh*7.3)*5.);   // some rows stand and watch
      float fq=(mix(wc.x,wc.y,ax)+.5-floor(lh*97.)-vs*uP1.z)/sp,f=fract(fq)*sp;
      if(wc.z>-50.&&wq.w<.5&&min(lm.x,lm.y)<.5&&f<1.){w1=wc;wq=vec4(ax,f,floor(fq),1.+lh);}
    }
    if(wq.w>.5&&gPp>.02){
      float ax=wq.x,wi=wq.z,wh=h21(vec2(wi,mix(w1.y,w1.x,ax)+ax*77.)),s2=gPp*mix(1.,gPx,mod(wi,2.))*step(.22,fract(wh*17.3))*(1.37+.48*wh)+1e-4;
      float mv=sin(3.14159*fract(uP1.z))*step(.22,fract((wq.w-1.)*13.7));
      vec2 fo=w1.xy+.5+(.5-wq.y)*vec2(1.-ax,ax)+(fract(wh*31.7)-.5)*.56*vec2(ax,1.-ax)-roP.xy;
      vec2 w=vec2(-dot(fo,Rv.xy),roP.z+Dv.z*dot(fo,vec2(1.))/(Dv.x+Dv.y)-w1.z)/s2;
      w.y-=gCh*abs(sin(3.14159*uBeat+wh*.6))*(.1+.14*wh)+.025*mv;
      float lg=mod(floor(uP1.z+.5)+wi,2.)*2.-1.,ar=abs(w.x);
      float l1=max(abs(w.x+.024+.03*mv)-.016,abs(w.y-.055-.02*mv*max(lg,0.))-.055);
      float l2=max(abs(w.x-.024-.03*mv)-.016,abs(w.y-.055-.02*mv*max(-lg,0.))-.055);
      float rb=max(ar-mix(.072,.04,clamp((w.y-.09)/.2,0.,1.)),abs(w.y-.19)-.1);
      float hd=length(w-vec2(0.,.335))-.048;
      float ht=max(ar-(.455-w.y)*.6,.36-w.y)+step(wh,.55);
      // Walkers swing their sleeves, then lift both hands together on the cheer.
      vec2 pa=vec2(ar,w.y)-vec2(.048,.255);
      vec2 ba=mix(vec2(.034+.029*mv,-.097+.027*lg*sign(w.x)),vec2(.075,.15),esS(.06,.48,gCh));
      float am=length(pa-ba*clamp(dot(pa,ba)/dot(ba,ba),0.,1.))-.018;
      float dd=min(min(min(l1,l2),min(rb,hd)),min(ht,am)),lw=max(.014,1.15*pxW/s2),on=step(dd,lw)*step(.06,s2);
      aaf=max(aaf,step(dd,lw+1.5*pxW/s2));
      vec3 rc=mix(mix(cAA,cAB,step(.25,wh)),mix(cG2,cG1*1.15,step(.75,wh)),step(.5,wh))*1.2;
      vec3 kc=mix(cSh*.5+rc*.25,rc*(1.-.45*step(abs(w.y-.17),.014)),step(min(rb,am),0.));
      kc=mix(kc,cG1*1.25,step(ht,0.));kc=mix(kc,cG1*1.2+cAA*.1,step(hd,0.));kc=mix(kc,cSh*.22,step(0.,dd));
      float sash=esS(lw+.011,.011,abs(w.y-.21-.37*w.x))*step(rb,0.);
      kc=mix(kc,mix(cG2,cAB,.32),sash*.8);
      fgC=vec4(kc*(1.+.35*uM1[0].x),on);
    }
    if(ss==X0){kP=hitP;kN=nrm;kH=hit;kNb=nbh;kF=fgC;kC=hcell;sh0=sh;
#if HD>=1
      kKd=cKind;kTp=cTop;kSub=cSub;kR=rfl;
#endif
    }else{
      // an edge sample is only there to smooth the edge: its surface in its plain colour and tone (the full shading costs more than the walk)
      vec3 cq=esBase(hit.y,hit.w,hit.z,hcell);
      cq=mix(cq,cWa*1.2,step(hit.y,.5));cq=nrm.z>.5?cq*1.06:mix(cq*(nrm.x>.5?.5:.72),cSh*(nrm.x>.5?.62:.85),nrm.x>.5?.3:.12);
      cq=mix(cq*.55+cSh*.4,cq,sh);acc+=mix(cq,fgC.rgb,fgC.a);nS+=1.;
    }
#if HD<1
    if(uDetail<.8)break;                                         // Auto under load (detail eased down): one sample
#endif
    if(aaf<.5)break;
  }
  // the one full shading, of the first sample's hit
  {vec3 hitP=kP,nrm=kN;vec4 hit=kH,nbh=kNb,fgC=kF;vec2 hcell=kC;float sh=sh0;
#if HD>=1
  float cKind=kKd,cTop=kTp;vec2 cSub=kSub;vec3 rfl=kR;
#endif
    vec3 p=hitP,n=nrm;float mat=hit.y,tier=hit.z,salt=hit.w,top=n.z,H=hit.x,fx=n.x;
    vec2 fc=fract(p.xy);float zd=H-p.z,bp=pxW;
    vec3 base=esBase(mat,salt,tier,hcell);
    vec3 c=base;
#if HD>=1
    if(cKind>.5){
      float M=ES_M,k=cKind,tsalt=h21(hcell+cSub*.13+3.1);
      vec3 cb=cSt;
      if(k<1.5)cb=mix(cSt,cAA,.15+.2*tsalt);
      else if(k<2.5)cb=cG1*1.1;
      else if(k<3.5){cb=vec3(.16,.6,.3)*.8+cWa*.2;cb*=.72+.5*tsalt;}
      else if(k<4.5)cb=mix(cAA,cAB,.25+.5*fract(salt*7.));
      else if(k<5.5)cb=cSh*.5+cSt*.15;
      else if(k<6.5)cb=mix(cAB,cAA,step(.5,fract(salt*9.)));
      else if(k<7.5)cb=cSh*.4+cG1*.15;
      else cb=cG2*1.1;
      c=cb*(top>.5?1.08:(fx>.5?.66:.9));
      vec2 fq=fract(p.xy*M);
      float de=top>.5?min(min(fq.x,1.-fq.x),min(fq.y,1.-fq.y))/M:min(min(fract(fx>.5?p.y*M:p.x*M),1.-fract(fx>.5?p.y*M:p.x*M))/M,max(cTop-p.z,0.));
      if(k>2.5&&k<3.5&&top>.5&&tsalt>.8)c=mix(cG1,cG2,fract(tsalt*7.))*(1.2+1.6*uP5.z);          // blossoms open on the highs
      if(k>4.5&&k<5.5&&cTop-p.z<.2)c=cG1*(1.1+1.5*uP5.z+.8*uP5.w);             // lanterns
      if(k>7.5)c=mix(cG2,cG1,.4)*(1.05+1.3*uP5.z);
      c=mix(c,c*.25+cSh*.28,esS(1.25*bp+.02,.4*bp,de));                                        // crisp ink round every small block
    }else{
#endif
    if(top>.5){
      c*=1.06;
      vec4 fl=vec4(1.-fc.x,fc.x,1.-fc.y,fc.y); // dist to each side
      vec4 dr=step(nbh,vec4(H-.05));
      float drop=min(min(mix(1e3,fl.x,dr.x),mix(1e3,fl.y,dr.y)),min(mix(1e3,fl.z,dr.z),mix(1e3,fl.w,dr.w)));
      vec4 cav=step(vec4(H+.05),nbh);float near=min(min(mix(1e3,fl.x,cav.x),mix(1e3,fl.y,cav.y)),min(mix(1e3,fl.z,cav.z),mix(1e3,fl.w,cav.w)));
      vec2 tl=floor(p.xy);float flip=floor(gFz)+step(.5,fract(h21(tl+salt)*5.));
      // v20 tessellation lookups for paving and flagstones, done here once for both (one copy of the routine keeps the D3D compile down)
      float ts=floor(fract(salt*5.7+.31)*4.),tsc=mat<1.5?.5:1.;vec2 tz=vec2(0.),t2=vec2(1.,1.);
#if HD>=1
      const float e2=0.;
#else
      float e2=esS(.053,.021,bp)*smoothstep(.45,2.24,uDetail);
#endif
      if(mat>.5&&mat<4.5&&abs(mat-2.)>.5){
        for(int k=X0;k<2;k++){float fk=float(k-X0);if(fk>.5&&e2<.01)break;if(fk<.5&&ts<.5)continue;
          vec2 rz=esTess(p.xy,fk<.5?ts:mod(ts,3.)+1.,fk<.5?tsc:4.*tsc);if(fk<.5)tz=rz;else t2=rz;}
      }
      if(mat<.5){ // water
        float wv=.5+.5*sin(p.x*2.2+p.y*1.7+uP1.y*3.)*sin(p.y*2.9-uP1.y*2.);
        c=mix(cWa,cWa*1.5+cG2*.2,wv);c+=cG2*esS(.7,1.,fract(p.x*.7+p.y*.5+uP1.x*.5))*(uP5.z+uP5.w)*.7;
        c+=cG2*uO1.x*.5*esS(.14,0.,abs(fract(length(fract(p.xy/6.)-.5)*3.-uP1.z*.5)-.5));      // v21 rings open on the water with the sub
        c=mix(c,cWa*1.7+cG2*.3,.5*max(gBa.x,gBa.y)*(.55+.45*wv));                                 // and the whole canal swells brighter with the low end
        if(tier>19.5){ // v26 the uphill cascade: crests of foam run in toward the top, over every step (the mids speed them)
          float lq=length(p.xy-(floor((hcell+.5)/48.)+.5)*48.),fw=fract(lq*.42+uP1.y*1.4+.15*sin(p.x*1.7+p.y*1.3));
          c=mix(c*.8,cWa*1.45+cG2*.45,esS(.3+bp,0.,fw)*esS(0.,.06+bp,fw));c=mix(c,c*.45+cSh*.2,esS(.06+bp,0.,abs(fw-.62))*.6);}
#if HD>=1
        c=mix(c,rfl*.7+cWa*.45,.5);                                  // the city, upside down in the canal
        {float rq=abs(fract(p.x*3.3+p.y*2.7+.7*sin(p.y*2.1+uP1.y*2.)-uP1.y*.5)-.5);c=mix(c,mix(cWa*.7,cG2*.9,.3),esS(.07+bp,.03,rq)*.32*esS(.05,.1,1.-bp*5.));}
#endif
      }else if(mat<1.5){ // paving: rosettes and tile rings
        if(ts>.5){ // v20 tessellated plazas; the tones turn one step on every snare
          float lw=max(.035,1.1*bp),tn=mod(tz.x+floor(gFz),3.),tp=mod(tn+1.,3.),tf=esS(.3,.14,bp);
          vec3 tA=mix(c,cAB,.5)*.9,tB=mix(c,cG1,.6)*(1.+.7*gHi+1.1*uP5.w+.9*uP5.z);
          c=mix(c,mix(tp<.5?c:(tp<1.5?tA:tB),tn<.5?c:(tn<1.5?tA:tB),esS(0.,.4,gHt)),tf);
          c=mix(c,c*.35+cSh*.3,esS(lw+bp,lw*.4,tz.y)*tf);
        }else{
        vec2 g=abs(fract(p.xy*.5)-.5)*2.;c*=.95;float rg=max(g.x,g.y);
        c=mix(c,cAB*.7+c*.5,esS(.08+bp,.08,abs(rg-.7))*mod(tl.x+tl.y,2.));
        float rs=length(fract(p.xy*.5)-.5);c=mix(c,cG1,esS(.14+bp,.14,abs(rs-.3))*.5);
        }
        // v20 pushed in, every slab carries a second, four times finer tessellation cut into it (a different one from the slab's own)
        {if(e2>.01){float l2=max(.008,.9*bp);
          c*=1.+.07*(t2.x-1.)*e2;c=mix(c,c*.6+cSh*.14,esS(l2+bp,l2*.4,t2.y)*e2*.7);}}
#if HD>=1
        { // v19: inlaid paving: fine keyed tiles inside each slab, an eight-petal rosette in each ring
          float Tn=ES_M,lw=max(.012,.7*bp);vec2 fq=abs(fract(p.xy*Tn)-.5);float tf=esS(2.5,5.,1./(Tn*bp));
          float tg=max(fq.x,fq.y);c=mix(c,c*.72+cSh*.14,esS(.5-(lw*Tn),.48-.3*lw*Tn,tg)*tf*.55);
          vec2 cq=fract(p.xy*.5)-.5;float ra=atan(cq.y,cq.x),pet=.3+.07*cos(ra*8.),dp=abs(length(cq)-pet);
          c=mix(c,mix(cAA,cAB,mod(tl.x+tl.y,2.)),esS(lw*1.4+bp,lw*.6,dp)*.7*tf);
        }
#endif
      }else if(mat<2.5){ // roof tiles (in accent A, or accent B when A is a mustard yellow: a whole quarter of roofs in it read as one flat hue)
        vec3 rfc=step(.1,min(cAA.r,cAA.g)-cAA.b-.25)>.5?cAB:cAA;c=mix(c,rfc*.9,.5);float rt=esS(.45,.5,fract(p.x*3.));c*=.86+.2*rt;
      }else if(mat<4.5){ // stone top: flagstones, inlays that flip on the snare
        if(ts>.5){ // v20 tessellated flagstones: tumbling blocks, star hexagons or basketweave, by site; the tones turn one step on every snare
          float lw=max(.03,1.1*bp),tn=mod(tz.x+floor(gFz)+tier,3.),tp=mod(tn+1.,3.),tf=esS(.22,.1,bp);
          vec3 tA=c*.62+cSh*.12,tB=mix(cAA,cAB,mod(tier,2.))*(1.+.8*gHi+1.1*uP5.w+.9*uP5.z);
          c=mix(c,mix(tp<.5?c*1.06:(tp<1.5?tA:tB),tn<.5?c*1.06:(tn<1.5?tA:tB),esS(0.,.4,gHt)),tf);
          c=mix(c,c*.3+cSh*.3,esS(lw+bp,lw*.4,tz.y)*tf);
        }else{
        vec2 f2=abs(fract(p.xy)-.5);float g2=max(f2.x,f2.y),dia=f2.x+f2.y;
        c*=.86+.18*esS(.5-bp*1.5,.44,g2);
        float pick=mod(tl.x+tl.y+tier,2.);
        float inl=esS(.3+bp,.3,dia)*pick;
        c=mix(c,mix(cAA,cAB,mod(flip,2.))*(1.+.8*gHi+1.1*uP5.w+.9*uP5.z),inl*.9);
        c=mix(c,cG1,esS(.05+bp,.05,abs(dia-.42))*.7);
        }
        // v20 pushed in, every slab carries a second, four times finer tessellation cut into it (a different one from the slab's own)
        {if(e2>.01){float l2=max(.008,.9*bp);
          c*=1.+.07*(t2.x-1.)*e2;c=mix(c,c*.6+cSh*.14,esS(l2+bp,l2*.4,t2.y)*e2*.7);}}
#if HD>=1
        { // v19: carved flagstones: a quatrefoil cut into each slab, coloured ink at limited coverage, a second octave of key lines from Cinema
          vec2 cq=fract(p.xy)-.5;float ra=atan(cq.y,cq.x),qf=.26+.05*cos(ra*4.),dq=abs(length(cq)-qf),lw=max(.011,.65*bp);
          c=mix(c,mix(cG2,cG1,mod(tl.y+tier,2.))*.95,esS(lw+bp,lw*.5,dq)*.75*esS(2.,5.,.25/bp));
#if HD>=2
          float Kf=ES_M*2.;vec2 kk=abs(fract(p.xy*Kf)-.5);float lm=(mod(floor(p.x*Kf)+floor(p.y*Kf),2.)>.5?kk.x:kk.y)-.35;c=mix(c,c*.7+cSh*.18,esS(.05,-.05,abs(lm))*.45*esS(3.,6.,1./(Kf*bp)));
#endif
        }
#endif
      }else if(mat<5.5){c=mix(c,cG1,.35);
        if(tier>39.5){ // v26 the casket's painted inner faces (and its corner cubes): accent diamonds, inked, a gold stud in each that flares with the kick
          vec2 dq=abs(fract(p.xy*.5)-.5);float dd=dq.x+dq.y,dr=length(fract(p.xy*.5)-.5);
          c=mix(c,mix(cAB,cAA,.3)*1.05,esS(.33+bp,.31,dd));c=mix(c,c*.3+cSh*.3,esS(.05+bp,0.,abs(dd-.5))+esS(.04+bp,0.,abs(dd-.32))*.7);
          c=mix(c,cG1*(1.15+uM1[0].x),esS(.1+bp,.08,dr));}}
      else if(mat<6.5){ // gold shrine top: concentric rings pulsing with the kick
        float rr=length(fc-.5);c=mix(c,cG2*1.3,esS(.2+bp,.2,abs(fract(rr*4.-uP1.x*1.2)-.5))*(.3+uM1[0].x));
      }else if(mat<7.5){ // garden leaves
        vec2 lq=fract(p.xy*3.)-.5;float lh=h21(floor(p.xy*3.)),ld=length(lq-(vec2(lh,fract(lh*7.))-.5)*.5);
        c*=.72+.5*esS(.42,.1,ld);c=mix(c,mix(cG1,cG2,fract(lh*3.))*1.3,esS(.13+bp,.1,ld)*step(.72,fract(lh*5.))*(.35+1.2*uP5.z));
      }else{ // needle cap: lantern
        c=cG1*(1.05+1.3*uP5.z+.7*uP5.w);                             // w3 no white in the lantern: the gold, hotter
      }
      // stair treads: a chaser that climbs a flight a beat
      if(abs(mat-4.)<.5){float tq=fract(p.x+p.y);c*=.72+.28*esS(.5-bp,.5+bp,tq);float ch=fract(H/3.5-uP1.z*.25);c+=cG2*.8*esS(.2,0.,ch)*(.4+uM1[0].x);}
      c*=1.+(.3+1.3*uP5.w+.6*uP5.z+.6*uM1[0].x)*esS(.25,0.,drop);                 // bright rim; it glows with the air band
      c=mix(c,c*.2+cSh*.3,esS(1.4*bp+.03,.015,drop));   // ink at the drop
      c*=mix(.62,1.,esS(.0,.45,near));           // contact shade under taller neighbours
    }else{
      float wu=fx>.5?p.y:p.x,cu=fract(wu),nb=fx>.5?nbh.x:nbh.z;
      float lft=fx>.5?nbh.w:nbh.y,rgh=fx>.5?nbh.z:nbh.x;
      c=mix(base*(fx>.5?.56:.78),cSh*(fx>.5?.62:.85),fx>.5?.3:.12);c=max(mix(vec3(dot(c,vec3(.299,.587,.114))),c,1.3),0.);   // v24 the faces step down into the realm's shadow hue, not into grey (dark gold went olive)   // v23 the three faces apart in tone (was .68/.92), walls a touch richer
      if(abs(mat-6.)<.5){
        float rb=abs(fract(wu*2.)-.5),lz=fract(p.z*.34),rib=floor(wu*2.);float glv=esBand(mod(rib,8.));
        c*=.82+.42*esS(.08+bp,.32,rb);
        c=mix(c,c*.45+cSh*.3,esS(.09+bp,.09,abs(lz-.5))*.8);c=mix(c,cAA*1.1,esS(.05+bp,.05,abs(lz-.62)));
        c+=mix(cG2,cG1,.5)*esS(H*glv+.4,H*glv-.4,p.z)*esS(.32,.12,rb)*(.55+.9*glv);
        {float eg=esS(.07,.03,bp),lzg=abs(fract(wu*2.)-.5)*2.4+abs(fract(p.z*.68+.16)-.5)*1.5,lg2=max(.03,1.6*bp);
         c=mix(c,mix(cAA,cAB,mod(rib+floor(p.z*.68+.16),2.))*(1.+.9*glv),esS(.5,.5-lg2,lzg)*eg*.85);c=mix(c,c*.4+cSh*.3,esS(lg2,lg2*.3,abs(lzg-.5))*eg*.8);}}
      float zb=p.z-nb,cr=fract(p.z);
      float cas=step(mat,.5)*step(19.5,tier);
      if(cas>.5){ // v26 the uphill cascade: every riser is a fall pouring UP, streaks climbing the face
        float fu=fract(p.z*1.1-uP1.y*1.6+.45*h11(floor(wu*3.)));
        c=mix(cWa*(fx>.5?.62:.85),cWa*1.5+cG2*.4,esS(.0,.25,fu)*esS(.55,.3,fu));c=mix(c,c*.5+cSh*.2,esS(.05+bp,0.,abs(fract(wu*3.)-.5)-.4)*.5);}
      c*=.92+.1*esS(.04,.09,cr);
      float by=floor(p.z*.5),bu=fract(wu*.5)*2.-1.,bvf=fract(p.z*.5)*2.-1.;
      float wmask=step(abs(mat-3.),.5)+step(abs(mat-4.),.5)+step(abs(mat-5.),.5)+step(abs(mat-2.),.5)+step(abs(mat-8.),.5)+step(abs(mat-7.),.5);
      vec2 wq=vec2(bu,bvf+.1);
      float arch=max(abs(wq.x)-.46,wq.y-.2),ad=wq.y>.2?length(wq-vec2(0.,.2))-.46:arch;
      float wid=floor(wu*.5)*3.1+by*7.7+salt,bt=h11(floor(wu*.5)*2.3+by*1.7+salt*5.);
      // the wall is an equalizer: each window bay belongs to a band, lit up to that band's level by height
      float band=mod(floor(wu*.5)+tier,8.),lv=esBand(band);
      float rel=clamp(p.z/max(H,.1),0.,1.),eq=esS(rel-.06,rel+.06,lv);
      if(abs(fgK-3.)<.5)eq=step(.5,fract((floor(wu*.5)+by+floor(uP1.z+.5))*.5))*(.3+.7*max(uM1[0].x,gHi));        // v21 call and answer: half the bays on one beat, half on the next
      else if(fgK>1.5&&fgK<4.5)eq=step(abs(fract((by+band)*.25-uP1.z*.25)-.5),.13)*(.35+.65*lv);                     // a lit storey that climbs one floor a beat
      float lit=eq*step(.2,h11(wid))+.25*uM1[0].x+1.1*step(.8,h11(wid*1.37+floor(uM1[1].x)*.713))*(1.-fract(uM1[1].x));
      vec3 wc=mix(cSh*.3,mix(cG1,cG2,fract(salt*7.+band*.13))*(1.2+1.6*lit),lit);
      float wmf=wmask*esS(.8,1.8,zd);
      float win=step(bt,.45),glyp=step(.45,bt)*step(bt,.72),pil=step(.72,bt);
      // v23 the opening is dark at every loudness and the music lights an inset pane only: a dark reveal round every window keeps the wall's ink
      // in loud passages (the pane used to fill the whole arch, and the arches were most of the frame's ink)
      c=mix(c,cSh*.3,wmf*win*esS(bp,-bp,ad));c=mix(c,wc,wmf*win*esS(bp,-bp,ad+.11));
      c=mix(c,c*.35+cSh*.3,wmf*win*esS(.09,.0,abs(ad))); // frame
      // carved glyph panel: lights with the band of its bay
      vec2 gc=vec2(fract(wu*.5)*4.,fract(p.z*.5)*4.);vec2 gi=floor(gc);float gon=step(.5,h21(gi+by*3.+floor(wu*.5)*11.+salt));
      float pm=glyp*wmf*esS(.5,.42,max(abs(wq.x),abs(bvf)));
      c=mix(c,mix(c*.5+cSh*.2,mix(cAA,cG1,lit)*(1.+lit*1.3),gon),pm);
      // pilaster with a capital
      float ppm=pil*wmf,px0=abs(bu);c=mix(c,c*1.18,ppm*esS(.34+bp,.32,px0));c=mix(c,c*.55,ppm*esS(.04+bp,.04,abs(px0-.34)));
      c=mix(c,cG1*.9,ppm*esS(.34,.3,px0)*esS(.7,.85,bvf));
      // frieze band under the eave with glyph bits, its colour flips on the snare
      float fz=esS(1.42+bp,1.4,zd)*esS(.45-bp,.45,zd);
      { // v19: engraved masonry on every plain wall (v20: at every tier): running-bond courses and a per-stone tone, coloured ink, never lighter than the stone
        float stn=wmf*(1.-win)*(1.-step(.01,pm))*(1.-step(abs(mat-6.),.5));
        float ivyW=step(abs(mat-7.),.5);stn=max(stn,ivyW*esS(.8,1.8,zd));
        float Co=2.*ES_M,bf=esS(2.5,5.5,1./(Co*bp));
        if(bf>.01||ivyW>.5){
        float rowB=floor(p.z*Co),offB=.5*mod(rowB,2.),uB=wu*Co*.5+offB;
        vec2 fB=vec2(fract(uB),fract(p.z*Co));
        float dB=min(min(fB.x,1.-fB.x)*2.,min(fB.y,1.-fB.y))/Co,lw=max(.008,.6*bp),tn=h21(vec2(floor(uB),rowB)+salt*3.);
        c=mix(c,c*(.76+.5*tn),stn*bf);c=mix(c,mix(cAB,cAA,fract(tn*7.))*.8,step(.9,tn)*.5*stn*bf);
        c=mix(c,c*.42+cSh*.1,stn*bf*esS(lw+.6*bp,lw*.3,dB)*.8);
        if(ivyW>.5){ // ivy hangs down the garden walls, leaf by leaf, blossoms on the highs
          float Lv=ES_M*1.5;vec2 lg=vec2(wu,p.z)*Lv,li=floor(lg),lf=fract(lg)-.5;float lh=h21(li+salt*5.);
          float reach=2.+7.*h21(vec2(floor(wu*Lv/3.),salt+1.)),hang=esS(1.,.55,zd/reach),ld=length(lf-(vec2(lh,fract(lh*7.))-.5)*.42);
          vec3 lc=(vec3(.16,.6,.3)*.8+cWa*.2)*(.6+.7*lh);lc=mix(lc,mix(cG1,cG2,fract(lh*3.))*(1.1+1.4*uP5.z),step(.88,lh)*.85);
          c=mix(c,lc*(fx>.5?.76:1.),esS(.48,.26,ld)*esS(2.,4.,1./(Lv*bp))*hang);
        }
        }
#if HD>=2
        // tracery in every lit window: mullions, a transom, a rose in the arch head; dark bars over the light
        float inw=wmf*win*esS(bp,-bp,ad),mu=min(min(abs(wq.x),abs(abs(wq.x)-.23)),abs(wq.y+.25)),rs2=abs(length(wq-vec2(0.,.24))-.17);
        c=mix(c,cSh*.32+c*.28,inw*esS(.035+bp,.01,min(mu,rs2))*.85);
        // the bay's blank panels: a recessed square with a key-pattern border
        vec2 aq2=abs(vec2(bu,bvf));float pz=max(aq2.x,aq2.y);
        float pd=wmf*(1.-win)*(1.-step(.01,pm))*step(pz,.82);
        c=mix(c,c*.82+cSh*.12,pd*esS(.72+bp,.7,pz)*.5);
        float keyk=mod(floor(wu*Co*.5)+floor(p.z*Co*.5),2.);c=mix(c,mix(cAA,cG1,keyk),pd*esS(.82,.8,pz)*esS(.7,.72,pz)*.8*bf);
#endif
#if HD>=3
        // filigree on the gold ribs and on frames, from the shared footprint-cutoff fold
        if(abs(mat-6.)<.5){float of=orn(vec2(wu,p.z)*1.6,bp*1.6,salt*5.+tier*.3);c=mix(c,mix(cSh*.4,cG2*1.15,mod(floor(wu*2.),2.)),of*.62);}
#endif
      }
      if(abs(mat-3.)<.5&&tier>29.5){ // v26 the nested gates: a great arch on the middle of every face, its voussoirs in the accents, and inside its dark a
        // smaller arch, and inside that a smaller one still with light at the end; the rings light with the mids, the last light with the highs
        vec2 sc=(floor((hcell+.5)/48.)+.5)*48.;float au=abs(fx>.5?p.y-sc.y:p.x-sc.x),A=max(H-nb,1.),wA=min(.3*A+.6,2.6),hs2=max(A*.66-wA,.3);
        vec2 ap=vec2(au,zb);
        vec3 hA=hs2*vec3(1.,.8,.62),wW=wA*vec3(1.,.62,.32),aA=mix(ap.x-wW,vec3(length(ap-vec2(0.,hA.x)),length(ap-vec2(0.,hA.y)),length(ap-vec2(0.,hA.z)))-wW,step(hA,vec3(ap.y)));
        float a1=aA.x,a2=aA.y,a3=aA.z;
        float vb=a1-.42,vs=floor(atan(max(ap.y-hs2,0.),au+1e-3)*2.8648);
        vec3 vc=mix(cAA,cG1,mod(vs,2.))*(1.+.8*uP5.y)*(.85+.15*step(hs2,ap.y));
        c=mix(c,vc,esS(bp,-bp,vb)*esS(-bp,bp,a1));c=mix(c,c*.3+cSh*.3,esS(.05+bp,0.,abs(vb)));
        c=mix(c,cSh*.16+cAB*.06,esS(bp,-bp,a1));
        c=mix(c,mix(cG1,cG2,.4)*(.8+1.1*uP5.y),esS(.07+bp,.0,abs(a2))*step(a1,0.));
        c=mix(c,cSh*.24+cAB*.1,esS(bp,-bp,a2+.07));
        c=mix(c,cAB*(.9+uP5.z),esS(.06+bp,.0,abs(a3))*step(a2,0.));
        c=mix(c,mix(cG2,cG1,.5)*(.7+1.2*uP5.z+.5*uM1[0].x),esS(bp,-bp,a3+.06));
      }
      float nf=floor(fract(wu+floor(uP1.z)/6.)*6.)+floor(clamp((zd-.45)/.95,0.,.999)*3.)*6.,gb=mod(floor(256174./exp2(nf)),2.);
      vec3 fcol=mix(cAA,cAB,mod(tier+floor(gFz),2.));
      c=mix(c,mix(fcol*.9,fcol*.3+cSh*.4,gb)*(1.+1.1*uP5.y+.8*gHi),fz*.85*(1.-cas));
      { // v21 the mason's mark. A standing one: two short lines cut on one frieze stone in a few hundred, too small to read until you push in.
        // A passing one: now and then a narrow banner drops down a tall face somewhere, gilt letters on it, and furls again
        float mh=h21(hcell*1.37+7.7+fx*3.1),fh=h21(hcell*2.71+1.3+fx*5.7),cm=fx>.5?1.-cu:cu;
        float cap=step(1.5,sgC)*step(sgC,2.5),bn=step(sgA,.999)*step(8.8-1.1*cap,H-max(nb,0.))*step(fract(fh*61.+sgC*.37),.045),pq=step(.9955,mh)*step(2.5,H)*(1.-bn);
        if(bn+pq>.5){
          float ps=mix(.024,.068,bn),gx=bn>.5?(cm-.5)/ps+2.5:cm/ps-2.85,gy=(1.12-zd)/ps,l2=step(gy,7.5),ry=(zd-1.55)/ps,ci=floor(ry/8.);
          float un=esS(0.,.22,sgA)*esS(1.,.8,sgA)*(81.+15.*cap),bw=bn*step(abs(gx-2.5),4.3)*step(-1.5,ry)*step(ry,un+1.5);
          float ink=esMk(bn>.5?vec2(ci*6.+gx,7.-(ry-ci*8.)):(l2>.5?vec2(gx+33.,gy):vec2(gx,gy-9.)),cap*bn);
          ink*=bn>.5?step(0.,gx)*step(gx,5.)*step(0.,ry)*step(ry,un)*esS(ps*1.5,ps*.8,bp):step(l2*9.,gx)*step(gx,36.-9.*l2)*esS(ps*1.3,ps*.7,bp);
          c=mix(c,cSt*1.12,pq*step(abs(cu-.5),.485)*step(abs(zd-.93),.25)*esS(ps*1.3,ps*.7,bp));
          c=mix(c,cSh*.5+cAA*.12,bw);c=mix(c,cG1*1.15,bw*max(step(3.5,abs(gx-2.5)),max(step(ry,-.4),step(un+.4,ry))));
          c=mix(c,mix(cSh*.3,cG1*1.45,bn),ink);
        }
      }
      c=mix(c,c*1.4+cG1*.15,esS(.3,.0,zd)*.7);
      c=mix(c,cSh*.3,esS(1.2*bp+.02,.01,zd));
      float inkL=step(lft+.02,p.z)*esS(1.4*bp+.03,.02,cu),inkR=step(rgh+.02,p.z)*esS(1.4*bp+.03,.02,1.-cu);
      c=mix(c,cSh*.2,max(inkL,inkR));                                     // v23 seam ink deeper (was .3)
      c*=mix(.5,1.,esS(0.,2.2,zb))*(1.+.45*uM1[0].x*esS(2.,0.,zd));
      c*=1.+.6*max(gBa.x,gBa.y)*esS(4.,.3,zb);                                   // v21 the low end comes up from the street: the foot of every wall glows with it
    }
#if HD>=1
    }
#endif
    // v20 light that moves with the music on every surface: the bass ripple that telescopes each site also runs through it as light; every snare sends a bar
    // of light sweeping the city along a diagonal (the other diagonal on the next snare)
    {vec2 sq2=hcell+.5-(floor((hcell+.5)/48.)+.5)*48.;float rip=esB(length(sq2)/30.);
     float fP=fract(gFz),dg=(mod(floor(gFz),2.)>.5?p.x-p.y:p.x+p.y)/56.,sd=fract(dg-fP*1.2)-.5,sw=exp(-sd*sd*700.)*(1.-fP)*(1.-fP);
     float hsp=step(.84,h21(floor(p.xy)+floor(uM1[1].x)*.713))*(1.-fract(uM1[1].x))*top;
     vec2 sd2=floor((hcell+.5)/48.);float hs2=h21(sd2+uSeed.xy*91.);
     vec3 cQ=c;                                                                   // v23 the surface before the music lights it
     c*=1.+esPf(sd2,hs2,max(abs(sd2.x+.5-uP2.x/48.),abs(sd2.y+.5-uP2.y/48.)),step(15.+fract(hs2*17.3)*6.,max(abs(sq2.x),abs(sq2.y))))*(.08+.3*uM1[0].x)*(.4+.6*top);
     c*=1.+(.9*uP5.y+.4*gHi)*step(.5,fract((tier+floor(p.z*.5)*(1.-top)+floor(uP1.z))*.5));      // v21 every other tier and storey takes the mids and the snare; they trade places each beat
     c*=1.+(.72*rip+.28*uM1[0].x)*top+.34*rip*(1.-top);          // v23 kick and bass a little stronger
     // v23 loud music lights a face only up to that face's own ceiling (lit top .70, mid side .56, dark side .42, before the final gain), or
     // its calm value if that is already higher: hue kept, and the three value steps of every block survive at any loudness (they were all
     // pushed past the soft cap's knee together and read as one tint). Accents (the snare sweep, the sparks, lanterns, the walkers) stay free.
     {float fT=top>.5?.7:(fx>.5?.42:.56),cm=max(c.r,max(c.g,c.b)),q0=max(cQ.r,max(cQ.g,cQ.b)),qm=q0*1.1;c*=min(cm,max(qm,fT))/max(cm,1e-4);
      c=mix(cQ,c,esS(.1,.3,q0));}                                                 // ink, seams and dark openings are never lit by the music
     c*=1.+.85*sw+.45*esHop(hs2*4.,fract(hs2*7.31)*.03)*(.5+.5*top);          // 9 Dec the snare's quarter lights up (a light, not a hop)
        c=mix(c,mix(cG2,cG1,.35)*1.22,sw*.53*top);
    c=mix(c,mix(cG1,cG2,.5)*1.23,hsp*.63);
    if(top>.5 && bp<.12){
      // A row of inset skylights answers in alternating blocks. Each snare advances the lit panel.
      vec2 panel=fract(p.xy+.5)-.5;
      vec2 lamp=abs(panel-vec2(0.,.15))-vec2(.29,.061);
      float glass=1.-smoothstep(-bp,bp,max(lamp.x,lamp.y));
      float h=h21(hcell*.37+floor(p.z)*1.7);
      float chase=exp(-pow((fract(panel.x*.36+fP+h*.35)-.5)*7.5,2.));
      float select=step(.76,h)*glass*smoothstep(.12,.032,bp);
      c=mix(c,cSh*.72+cAA*.13,select*.72);
      c+=mix(cG2,cG1,h)*select*(.08+.43*rip+.70*sw*chase+.50*hsp);
      float mullion=abs(fract(panel.x*9.+.5)-.5);
      float pane=smoothstep(.025,.12+bp*5.,mullion);
      c*=1.-select*(1.-pane)*.43;
      c+=cG2*select*pane*pow(.5+.5*cos(floor(panel.x*9.+.5)*1.35-fP*TAU),4.)*(.12+.33*rip);
    }}
    c=mix(c*.55+cSh*.4,c,sh);       // cast shadow
#if HD>=1
#if HD>=4
    {float hf=ES_M*2.,hp=fract((p.x+p.y+p.z)*hf),hq=fract((p.x-p.y+p.z*.5)*hf);float hl=min(min(hp,1.-hp),min(hq,1.-hq))/hf;
     c=mix(c,c*.45+cSh*.2,(1.-sh)*esS(1.2*bp,.4*bp,hl)*.42*esS(2.5,5.,1./(hf*bp)));}  // cross-hatching in the cast shadows
#endif
#endif
    acc+=mix(c,fgC.rgb,fgC.a);nS+=1.;                                  // a walker stands in front of whatever the ray went on to find
  }
  vec3 col=acc/nS;
  col=max(mix(vec3(dot(col,vec3(.299,.587,.114))),col,1.1),0.)*(1.1+.12*(1.-esS(.2,.6,uZoom)));
#if HD>=1
  col=max(mix(vec3(dot(col,vec3(.299,.587,.114))),col,1.05),0.)*1.03;  // engraving takes light: give some back, keep the chroma
#endif
  // w3 lights are capped with the hue kept: the largest channel bends over from .8 and never passes 1, so a hot light stays its colour (no pale core)
  {float mx=max(col.r,max(col.g,col.b));col*=mx>.8?(.8+.2*(1.-exp((.8-mx)*5.)))/mx:1.;}
  fragColor=vec4(col,0.);
}
`;
