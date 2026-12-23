shader_type spatial;
// Ánh sáng của vật đang bay hắt xuống nền: quầng ấm, đậm ở giữa, gờ đá bắt sáng hơn.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform vec3 tint = vec3(1.0, 0.7, 0.3);
instance uniform float fade = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float n = texture(noise, wp.xz * 0.35).r;
	ALBEDO = tint * pow(max(1.0 - r, 0.0), 1.8) * (0.45 + 0.9 * n) * fade;
}
