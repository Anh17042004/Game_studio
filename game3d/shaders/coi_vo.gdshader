shader_type spatial;
// Một cõi bị đấm vỡ: từng mảnh mang đúng bức tranh của cõi ấy, văng về phía trước theo hình nón.
// UV: chỗ của điểm trên cửa; UV2: tâm mảnh; COLOR: hai số ngẫu nhiên, độ gần mép, số thứ ba.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
#include "coi.gdshaderinc"
instance uniform float kind = 0.0;     // nhỏ hơn 0: mỗi mảnh một cõi
instance uniform float t = 0.0;        // giây kể từ lúc bị đấm
instance uniform float power = 1.0;
varying flat vec3 rnd;
varying float gone;
varying float glint;
mat3 turn(vec3 a, float x) {
	float c = cos(x), s = sin(x), d = 1.0 - c;
	return mat3(vec3(a.x*a.x*d+c, a.x*a.y*d+a.z*s, a.x*a.z*d-a.y*s), vec3(a.x*a.y*d-a.z*s, a.y*a.y*d+c, a.y*a.z*d+a.x*s), vec3(a.x*a.z*d+a.y*s, a.y*a.z*d-a.x*s, a.z*a.z*d+c));
}
void vertex() {
	rnd = COLOR.rga;
	vec3 mid = vec3(UV2 * 2.7, 0.0);
	float r = length(UV2);
	float x = max(t - r * 0.09, 0.0);
	vec3 v = vec3(UV2 / max(r, 0.05) * (5.0 + 6.5 * rnd.x) * (1.45 - 0.7 * r), (20.0 - 13.0 * r) * (0.35 + 0.9 * rnd.y)) * power;
	float run = (1.0 - exp(-2.4 * x)) / 2.4;
	vec3 ax = normalize(vec3(rnd.x - 0.5, rnd.z - 0.5, rnd.y - 0.5) + 0.001);
	mat3 m = turn(ax, x * (5.0 + 11.0 * rnd.z));
	gone = smoothstep(0.55 + 0.35 * rnd.y, 1.05 + 0.35 * rnd.y, x);
	VERTEX = m * (VERTEX - mid) * (1.0 - gone) + mid + v * run - vec3(0.0, 3.2 * x * x, 0.0);
	NORMAL = m * vec3(0.0, 0.0, 1.0);
	glint = pow(abs(normalize(NORMAL).y * 0.6 + normalize(NORMAL).x * 0.8), 14.0) * step(0.001, x);
}
void fragment() {
	int k = kind < 0.0 ? int(rnd.z * 5.99) : int(kind + 0.5);
	vec2 p = UV * 2.0 - 1.0; p.y = -p.y;
	vec3 hi = HI[k];
	float edge = smoothstep(0.30, 0.0, COLOR.b);
	float rim = step(0.86, length(p));
	vec3 c = mix(realm(k, p, vec2(0.0), TIME) * 1.15, hi * 0.16 + (hi * 0.8 + 0.35) * frame(p, TIME), rim);
	float hot = exp(-t * 5.0);
	c += (hi * 0.9 + 0.25) * edge * (0.55 + 0.7 * hot) + (hi + 0.6) * glint * 0.7 + hi * hot * 0.12;
	ALBEDO = c * (1.0 - gone * 0.5);
	ALPHA = 1.0;
}
