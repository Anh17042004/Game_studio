shader_type spatial;
// Tinh hạch: vạn sao dồn lại thành một vì sao đang cháy. Tấm quay mặt về máy, tâm đặc, quầng và tia sáng quanh nó.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float power = 0.0;    // 0..1 theo mức niệm
instance uniform float fade = 1.0;
instance uniform float tight = 0.0;    // đang nén lại trước khi giáng
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0]), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1]), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = (UV - 0.5) * 8.0;            // 1 = mép tinh hạch
	float r = length(p), a = atan(p.x, p.y) / TAU;
	float z = sqrt(max(1.0 - r * r, 0.0));
	vec2 s = p / (1.0 + z);
	float n = texture(noise, s * 1.7 + vec2(TIME * 0.10, -TIME * 0.16)).r, n2 = texture(noise, s * 4.2 - vec2(TIME * 0.21, TIME * 0.09) + n * 0.25).r;
	float grain = smoothstep(0.30, 0.70, n * 0.45 + n2 * 0.55);
	// mép sao là lưỡi lửa liếm ra, không phải đường tròn của một quả bóng
	float lick = texture(noise, vec2(a * 5.0, r * 0.35 - TIME * 0.35)).r * 0.6 + texture(noise, vec2(a * 13.0, r * 0.6 - TIME * 0.55)).r * 0.4;
	float ball = smoothstep(1.10, 0.62, r - (lick - 0.5) * 0.75);
	float deep = smoothstep(0.0, 0.95, z + (grain - 0.5) * 0.30);
	vec3 c = mix(vec3(0.10, 0.30, 1.3), vec3(0.75, 1.55, 3.2), deep);
	c = mix(c, vec3(2.4, 3.2, 4.6), deep * deep * (0.65 + 0.20 * grain));
	float ray = texture(noise, vec2(a * 4.0, TIME * 0.06)).r * 0.55 + texture(noise, vec2(a * 11.0, 0.4 - TIME * 0.09)).r * 0.45;
	float out_ = max(r - 0.95, 0.0);
	float halo = exp(-out_ * mix(2.2, 1.3, power)) * 0.55;
	float spike = smoothstep(0.46, 0.80, ray) * exp(-out_ * mix(1.9, 0.9, power)) * 0.9;
	// bốn tia dài của một vì sao sáng
	float cross_ = exp(-abs(p.x) * 16.0 / (1.0 + out_)) * exp(-abs(p.y) * 0.95) + exp(-abs(p.y) * 16.0 / (1.0 + out_)) * exp(-abs(p.x) * 0.95);
	vec3 glow = vec3(0.24, 0.46, 1.0) * halo + vec3(0.48, 0.72, 1.0) * spike + vec3(0.75, 0.88, 1.0) * cross_ * (0.35 + 0.5 * tight);
	glow *= smoothstep(4.0, 2.2, r);
	float k = fade * (0.8 + 0.35 * tight);
	ALBEDO = (c * ball + glow * (1.0 - ball)) * k;
	ALPHA = ball * fade;
}
