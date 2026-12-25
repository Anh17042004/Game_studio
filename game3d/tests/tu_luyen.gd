extends SceneTree
## Cảnh giới và độ kiếp. -- luật: kiểm tra từng luật | -- trận <hạt giống>: bot tự tu luyện trong một trận thật, in nhịp.
var bad := 0
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func _go() -> void:
	var a := OS.get_cmdline_user_args(); seed(int(a[1]) if a.size() > 1 else 1)
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10)
	if a[0] == "luật": await rules(m)
	else: await match_run(m, a)
	print("KẾT QUẢ tu luyện %s: %s" % [" ".join(a), "tất cả đạt" if bad == 0 else "%d lỗi" % bad]); quit(bad)

func rules(m: Node3D) -> void:
	var p: Player = m.player; var d: Match = m.duel; var ar: Arena = m.arena; var tl := ar.tu; var h: Hud = m.hud
	ok(p.realm == -1 and p.top == 300.0 and not p.locked(&"skill3"), "bãi tập không tính cảnh giới")
	for g in 3: h.fire(&"thien"); await fr(3); ok(not p.kiep.is_empty(), "bãi tập xem thử độ kiếp lần %d" % (g + 1)); await fr(360); ok(p.look == g + 1 and p.kiep.is_empty() and p.realm == -1 and p.hp == 300.0, "  xong, dấu hiệu bậc %d" % p.look)
	d.start(); await fr(200)
	while d.bots.size() > 1: var x: Bot = d.bots.pop_back(); ar.targets.erase(x); x.queue_free()
	var b: Bot = d.bots[0]; b.solo_ = true; b.set_physics_process(false); b.global_position = ar.spells.ground(Vector3(0, 0, -40)); ar.live = true
	ok(p.realm == 0 and p.top == 240.0 and p.hp == 240.0 and p.rank == 0.85, "vào trận là Luyện Khí, 240 máu"); ok(tl.orbs.filter(func(o): return o["live"]).size() > 20, "linh châu đã mọc")
	for o in tl.orbs: o["live"] = false; o["wait"] = 999.0
	p.cd[&"skill3"] = 0.0; p.press(&"skill3"); await fr(5); ok(p.cd[&"skill3"] == 0.0, "Luyện Khí chưa dùng được tuyệt kỹ")
	p.press(&"jump"); await fr(12); p.press(&"jump"); await fr(5); ok(not p.flying, "Luyện Khí chưa ngự kiếm được"); await fr(60)
	p.global_position = Vector3(20, ar.height(20, 20) + 0.1, 20); await fr(20)
	var o: Dictionary = tl.orbs[0]; o["at"] = p.aim() + Vector3(2.5, 0, 0); o["live"] = true; var was := p.tu; await fr(40); ok(p.tu >= was + 8.0 and not o["live"], "nhặt linh châu, tu vi %.1f" % p.tu)
	was = p.tu; p.press(&"thien"); await fr(60); ok(p.sit and p.tu > was + TuLuyen.SIT * 0.9 and p.hero.bare, "ngồi thiền tăng %.1f mỗi giây" % (p.tu - was))
	p.global_position = tl.wells[0] + Vector3(0, 0.1, 0); await fr(5); if not p.sit: p.press(&"thien")
	await fr(5); was = p.tu; await fr(60); ok(p.sit and p.tu > was + TuLuyen.RICH * 0.9, "ở linh mạch tăng %.1f mỗi giây" % (p.tu - was))
	p.hurt(5.0, Vector3.FORWARD, b); await fr(2); ok(not p.sit and not p.hero.bare, "trúng đòn thì bật dậy")
	p.press(&"thien"); await fr(3); ok(p.sit, "ngồi lại"); p.press(&"dash"); await fr(2); ok(not p.sit and p._dash_t > 0.0, "lướt là đứng dậy ngay"); await fr(60)
	p.tu = TuLuyen.NEED[0]; p.hp = 240.0; b.hp = 240.0; b.global_position = p.global_position + Vector3(6, 0.2, 0); p.press(&"thien"); await fr(10); ok(not p.kiep.is_empty() and not p.sit, "đủ tu vi thì độ kiếp")
	await fr(60); ok(p.global_position.y > (p.kiep["base"] as Vector3).y + 1.8, "lơ lửng khi độ kiếp"); p.toss(0.5); p.press(&"attack"); ok(p.stun_t == 0.0 and p._pending.is_empty(), "không bị hất, không ra đòn được")
	await fr(60); ok(b.hp < 240.0, "địch đứng gần dính sét (còn %d)" % b.hp); await fr(120); ok(p.realm == 1 and p.top == 300.0 and p.kiep.is_empty() and p.tu < TuLuyen.NEED[1] * 0.1, "lên Trúc Cơ, máu %d/%d, tu vi %.0f" % [p.hp, p.top, p.tu]); await fr(60); ok(p.is_on_floor() and not p.hero.bare, "đứng xuống đất, cầm lại kiếm")
	b.global_position = p.global_position + Vector3(20, 0.2, 0); p.press(&"jump"); await fr(12); p.press(&"jump"); await fr(20); ok(p.flying, "Trúc Cơ ngự kiếm được"); p._land(); await fr(90)
	p.tu = TuLuyen.NEED[1]; p.hp = p.top; p.press(&"thien"); await fr(80); var had := p.hp; p.hurt(70.0, Vector3.FORWARD, b); await fr(5); ok(p.kiep.is_empty() and p.realm == 1 and absf(p.tu - TuLuyen.NEED[1] * 0.6) < 4.0 and p.stun_t > 0.0, "bị đánh nặng thì thất bại, tu vi còn %d, máu %d -> %d" % [p.tu, had, p.hp]); await fr(120)
	p.tu = TuLuyen.NEED[1]; p.hp = 30.0; p.press(&"thien"); await fr(300); ok(p.realm == 2 and not p.dead, "máu ít vẫn không chết vì sét, lên Kim Đan, máu %d" % p.hp); await fr(40)
	p.cd[&"skill3"] = 0.0; p.press(&"skill3"); await fr(5); ok(p.cd[&"skill3"] > 0.0, "Kim Đan dùng được tuyệt kỹ"); await fr(360)
	b.set_physics_process(true); b.set_process(true); b._rest_t = 99.0; b.stun_t = 0.0; b.velocity = Vector3.ZERO; b.global_position = p.global_position + Vector3(4, 0.2, 0)
	for i in 30:                             # bot có thể lướt ra xa trước khi hết nửa giây
		await fr(1)
		if b.awe == 2: break
	ok(b.awe == 2, "kém hai bậc thì bị uy áp (mức %d, cách %.1f, bậc %d và %d, sống %s, đất %s)" % [b.awe, b.global_position.distance_to(p.global_position), p.realm, b.realm, b.alive(), b.global_position]); b.set_physics_process(false)
	b.tu = 30.0; p.tu = 0.0; b._firm = 0.0; b.hurt(9999.0, Vector3.FORWARD, p); await fr(3); ok(p.tu > 26.0, "hạ người đoạt tu vi: %.1f" % p.tu)
	d.stop(); await fr(5); ok(p.realm == -1 and p.top == 300.0 and not tl._bank.visible and p.look == 0, "ra trận trở lại như thường")
	d.start(); await fr(200); p.tu = TuLuyen.NEED[0]; p.press(&"thien"); await fr(50); p.hurt(9999.0, Vector3.FORWARD, null); await fr(5); ok(p.dead and p.kiep.is_empty(), "gục giữa lúc độ kiếp"); d.start(); await fr(5); ok(not p.dead and p.hp == 240.0 and p.realm == 0, "vào trận mới lại từ Luyện Khí"); d.stop(); await fr(5)

func match_run(m: Node3D, a: PackedStringArray) -> void:
	var p: Player = m.player; var d: Match = m.duel; var ar: Arena = m.arena; var tl := ar.tu; var log := []; var c := {"omen": 0, "rose": 0, "broke": 0}
	tl.omen.connect(func(_w, _g): c["omen"] += 1); tl.broke.connect(func(_w, _g): c["broke"] += 1)
	tl.rose.connect(func(w, g): c["rose"] += 1; log.append("%s bậc %d ở giây %d" % [w.title.get_slice(" ", 0), g, roundi(d.time)]))
	BiCanh.rush = 5.0; d.start(); await fr(200); p.set_physics_process(false); p.global_position = Vector3(0, 60, 0); ar.targets.erase(p)   # để năm bot tự đấu
	var sat := 0; var t := 0; var ults := 0; var had := {}
	while t < 60 * 330 and d.bots.filter(func(b): return b.alive()).size() > 1:
		await physics_frame; t += 1
		for b: Bot in d.bots: sat += int(b.sit); var k: float = b.cd.get(&"skill3", 0.0); if k > float(had.get(b, 99.0)) + 1.0: ults += 1
		for b: Bot in d.bots: had[b] = b.cd.get(&"skill3", 0.0)
	print("ĐO  trận %s: %d giây, còn %d người | độ kiếp %d, thành %d, hỏng %d | ngồi thiền %d giây | tuyệt kỹ %d | %s" % [a[1], t / 60, d.bots.filter(func(b): return b.alive()).size(), c["omen"], c["rose"], c["broke"], sat / 60, ults, ", ".join(log)])
	ok(c["rose"] >= 1, "bot biết tu luyện (đồng hồ nhanh gấp 5 nên chỉ kịp vài người)"); ok(t < 60 * 330, "trận kết thúc"); print("  còn lại: ", d.bots.filter(func(b): return b.alive()).map(func(b): return "%s bậc %d máu %d" % [b.title, b.realm, b.hp]))
