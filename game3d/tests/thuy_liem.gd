extends SceneTree
## Thủy Liêm Động: đi bộ từ đường vào thác, qua màn nước, linh tuyền, yêu thú canh, phần thưởng, lối ra, Kiếp Khí tràn tới cửa hang.
var bad := 0
var m: Node3D
var p: Player
var ar: Arena
var d: ThuyLiem
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func put(at: Vector3) -> void:
	p.global_position = at + Vector3(0, 0.1, 0); p.velocity = Vector3.ZERO; p.reset_physics_interpolation(); await fr(4)
func until(f: Callable, sec: float) -> bool:
	for i in int(sec * 60.0):
		if f.call(): return true
		await physics_frame
	return f.call()

## Chạy bằng cần điều khiển thật tới một điểm; dừng sớm khi stop đúng.
func walk(to: Vector3, sec: float, stop: Callable) -> float:
	for i in int(sec * 60.0):
		var v := Vector2(to.x - p.global_position.x, to.z - p.global_position.z)
		if v.length() < 0.9 or stop.call(): break
		m.rig.yaw = atan2(-v.x, -v.y); m.hud.stick = Vector2(0, -1); await physics_frame
	m.hud.stick = Vector2.ZERO
	return Vector2(to.x - p.global_position.x, to.z - p.global_position.z).length()

func into() -> void:
	var inside := func() -> bool: return d.guest == p
	await put(ar.spells.ground(Vector3(-46, 0, -2))); await walk(ar.spells.ground(d._out(0.0, 9.0)), 12.0, inside)
	ok(d.guest == null, "đứng bên vũng nước thì chưa vào hang"); await walk(d.mouth(), 8.0, func() -> bool: return d._fade > 0.0)
	ok(await until(inside, 2.0), "đi bộ từ đường lát đá xuyên qua màn nước thì vào hang"); await until(func() -> bool: return d._fade <= 0.0, 2.0); await fr(20)
	ok(d._hall.visible and not ar.sun.visible and absf(p.global_position.y - ar.height(p.global_position.x, p.global_position.z)) < 0.5, "đứng vững trên nền hang, trời tối theo hang")

func _go() -> void:
	seed(5); var k: String = OS.get_cmdline_user_args()[0]; m = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10); p = m.player; ar = m.arena; d = ar.dong
	if k == "tran":
		m.duel.start(); m.duel.wait = 0.01; await fr(4)
		for b: Bot in m.duel.bots: b.set_physics_process(false); b.global_position = ar.spells.ground(Vector3(40 + 3 * m.duel.bots.find(b), 0, 40))
		ok(d.on and not d.known and d.marks().is_empty(), "vào trận thì lối vào còn giấu"); await put(ar.spells.ground(d._out(0, 12.0))); ar.ky.sweep(p); ok(d.known and d.marks().size() == 1, "tỏa Thần Thức gần thác thì hiện dấu Thủy Liêm Động")
	await into()
	var c := ThuyLiem.C
	ok(d.beast.alive() and ar.targets.has(d.beast) and d.beast.title == ThuyLiem.TITLE, "có %s canh, máu %d" % [d.beast.title, d.beast.hp])
	d.beast.set_physics_process(false); p.hp = p.top * 0.4; await put(d.hall(ThuyLiem.SPRING)); await fr(120); ok(p.hp > p.top * 0.47, "đứng trong linh tuyền thì hồi máu (%d trên %d)" % [p.hp, p.top])
	for i in 12:                             # chạy sát vách mọi hướng, không lọt ra ngoài
		var a := TAU * i / 12.0; if absf(angle_difference(a, 0.0)) < 0.5: continue
		await put(d.hall(Vector2(sin(a), cos(a)) * 9.0)); await walk(d.hall(Vector2(sin(a), cos(a)) * 30.0), 1.6, func() -> bool: return false)
		var q := Vector2(p.global_position.x, p.global_position.z) - c
		if q.length() > d.edge(a) + 1.2 or p.global_position.y < -2.0 or p.global_position.y > 5.0: ok(false, "lọt vách ở hướng %d, cách tâm %.1f mét, cao %.1f" % [i, q.length(), p.global_position.y])
	ok(true, "chạy vào vách mười một hướng"); await put(d.hall(ThuyLiem.DAIS)); await fr(150); ok(not d.taken, "thú còn sống thì chưa lấy được bí kíp")
	d.beast.set_physics_process(true); await put(d.hall(Vector2(1.6, 1.5))); p.hp = p.top; ok(await until(func() -> bool: return p.hp < p.top, 9.0), "thú xông ra đánh người chơi")
	var t := 0
	while d.beast.alive() and t < 60: d.beast.hurt(15.0, Vector3.BACK, p); t += 1; await fr(3)
	ok(not d.beast.alive(), "thú hạ được sau %d đòn 15" % t); p.hp = p.top; var stones := p.stones
	await put(d.hall(Vector2(0, 6))); await fr(10); var far := await walk(d.hall(ThuyLiem.DAIS), 6.0, func() -> bool: return false); ok(far < 2.4, "đi bộ lên được bệ đá (còn %.1f mét)" % far); await until(func() -> bool: return d.taken, 4.0)
	ok(d.taken and not d._prize.visible, "đứng hai giây thì lấy được linh thảo và bí kíp")
	if k == "tran":
		ok(p.arts.has(&"thuy_van") and p.stones == stones + 12, "nhận Thủy Vân Tâm Pháp và 12 linh thạch"); p.slots[&"skill1"] = &"hoa"; p.arts.clear(); var cd: float = p.full_cd(&"skill1"); p.arts.append(&"thuy_van"); ok(p.full_cd(&"skill1") < cd * 0.86, "chiêu hồi nhanh hơn 15%")
		ok(ar.tg.names(p).has("Thủy Vân Tâm Pháp"), "bảng đồ mang theo có tên tâm pháp")
	var out := func() -> bool: return d.guest == null
	await put(d.hall(Vector2(0, 4))); await walk(d.hall(Vector2(0, 14)), 8.0, out); ok(await until(out, 2.0), "đi ra màn nước thì về lại bí cảnh"); await fr(60)
	ok(d.guest == null and ar.sun.visible and not d._hall.visible and p.global_position.distance_to(d._out(0, 7.6)) < 3.0, "đứng cạnh vũng nước, nắng trở lại, không bị hút vào lại")
	if k == "tran":
		await put(ar.spells.ground(d._out(0, 3))); await walk(d.mouth(), 6.0, func() -> bool: return d._fade > 0.0); await until(func() -> bool: return d.guest == p, 2.0); var su := ar.su; su.phase = maxi(su.phase, 0); su.c = Vector2(50, 50); su.r = 20.0
		su.set_physics_process(false); ok(await until(out, 16.0) and not su.outside(p.global_position), "Kiếp Khí tràn tới thì hang sập, đẩy về vùng an toàn")
		await until(func() -> bool: return d._fade <= 0.0, 2.0); m.duel.stop() if m.duel.has_method("stop") else m.hud.toggle_match(); await fr(5); ok(p.arts.is_empty() and not d.on and not ar.targets.has(d.beast), "hết trận thì dọn sạch")
	print("KẾT QUẢ thủy liêm %s: %s" % [k, "tất cả đạt" if bad == 0 else "%d lỗi" % bad]); quit(bad)
