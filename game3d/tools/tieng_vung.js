// Tổng hợp tiếng nền của từng vùng bằng toán, nối vòng không hở: node tools/tieng_vung.js
const fs = require('fs'), R = 24000, T = Math.PI * 2;
let sd = 11;
const rnd = () => { sd = (sd * 1664525 + 1013904223) >>> 0; return sd / 2147483648 - 1; };
const u = () => rnd() * .5 + .5;
const L = 12, N = L * R;                    // vòng dài 12 giây; mọi dao động chậm đều là bội của 1/12 Hz
const slow = (t, k, p) => Math.sin(T * k * t / L + p);
// gió: tiếng ồn qua lọc dải, chạy thêm 1 giây trước để đoạn nối liền mạch
function wind(a, fc, q, g) {
	const x = new Float64Array(N + R); let l = 0, b = 0;
	for (let i = 0; i < N + R; i++) { const t = i / R, f = 2 * Math.sin(Math.PI * Math.min(fc(t), R / 7) / R); l += f * b; const h = rnd() - l - q * b; b += f * h; x[i] = b * g(t); }
	for (let i = 0; i < N; i++) { const k = i < R ? i / R : 1; a[i] += i < R ? x[i] * Math.sqrt(k) + x[N + i] * Math.sqrt(1 - k) : x[i]; }
}
const put = (a, at, len, f) => { const s = Math.floor(at * R); for (let i = 0; i < len * R; i++) a[(s + i) % N] += f(i / R); };
function save(n, f, rms) {
	const a = new Float64Array(N); f(a);
	let s = 0, m = 0; for (const x of a) s += x * x; s = Math.sqrt(s / N);
	for (let i = 0; i < N; i++) { a[i] = Math.tanh(a[i] / s * rms * 1.0); m = Math.max(m, Math.abs(a[i])); }
	const b = Buffer.alloc(44 + N * 2);
	b.write('RIFF', 0); b.writeUInt32LE(36 + N * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(R, 24); b.writeUInt32LE(R * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(N * 2, 40);
	for (let i = 0; i < N; i++) b.writeInt16LE(Math.round(a[i] * 32000), 44 + i * 2);
	fs.writeFileSync(`sounds/${n}.wav`, b);
	let seam = Math.abs(a[0] - a[N - 1]), avg = 0; for (let i = 1; i < N; i++) avg += Math.abs(a[i] - a[i - 1]);
	console.log(n, 'đỉnh', m.toFixed(2), 'chỗ nối', seam.toFixed(4), 'bước thường', (avg / N).toFixed(4));
}
// chim: vài nốt trượt ngắn, cao và thưa
const bird = (a, at, f, g, k) => { for (let j = 0; j < k; j++) { let p = 0; const d = .07 + .05 * u(), up = (u() - .4) * 5; put(a, at + j * (.13 + .03 * u()), d, t => { p += T * f * (1 + up * t + .02 * Math.sin(t * 190)) / R; return Math.sin(p) * Math.sin(Math.PI * t / d) * g; }); } };
const drop = (a, at, f, g) => { let p = 0; put(a, at, .16, t => { p += T * f * (1 + 5 * t) / R; return Math.sin(p) * Math.exp(-t * 34) * g; }); };
const bell = (a, at, f, g, d) => put(a, at, 4, t => { let x = 0; for (const [r, k, q] of [[1, 1, 1], [2.76, .5, 1.7], [5.4, .22, 3]]) x += Math.sin(T * f * r * t) * k * Math.exp(-t * d * q); return x * g * Math.min(1, t * 30); });

save('nen_rung', a => {
	wind(a, t => 420 + 170 * slow(t, 1, 0) + 80 * slow(t, 3, 2), .5, t => .55 + .3 * slow(t, 2, 1));
	wind(a, t => 1700 + 400 * slow(t, 2, 4), .4, t => .06 + .045 * slow(t, 1, 3));          // lá xào xạc
	for (let i = 0; i < 9; i++) bird(a, u() * L, 2300 + 1700 * u(), .16 + .16 * u(), 2 + Math.floor(u() * 4));
}, .13);
save('nen_kiem', a => {
	wind(a, t => 300 + 190 * slow(t, 1, 1) + 60 * slow(t, 5, 0), .22, t => .8 + .4 * slow(t, 2, 0));
	wind(a, t => 1150 + 420 * slow(t, 2, 2), .10, t => .16 + .14 * slow(t, 1, 5));         // gió rít qua lưỡi kiếm
	for (let i = 0; i < 7; i++) bell(a, u() * L, [880, 1174.7, 1318.5, 1568, 1760][Math.floor(u() * 5)], .13 + .12 * u(), .9);
}, .13);
save('nen_huyet', a => {
	for (const [f, g] of [[55, 1], [82.5, .5], [110, .22], [58.25, .45]]) { const w = Math.round(f * L) / L; for (let i = 0; i < N; i++) { const t = i / R; a[i] += Math.sin(T * w * t + 1.2 * slow(t, 2, f)) * g * (.7 + .3 * slow(t, 3, f)) * .5; } }
	wind(a, t => 240 + 90 * slow(t, 1, 0), .3, t => .5 + .25 * slow(t, 2, 1));
	for (let i = 0; i < 26; i++) drop(a, u() * L, 130 + 150 * u(), .5 + .5 * u());         // máu sủi bọt
}, .16);
save('nen_duoc', a => {
	wind(a, t => 620 + 160 * slow(t, 2, 0), .45, t => .22 + .06 * slow(t, 3, 1));           // suối chảy
	wind(a, t => 1350 + 250 * slow(t, 5, 0), .35, t => .06 + .025 * slow(t, 4, 1));
	for (let i = 0; i < 46; i++) drop(a, u() * L, 520 + 620 * u(), .10 + .16 * u());
	for (let i = 0; i < 6; i++) bird(a, u() * L, 1700 + 900 * u(), .12 + .1 * u(), 2 + Math.floor(u() * 3));
	for (let i = 0; i < 4; i++) bell(a, u() * L, [523.3, 659.3, 784, 1046.5][i], .07, 1.2);
}, .12);
