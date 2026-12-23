class_name Dummy
extends StaticBody3D
## Hình nhân gỗ để tập đánh: rung lắc khi trúng, tự hồi máu.

var hp := 150.0
var _tilt := Vector3.ZERO
var _vel := Vector3.ZERO
var _rest := 0.0
var pivot := MeshInstance3D.new()
var _parts := {}
var bar := Label3D.new()


func setup(wood: Material, straw: Material) -> void:
	collision_layer = 4
	collision_mask = 0
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var c := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.9
	c.shape = cap
	c.position.y = 0.95
	add_child(c)
	add_child(pivot)
	_cyl(wood, 0.09, 0.11, 1.75, Vector3(0, 0.87, 0), Vector3.ZERO)
	_cyl(straw, 0.17, 0.21, 0.62, Vector3(0, 1.12, 0), Vector3.ZERO)
	_cyl(straw, 0.12, 0.13, 0.24, Vector3(0, 1.66, 0), Vector3.ZERO)
	_cyl(wood, 0.045, 0.05, 1.15, Vector3(0, 1.32, 0), Vector3(0, 0, PI / 2))
	for y: float in [0.90, 1.12, 1.34]:
		_cyl(wood, 0.215, 0.215, 0.035, Vector3(0, y, 0), Vector3.ZERO)
	var mesh := ArrayMesh.new()
	for m: Material in _parts:
		(_parts[m] as SurfaceTool).commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, m)
	pivot.mesh = mesh
	_parts.clear()
	bar.position.y = 2.15
	bar.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bar.font = preload("res://fonts/BeVietnamPro-SemiBold.ttf")
	bar.font_size = 40
	bar.pixel_size = 0.004
	bar.outline_size = 10
	bar.modulate = Color(0.93, 0.90, 0.82)
	add_child(bar)
	_show()


func _cyl(m: Material, top: float, bottom: float, h: float, at: Vector3, rot: Vector3) -> void:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.radial_segments = 14
	c.rings = 1
	if not _parts.has(m):
		_parts[m] = SurfaceTool.new()
		(_parts[m] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
	(_parts[m] as SurfaceTool).append_from(c, 0, Transform3D(Basis.from_euler(rot), at))


func aim() -> Vector3:
	return global_position + Vector3(0, 1.15, 0)


func alive() -> bool:
	return true


func hurt(dmg: float, dir: Vector3, _by: Node3D = null, _pierce := 0.0) -> bool:
	hp = maxf(hp - dmg, 0.0)
	_rest = 0.0
	_vel += Vector3(dir.z, 0, -dir.x) * clampf(dmg * 0.22, 2.0, 9.0)
	_show()
	return true


func _show() -> void:
	bar.text = "%d / 150" % roundi(hp)


func _process(dt: float) -> void:
	_rest += dt
	if _rest > 2.5 and hp < 150.0:
		hp = minf(hp + 90.0 * dt, 150.0)
		_show()
	if _tilt.length_squared() + _vel.length_squared() > 0.00001:
		var h := minf(dt, 0.033)
		_vel += (-_tilt * 160.0 - _vel * 7.0) * h
		_tilt = (_tilt + _vel * h).limit_length(0.6)
		pivot.rotation = _tilt
