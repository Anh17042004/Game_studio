shader_type spatial;
// Như thien_the nhưng không ghi chiều sâu, làm quầng sáng nền sau lưng hình đấu chiêu mà không che mất thân hình.
// Thiên thể. kind 0: mặt trời sôi; 1: trăng máu; 2: quầng sáng (tấm phẳng).
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float kind = 0.0;
uniform vec3 tint : source_color = vec3(1.0, 0.55, 0.18);
instance uniform float fade = 1.0;
void fragment() {
	float mu = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	if (kind < 0.5) {
		float n = texture(noise, UV * vec2(3.0, 1.5) + vec2(TIME * 0.06, TIME * 0.03)).r;
		n = texture(noise, UV * vec2(5.0, 2.5) + n * 0.35 - vec2(0.0, TIME * 0.09)).r;
		vec3 c = mix(vec3(0.95, 0.20, 0.02), vec3(1.0, 0.70, 0.22), smoothstep(0.30, 0.55, n));
		c = mix(c, vec3(1.0, 0.97, 0.82), smoothstep(0.52, 0.75, n) * 0.8 + pow(mu, 3.0) * 0.45);
		ALBEDO = c * fade; ALPHA = fade;
	} else if (kind < 1.5) {
		float n = texture(noise, UV * vec2(2.0, 1.0)).r * 0.6 + texture(noise, UV * vec2(7.0, 3.5)).r * 0.4;
		vec3 c = mix(vec3(0.22, 0.01, 0.01), vec3(0.95, 0.16, 0.08), smoothstep(0.32, 0.66, n)) * (0.30 + 0.85 * mu);
		c += vec3(1.0, 0.25, 0.12) * pow(1.0 - mu, 4.0) * 0.8;
		ALBEDO = c * fade; ALPHA = fade;
	} else {
		vec2 p = UV * 2.0 - 1.0;
		float r = length(p), a = atan(p.y, p.x) / TAU;
		float n = texture(noise, vec2(a * 4.0 + TIME * 0.03, r * 0.35 - TIME * 0.12)).r;
		float v = pow(clamp(1.0 - r, 0.0, 1.0), 2.2) * (0.55 + 1.3 * smoothstep(0.35, 0.75, n));
		ALBEDO = tint * v * fade * 1.3; ALPHA = 0.0;
	}
}
