shader_type spatial;
// Gió xoáy cuốn bụi: những vệt mảnh chạy vòng, tan ở hai mép.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float fade = 0.0;
void fragment() {
	float n = texture(noise, vec2(UV.x * 1.0 + UV.y * 0.35, UV.y * 2.6 - TIME * 0.10)).r;
	float m = texture(noise, vec2(UV.x * 2.0 + UV.y * 0.6 + TIME * 0.05, UV.y * 6.0)).r;
	float line = smoothstep(0.52, 0.72, n * 0.6 + m * 0.4);
	float band = smoothstep(0.0, 0.25, UV.y) * smoothstep(1.0, 0.60, UV.y);
	ALBEDO = mix(vec3(0.42, 0.42, 0.42), vec3(0.80, 0.88, 0.96), line * m);
	ALPHA = line * band * fade * 0.42;
}
