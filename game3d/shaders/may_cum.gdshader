shader_type spatial;
// Cụm mây giông quay về camera, che chỗ vật khổng lồ thò ra khỏi trời. INSTANCE_CUSTOM: hạt giống, cỡ, độ tối.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 dark : source_color = vec3(0.12, 0.13, 0.19);
uniform vec3 pale : source_color = vec3(0.50, 0.53, 0.62);
instance uniform float fade = 0.0;
instance uniform float flash = 0.0;
varying flat vec4 k;
void vertex() {
	k = INSTANCE_CUSTOM;
	float a = k.x * TAU + TIME * 0.10 * (k.x - 0.5);
	vec2 v = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy * k.y;
	vec4 c = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0);
	c.xy += v;
	POSITION = PROJECTION_MATRIX * c;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	vec2 u = p * 0.22 + vec2(k.x * 7.3, k.x * 3.1 + TIME * 0.008);
	float n = textureLod(noise, u * 0.55, 2.0).r * 0.72 + textureLod(noise, u * 1.5, 2.0).r * 0.28;
	float n2 = textureLod(noise, u * 0.55 + vec2(0.0, 0.05), 2.0).r * 0.72 + textureLod(noise, u * 1.5 + vec2(0.0, 0.08), 2.0).r * 0.28;
	float d = smoothstep(1.0, 0.30, r + (0.5 - n) * 1.4);
	float lit = smoothstep(0.1, 0.95, 0.50 + (n - n2) * 1.6 - k.z * 0.3);
	ALBEDO = mix(dark, pale, lit) + vec3(0.55, 0.68, 1.0) * flash * (0.25 + 0.5 * n);
	ALPHA = d * fade * 0.95;
}
