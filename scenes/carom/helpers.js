// The score runs in song time. Shape changes interpolate the positions
// of the existing parts, including the balls already in the air.
function caromInit(s) {
  return {
    feed:[s[1]*8,s[2]*8], drive:[0,0], velocity:[0,0], bank:s[0]>.5?1:0,
    load:0, wind:0, split:0, arrival:0, open:0, clap:0, kick:1, snare:1,
    wheel:s[0], roller:s[2], ratchet:s[3], lift:.18+.42*s[3], looping:false, tick:0, vane:0,
    job:0, age:0, turns:0, volley:0, quiet:0, fault:0, hold:0,
    lap:0, sign:s[1]>.5?1:-1, riders:new Float32Array(9)
  };
}

// A stadium belt. Its parameter is distance, so the carrier neither
// pauses nor jumps where either semicircle meets a straight.
function caromCarrier(c) {
  const r=145, h=682-459*c.quiet, arc=Math.PI*r;
  if(!c.looping)return [0,682-c.lift*1364,c.lift*44,c.sign];
  const s=c.lift*(4*h+2*arc);
  let x=0,y=h-s;
  if(s>2*h && s<=2*h+arc) {
    const a=(s-2*h)/r;
    x=r*(1-Math.cos(a)); y=-h-r*Math.sin(a);
  } else if(s>2*h+arc && s<=4*h+arc) {
    x=2*r; y=s-3*h-arc;
  } else if(s>4*h+arc){
    const a=(s-4*h-arc)/r;
    x=r*(1+Math.cos(a)); y=h+r*Math.sin(a);
  }
  return [c.sign*x,y,s/31,c.sign];
}

// Three marked cups per inside wheel. For each pin, use the very same
// wheel angle for approach, capture and escape. No sample-and-hold at
// the handoff, even when the midrange changes the rotation speed.
function caromRiders(c) {
  const a=c.riders;
  for(let j=0;j<3;j++){
    const pin=1+5*j;
    const f=(c.wheel-pin/16-.25+3.5)%1-.5;
    let x=230-166*Math.sin(2*Math.PI*f), y=446-166*Math.cos(2*Math.PI*f);
    if(f<0){
      // Ease into the cup tangent at the crown.
      const t=Math.min(1,-f/.243);
      x=230+254*t*(1-t)+t*t*(54+64*c.quiet);
      y=280-466*t*t;
    } else if(f>.225){
      const t=Math.min(1,(f-.225)/.19);
      x=230-166*Math.sin(.45*Math.PI)-31*t+184*t*t;
      y=446-166*Math.cos(.45*Math.PI)+196*t+178*t*t;
    }
    const inView=Math.max(0,Math.min(1,(f+.243)*21,(.415-f)*21));
    a[j*3]=x;
    a[j*3+1]=y;
    a[j*3+2]=inView;
  }
  return a;
}

function caromFrame(V,F,dt) {
  const c=V.c, d=dt*S.speed, sm=F.smooth??.75;
  const bass=.68*(F.bassS??F.bass??0)+.32*(F.subS??F.sub??0);
  const mid=F.midS??F.mid??0, hi=F.highS??F.high??0, hat=F.hatS??F.hat??0;
  const beat=60/Math.max(70,F.tempo||F.bpm||118);
  if(d>0) {
    c.age=Math.min(120,c.age+d);
    c.kick=Math.min(2,c.kick+d);
    c.snare=Math.min(2,c.snare+d);
    // A strong arrival opens the two leaves. A phrase can take over
    // from a long unchanging section, but let the solo finish its lap.
    const impact=F.onImpact && (F.impactStrength??.5)>=.42;
    const cue=(F.onSection && c.age>3.4) || (F.onPhrase && c.age>18) ||
      (c.age>24 && (F.onDownbeat||F.onSceneBar||F.onBar));
    if(impact){
      c.hold=1.35+1.95*(F.impactStrength??.5);
      c.job=0; c.age=0;
    } else if(cue && (c.job!==2 || c.lap>1.13)){
      c.turns=(c.turns+1)%3;
      c.job=c.turns;
      if(c.job===2){
        c.lap=0;
        if(!c.looping)c.lift*=1364/(2728+290*Math.PI);
        c.looping=true;
      }
      c.age=0;
    }
    if(F.onImpact)c.arrival=Math.max(c.arrival,F.impactStrength??.5);
    c.hold=Math.max(0,c.hold-d);
    c.fault=ease(c.fault,+(c.hold>0),d,c.hold>0?.105+.035*sm:.56);
    c.volley=ease(c.volley,+(c.job===1),d,.32+.16*sm);
    c.quiet=ease(c.quiet,+(c.job===2),d,.65);
    if(c.job!==2 && c.looping && c.quiet<.035){
      const at=caromCarrier(c);
      c.lift=Math.abs(at[0])<35 ? Math.min(.999,Math.max(0,.5-at[1]/1364)) : 0;
      c.looping=false;
    }
    if(F.onKick || F.onImpact) {
      c.kick=0;
      const amount=1.86+.92*c.load+1.35*c.arrival;
      c.drive[c.bank]+=amount*(1+.23*c.volley);
      c.drive[1-c.bank]+=amount*(1-.89*c.volley);
    }
    // Ignore the weaker click with a simultaneous bass drum attack.
    if(F.onHit && (!F.onKick || F.hit>.85) && (c.kick>.3 || F.hit>.7) && c.snare>.14){
      c.snare=0;
      c.bank=1-c.bank;
      c.drive[c.bank]+=1.93;
    } else if(c.volley>.8 && c.snare>1.5 && F.onDownbeat){
      c.bank=1-c.bank;
    }
    const attack=.035+.043*sm;
    c.load=ease(c.load,bass,d,bass>c.load?attack:.19+.09*sm);
    c.wind=ease(c.wind,F.tensionS??F.tension??0,d,.21);
    c.open=ease(c.open,+(c.kick<.102),d,c.kick<.102?attack:.20);
    c.clap=ease(c.clap,+(c.snare<.105),d,c.snare<.105?attack:.20);
    const send=Math.max(c.volley,Math.max(0,1-(c.snare-.24)*4));
    c.vane=ease(c.vane,(c.bank*2-1)*Math.min(1,send)*(1-c.quiet),d,.069+.063*sm);
    c.split=ease(c.split,c.arrival,d,c.arrival>c.split?.065:.36);
    c.arrival*=Math.exp(-d/.73);
    c.tick=ease(c.tick,hat,d,hat>c.tick?attack:.20);
    const base=(1.35+.62*(F.swell??0)+1.52*c.load)*(1-.66*c.wind);
    for(let j=0;j<2;j++){
      const old=c.drive[j];
      c.drive[j]*=Math.exp(-d/(.09+.071*sm));
      c.velocity[j]+=old-c.drive[j];
      const step=c.velocity[j]*(1-Math.exp(-d/.085));
      c.velocity[j]-=step;
      const flow=1-.94*Math.max(0,(1-2*j)*c.vane);
      c.feed[j]=(c.feed[j]+(base*d+step)*flow*(1-.75*c.quiet))%24;
    }
    c.wheel=(c.wheel+d*(.024+.135*mid)*(1-.44*c.quiet))%2;
    c.roller=(c.roller+d*(.077+.47*hi))%2;
    c.ratchet=(c.ratchet+d*(.04+.84*c.tick))%2;
    const lap=d*(.059+.027/beat+.026*c.load)*.5;
    c.lift=(c.lift+lap*(c.looping?1:2))%1;
    c.lap=Math.min(2,c.lap+lap);
  }
  V.p1=[c.load,c.open,Math.min(1,1.32*c.clap),c.split];
  V.p2=[c.wheel,c.roller,c.ratchet,c.lift];
  V.p3=[c.feed[0],c.feed[1],c.vane,c.wind];
  V.p4=[c.tick,c.volley,c.quiet,c.fault];
  V.p5=caromCarrier(c);
  V.m1=caromRiders(c);
}
