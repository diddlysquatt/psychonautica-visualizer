// TESS4 polytope sets [hero, inner, satellites]: 0 tesseract, 1 16-cell, 2 24-cell, 3 6-6 duoprism, 4 5-cell,
// 5 (3,5) torus knot, 6 two linked (2,5) torus knots (5 Dec), 11 3-12 duoprism, 12 (4,7) torus knot (6 Dec), 7 600-cell Hopf decagons, 8 Hopf keyrings, 9 8-8 duoprism (a tesseract hero can unfold into its net)
const tessSets=[[0,2,1],[2,0,1],[3,0,4],[0,1,4],[2,1,0],[0,4,1],[0,2,4],[1,2,0],[0,3,1],[2,4,0],[7,0,1],[7,2,4],[8,1,0],[8,0,4],[9,1,0],[9,4,1],[0,7,1],[2,8,4],[0,9,4],[3,2,1],[11,1,0],[12,2,4],[2,11,4],[0,12,1],[11,5,4],[12,0,1],[11,2,0],[12,11,4],[9,2,4],[8,3,1],[2,9,0],[5,2,1],[6,0,4],[2,5,1],[5,6,0],[6,1,4],[0,5,1],[9,6,4]];   // 5 Dec: 5 a (3,5) torus knot, 6 two linked (2,5) torus knots
// TESS4 palette weights (9 Dec: ten designed jewel palettes, all equally likely)
const tessPalW=[0,1,2,3,4,5,6,7,8,9];
// TESS4 4D rotation choreographies: rates (radians per beat) on the planes [XY, XZ, XW, YZ, YW, ZW] and the two planes kicks push
const tessModes=[
  {r:[0,0,.3,.2,0,0],k:[2,3]},        // double rotation XW + YZ: the classic tesseract turning inside out
  {r:[0,0,.27,.27,0,0],k:[2,3]},      // isoclinic (Clifford) rotation: every vertex runs on a Hopf circle
  {r:[.05,0,.4,0,0,0],k:[2,0]},       // simple XW rotation: the inner cube swells through the outer one
  {r:[.22,0,0,0,0,.3],k:[5,0]},       // XY + ZW counter-turn
  {r:[0,0,.2,0,.15,.1],k:[2,4]},      // spiral: the w axis sweeps round
  {r:[.08,.14,0,0,.26,0],k:[4,1]},    // tumble: YW with a slow 3D roll
  {r:[0,0,0,.08,.42,0],k:[4,3],pend:1}, // pendulum: YW swings back and forth with the bar
  {r:[.12,0,.3,0,0,.18],k:[2,5]},     // v11 triple: XY + XW + ZW, a slow kaleidoscopic churn
  {r:[0,.2,0,0,0,.32],k:[1,5]},       // v11 XZ + ZW: the body rolls in 3D while its w-depth turns over
  {r:[.1,0,0,0,.3,.22],k:[4,5]},      // v26 corkscrew: YW + ZW tip the w axis two ways while the picture turns slowly
  {r:[0,.1,.44,0,0,0],k:[2,1],pend:1} // v26 rocking: XW swings back and forth with the bar, the inner cell breathing in and out
];
// TESS4 apply a rotation by angle a in plane p to the 4x4 column-major matrix M (right multiply)
function tessGivens(M,p,a){
  const P=[[0,1],[0,2],[0,3],[1,2],[1,3],[2,3]][p],i=P[0],j=P[1],c=Math.cos(a),s=Math.sin(a);
  for(let r=0;r<4;r++){const x=M[i*4+r],y=M[j*4+r];M[i*4+r]=x*c+y*s;M[j*4+r]=y*c-x*s;}
}
// TESS4 re-orthonormalise the columns (Gram-Schmidt), keeping the matrix a proper rotation
function tessOrtho(M){
  for(let i=0;i<4;i++){
    for(let k=0;k<i;k++){let d=0;for(let r=0;r<4;r++)d+=M[i*4+r]*M[k*4+r];for(let r=0;r<4;r++)M[i*4+r]-=d*M[k*4+r];}
    let l=0;for(let r=0;r<4;r++)l+=M[i*4+r]*M[i*4+r];l=Math.sqrt(l)||1;for(let r=0;r<4;r++)M[i*4+r]/=l;
  }
}
// TESS4 (9 Dec) designed jewel palettes: [outer A, outer B, inner A, inner B]. The hero's outer structure (the part nearer the
// 4D eye) takes the first family, its inner structure the second, so the two cubes of a tesseract read in two clear families;
// the troupe's three groups take three more jewel hues (tessRoleH, degrees), chosen per palette to stand apart from both.
// imperial, rubellite, tanzanite, peacock, ember-ice, citrine, garnet, opal, emerald-amethyst, sapphire-gold
const tessPals=[[0xffb21e,0xff6a1f,0x2f6bff,0x22d3e6],[0xff2d64,0xff6fb4,0x1fe08c,0xb8ec3a],[0x8a4dff,0xd64dff,0x2ef0c8,0x2ab8ff],
  [0x10d8c0,0x22a8ff,0xff3d8a,0xff8a3d],[0xff5a1f,0xffb52e,0x5aa8ff,0x8a6bff],[0xe6d82e,0x9ee63a,0xa64dff,0xff4dc8],
  [0xe8283f,0xff7a2e,0x2ee0a0,0x2ac8ff],[0xff5fae,0xffa25a,0x3fd0ff,0x5af0b4],[0x1fe07a,0x2ee0d0,0xb04dff,0xff3d9a],
  [0x3d5cff,0x7a4dff,0xffc22e,0xff7a2e],
  // Counterparts for later sections. Pair existing cuts of gold, spinel, sapphire, jade,
  // tanzanite and fire opal. Keep the two layers distinct when they exchange places.
  [0xffb21e,0xff5a1f,0x22d3e6,0x7a4dff],[0xff2d64,0xffa25a,0x2ab8ff,0x2ef0c8],
  [0x7a4dff,0x22d3e6,0xffb52e,0xff6a1f],[0x10d8c0,0x3fd0ff,0xe8283f,0xff7a2e],
  [0xff5a1f,0xff5fae,0x1fe08c,0x22d3e6],[0xe6d82e,0xff7a2e,0x3d5cff,0x2ab8ff],
  [0xe8283f,0xff6fb4,0x5aa8ff,0x7a4dff],[0x3fd0ff,0x2ee0a0,0xff5fae,0xb04dff],
  [0x1fe07a,0xb8ec3a,0x3d5cff,0xd64dff],[0x2f6bff,0x22d3e6,0xff3d8a,0xffb21e]];
const tessRoleH=[[335,150,280],[45,200,268],[42,20,100],[50,275,105],[155,320,185],[200,25,165],[48,270,215],[275,50,140],[45,20,215],[155,335,190],
  [153,267,329],[48,275,140],[186,127,324],[265,55,100],[225,47,285],
  [330,155,273],[55,155,185],[28,69,235],[25,185,335],[153,268,55]];
// TESS4 colour k of the cross-fade from palette a to b (m 0..1), hue-turned by hr, packed as a 24-bit int (gamma 2 on the wire)
function tessCol(a,b,m,k,hr){
  const un=(h)=>[((h>>16)&255)/255,((h>>8)&255)/255,(h&255)/255].map(x=>x*x);
  const A=un(tessPals[a][k]),B=un(tessPals[b][k]),s=m*m*(3-2*m),c=A.map((x,i)=>x+(B[i]-x)*s);
  const ca=Math.cos(hr),sa=Math.sin(hr),q=.57735,d=q*(c[0]+c[1]+c[2])*(1-ca);
  const x=[q*(c[2]-c[1]),q*(c[0]-c[2]),q*(c[1]-c[0])];
  const o=c.map((v,i)=>Math.round(Math.sqrt(Math.min(1,Math.max(0,v*ca+x[i]*sa+q*d)))*255));
  return o[0]*65536+o[1]*256+o[2];
}
// TESS4 start the unfold event: a tesseract hero opens into its net (the Dali cross) and folds back; any other hero
// first bursts and re-assembles as a tesseract
function tessUnfold(c){if(c.set[0]===0)c.uT=0;else{c.exT=0;c.exAmp=.4;c.cloud=0;c.pend='unf';}}
// TESS4 turn the 4D rotation M (left multiply) so its w column moves a fraction f of the way back onto e_w
function tessUntwist(M,f){
  const m=[M[12],M[13],M[14],M[15]],th=Math.acos(Math.max(-1,Math.min(1,m[3])));if(th<1e-4)return;
  let u=[m[0],m[1],m[2],0];const l=Math.hypot(u[0],u[1],u[2]);if(l<1e-6)return;u=u.map(x=>x/l);
  const a=th*f,ca=Math.cos(a)-1,sa=Math.sin(a);
  for(let k=0;k<4;k++){const v=[M[k*4],M[k*4+1],M[k*4+2],M[k*4+3]],du=v[0]*u[0]+v[1]*u[1]+v[2]*u[2],dw=v[3];
    for(let r=0;r<4;r++){const e=r===3?1:0;M[k*4+r]=v[r]+ca*(du*u[r]+dw*e)+sa*(du*e-dw*u[r]);}}
}
// TESS4 exact critically damped spring step (closed form, stable at any dt): c[k] follows target tg at angular rate w
function tessSpring(c,k,tg,w,dt){const v=c[k+'v']||0,x=(c[k]||0)-tg,e=Math.exp(-w*dt),j=v+w*x;c[k]=tg+(x+j*dt)*e;c[k+'v']=(v-w*j*dt)*e;}
// TESS4 (8 Dec) role hues: the troupe's three groups each take one clear hue far from the hero's colours. (9 Dec) per palette from
// the designed table above (the shader turns each hue into a jewel colour, never a plain red, green or blue)
function tessRoleHues(p){return tessRoleH[p%tessRoleH.length].map(x=>x/360);}
