class_name DaiBang
extends Node3D
## Chim Bằng: đại bàng khổng lồ có khung xương. Vai rộng, ngực dày, cổ khỏe, mỏ khoằm, vuốt lớn; cánh chữ M dày ba tầng lông, đuôi quạt ngắn, ba dải lụa gió.
## Mặt quay về -Z, lưng hướng +Y, sải cánh chừng 17 đơn vị. Lông dựng bằng PhuongHoang.Long.

enum {MINH, NGUC, CO = 2, DAU = 4, HAM, CANH = 6, DUOI = 12, CHAN = 13}      # cổ 2 đốt; mỗi cánh 3 xương; mỗi chân 3 xương
const BONES := 19
const S := Vector3(0.50, 0.26, -0.70)
const E := Vector3(1.95, 0.52, 0.02)
const W := Vector3(3.55, 0.60, -1.02)
const H := Vector3(4.70, 0.56, -0.70)
const NECK: Array[Vector3] = [Vector3(0, 0.05, -1.10), Vector3(0, 0.24, -1.60)]
const SKULL := Vector3(0, 0.40, -1.98)
const HIP := Vector3(0.40, -0.40, 0.50)
const ANKLE := Vector3(0.47, -1.18, 0.92)
const FOOT := Vector3(0.50, -1.92, 0.52)
const DA := 0.0                    # loại bề mặt
const LONG_NHO := 0.2
const LONG_CANH := 0.4
const LUA := 0.6
const CHAN_SUNG := 0.72
const MO := 0.8
const MAT := 1.0
# trục thân: z, y, nửa rộng, nửa cao, xương chính
const TRUNK := [[1.75, 0.10, 0.05, 0.05, MINH], [1.45, 0.10, 0.27, 0.17, MINH], [1.02, 0.07, 0.46, 0.36, MINH], [0.48, 0.02, 0.64, 0.56, MINH], [-0.08, -0.05, 0.79, 0.74, NGUC], [-0.62, -0.07, 0.86, 0.82, NGUC], [-1.10, 0.01, 0.76, 0.73, NGUC], [-1.48, 0.15, 0.56, 0.56, CO], [-1.80, 0.29, 0.435, 0.44, CO + 1], [-2.10, 0.40, 0.375, 0.385, DAU], [-2.40, 0.455, 0.355, 0.345, DAU], [-2.66, 0.435, 0.235, 0.215, DAU], [-2.82, 0.42, 0.11, 0.11, DAU], [-2.90, 0.41, 0.02, 0.02, DAU]]

static var _mesh: ArrayMesh
var sk := Skeleton3D.new()
var body := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var eyes: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var maw := Vector3.ZERO
var hands: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var claws: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


func _init(noise: Texture2D) -> void:
	var skin := Skin.new()
	skin.set_bind_count(BONES)
	for i in BONES:
		sk.add_bone("x%d" % i)
		skin.set_bind_bone(i, i)
		skin.set_bind_pose(i, Transform3D.IDENTITY)
	warm()
	mat.shader = load("res://shaders/dai_bang.gdshader")
	mat.set_shader_parameter("noise", noise)
	body.mesh = _mesh
	body.skin = skin
	body.material_override = mat
	body.custom_aabb = AABB(Vector3.ONE * -12.0, Vector3.ONE * 24.0)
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


## Lôi quang chạy dọc rìa lông.
func power(k: float) -> void:
	mat.set_shader_parameter("power", k)


func fill(k: float) -> void:
	mat.set_shader_parameter("fill", k)


func moon(d: Vector3) -> void:
	mat.set_shader_parameter("moon", d.normalized())


static func _about(p: Vector3, b: Basis) -> Transform3D:
	return Transform3D(b, p - b * p)


## ph: pha vỗ; beat: biên độ; lift: nâng cánh; fold: cụp cánh 0..1; row: cánh quạt ra trước; bend: đầu cúi (khi thân dựng); nod, turn: gật, quay;
## open: há mỏ; tuck: chân gập sát bụng 1, vươn vuốt ra trước 0; fan: đuôi chúc xuống.
func pose(o: Dictionary) -> void:
	var ph: float = o.get("ph", 0.0)
	var beat: float = o.get("beat", 0.0)
	var lift: float = o.get("lift", 0.10)
	var fold: float = o.get("fold", 0.0)
	var bend: float = o.get("bend", 0.0)
	var turn: float = o.get("turn", 0.0)
	var base := Transform3D(Basis.IDENTITY, Vector3(0, -sin(ph) * 0.24 * beat, 0))
	sk.set_bone_pose(MINH, base)
	var chest := base * _about(Vector3(0, 0, 0.2), Basis(Vector3.RIGHT, sin(ph - 0.5) * 0.06 * beat))
	sk.set_bone_pose(NGUC, chest)
	var x := chest
	for i in 2:
		x = x * _about(NECK[i], Basis(Vector3.UP, turn * 0.28) * Basis(Vector3.RIGHT, -bend * [0.34, 0.36][i] + sin(ph - 0.6 * i) * 0.04))
		sk.set_bone_pose(CO + i, x)
	x = x * _about(SKULL, Basis(Vector3.UP, turn * 0.44) * Basis(Vector3.RIGHT, -bend * 0.30 + float(o.get("nod", 0.0))) * Basis.from_scale(Vector3.ONE * 1.12))
	sk.set_bone_pose(DAU, x)
	sk.set_bone_pose(HAM, x * _about(Vector3(0, 0.30, -2.55), Basis(Vector3.RIGHT, -0.60 * float(o.get("open", 0.0)))))
	eyes = [x * Vector3(-0.32, 0.53, -2.58), x * Vector3(0.32, 0.53, -2.58)]
	maw = x * Vector3(0, 0.33, -3.1)
	sk.set_bone_pose(DUOI, base * _about(Vector3(0, 0.1, 1.35), Basis(Vector3.RIGHT, float(o.get("fan", 0.0)) + sin(ph - 1.2) * 0.12 * beat)))
	for side in 2:
		var sx := -1.0 if side == 0 else 1.0
		var m := Vector3(sx, 1, 1)
		var a := sin(ph)
		var up := clampf(cos(ph), 0.0, 1.0) * beat
		var y := chest
		var at := [S, E, W]
		var rise := [lift + a * 0.70 * beat, 0.06 - lift * 0.35 + sin(ph - 0.6) * 0.34 * beat, -0.10 - lift * 0.35 + sin(ph - 1.3) * 0.44 * beat]
		var row: float = o.get("row", 0.0)
		var back := [0.04 + 0.70 * fold + 0.10 * up - 0.45 * row, -0.04 - 1.45 * fold - 0.28 * up + 0.10 * row, 0.05 + 1.70 * fold + 0.38 * up - 0.10 * row]
		for i in 3:
			y = y * _about(at[i] * m, Basis(Vector3.BACK, sx * rise[i]) * Basis(Vector3.UP, -sx * back[i]))
			sk.set_bone_pose(CANH + side * 3 + i, y)
		hands[side] = y * Vector3(8.0 * sx, 0.55, 0.3)
		var tuck: float = o.get("tuck", 1.0)
		# gập: đùi ép vào bụng, cẳng chân khép; vươn: cả chân vung ra trước, vuốt xòe
		var leg := base * _about(HIP * m, Basis(Vector3.RIGHT, lerpf(0.95, -0.35, tuck) + 0.05 * sin(ph + side)) * Basis(Vector3.BACK, sx * lerpf(0.22, 0.05, tuck)))
		sk.set_bone_pose(CHAN + side * 3, leg)
		leg = leg * _about(ANKLE * m, Basis(Vector3.RIGHT, lerpf(0.35, 1.25, tuck) + 0.06 * sin(ph * 0.8 + side * 2.0)))
		sk.set_bone_pose(CHAN + side * 3 + 1, leg)
		sk.set_bone_pose(CHAN + side * 3 + 2, leg * _about(FOOT * m, Basis(Vector3.RIGHT, lerpf(0.25, -1.15, tuck))))
		claws[side] = leg * (FOOT * m)


# ---------- dựng khối ----------

static func _spine(sub: int) -> Array:
	var o := []
	var n := TRUNK.size()
	for i in n - 1:
		for k in sub:
			var t := k / float(sub)
			var r := []
			for j in 4:
				r.append(cubic_interpolate(TRUNK[i][j], TRUNK[i + 1][j], TRUNK[maxi(i - 1, 0)][j], TRUNK[mini(i + 2, n - 1)][j], t))
			var a: int = TRUNK[i][4]
			var b: int = TRUNK[i + 1][4]
			o.append([Vector3(0, r[1], r[0]), Vector3.ZERO, maxf(r[2], 0.01), maxf(r[3], 0.01), [a, 1.0] if a == b else [a, 1.0 - t, b, t], (i + t) / (n - 1.0)])
	for i in o.size():
		o[i][1] = ((o[mini(i + 1, o.size() - 1)][0] as Vector3) - o[maxi(i - 1, 0)][0]).normalized()
	return o


## Điểm trên xương cánh phải, k 0..1 từ vai tới chóp: [vị trí, trọng số xương, góc lông, độ dài lông].
static func _arm(k: float) -> Array:
	const A := 0.27
	const B := 0.62
	var b := CANH + 3
	if k < A:
		var t := k / A
		var w := [NGUC, 0.5 - t, b, 0.5 + t] if t < 0.5 else [b, 1.5 - t, b + 1, t - 0.5]
		return [S.lerp(E, t), w, lerpf(-0.10, 0.02, t), lerpf(2.45, 2.75, t)]
	if k < B:
		var t := (k - A) / (B - A)
		var w := [b, 0.5 - t, b + 1, 0.5 + t] if t < 0.5 else [b + 1, 1.5 - t, b + 2, t - 0.5]
		return [E.lerp(W, t), w, lerpf(0.02, 0.26, t), lerpf(2.75, 3.15, t)]
	var t := (k - B) / (1.0 - B)
	return [W.lerp(H, t), [b + 1, maxf(0.5 - t, 0.0), b + 2, minf(0.5 + t, 1.0)], lerpf(0.26, 1.36, pow(t, 0.92)), 3.15 + 1.05 * sin(t * PI * 0.70)]


static func _build() -> ArrayMesh:
	var h := PhuongHoang.Long.new()
	h.rng.seed = 17
	var line := _spine(12)
	var rows := []
	for r: Array in line:
		rows.append([r[0], Vector3.RIGHT * r[2] * 0.92, (r[1] as Vector3).cross(Vector3.RIGHT).normalized() * -r[3] * 0.92, r[4]])
	h.tube(rows, 22, DA, 0.10)
	var walked := 0.0
	var gap := 0.0
	for i in range(1, line.size() - 20):
		walked += (line[i][0] as Vector3).distance_to(line[i - 1][0])
		if walked < gap:
			continue
		var r: Array = line[i]
		var girth: float = r[2]
		var k: float = r[5]
		var neck := smoothstep(0.50, 0.62, k) * (1.0 - smoothstep(0.74, 0.86, k))      # bờm cổ: lông dài, nhọn
		var head := smoothstep(0.68, 0.84, k)
		var wide := lerpf(clampf(girth * 0.44, 0.13, 0.33), 0.095, head)
		var long := wide * lerpf(1.9, 1.7, head) * (1.0 + 0.75 * neck)
		gap = walked + long * lerpf(0.24, 0.17, neck)
		var y := (r[1] as Vector3).cross(Vector3.RIGHT).normalized() * -1.0
		var count := maxi(int(TAU * (girth + r[3]) * 0.5 / (wide * 0.52)), 11)
		for j in count:
			var a := TAU * (j + 0.5 * (i % 2)) / count + h.rng.randf_range(-0.05, 0.05)
			var out: Vector3 = (Vector3.RIGHT * sin(a) * r[3] + y * cos(a) * r[2]).normalized()
			var at: Vector3 = r[0] + Vector3.RIGHT * sin(a) * r[2] + y * cos(a) * r[3]
			var r2: Array = line[maxi(i - 6, 0)]
			var y2 := (r2[1] as Vector3).cross(Vector3.RIGHT).normalized() * -1.0
			var run: Vector3 = (r2[0] + Vector3.RIGHT * sin(a) * r2[2] + y2 * cos(a) * r2[3] - at).normalized()
			out = run.cross(out.cross(run)).normalized()
			# lưng xanh đen, ức có vằn sáng, cổ và đầu trắng băng như đại bàng đầu bạc
			var front := smoothstep(0.30, -0.8, cos(a)) * smoothstep(0.16, 0.34, k)
			var tone := clampf(0.16 + 0.20 * front + 0.70 * smoothstep(0.56, 0.72, k) + h.rng.randf_range(-0.07, 0.07), 0.0, 1.0)
			h.feather(at + out * 0.004 + run * long * h.rng.randf_range(-0.12, 0.12), run + out * (0.13 + 0.10 * neck), out, long * h.rng.randf_range(0.92, 1.14), wide * (1.0 - 0.25 * neck), r[4], LONG_NHO, tone, 1.0, 0.10, h.rng.randf_range(-0.05, 0.05))
	for sx: float in [-1.0, 1.0]:
		_wing(h, sx)
		_leg(h, sx)
		_face(h, sx)
	# mỏ: gốc dày, sống cong, chóp khoằm sâu
	var beak := []
	for q: Array in [[0.425, -2.58, 0.235, 0.205, 0.0], [0.435, -2.68, 0.185, 0.172, 0.0], [0.450, -2.80, 0.155, 0.160, 0.0], [0.462, -2.93, 0.128, 0.158, 0.08], [0.452, -3.06, 0.100, 0.148, 0.30], [0.405, -3.175, 0.076, 0.128, 0.70], [0.320, -3.245, 0.056, 0.100, 1.15], [0.215, -3.262, 0.037, 0.066, 1.42], [0.115, -3.245, 0.018, 0.032, 1.54], [0.045, -3.222, 0.002, 0.003, 1.56]]:
		var tilt := Vector3(0, cos(q[4]), -sin(q[4]))
		beak.append([Vector3(0, q[0], q[1]), Vector3.RIGHT * q[2], tilt * q[3], [DAU, 1.0]])
	h.tube(beak, 18, MO, 1.0)
	beak = []
	for q: Array in [[0.270, -2.56, 0.150, 0.055], [0.262, -2.78, 0.130, 0.055], [0.262, -2.92, 0.092, 0.045], [0.275, -3.03, 0.050, 0.030], [0.290, -3.10, 0.004, 0.004]]:
		beak.append([Vector3(0, q[0], q[1]), Vector3.RIGHT * q[2], Vector3.UP * q[3], [HAM, 1.0]])
	h.tube(beak, 14, MO, 0.6)
	# lưỡi
	h.tube([[Vector3(0, 0.31, -2.60), Vector3.RIGHT * 0.06, Vector3.UP * 0.02, [HAM, 1.0]], [Vector3(0, 0.325, -2.85), Vector3.RIGHT * 0.05, Vector3.UP * 0.02, [HAM, 1.0]], [Vector3(0, 0.335, -3.04), Vector3.RIGHT * 0.004, Vector3.UP * 0.004, [HAM, 1.0]]], 8, MO, 0.0)
	# mào ngắn vuốt ra sau, xếp gọn hai hàng
	for q in 2:
		for j in 7:
			var k := (j - 3) / 3.0
			h.feather(Vector3(0.17 * k, 0.755 - 0.075 * k * k - 0.02 * q, -2.30 + 0.16 * q + 0.05 * absf(k)), Vector3(0.24 * k, 0.42 - 0.16 * absf(k) - 0.10 * q, 1.0), Vector3(0.35 * k, 1, 0), 0.80 - 0.20 * absf(k), 0.135, [DAU, 1.0], LONG_NHO, 0.86 - 0.18 * q, 1.0, 0.16, 0.0, 5)
	# đuôi quạt ngắn, khỏe: mười hai lông bản rộng, hai tầng phủ
	for face: float in [1.0, -1.0]:
		for q: Array in [[12, 0.0, 2.55, 0.62, LONG_CANH, 0.66], [11, 0.055, 1.45, 0.44, LONG_NHO, 0.34], [9, 0.10, 0.90, 0.36, LONG_NHO, 0.22]]:
			if q[4] == LONG_CANH and face < 0.0:
				continue
			for j in int(q[0]):
				var k: float = (j - (q[0] - 1) * 0.5) / ((q[0] - 1) * 0.5)
				h.feather(Vector3(0.24 * k, 0.10 + face * q[1] + 0.012 * (1.0 - absf(k)) + 0.004 * (j % 2), 1.36), Vector3(sin(k * 0.62), 0, cos(k * 0.62)), Vector3.UP * face, q[2] * (1.0 - 0.10 * k * k), q[3], [DUOI, 1.0], q[4], q[5], 1.0, 0.04, 0.05 * k, 6, 0.10)
	for j in 30:
		var a := TAU * j / 30.0
		h.feather(Vector3(sin(a) * 0.26, 0.10 + cos(a) * 0.16, 1.18 + 0.06 * (j % 3)), Vector3(sin(a) * 0.28, cos(a) * 0.12, 1.0), Vector3(sin(a), cos(a), 0), 0.75, 0.30, [MINH, 1.0], LONG_NHO, 0.20, 1.0, 0.08, 0.0, 4)
	# ba dải lụa gió mảnh
	for j in 3:
		var k := j - 1.0
		var o := h.v.size()
		var r := h.rng.randf()
		for q in 61:
			var t := q / 60.0
			for i in 3:
				h.put(Vector3(0.30 * k + (i - 1.0) * 0.17 * (1.0 - 0.75 * t) + k * 1.5 * t, 0.08 - 0.45 * t * t, 1.9 + (7.6 - 0.9 * absf(k)) * t), Vector3.UP, Color(LUA, k * 0.5 + 0.5, r, 1.0), Vector2(i * 0.5, t), Vector2.ZERO, [DUOI, 1.0])
		h.grid(o, 60, 2)
	return h.mesh()


## Mắt sâu dưới gờ mày xếch, nhìn dữ.
static func _face(h: PhuongHoang.Long, sx: float) -> void:
	var e := Vector3(sx * 0.300, 0.52, -2.56)
	for q: Array in [[0.120, 0.100, DA, 0.0, -0.012], [0.088, 0.078, MAT, 0.0, 0.032]]:
		var ball := []
		for j in 9:
			var a := PI * j / 8.0
			ball.append([e + Vector3(sx * (cos(a) * q[1] * 0.75 + q[4]), 0, 0), Vector3(0, 0, 1) * maxf(sin(a), 0.02) * q[0], Vector3(0, 1, 0) * maxf(sin(a), 0.02) * q[1], [DAU, 1.0]])
		h.tube(ball, 16, q[2], q[3])
	var brow := []
	for j in 13:
		var t := j / 12.0
		var r := 0.040 * pow(sin((0.12 + 0.88 * t) * PI * 0.94), 0.6) + 0.004
		brow.append([Vector3(sx * lerpf(0.205, 0.345, sin(t * PI * 0.62)), lerpf(0.520, 0.700, pow(t, 0.8)), lerpf(-2.86, -2.16, t)), Vector3(sx, -0.3, 0).normalized() * r * 1.25, Vector3(0.3 * sx, 1, 0).normalized() * r * 0.8, [DAU, 1.0]])
	h.tube(brow, 10, DA, 0.80)
	# lông mày hai hàng phủ kín gờ, vuốt nhọn ra sau
	for q in 2:
		for j in 11:
			var t := j / 10.0
			h.feather(Vector3(sx * (lerpf(0.215, 0.355, sin(t * PI * 0.62)) + 0.020 - 0.045 * q), lerpf(0.545, 0.715, pow(t, 0.8)) + 0.022 * q, lerpf(-2.86, -2.30, t)), Vector3(sx * 0.18, 0.22, 1.0), Vector3(sx * (0.9 - 0.6 * q), 1, 0), 0.24 + 0.16 * t, 0.085, [DAU, 1.0], LONG_NHO, 0.98 - 0.14 * q, 1.0, 0.06, 0.0, 4)
	# má: lông sẫm vuốt từ mép mỏ qua dưới mắt
	for j in 8:
		h.feather(Vector3(sx * (0.215 + 0.018 * j), 0.40 - 0.012 * j, -2.76 + 0.075 * j), Vector3(sx * 0.22, -0.16, 1.0), Vector3(sx, 0.1, 0), 0.32, 0.105, [DAU, 1.0], LONG_NHO, 0.30, 1.0, 0.08)


static func _wing(h: PhuongHoang.Long, sx: float) -> void:
	var m := Vector3(sx, 1, 1)
	var swap := func(w: Array) -> Array:
		if sx > 0.0:
			return w
		var o := w.duplicate()
		for i in range(0, o.size(), 2):
			if o[i] >= CANH:
				o[i] -= 3
		return o
	var rows := []
	for i in 23:
		var k := i / 22.0
		var a := _arm(k)
		var r := lerpf(0.34, 0.085, pow(k, 0.75)) * (1.0 - 0.75 * smoothstep(0.88, 1.0, k))
		rows.append([a[0] * m, Vector3(0, 0, 1) * r * 0.95, Vector3(0, 1, 0) * r * 0.80, swap.call(a[1])])
	h.tube(rows, 12, DA, 0.12)
	var fan := func(a: float) -> Vector3: return Vector3(sin(a) * sx, 0, cos(a))
	# lông bay: thứ cấp bản rộng khít nhau, chín lông sơ cấp tách như ngón tay
	for i in 19:
		var k := 0.70 * i / 18.0
		var a := _arm(k)
		h.feather((a[0] + Vector3(0, -0.02 + 0.006 * (i % 2) - 0.0015 * i, 0.03)) * m, fan.call(a[2]) + Vector3(0, -0.02, 0), Vector3.UP, a[3], 0.56, swap.call(a[1]), LONG_CANH, 0.55 + 0.10 * h.rng.randf(), 1.0, 0.05, 0.0, 8, 0.12)
	for i in 10:
		var k := lerpf(0.715, 1.0, i / 9.0)
		var a := _arm(k)
		h.feather((a[0] + Vector3(0, -0.04 - 0.008 * i, 0.02)) * m, fan.call(a[2]) + Vector3(0, 0.02 * i / 9.0, 0), Vector3.UP, a[3], 0.53, swap.call(a[1]), LONG_CANH, 0.80 + 0.06 * h.rng.randf(), 1.0, -0.07, 0.09 * sx, 10, 0.12)
	# ba tầng lông phủ, hai mặt, tầng trong dày hơn để bản cánh có khối
	for face: float in [1.0, -1.0]:
		for row: Array in [[0.60, 34, 0.40, 0.075, 0.42], [0.41, 40, 0.34, 0.135, 0.32], [0.26, 46, 0.28, 0.190, 0.23]]:
			for i in int(row[1]):
				var k := (i + 0.5) / float(row[1])
				var a := _arm(k)
				h.feather((a[0] + Vector3(0, face * ((row[3] + 0.014 * (i % 2)) * lerpf(1.25, 0.65, k)), -0.03)) * m, fan.call(a[2] * 0.92) + Vector3(0, -face * 0.05, 0), Vector3.UP * face, a[3] * row[0] * h.rng.randf_range(0.93, 1.07), row[2], swap.call(a[1]), LONG_NHO, row[4] + h.rng.randf_range(-0.05, 0.05), 1.0, 0.04, 0.0, 4)
		for q in 4:
			for i in 44:
				var k := (i + 0.5 * (q % 2)) / 44.0
				var a := _arm(k)
				var r := lerpf(0.34, 0.095, pow(k, 0.75)) * (1.0 - 0.55 * smoothstep(0.88, 1.0, k))
				h.feather((a[0] + Vector3(0, face * r * [0.90, 0.82, 0.55, 0.18][q], -r * [-0.25, 0.35, 0.90, 1.12][q])) * m, fan.call(a[2] * 0.7) + Vector3(0, face * [0.02, 0.20, 0.55, 1.0][q], 0), (Vector3.UP * face + Vector3(0, 0, -[0.0, 0.35, 1.1, 2.2][q])).normalized(), lerpf(0.60, 0.34, k), 0.225, swap.call(a[1]), LONG_NHO, 0.12 + 0.05 * q + h.rng.randf_range(-0.04, 0.04), 1.0, 0.08)


static func _leg(h: PhuongHoang.Long, sx: float) -> void:
	var m := Vector3(sx, 1, 1)
	var b := CHAN + (0 if sx < 0.0 else 3)
	h.tube([[Vector3(0.30, -0.10, 0.45) * m, Vector3.RIGHT * 0.26, Vector3.BACK * 0.40, [MINH, 1.0]], [HIP * m, Vector3.RIGHT * 0.31, Vector3.BACK * 0.42, [MINH, 0.4, b, 0.6]], [Vector3(0.44, -0.80, 0.72) * m, Vector3.RIGHT * 0.23, Vector3.BACK * 0.28, [b, 1.0]], [Vector3(0.465, -1.10, 0.88) * m, Vector3.RIGHT * 0.13, Vector3.BACK * 0.14, [b, 1.0]]], 14, DA, 0.15)
	# quần lông đùi dày, phủ quá khớp gối
	for i in 8:
		for j in 16:
			var a := TAU * (j + 0.5 * (i % 2)) / 16.0
			var k := i / 7.0
			var out := Vector3(sin(a), 0, cos(a))
			h.feather(Vector3(0.465 - 0.06 * k, -1.04 + 0.72 * k, 0.85 - 0.34 * k) * m + out * lerpf(0.135, 0.36, k), Vector3(0, -1, 0.35) + out * 0.10, out, 0.46, 0.22, [b, 1.0], LONG_NHO, 0.44 - 0.22 * k + h.rng.randf_range(-0.04, 0.04), 1.0, 0.10)
	h.tube([[Vector3(0.465, -1.05, 0.86) * m, Vector3.RIGHT * 0.120, Vector3.BACK * 0.125, [b, 1.0]], [ANKLE * m, Vector3.RIGHT * 0.128, Vector3.BACK * 0.140, [b, 0.5, b + 1, 0.5]], [Vector3(0.485, -1.50, 0.75) * m, Vector3.RIGHT * 0.100, Vector3.BACK * 0.108, [b + 1, 1.0]], [Vector3(0.495, -1.76, 0.61) * m, Vector3.RIGHT * 0.108, Vector3.BACK * 0.112, [b + 1, 1.0]], [FOOT * m, Vector3.RIGHT * 0.155, Vector3.BACK * 0.150, [b + 1, 0.4, b + 2, 0.6]], [(FOOT + Vector3(0, -0.11, -0.02)) * m, Vector3.RIGHT * 0.06, Vector3.BACK * 0.06, [b + 2, 1.0]]], 12, CHAN_SUNG, 0.0)
	# ba ngón trước, một ngón sau, vuốt dài cong như móc câu
	for j in 4:
		var a: float = [-0.58, 0.0, 0.58, PI][j]
		var d := Vector3(sin(a) * sx, 0, -cos(a))
		var l := 0.66 if j == 1 else (0.58 if j < 3 else 0.46)
		var toe := []
		for q: Array in [[0.0, 0.0, 0.110], [0.30, 0.075, 0.102], [0.58, 0.055, 0.098], [0.86, -0.020, 0.094], [1.02, -0.070, 0.088], [1.24, -0.150, 0.066], [1.42, -0.320, 0.044], [1.46, -0.500, 0.022], [1.40, -0.640, 0.002]]:
			toe.append([FOOT * m + d * l * q[0] + Vector3(0, q[1], 0), d.cross(Vector3.UP) * q[2], (Vector3.UP + d * 0.8 * float(q[0])).normalized() * q[2], [b + 2, 1.0]])
		h.tube(toe, 10, CHAN_SUNG, 1.0)
