shader_type spatial;
// Dấu bàn chân in sáng trên đất, quanh nó một gợn mảnh. UV.y: gót ở 0, mũi ở 1.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
instance uniform float age = 0.0;
instance uniform float cold = 0.0;
float egg(vec2 p, vec2 c, vec2 s) { return length((p - c) / s) - 1.0; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = min(egg(p, vec2(0.03, 0.17), vec2(0.150, 0.250)), egg(p, vec2(0.0, -0.27), vec2(0.110, 0.140)));
	d = min(d, max(abs(p.x) / 0.085 - 1.0, abs(p.y + 0.08) / 0.16 - 1.0));
	float sole = smoothstep(0.12, -0.10, d), rim = smoothstep(0.35, 0.0, abs(d));
	float r = length(p);
	float ring = smoothstep(0.030, 0.0, abs(r - 0.30 - 0.62 * sqrt(age))) * 0.55;
	vec3 t = mix(vec3(1.0, 0.76, 0.36), vec3(0.45, 0.82, 1.0), cold);
	ALBEDO = (t * (sole * 0.75 + ring) + vec3(1.0, 0.97, 0.9) * rim * 0.55) * pow(1.0 - age, 1.1) * smoothstep(1.0, 0.9, r);
}
