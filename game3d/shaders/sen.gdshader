shader_type spatial;
// Hoa sen nở khép ngay trên card đồ họa. UV2 = (góc cánh, lớp 0 trong .. 2 ngoài). COLOR = màu lớp.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 one : source_color = vec3(1.0, 0.85, 0.5);
uniform float mono = 0.0;
instance uniform float open = 1.0;
instance uniform float hole = 0.0;
instance uniform float fade = 1.0;
varying vec3 hue;
void vertex() {
	float ring = UV2.y;
	float b = mix(0.10 + 0.05 * ring, mix(0.40, 1.32, ring * 0.5), open) + UV.y * mix(-0.35, 0.10, open);
	float l = VERTEX.y * (0.82 + 0.14 * ring);
	vec3 p = vec3(VERTEX.x, l * cos(b) + VERTEX.z * sin(b), 0.10 + 0.05 * ring + hole + l * sin(b) - VERTEX.z * cos(b));
	float c = cos(UV2.x), s = sin(UV2.x);
	VERTEX = vec3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c);
	hue = mix(COLOR.rgb, one, mono);
}
void fragment() {
	float x = abs(UV.x * 2.0 - 1.0), y = UV.y;
	float n = texture(noise, vec2(UV.x * 0.5 + UV2.x, y * 0.6 - TIME * 0.35)).r;
	float vein = 0.75 + 0.25 * sin(UV.x * 46.0 + (UV.x - 0.5) * y * 12.0);
	vec3 c = mix(vec3(1.0, 0.95, 0.84), hue, smoothstep(0.0, 0.55, y));
	c = c * (0.50 + 0.28 * vein + 0.22 * smoothstep(0.35, 0.7, n)) * (0.62 + 0.38 * y + 0.25 * (1.0 - x)) + mix(hue, vec3(1.0), 0.5) * (smoothstep(0.78, 0.98, x) + smoothstep(0.88, 1.0, y)) * 0.55;
	ALBEDO = c * fade; ALPHA = 0.90 * fade;
}
