shader_type spatial;
// Mây xoáy mở ra trên trời, tâm rực linh quang.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.72, 0.34);
uniform float flash = 0.0;
instance uniform float fade = 1.0;
void fragment() {
	float r = 1.0 - UV.y;                 // 1 ở rìa, 0 ở tâm
	vec2 q = vec2(UV.x * 2.0 + r * 0.9 - TIME * 0.10, r * 0.8 + TIME * 0.05);
	float n = texture(noise, q).r * 0.6 + texture(noise, q * vec2(2.0, 2.4) + 0.3).r * 0.4;
	float a = smoothstep(0.0, 0.45, (1.0 - r) * 1.5 + (n - 0.5) * 1.5) * smoothstep(0.0, 0.35, fade - r * (1.0 - fade));
	a *= smoothstep(0.22, 0.62, n + 0.10 + (1.0 - r) * 0.25);
	vec3 c = mix(vec3(0.20, 0.21, 0.25), vec3(0.50, 0.50, 0.53), smoothstep(0.30, 0.85, n));
	float core = pow(1.0 - r, 2.2);
	c = mix(c, tint * 1.25, core * 0.75) + tint * smoothstep(0.62, 0.78, n) * 0.35 * (1.0 - r);
	c += vec3(0.50, 0.64, 1.0) * flash * (0.30 + 0.9 * smoothstep(0.35, 0.75, n));
	ALBEDO = c * a;
	ALPHA = a * 0.92;
}
