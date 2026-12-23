shader_type spatial;
// Lửa, khói, bụi, bọt nước, lá: mỗi hạt là một tấm quay về camera, mép bị vân nhiễu ăn mòn dần nên không tròn vo.
// INSTANCE_CUSTOM = (hạt giống, tuổi 0..1, loại, góc xoay). Loại: 0 lửa, 1 khói bụi, 2 nước, 3 lá, 4 tàn lửa.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying flat vec4 k;
varying vec4 col;
void vertex() {
	k = INSTANCE_CUSTOM;
	col = COLOR;
	float s = length(MODEL_MATRIX[0].xyz);
	float a = k.w + (k.z > 2.5 && k.z < 3.5 ? k.y * 9.0 : k.y * (k.x - 0.5) * 2.0);
	mat2 r = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	VERTEX.xy = r * VERTEX.xy;
	if (k.z > 2.5 && k.z < 3.5) VERTEX.x *= 0.25 + 0.75 * abs(sin(k.y * 14.0 + k.x * 6.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	vec2 q = UV * 0.42 + vec2(k.x * 7.3, k.x * 3.1);
	float n = texture(noise, q + vec2(0.0, k.y * 0.22)).r * 0.65 + texture(noise, q * 2.3 - vec2(0.0, k.y * 0.35)).r * 0.35;
	float age = k.y;
	if (k.z < 0.5) {
		float m = 1.05 - d + (n - 0.5) * 1.7 - age * 1.25;
		float w = smoothstep(0.0, 0.42, m);
		float hot = clamp(m * 1.15 * (1.0 - age * 0.45), 0.0, 1.0);
		vec3 c = mix(vec3(0.42, 0.035, 0.0), vec3(1.0, 0.27, 0.025), smoothstep(0.05, 0.42, hot));
		c = mix(c, vec3(1.0, 0.72, 0.28), smoothstep(0.38, 0.80, hot));
		ALBEDO = c * w * col.a * 0.95;
		ALPHA = w * col.a * 0.50;
	} else if (k.z < 1.5) {
		float m = 1.0 - d + (n - 0.5) * 1.3 - age * 0.35;
		float w = smoothstep(0.0, 1.0, m) * (1.0 - age) * smoothstep(0.0, 0.08, age) * col.a;
		float lit = 0.85 + 0.5 * clamp(-p.y * 0.6 + (n - 0.5) * 1.6, -0.6, 1.0);
		ALBEDO = col.rgb * lit * w;
		ALPHA = w;
	} else if (k.z < 2.5) {
		float m = 0.95 - d + (n - 0.5) * 1.7 - age * 0.55;
		float w = smoothstep(0.0, 0.70, m) * (1.0 - age * age) * col.a;
		ALBEDO = mix(col.rgb, vec3(0.92, 0.97, 1.0), smoothstep(0.35, 0.9, m)) * w;
		ALPHA = w * 0.85;
	} else if (k.z < 3.5) {
		float w = step(abs(p.x), 0.42 * (1.0 - p.y * p.y)) * (1.0 - smoothstep(0.75, 1.0, age)) * col.a;
		float vein = 1.0 - 0.35 * smoothstep(0.06, 0.0, abs(p.x));
		ALBEDO = col.rgb * vein * (0.7 + 0.5 * n) * w;
		ALPHA = w;
	} else {
		float w = pow(clamp(1.0 - d, 0.0, 1.0), 2.2) * (1.0 - age * age) * col.a;
		ALBEDO = (col.rgb + vec3(0.5) * pow(w, 3.0)) * w * 1.8;
		ALPHA = 0.0;
	}
}
