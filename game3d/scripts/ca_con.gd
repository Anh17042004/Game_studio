class_name CaCon
extends Node3D
## Cá Côn: cá voi cổ đại có khung xương. Hàm dưới rộng, rãnh bụng, vây ngực và đuôi lớn liền thân, viền vây kéo thành dải lụa nước, lưng mang tinh vân.
## Mặt quay về -Z, lưng hướng +Y, dài chừng 11,5 đơn vị.

enum {DAU, NGUC, LUNG, HAM = 6, VAY = 7, THUY = 13}      # lưng 4 đốt tới gốc đuôi; mỗi vây ngực 3 xương; mỗi thùy đuôi 2 xương
const BONES := 17
enum {DA, VAY_THIT, MIENG, SUNG_HAM, MAT, GAI, LUA}       # loại bề mặt
const JOINT: Array[float] = [-1.5, 0.7, 2.0, 3.1, 4.2]     # chỗ uốn dọc thân
const JAW := Vector3(0, 0.02, -1.95)
const ARM: Array[Vector3] = [Vector3(1.30, -0.36, -1.0), Vector3(2.65, -0.66, -0.60), Vector3(3.90, -1.0, 0.15)]
const LOBE: Array[Vector3] = [Vector3(0.30, 0.18, 4.9), Vector3(1.55, 0.22, 5.4)]
# mặt cắt thân: z, tâm y, nửa rộng, cao trên, cao dưới. Từ mõm tới gốc đuôi
const TRUNK := [[-5.24, 0.10, 0.03, 0.02, 0.02], [-5.14, 0.13, 0.34, 0.12, 0.05], [-4.80, 0.20, 0.72, 0.25, 0.09], [-4.20, 0.29, 1.04, 0.40, 0.13], [-3.50, 0.35, 1.27, 0.58, 0.18], [-2.85, 0.37, 1.41, 0.76, 0.26], [-2.35, 0.34, 1.50, 0.90, 0.60], [-1.85, 0.28, 1.56, 1.01, 1.10], [-1.20, 0.20, 1.60, 1.11, 1.29], [-0.40, 0.12, 1.55, 1.14, 1.24], [0.50, 0.08, 1.38, 1.07, 1.06],
	[1.40, 0.06, 1.10, 0.92, 0.84], [2.30, 0.08, 0.78, 0.74, 0.62], [3.10, 0.12, 0.50, 0.56, 0.46], [3.80, 0.16, 0.31, 0.40, 0.33], [4.40, 0.18, 0.21, 0.26, 0.22], [4.90, 0.18, 0.14, 0.13, 0.11], [5.20, 0.18, 0.02, 0.02, 0.02]]
# hàm dưới: z, cao vành môi, nửa rộng, độ sâu
const CHIN := [[-5.34, 0.10, 0.05, 0.05], [-5.24, 0.12, 0.42, 0.24], [-4.88, 0.17, 0.86, 0.50], [-4.25, 0.25, 1.20, 0.80], [-3.50, 0.29, 1.43, 1.05], [-2.85, 0.22, 1.54, 1.22], [-2.35, 0.08, 1.56, 1.22], [-1.95, 0.0, 1.52, 1.12], [-1.50, -0.02, 1.42, 0.92], [-0.95, -0.02, 1.25, 0.70]]

static var _mesh: ArrayMesh
var sk := Skeleton3D.new()
var body := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var eyes: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var maw := Vector3.ZERO
var tips: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]     # chóp hai vây ngực, hai thùy đuôi


func _init(noise: Texture2D) -> void:
	var skin := Skin.new()
	skin.set_bind_count(BONES)
	for i in BONES:
		sk.add_bone("x%d" % i)
		skin.set_bind_bone(i, i)
		skin.set_bind_pose(i, Transform3D.IDENTITY)
	warm()
	mat.shader = load("res://shaders/ca_con.gdshader")
	mat.set_shader_parameter("noise", noise)
	body.mesh = _mesh
	body.skin = skin
	body.material_override = mat
	body.custom_aabb = AABB(Vector3.ONE * -9.0, Vector3.ONE * 18.0)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.sorting_offset = -80.0
	add_child(sk)
	sk.add_child(body)
	body.skeleton = NodePath("..")
	pose({})


static func warm() -> void:
	if _mesh == null:
		_mesh = _build()


func fade(k: float) -> void:
	mat.set_shader_parameter("fade", k)


func power(k: float) -> void:
	mat.set_shader_parameter("power", k)


func fill(k: float) -> void:
	mat.set_shader_parameter("fill", k)


func moon(d: Vector3) -> void:
	mat.set_shader_parameter("moon", d.normalized())


static func _about(p: Vector3, b: Basis) -> Transform3D:
	return Transform3D(b, p - b * p)


## ph: pha bơi; swim: biên độ; arch: cong lưng (dương là ưỡn, đầu và đuôi vểnh); bow: đầu ngẩng; bank: thân uốn ngang; open: há miệng;
## row: vây ngực dang lên (dương) hay ép xuống; sweep: vây khép về sau.
func pose(o: Dictionary) -> void:
	var ph: float = o.get("ph", 0.0)
	var swim: float = o.get("swim", 0.5)
	var arch: float = o.get("arch", 0.0)
	var bank: float = o.get("bank", 0.0)
	var open: float = o.get("open", 0.0)
	var base := Transform3D(Basis.IDENTITY, Vector3(0, sin(ph) * 0.10 * swim, 0))
	sk.set_bone_pose(NGUC, base)
	var x := base * _about(Vector3(0, 0.1, JOINT[0]), Basis(Vector3.UP, bank * 0.22) * Basis(Vector3.RIGHT, arch * 0.20 + float(o.get("bow", 0.0)) + sin(ph + 1.2) * 0.07 * swim))
	sk.set_bone_pose(DAU, x)
	sk.set_bone_pose(HAM, x * _about(JAW, Basis(Vector3.RIGHT, -0.52 * open)))
	eyes = [x * Vector3(-1.44, 0.47, -2.62), x * Vector3(1.44, 0.47, -2.62)]
	maw = x * Vector3(0, -0.2, -4.4)
	var y := base
	for i in 4:
		y = y * _about(Vector3(0, 0.14, JOINT[i + 1]), Basis(Vector3.UP, -bank * 0.20) * Basis(Vector3.RIGHT, -arch * [0.16, 0.22, 0.26, 0.24][i] + sin(ph - 0.7 * (i + 1)) * [0.10, 0.17, 0.24, 0.30][i] * swim))
		sk.set_bone_pose(LUNG + i, y)
	for side in 2:
		var sx := -1.0 if side == 0 else 1.0
		var m := Vector3(sx, 1, 1)
		var z := base
		for i in 3:
			var up: float = float(o.get("row", 0.0)) * [0.55, 0.28, 0.22][i] + sin(ph * 0.5 - i * 0.8) * [0.10, 0.12, 0.16][i]
			z = z * _about(ARM[i] * m, Basis(Vector3.BACK, sx * up) * Basis(Vector3.UP, -sx * float(o.get("sweep", 0.0)) * [0.55, 0.22, 0.18][i]))
			sk.set_bone_pose(VAY + side * 3 + i, z)
		tips[side] = z * (Vector3(5.1, -1.27, 1.25) * m)
		z = y
		for i in 2:
			z = z * _about(LOBE[i] * m, Basis(Vector3.RIGHT, sin(ph - 3.3 - i * 0.7) * [0.14, 0.30][i] * swim) * Basis(Vector3.BACK, sx * (0.10 + sin(ph - 3.8 - i * 0.7) * 0.16 * swim)))
			sk.set_bone_pose(THUY + side * 2 + i, z)
		tips[2 + side] = z * (Vector3(3.1, 0.35, 6.6) * m)


# ---------- dựng khối ----------

## Gom lưới. COLOR = loại/10, sáng dọc khối, ngẫu nhiên, phụ; UV = toạ độ riêng của từng loại; UV2 = x, y lúc nghỉ.
class Luoi:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var bo := PackedInt32Array()
	var we := PackedFloat32Array()
	var ix := PackedInt32Array()

	func put(p: Vector3, kind: int, g: float, r: float, a: float, t: Vector2, w: Array) -> void:
		v.append(p)
		c.append(Color(kind * 0.1, g, r, a))
		uv.append(t)
		uv2.append(Vector2(p.x, p.y))
		for i in 4:
			bo.append(int(w[i * 2]) if i * 2 < w.size() else 0)
			we.append(float(w[i * 2 + 1]) if i * 2 < w.size() else 0.0)

	## Khép một mảng rows×cols vừa đặt; core(hàng) là điểm trong lòng khối để biết mặt nào quay ra ngoài.
	func close(o: int, rows: int, cols: int, core: Callable, weld := false) -> void:
		var i0 := ix.size()
		for j in rows - 1:
			for i in cols - 1:
				var p := o + j * cols + i
				for k: int in [p, p + cols, p + cols + 1, p, p + cols + 1, p + 1]:
					ix.append(k)
		n.resize(v.size())
		for k in range(i0, ix.size(), 3):
			var f := (v[ix[k + 2]] - v[ix[k]]).cross(v[ix[k + 1]] - v[ix[k]])
			for q in 3:
				n[ix[k + q]] += f
		var score := 0.0
		for j in rows:
			if weld:
				var a := o + j * cols
				var s := n[a] + n[a + cols - 1]
				n[a] = s
				n[a + cols - 1] = s
			var at: Vector3 = core.call(j)
			for i in cols:
				var p := o + j * cols + i
				n[p] = n[p].normalized() if n[p].length_squared() > 0.0 else Vector3.UP
				score += n[p].dot((v[p] - at).normalized())
		if score < 0.0:
			for p in range(o, v.size()):
				n[p] = -n[p]

	func mesh() -> ArrayMesh:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_TEX_UV2] = uv2
		a[Mesh.ARRAY_BONES] = bo
		a[Mesh.ARRAY_WEIGHTS] = we
		a[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return m


static func _mix(t: Array, k: float, j: int) -> float:
	var i := clampi(int(k), 0, t.size() - 2)
	return cubic_interpolate(t[i][j], t[i + 1][j], t[maxi(i - 1, 0)][j], t[mini(i + 2, t.size() - 1)][j], k - i)


## Xương dọc thân tại z.
static func _bone(z: float) -> Array:
	for i in 5:
		if z < JOINT[i] + 0.55:
			var t := smoothstep(JOINT[i] - 0.55, JOINT[i] + 0.55, z)
			return [i, 1.0 - t, i + 1, t]
	return [5, 1.0]


## Điểm trên da thân: k là chỉ số mặt cắt, a là góc (0 đỉnh lưng, ±PI đáy bụng).
static func _hide(k: float, a: float) -> Vector3:
	var y := _mix(TRUNK, k, 1)
	var up := cos(a)
	# sống lưng hơi gồ, sườn đầy
	var h := (_mix(TRUNK, k, 3) if up > 0.0 else _mix(TRUNK, k, 4)) * up
	var w := maxf(_mix(TRUNK, k, 2), 0.01) * signf(sin(a)) * pow(absf(sin(a)), 0.86)
	return Vector3(w, y + h + 0.05 * exp(-a * a * 30.0) * smoothstep(4.0, 7.0, k), _mix(TRUNK, k, 0))


static func _near(z: float) -> float:
	for i in TRUNK.size() - 1:
		if z <= TRUNK[i + 1][0]:
			return i + (z - TRUNK[i][0]) / (TRUNK[i + 1][0] - TRUNK[i][0])
	return TRUNK.size() - 1.0


static func _build() -> ArrayMesh:
	var h := Luoi.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	const RING := 65
	# ---- thân ----
	var o := h.v.size()
	var rows := (TRUNK.size() - 1) * 6 + 1
	for j in rows:
		var k := j / 6.0
		for i in RING:
			var a := (i / float(RING - 1) - 0.5) * TAU
			var p := _hide(k, a)
			h.put(p, DA, 0.0, 0.0, 0.0, Vector2(p.z, a), _bone(p.z))
	h.close(o, rows, RING, func(j: int) -> Vector3: return Vector3(0, _mix(TRUNK, j / 6.0, 1), _mix(TRUNK, j / 6.0, 0)), true)
	# ---- hàm dưới: vỏ ngoài và lòng miệng ----
	rows = (CHIN.size() - 1) * 6 + 1
	var hold := func(z: float) -> Array:
		var t := smoothstep(-2.5, -1.6, z)
		return [HAM, 1.0 - t, NGUC, t]
	for inner in 2:
		o = h.v.size()
		const HALF := 42                  # hai nửa trái phải, cột giữa nhân đôi để rãnh cằm không bị dồn
		for j in rows:
			var k := maxf(j / 6.0, 1.0 * inner)
			var w := maxf(_mix(CHIN, k, 2), 0.01)
			var d := maxf(_mix(CHIN, k, 3), 0.01)
			var rim := _mix(CHIN, k, 1)
			var z := _mix(CHIN, k, 0)
			for i in HALF:
				var a := ((i / 20.0 - 1.0) if i < 21 else (i - 21) / 20.0) * PI * 0.5          # -PI/2..PI/2 quanh đáy
				var sx := signf(sin(a)) * pow(absf(sin(a)), 0.80)
				var p := Vector3(w * sx, rim - d * cos(a), z)
				if inner == 1:
					p = Vector3((w - 0.09) * sx, rim + 0.015 - d * 0.70 * cos(a), z)
				# góc quanh thân tính như da bụng, để rãnh bụng nối liền từ cằm xuống
				h.put(p, MIENG if inner else DA, k / (CHIN.size() - 1.0), 0.0, 1.0, Vector2(z, a if inner else (-PI if i < 21 else PI) - a), hold.call(z))
		h.close(o, rows, HALF, func(j: int) -> Vector3: return Vector3(0, _mix(CHIN, j / 6.0, 1) + (0.0 if inner == 0 else -9.0), _mix(CHIN, j / 6.0, 0)))
		for j in rows:
			var q := o + j * HALF + 20
			h.n[q] = (h.n[q] + h.n[q + 1]).normalized()
			h.n[q + 1] = h.n[q]
	# mép môi bo tròn, dày, chạy dọc vành hàm
	for sx: float in [-1.0, 1.0]:
		var line := []
		for j in 40:
			var k := j / 39.0 * 7.3 + 0.15
			var z := _mix(CHIN, k, 0)
			line.append([Vector3(sx * (_mix(CHIN, k, 2) - 0.045), _mix(CHIN, k, 1) + 0.01, z), 0.075 * (0.45 + 0.55 * smoothstep(0.0, 1.5, k)) * (1.0 - 0.6 * smoothstep(6.4, 7.4, k)) + 0.012, hold.call(z)])
		_rope(h, line, 9, DA, 1.45 * sx)
		# ---- vòm miệng và tấm sừng hàm ----
		line = []
	o = h.v.size()
	for j in 25:
		var z := lerpf(-5.05, -1.9, j / 24.0)
		var k := _near(z)
		for i in 21:
			var a := PI + (i / 20.0 - 0.5) * PI * 0.94
			var p := _hide(k, a)
			h.put(p + Vector3(0, -0.012, 0), MIENG, j / 24.0, 0.0, 0.0, Vector2(z, i / 20.0 - 0.5), [DAU, 1.0])
	h.close(o, 25, 21, func(j: int) -> Vector3: return Vector3(0, 6.0, lerpf(-5.05, -1.9, j / 24.0)))
	for sx: float in [-1.0, 1.0]:
		o = h.v.size()
		for j in 49:
			var z := lerpf(-4.95, -2.30, j / 48.0)
			var p := _hide(_near(z), PI * 0.5 * sx)
			for i in 5:
				var t := i / 4.0
				h.put(Vector3(p.x * (0.91 - 0.10 * t), p.y - 0.04 - (0.30 + 0.42 * sin(j / 48.0 * PI)) * t, z), SUNG_HAM, t, 0.0, 0.0, Vector2(z, t), [DAU, 1.0])
		h.close(o, 49, 5, func(j: int) -> Vector3: return Vector3(0, 0, lerpf(-4.95, -2.30, j / 48.0)))
		_eye(h, sx)
		_fins(h, sx)
	# ---- u sần trên mõm, xếp hàng như cá lưng gù ----
	for j in 9:
		var z := -4.85 + j * 0.30
		for a: float in [0.0, 0.42, -0.42, 1.12, -1.12]:
			if a == 0.0 and j % 2 == 1:
				continue
			var p := _hide(_near(z + absf(a) * 0.12), a)
			_dome(h, p, (p - Vector3(0, _mix(TRUNK, _near(z), 1), p.z)).normalized(), rng.randf_range(0.050, 0.085), [DAU, 1.0], a)
	# ---- vây lưng lớn và hàng gai băng dọc sống ----
	_airfoil(h, [[Vector3(0, 0.95, 0.35), Vector3(0, 0.62, 2.10), 0.15], [Vector3(0, 1.28, 0.70), Vector3(0, 1.00, 2.02), 0.12], [Vector3(0, 1.72, 1.22), Vector3(0, 1.52, 2.14), 0.075], [Vector3(0, 2.10, 1.90), Vector3(0, 1.98, 2.42), 0.035], [Vector3(0, 2.26, 2.52), Vector3(0, 2.24, 2.62), 0.006]], 16, Vector3.RIGHT, VAY_THIT, func(_s: float) -> Array: return [NGUC, 0.35, LUNG, 0.65])
	for j in 15:
		var z := lerpf(-2.1, 0.25, j / 6.0) if j < 7 else lerpf(2.45, 4.35, (j - 7) / 7.0)
		var big := (0.20 + 0.20 * sin((j + 0.6) / 7.2 * PI)) if j < 7 else lerpf(0.42, 0.13, (j - 7) / 7.0)
		var p := _hide(_near(z), 0.0) - Vector3(0, 0.05, 0)
		_airfoil(h, [[p + Vector3(0, 0, -big * 0.55), p + Vector3(0, 0, big * 0.75), big * 0.24], [p + Vector3(0, big * 0.55, big * 0.05), p + Vector3(0, big * 0.45, big * 0.85), big * 0.14], [p + Vector3(0, big * 1.05, big * 1.05), p + Vector3(0, big * 1.03, big * 1.12), 0.004]], 7, Vector3.RIGHT, GAI, func(_s: float) -> Array: return _bone(z))
	# ---- hai sợi râu dài ở mép trên ----
	for sx: float in [-1.0, 1.0]:
		for q in 2:
			var line := []
			var from := _hide(_near(-4.55 + 0.55 * q), 1.35 * sx) - Vector3(sx * 0.06, 0, 0.0)
			for j in 26:
				var t := j / 25.0
				line.append([from + Vector3(sx * (1.15 * sqrt(t) + 0.3 * t), -0.55 * t + 0.25 * sin(t * 5.0), 3.6 * t * (1.0 - 0.25 * q)), lerpf(0.036, 0.004, t) * (0.25 + 0.75 * smoothstep(0.0, 0.10, t)), [DAU, 1.0]])
			_rope(h, line, 6, GAI, 0.0, true)
	return h.mesh()


## Ống mảnh theo đường: [tâm, bán kính, xương].
static func _rope(h: Luoi, line: Array, sides: int, kind: int, ang: float, soft := false) -> void:
	var o := h.v.size()
	for j in line.size():
		var way: Vector3 = ((line[mini(j + 1, line.size() - 1)][0] as Vector3) - line[maxi(j - 1, 0)][0]).normalized()
		var x: Vector3 = way.cross(Vector3.UP).normalized()
		var y: Vector3 = x.cross(way)
		for i in sides + 1:
			var a := TAU * i / sides
			var p: Vector3 = line[j][0] + (x * sin(a) + y * cos(a)) * line[j][1]
			h.put(p, kind, j / (line.size() - 1.0), 1.0 if soft else 0.0, 0.0, Vector2(p.z, ang), line[j][2])
	h.close(o, line.size(), sides + 1, func(j: int) -> Vector3: return line[j][0], true)


static func _dome(h: Luoi, at: Vector3, up: Vector3, r: float, w: Array, ang: float) -> void:
	var x := up.cross(Vector3.BACK).normalized()
	var y := x.cross(up)
	var o := h.v.size()
	for j in 5:
		var b := j / 4.0 * PI * 0.5
		for i in 10:
			var a := TAU * i / 9.0
			var p := at + (x * sin(a) + y * cos(a) * 1.3) * cos(b) * r * 1.45 + up * (sin(b) * r * 0.50 - r * 0.14)
			h.put(p, DA, 0.0, 0.0, 0.0, Vector2(p.z, ang), w)
	h.close(o, 5, 10, func(_j: int) -> Vector3: return at - up * r, true)


## Mắt: hốc da, gờ mày xếch, tròng sáng.
static func _eye(h: Luoi, sx: float) -> void:
	var at := Vector3(1.42 * sx, 0.47, -2.62)
	var out := Vector3(sx, 0.10, -0.26).normalized()
	var x := out.cross(Vector3.UP).normalized()
	var y := x.cross(out)
	var o := h.v.size()
	for j in 9:
		var b := j / 8.0
		for i in 17:
			var a := TAU * i / 16.0
			var d := Vector2(sin(a), cos(a)) * b
			h.put(at + (x * d.x * 1.12 + y * d.y * 0.88) * 0.19 + out * (0.060 + 0.10 * sqrt(1.0 - b * b)), MAT, d.x * 0.5 + 0.5, d.y * 0.5 + 0.5, 0.0, Vector2(at.z, 1.4 * sx), [DAU, 1.0])
	h.close(o, 9, 17, func(_j: int) -> Vector3: return at - out, true)
	for lid: Array in [[1.0, 0.068, 0.27], [-1.0, 0.046, 0.215]]:
		var line := []
		for j in 19:
			var t := j / 18.0
			var a := (t - 0.5) * PI * 1.12
			# mi trên sụp thấp dần về phía mõm nên nhìn dữ
			var q: Vector3 = at + x * sin(a) * 0.245 * lid[0] * sx * -1.0 + y * cos(a) * lid[0] * lid[2] * 0.62 + out * (0.085 + 0.055 * cos(a))
			if lid[0] > 0.0:
				q.y -= 0.105 * smoothstep(0.05, -0.30, q.z - at.z)
			line.append([q, lid[1] * (0.35 + 0.65 * sin(t * PI)), [DAU, 1.0]])
		_rope(h, line, 9, DA, 1.25 * sx)
	# gờ mày kéo dài ra sau
	var brow := []
	for j in 22:
		var t := j / 21.0
		var z := lerpf(-3.65, -1.55, t)
		brow.append([_hide(_near(z), sx * lerpf(1.36, 0.98, smoothstep(0.0, 0.8, t))) - out * 0.03, 0.13 * pow(sin(t * PI), 0.7) + 0.01, _bone(z) if z > -2.1 else [DAU, 1.0]])
	_rope(h, brow, 10, DA, 1.05 * sx)


## Bản dẹt có bề dày: rows = [mép trước, mép sau, nửa dày]; bone(s) theo sải.
static func _airfoil(h: Luoi, rows: Array, sub: int, up: Vector3, kind: int, bone: Callable) -> void:
	const M := 11
	var o := h.v.size()
	var line := []
	var count := (rows.size() - 1) * sub / 2 + 1 if sub > 8 else (rows.size() - 1) * 4 + 1
	for j in count:
		var k := j / (count - 1.0) * (rows.size() - 1)
		var i := clampi(int(k), 0, rows.size() - 2)
		var t := k - i
		var p := []
		for q in 3:
			p.append((rows[i][q] as Vector3).cubic_interpolate(rows[i + 1][q], rows[maxi(i - 1, 0)][q], rows[mini(i + 2, rows.size() - 1)][q], t) if q < 2 else lerpf(rows[i][q], rows[i + 1][q], t))
		line.append(p)
	for j in count:
		var s := j / (count - 1.0)
		for i in M * 2 - 1:
			var t := absf(i - (M - 1)) / (M - 1.0)
			t = pow(t, 1.35)
			var th: float = line[j][2] * 2.35 * sqrt(t) * (1.0 - t) + 0.004 * (1.0 - t)
			var p: Vector3 = (line[j][0] as Vector3).lerp(line[j][1], t) + up * th * (1.0 if i >= M - 1 else -1.0)
			h.put(p, kind, s, 0.0, t, Vector2(s, t), bone.call(s))
	h.close(o, count, M * 2 - 1, func(j: int) -> Vector3: return (line[j][0] as Vector3).lerp(line[j][1], 0.35), true)


static func _fins(h: Luoi, sx: float) -> void:
	var m := Vector3(sx, 1, 1)
	var b := VAY + (0 if sx < 0.0 else 3)
	var c := THUY + (0 if sx < 0.0 else 2)
	# vây ngực dài gần nửa thân, gốc nở rộng cắm sâu trong sườn nên không có khe hở
	var arm := [[Vector3(0.70, -0.24, -2.05), Vector3(0.70, -0.20, 0.25), 0.40], [Vector3(1.42, -0.38, -1.85), Vector3(1.38, -0.33, -0.10), 0.27], [Vector3(2.55, -0.68, -1.50), Vector3(2.45, -0.60, 0.05), 0.17], [Vector3(3.75, -1.00, -0.75), Vector3(3.50, -0.92, 0.65), 0.115], [Vector3(4.72, -1.21, 0.22), Vector3(4.42, -1.14, 1.12), 0.065], [Vector3(5.20, -1.29, 1.18), Vector3(5.08, -1.27, 1.40), 0.012]]
	var hold := func(s: float) -> Array:
		if s < 0.32:
			var t := smoothstep(0.10, 0.32, s)
			return [NGUC, 1.0 - t, b, t]
		if s < 0.60:
			var t := smoothstep(0.36, 0.56, s)
			return [b, 1.0 - t, b + 1, t]
		var t := smoothstep(0.62, 0.84, s)
		return [b + 1, 1.0 - t, b + 2, t]
	var lobe := [[Vector3(0.0, 0.18, 4.05), Vector3(0.0, 0.18, 5.30), 0.17], [Vector3(0.42, 0.18, 4.48), Vector3(0.40, 0.18, 5.42), 0.125], [Vector3(1.25, 0.20, 4.80), Vector3(1.10, 0.20, 5.85), 0.09], [Vector3(2.30, 0.26, 5.40), Vector3(2.02, 0.25, 6.36), 0.06], [Vector3(3.00, 0.32, 6.10), Vector3(2.80, 0.31, 6.68), 0.034], [Vector3(3.26, 0.35, 6.74), Vector3(3.20, 0.35, 6.84), 0.006]]
	var hang := func(s: float) -> Array:
		if s < 0.45:
			var t := smoothstep(0.10, 0.38, s)
			return [5, 1.0 - t, c, t]
		var t := smoothstep(0.45, 0.78, s)
		return [c, 1.0 - t, c + 1, t]
	for q: Array in [[arm, hold, Vector3(0.12, 1, 0.0), 1.9, 0.20], [lobe, hang, Vector3.UP, 2.3, 0.10]]:
		var rows := []
		for r: Array in q[0]:
			rows.append([r[0] * m, r[1] * m, r[2]])
		_airfoil(h, rows, 16, (q[2] as Vector3) * m, VAY_THIT, q[1])
		# viền lụa nước: tấm mỏng kéo dài từ mép sau
		var o := h.v.size()
		for j in 41:
			var s := lerpf(q[4], 1.0, j / 40.0)
			var k := s * (rows.size() - 1)
			var i := clampi(int(k), 0, rows.size() - 2)
			var a := (rows[i][0] as Vector3).cubic_interpolate(rows[i + 1][0], rows[maxi(i - 1, 0)][0], rows[mini(i + 2, rows.size() - 1)][0], k - i)
			var e := (rows[i][1] as Vector3).cubic_interpolate(rows[i + 1][1], rows[maxi(i - 1, 0)][1], rows[mini(i + 2, rows.size() - 1)][1], k - i)
			var way := ((e - a).normalized() * 0.55 + Vector3(sx * 0.32 * s, 0, 1.0)).normalized()
			var long: float = q[3] * (0.40 + 0.60 * smoothstep(0.1, 0.8, s)) * (1.0 - 0.25 * smoothstep(0.9, 1.0, s))
			for i2 in 13:
				var t := i2 / 12.0
				h.put(e.lerp(a, 0.10 * (1.0 - t)) + way * long * t, LUA, s, 0.0 if q[3] < 2.0 else 0.5, t, Vector2(s, t), q[1].call(s))
		h.close(o, 41, 13, func(_j: int) -> Vector3: return Vector3(0, -30, 0))
