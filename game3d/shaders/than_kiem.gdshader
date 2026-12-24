shader_type spatial;
// Thần kiếm khổng lồ: thép gấp soi trời, phù văn cháy dọc lưỡi, chắn tay đồng cổ. COLOR.g là chất liệu.
render_mode cull_back, unshaded, blend_mix, depth_draw_always, shadows_disabled, fog_disabled;
#include "thep.gdshaderinc"
uniform vec3 qi = vec3(1.0, 0.62, 0.20);
instance uniform float fade = 1.0;
instance uniform float hot = 0.0;
instance uniform float show = 9.0;                   // hiện tới độ cao nào của lưỡi (rút khỏi mây)
varying vec3 q;
varying flat int mt;
void vertex() { q = VERTEX; mt = int(COLOR.g * 255.0 / 32.0); }
float h1(float x) { return fract(sin(x * 91.7) * 43758.5); }
void fragment() {
	if (q.y > show + 0.25 * (texture(noise, q.xy * 0.8).r - 0.5)) discard;
	float gone = fade * 1.25 - texture(noise, q.xy * 0.7 + q.z).r * 0.9 - 0.14;
	if (fade < 0.995 && gone < 0.0) discard;
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 ax = normalize((MODEL_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz), ay = normalize((MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	vec3 c;
	if (mt == 0) {
		vec3 p = vec3(q.x * 0.0175 / 0.205, 0.098 + (q.y - 0.1) * 0.227, q.z * 0.1);
		c = steel(p, n, v, ax, ay, 0.37, 1.0) * 0.62;
		// phù văn khắc giữa lưỡi, lửa chạy từ chắn tay lên mũi
		float s = q.y * 4.6, id = floor(s); vec2 g = vec2(q.x / 0.080, (fract(s) - 0.5) * 2.3); float r = 0.0;
		if (abs(g.x) < 1.0 && abs(g.y) < 0.95 && q.y > 0.62 && q.y < 3.0) {
			r = max(step(abs(g.x - (h1(id) - 0.5) * 0.9), 0.13), max(step(abs(g.y - h1(id + 7.0) + 0.5), 0.12), step(abs(g.y + h1(id + 3.0) * 0.9), 0.12) * step(abs(g.x), 0.8)));
			r = max(r, step(abs(length(g - vec2(0.0, 0.15)) - 0.62), 0.09) * step(0.5, h1(id + 5.0)));
		}
		float run = 0.35 + 1.1 * pow(0.5 + 0.5 * sin(q.y * 3.2 - TIME * 7.0), 3.0) + hot * 1.4;
		c = mix(c, c * 0.25, r) + qi * r * run;
		float e = smoothstep(0.72, 1.0, abs(q.x) / (half_at(p.y) / 0.0175 * 0.205));
		c += qi * e * (0.12 + 0.9 * hot);
	} else if (mt == 1) c = cord(vec3(q.x * 0.12, q.y * 0.35, q.z), n, 0.9, 1.0) * 1.5;
	else if (mt == 3) c = qi * (1.4 + hot * 1.5);
	else { c = bronze(q * 0.22 + vec3(0.03, 0.0, 0.0), n, v, ax, ay, 0.4, vec3(0.92, 0.62, 0.27)) * mix(0.25, 1.0, COLOR.r); c += vec3(1.0, 0.75, 0.4) * smoothstep(0.55, 0.75, COLOR.a) * 0.18; }
	c += qi * rim * (0.22 + 0.5 * hot);
	c += qi * smoothstep(0.12, 0.0, gone) * step(fade, 0.995) * 1.5 + qi * smoothstep(0.30, 0.0, show - q.y) * 1.6;
	ALBEDO = c; ALPHA = 1.0;
}
