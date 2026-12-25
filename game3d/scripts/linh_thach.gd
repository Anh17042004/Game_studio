class_name LinhThach
extends Node3D
## Linh thạch mọc rải rác trong bí cảnh và Cổng Truyền Tống mở ra giữa trận để mang chúng về Động Phủ.

const FIELD := 34                          # chùm mọc sẵn, còn lại dành cho linh thạch rơi ra khi có người gục
const MOST := 90
const OPEN := [[540.0, 70.0], [780.0, 60.0], [980.0, 45.0]]      # cổng mở lúc nào, trong bao lâu
const HERALD := 7.0                        # chân trận hiện ra trước khi cổng mở
const CROSS := 6.0                         # đứng trong cổng bấy nhiêu giây thì đi được
const NEAR := 3.4

signal left_(p: Player)                    # có người đã đi qua cổng

var arena: Arena
var s: Spells
var on := false
var t := 0.0
var rocks: Array[Dictionary] = []          # {at, worth, size, live, fly}
var gate := Vector3.INF                    # cổng đang ở đâu, INF là chưa có
var life := 0.0                            # còn mở bao lâu
var warn := 0.0
var going := {}                            # ai -> đã đứng được mấy giây
var _done := 0
var _mm: MultiMesh
var _bank: MultiMeshInstance3D
var _ring: Node3D
var _disc: MeshInstance3D
var _dm: ShaderMaterial
var _pad: MeshInstance3D
var _beam: MeshInstance3D
var _rise := 0.0
var _said := -1
var _g := RandomNumberGenerator.new()


func setup(sp: Spells) -> void:
	s = sp
	arena = sp.arena
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.use_colors = true                  # khối có màu đỉnh thì bộ vẽ Compatibility đòi màu từng bản sao
	_mm.mesh = _cluster()
	_mm.instance_count = MOST
	for i in MOST:
		_mm.set_instance_color(i, Color.WHITE)
	_bank = MultiMeshInstance3D.new()
	_bank.multimesh = _mm
	_bank.material_override = sp.than._mat("linh_thach", {})
	_bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bank.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 300))
	_bank.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_bank)
	# cổng: vòng đá vỡ thành mười hai khúc khắc chữ, giữa là màn nước xoáy
	_ring = Node3D.new()
	add_child(_ring)
	var k := TienCanh.Khoi.new()
	for i in 12:
		var a := TAU * i / 12.0
		var big: float = 1.25 if i % 3 == 0 else 1.0
		var rows := []
		for e: Array in [[-0.225, 0.90], [-0.19, 1.0], [0.19, 1.0], [0.225, 0.90]]:
			var o := Vector3(sin(a + e[0]), cos(a + e[0]), 0)
			var h: float = 0.62 * big * e[1]
			var w: float = 0.50 * e[1]
			var row := []
			# tám góc: mặt trước, mặt sau đều vát mép
			for c: Array in [[h, w * 0.7], [h * 0.8, w], [-h * 0.55, w], [-h * 0.72, w * 0.7], [-h * 0.72, -w * 0.7], [-h * 0.55, -w], [h * 0.8, -w], [h, -w * 0.7]]:
				row.append(o * (3.6 + float(c[0])) + Vector3(0, 0, c[1]))
			rows.append(row)
		var mid := Vector3(sin(a), cos(a), 0) * 3.6
		for r in 3:
			for c in 8:
				var d := (c + 1) % 8
				var q: Array = [rows[r][c], rows[r][d], rows[r + 1][d], rows[r + 1][c]]
				var nor: Vector3 = (q[1] - q[0]).cross(q[3] - q[0]).normalized()
				var core: Vector3 = (q[0] + q[1] + q[2] + q[3]) * 0.25 - mid
				k.quad(q[0], q[1], q[2], q[3], nor * (1.0 if nor.dot(core) > 0.0 else -1.0), Color(0.95 if c in [1, 5] else 0.6, 1.0 if c in [1, 5] else 0.0, 0.5, 1), 1.0, 1.0)
		for r in [0, 3]:
			var out := Vector3(cos(a), -sin(a), 0) * (-1.0 if r == 0 else 1.0)
			for c in [0, 2, 4]:
				k.quad(rows[r][0], rows[r][c + 1], rows[r][c + 2], rows[r][mini(c + 3, 7)], out, Color(0.5, 0, 0.5, 1), 1.0, 1.0)
	var stone := _put(k.mesh(), arena.tien._mat("kiem_co", {"dark": Color(0.12, 0.15, 0.18), "light": Color(0.36, 0.41, 0.43), "runes": 1.3, "moss": 0.15, "shine": 0.2, "floor_y": -99.0}), _ring)
	stone.position.y = 4.0
	_dm = sp.than._mat("cong_truyen", {})
	var d := QuadMesh.new()
	d.size = Vector2(6.8, 6.8)
	_disc = _put(d, _dm, _ring)
	_disc.position.y = 4.0
	var base := CylinderMesh.new()
	base.top_radius = NEAR
	base.bottom_radius = NEAR + 0.5
	base.height = 0.3
	base.radial_segments = 12
	_put(base, arena.tien._mat("kiem_co", {"dark": Color(0.05, 0.07, 0.09), "light": Color(0.15, 0.19, 0.21), "runes": 0.0, "moss": 0.0, "shine": 0.3, "floor_y": -99.0}), _ring)
	_pad = sp._patch(Vector3.ZERO, NEAR + 1.6, sp.than._mat("linh_vong", {"well": 1.0}), 1.0, 0.09)
	sp._live.pop_back()
	_pad.set_instance_shader_parameter("tint", Vector3(0.30, 0.95, 0.80))
	_beam = _put(sp.dao.g["cot"], sp.than._mat("cot", {"tint": Color(0.40, 1.0, 0.82), "speed": -0.7, "low": 0.35}))
	close()


func _put(m: Mesh, mat: Material, to: Node3D = self) -> MeshInstance3D:
	var x := MeshInstance3D.new()
	x.mesh = m
	x.material_override = mat
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	to.add_child(x)
	return x


## Chùm tinh thể: sáu mũi sáu cạnh chụm gốc.
func _cluster() -> ArrayMesh:
	var k := TienCanh.Khoi.new()
	for e: Array in [[0.0, 0.06, 1.25, 0.15], [0.4, 0.42, 0.85, 0.11], [1.7, 0.62, 0.62, 0.09], [2.7, 0.38, 0.95, 0.12], [4.0, 0.55, 0.70, 0.10], [5.2, 0.80, 0.48, 0.08]]:
		var b := Basis(Vector3.UP, e[0]) * Basis(Vector3.RIGHT, e[1])
		for f in 6:
			var a0 := TAU * f / 6.0
			var a1 := TAU * (f + 1) / 6.0
			var p0 := Vector3(sin(a0), 0, cos(a0)) * float(e[3])
			var p1 := Vector3(sin(a1), 0, cos(a1)) * float(e[3])
			var up := Vector3(0, float(e[2]) * 0.74, 0)
			var tip := Vector3(0, e[2], 0)
			var n := (b * (p0 + p1)).normalized()
			var c := Color(0.35 + 0.65 * fposmod(f * 0.37 + float(e[0]), 1.0), 0, 0)
			k.quad(b * (p0 * 0.8), b * (p1 * 0.8), b * (p1 + up), b * (p0 + up), n, c, 1.0, 1.0)
			k.quad(b * (p0 + up), b * (p1 + up), b * tip, b * tip, (n + b * Vector3(0, 0.5, 0)).normalized(), Color(minf(c.r + 0.25, 1.0), 1, 0), 1.0, 1.0)
	return k.mesh()


# ---------- vào trận, ra trận ----------

func open(who: Array) -> void:
	close()
	on = true
	t = 0.0
	_done = 0
	for p: Player in who:
		p.stones = 0
	_g.randomize()
	for i in FIELD:
		var at := _spot(i)
		if at != Vector3.INF:
			rocks.append({"at": at, "worth": 2 if i < 20 else 4, "size": 0.0, "live": true, "fly": Vector3.ZERO, "yaw": _g.randf() * TAU})
	_bank.visible = true
	_draw()


func close() -> void:
	on = false
	rocks.clear()
	going.clear()
	gate = Vector3.INF
	life = 0.0
	warn = 0.0
	_rise = 0.0
	_bank.visible = false
	_ring.visible = false
	_pad.visible = false
	_beam.visible = false


## 20 chùm trong bí cảnh chính, 5 ở Kiếm Trủng, 5 ở Huyết Trì, 4 trên Tiên Sơn.
func _spot(i: int) -> Vector3:
	var space := get_world_3d().direct_space_state
	for n in 20:
		var a := _g.randf() * TAU
		var r := sqrt(_g.randf_range(0.02, 1.0))
		var q := Vector2(sin(a), cos(a)) * r * 68.0
		if i >= 30:
			q = Vector2(0, -147) + Vector2(sin(a), cos(a)) * r * 32.0
		elif i >= 25:
			q = HuyetTri.C + Vector2(sin(a), cos(a)) * (24.0 + 9.0 * r)
		elif i >= 20:
			q = KiemTrung.C + Vector2(sin(a), cos(a)) * (14.0 + 18.0 * r)
		elif q.length() < Arena.PLAZA:
			continue
		var p := s.ground(Vector3(q.x, 0, q.y))
		if p.y < 0.0 and i >= 20 or absf(arena.height(q.x + 1.0, q.y) - p.y) > 0.9 or rocks.any(func(o: Dictionary) -> bool: return (o["at"] as Vector3).distance_to(p) < 5.0):
			continue
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 9, 0), p + Vector3(0, 0.6, 0), 1)).is_empty():
			return p
	return Vector3.INF


func _physics_process(dt: float) -> void:
	if not on or not arena.live:
		return
	t += dt * BiCanh.rush
	var alive: Array = arena.targets.filter(func(p: Node3D) -> bool: return p is Player and (p as Player).alive())
	for o in rocks:
		if not o["live"]:
			continue
		o["size"] = minf(o["size"] + dt * 2.0, 1.0)
		if (o["fly"] as Vector3) != Vector3.ZERO:      # vừa văng ra: bay một đoạn rồi nằm yên
			o["at"] += (o["fly"] as Vector3) * dt
			o["fly"] += Vector3(0, -16.0 * dt, 0)
			var floor_ := arena.height(o["at"].x, o["at"].z)
			if o["at"].y <= floor_ and o["fly"].y < 0.0:
				o["at"].y = floor_
				o["fly"] = Vector3.ZERO
			continue
		for p: Player in alive:
			var way: Vector3 = p.global_position + Vector3(0, 0.6, 0) - o["at"]
			var far := way.length()
			if far < 1.5:
				_take(p, o)
				break
			if far < 3.0:
				o["at"] += way / far * dt * 8.0
	rocks = rocks.filter(func(o: Dictionary) -> bool: return o["live"])
	_gate(dt, alive)


func _take(p: Player, o: Dictionary) -> void:
	o["live"] = false
	p.stones += o["worth"]
	for i in 7:
		s.bit(4, (o["at"] as Vector3) + Vector3(0, 0.5, 0), s._ball(3.0) + Vector3(0, 2.5, 0), 0.6, 0.22, 0.03, Color(0.45, 1.0, 0.86, 1.0), 1.0)
	if p == arena.me:
		arena.sound("ngoc", p.aim(), 1.5)


## Gục thì linh thạch văng ra đất, người khác nhặt được.
func spill(p: Player) -> void:
	if not on or p.stones <= 0:
		return
	var n := p.stones if p != arena.me else ceili(p.stones * 0.7)
	p.stones = 0 if p != arena.me else p.stones
	while n > 0 and rocks.size() < MOST:
		var w := mini(n, 5)
		n -= w
		var a := _g.randf() * TAU
		rocks.append({"at": p.global_position + Vector3(0, 0.6, 0), "worth": w, "size": 0.7, "live": true, "fly": Vector3(sin(a) * 2.6, 5.5 + _g.randf() * 2.0, cos(a) * 2.6), "yaw": a})


# ---------- Cổng Truyền Tống ----------

func _gate(dt: float, alive: Array) -> void:
	if gate == Vector3.INF:
		if _done < OPEN.size() and t > OPEN[_done][0] - HERALD:
			for n in 12:                       # tránh ổ báo, kẻo đứng mở lối cứ bị cắn đứt đoạn
				gate = arena.su.clear_spot(3.0)
				if gate != Vector3.INF and not arena.bay.beasts.any(func(b: YeuThu) -> bool: return b.alive() and b.home.distance_to(gate) < b.yard + 6.0):
					break
			if gate == Vector3.INF:
				return
			warn = HERALD
			life = OPEN[_done][1]
			_done += 1
			_rise = 0.0
			going.clear()
			_said = -1
			arena.sound("chuong", arena.me.aim(), 0.9)
			arena.shout = {"by": arena.me, "text": "Cổng Truyền Tống sắp mở", "tint": Color(0.52, 1.0, 0.84), "t": 0.0}
			arena.hint.emit("Đứng trong cổng %d giây để mang hết linh thạch rời bí cảnh" % int(CROSS))
		return
	if warn > 0.0:
		warn -= dt
		if warn <= 0.0:
			arena.sound("giang", gate)
			arena._quake(gate, 0.6)
			arena._ring(gate + Vector3(0, 0.4, 0), Vector3.UP, 14.0, 0.7)
			s._dust(gate, 3.0, 14)
		return
	_rise = minf(_rise + dt * 0.9, 1.0)
	life -= dt
	if life <= 0.0:
		arena.hint.emit("Cổng Truyền Tống đã khép")
		gate = Vector3.INF
		going.clear()
		return
	for p: Player in alive:
		var in_ := Vector2(p.global_position.x - gate.x, p.global_position.z - gate.z).length() < NEAR and absf(p.global_position.y - gate.y) < 2.5
		if not in_ or p.flying or p.clash or not p.kiep.is_empty() or p.long != null:
			if going.has(p):
				going.erase(p)
			continue
		if p._calm < 0.4:                  # bị đánh trúng thì phải bắt đầu lại
			if going.get(p, 0.0) > 0.5 and p == arena.me:
				arena.hint.emit("Bị đánh trúng, trận pháp đứt đoạn")
			going[p] = 0.0
			continue
		going[p] = going.get(p, 0.0) + dt
		if randf() < dt * 14.0:
			var x := randf() * TAU
			s.bit(4, p.global_position + Vector3(sin(x) * 1.2, 0.2, cos(x) * 1.2), Vector3(-sin(x), 4.0, -cos(x)), 0.8, 0.26, 0.03, Color(0.45, 1.0, 0.84, 1.0), 0.0)
		if p == arena.me:
			var n := int(going[p])
			if n != _said:
				_said = n
				arena.hint.emit("Đang mở lối về Động Phủ  %d/%d" % [n, int(CROSS)])
				arena.sound("ngoc", p.aim(), 0.7 + 0.08 * n)
		if going[p] >= CROSS:
			_cross(p)
			return


func _cross(p: Player) -> void:
	going.erase(p)
	arena.sound("rut_kiem", p.aim(), 0.8)
	arena.sound("chuong", p.aim(), 1.3)
	arena._ring(p.global_position + Vector3(0, 0.5, 0), Vector3.UP, 12.0, 0.6, true)
	for i in 40:
		var x := randf() * TAU
		s.bit(4, p.global_position + Vector3(sin(x) * 0.7, randf() * 2.0, cos(x) * 0.7), Vector3(sin(x) * 1.5, randf_range(5, 14), cos(x) * 1.5), 1.1, 0.34, 0.03, Color(0.50, 1.0, 0.86, 1.0), 1.0)
	left_.emit(p)


## Chùm linh thạch gần nhất, cho Linh Nhãn và cho bot.
func nearest(from: Vector3, reach: float) -> Vector3:
	var best := reach
	var at := Vector3.INF
	for o in rocks:
		var d: float = (o["at"] as Vector3).distance_to(from)
		if o["live"] and d < best and arena.su.room(o["at"]) > 4.0:
			best = d
			at = o["at"]
	return at


## Bot bị thương nặng hoặc ôm nhiều linh thạch thì tìm đường ra cổng.
func lure(b: Bot) -> Vector3:
	if on and gate != Vector3.INF and warn <= 0.0 and life > 7.0 and (b.hp < b.top * 0.45 or b.stones > 22) and b.global_position.distance_to(gate) < 90.0:
		return gate
	return Vector3.INF


func marks() -> Array:
	var o := []
	if not on:
		return o
	if gate != Vector3.INF:
		o.append([gate + Vector3(0, 8.6, 0), "Cổng Truyền Tống  %d" % ceili(warn if warn > 0.0 else life), Color(0.52, 1.0, 0.84)])
	if arena.home != null and arena.home.owned.has(&"nhan"):
		var n := nearest(arena.me.global_position, 60.0)
		if n != Vector3.INF:
			o.append([n + Vector3(0, 1.4, 0), "Linh thạch", Color(0.62, 0.94, 0.90)])
	return o


func _process(_dt: float) -> void:
	if on:
		_draw()


func _draw() -> void:
	var now := Time.get_ticks_msec() * 0.001
	var n := 0
	for o in rocks:
		var k: float = o["size"] * (0.62 + 0.10 * o["worth"])
		var at: Vector3 = o["at"]
		_mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, o["yaw"]) * Basis.from_scale(Vector3.ONE * maxf(k, 0.01)), at - Vector3(0, 0.06, 0)))
		_mm.set_instance_custom_data(n, Color(fposmod(float(o["yaw"]), 1.0), 0, 0, 0))
		n += 1
	_mm.visible_instance_count = n
	var open_ := gate != Vector3.INF
	_pad.visible = open_
	_beam.visible = open_
	_ring.visible = open_ and warn <= 0.0
	if not open_:
		return
	_pad.position = gate + Vector3(0, 0.36 if warn <= 0.0 else 0.10, 0)
	var last := smoothstep(0.0, 2.0, life)
	_beam.transform = Transform3D(Basis.from_scale(Vector3(2.4, 46.0, 2.4)), gate)
	_beam.set_instance_shader_parameter("fade", (0.24 if warn <= 0.0 else 0.42) * last)
	var up := 1.0 - pow(1.0 - _rise, 3.0)
	_ring.position = gate + Vector3(0, -8.0 * (1.0 - up) - 6.0 * (1.0 - last), 0)
	_ring.rotation.y = atan2(-gate.x, -gate.z) + 0.10 * sin(now * 0.5)
	(_ring.get_child(0) as Node3D).rotation.z = now * 0.16
	_dm.set_shader_parameter("open", smoothstep(0.75, 1.0, _rise) * last)


func warm(at: Vector3) -> void:
	on = true
	gate = at
	warn = 0.0
	life = 20.0
	_rise = 1.0
	_bank.visible = true
	rocks.append({"at": at + Vector3(2, 0, 0), "worth": 4, "size": 1.0, "live": true, "fly": Vector3.ZERO, "yaw": 0.4})
	_draw()
