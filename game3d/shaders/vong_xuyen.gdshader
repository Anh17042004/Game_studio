shader_type spatial;
// Sông Vong Xuyên: một nét mực khổng lồ uốn ngang trời, mép xơ bút lông, trong lòng có ánh hồn lam tím chảy.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float head = 1.0;
instance uniform float fade = 1.0;
instance uniform float rage = 0.0;
void fragment() {
	float x = UV.x * 2.0 - 1.0, y = 1.0 - UV.y * 2.0;
	float px = x * 1.87;
	float mid = (4.5 * sin(px * 2.6) + 3.0 * (1.0 - px * px)) / 20.0;
	float body = 0.40 * (0.55 + 0.45 * smoothstep(-1.0, -0.4, x)) * smoothstep(1.02, 0.55, x);
	float d = (y - mid) / max(body, 0.001);
	float flow = TIME * (0.16 + 0.20 * rage);
	float hair = texture(noise, vec2(x * 0.55 - flow * 0.4, d * 1.5)).r;
	float fine = texture(noise, vec2(x * 1.5 - flow, d * 0.9 + 0.3)).r;
	float swirl = texture(noise, vec2(x * 1.1 - flow * 1.5 + 0.18 * sin(d * 3.0 + x * 9.0), d * 0.5)).r;
	float edge = 1.0 - smoothstep(0.62, 1.0, abs(d) + (hair - 0.5) * 0.75);
	float dry = mix(1.0, smoothstep(0.34, 0.60, hair), smoothstep(0.35, 0.95, abs(x)));
	float a = edge * dry * smoothstep(head * 2.1 - 1.05, head * 2.1 - 1.25, x);
	vec3 ink = mix(vec3(0.010, 0.009, 0.016), vec3(0.070, 0.062, 0.105), smoothstep(0.35, 0.70, fine));
	float vein = smoothstep(0.045, 0.0, abs(swirl - 0.5)) * edge;
	float crest = smoothstep(0.10, 0.0, abs(abs(d) + (hair - 0.5) * 0.5 - 0.66));
	vec3 c = ink + vec3(0.46, 0.42, 1.0) * vein * (1.0 + 0.9 * rage) + vec3(0.13, 0.12, 0.42) * edge * smoothstep(0.35, 0.75, fine) * (0.7 + 0.8 * rage) + vec3(0.70, 0.70, 1.0) * crest * 0.75 * smoothstep(0.4, 0.7, fine);
	float star = step(0.985, fract(sin(dot(floor(vec2((x - flow * 0.5) * 90.0, d * 16.0)), vec2(12.99, 78.2))) * 43758.5));
	c += vec3(0.75, 0.72, 1.0) * star * (0.9 + 0.6 * rage) * smoothstep(0.8, 0.3, abs(d));
	ALBEDO = c;
	ALPHA = clamp(a, 0.0, 1.0) * 0.96 * fade;
}
