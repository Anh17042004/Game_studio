shader_type spatial;
// Tam Muội Chân Hỏa: họng lửa phun, lõi trắng vàng, thân cam, viền tím lam. UV.y dọc theo luồng (0 ở miệng).
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float layer = 0.0;           // 0 vỏ ngoài, 1 lõi
instance uniform float fade = 1.0;
instance uniform float reach = 1.0;  // lửa đã vươn tới đâu
void vertex() {
	float v = UV.y;
	float w = textureLod(noise, vec2(UV.x * 2.0, v * 0.5 - TIME * 1.5), 0.0).r - 0.5;
	VERTEX.xy *= 1.0 + w * 0.55 * v;
}
void fragment() {
	float v = UV.y;
	float a = texture(noise, vec2(UV.x * 2.0 + v * 0.35, v * 0.55 - TIME * 1.7)).r;
	float b = texture(noise, vec2(UV.x * 5.0 - v * 0.5, v * 1.3 - TIME * 2.6)).r;
	float n = a * 0.6 + b * 0.4;
	float k = smoothstep(0.24 + 0.36 * v, 0.56 + 0.30 * v, n + 0.14 * (1.0 - v));
	k *= smoothstep(reach, reach - 0.22, v) * smoothstep(1.0, 0.72, v) * fade;
	float ndv = abs(dot(NORMAL, VIEW));
	k *= smoothstep(0.0, 0.18, ndv);
	vec3 hot = mix(vec3(1.0, 0.36, 0.05), vec3(1.0, 0.88, 0.58), smoothstep(0.45, 1.0, k * (1.20 - 0.8 * v) + layer * 0.12));
	vec3 rim = mix(vec3(0.40, 0.14, 1.0), vec3(0.85, 0.08, 0.04), smoothstep(0.10, 0.45, k));
	vec3 c = mix(rim, hot, smoothstep(0.22, 0.62, k));
	ALBEDO = c * k * (0.80 - 0.10 * layer);
	ALPHA = k * 0.45;
}
