shader_type spatial;
// Đuôi phượng: chín lông công có mắt, mười dải lụa lửa, ba mươi tư sợi mảnh, đều chạy dọc một đường cong trôi theo thân.
render_mode cull_disabled, blend_mix, depth_draw_always, unshaded, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 pts[20];
uniform vec3 xs[20];
uniform float low = -1000.0;
uniform vec3 moon = vec3(0.0, 0.62, 0.78);
uniform float big = 1.0;
uniform float fade = 1.0;
uniform float heat = 0.0;
varying vec3 wn;
varying vec3 wp;
vec3 line(float s) {
	float f = clamp(s, 0.0, 0.9999) * 19.0;
	int i = int(f);
	vec3 a = pts[max(i - 1, 0)], b = pts[i], c = pts[min(i + 1, 19)], d = pts[min(i + 2, 19)];
	float t = f - float(i);
	return 0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t);
}
void vertex() {
	float v = UV.y, kind = COLOR.r, s = v * COLOR.g, r = COLOR.b * 6.28;
	vec3 p = line(s), t = normalize(line(s + 0.02) - line(s - 0.02) + vec3(0.0, 0.0001, 0.0));
	float fi = clamp(s, 0.0, 0.9999) * 19.0;
	vec3 ax = mix(xs[int(fi)], xs[min(int(fi) + 1, 19)], fract(fi));
	vec3 x = normalize(ax - t * dot(ax, t) + vec3(0.0001, 0.0, 0.0)), y = cross(t, x);
	// xòe như quạt rồi khép nhẹ ở ngọn, mỗi dải lượn một pha riêng
	float open = (0.10 + 3.1 * pow(s, 0.80) - 0.55 * s * s) * big;
	float soft = kind < 0.25 ? 0.55 : (kind < 0.75 ? 1.0 : 1.35);
	float a = TIME * 2.3 - s * 8.5 + r;
	p += x * (UV2.x * open + sin(a) * 0.42 * s * soft * big);
	p += y * (UV2.y * open * 0.55 + (cos(a * 0.83 + UV2.x * 2.0) * 0.40 * s * soft - abs(UV2.x) * 0.35 * s) * big);
	float tw = (sin(a * 0.7 + 1.3) * 0.75 * soft + UV2.x * 0.35) * smoothstep(0.05, 0.6, v);
	vec3 w = x * cos(tw) + y * sin(tw);
	float wide = kind < 0.25 ? 0.44 : (kind < 0.75 ? 0.30 * (0.45 + 0.9 * sin(3.14 * pow(v, 0.7))) : 0.075);
	p += w * VERTEX.x * wide * COLOR.a * big;
	p.y += max(low - p.y, 0.0) * 0.96;
	wn = normalize(cross(t, w));
	wp = p;
	VERTEX = p;
	NORMAL = wn;
}
vec3 fire(float k) {
	vec3 c = mix(vec3(0.115, 0.004, 0.008), vec3(0.50, 0.020, 0.012), smoothstep(0.0, 0.28, k));
	c = mix(c, vec3(0.95, 0.170, 0.020), smoothstep(0.24, 0.55, k));
	c = mix(c, vec3(1.0, 0.52, 0.090), smoothstep(0.50, 0.78, k));
	return mix(c, vec3(1.0, 0.86, 0.50), smoothstep(0.78, 1.0, k));
}
void fragment() {
	float kind = COLOR.r, rnd = COLOR.b, u = (UV.x - 0.5) * 2.0, v = UV.y, au = abs(u);
	if (fade * 1.3 - texture(noise, wp.xy * 0.045 - vec2(0.0, TIME * 0.12)).r - 0.10 < 0.0 && fade < 0.995) discard;
	vec3 n = FRONT_FACING ? wn : -wn;
	float lit = 0.55 + 0.45 * abs(dot(n, moon)), rim = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.0);
	vec3 c;
	if (kind < 0.25) {
		// lông công: thân mảnh có tơ thưa, chóp phình thành mắt
		float eye = length(vec2(u * 0.95, (v - 0.915) * 15.5));
		float stem = smoothstep(0.050, 0.020, au);
		float barb = fract(v * 62.0 - au * 2.2 + rnd);
		float len = (0.30 + 0.34 * v) * (0.65 + 0.6 * texture(noise, vec2(rnd * 3.0 + sign(u) * 0.3, v * 5.0)).r);
		bool hair = abs(barb - 0.5) < 0.30 * (1.0 - au / len) + 0.03 && au < len && v < 0.955;
		float disc = 0.98 + 0.05 * sin(atan(u, (v - 0.915) * 15.5) * 26.0);
		if (stem < 0.5 && !hair && eye > disc) discard;
		if (v > 0.985) discard;
		c = fire(0.10 + 0.50 * v + 0.10 * barb + 0.10 * rnd) * (0.55 + 0.45 * lit);
		c = mix(c, vec3(1.0, 0.66, 0.24), stem * 0.85);
		if (eye < disc) {
			float ray = 0.80 + 0.20 * sin(atan(u, (v - 0.915) * 15.5) * 40.0);
			c = mix(fire(0.52), fire(0.86), smoothstep(0.95, 0.70, eye)) * ray;
			c = mix(c, vec3(0.34, 0.012, 0.022), smoothstep(0.66, 0.60, eye));
			c = mix(c, vec3(1.0, 0.62, 0.16), smoothstep(0.05, 0.02, abs(eye - 0.60)));
			c = mix(c, vec3(0.03, 0.34, 0.36), smoothstep(0.42, 0.36, eye));
			c = mix(c, vec3(0.012, 0.03, 0.09), smoothstep(0.22, 0.17, length(vec2(u, (v - 0.905) * 15.5))));
			c += vec3(1.0, 0.55, 0.16) * smoothstep(0.16, 0.0, abs(eye - 0.62)) * (0.35 + 0.7 * heat);
		}
	} else if (kind < 0.75) {
		// lụa lửa: thớ chạy dọc, mép cháy thành lưỡi
		float f = texture(noise, vec2(u * 0.22 + rnd * 4.0, v * 1.5 - TIME * 0.42)).r;
		float g = texture(noise, vec2(u * 0.9 + rnd * 7.0, v * 0.55 - TIME * 0.16)).r;
		float e = 1.0 - au - (f - 0.30) * 1.15 * (0.35 + 0.65 * v) - smoothstep(0.78, 1.0, v + (f - 0.5) * 0.3);
		if (e < 0.0) discard;
		float fold = 0.5 + 0.5 * sin(u * 5.0 + g * 9.0 + v * 7.0);
		c = fire(0.04 + 0.34 * fold + 0.24 * v + 0.16 * rnd) * (0.45 + 0.55 * lit);
		c = mix(c, fire(0.90), smoothstep(0.16, 0.02, e) * 0.85);
	} else {
		if (au > (1.0 - v) * 0.9 + 0.10) discard;
		c = fire(0.45 + 0.50 * v) * (0.6 + 0.5 * lit);
	}
	c += vec3(1.0, 0.50, 0.18) * rim * 0.07;
	c *= mix(0.45, 1.0, smoothstep(0.0, 0.22, v)) * (0.92 + 0.12 * heat);
	ALBEDO = c;
	ALPHA = 1.0;
}
