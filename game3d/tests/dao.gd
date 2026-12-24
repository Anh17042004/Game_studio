extends SceneTree
## Tiên Sơn Phù Đảo: mép vực, bậc đá nổi, cầu, bay lên đảo, rơi xuống mây, linh mạch trên đảo.
var bad := 0
var p: Player
var ar: Arena
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func flat(v: Vector3) -> Vector2: return Vector2(v.x, v.z)
func put(x: float, z: float) -> void:
	p.global_position = Vector3(x, ar.height(x, z) + 0.1, z); p.velocity = Vector3.ZERO; p.reset_physics_interpolation(); await fr(10)
func key(k: Key, on: bool) -> void:
	var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = on; Input.parse_input_event(e)
## Đi (và nhảy nếu cần) tới một điểm.
func go(to: Vector3, hop: bool, near := 0.8, most := 150) -> bool:
	var m: Node3D = root.get_child(-1)
	key(KEY_W, true)
	var jumped := false; var n := 0
	while n < most:
		n += 1
		var d := flat(to) - flat(p.global_position); m.rig.yaw = atan2(-d.x, -d.y)
		if d.length() < near and p.is_on_floor(): break
		if d.length() < near * 0.6: key(KEY_W, false)
		if hop and not jumped and p.is_on_floor() and (n > 14 or d.length() < 3.6): p.press(&"jump"); p.release_jump(); jumped = true
		await physics_frame
	key(KEY_W, false); await fr(8); return flat(p.global_position).distance_to(flat(to)) < 2.0 and absf(p.global_position.y - to.y) < 1.2
func _go() -> void:
	seed(3); var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10)
	p = m.player; ar = m.arena; var t := ar.tien; for d in ar.dummies: d.position.y -= 0.0
	# mép vực
	await put(30, 63); await go(Vector3(38.7, 0, 81), false, 0.5, 90); ok(p.global_position.y > -2.0 and flat(p.global_position).length() <= Arena.LIMIT + 1.0, "đi bộ không trượt khỏi mép nam")
	await put(-20, -68); await go(Vector3(-30, 0, -95), false, 0.5, 90); ok(p.global_position.y > -4.0, "đi bộ không trượt khỏi mép bắc")
	# bậc đá nổi
	var s := t.steps; var up := 0; await put(s[0].x - 1.5, s[0].z + 4.0)
	for i in s.size():
		if not await go(s[i], true): break
		up += 1
	ok(up == s.size(), "nhảy hết %d/%d bậc đá nổi, không cần ngự kiếm" % [up, s.size()])
	var lip := Vector2(57, -114) + (flat(s[-1]) - Vector2(57, -114)).normalized() * 9.0
	ok(await go(Vector3(lip.x, ar.height(lip.x, lip.y), lip.y), true, 0.8, 160), "lên được đảo phải")
	# cầu và thềm cung điện
	await put(t.span[0].x + 1.5, t.span[0].z + 0.8); var walk := true
	for q in [0, 6, 12, 18, 24]: walk = await go(t.span[q], false, 1.0, 200) and walk
	ok(walk, "đi qua cầu đá sang Tiên Sơn, cao %.1f" % p.global_position.y)
	await put(0, -128); ok(await go(Vector3(0, TienCanh.ISLES[0][2] + TienCanh.UP, -145.5), false, 1.0, 260), "bước lên thềm cung điện, cao %.1f" % p.global_position.y)
	# bay từ mép bắc lên đảo
	await put(0, -66); p.press(&"jump"); p.release_jump(); await fr(12); p.press(&"jump"); await fr(5); ok(p.flying, "ngự kiếm"); m.rig.yaw = 0.0; m.rig.pitch = 0.45; key(KEY_W, true); var n := 0
	while n < 500 and p.global_position.z > -124.0: n += 1; m.rig.pitch = 0.45 if p.global_position.y < 26.0 else 0.0; await physics_frame
	key(KEY_W, false); ok(p.global_position.y > 19.0 and p.global_position.z < -120.0, "bay lên Tiên Sơn sau %.1f giây" % (n / 60.0)); m.rig.pitch = 0.0; p.press(&"jump"); await fr(3); p.release_jump(); await fr(240); ok(p.is_on_floor() and p.global_position.y > 18.0, "đáp xuống đảo")
	# rơi xuống mây
	p.global_position = Vector3(20, 5, -92); p.velocity = Vector3.ZERO; p.hp = p.top; await fr(150); ok(p.global_position.y > -3.0 and p.is_on_floor() and ar.solid(p.global_position) and p.hp < p.top * 0.96 and p.hp > p.top * 0.86, "rơi xuống mây thì được nâng về mép, còn %d/%d máu" % [p.hp, p.top])
	p.global_position = Vector3(20, 5, -92); p.velocity = Vector3.ZERO; p.hp = 5.0; await fr(100); ok(not p.dead and p.hp >= 1.0, "ít máu rơi xuống mây cũng không chết")
	# ngoài vùng trời
	p.global_position = Vector3(300, 40, -300); await fr(3); ok(TienCanh.inside(flat(p.global_position)), "không ra khỏi vùng trời")
	# linh mạch
	ok(ar.tu.wells.size() == 5 and ar.tu.wells[3].y > 18.0, "linh mạch Tiên Sơn ở độ cao %.1f" % ar.tu.wells[3].y)
	m.duel.start(); await fr(200); ar.live = true
	for b: Bot in m.duel.bots: b.set_physics_process(false)
	p.global_position = ar.tu.wells[3] + Vector3(0, 0.1, 0); p.velocity = Vector3.ZERO; await fr(20); var was := p.tu; p.press(&"thien"); await fr(60); var fast := p.tu - was; ok(p.sit and fast > 0.0, "thiền trên Tiên Sơn")
	p.settle(); p.tu = 0.0; p.global_position = ar.tu.wells[0] + Vector3(0, 0.1, 0); p.velocity = Vector3.ZERO; await fr(20); was = p.tu; p.press(&"thien"); await fr(60); ok(fast > (p.tu - was) * 1.4, "nhanh hơn linh mạch dưới đất: %.1f so với %.1f mỗi giây" % [fast, p.tu - was])
	print("KẾT QUẢ đảo: %s" % ("tất cả đạt" if bad == 0 else "%d lỗi" % bad)); quit(bad)
