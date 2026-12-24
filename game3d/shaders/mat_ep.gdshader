shader_type spatial;
// Mặt tiếp xúc dẹt giữa hai chiêu, thấy được khi nhìn chéo và một bên to hơn bên kia.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint = vec3(1.0, 0.7, 0.5);
uniform float power = 0.0;
instance uniform float fade = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x) / TAU;
	if (r > 1.0) discard;
	float n = texture(noise, vec2(a * 3.0 + r * 0.6 - TIME * 0.10, r * 0.7 - TIME * 0.45)).r;
	float m = texture(noise, vec2(a * 8.0 - r * 0.9 + TIME * 0.08, r * 1.4 - TIME * 0.8)).r;
	float h = n * 0.6 + m * 0.4;
	vec3 c = tint * (0.35 + 1.3 * smoothstep(0.35, 0.70, h)) + vec3(1.0, 0.95, 0.88) * (smoothstep(0.55, 0.78, h) * 0.9 + exp(-r * r * 9.0) * (0.6 + power) + smoothstep(0.86, 1.0, r) * 0.8);
	ALBEDO = c;
	ALPHA = fade * smoothstep(1.0, 0.97, r);
}
