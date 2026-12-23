shader_type spatial;
// Huyền Vũ. COLOR.r*10 = loại: 0 mai, 1 vành và gai đá, 2 tinh thể băng, 3 da vảy, 4 sừng vuốt mỏ, 5 miệng, 6 mắt, 7 răng, 8 yếm, 9 vây.
// COLOR.g dọc theo khối, b ngẫu nhiên, a cỡ vảy. UV = z, y; UV2.x = x lúc nghỉ.
render_mode cull_disabled, blend_mix, depth_draw_always, diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float fade = 1.0;
uniform float power = 0.0;
uniform float snake = 0.0;
uniform float fill = 1.15;
uniform vec3 moon = vec3(0.0, 0.62, 0.78);
varying vec3 q;
varying vec3 ln;
varying vec3 vp;
const vec2 CELL[13] = {vec2(0.0, -0.74), vec2(0.0, -0.37), vec2(0.0, 0.0), vec2(0.0, 0.37), vec2(0.0, 0.74), vec2(-0.50, -0.52), vec2(0.50, -0.52), vec2(-0.57, -0.17), vec2(0.57, -0.17), vec2(-0.57, 0.18), vec2(0.57, 0.18), vec2(-0.50, 0.53), vec2(0.50, 0.53)};
void vertex() {
	q = vec3(UV2.x, UV.y, UV.x);
	ln = NORMAL;
	vp = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.98, 78.23))) * 437.58); }
vec3 plate(vec2 p) {
	float a = 9.0, b = 9.0, id = 0.0;
	for (int i = 0; i < 15; i++) {
		vec2 c;
		if (i < 13) c = CELL[i];
		else {
			float f = mod(atan(p.x, p.y) / TAU * 24.0, 24.0), j = floor(f);
			if (i == 14) j += fract(f) > 0.5 ? 1.0 : -1.0;
			float g = (j + 0.5) / 24.0 * TAU;
			c = vec2(sin(g), cos(g)) * 0.985;
		}
		float d = distance(p, c);
		if (d < a) { b = a; a = d; id = float(i); } else if (d < b) b = d;
	}
	return vec3(a, b - a, id);
}
// ô vảy: hướng từ tâm, khoảng cách tới mép, số ngẫu nhiên
vec4 scales(vec2 p) {
	vec2 o = floor(p), f = fract(p);
	float a = 9.0, b = 9.0, r = 0.0;
	vec2 m = vec2(0.0);
	for (int y = -1; y < 2; y++) for (int x = -1; x < 2; x++) {
		vec2 g = vec2(float(x), float(y));
		float h = hash(o + g);
		vec2 c = g + 0.5 + 0.34 * vec2(sin(h * 40.0), cos(h * 61.0)) - f;
		float d = dot(c, c);
		if (d < a) { b = a; a = d; r = h; m = -c; } else if (d < b) b = d;
	}
	return vec4(m, sqrt(b) - sqrt(a), r);
}
// độ dốc của mặt nhám, đo thẳng trên ảnh vân nên không vỡ hạt
vec2 doc_nham(vec2 p, float e) {
	float o = texture(noise, p).r;
	return vec2(texture(noise, p + vec2(e, 0.0)).r - o, texture(noise, p + vec2(0.0, e)).r - o);
}
void fragment() {
	int kind = int(COLOR.r * 10.0 + 0.5);
	float g = COLOR.g, rnd = COLOR.b;
	vec3 w = abs(normalize(ln));
	vec2 uv = w.y > max(w.x, w.z) ? q.xz : (w.x > w.z ? q.zy : q.xy);
	float n = texture(noise, uv * 0.42 + rnd).r, fine = texture(noise, uv * 2.1 + rnd * 3.0).r;
	float gone = fade * 1.25 - texture(noise, uv * 0.30).r - 0.05;
	if (gone < 0.0 && fade < 0.995) discard;
	vec3 nn = FRONT_FACING ? normalize(NORMAL) : -normalize(NORMAL);
	vec3 ice = vec3(0.22, 0.72, 1.0), c, em = vec3(0.0);
	float rough = 0.8, spec = 0.3, rimk = 1.0, ao = 1.0, gloss = 0.35;
	vec2 tilt = vec2(0.0);
	float beat = 0.6 + 0.4 * sin(TIME * 2.2 + q.z * 1.6 + n * 5.0);
	if (kind == 0) {
		vec3 s = plate(vec2(q.x / 1.55, q.z / 1.90));
		float gap = smoothstep(0.050, 0.010, s.y), slope = smoothstep(0.14, 0.03, s.y);
		float ring = fract(s.x * 17.0 + 0.12 * (n - 0.5)), line = smoothstep(0.16, 0.0, min(ring, 1.0 - ring));
		float crack = smoothstep(0.035, 0.0, abs(texture(noise, uv * 0.75 + s.z * 0.31).r - 0.5)) * smoothstep(0.35, 0.6, n);
		tilt = doc_nham(uv * 0.75, 0.010) * 3.4 + doc_nham(uv * 2.1, 0.012) * 0.9;
		c = mix(vec3(0.022, 0.055, 0.080), vec3(0.085, 0.160, 0.195), n) * (0.72 + 0.55 * fract(s.z * 0.618));
		c = mix(c, vec3(0.26, 0.33, 0.34), clamp(g * 1.1 + 0.25 * line * n, 0.0, 1.0) * (0.45 + 0.6 * fine));      // chóp và gờ mòn sáng màu đá
		c = mix(c, vec3(0.030, 0.085, 0.055), smoothstep(0.52, 0.72, n) * slope * 0.75);                      // rêu đọng ven khe
		c *= (1.0 - 0.75 * gap) * (1.0 - 0.55 * crack) * mix(1.0, 0.62, slope) * (0.8 + 0.4 * fine);
		// linh quang băng rỉ ra từ khe giáp
		float vein = smoothstep(0.022, 0.0, s.y) * (0.45 + 0.9 * smoothstep(0.35, 0.65, n));
		em += ice * (vein * (0.42 + 1.5 * power) + gap * (0.06 + 0.28 * power) + crack * 0.7 * power * step(0.55, n)) * beat;
		rough = 0.72 - 0.2 * g; spec = 0.4;
	} else if (kind == 1) {
		float strata = texture(noise, vec2(uv.x * 0.3, uv.y * 2.6)).r;
		tilt = doc_nham(uv * vec2(0.5, 1.6), 0.010) * 3.0 + doc_nham(uv * 2.4, 0.012) * 0.8;
		c = mix(vec3(0.035, 0.055, 0.068), vec3(0.17, 0.225, 0.235), clamp(g * 0.75 + (strata - 0.4) * 0.8, 0.0, 1.0)) * (0.7 + 0.6 * fine);
		c = mix(c, vec3(0.45, 0.56, 0.60), smoothstep(0.72, 1.0, g) * 0.55);
		c = mix(c, vec3(0.030, 0.080, 0.055), smoothstep(0.58, 0.75, n) * (1.0 - g) * 0.6);
		em += ice * smoothstep(0.90, 1.0, g) * 0.10;
	} else if (kind == 2) {
		// tinh thể băng: mặt phẳng cạnh sắc, trong lõi có mạch sáng
		nn = normalize(cross(dFdx(vp), dFdy(vp)));
		if (dot(nn, VIEW) < 0.0) nn = -nn;
		float f = pow(1.0 - clamp(dot(nn, VIEW), 0.0, 1.0), 1.6), core = smoothstep(0.42, 0.66, texture(noise, vec2(uv.x * 0.5 + rnd, uv.y * 0.9)).r);
		c = mix(vec3(0.05, 0.17, 0.26), vec3(0.42, 0.70, 0.84), clamp(g * 0.8 + core * 0.4, 0.0, 1.0));
		em += ice * (0.10 + 0.30 * g + 0.32 * core + 0.35 * f) * (0.55 + 0.9 * power) * mix(1.0, beat, 0.4);
		rough = 0.14; spec = 0.7; gloss = 1.0;
	} else if (kind == 3) {
		float k = mix(16.0, 6.5, clamp(COLOR.a, 0.0, 1.0)) * mix(1.0, 0.55, snake);
		vec4 s = scales(uv * k);
		float far = smoothstep(0.55, 1.4, length(fwidth(uv * k)));
		float gap = smoothstep(0.14, 0.02, s.z) * (1.0 - far);
		tilt = -(s.xy * (0.9 + 1.4 * smoothstep(0.30, 0.0, s.z)) - doc_nham(uv * 1.3, 0.010) * 2.5) * (1.0 - far);
		vec3 lo = mix(vec3(0.030, 0.056, 0.060), vec3(0.012, 0.055, 0.070), snake), hi = mix(vec3(0.150, 0.205, 0.195), vec3(0.060, 0.250, 0.275), snake);
		c = mix(lo, hi, clamp(0.35 + (n - 0.5) * 1.3 + (s.w - 0.5) * 0.55, 0.0, 1.0)) * (0.65 + 0.6 * fine);
		float under = smoothstep(0.10, -0.75, normalize(ln).y);
		c = mix(c, mix(vec3(0.21, 0.24, 0.21), vec3(0.34, 0.42, 0.40), snake) * (0.6 + 0.6 * n), under * 0.65);
		c = mix(c, vec3(0.40, 0.55, 0.58), smoothstep(0.80, 0.95, s.w) * 0.30 * (1.0 - gap));
		c *= 1.0 - 0.72 * gap;
		em += ice * gap * (0.02 + 0.40 * power) * smoothstep(0.45, 0.65, n) * beat;
		rough = 0.58; spec = 0.42; gloss = 0.9;
	} else if (kind == 4) {
		float grain = texture(noise, vec2(atan(q.x, q.y - 1.0) * 0.8, uv.y * 0.6 + uv.x * 0.2) + rnd).r, band = sin(g * mix(34.0, 60.0, step(0.35, rnd) * step(rnd, 0.45)) + grain * 3.0);
		float chip = smoothstep(0.56, 0.66, texture(noise, uv * 1.1 + rnd * 2.0).r);
		tilt = doc_nham(uv * vec2(1.2, 0.7) + rnd, 0.010) * 1.7 + doc_nham(uv * 2.6 + rnd, 0.012) * 0.5;
		c = mix(vec3(0.030, 0.042, 0.050), vec3(0.33, 0.38, 0.37), smoothstep(0.42, 1.05, g + (grain - 0.5) * 0.45));
		c = mix(c, vec3(0.125, 0.125, 0.100), 0.6 * smoothstep(0.50, 0.10, abs(g - 0.40)) * smoothstep(0.35, 0.65, grain));
		c *= (0.50 + 0.75 * fine) * (1.0 - 0.40 * chip) * (0.82 + 0.18 * band);
		em += ice * smoothstep(0.86, 1.0, g) * (0.05 + 0.40 * power);
		rough = 0.70; spec = 0.28; gloss = 0.5;
	} else if (kind == 5) {
		float wet = texture(noise, uv * 3.0).r, tongue = step(0.8, COLOR.a), deep = smoothstep(-3.05, -2.45, q.z) * (1.0 - snake) + smoothstep(-1.5, -0.5, q.z) * snake;
		c = mix(vec3(0.16, 0.050, 0.075), vec3(0.30, 0.085, 0.115), tongue) * (0.5 + 0.9 * wet) * mix(1.0, 0.25, deep);
		tilt = doc_nham(uv * 1.1, 0.012) * 0.5;
		em += ice * deep * (1.0 - tongue) * (0.10 + 1.1 * power) * mix(1.0, 0.38, snake);                   // hàn khí ủ trong họng
		rough = 0.48; spec = 0.35; rimk = 0.12;
	} else if (kind == 6) {
		vec2 e = vec2(g, rnd) * 2.0 - 1.0;
		float d = length(e), ray = texture(noise, vec2(atan(e.x, e.y) * 1.1, d * 0.6 - TIME * 0.05)).r;
		float slit = smoothstep(0.03, 0.12, abs(e.x) - 0.17 * sqrt(max(1.0 - e.y * e.y * 1.5, 0.0)) + 0.06);
		vec3 iris = mix(vec3(0.85, 0.98, 1.0), vec3(0.10, 0.52, 1.0), smoothstep(0.12, 0.72, d));
		iris = mix(iris, vec3(0.0, 0.04, 0.12), smoothstep(0.72, 0.98, d));
		em = iris * slit * (0.55 + 0.9 * ray) * (1.25 + 1.2 * power) + vec3(1.0) * smoothstep(0.16, 0.06, length(e - vec2(-0.28, 0.34)));
		c = vec3(0.008); rough = 0.1; rimk = 0.0;
	} else if (kind == 7) {
		c = mix(vec3(0.34, 0.30, 0.20), vec3(0.88, 0.91, 0.88), smoothstep(0.0, 0.45, g)) * (0.8 + 0.3 * fine);
		em += c * 0.12; rough = 0.3; spec = 0.6; rimk = 0.4;
	} else if (kind == 8) {
		vec2 p = q.xz * vec2(1.0, 1.4);
		float seam = min(abs(fract(p.y) - 0.5), abs(q.x) * 1.2);
		tilt = doc_nham(uv * 1.2, 0.010) * 3.5;
		c = mix(vec3(0.060, 0.075, 0.075), vec3(0.19, 0.21, 0.19), n) * (1.0 - 0.6 * smoothstep(0.05, 0.0, seam));
	} else {
		// vây: màng mỏng có gân, trăng xuyên qua
		float vein = texture(noise, vec2(rnd * 0.5 + q.y * 0.3, g * 0.35)).r;
		c = mix(vec3(0.012, 0.070, 0.095), vec3(0.09, 0.40, 0.50), g * 0.8 + (vein - 0.5) * 0.5);
		c = mix(c, vec3(0.62, 0.86, 0.92), smoothstep(0.86, 1.0, g) * 0.6);
		if (g > 0.93 + (vein - 0.5) * 0.35) discard;
		em += ice * (0.10 + 0.22 * g + 0.5 * power * g) * (0.5 + vein);
		rough = 0.45;
	}
	c *= vec3(0.84, 1.0, 1.12);
	// nghiêng pháp tuyến theo hai trục của mặt đang chiếu vân
	vec3 e1 = w.y > max(w.x, w.z) ? vec3(1.0, 0.0, 0.0) : (w.x > w.z ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0));
	vec3 e2 = w.y > max(w.x, w.z) ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
	tilt = clamp(tilt, -0.9, 0.9) * (1.0 - 0.6 * smoothstep(0.03, 0.12, length(fwidth(vp))));
	nn = normalize(nn - normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(e1, 0.0)).xyz) * tilt.x - normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(e2, 0.0)).xyz) * tilt.y);
	vec3 wn = (INV_VIEW_MATRIX * vec4(nn, 0.0)).xyz, wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float up = clamp(wn.y * 0.5 + 0.5, 0.0, 1.0), ndv = clamp(dot(nn, VIEW), 0.0, 1.0);
	// bóng hốc dưới vành mai
	float below = smoothstep(1.02, 0.80, q.y) * smoothstep(1.35, 0.9, abs(q.x)) * step(-1.9, q.z) * (1.0 - snake);
	ao = 1.0 - 0.55 * below;
	float back = pow(1.0 - ndv, 2.4) * smoothstep(-0.25, 0.75, dot(wn, moon));
	float key = max(dot(wn, normalize(moon + vec3(0.0, 0.5, 0.0))), 0.0);
	float shine = pow(max(dot(reflect(-wv, wn), moon), 0.0), 20.0) * 0.45 + pow(max(dot(reflect(-wv, wn), normalize(vec3(0.5, 0.75, 0.45))), 0.0), 30.0) * 0.22;
	c *= mix(0.40, 1.10, up) * ao;
	em += c * (0.20 + 0.55 * key) + vec3(0.46, 0.80, 1.0) * (back * (0.55 + 0.18 * fill) + shine * (1.0 - rough) * gloss) * rimk * ao;
	// trời hắt vào phía không có trăng, để mai và mặt không chìm thành bóng đen
	em += c * vec3(0.80, 1.0, 1.18) * max(dot(wn, normalize(vec3(-moon.x, 0.45, -moon.z))), 0.0) * (kind == 5 || kind == 7 ? 0.5 : fill) * ao;
	em += ice * smoothstep(0.14, 0.0, gone) * 2.0 * step(fade, 0.995);
	NORMAL = nn;
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = spec;
	EMISSION = em;
	ALPHA = 1.0;
}
