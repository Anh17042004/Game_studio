shader_type spatial;
// Cột lửa xoáy: lưỡi lửa cuộn lên, chân đặc, ngọn tan thành sợi.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float fade = 0.0;
uniform vec3 tint = vec3(1.0);
instance uniform float turn = 0.0;
void fragment() {
	vec2 u = vec2(UV.x * 2.0 + turn, UV.y);
	float a = texture(noise, vec2(u.x + u.y * 0.55 - TIME * 0.16, u.y * 0.85 - TIME * 0.85)).r;
	float b = texture(noise, vec2(u.x * 2.0 - u.y * 0.8 + TIME * 0.10, u.y * 1.9 - TIME * 1.35)).r;
	float n = a * 0.62 + b * 0.38, v = UV.y;
	float k = smoothstep(0.30 + 0.42 * v, 0.62 + 0.30 * v, n + 0.10 * (1.0 - v)) * smoothstep(1.0, 0.55, v);
	float ndv = abs(dot(NORMAL, VIEW));
	k *= smoothstep(0.02, 0.45, ndv) * fade;
	vec3 c = mix(vec3(0.42, 0.018, 0.008), vec3(1.0, 0.26, 0.03), smoothstep(0.05, 0.45, k));
	c = mix(c, vec3(1.0, 0.74, 0.30), smoothstep(0.50, 0.95, k * (1.15 - 0.5 * v)));
	ALBEDO = c * tint * k * 0.95;
	ALPHA = k * 0.55;
}
