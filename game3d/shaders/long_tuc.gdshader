shader_type spatial;
// Long tức: ống loe dọc theo +Z của khối gốc, VERTEX = (cos, sin, 0..1). Hai lớp dùng chung: core = 1 là lõi trắng.
render_mode blend_premul_alpha, depth_draw_never, cull_disabled, unshaded, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float len = 30.0;
uniform float wide = 4.0;
uniform float core = 0.0;
uniform float fade = 1.0;
uniform vec3 tint = vec3(0.20, 0.95, 0.72);
varying vec2 at;
void vertex() {
	float v = VERTEX.z;
	float a = atan(VERTEX.y, VERTEX.x);
	float r = mix(0.10, 1.0, pow(v, 0.72)) * wide * mix(1.0, 0.34, core);
	r *= 1.0 + 0.16 * sin(v * 17.0 - TIME * 23.0 + a * 2.0) * smoothstep(0.05, 0.5, v);
	vec2 sway = vec2(sin(v * 8.0 - TIME * 11.0), cos(v * 6.5 - TIME * 9.0)) * 0.10 * wide * v * v;
	at = vec2(a / TAU, v);
	NORMAL = normalize(vec3(VERTEX.xy, -0.12));
	VERTEX = vec3(VERTEX.xy * r + sway, v * len);
}
void fragment() {
	float ndv = abs(dot(normalize(NORMAL), VIEW));
	float z = at.y * len;
	float n = texture(noise, vec2(at.x * 2.0 + z * 0.012, z * 0.045 - TIME * 1.9)).r;
	float m = texture(noise, vec2(at.x * 4.0 - z * 0.020, z * 0.11 - TIME * 3.4)).r;
	float fire = smoothstep(0.30, 0.78, n * 0.62 + m * 0.50 + 0.22 * core - 0.26 * at.y);
	float body = pow(ndv, mix(1.7, 1.0, core)) * fire * smoothstep(1.0, 0.70, at.y) * smoothstep(0.0, 0.03, at.y);
	vec3 c = mix(tint * 0.75, vec3(0.80, 1.0, 0.90), clamp(core * 0.7 + pow(fire, 3.0) * 0.35, 0.0, 1.0));
	body *= fade;
	ALBEDO = c * body * mix(0.80, 1.5, core);
	ALPHA = body * mix(0.62, 0.10, core);
}
