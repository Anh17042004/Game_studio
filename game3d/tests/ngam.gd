extends SceneTree
## Đứng yên nơi vắng thì chắp tay ngắm cảnh; động đậy, trúng đòn hay có địch gần thì thôi.
var bad := 0
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await process_frame
func _go() -> void:
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m)
	await fr(10)
	var p: Player = m.player
	p.global_position = Vector3(-1, m.arena.height(-1, -74) + 0.1, -74); p.reset_physics_interpolation()
	await fr(180)
	ok(p.hero.view == 0.0, "đứng 3 giây thì chưa ngắm")
	await fr(240)
	ok(p.hero.view == 1.0 and p.hero._view > 0.9, "đứng yên hơn 5 giây thì chắp tay")
	ok(not p.hero.sword.visible, "kiếm đã cất")
	ok(m.hud.modulate.a < 0.3, "nút mờ đi")
	var r := p.hero.skel.get_bone_global_pose(p.hero.skel.find_bone("hand_r")).origin; var l := p.hero.skel.get_bone_global_pose(p.hero.skel.find_bone("hand_l")).origin
	ok(r.z < -0.12 and l.z < -0.12 and r.distance_to(l) < 0.20, "hai bàn tay ở sau lưng, gần nhau %s %s" % [r.snapped(Vector3.ONE * 0.01), l.snapped(Vector3.ONE * 0.01)])
	p.press(&"attack"); await fr(20)
	ok(p.hero.view == 0.0 and p.hero.sword.visible, "vừa bấm đánh là rút kiếm")
	await fr(40); ok(m.hud.modulate.a > 0.95, "nút hiện lại rõ")
	p.still = 9.0; p._calm = 9.0; await fr(200)
	ok(p.hero.view == 1.0, "thôi đánh một lúc thì lại ngắm")
	p.hurt(5.0, Vector3.RIGHT); await fr(5)
	ok(p.hero.view == 0.0, "trúng đòn là tỉnh")
	print("KẾT ", bad); quit(bad)
