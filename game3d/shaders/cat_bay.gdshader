shader_type spatial;
// Phi Sa Tẩu Thạch: lốc cát nằm, thớ cát chạy xiết quanh trục, mép xé thành sợi.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float turn = 0.0;
void fragment() {
	vec2 u = vec2(UV.x * 2.0 + turn, UV.y);
	float a = texture(noise, vec2(u.x + u.y * 0.7 + TIME * 0.9, u.y * 0.8)).r;
	float b = texture(noise, vec2(u.x * 3.0 + u.y * 1.4 + TIME * 1.7, u.y * 2.6)).r;
	float n = a * 0.55 + b * 0.45;
	float k = smoothstep(0.34, 0.56, n) * smoothstep(0.0, 0.18, UV.y) * smoothstep(1.0, 0.70, UV.y);
	float ndv = abs(dot(NORMAL, VIEW));
	ALBEDO = mix(vec3(0.42, 0.29, 0.15), vec3(0.95, 0.78, 0.48), smoothstep(0.30, 0.75, b));
	ALPHA = k * 0.90 * smoothstep(0.02, 0.35, ndv) * fade;
}
