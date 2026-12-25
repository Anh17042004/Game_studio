shader_type spatial;
// Hồ độc Vạn Độc Quật: nước lục bảo sánh đặc, lòng hồ rực, bọt sủi từng ổ nổi lên rồi vỡ, váng tím loang. COLOR.r: sâu 0..1.
render_mode unshaded, shadows_disabled, cull_back, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 g = wp.xz;
	float a = texture(noise, g * 0.021 + vec2(TIME * 0.006, 0.0)).r;
	vec2 bend_ = vec2(a, texture(noise, g * 0.021 + 0.5 - vec2(0.0, TIME * 0.007)).r) - 0.5;
	float b = texture(noise, g * 0.075 + bend_ * 0.9).r;
	float d = COLOR.r;
	vec3 c = mix(vec3(0.17, 0.66, 0.36), vec3(0.012, 0.215, 0.165), smoothstep(0.0, 0.85, d + (a - 0.5) * 0.5));
	float vein = smoothstep(0.050, 0.0, abs(b - 0.50)) * smoothstep(0.35, 0.62, a);
	c += vec3(0.16, 0.80, 0.42) * vein * 0.50;
	c = mix(c, vec3(0.20, 0.085, 0.34), smoothstep(0.58, 0.72, texture(noise, g * 0.013 + bend_ * 0.5 + 0.2).r) * 0.62);
	float far = length(VERTEX);
	if (far < 95.0) {
		vec3 foam = vec3(0.0);
		for (int i = 0; i < 2; i++) {    // bọt sủi: mỗi ô một bọt, lớn dần rồi vỡ thành vòng
			float s = i == 0 ? 0.42 : 0.95;
			vec2 p = g * s + float(i) * 7.3, id = floor(p), f = fract(p) - 0.5;
			float r = h2(id), t = fract(TIME * (0.16 + 0.2 * r) + r * 9.0);
			float nest = smoothstep(0.50, 0.60, texture(noise, id / s * 0.035).r);
			vec2 o = f - (vec2(h2(id + 3.0), h2(id + 7.0)) - 0.5) * 0.45;
			float l = length(o), rad = 0.06 + 0.20 * min(t * 1.4, 1.0) * (0.5 + r);
			float ring_ = smoothstep(0.035, 0.0, abs(l - rad)) * smoothstep(1.0, 0.72, t);
			float gleam = smoothstep(0.045, 0.01, length(o - vec2(-0.35, -0.35) * rad)) * step(t, 0.72);
			foam += (vec3(0.35, 0.95, 0.60) * ring_ * 0.75 + vec3(0.85, 1.0, 0.85) * gleam) * nest;
		}
		c += foam * smoothstep(95.0, 45.0, far);
	}
	c += vec3(0.45, 0.95, 0.55) * smoothstep(0.13, 0.0, d + (b - 0.5) * 0.10) * 0.45;
	vec3 n = normalize((VIEW_MATRIX * vec4(bend_.x * 0.35, 1.0, bend_.y * 0.35, 0.0)).xyz);
	float fr = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 4.0);
	c = mix(c, mix(vec3(0.10, 0.25, 0.22), vec3(0.58, 0.82, 0.62), smoothstep(0.48, 0.66, texture(noise, g * vec2(0.020, 0.008) + bend_ * 0.4).r)), fr * 0.55);
	float fog_ = 1.0 - exp(-max(length(VERTEX) - 25.0, 0.0) * 0.0075);
	ALBEDO = mix(c, vec3(0.10, 0.34, 0.31), fog_ * 0.88);
}
