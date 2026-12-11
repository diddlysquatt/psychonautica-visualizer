// 8 band envelopes for geometry: the engine's auto-ranged BANDS.lv, smoothed (fast attack, slower release); plus the
// latent-image envelope from the vocal/lead range (hi-mid + presence)
function spiroBands(c,dt){
  if(!c.b)c.b=new Float32Array(8);
  const L=(typeof BANDS!=='undefined')?BANDS.lv:null;
  for(let k=0;k<8;k++){const t=L?L[k]:0;c.b[k]+=(t-c.b[k])*(1-Math.exp(-dt*(t>c.b[k]?14:4)));}
  // the latent image surfaces only when the vocal/lead range stands out above its own recent average
  const vr=L?(L[4]*.55+L[5]*.45):0;c.lm=(c.lm||0)+(vr-(c.lm||0))*(1-Math.exp(-dt*.25));
  const vt=Math.max(0,Math.min(1,(vr-Math.max(.35,c.lm)-.05)/.3));
  c.la+=(vt-c.la)*(1-Math.exp(-dt*(vt>c.la?4:.9)));
}
// fourteen hand-curated 5-colour palettes (sRGB); palette 14 follows the global cosine palette. 8..10 (v21) are banknote ink
// worlds: greenback emerald and gold, imperial violet and gold, rose and copper
const spiroPals=[
  [[0,.96,.83],[.49,1,.70],[1,.82,.40],[1,.31,.64],[.55,.36,.96]],
  [[1,.42,.21],[1,.71,.15],[1,.24,.47],[.64,.22,.79],[.30,.79,.94]],
  [[.62,.95,1],[.1,.85,1],[.13,.4,1],[.51,.16,.95],[1,0,.43]],
  [[.8,1,0],[.22,1,.08],[0,.9,1],[1,0,.9],[.55,.2,1]],
  [[1,.84,0],[1,.55,0],[.9,.22,.27],[.48,.18,.97],[0,.83,1]],
  [[1,.4,.38],[1,.08,.52],[0,.74,.82],[.16,.36,1],[1,.72,.2]],
  [[0,1,.62],[0,.72,1],[.3,.36,1],[.74,0,1],[1,.3,.82]],
  [[1,.18,.33],[1,.8,0],[.2,.78,.35],[0,.78,1],[.69,.32,.87]],
  [[.08,.8,.45],[1,.72,.2],[0,.5,.78],[1,.32,.24],[.75,1,.6]],
  [[.55,.25,1],[1,.74,.18],[.95,.22,.5],[.2,.72,1],[1,.88,.58]],
  [[1,.34,.28],[1,.62,.18],[.15,.68,.8],[.98,.86,.5],[.45,.25,.85]],
  // (Dec 5) three more ink worlds: midnight ultramarine and silver, jade and vermilion, ice and orchid
  [[.18,.42,1],[.82,.88,1],[0,.86,.95],[.62,.3,1],[1,.78,.3]],
  [[0,.78,.55],[1,.3,.16],[.95,.9,.66],[0,.55,.62],[1,.7,.12]],
  [[.55,.9,1],[1,.3,.75],[.2,.45,1],[.92,.75,1],[.6,1,.35]]];
// returns 5 floats, each an sRGB colour packed as r*65536+g*256+b, after a small hue nudge from the global hue
function spiroPal(pid,hue){
  const out=[],ang=.22*Math.sin(6.283185*hue),cs=Math.cos(ang),sn=Math.sin(ang),k=.57735;
  let cp=null;
  if(pid>=14&&typeof PALETTES!=='undefined'&&typeof D!=='undefined')cp=PALETTES[D.palTo]||PALETTES[0];
  for(let i=0;i<5;i++){
    let c;
    if(cp){const t=i*.2;c=[0,1,2].map(j=>Math.max(0,Math.min(1,cp.a[j]+cp.b[j]*Math.cos(6.283185*(cp.c[j]*t+cp.d[j]+hue)))));}
    else c=spiroPals[Math.min(pid,13)][i];
    // rotate in linear light around the grey axis, back to sRGB
    // (v21) the live palette can be all warm or all cool: two of its five colours are turned to the far side of the wheel,
    // so the engraving always has a contrasting ink and no single hue floods the sheet
    const a2=cp&&(i===1||i===3)?ang+2.5:ang,cs2=Math.cos(a2),sn2=Math.sin(a2);
    const L=c.map(x=>Math.pow(x,2.2)),d=k*(L[0]+L[1]+L[2]);
    const cr=[k*(L[2]-L[1]),k*(L[0]-L[2]),k*(L[1]-L[0])];
    const R=L.map((x,j)=>Math.max(0,x*cs2+cr[j]*sn2+k*d*(1-cs2)));
    const b=R.map(x=>Math.round(255*Math.min(1,Math.pow(x,1/2.2))));
    out.push(b[0]*65536+b[1]*256+b[2]);
  }
  return out;
}
// engine's seeded generator (offline renders reproduce)
function spiroRand(){return rand();}
function spiroOld(c){return {sd:c.sd,lay:c.lay,pal:c.pal,sub:c.sub};}
// new design: seed always, palette often, tile arrangement/scale per phrase, layout on big moments (drops, 16 bars)
function spiroReconf(c,big){
  c.old=spiroOld(c);
  c.sd=spiroRand();
  // 0 emblem 1 tiled 2 banknote 3 triptych 5 spirograph garden (4, the moire, was cut for compile budget; the classic notes a little more often)
  if(big){const w=[1.3,1,1.3,1,0,1.1];let l;do{let x=spiroRand()*5.7;l=0;while(l<5&&x>=w[l]){x-=w[l];l++;}}while(l===c.lay);c.lay=l;}
  if(big||spiroRand()<.55){let q;do q=Math.floor(spiroRand()*15);while(q===c.pal);c.pal=q;}
  let u;do u=Math.floor(spiroRand()*3);while(u===c.sub&&c.lay===c.old.lay);c.sub=u;
  c.tsT=[.84,1,1.16][Math.floor(spiroRand()*3)];
  c.wp=0;c.wd=big?1:2;c.ts=0;
  c.wt=Math.floor((c.sd*97.13)%1*3);   // wipe style: radial, press (left to right), venetian blinds
}
// (v22) two 0..1 values in one uniform float, 12 bits each (exact in float32; the shader's spUnpack reads them back)
function spiroPack(a,b){const q=x=>Math.round(Math.max(0,Math.min(1,x||0))*4095);return q(a)*4096+q(b);}
// (v22) the big states of the hub emblems. Burst (the sun's nova, the globe's full peel, the star's explosion): rises over a
// quarter second on an impact or a drop, holds, and eases back over a few seconds. Phase (the sun's transit crystal crossing and
// returning, the globe turning to night, the star turning to glass) moves to its other end on every new section, starting
// and stopping softly (about 4 s); the transit crystal crosses once per change. None of them ever snaps.
function spiroStates(c,F,dt,drop){
  const ex=r=>1-Math.exp(-dt*r),imp=F.onImpact?(F.impactStrength||0):0;
  if(drop||imp>=.45)c.buT=Math.max(c.buT,Math.min(1,.6+.45*(drop?1:imp)));
  c.buT*=Math.exp(-dt/2.6);
  c.bu+=(c.buT-c.bu)*ex(c.buT>c.bu?4.5:1.4);
  if(F.onSection||drop){c.phT=1-c.phT;if((c.ec||0)>=1)c.ec=0;}   // a finished transit starts over (both ends are clear of the sun)
  const d=c.phT-c.ph,vT=Math.sign(d)*Math.min(1,Math.abs(d)*5)*.26;
  c.phV+=(vT-c.phV)*ex(2.5);
  c.ph=Math.max(0,Math.min(1,c.ph+c.phV*dt*S.speed));
  if((c.ph<=0&&c.phV<0)||(c.ph>=1&&c.phV>0))c.phV=0;
  // the sun's transit: one crossing per phase change, never reversed; a section change mid-crossing lets it finish
  if((c.ec||0)<1&&(c.ec>0||Math.abs(c.phV)>.01))c.ec=Math.min(1,(c.ec||0)+Math.max(Math.abs(c.phV),.05)*dt*S.speed);
}
