class_name PhuongHoang
extends Node3D
## Phượng hoàng có khung xương: cổ chữ S, cánh đủ vai, khuỷu, cổ cánh, lông rời xếp tầng, chân có vuốt.
## Mặt quay về -Z, lưng hướng +Y, sải cánh chừng 12 đơn vị. Đuôi là chuỗi điểm trong toạ độ thế giới, trôi theo đường bay.

enum {MINH, NGUC, CO = 2, DAU = 6, HAM, CANH = 8, CHAN = 14}    # cổ 4 đốt; mỗi cánh 3 xương; mỗi chân 3 xương
const BONES := 20
const BIG_HEAD := 1.34             # đầu lớn hơn tỉ lệ thật để nhìn xa vẫn rõ mặt
const S := Vector3(0.28, 0.28, -0.42)
const E := Vector3(1.22, 0.42, 0.04)
const W := Vector3(2.55, 0.52, -0.66)
const H := Vector3(3.40, 0.50, -0.44)
const NECK: Array[Vector3] = [Vector3(0, 0.12, -0.86), Vector3(0, 0.55, -1.22), Vector3(0, 0.95, -1.26), Vector3(0, 1.32, -1.18)]
const SKULL := Vector3(0, 1.62, -1.18)
const HIP := Vector3(0.23, -0.28, 0.18)
const ANKLE := Vector3(0.27, -1.02, 0.42)
const FOOT := Vector3(0.28, -1.64, 0.17)
const N := 20                      # số điểm đường đuôi
const TAIL := 9.6                  # đuôi dài, tính theo thân

static var _mesh: ArrayMesh
static var _plume: ArrayMesh
static var _sheet: ArrayMesh
static var _spark: ArrayMesh
var sk := Skeleton3D.new()
var body := MeshInstance3D.new()
var tail := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var silk := ShaderMaterial.new()
var trail := ShaderMaterial.new()          # vệt lửa sau chóp cánh
var ember := ShaderMaterial.new()          # tàn lửa ở rìa cánh và đuôi
var hist := PackedVector3Array()
var _tick := 0.0
var pts := PackedVector3Array()
var eyes: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var maw := Vector3.ZERO
var hands: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]        # hai chóp cánh, toạ độ riêng
var inner: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var joints: Array = [[], []]


func _init(noise: Texture2D) -> void:
	for i in BONES:
		sk.add_bone("x%d" % i)
	var skin := Skin.new()
	skin.set_bind_count(BONES)
	for i in BONES:
		skin.set_bind_bone(i, i)
		skin.set_bind_pose(i, Transform3D.IDENTITY)
	warm()
	mat.shader = load("res://shaders/phuong_hoang.gdshader")
	silk.shader = load("res://shaders/phuong_duoi.gdshader")
	mat.set_shader_parameter("noise", noise)
	silk.set_shader_parameter("noise", noise)
	body.mesh = _mesh
	body.skin = skin
	body.material_override = mat
	body.custom_aabb = AABB(Vector3.ONE * -9.0, Vector3.ONE * 18.0)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.sorting_offset = -80.0
	tail.mesh = _plume
	tail.material_override = silk
	tail.top_level = true
	tail.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tail.sorting_offset = -81.0
	add_child(sk)
	sk.add_child(body)
	body.skeleton = NodePath("..")
	add_child(tail)
	trail.shader = load("res://shaders/phuong_vet.gdshader")
	ember.shader = load("res://shaders/phuong_tan.gdshader")
	trail.set_shader_parameter("noise", noise)
	for q: Array in [[_sheet, trail], [_spark, ember]]:
		var m := MeshInstance3D.new()
		m.mesh = q[0]
		m.material_override = q[1]
		m.top_level = true
		m.custom_aabb = tail.custom_aabb
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.sorting_offset = -79.0
		add_child(m)
	pose({})


static func warm() -> void:
	if _mesh == null:
		_mesh = _build()
		_plume = _build_tail()
		_sheet = _build_sheet()
		_spark = _build_spark()


func fade(k: float, heat := 0.0) -> void:
	for m: ShaderMaterial in [mat, silk, trail, ember]:
		m.set_shader_parameter("fade", k)
		m.set_shader_parameter("heat", heat)


func moon(d: Vector3) -> void:
	mat.set_shader_parameter("moon", d.normalized())
	silk.set_shader_parameter("moon", d.normalized())


static func _about(p: Vector3, b: Basis) -> Transform3D:
	return Transform3D(b, p - b * p)


## Dáng bay. ph: pha vỗ; beat: biên độ vỗ; lift: nâng cánh; fold: cụp cánh 0..1; reach: cổ vươn 0..1;
## bend: cổ cúi về trước; nod, turn: đầu gật, quay; open: há mỏ; tuck: co chân 0..1; sway: cổ uốn sang bên.
func pose(o: Dictionary) -> void:
	var ph: float = o.get("ph", 0.0)
	var beat: float = o.get("beat", 0.0)
	var lift: float = o.get("lift", 0.10)
	var fold: float = o.get("fold", 0.0)
	var reach: float = o.get("reach", 0.0)
	var bend: float = o.get("bend", 0.0)
	var turn: float = o.get("turn", 0.0)
	var base := Transform3D(Basis.IDENTITY, Vector3(0, -sin(ph) * 0.16 * beat, 0))
	sk.set_bone_pose(MINH, base)
	var chest := base * _about(Vector3(0, 0, -0.1), Basis(Vector3.RIGHT, sin(ph - 0.5) * 0.05 * beat))
	sk.set_bone_pose(NGUC, chest)
	var sway: float = o.get("sway", 0.0)
	var x := chest
	for i in 4:
		var r: float = [-0.30, -0.52, -0.46, -0.30][i] * reach - bend * [-0.30, 0.20, 0.60, 0.50][i] + sin(ph * 0.5 - i * 0.7) * 0.035
		x = x * _about(NECK[i], Basis(Vector3.BACK, sway * [0.30, 0.16, -0.30, -0.34][i]) * Basis(Vector3.RIGHT, r) * Basis(Vector3.UP, turn * 0.16))
		sk.set_bone_pose(CO + i, x)
	x = x * _about(SKULL, Basis(Vector3.UP, turn * 0.36) * Basis(Vector3.RIGHT, 1.45 * reach + float(o.get("nod", 0.0))) * Basis.from_scale(Vector3.ONE * BIG_HEAD))
	sk.set_bone_pose(DAU, x)
	sk.set_bone_pose(HAM, x * _about(Vector3(0, 1.70, -1.42), Basis(Vector3.RIGHT, -0.62 * float(o.get("open", 0.0)))))
	eyes = [x * Vector3(-0.15, 1.80, -1.45), x * Vector3(0.15, 1.80, -1.45)]
	maw = x * Vector3(0, 1.72, -1.80)
	for side in 2:
		var sx := -1.0 if side == 0 else 1.0
		var m := Vector3(sx, 1, 1)
		# nhịp vỗ truyền từ vai ra chóp, nên khuỷu và cổ cánh trễ dần; lúc nâng thì cánh hơi co lại
		var a := sin(ph)
		var up := clampf(cos(ph), 0.0, 1.0) * beat
		var y := chest
		var at := [S, E, W]
		var rise := [lift + a * 0.62 * beat, 0.10 - lift * 0.35 + sin(ph - 0.7) * 0.34 * beat, -0.16 - lift * 0.30 + sin(ph - 1.5) * 0.42 * beat]
		var back := [0.10 + 0.62 * fold + 0.10 * up, -0.08 - 1.30 * fold - 0.30 * up, 0.12 + 1.55 * fold + 0.42 * up]
		for i in 3:
			y = y * _about(at[i] * m, Basis(Vector3.BACK, sx * rise[i]) * Basis(Vector3.UP, -sx * back[i]))
			sk.set_bone_pose(CANH + side * 3 + i, y)
		hands[side] = y * Vector3(5.6 * sx, 0.45, 0.2)
		inner[side] = y * Vector3(3.5 * sx, 0.45, 1.9)
		joints[side] = [chest * (S * m), sk.get_bone_pose(CANH + side * 3) * (E * m), sk.get_bone_pose(CANH + side * 3 + 1) * (W * m), hands[side]]
		var tuck: float = o.get("tuck", 0.0)
		var leg := base * _about(HIP * m, Basis(Vector3.RIGHT, -0.30 * tuck + 0.08 * sin(ph + side)) * Basis(Vector3.BACK, sx * 0.10))
		sk.set_bone_pose(CHAN + side * 3, leg)
		# ống chân gập ra trước, vuốt quắp xuống dưới bụng
		leg = leg * _about(ANKLE * m, Basis(Vector3.RIGHT, 0.15 + 1.10 * tuck + 0.10 * sin(ph * 0.8 + side * 2.0)))
		sk.set_bone_pose(CHAN + side * 3 + 1, leg)
		sk.set_bone_pose(CHAN + side * 3 + 2, leg * _about(FOOT * m, Basis(Vector3.RIGHT, -0.45 - 1.05 * tuck)))


## Kéo đuôi theo thân: mỗi điểm bám điểm trước, có sức nặng và gió đẩy.
## sweep: đuôi lượn vòng sang một bên (âm là bên kia); low: cao độ mặt đất, đuôi không chui xuống dưới.
func drag(dt: float, wind := Vector3.ZERO, fresh := false, sweep := 0.0, low := -1000.0) -> void:
	var big := basis.get_scale().x
	var seg := TAIL * big / (N - 1)
	var root := transform * sk.get_bone_pose(MINH) * Vector3(0, 0.12, 1.05)
	var way := basis.z.normalized()
	var side := basis.x.normalized()
	var pull := 1.0 - exp(-dt * 3.2)
	if fresh or pts.size() != N:
		pts.resize(N)
		for i in N:
			pts[i] = root + (way + Vector3(0, -0.010 * i, 0)).normalized() * seg * i if i == 0 or sweep == 0.0 else pts[i - 1] + _flow(way, side, sweep, i / float(N - 1)) * seg
	pts[0] = root
	for i in range(1, N):
		var k := i / float(N - 1)
		var p := pts[i] + (wind + Vector3(0, -2.2, 0)) * dt * (0.4 + k)
		var d := p - pts[i - 1]
		# gốc đuôi cứng theo thân, càng ra ngọn càng mềm
		var lead := way if i == 1 else (pts[i - 1] - pts[i - 2]).normalized()
		d = d.normalized().lerp(lead, 0.42 * (1.0 - k) + 0.04)
		if sweep != 0.0:
			d = d.normalized().lerp(_flow(way, side, sweep, k), pull)
		pts[i] = pts[i - 1] + d.normalized() * seg
		pts[i].y = maxf(pts[i].y, low + 0.05 * big * i)
	silk.set_shader_parameter("pts", pts)
	# trục ngang trượt dọc đường đuôi, để quạt đuôi không xoắn khi đuôi lượn ngang
	var xs := PackedVector3Array()
	xs.resize(N)
	var ax := side
	for i in N:
		var t := (pts[mini(i + 1, N - 1)] - pts[maxi(i - 1, 0)]).normalized()
		ax = (ax - t * ax.dot(t)).normalized()
		xs[i] = ax
	silk.set_shader_parameter("xs", xs)
	silk.set_shader_parameter("low", low)
	ember.set_shader_parameter("pts", pts)
	ember.set_shader_parameter("xs", xs)
	ember.set_shader_parameter("back", way)
	ember.set_shader_parameter("big", big)
	var arm := PackedVector3Array()
	for w in 2:
		for p: Vector3 in joints[w]:
			arm.append(transform * p)
	ember.set_shader_parameter("wing", arm)
	# vệt cánh: 16 mẫu gần nhất, cách nhau 1/40 giây
	if fresh or hist.size() != 64:
		hist.resize(64)
		for i in 64:
			hist[i] = transform * (hands[i / 32] if i % 2 == 0 else inner[i / 32])
	_tick += dt
	if _tick > 0.025:
		_tick = fmod(_tick, 0.025)
		var flow := (way + Vector3(0, 1.0, 0)) * big * 0.10      # lửa bị gió thổi về sau và bốc lên
		for w in 2:
			for j in range(15, 0, -1):
				hist[w * 32 + j * 2] = hist[w * 32 + j * 2 - 2] + flow
				hist[w * 32 + j * 2 + 1] = hist[w * 32 + j * 2 - 1] + flow * 1.25
	for w in 2:
		hist[w * 32] = transform * hands[w]
		hist[w * 32 + 1] = transform * inner[w]
	trail.set_shader_parameter("hist", hist)
	silk.set_shader_parameter("big", big)


## Hướng đuôi khi lượn: rời thân theo trục thân, vòng sang bên rồi hất nhẹ ngọn lên.
static func _flow(way: Vector3, side: Vector3, sweep: float, k: float) -> Vector3:
	return (way * (1.0 - 0.85 * k) + side * sweep * 1.25 * sin(PI * k * 0.92) + Vector3.UP * absf(sweep) * 0.95 * k * k).normalized()


# ---------- dựng khối ----------

## Gom lông và khối. COLOR = loại, sắc 0..1, ngẫu nhiên, bóng che; UV = ngang, dọc sợi lông; UV2 = tỉ lệ dài/rộng, phụ.
class Long:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var bo := PackedInt32Array()
	var we := PackedFloat32Array()
	var ix := PackedInt32Array()
	var rng := RandomNumberGenerator.new()

	func put(p: Vector3, nm: Vector3, col: Color, t: Vector2, t2: Vector2, w: Array) -> void:
		v.append(p)
		n.append(nm)
		c.append(col)
		uv.append(t)
		uv2.append(t2)
		for i in 4:
			bo.append(int(w[i * 2]) if i * 2 < w.size() else 0)
			we.append(float(w[i * 2 + 1]) if i * 2 < w.size() else 0.0)

	func grid(o: int, a: int, b: int) -> void:
		for j in a:
			for i in b:
				var p := o + j * (b + 1) + i
				for k: int in [p, p + b + 1, p + b + 2, p, p + b + 2, p + 1]:
					ix.append(k)

	## Một chiếc lông: gốc, hướng, mặt trên, dài, rộng; rủ xuống, khum, cong ngang.
	func feather(at: Vector3, dir: Vector3, up: Vector3, long: float, wide: float, w: Array, kind: float, tone: float, shade := 1.0, droop := 0.06, bow := 0.0, rows := 3, cup := 0.20) -> void:
		dir = dir.normalized()
		var x := dir.cross(up).normalized()
		var y := x.cross(dir)
		var o := v.size()
		var r := rng.randf()
		for j in rows + 1:
			var t := j / float(rows)
			var mid := at + dir * long * t - y * droop * t * t * long + x * bow * t * t * long
			var nm := (y + dir * 2.0 * droop * t).normalized()
			for i in 3:
				var u := i - 1.0
				put(mid + x * u * wide * 0.5 - nm * absf(u) * cup * wide * 0.5, (nm + x * u * 0.45).normalized(), Color(kind, tone, r, shade), Vector2(i * 0.5, t), Vector2(long / wide, at.x), w)
		grid(o, rows, 2)

	## Ống theo các vành [tâm, trục ngang, trục dọc, xương].
	func tube(rows: Array, sides: int, kind: float, tone: float) -> void:
		var o := v.size()
		for j in rows.size():
			var r: Array = rows[j]
			for i in sides + 1:
				var a := TAU * i / sides
				var d: Vector3 = r[1] * sin(a) + r[2] * cos(a)
				put(r[0] + d, d.normalized(), Color(kind, tone, 0.5, 1.0), Vector2(i / float(sides), j / float(rows.size() - 1)), Vector2.ZERO, r[3])
		grid(o, rows.size() - 1, sides)

	func mesh(bones := true) -> ArrayMesh:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_TEX_UV2] = uv2
		if bones:
			a[Mesh.ARRAY_BONES] = bo
			a[Mesh.ARRAY_WEIGHTS] = we
		a[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return m


const DA := 0.0                    # loại bề mặt
const LONG_NHO := 0.2
const LONG_CANH := 0.4
const MAO := 0.6
const CHAN_VANG := 0.72
const SUNG := 0.8
const MAT := 1.0

# trục thân: z, y, nửa rộng, nửa cao, xương chính
const TRUNK := [[1.34, 0.14, 0.03, 0.03, 0], [1.12, 0.13, 0.17, 0.13, 0], [0.80, 0.10, 0.29, 0.25, 0], [0.40, 0.05, 0.40, 0.37, 0], [0.0, 0.00, 0.47, 0.46, 1], [-0.42, -0.02, 0.50, 0.52, 1], [-0.80, 0.06, 0.43, 0.47, 1],
	[-1.10, 0.30, 0.29, 0.32, 2], [-1.25, 0.60, 0.20, 0.215, 3], [-1.27, 0.95, 0.155, 0.165, 4], [-1.19, 1.30, 0.135, 0.142, 5], [-1.17, 1.56, 0.140, 0.145, 6], [-1.27, 1.74, 0.165, 0.165, 6], [-1.43, 1.79, 0.150, 0.138, 6], [-1.57, 1.765, 0.098, 0.090, 6], [-1.63, 1.75, 0.02, 0.02, 6]]


## Trục thân đã làm mượt: [tâm, hướng đi tới đầu, rộng, cao, xương].
static func _spine(sub: int) -> Array:
	var o := []
	for i in TRUNK.size() - 1:
		for k in sub:
			var t := k / float(sub)
			var r := []
			for j in 4:
				r.append(cubic_interpolate(TRUNK[i][j], TRUNK[i + 1][j], TRUNK[maxi(i - 1, 0)][j], TRUNK[mini(i + 2, TRUNK.size() - 1)][j], t))
			var a: int = TRUNK[i][4]
			var b: int = TRUNK[i + 1][4]
			o.append([Vector3(0, r[1], r[0]), Vector3.ZERO, maxf(r[2], 0.01), maxf(r[3], 0.01), [a, 1.0] if a == b else [a, 1.0 - t, b, t], (i + t) / (TRUNK.size() - 1)])
	for i in o.size():
		o[i][1] = ((o[mini(i + 1, o.size() - 1)][0] as Vector3) - o[maxi(i - 1, 0)][0]).normalized()
	return o


## Điểm trên xương cánh phải, k 0..1 từ vai tới chóp: [vị trí, trọng số xương, góc lông, độ dài lông].
static func _arm(k: float) -> Array:
	const A := 0.26
	const B := 0.68
	var b := CANH + 3
	if k < A:
		var t := k / A
		var w := [NGUC, 0.5 - t, b, 0.5 + t] if t < 0.5 else [b, 1.5 - t, b + 1, t - 0.5]
		return [S.lerp(E, t), w, lerpf(-0.10, 0.02, t), lerpf(1.55, 2.05, t)]
	if k < B:
		var t := (k - A) / (B - A)
		var w := [b, 0.5 - t, b + 1, 0.5 + t] if t < 0.5 else [b + 1, 1.5 - t, b + 2, t - 0.5]
		return [E.lerp(W, t), w, lerpf(0.02, 0.34, t), lerpf(2.05, 2.45, t)]
	var t := (k - B) / (1.0 - B)
	return [W.lerp(H, t), [b + 1, maxf(0.5 - t, 0.0), b + 2, minf(0.5 + t, 1.0)], lerpf(0.34, 1.48, pow(t, 0.95)), 2.45 + 0.85 * sin(t * PI * 0.72)]


static func _build() -> ArrayMesh:
	var h := Long.new()
	h.rng.seed = 9
	var line := _spine(12)
	# lõi thân đỏ thẫm, dưới lớp lông
	var rows := []
	for r: Array in line:
		rows.append([r[0], Vector3.RIGHT * r[2] * 0.90, (r[1] as Vector3).cross(Vector3.RIGHT).normalized() * -r[3] * 0.90, r[4]])
	h.tube(rows, 18, DA, 0.10)
	# lông phủ: đi từ đuôi lên đầu, hàng trước đè hàng sau, càng gần đầu càng nhỏ
	var walked := 0.0
	var gap := 0.0
	for i in range(1, line.size() - 7):
		walked += (line[i][0] as Vector3).distance_to(line[i - 1][0])
		if walked < gap:
			continue
		var r: Array = line[i]
		var girth: float = r[2]
		var head := smoothstep(0.62, 0.80, r[5])
		var wide := lerpf(clampf(girth * 0.62, 0.10, 0.27), 0.070, head)
		var long := wide * lerpf(1.95, 1.7, head)
		gap = walked + long * 0.24
		var y := (r[1] as Vector3).cross(Vector3.RIGHT).normalized() * -1.0
		var count := maxi(int(TAU * (girth + r[3]) * 0.5 / (wide * 0.52)), 9)
		for j in count:
			var a := TAU * (j + 0.5 * (i % 2)) / count + h.rng.randf_range(-0.05, 0.05)
			var out: Vector3 = (Vector3.RIGHT * sin(a) * r[3] + y * cos(a) * r[2]).normalized()
			var at: Vector3 = r[0] + Vector3.RIGHT * sin(a) * r[2] + y * cos(a) * r[3]
			# hướng lông chạy theo mặt thân về phía đuôi, để không đâm vào trong
			var r2: Array = line[maxi(i - 6, 0)]
			var y2 := (r2[1] as Vector3).cross(Vector3.RIGHT).normalized() * -1.0
			var run: Vector3 = (r2[0] + Vector3.RIGHT * sin(a) * r2[2] + y2 * cos(a) * r2[3] - at).normalized()
			out = run.cross(out.cross(run)).normalized()
			# lưng đỏ thẫm, ức và cổ vàng cam
			var front := smoothstep(0.35, -0.8, cos(a)) * smoothstep(0.25, 0.42, r[5])
			var tone := clampf(0.22 + 0.36 * front + 0.26 * smoothstep(0.50, 0.66, r[5]) * (1.0 - 0.75 * head) + h.rng.randf_range(-0.06, 0.06), 0.0, 1.0)
			h.feather(at + out * 0.004 + run * long * h.rng.randf_range(-0.12, 0.12), run + out * 0.13, out, long * h.rng.randf_range(0.92, 1.12), wide, r[4], LONG_NHO, tone, 1.0, 0.10, h.rng.randf_range(-0.05, 0.05))
	for sx: float in [-1.0, 1.0]:
		_wing(h, sx)
		_leg(h, sx)
		# mắt: hốc sẫm, tròng vàng; lông mày vàng vuốt nhọn ra sau
		var e := Vector3(sx * 0.128, 1.80, -1.455)
		for q: Array in [[0.062, 0.050, DA, 0.0, 0.004], [0.045, 0.039, MAT, 0.0, 0.024]]:
			var ball := []
			for j in 7:
				var a := PI * j / 6.0
				ball.append([e + Vector3(sx * (cos(a) * q[1] * 0.75 + q[4]), 0, 0), Vector3(0, 0, 1) * maxf(sin(a), 0.02) * q[0], Vector3(0, 1, 0) * maxf(sin(a), 0.02) * q[1], [DAU, 1.0]])
			h.tube(ball, 12, q[2], q[3])
		for j in 5:
			h.feather(e + Vector3(sx * 0.012, 0.045 - j * 0.004, -0.075 + j * 0.035), Vector3(sx * 0.10, 0.34 + 0.05 * j, 1.0), Vector3(sx, 0.4, 0), 0.26 + 0.09 * j, 0.060, [DAU, 1.0], LONG_NHO, 0.92, 1.0, -0.12, 0.0, 5)
		# lông má như ngọn lửa
		for j in 7:
			h.feather(Vector3(sx * 0.135, 1.74 - 0.022 * j, -1.42 + 0.028 * j), Vector3(sx * 0.35, -0.55 - 0.05 * j, 0.85), Vector3(sx, 0.2, 0), 0.30 + 0.05 * (j % 3), 0.075, [DAU, 1.0], LONG_NHO, 0.62, 1.0, 0.18)
	# mỏ: trên khoằm, dưới ngắn
	var beak := []
	for q: Array in [[1.775, -1.54, 0.088, 0.074], [1.782, -1.63, 0.076, 0.070], [1.783, -1.71, 0.056, 0.060], [1.760, -1.785, 0.041, 0.051], [1.712, -1.845, 0.027, 0.038], [1.650, -1.873, 0.015, 0.024], [1.580, -1.868, 0.002, 0.003]]:
		beak.append([Vector3(0, q[0], q[1]), Vector3.RIGHT * q[2], Vector3(0, 0.96, -0.28 - 1.3 * smoothstep(1.775, 1.60, q[0])).normalized() * q[3], [DAU, 1.0]])
	h.tube(beak, 14, SUNG, 0.8)
	beak = []
	for q: Array in [[1.700, -1.46, 0.070, 0.030], [1.692, -1.60, 0.058, 0.028], [1.685, -1.72, 0.036, 0.020], [1.690, -1.81, 0.003, 0.003]]:
		beak.append([Vector3(0, q[0], q[1]), Vector3.RIGHT * q[2], Vector3.UP * q[3], [HAM, 1.0]])
	h.tube(beak, 12, SUNG, 0.55)
	# mào: năm dải lông bản rộng, vươn lên rồi đổ cong ra sau
	for j in 5:
		var k := (j - 2) / 2.0
		h.feather(Vector3(0.060 * k, 1.885 - 0.035 * absf(k), -1.40 + 0.11 * absf(k)), Vector3(0.50 * k, 1.05 - 0.22 * absf(k), 0.42 + 0.30 * absf(k)), Vector3(0.20 * k, -0.45, 1.0), 0.98 - 0.24 * absf(k), 0.25, [DAU, 1.0], MAO, 0.9, 1.0, -0.62, 0.10 * k, 14, 0.35)
	# lông phủ gốc đuôi
	for j in 26:
		var a := TAU * j / 26.0
		var out := Vector3(sin(a), cos(a), 0)
		h.feather(Vector3(sin(a) * 0.15, 0.13 + cos(a) * 0.12, 1.00 + 0.05 * (j % 3)), Vector3(sin(a) * 0.30, cos(a) * 0.18, 1.0), out, 0.95 + 0.30 * (j % 3), 0.24, [MINH, 1.0], LONG_NHO, 0.52, 1.0, 0.10, 0.0, 5)
	return h.mesh()


static func _wing(h: Long, sx: float) -> void:
	var m := Vector3(sx, 1, 1)
	var swap := func(w: Array) -> Array:
		if sx > 0.0:
			return w
		var o := w.duplicate()
		for i in range(0, o.size(), 2):
			if o[i] >= CANH:
				o[i] -= 3
		return o
	# xương cánh bọc thịt
	var rows := []
	for i in 19:
		var k := i / 18.0
		var a := _arm(k)
		var r := lerpf(0.17, 0.045, pow(k, 0.7))
		rows.append([a[0] * m, Vector3(0, 0, 1) * r * 0.85, Vector3(0, 1, 0) * r * 0.75, swap.call(a[1])])
	h.tube(rows, 10, DA, 0.15)
	var fan := func(a: float) -> Vector3: return Vector3(sin(a) * sx, 0, cos(a))
	# lông bay: 11 sơ cấp ở bàn cánh, 13 thứ cấp, 5 sát thân
	for i in 30:
		var k := i / 29.0
		var a := _arm(k)
		var hand := smoothstep(0.66, 0.80, k)
		h.feather((a[0] + Vector3(0, -0.012 + 0.004 * (i % 2) - 0.0012 * i, 0.02)) * m, fan.call(a[2]) + Vector3(0, -0.02, 0), Vector3.UP, a[3], lerpf(0.36, 0.27, hand), swap.call(a[1]), LONG_CANH, 0.62 + 0.10 * h.rng.randf(), 1.0, lerpf(0.05, -0.05, hand), 0.10 * sx * hand, 8, 0.10)
	# lông phủ xếp tầng, cả mặt trên lẫn mặt dưới cánh
	for face: float in [1.0, -1.0]:
		for row: Array in [[0.56, 34, 0.27, 0.050, 0.46], [0.36, 38, 0.23, 0.080, 0.34], [0.22, 42, 0.20, 0.105, 0.24]]:
			for i in int(row[1]):
				var k := (i + 0.5) / float(row[1])
				var a := _arm(k)
				h.feather((a[0] + Vector3(0, face * (row[3] + 0.010 * (i % 2)), -0.02)) * m, fan.call(a[2] * 0.92) + Vector3(0, -face * 0.03, 0), Vector3.UP * face, a[3] * row[0] * h.rng.randf_range(0.93, 1.06), row[2], swap.call(a[1]), LONG_NHO, row[4] + h.rng.randf_range(-0.05, 0.05), 1.0, 0.03, 0.0, 4)
		# lông vảy nhỏ ôm bắp cánh
		for q in 3:
			for i in 40:
				var k := (i + 0.5 * (q % 2)) / 40.0
				var a := _arm(k)
				var r := lerpf(0.17, 0.05, pow(k, 0.7))
				h.feather((a[0] + Vector3(0, face * r * [0.95, 0.75, 0.25][q], -r * [0.2, 0.8, 1.15][q])) * m, fan.call(a[2] * 0.7) + Vector3(0, face * [0.10, 0.45, 0.9][q], 0), (Vector3.UP * face + Vector3(0, 0, -[0.2, 0.9, 2.0][q])).normalized(), lerpf(0.40, 0.24, k), 0.155, swap.call(a[1]), LONG_NHO, 0.14 + 0.07 * q + h.rng.randf_range(-0.04, 0.04), 1.0, 0.08)


static func _leg(h: Long, sx: float) -> void:
	var m := Vector3(sx, 1, 1)
	var b := CHAN + (0 if sx < 0.0 else 3)
	h.tube([[Vector3(0.17, -0.08, 0.14) * m, Vector3.RIGHT * 0.15, Vector3.BACK * 0.22, [MINH, 1.0]], [HIP * m, Vector3.RIGHT * 0.19, Vector3.BACK * 0.25, [MINH, 0.4, b, 0.6]], [Vector3(0.25, -0.62, 0.28) * m, Vector3.RIGHT * 0.135, Vector3.BACK * 0.16, [b, 1.0]], [Vector3(0.265, -0.88, 0.37) * m, Vector3.RIGHT * 0.07, Vector3.BACK * 0.075, [b, 1.0]]], 12, DA, 0.15)
	# quần lông đùi
	for i in 6:
		for j in 13:
			var a := TAU * (j + 0.5 * (i % 2)) / 13.0
			var k := i / 5.0
			var out := Vector3(sin(a), 0, cos(a))
			h.feather(Vector3(0.265 - 0.03 * k, -0.76 + 0.46 * k, 0.335 - 0.13 * k) * m + out * lerpf(0.080, 0.205, k), Vector3(0, -1, 0.16) + out * 0.10, out, 0.36, 0.17, [b, 1.0], LONG_NHO, 0.60 - 0.30 * k, 1.0, 0.10)
	# ống chân vàng kim, ba ngón trước, một ngón sau, vuốt cong
	h.tube([[Vector3(0.265, -0.82, 0.350) * m, Vector3.RIGHT * 0.066, Vector3.BACK * 0.070, [b, 1.0]], [ANKLE * m, Vector3.RIGHT * 0.072, Vector3.BACK * 0.080, [b, 0.5, b + 1, 0.5]], [Vector3(0.275, -1.22, 0.340) * m, Vector3.RIGHT * 0.052, Vector3.BACK * 0.056, [b + 1, 1.0]], [Vector3(0.28, -1.50, 0.225) * m, Vector3.RIGHT * 0.054, Vector3.BACK * 0.056, [b + 1, 1.0]], [FOOT * m, Vector3.RIGHT * 0.078, Vector3.BACK * 0.072, [b + 1, 0.5, b + 2, 0.5]], [(FOOT + Vector3(0, -0.06, -0.02)) * m, Vector3.RIGHT * 0.03, Vector3.BACK * 0.03, [b + 2, 1.0]]], 10, CHAN_VANG, 0.0)
	for j in 4:
		var a: float = [-0.62, 0.0, 0.62, PI][j]
		var d := Vector3(sin(a) * sx, 0, -cos(a))
		var l := 0.44 if j == 1 else (0.38 if j < 3 else 0.28)
		var toe := []
		for q: Array in [[0.0, 0.0, 0.056], [0.32, 0.050, 0.052], [0.62, 0.030, 0.050], [0.88, -0.040, 0.047], [1.02, -0.085, 0.044], [1.20, -0.175, 0.030], [1.30, -0.300, 0.016], [1.29, -0.410, 0.002]]:
			toe.append([FOOT * m + d * l * q[0] + Vector3(0, q[1], 0), d.cross(Vector3.UP) * q[2], (Vector3.UP + d * 0.8 * float(q[0])).normalized() * q[2], [b + 2, 1.0]])
		h.tube(toe, 9, CHAN_VANG, 1.0)


## Đuôi: UV = ngang, dọc; UV2 = góc xòe ngang, góc xòe đứng; COLOR = loại (0 công, 0.5 lụa lửa, 1 sợi mảnh), dài, ngẫu nhiên, rộng.
static func _build_tail() -> ArrayMesh:
	var h := Long.new()
	h.rng.seed = 21
	var add := func(kind: float, fan: float, high: float, long: float, wide: float, rows: int) -> void:
		var o := h.v.size()
		var r := h.rng.randf()
		for j in rows + 1:
			for i in 3:
				h.put(Vector3(i - 1.0, 0, j / float(rows)), Vector3.UP, Color(kind, long, r, wide), Vector2(i * 0.5, j / float(rows)), Vector2(fan, high), [0, 1.0])
		h.grid(o, rows, 2)
	for j in 9:
		var k := (j - 4) / 4.0
		add.call(0.0, k, 0.10 * (j % 2), 1.0 - 0.34 * absf(k), 1.0 - 0.25 * absf(k), 44)
	for j in 10:
		var k := (j - 4.5) / 4.5
		add.call(0.5, k * 1.10, -0.25 + 0.35 * (j % 3), 0.62 + 0.30 * fmod(j * 0.618, 1.0), 0.70, 34)
	for j in 34:
		add.call(1.0, h.rng.randf_range(-1.25, 1.25), h.rng.randf_range(-0.6, 0.6), h.rng.randf_range(0.40, 0.95), h.rng.randf_range(0.10, 0.22), 26)
	return h.mesh(false)


## Tấm vệt cánh: hai cánh, 16 mẫu theo tuổi, 6 cột từ chóp vào trong.
static func _build_sheet() -> ArrayMesh:
	var h := Long.new()
	for w in 2:
		var o := h.v.size()
		for j in 16:
			for i in 7:
				h.put(Vector3(i, j, 0), Vector3.UP, Color(w, 0, 0), Vector2(i / 6.0, j / 15.0), Vector2.ZERO, [0, 1.0])
		h.grid(o, 15, 6)
	return h.mesh(false)


static func _build_spark() -> ArrayMesh:
	var h := Long.new()
	h.rng.seed = 33
	for q in 460:
		var c := Color(h.rng.randf(), h.rng.randf(), h.rng.randf(), h.rng.randf())
		var o := h.v.size()
		for i in 4:
			h.put(Vector3(i % 2, i / 2, 0), Vector3.UP, c, Vector2(i % 2, i / 2), Vector2([0, 1, 2, 0, 1][q % 5], 0), [0, 1.0])
		h.grid(o, 1, 1)
	return h.mesh(false)
