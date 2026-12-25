shader_type spatial;
// Đốm đèn, lõi linh quang: quầng tròn luôn quay mặt về máy quay. UV -1..1; UV2.x: bán kính (mét); COLOR: màu.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float rays = 0.0;              // 1: tia tỏa quanh lõi
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying float far;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz + (INV_VIEW_MATRIX[0].xyz * UV.x + INV_VIEW_MATRIX[1].xyz * UV.y) * UV2.x;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	far = distance(w, INV_VIEW_MATRIX[3].xyz);
}
void fragment() {
	float r = length(UV), beat = 0.90 + 0.10 * sin(TIME * 1.1 + COLOR.b * 40.0);
	float g = exp(-r * r * 60.0) * 1.6 + exp(-r * 6.0) * 0.55 + 0.16 * exp(-r * 2.4);
	if (rays > 0.0) {
		float a = atan(UV.y, UV.x);
		float n = texture(noise, vec2(abs(a) * 0.9, TIME * 0.012)).r;
		g += smoothstep(0.42, 0.72, n) * exp(-r * 3.2) * 0.55;
	}
	ALBEDO = COLOR.rgb * g * beat * smoothstep(1.0, 0.55, r) * mix(1.0, 0.65, smoothstep(60.0, 220.0, far));
}
