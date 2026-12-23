shader_type spatial;
// Báo trước trên đất: bóng tối lớn dần và vòng phù văn khép lại. Vàng là của mình, đỏ là của địch.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
instance uniform float age = 0.0;
instance uniform vec3 hue = vec3(1.0, 0.72, 0.32);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x) / TAU + 0.5;
	float shade = smoothstep(1.0, 0.1, r) * 0.55 * smoothstep(0.0, 0.9, age);
	float ring = smoothstep(0.016, 0.005, abs(r - 0.96)) + 0.7 * smoothstep(0.010, 0.003, abs(r - 0.84));
	float cell = fract((a + age * 0.06) * 30.0), id = floor((a + age * 0.06) * 30.0);
	float rune = step(0.86, r) * step(r, 0.94) * step(abs(cell - 0.5), 0.30) * step(0.35, fract(sin(id * 57.3) * 913.1 + floor((r - 0.86) * 50.0) * 0.37));
	float close_in = smoothstep(0.03, 0.0, abs(r - mix(0.96, 0.05, age))) * 0.8;
	float g = (ring + rune * 0.8 + close_in) * smoothstep(0.0, 0.12, age) * step(r, 0.99);
	ALBEDO = hue * g * 0.9;
	ALPHA = clamp(shade + g * 0.35, 0.0, 0.9);
}
