shader_type spatial;
// Bức tường hư không đuổi theo khi Tiểu Thế Giới sụp: nền tối có sao, mép vỡ rực sáng, từng mảng đất trời bong ra trôi vào trong.
render_mode unshaded, shadows_disabled, cull_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xy;
	float a = texture(noise, p * 0.018 + TIME * 0.01).r, b = texture(noise, p * 0.06 - TIME * 0.02).r;
	vec3 c = mix(vec3(0.012, 0.010, 0.045), vec3(0.20, 0.07, 0.34), smoothstep(0.40, 0.72, a * 0.6 + b * 0.4));
	c += vec3(0.8, 0.85, 1.0) * smoothstep(0.80, 0.90, texture(noise, p * 0.55).r) * 0.9;
	float k = texture(cells, p * 0.020 + b * 0.02).r;
	c += vec3(1.0, 0.62, 0.90) * smoothstep(0.030, 0.0, k) * (0.6 + 0.4 * sin(TIME * 6.0 + p.x));
	c += vec3(1.0, 0.80, 0.55) * smoothstep(3.5, 0.0, wp.y - 1.0 - b * 5.0) * 0.55;
	ALBEDO = c;
}
