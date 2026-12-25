class_name HamNong
extends RefCounted
## Hâm nóng trước khi chơi: tung thử mọi chiêu phía sau màn che để máy dịch sẵn từng hiệu ứng, nạp sẵn âm thanh.
## Không có bước này thì lần đầu dùng mỗi chiêu game khựng lại, có chiêu tới hai giây trên máy tính và lâu hơn trên điện thoại.

const TOGETHER := 8                # mỗi lượt tung mấy chiêu cùng lúc
const STEP := 0.08                 # mỗi bước tính bao nhiêu giây trong game
const LONGEST := 7.5

var game: Node3D
var arena: Arena
var sp: Spells
var frames := 0                    # đã phải vẽ bao nhiêu khung, để đo
var _seen := {}
var _lamp := OmniLight3D.new()
var _hidden: Array[GeometryInstance3D] = []


## share(0..1) được gọi đều để thanh tiến trình chạy.
func run(main: Node3D, share: Callable) -> void:
	game = main
	arena = main.arena
	sp = arena.spells
	var tree := main.get_tree()
	var me: Player = main.player
	var bus := AudioServer.get_bus_index(&"Master")
	var loud := not AudioServer.is_bus_mute(bus)
	AudioServer.set_bus_mute(bus, true)
	for f in DirAccess.get_files_at("res://sounds"):
		var n := f.trim_suffix(".import").trim_suffix(".remap").trim_suffix(".wav")
		if not arena._sounds.has(n) and ResourceLoader.exists("res://sounds/%s.wav" % n):
			arena._sounds[n] = load("res://sounds/%s.wav" % n)
	var vp := main.get_viewport()
	var sharp := vp.scaling_3d_scale
	vp.scaling_3d_scale = 0.25         # chỉ cần máy dịch hiệu ứng, không cần nét
	main.set_process(false)
	sp.set_process(false)
	main.hud.visible = false
	_lamp.omni_range = 400.0
	_lamp.light_energy = 0.4
	_lamp.position = Vector3(0, 40, 20)
	_lamp.visible = false
	main.add_child(_lamp)
	# máy quay đứng xa và mở rộng để mọi thứ đều nằm trong khung
	var cam: Camera3D = main.rig.cam
	var fov := cam.fov
	cam.fov = 100.0
	cam.global_transform = Transform3D(Basis.looking_at(Vector3(0, -0.28, -1).normalized()), Vector3(0, 30, 62))
	# trận đấu: năm bot và vài đòn thường
	main.duel.start()
	arena.live = false
	main.duel.wait = 999.0
	for b: Bot in main.duel.bots:
		b.set_physics_process(false)
	var foe: Player = main.duel.bots[0]
	foe.position = Vector3(0, 0.1, -4)
	for k: StringName in [&"palm", &"seal", &"wave", &"sword"]:
		arena.shoot(me, k, Vector3(0, 6, 30), Vector3.FORWARD, null)
	arena._ring(Vector3(0, 3, 0), Vector3.UP, 5.0, 3.0)
	arena._ring(Vector3(0, 3, 0), Vector3.UP, 5.0, 3.0, true)
	arena.puff(Vector3(0, 1, 10), 6)
	arena.dawn(Vector3(0.3, 1, 0.2), 0.3)
	me.hero.board.visible = true
	arena.thin_barks(true)
	for x in me.hero._arcs:
		x.visible = true
	await _draw(tree)
	arena.dawn(Vector3.UP, 0.0)
	arena.thin_barks(false)
	await _draw(tree)
	me.hero.board.visible = false
	_scenery(false)
	var ids := Spells.ORDER.duplicate()
	for k: StringName in HopKy.PAIRS:
		ids.append(k)
	var i := 0
	while i < ids.size():
		sp.clear()
		me.global_position = Vector3(0, 0.1, 5)          # có chiêu đổi chỗ hoặc lướt đi, mỗi lượt đứng lại từ đầu
		foe.global_position = Vector3(0, 0.1, -4)
		for k in ids.slice(i, i + TOGETHER):
			me.niem = 1.0
			me.hp = Player.MAX_HP
			sp.cast(k, me, Vector3.FORWARD, foe)
		var t := 0.0
		var beat := Time.get_ticks_msec()
		while t < LONGEST and not sp._live.is_empty():
			sp._process(STEP)
			arena._physics_process(STEP)
			me.titan_t = maxf(me.titan_t - STEP, 0.0)
			t += STEP
			for b: Bot in main.duel.bots:
				b.hp = Player.MAX_HP
			if _fresh():
				await _draw(tree)
				beat = Time.get_ticks_msec()
			elif Time.get_ticks_msec() - beat > 120:       # đừng để máy tưởng game bị treo
				await tree.process_frame
				beat = Time.get_ticks_msec()
		i += TOGETHER
		share.call(minf(i / float(ids.size()), 1.0))
		await tree.process_frame
	# ba lần độ kiếp và dấu hiệu cảnh giới quanh người
	sp.clear()
	arena.live = false
	me.revive(Vector3(0, 0.1, 5), PI)
	for g in 3:
		arena.tu.set_realm(me, g)
		arena.tu.begin(me)
		var u := 0.0
		while u < 8.0 and not sp._live.is_empty():
			sp._process(STEP)
			u += STEP
			if _fresh():
				await _draw(tree)
		await tree.process_frame
	me.look = 3
	arena.tu._process(0.0)
	if _fresh():
		await _draw(tree)
	# màn đấu chiêu: diễn trọn một lần hòa
	sp.clear()
	sp.clash.begin(me, foe, &"dai_nhat", &"huyet_nguyet", Vector3(0, 0, 30), Vector3(0, 0, -30), true)
	while sp.clash.on:
		sp._process(STEP)
		cam.global_transform = Transform3D(Basis.looking_at(Vector3(-1, -0.1, 0)), Vector3(62, 28, 0))
		if _fresh():
			await _draw(tree)
	sp.clash.fresh()
	# hình của từng tuyệt kỹ khi đấu chiêu
	sp.clear()
	for k: StringName in HinhDau.KIND:
		var form := HinhDau.new(sp, k)
		cam.global_transform = Transform3D(Basis.looking_at(Vector3(-1, -0.1, 0)), Vector3(62, 28, 0))
		for j in 3:
			form.pose({"tip": Vector3(0, 24, 0), "f": Vector3(0, 0, -1), "size": 12.0, "gap": 1.0, "fade": 1.0, "burn": 0.0, "pulse": 0.5, "tense": 0.5,
				"go": j * 0.5, "hit": j == 2, "after": 0.0, "up": 1.0, "cam": 1.0, "dt": 0.1})
			if _fresh():
				await _draw(tree)
		for n: Variant in form.nodes:
			if is_instance_valid(n):
				(n as Node).queue_free()
		await tree.process_frame
	# hóa rồng: thân rồng, long tức, vạn lôi
	sp.clear()
	me.realm = 3
	me.cd[&"long"] = 0.0
	me.press(&"long")
	if me.long != null:
		var r: HoaLong = me.long
		r.now = 9.0
		r._puff = 1.0
		r.breath = 9.0
		cam.global_transform = Transform3D(Basis.looking_at(Vector3(-1, -0.1, 0)), Vector3(40, 8, 5))
		for j in 3:
			r._process(STEP)
			if _fresh():
				await _draw(tree)
		r._storm()
		r._thunder(5.0)
		if _fresh():
			await _draw(tree)
		r.leave(false, true)
		r.queue_free()
	me.cd[&"long"] = 0.0
	me.form = &"ho"
	me.press(&"long")
	if me.ho != null:
		var t: HoaHo = me.ho
		t.now = 5.0
		t._process(STEP)
		cam.global_transform = Transform3D(Basis.looking_at(t.ho.global_position + Vector3(0, 2, 0) - (t.ho.global_position + Vector3(0, 5, 14))), t.ho.global_position + Vector3(0, 5, 14))
		if _fresh():
			await _draw(tree)
		t._swipe()
		t._roar()
		if _fresh():
			await _draw(tree)
		t.leave(true)
		t.queue_free()
	me.form = &"long"
	main.rig.film_k = 0.0
	_scenery(true)
	arena.su.warm(cam.global_position + Vector3(-12, -3, 0))
	arena.lt.warm(cam.global_position + Vector3(-14, -3, 5))
	arena.bt.beast.position = cam.global_position + Vector3(-12, -3, -3)
	var cat := arena.bay.beasts[0]
	cat.visible = true
	cat.position = cam.global_position + Vector3(-11, -3, 1)
	arena.bt._beam.position = cam.global_position + Vector3(-14, -3, -4)
	arena.bt._beam.visible = true
	arena.ld.warm(cam.global_position + Vector3(-13, -3, 2))
	arena.dong._hall.visible = true
	arena.dong._hall.position = cam.global_position + Vector3(0, -6, -22)
	arena.tg.warm(cam.global_position + Vector3(-10, -4, 0))
	await _draw(tree)
	arena.su.close()
	arena.lt.close()
	arena.ld.unwarm()
	arena.tg.unwarm()
	arena.dong._hall.visible = false
	arena.dong._hall.position = Vector3(ThuyLiem.C.x, 0, ThuyLiem.C.y)
	arena.bt._beam.position = arena.bt.spot
	arena.bt._reset()
	cat.leave()
	# trả mọi thứ về như lúc vừa mở
	sp.clear()
	sp.tinh.glass.clear()
	sp.dao.lags.clear()
	arena.shout = {}
	arena._dark_t = 0.0
	arena._wet_t = 0.0
	arena.shine(0.0)
	arena.ember(Vector3.ZERO, 0.0)
	arena.dawn(Vector3.UP, 0.0)
	main.duel.stop()
	me.titan_t = 0.0
	me.big = 1.0
	me.hero.scale = Vector3.ONE
	main.rig.tall = 0.0
	me.revive(Vector3(0, 0.1, 5), PI)
	main.rig._gaze_t = 0.0
	main.rig._gaze = 0.0
	main.rig._shake = 0.0
	main.rig.yaw = 0.0
	cam.fov = fov
	_lamp.queue_free()
	main.hud.visible = true
	sp.set_process(true)
	main.set_process(true)
	main.rig.snap()
	vp.scaling_3d_scale = sharp
	await tree.process_frame
	await tree.process_frame
	if loud:
		AudioServer.set_bus_mute(bus, false)


## Cảnh vật đã vẽ một lần là đủ: tạm cất cây, đá, nhà khỏi khung hình để các lượt sau vẽ nhanh.
## Chỉ báo cho máy vẽ, không đụng tới "visible" của từng khối, nên phần khác của game không hay biết.
func _scenery(on: bool) -> void:
	if not on:
		_hidden.clear()
		var all: Array[Node] = [arena]
		while not all.is_empty():
			var n: Node = all.pop_back()
			if n == sp or n is Player:
				continue
			all.append_array(n.get_children())
			if n is MultiMeshInstance3D or (n is MeshInstance3D and n.skin == null and n.mesh is ArrayMesh and n.mesh.get_surface_count() > 0 and n.mesh.surface_get_array_len(0) > 300):
				_hidden.append(n)
	for g in _hidden:
		if is_instance_valid(g):
			RenderingServer.instance_set_visible(g.get_instance(), on and g.is_visible_in_tree())


## Vẽ hai khung, một khung có thêm đèn: hiệu ứng ăn sáng thì mỗi kiểu đèn là một bản dịch riêng.
func _draw(tree: SceneTree) -> void:
	var others: Array = sp._lamps.duplicate()
	if arena._ember != null:
		others.append(arena._ember)
	var was := others.map(func(l: Light3D) -> bool: return l.visible)
	for on: bool in [false, true]:
		_lamp.visible = on
		for l: Light3D in others:
			l.visible = false              # khung không đèn phải thật sự không có đèn nào
		await tree.process_frame
		frames += 1
	for i in others.size():
		others[i].visible = was[i]


## Có hình nào dùng hiệu ứng chưa từng vẽ không.
func _fresh() -> bool:
	var new := false
	var all: Array[Node] = [sp]
	while not all.is_empty():
		var n: Node = all.pop_back()
		all.append_array(n.get_children())
		var g := n as GeometryInstance3D
		if g == null or not g.is_visible_in_tree():
			continue
		var mesh: Mesh = null
		if g is MeshInstance3D:
			mesh = g.mesh
		elif g is MultiMeshInstance3D and g.multimesh != null:
			mesh = g.multimesh.mesh
		if mesh == null:
			continue
		var mats: Array[Material] = [g.material_override, g.material_overlay]
		if g.material_override == null:
			for k in mesh.get_surface_count():
				mats.append(g.get_active_material(k) if g is MeshInstance3D else mesh.surface_get_material(k))
		var way := "%d%d%d" % [int(g is MultiMeshInstance3D), int(g is MeshInstance3D and g.skin != null), mesh.surface_get_format(0) if mesh is ArrayMesh else 0]
		for x in mats:
			while x != null:
				var key := "%s %s" % [way, (x as ShaderMaterial).shader.get_rid() if x is ShaderMaterial and (x as ShaderMaterial).shader != null else x.get_rid()]
				if not _seen.has(key):
					_seen[key] = true
					g.extra_cull_margin = 16384.0     # dù bay ra ngoài khung cũng phải vẽ
					new = true
				x = x.next_pass
	return new
