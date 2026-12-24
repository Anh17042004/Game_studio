shader_type spatial;
// Thân trúc: xanh ngọc ngả vàng, đốt có viền phấn trắng, dưới đốt sẫm lại. UV: quanh thân, mét dọc thân. COLOR.r: mỗi thân một sắc.
render_mode specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 young : source_color = vec3(0.30, 0.44, 0.17);
uniform vec3 old : source_color = vec3(0.50, 0.47, 0.19);
uniform float hide = 0.0;
varying float up;
varying float tint;
void vertex() { up = VERTEX.y; tint = COLOR.r; }
void fragment() {
	if (hide > 0.0 && -VERTEX.z < 16.5) discard;
	float a = texture(noise, vec2(UV.x * 0.6 + tint, up * 0.06)).r;
	float d = fract(up * (1.9 + tint * 0.5));
	vec3 c = mix(young, old, smoothstep(0.35, 0.75, a * 0.6 + tint * 0.5));
	c *= 0.70 + 0.30 * smoothstep(0.0, 0.7, d);
	c = mix(c, vec3(0.70, 0.74, 0.58), smoothstep(0.90, 0.95, d) * 0.65);
	c *= 1.0 - 0.6 * smoothstep(0.045, 0.0, d);
	ALBEDO = c * mix(0.62, 1.0, smoothstep(-0.2, 3.0, up));
	ROUGHNESS = 1.0;
}
void light() {
	float l = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(smoothstep(-0.4, 0.9, l), smoothstep(0.0, 0.25, l), 0.45) * ATTENUATION;
}
