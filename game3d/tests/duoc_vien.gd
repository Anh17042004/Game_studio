extends SceneTree
## Cổ Dược Viên: hái linh dược, linh tuyền, luyện đan, sống lại, bot qua cầu. -- luật | -- cầu | -- trận <hạt giống>
var bad := 0
var m: Node3D
var p: Player
var ar: Arena
var ld: LinhDuoc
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
	p = m.player; ar = m.arena; ld = ar.ld
	if a[0] == "luật": await rules()
	elif a[0] == "cầu": await bridge()
	else: await run()
	print("KẾT QUẢ dược viên %s: %s" % [" ".join(a), "tất cả đạt" if bad == 0 else "%d lỗi" % bad]); quit(bad)

func alone() -> Bot:
	m.duel.start(); await fr(200)
	while m.duel.bots.size() > 1: var x: Bot = m.duel.bots.pop_back(); ar.targets.erase(x); x.queue_free()
	var b: Bot = m.duel.bots[0]; b.solo_ = true; b.set_physics_process(false); await put(b, 0, -40); ar.live = true; return b

func rules() -> void:
	for o in ld.herbs:
		var at: Vector3 = o["at"]
		var clear := ar.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3(0, 3, 0), at + Vector3(0, 0.6, 0), 1)).is_empty()
		if not clear or at.y < 0.0 or Vector2(at.x, at.z).distance_to(DuocVien.POOL) < DuocVien.WIDE: ok(false, "gốc linh dược ở %s vướng" % at.snapped(Vector3.ONE * 0.1))
	# bãi tập: hái được, không gom
	var a: Vector3 = ld.herbs[0]["at"]; p.hp = 100.0; await put(p, a.x + 0.4, a.z); await fr(4); ok(p.hp > 150.0 and p.herbs == 0, "bãi tập hái được, hồi máu còn %d, không gom" % p.hp)
	var b := await alone(); ok(ld.on and p.herbs == 0, "vào trận thì bắt đầu gom")
	p.hp = 100.0; await put(p, a.x + 0.4, a.z); await fr(4); ok(absf(p.hp - 100.0 - p.top * 0.22) < 3.0 and p.herbs == 1 and not ld.herbs[0]["live"], "hái Hồi Xuân Thảo: máu %d, gom %d" % [p.hp, p.herbs])
	var c: Vector3 = ld.herbs[2]["at"]; p.tu = 0.0; await put(p, c.x, c.z + 0.4); await fr(4); ok(p.tu > 10.0 and p.herbs == 2, "Tụ Linh Hoa: tu vi %.0f" % p.tu)
	await put(p, 0, DuocVien.C.y - 5.0); await fr(330); ok(not p.elixir, "chưa đủ ba gốc thì lò không cháy")
	var e: Vector3 = ld.herbs[1]["at"]; await put(p, e.x, e.z + 0.4); await fr(4); ok(p.shield > 40.0 and p.herbs == 3, "Kim Dương Hoa: hộ thể %d" % p.shield)
	await put(p, 0, DuocVien.C.y - 5.0); await fr(120); p.hurt(3.0, Vector3.FORWARD, b); await fr(200); ok(not p.elixir, "bị đánh giữa chừng thì phải luyện lại")
	await fr(150); ok(p.elixir and p.herbs == 0, "đứng yên đủ 5 giây thì đan xuất lô")
	p.hurt(999.0, Vector3.FORWARD, b); await fr(5); ok(p.alive() and not p.elixir and p.hp > p.top * 0.4, "gục lần đầu thì sống lại, còn %d máu" % p.hp)
	p.shield = 0.0; p.hurt(999.0, Vector3.FORWARD, b); await fr(5); ok(p.dead, "gục lần sau là gục thật")
	m.duel.stop(); await fr(5); b = await alone()
	await put(p, DuocVien.POOL.x + 1.0, DuocVien.POOL.y); await fr(20); ok(ar.duoc.wade(p.global_position), "lội được xuống linh tuyền, chân ở %.2f" % p.global_position.y)
	p.hp = 50.0; p._calm = 0.0; await fr(120); ok(p.hp > 62.0, "linh tuyền hồi máu: %d" % p.hp)
	p.herbs = 1; ld.herbs[0]["live"] = false; ld.herbs[0]["wait"] = 0.5; ld._stand(ld.herbs[0]); await fr(200); ok(ld.herbs[0]["live"] and ld.herbs[0]["size"] >= 1.0, "hái rồi thì mọc lại")
	ok(ar.su.marks().any(func(k: Array) -> bool: return (k[1] as String).begins_with("Đan lô  1/3")), "có dấu chỉ đan lô kèm số gốc đã gom")
	m.duel.stop(); await fr(5); ok(not ld.on and p.herbs == 0, "hết trận thì thôi gom")

func bridge() -> void:
	var b := await alone(); b.set_physics_process(true); b.slots = {}; b.skill = 0.0; b.thirst = false; b.quest = false; b.alchemy = true
	var low := 0.0; var t := 0; ar.lt.rocks.clear(); await put(p, -50, 0); await put(b, -14, 30)
	while t < 4200 and not b.elixir:
		t += 1
		if t % 600 == 0: print("ĐO bot ở ", b.global_position.snapped(Vector3.ONE * 0.1), " đích ", b._want, " gom ", b.herbs, " lò ", snappedf(ld.brew, 0.1))
		b._fly_wait = 9.0; b.hp = b.top; p.hp = 9999.0; low = minf(low, b.global_position.y); ar.su.t = 1.0; await physics_frame
	ok(b.elixir and low > -3.0, "bot tự sang vườn, hái ba gốc và luyện xong đan sau %.0f giây, thấp nhất %.1f" % [t / 60.0, low])
	b.alchemy = false; b.realm = -1; t = 0
	while t < 2400 and b.global_position.z > 60.0: t += 1; b._fly_wait = 9.0; b.hp = b.top; p.hp = 9999.0; low = minf(low, b.global_position.y); ar.su.t = 1.0; await physics_frame
	ok(b.global_position.z < 61.0 and low > -3.0, "bot quay về sau %.0f giây, ở %s" % [t / 60.0, b.global_position.snapped(Vector3.ONE * 0.1)])
	b.set_physics_process(false); await put(b, 0, -40)
	# từ vườn sang Huyết Trì phải ra cầu nam trước
	ok(ar.way(Vector3(5, 2, 140), Vector3(140, 2, 0)).z < 110.0 and ar.way(Vector3(0, 1, 40), Vector3(140, 2, 0)).x > 60.0 and ar.way(Vector3(0, 1, 40), Vector3(20, 1, -10)) == Vector3.INF, "chỉ đường giữa các vùng đúng thứ tự")
	# người chơi chạy bộ qua cầu
	await put(p, 0.4, 64); m.rig.yaw = PI; t = 0; var air := 0
	while p.global_position.z < 112.0 and t < 1500:
		t += 1; p.wish = Vector2(0, -1); p.sprint = true; await physics_frame
		if not p.is_on_floor(): air += 1
	ok(p.global_position.z > 111.0 and air < 12, "người chơi chạy qua cầu sau %.0f giây, hổng chân %d khung" % [t / 60.0, air]); p.wish = Vector2.ZERO
	p.global_position = Vector3(62, 4, 125); p.velocity = Vector3.ZERO; await fr(170); ok(p.global_position.z > 95.0 and p.is_on_floor() and p.global_position.y > -3.0, "rơi cạnh vườn thì về lại vườn, ở %s" % p.global_position.snapped(Vector3.ONE))
	var hits := 0; var space := ar.get_world_3d().direct_space_state
	for i in 40:
		var z := lerpf(40.0, DuocVien.C.y - 5.0, i / 39.0)
		for x: float in [-1.2, 0.0, 1.2]:
			var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, ar.height(x, z) + 2.2, z), Vector3(x, ar.height(x, z) + 0.5, z), 1))
			if not h.is_empty(): hits += 1; print("ĐO vướng ở ", h["position"], " đất cao ", ar.height(x, z))
	ok(hits == 0, "đường từ rừng tới đan lô thông suốt (%d chỗ vướng)" % hits)
	m.duel.stop(); await fr(5)

func run() -> void:
	BiCanh.rush = 5.0; m.duel.start(); var t := 0; p.set_physics_process(false); var made := 0; var saved := 0; var had := {}; var low := 0.0
	while m.duel.result == "" and t < 19800:
		t += 1; await physics_frame
		if t == 200: ar.targets.erase(p); p.global_position = Vector3(0, 60, 0)
		for b: Bot in m.duel.bots:
			if b.elixir and not had.get(b, false): made += 1
			if had.get(b, false) and not b.elixir and b.alive(): saved += 1
			had[b] = b.elixir; low = minf(low, b.global_position.y)
		if m.duel.left() <= 2: break
	print("ĐO trận: %.0f giây, luyện được %d viên đan, cứu mạng %d lần, thấp nhất %.1f" % [t / 60.0, made, saved, low])
	ok(t < 19800 and low > -14.5, "trận chạy trọn vẹn")
	m.duel.stop(); await fr(5)
