shader_type spatial;
// Tàn lửa bay lên từ hồ máu, tự chạy theo thời gian. COLOR.rg ngẫu nhiên.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
varying float glow;
void vertex() {
	float k = fract(TIME * (0.045 + 0.05 * COLOR.g) + COLOR.r);
	vec3 p = VERTEX + vec3(sin(TIME * 0.7 + COLOR.r * 40.0) * 1.3 * k, k * (7.0 + 9.0 * COLOR.g), cos(TIME * 0.6 + COLOR.g * 40.0) * 1.3 * k);
	float s = (0.030 + 0.045 * COLOR.r) * (1.0 - 0.6 * k);
	p += (INV_VIEW_MATRIX[0].xyz * UV.x + INV_VIEW_MATRIX[1].xyz * UV.y) * s;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz;
	glow = smoothstep(0.0, 0.08, k) * smoothstep(1.0, 0.55, k) * (0.6 + 0.4 * sin(TIME * 7.0 + COLOR.r * 60.0));
}
void fragment() { ALBEDO = vec3(1.0, 0.30, 0.09) * glow * smoothstep(1.0, 0.2, length(UV)) * 1.3; }
