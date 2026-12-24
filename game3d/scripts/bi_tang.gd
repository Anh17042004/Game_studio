class_name BiTang
extends Node3D
## Bí Tàng trước Tiên cung: rương báu trong kết giới, Hắc Diệm Hổ canh ở sân dưới. Hạ hổ thì kết giới tan, ai đứng cạnh rương trước thì được.

const DEN := Vector2(0, -122)
const REST_T := 2.0                        # đứng cạnh rương bấy nhiêu giây thì mở
const MIGHT := 1.18                        # Hổ Phách Lệnh: đòn mạnh thêm bấy nhiêu

var arena: Arena
var s: Spells
var on := false                            # trong trận
var here := false                          # có mặt (bãi tập và đấu bot), đấu với bạn thì không
var beast := YeuThu.new()
var opened := false
var turn := 0.0
var spot := Vector3.ZERO
var _lid := Node3D.new()
var _dome: MeshInstance3D
var _beam: MeshInstance3D
var _wait := 0.0
var _free := 0.0                           # kết giới tan tới đâu
var _near := false


func setup(sp: Spells) -> void:
	s = sp
	arena = sp.arena
	spot = Vector3(0, arena.height(0, -145.6), -145.6)
	var W := TienCanh.WHITE
	var box := Node3D.new()
	add_child(box)
	box.position = spot
	var k := TienCanh.Khoi.new()
	k.box(Transform3D(Basis.IDENTITY, Vector3(0, 0.12, 0)), Vector3(2.9, 0.24, 1.9), W)
	k.box(Transform3D(Basis.IDENTITY, Vector3(0, 0.66, 0)), Vector3(1.9, 0.86, 1.05), TienCanh.RED)
	for x: float in [-0.88, -0.32, 0.32, 0.88]:
		k.box(Transform3D(Basis.IDENTITY, Vector3(x, 0.66, 0)), Vector3(0.13, 0.90, 1.11), TienCanh.GOLD)
	for y: float in [0.29, 1.05]:
		k.box(Transform3D(Basis.IDENTITY, Vector3(0, y, 0)), Vector3(1.98, 0.10, 1.12), TienCanh.GOLD)
	k.box(Transform3D(Basis.IDENTITY, Vector3(0, 0.92, 0.56)), Vector3(0.36, 0.42, 0.10), TienCanh.GOLD)
	_mesh(k, box)
	k = TienCanh.Khoi.new()
	var lie := Basis(Vector3.BACK, PI / 2.0)
	k.cyl(Transform3D(lie, Vector3(0.95, 0, 0.525)), 0.52, 0.52, 1.9, 14, TienCanh.RED)
	for x: float in [-0.80, -0.24, 0.40, 0.96]:
		k.cyl(Transform3D(lie, Vector3(x, 0, 0.525)), 0.56, 0.56, 0.14, 14, TienCanh.GOLD)
	_lid.position = Vector3(0, 1.06, -0.525)
	_mesh(k, _lid)
	box.add_child(_lid)
	var ball := SphereMesh.new()
	ball.radius = 2.2
	ball.height = 4.4
	ball.radial_segments = 36
	ball.rings = 18
	_dome = _put(ball, sp.than._mat("ket_gioi", {"tint": Color(1.0, 0.56, 0.24), "solid": 0.0}))
	_dome.position = spot + Vector3(0, 0.7, 0)
	_beam = _put(sp.dao.g["cot"], sp.than._mat("cot", {"tint": Color(1.0, 0.66, 0.26) * 0.5, "speed": -0.6, "low": 0.3}))
	_beam.position = spot
	_beam.scale = Vector3(1.5, 16.0, 1.5)
	add_child(beast)
	beast.setup(sp, sp.ground(Vector3(DEN.x, 0, DEN.y)))
	_reset()


func _mesh(k: TienCanh.Khoi, to: Node3D) -> void:
	var x := MeshInstance3D.new()
	x.mesh = k.mesh()
	x.material_override = arena.tien._cung
	x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	x.visibility_range_end = 120.0
	to.add_child(x)


func _put(m: Mesh, mat: Material) -> MeshInstance3D:
	var x := MeshInstance3D.new()
	x.mesh = m
	x.material_override = mat
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	x.visibility_range_end = 170.0
	add_child(x)
	return x


func _reset() -> void:
	opened = false
	turn = 0.0
	_free = 0.0
	_wait = 0.0
	_lid.rotation.x = 0.0
	_dome.visible = true
	_dome.scale = Vector3.ONE
	_beam.visible = false
	beast.sleep()


## Bật tắt cùng bãi tập và trận. Đấu với bạn thì cả hai máy đều không có hổ để khỏi lệch nhau.
func stage(have: bool, fight: bool) -> void:
	on = fight
	here = have
	visible = have
	arena.targets.erase(beast)
	if have:
		_reset()
		arena.targets.append(beast)
	else:
		beast.leave()
	if not fight:
		arena.me.fierce = false


func _physics_process(dt: float) -> void:
	if not here or arena.me == null:
		return
	if beast.alive():
		return
	if _free < 1.0:
		if _free == 0.0:
			_slain()
		_free = minf(_free + dt * 0.9, 1.0)
		_dome.scale = Vector3.ONE * (1.0 + 0.5 * _free)
		_dome.visible = _free < 1.0
		return
	if opened:
		_lid.rotation.x = lerpf(_lid.rotation.x, -1.7, 1.0 - exp(-5.0 * dt))
		if not on:                         # bãi tập: lát sau hổ sống lại để tập tiếp
			_wait += dt
			if _wait > 12.0:
				_reset()
		return
	var one: Player = null
	for p: Node3D in arena.targets + ([] if arena.targets.has(arena.me) else [arena.me]):
		if p is Player and (p as Player).alive() and not (p as Player).flying and p.global_position.distance_to(spot) < 3.0:
			one = p
			break
	turn = move_toward(turn, REST_T if one != null else 0.0, dt * (1.0 if one != null else 2.0))
	if one == arena.me and not _near:
		arena.hint.emit("Đang mở Bí Tàng, đứng yên cạnh rương")
	_near = one == arena.me
	if turn >= REST_T:
		_open(one)


func _slain() -> void:
	_beam.visible = true
	arena.sound("chuong", spot, 0.8)
	arena._ring(spot + Vector3(0, 0.6, 0), Vector3.UP, 14.0, 0.8)
	arena.hint.emit("Hắc Diệm Hổ đã gục, kết giới Bí Tàng tan vỡ")
	var p := beast.foe
	if p != null and is_instance_valid(p) and on:
		arena.shout = {"by": p, "text": "Hạ được " + YeuThu.TITLE, "tint": Color(1.0, 0.66, 0.30), "t": 0.0}


func _open(p: Player) -> void:
	opened = true
	_wait = 0.0
	_beam.visible = false
	arena.sound("ngoc", spot, 0.7)
	arena.sound("chuong", spot, 1.3)
	for i in 40:
		var a := randf() * TAU
		s.bit(4, spot + Vector3(0, 1.2, 0), Vector3(sin(a) * randf_range(1, 5), randf_range(4, 11), cos(a) * randf_range(1, 5)), 1.4, 0.40, 0.03, Color(1.0, 0.80, 0.36, 1.0), 1.0, 5.0)
	if not on:
		arena.hint.emit("Trong trận, Bí Tàng cho Hổ Phách Lệnh và 25 linh thạch")
		return
	p.fierce = true
	p.stones += 25
	p.guard(maxf(p.shield, 60.0), 30.0)
	arena.shout = {"by": p, "text": "Đoạt được Hổ Phách Lệnh", "tint": Color(1.0, 0.74, 0.34), "t": 0.0}
	if p == arena.me:
		arena.hint.emit("Hổ Phách Lệnh: mọi đòn mạnh thêm 18% tới hết trận, thêm 25 linh thạch")


## Bot gan dạ thì lên săn hổ rồi mở rương.
func lure(b: Bot, far: float) -> Vector3:
	if not on or opened or b.realm == 0 or arena.su.room(spot) < 22.0:      # Luyện Khí chưa ngự kiếm được, chưa lên nổi Tiên Sơn
		return Vector3.INF
	if not beast.alive():
		return spot + Vector3(0, 0, 1.6) if b.global_position.distance_to(spot) < 50.0 or b.hunter else Vector3.INF
	return beast.home + Vector3(0, 0, 9.0) if b.hunter and far > 8.0 and b.hp > b.top * 0.4 else Vector3.INF


func marks() -> Array:
	if not on or opened or arena.su.outside(spot):
		return []
	return [[spot + Vector3(0, 5.0, 0), "Bí Tàng", Color(1.0, 0.72, 0.36)]]
