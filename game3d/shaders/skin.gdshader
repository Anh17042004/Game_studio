shader_type spatial;
// Da: ảnh chụp thật, ánh sáng ngấm nhẹ ở vùng khuất nên không bị khối nhựa. Chân tóc tô sẵn trên da đầu.
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D skin : source_color, filter_linear_mipmap;
uniform vec3 tone : source_color = vec3(1.0);
uniform vec3 hair_color : source_color = vec3(0.02, 0.017, 0.017);
uniform vec3 lip : source_color = vec3(0.75, 0.42, 0.40);
varying vec3 op;
varying float hair;
void vertex() { op = VERTEX; hair = COLOR.r; }
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
void fragment() {
	vec3 c = texture(skin, UV).rgb * tone;
	float strand = h(floor(vec2(UV.x * 420.0, UV.y * 60.0)));
	float k = smoothstep(0.35, 0.75, hair + (strand - 0.5) * 0.35);
	ALBEDO = mix(c, hair_color, k);
	ROUGHNESS = mix(0.58, 0.8, k);
	SPECULAR = mix(0.32, 0.1, k);
}
void light() {
	float n = dot(NORMAL, LIGHT);
	vec3 wrap = clamp((vec3(n) + vec3(0.42, 0.22, 0.16)) / (1.0 + vec3(0.42, 0.22, 0.16)), 0.0, 1.0);
	float sh = mix(ATTENUATION, 1.0, 0.12);
	DIFFUSE_LIGHT += wrap * sh * LIGHT_COLOR / PI;
	vec3 hv = normalize(VIEW + LIGHT);
	float p = mix(90.0, 14.0, ROUGHNESS);
	SPECULAR_LIGHT += pow(max(dot(NORMAL, hv), 0.0), p) * 0.10 * SPECULAR_AMOUNT * LIGHT_COLOR * ATTENUATION * max(n, 0.0);
}
