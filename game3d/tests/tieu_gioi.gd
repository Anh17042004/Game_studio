extends SceneTree
## Tiểu Thế Giới: khe nứt, ba phép thử, truyền thừa, sụp đổ.
var bad := 0
var m: Node3D
var p: Player
var ar: Arena
var tg: TieuGioi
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
func local() -> Vector2: return Vector2(p.global_position.x, p.global_position.z) - HuyenThien.C

## Chạy bằng cần điều khiển thật tới một điểm trong động phủ.
func walk(to: Vector2, sec: float) -> bool:
	for i in int(sec * 60.0):
		var d := to - local()
		if d.length() < 1.0 or tg.guest == null: break
		m.rig.yaw = atan2(-d.x, -d.y); m.hud.stick = Vector2(0, -1); await physics_frame
	m.hud.stick = Vector2.ZERO
	return local().distance_to(to) < 1.6

func enter(k: int) -> void:
	tg.force = k; await until(func() -> bool: return tg.at != Vector3.INF, 3.0); await put(tg.at + Vector3(0, 0, 6.0)); await fr(20)
	ok(tg.guest == null, "đứng xa thì chưa vào"); await put(tg.at + Vector3(0, 0, 1.2))
	ok(await until(func() -> bool: return tg.guest == p, 2.0), "bước vào khe thì sang tiểu thế giới"); await until(func() -> bool: return tg._fade <= 0.0, 2.0)
	ok(ar.thien.visible and local().distance_to(HuyenThien.IN) < 2.0 and absf(p.global_position.y - ar.thien.at(HuyenThien.IN).y) < 0.6, "hiện ra đúng lối đá, không rơi")

func _go() -> void:
	seed(5); var k: String = OS.get_cmdline_user_args()[0]; m = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10); p = m.player; ar = m.arena; tg = ar.tg; tg._rng.seed = 7
	match k:
		"tam": await mind()
		"tran": await pads()
		"phap": await twin()
		"tran_dau": await game()
	print("KẾT QUẢ tiểu thế giới %s: %s" % [k, "tất cả đạt" if bad == 0 else "%d lỗi" % bad]); quit(bad)

func mind() -> void:
	await enter(0); ok(await walk(HuyenThien.YARD + Vector2(0, 5), 20.0), "đi bộ từ lối vào lên tới sân"); await until(func() -> bool: return tg.step == 1, 2.0)
	ok(tg.step == 1 and tg._shades.all(func(h: Hero) -> bool: return h.is_visible_in_tree()), "lên sân thì ba thân ảnh hiện ra")
	p.face = 1.0; await fr(50); var good := 0
	for i in 3: good += int(absf(angle_difference(tg._stand(tg._shades[i]).rotation.y, p.face)) < 0.2)
	ok(good == 1 and absf(angle_difference(tg._stand(tg._shades[tg._true]).rotation.y, p.face)) < 0.2, "đúng một thân quay mặt theo người chơi")
	var hp := p.hp; await put(tg._stand(tg._shades[(tg._true + 1) % 3]).position); await until(func() -> bool: return p.hp < hp, 1.0); ok(p.hp < hp and tg.stage == 0, "chọn hư ảnh thì mất %.0f máu, làm lại" % (hp - p.hp))
	for i in 3: await put(ar.thien.at(HuyenThien.YARD)); await fr(10); await put(tg._stand(tg._shades[tg._true]).position); await fr(40)
	ok(tg.step == 2 and p.arts.size() == 1, "ba lần đúng thì nhận %s" % str(tg.names(p))); await until(func() -> bool: return tg.step == 3, 5.0)
	ok(tg._void.visible and not tg._soul.is_visible_in_tree(), "tiểu thế giới bắt đầu sụp"); hp = p.hp; var ran := await walk(HuyenThien.OUT, 25.0); await until(func() -> bool: return tg.guest == null, 2.0)
	ok(tg.guest == null and p.hp >= hp and not ar.thien.visible, "chạy bộ kịp ra lối thoát, tường còn cách %.0f mét" % (HuyenThien.OUT.y - tg.wall)); ok(p.global_position.distance_to(tg._khe.position) < 6.0 and ar.solid(p.global_position), "trở lại cạnh khe nứt")
	await fr(90); ok(tg.guest == null, "không bị hút vào lại ngay")

func pads() -> void:
	await enter(1); await put(ar.thien.at(HuyenThien.YARD)); await fr(10); ok(tg.step == 1 and tg._pads.all(func(x: Node3D) -> bool: return x.visible), "năm trận nhãn hiện ra")
	ok(tg.marks().size() == 5, "mỗi trận nhãn có tên hệ"); var hp := p.hp
	await put(tg._pads[tg._order.find(0)].position); ok(tg.stage == 1, "giẫm Mộc trước là đúng"); await put(tg._pads[tg._order.find(3)].position); ok(tg.stage == 0 and p.hp < hp, "giẫm sai thì làm lại từ đầu")
	for i in 5: await put(ar.thien.at(HuyenThien.YARD)); await put(tg._pads[tg._order.find(i)].position)
	ok(tg.step == 2 and p.arts.size() == 1, "đủ tương sinh thì nhận %s" % str(tg.names(p)))
	await until(func() -> bool: return tg.step == 3, 5.0); hp = p.hp; ok(await until(func() -> bool: return tg.guest == null, 20.0) and p.hp < hp, "đứng lì thì bị hư không hất ra, còn %.0f trên %.0f" % [p.hp, hp]); ok(p.alive(), "không chết vì chuyện đó")
	# truyền thừa có tác dụng thật
	p.arts.clear(); p.arts.append(&"bat_diet"); p._dash_t = 0.0; p.shield = 0.0; p.hp = 200.0; p.hurt(100.0, Vector3.FORWARD); ok(absf(p.hp - 115.0) < 0.1, "Bất Diệt Thể giảm sát thương, còn %.0f" % p.hp)
	p.arts.clear(); p.arts.append(&"truong_xuan"); p._calm = 0.0; hp = p.hp; await fr(60); ok(p.hp > hp + 2.0, "Trường Xuân Quyết hồi máu ngay khi đang bị đánh")
	p.arts.clear(); p.arts.append(&"thai_hu"); p.cd[&"dash"] = 0.0; p.press(&"dash"); ok(p.cd[&"dash"] < 2.0, "Thái Hư Bộ lướt hồi còn %.2f giây" % p.cd[&"dash"]); tg._forget(p); ok(p.arts.is_empty(), "hết trận thì quên")

func twin() -> void:
	await enter(2); await put(ar.thien.at(HuyenThien.YARD + Vector2(0, 5))); await fr(10); ok(tg.step == 1 and tg._twin != null and ar.targets.has(tg._twin), "Tâm Ma hiện ra")
	var b := tg._twin; var hp := p.hp; var far := 0.0
	for i in 900:
		await physics_frame
		if tg._twin == null: break
		far = maxf(far, (Vector2(b.global_position.x, b.global_position.z) - HuyenThien.C).distance_to(HuyenThien.YARD))
		if p.hp < hp - 20.0 and i > 500: break
	ok(p.hp < hp, "Tâm Ma đánh thật, mất %.0f máu trong ít giây" % (hp - p.hp)); ok(far < HuyenThien.WIDE + 3.0, "Tâm Ma không rời sân, xa nhất %.1f mét" % far)
	p._dash_t = 0.0; p.shield = 0.0; p.hurt(9999.0, Vector3.FORWARD, b); ok(p.alive() and p.hp > 0.0, "đòn chí mạng không lấy mạng, còn %.0f" % p.hp); await fr(5)
	ok(tg._twin == null and tg.step == 2 and p.arts.is_empty(), "thua thì không có truyền thừa, vẫn được đi"); await until(func() -> bool: return tg.step == 3, 4.0); await put(ar.thien.at(HuyenThien.OUT + Vector2(0, -1.0))); ok(await until(func() -> bool: return tg.guest == null, 3.0) and not p.trial, "ra ngoài thì hết phép thử")
	await fr(5); p.hp = p.top; await enter(2); await put(ar.thien.at(HuyenThien.YARD + Vector2(0, 5))); await fr(10); tg._twin.set_physics_process(false); tg._twin.hurt(9999.0, Vector3.FORWARD, p); await fr(5); ok(tg.step == 2 and p.arts.size() == 1, "hạ được Tâm Ma thì nhận %s" % str(tg.names(p))); ok(not ar.targets.any(func(x: Node3D) -> bool: return x is Bot), "bóng đã rời danh sách mục tiêu"); await fr(150)

func game() -> void:
	m.duel.start(); await fr(200); for b: Bot in m.duel.bots: b.set_physics_process(false)
	for y in ar.bay.beasts: y.set_physics_process(false)
	ok(tg.at == Vector3.INF and not tg._khe.visible, "đầu trận chưa có khe"); ar.su.t = TieuGioi.WHEN - 10.0; await fr(700)
	ok(tg.at != Vector3.INF and tg._khe.visible and tg.life > 80.0, "tới giờ thì khe mở, còn %.0f giây" % tg.life); ok(ar.solid(tg.at) and not ar.su.outside(tg.at), "khe nằm trên đất, trong vòng an toàn"); ok(ar.su.marks().any(func(x: Array) -> bool: return str(x[1]).begins_with("Tiểu Thế Giới")), "có dấu chỉ đường")
	var left: int = m.duel.left(); p.realm = maxi(p.realm, 0); await enter(1); ok(m.duel.left() == left and m.duel.result == "", "vào trong thì trận vẫn tiếp tục"); ar.su.t = 700.0; ar.su.phase = 1; await fr(90); ok(not p.storm, "Kiếp Khí không với tới tiểu thế giới"); var tu: float = p.tu + p.realm * 1000.0; var gold := p.stones
	await put(ar.thien.at(HuyenThien.YARD)); await fr(10)
	for i in 5: await put(ar.thien.at(HuyenThien.YARD)); await put(tg._pads[tg._order.find(i)].position)
	ok(tg.step == 2 and p.stones == gold + 15 and p.tu + p.realm * 1000.0 > tu, "nhận linh thạch và tu vi"); await until(func() -> bool: return tg.step == 3, 5.0); ar.su.r = 40.0; ar.su.c = Vector2(0, 40); await put(ar.thien.at(HuyenThien.OUT + Vector2(0, -1.0))); await until(func() -> bool: return tg.guest == null, 3.0); await fr(3)
	ok(not ar.su.outside(p.global_position), "khe đã chìm trong Kiếp Khí thì trở về chỗ an toàn"); ok(not tg._khe.visible and tg.at == Vector3.INF, "mỗi trận chỉ vào một lần"); var had := p.arts.size(); m.duel.stop(); await fr(10); ok(had == 1 and p.arts.is_empty() and p.power == 1.0, "hết trận thì truyền thừa tan"); await fr(60); ok(tg._khe.visible, "về bãi tập khe lại mở")
	m.duel.start(); await fr(10); ok(not tg._khe.visible, "vào trận mới thì khe bãi tập đóng"); m.duel.stop()
