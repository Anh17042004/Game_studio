shader_type spatial;
// Tàn lửa bong ra từ rìa cánh và chóp đuôi, trôi về sau rồi rơi nhẹ. COLOR = bốn số ngẫu nhiên; UV2.x: 0 cánh trái, 1 cánh phải, 2 đuôi.
render_mode cull_disabled, blend_add, depth_draw_never, unshaded, shadows_disabled, fog_disabled;
uniform vec3 pts[20];
uniform vec3 xs[20];
uniform vec3 wing[8];       // mỗi cánh: gốc, khuỷu, cổ cánh, chóp
uniform vec3 back = vec3(0.0, 0.0, 1.0);
uniform float big = 1.0;
uniform float fade = 1.0;
uniform float heat = 0.0;
varying float glow;
varying float warm;
void vertex() {
	vec4 r = COLOR;
	float t = TIME * (0.30 + 0.35 * r.g) + r.r * 7.0, age = fract(t);
	float h = fract(sin(floor(t) * 12.9 + r.b * 78.2) * 437.5), g = fract(h * 17.31 + r.a);
	vec3 p;
	if (UV2.x < 1.5) {
		int o = int(UV2.x + 0.5) * 4;
		float f = pow(h, 0.65) * 2.999;
		int i = int(f);
		p = mix(wing[o + i], wing[o + i + 1], fract(f)) + back * big * (i == 2 ? 0.2 : 1.5 + 0.9 * g) * (i == 2 ? 1.0 - fract(f) + g : 1.0);
	} else {
		float f = (0.30 + 0.69 * h) * 18.99;
		int i = int(f);
		p = mix(pts[i], pts[i + 1], fract(f)) + mix(xs[i], xs[i + 1], fract(f)) * (g - 0.5) * 4.4 * h * big;
	}
	vec3 way = vec3(r.r, r.g, r.b) - 0.5;
	p += (back * 0.9 + way * 1.1) * age * big;
	p.y += (0.35 * age - 1.15 * age * age) * big * (0.5 + r.a);
	p += vec3(sin(age * 9.0 + r.g * 6.3), 0.0, cos(age * 7.0 + r.b * 6.3)) * 0.16 * big * age;
	glow = smoothstep(0.0, 0.08, age) * pow(1.0 - age, 1.3) * (0.7 + 0.3 * sin(TIME * 21.0 + r.r * 60.0));
	warm = 1.0 - age;
	float size = (0.034 + 0.070 * r.g * r.g) * big * (1.0 - 0.5 * age);
	VERTEX = p + (INV_VIEW_MATRIX[0].xyz * (UV.x - 0.5) + INV_VIEW_MATRIX[1].xyz * (UV.y - 0.5)) * 2.0 * size;
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float k = smoothstep(1.0, 0.0, d);
	ALBEDO = mix(vec3(1.0, 0.20, 0.03), vec3(1.0, 0.74, 0.34), warm * k) * k * (0.6 + k) * glow * fade * (1.7 + 0.8 * heat);
}
