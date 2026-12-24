shader_type spatial;
// Kiếm mực Hoàng Tuyền: thân đen thủy mặc, mép xước như nét bút khô, viền sáng trắng ngà.
render_mode blend_mix, unshaded, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
varying vec3 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	float n = texture(noise, vec2(lp.x * 0.9, lp.y * 0.10 - TIME * 0.25)).r * 0.65 + texture(noise, vec2(lp.x * 3.1, lp.y * 0.42 - TIME * 0.7)).r * 0.35;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float wash = smoothstep(0.42, 0.66, n);
	vec3 ink = mix(vec3(0.008, 0.008, 0.012), vec3(0.16, 0.16, 0.18), wash * 0.7);
	float line = smoothstep(0.60, 0.68, n) * smoothstep(0.76, 0.69, n);
	ALBEDO = ink + vec3(0.95, 0.92, 0.84) * (rim * (0.9 + hot) + line * (0.25 + 0.9 * hot));
	ALPHA = smoothstep(0.0, 0.25, fade * 1.3 - (1.0 - n) * 0.5);
}
