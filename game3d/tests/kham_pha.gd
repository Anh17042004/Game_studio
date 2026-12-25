extends SceneTree
## Phần khám phá trong trận: Thần Thức, di tích tiền bối, Kim Tiền Báo, thoát khe đá, đầu trận yên ổn. -- luật | -- yên <hạt giống>
var bad := 0
var m: Node3D
var p: Player
var ar: Arena
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func put(q: Player, at: Vector3) -> void:
	q.global_position = Vector3(at.x, ar.height(at.x, at.z) + 0.1, at.z); q.velocity = Vector3.ZERO; q.reset_physics_interpolation(); await fr(4)
func _go() -> void:
	var a := OS.get_cmdline_user_args(); seed(int(a[1]) if a.size() > 1 else 1)
	m = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10); p = m.player; ar = m.arena
	if a[0] == "luật": await rules()
	else: await quiet()
	print("KẾT QUẢ khám phá %s: %s" % [" ".join(a), "tất cả đạt" if bad == 0 else "%d lỗi" % bad]); quit(bad)

func rules() -> void:
	var ky := ar.ky; var bay := ar.bay
	ok(not ky.on and not bay.on and bay.beasts.all(func(x: YeuThu) -> bool: return not x.alive()), "bãi tập không có báo hay di tích")
	p.press(&"scan"); await fr(3); ok(p.cd[&"scan"] > 0.0, "bãi tập vẫn tỏa thử Thần Thức được")
	m.duel.start(); await fr(200); ar.live = true
	for b: Bot in m.duel.bots: b.set_physics_process(false); await put(b, Vector3(0, 0, -40 + b.get_index() % 5))
	ok(bay.beasts.filter(func(x: YeuThu) -> bool: return x.alive()).size() >= 6, "vào trận có %d con báo" % bay.beasts.filter(func(x: YeuThu) -> bool: return x.alive()).size())
	var live := ky.spots.filter(func(o: Dictionary) -> bool: return not o["done"]); ok(live.size() >= 4, "có %d di tích ẩn" % live.size())
	ok(live.all(func(o: Dictionary) -> bool: return not (o["beam"] as Node3D).visible), "chưa tỏa Thần Thức thì di tích không lộ")
	# đứng ở di tích mà chưa quét thì không được gì
	for x: YeuThu in bay.beasts: x.set_physics_process(false)
	var one: Dictionary = live[0]; await put(p, one["at"] + Vector3(0.8, 0, 0)); await fr(260); ok(not one["done"], "chưa quét thì đứng đó cũng không nhận được gì")
	p.cd[&"scan"] = 0.0; p.press(&"scan"); await fr(3); ok(one["open"] and (one["beam"] as Node3D).visible, "tỏa Thần Thức thì cấm chế hiện ra"); ok(ky.marks().any(func(k: Array) -> bool: return k[1] == "Kỳ ngộ"), "có dấu chỉ kỳ ngộ")
	var cool: float = p.cd[&"scan"]; p.press(&"scan"); await fr(3); ok(p.cd[&"scan"] < cool, "đang hồi thì không tỏa lại được")
	for g in KyNgo.GIFTS.size():
		one["done"] = false; one["open"] = true; one["gift"] = g; p.hp = 60.0; p.tu = 0.0; p.stones = 0; p.shield = 0.0; p.swift_t = 0.0; await fr(200)
		var got: bool = [p.tu > 80.0, p.shield > 60.0, p.stones == 18, p.hp > p.top - 1.0, p.swift_t > 60.0][g]
		ok(one["done"] and got, "đứng ba giây nhận %s" % KyNgo.GIFTS[g][0])
	one["done"] = false; one["open"] = true; await fr(90); p.hurt(3.0, Vector3.FORWARD, m.duel.bots[0]); await fr(4); ok(ky.turn < 0.2, "bị đánh thì phải cảm ngộ lại từ đầu"); one["done"] = true
	# báo
	var x: YeuThu = bay.beasts.filter(func(y: YeuThu) -> bool: return y.alive())[0]; x.set_physics_process(true); await put(p, x.home + Vector3(0, 0, 5)); await fr(120); ok(x.awake() and x.foe == p, "lại gần thì báo thức dậy")
	p.hp = p.top; var was := p.hp; var n := 0
	while n < 600 and p.hp > was - 5.0: n += 1; await physics_frame
	ok(p.hp <= was - 5.0, "báo vồ trúng sau %.1f giây, mất %d máu" % [n / 60.0, was - p.hp])
	p.hp = p.top; x.hurt(9999.0, Vector3.FORWARD, p); await fr(20); ok(not x.alive() and bay.pills.size() == 1, "hạ báo thì rơi nội đan")
	var at: Vector3 = bay.pills[0]["at"]; p.tu = 0.0; p.stones = 0; await put(p, at); await fr(80); ok(bay.pills.is_empty() and p.tu >= BayThu.PILL and p.stones == 3, "nuốt nội đan: tu vi %d" % p.tu)
	var i := bay.beasts.find(x); bay._wait[i] = 0.1; await fr(20); ok(x.alive() or bay._wait[i] > 1.0, "lâu sau có con khác tới ở")
	# mục tiêu rời trận giữa chừng
	var b: Bot = m.duel.bots.pop_back(); x = bay.beasts.filter(func(y: YeuThu) -> bool: return y.alive())[0]; x.set_physics_process(true); x.foe = b; x._to(YeuThu.HUNT); ar.targets.erase(b); b.free(); await fr(30); ok(x.foe == null or is_instance_valid(x.foe), "người bị rượt rời trận thì báo thôi rượt")
	# kẹt khe đá
	var c := StaticBody3D.new(); c.collision_layer = 1; ar.add_child(c)
	for k in 4:
		var s := CollisionShape3D.new(); var q := BoxShape3D.new(); q.size = Vector3(1.0, 6.0, 1.0); s.shape = q; s.position = Vector3(sin(k * PI / 2), 0, cos(k * PI / 2)) * 0.92 + Vector3(0, 2.0, 0); c.add_child(s)
	c.global_position = ar.spells.ground(Vector3(20, 0, 24)); var hole := c.global_position
	var y: Bot = m.duel.bots[0]; y.solo_ = true; y.set_physics_process(true); await put(y, hole); y.foe = p; await put(p, hole + Vector3(14, 0, 0)); p.hp = 9999.0; n = 0
	while n < 600 and (y.global_position - hole).length() < 1.6: n += 1; y._fly_wait = 9.0; p.hp = 9999.0; await physics_frame
	ok(n < 420, "bot kẹt giữa bốn tảng đá thoát ra sau %.1f giây" % (n / 60.0)); y.set_physics_process(false); await put(y, Vector3(0, 0, -40))
	await put(p, hole); p.wish = Vector2.ZERO; await fr(300); ok(p.global_position.distance_to(hole) < 1.6, "người chơi đứng yên giữa đá thì không bị dời đi")
	m.duel.stop(); await fr(5); ok(not ky.on and not bay.on and bay.pills.is_empty() and not ar.targets.any(func(z: Node3D) -> bool: return z is YeuThu and (z as YeuThu).leo), "hết trận thì dọn sạch")

## Người chơi đứng yên từ đầu: phải có thời gian nhìn quanh, không bị cả đám lao vào.
func quiet() -> void:
	m.duel.start(); var first := -1.0; var n := 0; var top := p.top
	while n < 60 * 150 and not p.dead:
		n += 1; await physics_frame
		if first < 0.0 and p.hp < top - 30.0: first = ar.su.t
	print("ĐO mất 30 máu lúc %.0f giây, gục %s lúc %.0f giây" % [first, p.dead, ar.su.t]); ok(ar.su.t > 60.0, "đứng yên một phút đầu vẫn sống")
