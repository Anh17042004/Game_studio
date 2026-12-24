shader_type spatial;
// Lá thông và cỏ: ảnh chụp cắt nền, rung theo gió. COLOR.r = độ rung.
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float cut = 0.38;
uniform float gust = 0.10;
uniform vec3 pusher = vec3(0.0, -100.0, 0.0);
uniform vec4 blast = vec4(0.0);        // gió tạt từ một điểm: x, z, độ mạnh, nhịp
varying float shade;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float s = sin(TIME * 1.4 + w.x * 0.35 + w.z * 0.27) + 0.5 * sin(TIME * 3.3 + w.x * 1.7);
	vec3 d = vec3(s * gust, 0.0, s * gust * 0.6);
	vec2 away = w.xz - pusher.xz;
	float k = smoothstep(1.0, 0.2, length(away)) * step(abs(w.y - pusher.y), 1.2);
	d.xz += normalize(away + vec2(0.001)) * k * 0.35;
	if (blast.z > 0.0) {
		vec2 o = w.xz - blast.xy;
		float l = length(o);
		d.xz += o / max(l, 1.0) * blast.z * (0.75 + 0.35 * sin(blast.w * 9.0 - l * 0.22 + w.y * 0.5));
		d.y -= blast.z * 0.25;
	}
	VERTEX += (inverse(MODEL_MATRIX) * vec4(d * COLOR.r, 0.0)).xyz;
	shade = COLOR.g;
}
void fragment() {
	if (blast.z > 0.0 && length(VERTEX) < 15.0) discard;      // máy quay phim bay qua tán cây thì lá không che ống kính
	vec4 t = texture(tex, UV);
	ALBEDO = t.rgb * tint * shade;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = cut;
	BACKLIGHT = t.rgb * tint * 0.35;
	ROUGHNESS = 1.0;
}
