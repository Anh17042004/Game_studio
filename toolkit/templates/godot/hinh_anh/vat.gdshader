shader_type spatial;
render_mode specular_disabled, cull_back;
#include "to_mau.gdshaderinc"
// Vật đặc: đá, thân cây, gỗ, tường.
uniform vec3 mau_sang : source_color = vec3(0.7);
uniform vec3 mau_toi : source_color = vec3(0.4);
uniform vec3 mau_dinh : source_color = vec3(0.4, 0.6, 0.3);
uniform float phu_dinh = 0.0;   // rêu cỏ trên mặt ngửa
uniform float vet_nut = 0.0;    // nét nứt vẽ tay
uniform float loang = 0.9;      // độ loang màu
uniform float co_van = 0.12;    // cỡ vân
uniform float cao_doi_mau = 3.0; // chân tối dần lên ngọn sáng
varying vec3 tg;
varying vec3 pt;
void vertex() {
	tg = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	pt = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	// Chiếu vân theo mặt đứng hoặc mặt nằm
	vec2 uv = abs(pt.y) > 0.7 ? tg.xz : vec2(tg.x * abs(pt.z) + tg.z * abs(pt.x) + 0.37 * tg.x, tg.y * 0.45);
	float lon = texture(van, uv * co_van).r;
	float nho = texture(van, uv * co_van * 4.3 + 0.3).b;
	float t = clamp(tg.y / cao_doi_mau, 0.0, 1.0) * 0.55 + (lon - 0.5) * loang + 0.35;
	vec3 c = mix(mau_toi, mau_sang, bac(t, 0.45, 0.22));
	c *= mix(1.0 - loang * 0.07, 1.0 + loang * 0.07, bac(nho, 0.55, 0.04));
	float nut = texture(van, uv * co_van * 1.6 + (lon - 0.5) * 0.12).g;
	c = mix(c, mau_toi * 0.55, (1.0 - bac(nut, 0.07, 0.03)) * vet_nut);
	c = mix(c, mau_dinh * mix(0.85, 1.1, bac(nho, 0.5, 0.05)), bac(pt.y + (lon - 0.5) * 0.7, 0.72, 0.05) * phu_dinh);
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
