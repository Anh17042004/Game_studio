shader_type spatial;
// Tinh đồ: ba vòng sao xoay ngược chiều nhau, mỗi mức niệm sáng thêm một vòng. Treo ngang quanh tinh hạch.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D chart : repeat_disable, filter_linear_mipmap_anisotropic;
instance uniform float level = 0.0;     // 0..3
instance uniform float fade = 1.0;
instance uniform vec3 hue = vec3(0.46, 0.72, 1.0);
vec2 spin(vec2 p, float a) { return mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p * 0.5 + 0.5; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = texture(chart, spin(p, TIME * 0.40)).r * step(r, 0.33), b = texture(chart, spin(p, -TIME * 0.22)).g * step(r, 0.64) * step(0.32, r), c = texture(chart, spin(p, TIME * 0.12)).b * step(0.63, r) * step(r, 1.0);
	vec3 on = clamp(vec3(level, level - 1.0, level - 2.0), 0.0, 1.0);
	float v = a * mix(0.12, 1.0, on.x) + b * mix(0.08, 0.95, on.y) + c * mix(0.06, 0.90, on.z);
	ALBEDO = hue * v * fade * 1.05;
}
