shader_type spatial;
// Vệt lửa mờ kéo theo chóp cánh: tấm nối các vị trí cánh vừa đi qua. UV.x: 0 chóp cánh, 1 phía trong; UV.y: tuổi của vệt.
render_mode cull_disabled, blend_add, depth_draw_never, unshaded, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 hist[64];
uniform float fade = 1.0;
uniform float heat = 0.0;
void vertex() {
	int o = int(COLOR.r + 0.5) * 32 + int(VERTEX.y + 0.5) * 2;
	VERTEX = mix(hist[o], hist[o + 1], UV.x);
}
void fragment() {
	float a = texture(noise, vec2(UV.x * 0.75 + COLOR.r * 0.4, UV.y * 0.55 - TIME * 0.35)).r;
	float streak = smoothstep(0.35, 0.90, a + 0.22 * (1.0 - UV.x));
	float k = pow(1.0 - UV.y, 2.4) * smoothstep(0.0, 0.10, UV.y) * smoothstep(1.0, 0.55, UV.x) * smoothstep(0.0, 0.06, UV.x);
	ALBEDO = mix(vec3(0.75, 0.10, 0.015), vec3(1.0, 0.58, 0.18), k * streak) * k * (0.06 + streak) * fade * (0.45 + 0.35 * heat);
}
