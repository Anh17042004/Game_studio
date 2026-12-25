shader_type spatial;
// Cánh đào bay trong gió: mỗi cánh một tấm nhỏ, tự rơi, tự lượn, hết đường thì quay lại từ trên cao.
render_mode unshaded, shadows_disabled, cull_disabled;
uniform float high = 16.0;
varying float tone;
void vertex() {
	vec4 k = INSTANCE_CUSTOM;
	float t = TIME * (0.05 + 0.05 * k.x) + k.y, f = fract(t);
	vec3 at = vec3(sin(t * 7.0 + k.z * 20.0) * 1.6 + f * 6.0, high * (1.0 - f), cos(t * 6.0 + k.w * 20.0) * 1.6);
	float a = TIME * (1.5 + 2.0 * k.z) + k.x * 40.0, b = TIME * 1.3 + k.w * 30.0;
	vec3 v = VERTEX;
	v = vec3(v.x * cos(a) - v.y * sin(a), v.x * sin(a) + v.y * cos(a), v.z);
	v = vec3(v.x, v.y * cos(b) - v.z * sin(b), v.y * sin(b) + v.z * cos(b));
	VERTEX = v * smoothstep(0.0, 0.08, f) * smoothstep(1.0, 0.92, f) + at;
	tone = k.x;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (length(vec2(p.x * 1.5, p.y)) > 0.95 - 0.25 * step(0.0, p.y) * smoothstep(0.35, 0.0, abs(p.x))) discard;
	ALBEDO = mix(vec3(1.0, 0.72, 0.78), vec3(1.0, 0.90, 0.90), tone) * (0.85 + 0.25 * UV.y);
}
