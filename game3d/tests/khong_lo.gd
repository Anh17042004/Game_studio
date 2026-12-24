extends SceneTree
## Pháp Thiên Tượng Địa: chạy nhanh, nện trúng bot đang né, húc, giậm trời, uy áp; và chiêu diện rộng trúng cả đám.
var bad := 0
func ok(c: bool, t: String) -> void:
	print("ĐẠT  " if c else "HỎNG ", t)
	if not c: bad += 1
func wait(t: float) -> void: await create_timer(t, true, true).timeout
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	root.size = Vector2i(1280, 720); seed(3)
	var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); m.duel.path = false; await wait(0.4)
	var p: Player = m.player; var ar: Arena = m.arena; var sp := ar.spells
	m.set_process(false); m.hud.toggle_match(); await wait(0.2); var bots: Array = m.duel.bots; m.duel.wait = 99.0
	var place := func(at: Array) -> void:
		ar.live = false; ar.clear_shots(); p.revive(Vector3(0, 0.1, 10), PI); m.rig.yaw = 0.0; m.rig.pitch = -0.1; p.wish = Vector2.ZERO; p.titan_t = 0.0
		for i in 5: bots[i].revive(at[i] if i < at.size() else Vector3(60, 0.1, 40 + i * 4), 0.0)
	var a := OS.get_cmdline_user_args(); var part := int(a[0]); var all := int(a[1])
	if part == 0: await _than(place, p, m, ar, sp, bots)
	elif part == 1: await _danh(place, p, m, ar, sp, bots)
	else: await _rong(place, p, m, ar, sp, bots, part - 2, all - 2)
	print("KẾT QUẢ khổng lồ %d: " % part, "tất cả đạt" if bad == 0 else "%d lỗi" % bad); quit(bad)
func _than(place: Callable, p: Player, m: Node3D, ar: Arena, sp: Spells, bots: Array) -> void:
	await place.call([Vector3(0, 0.1, -14)]); p.slots[&"skill3"] = &"phap_thien"; p.press(&"skill3"); await wait(1.9)
	ok(p.titan_t > 8.0 and p.big > 7.5, "hóa thân xong sau 1,9 giây, còn %.1f giây" % p.titan_t)
	var z := p.global_position; p.wish = Vector2(0, -1); p.sprint = false; await wait(1.0); var run := z.distance_to(p.global_position); ok(run > 7.5, "đi thường một giây được %.1f mét" % run); p.wish = Vector2.ZERO; await wait(0.3)
	await place.call([Vector3(0, 0.1, -6), Vector3(4, 0.1, -7), Vector3(-4, 0.1, -5)]); p.titan_t = 8.0; p.big = 8.0; await wait(0.2)
	p.press(&"attack"); await wait(0.6); var n := 0
	for i in 3: n += int(bots[i].hp < Player.MAX_HP)
	ok(n == 3, "một cú nện từ cách 16 mét trúng cả %d người đứng cụm" % n)
	await place.call([Vector3(0, 0.1, -1), Vector3(3, 0.1, -3)]); p.titan_t = 8.0; p.big = 8.0; p.cd[&"dash"] = 0.0; await wait(0.1); p.wish = Vector2(0, -1); p.press(&"dash"); await wait(0.6); p.wish = Vector2.ZERO; ok(bots[0].hp < 290.0 and bots[1].hp < 290.0, "húc văng hai người (còn %d, %d)" % [bots[0].hp, bots[1].hp])
	await place.call([Vector3(0, 0.1, -6), Vector3(9, 0.1, -6)]); p.titan_t = 8.0; p.big = 8.0; await wait(0.2); p.press(&"jump"); await wait(0.5); var up := p.position.y; await wait(1.4); ok(up > 3.0 and bots[0].hp < 275.0 and bots[1].hp < 295.0, "giậm trời: nhảy cao %.1f, người ở tâm còn %d, người cách 9 mét còn %d" % [up, bots[0].hp, bots[1].hp])
	await place.call([Vector3(0, 0.1, 0)]); p.titan_t = 8.0; p.big = 8.0; bots[0].flying = true; bots[0].position.y = 8.0; sp.cast(&"phap_thien", p, Vector3.FORWARD, null); await wait(2.0); ok(not bots[0].flying and bots[0].slow_t > 0.0, "uy áp ép người đang bay rơi xuống, nặng chân")
	await place.call([]); await wait(0.3); p.titan_t = 0.0; await wait(1.0); ok(p.big == 1.0 and p.hero.scale.x < 1.01, "hết giờ thì nhỏ lại")
# --- đánh thật với bot đang chạy và né
func _danh(place: Callable, p: Player, m: Node3D, ar: Arena, _sp: Spells, bots: Array) -> void:
	p.slots[&"skill3"] = &"phap_thien"
	var lost := 0.0; var rounds := 4
	for k in rounds:
		await place.call([Vector3(0, 0.1, -2), Vector3(8, 0.1, -4), Vector3(-8, 0.1, -4)]); seed(20 + k); ar.live = true; m.duel.wait = 0.0
		for i in 5: bots[i]._rest_t = 99.0; bots[i]._fly_wait = 99.0
		p.cd[&"skill3"] = 0.0; p.press(&"skill3")
		for f in 60 * 12:
			await physics_frame
			for i in 5: bots[i]._rest_t = 99.0
			p.hp = 300.0
			var t := ar.pick_target(p.aim(), m.rig.forward(), 40.0, p, -1.0)
			if t != null: var to := t.global_position - p.global_position; m.rig.yaw = atan2(-to.x, -to.z)
			if p.titan_t > 0.0:
				p.wish = Vector2(0, -1); p.hold_attack = true
				if f % 150 == 0: p.press(&"jump")
				if f % 190 == 60: p.press(&"dash")
			for i in 3: lost += maxf(Player.MAX_HP - bots[i].hp, 0.0); bots[i].hp = Player.MAX_HP; bots[i].dead = false
		p.hold_attack = false
	print("ĐO thân khổng lồ: mỗi lần hóa thân lấy tổng %d máu của ba bot biết né" % (lost / rounds))
	ok(lost / rounds > 250.0 and lost / rounds < 900.0, "sức đánh vừa phải")
# --- diện rộng: người bị khóa ở giữa, bốn người đứng quanh trong vòng 9 mét
func _rong(place: Callable, p: Player, _m: Node3D, _ar: Arena, sp: Spells, bots: Array, part: int, all: int) -> void:
	for k in Spells.WINDUP.size():
		if k % all != part: continue
		var id: StringName = Spells.WINDUP.keys()[k]
		if id == &"vinh_da" or id == &"tam_dau": continue            # hai chiêu này lấy người ra chiêu làm tâm
		await place.call([Vector3(0, 0.1, -3), Vector3(5, 0.1, -3), Vector3(-6, 0.1, -4), Vector3(1, 0.1, 5), Vector3(2, 0.1, -11)]); await wait(0.1); p.niem = 1.0; sp.cast(id, p, Vector3(0, 0, -1), bots[0]); var out := []; var low := [300.0, 300.0, 300.0, 300.0, 300.0]
		var gap := 7.5
		for f in int(60 * gap):
			await physics_frame
			for i in 5: low[i] = minf(low[i], bots[i].hp); bots[i].hp = maxf(bots[i].hp, 60.0)
		var hit := 0
		for i in 5: out.append(int(300.0 - low[i])); hit += int(low[i] < 299.0)
		ok(hit >= 4, "%s trúng %d/5: %s" % [Spells.LIST[id]["name"], hit, out])
