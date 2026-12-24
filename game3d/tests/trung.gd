extends SceneTree
## Đo tỉ lệ trúng của tuyệt kỹ khi địch chạy và né thật. -- phần/tổng khóa(0|1)
func wait(t: float) -> void: await create_timer(t, true, true).timeout
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	root.size = Vector2i(1280, 720)
	var a := OS.get_cmdline_user_args(); var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); m.duel.path = false; await wait(0.4)
	var p: Player = m.player; var ar: Arena = m.arena; var sp := ar.spells; sp.aid = a[2] == "1"
	m.hud.toggle_match(); await wait(0.2); var b: Bot = m.duel.bots[0]
	for i in range(1, 5): (m.duel.bots[i] as Bot).position = Vector3(60, 30, 60 + i * 3)
	var ids: Array = Spells.WINDUP.keys(); var n := 0; var hit := 0; var sum := 0.0; var out := ""
	for i in ids.size():
		if i % int(a[1]) != int(a[0]): continue
		var one := 0
		for k in 5:
			seed(100 * i + k); ar.live = false; m.duel.wait = 99.0; ar.clear_shots(); p.revive(Vector3(0, 0.1, 8), PI); b.revive(Vector3(randf_range(-3, 3), 0.1, -4), 0.0); m.rig.yaw = 0.0; m.rig.pitch = -0.1
			b.skill = 0.5; b.foe = p; b._rest_t = 99.0; b._fly_wait = 99.0; b.near = 0.8; ar.live = true; await wait(1.0)
			p.revive(Vector3(0, 0.1, 8), PI); var to := b.aim() - p.aim(); m.rig.yaw = atan2(-to.x, -to.z); p.niem = 3.0; p.slots[&"skill3"] = ids[i]; p.press(&"skill3"); var low := Player.MAX_HP
			for f in 60 * (9 if ids[i] == &"thao_thiet" else 5):
				await physics_frame; b._rest_t = 99.0; low = minf(low, b.hp); p.hp = Player.MAX_HP
			n += 1; sum += Player.MAX_HP - low
			if low < Player.MAX_HP - 25.0: hit += 1; one += 1
		out += "%s %d/5; " % [ids[i], one]
	print("ĐO trúng %d/%d, máu %d | %s" % [hit, n, sum, out]); quit()
