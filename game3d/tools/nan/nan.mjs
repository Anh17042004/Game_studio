// Nặn tượng: ghép khối mềm bằng hàm khoảng cách rồi phủ lưới. Dùng: xem thao_thiet.mjs
// Màu đỉnh: R bóng hốc, G chất liệu/8, B chỗ khắc hoa văn, A độ lồi (0.5 là phẳng).
import fs from 'node:fs';
import { once } from 'node:events';
import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads';
const hyp = Math.hypot, clamp = (x, a, b) => x < a ? a : x > b ? b : x, mix = (a, b, k) => a + (b - a) * k;
const h3 = (x, y, z) => { let n = Math.imul(x, 374761393) + Math.imul(y, 668265263) + Math.imul(z, 1274126177); n = Math.imul(n ^ n >>> 13, 1274126177); return ((n ^ n >>> 16) >>> 0) / 4294967296; };
export function noise(x, y, z) {
  const i = Math.floor(x), j = Math.floor(y), k = Math.floor(z); let u = x - i, v = y - j, w = z - k;
  u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v); w = w * w * (3 - 2 * w);
  return mix(mix(mix(h3(i, j, k), h3(i + 1, j, k), u), mix(h3(i, j + 1, k), h3(i + 1, j + 1, k), u), v), mix(mix(h3(i, j, k + 1), h3(i + 1, j, k + 1), u), mix(h3(i, j + 1, k + 1), h3(i + 1, j + 1, k + 1), u), v), w) - 0.5;
}
/** Bầu dục, xoay quanh trục x rồi z (radian). */
export function ell(c, r, rx = 0, rz = 0) {
  const cx = Math.cos(rx), sx = Math.sin(rx), cz = Math.cos(rz), sz = Math.sin(rz), m = Math.max(...r);
  return { c, r: m, d(x, y, z) {
    x -= c[0]; y -= c[1]; z -= c[2];
    let a = x * cz + y * sz, b = -x * sz + y * cz; let e = b * cx + z * sx, f = -b * sx + z * cx;
    const k0 = hyp(a / r[0], e / r[1], f / r[2]), k1 = hyp(a / r[0] ** 2, e / r[1] ** 2, f / r[2] ** 2);
    return k1 < 1e-6 ? -Math.min(...r) : k0 * (k0 - 1) / k1; } };
}
/** Ống cong thon theo các điểm; opt.ring: [số khấc, độ sâu]; opt.flat: [hướng, tỉ lệ] ép dẹt. */
export function tube(p, r, opt = {}) {
  const sub = opt.sub ?? 6, P = [], R = [], n = p.length;
  for (let i = 0; i < n - 1; i++) for (let j = 0; j < sub; j++) {
    const t = j / sub, a = p[Math.max(i - 1, 0)], b = p[i], c = p[i + 1], e = p[Math.min(i + 2, n - 1)];
    P.push([0, 1, 2].map(k => 0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - e[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + e[k]) * t ** 3)));
    R.push(mix(r[i], r[i + 1], t));
  }
  P.push(p[n - 1]); R.push(r[n - 1]);
  const lo = [0, 1, 2].map(k => Math.min(...P.map(q => q[k]))), hi = [0, 1, 2].map(k => Math.max(...P.map(q => q[k]))), c = lo.map((v, k) => (v + hi[k]) / 2);
  const N = P.length - 1, ring = opt.ring, fl = opt.flat, tuft = opt.tuft;   // tuft: [số rãnh dọc, độ sâu, độ xoắn]
  const fr = tuft && P.slice(0, -1).map((a, i) => { const b = P[i + 1], t = [0, 1, 2].map(k => b[k] - a[k]), l = hyp(...t) || 1; t.forEach((v, k) => t[k] = v / l); let q = [-t[2] * t[0], -t[2] * t[1], 1 - t[2] * t[2]]; const m = hyp(...q) || 1; q = q.map(v => v / m); return [q, [t[1] * q[2] - t[2] * q[1], t[2] * q[0] - t[0] * q[2], t[0] * q[1] - t[1] * q[0]]]; });
  return { c, r: Math.max(...P.map((q, i) => hyp(q[0] - c[0], q[1] - c[1], q[2] - c[2]) + R[i])) * 1.02, d(x, y, z) {
    let best = 1e9;
    for (let i = 0; i < N; i++) {
      const a = P[i], b = P[i + 1], ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2]; let vx = x - a[0], vy = y - a[1], vz = z - a[2];
      const k = clamp((vx * ux + vy * uy + vz * uz) / (ux * ux + uy * uy + uz * uz + 1e-9), 0, 1);
      vx -= ux * k; vy -= uy * k; vz -= uz * k;
      if (fl) { const q = vx * fl[0][0] + vy * fl[0][1] + vz * fl[0][2]; vx += fl[0][0] * q * (fl[1] - 1); vy += fl[0][1] * q * (fl[1] - 1); vz += fl[0][2] * q * (fl[1] - 1); }
      let w = mix(R[i], R[i + 1], k);
      if (ring) { const s = (i + k) / N * ring[0]; w *= 1 - ring[1] * Math.pow(Math.abs(Math.sin(s * Math.PI)), 0.5) + ring[1] * 0.5; }
      if (tuft) { const [A, B2] = fr[i], g = Math.atan2(vx * A[0] + vy * A[1] + vz * A[2], vx * B2[0] + vy * B2[1] + vz * B2[2]) + (i + k) / N * tuft[2]; w *= 1 - tuft[1] * Math.pow(Math.abs(Math.cos(g * tuft[0] / 2)), 3); }
      const e = hyp(vx, vy, vz) - w; if (e < best) best = e;
    }
    return fl ? best / Math.max(1, fl[1] * 0.6) : best; } };
}
/** Lưỡi kiếm tiết diện hình thoi dọc trục y; wide(y) là nửa bề rộng, thick(y) nửa bề dày. */
export function blade(y0, y1, wide, thick) {
  return { c: [0, (y0 + y1) / 2, 0], r: (y1 - y0) / 2 + 0.3, d(x, y, z) { const q = clamp(y, y0, y1), w = Math.max(wide(q), 0.003), t = Math.max(thick(q), 0.003), e = (Math.abs(x) / w + Math.abs(z) / t - 1) * w * t / hyp(w, t); return Math.max(e, y0 - y, y - y1); } };
}
export class Tuong {
  constructor() { this.s = []; this.sym = true; }
  /** mat: 0 da, 1 sừng, 2 răng, 3 mắt, 4 thịt miệng, 5 vàng, 6 bờm. k: độ hòa. both: soi gương hai bên. carve: độ khắc hoa văn. */
  add(f, mat = 0, k = 0.05, o = {}) { this.s.push({ f, mat, k, cut: false, both: o.both ?? true, carve: o.carve ?? 0 }); return this; }
  cut(f, k = 0.03, mat = 4, o = {}) { this.s.push({ f, mat, k, cut: true, both: o.both ?? true, carve: 0 }); return this; }
  near(x, y, z, r) { const ax = Math.abs(x); return this.s.filter(s => { const c = s.f.c, X = s.both ? ax : x; return hyp(X - c[0], y - c[1], z - c[2]) - s.f.r < r + s.k * 2; }); }
  at(L, x, y, z, info) {
    let d = 1e3, mat = 0, carve = 0; const ax = Math.abs(x);
    for (const s of L) {
      const e = s.f.d(s.both ? ax : x, y, z), k = s.k + 1e-6;
      if (!s.cut) { const h = clamp(0.5 + 0.5 * (d - e) / k, 0, 1); d = d > 900 ? e : mix(d, e, h) - k * h * (1 - h); if (info && h > 0.5) { mat = s.mat; } if (info) carve = mix(carve, s.carve, h); }
      else { const h = clamp(0.5 - 0.5 * (d + e) / k, 0, 1); d = mix(d, -e, h) + k * h * (1 - h); if (info && h > 0.5) { mat = s.mat; carve = 0; } }
    }
    if (info) { info.mat = mat; info.carve = carve; }
    return d + (this.rough ? this.rough(x, y, z) : 0);
  }
  _field(lo, h, n, F, w, W) {
    const [nx, ny, nz] = n, B = 6, br = h * B * 0.9, id = (i, j, k) => i + nx * (j + ny * k); let turn = 0;
    for (let bk = 0; bk < nz; bk += B) for (let bj = 0; bj < ny; bj += B) { if (turn++ % W !== w) continue; for (let bi = 0; bi < nx; bi += B) {
      if (this.sym && bi > nx / 2 + 1) continue;
      const c = [lo[0] + (bi + B / 2) * h, lo[1] + (bj + B / 2) * h, lo[2] + (bk + B / 2) * h], L = this.near(...c, br * 1.2 + 0.03); if (!L.length) continue;
      const dc = this.at(L, ...c), far = Math.abs(dc) > br * 2.2 + 0.06; if (far && dc > 0) continue;
      for (let k = bk; k < Math.min(bk + B, nz); k++) for (let j = bj; j < Math.min(bj + B, ny); j++) for (let i = bi; i < Math.min(bi + B, nx); i++) F[id(i, j, k)] = far ? -1 : this.at(L, lo[0] + i * h, lo[1] + j * h, lo[2] + k * h);
    } }
  }
  /** Tính pháp tuyến, bóng hốc, chất liệu cho các đỉnh; mỗi đỉnh 7 số thực. */
  _skin(V, h, O, w, W) {
    const info = {}, C = new Uint8Array(O.buffer);
    for (let q = w; q < V.length / 3; q += W) {
      const p = [V[q * 3], V[q * 3 + 1], V[q * 3 + 2]], L = this.near(...p, 0.45), e = h * 0.7; let g = [0, 1, 2].map(k => { const a = [...p], b = [...p]; a[k] += e; b[k] -= e; return this.at(L, ...a) - this.at(L, ...b); }); const l = hyp(...g) || 1; g = g.map(x => x / l);
      this.at(L, ...p, info);
      let ao = 0; for (let i = 1; i <= 5; i++) { const r = 0.05 * i * (1 + i * 0.12); ao += Math.max(0, r - this.at(L, p[0] + g[0] * r, p[1] + g[1] * r, p[2] + g[2] * r)) / r / Math.pow(1.45, i - 1); }
      let bend = 0; const r = 0.035; for (const s of [[1, 0, 0], [0, 1, 0], [0, 0, 1], [-1, 0, 0], [0, -1, 0], [0, 0, -1]]) bend += this.at(L, p[0] + s[0] * r, p[1] + s[1] * r, p[2] + s[2] * r);
      O.set([...p, ...g], q * 7); const o = q * 28 + 24;
      C[o] = 255 * clamp(1 - ao * 0.42, 0, 1); C[o + 1] = info.mat * 32 + 16; C[o + 2] = 255 * clamp(info.carve, 0, 1); C[o + 3] = 255 * clamp(0.5 + bend / 6 / r * 1.6, 0, 1);
    }
  }
  /** Phủ lưới, chia cho nhiều luồng. Mỗi luồng chạy lại chính tệp nặn này rồi nhận phần của mình. */
  async mesh(lo, hi, h, out) {
    if (!isMainThread) {
      const d = workerData; if (d.out !== out) return;
      this._field(d.lo, d.h, d.n, new Float32Array(d.F), d.w, d.W); parentPort.postMessage(1);
      const [v] = await once(parentPort, 'message'); this._skin(new Float32Array(v.V), d.h, new Float32Array(v.O), d.w, d.W); parentPort.postMessage(2); parentPort.unref(); return;
    }
    const t0 = Date.now(), sym = this.sym; if (sym) { const m = Math.ceil(hi[0] / h) * h; lo = [-m, lo[1], lo[2]]; hi = [m, hi[1], hi[2]]; }
    const n = lo.map((v, k) => Math.round((hi[k] - v) / h) + 1), [nx, ny, nz] = n, id = (i, j, k) => i + nx * (j + ny * k), sf = new SharedArrayBuffer(nx * ny * nz * 4), F = new Float32Array(sf).fill(1), W = +(process.env.LUONG ?? 10);
    const crew = Array.from({ length: W }, (_, w) => new Worker(process.argv[1], { argv: process.argv.slice(2), workerData: { out, lo, h, n, F: sf, w, W } }));
    crew.forEach(c => c.on('error', e => { console.error(e); process.exit(1); }));
    await Promise.all(crew.map(c => once(c, 'message')));
    if (sym) for (let k = 0; k < nz; k++) for (let j = 0; j < ny; j++) for (let i = 0; i < nx >> 1; i++) F[id(nx - 1 - i, j, k)] = F[id(i, j, k)];
    const V = [], I = [], at = new Int32Array(nx * ny * nz).fill(-1), C = [];
    for (let i = 0; i < 8; i++) C.push([i & 1, i >> 1 & 1, i >> 2 & 1]);
    const E = []; for (let a = 0; a < 8; a++) for (const b of [1, 2, 4]) if (!(a & b)) E.push([a, a | b]);
    for (let k = 0; k < nz - 1; k++) for (let j = 0; j < ny - 1; j++) for (let i = 0; i < nx - 1; i++) {
      const v = C.map(c => F[id(i + c[0], j + c[1], k + c[2])]); let m = 0; for (let q = 0; q < 8; q++) if (v[q] < 0) m |= 1 << q; if (m === 0 || m === 255) continue;
      let p = [0, 0, 0], c = 0; for (const [a, b] of E) if ((v[a] < 0) !== (v[b] < 0)) { const t = v[a] / (v[a] - v[b]); for (let q = 0; q < 3; q++) p[q] += mix(C[a][q], C[b][q], t); c++; }
      at[id(i, j, k)] = V.length / 3; V.push(lo[0] + (i + p[0] / c) * h, lo[1] + (j + p[1] / c) * h, lo[2] + (k + p[2] / c) * h);
    }
    const quad = (a, b, c, d, f) => { if (a < 0 || b < 0 || c < 0 || d < 0) return; f ? I.push(a, c, b, a, d, c) : I.push(a, b, c, a, c, d); };
    for (let k = 1; k < nz - 1; k++) for (let j = 1; j < ny - 1; j++) for (let i = 1; i < nx - 1; i++) {
      const s = F[id(i, j, k)] < 0;
      if (s !== F[id(i + 1, j, k)] < 0) quad(at[id(i, j - 1, k - 1)], at[id(i, j, k - 1)], at[id(i, j, k)], at[id(i, j - 1, k)], s);
      if (s !== F[id(i, j + 1, k)] < 0) quad(at[id(i - 1, j, k - 1)], at[id(i - 1, j, k)], at[id(i, j, k)], at[id(i, j, k - 1)], s);
      if (s !== F[id(i, j, k + 1)] < 0) quad(at[id(i - 1, j - 1, k)], at[id(i, j - 1, k)], at[id(i, j, k)], at[id(i - 1, j, k)], s);
    }
    const nv = V.length / 3, sv = new SharedArrayBuffer(V.length * 4), so = new SharedArrayBuffer(nv * 28); new Float32Array(sv).set(V);
    const done = crew.map(c => once(c, 'message')); crew.forEach(c => c.postMessage({ V: sv, O: so })); await Promise.all(done); crew.forEach(c => c.terminate());
    const buf = Buffer.alloc(8 + nv * 28 + I.length * 4); buf.writeInt32LE(nv, 0); buf.writeInt32LE(I.length, 4); Buffer.from(so).copy(buf, 8);
    I.forEach((v, q) => buf.writeInt32LE(v, 8 + nv * 28 + q * 4)); fs.writeFileSync(out, buf);
    console.log(out.split('/').pop(), nv, 'đỉnh', I.length / 3, 'mặt', Date.now() - t0, 'ms');
  }
}
