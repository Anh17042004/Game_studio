shader_type spatial;
// Bạch hổ: lông ngắn ôm sát cho cơ nổi khối, vằn sắc ôm theo sườn, chữ Vương trên trán, viền bạc ngược sáng, linh văn rực khi vận lực.
// UV = z, y lúc nghỉ; UV2 = x lúc nghỉ, lớp lông 0..1; COLOR = màu gốc, alpha = độ đậm vằn (0 là phát sáng).
render_mode cull_back, blend_mix, depth_draw_always, diffuse_burley, specular_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 aura : source_color = vec3(0.38, 0.74, 1.0);
uniform vec3 moon = vec3(0.0, 0.62, 0.78);
uniform float night = 0.0;              // 1 là hắc hổ: lông đen, vằn lửa
instance uniform float fade = 1.0;
instance uniform float power = 0.0;
varying vec3 q;
varying float lay;
varying float mane;
varying vec3 comb;
float hash(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float h1(float x) { return fract(sin(x * 91.7 + 3.1) * 437.5); }
void vertex() {
	q = vec3(UV2.x, UV.y, UV.x);
	lay = UV2.y;
	float face = smoothstep(-1.16, -1.45, q.z);
	float ruff = smoothstep(-0.62, -1.02, q.z) * (1.0 - face);
	float leg = smoothstep(0.86, 0.66, q.y) * (1.0 - step(1.25, q.z));
	float tail = smoothstep(1.20, 1.50, q.z);
	mane = clamp(ruff + 0.5 * smoothstep(2.3, 2.6, q.z), 0.0, 1.0);
	float len = mix(0.017, 0.011, leg) + 0.055 * ruff + 0.016 * tail + 0.05 * smoothstep(2.3, 2.7, q.z);
	len *= mix(1.0, 0.45, face) * (smoothstep(0.12, 0.24, q.y) * 0.85 + 0.15);
	float gust = sin(TIME * 7.0 + q.z * 5.0 + q.y * 3.0) * 0.5 + sin(TIME * 11.0 - q.z * 8.0 + q.x * 6.0) * 0.3;
	vec3 lie = vec3(gust * 0.3 * mane, -0.30 - 0.7 * leg, 1.0 - 0.6 * leg);
	VERTEX += (NORMAL * 0.75 + lie * lay * 1.5) * len * lay;
	comb = (MODEL_MATRIX * vec4(normalize(lie), 0.0)).xyz;
}
// một dải vằn: s chạy ngang các dải, down 0 ở sống lưng tới 1 ở bụng
float band(float s, float down, float wide) {
	float id = floor(s), f = fract(s) - 0.5 - (h1(id) - 0.5) * 0.30;
	float reach = 0.62 + 0.42 * h1(id + 7.0);
	float w = wide * (0.75 + 0.5 * h1(id + 3.0)) * pow(clamp(1.0 - down / reach, 0.0, 1.0), 0.65);
	float aa = fwidth(s) + 0.012;
	float ink = smoothstep(w + aa, w - aa, abs(f)) * step(0.004, w);
	// vài dải tách đôi ở giữa sườn, đúng kiểu vằn hổ
	float split = step(0.45, h1(id + 11.0)) * smoothstep(0.10, 0.22, down) * smoothstep(reach * 0.92, reach * 0.62, down);
	return ink * (1.0 - split * smoothstep(w * 0.42 + aa, w * 0.42 - aa, abs(f)));
}
float bar(vec2 p, float half_len, float thick) {
	float k = clamp(abs(p.x) / half_len, 0.0, 1.0);
	return smoothstep(0.007, -0.005, abs(p.y) - thick * pow(1.0 - k * k, 0.7)) * step(abs(p.x), half_len);
}
void fragment() {
	float n = texture(noise, q.zy * 0.55 + q.x * 0.3).r;
	vec3 cell = q * vec3(150.0, 150.0, 60.0);
	float px = length(fwidth(cell)) * 0.6;
	float strand = mix(hash(floor(cell)), hash(floor(cell * 0.45)), smoothstep(0.5, 1.3, px));
	float lock = texture(noise, q.zy * vec2(1.6, 5.0) + q.x * 2.3).r;
	float paw = smoothstep(0.30, 0.20, q.y);
	strand = mix(strand, lock, paw * 0.85);
	// mõm và bàn chân: lông rất ngắn nên dùng vân mịn, khỏi nhẵn như nhựa
	float skin = max(paw, smoothstep(-1.52, -1.62, q.z));
	float down_hair = texture(noise, vec2(q.x * 5.0 + q.y * 3.0, q.z * 2.2 + q.y * 2.0) * 1.7).r * 0.6 + texture(noise, vec2(q.x * 13.0 - q.y * 6.0, q.z * 5.0 + q.y * 4.0) * 1.9).r * 0.4;
	if (lay > 0.01) {
		if (lay > 0.12 + strand * 0.80 + (lock - 0.5) * 0.5 * mane) discard;
		if (length(fract(cell) - 0.5) > mix(0.85 * (1.0 - lay * 0.55), 2.0, smoothstep(0.5, 1.3, px))) discard;
	}
	float gone = fade * 1.25 - texture(noise, q.zy * 0.9 + vec2(q.x * 0.6, -TIME * 0.10)).r * 0.9 - 0.12;
	if (gone < 0.0 && fade < 0.995) discard;
	float glow = step(COLOR.a, 0.02), fur = step(0.11, COLOR.a);
	float head = smoothstep(-1.14, -1.22, q.z), ax = abs(q.x);
	float leg = (1.0 - head) * smoothstep(0.88, 0.80, q.y) * step(q.z, 1.2) * smoothstep(0.16, 0.20, q.y);
	float tail = smoothstep(1.18, 1.26, q.z);
	float wav = (n - 0.5) * 0.55;
	// thân: dải ôm sườn, cong về trước ở vai và về sau ở hông
	float down = clamp((1.50 - q.y) / 0.66, 0.0, 1.0);
	float body = band(q.z * 5.4 + wav + down * down * mix(-0.9, 1.0, smoothstep(-0.7, 0.8, q.z)), down, 0.200);
	float limb = band(q.y * 9.5 + wav * 0.7 + ax * 2.0, clamp((0.40 - ax) / 0.26, 0.0, 1.0), 0.150);
	float ring = band(q.z * 5.0 + wav * 0.5, 0.0, 0.150);
	float stripe = mix(mix(body, limb, leg), ring, tail) * smoothstep(0.10, 0.55, COLOR.a);
	// mặt: chữ Vương ba ngang một sổ, vằn má, viền mắt
	float wob = texture(noise, vec2(q.x * 1.9 + 0.3, (q.y + q.z) * 1.6)).r - 0.5, ruf = (strand - 0.5) * 0.012;
	float h = (q.y - 1.80) * 0.75 + (q.z + 1.50) * 0.55 - ax * ax * 2.3 + wob * 0.050 + ruf, thk = 1.0 + wob * 1.4;
	float king = max(max(bar(vec2(ax, h + 0.052), 0.105, 0.017 * thk), bar(vec2(ax, h - 0.036), 0.125, 0.015 * thk)), max(bar(vec2(ax, h - 0.128), 0.170, 0.021 * thk), smoothstep(0.005, -0.004, abs(q.x + wob * 0.030 + ruf * 0.5) - mix(0.011, 0.018, smoothstep(-0.05, 0.13, h))) * step(-0.055, h) * step(h, 0.135))) * step(1.66, q.y);
	// vằn thái dương nối tiếp ba nét ngang, ngả ra tai
	float temple = max(bar(vec2(ax - 0.215, h + 0.100), 0.075, 0.013 * thk), max(bar(vec2(ax - 0.235, h + 0.020), 0.080, 0.015 * thk), bar(vec2(ax - 0.255, h - 0.062), 0.070, 0.013 * thk))) * smoothstep(1.66, 1.70, q.y);
	// vằn má: ba nét rời, vát nhọn hai đầu, ngả về sau
	float cy = q.y - 1.575, arc = (q.z + 1.50 + cy * 0.45 - cy * cy * 2.2 + (n - 0.5) * 0.05) / 0.088, ring_id = floor(arc);
	float taper = clamp(1.0 - abs(cy + ring_id * 0.022) / (0.105 + 0.02 * ring_id), 0.0, 1.0);
	float cheek = smoothstep(0.05, -0.05, abs(fract(arc) - 0.5) - 0.20 * sqrt(taper)) * step(0.0, arc) * step(arc, 3.0) * step(0.01, taper) * smoothstep(0.13, 0.17, ax);
	float line = smoothstep(0.022, 0.012, abs(q.y - 1.660 - (ax - 0.170) * (ax > 0.170 ? -0.60 : 0.80))) * smoothstep(0.28, 0.23, ax) * smoothstep(0.085, 0.105, ax) * smoothstep(-1.44, -1.50, q.z);
	stripe = mix(stripe, max(max(king, temple), max(cheek * (1.0 - step(0.0, h) * step(ax, 0.17)), line)), head) * step(0.11, COLOR.a);
	vec3 c = COLOR.rgb * vec3(0.92, 0.95, 1.0) * (0.86 + 0.16 * strand + 0.12 * (lock - 0.5)) * mix(1.0, 0.46 + 0.95 * down_hair, skin);
	c = mix(c, vec3(0.014, 0.018, 0.028), stripe);
	float nose = fur * smoothstep(-1.775, -1.790, q.z) * smoothstep(1.466, 1.476, q.y - ax * 0.55 + 0.012) * smoothstep(0.062, 0.054, ax) * smoothstep(1.548, 1.536, q.y);
	nose = max(nose, fur * smoothstep(-1.79, -1.80, q.z) * smoothstep(0.011, 0.006, ax) * step(q.y, 1.47));
	float socket = head * smoothstep(-1.50, -1.55, q.z) * step(length(vec2((ax - 0.170) * 0.74, (q.y - 1.660 - (ax - 0.170) * 0.36) * 1.6)), 0.054);
	if (lay > 0.01 && (nose > 0.5 || socket > 0.5) && fur > 0.5) discard;
	c = mix(c, vec3(0.13, 0.060, 0.070), nose);
	c = mix(c, vec3(0.085, 0.075, 0.090), fur * smoothstep(0.040, 0.022, q.y));
	c = mix(c, vec3(0.03, 0.035, 0.05), socket * fur);
	c *= mix(1.0, mix(0.70, 1.08, lay), fur);
	vec3 coal = vec3(0.030, 0.026, 0.034) * (0.6 + 0.9 * strand) + vec3(0.035, 0.018, 0.012) * lock;
	if (night > 0.5 && fur > 0.5) c = mix(coal * (1.0 + 1.1 * smoothstep(0.55, 0.15, COLOR.a)), vec3(0.16, 0.045, 0.012), stripe);
	// tối dưới bụng, sáng ngược viền bạc, ánh lụa chạy theo chiều lông
	vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz, wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float up = clamp(wn.y * 0.5 + 0.5, 0.0, 1.0), ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float back = pow(1.0 - ndv, 2.4) * smoothstep(-0.25, 0.75, dot(wn, moon));
	vec3 along = normalize(comb - wn * dot(comb, wn)), hv = normalize(wv + moon);
	float silk = pow(sqrt(max(1.0 - pow(dot(along, hv), 2.0), 0.0)), 24.0) * clamp(dot(wn, moon) + 0.25, 0.0, 1.0) * (0.5 + 0.7 * strand);
	// bóng hốc: bụng dưới, nách, bẹn, mặt trong chân, dưới cằm
	float trunk = step(-1.05, q.z) * step(q.z, 1.15);
	float ao = 1.0 - 0.44 * trunk * smoothstep(1.10, 0.86, q.y) * smoothstep(0.34, 0.20, ax);
	ao *= 1.0 - 0.34 * smoothstep(0.30, 0.17, ax) * smoothstep(0.92, 0.70, q.y) * step(q.z, 1.2);
	ao *= 1.0 - 0.26 * (1.0 - head) * smoothstep(-0.92, -1.10, q.z) * smoothstep(1.42, 1.22, q.y);
	c *= mix(1.0, ao, fur) * mix(0.50, 0.58, smoothstep(0.05, 0.85, up));
	// họng tối dần vào trong, lưỡi có rãnh và gai, răng ố ở chân
	if (fur < 0.5 && COLOR.a > 0.02 && head > 0.5 && q.y < 1.52 && q.z < -1.30) {
		float wet = texture(noise, q.xz * 5.0).r;
		if (COLOR.r > COLOR.g * 2.0) {
			c = COLOR.rgb * (0.35 + 0.9 * wet) * mix(0.12, 0.85, smoothstep(-1.42, -1.74, q.z));
			if (COLOR.r > 0.6) c *= mix(0.35, 1.0, smoothstep(0.002, 0.016, ax)) * (0.75 + 0.5 * hash(floor(q * 170.0)));
			else if (q.z < -1.70) c = mix(c, vec3(0.050, 0.030, 0.038), smoothstep(-1.70, -1.75, q.z));
			else c *= 0.72 + 0.28 * smoothstep(-0.3, 0.5, sin(q.z * 130.0 + ax * 18.0));
		} else if (COLOR.b > 0.6 && COLOR.b < 0.9) c = COLOR.rgb * mix(vec3(0.42, 0.30, 0.20), vec3(0.92), smoothstep(0.0, 0.11, q.y > 1.30 ? 1.385 - q.y : 0.11)) * (0.8 + 0.25 * wet);
	}
	float edge = stripe * (1.0 - stripe) * 4.0;
	float ridge = pow(1.0 - ndv, 2.0) * smoothstep(0.10, 0.80, wn.y);
	vec3 em = c * mix(0.62, 0.58, smoothstep(-0.2, 0.9, dot(wn, moon))) + vec3(0.66, 0.84, 1.0) * ((back * (0.85 + 0.35 * power) + ridge * 1.15) * (1.0 - 0.85 * stripe) * mix(1.0, ao, 0.7) + silk * 0.07 * fur * (1.0 - head) * (1.0 - 0.6 * stripe));
	em += aura * (edge * (0.03 + 0.28 * power) + stripe * power * 0.03 + king * head * 1.4 * power);
	em += aura * smoothstep(0.16, 0.0, gone) * 2.0 * step(fade, 0.995);
	if (night > 0.5) {                    // vằn như than hồng cháy âm ỉ, gầm lên thì rực
		float ember = texture(noise, q.zy * 1.3 + vec2(q.x, -TIME * 0.16)).r;
		em = em * vec3(0.62, 0.50, 0.52) + fur * stripe * vec3(1.0, 0.30, 0.045) * (0.10 + 0.9 * smoothstep(0.35, 0.75, ember)) * (0.55 + 1.7 * power);
	}
	// mắt băng nhiều lớp có con ngươi dọc; vuốt thì sáng ở ngọn
	if (glow > 0.5) {
		if (head > 0.5) {
			vec2 g = vec2(ax - 0.170, q.y - 1.657 - (ax - 0.170) * 0.36) * 1.22;
			float d = length(g * vec2(0.95, 1.6));
			float ray = texture(noise, vec2(atan(g.x, g.y) * 2.4, d)).r;
			em = mix(vec3(0.80, 1.0, 1.0), vec3(0.10, 0.52, 0.95), smoothstep(0.012, 0.036, d));
			em = mix(em, vec3(0.0, 0.035, 0.10), smoothstep(0.038, 0.058, d)) * (0.5 + 1.0 * ray) * (1.4 + 1.4 * power);
			em *= smoothstep(0.001, 0.007, abs(g.x) - 0.010 * smoothstep(0.045, 0.0, abs(g.y)));
			em += vec3(1.0) * smoothstep(0.009, 0.004, length(g - vec2(-0.016, 0.014)));
		} else em = COLOR.rgb * (0.65 + 1.3 * power) + vec3(0.8, 0.95, 1.0) * back;
		if (night > 0.5) em = em.bgr * vec3(1.15, 0.62, 0.35);
		c = vec3(0.02);
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
	EMISSION = em;
	ALPHA = 1.0;
}
