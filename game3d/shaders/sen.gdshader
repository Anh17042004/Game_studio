shader_type spatial;
// Sen ngọc: cánh trong, gốc trắng vàng, ngọn hồng, tự ánh sáng nhẹ. COLOR.r gốc tới ngọn, g lớp cánh.
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
void fragment() {
	vec3 c = mix(vec3(1.0, 0.93, 0.72), vec3(0.94, 0.42, 0.60), smoothstep(0.15, 1.0, COLOR.r));
	ALBEDO = c * 0.8;
	EMISSION = c * (0.34 + 0.30 * COLOR.g);
	ROUGHNESS = 0.5;
	SPECULAR = 0.2;
}
