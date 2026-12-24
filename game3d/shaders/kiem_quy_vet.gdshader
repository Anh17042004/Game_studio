shader_type spatial;
// Vệt sáng kéo sau bầy kiếm Quy Khư.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "kiem_quy.gdshaderinc"
uniform float fade = 1.0;
varying float k;
varying float bad;
void vertex() {
	vec4 c = INSTANCE_CUSTOM; vec3 p, d; float big, evil, heat;
	fly(c, p, d, big, evil, heat);
	vec3 w = p + MODEL_MATRIX[3].xyz, s = normalize(cross(d, CAMERA_POSITION_WORLD - w + vec3(0.001)));
	float still = evil > 0.5 ? smoothstep(0.0, 0.35, storm - 0.97 - c.x * 1.15) : 0.0;
	float born = evil > 0.5 ? smoothstep(c.w * 0.25, c.w * 0.25 + 0.2, storm) : smoothstep(0.02, 0.10, suck * 1.9 - c.x * 0.9);
	k = born * (1.0 - still) * fade; bad = max(evil, heat);
	VERTEX = p + s * VERTEX.x * 0.09 * big * 0.4 + d * VERTEX.y * big * (evil > 0.5 ? 1.5 : 1.0);
}
void fragment() {
	float y = 1.0 - abs(UV.x * 2.0 - 1.0);
	ALBEDO = mix(vec3(0.16, 0.30, 0.62), vec3(0.62, 0.20, 1.0), bad) * (y * y + pow(y, 8.0)) * pow(1.0 - UV.y, 1.5) * k * mix(0.20, 0.34, bad);
}
