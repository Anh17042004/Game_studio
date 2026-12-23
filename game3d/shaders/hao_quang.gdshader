shader_type spatial;
// Vầng hào quang sau lưng pháp tướng: tia sáng, vành cánh sen, vành chữ.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.78, 0.38);
instance uniform float fade = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x);
	float petal = 0.60 + 0.055 * abs(cos(a * 12.0 + TIME * 0.25));
	float petal2 = 0.47 + 0.05 * abs(cos(a * 12.0 + 1.57 - TIME * 0.25));
	float v = smoothstep(0.008, 0.002, abs(r - petal)) + 0.7 * smoothstep(0.010, 0.003, abs(r - petal2)) + 0.8 * smoothstep(0.007, 0.002, abs(r - 0.40));
	float cell = (a + TIME * 0.12) / TAU * 72.0, id = floor(cell);
	v += step(0.70, r) * step(r, 0.745) * step(abs(fract(cell) - 0.5), 0.26) * step(0.3, fract(sin(id * 41.3) * 713.1 + floor((r - 0.70) * 110.0) * 0.41)) * 0.8;
	float ray = pow(0.5 + 0.5 * sin(a * 24.0 + sin(a * 7.0 + TIME * 0.6) * 1.5), 5.0);
	v += ray * smoothstep(1.0, 0.62, r) * smoothstep(0.40, 0.66, r) * 0.40;
	v += smoothstep(0.75, 0.0, r) * 0.12;
	ALBEDO = tint * v * fade * step(r, 1.0) * 0.85;
}
