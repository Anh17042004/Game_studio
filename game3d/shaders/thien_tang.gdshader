shader_type spatial;
// Một tầng trời của Thiên Khuynh Cửu Trùng: ngọc thạch xanh khắc chòm sao, viền vàng, mép dưới bốc linh quang. COLOR.r: 0 ngọc, 1 vàng.
render_mode cull_back, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
instance uniform float id = 0.0;
varying vec3 q;
varying vec3 qn;
varying float qy;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
vec2 spot(vec2 c) { return c + 0.2 + 0.6 * vec2(hash(c), hash(c + 7.3)); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0)); }
void vertex() { q = (vec4(VERTEX, 1.0)).xyz * vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz)); qn = NORMAL; qy = VERTEX.y; }
void fragment() {
	bool lid = abs(qn.y) > 0.6;
	float a = atan(q.x, q.z), r = length(q.xz);
	vec2 u = lid ? q.xz : vec2(a * r, q.y);
	float n = texture(noise, u * 0.055 + id * 0.17).r, f = texture(noise, u * 0.31 + 0.4).r;
	if (fade < 0.995 && n * 0.75 + 0.12 > fade) discard;
	float rock = n * 0.6 + f * 0.4;
	vec3 c = mix(vec3(0.055, 0.105, 0.20), vec3(0.32, 0.46, 0.62), smoothstep(0.30, 0.70, rock));
	c = mix(c, vec3(0.62, 0.70, 0.74), smoothstep(0.022, 0.0, abs(n - 0.52)) * 0.6);
	vec3 glow = vec3(0.0);
	// chòm sao: mỗi ô một sao, nối với sao ô bên cạnh
	vec2 g = u * (lid ? 0.36 : 0.62) + id * 3.7, c0 = floor(g);
	float line = 9.0, star = 9.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 k = c0 + vec2(float(x), float(y));
		vec2 s = spot(k);
		star = min(star, length(g - s) / (0.4 + 1.1 * hash(k + 2.0)));
		if (hash(k + 5.1) > 0.50) line = min(line, seg(g, s, spot(k + vec2(1.0, 0.0))));
		if (hash(k + 9.7) > 0.62) line = min(line, seg(g, s, spot(k + vec2(0.0, 1.0))));
	}
	float px = min(max(fwidth(g.x), fwidth(g.y)), 0.2);
	float neb = texture(noise, u * 0.045 + vec2(id * 0.31, TIME * 0.006)).r;
	glow += vec3(0.16, 0.34, 0.80) * smoothstep(0.42, 0.75, neb) * 0.75 + vec3(0.46, 0.20, 0.62) * smoothstep(0.55, 0.30, neb) * 0.35;      // tinh vân trôi trong ngọc
	glow += vec3(0.42, 0.78, 1.0) * smoothstep(0.012 + px, 0.004, line) * (lid ? 0.55 : 0.35) + vec3(1.0, 0.93, 0.74) * smoothstep(0.085 + px, 0.02, star) * (1.3 + 0.7 * sin(TIME * 3.0 + hash(c0) * 40.0));
	c *= lid ? 1.0 : 0.62;
	if (lid) {
		float ring = abs(fract(r * 0.30) - 0.5);
		c = mix(c, vec3(0.80, 0.56, 0.22), smoothstep(0.030, 0.012, ring) * 0.8);
	} else {
		// dải vân mây cuộn mạ vàng chạy sát mép dưới
		vec2 m = vec2(fract(u.x * 0.75) - 0.5, (qy + 0.18) * 7.0);
		float curl = abs(length(m * vec2(1.0, 0.55) - vec2(0.12, 0.0)) - 0.22 - 0.05 * sin(atan(m.y, m.x)));
		float carve = max(smoothstep(0.075, 0.03, curl) * step(abs(m.y), 0.9), smoothstep(0.10, 0.05, abs(abs(m.y) - 0.92)));
		c = mix(c, vec3(0.86, 0.62, 0.26), carve * 0.85);
		glow = mix(glow, vec3(1.0, 0.68, 0.26) * 0.18, carve);
	}
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float gold = step(0.5, COLOR.r);
	c = mix(c, vec3(0.86, 0.60, 0.24) * (0.7 + 0.5 * f), gold);
	glow *= 1.0 - gold;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float edge = fade < 0.995 ? smoothstep(0.10, 0.0, fade - n * 0.75 - 0.12) : 0.0;
	ALBEDO = c * (0.80 + 0.30 * wn.y);
	METALLIC = mix(0.10, 0.75, gold);
	ROUGHNESS = mix(0.42 + 0.3 * f, 0.36, gold);
	SPECULAR = 0.55;
	EMISSION = c * (0.24 + 0.30 * smoothstep(0.2, -0.8, wn.y)) + glow * (0.65 + 1.3 * hot) + vec3(0.40, 0.70, 1.0) * (rim * (0.18 + 0.5 * hot) + edge * 1.6);
}
