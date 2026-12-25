shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "to_mau.gdshaderinc"
uniform vec3 goc_mau : source_color = vec3(0.27, 0.55, 0.27);
uniform vec3 ngon_mau : source_color = vec3(0.62, 0.84, 0.33);
varying float cao;
varying float lon;
void vertex() {
	cao = UV.y;
	vec3 w = MODEL_MATRIX[3].xyz;
	lon = textureLod(van, w.xz * 0.035, 0.0).r * 0.6 + textureLod(van, w.xz * 0.11 + 0.4, 0.0).r * 0.4;
	float g = sin(TIME * 1.8 - w.x * 0.35 - w.z * 0.22) * 0.5 + 0.5;
	VERTEX.x += (g * 0.16 + sin(TIME * 5.0 + w.x * 3.0) * 0.02) * cao * cao;
	NORMAL = vec3(0.0, 1.0, 0.0); // cỏ ăn sáng như mặt đất nên liền khối với nền
}
void fragment() {
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ALBEDO = mix(goc_mau, ngon_mau * mix(0.82, 1.05, bac(lon, 0.48, 0.05)), bac(cao, 0.42, 0.22));
}
