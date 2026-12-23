shader_type spatial;
// Vệt chém: UV.x chạy theo thời gian của nhát kiếm, UV.y từ gốc lưỡi ra mũi.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(0.42, 0.70, 1.0);
uniform float power = 1.5;
uniform float tail = 0.75;
instance uniform float head = 1.0;
instance uniform float fade = 1.0;
float h(float x) { return fract(sin(x * 91.7) * 43758.5); }
float n(float x) { float i = floor(x), f = fract(x); return mix(h(i), h(i + 1.0), f * f * (3.0 - 2.0 * f)); }
void fragment() {
	float d = head - UV.x;
	float a = step(0.0, d) * pow(clamp(1.0 - d / tail, 0.0, 1.0), 1.6);
	a *= smoothstep(0.0, 0.06, UV.x) * smoothstep(1.0, 0.94, UV.x);
	float r = UV.y;
	float body = pow(r, 1.8) * smoothstep(1.0, 0.90, r);
	float streak = 0.45 + 0.75 * n(r * 26.0 + floor(UV.x * 3.0) * 0.0) * n(r * 9.0 + 4.0);
	float edge = smoothstep(0.80, 0.90, r) * smoothstep(1.0, 0.93, r);
	float lead = smoothstep(0.10, 0.0, d) * smoothstep(0.25, 0.8, r) * smoothstep(1.0, 0.95, r);
	ALBEDO = (tint * (body * streak * 0.9 + edge * 1.2) + vec3(0.95, 0.98, 1.0) * (edge * 0.55 + lead * 0.5)) * a * fade * power;
}
