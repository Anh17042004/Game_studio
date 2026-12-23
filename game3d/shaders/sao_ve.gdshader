shader_type spatial;
// Vạn sao rời chỗ trên vòm trời, kéo vệt cong xuống rồi xoáy vào một điểm. Cả đường bay tính trong vertex nên vạn sao vẫn nhẹ.
// INSTANCE_CUSTOM = (góc, độ cao, khoảng cách, pha), COLOR.r = hạt giống
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 at = vec3(0.0);
uniform float flow = 0.0;       // quãng đường sao đã đi
uniform float gate = 1.0;       // bao nhiêu phần sao đã lên đường
uniform float fade = 1.0;
uniform float heart = 1.0;      // bán kính tinh hạch
uniform float dots = 0.0;       // 1: hạt sao, 0: vệt sao
varying vec2 q;
varying flat vec3 tone;
varying float lit;
vec3 path(vec4 k, float p) {
	float u = 1.0 - p;
	float r = heart * 0.7 + k.z * pow(u, 1.55);
	float a = k.x + 2.3 * p * p + 0.5 * p;
	return at + vec3(sin(a) * r, k.y * pow(u, 2.1) + sin(k.x * 7.0) * heart * 0.35, cos(a) * r);
}
void vertex() {
	vec4 k = INSTANCE_CUSTOM;
	float id = COLOR.r;
	float p = fract(k.w + flow * (0.75 + 0.5 * fract(id * 17.0)));
	float len = mix(0.07, 0.20, fract(id * 31.0)) * smoothstep(0.0, 0.25, p);
	float s = clamp(p - (1.0 - VERTEX.y) * len * (1.0 - dots), 0.0, 1.0);
	vec3 w = path(k, s);
	vec3 v = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	vec3 e = (VIEW_MATRIX * vec4(path(k, min(s + 0.004, 1.0)), 1.0)).xyz;
	float size = mix(0.55, 1.6, pow(fract(id * 53.0), 5.0));
	float wide = max(0.050, -v.z * 0.00155) * size;
	if (dots > 0.5) {
		v.xy += VERTEX.xy * wide * 2.6;
		q = VERTEX.xy;
	} else {
		vec3 side = normalize(cross(e - v + vec3(0.00001), v));
		v += side * VERTEX.x * wide * mix(0.35, 1.0, VERTEX.y);
		q = VERTEX.xy;
	}
	float u = 1.0 - s;
	lit = step(fract(id * 7.3), gate) * smoothstep(0.0, 0.10, p) * mix(0.42, 1.0, smoothstep(0.03, 0.40, u)) * fade * mix(0.45, 1.25, fract(id * 91.0));
	float h = fract(id * 11.0);
	tone = h < 0.62 ? vec3(0.42, 0.66, 1.0) : (h < 0.84 ? vec3(0.80, 0.90, 1.0) : (h < 0.94 ? vec3(1.0, 0.80, 0.48) : vec3(0.70, 0.52, 1.0)));
	VERTEX = (inverse(MODELVIEW_MATRIX) * vec4(v, 1.0)).xyz;
	POSITION = PROJECTION_MATRIX * vec4(v, 1.0);
}
void fragment() {
	float b;
	if (dots > 0.5) b = pow(clamp(1.0 - length(q), 0.0, 1.0), 2.0) * 1.3;
	else b = (1.0 - q.x * q.x) * pow(q.y, 2.2);
	ALBEDO = mix(tone, vec3(1.0), 0.55 * smoothstep(0.86, 1.0, q.y) * (1.0 - dots)) * b * lit;
}
