shader_type spatial;
// Vết nứt không gian: khe sáng lởm chởm giữa trời, trong khe thấy trời hồng của Tiểu Thế Giới, nhánh nứt tỏa ra hai bên. Tấm phẳng luôn quay về máy quay.
render_mode unshaded, shadows_disabled, cull_disabled, blend_premul_alpha, depth_draw_never, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform float open = 1.0;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz, d = CAMERA_POSITION_WORLD - o; d.y = 0.0; d = normalize(d + vec3(0.0001));
	vec3 r = normalize(cross(vec3(0.0, 1.0, 0.0), d));
	vec2 z = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + r * VERTEX.x * z.x + vec3(0.0, VERTEX.y * z.y, 0.0), 1.0);
}
void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float y = p.y;
	float mid = (texture(noise, vec2(0.13, y * 0.55)).r - 0.5) * 0.55 + (texture(noise, vec2(0.71, y * 1.9)).r - 0.5) * 0.16;
	mid *= smoothstep(0.0, 0.25, y) * smoothstep(1.0, 0.8, y);
	float w = 0.21 * pow(sin(clamp(y, 0.0, 1.0) * PI), 0.8) * (0.62 + 0.9 * texture(noise, vec2(0.37, y * 1.3)).r) * open;
	float d = abs(p.x - mid) - w;
	float n = texture(noise, p * vec2(0.35, 0.9) + vec2(0.0, TIME * 0.05)).r, m = texture(noise, p * vec2(0.9, 1.8) - TIME * 0.04).r;
	vec3 dream = mix(vec3(0.98, 0.66, 0.74), vec3(0.42, 0.84, 0.88), smoothstep(0.30, 0.66, n + (y - 0.5) * 0.4));
	dream = mix(dream, vec3(1.0, 0.95, 0.84), smoothstep(0.52, 0.72, m));
	float inside = smoothstep(0.012, -0.012, d);
	float rim = exp(-abs(d) * 42.0), halo = exp(-max(d, 0.0) * 7.5) * smoothstep(0.0, 0.12, y) * smoothstep(1.0, 0.86, y);
	float net = smoothstep(0.035, 0.0, texture(cells, vec2(p.x * 0.30, y * 0.62)).r) * exp(-max(d, 0.0) * 5.0) * smoothstep(0.02, 0.10, d);
	vec3 c = dream * inside * 1.15 + vec3(1.0, 0.93, 0.80) * rim * 1.5 + vec3(0.72, 0.50, 1.0) * halo * 0.42 * (0.8 + 0.2 * sin(TIME * 3.0)) + vec3(0.92, 0.80, 1.0) * net * 0.9;
	float edge = smoothstep(1.0, 0.82, abs(p.x));
	ALBEDO = c * edge * smoothstep(0.0, 0.15, open);
	ALPHA = clamp(inside + rim * 0.6 + net * 0.3, 0.0, 1.0) * edge * smoothstep(0.0, 0.15, open);
}
