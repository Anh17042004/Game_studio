shader_type spatial;
// Linh tuyền: nước trong xanh ngọc, vân sáng đáy nước, bờ sáng, sóng lăn tăn soi tán lá và trời. COLOR.r: sâu 0..1.
render_mode unshaded, shadows_disabled, cull_back;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform float dim = 1.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 g = wp.xz;
	float a = texture(noise, g * 0.11 + vec2(TIME * 0.020, 0.0)).r, b = texture(noise, g * 0.27 - vec2(0.0, TIME * 0.032)).r;
	vec2 w = vec2(a, b) - 0.5;
	float ca = smoothstep(0.10, 0.0, texture(cells, g * 0.13 + w * 0.10 + TIME * 0.006).r);
	vec3 c = mix(vec3(0.16, 0.50, 0.44), vec3(0.012, 0.15, 0.19), smoothstep(0.0, 0.9, COLOR.r + (a - 0.5) * 0.3));
	c += vec3(0.20, 0.75, 0.62) * ca * (0.45 - 0.25 * COLOR.r);
	vec3 n = normalize((VIEW_MATRIX * vec4(w.x * 0.5, 1.0, w.y * 0.5, 0.0)).xyz);
	float f = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.0);
	c = mix(c, mix(vec3(0.10, 0.24, 0.17), vec3(0.70, 0.80, 0.66), smoothstep(0.42, 0.62, texture(noise, g * vec2(0.05, 0.02) + w * 0.35).r)), f * 0.75);
	c += vec3(0.75, 1.0, 0.85) * smoothstep(0.16, 0.02, COLOR.r + (b - 0.5) * 0.12) * 0.35;
	c += vec3(1.0, 0.95, 0.75) * smoothstep(0.70, 0.78, b * 0.6 + a * 0.4) * 0.5;
	ALBEDO = c * dim;
}
