extends SceneTree
## Tách lá thông và bụi cỏ từ ảnh chụp (nền đen) thành ảnh trong suốt: assets/env/tex/{pine,grass}.png
func _initialize() -> void:
	var src := Image.load_from_file("res://tools/nguon/pine_tree_01_twig_diff_1k.jpg")
	src.convert(Image.FORMAT_RGBA8)
	var tw := _key(src.get_region(Rect2i(34, 40, 194, 300)), 0.055)
	var out := Image.create(512, 512, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new(); rng.seed = 3
	# cành: gốc giữa cạnh dưới, nhánh con tỏa hai bên, lớp sau vẽ trước
	for i in 34:
		var t := i / 33.0
		var side := -1.0 if i % 2 == 0 else 1.0
		var base := Vector2(256 + rng.randf_range(-8, 8), 470 - t * 330)
		var ang := side * lerpf(1.25, 0.15, t) + rng.randf_range(-0.15, 0.15)
		_stamp(out, tw, base, ang, lerpf(0.80, 0.52, t) * rng.randf_range(0.85, 1.1), rng.randf_range(0.65, 1.05))
	_bleed(out).save_png("res://assets/env/tex/pine.png")
	var g := Image.load_from_file("res://tools/nguon/grass_medium_01_diff_1k.jpg")
	g.convert(Image.FORMAT_RGBA8)
	var atlas := Image.create(512, 256, false, Image.FORMAT_RGBA8)
	var a := _key(g.get_region(Rect2i(212, 768, 268, 130)), 0.10); a.resize(256, 248)
	var b := _key(g.get_region(Rect2i(604, 776, 212, 100)), 0.10); b.resize(256, 248)
	atlas.blit_rect(a, Rect2i(0, 0, 256, 248), Vector2i(0, 8)); atlas.blit_rect(b, Rect2i(0, 0, 256, 248), Vector2i(256, 8))
	_bleed(atlas).save_png("res://assets/env/tex/grass.png")
	print("lá xong"); quit()

func _key(im: Image, lim: float) -> Image:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var l := maxf(c.r, maxf(c.g, c.b))
			c.a = smoothstep(lim, lim * 2.4, l)
			im.set_pixel(x, y, c)
	return im

func _stamp(out: Image, tw: Image, base: Vector2, ang: float, sc: float, shade: float) -> void:
	var w := tw.get_width(); var h := tw.get_height()
	var R := int(h * sc * 1.1)
	for y in range(maxi(0, int(base.y) - R), mini(512, int(base.y) + R)):
		for x in range(maxi(0, int(base.x) - R), mini(512, int(base.x) + R)):
			var p := (Vector2(x, y) - base).rotated(-ang) / sc
			var sx := int(p.x + w * 0.52); var sy := int(p.y + h)
			if sx < 0 or sy < 0 or sx >= w or sy >= h: continue
			var c := tw.get_pixel(sx, sy)
			if c.a < 0.05: continue
			var o := out.get_pixel(x, y)
			var k := c.a
			out.set_pixel(x, y, Color(lerpf(o.r, c.r * shade, k), lerpf(o.g, c.g * shade, k), lerpf(o.b, c.b * shade, k), maxf(o.a, k)))

## Tô màu lá ra vùng trong suốt để viền không bị đen khi nhìn xa.
func _bleed(im: Image) -> Image:
	im.fix_alpha_edges()
	var sum := Vector3.ZERO; var n := 0.0
	for y in range(0, im.get_height(), 3):
		for x in range(0, im.get_width(), 3):
			var c := im.get_pixel(x, y)
			if c.a > 0.6: sum += Vector3(c.r, c.g, c.b); n += 1.0
	sum /= maxf(n, 1.0)
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a < 0.03: im.set_pixel(x, y, Color(sum.x, sum.y, sum.z, 0.0))
	return im
