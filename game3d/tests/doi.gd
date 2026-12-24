extends SceneTree
## Hai máy trong một tiến trình, nối qua mạng thật (ENet) và chạy đúng giờ thật: -- cổng luat | -- cổng chieu phần tổng
var bad := 0; var n_ok := 0
var A: Node3D; var B: Node3D
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if c: n_ok += 1
	else: bad += 1
func fr(n: int) -> void: for i in n: await physics_frame
func until(f: Callable, s: float) -> bool:
	var t := Time.get_ticks_msec()
	while not f.call():
		if Time.get_ticks_msec() - t > s * 1000.0: return false
		await process_frame
	return true
func world() -> Node3D:
	var v := SubViewport.new(); v.own_world_3d = true; v.size = Vector2i(320, 180); root.add_child(v)
	var m: Node3D = load("res://main.tscn").instantiate(); v.add_child(m); return m
func put(m: Node3D, x: float, z: float, yaw: float) -> void:
	var p: Player = m.player
	p.global_position = Vector3(x, m.arena.height(x, z) + 0.05, z); p.velocity = Vector3.ZERO; p.reset_physics_interpolation(); p.face = yaw + PI; p.rig.yaw = yaw; p.rig.pitch = -0.05
## Đặt biến XAU=cổng thì khách đi qua cổng đó (tests/mang_xau.mjs) để thử mạng yếu.
func link(port: int) -> void:
	A.net.port = port; B.net.port = int(OS.get_environment("XAU")) if OS.has_environment("XAU") else port
	A.net.open(); ok(A.net.state == Mang.OPEN and A.net.code.length() == 5, "mở phòng, mã " + A.net.code)
	B.net.join(A.net.code); ok(await until(func(): return A.net.linked() and B.net.linked(), 5.0), "hai máy nối được")
func fight() -> bool:
	A.net.set_ready(true); B.net.set_ready(true)
	if not await until(func(): return A.duel.solo and B.duel.solo and A.duel.result == "" and B.duel.result == "", 3.0): return false
	return await until(func(): return A.arena.live and B.arena.live, 5.0)
func _go() -> void:
	var a := OS.get_cmdline_user_args(); var mode: String = a[1]
	A = world(); B = world(); await fr(20)
	await link(int(a[0]))
	if mode == "luat": await rules()
	elif mode == "dau": await clash(int(a[2]))
	else: await skills(int(a[2]), int(a[3]))
	print("KẾT QUẢ %s: %d đạt, %d hỏng" % [" ".join(a), n_ok, bad]); quit(mini(bad, 1))
func rules() -> void:
	var pa: Player = A.player; var pb: Player = B.player
	A.net.set_ready(true); await fr(20); ok(B.net.ready_you and not A.duel.solo, "một người sẵn sàng thì chưa vào trận")
	A.net.set_ready(false); await fr(20)
	A.panel.toggle(); B.room.toggle()
	ok(await fight(), "cả hai sẵn sàng thì vào trận")
	ok(not A.panel.visible and not B.room.visible, "vào trận thì đóng bảng")
	var ra: Khach = A.duel.rival; var rb: Khach = B.duel.rival
	ok(ra.global_position.distance_to(pb.global_position) < 0.5 and rb.global_position.distance_to(pa.global_position) < 0.5, "hai bên thấy nhau đúng chỗ")
	ok(pa.global_position.distance_to(pb.global_position) > 60.0, "xuất phát cách xa")
	# chạy: bóng bám sát và đi mượt
	put(A, -6, 10, 0.0); put(B, 0, -2, PI); await fr(15)
	var far := 0.0; var jump := 0.0; var was := rb.global_position
	var ev := InputEventKey.new()
	for i in 70:
		pa.wish = Vector2(1, 0); pa.sprint = true      # main đặt lại mỗi khung nên ép ngay trước nhịp vật lý
		await physics_frame
		pa.wish = Vector2(1, 0)
		if i > 12:
			far = maxf(far, rb.global_position.distance_to(pa.global_position)); jump = maxf(jump, was.distance_to(rb.global_position))
		was = rb.global_position
	print("  bóng lệch xa nhất %.2f m, bước dài nhất một khung %.2f m, đi được %.1f m, trễ %d ms" % [far, jump, pa.global_position.x + 6.0, A.net.ping])
	ok(pa.global_position.x > -4.0, "người chơi chạy được"); ok(far < 1.6 and jump < 0.6, "bóng bám sát, không giật")
	# chém gần
	put(A, 0, 0, 0.0); put(B, 0, -2.0, PI); await fr(20)
	pb.hp = 300.0; pa.press(&"attack"); await fr(40)
	ok(pb.hp < 299.0, "chém trúng thì máu bên kia tụt: %.0f" % pb.hp); ok(absf(ra.hp - pb.hp) < 3.0, "hai máy cùng thấy số máu đó: %.0f" % ra.hp); ok(pa.hp == 300.0, "người chém không mất máu")
	# lướt né
	await fr(30); pb.hp = 300.0; pb._calm = 0.0; ra.felt = 0.0; pa.press(&"attack"); await fr(6); pb._dash_t = 0.6; pb._dash_dir = Vector3.ZERO; await fr(30)
	ok(pb.hp == 300.0, "đang lướt thì chém không trúng")
	# chưởng khi bay
	put(A, 0, 6, 0.0); put(B, 0, -4, PI); await fr(10); pa._take_off(); await fr(40); ok(rb.flying, "bên kia thấy mình ngự kiếm"); pb.hp = 300.0; pb._calm = 0.0
	A.rig.pitch = -0.3; pa.cd[&"attack"] = 0.0; pa.press(&"attack"); await fr(70); ok(pb.hp < 300.0, "chưởng bay trúng: %.0f" % pb.hp); pa._land(); await fr(80); ok(not rb.flying, "đáp xuống thì bên kia cũng thấy")
	# gục và phân xử, chủ phòng thắng
	pb.hp = 5.0; pb.hurt(50.0, Vector3.FORWARD, rb); await fr(60)
	ok(A.duel.outcome == 1 and A.duel.result != "" and B.duel.outcome == -1, "chủ phòng thắng, khách thua: %s / %s" % [A.duel.result, B.duel.result]); ok(ra.dead, "đối thủ gục trên máy mình"); ok(not A.arena.live and not B.arena.live, "hết trận")
	# đấu lại, cùng gục thì hòa
	ok(await fight(), "đấu lại được"); ok(pb.hp == 300.0 and not B.duel.player.dead and not A.duel.rival.dead, "đấu lại thì hồi đủ")
	pa.hurt(999.0, Vector3.FORWARD, A.duel.rival); pb.hurt(999.0, Vector3.FORWARD, B.duel.rival); await fr(60)
	ok(A.duel.outcome == 0 and B.duel.outcome == 0 and A.duel.result != "" and B.duel.result != "", "cùng gục thì hòa ở cả hai máy")
	# khách thắng
	ok(await fight(), "trận ba"); pa.hurt(999.0, Vector3.FORWARD, A.duel.rival); await fr(60); ok(A.duel.outcome == -1 and B.duel.outcome == 1, "khách thắng, chủ phòng thua")
	# bỏ cuộc
	ok(await fight(), "trận bốn"); B.hud.toggle_match(); await fr(20); ok(A.duel.outcome == 1 and not B.duel.running and B.arena.targets.size() == B.arena.dummies.size() + 1, "thoát giữa trận là thua, về bãi tập: " + A.duel.result)
	ok(A.net.linked() and B.net.linked(), "vẫn ở chung phòng"); ok(A.arena.wire == null or A.duel.solo, "dây nối gọn")
	# mất mạng
	ok(await fight(), "trận năm"); B.net.leave(); await fr(30); ok(A.duel.outcome == 1 and A.duel.result != "" and A.net.state == Mang.OFF, "đối thủ rời mạng thì thắng: " + A.duel.result)
	A.hud.again(); await fr(5); ok(not A.duel.running, "về bãi tập được"); B.duel.stop()
	# mã sai, khác bản
	B.net.join("99999"); ok(B.net.state == Mang.OFF, "mã quá lớn bị từ chối"); B.net.join("12"); ok(B.net.state == Mang.OFF, "mã thiếu số bị từ chối")
	B.net.join(A.net.to_code("192.168.250.250")); ok(B.net.state == Mang.SEEK, "đang tìm"); ok(await until(func(): return B.net.state == Mang.OFF, 11.0), "không có phòng thì tự thôi")
	# máy không cho đọc địa chỉ thì vẫn mở được phòng và tự dò ra nhau
	for k: Array in [[true, true], [true, false], [false, true]]:
		B.net.leave(); A.net.leave(); await fr(5); A.net.blind = k[0]; B.net.blind = k[1]
		A.net.open(); ok(A.net.state == Mang.OPEN, "vẫn mở được phòng, mã " + A.net.code); B.net.join(A.net.code)
		ok(await until(func(): return A.net.linked() and B.net.linked(), 6.0), "tự dò ra nhau (chủ mù %s, khách mù %s)" % k); ok(A.net._ear == null and B.net._ear == null, "nối rồi thì thôi dò")
	A.net.blind = false; B.net.blind = false; B.net.leave(); await fr(10); ok(A.net.state == Mang.OFF, "khách rời thì phòng đóng")
	# tin hỏng không làm sập
	await link(int(OS.get_cmdline_user_args()[0])); ok(await fight(), "nối lại lần hai và vào trận")
	for x: Variant in [[], [1], ["x", 2, 3], [A.net.turn, "chieu", ["khong_co", 1]], [A.net.turn, "don", []], [A.net.turn, "chieu", ["khong_co", false, 1.0, 0, Vector3.ZERO, Vector3.ZERO, 0.0, 0.0, 0.0, 0]], [A.net.turn, "dong_tac", ["queue_free", []]], [A.net.turn, "dong_tac", ["act", ["khong", 1.0]]], [A.net.turn, "tha", [99, Vector3.INF]]]:
		A.net._peer.send(1, var_to_bytes(x), ENetPacketPeer.FLAG_RELIABLE)
	A.net._peer.send(1, PackedByteArray([1, 2, 3]), ENetPacketPeer.FLAG_RELIABLE); A.net._peer.send(0, var_to_bytes([A.net.turn, PackedFloat32Array([NAN, 1])]), 0); await fr(30)
	ok(B.net.linked() and is_instance_valid(B.duel.rival.hero), "tin hỏng bị bỏ qua")
## Đấu chiêu qua mạng. kiểu 0: chủ thắng, 1: khách thắng, 2: hòa, 3: đối thủ rời mạng giữa chừng và tin hỏng, 4: như 0 nhưng phim máy khách chậm 1,3 giây
func clash(kind: int) -> void:
	ok(await fight(), "vào trận")
	var pa: Player = A.player; var pb: Player = B.player
	var ca: DauChieu = A.arena.spells.clash; var cb: DauChieu = B.arena.spells.clash
	var slow := kind == 4
	if slow: kind = 0
	for lan in (2 if kind < 3 else 1):
		put(A, -4, 12, 0.0); put(B, 3, -10, PI); await fr(20)
		pa.hp = 300.0; pb.hp = 300.0; var cap: Array = [[&"dai_nhat", &"huyet_nguyet"], [&"thanh_long", &"tam_ton"], [&"van_quy", &"thao_thiet"], [&"phap_thien", &"tu_ly"], [&"con_bang", &"luan_hoi"], [&"loi_kiep", &"van_kiem"]][(kind + 3 * lan) % 6]; pa.slots[&"skill3"] = cap[0]; pb.slots[&"skill3"] = cap[1]; pa.cd[&"skill3"] = 0.0; pb.cd[&"skill3"] = 0.0
		var one := pa if (kind + lan) % 2 == 0 else pb; var two := pb if one == pa else pa
		var c2: DauChieu = cb if two == pb else ca
		one.press(&"skill3"); await fr(30)
		ok(c2.chance() > 0.0, "bên kia thấy nhắc đối chiêu"); two.press(&"skill3")
		ok(await until(func(): return ca.on and cb.on, 1.5), "cả hai máy cùng vào đấu chiêu (lần %d)" % (lan + 1))
		if not ca.on or not cb.on: return
		ok(ca._long == (lan == 0) and cb._long == (lan == 0), "lần đầu quay đủ, lần sau rút ngắn")
		ok(ca._me == 0 and cb._me == 1 and ca._to[0].distance_to(cb._to[0]) < 0.5 and ca._to[1].distance_to(cb._to[1]) < 0.5, "hai máy xếp cùng chỗ đứng"); ok(ca.ids == cb.ids and ca.ids[0] in cap and ca.ids[1] in cap, "hai máy cùng hình: %s với %s" % [ca.ids[0], ca.ids[1]])
		ok(await until(func(): return ca.pushing() and cb.pushing(), 4.0), "tới lúc giằng co")
		ok(absf(ca.t - cb.t) < 0.25, "hai phim lệch nhau %.2f giây" % absf(ca.t - cb.t))
		if kind == 3:
			for x: Variant in [[], ["khong_co", "dai_nhat", Vector3.ZERO, Vector3.ZERO, true], [1, 2], [NAN], [-99999], ["x", 1.0]]:
				for w in ["dau", "day", "ra"]: A.net._peer.send(1, var_to_bytes([A.net.turn, w, x]), ENetPacketPeer.FLAG_RELIABLE); B.net._peer.send(1, var_to_bytes([B.net.turn, w, x]), ENetPacketPeer.FLAG_RELIABLE)
			await fr(20); ok(ca.on and cb.on and cb.verdict == null and cb.taps[0] < 1.0, "tin hỏng không phá trận đấu chiêu")
			B.net.leave(); await fr(40)
			ok(not ca.on and not pa.clash and not pa.hero.bare and A.arena.rig.film_k == 0.0, "đối thủ rời mạng thì thả người chơi ra ngay"); ok(A.duel.outcome == 1, "và tính là thắng"); return
		if slow: cb.t = maxf(cb.t - 1.3, DauChieu.HIT)
		var na: float = [6.0, 3.0, 5.0][kind]; var nb: float = [3.0, 6.0, 5.0][kind]
		var ga := 0; var gb := 0
		while ca.pushing() or cb.pushing():
			while ga < int((ca.t - DauChieu.PUSH) * na) and ca.pushing(): pa.press(&"attack"); ga += 1
			while gb < int((cb.t - DauChieu.PUSH) * nb) and cb.pushing(): pb.press(&"attack"); gb += 1
			await process_frame
		ok(await until(func(): return ca.verdict != null and cb.verdict != null, 3.0), "có kết quả ở cả hai máy")
		ok(ca.verdict == cb.verdict and absf(ca.margin - cb.margin) < 0.01, "hai máy cùng một kết quả: %s, dư %.2f" % [ca.verdict, ca.margin])
		ok(ca.verdict == [1, -1, 0][kind], "đúng người thắng (bấm %d và %d)" % [ga, gb])
		ok(pa.hp == 300.0 and pb.hp == 300.0, "chưa nổ thì chưa mất máu")
		ok(await until(func(): return not ca.on and not cb.on, 7.0), "phim kết thúc ở cả hai máy"); await fr(70)
		print("  ĐO máu thật %.0f/%.0f, bóng %.0f/%.0f" % [pa.hp, pb.hp, B.duel.rival.hp, A.duel.rival.hp])
		ok((pa.hp < 299.0) == (kind != 0) and (pb.hp < 299.0) == (kind != 1), "đúng người mất máu"); ok(absf(pa.hp - B.duel.rival.hp) < 3.0 and absf(pb.hp - A.duel.rival.hp) < 3.0, "số máu hai bên khớp")
		ok(A.duel.rival.global_position.distance_to(pb.global_position) < 1.0 and B.duel.rival.global_position.distance_to(pa.global_position) < 1.0, "sau phim hai bên thấy nhau đúng chỗ")
		for p in [pa, pb]: ok(not p.clash and not p.hero.bare and p.global_position.y < p.arena.height(p.global_position.x, p.global_position.z) + 1.5, "đứng lại trên đất, đánh tiếp được")
		var was := pa.global_position; var ev := InputEventKey.new(); ev.keycode = KEY_W; ev.physical_keycode = KEY_W; await until(func(): return pa.lag_t <= 0.0, 3.0)
		for i in 40: pa.wish = Vector2(0, -1); await physics_frame
		ok(pa.global_position.distance_to(was) > 0.5, "điều khiển lại được")
func skills(k: int, n: int) -> void:
	ok(await fight(), "vào trận")
	var pa: Player = A.player; var pb: Player = B.player
	var ids: Array = Spells.LIST.keys(); var twin := {}
	for f: StringName in HopKy.PAIRS: twin[f] = HopKy.PAIRS[f]
	for i in ids.size():
		if i % n != k: continue
		var id: StringName = ids[i]
		A.arena.clear_shots(); B.arena.clear_shots(); pa._calm_down(); pb._calm_down()
		put(A, 0, 7, 0.0); put(B, 0, -3 if Spells.LIST[id].has("ult") else 1.5, PI); await fr(14)
		pb.hp = 300.0; pa.hp = 200.0; pb._calm = 0.0; A.duel.rival.felt = 0.0; pa.niem = 3.0
		var got := [0.0]; var f := func(d: float) -> void: got[0] += d
		pb.wounded.connect(f)
		var go: StringName = twin[id][0] if twin.has(id) else id
		var b: StringName = &"skill3" if Spells.LIST[id].has("ult") else &"skill1"
		B.hud.stick = Vector2(0.9 if i % 2 else -0.9, 0) if OS.has_environment("CHAY") else Vector2.ZERO      # đối thủ chạy ngang
		pa.slots[b] = go; pa.cd[b] = 0.0; pa.cd[&"attack"] = 0.0; pa._dash_t = 0.0; pa.press(b)
		if twin.has(id): await fr(50); pa.slots[b] = twin[id][1]; pa.cd[b] = 0.0; pa.press(b)
		await fr(60)
		var live: int = A.arena.spells._live.size(); var live_b: int = B.arena.spells._live.size()
		await until(func(): return A.arena.spells._live.is_empty() and B.arena.spells._live.is_empty(), 11.0); await fr(10)
		pb.wounded.disconnect(f); B.hud.stick = Vector2.ZERO
		var mine: float = A.duel.rival.felt; var real: float = got[0]
		print("  ĐO %s | thật %.0f | máy đánh đoán %.0f | chiêu sống %d/%d | hp hai bên %.0f/%.0f" % [id, real, mine, live, live_b, pb.hp, A.duel.rival.hp])
		ok(live_b > 0 or real > 0.0, "%s diễn ra ở máy bên kia" % id)
		if not OS.has_environment("CHAY"): ok(absf(real - mine) <= maxf(14.0, 0.25 * maxf(real, mine)), "%s hai máy trúng như nhau: %.0f và %.0f" % [id, real, mine])
		ok(absf(pb.hp - A.duel.rival.hp) < 8.0, "%s số máu khớp" % id)
		if pb.dead or pa.dead or A.duel.result != "": ok(false, "%s làm hỏng trận" % id); return
