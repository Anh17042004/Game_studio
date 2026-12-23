shader_type spatial;
// Cuộn tranh sơn thủy trải ngang trời: giấy cũ, núi mực nhiều lớp, biên gấm.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float open = 1.0;
instance uniform float fade = 1.0;
float ridge(float x, float k) { return texture(noise, vec2(x * k, k * 0.37)).r; }
void vertex() { VERTEX.z += sin(VERTEX.x * 0.7 + TIME * 1.6) * 0.35; VERTEX.y += sin(VERTEX.x * 0.45 - TIME * 1.1) * 0.25; }
void fragment() {
	float x = UV.x, y = 1.0 - UV.y;
	if (abs(x - 0.5) * 2.0 > open) discard;
	float n = texture(noise, UV * vec2(5.0, 1.2)).r;
	vec3 c = vec3(0.86, 0.78, 0.60) * (0.86 + 0.25 * n);
	for (int i = 0; i < 3; i++) {
		float k = float(i);
		float top = 0.70 - k * 0.17 + (ridge(x + k * 0.31, 1.1 + k * 0.8) - 0.5) * 0.85;
		float in_m = smoothstep(top + 0.01, top - 0.01, y);
		float body = smoothstep(top - 0.45, top, y);
		c = mix(c, mix(vec3(0.80, 0.74, 0.60), vec3(0.10, 0.13, 0.15), body * (0.45 + 0.27 * k) * (0.7 + 0.7 * texture(noise, UV * vec2(14.0, 4.0)).r)), in_m);
	}
	float sun = length((vec2(x, y) - vec2(0.72, 0.80)) * vec2(4.3, 1.0));
	c = mix(c, vec3(0.72, 0.12, 0.07), smoothstep(0.085, 0.075, sun));
	float b = max(step(0.90, y), step(y, 0.10));
	float weave = 0.5 + 0.5 * sin(x * 260.0) * sin(y * 120.0);
	c = mix(c, mix(vec3(0.08, 0.16, 0.24), vec3(0.62, 0.46, 0.18), smoothstep(0.55, 0.8, weave)), b);
	float edge = smoothstep(open - 0.03, open, abs(x - 0.5) * 2.0);
	c += vec3(1.0, 0.72, 0.30) * edge * step(open, 0.995) * 1.2;
	ALBEDO = c; ALPHA = fade;
}
