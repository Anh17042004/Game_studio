shader_type spatial;
// Bạch hổ từ mẫu có da vẽ sẵn: lông trắng ngà, vằn nâu đen, mắt xanh lạnh, viền bạc ngược sáng, vằn rực khi vận lực.
// UV = da; UV2 = x lúc nghỉ, lớp lông 0..1; COLOR = y / 2.4, (z + 2) / 5, 0, loại (1 lông, 0.08 răng lưỡi mắt, 0.04 vuốt, 0 ngọn vuốt).
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_disabled, fog_disabled;
uniform sampler2D skin : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 aura : source_color = vec3(0.38, 0.74, 1.0);
uniform vec3 moon = vec3(0.0, 0.62, 0.78);
uniform float night = 0.0;              // 1 là hắc hổ: lông đen, vằn lửa
instance uniform float fade = 1.0;
instance uniform float power = 0.0;
varying vec3 q;
varying float lay;
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
void vertex() {
	q = vec3(UV2.x, COLOR.r * 2.4, COLOR.g * 5.0 - 2.0);
	lay = UV2.y;
	float face = smoothstep(-0.92, -1.08, q.z);
	float ruff = smoothstep(-0.55, -0.80, q.z) * (1.0 - face);
	float low = smoothstep(0.10, 0.35, q.y);
	float len = (0.014 + 0.030 * ruff + 0.018 * smoothstep(0.95, 0.70, q.y) * step(0.62, q.y)) * mix(1.0, 0.35, face) * mix(0.3, 1.0, low);
	float gust = sin(TIME * 6.0 + q.z * 5.0 + q.y * 3.0) * 0.4;
	VERTEX += (NORMAL * 0.8 + vec3(gust * ruff, -0.5, 0.8) * lay) * len * lay;
}
void fragment() {
	vec4 t = texture(skin, UV);
	float fur = step(0.11, COLOR.a), claw = 1.0 - step(0.06, COLOR.a), tip = 1.0 - step(0.02, COLOR.a);
	if (claw < 0.5 && t.a < 0.45) discard;
	float n = texture(noise, q.zy * 0.55 + q.x * 0.3).r;
	if (lay > 0.01) {
		vec2 cell = UV * 520.0;
		float px = length(fwidth(cell)) * 0.6;
		float strand = mix(hash(floor(cell)), n, smoothstep(0.6, 1.4, px));
		if (lay > 0.10 + strand * 0.85) discard;
	}
	float gone = fade * 1.25 - texture(noise, q.zy * 0.9 + vec2(q.x * 0.6, -TIME * 0.10)).r * 0.9 - 0.12;
	if (gone < 0.0 && fade < 0.995) discard;
	vec3 c = t.rgb;
	float light = dot(c, vec3(0.34, 0.33, 0.33));
	float stripe = fur * smoothstep(0.30, 0.10, light);
	c *= mix(1.0, mix(0.80, 1.06, lay), fur);
	if (night > 0.5) c = mix(c, mix(vec3(0.080, 0.072, 0.096) * (0.45 + 1.7 * light), vec3(0.34, 0.090, 0.022), stripe), fur);
	vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	// tối dưới bụng và mặt trong chân
	float ao = 1.0 - 0.32 * smoothstep(0.98, 0.70, q.y) * smoothstep(0.34, 0.18, abs(q.x)) * step(-0.95, q.z);
	c *= ao;
	float back = pow(1.0 - ndv, 2.6) * smoothstep(-0.25, 0.75, dot(wn, moon));
	vec3 em = c * mix(0.34, 0.60, clamp(wn.y * 0.5 + 0.5, 0.0, 1.0)) * vec3(0.92, 0.97, 1.06) * (1.0 + 1.3 * power);
	em += vec3(0.70, 0.85, 1.0) * back * (0.42 + 0.45 * power) * (1.0 - 0.8 * stripe) * ao;
	em += aura * (stripe * (1.0 - stripe) * 4.0 * 0.45 * power + stripe * 0.06 * power);
	em += aura * smoothstep(0.16, 0.0, gone) * 2.0 * step(fade, 0.995);
	if (night > 0.5) {                    // vằn như than hồng cháy âm ỉ, gầm lên thì rực
		float ember = texture(noise, q.zy * 1.3 + vec2(q.x, -TIME * 0.16)).r;
		em = em * vec3(0.62, 0.50, 0.52) + stripe * vec3(1.0, 0.30, 0.045) * (0.10 + 0.9 * smoothstep(0.35, 0.75, ember)) * (0.55 + 1.7 * power);
	}
	// mắt: ô tròn riêng trên tấm da, đổi sang xanh băng
	if (fur < 0.5 && claw < 0.5 && UV.x > 0.485 && UV.x < 0.58) {
		c = vec3(light) * vec3(0.25, 0.75, 1.0) * 1.3;
		if (night > 0.5) c = c.bgr;
		em = c * (1.2 + 2.2 * power);
	}
	if (claw > 0.5) {
		c = mix(vec3(0.50, 0.49, 0.47), vec3(0.86, 0.92, 0.96), tip);
		vec3 hot = night > 0.5 ? vec3(1.0, 0.45, 0.12) : vec3(0.45, 0.85, 1.0);
		em = c * 0.3 + hot * (tip * (0.25 + 1.5 * power) + 0.15 * power);
	}
	ALBEDO = c * 0.88;
	ROUGHNESS = 1.0;
	EMISSION = em;
}
