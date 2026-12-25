extends SceneTree
## Tạo ảnh vân dùng chung cho mọi shader: R mây lớn, G khoảng cách tới mép ô nứt, B vân nhỏ.
## Chạy: godot --headless --path . -s tools/tao_van.gd

func _initialize() -> void:
	var n := 256
	var lon := FastNoiseLite.new()
	lon.seed = 3
	lon.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	lon.frequency = 0.012
	lon.fractal_octaves = 3
	var nho := FastNoiseLite.new()
	nho.seed = 8
	nho.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	nho.frequency = 0.045
	nho.fractal_octaves = 2
	var a := lon.get_seamless_image(n, n)
	var b := nho.get_seamless_image(n, n)
	# Ô nứt tự tính để lặp khít: điểm ngẫu nhiên trên lưới 7x7
	var luoi := 7
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var diem: Array[Vector2] = []
	for i in luoi * luoi:
		diem.append(Vector2(rng.randf_range(0.12, 0.88), rng.randf_range(0.12, 0.88)))
	var ra := Image.create(n, n, false, Image.FORMAT_RGBAH)  # 8 bit gây răng cưa ở mép mảng màu khi nhân biên độ lớn
	for y in n:
		for x in n:
			var p := Vector2(x, y) / n * luoi
			var o := p.floor()
			var g1 := 9.0
			var g2 := 9.0
			for j in range(-1, 2):
				for i in range(-1, 2):
					var c := o + Vector2(i, j)
					var id := posmod(int(c.x), luoi) + posmod(int(c.y), luoi) * luoi
					var d := p.distance_to(c + diem[id])
					if d < g1:
						g2 = g1
						g1 = d
					elif d < g2:
						g2 = d
			ra.set_pixel(x, y, Color(a.get_pixel(x, y).r, clampf(g2 - g1, 0.0, 1.0), b.get_pixel(x, y).r))
	ra.generate_mipmaps()
	print("lưu ", ResourceSaver.save(ImageTexture.create_from_image(ra), "res://van.res", ResourceSaver.FLAG_COMPRESS))
	quit()
