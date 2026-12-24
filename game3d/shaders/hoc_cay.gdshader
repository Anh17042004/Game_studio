shader_type spatial;
// Hốc sáng giữa gốc Thần Thụ: linh khí vàng ngọc cuộn sâu bên trong. UV 0..1.
render_mode unshaded, shadows_disabled, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 p = (UV * 2.0 - 1.0);
	float r = length(p * vec2(1.0, 0.92));
	float n = texture(noise, vec2(atan(p.y, p.x) * 0.32, r * 0.35 - TIME * 0.05)).r, m = texture(noise, p * 0.4 + vec2(0.0, -TIME * 0.06)).r;
	float k = r + (n - 0.5) * 0.35;
	vec3 c = mix(vec3(1.0, 0.95, 0.70), vec3(1.0, 0.70, 0.24), smoothstep(0.0, 0.45, k));
	c = mix(c, vec3(0.16, 0.10, 0.03), smoothstep(0.38, 0.85, k));
	c += vec3(0.9, 0.8, 0.4) * smoothstep(0.56, 0.72, m) * smoothstep(0.8, 0.2, r) * 0.5;
	ALBEDO = c;
	if (k > 0.98) discard;
}
