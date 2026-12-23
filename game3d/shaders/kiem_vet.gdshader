shader_type spatial;
// Vệt sáng kéo sau mỗi thanh kiếm trong sông kiếm.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "kiem_song.gdshaderinc"
uniform float fade = 1.0;
varying float on;
varying float hue;
void vertex() {
	vec3 at, dir; float big, flow, stay;
	fly(INSTANCE_CUSTOM, CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz, at, dir, big, flow, stay);
	vec3 eye = normalize(CAMERA_POSITION_WORLD - (MODEL_MATRIX * vec4(at, 1.0)).xyz);
	vec3 r = normalize(cross(dir, eye) + vec3(0.00001));
	VERTEX = at + (r * VERTEX.x * 0.13 + dir * (VERTEX.y * (1.0 + 2.6 * flow))) * big;
	on = (0.22 + 0.78 * flow) * step(0.01, big) * (1.0 - stay);
	hue = INSTANCE_CUSTOM.w;
}
void fragment() {
	float a = pow(clamp(1.0 - UV.y, 0.0, 1.0), 1.6) * smoothstep(0.0, 0.12, UV.y) * pow(clamp(1.0 - abs(UV.x * 2.0 - 1.0), 0.0, 1.0), 1.7);
	vec3 c = mix(vec3(0.16, 0.42, 1.0), vec3(0.55, 0.90, 1.0), hue);
	ALBEDO = (c + vec3(0.5) * a) * a * 0.20 * on * fade;
}
