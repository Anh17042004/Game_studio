shader_type spatial;
// Co sập không gian: các vành và tia lao vào tâm, lóe một chớp rồi tắt hẳn. age 0..1, chớp ở 0.55.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(0.60, 0.50, 1.0);
instance uniform float age = 0.0;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x) / TAU;
	float k = clamp(age / 0.55, 0.0, 1.0), q = clamp((age - 0.50) / 0.50, 0.0, 1.0);
	float c = 0.0;
	for (int i = 0; i < 3; i++) {
		float R = (1.0 - k * k) * (0.95 - 0.24 * float(i));
		c += smoothstep(0.05, 0.0, abs(r - R)) * (0.9 - 0.2 * float(i));
	}
	float n = texture(noise, vec2(a * 6.0, r * 0.35 + age * 1.6)).r;
	float ray = smoothstep(0.56, 0.74, n) * smoothstep(1.0, 0.5, r) * smoothstep(0.02, 0.2, r);
	float inward = (c + ray * 1.1) * k * step(age, 0.56);
	float flash = exp(-r * r * mix(9.0, 160.0, q)) * (1.0 - q) * step(0.50, age) * 1.9;
	float slit = exp(-abs(p.y) * 60.0) * exp(-abs(p.x) * 2.4) * (1.0 - q) * step(0.50, age) * 1.5;
	ALBEDO = (tint * inward + mix(tint, vec3(1.0), 0.75) * (flash + slit)) * smoothstep(1.0, 0.85, r);
}
