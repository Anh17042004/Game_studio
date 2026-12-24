shader_type spatial;
// Mắt Chúc Long: mỗi con mắt là một mặt trời, tròng dọc cháy trắng, tia nắng xòe. Luôn quay về máy quay.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p), a = atan(p.x, p.y) / TAU;
	float ray = texture(noise, vec2(a * 4.0, TIME * 0.05)).r * 0.6 + texture(noise, vec2(a * 11.0, 0.5 - TIME * 0.08)).r * 0.4;
	float slit = exp(-pow(p.x * 30.0, 2.0) - pow(p.y * 5.5, 2.0)) * 1.8;
	float core = exp(-r * r * 60.0) * 1.3, halo = exp(-r * 5.0) * 0.55;
	float rays = smoothstep(0.46, 0.80, ray) * exp(-r * 3.2) * 0.9;
	ALBEDO = (vec3(1.0, 0.97, 0.86) * (core + slit) + vec3(1.0, 0.58, 0.18) * (halo + rays)) * smoothstep(1.0, 0.7, r);
}
