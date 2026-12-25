extends SceneTree
## Âm thanh nền: nhạc và tiếng vùng phải lặp mãi, thác vọng đúng chỗ, hang có tiếng riêng, hạc kêu lúc yên và im lúc đánh.
var bad := 0
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await process_frame
func heard(a: Arena) -> bool:
	for v in a._voices:
		if v.stream != null and v.stream.resource_path.ends_with("hac.wav"): return true
	return false
func _go() -> void:
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m)
	await fr(5)
	for f in ["nhac/tinh", "nhac/chien", "sounds/thac", "sounds/nen_rung", "sounds/nen_kiem", "sounds/nen_huyet", "sounds/nen_duoc", "sounds/nen_hang"]:
		var s: AudioStreamWAV = load("res://%s.wav" % f)
		ok(s.loop_mode == AudioStreamWAV.LOOP_FORWARD and s.loop_end > 1000, f + " lặp lại khi hết")
	var p: Player = m.player; var t: TiengVung = m.sounds
	p.set_physics_process(false)
	p.global_position = Vector3(0, 1, -72); await fr(5)
	ok(t._f[0].playing, "đứng trước Tiên Sơn thì nghe thác")
	p.global_position = Vector3(0, 1, 120); await fr(5)
	ok(not t._f[0].playing, "sang Cổ Dược Viên thì thác tắt")
	p.global_position = Vector3(0, 1, 700); await fr(120)
	ok(t.now[4] > 0.9 and t.now[3] < 0.1 and t._v[4].playing, "trong hang nghe nước nhỏ giọt")
	ok(not t._f[1].playing, "trong hang không nghe thác ngoài trời")
	for q: Vector2 in [Vector2(0, 0), Vector2(-140, 0), Vector2(120, 0), Vector2(0, 120), Vector2(0, 700), Vector2(-85, 80)]:
		var w := TiengVung.mix(q.x, q.y); var s := 0.0
		for x in w: s += x
		if absf(s - 1.0) > 0.02 and q != Vector2(-85, 80): ok(false, "tổng tiếng ở %s là %.2f" % [q, s])
	p.global_position = Vector3(0, 1, 0); await fr(120)
	p._calm = 1.0; t._crane = 0.0; await fr(3)
	ok(not heard(m.arena), "vừa trúng đòn thì hạc im")
	p._calm = 20.0; t._crane = 0.0; await fr(3)
	ok(heard(m.arena), "lúc yên thì hạc kêu")
	print("KẾT ", bad); quit(bad)
