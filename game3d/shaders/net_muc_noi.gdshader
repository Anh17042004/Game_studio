shader_type spatial;
// Một nét bút lông: đầu nét đọng mực, thân có thớ lông, cuối nét xước khô rồi vuốt nhọn. head = phần đã vẽ.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
instance uniform float head = 1.0;
instance uniform float fade = 1.0;
void fragment() {
	float x = UV.x, s = UV.y * 2.0 - 1.0;
	s += (texture(noise, vec2(x * 0.45, 0.3)).r - 0.5) * 0.35;      // tay bút hơi run
	float y = abs(s);
	float hair = texture(noise, vec2(x * 0.16, UV.y * 2.3)).r * 0.6 + texture(noise, vec2(x * 0.30 + 0.4, UV.y * 7.0)).r * 0.4;
	float blot = texture(noise, vec2(x * 2.2, UV.y * 0.8)).r;
	float w = sqrt(smoothstep(0.0, 0.10, x)) * (0.55 + 0.35 * exp(-x * 7.0) + 0.22 * sin(x * 3.1)) * pow(1.0 - smoothstep(0.55, 1.0, x), 0.7);
	w *= 0.88 + 0.5 * (blot - 0.5);
	float body = smoothstep(w, w * 0.72, y + (hair - 0.5) * 0.35);
	float dry = smoothstep(0.10, 0.95, x) * 0.30 + smoothstep(0.3, 1.0, y / max(w, 0.01)) * 0.12;
	float grain = smoothstep(0.30 + dry - 0.03, 0.30 + dry + 0.05, hair);
	float a = body * grain * smoothstep(head + 0.01, head - 0.03, x);
	a *= smoothstep(0.0, 0.25, fade * 1.25 - blot * 0.9 * (1.0 - fade) - (1.0 - fade) * 0.3);
	float halo = smoothstep(w * 1.5, w * 0.8, y) * 0.22 * smoothstep(head, head - 0.05, x) * fade;   // mực loang ra giấy
	vec3 ink = mix(vec3(0.015, 0.015, 0.022), vec3(0.17, 0.17, 0.19), smoothstep(0.42, 0.66, hair) * 0.8);
	float red = smoothstep(0.72, 0.80, texture(noise, vec2(x * 0.22 + 0.7, UV.y * 3.1)).r + 0.14 * x);
	ALBEDO = mix(ink, vec3(0.60, 0.05, 0.04), red);
	ALPHA = clamp(max(a, halo), 0.0, 1.0);
}
