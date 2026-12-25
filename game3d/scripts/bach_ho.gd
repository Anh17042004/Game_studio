class_name BachHo
extends Node3D
## Bạch hổ có khung xương: cột sống uốn, chân gập khớp chạm đất thật, vuốt nhấc lên cào, hàm há, đuôi vẫy.
## Mặt quay về -Z, dài chừng 3,3 đơn vị, vai cao 1,5. Dáng đứng lấy theo bảng thời gian KEYS.

enum {HONG, LUNG, NGUC, CO, DAU, HAM, DUOI = 6, CHAN = 12}      # đuôi 6 đốt; mỗi chân 4 xương: trên, dưới, bàn, vuốt
const BONES := 28
const SHOULDER := Vector3(0.285, 1.20, -0.60)
const ELBOW := Vector3(0.31, 0.73, -0.46)
const WRIST := Vector3(0.31, 0.27, -0.60)
const HIP := Vector3(0.23, 1.08, 0.80)
const KNEE := Vector3(0.28, 0.70, 0.50)
const HOCK := Vector3(0.26, 0.34, 0.98)
const HIT: Array[float] = [2.60, 3.42, 4.64]       # ba lần vuốt chạm địch
const LOCK: Array[float] = [1.98, 2.80, 3.80]      # ba lần chọn chỗ cào
const INHALE := 0.95
const ROARS := 1.48
const STRIKE := 0.12
const END := 6.1
static var shells := 2 if OS.has_feature("mobile") else 5      # số lớp lông, điện thoại ít lớp hơn cho nhẹ

# thấp người, nhổm hông, cong lưng, cổ, đầu, hàm, xoay ngực, nghiêng ngực, rồi hai chân trước: x, y, z so với vai, gập bàn, mức nhấc
const STALK := [0.24, 0.0, -0.05, -0.30, 0.22, 0.05, 0.0, 0.0,  0, 0, 0, 0, 0,  0, 0, 0, 0, 0]
const DRAW_IN := [0.0, 0.06, 0.10, 0.02, 0.02, 0.85, 0.0, 0.0,  0, 0, 0, 0, 0,  0, 0, 0, 0, 0]
const ROAR := [0.20, 0.0, -0.10, -0.06, 0.16, 1.05, 0.0, 0.0,  0, 0, 0, 0, 0,  0, 0, 0, 0, 0]
const WIND := [0.14, 0.20, 0.20, -0.20, -0.28, 0.55, -0.34, 0.16,  0, 0, 0, 0, 0,  0.52, 0.62, -0.36, 1.25, 1]
const SWIPE := [0.34, -0.03, -0.24, 0.04, 0.10, 0.80, 0.10, -0.08,  0, 0, 0, 0, 0,  -0.18, -0.48, -0.74, -0.05, 1]
const AFTER := [0.34, -0.06, -0.20, 0.02, 0.12, 0.65, 0.42, -0.18,  0, 0, 0, 0, 0,  -0.70, -0.48, -0.36, -0.35, 1]
const REAR := [0.26, 0.30, 0.26, -0.26, -0.34, 1.0, -0.42, 0.24,  0.24, -0.34, -0.78, 0.15, 1,  0.62, 0.70, -0.34, 1.25, 1]
const POUND := [0.36, -0.03, -0.24, 0.02, 0.05, 1.0, 0.16, -0.10,  0.04, -0.50, -0.70, -0.10, 1,  -0.14, -0.46, -0.78, -0.05, 1]
const SLAM := [0.42, -0.08, -0.24, 0.04, 0.22, 0.85, 0.30, -0.16,  0.04, -0.54, -0.66, -0.12, 1,  -0.48, -0.52, -0.52, -0.25, 1]
const STAND := [0.04, 0.0, 0.0, 0.05, 0.0, 0.05, 0.0, 0.0,  0, 0, 0, 0, 0,  0, 0, 0, 0, 0]
# lúc, dáng, bên vuốt (1 phải, -1 trái), kiểu tới: 0 mềm, 1 bật nhanh dần
const KEYS := [
	[0.0, STALK, 1, 0], [0.90, STALK, 1, 0], [1.22, DRAW_IN, 1, 0], [1.40, DRAW_IN, 1, 0], [1.50, ROAR, 1, 1], [1.96, ROAR, 1, 0],
	[2.32, WIND, 1, 0], [2.48, WIND, 1, 0], [2.60, SWIPE, 1, 1], [2.72, AFTER, 1, 2], [2.88, AFTER, 1, 0],
	[3.20, WIND, -1, 0], [3.30, WIND, -1, 0], [3.42, SWIPE, -1, 1], [3.54, AFTER, -1, 2], [3.72, AFTER, -1, 0],
	[4.20, REAR, 1, 0], [4.51, REAR, 1, 0], [4.64, POUND, 1, 1], [4.72, SLAM, 1, 2], [5.20, SLAM, 1, 0], [5.70, STAND, 1, 0]]

static var _mesh: ArrayMesh
static var _lean: ArrayMesh        # bản ít lớp lông và thưa bờm, cho hổ sống lâu trong cảnh
static var _lean_hair: ArrayMesh
static var light := OS.has_feature("mobile")
static var _cat: ArrayMesh         # thân báo: cơ thon, chân nhỏ, vuốt thu vào, nhiều lớp lông ngắn
static var _cat_far: ArrayMesh
static var _slim := false          # đang nặn báo
var cat := false
static var _far: ArrayMesh         # bản nhìn từ xa
static var _far_hair: ArrayMesh
static var _hair: ArrayMesh
var mane := MeshInstance3D.new()
var shade := MeshInstance3D.new()  # bóng tiếp đất
var sk := Skeleton3D.new()
var body := MeshInstance3D.new()
var walk := 0.0                    # mức bước chân
var gait := 0.0                    # pha bước
var perk := 0.0                    # đuôi vểnh thêm bấy nhiêu
var eyes: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var maw := Vector3.ZERO            # giữa họng
var tips: Array[Array] = [[], []]  # đầu vuốt trái, phải trong toạ độ riêng


func _init(noise: Texture2D, lean := false, leopard := false) -> void:
	cat = leopard
	for i in BONES:
		sk.add_bone("x%d" % i)
	var skin := Skin.new()
	skin.set_bind_count(BONES)
	for i in BONES:
		skin.set_bind_bone(i, i)
		skin.set_bind_pose(i, Transform3D.IDENTITY)
	warm()
	if cat:
		_warm_cat()
	body.mesh = _cat if cat else _lean if lean else _mesh
	body.skin = skin
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/bao_gam.gdshader" if cat else "res://shaders/bach_ho.gdshader")
	mat.set_shader_parameter("noise", noise)
	body.material_override = mat
	var bom := ShaderMaterial.new()
	bom.shader = load("res://shaders/bach_ho_bom.gdshader")
	bom.set_shader_parameter("noise", noise)
	mane.mesh = _lean_hair if lean else _hair
	mane.skin = skin
	mane.material_override = bom
	for n: MeshInstance3D in [body, mane]:
		n.custom_aabb = AABB(Vector3(-3, -1, -4), Vector3(6, 6, 9))
		n.sorting_offset = -80.0
	add_child(sk)
	for n: MeshInstance3D in [body, mane]:
		sk.add_child(n)
		n.skeleton = NodePath("..")
	var dark := ShaderMaterial.new()
	dark.shader = load("res://shaders/bong_chan.gdshader")
	var flat := PlaneMesh.new()
	flat.size = Vector2(3.2, 5.2)
	shade.mesh = flat
	shade.material_override = dark
	shade.position.y = 0.05
	shade.sorting_offset = -90.0
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)
	mane.visible = not cat
	pose(0.0)


static func warm() -> void:
	if _mesh == null:
		_mesh = _build()
		_hair = _build_mane()
		var full := shells
		var full_lean := 0 if OS.has_feature("mobile") else 1
		shells = full_lean
		_lean = _build()
		shells = 0
		_far = _cut(_build() if full_lean > 0 else _lean, 7000)
		_far_hair = _thin(_hair, 9)
		shells = full
		_lean_hair = _thin(_hair, 3 if OS.has_feature("mobile") else 2)


static func _warm_cat() -> void:
	if _cat != null:
		return
	var full := shells
	_slim = true
	shells = 0
	var whole := _build()
	_cat = _furry(_cut(whole, 7000 if light else 14000), 3 if light else 7)      # rút gọn thân trước rồi mới phủ lông: phủ trước thì rút mất cả đầu lẫn chân
	_cat_far = _cut(whole, 5000)
	_slim = false
	shells = full


## Phủ n lớp lông lên một thân đã rút gọn, bỏ những đỉnh không còn dùng.
static func _furry(m: ArrayMesh, n: int) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var to := {}
	var used := PackedInt32Array()
	for i in ix.size():
		if not to.has(ix[i]):
			to[ix[i]] = used.size()
			used.append(ix[i])
		ix[i] = to[ix[i]]
	var all := []
	all.resize(Mesh.ARRAY_MAX)
	for k: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
		var x: Variant = a[k]
		var wide := 4 if k == Mesh.ARRAY_BONES or k == Mesh.ARRAY_WEIGHTS else 1
		var one: Variant = x.duplicate()
		one.resize(used.size() * wide)
		for i in used.size():
			for j in wide:
				one[i * wide + j] = x[used[i] * wide + j]
		var o: Variant = one.duplicate()
		for l in range(1, n + 1):
			if k == Mesh.ARRAY_TEX_UV2:
				for i in used.size():
					one[i] = Vector2(one[i].x, l / float(n))
			o.append_array(one)
		all[k] = o
	var c: PackedColorArray = all[Mesh.ARRAY_COLOR]
	var idx := ix.duplicate()
	for l in range(1, n + 1):
		for i in range(0, ix.size(), 3):
			if minf(c[ix[i]].a, minf(c[ix[i + 1]].a, c[ix[i + 2]].a)) > 0.11:
				for j in 3:
					idx.append(ix[i + j] + used.size() * l)
	all[Mesh.ARRAY_INDEX] = idx
	var r := ArrayMesh.new()
	r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
	return r


## Đổi bản gần và bản xa.
func near(k: bool) -> void:
	if cat:
		body.mesh = _cat if k else _cat_far
		return
	body.mesh = _lean if k else _far
	mane.mesh = _lean_hair if k else _far_hair


## Giảm còn chừng want tam giác, vẫn giữ xương.
static func _cut(m: ArrayMesh, want: int) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(60.0, 25.0, [])
	var best: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in im.get_surface_lod_count(0):
		var l := im.get_surface_lod_indices(0, i)
		if absi(l.size() - want * 3) < absi(best.size() - want * 3):
			best = l
	a[Mesh.ARRAY_INDEX] = best
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return o


## Bỏ bớt sợi bờm: mỗi sợi là một dải liền, cứ n sợi giữ một, sợi còn lại to hơn chút.
static func _thin(m: ArrayMesh, n: int) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var keep := PackedInt32Array()
	var strand := -1
	var last := -1
	for i in range(0, ix.size(), 3):
		var lo := mini(ix[i], mini(ix[i + 1], ix[i + 2]))
		var hi := maxi(ix[i], maxi(ix[i + 1], ix[i + 2]))
		if lo > last:                      # tam giác không dính gì tới sợi trước: sang sợi mới
			strand += 1
		last = maxi(last, hi)
		if strand % n == 0:
			keep.append_array([ix[i], ix[i + 1], ix[i + 2]])
	a[Mesh.ARRAY_INDEX] = keep
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return o


func fade(k: float) -> void:
	body.set_instance_shader_parameter("fade", k)
	mane.set_instance_shader_parameter("fade", k)
	shade.set_instance_shader_parameter("fade", k)


func power(k: float) -> void:
	body.set_instance_shader_parameter("power", k)
	mane.set_instance_shader_parameter("power", k)


## Hướng ánh sáng ngược từ khe mây.
func moon(d: Vector3) -> void:
	for n: MeshInstance3D in [body, mane]:
		(n.material_override as ShaderMaterial).set_shader_parameter("moon", d.normalized())


## Bảng số của dáng tại một lúc: 8 số thân, 5 số chân trái, 5 số chân phải.
func _at(t: float) -> PackedFloat32Array:
	var i := 0
	while i < KEYS.size() - 2 and t >= KEYS[i + 1][0]:
		i += 1
	var a: Array = KEYS[i]
	var b: Array = KEYS[i + 1]
	var k := clampf((t - a[0]) / (b[0] - a[0]), 0.0, 1.0)
	k = [k * k * (3.0 - 2.0 * k), k * k, 1.0 - (1.0 - k) * (1.0 - k)][b[3]]
	var o := PackedFloat32Array()
	for j in 18:
		o.append(lerpf(_side(a, j), _side(b, j), k))
	return o


func _side(key: Array, j: int) -> float:
	var p: Array = key[1]
	if key[2] > 0:
		return p[j]
	if j == 6 or j == 7:
		return -p[j]
	return p[j] if j < 8 else p[(j + 5) if j < 13 else (j - 5)]


static func _about(p: Vector3, b: Basis) -> Transform3D:
	return Transform3D(b, p - b * p)


## Phép dời một đốt xương từ chỗ nghỉ (a0→b0) sang chỗ mới (a1→b1).
static func _bone(a0: Vector3, b0: Vector3, a1: Vector3, b1: Vector3, pole: Vector3) -> Transform3D:
	var r := _axes(b0 - a0, Vector3.BACK)
	var n := _axes(b1 - a1, pole)
	var q := n * r.inverse()
	return Transform3D(q, a1 - q * a0)


static func _axes(d: Vector3, pole: Vector3) -> Basis:
	var y := d.normalized()
	var x := y.cross(pole)
	x = x.normalized() if x.length() > 0.01 else Vector3.RIGHT
	return Basis(x, y, x.cross(y))


## Khớp giữa khi biết hai đầu và độ dài hai đốt.
static func _joint(a: Vector3, b: Vector3, l1: float, l2: float, pole: Vector3) -> Array[Vector3]:
	var d := (b - a).limit_length((l1 + l2) * 0.995)
	var l := maxf(d.length(), absf(l1 - l2) + 0.02)
	var n := d.normalized()
	var x := (l1 * l1 - l2 * l2 + l * l) / (2.0 * l)
	var h := sqrt(maxf(l1 * l1 - x * x, 0.0))
	var out := (pole - n * pole.dot(n)).normalized()
	return [a + n * x + out * h, a + n * l]


## Dựng dáng tại lúc t.
func pose(t: float, clock := -1.0) -> void:
	var v := _at(t)
	if clock >= 0.0:                       # đứng yên một dáng thì hơi thở và đuôi chạy theo đồng hồ riêng
		t = clock
	var breath := sin(t * 5.0) * 0.012
	var tremble := v[5] * sin(t * 62.0) * 0.012           # rung nhẹ khi gầm
	var bob := absf(sin(gait)) * 0.05 * walk
	var hip := Transform3D(Basis.IDENTITY, Vector3(0, -v[0] * 0.8 + bob, v[1] * 0.10)) * _about(Vector3(0, 1.10, 0.85), Basis(Vector3.RIGHT, v[1]))
	var spine := hip * _about(Vector3(0, 1.12, 0.30), Basis(Vector3.RIGHT, v[2] * 0.5) * Basis(Vector3.UP, v[6] * 0.35 + sin(gait) * 0.05 * walk))
	var chest := spine * _about(Vector3(0, 1.12, -0.30), Basis(Vector3.RIGHT, v[2] * 0.5 + breath) * Basis(Vector3.UP, v[6] * 0.65) * Basis(Vector3.BACK, v[7]))
	var neck := chest * _about(Vector3(0, 1.26, -0.85), Basis(Vector3.RIGHT, v[3]) * Basis(Vector3.UP, -v[6] * 0.45))
	var head := neck * _about(Vector3(0, 1.46, -1.16), Basis(Vector3.RIGHT, v[4] + tremble) * Basis(Vector3.UP, -v[6] * 0.45) * Basis(Vector3.BACK, -v[7] * 0.7))
	var jaw := head * _about(Vector3(0, 1.42, -1.36), Basis(Vector3.RIGHT, (-v[5] if not cat else 0.24 - v[5]) * 0.75))
	for i in 6:
		sk.set_bone_pose(i, [hip, spine, chest, neck, head, jaw][i])
	eyes = [head * Vector3(-0.168, 1.660, -1.645), head * Vector3(0.168, 1.660, -1.645)]
	maw = head * Vector3(0, 1.36, -1.60)
	# đuôi: sóng chạy từ gốc tới chóp, gầm thì dựng lên
	var tail := hip
	for i in 6:
		var at := _tail(i)
		tail = tail * _about(at, Basis(Vector3.UP, sin(t * 4.2 - i * 0.75) * 0.20) * Basis(Vector3.RIGHT, 0.05 - v[5] * 0.10 - perk + sin(t * 3.1 - i * 0.6) * 0.08))
		sk.set_bone_pose(DUOI + i, tail)
	for side in 2:
		var sx := -1.0 if side == 0 else 1.0
		var m := Vector3(sx, 1, 1)
		var o := 8 + side * 5
		# chân trước
		var ph := gait + (PI if side == 0 else 0.0)
		var plant := WRIST * m + Vector3(0, maxf(sin(ph), 0.0) * 0.24 * walk, cos(ph) * 0.30 * walk - (0.10 if v[0] > 0.2 else 0.0))
		var top := chest * (SHOULDER * m + Vector3(0, 0.10 * v[o + 4], 0))
		var up := v[o + 4]
		var goal := plant.lerp(top + Vector3(v[o] * sx, v[o + 1], v[o + 2]), up)
		var back := chest.basis * Vector3(sx * 0.7 * up, -0.35 * up, 1.0)
		var j := _joint(top, goal, SHOULDER.distance_to(ELBOW), ELBOW.distance_to(WRIST), back)
		var b := CHAN + side * 4
		sk.set_bone_pose(b, _bone(SHOULDER * m, ELBOW * m, top, j[0], back))
		sk.set_bone_pose(b + 1, _bone(ELBOW * m, WRIST * m, j[0], j[1], back))
		# bàn chân phồng to và vuốt bật dài lúc cào
		var turn := Basis(Vector3.UP, -sx * 0.25 * up) * Basis(Vector3.RIGHT, v[o + 3])
		var big := 1.0 + 0.50 * up
		sk.set_bone_pose(b + 2, Transform3D(turn.scaled(Vector3.ONE * big), j[1] - turn * (WRIST * m) * big))
		var root := Vector3(0.31 * sx, 0.06, -0.86)
		var claw := sk.get_bone_pose(b + 2) * Transform3D(Basis.from_scale(Vector3.ONE * (0.7 + 0.30 * up)), root * (1.0 - (0.7 + 0.30 * up)))
		sk.set_bone_pose(b + 3, claw)
		tips[side].clear()
		for i in 4:
			tips[side].append(claw * _claw_tip(sx, i))
		# chân sau
		var ph2 := ph + PI * 0.5
		var foot := HOCK * m + Vector3(sx * 0.10 * absf(v[1]), maxf(sin(ph2), 0.0) * 0.20 * walk, cos(ph2) * 0.26 * walk)
		top = hip * (HIP * m)
		var front := Vector3(sx * 0.25, 0, -1)
		j = _joint(top, foot, HIP.distance_to(KNEE), KNEE.distance_to(HOCK), front)
		b = CHAN + 8 + side * 4
		sk.set_bone_pose(b, _bone(HIP * m, KNEE * m, top, j[0], Vector3.BACK))
		sk.set_bone_pose(b + 1, _bone(KNEE * m, HOCK * m, j[0], j[1], Vector3.BACK))
		sk.set_bone_pose(b + 2, Transform3D(Basis.IDENTITY, j[1] - HOCK * m))
		sk.set_bone_pose(b + 3, Transform3D(Basis.IDENTITY, j[1] - HOCK * m))


static func _tail(i: int) -> Vector3:
	return [Vector3(0, 1.24, 1.12), Vector3(0, 1.16, 1.42), Vector3(0, 1.02, 1.72), Vector3(0, 0.93, 2.03), Vector3(0, 0.95, 2.34), Vector3(0, 1.08, 2.62), Vector3(0, 1.30, 2.82)][i]


static func _claw_tip(sx: float, i: int) -> Vector3:
	return Vector3(0.31 * sx + (i - 1.5) * 0.078, -0.03, -1.06 + absf(i - 1.5) * 0.03)


# ---------- dựng khối ----------

class Khoi:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var bo := PackedInt32Array()
	var we := PackedFloat32Array()
	var ix := PackedInt32Array()

	func put(p: Vector3, col: Color, w: Array) -> void:
		v.append(p)
		c.append(col)
		for i in 4:
			bo.append(int(w[i * 2]) if i * 2 < w.size() else 0)
			we.append(float(w[i * 2 + 1]) if i * 2 < w.size() else 0.0)

	## Nối các vành: mỗi vành là [tâm, trục ngang, trục dọc, xương]; sơn là hàm (điểm, góc) -> màu.
	func skin(rows: Array, n: int, paint: Callable) -> void:
		var o := v.size()
		for r: Array in rows:
			for i in n:
				var a := TAU * i / n
				var p: Vector3 = r[0] + r[1] * sin(a) + r[2] * cos(a)
				put(p, paint.call(p, a), r[3])
		# trục vành và hướng đi quyết định mặt nào quay ra ngoài
		var flip: bool = (rows[0][1] as Vector3).cross(rows[0][2]).dot(rows[1][0] - rows[0][0]) < 0.0
		for r in rows.size() - 1:
			for i in n:
				var a := o + r * n + i
				var b := o + r * n + (i + 1) % n
				for j: int in ([a, b + n, b, a, a + n, b + n] if flip else [a, b, b + n, a, b + n, a + n]):
					ix.append(j)

	## Khối thường không xương, không lông. UV2.y là độ bay theo gió.
	func plain() -> ArrayMesh:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		var uv := PackedVector2Array()
		var uv2 := PackedVector2Array()
		for i in v.size():
			uv.append(Vector2(v[i].z, v[i].y))
			uv2.append(Vector2(v[i].x, we[i * 4]))
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = _normals()
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_TEX_UV2] = uv2
		a[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return m

	## Có xương, không lớp lông.
	func boned() -> ArrayMesh:
		var a := plain().surface_get_arrays(0)
		a[Mesh.ARRAY_BONES] = bo
		a[Mesh.ARRAY_WEIGHTS] = we
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return m

	func _normals() -> PackedVector3Array:
		var nm := PackedVector3Array()
		nm.resize(v.size())
		for i in range(0, ix.size(), 3):
			var f := (v[ix[i + 2]] - v[ix[i]]).cross(v[ix[i + 1]] - v[ix[i]])
			for k in 3:
				nm[ix[i + k]] += f
		for i in v.size():
			nm[i] = nm[i].normalized() if nm[i].length() > 0.0 else Vector3.UP
		return nm

	func mesh() -> ArrayMesh:
		var nm := PackedVector3Array()
		nm.resize(v.size())
		for i in range(0, ix.size(), 3):
			var f := (v[ix[i + 2]] - v[ix[i]]).cross(v[ix[i + 1]] - v[ix[i]])
			for k in 3:
				nm[ix[i + k]] += f
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		var uv := PackedVector2Array()
		var uv2 := PackedVector2Array()
		for i in v.size():
			nm[i] = nm[i].normalized() if nm[i].length() > 0.0 else Vector3.UP
			uv.append(Vector2(v[i].z, v[i].y))
			uv2.append(Vector2(v[i].x, 0))
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = nm
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_TEX_UV2] = uv2
		a[Mesh.ARRAY_BONES] = bo
		a[Mesh.ARRAY_WEIGHTS] = we
		a[Mesh.ARRAY_INDEX] = ix
		# các lớp lông: chép nguyên khối, chỉ khác số lớp; bỏ mắt, răng, vuốt, miệng
		var hair := PackedInt32Array()
		for i in range(0, ix.size(), 3):
			if minf(c[ix[i]].a, minf(c[ix[i + 1]].a, c[ix[i + 2]].a)) > 0.11:
				hair.append_array([ix[i], ix[i + 1], ix[i + 2]])
		var all := []
		all.resize(Mesh.ARRAY_MAX)
		for k: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
			var x: Variant = a[k].duplicate()
			for l in BachHo.shells:
				x.append_array(a[k])
			all[k] = x
		var idx := ix.duplicate()
		var two := uv2.duplicate()
		for l in range(1, BachHo.shells + 1):
			var o := v.size() * l
			for i in uv2:
				two.append(Vector2(i.x, l / float(BachHo.shells)))
			for i in hair:
				idx.append(i + o)
		all[Mesh.ARRAY_TEX_UV2] = two
		all[Mesh.ARRAY_INDEX] = idx
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
		return m


const FUR := Color(0.84, 0.88, 0.95, 1.0)          # alpha là độ đậm của vằn; 0.02 trở xuống là phát sáng
const BELLY := Color(0.93, 0.96, 1.0, 0.25)
const MOUTH := Color(0.42, 0.05, 0.07, 0.05)
const BONE := Color(0.96, 0.93, 0.84, 0.05)
const GLOW := Color(0.45, 0.85, 1.0, 0.0)


## Làm mềm các hàng số bằng đường cong đi qua từng hàng.
static func _soft(rows: Array, sub: int) -> Array:
	var o := []
	for i in rows.size() - 1:
		for k in sub:
			var t := k / float(sub)
			var r := []
			for j in rows[0].size():
				r.append(cubic_interpolate(rows[i][j], rows[i + 1][j], rows[maxi(i - 1, 0)][j], rows[mini(i + 2, rows.size() - 1)][j], t))
			o.append(r)
	o.append(rows[-1])
	return o


static func _spine_w(z: float) -> Array:
	var k := [[0.80, HONG], [0.25, LUNG], [-0.45, NGUC], [-0.98, CO], [-1.24, DAU]]
	if z >= k[0][0]:
		return [HONG, 1.0]
	for i in 4:
		if z >= k[i + 1][0]:
			var t := smoothstep(0.0, 1.0, (k[i][0] - z) / (k[i][0] - k[i + 1][0]))
			return [k[i][1], 1.0 - t, k[i + 1][1], t]
	return [DAU, 1.0]


## Khối dọc thân: mỗi hàng z, y, nửa rộng, nửa cao; lệch ngang x; xương cố định nếu có.
static func _long(h: Khoi, rows: Array, n: int, paint: Callable, x := 0.0, bone := -1, sub := 3, slant := 0.0) -> void:
	var o := []
	for r: Array in _soft(rows, sub):
		o.append([Vector3(x, r[1], r[0]), Vector3(maxf(r[2], 0.002), slant * r[2], 0), Vector3(0, maxf(r[3], 0.002), 0), _spine_w(r[0]) if bone < 0 else [bone, 1.0]])
	h.skin(o, n, paint)


## Chi: tâm, nửa rộng, nửa sâu, xương.
static func _limb(h: Khoi, thin: Array, n: int, paint: Callable) -> void:
	var rows := _dense(thin, 4)
	var o := []
	var fit := 0.88 if _slim else 1.0
	for i in rows.size():
		rows[i][1] *= fit
		rows[i][2] *= fit
		var d: Vector3 = (rows[mini(i + 1, rows.size() - 1)][0] - rows[maxi(i - 1, 0)][0]).normalized()
		var x := Vector3.RIGHT
		var z := x.cross(d).normalized()
		o.append([rows[i][0], x * -rows[i][1], z * rows[i][2], rows[i][3]])
	h.skin(o, n, paint)


static func _cone(h: Khoi, pts: Array, rad: Array, col: Color, w: Array, n := 6) -> void:
	var o := []
	for i in pts.size():
		var d: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var x := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.BACK).normalized()
		o.append([pts[i], x * rad[i], d.cross(x) * rad[i], w])
	h.skin(o, n, func(_p: Vector3, _a: float) -> Color: return col)


static func _build() -> ArrayMesh:
	var h := Khoi.new()
	var fur := func(p: Vector3, a: float) -> Color:
		return FUR.lerp(BELLY, smoothstep(-0.25, -0.75, cos(a)))
	_long(h, [[1.24, 1.20, 0.02, 0.02], [1.16, 1.20, 0.18, 0.20], [0.92, 1.18, 0.31, 0.32], [0.62, 1.17, 0.285, 0.275], [0.27, 1.185, 0.215, 0.225], [-0.10, 1.115, 0.295, 0.325], [-0.46, 1.09, 0.400, 0.455], [-0.78, 1.18, 0.400, 0.470], [-1.00, 1.33, 0.33, 0.39], [-1.20, 1.45, 0.29, 0.32], [-1.32, 1.52, 0.10, 0.12]], 40, fur, 0.0, -1, 7)
	# đầu: sọ rộng, trán dốc, mõm vuông, mũi hồng, vòm miệng đỏ
	_long(h, [[-1.02, 1.54, 0.08, 0.10], [-1.12, 1.57, 0.31, 0.30], [-1.28, 1.59, 0.345, 0.300], [-1.44, 1.575, 0.330, 0.265], [-1.55, 1.545, 0.268, 0.215], [-1.63, 1.505, 0.196, 0.158], [-1.72, 1.472, 0.172, 0.126], [-1.79, 1.458, 0.150, 0.108], [-1.835, 1.462, 0.078, 0.062], [-1.85, 1.465, 0.004, 0.004]], 40, func(p: Vector3, a: float) -> Color:
		if p.z < -1.42 and cos(a) < -0.80:
			return MOUTH
		return Color(0.93, 0.96, 1.0, 0.12) if p.z < -1.62 or cos(a) < -0.35 else FUR, 0.0, DAU, 7)
	_long(h, [[-1.24, 1.37, 0.06, 0.04], [-1.36, 1.315, 0.24, 0.085], [-1.52, 1.275, 0.205, 0.08], [-1.68, 1.27, 0.160, 0.07], [-1.77, 1.285, 0.09, 0.045], [-1.79, 1.285, 0.004, 0.004]], 16, func(_p: Vector3, a: float) -> Color: return MOUTH if cos(a) > 0.45 else Color(0.93, 0.96, 1.0, 0.12), 0.0, HAM, 5)
	_long(h, [[-1.40, 1.335, 0.01, 0.01], [-1.48, 1.345, 0.095, 0.024], [-1.64, 1.345, 0.075, 0.020], [-1.73, 1.335, 0.01, 0.008]], 10, func(_p: Vector3, _a: float) -> Color: return Color(0.80, 0.32, 0.36, 0.05), 0.0, HAM)
	for sx: float in [-1.0, 1.0]:
		# mắt, tai, nanh, ria, lông má
		_long(h, [[-1.525, 1.662, 0.005, 0.005], [-1.580, 1.662, 0.053, 0.024], [-1.622, 1.659, 0.045, 0.021], [-1.643, 1.654, 0.004, 0.004]], 14, func(_p: Vector3, _a: float) -> Color: return GLOW, sx * 0.170, DAU, 3, sx * 0.36)
		_long(h, [[-1.48, 1.670, 0.01, 0.01], [-1.555, 1.666, 0.074, 0.036], [-1.597, 1.663, 0.064, 0.029], [-1.605, 1.661, 0.01, 0.01]], 10, func(_p: Vector3, _a: float) -> Color: return Color(0.03, 0.03, 0.04, 0.05), sx * 0.171, DAU, 3, sx * 0.36)
		_long(h, [[-1.13, 1.82, 0.01, 0.01], [-1.16, 1.840, 0.080, 0.092], [-1.200, 1.846, 0.070, 0.086], [-1.215, 1.835, 0.040, 0.052], [-1.19, 1.825, 0.01, 0.01]], 18, func(p: Vector3, _a: float) -> Color: return Color(0.035, 0.04, 0.055, 0.10) if p.z > -1.19 else Color(0.62, 0.60, 0.66, 0.10), sx * 0.235, DAU, 4, sx * -0.35)
		_cone(h, [Vector3(sx * 0.105, 1.38, -1.75), Vector3(sx * 0.108, 1.27 if not _slim else 1.33, -1.77), Vector3(sx * 0.10, 1.14 if not _slim else 1.275, -1.735)], [0.036 if not _slim else 0.024, 0.027 if not _slim else 0.016, 0.002], BONE, [DAU, 1.0])
		_cone(h, [Vector3(sx * 0.082, 1.31, -1.70), Vector3(sx * 0.085, 1.39, -1.72), Vector3(sx * 0.082, 1.47, -1.70)], [0.024, 0.017, 0.002], BONE, [HAM, 1.0])
		_long(h, [[-1.40, 1.750, 0.02, 0.01], [-1.50, 1.716, 0.086, 0.030], [-1.59, 1.692, 0.084, 0.027], [-1.655, 1.668, 0.040, 0.016], [-1.665, 1.664, 0.004, 0.004]], 14, func(_p: Vector3, _a: float) -> Color: return FUR, sx * 0.155, DAU, 3, sx * 0.38)
		for i in 4:
			_cone(h, [Vector3(sx * 0.02 * (i + 0.6), 1.36, -1.80 + i * 0.006), Vector3(sx * 0.02 * (i + 0.6), 1.32, -1.80)], [0.012, 0.004], BONE, [DAU, 1.0], 4)
			_cone(h, [Vector3(sx * 0.16, 1.45 - i * 0.022, -1.76 + i * 0.02), Vector3(sx * 0.38, 1.46 - i * 0.05, -1.70 + i * 0.03), Vector3(sx * 0.58, 1.40 - i * 0.08, -1.56 + i * 0.03)], [0.006, 0.004, 0.001] if not _slim else [0.0028, 0.002, 0.0006], Color(1, 1, 1, 0.05), [DAU, 1.0], 3)
		var m := Vector3(sx, 1, 1)
		# chân trước
		var b := CHAN + (0 if sx < 0.0 else 4)
		_limb(h, [
			[Vector3(0.20, 1.44, -0.58) * m, 0.05, 0.08, [NGUC, 0.8, b, 0.2]], [Vector3(0.25, 1.31, -0.59) * m, 0.170, 0.235, [NGUC, 0.55, b, 0.45]], [Vector3(0.285, 1.12, -0.575) * m, 0.185, 0.245, [NGUC, 0.2, b, 0.8]], [Vector3(0.305, 0.94, -0.53) * m, 0.155, 0.185, [b, 1.0]],
			[Vector3(0.31, 0.80, -0.48) * m, 0.122, 0.140, [b, 0.75, b + 1, 0.25]], [Vector3(0.312, 0.70, -0.475) * m, 0.126, 0.142, [b, 0.4, b + 1, 0.6]], [Vector3(0.314, 0.58, -0.51) * m, 0.124, 0.136, [b + 1, 1.0]], [Vector3(0.31, 0.42, -0.555) * m, 0.092, 0.098, [b + 1, 1.0]],
			[Vector3(0.31, 0.28, -0.60) * m, 0.076, 0.080, [b + 1, 0.5, b + 2, 0.5]], [Vector3(0.31, 0.18, -0.63) * m, 0.090, 0.094, [b + 2, 1.0]], [Vector3(0.31, 0.08, -0.65) * m, 0.110, 0.115, [b + 2, 1.0]], [Vector3(0.31, 0.01, -0.66) * m, 0.03, 0.03, [b + 2, 1.0]]], 24, func(_p: Vector3, _a: float) -> Color: return FUR)
		_paw(h, 0.31 * sx, -0.60, 1.0, b + 2, b + 3)
		# chân sau
		b += 8
		_limb(h, [
			[Vector3(0.14, 1.32, 0.84) * m, 0.05, 0.10, [HONG, 0.9, b, 0.1]], [Vector3(0.19, 1.20, 0.82) * m, 0.16, 0.27, [HONG, 0.6, b, 0.4]], [Vector3(0.245, 1.02, 0.74) * m, 0.190, 0.300, [HONG, 0.2, b, 0.8]], [Vector3(0.275, 0.86, 0.63) * m, 0.160, 0.225, [b, 1.0]],
			[Vector3(0.28, 0.73, 0.56) * m, 0.125, 0.165, [b, 0.55, b + 1, 0.45]], [Vector3(0.275, 0.60, 0.68) * m, 0.108, 0.145, [b, 0.12, b + 1, 0.88]], [Vector3(0.265, 0.47, 0.83) * m, 0.072, 0.090, [b + 1, 1.0]],
			[Vector3(0.26, 0.35, 0.955) * m, 0.07, 0.085, [b + 1, 0.5, b + 2, 0.5]], [Vector3(0.26, 0.22, 0.95) * m, 0.07, 0.075, [b + 2, 1.0]], [Vector3(0.26, 0.09, 0.92) * m, 0.09, 0.09, [b + 2, 1.0]], [Vector3(0.26, 0.01, 0.90) * m, 0.03, 0.03, [b + 2, 1.0]]], 24, func(_p: Vector3, _a: float) -> Color: return FUR)
		_paw(h, 0.26 * sx, 0.96, 0.92, b + 2, b + 3)
	# đuôi
	var tr := []
	for i in 13:
		var k := i / 2.0
		var j := mini(int(k), 5)
		var p := _tail(j).lerp(_tail(j + 1), k - j)
		var w := [HONG, 0.5, DUOI, 0.5] if i == 0 else ([DUOI + j, 1.0] if i % 2 == 1 or i == 12 else [DUOI + j - 1, 0.5, DUOI + j, 0.5])
		tr.append([p, lerpf(0.10, 0.062, k / 6.0) if i < 12 else 0.004, lerpf(0.10, 0.062, k / 6.0) if i < 12 else 0.004, w])
	_limb(h, tr, 14, func(p: Vector3, _a: float) -> Color: return FUR if p.z < 2.58 else Color(0.05, 0.05, 0.07, 0.12))
	_muscle(h)
	return h.mesh()


## Bàn chân: mu bàn, bốn ngón tròn, bốn vuốt cong phát sáng.
static func _paw(h: Khoi, x: float, z: float, k: float, bone: int, claw: int) -> void:
	var coat := Color(0.84, 0.88, 0.95, 0.6) if _slim else Color(0.93, 0.96, 1.0, 0.12)
	var white := func(_p: Vector3, _a: float) -> Color: return coat
	if _slim:
		k *= 0.80
	_long(h, [[z + 0.10, 0.09, 0.02, 0.02], [z + 0.05, 0.095, 0.10 * k, 0.085], [z - 0.08, 0.10, 0.145 * k, 0.095], [z - 0.20, 0.085, 0.145 * k, 0.08], [z - 0.27, 0.07, 0.04, 0.03]], 18, white, x, bone, 3)
	for i in 4:
		var tx := x + (i - 1.5) * 0.074 * k
		var far := absf(i - 1.5) * 0.03
		_long(h, [[z - 0.14 + far, 0.07, 0.01, 0.01], [z - 0.19 + far, 0.072, 0.046, 0.062], [z - 0.27 + far, 0.065, 0.046, 0.058], [z - 0.325 + far, 0.055, 0.008, 0.01]], 12, white, tx, bone, 2)
		if _slim:
			continue                       # báo đi thì vuốt thu vào trong
		var cx := x + (i - 1.5) * 0.078 * k
		var cz := z + far
		_talon(h, [Vector3(cx, 0.080, cz - 0.27), Vector3(cx, 0.112, cz - 0.35), Vector3(cx, 0.090, cz - 0.43), Vector3(cx, 0.030, cz - 0.475), Vector3(cx, -0.045, cz - 0.470)], [0.026, 0.030, 0.025, 0.015, 0.001], claw)


# ---------- cơ bắp, xương mặt ----------

static func _near(p: Vector3, a: Vector3, b: Vector3) -> float:
	var d := b - a
	return p.distance_to(a + d * clampf((p - a).dot(d) / d.length_squared(), 0.0, 1.0))


# khối cơ nổi: tâm, bán kính ba chiều, độ cao
const LUMP := [
	[Vector3(0.42, 1.15, -0.62), Vector3(0.16, 0.19, 0.15), 0.062], [Vector3(0.19, 1.50, -0.50), Vector3(0.11, 0.12, 0.17), 0.085], [Vector3(0.43, 0.95, -0.40), Vector3(0.13, 0.16, 0.10), 0.058],
	[Vector3(0.42, 0.63, -0.55), Vector3(0.10, 0.13, 0.10), 0.036], [Vector3(0.17, 0.98, -0.95), Vector3(0.13, 0.17, 0.16), 0.080], [Vector3(0.42, 0.99, 0.58), Vector3(0.16, 0.20, 0.13), 0.075],
	[Vector3(0.26, 1.26, 0.92), Vector3(0.15, 0.15, 0.16), 0.050], [Vector3(0.38, 0.90, 0.90), Vector3(0.14, 0.20, 0.11), 0.066], [Vector3(0.31, 0.58, 0.76), Vector3(0.10, 0.13, 0.10), 0.032],
	[Vector3(0.095, 1.435, -1.785), Vector3(0.065, 0.045, 0.06), 0.024], [Vector3(0.21, 1.29, -1.36), Vector3(0.08, 0.07, 0.10), 0.030], [Vector3(0.17, 1.655, -1.625), Vector3(0.082, 0.046, 0.08), -0.052]]
# rãnh và gờ theo đoạn thẳng: đầu, cuối, bán kính, độ cao
const RIDGE := [
	[Vector3(0.37, 1.34, -0.30), Vector3(0.34, 0.86, -0.26), 0.060, -0.042], [Vector3(0.31, 1.06, 0.34), Vector3(0.28, 0.86, 0.44), 0.090, -0.048], [Vector3(0.0, 1.46, -0.72), Vector3(0.0, 1.42, 0.90), 0.055, -0.034],
	[Vector3(0.45, 1.14, 0.75), Vector3(0.40, 0.76, 0.72), 0.042, -0.048], [Vector3(0.48, 1.12, -0.50), Vector3(0.46, 0.86, -0.51), 0.040, -0.042], [Vector3(0.0, 1.12, -1.08), Vector3(0.0, 0.78, -0.82), 0.052, -0.055], [Vector3(0.44, 0.72, -0.44), Vector3(0.40, 0.44, -0.52), 0.032, -0.022],
	[Vector3(0.28, 1.615, -1.56), Vector3(0.36, 1.52, -1.30), 0.060, 0.048], [Vector3(0.05, 1.735, -1.64), Vector3(0.24, 1.785, -1.50), 0.042, 0.030], [Vector3(0.0, 1.70, -1.60), Vector3(0.0, 1.59, -1.80), 0.055, 0.028],
	[Vector3(0.23, 1.49, -1.62), Vector3(0.31, 1.42, -1.38), 0.050, -0.040]]


## Đẩy bề mặt theo pháp tuyến cho cơ nổi khối, tô sẫm rãnh.
static func _muscle(h: Khoi) -> void:
	var nm := h._normals()
	for i in h.v.size():
		if h.c[i].a <= 0.11:
			continue
		var p := h.v[i]
		var q := Vector3(absf(p.x), p.y, p.z)
		var up := 0.0
		for m: Array in LUMP:
			var d: Vector3 = (q - m[0]) / m[1]
			if d.length_squared() < 6.0:
				up += m[2] * exp(-d.length_squared())
		for m: Array in RIDGE:
			var d := _near(q, m[0], m[1]) / (m[2] as float)
			if d < 2.5:
				up += m[3] * exp(-d * d)
		# xương sườn mờ dưới da, nếp nhăn gầm gừ trên mõm
		up += 0.007 * sin(q.z * 40.0 + q.y * 6.0) * smoothstep(-0.32, -0.16, q.z) * smoothstep(0.40, 0.20, q.z) * smoothstep(0.84, 0.96, q.y) * smoothstep(1.32, 1.18, q.y)
		up += 0.010 * sin(q.y * 95.0 + q.z * 40.0) * smoothstep(-1.60, -1.66, q.z) * smoothstep(-1.82, -1.76, q.z) * smoothstep(1.50, 1.54, q.y) * smoothstep(0.03, 0.06, q.x)
		up *= 1.32 if q.z > -1.1 else 1.0
		if _slim:
			up *= 0.42 if q.z > -1.1 else 0.8
		h.v[i] = p + nm[i] * up
		var c := h.c[i]
		var k := clampf(1.0 + up * 9.0, 0.42, 1.08)
		h.c[i] = Color(c.r * k, c.g * k, c.b * k, c.a)


## Chia nhỏ các vành của chi cho mượt; trọng số xương trộn dần.
static func _dense(rows: Array, sub: int) -> Array:
	var o := []
	for i in rows.size() - 1:
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		var z: Array = rows[maxi(i - 1, 0)]
		var y: Array = rows[mini(i + 2, rows.size() - 1)]
		for k in sub:
			var t := k / float(sub)
			var w := {}
			for j in range(0, a[3].size(), 2):
				w[a[3][j]] = w.get(a[3][j], 0.0) + a[3][j + 1] * (1.0 - t)
			for j in range(0, b[3].size(), 2):
				w[b[3][j]] = w.get(b[3][j], 0.0) + b[3][j + 1] * t
			var l := []
			for j: int in w:
				l.append_array([j, w[j]])
			o.append([(a[0] as Vector3).cubic_interpolate(b[0], z[0], y[0], t), maxf(cubic_interpolate(a[1], b[1], z[1], y[1], t), 0.004), maxf(cubic_interpolate(a[2], b[2], z[2], y[2], t), 0.004), l.slice(0, 8)])
	o.append(rows[-1])
	return o


## Vuốt cong: gốc sừng sẫm, ngọn băng sáng.
static func _talon(h: Khoi, line: Array, rad: Array, bone: int) -> void:
	const M := 10
	var rows := []
	for i in M + 1:
		var f := i / float(M) * (line.size() - 1)
		var j := mini(int(f), line.size() - 2)
		var a: Vector3 = line[j]
		var b: Vector3 = line[j + 1]
		var e: Vector3 = line[mini(j + 2, line.size() - 1)]
		var d := (b - a).lerp(e - b if e != b else b - a, (f - j) * 0.6).normalized()
		var x := Vector3.RIGHT
		var r := lerpf(rad[j], rad[j + 1], f - j)
		rows.append([a.cubic_interpolate(b, line[maxi(j - 1, 0)], e, f - j), x * r * 0.72, d.cross(x) * r * 1.25, [bone, 1.0]])
	var at := h.v.size()
	h.skin(rows, 8, func(_p: Vector3, _a: float) -> Color: return GLOW)
	for i in range(at, h.v.size()):
		var k := float((i - at) / 8) / M
		h.c[i] = Color(Color(0.20, 0.22, 0.26).lerp(Color(0.80, 0.86, 0.92), smoothstep(0.0, 0.6, k)), 0.05) if k < 0.68 else GLOW


## Sợi bờm dẹt gắn xương; x của trọng số thứ hai là độ bay.
static func _wisp(h: Khoi, line: Array, wide: float, a: Color, b: Color, w: Array, curl := 0.0, turn := 0.0) -> void:
	const M := 10
	var c := Curve3D.new()
	c.bake_interval = 0.03
	for i in line.size():
		var p0: Vector3 = line[maxi(i - 1, 0)]
		var p1: Vector3 = line[mini(i + 1, line.size() - 1)]
		var d := (p1 - p0).normalized() / 3.0
		c.add_point(line[i], -d * p0.distance_to(line[i]), d * p1.distance_to(line[i]))
	var full := c.get_baked_length()
	var rows := []
	for i in M + 1:
		var k := i / float(M)
		var p := c.sample_baked(full * k, true)
		var d := (c.sample_baked(minf(full * k + 0.02, full), true) - c.sample_baked(maxf(full * k - 0.02, 0.0), true)).normalized()
		var x := d.cross(Vector3(p.x, p.y - 1.1, 0.01).normalized())
		x = x.normalized() if x.length() > 0.05 else Vector3.RIGHT
		var bend := curl * k * k * full
		p += (x * sin(turn + k * 5.2) + d.cross(x) * cos(turn * 1.7 + k * 4.4) * 0.7) * bend
		var r := wide * maxf(pow(1.0 - k, 0.75) * smoothstep(-0.25, 0.18, k), 0.015)
		rows.append([p, x * r, d.cross(x) * r * 0.10, w])
	var at := h.v.size()
	h.skin(rows, 4, func(_p: Vector3, _a: float) -> Color: return a)
	for i in range(at, h.v.size()):
		var k := float((i - at) / 4) / M
		h.c[i] = Color(a.lerp(b, smoothstep(0.0, 0.55, k)), k)


## Bờm cổ, lông má, chùm khuỷu chân, chóp đuôi.
static func _build_mane() -> ArrayMesh:
	var h := Khoi.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var root := Color(0.62, 0.67, 0.76)
	var white := Color(0.97, 0.99, 1.0)
	var ink := Color(0.030, 0.036, 0.052)
	for i in 620:
		var a := rng.randf_range(-2.5, 2.5)
		var z := rng.randf_range(-1.24, lerpf(-0.98, -0.58, smoothstep(1.7, 0.3, absf(a))))
		var out := Vector3(sin(a), cos(a), 0)
		var mid := Vector3(0, lerpf(1.50, 1.22, smoothstep(-1.22, -0.70, z)), z)
		var o := mid + out * Vector3(0.31, 0.33, 0) * lerpf(0.98, 1.10, smoothstep(-1.22, -0.70, z))
		var top := smoothstep(1.4, 0.3, absf(a))
		var l := rng.randf_range(0.13, 0.32) * (1.0 + 0.75 * top)
		var j := rng.randf_range(-0.10, 0.10)
		var dark := sin(z * 34.0 + absf(a) * 2.0) > 0.45
		_wisp(h, [o - out * 0.05, o + (out * 0.22 + Vector3(j, 0, 0.30)) * l, o + (out * 0.34 + Vector3(j, -0.10 * (1.0 - top), 0.85)) * l, o + (out * 0.42 + Vector3(-j, -0.16 * (1.0 - top) + 0.10 * top, 1.45)) * l], rng.randf_range(0.012, 0.027), ink if dark else root, ink.lightened(0.10) if dark else white, _spine_w(z), rng.randf_range(0.05, 0.17), sin(z * 9.0 + a * 3.0) * 2.0 + rng.randf_range(-0.7, 0.7))
	for sx: float in [-1.0, 1.0]:
		var m := Vector3(sx, 1, 1)
		var b := CHAN + (0 if sx < 0.0 else 4)
		# lông má vuốt nhọn xuống dưới ra sau cho mặt góc cạnh
		for i in 96:
			var a := lerpf(1.10, 2.55, fmod(i * 0.618, 1.0))
			var o := Vector3(sin(a) * 0.335, 1.57 + cos(a) * 0.29, -1.30 + 0.12 * fmod(i * 0.382, 1.0))
			var l := 0.20 + 0.15 * fmod(i * 0.27, 1.0)
			var dark := i % 5 == 0
			_wisp(h, [o * m, (o + Vector3(0.22 * sin(a), -0.10, 0.18) * l) * m, (o + Vector3(0.42 * sin(a), -0.42, 0.52) * l) * m, (o + Vector3(0.40 * sin(a), -0.86, 0.86) * l) * m], 0.013 + 0.010 * fmod(i * 0.71, 1.0), ink if dark else root.lightened(0.2), ink.lightened(0.08) if dark else white, [DAU, 1.0], 0.04 + 0.09 * fmod(i * 0.43, 1.0), i * 0.9)
		# chùm lông sau khuỷu trước và khoeo sau
		for i in 40:
			var k := fmod(i * 0.618, 1.0)
			var y := lerpf(0.80, 0.44, k)
			var o := Vector3(0.31 + 0.05 * sin(i * 2.4), y, lerpf(-0.38, -0.45, k))
			var l := lerpf(0.34, 0.18, k) * (0.65 + 0.5 * fmod(i * 0.37, 1.0))
			_wisp(h, [o * m, (o + Vector3(0.05, -0.06, 0.34) * l) * m, (o + Vector3(0.10 * sin(i * 1.7), -0.10, 0.85) * l) * m, (o + Vector3(0.14 * sin(i * 1.7), -0.02, 1.30) * l) * m], 0.010 + 0.010 * fmod(i * 0.53, 1.0), root, white, [b, 0.4, b + 1, 0.6], 0.14, i * 1.3)
			y = lerpf(0.52, 0.26, k)
			o = Vector3(0.26 + 0.04 * sin(i * 2.4), y, lerpf(0.90, 1.02, k))
			l = lerpf(0.32, 0.18, k) * (0.65 + 0.5 * fmod(i * 0.37, 1.0))
			_wisp(h, [o * m, (o + Vector3(0.05, 0.02, 0.34) * l) * m, (o + Vector3(0.10 * sin(i * 1.7), 0.05, 0.85) * l) * m, (o + Vector3(0.14 * sin(i * 1.7), 0.16, 1.25) * l) * m], 0.010 + 0.010 * fmod(i * 0.53, 1.0), root, white, [b + 9, 1.0], 0.14, i * 1.3)
	# chòm cằm và chóp đuôi
	for i in 30:
		var o := Vector3(rng.randf_range(-0.08, 0.08), 1.22, rng.randf_range(-1.72, -1.52))
		var l := rng.randf_range(0.14, 0.26)
		_wisp(h, [o, o + Vector3(o.x * 0.6, -0.34 * l, 0.05 * l), o + Vector3(o.x, -0.78 * l, 0.30 * l), o + Vector3(o.x * 0.6, -1.1 * l, 0.75 * l)], rng.randf_range(0.009, 0.016), root.lightened(0.2), white, [HAM, 1.0], 0.12, i * 1.1)
	for i in 130:
		var a := i * 2.4
		var k := i / 130.0
		var p := _tail(5).lerp(_tail(6), k)
		var out := Vector3(cos(a), sin(a) * 0.8, sin(a) * -0.5)
		var l := rng.randf_range(0.20, 0.44)
		_wisp(h, [p, p + (out * 0.26 + Vector3(0, 0.20, 0.26)) * l, p + (out * 0.30 + Vector3(0, 0.55, 0.62)) * l, p + (out * 0.08 + Vector3(0, 1.10, 0.78)) * l], rng.randf_range(0.012, 0.024), ink, ink.lightened(0.10) if i % 7 else root, [DUOI + 5, 1.0], 0.10, a)
	return h.boned()
