shader_type spatial;
// Cá khí âm dương: dải khói mực đen hoặc trắng, mép tơi. UV.x dọc dải tính bằng mét.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float lite = 0.0;
instance uniform float fade = 1.0;
void fragment() {
	float y = UV.y * 2.0 - 1.0;
	float n = texture(noise, vec2(UV.x * 0.07 + TIME * 0.35, UV.y * 0.5 + lite * 0.4)).r, f = texture(noise, vec2(UV.x * 0.05 + TIME * 0.6, UV.y * 2.2)).r;
	float a = smoothstep(1.0, 0.25, abs(y) + (n - 0.5) * 0.9) * (0.55 + 0.6 * f) * fade;
	a = clamp(a, 0.0, 1.0);
	vec3 c = mix(mix(vec3(0.01, 0.012, 0.03), vec3(0.16, 0.20, 0.36), smoothstep(0.55, 0.8, f)), mix(vec3(0.72, 0.84, 0.95), vec3(1.0), f), lite);
	float rim = smoothstep(0.25, 0.7, a) * smoothstep(1.0, 0.7, a);
	ALBEDO = c * a + vec3(1.0, 0.80, 0.42) * rim * 0.22 * fade;
	ALPHA = a * 0.92;
}
