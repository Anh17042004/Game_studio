shader_type spatial;
// Dải sáng mảnh: lõi trắng, viền màu, tia chạy dọc theo dải.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.76, 0.34);
uniform float flow = 6.0;
instance uniform float fade = 1.0;
void fragment() {
	float c = 1.0 - abs(UV.y * 2.0 - 1.0);
	float n = texture(noise, vec2(UV.x * 0.10 - TIME * flow * 0.10, UV.y * 0.4)).r;
	float v = pow(c, 3.0) * 1.3 + c * c * smoothstep(0.42, 0.75, n) * 0.9;
	ALBEDO = (tint * v + vec3(1.0, 0.97, 0.90) * pow(c, 9.0) * 0.8) * fade;
}
