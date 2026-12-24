// Hạ tệp WAV 24 bit 48 kHz xuống 16 bit 32 kHz cho nhẹ, nối vòng không hở: node tools/nhac.js vào.wav ra.wav
const fs = require('fs');
const [src, out] = process.argv.slice(2);
const b = fs.readFileSync(src);
let i = 12, data, bits, rate, ch;
while (i < b.length - 8) {
	const id = b.toString('latin1', i, i + 4), n = b.readUInt32LE(i + 4);
	if (id === 'fmt ') { ch = b.readUInt16LE(i + 10); rate = b.readUInt32LE(i + 12); bits = b.readUInt16LE(i + 22); }
	if (id === 'data') { data = b.subarray(i + 8, i + 8 + n); break; }
	i += 8 + n + (n & 1);
}
if (bits !== 24 || rate !== 48000 || ch !== 2) throw 'chỉ nhận 24 bit, 48 kHz, hai kênh: ' + [bits, rate, ch];
const N = Math.floor(data.length / 6), M = Math.floor(N * 2 / 3), H = 24, cut = 0.92 * 2 / 3;
const x = [new Float32Array(N), new Float32Array(N)];
for (let k = 0; k < N; k++) for (let c = 0; c < 2; c++) x[c][k] = data.readIntLE(k * 6 + c * 3, 3) / 8388608;
const taps = [0, 0.5].map(f => { const t = []; let s = 0; for (let j = -H; j <= H; j++) { const u = j - f, w = 0.5 + 0.5 * Math.cos(Math.PI * u / (H + 1)); const v = (u === 0 ? cut : Math.sin(Math.PI * cut * u) / (Math.PI * u)) * w; t.push(v); s += v; } return t.map(v => v / s); });
const o = Buffer.alloc(44 + M * 4);
o.write('RIFF', 0); o.writeUInt32LE(36 + M * 4, 4); o.write('WAVEfmt ', 8); o.writeUInt32LE(16, 16); o.writeUInt16LE(1, 20); o.writeUInt16LE(2, 22); o.writeUInt32LE(32000, 24); o.writeUInt32LE(128000, 28); o.writeUInt16LE(4, 32); o.writeUInt16LE(16, 34); o.write('data', 36); o.writeUInt32LE(M * 4, 40);
let peak = 0, sum = 0;
for (let k = 0; k < M; k++) for (let c = 0; c < 2; c++) {
	const p = k * 1.5, q = Math.floor(p), t = taps[p === q ? 0 : 1]; let v = 0;
	for (let j = -H; j <= H; j++) v += x[c][(q + j + N) % N] * t[j + H];
	peak = Math.max(peak, Math.abs(v)); sum += v * v;
	o.writeInt16LE(Math.max(-32768, Math.min(32767, Math.round(v * 32767))), 44 + k * 4 + c * 2);
}
fs.writeFileSync(out, o);
console.log(out, (M / 32000).toFixed(1) + ' giây', (o.length / 1e6).toFixed(1) + ' MB', 'đỉnh ' + peak.toFixed(2), 'to trung bình ' + (20 * Math.log10(Math.sqrt(sum / M / 2))).toFixed(1) + ' dB');
