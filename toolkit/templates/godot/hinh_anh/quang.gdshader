shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
// Quầng sáng rẻ tiền thay cho glow hậu kỳ.
uniform vec3 mau : source_color = vec3(1.0, 0.6, 0.25);
uniform float manh = 0.35;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float r = clamp(1.0 - length(UV - 0.5) * 2.0, 0.0, 1.0);
	ALBEDO = mau * manh;
	ALPHA = r * r * (0.92 + 0.08 * sin(TIME * 9.0));
}
