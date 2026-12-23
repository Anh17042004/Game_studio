shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform sampler2D rock : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grass : source_color, filter_linear_mipmap, repeat_enable;
varying vec3 wp;
varying vec3 wn;
void vertex() { wp = VERTEX; wn = NORMAL; }
void fragment() {
	vec2 uv = mix(wp.zy, wp.xy, step(abs(wn.x), abs(wn.z))) * vec2(0.20, 0.11);
	vec3 r = texture(rock, uv).rgb * 0.6 + texture(rock, uv * 3.7).rgb * 0.5;
	r = mix(vec3(dot(r, vec3(0.33))), r, 0.35);
	vec3 g = texture(grass, wp.xz * 0.30).rgb * vec3(0.62, 0.85, 0.55);
	float k = smoothstep(0.18, 0.5, wn.y + (r.g - 0.2) * 0.9);
	ALBEDO = mix(r * vec3(0.72, 0.84, 0.92), g * 0.75, k * 0.85) * (0.55 + 0.09 * wp.y);
	ROUGHNESS = 1.0;
}
