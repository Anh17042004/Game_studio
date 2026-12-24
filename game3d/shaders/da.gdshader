shader_type spatial;
// Đá ghép từ mẫu quét thật đã làm mịn thành nét cọ: gam nâu ấm thống nhất, mặt trên phủ rêu, xuống sâu thì lạnh dần rồi chìm vào mây.
render_mode specular_disabled;
#include "res://shaders/ve_tay.gdshaderinc"
uniform sampler2D mau : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noi : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 cloud : source_color = vec3(0.70, 0.76, 0.83);
uniform float sea = -17.0;
uniform float dim = 1.0;
uniform float moss = 1.0;
uniform float soft = 1.3;              // lấy ảnh nhòe hơn một chút cho ra mảng màu
uniform vec3 bare = vec3(-1.0, -73.0, 7.5);   // mỏm đá người hay đứng: rêu chỉ còn ở khe
uniform bool nhe = false;
uniform bool xa = false;               // bản nhẹ cho lúc ở xa: ảnh chụp sẵn mặt trước, không cần độ lồi lõm
varying vec3 wp;
varying vec3 wn;
varying flat float own;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	own = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.98, 78.23))) * 437.5);
}
void fragment() {
	vec3 t = texture(mau, UV, soft).rgb;
	float l = dot(t, vec3(0.30, 0.55, 0.15));
	vec3 pal = mix(vec3(0.085, 0.075, 0.08), vec3(0.60, 0.485, 0.385), smoothstep(0.05, 0.60, l));
	vec3 c = mix(t, pal, 0.68) * (0.90 + 0.28 * own);
	float big = texture(noise, wp.xz * 0.031 + wp.y * 0.017).r;
	c = mix(c, c * vec3(0.72, 0.86, 1.10), smoothstep(8.0, -8.0, wp.y) * 0.45);
	float up = normalize(wn).y;
	float g = smoothstep(0.66, 0.90, up + (big - 0.5) * 0.9 + (l - 0.3) * 0.25) * moss;
	g *= smoothstep(bare.z - 1.0, bare.z + 2.0, distance(wp.xz, bare.xy)) * 0.85 + 0.15 * smoothstep(0.55, 0.7, big);
	c = mix(c, meadow(noise, wp.xz) * (0.70 + 0.9 * l), g * 0.88);
	float m = smoothstep(sea + 11.0, sea + 1.0, wp.y + (big - 0.5) * 10.0);
	ALBEDO = c * (1.0 - m);
	EMISSION = cloud * m * dim * 1.1;
	if (!nhe && !xa) { NORMAL_MAP = texture(noi, UV).rgb; NORMAL_MAP_DEPTH = 0.9; }
	ROUGHNESS = 1.0;
}
void light() {
	float l = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(clamp(l, 0.0, 1.0), smoothstep(0.0, 0.40, l), 0.5) * ATTENUATION;
}
