class_name TruTran
extends StaticBody3D
## Trụ trận giữ kết giới quanh dị bảo: đánh vỡ được như một mục tiêu.

var hp := 0.0
var arena: Arena
var _gem: MeshInstance3D
var _col: MeshInstance3D
var _shake := 0.0


func setup(a: Arena) -> void:
	arena = a
	collision_mask = 0
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var c := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 2.4
	c.shape = cap
	c.position.y = 1.2
	add_child(c)
	var k := TienCanh.Khoi.new()
	var W := TienCanh.WHITE
	k.box(Transform3D(Basis.IDENTITY, Vector3(0, 0.10, 0)), Vector3(1.0, 0.5, 1.0), W)
	k.cyl(Transform3D(Basis.IDENTITY, Vector3(0, 0.3, 0)), 0.30, 0.24, 1.7, 8, W * Color(0.86, 0.88, 0.94, 1.0))
	k.box(Transform3D(Basis.IDENTITY, Vector3(0, 2.04, 0)), Vector3(0.74, 0.16, 0.74), W)
	_col = MeshInstance3D.new()
	_col.mesh = k.mesh()
	_col.material_override = a.tien._cung
	add_child(_col)
	var s := SphereMesh.new()
	s.radius = 0.24
	s.height = 0.62
	s.radial_segments = 6
	s.rings = 2
	_gem = MeshInstance3D.new()
	_gem.mesh = s
	_gem.material_override = a.spells.than._mat("ket_gioi", {"tint": Color(1.0, 0.70, 0.30), "solid": 1.0})
	_gem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_gem)
	sink()


func raise(at: Vector3, yaw: float) -> void:
	hp = 60.0
	collision_layer = 4
	visible = true
	position = at
	rotation.y = yaw
	_col.rotation = Vector3.ZERO
	_col.position = Vector3.ZERO


func sink() -> void:
	hp = 0.0
	collision_layer = 0
	visible = false


func aim() -> Vector3:
	return global_position + Vector3(0, 1.25, 0)


func alive() -> bool:
	return hp > 0.0


func hurt(dmg: float, dir: Vector3, _by: Node3D = null, _pierce := 0.0) -> bool:
	if hp <= 0.0:
		return false
	hp -= dmg
	_shake = 1.0
	arena._dot(aim(), dir * 3.0 + Vector3(0, 2, 0), 0.5, 0.2, Color(1.0, 0.8, 0.45, 0.9), 2.0)
	if hp <= 0.0:
		collision_layer = 0
		arena.puff(global_position, 14)
		arena.sound("strike", aim(), 0.7)
	return true


func _process(dt: float) -> void:
	if not visible:
		return
	_shake = maxf(_shake - dt * 4.0, 0.0)
	var now := Time.get_ticks_msec() * 0.001
	_gem.visible = alive()
	_gem.position = Vector3(0, 2.62 + 0.06 * sin(now * 2.2), 0)
	_gem.rotation.y = now
	if alive():
		_col.rotation.z = sin(now * 46.0) * 0.05 * _shake
	else:                                  # gãy đổ rồi chìm xuống đất
		_col.rotation.x = move_toward(_col.rotation.x, 1.35, dt * 3.0)
		_col.position.y = move_toward(_col.position.y, -1.2, dt * 0.35)
