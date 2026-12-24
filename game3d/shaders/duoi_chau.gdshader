shader_type spatial;
// Đuôi nước của Định Hải Thần Châu. UV.y ngang vệt; bề rộng thu nhỏ dần về đuôi.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
instance uniform float fade = 1.0;
void fragment() {
	float y = abs(UV.y * 2.0 - 1.0);
	ALBEDO = (vec3(0.16, 0.50, 1.0) * pow(1.0 - y, 1.4) * 0.8 + vec3(0.8, 0.95, 1.0) * smoothstep(0.30, 0.0, y) * 0.45) * fade;
}
