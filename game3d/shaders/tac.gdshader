shader_type spatial;
// Đồ điêu khắc rút nhẹ từ mẫu (tools/tac_da.gd): ảnh chỉ có đậm nhạt, màu pha ở đây cho hợp cả cảnh. Đá hay đồng tùy tham số.
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D anh : filter_linear_mipmap_anisotropic;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 dark : source_color = vec3(0.33, 0.315, 0.31);
uniform vec3 light : source_color = vec3(0.655, 0.625, 0.575);
uniform float moss = 0.6;
uniform float metal = 0.0;
uniform float deep = 0.012;               // nét lõm sâu bấy nhiêu mét
varying vec3 vp;
varying vec3 wp;
void vertex() {
	vp = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float t = texture(anh, UV).r;
	float b = texture(noise, vec2(wp.x + wp.z, wp.y) * 0.21).r;
	vec3 c = mix(dark, light, smoothstep(0.04, 0.95, t)) * (0.80 + 0.36 * b);
	vec3 n = normalize(NORMAL), dx = dFdx(vp), dy = dFdy(vp), p = cross(dy, n), q = cross(n, dx);
	float det = dot(dx, p), near = smoothstep(16.0, 5.0, -vp.z), h = t * deep * near;
	float up = (INV_VIEW_MATRIX * vec4(n, 0.0)).y;
	NORMAL = normalize(abs(det) * n - sign(det) * (dFdx(h) * p + dFdy(h) * q));
	float green = smoothstep(0.52, 0.70, b * 0.62 + up * 0.26 + (0.5 - t) * 0.16) * moss;
	c = mix(c, vec3(0.20, 0.27, 0.105) * (0.65 + 0.7 * t), green);
	ALBEDO = c;
	METALLIC = metal * (1.0 - 0.6 * smoothstep(0.35, 0.08, t));
	ROUGHNESS = mix(0.88, 0.40, metal);
	SPECULAR = 0.3;
}
