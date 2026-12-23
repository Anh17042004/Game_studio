// Tranh của sáu cõi luân hồi, dùng chung cho cửa cõi và mảnh vỡ. p: -1..1, par: lệch theo góc nhìn.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
const vec3 HI[6] = {vec3(1.0, 0.86, 0.50), vec3(0.62, 0.86, 0.98), vec3(1.0, 0.34, 0.16), vec3(0.46, 0.80, 0.34), vec3(0.62, 0.50, 0.92), vec3(1.0, 0.52, 0.12)};
const vec3 LO[6] = {vec3(0.86, 0.46, 0.14), vec3(0.10, 0.30, 0.46), vec3(0.22, 0.02, 0.03), vec3(0.03, 0.13, 0.06), vec3(0.07, 0.03, 0.15), vec3(0.16, 0.02, 0.0)};
float h(float x) { return fract(sin(x * 127.1) * 43758.5); }
vec3 realm(int k, vec2 p, vec2 par, float now) {
	float r = length(p), a = atan(p.y, p.x);
	vec3 hi = HI[k], lo = LO[k];
	vec3 c = mix(hi, lo, smoothstep(-0.25, 0.95, p.y + (texture(noise, p * 0.3 + par * 0.5 + now * 0.01).r - 0.5) * 0.9));
	// mặt trời hoặc mặt trăng của cõi ấy
	vec2 m = p - vec2(0.22, 0.34) - par * 0.55;
	float disc = smoothstep(0.20, 0.185, length(m));
	c = mix(c, k == 3 || k == 5 ? c : mix(vec3(1.0, 0.98, 0.92), hi, 0.25) * (k == 4 ? 0.55 : 1.15), disc * (k == 3 || k == 5 ? 0.0 : 1.0));
	c += hi * exp(-length(m) * 3.4) * 0.40;
	// ba lớp núi, mây hoặc rừng
	for (int i = 0; i < 3; i++) {
		float dep = 0.42 - 0.14 * float(i);
		float x = p.x + par.x * dep + float(i) * 3.7;
		float y = p.y + par.y * dep;
		float ridge = texture(noise, vec2(x * (0.30 + 0.12 * float(i)) + float(k) * 0.17, 0.31 + 0.2 * float(i))).r;
		float top = -0.62 * float(i + 1) / 3.0 + 0.10 + (ridge - 0.5) * (k == 0 ? 0.7 : 1.5);
		if (k == 2 || k == 5) top += abs(fract(x * 2.3) - 0.5) * 0.30;
		if (k == 3) { float tr = x * 3.0; top = mix(top, 1.2, step(abs(fract(tr) - 0.5 + (ridge - 0.5) * 0.3), 0.10 + 0.05 * h(floor(tr)))); }
		float on = smoothstep(top + 0.012, top - 0.012, y);
		vec3 lc = mix(mix(hi, lo, 0.45), lo * 0.35, float(i + 1) / 3.0);
		if (k == 0) lc = mix(vec3(1.0, 0.90, 0.70), vec3(0.95, 0.62, 0.28), float(i) / 2.0) * (0.75 + 0.5 * texture(noise, vec2(x, y) * 0.8).r);
		lc += hi * smoothstep(0.05, 0.0, top - y) * 0.35;
		c = mix(c, lc, on);
	}
	if (k == 3) for (int i = 0; i < 6; i++) {
		vec2 e = vec2(h(float(i)) * 1.5 - 0.75, h(float(i) + 9.0) * 0.9 - 0.65) - par * 0.12;
		float bl = step(0.12, fract(now * 0.4 + h(float(i) + 3.0)));
		float ex = min(length((p - e - vec2(0.05, 0.0)) * vec2(1.0, 1.7)), length((p - e + vec2(0.05, 0.0)) * vec2(1.0, 1.7)));
		c += vec3(1.0, 0.86, 0.25) * smoothstep(0.032, 0.014, ex) * bl;
	}
	if (k == 5 || k == 2) {
		float ce = texture(cells, p * 0.7 + par * 0.2 + vec2(0.0, k == 5 ? now * 0.03 : 0.0)).r;
		c += hi * smoothstep(0.16, 0.0, ce) * (k == 5 ? 1.5 : 0.35) * smoothstep(0.35, -0.5, p.y);
	}
	if (k == 4) {
		float w = texture(noise, vec2(a * 0.32 + r * 0.8 - now * 0.06, r * 0.7 - now * 0.09)).r;
		c = mix(c, vec3(0.42, 0.95, 0.72), smoothstep(0.60, 0.78, w) * 0.65);
	}
	if (k == 1) c += vec3(0.8, 0.95, 1.0) * smoothstep(0.02, 0.0, abs(p.y + 0.52 + par.y * 0.05 + 0.02 * sin(p.x * 30.0 + now * 2.0))) * 0.5;
	c *= 1.0 - 0.55 * smoothstep(0.55, 0.88, r);
	return c;
}
// vành phù văn quanh cửa
float frame(vec2 p, float now) {
	float r = length(p), a = atan(p.y, p.x);
	float ring = smoothstep(0.022, 0.006, abs(r - 0.865)) + 0.7 * smoothstep(0.014, 0.004, abs(r - 0.965));
	float cell = (a + now * 0.5) / 6.28318 * 24.0;
	ring += step(0.895, r) * step(r, 0.94) * step(abs(fract(cell) - 0.5), 0.30) * step(0.35, fract(h(floor(cell)) + floor((r - 0.895) * 90.0) * 0.37)) * 0.9;
	return ring + smoothstep(1.0, 0.86, r) * step(0.86, r) * 0.25;
}
