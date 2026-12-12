const R_MARBL = `
// MARBL: analytic paper marbling (Turkish ebru / Japanese suminagashi) played by the music.
// Every pixel is traced back through a bath's history (newest first): ink drops (exact area-preserving radial
// pushes, r^2 -> r^2 + A), many-ringed suminagashi / agate drops, sprinkled stone and gall drops (compact pushes),
// gold leaf, comb and stylus strokes (shears along tine lines), wave combs, swirls, ring styluses (roses) and
// radial styluses (flowers, birds). Every step is an exact inverse, so the pattern stays crisp at any age. The
// Jacobian of the inverse map is carried along, which gives each ink edge its true distance in pixels: analytic
// anti-aliasing, hairline veins and level-of-detail for rings squeezed below a pixel.
// Zoomed out, the live bath is one sheet in a gallery of prints that are all being marbled on the beat (their
// ops come from a hash, not from uniforms), and a collage tears other prints over the live one.
// uP1 = (N + 64*q12(prog0), q12(prog1) + 4096*q12(prog2), gallery clock (beats), collage amount + 256*seed)
// uP2 = (palCur + 16*palPrev + 256*styleCur + 1024*stylePrev + 4096*q8(build), hat clock, splash A,
//        q12(view zoom) + 4096*q12(bass swell / 1.5))
// uP3..uP5, uM1, uM2[0..1], uM2[2].x = op words 0..27 (24-bit integers), newest first.
// uM2[2].y = splash B, uM2[2].z = the lifted sheet (angle, hinge side, ghost, alpha, flooded).
// splash word: grid x + 64 * grid y + 2048 * q(age beats + .5, 1/48) + 2^19 * ink + 2^22 * size
// value noise with exactly vnoise()'s hash and fade, vectorised: the four corner hashes of a point in one vec4 (mbVn),
// or two / four points at once (mbVn2, mbVn4). Each inlined scalar vnoise cost the D3D compiler ~0.1 s at the first draw.
// (Dec 5) hats are a few tens of ms long: their light holds at full strength through the start of the decay
#define mbHK clamp(uHat*5.,0.,1.)
#define mbOZ clamp(uO2.z*4.,0.,1.)
#define mbOW clamp(uO2.w*4.,0.,1.)
vec4 mbH4(vec4 x,vec4 y){vec4 qx=fract(x*.1031),qy=fract(y*.1031),d=qx*(qy+33.33)+qy*(qx+33.33)+qx*(qx+33.33);qx+=d;qy+=d;return fract((qx+qy)*qx);}
float mbVn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);vec4 h=mbH4(i.x+vec4(0.,1.,0.,1.),i.y+vec4(0.,0.,1.,1.));return mix(mix(h.x,h.y,f.x),mix(h.z,h.w,f.x),f.y);}
vec4 mbVn4(vec4 X,vec4 Y){vec4 ix=floor(X),iy=floor(Y),fx=fract(X),fy=fract(Y);fx=fx*fx*(3.-2.*fx);fy=fy*fy*(3.-2.*fy);
  return mix(mix(mbH4(ix,iy),mbH4(ix+1.,iy),fx),mix(mbH4(ix,iy+1.),mbH4(ix+1.,iy+1.),fx),fy);}
// (Dec 5) coverage of a hairline of half width w at distance x, anti-aliased by the pixel size pf; thinner than a pixel it fades
float mbLm(float x,float w,float pf){return clamp((max(w,.75*pf)-abs(x))/pf+.5,0.,1.);}
float mbL(float x,float w,float pf){return clamp((max(w,.5*pf)-abs(x))/pf+.5,0.,1.)*min(2.*w/pf,1.);}
vec2 mbVn2(vec2 a,vec2 b){vec4 i=floor(vec4(a,b)),f=fract(vec4(a,b));f=f*f*(3.-2.*f);
  vec4 ha=mbH4(i.x+vec4(0.,1.,0.,1.),i.y+vec4(0.,0.,1.,1.)),hb=mbH4(i.z+vec4(0.,1.,0.,1.),i.w+vec4(0.,0.,1.,1.));
  return vec2(mix(mix(ha.x,ha.y,f.x),mix(ha.z,ha.w,f.x),f.y),mix(mix(hb.x,hb.y,f.z),mix(hb.z,hb.w,f.z),f.w));}
// inks: 14 palettes x 8 inks (sRGB hex); a constant table (an if-chain here cost FXC ~0.7 s at the first draw;
// a switch compiles slower and runs slower)
const ivec4 MBPAL[28]=ivec4[28](
  ivec4(1784478,3108080,1685705,16036890),ivec4(14692911,16181968,15913572,658460),
  ivec4(675704,1022896,1160074,11985466),ivec4(14885757,15267583,15783016,133389),
  ivec4(5900846,13113162,16732038,16763096),ivec4(1026208,16773866,15914618,1180682),
  ivec4(4854472,9055231,16723610,16747039),ivec4(16771402,1700054,16178278,458767),
  ivec4(1843768,3820152,7048396,15222330),ivec4(15921126,12175068,14541548,328968),
  ivec4(409647,756318,3134362,13172708),ivec4(16732058,15400858,15520866,68874),
  ivec4(4004490,8007632,12991144,16743001),ivec4(16765806,4708351,16046704,525082),
  ivec4(670336,37088,3137736,16734826),ivec4(14352374,10476799,15915640,135455),
  ivec4(1184280,2046584,5929640,13647918),ivec4(14866626,16249316,15257706,328967),
  ivec4(4852758,10100522,1916786,13799978),ivec4(15782544,16314075,15783010,787717),
  ivec4(3806726,10499610,14839850,16757866),ivec4(6990048,16773346,16047232,919043),
  ivec4(1839704,4861104,12856464,16738874),ivec4(16762954,16773320,16178288,525850),
  ivec4(797776,2910384,9225456,15661311),ivec4(5216850,13625000,14870770,200732),
  ivec4(797294,2123464,14951982,16751258),ivec4(3055182,16248540,15913572,526868));
int mbHex(int pal,int i){ivec4 q=MBPAL[min(pal,13)*2+(i>>2)];return q[i&3];}
#ifdef PHONE
// Four adjacent op words at a time, including groups that straddle matrix columns.
float mbWord(int i){
  vec4 v;
  if(i<12)v=i<4?uP3:(i<8?uP4:uP5);
  else if(i<20)v=i<16?vec4(uM1[0],uM1[1].x):vec4(uM1[1].yz,uM1[2].xy);
  else v=i<24?vec4(uM1[2].z,uM2[0]):vec4(uM2[1],uM2[2].x);
  vec2 p=(i&2)==0?v.xy:v.zw;
  return (i&1)==0?p.x:p.y;
}
#else
float mbWord(int i){   // (one exit: early returns are costly for the D3D compiler)
  // (one-hot dot products: exact, a single non-zero term)
  ivec3 g=ivec3(i>>2)-ivec3(0,1,2);float a=dot(uP3*float(g.x==0)+uP4*float(g.y==0)+uP5*float(g.z==0),vec4(equal(ivec4(i&3),ivec4(0,1,2,3))));
  int j=max(i-12,0),cl=int(uint(j)/3u),r=j-cl*3;   // (i < 12 takes a; unsigned division is one instruction)
  vec3 v=cl==0?uM1[0]:(cl==1?uM1[1]:(cl==2?uM1[2]:(cl==3?uM2[0]:(cl==4?uM2[1]:uM2[2]))));
  return i<12?a:dot(v,vec3(equal(ivec3(r),ivec3(0,1,2))));
}
#endif
uint mbH(uint x){x^=x>>16;x*=0x7feb352du;x^=x>>15;x*=0x846ca68bu;x^=x>>16;return x;}
vec2 mbPos(int w){return vec2((float((w>>3)&63)/63.*2.-1.)*1.3,(float((w>>9)&31)/31.*2.-1.)*.8);}
float mbSpace(int k){return k==1?.5:(k==2?.34:(k==3?.23:(k==4?.155:(k==5?.105:(k==6?.07:.047)))));}
float mbWave(int k){return k==0?1.5:(k==1?1.05:(k==2?.74:(k==3?.52:(k==4?.37:(k==5?.26:(k==6?.18:.125))))));}
float mbArea(int k){return k==0?.0045:(k==1?.008:(k==2?.0135:.022));}
// ring colour sequences (ink index per ring, from the outside in), packed 3 bits per ring + period << 18
const int MBSEQ[16]=int[16](100845192,100711184,67112280,100764321,100772448,83912328,67111696,100751181,33554479,67111528,100842479,100842796,137701952,146458971,145394257,139760453);
int mbSeq(int pt){return MBSEQ[clamp(pt,0,15)];}
#ifdef PHONE
int mbRing(int sq,int m){
  // Rings have periods 2..8 and m < 40. Bias exact multiples past reciprocal
  // roundoff, well short of the next quotient (at least 1/8 away).
  int n=sq>>24;
  int j=m-int(float(m)*(1./float(max(n,1)))+.001)*n;
  return (sq>>(3*j))&7;
}
#else
int mbRing(int sq,int m){return (sq>>(3*int(uint(m)%uint(sq>>24))))&7;}   // m >= 0: unsigned modulo is one instruction
#endif
// ---- gallery prints: a bath of 12 ops per print (a flood, then drops and strokes by the print's family)
// hb: the bath's hash (family, base angle, palette, vein style); op j of bath b
uint mbBath(int sd,int b){return mbH(uint(sd)*747796405u+uint(b)*2891336453u+1u);}
int mbDropW(uint hb,int j,int fam){
  uint h=mbH(hb^uint(j*40503+7));
  int x=8+int((h&63u)*3u/4u),y=4+int(((h>>6)&31u)*3u/4u),cA=int((h>>11)%6u),cB=int((h>>14)%6u);
  if(cB==cA)cB=(cA+3)%6;
  int r=(x<<3)|(y<<9)|(int((h>>17)&3u)<<14)|(cA<<16)|(cB<<19)|(int(1u+(h>>19)%3u)<<22);
  if(fam==1||(fam==5&&j==1))r=4|(x<<3)|(y<<9)|(int((h>>17)&7u)<<14)|((fam==1?int((h>>20)%3u):4+int((h>>21)&3u))<<18)|(int(2u+(h>>22)%4u)<<21);
  else if(fam==2)r=6|((j>2?1:0)<<3)|(min(j>>1,4)<<5)|(int((h>>17)&31u)<<8)|(cA<<13)|(cB<<16)|(int((h>>22)&3u)<<19)|(int(3u+(h>>9)%4u)<<21);
  return r;
}
int mbGen(int sd,int k){
  int b=int(uint(k)/13u),j=k-b*13,j3=int(uint(j)%3u),jq=int(uint(j)/3u);
  uint hb=mbBath(sd,b),h=mbH(hb^uint(j*40503+7));
  int fam=int((hb>>8)%7u),a0=int((hb>>12)&15u),x=int(h&63u),y=int((h>>6)&31u),al=(j&1)*2-1;
  // strokes; local ones act on the newest drop (one mbDropW call site, one exit: each inlined copy / return is costly for FXC)
  bool isd=j<3||j3==1;
  int jd=isd?j:((j3==2||j==3)?j-1:j-2),dw=mbDropW(hb,jd,fam),dx=(dw>>3)&63,dy=(dw>>9)&31,r;
  if(j==0)r=5|(x<<3)|(y<<9)|(int((h>>11)&15u)<<14)|(int((h>>15)&7u)<<18)|(int((h>>18)&7u)<<21);
  else if(isd)r=dw;
  else if(fam==0||(fam==6&&j<7))       // gel-git, then nonpareil: back-and-forth combs, offset by half a tine, finer each pass
    r=1|(((a0+8*((j>>1)&1))&15)<<3)|(min(2+jq,6)<<7)|((15+13*al)<<10)|((((j&1)*64+j*23)&127)<<15)|(1<<22);
  else if(fam==1)r=(j&1)==0?(3|(dx<<3)|(dy<<9)|((15+al*int(7u+(h>>11)%6u))<<14)|(int(2u+(h>>14)%3u)<<19))
                         :(2|(int((h>>11)&15u)<<3)|(int(1u+(h>>15)%3u)<<7)|((15+5*al)<<10)|(int((h>>18)&127u)<<15));
  else if(fam==2)r=2|(((a0+8*(j&1))&15)<<3)|(int(1u+(h>>15)%2u)<<7)|((15+4*al)<<10)|(int((h>>18)&127u)<<15);
  else if(fam==3)r=7|(dx<<3)|(dy<<9)|(int((h>>11)%6u)<<14)|((7+al*int(4u+(h>>14)%4u))<<17)|(int((h>>17)&3u)<<21)|(int((h>>19)&1u)<<23);
  else if(fam==4)r=2|(((a0+8*((j>>1)&1))&15)<<3)|(min(2+jq,5)<<7)|((15+15*al)<<10)|(int((h>>18)&127u)<<15)|(1<<22);
  else if(fam==5)r=3|(dx<<3)|(dy<<9)|((15+al*int(9u+(h>>11)%6u))<<14)|(int(1u+(h>>14)%3u)<<19)|(int((h>>17)&1u)<<22);
  else r=2|(((a0+8*(j&1))&15)<<3)|(int(5u+(h>>15)%2u)<<7)|((15+9*al)<<10)|(int((h>>18)&127u)<<15);
  return r;
}
// supersample offsets: centre, a rotated grid of four, then four hashed (h11(s*3.1), h11(s*7.7) - .5) * .9, as constants
#if HD>=1
#define MBSN (9+int(HD>=2)*4+int(HD>=3)*3+int(HD>=4)*8+int(HD>=5)*8)
#else
#define MBSN 9
#endif
const vec2 MBSS[9]=vec2[9](vec2(0.,0.),vec2(-0.375,-0.125),vec2(0.125,-0.375),vec2(0.375,0.125),vec2(-0.125,0.375),vec2(-0.0696533173,0.332446277),vec2(-0.0887695253,-0.318823248),vec2(0.329946905,0.242523193),vec2(-0.248565674,-0.0394958481));
vec3 mbInk(int code,int pc,int pp){
  int pal=(code>>3)==0?pc:pp,hx=mbHex(pal,code&7);vec3 s=vec3(float(hx>>16),float((hx>>8)&255),float(hx&255))/255.;
  return pow(max(s,0.),vec3(2.1))*1.32;          // sRGB -> linear HDR
}
// ---- HD tiers (Native and up): the ink is never flat. Every ink carries a marbled figure of its own, in its own flowed
// coordinates (material coordinates: it rides exactly with the ink, so it cannot swim or shimmer): generations of stones
// dropped one inside another, each pushing the finer ones aside into hairline rims (the same exact compact pushes as the
// bath), and between generations a fine wave comb. Each generation fades before it can alias; the loop runs to a ceiling
// set by the tier and stops early once a generation is smaller than the pixel.
// v20: line weight follows size on screen (every big stone carries a full rim, of the fine ones six in ten do, so a dark ink stays dark);
// stones are domed (pigment gathers at the rim) and some are tiger eyes (a core and fine rays).
// (High and below do not call this: three generations in the dark inks were tried in v20 and read as doodles on the black)
#define MBGEN (HD>=1?7+2*HD:3)
// the square root of the render pixels per screen pixel at this tier (1, 1.5, 2, 3, 4 across). Rims are drawn that many
// render pixels wide and stones are kept down to that size: on the screen a tier's lines are finer by this factor and its
// smallest stones smaller by it, so the ink a figure covers stays the same from tier to tier (a dark ink stays dark, nothing
// sums to a haze) while the detail it is drawn with doubles from Native to Offline
#define MBPQ (HD>=5?2.:(HD>=4?1.732:(HD>=3?1.414:(HD>=2?1.225:1.))))
// out: x tone (1 = untouched), y accent amount, z rim, w highest generation seen (0..1)
vec4 mbFigure(vec2 u,float fp,float sd,out float gf){
  float s=.19,v=1.,acc=0.,rim=0.,gd=0.;gf=0.;
  for(int l=int(min(uTime,0.));l<MBGEN;l++){
    if(fp>s*.8)break;
    float fl=float(l),th=fl*2.4+sd*5.;
    vec2 wd=vec2(cos(th),sin(th)),wn=vec2(-wd.y,wd.x);
    float L=s*3.1,A=.17*s,ph=dot(wn,u)*TAU/L+fl*2.7+sd*9.;
    u+=wd*A*sin(ph);fp*=1.+abs(A*TAU/L*cos(ph));
    if((l&1)==1){                                  // every other generation a fine comb is drawn through: feathers
      float cs=s*2.6,dc=dot(wn,u),dd=cs*(fract(dc/cs+fl*.37+sd)-.5),lam=s*.07,Az=s*.62*(mod(fl,4.)>2.?-1.:1.),ga=lam+abs(dd);
      u-=wd*Az*lam/ga;fp*=1.+abs(Az*lam/(ga*ga));
    }
    mat2 Rm=rot(fl*1.9+sd);
    vec2 wg=Rm*u/s+sd*37.3+fl*7.7,ci=floor(wg),f=wg-ci-.5;
    vec4 h=mbH4(ci.x+vec4(1.7,5.3,9.1,2.9)+fl,ci.y+vec4(3.1,.7,7.7,4.3)+fl);
    if(h.z<.6){
      vec2 d=f-(h.xy-.5)*.34;float R=.13+.23*h.w,Rc=.46,q2=dot(d,d),r=sqrt(max(q2,0.)),pu=max(fp/s,1e-6);
      if(r<Rc){
        if(r<R+.6*pu){
          float a=clamp((R-r)/pu+.5,0.,1.),rp=R/pu,fd=smoothstep(.25,1.,rp),tn=fract(h.w*7.13+fl*.31),rs=rp/MBPQ,lw=(fract(h.w*23.1+fl*.7)<.62+.38*smoothstep(2.5,9.,rs)?1.:.1+.9*min(.3*(uB2.z+uB2.w)+mbOZ+mbOW,1.))*smoothstep(.3,1.1,rs),af=a*fd;   // (line weight: every large stone carries a full rim, of the fine ones six in ten do, at full strength: the black between them is what keeps a dark ink dark; the hidden ones flash in on the hats and the air)
          v*=mix(1.,(.62+.8*tn)*(1.12-.34*q2/(R*R)),af);                    // domed: paler at the crown, deeper toward the rim
#if HD>=1
          // A tide mark inside the larger stones. Keep it in the ink's own coordinates
          // so it stretches into a pair of fine curves under a comb stroke.
          float lip=(r-R*(.68+.12*tn))/(pu*MBPQ);
          float ring=af*smoothstep(6.,16.,rs)*smoothstep(.5,1.8,uDetail);
          float cut=1.-smoothstep(.2,1.15,abs(lip));
          float glint=1.-smoothstep(.1,1.2,abs(lip+1.45));
          v*=1.+ring*(.22*glint-.48*cut);
#endif
          if(tn>.78)acc=max(acc,af);
          if(fract(h.w*13.7+fl*.21)<.38&&rs>5.){                           // a tiger eye: a core and fine rays
            float rr=r/R,nr=7.+floor(h.x*8.),ag=atan(d.y,abs(d.x)<1e-6?1e-6:d.x)/TAU*nr+h.y*3.+(h.x-.5)*2.2*rr,arc=TAU*r/(nr*pu),sl=.5+.5*fract(sin(floor(ag)*12.9898+h.w*40.)*43758.5453);   // rays of uneven length, drawn with a slight twist
            float ry=(1.-smoothstep(.45*MBPQ,1.25*MBPQ,abs(fract(ag)-.5)*arc))*smoothstep(2.5*MBPQ,5.*MBPQ,arc)*smoothstep(.22,.4,rr)*(1.-.5*rr)*(1.-smoothstep(sl-.08,sl,rr));
            float co=1.-smoothstep(-.6,.6,(r-.17*R)/pu);
#if HD>=3
            co=max(co,(1.-smoothstep(0.,1.2*MBPQ,abs(r-.8*R)/pu))*.7);   // (Insane and up: an inner rim, like a struck coin)
#endif
            rim=max(rim,max(ry*.6,co*.8)*af*smoothstep(5.,9.,rs));
          }
#if HD>=2
          float br=fract(r/R*(2.+float(HD)+3.*h.w)+tn*3.),bpx=(2.+float(HD)+3.*h.w)*pu/R;                 // suminagashi rings inside the stone
          v*=1.-.2*af*(1.-smoothstep(0.,max(bpx*1.2,.12),min(br,1.-br)))*(1.-smoothstep(.25,.8,bpx));
#endif
#if HD>=3
          if(tn<.02+.006*float(HD)&&rs<5.)gf=max(gf,af*smoothstep(.4,1.2,rs));                                                       // a fleck of gold leaf
#endif
          rim=max(rim,(1.-smoothstep(0.,1.5*MBPQ,abs(R-r)/pu))*fd*lw);
          gd=max(gd,fd*(fl+1.)/float(MBGEN));
          u=d*s;                       // the stone's inside is a new bath: the next generation lands in it
        }else{
          float T=R*R,s1=1./max(1.-T/(Rc*Rc),1e-4),k=sqrt(max(s1*(1.-T/max(q2,1e-12)),1e-8));
          u+=transpose(Rm)*(d*(k-1.))*s;fp*=max(1.,s1/k);
        }
      }
    }
    s*=.62;
  }
  return vec4(clamp(v,.42,1.7),acc,rim,gd);
}
// the pixel's footprint in sheet coordinates (set by realm(): isotropic when the camera looks straight down)
mat2 mbJ;
// the maker's chop: a 5x7 stencil face, ten characters and (m) a small cap-and-stem mark; p.x 0..66, p.y 0..7 from the foot. 1 on ink
float mbChop(vec2 p,float m){
  const ivec2 G[9]=ivec2[9](ivec2(508430,1086),ivec2(1020036,4228),ivec2(476721,17966),ivec2(583347,17969),ivec2(1032734,16927),ivec2(1001009,17982),ivec2(476735,17969),ivec2(1001022,16912),ivec2(491492,4238));
  const int W[11]=int[11](0,1,2,3,4,5,-1,6,7,4,8);
  int ci=clamp(int(p.x/6.),0,10),cx=int(p.x)-ci*6,g=W[ci],r=clamp(6-int(p.y),0,6),gi=max(g,0);
  bool ok=p.x>=0.&&p.x<66.&&p.y>=0.&&p.y<7.&&g>=0&&cx<=4&&(ci<10||m>.5);
  int bits=r<4?(G[gi].x>>((3-r)*5))&31:(G[gi].y>>((6-r)*5))&31;
  return ok?float((bits>>(4-cx))&1):0.;
}
// p0: sheet coordinates, px: pixel size, gal: a gallery print (seed sd) instead of the live bath
vec3 mbSample(vec2 p0,float px,bool gal,int sd,float build,out float res,out float old){
  // a gallery print is either its own bath (gen: a hashed recipe of a random family, 12 ops per bath, one op every
  // beat or two) or the live bath seen through a scramble: every op keeps its kind and timing but lands at a
  // different place and angle, with its own palette, vein style and a lag of up to two ops behind the live one
  // (v23: the lag never reaches past the bath's pour. Right after a pour lands the live list is only the pour and a stroke, and
  // a print that skipped both traced nothing at all: a flat sheet of the palette's first ink, the deepest one: a black painting)
  uint hs=gal?mbH(uint(sd)*2246822519u+3u):0u;
  bool gen=gal&&(hs&48u)!=0u;
  int N=int(mod(uP1.x,64.)+.5),lag=min(int(hs%3u),max(N-1,0)),xm=int((hs>>2)&0x3ffff8u),pk=int(mod(uP2.x,4096.)+.5),ps=gal?1+int((hs>>16)%10u):0,K=0;
  float pr0=mod(floor(uP1.x/64.),4096.)/4095.*2.-1.,pr1=mod(uP1.y,4096.)/4095.*2.-1.,pr2=floor(uP1.y/4096.)/4095.*2.-1.;
  int palC=((pk&15)+ps)%14,palP=(((pk>>4)&15)+ps)%14,styC=((pk>>8)&3)^int((hs>>26)&3u),styP=((pk>>10)&3)^int((hs>>26)&3u);
  if(gen){
    // every print keeps its own time: a tempo multiple (1, 1/2, 3/4) or, for one in four, free-running clock time,
    // and its own fractional phase, so the wall never steps together: it shimmers op by op like a living museum
    float t=((hs>>14)&3u)==0u?uTime*(.7+.08*float((hs>>3)&7u)):uP1.z*((hs&1u)==0u?1.:((hs&2u)==0u?.5:.75));
    t+=float((hs>>6)&255u)*.2734+64.;
    K=int(t);float f=min(fract(t)*(1.3+.12*float((hs>>22)&7u)),1.);pr0=1.-(1.-f)*(1.-f)*(1.-f);pr1=1.;pr2=1.;lag=0;
    int b=int(uint(K)/13u),j=K-b*13;N=(j==0&&pr0<1.)?14:j+1;
    if(j==0){float s=min(f*4.,1.);pr0*=s*(2.-s);}   // (Dec 10) a pour opens from a point, never as a ready-made disc (see the flood below)
    uint h1=mbBath(sd,b),h0=mbBath(sd,b-1);
    palC=int((h1>>20)%14u);palP=int((h0>>20)%14u);styC=int((h1>>27)&3u);styP=int((h0>>27)&3u);
  }
  // ---- hat spatter (live bath): tiny droplets bloom on top, push the ink aside, then dissolve (not history)
  vec2 p=p0;float spA=0.,spM=0.,spF=0.,spC=0.;int spR=5,spK=0;
  if(!gal){
    float gs=.075;vec2 cid=floor(p0/gs);
    float h1=h21(cid+11.3),h2=h21(cid*1.7+3.1),h3=h21(cid*2.3+7.7);
    float P=6.,a=mod(uP2.y-h1*P,P),bh=floor(uP2.y-a+.5);
    vec2 bc=vec2(h11(bh*.731)*1.7-.85,h11(bh*1.37+.3)*.9-.45);
    vec2 cc=(cid+.35+.30*vec2(h3,fract(h3*13.7)))*gs;
    // (Dec 10) bigger drops in wider sprays, so the hats read at the home framing (the push ring is narrower: it stays inside its cell)
    float near=1.-smoothstep(.16,.55,length((cc-bc)*vec2(.75,1.))+.1*(h2-.5));
    float R=gs*.235*near*(.35+.65*h2*h2)*smoothstep(0.,.35,a)*(1.-smoothstep(P*.35,P*.7,a)),Rc=R*1.45;
    if(R>1e-5){
      vec2 v=p0-cc;float q2=dot(v,v),r=sqrt(max(q2,0.));
      if(q2<R*R)p=cc;
      else if(q2<Rc*Rc){float u=(q2-R*R)/max(1.-R*R/max(Rc*Rc,1e-12),1e-4);p=cc+v*sqrt(max(u,0.)/max(q2,1e-12));}
      spA=smoothstep(.6,-.6,(r-R)/max(px,1e-6))*(1.-smoothstep(P*.25,P*.55,a))*smoothstep(.7,1.6,R/max(px,1e-6));   // (none under a pixel: no speckle)
      spF=1.-smoothstep(.25,1.4,a);                // fresh: the newest spray flashes on each hat
      spR=h11(bh*5.1)<.45?6:5;spK=int(h11(bh*2.9)*4.99);spM=smoothstep(-.6,.6,(r-R*.55)/max(px,1e-6));
    }
    // (Dec 10) the hats rain on the bath: every hat lands a scatter of fine drops whose rings run out through the inks, bending the
    // marbling a little and catching a thin light. They die away within a second once the hats stop (JS: the hat envelope), and
    // fade out before a ring gets thinner than a pixel or two (no shimmer far away)
    float hA=floor(uP2.x/1048576.)/15.;
    if(hA>.01){
      float g2=.17;vec2 c2=floor(p0/g2);float ph=uP2.y*.5+h21(c2+5.7),a2=fract(ph),bi=floor(ph);
      float k2=h21(c2+bi*.37+1.3),k3=h21(c2*1.7+bi*.91+4.1),rw=.009+.016*a2;
      vec2 rc=(c2+.42+.16*vec2(fract(k2*7.3),k3))*g2,v2=p0-rc;float d2=length(v2),x2=(d2-g2*(.03+.35*sqrt(a2)))/rw;
      float am=step(.34,k2)*hA*(1.-a2)*(1.-a2)*smoothstep(.68,1.85,rw/max(px,1e-6)),gx=exp(-x2*x2);
      p+=v2/max(d2,1e-5)*.006*am*x2*gx;spC=am*gx;
    }
  }
  // ---- trace back through the bath
  mat2 J=mbJ;
  float sw=floor(uP2.w/4096.)/4095.*1.5;
  if(build>.01&&!gal){  // build: the whole bath is wound tighter and tighter around the centre (it unwinds on release)
    float S=-2.4*build*build,r2=dot(p,p),an=S*exp(-r2/.36),da=-an/.36;
    vec2 w2=rot(-an)*p;J=(rot(-an)-2.*da*outerProduct(vec2(-w2.y,w2.x),p))*J;p=w2;
  }
  {  // the bath is never quite still: silky bass-breathing ink turbulence across the thickened water surface
    float fa=.0045+.015*sw,a1=p.y*4.7+uTime*.55,a2;
    p.x+=fa*sin(a1);J=mat2(1.,0.,fa*4.7*cos(a1),1.)*J;
    a2=p.x*3.9-uTime*.42;p.y+=fa*sin(a2);J=mat2(1.,fa*3.9*cos(a2),0.,1.)*J;
    float fb=.002+.0075*sw,a3=(p.x-p.y)*2.7+uMT*.32,c3=fb*2.7*cos(a3);
    p+=vec2(fb*sin(a3),fb*sin(a3));J=(mat2(1.)+c3*mat2(1.,1.,-1.,-1.))*J;
  }
  int slot=0,C0=0,C1=-1,baseC=0,eCol=-1,bestCol=-1;
  bool hit=false,sh=false,lfh=false,lsv=false;
#if HD>=1
  vec2 eDir=vec2(0.),eDirM=vec2(0.);
#endif
  float eMin=1e4,bestE=1e4,fr=.5,wpx=1e3;vec2 tl=vec2(0);
  int nl=28+int(min(uTime,0.));
  // no continue and a single break per op in this loop: every early exit / early return cost the D3D compiler time
#ifdef PHONE
  bool dn=false;
  // The current generated bath is shared by every op down to its flood.
  int gb=int(uint(K)/13u),gj=K-13*gb;
  uint bath=mbBath(sd,gb);int family=int((bath>>8)%7u);
#else
  bool dn=false;
#endif
  for(int i0=0;i0<28;i0++){
    int i=i0+lag;                                  // (the first lag ops are skipped)
    if(i>=N||i>=nl||dn)break;
#ifdef PHONE
    int w;
    if(!gen)w=int(mbWord(i));
    else if(family==2&&gj>i){
      // Stone alternates sprinkles and simple waves. Keep the flood and any
      // previous bath in mbGen, where the family may change.
      int j=gj-i;
      if(j<3||j==4||j==7||j==10)w=mbDropW(bath,j,2);
      else{
        uint h=mbH(bath^uint(j*40503+7));
        int a0=int((bath>>12)&15u),al=(j&1)*2-1;
        w=2|(((a0+8*(j&1))&15)<<3)|(int(1u+(h>>15)%2u)<<7)|((15+4*al)<<10)|(int((h>>18)&127u)<<15);
      }
    }else w=mbGen(sd,K-i);
    int ty=w&7;
#else
    int w=gen?mbGen(sd,K-i):int(mbWord(i)),ty=w&7;
#endif
    if(!gen)w^=ty==1||ty==2?xm&0x3f8078:(ty==6?xm&0x1f00:xm&0x3ff8);
    float pr=i==0?pr0:(i==1?pr1:(i==2?pr2:1.));
    vec2 cw=mbPos(w);                              // the op's site (polar strokes and drops; one inlined copy)
    // if/else, not switch (a switch measured slower with FXC; D3D11 HLSL also rejects continue inside a switch)
#ifdef PHONE
    // Outside an ordinary drop only the edge distance and inverse push matter.
    // Its cutoff is 1e30, so 1 - T/Rc2 rounds to 1. Keep the full Jacobian.
    if(ty==0){
      vec2 v=p-cw;float q2=dot(v,v),a=mbArea((w>>22)&3),a0=a*max(pr,0.);
      if(i==0&&!gal)a0+=a*.85*sw;
      float T=a*float((w>>14)&3)+a0;
      if(q2>=T){
        if(!sh){
          float r=sqrt(max(q2,0.));vec2 nr=r>1e-7?v/r:vec2(1.,0.);
          float g=max(length(nr*J),1e-7),e=(r-sqrt(max(T,0.)))/g;
          if(e<eMin){eMin=e;eCol=slot*8+((w>>16)&7);}
        }
        float k=sqrt(max(1.-T/max(q2,1e-12),1e-10));
        if(!sh)J=(k*mat2(1.)+(T/(k*q2*q2+1e-20))*outerProduct(v,v))*J;
        p=cw+v*k;
        continue;
      }
    }
    if(ty==1||ty==2){
#else
    if(ty==1||ty==2){                              // comb / stylus / wave: shear along the stroke direction
#endif
      float th=float((w>>3)&15)*(PI/16.);vec2 m=vec2(cos(th),sin(th)),nn=vec2(-m.y,m.x);
      int spk=(w>>7)&7,lk=(w>>22)&3;
      float amp=float(((w>>10)&31)-15)/15.*pr,off=float((w>>15)&127)/128.,d=dot(nn,p),z,dz;
      if(ty==1){
        float s=spk==0?1e3:mbSpace(spk),lam=spk==0?.016*exp2(float(lk)):s*.06*exp2(float(lk));
        float dd=spk==0?d-(off*1.3-.65):s*(fract(d/s-off+.5)-.5),ad=abs(dd),A=amp*(spk==0?.45:s*1.25);
        z=A*lam/(lam+ad);dz=-A*lam/((lam+ad)*(lam+ad))*sign(dd);
      }else{
        float L=mbWave(spk),A=amp*.2*sqrt(max(L,1e-6)),ph=TAU*(d/L+off),k=TAU/L,sn=sin(ph),cs=cos(ph);
        // triangle-ish (lk 1: asin of a sine) or a plain sine (lk 0) with a third (2) or second (3) harmonic
        float u=clamp(.94*sn,-.999,.999),q=sqrt(max(1.-u*u,1e-4));
        float hn=lk==2?3.:2.,ha=lk==0?0.:(lk==2?.28:.45),hd=lk==0?0.:(lk==2?.84:.9),hs=lk==0?1.:(lk==2?.85:.8);
        bool tr=lk==1;
#ifdef PHONE
        if(tr){z=A*asin(u)*.82;dz=A*.94*cs/q*.82*k;}
        else if(lk==0){z=A*sn;dz=A*cs*k;}
        else{z=A*(sn+ha*sin(hn*ph))*hs;dz=A*(cs+hd*cos(hn*ph))*hs*k;}
#else
        z=mix(A*(sn+ha*sin(hn*ph))*hs,A*asin(u)*.82,tr);dz=mix(A*(cs+hd*cos(hn*ph))*hs*k,A*.94*cs/q*.82*k,tr);
#endif
      }
      p-=z*m;
      if(!sh)J=(mat2(1.)-dz*outerProduct(m,nn))*J;
    }else if(ty==3||ty==7){                        // polar strokes: swirl, ring stylus (rose), radial stylus
      // inverse map p = c + rot(-an(r)) * (r - z(r,th)) * e_r: a rotation that depends on the radius (swirls and
      // roses) and a pull along the radius that depends on the angle (petals, wings); both are exact bijections
      vec2 c=cw,v=p-c;float r=length(v)+1e-7,an=0.,da=0.,z=0.,zr=0.,zt=0.;
      if(ty==3){
        float S=float(((w>>14)&31)-15)/15.*2.8*pr,sg=.07*exp2(float((w>>19)&7)*.45);
        float aG=S*exp(-r*r/(sg*sg)),d=r-sg*.8,l=.03,aR=S*.32*l/(l+abs(d));bool rg=((w>>22)&1)==0;
        an=mix(aR,aG,rg);da=mix(-aR/(l+abs(d))*sign(d),-2.*r*aG/(sg*sg),rg);
      }else{
        int ns=3+((w>>14)&7),md=(w>>21)&3;
        float th=atan(v.y,abs(v.x)<1e-6?1e-6:v.x),Rw=.15,A=float(((w>>17)&15)-7)/7.*pr*.085;
        float f=th/TAU*float(ns)+.5*float((w>>23)&1),dth=(fract(f+.5)-.5)*TAU/float(ns);
        if(md==2){float b=atan(v.x,abs(v.y)<1e-6?1e-6:v.y);dth=-(abs(b)-1.05)*sign(b);A=abs(A)*1.15;}
        if(md==3&&(int(floor(f+.5))&1)==1)A*=-.55;
        float lam=md==1?.03:.011,ad=abs(dth)*Rw,pf=lam/(lam+ad),x=r/Rw,ex=exp(.5-.5*x*x);
        z=A*pf*x*ex;zr=A*pf*(1.-x*x)*ex/Rw;zt=-z/(lam+ad)*Rw*sign(dth);
      }
      vec2 er=v/r,et=vec2(-er.y,er.x);float rho=r-z;mat2 Rt=rot(-an);
      if(!sh)J=Rt*((1.-zr)*outerProduct(er,er)+outerProduct(rho*et-zt*er,et)/r-da*rho*outerProduct(et,er))*J;
      p=c+Rt*(er*rho);
    }else{                                         // drops: 0 site, 4 many-ringed, 5 flood (new bath), 6 sprinkle
      bool fl=ty==5,leaf=false,go=true;            // go: this op still acts on the point
      vec2 c;int n=1,sq=0;float T,R=0.,gm=1.,a0=0.,a=0.,Rc2=1e30,dl=0.,ex=0.;
      if(ty==6){
        int md=(w>>3)&3,sdd=(w>>8)&31;float gs=.3*pow(.72,float((w>>5)&7)),an=float(sdd)*.61;
        mat2 Rm=rot(an);vec2 u=Rm*p/gs+float(sdd)*.37,ci=floor(u);
        float hA=h21(ci+float(sdd)*.13),hB=h21(ci*1.31+5.7),hC=h21(ci*.71+9.1),hD=h21(ci*2.13+1.9);
        float rf=(.2+.035*float((w>>21)&7))*(.6+.4*hB);
        if(md==2)rf*=.4;
        float rc=min(rf*1.5,.48),jr=.5-rc;
        vec2 cu=ci+.5+jr*(vec2(hA,hC)*2.-1.);
        c=transpose(Rm)*((cu-float(sdd)*.37)*gs);
        go=!(hD>.45+.18*float((w>>19)&3)||(md==3&&hD>.27));
        R=rf*gs;Rc2=rc*rc*gs*gs;T=R*R*max(pr,0.);
        int cA=(w>>13)&7,cB=(w>>16)&7;
#ifdef PHONE
        if(!go)continue;
        if(md==3){                                 // gold leaf: a torn flake, laid on the bath (no push)
#else
        if(md==3){                                 // gold leaf: a torn flake, laid on the bath (no push)
#endif
          leaf=true;vec2 lv=rot(hA*6.28)*(u-cu);
          dl=(max(abs(lv.x)-rf*(.45+.45*hC),abs(lv.y)-rf*(.22+.3*hB))+dot(vec2(rf*.5,rf*.15),mbVn2(lv*9./rf+hD*40.,lv*31./rf)-.5)+.03*(1.-pr))*gs;
        }else if(md==1){n=2;a0=T*.8;a=T*.2;sq=cA|(cB<<3)|(2<<24);}
        else{int k=hB>.5?cA:cB;a0=T;sq=k|(k<<3)|(2<<24);}
      }else{
        c=cw;
        if(fl){n=10+((w>>14)&15);sq=mbSeq((w>>18)&7);gm=.55+.13*float((w>>21)&3);R=(2.4+length(c))*max(pr,0.);T=R*R;}
        else if(ty==4){n=6+2*((w>>14)&15);int sf=(w>>18)&7;sq=mbSeq(sf+8);float Rf=.07*pow(1.3,float((w>>21)&7));T=Rf*Rf*max(pr,0.);a=T/float(n);a0=a;
          if(sf>3)ex=1.1+.25*float((w>>3)&3)+.2*float((w>>9)&1);}
        else{n=((w>>14)&3)+1;sq=((w>>16)&7)|(((w>>19)&7)<<3)|(2<<24);a=mbArea((w>>22)&3);a0=a*max(pr,0.);
          if(i==0&&!gal)a0+=a*.85*sw;
          T=a*float(n-1)+a0;}
      }
      vec2 v=p-c;float q2=dot(v,v),r=sqrt(max(q2,0.));
#ifdef PHONE
      if(q2>=Rc2)continue;
#else
      go=go&&q2<Rc2;
#endif
      vec2 nr=r>1e-7?v/r:vec2(1.,0.);
      if(go&&leaf){
        go=false;
        float g=max(.5*(length(J[0])+length(J[1])),1e-7),e=dl/g;
        if(e<0.){
          if(sh){C1=slot*8+6;dn=true;}
          else{
            C0=slot*8+6;hit=true;lfh=true;lsv=((w>>13)&7)==7;wpx=6.;tl=v*2.;fr=.5;
            if(-e<min(eMin,2.)){bestE=-e;sh=true;}
            else{bestE=eMin;bestCol=eCol;dn=true;}
          }
        }else if(!sh&&e<eMin){eMin=e;eCol=slot*8+6;}
      }
#ifdef PHONE
      int outC=sq&7;                       // outermost ring colour (the first ink dropped)
#else
      int outC=mbRing(sq,0);                       // outermost ring colour (the first ink dropped)
#endif
      float s=1./max(1.-T/Rc2,1e-4);
      if(go&&q2<T){
        go=false;
        float rlo,rhi,be=1e4,beG=1.,w0b=0.;int rc,inC=-1,ouC=-1,bxC=0;bool bin=false;
        if(fl){
          // rings are poured from the centre and stream outward at fixed widths: ring 0 is the front
          float Rf=2.4+length(c);
          // (v23: the front ring is never wider than .32: it is the bath's first and deepest ink, and streaming at full width it
          // could cover half a print in near black; what it gives up goes to the ring behind it)
          // (Dec 10) and never wider than half the poured radius: in a pour's first frame the front ring was the whole disc, so a print
          // showed one solid disc of its deepest ink (near black) for a frame at every re-pour; now the next ink shows in its middle at once
          float w0=min(min(Rf*pow(1./float(n),gm),.32),.5*R);
          int m=R-r<w0?0:max(min(int(floor(float(n)*pow(max(R-r,0.)/max(Rf,1e-6),1./max(gm,1e-4)))),n-1),1);
          rhi=m==1?R-w0:R-Rf*pow(float(m)/float(n),gm);rlo=m==0?R-w0:(m==n-1?0.:max(R-Rf*pow(float(m+1)/float(n),gm),0.));
          rc=mbRing(sq,m);if(m<n-1)inC=mbRing(sq,m+1);if(m>0)ouC=mbRing(sq,m-1);
          fr=(r-rlo)/max(rhi-rlo,1e-6);
          if((m&1)==1&&m<n-1){                     // every other ring carries a thin stripe of a later ink
            float w0=rhi-rlo,sa=rlo+w0*.66,sb=rlo+w0*.76;int st=mbRing(sq,m+2);
            if(r>=sb){inC=st;rlo=sb;}else if(r>=sa){inC=rc;ouC=rc;rc=st;rlo=sa;rhi=sb;}else{ouC=st;rhi=sa;}
            fr=(r-rlo)/max(rhi-rlo,1e-6);
          }else if(((w>>23)&1)==1&&m>1&&m<n-1&&!sh&&rhi-rlo>8.*length(nr*J)){   // only where the ring is wide on screen   // a patterned pour: a necklace of beads (large, small) in the ring
            float w0=rhi-rlo,rm=rlo+.5*w0,nb=max(5.,floor(TAU*(rm+Rf-R)/max(w0*2.3,1e-6)));
            float ci=floor(atan(v.y,abs(v.x)<1e-6?1e-6:v.x)/TAU*nb+.5),bt=ci*TAU/nb;vec2 bv=v-rm*vec2(cos(bt),sin(bt));
            float bl=length(bv),br=max(w0*(mod(ci,2.)<.5?.3:.17),1e-6),dd=bl-br;int bi=mbRing(sq,m+3);
            if(bi==rc)bi=6;
            beG=max(length((bv/max(bl,1e-7))*J),1e-7);
            if(dd<0.){bxC=rc;rc=bi;inC=-1;ouC=-1;be=-dd/beG;fr=1.+dd/br;bin=true;w0b=br;}else{be=dd/beG;bxC=bi;}
          }
        }else{
          int m;float lo2,hi2;
          if(ex>0.){                               // agate: bands of irregular width (a monotone warp of the ring index)
            float js=float(w>>3)*.37,x=float(n)*q2/max(T,1e-12),xw=x+.34*sin(x*ex+js),f=fract(xw),dr=2.*r*float(n)/max(T,1e-12)*(1.+.34*ex*cos(x*ex+js));
            m=clamp(int(xw),0,n-1);float r0=r-f/max(dr,1e-6),r1=r+(1.-f)/max(dr,1e-6);lo2=max(r0,0.);lo2*=lo2;hi2=max(r1,0.)*max(r1,0.);
          }else if(q2<a0){m=0;lo2=0.;hi2=a0;}else{float k=min(floor((q2-a0)/max(a,1e-12)),float(n-2));m=1+int(k);lo2=a0+k*a;hi2=lo2+a;}
          int j=n-1-m;rc=mbRing(sq,j);
          if(m>0)inC=mbRing(sq,j+1);if(j>0)ouC=mbRing(sq,j-1);
          rlo=sqrt(max(lo2,0.));rhi=sqrt(max(hi2,0.));fr=(q2-lo2)/max(hi2-lo2,1e-9);
        }
        if(!sh){
          float g=max(length(nr*J),1e-7),ei=inC>=0?(r-rlo)/g:1e4,eo=(rhi-r)/g;
#if HD>=1
          vec2 gv=nr*J/g;eDir=eDirM;
#endif
          C0=slot*8+rc;hit=true;wpx=(rhi-rlo)/g;tl=v;
          bestE=eMin;bestCol=eCol;
          if(ei<bestE){bestE=ei;bestCol=slot*8+inC;}
          bool need=false;
          if(eo<bestE){bestE=eo;if(ouC>=0)bestCol=slot*8+ouC;else{bestCol=-1;need=true;}}
          if(be<bestE){bestE=be;bestCol=slot*8+bxC;need=false;}
          if(bin)wpx=2.*w0b/beG;
#if HD>=1
          if(bestE==ei)eDir=-gv;else if(bestE==eo)eDir=gv;
#endif
          if(need&&bestE<2.){                     // colour just outside this drop: trace on from there
            sh=true;vec2 v1=nr*(sqrt(max(T,0.))+g*.8);float q1=dot(v1,v1);
            p=c+v1*(q1<Rc2?sqrt(max(s*(1.-T/max(q1,1e-12)),0.)):1.);
            if(fl){baseC=slot*8+outC;slot++;}
          }else dn=true;
        }else{C1=slot*8+rc;dn=true;}
      }
      if(go){
        if(!sh){
          float g=max(length(nr*J),1e-7),e=(r-sqrt(max(T,0.)))/g;
          if(e<eMin){eMin=e;eCol=slot*8+outC;
#if HD>=1
            eDirM=-nr*J/g;
#endif
          }
        }
        float k=sqrt(max(s*(1.-T/max(q2,1e-12)),1e-10));
        if(!sh)J=(k*mat2(1.)+(s*T/(k*q2*q2+1e-20))*outerProduct(v,v))*J;
        p=c+v*k;
        if(fl){baseC=slot*8+outC;slot++;}
      }
    }
  }
  if(!hit){C0=baseC;bestE=eMin;bestCol=eCol;}
  if(sh)bestCol=C1>=0?C1:baseC;
  if(bestCol<0){bestCol=C0;bestE=1e4;}
  // ---- inks
  // Resolve the three inks that every sample needs directly. The metal is always
  // ink 6 of this bath, so its component in the packed palette is constant.
  int pal0=(C0>>3)==0?palC:palP;
  vec3 i0=mbInk(C0,palC,palP),i1=mbInk(bestCol,palC,palP),gold=mbInk(6,pal0,pal0);
  if(!gal){   // colour wells: every ink is fed by its own band (deep inks by the bass ... pale inks by the air)
    int ik=C0&7;vec4 e1=vec4(equal(ivec4(ik),ivec4(0,1,2,3))),e2=vec4(ik>=6,ik==4,0.,0.);
    float lv=dot(uB1,e1)+dot(uB2,e2)+(ik==5?.5*(uB2.z+uB2.w):0.),
          on=dot(uO1,e1)+dot(uO2,e2)+(ik==5?max(mbOZ,mbOW):0.);
    i0*=.94+.22*lv+.2*on;
  }
  // ---- the ink tide: every ink is fed by its own band (deep inks by the sub and bass ... pale inks by the
  // air), so each frequency range lights and saturates its own family of inks across the whole print
  {int ik=C0&7;vec4 e1=vec4(equal(ivec4(ik),ivec4(0,1,2,3))),e2=vec4(ik>=6,ik==4,0.,0.);
   float tl2=dot(uB1,e1)+dot(uB2,e2)+(ik>=4?.68*(uB2.z+uB2.w):0.),tn=dot(uO1,e1)+dot(uO2,e2)+(ik==5?max(mbOZ,mbOW):0.);
   float tq2=clamp(tn*.45,0.,1.)*.8;i0=mix(i0,i0*i0*1.35+.03,tq2);i1=mix(i1,i1*i1*1.35+.03,tq2);
   i0*=.9+.34*tl2;i1*=.9+.34*tl2;}
  int sty=(C0>>3)==0?styC:styP;
  float lodR=smoothstep(.6,2.5,wpx);
  // ink body: denser toward the drop's rim, faint growth lines inside wide rings (low-mids deepen them)
  float body=.8+.32*pow(clamp(fr,0.,1.),1.6);
  float gl1=min(abs(fr-.333),abs(fr-.667))*wpx;
  // On a hat the two existing growth lines take up pigment, even on prints away from the bath.
  float treble=.5*(uB2.z+uB2.w),tap=max(mbHK,.65*max(mbOZ,mbOW));
  // Let the pigment settle a little more slowly than the bright crest of a hat.
  float stain=tap*(1.5-.5*tap);
  float growth=(1.-smoothstep(.4,1.4,gl1))*smoothstep(7.,16.,wpx);
  body-=(.1+.12*uB1.z+.12*treble+.24*stain)*growth;
  // ink texture in the drop's own coordinates (combing stretches it into veins along the flow): mottle, then
  // fine pigment granulation that gathers toward the rim, each octave fading before it would alias
  float jn=max(length(J[0]),length(J[1]));
  vec2 tq=rot(.62)*tl;
  if(jn<.0131){                                    // (every octave below has faded out beyond this footprint)
  vec2 n0=tq*44.+float(C0)*7.3,n1=tl*131.+3.1,n2=tq*430.+9.7,n3=tq*23.+float(C0);
#ifdef PHONE
  // Skip octaves only beyond the zero end of their footprint fades.
  vec4 nz=vec4(.5);
  nz.xw=mbVn2(n0,n3);
  if(jn<.00344)nz.y=mbVn(n1);
  if(jn<.00094)nz.z=mbVn(n2);
#else
  vec4 nz=mbVn4(vec4(n0.x,n1.x,n2.x,n3.x),vec4(n0.y,n1.y,n2.y,n3.y));
#endif
  float mt=(nz.x-.5)*(1.-smoothstep(.15,.45,44.*jn))+.6*(nz.y-.5)*(1.-smoothstep(.15,.45,131.*jn));
  float gr=(nz.z-.5)*(1.-smoothstep(.12,.4,430.*jn));
  float vk=abs(nz.w-.5),vw=23.*jn*1.2+.012;  // pigment veins: wandering iso-lines in wide rings
  body*=1.+.13*mt+.4*gr*(.4+fr)-.08*(1.-smoothstep(0.,vw,vk))*(1.-smoothstep(.08,.3,23.*jn));
  }
#if HD>=2
  if(jn<.0025){                                    // the finest pigment floc: two more octaves that only exist once a pixel is small enough
    vec2 gra=mbVn2(tq*860.+3.3,tq*1720.+11.7);
    body*=1.+.26*(gra.x-.5)*(1.-smoothstep(.12,.4,860.*jn))+.22*(gra.y-.5)*(1.-smoothstep(.12,.4,1720.*jn));
  }
#endif
  vec3 c0=i0*mix(1.,body,lodR);
  // ---- the combed frill: fine silky ridging rippling smoothly along the ink's flow with the mids & presence
  {float fw=58.+64.*(uMid*.55+uB2.y*.45),fp=fract(tq.y*fw+tl.x*fw*.55+uMT*.42);
   float fc=.5+.5*cos(TAU*fp),amp=(.10+.18*uB1.w+.20*uB2.x+.16*uMid+.18*uO2.x+.34*treble)*(1.-smoothstep(.004,.012,jn));
#if HD>=1
   // Suppress the fine comb when its teeth would crowd together on a bent ribbon.
   // Where the hat has picked out a growth line, let the line read through the comb.
   amp*=1.-max(smoothstep(.24,.54,fw*jn),.8*growth*stain)*smoothstep(.5,1.5,uDetail);
#endif
   float fm=amp*(fc-.5);c0*=(1.+fm);}

  if((C0&7)==6){                                   // metallic ink / gold leaf: sheen that is combed with the ink
    float sf=1.-smoothstep(.2,.6,11.*jn),sv=.5+.5*sin(dot(tl,vec2(.8,.6))*11.+fr*2.5-uTime*.6)*sf;
    vec2 fq=tl*90.,fi=floor(fq);float fl=h21(fi+5.3);       // sparse glints carried by the flow: stars on the highs
    vec2 fv=(fq-fi-.25-.5*vec2(fl,fract(fl*17.3)))/max(90.*jn,1e-4);float fd=length(fv),hon=mbOZ+mbOW,rl=1.5+5.*hon;
    float st=smoothstep(1.6,.4,fd)+.7*(smoothstep(.9,.15,abs(fv.y))*max(0.,1.-abs(fv.x)/rl)+smoothstep(.9,.15,abs(fv.x))*max(0.,1.-abs(fv.y)/rl));
    float tw=step(lfh?.84:.93,fl)*st*(.5+.5*sin(uTime*4.+fl*60.))*(.3+uB2.z+uB2.w+1.6*hon)*(1.-smoothstep(.15,.4,90.*jn));
    c0=i0*(.75+.75*sv*sv)*mix(1.,body,.5)*(1.+.35*uB2.y)+vec3(1.,.9,.7)*(pow(max(sv,0.),10.)*(.45+.5*uO2.y)+tw*lodR*1.5);
    if(lfh){                                       // gold leaf: crinkled facets catching the light, hairline cracks
      vec3 nz=vec3(mbVn2(tl*28.,tl*70.),mbVn(tl*45.+3.));
      float fd2=1.-smoothstep(.15,.45,70.*jn),cr=mix(.5,nz.x*.6+nz.y*.4,fd2);
      float ck=(1.-smoothstep(0.,.03+70.*jn*.6,abs(nz.z-.5)))*fd2;
      // bright yellow gold (green kept near .8 of red at every tone, so it never drifts to copper) or silver
      c0=mix(lsv?vec3(.16,.17,.19):vec3(.46,.38,.08),lsv?vec3(1.35,1.4,1.5):vec3(1.75,1.52,.42),smoothstep(.2,.68,cr))*(1.+.5*uB2.y+.9*uO2.y)*(1.-.6*ck)*(.45+.55*smoothstep(.5,2.5,bestE))
        +(lsv?vec3(.9,.95,1.):vec3(1.,.93,.6))*tw*2.5;
    }
  }
#if HD>=1
  if(!lfh){
    float wg=smoothstep(4.,20.,wpx);
    if(wg>0.){
      // footprint: between the longest stretch and the area footprint, so ink that a comb has drawn out keeps its figure
      // as long fine streaks along the flow (the 9+ samples a pixel resolve their thin side)
      float gf;vec4 fg=mbFigure(hit?tl:p,sqrt(max(jn*sqrt(abs(determinant(J))+1e-12),1e-12)),float(C0)*.173+float(pal0)*.61,gf);
      vec3 isib=mbInk((C0+3)&7,pal0,pal0);
      float st=wg*.72,ly=dot(i0,vec3(.3,.59,.11)),dk=1.-smoothstep(.04,.26,ly),br=1.-dk;
      float hi=uB2.z+uB2.w+mbOZ+mbOW,bl=mix(uB1.w+.4*uB1.z+.5*uB2.x+uO2.x,hi,fg.w);       // big stones ride the mids, fine ones the highs
      // tone on tone: a deep shade of the ink itself (darker and more saturated, never greyer), so a figured ink still reads
      // as one colour from across the room
      vec3 nc=c0/max(max(c0.r,max(c0.g,c0.b)),1e-3),deep=c0*mix(vec3(.6),nc,.75)*.8;
      c0=mix(c0,deep,st*br*clamp(max(1.-fg.x,0.)*1.7,0.,1.));
      c0*=mix(1.,max(fg.x,1.),st)*(1.+st*.85*max(fg.x-1.,0.)*bl);
      c0*=1.-st*br*.46*fg.z;
      c0=mix(c0,isib*(.8+.5*min(fg.x,1.3))*(1.+.25*hi),st*mix(.68,.055,dk)*fg.y);
      {float sl=dot(isib,vec3(.3,.59,.11));c0+=isib*min(max(1.,.2/max(sl,1e-3)),6.)*st*dk*fg.z*(.26+.7*bl);}   // (a dark sibling ink is lifted to a visible lace, hue kept)
#if HD>=3
      c0=mix(c0,gold*(1.1+1.4*(uB2.w+mbOW+mbOZ))+vec3(.3,.26,.1)*(mbOW+mbOZ),gf*st);
#endif
    }
  }
#endif
  float cov=.5*(1.-smoothstep(0.,1.,bestE));
  vec3 col=mix(c0,i1*mix(1.,.95,lodR),cov);
  col=mix(.5*(c0+i1),col,lodR);                    // rings squeezed below a pixel melt into their mix
  // veins: hairlines along every ink edge (none, sumi dark, gold, pearl); the mids and the lead light them
  float vn=(1.-smoothstep(.25,1.15,bestE))*smoothstep(1.5,6.,wpx),lt=.6*uB1.w+.5*uB2.x+1.2*uO2.y;
  if(sty==1)col=mix(col,col*.18,vn*.8);
  else if(sty==2)col=mix(col,gold*(1.3+.8*build+uDrop+lt),vn*.9);
  else if(sty==3)col=mix(col,vec3(1.25,1.22,1.15)*(1.+.4*lt),vn*.7);
  // Give the luminous vein a darker shoulder in the same ink. Keep the centre narrow and
  // tint the reflection with the print's own metal so adjacent highlights stay distinct.
  float shoulder=1.-smoothstep(0.,3.,bestE);
  col*=1.-shoulder*lodR*(1.-.7*vn)*(.18*treble+.41*stain);
  col+=(gold*.35)*shoulder*(.25*build+.5*uDrop+.4*lt);
  col+=mix(vec3(1.,.93,.8),gold,.55)*vn*(.78*treble+.23*(mbOZ+mbOW)+.24*mbHK);
  // ---- purfling: an inlaid hairline that follows every ink edge at a fixed distance on the sheet (dark in a bright ink,
  // luminous in a dark one); it fades out before it would crowd the edge or the far side of a narrow band. Every tier.
  {float d0=.0062/max(px,1e-6),pf=(1.-smoothstep(.45,1.15,abs(bestE-d0)))*smoothstep(2.6,4.,d0)*smoothstep(d0*2.6,d0*4.,wpx)*lodR;
   float ly=dot(i0,vec3(.3,.59,.11)),dk=1.-smoothstep(.04,.26,ly);
   float hq=uB2.z+uB2.w+1.5*(mbOZ+mbOW);                        // (the highs run along the inlay too: the dark line turns to light on a hat)
   col=mix(col*(1.-.42*pf*(1.-dk)*(1.-min(hq*.5,1.)))+vec3(1.,.95,.84)*pf*(1.-dk)*min(.2*hq,.5),col+i1*(.3+.5*(uB2.x+uO2.y)+.3*hq),pf*dk*.8);}
#if HD>=1
  // ---- the wet ink stands up from the bath: each edge is a meniscus catching the studio light from the top left
  {float bev=exp(-bestE/(1.1+.25*float(HD))),nd=dot(eDir,vec2(-.58,.81))*lodR;
   // A narrow trough inside the wet edge separates the bright hairline from the body.
   // Let it disappear on compressed feathers before it can merge with the next vein.
   float relief=smoothstep(.5,1.8,uDetail)*smoothstep(5.,15.,wpx/MBPQ);
   float trough=1.-smoothstep(.22,1.3,abs(bestE/MBPQ-1.85));
   col*=1.+(.3+.05*float(HD))*nd*bev-relief*(.42-.13*nd)*trough;
   col+=vec3(1.,.97,.92)*(.1+.05*float(HD))*max(nd,0.)*max(nd,0.)*exp(-(bestE-.8)*(bestE-.8)/.8)*(1.+uB2.z+mbOZ);}
#endif
  // hat spatter on top
  if(spA>0.){
    vec3 sK=mbInk(spK,palC,palC),sR=mbInk(spR,palC,palC);
    col=mix(col,mix(sK,sR*(spR==6?1.6:1.3)*(1.+.7*mbHK*spF),spM),spA);
  }
  col+=mix(vec3(.9,.91,1.),gold,.5)*(.27+.19*mbHK)*spC;  // wet crests on the live sheet
  res=wpx;old=float(C0>>3);
  return col;
}
// ---- the hovering spheres (v23): in every other row of prints, one place on each side of the walk (x = +-1.75 .. 3.05) where the hash
// puts a globe seven times in ten. Each globe is covered in a marbled print of its own and hovers over the prints beside the walk;
// a = how far they have risen out of the paper (0: sunk under it). out o: spin angle, tilt, print seed, risen (0 = absent)
// kh: the row's number for the hash, counted on by the rows a flight travelled (mod 32), so the globes stay put when the flight hands over
// to the live print's twin
// (v25) C: the camera. A globe the camera passes close over sinks a little, so it is never sliced by the lens: its top stays
// under about three fifths of the camera's height, more freely the further it is to the side
// (Dec 5) it no longer sinks through the paper. (Dec 8) The owner: make the in and out more natural. A rise, e = 0..1 (a return is
// the same backwards): the print bulges (a low cap of the print's own paint that grows out of a point), rounds into a ball sitting
// in the print, lifts off slowly on a neck of paint that thins and pinches (see the neck in the loop), and eases to a hover; the
// globe's own marbling spreads up over it from the print's as it rounds. out sk: (horizontal stretch, vertical squash, radius)
// (Dec 10) the owner: still too quick and mechanical. The rise now runs on its own steady clock (JS: 7.5 s from the first stir to
// the hover; a return runs it backwards), so every stage has its own time and easing. Local time lt (s, each globe a little late):
// 0-1.6 the print's marbling gathers and dimples toward the spot; .9-2.8 the bulge swells out of it (eased in and out); 1.8-3.4 it
// rounds into a ball; 3.2-4.3 it is drawn up slowly on its neck and stretches tall; 4.3 the neck pinches, the ball jiggles (stretch,
// squash, settle) and a ring runs out where the neck snapped back; 4.3-6.3 it is pulled up and overshoots its hover a little before
// settling. On the way down (dr = 0) it squashes and wobbles where it touches the print instead. o.w = lt.
vec4 mbOrb(float k,float kh,float s,float a,float bt,float sw,vec3 C,float dr,out vec4 o,out vec3 sk){
  uint h=mbH(uint(max(kh+64.,0.))*2654435761u^uint(max(s+2.,0.))*40503u^0x51f15e7du);
  vec4 f=vec4(float(h&255u),float((h>>8)&255u),float((h>>16)&255u),float(h>>24))/255.;
  float r=.24+.34*f.x,lt=max(a*7.5-1.1*f.z,0.)*step(.3,f.w);
  float sp=(1.+floor(f.y*2.99))/24.*(f.z<.5?-1.:1.); // (a whole number of turns over the 3600-beat clock, so it never jumps)
  float bob=.06*sin(TAU*(sp*2.*bt+f.x));
  vec2 xy=vec2(s*(1.75+1.25*f.z),k*3.78+(f.w-.5)*1.3);
  float hm=max(.6*C.z-r+.8*max(length(C.xy-xy)-r-.3,0.),-r-.05);
  float hT=min(r+.32+1.02*f.y+.14*sw+bob,hm);                // (risen; breathes gently on bass waves)
  // squash: a melting globe slumps (and one the lens passes close over flattens rather than sinking); it widens as it slumps
  float tp=lt-4.3,ep=exp(-2.*abs(tp)),wv=sin(TAU*1.6*abs(tp));
  // rising: stretched tall on the neck, then a decaying jiggle from the pinch; sinking: squash and wobble from the touch-down
  float jg=mix(tp<0.?-.2*ep*wv:0.,tp<0.?.15*smoothstep(3.3,4.3,lt):.15*ep*cos(TAU*1.6*tp),dr);
  float sq=mix(.3,1.,smoothstep(1.8,3.4,lt))*(1.+jg)*clamp((hT+r)/(2.*r),.05,1.),ha=min(inversesqrt(max(sq,.01)),1.65),rv=r*sq;
  // the lift: a slow pull against the neck, then after the pinch a soft underdamped spring (no jump in speed, about 10% overshoot,
  // at its top 1.4 s after the pinch)
  float hl=.2*smoothstep(3.2,4.3,lt)+.8*(tp>0.?1.-exp(-1.6*tp)*(cos(2.2*tp)+.727*sin(2.2*tp)):0.);
  // the cap grows out of the print: seen from above its footprint widens evenly (eased) over 1.7 s, then it stands up into a ball
  float fF=smoothstep(.9,2.6,lt),ht=(lt<2.6?-rv*sqrt(max(1.-fF*fF,0.)):rv*smoothstep(2.6,3.4,lt))+max(hT-rv,0.)*hl;
  o=vec4(TAU*(sp*bt+f.x),(f.z-.5)*1.7,float(h>>9),lt);
  sk=vec3(ha,sq,r);
  return vec4(xy,ht,r);
}
void realm(){
  vec2 s0=scr();
  // (v25) the camera never backs off to an endless field of small prints: the engine's zoom is eased so that from about .6 up it
  // is the plain zoom and below that it flattens out (.15 shows what .27 would), smooth and monotone, so a zoom stays one camera
  // move in the same world; the camera's own height (JS) stays within a quarter of the framing (see marblZE in helpers.js)
  float zm=sqrt(uZoom*uZoom+.05)*.86*clamp(mod(uP2.w,4096.)/4095.,.75,1.);
  // ---- the camera (v25): it pans over the floor of prints and the globes, tilting only slightly (JS: marblCam).
  // uSeed.z = q12(pitch) + 4096 * q12(yaw)   uSeed.w = q17(y) + 2^17 * (rows travelled / 2) + 2^22 * twin row code
  // uM2[2].z: + 8192 * q11(x)   uP1.x: + 2^18 * (16 * re-pour count)   uM2[2].x: spheres q8 + yaw/x fine bits
  int c26=int(uSeed.z),c27=int(uSeed.w),c25=int(floor(uP1.x/262144.)),c28=int(uM2[2].x);
  float cth=float(c26&4095)/4095.*1.5,cya=float(((c26>>12)<<4)|((c28>>8)&15))/65536.*TAU-PI,snT=sin(cth),csT=cos(cth);
  // (v25) the camera only ever tilts slightly (JS keeps the pitch under .35 rad), so every ray meets the floor of prints well short of
  // any horizon: plain perspective, no far-row curl, no ceiling of prints, no horizon band (the old hallway is gone: the owner,
  // 26 Nov, "never have it go so far up where you just see endless ones")
  float Dn=max(csT-s0.y*snT,.2),Dc=Dn;
  float px=1./(uRes.y*zm*Dc),nv=s0.y*csT+snT;
  mat2 cR=rot(cya);
  float lwf=uM2[2].z;
  vec2 cpos=vec2(float((int(floor(lwf/8192.))<<6)|((c28>>12)&63))/131072.*24.-12.,float(c27&131071)/131072.*32.-24.),p=cR*(vec2(s0.x,nv)/(zm*Dc))+cpos;
  // the pixel's footprint on the floor (sheet units per pixel, a 2x2 matrix: far rows are squeezed in depth only)
  mat2 J0=cR*mat2(px,0.,s0.x*snT/Dc*px,(csT*Dc+nv*snT)/Dc*px);
  px=max(px,length(J0[1]));
  vec2 pW=p;                                       // (the floor point in the world, for the spheres' shadows)
  float build=mod(floor(uP2.x/4096.),256.)/255.;
  const vec2 SH=vec2(1.42,.88),PP=2.*SH+.13,SHB=SH+.0325;   // (Dec 4) SHB: the prints reach into half the old gutter, so the mounts are half as wide
  // ---- a print is pulled (uM2[2].z = q48(beats since the pull began) + 1024*hinge side + 4096*flooded):
  // the sheet glows as it rises and leaves a pale ghost of the print on the bath
  float lw=mod(lwf,8192.),la=mod(lw,1024.)/48.,lsd=mod(floor(lw/1024.),4.),gsl=floor(lw/4096.);
  float pghost=0.;
  if(lw>0.){
    pghost=clamp((la-.4)/1.2,0.,1.)*(1.-clamp((la-9.5)/1.5,0.,1.));
    pghost=pghost*pghost*(3.-2.*pghost);            // (eased, so it never switches on as a step)
  }
  // ---- gallery layout (v24): museum-grade varied-size marbled plates & faceted geometric shards!
  // Zero bunched 2x2/4x4 stamp clusters and zero jerky odd-row side-slips. Odd rows carry an invariant mod-64
  // golden stagger so twin-row handovers stay pixel-identical forever, while every gallery cell becomes a bold
  // architectural composition: bevelled hero octagon, diagonal twin triangles, chevron spearhead + wing shards,
  // golden-ratio trapezoids, diagonal K-cut faceted trio, or oblique diamond-ribbon triptych.
  float ry=floor(p.y/PP.y+.5);
  int ryI=(int(floor(ry+.5))+(((c27>>17)&31)*2)+4096)&63;
  float oddRow=float(ryI&1);
  float sx=oddRow*(.28+.44*fract(float(ryI>>1)*.381966+.17))*PP.x;
  float rx=floor((p.x-sx)/PP.x+.5);
  vec2 q=p-vec2(rx*PP.x+sx,ry*PP.y),qCell=q;
  bool gal=rx!=0.||(ry!=0.&&ry!=float((c27>>22)*2+6)-6.*step(float(c27>>22),.5));
  int sd=0,shId=0;float lpx=px,band=0.,wvf=0.;mat2 Mq=mat2(1.);   // Mq: world to print coordinates on the floor (Dec 8)
  vec2 bx0=abs(q)-SHB;
  float dS=max(bx0.x,bx0.y);
  vec2 eN=bx0.x>bx0.y?vec2(q.x<0.?-1.:1.,0.):vec2(0.,q.y<0.?-1.:1.);
  if(gal){
    // a drop/impact re-pours the whole gallery: a front runs out from under the camera and transforms every shard it passes
    float wr=uDrop>.004?48.*(1.-uDrop):1e3,wd=length(vec2(rx*PP.x+sx,ry*PP.y)-cpos);
    wvf=exp(-abs(wd-wr)*.7)*min(uDrop*3.,1.);
    uint hc=mbH(uint(max(rx+512.,0.))*73856093u^uint(ryI+512)*19349663u^uint(((c25>>4)+(wd>wr?3:0))&3)*2654435761u);
    float f0=float((hc>>21)&31u)/31.,f1=float((hc>>26)&31u)/31.;
    vec2 sgn=vec2(((hc>>16)&1u)!=0u?1.:-1.,((hc>>31)&1u)!=0u?1.:-1.);
    vec2 qS=q*sgn;
    vec2 bx=abs(qS)-SHB;
    dS=max(bx.x,bx.y);
    eN=bx.x>bx.y?vec2(qS.x<0.?-1.:1.,0.):vec2(0.,qS.y<0.?-1.:1.);
    int arch=int((hc>>17)%10u);
    vec2 shCen=vec2(0.);float shSc=1.,shRot=0.;
    const float GH=.0325;
    if(arch==1){                                   // bevelled octagonal grand museum plaque
      float cB=(SHB.x+SHB.y)*.70710678-(.26+.14*f0),hB=dot(abs(qS),vec2(.70710678))-cB;
      vec2 nD=vec2(qS.x<0.?-.70710678:.70710678,qS.y<0.?-.70710678:.70710678);
      // (Dec 4) the four corners cut off the octagon are small prints of their own in their own mounts, never black
      if(hB<0.){float h=hB+GH;if(h>dS){dS=h;eN=nD;}}
      else{float h=-hB+GH;if(h>dS){dS=h;eN=-nD;}shId=4+int(qS.x>0.)+2*int(qS.y>0.);shCen=sign(qS)*(SHB-.16);shSc=1.3;shRot=.7;}
    }else if(arch==2||arch==3){                    // diagonal bisected twin sweeping triangles
      float ang=.50+.24*f0,c1=(f1-.5)*.22;vec2 n1=vec2(sin(ang),cos(ang));float L1=dot(qS,n1)-c1;
      if(L1<0.){float h=L1+GH;if(h>dS){dS=h;eN=n1;}shId=1;shCen=vec2(-.46,-.26);shSc=1.18;shRot=-.35;}
      else{float h=-L1+GH;if(h>dS){dS=h;eN=-n1;}shId=2;shCen=vec2(.46,.26);shSc=1.18;shRot=.35;}
    }else if(arch==4||arch==5){                    // faceted chevron spearhead + twin sweeping wing shards
      float ang=.54+.16*f0,cV=.24+.22*f1;vec2 nA=vec2(cos(ang),sin(ang)),nB=vec2(cos(ang),-sin(ang));
      float La=dot(qS,nA)-cV,Lb=dot(qS,nB)-cV;
      if(La<0.&&Lb<0.){
        float ha=La+GH,hb=Lb+GH;if(ha>dS){dS=ha;eN=nA;}if(hb>dS){dS=hb;eN=nB;}
        shId=1;shCen=vec2(-.52,0.);shSc=1.12;
      }else if(qS.y>=0.){
        float ha=-La+GH,hy=-qS.y+GH;if(ha>dS){dS=ha;eN=-nA;}if(hy>dS){dS=hy;eN=vec2(0.,-1.);}
        shId=2;shCen=vec2(.68,.44);shSc=1.26;shRot=.45;
      }else{
        float hb=-Lb+GH,hy=qS.y+GH;if(hb>dS){dS=hb;eN=-nB;}if(hy>dS){dS=hy;eN=vec2(0.,1.);}
        shId=3;shCen=vec2(.68,-.44);shSc=1.26;shRot=-.45;
      }
    }else if(arch==6||arch==7){                    // asymmetrical golden-ratio trapezoids / architectural duo
      float slp=arch==6?(.24+.16*f0):0.,c1=.22+.24*f1;vec2 n1=normalize(vec2(1.,slp));float L1=dot(qS,n1)-c1;
      if(L1<0.){float h=L1+GH;if(h>dS){dS=h;eN=n1;}shId=1;shCen=vec2(-.54,0.);shSc=1.12;}
      else{float h=-L1+GH;if(h>dS){dS=h;eN=-n1;}shId=2;shCen=vec2(.88,0.);shSc=1.22;shRot=1.5708;}
    }else if(arch==8){                             // diagonal K-cut faceted trio (huge triangle + 2 bold wedges)
      vec2 n1=normalize(vec2(.56,.83)),n2=normalize(vec2(.86,-.51));
      float L1=dot(qS,n1)-(-.10+.18*f0);
      if(L1<0.){float h=L1+GH;if(h>dS){dS=h;eN=n1;}shId=1;shCen=vec2(-.48,-.28);shSc=1.18;shRot=-.52;}
      else{
        float h1=-L1+GH;if(h1>dS){dS=h1;eN=-n1;}
        float L2=dot(qS,n2)-(.18+.22*f1);
        if(L2<0.){float h2=L2+GH;if(h2>dS){dS=h2;eN=n2;}shId=2;shCen=vec2(-.18,.44);shSc=1.25;shRot=.42;}
        else{float h2=-L2+GH;if(h2>dS){dS=h2;eN=-n2;}shId=3;shCen=vec2(.86,.12);shSc=1.25;shRot=-.68;}
      }
    }else if(arch==9){                             // oblique diamond-ribbon triptych (2 corner triangles + diagonal band)
      float ang=.56+.14*f0,bw=.44+.08*f1;vec2 n1=vec2(cos(ang),sin(ang));float L1=dot(qS,n1);
      if(L1<-bw){float h=(L1+bw)+GH;if(h>dS){dS=h;eN=n1;}shId=1;shCen=vec2(-.88,-.42);shSc=1.26;shRot=.55;}
      else if(L1>bw){float h=(bw-L1)+GH;if(h>dS){dS=h;eN=-n1;}shId=2;shCen=vec2(.88,.42);shSc=1.26;shRot=.55;}
      else{
        float ha=L1-bw+GH,hb=-L1-bw+GH;if(ha>dS){dS=ha;eN=n1;}if(hb>dS){dS=hb;eN=-n1;}
        shId=3;shCen=vec2(0.);shSc=1.15;shRot=-.62;
      }
    }
    eN*=sgn;
    uint hSh=mbH(hc^uint(shId+1)*0x9e3779b9u);
    sd=int(hSh&0xffffu);
    band=mod(rx+float(shId)*2.3+3.,8.);
    mat2 sR=rot(shRot*sgn.x*sgn.y);
    q=sR*(qCell-shCen*sgn)*shSc;
    mbJ=sR*J0*shSc;Mq=sR*shSc;
    lpx=px*shSc;
  }else{
    mbJ=J0;
  }
  float eAlong=dot(qCell,vec2(-eN.y,eN.x));
  float lE=max(length(eN*J0),1e-6);
  // ---- the hovering spheres: the ray from the camera (height 1/zm over the floor, focal length 1) is tested against the globes in the rows
  // it crosses while it is below their highest top, nearest first. A hit is sampled as a print (the one sampling call below) at its point
  // on the globe: the print wraps round it mirrored (left half and right half), its height is the sine of the latitude (equal area).
  float sA=float((c28&255)|((c28>>18)<<8))/16383.,sDr=float(c25&15)/15.,sw0=floor(uP2.w/4096.)/4095.*1.5,bt=uP1.z,oT=1e9,oE=0.,hal=0.,halT=1e9,osh=0.;
  vec3 oN=vec3(0.,0.,1.),oD=vec3(cR*vec2(s0.x,nv),-Dn);
  bool orb=false,fp=true;float oZ=0.,dInk=9.,oAO=1.;   // fp: the pixel shows the print's own paint (the floor, a bulge or a neck), at the world point pT
  float pdB=9.,pW1=0.,rEnv=0.,rBd=0.,oTy=0.,eNk=9.,dSh=1.;vec4 pS=vec4(0.),oNk=vec4(0.);vec3 oK=vec3(1.);vec2 pT=pW;
  if(sA>.001){
    vec3 C=vec3(cpos,1./zm);float dd=max(dot(oD,oD),1e-6),t0=0.,t1=-1.;const float HT=2.3,LY=3.78;
    if(Dn>1e-4){t0=max(0.,(C.z-HT)/Dn);t1=C.z/Dn;}else if(C.z<HT)t1=(HT-C.z)/max(-Dn,1e-4);
    t1=min(t1,t0+48.);
    float ka=floor((C.y+t0*oD.y)/LY+.5),kb=floor((C.y+t1*oD.y)/LY+.5),kd=kb>=ka?1.:-1.;ka-=kd;kb+=kd;
    vec4 oS=vec4(0.),oO=vec4(0.);
    int nI=16+int(min(uTime,0.));
    for(int i=0;i<16;i++){
      float k=ka+kd*float(i>>1);
      if(i>=nI||t1<t0||(k-kb)*kd>.5)break;
#ifdef PHONE
      // Decode only the presence, centre and radius before paying for mbOrb.
      float side=float(i&1)*2.-1.;
      float kh=mod(k+float((c27>>17)&31),32.);
      uint ho=mbH(uint(max(kh+64.,0.))*2654435761u^uint(max(side+2.,0.))*40503u^0x51f15e7du);
      float fz=float((ho>>16)&255u)/255.,fw=float(ho>>24)/255.;
      if(fw<.3||sA*7.5<=1.1*fz)continue;
      vec2 xy=vec2(side*(1.75+1.25*fz),k*3.78+(fw-.5)*1.3);
      vec2 off=pW-xy,cam=C.xy-xy;
      // Bound the entire camera-to-floor segment. The neck reaches at most
      // 1.45 * 1.65 radii, the ripple 2.3. Allow another 1.8 pixels for the halo.
      float pad=2.4*(.24+.34*float(ho&255u)/255.)+.02+1.8*t1/max(uRes.y,1.);
      vec2 away=max(min(cam,off),-max(cam,off));
      if(max(away.x,away.y)>pad){
        // The shadow can reach further along the light direction. Its centre
        // travels by the globe height (under 2.6 even during the overshoot).
        vec2 ray=vec2(.6163,-.7533);
        if(length(off-ray*clamp(dot(off,ray),0.,2.6))>pad+.12)continue;
      }
      vec4 o;vec3 sk;vec4 S=mbOrb(k,kh,side,sA,bt,sw0,C,sDr,o,sk);
#else
      vec4 o;vec3 sk;vec4 S=mbOrb(k,mod(k+float((c27>>17)&31),32.),float(i&1)*2.-1.,sA,bt,sw0,C,sDr,o,sk);
#endif
      // (Dec 5) traced in the globe's own space, where the squashed globe is round again
      vec3 kv=vec3(1./sk.x,1./sk.x,1./sk.y),oc=(C-S.xyz)*kv,oDk=oD*kv;float ddk=max(dot(oDk,oDk),1e-6);
      float b=dot(oc,oDk),tc=-b/ddk,bd2=max(dot(oc,oc)-b*b/ddk,0.),pw=max(tc,1e-3)/max(uRes.y,1.)/sk.x,eP=(S.w-sqrt(bd2))/max(pw,1e-6);
      // (Dec 10) a cap whose centre is still under the paper is drawn too (only its outline halo needs the centre above): it used to
      // appear only once its centre crossed the paper, at nearly full width in one go, which made the rise look quick
      float vis=smoothstep(1.5,4.,S.w/max(pw,1e-6))*step(.001,o.w)*step(0.,tc);
      if(eP>0.){
        float th=tc-sqrt(max(S.w*S.w-bd2,0.)/ddk);
        if(th>0.&&C.z+th*oD.z>0.&&th<oT&&vis>0.){oT=th;oS=S;oO=o;oE=eP;orb=true;oK=sk;oTy=0.;}
      }else{float hv=(1.-smoothstep(.8,1.8,-eP))*vis*step(0.,C.z+tc*oD.z)*smoothstep(.55,.95,sk.y);if(hv>hal){hal=hv;halT=tc;}}
      // (Dec 8) the neck: a waisted column of the print's paint round the globe's axis (a hyperboloid: radius^2 = a^2 + b2 (z - zw)^2),
      // from a wide foot on the print up into the globe's underside. While the globe still sits in the print it is hidden inside it;
      // as the globe lifts the waist thins to nothing and pinches, and the two halves draw back into the print and into the globe
      if(o.w>2.&&o.w<4.7){
        float rv=S.w*sk.y,rh=S.w*sk.x,z1=max(S.z-rv,0.)+.2*rv,r0=rh*mix(.75,1.45,smoothstep(2.6,3.6,o.w))*(1.-.35*smoothstep(3.6,4.7,o.w)),rt=.55*rh,na=.95*rt*(1.-smoothstep(3.2,4.3,o.w)),u=smoothstep(4.3,4.7,o.w);
        float kp=sqrt((r0*r0-na*na)/max(rt*rt-na*na,1e-7)),zw=z1*kp/(1.+kp),b2=(r0*r0-na*na)/max(zw*zw,1e-7);
        vec2 dx=C.xy-S.xy;float cz=C.z-zw,A=dot(oD.xy,oD.xy)-b2*oD.z*oD.z,B=dot(dx,oD.xy)-b2*cz*oD.z,Cc=dot(dx,dx)-na*na-b2*cz*cz,dc=B*B-A*Cc;
        if(dc>0.){
          float sr=sqrt(dc),tn=Cc/max(sr-B,1e-7),zn=C.z+tn*oD.z;   // (the root where the ray goes in; stable when A is near 0)
          if(sr-B>1e-7&&tn>0.&&tn<oT&&zn>=0.&&zn<=z1&&(zn<=zw*(1.-u)||zn>=z1-(z1-zw)*(1.-u))){
            oT=tn;oS=S;oO=o;oK=sk;orb=true;oTy=1.;oNk=vec4(na,b2,zw,r0);
            float ct=sr/max(abs(A),1e-5);eNk=ct*ct/max(2.*sqrt(na*na+b2*(zn-zw)*(zn-zw)),1e-5)/max(tn/max(uRes.y,1.),1e-6);
          }
        }
      }
      // its shadow on the floor point of this pixel (a slumped globe casts less of one)
      float d=length(pW-S.xy-vec2(.6163,-.7533)*max(S.z,0.)),ra=S.w*sk.x;
      osh=max(osh,smoothstep(1.6,3.2,o.w)*sk.y*.5*smoothstep(ra*1.25+.12,ra*.5,d)*(1.-.25*min(S.z,2.)));
      // (Dec 8) where it goes into the print (or comes out): the nearest such globe of this floor point (its swirl and ring ripple)
      if(o.w>.001&&o.w<6.){float rp=sk.z*2.3,dq=length(pW-S.xy)/rp;if(dq<min(pdB,1.)){pdB=dq;pS=vec4(S.xy,rp,o.w);}}
    }
    if(orb){
      vec3 X=C+oT*oD;vec2 v=X.xy-oS.xy;float rv=oS.w*oK.y,e=oO.w;oZ=X.z;
      if(oTy>.5){
        // the neck: the print's paint drawn up from the ring under its foot, twisting a little as it rises; continuous with the print at
        // its foot, and in the globe's shade under it
        float lv2=length(v);oE=eNk;oAO=1.-.5*smoothstep(.3,1.,X.z/max(oS.z-rv,1e-3));   // (in the globe's shade under it)
        oN=normalize(vec3(v,-oNk.y*(X.z-oNk.z)));
        pT=oS.xy+rot(1.1*X.z/max(rv,.05))*v*(oNk.w/max(lv2,1e-4));
      }else{
        vec3 kv=vec3(1./oK.x,1./oK.x,1./oK.y),ns=(X-oS.xyz)*kv/max(oS.w,1e-5);   // (Dec 5) the point on the round globe
        oN=normalize(ns*kv);
        // (Dec 8) its paint: the print's own, swelling up out of it (stretched from the middle of the bulge, meeting the print exactly where
        // the bulge meets it), giving way from the middle out to the globe's own marbling in swirling tongues with an ink edge as the bulge
        // rounds; by the time it is a ball sitting in the print it is all its own (so no part of a raised globe takes a neighbour's paint)
        float fo=smoothstep(.8,4.2,e),cr=oS.w*oK.x*sqrt(max(1.-oS.z*oS.z/max(rv*rv,1e-6),0.))*step(oS.z,rv);
        vec2 nz=mbVn2(ns.xy*2.3+fract(oO.z*.00137)*40.+oO.x*.3,ns.yz*4.1+3.7);
        // (out from the middle of the globe as seen from above, so a low flat dome changes over as gradually as a round one)
        float rx2=oS.w*oK.x,fl=.7*(1.-length(v)/max(rx2,1e-5))+.45*(nz.x-.5)*2.+.2*(nz.y-.5)-mix(1.25,-.75,fo),pe=2.6*oT/max(uRes.y,1.)/max(rx2,1e-5);
        dInk=mix(9.,abs(fl)/max(pe,1e-5),step(.001,fo)*step(fo,.999));
        if(fl<0.){pT=oS.xy+v*mix(.55,1.,clamp(length(v)/max(cr,1e-3),0.,1.));}
        else{
          fp=false;
          vec3 oDk=oD*kv,d1=vec3(cR*vec2(1.,0.),0.)*kv,d2=vec3(cR*vec2(0.,csT),snT)*kv;float nd=min(dot(ns,oDk),-1e-4);
          vec3 a1=oT/max(oS.w,1e-5)*(d1-dot(ns,d1)/nd*oDk),a2=oT/max(oS.w,1e-5)*(d2-dot(ns,d2)/nd*oDk),nl=ns;
          mat2 Rs=rot(oO.x),Rt=rot(oO.y);
          nl.xy=Rs*nl.xy;nl.yz=Rt*nl.yz;a1.xy=Rs*a1.xy;a1.yz=Rt*a1.yz;a2.xy=Rs*a2.xy;a2.yz=Rt*a2.yz;
          float lon=atan(nl.y,abs(nl.x)<1e-6?1e-6:nl.x),sl=lon<0.?-1.:1.,kx=sl*2./PI*SH.x*.98/max(dot(nl.xy,nl.xy),1e-4),ky=SH.y*.98;
          q=vec2((abs(lon)/PI*2.-1.)*SH.x*.98,nl.z*ky);
          mbJ=mat2(kx*(nl.x*a1.y-nl.y*a1.x),ky*a1.z,kx*(nl.x*a2.y-nl.y*a2.x),ky*a2.z)/max(uRes.y,1.);
          lpx=max(max(length(mbJ[0]),length(mbJ[1])),1e-6);
          gal=true;sd=int(oO.z)&0xffff;band=mod(floor(oO.z/7.),8.);
        }
      }
    }
    if(fp){
      // (Dec 8) where a globe goes into the print (or comes out) the print's marbling swirls round the spot, and a ring ripple runs out
      // through it (in on a rise: the paint gathers into the bulge); the swirl settles as the last of the globe goes in
      if(pdB<1.){
        float e=pS.w,m=1.-smoothstep(0.,2.8,e);rEnv=smoothstep(0.,.7,e)*(1.-smoothstep(2.2,2.9,e));
        vec2 dv=pT-pS.xy;float lv=length(dv),rr=lv/pS.z,R1=.1+.7*m;rBd=(rr-R1)/.08;float bn=exp(-rBd*rBd)*rEnv;
        // (Dec 10) the plop: a ring runs out from where the neck snapped back into the print (rising), or from where the globe came
        // down onto its paint (sinking); and the dimple: the surface sinks a little round the spot before the bulge swells out of it
        float tq=mix(4.3-e,e-4.3,sDr);
        if(tq>0.){float b2=(rr-.2-.75*tq)/.06,pb=1.4*exp(-b2*b2-1.8*tq)*(1.-smoothstep(.8,1.,rr));if(pb>bn){bn=pb;rBd=b2;}}
        float g=rr/.42;dSh=1.-.8*smoothstep(0.,.8,e)*(1.-smoothstep(1.,2.2,e))*g*exp(-g*g)*dot(dv/max(lv,1e-6),vec2(-.4417,.5399));
        pT=pS.xy+rot(rEnv*1.7*max(1.-rr,0.)*max(1.-rr,0.)+.3*bn)*dv*(1.-.06*rBd*bn);
        pW1=bn;
      }
      q+=Mq*(pT-pW);
    }
  }
  float dB=dS+.0055*(mbVn(qCell*23.)-.5);          // crisp deckled edge on every polygonal/triangular/rectangular shard
  float shm=smoothstep(.5,-.5,dB/lE),dB0=dB;
  if(orb&&!fp){shm=1.;dB0=-1.;dS=-1.;}            // (a globe is all print; the print's own paint on a bulge keeps its mount)
  float pxF=lE;
  vec3 col=vec3(0.);
  // ---- collage: torn prints laid over the live one (amount and seed from JS)
  float cAmt=mod(uP1.w,256.)/255.,tear=0.,tsh=0.;
  if(!gal&&cAmt>0.&&dB<.05){
    float cs=mod(floor(uP1.w/256.),4096.);
    for(int k=0;k<3;k++){
      float hk=h11(cs*.37+float(k)*.71),am=clamp(cAmt*1.7-float(k)*.35,0.,1.);
      if(am>0.){                                 // (am falls with k: no break needed)
        vec2 nk=vec2(cos(hk*TAU),sin(hk*TAU));
        float o=mix(2.,.12+.38*h11(hk*9.1)+.03*sin(uTime*.4+hk*9.),am*am*(3.-2.*am)),al=dot(p,vec2(-nk.y,nk.x));
        float d=dot(p,nk)-o+dot(vec2(.035,.012),mbVn2(vec2(al*9.,hk*50.),vec2(al*41.,hk*20.))-.5);
        if(d>0.){
          float zs=1.1+.5*h11(hk*3.3);
          gal=true;sd=int(cs)*7+k+1;tear=1.-smoothstep(.006,.013+px,d);tsh=0.;
          q=rot(hk*4.)*(p-nk*o)*zs;lpx=px*zs;mbJ=rot(hk*4.)*J0*zs;band=float(k*3);
        }else tsh=max(tsh,smoothstep(-.06,0.,d)*am);
      }
    }
  }
  float b=band,lv,on;
  if(gal){
    int bi=clamp(int(b+.5),0,7);vec4 e1=vec4(equal(ivec4(bi),ivec4(0,1,2,3))),e2=vec4(equal(ivec4(bi),ivec4(4,5,6,7)));
    lv=dot(uB1,e1)+dot(uB2,e2);on=dot(uO1,e1)+dot(uO2,e2);
  }else{lv=uB1.y;on=uO1.x;}
  // ---- ink drops landing in the live bath send ripples across the surface (refraction and crest light)
  // (only the ripples, which bend the view of the print, are traced before the sampling; the falling bead, its
  // shadow and the crown are drawn after it, from the same unrippled point q0)
  vec2 rq=vec2(0),q0=q;float crest=0.;
  if(!gal){
    for(int k=0;k<2;k++){
      int iw=int(k==0?uP2.z:uM2[2].y);
      float ag=float((iw>>11)&255)/48.-.5,sz=float(iw>>22);
      if(iw>0&&ag>=0.&&ag<=3.){                  // (no continue: early exits are costly for the D3D compiler)
        vec2 c=vec2((float(iw&63)/63.*2.-1.)*1.3,(float((iw>>6)&31)/31.*2.-1.)*.8),v=q-c;float d=length(v);
        // ripples: three crests expanding from the landing point, fading over three beats
        float A=.0055*exp(-ag*1.3)*(.6+.25*sz);
        for(int i=0;i<3;i++){
          float ri=.03+.36*ag-.055*float(i),x=(d-ri)/.014,g=exp(-x*x)*(1.-.28*float(i));
          rq+=v/max(d,1e-5)*A*x*g;crest+=g*A*90.*smoothstep(-.02,.02,ri);
        }
      }
    }
    q+=rq;
  }
  float t1=0.,oldA=0.;
  if(shm>0.){
    {
      // one sample at the pixel centre; where rings are squeezed below ~1.6 px (fine feathering) or at higher detail,
      // a rotated-grid set of extra samples resolves the sub-pixel veining instead of letting it speckle
      int ns=1,sb=MBSN+int(min(uTime,0.));
      for(int s=0;s<MBSN;s++){
        if(s>=ns||s>=sb)break;
        
#if HD>=1
        vec2 o=s<9?MBSS[s]:(fract(vec2(.5)+float(s)*vec2(.7548777,.5698403))-.5)*.9;
#else
#ifdef PHONE
        // Keep the centre and an opposing pair from the five-point grid.
        // Distant prints already using three samples retain their own offsets.
        vec2 o=s==2&&ns==3&&!(gal&&lpx>.006)?MBSS[3]:MBSS[s];
#else
        vec2 o=MBSS[s];
#endif
#endif
        float res,old;
        col+=mbSample(q+mbJ*o,lpx,gal,sd,build,res,old);oldA+=step(gsl-.5,old);
#if HD>=1
        if(s==0)ns=(res<(gal?1.1:1.6)||uDetail>1.5)?min(MBSN,int(uDetail*4.)+1):1;
#else
#ifdef PHONE
        if(s==0)ns=(res<(gal?1.1:1.6)||uDetail>1.5)?(uDetail>3.?9:(uDetail>1.5&&!(gal&&lpx>.006)?5:3)):1;
#else
        if(s==0)ns=(res<(gal?1.1:1.6)||uDetail>1.5)?(uDetail>3.?9:(gal&&lpx>.006?3:5)):1;
#endif
#endif
      }
      col/=float(ns);oldA/=float(ns);
      {float l=dot(col,vec3(.299,.587,.114));col=max(l+(col-l)*1.1,0.);}
    }
    // paper: tooth and laid fibres in sheet coordinates, each scale fading in only once it is wider than a pixel
    if(lpx<.0024){
    // (the four noises in one vectorised call: tooth, two layers of laid fibres, fine tooth)
    vec2 f0=rot(.9)*q*vec2(30.,560.),f1=rot(.9+1.9)*q*vec2(30.,560.)+17.;
#ifdef PHONE
    vec4 nz=vec4(0.);
    nz.x=mbVn(q*260.);
    if(lpx<.0009)nz.yz=mbVn2(f0,f1);
    if(lpx<.00037)nz.w=mbVn(q*1100.);
#else
    vec4 nz=mbVn4(vec4(q.x*260.,f0.x,f1.x,q.x*1100.),vec4(q.y*260.,f0.y,f1.y,q.y*1100.));
#endif
    t1=nz.x*(1.-smoothstep(.2,.6,260.*lpx));
    float fb=(smoothstep(.58,.82,nz.y)+smoothstep(.58,.82,nz.z))*(1.-smoothstep(.15,.5,560.*lpx));
    col*=.97+.06*t1-.09*fb+.05*(1.-smoothstep(.1,.4,1100.*lpx))*(nz.w-.5);
    }else col*=.97;
    // the gallery wall plays the spectrum: each column of prints is lit by its own band (bass left, air right)
    if(gal)col*=.78+.4*lv+.25*on;
    if(tear>0.)col=mix(col,vec3(.93,.9,.84)*(.9+.12*mbVn(q*180.)),tear);   // torn edge: the white paper core
    if(pghost>0.&&!gal){                          // what the pulled sheet left behind: a pale ghost of the print
      float g=pghost*oldA;
      col=mix(col,.55*col+vec3(.5,.48,.45)*(.9+.2*t1),g*.55);
    }
    // ---- the maker's chop: vermilion seal on full hero plates and pulled sheets (never clips diagonal shard edges)
    if(!orb&&(!gal||shId==0)&&dB0<-.12){float hk=h11(mod(uP2.x,4096.)*.0137+lsd*.31+.2),cA=0.,cC=.0022,cV=0.,cM=0.;vec2 cO=vec2(SH.x-.105,.05-SH.y);
     if(gal){cA=step(.88,fract(float(sd)*.6180339));cM=step(.5,fract(float(sd)*.377));}
     else if(pghost>0.){cA=smoothstep(1.3,1.5,la)*(1.-smoothstep(4.2,4.8,la));cC=.003*(1.+.25*(1.-smoothstep(1.3,1.6,la)));
       cO=vec2((hk<.5?-1.:1.)*(.35+.75*fract(hk*7.3)),(fract(hk*3.1)<.5?-1.:1.)*(.2+.5*fract(hk*5.7)));cV=step(.6,fract(hk*11.3));cM=step(.5,fract(hk*13.7));}
     else cA=step(.72,fract(mod(uP2.x,16.)*.6180339));
     if(cA>0.){
       vec2 cp=q-cO;if(cV>.5)cp=vec2(cp.y,-cp.x);cp=cp/cC+vec2(33.,3.5);
       float cw=cC/max(lpx,1e-6),bd=max(abs(cp.x-33.)-37.5,abs(cp.y-3.5)-6.5),bk=smoothstep(.5,-.5,bd*cw)*smoothstep(1.,2.5,13.*cw);
#ifdef PHONE
       if(bk>0.)col=mix(col,mix(vec3(.92,.07,.025),vec3(1.12,1.03,.86),max(mbChop(cp,cM)*smoothstep(.6,1.3,cw),smoothstep(-1.5,-1.,bd))),bk*cA);
#else
       col=mix(col,mix(vec3(.92,.07,.025),vec3(1.12,1.03,.86),max(mbChop(cp,cM)*smoothstep(.6,1.3,cw),smoothstep(-1.5,-1.,bd))),bk*cA);
#endif
     }}
  }
  col*=1.-.55*tsh;
  // ---- deep-water bath gutters between shards: bass-breathing luminous caustics, sheet shadows, gilded mounts & hi-hat edge glints
  {
    float rr=length(p/vec2(1.6,1.)),rg=.5+.5*sin(rr*7.-uTime*1.15-4.5*sw0);
    float cWave=.5+.5*sin(p.x*4.9+p.y*3.3-uMT*.85)*cos(p.y*5.7-p.x*2.6+uMT*.68);
    float caust=pow(max(cWave,0.),2.8)*(1.-smoothstep(.022,.085,pxF));
    vec3 bath=vec3(.007,.011,.020)*(1.+.75*rg*smoothstep(.4,3.,rr))*(1.+.65*uB1.y+.5*sw0);
    bath+=vec3(.022,.058,.082)*caust*(.28+.85*sw0+.45*uB1.x);
    // (Dec 5) the mount is black again (the owner did not like the gilt), still narrow and still filling every gap, with fine
    // white engraving on it: a hairline fillet on the print, a meeting rule, and down the middle of each print's half one of four
    // small motifs (a pearl chain, a running scroll with seeds, a lozenge chain, a twisted cord), chosen per print; a small white
    // rosette at every plate corner. The hats flash the pearls and seeds, the snare runs a sheen along the white, the kick lifts
    // the fillet, the mids put a faint blue breath in the black. Too small to draw sharp (far away), it fades to its average.
    // (Dec 8) the owner: the borders read grey zoomed out; "just have them be black". The grey was the engraving's sub-pixel
    // hairlines dimmed to their coverage plus a tenth of its white as the far average, the bath's blue caustics showing
    // through the black, and the shard rim's white glow, which grew as the camera backed off. Now the black is black at every
    // distance; the engraving is drawn only while its finest motif spans about six pixels or more, in full white lines at
    // least 1.5 px wide, and fades to plain black (never to grey) before it gets too small to be crisp.
#ifdef PHONE
    if(shm<1.){  // opaque paper completely hides the mount
    vec3 mount;
#else
    vec3 mount;
#endif
    {float d=max(dS,0.),pf=max(pxF,1e-5),G=.0325,dm=.0168;
     float swv=.5+.5*cos(eAlong*3.6+dot(p,vec2(.55,-.42))*2.1-uMT*1.35);
     float snSheen=pow(max(swv,0.),3.)*(.18+.72*uHit+.42*uO2.y+.25*uO2.x);
     float fine=smoothstep(.00135,.00085,pf);
     vec3 ink=vec3(.005,.0045,.0065)+vec3(.006,.01,.025)*(uB1.w+.6*uB1.z)*swv*fine;   // the black, with a faint sheen on the mids close up
     vec3 Wt=vec3(.95,.93,.88)*(.62+.22*lv+.3*on+.55*snSheen+.6*wvf+.9*mbHK);                  // the white ink
     float sty=floor(h11(float(ryI)*.731+rx*.377+.113)*4.);
     float al=eAlong,x=d-dm;
     // hairlines: the fillet on the print (it lifts on the kick) and the meeting rule
     float ln=mbLm(d-.0021,.00045,pf)*(1.+.7*uKick),dot2=0.;
     ln=max(ln,.75*mbLm(d-G,.0004,pf));
     float orn=0.;
     if(sty<.5){        // pearl chain: pearls with a seed between each pair
       float a=(fract(al/.0064)-.5)*.0064,a2=(fract(al/.0064+.5)-.5)*.0064;
       dot2=max(mbLm(length(vec2(a,x)),.0017,pf),.8*mbLm(length(vec2(a2,x)),.0006,pf));
     }else if(sty<1.5){ // running scroll: a wave of hairline with a seed curled in every loop
       float ph=TAU*al/.024,w=.0052*sin(ph);
       orn=mbLm(x-w,.00042,pf);
       float a=(fract(al/.012+.25)-.5)*.012,sg=(fract(al/.024+.25)<.5?-1.:1.);
       dot2=mbLm(length(vec2(a,x+sg*.0024)),.0012,pf);
     }else if(sty<2.5){ // lozenge chain: hairline diamonds with a seed in each
       float a=(fract(al/.0105)-.5)*.0105;
       orn=mbLm(abs(a)*.62+abs(x)-.0042,.0004,pf);
       dot2=mbLm(length(vec2(a,x)),.0009,pf);
     }else{             // twisted cord: two hairlines crossing, a seed at every crossing
       float ph=TAU*al/.0155,w=.0036*sin(ph);
       orn=max(mbLm(x-w,.0004,pf),mbLm(x+w,.0004,pf));
       float a=(fract(al/.00775)-.5)*.00775;
       dot2=.8*mbLm(length(vec2(a,x)),.0008,pf)*step(.0001,abs(x)+.0002);
     }
     float hf=1.+2.4*mbHK+.9*(mbOZ+mbOW);                 // the seeds and pearls flash on the hats
     vec3 mf=ink;
     mf=mix(mf,Wt,clamp(ln+.85*orn,0.,1.));
     mf=mix(mf,Wt*hf,clamp(dot2,0.,1.));
     // the corner: a small white rosette (a ring, eight petals, a seed) on black
     vec2 cb=abs(qCell)-SHB;
     if(cb.x>0.&&cb.y>0.){
       vec2 cq=cb-G*.5;float cr=length(cq),ca=atan(cq.y,cq.x);
       float pet=cr-.0075*(.55+.45*abs(cos(ca*4.)));
       float ro=max(mbLm(cr-.0118,.0004,pf),mbLm(pet,.0004,pf));
       mf=mix(ink,Wt,clamp(ro,0.,1.));
       mf=mix(mf,Wt*hf,mbLm(cr,.0016,pf));
     }
     mount=mix(ink,mf,fine);}
#ifdef PHONE
    col=mix(mount,col,shm);
    }
#else
    col=mix(mount,col,shm);
#endif
    // crisp deckled shard rim + hi-hat pinpoint pearl glints along every polygonal/triangular shard edge
    float rim=exp(-abs(dB0)/max(1.5*lE,1e-6))*.35*shm*smoothstep(.88,.48,zm/.86);
    col+=rim*vec3(1.,.97,.92)*(.03+.26*on);
#ifdef PHONE
    if(!orb&&abs(dB0)<2.2*max(lE,1e-6)){
#else
    if(!orb){
#endif
      float eProx=smoothstep(2.2,.2,abs(dB0)/max(lE,1e-6))*(1.-smoothstep(.016,.052,lE));
      float eSpark=pow(max(0.,.5+.5*sin(eAlong*26.+float(sd)*1.7+uTime*2.4)*cos(eAlong*11.-uTime*1.7)),6.);
      float hatGlint=.14*(uB2.z+uB2.w)+.82*mbHK+.5*(mbOZ+mbOW);
      col+=vec3(1.,.95,.84)*eSpark*eProx*min(hatGlint,1.4)*.52*shm;
    }
  }
  if(!gal){                                      // the falling drops and the crown over the bath, ripple crests
    col+=vec3(1.,.97,.9)*crest*.5*(.6+.4*uB1.y);
    for(int k=0;k<2;k++){
      // ink drops falling into the live bath: the bead falls (it shrinks toward its landing point while its shadow
      // closes in), lands and throws a crown of droplets
      float aS=0.,aA=0.,aH=0.;
      int iw=int(k==0?uP2.z:uM2[2].y);
      float ag=float((iw>>11)&255)/48.-.5,sz=float(iw>>22);
      if(iw>0&&ag>=-.3&&ag<.5){
        vec2 c=vec2((float(iw&63)/63.*2.-1.)*1.3,(float((iw>>6)&31)/31.*2.-1.)*.8),v=q0-c;
        float Rl=.022+.009*sz;
        if(ag<0.){
          float h=min(-ag/.25,1.),rb=max(Rl*(1.+1.6*h),1e-5);vec2 bc=c*(1.+.3*h);
          float ds=length(q0-c-vec2(.07,-.09)*h)-Rl*(1.+.4*h);
          aS=.55*(1.-.5*h)*smoothstep(.006+.03*h,-.004,ds);
          float db=length(q0-bc)/rb;
          aA=smoothstep(1.,1.-1.5*px/rb,db);
          aH=sqrt(max(1.-db*db,0.));
        }else{
          // the crown: droplets thrown out of the landing point that fall back within half a beat
          float th=atan(v.y,abs(v.x)<1e-6?1e-6:v.x),ci=floor(th/TAU*11.+.5),hh=h11(ci*7.1+sz+float(iw&2047)*.013),ta=ci*TAU/11.+.25*(hh-.5);
          float rr=Rl*1.2+(.07+.06*hh)*sin(min(ag/.5,1.)*PI*.5)*(1.+sz*.3),rd=max(Rl*.28*(1.-ag/.5)*(.6+.6*hh),1e-5);
          float dc=length(v-rr*vec2(cos(ta),sin(ta)))/rd;
          aA=smoothstep(1.,1.-1.5*px/rd,dc);aH=sqrt(max(1.-dc*dc,0.));
        }
      }
      col*=1.-aS;
      // the drop's ink (live palette; black off the sheet, as before)
#ifdef PHONE
      if(aA<=0.)continue;
      vec3 ik=shm>0.?mbInk((iw>>19)&7,(int(mod(uP2.x,4096.)+.5)&15)%14,0):vec3(0.);
#else
      vec3 ik=shm>0.?mbInk((iw>>19)&7,(int(mod(uP2.x,4096.)+.5)&15)%14,0):vec3(0.);
#endif
      col=mix(col,ik*(.3+.8*aH)+vec3(.9)*pow(max(aH,0.),14.),aA);
    }
  }
  // ---- the hovering globes: studio key light, warm floor bounce, smooth mid-driven nacreous iridescence & hi-hat pearl glints
  if(sA>.001){
    const vec3 L=vec3(-.4417,.5399,.7167);
    const vec3 L2=vec3(.58,.36,.73);
    if(orb){
      vec3 Vd=-normalize(oD),hv=normalize(L+Vd+vec3(0.,0.,1e-5)),hv2=normalize(L2+Vd+vec3(0.,0.,1e-5));
      float lam=max(dot(oN,L),0.),fr=1.-max(dot(oN,Vd),0.);float fr2=fr*fr,fr3=fr2*fr;
      // (Dec 8) where a bulge or a neck meets the print it is lit as the print is, so there is no edge at the waterline
      float w=smoothstep(0.,.25*oK.z,oZ),ig=oTy>.5?0.:smoothstep(.4,.9,oK.y);
      col*=mix(1.,.48+.72*lam,w);
      col+=w*vec3(.13,.095,.07)*max(-oN.z,0.)*(.45+.55*uB1.y);
      w*=oTy>.5?1.:mix(.3,1.,smoothstep(.45,.85,oK.y));   // (Dec 10) a low flat bulge takes the print's light, not a glossy veil
      col+=w*vec3(1.,.95,.86)*pow(max(dot(oN,hv),0.),42.)*(.30+.55*uO2.y+.28*uB2.y+.42*mbHK);
      col+=w*vec3(.96,.98,1.)*pow(max(dot(oN,hv2),0.),72.)*(.12+.75*mbHK+.50*(mbOZ+mbOW));
      float irPh=oN.z*.65+dot(oN.xy,vec2(.35,-.28))+uMT*.085+.24*uMid;
      vec3 irid=.5+.5*cos(TAU*(irPh+vec3(0.,.33,.67)));
      col+=ig*irid*(fr3*(.20+.42*(uB1.w*.5+uB2.x*.5+uMid*.5)+.45*(mbOZ+mbOW)+.25*mbHK)+fr2*.08*(.4+uMid));
      col*=mix(1.,.12+.88*smoothstep(0.,1.2,oE),oTy>.5?w:smoothstep(.55,.95,oK.y));   // (the edge: dark ink, anti-aliased; a bulge has none)
      col*=oAO;
      col=mix(col,vec3(.015,.012,.024),(1.-smoothstep(.6,1.7,dInk))*.85);         // the ink edge of the globe's paint spreading over the print's
    }else{
      col*=1.-osh;
      // (Dec 8) the ring ripple catches the light: a bright crest and a dark trough running out through the marbling
      if(pdB<1.){col*=(1.+.55*(-rBd)*pW1)*dSh;col+=vec3(1.,.97,.92)*.1*pW1*max(-rBd,0.);}
    }
    if(halT<oT)col=mix(col,vec3(.012,.01,.018),hal*.9);
  }
  // ---- the bass lifts the print from underneath: only inks with headroom take the light, so nothing washes out
  {float lum=dot(col,vec3(.299,.587,.114));col*=1.+(.05+.30*(uB1.y*.55+uB1.x*.45))*(1.-smoothstep(.35,1.,lum));}
  vec2 sp=s0;
  col*=1.-.2*smoothstep(.4,1.2,length(sp*vec2(.85,1.15)));
  float ha=.22*sin(TAU*uHue);vec3 kx=vec3(.57735);
  col=col*cos(ha)+cross(kx,col)*sin(ha)+kx*dot(kx,col)*(1.-cos(ha));
  col=max(col,0.);
  // hue-preserving soft highlight roll-off so drops & specular glints stay jewel-rich with < 2% pale washout
  {float mx=max(col.r,max(col.g,col.b));if(mx>1.85)col*=(1.85+.42*(mx-1.85)/(.65+(mx-1.85)))/mx;}
  fragColor=vec4(col,0.);
}
`;
