shader_type spatial;
// Họng Thao Thiết: vực xoáy nuốt lửa, càng vào trong càng tối. Vẽ trên tấm phẳng đặt sau hàm răng.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 fire = vec3(1.0, 0.34, 0.06);
instance uniform float fade = 1.0;
instance uniform float run = 0.0;          // dương là nuốt vào, âm là phun ra
instance uniform float hot = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x) / TAU, l = log(max(r, 0.02));
	float n = texture(noise, vec2(a * 3.0 + l * 0.55 + run * 0.10, l * 0.42 + run * 0.55)).r;
	float m = texture(noise, vec2(a * 8.0 + l * 1.2 + run * 0.20, l * 0.9 + run * 1.0)).r;
	float arm = smoothstep(0.46, 0.78, n * 0.62 + m * 0.38);
	float deep = smoothstep(0.10, 0.75, r);
	vec3 c = mix(vec3(0.010, 0.002, 0.004), fire * 0.32, deep * 0.7) + mix(fire, vec3(1.6, 0.9, 0.35), arm) * arm * (0.25 + deep) * (0.9 + 1.6 * hot);
	c += vec3(1.6, 0.95, 0.40) * exp(-r * r * 9.0) * hot * 1.6;
	ALBEDO = c;
	ALPHA = smoothstep(1.0, 0.86, r) * fade;
}
