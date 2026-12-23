shader_type spatial;
// Phiên Thiên Ấn: thân bích ngọc chạm hồi văn, nẹp vàng, núi đá trên lưng, mặt ấn khắc chữ đỏ rực.
// COLOR.r: 0 ngọc, 0.25 vàng, 0.5 đá núi, 0.75 mặt khắc
render_mode blend_mix, unshaded, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform sampler2D face : repeat_disable, filter_linear_mipmap;
uniform sampler2D carve : repeat_enable, filter_linear_mipmap;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
varying vec3 lp;
varying vec3 ln;
varying vec3 wn;
void vertex() { lp = VERTEX; ln = NORMAL; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
vec3 tri(sampler2D t, vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= w.x + w.y + w.z;
	return texture(t, p.yz).rgb * w.x + texture(t, p.xz).rgb * w.y + texture(t, p.xy).rgb * w.z;
}
vec3 da(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= w.x + w.y + w.z;
	return texture(rock, p.yz).rgb * w.x + texture(rock, p.xz).rgb * w.y + texture(rock, p.xy).rgb * w.z;
}
void fragment() {
	int k = int(COLOR.r * 4.0 + 0.5);
	vec3 sun = normalize(vec3(-0.45, 0.62, 0.64));
	vec3 n = normalize(wn);
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 c = vec3(0.0);
	float f = pow(1.0 - abs(dot(n, v)), 3.0);
	if (k == 0) {
		vec2 u = UV * vec2(3.0, 1.0);
		float e = 0.006;
		float h0 = texture(carve, u).r, hx = texture(carve, u + vec2(e, 0.0)).r, hy = texture(carve, u + vec2(0.0, e)).r;
		vec3 t = normalize(cross(abs(ln.y) > 0.9 ? vec3(0, 0, 1) : vec3(0, 1, 0), ln));
		vec3 wt = normalize(MODEL_NORMAL_MATRIX * t), wb = normalize(cross(n, wt));
		n = normalize(n + (wt * (h0 - hx) + wb * (h0 - hy)) * 0.9);
		float vein = tri(noise, lp * 0.55, ln).r, fine = tri(noise, lp * 2.1 + 0.3, ln).r;
		vec3 jade = mix(vec3(0.035, 0.17, 0.115), vec3(0.20, 0.50, 0.36), smoothstep(0.28, 0.72, vein));
		jade = mix(jade, vec3(0.60, 0.80, 0.68), smoothstep(0.030, 0.0, abs(fine - 0.5)) * 0.45 + smoothstep(0.66, 0.80, vein) * 0.5);
		float wrap = clamp((dot(n, sun) + 0.45) / 1.45, 0.0, 1.0);
		float sp = pow(clamp(dot(n, normalize(sun + v)), 0.0, 1.0), 70.0);
		c = jade * (0.20 + 0.85 * wrap) * mix(0.55, 1.0, h0) + vec3(0.85, 1.0, 0.92) * sp * 0.55;
		c += vec3(0.20, 0.62, 0.44) * f * 0.75;
		// ngọc đánh bóng: soi một dải trời sáng, trong lòng hơi thấu quang
		vec3 r = reflect(-v, n);
		float strip = smoothstep(0.02, 0.10, r.y) * smoothstep(0.62, 0.20, r.y) * (0.55 + 0.9 * texture(noise, vec2(atan(r.x, r.z) * 0.35, r.y * 0.6)).r);
		c += vec3(0.46, 0.66, 0.60) * strip * (0.10 + 0.55 * f) * h0;
		c += jade * vec3(0.55, 1.0, 0.75) * pow(clamp(dot(v, -sun) * 0.5 + 0.5, 0.0, 1.0), 2.0) * 0.45;
		c += vec3(1.0, 0.34, 0.12) * hot * smoothstep(0.55, 0.30, h0) * 0.65;
	} else if (k == 1) {
		float wear = tri(noise, lp * 1.8, ln).r;
		float wrap = clamp(dot(n, sun) * 0.7 + 0.3, 0.0, 1.0);
		float sp = pow(clamp(dot(n, normalize(sun + v)), 0.0, 1.0), 28.0);
		c = mix(vec3(0.30, 0.16, 0.04), vec3(0.88, 0.60, 0.22), wear) * (0.25 + 0.9 * wrap) + vec3(1.0, 0.86, 0.55) * (sp * 0.8 + f * 0.35);
	} else if (k == 2) {
		vec3 r = da(lp * 0.85, ln);
		float moss = smoothstep(0.55, 0.85, ln.y) * smoothstep(0.35, 0.6, texture(noise, lp.xz * 1.3).r);
		r = mix(r * vec3(0.82, 0.92, 0.92), vec3(0.10, 0.17, 0.07) * (0.6 + r.g), moss * 0.85);
		float snow = smoothstep(1.35, 1.65, lp.y + (texture(noise, lp.xz * 1.7).r - 0.5) * 0.5) * smoothstep(0.25, 0.6, ln.y);
		r = mix(r, vec3(0.82, 0.88, 0.95), snow);
		c = r * (0.20 + 0.95 * clamp(dot(n, sun), 0.0, 1.0) + 0.15 * (0.5 + 0.5 * n.y)) + vec3(0.34, 0.48, 0.66) * f * 0.28;
	} else {
		vec3 q = texture(face, UV).rgb;
		float m = q.r, e = 0.0035;
		float dx = texture(face, UV - vec2(e, 0.0)).g - texture(face, UV + vec2(e, 0.0)).g, dy = texture(face, UV - vec2(0.0, e)).g - texture(face, UV + vec2(0.0, e)).g;
		float vein0 = texture(noise, UV * 3.0).r, fine0 = texture(noise, UV.yx * 7.0 + 0.3).r;
		vec3 wt = normalize(MODEL_NORMAL_MATRIX * vec3(1.0, 0.0, 0.0)), wb = normalize(MODEL_NORMAL_MATRIX * vec3(0.0, 0.0, 1.0));
		vec3 b = normalize(n + (wt * dx + wb * dy) * 1.7 + (wt * (vein0 - 0.5) + wb * (fine0 - 0.5)) * 0.30);
		float vein = tri(noise, lp * 0.8, ln).r;
		vec3 jade = mix(vec3(0.05, 0.19, 0.14), vec3(0.24, 0.50, 0.38), vein) * (0.62 - 0.42 * q.b);
		float pulse = 0.75 + 0.25 * sin(TIME * 9.0 + lp.x * 3.0);
		// nét chữ chạm nổi, vát cạnh, thấm chu sa; nóng lên thì lòng nét rực trước
		vec3 key = normalize(vec3(0.55, -0.35, 0.62));
		float lit = clamp(dot(b, key) * 0.65 + 0.35, 0.0, 1.0), gl = pow(clamp(dot(reflect(-v, b), key), 0.0, 1.0), 18.0);
		vec3 cin = mix(vec3(0.075, 0.006, 0.006), vec3(0.80, 0.115, 0.050), lit * lit) * (0.55 + 0.75 * fine0) + vec3(1.0, 0.62, 0.42) * gl * 0.55;
		float frame = smoothstep(0.80, 0.84, max(abs(UV.x - 0.5), abs(UV.y - 0.5)) * 2.0), heart = pow(q.g, 6.0) * (1.0 - 0.80 * frame);
		cin += vec3(1.0, 0.20, 0.035) * hot * (0.04 + 0.42 * heart) * pulse * (0.45 + 0.75 * fine0) + vec3(1.0, 0.58, 0.18) * hot * heart * heart * 0.30 * smoothstep(0.35, 0.65, vein0);
		c = mix(jade, cin, m);
		c += vec3(1.0, 0.24, 0.06) * q.b * (1.0 - m) * (0.03 + 0.17 * hot);
	}
	c += vec3(0.75, 1.0, 0.86) * f * hot * 0.35;
	float er = fade < 1.0 ? tri(cells, lp * 0.6, ln).r : 1.0;
	float a = fade >= 1.0 ? 1.0 : smoothstep(0.0, 0.08, er * 0.8 + 0.1 - (1.0 - fade));
	if (a < 0.02) discard;
	if (fade < 1.0) c += vec3(0.55, 1.0, 0.75) * smoothstep(0.16, 0.0, er * 0.8 + 0.1 - (1.0 - fade)) * 1.4;
	ALBEDO = c;
	ALPHA = a;
}
