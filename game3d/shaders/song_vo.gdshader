shader_type spatial;
// Sóng xung kích bung trên mặt phẳng của cõi vừa vỡ: vành sắc, tia khí xé ra ngoài, lõi trắng tắt nhanh.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform vec3 tint = vec3(1.0);
instance uniform float age = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x) / 6.28318;
	float grow = 0.22 + 0.72 * (1.0 - pow(1.0 - age, 2.6));
	float n = texture(noise, vec2(a * 2.0, 0.2)).r, m = texture(noise, vec2(a * 13.0, 0.7 - age * 0.3)).r;
	float d = r - grow - (n - 0.5) * 0.022;
	float w = mix(0.060, 0.020, age) * (0.55 + 0.9 * n);
	float ring = smoothstep(w, 0.0, abs(d));
	float wake = smoothstep(-0.34, 0.0, d) * step(d, 0.0) * smoothstep(0.35, 0.75, m) * 0.75;
	float ray = smoothstep(0.62, 0.85, m) * smoothstep(0.22, 0.0, d) * step(0.0, d) * 0.8;
	float core = exp(-r * r * 40.0) * exp(-age * 9.0) * 1.6;
	ALBEDO = (tint * (ring * 0.95 + wake * 0.7 + ray * 0.6) + vec3(1.0, 0.96, 0.88) * (ring * 0.22 + core * 0.7)) * pow(1.0 - age, 2.0) * smoothstep(1.0, 0.92, r);
}
