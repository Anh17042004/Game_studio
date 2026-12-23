class_name HuyenVu
extends Node3D
## Huyền Vũ: long quy mai giáp đá, chân cột có vuốt, chân đặt đất bằng khớp ngược; huyền xà mọc từ đuôi, vắt qua mai rồi vươn đầu về trước.
## Mặt quay về -Z, bàn chân ở y = 0, mai dài chừng 4 đơn vị.

enum {THAN, CO1, CO2, DAU, HAM, CHAN = 5}      # mỗi chân 3 xương: đùi, ống, bàn
const BONES := 17
const RX := 1.55
const RZ := 1.90
const Y0 := 1.10
const TOP := 1.20
const NECK1 := Vector3(0, 1.05, -1.40)
const NECK2 := Vector3(0, 1.22, -1.90)
const SKULL := Vector3(0, 1.42, -2.32)
const JAW := Vector3(0, 1.30, -2.46)
# khớp chân phải: [vai, khuỷu, cổ chân] trước rồi sau
const LEG := [[Vector3(0.92, 1.00, -0.98), Vector3(1.28, 0.66, -1.10), Vector3(1.32, 0.22, -1.24)], [Vector3(0.92, 0.96, 1.00), Vector3(1.28, 0.64, 0.92), Vector3(1.32, 0.22, 1.10)]]
# phiến mai: x, z theo mai (−1..1), độ nhô của chóp
const CELLS: Array[Vector3] = [Vector3(0, -0.74, 0.17), Vector3(0, -0.37, 0.24), Vector3(0, 0.0, 0.28), Vector3(0, 0.37, 0.26), Vector3(0, 0.74, 0.20),
	Vector3(-0.50, -0.52, 0.17), Vector3(0.50, -0.52, 0.17), Vector3(-0.57, -0.17, 0.20), Vector3(0.57, -0.17, 0.20), Vector3(-0.57, 0.18, 0.21), Vector3(0.57, 0.18, 0.21), Vector3(-0.50, 0.53, 0.18), Vector3(0.50, 0.53, 0.18)]
const RIM := 24                    # số phiến viền
const N := 32
const GIRTH := 0.235
const SNAKE := 0.40                # cỡ đầu rắn
const FREE := 10                   # từ điểm này trở lên là cổ rắn, không tì vào mai

enum {GIAP, VIEN, BANG, DA, SUNG, MIENG, MAT, RANG, YEM, VAY}

static var _g := {}
var sk := Skeleton3D.new()
var body := MeshInstance3D.new()
var coil := MeshInstance3D.new()
var head := MeshInstance3D.new()
var jaw := MeshInstance3D.new()
var shade := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var skin := ShaderMaterial.new()           # đầu rắn
var hide := ShaderMaterial.new()           # thân rắn
var dark := ShaderMaterial.new()
var path := PackedVector3Array()
var sides := PackedVector3Array()
var eyes: Array[Vector3] = []               # mắt rùa rồi mắt rắn, toạ độ riêng
var maw := Vector3.ZERO
var bite := Vector3.ZERO                    # miệng rắn
var paws: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


static func warm() -> void:
	if _g.is_empty():
		ThanhLong.warm()
		_g["rua"] = _build()
		_build_snake()


func _init(noise: Texture2D) -> void:
	warm()
	for i in BONES:
		sk.add_bone("x%d" % i)
	var bind := Skin.new()
	bind.set_bind_count(BONES)
	for i in BONES:
		bind.set_bind_bone(i, i)
		bind.set_bind_pose(i, Transform3D.IDENTITY)
	mat.shader = load("res://shaders/huyen_vu.gdshader")
	skin.shader = mat.shader
	hide.shader = load("res://shaders/huyen_xa.gdshader")
	for a: ShaderMaterial in [mat, skin, hide]:
		a.set_shader_parameter("noise", noise)
	skin.set_shader_parameter("snake", 1.0)
	hide.set_shader_parameter("girth", GIRTH)
	body.mesh = _g["rua"]
	body.skin = bind
	body.material_override = mat
	coil.mesh = ThanhLong._g["than"]
	coil.material_override = hide
	head.mesh = _g["dau"]
	head.material_override = skin
	jaw.mesh = _g["ham"]
	jaw.material_override = skin
	dark.shader = load("res://shaders/bong_quy.gdshader")
	var flat := PlaneMesh.new()
	flat.size = Vector2(6.4, 8.0)
	shade.mesh = flat
	shade.material_override = dark
	shade.position.y = 0.012
	add_child(sk)
	sk.add_child(body)
	body.skeleton = NodePath("..")
	for m: MeshInstance3D in [coil, head, jaw, shade]:
		add_child(m)
	for m: MeshInstance3D in [body, coil, head, jaw, shade]:
		m.custom_aabb = AABB(Vector3.ONE * -7.0, Vector3.ONE * 14.0)
		m.sorting_offset = -80.0 if m != shade else -90.0
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	path.resize(N)
	sides.resize(N)
	pose({})


func fade(k: float) -> void:
	for a: ShaderMaterial in [mat, skin, hide, dark]:
		a.set_shader_parameter("fade", k)


## Linh lực: khe mai, mắt và kẽ vảy rực lên.
func power(k: float) -> void:
	for a: ShaderMaterial in [mat, skin, hide]:
		a.set_shader_parameter("power", k)


## Ánh trời hắt vào phía khuất trăng; trong trận đêm tối nên cần nhiều hơn.
func fill(k: float) -> void:
	for a: ShaderMaterial in [mat, skin, hide]:
		a.set_shader_parameter("fill", k)


func moon(d: Vector3) -> void:
	for a: ShaderMaterial in [mat, skin, hide]:
		a.set_shader_parameter("moon", d.normalized())


static func _about(p: Vector3, b: Basis) -> Transform3D:
	return Transform3D(b, p - b * p)


## Xoay ít nhất để đốt xương a0→b0 thành a1→b1.
static func _turn(a0: Vector3, b0: Vector3, a1: Vector3, b1: Vector3) -> Transform3D:
	var q := Basis(Quaternion((b0 - a0).normalized(), (b1 - a1).normalized()))
	return Transform3D(q, a1 - q * a0)


## Dáng. pitch: ngẩng thân; lift: nâng thân; neck: cổ ngẩng; reach: cổ vươn ra; nod, turn: đầu; open: há mỏ;
## step: [trái, phải] nhấc chân trước 0..1; coil: rắn thu cổ lấy đà; strike: rắn phóng ra; hiss: rắn há miệng; now: giờ.
func pose(o: Dictionary) -> void:
	var now: float = o.get("now", 0.0)
	var pitch: float = o.get("pitch", 0.0)
	var neck: float = o.get("neck", 0.0)
	var reach: float = o.get("reach", 0.0)
	var turn: float = o.get("turn", 0.0)
	var base := Transform3D(Basis.IDENTITY, Vector3(0, float(o.get("lift", 0.0)) + 0.018 * sin(now * 1.7), 0)) * _about(Vector3(0, 0.80, 1.05), Basis(Vector3.RIGHT, pitch) * Basis(Vector3.BACK, float(o.get("roll", 0.0))))
	sk.set_bone_pose(THAN, base)
	var x := base * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.22 * reach)) * _about(NECK1, Basis(Vector3.UP, turn * 0.3) * Basis(Vector3.RIGHT, neck * 0.55 + 0.03 * sin(now * 1.7)))
	sk.set_bone_pose(CO1, x)
	x = x * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.16 * reach)) * _about(NECK2, Basis(Vector3.UP, turn * 0.4) * Basis(Vector3.RIGHT, neck * 0.35 + 0.03 * sin(now * 1.7 - 0.8)))
	sk.set_bone_pose(CO2, x)
	var open: float = o.get("open", 0.0)
	x = x * _about(SKULL, Basis(Vector3.UP, turn * 0.4) * Basis(Vector3.RIGHT, float(o.get("nod", 0.0)) - pitch * 0.55 + open * 0.16))
	sk.set_bone_pose(DAU, x)
	sk.set_bone_pose(HAM, x * _about(JAW, Basis(Vector3.RIGHT, -0.62 * open - 0.03)))
	eyes = [x * Vector3(-0.38, 1.60, -2.88), x * Vector3(0.38, 1.60, -2.88)]
	maw = x * Vector3(0, 1.22, -3.05)
	var step: Array = o.get("step", [0.0, 0.0])
	for i in 4:
		var m := Vector3(-1.0 if i % 2 == 0 else 1.0, 1, 1)
		var r: Array = LEG[i / 2]
		var a0: Vector3 = r[0] * m
		var b0: Vector3 = r[1] * m
		var c0: Vector3 = r[2] * m
		var up: float = step[i % 2] if i < 2 else 0.0
		var a1 := base * a0
		var goal := c0 + Vector3(0.06 * m.x, 0.95, -0.42) * up
		var pole := (b0 - (a0 + c0) * 0.5).normalized()
		var j := BachHo._joint(a1, goal, a0.distance_to(b0), b0.distance_to(c0), pole)
		sk.set_bone_pose(CHAN + i * 3, _turn(a0, b0, a1, j[0]))
		sk.set_bone_pose(CHAN + i * 3 + 1, _turn(b0, c0, j[0], j[1]))
		sk.set_bone_pose(CHAN + i * 3 + 2, Transform3D(Basis.IDENTITY, j[1]) * Transform3D(Basis(Vector3.RIGHT, 0.55 * up), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -c0))
		if i < 2:
			paws[i] = j[1] + Vector3(0, -0.15, -0.35)
	_lay(o, base, now)


## Đường thân rắn, từ gốc đuôi rùa tới gáy rắn. Các điểm tì mai lấy độ cao theo mặt mai.
const LINE: Array[Vector3] = [Vector3(0.0, 0.98, 1.45), Vector3(0.12, 0.84, 2.12), Vector3(0.95, 0.98, 2.42), Vector3(1.66, 1.38, 1.72), Vector3(1.45, 0, 0.88), Vector3(0.72, 0, 0.42), Vector3(-0.28, 0, 0.20), Vector3(-1.12, 0, -0.08), Vector3(-1.72, 1.42, -0.66), Vector3(-1.62, 1.44, -1.42),
	Vector3(-0.98, 1.78, -1.78), Vector3(-0.16, 2.20, -1.52), Vector3(0.56, 2.66, -1.16), Vector3(1.00, 3.08, -1.36), Vector3(0.98, 3.20, -1.92), Vector3(0.74, 3.02, -2.46)]
static var _ks := PackedFloat32Array()


static func _at(p: Array[Vector3], f: float) -> Vector3:
	var i := clampi(int(f), 0, p.size() - 2)
	return p[i].cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, p.size() - 1)], f - i)


func _lay(o: Dictionary, base: Transform3D, now: float) -> void:
	var strike: float = o.get("strike", 0.0)
	var wind: float = o.get("coil", 0.0)
	var p: Array[Vector3] = []
	for i in LINE.size():
		var q := LINE[i]
		if q.y == 0.0:
			q.y = dome(q.x, q.z) + 0.30
		var k := maxf(i - FREE + 1, 0.0) / (LINE.size() - FREE)
		if k > 0.0:
			# cổ rắn lắc lư rình mồi, thu về rồi phóng ra
			q += Vector3(0.20 * sin(now * 1.5 - i * 0.55), 0.09 * sin(now * 2.1 - i * 0.7), 0.0) * k
			q += Vector3(0.10, 0.10, 0.62) * wind * k * k
			q += Vector3(-0.35, -0.62, -1.75) * strike * k * k
		p.append(base * q)
	if _ks.is_empty():
		# chia đều theo chiều dài để vảy không co giãn
		var sum := PackedFloat32Array([0.0])
		for i in range(1, 301):
			sum.append(sum[i - 1] + _at(p, (i - 1) / 300.0 * (p.size() - 1)).distance_to(_at(p, i / 300.0 * (p.size() - 1))))
		var j := 0
		for i in N:
			while j < 300 and sum[j] < sum[300] * i / (N - 1):
				j += 1
			_ks.append(j / 300.0 * (p.size() - 1))
	for i in N:
		path[N - 1 - i] = _at(p, _ks[i])
	var hub := base * Vector3(0, 0.75, 0)
	for i in N:
		var t := (path[maxi(i - 1, 0)] - path[mini(i + 1, N - 1)]).normalized()
		var out := (path[i] - hub).normalized().lerp(Vector3.UP, smoothstep(14.0, 7.0, i))
		sides[i] = t.cross(out).normalized()
	hide.set_shader_parameter("path", path)
	hide.set_shader_parameter("side", sides)
	# đầu rắn nhìn thẳng ra trước, song song với đầu rùa
	var look := (path[0] - path[1]).normalized().lerp(Vector3(-0.10 + 0.12 * sin(now * 1.5 - 8.5), -0.24 - 0.10 * strike, -1.0).normalized(), 0.82).normalized()
	look = (base.basis * look).normalized().lerp(look, 0.6).normalized()
	var rx := look.cross(Vector3.UP).normalized()
	var b := Basis(rx, rx.cross(look), -look).scaled(Vector3.ONE * SNAKE)
	var hiss: float = o.get("hiss", 0.0)
	var h := Transform3D(b, path[0] + look * 0.02)
	head.transform = h * Transform3D(Basis(Vector3.RIGHT, 0.34 * hiss), Vector3.ZERO)
	jaw.transform = h * _about(Vector3(0, -0.08, -0.42), Basis(Vector3.RIGHT, -0.72 * hiss - 0.02))
	bite = h * Vector3(0, -0.12, -1.6)
	eyes.append_array([head.transform * Vector3(-0.53, 0.30, -1.08), head.transform * Vector3(0.53, 0.30, -1.08)])


## Mặt mai chưa kể gờ phiến.
static func dome(x: float, z: float) -> float:
	return _crown(Vector2(x / RX, z / RZ).length())


static func _crown(r: float) -> float:
	return Y0 + TOP * pow(maxf(1.0 - pow(r, 2.1), 0.0), 0.74)


## Phiến gần nhất: [khoảng cách, hiệu tới phiến kế, số phiến].
static func _cell(p: Vector2) -> Vector3:
	var a := 9.0
	var b := 9.0
	var id := 0
	for i in CELLS.size() + 2:
		var c: Vector2
		if i < CELLS.size():
			c = Vector2(CELLS[i].x, CELLS[i].y)
		else:
			# hai phiến viền gần nhất
			var f := fposmod(atan2(p.x, p.y) / TAU * RIM, RIM)
			var j := floorf(f) if i == CELLS.size() else floorf(f) + (1.0 if fmod(f, 1.0) > 0.5 else -1.0)
			var g := (j + 0.5) / RIM * TAU
			c = Vector2(sin(g), cos(g)) * 0.985
		var d := p.distance_to(c)
		if d < a:
			b = a
			a = d
			id = i
		elif d < b:
			b = d
	return Vector3(a, b - a, id)


# ---------- dựng khối ----------

static func _c(kind: int, along := 0.5, rnd := 0.5, size := 0.5) -> Color:
	return Color(kind / 10.0, along, rnd, size)


## Ống cong: đường tâm, bán kính, số nấc, số cạnh. flat < 1 thì dẹt.
static func _tube(h: BachHo.Khoi, line: Array, rad: Array, steps: int, n: int, kind: int, w: Array, flat := 1.0, size := 0.5, rnd := 0.5) -> void:
	var p: Array[Vector3] = []
	p.assign(line)
	var rows := []
	var last := Vector3.ZERO
	for i in steps + 1:
		var f := i / float(steps) * (line.size() - 1)
		var j := mini(int(f), line.size() - 2)
		var d := (_at(p, minf(f + 0.06, line.size() - 1.0)) - _at(p, maxf(f - 0.06, 0.0))).normalized()
		var x := d.cross(Vector3.UP if absf(d.y) < 0.92 else Vector3.BACK).normalized()
		if last != Vector3.ZERO:
			x = (last - d * last.dot(d)).normalized()
		last = x
		var r: float = lerpf(rad[j], rad[j + 1], smoothstep(0.0, 1.0, f - j) if j else f - j)
		rows.append([_at(p, f), x * r, d.cross(x) * r * flat, w])
	var at := h.v.size()
	h.skin(rows, n, func(_p: Vector3, _a: float) -> Color: return Color())
	for i in range(at, h.v.size()):
		h.c[i] = _c(kind, float((i - at) / n) / steps, rnd, size)


static func _ball(h: BachHo.Khoi, o: Vector3, r: Vector3, out: Vector3, w: Array) -> void:
	var x := out.cross(Vector3.UP).normalized()
	var y := x.cross(out)
	var rows := []
	for i in 10:
		var a := PI * i / 9.0
		rows.append([o + out * cos(a) * r.z, x * maxf(sin(a), 0.01) * r.x, y * maxf(sin(a), 0.01) * r.y, w])
	var at := h.v.size()
	h.skin(rows, 18, func(_p: Vector3, _a: float) -> Color: return Color())
	for i in range(at, h.v.size()):
		var d := h.v[i] - o
		# g, b: chỗ đứng trên tròng mắt, để vẽ con ngươi
		h.c[i] = Color(MAT / 10.0, 0.5 + 0.5 * d.dot(x) / r.x, 0.5 + 0.5 * d.dot(y) / r.y, 0.5)


static func _build() -> ArrayMesh:
	var h := BachHo.Khoi.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var plain := _shell(h, rng)
	# cổ: da nhăn từng ngấn
	var rows := []
	for r: Array in BachHo._soft([[-1.05, 0.98, 0.50, 0.40], [-1.45, 1.05, 0.50, 0.42], [-1.80, 1.18, 0.44, 0.39], [-2.10, 1.32, 0.38, 0.35], [-2.35, 1.44, 0.36, 0.33]], 9):
		var z: float = r[0]
		var fold := 1.0 + 0.045 * sin(z * 34.0)
		var w: Array
		if z > -1.40:
			w = [THAN, 1.0 - smoothstep(-1.20, -1.55, z), CO1, smoothstep(-1.20, -1.55, z)]
		elif z > -1.95:
			w = [CO1, 1.0 - smoothstep(-1.70, -2.0, z), CO2, smoothstep(-1.70, -2.0, z)] if z < -1.55 else [THAN, 1.0 - smoothstep(-1.20, -1.55, z), CO1, smoothstep(-1.20, -1.55, z)]
		else:
			w = [CO2, 1.0 - smoothstep(-2.05, -2.35, z), DAU, smoothstep(-2.05, -2.35, z)]
		rows.append([Vector3(0, r[1], z), Vector3.RIGHT * r[2] * fold, Vector3.UP * r[3] * fold, w])
	h.skin(rows, 40, func(_p: Vector3, a: float) -> Color: return _c(DA, 0.0, 0.5, 0.55 if cos(a) > -0.3 else 0.75))
	# gai cổ ba hàng
	for i in 5:
		for j in 3:
			var z := -1.62 - 0.155 * i
			var a: float = [-0.75, 0.0, 0.75][j]
			var y := lerpf(1.12, 1.42, (-1.62 - z) / 0.75)
			var o := Vector3(sin(a) * 0.40, y + cos(a) * 0.34, z)
			var d := Vector3(sin(a), cos(a), 0)
			var l := 0.20 + 0.05 * (i % 2) + (0.06 if j == 1 else 0.0)
			_tube(h, [o - d * 0.06, o + d * l * 0.5 + Vector3(0, 0, 0.05), o + d * l + Vector3(0, 0, 0.17)], [0.095, 0.055, 0.004], 5, 7, SUNG, [CO1 if z > -1.8 else CO2, 1.0], 1.0, 0.5, rng.randf())
	_skull(h, rng)
	for i in 4:
		_leg(h, i, rng)
	# mặt mai nhớ chỗ đứng trước khi nổi gờ, để khe sáng khớp với khối
	var arr := h.boned().surface_get_arrays(0)
	for i in plain.size():
		arr[Mesh.ARRAY_TEX_UV][i].x = plain[i].y
		arr[Mesh.ARRAY_TEX_UV2][i].x = plain[i].x
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out



## Mai: phiến lục giác nổi khối, chóp nhọn ngả sau, vành dày răng cưa, yếm bụng, gai đá và tinh thể băng.
static func _shell(h: BachHo.Khoi, rng: RandomNumberGenerator) -> PackedVector2Array:
	const K := 216
	const D := 58
	var rows := []
	for i in D + 1:
		var r := maxf(sin(PI * 0.5 * i / D), 0.004)
		rows.append([Vector3(0, _crown(r), 0), Vector3.RIGHT * RX * r, Vector3.BACK * RZ * r, [THAN, 1.0]])
	for q: Array in [[1.06, 0.015], [1.13, -0.01], [1.17, -0.07], [1.13, -0.15], [1.02, -0.20], [1.02, -0.20], [0.90, -0.30], [0.72, -0.42], [0.45, -0.47], [0.02, -0.48]]:
		rows.append([Vector3(0, Y0 + q[1], 0), Vector3.RIGHT * RX * q[0], Vector3.BACK * RZ * q[0], [THAN, 1.0]])
	h.skin(rows, K, func(_p: Vector3, _a: float) -> Color: return Color())
	var plain := PackedVector2Array()
	for i in (D + 1) * K:
		plain.append(Vector2(h.v[i].x, h.v[i].z))
	for i in h.v.size():
		var row := i / K
		var p := h.v[i]
		var flat := Vector2(p.x / RX, p.z / RZ)
		var a := atan2(flat.x, flat.y)
		if row <= D:
			var c := _cell(flat)
			var peak := CELLS[int(c.z)].z if c.z < CELLS.size() else 0.05
			var up := Vector3(p.x / (RX * RX), (p.y - Y0) / (TOP * TOP) + 0.12, p.z / (RZ * RZ)).normalized()
			var plate := 0.075 * smoothstep(0.012, 0.085, c.y)
			# vân tuổi: bậc đồng tâm quanh chóp
			var ring := c.x * 17.0
			plate += 0.014 * (smoothstep(0.25, 0.75, fposmod(ring, 1.0)) - fposmod(ring, 1.0)) * 1.6
			var tip := pow(maxf(1.0 - c.x / 0.30, 0.0), 1.5) * peak
			h.v[i] = p + up * plate + (up + Vector3(0, 0.1, 0.55)).normalized() * tip + up * 0.012 * sin(p.x * 23.0 + p.z * 7.0) * sin(p.z * 19.0)
			h.c[i] = _c(GIAP, clampf(tip / 0.2, 0.0, 1.0), fposmod(c.z * 0.618, 1.0), 0.5)
		elif row <= D + 5:
			# răng cưa: mỗi phiến viền nhô một mũi, càng ra sau càng nhọn
			var tooth := pow(1.0 - absf(fposmod(a / TAU * RIM, 1.0) - 0.5) * 2.0, 1.4)
			var back := 0.45 + 0.55 * smoothstep(-0.6, 0.6, flat.y / flat.length())
			var k: float = [0.3, 0.75, 1.0, 0.75, 0.3][row - D - 1]
			var push := (tooth * 0.24 - 0.05) * k * back
			h.v[i] = Vector3(p.x * (1.0 + push), p.y - 0.05 * tooth * k + 0.05 * back * k, p.z * (1.0 + push))
			h.c[i] = _c(VIEN, tooth, 0.5, 0.5)
		else:
			h.c[i] = _c(YEM, 0.5, 0.5, 0.5)
	# gai đá trên vành
	for i in RIM:
		var a := (i + 0.5) / RIM * TAU
		var f := Vector3(sin(a), 0, cos(a))
		if f.z < -0.72:
			continue
		var o := Vector3(f.x * RX * 1.10, Y0 + 0.02, f.z * RZ * 1.10)
		var d := Vector3(f.x, 0.42, f.z + 0.35).normalized()
		var l := 0.30 + 0.16 * smoothstep(-0.5, 0.8, f.z) + rng.randf_range(-0.05, 0.05)
		_tube(h, [o - d * 0.10, o + d * l * 0.55, o + d * l + Vector3(0, 0.05, 0.06)], [0.135, 0.085, 0.005], 6, 7, VIEN, [THAN, 1.0], 0.75, 0.5, rng.randf())
	# cụm tinh thể băng mọc quanh chóp phiến
	for q: Array in [[0, 0.17, 0.62, 3], [0, 0.54, 0.72, 4], [0, 0.88, 0.50, 3], [-0.36, 0.36, 0.40, 2], [0.36, 0.36, 0.40, 2], [-0.74, 0.36, 0.46, 3], [0.74, 0.36, 0.46, 3], [-0.72, -0.02, 0.34, 2], [0.72, -0.02, 0.34, 2], [-0.28, -0.44, 0.30, 2], [0.28, -0.44, 0.30, 2]]:
		var o := Vector3(q[0] * RX, 0, q[1] * RZ)
		o.y = dome(o.x, o.z)
		var up := Vector3(o.x * 0.55, o.y - 0.5, o.z * 0.40 + 0.5).normalized()
		for j in q[3]:
			var lean := (up + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.4, 0.4)) * (0.35 + 0.5 * float(j > 0))).normalized()
			var l: float = q[2] * (1.0 if j == 0 else rng.randf_range(0.45, 0.72))
			var r := 0.085 * sqrt(l / 0.6)
			var s := o + Vector3(rng.randf_range(-0.10, 0.10), 0, rng.randf_range(-0.10, 0.10)) * float(j > 0)
			_tube(h, [s - lean * 0.06, s + lean * l * 0.38, s + lean * l * 0.76, s + lean * l], [r * 0.85, r, r * 0.86, 0.004], 3, 6, BANG, [THAN, 1.0], 1.0, 0.5, rng.randf())
	return plain


## Đầu long quy: sọ góc cạnh, mỏ khoằm, gờ mày nối sừng, vương miện gai sau gáy, râu thịt.
static func _skull(h: BachHo.Khoi, rng: RandomNumberGenerator) -> void:
	var W := [DAU, 1.0]
	var at := h.v.size()
	var rows := []
	for r: Array in BachHo._soft([[-2.08, 1.42, 0.30, 0.28], [-2.26, 1.47, 0.42, 0.37], [-2.50, 1.51, 0.49, 0.39], [-2.76, 1.50, 0.47, 0.35], [-3.00, 1.46, 0.37, 0.29], [-3.20, 1.42, 0.28, 0.24], [-3.36, 1.38, 0.18, 0.18], [-3.46, 1.33, 0.01, 0.02]], 7):
		rows.append([Vector3(0, r[1], r[0]), Vector3.RIGHT * maxf(r[2], 0.004), Vector3.UP * maxf(r[3], 0.004), W])
	h.skin(rows, 48, func(_p: Vector3, _a: float) -> Color: return Color())
	for i in range(at, h.v.size()):
		var p := h.v[i]
		var q := Vector3(absf(p.x), p.y, p.z)
		var bed := q.y < 1.285 and q.z < -2.42
		# vuông vức: trán phẳng, má bạnh
		q.y = minf(q.y, lerpf(1.88, 1.62, smoothstep(-2.6, -3.3, q.z)) - 0.10 * smoothstep(0.10, 0.45, q.x))
		q += Vector3(0.7, 0.5, 0) * 0.10 * ThanhLong._bump(ThanhLong._near(q, Vector3(0.20, 1.68, -3.12), Vector3(0.46, 1.80, -2.55)), 0.10)
		q -= Vector3(0.9, 0.1, 0) * 0.10 * ThanhLong._bump(q.distance_to(Vector3(0.40, 1.59, -2.88)), 0.13)
		q += Vector3(1.0, 0, 0) * 0.10 * ThanhLong._bump(ThanhLong._near(q, Vector3(0.36, 1.40, -2.95), Vector3(0.52, 1.36, -2.45)), 0.10)
		q += Vector3(0.3, 0.7, 0) * 0.05 * ThanhLong._bump(q.distance_to(Vector3(0.11, 1.56, -3.30)), 0.07)
		q -= Vector3(0.2, 0.5, -0.6) * 0.05 * ThanhLong._bump(q.distance_to(Vector3(0.10, 1.55, -3.37)), 0.04)
		if q.z < -2.42:
			q.y = maxf(q.y, 1.285 + 0.05 * smoothstep(0.30, 0.0, q.x))
		h.v[i] = Vector3(q.x * signf(p.x), q.y, q.z)
		h.c[i] = _c(MIENG, 0.6, 0.5, 0.5) if bed and q.x < 0.40 else _c(DA, 0.0, 0.5, 0.35)
	# hàm dưới dày
	at = h.v.size()
	rows = []
	for r: Array in BachHo._soft([[-2.20, 1.20, 0.30, 0.14], [-2.42, 1.17, 0.44, 0.19], [-2.70, 1.14, 0.44, 0.19], [-2.98, 1.14, 0.35, 0.16], [-3.20, 1.15, 0.23, 0.13], [-3.36, 1.18, 0.02, 0.04]], 6):
		rows.append([Vector3(0, r[1], r[0]), Vector3.RIGHT * maxf(r[2], 0.004), Vector3.UP * maxf(r[3], 0.004), [HAM, 1.0]])
	h.skin(rows, 36, func(_p: Vector3, _a: float) -> Color: return Color())
	for i in range(at, h.v.size()):
		var p := h.v[i]
		var bed := p.y > 1.245 and p.z < -2.46
		p.y = minf(p.y, 1.262 - 0.05 * smoothstep(0.28, 0.0, absf(p.x)))
		h.v[i] = p
		h.c[i] = _c(MIENG, 0.4, 0.5, 0.5) if bed else _c(DA, 0.0, 0.5, 0.35)
	_tube(h, [Vector3(0, 1.20, -2.45), Vector3(0, 1.24, -2.75), Vector3(0, 1.25, -3.00), Vector3(0, 1.28, -3.16)], [0.13, 0.15, 0.11, 0.01], 8, 10, MIENG, [HAM, 1.0], 0.35, 0.9)
	# mỏ trên khoằm, mỏ dưới hếch
	_tube(h, [Vector3(0, 1.45, -3.02), Vector3(0, 1.46, -3.26), Vector3(0, 1.36, -3.48), Vector3(0, 1.16, -3.56), Vector3(0, 0.98, -3.50)], [0.26, 0.245, 0.160, 0.075, 0.004], 16, 16, SUNG, W, 0.72, 0.5, 0.2)
	_tube(h, [Vector3(0, 1.13, -3.00), Vector3(0, 1.12, -3.20), Vector3(0, 1.17, -3.36), Vector3(0, 1.32, -3.42)], [0.22, 0.19, 0.105, 0.004], 11, 14, SUNG, [HAM, 1.0], 0.60, 0.5, 0.2)
	for sx: float in [-1.0, 1.0]:
		var m := Vector3(sx, 1, 1)
		# mép mỏ sừng
		_tube(h, [Vector3(0.10, 1.30, -3.40) * m, Vector3(0.27, 1.29, -3.18) * m, Vector3(0.41, 1.28, -2.88) * m, Vector3(0.50, 1.33, -2.58) * m, Vector3(0.49, 1.42, -2.36) * m], [0.060, 0.066, 0.064, 0.058, 0.010], 14, 9, SUNG, W, 1.0, 0.5, 0.1)
		_tube(h, [Vector3(0.10, 1.21, -3.30) * m, Vector3(0.25, 1.20, -3.12) * m, Vector3(0.39, 1.19, -2.85) * m, Vector3(0.45, 1.20, -2.58) * m], [0.050, 0.056, 0.054, 0.012], 12, 8, SUNG, [HAM, 1.0], 1.0, 0.5, 0.1)
		# nanh
		for q: Array in [[0.22, -3.22, 0.25, 0.046], [0.31, -3.07, 0.13, 0.032], [0.37, -2.93, 0.16, 0.036], [0.42, -2.78, 0.10, 0.028]]:
			var o := Vector3(q[0], 1.29, q[1]) * m
			_tube(h, [o, o + Vector3(sx * 0.02, -q[2] * 0.6, -0.02), o + Vector3(0, -q[2], 0.03)], [q[3], q[3] * 0.72, 0.003], 6, 8, RANG, W)
		for q: Array in [[0.18, -3.16, 0.20, 0.040], [0.33, -2.98, 0.11, 0.030], [0.38, -2.84, 0.09, 0.026]]:
			var o := Vector3(q[0], 1.20, q[1]) * m
			_tube(h, [o, o + Vector3(sx * 0.015, q[2] * 0.6, -0.02), o + Vector3(0, q[2], 0.02)], [q[3], q[3] * 0.72, 0.003], 6, 8, RANG, [HAM, 1.0])
		_ball(h, Vector3(0.365, 1.595, -2.885) * m, Vector3(0.088, 0.070, 0.070), Vector3(sx * 0.86, 0.10, -0.50).normalized(), W)
		# mí và gờ mày hung tợn, chạy liền ra sừng
		_tube(h, [Vector3(0.24, 1.60, -3.10) * m, Vector3(0.37, 1.675, -2.95) * m, Vector3(0.46, 1.745, -2.74) * m, Vector3(0.45, 1.80, -2.50) * m], [0.030, 0.082, 0.098, 0.050], 12, 9, SUNG, W, 0.85, 0.5, 0.0)
		_tube(h, [Vector3(0.30, 1.515, -3.02) * m, Vector3(0.42, 1.505, -2.88) * m, Vector3(0.47, 1.54, -2.72) * m], [0.018, 0.040, 0.012], 7, 7, DA, W, 1.0, 0.3)
		_tube(h, [Vector3(0.36, 1.74, -2.56) * m, Vector3(0.47, 1.98, -2.32) * m, Vector3(0.60, 2.24, -2.02) * m, Vector3(0.66, 2.54, -1.86) * m, Vector3(0.60, 2.82, -1.88) * m], [0.125, 0.115, 0.086, 0.050, 0.004], 22, 11, SUNG, W, 1.0, 0.5, 0.4)
		_tube(h, [Vector3(0.52, 2.08, -2.22) * m, Vector3(0.70, 2.20, -2.02) * m, Vector3(0.86, 2.40, -1.92) * m], [0.070, 0.045, 0.004], 9, 8, SUNG, W, 1.0, 0.5, 0.4)
		# gai má
		for i in 4:
			var o := Vector3(0.50, 1.24 + 0.115 * i, -2.52 + 0.05 * i)
			var l := 0.24 + 0.06 * (i % 2) + 0.04 * i
			_tube(h, [(o - Vector3(0.10, 0, 0)) * m, (o + Vector3(0.55, 0.05 * (i - 1), 0.35) * l) * m, (o + Vector3(0.85, 0.16 * (i - 1), 0.95) * l) * m], [0.085, 0.060, 0.004], 8, 8, SUNG, W, 0.8, 0.5, rng.randf())
		# râu thịt dưới cằm
		for i in 3:
			var o := Vector3(0.09 + 0.10 * i, 1.03, -3.12 + 0.20 * i)
			var l := 0.42 - 0.08 * i
			_tube(h, [o * m, (o + Vector3(0.05, -0.45, -0.05) * l) * m, (o + Vector3(0.10, -0.85, 0.12) * l) * m, (o + Vector3(0.05, -1.05, 0.42) * l) * m], [0.040, 0.028, 0.018, 0.003], 9, 7, DA, [HAM, 1.0], 1.0, 0.2)
	# vương miện gai sau gáy
	for i in 9:
		var a := lerpf(-1.75, 1.75, i / 8.0)
		var d := Vector3(sin(a), cos(a), 0)
		var o := Vector3(0, 1.46, -2.26) + d * Vector3(0.38, 0.34, 0)
		var l := 0.50 - 0.05 * absf(i - 4) + 0.07 * (i % 2)
		_tube(h, [o - d * 0.06, o + d * l * 0.42 + Vector3(0, 0, 0.12), o + d * l * 0.78 + Vector3(0, 0.03, 0.40)], [0.105, 0.072, 0.004], 9, 8, SUNG, W, 0.65, 0.5, rng.randf())
	# phiến sừng sống mũi
	for i in 5:
		var o := Vector3(0, 1.66 + 0.045 * i, -3.18 + 0.17 * i)
		_tube(h, [o - Vector3(0, 0.05, 0), o + Vector3(0, 0.07 + 0.012 * i, 0.03), o + Vector3(0, 0.12 + 0.02 * i, 0.12)], [0.085, 0.052, 0.004], 5, 7, SUNG, W, 1.0, 0.5, rng.randf())


static func _leg(h: BachHo.Khoi, i: int, rng: RandomNumberGenerator) -> void:
	var sx := -1.0 if i % 2 == 0 else 1.0
	var m := Vector3(sx, 1, 1)
	var b := CHAN + i * 3
	var r: Array = LEG[i / 2]
	var s: Vector3 = r[0]
	var e: Vector3 = r[1]
	var a: Vector3 = r[2]
	var at := h.v.size()
	var thin := [[s + Vector3(-0.40, 0.08, 0), 0.40, 0.50, [THAN, 1.0]], [s.lerp(e, 0.25), 0.47, 0.50, [THAN, 0.25, b, 0.75]], [s.lerp(e, 0.70), 0.44, 0.45, [b, 1.0]], [e, 0.385, 0.40, [b, 0.5, b + 1, 0.5]], [e.lerp(a, 0.5), 0.345, 0.36, [b + 1, 1.0]], [a + Vector3(0, 0.03, 0), 0.340, 0.37, [b + 1, 0.5, b + 2, 0.5]], [Vector3(a.x, 0.09, a.z - 0.05), 0.42, 0.46, [b + 2, 1.0]], [Vector3(a.x, 0.02, a.z - 0.06), 0.42, 0.46, [b + 2, 1.0]], [Vector3(a.x, 0.0, a.z - 0.06), 0.004, 0.004, [b + 2, 1.0]]]
	for q: Array in thin:
		q[0] = q[0] * m
	BachHo._limb(h, thin, 34, func(_p: Vector3, _a: float) -> Color: return _c(DA, 0.0, 0.5, 0.80))
	# bắp thịt và nếp da
	for j in range(at, h.v.size()):
		var p := h.v[j]
		var c := s.lerp(e, clampf((s.y - p.y) / (s.y - e.y), 0.0, 1.0)) if p.y > e.y else e.lerp(a, clampf((e.y - p.y) / (e.y - a.y), 0.0, 1.0))
		var out := (p - c * m) * Vector3(1, 0, 1)
		var g := atan2(out.x * sx, -out.z)
		var k := 0.07 * ThanhLong._bump(p.y - 0.82, 0.20) * (0.5 + 0.5 * cos(g * 2.0 - 0.8)) + 0.05 * ThanhLong._bump(p.y - 0.46, 0.13) * (0.5 + 0.5 * cos(g * 3.0)) + 0.018 * sin(p.y * 42.0) * smoothstep(0.9, 0.6, p.y) * smoothstep(0.10, 0.2, p.y)
		h.v[j] = p + out.normalized() * k
	# phiến giáp mọc trên bắp chân
	for u in 4:
		for t in 3:
			var y := 0.84 - 0.165 * u
			var c := s.lerp(e, clampf((s.y - y) / (s.y - e.y), 0.0, 1.0)) if y > e.y else e.lerp(a, clampf((e.y - y) / (e.y - a.y), 0.0, 1.0))
			var g := -0.45 + 0.80 * (t + 0.5 * (u % 2))
			var d := Vector3(sin(g), 0, -cos(g))
			var wide: float = lerpf(0.45, 0.35, u / 3.0)
			var o := Vector3(c.x, y, c.z) + d * wide * 0.97
			var w := [b, 1.0] if y > e.y + 0.06 else ([b, 0.5, b + 1, 0.5] if y > e.y - 0.08 else [b + 1, 1.0])
			_tube(h, [(o - d * 0.06 + Vector3(0, -0.02, 0)) * m, (o + d * 0.035 + Vector3(0, 0.0, 0)) * m, (o + d * 0.075 + Vector3(0, 0.035, 0)) * m, (o + d * 0.125 + Vector3(0, 0.12, 0)) * m], [0.205, 0.165, 0.085, 0.004], 6, 8, VIEN, w, 0.62, 0.5, rng.randf())
	# bốn ngón, vuốt cong bám đá
	for j in 4:
		var g: float = [-0.78, -0.26, 0.26, 0.78][j]
		var d := Vector3(sin(g), 0, -cos(g))
		var o := Vector3(a.x, 0.13, a.z - 0.06) + d * 0.26
		_tube(h, [o * m, (o + d * 0.16 + Vector3(0, 0.05, 0)) * m, (o + d * 0.30 + Vector3(0, 0.02, 0)) * m, (o + d * 0.37 + Vector3(0, -0.03, 0)) * m], [0.140, 0.135, 0.110, 0.030], 9, 10, DA, [b + 2, 1.0], 1.0, 0.5)
		_tube(h, [(o + d * 0.24 + Vector3(0, 0.03, 0)) * m, (o + d * 0.44 + Vector3(0, 0.08, 0)) * m, (o + d * 0.60 + Vector3(0, 0.0, 0)) * m, (o + d * 0.66 + Vector3(0, -0.15, 0)) * m], [0.092, 0.088, 0.055, 0.004], 12, 9, SUNG, [b + 2, 1.0], 1.0, 0.5, 0.8)


## Đầu huyền xà: sọ tam giác, gờ mày, hai sừng nhỏ, vây mang xòe, nanh dài, lưỡi chẻ.
static func _build_snake() -> void:
	var h := BachHo.Khoi.new()
	var W := [0, 0.0]
	var rows := []
	for r: Array in BachHo._soft([[0.30, 0.0, 0.46, 0.44], [0.0, 0.03, 0.52, 0.47], [-0.32, 0.09, 0.70, 0.48], [-0.66, 0.12, 0.80, 0.45], [-1.02, 0.10, 0.66, 0.40], [-1.36, 0.06, 0.47, 0.32], [-1.66, 0.03, 0.36, 0.26], [-1.90, -0.01, 0.24, 0.17], [-2.02, -0.03, 0.02, 0.02]], 7):
		rows.append([Vector3(0, r[1], r[0]), Vector3.RIGHT * r[2], Vector3.UP * r[3], W])
	h.skin(rows, 44, func(_p: Vector3, _a: float) -> Color: return Color())
	for i in h.v.size():
		var p := h.v[i]
		var q := Vector3(absf(p.x), p.y, p.z)
		var bed := q.y < -0.09 and q.z < -0.40
		q.y = minf(q.y, 0.50 - 0.22 * smoothstep(-0.8, -1.9, q.z))
		q += Vector3(0.8, 0.5, 0) * 0.13 * ThanhLong._bump(ThanhLong._near(q, Vector3(0.28, 0.36, -1.55), Vector3(0.62, 0.46, -0.70)), 0.13)
		q -= Vector3(0.9, 0.2, 0) * 0.12 * ThanhLong._bump(q.distance_to(Vector3(0.56, 0.27, -1.10)), 0.17)
		q -= Vector3(0.3, 0.4, -0.5) * 0.07 * ThanhLong._bump(q.distance_to(Vector3(0.15, 0.14, -1.88)), 0.05)
		if q.z < -0.40:
			q.y = maxf(q.y, -0.09 + 0.06 * smoothstep(0.4, 0.0, q.x))
		h.v[i] = Vector3(q.x * signf(p.x), q.y, q.z)
		h.c[i] = _c(MIENG, 0.6) if bed and q.x < 0.62 else _c(DA, 0.0, 0.5, 0.75)
	for sx: float in [-1.0, 1.0]:
		var m := Vector3(sx, 1, 1)
		_ball(h, Vector3(0.500, 0.285, -1.100) * m, Vector3(0.135, 0.110, 0.105), Vector3(sx * 0.82, 0.12, -0.55).normalized(), W)
		_tube(h, [Vector3(0.24, 0.32, -1.62) * m, Vector3(0.44, 0.41, -1.32) * m, Vector3(0.62, 0.49, -0.98) * m, Vector3(0.68, 0.56, -0.55) * m], [0.03, 0.10, 0.125, 0.05], 12, 9, SUNG, W, 0.8, 0.5, 0.0)
		_tube(h, [Vector3(0.50, 0.46, -0.78) * m, Vector3(0.64, 0.78, -0.42) * m, Vector3(0.80, 1.08, 0.08) * m, Vector3(0.82, 1.42, 0.40) * m], [0.15, 0.125, 0.075, 0.005], 16, 10, SUNG, W, 1.0, 0.5, 0.4)
		_tube(h, [Vector3(0.26, 0.42, -1.30) * m, Vector3(0.30, 0.60, -1.12) * m, Vector3(0.32, 0.72, -0.86) * m], [0.085, 0.055, 0.004], 7, 8, SUNG, W, 1.0, 0.5, 0.4)
		# môi
		_tube(h, [Vector3(0.10, -0.06, -1.96) * m, Vector3(0.34, -0.07, -1.68) * m, Vector3(0.52, -0.07, -1.28) * m, Vector3(0.72, -0.05, -0.84) * m, Vector3(0.72, 0.0, -0.45) * m], [0.05, 0.068, 0.070, 0.068, 0.02], 14, 8, DA, W, 1.0, 0.4)
		# nanh dài cong
		for q: Array in [[0.25, -1.68, 0.66, 0.062], [0.40, -1.46, 0.24, 0.040], [0.50, -1.24, 0.17, 0.034]]:
			var o := Vector3(q[0], -0.06, q[1]) * m
			_tube(h, [o, o + Vector3(sx * 0.03, -q[2] * 0.40, -0.08 * q[2]), o + Vector3(sx * 0.02, -q[2] * 0.78, 0.05 * q[2]), o + Vector3(0, -q[2], 0.24 * q[2])], [q[3], q[3] * 0.85, q[3] * 0.5, 0.003], 10, 8, RANG, W)
		_fan(h, Vector3(0.58, 0.06, -0.28), sx, 7, 1.25)
	_g["dau"] = h.plain()

	h = BachHo.Khoi.new()
	rows = []
	for r: Array in BachHo._soft([[-0.10, -0.20, 0.44, 0.22], [-0.40, -0.23, 0.64, 0.22], [-0.75, -0.23, 0.70, 0.19], [-1.12, -0.21, 0.54, 0.16], [-1.50, -0.18, 0.37, 0.13], [-1.78, -0.15, 0.22, 0.09], [-1.92, -0.13, 0.02, 0.02]], 6):
		rows.append([Vector3(0, r[1], r[0]), Vector3.RIGHT * r[2], Vector3.UP * r[3], W])
	h.skin(rows, 34, func(_p: Vector3, _a: float) -> Color: return Color())
	for i in h.v.size():
		var p := h.v[i]
		var bed := p.y > -0.125 and p.z < -0.42
		p.y = minf(p.y, -0.115 - 0.05 * smoothstep(0.4, 0.0, absf(p.x)))
		h.v[i] = p
		h.c[i] = _c(MIENG, 0.4) if bed else _c(DA, 0.0, 0.5, 0.75)
	# lưỡi chẻ
	_tube(h, [Vector3(0, -0.13, -0.9), Vector3(0, -0.10, -1.6), Vector3(0, -0.02, -2.15), Vector3(0, -0.10, -2.5)], [0.07, 0.055, 0.045, 0.036], 12, 7, MIENG, W, 0.45, 0.9)
	for sx: float in [-1.0, 1.0]:
		_tube(h, [Vector3(0, -0.10, -2.46), Vector3(sx * 0.10, -0.18, -2.72), Vector3(sx * 0.24, -0.20, -2.98)], [0.034, 0.024, 0.003], 7, 6, MIENG, W, 0.6, 0.9)
		for q: Array in [[0.18, -1.74, 0.26, 0.042], [0.40, -1.34, 0.15, 0.032], [0.52, -1.06, 0.12, 0.030]]:
			var o := Vector3(q[0] * sx, -0.15, q[1])
			_tube(h, [o, o + Vector3(sx * 0.02, q[2] * 0.6, -0.02), o + Vector3(0, q[2], 0.04)], [q[3], q[3] * 0.7, 0.003], 6, 7, RANG, W)
		for i in 3:
			var o := Vector3((0.46 + 0.07 * i) * sx, -0.32, -1.05 + 0.28 * i)
			_tube(h, [o, o + Vector3(sx * 0.10, -0.08, 0.12), o + Vector3(sx * 0.17, -0.12, 0.36)], [0.07, 0.045, 0.004], 6, 7, SUNG, W, 1.0, 0.5, 0.4)
	_g["ham"] = h.plain()


## Vây mang: gân cứng căng màng mỏng, mép khía.
static func _fan(h: BachHo.Khoi, o: Vector3, sx: float, rays: int, long: float) -> void:
	const R := 7
	var m := Vector3(sx, 1, 1)
	var at := h.v.size()
	var fine := (rays - 1) * 4
	for i in fine + 1:
		var k := i / float(fine)
		var a := lerpf(1.15, -0.85, k)
		var web := absf(fposmod(k * (rays - 1) + 0.5, 1.0) - 0.5) * 2.0       # 0 ở gân, 1 giữa màng
		var l := long * (0.72 + 0.42 * sin(PI * (0.15 + 0.7 * k))) * (1.0 - 0.26 * web)
		for j in R + 1:
			var t := j / float(R)
			var d := Vector3(cos(a) * 0.72, sin(a), 0.80 + 0.35 * t).normalized()
			var p := o + Vector3(0, 0.26 * sin(a), 0.10 * absf(sin(a))) + d * l * t + Vector3(0.10 * sin(t * PI) - 0.05 * web * t, 0, 0)
			h.put(p * m, _c(VAY, t, web, 0.5), [0, 0.0])
	for i in fine:
		for j in R:
			var q := at + i * (R + 1) + j
			for x: int in [q, q + 1, q + R + 2, q, q + R + 2, q + R + 1]:
				h.ix.append(x)
	for i in rays:
		var a := lerpf(1.15, -0.85, i / float(rays - 1))
		var l := long * (0.72 + 0.42 * sin(PI * (0.15 + 0.7 * i / float(rays - 1))))
		var line := []
		for t: float in [0.0, 0.5, 1.06]:
			var d := Vector3(cos(a) * 0.72, sin(a), 0.80 + 0.35 * t).normalized()
			line.append((o + Vector3(0, 0.26 * sin(a), 0.10 * absf(sin(a))) + d * l * t + Vector3(0.10 * sin(t * PI), 0, 0)) * m)
		_tube(h, line, [0.052, 0.034, 0.003], 9, 6, SUNG, [0, 0.0], 1.0, 0.5, 0.4)
