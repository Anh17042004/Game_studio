shader_type spatial;
// Bỉ ngạn hoa: ảnh vẽ, r sáng tối, g dọc theo cánh. COLOR.r độ cao, g ngẫu nhiên.
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D tex : filter_linear_mipmap, repeat_disable;
varying float own;
void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float wave = textureLod(noise, root.xz * 0.011 + vec2(TIME * 0.045, TIME * 0.021), 0.0).r;
	float s = (wave - 0.42) * 1.5 + 0.12 * sin(TIME * 2.6 + root.x * 1.9 + COLOR.g * 6.0);
	VERTEX.xz += vec2(s, s * 0.5) * 0.16 * COLOR.r * COLOR.r;
	float far = distance(root, INV_VIEW_MATRIX[3].xyz);
	VERTEX.y *= smoothstep(52.0, 38.0, far);
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	own = fract(root.x * 3.7 + root.z * 1.9);
}
void fragment() {
	vec4 t = texture(tex, UV);
	float bloom = step(UV.y, 0.345);
	vec3 red = mix(vec3(0.34, 0.008, 0.020), vec3(0.88, 0.060, 0.045), smoothstep(0.55, 1.0, t.r));
	red = mix(red, vec3(1.0, 0.34, 0.22), t.g * 0.55);
	ALBEDO = mix(vec3(0.10, 0.13, 0.055), red * (0.8 + 0.35 * own), bloom);
	EMISSION = ALBEDO * bloom * 0.20;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.36;
	ROUGHNESS = 1.0;
}
