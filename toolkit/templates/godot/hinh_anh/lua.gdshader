shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Ngọn lửa hoạt hình: ba lớp màu mép gọn, lưỡi lửa bị xé khi lên cao.
global uniform sampler2D van : repeat_enable, filter_linear_mipmap;
uniform float lech = 0.0;
float bac(float x, float moc, float mem) { return smoothstep(moc - mem, moc + mem, x); }
void vertex() {
	mat4 mv = VIEW_MATRIX * mat4(vec4(normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), 0.0) * length(MODEL_MATRIX[0].xyz),
		vec4(0.0, 1.0, 0.0, 0.0) * length(MODEL_MATRIX[1].xyz), vec4(normalize(vec3(INV_VIEW_MATRIX[2].x, 0.0, INV_VIEW_MATRIX[2].z)), 0.0), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = mv;
}
void fragment() {
	float x = UV.x * 2.0 - 1.0;
	float y = 1.0 - UV.y;
	float t = TIME * 0.85 + lech;
	x += (texture(van, vec2(lech * 0.37, y * 0.32 - t * 0.55)).r - 0.5) * 1.15 * y;
	float n = texture(van, vec2(x * 0.24 + lech, y * 0.34 - t * 0.75)).r;
	float rong = 1.45 * pow(y + 0.03, 0.42) * pow(max(1.0 - y, 0.0), 0.95);
	float d = 1.0 - abs(x) / max(rong, 0.001) - max(0.62 - n, 0.0) * 3.4 * y - smoothstep(0.80, 1.0, y) * 0.8;
	vec3 c = mix(vec3(0.93, 0.23, 0.06), vec3(1.0, 0.55, 0.10), bac(d, 0.26, 0.03));
	c = mix(c, vec3(1.0, 0.86, 0.30), bac(d - y * 0.35, 0.40, 0.03));
	c = mix(c, vec3(1.0, 0.98, 0.78), bac(d - y * 0.9, 0.58, 0.03));
	ALBEDO = c;
	ALPHA = bac(d, 0.05, 0.03) * smoothstep(0.0, 0.05, y);
}
