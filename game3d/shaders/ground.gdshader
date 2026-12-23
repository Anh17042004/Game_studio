shader_type spatial;
// Lưu ý: bộ vẽ Compatibility trộn màu ngay trên thang màu của ảnh (không quy về tuyến tính), các hệ số dưới đây tính theo thang đó.
// Mặt đất và vách đá: trộn ảnh chụp cỏ, đá, gạch lát theo độ dốc và khoảng cách tới sân.
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grass : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D dirt : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D slab : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D slab_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float plaza = 15.0;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec2 g = wp.xz;
	float macro = texture(dirt, g * 0.013).g;
	float macro2 = texture(grass, g * 0.031).g;
	vec3 cg = texture(grass, g * 0.33).rgb * vec3(0.66, 0.76, 0.56);
	vec3 cd = texture(dirt, g * 0.12).rgb;
	vec3 c = mix(cg, cd, smoothstep(0.37, 0.43, macro));
	c *= 0.45 + macro2 * 0.9;
	// vách đá: chiếu theo hai mặt đứng
	float side = step(abs(wn.x), abs(wn.z));
	vec2 ruv = mix(wp.zy, wp.xy, side) * 0.10;
	vec3 cr = texture(rock, ruv).rgb * (0.65 + 0.9 * texture(rock, ruv * 0.23).g);
	cr = mix(vec3(dot(cr, vec3(0.35, 0.45, 0.2))), cr, 0.35) * vec3(0.98, 1.0, 1.02);
	float steep = 1.0 - smoothstep(0.66, 0.84, wn.y + (macro2 - 0.50) * 0.35);
	c = mix(c, cr, steep);
	float r = length(g);
	float edge = r + (macro2 - 0.50) * 7.0;
	float pl = (1.0 - smoothstep(plaza - 0.6, plaza + 0.5, edge)) * (1.0 - steep);
	vec3 cs = texture(slab, g * 0.22).rgb;
	cs *= 0.9 + 1.7 * texture(dirt, g * 0.05).g;
	cs = mix(vec3(dot(cs, vec3(0.2, 0.4, 0.4))), cs, 0.25);
	cs = mix(cs, cg * 0.8, smoothstep(0.55, 0.62, macro2) * 0.6);
	c = mix(c, cs, pl);
	ALBEDO = c;
	vec3 n1 = texture(rock_n, mix(g * 0.12, ruv, steep)).rgb;
	vec3 n2 = texture(slab_n, g * 0.22).rgb;
	NORMAL_MAP = mix(n1, n2, pl);
	NORMAL_MAP_DEPTH = mix(0.6, 1.0, max(steep, pl));
	ROUGHNESS = mix(0.95, 0.78, pl);
	SPECULAR = 0.25;
}
