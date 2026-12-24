shader_type spatial;
// Hoàng Hà: nước phù sa vàng cuộn thành luống cao, bọt trắng ở sống và hai mép. UV.x tính bằng mét dọc dòng, UV.y ngang dòng.
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float grow = 999.0;    // nước đã chảy tới mét thứ mấy
instance uniform float swell = 1.0;     // dâng cao
instance uniform float hot = 0.0;
instance uniform float fade = 1.0;
varying float tip;
void vertex() {
	float a = sin(UV.x * 0.9 - TIME * 7.0) * 0.16 + sin(UV.x * 2.3 - TIME * 11.0 + UV.y * 5.0) * 0.09;
	float body = smoothstep(0.0, 0.25, UV.y) * smoothstep(1.0, 0.75, UV.y);
	tip = smoothstep(grow, grow - 3.5, UV.x);
	// đầu dòng dựng lên như đầu sóng
	float hx = (UV.x - grow + 2.6) * 0.55, head = exp(-hx * hx);
	VERTEX += (COLOR.rgb * 2.0 - 1.0) * body * (a * swell + 1.1 * head + (swell - 1.0) * 1.1);
}
void fragment() {
	// thớ nước kéo dài theo dòng, bọt chỉ là những vệt mảnh
	float x = UV.x * 0.030 - TIME * 0.42;
	float n = texture(noise, vec2(x, UV.y * 0.85)).r, f = texture(noise, vec2(x * 1.7 + 0.3, UV.y * 2.1 + 0.2)).r, g = texture(noise, vec2(x * 3.4 - TIME * 0.25, UV.y * 1.3 + 0.5)).r;
	float run = n * 0.45 + f * 0.35 + g * 0.20;
	vec3 c = mix(vec3(0.47, 0.32, 0.14), vec3(0.63, 0.46, 0.22), smoothstep(0.34, 0.56, run));
	c = mix(c, vec3(0.80, 0.64, 0.38), smoothstep(0.50, 0.66, run) * 0.5);
	float edge = smoothstep(0.16, 0.0, UV.y) + smoothstep(0.84, 1.0, UV.y);
	float crest = smoothstep(0.10, 0.0, abs(UV.y - 0.26)) + smoothstep(0.10, 0.0, abs(UV.y - 0.74));
	float spray = texture(noise, vec2(UV.x * 0.24 - TIME * 1.5, UV.y * 1.6)).r;
	float foam = smoothstep(0.030, 0.0, abs(f - 0.52)) * 0.7 + smoothstep(0.50, 0.60, spray) * (0.75 * crest + 0.9 * edge) + smoothstep(grow - 3.2, grow - 0.6, UV.x) * smoothstep(0.30, 0.55, f);
	c = mix(c, vec3(1.0, 0.97, 0.88), clamp(foam, 0.0, 1.0) * 0.85);
	// đáy sóng tối và trong hơn, ngọn sóng sáng
	c *= mix(0.62, 1.10, smoothstep(0.0, 0.30, min(UV.y, 1.0 - UV.y)));
	if ((UV.y < 0.10 || UV.y > 0.90) && spray < 0.50) discard;
	if (tip < 0.05 + 0.75 * f) discard;
	if (fade < 0.995 && f * 0.9 + 0.05 > fade) discard;
	NORMAL = normalize(NORMAL + vec3(n - f, 0.0, g - n) * 1.1);
	ALBEDO = c;
	ROUGHNESS = 0.16;
	SPECULAR = 0.75;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = c * (0.24 + 0.30 * hot) + vec3(0.42, 0.50, 0.58) * fres * 0.45 + vec3(1.0, 0.62, 0.18) * hot * smoothstep(0.52, 0.70, run) * 0.35;
}
