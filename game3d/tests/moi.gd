extends SceneTree
## Các chiêu mới: đứng yên thì trúng, chạy ngang thì thoát hoặc đỡ đau, không để sót đồ. -- phần/tổng
var bad := 0
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func wait(t: float) -> void: await create_timer(t, true, true).timeout
func _go() -> void:
	root.size = Vector2i(1280, 720); seed(5)
	var a := OS.get_cmdline_user_args(); var part := int(a[0]); var all := int(a[1])
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); m.duel.path = false; await wait(0.4)
	var p: Player = m.player; var r: CameraRig = m.rig; var ar: Arena = m.arena; var sp := ar.spells
	m.hud.toggle_match(); await wait(0.2)
	var b: Bot = m.duel.bots[0]; var c: Bot = m.duel.bots[1]
	for i in range(2, 5): (m.duel.bots[i] as Bot).position = Vector3(40, 30, 40 + i * 3)
	var gap := {&"vinh_da": 7.0, &"kim_lien": 6.0, &"lien_dai": 3.5, &"tieu_lien": 7.0, &"khoi_loi": 3.5, &"huyen_vu": 12.0, &"phap_thien": 6.0, &"tam_muoi": 6.0, &"hon_lang": 6.0, &"nhien_huyet": 3.5, &"am_duong": 6.0, &"tam_dau": 6.0, &"tat_dau": 10.0}
	var full := {&"than_ngoai": 95, &"kim_dau": 85, &"tam_dau": 60, &"kiem_ti": 95, &"tuy_tien": 105, &"kim_giao": 95, &"hoang_ha": 90, &"that_tien": 95, &"tat_dau": 70, &"nguyen_tu": 95, &"cuu_long": 95, &"cuu_trung": 95, &"toai_kinh": 85, &"chuc_long": 85, &"cot_son": 85, &"diet_chi": 95, &"ngu_chi": 95, &"tu_tuyet": 95, &"am_duong": 80, &"bich_hai": 90, &"dinh_than": 24, &"hoan_vi": 36, &"phi_sa": 34, &"tam_muoi": 38, &"chi_dia": 38, &"dinh_hai": 40, &"khon_tien": 28, &"hon_lang": 36, &"tram_tien": 40, &"loi_duc": 38, &"nhien_huyet": 40, &"nguyen_than": 40, &"thao_thiet": 95, &"phap_thien": 55, &"tu_ly": 60, &"suc_dia": 30, &"ho_phong": 60, &"van_kiem": 60, &"tam_ton": 90, &"kiem_loi": 70, &"khai_thien": 70, &"luan_hoi": 75, &"tam_the": 80, &"phien_thien": 70, &"van_tinh": 60, &"thanh_long": 80, &"phuong_hoang": 90, &"bach_ho": 90, &"huyen_vu": 65, &"con_bang": 70, &"van_quy": 60, &"vinh_da": 60, &"huyet_nguyet": 80, &"thien_nhan": 85, &"dai_nhat": 80, &"lien_dai": 30, &"son_ha": 90, &"lo_dinh": 85, &"loi_kiep": 100, &"hoa_lien": 95, &"quang_am": 65, &"tinh_ha": 60, &"hoang_tuyen": 110, &"pha_hieu": 30, &"minh_vuong": 15, &"quy_trao": 25, &"anh_phan": 30, &"phe_hon": 35, &"loi_chi": 30, &"tieu_lien": 40}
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
		if not id in [&"kim_dau", &"tat_dau", &"dinh_than", &"hoan_vi", &"khon_tien", &"hon_lang", &"tram_tien", &"loi_duc", &"nhien_huyet", &"nguyen_than", &"loi_chi", &"phe_hon", &"minh_vuong", &"suc_dia"]: ok(loss[1] < loss[0] * (0.78 if ult else 0.6), "  chạy ngang mất %d" % loss[1])      # tuyệt kỹ còn dư chấn, phải nhảy hoặc lướt mới thoát hẳn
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
		m.hud.toggle_match(); await wait(0.2); var k: BangChieu = m.panel; k.toggle(); await process_frame; k._layout(); var many := k._cells.size(); k.ult_tab = true; k._layout(); many += k._cells.size(); ok(k.visible and many == Spells.ORDER.size(), "bảng chọn có đủ %d chiêu" % many)
		k.put(&"loi_kiep", &"skill1"); k.put(&"phe_hon", &"skill2"); ok(p.slots[&"skill3"] == &"loi_kiep" and p.slots[&"skill2"] == &"phe_hon", "bấm là mang vào đúng ô"); k.toggle(); ok(not k.visible, "đóng bảng")
		for id in Spells.ORDER: sp.cast(id, p, Vector3(0, 0, -1), null)
		await wait(1.4); m.hud.toggle_match(); await wait(0.3); ok(sp._live.is_empty() and sp.dao.lags.is_empty(), "vào trận giữa lúc tung %d chiêu vẫn sạch" % Spells.ORDER.size())
	if part == 2:
		await reset.call(12.0); await wait(0.1); ar.live = true; b._rest_t = 99.0; m.duel.wait = 0.0; p.slots = {&"skill1": &"hoa", &"skill2": &"kim", &"skill3": &"cu_chuong"}; p.spare = {&"skill1": &"moc", &"skill2": &"thuy", &"skill3": &"thien_kiem"}
		p.press(&"skill3"); await wait(0.3); var left: float = p.cd[&"skill3"]; m.hud.fire(&"swap"); ok(p.slots[&"skill3"] == &"thien_kiem" and p.cd[&"skill3"] == Player.CHANGE_ULT and p.cd[&"skill1"] == Player.CHANGE, "giữa trận đổi cả bộ, tuyệt kỹ mới chờ 3 giây")
		await wait(3.2); p.press(&"skill3"); ok(p.cd[&"skill3"] > 10.0, "  tung được tuyệt kỹ thứ hai"); m.hud.fire(&"swap"); ok(p.slots[&"skill3"] == &"cu_chuong" and absf(p.cd[&"skill3"] - (left - 3.2)) < 0.2, "  chiêu cũ vẫn đang hồi tiếp, còn %.1f giây" % p.cd[&"skill3"])
		m.panel.toggle(); ok(m.panel.visible, "  mở được bảng chiêu giữa trận"); m.panel.put(&"loi_kiep", &"skill1"); ok(p.slots[&"skill3"] == &"loi_kiep" and not m.panel.visible, "  chọn xong bảng tự đóng"); ar.live = false
	if part == 3:
		var tap := func(q: Vector2, down: bool, i: int) -> void: var t := InputEventScreenTouch.new(); t.index = i; t.position = m.hud.get_viewport().get_screen_transform() * q; t.pressed = down; Input.parse_input_event(t); Input.flush_buffered_events()
		p.revive(Vector3(0, 0.1, 8), PI); if m.duel.running: m.hud.toggle_match()
		await wait(0.2); tap.call(Vector2(165, m.hud.size.y - 165), true, 0); await wait(0.1); tap.call(m.hud._panel_rect().get_center(), true, 1); await wait(0.1); ok(m.panel.visible, "chạm tay mở được bảng chiêu"); tap.call(m.hud._panel_rect().get_center(), false, 1); tap.call(Vector2(165, m.hud.size.y - 165), false, 0); await wait(0.1); ok(m.hud._stick_id == -1, "  nhấc ngón khi bảng mở thì thả cần ảo")
		tap.call(m.panel._tab(1).get_center(), true, 0); await wait(0.1); tap.call(m.panel._tab(1).get_center(), false, 0); await wait(0.1); ok(m.panel.ult_tab, "  chạm mở trang tuyệt kỹ"); tap.call((m.panel._cells[&"bach_ho"] as Rect2).get_center(), true, 0); await wait(0.1); ok(p.slots[&"skill3"] == &"bach_ho", "  chạm vào chiêu là mang được"); tap.call((m.panel._cells[&"bach_ho"] as Rect2).get_center(), false, 0); tap.call(m.panel._close().get_center(), true, 0); await wait(0.1); ok(not m.panel.visible, "  chạm Đóng thì đóng")
		tap.call(m.hud._guide_rect().get_center(), true, 0); await wait(0.1); ok(m.guide.visible, "chạm mở được cẩm nang"); tap.call(m.hud._guide_rect().get_center(), false, 0); tap.call(m.guide.tab(1).get_center(), true, 0); await wait(0.1); ok(m.guide.page == 1, "  sang trang các vùng đất"); tap.call(m.guide.tab(1).get_center(), false, 0); tap.call(m.guide.close().get_center(), true, 0); await wait(0.1); ok(not m.guide.visible, "  chạm Đóng thì đóng"); tap.call(m.guide.close().get_center(), false, 0)
	if part == 5 or part == 6:
		var late := {&"cu_chuong": 2.0, &"thien_kiem": 2.0, &"thanh_long": 3.8, &"huyen_vu": 4.0, &"khai_thien": 3.4, &"kiem_loi": 3.2, &"luan_hoi": 3.2, &"phien_thien": 4.5, &"hoang_tuyen": 1.7, &"van_kiem": 6.2, &"son_ha": 4.5, &"tam_ton": 4.1, &"hoa_lien": 3.0, &"hoa": 1.9}
		for i in late.size():
			if i % 2 != part - 5: continue
			var id: StringName = late.keys()[i]; var g: float = gap.get(id, 12.0)
			await reset.call(g); await wait(0.15); var home := b.global_position; sp.cast(id, p, Vector3(0, 0, -1), b); var t := 0.0; home.z -= 14.0 if id == &"huyen_vu" else 0.0; var lost := 0.0
			while t < late[id] + 0.6:
				await physics_frame; t += 1.0 / 60.0
				if t > late[id] - 0.25 and t < late[id]: b.position = home + Vector3(0, 40, 0); b.velocity = Vector3.ZERO; b.hp = Player.MAX_HP; sp._burn.clear()
				elif t >= late[id] and t < late[id] + 0.03: b.position = home; b.hp = Player.MAX_HP
				lost = maxf(lost, Player.MAX_HP - b.hp) if t > late[id] + 0.03 else 0.0
			ok(lost > 1.0, "%s: bước vào lúc chưa tan (giây %.1f) mất %d" % [Spells.LIST[id]["name"], late[id], lost])
			await wait(9.0); b.revive(home, 0.0); await wait(1.0); ok(b.hp == Player.MAX_HP, "  tan hết thì đứng vào không sao")
	if part == 7:
		for who: Player in [b, p]:
			var foe: Player = p if who == b else b
			await reset.call(9.0); await wait(0.1); ar.live = true; b.foe = p; b._rest_t = 0.0; b.skill = 0.0; sp.cast(&"quang_am", foe, Vector3(0, 0, 1 if who == p else -1), who); await wait(1.0)
			if who == p: who.press(&"jump")
			await wait(0.35); ok(who.lag_t > 0.0, "ngưng thời gian: %s bị giữ" % ("bot" if who == b else "người chơi")); who.cd[&"attack"] = 1.0; who.hp = Player.MAX_HP; var spot := who.global_position; var shots := 0
			for f in 110:
				await physics_frame
				if who == p: who.wish = Vector2(1, 0); who.press([&"attack", &"dash", &"jump"][f % 3])
				if ar._shots.any(func(x: Dictionary) -> bool: return x["by"] == who and x["t"] < 0.05 and x["t"] > 0.0): shots += 1
			ok(who.global_position.distance_to(spot) < 0.05 and who.cd[&"attack"] == 1.0 and shots == 0, "  đứng yên %.2f mét, không ra chiêu, hồi chiêu dừng" % who.global_position.distance_to(spot))
			await wait(0.9); ok(who.hp < Player.MAX_HP - 40.0, "  hết giờ thì ăn đòn, còn %d" % who.hp); await wait(0.6); ok(who.lag_t == 0.0 and who.global_position.distance_to(spot) > 0.2, "  cử động lại được"); ar.live = false
			await wait(1.0)
	if part == 4:
		for q: Array in [[3.0, 90, 5.4], [5.0, 140, 9.0]]:
			await reset.call(12.0); await wait(0.1); p.slots[&"skill3"] = &"van_tinh"; p.niem = q[0]; b.guard(400.0, 60.0); p.press(&"skill3"); await wait(q[0] + 1.6); ok(p.charge == &"" and b.hp == Player.MAX_HP, "niệm %d giây: khóa tâm rồi, chưa giáng" % q[0])
			await wait(4.8); var lost := Player.MAX_HP - b.hp
			if q[0] == 5.0: ok(lost >= q[1] and lost < 190.0 and b.shield == 0.0, "  mức ba xuyên khiên, mất %d" % lost)
			else: ok(lost == 0.0 and b.shield <= 400.0 - q[1] and b.shield > 210.0, "  mức hai bị khiên chặn, khiên mất %d" % (400.0 - b.shield))
			var spot := b.global_position; ok(sp.tinh.slick(spot), "  mặt đất trơn"); await wait(6.5); ok(not sp.tinh.slick(spot) and sp.tinh.glass.is_empty(), "  hết trơn")
		await reset.call(12.0); await wait(0.1); p.niem = 5.0; p.press(&"skill3"); await wait(7.0 - 1.9)
		for f in 110: await physics_frame; b.position.x += Player.SPRINT / 60.0
		await wait(4.0); ok(b.hp == Player.MAX_HP, "chạy nhanh trong hai giây báo trước thì thoát mức ba"); await wait(6.0)
		await reset.call(12.0); await wait(0.1); p.niem = 0.0; p.hold(&"skill3"); p.press(&"skill3"); await wait(3.4); ok(p.charge == &"skill3" and p.charge_t > 3.0, "giữ nút thì vẫn niệm"); p.release(&"skill3"); await wait(0.1); ok(p.charge == &"" and p.cd[&"skill3"] > 0.0, "thả nút thì khóa tâm"); await wait(6.0)
		await reset.call(12.0); await wait(0.1); p.hold(&"skill3"); p.press(&"skill3"); await wait(1.5); p.press(&"dash"); await wait(4.0); ok(p.charge == &"" and b.hp == Player.MAX_HP and sp._live.is_empty(), "lướt thì hủy chiêu, trời sáng lại")
		await reset.call(12.0); await wait(0.1); p.hold(&"skill3"); p.press(&"skill3"); await wait(1.5); p.toss(0.6); await wait(4.0); ok(p.charge == &"" and b.hp == Player.MAX_HP, "bị hất tung thì đứt chiêu")
		sp.tinh.glass.append([Vector3(0, 0, 8), 30.0]); await reset.call(12.0); sp.tinh.glass.append([Vector3(0, 0, 8), 30.0]); p.wish = Vector2(0, -1); m.set_process(false); await wait(0.25); var ice := Vector2(p.velocity.x, p.velocity.z).length(); sp.tinh.glass.clear(); p.velocity = Vector3.ZERO; await wait(0.25); var dry := Vector2(p.velocity.x, p.velocity.z).length(); ok(ice < dry * 0.5, "lấy đà trên thủy tinh %.1f, trên đất %.1f" % [ice, dry]); p.wish = Vector2.ZERO; m.set_process(true)
	print("KẾT QUẢ mới %d: " % part, "tất cả đạt" if bad == 0 else "%d lỗi" % bad); quit(bad)
