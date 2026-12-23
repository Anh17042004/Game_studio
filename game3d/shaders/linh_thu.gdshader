shader_type spatial;
// Linh thú bằng khí tụ: có sáng tối theo mặt trời, viền sáng, hoa văn riêng. kind 0 trơn, 1 vằn hổ, 2 mai rùa.
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform float kind = 0.0;
uniform vec3 dark : source_color = vec3(0.05, 0.08, 0.12);
uniform vec3 light : source_color = vec3(0.8, 0.9, 1.0);
uniform vec3 rim : source_color = vec3(0.6, 0.85, 1.0);
instance uniform float fade = 1.0;
varying vec3 lp;
varying vec3 wn;
void vertex() { lp = VERTEX; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	float n = texture(noise, lp.yz * 0.55 + lp.x * 0.3).r;
	float lit = 0.38 + 0.62 * clamp(dot(wn, normalize(vec3(0.55, 0.70, 0.45))) * 0.6 + 0.4, 0.0, 1.0);
	float m = 0.75 + 0.5 * (n - 0.5);
	if (kind > 1.5) {
		float e = texture(cells, vec2(atan(lp.x, lp.z) / TAU * 2.0, length(lp.xz) * 0.16)).r;
		m = smoothstep(0.05, 0.30, e) * (0.55 + 0.6 * n);
	} else if (kind > 0.5) {
		float w = sin(lp.z * 13.0 + (n - 0.5) * 3.2 + abs(lp.x) * 5.0);
		m = mix(1.0, 0.0, smoothstep(0.35, 0.65, w) * smoothstep(0.95, 1.20, lp.y + n * 0.25)) * (0.85 + 0.3 * n);
	}
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	vec3 c = mix(dark, light, clamp(m, 0.0, 1.0)) * lit + rim * f * 0.85;
	float a = smoothstep(0.0, 0.35, fade - n * (1.0 - fade));
	if (a < 0.02) discard;
	c += rim * smoothstep(0.30, 0.0, fade - n * 0.8) * 0.8;
	ALBEDO = c * a; ALPHA = a * 0.95;
}
