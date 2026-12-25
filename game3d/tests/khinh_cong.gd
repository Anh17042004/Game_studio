extends SceneTree
## Khinh công và độn thuật.
var bad := 0
var m: Node3D
var p: Player
var ar: Arena
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func put(x: float, z: float) -> void:
	p.global_position = Vector3(x, ar.height(x, z) + 0.1, z); p.velocity = Vector3.ZERO; p.reset_physics_interpolation(); await fr(6)
func key(k: Key, on: bool) -> void:
	var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = on; Input.parse_input_event(e)
func wall(at: Vector3, size: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new(); b.collision_layer = 1; var c := CollisionShape3D.new(); var q := BoxShape3D.new(); q.size = size; c.shape = q; b.add_child(c); ar.add_child(b); b.global_position = at; return b
func _go() -> void:
	seed(2); m = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10); p = m.player; ar = m.arena
	p.realm = 0; m.rig.yaw = 0.0
	# đạp không
	await put(8, 26); var y0 := p.global_position.y; p.press(&"jump"); p.release_jump(); var one := 0.0; var n := 0
	while n < 80: n += 1; await physics_frame; one = maxf(one, p.global_position.y - y0)
	p.press(&"jump"); p.release_jump(); var two := 0.0; n = 0
	while n < 170:
		n += 1; await physics_frame; two = maxf(two, p.global_position.y - y0)
		if n in [22, 46, 70]: p.press(&"jump"); p.release_jump()
	ok(two > one * 2.2 and not p.flying, "đạp không hai bước: nhảy thường %.1f mét, khinh công %.1f mét" % [one, two]); ok(p.is_on_floor() and p.kc.used == 0, "chạm đất thì đạp không lại được")
	# vách
	var base := ar.spells.ground(Vector3(8, 0, 20)); var w := wall(base + Vector3(0, 4.0, -0.5), Vector3(8, 9.0, 1.0)); await put(8, 22.5); key(KEY_W, true); await fr(20); p.press(&"jump"); p.release_jump(); n = 0; var clung := false; var tall := 0.0
	while n < 200 and not (n > 30 and p.is_on_floor()): n += 1; await physics_frame; clung = clung or p.kc.wall != Vector3.ZERO; tall = maxf(tall, p.global_position.y - base.y)
	ok(clung and tall > 8.0, "chạy dựng lên vách cao 8,5 mét, tới %.1f" % tall); ok(p.global_position.z < 20.4 and p.global_position.y > base.y + 8.0, "qua mép thì đứng lên nóc, ở %s" % p.global_position.snapped(Vector3.ONE * 0.1))
	key(KEY_W, false); w.queue_free(); await fr(120)
	w = wall(base + Vector3(0, 15.0, -0.5), Vector3(8, 34.0, 1.0)); await put(8, 22.5); key(KEY_W, true); await fr(20); p.press(&"jump"); p.release_jump(); n = 0; tall = 0.0; clung = false
	while n < 420 and not (n > 60 and p.is_on_floor()): n += 1; await physics_frame; tall = maxf(tall, p.global_position.y - base.y)
	ok(tall > 10.0 and tall < 17.0, "vách quá cao thì hết hơi ở %.1f mét" % tall); await fr(60); p.press(&"jump"); p.release_jump(); await fr(30); clung = p.kc.wall != Vector3.ZERO; p.press(&"jump"); p.release_jump(); await fr(3); ok(clung and p.velocity.z > 4.0, "đang bám mà nhảy thì đạp vách bật ra")
	key(KEY_W, false); await fr(90); ok(is_zero_approx(p.hero.tilt), "xuống đất thì đứng thẳng"); w.queue_free()
	# nước
	for q: Array in [["hồ máu", HuyetTri.C + Vector2(10, 14), HuyetTri.SURF], ["linh tuyền", DuocVien.POOL + Vector2(0, 7.0), DuocVien.SURF]]:
		var low := 9.0; await put(q[1].x, q[1].y); p.global_position.y = q[2] + 0.2; m.rig.yaw = 0.0; key(KEY_W, true); key(KEY_SHIFT, true); await process_frame; await process_frame; p.global_position = Vector3(q[1].x, q[2] + 0.2, q[1].y); p.velocity = Vector3(0, 0, -7.5); n = 0; var ran := 0
		while n < 90: 
			n += 1; await physics_frame
			if p.kc.wet: ran += 1; low = minf(low, p.global_position.y)
		ok(ran > 22 and low > q[2] - 0.2, "chạy trên mặt %s %d nhịp, thấp nhất %.2f (mặt nước %.2f)" % [q[0], ran, low, q[2]]); key(KEY_W, false); key(KEY_SHIFT, false); await fr(60); print("ĐO đứng lại ở ", p.global_position.y)
	# độn thuật
	for r in [0, 1, 2, 3]:
		p.realm = r; await put(8, 26); p.cd[&"dash"] = 0.0; p.press(&"dash"); await fr(4); await process_frame; var gone := not p.hero.visible; await fr(24); await process_frame; ok(gone and p.hero.visible, "bậc %d lướt thì hóa khói rồi hiện lại" % r)
	p.cd[&"dash"] = 0.0; p.press(&"dash"); await fr(3); p.hp = 1.0; p._dash_t = 0.0; p.hurt(99.0, Vector3.FORWARD); await process_frame; await process_frame; ok(p.hero.visible, "gục giữa lúc lướt thì vẫn thấy người"); p.revive(ar.spells.ground(Vector3(8, 0, 26)), 0.0)
	# Trúc Cơ: bấm lần hai vẫn là ngự kiếm
	p.realm = 1; await put(8, 26); p.press(&"jump"); p.release_jump(); await fr(12); p.press(&"jump"); p.release_jump(); await fr(5); ok(p.flying, "từ Trúc Cơ thì nhảy hai lần vẫn ngự kiếm"); p._land()
	print("KẾT QUẢ khinh công: %s" % ("tất cả đạt" if bad == 0 else "%d lỗi" % bad)); quit(bad)
