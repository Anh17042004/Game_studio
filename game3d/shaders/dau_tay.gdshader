shader_type spatial;
// Dấu bàn tay lún trên đất: lòng tối, mép còn nóng sáng rồi nguội dần.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D print_tex : filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float age = 0.0;
void fragment() {
	float n = texture(noise, UV * 2.5).r;
	float m = texture(print_tex, UV + (n - 0.5) * 0.02).r;
	float inside = smoothstep(0.45, 0.60, m);
	float edge = smoothstep(0.10, 0.45, m) * smoothstep(0.85, 0.5, m);
	float left = 1.0 - smoothstep(0.7, 1.0, age);
	float glow = exp(-age * 6.0);
	ALBEDO = (vec3(0.05, 0.04, 0.03) * inside + vec3(1.0, 0.58, 0.18) * (edge * 1.3 + inside * 0.35 * n) * glow) * left;
	ALPHA = (inside * (0.48 + 0.4 * n) + edge * 0.45) * left;
}
