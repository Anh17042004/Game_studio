shader_type spatial;
// Hắc động. kind 0: cầu đen viền tím; 1: đĩa xoáy sáng; 2: mặt đất U Minh; 3: quỷ thủ.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float kind = 0.0;
instance uniform float fade = 1.0;
varying vec3 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	if (kind < 0.5) {
		float f = 1.0 - abs(dot(NORMAL, VIEW));
		float rim = pow(f, 5.0);
		ALBEDO = (vec3(0.62, 0.28, 1.0) * rim * 1.3 + vec3(1.0, 0.9, 1.0) * pow(f, 14.0)) * fade;
		ALPHA = fade;
	} else if (kind < 1.5) {
		vec2 p = UV * 2.0 - 1.0;
		float r = length(p), a = atan(p.y, p.x) / TAU;
		float n = texture(noise, vec2(a * 3.0 + 0.7 / (r + 0.1) + TIME * 0.9, r * 1.6 - TIME * 0.25)).r * 0.65 + texture(noise, vec2(a * 7.0 + 1.6 / (r + 0.1) + TIME * 1.7, r * 3.0)).r * 0.35;
		float in_r = smoothstep(0.30, 0.42, r), body = in_r * smoothstep(1.0, 0.45, r + (n - 0.5) * 0.5);
		vec3 c = mix(vec3(0.20, 0.03, 0.42), vec3(0.62, 0.22, 1.0), smoothstep(0.35, 0.65, n));
		c = mix(c, vec3(1.0, 0.86, 1.0), smoothstep(0.62, 0.36, r) * smoothstep(0.42, 0.70, n));
		float w = body * smoothstep(0.30, 0.55, n) * fade;
		ALBEDO = c * w * 1.25;
		ALPHA = w * 0.75;
	} else if (kind < 2.5) {
		vec2 p = UV * 2.0 - 1.0;
		float r = length(p), a = atan(p.y, p.x) / TAU;
		float n = texture(noise, vec2(a * 2.0 + r * 1.3 + TIME * 0.18, r * 0.9 + TIME * 0.22)).r;
		float m = smoothstep(1.0, 0.62, r + (n - 0.5) * 0.45);
		float vein = smoothstep(0.030, 0.0, abs(n - 0.5)) + 0.3 * smoothstep(0.10, 0.0, abs(n - 0.5));
		ALBEDO = (vec3(0.02, 0.0, 0.04) + vec3(0.52, 0.16, 0.95) * vein * 0.8) * m * fade;
		ALPHA = m * 0.90 * fade;
	} else {
		float f = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.7);
		float n = texture(noise, lp.xy * 1.1 + vec2(0.0, -TIME * 0.35)).r;
		float w = smoothstep(-1.5, -0.7, lp.y + (n - 0.5) * 0.6) * fade;
		ALBEDO = (vec3(0.025, 0.01, 0.045) + vec3(0.55, 0.20, 1.0) * (f * 1.15 + smoothstep(0.02, 0.0, abs(n - 0.52)) * 0.12)) * w;
		ALPHA = w * 0.92;
	}
}
