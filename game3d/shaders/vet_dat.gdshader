shader_type spatial;
// Dấu vết trên mặt đất. kind 0: đất nứt có ánh nóng trong khe; kind 1: vệt cháy sém còn than hồng.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform float kind = 0.0;
instance uniform float age = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float n = texture(noise, UV * 1.4).r;
	float out_t = 1.0 - smoothstep(0.65, 1.0, age);
	if (kind < 0.5) {
		float reach = smoothstep(0.0, 0.05, age);
		vec2 q = UV * 1.05 + (n - 0.5) * 0.06;
		float c = texture(cells, q).r;
		float w = mix(0.11, 0.015, clamp(r / max(reach, 0.01), 0.0, 1.0));
		float crack = smoothstep(w, w * 0.35, c) * smoothstep(reach, reach * 0.75, r + (n - 0.5) * 0.35);
		float glow = crack * exp(-age * 13.0);
		float dust = smoothstep(1.0, 0.2, r + (n - 0.5) * 0.5) * 0.20;
		ALBEDO = (vec3(1.0, 0.48, 0.12) * glow * 1.3 + vec3(0.03, 0.025, 0.02) * crack + vec3(0.30, 0.24, 0.16) * dust) * out_t;
		ALPHA = clamp(crack * 0.72 + dust, 0.0, 1.0) * out_t;
	} else {
		float m = smoothstep(1.0, 0.25, r + (n - 0.5) * 0.9);
		float e = smoothstep(0.58, 0.72, texture(noise, UV * 3.7).r) * m * exp(-age * 4.0);
		ALBEDO = (vec3(0.018, 0.014, 0.012) * m + vec3(1.0, 0.26, 0.03) * e * 1.4) * out_t;
		ALPHA = m * 0.62 * out_t;
	}
}
