shader_type spatial;
// Sáu cõi luân hồi, mỗi cõi là một cửa sổ tròn nhìn vào thế giới riêng, có chiều sâu theo góc nhìn.
// kind: 0 Thiên, 1 Nhân, 2 A Tu La, 3 Súc Sinh, 4 Ngạ Quỷ, 5 Địa Ngục
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "coi.gdshaderinc"
instance uniform float kind = 0.0;
instance uniform float fade = 1.0;
instance uniform float strain = 0.0;   // quyền kình ép tới: mặt cõi rạn ra trước khi vỡ
void fragment() {
	int k = int(kind + 0.5);
	vec2 p = UV * 2.0 - 1.0; p.y = -p.y;
	float r = length(p);
	vec3 vt = vec3(dot(VIEW, TANGENT), dot(VIEW, BINORMAL), abs(dot(VIEW, NORMAL)) + 0.35);
	vec3 c = realm(k, p, -vt.xy / vt.z, TIME), hi = HI[k];
	float inn = smoothstep(0.86, 0.845, r);
	float ring = frame(p, TIME);
	float crack = smoothstep(0.07 * strain, 0.0, texture(cells, p * 0.5 + kind * 0.2).r) * smoothstep(strain * 1.3, strain * 1.3 - 0.4, r) * step(0.01, strain);
	c += (hi * 0.9 + 0.2) * crack * 0.9 + hi * strain * exp(-r * 4.0) * 0.32;
	ALBEDO = (c * inn + (hi * 0.8 + 0.35) * ring) * fade;
	ALPHA = clamp(inn * 0.97 + ring * 0.4, 0.0, 1.0) * fade;
}
