extends SceneTree
## Bản đồ đại lục: thẻ từng vực, vực khóa, vào trận, nút trên màn chơi.
var bad := 0
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func tap(l: DaiLuc, k: StringName) -> void:
	var e := InputEventScreenTouch.new(); e.pressed = true; e.position = (l._spots[k] as Rect2).get_center(); l._gui_input(e)
func _go() -> void:
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m)
	for i in 5: await process_frame
	var l: DaiLuc = m.lands
	var hud: Hud = m.hud
	ok(not l.visible, "lúc đầu bản đồ đóng")
	l.toggle(); l._layout()
	ok(l.visible and l.pick == &"dong", "mở ra thì chọn sẵn Đông Thổ")
	for s: Vector2 in [Vector2(1280, 720), Vector2(1600, 720), Vector2(1024, 768)]:
		l.set_anchors_preset(Control.PRESET_TOP_LEFT); l.size = s; l._layout()
		var thieu := []
		for k: StringName in DaiLuc.LANDS:
			tap(l, k)
			if l.pick != k: thieu.append(k)
			var c := (l._spots[k] as Rect2).get_center()
			if not Rect2(Vector2.ZERO, s).has_point(c) or c.y > s.y - 112: thieu.append(k)
		ok(thieu.is_empty(), "màn %dx%d: chạm giữa vực nào chọn đúng vực ấy %s" % [s.x, s.y, thieu])
	for k: StringName in DaiLuc.LANDS:
		if k == &"dong": continue
		l.pick = k; l.push(&"vao")
	ok(l.visible and not m.duel.running, "vực chưa mở thì không vào được")
	l.pick = &"dong"; l.push(&"vao")
	for i in 3: await process_frame
	ok(not l.visible and m.duel.running, "Đông Thổ: đóng bản đồ và vào trận")
	hud._down(0, hud._lands_rect().get_center()); hud._up(0)
	ok(not l.visible, "đang trong trận thì nút Đại lục không mở")
	hud.toggle_match()
	for i in 3: await process_frame
	hud._down(0, hud._lands_rect().get_center())
	ok(l.visible, "về bãi tập thì nút Đại lục mở được")
	ok(not hud._lands_rect().intersects(hud._guide_rect()), "nút không đè nút Cẩm nang")
	print("KẾT ", bad); quit(bad)
