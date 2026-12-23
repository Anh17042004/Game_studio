shader_type spatial;
// Tóc: từng sợi dọc theo lọn, ngọn tóc tưa tự nhiên, ánh bóng chạy ngang như tóc thật.
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec3 root_color : source_color = vec3(0.030, 0.024, 0.024);
uniform vec3 tip_color : source_color = vec3(0.070, 0.052, 0.048);
uniform float strand = 26.0;
instance uniform vec3 sway = vec3(0.0);
varying float ph;
varying float cutoff;
varying vec3 along;
float h(float x) { return fract(sin(x * 127.1 + 3.7) * 43758.5); }
void vertex() {
	float w = COLOR.r;
	ph = COLOR.b;
	cutoff = COLOR.g;
	float t = TIME * 1.9 + COLOR.b * 6.28;
	VERTEX += sway * w * 0.04 + vec3(sin(t) * 0.012, 0.0, cos(t * 0.7) * 0.010) * w;
	VERTEX.y += w * min(length(sway), 6.0) * 0.010;
	along = normalize((MODELVIEW_MATRIX * vec4(BINORMAL, 0.0)).xyz);
}
void fragment() {
	float x = UV.x * strand;
	float id = floor(x) + floor(ph * 97.0) * 31.0;
	float a = h(id), b = h(id + 57.0);
	float edge = abs(UV.x - 0.5) * 2.0;
	if (cutoff > 0.05) {
		float len = 0.62 + 0.38 * b - edge * 0.22;
		if (UV.y > len) discard;
	}
	if (edge > 0.80 && a < 0.45) discard;
	float r = abs(fract(x) - 0.5) * 2.0;
	ALBEDO = mix(root_color, tip_color, clamp(UV.y * 0.6 + b * 0.5, 0.0, 1.0)) * (0.75 + a * 0.5) * (1.0 - r * r * 0.35);
	NORMAL = normalize(NORMAL + TANGENT * (a - 0.5) * 0.45);
	ROUGHNESS = 0.6;
	SPECULAR = 0.3;
}
void light() {
	float n = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += clamp((n + 0.3) / 1.3, 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
	vec3 hv = normalize(LIGHT + VIEW);
	float th = dot(normalize(along + NORMAL * 0.12), hv);
	float s = sqrt(max(1.0 - th * th, 0.0));
	SPECULAR_LIGHT += (pow(s, 90.0) * 0.035 + pow(s, 18.0) * 0.012) * ATTENUATION * LIGHT_COLOR * clamp(n + 0.4, 0.0, 1.0);
}
