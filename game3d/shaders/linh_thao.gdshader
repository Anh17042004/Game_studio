shader_type spatial;
// Linh thảo: ảnh vẽ, r sáng tối, g chỗ phát sáng. COLOR.r độ cao, g ngẫu nhiên, b loài (0 dương xỉ, 0.5 hoa chuông, 1 hoa sao).
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D tex : filter_linear_mipmap, repeat_disable;
varying float own;
varying float beat;
void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float wave = textureLod(noise, root.xz * 0.011 + vec2(TIME * 0.045, TIME * 0.021), 0.0).r;
	float s = (wave - 0.42) * 1.3 + 0.12 * sin(TIME * 2.2 + root.x * 1.9 + COLOR.g * 6.0);
	VERTEX.xz += vec2(s, s * 0.5) * 0.15 * COLOR.r * COLOR.r;
	VERTEX.y *= smoothstep(52.0, 38.0, distance(root, INV_VIEW_MATRIX[3].xyz));
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	own = fract(root.x * 3.7 + root.z * 1.9);
	beat = 0.72 + 0.28 * sin(TIME * 1.1 + root.x * 0.35 + root.z * 0.27);      // ánh sáng thở, lan như sóng qua luống
}
void fragment() {
	vec4 t = texture(tex, UV);
	float hot = smoothstep(0.35, 0.8, t.g);
	vec3 leaf = mix(vec3(0.115, 0.235, 0.180), vec3(0.32, 0.47, 0.24), smoothstep(0.45, 1.0, t.r)) * (0.8 + 0.4 * own);
	vec3 a = vec3(0.32, 0.80, 0.52), b = mix(vec3(0.16, 0.50, 0.95), vec3(0.46, 0.36, 0.95), step(0.6, own)), c = vec3(1.0, 0.60, 0.26);
	vec3 tip = COLOR.b < 0.25 ? a : (COLOR.b < 0.75 ? b : c);
	tip = mix(tip * vec3(0.84, 0.74, 0.80), mix(tip, vec3(1.0), COLOR.b > 0.75 ? 0.22 : 0.40), smoothstep(0.62, 1.0, t.r));
	ALBEDO = mix(leaf, tip * 0.72, hot);
	EMISSION = tip * hot * beat * (COLOR.b < 0.25 ? 0.28 : (COLOR.b < 0.75 ? 0.62 : 0.42));
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.38;
	ROUGHNESS = 1.0;
}
