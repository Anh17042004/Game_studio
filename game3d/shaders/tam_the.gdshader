shader_type spatial;
// Thân quá khứ (tranh cũ ố vàng, nét mực, tan thành tro giấy) và thân tương lai (sao trời kết thành, viền trắng xanh).
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float kind = 0.0;
instance uniform float fade = 1.0;
varying vec3 lp;
varying vec3 wn;
void vertex() {
	lp = VERTEX; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	VERTEX += vec3(sin(TIME * 2.0 + VERTEX.y * 3.0), 0.0, cos(TIME * 1.7 + VERTEX.y * 2.0)) * 0.012 * COLOR.r;
}
void fragment() {
	vec3 t = texture(tex, UV).rgb;
	float l = dot(t, vec3(0.30, 0.55, 0.15));
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float n = texture(noise, lp.xy * 0.8 + vec2(0.0, -TIME * 0.10)).r;
	float lit = 0.55 + 0.45 * clamp(dot(wn, normalize(vec3(0.55, 0.60, 0.55))), 0.0, 1.0);
	vec3 c;
	if (kind < 0.5) {
		float ink = smoothstep(0.05, 0.62, l + (texture(noise, lp.xy * 3.0).r - 0.5) * 0.16);
		c = mix(vec3(0.07, 0.045, 0.03), vec3(0.86, 0.70, 0.46), ink) * lit;
		c *= 1.0 - 0.75 * smoothstep(0.45, 0.8, f);
		c += vec3(1.0, 0.52, 0.18) * smoothstep(0.014, 0.0, abs(n - 0.60)) * 0.5;
	} else {
		vec2 g = lp.xy * 26.0 + lp.z * 9.0; vec2 id = floor(g);
		float rr = fract(sin(dot(id, vec2(12.98, 78.23))) * 43758.5);
		float star = step(0.90, rr) * smoothstep(0.35, 0.0, length(fract(g) - 0.5)) * (0.5 + 0.5 * sin(TIME * 5.0 + rr * 90.0));
		c = mix(vec3(0.05, 0.10, 0.30), vec3(0.78, 0.90, 1.0), smoothstep(0.03, 0.70, l)) * lit;
		c += vec3(0.55, 0.80, 1.0) * f * 1.1 + vec3(1.0, 0.95, 0.8) * star * (1.0 - smoothstep(0.3, 0.7, l)) * 1.2;
	}
	float low = smoothstep(0.0, 0.30, lp.y + (n - 0.5) * 0.25);
	float a = low * smoothstep(0.0, 0.25, fade - n * (1.0 - fade));
	if (a < 0.02) discard;
	c += (kind < 0.5 ? vec3(1.0, 0.45, 0.12) : vec3(0.5, 0.8, 1.0)) * smoothstep(0.25, 0.02, fade - n * (1.0 - fade)) * step(fade, 0.99);
	ALBEDO = c * a;
	ALPHA = a * 0.97;
}
