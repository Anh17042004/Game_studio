shader_type spatial;
// Da thần thú đúc như đồng cổ: gờ mòn ánh vàng, hốc sâu gỉ xanh đen, vân lôi khắc chìm rực lửa khi vận lực.
// COLOR: r bóng hốc, g chất liệu (0 da, 1 sừng, 2 răng, 3 mắt, 4 miệng, 5 vàng, 6 bờm), b chỗ khắc hoa văn, a độ lồi.
render_mode cull_back, unshaded, blend_mix, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 moon = vec3(0.35, 0.75, -0.55);         // sáng viền từ sau lưng
uniform vec3 rim_c = vec3(0.55, 0.62, 0.90);
uniform vec3 fire = vec3(1.0, 0.34, 0.06);
instance uniform float fade = 1.0;
instance uniform float power = 0.0;                   // vân lửa
instance uniform float maw = 0.0;                     // lửa trong họng hắt ra
varying vec3 q;
varying vec3 qn;
varying flat int mt;
void vertex() { mt = int(COLOR.g * 255.0 / 32.0); q = VERTEX; qn = NORMAL; }
float tri(vec3 p, vec3 w) { return texture(noise, p.zy).r * w.x + texture(noise, p.xz).r * w.y + texture(noise, p.xy).r * w.z; }
// vân lôi: xoắn vuông nối nhau
float leiwen(vec2 p) {
	vec2 c = floor(p); p = fract(p) * 2.0 - 1.0;
	if (mod(c.x + c.y, 2.0) > 0.5) p.x = -p.x;
	float r = max(abs(p.x), abs(p.y)), a = atan(p.y, p.x) / TAU;
	float s = abs(fract(r * 2.6 - a) - 0.5) * 2.0;
	return smoothstep(0.60, 0.80, s) * smoothstep(0.98, 0.90, r) * smoothstep(0.05, 0.14, r);
}
void fragment() {
	int k = mt;
	vec3 n = normalize(qn), w = pow(abs(n), vec3(4.0)); w /= w.x + w.y + w.z;
	float a = tri(q * 0.9, w), b = tri(q * 3.7, w), c = tri(q * 11.0, w);
	float ao = COLOR.r * COLOR.r * 0.85 + COLOR.r * 0.15, wear = smoothstep(0.53, 0.72, COLOR.a + (b - 0.5) * 0.22), pit = smoothstep(0.50, 0.34, COLOR.a + (b - 0.5) * 0.15);
	float cut = (k == 0 && COLOR.b > 0.02) ? leiwen(vec2(abs(q.x), q.y) * 7.5 + (a - 0.5) * 0.25) * smoothstep(0.35, 0.8, COLOR.b) * smoothstep(0.25, 0.55, n.z) * smoothstep(0.30, 0.52, a + (b - 0.5) * 0.5) : 0.0;
	// vân nhỏ đẩy pháp tuyến lên xuống nên mặt không trơn
	float hgt = a * 0.030 + b * 0.022 + c * 0.012 - cut * 0.018;
	if (k == 6) hgt += 0.010 * b;
	if (k == 1) hgt += 0.010 * sin(q.y * 70.0 + q.x * 60.0 + a * 12.0);
	vec3 N = normalize(NORMAL), px = dFdx(VERTEX), py = dFdy(VERTEX);
	float hs = length(px) / max(length(dFdx(q)), 1e-5);
	vec3 r1 = cross(py, N), r2 = cross(N, px); float det = dot(px, r1);
	vec3 g = sign(det) * (dFdx(hgt) * r1 + dFdy(hgt) * r2) * hs;
	N = normalize(abs(det) * N - g * 0.9);
	vec3 wn = (INV_VIEW_MATRIX * vec4(N, 0.0)).xyz;
	float ndv = clamp(dot(N, VIEW), 0.0, 1.0);
	vec3 col; float gloss = 0.25, glow = 0.0;
	if (k == 1) { col = mix(vec3(0.085, 0.070, 0.062), vec3(0.46, 0.36, 0.24), smoothstep(0.30, 0.75, b * 0.5 + wear * 0.6)); gloss = 0.35; }
	else if (k == 2) { col = mix(vec3(0.30, 0.19, 0.09), vec3(0.80, 0.70, 0.52), smoothstep(0.25, 0.75, COLOR.r + (b - 0.5) * 0.5)); gloss = 0.5; }
	else if (k == 4) { col = vec3(0.17, 0.020, 0.014) * (0.5 + b); gloss = 0.6; }
	else if (k == 5) { col = mix(vec3(0.16, 0.085, 0.022), vec3(0.95, 0.58, 0.17), smoothstep(0.25, 0.8, b * 0.6 + wear * 0.6)); gloss = 0.8; }
	else if (k == 6) { col = mix(vec3(0.050, 0.046, 0.055), vec3(0.34, 0.225, 0.125), smoothstep(0.30, 0.90, wear * 0.8 + b * 0.4)); }
	else { col = mix(vec3(0.085, 0.076, 0.074), vec3(0.27, 0.185, 0.115), smoothstep(0.3, 0.8, a * 0.6 + b * 0.5)); col = mix(col, vec3(0.72, 0.44, 0.17), wear * 0.85); gloss = 0.5; }
	if (k == 0 || k == 5 || k == 6) col = mix(col, vec3(0.035, 0.115, 0.095), pit * smoothstep(0.42, 0.62, a) * 0.8);      // gỉ đồng trong hốc
	col *= mix(1.0, 0.30, cut);
	// sáng: viền trăng sau lưng, trời hắt trên, lửa từ họng hắt lên
	float key = clamp(dot(wn, normalize(moon)), 0.0, 1.0), up = wn.y * 0.5 + 0.5;
	float rim = pow(1.0 - ndv, 3.0) * smoothstep(-0.25, 0.65, dot(wn, normalize(moon)));
	vec3 hv = normalize(VIEW + (VIEW_MATRIX * vec4(normalize(vec3(-0.3, 0.8, 0.0) - 0.2 * moon), 0.0)).xyz);
	float spec = pow(clamp(dot(N, hv), 0.0, 1.0), 22.0) * gloss;
	float low = clamp(-wn.y * 0.7 + 0.35, 0.0, 1.0) * smoothstep(1.7, 0.2, length(q - vec3(0.0, -0.45, 0.75)));
	vec3 o = col * (vec3(0.78, 0.76, 0.90) * up + vec3(0.30, 0.22, 0.18) + rim_c * key * 2.2) * ao;
	o += (vec3(0.65, 0.66, 0.78) * spec * (0.4 + b) + rim_c * rim * 0.9) * ao;
	o += (col * 3.2 + 0.03) * fire * low * maw * (0.35 + 0.65 * ao);
	o += fire * (cut * power * (0.35 + 1.1 * b) + pit * power * 0.10 * float(k == 0));
	if (k == 4) o += fire * maw * (0.12 + 0.75 * smoothstep(0.75, -0.2, q.z)) * (0.4 + 0.9 * b);
	if (k == 3) {
		if (abs(q.x) > 0.2) {
			// mắt lồi rực lửa, con ngươi dọc
			vec2 e = vec2(abs(q.x) - 0.405, q.y - 0.185);
			float d = length(e), t = atan(e.y, e.x);
			float ray = texture(noise, vec2(t * 0.9, d * 1.5 - TIME * 0.05)).r;
			vec3 iris = mix(vec3(1.7, 0.85, 0.14), vec3(0.75, 0.07, 0.01), smoothstep(0.02, 0.115, d)) * (0.45 + 1.1 * ray);
			iris *= smoothstep(0.006, 0.022, abs(e.x) + 0.022 * smoothstep(0.05, 0.12, abs(e.y)));
			o = iris * (0.5 + 1.3 * power) * smoothstep(0.17, 0.12, d) * (0.4 + 0.6 * ao) + vec3(0.9) * smoothstep(0.022, 0.012, length(e - vec2(-0.04, 0.05)));
		} else o = vec3(0.75, 0.10, 0.02) * (0.35 + 0.75 * power) * (0.4 + 1.1 * b) + vec3(0.8) * spec + vec3(1.0, 0.5, 0.2) * pow(1.0 - ndv, 3.0);
	}
	float gone = fade * 1.3 - a * 0.9 - 0.15;
	if (gone < 0.0 && fade < 0.995) discard;
	o += fire * smoothstep(0.14, 0.0, gone) * 1.2 * step(fade, 0.995);
	ALBEDO = o;
	ALPHA = 1.0;
}
