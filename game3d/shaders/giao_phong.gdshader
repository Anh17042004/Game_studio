shader_type spatial;
// Chỗ hai chiêu ghì vào nhau: lưỡi sáng dựng đứng, lõi trắng xoáy, tia bắn tỏa ra hai phía. Trục x của tấm là hướng đấu.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 one = vec3(1.0, 0.45, 0.12);
uniform vec3 two = vec3(0.9, 0.12, 0.28);
uniform float disc = 0.26;             // bán kính mặt tiếp xúc trên tấm
uniform float power = 0.0;
uniform float fade = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	p.y = -p.y;
	float r = length(p), a = atan(p.y, p.x), t = TIME;
	float n = texture(noise, vec2(p.y * 0.9 - t * 0.9 * sign(p.y), p.x * 2.0)).r;
	float n2 = texture(noise, vec2(p.y * 2.6 - t * 1.7 * sign(p.y), p.x * 5.0 + 0.4)).r;
	float ay = abs(p.y) / disc;
	// lưỡi sáng: thẳng ở giữa, ra ngoài mép thì xòe thành quạt
	float open = 0.007 + 0.006 * power + 0.16 * pow(max(ay - 0.85, 0.0), 1.35) * disc;
	float bend = (n - 0.5) * 0.10 * smoothstep(0.7, 1.8, ay);
	float x = abs(p.x + bend) / open;
	float blade = exp(-x * x) * smoothstep(2.3, 0.9, ay) * (0.25 + 1.2 * n2);
	float soft = exp(-abs(p.x) * 13.0) * smoothstep(1.7, 0.2, ay) * 0.55;
	// lõi xoáy
	float spin = texture(noise, vec2(a / TAU * 2.0 + r * 1.6 - t * 0.35, r * 1.3 + t * 0.10)).r;
	float core = exp(-r * r * 420.0) * 1.5 + exp(-r * 17.0) * (0.20 + 1.1 * smoothstep(0.42, 0.72, spin));
	// tia dài
	float ray = texture(noise, vec2(a / TAU * 7.0, t * 0.10)).r * 0.6 + texture(noise, vec2(a / TAU * 19.0, 0.4 - t * 0.16)).r * 0.4;
	ray = smoothstep(0.50, 0.80, ray) * exp(-r * 3.6) * smoothstep(0.02, 0.14, r);
	vec3 side = mix(one, two, smoothstep(-0.05, 0.05, p.x));
	vec3 c = mix(side, vec3(1.0, 0.95, 0.90), 0.62) * blade * 1.5 + side * soft + vec3(1.0, 0.96, 0.92) * core + side * ray * 1.1;
	c += vec3(1.0, 0.9, 0.85) * exp(-abs(p.y) * 60.0) * exp(-abs(p.x) * 4.5) * 0.35 * power;      // vệt lóe ngang ống kính
	ALBEDO = c * fade * (0.50 + 0.38 * power) * smoothstep(1.0, 0.72, r);
}
