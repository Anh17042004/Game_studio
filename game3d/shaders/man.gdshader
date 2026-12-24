shader_type spatial;
// Đổi cả khung hình: tranh thủy mặc, thời gian đứng, đêm sao, đêm đen. Vẽ trước mọi hiệu ứng trong suốt nên chiêu vẫn giữ màu.
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D scr : hint_screen_texture, filter_linear;
uniform sampler2D dep : hint_depth_texture, filter_nearest;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float ink = 0.0;
uniform float still = 0.0;
uniform float stars = 0.0;
uniform float haze = 1.0;               // độ đặc của dải ngân hà
uniform float night = 0.0;
uniform float blind = 0.0;
uniform float red = 0.0;
uniform float flash = 0.0;
uniform float storm = 0.0;
uniform vec3 flash_tint = vec3(0.32, 0.42, 0.60);
uniform float dome = 0.0;              // vòm trời chuyển sắc và sương theo độ cao
uniform vec3 sun_dir = vec3(0.0, 1.0, 0.0);
uniform float sun_k = 0.0;             // ánh vàng tỏa từ một hướng trên trời
uniform vec4 pull_at = vec4(0.0, 0.0, 0.0, 1.0);   // tâm hút trong cảnh và bán kính
uniform float pull_k = 0.0;
uniform vec4 fire = vec4(0.0, 0.0, 0.0, 14.0);     // ánh lửa tỏa từ một chỗ trong cảnh: tâm và tầm lan
uniform float fire_k = 0.0;
uniform vec3 fire_c = vec3(1.0, 0.30, 0.065);
uniform vec4 fire2 = vec4(0.0, 0.0, 0.0, 14.0);    // ánh của bên kia khi hai chiêu đấu nhau
uniform float fire2_k = 0.0;
uniform vec3 fire2_c = vec3(0.9, 0.12, 0.3);
uniform vec3 land = vec3(0.26, 0.32, 0.55);        // đêm sao phủ lên cảnh vật
uniform vec3 far_tint = vec3(0.050, 0.068, 0.105);
uniform vec3 cast = vec3(0.42, 0.50, 0.66);
void vertex() { POSITION = vec4(VERTEX.xy, 0.5, 1.0); }
float lum(vec2 u) { return dot(textureLod(scr, u, 0.0).rgb, vec3(0.3, 0.55, 0.15)); }
float h3(vec3 p) { return fract(sin(dot(p, vec3(12.98, 78.23, 37.71))) * 43758.5); }
void fragment() {
	vec2 u = SCREEN_UV;
	if (pull_k > 0.0) {
		vec4 q = PROJECTION_MATRIX * VIEW_MATRIX * vec4(pull_at.xyz, 1.0);
		if (q.w > 1.0) {
			vec2 o = q.xy / q.w * 0.5 + 0.5, asp = vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
			vec2 e = (u - o) * asp;
			float rr = length(e) / (pull_at.w * PROJECTION_MATRIX[1][1] / q.w * 0.5);
			float g = pow(clamp(1.0 - rr, 0.0, 1.0), 2.0) * smoothstep(0.0, 0.25, rr) * pull_k;
			float an = g * 2.4 + g * 0.35 * sin(rr * 22.0 - TIME * 9.0);
			e = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an))) * e * (1.0 + g * 0.9);
			u = clamp(o + e / asp, vec2(0.002), vec2(0.998));
		}
	}
	vec3 c = textureLod(scr, u, 0.0).rgb;
	float z = textureLod(dep, u, 0.0).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(u * 2.0 - 1.0, z * 2.0 - 1.0, 1.0);
	float d = clamp(-v.z / v.w, 0.0, 700.0);
	if (d < 0.01) d = 700.0;
	float l = lum(u);
	vec3 raw = c;
	if (still > 0.0) {
		vec3 g = vec3(l) * vec3(0.78, 0.92, 1.08) * 1.05;
		c = mix(c, g, still * 0.92);
	}
	if (stars > 0.0) {
		vec3 w = normalize((INV_VIEW_MATRIX * vec4(v.xyz / v.w, 0.0)).xyz);
		float sky = smoothstep(260.0, 420.0, d);
		vec3 q = w * 90.0, id = floor(q);
		float r = h3(id);
		float s = step(0.965, r) * smoothstep(mix(0.10, 0.36, pow(fract(r * 977.0), 4.0)), 0.0, length(fract(q) - 0.5)) * 1.3 * (0.6 + 0.4 * sin(TIME * 4.0 + r * 900.0));
		float band = dot(w, normalize(vec3(0.62, 0.62, 0.48)));
		float n = texture(noise, w.xz / (abs(w.y) + 0.35) * 0.35).r;
		float milk = exp(-band * band * 14.0) * smoothstep(0.25, 0.75, n) * haze;
		vec3 deep = vec3(0.012, 0.018, 0.055) + vec3(0.05, 0.07, 0.16) * haze * smoothstep(0.3, 0.8, texture(noise, w.xz / (abs(w.y) + 0.35) * 0.22 + 0.4).r) + vec3(0.30, 0.24, 0.55) * milk + vec3(0.55, 0.70, 1.0) * milk * milk * 0.6 + vec3(s);
		vec3 dim = c * land;
		if (fire_k > 0.0) {
			vec3 fp = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
			dim += (raw + 0.010) * fire_c * fire_k * exp(-length(fp - fire.xyz) / fire.w);
		}
		c = mix(c, mix(dim, deep, sky), stars);
	}
	if (night > 0.0) {
		vec3 k = vec3(l) * vec3(0.16, 0.10, 0.26);
		k *= mix(1.0, smoothstep(14.0, 8.0, d), blind);
		c = mix(c, k, night * smoothstep(5.0, 15.0, d));
	}
	if (storm > 0.0) {
		// giông phủ: cảnh vật chìm tối và xanh lạnh, chỉ thứ sáng mới còn nổi
		float keep = smoothstep(0.42, 0.85, max(l, c.b * 0.9));
		float far = smoothstep(18.0, 90.0, d);
		vec3 k = mix(c, vec3(l), 0.45) * cast * mix(0.95, 0.62, far);
		k = mix(k, far_tint, far * 0.62);
		c = mix(c, mix(k, c, keep * (1.0 - far)), storm * smoothstep(2.0, 9.0, d));
		if (dome > 0.0) {
			vec3 w = normalize((INV_VIEW_MATRIX * vec4(v.xyz / v.w, 0.0)).xyz);
			float sky = smoothstep(420.0, 600.0, d), wy = INV_VIEW_MATRIX[3].y + w.y * d;
			float sc = pow(max(dot(w, sun_dir), 0.0), 22.0) * sun_k;
			vec3 gold = vec3(1.0, 0.66, 0.32);
			vec3 grad = mix(vec3(0.165, 0.190, 0.235), vec3(0.016, 0.026, 0.060), smoothstep(0.05, 0.80, w.y)) + gold * sc * 0.30;
			float hz = smoothstep(35.0, 230.0, d) * exp(-max(wy, 0.0) / 34.0) * (1.0 - sky);
			c = mix(c, grad, sky * dome * smoothstep(0.0, 0.30, storm));
			c = mix(c, vec3(0.125, 0.148, 0.188) + gold * sc * 0.40, hz * 0.70 * dome * storm);
			c += c * gold * sc * 0.65 * (1.0 - sky);
		}
		if (fire_k > 0.0) {
			vec3 fp = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
			vec3 fd = fp - fire.xyz;
			c += (raw * 1.5 + 0.012) * fire_c * fire_k * exp(-length(fd) / fire.w) * (1.0 - smoothstep(300.0, 420.0, d));
			if (fire2_k > 0.0) c += (raw * 1.5 + 0.012) * fire2_c * fire2_k * exp(-length(fp - fire2.xyz) / fire2.w) * (1.0 - smoothstep(300.0, 420.0, d));
		}
		c += flash_tint * flash * (0.16 + far * 0.30);
	}
	c = mix(c, c * vec3(1.05, 0.42, 0.40), red);
	if (ink > 0.0) {
		vec2 e = 1.2 / VIEWPORT_SIZE;
		float gx = lum(u + vec2(e.x, 0.0)) - lum(u - vec2(e.x, 0.0)), gy = lum(u + vec2(0.0, e.y)) - lum(u - vec2(0.0, e.y));
		float line = smoothstep(0.06, 0.30, length(vec2(gx, gy)));
		float n = texture(noise, u * vec2(1.7, 1.0)).r;
		float far = smoothstep(10.0, 130.0, d);
		float t = smoothstep(0.02, 0.62, l + (n - 0.5) * 0.20);
		t = mix(t, 0.50 + 0.50 * t, far * 0.75);
		t *= 1.0 - line * (1.0 - far) * 0.8;
		vec3 p = mix(vec3(0.045, 0.045, 0.055), vec3(0.93, 0.90, 0.83), t) * (0.94 + 0.10 * n);
		c = mix(c, p, ink);
	}
	c = mix(c, vec3(1.0, 0.98, 0.94), flash * (1.0 - storm));
	ALBEDO = c;
}
