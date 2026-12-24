shader_type spatial;
// Sương chân thác: vài tấm phẳng mềm quay theo máy quay, hơi nước dâng chậm. UV: ô vuông của tấm; UV2: nửa bề ngang và nửa bề cao (mét); COLOR.r: lệch nhịp.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(0.88, 0.93, 0.95);
uniform float dim = 1.0;
uniform float near = 0.0;             // lại gần hơn mức này thì tan dần, khỏi che mặt người chơi
uniform float thick = 0.90;
uniform vec4 veil = vec4(0.0);
void vertex() {
	vec3 across = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec2 q = UV * 2.0 - 1.0;
	VERTEX += across * q.x * UV2.x + vec3(0.0, -q.y * UV2.y, 0.0);
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float n = texture(noise, vec2(UV.x * 0.55 + COLOR.r, UV.y * 0.40 + TIME * 0.035)).r;
	float m = texture(noise, vec2(UV.x * 1.3 - COLOR.r, UV.y * 0.9 + TIME * 0.06)).r;
	float body = smoothstep(1.0, 0.10, length(q * vec2(1.0, 1.05)) + (n - 0.5) * 0.55);
	ALBEDO = tint * dim * (1.02 + 0.16 * m);
	ALBEDO = mix(ALBEDO, dot(ALBEDO, vec3(0.30, 0.55, 0.15)) * veil.rgb, veil.a);
	ALPHA = body * (0.45 + 0.75 * m) * thick * smoothstep(1.0, 0.86, max(abs(q.x), abs(q.y))) * (near > 0.0 ? smoothstep(near * 0.35, near * 1.6, -VERTEX.z) : 1.0);
}
