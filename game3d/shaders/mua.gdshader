shader_type spatial;
// Mưa: mỗi hạt là một sợi mảnh, cả khối mưa đi theo camera nên chỉ cần một lần vẽ. INSTANCE_CUSTOM.xyz: chỗ ngẫu nhiên.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float fade = 0.0;
uniform vec3 wind = vec3(14.0, -30.0, 5.0);
uniform float flash = 0.0;
varying float a;
varying float gust;
void vertex() {
	const vec3 box = vec3(34.0, 22.0, 34.0);
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	gust = step(0.982, INSTANCE_CUSTOM.w);   // số ít là dải gió mờ lướt ngang
	vec3 go = mix(wind, vec3(wind.x * 1.7, -1.6, wind.z * 1.7), gust);
	vec3 p = INSTANCE_CUSTOM.xyz * box + go * TIME * (0.85 + 0.3 * INSTANCE_CUSTOM.w);
	p = mod(p - cam, box) - box * 0.5 + cam;
	vec3 d = normalize(go);
	vec3 s = normalize(cross(d, cam - p));
	float far = distance(cam, p);
	vec3 w = p + d * (UV.y - 0.5) * mix(1.1 + INSTANCE_CUSTOM.w * 1.0, 13.0, gust) + s * (UV.x - 0.5) * mix(0.008 + far * 0.0011, 1.1, gust);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
	a = smoothstep(1.2, 4.0, far) * smoothstep(17.0, 9.0, far);
}
void fragment() {
	float y = sin(UV.y * PI);
	float x = 1.0 - abs(UV.x * 2.0 - 1.0);
	ALBEDO = vec3(0.55, 0.68, 0.82) * y * a * fade * mix(0.46, 0.060 * x * x * y, gust) * (1.0 + flash * 1.6);
}
