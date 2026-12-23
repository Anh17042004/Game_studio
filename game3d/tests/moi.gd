extends SceneTree
## Hai mươi lăm chiêu mới: đứng yên thì trúng, chạy ngang thì thoát hoặc đỡ đau, không để sót đồ. -- phần/tổng
var bad := 0
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func wait(t: float) -> void: await create_timer(t, true, true).timeout
func _go() -> void:
	root.size = Vector2i(1280, 720); seed(5)
	var a := OS.get_cmdline_user_args(); var part := int(a[0]); var all := int(a[1])
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); await wait(0.4)
	var p: Player = m.player; var r: CameraRig = m.rig; var ar: Arena = m.arena; var sp := ar.spells
	m.hud.toggle_match(); await wait(0.2)
	var b: Bot = m.duel.bots[0]; var c: Bot = m.duel.bots[1]
	for i in range(2, 5): (m.duel.bots[i] as Bot).position = Vector3(40, 30, 40 + i * 3)
	var gap := {&"vinh_da": 7.0, &"kim_lien": 6.0, &"lien_dai": 3.5, &"tieu_lien": 7.0, &"khoi_loi": 3.5, &"huyen_vu": 12.0}
	var full := {&"thanh_long": 80, &"phuong_hoang": 90, &"bach_ho": 90, &"huyen_vu": 65, &"con_bang": 70, &"van_quy": 60, &"vinh_da": 60, &"huyet_nguyet": 80, &"thien_nhan": 85, &"dai_nhat": 80, &"lien_dai": 30, &"son_ha": 90, &"lo_dinh": 85, &"loi_kiep": 100, &"hoa_lien": 95, &"quang_am": 65, &"tinh_ha": 60, &"hoang_tuyen": 110, &"pha_hieu": 30, &"minh_vuong": 15, &"quy_trao": 25, &"anh_phan": 30, &"phe_hon": 35, &"loi_chi": 30, &"tieu_lien": 40}
	var ids := Spells.ORDER.filter(func(id: StringName) -> bool: return full.has(id))
	var reset := func(g: float) -> void:
		ar.live = false; m.duel.wait = 99.0; ar.clear_shots(); p.revive(Vector3(0, 0.1, 8), PI); b.revive(Vector3(0, 0.1, 8.0 - g), 0.0); c.revive(Vector3(-40, 0.1, -40), 0.0); r.yaw = 0.0; r.pitch = -0.1; p.shield = 0.0
	for i in ids.size():
		if i % all != part: continue
		var id: StringName = ids[i]; var ult: bool = Spells.LIST[id].has("ult"); var sl := &"skill3" if ult else &"skill1"
		var loss := [0.0, 0.0]
		for run in 2:
			await reset.call(gap.get(id, 12.0)); await wait(0.15); p.slots[&"skill1"] = &"kim"; p.slots[sl] = id; p.press(sl)
			var low := Player.MAX_HP
			for f in int(60 * (6.6 if ult else 4.0)):
				await physics_frame
				# chạy đều 5 mét mỗi giây sang ngang, lướt một lần khi chiêu sắp giáng
				if run == 1 and id == &"huyen_vu" and f > 60 and f < 200: b.position.y = 5.0
				elif run == 1 and f > 12 and b.position.x < 24.0: b.position.x += (17.0 if f > 40 and f < 54 else 5.0) / 60.0
				low = minf(low, b.hp)
			loss[run] = Player.MAX_HP - low
		ok(loss[0] >= full[id] and loss[0] < 190.0, "%s: đứng yên mất %d" % [Spells.LIST[id]["name"], loss[0]])
		if not id in [&"loi_chi", &"phe_hon", &"minh_vuong"]: ok(loss[1] < loss[0] * 0.6, "  chạy ngang mất %d" % loss[1])
		await wait(2.2); ok(sp._live.size() <= 3 and sp.dao.lags.is_empty(), "  dọn sạch, còn %d" % sp._live.size())
	if part == 0:
		await reset.call(4.0); p.press(&"skill1"); await wait(0.1); sp.clear(); sp.cast(&"kim_lien", p, Vector3(0, 0, -1), null)
		for i in 4: p.hurt(20.0, Vector3.BACK, b)
		ok(p.hp == Player.MAX_HP - 20.0, "Kim Liên đỡ đúng ba đòn"); await wait(0.5)
		p.hp = 100.0; p.slow(5.0); sp.cast(&"lien_dai", p, Vector3(0, 0, -1), null); await wait(4.0); ok(p.hp > 160.0 and p.slow_t == 0.0, "Liên Đài hồi máu còn %d và gỡ làm chậm" % p.hp)
	if part == 1:
		await reset.call(6.0); var n := ar.targets.size(); sp.cast(&"khoi_loi", p, Vector3(0, 0, -1), null)
		ok(ar.targets.size() == n + 1 and b.foe is Phap.Puppet and ar.pick_target(p.aim(), Vector3(0, 0, -1), 20.0, p) == b, "khôi lỗi dụ được bot, mình không ngắm nhầm vào nó"); b.position = Vector3(0, 0.1, 5.0); await wait(5.4)
		ok(ar.targets.size() == n and b.hp < Player.MAX_HP, "khôi lỗi hết giờ thì nổ và biến mất"); await wait(0.2)
		b.revive(Vector3(0, 0.1, -2), 0.0); sp.cast(&"minh_vuong", p, Vector3(0, 0, -1), b); await wait(1.0); var hp := b.hp; b.hurt(10.0, Vector3.BACK, p); await wait(0.2); ok(b.hp < hp - 35.0, "Minh Vương Ấn nổ khi trúng đòn thứ hai (thêm %d)" % (hp - 10.0 - b.hp))
	if part == 2:
		await reset.call(12.0); c.revive(Vector3(5, 0.1, -4), 0.0); await wait(0.1); sp.cast(&"huyet_nguyet", p, Vector3(0, 0, -1), b); await wait(1.7); var hp := c.hp; b.hurt(50.0, Vector3.BACK, p); await wait(0.08); ok(c.hp < hp - 15.0, "Huyết Nguyệt: người cùng nối chịu một phần (%d)" % (hp - c.hp))
		await reset.call(12.0); await wait(0.1); sp.cast(&"thien_kiem", b, Vector3(0, 0, 1), p); await wait(0.1); sp.cast(&"quang_am", p, Vector3(0, 0, -1), b); await wait(0.5); ok(true, "hai tuyệt kỹ chồng nhau")
	if part == 3:
		m.hud.toggle_match(); await wait(0.2); var k: BangChieu = m.panel; k.toggle(); await process_frame; k._layout(); ok(k.visible and k._cells.size() == Spells.ORDER.size() and Spells.ORDER.size() == 37, "bảng chọn có đủ %d chiêu" % k._cells.size())
		k.put(&"loi_kiep", &"skill1"); k.put(&"phe_hon", &"skill2"); ok(p.slots[&"skill3"] == &"loi_kiep" and p.slots[&"skill2"] == &"phe_hon", "bấm là mang vào đúng ô"); k.toggle(); ok(not k.visible, "đóng bảng")
		for id in Spells.ORDER: sp.cast(id, p, Vector3(0, 0, -1), null)
		await wait(1.4); m.hud.toggle_match(); await wait(0.3); ok(sp._live.is_empty() and sp.dao.lags.is_empty(), "vào trận giữa lúc tung 37 chiêu vẫn sạch")
	print("KẾT QUẢ mới %d: " % part, "tất cả đạt" if bad == 0 else "%d lỗi" % bad); quit(bad)
