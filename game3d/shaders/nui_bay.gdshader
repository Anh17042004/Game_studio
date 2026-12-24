shader_type spatial;
// Núi rời khỏi tranh: đá thật có trăng rọi, chân núi còn rỉ mực và ánh ngọc. hot 0..1 là lúc nung thành ấn.
render_mode unshaded, shadows_disabled, fog_disabled;
uniform sampler2D rock : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grass : source_color, filter_linear_mipmap, repeat_enable;
instance uniform float hot = 0.0;
varying vec3 wp;
varying vec3 wn;
varying vec3 gn;
void vertex() { wp = VERTEX; wn = NORMAL; gn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec2 uv = mix(wp.zy, wp.xy, step(abs(wn.x), abs(wn.z))) * vec2(0.20, 0.11);
	vec3 r = texture(rock, uv).rgb * 0.6 + texture(rock, uv * 3.7).rgb * 0.5;
	r = mix(vec3(dot(r, vec3(0.33))), r, 0.35);
	vec3 g = texture(grass, wp.xz * 0.30).rgb * vec3(0.55, 0.85, 0.60);
	float k = smoothstep(0.18, 0.5, wn.y + (r.g - 0.2) * 0.9);
	vec3 n = normalize(FRONT_FACING ? gn : -gn);
	vec3 c = mix(r * vec3(0.86, 0.98, 1.02), g * 0.9, k * 0.8);
	float lit = 0.40 + 1.15 * clamp(dot(n, normalize(vec3(0.45, 0.75, 0.30))), 0.0, 1.0) + 0.35 * clamp(n.y, 0.0, 1.0);
	float snow = smoothstep(4.9, 6.2, wp.y + r.g * 1.5) * smoothstep(0.1, 0.6, wn.y + 0.25);
	c = mix(c, vec3(0.74, 0.82, 0.86), snow * 0.8) * lit * 1.35;
	float f = pow(1.0 - clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0), 3.0);
	c += vec3(0.35, 0.85, 0.60) * (f * 0.35 + 0.55 * smoothstep(0.9, 0.0, wp.y));
	ALBEDO = mix(c, vec3(0.62, 1.0, 0.74) * (0.8 + c), hot);
}
