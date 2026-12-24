shader_type spatial;
// Cụm mây khối nổi trên biển mây, ôm chân đảo và chân thác. Ảnh nướng sáu hướng sáng nên nắng chiếu đúng hướng.
// INSTANCE_CUSTOM = (hạt giống, độ đặc, độ nhòa, 0)
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D may_a : filter_linear_mipmap, repeat_disable;
uniform sampler2D may_b : filter_linear_mipmap, repeat_disable;
uniform vec3 sun = vec3(0.5, 0.6, 0.6);
uniform vec3 warm : source_color = vec3(1.0, 0.86, 0.66);
uniform vec3 sky : source_color = vec3(0.64, 0.665, 0.72);
uniform vec3 haze : source_color = vec3(0.90, 0.86, 0.79);
uniform float dim = 1.0;
uniform vec4 veil = vec4(0.0);         // màu và mức ngả theo chiêu đổi trời đất
varying flat vec4 k;
varying flat vec3 to_sun;
varying flat vec3 to_sky;
varying vec2 uv;
varying vec2 own;
void vertex() {
	k = INSTANCE_CUSTOM;
	vec3 o = MODEL_MATRIX[3].xyz + vec3(sin(TIME * 0.021 + k.x * 41.0) * 5.0, sin(TIME * 0.05 + k.x * 17.0) * 0.8, cos(TIME * 0.017 + k.x * 29.0) * 5.0);
	float size = length(MODEL_MATRIX[0].xyz), flip = fract(k.x * 13.0) < 0.5 ? -1.0 : 1.0;
	vec4 c = VIEW_MATRIX * vec4(o, 1.0);
	vec3 s = (VIEW_MATRIX * vec4(sun, 0.0)).xyz, u = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	to_sun = vec3(s.x * flip, s.yz);
	to_sky = vec3(u.x * flip, u.yz);
	own = UV;
	float id = floor(fract(k.x * 5.0) * 7.999);
	uv = (vec2(mod(id, 4.0), floor(id / 4.0)) + clamp(vec2(flip > 0.0 ? UV.x : 1.0 - UV.x, UV.y), 0.004, 0.996)) / vec2(4.0, 2.0);
	c.xy += VERTEX.xy * size * vec2(1.25, 1.0);
	VERTEX = (inverse(MODELVIEW_MATRIX) * c).xyz;
	POSITION = PROJECTION_MATRIX * c;
}
float six(vec3 l, vec3 a, vec3 b) {
	vec3 p = max(vec3(l.x, l.y, -l.z), 0.0), n = max(vec3(-l.x, -l.y, l.z), 0.0);
	return dot(p * p, a) + dot(n * n, b);
}
void fragment() {
	vec4 a = textureLod(may_a, uv, k.z * 4.5), b = textureLod(may_b, uv, k.z * 4.5);
	float far = -VERTEX.z;
	vec3 c = sky * (0.50 + 0.44 * six(to_sky, a.rgb, b.rgb)) + warm * 1.15 * six(to_sun, a.rgb, b.rgb);
	ALBEDO = mix(c, haze, 1.0 - exp(-far * 0.0030)) * dim * 1.20;
	ALBEDO = mix(ALBEDO, dot(ALBEDO, vec3(0.30, 0.55, 0.15)) * veil.rgb, veil.a);
	ALPHA = a.a * k.y * smoothstep(0.88, 0.62, own.y) * smoothstep(7.0, 26.0, far);
}
