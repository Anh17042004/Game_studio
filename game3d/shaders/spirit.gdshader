shader_type spatial;
// Khí công: khối trong suốt, viền sáng, vân khí chảy. Dùng cho bàn tay chưởng ấn và kiếm khí.
render_mode blend_add, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.72, 0.28);
uniform float power = 1.6;
instance uniform float fade = 1.0;
varying vec3 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float flow = 0.5 + 0.5 * sin(lp.y * 16.0 - TIME * 14.0 + sin(lp.x * 11.0 + TIME * 5.0) * 1.6);
	float a = (0.16 + f * 1.1 + flow * 0.16) * fade;
	ALBEDO = mix(tint, vec3(1.0, 0.97, 0.9), f * 0.45) * power * a;
}
