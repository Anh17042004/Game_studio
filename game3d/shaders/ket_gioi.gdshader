shader_type spatial;
// Kết giới và linh thạch: viền sáng theo góc nhìn, vân trận chạy chậm. solid 1 là khối đặc phát sáng.
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.8, 0.4);
uniform float solid = 0.0;
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float w = texture(cells, UV * vec2(1.6, 0.8) + vec2(TIME * 0.02, 0.0)).r;
	float net = smoothstep(0.075, 0.0, w);
	float n = texture(noise, UV * vec2(1.0, 0.7) - vec2(0.0, TIME * 0.05)).r;
	vec3 c = mix(tint, vec3(1.0, 0.97, 0.88), clamp(f * 0.6 + net * 0.4 + solid * (0.35 + 0.4 * n), 0.0, 1.0));
	ALBEDO = mix(c, tint * (0.55 + 0.6 * NORMAL.y + 0.5 * f) + 0.35 * net * tint, solid);
	ALPHA = mix(clamp(f * 0.95 + net * (0.30 + 0.45 * n) + 0.10, 0.0, 0.9), 1.0, solid);
}
