class_name VanTinh
extends RefCounted
## Vạn Tinh Triều Bái: giữ nút để niệm. Trời thành đêm sao, vạn sao kéo vệt về một điểm; thả nút thì tâm khóa lại, hai giây sau cột sáng giáng.
## Cách giữ nút xem Player.hold_b, Player.niem.

const ID := &"van_tinh"
const STEP := [1.0, 3.0, 5.0]           # giây niệm để lên mức
const R := [3.0, 5.4, 9.0]              # bán kính cột sáng
const STAY := [0.40, 2.0, 3.5]          # cột sáng tồn tại
const HIGH := [22.0, 27.0, 33.0]        # tinh hạch treo cao
const HEART := [1.0, 1.8, 2.9]          # cỡ tinh hạch
const FIRST := [66.0, 20.0, 44.0]       # cú chạm đầu
const BURN := [0.0, 12.0, 9.0]          # rồi mỗi phần tư giây
const WAIT := 2.0
const TICK := 0.25
const GLASS := 10.0
const BLUE := Color(0.50, 0.74, 1.0)
var s: Spells
var a: Dao
var u: Ults
var arena: Arena
var tube: ArrayMesh
var streaks: MultiMesh
var motes: MultiMesh
var chart: Texture2D
var glass: Array = []                    # mặt đất trơn: [tâm, bán kính, còn bao lâu]


func setup(sp: Spells) -> void:
	s = sp
	a = sp.dao
	u = sp.ults
	arena = sp.arena
	chart = load("res://assets/skill/tinh_do.svg")
	tube = s._lathe([0.0, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 0.72, 0.76, 0.80, 0.84, 0.88, 0.91, 0.94, 0.97, 1.0].map(func(y: float) -> Array: return [1.0, y]), 48)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 12
	for i in N + 1:
		for x: float in [-1.0, 1.0]:
			st.add_vertex(Vector3(x, i / float(N), 0))
	for i in N:
		for k: int in [0, 1, 2, 1, 3, 2]:
			st.add_index(i * 2 + k)
	streaks = _swarm(st.commit(), 5000, 3)
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 2.0
	motes = _swarm(q, 11000, 8)


## Mỗi vì sao: góc, độ cao, khoảng cách, pha trên đường bay.
func _swarm(mesh: Mesh, n: int, seed_: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = n
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in n:
		var far := rng.randf_range(70.0, 250.0)
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_color(i, Color(rng.randf(), 0, 0))
		mm.set_instance_custom_data(i, Color(rng.randf() * TAU, far * rng.randf_range(0.12, 1.15), far, rng.randf()))
	return mm


func _field(mm: MultiMesh, dots: float) -> MultiMeshInstance3D:
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = s.than._mat("sao_ve", {"dots": dots, "fade": 0.0})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3.ONE * -400.0, Vector3.ONE * 800.0)
	s.add_child(m)
	return m


func _voice(n: String, at: Vector3) -> AudioStreamPlayer3D:
	var v := AudioStreamPlayer3D.new()
	v.stream = load("res://sounds/%s.wav" % n)
	v.unit_size = 22.0
	v.position = at
	s.add_child(v)
	v.play()
	return v


## Chỗ này có phải mặt thủy tinh không.
func slick(p: Vector3) -> bool:
	for g: Array in glass:
		if Vector2(p.x - g[0].x, p.z - g[0].z).length() < g[1]:
			return true
	return false


func _aim(by: Player, dir: Vector3) -> Vector3:
	var t := arena.pick_target(by.global_position + Vector3.UP, by.rig.forward(), 26.0, by)
	return s._spot(by, by.rig.forward() if by.charge != &"" else dir, t, 24.0)


func cast(id: StringName, by: Player, dir: Vector3, _t: Node3D) -> void:
	if id != ID:
		return
	var slot: StringName = by.slots.find_key(ID) if by.slots.values().has(ID) else &"skill3"
	if by.flying:
		by._land()
	by.hero.stop_act()
	by.hero.full("Trieu_Tinh", 1.0)
	by.charge = slot
	by.charge_t = 0.0
	by.cd[slot] = 0.0
	var mine: bool = by == arena.me
	var hue := Vector3(0.46, 0.72, 1.0) if mine else Vector3(1.0, 0.22, 0.14)
	var at := _aim(by, dir)
	var st := {"at": at, "lv": 0, "go": -1.0, "off": -1.0, "flow": 0.0, "hit": -1.0, "tick": 0.0, "c": 0.0}
	var nodes: Array = []
	var scr := a._screen(nodes)
	scr.set_shader_parameter("fire_c", Vector3(0.34, 0.60, 1.0))
	scr.set_shader_parameter("haze", 0.34)
	var trail := _field(streaks, 0.0)
	var mote := _field(motes, 1.0)
	trail.sorting_offset = -60.0
	mote.sorting_offset = -61.0
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 8.0
	var core := s._node(quad, s.than._mat("tinh_hach"), at)
	core.sorting_offset = 12.0
	var plate := PlaneMesh.new()
	plate.size = Vector2.ONE * 2.0
	var disc := s._node(plate, s.than._mat("tinh_do", {"chart": chart}), at)
	disc.sorting_offset = 2.0
	var box := BoxMesh.new()
	var mark := s._node(box, s.than._mat("tinh_do_dat", {"chart": chart}), at)
	mark.set_instance_shader_parameter("hue", hue)
	var skin := s._node(tube, s.than._mat("cot_sao"), at)
	var pith := s._node(tube, s.than._mat("cot_sao"), at)
	skin.sorting_offset = 8.0
	pith.sorting_offset = 9.0
	pith.set_instance_shader_parameter("heart", 1.0)
	for n: MeshInstance3D in [core, mark, skin, pith]:
		n.custom_aabb = AABB(Vector3.ONE * -60.0, Vector3.ONE * 120.0)
	skin.visible = false
	pith.visible = false
	var choir := _voice("hop_xuong", at)
	choir.volume_db = -14.0
	var share: float = [0.35, 0.65, 1.0][arena.fine]
	streaks.visible_instance_count = int(streaks.instance_count * share)
	motes.visible_instance_count = int(motes.instance_count * share)
	nodes.append_array([trail, mote, core, disc, mark, skin, pith, choir])
	arena.sound("chuong", by.aim(), 1.35)
	var e0 := s._add(by, nodes, 14.0, func(e: Dictionary, dt: float) -> void:
		var now: float = e["t"]
		if st["go"] < 0.0 and st["off"] < 0.0:
			if by.dead or by.stun_t > 0.0 or by.charge != slot:
				_break(by, e, st, slot)
			else:
				_charge(by, e, st, slot, dir, dt)
		var go: float = st["go"]
		var c: float = st["c"]
		var lv: int = st["lv"]
		var here: Vector3 = st["at"]
		var in_ := smoothstep(0.0, 0.45, now)
		var out_ := 1.0
		var fell: float = now - go - WAIT if go >= 0.0 else -1.0        # giây từ lúc cột sáng chạm đất
		var stay: float = STAY[maxi(lv - 1, 0)]
		if st["off"] >= 0.0:
			out_ = 1.0 - smoothstep(0.0, 0.5, now - st["off"])
		elif go >= 0.0:
			out_ = 1.0 - smoothstep(stay + 0.15, stay + 0.95, fell)
			if fell >= 0.0 and not e.has("fell"):
				e["fell"] = true
				_land(by, st, lv, nodes)
			if fell >= 0.0 and fell < stay:
				_burn(by, e, st, lv, fell, dt)
			elif fell >= stay:
				e.erase("danger")
		var near := clampf(1.0 + fell / WAIT, 0.0, 1.0) if go >= 0.0 else 0.0
		var r: float = lerpf(1.6, R[0], clampf(now / STEP[0], 0.0, 1.0)) if lv == 0 else R[lv - 1]
		st["r"] = lerpf(st.get("r", r), r, 1.0 - exp(-9.0 * dt))
		var wide: float = st["r"]
		var burning := clampf(fell / 0.10, 0.0, 1.0) * (1.0 - smoothstep(stay - 0.08, stay + 0.22, fell)) if fell >= 0.0 else 0.0
		# tinh hạch lớn dần theo mức niệm, nén lại trước khi giáng
		var high := lerpf(HIGH[0], HIGH[2], smoothstep(0.0, 1.0, c))
		if lv > 0 and go >= 0.0:
			high = lerpf(st["high"], HIGH[lv - 1], smoothstep(0.0, 0.8, now - go))
		else:
			st["high"] = high
		var top := here + Vector3(0, high, 0)
		var tight := smoothstep(0.55, 0.97, near) * (1.0 - clampf(fell * 6.0, 0.0, 1.0) if fell > 0.0 else 1.0)
		var heart := lerpf(0.25, HEART[2], pow(c, 0.8)) * smoothstep(0.1, 0.8, now)
		if lv > 0 and go >= 0.0:
			heart = lerpf(heart, HEART[lv - 1], smoothstep(0.0, 0.5, now - go))
		heart *= (1.0 - 0.45 * tight) * (1.0 + 0.04 * sin(now * 23.0)) * (1.0 + 0.55 * burning)
		core.position = top
		core.scale = Vector3.ONE * maxf(heart, 0.01)
		core.set_instance_shader_parameter("power", c)
		core.set_instance_shader_parameter("tight", tight)
		core.set_instance_shader_parameter("fade", in_ * out_)
		disc.position = top
		disc.scale = Vector3.ONE * (wide * 1.5 + 3.5) * (1.0 - 0.18 * tight)
		disc.set_instance_shader_parameter("level", lv + (0.0 if lv > 0 else c))
		disc.set_instance_shader_parameter("fade", in_ * out_ * (0.85 + 0.6 * tight))
		# vạn sao đổ về nhanh dần
		st["flow"] += dt * (0.10 + 0.10 * c + 0.34 * near + 0.30 * burning)
		for m: MultiMeshInstance3D in [trail, mote]:
			var x: ShaderMaterial = m.material_override
			x.set_shader_parameter("at", top)
			x.set_shader_parameter("heart", heart)
			x.set_shader_parameter("flow", st["flow"] * (1.0 if m == trail else 0.55))
			x.set_shader_parameter("gate", lerpf(0.30, 1.0, c))
			x.set_shader_parameter("fade", smoothstep(0.15, 0.9, now) * out_ * (0.85 if m == trail else 1.1))
		mark.position = here
		mark.scale = Vector3(wide * 3.6, 12.0, wide * 3.6)
		mark.set_instance_shader_parameter("blaze", burning * (0.92 + 0.08 * sin(now * 31.0)))
		mark.set_instance_shader_parameter("level", float(lv))
		mark.set_instance_shader_parameter("count", near if fell < 0.0 else 0.0)
		mark.set_instance_shader_parameter("fade", in_ * out_ * ((1.0 - 0.7 * burning) if fell < stay else 0.0))
		# trời đêm và ánh sáng của tinh hạch
		scr.set_shader_parameter("stars", 0.96 * in_ * out_)
		scr.set_shader_parameter("land", Vector3(0.26, 0.32, 0.55).lerp(Vector3(0.31, 0.39, 0.68), burning))
		scr.set_shader_parameter("flash", 0.10 * exp(-fell * 9.0) if fell >= 0.0 else 0.0)
		scr.set_shader_parameter("fire", Vector4(here.x, here.y + 1.5, here.z, wide * 1.7 + 4.0))
		scr.set_shader_parameter("fire_k", (0.35 * c + 0.45 * near) * out_ if fell < 0.0 else (1.0 + 0.10 * sin(now * 41.0)) * burning + 0.25 * out_)
		arena.dawn((top - by.global_position).normalized(), (0.5 + 0.9 * c + 0.6 * near) * in_ * out_, BLUE)
		arena.ember(here + Vector3(0, 5.0, 0), (6.5 * burning * randf_range(0.93, 1.05) + 1.2 * near * out_) if go >= 0.0 else 0.8 * c, 26.0 + wide * 3.0, BLUE)
		choir.position = top
		choir.volume_db = lerpf(-14.0, 1.0, c) if go < 0.0 else (lerpf(choir.volume_db, 3.0 - 9.0 * clampf(fell, 0.0, 1.0), 1.0 - exp(-6.0 * dt)) if out_ >= 1.0 else linear_to_db(maxf(out_, 0.001)) - 6.0)
		# cột sáng: tia dẫn mảnh rồi bung rộng, tắt thì thắt lại
		var lead := smoothstep(-0.16, -0.02, fell) if go >= 0.0 else 0.0
		skin.visible = lead > 0.0 and fell < stay + 0.25
		pith.visible = skin.visible
		if skin.visible:
			var open := (1.0 + 0.22 * exp(-fell * 9.0) * cos(fell * 26.0)) * smoothstep(-0.02, 0.07, fell) * (1.0 - smoothstep(stay - 0.05, stay + 0.22, fell))
			var w := wide * 0.96 * maxf(open, 0.02)
			for n: MeshInstance3D in [skin, pith]:
				var k := w if n == skin else w * (0.56 + 0.03 * sin(now * 37.0))
				n.transform = Transform3D(Basis.from_scale(Vector3(k, high, k)), here)
				n.set_instance_shader_parameter("tall", high)
				n.set_instance_shader_parameter("girth", maxf(k, 0.2))
				n.set_instance_shader_parameter("fade", lead * (1.0 if n == pith else smoothstep(0.0, 0.3, open)))
		if mine:
			_watch(by, now, go, fell, lv, c, stay)
		if go >= 0.0 and fell > stay + 1.0:
			e["life"] = 0.0,
		func() -> void:
			arena.dawn(Vector3.UP, 0.0)
			arena.ember(Vector3.ZERO, 0.0)
			if is_instance_valid(by) and by.charge == slot:
				by.charge = &"")
	st["e"] = e0


## Đang giữ nút: tâm lướt theo hướng ngắm, đủ giây thì lên mức; thả nút hoặc đủ năm giây thì khóa tâm.
func _charge(by: Player, e: Dictionary, st: Dictionary, slot: StringName, dir: Vector3, dt: float) -> void:
	var now: float = e["t"]
	by.charge_t = now
	by._lunge = Vector3.ZERO
	by._lunge_t = 0.1
	st["c"] = clampf(now / STEP[2], 0.0, 1.0)
	var goal := _aim(by, dir)
	st["at"] = s.ground((st["at"] as Vector3).move_toward(goal, dt * 9.0))
	var flat := u._flat((st["at"] as Vector3) - by.global_position + dir * 0.01)
	by.face = lerp_angle(by.face, atan2(flat.x, flat.z), 1.0 - exp(-10.0 * dt))
	by._aim_dir = flat
	by._aim_t = 0.2
	var lv := 0
	for k: float in STEP:
		lv += int(now >= k)
	if lv > st["lv"]:
		st["lv"] = lv
		arena.sound("ngoc", by.aim(), [1.0, 1.0, 1.22, 1.5][lv])
		arena.sound("chuong", by.aim(), [1.0, 1.5, 1.2, 0.85][lv])
		arena._ring((st["at"] as Vector3) + Vector3(0, 0.3, 0), Vector3.UP, R[lv - 1] * 2.6, 0.5, true)
		if by == arena.me:
			by.rig.shake(0.25 * lv)
	if randf() < dt * (14.0 + 30.0 * st["c"]):                                   # bụi sao bốc lên quanh người niệm
		var x := randf() * TAU
		s.bit(4, by.global_position + Vector3(sin(x), 0.1, cos(x)) * randf_range(0.6, 1.9), Vector3(-sin(x) * 0.4, randf_range(1.6, 3.4), -cos(x) * 0.4), 1.2, 0.16, 0.02, Color(0.55, 0.80, 1.0), 0.3)
	var loose := lv > 0 and (now >= STEP[2] or (by.hold_b != slot and now >= by.niem))
	if by is Khach:                                                      # đối thủ qua mạng: chờ máy họ báo đã thả tay
		var said: Array = (by as Khach).loosed
		loose = not said.is_empty()
		if loose:
			lv = said[0]
			st["lv"] = lv
			st["at"] = said[1]
			(by as Khach).loosed = []
	if loose:
		arena.tell(by, "tha", [lv, st["at"]])
		st["go"] = now
		by.charge = &""
		by.cd[slot] = by.full_cd(slot)
		by._lunge_t = 0.55
		by.hero.stop_act()
		by.hero.full("Giang", 1.0)
		arena.sound("rut_kiem", by.aim(), 0.6)
		arena.sound("gio", st["at"], 0.6)
		s._danger(e, st["at"], Vector3.UP, 0.0, R[lv - 1])
		s._lock(by, arena.pick_target(by.global_position + Vector3.UP, by.rig.forward(), 26.0, by), 1.4)
		e["wide"] = true                                                 # bot thấy thì chạy hẳn ra ngoài


## Bị hất ngã, bị hạ hoặc tự lướt đi: sao tan, chiêu hồi một phần.
func _break(by: Player, e: Dictionary, st: Dictionary, slot: StringName) -> void:
	arena.tell(by, "gay", [])
	st["off"] = e["t"]
	e["life"] = e["t"] + 0.55
	if by.charge == slot:
		by.charge = &""
	by.cd[slot] = minf(by.full_cd(slot), 6.0)
	if not by.dead and by.stun_t <= 0.0:
		by.hero.stop_full()
	arena.sound("fail", by.aim())


func _watch(by: Player, now: float, go: float, fell: float, lv: int, c: float, stay: float) -> void:
	if go < 0.0:
		by.rig.gaze(0.2, 1.7 + 0.75 * c, 0.10 + 0.04 * c, 0.0, 20.0 + 5.0 * c, 4.6 + 1.2 * c)
	elif fell < stay + 0.1:
		by.rig.gaze(0.2, 1.75 + 0.30 * lv, 0.08 + 0.015 * lv, 0.0, 19.0 + 2.4 * lv, 4.6 + 0.6 * lv)
	elif fell < stay + 0.8 and lv > 1:
		by.rig.gaze(0.2, 1.7, -0.22, 0.0, 6.0, 3.0)
	if fell >= 0.0 and fell < stay:
		by.rig.shake([0.0, 1.0, 0.55, 0.8][lv] * (0.6 + 0.4 * sin(now * 9.0)))


## Khoảnh khắc chạm đất: nổ bùng, vành bụi, nền đá nung thành thủy tinh.
func _land(by: Player, st: Dictionary, lv: int, nodes: Array) -> void:
	var at: Vector3 = st["at"]
	var r: float = R[lv - 1]
	var stay: float = STAY[lv - 1]
	var v := _voice("laser_tram", at)
	v.pitch_scale = [1.35, 1.12, 0.92][lv - 1]
	nodes.append(v)
	s._add(null, [], stay + 0.6, func(e: Dictionary, _d: float) -> void:
		if is_instance_valid(v):
			v.volume_db = 5.0 + linear_to_db(maxf(1.0 - smoothstep(stay, stay + 0.55, e["t"]), 0.001)))
	arena.sound("no", at, [0.9, 0.6, 0.42][lv - 1])
	arena._ring(at + Vector3(0, 0.6, 0), Vector3.UP, r * 5.0, 0.5, true)
	arena._ring(at + Vector3(0, 1.4, 0), Vector3.UP, r * 3.4, 0.8, true)
	var d := at.distance_to(arena.me.global_position)
	if d < 50.0:
		arena.me.rig.shake([1.2, 2.0, 3.2][lv - 1] * (1.0 - d / 60.0))
	s._debris(at, r * 1.05, [8, 18, 36][lv - 1])
	var mat: ShaderMaterial = s.than._mat("may_khoi", {"sky": Vector3(0.30, 0.38, 0.56), "low": Vector3(0.070, 0.095, 0.16), "lamp": at + Vector3(0, 1.0, 0), "lamp_r": r * 2.2, "reach": r * 1.5, "rise": 0.8, "grow": 0.9})
	var dust := s.quyet._puffs([34, 64, 110][lv - 1], randi(), 60.0, mat, func(i: int, rng: RandomNumberGenerator) -> Array:
		var x := TAU * i * 0.382 + rng.randf_range(-0.05, 0.05)
		return [Vector3(sin(x), 0, cos(x)) * r * rng.randf_range(1.0, 1.2) + Vector3(0, rng.randf_range(0.0, 0.5), 0), r * rng.randf_range(0.34, 0.60), rng.randf_range(0.35, 1.0), rng.randf_range(0.35, 0.70), float(i % 3 != 0)])
	s.add_child(dust)
	dust.position = at
	dust.sorting_offset = 7.0
	s._add(null, [dust], 2.0, func(e: Dictionary, _d: float) -> void:
		var now: float = e["t"]
		mat.set_shader_parameter("age", now)
		mat.set_shader_parameter("fade", smoothstep(0.0, 0.05, now) * (1.0 - smoothstep(0.4, 1.95, now)))
		mat.set_shader_parameter("lamp_c", Vector3(0.42, 0.72, 1.3) * (2.2 * exp(-now * 1.4) + 0.7)))
	# mặt đất hóa thủy tinh
	var wide := r * 1.45
	var g := s._patch(at, wide, s.than._mat("thuy_tinh", {"steps": [0, 18, 28][arena.fine]}), GLASS, 0.07)
	g.sorting_offset = -4.0
	g.set_instance_shader_parameter("hold", GLASS)
	g.set_instance_shader_parameter("girth", r * 0.8)
	var mark := [at, r * 1.05]
	glass.append(mark)
	s._linger(by, &"van_tinh", at, r, 2.2, 3.0, Vector3.ZERO, 0.0, 3.0, stay)
	s._add(null, [], GLASS, func(e: Dictionary, _d: float) -> void:
		var now: float = e["t"]
		if now > GLASS - 0.9:
			glass.erase(mark)
		if is_instance_valid(g):
			g.set_instance_shader_parameter("now", now)
			g.set_instance_shader_parameter("beam", 1.0 - smoothstep(stay - 0.05, stay + 0.22, now))
			g.set_instance_shader_parameter("night", 1.0 - smoothstep(stay + 0.15, stay + 0.95, now)),
		func() -> void: glass.erase(mark))


## Trong cột sáng: cú đầu rồi thiêu mỗi phần tư giây. Mức ba xuyên thủng khiên linh lực.
func _burn(by: Player, e: Dictionary, st: Dictionary, lv: int, fell: float, dt: float) -> void:
	var at: Vector3 = st["at"]
	var r: float = R[lv - 1]
	for i in lv:
		if randf() < dt * 40.0:
			var x := randf() * TAU
			s.bit(4, at + Vector3(sin(x), 0.02, cos(x)) * r * randf_range(0.95, 1.25), Vector3(sin(x) * 2.0, randf_range(5.0, 13.0), cos(x) * 2.0), randf_range(0.7, 1.4), 0.34, 0.03, Color(0.62, 0.84, 1.0), 0.6)
	if fell < st["tick"]:
		return
	var first: bool = st["tick"] == 0.0
	st["tick"] += TICK
	if lv == 1 and not first:
		return
	for d in s._others(by):
		var to: Vector3 = d.global_position - at
		if Vector2(to.x, to.z).length() > r or to.y > HIGH[lv - 1]:
			continue
		var dmg: float = FIRST[lv - 1] if first else BURN[lv - 1]
		arena._hit(d, {"by": by, "kind": ID, "dir": Vector3.DOWN, "dmg": dmg, "tint": BLUE, "heavy": first, "quiet": not first, "pierce": 1.0 if lv == 3 else 0.0})
		if lv == 3 and d is Player and d.shield > 0.0:
			d.shield = 0.0
			d.shield_t = 0.0
			arena.sound("re", d.aim(), 1.3)
