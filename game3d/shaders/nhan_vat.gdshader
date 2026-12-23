shader_type spatial;
// Nhân vật dựng từ tranh: một tấm màu duy nhất, áo và tóc bay theo đà chạy.
// COLOR.r = độ bay, COLOR.g = da, COLOR.b = lệch pha
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform float gain = 0.74;
instance uniform vec3 sway = vec3(0.0);
instance uniform vec3 robe = vec3(1.0);   // màu áo
instance uniform float hit = 0.0;         // chớp khi trúng đòn
varying float skin;
void vertex() {
	float w = COLOR.r;
	float t = TIME * 2.1 + COLOR.b * 6.28;
	float speed = length(sway);
	VERTEX += sway * w * 0.040;
	VERTEX += vec3(sin(t) * 0.008, 0.0, cos(t * 0.8) * 0.010) * w;
	VERTEX += NORMAL * sin(t * 3.1 + VERTEX.y * 12.0) * 0.004 * w * min(speed, 7.0);
	VERTEX.y += w * min(speed, 6.0) * 0.010;
	skin = COLOR.g;
}
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	float l = dot(c, vec3(0.333));
	float cloth = smoothstep(0.30, 0.50, l) * smoothstep(0.16, 0.08, max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b))) * (1.0 - skin);
	c *= mix(vec3(1.0), robe, cloth);
	ALBEDO = c * gain;
	EMISSION = vec3(0.9, 0.35, 0.25) * hit * 0.5;
	float dark = 1.0 - smoothstep(0.10, 0.28, dot(c, vec3(0.333)));
	ROUGHNESS = mix(mix(0.85, 0.80, dark), 0.60, skin);
	SPECULAR = mix(mix(0.22, 0.08, dark), 0.30, skin);
	BACKLIGHT = c * mix(0.06, 0.12, skin);
}
