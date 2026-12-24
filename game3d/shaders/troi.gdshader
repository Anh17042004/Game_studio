shader_type sky;
// Trời sớm trên biển mây: xanh sâu trên cao, ấm dần về phía mặt trời, mây tơ trôi chậm, chân trời tan vào biển mây.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 top : source_color = vec3(0.17, 0.37, 0.53);
uniform vec3 mid : source_color = vec3(0.38, 0.59, 0.70);
uniform vec3 haze : source_color = vec3(0.74, 0.80, 0.84);
uniform vec3 warm : source_color = vec3(1.0, 0.81, 0.56);
uniform float light = 1.18;             // bù lại phần bộ tông màu kéo tối
uniform vec3 sun = vec3(0.5, 0.6, 0.6);
uniform float blood = 0.0;              // trời Huyết Trì: mây đỏ sẫm, trăng máu phía đông
uniform float murk = 0.0;               // trời Kiếm Trủng: mây xám kéo kín
void sky() {
	float y = EYEDIR.y;
	vec3 c = mix(mid, top, smoothstep(0.12, 0.75, y));
	c = mix(haze, c, smoothstep(-0.01, 0.26, y));
	float s = max(dot(EYEDIR, sun), 0.0);
	float low = smoothstep(0.70, 0.0, y);
	vec2 glow = normalize(normalize(sun.xz) + vec2(0.0, -0.85));                         // quầng ấm lan sang phía Tiên Sơn
	float side = max(dot(normalize(EYEDIR.xz + 0.0001), glow) * 0.5 + 0.5, 0.0);     // cả nửa trời phía mặt trời ngả kem
	c = mix(c, warm * 1.20, clamp(pow(side, 1.25) * low * 0.96 + pow(s, 3.0) * 0.40, 0.0, 0.94));
	if (y > 0.015) {
		vec2 p = EYEDIR.xz / (y + 0.16) * 0.115 + TIME * 0.0004;
		float a = texture(noise, p * vec2(0.8, 1.2)).r, b = texture(noise, p * 2.9 + a * 0.22).r, d = texture(noise, p * 7.0 + b * 0.1).r;
		float n = a * 0.55 + b * 0.30 + d * 0.15;
		float k = smoothstep(0.50, 0.72, n) * smoothstep(0.015, 0.16, y);
		vec3 cl = mix(vec3(0.56, 0.63, 0.72), vec3(1.0, 0.95, 0.87), smoothstep(0.52, 0.74, n));
		cl = mix(cl, warm * 1.08, pow(s, 4.0) * 0.6);
		c = mix(c, cl, k * 0.86);
	}
	c += vec3(1.0, 0.86, 0.62) * (pow(s, 900.0) * 1.6 + pow(s, 60.0) * 0.30 + pow(s, 9.0) * 0.16);
	if (murk > 0.0) {
		vec2 p = EYEDIR.xz / (max(y, 0.0) + 0.22) * 0.16 + TIME * 0.0012;
		float n = texture(noise, p).r * 0.6 + texture(noise, p * 2.3 + 0.3).r * 0.4;
		vec3 g = mix(vec3(0.33, 0.37, 0.41), vec3(0.74, 0.76, 0.76), smoothstep(0.36, 0.68, n));
		g = mix(vec3(0.62, 0.66, 0.69), g, smoothstep(0.0, 0.30, y));
		c = mix(c, g + c * 0.10, murk * 0.86);
	}
	if (blood > 0.0) {
		vec2 p = EYEDIR.xz / (max(y, 0.0) + 0.20) * 0.15 + TIME * 0.0011;
		float n = texture(noise, p * vec2(0.8, 1.3)).r * 0.55 + texture(noise, p * 2.4 + 0.3).r * 0.30 + texture(noise, p * 6.0).r * 0.15;
		vec3 md = normalize(vec3(1.0, 0.40, -0.20));
		float m = dot(EYEDIR, md), near = pow(max(m, 0.0), 6.0);
		vec3 g = mix(vec3(0.070, 0.045, 0.085), vec3(0.30, 0.135, 0.175), smoothstep(0.38, 0.70, n));
		g = mix(vec3(0.33, 0.165, 0.185), g, smoothstep(0.0, 0.34, y));
		g += vec3(0.52, 0.12, 0.08) * near * (0.35 + 0.65 * n);
		vec3 u = normalize(cross(md, vec3(0.0, 1.0, 0.0))), v = cross(u, md);
		vec2 q = vec2(dot(EYEDIR, u), dot(EYEDIR, v)) / 0.155;
		float r = length(q);
		if (m > 0.0 && r < 1.35) {
			float sea_ = smoothstep(0.42, 0.62, texture(noise, q * 0.16 + 0.31).r * 0.65 + texture(noise, q * 0.47).r * 0.35);
			vec3 disc = mix(vec3(1.0, 0.42, 0.26), vec3(0.62, 0.14, 0.10), sea_) * (0.72 + 0.45 * sqrt(max(1.0 - r * r, 0.0)));
			float veil_ = smoothstep(0.56, 0.74, n) * 0.6;
			g = mix(g, disc, smoothstep(1.0, 0.975, r) * (1.0 - veil_));
			g += vec3(0.75, 0.16, 0.07) * smoothstep(1.35, 1.0, r) * step(1.0, r) * 0.30;
		}
		c = mix(c, g, blood);
	}
	COLOR = c * light;
}
