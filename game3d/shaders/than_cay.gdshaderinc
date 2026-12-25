// Thân cây vẽ tay: thớ vỏ dọc mềm, sáng ấm tối lạnh, rêu ở gốc. UV: quanh thân, dọc thân.
render_mode specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D vo : repeat_enable, filter_linear_mipmap_anisotropic;      // vỏ cây vẽ tay, chỉ lấy đậm nhạt
uniform vec3 warm : source_color = vec3(0.46, 0.365, 0.290);
uniform vec3 cool : source_color = vec3(0.28, 0.235, 0.240);
void fragment() {
#ifdef AN
	if (-VERTEX.z < 16.5) discard;
#endif
	float b = texture(noise, UV * vec2(0.13, 0.19)).r, e = texture(noise, UV * vec2(0.34, 0.27) + 0.6).r;
#ifdef VE
	float k = texture(vo, UV).r;               // vỏ vẽ sẵn theo đúng thân: giữ nguyên nét, gỗ chết thì trắng ngà
	vec3 c = mix(cool * 0.45, warm * 0.95, smoothstep(0.10, 0.42, k));
	c = mix(c, vec3(0.70, 0.61, 0.50), smoothstep(0.50, 0.68, k) * 0.85);
#else
	vec2 u = UV + vec2((b - 0.5) * 0.38 + (e - 0.5) * 0.12, (e - 0.5) * 0.16);      // thớ vỏ uốn lượn, không kẻ sọc đều
	float k = mix(texture(vo, u).g, texture(vo, u * vec2(0.55, 0.8) + 0.37).g, smoothstep(0.42, 0.60, e));
	vec3 c = mix(cool * 0.62, warm, smoothstep(0.10, 0.36, k) * (0.72 + 0.28 * smoothstep(0.35, 0.65, b)));
	c = mix(c, vec3(0.62, 0.52, 0.42), smoothstep(0.35, 0.47, k) * 0.45);
#endif
	c = mix(c, c * vec3(0.80, 0.90, 1.04), smoothstep(0.56, 0.42, b) * 0.55);
	c *= mix(0.42, 1.08, COLOR.r);
	float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	c = mix(c, vec3(0.335, 0.400, 0.215) * (0.75 + 0.7 * k), smoothstep(0.50, 0.66, e * 0.55 + b * 0.45 + up * 0.30 + (0.5 - COLOR.r) * 0.10) * 0.72);      // rêu bám mặt trên và gốc
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
void light() {
	float l = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(smoothstep(-0.4, 0.9, l), smoothstep(0.0, 0.25, l), 0.45) * ATTENUATION;
}
