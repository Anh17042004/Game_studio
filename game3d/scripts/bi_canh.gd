class_name BiCanh
extends Node3D
## Những chuyện xảy ra trong một trận ở bí cảnh: Kiếp Khí khép dần năm đợt, Bổn Mệnh Phi Kiếm ở Kiếm Trủng, dị bảo xuất thế.
## Đấu tay đôi với bạn và bãi tập không có những thứ này.

## Mỗi đợt: giây bắt đầu khép, khép trong bao lâu, bán kính sau khi khép, máu mất mỗi giây khi đứng ngoài.
## Trận dài chừng 18 phút: năm phút đầu yên để đi săn, tìm đồ, tu luyện; phút 6 tới 13 tranh báu; sau đó dồn về một chỗ quyết chiến.
const PHASE := [[360.0, 70.0, 130.0, 3.0], [570.0, 60.0, 84.0, 4.0], [760.0, 55.0, 50.0, 6.0], [920.0, 50.0, 26.0, 9.0], [1050.0, 45.0, 11.0, 14.0]]
static var rush := 1.0                     # bài kiểm tra cho đồng hồ trận chạy nhanh lên
const START := 215.0
const TALL := 78.0
const BORN := [210.0, 480.0, 800.0]                # dị bảo xuất thế lúc nào
const HERALD := 9.0                        # cột sáng báo trước bao lâu
const TAKE := 5.0                          # đứng trên đàn kiếm bấy nhiêu giây thì thu phục được phi kiếm
const NEAR := 6.0
const SHOT := 3.2                          # phi kiếm hộ thân tự đánh mỗi bao lâu
const GIFTS := [["Huyền Quy Giáp", "Hộ thể thêm 110 trong 45 giây"], ["Phong Lôi Dực", "Chạy nhanh hơn trong 60 giây"], ["Tụ Linh Đan", "Mọi chiêu hồi lại ngay"]]

const SIP := 4.0                           # đứng trên tế đàn bấy nhiêu giây thì lấy được huyết châu
const DRAW := 0.14                         # huyết châu hút lại bấy nhiêu phần sát thương gây ra
const SOAK := 8.0                          # tu vi mỗi giây khi đứng trong hồ máu, ngồi thiền thì gấp rưỡi
const BURN := 0.022                        # hồ máu ăn mòn bấy nhiêu phần máu mỗi giây

var arena: Arena
var s: Spells
var on := false
var t := 0.0
var r := START
var c := Vector2.ZERO
var phase := -1                            # đợt đang khép hoặc vừa khép
var closing := false
var spot := Vector3.ZERO                   # phi kiếm đang ở đâu
var lord: Player                           # ai đang giữ phi kiếm
var bond := 0.0                            # đã thu phục được mấy giây
var who: Player                            # ai đang thu phục
var pearl := Vector3.ZERO                  # huyết châu đang ở đâu
var fiend: Player                          # ai đang giữ huyết châu
var sip := 0.0
var sipper: Player
var loot := {}                             # dị bảo đang có mặt
var _posts: Array[TruTran] = []
var _path: Array[Vector2] = []             # tâm vòng sau mỗi đợt
var _wall: MeshInstance3D
var _wm: ShaderMaterial
var _sword: Node3D
var _beam: MeshInstance3D
var _ring: Array[MeshInstance3D] = []
var _guard: Array[MeshInstance3D] = []
var _blue: ShaderMaterial
var _gold: ShaderMaterial
var _tick := 0.0
var _bolt := 0.0
var _shot := 0.0
var _said := -1
var _rest := 0.0
var _drops := 0
var _dim := 0.0
var _orb: Node3D
var _glow: MeshInstance3D
var _red: ShaderMaterial
var _orb_rest := 0.0
var _gulp := -1
var _wet := false
var _drip := 0.0


func setup(sp: Spells) -> void:
	s = sp
	arena = sp.arena
	_wm = sp.than._mat("kiep_khi", {})
	var y := CylinderMesh.new()
	y.top_radius = 1.0
	y.bottom_radius = 1.0
	y.height = 1.0
	y.radial_segments = 72
	y.rings = 1
	y.cap_top = false
	y.cap_bottom = false
	_wall = _put(y, _wm)
	_wall.custom_aabb = AABB(Vector3(-1, -0.5, -1), Vector3(2, 1, 2))
	_blue = sp.than._mat("cot", {"tint": Color(0.42, 0.74, 1.0), "speed": -0.5, "low": 0.35})
	_gold = sp.than._mat("cot", {"tint": Color(1.0, 0.76, 0.34), "speed": -0.7, "low": 0.35})
	# phi kiếm: thanh kiếm cổ thu nhỏ, chữ khắc rực sáng, năm thanh nhỏ vây quanh sáng dần khi được thu phục
	var steel: ShaderMaterial = arena.trung._steel.duplicate()
	for k: Array in [["runes", 5.0], ["moss", 0.0], ["shine", 0.9], ["floor_y", -300.0], ["dark", Color(0.34, 0.42, 0.54)], ["light", Color(0.92, 0.97, 1.0)]]:
		steel.set_shader_parameter(k[0], k[1])
	var body := KiemTrung.sword(77, 0, 5)
	_sword = Node3D.new()
	add_child(_sword)
	var big := _put(body, steel, _sword)
	big.scale = Vector3(0.40, 0.42, 0.40)
	_beam = _put(sp.dao.g["cot"], _blue)
	for i in 5:
		_ring.append(_put(arena._blade(), arena._spirit[2], _sword))
	for i in 3:
		var g := _put(body, steel)
		g.scale = Vector3.ONE * 0.10
		_guard.append(g)
	# huyết châu: viên ngọc máu có mạch đập, ba vòng máu quay quanh
	_red = sp.than._mat("cot", {"tint": Color(1.0, 0.16, 0.08), "speed": -0.6, "low": 0.35})
	_orb = Node3D.new()
	add_child(_orb)
	var ball := SphereMesh.new()
	ball.radius = 0.55
	ball.height = 1.1
	ball.radial_segments = 28
	ball.rings = 14
	_put(ball, sp.than._mat("huyet_chau", {}), _orb)
	for i in 2:
		var o := TorusMesh.new()
		o.inner_radius = 0.82 + 0.20 * i
		o.outer_radius = o.inner_radius + 0.05
		o.rings = 40
		o.ring_segments = 5
		_put(o, _red_metal(), _orb)
	_glow = _put(sp.dao.g["cot"], _red)
	for i in 3:                            # ba trụ trận dùng đi dùng lại, không xóa: chiêu đang bay còn nhắm vào chúng
		var x := TruTran.new()
		add_child(x)
		x.setup(arena)
		_posts.append(x)
	close()


func _put(m: Mesh, mat: Material, to: Node3D = self) -> MeshInstance3D:
	var x := MeshInstance3D.new()
	x.mesh = m
	x.material_override = mat
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	to.add_child(x)
	return x


func _red_metal() -> StandardMaterial3D:
	var x := StandardMaterial3D.new()
	x.albedo_color = Color(0.30, 0.03, 0.03)
	x.metallic = 0.6
	x.roughness = 0.3
	x.emission_enabled = true
	x.emission = Color(0.60, 0.05, 0.02)
	return x


# ---------- vào trận, ra trận ----------

func open() -> void:
	close()
	on = true
	t = 0.0
	r = START
	c = Vector2.ZERO
	phase = -1
	closing = false
	# vòng cuối nằm trong bí cảnh chính, mỗi vòng sau nằm gọn trong vòng trước
	var a := randf() * TAU
	var last := Vector2(sin(a), cos(a)) * randf_range(4.0, 36.0)
	_path = [Vector2.ZERO]
	for i in PHASE.size():
		_path.append(last * (i + 1.0) / PHASE.size())
	spot = altar()
	lord = null
	who = null
	bond = 0.0
	_rest = 0.0
	pearl = shrine()
	fiend = null
	sipper = null
	sip = 0.0
	_orb_rest = 0.0
	_orb.visible = true
	_glow.visible = true
	_drops = 0
	_sword.visible = true
	_beam.visible = true


func close() -> void:
	on = false
	lord = null
	who = null
	fiend = null
	sipper = null
	_orb.visible = false
	_glow.visible = false
	arena.chi.idol.set_shader_parameter("awake", 0.0)
	_unloot()
	_wall.visible = false
	_sword.visible = false
	_beam.visible = false
	for g in _guard:
		g.visible = false
	var all: Array = arena.targets.duplicate()
	all.append(arena.me)
	for p: Variant in all:
		if p is Player:
			p.storm = false
			p.blade = false
			p.leech = false
			p.fierce = false


func altar() -> Vector3:
	return s.ground(Vector3(KiemTrung.C.x, 0, KiemTrung.C.y))


func shrine() -> Vector3:
	return s.ground(Vector3(HuyetTri.C.x, 0, HuyetTri.C.y))


func _process(dt: float) -> void:
	var want := 1.0 if on and arena.me != null and arena.me.storm else 0.0
	if want != _dim:
		_dim = move_toward(_dim, want, dt * 1.6)
		arena.storm(_dim)
	if not on:
		return
	_draw_wall()
	_draw_sword(dt)
	_draw_orb()


func _physics_process(dt: float) -> void:
	if not on or not arena.live:
		return
	t += dt * rush
	var alive: Array = arena.targets.filter(func(p: Node3D) -> bool: return p is Player and (p as Player).alive())
	_shrink(dt, alive)
	_claim(dt, alive)
	_thirst(dt, alive)
	_bathe(dt, alive)
	_treasure(alive)


# ---------- Kiếp Khí ----------

func _shrink(dt: float, alive: Array) -> void:
	closing = false
	for i in PHASE.size():
		var from: float = PHASE[i][0]
		if t < from:
			break
		if phase < i:
			phase = i
			arena.sound("sam", arena.me.aim(), 0.7)
			arena.hint.emit("Kiếp Khí đang khép lại, chạy vào trong" if i < 4 else "Kiếp Khí khép lần cuối, quyết chiến")
		var k := clampf((t - from) / float(PHASE[i][1]), 0.0, 1.0)
		var was: float = START if i == 0 else PHASE[i - 1][2]
		r = lerpf(was, PHASE[i][2], k)
		c = _path[i].lerp(_path[i + 1], k)
		closing = k < 1.0
	_tick -= dt
	_bolt -= dt
	if _tick > 0.0:
		return
	_tick = 0.5
	var ache: float = PHASE[maxi(phase, 0)][3]
	for p: Player in alive:
		p.storm = outside(p.global_position)
		if not p.storm or p.clash:
			continue
		p._calm = 0.0
		p.hp = maxf(p.hp - ache * 0.5, 0.0)
		p.wounded.emit(ache * 0.5)
		if p.sit:
			p.settle()
		if p.hp <= 0.0:
			p._die(null)
		elif _bolt <= 0.0 and randf() < 0.30:
			_smite(p)
	if _bolt <= 0.0:
		_bolt = 1.6


## Lôi kiếp vô chủ giáng xuống người còn ở ngoài.
func _smite(p: Player) -> void:
	var at := s.ground(p.global_position + p.pace() * 0.5)
	if not arena.solid(at):
		return
	s.dao.warn(null, at, 2.8, 0.95)
	s._add(null, [], 0.95, func(_e: Dictionary, _d: float) -> void: pass, func() -> void:
		if not on:
			return
		s.dao.bolt(at + Vector3(randf_range(-5, 5), 34, randf_range(-5, 5)), at, 0.34, s.dao.m["set"], 0.36, 3)
		arena.sound("loi", at, 1.1)
		arena._quake(at, 0.4)
		s._dust(at, 1.2, 8)
		for q: Node3D in arena.targets.duplicate():
			if q is Player and q.alive() and q.global_position.distance_to(at) < 2.8:
				q.hurt(20.0, Vector3.UP, null)
				q.slow(0.8))


func outside(p: Vector3) -> bool:
	return on and phase >= 0 and p.z < 500.0 and Vector2(p.x, p.z).distance_to(c) > r


## Còn cách mép an toàn bao xa, âm là đang ở ngoài.
func room(p: Vector3) -> float:
	return r - Vector2(p.x, p.z).distance_to(c) if on and phase >= 0 and p.z < 500.0 else 999.0


## Chỗ nên chạy tới: tâm vòng kế tiếp.
func safe() -> Vector3:
	return s.ground(Vector3(c.x, 0, c.y))


## Dòng chữ báo vòng, rỗng nếu chưa có gì để nói.
func word() -> String:
	if closing:
		return "Kiếp Khí đang khép"
	var i := phase + 1
	if i >= PHASE.size():
		return "Kiếp Khí đã khép hết"
	return ("Kiếp Khí khép sau %d:%02d" if i > 0 or t > 240.0 else "Tầm bảo, tu luyện  ·  Kiếp Khí tới sau %d:%02d") % [int(PHASE[i][0] - t) / 60, int(PHASE[i][0] - t) % 60]


func _draw_wall() -> void:
	var k := smoothstep(PHASE[0][0] - 10.0, PHASE[0][0], t)
	_wall.visible = k > 0.0
	if k <= 0.0:
		return
	_wall.transform = Transform3D(Basis.from_scale(Vector3(r, TALL, r)), Vector3(c.x, TALL * 0.5 - 22.0, c.y))
	_wm.set_shader_parameter("wide", r)
	_wm.set_shader_parameter("fade", k)


# ---------- Bổn Mệnh Phi Kiếm ----------

func _claim(dt: float, alive: Array) -> void:
	if lord != null:
		if not is_instance_valid(lord) or not lord.alive():
			if is_instance_valid(lord):        # chủ gục thì kiếm cắm lại ngay chỗ đó, ai tới trước thì được
				spot = s.ground(lord.global_position)
				if not arena.solid(spot):
					spot = altar()
				lord.blade = false
				arena.hint.emit("%s không còn trong trận, Phi Kiếm vô chủ" % lord.title)
			lord = null
			bond = 0.0
			_rest = 1.5
			_sword.visible = true
			_beam.visible = true
			return
		_escort(dt)
		return
	_rest -= dt
	if _rest > 0.0:
		return
	var close_: Array = alive.filter(func(p: Player) -> bool: return Vector2(p.global_position.x - spot.x, p.global_position.z - spot.z).length() < NEAR and absf(p.global_position.y - spot.y) < 3.5)
	var one: Player = close_[0] if close_.size() == 1 else null
	if one != who and one != null:
		bond = 0.0
		_said = -1
	who = one
	if one == null:
		bond = maxf(bond - dt, 0.0)
		return
	one.slow_t = maxf(one.slow_t, 0.25)        # kiếm ý áp bách
	if one._calm < 0.7 or one.flying or not one.kiep.is_empty() or one.clash:
		return
	one._calm = minf(one._calm, 4.9)           # đang chịu kiếm ý thì vết thương không tự lành
	bond += dt
	var n := int(bond)
	if n != _said:
		_said = n
		if n > 0:                              # mỗi giây một luồng kiếm ý thử người, đau nhưng không chết
			var x := randf() * TAU
			arena._sparks(one.aim(), Vector3(sin(x), 0.4, cos(x)), Color(0.62, 0.84, 1.0, 0.9), 14, 7.0)
			arena.sound("sword", one.aim(), 0.8 + 0.12 * n)
			one.hp = maxf(one.hp - one.top * 0.03, 1.0)
			one.hero.flash()
		if one == arena.me:
			arena.hint.emit("Kiếm ý áp bách, đứng vững để thu phục Phi Kiếm" if n == 0 else "Đang thu phục Bổn Mệnh Phi Kiếm  %d/%d" % [n, int(TAKE)])
	if bond < TAKE:
		return
	give(one)


func give(p: Player) -> void:
	lord = p
	who = null
	bond = 0.0
	p.blade = true
	_shot = 1.5
	_sword.visible = false
	_beam.visible = false
	arena.sound("rut_kiem", p.aim())
	arena.sound("chuong", p.aim(), 1.2)
	arena._ring(p.global_position + Vector3(0, 0.4, 0), Vector3.UP, 18.0, 0.8, true)
	for i in 36:
		var x := randf() * TAU
		s.bit(4, p.global_position + Vector3(sin(x), 0.4 + randf() * 1.6, cos(x)), Vector3(sin(x) * randf_range(3, 9), randf_range(2, 10), cos(x) * randf_range(3, 9)), 1.1, 0.40, 0.03, Color(0.62, 0.86, 1.0, 1.0), 1.4, 2.0)
	arena.shout = {"by": p, "text": "Bổn Mệnh Phi Kiếm nhận chủ", "tint": Color(0.62, 0.86, 1.0), "t": 0.0}
	if p == arena.me:
		arena.hint.emit("Đòn đánh thường mạnh hơn một phần ba, phi kiếm tự bay ra giết địch")


## Phi kiếm hộ thân: cứ một lúc lại tự lao vào địch gần nhất nhìn thấy được.
func _escort(dt: float) -> void:
	_shot -= dt
	if _shot > 0.0 or lord.sit or not lord.kiep.is_empty() or lord.clash or lord.lag_t > 0.0:
		return
	_shot = 0.4
	var from := lord.aim() + Vector3(0, 0.9, 0)
	var best := 20.0
	var foe: Node3D = null
	for d in arena.targets:
		if arena.mine(d, lord) or not d.alive() or not d is Player or (d as Player).clash:
			continue
		var l: float = d.aim().distance_to(from)
		if l < best and get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, d.aim(), 1)).is_empty():
			best = l
			foe = d
	if foe != null:
		_shot = SHOT
		arena.shoot(lord, &"sword", from, (foe.aim() - from).normalized(), foe)


func _draw_sword(dt: float) -> void:
	var now := Time.get_ticks_msec() * 0.001
	if lord == null:
		var k := bond / TAKE
		var on_altar := spot.distance_to(altar()) < 1.0
		_sword.position = spot + Vector3(0, (0.9 if on_altar else 0.5) + 0.14 * sin(now * 1.3) + 0.8 * k, 0)
		_beam.transform = Transform3D(Basis.from_scale(Vector3(1.5 + 2.0 * k, 34.0, 1.5 + 2.0 * k)), spot)
		_beam.set_instance_shader_parameter("fade", 0.30 + 0.4 * k)
		(_sword.get_child(0) as Node3D).rotation.y = now * 0.6
		for i in 5:
			var a := now * (0.7 + 2.2 * k) + TAU * i / 5.0
			_ring[i].visible = bond >= i + 0.4
			_ring[i].transform = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3.ONE * 0.9), Vector3(sin(a) * 2.0, 2.4, cos(a) * 2.0))
	for i in 3:
		var g := _guard[i]
		g.visible = lord != null and is_instance_valid(lord) and lord.hero.visible
		if not g.visible:
			continue
		var back := Vector3(-sin(lord.face), 0, -cos(lord.face))
		var side := back.cross(Vector3.UP)
		var ready := smoothstep(SHOT, SHOT - 0.6, _shot) if i == 1 else 1.0
		var to := lord.global_position + back * 0.62 + side * (i - 1) * 0.52 + Vector3(0, 1.75 + (0.28 if i == 1 else 0.0) + 0.05 * sin(now * 2.0 + i), 0)
		g.position = to if g.position.distance_to(to) > 6.0 else g.position.lerp(to, 1.0 - exp(-14.0 * dt))
		g.basis = Basis(back, (i - 1) * -0.34) * Basis(Vector3.UP, lord.face) * Basis.from_scale(Vector3.ONE * 0.10 * maxf(ready, 0.01))


# ---------- Huyết Trì ----------

## Đứng trong hồ máu: tu vi tăng nhanh, máu cạn dần nhưng không chết, chân nặng.
func _bathe(dt: float, alive: Array) -> void:
	_drip -= dt
	for p: Player in alive:
		if p.clash or p.flying or not arena.chi.wade(p.global_position):
			if p == arena.me:
				_wet = false
			continue
		arena.tu.gain(p, SOAK * dt * (1.5 if p.sit else 1.0))
		p.hp = maxf(p.hp - p.top * BURN * dt, minf(p.hp, p.top * 0.12))
		p._calm = minf(p._calm, 1.0)
		p.slow_t = maxf(p.slow_t, 0.2)
		if _drip <= 0.0:
			var x := randf() * TAU
			s.bit(4, p.global_position + Vector3(sin(x) * 0.8, 0.5, cos(x) * 0.8), Vector3(-sin(x) * 0.5, randf_range(1.2, 2.6), -cos(x) * 0.5), 0.9, 0.26, 0.04, Color(1.0, 0.16, 0.08, 0.9), 0.0)
		if p == arena.me and not _wet:
			_wet = true
			arena.hint.emit("Tắm trong Huyết Trì: tu vi tăng nhanh, máu cạn dần")
	if _drip <= 0.0:
		_drip = 0.09


func _thirst(dt: float, alive: Array) -> void:
	if fiend != null:
		if not is_instance_valid(fiend) or not fiend.alive():
			if is_instance_valid(fiend):
				pearl = s.ground(fiend.global_position)
				if not arena.solid(pearl):
					pearl = shrine()
				fiend.leech = false
				arena.hint.emit("%s không còn trong trận, Huyết Phách Châu vô chủ" % fiend.title)
			fiend = null
			sip = 0.0
			_orb_rest = 1.5
			_orb.visible = true
			_glow.visible = true
		return
	_orb_rest -= dt
	if _orb_rest > 0.0:
		return
	var close_: Array = alive.filter(func(p: Player) -> bool: return Vector2(p.global_position.x - pearl.x, p.global_position.z - pearl.z).length() < 4.2 and absf(p.global_position.y - pearl.y) < 3.0)
	var one: Player = close_[0] if close_.size() == 1 else null
	if one != sipper and one != null:
		sip = 0.0
		_gulp = -1
	sipper = one
	if one == null:
		sip = maxf(sip - dt, 0.0)
		return
	if one._calm < 0.5 or one.flying or not one.kiep.is_empty() or one.clash:
		return
	sip += dt
	var n := int(sip)
	if n != _gulp:
		_gulp = n
		if n > 0:                              # huyết châu đòi máu của người muốn lấy nó
			one.hp = maxf(one.hp - one.top * 0.04, 1.0)
			one.hero.flash()
			for i in 10:
				s.bit(4, one.aim() + s._ball(0.5), (pearl + Vector3(0, 1.6, 0) - one.aim()) * 1.3 + s._ball(1.6), 0.7, 0.24, 0.04, Color(1.0, 0.13, 0.07, 1.0), 0.0)
			arena.sound("ngoc", one.aim(), 0.5 + 0.1 * n)
		if one == arena.me:
			arena.hint.emit("Huyết châu đang hút máu ngươi, đứng yên để nhận nó" if n == 0 else "Đang luyện hóa Huyết Phách Châu  %d/%d" % [n, int(SIP)])
	if sip >= SIP:
		quench(one)


func quench(p: Player) -> void:
	fiend = p
	sipper = null
	sip = 0.0
	p.leech = true
	_orb.visible = false
	_glow.visible = false
	arena.sound("ma", p.aim(), 0.8)
	arena.sound("chuong", p.aim(), 0.6)
	arena._quake(p.global_position, 0.8)
	arena._ring(p.global_position + Vector3(0, 0.4, 0), Vector3.UP, 16.0, 0.8)
	for i in 36:
		var x := randf() * TAU
		s.bit(4, p.global_position + Vector3(sin(x) * 3.0, 0.3 + randf() * 2.0, cos(x) * 3.0), Vector3(-sin(x) * 4.0, randf_range(1, 5), -cos(x) * 4.0), 0.9, 0.42, 0.03, Color(1.0, 0.14, 0.07, 1.0), 0.0)
	arena.shout = {"by": p, "text": "Đoạt được Huyết Phách Châu", "tint": Color(1.0, 0.34, 0.26), "t": 0.0}
	if p == arena.me:
		arena.hint.emit("Đánh trúng địch thì hút lại một phần máu")


## Hút máu từ người trúng đòn.
func drink(by: Player, from: Node3D, dmg: float) -> void:
	by.hp = minf(by.hp + dmg * DRAW, by.top)
	if dmg < 6.0:
		return
	var way := by.aim() - (from as Player).aim()
	for i in mini(3 + int(dmg / 12.0), 9):
		s.bit(4, (from as Player).aim() + s._ball(0.4), way / 0.55 + s._ball(1.8), 0.55, 0.26, 0.05, Color(1.0, 0.15, 0.08, 1.0), 0.0)


func _draw_orb() -> void:
	var now := Time.get_ticks_msec() * 0.001
	var k := sip / SIP
	arena.chi.idol.set_shader_parameter("awake", k if fiend == null else 1.0)
	if fiend != null:
		return
	var beat := pow(maxf(sin(now * 3.2), 0.0), 6.0)
	_orb.position = pearl + Vector3(0, 1.75 + 0.10 * sin(now * 1.4) + 0.5 * k, 0)
	(_orb.get_child(0) as Node3D).scale = Vector3.ONE * (1.0 + 0.10 * beat)
	(_orb.get_child(1) as Node3D).basis = Basis(Vector3(0.3, 1, 0).normalized(), now * (0.9 + 3.0 * k)) * Basis(Vector3.RIGHT, 1.1)
	(_orb.get_child(2) as Node3D).basis = Basis(Vector3(-0.4, 1, 0.2).normalized(), -now * (0.7 + 2.4 * k)) * Basis(Vector3.BACK, 0.9)
	_glow.transform = Transform3D(Basis.from_scale(Vector3(1.4 + 1.8 * k, 30.0, 1.4 + 1.8 * k)), pearl)
	_glow.set_instance_shader_parameter("fade", 0.26 + 0.4 * k)


# ---------- dị bảo ----------

func _treasure(alive: Array) -> void:
	if loot.is_empty():
		if _drops < BORN.size() and t > BORN[_drops]:
			_drops += 1
			_herald()
		return
	var at: Vector3 = loot["at"]
	if loot["wait"] > 0.0:
		loot["wait"] -= get_physics_process_delta_time()
		if loot["wait"] <= 0.0:
			_descend()
		return
	var left := 0
	for x: TruTran in loot["posts"]:
		left += int(x.alive())
	if left > 0:
		return
	if loot["dome"].visible:
		loot["dome"].visible = false
		arena.sound("no", at, 1.3)
		arena._ring(at + Vector3(0, 1.0, 0), Vector3.UP, 14.0, 0.6)
		arena.hint.emit("Kết giới đã vỡ, dị bảo ai nhặt được là của người đó")
	for p: Player in alive:
		if p.aim().distance_to(at + Vector3(0, 1.3, 0)) < 1.9 and not p.clash:
			_grant(p)
			return


func _herald() -> void:
	var at := clear_spot(4.6)
	if at == Vector3.INF:
		return
	var beam := _put(s.dao.g["cot"], _gold)
	beam.transform = Transform3D(Basis.from_scale(Vector3(3.2, 60.0, 3.2)), at)
	beam.set_instance_shader_parameter("fade", 0.42)
	loot = {"at": at, "wait": HERALD, "posts": [], "beam": beam, "dome": null, "gem": null, "gift": randi() % GIFTS.size()}
	arena.sound("chuong", arena.me.aim(), 0.7)
	arena.shout = {"by": arena.me, "text": "Dị bảo xuất thế", "tint": Color(1.0, 0.82, 0.46), "t": 0.0}
	arena.hint.emit("Cột sáng vàng là chỗ dị bảo sắp hạ xuống")


## Chỗ đất trống bằng phẳng trong vòng an toàn của đợt kế tiếp, INF nếu không tìm ra.
func clear_spot(wide: float) -> Vector3:
	var n := mini(phase + 2, PHASE.size())
	var space := get_world_3d().direct_space_state
	for i in 60:
		var a := randf() * TAU
		var q: Vector2 = _path[n] + Vector2(sin(a), cos(a)) * sqrt(randf()) * minf(PHASE[n - 1][2] * 0.7, 46.0)
		if q.length() < Arena.PLAZA + 4.0 or q.length() > 60.0 or arena.trung.grove(q.x, q.y):
			continue
		var p := s.ground(Vector3(q.x, 0, q.y))
		var clear := absf(arena.height(q.x + 3.0, q.y) - p.y) + absf(arena.height(q.x, q.y + 3.0) - p.y) < 1.6
		for j in 9:
			var o := p if j == 0 else s.ground(p + Vector3(sin(j * TAU / 8.0), 0, cos(j * TAU / 8.0)) * wide)
			var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3(0, 14, 0), o + Vector3(0, 0.5, 0), 1))
			clear = clear and h.is_empty()
		if not loot.is_empty() and (loot["at"] as Vector3).distance_to(p) < 14.0:
			clear = false
		if arena.lt.gate != Vector3.INF and arena.lt.gate.distance_to(p) < 14.0:
			clear = false
		if clear:
			return p
	return Vector3.INF


func _descend() -> void:
	var at: Vector3 = loot["at"]
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.86, 0.62, 0.26)
	gold.metallic = 0.75
	gold.roughness = 0.32
	gold.emission_enabled = true
	gold.emission = Color(0.42, 0.24, 0.06)
	var gem := Node3D.new()
	add_child(gem)
	gem.position = at + Vector3(0, 1.5, 0)
	for i in 3:
		var o := TorusMesh.new()
		o.inner_radius = 0.50 + 0.13 * i
		o.outer_radius = o.inner_radius + 0.075
		o.rings = 40
		o.ring_segments = 6
		_put(o, gold, gem)
	var core := SphereMesh.new()
	core.radius = 0.32
	core.height = 0.64
	_put(core, s.than._mat("ket_gioi", {"tint": Color(1.0, 0.86, 0.50), "solid": 1.0}), gem)
	loot["gem"] = gem
	var ball := SphereMesh.new()
	ball.radius = 3.0
	ball.height = 6.0
	ball.radial_segments = 40
	ball.rings = 20
	var dome := _put(ball, s.than._mat("ket_gioi", {"tint": Color(1.0, 0.74, 0.34), "solid": 0.0}))
	dome.position = at + Vector3(0, 1.0, 0)
	loot["dome"] = dome
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		var x := _posts[i]
		x.raise(s.ground(at + Vector3(sin(a), 0, cos(a)) * 4.6), a)
		loot["posts"].append(x)
		arena.targets.append(x)
	arena.sound("giang", at)
	arena._quake(at, 0.7)
	s._dust(at, 4.0, 18)
	arena._ring(at + Vector3(0, 0.4, 0), Vector3.UP, 16.0, 0.8)
	arena.hint.emit("Dị bảo đã hạ xuống: phá ba trụ trận để mở kết giới")


func _grant(p: Player) -> void:
	var at: Vector3 = loot["at"]
	var g: Array = GIFTS[loot["gift"]]
	match loot["gift"]:
		0:
			p.shield = maxf(p.shield, 110.0)
			p.shield_t = 45.0
		1: p.swift_t = 60.0
		2:
			for k: StringName in p.cd:
				p.cd[k] = 0.0
			p.rest.clear()
	p.hp = minf(p.hp + p.top * 0.35, p.top)
	p.stones += 10
	if p.realm >= 0 and p.realm < 3:
		arena.tu.gain(p, TuLuyen.NEED[p.realm] * 0.4)
	arena.sound("ngoc", at, 0.8)
	arena.sound("chuong", at, 1.4)
	for i in 30:
		s.bit(4, at + Vector3(0, 1.4, 0), s._ball(8.0) + Vector3(0, 3, 0), 1.0, 0.42, 0.03, Color(1.0, 0.82, 0.42, 1.0), 1.6, 3.0)
	arena.shout = {"by": p, "text": "Đoạt được " + g[0], "tint": Color(1.0, 0.82, 0.46), "t": 0.0}
	if p == arena.me:
		arena.hint.emit("%s, hồi máu, tăng tu vi, thêm 10 linh thạch" % g[1])
	_unloot()


func _unloot() -> void:
	if loot.is_empty():
		return
	for k: String in ["beam", "dome", "gem"]:
		if loot[k] != null:
			loot[k].queue_free()
	for x: TruTran in loot["posts"]:
		arena.targets.erase(x)
		x.sink()
	loot = {}


## Bày hết ra một lượt cho lúc hâm nóng.
func warm(at: Vector3) -> void:
	on = true
	t = 200.0
	loot = {"at": at, "wait": 0.0, "posts": [], "beam": _put(s.dao.g["cot"], _gold), "dome": null, "gem": null, "gift": 0}
	(loot["beam"] as Node3D).position = at
	_descend()
	r = 40.0
	_sword.visible = true
	_beam.visible = true
	spot = at + Vector3(3, 0, 0)
	bond = 4.9
	_draw_wall()
	_draw_sword(0.1)
	_orb.visible = true
	_glow.visible = true
	pearl = at - Vector3(3, 0, 0)
	sip = 2.0
	_draw_orb()


## Việc cho bot: tới chỗ dị bảo gần đó, hoặc sang Kiếm Trủng lấy phi kiếm nếu là người có ý ấy.
func lure(b: Bot, far: float) -> Vector3:
	if not on:
		return Vector3.INF
	if not loot.is_empty() and loot["wait"] <= 0.0 and far > 9.0:
		var at: Vector3 = loot["at"]
		if at.distance_to(b.global_position) < 48.0:
			for x: TruTran in loot["posts"]:
				if x.alive():
					return x.global_position
			return at
	var out := arena.lt.lure(b)
	if out != Vector3.INF and far > 7.0:
		return out
	var deep := arena.tg.lure(b, far)
	if deep == Vector3.INF:
		deep = arena.dong.lure(b, far)
	if deep != Vector3.INF:
		return deep
	var hoard := arena.bt.lure(b, far)
	if hoard != Vector3.INF:
		return hoard
	var prey := arena.bay.lure(b, far)
	if prey != Vector3.INF:
		return prey
	var herb := arena.ld.lure(b, far)
	if herb != Vector3.INF:
		return herb
	if b.quest and lord == null and far > 12.0 and room(spot) > 25.0:
		return spot
	if b.thirst and fiend == null and far > 12.0 and room(pearl) > 25.0:
		return pearl
	return Vector3.INF


## Những chỗ cần đánh dấu trên màn hình: [vị trí, tên, màu].
func marks() -> Array:
	var o := []
	if not on:
		return o
	if arena.dong.guest != null:
		return arena.dong.marks()
	if arena.tg.guest != null:             # ở tiểu thế giới thì chuyện bên ngoài không liên quan
		return arena.tg.marks()
	if lord == null and not outside(spot):
		o.append([spot + Vector3(0, 5.4, 0), "Phi Kiếm", Color(0.66, 0.88, 1.0)])
	if fiend == null and not outside(pearl):
		o.append([pearl + Vector3(0, 4.6, 0), "Huyết Phách Châu", Color(1.0, 0.45, 0.38)])
	if not loot.is_empty():
		o.append([(loot["at"] as Vector3) + Vector3(0, 3.6, 0), "Dị bảo" if loot["wait"] <= 0.0 else "Dị bảo  %d" % ceili(loot["wait"]), Color(1.0, 0.82, 0.46)])
	if arena.me.storm:
		o.append([safe() + Vector3(0, 2.0, 0), "Vùng an toàn", Color(0.62, 1.0, 0.76)])
	return o + arena.dong.marks() + arena.tg.marks() + arena.ky.marks() + arena.bt.marks() + arena.ld.marks() + arena.lt.marks()
