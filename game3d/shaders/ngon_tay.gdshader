shader_type spatial;
// Ngón tay diệt thế: da đá đen ánh đồng, vân tay, móng, mạch linh hỏa tím vàng chạy về đầu ngón. COLOR.r: 0 da, 0.5 móng, 1 bụng ngón; COLOR.g dọc ngón.
render_mode cull_back;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 vein : source_color = vec3(0.72, 0.30, 1.0);
instance uniform float hot = 0.0;
instance uniform float fade = 1.0;
varying vec3 q;
void vertex() { q = VERTEX; }
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	float a = atan(q.x, q.z), v = COLOR.g;
	float n = texture(noise, vec2(a * 0.32, q.y * 1.1)).r, n2 = texture(noise, vec2(a * 1.1 + 0.3, q.y * 4.0)).r;
	float nail = smoothstep(0.40, 0.50, COLOR.r) * smoothstep(0.62, 0.52, COLOR.r), pad = smoothstep(0.75, 1.0, COLOR.r);
	// vân tay: những vòng cong quanh bụng ngón
	float ridge = 0.5 + 0.5 * sin(length(vec2(q.x * 1.2, q.y - 0.055)) * 620.0 + n * 9.0);
	vec3 c = mix(vec3(0.25, 0.20, 0.27), vec3(0.62, 0.52, 0.55), n * 0.6 + n2 * 0.4);
	c = mix(c, c * (0.62 + 0.75 * ridge), pad * smoothstep(0.24, 0.10, v));
	c = mix(c, vec3(0.44, 0.35, 0.34) * (0.7 + 0.5 * n2), nail);
	float crease = smoothstep(0.55, 0.9, COLOR.b);
	c *= 1.0 - 0.80 * crease;
	float crack = smoothstep(0.016, 0.0, abs(n - 0.50)) * smoothstep(0.44, 0.62, texture(noise, vec2(a * 0.16 + 0.7, q.y * 0.6)).r);
	float run = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(v * 16.0 + TIME * 5.0), 3.0);
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = c;
	ROUGHNESS = mix(0.62, 0.30, nail);
	SPECULAR = 0.15;
	vec3 fire = mix(vein, vec3(1.0, 0.72, 0.36), smoothstep(0.5, 0.0, v));
	EMISSION = fire * crack * (1.0 - nail) * (0.7 * run + 1.7 * hot) + vein * f * (0.18 + 0.35 * hot) * smoothstep(1.0, 0.7, v) + vec3(1.0, 0.55, 0.25) * hot * smoothstep(0.13, 0.0, v) * 0.6 + c * 0.35;
	ALPHA_HASH_SCALE = 1.0;
	if (hash(floor(FRAGCOORD.xy)) > fade) { discard; }
}
