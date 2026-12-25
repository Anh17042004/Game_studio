// Hai mảng sáng tối kiểu hoạt hình. Dùng chung cho mọi vật được chiếu sáng.
global uniform sampler2D van : repeat_enable, filter_linear_mipmap; // R mây lớn, G ô nứt, B vân nhỏ
global uniform float binh_minh;

float bac(float x, float moc, float mem) { return smoothstep(moc - mem, moc + mem, x); }

void light() {
	float ndl = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) {
		// Một ranh giới gọn giữa sáng và tối; bóng đổ cũng cắt gọn cùng kiểu
		float s = bac(ndl, 0.08, 0.05) * bac(ATTENUATION, 0.5, 0.18);
		DIFFUSE_LIGHT += LIGHT_COLOR * s / PI;
	} else {
		// Lửa và đèn: vũng sáng ba bậc, mép mềm vừa phải
		float a = ATTENUATION * mix(0.35, 1.0, bac(ndl, 0.05, 0.12));
		float b = bac(a, 0.018, 0.006) * 0.16 + bac(a, 0.06, 0.012) * 0.26 + bac(a, 0.17, 0.03) * 0.38;
		DIFFUSE_LIGHT += LIGHT_COLOR * mix(min(a, 0.8), b, 0.75) / PI;
	}
}
