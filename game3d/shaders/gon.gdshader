shader_type spatial;
// Gợn sóng bẻ cong không gian: tấm quay về camera, lấy lại cảnh phía sau rồi đẩy lệch theo vành đang lan. age 0..1.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D scr : hint_screen_texture, filter_linear;
instance uniform float age = 0.0;
instance uniform float inward = 0.0;
void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float k = mix(sqrt(age), 1.0 - age * age, inward);
	float x = (r - k * 0.82) / 0.17;
	float wave = exp(-x * x), slope = -x * wave;
	float life = pow(1.0 - age, 0.7) * smoothstep(1.0, 0.85, r);
	vec2 dir = p / max(r, 0.001) * vec2(1.0, -1.0);
	vec3 c = textureLod(scr, SCREEN_UV + dir * slope * 0.055 * life, 0.0).rgb;
	c += vec3(0.50, 0.80, 1.0) * pow(wave, 6.0) * 0.30 * life;
	ALBEDO = c;
	ALPHA = clamp(wave * 1.6, 0.0, 1.0) * smoothstep(0.0, 0.25, life);
}
