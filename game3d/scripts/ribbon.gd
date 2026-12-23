class_name Ribbon
extends MeshInstance3D
## Dải sáng kéo theo sau vật bay nhanh.

var width := 0.5
var keep := 0.45
var tint := Color(0.45, 0.72, 1.0)
var emitting := false
var _pts: Array = []       # [vị trí, hướng ngang, tuổi]
var _im := ImmediateMesh.new()


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh = _im
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.disable_fog = true
	material_override = m
	custom_aabb = AABB(Vector3(-150, -30, -150), Vector3(300, 120, 300))
	global_transform = Transform3D()


func add(at: Vector3, side: Vector3) -> void:
	if _pts.is_empty() or (_pts[-1][0] as Vector3).distance_to(at) > 0.12:
		_pts.append([at, side, 0.0])


func _process(dt: float) -> void:
	for p: Array in _pts:
		p[2] += dt / keep
	while not _pts.is_empty() and _pts[0][2] >= 1.0:
		_pts.pop_front()
	_im.clear_surfaces()
	if _pts.size() < 2:
		return
	# mỗi bên một dải: sáng ở giữa, tan dần ra mép và về đuôi
	for side: float in [-1.0, 1.0]:
		_im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for p: Array in _pts:
			var a: float = 1.0 - p[2]
			_im.surface_set_color(Color(tint.lerp(Color.WHITE, a * 0.35), a * a * 0.75))
			_im.surface_add_vertex(p[0])
			_im.surface_set_color(Color(tint, 0.0))
			_im.surface_add_vertex(p[0] + p[1] * side * width * 0.5 * (0.25 + 0.75 * a))
		_im.surface_end()
