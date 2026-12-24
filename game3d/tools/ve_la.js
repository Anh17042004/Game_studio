// Vẽ chùm lá kiểu tranh tay: trái là lá tròn, giữa là lá thông, phải là hoa. R: sáng tối từng lá, G: gốc tới ngọn lá, A: hình lá.
// node tools/ve_la.js -> assets/env/tex/la_ve.png, co_ve.png (cỏ: ba khóm)
const zlib = require('zlib'), fs = require('fs'), path = require('path');
const S = 512, W = S * 3, SS = 3;
let sd = 7; const rnd = () => { sd = (sd * 1664525 + 1013904223) >>> 0; return sd / 4294967296 };
const px = Buffer.alloc(W * S * 4);
function sheet(list, shape) {
	const out = Buffer.alloc(S * S * 4);
	for (let y = 0; y < S; y++) for (let x = 0; x < S; x++) {
		let r = 0, g = 0, a = 0;
		for (let j = 0; j < SS; j++) for (let i = 0; i < SS; i++) {
			const u = (x + (i + .5) / SS) / S - .5, v = .5 - (y + (j + .5) / SS) / S;
			for (let k = list.length - 1; k >= 0; k--) {
				const l = list[k], dx = u - l.x, dy = v - l.y;
				if (dx * dx + dy * dy > l.l * l.l * 1.1) continue;
				const t = (dx * l.c + dy * l.s) / l.l, w = (-dx * l.s + dy * l.c) / l.l;
				const h = shape(t, w, l); if (h === null) continue;
				r += Math.min(l.b * h, 1); g += Math.min(Math.max(t, 0), 1); a++; break;
			}
		}
		const o = (y * S + x) * 4, n = SS * SS;
		if (a) { out[o] = r / a * 255; out[o + 1] = g / a * 255 } out[o + 3] = a / n * 255;
	}
	// lan màu ra ngoài mép để thu nhỏ không bị viền đen
	for (let p = 0; p < 12; p++) { const c = Buffer.from(out); for (let y = 1; y < S - 1; y++) for (let x = 1; x < S - 1; x++) { const o = (y * S + x) * 4; if (c[o] || c[o + 3]) continue; let m = 0, r = 0, g = 0; for (const q of [-4, 4, -S * 4, S * 4]) if (c[o + q]) { m++; r += c[o + q]; g += c[o + q + 1] } if (m) { out[o] = r / m; out[o + 1] = g / m } } }
	return out;
}
const mk = (x, y, a, l, b, e = {}) => ({ x, y, l, b, c: Math.cos(a), s: Math.sin(a), ...e });
// lá tròn: mọc tỏa từ giữa, lá trên cùng sáng nhất
let leaves = [];
for (let i = 0; i < 150; i++) { const k = i / 150, a = rnd() * 6.283, d = (1 - k * .8) * .36 * Math.sqrt(rnd()); leaves.push(mk(Math.cos(a) * d, Math.sin(a) * d - .02, a + (rnd() - .5) * 1.3, .095 + rnd() * .035, .50 + .42 * k + rnd() * .10, { w: .30 + rnd() * .10 })) }
const leaf = (t, w, l) => { if (t < 0 || t > 1) return null; const h = l.w * Math.pow(Math.sin(Math.pow(t, .72) * Math.PI), .8); return Math.abs(w) > h ? null : (Math.abs(w) < .025 ? .86 : (w > 0 ? 1 : .91)) };
// lá thông: chùm kim tỏa lên như quạt
let needles = [];
for (let i = 0; i < 300; i++) { const k = i / 300, h = rnd() * 6.283, q = Math.sqrt(rnd()), d = .30 * q * (1 - .15 * k), x = Math.cos(h) * d, y = Math.sin(h) * d * .62 - .05, a = Math.atan2(y + .16, x) + (rnd() - .5) * 1.1; needles.push(mk(x, y, a, .11 + rnd() * .10, .26 + .40 * k + 1.3 * Math.max(y + .1, 0) + rnd() * .16, { b2: (rnd() - .5) * .35 })) }
const needle = (t, w, l) => { if (t < 0 || t > 1) return null; const c = l.b2 * t * t; return Math.abs(w - c) > .036 * (1 - t * .75) ? null : 1 };
// cỏ mảnh: ba kiểu khóm, ngọn uốn cong rủ xuống
const blades = (n, tall, wild) => { const L = []; for (let i = 0; i < n; i++) { const k = i / n, x = (rnd() - .5) * .52, a = Math.PI / 2 - x * wild * 1.5 + (rnd() - .5) * .55 * wild; L.push(mk(x, -.5, a, tall * (.45 + .55 * rnd()) * (1 - .25 * k), .50 + .34 * k + rnd() * .18, { b2: (x > 0 ? -1 : 1) * (.05 + rnd() * .34) * wild, w: .013 + rnd() * .012 })) } return L };
const blade = (t, w, l) => { if (t < 0 || t > 1) return null; return Math.abs(w - l.b2 * t * t) > l.w * Math.pow(1 - t, .55) / l.l * .62 ? null : (w > l.b2 * t * t ? 1 : .88) };
// hoa năm cánh chụm dày
let bloom = [];
for (let i = 0; i < 60; i++) { const k = i / 60, a = rnd() * 6.283, d = (1 - k * .6) * .35 * Math.sqrt(rnd()), x = Math.cos(a) * d, y = Math.sin(a) * d, r = rnd() * 6.283, b = .62 + .30 * k + rnd() * .08, l = .062 + rnd() * .022; for (let p = 0; p < 5; p++) bloom.push(mk(x, y, r + p * 1.2566, l, b, { w: .42 })) }
const petal = (t, w, l) => { if (t < 0 || t > 1) return null; const h = l.w * Math.pow(Math.sin(Math.pow(t, 1.15) * Math.PI), .6); return Math.abs(w) > h ? null : (t < .24 ? .80 : 1) };
const PNG = (file, list) => {
	list.forEach((b, n) => { for (let y = 0; y < S; y++) b.copy(px, (y * W + n * S) * 4, y * S * 4, (y + 1) * S * 4) });
	save(file);
};
const T = []; for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; T[n] = c >>> 0 }
const crc = b => { let c = ~0; for (const x of b) c = T[(c ^ x) & 255] ^ (c >>> 8); return ~c >>> 0 };
const chunk = (t, d) => { const h = Buffer.alloc(4), e = Buffer.alloc(4), b = Buffer.concat([Buffer.from(t), d]); h.writeUInt32BE(d.length); e.writeUInt32BE(crc(b)); return Buffer.concat([h, b, e]) };
const save = file => {
const raw = Buffer.alloc((W * 4 + 1) * S); for (let y = 0; y < S; y++) px.copy(raw, y * (W * 4 + 1) + 1, y * W * 4, (y + 1) * W * 4);
const H = Buffer.alloc(13); H.writeUInt32BE(W); H.writeUInt32BE(S, 4); H[8] = 8; H[9] = 6;
fs.writeFileSync(path.join(__dirname, '../assets/env/tex/' + file), Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', H), chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]));
};
PNG('la_ve.png', [sheet(leaves, leaf), sheet(needles, needle), sheet(bloom, petal)]);
PNG('co_ve.png', [sheet(blades(30, .86, .8), blade), sheet(blades(22, .98, 1.1), blade), sheet(blades(40, .62, .9), blade)]);
