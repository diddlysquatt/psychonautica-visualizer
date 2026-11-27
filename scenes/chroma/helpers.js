function chromaRng(seed) { let s = Math.floor(seed * 2147483646) + 1; const r = () => (s = (s * 16807) % 2147483647) / 2147483647; for (let i = 0; i < 6; i++) r(); return r; }
// each palette is one plant colour family; its partners are bold, contrasting families (teal and coral, gold and violet,
// lime and plum, ice blue and copper ...) so that every bed has two clear colours and every visit a different garden.
// Never red beside green.
const chromaPartner = [[10, 4, 6, 9], [6, 12, 3, 6], [5, 11, 0, 5], [4, 7, 11, 10], [12, 3, 8, 5], [9, 13, 6, 4], [7, 1, 4, 11], [6, 2, 12, 8], [4, 10, 9, 7], [5, 11, 0, 3], [0, 5, 8, 12], [2, 6, 12, 9], [4, 7, 10, 1], [5, 8, 0, 5]];
function chromaMate(p, r) { return chromaPartner[p][Math.floor(r() * 4)]; }
function chromaForm(r, prev) {
  const f = { lay: [0, 1, 2, 3, 4, 4, 5, 5, 6, 6][Math.floor(r() * 10)], tile: Math.floor(r() * 6), tileH: 0, orn: Math.floor(r() * 4), rim: Math.floor(r() * 3), gem: Math.floor(r() * 3), pal: Math.floor(r() * 14), palB: 0,
    spiral: Math.floor(r() * 3), band: Math.floor(r() * 4), arm: Math.floor(r() * 4), nw: r() < 0.3 ? 1 : 0, dens: 3.1 + r() * .7, ang: r() * 6.28, al: r() * 6.28 };
  if (prev && f.pal === prev.pal) f.pal = (f.pal + 1 + Math.floor(r() * 12)) % 14;
  if (prev && f.lay === prev.lay) f.lay = prev.lay >= 4 ? [3, 5, 6, 4, 6, 4][prev.lay - 4 + 3 * Math.floor(r() * 2)] : 4 + Math.floor(r() * 3);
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
