extends SceneTree
## Đấu chiêu với mọi tuyệt kỹ và hợp kỹ: tung thật cả hai bên, diễn hết phim, kiểm tra thắng thua, mất máu và dọn sạch.  -- phần tổng_phần
var bad := 0
var good := 0
func ok(k: bool, n: String) -> void:
	if k: good += 1
	else: bad += 1; print("HỎNG  ", n)
func _initialize(): _go.call_deferred()
func _go():
	var a := OS.get_cmdline_user_args(); var part := int(a[0]); var of := int(a[1]); seed(part)
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); m.duel.path = false
	for i in 3: await process_frame
	var ar: Arena = m.arena; var s: Spells = ar.spells; var c := s.clash; var p: Player = m.player
	var ids: Array[StringName] = []
	for k: StringName in Spells.LIST:
		if Spells.LIST[k].has("ult") or HopKy.PAIRS.has(k): ids.append(k)
	for k in ids: ok(HinhDau.has(k), "%s chưa có hình đấu" % k)
	if part == 0: print("  tất cả %d chiêu" % ids.size())
	for n in ids.size():
		if n % of != part: continue
		var id := ids[n]; var fuse := HopKy.PAIRS.has(id); var lead := n % 2 == 0       # lần lượt mình tung trước, địch tung trước
		m.duel.start(); m.duel.wait = 0.01; await process_frame; await process_frame
		while m.duel.bots.size() > 1: var x: Bot = m.duel.bots.pop_back(); ar.targets.erase(x); x.queue_free()
		var b: Bot = m.duel.bots[0]; b._rest_t = 999.0; b.foe = p
		p.global_position = s.ground(Vector3(3, 0, 9)); b.global_position = s.ground(Vector3(-2, 0, -7)); p.rig.yaw = atan2(5.0, 16.0)
		p.hp = 300.0; b.hp = 300.0
		for i in 6: await process_frame
		var foe := HinhDau.foil(id if not fuse else HopKy.PAIRS[id][0])
		ok(foe != &"" and foe != id, "%s không có chiêu đối" % id)
		var was := s._live.size()
		for i in 2:
			var by: Player = p if (i == 0) == lead else b; var to: Player = b if by == p else p; var mine := by == p
			var dir := (to.aim() - by.aim()).normalized()
			s.hop.perform(id if mine else foe, by, dir, to, fuse and mine)
			if i == 0:
				if not mine: ok(true, "")
				for j in 24: await process_frame
		ok(c.on, "%s gặp %s không đấu được" % [id, foe])
		if not c.on: s.clear(); continue
		ok(p.titan_t <= 0.0 and p.charge == &"" and p.big == 1.0, "%s: còn dính trạng thái chiêu cũ" % id)
		var win: int = [1, -1, 0][n % 3]; var f := 0; var seen := true; var far := 0.0
		c._side = -9999.0
		while c.on and f < 900:
			if c.pushing():
				var g := c.t - DauChieu.PUSH; var e := (HinhDau.edge(c.ids[1], c.ids[0]) - HinhDau.edge(c.ids[0], c.ids[1])) * DauChieu.SWAY
				c.taps[0] = g * (6.0 if win == 1 else 3.0) + (e * g / 2.5 if win == 0 else 0.0); c.taps[1] = g * (6.0 if win == -1 else 3.0)
			if c.t > DauChieu.PUSH and c.t < DauChieu.CRUSH:
				seen = seen and c._shown[0] and c._shown[1]
				for h: HinhDau in c._n["form"][0]: far = maxf(far, h.root.global_position.distance_to(c._n["meet"]))
			f += 1; await process_frame
		ok(f < 900, "%s: phim không kết thúc" % id); ok(seen, "%s: mất hình lúc giằng co" % id); ok(far < 16.0, "%s: mũi lệch chỗ va chạm %.1f mét" % [id, far])
		ok(c.verdict == win, "%s gặp %s: kết quả %s, đáng lẽ %d" % [id, foe, c.verdict, win])
		for i in 20: await process_frame
		var paid := func(x: StringName) -> float: return 299.0 - (36.5 if x == &"tuy_tien" else 0.0)      # Túy Tiên Chú tự đốt 12% máu người tung
		ok((p.hp < paid.call(id)) == (win != 1) and (b.hp < paid.call(foe)) == (win != -1), "%s gặp %s: máu %.0f và %.0f khi kết quả %d" % [id, foe, p.hp, b.hp, win])
		for i in 200: await process_frame
		ok(not p.clash and not b.clash and p.hero.scale.x == 1.0 and not p.hero.bare, "%s: người chơi chưa về bình thường" % id)
		s.clear(); for i in 3: await process_frame
		var left := 0
		for k in s.get_children():
			if (k.get_class() == "Node3D" and not k is TuLuyen) or k is PhuongHoang: left += 1
		ok(left == 0, "%s: còn sót %d hình" % [id, left])
	print("KẾT phần %d: đạt %d, hỏng %d" % [part, good, bad]); quit()
