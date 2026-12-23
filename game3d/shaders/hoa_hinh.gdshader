shader_type spatial;
// Vòi rồng nước lúc Côn hóa Bằng: dải nước và lôi quang xoắn quanh ống, hai đầu tan dần. burst: độ rực lúc nổ.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float fade = 0.0;
uniform float burst = 0.0;
instance uniform float turn = 0.0;
void fragment() {
	vec2 u = vec2(UV.x * 2.0 + turn, UV.y);
	float a = texture(noise, vec2(u.x + u.y * 0.9 - TIME * 0.45, u.y * 0.55 - TIME * 0.60 + turn)).r;
	float b = texture(noise, vec2(u.x * 2.0 + u.y * 1.9 - TIME * 0.80, u.y * 0.9 - TIME * 0.9)).r;
	float n = a * 0.6 + b * 0.4;
	float ends = smoothstep(0.0, 0.22, UV.y) * smoothstep(1.0, 0.70, UV.y);
	float k = smoothstep(0.42, 0.68, n + 0.10 * burst) * ends;
	float vein = smoothstep(0.030, 0.0, abs(a - 0.52)) * ends * burst;
	float ndv = abs(dot(NORMAL, VIEW));
	k *= smoothstep(0.02, 0.50, ndv) * fade;
	vec3 c = mix(vec3(0.015, 0.10, 0.22), vec3(0.10, 0.50, 0.80), smoothstep(0.1, 0.7, k));
	c = mix(c, vec3(0.80, 0.96, 1.0), smoothstep(0.66, 0.92, n) * k);
	ALBEDO = c * k * (0.75 + 0.9 * burst) + vec3(0.65, 0.92, 1.0) * vein * fade * 1.4;
	ALPHA = k * 0.62;
}
