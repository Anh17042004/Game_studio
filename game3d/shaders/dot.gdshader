shader_type spatial;
// Hạt khói / tia sáng tròn mềm, luôn quay về camera.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float soft = 1.0;
void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
}
void fragment() {
	float d = length(UV * 2.0 - 1.0);
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * pow(clamp(1.0 - d, 0.0, 1.0), soft);
}
