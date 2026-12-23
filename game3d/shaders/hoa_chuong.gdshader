shader_type spatial;
// Bàn tay bằng lửa: lõi sáng, vân lửa cuộn ngược về sau, mép bị ăn mòn.
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
varying vec3 lp;
float fbm(vec3 q) {
	float t = TIME;
	return texture(noise, q.xy * 0.55 + vec2(0.0, -t * 0.75)).r * 0.5
		+ texture(noise, q.xz * 0.8 + vec2(t * 0.13, -t * 1.1)).r * 0.3
		+ texture(noise, q.yz * 1.5 + vec2(t * 0.2, -t * 1.6)).r * 0.2;
}
void vertex() {
	lp = VERTEX;
	float n = textureLod(noise, VERTEX.xy * 0.7 + vec2(0.0, -TIME * 1.1), 0.0).r - 0.5;
	VERTEX += NORMAL * n * 0.10 + vec3(0.0, 0.05, 0.14) * n * smoothstep(-0.2, 0.7, VERTEX.y);
}
void fragment() {
	float f = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float n = fbm(lp);
	float hot = clamp(f * 0.55 + (n - 0.42) * 2.3, 0.0, 1.0);
	float w = smoothstep(0.0, 0.25, f + (n - 0.5) * 0.9) * smoothstep(0.0, 0.35, fade - (1.0 - n) * (1.0 - fade));
	vec3 c = mix(vec3(0.30, 0.02, 0.0), vec3(1.0, 0.24, 0.02), smoothstep(0.0, 0.42, hot));
	c = mix(c, vec3(1.0, 0.72, 0.28), smoothstep(0.55, 1.0, hot));
	ALBEDO = c * w * 1.0;
	ALPHA = w * 0.80;
}
