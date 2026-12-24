shader_type spatial;
// Mặt biển mây: gợn khối chậm, mặt đón nắng ấm, lõm thì xanh xám, càng xa càng tan vào chân trời.
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 lit : source_color = vec3(1.0, 0.92, 0.80);
uniform vec3 mid : source_color = vec3(0.68, 0.755, 0.84);
uniform vec3 deep : source_color = vec3(0.40, 0.51, 0.66);
uniform vec3 haze : source_color = vec3(0.84, 0.83, 0.80);
uniform vec3 sun = vec3(0.5, 0.6, 0.6);
uniform float dim = 1.0;
varying vec3 wp;
float bank(vec2 p) {
	float a = texture(noise, p + TIME * 0.0009).r, b = texture(noise, p * 2.3 - TIME * 0.0012).r, c = texture(noise, p * 5.9 + TIME * 0.0016).r;
	b = 1.0 - abs(b - 0.5) * 1.7;           // múi tròn
	return a * 0.50 + b * 0.32 + c * 0.18;
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = textureLod(noise, wp.xz * 0.0042 + TIME * 0.0009, 0.0).r;
	VERTEX.y += (h - 0.5) * 9.0;
	wp.y += (h - 0.5) * 9.0;
}
void fragment() {
	vec2 p = wp.xz * 0.0042;
	float n = bank(p), k = bank(p + normalize(sun.xz) * 0.013);
	float slope = (n - k) * 3.4;
	vec3 c = mix(deep, mid, smoothstep(0.30, 0.62, n));
	c = mix(c, lit, smoothstep(-0.15, 0.70, slope + (n - 0.46) * 1.9));
	float far = distance(wp, INV_VIEW_MATRIX[3].xyz);
	ALBEDO = mix(c, haze, 1.0 - exp(-far * 0.0040)) * dim * 1.05;
}
