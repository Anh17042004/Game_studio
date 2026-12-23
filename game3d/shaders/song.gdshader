shader_type spatial;
// Vòng sóng lớn lan ra, đầu sóng cuộn và sủi bọt. UV.y: 0 chân trong, 1 chân ngoài.
render_mode blend_mix, cull_disabled, depth_draw_always, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
void vertex() {
	float n = textureLod(noise, vec2(UV.x * 4.0, TIME * 0.35), 0.0).r - 0.5;
	VERTEX.y *= 1.0 + n * 0.65;
}
void fragment() {
	vec2 q = vec2(UV.x * 16.0, UV.y * 1.3 - TIME * 0.8);
	float n = texture(noise, q).r * 0.6 + texture(noise, q * 2.3 + 0.3).r * 0.4;
	float crest = smoothstep(0.30, 0.52, UV.y) * smoothstep(0.86, 0.60, UV.y);
	float foam = clamp(smoothstep(0.58, 0.78, n + crest * 0.24) + smoothstep(0.12, 0.0, 1.0 - UV.y) * 0.6, 0.0, 1.0);
	vec3 nn = FRONT_FACING ? NORMAL : -NORMAL;
	float f = pow(1.0 - clamp(dot(nn, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = mix(vec3(0.008, 0.085, 0.135), vec3(0.70, 0.86, 0.93), foam);
	EMISSION = vec3(0.01, 0.12, 0.19) * (0.4 + f) * (1.0 - foam);
	ROUGHNESS = mix(0.07, 0.6, foam);
	ALPHA = clamp(mix(0.72 + 0.25 * f, 0.96, foam) * smoothstep(0.0, 0.10, UV.y) * fade, 0.0, 1.0);
}
