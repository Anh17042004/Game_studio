extends SceneTree
## Bản đồ: ảnh khớp địa hình, mở đóng bằng phím và chạm, tự đóng khi đấu chiêu. Chạy: tests/ban_do.sh
var bad := 0

func ok(c: bool, t: String) -> void:
	print(("ĐẠT  " if c else "HỎNG ") + t)
	bad += int(not c)

func _initialize() -> void: _go.call_deferred()

func key(m: Node, k: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	m._unhandled_input(e)

func _go() -> void:
	var m: Node3D = load("res://main.tscn").instantiate()
	root.add_child(m)
	for i in 30: await physics_frame
	var im: Image = BanDo.PIC.get_image()
	if im.is_compressed(): im.decompress()
	var ar: Arena = m.arena
	var wrong := 0
	var n := 0
	for i in 60:
		for j in 60:
			var w := Vector2(i - 29.5, j - 29.5) * 6.7
			if w.x < -84.0: continue           # đá Kiếm Trủng xanh xám gần giống màu biển mây, không so bằng màu được
			var land: bool = ar.outer(w.x, w.y) or w.length() < TienCanh.rim(atan2(w.x, w.y), ar.noise)
			var edge := false                # đúng mép bờ thì ảnh có viền vàng, bỏ qua
			for d in 8:
				var q := w + Vector2.from_angle(d * TAU / 8.0) * 4.0
				edge = edge or land != (ar.outer(q.x, q.y) or q.length() < TienCanh.rim(atan2(q.x, q.y), ar.noise))
			if edge: continue
			var c := im.get_pixelv(Vector2i((w + Vector2.ONE * BanDo.HALF) / (2.0 * BanDo.HALF) * im.get_width()))
			n += 1
			wrong += int(land == (c.b > c.g and c.g > c.r and c.g < 0.30))
	ok(wrong < n * 0.03, "ảnh bản đồ khớp địa hình: lệch %d trên %d điểm" % [wrong, n])
	var map: BanDo = m.map
	key(m, KEY_M)
	ok(map.big, "bấm M mở bản đồ lớn")
	key(m, KEY_ESCAPE)
	ok(not map.big, "bấm Esc đóng bản đồ")
	m.hud._down(0, map.center())
	ok(map.big, "chạm bản đồ nhỏ thì mở")
	m.hud._down(1, Vector2(600, 400))
	ok(not map.big and m.hud._stick_id < 0, "chạm bất kỳ đâu thì đóng, không bấm nhầm nút")
	m._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	ok(not map.big, "nút quay lại không tự mở bản đồ")
	m.duel.start()
	for i in 90: await physics_frame
	key(m, KEY_M)
	for i in 20: await physics_frame
	ok(map.big and m.duel.running and map._things().size() >= 14, "trong trận vẫn mở được, có %d dấu" % map._things().size())
	key(m, KEY_M)
	print("KẾT QUẢ bản đồ: ", "tất cả đạt" if bad == 0 else "%d HỎNG" % bad)
	quit(bad)
