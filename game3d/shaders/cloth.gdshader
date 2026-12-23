shader_type spatial;
// Vải: hoa văn dệt từ ảnh chụp, đung đưa theo đà di chuyển và gió. COLOR.r = độ bay, COLOR.g = viền áo, COLOR.b = lệch pha.
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D weave : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D weave_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.8);
uniform vec3 trim : source_color = vec3(0.1, 0.15, 0.3);
uniform float tile = 6.0;
uniform float weave_gain = 1.0;
uniform float stitch_at = 0.056;
uniform float stitch = 0.0; // hoa văn thêu chỉ vàng
uniform float weave_mix = 0.45;
uniform float rough = 0.88;
instance uniform vec3 sway = vec3(0.0);
void vertex() {
	float w = COLOR.r;
	float t = TIME * 2.3 + COLOR.b * 6.28;
	float speed = length(sway);
	VERTEX += sway * w * 0.045;
	VERTEX += vec3(sin(t) * 0.010, 0.0, cos(t * 0.8) * 0.012) * w;
	VERTEX += NORMAL * sin(t * 3.1 + VERTEX.y * 14.0) * 0.007 * w * speed;
	VERTEX.y += w * min(speed, 6.0) * 0.012;
}
void fragment() {
	vec2 uv = UV * tile;
	vec3 tex = texture(weave, uv).rgb;
	float l = dot(tex, vec3(0.333));
	vec3 c = mix(tint, trim, step(0.5, COLOR.g));
	c = mix(vec3(0.62, 0.62, 0.59), c, step(0.5, COLOR.a));
	ALBEDO = c * mix(1.0, min(l * weave_gain, 1.25), weave_mix);
	// chỉ vàng: lấy hoa văn gấm, nổi ở viền, gấu áo, cửa tay
	float th = stitch * smoothstep(stitch_at, stitch_at + 0.012, texture(weave, UV * 2.4).g) * step(0.5, COLOR.a);
	th *= max(step(0.5, COLOR.g), smoothstep(0.35, 0.60, COLOR.r));
	ALBEDO = mix(ALBEDO, vec3(0.42, 0.30, 0.13), th * 0.8);
	METALLIC = th * 0.5;
	NORMAL_MAP = texture(weave_n, uv).rgb;
	NORMAL_MAP_DEPTH = 0.7;
	ROUGHNESS = rough;
	SPECULAR = 0.25;
	if (!FRONT_FACING) { ALBEDO *= 0.55; }
	BACKLIGHT = c * 0.10;
}
