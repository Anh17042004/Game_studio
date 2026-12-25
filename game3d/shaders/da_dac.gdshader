shader_type spatial;
// Đá nặn sẵn: khối nhẹ mang ảnh in từ bản dày (hướng mặt đá, gờ sáng, khe tối). Màu vẽ tay: mảng lớn ấm, gờ sáng, khe lạnh, rêu mặt trên, chân chìm vào mây.
render_mode specular_disabled;
#include "res://shaders/ve_tay.gdshaderinc"
uniform sampler2D nan : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 cloud : source_color = vec3(0.70, 0.76, 0.83);
uniform float sea = -17.0;
uniform float dim = 1.0;
uniform float moss = 1.0;
uniform vec3 bare = vec3(-1.0, -73.0, 7.5);   // mỏm đá người hay đứng: rêu chỉ còn ở khe
uniform bool nhe = false;
uniform bool xa = false;
varying vec3 wp;
varying flat vec3 ax;
varying flat vec3 ay;
varying flat vec3 az;
varying flat float own;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 a = MODEL_MATRIX[0].xyz, b = MODEL_MATRIX[1].xyz, c = MODEL_MATRIX[2].xyz;
	ax = cross(b, c); ay = cross(c, a); az = cross(a, b);        // xoay hướng mặt đá theo từng tảng, kể cả khi bị kéo dài
	float s = 1.0 / max(length(ax), 0.0001);
	ax *= s; ay *= s; az *= s;
	own = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.98, 78.23))) * 437.5);
}
void fragment() {
	vec4 b = texture(nan, UV);
	vec3 o = b.rgb * 2.0 - 1.0;
	vec3 n = normalize(ax * o.x + ay * o.y + az * o.z);
	float big = texture(noise, wp.xz * 0.031 + wp.y * 0.017).r;
	vec3 q = abs(n);
	vec2 uv = q.y > max(q.x, q.z) ? wp.xz * vec2(0.09) : (q.x > q.z ? wp.zy : wp.xy) * vec2(0.16, 0.045);      // nét cọ kéo dọc trên mặt đứng
	float brush = texture(noise, uv + own).r;
	float facet = fract(dot(floor(o * 3.5 + 0.5), vec3(0.37, 0.71, 0.53)));       // mỗi mặt đẽo một sắc hơi khác
	vec3 c = mix(vec3(0.300, 0.270, 0.272), vec3(0.530, 0.440, 0.372), clamp(0.10 + 0.34 * own + (brush - 0.42) * 1.5 + 0.28 * facet, 0.0, 1.0));
	c *= mix(0.42, 1.0, smoothstep(0.06, 0.46, b.a));
	c = mix(c, vec3(0.70, 0.610, 0.505), smoothstep(0.57, 0.80, b.a) * 0.55);
	c = mix(c, c * vec3(0.72, 0.86, 1.10), smoothstep(8.0, -8.0, wp.y) * 0.45);
	float g = smoothstep(0.60, 0.86, n.y + (big - 0.5) * 0.7 - (b.a - 0.5) * 0.5) * moss;
	g *= smoothstep(bare.z - 1.0, bare.z + 2.0, distance(wp.xz, bare.xy)) * 0.88 + 0.12 * smoothstep(0.55, 0.7, big);
	float tomb = smoothstep(-90.0, -104.0, wp.x);                                  // Kiếm Trủng: đá xám lạnh, rêu thưa
	c = mix(c, vec3(dot(c, vec3(0.34, 0.5, 0.16))) * vec3(0.94, 0.99, 1.06), tomb * 0.72);
	g *= 1.0 - tomb * mix(0.98, 0.45, smoothstep(0.50, 0.62, brush));
	float crack = texture(noise, wp.xz * 0.10 + wp.y * 0.05 + own).r;             // mặt trên: vết nứt mảnh và mảng địa y
	c *= 1.0 - 0.38 * tomb * smoothstep(0.022, 0.0, abs(crack - 0.5)) * smoothstep(0.4, 0.8, n.y);
	c = mix(c, vec3(0.50, 0.54, 0.47), tomb * smoothstep(0.56, 0.66, crack) * smoothstep(0.3, 0.8, n.y) * 0.45);
	c = mix(c, meadow(noise, wp.xz) * (0.82 + 0.35 * b.a), g * 0.92);
	float m = smoothstep(sea + 11.0, sea + 1.0, wp.y + (big - 0.5) * 10.0);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = c * (1.0 - m);
	EMISSION = cloud * m * dim * 1.1;
	ROUGHNESS = 1.0;
}
void light() {
	float l = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(clamp(l, 0.0, 1.0), smoothstep(0.0, 0.36, l), 0.5) * ATTENUATION;
}
