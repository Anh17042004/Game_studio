shader_type spatial;
// Khối phát sáng: tia sét, sợi tơ, lõi sao. Giữa trắng, rìa mang màu.
render_mode blend_add, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(0.7, 0.5, 1.0);
uniform float power = 1.0;
instance uniform float fade = 1.0;
void fragment() {
	float c = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	ALBEDO = (tint * (0.25 + 0.9 * c) + vec3(1.0) * pow(c, 3.0) * 0.8) * fade * power;
}
