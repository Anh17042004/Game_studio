shader_type spatial;
// Vết chém toác trời: khe dọc mép rách răng cưa, trong lòng là trời vàng, viền sét lam. run chạy từ đỉnh xuống, wide nở ngang.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float run = 1.0;
instance uniform float wide = 0.0;
instance uniform float fade = 1.0;
float h(float x) { return fract(sin(x * 91.17) * 4375.85); }
float zig(float y) { float i = floor(y), f = fract(y); return mix(h(i), h(i + 1.0), f) - 0.5; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float y = 1.0 - UV.y;
	float tear = zig(y * 6.0) * 0.050 + zig(y * 19.0 + 40.0) * 0.022 + zig(y * 47.0 + 90.0) * 0.010;
	float body = pow(sin(clamp(y * 0.94 + 0.03, 0.0, 1.0) * PI), 0.7);
	float half_w = (0.012 + 0.50 * wide) * body;
	float d = abs(p.x + tear * (1.0 - 0.5 * wide)) - half_w;
	float down = smoothstep(1.0 - run - 0.02, 1.0 - run + 0.03, y);
	float inside = smoothstep(0.012, -0.012, d);
	float n1 = texture(noise, vec2(p.x * 0.5, y * 0.7 - TIME * 0.05)).r, n2 = texture(noise, vec2(p.x * 1.6, y * 2.0 - TIME * 0.12)).r;
	float cl = smoothstep(0.25, 0.80, n1 * 0.7 + n2 * 0.4);
	vec3 heart = mix(vec3(0.95, 0.52, 0.16), vec3(1.0, 0.90, 0.66), cl) * (0.75 + 0.55 * exp(-p.x * p.x * 14.0));
	float rim = exp(-max(d, 0.0) * 34.0) + 0.5 * exp(-max(d, 0.0) * 9.0);
	float arc = smoothstep(0.03, 0.0, abs(d - 0.03 - 0.07 * (zig(y * 16.0 + floor(TIME * 14.0) * 7.0) + 0.5))) * 0.8;
	vec3 c = heart * inside + vec3(0.42, 0.66, 1.0) * (rim * (1.0 - inside) + arc * (1.0 - inside)) * 1.3;
	ALBEDO = c;
	ALPHA = clamp(inside + (rim * 0.75 + arc) * (1.0 - inside), 0.0, 1.0) * down * fade * smoothstep(1.0, 0.92, abs(p.x));
}
