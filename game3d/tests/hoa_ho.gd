extends SceneTree
## Hóa Bạch Hổ. -- luật | -- chạy | -- trận <hạt giống>
var bad := 0
var m: Node3D
var p: Player
var ar: Arena
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func _go() -> void:
	var a := OS.get_cmdline_user_args(); seed(int(a[1]) if a.size() > 1 else 1)
	m = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10); p = m.player; ar = m.arena
	if a[0] == "luật": await rules()
	elif a[0] == "chạy": await roam()
	else: await run()
	print("KẾT QUẢ hóa hổ %s: %s" % [" ".join(a), "tất cả đạt" if bad == 0 else "%d lỗi" % bad]); quit(bad)

func alone() -> Bot:
	m.duel.start(); await fr(200)
	while m.duel.bots.size() > 1: var x: Bot = m.duel.bots.pop_back(); ar.targets.erase(x); x.queue_free()
	var b: Bot = m.duel.bots[0]; b.set_physics_process(false); b.global_position = ar.spells.ground(Vector3(0, 0, -20)); p.global_position = ar.spells.ground(Vector3(0, 0, 26)) + Vector3(0, 0.1, 0); m.rig.yaw = 0.0; await fr(5); return b

func rise() -> void:
	p.form = &"ho"; p.cd[&"long"] = 0.0; p.press(&"long"); await fr(75)

func put(b: Bot, far: float) -> float:
	b.hp = b.top; b.shield = 0.0; b.cleanse(); b.velocity = Vector3.ZERO; b._push = Vector3.ZERO
	p.face = PI; m.rig.yaw = 0.0; b.global_position = ar.spells.ground(p.global_position + Vector3(0, 0, -far)); await fr(3); return b.hp

func rules() -> void:
	ok(not m.hud._hidden(&"form"), "bãi tập có nút đổi hình"); m.hud.fire(&"form"); ok(p.form == &"ho", "bấm Đổi hình thì chọn hổ"); p.press(&"long"); await fr(5); ok(p.ho != null and p.long == null, "hóa hổ được ngay"); ok(m.hud._hidden(&"form") and m.hud._hidden(&"skill1") and not m.hud._hidden(&"skill3"), "chỉ còn các nút của hổ")
	await fr(100); p.press(&"long"); await fr(5); ok(p.ho == null and p.hero.visible and p.is_on_floor(), "bấm lần nữa thì về hình người, đứng đất"); await fr(200)
	var b := await alone(); ar.tu.set_realm(p, 2); p.press(&"long"); await fr(5); ok(p.ho == null and m.hud._hidden(&"long") and m.hud._hidden(&"form"), "Kim Đan chưa hóa được")
	ar.tu.set_realm(p, 3); p.global_position = ar.spells.ground(Vector3(0, 0, 30)); await rise(); ok(p.ho != null and not p.hero.visible, "Nguyên Anh hóa được")
	p.toss(1.0); p.bind(1.0); p.press_down(1.0); p.pin(1.0); ok(p.stun_t == 0.0 and p.bound_t == 0.0 and p.pin_t == 0.0, "không bị hất, trói, đè, khóa")
	var h := await put(b, 5.0)
	for i in 110: p.hold_attack = true; await physics_frame
	p.hold_attack = false; ok(b.hp < h - 30.0 and b.hp > h - 190.0, "cào ba nhịp, mất %.0f máu trong 1,8 giây" % (h - b.hp)); await fr(60)
	h = await put(b, 15.0); p.cd[&"dash"] = 0.0; var z := p.global_position; p.press(&"dash"); await fr(60); ok(b.hp < h - 25.0, "vồ từ 15 mét trúng, mất %.0f máu, bay xa %.0f mét" % [h - b.hp, z.distance_to(p.global_position)]); await fr(40)
	h = await put(b, 11.0); b.global_position.y += 8.0; b.flying = true; p.cd[&"skill3"] = 0.0; p.press(&"skill3"); await fr(45); ok(b.hp < h - 14.0 and b.mute_t > 0.5 and not b.flying, "hổ khiếu mất %.0f máu, khóa niệm, kéo người bay xuống" % (h - b.hp)); await fr(60)
	b.global_position = p.global_position + Vector3(8, 0, 0); p.shield = 0.0; h = p.hp; p.hurt(20.0, Vector3.LEFT, b); ok(absf(h - p.hp - 11.0) < 0.5, "đòn ngang bị cản gần nửa"); b.global_position = p.global_position + Vector3(3, 9, 0); h = p.hp; p.hurt(20.0, Vector3.DOWN, b); ok(absf(h - p.hp - 22.0) < 0.5, "đòn từ trên cao thì đau hơn")
	p.ho.qi = 0.4; await fr(20); ok(p.ho == null and p.alive() and p.hero.visible and p.cd[&"long"] > 60.0, "cạn linh lực thì về hình người"); ok(m.rig.long == 0.0, "camera trở lại")
	p.hp = p.top; await rise(); p.hurt(9999.0, Vector3.UP, null); await fr(5); ok(p.dead and p.ho == null and p.hero.visible, "gục khi đang là hổ: về hình người"); m.duel.stop(); await fr(80)
	b = await alone(); ar.tu.set_realm(p, 3); await rise(); m.duel.stop(); await fr(80); ok(p.ho == null and p.hero.visible, "hết trận thì dọn sạch"); ok(ar.spells.get_children().all(func(n: Node) -> bool: return not n is HoaHo), "không còn xác hổ sót lại")

func roam() -> void:
	var b := await alone(); b.global_position = Vector3(0, 60, 0); ar.tu.set_realm(p, 3); p.global_position = ar.spells.ground(Vector3(0, 0, 60)); await rise()
	var top := 0.0; var low := 99.0; var out := 0.0; var up := 0.0
	for i in 1800:
		if p.ho == null: break
		p.ho.qi = 100.0; m.hud.stick = Vector2(0, -1); m.rig.yaw += 0.010 * sin(i * 0.006)
		if i % 240 == 200: p.cd[&"dash"] = 0.0; p.press(&"dash")
		if i % 170 == 90: p.press(&"jump")
		await physics_frame
		var q := p.global_position; var v := p.pace(); top = maxf(top, Vector2(v.x, v.z).length() if p.ho.act == &"" else 0.0); out = maxf(out, Vector2(q.x, q.z).length()); up = maxf(up, p.ho.climb)
		if ar.solid(q): low = minf(low, q.y - ar.height(q.x, q.z))
	m.hud.stick = Vector2.ZERO
	ok(p.ho != null, "chạy 30 giây không trục trặc"); ok(top > 16.0, "bứt tốc được %.0f mét mỗi giây" % top); ok(low > -1.2, "không lún xuống đất, thấp nhất %.1f" % low); print("ĐO xa giữa sân nhất %.0f mét, leo vách: %.1f" % [out, up])
	# leo vách: dựng một bức tường cao 9 mét
	var w := StaticBody3D.new(); var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(24, 9, 6); c.shape = x; w.add_child(c); w.collision_layer = 1; ar.add_child(w)
	p.global_position = ar.spells.ground(Vector3(0, 0, 40)); p.velocity = Vector3.ZERO; p.face = PI; m.rig.yaw = 0.0; w.global_position = p.global_position + Vector3(0, 4.5, -10); await fr(5); var high := 0.0; var y0 := p.global_position.y
	for i in 200: p.ho.qi = 100.0; m.hud.stick = Vector2(0, -1); await physics_frame; high = maxf(high, p.global_position.y - y0)
	m.hud.stick = Vector2.ZERO; ok(high > 8.5, "leo qua vách cao 9 mét, lên tới %.1f" % high)

func run() -> void:
	BiCanh.rush = 5.0; m.duel.start(); await fr(200); var seen := {}; var t := 0; var worst := 0.0
	for b: Bot in m.duel.bots: ar.tu.set_realm(b, 3); b.hp = b.top * 0.6
	p.global_position = ar.spells.ground(Vector3(0, 0, 60))
	while m.duel.running and m.duel.result == "" and t < 60 * 100:
		t += 1; p.hp = p.top; await physics_frame
		for b: Bot in m.duel.bots:
			if b.ho != null: seen[b.title] = true; worst = maxf(worst, Vector2(b.global_position.x, b.global_position.z).length())
	print("ĐO ", seen.size(), " tu sĩ hóa hổ, trận dài ", t / 60, " giây, xa nhất %.0f mét" % worst); ok(not seen.is_empty(), "bot biết hóa hổ"); m.duel.stop(); await fr(60); ok(ar.spells.get_children().all(func(n: Node) -> bool: return not n is HoaHo), "hết trận dọn sạch")
