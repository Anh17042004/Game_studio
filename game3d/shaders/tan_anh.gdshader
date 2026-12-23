shader_type spatial;
// Tàn ảnh khi co đất: bóng người trong suốt, viền sáng, vàng ở đầu đường và ngả lam ở cuối đường, tan theo vệt ngang.
render_mode blend_premul_alpha, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform vec3 sway = vec3(0.0);
instance uniform float fade = 1.0;
instance uniform float cold = 0.0;
varying vec3 lp;
void vertex() { lp = VERTEX; VERTEX += sway * COLOR.r * 0.06; }
void fragment() {
	float l = dot(texture(tex, UV).rgb, vec3(0.30, 0.55, 0.15));
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.7);
	float n = texture(noise, vec2(lp.y * 3.2, lp.x * 0.25 + TIME * 0.6)).r;
	float a = smoothstep(0.0, 0.30, fade - n * (1.0 - fade));
	vec3 t = mix(vec3(1.0, 0.72, 0.30), vec3(0.42, 0.80, 1.0), cold);
	ALBEDO = (t * (0.22 + 0.50 * l + f * 0.60) + vec3(1.0) * pow(f, 3.0) * 0.25) * a;
	ALPHA = a * (0.42 + 0.30 * l);
}
