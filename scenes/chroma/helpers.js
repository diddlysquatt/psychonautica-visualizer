function chromaRng(seed) { let s = Math.floor(seed * 2147483646) + 1; const r = () => (s = (s * 16807) % 2147483647) / 2147483647; for (let i = 0; i < 6; i++) r(); return r; }
// each palette is one plant colour family; (Dec 4) its partners pair a green or blue-grey with a pink or purple (jade and lavender,
// sage and plum, glaucous and dusty rose, lime and violet ...) so every bed has two clear colours and none is a red or magenta wash.
const chromaPartner = [[2, 9, 6, 7], [3, 6, 2, 12], [4, 5, 1, 13], [7, 1, 11, 4], [6, 2, 12, 9], [9, 2, 3, 6], [7, 4, 13, 11], [12, 6, 3, 8], [9, 2, 7, 10], [5, 8, 0, 4], [3, 12, 9, 8], [6, 12, 2, 3], [7, 11, 1, 10], [6, 2, 9, 12]];
function chromaMate(p, r) { return chromaPartner[p][Math.floor(r() * 4)]; }
function chromaForm(r, prev) {
  const f = { lay: [0, 1, 2, 3, 4, 4, 5, 5, 6, 6, 7, 7][Math.floor(r() * 12)], tile: Math.floor(r() * 6), tileH: 0, orn: Math.floor(r() * 4), rim: Math.floor(r() * 3), gem: Math.floor(r() * 3), pal: Math.floor(r() * 14), palB: 0,
    spiral: Math.floor(r() * 3), band: Math.floor(r() * 4), arm: Math.floor(r() * 4), nw: r() < 0.3 ? 1 : 0, dens: 3.1 + r() * .7, ang: r() * 6.28, al: r() * 6.28 };
  if (prev && f.pal === prev.pal) f.pal = (f.pal + 1 + Math.floor(r() * 12)) % 14;
  if (prev && f.lay === prev.lay) { const alt = [3, 4, 5, 6, 7].filter(k => k !== prev.lay); f.lay = alt[Math.floor(r() * alt.length)]; }   // (Dec 5) 7 is the display garden of kerbed beds
  f.palB = chromaMate(f.pal, r);
  { const hp = [5, 4, 1, 5, 4].filter(k => k !== f.tile); f.tileH = hp[Math.floor(r() * hp.length)]; }   // the heroes are pointed plumes of another outline
  return f;
}
// one float holds 23 bits (exact in float32); the second palette and the hero outline ride with the density
function chromaPack(f, o, i) {
  o[i] = f.lay + 8 * f.tile + 64 * f.orn + 256 * f.rim + 1024 * f.gem + 4096 * f.pal + 65536 * f.spiral + 262144 * f.band + 1048576 * f.arm + 4194304 * f.nw;
  o[i + 1] = f.dens + 16 * f.palB + 256 * f.tileH; o[i + 2] = f.ang; o[i + 3] = f.al;
}
function chromaSpr(o, k, tgt, w, dt) {
  const x0 = o[k] - tgt, v0 = o[k + 'v'], e = Math.exp(-w * dt), a = v0 + w * x0;
  o[k] = tgt + (x0 + a * dt) * e; o[k + 'v'] = (v0 - w * a * dt) * e;
}
