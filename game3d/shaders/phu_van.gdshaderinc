// một chữ triện: vài nét ngang và một nét sổ, mỗi ô một kiểu. q: -1..1
float glyph(vec2 q, float id) {
	vec3 h = fract(sin(id * vec3(12.98, 78.23, 37.71) + 1.7) * 43758.5);
	float v = step(abs(q.x - (h.x - 0.5) * 0.7), 0.11) * step(abs(q.y), 0.78);
	v = max(v, step(abs(q.y - 0.62), 0.10) * step(abs(q.x), 0.72));
	v = max(v, step(abs(q.y - 0.10 + 0.3 * (h.y - 0.5)), 0.09) * step(abs(q.x), 0.30 + 0.45 * h.z));
	v = max(v, step(abs(q.y + 0.60), 0.10) * step(abs(q.x), 0.35 + 0.4 * h.y));
	return max(v, step(abs(abs(q.x) - 0.66), 0.09) * step(abs(q.y - (h.z - 0.5) * 0.6), 0.42) * step(0.35, h.y));
}
// bánh xe luân hồi sáu nan, chạm hoa sen. q: -1..1
float wheel(vec2 q, float spin) {
	float r = length(q), a = (atan(q.y, q.x) + spin) / 6.28318;
	float w = fwidth(r) + 0.012;
	float v = smoothstep(w + 0.025, 0.02, abs(r - 0.93)) + 0.7 * smoothstep(w + 0.015, 0.01, abs(r - 0.78)) + smoothstep(w + 0.02, 0.015, abs(r - 0.24));
	v += smoothstep(0.045, 0.02, abs(fract(a * 6.0) - 0.5) * r) * step(0.24, r) * step(r, 0.78);
	v += smoothstep(w + 0.02, 0.012, abs(r - 0.52 - 0.13 * abs(sin(a * 6.0 * 3.14159)))) * 0.8;
	return min(v, 1.0) * step(r, 1.0);
}
