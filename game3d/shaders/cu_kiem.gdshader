shader_type spatial;
// Lớp phủ của kiếm khổng lồ: hàng phù văn chạy dọc thân, sống kiếm sáng, viền linh quang.
render_mode blend_add, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.76, 0.36);
instance uniform float fade = 1.0;
varying vec3 lp;
float h(float x) { return fract(sin(x * 91.7) * 43758.5); }
void vertex() { lp = VERTEX; }
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	float blade = step(0.11, lp.y);
	float v = lp.y * 30.0, id = floor(v);
	vec2 c = vec2(lp.x / 0.0085, (fract(v) - 0.5) * 2.4);
	float g = 0.0;
	if (abs(c.x) < 1.0 && abs(c.y) < 0.95) {
		g = step(abs(c.x - (h(id) - 0.5)), 0.17) + step(abs(c.y - h(id + 7.0) + 0.5), 0.17) + step(abs(c.y + h(id + 3.0) * 0.9), 0.15) * step(abs(c.x), 0.75);
		g = min(g, 1.0);
	}
	float run = 0.45 + 0.75 * pow(0.5 + 0.5 * sin(lp.y * 9.0 + TIME * 9.0), 4.0);
	float edge = smoothstep(0.010, 0.018, abs(lp.x)) * blade;
	ALBEDO = tint * (g * run * blade * 1.5 + f * 0.8 + edge * 0.28) * fade;
}
