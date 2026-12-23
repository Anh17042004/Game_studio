shader_type spatial;
// Bốn vết cào song song. kind 0: rãnh trên đất, mép còn cháy xanh; 1: vết rách giữa trời, trong là đêm sao.
render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float kind = 0.0;
instance uniform float head = 1.0;
instance uniform float age = 0.0;
void fragment() {
	float x = UV.x, y = UV.y * 2.0 - 1.0;
	vec3 col = vec3(0.0);
	float al = 0.0;
	for (int i = 0; i < 4; i++) {
		float k = float(i) - 1.5;
		float a = 0.05 + 0.045 * abs(k), b = 0.97 - 0.05 * abs(k);
		float u = clamp((x - a) / (b - a), 0.0, 1.0);
		float mid = k * 0.40 + 0.16 * sin(u * 2.6 + 0.2) - 0.10 + (texture(noise, vec2(x * 0.7, float(i) * 0.23)).r - 0.5) * 0.10;
		float w = (kind > 0.5 ? 0.135 : 0.115) * pow(sin(3.14159 * pow(u, 0.75)), 0.8) * (0.75 + 0.5 * texture(noise, vec2(x * 3.0, float(i) * 0.37)).r) * (1.0 - 0.12 * abs(k));
		w *= kind > 0.5 ? smoothstep(0.0, 0.10, head - x * 0.75) * (1.0 - smoothstep(0.55, 1.0, age)) : 1.0;
		float d = abs(y - mid) - w;
		float on = step(x, head) * step(0.004, w);
		float in_ = smoothstep(0.012, -0.012, d) * on;
		float edge = exp(-abs(d) * (kind > 0.5 ? 60.0 : 40.0)) * on * smoothstep(0.0, 0.05, w);
		float halo = exp(-max(d, 0.0) * 9.0) * on * smoothstep(0.0, 0.05, w);
		if (kind > 0.5) {
			float s = texture(noise, vec2(x * 7.0, y * 3.0)).r;
			vec3 sky = mix(vec3(0.015, 0.03, 0.10), vec3(0.10, 0.28, 0.62), smoothstep(0.35, 0.75, texture(noise, vec2(x * 1.4 + TIME * 0.05, y * 0.7)).r)) + vec3(1.0) * smoothstep(0.76, 0.84, s);
			float out_ = 1.0 - smoothstep(0.6, 1.0, age);
			col = mix(col, sky, in_) + (vec3(0.75, 0.93, 1.0) * edge * 1.5 + vec3(0.18, 0.48, 1.0) * halo * 0.30) * out_;
			al = max(al, in_ * out_);
		} else {
			float hot = exp(-age * 7.0), left = 1.0 - smoothstep(0.65, 1.0, age);
			col = mix(col, vec3(0.018, 0.016, 0.015) * left, in_) + (vec3(0.55, 0.85, 1.0) * edge * 1.3 + vec3(0.15, 0.42, 1.0) * halo * 0.35) * hot;
			al = max(al, max(in_ * 0.92, smoothstep(0.05, 0.0, d) * on * 0.35) * left);
		}
	}
	ALBEDO = col;
	ALPHA = al;
}
