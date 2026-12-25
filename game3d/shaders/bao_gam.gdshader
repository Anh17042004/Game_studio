shader_type spatial;
// Báo gấm: lông ngắn nhiều lớp, đốm hoa mép tơi theo chân lông, lưng nâu sẫm, bụng kem. Không phát sáng, không viền bóng.
// Lưới và toạ độ như bach_ho.gdshader: UV = z, y lúc nghỉ; UV2 = x lúc nghỉ, lớp lông 0..1; COLOR.a: 1 lưng, 0.25 bụng, 0.12 mõm, 0.05 răng miệng, 0 mắt.
render_mode cull_back, blend_mix, depth_draw_always, diffuse_lambert, specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 moon = vec3(0.0, 0.62, 0.78);
instance uniform float fade = 1.0;
instance uniform float power = 0.0;
varying vec3 q;
varying float lay;
varying vec3 comb;
float hash(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
void vertex() {
	q = vec3(UV2.x, UV.y, UV.x);
	lay = UV2.y;
	float face = smoothstep(-1.20, -1.50, q.z);
	float ruff = smoothstep(-0.70, -1.05, q.z) * (1.0 - face);
	float leg = smoothstep(0.86, 0.66, q.y) * (1.0 - step(1.25, q.z));
	float belly = smoothstep(0.95, 0.80, q.y) * (1.0 - leg);
	float len = 0.034 + 0.050 * ruff + 0.020 * belly + 0.022 * smoothstep(1.2, 1.6, q.z);
	len *= mix(1.0, 0.55, leg) * mix(1.0, 0.36, face) * (smoothstep(0.02, 0.14, q.y) * 0.65 + 0.35);
	float gust = sin(TIME * 2.6 + q.z * 5.0 + q.y * 3.0) * 0.5 + sin(TIME * 4.1 - q.z * 8.0 + q.x * 6.0) * 0.3;
	vec3 lie = vec3(gust * 0.12, -0.35 - 0.8 * leg, 1.0 - 0.7 * leg);
	VERTEX += (NORMAL * 0.62 + lie * lay * 1.15) * len * lay;
	comb = normalize(lie);
}
void fragment() {
	float fur = step(0.11, COLOR.a), eye = step(COLOR.a, 0.02);
	float ax = abs(q.x);
	float face = smoothstep(-1.14, -1.30, q.z);
	float leg = smoothstep(0.88, 0.78, q.y) * step(q.z, 1.2) * (1.0 - face), tail = smoothstep(1.18, 1.26, q.z);
	// chân lông: ô nhỏ kéo dài theo chiều chải
	vec3 cell = vec3(q.x * 95.0, q.y * mix(95.0, 42.0, leg), q.z * mix(42.0, 95.0, leg));
	cell += (texture(noise, q.zy * 1.7 + q.x).rgb - 0.5) * 3.0;
	float px = length(fwidth(cell)) * 0.5;
	float strand = mix(hash(floor(cell)), 0.5, smoothstep(0.7, 1.8, px));
	float lock = texture(noise, vec2(q.z * 1.5 + q.x * 1.3, (q.y - ax * 0.4) * 7.0)).r;      // từng lọn chạy dọc thân
	float fine = texture(noise, vec2(q.z * 5.0 + q.x * 3.0, (q.y + ax * 0.5) * 19.0)).r;
	float n = texture(noise, q.zy * 0.55 + q.x * 0.3).r;
	if (lay > 0.01) {
		if (lay > 0.10 + strand * 0.62 + (lock - 0.5) * 0.75 + 0.18) discard;
		if (length(fract(cell) - 0.5) > mix(0.80 * (1.0 - lay * 0.60), 2.0, smoothstep(0.5, 1.4, px))) discard;
	}
	float gone = fade * 1.25 - texture(noise, q.zy * 0.9 + vec2(q.x * 0.6, -TIME * 0.10)).r * 0.9 - 0.12;
	if (gone < 0.0 && fade < 0.995) discard;
	// nền lông: lưng nâu sẫm, sườn vàng đất, bụng và mặt trong chân màu kem
	float pale = smoothstep(0.80, 0.22, COLOR.a);
	pale = max(pale, smoothstep(0.24, 0.12, ax) * smoothstep(0.98, 0.80, q.y) * (1.0 - tail));
	pale = max(pale, face * smoothstep(1.52, 1.40, q.y));
	float spine = smoothstep(1.24, 1.52, q.y) * (1.0 - face) + 0.55 * face * smoothstep(1.66, 1.84, q.y);
	vec3 c = mix(vec3(0.66, 0.43, 0.185), vec3(0.47, 0.265, 0.095), clamp(spine, 0.0, 1.0));
	c = mix(c, vec3(0.66, 0.54, 0.38), pale * 0.90);
	c *= 0.86 + 0.28 * n;
	// đốm hoa
	vec2 g = vec2(q.z * 6.6, (q.y - ax * 0.55) * 7.4);
	g += (vec2(lock, fine) - 0.5) * vec2(0.20, 0.10) + (strand - 0.5) * vec2(0.13, 0.04);
	vec2 o0 = floor(g);
	float best = 9.0, turn = 0.0, own = 0.5;
	for (int i = -1; i < 2; i++) for (int j = -1; j < 2; j++) {
		vec2 o = o0 + vec2(float(i), float(j));
		float r1 = hash(vec3(o, 1.7)), r2 = hash(vec3(o, 5.3));
		vec2 to = g - o - 0.5 - (vec2(r1, r2) - 0.5) * 0.62;
		float d = length(to * vec2(0.90, 1.12)) * mix(0.90, 1.22, hash(vec3(o, 9.1)));
		if (d < best) { best = d; own = r1; turn = atan(to.y, to.x) + o.x * 2.1 + o.y * 3.7; }
	}
	float aa = min(fwidth(best), 0.10) + 0.030, solid = clamp(leg + tail + face, 0.0, 1.0);
	float rim = smoothstep(0.115 + aa, 0.115 - aa, abs(best - 0.315)) * smoothstep(-1.05, -0.55, sin(turn * 3.0) + 0.5 * sin(turn + own * 6.0));
	float dot_ = smoothstep(0.22 + aa, 0.22 - aa, best * mix(1.0, 1.55, face));
	float ink = mix(rim, dot_, solid) * smoothstep(0.10, 0.45, COLOR.a) * (1.0 - 0.65 * pale * (1.0 - leg)) * step(q.z, 9.0);
	ink *= 1.0 - smoothstep(-1.44, -1.56, q.z);
	float core = smoothstep(0.30 + aa, 0.30 - aa, best) * (1.0 - solid) * (1.0 - pale);
	c = mix(c, c * vec3(0.70, 0.60, 0.50), core);
	c = mix(c, vec3(0.020, 0.012, 0.008), ink * 0.94);
	// mặt: viền mắt, vệt lệ, môi, mũi
	float ey = q.y - 1.660 - (ax - 0.170) * 0.36;
	float lid = smoothstep(0.098, 0.066, length(vec2((ax - 0.170) * 0.80, ey * 1.35))) * smoothstep(-1.44, -1.52, q.z);
	float tear = smoothstep(0.020, 0.008, abs(ax - 0.112 + (q.y - 1.60) * 0.10)) * smoothstep(1.47, 1.53, q.y) * smoothstep(1.68, 1.62, q.y) * smoothstep(-1.50, -1.58, q.z);
	float brow = smoothstep(0.085, 0.045, length(vec2(ax - 0.165, (q.y - 1.760) * 1.5))) * smoothstep(-1.36, -1.46, q.z);
	c = mix(c, vec3(0.68, 0.58, 0.43), brow * 0.75 * fur);
	c = mix(c, vec3(0.022, 0.014, 0.010), max(lid, tear * 0.85) * fur);
	float nose = fur * smoothstep(-1.775, -1.790, q.z) * smoothstep(1.466, 1.476, q.y - ax * 0.55 + 0.012) * smoothstep(0.062, 0.054, ax) * smoothstep(1.548, 1.536, q.y);
	nose = max(nose, fur * smoothstep(-1.79, -1.80, q.z) * smoothstep(0.011, 0.006, ax) * step(q.y, 1.47));
	if (lay > 0.01 && nose > 0.4) discard;
	c = mix(c, vec3(0.16, 0.070, 0.060), nose);
	// lông: gốc tối, ngọn sáng, mỗi sợi một chút khác màu
	float deep = lay > 0.0 ? lay : 0.0;
	c *= mix(1.0, mix(0.55, 1.22, deep) * (0.82 + 0.36 * strand) * (0.86 + 0.28 * fine), fur);
	float trunk = step(-1.05, q.z) * step(q.z, 1.15);
	float ao = 1.0 - 0.50 * trunk * smoothstep(1.10, 0.84, q.y) * smoothstep(0.34, 0.18, ax);
	ao *= 1.0 - 0.36 * smoothstep(0.30, 0.16, ax) * smoothstep(0.92, 0.70, q.y) * step(q.z, 1.2);
	ao *= 1.0 - 0.30 * (1.0 - face) * smoothstep(-0.92, -1.12, q.z) * smoothstep(1.42, 1.20, q.y);
	ao = mix(1.0, ao, fur);
	// sợi lông bẻ hướng ánh sáng, nên mặt lông không bóng mịn như nhựa
	vec3 across = normalize(cross(comb, vec3(0.0, 1.0, 0.31)));
	vec3 bend = across * ((fine - 0.5) * 1.0 + (strand - 0.5) * 0.7) + comb * (lock - 0.35) * 0.35;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * MODEL_MATRIX * vec4(bend, 0.0)).xyz * 0.55 * fur);
	vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float up = clamp(wn.y * 0.5 + 0.5, 0.0, 1.0), ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float back = pow(1.0 - ndv, 3.0) * smoothstep(-0.1, 0.8, dot(wn, moon));
	vec3 em = c * ao * mix(vec3(0.62, 0.60, 0.44), vec3(0.98, 0.98, 0.94), up) + c * back * 0.9 * deep;      // ánh trời hắt vào chân lông
	if (fur < 0.5 && eye < 0.5) {      // răng, lưỡi, miệng, ria
		c = COLOR.rgb * (COLOR.r > COLOR.g * 1.8 ? 0.40 : 0.72);
		if (q.y > 1.72 && q.z > -1.30) c = vec3(0.115, 0.066, 0.045);      // lòng tai
		em = c * 0.16;
	}
	if (eye > 0.5) {
		vec2 e = vec2(ax - 0.170, q.y - 1.657 - (ax - 0.170) * 0.36) * 1.22;
		float d = length(e * vec2(0.95, 1.6));
		float ray = texture(noise, vec2(atan(e.x, e.y) * 2.4, d)).r;
		c = mix(vec3(0.66, 0.50, 0.10), vec3(0.30, 0.19, 0.03), smoothstep(0.012, 0.044, d)) * (0.55 + 0.9 * ray);
		c = mix(c, vec3(0.012), smoothstep(0.046, 0.056, d));
		c *= smoothstep(0.009, 0.015, length(e * vec2(1.0, 0.75)));
		em = c * (0.55 + 0.8 * power) + vec3(0.75) * smoothstep(0.009, 0.005, length(e - vec2(-0.014, 0.014)));
	}
	em += vec3(1.0, 0.72, 0.30) * smoothstep(0.16, 0.0, gone) * 1.6 * step(fade, 0.995);
	ALBEDO = c * ao;
	ROUGHNESS = 1.0;
	EMISSION = em;
	ALPHA = 1.0;
}
