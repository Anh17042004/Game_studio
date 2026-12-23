shader_type spatial;
// Quầng nổ sáng lúc hoán hình: lõi trắng, tia dài, vành khí nở ra. age 0..1.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float age = 0.0;
uniform float ring = 1.0;
uniform vec3 tint = vec3(0.22, 0.66, 1.0);
uniform vec3 heart = vec3(0.78, 0.95, 1.0);
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p), a = atan(p.x, p.y) / TAU;
	float ray = texture(noise, vec2(a * 3.0, 0.15 + age * 0.12)).r * 0.6 + texture(noise, vec2(a * 9.0, 0.6 - age * 0.2)).r * 0.4;
	float grow = 0.25 + 0.75 * sqrt(age);
	float core = exp(-r * r * 26.0 / (grow * grow)) * 1.5;
	float rays = smoothstep(0.45, 0.85, ray) * exp(-r * 3.4 / grow) * 1.5;
	float rim = smoothstep(0.10, 0.0, abs(r - grow * 0.86) - 0.02 * ray) * 0.55 * (0.4 + ray);
	float life = smoothstep(0.0, 0.07, age) * pow(1.0 - age, 1.6);
	ALBEDO = (heart * core + tint * (rays + rim * ring * (1.0 - age))) * life * smoothstep(1.0, 0.8, r);
}
