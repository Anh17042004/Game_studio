shader_type spatial;
// Linh khí quấn dưới chân và quanh linh mạch: nhiều sợi khí chạy vòng, đậm nhạt theo nhiễu, mép tan mềm.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float well = 0.0;            // 1: linh mạch, có tâm sáng và vân nước
instance uniform vec3 tint = vec3(0.3, 0.6, 1.0);
instance uniform float fade = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x) / TAU;
	float n = texture(noise, vec2(a * 2.0 + r * 0.9 - TIME * 0.10, r * 0.55 - TIME * 0.05)).r;
	float m = texture(noise, vec2(a * 4.0 - r * 1.3 - TIME * 0.17, r * 0.9 + 0.4)).r;
	float band = smoothstep(0.42, 0.74, r + (n - 0.5) * 0.22) * smoothstep(1.0, 0.80, r + (m - 0.5) * 0.12);
	float wisp = smoothstep(0.44, 0.70, n * 0.6 + m * 0.4);
	float g = band * (0.10 + 1.15 * wisp);
	if (well > 0.5) {
		float wave = smoothstep(0.06, 0.0, abs(fract(r * 3.0 - TIME * 0.22) - 0.5) - 0.02) * smoothstep(1.0, 0.3, r);
		g = band * (0.20 + 0.9 * wisp) + wave * 0.22 + 0.55 * exp(-r * r * 9.0) * (0.6 + 0.6 * n);
	}
	ALBEDO = (tint * g * 0.95 + vec3(1.0) * pow(g, 4.0) * 0.05) * fade;
}
