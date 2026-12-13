/* T3RM (key termcity; it was T3RM C1TY). Claude, 24-26 Nov 2026, for Stoned Ape. A glitching city of terminals that
   folds and collapses in on itself with the music. Original work: no frames, footage, logo or text of any film.

   Design
   1. Idea: an endless city whose skyscrapers are built from thousands of tiny characters. Window towers carry a
      grid of panes, each a little block of text in an invented script; code towers scroll walls of code a line per
      beat; rain towers stream runes down; blocks of floors on many facades are terminals (lines of words running
      sideways, each line its own way) or text running up and down; rune spines run giant glyphs up the towers;
      ledges glow every eighth floor. Far below, the streets are rivers of small flowing characters, and tiny stick
      people walk them. A third of the towers now and then come apart floor by floor and drift upward, then build
      back.
   2. Scale: zoom 0.15 lifts the camera hundreds of metres over a city that runs to the horizon and curls up into
      the sky; zoom 2.5 moves it along its line of sight until single letters and the people read.
   3. Colour: letters in the syntax colours of one of five schemes over near-black tower bodies (ink between
      colours); each district leads with one colour; edges glow. No haze: distance darkens.
   4. Music: bass = the towers open outward like a flower and the fold breathes; kick = towers jump, letters punch
      brighter, the people dance, dissolving towers flash; snare = tiers slip sideways and letters scramble into
      runes; hats = tickers run and glyphs flip; mids = the street rivers and the terminals run, light chases up
      the rune spines; tension = the city curls in on itself; impact = COLLAPSE (towers drop and spring back, a new
      formation, new colours).
   5. Transformations: seven formations (canyon, roll, tube, spiral, fold-box, roll-tube, bloom) by curvature only,
      so every change is a smooth bend; the fold-over journey (helpers.js) rolls the street up and over the top.
   What frame() sends (see helpers.js):
     uP1 = (travel z, tube curvature, roll curvature, roll pivot distance)
     uP2 = (twist, flare, dissolve phase, terminal clock)
     uP3 = (kick, scramble, slip, collapse)
     uP4 = (scroll in lines, road flow, impact age, scheme code)
     uP5 = (dissolve seed, hat clock, walk clock, dancers' arms)
     uM1 = slip seed [0][0], lens [0][1], rise [0][2], impact strength [1][0]
     uM2 = the camera in the bent world: forward [0], up [1], position [2] */
const R_TERMCITY = `
const vec4 TCA0=vec4(0.,1033774.,509487.,34350.),TCB0=vec4(0.,17969.,15921.,14881.);
const vec4 TCA1=vec4(575023.,492607.,492607.,951854.),TCB1=vec4(15921.,31777.,1057.,31281.);
const vec4 TCA2=vec4(1033777.,135310.,270620.,103729.),TCB2=vec4(17969.,14468.,6440.,17701.);
const vec4 TCA3=vec4(33825.,710513.,708145.,575022.),TCB3=vec4(31777.,17969.,17977.,14897.);
const vec4 TCA4=vec4(509487.,575022.,509487.,459838.),TCB4=vec4(1057.,22837.,17701.,15888.);
const vec4 TCA5=vec4(135327.,575025.,575025.,706097.),TCB5=vec4(4228.,14897.,4433.,10933.);
const vec4 TCA6=vec4(141873.,141873.,139807.,714286.),TCB6=vec4(17962.,4228.,31778.,14899.);
const vec4 TCA7=vec4(135364.,279086.,475663.,305544.),TCB7=vec4(14468.,31812.,15888.,8479.);
const vec4 TCA8=vec4(539711.,492620.,139807.,476718.),TCB8=vec4(14896.,14897.,2114.,14897.);
const vec4 TCA9=vec4(1001006.,0.,6336.,1015808.),TCB9=vec4(6416.,6336.,198.,0.);
const vec4 TCA10=vec4(31744.,1020032.,1030816.,359754.),TCB10=vec4(31.,132.,686.,10591.);
const vec4 TCA11=vec4(139891.,718382.,532610.,0.),TCB11=vec4(26402.,30781.,2184.,31744.);
const vec4 TCA12=vec4(139792.,67720.,270466.,67662.),TCB12=vec4(1058.,8322.,2184.,14402.);
const vec4 TCA13=vec4(270606.,69784.,266371.,6336.),TCB13=vec4(14600.,24708.,3204.,2182.);
const vec4 TCA14=vec4(135300.,279086.,34952.,135300.),TCB14=vec4(4100.,4100.,8322.,4228.);
const vec4 TCA15=vec4(0.,70950.,17732.,690176.),TCB15=vec4(2182.,22837.,0.,8.);
const vec4 TWL0=vec4(5841882.,267019.,140817.,3445910.),TWH0=vec4(0.,20.,0.,0.);
const vec4 TWL1=vec4(1599003.,3196238.,385378.,344783.),TWH1=vec4(0.,0.,0.,0.);
const vec4 TWL2=vec4(5817939.,6313092.,4727637.,4793933.),TWH2=vec4(0.,1.,1.,0.);
const vec4 TWL3=vec4(3166283.,99286.,83610.,7152798.),TWH3=vec4(0.,0.,0.,0.);
const vec4 TWL4=vec4(2367832.,2417487.,3233105.,2928724.),TWH4=vec4(11.,0.,0.,0.);
const vec4 TWL5=vec4(1086422.,902683.,337545.,3462094.),TWH5=vec4(0.,0.,0.,0.);
const vec4 TWL6=vec4(1360665.,6296711.,3965125.,3757382.),TWH6=vec4(0.,0.,0.,0.);
const vec4 TWL7=vec4(71819.,1315984.,5301850.,61711.),TWH7=vec4(0.,12.,8.,0.);
const vec4 TWL8=vec4(4256716.,9537032.,3195222.,70989.),TWH8=vec4(0.,0.,15.,0.);
const vec4 TWL9=vec4(2433747.,372801.,1098694.,4800852.),TWH9=vec4(0.,0.,0.,1.);
const vec4 TWL10=vec4(149156.,3167697.,5317762.,4031054.),TWH10=vec4(0.,0.,0.,0.);
const vec4 TWL11=vec4(54037.,845395.,53775.,5058891.),TWH11=vec4(0.,0.,0.,5.);
const vec4 TWL12=vec4(191406.,3509.,228529.,3120.),TWH12=vec4(0.,0.,0.,0.);
const vec4 TWL13=vec4(2600.,2616.,2470.,3965.),TWH13=vec4(0.,0.,0.,0.);
const vec4 TWL14=vec4(3835.,4095.,3627.,3002.),TWH14=vec4(0.,0.,0.,0.);
const vec4 TWL15=vec4(216051.,2925.,2860.,4030.),TWH15=vec4(0.,0.,0.,0.);
const vec4 TWL16=vec4(4030806.,336465.,1107290.,2163471.),TWH16=vec4(18.,0.,1.,5.);
const vec4 TWL17=vec4(6395019.,4022356.,4792909.,4506579.),TWH17=vec4(0.,0.,705.,0.);
const vec4 TWL18=vec4(4735765.,3675673.,5574978.,3470468.),TWH18=vec4(1.,0.,1.,13.);
const vec4 TWL19=vec4(5300550.,6353671.,4810056.,3977929.),TWH19=vec4(9.,0.,1.,0.);
const vec4 TWL20=vec4(5841866.,3445515.,369996.,4530509.),TWH20=vec4(5.,17.,978.,0.);
const vec4 TWL21=vec4(2449486.,1384591.,3196496.,2180049.),TWH21=vec4(24.,14.,0.,0.);
const vec4 TWL22=vec4(361042.,2163027.,5592212.,3167765.),TWH22=vec4(0.,15.,14.,0.);
const vec4 TWL23=vec4(3743830.,2429271.,5293016.,337049.),TWH23=vec4(0.,0.,0.,0.);
const vec4 TWL24=vec4(2179418.,8918555.,1683868.,647326.),TWH24=vec4(0.,0.,0.,0.);
const vec4 TWL25=vec4(2930850.,9549457.,7136974.,7440086.),TWH25=vec4(0.,0.,0.,0.);
const vec4 TWL26=vec4(337818.,4794059.,9486692.,158118.),TWH26=vec4(0.,0.,0.,0.);
const vec4 TWL27=vec4(191400.,240186.,170537.,195307.),TWH27=vec4(0.,0.,0.,0.);
const vec4 TWL28=vec4(183084.,14380405.,228855.,262143.),TWH28=vec4(0.,0.,0.,0.);
const vec4 TWL29=vec4(191399.,162298.,3641.,159027.),TWH29=vec4(0.,0.,0.,0.);
const vec4 TWL30=vec4(3970561.,4793946.,5559119.,2465867.),TWH30=vec4(17.,15.,0.,17.);
const vec4 TWL31=vec4(3167382.,3495236.,6395345.,2962629.),TWH31=vec4(0.,0.,0.,0.);
vec3 gQ;          // flat-city coordinates of the last point the distance function saw
vec2 gLc,gId;     // its position inside its cell (slip removed) and the cell
vec3 gB;          // half size x, top, half size z of the tier it was nearest to
float gSurface;   // Distance to geometry, excluding the empty boundary of a lot
float gCell;      // 1 when that point was in a building cell, 0 street
float gPer;       // 1 when it was nearest to a person
float gDs;        // how far its tower has dissolved (0 whole)
float gTr;vec3 gTrL;float gTrK;   // pass 1 Dec: 1 when the point was nearest the sky train or its rail; its car frame; which car
float gTk;vec3 gTkL;   // (4 Dec) 1 when the point was nearest a rooftop water tank; its frame (x, height over the roof, z)
float gSg;        // (4 Dec) 1 when it was nearest a rooftop sign
float gTkR;       // (5 Dec) that tank's radius
float gPa;        // pass 28 Nov: how present the person last seen is (0 gone .. 1), for its fade and translucency

// ---- font: 64 glyphs, 5x7 dots. Selection by masks (no indexed arrays: fast on Direct3D)
vec2 tcFont(float c){
  float k=floor(c*.25),j=c-4.*k;
  vec4 m=step(abs(vec4(0.,1.,2.,3.)-j),vec4(.5));
  vec2 r=vec2(dot(TCA0,m),dot(TCB0,m))*step(abs(k-0.),.5);
  r+=vec2(dot(TCA1,m),dot(TCB1,m))*step(abs(k-1.),.5);
  r+=vec2(dot(TCA2,m),dot(TCB2,m))*step(abs(k-2.),.5);
  r+=vec2(dot(TCA3,m),dot(TCB3,m))*step(abs(k-3.),.5);
  r+=vec2(dot(TCA4,m),dot(TCB4,m))*step(abs(k-4.),.5);
  r+=vec2(dot(TCA5,m),dot(TCB5,m))*step(abs(k-5.),.5);
  r+=vec2(dot(TCA6,m),dot(TCB6,m))*step(abs(k-6.),.5);
  r+=vec2(dot(TCA7,m),dot(TCB7,m))*step(abs(k-7.),.5);
  r+=vec2(dot(TCA8,m),dot(TCB8,m))*step(abs(k-8.),.5);
  r+=vec2(dot(TCA9,m),dot(TCB9,m))*step(abs(k-9.),.5);
  r+=vec2(dot(TCA10,m),dot(TCB10,m))*step(abs(k-10.),.5);
  r+=vec2(dot(TCA11,m),dot(TCB11,m))*step(abs(k-11.),.5);
  r+=vec2(dot(TCA12,m),dot(TCB12,m))*step(abs(k-12.),.5);
  r+=vec2(dot(TCA13,m),dot(TCB13,m))*step(abs(k-13.),.5);
  r+=vec2(dot(TCA14,m),dot(TCB14,m))*step(abs(k-14.),.5);
  r+=vec2(dot(TCA15,m),dot(TCB15,m))*step(abs(k-15.),.5);
  return r;
}
// rune s (>= 64): an invented glyph built from strokes; about three strokes each, always one stem
vec2 tcRune(float s){
  int n=int(h11(s*1.173+.31)*4095.)&int(h11(s*2.719+1.7)*4095.);
  n|=(1-min(n&7,1))*(1<<int(h11(s*.37+.9)*2.99));
  int a=0,b=0;
  a|=33825*((n>>0)&1);b|=1057*((n>>0)&1);
  a|=541200*((n>>1)&1);b|=16912*((n>>1)&1);
  a|=135300*((n>>2)&1);b|=4228*((n>>2)&1);
  a|=31*((n>>3)&1);
  a|=1015808*((n>>4)&1);
  b|=31744*((n>>5)&1);
  a|=133185*((n>>6)&1);b|=16648*((n>>6)&1);
  a|=139536*((n>>7)&1);b|=1090*((n>>7)&1);
  a|=14670*((n>>8)&1);
  b|=3105*((n>>9)&1);
  a|=768*((n>>10)&1);
  b|=320*((n>>11)&1);
  return vec2(float(a),float(b));
}
// (pass 1 Dec, owner: "random characters, numbers, and Japanese and Chinese symbols") 48 glyphs drawn for this pass on
// the same 5x7 grid: 29 katakana and 19 kanji / hanzi. Code 1000000 + i
// アイウエカキクコサシスセソタチツトナノハホミムヨラリロワン日月木山田中口十上下王土大人水火目雨電
const vec4 TKA0=vec4(414239.,340240.,542692.,136160.),TKB0=vec4(1092.,8457.,2184.,31876.);
const vec4 TKA1=vec4(676836.,1020900.,542534.,541664.),TKB1=vec4(26194.,4228.,3208.,32272.);
const vec4 TKA2=vec4(338922.,544259.,139807.,621634.),TKB2=vec4(2184.,3208.,554.,28746.);
const vec4 TKA3=vec4(543281.,284238.,1020152.,541365.),TKB3=vec4(3208.,1092.,2180.,3208.);
const vec4 TKA4=vec4(333890.,136164.,270864.,567616.),TKB4=vec4(2114.,1092.,1092.,561.);
const vec4 TKA5=vec4(693220.,540175.,67716.,1032735.),TKB5=vec4(4245.,16864.,32297.,32272.);
const vec4 TKA6=vec4(556063.,575025.,575456.,541247.),TKB6=vec4(2184.,4368.,1009.,2184.);
const vec4 TKA7=vec4(541249.,1033791.,621150.,463844.),TKB7=vec4(3208.,32305.,26206.,4245.);
const vec4 TKA8=vec4(709764.,1038015.,710628.,575456.),TKB8=vec4(32437.,32437.,4255.,1009.);
const vec4 TKA9=vec4(1020036.,159876.,667807.,1020063.),TKB9=vec4(4228.,31876.,4228.,31876.);
const vec4 TKA10=vec4(162948.,162948.,331908.,401028.),TKB10=vec4(31876.,17962.,17962.,6326.);
const vec4 TKA11=vec4(135844.,589375.,720031.,491199.),TKB11=vec4(17738.,32319.,22203.,20938.);
vec2 tcKana(float c){
  float k=floor(c*.25),j=c-4.*k;
  vec4 m=step(abs(vec4(0.,1.,2.,3.)-j),vec4(.5));
  vec2 r=vec2(dot(TKA0,m),dot(TKB0,m))*step(abs(k-0.),.5);
  r+=vec2(dot(TKA1,m),dot(TKB1,m))*step(abs(k-1.),.5);
  r+=vec2(dot(TKA2,m),dot(TKB2,m))*step(abs(k-2.),.5);
  r+=vec2(dot(TKA3,m),dot(TKB3,m))*step(abs(k-3.),.5);
  r+=vec2(dot(TKA4,m),dot(TKB4,m))*step(abs(k-4.),.5);
  r+=vec2(dot(TKA5,m),dot(TKB5,m))*step(abs(k-5.),.5);
  r+=vec2(dot(TKA6,m),dot(TKB6,m))*step(abs(k-6.),.5);
  r+=vec2(dot(TKA7,m),dot(TKB7,m))*step(abs(k-7.),.5);
  r+=vec2(dot(TKA8,m),dot(TKB8,m))*step(abs(k-8.),.5);
  r+=vec2(dot(TKA9,m),dot(TKB9,m))*step(abs(k-9.),.5);
  r+=vec2(dot(TKA10,m),dot(TKB10,m))*step(abs(k-10.),.5);
  r+=vec2(dot(TKA11,m),dot(TKB11,m))*step(abs(k-11.),.5);
  return r;
}
// (5 Dec, owner: "letters in all sorts of languages") 64 more glyphs on the same grid, eight scripts of eight each:
// Greek (two rows), Cyrillic (two rows), Hebrew, Arabic (coarse isolated forms), Devanagari (hung from the head bar),
// Hangul syllable blocks. Code 2000000 + i. (Source: work/pass-2026-12-05/termcity/intl.py)
const vec4 TIA0=vec4(33855.,338052.,1033774.,338052.),TIB0=vec4(1057.,32305.,14897.,17969.);
const vec4 TIA1=vec4(458783.,575039.,266335.,480949.),TIB1=vec4(31744.,17969.,31812.,4228.);
const vec4 TIA2=vec4(710084.,575022.,317440.,302374.),TIB2=vec4(4565.,27978.,22825.,1521.);
const vec4 TIA3=vec4(301102.,200835.,359424.,567296.),TIB3=vec4(14897.,17706.,18762.,10933.);
const vec4 TIA4=vec4(492607.,338254.,146101.,410158.),TIB4=vec4(15921.,18410.,22190.,14896.);
const vec4 TIA5=vec4(714289.,608860.,710084.,304425.),TIB5=vec4(17971.,18002.,4238.,17385.);
const vec4 TIA6=vec4(1001009.,710325.,710325.,640561.),TIB6=vec4(16912.,32437.,17397.,20149.);
const vec4 TIA7=vec4(999982.,775849.,1001022.,714282.),TIB7=vec4(14896.,9909.,18004.,17971.);
const vec4 TIA8=vec4(348753.,541199.,270604.,270623.),TIB8=vec4(17961.,32272.,9548.,8456.);
const vec4 TIA9=vec4(573983.,135302.,710325.,608847.),TIB9=vec4(17969.,4228.,14381.,20050.);
const vec4 TIA10=vec4(574464.,557376.,139822.,532608.),TIB10=vec4(4110.,465.,14626.,14896.);
const vec4 TIA11=vec4(541184.,709632.,395340.,266512.),TIB11=vec4(3208.,6415.,14370.,14897.);
const vec4 TIA12=vec4(702623.,608863.,276767.,468287.),TIB12=vec4(4238.,16914.,8456.,8456.);
const vec4 TIA13=vec4(139407.,743103.,277791.,1001023.),TIB13=vec4(8322.,16916.,8456.,16912.);
const vec4 TIA14=vec4(551650.,32015.,795407.,583217.),TIB14=vec4(30786.,15599.,1092.,497.);
const vec4 TIA15=vec4(583223.,972471.,974517.,871060.),TIB15=vec4(23.,535.,535.,16949.);
vec2 tcIntl(float c){
  float k=floor(c*.25),j=c-4.*k;
  vec4 m=step(abs(vec4(0.,1.,2.,3.)-j),vec4(.5));
  vec2 r=vec2(dot(TIA0,m),dot(TIB0,m))*step(abs(k-0.),.5);
  r+=vec2(dot(TIA1,m),dot(TIB1,m))*step(abs(k-1.),.5);
  r+=vec2(dot(TIA2,m),dot(TIB2,m))*step(abs(k-2.),.5);
  r+=vec2(dot(TIA3,m),dot(TIB3,m))*step(abs(k-3.),.5);
  r+=vec2(dot(TIA4,m),dot(TIB4,m))*step(abs(k-4.),.5);
  r+=vec2(dot(TIA5,m),dot(TIB5,m))*step(abs(k-5.),.5);
  r+=vec2(dot(TIA6,m),dot(TIB6,m))*step(abs(k-6.),.5);
  r+=vec2(dot(TIA7,m),dot(TIB7,m))*step(abs(k-7.),.5);
  r+=vec2(dot(TIA8,m),dot(TIB8,m))*step(abs(k-8.),.5);
  r+=vec2(dot(TIA9,m),dot(TIB9,m))*step(abs(k-9.),.5);
  r+=vec2(dot(TIA10,m),dot(TIB10,m))*step(abs(k-10.),.5);
  r+=vec2(dot(TIA11,m),dot(TIB11,m))*step(abs(k-11.),.5);
  r+=vec2(dot(TIA12,m),dot(TIB12,m))*step(abs(k-12.),.5);
  r+=vec2(dot(TIA13,m),dot(TIB13,m))*step(abs(k-13.),.5);
  r+=vec2(dot(TIA14,m),dot(TIB14,m))*step(abs(k-14.),.5);
  r+=vec2(dot(TIA15,m),dot(TIB15,m))*step(abs(k-15.),.5);
  return r;
}
// one dot of a glyph: col 0..4, row 0..6 from the top
float tcBit(vec2 ab,float col,float row){
  float inb=step(0.,col)*step(col,4.)*step(0.,row)*step(row,6.);
  float a=mix(ab.x,ab.y,step(4.,row)),k=mod(row,4.)*5.+col;
  // integer bit test: exact on every GPU (float division by powers of two is not, on some)
  return float((int(a)>>int(clamp(k,0.,19.)))&1)*inb;
}
// word w (0..127) of the lexicon: its 8 character codes as two packed floats
vec2 tcWord(float w){
  float k=floor(w*.25),j=w-4.*k;
  vec4 m=step(abs(vec4(0.,1.,2.,3.)-j),vec4(.5));
  // Only one bank of 32 words can contribute to either packed half.
  vec2 r=vec2(0.);
  if(k<8.){
    r+=vec2(dot(TWL0,m),dot(TWH0,m))*step(abs(k-0.),.5);
    r+=vec2(dot(TWL1,m),dot(TWH1,m))*step(abs(k-1.),.5);
    r+=vec2(dot(TWL2,m),dot(TWH2,m))*step(abs(k-2.),.5);
    r+=vec2(dot(TWL3,m),dot(TWH3,m))*step(abs(k-3.),.5);
    r+=vec2(dot(TWL4,m),dot(TWH4,m))*step(abs(k-4.),.5);
    r+=vec2(dot(TWL5,m),dot(TWH5,m))*step(abs(k-5.),.5);
    r+=vec2(dot(TWL6,m),dot(TWH6,m))*step(abs(k-6.),.5);
    r+=vec2(dot(TWL7,m),dot(TWH7,m))*step(abs(k-7.),.5);
  }
  else if(k<16.){
    r+=vec2(dot(TWL8,m),dot(TWH8,m))*step(abs(k-8.),.5);
    r+=vec2(dot(TWL9,m),dot(TWH9,m))*step(abs(k-9.),.5);
    r+=vec2(dot(TWL10,m),dot(TWH10,m))*step(abs(k-10.),.5);
    r+=vec2(dot(TWL11,m),dot(TWH11,m))*step(abs(k-11.),.5);
    r+=vec2(dot(TWL12,m),dot(TWH12,m))*step(abs(k-12.),.5);
    r+=vec2(dot(TWL13,m),dot(TWH13,m))*step(abs(k-13.),.5);
    r+=vec2(dot(TWL14,m),dot(TWH14,m))*step(abs(k-14.),.5);
    r+=vec2(dot(TWL15,m),dot(TWH15,m))*step(abs(k-15.),.5);
  }
  else if(k<24.){
    r+=vec2(dot(TWL16,m),dot(TWH16,m))*step(abs(k-16.),.5);
    r+=vec2(dot(TWL17,m),dot(TWH17,m))*step(abs(k-17.),.5);
    r+=vec2(dot(TWL18,m),dot(TWH18,m))*step(abs(k-18.),.5);
    r+=vec2(dot(TWL19,m),dot(TWH19,m))*step(abs(k-19.),.5);
    r+=vec2(dot(TWL20,m),dot(TWH20,m))*step(abs(k-20.),.5);
    r+=vec2(dot(TWL21,m),dot(TWH21,m))*step(abs(k-21.),.5);
    r+=vec2(dot(TWL22,m),dot(TWH22,m))*step(abs(k-22.),.5);
    r+=vec2(dot(TWL23,m),dot(TWH23,m))*step(abs(k-23.),.5);
  }
  else {
    r+=vec2(dot(TWL24,m),dot(TWH24,m))*step(abs(k-24.),.5);
    r+=vec2(dot(TWL25,m),dot(TWH25,m))*step(abs(k-25.),.5);
    r+=vec2(dot(TWL26,m),dot(TWH26,m))*step(abs(k-26.),.5);
    r+=vec2(dot(TWL27,m),dot(TWH27,m))*step(abs(k-27.),.5);
    r+=vec2(dot(TWL28,m),dot(TWH28,m))*step(abs(k-28.),.5);
    r+=vec2(dot(TWL29,m),dot(TWH29,m))*step(abs(k-29.),.5);
    r+=vec2(dot(TWL30,m),dot(TWH30,m))*step(abs(k-30.),.5);
    r+=vec2(dot(TWL31,m),dot(TWH31,m))*step(abs(k-31.),.5);
  }
  return r;
}
// character i (0..) of four packed in one float
float tcUnpack(float f,float i){return float((int(f)>>(6*int(i)))&63);}
float tcBand(float i){
  vec4 band=mix(uB1,uB2,step(4.,i));
  return dot(band,step(abs(vec4(0.,1.,2.,3.)-mod(i,4.)),vec4(.5)));
}
// colour schemes: three roles each. Five schemes; 3 = a hot triad that drifts, 4 = the engine's live palette.
vec3 tcScheme(float s,float role,float h){
  vec3 c;
  if(s<.5)c=role<.5?vec3(.1,.32,1.):role<1.5?vec3(.1,.72,1.):vec3(1.,.18,.72);        // PHOSPHOR (pass 1 Dec, no green): deep blue, cyan, magenta
  else if(s<1.5)c=role<.5?vec3(1.,.5,.05):role<1.5?vec3(.1,.78,1.):vec3(1.,.12,.3);    // AMBER: amber, cyan, red
  else if(s<2.5)c=role<.5?vec3(.08,.75,1.):role<1.5?vec3(1.,.1,.6):vec3(1.,.85,.08);   // CYBER: cyan, magenta, yellow
  else if(s<3.5){c=.5+.5*cos(TAU*(uTime*.03+floor(fract(h*7.)*3.)*.3+role*.33+vec3(0.,.33,.67)));c*=c;c/=max(max(c.r,c.g),max(c.b,.05));}
  else c=pal(h*.6+role*.23);
  // (pass 1 Dec, owner: "no Matrix green") the drifting and live schemes never land on green: a green-led colour turns azure
  c=mix(c,vec3(c.r,c.g*.6,max(c.b,c.g)),smoothstep(0.,.25,c.g-max(c.r,c.b)));
  return c;
}
// ---- the folded city
// bend: physical point (camera at the origin, looking +z) -> flat city coordinates; returns the Lipschitz scale
float tcBend(vec3 P,out vec3 q){
  float sc=1.;
  // tube: the city wraps round the avenue (axis along z at height 1/kT), with a twist along the way
  float kT=max(uP1.y,1e-4),rT=1./kT;
  vec2 d=vec2(P.x,P.y-rT);
  float r=max(length(d),1e-3);
  float ph=atan(d.x,-d.y)+uP2.x*(P.z-uM2[2][2]);   // the twist is counted from the camera
  q.x=ph*rT;q.y=rT-r;q.z=P.z;
  sc=min(sc,max(r*kT,.12));
  // roll: ahead of the pivot the ground rises round a cylinder (axis along x at height 1/kR) and runs back overhead
  float kR=max(uP1.z,1e-4),rR=1./kR,zR=uP1.w;
  float dz=q.z-zR,dy=q.y-rR;
  if(dz>0.){
    float rr=max(length(vec2(dz,dy)),1e-3),a=atan(dz,-dy);
    q.z=zR+a*rR;q.y=rR-rr;sc=min(sc,max(rr*kR,.12));
  }else if(dy>0.){
    q.z=zR+PI*rR-dz;q.y=rR-dy;
  }
  return sc;
}
const vec2 TCPER=vec2(24.,16.);
#ifndef TC_EDGES
#define TC_EDGES 0
#endif
#ifdef PHONE
#define TC_PN 60
#define TC_PI 60.
#define TC_PE .0017
#endif
// (6 Dec, owner: "make it feel massive, enormous") the colossi: on the camera's avenue one every 23 blocks (368 m), on
// one side or the other by turns, so one is in view down the street most of the time; off the avenue one block in thirty
float tcColo(vec2 id){
  float near=step(abs(id.x+.5),2.),k=floor(id.y/23.);
  float av=step(abs(id.y-k*23.-12.),.5)*step(abs(id.x-mix(-2.,1.,step(.5,h11(k*1.7+.3)))),.5);
  return max(av,step(.967,h21(id*.53+1.9))*(1.-near));
}
float tcHeight(vec2 id){
  float h=h21(id*.731+3.7),h2=h21(id+9.1);
  float near=step(abs(id.x+.5),2.);                   // the camera's own avenue is lined with the giants
  // (pass 1 Dec, owner: "feel more massive"): a fifth taller, and the avenue's giants taller still
  float hgt=(16.+150.*h*h*h+30.*h2+130.*near*h2*h2+200.*step(.93,h)*h2)*1.2;
  float co=tcColo(id);
  hgt=mix(hgt,560.+120.*h2,co);                       // (the colossi: 560 to 680 m, as far as the fold allows)
  hgt*=1.+.31*tcBand(mod(id.y,8.))*near;              // avenue towers breathe with their own frequency band
  hgt*=1.+.18*uP3.x*fract(h*13.);                     // kick: the towers jump
  hgt*=1.-.5*uP3.w*step(.5,fract(h*7.3));             // collapse: half of them drop and spring back
  return min(min(hgt,mix(.78,.85,co)*min(1./max(uP1.z,1e-4),1./max(uP1.y,1e-4))),698.);
}
float tcStreet(vec2 id){return max(max(step(mod(id.x,4.),.5),step(abs(id.x+1.),.5)),step(mod(id.y,5.),.5));}   // the camera's avenue is two cells wide
float tcBox(vec3 p,vec3 b){vec3 w=abs(p)-b;return length(max(w,0.))+min(max(w.x,max(w.y,w.z)),0.);}
float tcCap(vec3 p,vec3 a,vec3 b,float r){vec3 pa=p-a,ba=b-a;float k=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length(pa-ba*k)-r;}
float tcDE(vec3 P,vec3 rd,vec2 inv){
  vec3 q;
  float sc=tcBend(P,q);
  // flare: the towers open outward with height (the bass breathes it)
  // (it saturates at 2.5x, so far towers are never stretched into slivers)
  float yy=max(q.y,0.),fl=uP2.y,f=fl*yy*yy,g=1.+f/(1.+f/1.5);
  float dg=2.*fl*yy/((1.+f/1.5)*(1.+f/1.5));
  sc/=1.+abs(q.x)*dg/(g*g);
  q.x/=g;
  q.z+=uP1.x;                          // physical x = 0 is the middle of the two-cell avenue
  gQ=q;
  vec2 id=floor(q.xz/TCPER),lc=q.xz-(id+.5)*TCPER;
  id.y=mod(id.y,400.);
  gId=id;
  float st=tcStreet(id),sl=uP3.z*2.8;
  // An avenue still needs the bounds, railway and walkers, but has no tower or roof.
  float bx=1e3,h=0.,du=0.;
  vec2 hb3=vec2(0.),o3=vec2(0.);
  gCell=1.-st;
  // A lot seen entirely above its crown (including antenna and
  // dissolving floors) needs just its boundary.
  if(st<.5){
    h=tcHeight(id);
    float dsel=step(h21(id*3.71+uP5.x),.36);
    du=clamp(uP2.z*1.6-.6*h21(id*5.3+uP5.x),0.,1.)*dsel;
  }
  float yF=h*(1.-du);
  float clearance=q.y-mix(1.16*h+12.,yF+26.+64.*du,sign(du));
  if(st>.5 || clearance>14.){
    gB=vec3(12.,h+1.,8.);gLc=lc;gTkL=vec3(1.,0.,0.);gTkR=0.;gDs=0.;gTk=0.;gSg=0.;
  }else{
  float th=h21(id+1.3),ins=1.4+2.*th*th;
  vec2 hb=TCPER*.5-ins;
  // three tiers (base, setback, crown); on a snare each slips sideways on its own
  float tall=smoothstep(40.,80.,h);
  float y1=mix(h,h*mix(.35,.6,h21(id+5.)),tall),y2=mix(h,h*mix(.62,.85,h21(id+6.)),tall);
  vec2 hb2=hb*mix(1.,.8,tall);hb3=hb*mix(1.,.6,tall);
  float ss=uM1[0][0];
  vec2 o1=(vec2(h21(id+ss),h21(id*1.3+ss))-.5)*sl,o2=(vec2(h21(id+ss+3.),h21(id*1.7+ss))-.5)*sl;o3=(vec2(h21(id+ss+5.),h21(id*2.1+ss))-.5)*sl;
  // Three grounded boxes. Inside any tier is already a hit. Compare
  // squared exterior distances, sharing one square root across all three.
  vec2 a1=max(abs(lc-o1)-hb,0.),a2=max(abs(lc-o2)-hb2,0.),a3=max(abs(lc-o3)-hb3,0.);
  vec3 dy=max(q.y-min(vec3(y1,y2,h),vec3(yF)),0.);
  vec3 ds=vec3(dot(a1,a1),dot(a2,a2),dot(a3,a3))+dy*dy;
  bool m=ds.y<=ds.x;
  vec3 bb=mix(vec3(hb.x,y1,hb.y),vec3(hb2.x,y2,hb2.y),bvec3(m));
  vec2 oo=mix(o1,o2,bvec2(m));float dm=min(ds.x,ds.y);
  m=ds.z<=dm;bb=mix(bb,vec3(hb3.x,h,hb3.y),bvec3(m));oo=mix(oo,o3,bvec2(m));dm=sqrt(min(dm,ds.z));
  // an antenna on the tallest
  float hs=step(85.,h)*h*.16;   // (4 Dec: antennas on more of the tall towers, 85 m and up; was 110)
  float d4=1e3;
  if(hs>.5 && q.y>h-14.)d4=tcBox(vec3(lc.x-o3.x,q.y-h-hs*.5,lc.y-o3.y),vec3(.45,hs*.5+.01,.45));
  // (4 Dec, owner: "details on the building tops (antennas, water tanks, signs)"): a water tank on a stub of legs on a
  // quarter of the roofs, a sign standing on the roof's edge on a fifth
  float d6=1e3,d7=1e3,sgH=0.;vec2 sgO=vec2(0.),tkC=vec2(0.);
  gTkR=0.;
  if(hs<.5 && abs(q.y-h)<24.){
  float rTk=h21(id*2.71+.9),tsg=2.*step(.5,h21(id*1.13+4.4))-1.;
  tkC=lc-o3-vec2(hb3.x*.45*tsg,-hb3.y*.4*tsg);
  float tkR=min(2.6,min(hb3.x,hb3.y)*.32);
  // (5 Dec: on two roofs in five, and a third of them tall round stacks)
  float tkHh=mix(2.1,5.2,step(.62,h21(id*4.1+.2)));gTkR=tkR;
  d6=max(length(tkC)-tkR,abs(q.y-h-.8-tkHh)-tkHh)+1e3*step(.42,rTk)+1e3*step(.5,hs);
  d6=min(d6,max(length(tkC)-tkR*.7,abs(q.y-h-.4)-.4)+1e3*step(.42,rTk)+1e3*step(.5,hs));   // its plinth
  sgO=o3+vec2(0.,hb3.y*.62*tsg);
  sgH=mix(4.,7.,h21(id+2.2));
  d7=tcBox(vec3(lc.x-sgO.x,q.y-h-1.-sgH*.5,lc.y-sgO.y),vec3(hb3.x*.62,sgH*.5,.22))+1e3*step(.2,h21(id*1.77+.3))+1e3*step(.5,hs);
  }
  // towers that show and dissolve upward: from the top down they come apart floor by floor, each floor drifting up,
  // shrinking and scattering (inside its own lot), then they build back. A third of the towers, each on its own delay.
  float d5=1e3;vec3 b5=vec3(0.);vec2 o5=vec2(0.);
  gDs=du;
  if(du>0.){
    d4=1e3;d6=1e3;d7=1e3;
    float mxH=min(700.,.92*min(1./max(uP1.z,1e-4),1./max(uP1.y,1e-4)));
    float P=min(3.6+9.*du,max((mxH-yF)/7.,3.));
    float ys=q.y-yF,k=clamp(floor(ys/P),0.,6.),ly=ys-(k+.5)*P;
    float sk=(1.-(k+1.)/8.)*(1.-.35*du);
    o5=(vec2(h21(id+k*7.1),h21(id*1.7+k*3.3))-.5)*2.*hb*(1.-sk)*.9;
    float own=tcBox(vec3(lc.x-o5.x,ly,lc.y-o5.y),vec3(hb*sk,1.3).xzy)+1e3*step(h*du/3.6+.5,k);
    float inR=step(0.,ys)*step(ys,7.*P);
    d5=mix(max(-ys,ys-7.*P),min(own,P-1.3-abs(ly)),inR);
    b5=vec3(hb.x*sk,yF+(k+.5)*P+1.3,hb.y*sk);
  }
  // Select the tier that carries the lit cells. These are discrete UV
  // frames, so select instead of interpolating them at each step.
  m=d4<=dm;bb=mix(bb,vec3(.45,h+hs,.45),bvec3(m));dm=min(dm,d4);
  m=d5<=dm;bb=mix(bb,b5,bvec3(m));oo=mix(oo,o5,bvec2(m));dm=min(dm,d5);
  m=d7<=dm;bb=mix(bb,vec3(hb3.x*.62,h+1.+sgH,.22),bvec3(m));oo=mix(oo,sgO,bvec2(m));dm=min(dm,d7);gSg=float(m);
  gTk=step(d6,dm);gSg*=1.-gTk;gTkL=vec3(tkC.x,q.y-h,tkC.y);dm=min(dm,d6);
  gB=bb;gLc=lc-oo;
  bx=dm;
  }
  // lower bounds of the distance to any building: this cell's walls (neighbours stand at least 1.4 m inside
  // theirs, less a slip), the open length of an avenue or cross street, the height above the tallest tower
  // Before the roll, z travels straight. Only the boundary ahead
  // can hide a new building. A step short of the pivot stays on this side.
  vec2 wall=TCPER*.5-abs(lc);
  if(P.z<uP1.w && P.y<1./max(uP1.z,1e-4)){
    wall.y=max(wall.y,min(uP1.w-P.z,8.-sign(rd.z)*lc.y));
    // On the open skyline run the ray moves out from the avenue.
    // Traverse the empty roof lots up to the next grid crossing.
    if(inv.x>0.)wall=max(wall,min((TCPER*.5-sign(rd.xz)*lc)*inv,vec2(uP1.w-P.z)));
  }
  float bound=min(wall.x,wall.y)+1.4-.5*sl;
  float av=max(step(mod(id.x,4.),.5),step(abs(id.x+1.),.5))*(TCPER.x*.5+1.4-abs(lc.x)),cs=step(mod(id.y,5.),.5)*(TCPER.y*.5+1.4-abs(lc.y));
  // The two halves of the main avenue share a single clear width.
  // Keep the existing rail bounds through the median.
  av=max(av,TCPER.x+1.4-.6*sl-abs(q.x));
  float maxH=min(700.,.92*min(1./max(uP1.z,1e-4),1./max(uP1.y,1e-4)))+6.;
  float dd=max(max(min(bx,bound),max(av,cs)),q.y-maxH);
  dd=min(dd,q.y);
  // (pass 1 Dec, owner: "an elevated sci-fi train... high up, but well below the skyscraper tops, crossing over the
  // highway and through the city, with numbers along its sides"): over every tenth cross street a slender rail 46 to
  // 62 m up runs through the city and over the avenue, and a six-car train glides along it. Near the camera the rail
  // and the train open out (a gap 25 m round the lens), so the camera can never be inside them.
  gTr=0.;
  {float zc=q.z-8.,kk=floor(zc/160.+.5),tz=zc-160.*kk,trk=mod(kk,40.);
   float yT=46.+16.*h11(trk*1.37+.5),dir=h11(trk*2.1)<.5?-1.:1.;
   // The broad phase covers the train, platforms and even the pixel-wide wires.
   // Beyond 450 m the wires are culled. Keep the phone's existing envelope.
#ifdef PHONE
   vec2 railBox=vec2(4.1,5.1);
#else
   vec2 railBox=max(vec2(4.1,5.1),vec2(2.6,.62)+720./uRes.y);
#endif
   if(length(max(abs(vec2(q.y-yT-1.,tz))-railBox,0.))<dd){
   vec2 bq=abs(vec2(q.y-yT+2.55,tz))-vec2(.42,1.25);
   float dB=length(max(bq,0.))+min(max(bq.x,bq.y),0.);
   float xT=mod(uP5.z*26.*dir+trk*317.,560.)-280.;   // (pass 2 Dec) three trains on each line, was one: one is over the street more often than not
   float xr=mod(q.x-xT+40.,186.67)-40.,kc=clamp(floor(xr/17.2),0.,5.),lx=xr-(kc+.5)*17.2;
   float dC=tcBox(vec3(lx,q.y-yT,tz),vec3(7.6,1.55,1.35))-.28;
   // (4 Dec, owner: "train tracks with sleepers, rails and lit signals... overhead wires... station platforms now and
   // then"): a signal mast every 120 m on alternate sides, a gantry every 60 m carrying two contact wires 3.6 m over
   // the rail (drawn at least a pixel and a half wide wherever they are), and on one line in three a station: a
   // platform each side of the rail for 70 m with a canopy over it
   float dcam=length(P-vec3(uM2[2][0],uM2[2][1],uM2[2][2]));
   float wr=max(.035,dcam*1.6/uRes.y);
   float yR=yT-2.13;                                   // the rail's top
   float gx=mod(q.x+30.,60.)-30.;
   float dW=min(length(vec2(q.y-yT-3.6,tz-.62)),length(vec2(q.y-yT-3.6,tz+.62)))-wr;
   dW=min(dW,tcBox(vec3(gx,q.y-yT-3.85,tz),vec3(.12,.12,2.2)));                         // the gantry's beam
   dW=min(dW,tcBox(vec3(gx,q.y-(yR+yT+3.85)*.5,abs(tz)-2.2),vec3(.12,(yT+3.85-yR)*.5,.12)));   // its two posts
   float sx=mod(q.x+60.,120.)-60.,sgs=mod(floor((q.x+60.)/120.),2.)<.5?1.:-1.;
   float dS=min(tcBox(vec3(sx,q.y-yR-1.6,tz-2.05*sgs),vec3(.1,1.6,.1)),tcBox(vec3(sx,q.y-yR-3.5,tz-2.05*sgs),vec3(.28,.62,.24)));
   float stn=step(mod(trk,3.),.5),stx=mod(q.x+190.,380.)-190.;
   float dP=tcBox(vec3(stx,q.y-yR+.25,abs(tz)-3.25),vec3(35.,.25,1.6))+1e3*(1.-stn);
   dP=min(dP,tcBox(vec3(stx,q.y-yT-2.9,abs(tz)-3.25),vec3(35.,.08,1.7))+1e3*(1.-stn));     // the canopy
   dP=min(dP,tcBox(vec3(mod(stx+5.,10.)-5.,q.y-yT-1.2,abs(tz)-4.6),vec3(.1,1.7,.1))+1e3*(1.-stn)+1e3*step(35.,abs(stx)));
   // (8 Dec, owner: "the trains are kind of getting cut off in parts": the camera kept 10 m from the rail and the rail and
   // its trains were cut away 25 m round the lens. helpers.js now keeps the camera 18 m under or 20 m over the rail, so
   // the cut is only a 7 m safety that never shows)
   float gap=mix(7.,4.5,uM1[2][0]);
   dW+=1e3*step(450.,dcam);dS+=1e3*step(700.,dcam);   // (far off the wires and signals are left out: a line a pixel wide every 160 m merged into sheets)
   float dX=min(min(dW,dS),dP);
   float dT=max(min(min(dB,dC),dX),gap-dcam);
   if(dT<dd){gTr=1.;bool rl=dB<dC;gTrL=rl?vec3(q.x,q.y-yT,tz):vec3(lx,q.y-yT,tz);gTrK=rl?-1.-trk:kc+trk*7.;
     if(dX<min(dB,dC)){gTrK=dW<min(dS,dP)?-1000.:dS<dP?-2000.-sgs:-3000.;gTrL=vec3(dS<dP?sx:q.x,q.y-yT,tz);}}   // (the rail: its x along the city, a negative tag; the wires, the signals and the platforms their own tags)
   dd=min(dd,dT);}}
  // Keep the rooftop walkers in 3D so they can break the skyline.
  // Street walkers are resolved once, against the light on the road.
  gPer=0.;
  float pd=1e3,pOn=0.,pw=0.,pph=0.,pA=1.;vec3 pp=vec3(0.);
  float roofP=(1.-st)*step(h21(id*1.91+.7),.1)*step(du,0.);
  if(roofP>.5&&q.y>h-1.&&q.y<h+15.){
    pd=q.y-h-3.9;
    if(q.y<h+4.3){
      // pass 28 Nov: the rooftop figure paces back and forth along the roof edge, turning at the ends
      float pz0=uP5.z*.32+h21(id*1.3)*6.28,pzs=sin(pz0);
      vec2 rp=lc-o3-hb3*vec2(.45,-.35)*sign(h21(id+8.)-.5)-vec2(0.,pzs*min(hb3.y*.55,5.));
      pd=1e3;                                         // one figure per roof: the cell's own bound covers the rest
      pOn=1.;pp=vec3(rp.x,q.y-h,rp.y);pw=2.*sign(cos(pz0))*step(.25,abs(cos(pz0)));pph=pzs*min(hb3.y*.55,5.)*1.6+h21(id)*6.28;
      // (pass 1 Dec) far off and fainter, gone a little before the camera reaches them
      pA=.6*smoothstep(90.,170.,length(P));
    }
  }
  if(pOn>.5){
    float walk=step(.5,abs(pw)),sn=sin(pph),dn=uP5.w*(1.-walk);
    float th=mix(.45,1.,pA);   // strokes thin out as the figure fades
    // head: a ring facing the street (an "o"), spine, two legs with a readable gait, two arms (up on the kick)
    float pe=length(vec2(length(pp.xy-vec2(0.,3.3))-.28,pp.z))-.075*th;
    pe=min(pe,tcCap(pp,vec3(0.,1.85,0.),vec3(0.,2.95,0.),.085*th));
    pe=min(pe,tcCap(pp,vec3(0.,1.85,0.),vec3(-.32-.22*sn*walk,.45*max(sn,0.)*walk,.35*sn*walk),.08*th));
    pe=min(pe,tcCap(pp,vec3(0.,1.85,0.),vec3(.32-.22*sn*walk,.45*max(-sn,0.)*walk,-.35*sn*walk),.08*th));
    vec3 hl=mix(vec3(-.6,1.75+.35*sn*walk,0.),vec3(-.85,3.75,0.),dn),hr=mix(vec3(.6,1.75-.35*sn*walk,0.),vec3(.85,3.75,0.),dn);
    pe=min(pe,tcCap(pp,vec3(0.,2.75,0.),hl,.075*th));
    pe=min(pe,tcCap(pp,vec3(0.,2.75,0.),hr,.075*th));
    gPer=step(pe,dd);gPa=pA;
    pd=min(pd,pe);
  }
  dd=min(dd,pd);
  // the seam of the roll (mid-air plane behind the pivot) is crossed in modest steps
  float rR=1./max(uP1.z,1e-4);
  dd=min(dd,abs(P.y-rR)+.15*rR);
  // A cell boundary is a limit on a step, never a roof. At long
  // range the pixel tolerance can exceed the gap between buildings.
  gSurface=min(bx,q.y);
  if(gTr+gPer>.5)gSurface=dd;
  return dd*sc*.96;
}
// box-filtered coverage of the bands [0,w) repeating every P under a filter of width a: exact at any distance
float tcStripeI(float x,float P,float w){float k=floor(x/P);return k*w+clamp(x-k*P,0.,w);}
float tcStripe(float x,float P,float w,float a){a=max(a,1e-4);return (tcStripeI(x+.5*a,P,w)-tcStripeI(x-.5*a,P,w))/a;}
#if HD>=1 && !defined(PHONE)
// Relief on the existing LED cells. Drop the rim before a dot gets down
// to four pixels. Use one brightness for all channels to preserve the ink.
float tcDetail(){return smoothstep(.5,2.5,uDetail);}
float tcLens(vec2 f,vec2 a){
  float amount=tcDetail()*(1.-smoothstep(.09,.26,max(a.x,a.y)));
  float rim=smoothstep(.23,.44,max(abs(f.x),abs(f.y)));
  return 1.+amount*(.06-.48*rim+.16*f.y);
}
#endif
// ---- the glyph renderer. ONE call site: (lp: position in the character cell in dots, x 0..6, y 0..9 up;
// code: 0 blank, 1..63 font, 64+ rune; aw: anti-alias width in dots; split: red/blue offset in dots)
vec3 tcGlyph(vec2 lp,float code,vec2 aw,float split){
#ifdef PHONE
  // (11 Dec, phone) a letter under about two pixels a dot needs no font: the same rows / average ink as below, unread
  {vec2 a3=max(aw,vec2(.03));
   if(max(a3.x,a3.y)>=2.2){float ra3=.42*step(.5,code)*step(1.,lp.y)*step(lp.y,8.);
     float dy3=clamp((mix(.42,.5,smoothstep(.3,.8,max(a3.x,a3.y)))-abs(fract(lp.y)-.5))/a3.y+.5,0.,1.);
     return mix(vec3(ra3*dy3),vec3(step(.5,code)*.24),smoothstep(1.5,2.2,a3.y));}}
#endif
  vec2 ab;
  if(code>1999999.)ab=tcIntl(code-2e6);
  else if(code>999999.)ab=tcKana(code-1e6);
  else if(code>63.5)ab=tcRune(code);
  else ab=tcFont(min(code,63.));
  float row=6.-floor(lp.y-1.);
  vec2 f=fract(lp)-.5;
  vec2 a2=max(aw,vec2(.03));
  // big letters are LED dots; as a dot nears a pixel the dots join into solid strokes (a pixel font), so a letter
  // stays a readable shape down to about 6 pixels tall (one and a half dots per pixel)
  float hs=mix(.42,.5,smoothstep(.3,.8,max(a2.x,a2.y)));
  float dx=clamp((hs-abs(f.x))/a2.x+.5,0.,1.),dy=clamp((hs-abs(f.y))/a2.y+.5,0.,1.);
  float cg=floor(lp.x),cr=floor(lp.x-split),cb=floor(lp.x+split);
  vec3 cov=vec3(tcBit(ab,cr,row),tcBit(ab,cg,row),tcBit(ab,cb,row))*dx*dy;
#if HD>=1 && !defined(PHONE)
  // Include the adjoining LED when the pixel straddles two dots. At a
  // diagonal both weights contribute, even on thin slanted strokes.
  vec2 a=min(a2,vec2(1.)),cur=clamp((hs-abs(f))/a+.5,0.,1.);
  vec2 adj=clamp((hs+abs(f)-1.)/a+.5,0.,1.);
  float x1=cg+sign(f.x),y1=row-sign(f.y);
  float ink=cur.y*(cur.x*tcBit(ab,cg,row)+adj.x*tcBit(ab,x1,row))
           +adj.y*(cur.x*tcBit(ab,cg,y1)+adj.x*tcBit(ab,x1,y1));
  // At a distance blend into the same filtered rows as the base tier.
  float aa=tcDetail()*(1.-smoothstep(1.,1.75,max(a2.x,a2.y)));
  cov=mix(cov,vec3(ink),aa)*tcLens(f,a2);
#endif
  // letters thinner than a pixel across: each row of dots becomes a streak with the font's average ink for a row
  // (never that one letter's own bits: across a pixel that is several letters, so it would alias into speckle)
  float ra=.42*step(.5,code)*step(1.,lp.y)*step(lp.y,8.);
  cov=mix(cov,vec3(ra*dy),smoothstep(1.5,2.2,a2.x));
  // and lines thinner than a pixel: the average ink of the letter
  float avg=step(.5,code)*.24;
  return mix(cov,vec3(avg),smoothstep(1.5,2.2,a2.y));
}
// (10 Dec) a bold letter of the font for the street's writing, box filtered over the pixel (each pixel weighs the up
// to four dots it covers, exactly), so its edges stay clean down to about a pixel per dot. Every stroke is a dot wider
// (bold), so the strokes still read when the picture's red / blue fringe doubles thin lines; seen large, the dots part
// by a fine seam like the LED letters on the walls. lp: dots (x 0..6, y 1..8 up), a: the pixel's size in dots
// Read both horizontal samples from one five-bit row. The shifted copy
// is the same one-dot bold stroke. A zero on the left covers column -1.
vec2 tcBoldPair(vec2 ab,float c,float r){
  int row=(int(mix(ab.x,ab.y,step(4.,r))) >> int(mod(r,4.)*5.)) & 31;
  int pair=((row<<1)|(row<<2)) >> int(c+1.);
  return vec2(float(pair&1),float((pair>>1)&1))*step(0.,r)*step(r,6.);
}
float tcGlyphR(vec2 lp,float code,vec2 a){
  vec2 ab=tcFont(clamp(code,0.,63.));
  vec2 a2=clamp(a,vec2(.05),vec2(1.)),lo=lp-.5*a2,c0=floor(lo);
  float g=.09*(1.-smoothstep(.12,.3,max(a.x,a.y)));
#if HD>=1 && !defined(PHONE)
  g+=.028*tcDetail()*(1.-smoothstep(.1,.32,max(a.x,a.y)));
#endif
  vec2 w0=clamp(min(lo+a2,c0+1.-g)-max(lo,c0+g),0.,1.)/a2,w1=clamp(min(lo+a2,c0+2.-g)-max(lo,c0+1.+g),0.,1.)/a2;
  float r0=7.-c0.y,r1=6.-c0.y;
  vec2 rowInk=w0.y*tcBoldPair(ab,c0.x,r0)+w1.y*tcBoldPair(ab,c0.x,r1);
  float ink=w0.x*rowInk.x+w1.x*rowInk.y;
#if HD>=1 && !defined(PHONE)
  ink*=tcLens(fract(lp)-.5,a);
#endif
  return ink;
}
// (10 Dec) one size of the street's writing: lines of words and figures across the half road, read left to right,
// every letter upright up the street. xq: metres from the half road's left edge as the camera sees it, raM: the half
// road's width, W: a letter's width (m), ry: along the street in dots (9 to a line), bD: a dot's length along the street
// (m), fp: the pixel's size on the road (across, along; m), sd: a seed per half street. Returns the letters' coverage,
// then a hash per character and per word.
vec3 tcRoadW(float xq,float raM,float W,float ry,float bD,vec2 fp,float sd){
  float nC=floor((raM-.4)/W),cx=(xq-.5*(raM-nC*W))/W,col=floor(cx),li=floor(ry/9.);
  vec2 lp=vec2((cx-col)*7.,ry-9.*li);
  float lh=h21(vec2(li,sd*91.));
  // (each line starts at the edge or one letter in, words in slots of seven letters, or of the whole width where the
  // road is narrower than that)
  float sw=min(7.,nC+1.),ind=floor(fract(lh*7.7)*2.),cc=col-ind,slot=floor(cc/sw),pos=cc-sw*slot,s0=ind+sw*slot;
  float ws=h21(vec2(slot*1.37+li*.71,sd*53.+3.));
  vec2 wf=tcWord(floor(ws*128.));
  float wL=step(.5,tcUnpack(wf.x,0.))+step(.5,tcUnpack(wf.x,1.))+step(.5,tcUnpack(wf.x,2.))+step(.5,tcUnpack(wf.x,3.))+step(.5,tcUnpack(wf.y,0.))+step(.5,tcUnpack(wf.y,1.));
  // a word from the lexicon, or a figure (the lexicon's punctuation groups become figures on the road)
  float isFig=max(step(.74,fract(ws*5.3)),step(36.5,tcUnpack(wf.x,0.)));
  wL=mix(wL,2.+floor(fract(ws*11.7)*3.99),isFig);
  wL=min(wL,min(nC-s0,sw-1.));   // (10 Dec, lead: the road full on every width: a word too long for the room left is cut short)
  float hc=h21(vec2(col*1.7,li)+sd*5.);
  float code=mix(tcUnpack(pos<3.5?wf.x:wf.y,mod(pos,4.)),27.+floor(hc*9.99),isFig);
  // (every line has its first word; a later slot is left empty one time in seven)
  float wOk=step(0.,cc)*max(step(slot,.5),step(.15,fract(lh*3.1+slot*.37)));
  code*=wOk*step(pos,wL-.5);
  // snare: letters scramble for a moment, as on the walls; the Easter egg: some lines read STONED APE
  float sh=h21(vec2(col,li)+floor(uTime*24.)*.37+sd);
  code=mix(code,1.+floor(fract(sh*7.1)*35.99),step(sh,uP3.y*.7)*step(.5,code));
  {float mf=col<3.5?3732755.:col<7.5?262405.:336.;code=mix(code,tcUnpack(mf,mod(col,4.)),step(.5,fract(uM1[2][2]))*step(lh,.3)*step(0.,col)*step(col,11.5));}
  vec2 aP=vec2(fp.x*7./W,fp.y/bD);   // the pixel's size in dots (across, along)
  float inR=step(0.,cx)*step(cx,nC);
  return vec3(tcGlyphR(lp,code,aP)*inR,hc,ws);
}

// Read two adjacent dots with a single row lookup. Each row has an
// implicit blank column on both sides for the box filter.
vec2 tcSignPair(vec2 ab,float x,float r){
  int row=(int(mix(ab.x,ab.y,step(4.,r))) >> int(mod(r,4.)*5.)) & 31;
  int pair=(row<<1)>>int(x+1.);
  return vec2(pair&1,(pair>>1)&1)*step(0.,r)*step(r,6.);
}
float tcSmall(float id,vec2 p,vec2 a){
  vec2 ab=tcFont(id);
  a=clamp(a,vec2(.03),vec2(1.));
  vec2 lo=p-.5*a,c=floor(lo),w=min((c+1.-lo)/a,1.);
  vec2 rows=mix(tcSignPair(ab,c.x,5.-c.y),tcSignPair(ab,c.x,6.-c.y),w.y);
  return mix(rows.y,rows.x,w.x);
}

// Fit whole columns across the surface. Each axis doubles independently:
// a receding road needs longer letters, a receding wall needs wider ones.
// Interpolate within a triangle of the two log scales. Away from a change
// of size there's just one sample, in a transition two (at a corner three).
vec3 tcSigns(vec2 uv,vec2 fp,vec2 span,float seed){
  vec2 level=min(log2(max(fp*vec2(9.8,12.6)/span,vec2(.00390625))),vec2(0.));
  vec2 rate=exp2(-floor(level))/span;
  vec2 blend=smoothstep(vec2(.0),vec2(.26),fract(level));
  float hi=max(blend.x,blend.y),lo=min(blend.x,blend.y);
  vec2 mid=mix(vec2(1.,.5),vec2(.5,1.),step(blend.y,blend.x));
  vec3 ink=vec3(0.);
  for(int i=0;i<3;i++){
    float w=1.-hi;
    vec2 grid=rate;
    if(i==1){w=hi-lo;grid*=mid;}
    if(i==2){w=lo;grid*=.5;}
    if(w>.001){
      vec2 coord=uv*grid,cell=floor(coord);
      float h=h21(cell+vec2(seed*97.,seed*39.));
      float row=h21(vec2(cell.y,seed*71.));
      // A few digits in each line tick over on the same hat clock as the tickers.
      float tick=step(.58,h)*floor(uP5.y*1.5+row)*.31;
      float flip=step(h,uP3.y*.68);
      float glyph=1.+floor(fract(h*7.3+tick+flip*floor(uTime*14.)*.37)*35.99);
      float bit=tcSmall(glyph,fract(coord)*vec2(6.,9.)-vec2(.5,1.),fp*grid*vec2(6.,9.));
      float gap=step(4.5,mod(cell.x+floor(row*4.),6.))*step(5.,grid.x*span.x);
      ink+=w*vec3(bit*(1.-gap),h,row);
    }
    if(hi<.001)break;
  }
  float fade=smoothstep(.12,.23,max(fp.x/span.x,fp.y/span.y));
  ink.x=mix(ink.x,.024+.018*fract(uv.y/span.y+seed),fade);
  ink.yz=mix(ink.yz,vec2(seed),fade);
  return ink;
}
// (4 Dec) the ground's own frame at a physical point, from the bend alone (no marching): its up, the direction across
// the city's avenues (flat x) and along them (flat z). The road's pixel footprint is worked out from these and the
// ray, not from screen derivatives of the hit point, which the march leaves noisy where the road is seen at a low angle.
vec2 tcGroundFrame(vec3 P,out vec3 nU,out vec3 eX,out vec3 eZ){
  float kT=max(uP1.y,1e-4),rT=1./kT;
  vec2 d=vec2(P.x,P.y-rT);float r=max(length(d),1e-3);
  vec3 rad=vec3(-d/r,0.);                 // toward the tube's axis: up, in the tube
  eX=vec3(-d.y/r,d.x/r,0.);
  float kR=max(uP1.z,1e-4),rR=1./kR,zR=uP1.w;
  float qy=rT-r,dz=P.z-zR,dy=qy-rR;
  vec2 uyz=vec2(1.,0.);float rz=rR;
  if(dz>0.){rz=max(length(vec2(dz,dy)),1e-3);uyz=vec2(-dy,-dz)/rz;}
  else if(dy>0.)uyz=vec2(-1.,0.);
  nU=uyz.x*rad+uyz.y*vec3(0.,0.,1.);
  eZ=-uyz.y*rad+uyz.x*vec3(0.,0.,1.);
  return vec2(rT/r,rR/rz);
}
#if HD>=1 && !defined(PHONE)
// Express lift on the broad lower facade. The car, guides and landing
// lamps use the same local metres as the windows. No extra march steps.
vec3 tcLift(vec3 wall,vec2 p,vec2 fp,float top,float seed,vec3 tint,vec3 acc){
  float amt=smoothstep(.5,1.5,uDetail)*(1.-smoothstep(.11,.245,max(fp.x,fp.y)));
  float x=abs(p.x);
  float phase=fract(uP5.z*.06+seed);
  float trip=cos(phase*TAU);
  float f=smoothstep(-.98,.98,-trip);
  float deck=mix(4.,min(top-4.,84.),f),y=p.y-deck;
  float door=smoothstep(.94,.997,abs(trip));
  float dir=1.-2.*step(.5,phase);
  vec3 rail=mix(tint,acc,.35),lamp=mix(acc,vec3(.12,.78,1.),.25);
  float guide=1.-smoothstep(.045,.045+fp.x,abs(x-1.81));
  float landing=tcStripe(p.y+.11,4.,.22,fp.y);
  float pulse=1.-smoothstep(.04,.22,abs(fract(uP5.y*.21+seed-p.y/32.)-.5));
  vec3 shaft=.15*wall+rail*(.07+.84*guide);
  shaft+=lamp*landing*step(1.28,x)*(.57+pulse*(1.7+uHat));
  // Clipped corners, a bright leading edge, sliding twin doors and a
  // two-digit floor readout. Lamp pairs answer the approaching car.
  float e=max(max(x-1.64,abs(y)-3.1),x+abs(y)-4.32);
  float aa=max(fp.x,fp.y);
  float rim=1.-smoothstep(.07,.07+aa,abs(e+.16));
  vec3 car=tint*.035+mix(tint,acc,smoothstep(-2.,2.,y*dir))*rim*(1.25+.83*uKick);
  vec2 doorBox=abs(vec2(x-.57-.53*door,y+1.21))-vec2(.49,1.04);
  float doors=1.-smoothstep(-aa,aa,max(doorBox.x,doorBox.y));
  car+=rail*doors*step(x,1.11)*(.39+.34*step(-1.2,y));
  float floorNo=floor(deck*.25+.5);
  float digit=mix(floor(floorNo*.1),mod(floorNo,10.),step(0.,p.x));
  vec2 dotPos=vec2((p.x+.62-sign(p.x)*.62)*4.84-.5,(y-.35)*4.4);
  float lit=tcSmall(27.+digit,clamp(dotPos,vec2(-.5),vec2(5.5,7.5)),fp*vec2(4.84,4.4));
  lit*=step(x,1.24)*step(.35,y)*step(y,1.94);
  float arrow=step(x,.59)*(1.-smoothstep(.08,.08+aa,abs(y-2.28+dir*(x-.28)*.66)));
  car+=lamp*(lit*(1.7+.62*uHigh)+arrow*(1.3+.67*uHat));
  shaft=mix(shaft,car,1.-smoothstep(-aa,aa,e));
  return mix(wall,shaft,amt*(1.-smoothstep(1.93,1.93+fp.x,x)));
}
#endif

// Intersect the last few metres of a street ray with a walker in
// its own block. This keeps the gait in world space without testing
// every joint on every step through the city. One crossing per 64 m.
vec3 tcWalkers(vec3 col,vec3 q,vec3 v,float t,float px,vec3 light){
  float slot=floor((q.z+6.)/64.);
  float seed=h11(mod(slot,100.)+uSeed.w*13.);
  float along=(q.z-slot*64.-6.)/max(v.z,.25);
  float d=t-along;
  float fade=smoothstep(38.,65.,d)*(1.-smoothstep(114.,157.,d));
  float phase=seed*TAU+uP5.z*(TAU*.1);
  float centre=(4.+11.*fract(seed*9.7))*(2.*step(.5,seed)-1.)+1.8*sin(phase);
  vec2 p=q.xy-v.xy*along-vec2(centre,0.);
  if(fade>0. && abs(p.x)<1.55 && abs(p.y-1.7)<2.1){
    // A small pool of reflected terminal light behind the silhouette.
    float stepT=sin(phase*6.),stride=.24+.21*abs(stepT);
    float lean=p.x-.038*(p.y-1.7)*cos(phase);
    float x=abs(lean),y=p.y;
    float head=length(vec2(lean,y-3.15))-.28;
    float body=max(x-.118,abs(y-2.23)-.72);
    float leg=max(abs(x-(1.6-y)*stride)-.108,abs(y-.86)-.8);
    float arm=max(abs(x-.13-(2.56-y)*(.51-.14*stepT))-.11,abs(y-2.13)-.47);
    float edge=min(min(head,body),min(leg,arm));
    float aa=max(.04,px*.69);
    float ink=1.-smoothstep(-aa,aa,edge);
    vec2 halo=p*vec2(.64,.47)-vec2(0.,.8);
    float spill=max(0.,1.-dot(halo,halo));
    col+=light*spill*fade*.48;
    col*=1.-ink*fade;
  }
  return col;
}

void realm(){
  vec2 sp=scr();
  float z=uZoom,px=1./uRes.y;
  float scc=uP4.w,sm2=floor(scc),schT=fract(scc)/.999,schA=floor(sm2*.125),schB=sm2-8.*schA;
  // ---- camera. helpers.js builds it (termcityCamera): in the flat city it stays inside the avenue corridor, then it
  // is carried through the bend. Here: forward, up, position, lens.
  vec3 fw=vec3(uM2[0][0],uM2[0][1],uM2[0][2]),up=vec3(uM2[1][0],uM2[1][1],uM2[1][2]),ro=vec3(uM2[2][0],uM2[2][1],uM2[2][2]);
  vec3 rt=normalize(cross(up,fw));
  float focal=max(uM1[0][1],.1),fr=clamp((1.-z)/.85,0.,1.);
  vec3 rd=normalize(sp.x*rt+sp.y*up+focal*fw);
  // ---- march
#ifdef PHONE
  // (11 Dec, phone) a lighter march: fewer steps, and a hit threshold of about a pixel at phone size (the phone's pixels are
  // two to four times the desktop's). A ray that runs out still shows its tower's banded colour, as on the desktop.
  float t=max(.05,min(ro.y-4.,9.)),tmax=3200.,dl=1.,eh=.003;
  float maxI=mix(TC_PI-22.*smoothstep(85.,235.,ro.y),32.,fr*fr);
#else
  float t=max(.05,min(ro.y-4.,9.)),tmax=3200.,dl=1.,eh=.002;
  float extra=20.*log2(max(uDetail,1.));
  // In flight, more rays see open air. Spend fewer samples following
  // subpixel details into the distance. Keep the long reach at street level.
  float sky=smoothstep(85.,235.,ro.y);
#if HD>=1
  float maxI=mix(mix(106.,65.,sky)+extra,28.+.14*extra,fr*fr);
#else
  // At base resolution the far floors blend into a single pixel
  // sooner. Finish those rays with the filtered floor bands.
  float maxI=mix(mix(60.,32.,sky)+extra,24.+.25*extra,fr*fr);
#endif
#endif
  // On the straight approach the bend and flare correction in tcDE
  // already bounds the step. Ease back before the roll or a twist.
  float openStreet=.035*(1.-smoothstep(.0,.06,abs(uP2.x)/max(uP1.y,.0001)+uP1.y*60.));
  vec2 inv=vec2(0.);
  if(uP1.y<.0001 && uP2.y<.000001 && abs(ro.x)<3.)
    inv=1./(abs(rd.xz)+vec2(.07,.001));
#ifdef PHONE
  for(int i=0;i<=TC_PN;i++){
    float d=tcDE(ro+rd*t,rd,inv);
    eh=(TC_PE*t+.003)*(1.+3.*float(i)/maxI);
#else
  for(int i=0;i<=220;i++){
    float d=tcDE(ro+rd*t,rd,inv);
    eh=(.0011*t+.002)*(1.+3.*float(i)/maxI);
#endif
    dl=max(d,.49*gSurface*smoothstep(85.,165.,ro.y))/eh;
    if(dl<1. || float(i)>=maxI)break;
    t+=max(.6*eh,d*(1.+openStreet*clamp((uP1.w-ro.z-rd.z*t)/60.,0.,1.)));
    if(t>tmax)break;
  }
  float hit=step(t,tmax);      // a ray that ran out of steps shows what it reached (far city), never a hole
  float conv=1.-smoothstep(1.,2.9,dl);   // ... but only as that tower's average colour: its surface data is not a surface
  vec3 q=gQ;vec2 lc=gLc,id=gId;vec3 bb=gB;
  // ---- what surface
  float isTr=hit*gTr*(1.-gPer);
  float isTk=hit*gTk*gCell*(1.-gPer)*(1.-isTr);   // (4 Dec) a rooftop water tank
  float onB=gCell*hit*(1.-gPer)*(1.-isTr)*(1.-isTk)*step(.05,q.y);
  float fx=bb.x-abs(lc.x),fz=bb.z-abs(lc.y),fy=bb.y-q.y;
  float isRoof=onB*step(fy,min(fx,fz)),isX=onB*(1.-isRoof)*step(fx,fz),isZ=onB*(1.-isRoof)*(1.-step(fx,fz));
  float isP=hit*gPer,isG=hit*(1.-onB)*(1.-isP)*(1.-isTr)*(1.-isTk),isF=isX+isZ;
  vec3 nF=vec3(sign(lc.x)*isX,isRoof+isG,sign(lc.y)*isZ);
  float cosI=max(abs(dot(rd,nF)),.1);
  vec3 nU,eX,eZ;
  vec2 curve=tcGroundFrame(ro+rd*t,nU,eX,eZ);
  // Gradients of the three unbent city coordinates. Subtracting the
  // ray-normal component below differentiates the plane intersection,
  // even on grazing faces where adjacent rays hit other buildings.
  float y=max(q.y,0.),k=uP2.y,f=k*y*y,w=1.+f/1.5,g=1.+f/w;
  vec3 gx=(eX*curve.x+vec3(0.,0.,uP2.x/max(uP1.y,1e-4))-q.x*2.*k*y*nU/(w*w))/g;
  vec3 gz=eZ*curve.y;
  vec3 v=vec3(dot(rd,gx),dot(rd,nU),dot(rd,gz));
#if HD>=1 && !defined(PHONE)
  {
  float into=-dot(nF,v);
  float gap=-(fx*isX+fz*isZ+fy*isRoof)+q.y*isG;
  float weight=tcDetail()*conv*smoothstep(.05,.18,into)*(1.-smoothstep(1.5,3.,abs(gap)/eh));
  vec3 shift=v*min(max(gap,0.)/max(into,.05),1.5)*weight;
  lc+=shift.xz;q+=shift;
  fx=bb.x-abs(lc.x);fz=bb.z-abs(lc.y);fy=bb.y-q.y;}
#endif
  // face coordinates (metres), a seed per face and per tower
  vec2 uv=isX>.5?vec2(lc.x>0.?lc.y+bb.z:bb.z-lc.y,q.y):vec2(lc.y<0.?lc.x+bb.x:bb.x-lc.x,q.y);
  float faceW=2.*(isX>.5?bb.z:bb.x);
  float fseed=h21(id+vec2(nF.x*3.1,nF.z*5.7)+11.),tsd=h21(id*1.37+2.);
  // colour districts: each block of the city (between avenues, ten towers long) leads with one colour of the scheme
  float rot=floor(h21(floor(id/vec2(4.,10.))+3.3)*2.99);
  // (8 Dec, owner: the buildings "kind of blend into each other"): about two towers in five lead with the district's next
  // colour, so neighbours of one district are not all one hue
  rot=mod(rot+step(.6,h11(h21(id*1.37+2.)*2.21+.4))*(1.-step(.5,tcStreet(id))),3.);
  // each tower its own type. 0 code tower (mid-size code scrolling up a line per beat), 1 panes of tiny text with
  // ticker bands, 2 panes and a rune spine of giant glyphs, 3 rain tower (columns of runes streaming down)
  // (code 30%, panes 25%, spine 20%, rain 25%: most towers carry text big enough to read)
  float sh9=h11(tsd*9.1),sty=step(.3,sh9)+step(.55,sh9)+step(.75,sh9);   // (pass 1 Dec: rain back to a quarter; it was a third on 28 Nov)
  float FH=mix(3.3,4.6,h11(tsd*3.3)),BW=mix(1.9,3.8,h11(tsd*5.7));
  float tA=mix(.2,.32,h11(tsd*7.1)),tM=mix(.6,1.05,h11(tsd*4.3));
  if(isRoof>.5){uv=vec2(lc.x+bb.x,lc.y+bb.z);sty=1.;FH=3.;BW=3.;tA=.5;}
  float fl=floor(uv.y/FH);
  // each facade is stacked from blocks of floors, and the code, pane and rain towers give some blocks over to
  // terminals (lines of words running sideways, each line its own way and pace) and to text running up and down
  float zi=floor(uv.y/(FH*floor(mix(5.,12.,h11(tsd*2.9))))),zh=h21(vec2(zi,fseed*41.+3.));
  float zo=isF*(1.-step(1.5,sty)*step(sty,2.5));
  sty=mix(sty,5.,zo*step(zh,.3));
  sty=mix(sty,6.,zo*step(.3,zh)*step(zh,.46));
  float isT=step(4.5,sty)*step(sty,5.5)*isF,isV=step(5.5,sty)*isF,isTV=isT+isV;
  // a ticker band one floor tall every sixth floor of the pane towers (signage you can read from far off)
  float band=step(.5,sty)*step(sty,2.5)*isF*step(abs(mod(fl+floor(tsd*7.),6.)-3.),.5);
  float isW=step(.5,sty)*step(sty,2.5)*onB*(1.-band);
  float isC=step(sty,.5)*isF,isR=step(2.5,sty)*step(sty,3.5)*isF;
  // (4 Dec) a rooftop sign: one line of big running text, read from the top of the board
  float isSg=gSg*isF;
  band=max(band*(1.-gSg),isSg);isW*=1.-gSg;isC*=1.-gSg;isR*=1.-gSg;isT*=1.-gSg;isV*=1.-gSg;isTV*=1.-gSg;
  if(isSg>.5){uv.y=q.y-bb.y+.3;FH=2.6;}
  float tx=mix(tA,tM,isC+isR);
  tx=mix(tx,FH,band);
  tx=mix(tx,mix(.42,.8,h11(tsd*6.1+zi*.37)),isTV);
  float laneBand=0.,side2=isG*gCell,laneGap=0.,ra=0.,lane=0.,g2d=0.;
  vec2 fq=fwidth(q.xz);
  float avn=max(step(mod(id.x,4.),.5),step(abs(id.x+1.),.5));
  float pf=t*dot(rd,fw)*px/focal;
  vec3 normal=mix(mix(gz,gx,isX),nU,isG);
  float incidence=dot(rd,normal);
  vec3 dn=normal*((2.*step(0.,incidence)-1.)/max(.012,abs(incidence)));
  vec3 across=mix(gx,gz,isX),along=mix(nU,gz,isG);
  vec2 foot=max(vec2(.0001),pf*vec2(length(across-dn*dot(rd,across)),length(along-dn*dot(rd,along))));
  vec2 fg=mix(foot.yx,foot,avn);
  // (pass 1 Dec, owner: black sidewalks either side of the street and a black line down the middle; on the right half
  // about two thirds of the writing runs away ahead, on the left half about two thirds comes back toward the camera)
  float mainAv=step(abs(id.x+.5),1.);
  float wl=avn>.5?mix((fract(q.x/TCPER.x)-.5)*TCPER.x,q.x,mainAv):(fract(q.z/TCPER.y)-.5)*TCPER.y;
  float hwS=avn>.5?mix(TCPER.x*.5,TCPER.x,mainAv):TCPER.y*.5,swS=avn>.5?mix(2.6,3.8,mainAv):2.1;
  float swE=hwS-swS-abs(wl);   // > 0 on the road, < 0 on the sidewalk
  float mOff=avn>.5?mix(.3,1.3,mainAv):.3;   // half the median (the main avenue's is 2.6 m wide)
  float rSty=0.,rScr=0.;   // (4 Dec) each group of lanes its own kind of writing: words, figures or a script
  if(isG>.5){
    // Four strips per 3.2 m lane. Lane markings and spectrum bands
    // stay fixed while the lettering changes scale independently.
    vec2 g2=avn>.5?q.xz:q.zx;g2d=g2.y;
    float sgn=wl<0.?-1.:1.;
    ra=abs(wl)-mOff;
    lane=floor(ra/.8);
    float lg=floor(lane/4.);
    laneBand=mod(lg+step(sgn,0.)*3.,8.);
    tx=.8;sty=4.;fseed=h11(lane*.37+17.+step(sgn,0.)*5.1);
    rSty=floor(h11(lg*7.7+3.1+sgn*1.9)*5.);rSty=rSty==1.?0.:rSty;   // words (three in five), figures, or a script
    rScr=floor(h11(lg*2.9+.7+sgn*1.3)*5.);
    float dW=h11(lg*3.1+sgn*.7)<.667?1.:-1.;
    // (the far half is the near half turned round, so the letters are never mirrored)
    uv=vec2(g2.y*sgn-uP4.y*(.3+1.1*h11(lg+sgn*2.3))*dW,ra);
    laneGap=step(2.5,lane-4.*lg)+step(ra,0.);
  }
  if(hit<.5){uv=vec2(atan(rd.x,rd.z),rd.y)*60.;tx=.5;sty=4.;fseed=.37;cosI=1.;}
  // the train's sides: a line of numbers along each car (read the right way round from either side)
  float trSide=isTr*step(-.5,gTrK)*step(abs(gTrL.z),2.)*smoothstep(1.35,1.6,abs(gTrL.z));
  if(isTr>.5){uv=vec2(gTrL.x*sign(gTrL.z),gTrL.y+.62);tx=1.05;sty=4.;fseed=fract(gTrK*.137);cosI=1.;}
  // (5 Dec, owner: "the round smokestack-like tops: keep them round but with words going around them"): between the
  // hoops of every rooftop tank and stack runs a line of words round it, each line its own way, on the terminal clock
  vec3 tkL=gTkL;float tkRa=length(tkL.xz);
  vec2 tku=vec2(atan(tkL.z,tkL.x)*tkRa,tkL.y),tka=max(fwidth(tku),vec2(1e-3));
  float tkHh=mix(2.1,5.2,step(.62,h21(id*4.1+.2)));   // (a third of them are tall stacks)
  float onTk=isTk*step(.8,tkL.y)*step(tkL.y,.8+2.*tkHh);
  if(onTk>.5){uv=vec2(tku.x,tkL.y-1.2);tx=.95;sty=4.;fseed=h21(id*3.3+.7);cosI=1.;}
  isTV=max(isTV,onTk);
  vec2 aw=max(fwidth(uv),vec2(1e-4));
  // (6 Dec: on the road the screen-space footprint is noisy where the march lands at a low angle, and the letters fell to
  // their flat average ink: flat lanes of colour. The road takes its footprint from the ground's own frame instead)
  if(isG>.5&&hit>.5)aw=max(vec2(fg.y,fg.x),vec2(1e-4));
  // ---- architecture: dark slabs between floors, panes between mullions, a lit ledge every eighth floor
  float slab=tcStripe(uv.y,FH,.6,aw.y)*isW;
  float belt=tcStripe(uv.y-.5,FH*8.,.1,aw.y)*isF*(1.-band);
  float mull=tcStripe(uv.x,BW,.18,aw.x)*isW;
  float bay=floor(uv.x/BW);
  float wh0=h21(vec2(bay,fl)+fseed*31.);
  float wh=h21(vec2(bay,fl)+fseed*31.+floor(uP4.x/16.+wh0));   // each pane changes once every 16 beats, at its own time
  float farW=smoothstep(.25,.7,max(aw.x/BW,aw.y/FH));
  float dark=step(wh,.1)*isW*(1.-farW),hot=step(.975,wh)*isW*(1.-farW);
  // hats: a scattering of panes flashes on each hat (light may snap; nothing moves)
  float hfl=step(.75,h21(vec2(bay,fl)+fseed*7.+floor(uP5.y*3.)))*uHat*(1.-dark)*isW*(1.-farW);
  // (5 Dec, owner: "more building detail"): on the pane towers a fin every third to fifth bay, dark with a fine lit line
  // down each edge, and a row of small lamps along the top of every floor slab that the hats chase
  float finP=BW*(3.+floor(h11(tsd*4.9)*3.)),finM=isW*(1.-farW)*step(.3,h11(tsd*6.6));
  float fin=tcStripe(uv.x+.3,finP,.6,aw.x)*finM;
  float finE=(tcStripe(uv.x+.3,finP,.06,aw.x)+tcStripe(uv.x+.84,finP,.06,aw.x))*finM;
  float lampS=tcStripe(uv.x+.3,1.25,.18,aw.x)*tcStripe(uv.y-.08,FH,.12,aw.y)*isW*(1.-farW)*smoothstep(.6,.2,aw.y);
#ifdef PHONE
  float lampH=step(.5,fract(uv.x/9.-uP5.y*.5+fl*.31));
#else
  // Follow the same lamp clock but ease the leading and trailing edges.
  float lampH=1.-smoothstep(.08,.42,abs(fract(uv.x/9.-uP5.y*.5+fl*.31-.25)-.5));
#endif
  // ---- lines and characters (text running up or down the wall reads along the wall's height)
  vec2 tuv=mix(uv,vec2(uv.y,-uv.x),isV),awT=mix(aw,aw.yx,isV);
  // (8 Dec, owner: "too gritty"): a tower only a pixel or two wide on screen (far down the twist) would show its
  // writing and outlines only as dot noise: there the wall shows its even light instead
  float grit=smoothstep(3.,1.2,faceW/max(max(aw.x,aw.y),1e-4))*(1.-isG);

  float cw=tx*6./9.;
  // (big letters on a pane tower run over the panes: the slabs and mullions give way to them)
  float bigL=smoothstep(.28,.55,tx/FH)*isW;
  slab*=1.-bigL;mull*=1.-bigL;fin*=1.-bigL;finE*=1.-bigL;dark*=1.-bigL;hot*=1.-bigL;
  vec2 cuv=tuv/vec2(cw,tx);
  float ci0=floor(cuv.x);
  // code towers scroll up a line per beat; rain columns stream down, each at its own pace, a step per beat
  float lineV=cuv.y+uP4.x*(isC-isR*(1.+2.*h11(ci0*.37+fseed)));
  float li=floor(lineV);
  float lh=h21(vec2(li,fseed*97.)),lh2=h21(vec2(li*1.3,fseed*31.+2.));
  // tickers (the bands, and some lines of tiny text) run sideways on the hats
  float tk=max(band,step(.86,lh2)*isW);
  cuv.x+=tk*uP5.y*(2.+3.*h11(li*.7))*(h11(li*3.3)<.5?-1.:1.);
  // (pass 1 Dec, owner: "very occasionally... a fast 'Stoned Ape' on the larger billboards"): now and then, for a few
  // seconds, one of a tower's ticker bands races the name past, fast
  // (5 Dec, owner: "very occasionally say Stoned Ape (Easter egg)"): about once a minute or two (helpers.js times it), for
  // five seconds, near signs, near ticker bands, the words round the rooftop tanks and the road's giant letters read it,
  // slowly enough to read
  float ape=fract(uM1[2][2])*max(max(max(band*step(h21(vec2(tsd*31.7+fl*.137,3.)),.5),isSg),isG*step(rSty,.5)*step(lane,2.5)),onTk)*(1.-smoothstep(220.,320.,t));
  // terminal lines (and the columns that run up or down) scroll on their own clock, mids and kicks drive it
  cuv.x+=isTV*uP2.w*(1.+3.*h11(li*2.3+fseed))*sign(h11(li*1.7+fseed*3.)-.5);
  // snare: whole lines of text slip sideways by a few characters
  cuv.x+=floor((h21(vec2(li,uM1[0][0]))-.5)*9.)*step(.3,uP3.z)*step(.45,h21(vec2(li*.3,uM1[0][0]+1.)))*(1.-isG);
  float ci=floor(cuv.x);
  vec2 lp=vec2(fract(cuv.x)*6.,fract(lineV)*9.);
  float blank=max(step(lh,.07)*(1.-isG)*(1.-isR)*(1.-band),laneGap);
  float indent=floor(lh2*4.)*2.*isC,nw=mix(999.,2.+floor(h11(lh*9.)*6.),isC);
  float cc=ci-indent,slot=floor(cc/9.),pos=cc-slot*9.;
  float wseed=h21(vec2(slot+li*13.,fseed*53.));
  float wk=h11(wseed*13.1);
  float okL=mix(1.,step(0.,cc),isC)*step(slot,nw-1.);
  // hats flip glyphs: half the characters take a new shape whenever the hat clock passes their own mark
  float hf=floor(uP5.y*2.+h21(vec2(ci,li)+fseed)*7.)*step(.5,h21(vec2(ci*.7,li*1.3)+fseed));
  // the impact wave: a front of flipping, flaring glyphs runs out through the city from the camera
  float front=(t-uP4.z*420.)/35.;
  float iw=exp(-front*front)*step(uP4.z,5.)*uM1[1][0]*hit;
  // most words are written in the tower's own invented script (40 runes), some are scrambles of letters and
  // symbols, a few come from the lexicon (nonsense syllables, hex, punctuation)
  // Only lexicon cells on the walls need this lookup. The road draws
  // its own words. Keep the phone's eight-letter stand-in for tiny rows.
  float wkL=mix(step(.9,wk),step(wk,.5),isTV);
  vec2 wf=vec2(266305.);
  float needsWord=wkL*(1.-isG);
  vec2 awd=awT/vec2(cw,tx)*vec2(6.,9.);
  vec2 dots=mix(foot,foot.yx,isV)*9./tx;
  float coarse=isF*smoothstep(.68,1.04,max(dots.x,dots.y));
  needsWord*=1.-step(.999,coarse);
  if(needsWord>.5)wf=tcWord(floor(wseed*128.));
  float lexc=tcUnpack(pos<3.5?wf.x:wf.y,mod(pos,4.))*step(pos,7.5);
  float rnd=1.+floor(h21(vec2(ci,li)+fseed*5.+hf)*62.99);
  // (pass 1 Dec) three in ten of the scrambled characters are katakana or kanji
  float rk=h21(vec2(ci*1.31,li*.77)+fseed*3.+hf);
  rnd=mix(rnd,mix(2e6+floor(fract(rk*5.3)*63.99),1e6+floor(fract(rk*5.3)*47.99),step(fract(rk*11.3),.4)),step(.7,fract(rk*3.9)));
  float run=64.+floor(h21(vec2(ci*1.31,li*.77)+fseed*3.+hf)*40.)+floor(tsd*500.)*40.;
  // (5 Dec, owner: "letters in all sorts of languages") each tower writes in its own script: three in eight their own
  // invented runes, the others Greek, Cyrillic, Hebrew and Arabic, Devanagari and Hangul, or katakana and kanji; and three
  // in ten of the scrambled characters come from any of them
  float tScr=floor(h11(tsd*8.37+.4)*8.),rg=fract(rk*7.77);
  run=mix(run,mix(2e6+(tScr-3.)*16.+floor(rg*15.99),1e6+floor(rg*47.99),step(6.5,tScr)),step(2.5,tScr));
  // (terminals: half lexicon words, the rest runes and scrambles)
  float code=mix(wk<.6?run:rnd,lexc,wkL);
  code=mix(code,mix(run,rnd,step(.8,wk)),isTV*(1.-wkL));
  code*=okL*mix(step(pos,2.5+floor(h11(wseed*7.)*5.99)),1.,wkL)*(1.-blank);
  {float mi=mod(floor(cuv.x),12.),mf=mi<3.5?3732755.:mi<7.5?262405.:336.;code=mix(code,tcUnpack(mf,mod(mi,4.)),step(.5,ape));}
  {float th=h21(vec2(ci,gTrK*1.7));code=mix(code,step(.22,th)*(27.+floor(fract(th*7.3)*9.99))*step(abs(li),.5)*step(abs(cuv.x*cw),6.6),trSide);}
  // rain: every column carries streams of runes with gaps between them, brightest at the leading glyph
  float rph=fract((li+h11(ci*1.3+fseed)*40.)/(8.+floor(h11(ci*.71+fseed)*10.)));
  // (columns thinner than a pixel show their average, never a streak per column)
  float lodR=smoothstep(.3,1.,awT.x/cw);
  // (pass 1 Dec) the streams mix katakana and kanji (half), figures (a quarter) and any character
  code=mix(code,rk<.5?1e6+floor(fract(rk*7.31)*47.99):rk<.75?27.+floor(fract(rk*13.7)*9.99):rnd,isR);
  float kc2=mix(2e6+(rScr-1.)*16.+floor(fract(rk*5.3)*15.99),1e6+floor(fract(rk*5.3)*47.99),step(rScr,.5));
  code=mix(code,mix(kc2,27.+floor(fract(rk*13.7)*9.99),step(abs(rSty-2.),.5)),isG*step(1.5,rSty)*step(rSty,3.5)*step(.5,code));
  float rHead=mix(1.,mix(step(.35,rph)*(.25+1.5*(1.-smoothstep(.35,1.,rph))),.6,lodR),isR);
  // snare scrambles letters into runes; the impact wave flips everything it passes
  float sh=h21(vec2(ci,li)+floor(uTime*24.)*.37+fseed);
  code=mix(code,64.+floor(sh*3000.),step(sh,uP3.y*.7+step(.3,iw))*step(.5,code));
  float spark=step(1.-uHat*.22-uO2.w*.06,h21(vec2(ci*1.1,li)+floor(uP5.y*3.)))*step(.5,code);
  // ---- colour: each word its own syntax colour, led by the district's colour
  float wh2=h21(vec2(slot,li)+fseed*7.);
  float role=mod((wh2<.62?0.:wh2<.88?1.:2.)+rot,3.);
  vec3 tcol=mix(tcScheme(schA,role,wh2+tsd),tcScheme(schB,role,wh2+tsd),schT);
  // pass 28 Nov (owner: "a slight Matrix look"): the rain towers (a third of the city) stream green, the leading glyph
  // of each run pale green, whatever the colour scheme
  // (pass 1 Dec, owner: "don't use the Matrix stuff on any of it"): no green; the streams are a dark blue over black, each
  // leading glyph a paler blue
  tcol=mix(tcol,mix(vec3(.05,.16,.8),vec3(.4,.62,1.),step(.35,rph)*(1.-smoothstep(.35,.47,rph))),isR);
  vec3 tint=mix(tcScheme(schA,rot,tsd),tcScheme(schB,rot,tsd),schT);
  vec3 acc=mix(tcScheme(schA,mod(rot+2.,3.),.3+tsd),tcScheme(schB,mod(rot+2.,3.),.3+tsd),schT);
  // words smaller than a couple of pixels take the district's average colour (no rainbow speckle far away)
  vec3 tavg=mix(tint,acc,.3);
  tavg=mix(tavg,vec3(.04,.12,.6),isR);
  // (8 Dec, owner: "Before it had this really cool blue glow and vibe, and there was this magic to it"): blue is the
  // city's home colour. Far off every district drifts toward it (blue air between the viewer and the far city), and
  // the warm word colours (amber, red, yellow) stay as accents, a little quieter than the cool ones
  vec3 home=vec3(.1,.34,1.);
  tavg=mix(tavg,home*.85,.4*smoothstep(140.,650.,t));
  // (8 Dec: and writing too small to read, drawn as rows, is all in its tower's one colour: far off each tower reads as one
  // block of its own hue, not confetti of every word's colour, so neighbours stand apart)
  float lodW=max(max(smoothstep(.25,.9,max(awT.x/(5.*cw),awT.y/tx)),max(smoothstep(.2,.32,awT.y/tx),smoothstep(.24,.38,awT.x/cw))),grit);
  tcol=mix(tcol,tavg,lodW);
  tcol*=1.-.3*clamp((tcol.r-tcol.b)*1.4,0.,1.);
  // (pass 1 Dec) the blue rain stays dark at rest and pulses with the music: the bass and the low mids swell it, the kick
  // and the snare flash it
  tcol*=1.+isR*(.6*uBass+.45*uB1.w+1.*uKick+1.8*uP3.y);
  tcol*=1.+(1.-isR)*(.5*uHit+.35*uP3.y);   // the snare flashes every tower's words, not only the rain
  tcol=mix(tcol,mix(acc,vec3(1.),.45)*1.3,ape*(1.-lodW));   // the name burns bright
  // ---- the rune spine: giant glyphs, six to twelve storeys each, stacked up the middle of a facade; every lit dot
  // of a glyph is made of tiny letters
  // Most roofs carry a line of the same giant glyphs, readable from the vista and down the shaft.
  float rW=2.*bb.x,roofS=isRoof*step(h21(id*2.3+.4),.65);
  float D=mix(min(mix(2.2,4.,h11(fseed*9.1)),faceW/6.),min(rW/6.5,9.),isRoof);
  vec2 su=vec2(uv.x-mix(faceW,rW,isRoof)*.5+2.5*D,uv.y-mix(20.,D,isRoof))/D;
  float sgi=floor(su.y/9.);
  float sIn=(step(1.5,sty)*step(sty,2.5)*isF+roofS)*step(0.,su.x)*step(su.x,5.)*step(0.,su.y)*step(uv.y,mix(bb.y-10.,2.*bb.z-D,isRoof));
  vec2 sab=tcRune(64.+floor(h11(sgi*.37+fseed*13.+floor(uP5.y*.25+h11(sgi)))*40.)+floor(tsd*500.)*40.);
  float sbit=tcBit(sab,floor(su.x),6.-floor(su.y-sgi*9.-1.))*sIn;
  vec2 sf=abs(fract(su)-.5);
  float sfar=smoothstep(.5,1.5,max(aw.x,aw.y)/D);
  float sdot=sbit*clamp((.44-max(sf.x,sf.y))*D/max(aw.x,aw.y)+.5,0.,1.)*(1.-sfar);   // (6 Dec: fades out far off, no bar of colour)
  float sgl=.8+1.3*smoothstep(.75,1.,fract(sgi*.21-uP4.y*.015));   // mids run a chase of light up the spine
#ifndef PHONE
  sgl*=1.+.36*uMid;
#endif
  // ---- edges: tower corners and the tops of the tiers; the band is at least as wide as the hit point is uncertain
  float edU=isX*fz+isZ*fx+isRoof*fx,edV=isF*abs(fy)+isRoof*fz;
  // (pass 28 Nov: thinner, about two thirds of the old band)
  vec2 ew=max(aw*1.3,vec2(eh*1.1));   // (8 Dec: about a pixel and a half, was 0.6 of a pixel: at his 0.6 scale a sub-pixel line is speckle)
  float ed=min(edU/ew.x,edV/ew.y)+(1.-onB)*1e3;
#if TC_EDGES==1
  // the alternative: the roof line and the top of each corner only (a corner's line fades out below the upper part)
  ed=min(edU/ew.x+(1.-isRoof)*10.*(1.-smoothstep(bb.y*.55,bb.y*.85,q.y)),edV/ew.y)+(1.-onB)*1e3;
#endif
  // (far off, an outline a pixel or two wide on every one of thousands of towers is only speckle: it fades out first)
  float edge=onB*clamp(1.-ed,0.,1.)*.7*(1.-grit)*exp(-t*.0018)*smoothstep(7.,20.,min(mix(faceW,2.*bb.x,isRoof)/ew.x,mix(bb.y,2.*bb.z,isRoof)/ew.y));
#ifndef PHONE
  // Carry the floor lamps' hat chase into the writing directly above them.
  // Keep the blue streams blue, and let unresolved floors settle to their mean.
  float chase=mix(lampH,.5,farW)*isF;
  float hat=min(1.,1.8*uHat);
  float treble=min(uDose,1.)*(.65*uHigh+.35*uB2.w);
  // The hat strikes alternate banks of lettering. Sustained highs pick out
  // the ticker bands and the heads of blue streams between those strikes.
  tcol*=1.+hat*(1.88*chase-.63*isF)
          +treble*(.52*band+.34*isR*rHead+.18*chase);
  // A slight value change at each corner keeps neighbouring planes distinct.
  tcol*=1.+.08*isZ-.11*isX;
#endif
  // ---- one glyph call
  vec3 cov=vec3(0.);
  if(max(max(lodW,coarse),isG)<1.)cov=tcGlyph(lp,code,awd,0.);
  // Keep the original filtering on the roofs, tanks and rolling stock.
  if(isRoof+isTk+isTr>.5){
    float awL=awT.y/tx,awC=awT.x/cw;
    float pp=cuv.x-indent-slot*9.,wl0=mix(3.+floor(h11(wseed*7.)*5.99),8.,wkL);
    float dash=clamp((wl0-pp)/max(awC,1e-3)+.5,0.,1.)*clamp(pp/max(awC,1e-3)+.5,0.,1.)*okL;
    dash=mix(dash,.55,smoothstep(1.2,3.,awC));
    float rowC=tcStripe(lineV-.32,1.,.36,awL)*mix(1.-blank,.93,smoothstep(.4,.9,awL))*mix(1.,.35,smoothstep(.7,2.5,awL));
    float far=rowC*dash*.75;
    far*=1.+2.2*uHat*step(.62,h11(wseed*13.1+li*.71+floor(uP5.y*3.)))+.6*uP3.y;
    cov=mix(cov,vec3(far),lodW);
  }

  // Keep the original lexicon at arm's length. Farther down the avenue
  // the same lane motion carries progressively shorter terminal codes.
  float rdC=0.,rdH=0.,rdS=0.,sgR=wl<0.?-1.:1.;
  vec2 signUV=vec2(uv.x,q.y),signFP=foot,span=vec2(faceW,24.);
  float signSeed=fseed;
  vec3 road=vec3(0.);
  if(isG>.5){
    float raM=max(hwS-swS-mOff,2.),sX=q.x<0.?-1.:1.;
    float al=avn>.5?q.z:sX*q.x,ac=avn>.5?wl:-sX*wl;
    float W=avn>.5?1.4:1.1,bD=W*2.4/7.,hR=step(0.,ac);
    float xq=ac+mix(mOff+raM,-mOff,hR);
    float sd=h11(floor(avn>.5?q.x/TCPER.x:q.z/TCPER.y)*3.7+hR*1.3+avn*.7);
    float flow=al-uP4.y*(.5+.6*sd)*(2.*hR-1.);
#ifndef PHONE
    // A few address rows lose horizontal sync with the same snare
    // as the tower tiers. Keep the paint and both kerbs stationary.
    float row=flow/(9.*bD);
    float bank=fract(floor(row)*.381966+sd*17.+uM1[0][0]*.13);
    float slip=(step(.5,bank)-.5)*step(.28,abs(bank-.5))*uP3.z;
    float cut=1.-smoothstep(.35,1.6,fg.y);
    xq+=slip*W*cut;
#if HD>=1
    // Resolve one scan line within the word moving against its row.
    float line=tcStripe(flow-bD*4.,9.*bD,bD,fg.y);
    xq-=2.6*slip*W*line*cut*tcDetail();
#endif
#endif
    coarse=smoothstep(.73,1.05,max(fg.x*7./W,fg.y/bD));
    if(coarse<.999)road=tcRoadW(xq,raM,W,flow/bD,bD,fg,sd);
    signUV=vec2(xq,flow);signFP=fg;span=vec2(raM,138.24);signSeed=sd;
  }
  // A whole tower keeps one address grid through its changes of script.
  signUV.y+=isF*uP2.w*(step(.52,tsd)-.5)*2.;
#if HD>=1 && !defined(PHONE)
  // Distant banks of floors misregister in opposite directions on a
  // snare. The fault stays on the facade, anchored in storeys.
  float fault=fract(floor(q.y/(4.*FH))*.618+tsd*7.);
  signUV.x+=isF*tcDetail()*uP3.z*(step(.5,fault)-.5)*min(faceW*.68,7.);
#endif
  vec3 marks=vec3(0.);
  if(coarse>.001)marks=tcSigns(signUV,signFP,span,signSeed);
  if(isG>.5){
    rdS=road.z;
    road=mix(road,marks,coarse);
    rdC=road.x*step(0.,ra)*step(0.,swE);
    rdH=road.y;
  }
  // ---- light: bright neon letters over black
  // (a dissolving tower burns brighter, and flashes on the kick)
  float dsv=gDs*onB;
  float br=(mix(.8,1.,isG)*(2.1+2.5*iw)+3.45*uKick+.5*uP3.w+.91*uBass+.56*uB1.x+1.08*uB1.z+1.08*uB1.w+2.25*uP3.y+.82*uHit+.6*uHigh+.36*uB2.z+.56*uHat)*(.75+.25*cosI)*(1.+dsv*(.9+1.2*uKick))*(1.+.35*uM1[0][2]);   // (the fold-over lights the city up)
  // Restore the blue phosphor on emitting dots only. Rain already
  // lights the road but attenuates the wall lettering.
  float phosphor=mix(step(schA,.5),step(schB,.5),schT);
  float blueInk=max(0.,min(tcol.b-tcol.r,.93*tcol.b-tcol.g));
  tcol.g+=blueInk*(.18*phosphor+.14*mix(step(abs(schA-3.),.5),step(abs(schB-3.),.5),schT));
  tcol*=1.+(.32+.52*uM1[1][1])*phosphor;
  vec3 txt=(tcol*cov*rHead*(1.+1.6*hfl)+tint*(.045+.12*hfl)*isW)*br*mix(1.,.06,dark)*mix(1.,.9,farW*isW);
  txt=mix(txt,acc*(.32-.3*cov.g)*br,hot);                      // a lit pane: dark letters on colour
  txt*=(1.-slab)*(1.-mull)*(1.-fin);
  txt=mix(txt,acc*(.12+1.7*min(cov.g,.6))*br*sgl,sdot);        // the rune spine over everything
  txt+=spark*tcol*2.*cov.g*(1.-slab)*(1.-smoothstep(.5,1.2,max(awd.y/9.,awd.x/6.)));
  // Paint the coarse characters over pane joints so the strokes stay
  // whole. Coloured ribs, crown lights and the rune spine stay in front.
  float glint=smoothstep(.17,.82,fract(marks.y+floor(uP5.y*3.)*.37));
  vec3 signage=mix(tint,home,.18*smoothstep(140.,650.,t));
  signage=mix(signage,acc,.34*smoothstep(.68,.91,marks.z));
  signage=mix(signage,vec3(.055,.21,1.),isR);
  signage=mix(signage,acc,.54*min(uHat,1.)*glint);
  signage*=1.-.28*clamp((signage.r-signage.b)*1.4,0.,1.);
  float strength=(.81+uHat*(2.6*glint-.5)+.42*uHigh+.82*uP3.y+.53*uHit);
  // Bass picks out the glass behind each row. The snare changes the
  // letters and flashes only a few of their house-colour accents.
  float panel=.009+(.5+.5*marks.z)*(.035*uSub+.026*uBass+.064*uKick+.121*uHit+.038*uHat*glint);
  vec3 farInk=signage*(br*marks.x*strength+min(br,3.8)*panel);
  txt=mix(txt,farInk,coarse*isF*(1.-sdot));
  // The tower bodies carry a little of their colour, more near the
  // camera, so the front of the picture is never black
  // (8 Dec: each tower its own body value, from deep ink to a clear glow, so towers stand apart from their neighbours)
  float bodyV=mix(1.,mix(.27,1.15,h11(tsd*3.91+.2)),onB);
#ifndef PHONE
  bodyV*=1.+.1*isZ-.12*isX+.36*uKick*isW;
#endif
  vec3 col=mix(tint,home,.55)*(.065+.024*slab+.108*smoothstep(160.,15.,t))*bodyV*(1.+1.05*uBass+.72*uB1.w)*hit+txt;   // (and it breathes with the bass and the mids)
#if HD>=1 && !defined(PHONE)
  // Seat the eighth-floor light strip in a recessed lip. Its lamps share
  // the slab pitch and chase. Fade the recess as it approaches one pixel.
  float trim=tcDetail()*isF*(1.-band)*(1.-grit)*(1.-smoothstep(.12,.38,aw.y));
  float lip=tcStripe(uv.y-.27,FH*8.,.41,aw.y)*trim;
  float studs=tcStripe(uv.x+.3,1.25,.32,aw.x)*(1.-smoothstep(.16,.42,aw.x));
  float sill=tcStripe(uv.y-.3,FH*8.,.085,aw.y)*trim;
  col*=1.-.82*lip;
  col+=sill*acc*(.24+studs*(.6+.9*uHigh+1.4*uHat*lampH));
  // The original fin has a lit edge on either side of its dark web.
  // The second edge sits just inside +.30 m from the fin's centre.
  float inner=tcStripe(uv.x-.24,finP,.06,aw.x)*finM;
  float outer=tcStripe(uv.x+.84,finP,.06,aw.x)*finM;
  finE+=tcDetail()*(inner-outer);
#endif
  // hats: half the lit ledges flash on each hat, a fresh half each time (they read from any distance)
  float bsel=step(.5,h21(vec2(floor((uv.y-.5)/(FH*8.)),floor(uP5.y*3.))+fseed*3.));
  col+=tint*belt*(.9+1.25*uKick+4.5*uHat*bsel+.92*uB2.z+.5*uB1.w+.6*uBass);   // (pass 28 Nov: the resting light dimmer, the music's pulses as strong as before)
  // (6 Dec: the outlines swell with the bass, the low mids and the kick; a colossus is outlined brighter and seen from
  // much further, and its crown carries rings of light that the bass and the kick pulse, so it catches the eye far off)
  float colo=tcColo(id)*onB;
  float edgeC=colo*onB*clamp(1.-ed,0.,1.)*exp(-t*.0005)*(1.-exp(-t*.0018));
  col+=tint*(edge+edgeC)*(.59+1.75*uBass+.65*uB1.z+1.1*uKick+1.65*uHat)*(1.+1.5*colo);
  float crown=colo*isF*smoothstep(bb.y*.84,bb.y*.88,q.y)*tcStripe(q.y+uP4.x*.5,8.,1.6,max(aw.y,1e-3));
  col+=mix(acc,vec3(1.),.3)*crown*(.6+1.6*uBass+1.*uKick+.5*uHat);
  col+=acc*finE*(.35+1.2*uB2.x+.84*uKick)+mix(tint,vec3(1.),.4)*lampS*(.25+(.6+2.4*uHat)*lampH);
#if HD>=1 && !defined(PHONE)
  // One bank per selected tower, set into the broadest tier only.
  float liftX=uv.x-.5*faceW+(2.*step(.5,tsd)-1.)*faceW*.235;
  float inset=h21(id+1.3);
  float bank=(1.-smoothstep(.02,.4,10.6-2.*inset*inset-bb.x))
             *smoothstep(22.,32.,bb.y)*(1.-smoothstep(0.,.15,gDs));
  if(isF*bank>.001 && abs(liftX)<2.25 && max(foot.x,foot.y)<.245 && fseed<.5){
    col=mix(col,tcLift(col,vec2(liftX,q.y),foot,bb.y,fseed,tint,acc),bank);
  }
#endif
  if(isG>.5){
    // pass 28 Nov (owner: "black sidewalks with a thin dim kerb"): the sidewalk is black, with a thin dim line along
    // its edge where it meets a street
    vec2 lc0=q.xz-(id+.5)*TCPER,ke=TCPER*.5-abs(lc0);
    vec2 nid=id+(ke.x<ke.y?vec2(sign(lc0.x),0.):vec2(0.,sign(lc0.y)));
    float kd=min(ke.x,ke.y),kf=max(max(fq.x,fq.y),1e-3);
    float kerb=clamp((.3-kd)/kf+.5,0.,1.)*clamp((kd-.05)/kf+.5,0.,1.)*tcStreet(nid);

    vec3 asph=mix(home,tint,.2)*(.013+.007*uBass+.005*uKick);
    // Near words use the original district colours. The kick travels
    // through the writing and hats pick out individual characters.
    float roleR=mod(floor(ra/3.2)+rot+step(sgR,0.),3.),roleW=mod(step(.62,fract(rdS*3.7))+step(.88,fract(rdS*3.7))+rot,3.);
    vec3 lcR=mix(tcScheme(schA,roleR,tsd),tcScheme(schB,roleR,tsd),schT);
    vec3 lcW=mix(tcScheme(schA,roleW,rdS+tsd),tcScheme(schB,roleW,rdS+tsd),schT);
    lcW=mix(lcW,home,.3);lcW*=1.-.3*clamp((lcW.r-lcW.b)*1.4,0.,1.);
    // Retain the cyan lift on close blue lettering.
    vec3 inkDelta=lcW-lcR;
    float sameHue=1.-smoothstep(.04,.55,dot(inkDelta,inkDelta));
    float contrast=max(0.,.98*lcW.b-.67*lcW.r-lcW.g);
    float amount=mix(.78,1.,sameHue);
    lcW.g+=contrast*amount;
    lcW.r*=1.-min(1.,1.5*contrast)*amount;
    // Looking down on the phosphor streets, put the extra light in
    // the strokes. Keep the pink ink distinct from the cyan letters.
    float overhead=phosphor*smoothstep(.38,.78,abs(dot(fw,nU)));
    lcW.rg+=vec2(.54,.24)*(lcW.r*overhead);
    // Keep one colour through a whole far glyph, even where it straddles
    // a painted lane line. Blend the two house inks with the row weights.
    vec3 address=mix(vec3(.08,.73,1.),vec3(1.,.09,.65),smoothstep(.33,.68,marks.z));
    lcW=mix(lcW,address,coarse);
    float sparkR=1.8*uHat*step(.69,h11(rdH*91.7+floor(uP5.y*3.)));
#ifndef PHONE
    // Share the accent across a word, but never stack it with the
    // individual letter spark. Preserve the pigment on hard hat hits.
    float answer=smoothstep(.1,.4,abs(fract(rdS+uP5.y*.5)-.5));
    sparkR=min(1.1,max(sparkR,hat*.72*answer));
    lcW*=1.-.5*sparkR*(1.-lcW);
#endif
    // Hats and kicks light the strokes, leaving the lane in ink.
    float rdW=rdC*(1.+.36*overhead)*(1.+sparkR+.04*uMid+.1*uHigh);
    float kA=uM1[2][1],kD=(t-(8.+kA*230.))/(6.+.06*t);
    float kL=exp(-kD*kD)*(1.-smoothstep(.45,1.2,kA));
    vec3 rdL=lcW*rdW*br*(.42+1.22*tcBand(laneBand))*(.82+.4*uBass+.77*uKick+.015*uMid);
    rdL+=mix(lcW,vec3(1.),.22)*rdC*kL*(2.4+1.6*uKick);
    rdL*=1.+.19*phosphor;
    rdL+=home*.0015*br*(.45+1.36*tcBand(laneBand))*(1.+.9*uBass);
    col=mix(asph+rdL,tint*(.05+.25*kerb),side2);
    // (pass 1 Dec) the road's own sidewalks and the centre line: black, a thin dim kerb where the road meets the walk
    float kf2=max(max(fq.x,fq.y),1e-3);
    float xing=1.-side2-avn*step(mod(id.y,5.),.5);   // (no walk or line across an intersection)
    float walk=max(xing,0.)*clamp(.5-swE/kf2,0.,1.),cl=max(xing,0.)*avn*clamp((mix(.3,1.3,mainAv)-abs(wl))/kf2+.5,0.,1.);   // (the main avenue: a black median 2.6 m wide)
    float kerb2=max(xing,0.)*clamp((.22-abs(swE+.12))/kf2+.5,0.,1.);
    col=mix(col,tint*.042,max(walk,cl));   // (6 Dec: plain dim walks, no paving joints)
    col+=tint*.3*kerb2*(1.+2.*uBass+1.5*uHat);
#if HD>=1 && !defined(PHONE)
    // Staggered cursors just inside the two dark shoulders. The
    // moving gaps pick up the hat clock and follow the kick line.
    float ticks=tcStripe(g2d,2.,.64,fg.y)*(1.-smoothstep(.35,1.4,fg.y));
    float chaseK=fract(floor(g2d*.5)*.125-sgR*uP5.y*.35);
    float shoulder=max(xing,0.)*tcStripe(swE+1.12,8.,.26,fg.x)*step(-1.2,swE)*walk;
    col+=mix(acc,lcW,.55)*shoulder*ticks*tcDetail()*(.36+chaseK*chaseK*(.68+uHat)+1.4*kL);
#endif
    // (8 Dec) the lane lines: a dashed line between every two lanes and a solid line in the accent colour each side of the
    // median, at least about a pixel and a half wide however far, so the lanes run straight to the vanishing point
    float onR=max(xing,0.)*step(0.,swE)*step(0.,ra)*(1.-side2);
    float wq=max(.14,1.4*fg.x),laneL=tcStripe(ra-2.8+.5*wq,3.2,wq,fg.x)*sqrt(.14/wq)*mix(tcStripe(g2d+3.,8.,3.5,fg.y),.44,smoothstep(1.,4.,fg.y))*step(2.,ra);
    float wm=max(.12,1.4*fg.x),medL=clamp((.5*wm-abs(ra-.2))/fg.x+.5,0.,1.)*sqrt(.12/wm);
    col+=onR*(mix(vec3(1.,.94,.84),tint,.25)*laneL*(.55+.35*uBass+.5*uHat)+mix(acc,vec3(1.),.2)*medL*(.6+.5*uBass+.92*uKick));
    if(mainAv>.5 && v.z>.25 && t<215.)
      col=tcWalkers(col,q,v,t,pf,mix(home,lcW,.6));
  }
  // the train: a dark hull, its numbers lit in the accent colour, a band of lit windows above them, lamps at each end
  vec2 trF=max(fwidth(gTrL.xz),vec2(1e-3));   // (4 Dec) footprints across the rail's top, the platforms (taken outside the branches)
  if(isTr>.5){
    float wy=gTrL.y-1.,wb=clamp((.32-abs(wy))/max(aw.y,1e-3)+.5,0.,1.)*trSide;
    float mw=tcStripe(gTrL.x+.4,1.6,.24,aw.x);
    float lamp=smoothstep(.6,.2,length(vec2(abs(gTrL.x)-7.6,gTrL.y+.3)))*step(7.,abs(gTrL.x));
    // (4 Dec, owner: "train windows with silhouettes"): in about half the windows a passenger's head and shoulders
    // stand dark against the light, each at its own place in the window
    float wid=floor((gTrL.x+.4)/1.6);
    vec2 wq=vec2((fract((gTrL.x+.4)/1.6)-.5)*1.6,wy);
    float px2=(h21(vec2(wid*1.7,gTrK+.3))-.5)*.5;
    float sil=step(h21(vec2(wid,gTrK)),.55)*max(smoothstep(.13,.09,length(wq-vec2(px2,.07))),smoothstep(.05,0.,length(max(abs(wq-vec2(px2,-.3))-vec2(.17,.1),0.))-.08));
    col=mix(tint,acc,.4)*.07+mix(acc,vec3(1.),.35)*cov*trSide*(1.8+.9*uKick)+mix(tint,vec3(1.),.3)*wb*(1.-mw)*(1.-.88*sil)*(.55+.5*uBass+.35*uHigh)+vec3(1.,.95,.8)*lamp*1.6;
    // (pass 2 Dec) seen from the street the train showed only its dark belly, a black bar across the sky. The belly now
    // carries two neon strips the length of each car and a row of underlights between them; a chase runs down the train
    // with the music (the kick sends it, the bass lifts the strips, the hats spark the lights), so it reads as a train
    // passing overhead
    { float bel=smoothstep(1.2,1.45,abs(gTrL.y))*step(abs(gTrL.z),1.3);   // the belly from the street, the roof from above
      float sx=gTrL.x,sz=abs(gTrL.z);
      float strip=clamp((.16-abs(sz-.82))/max(aw.y,1e-3)+.5,0.,1.)*clamp((7.2-abs(sx))/max(aw.x,1e-3),0.,1.);
      vec2 uq=vec2((fract(sx/1.8)-.5)*1.8,gTrL.z);
      float ul=smoothstep(.3,.1,length(uq))*step(abs(sx),7.);
      float chs=pow(.5+.5*cos(6.2832*((sx+(gTrK-floor(gTrK/7.)*7.)*17.2)/40.-uP5.z*1.4)),6.);
      col=mix(col,mix(tint,acc,.5)*(.07+.12*uBass+.15*uKick),bel)+bel*(mix(acc,vec3(1.),.3)*strip*(.7+.9*uBass+1.4*chs+.6*uKick)+mix(tint,vec3(1.),.5)*ul*(.35+1.3*chs+1.2*uHat));
    }
    if(gTrK<-.5){   // the rail: dark, with a row of guide lights down each flank that a chase of light runs along (kick and hats)
      float rx=gTrL.x,ry=gTrL.y+2.55,sideF=smoothstep(1.05,1.2,abs(gTrL.z));
      vec2 lq=vec2((fract(rx/3.2)-.5)*3.2,ry);
      float gl=smoothstep(.22,.08,length(lq))*sideF*smoothstep(.9,.3,aw.x),chase=pow(.5+.5*cos(6.2832*(rx/90.-uP5.z*.9+gTrK*.37)),8.);
      float strip=smoothstep(.06,.0,abs(abs(ry)-.38))*sideF;
      // (8 Dec, owner: "the train tracks from above just look like a black line going across"): the guideway is lit all
      // over: lit flanks, a deck of the district's colours with a bright strip along each edge, so from above, below or
      // far off it reads as a lit structure, never a black bar
      col=mix(tint,acc,.35)*(.16+.08*uBass)+mix(acc,vec3(1.),.25)*(gl*(.35+1.6*chase+.9*uKick+.7*uHat)+strip*(.25+.6*chase+.4*uBass));
      // (pass 2 Dec) and under the rail a centre row of lights, so the rail reads as a lit guideway from below
      float under=step(.3,abs(ry))*smoothstep(.3,.1,length(vec2(lq.x,gTrL.z)))*smoothstep(.9,.3,aw.x);
      float ustr=step(.3,-ry)*clamp((.75-abs(gTrL.z))/max(aw.y,1e-3)+.5,0.,1.);
      // (4 Dec) on top: sleepers across the guideway and two running rails, each rail at least a pixel wide at any distance
      float topF=step(.3,ry)*(1.-sideF);
      float slp=tcStripe(rx,1.,.34,trF.x)*step(abs(gTrL.z),1.05);
      float rw=max(.05,trF.y*.75);
      float rails=clamp((rw-abs(abs(gTrL.z)-.55))/trF.y+.5,0.,1.);
      float deckE=clamp((max(.1,trF.y*.8)-abs(abs(gTrL.z)-1.12))/trF.y+.5,0.,1.);
      col+=topF*(mix(tint,acc,.5)*(.12+.08*uBass)*(1.-.5*slp)+mix(acc,vec3(1.),.55)*rails*(.45+1.1*chase+.5*uHigh+.6*uKick)+mix(tint,vec3(1.),.35)*deckE*(.5+.8*chase+.5*uKick+.4*uHat));   // a continuous strip that carries it from afar (top and underside: the camera looks down on it as often as up)
      col+=mix(acc,vec3(1.),.4)*(under*(.3+1.4*chase+.6*uKick+1.2*uHat)+ustr*(.55+1.1*chase+.6*uKick+.5*uBass+.6*uB2.z+.7*uHat)*(1.-.5*under));
    }
    if(gTrK<-999.5&&gTrK>-1500.){   // (4 Dec) the overhead wires and their gantries: the wires a fine bright line, sparks on the hats
      float onW=smoothstep(.25,.1,abs(gTrL.y-3.6))*step(abs(abs(gTrL.z)-.62),.3);
      float spk=step(.93,h21(vec2(floor(gTrL.x/4.),floor(uP5.y*8.))))*uHat;
      float wch=pow(.5+.5*cos(6.2832*(gTrL.x/70.-uP5.z*1.1)),10.);
      col=tint*.03+onW*mix(acc,vec3(1.),.6)*(.4+.9*uHigh+1.2*wch+5.*spk)+(1.-onW)*tint*.05;
    }
    if(gTrK<-1999.5&&gTrK>-2500.){   // (4 Dec) a signal: a dark mast and head, a red and a green lamp; the hats switch them
      float sgz=gTrL.z-2.05*(gTrK<-2000.5?-1.:1.);
      float hz=min(abs(gTrL.x),abs(sgz));
      float sst=step(.5,fract(uP5.y*.18+h11(floor((gTrL.x+60.)/120.)*.71)));
      float lr=smoothstep(.16,.1,length(vec2(hz,gTrL.y-1.65))),lg=smoothstep(.16,.1,length(vec2(hz,gTrL.y-1.1)));
      col=tint*.025+vec3(1.,.12,.08)*lr*(.2+2.4*sst+1.2*uKick)+vec3(.15,1.,.45)*lg*(.2+2.4*(1.-sst)+.8*uHat);
    }
    if(gTrK<-2999.5){   // (4 Dec) a station: platforms with a lit edge and tiles, a canopy with strip lights under it
      float az=abs(gTrL.z),pTop=step(abs(gTrL.y+2.13),.06);
      float edgeL=clamp((max(.12,trF.y*.7)-abs(az-1.8))/trF.y+.5,0.,1.)*pTop;
      float tiles=tcStripe(gTrL.x,1.2,.05,trF.x)*pTop+tcStripe(az,1.2,.05,trF.y)*pTop;
      float canU=step(gTrL.y,2.85)*step(2.7,gTrL.y);
      float lamps=clamp((max(.1,trF.y*.7)-abs(az-3.25))/trF.y+.5,0.,1.)*canU*step(.4,fract(gTrL.x/5.));
      col=tint*.04+tint*.06*tiles+mix(acc,vec3(1.,.9,.5),.5)*edgeL*(.8+.8*uKick)+mix(tint,vec3(1.),.6)*lamps*(.9+.5*uBass+.6*uHigh);
    }
  }
  // the people: crisp strokes, hot in the accent colour, brighter on the kick; a little translucent, and fading in and
  // out over their short lives (pass 28 Nov)
  // (4 Dec) a rooftop water tank: dark staves bound by hoops that glow with the bass and the kick
  if(isTk>.5){   // (5 Dec: and the words round it)
    vec3 L=tkL;vec2 tu=tku,ta=tka;
    float tTop=.8+2.*tkHh,body=step(.8,L.y)*step(L.y,tTop);
    float hoop=tcStripe(L.y-1.15,.95,.1,ta.y)*body,stave=tcStripe(tu.x,.45,.04,ta.x)*body;
    float rim=clamp((.25-abs(tkRa-gTkR))/max(ta.x,1e-3)+.5,0.,1.)*step(tTop-.05,L.y);
    col=tint*(.02+.05*stave)+acc*hoop*(.25+.6*uBass+.6*uKick)+tint*.04*step(tTop,L.y)+acc*rim*(.5+.8*uBass+1.2*uHat);
    col+=tcol*cov*br*.85*(1.-hoop)*body;
  }
  // (4 Dec) an aircraft lamp on the tip of every antenna: red, blinking on the hat clock, each at its own time
  col+=vec3(1.,.08,.04)*onB*step(bb.x,.5)*step(bb.y-q.y,1.)*smoothstep(170.,90.,t)*conv*step(dl,1.)*(.4+2.6*step(.55,fract(uP5.y*.35+tsd*3.7)));
  if(isP>.5)col=mix(tavg*.25,mix(acc,vec3(1.),.35)*(1.5+.8*uKick),.6*gPa);
  // far towers stand apart: their outlines turn dark with distance (black between the blocks of the city)
  col*=1.-.8*onB*clamp(1.5-min(edU/aw.x,edV/aw.y),0.,1.)*smoothstep(120.,420.,t)*(1.-colo);   // (not the colossi: their outlines are lit)
  // a ray that ran out of steps: that tower's colour in lit and dark bands of floors, never one flat colour
  // (8 Dec, owner: "the center spiral thing is ruined... It used to be so good in the center where it was going and they
  // would twist up"): this is the 2 Dec far end again. Every ray that runs out shows the tower it reached as bands of its
  // floors in its own colour, so down a tube or a spiral the far city goes on as streaks of light that wind round the
  // twist into the middle: lit, never black, never one flat haze (the 5-6 Dec haze and rings are gone)
  float fbx=q.y/(4.*FH)+h21(id),fba=max(aw.y/(4.*FH),1e-3);   // (8 Dec: the floor bands box filtered, so far down the twist they are streaks, not dither)
  float fbI=(floor(fbx+.5*fba)*.65+max(fract(fbx+.5*fba)-.35,0.)-floor(fbx-.5*fba)*.65-max(fract(fbx-.5*fba)-.35,0.))/fba;
  col=mix(mix(tavg,home,.2)*(.18+.25*step(.4,h21(id+3.1)))*(.46+.54*fbI)*(1.+.43*uKick+.6*uP3.z+.24*uHat),col,conv);
  // distance fades toward a dim light of the district's colour (never a white haze, never a black hole)
  vec3 fogc=mix(tavg,home,.6)*.12;   // (8 Dec: the air is blue)
  // (over the top of the fold the air clears: the city curved overhead is the view)
  float fog=(1.-exp(-t*mix(.001,.0007,fr)*(1.+.4*uTension)))*.6*(1.-.6*uM1[0][2]);
  fog*=1.-.55*smoothstep(.2,.8,abs(fw.x));   // (6 Dec, owner: looking left or right the view reaches much further)
  // A longer view from the skyline. Keep the near neon saturated,
  // with progressively darker, cooler faces across successive blocks.
  float depth=smoothstep(85.,235.,ro.y)*smoothstep(70.,560.,t);
  col*=1.-depth*vec3(.54,.48,.36);
  col=mix(col,fogc,fog*hit);
  if(hit<.5)col=fogc+txt*.08;
  // (4 Dec) NIGHT RAIN, a mood that comes with some sections: the city a little darker, the road wet (its letters
  // brighter), and three depths of rain falling slantwise in front, each streak a pixel and a half wide; the highs
  // and the hats light the rain
  float rn=uM1[1][1];
  vec3 rcol=mix(vec3(.55,.7,1.),tavg*2.,.3);
  col*=1.-.18*rn*(1.-isG);
  col*=1.+.22*rn*isG*(1.+uHigh);   // the wet road: its letters a little brighter, the black between them still black
  if(rn>.001){float pxs=px,rC=uM1[1][2],rs=0.;
   vec2 p=vec2(sp.x+sp.y*.16,sp.y);
   vec3 RS=vec3(13.,24.,41.),RV=vec3(2.4,1.7,1.15),RL=vec3(.34,.22,.13),RB=vec3(1.,.7,.45);
   for(int k=0;k<3;k++){
     float sk=RS[k],cI=floor(p.x*sk),fxp=(fract(p.x*sk)-.5)/sk;
     float hh=h21(vec2(cI,float(k)*7.3+1.1));
     float u=fract(p.y*.8+rC*RV[k]+hh*9.);
     float stk=smoothstep(0.,.015,u)*smoothstep(RL[k],RL[k]*.25,u)*step(hh,.6);
     rs+=stk*clamp(.8-abs(fxp)/pxs,0.,1.)*RB[k];
   }
   col+=rcol*rs*rn*(.32+.9*uHigh+.6*uHat+.2*uKick);}
  fragColor=vec4(max(col,0.),0.);
}`;
