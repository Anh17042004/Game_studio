shader_type spatial;
// Lòng cổng trời: biển mây vàng rực sau cánh cửa, tâm sáng trắng.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float glow = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p * vec2(1.0, 0.8)), a = atan(p.y, p.x);
	float n = texture(noise, p * 0.45 + vec2(TIME * 0.03, -TIME * 0.05)).r * 0.65 + texture(noise, p * 1.3 - vec2(TIME * 0.05, 0.0)).r * 0.35;
	float ray = smoothstep(0.42, 0.75, texture(noise, vec2(a * 0.6, TIME * 0.05)).r);
	vec3 c = mix(vec3(0.94, 0.55, 0.20), vec3(1.0, 0.82, 0.50), smoothstep(0.20, 0.85, n)) * (1.02 - 0.22 * r);
	c += vec3(1.0, 0.94, 0.80) * exp(-r * r * 5.0) * (0.5 + 0.7 * glow) + vec3(1.0, 0.82, 0.5) * ray * 0.30 * exp(-r * 1.5);
	ALBEDO = c * (0.35 + 0.65 * min(glow, 1.2));
	ALPHA = fade * clamp(glow * 2.0, 0.0, 1.0);
}
