class_name PhapThan
extends Node3D
## Pháp thân đứng cao như ngọn tháp: TIEN mặc đạo bào của chính nhân vật, MA và PHAT dùng thân cơ bắp gốc rồi khoác thêm.
## Mọi phần thêm đều dựng bằng mã theo dáng chuẩn (cao 1,8 mét, mặt nhìn +Z) rồi gắn vào xương.

enum { TIEN, MA, PHAT }
const SK := "Armature/Skeleton3D"
const BODY := preload("res://assets/char/Superhero_Male_FullBody.gltf")
const TEX := "res://assets/char/T_Superhero_Male_"
static var _mesh := {}
static var _mat := {}
static var _lib: AnimationLibrary
static var _noise: Texture2D
static var _cells: Texture2D

var kind := TIEN
var skel: Skeleton3D
var ap: AnimationPlayer
var parts: Array[GeometryInstance3D] = []
var wheel: Node3D


static func make(k: int, noise: Texture2D, cells: Texture2D) -> PhapThan:
	_noise = noise
	_cells = cells
	var p := PhapThan.new()
	p.kind = k
	return p


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var body: Node3D = (Hero.SCENE if kind == TIEN else BODY).instantiate()
	add_child(body)
	skel = body.get_node(SK)
	if kind == TIEN:
		ap = body.get_node("Anim")
	else:
		var from: Node = Hero.SCENE.instantiate()
		ap = AnimationPlayer.new()
		body.add_child(ap)
		if _lib == null:
			# thân cơ bắp vai rộng hơn, nên giải lại quyền cước theo đúng khung xương này
			var src := (from.get_node("Anim") as AnimationPlayer).get_animation_library(&"")
			_lib = AnimationLibrary.new()
			for n: StringName in [&"Sword_Idle"]:
				_lib.add_animation(n, src.get_animation(n))
		ap.add_animation_library(&"", _lib)
		from.free()
	ap.root_node = ap.get_path_to(body)
	Vo.teach(ap, skel)
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if m.name == &"Eyebrows" or (kind == PHAT and m.name == &"Eyes"):
			m.queue_free()
			continue
		if m.name == &"Eyes":
			var e := StandardMaterial3D.new()
			e.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			e.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			e.disable_fog = true
			e.albedo_color = Color(1.0, 0.42, 0.10)
			m.material_override = e
			_keep(m)
			continue
		m.material_override = material(kind, 0)
		if kind != TIEN:
			_cut_legs(m)
		_keep(m)
	match kind:
		TIEN: _dress_tien()
		MA: _dress_ma()
		PHAT: _dress_phat()


func _keep(m: GeometryInstance3D) -> void:
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 6.0
	parts.append(m)


static func material(k: int, part: int) -> ShaderMaterial:
	var id := k * 10 + part
	if not _mat.has(id):
		var x := ShaderMaterial.new()
		x.shader = load("res://shaders/phap_than.gdshader")
		x.set_shader_parameter("kind", k)
		x.set_shader_parameter("part", part)
		x.set_shader_parameter("noise", _noise)
		x.set_shader_parameter("cells", _cells)
		if part == 0:
			x.set_shader_parameter("tex", load("res://assets/hero/bach_y_mau.png") if k == TIEN else load(TEX + "Dark.png"))
			if k != TIEN:
				x.set_shader_parameter("nrm", load(TEX + "Normal.png"))
		_mat[id] = x
	return _mat[id]


func show_up(fade: float, rage := 0.0) -> void:
	visible = fade > 0.01
	for m in parts:
		if m.material_override is ShaderMaterial:
			m.set_instance_shader_parameter("fade", fade)
			m.set_instance_shader_parameter("rage", rage)
		else:
			m.transparency = 1.0 - fade


## Nhuộm cả thân ánh vàng, 0..1.
func gild(k: float) -> void:
	for m in parts:
		if m.material_override is ShaderMaterial:
			m.set_instance_shader_parameter("gilt", k)


func play(clip: String, rate := 1.0, blend := 0.15) -> void:
	ap.play(clip, blend, rate)


func fist() -> Vector3:
	return skel.global_transform * skel.get_bone_global_pose(skel.find_bone("hand_r")).origin


# ---------- gắn đồ ----------

## Bỏ đùi và gối nằm khuất trong váy, để lúc quỳ chân không đâm qua vải.
func _cut_legs(m: MeshInstance3D) -> void:
	var id := "than%d" % kind
	if not _mesh.has(id):
		var a := m.mesh.surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var low := 0.14 if kind == PHAT else 0.46
		var keep := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			var y := v[idx[t]].y
			if y > 0.94 or y < low or absf(v[idx[t]].x) > 0.4:
				keep.append_array([idx[t], idx[t + 1], idx[t + 2]])
		a[Mesh.ARRAY_INDEX] = keep
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, m.mesh.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
		_mesh[id] = am
	m.mesh = _mesh[id]


## Khối dựng theo tọa độ dáng chuẩn, dính cứng vào một xương.
func _worn(id: String, bone: String, part: int, build: Callable) -> MeshInstance3D:
	if not _mesh.has(id):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		build.call(st)
		_mesh[id] = st.commit()
	var hold := BoneAttachment3D.new()
	hold.bone_name = bone
	skel.add_child(hold)
	var m := MeshInstance3D.new()
	m.mesh = _mesh[id]
	m.material_override = material(kind, part)
	m.transform = skel.get_bone_global_rest(skel.find_bone(bone)).affine_inverse()
	hold.add_child(m)
	_keep(m)
	return m


static func _ball(st: SurfaceTool, at: Vector3, r: Vector3, c: Color, n := 8, turn := Basis()) -> void:
	st.set_smooth_group(0)
	var rows := maxi(n / 2, 3)
	var p := func(i: int, j: int) -> Vector3:
		var v := PI * i / rows
		var h := TAU * j / n
		return Vector3(sin(v) * cos(h), cos(v), sin(v) * sin(h))
	for i in rows:
		for j in n:
			for k: Array in [[i, j], [i + 1, j + 1], [i + 1, j], [i, j], [i, j + 1], [i + 1, j + 1]]:
				var o: Vector3 = p.call(k[0], k[1])
				st.set_normal((turn * (o / r)).normalized())
				st.set_color(c)
				st.set_uv(Vector2(float(k[1]) / n, float(k[0]) / rows))
				st.add_vertex(at + turn * (o * r))


## Ống cong qua các chốt [tâm, bán kính]; tip: ngọn nóng đỏ; ring: gờ vòng như sừng.
static func _horn(st: SurfaceTool, keys: Array, n: int, ring: float, tip: float, gold := 0.0) -> void:
	var pts: Array[Vector3] = []
	var rad: Array[float] = []
	var m := 18
	for i in m + 1:
		var f := float(i) / m * (keys.size() - 1)
		var a := mini(int(f), keys.size() - 2)
		var u := f - a
		pts.append((keys[a][0] as Vector3).cubic_interpolate(keys[a + 1][0], keys[maxi(a - 1, 0)][0], keys[mini(a + 2, keys.size() - 1)][0], u))
		rad.append(lerpf(keys[a][1], keys[a + 1][1], u) * (1.0 + ring * sin(f * 26.0)))
	var side := Vector3.ZERO
	var loops: Array = []
	for i in m + 1:
		var d := (pts[mini(i + 1, m)] - pts[maxi(i - 1, 0)]).normalized()
		if side == Vector3.ZERO:
			side = d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		side = (side - d * side.dot(d)).normalized()
		var up := d.cross(side)
		var l := []
		for j in n + 1:
			var a := TAU * j / n
			l.append(side * cos(a) + up * sin(a))
		loops.append(l)
	for i in m:
		for j in n:
			for k: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]:
				var u: float = float(k[0]) / m
				st.set_normal(loops[k[0]][k[1]])
				st.set_uv(Vector2(float(k[1]) / n, u))
				st.set_color(Color(0.6 + 0.4 * sin(u * (keys.size() - 1) * 26.0 + 0.8) if ring > 0.0 else 1.0, maxf(smoothstep(0.55, 1.0, u) * tip, gold), 0))
				st.add_vertex(pts[k[0]] + loops[k[0]][k[1]] * rad[k[0]])


## Váy dài xếp nếp, bám hông và hai đùi nên bước chân tới đâu vải theo tới đó.
func _skirt(id: String, wide: float, low: float) -> void:
	if not _mesh.has(id):
		const NA := 84
		const NV := 26
		var st := SurfaceTool.new()
		st.set_skin_weight_count(SurfaceTool.SKIN_4_WEIGHTS)
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in NV + 1:
			var v := i / float(NV)
			var y := lerpf(1.075, low, v)
			for j in NA + 1:
				var a := TAU * j / NA
				var fold := 0.6 * sin(a * 11.0 + sin(a * 3.0) * 1.6) + 0.4 * sin(a * 23.0 + v * 2.0)
				var r := lerpf(0.0, wide, pow(v, 0.85)) + 0.02 * smoothstep(0.0, 0.12, v)
				var p := Vector3(cos(a) * (0.165 + r) , y, sin(a) * (0.128 + r * 0.86) - 0.012)
				p += Vector3(cos(a), 0, sin(a)) * fold * (0.006 + 0.034 * v)
				var th := smoothstep(1.02, 0.60, y) * 0.92
				var left := smoothstep(-0.12, 0.12, p.x)
				st.set_bones(PackedInt32Array([0, 1, 2, 0]))
				st.set_weights(PackedFloat32Array([1.0 - th, th * left, th * (1.0 - left), 0.0]))
				st.set_color(Color(smoothstep(-0.9, 0.7, fold), 1, 0))
				st.set_uv(Vector2(j / float(NA), v))
				st.add_vertex(p)
		for i in NV:
			for j in NA:
				var o := i * (NA + 1) + j
				for k: int in [o, o + 1, o + NA + 2, o, o + NA + 2, o + NA + 1]:
					st.add_index(k)
		st.generate_normals()
		_mesh[id] = st.commit()
	var skin := Skin.new()
	for b: String in ["pelvis", "thigh_l", "thigh_r"]:
		skin.add_named_bind(b, skel.get_bone_global_rest(skel.find_bone(b)).affine_inverse())
	var m := MeshInstance3D.new()
	m.mesh = _mesh[id]
	m.skin = skin
	m.material_override = material(kind, 1)
	skel.add_child(m)
	m.skeleton = m.get_path_to(skel)
	_keep(m)


## Lớp áo ôm sát: lấy đúng da thân, nới ra ngoài, chỉ giữ vùng mà inside(điểm) > 0.
func _wrap(id: String, inside: Callable, lift: float, grain: Callable) -> void:
	var src: MeshInstance3D = skel.get_node("SuperHero_Male")
	if not _mesh.has(id):
		var full: Node = BODY.instantiate()
		var a := (full.get_node(SK + "/SuperHero_Male") as MeshInstance3D).mesh.surface_get_arrays(0)
		full.free()
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var nn: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var uv := PackedVector2Array()
		var col := PackedColorArray()
		var put := PackedVector3Array()
		for i in v.size():
			var k: float = inside.call(v[i])
			var g: float = grain.call(v[i])
			uv.append(Vector2(v[i].x * 1.1 + v[i].z * 0.6 + 0.5, 0.5 + (v[i].y - 1.2) * 1.2 if k > 0.022 else 0.99))
			col.append(Color(0.5 + 0.5 * g, 1, 0))
			put.append(v[i] + nn[i] * (lift + 0.008 * g + 0.010 * smoothstep(0.05, 0.0, k)))
		var keep := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			if inside.call(v[idx[t]]) > 0.0 and inside.call(v[idx[t + 1]]) > 0.0 and inside.call(v[idx[t + 2]]) > 0.0:
				keep.append_array([idx[t], idx[t + 1], idx[t + 2]])
		a[Mesh.ARRAY_VERTEX] = put
		a[Mesh.ARRAY_INDEX] = keep
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_COLOR] = col
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, src.mesh.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
		_mesh[id] = am
	var m := MeshInstance3D.new()
	m.mesh = _mesh[id]
	m.skin = src.skin
	m.material_override = material(kind, 1)
	skel.add_child(m)
	m.skeleton = m.get_path_to(skel)
	_keep(m)


func _dress_phat() -> void:
	# tóc xoắn ốc, nhục kế, dái tai dài, nốt sáng giữa trán
	_worn("phat_dau", "Head", 2, func(st: SurfaceTool) -> void:
		var blue := Color(1, 0, 0)
		var gold := Color(1, 1, 0)
		const N := 330
		for i in N:
			var y := 1.0 - 2.0 * (i + 0.5) / N
			var a := i * 2.39996
			var o := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
			# chân tóc: cao ở trán, thấp dần ra gáy
			if o.y < lerpf(-0.42, 0.50, smoothstep(-0.35, 0.75, o.z)):
				continue
			_ball(st, Vector3(0, 1.712, -0.018) + o * Vector3(0.092, 0.112, 0.112), Vector3.ONE * 0.0135, blue, 6)
		_ball(st, Vector3(0, 1.712, -0.020), Vector3(0.086, 0.106, 0.094), blue, 20)
		for i in 60:
			var y := 1.0 - (i + 0.5) / 60.0
			var a := i * 2.39996
			_ball(st, Vector3(0, 1.818, -0.028) + Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)) * Vector3(0.047, 0.050, 0.047), Vector3.ONE * 0.0115, blue, 6)
		_ball(st, Vector3(0, 1.876, -0.028), Vector3(0.014, 0.020, 0.014), gold, 10)
		_ball(st, Vector3(0, 1.735, 0.094), Vector3.ONE * 0.0075, gold, 8)
		for x: float in [-1.0, 1.0]:
			# mí mắt khép, chỉ hở một đường mảnh
			_ball(st, Vector3(x * 0.0320, 1.7000, 0.0655), Vector3(0.0185, 0.0150, 0.0165), gold, 14)
			_ball(st, Vector3(x * 0.0325, 1.6905, 0.0705), Vector3(0.0165, 0.0016, 0.0120), blue, 12)
			_ball(st, Vector3(x * 0.081, 1.632, -0.016), Vector3(0.010, 0.038, 0.014), gold, 10))
	# chuỗi hạt lớn trước ngực
	_worn("phat_hat", "spine_03", 2, func(st: SurfaceTool) -> void:
		for i in 30:
			var a := TAU * i / 30.0
			var fr := 0.5 + 0.5 * cos(a)
			_ball(st, Vector3(sin(a) * lerpf(0.105, 0.150, fr), lerpf(1.545, 1.285, pow(fr, 1.4)), lerpf(-0.115, 0.158, pow(fr, 0.55))), Vector3.ONE * (0.032 if i == 0 else 0.020), Color(1, 1, 0), 10))
	# cà sa hở vai phải
	_wrap("phat_ca_sa", func(p: Vector3) -> float:
		return minf(minf(p.y - 1.00, 1.535 - p.y - maxf(p.x - 0.12, 0.0) * 0.1), minf(p.x + 0.235 - (p.y - 1.05) * 0.60, 0.40 - p.x)) if absf(p.x) < 0.42 else -1.0,
		0.017, func(p: Vector3) -> float: return sin((p.x * 0.88 - p.y * 0.48) * 95.0 + sin(p.y * 13.0) * 1.3))
	_skirt("phat_vay", 0.215, 0.03)
	_worn("phat_dai", "pelvis", 2, func(st: SurfaceTool) -> void:
		for i in 40:
			var a := TAU * i / 40.0
			_ball(st, Vector3(cos(a) * 0.186, 1.062, sin(a) * 0.150 - 0.012), Vector3(0.017, 0.020, 0.017), Color(1, 1, 0), 6)
		_ball(st, Vector3(0, 1.055, 0.145), Vector3(0.045, 0.045, 0.020), Color(1, 1, 0), 14))
	# ngàn tay xòe sau lưng
	_worn("phat_tay", "spine_03", 2, func(st: SurfaceTool) -> void:
		var hand := (load("res://assets/hero/palm.res") as Mesh).surface_get_arrays(0)
		var hv: PackedVector3Array = hand[Mesh.ARRAY_VERTEX]
		var hn: PackedVector3Array = hand[Mesh.ARRAY_NORMAL]
		var hi: PackedInt32Array = hand[Mesh.ARRAY_INDEX]
		for x: float in [-1.0, 1.0]:
			for i in 15:
				var lay := i % 2
				var a := deg_to_rad(lerpf(8.0, 128.0, i / 14.0)) * x
				var o := Vector3(sin(a), cos(a), 0)
				var far := 0.90 if lay == 0 else 0.70
				var root := Vector3(x * 0.10, 1.36, -0.13 - 0.05 * lay)
				var tip := Vector3(0, 1.40, -0.20 - 0.07 * lay) + o * far
				var bend := root.lerp(tip, 0.48) + Vector3(o.y, -o.x, 0) * x * 0.10
				_horn(st, [[root, 0.052], [bend, 0.043], [tip, 0.024]], 8, 0.0, 0.0, 1.0)
				var way := (tip - bend).normalized()
				var sx := way.cross(Vector3.FORWARD).normalized()
				for q in 12:
					var z := TAU * q / 12.0
					_ball(st, tip - way * 0.045 + (sx * cos(z) + Vector3.FORWARD * sin(z)) * 0.034, Vector3.ONE * 0.0105, Color(1, 1, 0), 6)
				var up := (tip - bend).normalized().lerp(o, 0.6).normalized()
				var b := Basis(up.cross(Vector3.FORWARD).normalized(), up, Vector3.FORWARD).orthonormalized()
				st.set_color(Color(1, 1, 0))
				for k in hi:
					st.set_normal(b * hn[k])
					st.set_uv(Vector2.ZERO)
					st.add_vertex(tip + up * 0.090 + b * (hv[k] * 0.165)))


func _dress_ma() -> void:
	var hair: Node = load("res://assets/char/Hair_Long.gltf").instantiate()
	var h: MeshInstance3D = hair.find_children("*", "MeshInstance3D", true, false)[0]
	h.owner = null
	h.get_parent().remove_child(h)
	hair.free()
	skel.add_child(h)
	h.skeleton = h.get_path_to(skel)
	h.material_override = material(MA, 4)
	_keep(h)
	_worn("ma_sung", "Head", 2, func(st: SurfaceTool) -> void:
		for x: float in [-1.0, 1.0]:
			_horn(st, [[Vector3(x * 0.050, 1.765, 0.035), 0.034], [Vector3(x * 0.135, 1.850, 0.010), 0.032], [Vector3(x * 0.225, 1.955, -0.030), 0.025], [Vector3(x * 0.215, 2.090, 0.010), 0.015], [Vector3(x * 0.140, 2.185, 0.085), 0.001]], 12, 0.09, 1.0)
			_horn(st, [[Vector3(x * 0.080, 1.705, 0.010), 0.016], [Vector3(x * 0.135, 1.700, 0.000), 0.013], [Vector3(x * 0.165, 1.745, 0.020), 0.001]], 8, 0.08, 0.8)
			# nanh
			_horn(st, [[Vector3(x * 0.020, 1.640, 0.082), 0.0045], [Vector3(x * 0.022, 1.657, 0.092), 0.003], [Vector3(x * 0.022, 1.670, 0.092), 0.0003]], 6, 0.0, 0.0))
	for x: float in [-1.0, 1.0]:
		var side := "_l" if x > 0 else "_r"
		_worn("ma_vai" + side, "clavicle" + side, 2, func(st: SurfaceTool) -> void:
			# gai xương đâm ra từ vai
			for k: Array in [[0.115, 0.130, -0.03, 0.024], [0.165, 0.200, -0.05, 0.030], [0.205, 0.150, -0.09, 0.026], [0.150, 0.110, -0.11, 0.020]]:
				var r := Vector3(x * k[0], 1.495, k[2])
				_horn(st, [[r, k[3]], [r + Vector3(x * 0.035, k[1] * 0.5, -0.01), k[3] * 0.72], [r + Vector3(x * 0.030, k[1], 0.02), 0.001]], 8, 0.05, 1.0))
		_worn("ma_tay" + side, "lowerarm" + side, 2, func(st: SurfaceTool) -> void:
			for i in 4:
				var q := Vector3(x * (0.50 + 0.048 * i), 1.488 - 0.002 * i, -0.085)
				_horn(st, [[q, 0.016], [q + Vector3(-x * 0.02, 0.045, -0.03), 0.010], [q + Vector3(-x * 0.055, 0.085, -0.045), 0.001]], 6, 0.0, 1.0))
	_worn("ma_lung", "spine_03", 2, func(st: SurfaceTool) -> void:
		for i in 4:
			var q := Vector3(0, 1.46 - 0.085 * i, -0.135 + 0.012 * i)
			_horn(st, [[q, 0.026], [q + Vector3(0, 0.05, -0.08), 0.017], [q + Vector3(0, 0.13, -0.13), 0.001]], 8, 0.05, 1.0))
	_worn("ma_dai", "pelvis", 2, func(st: SurfaceTool) -> void:
		for i in 26:
			var a := TAU * i / 26.0
			_ball(st, Vector3(cos(a) * 0.186, 1.060, sin(a) * 0.150 - 0.012), Vector3(0.020, 0.032, 0.020), Color(0.7, 0, 0), 6)
		_ball(st, Vector3(0, 1.045, 0.146), Vector3(0.052, 0.060, 0.026), Color(1, 0.55, 0), 14))
	_skirt("ma_vay", 0.250, 0.05)


func _dress_tien() -> void:
	# hai dải lụa vòng qua sau lưng, bay ngược lên trên đầu
	_worn("tien_lua", "spine_03", 3, func(st: SurfaceTool) -> void:
		for b: Array in [[[Vector3(-0.98, 0.42, 0.10), Vector3(-0.66, 0.92, 0.16), Vector3(-0.50, 1.42, -0.18), Vector3(-0.62, 1.95, -0.34), Vector3(0.0, 2.34, -0.42), Vector3(0.62, 1.95, -0.34), Vector3(0.50, 1.42, -0.18), Vector3(0.66, 0.92, 0.16), Vector3(0.98, 0.42, 0.10)], 0.060],
				[[Vector3(-1.10, 1.52, -0.30), Vector3(-0.72, 1.10, -0.24), Vector3(-0.34, 1.02, -0.22), Vector3(0.0, 0.92, -0.26), Vector3(0.34, 1.02, -0.22), Vector3(0.72, 1.10, -0.24), Vector3(1.10, 1.52, -0.30)], 0.045]]:
			var k: Array = b[0]
			const N := 90
			var at := func(u: float) -> Vector3:
				var f := clampf(u, 0.0, 0.9999) * (k.size() - 1)
				var i := int(f)
				return (k[i] as Vector3).cubic_interpolate(k[i + 1], k[maxi(i - 1, 0)], k[mini(i + 2, k.size() - 1)], f - i)
			var rail := []
			for i in N + 1:
				var u := i / float(N)
				var d := ((at.call(u + 0.01) as Vector3) - (at.call(u - 0.01) as Vector3)).normalized()
				var w := d.cross(Vector3(0.25 * sin(u * 9.0), 0.25, 1.0)).normalized().rotated(d, 0.9 * sin(u * 13.0))
				rail.append([at.call(u), w, d.cross(w)])
			for i in N:
				for j in 4:
					for c: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]:
						var r: Array = rail[c[0]]
						var x: float = c[1] / 2.0 - 1.0
						st.set_normal(((r[2] as Vector3) + (r[1] as Vector3) * x * 0.5).normalized())
						st.set_uv(Vector2(c[1] / 4.0, c[0] / float(N)))
						st.set_color(Color(0.7 + 0.3 * absf(x), 1, 0))
						st.add_vertex(r[0] + r[1] * x * b[1] + r[2] * (1.0 - x * x) * 0.02))
	# vòng mười sáu thanh kiếm xoay sau lưng
	wheel = Node3D.new()
	wheel.position = Vector3(0, 1.42, -0.42)
	add_child(wheel)
	for i in 16:
		var k := MeshInstance3D.new()
		k.mesh = Sword.mesh()
		k.material_override = material(TIEN, 2)
		var a := TAU * i / 16.0
		k.transform = Transform3D(Basis(Vector3.BACK, -a).scaled_local(Vector3(1.5, 0.52, 1.5)), Vector3(sin(a), cos(a), 0) * 0.46)
		wheel.add_child(k)
		_keep(k)


func _process(dt: float) -> void:
	if wheel != null:
		var c := skel.get_bone_global_pose(skel.find_bone("spine_03")).origin
		wheel.position = Vector3(c.x, c.y + 0.10, c.z - 0.44)
		wheel.rotate_object_local(Vector3.BACK, dt * 0.5)
