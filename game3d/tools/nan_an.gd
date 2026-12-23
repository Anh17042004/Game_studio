extends SceneTree
## Khắc mặt Phiên Thiên Ấn: bốn chữ triện 翻天鎮地 (翻 ghép từ 番 và 羽), đọc từ phải sang trái như ấn cổ.
## Ảnh ra: đỏ = nét, lục = độ cao vát cạnh, lam = quầng mềm quanh nét. Chạy: godot --headless --path . -s tools/nan_an.gd
const N := 1024
var face := PackedByteArray()


func _glyph(name_: String, box: Rect2i, fat: int) -> void:
	var im := Image.new()
	im.load_svg_from_string(FileAccess.get_file_as_string("res://tools/trien/%s.svg" % name_), 2.4 if name_ != "tran" else 0.8)
	im.convert(Image.FORMAT_RGBA8)
	im = im.get_region(im.get_used_rect())
	im.resize(box.size.x, box.size.y, Image.INTERPOLATE_LANCZOS)
	for y in box.size.y:
		for x in box.size.x:
			var v := int(im.get_pixel(x, y).a * 255.0)
			if v > 8:
				for k: Vector2i in ([Vector2i.ZERO] if fat == 0 else [Vector2i.ZERO, Vector2i(fat, 0), Vector2i(-fat, 0), Vector2i(0, fat), Vector2i(0, -fat)]):
					var o := (box.position.y + y + k.y) * N + box.position.x + x + k.x
					face[o] = maxi(face[o], v)


func _initialize() -> void:
	face.resize(N * N)
	_glyph("phien", Rect2i(530, 116, 200, 380), 1)
	_glyph("vu", Rect2i(754, 116, 158, 380), 8)
	_glyph("thien", Rect2i(550, 536, 350, 372), 4)
	_glyph("tran", Rect2i(114, 116, 376, 380), 0)
	_glyph("dia", Rect2i(120, 536, 364, 372), 5)
	for y in N:
		for x in N:
			var e := mini(mini(x, N - 1 - x), mini(y, N - 1 - y))
			if (e >= 14 and e < 58) or (e >= 72 and e < 80):
				face[y * N + x] = 255
	# khoảng cách từ mỗi điểm trong nét ra mép nét, để vát cạnh
	var d := PackedFloat32Array()
	d.resize(N * N)
	for i in N * N:
		d[i] = 99.0 if face[i] > 127 else 0.0
	for y in range(1, N - 1):
		for x in range(1, N - 1):
			var i := y * N + x
			if d[i] > 0.0:
				d[i] = minf(d[i], minf(minf(d[i - 1], d[i - N]) + 1.0, minf(d[i - N - 1], d[i - N + 1]) + 1.414))
	for y in range(N - 2, 0, -1):
		for x in range(N - 2, 0, -1):
			var i := y * N + x
			if d[i] > 0.0:
				d[i] = minf(d[i], minf(minf(d[i + 1], d[i + N]) + 1.0, minf(d[i + N + 1], d[i + N - 1]) + 1.414))
	var hi := Image.create(N, N, false, Image.FORMAT_L8)
	var m := Image.create_from_data(N, N, false, Image.FORMAT_L8, face)
	for y in N:
		for x in N:
			var k := clampf(d[y * N + x] / 11.0, 0.0, 1.0)
			hi.set_pixel(x, y, Color.from_hsv(0, 0, sqrt(1.0 - (1.0 - k) * (1.0 - k))))
	hi.resize(512, 512, Image.INTERPOLATE_BILINEAR)
	hi.resize(N, N, Image.INTERPOLATE_CUBIC)
	var soft: Image = m.duplicate()
	soft.resize(64, 64, Image.INTERPOLATE_LANCZOS)
	soft.resize(N, N, Image.INTERPOLATE_CUBIC)
	var o := Image.create(N, N, true, Image.FORMAT_RGB8)
	for y in N:
		for x in N:
			o.set_pixel(x, y, Color(m.get_pixel(x, y).r, hi.get_pixel(x, y).r, soft.get_pixel(x, y).r))
	o.clear_mipmaps()
	o.save_png("res://assets/skill/an_mat.png")
	quit()
