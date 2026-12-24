extends SceneTree
## Vẽ bản đồ bí cảnh từ chính địa hình trong game: godot --headless --path . -s tools/ve_ban_do.gd -> ui/ban_do.png
## Chạy lại mỗi khi đổi địa hình. Ảnh là ô vuông cạnh 2 x BanDo.HALF mét, bắc ở trên.
const S := 640
var ar: Arena
var H := PackedFloat32Array()

func _initialize() -> void: _go.call_deferred()

func _row(y: int) -> void:
	for x in S:
		var w: Vector2 = (Vector2(x, y) + Vector2(0.5, 0.5)) / S * 2.0 * BanDo.HALF - Vector2.ONE * BanDo.HALF
		var on := ar.outer(w.x, w.y) or w.length() < TienCanh.rim(atan2(w.x, w.y), ar.noise)
		H[y * S + x] = ar.height(w.x, w.y) if on else -99.0

func _go() -> void:
	var m: Node3D = load("res://main.tscn").instantiate()
	root.add_child(m)
	for i in 5: await process_frame
	ar = m.arena
	H.resize(S * S)
	for y in S: _row(y)
	var im := Image.create_empty(S, S, false, Image.FORMAT_RGBA8)
	var n := FastNoiseLite.new()
	n.seed = 3
	n.frequency = 0.012
	var f := FastNoiseLite.new()
	f.seed = 8
	f.frequency = 0.09
	for y in S:
		for x in S:
			var w: Vector2 = (Vector2(x, y) + Vector2(0.5, 0.5)) / S * 2.0 * BanDo.HALF - Vector2.ONE * BanDo.HALF
			var h := H[y * S + x]
			if h < -50.0:                      # biển mây: nền mực loang, viền sáng quanh bờ
				var q := n.get_noise_2d(x + 40.0 * n.get_noise_2d(y, x), y * 1.8)
				var c := Color(0.085, 0.125, 0.155).lerp(Color(0.20, 0.27, 0.31), smoothstep(-0.25, 0.45, q))
				var near := 9
				for d in 8:
					for r in [2, 4, 6]:
						var o := Vector2i(x + roundi(cos(d * TAU / 8.0) * r), y + roundi(sin(d * TAU / 8.0) * r))
						if r < near and o.x >= 0 and o.y >= 0 and o.x < S and o.y < S and H[o.y * S + o.x] > -50.0:
							near = r
				c = c.lerp(Color(0.80, 0.72, 0.50), float({2: 0.80, 4: 0.22, 6: 0.10}.get(near, 0.0)))
				im.set_pixel(x, y, c)
				continue
			var c: Color = _land(w, h, f)
			var a := H[y * S + maxi(x - 2, 0)]
			var b := H[maxi(y - 2, 0) * S + x]
			var lit := clampf(((h - a) + (h - b)) * 0.28, -0.35, 0.35) if a > -50.0 and b > -50.0 else 0.0
			im.set_pixel(x, y, Color(c.r * (1.0 + lit), c.g * (1.0 + lit), c.b * (1.0 + lit), 1.0).clamp())
	im.save_png("res://ui/ban_do.png")
	print("ĐO xong")
	quit()

func _land(w: Vector2, h: float, f: FastNoiseLite) -> Color:
	var stone := Color(0.72, 0.66, 0.52)
	var dot := smoothstep(0.10, 0.34, f.get_noise_2d(w.x * 7.0, w.y * 7.0))
	var out := w.length() > 84.0
	if w.x < KiemTrung.FROM and out:
		var c := Color(0.36, 0.42, 0.49).lerp(Color(0.24, 0.29, 0.36), dot * 0.6)
		if w.distance_to(KiemTrung.C) < 6.5: return Color(0.72, 0.82, 0.92)
		return c.lerp(stone, 0.55) if absf(w.y) < 2.8 and w.x > KiemTrung.C.x else c
	if w.x > HuyetTri.FROM and out:
		var d := w - HuyetTri.C
		if h < HuyetTri.SURF and d.length() < 27.0: return Color(0.62, 0.075, 0.075)
		if d.length() < HuyetTri.ISLE: return Color(0.86, 0.52, 0.40)
		var c := Color(0.36, 0.20, 0.20).lerp(Color(0.23, 0.12, 0.13), dot * 0.7)
		return c.lerp(stone, 0.45) if absf(w.y) < 2.8 and w.x < HuyetTri.C.x else c
	if w.y > DuocVien.FROM and out:
		if h < DuocVien.SURF - 0.1 and w.distance_to(DuocVien.POOL) < 13.0: return Color(0.24, 0.70, 0.68)
		if w.distance_to(DuocVien.C) < 5.0: return Color(0.92, 0.78, 0.42)
		if w.distance_to(DuocVien.TREE) < 9.0: return Color(0.42, 0.72, 0.40).lerp(Color(0.22, 0.48, 0.30), dot)
		var c := Color(0.17, 0.42, 0.31).lerp(Color(0.10, 0.27, 0.21), dot * 0.8)
		return c.lerp(stone, 0.45) if absf(w.x) < 2.8 and w.y < DuocVien.C.y else c
	if w.y < -84.0:
		if absf(w.x - TienCanh.HALL.x) < TienCanh.DECK.x and absf(w.y - TienCanh.HALL.y) < TienCanh.DECK.y: return Color(0.90, 0.82, 0.60)
		return Color(0.50, 0.62, 0.44).lerp(Color(0.36, 0.50, 0.36), dot * 0.7)
	var r := w.length()
	if r < Arena.PLAZA: return stone.lerp(Color(0.90, 0.78, 0.48), 1.0 if absf(r - 18.4) < 1.0 or absf(r - 7.9) < 0.8 else 0.0)
	if minf(absf(w.x), absf(w.y)) < 2.8 and r < 78.0: return stone
	var c := Color(0.35, 0.45, 0.26)
	var mix := Vector3.ZERO                    # ranh các rừng loang như mực, không thành ô vuông
	for i in 16:
		var q := w + Vector2(f.get_noise_2d(w.x * 2.0 + i * 31.0, w.y * 2.0), f.get_noise_2d(w.y * 2.0, w.x * 2.0 + i * 31.0)) * 13.0 + Vector2.from_angle(i * 2.4) * sqrt(i) * 1.6
		mix += Vector3(float(ar.trung.grove(q.x, q.y)), float(ar.chi.grove(q.x, q.y)), float(ar.duoc.grove(q.x, q.y))) / 16.0
	c = c.lerp(Color(0.44, 0.55, 0.25), mix.x).lerp(Color(0.56, 0.25, 0.18), mix.y).lerp(Color(0.19, 0.38, 0.28), mix.z)
	return c.lerp(c * Color(0.66, 0.70, 0.70, 1.0), dot)
