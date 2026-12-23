// Nặn các cụm mây tích thành khối ba chiều, cho ánh sáng đi xuyên từ sáu hướng rồi nướng ra hai tấm ảnh.
// node tools/nan_may.js cum <số> <thư mục tạm>   : tính một cụm (chạy song song được)
// node tools/nan_may.js ghep <thư mục tạm> <thư mục ra> : ghép tám cụm thành may_a.png (phải, trên, sau, độ đặc) và may_b.png (trái, dưới, trước, độ đặc)
const fs = require('fs'), zlib = require('zlib');
const N = 384, M = 176, COLS = 4, ROWS = 2;
function png(path, w, h, px) {
	const crcT = Array.from({ length: 256 }, (_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1; return n >>> 0; });
	const chunk = (t, d) => { const b = Buffer.concat([Buffer.from(t), d]); let c = 0xffffffff; for (const x of b) c = crcT[(c ^ x) & 255] ^ (c >>> 8); const o = Buffer.alloc(b.length + 8); o.writeUInt32BE(d.length, 0); b.copy(o, 4); o.writeUInt32BE((c ^ 0xffffffff) >>> 0, b.length + 4); return o; };
	const raw = Buffer.alloc((w * 4 + 1) * h);
	for (let y = 0; y < h; y++) px.copy(raw, y * (w * 4 + 1) + 1, y * w * 4, (y + 1) * w * 4);
	const head = Buffer.alloc(13); head.writeUInt32BE(w, 0); head.writeUInt32BE(h, 4); head[8] = 8; head[9] = 6;
	fs.writeFileSync(path, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', head), chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]));
}
if (process.argv[2] === 'ghep') {
	const [, , , tmp, out] = process.argv, W = N * COLS, H = N * ROWS;
	for (const [name, ch] of [['may_a', [0, 2, 4]], ['may_b', [1, 3, 5]]]) {
		const px = Buffer.alloc(W * H * 4);
		for (let k = 0; k < COLS * ROWS; k++) {
			const b = fs.readFileSync(`${tmp}/cum${k}.bin`), f = new Float32Array(b.buffer, b.byteOffset, b.length / 4);
			for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
				const i = (y * N + x) * 7, o = ((y + (k / COLS | 0) * N) * W + x + (k % COLS) * N) * 4;
				for (let c = 0; c < 3; c++) px[o + c] = Math.min(255, Math.round(255 * Math.pow(f[i + ch[c]], 1)));
				px[o + 3] = Math.min(255, Math.round(255 * f[i + 6]));
			}
		}
		png(`${out}/${name}.png`, W, H, px);
	}
	process.exit();
}
const id = +process.argv[3], tmp = process.argv[4];
let sd = 1234567 + id * 7919;
const rnd = () => { sd = (sd * 1664525 + 1013904223) >>> 0; return sd / 4294967296; };
// hạt cho nhiễu ô
const T = 64, tab = new Float32Array(T * T * T * 3); for (let i = 0; i < tab.length; i++) tab[i] = rnd();
function bump(x, y, z) {            // 1 ở tâm ô, giảm dần: thành những múi tròn như súp lơ
	const a = Math.floor(x), b = Math.floor(y), c = Math.floor(z); let m = 9;
	for (let k = -1; k < 2; k++) for (let j = -1; j < 2; j++) for (let i = -1; i < 2; i++) {
		const q = (((c + k) & 63) * 4096 + ((b + j) & 63) * 64 + ((a + i) & 63)) * 3;
		const dx = a + i + tab[q] - x, dy = b + j + tab[q + 1] - y, dz = c + k + tab[q + 2] - z, d = dx * dx + dy * dy + dz * dz;
		if (d < m) m = d;
	}
	return 1 - Math.min(Math.sqrt(m), 1);
}
// bộ khung: chùm cầu xếp trên một đế rộng, giữa cao hơn hai bên
const balls = [];
const wide = 0.58 + 0.10 * rnd(), tall = 0.50 + 0.22 * rnd();
for (let i = 0; i < 34; i++) {
	const x = (rnd() * 2 - 1) * wide, up = Math.pow(rnd(), 1.2) * tall * (1 - Math.pow(Math.abs(x) / wide, 1.6) * 0.8);
	const r = (0.19 + 0.15 * rnd()) * (1 - 0.35 * Math.abs(x) / wide);
	balls.push([x, 0.36 - up, (rnd() * 2 - 1) * 0.16, r]);
}
const V = N * N * M, den = new Float32Array(V), S = 2 / N;
for (let z = 0; z < M; z++) for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
	const X = (x + 0.5) * S - 1, Y = (y + 0.5) * S - 1, Z = (z + 0.5 - M / 2) * S;
	let h = -9;
	for (const b of balls) { const dx = X - b[0], dy = (Y - b[1]) * (Y > b[1] ? 1.25 : 1), dz = Z - b[2]; const d = 1 - Math.sqrt(dx * dx + dy * dy + dz * dz) / b[3]; if (d > h) h = d; }
	if (h < -0.75) continue;
	const wx = X + 0.030 * Math.sin(Y * 11 + Z * 7), wy = Y + 0.030 * Math.sin(X * 9 + Z * 12);
	let w = 0.56 * bump(wx * 5 + 20, wy * 5 + 20, Z * 5 + 20);
	if (h + w * 1.5 < -0.15) continue;
	w += 0.27 * bump(wx * 11 + 30, wy * 11 + 30, Z * 11 + 30) + 0.12 * bump(wx * 24 + 30, wy * 24 + 30, Z * 24 + 30) + 0.05 * bump(wx * 50 + 60, wy * 50 + 60, Z * 50 + 60);
	const e = h * 0.80 + (w - 0.50) * 1.25, rim = Math.max(Math.abs(X), Math.abs(Y));
	const v = Math.min(1, Math.max(0, e * 3.2)) * Math.min(1, Math.max(0, (0.97 - rim) * 9));
	den[(z * N + y) * N + x] = v * v * (3 - 2 * v);
}
// phần mỗi điểm góp vào mắt nhìn từ phía trước
const SIG = 26 * S, wt = new Float32Array(V), img = new Float32Array(N * N * 7);
for (let i = 0; i < N * N; i++) { let t = 1; for (let z = 0; z < M && t > 0.002; z++) { const q = z * N * N + i, a = 1 - Math.exp(-den[q] * SIG); wt[q] = t * a; t *= 1 - a; } img[i * 7 + 6] = 1 - t; }
// đi từng lớp theo hướng sáng, bóng nhòe dần theo quãng đường
function march(dir, U, W, L, at) {
	let tau = new Float32Array(U * W), nx = new Float32Array(U * W);
	for (let l = 0; l < L; l++) {
		for (let v = 0; v < W; v++) for (let u = 0; u < U; u++) {
			const i = v * U + u, q = at(u, v, l), t = tau[i];
			if (wt[q] > 0) {
				const s = 0.50 * Math.exp(-t * 0.95) + 0.30 * Math.exp(-t * 0.26) + 0.20 * Math.exp(-t * 0.075);
				img[(q % (N * N)) * 7 + dir] += wt[q] * s;
			}
			const a = tau[u > 0 ? i - 1 : i], b = tau[u < U - 1 ? i + 1 : i], c = tau[v > 0 ? i - U : i], d = tau[v < W - 1 ? i + U : i];
			nx[i] = t * 0.60 + (a + b + c + d) * 0.10 + den[q] * SIG;
		}
		[tau, nx] = [nx, tau];
	}
}
const P = N * N;
march(0, N, M, N, (y, z, l) => z * P + y * N + (N - 1 - l));   // sáng từ phải
march(1, N, M, N, (y, z, l) => z * P + y * N + l);             // từ trái
march(2, N, M, N, (x, z, l) => z * P + l * N + x);             // từ trên
march(3, N, M, N, (x, z, l) => z * P + (N - 1 - l) * N + x);   // từ dưới
march(4, N, N, M, (x, y, l) => (M - 1 - l) * P + y * N + x);   // từ sau
march(5, N, N, M, (x, y, l) => l * P + y * N + x);             // từ trước
for (let i = 0; i < P; i++) { const a = Math.max(img[i * 7 + 6], 1e-4); for (let c = 0; c < 6; c++) img[i * 7 + c] /= a; }
fs.writeFileSync(`${tmp}/cum${id}.bin`, Buffer.from(img.buffer));
