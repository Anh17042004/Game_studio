shader_type spatial;
// Đom đóm và bụi linh khí lượn lờ, tự chạy theo thời gian. COLOR.rg ngẫu nhiên.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 one = vec3(0.55, 1.0, 0.45);
uniform vec3 two = vec3(1.0, 0.86, 0.42);
uniform float big = 1.0;
uniform float near = 0.0;               // sát máy quay hơn mức này thì tắt, khỏi lóa
varying float glow;
varying float kind;
void vertex() {
	float a = TIME * (0.25 + 0.3 * COLOR.g) + COLOR.r * 40.0;
	vec3 p = VERTEX + vec3(sin(a) * 1.6 + sin(a * 2.3) * 0.5, sin(a * 1.4 + 1.0) * 0.7, cos(a * 0.9) * 1.6);
	float s = (0.05 + 0.05 * COLOR.g) * big;
	p += (INV_VIEW_MATRIX[0].xyz * UV.x + INV_VIEW_MATRIX[1].xyz * UV.y) * s;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz;
	glow = pow(0.5 + 0.5 * sin(TIME * (1.0 + COLOR.r) + COLOR.g * 60.0), 2.0);
	if (near > 0.0) glow *= smoothstep(near * 0.5, near * 1.5, distance(p, INV_VIEW_MATRIX[3].xyz));
	kind = COLOR.r;
}
void fragment() {
	float r = length(UV);
	ALBEDO = mix(one, two, step(0.6, kind)) * glow * (smoothstep(0.45, 0.1, r) + 0.35 * smoothstep(1.0, 0.1, r));
}
