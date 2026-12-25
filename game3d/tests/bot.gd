extends SceneTree
## Cho bot tự đấu nhanh, không vẽ hình: -- hạt_giống [đứng|đánh]. Kiểm tra trận kết thúc, không kẹt, có né, có bay.
var bad := 0
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func _go() -> void:
	var a := OS.get_cmdline_user_args(); seed(int(a[0])); var mode: String = a[1] if a.size() > 1 else "đứng"
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); await fr(10)
	var p: Player = m.player; var d: Match = m.duel; var ar: Arena = m.arena
	BiCanh.rush = 5.0                      # đồng hồ trận chạy nhanh gấp 5, khỏi đợi 18 phút
	m.hud.toggle_match(); await fr(30)
	ok(d.left() == 6 and not ar.live, "sáu người, đang đếm ngược"); ok(ar.dummies[0].visible == false, "hình nhân đã cất")
	await fr(170); ok(ar.live, "trận bắt đầu")
	var flew := {}; var still := {}; var worst := 0.0; var low := 0; var t := 0; var hits := [0]; var t0 := Time.get_ticks_usec(); var who := {}
	p.wounded.connect(func(_x): hits[0] += 1)
	var last := {}; var sunk := {}; var run := {}      # run: số lần liền nhau, cách 2 giây, vẫn ở nguyên chỗ
	while t < 60 * 220 and d.result == "":
		await physics_frame; t += 1;
		if mode == "đánh" and not p.dead and t % 6 == 0:
			var e: Player = null; var bd := INF
			for b in d.bots:
				if b.alive() and b.global_position.distance_to(p.global_position) < bd: bd = b.global_position.distance_to(p.global_position); e = b
			if e != null:
				var to := e.aim() - p.aim(); m.rig.yaw = atan2(-to.x, -to.z); m.rig.pitch = clampf(asin(clampf(to.y / to.length(), -1, 1)), -1.1, 0.6)
				p.press(&"skill1" if p.cd[&"skill1"] <= 0.0 else (&"skill2" if p.cd[&"skill2"] <= 0.0 else &"attack"))
				if bd > 5.0 and not Input.is_key_pressed(KEY_W): var ev := InputEventKey.new(); ev.keycode = KEY_W; ev.physical_keycode = KEY_W; ev.pressed = true; Input.parse_input_event(ev)
				elif bd < 3.0 and Input.is_key_pressed(KEY_W): var ev := InputEventKey.new(); ev.keycode = KEY_W; ev.physical_keycode = KEY_W; ev.pressed = false; Input.parse_input_event(ev)
		for b in d.bots:
			if not b.alive(): continue
			if b.flying: flew[b.title] = true
			if b.global_position.y < ar.height(b.global_position.x, b.global_position.z) - 1.5: sunk[b] = sunk.get(b, 0) + 1; low = maxi(low, sunk[b])      # hụt chân ở mép đảo thì được kéo lên ngay, chỉ sợ chìm mãi
			else: sunk[b] = 0
			if b.sit or not b.kiep.is_empty() or b.wish.length() < 0.1: last.erase(b)      # ngồi thiền hay độ kiếp thì đứng yên là đúng
			if t % 120 == 0:
				if last.has(b) and (last[b] as Vector3).distance_to(b.global_position) < 0.35: run[b] = run.get(b, 0) + 1; still[b.title] = maxi(still.get(b.title, 0), run[b])
				else: run[b] = 0
				last[b] = b.global_position
	var dod := 0; for b in d.bots: dod += b.dodges
	for b in d.bots: if b.alive(): who[b.title] = roundi(b.hp)
	print("  hạt %s %s | %.0f giây | %s | người chơi bị trúng %d, còn %d máu | né %d | bay %s | đứng im %s | còn sống %s | %.2f ms/nhịp" % [a[0], mode, t / 60.0, d.result, hits[0], roundi(p.hp), dod, flew.keys(), still, who, (Time.get_ticks_usec() - t0) / 1000.0 / t])
	ok(d.result != "", "trận có kết quả"); ok(low < 180, "không ai lọt đất (lâu nhất %d khung)" % low); ok(dod > 0 or mode == "đứng", "bot biết né")
	var stuck := 0; for k in still: stuck = maxi(stuck, still[k])
	ok(stuck < 3, "không ai kẹt quá 6 giây liền")
	if p.dead:
		m.hud.again(); await fr(20); ok(d.left() == 6 and not p.dead and p.hp == p.top and p.hero.visible, "đấu lại thì hồi sinh đủ")
	d.start(); await fr(200)
	for b in d.bots: b.hurt(999, Vector3.FORWARD, p)
	await fr(5); ok(d.result.begins_with("Đệ nhất"), "hạ hết thì thắng: " + d.result)
	m.hud.toggle_match(); await fr(10); ok(not d.running and ar.dummies[0].visible and ar.targets.size() == ar.dummies.size() + 1, "thoát trận trả lại bãi tập")
	print("KẾT QUẢ bot %s %s: %s" % [a[0], mode, "tất cả đạt" if bad == 0 else "%d lỗi" % bad]); quit(bad)
