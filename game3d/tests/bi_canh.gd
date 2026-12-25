extends SceneTree
## Kiếm Trủng, Kiếp Khí, Phi Kiếm, dị bảo. -- luật | -- cầu | -- trận <hạt giống>
var bad := 0
var m: Node3D
var p: Player
var ar: Arena
var su: BiCanh
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func put(q: Player, x: float, z: float, up := 0.1) -> void:
	q.global_position = Vector3(x, ar.height(x, z) + up, z); q.velocity = Vector3.ZERO; q.reset_physics_interpolation(); await fr(4)
func _go() -> void:
	var a := OS.get_cmdline_user_args(); seed(int(a[1]) if a.size() > 1 else 1)
	m = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10)
	p = m.player; ar = m.arena; su = ar.su
	if a[0] == "luật": await rules()
	elif a[0] == "cầu": await bridge()
	elif a[0] == "máu": await blood()
	else: await run()
	print("KẾT QUẢ bí cảnh %s: %s" % [" ".join(a), "tất cả đạt" if bad == 0 else "%d lỗi" % bad]); quit(bad)

func alone() -> Bot:
	m.duel.start(); await fr(200)
	while m.duel.bots.size() > 1: var x: Bot = m.duel.bots.pop_back(); ar.targets.erase(x); x.queue_free()
	var b: Bot = m.duel.bots[0]; b.solo_ = true; b.set_physics_process(false); await put(b, 0, -40); ar.live = true; return b

func rules() -> void:
	ok(not su.on and not su._wall.visible and not su._sword.visible, "bãi tập không có Kiếp Khí hay Phi Kiếm")
	var b := await alone(); var al := su.altar()
	ok(su.on and su._sword.visible, "vào trận thì Phi Kiếm hiện trên đàn")
	# phi kiếm
	await put(p, al.x + 2.0, 0.5); p.hp = p.top; await fr(30); ok(p.slow_t > 0.0 and su.who == p, "lên đàn thì bị kiếm ý áp bách")
	await fr(200); ok(su.lord == null and p.hp < p.top, "chưa đủ 5 giây thì chưa được, còn %d máu" % p.hp)
	await fr(110); ok(su.lord == p and p.blade and not su._sword.visible, "đứng vững 5 giây thì nhận chủ")
	await put(b, al.x + 9.0, 1.0); b.hp = b.top; await fr(330); ok(b.hp < b.top - 5.0, "phi kiếm tự đánh địch gần đó, còn %d/%d" % [b.hp, b.top])
	b.hp = b.top; ar._hit(b, {"by": p, "kind": &"slash", "dir": Vector3.FORWARD, "dmg": 10.0, "tint": Color.WHITE, "heavy": false, "quiet": true}); ok(absf(b.top - b.hp - 10.0 * p.rank * 1.35) < 0.2, "đòn thường mạnh thêm 35%%: %.1f" % (b.top - b.hp))
	p.hurt(999.0, Vector3.FORWARD, b); await fr(5); ok(su.lord == null and su._sword.visible and su.spot.distance_to(p.global_position) < 3.0, "chủ gục thì kiếm rơi lại chỗ đó")
	await fr(60); await put(b, su.spot.x, su.spot.z); b._calm = 2.0; await fr(330); ok(su.lord == b, "người khác tới lấy được")
	m.duel.stop(); await fr(3); ok(not su.on and not p.blade, "hết trận thì dọn sạch")
	# kiếp khí
	b = await alone(); await put(p, 0, 34); ok(su.word().contains("Kiếp Khí"), "báo giờ: " + su.word())
	var inside := true
	for i in BiCanh.PHASE.size(): inside = inside and su._path[i].distance_to(su._path[i + 1]) <= (BiCanh.START if i == 0 else BiCanh.PHASE[i - 1][2]) - BiCanh.PHASE[i][2]
	ok(inside, "vòng sau luôn nằm gọn trong vòng trước")
	su.t = BiCanh.PHASE[0][0] + 1.5; await fr(60); ok(su.phase == 0 and su.closing and su._wall.visible, "tới giờ thì khép, tường hiện ra")
	su.t = BiCanh.PHASE[0][0] + BiCanh.PHASE[0][1] + 1.0; await fr(5); ok(absf(su.r - 130.0) < 1.0, "khép xong đợt một còn %.0f mét" % su.r)
	await put(p, -160, 16); p.hp = p.top; p.cd[&"skill1"] = 9.0; await fr(120); ok(p.storm and p.hp < p.top - 4.0 and p.cd[&"skill1"] > 7.7, "đứng ngoài mất máu (%d/%d), chiêu hồi chậm (%.1f)" % [p.hp, p.top, p.cd[&"skill1"]])
	ok(su.marks().any(func(k: Array) -> bool: return k[1] == "Vùng an toàn"), "có dấu chỉ vùng an toàn")
	await put(p, 0, 20); await fr(40); ok(not p.storm, "vào trong thì hết"); p.hp = 1.0; await put(p, -180, 0); await fr(200); ok(p.dead, "Kiếp Khí giết được người")
	m.duel.stop(); await fr(3)
	# dị bảo
	b = await alone(); su.t = BiCanh.BORN[0] + 0.1; await fr(5); ok(not su.loot.is_empty() and su.loot["posts"].is_empty(), "cột sáng báo trước dị bảo")
	var at: Vector3 = su.loot["at"]; await fr(560); ok(su.loot["posts"].size() == 3 and su.loot["dome"].visible, "dị bảo hạ xuống, có ba trụ")
	await put(p, at.x + 1.0, at.z); await fr(20); ok(not su.loot.is_empty(), "còn kết giới thì chưa nhặt được")
	await put(p, at.x + 9.0, at.z)
	var x: TruTran = su.loot["posts"][0]; await put(p, x.global_position.x + 1.6, x.global_position.z); var n := 0
	while x.alive() and n < 600: n += 1; m.rig.yaw = atan2(1.0, 0.0); p.press(&"attack"); await physics_frame
	ok(not x.alive(), "đánh thường phá được trụ sau %.1f giây" % (n / 60.0))
	for q: TruTran in su.loot["posts"]: q.hurt(99.0, Vector3.UP)
	p.hp = 100.0; p.tu = 0.0; await put(p, at.x + 12.0, at.z); await fr(10); ok(not su.loot["dome"].visible, "vỡ đủ ba trụ thì kết giới tan")
	await put(p, at.x + 0.5, at.z); await fr(4); ok(su.loot.is_empty() and p.hp > 160.0 and p.tu > 20.0, "nhặt được: máu %d, tu vi %.0f" % [p.hp, p.tu])
	ok(ar.targets.all(func(k: Variant) -> bool: return is_instance_valid(k) and not k is TruTran), "trụ đã rời khỏi danh sách mục tiêu")
	m.duel.stop(); await fr(5)

func bridge() -> void:
	# bot đi bộ sang Kiếm Trủng rồi quay về, qua cầu, không rơi
	var b := await alone(); ar.live = true; b.set_physics_process(true); b.slots = {}; b.skill = 0.0; b.thirst = false; b.alchemy = false; b.quest = true
	var low := 0.0; var t := 0
	await put(p, -150, 6); await put(b, -30, 25); p.hp = 9999.0
	while t < 2400 and b.global_position.x > -120.0: t += 1; b._fly_wait = 9.0; b.hp = b.top; p.hp = 9999.0; low = minf(low, b.global_position.y); await physics_frame
	ok(b.global_position.x < -118.0 and low > -3.0, "bot đi bộ sang Kiếm Trủng sau %.0f giây, thấp nhất %.1f" % [t / 60.0, low])
	await put(p, 10, 30); t = 0; b.realm = -1; b.quest = false
	while t < 2400 and b.global_position.x < -40.0:
		t += 1
		if t % 600 == 0: print("ĐO bot ở ", b.global_position.snapped(Vector3.ONE * 0.1), " muốn ", b.wish.rotated(-b.rig.yaw).snapped(Vector2.ONE * 0.01), " đích ", b._want, " chủ kiếm ", su.lord != null, " chậm ", b.slow_t, " trói ", b.bound_t + b.stun_t + b.lag_t, " rẽ ", b._turn)
		b._fly_wait = 9.0; b.hp = b.top; p.hp = 9999.0; low = minf(low, b.global_position.y); await physics_frame
	ok(b.global_position.x > -42.0 and low > -3.0, "bot quay về sau %.0f giây, ở %s" % [t / 60.0, b.global_position.snapped(Vector3.ONE * 0.1)])
	b.set_physics_process(false); await put(b, 0, -40)
	# người chơi: mép cầu, mép thung lũng, rơi xuống mây
	await put(p, -88, 0); ok(p.is_on_floor() and absf(p.global_position.y - ar.trung.deck(-88.0)) < 0.3, "đứng được trên cầu")
	p.global_position = Vector3(-120, 4, -70); p.velocity = Vector3.ZERO; await fr(150); ok(p.global_position.x < -95.0 and p.is_on_floor() and p.global_position.y > -3.0, "rơi cạnh Kiếm Trủng thì về lại Kiếm Trủng, ở %s" % p.global_position.snapped(Vector3.ONE))
	var hits := 0; var space := ar.get_world_3d().direct_space_state
	for i in 40:
		var x := lerpf(-60.0, KiemTrung.C.x + 6.0, i / 39.0)
		for z: float in [-1.2, 0.0, 1.2]: 
			var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, ar.height(x, z) + 2.2, z), Vector3(x, ar.height(x, z) + 0.5, z), 1))
			if not h.is_empty(): hits += 1; print("ĐO vướng ở ", h["position"], " đất cao ", ar.height(x, z))
	ok(hits == 0, "đường từ rừng trúc tới đàn kiếm thông suốt (%d chỗ vướng)" % hits)
	var w := ar.tu.wells[4]; ok(w.y > 0.0 and space.intersect_ray(PhysicsRayQueryParameters3D.create(w + Vector3(0, 5, 0), w + Vector3(0, 0.4, 0), 1)).is_empty(), "linh mạch Kiếm Trủng trống trải")

func blood() -> void:
	ok(not su._orb.visible, "bãi tập không có huyết châu")
	var b := await alone(); var al := su.shrine()
	ok(su._orb.visible and absf(al.y - 2.65) < 0.5, "huyết châu trên tế đàn, cao %.2f" % al.y)
	await put(p, al.x + 1.0, 0.5); p.hp = p.top; await fr(150); ok(su.fiend == null and su.sip > 1.0 and p.hp < p.top, "chưa đủ 4 giây thì chưa lấy được, còn %d máu" % p.hp)
	await fr(150); ok(su.fiend == p and p.leech and not su._orb.visible, "đủ 4 giây thì nhận chủ")
	await put(b, 0, -40); b.hp = b.top; p.hp = 50.0; ar._hit(b, {"by": p, "kind": &"slash", "dir": Vector3.FORWARD, "dmg": 40.0, "tint": Color.WHITE, "heavy": false, "quiet": true}); ok(absf(p.hp - 50.0 - 40.0 * p.rank * 0.14) < 0.3, "đánh trúng thì hút lại %.1f máu" % (p.hp - 50.0))
	# tắm máu
	var w := Vector3(HuyetTri.C.x, 0, 12.5); await put(p, w.x, w.z); await fr(30); ok(ar.chi.wade(p.global_position), "lội được xuống hồ, chân ở %.2f" % p.global_position.y)
	p.hp = p.top; p.tu = 0.0; p.realm = 0; await fr(120); ok(p.tu > 15.0 and p.hp < p.top * 0.97 and p.slow_t > 0.0, "tắm hai giây: tu vi %.0f, máu %d/%d" % [p.tu, p.hp, p.top])
	p.hp = 30.0; p.tu = 0.0; await fr(200); ok(p.alive() and p.hp > 20.0, "hồ máu không giết người, còn %.0f" % p.hp)
	p.hurt(999.0, Vector3.FORWARD, b); await fr(5); ok(su.fiend == null and su._orb.visible and su.pearl.distance_to(p.global_position) < 3.0, "chủ gục thì huyết châu rơi lại chỗ đó")
	m.duel.stop(); await fr(3); ok(not su.on and not p.leech and not su._orb.visible, "hết trận thì dọn sạch")
	# bot đi bộ sang rồi về
	b = await alone(); b.set_physics_process(true); b.slots = {}; b.skill = 0.0; var low := 0.0; var t := 0
	await put(p, 120, 22); await put(b, 30, 22); b.thirst = true; b.quest = false
	while t < 7200 and b.global_position.x < 122.0: t += 1; (func() -> void: if t % 400 == 0: print("ĐO bot ở ", b.global_position.snapped(Vector3.ONE * 0.1), " đích ", b._want, " rẽ ", b._turn)).call(); b._fly_wait = 9.0; b.hp = b.top; p.hp = 9999.0; low = minf(low, b.global_position.y); await physics_frame
	ok(b.global_position.x > 120.0 and low > -3.0, "bot đi bộ sang Huyết Trì sau %.0f giây, thấp nhất %.1f" % [t / 60.0, low])
	await put(p, -10, 30); t = 0; b.realm = -1; b.thirst = false
	while t < 2400 and b.global_position.x > 40.0:
		t += 1
		if t % 600 == 0: print("ĐO bot ở ", b.global_position.snapped(Vector3.ONE * 0.1), " đích ", b._want, " rẽ ", b._turn)
		b._fly_wait = 9.0; b.hp = b.top; p.hp = 9999.0; low = minf(low, b.global_position.y); await physics_frame
	ok(b.global_position.x < 42.0 and low > -3.0, "bot quay về sau %.0f giây" % (t / 60.0)); b.set_physics_process(false); await put(b, 0, -40)
	await put(p, 88, 0); ok(p.is_on_floor() and absf(p.global_position.y - ar.chi.deck(88.0)) < 0.3, "đứng được trên cầu")
	p.global_position = Vector3(120, 4, 70); p.velocity = Vector3.ZERO; await fr(150); ok(p.global_position.x > 95.0 and p.is_on_floor() and p.global_position.y > -3.0, "rơi cạnh Huyết Trì thì về lại Huyết Trì, ở %s" % p.global_position.snapped(Vector3.ONE))
	var hits := 0; var space := ar.get_world_3d().direct_space_state
	for i in 40:
		var x := lerpf(40.0, HuyetTri.C.x + 5.0, i / 39.0)
		for z: float in [-1.2, 0.0, 1.2]:
			var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, ar.height(x, z) + 2.2, z), Vector3(x, ar.height(x, z) + 0.5, z), 1))
			if not h.is_empty(): hits += 1; print("ĐO vướng ở ", h["position"], " đất cao ", ar.height(x, z))
	ok(hits == 0, "đường từ rừng phong tới tế đàn thông suốt (%d chỗ vướng)" % hits)

func run() -> void:
	seed(int(OS.get_cmdline_user_args()[1])); BiCanh.rush = 5.0; m.duel.start(); var log := []; var had := false; var seen := 0; var stuck := {}
	p.set_physics_process(false); p.global_position = Vector3(0, 300, 0); ar.targets.erase(p); p.collision_layer = 0
	var n := 0
	while n < 60 * 330:
		n += 1; await physics_frame
		if su.lord != null and not had: had = true; log.append("Phi Kiếm về tay %s lúc %d giây" % [su.lord.title, su.t])
		if su.fiend != null and not stuck.has("chau"): stuck["chau"] = 1; log.append("Huyết châu về tay %s lúc %d giây" % [su.fiend.title, su.t])
		if su._drops > seen: seen = su._drops; log.append("dị bảo %d lúc %d" % [seen, su.t])
		if ar.shout.get("text", "").begins_with("Đoạt") and ar.shout["t"] >= 0.0 and not ar.shout.has("x"): ar.shout["x"] = 1; log.append("%s %s lúc %d" % [ar.shout["by"].title, ar.shout["text"], su.t])
		var left: int = m.duel.bots.filter(func(b: Bot) -> bool: return b.alive()).size()
		if left <= 1: break
	var alive: Array = m.duel.bots.filter(func(b: Bot) -> bool: return b.alive())
	print("ĐO trận: %d giây, còn %d, vòng %.0f m, %s" % [su.t, alive.size(), su.r, "; ".join(log)])
	ok(alive.size() <= 1, "trận kết thúc được"); ok(alive.all(func(b: Bot) -> bool: return b.global_position.y > -14.0), "không ai kẹt dưới mây")
