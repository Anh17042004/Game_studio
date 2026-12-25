extends SceneTree
## Bot tự tìm vào Thủy Liêm Động và Tiểu Thế Giới, đánh thú canh, lấy bí kíp, trở ra; gặp người chơi trong hang thì đánh.
var bad := 0
var m: Node3D
var p: Player
var ar: Arena
var d: ThuyLiem
var tg: TieuGioi
var b: Bot
var news := []
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func put(o: Player, at: Vector3) -> void:
	o.global_position = at + Vector3(0, 0.1, 0); o.velocity = Vector3.ZERO; o.reset_physics_interpolation(); await fr(4)
func until(f: Callable, sec: float) -> bool:
	for i in int(sec * 60.0):
		if f.call(): return true
		await physics_frame
	return f.call()

func _go() -> void:
	var a := OS.get_cmdline_user_args(); var k: String = a[0]; seed(int(a[1]))
	m = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10); p = m.player; ar = m.arena; d = ar.dong; tg = ar.tg
	ar.hint.connect(func(t: String) -> void: news.append(t))
	m.duel.start(); m.duel.wait = 0.01; await fr(4)
	ok(m.duel.bots.filter(func(x: Bot) -> bool: return x.delver).size() == 1, "mỗi trận có đúng một kẻ biết đường ngầm")
	for x: Bot in m.duel.bots:
		if x.delver: b = x
		else: x.set_physics_process(false); await put(x, ar.spells.ground(Vector3(40 + 3 * m.duel.bots.find(x), 0, 40)))
	await put(p, ar.spells.ground(Vector3(50, 0, 30))); p.hp = 9999.0
	ok(d._next >= 170.0, "ba phút đầu hang để dành cho người chơi"); d._next = 45.0
	if k == "khe": await khe()
	else: await hang(k == "gap")
	print("KẾT QUẢ nơi ẩn %s: %s" % [k, "tất cả đạt" if bad == 0 else "%d hỏng" % bad]); quit(bad)

func hang(meet: bool) -> void:
	await put(b, ar.spells.ground(Vector3(-20, 0, -20))); ar.su.t = 30.0; await fr(240); ok(d.mate == null, "chưa tới giờ thì chưa vào"); ar.su.t = 46.0
	var t0 := Engine.get_physics_frames(); ok(await until(func() -> bool: return d.mate == b, 40.0), "bot tự đi bộ vào Thủy Liêm Động"); print("ĐO đi mất %.0f giây" % ((Engine.get_physics_frames() - t0) / 60.0))
	if d.mate == null: print("ĐO bot ở ", d._loc(b.global_position.x, b.global_position.z), " muốn tới ", b._want); return
	ok(b.den and ar.targets.has(d.beast) and d.beast.alive() and not d._hall.visible, "thú canh thức dậy, hang vẫn khuất với người chơi")
	for x: Bot in m.duel.bots: x._choose(); if x != b: ok(x.foe != b, "kẻ bên ngoài không còn thấy bot trong hang")
	if meet:
		d.beast.set_physics_process(false); d.beast.hp = 100.0; await put(p, d.mouth()); ok(await until(func() -> bool: return d.guest == p, 3.0), "người chơi vào sau, cùng ở trong hang"); await until(func() -> bool: return d._fade <= 0.0, 2.0)
		ok(d._hall.visible and ar.targets.count(d.beast) == 1 and d.beast.hp <= 100.0, "thú canh vẫn một con, giữ nguyên vết thương"); await put(p, b.global_position + Vector3(2, 0.2, 0)); p.hp = 400.0; b.hp = b.top; d.beast.hp = 9999.0
		ok(await until(func() -> bool: return b.foe == p and p.hp < 400.0, 20.0), "chạm mặt thì bot đánh người chơi (bot %s, đích %s, máu ta %d, máu nó %d, cách %.1f, còn trong hang %s)" % [b.global_position, b.foe, p.hp, b.hp, p.global_position.distance_to(b.global_position), d.mate == b]); d.beast.hp = 0.0; b.hp = 1.0; b.hurt(50.0, Vector3.BACK, p); await fr(3)
		ok(d.mate == null and not b.den and d.guest == p, "hạ được bot trong hang"); await fr(60); p.hp = 9999.0; await put(p, d.hall(ThuyLiem.DAIS)); ok(await until(func() -> bool: return d.taken, 4.0) and p.arts.has(&"thuy_van"), "người chơi vẫn lấy được bí kíp (%s, thú %d, giữ %.1f, cách bệ %.1f, %s)" % [d.taken, d.beast.hp, d.turn, p.global_position.distance_to(d.hall(ThuyLiem.DAIS)), p.arts]); return
	var hp := d.beast.hp; ok(await until(func() -> bool: return d.beast.hp < hp - 30.0, 25.0), "bot đánh thú canh"); var low := b.hp
	for i in 90:
		low = minf(low, b.hp); await fr(60)
		if d.mate == null: break
	print("ĐO ra sau %d giây, thú còn %d máu, bot thấp nhất %d trên %d, lấy được %s, tin %s" % [int(d._stay), int(d.beast.hp), int(low), int(b.top), d.taken, news.slice(-2)])
	ok(d.mate == null and not b.den and (b.global_position.z < 500.0 or b.dead), "xong việc thì tự ra khỏi hang"); ok(not ar.targets.has(d.beast), "hang trống thì thú canh nghỉ")
	if d.taken: ok(b.arts.has(&"thuy_van") and b.stones >= 12, "bí kíp và linh thạch thuộc về bot")
	if b.alive(): var at := b.global_position; await fr(600); ok(b.global_position.distance_to(at) > 3.0 or b.sit, "ra ngoài lại đi việc khác")

func khe() -> void:
	b.realm = 1; await put(b, ar.spells.ground(Vector3(0, 0, -60))); await put(p, ar.spells.ground(Vector3(50, 0, 30))); d.taken = true
	ar.su.t = TieuGioi.WHEN - 1.0; ok(await until(func() -> bool: return tg.at != Vector3.INF, 5.0), "khe nứt mở"); await fr(60 * 25); ok(tg.mate == null and tg.at != Vector3.INF, "nửa phút đầu khe để dành cho người chơi")
	ok(await until(func() -> bool: return tg.mate == b, 75.0), "bot tự tới và bước vào khe (khe còn %.0f giây)" % tg.life)
	if tg.mate == null: print("ĐO bot ở ", b.global_position, " bay ", b.flying, " muốn tới ", b._want, " khe ", tg._khe.position); return
	ok(tg.at == Vector3.INF and not tg._khe.visible and not b.visible and tg.inside(b), "khe khép lại, bot khuất khỏi bí cảnh"); ok(news.any(func(t: String) -> bool: return "bước vào Tiểu Thế Giới" in t), "có lời báo")
	ok(m.duel.left() == 6, "bot vẫn tính là còn trong trận"); await put(p, tg._khe.position + Vector3(0, 0.2, 0)); await fr(90); ok(tg.guest == null, "người chơi tới sau thì không vào được nữa"); await put(p, ar.spells.ground(Vector3(50, 0, 30)))
	b.skill = 2.0; ok(await until(func() -> bool: return tg.mate == null, 62.0), "một lúc sau thì trở ra"); ok(b.visible and b.is_physics_processing() and b.arts.size() == 1 and b.global_position.z < 500.0, "mang theo truyền thừa %s, ở %s" % [b.arts, b.global_position])
	b.set_physics_process(false); tg._admit(b); b.skill = -1.0; tg._stay = 0.1; await fr(20); ok(b.hp <= b.top * 0.5 and b.arts.size() == 1, "thử luyện hỏng thì bị thương, không có truyền thừa (máu %d trên %d, %s)" % [b.hp, b.top, b.arts])
	tg._admit(b); m.duel.stop(); await fr(5); ok(tg.mate == null and not tg.on, "hủy trận giữa chừng không để sót gì")
