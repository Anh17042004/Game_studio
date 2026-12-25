extends SceneTree
## Tự chơi: phím, chuột, cảm ứng, chiêu, va chạm. Có tham số thư mục thì chụp ảnh.
var bad := 0
var dir := ""
var part := ""
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0 and a[0] != "-": dir = a[0]
	if a.size() > 1: part = a[1]
	_go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func wait(t: float) -> void: await create_timer(t, true, true).timeout
func key(k: int, on: bool) -> void:
	var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = on; Input.parse_input_event(e)
func touch(i: int, p: Vector2, on: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = on; Input.parse_input_event(e)
func drag(i: int, p: Vector2, r: Vector2) -> void:
	var e := InputEventScreenDrag.new(); e.index = i; e.position = p; e.relative = r; Input.parse_input_event(e)
func shot(n: String) -> void:
	if dir == "": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir + "/" + n + ".png")
	print("  ảnh %s | lệnh vẽ %d | tam giác %d" % [n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
func _go() -> void:
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); m.duel.path = false
	var p: Player = m.player; var h: Hud = m.hud; var r: CameraRig = m.rig
	if dir == "": root.size = Vector2i(1280, 720)   # chạy không hình thì màn hình mặc định chỉ 64x64
	await wait(0.6)
	if part == "kiem": await _kiem(m, p, h, r); return
	if part == "phep": await _phep(m, p, h, r); return
	ok(p.is_on_floor() and absf(p.position.y) < 0.2, "đứng vững trên sân")
	await shot("1_dung")
	var z := p.position.z
	key(KEY_W, true); await wait(0.7)
	ok(p.position.z < z - 2.0, "W chạy về phía trước (%.1f m)" % (z - p.position.z))
	ok(Vector2(p.velocity.x, p.velocity.z).length() > 7.0, "đạt tốc độ chạy nhanh")
	await shot("2_chay")
	key(KEY_SPACE, true); key(KEY_SPACE, false); await wait(0.22)
	ok(p.position.y > 0.5, "nhảy cao %.2f m" % p.position.y)
	key(KEY_W, false); await wait(0.9)
	ok(p.is_on_floor(), "tiếp đất"); ok(p.velocity.length() < 0.3, "buông phím thì dừng")
	p.position = Vector3(0, 0.1, 4); p.velocity = Vector3.ZERO; await wait(0.2)
	var a := p.position; key(KEY_D, true); await wait(0.05); key(KEY_SHIFT, true); key(KEY_SHIFT, false); await wait(0.3)
	ok(p.position.distance_to(a) > 3.0, "lướt %.1f m" % p.position.distance_to(a)); ok(p.cd[&"dash"] > 2.0, "lướt có hồi chiêu")
	key(KEY_D, false); await wait(0.4)
	p.position = Vector3(0, 0.1, 4); r.yaw = 0.0; await wait(0.2)
	h.fire(&"attack"); await wait(1.0)
	var d: Dummy = m.arena.dummies[0]
	ok(d.hp < 150.0, "đánh thường tự ngắm trúng (còn %d)" % d.hp)
	h.fire(&"skill1"); await wait(0.55); await shot("3_dai_thu_an"); await wait(0.45)
	var hp := d.hp; ok(hp <= 100.0, "chiêu 1 trúng (còn %d)" % hp)
	await wait(0.1); h.fire(&"skill2"); await wait(0.30); await shot("4_phi_kiem"); await wait(0.8)
	ok(d.hp < hp - 30.0, "chiêu 2 trúng nhiều kiếm (còn %d)" % d.hp)
	p.slots[&"skill3"] = &"cu_chuong"; h.fire(&"skill3"); await wait(0.4); ok(p.cd[&"skill3"] > 0.0 and m.arena._dark > 0.0, "tuyệt kỹ tung ra, trời tối lại"); await wait(2.8); ok(m.arena._dark == 0.0, "trời sáng lại")
	var y := r.yaw; var c := Vector2(h.size.x * 0.6, 200)
	touch(3, c, true); drag(3, c + Vector2(80, 0), Vector2(80, 0)); await wait(0.1); ok(absf(r.yaw - y) > 0.2, "vuốt xoay camera"); touch(3, c, false)
	var zm := r.zoom; touch(4, c, true); touch(5, c + Vector2(100, 0), true); await wait(0.3); drag(5, c + Vector2(110, 0), Vector2(10, 0)); await wait(0.4); drag(5, c + Vector2(200, 0), Vector2(90, 0)); await wait(0.4)
	ok(r.zoom < zm, "chụm hai ngón để kéo gần"); touch(4, c, false); touch(5, c, false)
	var s := Vector2(170, h.size.y - 170); a = p.position
	touch(1, s, true); drag(1, s + Vector2(0, -100), Vector2(0, -100)); await wait(0.25); touch(2, h.at(&"attack"), true); await wait(0.5)
	ok(p.position.distance_to(a) > 1.2, "cần ảo điều khiển chạy"); ok(p.hold_attack and p.cd[&"attack"] > 0.0, "vừa chạy vừa đánh bằng hai ngón")
	await shot("5_cam_ung")
	touch(1, s, false); touch(2, s, false); await wait(0.1); ok(not p.hold_attack and h.stick == Vector2.ZERO, "nhấc tay thì thôi")
	for b in Hud.BUTTONS:
		for q in Hud.BUTTONS:
			if b != q and h.at(b).distance_to(h.at(q)) < Hud.BUTTONS[b][1] + Hud.BUTTONS[q][1]: ok(false, "nút %s đè %s" % [b, q])
	p.position = Vector3(0, 0.3, -15); r.yaw = 0.0; r.pitch = 0.02; await wait(0.4); await shot("6_cong")
	p.position = Vector3(30, m.arena.height(30, 30) + 0.3, 30); r.yaw = 2.6; await wait(0.7); ok(p.position.y > m.arena.height(p.position.x, p.position.z) - 0.4, "không lọt xuống đất ngoài sân"); await shot("7_rung")
	p.position = Vector3(200, 1, 0); await wait(4.0); ok(m.arena.solid(p.position), "không ra khỏi bản đồ")
	for q in 3: h.next_quality(); await wait(0.1)
	ok(h.quality == 2, "đổi ba mức đồ họa")
	print("KẾT QUẢ: ", "tất cả đạt" if bad == 0 else "%d lỗi" % bad); quit(bad)

## Phần ba: năm chiêu ngũ hành, đánh lên một tu sĩ đứng yên.
func _phep(m: Node3D, p: Player, h: Hud, r: CameraRig) -> void:
	var ar: Arena = m.arena
	# ngọc giản
	ok(ar.jades.size() == 12, "đủ mười hai ngọc giản"); ok(not p.can_learn(&"skill1", &"thien_kiem") and not p.can_learn(&"skill3", &"kim") and p.can_learn(&"skill3", &"thien_kiem"), "tuyệt kỹ chỉ vào ô thứ ba")
	var j: Jade = ar.jades[1]; p.position = j.position + Vector3(1.0, -1.2, 0); p.velocity = Vector3.ZERO; await wait(0.2)
	ok(h.near == j.id, "lại gần thì nhận ra ngọc giản " + String(h.near))
	h.fire(&"skill1"); ok(p.slots[&"skill1"] == &"moc" and p.cd[&"skill1"] == 0.0, "bấm ô chiêu để học, chưa tung chiêu")
	h.fire(&"skill2"); ok(p.slots[&"skill2"] == &"moc" and p.slots[&"skill1"] == &"kim", "học lại vào ô kia thì hai ô đổi chỗ")
	h.fire(&"skill2"); ok(p.cd[&"skill2"] > 1.0, "bấm lần nữa thì tung chiêu"); await wait(1.6)
	h.toggle_match(); await wait(0.2)
	ok(not ar.jades[0].visible, "vào trận thì cất ngọc giản")
	var b: Bot = m.duel.bots[0]
	for i in range(1, 5): (m.duel.bots[i] as Bot).position = Vector3(40, 30, 40 + i * 3)
	var reset := func(gap: float) -> void:
		ar.live = false; m.duel.wait = 99.0; ar.clear_shots(); p.revive(Vector3(0, 0.1, 8), PI); b.revive(Vector3(0, 0.1, 8.0 - gap), 0.0); r.yaw = 0.0; r.pitch = -0.1
	var go := func(id: StringName) -> void: p.slots[&"skill1"] = id; p.slots[&"skill2"] = &"hoa" if id != &"hoa" else &"kim"; p.press(&"skill1")
	await reset.call(8.0); await wait(0.3); go.call(&"kim"); await wait(1.0)
	ok(absf(Player.MAX_HP - b.hp - 65.0 * Spells.TUNE[&"kim"]) < 1.0, "Kim: đủ năm kiếm trúng (mất %d)" % (Player.MAX_HP - b.hp))
	await reset.call(8.0); await wait(0.2); b.guard(70.0, 9.0); go.call(&"kim"); await wait(1.0)
	ok(b.hp < Player.MAX_HP - 25.0 and b.shield > 20.0, "Kim: xuyên nửa khiên (máu %d, khiên %d)" % [b.hp, b.shield])
	await reset.call(9.0); await wait(0.2); p.hp = 100.0; go.call(&"moc"); var tied := false
	for i in 70: await physics_frame; tied = tied or b.bound_t > 0.0
	ok(b.hp < 270.0 and tied, "Mộc: trúng và trói (mất %d)" % (Player.MAX_HP - b.hp)); ok(p.hp > 105.0, "Mộc: hút máu (%d)" % p.hp)
	await reset.call(8.0); await wait(0.2); go.call(&"thuy"); await wait(0.7); b.position += Vector3(3.8, 0, 0); var x := b.position.x; await wait(1.1)
	ok(b.position.x < x - 1.5, "Thủy: hút về tâm (%.1f m)" % (x - b.position.x)); ok(b.slow_t > 0.0, "Thủy: làm chậm"); await wait(1.2); ok(b.hp < 280.0, "Thủy: gây sát thương (mất %d)" % (Player.MAX_HP - b.hp))
	await reset.call(8.0); await wait(0.2); go.call(&"thuy"); await wait(0.8); b.position = Vector3(3.0, 0.1, 0); b._dash_dir = Vector3(1, 0, 0); b._dash_t = 0.24; x = b.position.x; await wait(0.25); ok(b.position.x > x + 2.5, "Thủy: lướt thì thoát được")
	await reset.call(9.0); await wait(0.2); go.call(&"hoa"); await wait(0.9); var hp := b.hp; await wait(3.0)
	ok(hp < 270.0, "Hỏa: nổ trúng (mất %d)" % (Player.MAX_HP - hp)); ok(b.hp <= hp - 14.0, "Hỏa: cháy thêm %d" % (hp - b.hp))
	await reset.call(3.5); await wait(0.2); go.call(&"tho"); var up := 0.0; var y := b.position.y
	for i in 50: await physics_frame; up = maxf(up, b.position.y - y)
	ok(b.hp < 280.0 and up > 0.4, "Thổ: hất tung %.1f m" % up); ok(p.shield > 60.0, "Thổ: có khiên %d" % p.shield)
	hp = p.hp; p.hurt(30.0, Vector3.BACK, b); ok(p.hp == hp and p.shield < 45.0, "khiên đỡ thay máu"); await wait(6.0); ok(p.shield == 0.0 and ar.spells._shells.is_empty(), "khiên hết giờ thì tan")
	for id: StringName in [&"cu_chuong", &"thien_kiem", &"kim_than", &"bao_thap"]:
		await reset.call(12.0); await wait(0.2); p.slots[&"skill3"] = id; p.press(&"skill3"); await wait(0.9)
		ok(b.hp == Player.MAX_HP, "%s: báo trước, chưa gây sát thương" % Spells.LIST[id]["name"]); await wait(0.7)
		ok(b.hp < 230.0 and b.stun_t > 0.0, "%s: trấn áp (mất %d)" % [Spells.LIST[id]["name"], Player.MAX_HP - b.hp]); await wait(2.2); ok(b.stun_t == 0.0, "rồi đứng dậy được")
		await reset.call(12.0); await wait(0.2); p.press(&"skill3"); await wait(0.5); b.position += Vector3(8.5, 0, 0); await wait(1.7); ok(b.hp > Player.MAX_HP - 45.0, "chạy khỏi vòng báo trước thì chỉ dính dư chấn (mất %d)" % (Player.MAX_HP - b.hp))
	await reset.call(12.0); await wait(0.2); p.slots[&"skill3"] = &"cuu_u"; b.position.x = 5.0; p.press(&"skill3"); await wait(0.2); b.position.x = 5.0; await wait(1.0); x = Vector2(b.position.x, b.position.z).length(); await wait(2.8); ok(b.hp < 240.0, "Cửu U Thôn Thiên: hút và nổ (mất %d)" % (Player.MAX_HP - b.hp))
	await reset.call(8.0); await wait(0.2); b.bind(0.6); await wait(0.9); b.bind(0.6); ok(b.bound_t <= 0.0, "vừa hết trói thì miễn nhiễm, không bị khóa liên tục")
	for id in Spells.ORDER: ar.spells.cast(id, p, Vector3(0, 0, -1), b)
	await wait(0.2); h.toggle_match(); await wait(0.3); ok(ar.spells._live.is_empty() and not m.duel.running, "thoát trận giữa lúc tung chiêu vẫn sạch")
	for id in Spells.ORDER: ar.spells.cast(id, p, Vector3(0, 0, -1), null)
	await wait(20.5); ok(ar.spells._live.is_empty() and ar.spells._b.all(func(x: Dictionary) -> bool: return x["life"] < 1.0 or (x["c"] as Color).is_equal_approx(TieuGioi.TINT)), "tung vào chỗ trống thì tự dọn hết")
	print("KẾT QUẢ phép: ", "tất cả đạt" if bad == 0 else "%d lỗi" % bad); quit(bad)

## Phần hai: chém liên hoàn và ngự kiếm.
func _kiem(m: Node3D, p: Player, h: Hud, r: CameraRig) -> void:
	var d: Dummy = m.arena.dummies[0]; var a := p.position
	# chuỗi chém: lao tới địch, ba nhát khác nhau
	for x: Dummy in m.arena.dummies: x.hp = 150.0
	p.position = d.global_position + Vector3(0, 0.05, 5.0); p.velocity = Vector3.ZERO; r.yaw = 0.0; r.pitch = -0.16; await wait(0.2)
	var seen := {}; p.hold_attack = true
	for i in 26: await wait(0.07); seen[p._combo] = true
	p.hold_attack = false; await wait(0.3)
	ok(seen.size() == 3, "chém liên hoàn đủ ba nhát"); ok(p.position.distance_to(d.global_position) < 3.0, "lao tới sát địch (%.1f m)" % p.position.distance_to(d.global_position)); ok(d.hp < 100.0, "chém trúng liên tiếp (còn %d)" % d.hp)
	# ngự kiếm
	p.position = Vector3(0, 0.1, 12); p.velocity = Vector3.ZERO; await wait(0.3)
	h.fire(&"jump"); p.release_jump(); await wait(0.25); h.fire(&"jump"); p.release_jump(); await wait(0.6)
	ok(p.flying and p.hero.board.visible and not p.hero.sword.visible, "nhảy lần nữa thì đứng lên kiếm bay")
	var y0 := p.position.y; touch(1, h.at(&"jump"), true); await wait(1.2); ok(p.position.y > y0 + 4.0, "giữ Nhảy bay lên (%.1f m)" % p.position.y); touch(1, h.at(&"jump"), false)
	ok(p.flying, "giữ lâu rồi nhả thì vẫn bay")
	a = p.position; key(KEY_W, true); await wait(0.8); ok(p.position.distance_to(a) > 6.0, "bay tới %.1f m" % p.position.distance_to(a)); h.fire(&"dash"); await wait(0.45); ok(p.velocity.length() > 18.0, "tăng tốc khi bay (%.0f m/s)" % p.velocity.length()); key(KEY_W, false)
	h.fire(&"attack"); await wait(0.3); ok(p.flying, "vừa bay vừa ra chưởng"); await wait(0.5)
	p.position = Vector3(0, 60, 0); await wait(1.0); ok(p.position.y < 50.0, "không bay quá trần")
	p.position = Vector3(0, 2.0, 12); p.velocity = Vector3.ZERO; h.fire(&"jump"); p.release_jump(); ok(not p.flying, "chạm nhẹ Nhảy thì đáp"); await wait(1.2); ok(p.is_on_floor() and p.hero.sword.visible, "đáp đất, kiếm về tay")
	print("KẾT QUẢ kiếm: ", "tất cả đạt" if bad == 0 else "%d lỗi" % bad); quit(bad)
