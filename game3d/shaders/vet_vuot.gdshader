shader_type spatial;
// Trảo khí: lõi trắng bạc sắc như lưỡi dao, viền xanh băng tan về phía sau. UV.x: 0 cũ, 1 mới; UV.y ngang vệt.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
instance uniform float fade = 1.0;
void fragment() {
	float y = UV.y * 2.0 - 1.0, k = pow(UV.x, 1.2) * fade;
	float core = smoothstep(0.20, 0.03, abs(y + 0.35)), soft = pow(clamp(1.0 - abs(y + 0.35) / (y > -0.35 ? 1.35 : 0.65), 0.0, 1.0), 2.2);
	ALBEDO = (vec3(1.0, 1.0, 1.0) * core * 1.3 + vec3(0.42, 0.78, 1.0) * soft * 0.95) * k;
	ALPHA = (core * 0.9 + soft * 0.25) * k;
}
