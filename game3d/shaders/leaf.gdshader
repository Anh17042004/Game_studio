shader_type spatial;
// Tán lá vẽ tay: từng chùm lá luôn quay mặt về máy quay nên tán bồng, sáng tối theo khối cả tán chứ không theo từng lá.
// VERTEX: tâm chùm; UV2: góc của chùm; COLOR: r độ rung, g sáng tối trong tán, b ngả màu.
render_mode cull_disabled, specular_disabled, skip_vertex_transform, alpha_to_coverage;
uniform sampler2D tex : filter_linear_mipmap, repeat_disable;
uniform vec3 low : source_color = vec3(0.09, 0.27, 0.23);
uniform vec3 mid : source_color = vec3(0.22, 0.47, 0.27);
uniform vec3 high : source_color = vec3(0.60, 0.74, 0.30);
uniform float cut = 0.42;
uniform float gust = 0.10;
uniform float hang = 0.0;               // 1: dải lá buông thẳng xuống theo trọng lực, không ngả theo máy quay
uniform vec3 pusher = vec3(0.0, -100.0, 0.0);
uniform vec4 blast = vec4(0.0);        // gió tạt từ một điểm: x, z, độ mạnh, nhịp
uniform vec4 eye = vec4(0.0);          // máy quay lùi xa ngắm chiêu: xyz là chỗ máy, w là mức vén tán cây
uniform vec3 watch = vec3(0.0);        // người đang được ngắm
varying vec3 tone;
varying vec3 at;
varying float ash;                      // Kiếm Trủng: lá ngả bạc theo sương, không rực xanh
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float size = length(MODEL_MATRIX[1].xyz);
	float s = sin(TIME * 1.3 + w.x * 0.35 + w.z * 0.27) + 0.5 * sin(TIME * 2.9 + w.x * 1.7);
	vec3 d = vec3(s * gust, s * gust * 0.25, s * gust * 0.6);
	if (blast.z > 0.0) {
		vec2 o = w.xz - blast.xy;
		float l = length(o);
		d.xz += o / max(l, 1.0) * blast.z * (0.75 + 0.35 * sin(blast.w * 9.0 - l * 0.22 + w.y * 0.5));
		d.y -= blast.z * 0.25;
	}
	at = w + d * COLOR.r + vec3(0.0, UV2.y * size * hang, 0.0);
	ash = smoothstep(-88.0, -102.0, w.x) * smoothstep(150.0, 120.0, abs(w.z));
	float r = sin(TIME * 1.9 + w.x * 2.1 + w.y * 1.3) * 0.05;
	vec2 q = UV2 * size;
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz + vec3(q.x - q.y * r * (1.0 - hang), (q.y + q.x * r) * (1.0 - hang), 0.0);
	vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	tone = vec3(COLOR.g, n.y * 0.5 + 0.5, COLOR.b);
}
void fragment() {
	if (blast.z > 0.0 && length(VERTEX) < 15.0) discard;      // máy quay phim bay qua tán cây thì lá không che ống kính
	if (eye.w > 0.0 && at.y > watch.y - 0.5) {
		vec3 ax = watch - eye.xyz;
		float far = length(ax);
		float s = dot(at - eye.xyz, ax) / far;
		float off = length(at - eye.xyz - ax / far * s);
		float open = eye.w * smoothstep(far + 3.0, far - 2.0, s) * smoothstep(1.35, 0.85, off / (3.5 + 0.42 * max(s, 0.0)));
		if (open > 0.02 + 0.96 * fract(52.9829 * fract(dot(FRAGCOORD.xy, vec2(0.06711, 0.00584))))) discard;
	}
	vec4 t = texture(tex, UV);
	float k = tone.x * 0.62 + tone.y * 0.34 + (t.r - 0.72) * 0.68 + (t.g - 0.5) * 0.12;
	vec3 c = mix(low, mid, smoothstep(0.18, 0.56, k));
	c = mix(c, high, smoothstep(0.52, 1.0, k));
	c = mix(c, vec3(dot(c, vec3(0.30, 0.52, 0.18))) * vec3(0.44, 0.53, 0.50), ash * 0.85);
	ALBEDO = c * (0.93 + 0.16 * tone.z);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = cut * 0.9;
	ALPHA_ANTIALIASING_EDGE = cut;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(tex, 0));
	NORMAL = normalize(NORMAL);
	ROUGHNESS = 1.0;
}
void light() {
	float l = dot(NORMAL, LIGHT);
	float r = mix(smoothstep(-0.55, 0.85, l), smoothstep(-0.05, 0.22, l), 0.40);
	float rim = pow(max(dot(-VIEW, LIGHT), 0.0), 3.0) * mix(0.42, 0.10, ash);          // nắng xuyên qua lá khi nhìn ngược sáng
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * (r + rim) * (LIGHT_IS_DIRECTIONAL ? mix(0.60, 1.0, ATTENUATION) : ATTENUATION);
}
