const R_TYKES = `
#define TY_NPAL 12
const vec3 TYQ[96]=vec3[96](
  vec3(0.0110,0.0052,0.0369),vec3(0.8070,0.0194,0.0437),vec3(0.0086,0.3663,0.1022),vec3(0.9301,0.4564,0.0116),vec3(0.0232,0.0908,0.7454),vec3(1.0000,0.8714,0.6038),vec3(0.8879,0.4678,0.0232),vec3(0.2542,0.0048,0.0273),
  vec3(0.0232,0.0030,0.0130),vec3(1.0000,0.0356,0.0176),vec3(1.0000,0.2542,0.0060),vec3(0.0065,0.5210,0.3813),vec3(0.1946,0.0319,0.8879),vec3(1.0000,0.8963,0.7011),vec3(0.9216,0.5395,0.0423),vec3(0.1946,0.0040,0.0423),
  vec3(0.0070,0.0030,0.0513),vec3(1.0000,0.0273,0.2462),vec3(0.0000,0.4793,0.9131),vec3(1.0000,0.6584,0.0000),vec3(0.1946,0.0452,1.0000),vec3(1.0000,0.8879,0.7454),vec3(1.0000,0.5841,0.0452),vec3(0.1441,0.0030,0.0685),
  vec3(0.0018,0.0194,0.0452),vec3(1.0000,0.1022,0.0137),vec3(0.0000,0.4342,0.2502),vec3(1.0000,0.7529,0.0742),vec3(0.7454,0.0152,0.2542),vec3(1.0000,0.9047,0.6724),vec3(0.9301,0.5841,0.0648),vec3(0.2542,0.0052,0.0296),
  vec3(0.0033,0.0052,0.0343),vec3(0.0467,0.1022,0.9911),vec3(0.0000,0.6939,0.4793),vec3(1.0000,0.0782,0.3663),vec3(1.0000,0.4508,0.0000),vec3(0.9047,0.8714,1.0000),vec3(1.0000,0.6376,0.1329),vec3(0.1022,0.0030,0.1119),
  vec3(0.0423,0.0018,0.0080),vec3(1.0000,0.0086,0.0578),vec3(0.0000,0.3813,0.1812),vec3(1.0000,0.2747,0.4397),vec3(0.0130,0.2462,0.7835),vec3(1.0000,0.9216,0.8550),vec3(0.9047,0.5583,0.0545),vec3(0.1946,0.0030,0.0194),
  vec3(0.0080,0.0018,0.0452),vec3(0.3916,0.8714,0.0000),vec3(1.0000,0.0000,0.5776),vec3(0.0000,0.6867,1.0000),vec3(1.0000,0.1946,0.0000),vec3(0.9647,1.0000,0.7454),vec3(1.0000,0.7529,0.0685),vec3(0.1119,0.0030,0.1441),
  vec3(0.0242,0.0060,0.0024),vec3(0.6939,0.0648,0.0048),vec3(0.8879,0.3968,0.0000),vec3(0.0284,0.3419,0.0578),vec3(0.2307,0.1119,0.9301),vec3(1.0000,0.8796,0.6240),vec3(0.8148,0.4621,0.0423),vec3(0.1946,0.0075,0.0052),
  vec3(0.0012,0.0137,0.0331),vec3(0.0000,0.3916,0.8070),vec3(1.0000,0.1470,0.0356),vec3(0.9301,0.6308,0.0006),vec3(0.2705,0.0262,0.7605),vec3(0.8228,0.9734,1.0000),vec3(1.0000,0.6584,0.1022),vec3(0.1946,0.0052,0.0513),
  vec3(0.0168,0.0030,0.0452),vec3(0.5395,0.0091,0.1046),vec3(0.2016,0.0742,1.0000),vec3(0.0000,0.5210,0.3763),vec3(1.0000,0.4072,0.0000),vec3(1.0000,0.8714,0.9216),vec3(1.0000,0.6240,0.1022),vec3(0.1022,0.0030,0.0423),
  vec3(0.0052,0.0103,0.0685),vec3(1.0000,0.0467,0.0000),vec3(1.0000,0.6724,0.0000),vec3(0.0000,0.5776,0.0865),vec3(0.6654,0.0000,0.9473),vec3(1.0000,0.9387,0.7529),vec3(1.0000,0.5906,0.0212),vec3(0.2542,0.0030,0.0130),
  vec3(0.0030,0.0232,0.0232),vec3(1.0000,0.0742,0.1529),vec3(0.0273,0.5520,0.4678),vec3(1.0000,0.5210,0.0000),vec3(0.1144,0.0048,0.3467),vec3(0.8796,1.0000,0.9216),vec3(0.9216,0.5841,0.0595),vec3(0.1946,0.0048,0.0423));
#define TY0 min(int(uTime),0)
// p3.w carries the stripe swing (0..2 pi) and, above it in steps of 8, the build spin of the cogs (256 steps a turn)
#define TYSW mod(uP3.w,8.)
#define TYSPIN (floor(uP3.w/8.)*.0245437)
#define TY_S 4.
#define TY_H 1.3
#if HD>=3
#define TY_NL 4
#elif HD>=1
#define TY_NL 3
#else
#define TY_NL 2
#endif
#if HD>=5
#define TY_SS 14
#elif HD>=4
#define TY_SS 8
#elif HD>=3
#define TY_SS 6
#elif HD>=2
#define TY_SS 4
#elif HD>=1
#define TY_SS 3
#else
#define TY_SS 1
#endif
#define TY_K 16
// The edge curves, as (along, across) on the straight edge they replace. Every tile of a family is cut by the same curves under that
// family's matching rule (translation, half turn, rotation about the hub), so each figure's outline IS its neighbours' outline.
// 1 tower top (the hat is the notch between the legs above), 2 tower side (the left hand is the hole under the right arm),
// 3 zip hat side (its own half turn: point symmetric), 4 gnome side, 5 wheel spoke (hub to rim)
const vec2 TYT[5*TY_K]=vec2[5*TY_K](
  vec2(0.,0.),vec2(.07,-.03),vec2(.2,-.035),vec2(.27,-.01),vec2(.3,.03),vec2(.34,.12),vec2(.39,.23),vec2(.44,.33),
  vec2(.475,.385),vec2(.49,.44),vec2(.54,.455),vec2(.565,.41),vec2(.55,.36),vec2(.6,.2),vec2(.68,.03),vec2(1.,0.),
  vec2(0.,0.),vec2(.03,-.07),vec2(.055,-.115),vec2(.085,-.1),vec2(.1,-.04),vec2(.17,-.005),vec2(.27,.03),vec2(.37,.065),
  vec2(.46,.06),vec2(.54,.01),vec2(.6,-.06),vec2(.68,-.1),vec2(.76,-.115),vec2(.84,-.085),vec2(.92,-.02),vec2(1.,0.),
  vec2(0.,0.),vec2(.04,.035),vec2(.09,.085),vec2(.15,.1),vec2(.22,.085),vec2(.3,.055),vec2(.4,.025),vec2(.5,0.),
  vec2(.6,-.025),vec2(.7,-.055),vec2(.78,-.085),vec2(.85,-.1),vec2(.91,-.085),vec2(.96,-.035),vec2(.985,-.01),vec2(1.,0.),
  vec2(0.,0.),vec2(.04,-.06),vec2(.08,-.1),vec2(.12,-.085),vec2(.15,-.03),vec2(.24,.0),vec2(.34,.04),vec2(.44,.06),
  vec2(.54,.04),vec2(.62,-.02),vec2(.7,-.07),vec2(.78,-.09),vec2(.86,-.06),vec2(.92,-.02),vec2(.97,-.005),vec2(1.,0.),
  vec2(0.,0.),vec2(.1,.004),vec2(.2,.012),vec2(.3,.02),vec2(.38,.012),vec2(.44,-.012),vec2(.5,-.03),vec2(.56,-.022),
  vec2(.62,.012),vec2(.68,.034),vec2(.74,.03),vec2(.78,.006),vec2(.8,-.006),vec2(.9,0.),vec2(.95,0.),vec2(1.,0.));
const vec2 TYBB[5]=vec2[5](vec2(-.06,.62),vec2(-.19,.16),vec2(-.19,.19),vec2(-.17,.14),vec2(-.07,.08));
// an edge point under what the edge is doing: a.x leans or wags it, a.y stretches or pumps it, a.z scales the whole cut (0 = a straight
// edge: the figure has turned into a plain block). Each rule keeps the family's symmetry.
vec2 tyPt(int tab,int k,vec3 a){
  vec2 e=TYT[(tab-1)*TY_K+k];
  if(tab==1){float n=max(e.y,0.);e.x+=a.x*n*n*1.7*a.z;e.y*=1.+a.y*step(.05,n);}
  else if(tab==2||tab==4){float w=clamp(1.4-abs(e.x-.74)*6.,0.,1.),h=clamp(1.4-abs(e.x-.36)*6.,0.,1.);e.x+=a.y*.085*w*a.z;e.y+=a.x*.065*h;}
  else if(tab==3){e.y=e.y*(1.+.5*a.y)+a.x*.07*sin(TAU*e.x);}
  else{e.y+=a.x*.035*sin(PI*min(e.x/.8,1.))*smoothstep(.1,.4,e.x);}
  e.y*=a.z;
  return e;
}
#ifdef PHONE
// Reject a whole edge before computing its music-driven deformation. Use
// both signs of TYBB (cuts can flip) and keep the chord's crossing even
// when the curve cannot improve either distance. Bit n names edge n.
int tyCandidate(vec2 p,vec2 a,vec2 b,float r,float margin,int n,inout float par){
  vec2 v=b-a,l=p-a;float len=length(v);vec2 u=v/len;
  if(abs(dot(l,vec2(-u.y,u.x)))<=r+margin&&abs(dot(l,u)-.5*len)<=.64*len+margin)return 1<<n;
  if(((a.y>p.y)!=(b.y>p.y))&&(p.x<a.x+l.y*v.x/v.y))par=1.-par;
  return 0;
}
// Keep the original vertex arithmetic, crossing test and distance order.
void tySegment(vec2 p,vec2 q1,inout vec2 q0,inout float cr,inout float db){
  vec2 pa=p-q0,ba=q1-q0;
  cr+=float((q0.y>p.y)!=(q1.y>p.y))*float((pa.y*ba.x-pa.x*ba.y)*ba.y>0.);
  float b2=max(dot(ba,ba),1e-8),h=clamp(dot(pa,ba)/b2,0.,1.);
  vec2 v=pa-ba*h;db=min(db,dot(v,v));q0=q1;
}
#else
// one edge from A to B: does a ray toward +x from p cross it an odd number of times, how near is it, and how far along it
// (sa: arc length from the middle of the edge to the nearest point, for the chain of little figures the outline can turn into)
#endif
void tyEdge(vec2 p,vec2 A,vec2 B,int tab,float sg,vec3 a,inout float par,inout float dm,inout float sa){
  vec2 ex=B-A;float L=length(ex);vec2 et=ex/L,en=sg*vec2(-et.y,et.x),l=p-A;
  float ls=dot(l,et),ln=dot(l,en);
  bool cx=((A.y>p.y)!=(B.y>p.y))&&(p.x<A.x+(p.y-A.y)*(B.x-A.x)/(B.y-A.y));
#if HD>=1
  if(tab==0||a.z<.004){if(cx)par=1.-par;float lc=clamp(ls,0.,L),dd=length(l-et*lc);if(dd<dm){dm=dd;sa=lc-.5*L;}}
#else
  if(tab==0||a.z<.004){if(cx)par=1.-par;dm=min(dm,length(l-et*clamp(ls,0.,L)));}
#endif
  else{
    vec2 bb=TYBB[tab-1];
    // outside the curve's box the curve can be replaced by its chord (the two close a loop that lies inside the box)
    float o=max(max(bb.x-ln,ln-bb.y),max(-.14*L-ls,ls-1.14*L));
    // (beside the hat the tower's top edge is nearly flat: the box there is only as high as the shoulder)
    if(tab==1&&ln>.06){float dx=.352*a.x*a.z;o=max(o,min(ln-.06,max(.25+min(dx,0.)-ls,ls-.71-max(dx,0.))));}
    if(o>0.&&cx)par=1.-par;
    if(o<dm){
      // Count rightward crossings by orientation, without a division or
      // divergent branches. Compare squared distances until the closest
      // segment is known. Shared edges use the same test from both tiles.
      vec2 q0=A;float cr=0.,db=dm*dm;
#if HD>=1
      float al=0.,sb=0.;
#endif
#ifdef PHONE
      // Only the tower top doubles back. The other tables are ordered
      // along the edge. Use TYT.x at vertices 3,6,9,12 to exclude groups
      // beyond dm, allowing for all along-edge motion of the sides.
      int first=0,last=15;
      if(tab!=1){
        float drift=(tab==2||tab==4)?.085*abs(a.y*a.z):0.;
        float lo=(ls-dm-.0001)/L-drift,hi=(ls+dm+.0001)/L+drift;
        // On vertical sides this interval already contains the ray height.
        // Slopes and spokes also need every possible crossing at p.y.
        if(o<=0.&&(tab==3||tab==5)){
          float dy=tab==3?.1*abs(1.+.5*a.y)+.07*abs(a.x):.034+.035*abs(a.x);
          float g=dy*a.z*abs(en.y)+.0001;
          lo=min(lo,(l.y-g)/ex.y);hi=max(hi,(l.y+g)/ex.y);
        }
        vec4 u=tab==2?vec4(.085,.27,.54,.76):tab==3?vec4(.15,.4,.7,.91):
               tab==4?vec4(.12,.34,.62,.86):vec4(.3,.5,.68,.8);
        first=lo>u.w?12:lo>u.z?9:lo>u.y?6:lo>u.x?3:0;
        last=hi<u.x?3:hi<u.y?6:hi<u.z?9:hi<u.w?12:15;
        if(first>0){vec2 e=tyPt(tab,first,a);q0=A+ex*e.x+en*e.y;}
      }
      // Select the deformation once per edge, with a constant table per loop.
#define TY_SEG(t,k) {vec2 e=tyPt(t,k,a);tySegment(p,A+ex*e.x+en*e.y,q0,cr,db);}
#define TY_CURVE(t) {for(int i=first+1;i<=last;i+=3){TY_SEG(t,i) TY_SEG(t,i+1) TY_SEG(t,i+2)}}
      if(tab==1)TY_CURVE(1)
      else if(tab==2)TY_CURVE(2)
      else if(tab==3)TY_CURVE(3)
      else if(tab==4)TY_CURVE(4)
      else TY_CURVE(5)
#undef TY_CURVE
#undef TY_SEG
#else
      for(int k=TY0+1;k<TY_K;k++){
        vec2 e=tyPt(tab,k,a),q1=A+ex*e.x+en*e.y;
        vec2 pa=p-q0,ba=q1-q0;
        cr+=float((q0.y>p.y)!=(q1.y>p.y))*float((pa.y*ba.x-pa.x*ba.y)*ba.y>0.);
        float b2=max(dot(ba,ba),1e-8),h=clamp(dot(pa,ba)/b2,0.,1.);
        vec2 v=pa-ba*h;float dd=dot(v,v);
#if HD>=1
        float sl=sqrt(b2);
        sb=mix(sb,al+h*sl,float(dd<db));al+=sl;
#endif
        db=min(db,dd);q0=q1;
      }
#endif
#if HD>=1
      sa=mix(sa,sb-.5*al,float(db<dm*dm));
#endif
      dm=sqrt(db);
      par=abs(par-step(o,0.)*mod(cr,2.));
    }
  }
}
#define TYA(d) clamp(.5-(d)/px,0.,1.)
#define TYF(d) clamp(.5-(d)/pf,0.,1.)
// the maker's stamp: two rows of marks, five by seven beads each (two ints a mark: rows 0 to 3, then 4 to 6), six over three,
// and sometimes a seven by seven toadstool beside them. p: x 0..36 (..45 with the toadstool), y 0..16
float tyPlate(vec2 p,float msh){
  const ivec2 G[8]=ivec2[8](ivec2(508430,1086),ivec2(1020036,4228),ivec2(476721,17966),ivec2(583347,17969),
                            ivec2(1032734,16927),ivec2(1001009,17982),ivec2(476735,17969),ivec2(1001022,16912));
  const int Wm[10]=int[10](0,1,2,3,4,5,-1,6,7,4);
  const int Ms[7]=int[7](28,62,107,127,28,28,28);
  float on=0.;
  if(p.x>=0.&&p.x<36.&&p.y>=0.&&p.y<16.){
    bool tp=p.y>=9.;float py=tp?p.y-9.:p.y,qx=tp?p.x:p.x-9.;
    if(py<7.&&qx>=0.&&qx<(tp?36.:18.)){
      int ci=int(qx/6.),cx=int(qx)-ci*6,gi=Wm[tp?ci:ci+7];
      if(gi>=0&&cx<=4){int r=6-int(py),bits=r<4?(G[gi].x>>((3-r)*5))&31:(G[gi].y>>((6-r)*5))&31;on=float((bits>>(4-cx))&1);}
    }
  }
#if HD>=1
  else if(msh>.5&&p.x>=38.&&p.x<45.&&p.y>=4.&&p.y<11.){
    on=float((Ms[10-int(p.y)]>>(6-(int(p.x)-38)))&1);
  }
#endif
  return on;
}
float tySeg(vec2 p,vec2 a,vec2 b){vec2 pa=p-a,ba=b-a;return length(pa-ba*clamp(dot(pa,ba)/max(dot(ba,ba),1e-8),0.,1.));}
// (9 Dec) a star of n points, outer radius ro, inner ri (a sun's rays, a star)
float tyStar(vec2 b,float n,float ro,float ri){float sg=TAU/n,a=mod(atan(b.x,b.y)+.5*sg,sg)-.5*sg;vec2 p=length(b)*vec2(cos(a),abs(sin(a)));
  vec2 A=vec2(ro,0.),Bv=ri*vec2(cos(.5*sg),sin(.5*sg)),e=Bv-A,w=p-A;float h=clamp(dot(w,e)/dot(e,e),0.,1.);
  return -length(w-e*h)*sign(e.x*w.y-e.y*w.x);}
// (9 Dec) the emblem on a hat band, in units where it fits a circle of radius 1. Returns (outline, accent part). One per hat, chosen
// by the figure's own number: three mushrooms, a star, a moon, a sun, a spiral, a heart, a key, a flower, a leaf, a tiny elf hat, a
// bell, a diamond, a lightning bolt; and on about one hat in forty a seven-fingered leaf (id 15)
vec2 tyEmb(vec2 b,int id){
  float d=1e3,e=1e3,ax=abs(b.x);
  // Keep the emblem lookup shallow on Direct3D. Stars and suns share a cut.
  if(id<3){
    if(id==0){e=max(length(b-vec2(0.,-.12))-.86,-.12-b.y);d=min(e,max(ax-.27,abs(b.y+.52)-.42));e=max(e,-min(length(vec2(ax-.42,b.y-.18))-.15,length(b-vec2(0.,.47))-.16));}
    else if(id==1){e=max(max(ax-.5*(.95-b.y),-.2-b.y),b.y-.95);e=min(e,length(b-vec2(0.,.92))-.1);d=min(e,max(abs(b.x+.12*(b.y+.2))-.13,abs(b.y+.58)-.4));}
    else if(id==2){e=max((length((b-vec2(0.,.12))/vec2(.97,.48))-1.)*.48,.02-b.y);d=min(e,max(ax-.18-.06*(b.y+.9),abs(b.y+.45)-.47));}
  }else if(id<8){
    if(id==3||id==5){d=tyStar(b,id==3?5.:8.,.98,id==3?.42:.56);e=id==5?length(b)-.46:1e3;}
    else if(id==4)d=max(length(b)-.88,-(length(b-vec2(.38,.24))-.7));
    else if(id==6){float r=length(b),a=atan(b.y,b.x);d=max(abs(fract(r/.26-a/TAU)-.5)*.26-.065,r-.92);}
    else if(id==7){vec2 h=vec2(ax,b.y);d=min(min(length(h-vec2(.38,.28))-.45,1e3),max(dot(h-vec2(0.,-.9),normalize(vec2(1.,-.62))),b.y-.3));}
  }else if(id<12){
    if(id==8){d=abs(length(b-vec2(-.5,0.))-.3)-.12;d=min(d,max(abs(b.x-.32)-.6,abs(b.y)-.1));d=min(d,max(abs(b.x-.62)-.07,abs(b.y+.22)-.2));d=min(d,max(abs(b.x-.84)-.07,abs(b.y+.18)-.16));}
    else if(id==9){float a=atan(b.y,b.x);d=(length(b)-(.6+.34*cos(5.*a)))*.6;e=length(b)-.24;}
    else if(id==10){vec2 r2=vec2(b.x+b.y,b.y-b.x)*.7071;d=max(length(r2+vec2(.62,0.))-1.05,length(r2-vec2(.62,0.))-1.05);e=max(abs(r2.x)-.04,abs(r2.y)-.7);}
    else if(id==11){float u=clamp((b.y+.5)/1.35,0.,1.);e=max(abs(b.x-.35*u*u)-.62*(1.-u),max(-.5-b.y,b.y-.85));d=min(e,length(b-vec2(.36,.86))-.17);d=min(d,max(ax-.68,abs(b.y+.66)-.16));}
  }else{
    if(id==12){d=max(ax-(.28+.42*smoothstep(.55,-.6,b.y)),abs(b.y+.05)-.62);d=min(d,length(b-vec2(0.,-.78))-.17);d=min(d,abs(length(b-vec2(0.,.66))-.13)-.06);e=max(ax-.7,abs(b.y+.55)-.08);}
    else if(id==13){d=(ax*.62+abs(b.y)*.5-.5);e=(ax*.62+abs(b.y)*.5-.22);}
    else if(id==14){d=min(min(tySeg(b,vec2(.3,.92),vec2(-.22,.06)),tySeg(b,vec2(-.22,.06),vec2(.22,-.06))),tySeg(b,vec2(.22,-.06),vec2(-.3,-.92)))-.15;}
    else{
      // seven leaflets fanned from the stem, mirrored: the middle one longest
      vec2 c=vec2(ax,b.y+.42);float d0=(length((c-vec2(0.,.66))/vec2(.15,.66))-1.)*.15;
      float d1=(length((vec2(c.x*.8-c.y*.6,c.x*.6+c.y*.8)-vec2(0.,.56))/vec2(.13,.56))-1.)*.13;
      float d2=(length((vec2(c.x*.34-c.y*.94,c.x*.94+c.y*.34)-vec2(0.,.42))/vec2(.11,.42))-1.)*.11;
      float d3=(length((vec2(-c.x*.26-c.y*.97,c.x*.97-c.y*.26)-vec2(0.,.27))/vec2(.08,.27))-1.)*.08;
      d=min(min(d0,d1),min(d2,d3));d=min(d,max(ax-.05,abs(b.y+.62)-.22));
    }
  }
  return vec2(d,e);
}
// where the parts of a figure sit in its tile (figure coordinates: x from the middle, y up from the soles)
// hc/hr head, yb brim height, hw hat half width at the brim, tip, hy1 (above it the tile itself is the hat's edge), bc/br belly cog,
// sh shoulder, hd hand, hem, legs (0 long stockings round the hat below, 1 short legs on a floor, 2 one pointed stocking, 3 none),
// look: bits 0-1 hat pattern, 2 beard, 3 toadstool badge, 4 toadstool by the stamp, 5-6 face (googly, spectacles, monocle and
// moustache, long nose), 7-8 tool on the belt (none, wrench, oil can, hammer), 9 wind-up key, 10-11 hat tip (bobble, bell, star, cog),
// 12-13 where the stamp is (a dark plate, a label in the hat, engraved brass)
// mk: the stamp (middle, width; 0 = none), mq: x how brightly it is lit just now, y 1 a stamp is always there
struct TyL{vec2 hc;float hr;float yb;float hw;vec2 tip;float hy1;vec2 bc;float br;vec2 sh;vec2 hd;float hem;int legs;int look;vec3 mk;vec2 mq;};
// the figure drawn inside its tile. The tile outline is the silhouette; this is the drawing that explains it.
// CA = hat, tunic, skin; CB = trim, metal, cream. Returns flat enamel; ink = line coverage. mo: 0 figure .. 1 the cog has taken the tile.
// an: cog angle, hand pump, head tilt, glance; an2: stripe ratchet, hat count, hands up, sparkle;
// an3: 1 = too large to have a face, holding the laugh in, hat pulse, hat count (whole)
vec3 tyDraw(vec2 t,float px,TyL Y,float laugh,float hs,mat3 CA,mat3 CB,vec3 mouthC,vec4 an,vec4 an2,vec4 an3,float mo,float dmE,out float ink,out float fab){
  float wf=clamp(.011,.6*px,4.*px*uRes.y/700.),fd=1.-smoothstep(.02,.05,px),fd2=1.-smoothstep(.008,.02,px),fp=1.-smoothstep(.03,.07,px);
  float fg=1.-smoothstep(.0,.8,mo);
  ink=0.;fab=1.;
  vec3 col=CA[1];
  float sx=abs(t.x),sd=t.x<0.?-1.:1.;
#if HD>=1
  // the enamel is engraved: a fine hatch in the tunic, a second one across it from Cinema up, a row of stitches inside the outline
  {float hw2=clamp(.0035,.5*px,.006),e1=abs(fract((t.x+t.y)*26.)-.5)/26.,k1=TYA(e1-hw2)*(1.-smoothstep(.006,.014,px));
   col*=1.-.16*k1;
#if HD>=2
   float e2=abs(fract((t.x-t.y)*26.+.5)-.5)/26.;col*=1.-.1*TYA(e2-hw2)*(1.-smoothstep(.005,.011,px));
#endif
  }
#endif
  if(t.y<Y.hem+.05&&fg>0.){
    vec3 lc=col;float li=0.;
    if(Y.legs==0){
      // long striped stockings either side of the hat below, boots with a cuff
      lc=mix(CB[2],CA[0],mix(.5,step(.5,fract(t.y*7.5+.2+an2.x*sd)),fp));
      li=max(li,TYA((.25-abs(abs(fract(t.y*7.5+.2+an2.x*sd)-.5)-.25))/7.5-max(wf*.6,.8*px))*fd);
      float db=t.y-.17-.03*(.5-sx);lc=mix(lc,CB[0],TYA(db));li=max(li,TYA(abs(db)-wf));
#if HD>=1
      float dc=abs(t.y-.2-.03*(.5-sx))-.028;lc=mix(lc,CB[2],TYA(dc)*fd);li=max(li,TYA(abs(dc)-wf*.8)*fd);
#endif
    }else if(Y.legs==1){
      // short legs on a floor: striped stockings, a pair of boots with turned-up toes
      float bh=.42*Y.hem;
      lc=mix(CB[2],CA[0],mix(.5,step(.5,fract(t.y/Y.hem*2.6+.1+an2.x*sd)),fp));
      li=max(li,TYA((.25-abs(abs(fract(t.y/Y.hem*2.6+.1+an2.x*sd)-.5)-.25))*Y.hem/2.6-max(wf*.6,.8*px))*fd);
      float db=t.y-bh-.25*bh*smoothstep(.2,.02,sx);lc=mix(lc,CB[0],TYA(db));li=max(li,TYA(abs(db)-wf));
      // (8 Dec) the strips stand on a conveyor belt: dark brass with rollers that turn with the mechanism
      if(Y.hem>.18){float dbl=t.y-.046,mbl=TYA(dbl);
        vec2 rq=vec2(fract(t.x*5.+.5)-.5,(t.y-.023)*5.);float dr=length(rq)/5.-.017,ra=an.x*3.;
        float dsp=max(abs(rq.x*sin(ra)-rq.y*cos(ra))/5.-wf*.45,dr);
        lc=mix(lc,mix(CB[1]*.4,CB[1],TYA(dr)*fd),mbl);li=max(li*(1.-mbl),max(TYA(abs(dbl)-wf),max(TYA(abs(dr)-wf*.6),TYA(dsp))*fd*mbl));}
#if HD>=1
      float dq=length(vec2(sx-.4,t.y-bh*.55))-bh*.3;lc=mix(lc,CB[1],TYA(dq)*fd);li=max(li,TYA(abs(dq)-wf*.8)*fd);
#endif
#if HD>=1
      // The old rollers have a coloured escapement set into the toe rail.
      // Keep its engraving out of the tiny figures printed on the tunics.
      if(max(.18-Y.hem,t.y-.125)<0.){
        float detail=smoothstep(.45,1.55,uDetail)*(1.-smoothstep(.008,.023,px));
        float k=floor(t.x*4.+.5);
        vec2 w=vec2(t.x-.25*k,t.y-.049);
        float r=length(w),a=an.x*(1.-2.*mod(k,2.));
        vec2 spoke=abs(rot(a)*w);
        float pin=min(abs(r-.039),min(spoke.x,spoke.y)+max(0.,r-.032)*3.);
        float rail=max(abs(w.y)-.037,.054-abs(w.x));
        float stud=abs(abs(w.x)-.091)+abs(w.y)-.016;
        vec3 c=mix(CA[1]*.30,CB[0],TYA(rail+.007));
        c=mix(c,CB[1],max(TYA(pin-.006),TYA(abs(rail)-.005)));
        c=mix(c,CB[2],max(TYA(stud),TYA(r-.012)));
        float m=TYA(abs(w.y)-.051)*detail;
        lc=mix(lc,c,m);li=mix(li,TYA(min(abs(abs(w.y)-.05)-.005,abs(r-.048)-.004)),m);
        fab*=1.-m;
      }
#endif
      li=max(li,TYA(sx-wf*.9));
    }else if(Y.legs==2){
      lc=mix(CB[2],CA[0],step(.5,fract(t.y*6.+.2+an2.x)));
    }
    col=mix(col,lc,fg);ink=li*fg;
  }
  // tunic hem: a zigzag over the legs
  if(Y.legs<3){float hem=t.y-Y.hem-.035*abs(fract(t.x*6.)-.5)*2.;float m=TYA(-hem);col=mix(col,CA[1],m);ink=max(ink*(1.-m),TYA(abs(hem)-wf)*fg);
   // (8 Dec) a rickrack band of candy stripes above the hem; the mids click its stripes round
   float db=abs(hem-.075)-.026,mb=TYA(db)*fd*fg,cs=step(.5,fract((t.x+t.y)*9.+an2.x));
   col=mix(col,mix(CB[2],CB[0],cs),mb);ink=max(ink,TYA(abs(db)-max(wf*.75,.8*px))*fd*fg);}
  // collar: a ruff of points under the chin
  {vec2 c=t-Y.hc;float a=atan(c.x,-c.y),r=length(c);float dc=r-Y.hr*(1.34+.28*an2.z+(.2+.25*an2.z)*abs(fract(a*2.2)-.5)*2.)*step(abs(a),1.25);
   col=mix(col,CB[2],TYA(dc)*fg);ink=max(ink,TYA(abs(dc)-wf)*fg*step(abs(a),1.25));}
  // belly cog: as the figure turns into a block the cog grows to fill the tile. Each of its five windows has a small face looking out.
  {vec2 bc=mix(Y.bc,vec2(0.,.62),mo);float br=mix(Y.br,.44,mo)*(1.+(.28*uP3.y+.14*uP2.w)*(1.-mo));
   float bl=smoothstep(.45,.8,laugh),ca=an.x+.13*bl*sin(uTime*17.+hs*9.)+TYSPIN*(fract(hs*3.7)<.5?1.:-1.);
   vec2 b=(t-bc)/br;float r=length(b),a0=atan(b.y,b.x),a=a0+ca;
   float rg=.86+.12*clamp(cos(a*9.)*2.5,-1.,1.),dg=(r-rg)*br;
   float ah=mod(a+PI/5.,TAU/5.)-PI/5.;vec2 wv=r*vec2(cos(ah),sin(ah))-vec2(.52,0.);float dh=(length(wv)-.17)*br,dhub=(r-.24)*br;
   // when the cog is the whole tile it sits in a brass frame
   {float mf=TYA(dmE-.075)*mo;col=mix(col,CB[1],mf);ink=max(ink,TYA(abs(dmE-.075)-wf)*mo);
#if HD>=1
    col=mix(col,CB[2],mf*TYA((length(fract(t*6.)-.5)-.17)/6.)*fd);
#endif
   }
   col=mix(col,mix(CB[2],vec3(1.,.97,.8),.5),TYA(dh)*TYA(dg)*min(an2.w*1.2+.5*uHat,1.));
   float m=TYA(max(dg,-dh));col=mix(col,CB[1],m);fab*=1.-TYA(dg)*(1.-mo);
   // (8 Dec) the hi-hats chase a light round the teeth: every third tooth, one step on with every hat
   {float ti=floor(a*9./TAU+.5),lt=step(mod(ti+an3.w,3.),.5)*(.3+.7*an3.z);col=mix(col,vec3(1.,.93,.55),TYA(dg)*step(.9,r)*lt*fd);}
   col=mix(col,CB[1]*.7,TYA(dhub));
#if HD>=1
   float dsl=max(abs(b.x*cos(ca*2.)+b.y*sin(ca*2.))-.035,r-.15)*br;
   col=mix(col,CB[2],TYA((r-.1)*br)*fd);
   ink=max(ink,max(TYA(abs(dg)-wf),max(TYA(abs(dh)-wf*.8)*fd,max(TYA(abs(dhub)-wf*.8),TYA(dsl)*fd)*fd)));
#else
   ink=max(ink,max(TYA(abs(dg)-wf),max(TYA(abs(dh)-wf*.8)*fd,TYA(abs(dhub)-wf*.8)*fd)));
#endif
#if HD>=1
   {float fw=1.-smoothstep(.018,.03,px/br),pw=px/br,wl=min(.8*wf/br,.011),lg=clamp(laugh*1.3+.25+.5*mo,0.,1.);
    float wh=fract(hs*7.13+floor((a+PI/5.)/(TAU/5.))*.377);
    vec3 fc=mix(CA[2],mix(CA[0],CB[0],step(.67,wh)),.45*step(.34,wh));
    float dfc=length(wv)-.128,mw=clamp(.5-dfc/pw,0.,1.)*fw;
    vec2 ev=vec2(wv.x-.035,abs(wv.y)-.052),mc=vec2(wv.x+.03,wv.y);
    float de=mix(length(ev)-.021,max(abs(length(ev+vec2(.012,0.))-.026)-wl,-.012-ev.x),step(.6,lg));
    float dmo=max(length(mc*vec2(1./(.35+.75*lg),1.))-.062,mc.x);
    col=mix(col,fc,mw);col=mix(col,mouthC,clamp(.5-dmo/pw,0.,1.)*mw);
    ink=max(ink*(1.-mw),max(clamp(.5-(abs(dfc)-wl)/pw,0.,1.)*fw*step(dfc,wl),max(clamp(.5-de/pw,0.,1.),clamp(.5-(abs(dmo)-wl)/pw,0.,1.))*mw));}
#else
   {float fw=1.-smoothstep(.018,.03,px/br),pw=px/br,dfc=length(wv)-.128,mw=clamp(.5-dfc/pw,0.,1.)*fw;
    float dft=min(length(vec2(wv.x-.035,abs(wv.y)-.052))-.022,max(length(vec2(wv.x+.03,wv.y))-.062,wv.x+.03));
    float wl=min(.8*wf/br,.011);col=mix(col,CA[2],mw);ink=max(ink*(1.-mw),max(clamp(.5-(abs(dfc)-wl)/pw,0.,1.)*fw*step(dfc,wl),clamp(.5-dft/pw,0.,1.)*mw));}
#endif
#if HD>=1
   // the top end strikes sparks off the teeth
   {float am=mod(a0+an3.w*.9+hs*6.,TAU/3.)-PI/3.;vec2 sv=abs(r*vec2(cos(am),sin(am))-vec2(1.24,0.));
    float st=(max(sv.x,sv.y)+2.6*min(sv.x,sv.y)-.3*an3.z+.03)*br;col=mix(col,vec3(1.,.98,.8),TYA(st)*fd*(1.-mo));}
#endif
#if HD>=1
   // rivets between the windows, a ring of fine teeth round the hub, a planet wheel riding the rim, engraved rings in the brass
   {float ar=mod(a,TAU/5.)-PI/5.;float dv=(length(r*vec2(cos(ar),sin(ar))-vec2(.52,0.))-.045)*br;
    col=mix(col,CB[2],TYA(dv)*fd2);ink=max(ink,TYA(abs(dv)-wf*.6)*fd2);
    float rt=.3+.02*clamp(cos(a*24.-ca*3.)*2.,-1.,1.),dt2=abs(r-rt)*br;ink=max(ink,TYA(dt2-wf*.5)*fd2*step(r,.4));
    float er=abs(abs(r-.78)-.035)*br;col=mix(col,col*.7,TYA(er-wf*.3)*fd2*m);
    vec2 pc=bc+br*1.22*vec2(cos(.7),sin(.7));vec2 pb=(t-pc)/(br*.3);float pr=length(pb),pa=atan(pb.y,pb.x)-ca*3.;
    float pg=(pr-.82-.16*clamp(cos(pa*7.)*2.5,-1.,1.))*br*.3;float pm=TYA(pg)*fd*fg;
    col=mix(col,CB[1]*.85,pm);col=mix(col,CB[2],TYA((pr-.3)*br*.3)*fd*fg);ink=max(ink*(1.-pm),max(TYA(abs(pg)-wf*.7),TYA(abs(pr-.3)*br*.3-wf*.5))*fd*fg);}
#endif
  }
  if(fg>0.){
  vec3 c0=col;float i0=ink;
#if HD>=1
  // a wind-up key in the back, turning with the mechanism; a tool hanging from the belt on the other side
  {float ks=fract(hs*29.3)<.5?-1.:1.;
   if((Y.look&512)!=0&&sd==ks){
     vec2 kc=vec2(ks*(Y.br+.2),Y.bc.y+.02);float cw=max(abs(cos(an.x*1.5)),.22);
     float dst=max(abs(t.y-kc.y)-.017,abs(t.x-kc.x+ks*.07)-.075);
     vec2 kb=vec2(t.x-kc.x-ks*.035,abs(t.y-kc.y)-.05*cw);float dk=(length(kb/vec2(.048,.048*cw))-1.)*.048*cw;
     float dky=min(dst,dk),m=TYA(dky)*fd;col=mix(col,CB[1],m);col=mix(col,c0,TYA(dk+.02)*fd);
     ink=max(ink*(1.-m),TYA(abs(dky)-wf*.8)*fd);fab*=1.-m;
   }
   int tk=(Y.look>>7)&3;
   if(tk>0&&sd==-ks){
     vec2 ta=vec2(-ks*(Y.br+.15),Y.bc.y+.15);float u=ta.y-t.y,v=t.x-ta.x;
     float dtl=max(abs(v)-.018,abs(u-.09)-.09);
     if(tk==1){float rr=length(vec2(u-.22,v));dtl=min(dtl,max(abs(rr-.05)-.024,-max(abs(v)-.024,.22-u)));}
     else if(tk==2){dtl=min(max(abs(v)-.085*(1.-(u-.05)/.2),.05-u),max(abs(v)-.012,abs(u-.27)-.03));
       float fl=fract(an.x*.159);dtl=min(dtl,length(vec2(v,u-.31-.16*fl))-.02*(1.-fl));}
     else dtl=min(dtl,max(abs(u-.22)-.04,abs(v)-.085));
     float m=TYA(dtl)*fd;col=mix(col,tk==2?CB[0]:CB[1],m);ink=max(ink*(1.-m),TYA(abs(dtl)-wf*.8)*fd);fab*=1.-m;
   }}
#endif
  // sleeves from the shoulders to the mittens (shoulders shake with the giggles)
  {float gg=smoothstep(.2,.45,laugh)*(1.-smoothstep(.75,.95,laugh))*.015*sin(uTime*19.+hs*20.);
   float wvA=smoothstep(.3,.6,laugh)*step(fract(hs*43.1),.4)*step(0.,sd*(fract(hs*17.9)-.5));
   vec2 s=vec2(sd*Y.sh.x,Y.sh.y+gg),h=vec2(sd*(Y.hd.x+.03*an2.z+.06*wvA*sin(uTime*11.+hs*20.)),Y.hd.y+.035*an.y*sd+.07*an2.z+gg+.09*wvA);
   float da=tySeg(t,s,h)-.085;
   float m=TYA(da);col=mix(col,CB[0],m);
   vec2 dv=h-s;float dl=length(dv);float st=dot(t-s,dv)/(dl*dl);
   col=mix(col,CB[0]*.6,m*step(.5,fract(st*3.5-an2.x))*fp);
   ink=max(ink*(1.-m),TYA(abs(da)-wf));
   vec2 hp=h+dv/dl*.06;
   float dh=length(t-hp)-.11*(1.+.3*an2.z);m=TYA(dh);col=mix(col,CA[2],m);ink=max(ink*(1.-m),TYA(abs(dh)-wf));fab*=1.-m;
   float dcf=abs(st-.86)-.07;col=mix(col,CB[2],TYA(max(da,dcf))*fd);
  }
  // head: thrown back when the laugh takes it, rolling from side to side when it cannot stop, shaking when it is held in
  {float ti=.5*an.z+1.3*smoothstep(.86,1.,laugh)*sin(uTime*7.+hs*40.),cs=cos(ti),sn=sin(ti);
   vec2 f0=t-Y.hc-vec2(.0,(.03*abs(an.z)-.2*uP2.w)*Y.hr/.195)-.009*an3.y*vec2(sin(uTime*23.+hs*30.),cos(uTime*19.+hs*11.));
   vec2 f=vec2(cs*f0.x+sn*f0.y,-sn*f0.x+cs*f0.y)/(Y.hr/.195);float pf=px/(Y.hr/.195);
   float se=f.x<0.?-1.:1.;int fv=(Y.look>>5)&3;
   float de=tySeg(f,vec2(se*.16,.0),vec2(se*.31,.075))-mix(.06,.012,clamp((abs(f.x)-.16)/.15,0.,1.));
   float m=TYF(de);col=mix(col,mix(CA[2],CA[0],.2),m);ink=max(ink*(1.-m),TYF(abs(de)-wf));fab*=1.-m;
   float dhd=length(f)-.195;m=TYF(dhd);fab*=1.-m;
   col=mix(col,CA[2],m);ink=max(ink*(1.-m),TYF(abs(dhd)-wf));
   if(dhd<.02){
     float open=clamp(.2+.8*laugh,0.,1.)*(1.-.9*an3.y);
     float blink=an3.z*step(fract(hs*3.3+an3.w*.371),.34);
     float shut=max(max(smoothstep(.3,.6,laugh),smoothstep(.25,.6,uHit)),max(an3.y,smoothstep(.3,.6,blink)));
     col=mix(col,mix(CA[2],CA[0],.5+.3*an2.z+.3*an3.y),TYF(length(vec2(abs(f.x)-.125,f.y+.03))-.036*(1.+.6*an2.z+.8*an3.y))*fd);
     vec2 ev=vec2(abs(f.x)-.075,f.y-.05);
     float gz=1.+(fract(hs*41.3)-.5)*.5*se;
     float dey=length(ev)-.048*gz;
     float gx=an.w+(fract(hs*13.7)-.5)*1.5*(1.-abs(an.w));
     col=mix(col,CB[2],TYF(dey)*(1.-shut));col=mix(col,vec3(.01,.005,.03),TYF(length(ev-vec2(.008,-.008)+.014*vec2(-se*gx,0.))-.023*gz)*(1.-shut));
#if HD>=1
     col=mix(col,vec3(1.),TYF(length(ev-vec2(-.008,.014))-.009)*(1.-shut)*fd);
#endif
     ink=max(ink,TYF(abs(dey)-wf*.8)*(1.-shut));
     float da=max(abs(length(ev+vec2(0.,.024))-.047)-wf,-(ev.y+.024));ink=max(ink,TYF(da)*shut);
     // spectacles, or a monocle on one eye
#if HD>=1
     if(fv==1||(fv==2&&se>0.)){float dg=abs(length(ev)-.068)-wf*.9;ink=max(ink,TYF(dg)*fd);
       if(fv==1)ink=max(ink,TYF(max(abs(f.y-.055)-wf*.8,abs(f.x)-.012))*fd);}
#endif
     vec2 mc=vec2(f.x,f.y+.045);float mr=.078+.042*open,sq=.38+.82*open,dm=max(length(mc*vec2(1.,1./sq))-mr,mc.y);
     float inm=TYF(dm);col=mix(col,mouthC,inm);
     float tb=-mc.y-.022-.008*open;col=mix(col,CB[2],inm*TYF(tb));
#if HD>=1
     col=mix(col,mix(mouthC,CA[0],.6)+.12,inm*TYF(length(mc+vec2(0.,mr*sq))-mr*.6)*fd);
#endif
     // the lower teeth come up on every tick of the hats: chattering
     {float tb2=mc.y+mr*sq*(1.-.6*an3.z)-.014;col=mix(col,CB[2],inm*TYF(tb2)*step(.3,open)*fd);ink=max(ink,inm*TYF(abs(tb2)-wf*.5)*step(.3,open)*fd*an3.z);}
#if HD>=1
     ink=max(ink,inm*TYF(abs(fract(f.x*20.+.5)-.5)/20.-wf*.4)*TYF(tb)*fd2);
#endif
     ink=max(ink,TYF(abs(dm)-wf));
#if HD>=1
     float dn=fv==3?tySeg(f,vec2(0.,.012),vec2(.085*(hs<.5?-1.:1.),-.012))-.02:length(f-vec2(0.,.008))-.024;
#else
     float dn=length(f-vec2(0.,.008))-.024;
#endif
     col=mix(col,mix(CA[2],CA[0],.45),TYF(dn)*fd);ink=max(ink,TYF(abs(dn)-wf*.7)*fd);
#if HD>=1
     if(fv==2){float du=length(vec2(abs(f.x)-.055,(f.y+.02)*1.8))-.046;float mu=TYF(du)*fd;col=mix(col,CB[2],mu);ink=max(ink*(1.-mu),TYF(abs(du)-wf*.7)*fd);}
#endif
     if((Y.look&4)!=0){
       // a beard: a bib of points under the grin
       float bd=max(length(vec2(f.x,(f.y+.1)*.8))-.2+.03*abs(fract(f.x*9.)-.5),f.y+.03+.05*open-.9*f.x*f.x);
       float mb=TYF(bd)*(1.-inm);col=mix(col,CB[2],mb);ink=max(ink*(1.-mb),TYF(abs(bd)-wf)*(1.-inm));
     }
     // crying with it: two streams down the cheeks
     {float cr2=smoothstep(.66,.85,laugh);col=mix(col,vec3(.25,.8,1.),TYF(max(abs(abs(f.x)-.118)-.012,abs(f.y+.06)-.07))*cr2*fd);}
   }
   // (a figure too large to have a face keeps a plain head; the small figures on it cover it as they wake)
   {float hm=TYF(dhd+1.5*wf)*an3.x;col=mix(col,CA[2],hm);ink*=1.-hm;}
   // tears of laughter fly off either side
   {float tl=smoothstep(.42,.85,laugh);
    if(tl>0.){vec2 tp=vec2(abs(f.x)-.25-.07*tl,f.y-.06-.1*tl*tl);
#if HD>=1
     float dtr=min(length(tp)-.03*tl,length(tp-vec2(.07,.11))-.019*tl);
#else
     float dtr=length(tp)-.03*tl;
#endif
     float mt2=TYF(dtr)*fd;col=mix(col,vec3(.25,.8,1.),mt2);
#if HD>=1
     col=mix(col,vec3(1.),TYF(length(tp-vec2(-.008,.01))-.009)*fd*tl);
#endif
     ink=max(ink*(1.-mt2),TYF(abs(dtr)-wf*.8)*fd);fab*=1.-mt2;}}
  }
  // hat: everything above the brim in the column under the tip
#ifdef PHONE
  // Below the brim even the antialiased outline has zero coverage.
  if(t.y>=Y.yb-wf-px){float hl=Y.tip.y-Y.yb,tt=(t.y-Y.yb)/hl;float ax=mix(Y.hc.x,Y.tip.x,tt*tt);
#else
  {float hl=Y.tip.y-Y.yb,tt=(t.y-Y.yb)/hl;float ax=mix(Y.hc.x,Y.tip.x,tt*tt);
#endif
   float hw=mix(Y.hw,0.,clamp(tt,0.,1.))+.02;
   float dh=max(Y.yb-t.y,abs(t.x-ax)-hw-3.*step(Y.hy1,t.y));
   float m=TYA(dh);
   int hk=Y.look&3;float ux=(t.x-ax)/max(hw,.03);
   // (the pattern on the hat ratchets: half a stripe on every hat and on every tick of the mechanism; it never scrolls)
   float hp2=an2.y*.25+an2.x;
   float ve=mix(mix(tt*4.+.25,tt*3.+abs(ux)*.45+.2,float(hk==1)),tt*2.5-ux*.6,step(1.5,float(hk)))-hp2;
   vec2 dots=fract(vec2(ux*1.1+.5*floor(tt*4.2)+hp2,tt*4.2))-.5;
   float pat=mix(step(.5,fract(ve)),step(length(dots),.27+.1*an2.w),float(hk==2));
   vec3 h2c=mix(CB[0]*(1.-.45*float(hk==3)),CB[1]*(1.-.2*float(hk==1)),float(hk==1)+float(hk==2));
   // (the second colour of a hat is another enamel or brass, never cream; the highs push it brighter, not paler)
   vec3 hcol=mix(CA[0],mix(h2c,min(h2c*1.7+.12,1.),an2.w),mix(.4,pat,fp)*step(.16,tt));
   float rcf=(Y.look&16384)!=0?1.:0.;
   hcol=mix(mix(hcol,CA[0],rcf),mix(CB[0],vec3(1.,.96,.9),rcf),step(tt,.16));
   // (8 Dec) every hat is designed, at three sizes: ink between its stripes, a piped rim with studs, toadstool spots with ink rims on
   // the red caps (gills under their brims), rims round the dots of the dotted hats, and on half the hats a string of bunting whose
   // bulbs the hi-hats chase along. lo: line half width, never under about 0.8 px
   float hk2=0.;
   if(m>0.&&fp>0.){float lo=max(wf*.72,.8*px),ab=step(.16,tt),dIn=min(-dh,dmE);
    vec2 freq=mix(vec2(.6,2.5),vec2(.45,3.),float(hk==1));
    float vg=length(mix(freq,vec2(0.,4.),float(hk==0))/vec2(max(hw,.05),hl));
    float dSt=(.25-abs(abs(fract(ve)-.5)-.25))/vg;
    float stOn=ab*(1.-rcf)*(hk==2?0.:1.)*fp;
    hk2=TYA(dSt-lo)*stOn;
    // small marks: a row of beads down the middle of every second-colour stripe
    {float bq=fract(ve)-.75,bx=fract((t.x-ax)*9.+.5)-.5;float db=length(vec2(bx/9.,bq/vg))-.016;
     float mb=TYA(db)*stOn*fd*step(.5,fract(ve));hcol=mix(hcol,mix(CB[2],CA[0],.25),mb);hk2=max(hk2,TYA(abs(db)-lo*.8)*stOn*fd*step(.5,fract(ve)));}
    // the dotted hats: each dot gets an ink rim and a glint
    if(hk==2){vec2 dq=dots;float sc=min(hw/1.1,hl/4.2);
     float dd=(length(dq)-.27-.1*an2.w)*sc;hk2=max(hk2,TYA(abs(dd)-lo)*ab*fp*(1.-rcf));
     hcol=mix(hcol,vec3(1.),TYA(length(dq+vec2(.08,-.08))*sc-.05*sc)*ab*fd*(1.-rcf));}
    // the red caps are toadstools: cream spots of many sizes with ink rims, a glint on each, gills under the brim
    {vec2 sq=vec2(t.x-ax,t.y-Y.yb)*(4.6/hl);float rw=floor(sq.y);vec2 sc2=vec2(floor(sq.x+.5*rw),rw);
     vec2 sl=vec2(fract(sq.x+.5*rw),fract(sq.y))-.5;float sh=h21(sc2+hs*13.);
     vec2 so=(vec2(sh,fract(sh*7.3))-.5)*.3;float sr=.17+.17*fract(sh*3.7);
     float ds=(length(sl-so)-sr)*hl/4.6,ms=TYA(ds)*ab*rcf*fp*step(.25,fract(sh*5.9));
     hcol=mix(hcol,vec3(1.,.95,.84),ms);hk2=max(hk2,TYA(abs(ds)-lo)*ab*rcf*fp*step(.25,fract(sh*5.9)));
     hcol=mix(hcol,vec3(1.),ms*TYA((length(sl-so+vec2(.3,-.3)*sr)-.3*sr)*hl/4.6)*fd);
     float gl=abs(fract(ux*7.)-.5)*2.*hw/7.;hk2=max(hk2,TYA(gl*.5-lo*.7)*(1.-ab)*rcf*fd*step(tt,.13));}
    // the piped rim: a band of the trim enamel just inside the hat's outline, ink either side, cream studs along it
    {float dp2=abs(dIn-.062)-.024,mp=TYA(dp2)*ab*fd;
     vec2 sg=fract(t*16.)-.5;float st2=length(sg)/16.-.011;
     hk2*=1.-mp;hcol=mix(hcol,mix(CB[0],CA[2],step(.5,fract(hs*9.7))),mp);hcol=mix(hcol,mix(CB[2],vec3(1.,.97,.8),an2.w),mp*TYA(st2)*fd2);
     hk2=max(hk2,TYA(abs(dp2)-lo*.85)*ab*fd);}
    // bunting across half the hats: a sagging string, pennants that the hats shake, bulbs between them chased by the hi-hats
    if(fract(hs*29.1)<.55){
     float ww=max(Y.hw,.1),uu=(t.x-ax)/ww,ys=Y.yb+hl*(.56-.16*(1.-uu*uu)),Wp=ww*.36;
     float s=(t.x-ax)/Wp+.5,k=floor(s),f=(fract(s)-.5)*Wp,Hp=hl*.17;
     float dy=ys-t.y;f+=dy*(.5*an.y+.25*sin(an.x*.7+k));
     float e1=(abs(f)*Hp+.4*Wp*dy-.4*Wp*Hp)/length(vec2(Hp,.4*Wp)),dpn=max(e1,-dy);
     float kk3=mod(k+floor(hs*5.),3.);vec3 pc=kk3<.5?CB[0]:(kk3<1.5?CB[2]:CA[2]);
     float mpn=TYA(dpn)*fd*step(.1,tt);hcol=mix(hcol,pc,mpn);
     hk2=max(hk2*(1.-mpn),max(TYA(abs(dpn)-lo)*fd,TYA(abs(t.y-ys)-lo*.8)*fd)*step(.1,tt));
     float bxx=(fract(s+.5)-.5)*Wp,db2=length(vec2(bxx,t.y-ys+.01))-.034*ww;
     float lit=step(mod(floor(s+.5)+an3.w,3.),.5),lg=lit*(.35+.65*an3.z)+.5*an2.w;
     float mbl=TYA(db2)*fd*step(.1,tt);hcol=mix(hcol,mix(CB[1]*.55,vec3(1.,.95,.62),clamp(lg,0.,1.)),mbl);
     hk2=max(hk2,TYA(abs(db2)-lo*.8)*fd*step(.1,tt));}
   }
   // the tip: a bobble, a bell that swings on the hats, a star, a little cog
#if HD>=1
   int tp=(Y.look>>10)&3;vec2 tv=t-Y.tip+vec2(.03*an.y*(tp==1?1.:0.),.035);float rp=.05*(1.+.5*an2.w+.5*min(uHat,1.));
   float dp=tp==2?max(abs(tv.x),abs(tv.y))+1.7*min(abs(tv.x),abs(tv.y))-rp*1.6:(tp==3?length(tv)-rp*(1.+.22*clamp(cos(atan(tv.y,tv.x)*6.+an.x*2.)*2.,-1.,1.)):length(tv)-rp);
   hcol=mix(hcol,mix(mix(CB[1],vec3(1.,.97,.92),rcf),vec3(1.,.98,.8),max(an2.w,an3.z*(tp==1?1.:.4))),TYA(dp));
#else
   vec2 tv=t-Y.tip+vec2(.03*an.y,.035);float rp=.05*(1.+.5*an2.w+.5*min(uHat,1.)),dp=length(tv)-rp;
   hcol=mix(hcol,mix(mix(CB[1],vec3(1.,.97,.92),rcf),vec3(1.,.98,.8),max(an2.w,an3.z)),TYA(dp));
#endif
#if HD>=1
   hcol=mix(hcol,vec3(1.),TYA(length(tv+vec2(.015,-.015))-.014)*fd);
#endif
   col=mix(col,hcol,m);fab=mix(fab,1.,m);
   ink=max(ink*(1.-m),TYA(abs(dh)-wf));
   ink=max(ink,m*hk2);
   ink=max(ink,m*TYA(abs(tt-.16)*hl-wf*.8));
   ink=max(ink,m*TYA(abs(dp)-wf*.8));
#if HD>=1
   ink=max(ink,m*TYA(max(abs(tv.y+.012)-wf*.6,abs(tv.x)-rp*.65))*fd*(tp==1?1.:0.));
#endif
   // (9 Dec) the band carries an emblem, a different one on each hat (the figure's own number picks it); it pops on the hi-hats and the
   // round ones turn an eighth on every snare; it is pinned over the band and the hat's hem. Too small to read (under about eight
   // pixels across) it stays the plain brass buckle
   {float eu=.135*hl,pe=px/eu;vec2 b=vec2(t.x-ax,t.y-Y.yb-.127*hl)/eu;
    float ef=smoothstep(2.4,4.,1./pe);
    float bk=max(abs(t.x-ax)-.04,abs(tt-.08)*hl-.03);
    col=mix(col,CB[1],m*TYA(bk)*fd*(1.-ef));ink=max(ink,m*TYA(abs(bk)-wf*.7)*fd*(1.-ef));
    if(ef>0.&&abs(b.x)<1.4&&abs(b.y)<1.4){
      float hr2=fract(hs*61.37);int id=fract(hs*97.31)<.025?15:((Y.look&8)!=0?int(hr2*2.99):3+int(hr2*11.99));
      float pop=1.+.2*clamp(an3.z,0.,1.),tr=(id==3||id==5||id==6)?float((int(uP5.x+.5)>>8)&7)*.785398:0.;
      vec2 E=tyEmb(rot(tr)*b/pop,id)*pop;
      // Four groups of four enamel recipes. Keep the palette's own
      // cream for stems and scrollwork, with no chain of dynamic branches.
      vec4 a=vec4(equal(ivec4(id),ivec4(0,1,2,3)));
      vec4 b4=vec4(equal(ivec4(id),ivec4(4,5,6,7)));
      vec4 c4=vec4(equal(ivec4(id),ivec4(8,9,10,11)));
      vec4 d4=vec4(equal(ivec4(id),ivec4(12,13,14,15)));
      vec3 fc=CB[2]*(a.x+a.y+a.z+b4.z+c4.w)+vec3(1.,.8,.16)*(a.w+d4.x)
             +vec3(1.,.93,.62)*b4.x+vec3(1.,.46,.04)*b4.y+vec3(.95,.06,.24)*b4.w
             +vec3(.95,.68,.18)*c4.x+vec3(1.,.42,.72)*c4.y+vec3(.12,.66,.14)*(c4.z+d4.w)
             +vec3(.2,.7,1.)*d4.y+vec3(1.,.9,.1)*d4.z;
      vec3 ac=vec3(.86,.05,.04)*a.x+vec3(.8,.48,.12)*a.y+vec3(.58,.16,.78)*a.z
             +vec3(1.,.86,.2)*b4.y+vec3(.02,.32,.06)*c4.z+vec3(.08,.7,.3)*c4.w
             +vec3(.72,.4,.08)*d4.x+vec3(.86,.97,1.)*(a.w+b4.x+b4.z+b4.w+c4.x+c4.y+d4.y+d4.z+d4.w);
      float lw=max(wf*.66,.64*px)/eu,me=clamp(.5-E.x/pe,0.,1.)*m*ef,ma=clamp(.5-E.y/pe,0.,1.)*me;
      // Solid enamel, clear of the miniature figures woven into the cloth.
      fab*=1.-me;
      col=mix(col,fc,me);col=mix(col,ac,ma);
      ink=max(ink*(1.-me),max(clamp(.5-(abs(E.x)-lw)/pe,0.,1.),clamp(.5-(abs(E.y)-lw*.8)/pe,0.,1.)*step(E.x,lw))*m*ef);
    }}
  }
#if HD>=1
  // glints on the head and the mittens, stitches inside the outline
  {vec2 g=t-Y.hc;float gr=length(g),ga=atan(g.y,g.x);float dgl=max(abs(gr-Y.hr*.8)-Y.hr*.035,abs(ga-2.35)-.32);col=mix(col,vec3(1.),.7*TYA(dgl)*fd2*step(gr,Y.hr));
   float st=abs(dmE-.045)-.006;col=mix(col,col*.55,TYA(st)*step(.5,fract((t.x-t.y)*11.))*fd2);}
#endif
#if HD>=1
  // brass stars studded in the cloth: the top end lights them one after another
  {vec2 gs=vec2(2.6,2.2),g=t*gs+hs*7.,gi=floor(g);float gh=h21(gi+hs*31.);
   vec2 dv=abs(fract(g)-.5-.36*(vec2(gh,fract(gh*7.3))-.5))/gs;
   float lit=mod(floor(gh*4.)+an3.w,4.)<.5?an3.z:0.,sr=(.02*fd+.1*an2.w*(.4+.6*fract(gh*9.1))+.075*lit)*step(.55,fract(gh*5.7))-.004;
   float st=max(dv.x,dv.y)+2.5*min(dv.x,dv.y)-sr;col=mix(col,mix(CB[1],vec3(1.),max(an2.w,lit)),TYA(st)*fd*fab);}
#endif
  // the maker's stamp, set in beads
  if(Y.mk.z>0.&&(Y.mq.x>.003||Y.mq.y>.5)){
    int pfm=(Y.look>>12)&3;
    float cw=Y.mq.x>.003?clamp(Y.mk.z/38.,1.45*px,1.9*px):min(Y.mk.z*.5/38.,2.6*px);vec2 mp=(t-Y.mk.xy)/cw+vec2(18.,8.);
    float ms=(Y.look&16)!=0?1.:0.,x1=37.5+9.*ms;
    float pv=max(Y.mq.x,Y.mq.y)*smoothstep(.75,1.3,cw/px);
    float dpl=max(max(-1.5-mp.x,mp.x-x1),abs(mp.y-8.)-9.6)*cw;
    float pm=TYA(dpl)*pv;
    col=mix(col,pfm==0?mouthC*.3:(pfm==1?CB[2]:CB[1]),pm);ink=max(ink*(1.-pm),TYA(abs(dpl)-wf*.7)*pv);fab*=1.-pm;
    float bd=tyPlate(floor(mp)+.5,ms)*clamp(.5-(length(fract(mp)-.5)-.43)*cw/px,0.,1.);
    col=mix(col,pfm==0?mix(CB[2],vec3(1.,.96,.7),Y.mq.x):vec3(.03,.012,.05),bd*pm);
  }
  col=mix(c0,col,fg);ink=mix(i0,ink,fg);
  }
  return col;
}
// how much of its cut an edge at x keeps: 1 the figure, 0 a straight edge (the figure is a plain block), below 0 the cut mirrored
// (the tower stands on its hands). mv: x where the wave of blocks is, y how strong, z the level's own state, w 0 a plain wave,
// +-1 a wave that leaves the figures the other way up behind it (the sign is the way it travels)
float tyAmp(float xw,vec4 mv){
  float d=xw-mv.x,W=smoothstep(1.2,3.2,abs(d));
  return mv.z*mix(1.,W*(1.-2.*float(mv.w!=0.)*step(d*mv.w,0.)),mv.y);
}
// what an edge is doing right now, found from the edge's own name, so every tile that shares it agrees. id.z: kind of edge
// (0 tower top, 1 tower side, 2 zip hat side, 3 spoke, 4 gnome side); cq: x 1 = the edges dance, 0 = they hold still while the
// figures are in the air; y how hard the outlines tremble with a laugh that is being held in
vec3 tyEA(vec3 id,vec4 mv,vec2 cq){
  // (one return only: fxc cannot keep a loop as a loop when a function called inside it returns early)
  float h=h21(id.xy*3.7+id.z*17.3+5.);
  float kd=id.z;
  float xw=id.x+.5*step(kd,.5);
  xw=mix(xw,id.x*.5+.25,float(kd==2.));
  xw=mix(xw,id.x*3.,float(kd==3.));
  float amp=tyAmp(xw,mv);
  float bi=mod(abs(id.y),8.);
  vec4 bv=mix(uB1,uB2,step(4.,bi));
  float bl=dot(bv,step(abs(vec4(0.,1.,2.,3.)-min(floor(mod(bi,4.)+.5),3.)),vec4(.5)));
  float sx=1.-2.*step(.5,mod(id.x,2.)),sy=1.-2.*step(.5,mod(id.y,2.)),w1=sin(TYSW+h*TAU),w2=sin(TYSW*2.+h*TAU);
  vec3 r=vec3(uP3.x*sx,w2*.5+uP3.z,amp);
  if(kd<.5)r=vec3(uP3.x*sy+.22*w1,.22*uP3.y+.3*bl*bl,amp);
  else if(kd>1.5&&kd<2.5)r=vec3(uP3.x*sx*.7+.3*w1,.5*uP3.y+.5*bl*bl,amp);
  else if(kd>2.5&&kd<3.5)r=vec3(w1*.7+uP3.x,0.,amp);
  r.xy*=cq.x;
  r.x+=cq.y*.14*sin(uTime*21.+h*40.);
  return r;
}
// a ring of laughter starts here (packed: quarter tiles either side of the level's own middle)
vec2 tyWp(float v){float a=floor(v+.5),y=floor(a/4096.);return (vec2(a-y*4096.,y)-2048.)*.25;}
// who stands on cell c of the tower after nH sideways exchanges and nV exchanges of rows. Sideways the figures weave: those that
// began on even squares always go one way, the others the other way, and the rows take turns (every other row moves while the rows
// between stand still), so a row has moved cn times; rows pass through each other the same way.
// Returns the figure's first square (x mod 128, y mod 256) and in .z how often its row has moved
vec3 tyOrg0(vec2 c,float nH,float nV){
  float y0=c.y+(2.*mod(c.y+nV,2.)-1.)*nV;
  float cn=floor((nH+1.-mod(y0,2.))*.5);
  float x0=c.x+(2.*mod(c.x-cn+y0,2.)-1.)*cn;
  return vec3(mod(x0,128.),mod(y0,256.),cn);
}
// one level of the tessellation. X: tile coordinates, px: the same units per pixel. fm: family and switches, exchanges so far, drift.
// hub>0: this pixel is in the mainspring at the pole of a ring layout (X is then hub coordinates).
// lv: x 1 = a level of the flat plane (the one the director names can have its figures leave their tiles), y how much of the cut this
// pixel keeps (the band of blocks beside a seam), z how much of a giant's outline is left (it thins away, it never greys), w 1 = this
// figure is too large to have a face
// own: how far the figures of this level have come out of the print on the level above: each wakes whole, one after another.
// ex: x the outline's share of the ink, y 1 where this figure has woken into its own colours
vec3 tyLevel(vec2 X,float px,vec4 fm,float th,float thL,int pl,vec3 T,float wT,float own,float hub,vec4 lv,out float ink,out float fab,out vec2 ex){
  int code=int(fm.x+.5),fam=code&3,sn=(code>>20)&3;
  float awB=float((code>>3)&63)/63.,awA=float((code>>9)&63)/63.;
  int cwT=(code>>15)&3,lookB=(code>>17)&7;
  int mq=int(fm.y+.5);float morph=float(mq&255)/255.,nH=float((mq>>8)&255),nV=float((mq>>16)&255);
  int mc=int(uP5.y+.5),mty=(mc>>12)&7,mst=(mc>>15)&7;
  bool act=((mc>>18)&3)==sn;
  float mu=float(mc&4095)/4095.,calm=act?float((mc>>20)&15)/15.:0.;
  float ampS=((code>>22)&1)!=0?-1.:1.,wmode=0.;
  if(act){float aA=uM2[1][1];ampS=mod(aA,4.)-1.;wmode=mod(floor(aA/4.),2.)*(aA>=8.?1.:-1.);}
  if(fam!=0)ampS=abs(ampS);
  // A negative lv.x denotes the clasped columns. Their side curves are
  // shared in world space, before every other column is turned over.
  bool clasp=lv.x<0.;
  ampS=mix(ampS,1.,float(clasp));
  vec4 mv=vec4(uM2[1][2]+fm.z,morph,ampS,wmode);
  int rvc=int(uP5.z+.5);float chn=float(rvc&63)/63.,hyst=float((rvc>>12)&63)/63.*1.6;
  float sup=smoothstep(.2,.55,uTension);
  vec2 cq=vec2(1.-calm,sup*(1.-calm));
  cq*=1.-.36*float(clasp);
  float dm=1e3,dmS=1e3,sA=0.,sR=0.;
  vec2 fO=vec2(0.),tq=vec2(0.);float fS=1.;vec2 cell=vec2(0.);
  vec2 EA[5],EB[5];int ET[5];float ES[5];vec3 EI[5];
  vec3 eT=vec3(0.,0.,9.),eB=vec3(0.,0.,9.);
  TyL Y;
  bool star=false;float rim=1e3,sub=0.,xw=0.;
  // --- frames
  vec2 Xl=X;float h1=1.2,hh=.85,S=2.*h1+hh,kS=0.,sl=0.;
  float nW=8.,dW=TAU/nW,Rw=.5*(1.-.04*uP2.w),sgw=1.,angW=0.;vec2 cw=vec2(0.),uW=vec2(0.);
  if(fam==1){kS=floor(X.y/S);sl=mix(th,thL,h11(kS*7.3+2.))*(mod(kS,2.)<.5?1.:-1.);Xl=vec2(X.x-sl,X.y-kS*S);}
  if(fam==2){
    X/=3.;px/=3.;
    cw=floor(X+.5);vec2 v=X-cw;float r=length(v);
    if(r<Rw){
      float pr=mod(cw.x+cw.y,2.);sgw=1.-2.*pr;angW=sgw*mix(th,thL,h21(cw*1.7+3.))+pr*.5*dW;
      float cs=cos(angW),sn2=sin(angW);uW=vec2(cs*v.x+sn2*v.y,-sn2*v.x+cs*v.y);
      rim=Rw-r;sR=atan(v.y,v.x)*Rw;
    }else star=true;
  }
  // figures in the air are looked for first (the largest level only), then the tiles under them
  int ns=0;
  if(lv.x>.5&&act&&mty>0&&fam<2)ns=fam==0?15:8;
  int nc=fam==0?9:(fam==1?6:3);
  if(hub>0.){nc=0;ns=0;star=false;}
  bool spr=false;float sS=1.;
  if(!star)for(int ci=TY0;ci<ns+nc;ci++){
    bool sp=ci<ns;int cj=sp?ci:ci-ns;
    // Beyond the outermost piping, even a chain at full width cannot reach the pixel.
    // tyEdge still counts every crossing, but can reject distant boxes before tracing 15 segments.
#ifdef PHONE
    // Only spokes use the smaller stroke scale. Cover the hat band
    // (.062 + .024), stroke and AA, plus any possible deflection beyond
    // the narrower side of TYBB[4] at full sway (tyEA and tyPt).
    float reach=max(.12,5.*px);
    if(fam==2){
      float extra=max(0.,.034+.035*(.7+abs(uP3.x)+.14)-.07);
      reach=min(reach,.10*2.*Rw*sin(.5*dW)+2.*px+extra);
    }
#else
    float reach=max(.12,5.*px);
#endif
    float par=0.,d=reach,dS=reach,s1=0.,s2=0.,scl=1.;int ne=4;
    vec2 q=Xl;bool skip=false;
    if(fam==0){
      vec2 c0=floor(vec2(X.x,X.y/TY_H)),cc,Xc=X;
      {int c5=cj/5;float i5=float(cj-c5*5)-2.,j3=1.-float(c5);
       // Tower search order: centre, below, left, right, above, four corners.
       // Two bits per coordinate (offset plus one) avoid a branch ladder per candidate.
       vec2 o=vec2((ivec2(139653,164433)>>(2*cj))&ivec2(3))-1.;
       cc=c0+(sp?(mty==2?vec2(j3,i5):vec2(i5,j3)):o);}
      vec3 o3=tyOrg0(cc,nH,nV);
      if(sp){
        vec2 Cc=vec2(cc.x+.5,cc.y*TY_H+.65+.2*ampS),dd=vec2(0.);float ang=0.;
        float rm=mod(cc.x-o3.z+o3.y,2.)<.5?1.:-1.,um=mod(cc.y+nV,2.)<.5?1.:-1.,mvr=mod(o3.y+nH,2.)<.5?1.:0.;
        float u1=mu;
        if((mst&4)!=0){float pk=mty==2?cc.x:(rm>0.?cc.x:cc.x-1.)+3.*cc.y;u1=clamp(mu*2.-fract(pk/8.),0.,1.);}
        float e=u1*u1*(3.-2.*u1),arc=4.*e*(1.-e);int st=mst&3;
        if(mty==1){
          // neighbours change places: one leaps over with a somersault while the other slides under; both roll; they pass
          // through each other; both flip
          bool lead=(mod(o3.z,2.)<.5)==(rm>0.);
          float hop=st==0?(lead?.62:0.):(st==1?.1:(st==2?0.:(lead?.7:.34)));
          float rt=st==0?(lead?1.:0.):(st==2?0.:1.);
          float stay=(1.-mvr)*arc;e*=mvr;arc*=mvr;
          dd=vec2(rm*e,hop*arc+.11*stay);ang=-rm*rt*TAU*e;scl=1.-(st==2&&!lead?.16:.08)*arc-.05*stay;
        }else if(mty==2){
          // rows change places: each figure climbs round the one above while that one comes down the other side
          float sw2=um*(mod(cc.x,2.)<.5?1.:-1.);
          dd=vec2(.4*sw2*arc,um*TY_H*e);ang=st==0?0.:-sw2*TAU*e;scl=1.-.1*arc;
        }else{
          // a somersault on the spot: everyone, or one half of the board and then the other
          float ev2=mod(cc.x+cc.y,2.)<.5?1.:-1.,on=st==0?1.:((ev2>0.)==(st==1)?1.:0.);
          dd=vec2(0.,.42*arc*on);ang=ev2*TAU*e*on;scl=1.-.1*arc*on;
        }
        vec2 w=X-Cc-dd;
        if(dot(w,w)>1.12*scl*scl)skip=true;
        float cs=cos(ang),sn2=sin(ang);
        Xc=Cc+vec2(cs*w.x+sn2*w.y,-sn2*w.x+cs*w.y)/scl;
      }
      q=Xc-vec2(cc.x,cc.y*TY_H);
      // Reject impossible neighbours before evaluating the joint curves.
      // Include the full travel of the hat in both orientations.
      skip=skip||max(abs(q.x-.5)-.72,abs(q.y-.65)-1.4)>0.;
      EA[0]=vec2(0.);EB[0]=vec2(1.,0.);ET[0]=1;ES[0]=1.;EI[0]=vec3(cc,0.);
      EA[1]=vec2(0.,TY_H);EB[1]=vec2(1.,TY_H);ET[1]=1;ES[1]=1.;EI[1]=vec3(cc+vec2(0.,1.),0.);
      EA[2]=vec2(0.);EB[2]=vec2(0.,TY_H);ET[2]=2;ES[2]=-1.;EI[2]=vec3(cc,1.);
      EA[3]=vec2(1.,0.);EB[3]=vec2(1.,TY_H);ET[3]=2;ES[3]=-1.;EI[3]=vec3(cc+vec2(1.,0.),1.);
      vec2 og=o3.xy;
      cell=og;fO=vec2(cc.x+.5,cc.y*TY_H);fS=1.;tq=q-vec2(.5,0.);sub=mod(og.x+og.y,2.);xw=cc.x+.5;
      eT=EI[1];eB=EI[0];
    }else if(fam==1){
      vec2 Xc=Xl;bool up;float i0;
      if(sp){
        // pairs of gnomes (one upright, one head down) turn half round the point between them, like two-bladed gears;
        // next time each turns with its other neighbour, so everyone cartwheels along the strip
        float cz=nH,mvz=1.;
        float pn=mod(cz+1.,2.),ma=floor(2.*Xl.x-.5),mb=ma-mod(ma-pn,2.);
        float m=mb+2.*float(cj/2)-2.;
        vec2 P=vec2(.5*m+.25,.5*S);
        float hm=floor(m*.5),ph=mod(hm,2.),sg2=(ph<.5?1.:-1.)*(mod(kS,2.)<.5?1.:-1.);
        float u1=(mst&1)!=0?clamp(mu*2.-ph,0.,1.):mu,e=u1*u1*(3.-2.*u1)*mvz,arc=4.*e*(1.-e);
        float ang=sg2*PI*e;scl=1.-.17*arc;
        vec2 w=Xl-P;
        if(dot(w,w)>3.7*scl*scl)skip=true;
        float cs=cos(ang),sn2=sin(ang);
        Xc=P+vec2(cs*w.x+sn2*w.y,-sn2*w.x+cs*w.y)/scl;
        float mtl=m+float(cj-(cj/2)*2);
        up=mod(mtl,2.)>.5;i0=up?(mtl-1.)*.5:-mtl*.5;
      }else{
        up=cj<3;if(Xl.y>.5*S)up=!up;
        int ck=cj<3?cj:cj-3;float o=ck==0?0.:(ck==1?-1.:1.);
        i0=floor(up?Xl.x:.5-Xl.x)+o;
      }
      vec2 qq=up?Xc:vec2(.5-Xc.x,S-Xc.y);
      q=qq-vec2(i0,0.);
      // The zip's two tips are half a pitch apart. Above the shoulder
      // even a fully bowed side cannot reach the more distant neighbour.
      float spread=.78-.56*max(0.,q.y-h1);
      skip=skip||max(abs(q.x-.5)-spread,max(-q.y,q.y-S+h1-.14))>0.;
      float iw=up?i0:-i0;
      float rw=kS*2.+(up?0.:1.);
      EA[0]=vec2(0.);EB[0]=vec2(1.,0.);ET[0]=0;ES[0]=1.;EI[0]=vec3(0.);
      EA[1]=vec2(0.,h1);EB[1]=vec2(.5,h1+hh);ET[1]=3;ES[1]=1.;EI[1]=vec3(2.*iw,kS,2.);
      EA[2]=vec2(1.,h1);EB[2]=vec2(.5,h1+hh);ET[2]=3;ES[2]=-1.;EI[2]=vec3(up?2.*iw+1.:2.*iw-1.,kS,2.);
      EA[3]=vec2(0.);EB[3]=vec2(0.,h1);ET[3]=4;ES[3]=-1.;EI[3]=vec3(up?iw:iw+.5,rw,4.);
      EA[4]=vec2(1.,0.);EB[4]=vec2(1.,h1);ET[4]=4;ES[4]=-1.;EI[4]=vec3(up?iw+1.:iw-.5,rw,4.);
      ne=5;
      // who stands here: places along the strip count in halves (upright figures on the odd ones); those that began on an odd
      // place always travel one way, the others the other way
      float cz2=nH;
      float mp=up?2.*iw+1.:2.*iw,m0=mod(mp-cz2,2.)>.5?mp-cz2:mp+cz2,od=mod(m0,2.);
      cell=vec2(mod(floor(m0*.5),128.)+(od>.5?0.:.37),kS*2.+(od>.5?0.:1.));
      fS=1.;tq=q-vec2(.5,0.);sub=od>.5?0.:1.;xw=up?iw+.5:iw;
      fO=vec2(xw+sl,kS*S+(up?.6:S-.6));
      eT=EI[1];eB=eT;
    }else{
      float a0=atan(uW.x,uW.y),m0=floor(a0/dW+.5)+(cj==0?0.:(cj==1?-1.:1.));
      float am=m0*dW,cs=cos(am),sn2=sin(am);
      q=vec2(cs*uW.x-sn2*uW.y,sn2*uW.x+cs*uW.y);
      float hx=1.25*Rw*sin(.5*dW),hy=1.25*Rw*cos(.5*dW);
      float mi=mod(m0,nW);
      EA[0]=vec2(-hx,hy);EB[0]=vec2(hx,hy);ET[0]=0;ES[0]=1.;EI[0]=vec3(0.);
      EA[1]=vec2(0.);EB[1]=vec2(-hx,hy);ET[1]=5;ES[1]=1.;EI[1]=vec3(cw.x,cw.y*13.+mi*.37,3.);
      EA[2]=vec2(0.);EB[2]=vec2(hx,hy);ET[2]=5;ES[2]=1.;EI[2]=vec3(cw.x,cw.y*13.+mod(mi+1.,nW)*.37,3.);
      ne=3;
      cell=vec2(cw.x*3.+mi,cw.y*5.+mi*2.);
      fS=2.*Rw*sin(.5*dW);tq=vec2(-q.x,Rw-q.y)/fS;fO=cw*3.;sub=0.;xw=cw.x*3.;
      // (eT keeps its first value, z 9 = no top edge. Do NOT assign it here again: with that one redundant assignment fxc
      // gives up on every loop round this one, error X3511 forced to unroll loop, found by bisecting the HLSL in v22)
    }
    if(!skip||(!sp&&cj==nc-1)){
#ifdef PHONE
      int todo=0;
      float margin=reach+.0001;
#define TY_TEST(n,r) todo|=tyCandidate(q,EA[n],EB[n],r,margin,n,par)
      if(fam==0){
        TY_TEST(0,.62);TY_TEST(1,.62);TY_TEST(2,.19);TY_TEST(3,.19);
      }else{
        // The straight base is horizontal, so it never crosses the ray.
        vec2 a=EA[0],v=EB[0]-a,p=q-a;float len=length(v);vec2 u=v/len;
        d=min(d,length(p-u*clamp(dot(p,u),0.,len)));
        if(fam==1){
          TY_TEST(1,.19);TY_TEST(2,.19);TY_TEST(3,.17);TY_TEST(4,.17);
        }else{
          TY_TEST(1,.08);TY_TEST(2,.08);
        }
      }
#undef TY_TEST
      // Consume the lowest bit first to retain the original edge order.
      // Constant subscripts keep the five local arrays out of indexed memory.
      for(int j=TY0;j<5;j++){
        if(todo==0)break;
        int bit=todo&(-todo);
        todo-=bit;
        vec2 A,B;float sg;vec3 id;int tab;
#define TY_PICK(n) {A=EA[n];B=EB[n];sg=ES[n];id=EI[n];tab=ET[n];}
        if(bit==1)TY_PICK(0)
        else if(bit==2)TY_PICK(1)
        else if(bit==4)TY_PICK(2)
        else if(bit==8)TY_PICK(3)
        else TY_PICK(4)
#undef TY_PICK
        bool same=(fam==1&&bit>=8)||(fam==2&&bit>=2);
        vec3 ea=tyEA(id,mv,cq);
        ea.z*=lv.y*(1.-float(clasp)*step(4.,float(bit)));
        if(ea.z<0.){ea.z=-ea.z;sg=-sg;if(tab==2){vec2 r=A;A=B;B=r;}}
        float dd=same?dS:d,sa=0.;
        tyEdge(q,A,B,tab,sg,ea,par,dd,sa);
        if(same)dS=dd;else d=dd;
      }
#else
      for(int e=TY0;e<ne;e++){
        bool same=(fam==1&&e>=3)||(fam==2&&e>=1);
        vec3 ea=ET[e]==0?vec3(0.,0.,1.):tyEA(EI[e],mv,cq);
        ea.z*=lv.y*(1.-float(clasp)*step(1.5,float(e)));
        vec2 A=EA[e],B=EB[e];float sg=ES[e];
        // a mirrored cut: the same curve on the other side of the edge (the side edges run the other way)
        if(ea.z<0.){ea.z=-ea.z;sg=-sg;if(ET[e]==2){A=EB[e];B=EA[e];}}
        float dd=same?dS:d,sa=same?s2:s1;tyEdge(q,A,B,ET[e],sg,ea,par,dd,sa);if(same){dS=dd;s2=sa;}else{d=dd;s1=sa;}
      }
#endif
      if(par>.5||(!sp&&cj==nc-1)){dm=d;dmS=dS;sA=dS<d?s2:s1;spr=sp;sS=scl;break;}
    }
  }
  float hs=h21(cell*1.37+9.1+float(fam)*3.3);
  vec3 mk=vec3(0.);
  float ampT=1.;bool flp=false;int pfm=0;
  float h2=h21(cell*2.31+71.3+float(fam));
  if(star){
    // the plate between four wheels is a figure too: hat up one horn, hands out along two, one pointed stocking down the last
    vec2 s0=floor(X)+.5,w=X-s0;
#ifdef PHONE
    // cw is already the nearest corner. Arc length is only used in HD.
    rim=length(X-cw)-Rw;
#else
    for(int j=TY0;j<4;j++){vec2 cn=s0+vec2(j<2?-.5:.5,(j&1)==0?-.5:.5);float rr=length(X-cn)-Rw;if(rr<rim){rim=rr;sR=atan(X.y-cn.y,X.x-cn.x)*Rw;}}
#endif
    cell=s0*2.+31.;hs=h21(cell);h2=h21(cell*2.31+71.3+float(fam));fS=.5;tq=w/fS;sub=1.;fO=s0*3.;xw=s0.x*3.;
    mk=vec3(0.,-.31,.3);
    Y=TyL(vec2(0.,.0),.13,.12,.19,vec2(0.,.99),.12,vec2(0.,-.4),.12,vec2(.15,-.12),vec2(.56,-.01),-.6,2,(int(hs*4.)&3)|(int(fract(hs*53.1)*4.)<<5)|(int(fract(hs*71.9)*4.)<<10),vec3(0.),vec2(0.));
  }else if(hub>0.){
    cell=vec2(77.+float(pl)*3.+float(cwT),33.);hs=h21(cell*1.37+9.1+float(fam)*3.3);tq=X;fS=1.;sub=0.;dm=1.-length(X);sA=atan(X.y,X.x);
    // (the mainspring at the pole is a cog with five small faces looking out of its windows: no big face in the middle)
    Y=TyL(vec2(0.,30.),.01,39.,.1,vec2(0.,42.),39.,vec2(0.),.74,vec2(9.,29.),vec2(9.2,29.),-9.,3,0,vec3(0.),vec2(0.));
  }else{
    float aS=tyAmp(xw,mv);flp=aS<0.&&fam==0;
    vec3 eU=flp?eB:eT,aT=eU.z>8.?vec3(0.,0.,1.):tyEA(eU,mv,cq);
    aT.z=abs(aT.z)*lv.y;
    ampT=fam==2?abs(aS)*lv.y:aT.z;
    int lk=(int(hs*8.)&3)|(lookB&4)|(fract(hs*37.7)<.085?8:0)|(int(fract(hs*53.1)*4.)<<5)|(int(fract(hs*71.9)*4.)<<10);
    if(fam<2)lk|=(fract(hs*19.3)<.4?512:0)|(fract(hs*47.3)<.5?(1+int(fract(hs*91.7)*3.))<<7:0);
    pfm=int(fract(h2*5731.)*3.);
    if(fam==0){Y=TyL(vec2(-.02*aT.x,.99),.2,1.135,.235,vec2(.025+.33*aT.x*aT.z,TY_H+.44*(1.+aT.y)*aT.z),TY_H,vec2(0.,.63),.19,vec2(.2,.8),vec2(.37,1.1),.44,0,lk,vec3(0.),vec2(0.));
      mk=pfm==0?vec3(.27,.3,.3):(pfm==1?vec3(.012,1.265,.25):vec3(0.,.63,.21));}
    else if(fam==1){Y=TyL(vec2(0.,.84),.23,1.07,.6,vec2(.0,h1+hh*aT.z),h1,vec2(0.,.36),.19,vec2(.28,.58),vec2(.42,.86),.2,1,lk,vec3(0.),vec2(0.));
      mk=pfm==2?vec3(0.,.36,.2):vec3(0.,1.28,.36);if(pfm==0)pfm=1;}
    else{Y=TyL(vec2(0.,.63),.165,.8,.3,vec2(0.,1.306),.8,vec2(0.,.33),.14,vec2(.17,.5),vec2(.3,.3),.16,1,lk,vec3(0.),vec2(0.));
      mk=vec3(0.,.33,.17);pfm=2;}
  }
  // the stamp: on one figure in three hundred and fifty for good, and for a second or two on the one the music picks
  {vec2 sc=vec2(uM2[2][1],uM2[2][2]);float sy=floor(sc.x/256.),sx2=sc.x-sy*256.;vec2 ic=mod(floor(cell),256.);
   float lit=(lv.x>.5&&fam<2&&!star&&abs(ic.x-sx2)<.3&&abs(ic.y-sy)<.3)?sc.y:0.;
   Y.mk=mk;Y.mq=vec2(lit,h2<.0028?1.:0.);Y.look|=pfm<<12;if(fract(h2*9173.)<.3&&pfm==0)Y.look|=16;}
  // behind a wave of blocks the figures unfold in the next palette
  int pcx=int(uP5.x+.5),plu=pl;
  if(act&&morph>0.&&(xw-mv.x)*(uM2[1][1]>=8.?1.:-1.)<0.)plu=((pcx>>4)&15)%TY_NPAL;
  bool hole=ns>0&&!spr;
  float aw=hole?0.:mix(awA,awB,sub);
  // (a lit stamp needs a figure that is awake)
  if(Y.mq.x>0.&&!hole)aw=max(aw,Y.mq.x);
  int sK=(pcx>>8)&7,hK=(pcx>>11)&7;
  int kk=int(mod(cell.x+2.*cell.y+float(cwT)+(fract(hs*11.3)<.5?float(sK):0.),4.));
  vec3 c1=TYQ[plu*8+1+kk],c2=TYQ[plu*8+1+((kk+2)&3)],c3=TYQ[plu*8+1+((kk+1+(fract(hs*7.9)<.4?hK:0))&3)],cr=TYQ[plu*8+5],mt=TYQ[plu*8+6],mo=TYQ[plu*8+7];
  // six skins: peach, rose, goblin green, sky, lemon, lilac; a quarter of the fourth enamel folded in so each palette owns them
  int ski=int(fract(hs*23.7)*6.);
  vec3 sk=ski==0?vec3(1.,.5,.24):ski==1?vec3(1.,.3,.4):ski==2?vec3(.42,.78,.14):ski==3?vec3(.2,.6,1.):ski==4?vec3(1.,.76,.08):vec3(.6,.36,1.);
  sk=mix(sk,TYQ[plu*8+1+((kk+3)&3)],.22);
  // (the cog at the pole of a ring layout sits on a deep disc)
  c2*=1.-.6*step(.5,hub);
  // red caps with a white band and a white bobble on about a third of them (that is their thing), every other colour on the rest
  {float rc=step(fract(hs*77.7),.34);c1=mix(c1,vec3(.84,.03,.05),rc);Y.look|=int(rc)*16384;}
  // the negative of a figure (asleep, or the hole a figure has just left): its second enamel pushed deep and pure, never toward grey
  vec3 cN=c2*c2;cN=cN/max(max(cN.r,max(cN.g,cN.b)),.02);
  {float hiF=clamp(max(max(uO2.z,uO2.w),uHat)*(.35+.65*hs)+.5*uB2.w*uB2.w*fract(hs*5.3),0.,1.);
   mt=mix(mt,vec3(1.,.97,.72),.6*hiF);cr=mix(cr,vec3(1.),.4*min(uHit,1.)*(sub<.5?1.:.5));
   c1=min(c1*(1.+.3*min(uKick,1.)*(fract(hs*3.1)<.5?1.:.5)),1.);c1=mix(c1,min(c1*1.5+.14,1.),.7*min(uHat,1.)*(fract(hs*17.)<.6?1.:.25));c3=mix(c3,min(c3*2.+.14,1.),max(uB2.x,uB2.y)*max(uB2.x,uB2.y));c2=min(c2*(.6+.55*min(uP3.y,1.)),1.);sk=mix(sk,min(sk*1.25,1.),uB2.x*uB2.x);}
  // the mids breathe in the big enamels: each figure on its own phase of the stripe swing (which runs faster as the mids rise), so
  // the plane glows in travelling patches and never pumps as one
  {float md=max(uB1.z,uB1.w),mO=max(uO1.z,uO1.w),ph=.5+.5*sin(TYSW*2.+hs*6.2832);
   float g=clamp(md*md*1.3+.55*mO,0.,1.)*(.3+.7*ph);
   c2=min(c2*(1.+.6*g)+.04*g,1.);c3=min(c3*(1.+.45*g)+.05*g,1.);c1=min(c1*(1.+.2*g),1.);}
  // every hat lights the faces and stripes of a different half of the crowd (the hat count picks which half), and the highs
  // gild the other half's enamel and every bit of brass
  {float ht=max(clamp(uHat*1.3,0.,1.),float((pcx>>17)&15)/15.),pick=step(.5,fract(hs*13.1+float(hK)*.381)),hG=ht*(.2+.8*pick);
   sk=mix(sk,min(sk*1.35+.12,1.),.6*hG);c3=mix(c3,min(c3*1.5+.1,1.),.45*hG);c2=mix(c2,min(c2*1.35+.09,1.),.3*hG*pick);
   float hi=max(uB2.z,uB2.w);hi=clamp(hi*hi*1.4+.6*max(uO2.z,uO2.w),0.,1.);
   c2=mix(c2,min(c2*1.3+.08,1.),.4*hi*(1.-.6*pick));mt=mix(mt,vec3(1.,.98,.85),.5*hi);}
  // (own + 4 where the giant under this pixel is skin, mitten or brass: there the small figures keep their own tunics, so a giant's head
  // and hands dissolve into many-coloured figures and never stand as one pale disc)
  float nf=step(3.5,own);own-=4.*nf;
  float hw3=fract(hs*61.7),oi=wT>0.?smoothstep(hw3-.05,hw3+.05,min(own,1.)*1.1-.05):1.;
  if(wT>0.){
    // a figure on a larger figure wears that figure's colour: its own enamels fold toward the enamel under it
    float tmx=max(T.r,max(T.g,T.b)),tmn=min(T.r,min(T.g,T.b));
    // small, it is a print in that enamel (two tones of it, never a blend of two colours); as the giant grows past the frame the
    // printed figures wake one by one, each whole and at once, into their own colours
    float sat=smoothstep(.15,.6,(tmx-tmn)/max(tmx,.05));vec3 Tb=T+.03,Td=mix(Tb*Tb*1.1,Tb*.7,.7);
    // (awake, a small figure still wears the giant's colour in its tunic: the giant's hat, sleeves, tunic and head stay coloured masses
    // made of small figures, each with its own hat and face)
    float wA=wT*(1.-oi),wB=wA,wC=wA,wD=max(wA,wT*(1.-clamp(own-1.,0.,1.))*(1.-nf));
    c1=mix(c1,Td,wA);c3=mix(c3,mix(Tb,Td,.5),wB);sk=mix(sk,min(Tb*1.2+.04*sat,1.),wC);mt=mix(mt,Tb*1.08,wB);cr=mix(cr,min(Tb*1.25+.05,1.),wC);mo=mix(mo,Td*.7,wC);
    c2=mix(c2,Tb,wD);c3=mix(c3,Tb*.72,wD-wA);cN=mix(cN,Tb,wD);
  }
  // laughter. Every kick opens the mouths; a snare (or a note) starts a ring that runs out across the plane from one figure; and
  // the fit itself spreads: it starts in a few places and takes the figures round them as it grows, until everyone has it
  float lw=0.,ldir=0.;
  for(int j=TY0;j<2;j++){vec2 wc=fm.zw+tyWp(j==0?uP4.x:uP4.z);float wa=j==0?uP4.y:uP4.w;vec2 dv=fO-wc;float dd=length(dv)-wa*3.4,g=exp(-dd*dd*1.1)*exp(-wa*.6)*step(0.,wa);if(g>lw){lw=g;ldir=dv.x<0.?-1.:1.;}}
  vec2 gq=fO/7.+vec2(uSection*.37+3.,uSection*.61);vec2 gi=floor(gq);
  float thr=.12+1.25*length(fract(gq)-.5-.3*(vec2(h21(gi),h21(gi+7.7))-.5));
  float Lb=clamp((hyst*1.3-thr)*1.6,0.,1.);
  float laugh=clamp(.06+Lb+(.25+.3*Lb)*uP2.w+lw,0.,1.)*(1.-.85*sup)*(1.-lv.w);
  float mo1=1.-ampT;
  vec4 an=vec4((th+hs*6.)*(fam==2?2.:1.)+TYSW*.3,uP3.z,(lw*.9+.25*uP2.w+.55*smoothstep(.45,.75,laugh))*(hs<.5?-1.:1.),ldir*step(.05,lw));
  float fi=0.;
  if(rim<min(dm,dmS))sA=sR;
  dm=min(dm,rim);
  float prs=max(uB2.x,uB2.y),hiL=max(uB2.z,uB2.w);
  // stripes ratchet (they do not scroll): a quarter of a stripe a hat and at a rate the mids set; hat patterns also on every tick of the
  // mechanism. Hands and collars fly up with the
  // presence band and on every onset of the mids
  vec4 an2=vec4(.25*float(hK+((pcx>>14)&7))*(fract(hs*5.7)<.5?1.:-1.),float(hK)*(fract(hs*17.)<.6?1.:0.)+2.*floor(th/(fam==2?.7854:1.)+.5),max(max(prs*prs,.8*max(uO1.z,uO1.w)),.9*lw),clamp(hiL*hiL*1.3,0.,1.));
  vec4 an3=vec4(lv.w,sup,clamp(uHat*1.3,0.,1.),float(hK));
  an2.w*=1.-step(.5,hub);
  vec2 tqd=tq;if(flp)tqd.y=TY_H-tqd.y;
  vec3 col=tyDraw(tqd,px/(fS*sS),Y,laugh,hs,mat3(c1,c2,sk),mat3(c3,mt,cr),mo,an,an2,an3,(star||hub>0.)?0.:(hole?1.:mo1),min(dm,dmS)/fS,fi,fab);
  // asleep, a tile is its own negative: deep enamel, the drawing in bright wire. So is the hole a figure has just jumped out of.
  if(aw<.999){float lm=dot(col,vec3(.3,.5,.2));
   vec3 nb=cN*(.66+.3*smoothstep(.1,.7,lm));
   vec3 neg=mix(nb,min(mix(cr,mt,.5)*1.1,1.),fi);
   col=mix(neg,col,smoothstep(.3,.9,aw));fi*=mix(.0,1.,smoothstep(.2,.8,aw));}
  float wb=clamp(.02*fS,.6*px,7.*px*uRes.y/700.)*lv.z;
  float awO=max(awA,awB),dO=min(dm,dmS)*sS;
  float io=max(clamp(.5-(dm*sS-wb)/px,0.,1.)*mix(.4,1.,awO),clamp(.5-(dmS*sS-wb)/px,0.,1.)*mix(.35,1.,max(aw,hole?1.:0.)))*smoothstep(0.,.12,lv.z);
  ink=max(fi,io);
  // the highs run a bright wire just inside every outline (the ink itself stays ink)
  {float hiW=max(uB2.z,uB2.w),g=clamp(hiW*hiW*.85+.7*max(uO2.z,uO2.w),0.,1.)*mix(.55,1.,fract(hs*7.7));
   float dw=abs(dO-3.1*wb)-.75*wb;col=mix(col,mix(mt,vec3(1.),.5),clamp(.5-dw/px,0.,1.)*g*aw*(1.-smoothstep(.03,.07,px/fS)));}
  // the outlines themselves turn out to be chains of tiny figures holding hands
#if HD>=1
  {float wc=wb*(1.+2.6*chn),sp=wc*2.5+1e-5,Lc=TAU*Rw;
    sp=(dm<=rim+1e-5&&rim<900.)?Lc/max(1.,floor(Lc/sp+.5)):sp;
    float v=sA/sp,ib=abs(floor(v+.5)),f=(fract(v+.5)-.5)*sp,f2=(fract(v)-.5)*sp;
    float dh=length(vec2(f,dO))-wc*.8,hm=clamp(.5-dh/px,0.,1.)*chn;
    float dh2=length(vec2(f2,dO))-wc*.36,hm2=clamp(.5-dh2/px,0.,1.)*chn;
    float t3=mod(ib,3.);
    vec3 hc=mix(mix(TYQ[plu*8+5],vec3(1.,.5,.24),step(.5,t3)),vec3(.42,.78,.14),step(1.5,t3));
    col=mix(col,TYQ[plu*8+6],hm2);col=mix(col,hc,hm);
    float ie=clamp(.5-(length(vec2(abs(f)-.3*wc,dO))-.15*wc)/px,0.,1.);
    ink=max(ink*(1.-max(hm,hm2)),max(ie*hm,max(clamp(.5-(abs(dh)-.3*wb)/px,0.,1.),clamp(.5-(abs(dh2)-.25*wb)/px,0.,1.))*chn));
  }
#endif
  // small figures carry lighter line work, so a print of them stays colour, not ink
  float lf=mix(1.,.5,smoothstep(.012,.05,px/fS));
  ink*=lf;ex=vec2(io*lf,oi);
  return col;
}
// the layouts: where a pixel is on the plane of tiles, and how many tile units one frame height covers there
float tyShd=1.;
vec2 tyLog(vec2 d){return vec2(.5*log(max(dot(d,d),1e-12)),atan(d.y,d.x));}
vec2 tyMap(vec2 z,float lc,float hr,out float J,out float hubR,out vec2 hubP){
  int code=int(lc+.5),lay=code&3,ai=(code>>2)&15;
  float ang=float(ai)*TAU/16.;
  hubR=0.;hubP=vec2(0.);tyShd=1.;
  const float B=2.5;
  if(lay==0){J=B;return rot(ang)*z*B;}
  // three: the banner. The flat plane, set flying: its rows ripple like cloth in a wind that runs with the stripe swing, and the bass
  // swells the waves
  // (8 Dec) four and five: the parade. The plane laid down as a floor seen in perspective, the far rows up the frame (five: a ceiling,
  // the far rows down the frame); the rows march toward us two figures on every second kick. Six and seven: the staircase, the
  // rows climbing steps with flat treads, up to the right or to the left
  if(lay==3&&ai>=4&&ai<=5){float zm=max(uZoom,.05),kp=ai==4?.72:-.72,w=1.-kp*clamp(z.y*zm,-.62,.62);
    J=B*1.25/pow(w,1.5);return B*1.25*vec2(z.x/w,(1./w-1.)/(kp*zm));}
  // (9 Dec: the staircase is gone; the owner found its wavy diagonal rows sliding past each other did not work)
  // eight: the conga. One strip of figures wound into a spiral round the cog at the middle, a turn of the strip for each turn of the
  // spiral, a brass rail between the turns; the line dances along it (in, and after two bars out again) on the beat
  if(lay==3&&ai==8){float P=.9,r=length(z),a=atan(-z.y,z.x+1e-8)/TAU,n=floor(r/P-a),w=r/P-a-n,tc=n+a+.5;
    // Continue the first turn along the tangent of the length curve.
    // Its speed stays positive right up to the small pinion, even where
    // the old constant clamp would stretch a single pixel across an arc.
    float inner=min(tc-.375,0.);
    J=3.25/P;hubR=min(.48*P,.086/max(uZoom,.05));
    return vec2(PI*(tc*tc-inner*inner)*3.25,w*3.25);}
  // nine: the carousel. The plane wrapped round a great drum seen from a little above: the rows bow, the figures crowd together
  // toward its edges, and it steps round on the beat
  if(lay==3&&ai==9){float zm=max(uZoom,.05),Rs=.6*max(uRes.x/uRes.y,1.),ph=asin(clamp(z.x*zm/Rs,-.999,.999)),cph=cos(ph);
    float H=z.y*zm+.3*Rs*(cph-1.);tyShd=.74+.26*cph;J=B*1.2/max(cph,.25);return B*1.2*vec2(Rs*ph,H)/zm;}
  // Ten: alternate columns clasp hands round their neighbours' boots.
  if(lay==3&&ai==10){J=B;return z*B;}
  if(lay==3){
    // Space the banner out on long shots so the folds still contain whole faces.
    float pitch=B*mix(.94,1.8,smoothstep(.36,1.7,uZoom));
    vec2 q=rot(ang)*z*pitch;float t=TYSW,a1=.42*(1.+.9*min(uP3.y,1.2));
    float sy=sin(q.x*.85+t),sx=sin(q.y*.62-t+1.3);
    q.y+=a1*sy;q.x+=.6*a1*sx;
    J=pitch*(1.+.25*a1);return q;}
  // (a ring layout with its pole in the middle and twelve or sixteen figures a ring: one whole figure in every wedge of the
  // kaleidoscope when that is folded twelve or sixteen times)
  bool cen=lay==1&&ai>=12;
  float N0=cen&&ai==13?16.:12.,c=N0/TAU;
  if(lay==1){
    vec2 po=cen?vec2(0.):.12*vec2(cos(ang),sin(ang));vec2 d=z-po,L=tyLog(d);
    J=c/max(length(d),1e-5);hubP=po;hubR=hr;
    vec2 X=vec2(L.y*c,L.x*c);
    // (fourteen and fifteen: the whirl. The same rings, sheared so each ring runs on into the next: twelve arms of figures wind in
    // to the cog at the pole, one way or the other; a whole turn still lands twelve figures on, so nothing is cut)
    if(ai>=14){float k=ai==14?.6:-.6;X.x+=k*X.y;J*=1.+.3*k*k;}
    return X;
  }
  // two poles: the rings pour out of one and into the other
  float a=.62;vec2 dr=vec2(cos(ang),sin(ang)*.6),d1=z-a*dr,d2=z+a*dr;
  vec2 L=tyLog(d1)-tyLog(d2);
  vec2 i1=vec2(d1.x,-d1.y)/max(dot(d1,d1),1e-9),i2=vec2(d2.x,-d2.y)/max(dot(d2,d2),1e-9);
  J=c*length(i1-i2);
  if(dot(d1,d1)<dot(d2,d2)){hubP=a*dr;}else{hubP=-a*dr;}
  hubR=min(hr,.8*a*length(dr));
  return vec2(L.y*c,L.x*c);
}
vec4 tySlot(int s){return s==0?vec4(uM1[0][0],uM1[0][1],uM1[0][2],uM1[1][0]):s==1?vec4(uM1[1][1],uM1[1][2],uM1[2][0],uM1[2][1]):vec4(uM2[0][0],uM2[0][1],uM2[0][2],uM2[1][0]);}
float tyFsc(vec4 fm,int lay){int fq=int(fm.x+.5)&3;return lay==0?(fq==1?1.1:1.):1.;}
// everything for one layout: levels from large to small, each wearing the one above.
// sh: which family leads (0 on this side of a seam, 1 or 2 on the far side); af: how much of the cut this pixel keeps
vec3 tyScene(vec2 p,float lc,int pl,float sh,float af,out float inkA){
  float zm=max(uZoom,.05),D=uP1.w;
  int lay=int(lc+.5)&3,ai3=(int(lc+.5)>>2)&15;bool cng=lay==3&&ai3==8,crs=lay==3&&ai3==9;
  float J,hubR;vec2 hubP;
  vec2 z=p/zm/(1.+.018*uP2.w);
  float hst=max(.062,40./uRes.y);
  vec2 Xb=tyMap(z,lc,hst*1.0913/zm,J,hubR,hubP);
  J/=zm;
  // figure height on screen at level 0
  float h0=1.75/J;
  if(lay!=0)D=0.;
  // the largest level is the first whose figures are no taller than 1.6 frames
  float l0f=ceil(D+log(h0/1.6)/log(TY_S));
  if(lay!=0)l0f=max(l0f,0.);
  vec3 T=vec3(0.);float wT=0.;inkA=0.;vec3 col=vec3(0.);
  float hubM=0.,fabP=1.,ownP=0.,inkT=0.,inkO=0.;int plk=pl;
  if(hubR>0.){float rr=length(z-hubP)/hubR;hubM=rr<1.?1.:0.;}
  for(int k=TY0;k<TY_NL;k++){
    float l=l0f+float(k),u=l-D,sc=pow(TY_S,u);
    int slot=int(mod(l+300.+sh,3.));
    vec4 fm=tySlot(slot);
    float th=slot==0?uP1.x:slot==1?uP1.y:uP1.z,thL=slot==0?uP2.x:slot==1?uP2.y:uP2.z;
    float fsc=tyFsc(fm,lay);
    float h=h0/(sc*fsc);
    #if HD>=3
    float vis=smoothstep(.012,.022,h)*smoothstep(44.,52.,h*uRes.y),
#elif HD>=1
    float vis=smoothstep(.03,.055,h)*smoothstep(44.,52.,h*uRes.y),
#else
    float vis=smoothstep(.05,.085,h)*smoothstep(44.,52.,h*uRes.y),
#endif
      // (wave 3) a giant is outlined only while it is a drawn figure: its line thins away over exactly the span in which the elves
      // printed on it wake into their own colours and cover its drawing (.7 to .78 frames). Past that it is a body made of elves and
      // nothing else (colour masses to 1.55): never a rim, spokes or wavy seams drawn over figures that do not show it
      giant=1.-smoothstep(.7,.78,h);
    if(k==0)vis=1.;
#ifdef PHONE
    // A solid outer line always wins. Before the small figures wake
    // (ownP == 0), their blend also vanishes under solid ink or zero fabric.
    if(k>0&&(vis<=0.||hubM>0.||inkO==1.||(ownP==0.&&(fabP==0.||inkT==1.))))break;
#else
    if(k>0&&(vis<=0.||hubM>0.))break;
#endif
    if((int(fm.x+.5)&4)!=0&&k>0)break;
    // (the rings and the parade pour across their rows; the conga and the carousel step along them)
    vec2 X=(Xb+(lay!=0?(cng||crs?vec2(1.,0.):vec2(0.,1.3))*uM2[2][0]:vec2(0.)))*sc*fsc+fm.zw;
    // (the conga's strip is exactly one strip of figures, so its turns meet at the strips' straight edges)
    if(cng&&k==0&&sc<1.01){int fq=int(fm.x+.5)&3;X.y=Xb.y-(fq==2?1.625:(fq==0?.33:0.));}
    // One boundary per pair, not two overlapping silhouettes. A mitten
    // protruding from the left cuts the same recess into the right. Map
    // both half-cells back to the straight side with a common fixed centre.
    bool clasp=lay==3&&ai3==10&&k==0;
    if(clasp){
      fm.x-=mod(fm.x,4.);
      float joint=floor(X.x+.5),dx=X.x-joint;
      float phase=X.y*(TAU/TY_H),wave=sin(phase);
      float cuff=wave*(.095+.043*uP3.y+.068*cos(phase))+.042*sin(3.*phase);
      float cut=(1.-2.*mod(joint,2.))*cuff;
      X.x=joint+(dx-cut)/(1.-2.*sign(dx-cut)*cut);
      float turn=1.-2.*mod(floor(X.x),2.);
      X.y*=turn;
    }
    float ik,fb;vec3 c;vec2 ex;
    bool hb=hubM>0.;
    // (wave 3: the face goes between .7 and .77, was .72 to .8, with the waking of the elves: no see-through face left over them)
    // no face ever takes the frame: a figure taller than about .7 of the frame loses its face, the figures printed on it wake one
    // by one into their own colours and cover its drawing (a body made of small figures); last its outline thins away
    vec4 lv=vec4(lay==0&&sh<.5?1.:0.,af,k==0?giant:1.,k==0?smoothstep(.7,.77,h):0.);
    if(clasp)lv.x=-1.;
    // The pinion already has local coordinates. Do not divide them by
    // the three-tile wheel pitch a second time on a wheels visit.
    if(cng&&hb)fm.x-=2.*step(2.,mod(fm.x,4.));
    c=tyLevel(hb?(z-hubP)/hubR:X,hb?1./(uRes.y*zm*hubR):J*sc*fsc/uRes.y,fm,th,thL,plk,T,hb?0.:wT,k==1?ownP+4.*step(fabP,.5):ownP,hubM,lv,ik,fb,ex);
    if(k==0&&mod(floor(fm.y+.5),256.)>0.&&(X.x-uM2[1][2]-fm.z)*(uM2[1][1]>=8.?1.:-1.)<0.)plk=((int(uP5.x+.5)>>4)&15)%TY_NPAL;
    if(hb){col=c;inkA=ik;break;}
    // (ownP: 0 to 1 the small figures wake; 1 to 2 they stop wearing the giant's colour in their tunics, just before the giant goes)
    // (wave 3: they wake between .7 and .77 of the frame, was .74 to .84; nothing changes below .7, so zoom 1 is as it was: a figure that large with its face going was a frame of
    // plain enamel with tone-on-tone prints, the one framing where colour hid the drawing; now the elves and their lines are there)
    if(k==0){col=c;inkT=ik;inkO=ex.x;inkA=ik;wT=1.;fabP=fb;ownP=smoothstep(.7,.77,h)+smoothstep(1.3,1.55,h);}
    else{float wE=wT*(1.-ex.y);c=mix(c,mix(TYQ[pl*8],T*.58,.88*wE),ik*mix(1.,.72,wE));float al=vis*mix(fabP,1.,ex.y);col=mix(col,c,al);
      if(k==1)inkA=max(inkO,inkT*(1.-vis*ex.y));
      wT=1.;fabP=fb;ownP=0.;}
    T=c;
  }
  // the conga's rail between the turns: brass between two lines of ink
  if(cng&&hubM<.5){float w=Xb.y/3.25,dw=min(w,1.-w)*.9*zm,ps=1./uRes.y,rw=max(.0055,1.6*ps);
    col=mix(col,TYQ[pl*8+6],clamp(.5-(dw-rw)/ps,0.,1.));inkA=max(inkA*step(rw,dw),clamp(.5-(abs(dw-rw)-max(.0012,.6*ps))/ps,0.,1.));}
  return col;
}
// The whole foreground uses one set of paints. Fetch it once, including
// on a seam, and select from four enamels locally for every small part.
vec3 tyEnamel(mat4x3 enamels,float index){
  return enamels*step(abs(vec4(0.,1.,2.,3.)-floor(index)),vec4(.5));
}
#if HD>=1
// Two tracks at different speeds. The little rear arcade shows the big figures
// through its arches. Leave a dark lip above the brass for the soles to land on.
vec3 tyTrack(vec3 col,vec2 q,float px,mat4x3 paints,mat3 trim,float front,float detail){
  float pitch=mix(.189,.122,front),x=(q.x+uMT*mix(.031,.069,front))/pitch+uSeed.w*31.;
  float tile=floor(x),u=(fract(x)-.5)*pitch,a=abs(u),y=q.y;
  vec3 ink=trim[0],gold=trim[2],paint=tyEnamel(paints,mod(tile,4.));
  float line=max(.0016,.72*px);
  float arch=length(vec2(u,y+.103))-.075;
  float edge=mix(max(arch,y+.017),1.,front);
  float d=max(-edge,y-.005);
  vec3 tr=mix(ink,paint*.46,TYA(d+line*2.));
  float band=mix(.01,.019,front);
  float lip=abs(y+band)-band+.004;
  tr=mix(tr,ink,TYA(lip-line*1.7));
  tr=mix(tr,gold*(.52+.44*step(-band,y)),TYA(lip));
  float join=min(.5*pitch-a,abs(a-.042)-.001);
  tr=mix(tr,ink,TYA(join-line)*TYA(lip)*front);
  float stone=max(abs(y+band)-.014,a-.037);
  tr=mix(tr,ink,TYA(stone)*front);
  float chase=step(mod(tile+floor(mod(uP5.x/2048.,8.)),4.),.5);
  tr=mix(tr,paint*(.8+.55*chase*min(uHat,1.)),TYA(stone+.002)*front);
  // Stamps on the path. Domed, pointed and parasol caps alternate with
  // stars, moons and lozenges. All are set into a dark bed in the enamel.
  if(stone+.04*(1.-front)<.002){
    vec2 b=vec2(a,y+band)/.012;
    float id=mod(tile*5.,8.);
    float kind=mod(id,3.);
    float cap=mix(length(vec2(b.x,b.y+.09))-.88,b.x+.74*b.y-.75,step(.5,kind));
    cap=mix(cap,length(b*vec2(.91,1.85))-.89,step(1.5,kind));
    cap=max(cap,-.08-b.y);
    float shroom=min(cap,max(b.x-.22,abs(b.y+.44)-.43));
    float star=max(b.x,abs(b.y))+1.75*min(b.x,abs(b.y))-.95;
    float moon=max(length(b)-.9,.72-length(vec2(b.x,b.y-.42)));
    float mark=mix(shroom,mix(star,moon,step(5.,id)),mod(id,2.));
    mark=mix(mark,b.x+abs(b.y)-.8,step(5.5,id)*step(id,6.5));
    float bed=max(b.x-1.5,abs(b.y)-1.);
    vec3 stamp=mix(trim[1],gold,(1.-mod(id,2.))*step(id,4.)*step(cap,0.));
    tr=mix(tr,ink,TYA(bed*.012));
    tr=mix(tr,stamp,TYA(mark*.012));
    float nail=abs(a-.028)+abs(y+band)-.003;
    tr=mix(tr,gold,TYA(nail)*detail);
  }
  // Gilt beading picks out the arches, alternating with lozenges on the front path.
  float bead=abs(arch-.007)-.002;
  tr=mix(tr,gold,TYA(bead)*step(y,-.019)*(1.-front));
  float gem=abs(a-.051)+abs(y+band)-.006;
  tr=mix(tr,ink,TYA(gem-line)*front);
  tr=mix(tr,trim[1]*(.45+.5*min(uHigh,1.)+.4*chase),TYA(gem)*front*detail);
  // The arches are open. Let the deeper rows show through in shadow.
  col=mix(col,ink,(.54-.18*front)*detail*smoothstep(-.02,.018,y)* (1.-smoothstep(.025,.109,y)));
  return mix(col,tr,TYA(d)*detail);
}
#endif
// The front band plays a seven-place refrain, with the little runner
// bringing up the rear. One cell per marcher, even on the double axle.
// The slower line has a rest after each pair until a section calls a trio.
vec3 tyWalk(vec3 col,vec2 q,float Hs,float yb,float spd,float sd,mat4x3 paints,mat3 trim,float fpx,float beat,float salute,int trios){
  float W=mix(.244,.20,sd),wx=q.x+spd*uMT+sd*37.;
#if HD>=1
  // A row of wind-up flowers between the marchers, on the same moving path.
  // Centre each stalk on the joint between two cells, out of reach of both pairs of boots.
  float pe=fpx/Hs,lw=max(.026,.63*pe),tyGround=(q.y-yb)/Hs;
  float detail=smoothstep(.45,1.6,uDetail)*(1.-smoothstep(.012,.028,pe));
  float joint=floor(wx/W+.5),x=(wx-joint*W)/Hs;
  float seed=h11(joint*3.91+sd*11.);
  float carriage=step(abs(mod(joint,7.)-5.5),.5);
  if(max(max(sd+carriage,abs(x)-.48),max(tyGround-1.12,.19-seed))<=0.){
    float spin=TYSW+TYSPIN+seed*TAU;
    float hgt=.31+.29*fract(seed*4.7)+.14*uP3.y;
    vec2 b=vec2(x,tyGround)-vec2(.09*uP3.x,hgt);
    float r=length(b),a=atan(b.y,b.x+1e-7)+spin*(1.-2.*step(.58,seed));
    float petal=cos((5.+floor(seed*3.))*a);
    float edge=r-.185-.055*uP3.y-.061*petal;
    float stem=max(abs(x-.09*uP3.x*tyGround/hgt)-.022,max(-tyGround,b.y));
    float leaf=length(vec2(abs(x)-.138,(tyGround-.17-.49*abs(x))*2.))-.134;
    float d=min(min(stem,leaf),edge);
    vec3 ink=trim[0],brass=trim[2],c=tyEnamel(paints,seed*4.);
    vec3 enamel=mix(brass,paints[1],step(leaf,0.));
    enamel=mix(enamel,c*(.76+.24*petal),step(edge,.01));
    enamel=mix(enamel,brass,step(r,.104));
    enamel=mix(enamel,trim[1],step(r,.037+.031*min(uHat,1.)));
    float mark=min(abs(d),abs(r-.105));
    col=mix(col,ink,clamp(.5-(d-lw)/pe,0.,1.)*detail);
    col=mix(col,enamel,clamp(.5-(lw-mark)/pe,0.,1.)*step(d,0.)*detail);
  }
#endif
  float n=floor(wx/W),h=h11(n*7.13+sd*3.1);
  float trio=floor(n/3.),called=sd*float((trios>>int(mod(trio,7.)))&1);
  float seat=mod(n,3.),place=mod(n,7.);
  float present=1.-sd*step(1.5,seat)*(1.-called);
  // Captain, side drum, horn, wheel, lamp or juggler, float and runner.
  float role=place+step(.5,place)+step(abs(place-3.),.1);
  role=mix(role,mix(1.,4.,step(.5,h)),step(abs(place-4.),.1));
  role=mix(role,mix(1.+mod(floor(4.*h),4.),seat+step(.5,seat),called),sd);
  int pr=int(floor(role));
  float run=step(6.5,role),cart=step(abs(role-6.),.1),rider=step(abs(role-5.),.1);
  float flyer=cart+rider;
  float size=mix(.87+.16*fract(h*6.1),.59,run+cart);
  size=mix(size,.80,rider);
  size=mix(size,.97,called);
  float hop=salute*(.22+.11*run)*(1.-.72*flyer);
  float rush=.5+.5*cos(2.2*uTime);
  float dx=(fract(wx/W)-.5)*W;
  // Leave room by the float. The straggler falls back, then scampers up to it.
  float stride=dx+Hs*(run*(.97*rush-.42)+.22*step(.5,place)*step(place,2.5)*(1.-sd));
  float offset=mix((.5-fract(h*5.3))*.032,.012*seat,called);
  vec2 t=vec2(stride+offset*(1.-cart-run),q.y-yb)/Hs;
#if HD==0
  float pe=fpx/Hs,lw=max(.026,.63*pe);
#else
  // Contact shadows stay on the rail during the hop.
  float foot=length(vec2(t.x*.78,t.y*6.))-.29;
  col=mix(col,trim[0],.83*present*detail*clamp(.5-foot/(4.*pe),0.,1.));
#endif
  // A narrow pool of ink under each pair of boots, with the print
  // showing between. Avoid putting a fixed strip across the whole cloth.
  vec2 shade=vec2(t.x*(1.94-cart),t.y-.62);
  float pool=dot(shade,shade);
  col*=1.-.46*present*(1.-smoothstep(.10,.90,pool));
  float spread=.55+.42*cart+.59*step(role,.5)+.35*step(abs(role-3.),.1);
#if HD>=1
  spread+=.24*run;
#endif
  if(present>.5&&abs(t.x)<spread+pe&&t.y>-.06&&t.y<2.1){
    float hue=mix(fract(h*2.3)*3.99,mod(trio,4.),called);
    vec3 ik=trim[0],cA=tyEnamel(paints,hue),cB=tyEnamel(paints,mod(hue+1.+floor(fract(h*4.9)*3.),4.)),sk=trim[1],br=trim[2];
    // Keep the ink outside the small parts, so a hand, a stick or the curl
    // of a boot still has colour in its centre on the small render targets.
#define TYWF(dd,cc) {float d_=(dd);col=mix(col,ik,clamp(.5-(d_-lw)/pe,0.,1.));col=mix(col,cc,clamp(.5-d_/pe,0.,1.));}
    t.y-=hop;
    vec2 pedal=vec2(0.);
    if(flyer>.5){
      // A mushroom carriage and a unicycle share the turning brass wheels.
      float radius=.246-.099*cart;
      vec2 axle=vec2(t.x-sign(t.x)*cart*.56,t.y-radius);
      vec2 hub=axle/radius;
      float wheel=length(hub);
      float angle=spd*uMT/(Hs*radius);
      mat2 turn=rot(-angle);
      vec2 wh=turn*hub;
      // The crank and both boots share the angle of the same spoke.
      pedal=vec2(turn[0].x,turn[1].x)*.128;
      float spoke=min(abs(wh.x),abs(wh.y));
      vec3 rim=mix(ik,cB,step(spoke,.12));
      rim=mix(rim,br,step(.79,wheel)+step(wheel,.27));
#if HD>=1
      float fine=smoothstep(.8,1.75,uDetail)*(1.-smoothstep(.018,.039,pe));
      float bolt=abs(wheel-.886)-.031;
      rim=mix(rim,sk,clamp(.5-bolt*radius/pe,0.,1.)*fine);
#endif
      TYWF((wheel-1.)*radius,rim)
      if(rider>.5){
        float post=max(abs(t.x)-.029,abs(t.y-.418)-.171);
        float seatD=max(abs(t.x)-.142,abs(t.y-.573)-.038);
        TYWF(min(post,seatD),br)
      }
      if(cart>.5){
        vec2 m=t-vec2(0.,.39);
        float base=max(abs(m.x)-.86,abs(m.y+.105)-.077);
        vec3 rail=br;
#if HD>=1
        // Alternating studs and lozenges repeat the paving on the carriage.
        float u=abs(fract(m.x/.25)-.5)*.25;
        float inlay=u+abs(m.y+.105)-.063;
        rail=mix(rail,mix(cB,ik,step(-.023,inlay)),clamp(.5-inlay/pe,0.,1.)*fine);
        rail=mix(rail,sk,clamp(.5-(length(vec2(.125-u,m.y+.105))-.021)/pe,0.,1.)*fine);
#endif
        TYWF(base,rail)
        float cap=max(length(m*vec2(1.,2.8))-.82,-m.y)*.5;
        float spot=length(vec2(mod(m.x+.125,.25)-.125,m.y-.108));
        TYWF(cap,mix(cA,sk,step(spot,.062)))
      }
      t.y-=mix(.384,.677,cart);
    }
    t/=size;pe/=size;lw/=size;
    float ph=PI*beat*(1.+run)+PI*mod(n,2.);
    float sp=sin(ph),cp=cos(ph),g=floor(fract(h*3.1)*4.);
    float skip=step(abs(g-2.),.1),waddle=step(2.5,g)*(1.-flyer);
    float S=.13-.075*waddle+.13*run,L=.092+.096*step(abs(g-1.),.1)+.11*run;
    float bo=((.037+.054*skip+.08*run)*abs(sp)+.032*uP3.y)*(1.-.86*flyer);
    float tilt=(.105*waddle+.03)*sp*step(.5,role)-.13*run;
    vec2 v=rot(tilt)*(t-vec2(0.,bo));
    // Lift the outside foot, then let the other boot take the weight.
    vec2 fA=vec2(S*cp,L*max(0.,sp)),fB=vec2(-S*cp,L*max(0.,-sp));
    fA=mix(fA,vec2(.101,-.008),cart);
    fB=mix(fB,vec2(-.101,-.008),cart);
    fA=mix(fA,vec2(.03,-.22)+pedal,rider);
    fB=mix(fB,vec2(.03,-.22)-pedal,rider);
    vec3 stk=mix(cB,sk,step(.5,fract(t.y*13.)));
    TYWF(tySeg(t,vec2(.05,.3+bo),fB+vec2(0.,.07))-.052,stk)
    TYWF(min((length((t-fB-vec2(-.03,.05))/vec2(.1,.055))-1.)*.055,length(t-fB-vec2(-.115,.08))-.026),br)
    TYWF(tySeg(t,vec2(-.05,.3+bo),fA+vec2(0.,.07))-.052,stk)
    TYWF(min((length((t-fA-vec2(-.03,.05))/vec2(.1,.055))-1.)*.055,length(t-fA-vec2(-.115,.08))-.026),br)
#if HD>=1
    // Two gold stitches in a flapping scarf identify the little straggler.
    if(run>.5){
      vec2 r=v-vec2(.08,.584);
      r.y-=r.x*(.17+.16*sp)+.064*sin(r.x*10.-ph);
      float edge=max(max(-r.x,r.x-.937+.92*abs(r.y)),abs(r.y)-.076);
      float stitch=abs(abs(r.x-.74)-.056)-.022;
      TYWF(edge,mix(cB,br,step(stitch,0.)*detail))
    }
#endif
    // The back arm and zigzag tunic.
    TYWF(tySeg(v,vec2(.08,.56),vec2(.16+.12*cp,.36+.34*salute))-.039,cA*.8)
    float ty=clamp((v.y-.26)/.36,0.,1.),dt=max(abs(v.x)-mix(.25,.15,ty),max(.26+.048*abs(fract(v.x*9.)-.5)-v.y,v.y-.62));
    TYWF(dt,cA)
    float db=max(abs(v.y-.37)-.024,dt+.005);col=mix(col,br,clamp(.5-db/pe,0.,1.));
    // A forked standard with a diamond picked out in the same cream as the faces.
    vec2 hd=vec2(-.26,.6+.13*cp+.24*salute);
    if(pr==0){
      hd=vec2(-.33,.56);
      vec2 flag=v-hd;flag.x+=flag.y*(.085+.036*sp);
      TYWF(max(abs(flag.x)-.02,abs(flag.y-.23)-.63),br)
      TYWF(length(flag-vec2(0.,.88))-.054,sk)
      flag.y-=.56+.06*sin(7.*flag.x+ph*2.)-.055*flag.x;
      float banner=max(max(flag.x+.015,-flag.x-.43-.63*abs(flag.y)),abs(flag.y)-.20);
      vec2 gem=abs(flag+vec2(.237,0.));
      float star=dot(gem,vec2(1.,.84))-.11;
#if HD>=1
      star+=detail*(.84*min(gem.x,gem.y)-.02);
#endif
      TYWF(banner,mix(mix(cB,br,step(-.037,banner)),sk,step(star,0.)))
    }
    if(pr==1){
      hd=vec2(-.27,.55);
      TYWF(tySeg(v,hd,vec2(-.35,1.02))-.018,br)
      TYWF(max(abs(v.x+.35)-.075,abs(v.y-.87)-.102),mix(br,sk,clamp(uMid*1.6,0.,1.)))
    }
    if(pr==2){
      hd=vec2(-.16,.60+.13*abs(sp));
      vec2 dr=v-vec2(-.24,.404);
      float shell=max(abs(dr.x)-.195,abs(dr.y)-.112);
      float lace=abs(abs(fract(8.*dr.x)-.5)-.25-2.15*dr.y);
      vec3 drum=mix(cB,sk,step(lace,.077));
      TYWF(shell,mix(drum,br,step(.078,abs(dr.y))))
      vec2 mallet=hd+vec2(-.205,-.046-.039*min(uP2.w,1.));
      TYWF(tySeg(v,hd,mallet)-.015,br)
#if HD>=1
      TYWF(length(v-mallet)-.035,sk)
#endif
    }
    if(pr==3){
      hd=vec2(-.32,.727);
      vec2 horn=v-vec2(-.17,.69);
      horn.y+=horn.x*(.28+.12*sp+.42*salute);
      float bell=max(abs(horn.x+.226)-.226,abs(horn.y)-.027-.59*max(-horn.x-.257,0.));
      TYWF(bell,br)
      TYWF(max(abs(horn.x+.45)-.022,abs(horn.y)-.145-.039*min(uHat,1.)),sk)
    }
    if(pr==4){
      hd=vec2(-.24,.66+.08*sp);
#if HD>=1
      // At Native resolution the three ellipses have disjoint footprints.
      // Undo their orbit to select the nearest third before painting a pin.
      vec2 orb=rot(-PI*beat)*((v-vec2(0.,1.425))/vec2(.236,.127));
      {
        float i=step(1.732051*orb.x,abs(orb.y))*(1.+step(orb.y,0.));
#else
      for(int i=TY0;i<3;i++){
#endif
        float a=PI*beat+float(i)*TAU/3.;
        vec2 pp=rot(a*2.)*(v-vec2(.236*cos(a),1.425+.127*sin(a)));
        TYWF((length(pp/vec2(.044,.08))-1.)*.044,mix(mix(cA,cB,step(.5,float(i))),sk,step(1.5,float(i))))
      }
    }
    // Mitten, nose and grin.
    TYWF(tySeg(v,vec2(-.08,.56),hd)-.036,cA*.8)
    TYWF(length(v-hd)-.052,sk)
    TYWF(length(v-vec2(-.02,.75))-.16,sk)
    TYWF(length(v-vec2(-.178,.73))-.05,sk)
    col=mix(col,ik,clamp(.5-(max(abs(length(v-vec2(-.06,.78))-.092)-.019,v.y-.745))/pe,0.,1.));
    // Floppy stocking cap, spotted mushroom, tall drum major's shako.
    float shako=step(abs(role-2.),.1),mush=step(abs(role-3.),.1)+rider;
    float u2=clamp((v.y-.84)/.40,0.,1.),bend=(.17+.064*sp)*(1.-shako);
    float width=.19*(1.-u2)+.175*u2*shako;
    float dhh=max(abs(v.x-bend*u2*u2)-width,max(.84-v.y,v.y-1.24));
    float dome=max(length(vec2(v.x,(v.y-.87)*1.38))-.298,.84-v.y);
    float spots=length(vec2(abs(v.x)-.13,v.y-.97));
    vec3 cloth=mix(cB,br,step(.53,fract(u2*3.5)));
    TYWF(mix(dhh,dome,mush),mix(cloth,mix(cB,sk,step(spots,.052)),mush))
    TYWF(max(abs(v.x)-.21-.07*mush,abs(v.y-.86)-.03),br)
#if HD>=1
    if(shako>.5){
      vec2 pin=abs(v-vec2(-.035,1.064));
      float medal=pin.x+pin.y-.09;
      TYWF(medal,mix(sk,br,step(-.039,medal)))
    }
#endif
    TYWF(length(v-vec2(bend*(1.-mush),1.24-.19*mush))-.056*(1.+.45*min(uHat,1.)),sk)
#undef TYWF
  }
  return col;
}
void realm(){
  vec2 p0=scr();
  int pc=int(uP5.x+.5)&255;
  int lcode=int(uM1[2][2]+.5),wty=(lcode>>12)&3;
  float la=float(lcode&63),lb=float((lcode>>6)&63),shB=float((lcode>>14)&3),wp=uP5.w;
  float asp=uRes.x/uRes.y,pxs=1.5/uRes.y;
  // sub-pixel samples of the whole picture at the detail tiers: Native 3, Cinema 4, Insane 6, Extreme 8, Offline 14
#if defined(PHONE) || HD==0
  // Exactly one centred sample at the base tier, including phones.
  vec3 acc=vec3(0.);
  {
    vec2 p=p0;
#else
  int nSS=clamp(int(uDetail*1.5+.2),1,TY_SS);
  vec3 acc=vec3(0.);
  for(int ss=TY0;ss<nSS;ss++){
    float fs=float(ss)+.5,a0=fs*2.399963;
    vec2 p=p0+(nSS>1?vec2(cos(a0),sin(a0))*sqrt(fs/float(nSS))*.62/uRes.y:vec2(0.));
#endif
    // one picture turns into another three ways: a ring opening from the middle; the four corners folding in like a paper
    // fortune-teller, the new picture on their backs; a seam crossing the frame with the figures on both sides of it turned to
    // blocks (one family goes in, another comes out)
    bool inB=false;vec2 ps=p;float af=1.,shade=1.,seam=1e3,crs=1e3,inkA;
    if(wp>0.){
      if(wty==0||wty==3){
        float burst=step(2.5,float(wty));
        float rw=length(p)/mix(1.,length(vec2(.5*asp,.5)),burst);
        float radius=wp+burst*(.55*wp-.32);
        inB=rw<radius;seam=abs(rw-radius);
        af=smoothstep(.02+.085*burst,.26+.055*burst,seam);
      }
      else if(wty==2){vec2 dr=normalize(vec2(1.,(pc&1)==0?.22:-.22))*((pc&2)==0?1.:-1.);float s=dot(p,dr),s0=mix(-1.08,1.08,wp/1.2);
        inB=s<s0;seam=abs(s-s0);af=smoothstep(.02,.34,seam);}
#if HD>=1
      else{
        vec2 hf=vec2(.5*asp,.5),uv=abs(p)/hf,sg=vec2(p.x<0.?-1.:1.,p.y<0.?-1.:1.);
        float c=cos(PI*clamp(wp/1.2,0.,1.)),s=uv.x+uv.y-1.;c=c<0.?min(c,-1e-3):max(c,1e-3);
        float s0=s/c;vec2 u0=uv+.5*(s0-s);bool on=s0>0.&&u0.x<=1.&&u0.y<=1.;
        if(c>0.){
          if(s>0.){if(on){ps=sg*u0*hf;shade=.72+.28*c;crs=min(1.-u0.x,1.-u0.y)*.5*c;}else inB=true;}
        }else{
          if(s<0.){if(on){inB=true;ps=sg*(uv-.5*(s0+s))*hf;shade=.72-.28*c;crs=min(1.-u0.x,1.-u0.y)*.5*(-c);}}
          else inB=true;
        }
        crs=min(crs,abs(s)*.35);
      }
#endif
    }
    int pl=(inB?(pc>>4):(pc&15))%TY_NPAL;
    vec3 inkC=TYQ[pl*8];
    vec3 col=tyScene(ps,inB?lb:la,pl,inB?shB:0.,af,inkA);
    col=mix(col,inkC,inkA)*shade*tyShd;
    if(wp>0.){
      // the seam is a brass rail between two lines of ink; a fold is a crease of ink
      col=mix(col,TYQ[pl*8+6],clamp(.5-(seam-.012)/pxs,0.,1.));col=mix(col,inkC,clamp(.5-(abs(seam-.012)-.004)/pxs,0.,1.));
#if HD>=1
      col=mix(col,inkC,clamp(.5-(crs-.004)/pxs,0.,1.));
#endif
    }
    acc+=col;
  }
#if defined(PHONE) || HD==0
  vec3 col=acc;
#else
  vec3 col=acc/float(nSS);
#endif
#if HD>=1
  // averaging fine line work inside a pixel greys it a little: give the chroma back so the detail tiers stay as saturated as High
  {float lm=dot(col,vec3(.2126,.7152,.0722));col=max(lm+(col-lm)*(HD>=2?1.1:1.06),0.);}
#endif
  // The near plane stays at the foot of the picture. The bunting on
  // the big hats belongs to the pattern itself, even at the top edge.
  float fz=min(sqrt(max(uZoom,.05)/.6),1.);
  vec2 q=p0/fz;float fpx=1./(uRes.y*fz),yb=-.5/fz;
  if(q.y<yb+.23+2.*fpx){
   int fpl=(pc&15)%TY_NPAL;
   vec3 fk=TYQ[fpl*8];
   mat4x3 paints=mat4x3(TYQ[fpl*8+1],TYQ[fpl*8+2],TYQ[fpl*8+3],TYQ[fpl*8+4]);
   mat3 trim=mat3(fk,TYQ[fpl*8+5],TYQ[fpl*8+6]);
#define TYB(d) clamp(.5-(d)/fpx,0.,1.)
   float lo=max(.0021,.85*fpx);
#if HD>=1
   float detail=smoothstep(.45,1.6,uDetail)*(1.-smoothstep(.002,.004,fpx));
   float frontY=yb+.008+.029*detail;
#else
   float frontY=yb+.008;
#endif
   // small toadstool houses along the bottom; caps squash on the kick, the windows light with the mids
   {float tx=q.x+.05*uMT+uSeed.z*40.,Wt=1.9,tn=floor(tx/Wt),th1=h11(tn*5.1+3.);
    float cx=(tn+.5)*Wt+(h11(tn*2.3)-.5)*.7,lx=tx-cx;
    // Skip the unoccupied spans and the empty sky over the cap.
    if(th1<=.5&&abs(lx)<.125+2.*fpx&&q.y<yb+.175+2.*fpx){
    float tR=.075+.035*h11(tn*9.3),stH=.065+.03*h11(tn*4.7),stW=.028+.01*h11(tn*6.1),ky=1.-.1*clamp(uKick,0.,1.);
    float cy=yb+stH*ky;
    float dst=max(abs(lx)-stW*(1.+.25*(cy-q.y)/stH),q.y-cy);
    vec3 cs=trim[1];col=mix(col,cs,TYB(dst));
    float ddr=max(abs(lx)-stW*.42,q.y-yb-stH*.45);ddr=min(ddr,length(vec2(lx,q.y-yb-stH*.45))-stW*.42);
    col=mix(col,TYQ[fpl*8+7],TYB(ddr));
    col=mix(col,mix(trim[2],vec3(1.,.95,.6),.4+.6*clamp(max(uB1.z,uB1.w),0.,1.)),TYB(length(vec2(lx,q.y-yb-stH*.45))-stW*.16));
    col=mix(col,fk,max(TYB(abs(dst)-lo),TYB(abs(ddr)-lo*.8)));
    vec2 cv=vec2(lx/(1.+.06*clamp(uKick,0.,1.)),(q.y-cy)/ky);
    float dc=max((length(cv/vec2(tR,tR*.66))-1.)*tR*.66,-cv.y-.008);
    float dg=max((length(cv/vec2(tR*.9,.02))-1.)*.02,cv.y);
    col=mix(col,cs*.92,TYB(dg));
    vec3 ccl=tyEnamel(paints,mod(tn,4.));float mc=TYB(dc);col=mix(col,ccl,mc);
    vec2 sq=cv*(3.4/tR);float rw=floor(sq.y);vec2 sl=vec2(fract(sq.x+.5*rw),fract(sq.y))-.5;float sh=h21(vec2(floor(sq.x+.5*rw),rw)+tn);
    vec2 so=(vec2(sh,fract(sh*7.3))-.5)*.3;float ds=(length(sl-so)-.15-.15*fract(sh*3.7))*tR/3.4,sp=step(.3,fract(sh*5.9))*mc;
    col=mix(col,vec3(1.,.95,.84),TYB(ds)*sp);col=mix(col,fk,TYB(abs(ds)-lo*.85)*sp);
    col=mix(col,fk,max(TYB(abs(dc)-lo*1.2),TYB(abs(dg)-lo*.8)));
    }}
   int saluteBits=int(uP5.z+.5),hiStep=int(uP5.x+.5)>>21;
   float beat=float((hiStep<<5)|(saluteBits>>18))/64.;
   float cue=float((saluteBits>>6)&63)/63.;
   // A salute ripples from the lead side to the tail, without shaking the board.
   float delay=.4*(.5+p0.x/asp);
   float salute=smoothstep(0.,.22,cue-delay)*(1.-smoothstep(.22,.58,cue-delay))*min(1.,uDose);
   // two processions in front of them: the far one small and slow on a line higher up, the near one along the bottom edge
   for(int j=TY0;j<2;j++){
#if HD>=1
     // Both rows use the same track routine. Composite each rail just
     // before its walkers so the near row can pass in front of the arches.
     float railY=q.y-mix(yb+.128,frontY,float(j));
     if(railY<.109&&detail>0.)col=tyTrack(col,vec2(q.x,railY),fpx,paints,trim,float(j),detail);
#endif
     col=tyWalk(col,q,j==0?.050:.094,j==0?yb+.128:frontY,j==0?.055:.095,float(1-j),paints,trim,fpx,beat,salute,lcode>>16);
   }
#undef TYB
  }
  float hr=.13*sin(uHue*TAU),hc=cos(hr),hsn=sin(hr),h3=(1.-hc)/3.,hq=hsn*.57735;
  fragColor=vec4(max(mat3(hc+h3,h3+hq,h3-hq,h3-hq,hc+h3,h3+hq,h3+hq,h3-hq,hc+h3)*col,0.),0.);
}
`;
