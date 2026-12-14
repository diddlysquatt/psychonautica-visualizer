const R_SCRIBE = `
/* GL1PH (scribe), v21: an illuminated manuscript in a script nobody can read, written stroke by stroke by the music.
   A wall of leaves of dark vellum (murex, indigo, oxblood, verdigris), each a page of an invented script in gold and pigment: ruled text lines,
   a giant initial on a tooled lapis panel ringed with red dots, a headline in the big hand, interlinear and marginal gloss in the small hand,
   line-fillers where a line ends early, an interlace border with bosses at the corners, a colophon at the foot.
   Nothing is displayed: every stroke is drawn by a broad nib (thick and thin from the stroke's direction against the nib angle, ink pooling
   at the ends) whose bright edge you can see moving. A page is never blank: it is a palimpsest, rewritten pass after pass; just ahead of
   each pen the last pass is scraped away, just behind it the new ink is wet and gleams.
   The hands: the bass writes the headline (one stroke a kick) and the initials, the mids write the text (a burst of letters on every beat,
   more when it is loud, a line ends on the bar line and the rest of it gets a filler), the highs write the gloss. The whole wall writes at once.
   Section changes turn the page (a new script, layout, palette or border spreads from the initial); impacts flood the strokes with gold. */
#define SC0 min(int(uTime),0)
// wave 3: the great book is SC_GS library books across and SC_TH of its scale thick; camera focal length and distance at zoom 1; library rings
#define SC_GS 6.
#define SC_TH .15   // 9 Dec: a thicker page block (was .12)
#define SC_DIP .035
#define SC_F 1.2
#define SC_D0 7.6
#define SC_LB 1.4
#define SC_R1 8.3
#define SC_SL .38
#define SC_RW 2.5
#define SC_BW 3.36
#define SC_R0 8.6
#define SC_LP .076
#define SC_XH .029
#define SC_GB .014
#define SC_CW .034
#define SC_CWG .0085
#define SC_XHG .0068
// v23: the tiers of the library start beyond the first ring of open books; spines round a tier (12 bays of 9)
#define SC_RS 11.1
#define SC_NS 108.
// wave 3 switches (compile budget): the quill of the main hand; the marginal serpents; the turning leaf's shadow ray; the fragments' second plane
// and their shadow ray
// v26: the quill, the drolleries and the flying fragments are the Native tier's (HD 1): the base tier must compile in 8 s on Direct3D
#define SC_QUILL 1   // v28 (5 Dec): the owner asked for the quill back
#if HD>=1
#define SC_RICH 1
#else
#define SC_RICH 0
#endif
#if HD>=5
#define SC_SS 24
#elif HD>=4
#define SC_SS 14
#elif HD>=3
#define SC_SS 9
#elif HD>=2
#define SC_SS 7
#else
#define SC_SS 1
#endif
// Bounded atan2 approximation for engraved arcs and polar repeats.
float scAngle(float y,float x){
  vec2 a=abs(vec2(x,y));
  float t=min(a.x,a.y)/max(max(a.x,a.y),1e-8),z=t*t;
  float first=t*(.995354+z*(-.288679+z*.079331));   // v27: three terms (6e-4 rad), half the compile cost of five
  float angle=mix(first,.5*PI-first,step(a.x,a.y));
  return mix(angle,PI-angle,float(x<0.))*mix(1.,-1.,float(y<0.));
}
// The four corners share one vector hash. This is the same value noise used
// by the common shader, evaluated across four lanes for Direct3D.
float scNoise(vec2 p){
  vec2 cell=floor(p),f=fract(p);
  f=f*f*(3.-2.*f);
  vec4 x=fract((cell.x+vec4(0.,1.,0.,1.))*.1031);
  vec4 y=fract((cell.y+vec4(0.,0.,1.,1.))*.1031);
  vec4 n=x*(y+33.33)+y*(x+33.33)+x*(x+33.33);
  x+=n;y+=n;
  vec4 corners=fract((x+y)*x);
  vec2 side=mix(corners.xz,corners.yw,f.x);
  return mix(side.x,side.y,f.y);
}
uint scH(uint x){x^=x>>15;x*=0x2c1b3c6du;x^=x>>12;return x;}   // v27: a shorter hash (it is inlined some seventy times: D3D11 compile time)
uvec4 scH4(uvec4 x){x^=x>>16;x*=0x7feb352du;x^=x>>15;x*=0x846ca68bu;x^=x>>16;return x;}
uint scHH(uint a,uint b){return scH(a^scH(b+0x9e3779b9u));}
float scU(uint h){return float(h>>8)*5.9604645e-8;}
// palettes, seven colours each (linear): vellum, desk, text ink, rubric, panel, second pigment, gold
// All 10 palettes are deep velvety dark nocturnal illuminated codex palettes harmonized with molten 24k gold (zero light beige or flat yellow).
// RGB channels store palette values in hundredths. Three fixed vectors keep the table out of ANGLE's dynamic arrays.
vec3 scPaletteRgb(int pal,vec4 first,vec4 second,vec2 last){
  float n=float(pal);
  float rgb=dot(first,vec4(equal(vec4(n),vec4(0.,1.,2.,3.))))
           +dot(second,vec4(equal(vec4(n),vec4(4.,5.,6.,7.))))
           +dot(last,vec2(equal(vec2(n),vec2(8.,9.))));
  uint c=uint(rgb);
  return vec3(c>>16,(c>>8)&255u,c&255u)*.01;
}
vec3 scVellum(int pal){return scPaletteRgb(pal,vec4(197386.,198159.,590350.,133127.),vec4(721412.,263183.,655882.,132875.),vec2(525571.,197901.));}
vec3 scDesk(int pal){return scPaletteRgb(pal,vec4(65796.,66054.,196869.,66307.),vec4(262402.,65797.,196868.,66052.),vec2(197121.,66053.));}
vec3 scWritingInk(int pal){return scPaletteRgb(pal,vec4(6445374.,6380358.,6445124.,6511424.),vec4(6510650.,6446148.,6511172.,6511424.),vec2(6511422.,6445640.));}
vec3 scRubric(int pal){return scPaletteRgb(pal,vec4(6163994.,5902388.,6165552.,6297614.),vec4(6432266.,5640768.,6164024.,6296600.),vec2(6165520.,5116490.));}
vec3 scPanel(int pal){return scPaletteRgb(pal,vec4(526108.,330784.,918556.,200210.),vec4(1180682.,656926.,1049622.,265750.),vec2(919558.,526620.));}
vec3 scSecondPigment(int pal){return scPaletteRgb(pal,vec4(541768.,675926.,5780552.,937528.),vec4(5647378.,544334.,4069466.,6176270.),vec2(5650962.,2764382.));}
const vec3 SC_GOLD=vec3(1.,.74,.22);
// the maker's seal: ten marks five by seven (two ints a mark: rows 0 to 3, then 4 to 6)
float scSeal(vec2 p){
  float ok=step(0.,p.x)*step(p.x,59.5)*step(0.,p.y)*step(p.y,6.5);
  p=clamp(p,vec2(0.),vec2(59.,6.));
  int ci=int(p.x/6.),cx=int(p.x)-ci*6,gi=int((0x6f543210u>>(4*min(ci,7)))&15u)+int(ci==8)-2*int(ci==9);
  ok*=float(gi<8)*float(cx<=4);cx=min(cx,4);
  vec4 a=vec4(equal(ivec4(gi),ivec4(0,1,2,3))),b=vec4(equal(ivec4(gi),ivec4(4,5,6,7)));
  int low=int(dot(a,vec4(508430.,1020036.,476721.,583347.))+dot(b,vec4(1032734.,1001009.,476735.,1001022.)));
  int high=int(dot(a,vec4(1086.,4228.,17966.,17969.))+dot(b,vec4(16927.,17982.,17969.,16912.)));
  int r=6-int(p.y),bx=(low>>(max(3-r,0)*5))&31,by=(high>>((6-r)*5))&31;
  return float((int(mix(float(by),float(bx),float(r<4)))>>(4-cx))&1)*ok;
}
// NOTE ON STYLE (p13): the D3D11 compiler's time grows steeply with nested ifs, else-if ladders, early returns and the ?: operator (ANGLE unfolds every ?: into an
// if / else). So: one exit a function, selections by mix() with 0 / 1 masks, flat ifs on region masks, one call site for each heavy function.
// ---------------- the page being drawn (set by scSetup)
int gFam,gLay,gPal,gBor,gSty,gBand,gPlate;bool gIni;vec2 gE0,gE1;uint gAl,gPg,gIs;bool gCen;
float gPitch,gNote,gHats,gLeaves,gBreak,gPlateBar;
float gPx,gPress,gWT,gWH,gSlant,gLt,gMain;vec2 gNib;
// writing state: main hand line / cell / pass / filler (-1 while the line is open); headline strokes / pass; gloss cells / pass; initial progress
float gL,gC,gP,gF,gHd,gHp,gGl,gGp,gIp;
float gGoldK,gInkK,gRk,gSn,gHw,gFp,gTen;int gMode;vec2 gCC,gOrg;bool gBig;
float gBassS,gMidS,gHighS,gKickE,gSnareE,gHatE;
// wave 3: the 3D world (page turn progress, ring rotation in books, leaf scale; the camera)
float gTurn,gTurnR,gRot,gSc;vec3 gCam,gFw,gRt,gUp;
float gLF;   // 8 Dec: how far below the great book the seal lies (the book floats)
float gBr,gStkL,gStkR,gFarK;vec3 gTg;   // 9 Dec: the pages' breath (bass), how far each stack of leaves lies below the block's top (book units), the far view
#define SB(c) float(c)
// v24: an EXACT select for 0 / 1 masks. mix(a,b,c) is a+(b-a)*c on D3D11 (HLSL lerp): with a = 1e9 (a 'no hit' distance) the hit distance
// came out rounded to a multiple of 64, so on every Windows browser the floor ray stopped at the camera and the whole library was one flat colour.
#define SCX(a,b,c) ((a)*(1.-(c))+(b)*(c))
vec3 kV,kD,kI,kR,kP,kS,kG,gD0,gP0,gR0,gS0,gV0;   // gD0..: the great book's own palette, fetched once a pixel   // this page's palette: vellum, desk, text ink, rubric, panel, second pigment, gold
// Four lengths per component, at most 24 lines. The third column is the camera.
float scLengths(int i){
  vec3 a=vec3(equal(ivec3(i),ivec3(0,1,2))),b=vec3(equal(ivec3(i),ivec3(3,4,5)));
  return dot(a,uM1[0])+dot(b,uM1[1]);
}
// script families: 0 cursive, 1 square, 2 wheels, 3 wedges, 4 hanging: nib angle, slant, nib width, hairline
void scFam(int f){
  gFam=f;
  vec4 w=vec4(equal(ivec4(f),ivec4(0,1,2,3)));
  float f4=SB(f==4);
  gNib=vec2(dot(w,vec4(.81387846,.45359612,.58168309,1.))+.70384532*f4,
            dot(w,vec4(.58103516,.89120736,.81341550,0.))+.71035327*f4);
  gSlant=dot(w.xz,vec2(.24,.08));
  gWT=dot(w.yz,vec2(.32,.26))+.30*(w.x+f4);
  gWH=.05+.02*w.y+.15*w.w;
}
// ---------------- the broad nib. One stroke function for every stroke of every script: a straight or bowed pen path from a to e (bow k = sagitta / chord,
// a parabola, no angles), drawn up to s; thick and thin come from the path's direction against the nib; tp > 0: a pressed wedge (a nail: heavy head,
// thin tail). Returns (edge distance, across -1..1, half width); tip = the pen's point. (25 Nov round two: the arc and the two segment models were
// replaced by this one parabola: the D3D compiler paid most of the scene's load time for the old pair inside the glyph loop.)
vec3 scStroke(vec2 p,vec2 a,vec2 e,float k,float s,float tp,float wm,out vec2 tip,out float facing){
  vec2 c=e-a;float L=max(length(c),1e-4);vec2 dir=c/L,nn=vec2(-dir.y,dir.x),w=p-a;
  facing=dot(dir,vec2(.68,.73));
  float t0=dot(w,dir)/L,t=clamp(t0,0.,s),B=4.*k*L,bt=B*t*(1.-t);
  float pe=dot(w,nn)-bt;
  vec2 tg=dir+nn*(4.*k)*(1.-2.*t);float tl=max(length(tg),1e-4);tg/=tl;
  float n=.5*gWT*wm*gPress,hr=.5*gWH*gPress;
  float hw=mix(n*abs(tg.x*gNib.y-tg.y*gNib.x)+hr,(hr+.35*n)*mix(1.9,.32,smoothstep(0.,.5,t)),step(1e-6,tp));
  float d=mix(length(w-c*t-nn*bt),abs(pe)/tl,SB(t0>=0.)*SB(t0<=s))-hw;
  tip=a+c*s+nn*(B*s*(1.-s));
  return vec3(d,clamp(pe/max(hw,1e-4),-1.,1.),hw);
}
// ---------------- the script. Every glyph is drawn stroke by stroke in one loop (one copy of the stroke code for every family).
// stems (cursive 0, hanging 4): one to three heavy stems joined at head, waist or foot, then a bowl, a flag or a foot; square (1): the same grammar turned on
// its side, so a stack of two or three heavy bars joined by thin uprights and diagonals; wheels (2): a ring and radial ticks; wedges (3): the same grammar pressed as nails. The alphabet (gAl) fixes what each of 16 glyphs is.
// which of twenty: how many stems a glyph of this alphabet has (one hash, shared by the glyph and the cell widths)
uint scR20(uint id){return scH(gAl+id*0x9e3779b9u)%20u;}
void scU4(inout vec4 b,vec3 r,float k,float m){b=mix(b,vec4(r,k),SB(r.x<b.x)*m);}
// joins between stems by kind: start height, end height, bow
// jn: bit 1 joined on the left, bit 2 on the right (words). Returns (edge distance, across, half width, light direction); tip = (pen, active)
vec4 scGlyph(vec2 p,uint id,float gw,float prog,int jn,out vec3 tip){
  uint h=scHH(gAl,id),hd=scH(h+101u),r20=scR20(id),ex=(h>>12)&7u;
  vec4 b=vec4(1e3,0.,.1,0.);tip=vec3(0.);
  p.x-=gSlant*(p.y-.5);
  vec2 tp=vec2(0.),o=vec2(gw*.5,.5);
  float f0=SB(gFam==0),f1=SB(gFam==1),f2=SB(gFam==2),f3=SB(gFam==3),f4=SB(gFam==4),fS=max(f0,f4),ini=SB(gIni);
  // strokes a glyph
  int nt=1+int((h>>5)%3u);
  float fT=fS+f1+f3;                            // the stem grammar. The square script is the same turned on its side (bars for stems, uprights for joins);
                                                // the wedge script is the same pressed as nails (heavy flat head, thin tail)
  int ns=int(mix(float(max(1+int(r20>6u)+int(r20>15u),int(f1)+1)),float(2+int((h>>3)&1u)),ini));
  ex=uint(mix(float(ex),float(ex&3u),ini*fT));
  int n=int(f2*float(nt+2)+fT*float(2*ns-1+int(ex<5u)));
  float rr=.34+.06*scU(h^7u);
#ifndef PHONE
  // Leave light between piled square strokes and the heads of pressed wedges.
  gWT*=1.-.27*f1-.12*f3;
#endif
  float fn=float(n),sp=gw/float(ns);
  float xl=sp*(float(ns)-.5),x0=sp*.5,kq=min(.5,(sp*.5-.03)/.55);
  float x0e=SB(ex==0u),x1e=SB(ex==1u),x2e=SB(ex==2u),x3e=SB(ex==3u),x4e=SB(ex>=4u);
  vec2 aX=vec2(xl,.56)*x0e+vec2(xl,1.)*(x1e+x2e)+vec2(x0,.56)*x3e+vec2(x0,0.)*x4e;
  vec2 eX=vec2(xl,0.)*x0e+vec2(xl,.44)*x1e+vec2(xl+sp*.42,.9)*x2e+vec2(x0,0.)*x3e+vec2(x0-sp*.42,.1)*x4e;
  float jl=float(jn&1),jr=float((jn>>1)&1);
  vec2 aJ=vec2(mix(gw*mix(.1,.16,f0),0.,jl),mix(1.08,0.,f0)),eJ=vec2(mix(gw*mix(.9,.84,f0),gw,jr),aJ.y);
  // Only the two joined hands have a final baseline. Skip empty stroke slots.
  for(int slot=SC0;slot<7;slot++){
    if(slot>=n+int(fS))break;
    int i=max(slot,6*int(slot==n));
    float fi=float(i),s=clamp(prog*fn-fi,0.,1.),on=SB(i<n),isJ=SB(i==6),even=SB((i&1)==0);
    int kk=i/2;uint hk=(hd>>(4*kk))&15u;float fk=float(kk);
    // wheels: the ring as two bowed halves, then radial ticks
    int t=max(i-2,0);float an=floor(scU(scH(h+uint(t)*31u))*8.)*.7854+.3927;vec2 dv2=vec2(cos(an),sin(an));float ow=float((hd>>t)&1u),rg=SB(i<2);
    vec2 a2=mix(o+dv2*rr*mix(.2,1.,ow),o-vec2(rr,0.)*mix(1.,-1.,fi),rg),e2=mix(o+dv2*mix(rr*.8,rr+.4,ow),o+vec2(rr,0.)*mix(1.,-1.,fi),rg);
    // stems: a stem, a join to the next, then the bowl / flag / foot
    float x=sp*(fk+.5),isX=SB(i==2*ns-1),ev0=even*(1.-isX);
    float yt=mix(mix(mix(1.,.55,SB(hk==3u)*SB(ns>1)),1.62,SB(hk==0u)),1.,max(f4,ini));
    float yb=mix(mix(mix(0.,-.62,SB(hk>=1u)*SB(hk<3u)),0.,ini),mix(mix(0.,.38,SB(hk<8u)),-.55,SB(hk<4u)),f4);
    float kS=mix(-.12,.12,float((hk>>3)&1u))*mix(.6,1.,f0);
    uint jk=(hd>>(12+3*kk))&7u;int ji=int(jk)+2*int(f4)*int(jk<2u);
    float jt=SB(ji<2),jb=SB(ji>=2)*SB(ji<4),j4=SB(ji==4),j6=SB(ji==6),jm=1.-jt-jb-j4-j6;
    float level=.76*jt+.24*jb+.5*jm;
    vec2 a0=mix(mix(vec2(x,level+j6),vec2(x,yt),ev0),aX,isX);
    vec2 e0=mix(mix(vec2(x+sp,level+j4),vec2(x,yb),ev0),eX,isX);
    float k0=mix(mix(.42*(jt-jb)+.3*SB(ji==7),kS,ev0),kq*(x0e+x1e-x3e)-.2*(x2e+x4e),isX);
    // the square script is the stem grammar turned on its side; the joins (stroke 6) run on a baseline hairline or hang from a bar
    vec2 a1=vec2((clamp(a0.y,-.1,1.1)*.8+.1)*gw,1.-a0.x/gw),e1=vec2((clamp(e0.y,-.1,1.1)*.8+.1)*gw,1.-e0.x/gw);
    vec2 a=mix(a0*(fS+f3)+a1*f1+a2*f2,aJ,isJ),e=mix(e0*(fS+f3)+e1*f1+e2*f2,eJ,isJ);
    float k=(k0*fS+.5*rg*f2)*(1.-isJ),tpr=(.5*f2*(1.-rg)+f3)*(1.-isJ),wm=mix(mix(1.,mix(1.6,1.,ev0),f1),0.,isJ),dx=.035*f4*isJ;
    on=mix(on,fS,isJ);s=mix(s,clamp(prog*mix(2.,1.5,f0),0.,1.),isJ);
    float live=on*step(1e-6,s);
    float facing;
    vec3 r=scStroke(p,a,e,k,s,tpr,wm,tp,facing);
    r.x-=dx;
#ifndef PHONE
    // Keep the light-facing direction of the winning stroke in the spare channel.
    fi=facing;
#endif
    scU4(b,r,fi,live);
    tip=mix(tip,vec3(tp,1.),live*SB(s<1.)*(1.-isJ));
  }
  // points: inside a wheel, in a square glyph, a diacritic once the glyph is done
  float rd=.1*gPress;scU4(b,vec3(length(p-o)-rd,0.,rd),6.,f2*SB((h&0x400u)!=0u)*SB(prog*fn>=1.));
  rd=.11*gPress;scU4(b,vec3(length(p-vec2(gw*.5,mix(.34,.5,SB(ns==2))))-rd,0.,rd),6.,f1*SB((h&0x300u)==0u)*SB(prog>.5));
  uint dk=(h>>27)&3u;
  rd=.095*gPress;scU4(b,vec3(length(p-vec2(gw*.5,mix(-.42,1.5,SB(dk==0u))))-rd,0.,rd),5.,SB(dk<2u)*SB(prog>=1.));
  return b;
}
// ---------------- inks: relief and gloss. Gold is raised and burnished (a crisp line of light that moves with the light), wet ink gleams; all by scaling, never adding white
vec2 gW;float gWaveDist;
vec3 scShade(vec3 ink,float ac,float gold,float wet){
  float sp=exp(-(ac-gLt)*(ac-gLt)*20.);
  vec3 c=ink*(.58+.46*sqrt(max(1.-ac*ac,0.)))*(1.+(.12+.3*gHighS)*gold*exp(-(ac-gLt-.16)*(ac-gLt-.16)*36.));
  c*=1.+wet*(.08+.26*gNote)*(1.-sp);
  return c*(1.+(.85*gold+.65*wet)*sp)+vec3(.3,.21,.05)*sp*sp*gold;
}
float scAA(float d,float hw,float pu){float h2=max(hw,.5*pu);return clamp((h2-d-hw)/pu+.5,0.,1.)*(hw/h2);}
float scAC(float d,float hw,float pu){return clamp((hw-d)/pu+.5,0.,1.);}
float scSq(float x){return x*x;}
#ifndef PHONE
// Cross-section of burnished wire. One steep dark flank and a narrow window
// reflection, with a return of light from the opposite side of the channel.
float scWire(float x){
  x=clamp(x,-1.,1.);
  return max(.71-x*(.44+.36*x),.14)+max(0.,.78-abs(x+.32)*3.432);
}
#endif
float scBox(float x,float a,float b,float pu){return clamp((min(x+.5*pu,b)-max(x-.5*pu,a))/pu,0.,1.);}
// ---------------- text lines
uint scCode(uint ps,int l,int j){return scH(ps+uint(l*97+j+11)*0x9e3779b9u);}
uint scId(uint c){return uint(floor(pow(max(scU(c),0.),1.75)*16.));}
float scWd(uint c){uint r20=scR20(scId(c));return mix(.62+.38*SB(r20>6u)+.4*SB(r20>15u),.7+.6*scU(c*0x2545f491u),SB(gFam>=1)*SB(gFam<=2));}
float scCand(uint ps,int l,int j,float pr){return SB(scU(scH((ps^0x5bd1e995u)+uint(l*97+j)*0x85ebca6bu))<pr);}
// a space: an odd cell inside the line, by its hash (so two never touch)
float scSp(uint ps,int l,int j,int len){return SB(j>0)*SB(j<len-1)*float(j&1)*scCand(ps,l,j,.36);}
int scCell(float xr,uint ps,int l,int C,out float f,out float wc){
  int pr=int(floor(xr*.5));float g=xr-2.*float(pr),lone=SB(2*pr+1>=C);
  float w0=scWd(scCode(ps,l,2*pr)),w1=scWd(scCode(ps,l,2*pr+1)),s=2.*w0/(w0+w1),sec=(1.-lone)*SB(g>=s);
  wc=mix(mix(s,2.-s,sec),1.,lone);f=mix(mix(g/s,(g-s)/(2.-s),sec),g,lone);
  return 2*pr+int(sec);
}
uint scPs(float pass){return scHH(gPg,uint(pass+4096.));}
int scLen(int l,int C,float pass){
  int a=min(C,(int(scLengths(l/4))>>(5*(l-4*(l/4))))&31),b=C-int(scU(scHH(scPs(pass),uint(l)+77u))*float(C)*.45);
  return int(mix(float(b),float(a),SB(gCen)));
}
// a line-filler from cell x0 of the line (xr in cells), drawn up to fp: a wave, a lozenge chain, dots or a zigzag. Glyph units.
vec3 scFill(vec2 g,float xr,float x0,float fp,float cwu,uint fh){
  float xf=xr-x0,in1=step(0.,xf)*step(xf,fp),u=xf*cwu,xs=xf-gFp*2.,k=PI/cwu,ph=u*k*1.3-gFp*TAU*2.;
  float d0=abs(g.y-(.48+.3*sin(ph)))/sqrt(max(1.+scSq(.39*k*cos(ph)),1e-4))-.055;
  float lx=(fract(xs)-.5)*cwu,d1=abs(abs(lx)*.75+abs(g.y-.5)-.3)-.05;
#if HD>=2
  float t=float(fh&3u);
  float d2=length(vec2(lx,g.y-.5+.18*sign(fract(xs*.5)-.5)))-.12;
  float d3=abs(g.y-(.15+.7*abs(fract(u*.9-gFp*2.)-.5)*2.))*.7-.05;
  float d=mix(mix(mix(d3,d2,step(t,2.5)),d1,step(t,1.5)),d0,step(t,.5));
  return vec3(mix(1e3,d,in1),0.,mix(mix(.05,.12,step(1.5,t)*step(t,2.5)),.055,step(t,.5)));
#else
  float t=float(fh&1u);
  return vec3(mix(1e3,mix(d0,d1,t),in1),0.,mix(.055,.05,t));
#endif
}
// pen at the tip: the nib's own bright edge at the nib angle, and a wet point
vec4 scPen(vec2 g,vec3 tip,vec3 ink,float pu){
  vec2 d=g-tip.xy;float al=dot(d,gNib),ac=dot(d,vec2(-gNib.y,gNib.x));
  float nib=length(vec2(max(abs(al)-gWT*.5-.04,0.),ac))-.035;
  float c=scAC(nib+.035,.035,pu),dot1=scAC(length(d),.08,pu);
  float a=max(c,dot1);float halo=exp(-dot(d,d)*6.)*.35;
  return vec4(min(ink*1.9,vec3(1.6))*a+ink*halo*(1.-a),max(a,halo*.6))*step(.5,tip.z);
}
vec4 scOver(vec4 under,vec4 top){return vec4(top.rgb+under.rgb*(1.-top.a),top.a+under.a*(1.-top.a));}
// ---------------- the one glyph of this pixel. A page region (text line, gloss, headline, initial) only sets the job up; scPage draws the glyph once and finishes it.
int jK,jJn,jL;vec2 jG,jLq;uint jId;float jGw,jProg,jPu,jLt,jOldA,jWet,jGold,jBar,jDim,jCw,jPen,jLine;vec3 jInk,jInk0;vec4 jFx;
// one line of main text at lq (l: slot, W wide, C cells): sets the glyph job (jK = 1), or returns what there is without one (the filler, the flourishes)
vec4 scLine(vec2 lq,int l,float W,int C,vec3 ink0,vec3 rub){
  rub*=1.+.9*exp(-uP4.w*5.)*SB(uP4.w<1.)+.2*gMidS;   // the snare lights every rubric (red words, versals, line-fillers)
  float cw=W/float(C),xr=lq.x/cw,cwu=cw/SC_XH,pu=gPx/SC_XH,gy=lq.y/SC_XH;
  int iL=int(gL);float fl=float(l),cur=SB(l==iL);
  // a snare whips a hairline across the line being written
#if SC_RICH
  float sa=uP4.w,yv=1.42+.16*sin(lq.x*60.+fl*1.7),m1=step(lq.x,W*min(sa/.16,1.))*(1.-smoothstep(.3,1.3,sa))*cur;
  float cv1=scAC(abs(gy-yv)*SC_XH,.0011+.0016*m1,gPx)*m1;vec4 fx=vec4(rub*1.15*cv1,cv1);
#else
  vec4 fx=vec4(0.);
#endif
  float inB=step(-.9,gy)*step(gy,1.9);
  jLine=1.;jLq=lq;jL=l;jCw=cw;jInk0=ink0;
  // this line: written (earlier lines, or the current one once it is closed and its filler runs), being written, or still the last pass
  float fill=cur*step(0.,gF),wr=max(SB(l<iL),fill),op=cur*(1.-fill),later=SB(l>iL),fp=mix(1.,gF,fill);
  int pr=int(floor(xr*.5));
  float nw=max(wr,op*SB(float(2*pr)<gC)),pass=gP-1.+nw;uint ps=scPs(pass);
  int len=int(mix(float(scLen(l,C,pass)),ceil(gC),op*nw));
#if SC_RICH
  float f,wc;int j=scCell(xr,ps,l,C,f,wc);
#else
  float f=fract(xr),wc=1.;int j=int(floor(xr));   // the base tier: cells of one width
#endif
  float fj=float(j);
  float ahead=mix(mix(fj-gC,-1.,nw),(fl-float(iL))*20.+fj-gC,later);
  float age=mix(99.,mix((gL-fl)*20.+gC-fj,gC-fj,op),nw);
  float oldA=max(nw,smoothstep(.7,4.5,ahead)),wet=exp(-max(age,0.)/9.),prog=mix(1.,clamp(gC-fj,0.,1.),op*nw),lt=smoothstep(1.4,3.,SC_XH/gPx);
  // the line-filler after the last glyph
  float isF=SB(j>=len),fpF=mix(fp,1.,op*(1.-nw))*float(C-len),fok=isF*(1.-op*nw);
  vec3 r=scFill(vec2(0.,gy),xr,float(len),fpF,cwu,scHH(ps,uint(l)+5u));
  float cvF=(scAA(r.x,r.z,pu)*lt+(1.-lt)*.3*scBox(gy,.2,.8,pu)*step(float(len),xr)*step(xr,float(len)+fpF))*fok*oldA;
  vec4 res=scOver(vec4(rub*.9*cvF,cvF),fx);
  // the glyph: its word (back to the word's first cell: rubric words, joins)
  float gok=inB*step(1e-5,oldA)*(1.-isF)*(1.-scSp(ps,l,j,len));
#if SC_RICH
  int o1=j-1-(j&1);
  ivec4 ends=ivec4(o1,o1-2,o1-4,j-1);
  uvec4 hash=scH4((ps^0x5bd1e995u)+uvec4(l*97+ends)*0x85ebca6bu);
  vec4 spaces=vec4(lessThan(vec4(hash>>8)*5.9604645e-8,vec4(.36)))
    *vec4(greaterThan(ends,ivec4(0)))*vec4(lessThan(ends,ivec4(len-1)))*vec4(ends&1);
  float n1=1.-spaces.x,n2=n1*(1.-spaces.y),n3=n2*(1.-spaces.z);
  int ws=max(o1+1-2*int(n1+n2+n3),0);
#else
  vec4 spaces=vec4(0.,0.,0.,scSp(ps,l,j-1,len));int ws=j/4;   // the base tier: words of a colour by fours
#endif
  float wu=scU(scHH(ps,uint(l*131+ws))),rubw=SB(wu<.13),bluw=SB(wu>.93),vers=SB(j==0)*SB(scU(scHH(ps,uint(l)+919u))<.42);
  vec3 blu=mix(mix(kS,kS*.6,SB(gBand==3)),kR,SB(gBand==2));
  vec3 ink=mix(mix(mix(ink0,blu,bluw),rub,rubw),mix(kP*1.25,rub,SB((l&1)==0)),vers);
  float gold=(1.-max(rubw,bluw))*(1.-SB(gBand==3))*(1.-vers)*gMain;
  float jl=SB(j>0)*(1.-spaces.w),jr=SB(j<len-1)*(1.-scSp(ps,l,j+1,len)),gw=wc*cwu;
  if(gok>.5){
    jK=1;jG=vec2(f*gw,gy);jId=scId(scCode(ps,l,j));jGw=gw;jProg=prog;jJn=int(jl)+2*int(jr);jPu=pu;jLt=lt;jOldA=oldA;jWet=wet*nw;jGold=gold;jInk=ink;
    jBar=.72*scBox(gy,0.,1.,pu)*scBox(f*gw,.12*gw,.88*gw+jr*.12*gw,pu)*prog;jDim=mix(.82,1.,nw);jPen=op*nw;jFx=fx;
    float prB=.90+.34*gMidS+.18*gTen;
    gPress=mix(1.+.3*(prB-1.),prB,wet)*(1.+.45*vers);
  }
  return res*inB*(1.-gok);
}
// a vine for the margins: gilded stem, molten-gold curls, jewel leaves, radiant pearl berries; transparent elsewhere. u along, v across, bw half width
vec4 scVine(float u,float v,float bw,float grow){
  vec3 Gd=kG,Ru=kR,S2=kS;
  float k=PI/(bw*2.4),A=bw*.4,th=u*k,s1=A*sin(th),sl=sqrt(max(1.+scSq(A*k*cos(th)),1e-4));
  float n=floor(th/PI),uc=(n+.5)*PI/k,sg=mix(-1.,1.,SB(mod(n,2.)<.5));
  vec2 pp=vec2(u,v),cc=vec2(uc+bw*.12,-sg*A*.55);
  float an=mod(scAngle(pp.y-cc.y,pp.x-cc.x)*sg,TAU);
  float curl=abs(length(pp-cc)-bw*.3*(.55+.45*an/TAU))+SB(an<.6);
#if SC_RICH
  vec2 lc=vec2(n*PI/k+bw*.05,sg*A*.95),lq=pp-lc;lq=vec2(lq.x*.8+lq.y*.6*sg,-lq.x*.6*sg+lq.y*.8);
  float leaf=length(lq/vec2(1.,.42))-bw*.26,ber=length(pp-vec2(uc-bw*.35,sg*A*.2))-bw*.078;
#endif
  vec4 o=vec4(0.);
  float a1=scAC(abs(v-s1)/sl,bw*.105,gPx);o=scOver(o,vec4(kD*.20*a1,a1));
  float a2=scAC(abs(v-s1)/sl,bw*.065,gPx);o=scOver(o,vec4(mix(S2*.75,Gd,.45)*a2,a2));
  float a3=scAC(curl,bw*.052,gPx);o=scOver(o,vec4(Gd*1.18*a3,a3));
#if SC_RICH
  float a4=scAA(leaf,bw*.032,gPx);
  vec3 lfCol=mix(kD*.22,mix(Ru*.88,Gd,.32*smoothstep(-bw*.02,-bw*.14,leaf)),smoothstep(0.,-bw*.045,leaf));
  o=scOver(o,vec4(lfCol*a4,a4));
  float a5=scAA(ber,bw*.024,gPx);
  vec3 brCol=mix(Gd*1.2,vec3(1.,.96,.82),smoothstep(bw*.04,-bw*.03,ber));
  o=scOver(o,vec4(brCol*a5,a5));
#endif
  o.rgb*=.86+.44*gHighS+.22*gHatE+.36*gSnareE+.18*gBassS;   // smooth starlight & snare sheen on gilded vines
#ifndef PHONE
  o.rgb*=.54+.49*scWire(v/bw);
#endif
  return o*step(u,grow);
}
// the border: 3D embossed Celtic jewel interlace with raised 24k-gold edge trim, crisp underpass AO shadows, and faceted gemstone corner bosses
vec4 scBorder(vec2 q,vec2 B,float bw){
  float dx=abs(q.x)-B.x,dy=abs(q.y)-B.y;
  float side=SB(abs(dx)<bw)*SB(abs(q.y)<B.y+bw),top=SB(abs(dy)<bw)*SB(abs(q.x)<B.x+bw);
  float hi=gHighS,mid=gMidS,snF=gSnareE,kkF=gKickE,hatF=gHatE;
  vec3 P=kP,Gd=kG,Ru=kR,S2=kS,K=vec3(.012,.010,.022),base=P*.38+kD*.18,gl=scShade(Gd,0.,1.,0.);
  // faceted beveled corner gemstone set in an embossed 24k-gold bezel
  vec2 cq=vec2(dx,dy);float r=length(cq),ring=scAC(abs(r-bw*.64),bw*.11,gPx),lob=abs(length(abs(cq)-bw*.3182)-bw*.29);
  vec3 cb=mix(base*.65,mix(P*1.45,Ru*.92,.55),smoothstep(bw*.54,bw*.44,r));
  cb=mix(cb,gl*(1.05+.4*hi+.5*snF),max(ring,scAC(lob,bw*.075,gPx)));
  cb=mix(cb,mix(S2*.82,Ru*.95,.45),scAC(r,bw*.22,gPx));
  float u=mix(q.x,q.y,side),v=mix(dy,dx,side);
  // 3D embossed two-strand Celtic cable: rock-steady sculpted metalwork with flowing iridescent liquid-enamel light currents (zero snare snap!)
  float k=PI/(bw*1.6),A=bw*.48,rw=bw*(.22+.035*gBassS),gB=SB(gBor==1);
  float flowW=.5+.5*sin(u*11.-uP3.z*1.65);
  vec3 jewel1=mix(mix(P*1.55,S2*.76,.52+.18*mid*flowW),Gd*1.08,gB);
  vec3 jewel2=mix(mix(P*1.35,Ru*.78,.74-.18*mid*flowW),Gd*.96,gB*.35);
  vec3 c1=jewel1*(.84+.38*mid*flowW+.22*gBassS);
  vec3 c2=jewel2*(.84+.38*mid*(1.-flowW)+.22*gBassS);
  float th=u*k+PI*gSn,s1=A*sin(th),z1=cos(th),sl=sqrt(max(1.+scSq(A*k*cos(th)),1e-4));   // the cable steps half a twist on every snare
  float d1=abs(v-s1)/sl,d2=abs(v+s1)/sl,one=SB(z1>0.);
  float dt=mix(d2,d1,one),db=mix(d1,d2,one),gb=mix(.55,1.,gB),zt=abs(z1);
  float acT=clamp(mix(v+s1,v-s1,one)/max(rw,1e-4),-1.,1.);
  vec3 ct=mix(c2,c1,one),cu=mix(c1,c2,one),sc=base;
  sc=mix(sc,K,scAC(db,rw*1.42,gPx));
  sc=mix(sc,cu*(.62-.2*zt),scAC(db,rw,gPx));
  sc=mix(sc,K,scAC(dt,rw*1.45,gPx));
#ifndef PHONE
  ct*=scWire(acT*mix(-1.,1.,side));
  cb*=.38+.83*clamp(1.-r/bw+.27*(dy-dx)/bw,0.,1.);
#endif
  sc=mix(sc,mix(ct,Gd*1.08,smoothstep(.6,.86,abs(acT))*.7)*(.8+.26*zt),scAC(dt,rw,gPx));
  sc=mix(mix(base,mix(c1,c2,.5)*.78,.68),sc,smoothstep(1.2,3.5,rw/max(gPx,1e-5)));
  vec3 col=mix(sc,base,SB(gBor==2));   // the vine border: its vine is drawn by the page's one vine call
  // burnished double 24k-gold rules carrying a graceful rising illumination wave on kicks + prism sheen on snare & highs
  float ka=uP3.w,kPulse=smoothstep(0.,.03,ka)*exp(-ka*2.2)*exp(-scSq((q.y+.65-ka*1.25)/.12))*SB(ka<1.6);   // the kick runs light up the gold rules
  col=mix(col,gl*(.95+1.1*kPulse+.4*snF+.3*hi),max(scBox(abs(v),bw*.86,bw,gPx),scBox(abs(v),bw*.77,bw*.82,gPx)*.74));
  return vec4(mix(col,cb,side*top),max(side,top));
}
// the carpet page: 3D embossed jeweled Celtic interlace weave with gold edge trim, crisp underpass AO shadows & flowing luminous currents
vec4 scCarpet(vec2 q,vec4 R){
  vec2 c=(R.xy+R.zw)*.5,hs=(R.zw-R.xy)*.5,d=abs(q-c)-hs;float sd=max(d.x,d.y);
  float hi=gHighS,mid=gMidS,snF=gSnareE;
  vec3 P=kP,Gd=kG,Ru=kR,S2=kS,K=vec3(.012,.010,.022);
  vec2 p=q-c;float S=.042,rw=S*.29;
  vec2 uv=vec2(p.x+p.y,p.x-p.y)*.7071/S;
  float na=floor(uv.y),nb=floor(uv.x),da=abs(fract(uv.y)-.5)*S,db=abs(fract(uv.x)-.5)*S,aT=SB(mod(na+nb,2.)<.5);
  float ia=mod(na,3.),ib=mod(nb+1.,3.);
  // harmonized jewel-enamel ribbons (zero flat garish primary stripes)
  vec3 jG=Gd*1.04,jS=mix(P*1.45,S2*.74,.56),jR=mix(P*1.30,Ru*.78,.58);
  vec3 ca=mix(mix(jG,jS,SB(ia>.5)*SB(ia<1.5)),jR,SB(ia<.5)),cb=mix(mix(jG,jS,SB(ib>.5)*SB(ib<1.5)),jR,SB(ib<.5));
  float pa=.8+.6*exp(-scSq(fract(uv.x*.0625-uP4.z)-.5)*40.)+.16*gBassS;   // the kicks run light along the ribbons (a step a kick)
  float pb=.8+.6*exp(-scSq(fract(uv.y*.0625-uP4.z*.7)-.5)*40.)+.16*gBassS;
  vec3 col=P*.26+K*.7;
  float dt=mix(db,da,aT),dbb=mix(da,db,aT);vec3 ct=mix(cb*pb,ca*pa,aT),cbt=mix(ca*pa,cb*pb,aT);
  float acT=clamp((mix(fract(uv.x),fract(uv.y),aT)-.5)*S/max(rw,1e-4),-1.,1.);
#if HD>=1 && !defined(PHONE)
  ct*=mix(1.,scWire(acT),smoothstep(.6,1.65,uDetail));
  cbt*=.52+.53*smoothstep(rw,1.64*rw,dt);
#endif
  vec3 w=col;
  w=mix(w,K,scAC(dbb,rw*1.42,gPx));
  w=mix(w,cbt*.62,scAC(dbb,rw,gPx));
  w=mix(w,K,scAC(dt,rw*1.48,gPx));
  w=mix(w,mix(ct*(.6+.5*sqrt(max(1.-acT*acT,0.))),Gd*(1.1+.45*hi+.5*snF),smoothstep(.6,.86,abs(acT))*.86),scAC(dt,rw,gPx));
  col=mix(mix(col,(jR+jS+jG)*.28,.65),w,smoothstep(1.,3.,rw/max(gPx,1e-5)));
  // the jeweled alchemical cross and its burnished 24k-gold rules
  float arm=min(min(abs(p.x),abs(p.y))-.028,length(p)-.15);
  col=mix(col,K,scAA(arm-.005,.005,gPx));
  col=mix(col,P*.58+kS*.12*smoothstep(.15,0.,length(p)),step(arm,0.));
  col=mix(col,Gd*(1.06+.40*hi+.45*snF),scBox(arm,-.0065,-.0015,gPx));
  col=mix(col,Gd*(1.04+.34*hi+.26*gBassS),max(scBox(sd,-.0065,0.,gPx),scBox(sd,-.0135,-.0095,gPx)));
  return vec4(col,1.);
}
const vec3 E_LAP=vec3(.05,.16,.56),E_VER=vec3(.92,.13,.16),E_MAL=vec3(.04,.50,.34),E_ORP=vec3(1.,.68,.12),E_ROS=vec3(.58,.07,.38),E_INK=vec3(.018,.014,.032),E_IVO=vec3(.94,.86,.66),E_GLD=vec3(1.,.76,.24);
float gGrow,gFrH,gFrS,gFrA,gFrZ,gFrX,gFlight;
// ---------------- marginal beasts: two sculpted 3D jeweled knotwork serpents gliding in a hypnotic, liquid-gold sinusoidal slither along the gilded border track;
// warm iridescent light breathes head-to-tail across their diamond scales on bass/mids, while snares & highs kindle a refined ruby/gold eye-gleam & scale-crest shimmer.
vec4 scSerp(float u,float v,float P,float uh,float bw,vec3 c1,vec3 c2,float sid){
  float s=mod(uh-u,P),sh=s-P*SB(s>P-.16),Lb=.92;
  // v28: the serpents glide; the music only breathes through them (slow envelopes, never a hit): the owner found them jerky and twitchy
  float sw=clamp(uSwell,0.,1.),snF=0.,hiS=.45*gHighS,bsS=.5*sw+.25*gBassS,mdS=.35*gMidS+.3*sw;
  // the body slithers along the border track in long travelling waves (the swell of the music coils it a little wider)
  float undAmp=bw*(.26+.10*sw);
  float wavePh=sh*13.-uTime*1.05-.35*uMT+sid*2.1;
  float envUnd=smoothstep(-.03,.14,sh)*(1.-.35*smoothstep(.65,Lb,sh));
  float hw=bw*.44*mix(1.,.1,smoothstep(.12,Lb,sh));
  // now and then each serpent slowly rears its head off the border and lays it down again (its own slow clock, no beat)
  float rear=pow(max(sin(.23*uTime+sid*2.4+.13*uMT),0.),3.);
  float lp=bw*(1.2+.8*sw)*rear*exp(-sh*sh*9.);
  float und=undAmp*sin(wavePh)*envUnd+lp,dv=v-und;
  // its shadow on the vellum (the light falls from the head of the page): the body's own band, set in and down, nearer when it lies flat
  float dSh=abs(v-und+lp*.7+bw*.32)-hw*.9,shA=.55*(1.-smoothstep(-bw*.08,bw*.3,dSh))*SB(sh>-.08)*SB(sh<Lb);
  // body: sculpted 3D two-strand jewel plait with flowing head-to-tail iridescence & metallic diamond scale-crest shimmer
  float th=sh*68.,s1=hw*.5*sin(th),one=SB(cos(th)>0.),zt=abs(cos(th));
  float d1=abs(dv-s1),d2=abs(dv+s1),dt=mix(d2,d1,one),db=mix(d1,d2,one),rw=max(hw*.35,1e-4);
  float acB=clamp(mix(dv-s1,dv+s1,one)/rw,-1.,1.),acT=clamp(mix(dv+s1,dv-s1,one)/rw,-1.,1.);
  vec3 K=E_INK,col=K;
  vec3 c1L=c1*(1.+.3*mdS),c2L=c2*(1.+.3*bsS);
  vec3 uCol=mix(c2L,c1L,one)*(.5+.4*sqrt(max(1.-acB*acB,0.)))*(.68-.18*zt);
  vec3 tCol=mix(c1L,c2L,one)*(.6+.55*sqrt(max(1.-acT*acT,0.)))*(.86+.28*zt);
#ifndef PHONE
  // One uninterrupted highlight along the plait. Keep the red enamel clean.
  tCol*=.97+.18*acT;
  uCol*=.84;
#endif
  col=mix(col,uCol,scAC(db,rw,gPx));col=mix(col,K,scAC(dt,rw*1.5,gPx));col=mix(col,tCol,scAC(dt,rw,gPx));
  col=mix(mix(c1L,c2L,.5)*.92,col,smoothstep(.8,2.5,rw/max(gPx,1e-5)));
  float dB=mix(1e3,abs(dv)-hw,SB(sh>=0.)*SB(sh<=Lb)),hy=dv;
  float dH=(length(vec2((sh+.055)/.074,hy/(bw*.52)))-1.)*bw*.52;
  // gilded three-point crown crest atop the serpent head
  float dCr=9.;
  float eyeD=length(vec2(sh+.076,hy-bw*.16)),eye=scAC(eyeD,bw*.118,gPx);
  float curl=scAC(abs(length(vec2(sh+.028,hy+bw*.28))-bw*.21),bw*.055,gPx)*SB(sh>-.03);
  float isH=SB(dH<dB),isCr=SB(dCr<min(dB,dH));
  float h3=sqrt(max(1.-clamp(scSq((sh+.055)/.074)+scSq(hy/(bw*.52)),0.,1.),0.));
  vec3 hc=c1L*(.68+.58*h3)+E_GLD*(.22+.32*hiS+.25*bsS)*h3;
#ifndef PHONE
  hc*=.16+.65*h3+.5*max(0.,h3*.6+hy/bw);
  hc=mix(hc,E_GLD*(1.+hiS),scAC(abs(hy-.006*h3),.0016,gPx)*h3*h3);
#if HD>=1
  float cheek=sh+.028-hy*hy*26.;
  float ridges=scAC(abs(fract(cheek*70.)-.5),.12,gPx*70.);
  hc*=1.-.62*ridges*smoothstep(-.05,-.017,cheek)*smoothstep(.63,1.6,uDetail);
#endif
#endif
  // refined jewel-like ruby/gold eye-gleam & star-catchlight on snares & highs
  hc=mix(hc,K,eye);hc=mix(hc,mix(E_VER*1.38,vec3(1.,.96,.78),.45*snF+.35*hiS),scAC(eyeD,bw*.074,gPx));
#if HD>=1
  hc+=vec3(1.,.98,.88)*(.85+1.05*snF+.65*hiS)*scAC(length(vec2(sh+.084,hy-bw*.18)),bw*.028,gPx);
#endif
  col=mix(col,hc,isH);col=mix(col,E_GLD*(1.12+.55*snF+.38*hiS+.18*bsS),max(curl,isCr));
  float d=min(min(dB,dH),dCr),aO=scAC(d,bw*.10,gPx),aI=scAC(d,0.,gPx);
  col=mix(K,col,aI/max(aO,1e-4));
  // delicate warm gold rim shimmer along the head & crest on snares/highs (never a harsh blowup)
  float aura=scAC(abs(d-bw*.05),bw*.03,gPx)*.35*rear*SB(sh<.1)*(1.-aO);   // a soft gold rim round the head while it rears
  float a=clamp(aO+aura,0.,1.);
  return vec4(col*aO+E_GLD*1.2*aura,a+shA*(1.-a));
}
vec4 scBeast(vec2 q,vec2 B,float bw){
  vec2 a=abs(q)-B;float sv=SB(a.x>a.y),v=mix(a.y,a.x,sv),P=4.*(B.x+B.y);
  float u=mix(mix(4.*B.y+3.*B.x+q.x,2.*B.y+B.x-q.x,SB(q.y>0.)),mix(2.*B.y+2.*B.x+B.y-q.y,q.y+B.y,SB(q.x>0.)),sv);
  float uh=mod(.03*uTime+.012*uMT+scU(gPg)*P,P),hf=SB(mod(uh-u+.15,P*2./3.)>=P/3.),sid=floor(mod(uh-u+.15,P)/(P/3.));   // v28: a steady glide
  vec3 c1=mix(E_GLD*1.06,mix(E_MAL*1.32,kS*1.15,.5),hf);
  vec3 c2=mix(mix(E_VER*1.1,E_ROS*1.3,.45),E_GLD*1.08,hf);
  return scSerp(u,v,P/3.,uh,bw,c1,c2,sid);   // three serpents chase round each border
}
// ---------------- v26, THE ALCHEMICAL CODEX. Two jobs are drawn once a pixel at the end of scView, whoever set them up (the floor's seal, the
// shelves' medallions or an emblem plate): a SIGIL and a CREATURE. One call site each (the D3D11 compile grows with every inlined copy).
vec2 sgP;float sgPu,sgCode,sgProg,sgOn;vec3 sgInk;
vec2 crP;float crPu,crSeed,crPh,crOn,crMul,crFly;
vec2 plP;float plPx,plK,plSeed,plOn;   // the emblem plate job (set by scLeaf)
vec2 gIniQ;float gIniPl,gIniPx;   // a historiated initial: the plate job drawn small inside the great initial (set by scPage)
float scPlateBar(vec2 p,vec2 a,vec2 b){
  vec2 ab=b-a;
  return length(p-a-ab*clamp(dot(p-a,ab)/max(dot(ab,ab),.0001),0.,1.));
}
// a number from two rows of four by an index 0..7 (tables as arithmetic: no indexed arrays)
float scEP(float k,vec4 a,vec4 b){return dot(vec4(equal(vec4(k),vec4(0.,1.,2.,3.))),a)+dot(vec4(equal(vec4(k),vec4(4.,5.,6.,7.))),b);}
// the stages of the Work: Nigredo (cosmic indigo), Albedo (lunar pearl), Citrinitas (solar gold), Rubedo (philosopher's ruby)
vec3 scStage(float s){
  s=mod(s,4.);
  return mix(mix(vec3(.11,.06,.24),vec3(.58,.78,.94),SB(s>.5)),mix(vec3(1.,.72,.12),vec3(.92,.10,.22),SB(s>2.5)),SB(s>1.5));
}
// ---------------- the sigils of the Work: sun, moon, mercury, copper, iron, the orb, salt, sulphur, fire, water, air, earth, lead, the stone and two
// of the scribes' own. Each is drawn by a pen, part after part (circle, point, horns, cross below, cross above, triangle, bar, arrow, crescent), every
// part from its own start: prog 0..1 is how far the pen has got. Units: a sigil fills the circle of radius 1. Returns (coverage, the wet pen front).
vec4 scSigil(vec2 p,float code,float prog,float pu){
  float fl=scEP(code,vec4(3.,512.,13.,9.),vec4(257.,17.,129.,40.))+scEP(code-8.,vec4(32.,64.,160.,192.),vec4(528.,35.,640.,11.));
  uint f=uint(fl+.5);
  float bC=float(f&1u),bD=float((f>>1)&1u),bH=float((f>>2)&1u),bXB=float((f>>3)&1u),bXA=float((f>>4)&1u),bTU=float((f>>5)&1u),bTD=float((f>>6)&1u),bB=float((f>>7)&1u),bA=float((f>>8)&1u),bM=float((f>>9)&1u);
  float bT=bTU+bTD,w=.075;
  float cy=.24*(bXB-bXA)-.14*bH,r=.42-.1*bH-.07*max(bXB,bXA);
  vec2 pc=p-vec2(0.,cy);float lc=length(pc);
  float aC=scAngle(pc.y,pc.x),dC=abs(lc-r),tC=fract(.25-aC/TAU);
  float dD=max(lc-.13+w,0.);
  vec2 ph=pc-vec2(0.,r+.25);
  float dH=mix(abs(length(ph)-.24),min(length(ph-vec2(.24,0.)),length(ph+vec2(.24,0.))),step(0.,ph.y)),tH=clamp((ph.x+.24)/.48,0.,1.);
  float yb=cy-r,ya=cy+r;
  float dXB=min(scPlateBar(p,vec2(0.,yb),vec2(0.,yb-.5)),scPlateBar(p,vec2(-.22,yb-.27),vec2(.22,yb-.27))),tXB=clamp((yb-p.y)/.5,0.,1.);
  float dXA=min(scPlateBar(p,vec2(0.,ya),vec2(0.,ya+.5)),scPlateBar(p,vec2(-.22,ya+.27),vec2(.22,ya+.27))),tXA=clamp((p.y-ya)/.5,0.,1.);
  // the triangle (up, or down for water and earth), round the circle's centre when there is one (the stone)
  float s=mix(.46,r*.866,bC);vec2 pt=vec2(p.x,(p.y-cy)*mix(1.,-1.,bTD));
  vec2 t=vec2(abs(pt.x)-s,pt.y+s/1.7320508);t=mix(t,vec2(t.x-1.7320508*t.y,-1.7320508*t.x-t.y)*.5,step(0.,t.x+1.7320508*t.y));
  t.x-=clamp(t.x,-2.*s,0.);
  float dT=length(t),tT=fract(.25-mix(1.,-1.,bTD)*aC/TAU);   // the triangle's angle is the circle's, mirrored for water and earth
  float L=mix(.52,r,bC*(1.-bT)),by=mix(cy+.12*(bTU-bTD),cy,bC*(1.-bT))-.3*bM*(1.-bC);
  float dB=scPlateBar(p,vec2(-L,by),vec2(L,by)),tB=clamp((p.x+L)/(2.*L),0.,1.);
  vec2 ad=vec2(.7071),a0=vec2(0.,cy)+ad*r,a1=a0+ad*.42;
  float dA=min(scPlateBar(p,a0,a1),min(scPlateBar(p,a1,a1-vec2(.24,0.)),scPlateBar(p,a1,a1-vec2(0.,.24)))),tA=clamp(dot(p-a0,ad)/.42,0.,1.);
  vec2 pm=p-vec2(0.,-.22*bXA);
  float dM=abs(max(length(pm)-.52,.44-length(pm-vec2(.22,0.)))),tM=fract(.25-scAngle(pm.y,pm.x)/TAU);
  // the pen's order: each part waits for the ones before it
  float oD=bC,oH=oD+bD,oXB=oH+bH,oXA=oXB+bXB,oT=oXA+bXA,oB=oT+bT,oA=oB+bB,oM=oA+bA,N=oM+bM,pen=prog*N*1.02;
  vec4 e0=pen-vec4(tC,oD,oH+tH,oXB+tXB),e1=pen-vec4(oXA+tXA,oT+tT,oB+tB,oA+tA);float e2=pen-oM-tM;
  vec4 d0=vec4(dC,dD,dH,dXB)+9.*(1.-vec4(bC,bD,bH,bXB))+9.*step(e0,vec4(0.));
  vec4 d1=vec4(dXA,dT,dB,dA)+9.*(1.-vec4(bXA,bT,bB,bA))+9.*step(e1,vec4(0.));
  float d2=dM+9.*(1.-bM)+9.*step(e2,0.);
  vec4 dm=min(d0,d1);float d=min(min(min(dm.x,dm.y),min(dm.z,dm.w)),d2);
#if SC_RICH
  vec4 f0=exp(-e0*e0*30.)*step(d0,vec4(d+.001)),f1=exp(-e1*e1*30.)*step(d1,vec4(d+.001));
  float fr=max(max(max(f0.x,f0.y),max(f0.z,f0.w)),max(max(max(f1.x,f1.y),max(f1.z,f1.w)),exp(-e2*e2*30.)*step(d2,d+.001)));
#else
  float fr=1.-smoothstep(0.,.12,prog*N-floor(prog*N));   // the base tier: the whole part being drawn glows
#endif
  float cv=scAC(d,w,pu)*(1.-smoothstep(.25,.6,pu));
  vec2 relief=vec2(1.,0.);
#ifndef PHONE
  float vis=1.-smoothstep(.045,.17,pu);
  float bevel=clamp(d/w,0.,1.);
  relief.x=mix(1.,(.32+.78*(1.-bevel*bevel))*(.85+.29*p.y-.18*p.x)
               +.48*max(0.,1.-abs(bevel-.36)*4.),vis);
  relief.y=vis*scAC(d,.124,pu)*.78;
#endif
  return vec4(cv,cv*fr*SB(prog<1.),relief);
}
#if SC_RICH
// A pixel belongs to a single creature. Keep each silhouette and its own
// inlays together so only one set of distances is live at a time.
vec4 scCreature(vec2 p,float seed,float ph,float pu){
  uint h=scH(uint(seed*65535.)+17u);
  float v1=scU(h^0x1234u),v2=scU(h^0x9e37u),v3=scU(h^0x51edu);
  float hi=max(gHighS,gHatE*.85),snF=gSnareE,kkF=gKickE;
  vec4 moth=vec4(0.);
  if(crFly>.5){
    float flap=.60+.36*cos(PI*ph*1.4);
    vec2 mW=vec2(p.x,abs(p.y)/max(flap,.24));
    vec2 fwU=rot(-.30)*(mW-vec2(.14,.44))/vec2(.46,.28);
    vec2 hwU=rot(.34)*(mW-vec2(-.26,.31))/vec2(.32,.20);
    float dFW=(length(fwU)-1.)*.28,dHW=(length(hwU)-1.)*.20;
    float mWing=min(dFW,dHW);
    float mBody=(length(vec2(p.x/.34,p.y/(.092*(1.-.36*clamp(-p.x/.34,0.,1.)))))-1.)*.092;
    float mHead=length(p-vec2(.34,0.))-.082;
    float mAnt=length(vec2(p.x-.6,abs(p.y)-.2))-.03;   // the feelers' tips
    // stained-glass mosaic wing cells: crisp radial 24k-gold veins + transverse lead-bars over luminous turquoise/magenta/amethyst jewel glass
    vec2 wd=mW-vec2(-.16,.04);float wRad=length(mW-vec2(-.08,.08)),wAng=wd.y/max(length(wd),1e-3)*1.6;
    float mVein=max(scAC(abs(fract(wAng*5.2)-.5),.070,pu*15.),scAC(abs(fract(wRad*3.4)-.5),.060,pu*10.))*smoothstep(0.,-.03,mWing);
    vec3 mCol=mix(mix(vec3(.05,.62,.74),vec3(.44,.12,.68),SB(v2>.5)),mix(vec3(.92,.18,.58),E_GLD*1.18,SB(v3>.5)),smoothstep(-.4,.7,fwU.x+fwU.y*.35));
    mCol*=.88+.46*smoothstep(.95,.15,length(fwU))+.42*hi;
    // crisp luminous 24k-gold stained-glass leadlines & glowing peacock ocelli eyespots
    mCol=mix(mCol,mix(E_INK,E_GLD*1.32,.82+.18*hi),mVein*.95);
    float mEyeD=length(fwU-vec2(.24,.06));
    mCol=mix(mCol,E_GLD*(1.25+.45*hi),scAC(mEyeD,.34,pu*4.5)*SB(dFW<0.));
    mCol=mix(mCol,mix(vec3(.14,.92,.96),E_VER*1.35,SB(v3>.5)),scAC(mEyeD,.17,pu*4.5)*SB(dFW<0.));
    mCol=mix(mCol,E_GLD*(1.25+.55*hi+.45*snF),scAC(abs(mWing+.016),.024,pu));
    mCol=mix(mCol,E_INK,scAC(abs(mWing-.010),.012,pu));
    // sleek segmented 24k-gold & obsidian body
    vec3 mBodC=mix(E_GLD*1.2,E_INK*2.,.38*step(.5,fract(p.x*11.)));
    mCol=mix(mCol,mBodC,scAC(min(mBody,mHead),0.,pu));
    mCol=mix(mCol,E_GLD*1.25,scAC(mAnt,0.,pu));
    mCol*=1.+.35*kkF+.45*snF+.35*hi;
    float mAlpha=max(scAC(mWing,0.,pu)*.94,scAC(min(min(mBody,mHead),mAnt),.010,pu));
    // 3 razor-crisp pinpoint 4-point golden stardust sparks trailing behind the tail (ZERO blurry smudge!)
    float sparkA=scAC(length(p-vec2(-.6,.07*sin(ph*6.)))-.02,0.,pu)*(.55+.65*hi+.55*kkF)*(1.-mAlpha);
    moth=vec4(mCol*mAlpha+mix(E_GLD,vec3(1.,.98,.86),.55)*1.45*sparkA,clamp(mAlpha+sparkA,0.,1.));
  }
  float kd=floor(v1*4.)+4.*crFly;
  float lift=sin(PI*ph),hop=.34*exp(-uP3.w*6.)*SB(uP3.w<1.);   // they hop on the kick
  vec2 q=p-vec2(0.,.032*abs(lift)+hop);
  // harmonized jewel-enamel & burnished-gold palette per creature
  vec3 jBody=mix(mix(vec3(.04,.46,.42),vec3(.12,.22,.62),SB(v2>.25)),mix(vec3(.42,.08,.36),vec3(.58,.10,.18),SB(v2>.75)),SB(v2>.5));
  vec3 jAccent=mix(mix(vec3(.10,.86,.86),E_VER*1.25,SB(v3>.33)),E_GLD*1.15,SB(v3>.66));
  vec3 gMetal=E_GLD*(1.05+.32*hi+.48*snF);
  // 3D metallic jewel-enamel shading for all 4 mythic relics
  float r3=sqrt(max(1.-clamp(dot(q,q)*2.2,0.,1.),0.));
  vec3 col=jBody*(.68+.65*r3);
  float dRelic=1.;
  if(kd==0.){
    // -- (0) Jeweled Sacred Scarab
    vec2 scB=q-vec2(-.02,.04);
    float scShell=(length(scB/vec2(.42,.30))-1.)*.30;
    float scHead=length(q-vec2(.38,.04))-.14;
    float scOrb=length(q-vec2(.64,.04))-.13;
    float scHorn=min(scPlateBar(vec2(q.x-.46,abs(q.y-.04)),vec2(0.,.07),vec2(.16,.14))-.024,9.);
    float scLegs=scPlateBar(vec2(abs(q.x+.03),q.y),vec2(.19,-.18),vec2(.32+.1*lift,-.52))-.026;
    dRelic=min(min(scShell,scHead),min(min(scOrb,scHorn),scLegs));
    col=mix(col,gMetal,max(scAC(abs(scB.y),.018,pu),scAC(min(scOrb,scHorn),0.,pu)));
    col=mix(col,E_VER*(1.4+.5*snF),scAC(length(vec2(q.x-.44,abs(q.y-.04)-.055)),.028,pu));
  }
  if(kd==1.){
    // -- (1) Crowned Winged Wyrm / Miniature Dragon-Serpent
    float wyY=.14*sin(q.x*5.2-ph*2.2)-.05;
    float wyRad=.11*(1.-.55*clamp((-.05-q.x)/.55,0.,1.));
    float wyBod=max(abs(q.y-wyY)-wyRad,max(-.62-q.x,q.x-.34));
    float wyHead=(length((q-vec2(.42,.12))/vec2(.18,.12))-1.)*.12;
    float wyCrn=max(abs(q.x-.43)-.09+.5*(q.y-.22),abs(q.y-.3)-.08)+.01*cos((q.x-.43)*70.);   // a three-pointed crown
    vec2 wyWq=rot(-.35)*(q-vec2(-.02,.28));
    float wyWing=(length(wyWq/vec2(.34,.15))-1.)*.15;
    dRelic=min(min(wyBod,wyHead),min(wyCrn,wyWing));
    col=mix(col,gMetal,max(scAC(wyCrn,0.,pu),scAC(abs(fract(q.x*14.)-.5)/14.,.012,pu)*SB(wyBod<0.)));
    col=mix(col,mix(jAccent,gMetal,.45),scAC(wyWing,0.,pu));
    col=mix(col,E_VER*1.45,scAC(length(q-vec2(.46,.14)),.034,pu));
  }
  if(kd==2.){
    // -- (2) Golden Astrolabe Owl
    float owBod=(length((q-vec2(0.,-.04))/vec2(.28,.36))-1.)*.28;
    float owWing=(length((vec2(abs(q.x)-.24,q.y+.04))/vec2(.11,.30))-1.)*.11;
    float owHead=length(q-vec2(0.,.42))-.22;
    float owTuft=scPlateBar(vec2(abs(q.x),q.y),vec2(.14,.55),vec2(.28,.74))-.030;
    float owFeet=scPlateBar(vec2(abs(q.x),q.y),vec2(.10,-.38),vec2(.14,-.62+.06*abs(lift)))-.028;
    dRelic=min(min(owBod,owWing),min(min(owHead,owTuft),owFeet));
    col=mix(col,gMetal,max(scAC(abs(length(q-vec2(0.,-.04))-.16),.018,pu),scAC(owTuft,0.,pu)));
    col=mix(col,mix(vec3(.12,.94,.98),E_GLD,.35)*1.3,scAC(length(vec2(abs(q.x)-.08,q.y-.44)),.045,pu));
  }
  if(kd==3.){
    // -- (3) Radiant Alchemical Phoenix
    float phBod=(length((q-vec2(0.,.02))/vec2(.32,.22))-1.)*.22;
    float phNeck=scPlateBar(q,vec2(.22,.14),vec2(.36,.44))-.055;
    float phHead=length(q-vec2(.38,.48))-.115;
    float phBeak=scPlateBar(q,vec2(.48,.48),vec2(.64,.43))-.026;
    float phCrn=scPlateBar(vec2(abs(q.x-.38),q.y),vec2(.0,.58),vec2(.05,.75))-.018;
    vec2 phWq=rot(.28)*(q-vec2(-.05,.32));
    float phWing=(length(phWq/vec2(.38,.17))-1.)*.17;
    float phTail=(length((q-vec2(-.52,-.02))/vec2(.26,.07+.12*clamp(-q.x-.28,0.,1.)))-1.)*.07;   // a flaring flame tail
    float phLegs=scPlateBar(vec2(abs(q.x-.01),q.y),vec2(.07,-.18),vec2(.13+.1*lift,-.58))-.024;
    dRelic=min(min(min(phBod,phNeck),min(phHead,phBeak)),min(min(phCrn,phWing),min(phTail,phLegs)));
    col=mix(col,mix(E_VER*1.2,gMetal,.55+.35*hi),scAC(min(phWing,phTail),0.,pu));
    col=mix(col,gMetal,scAC(min(phCrn,phBeak),0.,pu));
    col=mix(col,E_VER*1.45,scAC(length(q-vec2(.41,.50)),.032,pu));
  }
  // Scarab & Owl/Phoenix golden rim + crisp obsidian outline
  col=mix(col,gMetal*.95,scAC(abs(dRelic+.014),.014,pu));
  col=mix(col,E_INK,scAC(abs(dRelic),.014,pu));
  col*=1.+.28*kkF+.45*snF+.35*hi;
  float a=scAC(dRelic,.014,pu);
  return moth+vec4(col*a,a)*(1.-crFly);
}
#endif
// v26c: the GLYPH CARDS on the shelves and the GLOSS in the small hand, restored at the Native tier
float gGrA,gGrSc;vec2 gGrQ,gGrId;uint gGrH;
float gCardOn,gCardA,cFl,cGw,cPr,cPu,cLt,cOa,cWet,cPen,cLamp,cSuit,cHat,cSn,cPx;vec2 cG,cQ;uint cId;
#if SC_RICH
vec3 scCard(vec4 b){
  vec2 c=cQ;float pu=cPx;
  float s0=SB(cSuit<.5),s1=SB(abs(cSuit-1.)<.5),s2=SB(abs(cSuit-2.)<.5),s3=SB(cSuit>2.5);
  vec3 S=kP*s0+kR*s1+kS*s2+kV*s3;S*=min(1.,.17/max(dot(S,vec3(.2126,.7152,.0722)),.01));   // a deep suit ground (one luminance whatever the pigment)
  float sd=max(abs(c.x)-1.3,abs(c.y)-1.8);
  vec3 Gd=kG*min(.48+.58*cLamp+.55*gSnareE+.28*gHighS,1.15),K=kD*.1;
  vec3 col=S*(1.15-.45*smoothstep(.4,1.9,length(c*vec2(1.,.75))))*(1.+.5*cWet+.35*cHat);   // lit from the middle; the card being written warms
#if HD>=2
  {vec2 dq=c/.3;float l=min(abs(fract((dq.x+dq.y)*.5)-.5),abs(fract((dq.x-dq.y)*.5)-.5))*.3;col*=1.-.3*scAC(l,.012,pu)*smoothstep(1.5,4.,.3/pu);}   // a fine lozenge diaper
#endif
  // corner pips (top left, bottom right, as on a playing card): a gilt lozenge that glints in the hats' chase
#if HD>=2
  vec2 pc=abs(c)-vec2(.86,1.34);float pp=(abs(pc.x)+abs(pc.y)-.15)*.7071;
  col=mix(col,kG*min(.55+.8*cHat,1.2),scAC(pp,0.,pu)*SB(c.x*c.y<0.));
#endif
  // the ink halo round the glyph, then the gilt frame, its inner rule, the ink edge
  // rubric dots round the letter, then its ink halo (as round the great initial)
#if HD>=2
  {vec2 dg=fract(cG/.15)-.5;float bd=step(.1,b.x)*step(b.x,.2)*smoothstep(1.,2.5,.15/cPu);col=mix(col,kR*1.1,scAC(length(dg)*.15,.03,cPu)*bd*cOa);}
#endif
  col=mix(col,K,scAA(b.x-.08,b.z+.08,cPu)*cLt*cOa);
  col=mix(col,Gd*.8,scBox(sd,-.3,-.26,pu));
  col=mix(col,Gd,scBox(sd,-.19,-.08,pu));
  col=mix(col,K,scBox(sd,-.08,0.,pu));
  return col;
}
// gloss in the small hand (interlinear above line l: band yt-SC_GB .. yt; margins; colophon): sets the glyph job (jK = 2) where there is a glyph
void scGloss(vec2 lq,int l,float row,float stride,float W,vec3 ink,uint salt,float gl,float gp){
  float pu=gPx/SC_XHG,gy=(lq.y+SC_GB-.0045)/SC_XHG,xr=lq.x/SC_CWG,gw=SC_CWG/SC_XHG;
  int C=int(W/SC_CWG),j=int(floor(max(xr,0.)));float idx=row*stride+float(j),nw=SB(idx<gl);
  uint ps=scHH(scPs(gp-1.+nw),salt);
  int grp=j/9,gj=j-grp*9;float mid=SB(gj>1)*SB(gj<7);
  float oldA=max(nw,smoothstep(.8,9.,idx-gl));
  float ok=step(-.8,gy)*step(gy,1.75)*step(0.,xr)*SB(xr<float(C))*SB(scU(scHH(ps,uint(l*37+grp)))<=.42)*SB(gj>0)*SB(gj<8)*(1.-scCand(ps,l+50,j,.2)*mid)*step(1e-5,oldA);
  if(ok>.5){
    jK=2;jG=vec2((xr-float(j))*gw,gy);jId=scId(scCode(ps,l,j));jGw=gw;jProg=mix(1.,clamp(gl-idx,0.,1.),nw);jJn=3*int(mid);jPu=pu;jLt=smoothstep(1.3,2.8,SC_XHG/gPx);
    jOldA=oldA;jWet=nw*exp(-max(gl-idx,0.)/30.);jGold=0.;jInk=ink;jBar=.36*scBox(gy,0.,1.,pu)*jProg;jDim=1.;jPen=nw;jFx=vec4(0.);gPress=1.;
  }
}
#endif
// ---------------- the page
vec3 scPage(vec2 q,vec2 pid){
  vec3 G=kV,ink=kI,rub=kR*(.76+.28*gMidS+.22*gSnareE),Gd=kG;
  // vellum: a fine follicle grain and darker edges
#if HD>=1
  float close=smoothstep(1.39,1.70,uZoom)*smoothstep(.7,2.4,uDetail);
  float fiber=.64*sin(q.y*1010.+2.8*sin(q.x*33.+q.y*11.));
  fiber+=.36*sin(q.x*732.+1.5*sin(q.y*67.));
  float gr=fiber*smoothstep(2.,7.,.006/gPx)*(.48+.56*close);
#else
  float gr=0.;
#endif
  float mo=scNoise(q*7.+vec2(float(gPg&255u)));
  float lightV=0.;
  // textured dark damask velvet & subtle starry micro-pattern + warm radial vignette (never a pure-black empty gap)
  float radVig=1.22-.34*smoothstep(.15,.92,length(q*vec2(1.12,.82)));
  float damask=.5+.5*sin(q.x*64.+2.*sin(q.y*48.));
  vec3 col=(G*(1.08+.42*mo+.18*damask+.06*gr)+kP*.055*damask)*radVig*(1.-.18*smoothstep(.26,.0,min(.5-abs(q.x),.68-abs(q.y))*2.));
  {float sD=.026;vec2 f=abs(fract(vec2(q.x+q.y,q.x-q.y)/sD*.5)-.5);float vis=smoothstep(2.5,6.,sD/max(gPx,1e-5));   // illuminated damask diaper
   float hi=gHighS,ht=gHatE,pr0=.085+.055*hi,pt=smoothstep(pr0+gPx/sD,pr0,length(f-.5));
   float bd=fract((gW.x*.8+gW.y*.6)*.55-gHw);bd=exp(-(bd-.5)*(bd-.5)*26.);   // a band that steps across the leaf a notch a hat
   col*=1.+vis*(.28*smoothstep(.05+gPx/sD,.05,min(f.x,f.y))+(.2+.5*hi)*pt);
   col=mix(col,Gd*1.15,vis*pt*clamp(bd*(.6+.8*ht)+.45*ht,0.,1.));   // every point of the diaper glints on the hats, the band steps across
#if HD>=1
#endif
   col*=1.+(1.-vis)*(.25*hi+.35*bd*(.3+.5*ht));}
  // the vellum is alive: mids roll an iridescent labradorite-peacock sheen; kicks send a rising golden margin wave; highs/hats shimmer smooth starlight; snares kiss filigree edges
  {float md=gMidS,hi=gHighS,ht=gHatE,ka=uP3.w;
   float sb=.5+.5*sin((gW.x+gW.y*.7)*2.0-uP3.z*.55);
   vec3 pea=.5+.5*cos(TAU*((gW.x-gW.y)*.05+.12*uP3.z+vec3(0.,.33,.67)));
   col=mix(col,col*mix(vec3(1.),pea*1.75,.66)+pea*.050,.75*md*(.35+.65*sb));
   // the snare sends a vermilion wash down the leaf from the head, gone in half a second; the hats prick a running share of the vellum in gold
   float sa=uP4.w,swv=exp(-sa*4.)*SB(sa<1.)*smoothstep(.2,0.,abs(q.y-.68+sa*2.2)-.08);
   col=mix(col,mix(col*.4,kR*1.1,.7),swv*.45);
  }
  col=mix(col,Gd*(.86+.40*gHighS+.38*gSnareE+.22*gBassS),max(scBox(min(.5-abs(q.x),.68-abs(q.y)),.0,.0038,gPx),scBox(min(.5-abs(q.x),.68-abs(q.y)),.006,.0078,gPx)*.6));
  vec4 o=vec4(0.);
  float L0=SB(gLay==0),L1=SB(gLay==1),L2=SB(gLay==2),L3=SB(gLay==3),ax=abs(q.x),ay=abs(q.y);
  vec4 IR=vec4(-.33,.008,-.05,.38)*L0+vec4(-.33,.152,-.185,.38)*L1+vec4(-.118,-.088,.118,.148)*L2+vec4(-.142,-.18,.142,.104)*L3;
  IR=mix(IR,vec4(-.33,-.5,.33,.38)*(L0+L1)+vec4(-.33,-.3,.33,.36)*L2+vec4(-.33,-.368,.33,.292)*L3,gGrow*SB(gSc>3.));   // an impact grows the initial over the page
  float X0=-.33,X1=.33,Y0=.38;
  vec2 BB=vec2(.392,.603);float bw=.034;
  jK=0;jJn=0;jL=0;jG=vec2(0.);jLq=vec2(0.);jId=0u;jGw=1.;jProg=0.;jPu=1.;jLt=0.;jOldA=0.;jWet=0.;jGold=0.;jBar=0.;jDim=1.;jCw=1.;jPen=0.;jLine=0.;jInk=vec3(0.);jInk0=vec3(0.);jFx=vec4(0.);
  float gq=0.,vq=0.,vOver=0.,gRow=0.,gStr=1.,gWd=1.,gGlv=0.,vu=0.,vv=0.,vbw=.03,vgr=0.,vK=1.;vec2 gLq=vec2(0.);int gLl=0;vec3 gInkC=vec3(0.);uint gSalt=0u;
  // which region of the page this is (masks, in order of priority)
  float fB=max(SB(abs(ax-BB.x)<bw)*SB(ay<BB.y+bw),SB(abs(ay-BB.y)<bw)*SB(ax<BB.x+bw)),rest=1.-fB;
  float fI=rest*SB(q.x>=IR.x-.005)*SB(q.x<=IR.z+.005)*SB(q.y>=IR.y-.005)*SB(q.y<=IR.w+.005)*max(L0+L1,SB(length(q-(IR.xy+IR.zw)*.5)<(IR.z-IR.x)*.5+.004));rest*=1.-fI;
  float fH=rest*SB(q.y>.39)*SB(q.y<.562)*SB(ax<.335);rest*=1.-fH;
  float fT=rest*SB(ax<.335)*SB(q.y<=Y0)*SB(q.y>-.57);rest*=1.-fT;
  float fM=rest*SB(ax>.432)*SB(ax<.494)*SB(ay<.56);rest*=1.-fM;
  float fV=rest*SB(ay>.644)*SB(ay<.674)*SB(ax<.42)*max(SB(q.y>0.),SB(ax>.18));rest*=1.-fV;
  float fC=rest*SB(q.y<-.62)*SB(q.y>-.665)*SB(ax<.16);
  if(fB>.5)o=scBorder(q,BB,bw);
  {float sd=SB(abs(ax-BB.x)<bw)*SB(ay<BB.y+bw),tp=SB(abs(ay-BB.y)<bw)*SB(ax<BB.x+bw);
   if(fB*SB(gBor==2)*(1.-sd*tp)>.5){vq=1.;vOver=1.;vu=mix(q.x,q.y,sd);vv=mix(ay-BB.y,ax-BB.x,sd);vbw=bw;vgr=1e3;}}
  // THE GREAT INITIAL: ornate dark-enamel illuminated drop-cap medallion with beveled gemstone frame, gold corner filigree & sacred sigils (NEVER a flat yellow block!)
  if(fI>.5){vec2 c=(IR.xy+IR.zw)*.5,hs=(IR.zw-IR.xy)*.5,d=abs(q-c)-hs;float sd=mix(max(d.x,d.y),length(q-c)-hs.x,L2+L3);
   float altStyle=SB((gIs&2u)==0u),s=.022,hiI=max(gHighS,gHatE*.8),snI=gSnareE,bsI=gBassS,mdI=gMidS;
   vec2 dq=(q-c)/s;
   float dl=min(abs(fract((dq.x+dq.y)*.5)-.5),abs(fract((dq.x-dq.y)*.5)-.5))*1.414,di=smoothstep(.055+gPx/s,.055,dl)*smoothstep(1.5,4.,s/max(gPx,1e-5));
   float rr=length(q-c)/max(min(hs.x,hs.y),1e-4),aI=scAngle(q.y-c.y,q.x-c.x);
   // rich deep midnight-indigo starry velvet backing across the entire medallion & spandrel corners (zero pitch-black cutout!)
   vec3 spVelvet=kP*.52+vec3(.026,.024,.078);
   vec3 baseEnamel=mix(mix(kP*.92,spVelvet,smoothstep(0.,1.05,rr)),mix(mix(kR*.44,kP*.58,.5),spVelvet,smoothstep(0.,1.05,rr)),altStyle);
   vec3 ic=mix(baseEnamel,kG*(.86+.38*hiI),di*mix(.62,.48,SB(rr>.92)));
   // subtle golden stars & faint 16-ray compass filigree in the outer spandrels around the circular Great Seal
   ic*=1.+.36*smoothstep(.95,.30,rr)*bsI;
   ic+=mix(kG,kS,.38)*exp(-rr*rr*4.2)*(.22+.34*bsI+.36*snI+.22*gKickE);
   {float rp=gPx/max(min(hs.x,hs.y),1e-4),aa=aI;
    vec3 pea=(.5+.5*cos(TAU*(rr*1.5-.12*uP3.z+vec3(0.,.33,.67))))*(kP*1.25+vec3(.08))*1.35;
    ic=mix(ic,pea,SB(rr<.64)*smoothstep(.10,.65,mdI)*.54);
    ic=mix(ic,kG*(1.08+.45*hiI),scAC(abs(fract(rr*6.)-.5)/6.,.011,rp)*SB(rr<.64)*SB(rr>.12)*.75);
#if HD>=1
    ic=mix(ic,mix(kG,kS,.35)*(1.+.35*hiI),scAC(abs(fract(aa/TAU*16.+.5)-.5)*rr*TAU/16.,.008,rp)*SB(rr<.64)*SB(rr>.28)*.72);
#endif
   }
   // beveled gemstone frame + filigree double gold border + ornate golden corner rosettes
   ic=mix(ic,mix(kP*1.35,kR*.95,altStyle)*(.72+.55*smoothstep(-.022,-.008,sd)),scBox(sd,-.022,-.006,gPx));
   ic=mix(ic,kG*(1.10+.45*hiI+.52*snI),max(scBox(sd,-.0065,0.,gPx),scBox(sd,-.025,-.021,gPx)));
   ic=mix(ic,kG*(1.05+.42*hiI),scBox(abs(rr-.92),0.,.022,gPx/max(min(hs.x,hs.y),1e-4))*SB(sd<-.024));
   float ia=smoothstep(.004,0.,sd);
   // ring of twelve gilded zodiac sigils round the great central sigil (seamless period-8 drift)
   float R0=max(min(hs.x,hs.y),1e-4),sr=R0*.58,an=aI/TAU*12.+gHw/8.,ai=floor(an+.5),ring=SB(rr>.70)*SB(rr<.90);
   vec2 rq=rot(-(ai-gHw/8.)*TAU/12.)*(q-c);
   ic=mix(ic,kG*(1.05+.4*hiI),scAC(abs(fract(an)-.5)*TAU/12.*rr,.011,gPx/R0)*SB(rr>.63)*SB(rr<.69));
#ifndef PHONE
   // A stepped setting around the initial, with a recessed enamel well.
   vec2 ij=(q-c)/max(hs,vec2(.001));
   float lip=scAC(abs(sd+.015),.009,gPx);
   ic*=mix(.49+.52*smoothstep(.026,.08,-sd),scWire((sd+.015)*109.),lip);
   ic*=clamp(.95+.37*(ij.y-ij.x),.32,1.37);
#endif
   o=vec4(ic*ia,ia);
   sgP=mix((q-c)/sr,(rq-vec2(R0*.80,0.)).yx*vec2(-1.,1.)/(R0*.095),ring);sgPu=gPx/mix(sr,R0*.095,ring);
   sgCode=mix(float(scH(gIs+gPg)%16u),mod(ai+float(gIs),16.),ring);sgProg=clamp(gIp*1.3-ring*mod(ai,12.)*.025-.3*(1.-ring),0.,1.);
   sgInk=mix(kG*1.26,mix(kG*1.2,vec3(1.,.96,.84),.45),altStyle);sgOn=SB(sd<-.022)*max(ring,SB(rr<.62));
   // on one great initial in two a little world lives inside the letter (a historiated initial): the plate job, small, in a gold rim
   float hist=SB((gIs&4u)!=0u)*SB(gSc>4.9)*SB(sd<-.022);
   gIniPl=hist*scAC(rr-.6,0.,gPx/R0);gIniQ=(q-c)/(R0*.58);gIniPx=gPx/(R0*.58);sgOn*=1.-hist*SB(rr<.62);
   o.rgb=mix(o.rgb,kG*(1.15+.4*hiI),hist*scBox(rr,.6,.635,gPx/R0)*o.a);}
  // headline: the big hand, in an ornate jeweled cartouche
  {vec2 hb=abs(q-vec2(0.,.476))-vec2(.334,.083);float hsd=max(hb.x,hb.y);
   vec2 hc=(q-vec2(0.,.476))/vec2(.334,.083);float hVig=smoothstep(1.25,.15,length(hc));
   vec3 hBg=mix(kD*.45,mix(kP,kS,SB(gSty==2)*.45)*(.72+.35*hVig),mix(.85,.55,lightV))*(.82+.3*mo);
   col=mix(col,hBg,step(hsd,0.)*fH);
   col=mix(col,Gd*1.05,max(scBox(hsd,-.0038,0.,gPx),scBox(hsd,-.009,-.007,gPx))*fH);
   col=mix(col,Gd*1.2,scAC(length(abs(q-vec2(0.,.476))-vec2(.322,.071)),.006,gPx)*fH);
   float cwh=.66/7.,xh=.05,pu=gPx/xh,fk=clamp(floor((q.x+.33)/cwh),0.,6.);
   float st=fk*3.,ahead=st-gHd,nw=SB(ahead<0.);
   uint ps=scHH(scPs(gHp-1.+nw),909u);
   float oldA=max(nw,smoothstep(.5,4.,ahead)),prog=mix(1.,clamp((gHd-st)/3.,0.,1.),nw),wet=nw*exp(-max(gHd-st,0.)/9.),gw=1.45,odd=mod(fk,2.);
   vec2 g=vec2((q.x+.33-fk*cwh)/xh-(cwh/xh-gw)*.5,(q.y-.418)/xh);
   // the headline is a title of seven sigils of the Work, written stroke by stroke by the kicks (the sigil job), ruby and gold in turn
   if(fH*step(1e-5,oldA)>.5){
     sgP=(g-vec2(gw*.5,.45))/.62;sgPu=pu/.62;sgCode=float(scCode(ps,0,int(fk))%16u);sgProg=prog;sgOn=oldA;
     sgInk=mix(rub*1.12,Gd*1.2,odd)*mix(.86,1.08,nw)*(1.+.65*wet);}}
  // the text: which line slot is here, in line-local coordinates (lx along, ly from the top of the line's band)
  float fl=-1.,lx=0.,ly=0.,W=1.,carp=0.;
  {// rota: rings round the medallion, three lines below, gloss in the spandrels
   vec2 d=q-vec2(0.,.03);float rho=length(d),rg=SB(rho>.128)*SB(rho<.356),lw=(1.-rg)*SB(q.y<-.335)*SB(q.y>-.335-3.*SC_LP),sd=(1.-rg)*(1.-lw)*SB(rho>=.362)*SB(q.y>-.33);
   float ri=floor(max(rho-.128,0.)/SC_LP),yt=.128+(ri+1.)*SC_LP,rb=yt-SC_GB-1.7*SC_XH,th=scAngle(d.y,d.x),hh=SB(d.y<0.);
   float rl=floor(max(-.335-q.y,0.)/SC_LP);
   float lx2=mix((q.x+.33)*lw,mix(PI-th,-th,hh)*rb,rg),ly2=mix((q.y+.335+rl*SC_LP)*lw,rho-yt,rg),W2=mix(.66,PI*rb,rg),fl2=mix(mix(-1.,6.+rl,lw),ri*2.+hh,rg);
   float ml=floor((Y0-q.y)/.021);
   if(fT*L2*sd>.5){gq=1.;gLq=vec2(q.x+.33,q.y-(Y0-ml*.021));gLl=int(ml)+60;gRow=ml;gStr=80.;gWd=.66;gInkC=kS;gSalt=3u;gGlv=gGl*.6;}
   // carpet page: two lines above the carpet, three below
   float r=floor((Y0-q.y)/SC_LP),yr=Y0-r*SC_LP,tx=max(SB(r<2.),SB(r>=9.));
   carp=fT*L3*(1.-tx);
   float fl3=mix(-1.,mix(r-7.,r,SB(r<2.)),tx);
   // one column (the first five lines beside the initial) or two
   float c2=L1*SB(q.x>0.),xs=mix(mix(X0,-.03,SB(r<5.)),mix(mix(X0,-.17,SB(r<3.)),.015,c2),L1),xe=mix(X1,mix(-.015,X1,c2),L1);
   float fl0=mix(-1.,r+12.*c2,SB(r<12.));
   fl=fl2*L2+fl3*L3+fl0*(L0+L1);lx=lx2*L2+(q.x+.33)*L3+(q.x-xs)*(L0+L1);ly=ly2*L2+(q.y-yr)*(L3+L0+L1);W=W2*L2+.66*L3+(xe-xs)*(L0+L1);}
#if SC_RICH
  if(carp>.5)o=scCarpet(q,vec4(-.33,Y0-9.*SC_LP+.006,.33,Y0-2.*SC_LP-.006));
#endif
  float inL=fT*SB(fl>=0.)*SB(lx>=0.)*SB(lx<W),ybl=-SC_GB-1.7*SC_XH,isG=inL*SB(ly>-SC_GB);
  int l=int(max(fl,0.)),C=max(1,int(W/SC_CW));
  {// translucent illuminated vellum glazes framed by steady molten-gold filigree rules; the active line glows smoothly beneath freshly written script
   col=mix(col,Gd*.55,scBox(ly,ybl-.0006,ybl+.0006,gPx)*.24*inL);
   float bs=gBassS,by=ly-ybl,b0=(-.30-.03*bs)*SC_XH,b1=(1.26+.04*bs)*SC_XH;
   float bx=scBox(by,b0,b1,gPx)*inL;
   float cur=SB(l==int(gL)),md=gMidS,hl=cur*min(.38+.58*md+.25*gKickE,1.),sty=SB(gSty>0);
   int lb=int(mix(float(l),float(l/2),L2*SB(l<6)));
   float pa=SB((lb&1)==0),pb=1.-pa,s1=SB(gSty==1),s2=SB(gSty==2),s3=SB(gSty==3);
   vec3 P=kP;
   // luminous translucent jewel glazes (never opaque muddy blocks!)
   vec3 gTint=mix(P*.52,mix(kS*.44,Gd*.38,s3),s2+s3)*(.80+.26*bs+.18*gSnareE);
   vec3 bcol=mix(gTint,P*.62,pa)*(.84+.30*mo)*(1.+.36*hl);
   float g3=SB(gSty==3)*pb*inL;
   gBand=int(mix(mix(float(gSty),1.,s1),1.,pa)*sty*inL+.5);
#if HD>=1
   {float ts=.0042,tv=smoothstep(2.5,6.,ts/max(gPx,1e-5));vec2 tq=vec2(lx,by)/ts;tq.x+=.5*floor(tq.y);vec2 tf=fract(tq)-vec2(.5,0.);   // fine filigree scale tooling
    bcol*=1.+tv*(.22*smoothstep(.09,.03,abs(length(tf)-.5))-.08*smoothstep(.2,.1,length(tf-vec2(0.,.25))));}
#endif
   float midFlow=0.;
   float hiS=gHighS,snS=gSnareE,htS=gHatE;
   float angle=fract(lx*1.4+float(lb)*.236-uP3.z*.18);
   vec3 glaze=mix(P*.55,mix(kS*.60,kR*.48,smoothstep(.22,.78,angle)),.50);
   bcol=mix(bcol,glaze,midFlow*.42+.24*md);
   // blend delicately into the diaper-patterned vellum ground so damask texture shines right through
   float bAlpha=mix(.26,.46,cur);
   col=mix(col,bcol,bx*sty*bAlpha);   // crisp-edged bands (the snare no longer recolours them: that read as the page bobbing)
#ifndef PHONE
   // Rolled writing ledges, concentric on a rota. Shade under the top rule.
   float ledge=clamp((by-b0)/(b1-b0),0.,1.);
   col*=1.+bx*(.095-.47*ledge+.24*cur*md)*smoothstep(1.,4.,SC_XH/gPx);
#endif
   // flowing iridescent illumination wave gliding along the active script line word-by-word on mids & kicks
   col+=mix(Gd*.2,kS*.18,.3)*bx*cur*(.25+.5*hl+.3*md);   // the line being written is lit
   // crisp molten-gold filigree rules with silky-attack kick light-front, snare prism gleam & highs starlight sheen
   // the kick runs a front of light along every gold rule, out from the gutter side of the line (a whole-page glint first)
   float ka=uP3.w,kr=smoothstep(0.,.03,ka)*exp(-ka*2.2)*(exp(-scSq((lx-ka*1.5+.03*fl)/.1))+.8*exp(-ka*6.))*SB(ka<1.5);
   float rw=.0012+.0013*kr;
   float ruleM=max(scBox(by,b0-rw,b0,gPx),scBox(by,b1,b1+rw,gPx))*inL;
   col=mix(col,Gd*(.9+1.5*kr+.4*snS+.3*hiS),ruleM*mix(.58,.96,sty));
   // the hats strike sparks off the upper rule: four-pointed gold stars at hashed places, a new scatter every hat
   {float cx=floor(lx/.013),hs=h21(vec2(cx,fl+floor(gHw*2.)*13.)),sx=(cx+.5)*.013;vec2 sq=abs(vec2(lx-sx,by-b1));
    float sd=min(min(max(sq.x*.22,sq.y),max(sq.x,sq.y*.22))-.0015,length(sq)-.0028);
    float spk=scAC(sd,0.,gPx)*SB(hs<.3)*min(max(htS,uHat)*1.8,1.)*inL;
    col=mix(col,mix(Gd,vec3(1.,.96,.82),.55)*1.5,spk);}
   ink=mix(ink,mix(Gd*1.12,P*.55,lightV),g3*.55);rub=mix(rub,kR*1.05,g3*.4);
   col=mix(col,mix(col*1.25,G*1.35,.4),bx*min(hl,1.)*(1.-sty)*.45);}
  if(isG>.5){gq=1.;gLq=vec2(lx,ly);gLl=l;gRow=float(l);gStr=90.;gWd=W;gInkC=kS;gSalt=0u;gGlv=gGl;}
  if(inL*(1.-isG)>.5)o=scLine(vec2(lx,ly-ybl),l,W,C,ink,rub);
  // the margins: a vine; gloss over it in the outer one
  {float outer=SB((q.x>0.)==(mod(pid.x,2.)>.5)),ml=floor((.56-q.y)/.021);
   uint mh=scHH(scPs(gGp),uint(max(ml,0.)/5.)+313u);
   float mg=fM*outer*SB(scU(mh)<.3+.5*gTen);
   if(fM>.5){vq=1.;vu=.56-q.y;vv=ax-.463;vbw=.03;vgr=1.13;}
   if(mg>.5){vK=.35;gq=1.;gLq=vec2(q.x-mix(-.494,.434,SB(q.x>0.)),q.y-(.56-ml*.021));gLl=int(ml)+30;gRow=ml;gStr=8.;gWd=.06;gInkC=rub*.9;gSalt=1u;gGlv=gGl*.5;}}
  if(fV>.5){vq=1.;vu=q.x+.42;vv=ay-.659;vbw=.015;vgr=.84;}
  // colophon: gloss in gold; on one leaf in seven a maker's mark, found by zooming in (drawn with the glyph below: one seal call a page)
  float mk=fC*SB((scH(gPg^0x51u)%7u)==0u)*SB(ax<.06);
  if(fC*(1.-mk)>.5){gq=1.;gLq=vec2(q.x+.16,q.y+.62);gLl=40;gRow=0.;gStr=40.;gWd=.32;gInkC=kG*.85;gSalt=2u;gGlv=1e5;}
  // a vine grows down the margin from the initial
  if(L0*SB(q.y<IR.y)*SB(abs(q.x+.344)<.017)>.5){vq=1.;vOver=1.;vK=1.;vu=IR.y-q.y;vv=q.x+.344;vbw=.016;vgr=.15+.45*gIp;}
  vec4 vn=vec4(0.);
  if(vq>.5)vn=scVine(vu,vv,vbw,vgr);
#if SC_RICH
  if(gq>.5)scGloss(gLq,gLl,gRow,gStr,gWd,gInkC,gSalt,gGlv,gGp);
  if(gCardOn>.5){jK=5;jG=cG;jId=cId;jGw=cGw;jProg=cPr;jJn=0;jPu=cPu;jLt=cLt;jOldA=cOa;jWet=cWet;jGold=1.;jInk=kG;jDim=1.;jPen=cPen;jFx=vec4(0.);gPress=1.+.3*cWet;
    jBar=.5*scBox(cG.y,0.,1.,cPu)*scBox(cG.x,.15*cGw,.85*cGw,cPu)*cPr;}
#endif
  // the glyph of this pixel, once
  int fm=gFam;uint sal=gAl;float k2=SB(jK==2),k3=max(SB(jK==3),SB(jK==5)),k4=SB(jK==4),live=SB(jK>0)*step(1e-5,jLt);
  gAl=sal^(0x2545f491u*uint(jK==2));
  gWT=mix(mix(gWT,gWT*mix(1.2,1.6,SB(jK==5)),k3),.3,k4);
  vec3 tip=vec3(0.);
  vec4 b=vec4(1e3,0.,.1,0.);
#if HD>=1
  // A reed nib leans as it closes a stroke; the shadow falls into the paper.
  gPress*=1.+close*.15*sin(PI*jG.y+.62*jG.x)*jLt*(1.-k4);
#endif
  if(live>.5)b=scGlyph(jG,jId,jGw,jProg,jJn,tip);
  vec4 pn=scPen(jG,tip,jInk,jPu)*jPen*live;
  gIni=false;gAl=sal;scFam(fm);
  {float cv=mix(jBar,scAA(b.x,b.z,jPu),jLt);vec3 c=mix(jInk*.9,scShade(jInk,b.y,jGold,jWet),jLt)*jDim;
   float kf=exp(-uP3.w*4.)*SB(uP3.w<1.);
   c=mix(c,kG*(.88+.3*max(b.y,0.)),jWet*jWet*(.3+.5*kf)*SB(jK!=4));   // fresh strokes bloom in gold, more on the kick
   c*=1.+(.7*kf+.15*gBassS)*jGold;   // every gilded letter lights on the kick
   // the mids run the ink: a band of wet, iridescent ink travels across all the written lines, faster and brighter with the mids
   float mw=exp(-scSq((fract(gW.x*.2+gW.y*.06-uP3.z*.3)-.5)*5.));c=mix(c,mix(kS*1.35,kG*1.25,.45+.4*sin(gW.y*3.+uP3.z)),mw*gMidS);
#ifndef PHONE
   // Light the stroke AFTER the wet colour has run through it, or the sheen
   // will paint the bevel flat. The flank away from the lamp casts more shade.
   float facing=clamp(b.w,-1.,1.),roundness=clamp(-b.x/max(b.z,.001),0.,1.);
   float mass=smoothstep(.46,1.55,b.z/jPu)*jLt;
   float crest=clamp(b.y*facing+.18*gLt,-1.,1.);
   c*=mix(1.,(.21+.79*roundness)*(.71+.44*crest)
        +(.42+.5*jWet+.34*gHighS)*max(0.,1.-abs(crest-.31)*5.),mass);
#endif
#if HD>=1 && !defined(PHONE)
   // Split the broad nib for a chased hairline. Broken up by the broad
   // hand, continuous in the wheels and square hand, pooled at each point.
   float split=abs(b.y-.13*(1.-2.*float(jId&1u)));
   float tooth=clamp(1.-abs(fract(jG.y*4.+jG.x*1.5)-.5)*3.,0.,1.);
   float notch=mix(.104,.055+.13*tooth,SB(fm==0)+SB(fm==4));
   float cut=scAC(split,notch,jPu/max(.04,b.z));
   float fil=smoothstep(1.55,4.,b.z/jPu)*smoothstep(.55,1.65,uDetail)*jLt;
   c=mix(c,mix(kD*.38,kR*.17,jWet),cut*fil*.92);
#endif
   vec4 r=vec4(c*cv*jOldA,cv*jOldA);
   // 9 Dec: the letters stand a little off the vellum: a crisp dark rim lies round every stroke, wider where the stroke is fresh
   {float reach=.1+.06*jWet;
#ifndef PHONE
    reach*=1.-.8*crest*mass;
#endif
    float shA=scAC(b.x,reach,jPu)*(1.-cv)*jLt*jOldA*.8*live;r=scOver(vec4(0.,0.,0.,shA),r);}
   // the seal: for a moment a span of a finished line resolves into two words in the same pen, then sinks back
#if HD>=2
   float sv=uM2[2][0];int si=int(floor(max(sv,1.)))-1;float t=fract(sv)*3.;
   vec2 sp=mix(vec2(jLq.x-float(si-64*(si/64))*jCw,jLq.y+.0004)/.0027,(q-vec2(-.033,-.6505))/.0011,mk),cp=floor(sp),f2=sp-cp-.5;
   float seal=scSeal(cp);
   float sok=jLine*SB(gCen)*step(1.,sv)*SB(si/64==jL)*step(-1.,sp.x)*step(sp.x,61.)*step(-1.,sp.y)*step(sp.y,8.)*(1.-mk);
   float al=(1.-smoothstep(1.9,2.5,t))*sok,rv=t/.5*66.;
   r*=1.-al*step(sp.x,rv);o*=1.-al*step(sp.x,rv);
   float dd=length(vec2(max(abs(dot(f2,gNib))-.2,0.),dot(f2,vec2(-gNib.y,gNib.x))));
   float cv2=scAC(dd,.36,gPx/.0027)*seal*step(cp.x,rv-6.)*al;r=scOver(r,vec4(jInk0*1.6*cv2,cv2));
   // the colophon mark in gold points, on half of those leaves with a small mushroom
   vec2 mm=sp-vec2(65.5,0.);
   float mu=SB((gPg&8u)!=0u)*(step(length(mm-vec2(0.,3.4)),3.)*step(2.6,mm.y)+step(abs(mm.x),.9)*step(0.,mm.y)*step(mm.y,3.));
   float cvm=max(seal*scAC(length(f2),.38,gPx/.0011),mu*smoothstep(0.,1.,.0011/gPx))*mk;
   o=scOver(o,vec4(kG*.95*cvm,cvm));
#else
   float sok=0.;
#endif
   float kt=SB(jK>0)*(1.-k4);
   o=scOver(scOver(o,scOver(r,pn)*max(kt,sok)),jFx*kt);}
  o=mix(scOver(vn*vK,o),scOver(o,vn),vOver);
  {vec2 ab=abs(q)-BB;if(SB(gSc>3.)*SB(abs(max(ab.x,ab.y))<bw*2.6)>.5)o=scOver(o,scBeast(q,BB,bw));}
  // impact: gold floods along every stroke in a wave from the central initial outward, then sinks back (ink only, by scaling)
  {float ia=uP4.x,dv=length(gW-gOrg),Rr=ia*(4.+5./max(uZoom,.15));
   float fl2=(exp(-scSq((dv-Rr)/(.06+.04*Rr)))+smoothstep(Rr,Rr-.3,dv)*exp(-ia*.9))*uP4.y;
   float lum=max(o.r,max(o.g,o.b));o.rgb=mix(o.rgb,Gd*lum*1.3/max(Gd.r,.01),clamp(fl2,0.,1.));}
  // a kick stamps the headline: a serene ring of ink opens smoothly round the big pen
  {float ka=min(uP3.w,1.4);vec2 kc=vec2(-.33+(floor(gHd/3.)+.5)*.66/7.,.445);float Rr=.012+.13*pow(max(ka,0.),.6),fa=smoothstep(0.,.03,ka)*(1.-ka/1.4);
   float kv=scAC(abs(length(q-kc)-Rr),.0009+.0020*fa,gPx)*fa;o=scOver(vec4(rub*kv,kv),o);}
#if SC_RICH
  // Margin seals glide seamlessly along the margin on smooth hi-hat shimmer.
  float cell=fract((q.y+.63)*6.-gHw*.25)-.5;
  vec2 m=vec2((ax-.462)*1.5,cell*.16);
  float coil=length(m);
  float seal=max(scAC(abs(coil-.019-.006*SB(m.y>0.)),.0038,gPx),
    scAC(length(m-vec2(.017,-.014)),.006,gPx))*fM;
  float inner=1.-SB((q.x>0.)==((int(pid.x)&1)==1));
  o=scOver(o,vec4(mix(kS*1.08,kG*1.18,.54+.32*gHatE)*seal,seal)*inner);
#endif
  // vertical bounding rules of the text block
  float vr=max(scBox(ax,.343,.3445,gPx),scBox(ax,.3465,.348,gPx))*step(abs(q.y+.07),.46)*(L0*SB(q.x>=0.)+L1);
  col=mix(col,Gd*.45,vr*.6);
#if HD>=1
  // One tooling pattern for the border, oversized initial and gilt strokes.
  vec2 tools=q*vec2(151.,196.);
  vec2 d=fract(tools+vec2(.5*floor(tools.y),0.))-.5;
  float punched=smoothstep(.29,.11,length(d))*smoothstep(1.3,3.6,.004/gPx);
  float under=clamp(fB+.68*fI+jGold*o.a,0.,1.);
  o.rgb*=1.-.32*close*punched*under;
#endif
  float bo=1.+.25*(1.-smoothstep(1.,3.5,SC_XH/gPx));
#if SC_RICH
  col=mix(col,scCard(b),gCardOn);bo=mix(bo,1.,gCardOn);
#endif
  return (col*(1.-o.a)+o.rgb)*bo;
}
void scSetup(vec2 pid,uint ph,bool cen,float form,float alpha,bool frozenB){
  uint fm=uint(form);
  gCen=cen;float fc=SB(cen);
  int fam=int(fm&7u),lay=int((fm>>3)&7u),pal=int((fm>>6)&15u),bor=int((fm>>10)&3u);
  gPlate=int((fm>>20)&15u); // the illustrated plate faces the written leaf, even while the folio turns
  uint dl=((fm>>14)&63u)*0x9e3779b1u,al=uint(alpha);
  gAl=al;
  uint pgC=scH(al^0x9e37u^dl),pgW=scHH(al^dl,ph);
  if(cen)gPg=pgC;
  if(!cen){gPg=pgW;
    uint r=scH(ph^al^dl);float left=SB(mod(pid.x,2.)<.5),big=SB(gBig);
    fam=int(mix(float(fam),float((r>>8)%5u),SB(scU(r)<.5)));
    // v23: the library's books share the page's palette or its partner (not ten at random: that was confetti); the great book keeps its draw
    pal=int(mix(float(pal),mix(float((r>>12)%10u),float((pal+5)%10),SB(!gBig)),SB(scU(r^1u)<.6)));
    float layW=mix(float((r>>16)&3u),float(2u+((r>>20)&1u)),left*SB(scU(r^5u)<.4));
    float layB=mix(2.*float((r>>22)&1u),float(3u-((r>>21)&1u)),left);
    lay=int(mix(layW,layB,big));bor=int((r>>18)%3u);
    gAl=scHH(al,uint(fam)*7u+(ph&255u)*uint(scU(r^2u)>=.5));}
#if !SC_RICH
  lay=lay-3*int(lay==3);   // the carpet page is the Native tier's
#endif
  scFam(fam);gLay=lay;gPal=pal;gBor=bor;gIni=false;gBand=0;
  {kV=scVellum(pal);kD=scDesk(pal);kI=scWritingInk(pal)*gInkK;kR=scRubric(pal);kP=scPanel(pal);kS=scSecondPigment(pal);kG=SC_GOLD*gGoldK;}
  // the leaf's line bands: 1 one pigment, 2 two pigments, 3 pigment and gold (every leaf has bands: a plain leaf read dull)
  {uint sh=scH(gPg^0x77u)%20u;int st=1+int(sh>=7u)+int(sh>=14u);gSty=int(mix(float(st),float(1u+scH(gPg^0x99u)%3u),fc*SB(st==0)));}
  gMain=1.;
  if(cen){gL=floor(uP1.x);gC=uP1.y;gP=floor(uP1.z);gF=uP1.w;
    if(frozenB){float v=mod(uM2[2][2],2048.);gL=floor(v/64.);gC=v-64.*gL;gP-=1.;gF=-1.;}
    gHd=uP2.x;gHp=floor(uP2.y);gGl=uP2.z;gGp=floor(uP2.w);gIp=min(fract(uP3.y),.999);gIs=uint(uM2[2][1])&63u;}
  if(!cen){
    float L0=SB(gLay==0),L1=SB(gLay==1),L2=SB(gLay==2),L3=SB(gLay==3),cap=(12.*L0+24.*L1+9.*L2+5.*L3)*20.;
    float tc=uP3.x*(.8+.4*scU(ph^3u))+scU(ph^4u)*cap*4.;
    gP=floor(tc/cap);float rem=tc-gP*cap;gL=floor(rem/20.);gC=rem-gL*20.;gF=-1.;
    float fl=gL;
    int C=int(L0*(19.-9.*SB(fl<5.))+L1*(9.-5.*SB(fl<3.))+L2*mix(19.,13.+7.*floor(fl*.5),SB(fl<6.))+L3*19.);
    float len=float(scLen(int(gL),C,gP)),past=SB(gC>=len);
    gF=mix(-1.,clamp((gC-len)/max(20.-len,1.),0.,1.),past);gC=mix(gC,len,past);
    float hd=uP2.x+scU(ph^5u)*21.*3.;gHp=floor(hd/21.);gHd=hd-gHp*21.;
    float gl=uP2.z*(.7+.6*scU(ph^6u))+scU(ph^7u)*8000.;gGp=floor(gl/1100.);gGl=gl-gGp*1100.;
    gIp=1.;gIs=(ph>>9)^uint(alpha);
  }
}
#if SC_RICH
// ---------------- v26c: THE OLD PLATES, restored at the Native tier as kinds 8 to 17 of the rotation (the flowering specimen, the lyre, the
// astrolabe, the moth, the eyed specimen, the sliding city, the glyph atlas, the clockwork, the coiled creatures, the miniature book)
// A compact marginal hand built from a stem, an oblique arm and a hooked foot.
// The geometry is in pen widths so the same alphabet works at several sizes.
float scPlateLegend(vec2 q,float px,float seed){
  float cell=floor(q.x),code=fract((cell+1.)*(.419+seed*.235)+seed);
  vec2 g=vec2(fract(q.x)-.5,q.y);
  g.x*=mix(-1.,1.,step(.43,code));
  vec3 ax=vec3(-.23,-.18,-.23),ay=vec3(-.34,.18,-.32);
  vec3 dx=vec3(-.16,.27,.21)-ax,dy=vec3(.37,.05+.32*step(.48,code),-.37+.22*step(.24,code))-ay;
  vec3 x=g.x-ax,y=g.y-ay;
  vec3 t=clamp((x*dx+y*dy)/(dx*dx+dy*dy),0.,1.);
  vec3 wx=x-t*dx,wy=y-t*dy,d2=wx*wx+wy*wy;
  float d=sqrt(max(min(d2.x,min(d2.y,d2.z)),0.));
  return scAC(d,.063,px)*scBox(q.x,0.,5.,px);
}
// All openings supply distances for the same four enamel and metal layers.
void scMothWings(vec2 p,float hinge,out vec2 a,out vec2 b){
  vec2 d=vec2(abs(p.x),p.y);
  a=rot(-.62-hinge)*(d-vec2(.43,.23))/vec2(.54,.255);
  b=rot(-.70+hinge)*(d-vec2(.31,-.22))/vec2(.26,.38);
}
float scMothHinge(){
  return .09*sin(uTime*2.1)+.07*gNote;
}
vec3 scPlateOld(vec2 p,float px){
  float bass=gBassS,seed=scU(gPg);
  float x=p.x,y=p.y,ax=abs(x),stroke=2.,cut=0.,pattern=1.;
  vec4 shape=vec4(2.);
  vec2 accent=vec2(2.);
  float warm=SB(gPlate==0)+SB(gPlate==3);
  if(gPlate==0){
    float stalk=.075*sin(3.6*y+seed*4.)+.035*(2.*gPitch-1.)*y;
    float side=sign(x-stalk),row=clamp(floor((y+.825-side*.026)/.305),0.,4.);
    float root=-.80+row*.305+side*.026,rx=.075*sin(3.6*root+seed*4.);
    float sprout=smoothstep(0.,.42,gLeaves-row+.6*uBarPh);
    sprout*=1.-.44*SB(gLeaves>=5.)*SB(row==mod(gPlateBar,5.))*(1.-smoothstep(0.,.45,uBarPh));
    float xLeaf=(x-rx)*side/max(.11,(.76-.055*row)*sprout),f=clamp(xLeaf,0.,1.);
    float rib=y-root-.19*f-.042*sin(PI*f),limit=max(-xLeaf,xLeaf-1.);
    float leaf=max(abs(rib)-.119*sin(PI*f)*(.82+.18*bass),limit);
    vec2 head=p-vec2(.075*sin(2.74+seed*4.),.78);
    float r=length(head),a=scAngle(head.y,head.x+1e-5);
    float bloom=.12*clamp(uP4.y,0.,1.)*smoothstep(0.,.32,uP4.x);
    float petal=r-(.12+bloom)*(.86+.33*cos(a*6.+seed*TAU));
    stroke=min(max(abs(x-stalk)-.018,max(y-.78,-.98-y)),max(abs(rib)-.010,limit));
    shape=vec4(leaf,min(max(rib,leaf),petal),stroke,r-.055-.17*bloom);
    accent=vec2(abs(leaf)-.009,max(abs(rib-.014)-.009,leaf));
    cut=f*5.-abs(rib)*7.5;
  }
  if(gPlate==1){
    float t=clamp((y+.60)/1.30,0.,1.),arch=.47+.30*t+.09*sin(t*PI*1.4);
    float jaw=min(1.,ax/.75),yoke=.80-.10*jaw*jaw,arm=abs(ax-arch);
    vec2 cup=vec2(x/.55,(y+.61)/.28);
    float shell=(length(cup)-1.)*.4,vert=max(-.59-y,y-.72);
    float lane=clamp(floor(x/.172+.5),-3.,3.),slot=(lane+3.)/6.;
    float power=clamp(spec(.055+.88*slot),0.,1.),pluck=gNote*exp(-20.*abs(slot-gPitch));
    float wire=abs(x-.172*lane-(.019*power+.095*pluck)*sin(t*PI*3.)*sin(t*PI));
    wire=max(wire-.012-.008*power,max(-.55-y,y-yoke));
    float frame=min(max(arm-.015,vert),max(abs(y-yoke)-.025,ax-.78));
    float ring=abs(length(p-vec2((gPitch-.5)*1.03,.14))-(.16+.65*(1.-gNote)))-.015;
    accent=vec2(abs(shell+.112)-.024,min(abs(shell+.068)-.010, max(ring,.13-gNote)));
    shape=vec4(max(arm-.063,vert),shell,min(min(frame,wire),abs(shell+.016)-.014),
      min(length(vec2(x-.172*lane,y-yoke))-.037,(length(cup*vec2(1.,1.6))-.26)*.38));
    cut=scAngle(cup.y,cup.x+1e-5)*(12./TAU);
    pattern=scBox(shell,-.27,-.025,px);
  }
  if(gPlate==2){
    vec2 d=p-vec2(0.,-.025);
    float r=length(d),angle=scAngle(d.y,d.x+1e-5),turn=.29*uMT+.65*bass;
    vec2 sky=rot(turn)*d,moon=rot(-.48*turn)*d;
    float orbit=abs(length(sky/vec2(.75,.37))-1.)*.48;
    float limb=min(abs(r-.855),abs(r-.66));
    limb=min(limb,abs(length(moon/vec2(.36,.68))-1.)*.46);
    float aim=-1.12+2.24*gPitch+.10*gNote*sin(uMT*9.);
    vec2 hand=vec2(cos(aim),sin(aim));
    float needle=scPlateBar(d,-hand*.54,hand*.70);
    shape=vec4(r-.84,orbit-.024,min(limb-.016,needle-.019-.008*bass),
      min(r-.091,length(d-hand*.69)-.045));
    accent=vec2(min(abs(r-.63)-.018,abs(needle-.034)-.007),abs(r-.70)-.012);
    cut=angle*(24./TAU)+.5;
    pattern=scBox(r,.71,.83,px);
  }
  if(gPlate==3){
    vec2 a,b;
    scMothWings(p,scMothHinge(),a,b);
    float upper=length(a),lower=length(b),outline=(min(upper,lower)-1.)*.34;
    vec2 oc=(a*vec2(.54,.255)-vec2(.13,.015))/vec2(.13,.10);
    float eye=length(oc),vein=scAngle(y+.11,ax+.018)*5.1+seed;
    float horn=step(.29,y);
    float feeler=scPlateBar(vec2(ax,y),mix(vec2(.35,-.46),vec2(.02,.37),horn),
      mix(vec2(.53,-.79),vec2(.21,.61),horn))-.014;
    shape=vec4(outline,min((lower-1.)*.34,(eye-1.)*.12),
      min(min(abs(outline+.013)-.011,(abs(eye-.88)-.09)*.12),feeler),
      min((eye-.42-.08*gNote)*.12,length(vec2(ax,(y+.035)*.16))-.063));
    accent=vec2(min(max(outline,(abs(fract(vein)-.5)-.10)*.2),(length(oc)-.27)*.12),
      (length(oc-vec2(-.12,.19))-.14)*.12);
    cut=min(upper,lower)*2.7+.19*sin(vein*2.);
    // The engraved fitting stays on the plate while the moth is out of it.
    float aboard=1.-smoothstep(.09,.46,gFlight)*(1.-smoothstep(2.36,2.83,gFlight));
    shape=mix(vec4(1.,1.,abs(outline)-.003,1.),shape,aboard);
    accent=mix(vec2(1.),accent,aboard);
  }
  if(gPlate>=4){
    // Repeated settings, an axial shell, a ruled grid and compass arcs make
    // six plates. Each uses the same enamel, incised lines and pearl masks.
    float eyes=SB(gPlate==4),city=SB(gPlate==5),stars=SB(gPlate==6);
    float gears=SB(gPlate==7),beasts=SB(gPlate==8),codex=SB(gPlate==9);

    float bar=gPlateBar;
    vec2 atlas=rot((.17+.16*sin(uP3.z))*stars)*p;
    vec2 space=mix(atlas,vec2(abs(x),y),eyes+beasts);
    space.x+=.18*beasts*sin(y*5.+gHw*.785398);
    float row=floor(y*3.)*.67;
    float blocks=fract(row+uTime*.045+.04*gMidS);
    space.x+=city*(blocks-.5)*.44;
    space.y+=stars*.12*sin(p.x*5.+seed*6.);
    vec2 frequency=vec2(2.1,3.25)*eyes+vec2(3.1,3.0)*city+vec2(2.5,2.45)*stars
      +vec2(1.5,1.35)*gears+vec2(1.92,2.3)*beasts+vec2(2.6,5.)*codex;
    vec2 xy=space*frequency,id=floor(xy+.5),f=xy-id;
    vec2 q=f/frequency;
    float box=max(abs(q.x),abs(q.y)),center=length(p*vec2(1.13,.92));
    float radius=(.115+.013*sin(id.x*2.1+id.y*5.))*eyes+.064*stars
      +(.20+.025*sin(id.x*2.8+id.y))*gears+.115*beasts;
    vec2 lens=q*vec2(1.,1.+.80*(eyes+beasts));
    float r=length(lens),angle=scAngle(lens.y,lens.x+1e-5);
    float cog=fract(angle*(10./TAU)+.65*uMT+.3*(id.x+id.y)),teeth=radius+.023*gears*step(.48,cog);
    float dial=r-teeth;
    float axial=center-(.82+.072*cos(p.y*14.)*eyes);
    float pupil=length(lens-vec2((gPitch-.5)*.12,gNote*.026))-(.042+.02*gNote);
    float flare=clamp(spec(clamp(.5+.46*x,.05,.95)),0.,1.);
    float tube=abs(q.y+.26*q.x)-.013;
    float spiral=abs(r-(.035+.081*fract(angle/TAU-gHw*.125)))-.009;
    float beast=min(dial,max(abs(q.y+.067)-.028,abs(q.x-.038)-.135));
    float enclosure=center-.93+.079*eyes+.07*stars;
    float body=mix(dial,axial,eyes);
    body=mix(mix(body,tube,stars),beast,beasts);
    float inset=dial+(.032*eyes+.066*gears+.022*beasts);
    float rim=mix(abs(dial)-.011,spiral,beasts);
    float stud=mix(r-.044,pupil,eyes+beasts);
    stud=mix(stud,r-.019-.043*flare,stars);
    vec4 radial=vec4(body,inset,rim,stud);
    radial=max(radial,enclosure);
    float house=max(abs(q.x)-(.072+.024*sin(id.y+bar)),abs(q.y)-.095);
    float street=min(abs(q.x+.137),abs(q.y+.126))-.014;
    float skyline=max(abs(x)-.82,abs(y)-.78);
    vec2 leaf=vec2(abs(x)-.43,y);
    float folio=max(abs(leaf.x)-.31,abs(y)-.68);
    float frame=abs(folio+.042)-.012;
    float text=max(abs(f.y)-.18,abs(leaf.x)-.24);
    float miniature=length((p-vec2(-.38,.14))*vec2(1.,.84))-.19;
    vec4 buildings=max(vec4(house,house+.044,street,length(q-vec2(.041,.056))-.033),skyline);
    vec4 nested=vec4(folio,min(max(text,folio+.062),miniature),frame,miniature+.095);
    shape=mix(radial,mix(buildings,nested,codex),city+codex);
    // Circumferential and rectilinear plates use the same two incised marks.
    float cutRing=abs(r-mix(.080,radius*.58,gears))-.011;
    accent=max(vec2(abs(body+.025)-.011,cutRing),enclosure);
    accent=mix(accent,vec2(abs(house)-.008,max(abs(q.y)-.010,house+.030)),city);
    accent=mix(accent,vec2(abs(folio+.058)-.012,abs(miniature+.035)-.008),codex);
    cut=angle*(3./TAU)+fract((f.x+f.y)*2.1)+.25*gHw;
    pattern=.66+.34*flare*stars;
    warm=.38+.56*(eyes+beasts+codex);
  }


  vec4 mask=clamp(.5-shape/px,0.,1.);
  vec2 mark=clamp(.5-accent/px,0.,1.);
  // Sumptuous illuminated cosmic-indigo & imperial plum-velvet plate grounds (replaces dull slate & muddy brown)
  vec3 field=mix(vec3(.032,.052,.155),vec3(.135,.038,.115),warm);
  field=mix(field,field*.72+.16*kP,.32);
  vec3 jade=mix(kS,vec3(.05,.72,.58),.68),ruby=mix(kR,vec3(.95,.14,.26),.68);
  vec3 gold=mix(kG,E_GLD,.48),ivory=E_IVO,lapis=vec3(.10,.34,.82);
  float hiO=max(gHighS,gHatE*.85),snO=gSnareE;
  float rim=1.-smoothstep(.08,1.45,dot(p,p));
  vec3 col=field*(.78+.48*rim+.05*sin((x+.46*y)*17.));
  vec2 ring=p-vec2(.04,-.02);float radius=length(ring);   // one gold construction circle (the star field, grid and ticks went for load time)
  col=mix(col,mix(ivory,gold,.55)*(1.+.35*hiO),scAC(abs(radius-.92),.0065,px)*.82);
  float raised=.76+.34*rim+.12*y-.09*x;
  col=mix(col,mix(jade,lapis,.55*SB(gPlate==2))*raised,mask.x*(.80+.20*warm));
  col=mix(col,mix(ruby,lapis,.44*SB(gPlate==0))*raised,mask.y*.88);
  float etch=scAC(abs(fract(cut)-.5),.11,px*5.)*max(mask.x,mask.y)*pattern;
  col=mix(col,mix(gold*1.12,ivory,.45)*(1.+.35*hiO),etch*.75*(1.-smoothstep(.035,.074,px)));
  col=mix(col,gold*(.96+.45*hiO+.45*snO+.22*rim),mask.z);
  col=mix(col,mix(ruby*1.12,ivory,.50)*(.92+.42*gNote+.40*snO),mask.w);
  col=mix(col,E_INK,mark.x*.85);
  col=mix(col,ivory*1.08,mark.y*.92);
  vec2 frame=vec2(.982,1.075)-abs(p);
  float corner=scAC(abs(min(frame.x-.047,frame.y-.047)),.011,px)*step(max(frame.x,frame.y),.184);
  float cGem=scAC(length(abs(p)-vec2(.905,.995)),.042,px);
  col=mix(col,gold*(1.08+.42*hiO+.48*snO),max(max(scAC(abs(min(frame.x,frame.y)),.014,px),scAC(abs(min(frame.x-.028,frame.y-.028)),.006,px)*.7),corner));
#ifndef PHONE
  // The older plates have a circular construction line. Bevel that ring
  // and recess the illustration just below its tooled frame.
  float well=min(frame.x,frame.y);
  float chase=smoothstep(.7,1.7,uDetail);
  col*=.38+.62*smoothstep(.035,.136,well)+.42*scAC(well,.028,px);
  // The shared enamel masks give both banks of the cut. Keep the hairline
  // clear when the plate is too small for separate bands of light and shade.
  float edge=min(shape.x,shape.y);
  float crest=.99-.43*dot(ring,ring)+dot(ring,vec2(-.286,.307));
  float bank=clamp(1.-abs(edge)*29.,0.,1.);
  float etching=scAC(abs(radius-.8985),.0115,px);
  col*=mix(1.,(1.-.55*etching)*mix(1.,max(.18,crest),max(mask.x,mask.y))
               *(1.-.65*bank),chase);
#endif
  return mix(col,mix(ruby*1.2,vec3(1.,.97,.86),scAC(length(abs(p)-vec2(.905,.995)),.016,px))*(1.+.45*snO+.35*hiO),cGem);
}

vec3 scAirOld(vec3 ro,vec3 rd,float depth,vec3 col,int pal){
  float age=gFlight,phase=clamp(age/2.8,0.,1.),lift=max(0.,sin(PI*phase));
  float drop=SB(age>0.),drift=(1.-drop)*gBreak;
  float height=.76+2.58*lift+1.65*drift;
  float t=(height-ro.z)/rd.z;
  vec2 at=ro.xy+rd.xy*t;
  float arc=PI+TAU*phase,sector=TAU/3.;
  vec2 orbit=vec2(cos(arc),sin(arc))*vec2(6.9,5.5);
  vec2 mothCenter=mix(vec2(-3.21,-.27),orbit,smoothstep(0.,.32,lift));
  vec2 q=rot(arc+.5)*(at-mothCenter)/1.52;
  q.y/=.64+.36*abs(sin(arc));
  float moth=SB(((uint(uM2[0][1])>>20)&15u)==11u)*drop*step(max(abs(q.x),abs(q.y)),1.13);
  float az=.60+age*2.2+(1.-drop)*.23*uMT,atAngle=scAngle(at.y,at.x+1e-5);
  float slot=floor((atAngle-az)/sector+.5),turn=az+slot*sector;
  vec2 flock=vec2(cos(turn),sin(turn))*mix(9.35,7.75,lift);
  vec2 page=rot(-turn-.45)*(at-flock)/mix(1.09,1.36,lift);
  q=mix(page,q,moth);
  float px=max(.002,t/(uRes.y*SC_F*1.3));
  float hinge=.14*sin(uMT*1.8+slot)+scMothHinge();
  vec2 a,b;
  scMothWings(q,hinge,a,b);
  float membrane=min(length(a),length(b));
  float jewel=length(a-vec2(.28,.02));
  float thorax=scAC(length(q*vec2(2.1,.37)),.22,px);
  q.x/=.92+.06*sin(uMT*1.1+slot);
  vec2 edge=abs(q)-vec2(1.0-.44*drift,.55);
  float book=max(edge.x,edge.y+.12*abs(q.x));
  float contour=mix(book,(membrane-1.)*.33,moth);
  float inside=scAC(contour,0.,px),rim=scAC(abs(contour+.030),.021,px);
  float spine=scAC(abs(q.x),.027,px)*(1.-moth);
  float lines=scAC(abs(fract(q.y*7.+.5)-.5),.12,px*7.)*step(abs(q.x),.81);
  float ornament=mix(lines,scAC(abs(jewel-.34),.076,px*3.),moth);
  float enamel=smoothstep(.11,.54,abs(q.x));
  vec3 body=mix(gP0*1.15,gS0*1.05,.28+.21*sin(slot)+.34*enamel);
  body*=.82+.28*clamp(1.-q.y,0.,1.4);
  body=mix(body,mix(gD0*.55,E_GLD*.82,.78),.72*drift);
  float vein=scAC(abs(q.y-.43*abs(q.x)+.09),.014,px);
  float hiA=gHighS;
  body=mix(body,E_GLD*(1.18+.45*hiA),max(max(rim,ornament*.76),max(spine,vein*.68*moth)));
  body=mix(body,mix(E_INK,mix(vec3(.14,.92,.96),E_VER*1.25,.5),scAC(jewel,.10,px*3.)),scAC(jewel,.18,px*3.)*moth);
  body=mix(body,E_GLD*1.18,thorax*moth);
  // Keep the book birds outside the projection of the main spread (crisp gilded edge, zero blurry fog halo).
  float clear=step(1.02,max(abs(at.x)/6.51,abs(at.y)/4.29));
  float visible=SB(t>0.)*SB(t<depth)*max(.72*drift,smoothstep(0.,.20,lift))*mix(clear,1.,moth);
  return mix(col,body,max(inside*.95,thorax*moth)*visible);
}


#endif
// ---------------- THE EMBLEM PLATES: illuminated stained-glass sacred alchemical art framed by 3D faceted gemstones in embossed 24k-gold arches:
// 0 Sacred Bioluminescent Cosmic Lotus in Embossed Chalice; 1 3D Blown-Glass Alembic on Golden Tripod; 2 Byzantine Solar Mandala (Sol);
// 3 Jeweled Gilded Cosmic Ouroboros; 4 Ornate Mythic Relic; 5 Sculpted Silver Crescent Luna over Celestial Sea;
// 6 Fluted Dark-Bronze & Gold Ritual Chalice Fountains; 7 Cosmic Tree of the Seven Metals.
vec3 scPlateColor(vec2 p,float px,float k,float seed){
  // 25 Nov look (night-sky dome, three ridges, moonlit water, jewel bodies, gem arch) rebuilt for the compiler: each kind's own shapes and
  // colours sit in their own flat if (only one runs), the sky, the ridges, the rays and the frame are shared. Every plate is a small moving
  // world: the kick bursts its rays and stirs the plant, a snare throws a falling star across its sky, the hats twinkle its stars, a flock
  // of gilt birds crosses on the beat, the mids run its waters.
  float x=p.x,y=p.y,ax=abs(x),bass=gBassS,hi=gHighS,mid=gMidS;
  float kick=exp(-uP3.w*5.)*SB(uP3.w<1.2),snF=exp(-uP4.w*5.)*SB(uP4.w<1.),hatS=max(gHatE,hi*.8);
  float flow=uP3.z,dn=.65*cos(PI*gRk)+.35*sin(uTime*.78),bloom=clamp(uP4.y,0.,1.)*smoothstep(0.,.4,uP4.x);
  float st=float(gIs&63u),front=-1.3+2.7*smoothstep(0.,1.8,uP4.x);
  vec3 work=scStage(st-1.+SB(y<front));
#if HD>=1
  work=mix(work,.5+.5*cos(TAU*(x*1.3+y*.7+vec3(0.,.33,.67)+.2*flow)),exp(-(y-front)*(y-front)*90.)*SB(uP4.x<2.6));
#endif
  float K0=SB(k==0.),K1=SB(k==1.),K2=SB(k==2.),K3=SB(k==3.),K4=SB(k==4.),K5=SB(k==5.),K6=SB(k==6.),K7=SB(k==7.);
  // ---- the sky: a night dome, a nebula the mids stir, a golden astrolabe etched behind the emblem
  vec2 ac=p-vec2(0.,.28);
  float arch=max(mix(ax-.7,length(ac)-.7,step(0.,ac.y)),-.9-y);
  float neb=.5+.25*sin(x*5.1+y*3.3+flow*.3+seed*9.)+.25*sin(y*7.3-x*2.1-flow*.2);
  vec3 skyBot=mix(vec3(.07,.09,.28),mix(kP*1.2,work*.36,.5),.46);
  vec3 col=mix(skyBot,vec3(.014,.018,.088),smoothstep(-.58,.95,y));
  vec3 aur=.5+.5*cos(TAU*(x*.55-y*.35+.16*flow+vec3(0.,.33,.67)));
  col+=mix(vec3(.12,.06,.34),aur*.36,.58*mid)*neb*smoothstep(-.68,.65,y)*(.4+.44*mid+.16*bass);
#ifndef PHONE
  col*=.82; // Keep the vault dark under the stars and gilt rings.
#endif
  vec2 haloC=vec2(0.,scEP(k,vec4(.28,-.08,.30,.10),vec4(.06,.36,-.22,.08)));
  float hrD=length(p-haloC);
  vec3 auraCol=mix(vec3(.3,.72,.9),work*1.1,.35);
#if HD>=1
  // stars: gold points that twinkle a step a hat
  {vec2 sg=p*7.5,si=floor(sg);float sh=h21(si+seed*37.);
   float tw=step(.6,fract(sh*13.+gHw*.125));
   vec2 sf=abs(fract(sg)-.5-.28*(vec2(sh,fract(sh*7.))-.5));
   float sSz=.04+.06*hatS*tw;
   float star4=min(length(sf)-sSz*.8,max(min(sf.x,sf.y)-.006,max(sf.x,sf.y)-sSz*1.6*tw));   // a point, with a cross of light when it twinkles
   col=mix(col,mix(E_GLD,vec3(1.,.98,.88),.45*tw)*(1.1+.6*hi*tw),scAC(star4,0.,px*7.5)*SB(sh>.5)*.95);}
#endif
  // a falling star on every snare: a hair of light with a bright head, across the upper sky
  {float ms=h11(floor((uTime-uP4.w)*2.)+seed*13.),ma=uP4.w;vec2 md=vec2(mix(-.82,.82,step(.5,fract(ms*7.))),-.57),mq=p-vec2(-.6+1.2*ms,.9)+md*.15;
   float al=dot(mq,md),pe=abs(md.x*mq.y-md.y*mq.x),hd=ma*1.9;
   float tr=scAC(pe,.006,px)*step(al,hd)*smoothstep(hd-.5,hd,al)*(1.-smoothstep(.3,.6,ma));
   col=mix(col,vec3(1.,.95,.8)*1.5,tr*SB(y>-.1));}
  // ---- three ridges and the moonlit water (Luna's sea fills the lower plate)
  float gy2=-.50+.058*sin(x*3.9+seed*7.)+.028*sin(x*8.7+seed*5.);
#if HD>=1
  // a flock of gilt birds crosses the sky above the ridges, wings beating on the beat
  {vec2 bq=p-vec2(fract(.018*uMT+seed)*2.8-1.4,.42+.06*sin(uMT*.13+seed*6.));
   float bi=clamp(floor(bq.x/.11+.5),-2.,2.);vec2 b=bq-vec2(bi*.11,.04*abs(bi)+.012*sin(bi*3.+uMT*.7));
   float fl=.5+.5*cos(TAU*uBeat+bi);vec2 v=vec2(abs(b.x),b.y);
   float d=scPlateBar(v,vec2(0.),vec2(.032,.006+.022*fl))-.0045;
   col=mix(col,E_GLD*(.95+.5*kick),scAC(d,0.,px)*SB(y>gy2+.1)*(1.-K5));}
#endif
  col=mix(col,mix(vec3(.03,.06,.12),vec3(.012,.03,.05),clamp((gy2-y)/.16,0.,1.)),smoothstep(px,-px,y-gy2)*(1.-K5));
  col=mix(col,E_GLD*.8,scAC(abs(y-gy2),.006,px)*(1.-K5));   // a gilt line along the ridge
  float watY=mix(-.68,gy2,K5),seaD=clamp((watY-y)/max(watY+.92,.1),0.,1.);
  vec3 sea=mix(vec3(.04,.16,.40),vec3(.010,.032,.12),seaD);
  float wavS=scAC(abs(fract((y-watY)*12.+.20*sin(x*9.+flow*2.2))-.5)-.42,0.,px*12.);
  float moonPath=exp(-x*x*(15.-8.*seaD))*step(.4,fract((y-watY)*8.-flow*.9));
  sea=mix(sea,mix(vec3(.18,.62,.86),auraCol,.45),wavS*.46);
  sea+=mix(auraCol,vec3(1.,.96,.85),.45)*moonPath*(.6+.45*hatS);
  col=mix(col,sea,smoothstep(px,-px,y-watY));
  // ---- the figure, from one table of numbers (body, stem, head, rays)
  vec2 bc=vec2(0.,scEP(k,vec4(-.62,-.08,.30,.10),vec4(.06,.36,-.52,0.)));
  vec2 br=vec2(scEP(k,vec4(.17,.31,.255,.44),vec4(0.,.30,.20,0.)),scEP(k,vec4(.10,.31,.255,.44),vec4(0.,.30,.11,0.)))*(1.+.07*kick+.04*bass);
  float ti=clamp(floor((x+.22)/.44+1.),0.,2.);
  bc=mix(bc,vec2((ti-1.)*.44,-.50+.27*SB(ti==1.)),K6);
  float s0=scEP(k,vec4(-.56,.18,0.,0.),vec4(0.,0.,0.,-.62)),s1=scEP(k,vec4(.20,.44,0.,0.),vec4(0.,0.,0.,.05)),sw=scEP(k,vec4(.016,.058,0.,0.),vec4(0.,0.,0.,.058));
  float tS=clamp((y-s0)/max(s1-s0,.01),0.,1.),bend=(.08*K0*(.5+.5*bass)+.05*K7)*dn,xs=bend*tS*tS;
  float hr=(.135+.04*bloom)*K0+.085*K1;vec2 hc=vec2(bend*.45*K0,.28*K0+s1*(1.-K0));
  // rays: 12 lotus petals, 15 flames, 24 sun rays, 32 spines, 16 glory rays, 14 boughs; the kick bursts them out
  float rn=scEP(k,vec4(12.,15.,24.,32.),vec4(16.,0.,0.,14.)),r0=scEP(k,vec4(.09,.22,.28,.51),vec4(.18,0.,0.,.03));
  float rl=scEP(k,vec4(.36+.07*bloom,.18+.17*kick+.06*hi,.17+.12*bass+.13*kick,.065),vec4(.38+.08*bass+.1*kick,0.,0.,.41));
  float rw=scEP(k,vec4(.094,.032,.024,.020),vec4(.032,0.,0.,.022)),sa=PI*.5*(K7-K1),sh=mix(PI,mix(.68,1.12,K7),K1+K7);
  vec2 rc=mix(bc+vec2(0.,-.10*K1),hc,K0+K7),rv=p-rc;
  float rot3=.25*gRot*K3+.14*flow*K0+.08*flow*(K2+K4);rv=rot(rot3)*rv;
  float ra=scAngle(rv.y,rv.x),stp=TAU/max(rn,1.),rel=mod(ra-sa+PI,TAU)-PI,ri=floor(rel/stp+.5),ai=sa+ri*stp;
  vec2 dir=vec2(cos(ai),sin(ai));float u=dot(rv,dir),v=dot(rv,vec2(-dir.y,dir.x));
  float altRay=mod(abs(ri),2.);
  v-=max(K1,(K2+K4)*altRay)*.024*sin(u*42.-flow*6.5-uTime*3.2*K1);
  float rLen=rl*mix(1.,mix(1.14,.84,altRay),K2+K4),uf=clamp((u-r0)/max(rLen,.01),0.,1.);
  float rayW=rw*mix(1.-uf*.92,sin(PI*uf)*(1.-.14*uf)+.08,K0);
  float ray=max(abs(v)-rayW,max(r0-u,u-r0-rLen))+9.*(1.-SB(rn>0.))+9.*(1.-step(abs(ri*stp),sh));
  float rayCore=1.-clamp(abs(v)/max(rayW,.005),0.,1.);
  vec2 bq=p-bc;
  float body=(length(bq/max(br,vec2(.01)))-1.)*max(min(br.x,br.y),.01);
  float bR=clamp(length(bq/max(br,vec2(.01))),0.,1.),b3=sqrt(max(1.-bR*bR,0.));
  float lvl=bc.y+mix(.02+.1*(mid-.5),.0,K6)+.025*sin(x*9.+flow*3.);
  float stem=9.,head=9.,extra=9.,fruit=9.;   // extra: the kind's own parts (petals, tripod, mandorla, leaves)
  vec3 rayC=vec3(0.),bodyC=vec3(0.),stemC=vec3(0.),headC=vec3(0.),extraC=vec3(0.);
  float iE=0.;
  // the eight figures in jewel colours with one highlight; the Native tier adds the lotus's inner crown and leaves, the alembic's bubbles
  // and drip, Sol's face and beaded rim, the ouroboros' crowned head, the relic's studs, the pools' water jets
  float b4=.65+.5*b3;
  if(K0>.5){
    rayC=mix(mix(vec3(.38,.08,.62),mix(vec3(.88,.14,.52),vec3(.08,.82,.84),altRay),uf*.75),E_GLD*1.3,smoothstep(.6,1.,uf));
    body=min(max((length((p-vec2(0.,-.58))/vec2(.19,.12))-1.)*.12,p.y+.56),max(abs(p.y+.74)-.06,abs(x)-.03*(1.+3.*SB(p.y<-.77))));
    bodyC=E_GLD*(.7+.5*sqrt(max(1.-scSq(clamp(x/.15,-1.,1.)),0.)));
    stem=max(abs(x-xs)-sw*(1.-.3*tS),max(s0-y,y-s1));stemC=mix(vec3(.06,.48,.46),E_GLD,.6);
    head=length(p-hc)-hr;headC=mix(work*1.2,E_GLD*1.3,smoothstep(hr,0.,length(p-hc)));
#if HD>=1
    float stpI=TAU/8.,relI=mod(ra+stpI*.5+PI,TAU)-PI,riI=floor(relI/stpI+.5),aiI=riI*stpI-stpI*.5;
    vec2 dirI=vec2(cos(aiI),sin(aiI));float uI=dot(rv,dirI),vI=dot(rv,vec2(-dirI.y,dirI.x)),ufI=clamp((uI-.06)/.26,0.,1.);
    float lotusIn=max(abs(vI)-.078*sin(PI*ufI),max(.06-uI,uI-.32));
    float lj=clamp(floor(tS*3.),0.,2.),lt=(lj+.5)/3.,side=sign(x-xs+1e-4);
    vec2 ld=normalize(vec2(side,.38+.24*dn*side)),lq=p-vec2(bend*lt*lt+side*.10*sin(PI*lt),s0+lt*(s1-s0));float lu=dot(lq,ld),lv=dot(lq,vec2(-ld.y,ld.x)),ll=.23-.025*lj;
    float leaf=max(abs(lv)-.054*sin(PI*clamp(lu/ll,0.,1.)),max(-lu,lu-ll));
    extraC=mix(mix(mix(vec3(.88,.14,.46),E_ORP*1.2,ufI),E_GLD*1.3,scAC(abs(vI),.0055,px)),mix(vec3(.04,.44,.42),E_GLD*1.2,scAC(abs(lv),.006,px)+.3),SB(leaf<lotusIn));
    extra=min(lotusIn,leaf);
#endif
  }
  if(K1>.5){
    rayC=mix(vec3(1.25,1.06,.55),mix(E_ORP*1.2,E_VER*1.2,uf),smoothstep(.08,.85,uf));
    bodyC=mix(col*.46+vec3(.12,.24,.44)*.36,work*b4,SB(y<lvl))+vec3(.9,.95,1.)*smoothstep(.8,.98,bR)*.4;
    stem=max(abs(x-xs)-sw*(1.-.35*tS),max(s0-y,y-s1));stemC=col*.6+vec3(.3,.4,.55)*.5;
    head=length(p-vec2(0.,.45))-.115;headC=col*.5+vec3(.6,.75,.9)*.5;
    float vial=length(p-vec2(.45,-.12))-.095;
    extra=min(min(max(abs(abs(x)-.27+.12*(y+.36))-.02,abs(y+.55)-.19),max(abs(y+.36)-.024,ax-.29)),min(scPlateBar(p,vec2(.06,.52),vec2(.44,.12))-.024,vial));
    extraC=mix(E_GLD,work*1.2,SB(vial<.0));
#if HD>=1
    {vec2 bb=fract(vec2(x*7.5,y*7.5-uMT*.38))-.5;bodyC=mix(bodyC,vec3(1.,.96,.85)*1.28,scAC(abs(length(bb)-.16),.04,px*7.5)*SB(y<lvl));}   // bubbles
#endif
  }
  if(K2>.5){
    rayC=mix(vec3(1.25,1.06,.52),E_GLD*1.15,uf)*(.78+.4*rayCore);
    bodyC=mix(vec3(1.18,.92,.36),vec3(.78,.36,.06),bR)*b4;bodyC=mix(bodyC,E_VER*1.2,scAC(bR,.24,px/max(br.x,.01)));
    bodyC=mix(bodyC,E_GLD*1.3,scAC(abs(bR-.6),.03,px/max(br.x,.01)));
#if HD>=1
    {float lk=.05*(gPitch-.5);vec2 e1=bq-vec2(-.34*br.x+lk,.15*br.x),e2=bq-vec2(.34*br.x+lk,.15*br.x);   // his face: eyes that follow the melody, a stern mouth
     float eye=min(length(e1),length(e2))-.07*br.x,mouth=max(abs(bq.y+.32*br.x)-.016,ax-.3*br.x);
     bodyC=mix(bodyC,E_INK,max(scAC(eye,0.,px),scAC(mouth,0.,px))*.85);}
#endif
  }
  if(K3>.5){
    rayC=mix(E_VER*1.18,E_GLD*1.22,uf);body=abs(length(bq)-.44)-.088;
    bodyC=mix(vec3(.06,.78,.60),E_GLD,step(.5,fract(dot(bq,vec2(9.,5.))-gRot*.25)))*(.55+.5*sqrt(max(1.-scSq((length(bq)-.44)/.088),0.)));
#if HD>=1
    vec2 sq=rot(rot3)*(p-bc)-vec2(.44,0.);extra=(length(sq/vec2(.155,.115))-1.)*.115;
    extraC=mix(E_MAL*1.3,E_GLD*1.18,.38);extraC=mix(extraC,E_VER*(1.35+.6*snF),scAC(length(sq-vec2(.045,.036)),.028,px));
#endif
  }
  if(K4>.5){
    rayC=mix(E_GLD*1.2,mix(E_VER*1.18,vec3(.55,.16,.88),altRay),uf*.8);
    float k4R=length(p-bc);extra=min(abs(k4R-.52)-.03,min(max(abs(p.y+.52)-.042,ax-.38),max(abs(p.y+.64)-.078,ax-.26)));body=9.;
    extraC=E_GLD*(1.05+.4*hi);
#if HD>=1
    extraC=mix(extraC,E_VER*1.35,scAC(abs(k4R-.52),.012,px));
#endif
  }
  if(K5>.5){
    body=max(body,.265-length(bq-vec2(.145,.07)));bodyC=mix(vec3(.34,.56,.88),vec3(.96,.97,1.05),smoothstep(.98,.15,bR)*.82);
    bodyC=mix(bodyC,E_INK,scAC(length(bq-vec2(-.12,.05)),.026,px));}
  if(K6>.5){
    body=min(max(body,bq.y-.02),max(abs(bq.x)-.03*(1.+3.*SB(bq.y<-.18)),abs(bq.y+.15)-.07));
    bodyC=mix(mix(vec3(.16,.09,.06),E_GLD,.4+.4*b3),mix(vec3(.06,.72,.82),vec3(.78,.96,1.),step(.5,fract(x*7.-flow*1.8))*.6),SB(y<lvl)*SB(bR<.84));
#if HD>=1
    float jx=ax-.19,jy=-.26-jx*jx*2.6-jx*.5;extra=max(abs(y-jy)-.017-.01*mid,max(-jx,jx-.25));
    extraC=mix(vec3(.14,.80,.94),vec3(.96,.99,1.),step(.50,fract(ax*24.-flow*3.2)));
#endif
  }
  if(K7>.5){
    rayC=mix(vec3(.44,.28,.12),E_GLD*.96,.5+.45*rayCore);
    stem=max(abs(x-xs)-sw*(1.-.35*tS),max(s0-y,y-s1));stemC=mix(vec3(.24,.13,.08),E_GLD*.88,.4);body=9.;
    fruit=length(rv-dir*(r0+rLen+.072))-.088+9.*(1.-step(abs(ri*stp),sh));
    extraC=mix(E_GLD*1.15,mix(work*1.15,E_LAP*1.6,.4*mod(abs(ri),2.)),.6);extra=fruit;}
#ifndef PHONE
  // Chased metal standing out from a recessed painted sky. Follow the
  // silhouettes, including the petals, fruit and crescent.
  float relief=1.-smoothstep(.014,.07,px);
  float edgeDist=min(min(min(body,stem),min(head,ray)),extra);
  col*=1.-.66*(1.-smoothstep(0.,.057,edgeDist))*relief;
  rayC*=mix(1.,.2+.63*rayCore+.46*max(0.,v/max(rayW,.003)),relief);
  vec2 face=clamp(bq/max(br,vec2(.08)),-1.,1.);
  float key=clamp(.58+.48*b3+.43*(face.y-face.x),.19,1.42);
  bodyC*=key*(.38+.68*smoothstep(0.,.036,-body));
  extraC*=.26+.81*smoothstep(0.,.038,-extra);
  headC*=.28+.87*smoothstep(0.,.048,-head);
#endif
  // ---- paint back to front: rays, the kind's parts, stem, body, head; a gilt-ink outline round every shape
  col=mix(col,rayC,smoothstep(px,-px,ray));
  col=mix(col,extraC,smoothstep(px,-px,extra)*SB(K3+K6+K7<.5));
  col=mix(col,stemC,smoothstep(px,-px,stem));
  col=mix(col,bodyC,smoothstep(px,-px,body));
  col=mix(col,extraC,smoothstep(px,-px,extra)*SB(K3+K6+K7>.5));
  col=mix(col,headC,smoothstep(px,-px,head));
  float dU=min(min(min(body,stem),min(head,ray)),extra);
  col=mix(col,mix(E_INK,E_GLD*.92,K2*.45+K5*.35+K0*.28+K4*.35),scAC(abs(dU),.0065,px)*.86);
  // ---- the jobs: the plate's own sigil drawing itself (in the flask it is the stage's; on the tree each fruit is a metal) and the creature
  {vec3 sp=vec3(scEP(k,vec4(-.42,0.,-.44,0.),vec4(.38,.40,0.,0.)),scEP(k,vec4(.68,-.18,-.74,.10),vec4(.66,-.20,.34,-.36)),scEP(k,vec4(.12,.15,.11,.24),vec4(.13,.14,.16,.09)));
   float code=floor(scU(uint(seed*9973.)+3u)*16.);
   code=mix(code,scEP(mod(st,4.),vec4(12.,1.,0.,7.),vec4(0.)),K1);code=mix(code,mix(13.,2.,step(.5,fract(seed*7.))),K3);
   float da=min(uSecAge,uP4.x),inF=SB(fruit<.02);
   sgP=mix((p-sp.xy)/sp.z,(rv-dir*(r0+rLen+.072))/.072,inF);sgPu=px/mix(sp.z,.072,inF);
   sgCode=mix(code,scEP(mod(ri+4.,7.),vec4(0.,1.,2.,3.),vec4(4.,14.,12.,0.)),inF);
   sgProg=clamp(da/2.5-inF*(ri+4.)*.12,0.,1.);sgInk=mix(E_GLD*1.28,vec3(1.,.98,.88),K1*SB(y<lvl)*.5);sgOn=1.;
   crP=(p-vec2(0.,.04))/.58;crPu=px/.58;crSeed=seed;crPh=gRk+.2*uMT;crOn=K4;crMul=1.;}
  // ---- the frame: faceted gems in a gold arch (the hats run a light round it), velvet spandrels with gold stars, a keystone, corner cabochons
  float inA=smoothstep(px,-px,arch);
  sgOn*=inA;crOn*=inA;
  float al=y+.9+ax*1.2*step(0.,ac.y);
  float segU=al*5.5,seg=floor(segU),fSeg=fract(segU)-.5;
  float sdHw=abs(mod(seg,8.)-gHw);sdHw=min(sdHw,8.-sdHw);
  float lit=exp(-sdHw*sdHw*1.35);
  vec3 stoneBase=mix(kP*1.55,mix(kS*.78,kR*.92,SB(mod(seg,4.)<.5)),mod(seg,2.)*.65);
  vec3 cell=stoneBase*(.72+.8*lit+.2*bass+.6*snF);
  cell=mix(cell,mix(E_INK,E_GLD*1.15,.65+.35*hi),smoothstep(.41,.48,abs(fSeg)));
  vec3 frm=mix(vec3(.020,.018,.065),kD*.55,.45)*(1.+.38*smoothstep(.55,0.,abs(x)-.45));
  frm=mix(frm,cell,scBox(arch,.032,.124,px));
  frm=mix(frm,E_GLD*(.95+.4*hi+.5*kick),max(scBox(arch,-.004,.032,px),scBox(arch,.124,.152,px)));
#ifndef PHONE
  float bevel=(arch-.078)/.046;
  float cut=max(abs(bevel),abs(fSeg)*2.);
  float facet=mix(1.13,.56-.31*sign(bevel)+.22*sign(fSeg),smoothstep(.46,.61,cut));
  frm*=mix(1.,facet,scBox(arch,.032,.124,px));
  col*=1.-.76*(1.-smoothstep(0.,.12,-arch));
#endif
  col=mix(frm,col,inA);
  vec2 frame=vec2(.982,1.075)-abs(p);
  float bLine=max(scAC(abs(min(frame.x,frame.y)),.014,px),scAC(abs(min(frame.x-.03,frame.y-.03)),.006,px)*.7);
  vec2 cbQ=abs(p)-vec2(.885,.975);float cbR=length(cbQ),cbOct=cbR;
  col=mix(col,E_GLD*(1.05+.4*hi),max(bLine,scAC(cbR,.070,px)));
  col=mix(col,kR*1.2*(.85+.6*snF+.4*hi),scAC(cbOct,.040,px));
  return col;
}


// one leaf: page id, page-local q, which form (0 by the library's rearrangement wave, 1 the new form A, 2 the old form B), the wave's edge
vec3 scLeaf(vec2 q,vec2 pid,uint ph,bool cen,int fm){
  float tr=uP5.x,dv=gWaveDist,act=SB(tr>0.)*SB(fm==0);
  float uB=mix(act*SB(dv>tr),SB(fm==2),SB(fm>0));
  float edge=act*(1.-smoothstep(0.,.05+1.5*gPx*gSc,abs(dv-tr)));
  scSetup(pid,ph,cen,mix(uM2[0][0],uM2[0][1],uB),mix(uM2[0][2],uM2[1][0],uB),uB>.5);
  vec2 plate=(q-vec2(0.,-.045))/.33;
  float px=max(gPx/.33,.0001),margin=min(1.-abs(plate.x),1.09-abs(plate.y));
  // v26: the left leaf of the great book and of most books in the library is an emblem plate (each book its own kind and seed)
  uint ih=scHH(uint(int(pid.x)+4096),uint(int(pid.y)+4096));float gbk=SB(gSc>4.9);
  float coverage=SB(!cen)*max(gbk,SB(scU(ih^0x3c6ef372u)<.72))*SB((int(pid.x)&1)==0)*smoothstep(0.,px*1.4,margin);
  vec3 col=vec3(0.);
  sgOn=0.;crOn=0.;gIniPl=0.;
  if(coverage<1.)col=scPage(q,pid);
  // the plate itself is drawn by scView, once, outside the leaf's branches (compile time)
  plP=plate;plPx=px;plK=mix(float(scH(ih)%18u),float(gPlate),gbk);plSeed=mix(scU(ih^7u),scU(gPg),gbk);plOn=coverage;
  plP=mix(plP,gIniQ,gIniPl);plPx=mix(plPx,gIniPx,gIniPl);plK=mix(plK,mod(float(gPlate)+1.+float(gIs%7u),8.),gIniPl);plSeed=mix(plSeed,scU(gPg^0x51u),gIniPl);plOn=max(plOn,gIniPl);
#if !SC_RICH
  plK=mod(plK,8.);plK=mix(plK,2.,SB(plK==4.));   // the base tier: the eight emblems (the old plates and the drollery plate are the Native tier's)   // the drollery plate is the Native tier's
#endif
  // The writing hand leaves a four-note pitch trace in the outer margin. Each
  // note has a staff position and connects in gold to the preceding note.
  if(cen && fm!=2 && gSc>4.9 && q.x>.427 && q.x<.491 && abs(q.y)<.53){
    vec2 qn=vec2((q.x-.427)/.064,(q.y+.53)/1.06*3.8-.40);
    int row=clamp(int(floor(qn.y)),0,2);
    vec4 marks=floor(vec4(uM1[0],uM1[1].x)/1048576.);
    float a=dot(marks,vec4(equal(ivec4(row),ivec4(0,1,2,3)))),b=dot(marks,vec4(equal(ivec4(row+1),ivec4(0,1,2,3))));
    vec2 qa=vec2(.15+.70*(a-1.)/14.,float(row)),qb=vec2(.15+.70*(b-1.)/14.,float(row+1));
    vec2 scale=vec2(1.,4.35),sz=qn*scale;
    float px=max(gPx/.064,.001);
    float track=scAC(abs(fract((qn.x-.15)/.35+.5)-.5),.035,px/.35);
    vec3 rail=mix(vec3(.11,.17,.29),kP*.5,.38);
    rail=mix(rail,vec3(.80,.68,.52),track*.58);
    float last=mod(floor(uM1[1].y/1048576.),4.);
    float join=scAC(scPlateBar(sz,qa*scale,qb*scale),.042,px)*SB(a>0.)*SB(b>0.)*SB(last!=float(row));
    rail=mix(rail,kG,join);
    float pa=length(sz-qa*scale),pb=length(sz-qb*scale);
    float dotA=scAC(pa,.16,px)*SB(a>0.),dotB=scAC(pb,.16,px)*SB(b>0.);
    rail=mix(rail,vec3(.95,.79,.50),max(dotA,dotB));
    rail=mix(rail,kR*(1.+.38*gNote),max(dotA*SB(last==float(row)),dotB*SB(last==float(row+1))));
    col=mix(col,rail,smoothstep(0.,px,min(qn.x,1.-qn.x))*.90);
  }
  return mix(col,kG*1.1,edge*.7);
}
// v28b: the seal is carved in stepped terraces that go down outward (a raised gold rim at the lip of each step, the procession's niche ring
// sunk, the ring of enamel cells raised): heights in units of about a tenth of a world unit
float scSealH(float r){
  vec4 a=vec4(4.70,6.28,7.15,8.40),b=vec4(4.81,6.49,7.26,8.60);
  vec4 rim=smoothstep(a-.04,a+.04,vec4(r))-smoothstep(b-.04,b+.04,vec4(r));
  float terr=-dot(smoothstep(b+.02,b+.26,vec4(r)),vec4(1.6));   // a sloped step down just outside each rim
  return dot(rim,vec4(1.))+terr-.9*(smoothstep(4.78,4.88,r)-smoothstep(6.22,6.32,r))+.55*(smoothstep(7.2,7.3,r)-smoothstep(8.34,8.44,r));
}
vec3 scLeather(vec2 w,int pal,float th0){
  // THE GREAT SEAL of the Work: DEEP VELVETY OBSIDIAN / MIDNIGHT ONYX & SMOKED-LAPIS MARBLE inlaid with razor-crisp 24k-gold astrolabe rings,
  // molten kintsugi veins breathing with bass, jewel-enamel sigil cells, gilded mythic relics, and serene expanding harmonic ripples.
  vec3 D=gD0,Gd=E_GLD;
  float r=max(length(w),1e-3),th=th0,pu=gPx,bass=gBassS,mid=gMidS,hi=gHighS;
  float da=min(uSecAge,uP4.x),flow=uP3.z,snF=gSnareE,kkE=gKickE,hh=max(hi,gHatE);
  // deep velvety obsidian & smoked-lapis marble floor (0.015–0.05 base) with molten kintsugi gold veins breathing warmly on sub/bass
  float mVein=abs(sin(w.x*.65+w.y*.45+1.6*sin(w.x*.41-w.y*.37)));
  float veinBreath=.5+.5*sin(r*.55-uTime*.85);
  vec3 c=D*.22+vec3(.014,.012,.034)+gP0*.03*smoothstep(.35,.0,mVein);
  // v28b: fine engraving over the whole seal: wavy concentric hairlines (a guilloche) and fine radial hairlines, dim gold, gone when too fine
  {float gq=abs(fract(r*7.+.22*sin(th*18.+r*1.3))-.5)/7.,rq=abs(fract(th/TAU*240.)-.5)*TAU/240.*r;
   float ef=1.-smoothstep(.012,.035,pu);
   c=mix(c,Gd*.3,scAC(gq,.0045,pu)*ef);c=mix(c,Gd*.18,scAC(rq,.0035,pu)*ef*SB(fract(r*.9)<.5));}
  c=mix(c,Gd*(.34+.68*bass*(.55+.45*veinBreath)+.42*hi),smoothstep(.016,.002,mVein)*.22);
  // sparkling celestial firmament of crisp gold points in the obsidian marble (smooth sinusoidal starlight on highs & hats)
  {vec2 sg=w*1.35,si=floor(sg);float sh=h21(si+7.);
   float tw=SB(fract(sh*11.+gHw*.125)<.35);   // a running share of the points glints a step a hat
   c=mix(c,mix(Gd,vec3(1.,.98,.88),.45*tw)*(.55+1.25*tw*hh),scAC(length(fract(sg)-.5-.32*(vec2(sh,fract(sh*5.))-.5)),.032+.064*tw*hh,pu*1.35)*SB(sh>.8)*(1.-smoothstep(.12,.3,pu*1.35)));}
  // razor-crisp concentric inlaid 24k-gold sacred astrolabe rings & radial compass rays beyond the seal
  // the rule lines between the rings, molten 24k gold breathing with bass & glinting cleanly on hats & snare
  float gl=exp(-scSq(fract(th/TAU*3.-gHw*.125)-.5)*28.)*hh;
  float rules=max(max(scBox(r,4.72,4.79,pu),scBox(r,6.3,6.37,pu)),max(max(scBox(r,6.42,6.47,pu),scBox(r,7.17,7.24,pu)),max(scBox(r,8.42,8.49,pu),scBox(r,8.54,8.58,pu))));
  // graduated compass ring: razor-crisp golden ticks shimmering smoothly on highs & hats
  c=mix(c,Gd*(.42+.95*hh+.52*snF),scAC(abs(fract(th/TAU*36.)-.5)*TAU/36.*r,.020,pu)*scBox(r,6.5,7.12,pu));
  // sigil ring: 42 deep jewel stained-glass enamel cells (dark beveled borders so gold sigils blaze on top)
  sgOn=0.;crOn=0.;
  float flp=0.;
  {float cu=th/TAU*24.+mod(gRot*.5,24.),ci=floor(cu),cid=mod(ci,24.),lx=(fract(cu)-.5)*TAU*7.85/24.,ly=r-7.85;
   float tc=(ci+.5-mod(gRot*.5,24.))/24.*TAU;flp=SB(dot(vec2(cos(tc),sin(tc)),gFw.xy)<0.);
   float ins=SB(r>7.24)*SB(r<8.42);
   float pk=mod(cid+uSection,3.),cellGlow=smoothstep(.60,.08,length(vec2(lx,ly)));
   vec3 en=mix(mix(E_LAP*.72,E_VER*.62,SB(pk==1.)),E_MAL*.70,SB(pk==2.));
   en=mix(en,(.5+.5*cos(TAU*(cid/24.*3.+.18*flow+vec3(0.,.33,.67))))*.50,smoothstep(.10,.68,mid)*.78);
   en=mix(en,mix(E_ROS,E_ORP,pk*.5)*.85,exp(-uP4.w*3.)*SB(uP4.w<1.5)*step(.5,fract(cid*.5+.25)));   // the snare flips every other cell's enamel
   float hiCell=.5+.5*sin(cid*2.3+gHw*.785398);
   en*=(.18+.30*cellGlow)*(.52+.40*bass+.40*hh*hiCell);   // v28b: darker, calmer enamel
   float kl=(.45+.55*SB(abs(mod(cid,3.)-mod(floor(gRk),3.))<.5))*exp(-uP3.w*3.5);   // the kick ignites the ring, a chase of every third cell hottest
   en=mix(en,mix(Gd*.92,E_VER*.85,.30),kl*.85);
   float box=max(abs(lx),abs(ly))-.5;
#ifndef PHONE
   en*=.32+.74*smoothstep(.035,.185,-box)+.36*(ly-lx);
   c*=1.-.58*scAC(box,.086,pu)*ins;
#endif
   vec3 cc=mix(c,en,scAC(box,0.,pu));
   cc=mix(cc,Gd*(.72+.68*kl+.52*gl+.55*snF),scBox(box,-.05,-.03,pu));   // a fine gold fillet
   c=mix(c,cc,ins);
   uint ch=scHH(uint(cid)+11u,uint(uSection)&1023u);
   sgP=vec2(lx,mix(ly,-ly,flp))/.4;sgPu=pu/.4;sgCode=float(ch%16u);sgProg=clamp(da*.9-fract(cid/24.+.25)*2.2,0.,1.);sgInk=mix(Gd*1.22,vec3(1.5,1.38,.98),kl);sgOn=ins*SB(box<-.05);}
  // the procession: 21 gilded mythic relics glide smoothly round the deep obsidian inner ring (zero kick-hopping!)
  {float cu=th/TAU*12.-mod(.045*uMT,12.),ci=floor(cu),cid=mod(ci,12.),lx=(fract(cu)-.5)*TAU*5.52/12.,ly=r-5.52;
   float tc=(ci+.5+mod(.045*uMT,12.))/12.*TAU,fp=SB(dot(vec2(cos(tc),sin(tc)),gFw.xy)<0.);
   float ins=SB(r>4.79)*SB(r<6.3);
   vec3 nicheBg=mix(mix(E_LAP,E_ROS,mod(cid,2.)),E_MAL,SB(mod(cid,3.)==0.))*(.07+.07*bass+.08*mid+.08*kkE)+vec3(.009,.009,.024);
   c=mix(c,nicheBg,ins*smoothstep(.64,.58,abs(ly)));
   c=mix(c,Gd*(.56+.42*hi+.42*snF),ins*scAC(abs(fract(cu+.5)-.5)*TAU*5.52/12.,.016,pu)*smoothstep(.66,.60,abs(ly)));
#if !SC_RICH
   {vec2 sq=vec2(lx,mix(ly,-ly,fp))/.72;float sp=.72/max(pu,1e-4);
    float sb=min((length(sq/vec2(.44,.32))-1.)*.32,length(sq-vec2(.52,0.))-.14);
    vec3 jSc=mix(vec3(.06,.52,.48),E_LAP*1.35,mod(cid,2.));
    c=mix(c,mix(jSc,Gd*1.15,max(scAC(abs(sq.y),.024,1./sp),SB(sq.x>.38))),scAC(sb,0.,1./sp)*ins);c=mix(c,E_INK,scAC(abs(sb),.020,1./sp)*ins);}
#endif
   crP=vec2(lx,mix(ly,-ly,fp))/.72;crPu=pu/.72;crSeed=fract(cid*.618+.13);crPh=gRk+cid*.5;crOn=ins;crMul=1.;}
  c=mix(c,Gd*(.60+.38*bass+.62*gl+.52*snF),rules);
  // sacred star polygon: razor-crisp inlaid 24k gold wire & crystalline star vertices gleaming on snare, bass & highs
  // (no loop: the point picks the two chords whose normals are nearest its own angle; every chord of a regular star is the same chord turned)
  {float N=5.+mod(uSection,4.),S=floor((N-1.)*.5),R=8.48,sec=TAU/N,a0=PI*.5+mod(gRot,2.*N)*PI/N,Rc=R*cos(S*PI/N),hl=R*sin(S*PI/N);
   float m0=floor((th-a0)/sec-S*.5),d=9.;
   {float cI=m0,ph=a0+(cI+S*.5)*sec,x=dot(w,vec2(cos(ph),sin(ph))),y=dot(w,vec2(-sin(ph),cos(ph))),pr=clamp(da*1.6-mod(cI,N)*.3,0.,1.);
    d=min(d,length(vec2(x-Rc,max(max(-hl-y,y+hl-2.*hl*pr),0.)))+9.*SB(pr<=0.));}
   {float cI=m0+1.,ph=a0+(cI+S*.5)*sec,x=dot(w,vec2(cos(ph),sin(ph))),y=dot(w,vec2(-sin(ph),cos(ph))),pr=clamp(da*1.6-mod(cI,N)*.3,0.,1.);
    d=min(d,length(vec2(x-Rc,max(max(-hl-y,y+hl-2.*hl*pr),0.)))+9.*SB(pr<=0.));}
   float va=a0+floor((th-a0)/sec+.5)*sec,dv=length(w-R*vec2(cos(va),sin(va)));
   d=min(d,abs(dv-.32));
   c=mix(c,E_INK,scAC(d,.085,pu)*.8);
   c=mix(c,Gd*min(.8+.3*bass+.7*exp(-uP3.w*4.)+.3*hi,1.45),scAC(d,.044,pu));
   c=mix(c,mix(E_VER*1.25,vec3(1.,.98,.86),smoothstep(.20,.05,dv))*(1.+.65*snF+.35*hi),scAC(dv,.20,pu));}
  // the kick: a thin gold ring runs out over the seal from the book with a second behind it; the snare: a ring of enamel light after it
  {float ka=uP3.w,kv=SB(ka<1.5)*exp(-ka*2.6);
   c=mix(c,Gd*1.35,scAC(abs(r-5.-ka*22.),.08+.06*kv,pu)*kv);
   float sa=uP4.w,sv=SB(sa<1.5)*exp(-sa*2.2),se=abs(r-4.5-sa*26.);
   c=mix(c,mix(E_VER*1.2,E_LAP*1.5,.5+.5*sin(th*7.)),scAC(se,.09,pu)*sv*.9);}
  // subtle dark obsidian-lacquer wedge sheen (velvety midnight obsidian!)
  {float wd=.5+.5*sin((th/TAU*24.+r*.06)*TAU),sw=.5+.5*cos(th-flow*.6);
   vec3 pea=.5+.5*cos(TAU*(r*.12+th/TAU*2.+vec3(0.,.33,.67)));
   c+=(pea*.08*mid*(.4+.6*sw)+mix(vec3(.14,.74,.96),Gd,.55)*.05*hh*step(.5,fract(th/TAU*12.+gHw*.125))+E_VER*.05*snF)*wd*SB(r>4.72);
   float cs=mod(uSection,4.);vec3 cst=mix(mix(E_LAP,E_MAL,SB(cs==1.)),mix(vec3(.30,.06,.54),E_VER,SB(cs==3.)),SB(cs>=2.));
   c+=cst*(.032+.032*bass)*(.30+.70*wd);}
  // v28b: light and shadow on the relief: rims and step edges catch the light on one side and fall dark on the other, each step casts a
  // shadow down onto the next, and each terrace lies a little deeper in shade than the one inside it
  {float h0=scSealH(r),gr=(scSealH(r+.04)-scSealH(r-.04))/.08;vec2 L2=normalize(vec2(-.5,.42)),u=w/r;
   float lit=clamp(-gr*dot(u,L2)*.14,-.7,.9)*(1.-smoothstep(.06,.18,pu));
   float sh=clamp((scSealH(length(w+L2*.45))-h0)*.9,0.,1.);
   c*=(1.+lit)*(1.-.6*sh)*max(1.+.085*min(h0,0.),.45);}
  return c;
}
// v23: beyond the two rings of open books the bowl is THE LIBRARY RECEDING IN TIERS: log-polar (conformal) tiers, each 1.21 times the last so
// the far tiers stay as legible as the near ones; a gilt-edged ledge, a bay of spines in deep jewel tones of the page's own palette, piers, an
// arch over each bay with a hanging lamp. Units: 1 = one spine's width. Music: the lamps light in a chase a step a kick round the tiers and glow
// with the bass; a glint runs along the spines' gilt bands a step a hat; presence lights the ledge gilt. Never the whole backdrop at once.
vec3 scShelf(float rr,float th,float uB,float dv){
  vec3 Lt=gD0,G=SC_GOLD,pV=gV0,pR=gR0,pP=gP0,pS=gS0;   // the great book's palette (fetched once a pixel)   // v27: each palette colour fetched once
  float k=SC_NS/TAU,u=th*k,v=log(max(rr/SC_RS,1e-4))*k,pu=max(gPx/max(rr,1e-4)*k,1e-4);
  float tier=floor(v/6.),f=v-tier*6.,bay=floor(u/9.),bx=(u-bay*9.)/4.5-1.,sp=floor(u),sx=fract(u)-.5;
  // upright all the way round: a bay whose outward (up-the-bowl) direction points back toward the camera is drawn the other way up, so its
  // arch always stands toward the top of the frame; the seam falls on a pier and the tier mouldings are symmetric
  float tc=(bay+.5)*9./k-PI,flp=SB(dot(vec2(cos(tc),sin(tc)),gFw.xy)<0.);f=mix(f,6.-f,flp);
  uint h=scHH(uint(int(sp)+5000),uint(int(tier)+300));
  float bass=gBassS,pres=gSnareE*.65+gMidS*.35,hi=gHighS,mid=gMidS;
  float sa=uP4.w,se=rr-SC_R0+3.-sa*30.,sn=smoothstep(0.,.03,sa)*exp(-se*se*.05)*exp(-sa*2.0)*SB(sa<1.8);   // smooth-attack crystalline snare wave
  // the spines: few and large, a flat jewel colour each (vellum, rubric, panel, second pigment), ink between them, two gilt bands that glint
  // in a chase on the hats; too small on screen they become one clean band with a gilt rule
  // v27: every spine carries a dark roundel with a gilt sigil; after a section begins they draw themselves round the bowl
  float spR=length(vec2(sx,f-2.55))-.36;
  {float rd=spR;
   sgP=vec2(sx,f-2.55)/.27;sgPu=pu/.27;sgCode=float((h>>5)%16u);sgProg=clamp(uSecAge*.7-scU(h^11u)*2.5,0.,1.);sgInk=G*1.1;sgOn=SB(rd<-.06)*SB(sp>=0.)*(1.-smoothstep(.12,.22,pu));
  }
  int ci=int(h%4u);
  float spCyl=.54+.56*cos(clamp(sx*2.5,-1.,1.)*1.5708);   // deeper 3D curved spine relief
  float hhS=max(hi,gHatE),snHit=gSnareE;
  float kaS=uP3.w,kkRing=scAC(abs(rr-6.5-kaS*18.),.12,gPx)*exp(-kaS*2.)*SB(kaS<1.9);   // graceful golden kick wave climbing the amphitheater tiers
  vec3 sc=mix(mix(pV*1.05+vec3(.025,.014,.055),pR*.68,SB(ci==1)),mix(pP*1.05,pS*.58,SB(ci==3)),SB(ci>=2))*(.38+.18*scU(h^7u))*spCyl*(1.+.65*hhS);
  float top=3.5+.8*scU(h^3u),gd=abs(mod(sp+tier*3.,8.)-gHw);gd=min(gd,8.-gd);
  float gk=.60+.30*pres+1.15*hhS+1.0*exp(-gd*gd*2.)*(.35+.70*min(1.5*hhS,1.))+.58*snHit;
  vec3 col=mix(sc,E_INK,scBox(abs(sx),.4,1.,pu));
  // 3 embossed 24k-gold binding bands + twinkling metallic spine rivets
  float bands=max(max(scBox(f,1.15,1.35,pu),scBox(f,top-.62,top-.42,pu)),scBox(f,1.88,2.02,pu)*.75);
  col=mix(col,G*.75*gk*spCyl,bands*(1.-scBox(abs(sx),.4,1.,pu)));
  // deeply recessed dark velvet shelf alcove above the spines with vertical depth occlusion
  float alcOcc=smoothstep(top,top+1.2,f);
  col=mix(col,(Lt*.14+vec3(.005,.004,.016))*(1.-.48*alcOcc),scBox(f,top,9.,pu));
  col=mix(col,mix(E_INK,G*(.72+.55*pres+.50*snHit),scBox(spR,-.06,0.,pu)),scAC(spR,0.,pu)*(1.-smoothstep(.12,.22,pu)));
#ifndef PHONE
  col*=.4+.71*scWire(2.35*sx);
#endif
  float fb=smoothstep(.2,.38,pu);
  col=mix(col,mix(pP*.32,G*.58*gk,scBox(f,2.2,2.5,pu)),fb*SB(f<4.4));
#if SC_RICH
  // sculpted recessed Gothic arch over the bay, its molten-gold rim flaring on mids, snare & highs
  float ay=4.6+.95*sqrt(max(1.-bx*bx/.81,0.));
  col=mix(col,mix(pP,vec3(.018,.014,.058),.68)*.48,scBox(f,ay,9.,pu));
  col=mix(col,G*(.58+.34*pres+1.05*mid+.88*snHit+.45*hhS),scBox(f,ay-.14,ay+.06,pu)*SB(abs(bx)<.9));
  col=mix(col,Lt*.36+vec3(.012,.010,.028),scBox(abs(bx)*4.5,4.05,5.,pu));
#endif
  // gilded gallery ledge & tier moulding carrying both kick shockwave & snare flash
  col=mix(col,Lt*.42+vec3(.012,.010,.026),scBox(f,-1.,.8,pu));
#if HD>=2
  col=mix(col,G*(.56+.34*pres+.52*hhS),scBox(f,.65,.81,pu));
#endif
  float md=scBox(min(f,6.-f),-1.,.34,pu);
#if HD>=2
  col=mix(col,mix(G*(.50+.34*pres+1.5*sn+.75*snHit),E_INK,scBox(min(f,6.-f),-1.,.06,pu)),md);
#else
  col=mix(col,G*(.50+.34*pres+1.5*sn+.75*snHit),md);
#endif
#ifndef PHONE
  col*=mix(1.,scWire((f-6.*step(3.,f))/.34),md);
#endif
  col+=mix(G,vec3(.55,.22,1.),.38)*kkRing*(.42+.38*bass);   // the kick's gold ring climbing the tiers
  col=mix(col,mix(E_VER,E_LAP*1.4,.5+.5*sin(th*9.))*1.3,scAC(abs(rr-6.-uP4.w*26.),.14,gPx)*exp(-uP4.w*2.2)*SB(uP4.w<1.5)*.85);   // the snare's enamel ring after it
  // hanging cathedral lantern: warm amber-gold candlelight breathing smoothly with bass & highs
  float ld=abs(mod(bay*3.+tier*5.,4.)-mod(gRk,4.));ld=min(ld,4.-ld);float on=smoothstep(.88,.30,ld);
  vec2 lq=vec2(bx*4.5,f-5.12);float lr=length(lq);
  col+=mix(E_ORP,G,.5)*(.03+.22*on+.1*bass+.1*sn)*exp(-lr*lr*1.8)*(1.-md);
  float lRad=.44+.16*bass;
  col=mix(col,mix(E_ORP*1.1,vec3(1.18,1.05,.78),smoothstep(lRad,.08,lr)*on)*(.45+.4*bass+.75*on+.3*snHit),scAC(lr,lRad,pu));   // the lamp: lit in a chase a step a kick
  // THE GRIMOIRES: gilded niches with warm interior lantern illumination and open lecterns
  float grim=SB(mod(bay+tier,3.)<.5);
  // THE ALCHEMIST'S JARS: in the other bays two glass jars stand on the ledge either side of the centre, and the liquid in each is the level
  // of one band of the music: the jars round the bowl are the spectrum, low on the left of each bay, high on the right; bubbles rise on the hats
#if HD>=1
  {float X=bx*4.5*mix(-1.,1.,flp),sd2=SB(X>0.),jx=abs(X)-2.8,jy=f-.85;
   float body=length(max(abs(vec2(jx,jy-1.05))-vec2(.5,.75),0.))-.3,jar=min(body,max(abs(jx)-.26,abs(jy-2.25)-.3));
   float fq=.04+.9*fract((bay*2.+sd2)/24.+tier*.13),sv=clamp(spec(fq),0.,1.),lev=.05+2.05*sv;
   float ja=scAC(jar,0.,pu)*(1.-grim)*(1.-smoothstep(.25,.4,pu)),inL=SB(jy<lev)*SB(body<0.);
   vec3 jc=mix(Lt*.16+vec3(.02,.03,.05),mix(mix(pS,pR,sd2),pP*1.3,SB(mod(bay+tier,2.)<.5))*(.9+1.5*sv),inL);
   jc*=1.+.5*hhS*inL*step(.7,fract(jy*3.-uMT*.8));   // light rises through the liquid on the hats
   jc=mix(jc,G*1.3,scAC(abs(jy-lev),.05,pu)*SB(body<0.));   // the meniscus
   jc=mix(jc,G*(.8+.4*hhS),scAC(abs(jar),.04,pu));   // the gilt rim and stopper
#ifndef PHONE
   jc*=.31+.84*sqrt(max(0.,1.-jx*jx*1.56));
   jc=mix(jc,mix(E_LAP,E_IVO,.45),scAC(abs(jx+.44),.043,pu)*smoothstep(.4,.9,jy)*SB(jy<1.92));
#endif
   col=mix(col,jc,ja);sgOn*=1.-ja;}
#endif
  if(grim>.5){
   float X=bx*4.5*mix(-1.,1.,flp),ay2=4.15+.62*sqrt(max(1.-X*X/8.4,0.)),nsd=max(abs(X)-2.9,max(.78-f,f-ay2));
   vec3 nb=mix(pP*.45,vec3(.03,.025,.09),.5)*(1.1-.35*smoothstep(0.,2.8,abs(X)))+E_ORP*(.06+.16*on+.08*bass)*exp(-dot(vec2(X,f-2.8),vec2(X,f-2.8))*.16);
   col=mix(col,nb,scAC(nsd,0.,pu));sgOn*=1.-SB(nsd<.16);
   col=mix(col,G*(.82+.38*pres+.95*on),scBox(nsd,0.,.17,pu));col=mix(col,pR*.92,scBox(nsd,-.20,-.10,pu));
   col=mix(col,E_INK,scBox(nsd,.17,.27,pu));
   col=mix(col,mix(G*.68,Lt*.65,.35),scBox(f,.78,1.02,pu)*SB(abs(X)<1.6));
   float Sb=2.22;vec2 bs=vec2(X,f-2.5)/Sb;
   gGrA=SB(nsd<0.);gGrQ=bs;gGrId=vec2(bay+13.*tier+5040.,77.);gGrSc=Sb*rr/k;gGrH=scHH(uint(int(bay)+6000),uint(int(tier)+600));
   col*=1.-.5*scAC(max(abs(bs.x)-1.12,abs(bs.y)-.75),0.,pu/Sb);}
  // SIGIL MEDALLIONS & GLYPH CARDS on each bay: serene levitation & smooth turn-wave flip (ZERO kick-squashing or snare-hopping!)
#if SC_RICH
  float isCard=SB(mod(bay+tier,2.)<.5);
  float tr=uP5.x,fq0=clamp((tr-dv)/3.2+.5,0.,1.)*SB(tr>0.),fq=fq0*fq0*fq0*(fq0*(fq0*6.-15.)+10.);
  float fc=max(abs(cos(PI*fq)),.04);
  float floatY=.07*sin(uTime*1.05+bay*.9+tier*1.7)*(1.+.45*bass);
  vec2 cq=vec2(bx*4.5*mix(-1.,1.,flp)/fc,f-2.62-floatY);
  float cp=uP3.x*.12+tier*1.7-bay,ps=floor(cp/12.),loc=cp-ps*12.;
  uint hc=scHH(uint(int(bay)+5000),uint(int(tier)+300));
  float hd2=abs(mod(bay+tier*3.,8.)-gHw);hd2=min(hd2,8.-hd2);
  if(isCard*(1.-grim)>.5){
   float xh=1.32,X=cq.x;float csd=max(abs(cq.x)-1.3,abs(cq.y)-1.8)*mix(1.,fc,SB(abs(cq.x)-1.3>abs(cq.y)-1.8));
   col*=1.-.6*scBox(csd,0.,.22,pu);   // its shadow on the spines beside it
   gCardOn=SB(csd<.5*pu);cQ=cq;cPx=pu;cSuit=float(hc%4u);
   cGw=1.3;cG=vec2(X/xh+cGw*.5,cq.y/xh+.45);cFl=.5+.5*fc;cId=scId(scHH(hc,uint(int(ps)+4096)));cPu=pu/xh;cLt=smoothstep(1.2,2.5,xh/pu);
   cPr=clamp(loc,0.,1.);cOa=1.-smoothstep(11.4,11.9,loc);cWet=exp(-max(loc-1.,0.)*1.2);cPen=SB(loc<1.);
   cLamp=on;cSn=sn;cHat=exp(-hd2*hd2*2.)*min(1.5*hi,1.);
   gCardA=clamp(.5-csd/pu,0.,1.);}
  if((1.-isCard)*(1.-grim)>.5){
   float md2=(length(cq)-1.3)*mix(1.,fc,SB(abs(cq.x)>abs(cq.y)));
   col*=1.-.55*scBox(md2,0.,.25,pu);   // its shadow on the spines beside it
   float suit=float(hc%4u);
   vec3 S=mix(mix(pP,pR,SB(suit==1.)),mix(pS,E_LAP,SB(suit==3.)),SB(suit>=2.));
   S*=min(1.,.2/max(dot(S,vec3(.2126,.7152,.0722)),.01))*(1.+.7*exp(-hd2*hd2*2.)*min(1.5*hi,1.)+.4*exp(-max(loc-1.,0.)*1.2));
   float inM=scAC(md2,0.,pu);
   vec3 mc=mix(S*(1.25-.5*smoothstep(.2,1.2,length(cq))),G*min(.5+.6*on+.6*sn+.3*pres,1.1),scBox(md2,-.2,0.,pu));
   col=mix(col,mc,inM);
   sgP=cq/1.05;sgPu=pu/1.05;sgCode=float(scHH(hc,uint(int(ps)+4096))%16u);sgProg=clamp(loc,0.,1.)*(1.-smoothstep(11.4,11.9,loc));sgInk=G*1.1;sgOn=inM*SB(md2<-.2);crOn=0.;}
#endif
  return col;
}
// the leaf the page code draws for this pixel (set by scLib, or by the turning leaf)
vec2 lQ,lId;uint lH;bool lCen;float lMul,lPx,lOn,gDist,gFrB;int lFm;
// the library floor round the great book (and the great book's own top, gb = 1): open books in rings, in a grid or along a spiral (the dance mode
// of the form on this side of the rearrangement wave), every one dancing on the kick
vec3 scLib(vec2 w,float gb){
  gW=w;sgOn=0.;crOn=0.;plOn=0.;gCardOn=0.;gCardA=0.;gGrA=0.;
  int pal0=int(uint(uM2[0][0])>>6&15u);
  float tr=uP5.x,rr=length(w),dv=rr-SC_R0+.6*scNoise(w*.5),uB=SB(tr>0.)*SB(dv>tr);
  gWaveDist=dv;gMode=int((uint(mix(uM2[0][0],uM2[0][1],uB))>>12)&3u);
  float M0=SB(gMode==0),M1=SB(gMode==1),M2=SB(gMode==2),isR=1.-M1;
  // the grid, great books in the place of four
  vec2 bp=vec2(2.24,1.58)*SC_LB,Bi=floor((w-bp*.5)/(2.*bp)+.5),ci=floor(w/bp+.5);
  uint Bh=scHH(uint(int(Bi.x)+4057),uint(int(Bi.y)+4057));
  float big=SB((Bh%100u)<34u)*M1;
  vec2 gcen=mix(ci*bp,Bi*2.*bp+bp*.5,big),gcell=mix(ci,Bi*2.+.5,big);
  uint ghS=scHH(uint(int(ci.x)+2048),uint(int(ci.y)+2048)),gh=ghS^((ghS^Bh)*uint(big>.5));
  float gok=SB(length(gcen)>9.7+1.5*big);   // v26: the seal round the great book stays clear
  // rings round the great book (alternate rings turn the other way, a step a kick), or one spiral arm flowing out from under it
  float th=scAngle(w.y,w.x)+PI,sr=(rr-mix(SC_R0,2.,M2))/SC_RW,k=floor(sr-M2*th/TAU),phi=th+TAU*k;
  float rcR=SC_R0+(k+.5)*SC_RW,rcS=2.+SC_RW*(phi/TAU+.5),nk=max(floor(TAU*rcR/SC_BW),1.);
  float dir=mix(1.,-1.,mod(k,2.))*mix(1.,.5,SB(k>2.));
  float a=mix(th/TAU*nk+gRot*dir,((2.+.5*SC_RW)*phi+SC_RW*phi*phi/(2.*TAU))/SC_BW-gRot*.5,M2),cl=floor(a+.5);
  vec2 rsw=vec2((a-cl)*mix(TAU*rcR/nk,SC_BW,M2),rr-mix(rcR,rcS,M2));
  float rid=mix(mod(cl,nk),cl,M2);
  uint rh=scHH(uint(int(rid)+9000),uint(int(k*(1.-M2))+77));
  vec2 cellv=mix(gcell,vec2(rid,k),isR),bid=mix(mix(ci,Bi*2.+vec2(900.,0.),big),vec2(rid+2000.*M2,k+300.),isR);
  uint bh=gh^((gh^rh)*uint(isR>.5));
  float okB=mix(gok,SB(k>=0.)*mix(1.,SB(rcS>9.6),M2),isR)*(1.-gb)*SB(scU(bh^0x5eedu)<.5);   // v28b: half the books (calmer floor)
  big*=1.-gb;
  gBig=big>.5||gb>.5;
  float ang=(scU(bh)-.5)*.07,zs=mix(.95+.08*scU(bh^9u),2.,big);
  vec2 sw=mix(w-gcen,rsw,isR);
  zs*=SC_LB;
  vec2 s=mix(rot(ang)*sw/zs,w/SC_GS,gb);
  float sc=mix(zs,SC_GS,gb);
  bid=mix(bid,vec2(7000.,0.),gb);
  // v23: beyond the two rings of open books, the tiers of the library; v27: a grimoire in a niche of the tiers is one of the books
  float shelf=SB(rr>SC_RS)*(1.-gb);vec3 shc=vec3(0.);
  if(shelf>.5)shc=scShelf(rr,th,uB,dv);
  float gr=shelf*gGrA;okB*=1.-shelf;
  s=mix(s,gGrQ,gr);sc=mix(sc,gGrSc,gr);bid=mix(bid,gGrId,gr);bh^=(bh^gGrH)*uint(gr>.5);okB=max(okB,gr);
  vec2 cd=abs(s)-vec2(1.085,.715);float csd=mix(1.,max(cd.x,cd.y),max(okB,gb));
  lCen=false;lOn=0.;lMul=1.;lPx=gPx/sc;lQ=vec2(0.);lId=vec2(0.);lH=0u;lFm=0;gSc=mix(sc,min(sc,4.8),gr);
  vec3 col=vec3(0.);
  if(csd<0.){
    float side=SB(s.x>=0.);vec2 q=s-vec2(mix(-.535,.535,side),0.);
    // the small books' leaves turn on the kicks in a chase round the ring (one book in eight a kick): the right leaf sweeps over to the left
    float ch=uP4.z*4.-floor(scU(bh^33u)*8.),m=floor(ch/8.),tp=clamp(ch-8.*m,0.,1.)*(1.-gb);
    float ta=PI*smoothstep(0.,1.,tp),ca=cos(ta),ux=s.x/mix(ca,.02,SB(abs(ca)<.02)),lf=1.+.05*sin(ta)*clamp(ux,0.,1.);
    float onT=SB(tp>0.)*SB(tp<1.)*SB(ux>.035)*SB(ux<1.035)*SB(abs(s.y)<.68*lf),fr=SB(ca>0.);
    float spr=mix(m-(1.-side)*SB(tp<1.),mix(m,m-1.,fr),onT)*(1.-gb);
    q=mix(q,vec2(mix(.535-ux,ux-.535,fr),s.y/lf),onT);side=mix(side,fr,onT);
    vec2 pq=abs(q)-vec2(.5,.68);float psd=max(pq.x,pq.y),px=gPx/sc;
    int pl=int(mix(float(scH(bh^77u)%10u),float(pal0),gb));
    vec3 L=scDesk(pl),Gb=SC_GOLD;
    // a leaf; the gutter: the leaves curve down into the spine
    lQ=q;lId=vec2(bid.x*2.+side,bid.y+1000.*mod(spr,64.));lH=scHH(uint(int(lId.x)+4096),uint(int(lId.y)+4096));lCen=gb*side>.5;
    lFm=int(mix(0.,mix(mix(1.,2.,gTurnR*(1.-side)),mix(1.,2.,gFrX),gFrB),gb));
    lMul=(.8+.2*smoothstep(.035,.11,abs(s.x)))*mix(.8,1.,gb)*mix(1.,.55+.45*abs(ca),onT);lOn=SB(psd<0.);
    if(psd>=0.&&abs(s.x)<.035){
      // ornate dark-obsidian ribbed leather binding with 7 raised embossed 24k-gold spine bands & glowing runic rivets
      float cyl=.38+.72*cos(clamp(s.x/.035,-1.,1.)*1.5708);
      float u=s.y*5.2,st=fract(u);
      float band=smoothstep(.16,.07,abs(st-.5)),shdB=smoothstep(.26,.14,st-.5)*SB(st>.5);
      vec3 leath=mix(L*.75,scPanel(pl)*.34,.42)*cyl*(1.-.45*shdB);
      float snSp=gSnareE,hiSp=gHighS,bsSp=gBassS;
      vec3 goldRib=E_GLD*(.78+.48*cyl+.38*bsSp+.42*hiSp+.52*snSp);
#ifndef PHONE
      goldRib*=scWire(s.x/.035)*(1.06-.64*smoothstep(.065,.16,abs(st-.5)));
      leath*=.45+.64*cyl;
      // Domed studs at each sewing station and a recessed groove either
      // side, wide enough to survive the camera's low sweep along the hinge.
      vec2 nail=vec2((abs(s.x)/.035-.64)*2.36,(st-.5)*6.3);
      float pin=abs(nail.x)+abs(nail.y);
      goldRib=mix(goldRib,E_INK,scAC(pin,.63,px*29.));
      goldRib=mix(goldRib,gS0*(1.2+.7*sign(nail.y-nail.x)+.45*hiSp),scAC(pin,.39,px*29.));
#endif
      col=mix(leath,goldRib,band);
      // subtle glowing golden/ruby runic rivet centered in each leather spine panel
      float rivD=length(vec2(s.x/.014,(fract(u+.5)-.5)*3.4));
      col=mix(col,mix(E_GLD*1.25,scRubric(pl)*1.3,.35)*(.85+.58*snSp+.38*gKickE+.28*bsSp),scAC(rivD,.45,px*18.));
      col=mix(col,E_GLD*(.65+.28*bsSp),scAC(abs(abs(s.x)-.030),.0028,px));
    }
    if(psd>=0.&&abs(s.x)>=.035){
      // the boards and the edges of the page block
      float csd2=max(cd.x,cd.y);
      col=L*(1.25+.45*scNoise(s*9.))*(1.-.3*smoothstep(-.02,0.,csd2));
      col=mix(col,Gb*.85,max(scBox(csd2,-.022,-.017,px),scBox(csd2,-.012,-.010,px)));
      float blk=step(abs(s.x),1.05)*step(abs(s.y),.69);
      col=mix(col,Gb*(.44+.28*gHighS+.22*gBassS+.20*step(.5,fract(max(pq.x,pq.y)/.0035))),blk);   // the gilt edges of the page block, leaf by leaf
    }
  }
  if(csd>=0.&&shelf<.5){
    // between the books: loose leaves at another angle, in their shadow
    float shade=mix(.34,1.,smoothstep(0.,.18*sc,csd*sc));   // v28: a deeper contact shadow: the books lie ON the seal
    gBig=false;
    lQ=vec2(0.);lId=vec2(5000.,0.);lH=0u;lMul=.92*shade;lOn=0.;lPx=gPx/SC_LB;gSc=SC_LB;   // v23: no loose leaves between the books (they tiled the floor in confetti)
    col=scLeather(w,pal0,th-PI)*shade;   // v27: the angle scLib already has (compile time)
  }
  // v23: beyond the two rings of open books, the tiers of the library
  // v25: on a glyph card the page code draws the card (lCen: the great book's script and palette; q off the page: no page regions)
  if(shelf*SB(csd>=0.)>.5){col=shc;lOn=0.;
#if SC_RICH
   if(gCardA>0.){lOn=gCardA;lCen=true;lQ=vec2(3.);lMul=cFl;lFm=0;lPx=gPx;}
#endif
  }
  return col;
}
// ---------------- v28 (5 Dec): THE AIR OVER THE CODEX. Loose leaves of script drift round the book on slow currents at two heights, and lines
// of gold letters flow round it in the air below them: things at several distances, each casting its shadow on the seal, the books and the
// great page. Everything here glides on its own slow clocks; the music only breathes through it (no hits).
// a letter of the drifting script: a stem and up to four more strokes picked by a hash (a bowl open on one side, a bar, a diagonal, a dot)
float scGL(vec2 p,float h){
  vec4 b=step(.5,fract(h*vec4(3.13,5.71,7.37,11.93)));
  float x0=mix(-.2,.2,fract(h*13.7)),yb=mix(-.12,.12,b.z),sd=mix(-1.,1.,b.w);
  // Project onto all three strokes together. The stem has two possible
  // lengths, the bar and slash have fixed lengths. Compare squared distances
  // before taking a single root. This small hand appears at six call sites.
  vec3 dx=vec3(.1*sd*b.y,.5,.48*sd),dy=vec3(.72,.1*sd,.64);
  vec3 x=p.x+vec3(-x0,.25,.24*sd),y=p.y+vec3(.36,2.*yb,.34);
  vec3 il=vec3(mix(1./.5184,1./.5284,b.y),1./.26,1./.64);
  vec3 u=clamp((x*dx+y*dy)*il,0.,1.);
  x-=u*dx;y-=u*dy;
  vec3 ds=x*x+y*y;
  ds.yz+=81.*(1.-b.yz)*vec2(b.x,1.-b.x);
  float d=sqrt(min(ds.x,min(ds.y,ds.z)));
  d=min(d,max(abs(length(p-vec2(-.4*x0,yb))-.19),(p.x+.4*x0)*sd-.06)+9.*(1.-b.x));
  d=min(d,length(p-vec2(x0+.2,.44))-.04+9.*SB(fract(h*17.3)>.35));
  return d;
}
// the drifting leaves of layer li on their plane: polar rings that turn slowly (alternate layers the other way), one leaf in a few cells,
// each tilted and fluttering (its width breathes as if it turned in the air). Returns the coverage; i = leaf coords (xy), hash, flutter
float scLeafAt(vec2 at,float li,float pu,vec3 ray,out float dt,out vec4 i){
  dt=0.;
  float r=length(at),dir=mix(1.,-1.,mod(li,2.)),th=scAngle(at.y,at.x)-mod(.03*uTime+.006*uMT,TAU*50.)*(1.+.4*li)*dir;
  float kr=floor((r-3.)/4.2),rc=3.+(kr+.5)*4.2,n=max(floor(TAU*rc/4.4),3.),cu=th/TAU*n,cid=mod(floor(cu),n);
  float h=h21(vec2(cid,kr+17.*li)+3.7),h2=fract(h*61.3),h3=fract(h*23.9);
  float coverage=0.;
  i=vec4(0.);
  if(h<mix(0.,.66,smoothstep(5.5,8.,r))*(1.-.75*gFarK)&&kr>=0.&&kr<7.){
  vec2 lq=vec2((fract(cu)-.5)*TAU*rc/n,r-rc)-(vec2(h2,h3)-.5)*vec2(1.3,1.1);
  float fl=cos(.65*sin(.5*uTime+h*40.)),a=(h3-.5)*1.8+.25*sin(.21*uTime+h*30.);
  vec2 q=rot(a)*lq;
#ifndef PHONE
  // Intersect each leaf's tilted tangent plane. The shadow ray uses precisely
  // the same tilt as the view ray. Ease back to flat at grazing incidence.
  vec2 radial=at/max(r,.001);
  vec2 vel=rot(a)*vec2(dot(ray.xy,vec2(-radial.y,radial.x)),dot(ray.xy,radial));
  float pitch=.32*sin(.5*uTime+h*40.)*smoothstep(.29,.63,abs(ray.z));
  dt=clamp(q.x*pitch/(mix(-1.,1.,step(0.,ray.z))*max(abs(ray.z)-sign(ray.z)*pitch*vel.x,.14)),-.77,.77);
  q+=vel*dt;
  fl=1.-.48*pitch*pitch;
#endif
  q.x/=max(abs(fl),.25);
  vec2 hs=vec2(.95,1.28)*(.8+.4*fract(h*7.1));
  float sd=max(abs(q.x)-hs.x,abs(q.y)-hs.y);
  i=vec4(q/hs,h,fl);
  coverage=clamp(.5-sd/pu,0.,1.);
  }
  return coverage;
}
// a line of gold letters flowing round the book in the air: rows on circles, present in some rows only (new rows each section), the words
// sliding along the row with the motion clock. Returns the letter's distance in letter units (9 = none); c = word start, row hash
float scStreamAt(vec2 at,out vec2 c){
  float r=length(at),j=floor((r-7.9)/1.3),rc=7.9+(j+.5)*1.3,hj=h21(vec2(j,mod(uSection,64.))+1.3);
  float row=SB(j>=0.)*SB(j<4.)*SB(hj<.7-.45*gFarK),dir=mix(1.,-1.,mod(j,2.));
  float s=(scAngle(at.y,at.x)+PI)*rc+mod(.22*uMT+.06*uTime,3600.)*dir*(1.+.25*j),cell=floor(s/.52);
  vec2 g=vec2((fract(s/.52)-.5)*.52,(r-rc))/.52;
  float hw=h21(vec2(floor(cell/6.),j)+9.1),inW=SB(mod(cell,6.)<4.+2.*SB(hw>.5))*SB(abs(g.y)<.6);
  c=vec2(SB(mod(cell,6.)<.5),hj);
  return mix(9.,scGL(g/.95,h21(vec2(cell,j))),row*inW);
}
// the turning leaf of the great book: stately, strictly one-directional arched turn using silky quintic ease across three vellum panels
// with seamless spine-hinge transfer (zero reversal, zero stall, zero landing snap!). Returns (distance, along the leaf, y, -1 front / +1 back)
vec4 scTurnHit(vec3 ro,vec3 rd,out vec3 normal){
  vec3 widths=vec3(.30,.35,.35)*SC_GS;
  float gt=clamp(gTurn,0.,1.);
  vec3 tP=pow(vec3(max(gt,1e-5)),vec3(1.16,1.0,0.86))*step(1e-5,gt);
  vec3 th=PI*tP*tP*tP*(tP*(tP*6.-15.)+10.);
  vec3 c=cos(th),s=sin(th);
  vec3 x=.035*SC_GS*c.x+vec3(0.,c.x*widths.x,dot(c.xy,widths.xy));
  vec3 z=SC_TH*SC_GS+vec3(0.,s.x*widths.x,dot(s.xy,widths.xy));
  vec3 dn=c*rd.z-s*rd.x;
  dn=mix(dn,vec3(1e-6),lessThan(abs(dn),vec3(1e-6)));
  vec3 t=((z-ro.z)*c-(x-ro.x)*s)/dn;
  vec3 u=(ro.x+rd.x*t-x)*c+(ro.z+rd.z*t-z)*s;
  vec3 y=ro.y+rd.y*t;
  vec3 hit=vec3(greaterThan(t,vec3(.01)))*step(0.,u)*step(u,widths)*step(abs(y),vec3(.68*SC_GS))*SB(gTurn>0.);
  vec3 d=SCX(vec3(1e9),t,hit);
  vec3 nearest=vec3(SB(d.x<=min(d.y,d.z)),SB(d.y<d.x)*SB(d.y<=d.z),SB(d.z<min(d.x,d.y)));
  normal=vec3(-dot(s,nearest),0.,dot(c,nearest));
  return vec4(dot(d,nearest),dot(u+vec3(0.,widths.x,widths.x+widths.y),nearest),dot(y,nearest),dot(sign(dn),nearest));
}
// the page flying apart (a real drop): fragments of the old opening, two glyph cells by a line, rise on two planes over the great book, spread out
// from the written leaf, spin and shrink away; under tension they lift a little first. Returns (distance, place on the opening (s units), hit)
vec4 scFrag1(vec3 ro,vec3 rd,float H,float S,float par){
  float t=(SC_TH*SC_GS+H*SC_GS-ro.z)/rd.z;
  vec2 s=(ro.xy+rd.xy*t)/SC_GS,c0=vec2(.3,.05),s0=c0+(s-c0)/S,TS=vec2(.068,.076),ti=floor(s0/TS),tc=(ti+.5)*TS;
  uint th=scHH(uint(int(ti.x)+700),uint(int(ti.y)+700));
  vec2 lc=rot((scU(th)-.5)*gFrA)*(s-(c0+(tc-c0)*S));float sz=.5*gFrZ*(.75+.4*scU(th^5u));
  float ok=SB(t>.01)*SB(abs(lc.x)<TS.x*sz)*SB(abs(lc.y)<TS.y*sz)*SB(abs(tc.x)<1.035)*SB(abs(tc.x)>.035)*SB(abs(tc.y)<.68)*max(SB(par<0.),SB(mod(ti.x+ti.y,2.)==par));
  // A broken opening leaves room to see the moth and the book birds.
  ok*=step(.43*gFrX,scU(th^41u));
  return vec4(SCX(1e9,t,ok),tc+lc,ok);
}
vec4 scFragHit(vec3 ro,vec3 rd){
#if SC_RICH
  vec4 a=scFrag1(ro,rd,gFrH,gFrS,-1.);
  return SCX(vec4(1e9,0.,0.,0.),a,SB(gFrH>.002));
#else
  return vec4(1e9,0.,0.,0.);
#endif
}
#define SC_NDL (2+SC_RICH)
#define SC_NR 3   // 8 Dec: the hoops of the armillary
#define SC_NN (1+SC_RICH)   // 9 Dec: planes of the near layer
#if SC_QUILL
// the main hand's nib on the right leaf (leaf units, centre of the leaf = 0): line l, cell ce of its C cells, filler fl (-1 = writing)
vec2 scPenAt(float lay,float l,float ce,float fl){
  float L0=SB(lay<.5),L1=SB(abs(lay-1.)<.5),L2=SB(abs(lay-2.)<.5),L3=SB(lay>2.5);
  float C=L0*(19.-9.*SB(l<5.))+L1*(9.-5.*SB(l<3.))+L2*mix(19.,13.+7.*floor(l*.5),SB(l<6.))+L3*19.;
  float f=clamp(ce/max(C,1.),0.,1.);f=mix(f,1.,smoothstep(0.,1.,max(fl,0.)));
  float y0=.38-.0602;
  vec2 p0=vec2(mix(-.33+.66*f,-.03+.36*f,SB(l<5.)),y0-l*.076);
  vec2 p1=vec2(mix(.015+.315*f,mix(-.33+.315*f,-.17+.155*f,SB(l<3.)),SB(l<12.)),y0-mod(l,12.)*.076);
  float rb=.1438+.076*floor(l*.5),th=mix(PI*(1.-f),-PI*f,mod(l,2.));
  vec2 p2=mix(vec2(-.33+.66*f,-.335-.0602-(l-6.)*.076),vec2(rb*cos(th),.03+rb*sin(th)),SB(l<6.));
  vec2 p3=vec2(-.33+.66*f,y0-mix(l+7.,l,SB(l<2.))*.076);
  return p0*L0+p1*L1+p2*L2+p3*L3;
}
// ---------------- the quill of the main hand, as tall as a mast over the great book: its nib stands on the letter being written, it rocks with every
// letter, races along the line on the beat and swoops back at the line's end; it lifts away when the leaf turns or the page flies apart.
// A billboard round its own axis (gQT the nib, gQA the axis, gQL its length). Returns premultiplied colour and coverage; tq = distance along the ray
vec3 gQT,gQA;float gQL;
vec4 scQuill(vec3 ro,vec3 rd,int pal,out float tq){
  vec3 n=normalize(gFw-gQA*dot(gFw,gQA)),b=cross(gQA,n);
  float dn=dot(rd,n);dn=mix(dn,-1e-5,SB(abs(dn)<1e-5));
  tq=dot(gQT-ro,n)/dn;
  vec3 P=ro+rd*tq-gQT,qD=gD0,qR=gR0,qP=gP0,qS=gS0,qG=SC_GOLD;
  float u=dot(P,gQA)/gQL,v=dot(P,b)/gQL,pu=max(tq,.01)/(uRes.y*SC_F*gQL);
  vec4 result=vec4(0.);
  if(u>0.&&u<1.&&abs(v)<.25){
  float style=float((uint(uM2[0][0])>>3)&3u);
  v-=(.028+.012*style)*u*u*sin(2.1*u+.46*style);
  float av=abs(v),vn=clamp((u-.24)/.76,0.,1.);
  float wv=.135*pow(max(sin(PI*pow(vn,.62)),0.),.7)*mix(1.,.7,SB(v<0.));
  float quillSide=SB(v>0.),notch=abs(fract(vn*(5.+style)+.31*quillSide)-.5);
  wv*=1.-(.095+.12*quillSide)*(1.-smoothstep(.018,.25,notch))*smoothstep(.08,.29,vn);
  float inU=SB(u>0.)*SB(u<1.),inV=SB(u>.24)*inU,aV=scAC(av,wv,pu)*inV,aO=scAC(av,wv+.009,pu)*inV;
  float hs=max(.016*(1.-.55*u)*min(u/.07,1.),1e-4),aS=scAC(av,hs,pu)*inU,aSo=scAC(av,hs+.006,pu)*inU;
  // barbs (fine slanted lines), chevron bands of two pigments, a gilt rim, a peacock eye near the top
  float bb=abs(fract(u*52.-av*40.)-.5)*2.,bv=smoothstep(1.2,3.,1./(52.*pu));
  vec3 c=mix(qS,qP,smoothstep(.42,.58,abs(fract(u*3.4-av*3.+gHw*.5)-.5)*2.))*(.66+.44*mix(.5,bb,bv));
  // Hollow vanes catch light along the rachis and turn away at their tips.
  // Broad opposing rows of enamel facets stay legible from the gallery.
  float across=clamp(av/max(wv,.0001),0.,1.);
  float barb=fract(vn*(7.+style)-across*.86+quillSide*.28);
  float wells=scAC(abs(barb-.55),.19,pu*12.)*smoothstep(.23,.48,across)*(1.-smoothstep(.77,.97,across));
  c*=.76+.44*(1.-across)+.10*quillSide;
  c=mix(c,mix(vec3(.12,.28,.57),qR,.34),wells*.89);
  float scratch=scAC(abs(barb-.33),.045,pu*12.)*smoothstep(.17,.49,across);
  c=mix(c,vec3(.93,.82,.61),scratch*.91);
  c=mix(c,qG*.95,scAC(abs(av-wv),.0055,pu));
  // A melodic note travels from the throat of the quill to its pitch along the vane.
  float noteBar=scAC(abs(u-(.32+.59*gPitch)-.29*av),.048,pu)*gNote;
  c=mix(c,mix(qG,qR,.25),.78*noteBar);
  vec2 e=vec2((u-.78)/.085,v/.05);float er=length(e),pe=pu/.05;
  c=mix(c,qG,scAC(er,1.,pe));c=mix(c,qR,scAC(er,.78,pe));c=mix(c,qD*.3,scAC(er,.5,pe));c=mix(c,qG,scAC(er,.2,pe));
  vec3 K=qD*.16,col=mix(K,c,aV/max(aO,1e-4));
  col=mix(col,K,aSo*(1.-aS));
  col=mix(col,qG*(.7+.5*(1.-clamp(av/hs,0.,1.)))*mix(1.,.35,scAC(av,.0018,pu)*SB(u<.06)),aS);
  float collar=scAC(abs(u-.235),.019,pu)*aSo,tool=scAC(abs(u-.214),.004,pu)*aSo;
  col=mix(col,mix(qR,vec3(.61,.28,.19),.50),collar);
  col=mix(col,vec3(.95,.85,.63),tool);
#ifndef PHONE
  col*=mix(.62+.42*(1.-across)+.28*quillSide,scWire(v/hs),aSo);
#endif
  float a=max(aO,aSo)*SB(tq>.01);
  result=vec4(col*a,a);
  }
  return result;
}
#endif
// one ray: the great book's block (its top, its gilt sides), the turning leaf, or the library floor; the page code runs once for whatever is hit
float gLeafA;
// 8 Dec: how far the great book's leaves lie below the top of the block at s (book units from the gutter): the gutter dip and the fore-edge fall
// 8 Dec: hoop fi of the armillary: radius, half width of its face, where it opens (cos of the angle from its lowest point), its axis, the two
// directions in its plane (e2 points to its lowest point), its centre
void scHoop(float fi,out float R,out float hw,out float cg,out vec3 n,out vec3 e1,out vec3 e2,out vec3 C){
  // 9 Dec: wider apart and steeper: the first (8.7) rises over the book on one side while the second (10.75) rises on the other, so one
  // always arches in front of the book and one behind it; the third lies wide and low. The bass spreads them and tilts them up
  float f2=SB(fi>1.5);
  R=mix(8.6,10.9,fi)*(1.-f2)+12.8*f2;R*=1.+.08*gBassS;float tl=mix(1.,.5,fi)*(1.-f2)+.3*f2+.12*gBassS+.05*sin(.04*uTime+fi*2.3);
  float pr=mix(fi*PI+.011*uMT,2.1-.017*uMT,f2);
  n=vec3(sin(tl)*cos(pr),sin(tl)*sin(pr),cos(tl));e1=vec3(sin(pr),-cos(pr),0.);e2=cross(n,e1);C=vec3(0.,0.,SC_TH*SC_GS+.5+.55*fi);
  hw=.46-.05*fi;
  cg=(C.z+gLF-SC_SL*max(R-SC_R1,0.)-.8)/max(R*sin(tl),1e-3);   // the hoop opens where it would go below the seal
}
float scPageZ(float s){return gBr*(.052*exp(-7.*s)+.016*scSq(smoothstep(.7,1.085,s)));}
// 9 Dec: the surface of the leaves at x (world): the gutter, the fore-edge fall, and the stack on that side (the stacks are unequal and shift as leaves turn)
float scPZ(float x){return scPageZ(abs(x)/SC_GS)+mix(gStkL,gStkR,SB(x>0.));}
vec3 scView(vec2 p){
  gLeafA=0.;
  vec3 ro=gCam,rd=normalize(gFw*SC_F+gRt*p.x+gUp*p.y);
  rd.z=min(rd.z,-.03);rd=normalize(rd);
  vec3 Ld=normalize(vec3(-.5,.42,.76));
  int pal0=int(uint(uM2[0][0])>>6&15u);
  vec3 bx=vec3(1.085*SC_GS,.715*SC_GS,SC_TH*SC_GS),rq=mix(rd,vec3(1e-6),vec3(lessThan(abs(rd),vec3(1e-6)))),ta=(vec3(-bx.xy,0.)-ro)/rq,tb=(bx-ro)/rq,tn=min(ta,tb),tf=max(ta,tb);
  float tN=max(max(tn.x,tn.y),tn.z),tF=min(min(tf.x,tf.y),tf.z),onB=SB(tN<tF)*SB(tF>0.),topF=SB(tn.z>=max(tn.x,tn.y));
  // 8 Dec: the leaves rise in a curve out of a deeper gutter, flatten and fall a little to the fore-edge (two steps onto the curve). A ray
  // that meets a side of the block above the curve (over the head of the dipped gutter) passes on to the leaf.
  {vec3 Ps=ro+rd*tN;topF=max(topF,onB*SB(Ps.z>bx.z-SC_GS*scPZ(Ps.x)-.004));}
  float tTop=tN;
  {vec3 Pz=ro+rd*tN;float tz=max((bx.z-SC_GS*scPZ(Pz.x)-ro.z)/rd.z,tN);Pz=ro+rd*tz;
   tz=max((bx.z-SC_GS*scPZ(Pz.x)-ro.z)/rd.z,tN);tTop=mix(tN,tz,topF);}
  float tFl=(-gLF-ro.z)/rd.z;
  // 8 Dec: the covers. The page block lies on raised boards (a margin of tooled leather round it, corner bosses); the book floats over the seal
  vec3 cvB=vec3(bx.xy+.42,0.);float onCv,topC;vec3 cvN;
  {vec3 ca=(vec3(-cvB.xy,-.3)-ro)/rq,cb=(cvB-ro)/rq,cn=min(ca,cb),cf=max(ca,cb);
   float tNc=max(max(cn.x,cn.y),cn.z),tFc=min(min(cf.x,cf.y),cf.z);
   onCv=SB(tNc<tFc)*SB(tFc>0.)*(1.-onB);topC=SB(cn.z>=max(cn.x,cn.y));
   cvN=mix(-sign(rd)*vec3(SB(cn.x>=cn.y),SB(cn.y>cn.x),0.),vec3(0.,0.,1.),topC);
   tTop=SCX(tTop,tNc,onCv);onB=max(onB,onCv);topF*=1.-onCv;}
  // the library floor rises as a bowl round the great book (an amphitheatre of books): flat inside SC_R1, a cone outside it
  float onC;
  {vec2 o=ro.xy,d=rd.xy;float s2=SC_SL*SC_SL,A=ro.z+gLF+SC_SL*SC_R1,qa=rd.z*rd.z-s2*dot(d,d),qb=2.*(A*rd.z-s2*dot(o,d)),qc=A*A-s2*dot(o,o);
   qa=mix(qa,1e-7,SB(abs(qa)<1e-7));float sq=sqrt(max(qb*qb-4.*qa*qc,0.)),t1=(-qb-sq)/(2.*qa),t2=(-qb+sq)/(2.*qa);
   float v1=SB(t1>0.)*SB(A+rd.z*t1>=0.)*SB(length(o+d*t1)>=SC_R1),v2=SB(t2>0.)*SB(A+rd.z*t2>=0.)*SB(length(o+d*t2)>=SC_R1);
   float tc=min(SCX(1e9,t1,v1),SCX(1e9,t2,v2)),tf0=SCX(1e9,tFl,SB(length(o+d*tFl)<SC_R1)*SB(tFl>0.));
   onC=SB(tc<tf0);tFl=min(tc,tf0);}
  vec3 nl=vec3(0.);vec4 lh=vec4(1e9,0.,0.,0.),fh=lh;
  if(gTurn>0.)lh=scTurnHit(ro,rd,nl);
#if SC_RICH
  if(gFrH>.002)fh=scFragHit(ro,rd);
#endif
  float tS=SCX(tFl,tTop,onB),onL=SB(lh.x<tS+.002)*SB(lh.x<fh.x),onF=SB(fh.x<min(tS,lh.x)),side=onB*(1.-topF)*(1.-onL)*(1.-onF)*(1.-onCv);
  onCv*=(1.-onL)*(1.-onF);
  float t=mix(mix(tS,lh.x,onL),fh.x,onF);
  vec3 P=ro+rd*t;
  vec3 ns=-sign(rd)*vec3(SB(tn.x>=max(tn.y,tn.z)),SB(tn.y>tn.x)*SB(tn.y>=tn.z),0.);
  vec3 nf=mix(vec3(0.,0.,1.),normalize(vec3(-SC_SL*P.xy/max(length(P.xy),1e-3),1.)),onC*(1.-onB));
  vec3 nrm=mix(mix(mix(mix(nf,ns,side),cvN,onCv),nl*(-lh.w),onL),vec3(0.,0.,1.),onF);
  gPx=t/(uRes.y*SC_F)/pow(max(abs(dot(rd,nrm)),.07),.65);
  gFrB=onF;
  vec3 col=scLib(mix(P.xy,fh.yz*SC_GS,onF),max(onB*topF*(1.-onL),onF));
  // 8 Dec: raking light across the curved leaves: the slope rising out of the gutter on the right leaf faces the light, the left leaf's falls
  // away from it into the gutter; the fore-edges turn the other way
  {float s=abs(P.x)/SC_GS,u=clamp((s-.7)/.385,0.,1.),dz=gBr*(-.364*exp(-7.*s)+.032*smoothstep(.7,1.085,s)*6.*u*(1.-u)/.385);
   vec3 nT=normalize(vec3(sign(P.x)*dz,0.,1.));
   lMul*=mix(1.,clamp(1.+1.7*(dot(nT,Ld)-Ld.z),.42,1.32)*(1.+.1*gBassS),onB*topF*(1.-onL)*(1.-onF));}
  // the turning leaf: its front is the old right page (form B, the written leaf frozen), its back the new left page (form A)
  {float fr=SB(lh.w<0.),U=lh.y/SC_GS;
   if(onL>.5){lQ=vec2(mix(.5-U,U-.5,fr),lh.z/SC_GS);lId=vec2(14000.+fr,0.);lH=scHH(uint(int(lId.x)+4096),4096u);lCen=fr>.5;lFm=int(1.+fr*gTurnR);gCardOn=0.;
     lOn=1.;lPx=gPx/SC_GS;gSc=SC_GS;gBig=true;gW=lQ*SC_GS;lMul=.62+.52*max(dot(nrm,Ld),0.);}}
  // the sides of the block: burnished 24k gilt and jewel-gauffered page edges over deep velvet boards
  {vec3 Lc=gD0,Gb=E_GLD;float zz=P.z/bx.z,al=mix(P.x,P.y,SB(abs(ns.x)>.5));
   float gf=smoothstep(.3,.2,abs(fract(al*.8)-.5)+abs(zz-.6)*1.2)*SB(zz>.24);
   // 8 Dec: the page edges are fine lines leaf by leaf (they fade to an even gilt when too fine to draw), darker into the block's foot; the
   // hats run a glint along them; at the head and the foot of the spine a striped silk headband
   float lf=1.-smoothstep(.006,.016,gPx),lv=.5+.5*cos(P.z*TAU*26.+.6*sin(al*3.));
   vec3 sc=mix(Lc*1.2+vec3(.02,.015,.04),Gb*(.6+.3*mix(.5,lv,lf)+.25*zz),SB(zz>.07));sc=mix(sc,gR0*.9,gf*.65);
   sc+=E_GLD*(.9*exp(-scSq((fract(al*.09-.45*uTime)-.5)*9.))+.45)*gHatE*SB(zz>.07);   // 9 Dec: the whole gilt edge shimmers on the hats too
   float hb=SB(abs(ns.y)>.5)*(1.-smoothstep(.24,.27,abs(P.x)))*SB(zz>.5);
   sc=mix(sc,mix(E_VER*.9,E_GLD,SB(fract(P.x*9.+.25)>.5))*(.5+.6*sqrt(max(1.-scSq((zz-.75)/.25),0.))),hb);
   sc*=.5+.7*max(dot(ns,Ld),0.);
#ifndef PHONE
   // Group the individual gilt edges in folded signatures, shadow under
   // the top leaf and a brass highlight along each fold.
   float sZ=clamp(zz,0.,1.);
   float deck=fract(sZ*6.+.06*sin(al*2.));
   sc*=mix(1.,.25+.63*smoothstep(.04,.46,deck)+.35*scAC(abs(deck-.31),.075,gPx*6.67),
           1.-smoothstep(.034,.091,gPx))*(.42+.56*smoothstep(.04,.38,sZ));
#endif
   col=mix(col,sc,side);lOn*=1.-side;}
  // 8 Dec: THE COVERS: dark tooled leather round the page block, two gold fillets and a roll of gold dots along the margin, a gold boss with a
  // jewel at each corner, a gold rule along the board's edge; the boards' edges fall into shadow away from the light
  if(onCv>.5){vec2 e=cvB.xy-abs(P.xy);float dO=min(e.x,e.y),px=gPx;
   vec3 lea=mix(gP0*1.1+vec3(.025,.008,.012),gR0*.3,.35)*(.8+.35*scNoise(P.xy*3.1));
   vec3 cc=lea;
   cc=mix(cc,E_GLD*.95,scAC(abs(dO-.08),.018,px)+scAC(abs(dO-.34),.013,px));
   float al2=mix(P.x,P.y,SB(e.x<e.y));
   // 9 Dec: between the fillets a band of enamel cells (lapis, vermilion, emerald) with a gold dot on each divider
   {float cl=floor(al2/.44),ck=mod(cl,3.),fu=abs(fract(al2/.44)-.5)*.44;
    vec3 en=mix(mix(E_LAP*1.35,E_VER*1.0,SB(ck==1.)),E_MAL*1.25,SB(ck==2.))*(.7+.3*scNoise(P.xy*7.)+.35*gHighS+.6*gHatE);
    cc=mix(cc,en,scBox(dO,.125,.295,px)*scAC(fu,.18,px));
    cc=mix(cc,E_GLD*(.9+.6*gHighS),scAC(length(vec2(.22-fu,dO-.21)),.03,px));}
   vec2 bq=e-.21;float bd=length(bq),dome=sqrt(max(1.-scSq(bd/.18),0.));
   vec3 bn=normalize(vec3(-bq*sign(P.xy)/.18*1.3,dome+.2)),jw=mix(mix(E_LAP*1.4,E_VER*1.2,SB(P.x*P.y>0.)),E_MAL*1.3,SB(P.y<0.)*SB(P.x<0.));
   vec3 boss=mix(E_GLD*(.35+1.1*max(dot(bn,Ld),0.)),jw*(.7+.6*max(dot(bn,Ld),0.)),scAC(bd,.065,px));
   boss+=vec3(1.,.9,.7)*pow(max(dot(reflect(rd,bn),Ld),0.),12.)*.8;
   cc=mix(cc,boss,scAC(bd,.18,px));
   vec3 sd=mix(lea*.8,E_GLD*.9,scAC(abs(P.z+.15),.02,px));
#ifndef PHONE
   cc*=.27+.79*smoothstep(.0,.16,dO)*(1.-smoothstep(.29,.44,dO));
   cc*=1.-.58*scAC(abs(dO-.304),.012,px);
#endif
   cc=mix(sd,cc,topC)*mix(1.,.5+.7*max(dot(cvN,Ld),0.),1.-topC);
   col=cc;lOn=0.;sgOn=0.;crOn=0.;plOn=0.;}
  // shadows: the turning leaf's (on the book and the floor), the block's on the floor, and its contact darkening
  {
   // Approximate the turning leaf shadow with its smooth quintic projected silhouette.
   float qT=gTurn*gTurn*gTurn*(gTurn*(gTurn*6.-15.)+10.);
   float edge=.035*SC_GS*cos(PI*qT)+cos(PI*qT)*SC_GS-.7*sin(PI*qT);
   float leaf=smoothstep(-.14,.06,(P.x-.035*SC_GS*cos(PI*qT))*(edge-P.x))*step(abs(P.y),.68*SC_GS);
   float fl=(1.-onB)*(1.-onL)*(1.-onF);
   float shd=1.-.30*leaf*sin(PI*qT)*(1.-onL);
   // 8 Dec: the book floats gLF over the seal, so its shadow falls well off to one side, soft at the edges
   vec3 Q=P+Ld*((bx.z-P.z)/Ld.z);vec2 bq=abs(Q.xy)-cvB.xy,b0=abs(P.xy)-cvB.xy;float bs=max(bq.x,bq.y),bz=max(b0.x,b0.y),pen=.3+.22*gLF;
   shd*=1.-fl*.55*smoothstep(pen,-pen,bs);
   // 8 Dec: the hoops of the armillary cast their shadows on the seal and on the book
   for(int i=SC0;i<SC_NR;i++){float R,hw,cg;vec3 n,e1,e2,C;scHoop(float(i),R,hw,cg,n,e1,e2,C);
    float dl=dot(Ld,n),tw=dot(C-P,n)/mix(dl,1e-5,SB(abs(dl)<1e-5));vec3 Q=P+Ld*tw-C;float rw=length(Q);
    shd*=1.-.45*SB(tw>0.)*(1.-smoothstep(hw-.08,hw+.12+.02*tw,abs(rw-R)))*SB(dot(Q,e2)<cg*rw)*(1.-onF);}
   // v28: the shadows of the drifting leaves and of the flowing letters (soft: the light is a broad window)
#if HD>=1
   {float sl=0.,dt;vec4 di;
    for(int i=SC0;i<SC_NDL;i++){float li=float(i),H=SC_TH*SC_GS+2.4+2.3*li;sl=max(sl,scLeafAt(P.xy+Ld.xy*(H-P.z)/Ld.z,li,.06+.03*(H-P.z),Ld,dt,di));}
    shd*=1.-.5*sl*(1.-onF);
    vec2 sq=P.xy+Ld.xy*(SC_TH*SC_GS+1.5-P.z)/Ld.z;float r=length(sq),j=floor((r-7.9)/1.3),hj=h21(vec2(j,mod(uSection,64.))+1.3);
    float sw=SB(j>=0.)*SB(j<4.)*SB(hj<.7)*(1.-smoothstep(.12,.3,abs(r-7.9-(j+.5)*1.3)));
    shd*=1.-.22*sw*(1.-onF);
   }
#endif
#if SC_QUILL
   {vec2 s0=gQT.xy-Ld.xy*((gQT.z-bx.z)/Ld.z),ba=(gQA.xy-Ld.xy*(gQA.z/Ld.z))*gQL,pa=P.xy-s0;   // the quill's shadow on the great book
    float h=clamp(dot(pa,ba)/max(dot(ba,ba),1e-4),0.,1.),wq=gQL*(.016+.105*sin(PI*clamp((h-.24)/.76,0.,1.)));
    shd*=1.-.42*(1.-smoothstep(wq-.03,wq+.14,length(pa-ba*h)))*onB*topF*(1.-onL)*(1.-onF);}
#endif
   {float lib=.4*fl*SB(!gBig);gGoldK=mix(gGoldK,.88,lib);gInkK=mix(gInkK,.90,lib);}
   float px0=gPx;gPx=lPx;
#ifndef PHONE
   // The paper rolls up from the spine into the window light, then turns
   // away at the cut. Repeat the same curve on each small library book.
   float bookX=abs(lQ.x+.535*mix(-1.,1.,mod(lId.x,2.)));
   float back=smoothstep(.036,.215,bookX);
   float roll=1.-smoothstep(.72,1.052,bookX);
   float rake=.53+.36*roll+.17*lQ.y+.15*gBassS*back;
   lMul*=mix(1.,(.41+.59*back)*rake+.18*exp(-scSq((bookX-.236)*8.)),1.-gCardOn);
#endif
   vec3 lc=vec3(0.);
   if(lOn>0.)lc=scLeaf(lQ,lId,lH,lCen,lFm)*lMul;
   gPx=px0;
   plOn*=lOn;
   {float sg0=sgOn,cr0=crOn;
    vec3 pc=vec3(0.);
#if SC_RICH
    if(plOn*SB(plK>=8.)>0.){gPlate=int(plK)-8;pc=scPlateOld(plP,plPx);sgOn=0.;crOn=0.;}
    if(plOn*SB(plK<8.)>0.)pc=scPlateColor(plP,plPx,plK,plSeed);
#else
    if(plOn>0.)pc=scPlateColor(plP,plPx,plK,plSeed);
#endif
    if(plOn>0.){lc=mix(lc,pc*lMul,plOn);sgOn=mix(sg0,sgOn,plOn);crOn=mix(cr0,crOn,plOn);}}
   col=mix(col,lc,lOn);
   // 9 Dec: the turning leaf: darker into the hinge, a gilt edge all round its free sides
   if(onL>.5){float U=lh.y/SC_GS,e=min(1.-U,.68-abs(lh.z)/SC_GS);
    col*=.7+.4*smoothstep(0.,.55,U);
#ifndef PHONE
    float tilt=abs(sin(PI*gTurn));
    col*=1.-tilt*(.49-.56*exp(-scSq((U-.7+.26*gTurn)*6.)));
    col*=1.-.6*scAC(abs(e-.011),.003,gPx/SC_GS);
#endif
    col=mix(col,E_GLD*(1.2+.5*gHatE),scAC(e,.007,gPx/SC_GS));}
   // 9 Dec: THE RIFFLE. On the hats the leaves lift their corners at the fore-edges (the four corners in turn): the corner curls up, its
   // pale underside folds back towards the gutter with a gilt edge, and the leaf beneath lies in its shade
   {vec2 s=P.xy/SC_GS,cr=vec2(1.085,.715)-abs(s);float ci=SB(s.x>0.)+2.*SB(s.y>0.);
    float amp=clamp(gHatE*(.65+.55*sin(gHw*1.5708+ci*1.9)),0.,1.),k=.02+.14*amp,a=k*(.56+.38*amp),sm=cr.x+cr.y,px=gPx/SC_GS;
    float m=onB*topF*(1.-onL)*(1.-onF)*SB(amp>.03);
    float fl2=clamp((sm-k)/max(2.*a-k,1e-3),0.,1.),wd=abs(cr.x-cr.y)-(1.-fl2)*k;
    float flap=m*SB(sm>k)*scAC(wd,0.,px)*scAC(sm,2.*a,px);
    col*=1.-.6*scAC(sm,k,px)*m;
    vec3 fc=mix(gV0*1.6,E_IVO*.55,.35)*(.65+.55*fl2);
    fc=mix(fc,E_GLD*1.3,scAC(abs(wd),.004,px));
    col=mix(col,fc,flap);lOn*=1.-flap;}
   // THE BOOKMARKS: two silk ribbons from the head of the great book lie across the right leaf and hang over the foot, tasselled in gold; they
   // sway with the bass and flick on the kick, a woven twill when you come close, and each casts its shadow on the vellum
#if HD>=1
   if(onB*topF*(1.-onL)*(1.-onF)>.5){vec2 s=P.xy/SC_GS;float yy=.715-s.y;
    float xa=.16+.05*scU(gPg^5u),xb=.37+.05*scU(gPg^82u),fi=SB(s.x>.5*(xa+xb)),x0=mix(xa,xb,fi);
    float sway=(.012+.03*gBassS)*sin(uTime*(.9+.4*fi)+fi*2.)*yy+.02*exp(-uP3.w*5.)*sin(yy*9.+fi)*yy;
    float xc=x0+.035*sin(yy*2.6+fi*1.7)*yy+sway,dx=s.x-xc,w=.019+.003*fi,inY=SB(s.y<.722)*SB(s.y>-.66);
    float ra=scAC(abs(dx),w,lPx)*inY,rsh=(1.-smoothstep(w*.6,w*1.6,abs(dx-.006)))*inY*SB(s.y<.71)*.5;
    // silk: a twill that catches the light in diagonal ribs, a sheen down the middle, a crease where it folds over the head and the foot,
    // gold selvedge threads; at the foot a gold knot and a fringed tassel
    float rib=.5+.5*sin((s.y*1.7+dx*.6)*1050.),fold=exp(-scSq((s.y+.64)*70.))+exp(-scSq((s.y-.70)*60.));
    vec3 rc=mix(mix(E_VER*.85,E_LAP*1.25,fi),kS,.2)*(.55+.55*cos(dx/w*1.5))*(.85+.3*mix(.5,rib,smoothstep(.003,.0012,lPx)))*(1.-.55*fold);
#ifndef PHONE
    float sew=clamp(dx/w,-1.,1.);
    rc*=.48+.48*scWire(sew)+.4*scAC(abs(sew-.43),.1,lPx/w);
#endif
    rc=mix(rc,E_GLD*1.1,scAC(abs(abs(dx)-w*.8),w*.07,lPx));
    vec2 tq=vec2(dx,s.y+.672);float knot=length(tq)-.014,fr=max(abs(dx)-.01-.6*max(-tq.y,0.),max(tq.y,-tq.y-.042));
    float fringe=fr+.004*SB(fract(dx/.004)>.5);
    rc=mix(rc,E_GLD*(1.1+.5*gHighS)*(.75+.35*SB(fract(dx/.004)>.5)),scAC(min(knot,fringe),0.,lPx));ra=max(ra,scAC(min(knot,fr),0.,lPx));
    rsh=max(rsh,.5*fold*inY*(1.-smoothstep(0.,w*1.4,abs(dx))));
    col*=1.-rsh*(1.-ra);col=mix(col,rc*lMul,ra);sgOn*=1.-ra;crOn*=1.-ra;}
#endif
   // ALCHEMICAL SYMBOLS IN ORBIT (H = 1.7): nine glowing faceted cabochon-enamel & embossed 24k-gold medallions gliding smoothly round the Great Book
   {float H=SC_TH*SC_GS+1.7,tp=(H-ro.z)/rd.z;vec2 at=ro.xy+rd.xy*tp;
    float oa=.03*uMT+.11*gRot,an=scAngle(at.y,at.x)-oa,kk=floor(an/TAU*5.+.5),ac=oa+kk*TAU/5.;   // v28b: five, not nine   // pushed round a notch on every kick
    vec2 q=at-8.6*vec2(cos(ac),sin(ac));
    float ka=uP3.w,kf=exp(-ka*5.),snM=exp(-uP4.w*5.)*SB(uP4.w<1.),hiM=max(gHighS,gHatE*.85);
    float bs=gBassS,R=.56*(1.+.08*bs+.08*kf),d=length(q)-R;
    float mpx=tp/(uRes.y*SC_F);
    // the kick throws a thin gold ring off each medallion
    float haloM=SB(tp>0.)*SB(tp<t)*scAC(abs(d-.05-.9*ka),.018+.01*kf,mpx)*exp(-ka*3.)*SB(ka<1.2);
    col=mix(col,E_GLD*1.3,haloM);
    float on=SB(tp>0.)*SB(tp<t)*SB(d<.04);
    if(on>.5){vec2 fx=normalize(gFw.xy+1e-5),lq=vec2(dot(q,vec2(fx.y,-fx.x)),dot(q,fx));
     float id=mod(kk,5.),pk=mod(id,3.),cab=sqrt(max(1.-clamp(dot(q,q)/max(R*R,.01),0.,1.),0.));
     vec3 en=mix(mix(E_LAP*1.25,E_VER*1.12,SB(pk==1.)),E_MAL*1.25,SB(pk==2.))*(.45+.58*cab+.36*bs);
     en+=E_GLD*.16*cab*cab;
     vec3 mcol=mix(en,E_GLD*(.9+.8*kf+.3*hiM),scBox(d,-.135,0.,mpx));
     mcol=mix(mcol,E_INK,scBox(d,-.175,-.135,mpx));
     mcol=mix(mcol,E_GLD*(1.18+.48*hiM),scAC(abs(d+.068),.016,mpx));
#ifndef PHONE
     float sun=dot(q,vec2(-.68,.73))/R;
     mcol*=mix(.62+.51*cab+.48*sun,scWire((d+.067)*14.6),scBox(d,-.135,0.,mpx));
     col*=1.-.6*scAC(d,.038,mpx);
#endif
     col=mix(col,mcol,scAC(d,0.,mpx));lOn=0.;
     sgP=rot(PI*gSn)*lq/(R*.72);sgPu=mpx/(R*.72);sgCode=mod(kk+float(uSection)*5.,16.);sgProg=clamp(min(uSecAge,uP4.x)*.8-id*.08,0.,1.);   // a half turn on every snare
     sgInk=mix(E_GLD*1.2,vec3(1.6,1.4,1.),snM);sgOn=SB(d<-.175);crOn=0.;plOn=0.;t=tp;}}
#if HD>=1
   // THE ASTRAL RIBBON SCROLL (H = 2.1): crisp gracefully undulating midnight-velvet & gold-bordered ribbon with razor-sharp neon-gold & cyan runes
   {float H=SC_TH*SC_GS+2.1,tp=(H-ro.z)/rd.z;vec2 at=ro.xy+rd.xy*tp;float r=length(at),th=scAngle(at.y,at.x),pu=tp/(uRes.y*SC_F);
    float md=gMidS,hiR=max(gHighS,gHatE),snR=gSnareE;
    float o2=.52-.24*md,und=.11*sin(th*4.+uP3.z*.65),ly=(r-7.62-und)/.44,aA=uP3.z*.08+.015*gRot,rel=fract((th-aA)/TAU),arc=th*7.62+uP3.z*1.15;
    float near=min(min(rel,1.-rel),abs(rel-o2))*TAU*7.62,cyl=1.-smoothstep(.34,.42,near);
    float on=SB(tp>0.)*SB(tp<t)*SB(abs(ly)<1.12)*max(SB(rel>o2)*SB(abs(ly)<1.),cyl);
    if(on>.5){float far=smoothstep(.05,.14,pu),inCol=SB(fract(arc/1.35)<.84)*SB(abs(ly)<.74);
     vec3 pc=mix(vec3(.020,.028,.115),mix(gP0,E_ROS,.34)*.48,.5)*(1.18-.35*abs(ly));
     // crisp double molten-24k-gold filigree borders + sparkling beaded pearls
     float bOut=scBox(abs(ly),.86,1.00,pu/.44),bIn=scBox(abs(ly),.74,.80,pu/.44);
     pc=mix(pc,E_GLD*(1.05+.36*md+.48*hiR+.52*snR),max(bOut,bIn*.82));
     // razor-sharp glowing neon-gold & electric-cyan runes flowing smoothly along the ribbon spine
     vec2 mc=vec2(arc*8.5,ly*4.4),mi=floor(mc),mf=fract(mc)-.5;float mh=h21(mi+3.1),mh2=h21(mi+17.7);
     float mk=scPlateBar(mf,vec2(-.24,mix(-.28,.28,step(.5,mh))),vec2(.24,mix(.28,-.28,step(.74,mh))));
     mk=min(mk,abs(mf.x-mix(-.22,.22,step(.5,mh2)))+max(abs(mf.y)-.28,0.));
     float hd=SB(fract(arc/1.35)<.18)*SB(abs(ly+.54)<.16);
     vec3 rInk=mix(mix(E_GLD*1.36,vec3(.14,.96,1.)*1.22,step(.54,mh)),E_VER*1.40,hd)*(1.+.5*md+.4*hiR+.4*snR);
     float rCov=scAC(mk,.064,pu*8.5)*inCol*SB(mh>.18)*(1.-far);
#ifndef PHONE
     // The scroll turns down into the shadow of each roller.
     pc*=.27+.72*smoothstep(.29,.97,near);
     pc*=.88+.24*ly-.37*ly*ly;
     pc*=1.-.6*scAC(mk,.139,pu*8.5)*inCol*(1.-far);
#endif
     pc=mix(pc,rInk,rCov);
     pc*=1.+(.25+.9*exp(-uP3.w*4.))*SB(mod(floor(arc/1.35)-floor(gRk),8.)<1.)*inCol;   // the kick lights a column, a chase a step a kick
     // ornate 3D burnished gold & faceted ruby finial end-rollers
     float rCyl=sqrt(max(1.-near*near/.18,0.));
     vec3 rc=mix(vec3(.07,.03,.05),E_GLD*1.20,.35+.65*rCyl);
     rc=mix(rc,E_VER*1.25,SB(abs(ly)>.82));
#ifndef PHONE
     rc*=.18+.59*rCyl+.54*max(0.,1.-abs(near-.15)*16.);
     rc*=1.-.78*scAC(abs(abs(ly)-.8),.056,pu/.44);
#endif
     float alphaS=mix(.88,1.,cyl);
     col=mix(col,mix(pc,rc,cyl),alphaS);lOn*=1.-alphaS;sgOn*=1.-alphaS;crOn*=1.-alphaS;plOn*=1.-alphaS;t=tp;}}
#endif
#if SC_RICH
   // THE CELESTIAL SWARM: razor-crisp stained-glass Astral Moths wheel gracefully around the book & Great Seal,
   // while gilded mythic relics glide smoothly along the Great Book margins
   {crFly=0.;
    float H=SC_TH*SC_GS+2.35,tp=(H-ro.z)/rd.z;vec2 at=ro.xy+rd.xy*tp;float r=length(at),th=scAngle(at.y,at.x),fpx=tp/(uRes.y*SC_F);
    float b=floor((r-4.3)/2.4),rc=4.3+(b+.5)*2.4,n=max(floor(TAU*rc/3.5),4.),dr=mix(1.,-1.,mod(b,2.));
    float cu=th/TAU*n-dr*mod(.022*uMT*(1.+.24*b)+.045*gRot,n),ci=floor(cu),cid=mod(ci,n);
    float occ=SB(h21(vec2(cid,b)+fract(float(uSection)*.37)*13.)<.24)*SB(b>=0.)*SB(b<5.);
    vec2 lq=vec2((fract(cu)-.5)*TAU*rc/n*dr,r-rc);
    float tc=(ci+.5+dr*mod(.022*uMT*(1.+.24*b)+.045*gRot,n))/n*TAU,fp=SB(dot(vec2(cos(tc),sin(tc)),gFw.xy)<0.);
    vec2 fq=vec2(lq.x,mix(lq.y,-lq.y,fp))/.44;
    float hitF=SB(tp>0.)*SB(tp<t)*occ*SB(max(abs(fq.x),abs(fq.y))<1.25);
    float Hc=SC_TH*SC_GS+.02,tq=(Hc-ro.z)/rd.z;vec2 bt=ro.xy+rd.xy*tq;
    float ln=mix(mix(0.,1.,SB(bt.y>0.)),2.,SB(abs(bt.y+1.15)<.42)*SB(bt.x>.4)),ly0=mix(mix(-3.88,3.88,SB(ln==1.)),-1.15,SB(ln==2.)),cw=bt.x/1.25+mod(.05*uMT+.125*gRk,8.)*mix(1.,-1.,mod(ln,2.)),cc=floor(cw);
    vec2 bq=vec2((fract(cw)-.5)*1.25*mix(1.,-1.,mod(ln,2.)),bt.y-ly0-.08)/.3;
    float hitC=(1.-hitF)*onB*topF*(1.-onL)*SB(abs(bt.x)<6.3)*SB(abs(bt.y)<4.1)*SB(h21(vec2(cc,ln)+7.3)<mix(.6,.12,SB(ln==2.)))*SB(abs(bt.y-ly0)<.42)*SB(tq<t+.05);
    if(hitF>.5){crP=fq;crPu=fpx/.44;crSeed=fract(cid*.618+b*.31);crPh=uMT*.85+cid*.4;crOn=1.;crMul=1.;crFly=1.;}
    if(hitC>.5){crP=bq;crPu=gPx/.3;crSeed=fract(cc*.377+ln*.71);crPh=gRk+.25*uMT;crOn=1.;crMul=1.;lOn=1.;}}
#endif
   // the two jobs, once a pixel: the sigil (floor seal, shelf medallion or plate) and the creature (procession, moth swarm or plate)
   {float jm=mix(1.,lMul,lOn),on=sgOn*(1.-side);
    if(on>0.){
      vec4 sg=scSigil(sgP,sgCode,sgProg,sgPu);
      col*=1.-sg.w*on;
      col=mix(col,min(sgInk*jm*(1.+1.4*sg.y)*(1.+2.*exp(-uP4.w*5.)*SB(uP4.w<1.)),vec3(2.))*sg.z,sg.x*on);
    }
#if SC_RICH
    if(crOn>0.){
      vec4 cr=scCreature(crP,crSeed,crPh,crPu)*crOn*(1.-side);col=col*(1.-cr.a)+cr.rgb*jm*crMul;
    }
#endif
   }
   col*=shd*mix(1.,.82+.34*max(dot(nrm,Ld),0.),onC*(1.-onB)*(1.-onL)*(1.-onF));
   // 8 Dec: the book's own light on the seal round and under it (the kick's light starts here and runs outward through the hoops)
   col*=mix(vec3(1.),vec3(.62,.69,.9)*(1.-.3*gFarK),fl);   // 9 Dec: the seal lies well below the book and the hoops: darker and cooler (8 Dec: .8 .84 .95)
   {float sa=uP4.w,rr=length(P.xy);col+=fl*E_VER*.95*exp(-scSq((rr-8.4+10.*sa)*4.5))*exp(-sa*2.6)*SB(sa<.7)*SB(rr<8.7);}   // 9 Dec: the snare's vermilion ring runs in over the seal
   {float ka=uP3.w,kd=length(P.xy)-5.4-26.*ka;col+=fl*E_GLD*(1.2*exp(-scSq(kd*3.))+.25*exp(-scSq(kd*1.2))*SB(kd<0.))*exp(-ka*1.8)*SB(ka<1.4);}   // 9 Dec: the kick's ring of light leaves the book
   col+=fl*(E_GLD*.09+gR0*.04)*(1.-.5*gFarK)*(1.+1.4*exp(-uP3.w*4.)*SB(uP3.w<1.))*exp(-max(bz,0.)*.45)*(.35+.65*smoothstep(-pen,pen,bs));
   // v28: the flowing letters (below) and the drifting leaves (above), nearest over farthest
#if HD>=1
   {vec2 dc;float H=SC_TH*SC_GS+1.5,tp=(H-ro.z)/rd.z,pu=tp/(uRes.y*SC_F)/.52;
    if(tp>.5&&tp<t){float d=scStreamAt(ro.xy+rd.xy*tp,dc);
     float wv=.5+.5*sin(uTime*.7-length(ro.xy+rd.xy*tp)*.6),lw=.07+.015*gMidS;
     float a=scAC(d,lw+.07,pu)*smoothstep(.6,2.,tp),ai=scAC(d,lw,pu);
     vec3 ink=mix(E_GLD*(1.+.35*gHighS+.25*wv),mix(E_VER*1.25,E_ORP,.25),dc.x);
#ifndef PHONE
     ink*=.34+.83*(1.-smoothstep(.022,lw,d));
#endif
     col=mix(col,E_INK,a*.85);col=mix(col,ink,ai*smoothstep(.6,2.,tp));if(a>.5)t=tp;}}
#endif
   {float best=0.,bt=1e9;vec4 bi=vec4(0.);
    for(int i=SC0;i<SC_NDL;i++){float li=float(i),H=SC_TH*SC_GS+2.4+2.3*li,tp=(H-ro.z)/rd.z;vec4 di;
     if(tp>.05&&tp<t+.78){
      float dt;
      float a=scLeafAt(ro.xy+rd.xy*tp,li,tp/(uRes.y*SC_F),rd,dt,di);
      tp+=dt;
      a*=SB(tp<t)*smoothstep(.8,2.6,tp);
      if(a>0.&&tp<bt){best=a;bt=tp;bi=di;}}}
    if(best>0.){vec2 q=bi.xy;float h=bi.z,pu=bt/(uRes.y*SC_F)/.5;
     float k=floor(fract(h*5.3)*4.);
     vec3 vel=mix(mix(E_IVO*vec3(.95,.88,.74),E_IVO*vec3(.86,.7,.48),SB(k==1.)),mix(gP0*.8+vec3(.03,.015,.06),E_IVO*vec3(.92,.76,.7),SB(k==3.)),SB(k>=2.));
     float dkL=SB(k==2.);   // one leaf in four is dyed (gold letters); the rest are parchment (ink letters)
     vel*=(.72+.38*cos(q.x*1.25)*(.8+.2*abs(bi.w))+.12*q.y)*(1.-.4*smoothstep(.55,1.,max(abs(q.x),abs(q.y))));   // it bows in the air; aged edges
#ifndef PHONE
     // A curling fore-edge, scored just inside the cut and dark below it.
     float fold=clamp((q.x-.48+.12*q.y)*2.,0.,1.);
     vel*=.81+.17*q.y-.43*fold+.51*max(0.,1.-abs(fold-.32)*4.2);
#endif
     vec3 c=vel;
     vec2 ab=abs(q);float edge=max(ab.x,ab.y);
     c=mix(c,E_GLD*(1.+.3*gHighS),scAC(abs(edge-.86),.026,pu));   // a gold border of two rules
     c=mix(c,E_GLD*.9,scAC(abs(edge-.81),.008,pu));
     c=mix(c,vel*.45,scAC(abs(edge-.92),.008,pu));
     // the script: five lines, written letter by letter on the leaf's own slow clock; the letter being written is wet and bright
     float rows=6.,ly=(q.y+.72)/1.44*rows,li2=floor(ly),gx=(q.x+.7)/1.4*7.,ci=floor(gx);
     vec2 g=vec2(fract(gx)-.5,(fract(ly)-.5)*1.25);
     float hl=h21(vec2(ci,li2)+h*91.),cy=fract(.05*uTime+h*3.),rev=min(cy*2.2,1.)*rows*7.+.5,ord=(rows-1.-li2)*7.+ci;
     float ini=SB(li2>=4.)*SB(ci<2.);   // the illuminated initial in the top left
     float on=SB(ord<rev)*SB(hl>.15)*SB(li2>=0.)*SB(li2<rows)*SB(ci>=0.)*SB(ci<7.)*(1.-ini)*SB(edge<.78);
     vec2 iq=(q-vec2(-.46,.5))/.22;float isd=max(abs(iq.x),abs(iq.y))-1.,inI=SB(isd<-.15);
     float d=scGL(mix(g,iq*.62,inI),mix(hl,h*7.,inI)),gp=pu*mix(7./1.4,4.5*.62,inI);
     vec3 ink=mix(mix(vec3(.07,.035,.03),E_GLD*1.05,dkL),E_VER*.85,SB(ci<1.)*SB(fract(hl*9.)<.5));
     ink=mix(ink,E_GLD*1.6,exp(-max(rev-ord,0.)*1.5)*on);
     float fo=1.-smoothstep(.88,.98,cy);   // the script fades from the leaf before it is written again
     c=mix(c,ink,scAC(d,.12,gp)*on*fo*(1.-smoothstep(.15,.4,gp))*(1.-inI));
     c=mix(c,mix(c,ink,.3),on*smoothstep(.15,.4,gp)*SB(abs(g.y)<.35));   // too small to read: a band of tone
     // the initial: an enamel square with a gold letter
     vec3 en=mix(E_LAP*1.2,E_VER*1.1,SB(fract(h*31.)>.5));
     c=mix(c,mix(en,E_GLD*1.15,scAC(abs(isd+.08),.08,pu*4.5)),scAC(isd,0.,pu*4.5));
     c=mix(c,E_GLD*1.25,scAC(d,.09,gp)*inI);
     // the margin: a small vine of gold and red down the outer edge
     float vx=q.x-.74,vy=q.y*9.;c=mix(c,mix(E_GLD,E_VER,SB(fract(vy*.5)>.5))*.95,scAC(abs(vx-.04*sin(vy*1.6)),.012,pu)*SB(abs(q.y)<.7));
#ifndef PHONE
     float bevel=smoothstep(.949,.993,edge);
     c=mix(c,E_GLD*(.24+.65*SB(q.y>q.x)),bevel);
     c*=1.-.62*scAC(abs(edge-.902),.014,pu);
     c*=mix(1.,.32+.74*smoothstep(0.,.12,-isd),scAC(isd,0.,pu*4.5));
#endif
     col=mix(col,c,best);t=mix(t,bt,SB(best>.5));gLeafA=best;}}}
  // 8 Dec: THE ARMILLARY. Great gilt hoops of an armillary sphere stand round the book at several depths, each tilted at its own angle and slowly
  // precessing, so their near arcs pass in front of the book and their far arcs behind it; each opens at the bottom (a gilt finial at each end)
  // so it never sinks into the seal. On the face of each: gold rims, an ink channel with a scale of ticks and glyph cartouches in its own enamel
  // (lapis, vermilion, emerald, rose). Bass spreads them and tilts them further, the kick's ring of light lights them in turn from the book
  // outward, the snare turns their glyphs half round, the hats spark along the ticks. Nearer is larger and brighter, further dimmer and cooler.
  {float bT=1e9,bA=0.,bI=0.,bR=1.,bW=.2,bC=0.,bG=2.;vec3 bQ=vec3(1.),bn=vec3(0.,0.,1.),b1=vec3(1.,0.,0.),b2=vec3(0.,1.,0.);
   for(int i=SC0;i<SC_NR;i++){float fi=float(i);
    float R,hw,cg,hh=.19;vec3 n,e1,e2,C;scHoop(fi,R,hw,cg,n,e1,e2,C);vec3 a=ro-C;
    float dn=dot(rd,n),tw=-dot(a,n)/mix(dn,1e-5,SB(abs(dn)<1e-5));vec3 Qw=a+rd*tw;float rw=length(Qw);
    float aw=scAC(abs(rw-R),hw,tw/(uRes.y*SC_F)/max(abs(dn),.2))*SB(tw>.3)*SB(dot(Qw,e2)<cg*rw);
    vec3 ap=a-n*dot(a,n),dp=rd-n*dn;float A2=max(dot(dp,dp),1e-6),B2=dot(ap,dp),D2=B2*B2-A2*(dot(ap,ap)-scSq(R+hw));
    float tc=(-B2-sqrt(max(D2,0.)))/A2;vec3 Qc=a+rd*tc;
    float ac=SB(D2>0.)*SB(tc>.3)*scAC(abs(dot(Qc,n)),hh,tc/(uRes.y*SC_F))*SB(dot(Qc,e2)<cg*(R+hw));
    float twv=SCX(1e9,tw,SB(aw>0.)),useC=SB(ac>0.)*SB(tc<twv),th=SCX(twv,tc,useC),al=mix(aw,ac,useC);
    if(th<bT){bT=th;bA=al;bI=fi;bR=R;bW=hw;bC=useC;bG=cg;bQ=mix(Qw,Qc,useC);bn=n;b1=e1;b2=e2;}}
   if(bT<t){
    vec3 Q=bQ;float qn=dot(Q,bn);vec3 Qp=Q-bn*qn;float rr=max(length(Qp),1e-3);
    float ps=scAngle(dot(Q,b1)/rr,dot(Q,b2)/rr);   // the angle from the hoop's lowest point
    float ps0=acos(clamp(bG,-1.,1.)),de=(abs(ps)-ps0)*bR+9.*SB(bG>=1.);   // how far from the open end
    float cs=mix(1.,-1.,mod(bI,2.)),u=ps*bR+cs*mod(.35*uMT,630.),v=mix((rr-bR)/bW,qn/.19,bC);
    float pu=bT/(uRes.y*SC_F)/mix(max(abs(dot(rd,bn)),.2),1.,bC);
    vec3 N=mix(bn*-sign(dot(rd,bn)),Qp/rr,bC);
    vec3 jw=mix(mix(E_LAP*1.5,E_VER*1.25,SB(bI==1.)),mix(E_MAL*1.4,E_ROS*1.5,SB(bI==3.)),SB(bI>=2.));
    // the face: gold ground, raised rims, the ink channel with ticks and cartouches
    float av=abs(v),pv=pu/bW;
    float rim=scAC(abs(av-.82),.09,pv),chan=scAC(av,.56,pv)*(1.-bC)*smoothstep(.12,.35,abs(dot(rd,bn)));   // seen edge-on a hoop is a gold edge
    float cell=floor(u/1.05),fu=(fract(u/1.05)-.5)*1.05,isG=SB(mod(cell,2.)<.5);
    float hcell=h21(vec2(cell,bI*7.+3.));
    vec2 gq=rot(PI*gSn+PI*SB(hcell>.5))*vec2(fu,v*bW)/(bW*1.1);
    float gd=scGL(gq,hcell);
    float tk=fract(u/.21)-.5,tick=scAC(abs(tk)*.21,.018,pu)*SB(v>.05)*(1.-isG)*(1.-smoothstep(.012,.03,pu));
    float spark=gHatE*SB(h21(vec2(floor(u/.21),bI))>.6);
    float car=scAC(max(abs(fu)-.36,av*bW-.15),0.,pu)*isG;
    float dif=max(dot(N,Ld),0.),spc=pow(max(dot(reflect(rd,N),Ld),0.),14.);
    vec3 gold=(E_GLD*(.3+.8*dif)+vec3(1.,.9,.7)*spc*.9)*(1.+.35*gBassS+.45*exp(-uP3.w*5.)*SB(uP3.w<1.));   // the bass warms the hoops, the kick lights them
    vec3 rc=gold*(.75+.35*rim);
    vec3 ink=mix(E_INK*1.6,jw*.22,.5)*(.6+.5*dif);
    // 9 Dec: the channel is enamel (lapis, vermilion, emerald), the cartouches black with gold glyphs; a crisp bright gilt edge and an ink line
    // inside it, so the hoops stand off everything behind them
    rc=mix(rc,jw*(.4+.55*dif)*(1.+1.5*gSnareE),chan);   // the snare flares the enamel
    rc=mix(rc,mix(E_INK*1.4,jw*.12,.3),car*chan);
    rc=mix(rc,E_INK,scAC(abs(av-.885),.022,pv)*(1.-bC));
    rc=mix(rc,(E_GLD*(1.35+.5*dif)+vec3(.3,.24,.12)*spc)*(1.+.7*gHatE),scAC(abs(av-.955),.045,pv)*(1.-bC));
    rc=mix(rc,E_GLD*(1.1+.3*dif+.8*gSnareE),scAC(gd,.07,pu/(bW*1.1))*car*chan*(1.-smoothstep(.02,.05,pu)));
    rc=mix(rc,mix(E_GLD*1.15,vec3(1.5,1.35,1.05),spark),tick*chan);
    // the rim wall: a row of gold beads
    rc=mix(rc,gold*1.25,bC*scAC(length(vec2(fract(u/.19)-.5,0.)*.19+vec2(0.,qn)),.05,pu)*(1.-smoothstep(.015,.035,pu)));
    rc=mix(rc,jw*(.35+.5*dif)*(1.+1.5*gSnareE),bC*scBox(abs(qn),0.,.06,pu));
    rc=mix(rc,E_INK,bC*scBox(abs(qn),.06,.085,pu));
    // the finials at the open ends
    float fin=scAC(length(vec2(de-.22,v*bW)),.2,pu)*SB(de<.5);
    rc=mix(rc,E_GLD*(.45+1.1*dif)+vec3(1.,.9,.7)*spc,fin);
    // the kick's ring of light (it leaves the book with the floor's ring and reaches each hoop in turn)
    float ka=uP3.w,rf=5.6+30.*ka;rc+=E_GLD*1.3*exp(-scSq((bR-rf)*.5))*exp(-ka*1.6)*SB(ka<1.4)*(1.-chan*.6);
    // nearer is brighter and warmer, further dimmer and cooler
#ifndef PHONE
    // The central enamel sits below two oppositely bevelled gold rails.
    // The radial normal turns the reflection along each hoop as it orbits.
    float rake=dot(Qp/rr,Ld);
    float rail=scWire((av-.765)*4.35*sign(v)*clamp(rake*4.,-1.,1.));
    float trough=.17+.77*(1.-min(v*v*2.7,1.))+.16*v+.17*gMidS;
    float curve=mix(rail,trough,chan);
    float wallLight=.24+.44*scWire(v)+.38*dif;
    rc*=mix(curve,wallLight,bC)*(.76+.26*rake+.23*gHighS);
    // On the edge too: cut the central channel into the side of the band.
    rc*=1.-.86*scAC(abs(av-.47),.052,pv)*bC;
#if HD>=1
    float fine=smoothstep(.64,1.7,uDetail)*(1.-smoothstep(.014,.043,pu));
    // Opposed graver marks in the two rails, and rosettes at the ticks.
    float inc=abs(fract(u*5.+av*1.45)-.5);
    float knurl=scAC(inc,.115,pu*5.)*scBox(av,.61,.84,pv);
    rc*=1.-.71*knurl*fine;
    float rosette=abs(fu)/.13+abs(v+.15)/.27;
    rc=mix(rc,E_GLD*(.82+.55*gHatE),scAC(abs(rosette-.73),.13,pu*8.)*chan*(1.-isG)*fine);
#endif
#endif
    float dep=smoothstep(gDist*.5,gDist*1.7,bT);
    rc*=mix(1.15,.5,dep);rc=mix(rc,rc*vec3(.72,.86,1.25),.7*dep);
    float aR=bA*smoothstep(1.6,4.,bT);   // 9 Dec: a hoop fades before it can reach the lens (was 1 to 3.2)
    col=mix(col,rc,aR);t=SCX(t,bT,SB(aR>.5));gLeafA=max(gLeafA,aR);}}
  // 8 Dec: GOLD MOTES in the air at three heights round the book: crisp points, larger and brighter the nearer they are, a few in the jewel
  // colours; the hats make them sparkle, the kick's light passes through them outward; they slip aside before they reach the lens
  for(int i=SC0;i<3;i++){float fi=float(i),H=bx.z+.9+2.7*fi,tp=(H-ro.z)/rd.z,ang=mix(1.,-1.,mod(fi,2.))*mod(.008*uMT*(1.+.4*fi),TAU);
   vec2 at=rot(ang)*(ro.xy+rd.xy*tp),ci=floor(at/1.7);float h=h21(ci+fi*31.7+.5);
   vec2 mc=(ci+.3+.4*vec2(h,fract(h*17.3)))*1.7;
   vec3 M=vec3(rot(-ang)*mc,H+.12*sin(uTime*.6+h*30.));
   float tm=dot(M-ro,rd),dR=length(cross(M-ro,rd)),rad=.045+.05*fract(h*7.7),mpu=max(tm,.01)/(uRes.y*SC_F);
   float cov=scAC(dR,rad,mpu)*SB(h<.32-.2*gFarK)*SB(tp>0.)*SB(tm>.5)*SB(tm<t)*smoothstep(1.2,3.,tm);
   if(cov>0.){float k=fract(h*5.9),ka=uP3.w,kf=exp(-scSq((length(M.xy)-5.6-30.*ka)*.5))*exp(-ka*1.6)*SB(ka<1.4);
    vec3 mcol=mix(E_GLD*1.25,mix(mix(E_LAP*2.,E_VER*1.6,SB(k>.93)),E_MAL*1.8,SB(k>.96)),SB(k>.9));
    mcol*=(1.+2.2*gHatE*SB(fract(h*13.1)>.5)+1.5*kf+.6*gHighS)*mix(1.1,.5,smoothstep(gDist*.5,gDist*1.6,tm));
    mcol=mix(mcol,vec3(1.6,1.45,1.15),scAC(dR,rad*.4,mpu)*.7);   // a bright core
#ifndef PHONE
    vec3 off=ro+rd*tm-M;
    mcol*=.24+.59*sqrt(max(0.,1.-scSq(dR/rad)))+.5*max(0.,dot(off,Ld)/rad);
#endif
    col=mix(col,mcol,cov);t=SCX(t,tm,SB(cov>.5));gLeafA=max(gLeafA,cov);}}
  // 9 Dec: THE NEAR LAYER. Large tablets of enamel and gold, and flakes of gold leaf, hang in the air close to the eye: on a plane a little over
  // half way from the book up to the camera (a second, nearer one at Native), anchored to the world, so as the camera drifts they sweep past
  // much faster than the book (the strongest parallax in the scene). They keep to the edges of the frame, never over the book. Crisp, with
  // an ink rim. The snare flips every tablet to its other face (a gold face with an ink glyph), the kick lights their gold frames, the hats
  // run a glint round them, the bass lifts them.
  {float D=max(gCam.z-gTg.z,.4),kf=exp(-uP3.w*4.)*SB(uP3.w<1.);
   for(int i=SC0;i<SC_NN;i++){float fi=float(i);
    float Hn=gTg.z+D*(.52+.17*fi+.03*gBassS),tp=(Hn-ro.z)/rd.z;
    vec2 at=(ro.xy+rd.xy*tp)/D;
    float ang=mix(1.,-1.,fi)*mod(.005*uMT,TAU);
    vec2 aq=rot(ang)*at,ci=floor(aq/.3);float h=h21(ci+fi*17.3+3.1),h2=fract(h*41.7),h3=fract(h*13.3);
    vec2 cc=(ci+.5+.2*(vec2(h2,h3)-.5))*.3,cw=rot(-ang)*cc;
    float flake=SB(fract(h*7.3)<.28),occ=SB(h<mix(.55,.3,gFarK)*(1.-.55*smoothstep(1.,2.2,uZoom)));
    // each one faces the eye (a card held up in the air), tilted a little, and swings round its upright on the snare
    vec3 M=vec3(cw*D,Hn+D*.012*sin(.5*uTime+h*30.));float dn=dot(rd,gFw),tb=dot(M-ro,gFw)/mix(dn,1e-4,SB(abs(dn)<1e-4));
    vec3 Q=ro+rd*tb-M;vec2 lq=rot((h3-.5)*.9+.1*sin(.3*uTime+h*20.))*vec2(dot(Q,gRt),dot(Q,gUp))/D;
    float fs=floor(gSn)+smoothstep(.12,.88,fract(gSn)),turn=PI*fs+.6*sin(.7*uTime+h*9.)*flake;
#ifndef PHONE
    // The frame has a real edge during the flip. Project the front and
    // back of a shallow slab, retaining the centre and snare timing.
    turn+=(1.-flake)*(.27+.09*sin(uTime*.36+h*21.))*mix(-1.,1.,step(.5,h2));
#endif
    float cf=cos(turn),
         bk=SB(cf<0.),ac=max(abs(cf),.06);
    vec2 hs=mix(vec2(.05,.066),vec2(.022,.017),flake)*(.8+.4*fract(h*5.3));
    float pu=tb/(uRes.y*SC_F)/D;
#ifndef PHONE
    float lip=.010*sin(turn)*(1.-flake)*sign(cf);
    lq.x-=lip;
#endif
    vec2 fq=vec2(lq.x/ac,lq.y),hz=vec2(hs.x*ac,hs.y);
    vec2 bq=abs(lq)-hz+.008;float sdT=length(max(bq,0.))+min(max(bq.x,bq.y),0.)-.008,sdF=max(dot(abs(lq),vec2(.8*ac,.6))-hs.x*ac,abs(lq.x+.35*ac*lq.y)-hs.x*.85*ac);
    float sd=mix(sdT,sdF,flake);
    // keep to the outer band of the frame: where its centre falls on the screen (p units, half height .5)
    vec3 mc=M-ro;vec2 sp=vec2(dot(mc,gRt),dot(mc,gUp))/max(dot(mc,gFw),.01)*SC_F;
    occ*=SB(tb>.3)*SB(tb<t)*smoothstep(.9,1.05,length(sp/vec2(.66,.4)));
#ifndef PHONE
    float wall=clamp(-sign(lip)*lq.x-hz.x,0.,2.*abs(lip));
    float wsd=max(abs(lq.x+lip)-hz.x-abs(lip),abs(lq.y)-hz.y+.003);
    float sideT=scAC(wsd,0.,pu)*(1.-flake)*occ;
    if(sideT>0.){
      float ribs=scAC(abs(wall-abs(lip)),.0015,pu);
      col=mix(col,mix(E_GLD*.26,E_GLD*(.88+.45*gHatE),ribs),sideT);
      gLeafA=max(gLeafA,sideT);
    }
#endif
    float aO=scAC(sd,.007,pu)*occ,a=scAC(sd,0.,pu)*occ;
    if(aO>0.){float kk=floor(fract(h*31.)*3.),sh=.6+.4*abs(cf);
     vec3 en=mix(mix(E_LAP*1.5,E_VER*1.1,SB(kk==1.)),E_MAL*1.35,SB(kk==2.))*(1.+.9*gSnareE);
     vec3 gl=E_GLD*(.8+.45*sh)*(1.+.3*gBassS);
     vec2 g=fq/(hs.y*1.05);float gd=scGL(g*1.9,fract(h*3.7+.5*bk))/1.9,gc=scAC(gd,.045,pu/(hs.y*1.05));
     float rg=abs(length(g)-.36),gr=scAC(rg,.03,pu/(hs.y*1.05));
     float e=-sd;   // depth inside the edge
     // the front: enamel lit from above, a gold glyph with an ink rim (it glows with the mids); the back: black lacquer, a gold glyph, a
     // vermilion or lapis rule. Both: a gold frame, an ink line, a thin gold inner rule with a dot in each corner
     float gcO=max(scAC(gd,.1,pu/(hs.y*1.05)),scAC(rg,.07,pu/(hs.y*1.05)));
     vec3 tc=mix(en*sh*(.8+.35*smoothstep(.05,-.05,fq.y)),E_INK*1.6+en*.06,bk);
#ifndef PHONE
     vec2 local=fq/hs;
     float window=1.-smoothstep(.02,.23,abs(dot(local,vec2(.93,.38))+.32-.24*gLt));
     tc*=clamp(.83+.45*local.y-.31*local.x-.32*dot(local,local),.18,1.28)
        +window*(.42+.67*gHighS);
#endif
     tc=mix(tc,E_INK*.8,gcO*(1.-bk)*.85);
     tc=mix(tc,gl*(1.15+.7*gMidS),max(gc,gr));
#ifndef PHONE
     // The ring is a raised setting. Interrupted rays spring from it, tucked
     // beneath the inner gold rule, leaving a quiet field around the letter.
     float radius=length(g),gp=pu/(hs.y*1.05);
     tc*=1.-.82*scAC(abs(radius-.431),.017,gp);
#if HD>=1
     float fine=smoothstep(.64,1.75,uDetail)*(1.-smoothstep(.017,.05,gp));
     float polar=scAngle(fq.y,fq.x)/TAU;
     float an=polar*mix(12.,16.,step(.5,h2));
     float ray=abs(fract(an)-.5)*radius;
     float tip=.51+.088*mod(floor(an),2.);
     float spoke=scAC(ray,.042,gp*2.5)*scBox(radius,.452,tip,gp);
     float pearl=scAC(length(vec2(ray*.45,radius-tip)),.023,gp);
     tc=mix(tc,E_INK,scAC(ray,.074,gp*2.5)*scBox(radius,.445,tip,gp)*fine);
     tc=mix(tc,gl*(.87+.55*gHighS),max(spoke,pearl)*fine*(1.-bk*.42));
     // A small diamond, cut once either side of the emblem.
     vec2 kite=abs(g)-vec2(.023,.666);
     float loz=abs(kite.x)+abs(kite.y)*.72;
     tc=mix(tc,E_INK,scAC(loz,.095,gp)*fine);
     tc=mix(tc,gl*(.81+.52*sign(kite.y)),scAC(loz,.066,gp)*fine);
     tc*=1.-.9*scAC(abs(gd-.024),.006,gp)*fine*gc;
#endif
     float gd0=min(gd/.045,rg/.03);
     float depth=1.-smoothstep(.2,1.1,gd0);
     tc*=mix(1.,.08+.53*depth+.19*g.y,max(gc,gr));
     tc*=1.-.78*scAC(abs(e-.014),.003,pu);
#endif
     vec2 ce=hz-abs(lq);float ir=min(ce.x,ce.y);
     tc=mix(tc,mix(gl*.95,en*1.3,bk),scBox(ir,.017,.021,pu));
     tc=mix(tc,gl*1.2,scAC(length(ce-.019),.0045,pu)*SB(min(ce.x,ce.y)>.01));
     tc=mix(tc,E_INK,scBox(e,.007,.012,pu));
     tc=mix(tc,gl*(1.05+1.3*kf+.9*gHatE),scBox(e,0.,.007,pu));   // the gold frame (the kick lights it, the hats shimmer it)
#if HD>=1 && !defined(PHONE)
     float gpos=fract(polar-gHw*.125+h);
#else
     float gpos=fract(scAngle(fq.y,fq.x)/TAU-gHw*.125+h);
#endif
     tc+=vec3(1.,.9,.7)*1.4*gHatE*exp(-scSq((gpos-.5)*14.))*scBox(e,0.,.007,pu);   // a glint runs round the frame on the hats
     vec3 lf=E_GLD*(.85+.5*smoothstep(-.6,.6,sin((fq.x*2.+fq.y)/hs.x*2.5+h*20.)))*(1.+.8*kf);   // gold leaf: crinkled facets
#ifndef PHONE
     float across=mix(-sign(lq.x),sign(lq.y),step(ce.y,ce.x));
     tc*=mix(1.,scWire((e/.0035-1.)*across)*(.65+.3*across),scBox(e,0.,.007,pu));
     lf*=.38+.63*smoothstep(-.27,.31,dot(local,vec2(.58,.81)));
#endif
     tc=mix(tc,mix(lf,E_GLD*1.6,scBox(e,0.,.004,pu)),flake);
     col=mix(col,E_INK,(aO-a)*.9);col=mix(col,tc,a);t=SCX(t,tb,SB(a>.5));gLeafA=max(gLeafA,aO);}}}
#if SC_QUILL
  {float tq;vec4 qc=scQuill(ro,rd,pal0,tq);float qv=SB(tq<t+.02);col=col*(1.-qc.a*qv)+qc.rgb*qv;}
#endif
  // warm cathedral lamplight pool over the Great Book & Great Seal; cosmic indigo-obsidian atmospheric perspective receding across the amphitheater
  {float bs=gBassS,sa=uP4.w,se=length(P.xy)-SC_R0+3.-sa*30.;
   col*=mix(.4+.75*exp(-dot(P.xy,P.xy)/(220.*(1.+.4*bs))),1.,gLeafA)*(1.+.22*smoothstep(0.,.03,sa)*exp(-se*se*.07)*exp(-sa*2.0)*SB(sa<1.8));
   // a hanging lamp swings slowly over the book: its warm pool wanders across the vellum and the seal, brighter with the bass, a flare on the kick
   vec2 lp=vec2(7.*sin(.02*uMT+.12*uP3.z+1.3),4.2*sin(.03*uMT+.19*uP3.z+.4));float lpo=exp(-dot(P.xy-lp,P.xy-lp)/(8.+6.*gMidS));   // the mids swing it
   col*=1.+lpo*vec3(.55,.42,.24)*(.5+.5*bs+1.2*exp(-uP3.w*4.)*SB(uP3.w<1.));}
  vec3 atmo=mix(gD0*.4,vec3(.012,.010,.034),.6);
  col=mix(col,atmo,smoothstep(gDist*1.5,gDist*5.,t)*.4);
  // v28b: beyond the library the bowl dissolves into a deep starry void, with faint gold glyphs adrift far away (fixed to the world's
  // directions, so they turn with the camera like a sky)
  {float vw=smoothstep(13.,25.,length(P.xy))*(1.-gLeafA);
   if(vw>0.){float az=scAngle(rd.y,rd.x)+.004*uTime,ev=rd.z;vec2 sp=vec2(az,ev*1.6);float apu=1./(uRes.y*SC_F);
    vec3 vc=vec3(.008,.009,.03)+vec3(.035,.012,.06)*smoothstep(.45,.9,scNoise(sp*3.+3.))+vec3(.0,.02,.04)*smoothstep(.5,.95,scNoise(sp*5.-7.));
    vec2 sg=sp*55.,si=floor(sg);float sh=h21(si+1.7),tw=.6+.4*sin(uTime*(1.+3.*sh)+sh*40.);
    vc+=mix(vec3(.9,.8,.6),vec3(.6,.75,1.),fract(sh*7.))*scAC(length(fract(sg)-.5-.3*(vec2(sh,fract(sh*13.))-.5)),.07,apu*55.)*SB(sh>.86)*tw*1.4;
    vec2 gg=sp*7.,gi=floor(gg);float gh=h21(gi+9.3);
    float gd=scGL((fract(gg)-.5)*1.6,gh);
    vc=mix(vc,mix(E_GLD,vec3(.3,.7,1.),SB(fract(gh*5.)>.7))*(.35+.2*sin(uTime*.5+gh*30.)),scAC(gd,.06,apu*7.*1.6)*SB(gh<.22));
    // 8 Dec: far below the library, between it and the stars, the great star map of the chamber's floor: an astrolabe of lapis and dim gold
    // circles, spokes and a band of cells, turning slowly; it slides against the near tiers and the stars as the camera moves
    {float tz=(-70.-ro.z)/rd.z;vec2 dq=ro.xy+rd.xy*tz;float dr=length(dq),da=scAngle(dq.y,dq.x)+mod(.004*uMT,TAU),dpu=tz/(uRes.y*SC_F)/max(-rd.z,.25);
     float cr=abs(fract(dr/10.)-.5)*10.,sp=abs(fract(da/TAU*24.)-.5)*TAU/24.*dr,band=SB(abs(dr-45.)<3.);
     float cl=abs(fract(da/TAU*72.)-.5)*TAU/72.*dr;
     float ln=max(max(scAC(cr,.12,dpu),scAC(sp,.08,dpu)*SB(fract(dr/20.)<.5)),scAC(cl,.1,dpu)*band)*(1.-smoothstep(.2,.5,dpu))*smoothstep(140.,70.,dr);
     vc=mix(vc,mix(vec3(.1,.2,.55),E_GLD*.55,min(SB(fract(dr/30.)<.34)+band*.6,1.))*.6,ln);}
    // 9 Dec: THE FAR ARCHITECTURE. Round the chamber, far beyond the library, stand tall stacks of tablets in every other bay, a ring of pillars
    // falling away into the dark: small, dim and cool, each tablet an enamel in a dim gold frame (a glyph on it when near enough to read)
    {vec2 o=ro.xy,d=rd.xy;float Rf=38.,a2=max(dot(d,d),1e-6),b2=dot(o,d),c2=dot(o,o)-Rf*Rf,tf=(-b2+sqrt(max(b2*b2-a2*c2,0.)))/a2;
     float zf=ro.z+rd.z*tf;vec2 hp=o+d*tf;float fa=scAngle(hp.y,hp.x)+mod(.002*uMT,TAU),fpu=tf/(uRes.y*SC_F);
     float u=fa/TAU*80.,bay=floor(u),fu=(fract(u)-.5)*TAU*Rf/80.,tz=zf/2.2,row=floor(tz),fz=(fract(tz)-.5)*2.2;
     float hh=h21(vec2(bay,row)+5.7),kk=floor(hh*3.),lod=1.-smoothstep(.12,.4,fpu);
     vec3 en=mix(mix(E_LAP*1.3,E_VER*.95,SB(kk==1.)),E_MAL*1.2,SB(kk==2.));
     float tab=scBox(fu,-1.2,1.2,fpu)*scBox(fz,-.85,.85,fpu),inn=scBox(fu,-.98,.98,fpu)*scBox(fz,-.64,.64,fpu);
     vec3 fc=mix(E_GLD*.55,en*.75,inn);
     fc=mix(fc,E_GLD*.7,scAC(scGL(vec2(fu,fz)*.6,hh),.07,fpu*.6)*inn*lod*SB(hh>.3));
     fc=mix(E_GLD*.18+en*.3,fc,lod);
     float on=SB(mod(bay,2.)<.5)*SB(tf>0.)*SB(zf<6.)*smoothstep(-70.,-25.,zf);
     fc*=vec3(.62,.74,1.12)*(.3+.35*smoothstep(-60.,0.,zf));
     vc=mix(vc,fc,tab*on);
     vc=mix(vc,E_GLD*.35,scBox(zf,6.,6.5,fpu)*SB(tf>0.));}   // a dim gilt cornice over the pillars
    col=mix(col,vc,vw);}}
#if HD>=2
  if(gFlight+gBreak>.02)col=scAirOld(ro,rd,t,col,pal0);   // the old flight (the moth of plate 11 circling the book on a drop, books flying in a breakdown): Cinema and up, for load time
#endif
  return col;
}
void realm(){
  vec2 p=scr();
  uint noteCode=uint(uM2[2][2])>>11;
  gPitch=float(noteCode&127u)/127.;
  gNote=float((noteCode>>7)&63u)/63.;
  float z=max(uZoom,.05);
  gPx=1./(uRes.y*z);gLt=.55*sin(uP3.z);gPress=1.;gE0=vec2(0.);gE1=vec2(0.);gSc=1.;
  // unpack all 6 silky liquid-damped CYMA-style audio envelopes (65-85 ms attack, 280-440 ms release)
  gHighS=fract(uP1.x);
  {uint ek=uint(uP5.w+.5);gKickE=float((ek>>16)&255u)/255.;gSnareE=float((ek>>8)&255u)/255.;gHatE=float(ek&255u)/255.;}
  {uint ep=uint(uM2[2][1]);gBassS=float((ep>>6)&511u)/511.;gMidS=float((ep>>15)&511u)/511.;}
  float dk=1.-.3*clamp(uDrop,0.,1.);gGoldK=.76+.26*gBassS*dk;gInkK=min(.76+.24*gMidS*dk,1.);gRk=fract(uP2.w)*8.;gSn=fract(uP2.y)*2.;gHw=fract(uP1.z)*8.;gFp=mod(floor(uP5.z),512.)/512.;gTen=fract(uP5.z);gLeaves=mod(floor(uP5.z/512.),8.);gPlateBar=floor(uP5.z/4096.);gHats=gHatE;gBreak=floor(uM1[1].y/4194304.)/3.;gMode=int((uint(uM2[0][0])>>12)&3u);
  {int pal0=int(uint(uM2[0][0])>>6&15u);gD0=scDesk(pal0);gP0=scPanel(pal0);gR0=scRubric(pal0);gS0=scSecondPigment(pal0);gV0=scVellum(pal0);}
  gLF=1.9+.16*sin(.23*uTime)+.08*sin(.41*uTime+1.3);   // 8 Dec: the book floats over the seal and rises and falls slowly
  // 9 Dec: the open leaves breathe with the bass (the gutter deepens, the leaves bow up out of it); the two stacks of leaves are unequal and
  // shift as leaves turn; far away (zoom under about 0.4) the frame is organised: fewer loose things in the air, a darker field round the book
  gBr=1.+1.25*gBassS;
  {float stk=floor(uP3.y*.5)/100.;gStkL=.003+.02*stk;gStkR=.003+.02*(1.-stk);}
  gFarK=1.-smoothstep(.17,.42,z);
  gCC=vec2(0.);gOrg=vec2(0.);gTurn=abs(uP5.y);gTurnR=SB(uP5.y>0.);gRot=uM1[2].z;
  // impacts: a strong arrival grows the initial over the page; a real drop throws the old opening up in fragments (tension lifts them first)
  {float ia=uP4.x,cls=uP4.y*exp(.35*min(ia,6.)),ex=SB(cls>1.5)*SB(ia<3.),te=clamp(ia/2.6,0.,1.),tE=1.-(1.-te)*(1.-te),tn=smoothstep(.3,1.,gTen);
   gGrow=SB(cls>.7)*SB(cls<1.5)*smoothstep(0.,.8,ia)*smoothstep(7.,4.,ia);gFrX=ex;gFlight=ia*SB(ex>.5);
   gFrH=mix(.05*tn,.04+1.1*tE,ex)*max(ex,SB(tn>0.));gFrS=mix(1.+.02*tn,1.+1.9*tE,ex);gFrA=mix(.1*tn,6.*tE,ex);gFrZ=mix(.96,1.-te*te,ex);}
  // the camera orbits a point on the great book: distance from the zoom, elevation and azimuth from the scene
  {float az=uM1[2].x,el=uM1[2].y;gDist=SC_D0/min(z,.6)*pow(.6/min(z,.6),-.58)*min(.6/z,1.);
   // Fit the spread to a narrow screen at reading distance. Pinching in still follows the nib.
   float overview=(1.-smoothstep(.84,1.60,z))*clamp(1.-uRes.x/uRes.y,0.,1.);
   float fit=1.+overview*max(0.,1.60*uRes.y/uRes.x-1.);
   gDist*=fit;gPx*=fit;
   vec3 tg=vec3(vec2(uM2[1][1],uM2[1][2])*(1.-.85*overview),SC_TH*SC_GS);gTg=tg;
   gCam=tg+gDist*vec3(sin(az)*cos(el),-cos(az)*cos(el),sin(el));
   gFw=normalize(tg-gCam);gRt=normalize(cross(gFw,vec3(0.,0.,1.)));gUp=cross(gRt,gFw);}
#if SC_QUILL
  // the quill: its nib on the main hand's pen (packed by the scene), leaning to the right of the view, rocking with every letter; it lifts away
  // for a turning leaf and for flying fragments
  // v28: the nib's place is worked out here from the line, the cell and the filler (the same table as SCRIBE_LAY in helpers.js): it writes
  // along the line with a small loop for every letter, runs out the filler at the line's end, and on the next beat swoops back, lifted
  {float lay=float((uint(uM2[0][0])>>3)&7u),l=floor(uP1.x),ce=uP1.y,fl=uP1.w;
   vec2 pa=scPenAt(lay,l,ce,fl),pb=scPenAt(lay,max(l-1.,0.),99.,-1.);
   float sw=smoothstep(0.,.7,ce)*SB(fl<0.)+SB(fl>=0.),swoop=(1.-sw)*SB(l>0.);
   vec2 pn=mix(pb,pa,mix(1.,sw,SB(l>0.)));
   float rk=ce*TAU;pn+=(1.-swoop)*SB(fl<0.)*vec2(.0055*sin(rk*1.5),.0075*cos(rk*1.5+.7));
   float up=max(gTurnR*smoothstep(0.,.14,gTurn)*(1.-smoothstep(.88,1.,gTurn)),smoothstep(.06,.3,gFrH));
   gQT=vec3(SC_GS*(.535+pn.x),SC_GS*pn.y,SC_TH*SC_GS+10.*up+.9*sin(PI*min(swoop*1.4,1.))*swoop+.03*abs(sin(rk*1.5)));gQL=4.6;
   gQA=normalize(vec3(0.,0.,1.)+gRt*(.46+.08*sin(rk))+vec3(normalize(gFw.xy),0.)*(.16+.05*cos(rk)));}
#endif
#if SC_SS>1
  vec3 acc=vec3(0.);
  for(int ss=SC0;ss<SC_SS;ss++){
    float fs=float(ss)+.5,a0=fs*2.399963;vec2 po=vec2(cos(a0),sin(a0))*sqrt(fs/float(SC_SS))*.7/uRes.y;
    acc+=scView(p+po);
  }
  vec3 col=acc/float(SC_SS);
#else
  vec3 col=scView(p);
#endif
  // Silky 6-band liquid-damped alchemical material illumination (sub_bass, kick, mids, snare, hats, highs — 100% smooth, zero strobe/washout)
  {float mx=max(col.r,max(col.g,col.b)),mn=min(col.r,min(col.g,col.b)),sat=(mx-mn)/max(mx,1e-3),gr=col.g/max(col.r,1e-3);
   float warm=smoothstep(.55,.74,sat)*step(col.b,col.g)*step(col.g,col.r),gold=warm*step(.5,gr),red=warm*(1.-step(.42,gr));
   float blu=smoothstep(.36,.58,sat)*step(col.r,col.b)*step(col.g,col.b),grn=smoothstep(.32,.54,sat)*step(col.r,col.g)*step(col.b,col.g);
   // gold to the bass and the kick, vermilion to the snare, lapis to the hats, malachite to the highs (each a share, never the whole frame)
   float bs=gBassS,md=gMidS,kk=exp(-uP3.w*6.)*SB(uP3.w<1.),snr=exp(-uP4.w*5.)*SB(uP4.w<1.),hat=gHatE,hi=gHighS;
#ifdef PHONE
   col*=1.+(.12*bs+.45*kk)*gold+(.6*snr)*red+(.7*hat)*blu+(.45*hi)*grn;
#else
   // Dark lapis and wine keep the original dye. The extra light catches
   // the enamel marks and metal, with a low-light reflection on dim brass.
   float enamel=clamp((mx-.18)*3.,0.,1.);
   float brass=(1.-smoothstep(.02,.27,uSwell))*max(0.,2.3-2.9*mx);
   // In silence keep the gallery visible outside the illuminated leaves.
   float gallery=.32*(1.-smoothstep(.02,.24,uSwell+md+hi))*(1.-lOn)/(mx+.048);
   // Let the gilt rules fall back into shadow as the mids bring the wet
   // writing forward. Preserve the colour of the metal through the change.
   col*=1.+(.41*bs+.48*kk+.24*gKickE+.39*hat+.38*gSnareE+brass-.63*md)*gold
        +(.6*snr+(.61*gSnareE+.38*md)*enamel)*red
        +.70*hat*blu+(.75*hi+.46*md)*grn+gallery;
#endif
   float cool=1.-step(max(col.g,col.b),col.r),ang=1.*md*smoothstep(.32,.58,sat)*cool*(1.-gold),ca=cos(ang),sa=sin(ang);
   vec3 k=vec3(.57735);col=col*ca+cross(k,col)*sa+k*dot(k,col)*(1.-ca);col=max(col,0.);}
  // a drop raises every band at once and the engine adds its own flash: hold the page back a little so the flash does not wash it pale
  {float dr=clamp(uDrop,0.,1.);col=max(col,0.)*(1.-.28*dr*dr);}
  // Compress the brightest ridges without lifting the paper or the night sky.
  {float mxC=max(col.r,max(col.g,col.b));
#ifdef PHONE
   float over=max(mxC-.84,0.);
   float sMx=mix(mxC,.84+.16*over/(.16+over),SB(mxC>.84));
#else
   // Keep a longer shoulder for the highest ridges on the gilding.
   float over=max(mxC-.68,0.);
   float sMx=min(mxC,.68)+.32*over/(.32+over);
#endif
   col*=sMx/max(mxC,1e-4);}
  fragColor=vec4(col,0.);
}
`;

