/* ---- LED 06 helpers: Lorentz-matrix flight through a hyperbolic {p,q,r} honeycomb (hyperboloid model).
   Matrices are 4x4 row-major arrays; the 4th coordinate is time-like. Camera space -> world = L. */
const LED6 = {
  mul(A, B) { const C = new Array(16).fill(0); for (let i = 0; i < 4; i++) for (let k = 0; k < 4; k++) { const a = A[i * 4 + k]; if (a) for (let j = 0; j < 4; j++) C[i * 4 + j] += a * B[k * 4 + j]; } return C; },
  id() { return [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]; },
  apply(L, X) { return [0, 1, 2, 3].map((i) => L[i * 4] * X[0] + L[i * 4 + 1] * X[1] + L[i * 4 + 2] * X[2] + L[i * 4 + 3] * X[3]); },
  inv(L) { const s = [1, 1, 1, -1], M = new Array(16); for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) M[i * 4 + j] = s[i] * L[j * 4 + i] * s[j]; return M; },
  toHyp(x) { const r2 = x[0] * x[0] + x[1] * x[1] + x[2] * x[2], k = 1 / (1 - r2); return [2 * x[0] * k, 2 * x[1] * k, 2 * x[2] * k, (1 + r2) * k]; },
  toBall(X) { const k = 1 / (1 + X[3]); return [X[0] * k, X[1] * k, X[2] * k]; },
  boost(u, s) {
    const ch = Math.cosh(s), sh = Math.sinh(s), B = LED6.id();
    for (let i = 0; i < 3; i++) { for (let j = 0; j < 3; j++) B[i * 4 + j] += (ch - 1) * u[i] * u[j]; B[i * 4 + 3] = sh * u[i]; B[12 + i] = sh * u[i]; }
    B[15] = ch; return B;
  },
  rot(ax, a) {
    const l = Math.hypot(ax[0], ax[1], ax[2]) || 1, x = ax[0] / l, y = ax[1] / l, z = ax[2] / l, c = Math.cos(a), s = Math.sin(a), t = 1 - c;
    return [t * x * x + c, t * x * y - s * z, t * x * z + s * y, 0, t * x * y + s * z, t * y * y + c, t * y * z - s * x, 0, t * x * z - s * y, t * y * z + s * x, t * z * z + c, 0, 0, 0, 0, 1];
  },
  planeRef(n) { const M = LED6.id(); for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) M[i * 4 + j] -= 2 * n[i] * n[j]; return M; },
  sphereRef(C, rho) {
    const N = [C[0] / rho, C[1] / rho, C[2] / rho, 1 / rho], eN = [N[0], N[1], N[2], -N[3]], M = LED6.id();
    for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) M[i * 4 + j] -= 2 * N[i] * eN[j];
    return M;
  },
  // Lorentz Gram-Schmidt on the columns, so accumulated rounding never drifts the camera off the hyperboloid
  orth(L) {
    const col = (j) => [L[j], L[4 + j], L[8 + j], L[12 + j]], ip = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2] - a[3] * b[3];
    const c3 = col(3); let n = Math.sqrt(Math.max(-ip(c3, c3), 1e-12)); c3.forEach((v, i) => (c3[i] = v / n));
    const out = [];
    for (let j = 0; j < 3; j++) {
      const c = col(j); let d = ip(c, c3); for (let i = 0; i < 4; i++) c[i] += d * c3[i];
      for (const o of out) { d = ip(c, o); for (let i = 0; i < 4; i++) c[i] -= d * o[i]; }
      n = Math.sqrt(Math.max(ip(c, c), 1e-12)); for (let i = 0; i < 4; i++) c[i] /= n;
      out.push(c);
    }
    out.push(c3);
    const M = new Array(16); for (let j = 0; j < 4; j++) for (let i = 0; i < 4; i++) M[i * 4 + j] = out[j][i];
    return M;
  },
  // Coxeter mirrors of {p,q,r}: three planes through the cell centre and one sphere (the cell's face)
  cons(p, q, r) {
    const cp = Math.cos(Math.PI / p), cq = Math.cos(Math.PI / q), A = [1, 0, 0], Cn = [0, 0, 1], B = [-cp, Math.sqrt(Math.max(1 - cp * cp - cq * cq, 1e-5)), -cq];
    let F = v3.norm(v3.cross(A, B)); if (v3.dot(F, Cn) > 0) F = v3.sc(F, -1);
    const k = Math.abs(v3.dot(F, Cn)), cr = Math.cos(Math.PI / r), D = cr / Math.sqrt(Math.max(cr * cr - k * k, 1e-6)), rho = Math.sqrt(D * D - 1);
    const S = v3.sc(F, D), P2 = D - rho, dCell = 4 * Math.atanh(P2);
    const R = [LED6.planeRef(A), LED6.planeRef(B), LED6.planeRef(Cn), LED6.sphereRef(S, rho)];
    // the centres of the neighbouring cells: the cell centre reflected through each face
    const faces = [F], stack = [F];
    while (stack.length) {
      const f = stack.pop();
      for (const n of [A, B, Cn]) {
        const g = v3.add(f, v3.sc(n, -2 * v3.dot(f, n)));
        if (!faces.some((h) => v3.dot(h, g) > 0.999)) { faces.push(g); stack.push(g); }
      }
    }
    const rb = Math.tanh(dCell / 2), nbr = faces.map((f) => LED6.toHyp(v3.sc(f, rb)));
    // v24: three independent face normals and the inverse of their 3x3 matrix (columns), for snapRot()
    const kb = [0]; for (let i = 1; i < faces.length && kb.length < 2; i++) if (Math.abs(v3.dot(faces[i], faces[0])) < 0.99) kb.push(i);
    { const n01 = v3.norm(v3.cross(faces[kb[0]], faces[kb[1]])); let bi = -1, bd = 0; for (let i = 0; i < faces.length; i++) { const d = Math.abs(v3.dot(faces[i], n01)); if (d > bd) { bd = d; bi = i; } } kb.push(bi); }
    const c0 = faces[kb[0]], c1 = faces[kb[1]], c2 = faces[kb[2]], r0 = v3.cross(c1, c2), r1 = v3.cross(c2, c0), r2 = v3.cross(c0, c1), det = v3.dot(c0, r0);
    // inverse of K = [c0 c1 c2] (columns): rows r0, r1, r2 over det; stored so that kInv[k * 3 + j] = (K^-1)[k][j]
    const kInv = [...r0, ...r1, ...r2].map((x) => x / det);
    return { A, B, Cn, S, rho, R, dCell, nbr, faces, D, P2, kb, kInv };
  },
  // v24 rail: the flight threads the open cells. A segment crosses one cell from the centre of the face it came in by to
  // the centre of the face it leaves by: in the ball the cubic a((1-u)^3 fin + u^3 fout), so it meets every face head on
  // and dead straight (no curvature at the face: it goes through the face's centre ring square, and the next cell goes on
  // with the same tangent and the same zero curvature), and all of its turning happens in the open middle of the cell.
  // Positions are found by exact arc length (a table per segment, C1 Hermite inverse), so a point ahead on the rail
  // never jumps. T = the honeycomb symmetry taking the segment's cell to the world; railSnap() rebuilds the Ts from
  // exact cell symmetries every frame, so rounding can never drift the rail off the honeycomb into the tubes.
  // mode: 0 wander (gentle turns), 1 corridor (straight on through lined-up rings), 2 slalom (a turn in every cell)
  railMk(H, T, fin, dr, mode, flight) {
    let best = null, bs = -1e9;
    for (const f of H.faces) {
      const d = v3.dot(fin, f); if (d > 0.2 || d > 0.999) continue;   // never back, never sharper than about 100 degrees
      const st = -d, w = mode === 1 ? 3 * st : mode === 2 ? -1.4 * st : 0.45 * st;
      const sc = w + dr(); if (sc > bs) { bs = sc; best = f; }
    }
    const s = { T, fin, fout: best || v3.sc(fin, -1), mode };
    // Still take the normal director draws. A different route must not reseed the light show.
    if (flight) latticePlot(H, s, flight);
    return LED6.railTab(H, s);
  },
  railNext(H, s, dr, mode, c) {
    const T = LED6.mul(s.T, LED6.sphereRef(v3.sc(s.fout, H.D), H.rho));
    // A long passage returns to the original wander / corridor / slalom
    // after the figure, until the music calls for another one.
    const active = c.route && c.bars - c.route.bar < 12;
    return LED6.railMk(H, T, s.fout, dr, mode ?? s.mode, active && { route: c.route, prev: s, camera: c.L });
  },
  railB(H, s, u) {
    if (s.route) return latticeCurve(H, s, u, false);
    const a = H.P2, i = 1 - u; return v3.add(v3.sc(s.fin, a * i * i * i), v3.sc(s.fout, a * u * u * u));
  },
  // hyperbolic speed |dP/du| of the segment at u
  railSp(H, s, u) { const a = H.P2, i = 1 - u, d = s.route ? latticeCurve(H, s, u, true) : v3.add(v3.sc(s.fin, -3 * a * i * i), v3.sc(s.fout, 3 * a * u * u)), b = LED6.railB(H, s, u); return 2 * Math.max(Math.hypot(d[0], d[1], d[2]), 1e-6) / Math.max(1 - v3.dot(b, b), 1e-6); },
  railTab(H, s) {
    const N = 48, C = [0], Sv = [LED6.railSp(H, s, 0)];
    for (let i = 1; i <= N; i++) { const sp = LED6.railSp(H, s, i / N); C.push(C[i - 1] + (Sv[i - 1] + 4 * LED6.railSp(H, s, (i - 0.5) / N) + sp) / (6 * N)); Sv.push(sp); }
    s.C = C; s.Sv = Sv; s.N = N; s.len = C[N]; return s;
  },
  // u at arc length x along the segment (cubic Hermite through the table with du/dx = 1/speed at the knots: C1 in x)
  railU(s, x) {
    const C = s.C, N = s.N; x = Math.min(Math.max(x, 0), s.len); let lo = 0, hi = N;
    while (hi - lo > 1) { const m = (lo + hi) >> 1; if (C[m] <= x) lo = m; else hi = m; }
    const h = C[hi] - C[lo], t = h > 0 ? (x - C[lo]) / h : 0, t2 = t * t, t3 = t2 * t;
    return (2 * t3 - 3 * t2 + 1) * lo / N + (t3 - 2 * t2 + t) * h / s.Sv[lo] + (3 * t2 - 2 * t3) * hi / N + (t3 - t2) * h / s.Sv[hi];
  },
  railAdv(H, c, ds, dr) {
    const R = c.rail; R.s += ds;
    for (let i = 0; i < 8; i++) { if (R.q.length < 2) R.q.push(LED6.railNext(H, R.q[R.q.length - 1], dr, R.mode, c)); if (R.s < R.q[0].len) break; R.s -= R.q[0].len; R.q.shift(); }
    if (R.q.length < 2) R.q.push(LED6.railNext(H, R.q[0], dr, R.mode, c));
  },
  // world point a hyperbolic distance dist (>= 0) ahead of the camera's place on the rail
  railAt(H, c, dist, dr) {
    const R = c.rail; let x = R.s + Math.max(dist, 0), j = 0;
    for (let i = 0; i < 12; i++) { if (j >= R.q.length) R.q.push(LED6.railNext(H, R.q[j - 1], dr, R.mode, c)); if (x <= R.q[j].len || i === 11) break; x -= R.q[j].len; j++; }
    const s = R.q[Math.min(j, R.q.length - 1)];
    return LED6.apply(s.T, LED6.toHyp(LED6.railB(H, s, LED6.railU(s, x))));
  },
  // the segment whose cell is the central one (after the camera's renormalisation) gets its exact symmetry back, the
  // others are rebuilt from it through their faces: the rail always sits exactly on the honeycomb
  railSnap(H, c) {
    const q = c.rail.q; let j = -1, bd = 0.08;
    for (let i = 0; i < q.length; i++) { const T = q[i].T, k = 1 / (1 + T[15]), r = Math.hypot(T[3] * k, T[7] * k, T[11] * k); if (r < bd) { bd = r; j = i; } }
    if (j < 0) { for (const s of q) s.T = LED6.orth(s.T); return; }
    q[j].T = LED6.snapRot(H, q[j].T);
    for (let i = j + 1; i < q.length; i++) q[i].T = LED6.mul(q[i - 1].T, LED6.sphereRef(v3.sc(q[i - 1].fout, H.D), H.rho));
    for (let i = j - 1; i >= 0; i--) q[i].T = LED6.mul(q[i + 1].T, LED6.sphereRef(v3.sc(q[i + 1].fin, H.D), H.rho));
  },
  // a near-symmetry of the central cell (fixing its centre) -> the exact one: where it sends three face normals
  snapRot(H, T) {
    const R = (v) => [T[0] * v[0] + T[1] * v[1] + T[2] * v[2], T[4] * v[0] + T[5] * v[1] + T[6] * v[2], T[8] * v[0] + T[9] * v[1] + T[10] * v[2]];
    const F = H.kb.map((k) => { const r = R(H.faces[k]); let b = H.faces[0], bd = -2; for (const f of H.faces) { const d = v3.dot(f, r); if (d > bd) { bd = d; b = f; } } return b; });
    const K = H.kInv, O = LED6.id();   // O = [F0 F1 F2] * K^-1 (K = the three chosen normals as columns)
    for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) O[i * 4 + j] = F[0][i] * K[0 * 3 + j] + F[1][i] * K[1 * 3 + j] + F[2][i] * K[2 * 3 + j];
    return O;
  },
  // Exact symmetry g of the honeycomb that brings ball point x back into the central cell's chamber
  renorm(H, x) {
    let G = null, odd = 0, X = x.slice();
    for (let it = 0; it < 80; it++) {
      let done = true;
      for (let m = 0; m < 3; m++) {
        const n = [H.A, H.B, H.Cn][m], d = v3.dot(X, n);
        if (d > 1e-9) { X = v3.add(X, v3.sc(n, -2 * d)); G = G ? LED6.mul(H.R[m], G) : H.R[m]; odd ^= 1; done = false; }
      }
      const v = v3.add(X, v3.sc(H.S, -1)), l2 = v3.dot(v, v);
      if (l2 < H.rho * H.rho - 1e-9) { X = v3.add(H.S, v3.sc(v, H.rho * H.rho / Math.max(l2, 1e-18))); G = G ? LED6.mul(H.R[3], G) : H.R[3]; odd ^= 1; done = false; }
      if (done) break;
    }
    if (G && odd) G = LED6.mul(H.R[0], G); // keep it orientation-preserving
    return G;
  }
};
// v12: the visit's honeycomb (and its membranes' sub-tiling) can change mid-visit (a reboot set piece)
const LED6_HCS = [[4, 3, 5], [5, 3, 4], [5, 3, 5], [3, 5, 3], [4, 3, 6], [5, 3, 6], [3, 3, 6], [3, 4, 4]];
const LED6_PROGS = 6;   // LED programs: 0 classic, 1 equaliser, 2 ripple, 3 colour chase, 4 ticker, 5 sparkle
// Choose on the section cue itself, which need not coincide with a bar. Give an
// unvisited path first refusal. Use the section seed without drawing from c.dr.
function latticeRoute(c, F) {
  const low = F.secLow ?? .33, mid = F.secMid ?? .33, top = F.secHigh ?? .33;
  const seed = (c.hb + (F.sectionSeed || 0)) % 1;
  const weights = {
    run: .48 + .5 * (F.build || 0) + .22 * (F.secDense || 0),
    bank: .22 + low, climb: .25 + 1.3 * top,
    dive: .18 + .65 * low + .4 * (F.impactStrength || 0),
    wall: .16 + mid + .3 * (1 - (F.secEnergy || 0))
  };
  const seen = c.routes || (c.routes = new Set());
  if (seen.size === 5) seen.clear();
  let path, best = -1, i = 0;
  for (const name in weights) {
    const score = weights[name] + .52 * ((seed * (++i + .43) + .38 * i) % 1);
    if (score > best && !seen.has(name) && name !== c.route?.path) { path = name; best = score; }
  }
  seen.add(path);
  c.route = { path, hand: seed < .5 ? -1 : 1, bar: c.bars };
}

// Rotate a transverse frame with the incoming tangent. Reflections into
// neighbouring cells leave both transverse axes fixed in local coordinates.
function latticeTurn(from, to, x) {
  const axis = v3.cross(from, to), d = v3.dot(from, to);
  if (d < -.99999) return x;
  const y = v3.cross(axis, x);
  return v3.add(v3.add(x, y), v3.sc(v3.cross(axis, y), 1 / (1 + d)));
}
function latticePlot(H, s, { route, prev, camera }) {
  const { path, hand } = route, forward = v3.sc(s.fin, -1);
  const leg = prev.route === route ? prev.leg + 1 : 0;
  let right = prev.right, up = prev.up;
  if (!leg) {
    // Remove the boost from the eye frame before matching its heading to
    // this entrance. Down on a dive is down on screen, even after a roll.
    const m = LED6.mul(LED6.inv(s.T), camera);
    const axis = j => [0, 4, 8].map(k => m[k + j] - m[k + 3] * m[12 + j] / (1 + m[15]));
    right = latticeTurn(axis(2), forward, axis(0)); up = latticeTurn(axis(2), forward, axis(1));
  }
  const side = v3.sc(right, hand);
  let aim = forward;
  if (path === 'bank') {
    // Two adjacent exits share a lit column. Returning to the first face
    // in the reflected cell takes us round that same column. Then peel off.
    if (leg % 3 === 0) aim = side;
    if (leg % 3 === 1) aim = prev.fin;
  }
  if (path === 'climb' && leg % 2 === 0) aim = v3.add(v3.sc(side, .78), v3.sc(up, .64));
  if (path === 'dive' && leg % 4 === 0) aim = v3.sc(up, -1);
  if (path === 'dive' && leg % 4 === 2) aim = up;
  let best = -Infinity;
  for (const f of H.faces) {
    const straight = v3.dot(f, forward);
    if (straight < -.46) continue;
    // Tetrahedra have no opposite face. Alternate the shallowest bends.
    const score = v3.dot(f, aim) + (aim === side ? -.5 : .06) * straight + (aim === forward ? .08 * v3.dot(f, prev.fin) : 0);
    if (score > best) { best = score; s.fout = f; }
  }
  const out = s.fout;
  s.route = route; s.leg = leg;
  s.right = latticeTurn(forward, out, right); s.up = latticeTurn(forward, out, up);
  s.bow = [0, 0, 0]; s.curl = [0, 0, 0];
  if (path === 'wall' && leg % 2 === 0) {
    // Bow toward a real side pane, parallel to it through mid-cell.
    let wall = side, dot = -1;
    for (const f of H.faces) {
      const d = v3.dot(f, side);
      if (d > dot && Math.abs(v3.dot(f, forward)) < .9 && f !== out) { wall = f; dot = d; }
    }
    s.bow = v3.sc(wall, .68);
  }
  if (path === 'climb') {
    const a = leg * Math.PI * .5, x = Math.cos(a), y = Math.sin(a);
    s.bow = v3.add(v3.sc(side, .22 * x), v3.sc(up, .22 * y));
    s.curl = v3.add(v3.sc(up, .48 * x), v3.sc(side, -.48 * y));
  }
  s.cruise = 1 - .24 * (1 - v3.dot(forward, out)) - (path === 'wall' ? .23 : path === 'climb' ? .12 : 0);
}

// Quintic weights with zero curvature at both portals. The lateral terms
// and their first two derivatives vanish there too. Differentiate the same
// curve for the arc-length table so the speed does not pulse mid-turn.
function latticeCurve(H, s, u, derivative) {
  const i = 1 - u, a = u * i, b = 64 * a * a * a, db = 192 * a * a * (i - u);
  const w = t => derivative ? t * t * (12 - 18 * t + 7.5 * t * t) : t * t * t * (4 - 4.5 * t + 1.5 * t * t);
  const x = derivative ? -w(i) : w(i), y = w(u);
  const k = derivative ? db : b, l = k * (2 * u - 1) + (derivative ? 2 * b : 0);
  return v3.sc(v3.add(v3.add(v3.sc(s.fin, x), v3.sc(s.fout, y)),
    v3.add(v3.sc(s.bow, k), v3.sc(s.curl, l))), H.P2);
}

function latticeSetHC(c, i, u) {
  const HC = LED6_HCS[((i % 8) + 8) % 8], subs = { 3: [[6, 4], [3, 7], [9, 3]], 4: [[8, 3], [4, 5], [4, 6]], 5: [[10, 3], [5, 4]] }[HC[0]];
  c.HC = HC; c.subs = subs; c.psi = Math.min(subs.length - 1, Math.floor(u * subs.length)); c.ps = subs[c.psi]; c.H = LED6.cons(HC[0], HC[1], HC[2]); c.rail = null;
}
// Zoomed-out lens (uZoom < 1): blend s (0 at zoom 1, 1 at the widest zoom), lens blend b (0 rectilinear .. 1
// stereographic) and focal length F, so the horizontal half-angle runs from the default to 72 degrees. The shader
// only uses them below zoom 1; the kick's small focal pulse is left out of this wide view.
// v13: [lens zoom, camera distance behind the ball's centre, 0]. The lens zoom is the kaleidoscope pull-back times the
// wheel's zoom-in (a plain rectilinear lens); the wheel's zoom-out instead backs the camera out of the ball (0 at zoom 1
// and in, about 1 (the rim) near zoom .45, 1.75 at .15, where the whole orb hangs in a sky of smaller ones)
function latticeLens(V, fov) {
  const uz = typeof PTR !== 'undefined' && PTR.zoom > 0 ? PTR.zoom : 1;
  const z = Math.max(0.05, Math.max(uz, 1) * (V.kz ?? 1));
  // v20b: zoom-out never leaves the ball. It widens the lens instead (to .6 at zoom .15, about 175 degrees through the shader's fisheye) and returns the amount (0..1)
  const uo = Math.min(1, Math.max(0, -Math.log(uz) / Math.log(1 / 0.15)));
  return [z * (1 - 0.3 * uo), uo, 0];
}
