shader_type spatial;
// Lò đan đồng cổ: hồi văn quanh miệng, bát quái giữa thân, cánh sen úp trên nóc; nung lên thì hoa văn rực lửa.
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float plain = 0.0;
instance uniform float heat = 0.0;
instance uniform float see = 0.0;      // 1: nhìn xuyên thành lò
varying vec3 p;
varying vec3 gn;
void vertex() { p = VERTEX; gn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
float key(vec2 g) {                    // một ô hồi văn 8x7
	ivec2 c = ivec2(floor(g * vec2(8.0, 7.0)));
	int row[7] = int[7](254, 130, 186, 170, 138, 251, 0);
	return float((row[clamp(6 - c.y, 0, 6)] >> clamp(7 - c.x, 0, 7)) & 1);
}
float relief(float a, float y) {
	float h = 0.0;
	if (y > 0.62 && y < 1.14) h = max(h, key(vec2(fract(a * 30.0), (y - 0.62) / 0.52)));
	if (y > 2.46 && y < 2.86) h = max(h, key(vec2(fract(a * 34.0), (y - 2.46) / 0.40)));
	h = max(h, smoothstep(0.045, 0.030, min(min(abs(y - 0.58), abs(y - 1.20)), min(abs(y - 2.40), abs(y - 2.92)))));
	if (y > 1.24 && y < 2.36) {
		float u = fract(a * 8.0), id = floor(a * 8.0);
		vec2 g = vec2((u - 0.5) * 2.55, y - 1.80);
		float r = length(g);
		h = max(h, smoothstep(0.040, 0.022, abs(r - 0.52)));
		h = max(h, smoothstep(0.022, 0.010, abs(r - 0.44)) * 0.7);
		float line = (g.y + 0.30) / 0.20;
		int li = int(floor(line));
		if (abs(g.x) < 0.30 && li >= 0 && li < 3) {
			int bits = int(mod(id * 3.0 + 1.0, 8.0));
			float broken = float((bits >> li) & 1);
			h = max(h, step(abs(fract(line) - 0.5), 0.27) * step(broken * 0.055, abs(g.x)));
		}
		// mây cuộn chen giữa hai quẻ
		vec2 q = vec2(abs(u - 0.5) * 2.55 - 1.275, g.y);
		float s = length(q), t = atan(q.y, q.x);
		h = max(h, smoothstep(0.35, 0.65, sin(s * 26.0 - t * 2.0)) * smoothstep(0.50, 0.42, s) * 0.85);
	}
	if (y > 2.98) {
		float v = clamp((y - 2.98) / 0.92, 0.0, 1.0);
		float x = abs(fract(a * 16.0) - 0.5) * 2.0;
		float w = sqrt(max(1.0 - v * v, 0.0)) * 0.92;
		h = max(h, smoothstep(w, w - 0.10, x) * 0.55 + smoothstep(0.10, 0.04, abs(x - w + 0.08)) * 0.45);
	}
	return h;
}
void fragment() {
	if (see > 0.0) {
		vec2 px = floor(mod(FRAGCOORD.xy, 4.0));
		if (fract((px.x * 5.0 + px.y * 7.0) / 16.0) < see) discard;
	}
	vec3 n = normalize(gn), v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float a = atan(p.x, p.z) / TAU + 0.5, y = p.y;
	float n1 = texture(noise, vec2(a * 4.0, y * 0.35)).r, n2 = texture(noise, vec2(a * 14.0, y * 1.3 + 0.3)).r;
	float h = 0.45, up = 0.0, sd = 0.0;
	if (plain < 0.5) {
		h = relief(a, y);
		up = relief(a, y - 0.03) - relief(a, y + 0.03);
		sd = relief(a - 0.0016, y) - relief(a + 0.0016, y);
	}
	n = normalize(n + vec3(0.0, -up * 0.55, 0.0) + normalize(vec3(p.z, 0.0, -p.x) + 1e-4) * sd * 0.45 + (vec3(n2, n1, n2) - 0.5) * 0.22);
	vec3 l1 = normalize(vec3(0.45, 0.80, 0.42)), l2 = normalize(vec3(-0.7, 0.25, 0.3));
	vec3 bronze = mix(vec3(0.235, 0.140, 0.064), vec3(0.88, 0.58, 0.26), smoothstep(0.1, 0.9, h * 0.75 + n1 * 0.35));
	float moss = smoothstep(0.50, 0.72, n1 * 0.75 + n2 * 0.35) * (1.0 - h * 0.75);
	bronze = mix(bronze, vec3(0.13, 0.30, 0.235), moss * 0.7);
	float dif = 0.52 + 0.80 * clamp(dot(n, l1), 0.0, 1.0) + 0.25 * clamp(dot(n, l2), 0.0, 1.0);
	float sp = pow(clamp(dot(reflect(-v, n), l1), 0.0, 1.0), 22.0) * (0.35 + 0.9 * h) + 0.25 * pow(clamp(dot(reflect(-v, n), l2), 0.0, 1.0), 9.0);
	vec3 c = bronze * dif + vec3(1.0, 0.76, 0.42) * sp * 0.75 * (1.0 - moss);
	c *= 0.55 + 0.45 * smoothstep(0.0, 0.55, h + 0.25);
	float rim = pow(1.0 - clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0), 3.0);
	c += vec3(1.0, 0.45, 0.14) * rim * (0.30 + 0.35 * heat);
	// nung: rãnh hoa văn rực lửa, thân đỏ dần từ miệng lên
	float lick = texture(noise, vec2(a * 11.0, y * 0.9 - TIME * 0.6)).r;
	float groove = plain < 0.5 ? smoothstep(0.55, 0.0, h) * smoothstep(3.95, 3.0, y) : 0.4;
	vec3 fire = mix(vec3(0.85, 0.13, 0.015), vec3(1.0, 0.52, 0.12), smoothstep(0.40, 0.80, lick));
	c = mix(c, c * vec3(1.0, 0.55, 0.34), heat * 0.55);
	c += fire * (groove * (0.35 + 0.65 * smoothstep(0.30, 0.70, lick)) * 0.62 + smoothstep(1.7, 0.0, y + (lick - 0.5) * 0.8) * 0.28) * heat;
	ALBEDO = c;
}
