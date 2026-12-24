shader_type spatial;
// Vạn Kiếm Quy Khư: kiếm khắp trời bị hắc động hút xoáy vào, lặng, rồi phun ra thành bão kiếm đen trút xuống sân.
// INSTANCE_CUSTOM: x thứ tự, y góc, z độ xa, w ngẫu nhiên.
render_mode cull_back, unshaded, depth_draw_always, shadows_disabled, fog_disabled;
#include "thep.gdshaderinc"
#include "kiem_quy.gdshaderinc"
uniform float fade = 1.0;
varying vec3 lp;
varying flat float id;
varying flat float evil;
varying flat vec3 ax;
varying flat vec3 ay;
varying float heat;
void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	vec3 p, d; float big, bad, hot;
	fly(c, p, d, big, bad, hot);
	evil = bad; heat = hot;
	vec3 r = normalize(cross(d, vec3(0.31, 0.12, 0.94))), z = cross(r, d);
	lp = VERTEX; id = c.w; ax = r; ay = d;
	big *= smoothstep(3.0, 7.0, distance(p + MODEL_MATRIX[3].xyz, CAMERA_POSITION_WORLD));
	VERTEX = p + (r * VERTEX.x * 1.5 + d * VERTEX.y + z * VERTEX.z * 1.5) * big;
	NORMAL = normalize(r * NORMAL.x + d * NORMAL.y + z * NORMAL.z);
}
void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	if (fade < 0.995 && texture(noise, lp.xy * 3.0 + id).r > fade * 1.1) discard;
	vec3 c = lp.y > 0.106 ? steel(lp, n, v, ax, ay, id, 0.4) : bronze(lp, n, v, ax, ay, id, vec3(0.7, 0.5, 0.25));
	float edge = smoothstep(0.55, 1.0, abs(lp.x) / half_at(max(lp.y, 0.1))) * step(0.106, lp.y);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	vec3 dark = c * vec3(0.10, 0.085, 0.14) + vec3(0.62, 0.20, 1.0) * (edge * 2.4 + rim * 1.1 + 0.10) * (0.30 + heat);
	c = mix(c * 0.75 + vec3(0.35, 0.55, 1.0) * (edge * 0.25 + rim * 0.15), dark, max(evil, heat));
	ALBEDO = c;
}
