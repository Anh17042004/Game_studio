class_name Jade
extends Node3D
## Ngọc giản chứa một chiêu: thẻ ngọc lơ lửng, lại gần thì học được.

var id := &"kim"
var _card := MeshInstance3D.new()


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var info: Dictionary = Spells.LIST[id]
	var c: Color = info["color"]
	var b := BoxMesh.new()
	b.size = Vector3(0.26, 0.50, 0.045)
	if info.has("ult"):
		scale = Vector3.ONE * 1.45
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.30, 0.42, 0.34).lerp(c, 0.45)
	m.roughness = 0.16
	m.metallic_specular = 0.7
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 0.22
	m.rim_enabled = true
	m.rim = 0.6
	_card.mesh = b
	_card.material_override = m
	add_child(_card)
	for s: float in [1.0, -1.0]:
		var i := Sprite3D.new()
		i.texture = info["icon"]
		i.pixel_size = 0.0017
		i.position.z = 0.0245 * s
		i.rotation.y = 0.0 if s > 0.0 else PI
		i.modulate = Color(1.0, 0.97, 0.88)
		i.double_sided = false
		_card.add_child(i)
	var l := Label3D.new()
	l.text = info["he"] if not info.has("ult") else info["name"]
	l.font = preload("res://fonts/BeVietnamPro-SemiBold.ttf")
	l.font_size = 40
	l.pixel_size = 0.0028
	l.outline_size = 12
	l.modulate = c
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position.y = 0.46
	l.visibility_range_end = 9.0
	add_child(l)


func _process(_dt: float) -> void:
	var t := Time.get_ticks_msec() * 0.001 + position.z
	_card.position.y = sin(t * 1.6) * 0.05
	_card.rotation.y = t * 0.8
