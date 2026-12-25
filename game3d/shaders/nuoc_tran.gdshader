shader_type spatial;
// Rèm nước mỏng tràn qua gờ hồ bậc thang: sợi trắng chảy theo sườn đá, hai đầu tan dần. COLOR.r: đậm nhạt; COLOR.b: bậc.
render_mode unshaded, shadows_disabled, cull_back, blend_mix, depth_draw_never;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float along = wp.x * 0.8 + wp.z * 0.12;
	float gate = smoothstep(0.40, 0.62, texture(noise, vec2(wp.x * 0.075, wp.z * 0.02)).r);      // chỗ tràn chỗ không
	float a = texture(noise, vec2(along * 0.9, wp.y * 0.10 + TIME * 0.30)).r, b = texture(noise, vec2(along * 2.3, wp.y * 0.22 + TIME * 0.55)).r;
	float s = a * 0.6 + b * 0.4;
	vec3 t = mix(vec3(0.70, 0.94, 0.80), vec3(0.74, 0.84, 1.0), COLOR.b);
	ALBEDO = mix(t, vec3(1.0), smoothstep(0.44, 0.60, s));
	ALPHA = COLOR.r * mix(0.25, 1.0, gate) * smoothstep(0.32, 0.56, s) * 0.92;
}
