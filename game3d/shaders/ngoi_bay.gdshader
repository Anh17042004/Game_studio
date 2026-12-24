shader_type spatial;
// Mái ngói cung điện bay (ngoi.gdshader thêm tan dần): từng hàng ngói ống chạy xuống mái, men bóng soi trời, hàng ngói rìa mạ vàng. UV: mét ngang, mét dọc mái. COLOR.r: gần rìa mái.
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform vec3 glaze : source_color = vec3(0.07, 0.29, 0.25);
uniform vec3 old : source_color = vec3(0.10, 0.20, 0.175);
uniform vec3 gold : source_color = vec3(0.80, 0.58, 0.24);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float fade = 1.0;
varying vec3 vp;
varying vec3 wp;
void vertex() { wp = VERTEX; vp = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void fragment() {
	if (fade < 0.995 && texture(noise, vec2(wp.x + wp.z * 0.7, wp.y) * 0.09).r * 0.8 + 0.1 > fade) discard;
	const float W = 0.42, L = 0.62;
	float u = UV.x / W, v = UV.y / L;
	float near = 1.0 - smoothstep(0.20, 0.75, fwidth(u));
	float f = abs(fract(u) - 0.5) * 2.0;                 // 0 giữa ống ngói, 1 khe
	float tube = sqrt(max(1.0 - pow(min(f / 0.72, 1.0), 2.0), 0.0));
	float step_ = fract(v);
	float h = (tube * 0.085 + step_ * 0.018) * near;
	vec2 id = vec2(floor(u), floor(v));
	float r = mix(0.5, hash(id), near), broad = 0.5 + 0.5 * sin(UV.x * 0.9 + sin(UV.y * 1.3) * 1.2);
	vec3 c = mix(old, glaze, 0.45 + 0.35 * r + 0.25 * broad);
	c *= mix(0.72, mix(0.42, 1.12, smoothstep(0.0, 0.55, tube)), near);
	c *= mix(1.0, 0.72 + 0.28 * smoothstep(0.0, 0.16, step_), near);
	float rim = smoothstep(0.93, 0.955, COLOR.r);
	c = mix(c, gold * (0.75 + 0.35 * tube), rim);
	vec3 n = normalize(NORMAL), dx = dFdx(vp), dy = dFdy(vp), a = cross(dy, n), b = cross(n, dx);
	float det = dot(dx, a);
	NORMAL = normalize(abs(det) * n - sign(det) * (dFdx(h) * a + dFdy(h) * b));
	ALBEDO = c;
	ROUGHNESS = mix(0.42, 0.34, rim) + 0.15 * r;
	SPECULAR = 0.6;
	METALLIC = rim * 0.55;
}
