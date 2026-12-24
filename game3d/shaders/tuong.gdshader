shader_type spatial;
// Chất liệu chung cho tượng nặn khổng lồ (Quỷ Đế, bàn tay thần ma): da, sừng, răng, mắt, vàng, râu tóc, vải; vân linh lực cháy trong khe.
// COLOR: r bóng hốc, g chất liệu (0 da, 1 sừng/móng, 2 răng, 3 mắt/ngọc, 4 họng, 5 vàng, 6 râu/hạt, 7 vải), b khắc hoa văn, a độ lồi.
render_mode cull_back, unshaded, blend_mix, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 moon = vec3(0.35, 0.75, -0.55);
uniform vec3 rim_c = vec3(0.55, 0.45, 0.95);
uniform vec3 fire = vec3(0.45, 0.20, 1.0);
uniform vec3 skin_a = vec3(0.045, 0.050, 0.065);
uniform vec3 skin_b = vec3(0.30, 0.33, 0.36);
uniform vec3 gold_a = vec3(0.12, 0.060, 0.020);
uniform vec3 gold_b = vec3(0.90, 0.58, 0.22);
uniform vec3 hair_a = vec3(0.030, 0.028, 0.040);
uniform vec3 hair_b = vec3(0.34, 0.33, 0.40);
uniform vec3 cloth_a = vec3(0.020, 0.012, 0.026);
uniform vec3 cloth_b = vec3(0.17, 0.055, 0.11);
uniform vec3 eye = vec3(0.45, 1.0, 0.80);
uniform float gloss_skin = 0.35;
uniform float vein = 1.0;            // vân nứt sáng trên da
uniform float grain = 1.0;           // độ sần
uniform float low = -99.0;           // dưới cao độ này thân tan thành khói
uniform int mark = 0;                // ấn giữa lòng bàn tay: 1 pháp luân, 2 thái cực, 3 xoáy ma
instance uniform float fade = 1.0;
instance uniform float power = 0.0;
varying vec3 q;
varying vec3 qn;
varying flat int mt;
void vertex() { mt = int(COLOR.g * 255.0 / 32.0); q = VERTEX; qn = NORMAL; }
float tri(vec3 p, vec3 w) { return texture(noise, p.zy).r * w.x + texture(noise, p.xz).r * w.y + texture(noise, p.xy).r * w.z; }
float leiwen(vec2 p) {
	vec2 c = floor(p); p = fract(p) * 2.0 - 1.0;
	if (mod(c.x + c.y, 2.0) > 0.5) p.x = -p.x;
	float r = max(abs(p.x), abs(p.y)), a = atan(p.y, p.x) / TAU;
	float s = abs(fract(r * 2.6 - a) - 0.5) * 2.0;
	return smoothstep(0.60, 0.80, s) * smoothstep(0.98, 0.90, r) * smoothstep(0.05, 0.14, r);
}
float line(float d, float w) { return smoothstep(w, w * 0.4, abs(d)); }
float sigil(vec2 p) {
	float r = length(p), a = atan(p.y, p.x), o = 0.0;
	if (mark == 1) {
		o = line(r - 0.30, 0.018) + line(r - 0.25, 0.010) + line(r - 0.075, 0.014);
		float s = abs(fract(a / TAU * 8.0) - 0.5) / 8.0 * TAU * r;
		o += line(0.0 + s, 0.012) * step(0.075, r) * step(r, 0.25);
		float g = abs(fract(a / TAU * 8.0 + 0.5) - 0.5) / 8.0 * TAU * r;
		o += smoothstep(0.030, 0.018, length(vec2(g, r - 0.345)));
	} else if (mark == 2) {
		float t = TIME * 0.6; vec2 z = vec2(p.x * cos(t) - p.y * sin(t), p.x * sin(t) + p.y * cos(t)) / 0.27;
		float l = length(z), side = z.x > 0.0 ? 1.0 : 0.0;
		if (length(z - vec2(0.0, 0.5)) < 0.5) side = 1.0;
		if (length(z + vec2(0.0, 0.5)) < 0.5) side = 0.0;
		if (length(z - vec2(0.0, 0.5)) < 0.14) side = 0.0;
		if (length(z + vec2(0.0, 0.5)) < 0.14) side = 1.0;
		o = side * step(l, 1.0) * 0.75 + line(l - 1.0, 0.06) + line(l - 1.22, 0.04);
	} else if (mark == 3) {
		o = line(sin(a * 3.0 + r * 34.0 - TIME * 3.0), 0.75) * smoothstep(0.34, 0.22, r) * smoothstep(0.02, 0.08, r) + smoothstep(0.075, 0.03, r) + line(r - 0.33, 0.014);
	}
	return clamp(o, 0.0, 1.0);
}
void fragment() {
	int k = mt;
	vec3 n = normalize(qn), w = pow(abs(n), vec3(4.0)); w /= w.x + w.y + w.z;
	float a = tri(q * 0.9, w), b = tri(q * 3.7, w), c = tri(q * 11.0, w);
	float ao = COLOR.r * COLOR.r * 0.85 + COLOR.r * 0.15, rg = k == 0 ? grain : 1.0, wear = smoothstep(0.52, 0.72, COLOR.a + (b - 0.5) * 0.22 * rg), pit = smoothstep(0.50, 0.34, COLOR.a + (b - 0.5) * 0.15 * rg);
	float cut = (k == 5 && COLOR.b > 0.3) ? leiwen(vec2(abs(q.x) + q.z * 0.6, q.y) * 4.2) * smoothstep(0.3, 0.6, max(n.z, abs(n.x))) : 0.0;
	if (k == 0) ao = mix(mix(ao, 1.0, 0.65), ao, smoothstep(0.0, 0.12, grain));   // da nhẵn thì bớt rãnh tối
	float hgt = a * 0.030 + b * 0.020 + c * 0.012 - cut * 0.020;
	hgt *= k == 0 ? grain : 1.0;
	if (k == 1) hgt += 0.006 * sin(q.y * 70.0 + q.x * 60.0 + a * 12.0);
	if (k == 7) hgt += 0.030 * a;
	float crack = 0.0;
	if (k == 0 && vein > 0.0) crack = smoothstep(0.045, 0.008, abs(a - 0.5) + 0.35 * abs(b - 0.5)) * vein;
	hgt -= crack * 0.02;
	vec3 N = normalize(NORMAL), px = dFdx(VERTEX), py = dFdy(VERTEX);
	float hs = length(px) / max(length(dFdx(q)), 1e-5);
	vec3 r1 = cross(py, N), r2 = cross(N, px); float det = dot(px, r1);
	N = normalize(abs(det) * N - sign(det) * (dFdx(hgt) * r1 + dFdy(hgt) * r2) * hs * 0.9);
	vec3 wn = (INV_VIEW_MATRIX * vec4(N, 0.0)).xyz;
	float ndv = clamp(dot(N, VIEW), 0.0, 1.0);
	vec3 col; float gloss = gloss_skin;
	if (k == 1) { col = mix(vec3(0.060, 0.050, 0.055), vec3(0.42, 0.36, 0.33), smoothstep(0.30, 0.8, b * 0.5 + wear * 0.6)); gloss = 0.45; }
	else if (k == 2) { col = mix(vec3(0.26, 0.19, 0.12), vec3(0.80, 0.74, 0.60), smoothstep(0.25, 0.75, COLOR.r)); gloss = 0.5; }
	else if (k == 4) col = fire * 0.05;
	else if (k == 5) { col = mix(gold_a, gold_b, smoothstep(0.25, 0.85, b * 0.6 + wear * 0.55)) * (1.0 - 0.6 * cut); gloss = 0.9; }
	else if (k == 6) { col = mix(hair_a, hair_b, smoothstep(0.30, 0.95, wear * 0.8 + b * 0.4)); gloss = 0.4; }
	else if (k == 7) { col = mix(cloth_a, cloth_b, smoothstep(0.3, 0.75, a * 0.7 + b * 0.35)); gloss = 0.12;
		col += gold_b * 0.22 * smoothstep(0.62, 0.70, texture(noise, q.xy * 0.55 + 0.3).r) * step(0.56, b); }
	else col = mix(mix(skin_a, skin_b, smoothstep(0.30, 0.75, mix(0.55, a * 0.6 + b * 0.5, grain))), skin_b * 1.45, wear * 0.6 * smoothstep(0.0, 0.12, grain));
	if (k != 3) col = mix(col, col * 0.35, pit * 0.7 * (k == 0 ? grain : 1.0));
	vec3 md = normalize(moon);
	float key = clamp(dot(wn, md), 0.0, 1.0), up = wn.y * 0.5 + 0.5;
	float rim = pow(1.0 - ndv, 2.6) * smoothstep(-0.35, 0.65, dot(wn, md));
	vec3 hv = normalize(VIEW + (VIEW_MATRIX * vec4(normalize(vec3(-0.3, 0.8, 0.0) - 0.2 * md), 0.0)).xyz);
	float spec = pow(clamp(dot(N, hv), 0.0, 1.0), 24.0) * gloss;
	float env = smoothstep(0.35, 0.65, texture(noise, reflect(-VIEW, N).xy * 0.35).r) * gloss * mix(0.4, 1.0, rg);
	vec3 o = col * (vec3(0.82, 0.80, 0.92) * up + vec3(0.30, 0.27, 0.30) + rim_c * key * 2.0 + env * 0.9) * ao;
	o += (vec3(0.80, 0.80, 0.88) * spec * (0.4 + b) + rim_c * rim * 0.95) * ao;
	float beat = 0.7 + 0.3 * sin(TIME * 5.0 + q.y * 3.0);
	o += fire * crack * (0.25 + 1.4 * power) * (0.3 + 1.2 * b) * beat + fire * cut * power * 0.7;
	if (k == 4) o += fire * (0.35 + 0.9 * power) * (0.4 + b);
	if (k == 3) o = eye * (0.55 + 1.3 * power) * (0.35 + 1.1 * b + 0.8 * ndv * ndv) + vec3(0.7) * spec;
	if (mark > 0 && k == 0 && n.z > 0.2 && length(q.xy) < 0.45) o = mix(o, fire * 1.5 + vec3(0.25) * power, sigil(q.xy) * (0.35 + 0.65 * power) * smoothstep(0.2, 0.5, n.z));
	float gone = fade * 1.3 - a * 0.9 - 0.15;
	if (gone < 0.0 && fade < 0.995) discard;
	o += fire * smoothstep(0.14, 0.0, gone) * 1.2 * step(fade, 0.995);
	float melt = q.y - low + (a - 0.5) * 1.6;
	if (melt < 0.0) discard;
	o = mix(o * 0.25 + fire * 0.10, o, smoothstep(0.0, 0.55, melt));
	ALBEDO = o;
	ALPHA = 1.0;
}
