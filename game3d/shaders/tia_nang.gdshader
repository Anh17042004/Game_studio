shader_type spatial;
// Tia nắng lọt qua tán lá: tấm dài xoay quanh trục của nó để luôn thấy bề mặt. NORMAL: trục tia; UV: ngang, dọc; UV2.x: nửa bề rộng.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint = vec3(1.0, 0.86, 0.52);
uniform float dim = 1.0;
void vertex() {
	vec3 side = normalize(cross(NORMAL, INV_VIEW_MATRIX[3].xyz - VERTEX));
	VERTEX += side * (UV.x * 2.0 - 1.0) * UV2.x * mix(0.65, 1.25, UV.y);
}
void fragment() {
	float x = UV.x * 2.0 - 1.0;
	float n = texture(noise, vec2(UV.x * 0.30 + COLOR.r * 3.0 + TIME * 0.008, UV.y * 0.03 + TIME * 0.01)).r;
	float v = pow(max(1.0 - x * x, 0.0), 1.5) * smoothstep(0.38, 0.66, n) * smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.55, UV.y);
	ALBEDO = tint * v * 0.30 * dim * smoothstep(3.0, 12.0, -VERTEX.z);
}
