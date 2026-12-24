shader_type spatial;
// Bức tường sóng: thân nước xanh ngọc trong, sọc nước chạy ngược lên, ngọn bạc đầu. UV.x ngang, UV.y chân tới ngọn.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_opaque, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
void fragment() {
	float v = UV.y;
	float a = texture(noise, vec2(UV.x * 1.6, v * 0.45 - TIME * 0.55)).r, b = texture(noise, vec2(UV.x * 4.5, v * 1.3 - TIME * 0.95)).r;
	vec3 n = NORMAL * (FRONT_FACING ? 1.0 : -1.0);
	float f = pow(1.0 - clamp(abs(dot(n, VIEW)), 0.0, 1.0), 2.0);
	vec3 c = mix(vec3(0.010, 0.10, 0.17), vec3(0.06, 0.52, 0.60), smoothstep(0.0, 0.85, v) * (0.6 + 0.6 * a));
	c += vec3(0.35, 0.80, 0.90) * f * 0.45;
	float line = smoothstep(0.045, 0.0, abs(a - 0.5)) * 0.5 + smoothstep(0.035, 0.0, abs(b - 0.5)) * 0.4;
	c += vec3(0.60, 0.95, 1.0) * line * (0.25 + 0.6 * v);
	float foam = smoothstep(0.62, 0.95, v + (b - 0.5) * 0.55) + smoothstep(0.12, 0.0, v + (b - 0.5) * 0.12) * 0.7;
	c = mix(c, vec3(0.86, 0.96, 1.0) * (0.75 + 0.35 * b), clamp(foam, 0.0, 1.0));
	float side = smoothstep(0.0, 0.10, UV.x) * smoothstep(1.0, 0.90, UV.x);
	ALBEDO = c;
	ALPHA = fade * side * mix(0.80, 1.0, clamp(foam, 0.0, 1.0)) * smoothstep(1.0, 0.93, v + (a - 0.5) * 0.25);
}
