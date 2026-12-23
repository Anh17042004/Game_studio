shader_type spatial;
// Trận đồ co giật vào tâm: các vành mang quẻ cùng thu nhỏ, kéo theo nan hoa; tới tâm thì lóe. age 0..1.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float back = 0.0;   // 1: bung ngược từ tâm ra
uniform vec3 warm : source_color = vec3(1.0, 0.76, 0.36);
uniform vec3 cold : source_color = vec3(0.45, 0.82, 1.0);
instance uniform float age = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p), a = atan(p.y, p.x) / TAU + 0.5;
	float k = mix(age, 1.0 - age, back);
	float size = max(1.0 - pow(k, 1.7), 0.02);
	float q = r / size;
	float w = 0.016 / size;
	float line = smoothstep(w, 0.0, abs(q - 0.95)) + smoothstep(w, 0.0, abs(q - 0.74)) + 0.7 * smoothstep(w, 0.0, abs(q - 0.40));
	float s = fract(a * 24.0 + k * 1.4);
	float bar = step(0.80, q) * step(q, 0.89) * step(0.18, s) * step(s, 0.82) * (step(0.40, abs(s - 0.5) * 2.0) + step(0.5, fract(floor(a * 24.0 + k * 1.4) * 0.381)));
	float spoke = smoothstep(0.10, 0.0, abs(fract(a * 8.0 - k * 0.6) - 0.5) * q) * step(q, 0.74) * step(0.40, q) * 0.5;
	float drag = smoothstep(1.0, 0.95, q) * 0.0 + smoothstep(0.75, 1.0, fract(a * 40.0)) * smoothstep(1.0 , 0.0, (r - size) * 2.4) * step(size, r) * k * 0.55;
	float core = exp(-r * r * 60.0) * smoothstep(0.45, 0.8, k) * 1.4;
	float life = mix(smoothstep(0.0, 0.12, age) * smoothstep(1.0, 0.85, age), pow(1.0 - age, 1.2), back);
	ALBEDO = (mix(warm, cold, smoothstep(0.35, 1.0, r)) * (line + min(bar, 1.0) * 0.8 + spoke + drag) + vec3(1.0, 0.95, 0.85) * core) * life * smoothstep(1.0, 0.96, r) * 1.15;
}
