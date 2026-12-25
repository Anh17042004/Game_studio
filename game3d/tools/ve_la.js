// Vẽ chùm lá kiểu tranh tay: trái là lá tròn, giữa là lá thông, phải là hoa. R: sáng tối từng lá, G: gốc tới ngọn lá, A: hình lá.
// node tools/ve_la.js -> assets/env/tex/la_ve.png, co_ve.png (cỏ: ba khóm), truc_ve.png (lá trúc: ba kiểu cành)
const zlib = require('zlib'), fs = require('fs'), path = require('path');
const S = 512, W = S * 3, SS = 3;
let sd = 7; const rnd = () => { sd = (sd * 1664525 + 1013904223) >>> 0; return sd / 4294967296 };
const px = Buffer.alloc(W * S * 4);
function sheet(list, shape, thin = 1) {
	const out = Buffer.alloc(S * S * 4);
	for (let y = 0; y < S; y++) for (let x = 0; x < S; x++) {
		let r = 0, g = 0, a = 0;
		for (let j = 0; j < SS; j++) for (let i = 0; i < SS; i++) {
			const u = ((x + (i + .5) / SS) / S - .5) / thin, v = .5 - (y + (j + .5) / SS) / S;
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
// lá trúc: vài nhánh nhỏ, mỗi nhánh xòe ba tới năm lá dài nhọn hơi rủ
const bamboo = (n, open) => { const L = []; for (let i = 0; i < n; i++) { const k = i / n, h = rnd() * 6.283, d = .30 * Math.sqrt(rnd()) * (1 - .2 * k), x = Math.cos(h) * d * open, y = Math.sin(h) * d + .07, m = 3 + (rnd() * 2.4 | 0), a0 = -Math.PI / 2 + x * 3.2 + (rnd() - .5) * 1.5; for (let j = 0; j < m; j++) L.push(mk(x, y, a0 + (j - (m - 1) / 2) * (.34 + rnd() * .14), .15 + rnd() * .09, .40 + .46 * k + rnd() * .14, { w: .058 + rnd() * .024 })) } return L };
const lance = (t, w, l) => { if (t < 0 || t > 1) return null; const h = l.w * Math.pow(Math.sin(Math.pow(t, .55) * Math.PI), .75); return Math.abs(w) > h ? null : (Math.abs(w) < .012 ? .84 : (w > 0 ? 1 : .88)) };
PNG('truc_ve.png', [sheet(bamboo(46, 1), lance), sheet(bamboo(34, 1.15), lance), sheet(bamboo(24, .8), lance)]);
// bỉ ngạn hoa: cuống thẳng, cánh mảnh cuộn ngược, nhị dài vươn cong lên. Nửa trên ảnh là hoa, nửa dưới là cuống
const lily = (n, big) => { const L = [], cx = (rnd() - .5) * .06, cy = .17; L.push(mk(cx * .3, -.5, Math.PI / 2 - cx * .5, .68, .62, { w: .012, b2: 0, stem: 1 }));
	for (let i = 0; i < n; i++) { const a = Math.PI * (-.12 + 1.24 * (i + .5) / n) + (rnd() - .5) * .16, side = Math.cos(a) > 0 ? 1 : -1; for (let j = 0; j < 2; j++) L.push(mk(cx, cy, a + (rnd() - .5) * .2, big * (.17 + rnd() * .05), .62 + .3 * rnd(), { w: .085, b2: side * (.45 + rnd() * .4) })) }
	for (let i = 0; i < n + 3; i++) { const a = Math.PI * (.02 + .96 * (i + .5) / (n + 3)) + (rnd() - .5) * .1, side = Math.cos(a) > 0 ? -1 : 1; L.push(mk(cx, cy, a, big * (.25 + rnd() * .05), .95, { w: .012, b2: side * (-.28 - rnd() * .2), tip: 1 })) } return L };
const lilyShape = (t, w, l) => { if (t < 0 || t > 1) return null; const d = Math.abs(w - l.b2 * t * t); if (l.stem) return d > l.w ? null : .9; if (l.tip) return d > (t > .93 ? .035 : l.w) ? null : 1; return d > l.w * Math.pow(Math.sin(Math.pow(t, .8) * Math.PI), .6) ? null : (d < .015 ? 1 : .86) };
PNG('bi_ngan.png', [sheet(lily(7, 1), lilyShape), sheet(lily(6, .86), lilyShape), sheet(lily(8, 1.08), lilyShape)]);
// linh thảo Cổ Dược Viên: dương xỉ ngọn cuộn, hoa chuông rủ, hoa sao mọc chùm. G trên 0.5 là chỗ phát sáng
const fern = () => { const L = []; for (let f of [0, 4, 1, 3, 2]) { const a = Math.PI / 2 + (f - 2) * .30, big = .92 - Math.abs(f - 2) * .15, b2 = (f - 2) * .17; L.push(mk(0, -.5, a, big, .60, { w: .008, b2, k: 0 }));
	for (let i = 3; i < 17; i++) { const t = i / 17, x = t * big, y = b2 * t * t * big, px_ = x * Math.cos(a) - y * Math.sin(a), py = -.5 + x * Math.sin(a) + y * Math.cos(a), dir = a + Math.atan(2 * b2 * t); for (const s of [-1, 1]) L.push(mk(px_, py, dir + s * 1.02, .098 * Math.sin(Math.pow(1 - t, .7) * Math.PI * .86 + .12) + .012, .55 + .4 * t, { w: .17, b2: 0, k: 1, hot: t > .70 ? 1 : 0 })) }
	} return L };
const bell = () => { const L = []; for (let f = 0; f < 4; f++) { const a = Math.PI / 2 + (f - 1.5) * .17, big = .78 + .12 * (f % 2), b2 = (f < 2 ? 1 : -1) * -.12; L.push(mk(0, -.5, a, big, .55, { w: .008, b2, k: 0 }));
	for (let i = 0; i < 5; i++) { const t = .50 + i * .115, x = t * big, y = b2 * t * t * big, X = x * Math.cos(a) - y * Math.sin(a) + (i % 2 ? .035 : -.035), Y = -.5 + x * Math.sin(a) + y * Math.cos(a) - .01; for (let p = -1; p < 2; p++) L.push(mk(X, Y, -Math.PI / 2 + p * .34, .125 - i * .012, .72 + .26 * (p === 0), { w: .26, b2: p * .5, k: 1, hot: 1 })) } }
	for (let i = 0; i < 9; i++) L.push(mk((rnd() - .5) * .1, -.5, Math.PI / 2 + (rnd() - .5) * 1.5, .26 + rnd() * .14, .5 + rnd() * .3, { w: .13, b2: (rnd() - .5) * .5, k: 1, hot: 0 })); return L };
const star = () => { const L = []; for (let i = 0; i < 14; i++) L.push(mk((rnd() - .5) * .16, -.5, Math.PI / 2 + (rnd() - .5) * 1.7, .34 + rnd() * .22, .5 + rnd() * .3, { w: .11, b2: (rnd() - .5) * .5, k: 1, hot: 0 }));
	for (let f = 0; f < 6; f++) { const x = (f - 2.5) * .145, y = .10 + (f * 37 % 5) * .062, a = Math.atan2(y + .5, x); L.push(mk(0, -.5, a, Math.hypot(x, y + .5), .55, { w: .007, b2: 0, k: 0 })); for (let p = 0; p < 6; p++) L.push(mk(x, y, p * 1.0472 + f, .092, .80 + .18 * (p % 2), { w: .27, b2: 0, k: 1, hot: 1 })); for (let p = 0; p < 6; p++) L.push(mk(x, y, p * 1.0472 + f + .5, .030, 1, { w: .5, b2: 0, k: 1, hot: 1 })) } return L };
const herb = (t, w, l) => { if (t < 0 || t > 1) return null; const d = Math.abs(w - l.b2 * t * t); return d > (l.k ? l.w * Math.pow(Math.sin(Math.pow(t, .8) * Math.PI), .7) : l.w / l.l * (1.2 - t * .7)) ? null : (d < .02 ? .84 : 1) };
// kênh G ở đây không phải dọc lá mà là chỗ phát sáng
const lit = list => { const hot = sheet(list.map(l => ({ ...l, b: l.hot ? 1 : 0 })), (t, w, l) => herb(t, w, l) === null ? null : 1), base = sheet(list, herb); for (let i = 0; i < base.length; i += 4) base[i + 1] = hot[i]; return base };
if (!process.argv[2] || process.argv[2] === 'thao') PNG('thao_ve.png', [lit(fern()), lit(bell()), lit(star())]);
// cây ở gần: lá phong xòe bảy thùy, dải liễu rủ (thẻ cao gấp ba bề ngang nên vẽ theo tỉ lệ thật rồi nén ngang), chùm hoa liễu thưa hơn
const maple = (t, w) => {
	const x = t - .30, d = Math.hypot(x, w); if (t >= 0 && t < .30 && Math.abs(w) < .014) return .55; if (d > .72) return null;
	const a = Math.atan2(w, x); let v = null;
	for (const [e, len, wide] of [[0, .70, .15], [.62, .62, .14], [-.62, .62, .14], [1.28, .47, .12], [-1.28, .47, .12], [2.05, .27, .08], [-2.05, .27, .08]]) {
		const q = d * Math.cos(a - e) / len, s = Math.abs(d * Math.sin(a - e)); if (q < 0 || q > 1) continue;
		if (s < wide * Math.pow(Math.sin(Math.pow(q, .75) * Math.PI), .85) + .035 * (1 - q)) v = s < .012 ? .84 : (Math.sin(a - e) > 0 ? 1 : .92);
	} return v;
};
const spread = []; for (let i = 0; i < 64; i++) { const k = i / 64, a = rnd() * 6.283, d = (1 - k * .55) * .37 * Math.sqrt(rnd()); spread.push(mk(Math.cos(a) * d, Math.sin(a) * d * .72 + .05, -Math.PI / 2 + Math.cos(a) * .9 + (rnd() - .5) * 1.5, .165 + rnd() * .06, .50 + .42 * k + rnd() * .10)) }
const drape = (n, many) => { const L = []; for (let s = 0; s < n; s++) { const x0 = (s + .5) / n - .5, long = .62 + rnd() * .36, bow = (rnd() - .5) * .16, f = rnd() * 6.283; const at = t => [(x0 * (.16 + .74 * Math.sqrt(t)) + bow * t * t + .012 * Math.sin(t * 9 + f)) / 3, .495 - t * long];
	for (let i = 0; i < 12; i++) { const [x, y] = at(i / 12), [x2, y2] = at((i + 1.15) / 12); L.push(mk(x, y, Math.atan2(y2 - y, x2 - x), Math.hypot(x2 - x, y2 - y), .42, { stem: 1 })) }
	for (let i = 0; i < many; i++) { const t = Math.pow((i + rnd()) / many, .9), [x, y] = at(t), side = i % 2 ? 1 : -1; L.push(mk(x, y, -Math.PI / 2 + side * (.12 + rnd() * .34) * (1 - .4 * t), .062 + rnd() * .034 - .02 * t, .58 + rnd() * .34 - .12 * t, { w: .058 + rnd() * .022 })) } } return L };
const willow = (t, w, l) => { if (t < 0 || t > 1) return null; if (l.stem) return Math.abs(w) * l.l > .0022 ? null : 1; return Math.abs(w) > l.w * Math.pow(Math.sin(Math.pow(t, .6) * Math.PI), .8) ? null : (w > 0 ? 1 : .88) };
PNG('cay_ve.png', [sheet(spread, maple), sheet(drape(5, 40), willow, 3), sheet(drape(4, 34), willow, 3)]);
