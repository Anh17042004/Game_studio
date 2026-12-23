shader_type spatial;
// Đuôi sáng kéo sau phi kiếm. UV.x: 0 ở kiếm, 1 ở cuối đuôi.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.74, 0.34);
instance uniform float fade = 1.0;
void fragment() {
	float y = abs(UV.y * 2.0 - 1.0);
	float w = mix(1.0, 0.25, UV.x);
	float core = smoothstep(0.16 * w, 0.0, y), glow = pow(clamp(1.0 - y / w, 0.0, 1.0), 2.0);
	float a = pow(1.0 - UV.x, 1.7) * smoothstep(0.0, 0.05, UV.x) * fade;
	ALBEDO = (tint * glow * 1.0 + vec3(1.0, 0.95, 0.85) * core * 0.8) * a;
}
