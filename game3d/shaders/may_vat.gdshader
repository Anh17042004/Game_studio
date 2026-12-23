shader_type spatial;
// Dải mây bão mềm trôi ngang, mép tan, sáng lên khi có chớp.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float fade = 0.0;
uniform float flash = 0.0;
uniform vec3 low = vec3(0.085, 0.115, 0.125);
uniform vec3 high = vec3(0.34, 0.42, 0.42);
uniform vec3 shine = vec3(0.45, 0.62, 0.58);
varying vec2 at;
void vertex() { at = MODEL_MATRIX[3].xy * 0.137 + MODEL_MATRIX[3].z * 0.071; }
float cloud(vec2 p) {
	float s = 0.0, a = 0.5;
	for (int i = 0; i < 4; i++) {
		s += a * texture(noise, p + vec2(TIME * 0.012 * float(i + 1), 0.0)).r;
		p = p * 2.03 + vec2(0.37, 0.61); a *= 0.5;
	}
	return s / 0.94;
}
void fragment() {
	vec2 u = (UV - 0.5) * 2.0, p = UV * vec2(0.34, 0.15) + at;
	float n = cloud(p), m = cloud(p + vec2(0.010, -0.022));
	float edge = 1.0 - smoothstep(0.15, 1.0, length(u * vec2(1.0, 0.95)));
	float a = smoothstep(0.42, 0.80, n * 0.62 + edge * 0.52) * edge;
	vec3 c = mix(low, high, smoothstep(0.36, 0.66, n));
	c += shine * clamp((n - m) * 5.0, 0.0, 1.0) * 0.6 + vec3(0.30, 0.42, 0.50) * flash * n;
	ALBEDO = c;
	ALPHA = a * fade * 0.80;
}
