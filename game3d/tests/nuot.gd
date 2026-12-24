extends SceneTree
## Thao Thiết: nuốt rồi nhả đúng, nấp sau vật cản thì thoát, thoát trận giữa chừng không để ai kẹt trong bụng.
var bad := 0
func _initialize() -> void: _go.call_deferred()
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func wait(t: float) -> void: await create_timer(t, true, true).timeout
func _go() -> void:
	root.size = Vector2i(1280, 720); seed(3)
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); m.duel.path = false; await wait(0.4)
	var p: Player = m.player; var ar: Arena = m.arena; var sp := ar.spells; m.hud.toggle_match(); await wait(0.2)
	var b: Bot = m.duel.bots[0]; var c: Bot = m.duel.bots[1]
	var again := func(x: Vector3, y: Vector3) -> void:

		ar.live = false; m.duel.wait = 99.0; ar.clear_shots(); p.revive(Vector3(0, 0.1, 8), PI); m.duel.bots[0].revive(x, 0.0); m.duel.bots[1].revive(y, 0.0)
		for i in range(2, 5): (m.duel.bots[i] as Bot).position = Vector3(40, 30, 40 + i * 3)
		for k in m.duel.bots.slice(0, 2): k._rest_t = 99.0; k.set_physics_process(true); k.foe = null
	await again.call(Vector3(0, 0.1, -4), Vector3(5, 0.1, -6)); await wait(0.1); sp.cast(&"thao_thiet", p, Vector3(0, 0, -1), b); await wait(ThaoThiet.SNAP + 0.3)
	ok(not b.hero.visible and b.global_position.y > 6.0, "bị nuốt vào miệng, đang ở cao %.0f mét" % b.global_position.y); ok(not c.hero.visible, "người đứng gần cũng bị cuốn vào")
	await wait(1.6); ok(b.hero.visible and b.collision_layer == 2 and b.global_position.y < 1.5, "nhả ra đất, hiện lại, cao %.1f" % b.global_position.y); ok(b.hp < 180.0 and c.hp < 200.0, "mất %d và %d máu" % [300 - b.hp, 300 - c.hp])
	await wait(2.0); await again.call(Vector3(0, 0.1, -4), Vector3(-40, 0.1, -40)); await wait(0.1); sp.cast(&"thao_thiet", p, Vector3(0, 0, -1), b); await wait(ThaoThiet.SNAP + 0.3); m.hud.toggle_match(); await wait(0.3)
	ok(sp._live.is_empty() and p.hero.visible and p.collision_layer == 2, "thoát trận giữa chừng không để lại gì"); m.hud.toggle_match(); await wait(0.2)
	b = m.duel.bots[0]; c = m.duel.bots[1]; await again.call(Vector3(0, 0.1, -4), Vector3(-40, 0.1, -40)); await wait(0.1); p.position = Vector3(0, 0.1, 6); sp.cast(&"thao_thiet", b, Vector3(0, 0, 1), p); await wait(ThaoThiet.SNAP + 0.3); ok(not p.hero.visible, "địch tung thì mình cũng bị nuốt"); await wait(1.8); ok(p.hero.visible and p.global_position.y < 1.5 and p.hp > 0.0, "mình được nhả ra, còn %d máu" % p.hp)
	print("KẾT QUẢ nuốt: %s" % ("tất cả đạt" if bad == 0 else "%d lỗi" % bad)); quit()
