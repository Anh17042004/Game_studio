class_name Arena
extends Node3D
## Bãi tập: địa hình, núi đá, thông, cỏ, cổng, hình nhân, cùng chiêu và hiệu ứng.

const ENV := "res://assets/env/"
const SIZE := 240.0
const CELL := 2.0
const LIMIT := 74.0

signal hint(t: String)              # dòng nhắc giữa màn hình cho người chơi

var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()
var dummies: Array[Dummy] = []
var targets: Array[Node3D] = []        # ai có thể bị đánh: hình nhân hoặc tu sĩ
var me: Player                         # người chơi
var live := false                      # trận đang diễn ra, bot được ra tay
var sun := DirectionalLight3D.new()
var _dawn: DirectionalLight3D       # ánh sáng từ cổng trời, chỉ bật khi cần
var env := Environment.new()
var grass: Array[MultiMeshInstance3D] = []
var grass_mat: ShaderMaterial
var rig: CameraRig
var spells := Spells.new()
var jades: Array[Jade] = []
var _shots: Array[Dictionary] = []
var _fx: Array[Dictionary] = []
var _dots: MultiMesh
var _p: Array[Dictionary] = []          # hạt: p, v, t, life, size, c
var _sounds := {}
var fine := 2                       # mức đồ họa đang dùng
var _voices: Array[AudioStreamPlayer3D] = []
var _voice := 0
var _palm: Mesh = load("res://assets/hero/palm.res")
var _spirit: Array[ShaderMaterial] = []
var _ring_mat := ShaderMaterial.new()
var _ring_cool: ShaderMaterial


func _ready() -> void:
	rng.seed = 11
	noise.seed = 5
	noise.frequency = 0.018
	noise.fractal_octaves = 4
	_light()
	_terrain()
	_peaks()
	_rocks()
	_pines()
	_grass()
	_gate()
	_props()
	_effects()
	spells.arena = self
	add_child(spells)
	_jades()


func _tex(n: String, k := "diffuse") -> Texture2D:
	return load(ENV + "tex/%s_%s.jpg" % [n, k])


func _pbr(n: String, tile: float, c := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex(n)
	m.albedo_color = c
	m.normal_enabled = true
	m.normal_texture = _tex(n, "nor_gl")
	m.roughness = 0.9
	m.metallic_specular = 0.3
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * tile
	_bumpy.append(m)
	return m


func _light() -> void:
	var we := WorldEnvironment.new()
	var sky := Sky.new()
	var pm := PanoramaSkyMaterial.new()
	pm.panorama = load(ENV + "sky/kloofendal_misty_morning_puresky.hdr")
	sky.sky_material = pm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.0
	env.fog_enabled = true
	env.fog_light_color = Color(0.70, 0.76, 0.82)
	env.fog_light_energy = 0.9
	env.fog_density = 0.0055
	env.fog_sky_affect = 0.35
	env.fog_sun_scatter = 0.25
	env.fog_height = -2.0
	env.fog_height_density = 0.02
	we.environment = env
	add_child(we)
	sun.rotation = Vector3(-0.62, 0.75, 0)
	sun.light_color = Color(1.0, 0.92, 0.80)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 48.0
	sun.directional_shadow_split_1 = 0.22
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.4
	add_child(sun)


func height(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var n := noise.get_noise_2d(x, z)
	var h := (n * 5.0 + 0.6) * smoothstep(17.0, 42.0, r)
	h += smoothstep(58.0, 96.0, r) * (24.0 + noise.get_noise_2d(x * 2.1 + 90.0, z * 2.1) * 26.0)
	return h


func _terrain() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/ground.gdshader")
	_ground_mat = mat
	for k: Array in [["grass", "leafy_grass"], ["dirt", "aerial_grass_rock"], ["rock", "cliff_side"], ["slab", "slab_tiles"]]:
		mat.set_shader_parameter(k[0], _tex(k[1]))
	mat.set_shader_parameter("cols", PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]))
	mat.set_shader_parameter("rock_n", _tex("cliff_side", "nor_gl"))
	mat.set_shader_parameter("slab_n", _tex("slab_tiles", "nor_gl"))
	var body := StaticBody3D.new()
	add_child(body)
	var n := int(SIZE / CELL)
	var parts := 4
	var m := n / parts
	for cx in parts:
		for cz in parts:
			var v := PackedVector3Array()
			var nr := PackedVector3Array()
			var idx := PackedInt32Array()
			for j in m + 1:
				for i in m + 1:
					var x := (cx * m + i) * CELL - SIZE / 2
					var z := (cz * m + j) * CELL - SIZE / 2
					v.append(Vector3(x, height(x, z), z))
					nr.append(Vector3(height(x - 0.8, z) - height(x + 0.8, z), 1.6, height(x, z - 0.8) - height(x, z + 0.8)).normalized())
			for j in m:
				for i in m:
					var a := j * (m + 1) + i
					idx.append_array([a, a + 1, a + m + 1, a + 1, a + m + 2, a + m + 1])
			var mesh := _mesh(v, nr, idx, mat)
			var mi := MeshInstance3D.new()
			mi.mesh = mesh
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			body.add_child(mi)
			var c := CollisionShape3D.new()
			c.shape = mesh.create_trimesh_shape()
			body.add_child(c)


func _mesh(v: PackedVector3Array, n: PackedVector3Array, idx: PackedInt32Array, mat: Material, uv := PackedVector2Array(), col := PackedColorArray()) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_INDEX] = idx
	if uv.size() > 0:
		a[Mesh.ARRAY_TEX_UV] = uv
	if col.size() > 0:
		a[Mesh.ARRAY_COLOR] = col
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.surface_set_material(0, mat)
	return m


## Núi đá dựng đứng trong sương, gộp thành một khối vẽ.
func _peaks() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 17:
		var a := TAU * k / 17.0 + rng.randf_range(-0.12, 0.12)
		var d := rng.randf_range(125.0, 290.0)
		var h := rng.randf_range(60.0, 130.0) * (0.7 + d / 420.0)
		var w := rng.randf_range(13.0, 26.0) * (0.6 + d / 330.0)
		var c := Vector3(sin(a) * d, -8.0, cos(a) * d)
		var rows := []
		for r in 19:
			var t := r / 18.0
			var row := PackedVector3Array()
			for i in 24:
				var b := TAU * i / 24.0
				var q := Vector3(sin(b), 0, cos(b))
				var s := noise.get_noise_3d(q.x * 34 + k * 77, t * 95.0, q.z * 34)
				var s2 := noise.get_noise_3d(q.x * 110 + k * 31, t * 330.0, q.z * 110)
				var rad := w * (1.18 - 0.42 * t + s * 0.62 + s2 * 0.22) * (1.0 - pow(maxf(t - 0.80, 0.0) / 0.20, 2.2) * 0.96)
				row.append(c + q * rad + Vector3(0, h * t + s2 * 3.0, 0))
			rows.append(row)
		for r in 18:
			for i in 24:
				var j := (i + 1) % 24
				st.set_smooth_group(0)
				for p: Vector3 in [rows[r][i], rows[r + 1][i], rows[r][j], rows[r][j], rows[r + 1][i], rows[r + 1][j]]:
					st.add_vertex(p)
	st.generate_normals()
	st.index()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/peak.gdshader")
	m.set_shader_parameter("rock", _tex("rock_face_03"))
	m.set_shader_parameter("grass", _tex("aerial_grass_rock"))
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _rocks() -> void:
	var src: Node = load(ENV + "rock_moss_set_01/rock_moss_set_01.gltf").instantiate()
	var kinds := src.find_children("*", "MeshInstance3D", true, false)
	var hulls := []
	for i in kinds.size():
		hulls.append(load(ENV + "rock_moss_set_01/va_cham_%d.res" % i))       # tính sẵn bằng tools/build_da.gd
	for i in 34:
		var a := rng.randf() * TAU
		var r := rng.randf_range(19.0, 68.0)
		var s := rng.randf_range(0.5, 1.3) * (1.0 + smoothstep(35.0, 66.0, r) * 1.6)
		var k: MeshInstance3D = kinds[i % kinds.size()]
		var x := sin(a) * r
		var z := cos(a) * r
		if absf(x) < 5.0 and z < 0.0:
			continue
		var b := StaticBody3D.new()
		b.transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, height(x, z) - 0.18 * s, z))
		var mi := MeshInstance3D.new()
		mi.mesh = k.mesh
		mi.lod_bias = 0.5
		mi.visibility_range_end = 95.0
		_stones.append(mi)
		var skin := k.mesh.surface_get_material(0) as StandardMaterial3D
		if skin != null and not _bumpy.has(skin):
			_bumpy.append(skin)
		var c := CollisionShape3D.new()
		c.shape = hulls[i % kinds.size()]
		b.add_child(mi)
		b.add_child(c)
		add_child(b)
	src.free()


var _leaves: Array[ShaderMaterial] = []
var _barks: Array[StandardMaterial3D] = []

## Gió từ chỗ hai chiêu va nhau quật cây cỏ rạp ra ngoài.
func blast(at: Vector3, k: float, now: float) -> void:
	for m in _leaves:
		m.set_shader_parameter("blast", Vector4(at.x, at.z, k, now))
	for b in _barks:                   # thân cây sát ống kính cũng mờ đi
		b.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER if k > 0.0 else BaseMaterial3D.DISTANCE_FADE_DISABLED


func _leaf(tex: String, tint: Color, gust: float, cut: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/leaf.gdshader")
	m.set_shader_parameter("tex", load(ENV + "tex/%s.png" % tex))
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("gust", gust)
	m.set_shader_parameter("cut", cut)
	_leaves.append(m)
	return m


## Thông dáng cổ thụ: thân cong, tán xếp tầng.
func _pine_mesh(sd: int) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var h := g.randf_range(7.5, 10.5)
	var bend := Vector2.from_angle(g.randf() * TAU) * g.randf_range(0.5, 1.5)
	var trunk := func(t: float) -> Vector3:
		return Vector3(bend.x * sin(t * 2.6), h * t, bend.y * sin(t * 2.2 + 0.2))
	var tv := PackedVector3Array(); var tn := PackedVector3Array(); var tu := PackedVector2Array(); var ti := PackedInt32Array()
	var tube := func(pts: PackedVector3Array, r0: float, r1: float, seg: int) -> void:
		var base := tv.size()
		for i in pts.size():
			var t := i / float(pts.size() - 1)
			var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
			var u := d.cross(Vector3(0.31, 0.2, 0.93)).normalized()
			var w := d.cross(u)
			for s in seg + 1:
				var a := TAU * s / seg
				var o := u * cos(a) + w * sin(a)
				tv.append(pts[i] + o * lerpf(r0, r1, t) * (1.0 + 0.12 * sin(a * 3.0 + i)))
				tn.append(o)
				tu.append(Vector2(s / float(seg) * 2.0, pts[i].y * 0.35 + t))
		for i in pts.size() - 1:
			for s in seg:
				var q := base + i * (seg + 1) + s
				ti.append_array([q, q + 1, q + seg + 1, q + 1, q + seg + 2, q + seg + 1])
	var tp := PackedVector3Array()
	for i in 9:
		tp.append(trunk.call(i / 8.0) - Vector3(0, 0.4 if i == 0 else 0.0, 0))
	tube.call(tp, 0.30, 0.06, 8)
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	for k in 13:
		var t := lerpf(0.36, 1.0, k / 12.0)
		var a := k * 2.4 + g.randf_range(-0.4, 0.4)
		var root: Vector3 = trunk.call(t)
		var l := lerpf(3.1, 0.7, pow(t, 1.4)) * g.randf_range(0.75, 1.15)
		var dir := Vector3(sin(a), 0.10, cos(a))
		var bp := PackedVector3Array()
		for i in 4:
			bp.append(root + dir * l * i / 3.0 + Vector3(0, 0.22 * sin(i * 1.4), 0))
		tube.call(bp, 0.075 * (1.2 - t * 0.6), 0.02, 4)
		for q in int(6 + l * 3.5):
			var f := g.randf_range(0.30, 1.05)
			var at := root + dir * l * f + Vector3(g.randf_range(-0.6, 0.6), g.randf_range(-0.05, 0.28), g.randf_range(-0.6, 0.6)) * (0.5 + f * 0.5)
			var ca := a + g.randf_range(-1.3, 1.3)
			var fwd := Vector3(sin(ca), g.randf_range(-0.05, 0.40), cos(ca)).normalized()
			var side := fwd.cross(Vector3.UP).normalized().rotated(fwd, g.randf_range(-0.7, 0.7))
			var s := g.randf_range(0.85, 1.35)
			var b := v.size()
			var sh := lerpf(0.55, 1.25, clampf((at.y - root.y + 0.15) / 0.45, 0.0, 1.0)) * g.randf_range(0.85, 1.1)
			for e: Array in [[-0.5, 0.0], [0.5, 0.0], [0.5, 1.0], [-0.5, 1.0]]:
				v.append(at + side * e[0] * s + fwd * (e[1] - 0.25) * s)
				n.append((Vector3.UP * 0.9 + dir * 0.5 + fwd * 0.3).normalized())
				u.append(Vector2(e[0] + 0.5, 1.0 - e[1]))
				c.append(Color(0.4 + e[1] * 0.6, sh, 0))
			ix.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	var bark := StandardMaterial3D.new()
	bark.albedo_texture = _tex("bark_brown_02")
	bark.normal_enabled = true
	bark.normal_texture = _tex("bark_brown_02", "nor_gl")
	bark.roughness = 0.95
	bark.distance_fade_min_distance = 16.0
	bark.distance_fade_max_distance = 17.0
	_bumpy.append(bark)
	_barks.append(bark)
	var m := _mesh(tv, tn, ti, bark, tu)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = u
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_INDEX] = ix
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(1, _leaf("pine", Color(1.30, 1.45, 1.20), 0.10, 0.33))
	return m


func _pines() -> void:
	var spots := [[], [], [], [], [], []]
	var trunks := StaticBody3D.new()
	add_child(trunks)
	var tries := 0
	var count := 0
	while count < 78 and tries < 2000:
		tries += 1
		var a := rng.randf() * TAU
		var r := rng.randf_range(20.0, 92.0)
		var x := sin(a) * r
		var z := cos(a) * r
		if noise.get_noise_2d(x * 1.6 + 300, z * 1.6) < -0.06 or (absf(x) < 6.0 and z < 0.0 and r < 50.0):
			continue
		var y := height(x, z)
		if absf(height(x + 1, z) - y) + absf(height(x, z + 1) - y) > 1.5:
			continue
		var s := rng.randf_range(0.75, 1.25)
		spots[count % 3 + (3 if r > 42.0 else 0)].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, y, z)))
		if r < LIMIT:
			var c := CollisionShape3D.new()
			var cy := CylinderShape3D.new()
			cy.radius = 0.32 * s
			cy.height = 5.0
			c.shape = cy
			c.position = Vector3(x, y + 2.3, z)
			trunks.add_child(c)
		count += 1
	var kinds := [_pine_mesh(21), _pine_mesh(22), _pine_mesh(23)]
	for k in 6:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = kinds[k % 3]
		mm.instance_count = spots[k].size()
		for i in spots[k].size():
			mm.set_instance_transform(i, spots[k][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		if k >= 3:      # cây xa không đổ bóng cho nhẹ
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


## Cỏ chia ô để ô ở xa hoặc sau lưng không phải vẽ.
func _grass() -> void:
	grass_mat = _leaf("grass", Color(1.55, 1.60, 1.20), 0.16, 0.30)
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	for k in 2:
		var a := PI * k / 2.0 + 0.3
		var d := Vector3(cos(a), 0, sin(a)) * 0.50
		var b := v.size()
		v.append_array([-d, d, d + Vector3(0, 0.46, 0), -d + Vector3(0, 0.46, 0)])
		for e in 4:
			n.append(Vector3.UP)
		var o := 0.5 * k
		u.append_array([Vector2(o + 0.01, 1), Vector2(o + 0.49, 1), Vector2(o + 0.49, 0.03), Vector2(o + 0.01, 0.03)])
		c.append_array([Color(0, 0.45, 0), Color(0, 0.45, 0), Color(1, 1.15, 0), Color(1, 1.15, 0)])
		ix.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	var mesh := _mesh(v, n, ix, grass_mat, u, c)
	var tile := 16.0
	for gx in range(-4, 4):
		for gz in range(-4, 4):
			var list: Array[Transform3D] = []
			var o := Vector3((gx + 0.5) * tile, 0, (gz + 0.5) * tile)
			for i in 260:
				var x := o.x + rng.randf_range(-0.5, 0.5) * tile
				var z := o.z + rng.randf_range(-0.5, 0.5) * tile
				var r := Vector2(x, z).length()
				if r < 14.0 or r > 66.0 or (r < 17.0 and rng.randf() < 0.6):
					continue
				if noise.get_noise_2d(x * 4.0, z * 4.0) < -0.12:
					continue
				var s := rng.randf_range(0.65, 1.35)
				list.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.1, s, s * 1.1)), Vector3(x - o.x, height(x, z) - 0.04, z - o.z)))
			if list.is_empty():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh
			mm.instance_count = list.size()
			for i in list.size():
				mm.set_instance_transform(i, list[i])
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.position = o
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 46.0
			mi.visibility_range_end_margin = 4.0
			add_child(mi)
			grass.append(mi)


func _block(parent: Node3D, size: Vector3, at: Vector3, mat: Material, solid := true, round_top := 0.0) -> void:
	var mi := MeshInstance3D.new()
	if round_top > 0.0:
		var c := CylinderMesh.new()
		c.top_radius = size.x * 0.5 * round_top
		c.bottom_radius = size.x * 0.5
		c.height = size.y
		c.radial_segments = 18
		c.rings = 1
		mi.mesh = c
	else:
		var b := BoxMesh.new()
		b.size = size
		mi.mesh = b
	mi.material_override = mat
	mi.position = at
	parent.add_child(mi)
	if solid:
		var s := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		s.position = at
		s.add_child(cs)
		parent.add_child(s)


## Cổng sơn môn: cột gỗ, xà ngang, mái ngói cong.
func _gate() -> void:
	var g := Node3D.new()
	g.position = Vector3(0, 0, -19.5)
	add_child(g)
	var wood := _pbr("oak_wood_planks", 0.7, Color(0.42, 0.25, 0.19))
	var stone := _pbr("rock_face_03", 0.5, Color(0.85, 0.85, 0.82))
	var tile := _pbr("grey_roof_tiles", 0.5, Color(0.75, 0.80, 0.84))
	for x: float in [-5.2, -2.7, 2.7, 5.2]:
		var tall := 5.6 if absf(x) < 3.0 else 4.2
		_block(g, Vector3(0.95, 0.7, 0.95), Vector3(x, 0.35, 0), stone)
		_block(g, Vector3(0.52, tall, 0.52), Vector3(x, 0.6 + tall / 2, 0), wood, true, 0.92)
	_block(g, Vector3(6.6, 0.42, 0.34), Vector3(0, 4.75, 0), wood)
	_block(g, Vector3(6.2, 0.30, 0.30), Vector3(0, 5.75, 0), wood)
	_block(g, Vector3(2.3, 0.75, 0.14), Vector3(0, 5.25, 0.02), _pbr("oak_wood_planks", 0.9, Color(0.13, 0.12, 0.13)), false)
	for s: float in [-1.0, 1.0]:
		_block(g, Vector3(3.4, 0.32, 0.30), Vector3(3.95 * s, 3.85, 0), wood)
		_block(g, Vector3(3.1, 0.24, 0.26), Vector3(3.95 * s, 4.55, 0), wood)
		_roof(g, Vector3(4.15 * s, 4.75, 0), 3.9, 1.35, 0.95, tile, wood)
	_roof(g, Vector3(0, 6.15, 0), 7.6, 1.75, 1.30, tile, wood)
	var name_sign := Label3D.new()
	name_sign.text = "BÍ CẢNH"
	name_sign.font = preload("res://fonts/BeVietnamPro-SemiBold.ttf")
	name_sign.font_size = 72
	name_sign.pixel_size = 0.006
	name_sign.modulate = Color(0.80, 0.64, 0.34)
	name_sign.outline_size = 0
	name_sign.shaded = true
	name_sign.position = Vector3(0, 5.25, 0.10)
	g.add_child(name_sign)


func _roof(parent: Node3D, at: Vector3, length: float, half: float, rise: float, tile: Material, wood: Material) -> void:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var ix := PackedInt32Array()
	var nx := 20
	for s: float in [1.0, -1.0]:
		for lay: float in [0.0, -0.10]:
			var b := v.size()
			for i in nx + 1:
				var u := i / float(nx) * 2.0 - 1.0
				for j in 7:
					var t := j / 6.0
					var lift := pow(absf(u), 4.0) * 0.50 * (0.3 + t)
					v.append(Vector3(u * length * 0.5 * (1.0 + 0.05 * t), rise * pow(1.0 - t, 1.6) + lift + lay, s * half * t))
					n.append(Vector3(0, 0.85, s * 0.5).normalized() * (1.0 if lay == 0.0 else -1.0))
			for i in nx:
				for j in 6:
					var q := b + i * 7 + j
					var f := [q, q + 7, q + 1, q + 1, q + 7, q + 8]
					if (s < 0) != (lay < 0):
						f = [q, q + 1, q + 7, q + 1, q + 8, q + 7]
					ix.append_array(f)
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh(v, n, ix, tile)
	mi.position = at
	parent.add_child(mi)
	# bờ nóc
	var ridge := CylinderMesh.new()
	ridge.top_radius = 0.10
	ridge.bottom_radius = 0.10
	ridge.height = length * 0.84
	ridge.radial_segments = 8
	ridge.rings = 1
	var r := MeshInstance3D.new()
	r.mesh = ridge
	r.rotation.z = PI / 2
	r.position = at + Vector3(0, rise + 0.05, 0)
	r.material_override = tile
	parent.add_child(r)
	_block(parent, Vector3(length * 0.88, 0.14, 0.12), at + Vector3(0, 0.0, half * 0.72), wood, false)
	_block(parent, Vector3(length * 0.88, 0.14, 0.12), at + Vector3(0, 0.0, -half * 0.72), wood, false)


func _props() -> void:
	var stone := _pbr("rock_face_03", 0.45, Color(0.9, 0.9, 0.86))
	var lantern: Node3D = load(ENV + "wooden_lantern_01/wooden_lantern_01.gltf").instantiate()
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var p := Vector3(sin(a), 0, cos(a)) * 14.4
		var h: float = [2.6, 1.2, 2.6, 2.6, 0.8, 2.6, 1.7, 2.6][k]
		_block(self, Vector3(0.95, 0.34, 0.95), p + Vector3(0, 0.15, 0), stone)
		_block(self, Vector3(0.60, h, 0.60), p + Vector3(0, 0.3 + h / 2, 0), stone, true, 0.88)
		if h > 2.0:
			_block(self, Vector3(0.85, 0.16, 0.85), p + Vector3(0, 0.38 + h, 0), stone, false)
			var l: Node3D = lantern.duplicate()
			l.scale = Vector3.ONE * 1.5
			l.position = p + Vector3(0, 0.46 + h, 0)
			l.rotation.y = a
			add_child(l)
	lantern.free()
	var wood := StandardMaterial3D.new()
	wood.albedo_texture = _tex("oak_wood_planks")
	wood.albedo_color = Color(0.62, 0.48, 0.38)
	wood.uv1_scale = Vector3(1, 2, 1)
	var straw := StandardMaterial3D.new()
	straw.albedo_texture = _tex("rough_linen")
	straw.albedo_color = Color(0.66, 0.50, 0.30)
	straw.normal_enabled = true
	straw.normal_texture = _tex("rough_linen", "nor_gl")
	straw.uv1_scale = Vector3(3, 2, 1)
	_bumpy.append(straw)
	for p: Vector2 in [Vector2(0, -8), Vector2(-4.5, -9.5), Vector2(4.5, -9.5), Vector2(-10, 1), Vector2(10, 1), Vector2(3, 27)]:
		var d := Dummy.new()
		add_child(d)
		d.setup(wood, straw)
		d.position = Vector3(p.x, height(p.x, p.y), p.y)
		d.rotation.y = atan2(-p.x, -p.y)
		dummies.append(d)
		targets.append(d)


## Năm ngọc giản chiêu thức bên trái sân, các ngọc giản tuyệt kỹ bên phải.
func _jades() -> void:
	var stone := _pbr("rock_face_03", 0.45, Color(0.9, 0.9, 0.86))
	var at := [Vector2(-6.4, 3.4), Vector2(-7.4, 1.0), Vector2(-7.6, -1.6), Vector2(-7.0, -4.1), Vector2(-5.7, -6.3), Vector2(5.6, -6.6), Vector2(7.0, -4.5), Vector2(7.8, -2.1), Vector2(8.0, 0.5), Vector2(7.7, 3.1), Vector2(6.8, 5.5), Vector2(5.4, 7.6)]
	for i in at.size():
		var p := Vector3(at[i].x, 0, at[i].y)
		_block(self, Vector3(0.62, 0.16, 0.62), p + Vector3(0, 0.08, 0), stone, true, 0.92)
		_block(self, Vector3(0.40, 0.74, 0.40), p + Vector3(0, 0.50, 0), stone, true, 0.85)
		var j := Jade.new()
		j.id = Spells.JADES[i]
		j.position = p + Vector3(0, 1.32, 0)
		add_child(j)
		jades.append(j)


# ---------- chiêu và hiệu ứng ----------

func _effects() -> void:
	for k: Array in [[Color(1.0, 0.70, 0.28), 1.5], [Color(1.0, 0.62, 0.22), 1.9], [Color(0.55, 0.80, 1.0), 1.7]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/spirit.gdshader")
		m.set_shader_parameter("tint", k[0])
		m.set_shader_parameter("power", k[1])
		_spirit.append(m)
	_ring_mat.shader = load("res://shaders/ring.gdshader")
	var q := QuadMesh.new()
	var dm := ShaderMaterial.new()
	dm.shader = load("res://shaders/dot.gdshader")
	q.material = dm
	_dots = MultiMesh.new()
	_dots.transform_format = MultiMesh.TRANSFORM_3D
	_dots.use_colors = true
	_dots.mesh = q
	_dots.instance_count = 260
	_dots.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _dots
	mi.custom_aabb = AABB(Vector3(-120, -20, -120), Vector3(240, 80, 240))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	for i in 10:
		var a := AudioStreamPlayer3D.new()
		a.unit_size = 9.0
		add_child(a)
		_voices.append(a)


func sound(n: String, at: Vector3, pitch := 1.0) -> void:
	if not _sounds.has(n):
		_sounds[n] = load("res://sounds/%s.wav" % n)
	_voice = (_voice + 1) % _voices.size()
	var v := _voices[_voice]
	v.stream = _sounds[n]
	v.global_position = at
	v.pitch_scale = pitch * randf_range(0.95, 1.05)
	v.play()


func _dot(p: Vector3, v: Vector3, life: float, size: float, c: Color, drag := 2.0, grow := 0.0) -> void:
	if _p.size() < 260:
		_p.append({"p": p, "v": v, "t": 0.0, "life": life, "size": size, "c": c, "drag": drag, "grow": grow})


func puff(at: Vector3, n: int) -> void:
	for i in n:
		var a := randf() * TAU
		_dot(at + Vector3(0, 0.12, 0), Vector3(sin(a) * randf_range(0.8, 2.2), randf_range(0.2, 0.9), cos(a) * randf_range(0.8, 2.2)), randf_range(0.45, 0.8), 0.35, Color(0.62, 0.60, 0.54, 0.30), 3.0, 1.1)


func trail(at: Vector3) -> void:
	for i in 3:
		_dot(at + Vector3(randf_range(-0.35, 0.35), randf_range(0.2, 1.7), randf_range(-0.35, 0.35)), Vector3.ZERO, 0.38, 0.13, Color(0.78, 0.90, 1.0, 0.55), 0.0, -0.1)


func _sparks(at: Vector3, dir: Vector3, c: Color, n: int, force: float) -> void:
	for i in n:
		var v := (Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)).normalized() - dir * 0.3) * randf_range(0.4, 1.0) * force
		_dot(at, v, randf_range(0.22, 0.5), randf_range(0.05, 0.13), c, 3.5, -0.1)


var wire: Mang                     # đang đấu qua mạng thì có, để báo đòn của mình sang máy kia

func tell(by: Player, kind: String, args: Array) -> void:
	if wire != null and by == me:
		wire.tell(kind, args)


## Người thật điều khiển: mình, hoặc đối thủ ở máy bên kia.
func human(by: Node3D) -> bool:
	return by == me or by is Khach


## Mã mục tiêu gửi sang máy kia: 0 không có, 1 là đối thủ, 2 là khôi lỗi của họ.
func whom(t: Node3D) -> int:
	return 0 if t == null else (2 if t is Phap.Puppet else 1)


## Chính mình hoặc khôi lỗi của mình.
func mine(d: Node3D, by: Node3D) -> bool:
	return d == by or (d is Phap.Puppet and (d as Phap.Puppet).lord == by)


## Mục tiêu gần tâm màn hình nhất trong tầm, để chỉ cần bấm nhanh là trúng.
func pick_target(from: Vector3, look: Vector3, reach: float, by: Node3D, cone := 0.72) -> Node3D:
	var best: Node3D = null
	var score := cone
	var flat := Vector3(look.x, 0, look.z).normalized()
	if by is Player and (by as Player).blind_t > 0.0:
		reach = minf(reach, 6.0)
	for d in targets:
		if mine(d, by) or not d.alive():
			continue
		var to: Vector3 = d.aim() - from
		var l := to.length()
		if l > reach:
			continue
		var s := flat.dot(Vector3(to.x, 0, to.z).normalized()) + (1.0 - l / reach) * 0.12
		if s > score:
			score = s
			best = d
	return best


func shoot(by: Player, kind: StringName, from: Vector3, dir: Vector3, target: Node3D, roll := 0.0) -> void:
	var mi := MeshInstance3D.new()
	var s := {"kind": kind, "dir": dir, "t": 0.0, "node": mi, "target": target, "size": 0.30, "speed": 24.0, "life": 1.1, "dmg": 9.0, "hit": [by], "roll": roll, "by": by}
	match kind:
		&"palm":
			mi.mesh = _palm
			mi.material_override = _spirit[0]
			sound("palm", from)
		&"seal":
			mi.mesh = _palm
			mi.material_override = _spirit[1]
			s["size"] = 2.3
			s["speed"] = 13.0
			s["life"] = 1.5
			s["dmg"] = 42.0
			sound("boom", from, 1.3)
			_quake(from, 0.25)
		&"wave":
			mi.mesh = _crescent()
			mi.material_override = _slash_mat
			s["speed"] = 27.0
			s["life"] = 0.8
			s["dmg"] = 10.0
			s["size"] = 1.25 if absf(roll) < 1.0 else 1.8
		&"sword":
			mi.mesh = _blade()
			mi.material_override = _spirit[2]
			s["size"] = 1.0
			s["speed"] = 34.0
			s["dmg"] = 11.0
			sound("sword", from, 1.1)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	mi.global_position = from
	_shots.append(s)
	_place(s)


## Chém trúng mọi mục tiêu trong hình quạt trước mặt, trả về số mục tiêu.
func melee(from: Vector3, dir: Vector3, reach: float, dmg: float, step: int, by: Player) -> int:
	var n := 0
	for d in targets:
		if mine(d, by) or not d.alive():
			continue
		var to: Vector3 = d.aim() - from
		if absf(to.y) > 1.8:
			continue
		to.y = 0.0
		if to.length() < reach and (to.length() < 0.8 or to.normalized().dot(dir) > 0.25):
			var side: Vector3 = dir.cross(Vector3.UP) * [1.0, -1.0, 0.0][step]
			if _hit(d, {"by": by, "kind": &"slash", "dir": (dir + side * 0.8).normalized(), "dmg": dmg, "size": 1.0, "heavy": step == 2}):
				n += 1
	return n


var shout := {}                    # tuyệt kỹ vừa xuất ra, để hiện tên chiêu
var _dark := 0.0
var _dark_t := 0.0
var _wet := 0.0
var _wet_t := 0.0
var _ground_mat: ShaderMaterial

## Trời tối lại khi có tuyệt kỹ.
func soak(t: float) -> void:
	_wet_t = maxf(_wet_t, t)


## Chớp trời hắt lên mặt sân ướt.
func shine(k: float) -> void:
	_ground_mat.set_shader_parameter("flash", k)


## Bốn cột sáng (x, z, bề rộng, độ sáng) soi bóng xuống mặt sân ướt.
func mirror(cols: PackedVector4Array) -> void:
	_ground_mat.set_shader_parameter("cols", cols)


## Ánh sáng ấm rọi cả sân từ một hướng trên trời (way chỉ về phía nguồn sáng). k = 0 là tắt.
func dawn(way: Vector3, k: float, c := Color(1.0, 0.76, 0.44)) -> void:
	if _dawn == null:
		_dawn = DirectionalLight3D.new()
		_dawn.shadow_enabled = false
		_dawn.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		add_child(_dawn)
	_dawn.visible = k > 0.01
	if _dawn.visible:
		_dawn.basis = Basis.looking_at(-way, Vector3.UP)
		_dawn.light_color = c
		_dawn.light_energy = k


## Nguồn sáng lớn tỏa từ một chỗ trong cảnh (dấu ấn nung đỏ, lòng đất rực); k = 0 thì tắt.
var _ember: OmniLight3D
func ember(at: Vector3, k: float, r := 30.0, c := Color(1.0, 0.40, 0.13)) -> void:
	if _ember == null:
		_ember = OmniLight3D.new()
		_ember.shadow_enabled = false
		_ember.omni_attenuation = 1.1
		_ember.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(_ember)
	_ember.visible = k > 0.01
	if _ember.visible:
		_ember.position = at
		_ember.light_color = c
		_ember.omni_range = r
		_ember.light_energy = k


func gloom(t: float) -> void:
	_dark_t = maxf(_dark_t, t)


func _physics_process(dt: float) -> void:
	_dark_t = maxf(_dark_t - dt, 0.0)
	_wet_t = maxf(_wet_t - dt, 0.0)
	var w := move_toward(_wet, 1.0 if _wet_t > 0.0 else 0.0, dt * (0.9 if _wet_t > 0.0 else 0.35))
	if w != _wet:
		_wet = w
		_ground_mat.set_shader_parameter("wet", w)
	var k := move_toward(_dark, 1.0 if _dark_t > 0.6 else 0.0, dt * 2.2)
	if k != _dark:
		_dark = k
		sun.light_energy = 1.05 * (1.0 - 0.55 * k)
		env.background_energy_multiplier = 1.0 - 0.45 * k
		env.ambient_light_energy = 0.62 * (1.0 - 0.30 * k)
		env.fog_light_energy = 0.9 * (1.0 - 0.45 * k)


## Rung máy yếu dần theo khoảng cách.
func _quake(at: Vector3, v: float) -> void:
	var d := at.distance_to(rig.cam.global_position)
	if d < 26.0:
		rig.shake(v * (1.0 - d / 26.0) * 1.2)


## Các đòn đang bay thẳng về phía một người, sắp tới nơi.
func threats(who: Player) -> Array:
	var o := spells.threats(who)
	for s in _shots:
		if s["by"] == who:
			continue
		var to: Vector3 = who.aim() - (s["node"] as Node3D).position
		var along := to.dot(s["dir"])
		if along > 0.0 and along < s["speed"] * 0.55 and (to - (s["dir"] as Vector3) * along).length() < 1.6:
			o.append((s["node"] as Node).get_instance_id())
	return o


func clear_shots() -> void:
	for s in _shots:
		(s["node"] as Node).queue_free()
	_shots.clear()
	spells.clear()


## Bật tắt hình nhân tập đánh.
func training(on: bool) -> void:
	targets.clear()
	for j in jades:
		j.visible = on
	for d in dummies:
		d.visible = on
		d.collision_layer = 4 if on else 0
		if on:
			targets.append(d)


## Người gục tan thành linh quang.
func dissolve(at: Vector3) -> void:
	for i in 26:
		_dot(at + Vector3(randf_range(-0.7, 0.7), randf_range(0.0, 0.5), randf_range(-0.7, 0.7)), Vector3(randf_range(-0.3, 0.3), randf_range(0.8, 2.4), randf_range(-0.3, 0.3)), randf_range(0.8, 1.5), 0.14, Color(0.70, 0.88, 1.0, 0.8), 0.6, -0.1)
	_ring(at + Vector3(0, 0.08, 0), Vector3.UP, 3.0, 0.7, true)


func ground_ring(at: Vector3, size: float) -> void:
	_ring(Vector3(at.x, at.y + 0.05, at.z), Vector3.UP, size, 0.5, true)
	puff(at, 10)


## Vệt gió lướt qua khi bay nhanh.
func streak(at: Vector3, vel: Vector3) -> void:
	if randf() < 0.5:
		_dot(at + Vector3(randf_range(-1.6, 1.6), randf_range(-0.6, 2.2), randf_range(-1.6, 1.6)) + vel * 0.12, -vel * 0.15, 0.4, 0.07, Color(0.85, 0.94, 1.0, 0.5), 0.0, -0.05)


var _wave_mesh: ArrayMesh
var _slash_mat := ShaderMaterial.new()

## Lưỡi kiếm khí hình trăng khuyết, bụng hướng -Z.
func _crescent() -> ArrayMesh:
	if _wave_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 25:
			var u := i / 24.0
			var a := lerpf(-1.25, 1.25, u)
			var w := 0.42 * pow(cos(a * 1.2), 0.8)
			for v: float in [0.0, 1.0]:
				var r := 1.0 - w * (1.0 - v)
				st.set_uv(Vector2(lerpf(0.10, 0.90, u), lerpf(0.45, 0.97, v)))
				st.add_vertex(Vector3(sin(a) * r, 0, 0.75 - cos(a) * r))
		_wave_mesh = st.commit()
		_slash_mat.shader = load("res://shaders/slash.gdshader")
		_slash_mat.set_shader_parameter("tail", 4.0)
		_slash_mat.set_shader_parameter("power", 1.9)
	return _wave_mesh


var _blade_mesh: ArrayMesh

func _blade() -> ArrayMesh:
	if _blade_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# mũi kiếm hướng -Z, thân dẹt hình thoi
		var ring := func(z: float, w: float, h: float) -> Array:
			return [Vector3(w, 0, z), Vector3(0, h, z), Vector3(-w, 0, z), Vector3(0, -h, z)]
		var rs := [ring.call(-0.75, 0.001, 0.001), ring.call(-0.55, 0.045, 0.012), ring.call(0.35, 0.05, 0.014), ring.call(0.36, 0.13, 0.03), ring.call(0.41, 0.13, 0.03), ring.call(0.42, 0.022, 0.022), ring.call(0.68, 0.022, 0.022)]
		for r in rs.size() - 1:
			for i in 4:
				var j := (i + 1) % 4
				for p: Vector3 in [rs[r][i], rs[r][j], rs[r + 1][i], rs[r][j], rs[r + 1][j], rs[r + 1][i]]:
					st.add_vertex(p)
		st.generate_normals()
		_blade_mesh = st.commit()
	return _blade_mesh


func _place(s: Dictionary) -> void:
	var n: MeshInstance3D = s["node"]
	var up := Vector3.UP if absf((s["dir"] as Vector3).y) < 0.95 else Vector3.RIGHT
	var k: float = s["size"] * (smoothstep(0.0, 0.16, s["t"]) * 0.7 + 0.3)
	n.basis = (Basis.looking_at(s["dir"], up) * Basis(Vector3.BACK, s["roll"])).scaled_local(Vector3.ONE * k)
	n.set_instance_shader_parameter("fade", 1.0 - smoothstep(s["life"] * 0.8, s["life"], s["t"]))


func _process(dt: float) -> void:
	dt *= spells.clash.tempo
	var space := get_world_3d().direct_space_state
	for s: Dictionary in _shots.duplicate():
		s["t"] += dt
		var n: MeshInstance3D = s["node"]
		if not is_instance_valid(s["by"]):
			n.queue_free()
			_shots.erase(s)
			continue
		var t: Node3D = s["target"] if is_instance_valid(s["target"]) else null
		if t != null and t.alive() and not s["hit"].has(t):
			var to: Vector3 = (t.aim() - n.position).normalized()
			if to.dot(s["dir"]) > 0.2:
				s["dir"] = (s["dir"] as Vector3).slerp(to, 1.0 - exp(-7.0 * dt)).normalized()
		var step: Vector3 = s["dir"] * s["speed"] * dt
		var done: bool = s["t"] > s["life"]
		var reach: float = {&"seal": 1.15, &"wave": 0.9}.get(s["kind"], 0.55)
		for d in targets.duplicate():
			if d.alive() and not s["hit"].has(d) and not mine(d, s["by"]) and Geometry3D.get_closest_point_to_segment(d.aim(), n.position, n.position + step).distance_to(d.aim()) < reach:
				s["hit"].append(d)
				if _hit(d, s):
					done = done or s["kind"] != &"seal"
		if not done:
			var q := PhysicsRayQueryParameters3D.create(n.position, n.position + step, 1)
			var h := space.intersect_ray(q)
			if h:
				done = true
				_burst(h["position"], s)
		n.position += step
		_place(s)
		if s["kind"] != &"sword" or randf() < 0.5:
			var c := Color(0.62, 0.84, 1.0, 0.6) if _cool(s) else Color(1.0, 0.76, 0.38, 0.55)
			var w: float = s["size"] * 0.35
			_dot(n.position + Vector3(randf_range(-w, w), randf_range(-w, w), randf_range(-w, w)), s["dir"] * -1.5, 0.35, 0.07 + s["size"] * 0.05, c, 1.0, -0.1)
		if done:
			n.queue_free()
			_shots.erase(s)
	for f: Dictionary in _fx.duplicate():
		f["t"] += dt / f["life"]
		var node: Node3D = f["node"]
		if f["t"] >= 1.0:
			node.queue_free()
			_fx.erase(f)
		elif f["kind"] == "ring":
			(node as MeshInstance3D).set_instance_shader_parameter("age", f["t"])
		else:
			node.position.y += dt * 1.3 * (1.0 - f["t"])
			(node as Label3D).modulate.a = 1.0 - smoothstep(0.6, 1.0, f["t"])
			(node as Label3D).outline_modulate.a = (node as Label3D).modulate.a
	var i := 0
	while i < _p.size():
		var p := _p[i]
		p["t"] += dt
		var a: float = p["t"] / p["life"]
		if a >= 1.0:
			_p[i] = _p[-1]
			_p.pop_back()
			continue
		p["v"] *= exp(-p["drag"] * dt)
		p["p"] += p["v"] * dt
		var z: float = maxf(p["size"] + p["grow"] * a, 0.01)
		_dots.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * z), p["p"]))
		var c: Color = p["c"]
		c.a *= 1.0 - a * a
		_dots.set_instance_color(i, c)
		i += 1
	_dots.visible_instance_count = _p.size()


func _hit(d: Node3D, s: Dictionary) -> bool:
	var dmg: float = s["dmg"] * (s["by"] as Player).power * ((s["by"] as Player).might() if s["kind"] != &"phap_thien" else 1.0)
	if not d.hurt(dmg, s["dir"], s["by"], s.get("pierce", 0.0)):
		return false
	var at: Vector3 = d.aim() - (s["dir"] as Vector3) * 0.3
	if not s.has("tint"):
		_burst(at, s)
	elif not s["quiet"]:
		sound("strike" if s["heavy"] else "hit", at)
		_quake(at, 0.4 if s["heavy"] else 0.12)
	if d is Khach or (s["by"] != me and d != me):
		return true                         # đòn của người khác thì không hiện số; đối thủ qua mạng thì chờ máy họ báo
	var tint: Color = s["tint"] if s.has("tint") else Color(1.0, 0.82, 0.45) if not _cool(s) else Color(0.75, 0.90, 1.0)
	if s["by"] is Khach:
		tell(me, "trung", [dmg, tint, bool(s.get("heavy", false)), bool(s.get("quiet", false))])
	number(d, dmg, Color(1.0, 0.36, 0.30) if d == me else tint, s.get("heavy", false), s.get("quiet", false))
	return true


## Con số sát thương bay lên từ người trúng đòn.
func number(d: Node3D, dmg: float, tint: Color, heavy: bool, quiet: bool) -> void:
	var l := Label3D.new()
	l.text = str(roundi(dmg))
	l.font = preload("res://fonts/BeVietnamPro-SemiBold.ttf")
	l.font_size = 78 if heavy else (42 if quiet else 54)
	l.pixel_size = 0.005
	l.outline_size = 14
	l.modulate = tint
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(l)
	l.global_position = d.aim() + Vector3(randf_range(-0.35, 0.35), 0.75, 0)
	_fx.append({"kind": "text", "node": l, "t": 0.0, "life": 0.85})


func _burst(at: Vector3, s: Dictionary) -> void:
	var big: bool = s["kind"] == &"seal"
	var c := Color(0.62, 0.84, 1.0, 0.9) if _cool(s) else Color(1.0, 0.78, 0.40, 0.9)
	var cut: bool = s["kind"] == &"slash"
	_sparks(at, s["dir"], c, 26 if big else (16 if cut else 9), 9.0 if big or cut else 5.0)
	_ring(at, s["dir"], 4.6 if big else 1.3, 0.45 if big else 0.28, _cool(s))
	if big:
		var g := Vector3(at.x, height(at.x, at.z) + 0.08, at.z)
		if Vector2(at.x, at.z).length() < LIMIT and at.y - g.y < 3.0:
			_ring(g, Vector3.UP, 7.0, 0.6)
			puff(g, 14)
	sound("strike" if big or s.get("heavy", false) else "hit", at)
	_quake(at, 0.55 if big else (0.34 if s.get("heavy", false) else (0.18 if cut else 0.10)))


func _cool(s: Dictionary) -> bool:
	return s["kind"] in [&"sword", &"wave", &"slash"]


func _ring(at: Vector3, normal: Vector3, size: float, life: float, cool := false) -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * size
	m.mesh = q
	if cool and _ring_cool == null:
		_ring_cool = _ring_mat.duplicate()
		_ring_cool.set_shader_parameter("tint", Color(0.45, 0.72, 1.0))
	m.material_override = _ring_cool if cool else _ring_mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(m)
	m.global_transform = Transform3D(Basis.looking_at(normal, Vector3.UP if absf(normal.y) < 0.95 else Vector3.RIGHT), at)
	_fx.append({"kind": "ring", "node": m, "t": 0.0, "life": life})


func keep_inside(b: CharacterBody3D) -> void:
	var p := Vector2(b.position.x, b.position.z)
	if p.length() > LIMIT:
		p = p.normalized() * LIMIT
		b.position.x = p.x
		b.position.z = p.y
	if b.position.y < -20.0:
		b.position = Vector3(0, 1, 4)
		b.velocity = Vector3.ZERO


const SHARP := [0.7, 0.85, 1.0]    # độ nét cảnh 3D của ba mức
const BLUR := 0.42                 # mờ nhất được phép hạ xuống
var _bumpy: Array[StandardMaterial3D] = []
var _stones: Array[GeometryInstance3D] = []
var _beat := 1.0 / 60.0            # nhịp khung hình trung bình
var _since := 0.0
var _cap := 1.0                   # nét hơn mức này thì vừa mới bị giật
var _cap_t := 0.0


## Tự giữ mượt: máy đuối thì hạ độ nét cảnh 3D từng nấc, khỏe lại thì nâng lên. Chữ và nút bấm luôn nét.
func steady(dt: float) -> void:
	if fine == 2:
		return
	_beat = lerpf(_beat, minf(dt, 0.1), 0.06)
	_since += dt
	_cap_t -= dt
	if _cap_t <= 0.0:
		_cap = 1.0
	if _since < 0.8:
		return
	var vp := get_viewport()
	var now := vp.scaling_3d_scale
	var to := now
	if _beat > 1.0 / 30.0:
		to = now - 0.12
	elif _beat > 1.0 / 46.0:
		to = now - 0.06
	elif _beat < 1.0 / 56.0 and _since > 3.0:
		to = minf(now + 0.05, _cap - 0.04)
	to = clampf(to, BLUR, SHARP[fine])
	if absf(to - now) < 0.01:
		return
	if to < now:
		_cap = now
		_cap_t = 20.0
	vp.scaling_3d_scale = to
	_since = 0.0


## 0 thấp, 1 vừa, 2 cao.
func quality(q: int) -> void:
	fine = q
	sun.shadow_enabled = q > 0
	sun.directional_shadow_max_distance = 48.0 if q == 2 else 26.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q == 2 else DirectionalLight3D.SHADOW_ORTHOGONAL
	var vp := get_viewport()
	vp.scaling_3d_scale = SHARP[q]
	vp.mesh_lod_threshold = [5.0, 2.0, 1.0][q]
	_ground_mat.set_shader_parameter("nhe", q == 0)
	for m in _bumpy:                   # độ lồi lõm của đá, gỗ, vỏ cây: nhìn ở màn nhỏ gần như không thấy
		m.normal_enabled = q > 0
	for r in _stones:
		r.visibility_range_end = [62.0, 80.0, 95.0][q]
	Engine.max_fps = 60 if OS.has_feature("mobile") else 0
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X][q]
	spells.cap = [150, 280, 420][q]
	for g in grass:
		g.multimesh.visible_instance_count = int(g.multimesh.instance_count * [0.25, 0.6, 1.0][q])
		g.visibility_range_end = [24.0, 36.0, 46.0][q]
