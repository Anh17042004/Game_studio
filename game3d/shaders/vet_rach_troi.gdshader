shader_type spatial;
// Vết rách không gian đứng sát đất: khe đen thấy sao bên trong, mép răng cưa sáng trắng xanh. Tấm luôn quay mặt về máy quay.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float open = 1.0;
instance uniform float id = 0.0;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz, f = CAMERA_POSITION_WORLD - o;
	vec3 z = normalize(vec3(f.x, 0.0, f.z) + vec3(0.0001, 0.0, 0.0)), x = cross(vec3(0.0, 1.0, 0.0), z);
	vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(x * s.x, 0.0), vec4(0.0, s.y, 0.0, 0.0), vec4(z, 0.0), vec4(o, 1.0));
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float n = texture(noise, vec2(id * 0.37, p.y * 0.55 + TIME * 0.05)).r - 0.5, f = texture(noise, vec2(id * 0.71 + 0.3, p.y * 2.3)).r - 0.5;
	float mid = n * 0.75 + f * 0.18;
	float w = open * 0.30 * pow(max(1.0 - p.y * p.y, 0.0), 0.75) * (0.75 + 0.9 * f + 0.10 * sin(TIME * 11.0 + p.y * 9.0));
	float d = abs(p.x - mid) - w;
	float core = smoothstep(0.02, -0.02, d) * step(0.001, w);
	float rim = exp(-abs(d) * 26.0) * smoothstep(1.0, 0.8, abs(p.y)) * open, glow = exp(-max(d, 0.0) * 6.0) * (1.0 - p.y * p.y) * open;
	vec2 g = p * vec2(7.0, 14.0) + id * 5.0, c0 = floor(g);
	float h = fract(sin(dot(c0, vec2(127.1, 311.7))) * 43758.5);
	float star = step(0.72, h) * smoothstep(0.22, 0.0, length(fract(g) - 0.5));
	vec3 c = mix(vec3(0.42, 0.62, 1.0) * glow, vec3(0.02, 0.02, 0.07) + vec3(0.26, 0.12, 0.46) * smoothstep(0.35, 0.8, texture(noise, p * 0.3 + TIME * 0.04).r) + star, core);
	ALBEDO = c + vec3(0.80, 0.94, 1.0) * rim * 1.7;
	ALPHA = clamp(max(core, max(rim, glow * 0.45)), 0.0, 1.0);
}
