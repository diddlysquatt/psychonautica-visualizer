// Five changes of arrangement, with a bar-count fallback for a long unbroken section.
// One visit owns its springs, envelopes and crossing, including visits warming off screen.
function croakInit(s) {
  return { bass:.25, chest:.25, mid:.23, high:.22, kick:0, hat:0, hit:0, build:0,
    jump:2, blink:2, leap:2, strength:0, step:0, focus:-.9, wave:0, breath:s[1],
    turn:0, wait:0, folded:0, bend:0, velocity:0, phase:0, strike:1, swing:0,
    mode:0, age:0, bars:0, quiet:0, side:s[2]<.5?-1:1, response:0,
    duet:1, banks:0, canon:0, hush:0, solo:0, room:0, lean:0, accent:0,
    song:new Float32Array([1,0,0,0,0,0,0,0,0]),
    light:new Float32Array([2.55,0,0,0,0,0,0,0,0]), entrance:0, pulse:0 };
}

function croakFrame(V,F,dt) {
  const c=V.c, t=dt*S.speed, smooth=F.smooth ?? .75;
  const follow=(key,v,release=.205)=>{
    const x=clamp(v,0,1);
    c[key]=ease(c[key],x,t,x>c[key] ? .06+.024*smooth : release+.03*smooth);
  };
  follow('bass',.68*(F.bassS??F.bass??0)+.32*(F.subS??F.sub??0));
  follow('mid',F.midS??F.mid??0);
  follow('high',F.highS??F.high??0);
  follow('kick',F.kickS??F.kick??0,.263);
  follow('hat',F.hatS??F.hat??0);
  follow('hit',F.hitS??F.hit??0,.315);
  follow('build',F.tensionS??F.tension??0);
  c.chest=ease(c.chest,c.bass,t,.66);
  // Keep each fresh intake visible above a sustained bass line.
  // Pair the short vocal attack with the slower phrase. Low and high
  // level passages retain their own dynamic range on sustained recordings.
  const current=F.bassS??F.bass??0;
  const air=clamp(c.bass+1.23*(c.bass-c.chest)+.56*(current-c.bass),0,1);
  c.entrance=Math.min(15,c.entrance+t);
  c.pulse=ease(c.pulse,air,t,.124);
  const energy=F.energyS??F.energy??F.levelS??F.level??.45;
  if(t>0){
    c.age=Math.min(90,c.age+t);
    c.wait=Math.min(12,c.wait+t);
    c.quiet=energy<.17 && !F.silent ? Math.min(60,c.quiet+t) : 0;
    const bar=F.onBar||F.onSceneBar;
    if(bar){
      c.bars++;
      c.side=-c.side;
    }
    const next=F.onSection&&c.age>2.8;
    const long=c.age>8 && (bar||F.onPhrase) && (c.bars>=5||c.age>14);
    let mode=c.mode;
    if(c.mode===3){
      if(c.age>2.2 && (F.onImpact||F.onSection||energy>.52||c.age>4.7))mode=4;
    }else if(c.mode===2 && (c.quiet>1.1||c.age>10||next)){
      mode=3;
    }else if(next||long||c.age>=16){
      mode=(c.mode+1)%5;
    }
    if(c.mode===1&&c.age>2.2&&F.onImpact)mode=2;
    if(mode!==c.mode){c.mode=mode;c.age=0;c.bars=0;}
    // Closed form damped spring. A kick adds velocity, never a position jump.
    if(F.onKick)c.velocity=Math.min(c.velocity+21,25);
    const w=16-2*smooth, a=Math.cos(w*t),b=Math.sin(w*t),d=Math.exp(-6.3*t);
    const v=(c.velocity+6.3*c.bend)/w;
    const y=d*(c.bend*a+v*b);
    c.velocity=d*w*(v*a-c.bend*b)-6.3*y;
    c.bend=y;
    if(c.blink>.68 && (c.hat>.085 || c.blink>=2)){
      c.blink=0;c.wave=(c.wave+1)%4;
    }
    if(c.jump>.454 && (F.onHit || c.wait>=4.6)){
      c.jump=0;c.wait=0;c.strike=-c.strike;
    }
    // During the canon, the next bar answers even a track with few detected impacts.
    const answer=c.mode===2 && (bar||c.leap>=3.6);
    if(c.leap>=1.2 && (F.onImpact||answer)){
      c.leap=0;
      c.strength=F.onImpact ? clamp(F.impactStrength??.6,0,1) : .62;
      c.accent=c.strength;
    }
    c.blink=Math.min(2,c.blink+t);
    c.jump=Math.min(2,c.jump+t);
    const previous=c.leap;
    c.leap=Math.min(5,c.leap+t);
    if(previous<1.2&&c.leap>=1.2)c.step=(c.step+1)%420;
  }

  // The same throat passes between five arrangements without changing its markings.
  c.accent=ease(c.accent,0,t,1.14);
  c.breath=(c.breath+t*(.32+.35*c.mid+.17*c.high))%1;
  c.turn=(c.turn+t*(.076+.19*c.high+.17*c.mid))%1;
  c.phase=(c.phase+t*(.07+2.44*c.hat))%1;
  c.duet=ease(c.duet,+(c.mode===0),t,.34);
  c.banks=ease(c.banks,+(c.mode===1),t,.34);
  c.canon=ease(c.canon,+(c.mode===2),t,.34);
  c.hush=ease(c.hush,+(c.mode===3),t,.31);
  c.solo=ease(c.solo,+(c.mode===4),t,.33);
  c.response=ease(c.response,c.side,t,.235);
  c.focus=ease(c.focus,(-.95*c.duet+1.45*c.response*c.banks)*(1-c.accent),t,.19);
  c.room=ease(c.room,clamp(.04+.94*air+.72*c.solo+.54*c.accent-.89*c.hush-.34*c.duet,0,1),t,.126);
  c.swing=ease(c.swing,c.strike*Math.min(1,2.4*c.hit),t,.087);
  c.lean=ease(c.lean,Math.sin(2*Math.PI*c.breath)*(.38*c.build+.67*c.accent+.46*c.canon)+.31*c.banks*c.response,t,.09);
  const sym=S.symmetry==='auto' ? (V.kal?.seq?.[V.kal.i]??V.sym) : Number(S.symmetry);
  c.folded=ease(c.folded,sym>=2?1:0,t,.32);
  const hush=1-c.hush;
  V.p1=[air,c.mid,c.high,clamp(.71*c.bend+.91*c.kick,-.39,1.15)*hush];
  V.p2=[c.hat,c.hit,c.jump,c.blink];
  V.p3=[c.leap,c.strength,c.step,c.focus];
  V.p4=[c.wave,c.breath,c.turn,c.build];
  V.p5=[c.folded,c.room,c.phase,c.lean];
  if(t>0)c.song.set([c.duet,c.banks,c.canon,c.hush,c.solo,c.response,c.kick*hush,c.accent,c.swing*hush]);
  // The exposure meter starts cold. Settle the opening skylight with it.
  if(t>0){
    c.light[0]=1+1.55*Math.exp(-c.entrance/1.56);
    c.light[1]=c.pulse;
    c.light[2]=c.hat*Math.sin(2*Math.PI*c.phase);
  }
  V.m1=c.song;
  V.m2=c.light;
}
