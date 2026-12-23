shader_type spatial;
// Lưỡi kiếm khí trăng khuyết lớn: mép trước nóng trắng, bụng xé thành sợi.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform vec3 tint = vec3(1.0, 0.8, 0.4);
instance uniform float fade = 1.0;
void fragment() {
	float x = (UV.x - 0.10) / 0.80, y = (UV.y - 0.45) / 0.52;
	float ends = smoothstep(0.0, 0.18, x) * smoothstep(1.0, 0.82, x);
	float th = texture(noise, vec2(x * 0.7, y * 1.6 - TIME * 0.8)).r;
	float rim = smoothstep(0.80, 0.97, y), body = pow(clamp(y, 0.0, 1.0), 1.6);
	ALBEDO = (tint * body * (0.45 + 0.9 * smoothstep(0.35, 0.7, th)) + vec3(1.0, 0.98, 0.94) * rim * 1.1) * ends * fade;
}
