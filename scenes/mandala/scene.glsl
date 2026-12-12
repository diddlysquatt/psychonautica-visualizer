const R_MANDALA = `
// palette with its coefficients blended once per pixel: during a palette change the cosine palette itself morphs
// (a hue sweep, never grey), and each lookup costs one cosine; outside a change it equals pal()
vec3 gPa,gPb,gPc,gPd;
vec3 dlS(vec3 c){float mx=max(c.r,max(c.g,c.b)),mn=min(c.r,min(c.g,c.b));float s=(mx-mn)/(mx+1e-5);return mx-(mx-c)*min(max(s,.80)/max(s,1e-3),3.);}
vec3 dlP(float t){return dlS(max(gPa+gPb*cos(TAU*(gPc*t+gPd+uHue)),0.));}
// orbit accumulators shared by the deep (perturbation) phase and the plain phase
float gSt,gSt0,gTr,gTrD,gHit,gHitI;vec2 gW,gWd;
#if HD>=1
// v19: High's render pixel relative to this tier's (High is .78x, the tiers 1, 1.5, 2, 3, 4x): the field's light falloffs use distance in High's pixels, so every tier keeps High's light
float dlK(){return HD<2?.78:(HD==2?.52:(HD==3?.39:(HD==4?.26:.195)));}
// the distance estimate (in pixels) at another point of the plane, for the self-shadow rays: the same two-phase orbit as dlShade, nothing else
float dlQ(vec2 dl,vec2 dz,float px,float mx2){
  float n=floor(uP1.x+.001),D=min(floor(uP3.z),64.),P=max(mod(floor(uP3.w+.001),16.),1.),m2=0.,dzs=0.;
  vec2 c=uP2.xy,z=uP4.xy+dl;
  for(int i=min(int(uTime),0);i<1200;i++){
    float fi=float(i);
    if(fi>=mx2)break;
    bool dp=fi<D;
    vec2 zr=vec2(0.),a=z;
    if(dp){float k=fi-P*floor((fi+.5)/P);zr=k<.5?uP4.xy:(k<1.5?uP4.zw:(k<2.5?uP5.xy:uP5.zw));a=zr+dl;}
    m2=dot(a,a);
    if(m2>1e4){
      float lde=log(.25*sqrt(m2)*log(m2))-log(length(dz)+1e-30)-dzs*2.302585;
      return exp(clamp(lde-log(px),-30.,30.));
    }
    if(dp){
      // All families have n >= 2. The first perturbation step is just a + zr.
      vec2 S=a+zr,bm=zr,am=a;
      for(int m=2;m<8;m++){if(float(m)>=n)break;bm=cmul(bm,zr);am=cmul(am,a);S=cmul(a,S)+bm;}
      dz=n*cmul(am,dz);
      dl=cmul(dl,S);
      if(fi+1.>=D){float k2=D-P*floor((D+.5)/P);z=(k2<.5?uP4.xy:(k2<1.5?uP4.zw:(k2<2.5?uP5.xy:uP5.zw)))+dl;}
    }else{
      // Start with z or z squared. Cubic dust needs no inner power loop.
      vec2 zn1=mix(z,cmul(z,z),step(3.,n));
      for(int j=3;j<8;j++){if(float(j)>=n)break;zn1=cmul(zn1,z);}
      dz=n*cmul(zn1,dz);
      float d2=dot(dz,dz);if(d2>1e16){dz*=1e-8;dzs+=8.;}else if(d2<1e-16){dz*=1e8;dzs-=8.;}
      z=cmul(zn1,z)+c;
    }
  }
  return 0.;
}
#endif
#ifdef PHONE
// While accumulating the stripe and traps, keep the gap for the late orbit.
float dlAcc(vec2 z,vec2 dz,float sd,float ph,float rho,float rhoJ,float it){
  gSt0=gSt;gSt=mix(gSt,.5+.5*sin(sd*atan(z.y,z.x)+ph),.32);
  float l=length(z),invD=inversesqrt(max(dot(dz,dz),1e-30));
  // ring trap measured in screen units (distance in z_k divided by |dz_k|), so its lines stay one pixel sharp at every depth
  float rt=max(rho*1.9,.35),t=abs(l-rt)*invD;
  gTrD=t<gTr?rt*invD:gTrD;gTr=min(gTr,t);
  // critical-point trap: the first time the orbit falls into the disc round 0 marks a pulled-back copy of that disc
  if(gHit<.5&&l<rhoJ){gHit=1.;gHitI=it;gW=z/rhoJ;gWd=dz/rhoJ;}
  return l-rt;
}
// Keep the original chain of complex multiplies, including the square's rounding.
// The tail also needs the squared gap and a padded bound on the squared
// derivative multiplier. Earlier calls discard both.
vec2 dlStep(inout vec2 z,inout vec2 dz,inout float dzs,inout float it,float n){
  float gap=dlAcc(z,dz,uP1.y,uP1.z,uM1[1].x,uM1[2].y,it);
  vec2 zn1=mix(z,cmul(z,z),step(3.,n));
  if(n>=4.){
    zn1=cmul(zn1,z);
    if(n>=5.){
      zn1=cmul(zn1,z);
      if(n>=6.){
        zn1=cmul(zn1,z);
        if(n>=7.){
          zn1=cmul(zn1,z);
          if(n>=8.)zn1=cmul(zn1,z);
        }
      }
    }
  }
  dz=n*cmul(zn1,dz);
  float d2=dot(dz,dz);
  dz*=d2>1e16?1e-8:(d2<1e-16?1e8:1.);
  dzs+=d2>1e16?8.:(d2<1e-16?-8.:0.);
  z=cmul(zn1,z)+uP2.xy;
  it+=1.;
  return vec2(gap*gap,(1.001*n*n)*dot(zn1,zn1));
}
// A repeat can only occur in the bounded part of the set. The derivative
// rescale caps its squared length there at 1e16. Leave extra headroom and
// clamp the bound so even an escaping path cannot overflow this estimate.
void dlBound(vec2 r,float px,inout float h,inout bool safe){
  safe=safe && r.x>2.6*px*px*h;
  h=clamp(h*min(r.y,1e16),1.,1e19);
}
#else
void dlAcc(vec2 z,vec2 dz,float sd,float ph,float rho,float rhoJ,float it){
  gSt0=gSt;gSt=mix(gSt,.5+.5*sin(sd*atan(z.y,z.x)+ph),.32);
  float l=length(z),invD=inversesqrt(max(dot(dz,dz),1e-30));
  // ring trap measured in screen units (distance in z_k divided by |dz_k|), so its lines stay one pixel sharp at every depth
  float rt=max(rho*1.9,.35),t=abs(l-rt)*invD;
  if(t<gTr){gTr=t;gTrD=rt*invD;}
  // critical-point trap: the first time the orbit falls into the disc round 0 marks a pulled-back copy of that disc
  if(gHit<.5&&l<rhoJ){gHit=1.;gHitI=it;gW=z/rhoJ;gWd=dz/rhoJ;}
}
#endif
// hue rotation about the grey axis (the drop's hue sweep); fixed accents use channel swaps, a 120 degree turn about grey
vec3 dlRot(vec3 c,float a){const vec3 k=vec3(.57735);float cs=cos(a),sn=sin(a);return max(c*cs+cross(k,c)*sn+k*dot(k,c)*(1.-cs),0.);}
// mirror visits: n-fold mirror about the screen centre; the wedge turns (fract of uP1.w) to face the set's filaments
vec2 dlFold(vec2 v){float FN=floor(uP1.w);if(FN>1.5){float r=length(v),a=atan(v.y,v.x);float seg=TAU/FN;a=mod(a,seg);a=abs(a-seg*.5)+fract(uP1.w)*TAU;v=r*vec2(cos(a),sin(a));}return v;}
// cathedral: beyond the oculus (radius R0) the plane becomes a rose window. log(z) tiles it into rings of square
// cells (conformal, so every cell is a true square however far out), and each cell holds a medallion that is a
// copy of the whole set; rings counter-rotate, stagger and stream outward. z,dz: point and d/dv in the set's plane,
// replaced by the copy's; cx = (ring, cell along the ring, ring centre's distance from the oculus in rings)
float dlCell(inout vec2 z,inout vec2 dz,out vec2 cu,out vec3 cx){
  float R0=uM2[0].x,rz=length(z);cu=vec2(0.);cx=vec3(0.);
  if(rz<=R0)return 0.;
  float M=uM2[0].y,h=TAU/M,xr=log(rz/R0)/h-uM2[0].z,crg=floor(xr),par=mod(crg,2.);
  float ya=atan(z.y,z.x)/h-(par<.5?uM2[1].x:uM2[1].y)-uM2[1].z*crg;
  cx=vec3(crg,floor(ya),crg+.5+uM2[0].z);cu=vec2(fract(xr),fract(ya))-.5;
  vec2 e=vec2(cos(uM2[2].y),sin(uM2[2].y))*uM2[2].x;
  if(par>.5)e*=uM2[2].z;   // alternate rings hold close-ups of the set instead of the whole of it
  float mr=.45*smoothstep(-.4,.9,cx.z),g=.8+.2*min(dot(cu,cu)/(mr*mr+1e-4),1.);   // dome lens: the centre is magnified
  dz=g*cmul(e,cdiv(dz,z))/h;z=cmul(e,cu*g)+(par>.5&&uM2[2].z<.99?uP4.xy:vec2(0.));   // close-ups sit on the dive's cycle point
  if(dot(cu,cu)>.25)z=vec2(1e3);   // outside the medallion: the lead and tracery need no orbit
  return 1.;
}
// dl: deviation from the repelling cycle we are diving into; dz: dz/dv (both prepared per sample in realm())
vec3 dlShade(vec2 dl,vec2 dz,float px,out float win,out vec2 wl){
  float n=floor(uP1.x+.001),SD=uP1.y,PH=uP1.z;
  // v14: the dive's re-anchor is a self-similar coordinate change (Z -= lnL): the orbit moves by one
  // period, so every orbit-step-based pattern must count unwrapped steps. floor(uP3.w) = period + 16 *
  // re-anchors, so P*Wc added to an orbit step is invariant across the wrap (and unchanged elsewhere).
  float Pw=floor(uP3.w+.001),Wc=floor(Pw/16.);
  // v11: jewel bloom per band (smoothed in JS, packed in the fractions): bass, mids, highs each swell their own
  // generations of the nested critical jewels (generation = orbit step mod 3), so the gems breathe with the music
  vec3 JB=vec3(fract(uP3.w),fract(uP1.x),fract(uM1[2].x));
  vec2 c=uP2.xy;
  float rho=uM1[1].x;
  float D=floor(uP3.z),P=max(mod(Pw,16.),1.);
  gSt=.5;gSt0=.5;gTr=1e9;gTrD=0.;gHit=0.;gHitI=0.;gW=vec2(0.);gWd=vec2(1.);
#if HD>=1
  vec2 dlS0=dl,dzS0=dz;
  float cut=smoothstep(.5,2.5,uDetail);
#endif
  float it=0.,m2=0.,esc=0.,dzs=0.,ld60=0.;vec2 d60=vec2(1.,0.);
  vec2 z=uP4.xy+dl,zp=vec2(0.);
  float Dd=min(D,64.),mx=Dd+160.+160.*clamp(uDetail,.5,16.);
#ifdef PHONE
  // Keep perturbation separate. Only this loop needs the cycle lookup.
  float k=0.;
  for(int i=0;i<64;i++){
    if(it>=Dd)break;
    vec2 zr=k<.5?uP4.xy:(k<1.5?uP4.zw:(k<2.5?uP5.xy:uP5.zw)),a=zr+dl;
    m2=dot(a,a);if(m2>1e4){z=a;esc=1.;break;}
    dlAcc(a,dz,SD,PH,rho,0.,it);
    vec2 S=a+zr,bm=zr,am=a;
    if(n>=3.){
      bm=cmul(bm,zr);am=cmul(am,a);S=cmul(a,S)+bm;
      if(n>=4.){
        bm=cmul(bm,zr);am=cmul(am,a);S=cmul(a,S)+bm;
        for(int m=4;m<8;m++){if(float(m)>=n)break;bm=cmul(bm,zr);am=cmul(am,a);S=cmul(a,S)+bm;}
      }
    }
    dz=n*cmul(am,dz);
    dl=cmul(dl,S);
    k=(k+1.>=P)?0.:k+1.;
    it+=1.;
  }
  if(esc<.5){
    z=(k<.5?uP4.xy:(k<1.5?uP4.zw:(k<2.5?uP5.xy:uP5.zw)))+dl;
    // All detail levels allow at least 60 plain steps. Pairing them keeps
    // loop control out of the common path. Test every point for escape.
    for(int i=0;i<60;i+=2){
      m2=dot(z,z);if(m2>1e4){esc=1.;break;}
      dlStep(z,dz,dzs,it,n);
      m2=dot(z,z);if(m2>1e4){esc=1.;break;}
      dlStep(z,dz,dzs,it,n);
    }
    if(esc<.5){
      // Step 60 fixes the petals. A collapsed derivative still gets the last
      // stripe and trap sample, exactly as in the combined loop.
      m2=dot(z,z);
      if(m2>1e4)esc=1.;
      else{
        ld60=log(length(dz)+1e-30)+dzs*2.302585;d60=dz;
        if(ld60<-12.)dlStep(z,dz,dzs,it,n);
      }
      // A repeat of z and the stripe cannot escape or find a new first
      // jewel. Compare pairs of steps against a recent anchor and advance
      // only by whole periods. Keep the count for band colour and screen
      // derivatives, then run any partial period normally.
      //
      // The ring still depends on dz. Bound its squared length by h, allowing
      // for the rescale of tiny derivatives (at most 1 after rescaling).
      // Only skip if the bound closes on itself and every gap exceeds the
      // ring's 1.6 px support, with margin. Otherwise run the full orbit.
      if(esc<.5 && ld60>=-12.){
        mx=ceil(mx);
        vec2 prior=z;
        float stripe=gSt,h=max(1.,dot(dz,dz)*1.001),h0=h,anchor=it;
        bool safe=true;
        for(int i=60;i<2720;i+=2){
          if(it>=mx)break;
          float period=it-anchor;
          if(period>0. && all(equal(z,prior)) && gSt==stripe && safe && h<=h0){
            it+=period*floor((mx-it+.5)/period);
            if(it>=mx)break;
          }
          if(period>=10.){prior=z;stripe=gSt;h0=h;safe=true;anchor=it;}
          m2=dot(z,z);if(m2>1e4){esc=1.;break;}
          dlBound(dlStep(z,dz,dzs,it,n),px,h,safe);
          if(it>=mx)break;
          m2=dot(z,z);if(m2>1e4){esc=1.;break;}
          dlBound(dlStep(z,dz,dzs,it,n),px,h,safe);
        }
      }
    }
  }
#else
  // one loop, two phases (a single inlined copy of the orbit accumulators keeps the D3D compile small):
  // deep phase (i<D): z = zr + dl with zr re-anchored on the stored cycle every step, so precision is relative to dl;
  // then the plain escape iteration
  for(int i=0;i<2784;i++){
    float fi=float(i);
    // an orbit whose derivative has collapsed by iteration 60 sits in an attracting basin and will never escape
    if(fi>=mx||(fi>Dd+60.5&&ld60<-12.))break;
    bool dp=fi<Dd;
    vec2 zr=vec2(0.),a=z;
    if(dp){float k=fi-P*floor((fi+.5)/P);zr=k<.5?uP4.xy:(k<1.5?uP4.zw:(k<2.5?uP5.xy:uP5.zw));a=zr+dl;}
    m2=dot(a,a);if(m2>1e4){z=a;esc=1.;break;}
    if(fi==Dd+60.){ld60=log(length(dz)+1e-30)+dzs*2.302585;d60=dz;}
    dlAcc(a,dz,SD,PH,rho,dp?0.:uM1[2].y,it);   // v26: no gem hits on the deep (zoom) steps: they shifted generation at each re-anchor (a small skip)
    if(dp){
      // All families have n >= 2. The first perturbation step is just a + zr.
      vec2 S=a+zr,bm=zr,am=a;
      for(int m=2;m<8;m++){if(float(m)>=n)break;bm=cmul(bm,zr);am=cmul(am,a);S=cmul(a,S)+bm;}
      dz=n*cmul(am,dz);
      dl=cmul(dl,S);
      // leaving the deep phase: carry on from the cycle point reached
      if(fi+1.>=Dd){float k2=Dd-P*floor((Dd+.5)/P);z=(k2<.5?uP4.xy:(k2<1.5?uP4.zw:(k2<2.5?uP5.xy:uP5.zw)))+dl;}
    }else{
      // Start with z or z squared. Cubic dust needs no inner power loop.
      vec2 zn1=mix(z,cmul(z,z),step(3.,n));
      for(int j=3;j<8;j++){if(float(j)>=n)break;zn1=cmul(zn1,z);}
      dz=n*cmul(zn1,dz);
      float d2=dot(dz,dz);
      if(d2>1e16){dz*=1e-8;dzs+=8.;}else if(d2<1e-16){dz*=1e8;dzs-=8.;}   // keep |dz| in float range
      z=cmul(zn1,z)+c;
    }
    it+=1.;zp=a;
  }
#endif
  if(esc<.5&&gHitI>Dd+60.5)gHit=0.;
  float cntOff=uM1[0].x,la=uM1[0].y,bloom=uM1[0].z;
  vec3 L=normalize(vec3(cos(la),sin(la),.75));
  vec3 lw=vec3(.2126,.7152,.0722);
  vec3 col=vec3(0.);win=0.;wl=vec2(0.);
  float ldz=ld60,fwl=min(fwidth(ldz)*.35,1.);   // derivative taken in uniform control flow
  // escape-time footprint: where the smooth iteration count changes by more than a band per pixel the dust is
  // sub-pixel, so its per-band hue/stripe variation is replaced by its average instead of aliasing into speckle
  float snA=esc>.5?it-log(max(log(max(m2,1.0001))*.5/log(100.),1e-6))/log(n):it;
  float fsn=fwidth(snA),dAA=smoothstep(.7,3.,fsn);
  // v27: footprint of the orbit-stripe average: where it changes by more than a step per pixel its hue swing is noise
  // v27 (scene one, 10 Dec): a quiet passage (or silence) lifts the floor of the set's light and the glass, so the scene opens
  // full and lit; loud passages are untouched (they are lit by the music)
  float qF=1.-smoothstep(.12,.5,uEnergy);
  vec2 eZ=z/max(length(z),1e-20);float fZa=(abs(dFdx(eZ.x))+abs(dFdx(eZ.y))+abs(dFdy(eZ.x))+abs(dFdy(eZ.y)))/TAU;
  float q,snn;vec3 N=vec3(0.,0.,1.);
  if(esc>.5){
    snn=snA-cntOff;
    float fr=fract(snA);
    float lde=log(.25*sqrt(m2)*log(m2))-log(length(dz)+1e-30)-dzs*2.302585;
    q=exp(clamp(lde-log(px),-30.,30.));
#if HD>=1
    float qL=q*dlK();
#endif
    // Only the quotient direction is needed: z*conj(dz), without dividing by |dz|^2.
    // Scale both operands first so zero/overflowing derivative magnitudes cannot poison lighting.
    vec2 za=z/max(max(abs(z.x),abs(z.y)),1e-20);
    vec2 da=dz/max(max(abs(dz.x),abs(dz.y)),1e-20);
    vec2 grad=cmul(za,vec2(da.x,-da.y));
    vec2 u=grad/max(length(grad),1e-20);       // direction of steepest potential = away from the set
    float stp=mix(gSt0,gSt,fr);
    float lod=smoothstep(.7,3.,q)*(1.-dAA);
    stp=mix(.5,stp,lod);
    // snare: a ripple runs from the set outward across the field lines (a raised ring in the relief plus light)
    float snT=uM1[1].y,snP=27.-snT*58.;
    float rip=exp(-pow((snn-snP)/1.7,2.))*uM1[1].z*exp(-snT*2.2)*(1.-dAA);
    // emboss: the set is a ridge, the stripe ribbons are low welts on the slope
#if HD>=1
    float near=1./(1.+qL*.04);
#else
    float near=1./(1.+q*.04);                 // light lives next to the set; the far basin sinks to black
#endif
    // v12: zoomed out, the far field keeps a share of the light, so the field-line ribbons fill the frame round the set
    float nearO=max(near,.32*smoothstep(.95,.2,uZoom));   // v13: a little more far light, from earlier in the pull (v25: .42 -> .32, more ink zoomed out)
    // v12: the vocal / lead range (presence onsets above the bass onsets, and the presence level when it runs high)
    // lights the field-line ribbons out across the dark basin
    float prs=max(max(uO2.x,uO2.y)-.4*(uO1.x+uO1.y),0.)+.9*max(uB2.x+uB2.y-.9,0.);
#if HD>=1
    float slope=1.5*exp(-qL*.07)+.5*(stp-.5)*near+1.1*rip;
#else
    float slope=1.5*exp(-q*.07)+.5*(stp-.5)*near+1.1*rip;
#endif
    N=normalize(vec3(u*slope,1.));
    float dif=max(dot(N,L),0.);
    float spc=pow(max(dot(reflect(-L,N),vec3(0.,0.,1.)),0.),40.);
    // v25 (owner, 25 Nov: "a bit too much color getting in the way of the detail"): the field-line welts are narrower
    // ribbons with deeper ink between them (stp^3 was a broad soft wash of one hue round the set); crests keep their light
    // the mids and the vocal / lead range swell them back toward their old width (a breathing of shape, not a wash of light)
    float rib=stp*stp*stp;rib=mix(rib*rib*(1.6-.6*rib),rib,.55*min(max(uB1.z+uB1.w-.5,0.)+.7*prs,1.)*uDose);
    // the vocal / lead range runs beads of light along the ribbons, outward from the set (motion, not a wash)
    float bead=.5+.5*cos(TAU*(snn*.5-uMT*.25)-PH*3.);bead*=bead;bead*=bead;
    vec3 alb=dlP(stp*.8+snn*.02*(1.-.85*smoothstep(3.,9.,fsn))+.1);   // v27: sub-pixel dust takes the average hue (its escape time is noise there)
    alb=mix(alb,alb.brg,smoothstep(.62,.92,stp)*lod);   // stripe crests glint in a complementary hue
    col=alb*(.012+rib*(.065+1.35*nearO*(.55+.45*nearO)*(.85+.3*uB2.x+.25*min(prs,1.)+1.6*min(prs,1.)*bead)*(1.-.4*bloom)+.5*min(prs,1.)*bead*(1.-near)))*(.35+.9*dif);   // field-line welts: presence (held back under the drop flash, which turned them into a soft halo)
    col+=mix(alb,vec3(1.),.4)*spc*near*(.5+1.5*rib)*(.8+uHat*1.4+.6*uB2.w);   // glints: hats and air
    float bandW=1./(q*log(n)+1e-3);
    // spectrum on the escape bands: outer rings are the bass, rings hugging the set the treble
    float bx=clamp((snn-1.)/26.,0.,1.);
    float sp=spec(bx);
    float shoulder=nearO*(1.-dAA)*rib;
    col+=alb.brg*shoulder*(.08+.32*sp)*(.30+.70*dif);
    col*=1.-.12*nearO*(1.-rib);
    float splitRib=.5+.5*cos(TAU*(snn*2.+.08*rib));
    col+=alb.gbr*pow(splitRib,5.)*nearO*(1.-rib)*lod*(.05+.20*sp)*smoothstep(.5,2.5,uDetail);
    float bl=abs(fract(snn)-.5);
    float line=smoothstep(1.6*bandW,0.,.5-bl)*smoothstep(.3,.08,bandW);
    vec3 bc=dlP(bx*.7+.55);
    col+=bc*line*(.045+.6*sp*sp*uDose)*(.3+.7*(1.-near));
    col*=1.+line*line*line*(.34+1.0*sp*sp*uDose)*(.25+.75*(1.-near));   // v14: a multiplicative crisp core keeps the wide field linework without washing out its colour
    col+=bc*sp*sp*sp*.14*uDose*exp(-(.5-bl)/(bandW*5.+.004))*smoothstep(.3,.08,bandW);  // each ring glows with its slice of the spectrum
    // a kick launches a wave of light from the set out through the rings (v26: outward, was inward), along the structure
    float kd=(snn-(2.+26.*uKick))/(.1+2.*bandW);
    col+=bc.gbr*exp(-kd*kd)*uKick*uDose*.55*smoothstep(.4,.1,bandW);
    col+=bc.brg*rip*(.25+1.4*line)*smoothstep(.5,.1,bandW);
    // filaments hugging the dust
    // v25: a tighter glow (it hugged the dust 2-3 px wide and merged neighbouring grains into one flat blob); the kick and
    // the bass now swell the filaments (their reach) instead of flooding them with light
    float fK=max(1.-.4*min(uKick*uDose,1.)-.2*uB1.x*uDose-.4*clamp(uB2.z+.6*uO2.z,0.,1.)*uDose,.7);   // highs lengthen the filaments; all together they reach the old width, never past it
    // v27 (10 Dec): a Gaussian core instead of an exponential tail. The tail laid a soft fuzzy halo a few pixels round every
    // cluster of dust (it read as blur); now a strand keeps its width (about 1.5 px at 1152x648) and stops crisply
#if HD>=1
    float fq=qL*.72*fK;
#else
    float fq=q*.72*fK;
#endif
    float fil=exp(-fq*fq);
    // v27: where the dust is finer than a pixel a strand's light is its average over the pixel, not a hit-or-miss sample
    // (that was the lime / purple speckle at 1080p); strands of a pixel and more keep their full contrast
    fil=mix(fil,.6*fil+.1,.5*dAA);
    // sub-pixel dust: hue and glow follow the escape time, so dense dust reads as a glittering nebula, not a sheet
    float gl=.55+.45*cos(snn*.8-uMT*.75-PH*2.5);   // v25: the colour phase (mids, kicks, highs) pushes these bands of light into the dust
    gl=mix(gl*gl,.3,dAA);
    // Use the same hat counter as the satellites. Keep the glint on its inlay through the decay.
    float spk=fract(sin(floor(snn*3.)*12.9898+floor(gSt*23.)*78.233+floor(uM1[2].x)*3.71)*43758.5453);
    spk=smoothstep(.55,.95,spk);
#if HD>=1
    // Average only unresolved hat glitter. Late escape bands carry the
    // flower's inner colour, even where several of them share a pixel.
    spk=mix(spk,.25,.86*dAA);
    fil*=1.+.12*cut*fil;
#endif
    spk*=min(uHat*uDose*1.6,1.2);
    // A kick picks out the cores without lengthening the Gaussian tail.
    col+=dlP(.62+.1*sin(uMT*.15)+.3*sin(snn*.11)+.3*(gSt-.5)*(1.-dAA))*fil*(.25+.9*gl)*(.7+.2*qF+1.1*uB2.z+.7*uO2.z+.68*uKick*uDose+.15*uB1.x*uDose+1.8*spk);
    // v24 the background is a fainter, larger echo of the set itself (it replaces v20's wall of rose tiles): the level sets of the distance
    // estimate, i.e. offset curves of the set's own outline, every half octave from 4 to about 500 px. Close in they ring every grain of
    // dust; further out they merge into ever larger lobes of the same silhouette. Each is a fine deep-toned
    // line on ink; they stream slowly outward with the music. Only where the field is dark, so it never lifts the lit work.
    {
#if HD>=1
      float qe=q*dlK();
#else
      float qe=q;
#endif
      float lq=log2(max(qe,1e-3))-uMT*.05-.2*uB1.y-.2*PH,bi=floor(lq),bf=fract(lq),fwq=1.4427/max(qe,1e-3);   // pass 28 Nov: one line per octave (was every half octave), streaming at half the pace
      float ev=smoothstep(3.,8.,qe)*(1.-smoothstep(240.,640.,qe))*(1.-.7*dAA)*(1.-.8*smoothstep(16.,70.,qe));   // v26: further out the pane lead takes over
      // deep tones only: the palette colour turned so its strongest channel is blue (never yellow / olive), its peak capped at .3 with the hue
      // kept, so a line is at most about a third of the foreground's light. Thin lines on ink, no fills; only where the field is already ink
      vec3 ec=dlP(.3+fract(bi*.382)*.45+snn*.008);
      ec=ec.b>=max(ec.r,ec.g)?ec:(ec.r>=ec.g?ec.gbr:ec.brg);
      ec*=.3/max(max(ec.r,max(ec.g,ec.b)),.05);
      ec=mix(vec3(dot(ec,lw)),ec,.55)*.6;   // pass 28 Nov ("dial back the blue"): the echo lines are a muted, dimmer blue that sits behind the fractal
      float eln=1.-smoothstep(.4*fwq,1.2*fwq,bf);
      col+=ec*eln*(.8+.3*uB1.y+.3*uHat*uDose)*ev*(1.-smoothstep(.03,.16,dot(col,lw)));
    }
    float engR=0.;
    if(q>1. && dAA<1.){
      // v19 engraving on the field (v24: from High up, one level fewer than Native): guilloche lines that follow the external rays of the set, and finer contour lines between the escape bands.
      // Coloured ink: each line first bites the field darker, then adds a palette colour at limited coverage. Each level appears only once its lines
      // sit more than a few pixels apart, so higher tiers show finer engraving and nothing shimmers.
      float phi=atan(z.y,z.x)/TAU+.5;
      for(int j=min(int(uTime),0);j<2+HD;j++){
        float fj=float(j),M=pow(n,fj+2.),gd=abs(fract(phi*M+.5)-.5)/M,fw=max(fZa,1e-6);
        float cl=smoothstep(.22,.08,fw*M)*(1.-smoothstep(1.,1.8,gd/fw));
        cl*=smoothstep(2.5,12.,q)*(1.-dAA);
        engR=max(engR,cl);   // v27: the rays also cut the wide bands' glass below
        cl*=.55+.45*stp;
        vec3 ink=dlP(.28+fj*.21+snn*.02);
        col*=1.-.3*cl;
        col+=ink*cl*(.025+.1*nearO)*(1.+.8*uB2.y+1.2*max(uB2.z-.3,0.)*uDose);   // v25: the highs light the engraving (thin lines, not a fill)
      }
      float cM=2.;
      for(int j=min(int(uTime),0);j<1+HD/2;j++){
        float fsp=max(fsn*cM,1e-5),gc=abs(fract(snA*cM+.5)-.5),cn=smoothstep(.2,.07,fsp)*(1.-smoothstep(.9,1.7,gc/fsp));
        cn*=smoothstep(1.,6.,q)*(1.-dAA);
        col*=1.-.32*cn;
        col+=dlP(.55+.2*float(j)+snn*.03)*cn*(.03+.12*nearO);   // v25: the field's engraving a little quieter (deep in the dive it formed a regular net)
        cM*=2.;
      }
    }
    {
      // pass 28 Nov (owner: "dial back the blue colors ... so it doesn't get in the way of the details"): field light whose
      // hue leans blue, away from the filaments, loses some saturation and a quarter of its light; the filaments keep theirs
      float bmx=max(col.r,col.g),bb=clamp((col.b-bmx)/(col.b+1e-3),0.,1.)*(1.-min(fil*1.5,1.));
      col=mix(col,vec3(dot(col,lw)),.45*bb)*(1.-.25*bb);
    }
    // Below the first pane the glass weight is zero.
#if HD>=1
    if(qL>1.5){
#else
    if(q>1.5){
#endif
      // v26 (8 Dec, owner: "a lot of blackness ... it'll be almost black through the entire thing"): the outside is stained
      // glass, like the basins inside. Panes lie between the set's equipotentials (two or three per escape band, so they
      // shrink toward the set and the field has structure at every zoom), cut along the field lines into cells; each pane
      // glows toward its inner edge with dark lead round it. Deep colour, darker than the boundary, never black. A kick sends
      // a wave of colour out from the set through the panes, a drop or an impact a bigger one; the bass swells their glow.
#if HD>=1
      float qp=q*dlK();
#else
      float qp=q;
#endif
      // v26b (owner: the panes must stay a filler, never objects; a fold turned single panes into pairs of eyes): no cells
      // any more, only flowing bands along the equipotentials, narrower, with a soft lead and a hue that flows from band to
      // band instead of jumping, so no single closed shape stands out even when a fold mirrors them; the hue is a deep
      // jewel version of the palette (saturated, gold deepened to amber so it never reads olive), well below the set
      float kP=n<4.5?3.:4.;
      float pr=snn*kP-uMT*.04-PH*.15,pF=fract(pr);
      float fwp=max(fsn*kP,1e-5),lodP=smoothstep(.55,.18,fwp);
      float dP=min(pF,1.-pF)/fwp;
      // bands wider than about 60 px (far from the set) melt into a smooth gradient: no lead, no glow edge, so a fold
      // cannot mirror one wide band into a lens or an eye
      float bigB=smoothstep(.016,.004,fwp);
      float lead=mix(1.,.5+.5*smoothstep(.35,1.25,dP),lodP*(1.-bigB));
      float gP=mix(.42,.25+.75*pow(pF,1.6-.7*min(uB1.x*uDose,1.)),lodP*(1.-.85*bigB));   // each band glows toward the set; the bass widens the glow
      vec3 pc=dlP(.045*pr+.45*sin(.035*pr+PH*.3)+.31);
      pc=max(pc,0.);pc/=max(max(pc.r,pc.g),max(pc.b,1e-3));pc*=pc;
      pc.g-=.5*max(min(pc.r,pc.g)-pc.b,0.);
      // v27 (10 Dec: "no large area a dim smooth gradient"): a band wider than about 12 px holds four finer bands, and each of
      // those four more once they are wide enough. Every fine band glows toward the set behind its own fine lead (about 1.5 px,
      // faded out by its pixel footprint so it never shimmers) with a thin lit inlay on its dim side; alternate fine bands
      // are cut from a second ink, and the set's rays (the engraving above) cross them. All lines and bands, no closed cells.
      float wideB=smoothstep(.1,.03,fwp);
      float s1=pr*4.,f1=fract(s1),w1=fwp*4.,v1=smoothstep(.22,.09,w1)*wideB;
      float l1=(1.-smoothstep(.6,1.5,min(f1,1.-f1)/w1))*v1;
      float i1=(1.-smoothstep(.35,1.,abs(f1-2.6*w1)/w1))*v1;
      float s2=pr*16.,f2=fract(s2),w2=fwp*16.,v2=smoothstep(.22,.09,w2)*wideB;
      float l2=(1.-smoothstep(.6,1.4,min(f2,1.-f2)/w2))*v2;
      gP=mix(gP,.27+.5*pow(f1,1.3)*(.82+.18*f2),v1);
      vec3 pc2=dlP(.045*pr+.45*sin(.035*pr+PH*.3)+.64);
      pc2=max(pc2,0.);pc2/=max(max(pc2.r,pc2.g),max(pc2.b,1e-3));pc2*=pc2;pc2.g-=.5*max(min(pc2.r,pc2.g)-pc2.b,0.);
      float alt=v1*step(.5,fract(floor(s1)*.5));
      vec3 pcI=pc;   // the inlay keeps the band's first ink
      pc=mix(pc,pc2*.85,alt);
      lead*=(1.-.62*l1)*(1.-.25*l2)*(1.-.22*engR*wideB);
#if HD>=1
      // Cut the shadow side of the leading, then catch the moving light on
      // its opposite lip. Follow the existing subdivisions as they resolve.
      float edge0=(1.-smoothstep(.18,.94,abs((1.-pF)/fwp-1.45)))*(1.-v1);
      float edge1=(1.-smoothstep(.18,.94,abs((1.-f1)/w1-1.55)))*v1;
      float edge2=(1.-smoothstep(.18,.94,abs((1.-f2)/w2-1.45)))*v2;
      float lip=max(edge0+edge1,.72*edge2)*cut*(1.-smoothstep(.085,.18,fwp));
      float face=.5+.5*dot(u,L.xy);
      lead*=1.-cut*(.34*l2+.18*l1+.25*(1.-lead));
      gP*=1.+lip*(.12+1.25*face*face);
#endif
      // hats: a few of the inlays flash along their whole length (a different few on each hat)
      float hs=step(.72,h11(floor(s1)*1.618+floor(uM1[2].x)*7.31));
      float wv=snn-(2.+26.*uKick),wB=snn-(2.+30.*bloom);
      float pulse=exp(-wv*wv/(.6+.4/kP))*uKick*uDose+1.6*exp(-wB*wB/1.5)*bloom*(1.-.5*bloom);
      float pane=(.03+.36*gP)*(.75+.25*qF+.35*uB1.x*uDose)+.4*pulse*gP;
      vec3 pcol=pc*pane*lead+pc.brg*rip*(1.-lead)*1.2;   // the snare's ripple lights the lead as it passes
      pcol+=mix(pcI,vec3(1.),.15)*i1*(.07+.05*uB2.y+(.24+.68*hs)*uHat*uDose);
      pcol+=pcI.gbr*l1*uKick*uDose*.41;   // the kick lights the fine lead of the wide bands (a crisp pulse, not a wash)
      float wP=smoothstep(1.5,16.,qp)*(1.-.5*dAA);   // v26: panes reach in between dense dust (was 3 to 40 px)
      col+=pcol*wP*(1.-smoothstep(.05,.28,dot(col,lw)));
    }
#if HD>=1
    {
      // v19: real relief shadow. The relief above is a height field (the set is a ridge, slope 1.5 exp(-.07 q)); a ray is marched toward the light across it,
      // each step re-iterating the orbit at that point. Light only falls away (never adds), so filaments stand up off the field with crisp cast shadows.
      float det=clamp(uDetail,.5,16.),H0=21.4*exp(-min(qL,300.)*.07),kP=px/dlK(),res=1.,tE=L.z/max(length(L.xy),1e-3);
      int ns=int(2.+2.6*det);
      vec2 Ld=normalize(L.xy);
      float tMax=max(H0/tE*1.15,3.);
      for(int j=min(int(uTime),0);j<28;j++){
        if(j>=ns)break;
        float f=(float(j)+.6)/float(ns),ts=1.2+(tMax-1.2)*pow(f,1.6);
        // Even a ridge at maximum height cannot cast a shadow past this step.
        if(H0+ts*tE>=21.8)break;
        float qS=dlQ(dlS0+cmul(dzS0,Ld*ts*kP),dzS0,px,Dd+60.+30.*det);
        float hS=21.4*exp(-min(qS*dlK(),300.)*.07),over=hS-H0-ts*tE;
        res=min(res,1.-smoothstep(-.4,1.1+.1*ts,over));
        if(res<.02)break;
      }
      col*=mix(.45,1.,res);
    }
#endif
  }else{
    // never escaped: right on the set (or deep in an attracting basin)
    float bsn=smoothstep(9.,5.,ld60);vec3 colS=dlP(.62+.1*sin(uMT*.3)+.3*sin((it+P*Wc)*.11))*(.2+.34*gSt);   // v25: unwrapped, so the endless dive's re-anchor cannot shift it
    if(bsn>.001){
      // attracting basin: dz vanishes on every preimage of the critical point, so log|dz| and arg dz draw
      // a flower of nested rings and n-1 petals round each of those hearts; the basin becomes stained glass,
      // and each ring is a pane that looks back into the whole last frame (log-polar Droste nesting)
      float ld=ldz;
      float ad=atan(d60.y,d60.x);
      float fw=fwl;                             // fade the rings and petals once they crowd below a pixel
      float lr=ld*.35-uMT*.1;
      float rings=mix(fract(lr),.5,smoothstep(.15,.5,fw));
      float pet=mix(.5+.5*cos(ad*2.+ld*.6),.5,smoothstep(.2,.6,fw));
      float pane=floor(lr);
      vec3 b=dlP(.55+pet*.12+fract(pane*.37)*.3);
      b=b*b*1.4;
      float lead=smoothstep(.0,.06,rings)*smoothstep(1.,.94,rings);    // dark lead between the panes
      float glow=smoothstep(.0,.7,rings);                               // each pane brightens toward its inner edge
      col=b*(.02+.45*glow*glow*glow)*lead*(.5+.7*pet)+dlP(.75+pet*.2)*pow(pet,10.)*.35*lead*glow;
      // v24 a wide ring is no flat field: it holds the next generations of rings (log|dz| at 3x and 9x the rate) and finer spiral veins,
      // each drawn as a fine ink line once it is resolved, with a thin lit inlay beside it
      for(int k=min(int(uTime),0);k<2;k++){
        float sk=k==0?3.:9.,fk=fw*sk,rk=fract(lr*sk),dk=min(rk,1.-rk),vk=smoothstep(.16,.05,fk);
        float lk=(1.-smoothstep(.5*fk,1.4*fk,dk))*vk,ik=(1.-smoothstep(1.4*fk,2.6*fk,abs(rk-2.*fk)))*vk;
        float vv=abs(sin(ad*(2.*sk)+ld*.6*sk)),lv=(1.-smoothstep(0.,.18*sk*fk,vv))*vk*.6;
        col*=1.-.6*max(lk,lv)*lead;
        col+=dlP(.3+fract(floor(lr*sk)*.29)*.4)*ik*.12*lead*(1.+.8*uB1.y+2.5*uKick*uDose+1.5*uHat*uDose+.8*uB2.w);
      }
      col*=1.+.4*uKick*uDose*lead;   // the kick pumps the basin's glass (the glazing it replaces did)
      col+=dlP(.15+pane*.11)*(1.-lead)*1.1*(1.+uKick+.5*uB1.w);
      float rr=exp(-(1.-rings)*1.6);
      wl=rr*vec2(cos(ad),sin(ad));
      win=.3*lead*glow*(1.-smoothstep(.2,.6,fw))*bsn;
      col=mix(colS,col,bsn);
    }else{
      // on the set itself (or a slow parabolic orbit): the same filament glow as the dust next to it, not a flat sheet
      col=colS;
    }
    q=0.;snn=it+P*Wc;   // v14: unwrapped so the re-anchor cannot shift on-set colour
  }
  // ring trap: pulled-back circles around every grain of dust
  float tpx=gTr/px,tsz=gTrD/px;
#if HD>=1
  // Keep the extra midrange light and dark seat on glass. Inside the
  // flower, keep the original fine wire and leave the filigree clear.
  float glass=smoothstep(1.,5.,q);
  col*=1.-.52*cut*smoothstep(7.,21.,tsz)*(1.-smoothstep(.65,1.98,tpx))*glass;
  float ringLight=.2+.6*(uB1.z+uO1.z)+glass*(.2*uB1.z+.12*uO1.z);
#else
  float ringLight=.2+.80*uB1.z+.72*uO1.z;
#endif
  col+=dlP(.15+gSt*.4).brg*smoothstep(1.6,.2,tpx)*smoothstep(1.5,5.,tsz)*ringLight;
  // critical jewels: every pulled-back copy of the disc round 0 becomes a domed gem whose heart is a window
  // in glass visits the attracting basin is tiled the same way: every basin orbit falls into the disc at last, so its
  // panes become nested generations of jewels (large hearts, rings of smaller gems toward the filaments)
  // A satellite below the twinkle threshold has neither glass nor a window.
  // Skip its ornament, keeping the saturation of the basin underneath it.
  if(gHit>.5 && length(gWd)*px<.91){
    // critical jewels: every pulled-back copy of the disc round 0 is a cut gem (table, crown facets, girdle)
    // whose table is a window onto the whole last frame, so the mandala nests inside its own jewels forever
    // v11: each generation of gems (orbit step mod 3) blooms with its band: bass, mids, highs (smoothed in JS); at rest
    // the cut gem is a little smaller than its trap disc, so the bloom grows it into the disc and never past it
    float gj=mod(gHitI+P*Wc,3.);vec3 gsel=vec3(step(gj,.5),step(abs(gj-1.),.5),step(1.5,gj));
    float gsc=.84+.16*dot(gsel,JB);gW/=gsc;gWd/=gsc;
    float fw=max(px*length(gWd),1e-8);                 // pixel size in jewel units
    float rpx=1./fw;
    float rr=length(gW),ja=atan(gW.y,gW.x);
    float edge=smoothstep(1.,1.-2.*fw,rr);
    float vis=smoothstep(2.,7.,rpx);
    vec3 jn=normalize(vec3(gW*1.15,sqrt(max(1.-rr*rr,0.))+.08));
    // The escape-potential gradient already describes true Julia filaments.
    // Use that relief inside the large facets instead of leaving a smooth dome.
    float orbitRelief=(1.-smoothstep(.68,.92,rr))*(1.-smoothstep(.8,4.,q))*vis;
    jn=normalize(jn+vec3(N.xy*orbitRelief*.55,0.));
    float jd=max(dot(jn,L),0.),js=pow(max(dot(reflect(-L,jn),vec3(0.,0.,1.)),0.),70.);
    // v14: dispersive fire in the outer crown: the fresnel rim splits into a second, hue-shifted band
    float dsp=smoothstep(.3,.98,rr)*(.25+.75*abs(sin(ja*3.+rr*7.)));
    float fres=pow(1.-jn.z,2.);
    vec3 jc=dlP(.45+rr*.3+snn*.015)*(.06+.7*jd)*(1.-.6*smoothstep(.6,.2,rr))+dlP(.8+rr*.5).gbr*fres*.6+vec3(1.)*js*(1.2+2.*uHat)*(.35+.65*esc);
    jc+=dlP(.72+rr*.6+.1*sin(ja*3.))*(.10+.9*fres)*dsp*.4;   // v14: dispersive rim fire (v26: about half, so the rim is a line, not a band)
    // The large jewel faces are engraved rather than empty smooth domes. The same
    // inversion-fold ornament resolves into finer self-similar inlays as pixels permit.
    float jewelDetail=orn(gW*3.6+vec2(.17,.31),fw*3.6,.13*snn+uSeed.y);
    float annulus=smoothstep(.16,.3,rr)*(1.-smoothstep(.78,.95,rr));
    float facetCuts=1.-smoothstep(.025,.025+max(fw*2.,.002),abs(sin(ja*(2.*n+2.)+rr*5.)));
    // v14: a second, finer crown generation: an inner inlay bezel and a star burst inside the table, so a
    // large gem reads as a cut stone with several tiers instead of one smooth bevel
    float inlay2=smoothstep(2.2*fw+.012,0.,abs(rr-.62));
    float star2=pow(.5+.5*cos(ja*(4.*n+4.)+rr*11.),8.);
    vec3 engraving=dlP(.14+snn*.013+rr*.27);
    jc+=engraving*jewelDetail*annulus*(.18+.65*spec(clamp(rr,0.,1.))*uDose+.25*uHit+.3*uB1.w);   // medallion engraving: mids
    jc+=engraving*facetCuts*annulus*(.03+.45*uHat+.35*uO2.w);   // hats and air make the facets sparkle
    jc*=1.+inlay2*annulus*(.10+.26*uB2.z+.20*uO2.w);             // v14: inner bezel inlay (multiplicative: keeps the gem colour)
    jc*=1.+star2*annulus*(.06+.35*uHat);                         // v14: star burst in the crown
#if HD>=1
    {
      // v19: the large gems get a real brilliant cut: table, star and bezel facets, each with its own plane normal, shading and palette colour, with fine dark lead
      // on the facet edges. Replaces the smooth dome by a mix (never an add), so it keeps the gem's colour. Higher tiers split the crown facets further.
      float cutV=smoothstep(10.,34.,rpx),ring=smoothstep(.1,.16,rr)*(1.-smoothstep(.9,.97,rr));
      if(cutV*ring>.002){
        float fmA=2.*n+2.;
#if HD>=2
        fmA*=2.;
#endif
        float zone=rr<.5?0.:(rr<.74?1.:2.),fm=fmA*(zone<.5?.5:1.);
        float cc=ja/TAU*fm+.25*zone,ci=floor(cc),cf=fract(cc)-.5,angC=(ci+.5-.25*zone)/fm*TAU;
        float tilt=zone<.5?.2:(zone<1.5?.6:1.05),seedF=fract(ci*.618+zone*.37);
        vec3 fN=normalize(vec3(cos(angC)*tilt,sin(angC)*tilt,1.));
        float fD=max(dot(fN,L),0.),fS=pow(max(dot(reflect(-L,fN),vec3(0.,0.,1.)),0.),24.);
        vec3 fC=dlP(.1+.13*zone+.5*seedF+snn*.013)*(.12+1.05*fD)+dlP(.72+.2*zone).gbr*fS*(.5+1.5*uHat+.8*uO2.w);
        float eS=(.5-abs(cf))*TAU/fm*rr,eZ2=min(abs(rr-.5),abs(rr-.74)),eM=min(eS,eZ2),eW=max(fw*1.6,.004),eL=1.-smoothstep(eW*.4,eW*1.4,eM);
        jc=mix(jc,fC,.72*ring*cutV);
        jc*=1.-.75*eL*ring*cutV;
#if HD>=3
        // a fine star inside the table, drawn with the same dark lead
        float tA=abs(fract(ja/TAU*fm*2.)-.5)*TAU/(fm*2.)*rr,tL=(1.-smoothstep(eW*.4,eW*1.3,tA))*smoothstep(.12,.18,rr)*(1.-smoothstep(.42,.5,rr))*smoothstep(.0035,.0018,fw);
        jc*=1.-.55*tL*cutV;
#endif
      }
    }
#endif
    // Preserve the resolved Julia orbit in the jewel table rather than replacing
    // it wholesale with smooth glass. The outer bevel still supplies its form.
    float tableCoverage=smoothstep(.86,.55,rr)*vis;
    float huge=smoothstep(120.,420.,rpx);   // v25: a gem filling much of the frame shows more of the detail it holds, less flat glass
    jc=mix(jc,jc*.32+col*.95,tableCoverage*(.65+.25*huge));
    float girdle=smoothstep(1.6*fw+.005,0.,abs(rr-.93));   // v26: a crisp thin girdle (was a thick coloured band)
    jc+=dlP(.15+snn*.02)*girdle*(.35+.9*uKick+.4*uO1.w);
#if HD>=1
    // A recessed hairline and its reflected edge inside the existing girdle.
    // Small satellites have no room for the cut.
    float rim=(.93-rr)*rpx,bezel=cut*smoothstep(18.,48.,rpx);
    jc*=1.-.72*bezel*(1.-smoothstep(.36,1.32,abs(rim-2.05)));
    jc+=engraving*bezel*(1.-smoothstep(.2,1.,abs(rim-3.54)))*(.11+.58*jd*jd);
#endif
    // each generation of gems flares on its own band's onsets (bass / mids / highs, as their size breathes in JS)
    float ob=dot(gsel,vec3(max(uO1.x,uO1.y),max(uO1.z,uO1.w),max(uO2.y,uO2.z))),lb=dot(gsel,vec3(uB1.y,uB1.w,uB2.z));
    jc*=1.+.8*ob+.25*lb;jc+=mix(engraving,vec3(1.),.3)*girdle*1.2*ob;
    // The table shows genuine Julia potential/filaments; only its outer bevel
    // strongly replaces the field with glass. Native detail must remain visible.
    // v26: the glass covers only a narrow outer bevel; inside it the field and the set show through (the gems no longer sit
    // over the detail as flat coloured discs)
    float materialCoverage=(.05+.55*smoothstep(.66,.92,rr))*(1.-.3*huge*(1.-smoothstep(.86,.95,rr)));
    col=mix(col,jc*(1.+.4*bloom),edge*vis*materialCoverage*(.55+.45*esc));
    win=smoothstep(.8,.7,rr)*vis*smoothstep(8.,24.,rpx)*.28;
    wl=gW/.75;
    // hats: satellites too small to cut (1-7 px) twinkle; each hat lights a different generation of them
    float tw=step(.62,h11((gHitI+P*Wc)*7.13+floor(uM1[2].x)*1.618));
    col+=mix(engraving,vec3(1.),.4)*smoothstep(1.1,2.2,rpx)*(1.-vis)*max(1.-rr*rr,0.)*(.15+tw*uHat*2.6*uDose);
  }
  if(esc<.5 && gHit>.5)col=dlS(col);
  // the engine already flashes the drop; the realm eases off for that instant so the hit stays in colour, not white
  vec3 o=col*(1.+uKick*.12*uDose)*(1.-.3*bloom*bloom);
  // pass 28 Nov ("make sure the fractals and the details aren't getting drowned out by the colors and glow"): a soft knee
  // on the brightest light (above about 1.2 it grows at a third of the rate, hue kept), so the shared glow pass has less
  // flat light to spread over the fine edges next to it; edges keep their contrast because only the peaks are pressed
  float oL=dot(o,vec3(.2126,.7152,.0722));
  // In the hush before an impact, energy can stay high even as the current level
  // falls. Recover colour in the shaded glass while leaving the bright lead alone.
  float low=2.*fract(uP3.z),shade=max(1.-3.8*oL,0.);
#if HD>=1
  // Recover the coloured faces in a quiet passage. Leave the ink between
  // them dark, including where the kaleidoscope repeats the same gap.
  float peak=max(o.r,max(o.g,o.b));
  float faceLight=smoothstep(.17,.33,peak);
  float deep=smoothstep(.4,.72,low),recovery=low*shade*shade;
  o*=mix(.78+deep*(.22+3.*recovery),1.+(6.55-2.35*deep)*recovery,faceLight);
#else
  o*=1.+2.25*low*shade*shade;
#endif
  return o*min(1.,(1.2+max(oL-1.2,0.)*.35)/max(oL,1e-4));
}
// the cathedral's glass and tracery, drawn once per pixel over the averaged orbit samples
vec3 dlCathedral(vec3 col,float cat,vec2 cu,vec3 cx,float cpu,float oc){
  float par=mod(cx.x,2.),sd=step(0.,cu.x),bn=cx.x+sd,pb=mod(bn,2.);
  vec3 rc=dlS(max(gPa+gPb*cos(TAU*(gPc*(.12+.33*par+.05*cx.x)+gPd+uHue)),0.))*1.2;rc=par>.5?rc.gbr:rc;
  // medallions open like irises as their ring leaves the oculus; each is a glass dome, darker toward its rim (deep
  // black between the copy's filaments); mids light the rims, a kick flashes the ring its wave has reached. Between
  // them: leading on the cell edges and a jewel where the cells meet (hats make them glint)
  vec2 ac=abs(cu);
  float r=length(cu),em=smoothstep(-.4,.9,cx.z),mr=.45*em,rd=abs(r-mr-.012);
  // corner jewels sit on a ring boundary: both halves take the outer ring's cell lattice and the boundary's own
  // colour and size, so each jewel is one whole gem
  vec2 jq=vec2(cu.x+.5-sd,fract(cu.y+.5+sd*((par<.5?uM2[1].x-uM2[1].y:uM2[1].y-uM2[1].x)-uM2[1].z))-.5);
  float cj=length(jq),jr=.08*smoothstep(-.4,.9,bn+.5+uM2[0].z);
  vec3 jc=dlS(max(gPa+gPb*cos(TAU*(gPc*(.12+.33*pb+.05*bn)+gPd+uHue)),0.))*1.2;jc=pb>.5?jc.brg:jc.gbr;
  float kw=cx.z-1.-5.*(1.-min(uKick,1.)),jin=smoothstep(jr+cpu,jr-cpu,cj);
  vec3 add=(rc+.2)*smoothstep(.008+cpu,.008-cpu*.5,rd)*em*(.25+.7*uB1.w+uO1.w+1.4*exp(-kw*kw)*uKick)
          +jc*jin*(.15+.85*smoothstep(jr,0.,cj))*(.5+.6*uB2.y+1.5*uHat)
          +mix(jc,vec3(1.),.3)*jin*smoothstep(.45*jr+cpu,0.,length(jq+jr*vec2(.38,-.3)))*(.6+1.5*uHat)
          +rc*smoothstep(cpu*1.5,0.,.5-max(ac.x,ac.y))*.3*em;
  // glass depth: the dome catches the rose's light on its oculus side (a broad sheen and a fine crescent) and its
  // far rim falls into shadow
  vec2 hp=cu+mr*vec2(.42,-.22);
  float ins=smoothstep(mr+cpu,mr-cpu,r),cres=smoothstep(cpu*2.+.006,0.,abs(r-.88*mr))*smoothstep(.1,-.6,cu.x/(r+1e-4));
  vec3 gl=rc*(exp(-dot(hp,hp)/(.05*mr*mr+1e-5))*.22+cres*.55)*em*ins;
  // v14: the large medallion glass was the flattest area in the wide and folded views. Add nested analytic
  // tracery (radial flutes, concentric inlay rings, a bead filigree) anti-aliased against the cell-space
  // footprint cpu, so it fades to its average when sub-pixel and costs no extra loop.
  float ca=atan(cu.y,cu.x),cr=length(cu);
  float fl=pow(.5+.5*cos(ca*uM2[0].y*1.5-cx.x*2.1+uMT*.02),6.);
  float ri=pow(.5+.5*cos(cr*24./max(mr,.05)-cx.x*1.3),4.);
  vec2 bp=vec2(ca*uM2[0].y*2.5,cr*18./max(mr,.02)),bf=fract(bp)-.5;
  float bd=smoothstep(.11,.045,dot(bf,bf))*step(.62,h21(floor(bp)+cx.xx));
  float aa=smoothstep(.007,.0018,cpu),rim=smoothstep(mr*.35,mr*.9,r);
  // v14: the tracery is applied multiplicatively (a brightness/hue modulation of the glass), so it adds
  // visible inlay without washing the saturation out of a large dome; only the crests add a little colour.
  float tra=(.55*fl+.5*ri+.45*bd)*aa*ins*rim;
  add+=rc*tra*.30;
  float crown=smoothstep(.40,.60,r/max(mr,.01))*(1.-smoothstep(.77,.89,r/max(mr,.01)));
  float beadRelay=pow(.5+.5*cos(ca*6.-uMT*.21+cx.y),4.);
  add+=mix(rc,jc,.5)*crown*aa*ins*(bd+.30*fl)*beadRelay*(.20+.54*uB1.w);
  col=mix(col,(col*ins*(.7+.3*em)*(.45+.55*smoothstep(mr,.4*mr,length(cu+mr*vec2(.18,0.))))+gl+add)*(1.+1.35*tra),cat);
  // the oculus: a fine double ring where the central rose meets the cathedral (the bass breathes in it)
  return col+rc*(smoothstep(1.4,.3,oc)+.5*smoothstep(1.2,.2,abs(oc-4.)))*(.35+.9*uB1.x+.8*uO1.x)*step(uM2[0].x,9e3);
}
void realm(){
  gPa=mix(uPa,uQa,uPalT);gPb=mix(uPb,uQb,uPalT);gPc=mix(uPc,uQc,uPalT);gPd=uPd+(fract(uQd-uPd+.5)-.5)*uPalT;   // phases take the short way round
  vec2 v=dlFold(scr()/uZoom);
  float px=1./(uRes.y*uZoom);
  // the pixel's point in the set's plane; in the cathedral it is replaced by the medallion copy's point, found once
  // per pixel (sub-samples step along the copy's own derivative). The deep phase is an exact identity for any
  // deviation, so a copy simply rides it as dl = z - cycle point.
  vec2 dl0=cmul(uP2.zw,v)+uP3.xy,z=uP4.xy+dl0,dz=uP2.zw,cu;vec3 cx;
  float oc=abs(length(z)-uM2[0].x)/(length(dz)*px);
  float cat=dlCell(z,dz,cu,cx),cpu=px*length(dz)/(uM2[2].x*(mod(cx.x,2.)>.5?uM2[2].z:1.));
  if(cat>.5)dl0=z-uP4.xy;
  // Structural quality extends the escape orbit to 2720 iterations. Sub-pixel dust is filtered against the pixel
  // footprint inside dlShade; supersampling comes from the engine's Cinema..Offline resolutions (a per-pixel probe
  // loop here doubled the D3D compile time, which the cathedral needed instead).
#if HD>=1
#if HD>=5
#define DL_NS 4
#elif HD>=3
#define DL_NS 3
#else
#define DL_NS 2
#endif
  float win=0.;vec2 wl=vec2(0.);vec3 col=vec3(0.);
  // As in the shadow loop, keep one copy of the orbit in the D3D program.
  // The uniform start is zero throughout a visit, including the warm-up.
  for(int s=min(int(uTime),0);s<DL_NS;s++){
#if DL_NS==2
    vec2 so=s==0?vec2(.25,.25):vec2(-.25,-.25);
#elif DL_NS==3
    vec2 so=s==0?vec2(-.3,-.12):(s==1?vec2(.08,.32):vec2(.24,-.22));
#else
    vec2 so=s==0?vec2(.125,.375):(s==1?vec2(-.375,.125):(s==2?vec2(.375,-.125):vec2(-.125,-.375)));
#endif
    float w1;vec2 l1;
    col+=dlShade(dl0+cmul(dz,so*px),dz,px,w1,l1);win+=w1;wl+=l1;
  }
  col/=float(DL_NS);win/=float(DL_NS);wl/=float(DL_NS);
#else
  float win;vec2 wl;
  vec3 col=dlShade(dl0,dz,px,win,wl);
#endif
  // Inside the oculus only the two rim lines contribute. Beyond their last
  // pixel of coverage the full tracery would be mixed out again.
  if(cat>.5 || oc<5.21)col=dlCathedral(col,cat,cu,cx,cpu,oc);
  // the engine's instant hue jump on a drop arrives here as a hue sweep over ~half a second instead of a cut
  if(abs(uM1[2].z)>.002)col=dlRot(col,uM1[2].z*TAU);
#if HD>=1
  // Finish the saturation in the displayed hue so the sweep cannot grey the cores.
  {float cL=dot(col,vec3(.2126,.7152,.0722));col=max(cL+(col-cL)*(1.055+.02*float(HD)),0.);}
#endif
  fragWin=vec4(wl*.5+.5,0.,1.);
  fragColor=vec4(col,win);
}
`;
