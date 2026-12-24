shader_type spatial;
// Tên nguyền: thân gỗ đen, đầu xương, lông quạ, chữ nguyền đỏ chạy dọc. COLOR.r: 0 thân, 0.5 đầu, 1 lông.
render_mode cull_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
varying vec3 q;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { q = VERTEX; }
void fragment() {
	float k = COLOR.r, n = texture(noise, vec2(atan(q.x, q.z) * 0.4, q.y * 2.0)).r;
	vec3 c = mix(vec3(0.045, 0.028, 0.035), vec3(0.16, 0.085, 0.080), n);
	float metal = 0.0;
	if (k > 0.25 && k < 0.75) { c = mix(vec3(0.34, 0.27, 0.22), vec3(0.92, 0.84, 0.70), n); }
	if (k > 0.75) { c = mix(vec3(0.030, 0.020, 0.045), vec3(0.24, 0.05, 0.09), step(0.5, fract(q.y * 46.0 + abs(q.x + q.z) * 12.0)) * 0.5 + 0.3 * n); }
	vec2 cell = vec2(atan(q.x, q.z) * 1.3, q.y * 24.0), id = floor(cell), f = fract(cell) - 0.5;
	float word = clamp(step(abs(f.x - (hash(id) - 0.5) * 0.5), 0.09) + step(abs(f.y - (hash(id + 3.1) - 0.5) * 0.5), 0.10) + step(abs(f.y + (hash(id + 7.7) - 0.5) * 0.6), 0.09), 0.0, 1.0) * step(abs(f.x), 0.36) * step(abs(f.y), 0.38) * step(k, 0.25);
	float rim = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.5);
	ALBEDO = c;
	ROUGHNESS = 0.55;
	EMISSION = vec3(1.0, 0.10, 0.07) * (word * (0.7 + 1.6 * hot) * (0.6 + 0.4 * sin(q.y * 18.0 - TIME * 9.0)) + rim * (0.35 + 0.6 * hot)) + c * 0.18;
	if (n * 0.9 + 0.05 > fade) discard;
}
