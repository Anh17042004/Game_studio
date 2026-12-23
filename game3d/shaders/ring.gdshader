shader_type spatial;
// Vòng sóng khí lan trên đất.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.75, 0.35);
instance uniform float age = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x);
	float R = 0.25 + 0.7 * age;
	float w = mix(0.16, 0.03, age);
	float n = 0.7 + 0.3 * sin(a * 9.0 + age * 5.0) * sin(a * 5.0 - 1.0);
	float ring = smoothstep(w, 0.0, abs(r - R)) * n;
	float core = smoothstep(0.55, 0.0, r) * (1.0 - age) * 0.28;
	ALBEDO = tint * (ring + core) * pow(1.0 - age, 1.5) * 1.8;
}
