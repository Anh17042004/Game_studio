class_name CayCo
extends RefCounted
## Cây, bụi, cỏ, hoa dại và đá tảng dựng bằng mã theo lối vẽ tay. Lá lấy từ assets/env/tex/la_ve.png (tools/ve_la.js).

const INK := {
	"truc": [Color(0.055, 0.125, 0.065), Color(0.20, 0.325, 0.115), Color(0.50, 0.56, 0.22)],
	"thong": [Color(0.12, 0.205, 0.175), Color(0.25, 0.365, 0.235), Color(0.54, 0.59, 0.33)],
	"leo": [Color(0.05, 0.11, 0.06), Color(0.14, 0.20, 0.085), Color(0.30, 0.33, 0.14)],
	"than": [Color(0.022, 0.105, 0.095), Color(0.085, 0.275, 0.185), Color(0.46, 0.60, 0.27)],
	"co_thu": [Color(0.09, 0.20, 0.17), Color(0.20, 0.38, 0.25), Color(0.50, 0.62, 0.31)],
	"yeu": [Color(0.014, 0.070, 0.066), Color(0.060, 0.205, 0.120), Color(0.40, 0.54, 0.17)],      # cổ thụ Nam Cương
	"la": [Color(0.15, 0.275, 0.185), Color(0.32, 0.445, 0.205), Color(0.60, 0.635, 0.30)],
	"phong": [Color(0.13, 0.022, 0.035), Color(0.47, 0.070, 0.050), Color(0.88, 0.29, 0.12)],
	"lieu": [Color(0.11, 0.215, 0.135), Color(0.30, 0.43, 0.185), Color(0.62, 0.68, 0.31)],
	"hoa": [Color(0.46, 0.27, 0.35), Color(0.74, 0.48, 0.52), Color(0.95, 0.78, 0.76)]}

var ar: Arena
var rock: ShaderMaterial               # đá tảng
var bark: ShaderMaterial
var gnarl: ShaderMaterial              # vỏ tùng cổ, vẽ sẵn theo đúng thân
var cane: ShaderMaterial               # thân trúc
var far := {}
var light := {}                        # cây -> bản ít lá hơn cho đồ họa thấp
var stones := {}                       # đá quét thật đã nướng: tên -> [khối, chất liệu]
var grass_mat: ShaderMaterial
var _ink := {}


func _init(a: Arena) -> void:
	ar = a
	rock = _mat("vach", {"grain": 3.2, "sea": -60.0})
	bark = _mat("than_cay", {"vo": load("res://assets/env/cay/vo_xoan.jpg")})
	for n: String in ["vach_khoi", "vach_lop", "tang_1", "tang_2", "tang_4", "tang_5", "tang_6"]:
		var skin: String = n if n.begins_with("vach") else "tang"
		var m: ShaderMaterial = stones["tang_1"][1] if skin == "tang" and n != "tang_1" else _mat("da_dac", {"nan": load("res://assets/env/da/%s_in.png" % skin), "moss": 1.0 if skin == n else 0.62})
		stones[n] = [load("res://assets/env/da/%s_dac.res" % n), m]
		if skin == n:                      # vách có thêm bản nhẹ cho lúc ở xa
			far[n] = [load("res://assets/env/da/%s_dac_xa.res" % n), m]
	stones["tru"] = [load("res://assets/env/da/tru_dac.res"), stones["vach_khoi"][1]]
	ar._barks.append(bark)
	gnarl = _mat("than_tung", {"vo": load("res://assets/env/cay/vo_tung.jpg")})
	ar._barks.append(gnarl)
	cane = _mat("than_truc")
	ar._barks.append(cane)
	grass_mat = _mat("co", {"tex": load("res://assets/env/tex/co_ve.png")})
	ar._leaves.append(grass_mat)
	for k: String in INK:
		var c: Array = INK[k]
		_ink[k] = _mat("leaf", {"tex": load("res://assets/env/tex/%s_ve.png" % {"truc": "truc", "phong": "cay", "lieu": "cay"}.get(k, "la")), "low": c[0], "mid": c[1], "high": c[2], "gust": {"thong": 0.07, "truc": 0.20, "than": 0.22, "co_thu": 0.16, "yeu": 0.30, "lieu": 0.34}.get(k, 0.11)})
		if k == "lieu":
			_ink[k].set_shader_parameter("hang", 1.0)
		ar._leaves.append(_ink[k])


func _mat(shader: String, set_up := {}) -> ShaderMaterial:
	var x := ShaderMaterial.new()
	x.shader = load("res://shaders/%s.gdshader" % shader)
	x.set_shader_parameter("noise", ar.spells._noise)
	x.set_shader_parameter("cells", ar.spells._cells)
	for p: String in set_up:
		x.set_shader_parameter(p, set_up[p])
	return x


## Một chùm lá: tâm, hướng sáng, cỡ, ô ảnh (0 lá, 1 thông, 2 hoa).
static func _card(k: TienCanh.Khoi, g: RandomNumberGenerator, at: Vector3, n: Vector3, size: float, cell: int, ao: float, sway: float, turn: float) -> void:
	var o := k.v.size()
	var c := cos(turn) * size
	var s := sin(turn) * size
	var hue := g.randf()
	for e: Array in [[-0.5, -0.5], [0.5, -0.5], [0.5, 0.5], [-0.5, 0.5]]:
		k.v.append(at)
		k.n.append(n)
		k.uv.append(Vector2((cell + 0.008 + (e[0] + 0.5) * 0.984) / 3.0, 0.992 - (e[1] + 0.5) * 0.984))
		k.uv2.append(Vector2(e[0] * c - e[1] * s, e[0] * s + e[1] * c))
		k.c.append(Color(sway, ao, hue))
	k.ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])


func _join(wood: TienCanh.Khoi, leaf: TienCanh.Khoi, ink: String, skin := bark) -> ArrayMesh:
	var m := ArrayMesh.new()
	if wood != null:
		m = wood.mesh()
		m.surface_set_material(0, skin)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = leaf.v
	a[Mesh.ARRAY_NORMAL] = leaf.n
	a[Mesh.ARRAY_TEX_UV] = leaf.uv
	a[Mesh.ARRAY_TEX_UV2] = leaf.uv2
	a[Mesh.ARRAY_COLOR] = leaf.c
	a[Mesh.ARRAY_INDEX] = leaf.ix
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.surface_set_material(m.get_surface_count() - 1, _ink[ink])
	m.custom_aabb = m.get_aabb().grow(1.2)
	var thin := _sparse(m)
	m = Nhe.lod(m)
	light[m] = Nhe.lod(thin)
	return m


## Bản nhẹ của một cây: bỏ bớt chùm lá xen kẽ, chùm còn lại to hơn để tán vẫn đầy.
func _sparse(m: ArrayMesh) -> ArrayMesh:
	var o := ArrayMesh.new()
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		if s == m.get_surface_count() - 1:
			var ix := PackedInt32Array()
			for q in a[Mesh.ARRAY_VERTEX].size() / 4:
				if q % 5 != 1 and q % 5 != 3:
					ix.append_array([q * 4, q * 4 + 1, q * 4 + 2, q * 4, q * 4 + 2, q * 4 + 3])
			a[Mesh.ARRAY_INDEX] = ix
			var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]
			for i in u.size():
				u[i] *= 1.24
			a[Mesh.ARRAY_TEX_UV2] = u
		o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		o.surface_set_material(s, m.surface_get_material(s))
	o.custom_aabb = m.custom_aabb
	return o


## Tùng: thân uốn, tán xếp từng tầng mây. h dưới 7 thì vặn vẹo như cổ thụ, cao hơn thì thẳng dần.
## big: phóng to cả thân lẫn tán mà chùm lá vẫn nhỏ, cho cây cổ thụ nghìn năm.
func pine(sd: int, h: float, big := 1.0) -> ArrayMesh:
	if big == 1.0 and sd in [5, 21, 23]:
		return ancient(sd, h)
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var old := clampf((9.0 - h) / 2.6, 0.0, 1.0)
	var turn := g.randf() * TAU
	var path := func(t: float) -> Vector3:
		var s := (sin(t * 4.4) * 1.25 + t * t * 1.6) * 0.42 if old < 0.5 else sin(t * 5.6) * 0.85 + t * 1.5
		return (Vector3(cos(turn) * s, h * t * (1.0 - 0.22 * t * old), sin(turn) * s) + Vector3(sin(turn), 0, -cos(turn)) * sin(t * 7.5) * 0.45 * old) * big
	var wood := TienCanh.Khoi.new()
	var pts := PackedVector3Array()
	for i in 12:
		pts.append(path.call(i / 11.0) - Vector3(0, 0.35 + 0.45 * big if i == 0 else 0.0, 0))
	limb(wood, pts, lerpf(0.36, 0.56, old) * big, 0.10 * big, 12 if big < 1.5 else 20, Color.WHITE)
	for r in 5:
		var a := TAU * r / 5.0 + g.randf()
		var d := Vector3(sin(a), 0, cos(a))
		var e := Vector3(d.z, 0, -d.x) * g.randf_range(-0.22, 0.22)          # rễ uốn chứ không chìa thẳng
		limb(wood, [d * 0.06 * big + path.call(0.62 / h), d * 0.52 * big + Vector3(0, 0.13, 0) * big, (d * 0.95 + e) * big - Vector3(0, 0.12, 0) * big, (d * 1.45 + e * 2.2) * big - Vector3(0, 0.75, 0) * big], 0.24 * big, 0.08 * big, 6 if big < 1.5 else 10, Color.WHITE)
	var leaf := TienCanh.Khoi.new()
	if old > 0.5:
		_pads(g, wood, leaf, path, big)
		var m := _join(wood, leaf, "thong")
		m.set_meta("lean", turn)               # hướng thân ngả
		return m
	var pads := 11
	for b in pads:
		var t := lerpf(0.42 if old > 0.5 else 0.36, 1.0, b / (pads - 1.0))
		var root: Vector3 = path.call(t)
		var a := b * 2.4 + g.randf_range(-0.4, 0.4)
		var l := lerpf(3.0, 0.15, pow(t, 2.0)) * g.randf_range(0.8, 1.1)
		var d := Vector3(sin(a), 0, cos(a))
		var tip := root + d * l + Vector3(0, 0.35, 0)
		limb(wood, [root, root + d * l * 0.45 + Vector3(0, -0.12, 0), tip], 0.16 * (1.25 - t * 0.7), 0.04, 5, Color.WHITE)
		var wide := lerpf(1.75, 1.05, t) * g.randf_range(0.85, 1.15)
		for q in 17:
			var u := sqrt((q + 0.5) / 17.0)
			var w := q * 2.39996 + b
			var o := Vector3(sin(w), 0, cos(w)) * u * wide
			var lift := (1.0 - u * u) * wide * 0.36
			var at := tip + o + Vector3(0, lift + g.randf_range(-0.05, 0.05), 0)
			var n := (Vector3(sin(w), 0, cos(w)) * u * 1.1 + Vector3.UP * 1.0 + d * 0.25).normalized()
			_card(leaf, g, at, n, g.randf_range(1.0, 1.35), 1, clampf(0.18 + lift / wide * 1.9 + g.randf_range(-0.08, 0.08), 0.0, 1.0), 0.4, g.randf_range(-0.35, 0.35))
			if u > 0.55 and q % 2 == 0:            # mặt dưới tán sẫm
				_card(leaf, g, at - Vector3(0, 0.28, 0) - o * 0.15, (o * 0.6 - Vector3.UP).normalized(), 1.0, 1, 0.0, 0.4, g.randf_range(-0.3, 0.3))
	return _join(wood, leaf, "thong")


## Tán tùng cổ: ít cành, cành vươn ngang dài, mỗi cành đội vài mâm lá dẹt tách hẳn nhau để thấy trời ở giữa.
func _pads(g: RandomNumberGenerator, wood: TienCanh.Khoi, leaf: TienCanh.Khoi, path: Callable, big: float) -> void:
	var arms := 8 if big < 1.5 else 11
	for b in arms:
		var t := lerpf(0.46, 1.0, b / (arms - 1.0))
		var root: Vector3 = path.call(t)
		var a := b * 2.4 + g.randf_range(-0.35, 0.35)
		var d := Vector3(sin(a), 0, cos(a))
		var l := lerpf(3.5, 0.2, pow(t, 3.0)) * g.randf_range(0.8, 1.15) * big
		var bow := Vector3(d.z, 0, -d.x) * g.randf_range(-0.5, 0.5) * big
		var line := PackedVector3Array()
		for i in 5:
			var u := i / 4.0
			line.append(root + d * l * u + bow * sin(u * PI) + Vector3(0, -0.28 * sin(u * PI * 0.9) + 0.42 * u * u, 0) * big)
		limb(wood, line, 0.20 * (1.2 - t * 0.6) * big, 0.05 * big, 6, Color.WHITE)
		for p in (3 if l > 1.8 * big else (2 if l > 0.9 * big else 1)) + (2 if big > 1.5 and l > 1.8 * big else 0):
			var u := 1.0 - p * (0.34 if big < 1.5 else 0.19)
			var side: Vector3 = Vector3(d.z, 0, -d.x) * [0.0, 0.85, -0.8, 0.95, -0.9][p] * big
			var c: Vector3 = root + d * l * u + side + Vector3(0, 0.30 + 0.42 * u * u - (0.2 if big < 1.5 else 0.1) * p, 0) * big
			if p > 0:
				limb(wood, [root + d * l * u * 0.8, c - Vector3(0, 0.18, 0)], 0.07 * big, 0.03 * big, 4, Color.WHITE)
			var wide := g.randf_range(0.95, 1.35) * (1.0 if p == 0 else 0.78) * lerpf(1.0, big, 0.62)
			var many := 15 if big < 1.5 else 24
			for q in many:
				var r := sqrt((q + 0.5) / many)
				var w := q * 2.39996 + b * 1.7 + p
				var o := Vector3(sin(w), 0, cos(w)) * r
				var lift := (1.0 - r * r) * 0.34 + g.randf_range(-0.05, 0.05)
				var high := lift * lerpf(1.0, big, 0.6)
				var low := q % 4 == 3
				var at: Vector3 = c + o * wide * (0.82 if low else 1.0) + Vector3(0, -0.10 if low else high, 0)
				var n := (o * 0.9 + (Vector3.DOWN if low else Vector3.UP)).normalized()
				_card(leaf, g, at, n, g.randf_range(0.62, 0.92), 1, 0.05 if low else clampf(0.30 + lift * 2.1 + g.randf_range(-0.14, 0.14), 0.0, 1.0), 0.4, g.randf_range(-0.45, 0.45))


## Cành hay thân gỗ uốn mềm: đường cong mịn, thân to có thớ nổi xoắn dần lên và xòe ra ở gốc.
static func limb(k: TienCanh.Khoi, pts: PackedVector3Array, r0: float, r1: float, seg: int, _col := Color.WHITE) -> void:
	var line := PackedVector3Array()
	var cut := 2 if pts.size() > 2 else 1
	for i in pts.size() - 1:
		var a := pts[maxi(i - 1, 0)]
		var d := pts[mini(i + 2, pts.size() - 1)]
		for j in cut:
			line.append(pts[i].cubic_interpolate(pts[i + 1], a, d, j / float(cut)))
	line.append(pts[pts.size() - 1])
	var n := line.size()
	var P := PackedVector3Array()
	var U := PackedVector2Array()
	var C := PackedColorArray()
	var thick := r0 > 0.30
	var turns := maxf(1.0, roundf(TAU * r0 / 2.4))
	var way := 0.0
	var side := Vector3.ZERO
	for i in n:
		var d := (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized()
		if i == 0:
			side = d.cross(Vector3(0.21, 0.1, 0.97)).normalized()
		else:
			side = (side - d * side.dot(d)).normalized()          # giữ thớ gỗ không bị vặn đột ngột
			way += line[i].distance_to(line[i - 1])
		var b := d.cross(side)
		var t := i / float(n - 1)
		var r := lerpf(r0, r1, pow(t, 0.85))
		if thick:
			r *= 1.0 + 0.50 * pow(maxf(1.0 - t / 0.16, 0.0), 2.0)
		for s in seg + 1:
			var a := TAU * (s % seg) / seg
			var f := 1.0
			if thick:
				f += (0.115 * sin(a * 3.0 + t * 5.5) + 0.06 * sin(a * 5.0 - t * 3.0 + 1.0)) * (1.0 - 0.6 * t)
			P.append(line[i] + (side * cos(a) + b * sin(a)) * r * f)
			U.append(Vector2(TAU * 0.0 + s / float(seg) * turns, way / 2.4))
			C.append(Color(clampf((0.80 if thick else 0.88) + (f - 1.0) * 1.9, 0.0, 1.0) * (smoothstep(-0.10, 0.14, t) if thick else 1.0), 1, 1))
	k.sheet(P, seg, n - 1, C, Vector2.ONE, true, true, U)


## Cây tán tròn bồng bềnh: xanh ("la") hoặc hoa đào ("hoa").
func tree(sd: int, ink: String) -> ArrayMesh:
	if ink == "phong":
		return maple(sd)
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var src: Mesh = load("res://assets/env/cay/than_%d.res" % (sd % 5 + 1))
	var spots: PackedVector3Array = src.get_meta("la")
	var small := 0.90 if ink == "hoa" else 1.0
	var arr := src.surface_get_arrays(0)
	var wood := TienCanh.Khoi.new()
	wood.v = arr[Mesh.ARRAY_VERTEX]
	for i in wood.v.size():
		wood.v[i] = wood.v[i] * small - Vector3(0, 0.12, 0)
	wood.n = arr[Mesh.ARRAY_NORMAL]
	wood.uv = arr[Mesh.ARRAY_TEX_UV]
	wood.c = arr[Mesh.ARRAY_COLOR]
	wood.ix = arr[Mesh.ARRAY_INDEX]
	var leaf := TienCanh.Khoi.new()
	var mid := Vector3.ZERO
	for p in spots:
		mid += p / spots.size()
	var far_ := 0.1
	for p in spots:
		far_ = maxf(far_, (p - mid).length())
	var half := Vector3.ONE * 0.1
	for p in spots:
		half = half.max((p - mid).abs())
	var round_ := func(p: Vector3) -> Vector3:      # tán mẫu vuông góc: kéo các góc vào cho tròn
		var l := ((p - mid) / half).length()
		return p if l < 0.76 else mid + (p - mid) * (0.86 + 0.14 * (1.0 - exp(-(l - 0.9) * 2.0)) + 0.10 * sin(p.x * 1.9 + sd) * sin(p.y * 2.2) + 0.08 * sin(p.z * 2.1 + p.y)) / l
	for i in wood.v.size():
		if wood.v[i].y > mid.y - half.y * 0.7:
			wood.v[i] = (round_.call((wood.v[i] + Vector3(0, 0.12, 0)) / small) as Vector3) * small - Vector3(0, 0.12, 0)
	for i in spots.size():
		spots[i] = round_.call(spots[i])
	var many := mini(spots.size(), 190)
	for q in many:                         # mỗi chùm lá mọc đúng chỗ cành của cây mẫu
		var p := spots[int(q * spots.size() / float(many))]
		var out := (p - mid) / far_
		var up := clampf((p.y - mid.y) / 2.4, -1.0, 1.0)
		var lump := sin(p.x * 2.3 + sd) * sin(p.y * 2.7) * sin(p.z * 2.5 + 1.3)      # tán chia khối sáng tối
		var ao := clampf(0.44 + 0.30 * up + 0.34 * out.length() + 0.16 * lump, 0.0, 1.0)
		_card(leaf, g, (p + Vector3(0, 0.15, 0)) * small, (out * 1.5 + Vector3(0, 0.55, 0) + Vector3(g.randf_range(-0.2, 0.2), 0, g.randf_range(-0.2, 0.2))).normalized(), g.randf_range(1.30, 1.75) * small, 0 if ink != "hoa" else 2, ao, 0.55, g.randf() * TAU)
	return _join(wood, leaf, ink)


## Lấy thân nặn sẵn (tools/cay_that.gd): phóng theo k, lật gương để hai cây khác dáng nhau.
func _trunk(src: Mesh, k: Vector3, sink := 0.0) -> TienCanh.Khoi:
	var a := src.surface_get_arrays(0)
	var w := TienCanh.Khoi.new()
	w.v = a[Mesh.ARRAY_VERTEX]
	w.n = a[Mesh.ARRAY_NORMAL]
	for i in w.v.size():
		w.v[i] = w.v[i] * k - Vector3(0, sink, 0)
		w.n[i] = (w.n[i] / k).normalized()
	w.uv = a[Mesh.ARRAY_TEX_UV]
	w.c = a[Mesh.ARRAY_COLOR]
	w.ix = a[Mesh.ARRAY_INDEX]
	if k.x * k.y * k.z < 0.0:
		w.ix.reverse()
	return w


## Tùng cổ nghìn năm: thân vặn chữ S có mảng gỗ chết trắng, tán từng tầng kim lá.
func ancient(sd: int, h: float) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var src: Mesh = load("res://assets/env/cay/co_tung.res")
	var s := h / 5.7
	var k: Vector3 = {5: Vector3(0.98, 1.08, 0.86), 21: Vector3(-0.98, 1.08, 0.90), 23: Vector3(1.05, 0.98, -0.98)}[sd] * s
	var wood := _trunk(src, k)
	var leaf := TienCanh.Khoi.new()
	var spots: PackedVector3Array = src.get_meta("la")
	var hubs := PackedVector3Array([spots[0]])      # gom chỗ lá thành từng tầng tách hẳn nhau
	while hubs.size() < 13:
		var best := 0.0
		var pick := spots[0]
		for p in spots:
			var near := INF
			for c in hubs:
				near = minf(near, ((p - c) * Vector3(1, 1.7, 1)).length())
			if near > best:
				best = near
				pick = p
		hubs.append(pick)
	for turn in 4:
		var sum := []
		for c in hubs:
			sum.append([Vector3.ZERO, 0])
		for p in spots:
			var at := 0
			for i in hubs.size():
				if ((p - hubs[i]) * Vector3(1, 1.7, 1)).length() < ((p - hubs[at]) * Vector3(1, 1.7, 1)).length():
					at = i
			sum[at][0] += p
			sum[at][1] += 1
		for i in hubs.size():
			if sum[i][1] > 0:
				hubs[i] = sum[i][0] / sum[i][1]
	for i in hubs.size():
		var c := hubs[i] * k * Vector3(1.5, 1.0, 1.25)
		var wide := g.randf_range(0.95, 1.30) * s
		var many := 15
		for q in many:
			var r := sqrt((q + 0.5) / many)
			var w := q * 2.39996 + i * 1.7
			var o := Vector3(sin(w), 0, cos(w)) * r
			var lift := (1.0 - r * r) * 0.36 + g.randf_range(-0.05, 0.05)
			var low := q % 5 == 4
			var at := c + o * wide * (0.8 if low else 1.0) + Vector3(0, -0.12 if low else lift, 0) * s
			_card(leaf, g, at, (o * 0.9 + (Vector3.DOWN if low else Vector3.UP)).normalized(), g.randf_range(0.66, 0.98) * s, 1, 0.05 if low else clampf(0.28 + lift * 2.1 + g.randf_range(-0.14, 0.14), 0.0, 1.0), 0.4, g.randf_range(-0.45, 0.45))
	var m := _join(wood, leaf, "thong", gnarl)
	m.set_meta("lean", atan2(-1.0 * signf(k.z), 0.0))
	return m


## Phong Nhật: cành xòe ngang thành tán ô, lá bảy thùy từng tầng rủ nhẹ ở mép.
func maple(sd: int) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var src: Mesh = load("res://assets/env/cay/phong.res")
	var k := Vector3(1.0, 1.0, 1.0) if sd % 2 == 1 else Vector3(-0.92, 1.14, 0.92)
	var wood := _trunk(src, k)
	var leaf := TienCanh.Khoi.new()
	var spots: PackedVector3Array = src.get_meta("la")
	var many := mini(spots.size(), 300)
	for q in many:
		var p := spots[int(q * spots.size() / float(many))]
		var r := Vector2(p.x, p.z).length() / 4.6
		var lump := sin(p.x * 1.9 + sd) * sin(p.y * 3.1) * sin(p.z * 1.7 + 1.3)
		var ao := clampf(0.10 + 0.085 * p.y + 0.18 * r + 0.24 * lump + g.randf_range(-0.10, 0.10), 0.0, 1.0)
		var n := (Vector3(p.x, 0, p.z).normalized() * r * 1.2 * Vector3(signf(k.x), 1, 1) + Vector3(0, 0.9 + lump, 0)).normalized()
		_card(leaf, g, (p + Vector3(g.randf_range(-0.2, 0.2), 0.06, g.randf_range(-0.2, 0.2))) * k, n, g.randf_range(1.05, 1.55), 0, ao, 0.55, g.randf_range(-0.6, 0.6))
	return _join(wood, leaf, "phong")


## Liễu rủ bên nước: từng dải lá dài buông thẳng, ngọn dải đung đưa nhiều hơn gốc.
func willow(sd: int) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var src: Mesh = load("res://assets/env/cay/lieu.res")
	var k := Vector3(1.0, 0.92, 1.0) if sd % 2 == 1 else Vector3(-1.0, 1.0, 1.06)
	var wood := _trunk(src, k)
	var leaf := TienCanh.Khoi.new()
	var spots: PackedVector3Array = src.get_meta("la")
	var long: PackedFloat32Array = src.get_meta("dai")
	var mid := Vector3.ZERO
	for p in spots:
		mid += p / spots.size()
	for q in spots.size():
		var p := spots[q]
		var tall := clampf(long[q] * 1.1, 1.3, 2.9) * g.randf_range(0.65, 1.2)
		tall = minf(tall, p.y * k.y - g.randf_range(0.8, 2.0))      # chừa lối đi dưới tán
		var out := Vector3(p.x - mid.x, 0, p.z - mid.z)
		var ao := clampf(0.22 + 0.14 * out.length() + 0.06 * (p.y - mid.y) + g.randf_range(-0.26, 0.26), 0.0, 1.0)
		var o := leaf.v.size()
		_card(leaf, g, (p + Vector3(g.randf_range(-0.2, 0.2), g.randf_range(-0.25, 0.30), g.randf_range(-0.2, 0.2))) * k, (out.normalized() * Vector3(signf(k.x), 1, 1) * 0.75 + Vector3(g.randf_range(-0.4, 0.4), 0.75, g.randf_range(-0.4, 0.4))).normalized(), 1.0, 1 + q % 2, ao, 0.3, 0.0)
		for i in 4:
			var up := i >= 2
			leaf.uv2[o + i] = Vector2(leaf.uv2[o + i].x * tall * 0.36, 0.0 if up else -tall)
			leaf.c[o + i] = Color(0.25 if up else 1.0, ao * (1.0 if up else 0.72), leaf.c[o + i].b)
	return _join(wood, leaf, "lieu")


## Khóm trúc: chừng sáu thân cao vút, ngọn cong rủ, lá mọc từ lưng chừng trở lên.
func bamboo(sd: int) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var wood := TienCanh.Khoi.new()
	var leaf := TienCanh.Khoi.new()
	for s in 6:
		var a := s * 2.39996 + g.randf_range(-0.3, 0.3)
		var out := Vector3(sin(a), 0, cos(a))
		var foot := out * (0.25 + 0.62 * sqrt(s / 6.0))
		var h := g.randf_range(8.0, 12.5)
		var arch := g.randf_range(1.0, 2.6)
		var way := func(t: float) -> Vector3: return foot + out * arch * pow(t, 3.0) + Vector3(0, h * (t - 0.10 * pow(t, 5.0)), 0)
		var pts := PackedVector3Array()
		for i in 9:
			pts.append(way.call(i / 8.0) - Vector3(0, 0.4 if i == 0 else 0.0, 0))
		limb(wood, pts, g.randf_range(0.085, 0.12), 0.018, 5, Color(g.randf(), 1, 1))
		for q in 15:
			var t := lerpf(0.34, 1.0, pow(q / 14.0, 0.8))
			var w := q * 2.39996 + s
			var d := Vector3(sin(w), 0, cos(w))
			var reach := lerpf(1.15, 0.25, t) * g.randf_range(0.6, 1.2)
			var at: Vector3 = way.call(t) + d * reach - Vector3(0, reach * 0.12, 0)
			_card(leaf, g, at, (d * 0.8 + out * 0.4 + Vector3(0, 0.7, 0)).normalized(), g.randf_range(1.15, 1.7), q % 3, clampf(0.12 + 0.72 * t + g.randf_range(-0.12, 0.12), 0.0, 1.0), 0.35 + 0.65 * t, g.randf_range(-0.5, 0.5))
	var m := ArrayMesh.new()
	m = _join(wood, leaf, "truc")
	m.surface_set_material(0, cane)
	light[m].surface_set_material(0, cane)
	return m


## Dây leo rủ: hai ba sợi lá nhỏ buông theo vách.
func vine() -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = 12
	var leaf := TienCanh.Khoi.new()
	for s in 3:
		var x := (s - 1) * 0.42
		var long: float = [2.6, 3.8, 1.9][s]
		for q in int(long * 5.0):
			var t := q / (long * 5.0)
			_card(leaf, g, Vector3(x + sin(t * 5.0 + s) * 0.10 + g.randf_range(-0.09, 0.09), 0.1 - t * long, 0.10 + 0.25 * t), Vector3(0, 0.45, 1).normalized(), lerpf(0.60, 0.16, t) * g.randf_range(0.7, 1.2), 0, lerpf(0.75, 0.25, t) + g.randf_range(-0.15, 0.15), 0.25 + 0.5 * t, g.randf() * TAU)
	return _join(null, leaf, "leo")


## far: bụi ở núi xa, chỉ một cụm ít lá.
func bush(sd: int, far := false) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var leaf := TienCanh.Khoi.new()
	for b: Array in [[Vector3(0, 0.45, 0), 0.95], [Vector3(0.85, 0.25, 0.2), 0.66], [Vector3(-0.6, 0.22, 0.65), 0.72], [Vector3(-0.2, 0.2, -0.85), 0.62]].slice(0, 1 if far else 4):
		for q in 9:
			var y := 1.0 - 1.15 * (q + 0.5) / 9.0
			var w := q * 2.39996
			var f := sqrt(maxf(1.0 - y * y, 0.0))
			var d := Vector3(sin(w) * f, y, cos(w) * f)
			_card(leaf, g, (b[0] as Vector3) + d * b[1] * 0.7, (d + Vector3(0, 0.25, 0)).normalized(), b[1] * g.randf_range(1.25, 1.6), 0, clampf(0.42 + 0.5 * d.y, 0.0, 1.0), 0.3, g.randf() * TAU)
	return _join(null, leaf, "la")


## Khóm cỏ mảnh, có khóm kèm một bông hoa dại nhỏ.
func tuft(flower := false) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = 6
	var k := TienCanh.Khoi.new()
	for b in 4:                            # bốn tấm cỏ vẽ sẵn chụm lại, mỗi tấm vài chục ngọn mảnh
		var a := b * PI / 4.0 + g.randf_range(-0.25, 0.25)
		var side := Vector3(cos(a), 0, -sin(a)) * 0.46
		var out := Vector3(sin(a), 0, cos(a)) * (0.16 if b % 2 == 0 else -0.16)
		var h: float = [0.62, 0.74, 0.50, 0.66][b]
		var cell: float = [0.0, 1.0, 2.0, 0.0][b]
		var o := k.v.size()
		var tone := g.randf()
		for t: float in [0.0, 0.5, 1.0]:
			for e: float in [-1.0, 1.0]:
				k.v.append(out * (0.6 + t * t * 1.1) + side * e + Vector3(0, h * t - 0.03, 0))
				k.n.append(Vector3.UP)
				k.uv.append(Vector2((cell + 0.5 + e * 0.492) / 3.0, 0.998 - t * 0.99))
				k.c.append(Color(t, tone, 0.0))
		for q in 2:
			k.ix.append_array([o + q * 2, o + q * 2 + 1, o + q * 2 + 2, o + q * 2 + 1, o + q * 2 + 3, o + q * 2 + 2])
	if flower:
		for f in 3:
			var a := f * 2.1
			var at := Vector3(sin(a) * 0.22, 0.44 + 0.07 * f, cos(a) * 0.22)
			var o := k.v.size()
			for p in 11:
				var w := TAU * p / 10.0
				var r := 0.0 if p == 10 else (0.075 if p % 2 == 0 else 0.032)
				k.v.append(at + Vector3(sin(w) * r, 0.02 if p < 10 else 0.0, cos(w) * r))
				k.n.append(Vector3.UP)
				k.uv.append(Vector2(0.1 if f == 0 else (0.45 if f == 1 else 0.9), 0))
				k.c.append(Color(0.9, 0.5, 1.0))
			for p in 10:
				k.ix.append_array([o + 10, o + p, o + (p + 1) % 10])
	var m := k.mesh()
	m.surface_set_material(0, grass_mat)
	return m


## Đá tảng đẽo mảng: quả cầu bị chém bởi nhiều mặt phẳng, cạnh vát nhẹ.
func boulder(sd: int) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = sd * 7
	var cuts := []
	for i in 13:
		var y := 1.0 - 1.5 * (i + 0.5) / 13.0
		var w := i * 2.39996 + g.randf_range(-0.5, 0.5)
		var f := sqrt(maxf(1.0 - y * y, 0.0))
		cuts.append([Vector3(sin(w) * f, y, cos(w) * f), g.randf_range(0.62, 0.92)])
	var wide := Vector3(g.randf_range(1.0, 1.5), g.randf_range(0.75, 1.15), g.randf_range(0.9, 1.25))
	var k := TienCanh.Khoi.new()
	var P := PackedVector3Array()
	var C := PackedColorArray()
	for j in 17:
		for i in 29:
			var a := TAU * (i % 28) / 28.0
			var b := PI * j / 16.0
			var d := Vector3(sin(a) * sin(b), cos(b), cos(a) * sin(b))
			var r := 1.15
			var second := 1.15
			for c: Array in cuts:
				var q: float = d.dot(c[0])
				if q > 0.05:
					var v: float = c[1] / q
					if v < r:
						second = r
						r = v
					elif v < second:
						second = v
			P.append(d * r * wide * 1.15 + Vector3(0, 0.35, 0))
			C.append(Color(clampf(1.05 - smoothstep(0.10, 0.0, second - r) * 0.12 - 0.35 * smoothstep(0.2, -0.5, d.y), 0.0, 1.0), 1.0, 0.0))
	k.sheet(P, 28, 16, C, Vector2.ONE, false, true)
	return k.mesh()
