shader_type spatial;
// Thái cực hai màu in trên đất: nửa ngọc nửa lửa, xoay chậm, viền cháy sáng rồi nguội dần.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float age = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p) / 0.96;
	float t = (1.0 - exp(-age * 5.0)) * 5.0 + age * 1.5;
	p = mat2(vec2(cos(t), sin(t)), vec2(-sin(t), cos(t))) * p / 0.96;
	float n = texture(noise, UV * 2.3 + age * 0.15).r;
	float n2 = texture(noise, UV * 7.0 - age * 0.10).r;
	// ranh giới chữ S
	float up = length(p - vec2(0.0, 0.5)), dn = length(p + vec2(0.0, 0.5));
	float d = up < 0.5 ? up - 0.5 : (dn < 0.5 ? 0.5 - dn : -p.x);
	float jade = smoothstep(0.012, -0.012, d);
	float eye_up = smoothstep(0.13, 0.11, up), eye_dn = smoothstep(0.13, 0.11, dn);
	jade = mix(jade, 0.0, eye_up);
	jade = mix(jade, 1.0, eye_dn);
	vec3 cool = vec3(0.10, 0.85, 0.72), hot = vec3(1.0, 0.36, 0.07);
	vec3 c = mix(hot, cool, jade);
	float line = exp(-abs(d) * 34.0) + exp(-abs(up - 0.12) * 60.0) + exp(-abs(dn - 0.12) * 60.0);
	float rim = exp(-abs(r - 0.965) * 60.0) + 0.6 * exp(-abs(r - 0.89) * 90.0);
	float crack = smoothstep(0.10, 0.0, abs(n - 0.5)) * smoothstep(0.35, 0.7, n2);
	float on = smoothstep(0.0, 0.03, age) * (1.0 - smoothstep(0.55, 1.0, age + (n - 0.5) * 0.3));
	float fill = (0.10 + 0.55 * crack + 0.25 * smoothstep(0.45, 0.8, n)) * smoothstep(1.0, 0.94, r);
	float g = (fill + (line + rim) * (0.7 + 0.6 * n2) * smoothstep(1.02, 0.98, r)) * on;
	ALBEDO = c * g * mix(1.5, 0.8, smoothstep(0.0, 0.3, age)) + vec3(1.0, 0.9, 0.7) * line * on * 0.35 * smoothstep(1.0, 0.95, r) * (1.0 - age);
	ALPHA = clamp(on * smoothstep(1.0, 0.95, r) * 0.45 + g * 0.3, 0.0, 0.85);
}
