shader_type spatial;
// Cột sáng: thớ sáng chạy dọc, mép tan mềm, đầu trên mờ dần.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.80, 0.42);
uniform float speed = 1.4;
uniform float low = 0.0;             // phần chân cột nhạt đi để thấy người đứng bên trong
instance uniform float fade = 1.0;
void fragment() {
	float side = pow(abs(dot(NORMAL, VIEW)), 1.8);
	float n = texture(noise, vec2(UV.x * 3.0, UV.y * 0.35 + TIME * speed)).r * 0.6 + texture(noise, vec2(UV.x * 7.0 + 0.3, UV.y * 0.6 + TIME * speed * 1.7)).r * 0.4;
	float v = side * (0.12 + 1.1 * smoothstep(0.35, 0.75, n)) * smoothstep(1.0, 0.75, UV.y);
	ALBEDO = (tint * v + vec3(1.0, 0.97, 0.9) * pow(side, 5.0) * 0.35 * smoothstep(1.0, 0.8, UV.y)) * fade * mix(0.12, 1.0, smoothstep(low * 0.35 - 0.001, low, UV.y));
}
