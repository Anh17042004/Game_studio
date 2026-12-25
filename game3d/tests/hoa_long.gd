extends SceneTree
## Hóa Thanh Long. -- luật | -- bay | -- trận <hạt giống>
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
	elif a[0] == "bay": await fly()
	else: await run()
	print("KẾT QUẢ hóa rồng %s: %s" % [" ".join(a), "tất cả đạt" if bad == 0 else "%d lỗi" % bad]); quit(bad)

func alone() -> Bot:
	m.duel.start(); await fr(200)
	while m.duel.bots.size() > 1: var x: Bot = m.duel.bots.pop_back(); ar.targets.erase(x); x.queue_free()
	var b: Bot = m.duel.bots[0]; b.set_physics_process(false); b.global_position = ar.spells.ground(Vector3(0, 0, -20)); p.global_position = ar.spells.ground(Vector3(0, 0, 26)) + Vector3(0, 0.1, 0); m.rig.yaw = 0.0; await fr(5); return b

func rise() -> void:
	p.cd[&"long"] = 0.0; p.press(&"long"); await fr(110)

func rules() -> void:
	p.press(&"long"); await fr(5); ok(p.long != null, "bãi tập thử hóa rồng được ngay"); await fr(100); p.press(&"long"); await fr(5)
	ok(p.long == null and p.hero.visible and p.flying, "bấm lần nữa thì về hình người, vẫn đứng trên kiếm"); await fr(200)
	var b := await alone(); ar.tu.set_realm(p, 2); p.press(&"long"); await fr(5); ok(p.long == null and m.hud._hidden(&"long"), "Kim Đan chưa hóa rồng được, nút còn giấu")
	ar.tu.set_realm(p, 3); ok(not m.hud._hidden(&"long"), "Nguyên Anh thì hiện nút"); await rise(); ok(p.long != null and not p.hero.visible and p.global_position.y > 10.0, "hóa rồng, trồi lên cao %.0f mét" % p.global_position.y)
	ok(m.hud._hidden(&"skill1") and m.hud._hidden(&"swap") and not m.hud._hidden(&"attack"), "chỉ còn các nút của rồng")
	p.toss(1.0); p.bind(1.0); p.press_down(1.0); p.pin(1.0); ok(p.stun_t == 0.0 and p.bound_t == 0.0 and p.pin_t == 0.0, "không bị hất, trói, đè, khóa")
	# long tức
	b.hp = b.top; b.global_position = ar.spells.ground(p.global_position + p.long.way * Vector3(1, 0, 1) * 24.0); m.rig.yaw = atan2(-p.long.way.x, -p.long.way.z); var h := b.hp
	for i in 90: p.hold_attack = true; await physics_frame
	p.hold_attack = false; ok(b.hp < h - 20.0, "long tức đốt địch, mất %.0f máu trong 1,5 giây" % (h - b.hp)); ok(b.hp > h - 120.0, "nhưng không giết ngay")
	# vạn lôi
	await fr(45)
	b.hp = b.top; h = b.hp; b.global_position = ar.spells.ground(p.global_position + p.long.way * Vector3(1, 0, 1) * 15.0); p.cd[&"skill3"] = 0.0; p.press(&"skill3"); await fr(20); ok(b.hp == h, "sét có báo trước"); await fr(110); ok(b.hp < h - 20.0, "vạn lôi giáng trúng, mất %.0f máu" % (h - b.hp))
	# lao húc
	b.hp = b.top; h = b.hp; var w := p.long.way * Vector3(1, 0, 1); b.global_position = ar.spells.ground(p.global_position + w.normalized() * 18.0); m.rig.yaw = atan2(-w.x, -w.z); m.rig.pitch = -0.6; p.cd[&"dash"] = 0.0; p.long.qi = 60.0; p.press(&"dash"); await fr(70); ok(b.hp < h - 30.0, "bổ nhào húc trúng, mất %.0f máu" % (h - b.hp)); m.rig.pitch = -0.16
	# vảy
	await fr(60); p.long.qi = 80.0; var far := Vector3(60, 0, 0); b.global_position = p.global_position + far; h = p.hp; p.hurt(20.0, Vector3.LEFT, b); ok(absf(h - p.hp - 11.0) < 0.5, "vảy cản gần nửa đòn")
	p.global_position = Vector3(0, 16, 0); await fr(3); b.global_position = p.global_position - Vector3(0, 12, 0); p.hp = p.top; p.shield = 0.0
	for i in 4: p.hurt(24.0, Vector3.UP, b)
	await fr(3); if p.long != null: print("ĐO vảy ", p.long.scale_hp, " cao ", p.global_position.y, " ", b.global_position, p.global_position)
	ok(p.long == null and p.stun_t > 0.5 and not p.flying, "đánh từ dưới vào vảy ngược đủ đau thì rồng rơi"); ok(p.cd[&"long"] > 80.0, "rơi rồi phải chờ %.0f giây" % p.cd[&"long"])
	await fr(150); ok(p.is_on_floor() and p.hero.visible and m.rig.long == 0.0, "rơi xuống đất, camera trở lại")
	# hết linh lực, gục, hết trận
	await rise(); p.long.qi = 0.5; await fr(20); ok(p.long == null and p.flying and p.alive(), "cạn linh lực thì về hình người trên kiếm")
	p.hp = p.top; await rise(); p.hurt(9999.0, Vector3.UP, null); await fr(5); ok(p.dead and p.long == null and p.hero.visible, "gục khi đang là rồng: về hình người"); m.duel.stop(); await fr(80)
	b = await alone(); ar.tu.set_realm(p, 3); await rise(); m.duel.stop(); await fr(100); ok(p.long == null and p.hero.visible and not p.flying and p.is_on_floor(), "hết trận thì dọn sạch"); ok(ar.spells.get_children().all(func(n: Node) -> bool: return not n is HoaLong), "không còn xác rồng sót lại")

func fly() -> void:
	# lượn đủ kiểu: không chui đất, không bay lạc, thân không gãy khúc
	var b := await alone(); ar.tu.set_realm(p, 3); await rise(); var low := 99.0; var out := 0.0; var gap := 0.0; var bend := 0.0
	for i in 1500:
		if p.long == null: break
		p.long.qi = 100.0; m.hud.stick = Vector2(sin(i * 0.013), -cos(i * 0.007) if i < 1000 else -1.0); m.rig.yaw += 0.006 * sin(i * 0.004); m.rig.pitch = 0.5 * sin(i * 0.011) if i < 1000 else -1.0
		if i % 200 == 199: p.cd[&"dash"] = 0.0; p.press(&"dash")
		await physics_frame
		var q := p.global_position; out = maxf(out, Vector2(q.x, q.z).length())
		if ar.solid(q): low = minf(low, q.y - ar.height(q.x, q.z))
		if i % 10 == 0:
			var r := p.long.rong.pts
			for k in range(1, 31): gap = maxf(gap, r[k].distance_to(r[k - 1])); bend = maxf(bend, (r[k] - r[k - 1]).angle_to(r[k + 1] - r[k]))
	ok(p.long != null, "bay 25 giây không trục trặc"); ok(low > 0.4, "không chui xuống đất, thấp nhất %.1f mét" % low); ok(out < 125.0, "không bay lạc, xa nhất %.0f mét" % out); ok(gap < 5.0, "thân liền, khúc dài nhất %.1f mét" % gap); ok(bend < 1.9, "thân không gập ngược, góc gắt nhất %.2f" % bend)
	# thả tay: vẫn lượn, không rơi
	m.hud.stick = Vector2.ZERO; await fr(120); ok(p.velocity.length() > 6.0, "thả cần vẫn lượn %.0f mét mỗi giây" % p.velocity.length()); ok(b.alive(), "xong")

func run() -> void:
	# cả năm bot đều Nguyên Anh: phải có con hóa rồng, trận vẫn chạy hết
	BiCanh.rush = 5.0; m.duel.start(); await fr(200); var seen := {}; var inside := {}; var fell := 0; var t := 0
	for b: Bot in m.duel.bots: ar.tu.set_realm(b, 3); b.hp = b.top * 0.6
	p.global_position = ar.spells.ground(Vector3(0, 0, 60)); var worst := 0.0
	while m.duel.running and m.duel.result == "" and t < 60 * 100:
		t += 1; p.hp = p.top; await physics_frame
		for b: Bot in m.duel.bots:
			if b.long != null: 
				var far := Vector2(b.global_position.x, b.global_position.z).length(); seen[b.title] = true
				if far < 112.0: inside[b.title] = true          # hóa rồng ngay trên Tiên Sơn thì phải bay về đã
				if inside.has(b.title): worst = maxf(worst, far)
			else: inside.erase(b.title)
	print("ĐO ", seen.size(), " tu sĩ hóa rồng, trận dài ", t / 60, " giây, còn ", m.duel.bots.filter(func(b: Bot) -> bool: return b.alive()).size(), " tu sĩ"); ok(seen.size() > 0, "bot biết hóa rồng"); ok(worst < 125.0, "bot hóa rồng không bay lạc, xa nhất %.0f" % worst)
