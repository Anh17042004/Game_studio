shader_type spatial;
// Dây leo phát sáng rủ từ tán Thần Thụ: sợi mảnh, dọc sợi treo từng nụ sáng. UV: ngang, dọc; UV2.x: dài mấy mét; COLOR.r: lệch nhịp.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
varying float far;
void vertex() {
	vec3 across = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	float s = sin(TIME * 0.8 + COLOR.r * 20.0 + UV.y * 1.7) * 0.35 * UV.y;
	VERTEX += across * ((UV.x * 2.0 - 1.0) * 0.22) + vec3(s, -UV.y * UV2.x, s * 0.6);
	far = distance(VERTEX, INV_VIEW_MATRIX[3].xyz);
}
void fragment() {
	float y = UV.y * UV2.x, x = (UV.x * 2.0 - 1.0) * 0.22;
	float gap = 0.62, id = floor(y / gap);
	float h = fract(sin(id * 12.9 + COLOR.r * 71.0) * 43758.5);
	vec2 q = vec2(x + (h - 0.5) * 0.12, (fract(y / gap) - 0.5) * gap);
	float r = length(q * vec2(1.0, 0.75));
	float on = (0.55 + 0.45 * sin(TIME * (0.8 + h) + h * 40.0)) * step(0.22, h);
	float bead = smoothstep(0.055, 0.02, r) + 0.30 * exp(-r * r * 130.0);
	float line = smoothstep(0.014, 0.004, abs(x)) * 0.10;
	vec3 hue = mix(vec3(0.42, 1.0, 0.72), vec3(1.0, 0.84, 0.44), step(0.66, h));
	ALBEDO = (hue * bead * on + vec3(0.20, 0.45, 0.32) * line) * smoothstep(0.0, 0.05, UV.y) * smoothstep(1.0, 0.92, UV.y) * smoothstep(120.0, 50.0, far);
}
