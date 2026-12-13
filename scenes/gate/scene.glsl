const R_GATE = `
// MUMM3. An endless funnel of neon chrysanthemum crowns, the heart of one colossal flower (v21: pull back and the corolla keeps going). Each crown is a log-polar band of petals; crowns are
// stacked down the throat with parallax, golden-angle offsets and depth fog, and one new crown rises out of the
// glowing core per beat. Every petal holds a rosette of smaller petals around its eye, which holds another, and a
// large eye is a window onto the whole frame. The spectrum is mapped by radius: rim = bass, core = treble.
float lensD(vec2 f,float hw){float h=max(hw,1e-3),R=(.2209/h+h)*.5;vec2 g=vec2(f.x,abs(f.y));return length(g+vec2(0.,R-h))-R;}
// Distance and its two slopes together, for lighting the rib and curled edges.
vec3 gEdge(vec2 v,float radius){
  float l=length(v);
  return vec3(l-radius,v/max(l,1e-5));
}
vec3 gLens(vec2 f,float hw){
  float h=max(hw,1e-3),R=(.2209/h+h)*.5;
  vec3 p=gEdge(vec2(f.x,abs(f.y)+R-h),R);
  p.z*=2.*step(0.,f.y)-1.;
  return p;
}
float sq2(float x){return x*x;}
float gAtan(float y,float x){return atan(y,mix(1e-6,x,step(1e-6,abs(x)+abs(y))));}
// v20: above Native the screen shows the average of several render samples (1.5x to 4x each way). Detail sized by the RENDER pixel fell
// under a screen pixel there and averaged into mottle and speckle: at Offline the petals read as noise and the nested rosettes were
// gone. GTPM is the footprint the ornament resolves to, in render pixels: about .6 of a SCREEN pixel at every tier (1 at High and Native).
#if HD>=5
#define GTPM 2.4
#elif HD==4
#define GTPM 1.8
#elif HD==3
#define GTPM 1.2
#else
#define GTPM 1.
#endif
// Per-visit colour family: every palette lookup is drawn toward the palette position whose colour is nearest the
// visit's family hue (uP5.w, found and eased in JS), and for two-pole families also toward the position half a cycle
// on. The colours stay the palette's own vivid colours; only how often each appears changes. uM2[0].z = pull toward
// the family, uM2[1].x = pull toward family and complement (their sum stays below 1, so the remap is monotonic).
// With no pull the lookup is untouched.
// (8 Dec) colour stories: each crown takes one family of its section's story (gFamS, a palette offset from the visit's family), and
// its rims and prints take the next family (gFamR), so neighbouring forms always differ. The pull never drops below about .8 now:
// the old no-pull "jewel rainbow" put every colour in every frame (lime-and-everything); the stories bring the variety instead.
float gFamS=0.,gFamR=0.;
vec3 gpS(float t,float fs){float pb=uM2[1].x,pa=max(uM2[0].z,.8-pb),q=TAU*(t-uP5.w-fs),s=sin(q);return pal(t-s*(pa+pb*cos(q))*(1./TAU));}
vec3 gp(float t){return gpS(t,gFamS);}
// (8 Dec) petal kinds, all in the leaf's own frame (tip at +x, eye at -x): 0 the leaf (the lens it always was), 1 a quilled tube,
// 2 a spoon (a thin stem into a round cup), 3 a frilled dahlia petal, 4 a lotus petal (broad base, sharp tip), 5 a spider-mum
// thread with a hooked tip. Thin parts never go under about a pixel and a half (aa = the pixel in these units).
// (10 Dec) two more kinds: 6 a split petal (a V cut into its tip, like a gaillardia's ray) and 7 a rounded petal (narrow at the eye,
// a broad round tip, like a dahlia's ray). 3 is now truly fringed: teeth cut into its tip half (they fade out before they could speckle).
// A petal can be part way between two kinds (wA, wB: one-hot weights, already mixed): crowns unfold from one kind into the next as they rise.
vec4 gOneHot(float k,float o){return vec4(step(abs(k-o),.5),step(abs(k-o-1.),.5),step(abs(k-o-2.),.5),step(abs(k-o-3.),.5));}
vec3 gKind(vec2 g,float hw,vec4 wA,vec4 wB,float aa){
  // Blend the slopes with the profiles. This also keeps a glint attached to a
  // moving edge without two more evaluations of all eight kinds per pixel.
  vec3 d=wA.x*gLens(g,hw);
  if(wA.y>0.){
    float t=clamp((g.x+.4)/.76,0.,1.),r=hw*(.2+.12*smoothstep(-.4,.36,g.x));
    vec3 tube=gEdge(g-vec2(clamp(g.x,-.40,.36),0.),max(r,aa*.9));
    tube.y-=step(aa*.9,r)*hw*(.72/.76)*t*(1.-t);
    d+=wA.y*tube;
  }
  if(wA.z>0.){
    vec3 st=gEdge(g-vec2(clamp(g.x,-.43,.16),0.),max(hw*.2,aa*.8)),cu=gEdge(g-vec2(.25,0.),hw*.8);
    float delta=st.x-cu.x,t=min(abs(delta)/.03,1.);
    vec3 spoon=mix(st,cu,step(0.,delta));
    spoon.x-=.012*smoothstep(.03,0.,abs(delta));
    spoon.yz+=sign(delta)*2.4*t*(1.-t)*(st.yz-cu.yz);
    d+=wA.z*spoon;
  }
  if(wA.w>0.){
    vec2 v=g+vec2(.3,0.);
    float tooth=fract(gAtan(v.y,v.x)*3.2+.5)-.5,tf=smoothstep(-.12,.3,g.x)*smoothstep(.045,.018,aa);
    vec3 fringe=gLens(g,hw*1.15);
    fringe.x+=.1*tf*abs(tooth);
    fringe.yz+=.32*tf*sign(tooth)*vec2(-v.y,v.x)/max(dot(v,v),.02);
    d+=wA.w*fringe;
  }
  if(wB.x>0.){
    float t=clamp((.42-g.x)/.84,0.,1.),sc=.74+.52*smoothstep(.42,-.42,g.x);
    vec3 lotus=gLens(vec2(g.x,g.y/sc),hw);
    lotus.z/=sc;
    lotus.y+=lotus.z*(g.y/sc)*(3.12/.84)*t*(1.-t);
    d+=wB.x*.85*lotus;
  }
  // Give the thread a fuller belly and keep its curled end open.
  if(wB.y>0.){
    vec3 shaft=gLens(g*vec2(.93,1.),max(hw*.215,aa*.85)),hook=gEdge(g-vec2(.36,.055),.058);
    shaft.y*=.93;
    hook.yz*=sign(hook.x);
    hook.x=abs(hook.x)-max(.016,aa*.8);
    d+=wB.y*mix(shaft,hook,step(hook.x,shaft.x));
  }
  if(wB.z>0.){
    vec3 ray=gLens(g*vec2(.97,1.),hw*1.1),cut=vec3((g.x-.12)*.35-abs(g.y),.35,-sign(g.y))*.944;
    ray.y*=.97;
    d+=wB.z*mix(ray,cut,step(ray.x,cut.x));
  }
  if(wB.w>0.){
    float wy=max(hw*(.5+.7*smoothstep(-.42,.28,g.x)),1e-3),t=clamp((g.x+.42)/.7,0.,1.);
    vec3 petal=gEdge(vec2((g.x-.03)/.43,g.y/wy),1.);
    petal.yz/=vec2(.43,wy);
    petal.y-=petal.z*(g.y/wy)*hw*6.*t*(1.-t);
    d+=wB.w*petal*min(.43,wy);
  }
  return d;
}
// a kind's eye and shading: x the eye's place along the petal, y its size (0 none), z the width the shading takes, w leaf-like (keeps the eye's
// rosettes, lace and pearls)
// Reuse the distance field's weights instead of indexing the table twice per layer on D3D.
vec4 gKP(vec4 a,vec4 b){
  return mat4(vec4(-.27,.085,1.,1.),vec4(.3,.06,.3,0.),vec4(.25,.06,.6,0.),vec4(-.27,.085,1.05,1.))*a
       + mat4(vec4(-.27,.085,1.1,1.),vec4(.3,0.,.27,0.),vec4(-.27,.085,1.,1.),vec4(-.22,.08,1.05,1.))*b;
}
// (10 Dec) a bloom's character, one flower morphing through them section by section: its kinds of petal from the heart outward (x inner,
// y middle, z outer) and w its petal count factor. 0 chrysanthemum (the leaf it always was), 1 spider mum, 2 dahlia, 3 lotus,
// 4 passion-flower corona, 5 gaillardia
const vec4 GARCH[6]=vec4[6](vec4(1.,0.,0.,1.),vec4(2.,5.,5.,1.25),vec4(1.,2.,7.,1.),vec4(7.,4.,4.,.6),vec4(3.,5.,7.,1.3),vec4(3.,6.,0.,1.12));
const float GAHW[6]=float[6](1.,1.,1.05,1.3,1.,1.);
// (8 Dec) what a section's bloom is made of, from its number e: x the kinds, y where the second kind sits and the print, z the colour
// story, w the arm step and the turning
vec4 gEpH(float e){return vec4(h11(e*.618034+.113),h11(e*.414214+.231),h11(e*.732051+.377),h11(e*.236068+.531));}
// the maker's seal: ten marks of seed pearls, five by seven (two ints a mark: rows 0 to 3, then 4 to 6)
float seal(vec2 p){
  if(p.x<0.||p.x>=60.||p.y<0.||p.y>=7.)return 0.;
  const ivec2 G[8]=ivec2[8](ivec2(508430,1086),ivec2(1020036,4228),ivec2(476721,17966),ivec2(583347,17969),
                            ivec2(1032734,16927),ivec2(1001009,17982),ivec2(476735,17969),ivec2(1001022,16912));
  const int Wm[10]=int[10](0,1,2,3,4,5,-1,6,7,4);
  int ci=int(p.x/6.),cx=int(p.x)-ci*6,gi=Wm[ci];
  if(gi<0||cx>4)return 0.;
  int r=6-int(p.y),bits=r<4?(G[gi].x>>((3-r)*5))&31:(G[gi].y>>((6-r)*5))&31;
  return float((bits>>(4-cx))&1);
}
// v21 the corolla. Pulled back out of the funnel, the camera finds that the funnel was the heart of one colossal flower: ring after ring of the same petals,
// each ring larger than the last (a log spiral, so it never ends), each lying over the one inside it as the crowns of the funnel do. Every ring is a crown like
// any other and goes through the same petal code. The rings creep outward (one place every eight beats; a new ring opens round the heart), and every kick
// sends a swell out through them, four rings to the beat: the ring it passes widens, fattens its petals and lights its rims. Every snare turns the rings an
// eighth of a petal, odd rings one way and even rings the other; every drop throws the whole corolla one place outward.
#define GCS0 1.04
#define GCS1 .95
#define GCSH .2
#ifdef PHONE
float gcA,gcSig,gcFc,gcId,gcN=0.,gcRs=0.,gcRr=0.,gcW,gcStag=0.,gcFade,gcSn=0.;vec2 gcC0,gcCk,gcWx,gcWa;
#else
// A foreground whorl can use the corolla path even at zero pull-back.
float gcA=0.,gcSig=0.,gcFc=0.,gcId=0.,gcN=0.,gcRs=0.,gcRr=0.,gcW=0.,gcStag=0.,gcFade=0.,gcSn=0.;vec2 gcC0=vec2(0.),gcCk=vec2(0.),gcWx=vec2(0.),gcWa=vec2(0.);
#endif
// ring j (0 = the newest, round the heart): log of its inner radius, identity, opacity, centre, beat swell, petal width factor
void gRing(float j,out float a,out float n,out float al,out vec2 c,out float sw,out float hwf){
  float xi=j+gcFc;
  vec2 dq=(vec2(xi)-gcWx)*.9;
  sw=dot(gcWa,exp(-dq*dq));
  a=gcA+gcSig*(xi-1.)+.06*sw;
  n=j-gcId;
  float born=smoothstep(0.,.85,xi);
  al=gcFade*born;
  hwf=1.08*(1.+.28*sw)*(.55+.45*born);
  c=gcC0-gcCk*exp(a);
}
#define GT0 min(int(uTime),0)
#if HD>=1
// v19 detail tiers (Native and up only, nothing below is compiled at HD 0). Every petal gets engraved relief with more octaves
// per tier, cast shadows from HD crowns above it, a mirror bounce of the crown above in its lacquer, gold cloisonne lines,
// and from Cinema up dew drops. Each new loop starts at GT0, a zero the HLSL compiler cannot fold.
float gtPh,gtNb,gtD,gtW,gtW0,gtDz,gtDzP,gtRot,gtSpin,gtN,gtTw,gtStag,gtRs,gtRr,gtFa,gtFb,gtKf,gtPinv,gtHb,gtBs,gtBassB;
vec2 gtCam;bool gtPhy;mat2 gtBi;
// the petal of crown L at point p (the same arithmetic as the crown loop), so a shadow or mirror ray can ask what lies above
float gtCrown(vec2 p,float L,float cj,out vec2 g,out float hc){
  float dl=L-gtPh,n=gtNb+L,zv=1.,zl,W=gtW,hwf=1.;vec2 pl;bool cor=cj>-.5;
  if(cor){float a,al,sw;vec2 c;gRing(cj,a,n,al,c,sw,hwf);pl=p-c;zl=al<.01?-1e9:log(length(pl)+1e-6)-a-gtBassB*.055;W=gcW;}
  else if(gtDz==0.){float sLc=exp(-gtD*dl),parC=(1.-sLc*(1.-.16*smoothstep(0.,5.,dl)))*(1.+.1*smoothstep(1.5,-1.2,dl));pl=p-gtCam*parC;zl=log(length(pl)+1e-6)+gtD*dl-gtBassB*.055;}
  else{zv=max(exp(gtD*dl)+gtDzP,1e-3);pl=p-gtCam*(1.-1./zv);zl=zv<.08?-1e9:log(length(pl)+1e-6)+log(zv)-gtBassB*.055;}
  g=vec2(0.);hc=0.;
  if(zl<-.02||zl>W+.02)return 9.;
  float cS=1.-2.*step(.5,mod(n,2.)),ang=gAtan(pl.y,pl.x)+fract(n*.381966)*TAU+gtRot+uMT*gtSpin*cS*1.2*(.6+.8*h11(fract(n*.0137)*91.+.3))+cS*mix(uM1[0].y*.05,gcSn,float(cor));
  float hw=gtHb*(1.+.13*gtBassB+.15*sin(uMT*.12+n*.73))*hwf,ch=fract(n*.0731)*113.,d=9.;
  if(gtPhy&&!cor){
    vec2 P=vec2(zl,ang/TAU+zl*gtTw*.19),uv=gtBi*P,i0=floor(uv+.5);
    float bn=1e9;
    for(int j=GT0;j<9;j++){
      vec2 cc=i0+vec2(float(j-3*(j/3))-1.,float(j/3)-1.);
      float jn=gtFa*cc.x+gtFb*cc.y,jz=jn*gtKf;
      if(jz<0.||jz>gtW)continue;
      vec2 df=P-vec2(jz,jn*.381966011-floor(jn*.381966011));df.y-=floor(df.y+.5);
      vec2 e=vec2(df.x,df.y*TAU)*gtPinv;
      float sz=mix(1.25,.92,min(jz/max(gtW0,1e-3),1.))*gtBs,dj=lensD(e*sz,hw);
      if(dj<0.&&jn<bn){bn=jn;d=dj;g=e*sz;hc=h11(fract(jn*.61803399)*97.+ch);}
      else if(bn>1e8&&dj<d){d=dj;g=e*sz;hc=h11(fract(jn*.61803399)*97.+ch);}
    }
  }else{
    float ring=float(cor),rsl=mix(gtRs,gcRs,ring),Nl=mix(gtN,gcN,ring),ul=clamp(floor(zl*rsl)/max(mix(gtRr,gcRr,ring)-1.,1.),0.,1.);
    vec2 q=vec2(zl*rsl,ang/TAU*Nl);float row=floor(q.x);q.y+=q.x*gtTw+row*mix(gtStag,gcStag,ring);
    vec2 cid=vec2(row,mod(floor(q.y),Nl)),f=fract(q)-.5;
    g=f*mix(mix(1.3,GCS0,ring),GCS1,ul)*gtBs;d=lensD(g,hw);hc=h21(cid+vec2(ch,fract(n*.0377)*71.));
  }
  return d;
}
// Height and slope of the same ridged noise. Differentiate each bilinear cell
// once, rotating the slopes back into petal space as the octaves turn.
vec3 gtRelief(vec2 q,float px){
  vec3 v=vec3(0.);
  float a=.5,f=1.;
  const mat2 turn=mat2(.8,.6,-.6,.8);
  mat2 basis=mat2(1.);
  for(int i=GT0;i<4+2*HD;i++){
    float fp=px*f;if(fp>.3)break;
    vec2 p=q*f+float(i)*7.3,cell=floor(p),t=fract(p),u=t*t*(3.-2.*t);
    float bl=h21(cell),br=h21(cell+vec2(1.,0.)),tl=h21(cell+vec2(0.,1.)),tr=h21(cell+1.);
    float b=mix(bl,br,u.x),top=mix(tl,tr,u.x),height=2.*mix(b,top,u.y)-1.,ridge=1.-abs(height);
    vec2 slope=vec2(mix(br-bl,tr-tl,u.y),top-b)*6.*t*(1.-t);
    v+=a*smoothstep(.3,.1,fp)*ridge*vec3(ridge,-4.*height/max(abs(height),.05)*f*(slope*basis));
    a*=.55;f*=2.17;q=turn*q+3.1;basis=turn*basis;
  }
  return v;
}
// the abyss behind the crowns: filaments of pollen light stacked down the throat (more layers and octaves per tier). Each pixel shows
// one filament, the strongest, in its own palette colour, so the layers never sum toward white and the black between them stays black.
vec3 gtAbyss(vec2 pv,float r0,float z0,float a0,float tr,float hue,float px){
  float best=0.,ax=a0/TAU+.5,inkT=0.,inkF=0.,pollen=0.;
  int NS=26+14*HD+2*(HD-1)*(HD-1);
  float th=.92+.02*float(HD);
  for(int s=GT0;s<NS;s++){
    float fs=float(s),gc=16.+fs*1.2,zz=z0*(2.5+.05*fs)-tr*(.42+.008*fs)-fs*.37;
    vec2 q0=vec2(zz,ax*gc),q1=vec2(zz,ax*gc-gc);
    float nv=0.,na=.6,f=1.;
    for(int o=GT0;o<4+HD;o++){   // v20: was 4+2*HD: fourteen octaves at Offline were grain, not filaments
      float rd=1.-abs(2.*mix(vnoise(q0*f+float(o)*3.7+fs),vnoise(q1*f+float(o)*3.7+fs),ax)-1.);
      nv+=na*rd*rd*rd;na*=.5;f*=2.13;
      if(nv+2.*na<=th)break; // even all remaining octaves at full strength cannot reach the cutoff
    }
    float fade=exp(-fs*2.4/float(NS)),fil=smoothstep(th,th+.2,nv)*fade;
    float tint=zz*.05+fs*.043+hue+.55;
    if(fil>best){best=fil;inkT=tint;inkF=fs;pollen=0.;}
    float gs=110.+fs*9.;vec2 g0=vec2(zz*11.,ax*gs),gi=floor(g0),gf=fract(g0)-.5;
    float ha=h21(gi+fs*7.3);
    if(ha>.95){   // v20: half as many specks, and none under a screen pixel (they clustered into speckle)
      gf-=.18*(vec2(h21(gi+.21),h21(gi+1.91))-.5);
      float sr=length(gf)*1.5,rp=px/max(r0,.02)*gs*2.2/TAU*GTPM;
      float sp=smoothstep(.09+rp,.09-rp*.5,sr)*(.5+.5*sin(uMT*2.+ha*40.))*fade*(.3+1.4*uHat+.7*uB2.w)*smoothstep(.22,.07,rp);
      if(sp>best){best=sp;inkT=tint;pollen=1.;}
    }
  }
  // Only the foremost filament needs a palette lookup and a spectrum sample.
  float power=mix(.55+1.1*spec(fract(.06+inkF*.1))*uDose,1.4,pollen);
  return gp(inkT)*power*min(best,1.)*.3;
}
#endif
// delicate floating pollen motes & whisper-thin dew filaments spiraling gently inward toward the glowing flower heart
vec3 gatePollen(float r0,float z0,float a0,float px,float flow,float hue,float hatSig,float midE,vec3 heartWarm){
  vec3 acc=vec3(0.);
  float coreMask=smoothstep(.045,.14,r0);
  if(coreMask<.002)return acc;
  float aTurn=a0/TAU,pRad=px/max(r0,.02);
#ifdef PHONE
  for(int L=0;L<2;L++){
#else
  // Keep one copy of the two pollen layers in the desktop program.
  for(int L=GT0;L<2;L++){
#endif
    float fL=float(L),arms=L==0?8.:13.,twist=L==0?2.1:-3.1,spd=L==0?.24:.17,zScale=L==0?1.35:1.85;
    float u=z0*zScale+flow*spd+fL*3.7;
    float v=aTurn*arms+z0*twist-flow*(L==0?.055:-.042);
    vec2 cell=vec2(floor(u),mod(floor(v),arms)),f=fract(vec2(u,v))-.5;
    float cellPx=pRad*(L==0?1.6:2.4)*GTPM,lod=smoothstep(.34,.1,cellPx);
    float h=h21(cell+vec2(fL*19.3,11.7));
    if(h>.76&&lod>.003){
      vec2 j=(vec2(h21(cell+vec2(3.1,7.7)),h21(cell+vec2(8.9,2.3)))-.5)*vec2(.32,.46);
      vec2 d=f-j;
      float dzc=d.x/zScale,isoPx=max(pRad*GTPM,1e-4);
      vec2 dIso=vec2(dzc,(d.y-twist*dzc)*(TAU/arms));
      float mRad=(L==0?.022:.016)*(.75+.5*fract(h*13.7));
      float mote=smoothstep(mRad+isoPx*1.3,max(mRad-isoPx*.7,0.),length(dIso));
      float tailX=d.x,tailLen=.22+.18*fract(h*29.3),along=clamp(tailX/tailLen,0.,1.);
      float curveY=d.y-.042*sin(along*PI)*cos(h*TAU);
      float perpD=abs(curveY)*(L==0?.5:.31),filW=(L==0?.0048:.0036)*(1.-.65*along);
      float fil=smoothstep(filW+isoPx*1.15,0.,perpD)*smoothstep(-.01,.035,tailX)*smoothstep(tailLen,tailLen*.15,tailX)*(1.-.55*along);
      float winC=smoothstep(.49,.34,abs(f.x))*smoothstep(.49,.34,abs(f.y));
      float twk=.55+.45*sin(uMT*(2.1+fL*.85)+h*43.);
      float glint=hatSig*smoothstep(.44,.92,.5+.5*sin(h*TAU*9.7+uMT*3.9+flow*2.1));
      vec3 pCol=mix(gp(h*.45+z0*.08+hue+.28),heartWarm,.28+.18*fL);
      pCol=mix(pCol,vec3(1.,.95,.82),.2+.42*glint);
      acc+=pCol*(mote*(.68+1.55*glint)*twk+fil*(.3+.42*midE+.6*glint))*winC*lod*(L==0?1.:.72);
    }
  }
  return acc*coreMask;
}
// (10 Dec) a bloom's colour story (its two or three hue families) and the family of a part by its index; the heart uses the last and the
// new bloom side by side while the new colours travel outward through it
void gHso(float e,out vec3 so,out float sm){float eSt=floor(gEpH(e).z*5.);so=mix(mix(vec3(0.,.5,0.),vec3(0.,.333,.667),step(.5,eSt)),mix(mix(vec3(0.,.09,.5),vec3(0.,.27,0.),step(2.5,eSt)),vec3(0.,.6,.18),step(3.5,eSt)),step(1.5,eSt));sm=3.-step(eSt,.5)-step(abs(eSt-3.),.5);}
float gHf(vec3 so,float sm,float f){float b=mod(f,max(sm,1.));return dot(so,vec3(step(b,.5),step(abs(b-1.),.5),step(1.5,b)));}
#ifndef PHONE
// A single foreground whorl. Return the same petal coordinates, footprint,
// shape and seed as a regular crown so even the very large petals retain the
// lacquer, ink, nested florets and their little feedback windows.
void gWhorl(vec2 p,float px,float part,float opening,float rot0,float bass,float kick,float mid,float wave,
            out vec2 g,out float aa,out float kind,out float seed,out float cover,out float width,out float family,
            out float shade,out vec3 inlay){
  float r=length(p)+1e-5,a=gAtan(p.y,p.x),turn=(a+rot0*.56+.024*uM1[0].y)/TAU;
  float grow=.66+.34*opening+.035*kick+.03*bass;
  cover=smoothstep(.0,.64,opening);
  inlay=vec3(0.);
  if(part<1.5){
    // Seven daughter blooms. Each has its own advancing, counter-rotating
    // ranks of florets. The lobes stop just short of the next flower.
    float sector=turn*7.,id=mod(floor(sector+.5),7.),t=(fract(sector+.5)-.5)*(TAU/7.);
    float ph=id*TAU*3./7.+uMT*.32;
    float R=(.384+.026*sin(ph)+.014*mid*sin(wave+id))*grow;
    vec2 local=r*vec2(cos(t),sin(t))-vec2(R,0.);
    float d=length(local)+1e-5,cell=1.94*log(d/(R*.416)),row=floor(cell);
    float side=1.-2.*mod(row,2.);
    float arc=gAtan(local.y,local.x)*(8./TAU)+side*(uMT*.14+id*.37+.15*mid)+.22*cell;
    seed=h21(vec2(row+id*13.,mod(floor(arc),8.)));
    g=(fract(vec2(cell,arc))-.5)*vec2(1.02,1.15);
    aa=px*1.94/d;
    kind=mix(7.,0.,step(-1.5,row));
    // A deep socket and an amber seed separate each head from the travelling
    // crowns behind it. Only the inner three rows reach the seed.
    shade=.025+.975*smoothstep(-.18,.12,cell);
    float pearl=R*(.041+.006*kick),edge=px*.85;
    float pip=smoothstep(pearl+edge,pearl-edge,d);
    float wire=smoothstep(edge+.003,0.,abs(d-R*.074));
    float granule=length(vec2(d-R*.074,(fract(arc+.5)-.5)*R*.058));
    float grain=smoothstep(R*.014+edge,R*.014-edge,granule);
    inlay=vec3(1.,.34,.045)*(pip*(.16+kick+.66*sq2(d/pearl))+.26*wire)
         +vec3(1.,.72,.16)*smoothstep(.55*pearl+edge,0.,length(local+vec2(.26,-.28)*pearl))*(.9+uHat)
         +vec3(.12,.68,.86)*grain*(.95+1.4*uHat);
    cover*=smoothstep(-3.15,-2.88,cell)*(1.-smoothstep(-.12,.0,cell));
    width=.32+.042*kick+.028*sin(ph+row);
    family=.33*mod(id,3.)+.42*mod(row,2.);
  }else if(part<2.5){
    // Five curling fronds. A pair of leaves straddles each node, alternating
    // down the spine. Leave a lane between the fronds to see into the throat.
    float stem=log(r/grow),track=5.*turn-.49*stem+.033*uMT;
    float f=fract(track+.5)-.5,x=abs(f)*2.38,side=step(0.,f);
    float y=stem*4.35-x*(.94-.32*x+.14*mid)+.48*side-.42*uMT;
    float id=mod(floor(track+.5),5.);
    g=vec2(x-.49,(fract(y)-.5)*1.06);
    aa=px*4.55/r;
    kind=mix(4.,0.,side);
    seed=h21(vec2(floor(y),id*2.+side));
    width=.295+.045*kick+.035*sin(wave+stem*2.);
    cover*=smoothstep(-2.8,-1.9,stem);
    shade=mix(1.,.065+.935*smoothstep(.68,1.16,x),cover);
    // A slender vein connects the pairs of leaves. Each node catches the hats.
    float node=abs(fract(y-.48*side+.5)-.5);
    inlay=vec3(.25,.82,.64)*smoothstep(.009+aa,.0,x)*(.4+.6*mid)*cover
         +vec3(1.,.33,.07)*smoothstep(.045+aa*.6,.0,length(vec2(x,node*.5)))*(.7+uHat)*cover;
    family=.5*side+.08*id;
  }else{
    // Drop. Broad outer petals open like a collar. Their bases sit over the
    // throat, their pointed tips separate to reveal the fast crowns behind.
    float sector=turn*10.-.042*uMT+.1*sq2(min(1.1,r/grow*1.85)),id=mod(floor(sector),10.),odd=mod(id,2.);
    float reach=(.435+.087*odd+.025*sin(id*TAU*.3+wave)*mid)*grow;
    float x=(r-.071)/reach;
    float y=fract(sector)-.5;
    g=vec2(x-.5,y*(1.25-.32*x));
    aa=px*max(1./reach,1.7/r);
    kind=mix(4.,0.,odd);
    seed=h11(id*3.7+uSeed.w);
    width=.285+.046*kick+.026*bass;
    cover*=smoothstep(-.04,.07,x)*(1.-smoothstep(.94,1.03,x));
    shade=1.-.75*smoothstep(.06,.22,r)*(1.-smoothstep(.39,.62,r/grow));
    family=.46*odd+.08*sin(id*TAU*.3);
  }
}
#endif
void realm(){
  float uLevel=uM2[0].y;                                  // level smoothed over a beat (it otherwise pumps with every kick)
  float lift=1.-smoothstep(.18,.62,uLevel);                // 1 in a quiet passage, 0 when the music is loud
  float G=uM2[0].x;                                       // broadband gain: the common surge of a kick is compressed, band shapes stay
  float bassB=clamp(uM1[1].x,0.,1.5),midPh=uM1[1].y,midE=clamp(uM1[1].z,0.,1.3);
  float snPos=uM1[2].x,snAmp=clamp(uM1[2].y,0.,1.3),hatE=clamp(uM1[2].z,0.,1.3);
  float hatSig=mix(hatE,max(hatE,uHat),.4);
  float zSafe=max(uZoom,1e-3);
  vec2 p0=scr()/zSafe;
  float px=1.25/(max(uRes.y,1.)*zSafe);
  float N=uP1.x,tw=uP1.y,hue=uP1.z,rot0=uP1.w;
#ifndef PHONE
  float part=floor(N/64.),opening=2.*fract(N);
  N=mod(floor(N),64.);
#endif
  // v13 wheel zoom (JS, uM2[1].yz; both exactly 0 / 1 at zoom 1, so the default framing is untouched): dz pulls the
  // camera back out of the funnel (dz > 0: the near crowns shrink faster than the deep ones, the throat flattens and
  // the whole flower comes into view) or leans into it (dz < 0: the near crowns swell past the lens); zoomed out only
  // a share of the zoom is a plain scale (uM2[1].z), the rest is that perspective pull.
  float dz=uM2[1].y;
  if(dz>0.){float uzS=max(uM2[1].z,1e-3);p0*=uzS;px*=uzS;}
  float tr=uP2.x,D=max(uP2.y,.05),deep=uP2.w;
  if(dz>0.)deep+=6.*smoothstep(0.,3.,dz);   // (10 Dec) pulled back, the funnel runs a few crowns deeper so it meets the smaller heart (no dark throat round it)
  float Rr=floor(4.+min(uDetail,12.));            // (Dec 4) uP2.z now carries the sub-scene weights                // real rows continue growing in extreme modes
  vec2 cam=uP3.xy;float stag=uP3.z,kO=clamp(uP3.w,0.,1.3);
  float bloom=uP4.x,close=uP4.y,shock=uP4.z,flash=uP4.w,spin=.06+.08*close;   // (10 Dec) uP3.w now carries the eased kick
  float NL=clamp(2.+floor(uDetail*1.01),1.,16.);   // v20: one level deeper at every tier (a level only draws where it is resolved)          // nested petals down to their actual pixel footprint
  float rs=max(N,1.)/TAU*1.2,W=Rr/rs;
  bool phy=stag<0.;
  float Fa=max(uP5.x,1.),Fb=max(uP5.y,1.),kf=TAU/(2.236068*Fa*Fb);       // phyllotaxis: floret spacing in log r
  mat2 Bi=inverse(mat2(Fa*kf,Fa*.381966011-floor(Fa*.381966011+.5),Fb*kf,Fb*.381966011-floor(Fb*.381966011+.5)));
  float pinv=1./max(sqrt(max(kf*TAU*1.155,1e-6))*.88,1e-4);               // isotropic units -> petal units
  float mg=.02;
  if(phy){W=Rr*1.3/rs;mg=.75/pinv;}
  // zoomed out (below ~.6) the crowns grow more outer rows so the flower runs past the screen edge; rows keep their
  // default size and shading (W0), so the default framing is untouched
  float W0=max(W,1e-3);if(dz<=0.)W+=max(0.,-log(max(zSafe*1.6,1e-4)));
  float dzP=dz>0.?dz*clamp(exp(W0)/3.5,1.,3.):dz;          // flowers with more rows pull further, so every visit ends as a bouquet
  // v21: pulled back, the flower does not end and nothing else stands beside it: the corolla (see gRing) carries it past every edge of the screen.
  // zE = how far the screen edge has moved out in log radius (0 at zoom 1); the spectrum, the core light and the beat ring stretch with it.
  float zE=0.,eE=1.,kc=0.,jT=0.,ornZ=0.,pbZ=0.;bool kHero=true;
  if(dz>0.){
    zE=-1.5*log(max(uM2[1].z,1e-4));eE=exp(-zE);ornZ=smoothstep(.04,.35,dz);pbZ=ornZ*(1.+.7*smoothstep(.8,3.,dz));
    gcN=mix(mix(N,floor(N*.5+.5),step(22.5,N)),16.-3.*step(10.,Fa)+8.*step(17.,Fa),float(phy));
    gcRs=max(gcN,1.)/TAU*1.05;gcRr=2.;gcW=gcRr/gcRs;gcSig=1.3/gcRs;   // two rows deep, just over the next
    float zvT=max(.8+dzP,1e-3);
    gcA=W0-log(zvT)-.55;{float cr=tr*.07+uM1[0].x;gcFc=fract(cr);gcId=floor(cr);}gcSn=uM1[0].y*TAU/max(gcN,1.)*.125;gcFade=smoothstep(0.,.2,dz);
    gcC0=cam*(1.-1./zvT);gcCk=cam*.6;
    vec2 wv=vec2(uM2[2].y,uM2[2].z);gcWx=mod(wv,100.);gcWa=floor(wv*.01)*.05*exp(-gcWx*.1);
    float zh=log(length(p0-gcC0)+1e-6);
    jT=floor((zh+.25-gcA)/max(gcSig,1e-4)+1.-gcFc)+1.;               // the outermost ring that can reach this pixel; the rings inside it follow
    kc=clamp(jT+1.,0.,4.);
    kHero=zh<W0-log(max(.5+dzP,1e-3))+.3;                            // beyond the heart's rim only rings are walked
  }
  float ph=fract(tr),nb=floor(tr);
  float zc=max(log(length(p0)+1e-6),log(length(p0-cam)+1e-6));  // nearest crowns are centred, deepest at the vanishing point
  float Ls,K;
  if(dz==0.){
  Ls=floor(ph-(zc+mg)/D)-1.;
  K=min(ceil((W+2.*mg)/D)+2.,64.);
  }else{Ls=floor(ph-1.6);K=kHero?min(deep+4.,64.):0.;}   // v13: the pulled perspective walks every visible crown (none between the bouquet's flowers)
  vec3 coreC=gp(.04+hue*.5),ringC=gp(.1+hue),shockC=gp(.3+hue);
  vec3 heartWarm=mix(coreC,vec3(1.,.74,.38),.34);
  // (10 Dec, his note: "half the size to a third of the size") the heart at about 40% of its old size; the bass swell is capped so it
  // never grows back past half the old size, and the crowns run inward to meet it (they fade out at 1.55-2.2 heart radii, below)
  float pr=.045*.42*(1.+.12*min(bassB,1.)+.12*shock*(1.-shock))*min(1.,pow(zSafe,-.6));        // radius of the portal at the bottom
  vec3 col=vec3(0.);float T=1.,sh=1.;float win=0.;vec2 wl=vec2(0.);
  // light: a key light circling above, and the core light deep below
  vec3 Lk=normalize(vec3(cos(uMT*.07+1.),sin(uMT*.07+1.),1.4));
  float beatPh=fract(uBeat);
  float ringZ=-3.4+beatPh*(3.8+1.5*zE);                      // a ring of light rides out of the core on every beat
  float ringEnv=smoothstep(0.,.12,beatPh)*smoothstep(1.,.76,beatPh);
  float shZ=-4.+shock*(5.5+1.5*zE);                                 // drop shockwave
  float armPh=uP5.z;
  float onM=(dot(uO1,vec4(1.))+dot(uO2.xyz,vec3(1.)))*(1./7.);   // broadband onset (a kick or crash lifts every band; air left out)
  float presO=max(max(uO2.x,uO2.y)-onM,0.);                // v12: presence (vocal / lead) attack above the broadband onset
  float midO=max(max(uO1.z,uO1.w)-onM,0.);                  // v20b: mid attack above the broadband onset
  float airX=max(.5*(uB2.z+uB2.w)-.45,0.)*2.4;
  float gEp=mod(uP2.z,64.),gNs=floor(uP2.z/64.+.001);            // (8 Dec) the section's bloom number and the crown from which it holds            // v12: air band above its usual level (hiss, rides, shimmer)
#if HD>=1
  float engraving=smoothstep(.45,2.,uDetail);
  gtPh=ph;gtNb=nb;gtD=D;gtW=W;gtW0=W0;gtDz=dz;gtDzP=dzP;gtRot=rot0;gtSpin=spin;gtN=N;gtTw=tw;gtStag=stag;gtRs=rs;gtRr=Rr;gtFa=Fa;gtFb=Fb;gtKf=kf;gtPinv=pinv;
  gtHb=.25*(1.+.4*bloom-.35*close);gtBs=(1.08-.11*bassB)*(1.-.12*bloom);gtBassB=bassB;gtCam=cam;gtPhy=phy;gtBi=Bi;
#endif
  float pulled=smoothstep(.6,2.4,dz);
  float bs=(1.08-.11*bassB)*(1.-.12*bloom);
  float throat=smoothstep(pr*1.55,pr*2.2,length(p0-cam));
#ifdef PHONE
  for(int k=0;k<64;k++){
#else
  vec2 wg=vec2(0.);float shade=1.;vec3 inlay=vec3(0.);
  float wa=0.,wknd=0.,wh=0.,wc=0.,ww=0.,wf=0.;
  if(opening>.001){
    float scale=pow(eE,.73)*pow(max(1.,zSafe),.52);
    gWhorl((p0-.78*cam)*scale,px*scale,part,opening,rot0,bassB,kO,midE,midPh*TAU,wg,wa,wknd,wh,wc,ww,wf,shade,inlay);
    shade=mix(1.,shade,opening);
    col=inlay*opening;
    wc*=smoothstep(.48,.18,wa);
  }
  // Negative index is exclusively the new foreground. The original ranks,
  // their identities and the depth progression all still begin at zero.
  for(int k=-int(wc>.003);k<64;k++){
    T*=mix(1.,shade,k==0);
#endif
    if(float(k)>=K+kc||T<.015)break;
    bool cor=float(k)<kc;
    float L=Ls+float(k)-kc,dl=L-ph,n=nb+L;
    // Foreground and end fades have zero weight here. Corolla rings set their own dl below.
    if(throat==0.||(!cor&&dl>=deep))break;
    if(!cor&&dl<=-1.6)continue;
    float sL,r,zs,zl,zv=1.,Wl=W,mgl=mg,aC=1.,swl=0.,hwf=1.,cjl=-1.,zC0=0.;vec2 pl;
#ifndef PHONE
    bool front=k<0;
#endif
    if(cor){
      // v21 a ring of the corolla: its own scale, centre, identity and beat swell; from here on it is a crown like the others
      cjl=jT-float(k);float ca;vec2 cc;gRing(cjl,ca,n,aC,cc,swl,hwf);
#ifndef PHONE
      ca=mix(ca,0.,front);cc=mix(cc,.78*cam,bvec2(front));n=mix(n,part,front);
      aC=mix(aC,wc,front);swl=mix(swl,0.,front);
#endif
      dl=-.5;pl=p0-cc;r=length(pl)+1e-6;zs=log(r);zl=zs-ca-bassB*.055;zv=exp(-ca);Wl=gcW;mgl=.02;zC0=ca+.5*gcW;
#ifndef PHONE
      zC0=mix(zC0,zs,front);zl=mix(zl,0.,front);
#endif
    }else if(dz==0.){
    sL=exp(-D*dl);
    float par=(1.-sL*(1.-.16*smoothstep(0.,5.,dl)))*(1.+.1*smoothstep(1.5,-1.2,dl));
    pl=p0-cam*par;                                         // layered parallax: outer foreground petals separate gently from deep receding rings
    r=length(pl)+1e-6;
    zs=log(r);
    zl=zs+D*dl-bassB*.055;zC0=.5*W-D*dl;
    }else{                                                 // v13: the crown's distance with the camera pulled
      zv=max(exp(D*dl)+dzP,1e-3);sL=1./zv;pl=p0-cam*(1.-sL);r=length(pl)+1e-6;zs=log(r);zl=zv<.08?-1e9:zs+log(zv)-bassB*.055;zC0=.5*W-log(zv);
    }
    if(zl<-mgl||aC<.004)continue;
    // For a displaced camera, r*zv = length((p0-cam)*zv + cam) + epsilon*zv.
    // Once that radius is growing past the last possible band it cannot return.
    if(!cor&&dz!=0.&&(phy||dz>0.)&&zl>W+mg+.01&&dot(pl,p0-cam)>0.)break;
    float isCor=float(cor);
    // (8 Dec) the crown's bloom: crowns born after the last section change (they rise out of the core) carry the new one, so a
    // re-bloom flows outward crown by crown. Its kinds of petal, where the second kind sits, its print, its colour story, its arm step
    float eC=gEp-1.+mix(step(gNs,n),step(gNs-7.,(-n-uM1[0].x)*14.29),isCor);
#ifndef PHONE
    eC=mix(eC,part+2.,front);
#endif
    vec4 eh=gEpH(eC);
    int eAr=int(mod(eC,6.)+.5);
#ifdef PHONE
    vec4 eK=GARCH[eAr];float widthK=GAHW[eAr];
#else
    // The six bloom profiles are constant. Avoid two dynamic table reads
    // (and their selection branches) on every pass through the crown loop.
    vec4 low=gOneHot(float(eAr),0.);
    vec2 high=step(abs(vec2(4.,5.)-float(eAr)),vec2(.5));
    vec4 eK=mat4(GARCH[0],GARCH[1],GARCH[2],GARCH[3])*low+GARCH[4]*high.x+GARCH[5]*high.y;
    float widthK=dot(low,vec4(1.,1.,1.05,1.3))+high.x+high.y;
#endif
    float ePr=floor(fract(eh.y*6.7)*5.),eSt=floor(eh.z*5.),eBw=1.+floor(fract(eh.z*7.7)*2.),eNs=step(.5,fract(eh.w*3.7));
    vec3 so=mix(mix(vec3(0.,.5,0.),vec3(0.,.333,.667),step(.5,eSt)),mix(mix(vec3(0.,.09,.5),vec3(0.,.27,0.),step(2.5,eSt)),vec3(0.,.6,.18),step(3.5,eSt)),step(1.5,eSt));
    float sm=3.-step(eSt,.5)-step(abs(eSt-3.),.5),sb=mod(floor(n/eBw),sm),sb2=mod(sb+1.,sm);
    gFamS=dot(so,vec3(step(sb,.5),step(abs(sb-1.),.5),step(1.5,sb)));gFamR=dot(so,vec3(step(sb2,.5),step(abs(sb2-1.),.5),step(1.5,sb2)));
    float cSg=1.-2.*step(.5,mod(n,2.));
    float eSp=cSg*(1.2+1.1*step(.6,fract(eh.w*9.1)));   // (10 Dec) every bloom turns crown against crown
    float armK=3.+2.*step(.34,fract(eh.z*3.3))+3.*step(.67,fract(eh.z*3.3));
    float Ne=mix(clamp(floor(N*eK.w*(1.+.25*eNs)+.5),8.,42.),gcN,isCor);
    if(!cor&&!phy)Wl=W*N/Ne;
    if(zl>Wl+mgl)continue;
    float snS=smoothstep(.18,.82,.5+.5*cos((n-uM2[2].x)*PI*.5));
    float kp=exp(-sq2((zC0-ringZ)*1.7))*ringEnv*mix(uKick,bassB,.55);   // the beat ring punches each crown it passes, ring by ring outward
    float eZ=mix(1.,smoothstep(W+mg,W-.12,zl),float(dz>0.)*(1.-isCor));
    vec2 rad=pl/r,tng=vec2(-rad.y,rad.x);
    float apl=gAtan(pl.y,pl.x);
    float ang=apl+fract(n*.381966)*TAU+rot0+uMT*spin*eSp*(.6+.8*h11(fract(n*.0137)*91.+.3))+cSg*mix(uM1[0].y*.05,gcSn,isCor);
    float armA=zs*2.2*sign(tw+1e-3)-armPh*TAU,crest=smoothstep(.25,1.,cos(armK*apl+armA));
    // (10 Dec) the petals open on the kick and close again between beats (kO: the kick, eased in JS so it never flickers)
    float hw=.25*widthK*(1.+.4*bloom-.5*close)*(1.+.13*bassB+.15*sin(uMT*.12+n*.73))*hwf*(1.+.34*kp)*(1.+.42*flash*snS)*(1.+.34*bassB*crest)*(.9+.29*kO);
    vec2 g;float d,a2,zcen,h,u,arm,armN;
    float ch=fract(n*.0731)*113.;
    if(phy&&!cor){
      // golden-angle phyllotaxis in log-polar space: floret j sits at z = j*kf, angle = j * 137.5 deg.
      // The lattice is reduced with the consecutive Fibonacci pair (Fa,Fb); the top petal is the innermost cover.
      float up=eNs*step(Fa,20.),Fa2=mix(Fa,Fb,up),Fb2=mix(Fb,Fa+Fb,up),kf2=TAU/(2.236068*Fa2*Fb2);
      mat2 Bi2=inverse(mat2(Fa2*kf2,Fa2*.381966011-floor(Fa2*.381966011+.5),Fb2*kf2,Fb2*.381966011-floor(Fb2*.381966011+.5)));
      float pinv2=1./max(sqrt(max(kf2*TAU*1.155,1e-6))*.88,1e-4);
      vec2 P=vec2(zl,ang/TAU+zl*tw*.19);
      vec2 uv=Bi2*P;vec2 i0=floor(uv+.5);
      // Score all nine neighbours without branching around individual lenses.
      // Hits come first, ordered by floret index (a small integer, always below
      // 65536 in this band). Misses have nonnegative distance. Keep the first tie.
      float best=1e9,idx=0.;
#ifdef PHONE
      for(int j=0;j<9;j++){
#else
      for(int j=GT0;j<9;j++){
#endif
        vec2 cc=i0+vec2(float(j-3*(j/3))-1.,float(j/3)-1.);
        float jn=Fa2*cc.x+Fb2*cc.y;
        float jz=jn*kf2;
        vec2 df=P-vec2(jz,jn*.381966011-floor(jn*.381966011));
        df.y-=floor(df.y+.5);
        vec2 e=vec2(df.x,df.y*TAU)*pinv2;
        float sz=mix(1.25,.92,min(jz/W0,1.))*bs;
        float dj=lensD(e*sz,hw);
#ifdef PHONE
        float score=dj<.5*px/r*pinv2*sz?jn-65536.:dj;
        if(jz<0.||jz>W)score=1e9;
        idx=score<best?jn:idx;best=min(score,best);
#else
        float score=mix(dj,jn-65536.,dj<.5*px/r*pinv2*sz);
        score=mix(1e9,score,abs(jz-.5*W)<=.5*W);
        idx=mix(idx,jn,score<best);best=min(score,best);
#endif
      }
      // Rebuild the winning coordinates once. Only a hit supplies the arm and seed.
      float bn=best<0.?idx:1e9;
      zcen=idx*kf2;u=clamp(zcen/W0,0.,1.);
      vec2 df=P-vec2(zcen,idx*.381966011-floor(idx*.381966011));
      df.y-=floor(df.y+.5);
      vec2 be=vec2(df.x,df.y*TAU)*pinv2*(mix(1.25,.92,u)*bs);
      g=mix(be,vec2(9.,0.),step(1e8,best));
      a2=px/r*pinv2*mix(1.25,.92,u)*bs;
      h=h11(fract(bn*.61803399)*97.+ch);
      arm=mod(bn,Fa2);armN=Fa2;
    }else{
      float rsl=mix(Ne/TAU*1.2,gcRs,isCor),Nl=Ne;
#ifndef PHONE
      rsl=max(.01,rsl);Nl=max(1.,Nl);
#endif
      vec2 q=vec2(zl*rsl,ang/TAU*Nl);
      float row=floor(q.x);
      q.y+=q.x*tw+row*mix(stag,gcStag,isCor);
      vec2 cid=vec2(row,mod(floor(q.y),Nl));
      vec2 f=fract(q)-.5;
      u=clamp(row/max(mix(Rr,gcRr,isCor)-1.,1.),0.,1.);
      h=h21(cid+vec2(ch,fract(n*.0377)*71.));
      arm=cid.y;armN=Nl;
      float sz=mix(mix(1.3,GCS0,isCor),GCS1,u)*bs;
      g=f*sz;a2=px/r*rsl*sz;zcen=(row+.5)/rsl;
#ifndef PHONE
      g=mix(g,wg,bvec2(front));a2=mix(a2,wa,front);h=mix(h,wh,front);zcen=mix(zcen,zs,front);
      arm=mix(arm,wh*10.,front);armN=mix(armN,10.,front);u=mix(u,.15,front);
      gFamS=mix(gFamS,wf,front);gFamR=mix(gFamR,wf+.38,front);
      hw=mix(hw,ww*(1.+.13*kp+.14*flash*snS-.21*close),front);
#endif
    }
    // (10 Dec) the petal's kind by where it is: the bloom's inner kind deep in the throat, its middle kind, its outer kind at the rim; a crown
    // unfolds from one into the next as it rises. Each ring of the corolla takes the next of the three, so the rings can be counted.
    float zrow=zcen-mix(D*dl,log(max(zv,1e-4)),float(dz!=0.));
    // The existing mid wave flexes each row in turn. Keep the eye anchored
    // and let the tips lead, using the same eased phase as the colour.
    float roll=sin(zrow*1.55-midPh*TAU);
    g.y-=.072*midE*roll*(g.x+.27);
    float kPos=2.*(1.-clamp((-zrow-.15)/2.2,0.,1.));
    float kSeg=step(1.,kPos),useB=(1.-isCor)*smoothstep(.3,.7,kPos-kSeg);
    float kA=mix(eK.x,eK.y,kSeg),kB=mix(eK.y,eK.z,kSeg);
    if(cor){
      float band=mod(n,3.);
      kA=mix(mix(eK.z,eK.y,step(.5,band)),eK.x,step(1.5,band));
      kA+=6.*step(abs(kA-1.),.5)-2.*step(abs(kA-5.),.5);   // broad petals only in the corolla
#ifndef PHONE
      kA=mix(kA,wknd,front);
#endif
    }
    vec4 wA=mix(gOneHot(kA,0.),gOneHot(kB,0.),useB),wB=mix(gOneHot(kA,4.),gOneHot(kB,4.),useB);
    vec3 profile=gKind(g,hw,wA,wB,a2);
    d=profile.x;
    float ins=smoothstep(a2,-a2,d),far=smoothstep(.22,.7,a2);
    float inkW=a2*1.6+.003,insO=smoothstep(a2,-a2,d-inkW);
    if(insO<=.001&&far<.01)continue;
    vec4 kpp=gKP(wA,wB);
    float lf=kpp.w;     // leaf-like: these keep the eye, the rosettes, the lace and the pearls
    float row=zcen*3.3;
    // spectrum by radius: the petal's screen radius picks its band (rim = bass, core = treble)
    float tb=mix(clamp(-zrow/3.,0.,1.),fract(n*.381966+.13),isCor);
    float sp=spec(.03+.8*tb);
    float spx=cor?sp:spec(.03+.8*clamp(-zs/3.,0.,1.));          // per-pixel band: concentric equaliser rings
    // per-band onsets by the same radius map: outer rows flash to the bass, middle rows to the low-mids and mids,
    // inner rows to the presence and highs (rims and veins only: light, never geometry; zero in silence)
    float bz=3.*tb;
    float onB=mix(mix(uO1.y,uO1.w,smoothstep(.4,1.2,bz)),mix(uO2.y,uO2.z,smoothstep(2.,2.8,bz)),smoothstep(1.2,2.,bz));
    onB=max(onB-onM,0.);                                    // only what rises above the broadband onset: no kick strobe
    // At long distance the last few crowns are only pixels across. Keep their colour
    // through the change to area coverage, without spreading light into the gaps.
    float fg=exp(-max(dl,0.)*(.18-.095*pulled*smoothstep(.055,.28,a2)));
    float fgSep=smoothstep(2.6,-.2,dl);
    // rolling luminous mid iridescent wave gliding smoothly from funnel heart toward outer rim
    float midWave=(.055+.15*midE)*sin(zrow*1.55-midPh*TAU+h*1.4);
    float midCrest=smoothstep(.15,.95,.5+.5*roll);
    vec3 dpc=gp(h*.4+row*.06+n*.093+hue+midWave*.45);
    vec3 tip=gp(h*.4+row*.06+n*.093+hue+.12+.1*u+midWave);
    // light floor (this pass): in a quiet passage the flower used to go dark (a third of the frame black), because
    // every petal term is proportional to the spectrum. The floor is keyed to the smoothed level and added, not
    // clamped, so it eases in and out with the music (no kink), loud frames keep their full spectrum response and
    // only quiet ones are lifted (by .52); the concentric equaliser rings and the onset flashes keep their range.
    float en=(.3+.52*lift+1.5*sp*sp*uDose)*G*(1.+.58*bloom+.12*bassB)*(1.+.26*flash*(.5+.5*cos(n*PI)));
    // shading from the petal SDF: a rounded body with a creased midrib and fine striations
    const vec2 E=vec2(-.27,0.);const float ER=.085;
    vec2 Ek=vec2(kpp.x,0.);float ERk=kpp.y;
    vec2 ge=(g-Ek)*vec2(1.,1.25);float er=length(ge)+(1.-step(.001,ERk))*9.;ERk=max(ERk,1e-3);
    // Black ink still occludes, and distant petals still use the mean colour.
    // Keep eye coverage for the portal, but skip lighting discarded by either mask.
    float ew=smoothstep(ERk+a2,ERk-a2,er);
    vec3 c=vec3(0.);
#ifdef PHONE
    if(ins>0.&&far<1.){
#endif
    float hwK=hw*kpp.z;
    float s=clamp(-d/max(hwK,1e-3),0.,1.);
    vec2 gd=profile.yz/max(length(profile.yz),1e-5);
    float slope=(1.-s)/sqrt(max(s*(2.-s),.03));
    float lodS=smoothstep(.12,.03,a2);
    vec2 nxy=gd*slope*1.1-vec2(0.,sign(g.y))*.45*exp(-abs(g.y)*30.)+vec2(0.,cos(g.y*70.)*.25*lodS);
    vec3 nrm=normalize(vec3(nxy,1.));
    vec3 Ll=vec3(dot(Lk.xy,rad),dot(Lk.xy,tng),Lk.z);
    float dk=max(dot(nrm,Ll),0.);
    float spc=pow(max(dot(nrm,normalize(Ll+vec3(0.,0.,1.))),1e-5),40.);
    float dc=max(dot(nrm,normalize(vec3(-1.,0.,-.25)))+.45,0.)/1.45;
    float fres=sq2(1.-nrm.z);
    float grad=smoothstep(-.5,.48,g.x);
    float big=isCor*smoothstep(.02,.005,a2);
    vec3 opalRimC=gp(h*.4+.36+fres*1.1+g.x*.2+hue+midWave);
    float snWave=exp(-sq2((zs-snPos)*1.45))*snAmp;
    vec3 snOpal=mix(opalRimC,vec3(1.,.86,.56),.48*(1.-.65*isCor));
    c=mix(dpc*.09,tip,grad*grad)*en*(.45+.75*dk)*(1.-.45*big);
    // subtle translucent stained-glass venation & backlit botanical ribbing (mid-funnel & close-up, seamlessly yielding to v20b leaded cells)
    float ayB=abs(g.y),vvB=(g.x-1.3*ayB)*7.5;
    float vLod=smoothstep(.046,.014,a2)*(1.-far);
    float vBody=smoothstep(.018,.095,-d)*smoothstep(ERk*1.12,ERk*1.75,er)*vLod;
    c*=1.+.11*sin(vvB*TAU)*vBody;
    float vThread=smoothstep(a2*1.35+.0028,0.,abs(fract(vvB)-.5)*.0813)*smoothstep(.012,.034,ayB)*vBody;
    c+=gp(.48+h*.22+midWave*.8)*vThread*(.28+.24*midE*midCrest)*grad*en*(1.+.65*onB+.55*lift)*(1.-.5*smoothstep(.0125,.0068,a2*GTPM));
    c+=mix(coreC,heartWarm,.45)*dc*.36*en*exp(-r*eE*2.)*(1.+.9*bassB);              // warm core light catches inner slopes
    c+=(mix(tip,vec3(1.),.4)*(.35+.5*uHigh)+tip*(.6*uHigh*pbZ+2.*airX*(1.+.8*pbZ)))*spc*lodS*en;    // lacquer highlight (v12: the air band polishes it)
    c+=mix(tip,opalRimC,.45)*sq2(sq2(1.-s))*(.24+.45*uLevel+.18*bassB)*exp(-r*eE*1.45)*en;    // opalescent subsurface glow through thin edges
    float rimSheen=(fres*.55+sq2(1.-s)*.38)*smoothstep(-.46,.4,g.x)*(1.-far);
    c+=opalRimC*rimSheen*(.22+.34*midE*(.5+.5*midCrest)+.22*lift)*(.55+.65*en)*(.75+.3*fgSep);
    float rid=abs(fract(d*11.-uMT*.6)-.5);
    c+=tip*smoothstep(.12,.0,rid)*.3*grad*en*smoothstep(.5,.15,a2*11.)*(1.+(1.2*uB1.z+2.2*midO)*(1.+1.2*ornZ));
    // smooth mid-wave highlight gliding gracefully from heart to rim across petals
    float midSel=smoothstep(.42,.92,.5+.5*sin(h*TAU*5.13+midPh*TAU-zrow*1.4));
    c+=mix(tip,opalRimC,.35)*grad*grad*(midO*1.35+midE*.65*midCrest)*midSel*en*(1.-.5*big);   // (10 Dec) the mids roll a brighter wave of colour from heart to rim
    c+=gp(h*.4+.62)*orn(g*vec2(2.4,4.)+vec2(.3,0.),a2*4.,h)*grad*en*(.35+.95*hatSig+.6*lift);
    float vein=abs(g.y)*(1.+abs(g.x)*1.9);
    float midSheath=smoothstep(.022+a2,0.,vein);
    float midCore=smoothstep(.007+a2*.85,0.,vein)*smoothstep(-.34,.35,g.x)*smoothstep(ERk*1.05,ERk*1.55,er);
    c+=gp(.5+h*.2+midWave*.6)*midSheath*grad*.62*en*(1.+1.1*uHit+1.3*onB+.85*lift+1.1*flash*snS+1.2*snWave+1.4*swl);
    c+=mix(opalRimC,vec3(1.,.94,.82),.32)*midCore*.48*en*(1.+.7*midE+.9*snWave+.8*hatSig);
    float rimL=smoothstep(a2*2.,0.,abs(d+.015))+.55*big*smoothstep(a2*1.5,0.,abs(d+.075));
    // Hats catch short stretches of the opal rim, highs sustain the whole outline.
    float rimHat=hatSig*smoothstep(.18,.86,.5+.5*sin(h*TAU*6.17+g.x*5.+uMT*3.2));
    c+=mix(gp(h*.4+.45+.22*rimHat),opalRimC,.28)*(rimL*(1.+1.6*uHigh+1.2*airX)+fres*.3)*(.3+.78*lift+1.35*spx*spx*uDose*G+.25*uHit+.22*bassB+.95*onB+1.2*flash*snS+1.1*swl);
    c+=mix(opalRimC,vec3(1.,.95,.86),.19)*rimL*rimHat*1.1*(.45+.75*en)*lodS;
    // nested rosettes: the petal's eye is the heart of a smaller chrysanthemum whose petals fill this one,
    // each of those has its own eye and rosette, and so on down to the pixel
    vec3 nc=vec3(0.),nk=vec3(0.);
#if HD>=1
    {
#else
    if(d<0.){
#endif
      vec2 ff=g;float fa=a2,wgt=1.,lvh=h;
      for(int lv=0;lv<16;lv++){
        if(float(lv)>=NL*lf)break;
        vec2 gg=(ff-E)*vec2(1.,1.25);float rr=length(gg)+1e-5;
        float N2=10.+floor(lvh*4.),rs2=N2/TAU*1.2;
        float aq=fa*rs2/rr*GTPM;
        if(aq>.4)break;
        vec2 q2=vec2(log(rr/ER)*rs2-tr*.5,gAtan(gg.y,gg.x)/TAU*N2);
        float rw=floor(q2.x);q2.y+=rw*.5;
        vec2 f3=(fract(q2)-.5)*1.12;
        float d3=lensD(f3,.24);
        float lodq=smoothstep(.4,.12,aq)*smoothstep(ER,ER*1.4,rr);
        float line=smoothstep(aq*1.5,0.,abs(d3));
        float fil=smoothstep(aq,-aq,d3)*smoothstep(-.5,.5,f3.x);
        float e3=length((f3-E)*vec2(1.,1.25));
        vec3 lc=pal(lvh*.3+.62+float(lv)*.17+hue);
        nc+=lc*(line*(1.4+.9*big)+fil*(.3-.2*big)+smoothstep(ER*.8+aq,ER*.8-aq,e3)*(.5+1.2*sp))*lodq*wgt;
        // v22 the florets as jewels: an inset enamel line in the complementary colour, and a jewel pip at each floret's tip that the hats glint smoothly
        float fin=smoothstep(.13,.06,aq)*lodq*wgt*step(d3,0.);
        if(fin>.003){
#if HD>=1
          // Ink just under the enamel and its pip, where the nested petals can resolve it.
          float cut=1.-smoothstep(.077,.155+aq,abs(d3+.075));
          c*=1.-.66*cut*fin*engraving;
#endif
          float hf=h21(vec2(rw,mod(floor(q2.y),N2))+lvh*17.),hsel=hatSig*smoothstep(.42,.92,.5+.5*sin(hf*TAU*7.31+uMT*3.6+tr*1.4));
          nc+=pal(lvh*.3+.12+float(lv)*.17+hue)*smoothstep(aq*1.3,0.,abs(d3+.075))*smoothstep(-.35,-.1,f3.x)*fin*(.75+1.45*hsel);
          float pip=smoothstep(.085+aq,.085-aq,length((f3-vec2(.21,0.))*vec2(1.,1.2)));
          nk+=mix(lc,vec3(1.),.3)*pip*fin*(.45+3.1*hsel);
        }
        if(d3>0.)break;
        ff=f3;fa=aq*1.12/GTPM;wgt*=.8;lvh=fract(lvh*7.13+rw*.31);
      }
    }
    // v12: vocal / lead attacks (presence onsets above the broadband onset) flare the nested rosettes inside every petal
    c+=nc*smoothstep(0.,-.05,d)*(.25+grad)*en*(.5+(.8*uMid+2.2*presO)*(1.+.8*pbZ)+.8*lift)*(1.+.18*float(min(HD,4)));   // nested rosettes take the family once, after the loop
    c+=nk*smoothstep(0.,-.03,d)*(.4+.9*en);
    // v22 lace: a row of fine scallops hangs inside the rim of every petal large enough to show it, a seed bead in each scallop (the mids light them, the hats glint on the beads)
    {
      float sll=smoothstep(.015,.007,a2)*smoothstep(ERk*1.5,ERk*1.9,er)*ins*lf;
      if(sll>.003){
        float hwc=max(hw,1e-3),Rb0=(.2209/hwc+hwc)*.5,bt0=gAtan(g.x,abs(g.y)+Rb0-hwc)*Rb0/.068,sf=fract(bt0)-.5,si=.056+.016*float(HD);
        float lw=smoothstep(a2*1.2,0.,abs(length(vec2(sf*.068,d+si))-.034))*smoothstep(a2,-a2,d+si);
        float sd=smoothstep(.0065+a2*.7,.0065-a2*.7,length(vec2(sf*.068,d+si+.016)));
        float ssel=hatSig*smoothstep(.4,.9,.5+.5*sin(h21(vec2(floor(bt0),h*53.+sign(g.y)))*TAU*5.3+uMT*3.4+tr*1.4));
        c+=gp(h*.4+.45)*(lw*.55*(1.+1.4*uB1.w+2.*midO)+sd*(.9+1.1*uB1.w+2.8*ssel))*sll*(.35+.9*en);
      }
    }
    // v20b petal-surface ornament, drawn in the petal's own coordinates and sized by the pixel. At High it is held back until the wheel zooms in (the default framing
    // at High is the look the owner loves and is untouched); from Native up it is there at zoom 1 wherever a petal is large enough. In the realm's own language:
    // single palette colours on the dark lacquer, no white. Pinnate veins sweep from the midrib toward the tip, a second set between them as the petal grows; then
    // cross veins close cells, a third of them glazed like stained glass; the rim line becomes a string of pearls, every third one a larger pearl, all in the rim's own colour.
    {
#if HD>=1
      float oa=a2*GTPM,ov=smoothstep(.0125,.0068,oa);
#else
      float oa=a2,ov=smoothstep(.0125,.0068,oa)*max(smoothstep(1.05,1.55,uZoom),ornZ);
#endif
      if(ov>.003&&ins>.01){
        float ov2=smoothstep(.0066,.0036,oa),ov3=smoothstep(.0056,.003,oa);
        float ay=abs(g.y),vv=(g.x-1.3*ay)*7.5,vf=abs(fract(vv)-.5),vg=.5-vf,body=smoothstep(.025,.11,-d)*smoothstep(ERk*1.25,ERk*1.9,er);
        vec3 Cv=gp(.5+h*.2+midWave*.6);
        float vl=max(smoothstep(oa*1.2+.0016,0.,vf*.0813),ov2*.8*smoothstep(oa*1.2+.0011,0.,vg*.0813))*smoothstep(.01,.03,ay)*body;
        c+=Cv*vl*(.75+.65*big)*en*(.35+.65*grad)*ov*(1.+1.4*onB+.95*flash*snS+1.1*snWave+1.2*swl);
        if(ov3>.003){
          float v2=vv*2.,ck=floor(v2),cy=ay*24.+ck*.37,cf=abs(fract(cy)-.5),hcl=h21(vec2(ck,floor(cy))+h*31.+sign(g.y)*7.);
          c+=Cv*smoothstep(oa*1.2+.001,0.,cf*.0417)*.3*en*grad*ov3*body;
          // glazed cells: the air band and the hats light them, cell by cell
          c+=gp(h*.4+.62+hcl*.22+hue+midWave*.5)*step(.66,hcl)*smoothstep(.46,.3,max(abs(fract(v2)-.5),cf))*body*ov3*en*(.3+.5*airX+1.7*hatSig*step(.86,hcl));
        }
        float hwc=max(hw,1e-3),Rb=(.2209/hwc+hwc)*.5,bt=gAtan(g.x,ay+Rb-hwc)*Rb/.056,bi=floor(bt),big=step(mod(bi,3.),.5),br=.0125+.0065*big;
        float bd=length(vec2((bt-bi-.5)*.056,d+.02)),bq=clamp(bd/br,0.,1.);
        vec3 bc=gp(h*.4+.45+.09*big)*(.35+1.2*sqrt(max(1.-bq*bq,0.)))*(.2+1.05*en)*(1.+.5*big)*(1.+1.6*hatSig*big*step(.5,fract(bi*.381966+h*5.))+.9*onB);
        c=mix(c,bc,smoothstep(br+oa,br-oa,bd)*ov*.92*lf);
      }
    }
    // (8 Dec) prints, trim and dew. Some blooms print a pattern on about half their petals (beads down the midrib, chevrons, a small
    // flower, pinstripes) in the next family's colour, crisp on the lacquer, lit by the mids; the second kind of petal wears a trim
    // line inside its rim that snaps bright with the snare; dew beads stand on some leaf-like petals and flash on the hats.
    // Lines are never thinner than about a pixel and a half; all of it fades out by footprint before it could turn to speckle.
    {
      float lw=max(a2*.75,.011),inr=smoothstep(-.015,-.04,d)*smoothstep(ERk*1.15,ERk*1.45,er)*ins;
      float pl=smoothstep(.024,.012,a2)*step(.5,ePr)*step(.42,fract(h*3.71+useB*.5))*inr;
      if(pl>.003){
        float cx=floor((g.x+.13)/.11),fx=g.x+.13-(cx+.5)*.11;
        float pD=smoothstep(lw*.5,-lw*.5,length(vec2(fx,abs(g.y)-mod(cx,2.)*.075))-(.03-.003*cx))*step(0.,cx)*step(cx,3.5);
        float pC=smoothstep(lw*1.3,lw*.3,abs(fract((g.x-1.25*abs(g.y))*6.5)-.5)/6.5)*smoothstep(-.16,-.1,g.x)*smoothstep(.42,.33,g.x);
        vec2 qf=g-vec2(.13,0.);float rf=length(qf),af=gAtan(qf.y,qf.x),rp=.07*(.4+.6*abs(cos(2.5*af+uMT*.3)));
        float pF=max(smoothstep(lw*1.3,lw*.3,abs(rf-rp))*step(rf,.08),smoothstep(.022+a2*.5,.022-a2*.5,rf));
        float pS=smoothstep(lw*1.2,lw*.2,abs(fract(abs(g.y)/.055+.5)-.5)*.055)*smoothstep(-.18,-.08,g.x)*step(.03,abs(g.y));
        float pm=dot(gOneHot(ePr,1.),vec4(pD,pC,pF,pS));
        c=mix(c,gpS(h*.25+.3,gFamR)*(.5+.75*en)*(1.+.9*midE*midCrest+.8*onB+.5*hatSig),pm*pl*.92);
      }
      // (10 Dec) the corona: threads banded across in the next family, like a passion flower's filaments
      float bnd=smoothstep(-a2*1.6,a2*1.6,abs(fract(g.x*3.2+.3)-.5)-.25)*wB.y*smoothstep(.05,.02,a2)*ins;
      if(bnd>0.)c=mix(c,gpS(h*.3+.55,gFamR)*(.55+.8*en)*(.62+.55*dk)*(1.+.8*midE*midCrest),bnd*.72);
      float trim=smoothstep(lw*.9,lw*.1,abs(d+.042))*useB*smoothstep(.028,.014,a2)*ins;
      if(trim>0.)c=mix(c,gpS(h*.3+.5,gFamR)*(.45+.8*en)*(1.+1.4*flash*snS+.8*kp),trim*.88);
      float dsel=step(.55,fract(h*5.37))*lf*smoothstep(.017,.009,a2)*inr;
      if(dsel>.003){
        vec2 b1=g-vec2(.27,.065),b2=g-vec2(.12,-.09),b3=g-vec2(.03,.1*sign(fract(h*9.1)-.5)),bv=b1;
        bv=length(b2)<length(bv)?b2:bv;bv=length(b3)<length(bv)?b3:bv;
        float rd=.034,bl=length(bv)/rd,cov=smoothstep(1.+a2/rd,1.-a2/rd,bl),dome=sqrt(max(1.-bl*bl,0.));
        float hs=hatSig*smoothstep(.3,.9,.5+.5*sin(h*TAU*4.3+uMT*3.3+tr*1.4+bv.x*20.));
        vec3 dw=mix(tip,vec3(1.),.2)*(.2+.55*dome)*(.5+en)+vec3(1.)*smoothstep(.42,0.,length(bv/rd-vec2(-.3,.35)))*(.3+2.6*hs+.8*airX);
        c=mix(c,dw,cov*dsel*.9);
      }
    }
    // the maker's seal: on a rare petal a line of seed pearls is set beside the midrib (too fine to read until the camera comes close); after a drop one petal's
    // seal catches the light for a moment, a different petal every time
    {
      float sfl=step(abs(h-fract(uM1[0].z*.618+.21)),.012)*smoothstep(.02,.2,shock)*smoothstep(.9,.55,shock);
      if((sfl>0.||h>.982)&&ins>.01){
        float cs=cor&&sfl<=0.?.008:.0095,la=a2/cs,slod=smoothstep(1.6,1.,la);
        if(slod>.003){
          vec2 sq=(g-vec2(-.17,.014))/cs;
          float ink=seal(sq)*smoothstep(.62,.3,length(fract(sq)-.5));
          c=mix(c,mix(gp(h*.4+.45+.08*sfl),vec3(1.),.3)*(1.+1.5*sfl+.6*en),ink*slod*(.85+.15*sfl)*smoothstep(-.012,-.03,d));
        }
      }
    }
    if(ew>0.){
      float eg=clamp(er/ERk,0.,1.);
      vec3 jc=gp(h+.55)*(.3+1.6*sp)*(1.-.8*eg*eg);                       // the eye: a cut jewel
      jc+=gp(h+.85)*smoothstep(.62,.86,eg)*smoothstep(1.,.88,eg)*(.8+1.3*hatSig);
      jc+=vec3(1.)*smoothstep(.32,.0,length(ge/ERk-vec2(-.3,.38)))*(.4+.6*uHigh+1.15*hatSig);   // hats glint smoothly in the eye jewels
      c=mix(c,jc,ew);
    }
    // v22 the eye's setting: a wire and ten beads in the florets' own colour round every eye; the bass breathes them, the hats glint on them
    {
      float bzl=smoothstep(.017,.008,a2);
      // The bead disc and wire cannot reach beyond this radius, including AA.
      if(bzl>.003&&length(ge)<ERk*1.3+.018+a2*1.2+.001){
        float an=floor(gAtan(ge.y,ge.x)*(10./TAU)+.5)*(TAU/10.);
        vec2 bp=(ge-ERk*1.3*vec2(cos(an),sin(an)))/.018;float bl2=length(bp),pa=a2/.018;
        vec3 bcl=pal(h*.3+.62+hue);
        vec3 bead=bcl*(.3+.9*sqrt(max(1.-bl2*bl2,0.)))*(.55+.45*smoothstep(1.,.72,bl2))*(.6+en)*(1.+1.3*mix(uKick,bassB,.55))+vec3(1.)*smoothstep(.45,0.,length(bp-vec2(-.35,.35)))*(.2+1.2*hatSig);
        c=mix(c,bead,smoothstep(1.+pa,1.-pa,bl2)*bzl*.95);
        c+=bcl*smoothstep(a2*1.2,0.,abs(er-ERk*1.1))*bzl*.6*(.5+en)*(1.+.75*mix(uKick,bassB,.55));
      }
    }
    c+=vec3(1.)*smoothstep(.022,0.,er)*(.3+.95*mix(uKick,bassB,.55));
    // v12 treble glitter (light only, zero in silence): hats glide smooth diamond glints across petal tips & rims; air keeps tips twinkling
    {vec2 gt=(g-vec2(.21,0.))*vec2(1.,1.5);float sr=length(gt),pw2=max(a2,.002);
     float star=exp(-sr*sr*260.)+.5*exp(-sr*5.)*(exp(-abs(gt.y)/pw2*.6)+exp(-abs(gt.x)/pw2*.6));
     float selH=smoothstep(.42,.92,.5+.5*sin(h*TAU*7.31+uMT*3.5+tr*1.4)),selA=step(.5,fract(h*3.17+.5))*(.55+.45*sin(uMT*5.+h*47.));
     float hz=selH*hatSig,az=selA*airX;
     c+=mix(tip,vec3(1.,.96,.88),.32)*(star*(1.65*hz+1.3*az)*lodS+rimL*1.05*hz+smoothstep(.12,.0,rid)*grad*.9*az*smoothstep(.5,.15,a2*11.))*(.5+en)*(1.+.6*pbZ);}
    // beat ring and drop shockwave light the petals they pass
    c+=ringC*exp(-sq2((zs-ringZ)*2.6))*ringEnv*(.14+.78*mix(uKick,bassB,.55))*en;
    // spiral arms (one parastichy family) light up and sweep round: snares glide a velvet golden-opal ripple outward along the Fibonacci arms
    float armL=smoothstep(.32,1.,cos(armK*apl+armA))*(.58+.42*cos(TAU*arm/max(armN,1.)*2.));
    float arm1=smoothstep(.4,.95,cos(apl+armA/3.));
    c+=mix(tip,snOpal,.35+.45*arm1*min(1.,flash+snWave))*armL*(.05+(.42+1.05*arm1)*flash*.65+(.55+1.35*arm1)*snWave+.52*uBuild)*(.3+grad)*en*(cor?.5:1.);
    c+=mix(shockC,vec3(1.),.5)*exp(-sq2((zs-shZ)*2.5))*shock*(1.-shock)*4.;
#if HD>=1
    if(T>.04&&ins>.01&&far<.95){
      float lof=1.-far;
      // engraved relief, more octaves per tier; the pixel footprint decides how many actually exist
      vec2 qr=g*vec2(5.,14.)+h*vec2(37.,91.);
      vec3 relief=gtRelief(qr,a2*14.*GTPM);
      float r0=relief.x;
      vec3 nb=normalize(vec3(nxy-relief.yz*.31*lof,1.));
      float dkb=max(dot(nb,Ll),0.),spb=pow(max(dot(nb,normalize(Ll+vec3(0.,0.,1.))),1e-5),40.);
      c*=mix(1.,.86+.38*r0,.75*lof);
      c+=mix(dpc*.09,tip,grad*grad)*en*.75*(dkb-dk)*lof+(mix(tip,vec3(1.),.4)*(.35+.5*uHigh)+tip*2.*airX)*(spb-spc)*lodS*en*lof;
      // gold cloisonne lines following the petal outline, one more line per tier
      float bv=-d/.016,bk=floor(bv+.5);
      float bl=smoothstep(a2*1.4*GTPM+.0018,0.,abs(bv-bk)*.016)*step(1.,bk)*step(bk,float(2+HD))*smoothstep(.05,.014,a2*GTPM);
      float opx=a2*GTPM;
      float chase=engraving*(1.-smoothstep(.004,.013,opx));
      // A dark groove under the gold wire separates adjacent wires even on bright lacquer.
      c*=1.-.41*chase*smoothstep(.006,.014,-d)*(1.-smoothstep(.016*float(2+HD),.016*float(3+HD),-d));
      c=mix(c,mix(tip,vec3(1.,.82,.45),.55)*(.5+.5*spb)*(1.+.8*uMid)*en*1.2+c*.3,bl*.9*(.4+.6*grad));
      // Follow the existing bands on the threads with a string of tapered seeds.
      // The wider cup stems carry the same inlay up to the setting of the eye.
      float spine=chase*(wB.y+wA.z*(1.-smoothstep(.06,.16,g.x)))*smoothstep(.008,.026,-d);
      float bead=abs(fract(g.x*6.4+.6)-.5);
      float seedD=abs(g.y)+bead*.026;
      float seed=1.-smoothstep(.009-opx,.009+opx,seedD);
      float groove=1.-smoothstep(.016-opx,.016+opx,seedD);
      vec3 enamel=mix(opalRimC,tip,smoothstep(-.005,.005,g.y))*(.64+.7*en)*(.65+.55*dk);
      c=mix(c,c*.14+enamel*seed,groove*spine);
      // cast shadows from the crowns above (one caster per tier) and, last pass of the loop, a mirror bounce in the lacquer:
      // both are the same petal query, so the crown test is expanded once
      float shadow=1.;vec3 mirror=vec3(0.);vec2 scr0=rad*nb.x+tng*nb.y;
      for(int j=GT0;j<=2+HD;j++){
#ifndef PHONE
        if(front)break;
#endif
        bool mir=j==2+HD;
        float above=mix(float(j+1),1.,float(mir)),cl=L-above,dla=cl-ph,fA=mix(smoothstep(-1.6,-.5,dla),1.,isCor);
        vec2 gc;float hc;
        vec2 pq=p0+r*mix(Lk.xy*(.1+.075*above),scr0*.3,float(mir));
        float dc=gtCrown(pq,cl,mix(-1.,cjl+above,isCor),gc,hc);
        if(mir){
          float cov=smoothstep(.0,-.05,dc)*fA;
          vec3 rc=gp(hc*.4+.45+(n+(2.*isCor-1.)*above)*.093+hue);
          mirror=(rc*(.4+.8*smoothstep(-.3,.45,gc.x))*.5+rc*smoothstep(.025,0.,abs(dc+.015))*.7)*cov;
        }else{
          float soft=.018+.012*above+a2*1.5;
          shadow*=1.-.2*fA*(1.-smoothstep(-soft,soft,dc))*pow(.72,above-1.);
        }
      }
      c*=shadow;
      float rflk=(fres*1.6+.1)*smoothstep(.12,.04,a2);
      c+=mirror*rflk*(.6+en)*(.8+.5*uHigh);
#if HD>=1
      // dew: droplets standing on the petal, each with a refracted core and a sun glint; a finer cell per tier
      for(int j=GT0;j<HD+1;j++){
        float cell=24.*pow(1.85,float(j)),cp=a2*cell*GTPM;if(cp>.2)break;
        vec2 qd=g*vec2(1.,1.3)*cell+h*37.+float(j)*11.,id=floor(qd),fd=fract(qd)-.5;
        float hd=h21(id+float(j)*5.7+h*9.);
        if(hd>.74){
          fd-=.22*(vec2(h21(id+.37),h21(id+1.7))-.5);
          float rr=.15+.24*(hd-.74)/.26,l=length(fd)/rr;
          if(l<1.25){
            float cov=smoothstep(1.+cp/rr*1.2,1.-cp/rr*1.2,l),dome=sqrt(max(1.-min(l*l,1.),0.));
            vec3 nd=normalize(vec3(fd/rr,dome+.03));
            float glint=pow(max(dot(nd,normalize(Ll+vec3(0.,0.,1.))),1e-5),120.),rimd=sq2(sq2(1.-nd.z));
            vec3 bent=mix(tip,dpc,.3+.4*dome)*(1.1+1.4*dome);
            c=mix(c,bent*en*.8+c*.35,cov*.82)+(mix(tip,vec3(1.),.3)*glint*(1.2+2.1*hatSig+1.2*airX)+tip*rimd*.4)*cov*(.4+en);
          }
        }
      }
#endif
#if HD>=4
      // thin-film colour on the lacquer: the engraved relief shifts the film thickness
      c+=gp(fres*2.2+r0*1.3+h*.7+hue)*sq2(fres)*(.28+.4*midE)*en*lof;
#endif
    }
#endif
#ifdef PHONE
    }
#endif
    // distance: sub-pixel petals collapse to their average colour, deep crowns sink into the glowing haze
    c*=ins/max(insO,1e-3);
    c=mix(c,(dpc*.2+tip*.09)*(en+pulled*(.85+.4*en)),far);
    float a=mix(insO,.42,far)*.94*smoothstep(-1.6,-.5,dl)*smoothstep(deep,deep-3.,dl)*throat*eZ*aC;
    vec3 haze=mix(coreC,heartWarm,.45*exp(-r*4.5))*(.004+.13*exp(-r*9.))*(.66+.52*uLevel+.18*bassB);
    c*=cor?mix(1.,.55,u):mix(1.,.35,smoothstep(.1,1.,u))*(1.+.7*smoothstep(1.15,1.8,zcen/W0));   // outer rows lie in the shadow of the crown above (rows grown when zoomed out catch more light)
    c=c*fg+haze*(1.-fg);
    float wv=ew*smoothstep(.03,.012,a2)*a*T*wA.x;
#ifndef PHONE
    // The enamel is opaque and tints reflected light. Keep the little windows subdued.
    a=mix(a,min(1.,a*(1./.94)),front);
    c*=mix(vec3(1.),.46+.61*max(tip,vec3(0.)),bvec3(front));
    wv*=mix(1.,.16,front);
#endif
    if(wv>win){win=wv;wl=ge/ERk;}
    col+=T*a*c*sh;T*=1.-a;sh*=1.-.85*a;                     // layers seen through gaps lie in the shadow of those above
  }
  gFamS=0.;gFamR=0.;
  // the abyss behind every crown: warm jewel heart glow, god rays, nebula, floating pollen/dew filaments
  vec2 pv=p0-cam;float r0=length(pv)+1e-6,z0=log(r0),a0=gAtan(pv.y,pv.x);
  float ax=a0/TAU+.5;vec2 nz=vec2(z0*2.6-tr*.6,0.);
  float neb=mix(vnoise(nz+vec2(0.,ax*20.)+vnoise(nz*1.5+vec2(0.,ax*20.)+uMT*.1)*2.),vnoise(nz+vec2(0.,ax*20.-20.)+vnoise(nz*1.5+vec2(0.,ax*20.-20.)+uMT*.1)*2.),ax);
  vec3 bg=gp(z0*.12+.55+neb+hue)*(.008+.042*neb*neb);
  float rC=r0*.045/max(pr,1e-3)/eE;   // (10 Dec) the core light keeps to the heart's own scale: no brown fog over a close or far view
  float rays=.5+.5*sin(a0*13.+uMT*.3+z0)*sin(a0*7.-uMT*.21);rays=rays*rays*rays*exp(-rC*3.);
  // (22 Nov, restored 26 Nov) the core light: a clean glow and the god rays (no faceted warm halo over the portal)
  bg+=coreC*(exp(-rC*16.)*(.6+.8*uLevel+.6*uKick)+rays*exp(-rC*4.)*(.04+.16*uBass));
  bg+=ringC*exp(-sq2((z0-ringZ)*2.6))*ringEnv*(.06+.3*mix(uKick,bassB,.55))*uDose;
  bg+=.0025/(rC*rC+.0025)*(.3+.5*uKick)*mix(coreC,vec3(1.),.5);
  // Orbiting filigree halos in the gaps: parallax gives the blossom a second architectural scale.
  float haloR=r0,haloA=a0;
  float halo=exp(-abs(haloR-(.46+.045*sin(haloA*8.+uMT*.13)))*uRes.y*.65);
  bg+=gp(haloA/TAU+uMT*.014+hue)*halo*(.12+.3*uMid);
  float haloNote=.5+.5*cos(haloA*8.-uMT*.62);
  float innerHalo=exp(-abs(haloR-(.405+.030*sin(haloA*8.+uMT*.13)))*uRes.y*.53);
  bg+=ringC*innerHalo*(.055+.31*uO1.w*haloNote+.12*uB2.y*(1.-haloNote));
  // Paired marquise leaves grow between the two flower crowns.
  float leafWidth=.013+.011*uB1.z, leafR=.432+.032*sin(haloA*8.+uMT*.13);
  float leaves=max(0.,1.-abs(haloR-leafR)/leafWidth-abs(sin(haloA*8.-.34))*.97);
  bg+=mix(coreC,ringC,haloNote)*leaves*(.15+.35*uNote)*smoothstep(.45,2.2,uDetail);
  float laceR=.69+.055*sin(haloA*13.-uMT*.09)+.035*cos(haloA*5.+uMT*.12);
  float lace=exp(-abs(haloR-laceR)*uRes.y*.5);
  bg+=gp(haloA/TAU-uMT*.009+hue+.4)*lace*(.12+.24*uMid);
#if HD>=1
  if(T>.02)bg+=gtAbyss(pv,r0,z0,a0,tr,hue,px)*min(1.,.45+.55*uLevel+.3*lift);
#endif
  // delicate floating pollen motes & dew filaments spiraling gently inward toward the flower heart
  vec3 pol=gatePollen(r0,z0,a0,px,uMT,hue,hatSig,midE,heartWarm);
  bg+=pol*(.38+.32*uLevel+.22*lift+.45*uB2.z+.25*uP4.w);   // (Dec 4) the highs and the snare lift the pollen a little too
  col+=T*bg;
  col+=pol*(1.-T)*.16*smoothstep(.14,.42,r0)*(.55+.45*hatSig);
  // (10 Dec, later) the portal window onto the next realm (the rainbow ball he saw) is gone: the heart's own florets fill the middle.
  float wk=0.;
  // (10 Dec) the heart, now with depth: three rings of petals recede into the throat, each smaller, darker and turning against the
  // one above it, each lying in the shadow of the ring above, the deepest sliding furthest with the camera (parallax), round a disc of
  // tiny florets and stamens at the bottom. The kick opens the petals, the snare turns the rings a notch, the beat lights the florets
  // ring by ring, the hats flick the anthers. A folded copy still reads as a flower, never as an eye (every ring has petals).
  // (10 Dec, later: "a lot smaller and cooler things going on") at 40% of its old size. Inside the rings: a sunflower disc, florets
  // packed on the golden angle in 8 and 13 spirals that wind tighter with the mids and turn slowly against the rings, a beat ring of
  // light running out through them, the hats glinting a few florets' seeds; at its middle a small iris of seven thin petals that opens
  // on the kick and closes again. A new section's colours travel outward from the middle, floret by floret, then ring by ring.
  {
    vec3 soA,soB;float smA,smB;gHso(gEp-1.,soA,smA);gHso(gEp,soB,smB);
    float fS=-1.7+.9*(tr-gNs+6.);                                  // the section's colour front, in log heart radii (one crown a beat)
    float u0=r0/pr,pu=px/pr,lwj=px*.6;
    if(u0<3.4){
      vec3 jc=vec3(0.);float ja=smoothstep(2.2,2.,u0);             // deep ink behind the inner rings (never a flat lit disc)
      float zj=log(max(u0,1e-3)),aaJ=px/max(r0,1e-5);              // log radius; a pixel in log units
      // the sunflower disc: a golden-angle lattice in log-polar space (8 and 13 spirals, square cells), sheared by the mids
      if(u0<1.75){
        float wind=.2+.45*midE+.3*sin(midPh*1.3);
        vec2 q2=vec2(zj,a0+wind*zj-.05*uMT-.08*uM1[0].y);
        vec2 ab=floor(vec2(1.27475*q2.x+2.06901*q2.y,2.06259*q2.x-1.27324*q2.y)+.5);
        vec2 P=vec2(.216148*ab.x+.351241*ab.y,.350150*ab.x-.216405*ab.y),d=q2-P;
        float hF=h11(fract((8.*ab.x+13.*ab.y)*.0731)*57.+.19);
        float nw=step(P.x,fS),fA=mix(gHf(soA,smA,mod(ab.y,2.)),gHf(soB,smB,mod(ab.y,2.)),nw);
        float fP=mix(gHf(soA,smA,2.),gHf(soB,smB,2.),nw);
        vec3 fc=gpS(.18+.1*hF-.04*P.x,fA);
        float kr=exp(-sq2((P.x+1.5-beatPh*2.9)*3.))*ringEnv*mix(uKick,bassB,.55);   // the beat ring runs out through the florets
        float fr=exp(-sq2((P.x-fS)*3.));                                              // the colour front, lit as it passes
        float Rp=.165/aaJ,fD=smoothstep(1.4,2.8,Rp);                                  // floret radius in pixels: below about 2 px, its average (the arms' colours stay)
        float dF=length(d)-.165,lwf=max(aaJ*.8,.028);
        float fin=smoothstep(aaJ*.7,-aaJ*.7,dF),fln=smoothstep(lwf+aaJ*.5,lwf-aaJ*.5,abs(dF+lwf));
        float pip=smoothstep(.045+aaJ*.6,.045-aaJ*.6,length(d-vec2(.08,0.)))*smoothstep(2.5,4.,Rp);
        vec3 fcol=mix(fc*.14,fc*.95,smoothstep(-.14,.12,d.x))*(1.+.9*kr+.8*fr);       // each floret a cup, dark toward the throat
        fcol=mix(fcol,mix(fc,vec3(1.),.3)*(1.+1.4*kr+.6*midE+.8*fr),fln);
        fcol=mix(fcol,mix(gpS(.5+.1*hF,fP),vec3(1.),.45)*(.5+1.8*hatSig*step(.55,hF)+kr),pip*fin);
        vec3 dc=mix(mix(vec3(0.),fcol,fin),fc*(.32+.3*kr+.3*fr),1.-fD);
        dc*=.45+.55*smoothstep(-1.4,-.2,zj);                                             // sinking into the throat toward the middle
        float dA=smoothstep(1.75,1.6,u0);
        jc=mix(jc,dc,dA);ja=max(ja,dA);
      }
      // the iris: seven thin pointed petals at the very middle, opening on the kick (eased) and closing again
      {
        float L=.42+.24*kO+.04*min(bassB,1.),x=u0/L;
        float pa=(a0+.07*uMT+.12*uM1[0].y)/TAU*7.,pf=fract(pa)-.5,pid=floor(pa);
        float hwI=.27*L*sqrt(max(x,0.))*(1.-x),dI=abs(pf)*TAU/7.*u0-hwI;
        float fI=smoothstep(.13,.065,pu);                                             // too small to draw: its average
        float cvI=mix(.45*smoothstep(1.,.5,x),smoothstep(pu*.6,-pu*.6,dI),fI);
        float nwI=step(-1.3,fS);
        vec3 ic=gpS(.38+.12*h11(pid*.71+gEp),mix(gHf(soA,smA,2.),gHf(soB,smB,2.),nwI));
        vec3 icol=ic*(.2+.95*smoothstep(0.,.9,x));
        icol=mix(icol,mix(ic,vec3(1.),.3)*(.8+.8*kO+.5*uHigh),smoothstep(pu*1.3,pu*.25,abs(dI))*smoothstep(.3,.7,x)*fI);
        jc=mix(jc,icol,cvI);
      }
      // stamens: fine filaments standing out of the disc, each tipped with an anther that flicks outward on the hats
      float ns=13.,sa=a0/TAU*ns-.3*rot0,si=floor(sa),hs=h11(si*.73+gEp*3.1);
      float flick=hatSig*smoothstep(.35,.85,.5+.5*sin(hs*40.+uMT*3.1));
      float tipR=1.22+.14*hs+.24*flick+.06*min(bassB,1.),sf=(fract(sa)-.5)-.05*flick*(u0-.8)*(hs-.5)*4.;
      float sfl=smoothstep(lwj*1.3,lwj*.3,abs(sf)*TAU/ns*r0)*step(u0,tipR)*step(.8,u0);
      float anth=smoothstep(.07+pu*.7,.07-pu*.7,length(vec2(u0-tipR,sf*TAU/ns*u0)));
      float nwS=step(0.,fS);
      vec3 sc=gpS(.05+.2*hs,mix(dot(soA,vec3(0.,0.,1.))*step(2.5,smA)+dot(soA,vec3(0.,1.,0.))*step(smA,2.5),dot(soB,vec3(0.,0.,1.))*step(2.5,smB)+dot(soB,vec3(0.,1.,0.))*step(smB,2.5),nwS));
      jc=mix(jc,sc*(.6+.6*bassB),sfl);ja=max(ja,sfl);
      jc=mix(jc,mix(sc,vec3(1.),.35)*(.9+2.2*flick+.6*uKick),anth);ja=max(ja,anth);
      // three rings of petals, the deepest first; each nearer ring lies over the one below
      for(int li=GT0;li<3;li++){
        float fl=float(li),nP=16.-2.5*fl-.5*step(1.5,fl),dirL=mod(fl,2.)<.5?1.:-1.;
        vec2 q=p0-cam*(1.-.045*fl);float rq=length(q)/pr,aq=gAtan(q.y,q.x);
        float b=1.38+.38*fl,t=b+.55+.05*fl+(.1+.07*fl)*(.7*kO+.35*min(bassB,1.));   // the kick opens the petals
        float pa=aq/TAU*nP+dirL*(.01*uMT+.06*uM1[0].y)+fl*.37+.25*rot0*step(1.5,fl),pf=fract(pa)-.5,pid=floor(pa);
        float hP=h11(pid*.71+fl*3.3+gEp);
        float A=(t-b)*.5+.1,cR=(b+t)*.5,Bw=.62*TAU/nP*rq*(1.1-.8*smoothstep(cR-.1,t+.1,rq));   // narrowing to a pointed tip
        vec2 e=vec2((rq-cR)/A,pf*TAU/nP*rq/Bw);float le=length(e);
        float dE=(le-1.)*min(A,Bw);                                     // about the distance to the petal's edge, in portal radii
        float cov=smoothstep(pu,-pu,dE);
        if(cov>.002){
          float nwL=step(log(b),fS);
          vec3 cb=gpS(.12+.12*hP+.06*fl,mix(gHf(soA,smA,fl),gHf(soB,smB,fl),nwL));
          vec3 cr=gpS(.45+.1*hP,mix(gHf(soA,smA,fl+1.),gHf(soB,smB,fl+1.),nwL));
          float v=clamp((rq-(b-.1))/(t-b+.1),0.,1.);
          vec2 tg=normalize(vec2(-q.y,q.x)+1e-6);
          float lat=clamp(e.y,-1.,1.),dome=sqrt(max(1.-le*le,0.));
          float lit=.55+.45*clamp(dot(normalize(vec3(lat*tg*.9+normalize(q+1e-6)*(v-.5)*.6,dome+.35)),normalize(Lk)),0.,1.);
          vec3 pc=cb*(.16+.95*smoothstep(-.1,.9,v))*lit;
          pc+=cr*smoothstep(1.5*pu+.02,0.,abs(pf*TAU/nP*rq))*smoothstep(.15,.6,v)*smoothstep(1.,.75,v)*.55;   // the midrib crease
          pc=mix(pc,mix(cr,vec3(1.),.2)*(.8+.7*kO+.4*hatSig+.6*uHigh),smoothstep(1.4*pu+.012,.3*pu,abs(dE+.03))*smoothstep(.35,.7,v));   // a neon line along the tip
          pc*=1.-.75*smoothstep(1.2*pu+.01,.2*pu,abs(dE))*smoothstep(.5,.2,v);   // ink at the petal's sides
          float ink=smoothstep(1.5*pu,.4*pu,(.5-abs(pf))*TAU/nP*rq);          // ink where it meets its neighbour
          pc*=1.-ink*.9;
          if(li<2){float bN=1.28+.38*(fl+1.);pc*=mix(1.,.6,smoothstep(bN-.35,bN,rq));}   // the shadow of the ring above
          pc*=.78+.11*fl;                                                // deeper rings are darker
          jc=mix(jc,pc,cov);ja=max(ja,cov);
        }
      }
      col=mix(col,jc,ja);
    }
  }
  // the tone curve eats chroma as a frame gets brighter, so the quiet-passage lift is given its colour back:
  // a chroma scale about the luminance (hue untouched), only where the lift is active
  col=max(mix(vec3(dot(col,vec3(.3333))),col,1.+.3*lift),0.);   // v15: the chroma lift can go negative, clamp it
#if HD>=1
  {float gL=dot(col,vec3(.3333));col=max(mix(vec3(gL),col,1.+.085*sqrt(float(HD))+.02*float(HD)),0.)/(1.+.04*float(max(HD-3,0)));}   // v20
  // the extra rows and veils of the high tiers must not lift the blacks: a black point, in colour-preserving form (a scale, not a subtraction)
  {float vm=max(col.r,max(col.g,col.b));float xb=float(max(HD-2,0));col*=smoothstep(.016+.02*xb,.09+.006*float(HD)+.035*xb,vm);}
#endif
  fragColor=vec4(col,win);fragWin=vec4(clamp(wl,-1.,1.)*.5+.5,wk,1.);
}`;
