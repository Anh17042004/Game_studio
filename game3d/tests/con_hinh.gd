extends SceneTree
## Rà từng chiêu: hình nguy hiểm còn tới giây nào, sát thương dừng ở giây nào. -- phần/tổng
func wait(t: float) -> void: await create_timer(t, true, true).timeout
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	root.size = Vector2i(1280, 720); seed(5)
	var a := OS.get_cmdline_user_args(); var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); m.duel.path = false; await wait(0.4)
	var p: Player = m.player; var ar: Arena = m.arena; var sp := ar.spells
	m.hud.toggle_match(); await wait(0.2); var b: Bot = m.duel.bots[0]
	for i in range(1, 5): (m.duel.bots[i] as Bot).position = Vector3(60, 30, 60 + i * 3)
	var gap := {&"vinh_da": 7.0, &"kim_lien": 6.0, &"lien_dai": 3.5, &"tieu_lien": 7.0, &"khoi_loi": 3.5, &"tho": 4.0, &"huyen_vu": 12.0, &"phap_thien": 6.0}
	for i in Spells.ORDER.size():
		if i % int(a[1]) != int(a[0]): continue
		var id: StringName = Spells.ORDER[i]
		ar.live = false; m.duel.wait = 99.0; ar.clear_shots(); p.revive(Vector3(0, 0.1, 8), PI); var home := Vector3(0, 0.1, 8.0 - gap.get(id, 12.0)); b.revive(home, 0.0); m.rig.yaw = 0.0; m.rig.pitch = -0.1
		await wait(0.15); p.niem = 5.0; sp.cast(id, p, Vector3(0, 0, -1), b)
		var hits: Array[float] = []; var ends := {}; var total := 0.0
		for f in 60 * 13:
			await physics_frame
			var t := f / 60.0
			if b.hp < Player.MAX_HP: hits.append(t); total += Player.MAX_HP - b.hp
			b.hp = Player.MAX_HP; b.dead = false; b.global_position = home; b.velocity = Vector3.ZERO; b._firm = 9.0; b._dash_t = 0.0
			for s in sp._live:
				for n in s["nodes"]:
					if is_instance_valid(n) and n is GeometryInstance3D and n.visible:
						var mt: Material = n.material_override
						var k: String = mt.shader.resource_path.get_file().trim_suffix(".gdshader") if mt is ShaderMaterial and mt.shader != null else "đá"
						ends[k] = t
			if sp._live.is_empty() and f > 60: break
		var tail := []
		var last: float = hits.back() if hits.size() > 0 else -1.0
		for k in ends:
			if ends[k] > last + 0.35: tail.append("%s %.1f" % [k, ends[k]])
		print("ĐO %-13s máu %3d, %2d lần, từ %.1f tới %.1f | còn hình: %s" % [id, total, hits.size(), hits[0] if hits.size() > 0 else -1.0, last, ", ".join(tail)])
	quit()
