shader_type spatial;
// Trời quang sau cổng: tâm sáng trắng vàng, tia nắng tỏa, mây mỏng ngũ sắc.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float glow = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x);
	float ray = texture(noise, vec2(a * 0.42, TIME * 0.02)).r * 0.6 + texture(noise, vec2(a * 1.3 + 0.4, -TIME * 0.03)).r * 0.4;
	ray = smoothstep(0.42, 0.72, ray) * smoothstep(1.0, 0.15, r);
	float core = exp(-r * r * 46.0), soft = exp(-r * r * 3.2) * smoothstep(1.0, 0.7, r);
	float cl = texture(noise, p * 0.7 + vec2(TIME * 0.01, 0.0)).r;
	vec3 c = vec3(1.0, 0.72, 0.34) * soft * 0.30 * (0.6 + 0.8 * cl) + vec3(1.0, 0.92, 0.74) * core * (0.25 + 0.42 * min(glow, 1.3)) + vec3(1.0, 0.80, 0.46) * ray * (0.22 + 0.40 * min(glow, 1.3));
	ALBEDO = c * fade;
}
