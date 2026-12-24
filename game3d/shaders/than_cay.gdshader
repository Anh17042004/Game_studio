shader_type spatial;
// Thân cây vẽ tay: thớ vỏ dọc mềm, sáng ấm tối lạnh, rêu ở gốc. UV: quanh thân, dọc thân.
render_mode specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 warm : source_color = vec3(0.40, 0.295, 0.215);
uniform vec3 cool : source_color = vec3(0.17, 0.135, 0.13);
uniform float hide = 0.0;              // thân cây sát ống kính thì mờ đi
void fragment() {
	if (hide > 0.0 && -VERTEX.z < 16.5) discard;
	float a = texture(noise, vec2(UV.x * 0.42 + UV.y * 0.03, UV.y * 0.05)).r, b = texture(noise, vec2(UV.x * 1.3, UV.y * 0.13)).r;
	vec3 c = mix(cool, warm, 0.30 + 0.55 * smoothstep(0.30, 0.68, a * 0.6 + b * 0.4));
	c = mix(c, vec3(0.56, 0.44, 0.33), smoothstep(0.58, 0.76, b) * 0.16);
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
void light() {
	float l = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(smoothstep(-0.4, 0.9, l), smoothstep(0.0, 0.25, l), 0.45) * ATTENUATION;
}
