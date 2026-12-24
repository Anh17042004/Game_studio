extends SceneTree
## Hợp kỹ, đi đúng thao tác người chơi: tung R, đổi bộ, tung R. -- phần/tổng
var bad := 0
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func wait(t: float) -> void: await create_timer(t, true, true).timeout
func _go() -> void:
	root.size = Vector2i(1280, 720); seed(7)
	var a := OS.get_cmdline_user_args(); var part := int(a[0]); var all := int(a[1])
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); m.duel.path = false; await wait(0.4)
	var p: Player = m.player; var r: CameraRig = m.rig; var ar: Arena = m.arena; var sp := ar.spells
	m.hud.toggle_match(); await wait(0.2)
	var bots: Array = m.duel.bots; var b: Bot = bots[0]
	var set_up := func(x: StringName, y: StringName, live := false) -> void:
		ar.live = live; m.duel.wait = 0.0 if live else 99.0; ar.clear_shots(); p.revive(Vector3(0, 0.1, 8), PI); p.shield = 0.0; r.yaw = 0.0; r.pitch = -0.1; p.rest.clear()
		for i in 5: (bots[i] as Bot).revive([Vector3(0, 0.1, -4), Vector3(4, 0.1, -5), Vector3(-3.5, 0.1, -7), Vector3(40, 0.1, 40), Vector3(-40, 0.1, 40)][i], 0.0); bots[i]._rest_t = 99.0; bots[i].set_physics_process(false)
		p.slots = {&"skill1": &"hoa", &"skill2": &"kim", &"skill3": x}; p.spare = {&"skill1": &"moc", &"skill2": &"thuy", &"skill3": y}
		for k in p.cd: p.cd[k] = 0.0
	var n := 0
	for pair: Array in [[&"thanh_long", &"phuong_hoang", &"long_phung"], [&"phuong_hoang", &"thanh_long", &"long_phung"], [&"ho_phong", &"loi_kiep", &"loi_bao"], [&"loi_kiep", &"ho_phong", &"loi_bao"], [&"dai_nhat", &"huyet_nguyet", &"nhat_thuc"], [&"huyet_nguyet", &"dai_nhat", &"nhat_thuc"], [&"phap_thien", &"thien_kiem", &"cu_than"], [&"cuu_u", &"van_kiem", &"quy_khu"], [&"quang_am", &"tam_the", &"van_co"], [&"vinh_da", &"van_quy", &"quy_trieu"], [&"cu_chuong", &"tam_ton", &"hop_chuong"], [&"khai_thien", &"kiem_loi", &"pha_mon"], [&"tinh_ha", &"con_bang", &"do_hai"], [&"huyen_vu", &"bach_ho", &"ho_huyen"], [&"phien_thien", &"son_ha", &"son_an"], [&"lo_dinh", &"hoa_lien", &"dinh_lien"], [&"luan_hoi", &"hoang_tuyen", &"luc_hoang"], [&"bao_thap", &"thien_nhan", &"nhan_nguc"], [&"kim_than", &"lien_dai", &"toa_lien"], [&"tu_ly", &"van_tinh", &"tay_sao"]]:
		n += 1
		if (n - 1) % all != part: continue
		var name: String = Spells.LIST[pair[2]]["name"]
		await set_up.call(pair[0], pair[1], true); await wait(0.15)
		ok(sp.hop.hint(p).is_empty(), "%s từ %s: chưa tung thì chưa nhắc" % [name, pair[0]])
		p.press(&"skill3"); await wait(0.45)
		ok(sp.hop.hint(p).get("at", &"") == &"swap", "  tung chiêu đầu thì nhắc Đổi bộ"); var first: int = sp.act
		m.hud.fire(&"swap"); ok(sp.hop.hint(p).get("at", &"") == &"skill3" and p.cd[&"skill3"] == 0.0, "  đổi bộ xong tung được ngay, không chờ 3 giây")
		await wait(0.2); p.press(&"skill3"); await wait(0.35)
		ok(ar.shout.get("id", &"") == pair[2], "  hiện tên hợp kỹ (%s)" % ar.shout.get("id", &"")); ok(sp._live.filter(func(x: Dictionary) -> bool: return x.get("act", -1) == first).is_empty(), "  chiêu đầu đã tan vào hợp kỹ")
		ok(p.cd[&"skill3"] > 10.0 and p.rest.get(pair[0], 0.0) > 10.0, "  cả hai chiêu đều vào hồi (%.0f và %.0f giây)" % [p.cd[&"skill3"], p.rest.get(pair[0], 0.0)]); ok(sp.hop.hint(p).is_empty(), "  hết nhắc")
		await wait(7.6)
		var loss := bots.slice(0, 3).map(func(x: Bot) -> int: return int(Player.MAX_HP - x.hp))
		ok(loss[0] > 150 and loss[0] < 235 and loss[1] > 45 and loss[2] > 45, "  ba người đứng gần nhau mất %s máu" % [loss])
		await wait(2.0); ok(sp._live.size() <= 2, "  dọn sạch, còn %d" % sp._live.size())
	if part == 0:
		await set_up.call(&"thanh_long", &"phuong_hoang", false); await wait(0.1); p.press(&"skill3"); await wait(3.6); var had := Player.MAX_HP - b.hp; m.hud.fire(&"swap"); p.press(&"skill3"); await wait(4.4)
		ok(had > 60.0 and Player.MAX_HP - b.hp - had < 150.0, "chiêu đầu đã trúng (%d) rồi mới hợp thì phần sau yếu hơn (%d)" % [had, Player.MAX_HP - b.hp - had])
	if part == 1:
		await set_up.call(&"thanh_long", &"phuong_hoang", false); await wait(0.1); p.press(&"skill3"); await wait(6.5); m.hud.fire(&"swap"); p.press(&"skill3"); await wait(0.4); ok(ar.shout.get("id", &"") == &"phuong_hoang", "để quá 6 giây thì ra chiêu thường")
	if part == 2:
		await set_up.call(&"thanh_long", &"loi_kiep", true); await wait(0.1); p.press(&"skill3"); await wait(0.5); ok(sp.hop.hint(p).is_empty(), "không phải cặp thì không nhắc"); m.hud.fire(&"swap"); ok(p.cd[&"skill3"] == Player.CHANGE_ULT, "  và vẫn chờ 3 giây như cũ")
	if part >= 3:
		# né: chạy ngang ngay khi thấy vòng báo
		for id: StringName in HopKy.PAIRS.keys().slice([0, 4, 8, 12, 16][[3, 4, 5, 6, 7].find(part)], [4, 8, 12, 16, 99][[3, 4, 5, 6, 7].find(part)]):
			await set_up.call(&"thanh_long", &"phuong_hoang", false); await wait(0.1); sp.cast(id, p, Vector3(0, 0, -1), b)
			var low := Player.MAX_HP
			for f in 460:
				await physics_frame
				if f > 40 and b.position.x < 30.0: b.position.x += 5.0 / 60.0
				low = minf(low, b.hp)
			ok(Player.MAX_HP - low < 130.0, "%s: chạy ngang mất %d" % [Spells.LIST[id]["name"], Player.MAX_HP - low])
		sp.cast(&"loi_bao", p, Vector3(0, 0, -1), b); await wait(1.0); m.hud.toggle_match(); await wait(0.3); ok(sp._live.is_empty(), "thoát trận giữa chừng vẫn sạch")
	print("KẾT QUẢ hợp %d: %s" % [part, "tất cả đạt" if bad == 0 else "%d lỗi" % bad]); quit()
