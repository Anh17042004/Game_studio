shader_type spatial;
// Vòm sóng xung kích nở ra: chỉ thấy rõ ở mép, thân vòm có gân khí chạy.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.75, 0.45);
instance uniform float fade = 0.0;
varying vec3 o;
void vertex() { o = VERTEX; }
void fragment() {
	float edge = 1.0 - abs(dot(normalize(NORMAL), VIEW));
	vec3 d = normalize(o);
	float n = texture(noise, vec2(atan(d.x, d.z) / TAU * 4.0, d.y * 0.8 - TIME * 0.4)).r;
	float rim = pow(edge, 5.0) * (0.6 + 0.9 * n) + pow(edge, 22.0) * 1.6;
	float vein = smoothstep(0.58, 0.80, n) * pow(edge, 1.6) * 0.35;
	ALBEDO = (tint * (rim + vein) + vec3(1.0, 0.96, 0.9) * pow(edge, 30.0)) * fade;
}
