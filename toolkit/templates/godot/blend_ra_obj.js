// Lấy khối 3D ra khỏi tệp .blend (Blender 2.6x–2.79, không nén) mà không cần cài Blender.
// Chạy: node blend_ra_obj.js <tệp.blend> <thư mục ra>     → mỗi vật thể một tệp .obj (điểm, uv, mặt; trục Y hướng lên)
// Từ 2.80 trở đi tệp thường nén zstd và từ 3.x cách lưu khối đã đổi: khi đó tìm bản fbx/glb/obj của cùng tác giả.
const fs = require('fs'), zlib = require('zlib'), path = require('path');
const [src, out] = process.argv.slice(2);
let b = fs.readFileSync(src);
if (b[0] === 0x1f && b[1] === 0x8b) b = zlib.gunzipSync(b);
if (b.toString('latin1', 0, 7) !== 'BLENDER') throw new Error('không phải .blend đọc được (có thể nén zstd)');
const P = b[7] === 45 ? 8 : 4;
if (b[8] !== 118) throw new Error('tệp big-endian, chưa hỗ trợ');
const ptr = o => P === 8 ? b.readBigUInt64LE(o).toString(16) : b.readUInt32LE(o).toString(16);
const blocks = [], at = {};
for (let o = 12; o < b.length;) {
  const code = b.toString('latin1', o, o + 4).replace(/\0/g, ''), len = b.readInt32LE(o + 4), old = ptr(o + 8), sdna = b.readInt32LE(o + 8 + P), n = b.readInt32LE(o + 12 + P);
  const k = { code, len, sdna, n, o: o + 16 + P };
  blocks.push(k); at[old] = k; o = k.o + len;
  if (code === 'ENDB') break;
}
// DNA1: bảng mô tả mọi kiểu dữ liệu, nằm ngay trong tệp
const d = blocks.find(k => k.code === 'DNA1'); let o = d.o + 4;
const list = () => { o = d.o + Math.ceil((o - d.o) / 4) * 4; o += 4; const n = b.readInt32LE(o); o += 4; const r = []; for (let i = 0; i < n; i++) { const e = b.indexOf(0, o); r.push(b.toString('latin1', o, e)); o = e + 1; } return r; };
const names = list(), types = list(); o = d.o + Math.ceil((o - d.o) / 4) * 4 + 4;
const sizes = types.map((_, i) => b.readUInt16LE(o + i * 2)); o += types.length * 2; o = d.o + Math.ceil((o - d.o) / 4) * 4 + 4;
const S = {}, order = []; const ns = b.readInt32LE(o); o += 4;
for (let i = 0; i < ns; i++) {
  const t = types[b.readUInt16LE(o)], size = sizes[b.readUInt16LE(o)], nf = b.readUInt16LE(o + 2); o += 4; let q = 0; const f = {};
  for (let j = 0; j < nf; j++, o += 4) {
    const ty = b.readUInt16LE(o), nm = names[b.readUInt16LE(o + 2)];
    const many = [...nm.matchAll(/\[(\d+)\]/g)].reduce((a, m) => a * +m[1], 1);
    f[nm.replace(/[*()]|\[.*$/g, '')] = q; q += (/^\(?\*/.test(nm) ? P : sizes[ty]) * many;
  }
  S[t] = { f, size }; order.push(t);
}
fs.mkdirSync(out, { recursive: true });
const F = (t, n) => { if (!(n in S[t].f)) throw new Error(`kiểu ${t} không có ${n}: phiên bản .blend khác`); return S[t].f[n]; };
for (const k of blocks.filter(k => order[k.sdna] === 'Object' && k.code === 'OB')) {
  const name = b.toString('latin1', k.o + F('ID', 'name') + 2, k.o + F('ID', 'name') + 66).split('\0')[0];
  const me = at[ptr(k.o + F('Object', 'data'))];
  if (!me || order[me.sdna] !== 'Mesh') continue;
  const I = n => b.readInt32LE(me.o + F('Mesh', n)), A = n => at[ptr(me.o + F('Mesh', n))];
  const v = A('mvert'), l = A('mloop'), p = A('mpoly'), u = A('mloopuv');
  if (!v || !p) { console.log(name, 'không có mặt nào, bỏ qua'); continue; }
  const sz = [0, 1, 2].map(i => b.readFloatLE(k.o + F('Object', 'size') + i * 4)), L = [];
  for (let i = 0; i < I('totvert'); i++) { const q = v.o + i * S.MVert.size, [x, y, z] = [0, 4, 8].map((e, j) => b.readFloatLE(q + e) * sz[j]); L.push(`v ${x} ${z} ${-y}`); }
  if (u) for (let i = 0; i < I('totloop'); i++) { const q = u.o + i * S.MLoopUV.size; L.push(`vt ${b.readFloatLE(q)} ${b.readFloatLE(q + 4)}`); }
  for (let i = 0; i < I('totpoly'); i++) { const q = p.o + i * S.MPoly.size, s = b.readInt32LE(q), n = b.readInt32LE(q + 4); L.push('f ' + Array.from({ length: n }, (_, j) => { const e = b.readUInt32LE(l.o + (s + j) * S.MLoop.size) + 1; return u ? `${e}/${s + j + 1}` : e; }).join(' ')); }
  fs.writeFileSync(path.join(out, name.replace(/[^\w.-]/g, '_') + '.obj'), L.join('\n') + '\n');
  console.log(name, I('totvert'), 'điểm', I('totpoly'), 'mặt', u ? 'có uv' : 'không uv', 'cỡ', sz.map(x => x.toFixed(2)).join(' '));
}
