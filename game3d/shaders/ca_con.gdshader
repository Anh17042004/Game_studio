shader_type spatial;
// Cá Côn. COLOR.r*10 = loại: 0 da, 1 vây thịt, 2 lòng miệng, 3 tấm sừng hàm, 4 mắt, 5 gai băng và râu, 6 viền lụa nước.
// Da: UV = z, góc quanh thân (0 lưng, ±PI bụng). Vây, lụa: UV = dọc sải, ngang bản. UV2 = x, y lúc nghỉ.
render_mode cull_disabled, blend_mix, depth_draw_always, diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float fade = 1.0;
uniform float power = 0.0;
uniform float fill = 1.15;
uniform vec3 moon = vec3(0.0, 0.62, 0.78);
varying vec3 vn;       // pháp tuyến gốc, không để máy tự lật theo chiều tam giác
varying vec3 vp;
void vertex() {
	int kind = int(COLOR.r * 10.0 + 0.5);
	if (kind == 6) {
		// lụa nước lượn sóng, càng xa mép vây càng mềm
		float t = COLOR.a, s = COLOR.g * 6.0 + COLOR.b * 5.0;
		VERTEX += NORMAL * (sin(TIME * 2.6 - t * 5.0 + s) * 0.34 + sin(TIME * 4.3 - t * 9.0 + s * 1.7) * 0.10) * t * smoothstep(0.0, 0.5, t);
		VERTEX.x += sin(TIME * 1.9 - t * 4.0 + s) * 0.14 * t * t;
	} else if (kind == 5 && COLOR.b > 0.5) {
		float t = COLOR.g;
		VERTEX += vec3(sin(TIME * 2.1 - t * 6.0 + UV2.x), sin(TIME * 2.7 - t * 7.0 + UV2.x * 2.0), 0.0) * 0.30 * t * t;
	}
	vn = (MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	vp = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.98, 78.23))) * 437.58); }
vec2 nham(vec2 p, float e) {
	float o = texture(noise, p).r;
	return vec2(texture(noise, p + vec2(e, 0.0)).r - o, texture(noise, p + vec2(0.0, e)).r - o);
}
// sao: chấm sáng có quầng, sao lớn có bốn tia, nhấp nháy lệch nhau
vec3 stars(vec2 p, float dense, float px) {
	vec2 o = floor(p), f = fract(p) - 0.5;
	float h = hash(o);
	if (h > dense) return vec3(0.0);
	vec2 d = f - (vec2(hash(o + 3.7), hash(o + 9.1)) - 0.5) * 0.55;
	float big = pow(hash(o + 5.3), 3.0), r = max(length(d), 0.001), wink = 0.65 + 0.35 * sin(TIME * (1.5 + 3.0 * big) + h * 60.0);
	float s = smoothstep(max(0.035 + 0.055 * big, px), 0.0, r) * 1.6 + exp(-r * 13.0) * 0.30 * big;
	s += step(0.4, big) * (smoothstep(0.012, 0.0, abs(d.x)) + smoothstep(0.012, 0.0, abs(d.y))) * pow(smoothstep(0.15, 0.0, r), 2.0) * 0.8;
	return mix(vec3(0.55, 0.82, 1.0), vec3(1.0, 0.95, 0.80), step(0.8, hash(o + 1.9))) * s * wink;
}
// dải tinh vân: trả về màu phát sáng
vec3 nebula(vec2 p, float mask) {
	vec2 w = vec2(texture(noise, p * 0.10 + vec2(TIME * 0.004, 0.0)).r, texture(noise, p * 0.10 + 0.37).r) - 0.5;
	float a = texture(noise, p * 0.17 + w * 0.55).r, b = texture(noise, p * 0.42 + w * 0.9 + 0.2).r;
	float n = smoothstep(0.42, 0.78, a * 0.68 + b * 0.32) * mask, core = smoothstep(0.58, 0.86, a * 0.6 + b * 0.4) * mask;
	return mix(vec3(0.03, 0.16, 0.42), vec3(0.05, 0.52, 0.72), smoothstep(0.35, 0.65, b)) * n * 0.75 + vec3(0.55, 0.88, 1.0) * core * 0.75 + vec3(0.30, 0.16, 0.55) * n * smoothstep(0.62, 0.40, b) * 0.40;
}
void fragment() {
	int kind = int(COLOR.r * 10.0 + 0.5);
	float g = COLOR.g, t = COLOR.a;
	vec3 nn = normalize(vn);
	if (dot(nn, VIEW) < 0.0 && (kind == 2 || kind == 3 || kind == 6)) nn = -nn;
	mat3 mv = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX);
	vec3 ice = vec3(0.24, 0.74, 1.0), c, em = vec3(0.0);
	float rough = 0.5, spec = 0.45, rimk = 1.0, ao = 1.0, gloss = 0.8;
	vec2 at = kind == 0 ? vec2(UV.x, UV.y * 1.25) : vec2(UV2.x, UV.y * 2.2 + UV.x * 3.0);
	float gone = fade * 1.3 - texture(noise, at * 0.13).r - 0.10;
	if (gone < 0.0 && fade < 0.995) discard;
	float n = texture(noise, at * 0.23).r, fine = texture(noise, at * 1.3).r;
	float tw = 1.0 - smoothstep(0.03, 0.14, length(fwidth(vp)));
	if (kind == 0) {
		float z = UV.x, a = UV.y, up = cos(a), aa = abs(a);
		float back = smoothstep(-0.30, 0.28, up + (n - 0.5) * 0.75);
		// rãnh bụng chạy từ cằm tới quá nửa thân, tắt dần ở mép
		float reach = smoothstep(1.62, 1.95, aa) * smoothstep(1.35, 0.35, z + (fine - 0.5) * 0.4) * smoothstep(-5.25, -4.9, z);
		float gx = a * 6.6, gr = abs(fract(gx) - 0.5) * 2.0;
		float px = fwidth(gx) * 2.0, groove = smoothstep(0.42 + px, 0.05, gr) * reach * smoothstep(1.2, 0.4, px);
		vec3 deep = mix(vec3(0.006, 0.022, 0.052), vec3(0.022, 0.085, 0.150), n * 0.7 + fine * 0.4), pale = mix(vec3(0.17, 0.27, 0.33), vec3(0.42, 0.55, 0.60), n * 0.7 + fine * 0.35);
		c = mix(pale, deep, back);
		// sẹo và vệt nước cọ dọc thân
		float scar = smoothstep(0.70, 0.78, texture(noise, vec2(z * 0.30 + a * 0.9, a * 0.8 - z * 0.42)).r);
		c = mix(c, vec3(0.24, 0.40, 0.47), scar * 0.16 * back);
		float spot = smoothstep(0.62, 0.72, texture(noise, vec2(z * 0.9, a * 1.1)).r) * smoothstep(0.55, -0.25, up) * smoothstep(-0.75, -0.2, up);
		c = mix(c, vec3(0.36, 0.52, 0.58), spot * 0.55);
		c *= 1.0 - 0.80 * groove;
		em += ice * groove * (0.05 + 0.75 * power) * (0.6 + 0.4 * sin(TIME * 2.0 - z * 1.8));
		// mặt da: nhám mịn cộng độ dốc của rãnh
		vec2 tilt = (nham(at * 0.55, 0.010) * 1.6 + nham(at * 1.9, 0.012) * 0.55) * tw;
		vec3 ea = normalize(mv * normalize(cross(vec3(0.0, 0.0, 1.0), vec3(sin(a), cos(a), 0.0)) + 0.0001)), ez = normalize(mv[2]);
		nn = normalize(nn - ez * tilt.x + ea * tilt.y + ea * sign(fract(gx) - 0.5) * smoothstep(0.0, 0.25, gr) * smoothstep(0.75, 0.35, gr) * 0.65 * reach * smoothstep(0.9, 0.3, px));
		// tinh vân và sao trên lưng
		float sky = smoothstep(-0.05, 0.75, up + (n - 0.5) * 0.5) * smoothstep(-5.1, -3.4, z);
		vec2 p = vec2(z, a * 1.35);
		float band = exp(-pow((a * 1.2 - sin(z * 0.75) * 0.55) * 1.35, 2.0));
		vec3 night = nebula(p, sky * (0.45 + 0.75 * band));
		float fp = length(fwidth(p));
		night += stars(p * 3.1, 0.55, fp * 3.1 * 0.8) * sky + stars(p * 6.7 + 4.0, 0.50, fp * 6.7 * 0.7) * sky * 0.60 * smoothstep(0.16, 0.05, fp) + stars(p * 1.35 + 9.0, 0.42, fp) * sky * 1.2;
		em += night * (0.62 + 0.85 * power);
		rough = mix(0.55, 0.42, back);
	} else if (kind == 1) {
		// vây: gốc nối màu da lưng, ra mép mỏng dần và trong
		float s = UV.x;
		float ray = abs(fract(s * 24.0 + t * 1.5) - 0.5) * 2.0;
		c = mix(vec3(0.010, 0.036, 0.070), vec3(0.030, 0.150, 0.225), t * 0.6 + n * 0.35);
		c = mix(c, vec3(0.22, 0.46, 0.55), smoothstep(0.62, 1.0, t) * 0.55 + smoothstep(0.10, 0.0, t) * 0.25);
		c *= 0.75 + 0.5 * fine;
		vec2 tilt = nham(vec2(s * 3.0, t * 1.2), 0.012) * 1.4 * tw;
		nn = normalize(nn - normalize(mv[0]) * (tilt.x + (fract(s * 24.0 + t * 1.5) - 0.5) * 0.30 * t * tw) - normalize(mv[2]) * tilt.y);
		em += ice * smoothstep(0.35, 0.0, ray) * smoothstep(0.45, 1.0, t) * (0.10 + 0.40 * power);
		vec2 p = vec2(s * 5.0, t * 2.0);
		em += (nebula(p + 3.0, 0.6) * 0.45 + stars(p * 2.4, 0.42, length(fwidth(p)) * 2.0) * 0.8) * (0.6 + 0.7 * power);
		rough = 0.45;
	} else if (kind == 2) {
		float wet = texture(noise, vec2(UV.x * 0.8, UV.y * 1.4)).r, deepk = smoothstep(0.35, 0.95, g);
		c = mix(vec3(0.20, 0.10, 0.14), vec3(0.34, 0.17, 0.20), wet) * mix(1.0, 0.15, deepk);
		c *= 0.8 + 0.2 * smoothstep(0.1, 0.4, abs(fract(UV.y * 7.0) - 0.5));
		em += ice * deepk * (0.10 + 1.0 * power) * (0.6 + 0.6 * wet);
		rough = 0.45; spec = 0.35; rimk = 0.1;
	} else if (kind == 3) {
		float k = fract(UV.x * 17.0), fringe = texture(noise, vec2(UV.x * 5.0, 0.3)).r;
		if (abs(k - 0.5) > 0.42 - 0.12 * UV.y || UV.y > 0.72 + 0.5 * (fringe - 0.35)) discard;
		c = mix(vec3(0.16, 0.20, 0.20), vec3(0.62, 0.66, 0.58), UV.y) * (0.6 + 0.8 * k);
		rimk = 0.3;
	} else if (kind == 4) {
		vec2 e = vec2(g, COLOR.b) * 2.0 - 1.0;
		float d = length(e), ray = texture(noise, vec2(atan(e.x, e.y) * 1.1, d * 0.6 - TIME * 0.05)).r;
		vec3 iris = mix(vec3(1.0, 0.80, 0.34), vec3(0.95, 0.46, 0.06), smoothstep(0.20, 0.60, d));
		iris = mix(iris, vec3(0.10, 0.60, 0.95), smoothstep(0.50, 0.72, d));
		iris = mix(iris, vec3(0.0, 0.03, 0.09), smoothstep(0.74, 0.95, d));
		float pupil = smoothstep(0.20, 0.27, length(e * vec2(0.62, 1.25)));
		em = iris * pupil * (0.5 + 0.6 * ray) * (0.85 + 0.6 * power) + vec3(1.0) * smoothstep(0.15, 0.06, length(e - vec2(-0.28, 0.34)));
		c = vec3(0.01); rough = 0.1; rimk = 0.0;
	} else if (kind == 5) {
		c = mix(vec3(0.020, 0.060, 0.095), vec3(0.40, 0.70, 0.82), smoothstep(0.15, 1.0, g)) * (0.75 + 0.5 * fine);
		em += ice * smoothstep(0.35, 1.0, g) * (0.14 + 0.45 * power);
		rough = 0.35;
	} else {
		// lụa nước: thớ dọc, mép xé thành dải, càng xa càng thưa
		float s = UV.x, thread = texture(noise, vec2(s * 2.6 + COLOR.b, t * 0.22 - TIME * 0.05)).r, strand = texture(noise, vec2(s * 7.0, t * 0.30 - TIME * 0.09)).r;
		float body_ = thread * 0.6 + strand * 0.4;
		if (body_ < 0.18 + 0.52 * pow(t, 1.3) || t > 0.99) discard;
		float edge = smoothstep(0.09, 0.0, body_ - (0.18 + 0.52 * pow(t, 1.3)));
		c = mix(vec3(0.016, 0.085, 0.145), vec3(0.10, 0.36, 0.48), smoothstep(0.30, 0.75, strand)) * mix(0.55, 1.0, smoothstep(0.0, 0.35, t));
		em += mix(vec3(0.05, 0.34, 0.62), vec3(0.45, 0.86, 1.0), strand) * (0.05 + 0.26 * power) + ice * edge * (0.22 + 0.4 * power);
		em += stars(vec2(s * 14.0, t * 4.5), 0.30, 0.03) * 0.8;
		rough = 0.45; rimk = 0.35; gloss = 0.4;
	}
	vec3 wn = (INV_VIEW_MATRIX * vec4(nn, 0.0)).xyz, wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float upw = clamp(wn.y * 0.5 + 0.5, 0.0, 1.0), ndv = clamp(dot(nn, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - ndv, 2.6) * smoothstep(-0.25, 0.75, dot(wn, moon));
	float key = max(dot(wn, normalize(moon + vec3(0.0, 0.5, 0.0))), 0.0);
	float shine = pow(max(dot(reflect(-wv, wn), moon), 0.0), 18.0) * 0.40 + pow(max(dot(reflect(-wv, wn), normalize(vec3(0.5, 0.75, 0.45))), 0.0), 26.0) * 0.20;
	c *= mix(0.50, 1.10, upw) * ao;
	em += c * (0.20 + 0.55 * key) + vec3(0.42, 0.80, 1.0) * (rim * (0.55 + 0.18 * fill) + shine * (1.0 - rough) * gloss) * rimk;
	em += c * vec3(0.80, 1.0, 1.18) * max(dot(wn, normalize(vec3(-moon.x, 0.30, -moon.z))), 0.0) * (kind == 2 ? 0.5 : fill);
	em += ice * smoothstep(0.16, 0.0, gone) * 2.2 * step(fade, 0.995);
	NORMAL = nn;
	ALBEDO = c * 0.55;               // nắng vàng của sân chỉ được chạm nhẹ, để giữ sắc biển sâu
	ROUGHNESS = rough;
	SPECULAR = spec * 0.25;
	EMISSION = em;
	ALPHA = 1.0;
}
