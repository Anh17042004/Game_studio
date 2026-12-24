class_name HinhDau
extends RefCounted
## Hình ra trận của từng tuyệt kỹ trong màn đấu chiêu. Mỗi bên một hình, dài chừng 24 mét, mũi chạm đúng mặt giằng co.
## Trong hệ riêng của hình: gốc là mũi, -Z là hướng địch, thân kéo về +Z. Hợp kỹ thì ghép hình của hai chiêu gốc.

const R := 12.0
const BACK := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))        # trục Y của khối quay về sau
const AHEAD := Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0))       # trục Y của khối chỉ vào địch
const TURN := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))

## chiêu -> [hệ, sắc độ, độ đậm, tiếng lúc lao vào]
const KIND := {
	&"cu_chuong": ["tho", 0.10, 0.80, "palm"], &"thien_kiem": ["kim", 0.12, 0.72, "sword"], &"thanh_long": ["moc", 0.46, 0.75, "rong"],
	&"phuong_hoang": ["hoa", 0.045, 0.92, "lua"], &"cuu_u": ["am", 0.76, 0.80, "ma"], &"kim_than": ["duong", 0.115, 0.85, "chuong"],
	&"bao_thap": ["kim", 0.09, 0.85, "chuong"], &"bach_ho": ["kim", 0.56, 0.45, "gam"], &"huyen_vu": ["thuy", 0.47, 0.80, "nuoc"],
	&"con_bang": ["thuy", 0.59, 0.75, "gio"], &"van_quy": ["am", 0.73, 0.75, "ma"], &"vinh_da": ["am", 0.78, 0.85, "ma"],
	&"huyet_nguyet": ["am", 0.965, 0.92, "ma"], &"thien_nhan": ["duong", 0.12, 0.80, "chuong"], &"dai_nhat": ["duong", 0.055, 0.90, "rong"],
	&"lien_dai": ["moc", 0.125, 0.70, "chuong"], &"son_ha": ["tho", 0.38, 0.40, "giang"], &"lo_dinh": ["hoa", 0.07, 0.90, "lua"],
	&"loi_kiep": ["moc", 0.74, 0.72, "loi"], &"hoa_lien": ["hoa", 0.03, 0.90, "lua"], &"quang_am": ["khong", 0.52, 0.60, "chuong"],
	&"tinh_ha": ["khong", 0.61, 0.70, "gio"], &"hoang_tuyen": ["am", 0.11, 0.14, "sword"], &"phap_thien": ["tho", 0.11, 0.80, "gam"],
	&"tu_ly": ["khong", 0.65, 0.62, "gio"], &"tam_ton": ["duong", 0.10, 0.72, "chuong"], &"kiem_loi": ["kim", 0.60, 0.80, "loi"],
	&"khai_thien": ["kim", 0.10, 0.82, "sword"], &"luan_hoi": ["tho", 0.07, 0.80, "palm"], &"tam_the": ["khong", 0.58, 0.55, "sword"],
	&"phien_thien": ["tho", 0.40, 0.72, "giang"], &"van_kiem": ["kim", 0.55, 0.70, "kiem_tran"], &"ho_phong": ["thuy", 0.55, 0.45, "gio"],
	&"van_tinh": ["khong", 0.60, 0.65, "hop_xuong"], &"thao_thiet": ["hoa", 0.05, 0.88, "gam"],
}
## Hệ này khắc hệ kia: ngũ hành, rồi dương, âm, không một vòng riêng.
const BEAT := {"kim": "moc", "moc": "tho", "tho": "thuy", "thuy": "hoa", "hoa": "kim", "duong": "am", "am": "khong", "khong": "duong"}
const GHOST := {"fire": Vector3(0.42, 0.16, 1.0), "rim_c": Vector3(0.95, 0.82, 1.75), "skin_a": Vector3(0.085, 0.095, 0.125), "skin_b": Vector3(0.42, 0.47, 0.54), "hair_a": Vector3(0.050, 0.046, 0.070), "hair_b": Vector3(0.50, 0.48, 0.62), "cloth_b": Vector3(0.34, 0.085, 0.20), "grain": 0.8}
const DEMON := {"mark": 3, "vein": 1.0, "skin_a": Vector3(0.030, 0.022, 0.042), "skin_b": Vector3(0.22, 0.16, 0.30), "rim_c": Vector3(0.72, 0.36, 1.3), "fire": Vector3(0.55, 0.14, 1.0), "cloth_a": Vector3(0.010, 0.006, 0.018), "cloth_b": Vector3(0.12, 0.030, 0.20)}
const BUDDHA := {"mark": 1, "vein": 0.0, "gloss_skin": 1.0, "skin_a": Vector3(0.44, 0.215, 0.050), "skin_b": Vector3(1.30, 0.86, 0.32), "rim_c": Vector3(1.0, 0.74, 0.34), "fire": Vector3(1.0, 0.62, 0.20), "cloth_a": Vector3(0.10, 0.012, 0.010), "cloth_b": Vector3(0.52, 0.11, 0.045), "eye": Vector3(1.0, 0.35, 0.12), "hair_a": Vector3(0.10, 0.035, 0.015), "hair_b": Vector3(0.46, 0.18, 0.07), "grain": 0.18}

static var _shell: ArrayMesh
var s: Spells
var a: Dao
var th: ThanThong
var id: StringName
var tint: Color
var root := Node3D.new()
var nodes: Array = []              # hình nằm ngoài root, màn đấu dọn giúp
var side := 0.0                    # hợp kỹ: hai hình đứng lệch hai bên trục
var small := 1.0
var now := 0.0
var _do: Callable
var _aura: MeshInstance3D
var _glow: MeshInstance3D


# ---------- tra cứu ----------

static func parts(x: StringName) -> Array:
	return HopKy.PAIRS.get(x, [x])


static func has(x: StringName) -> bool:
	return KIND.has(x) or HopKy.PAIRS.has(x)


static func hue(x: StringName) -> Color:
	if HopKy.PAIRS.has(x):
		return hue(HopKy.PAIRS[x][0]).lerp(hue(HopKy.PAIRS[x][1]), 0.45)
	return Color.from_hsv(KIND[x][1], KIND[x][2], 0.92 if x == &"huyet_nguyet" else 1.0)


## Màu trời phía bên này: tối, cùng sắc với chiêu.
static func sky(x: StringName) -> Color:
	var c := hue(x)
	if x == &"huyet_nguyet":
		return Color(0.020, 0.012, 0.062)
	return Color.from_hsv(c.h, minf(c.s * 0.95, 0.88), 0.125)


static func voice(x: StringName) -> String:
	return KIND[parts(x)[0]][3]


## Được lợi bao nhiêu khi chiêu x gặp chiêu y: khắc hệ thì nhỉnh một chút, hợp kỹ mạnh hơn chiêu đơn.
static func edge(x: StringName, y: StringName) -> float:
	var k := 0.0
	for p: StringName in parts(x):
		for q: StringName in parts(y):
			if BEAT[KIND[p][0]] == KIND[q][0]:
				k += 0.08 / (parts(x).size() * parts(y).size())
	return k + (0.12 if HopKy.PAIRS.has(x) and not HopKy.PAIRS.has(y) else 0.0)


## Một chiêu đối lại hợp cảnh cho bot: hai hệ khắc nhau, bên nào khắc cũng được.
static func foil(x: StringName) -> StringName:
	var all: Array[StringName] = []
	for p: StringName in KIND:
		if p != x and (BEAT[KIND[p][0]] == KIND[parts(x)[0]][0] or BEAT[KIND[parts(x)[0]][0]] == KIND[p][0]):
			all.append(p)
	return all.pick_random()


# ---------- dựng ----------

func _init(sp: Spells, x: StringName, lean := 0.0) -> void:
	s = sp
	a = sp.dao
	th = sp.than
	id = x
	tint = hue(x)
	side = lean
	small = 0.74 if lean != 0.0 else 1.0
	root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	s.add_child(root)
	nodes.append(root)
	_glow = _part(a.g["tam"], th._mat("quang_nen", {"kind": 2.0, "tint": tint}), Transform3D(), -88.0)
	_glow.top_level = true
	if x != &"dai_nhat" and x != &"huyet_nguyet":
		_aura = _part(_egg(), th._mat("khi_the", {"tint": tint}), Transform3D(BACK, Vector3(0, 0, -1.2)), 20.0)
	match x:
		&"dai_nhat": _do = _ball(0.0)
		&"huyet_nguyet": _do = _ball(1.0)
		&"thanh_long": _do = _dragon()
		&"bach_ho": _do = _tiger()
		&"phuong_hoang": _do = _phoenix()
		&"huyen_vu": _do = _turtle()
		&"con_bang": _do = _roc()
		&"thao_thiet": _do = _glutton()
		&"cuu_u": _do = _hole()
		&"thien_kiem", &"hoang_tuyen", &"kiem_loi", &"khai_thien": _do = _blade()
		&"van_kiem": _do = _swarm()
		&"cu_chuong", &"vinh_da", &"luan_hoi": _do = _hand()
		&"kim_than", &"phap_thien", &"tam_ton", &"tam_the": _do = _giants()
		&"van_quy": _do = _ghosts()
		&"bao_thap", &"phien_thien", &"lo_dinh": _do = _relic()
		&"son_ha": _do = _peaks()
		&"lien_dai", &"hoa_lien": _do = _lotus()
		&"thien_nhan": _do = _eye()
		&"quang_am": _do = _clock()
		&"tinh_ha", &"van_tinh": _do = _stars()
		&"loi_kiep": _do = _bolts()
		&"ho_phong": _do = _tornado()
		&"tu_ly": _do = _sleeve()


func _part(mesh: Mesh, mat: Material, x: Transform3D, order := 0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.sorting_offset = order
	n.extra_cull_margin = 60.0
	n.transform = x
	root.add_child(n)
	return n


func _many(mesh: Mesh, mat: Material, n: int, order := 0.0) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
	var x := MultiMeshInstance3D.new()
	x.multimesh = mm
	x.material_override = mat
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.custom_aabb = AABB(Vector3.ONE * -45.0, Vector3.ONE * 90.0)
	x.sorting_offset = order
	root.add_child(x)
	return x


func _egg() -> ArrayMesh:
	if _shell == null:
		var rows := []
		for i in 25:
			var v := i / 24.0
			rows.append([maxf(12.5 * sqrt(clampf(1.0 - pow(1.0 - minf(v * 2.2, 1.0), 2.0), 0.0, 1.0)) * (1.0 - 0.25 * smoothstep(0.45, 1.0, v)), 0.01), v * 36.0])
		_shell = s._lathe(rows, 40)
	return _shell


static func _big(k: float) -> Basis:
	return Basis.from_scale(Vector3.ONE * k)


## Tấm vuông luôn quay mặt về máy quay. at tính trong hệ riêng.
func _face_eye(n: Node3D, at: Vector3, size: float) -> void:
	n.top_level = true
	var p := root.global_transform * at
	n.global_transform = Transform3D(a._to_eye(p).scaled(Vector3.ONE * maxf(size, 0.001) * root.scale.x), p)


## x: tip mũi, f hướng địch, size cỡ, gap tâm cách mũi mấy phần cỡ, fade, burn, pulse, tense, go, hit (đang ghì), up, dt.
func pose(x: Dictionary) -> void:
	now += x["dt"]
	var f: Vector3 = x["f"]
	var size: float = x["size"] * small
	var out: Vector3 = Vector3.UP * 0.92 + f.cross(Vector3.UP) * 0.30 * x["cam"]
	var tip: Vector3 = x["tip"] + out * side * x["size"] * 0.62
	var k: float = x["fade"] * (1.0 - x["burn"])
	x["k"] = k
	x["size"] = size
	x["at"] = tip - f * size * x["gap"]
	root.visible = k > 0.004
	root.transform = Transform3D(Basis.looking_at(f).scaled(Vector3.ONE * maxf(size / R, 0.001)), tip)
	for n: Variant in nodes:
		if n != root and is_instance_valid(n):
			n.visible = root.visible
	if not root.visible:
		return
	var hot: float = 0.45 * x["pulse"] + 0.7 * x["tense"]
	x["hot"] = hot
	if _aura != null:
		_aura.set_instance_shader_parameter("fade", k * (0.35 + 0.65 * x["go"]) * (0.8 + 0.4 * x["pulse"]))
		_aura.set_instance_shader_parameter("hot", hot)
		_aura.set_instance_shader_parameter("press", float(x["hit"]))
		_face_eye(_glow, Vector3(0, 0, R), 30.0 + 3.0 * x["pulse"])
		_glow.set_instance_shader_parameter("fade", k * (0.50 + 0.25 * x["pulse"] + 0.3 * x["tense"]))
	else:
		_glow.visible = false
	_do.call(x)


# ---------- thiên thể ----------

func _ball(moon: float) -> Callable:
	var skin := th._mat("mat_troi", {"nguyet": moon})
	var aura := th._mat("quang_nhat", {"thuc": moon})
	var orb := _part(s.nhat.ball, skin, Transform3D())
	var halo := _part(a.g["tam"], aura, Transform3D(), -20.0)
	halo.extra_cull_margin = 200.0
	orb.top_level = true
	halo.top_level = true
	return func(x: Dictionary) -> void:
		var f: Vector3 = x["f"]
		orb.transform = Transform3D(_big(x["size"]), x["at"])
		orb.set_instance_shader_parameter("fade", x["fade"])
		skin.set_shader_parameter("burn", x["burn"])
		skin.set_shader_parameter("cut", Vector4(f.x, 0, f.z, (x["tip"] * Vector3(1, 0, 1)).dot(f)) if x["hit"] else Vector4.ZERO)
		skin.set_shader_parameter("hot", 0.35 * x["pulse"] + 0.35 * x["tense"] + 0.10 * x["after"])
		s.nhat._halo(halo, x["at"], x["size"])
		halo.set_instance_shader_parameter("fade", x["k"] * (0.85 + 0.45 * x["pulse"] + 0.06 * sin(now * 13.0)))
		aura.set_shader_parameter("hot", 0.5 * x["pulse"] + x["tense"])


func _hole() -> Callable:
	var u := s.ults
	var ball := _part(a.g["cau"], u._m["cau"], Transform3D(), 2.0)
	var disk := _part(a.g["tam"], u._m["dia"], Transform3D())
	var ring := _part(a.g["tam"], u._m["dia"], Transform3D(), 1.0)
	return func(x: Dictionary) -> void:
		var c := Vector3(0, 0, 8.0)
		ball.transform = Transform3D(_big(7.0 * (1.0 + 0.03 * sin(now * 23.0) + 0.06 * x["pulse"])), c)
		disk.transform = Transform3D((Basis(Vector3(0.35, 0, 1).normalized(), -PI / 2.0 + 0.42) * Basis(Vector3.BACK, now * 0.9)).scaled(Vector3.ONE * 25.0), c)
		_face_eye(ring, c, 17.0 + 1.5 * x["pulse"])
		for n in [ball, disk, ring]:
			n.set_instance_shader_parameter("fade", x["k"])


# ---------- thần thú ----------

func _dragon() -> Callable:
	var rong := ThanhLong.new(s._noise)
	root.add_child(rong)
	rong.scale = Vector3.ONE * 1.5
	return func(x: Dictionary) -> void:
		# đầu ở mũi, thân cuộn thành lò xo rộng dần về sau, càng ghì càng siết chặt
		var o := Vector3(0, 0.8, 9.0 - 0.7 * x["pulse"])
		var tight: float = 1.0 - 0.25 * x["tense"]
		rong.pts[0] = o
		for i in range(1, ThanhLong.N):
			var w := 6.4 * smoothstep(0.0, 9.0, i) * tight
			var r := i * 0.50 - now * 2.6
			var p := Vector3(sin(r) * w, 0.8 + cos(r) * w * 0.85, o.z + i * 1.55)
			rong.pts[i] = rong.pts[i - 1] + (p - rong.pts[i - 1]).normalized() * ThanhLong.LONG / (ThanhLong.N - 1)
		var look := Vector3(0.05 * sin(now * 9.0), -0.03 + 0.05 * sin(now * 7.0), -1).normalized()
		rong.lay(Vector3.RIGHT, look, clampf(0.40 + 0.45 * x["go"] - 0.45 * x["pulse"] + 0.06 * sin(now * 40.0), 0.0, 1.0), now)
		rong.moon(Vector3(0, 0.8, 0.4))
		rong.fade(x["k"], 0.55 + x["hot"])


func _tiger() -> Callable:
	var ho := BachHo.new(s._noise)
	root.add_child(ho)
	ho.shade.visible = false
	const BIG := 8.4
	return func(x: Dictionary) -> void:
		# gầm khi hiện ra, chồm lên lúc lao, hai vuốt ghì vào chiêu địch
		var t := lerpf(1.62, BachHo.HIT[2] - 0.30, smoothstep(0.0, 0.7, x["go"]))
		if x["go"] >= 1.0:
			t = BachHo.HIT[2] - 0.05 + 0.05 * x["pulse"] + 0.012 * sin(now * 31.0)
		ho.pose(t)
		ho.transform = Transform3D((Basis(Vector3.RIGHT, -0.10 * x["go"])).scaled(Vector3.ONE * BIG), Vector3(0, -1.30 * BIG, 2.55 * BIG - 1.2 * x["pulse"]))
		ho.moon(Vector3(0, 0.8, 0.4))
		ho.fade(x["k"])
		ho.power(0.5 + x["hot"])


func _phoenix() -> Callable:
	var chim := PhuongHoang.new(s._noise)
	s.add_child(chim)
	nodes.append(chim)
	var o := {"fresh": true}
	return func(x: Dictionary) -> void:
		var go: float = x["go"]
		chim.pose({"ph": now * (5.5 + 3.0 * go), "beat": lerpf(0.9, 0.55, go), "lift": lerpf(0.30, 0.16, go), "reach": go, "open": 0.35 + 0.5 * x["pulse"], "tuck": 1.0 - go, "fold": 0.12 * go})
		chim.transform = root.transform * Transform3D(_big(3.7), Vector3(0, -0.6 * 3.7 * (1.0 - go), 3.7 * 3.7 - 1.0 * x["pulse"]))
		chim.drag(minf(x["dt"], 0.05), Vector3(0, 1.5 * sin(now * 1.7), 0), o["fresh"])
		o["fresh"] = false
		chim.moon(Vector3(0, 0.8, 0.4))
		chim.fade(x["k"], 0.35 + x["hot"])


func _turtle() -> Callable:
	var vu := HuyenVu.new(s._noise)
	root.add_child(vu)
	vu.shade.visible = false
	const BIG := 5.0
	return func(x: Dictionary) -> void:
		var go: float = x["go"]
		vu.pose({"now": now, "pitch": -0.06 * go, "neck": -0.10 * go, "reach": 0.6 * go + 0.3 * x["pulse"], "open": 0.35 + 0.35 * go - 0.35 * x["pulse"], "step": [go, 0.8 * go], "coil": 0.4 * (1.0 - go), "strike": 0.55 * go + 0.4 * x["pulse"], "hiss": 0.4 + 0.5 * go})
		vu.transform = Transform3D(_big(BIG), Vector3(0, -1.5 * BIG, 3.9 * BIG))
		vu.moon(Vector3(0, 0.8, 0.4))
		vu.fade(x["k"])
		vu.power(0.45 + x["hot"])


## Côn hiện ra trước, lao vào nửa đường thì hóa Bằng.
func _roc() -> Callable:
	var con := CaCon.new(s._noise)
	var bang := DaiBang.new(s._noise)
	root.add_child(con)
	root.add_child(bang)
	con.fill(1.6)
	bang.fill(1.6)
	var flash := _part(a.g["tam"], th._mat("loe_sang", {"tint": Vector3(0.30, 0.62, 1.0), "heart": Vector3(0.9, 0.97, 1.0)}), Transform3D(), 40.0)
	return func(x: Dictionary) -> void:
		var go: float = x["go"]
		var swap := smoothstep(0.02, 0.30, go)
		con.visible = swap < 0.6
		bang.visible = swap > 0.4
		flash.visible = swap > 0.0 and swap < 1.0
		if con.visible:
			con.pose({"ph": now * 4.5, "swim": 1.0, "arch": 0.25, "open": 0.35, "row": 0.4 * sin(now * 1.6), "sweep": 0.3})
			con.transform = Transform3D(_big(2.2), Vector3(0, 0, 5.4 * 2.2))
			con.moon(Vector3(0, 0.8, 0.4))
			con.fade(x["k"] * (1.0 - swap))
			con.power(0.5 + x["hot"])
		if bang.visible:
			bang.pose({"ph": now * 7.0, "beat": 0.7, "lift": 0.26, "nod": -0.05, "open": 0.4 + 0.5 * x["pulse"], "tuck": 0.0, "row": 0.25})
			bang.transform = Transform3D(_big(3.0), Vector3(0, 0.6, 3.8 * 3.0 - 0.9 * x["pulse"]))
			bang.moon(Vector3(0, 0.8, 0.4))
			bang.fade(x["k"] * smoothstep(0.4, 1.0, swap))
			bang.power(0.5 + x["hot"])
		if flash.visible:
			_face_eye(flash, Vector3(0, 0, R), 34.0)
			flash.set_instance_shader_parameter("fade", sin(swap * PI) * x["k"])


func _glutton() -> Callable:
	var all: Array = []
	var put: Callable = s.thao.beast(all)
	nodes.append_array(all)
	return func(x: Dictionary) -> void:
		# khối đầu quay mặt về +Z, nên xoay nửa vòng cho miệng hướng vào địch
		var open: float = clampf(0.45 + 0.60 * x["go"] - 0.75 * x["pulse"] + 0.03 * sin(now * 23.0), 0.05, 1.2)
		var m := root.transform * Transform3D((TURN * Basis(Vector3.RIGHT, 0.04)).scaled(Vector3.ONE * 6.6), Vector3(0, 1.6, 8.6 - 1.2 * x["pulse"]))
		put.call(m, open, 0.6 + x["hot"], 0.8 + x["hot"], x["k"], now * 1.6)


# ---------- kiếm ----------

func _blade() -> Callable:
	var steel: ShaderMaterial
	var n: MeshInstance3D
	var form: Transform3D
	match id:
		&"kiem_loi":
			steel = th._mat("kiem_loi")
			n = _part(th.g["loi"], steel, Transform3D())
			form = Transform3D(AHEAD * Basis.from_scale(Vector3(4.6, 33.0, 4.6)), Vector3(0, 0, 33.0))
		&"khai_thien":
			n = _part(s.quyet.g["khai"], s.quyet.m["kim_kiem"], Transform3D())
			form = Transform3D(AHEAD * Basis.from_scale(Vector3(4.6, 33.0, 4.6)), Vector3(0, 0, 33.0))
		_:
			n = _part(s.hop_a.sword, th._mat("kiem_muc" if id == &"hoang_tuyen" else "than_kiem"), Transform3D())
			form = Transform3D(AHEAD * Basis.from_scale(Vector3(12.0, 6.2, 12.0)), Vector3(0, 0, 3.70 * 6.2 + 0.5))
	n.set_instance_shader_parameter("grow", 1.0)
	n.set_instance_shader_parameter("show", 9.0)
	# kiếm con bay quanh thân kiếm lớn
	var steel2: Material = th._mat("kiem_muc") if id == &"hoang_tuyen" else null
	const N := 18
	var kids := _many(Sword.mesh(), steel2, N)
	if steel2 == null:
		var coat: ShaderMaterial = s._mats["cu_kiem"].duplicate()
		coat.set_shader_parameter("tint", tint)
		kids.material_overlay = coat
	var o := {"bolt": 0.0}
	return func(x: Dictionary) -> void:
		# bản kiếm nằm nghiêng để nhìn ngang vẫn thấy mặt lưỡi, cả thân rung khi ghì
		var roll := PI * 0.5 + 0.22 * sin(now * 1.1)
		n.transform = Transform3D(Basis(Vector3.BACK, roll), Vector3(0, 0, 0.35 * sin(now * 47.0) * x["tense"] - 1.0 * x["pulse"])) * form
		n.set_instance_shader_parameter("fade", x["k"])
		n.set_instance_shader_parameter("hot", 0.25 + x["hot"])
		for i in N:
			var r := TAU * i / N + now * (1.6 if i % 2 else -1.2)
			var w := 7.5 + 3.0 * (i % 3)
			var z: float = 9.0 + 5.0 * (i % 3) - 4.0 * x["go"] + 1.2 * sin(now * 3.0 + i)
			kids.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.BACK, r) * AHEAD * Basis.from_scale(Vector3(22.0, 7.5, 22.0) * (x["k"] + 0.001)), Vector3(cos(r) * w, sin(r) * w, z)))
		if id == &"kiem_loi":
			o["bolt"] -= x["dt"]
			if o["bolt"] <= 0.0 and x["k"] > 0.4:
				o["bolt"] = 0.07
				var p := root.global_transform * Vector3(0, 0, randf_range(2.0, 30.0))
				a.bolt(p, p + s._ball(9.0), 0.20, th.m["set"], 0.18, 2)


## Vạn kiếm xoắn thành mũi khoan, kiếm sau lao lên thế chỗ kiếm trước.
func _swarm() -> Callable:
	const N := 150
	var mm := _many(Sword.mesh(), null, N)
	var coat: ShaderMaterial = s._mats["cu_kiem"].duplicate()
	coat.set_shader_parameter("tint", Color(0.45, 0.76, 1.0))
	mm.material_overlay = coat
	var core := _part(a.g["cot"], th._mat("cot", {"tint": tint, "speed": 2.2}), Transform3D(BACK * Basis.from_scale(Vector3(2.4, 30.0, 2.4)), Vector3.ZERO), 5.0)
	var spin := {"a": 0.0}
	return func(x: Dictionary) -> void:
		spin["a"] += x["dt"] * (1.6 + 2.6 * x["go"] + 2.0 * x["pulse"])
		core.set_instance_shader_parameter("fade", x["k"] * (0.5 + 0.6 * x["hot"]))
		for i in N:
			var v := fposmod(i / float(N) - now * (0.10 + 0.22 * x["go"]), 1.0)
			var r: float = i * 2.399 + spin["a"] * (1.3 - 0.6 * v)
			var w := 0.4 + 10.5 * pow(v, 0.75) * (0.55 + 0.45 * fposmod(i * 0.618, 1.0))
			var p := Vector3(cos(r) * w, sin(r) * w, 5.6 + v * 23.0)
			var way := Vector3(-p.x * 0.055 - sin(r) * 0.30, -p.y * 0.055 + cos(r) * 0.30, -1.0).normalized()
			var b := Basis.looking_at(way) * AHEAD
			mm.multimesh.set_instance_transform(i, Transform3D(b * Basis.from_scale(Vector3(24.0, 7.5, 24.0) * (x["k"] * smoothstep(0.0, 0.05, v) * smoothstep(1.0, 0.9, v) + 0.001)), p))


# ---------- chưởng, quyền ----------

func _hand() -> Callable:
	var n: MeshInstance3D
	var form: Transform3D
	var rings: Array[MeshInstance3D] = []
	match id:
		&"cu_chuong":
			n = _part(s.hop_b.palm, th._mat("tuong", BUDDHA), Transform3D())
			form = Transform3D(_big(9.2), Vector3(0, 1.6, 10.5))
		&"vinh_da":
			n = _part(s.hop_b.claw, th._mat("tuong", DEMON), Transform3D())
			form = Transform3D(_big(9.0), Vector3(0, 1.6, 10.3))
		_:
			n = _part(load("res://assets/hero/nam_dam.res"), s.quyet.m["quyen"], Transform3D())
			form = Transform3D(_big(17.0), Vector3(0, 0, 13.0))
			var q := QuadMesh.new()
			q.size = Vector2.ONE * 5.4
			for i in 6:
				rings.append(_part(q, s.quyet.m["dao"], Transform3D(), -2.0 - i))
				rings[i].set_instance_shader_parameter("kind", float(i))
	var mat := n.material_override as ShaderMaterial
	if id != &"luan_hoi":
		mat.set_shader_parameter("moon", Vector3(0, 0.75, 0.3))
	return func(x: Dictionary) -> void:
		# chưởng ngửa ra lấy đà rồi ép phẳng tới, mỗi lần dồn sức lại thúc thêm một nhịp
		var back := Basis(Vector3.UP, -0.55 * x["cam"] * (0.0 if id == &"luan_hoi" else 1.0)) * Basis(Vector3.RIGHT, 0.45 * (1.0 - x["go"]))
		n.transform = Transform3D(back, Vector3(0, 0, -0.9 * x["pulse"]) + s._ball(0.16 * x["tense"])) * form
		n.set_instance_shader_parameter("fade", x["k"])
		n.set_instance_shader_parameter("power", 0.4 + x["hot"])
		n.set_instance_shader_parameter("aura", Vector3(1.0, 0.70, 0.34))
		for i in rings.size():
			var z := 9.0 + i * 4.2
			rings[i].transform = Transform3D((Basis(Vector3.UP, -0.6 * x["cam"]) * Basis(Vector3.BACK, now * (0.8 + 0.2 * i))).scaled(Vector3.ONE * (4.6 - 0.30 * i)), Vector3(0, 0, z))
			rings[i].set_instance_shader_parameter("fade", x["k"] * 0.8)


## Pháp thân: một người cầm kiếm, một người vung quyền, ba vị cùng đấm, hoặc ba đời cùng đâm.
func _giants() -> Callable:
	var gods: Array[PhapThan] = []
	var blades: Array[MeshInstance3D] = []
	var halos: Array[MeshInstance3D] = []
	var many := id == &"tam_ton" or id == &"tam_the"
	var armed := id == &"kim_than" or id == &"tam_the"
	var tall := 11.0 if many else 14.0
	for i in (3 if many else 1):
		var p := PhapThan.make([PhapThan.PHAT, PhapThan.TIEN, PhapThan.MA][i] if id == &"tam_ton" else PhapThan.TIEN, s._noise, s._cells)
		root.add_child(p)
		p.play("Dam", 1.0, 0.0)
		p.ap.speed_scale = 0.0
		if id == &"kim_than":
			for m in p.parts:
				if m.material_override is ShaderMaterial:
					m.material_override = s.ults._m["tuong"]
		elif id == &"phap_thien":
			p.gild(0.85)
		elif id == &"tam_the" and i > 0:
			for m in p.parts:
				if m.material_override is ShaderMaterial:
					m.material_override = s.quyet.m[["xua", "sau"][i - 1]]
		gods.append(p)
		var c: Color = [Color(1.0, 0.76, 0.36), Color(0.45, 0.78, 1.0), Color(1.0, 0.24, 0.14)][i] if id == &"tam_ton" else ([Color(0.85, 0.92, 1.0), Color(1.0, 0.70, 0.30), Color(0.45, 0.80, 1.0)][i] if id == &"tam_the" else tint)
		halos.append(_part(a.g["tam"], th._mat("hao_quang", {"tint": c}), Transform3D(), -30.0))
		if armed:
			blades.append(_part(s.hop_a.sword, th._mat("than_kiem", {"qi": Vector3(c.r, c.g, c.b)}), Transform3D(), 1.0))
			blades[i].set_instance_shader_parameter("show", 9.0)
	return func(x: Dictionary) -> void:
		var go: float = x["go"]
		for i in gods.size():
			var p := gods[i]
			p.ap.seek(lerpf(0.30, 0.43, smoothstep(0.35, 1.0, go)) + 0.05 * x["pulse"], true)
			var off: Vector3 = [Vector3(0, 1.0, 0), Vector3(2.5 * x["cam"], 10.0, 7.0), Vector3(-2.5 * x["cam"], -9.0, 6.5)][i] if many else Vector3.ZERO
			var reach := (17.0 if not many else 13.0) if armed else 0.0        # có kiếm thì người đứng lùi lại
			var lean := Basis(Vector3.RIGHT, -0.32 * go)
			var body := lean * TURN * _big(tall)
			var hand := Vector3(-0.02, 1.33, 0.95)
			p.transform = Transform3D(body, off * Vector3(1, 1, 1) + Vector3(0, 0, reach - 1.0 * x["pulse"]) - body * hand)
			p.show_up(x["k"], 0.35 + x["hot"])
			halos[i].transform = Transform3D((lean * Basis(Vector3.UP, 0.35) * Basis(Vector3.BACK, now * 0.4)).scaled(Vector3.ONE * tall * 0.95), p.transform * Vector3(0, 1.45, -0.42))
			halos[i].set_instance_shader_parameter("fade", x["k"] * (0.55 + 0.4 * x["hot"]))
			if armed:
				var b := (4.6 if not many else 3.5)
				var fist: Vector3 = root.global_transform.affine_inverse() * p.fist()
				var way := (off * Vector3(0.45, 0.45, 0) - fist).normalized() if go > 0.6 else (Vector3(0, 0.5, -1)).normalized()
				blades[i].transform = Transform3D((Basis.looking_at(way) * Basis(Vector3.BACK, PI * 0.42) * AHEAD)* Basis.from_scale(Vector3(b * 1.8, b, b * 1.8)), fist + way * 0.9 * b)
				blades[i].set_instance_shader_parameter("fade", x["k"])
				blades[i].set_instance_shader_parameter("hot", 0.2 + x["hot"])


## Quỷ Đế dẫn đầu, âm binh tràn quanh thân.
func _ghosts() -> Callable:
	const N := 46
	var king := _part(s.hop_b.emperor, th._mat("tuong", GHOST), Transform3D())
	(king.material_override as ShaderMaterial).set_shader_parameter("moon", Vector3(0, 0.75, 0.3))
	(king.material_override as ShaderMaterial).set_shader_parameter("low", -1.25)
	var army := _many(a.g["quy"], a.m["quy"], N, 2.0)
	return func(x: Dictionary) -> void:
		king.transform = Transform3D((Basis(Vector3.UP, -0.6 * x["cam"]) * Basis(Vector3.RIGHT, -0.18 * x["go"])).scaled(Vector3.ONE * 5.4), Vector3(0, 1.0, 9.5 - 1.0 * x["pulse"]) + s._ball(0.14 * x["tense"]))
		king.set_instance_shader_parameter("fade", x["k"])
		king.set_instance_shader_parameter("power", 0.5 + x["hot"])
		# khói quỷ cuộn dưới chân tượng, che chỗ thân tan vào hư không
		if x["k"] > 0.3 and x["dt"] > 0.002:
			for j in 2:
				var at := root.global_transform * Vector3(randf_range(-7.0, 7.0), randf_range(-16.0, -10.0), randf_range(4.0, 15.0))
				s.bit(1, at, -(x["f"] as Vector3) * 5.0 + s._ball(2.0), randf_range(0.7, 1.2), 5.0, randf_range(8.0, 12.0), Color(0.07, 0.035, 0.12, 0.85), 0.8)
		for i in N:
			var v := fposmod(i * 0.7549 - now * (0.18 + 0.25 * x["go"]), 1.0)
			var r := i * 2.399 + now * 0.7
			var w := lerpf(5.0, 14.0, sqrt(v))
			var p := Vector3(cos(r) * w, sin(r) * w * 0.8, v * 30.0 + 1.5)
			var way := Vector3(-p.x * 0.03, -p.y * 0.03 + 0.12 * sin(now * 5.0 + i), -1.0).normalized()
			army.multimesh.set_instance_transform(i, Transform3D(Basis.looking_at(way).scaled(Vector3.ONE * (2.3 * x["k"] * smoothstep(0.0, 0.08, v) * smoothstep(1.0, 0.85, v) + 0.001)), p))


# ---------- pháp bảo ----------

func _relic() -> Callable:
	var set_: Array[MeshInstance3D] = []
	var size := 1.75
	match id:
		&"bao_thap":
			set_.append(_part(s.ults._g["thap"], null, Transform3D()))
			set_[0].material_overlay = s.ults._m["vang"]
		&"phien_thien":
			size = 9.2
			set_.append(_part(s.quyet.g["an"], s.quyet.m["an"], Transform3D()))
		&"lo_dinh":
			size = 3.0
			set_.append(_part(a.g["lo"], th._mat("lo_dan"), Transform3D()))
			set_.append(_part(a.g["chan_lo"], th._mat("lo_dan", {"plain": 1.0}), Transform3D()))
	var seal := _part(a.g["tam"], th._mat("hao_quang", {"tint": tint}), Transform3D(), 8.0)
	var fire: MeshInstance3D = null
	if id == &"lo_dinh":
		fire = _part(a.g["sen"], th._mat("sen", {"mono": 0.6, "one": Color(1.0, 0.36, 0.08)}), Transform3D(), 6.0)
	return func(x: Dictionary) -> void:
		# đáy hướng vào địch, xoay quanh trục như mũi khoan; bảo ấn thì chỉ lắc nhẹ để còn đọc được mặt ấn
		var turn: float = 0.25 * sin(now * 1.4) if id == &"phien_thien" else now * (1.1 + 1.6 * x["go"])
		var tilt := Basis(Vector3.UP, 0.10 * sin(now * 1.3) - (0.42 if id == &"phien_thien" else 0.18) * x["cam"]) * Basis(Vector3.RIGHT, 0.55 * (1.0 - x["go"]))
		var gone: float = smoothstep(0.0, 0.5, x["k"])
		for n in set_:
			n.transform = Transform3D((tilt * BACK * Basis(Vector3.UP, turn)).scaled(Vector3.ONE * maxf(size * gone, 0.001)), Vector3(0, 0, (4.0 if id == &"phien_thien" else 1.6) - 0.8 * x["pulse"]) + s._ball(0.15 * x["tense"]))
			n.set_instance_shader_parameter("fade", x["k"])
			n.set_instance_shader_parameter("hot", x["hot"])
			n.set_instance_shader_parameter("heat", 0.55 + 0.45 * x["hot"])
		seal.transform = Transform3D(Basis(Vector3.BACK, now * 0.6).scaled(Vector3.ONE * (13.0 + 1.5 * x["pulse"])), Vector3(0, 0, 0.2))
		seal.set_instance_shader_parameter("fade", x["k"] * (0.6 + 0.5 * x["hot"]))
		if fire != null:
			fire.transform = Transform3D((AHEAD * Basis(Vector3.UP, now)).scaled(Vector3.ONE * 8.5), Vector3(0, 0, 3.0))
			fire.set_instance_shader_parameter("open", 0.55 + 0.25 * x["pulse"])
			fire.set_instance_shader_parameter("fade", x["k"])


func _peaks() -> Callable:
	var rock: ShaderMaterial = a.m["nui"].duplicate()
	rock.shader = load("res://shaders/nui_bay.gdshader")
	var all: Array[MeshInstance3D] = []
	for i in 3:
		all.append(_part(a.g["nui"], rock, Transform3D()))
	return func(x: Dictionary) -> void:
		var gone: float = smoothstep(0.0, 0.5, x["k"])
		for i in 3:
			var big: float = [2.7, 1.9, 1.75][i] * maxf(gone, 0.001)
			var o: Vector3 = [Vector3(0, 1.0, 21.5), Vector3(-8.0, -5.0, 21.0), Vector3(7.0, 6.5, 23.0)][i]
			o += Vector3(0.3 * sin(now * 2.0 + i), 0.4 * sin(now * 1.6 + i * 2.0), -0.9 * x["pulse"]) + s._ball(0.15 * x["tense"])
			all[i].transform = Transform3D((AHEAD * Basis(Vector3.UP, i * 2.1 + now * 0.25)).scaled(Vector3.ONE * big), o)
			all[i].set_instance_shader_parameter("hot", 0.10 * x["hot"])


func _lotus() -> Callable:
	var gold := id == &"lien_dai"
	var skin := th._mat("sen", {"mono": 1.0, "one": Color(1.0, 0.56, 0.14)} if gold else {})
	var a1 := _part(a.g["sen"], skin, Transform3D())
	var a2 := _part(a.g["sen"], skin, Transform3D(), -2.0)
	var core := _part(a.g["tam"], th._mat("loe_sang", {"tint": Vector3(1.0, 0.62, 0.22) if gold else Vector3(1.0, 0.40, 0.12), "heart": Vector3(1.0, 0.97, 0.86)}), Transform3D(), 10.0)
	var wheel := _part(a.g["tam"], th._mat("hao_quang", {"tint": tint}), Transform3D(), -4.0)
	return func(x: Dictionary) -> void:
		# đài sen quay mặt vào địch, cánh khép lại lấy sức rồi bung ra ghì
		var open: float = lerpf(0.30, 0.52, x["go"]) + 0.10 * x["pulse"]
		for i in 2:
			var n: MeshInstance3D = [a1, a2][i]
			n.transform = Transform3D((Basis(Vector3.UP, -0.40 * x["cam"]) * AHEAD * Basis(Vector3.UP, now * (0.9 if i == 0 else -0.6))).scaled(Vector3.ONE * [12.0, 16.0][i]), Vector3(0, 0, [10.0, 14.0][i]))
			n.set_instance_shader_parameter("open", open + 0.12 * i)
			n.set_instance_shader_parameter("fade", x["k"])
		_face_eye(core, Vector3(0, 0, 6.5), 15.0 + 4.0 * x["pulse"])
		core.set_instance_shader_parameter("fade", x["k"] * (0.55 + 0.35 * x["hot"]))
		wheel.transform = Transform3D((Basis(Vector3.UP, 0.35) * Basis(Vector3.BACK, now * 0.5)).scaled(Vector3.ONE * 15.0), Vector3(0, 0, 15.0))
		wheel.set_instance_shader_parameter("fade", x["k"] * 0.8)


# ---------- thiên tượng ----------

func _eye() -> Callable:
	var eye := _part(a.g["tam"], a.m["nhan"], Transform3D(), 3.0)
	var ring := _part(a.g["tam"], th._mat("hao_quang", {"tint": tint}), Transform3D(), -4.0)
	var ray := _part(a.g["cot"], th._mat("cot", {"tint": tint, "speed": 2.6}), Transform3D(), 1.0)
	var pith := _part(a.g["cot"], th._mat("cot", {"tint": Color(1.0, 0.95, 0.82), "speed": 3.6}), Transform3D(), 2.0)
	return func(x: Dictionary) -> void:
		var c := Vector3(0, 0, 17.0)
		_face_eye(eye, c, 11.5 + 0.8 * x["pulse"])
		_face_eye(ring, c, 15.0)
		eye.set_instance_shader_parameter("open", x["k"] * (0.90 + 0.10 * sin(now * 9.0)))
		var look := eye.global_basis.x.normalized().dot(x["f"])
		eye.set_instance_shader_parameter("gaze", Vector2(clampf(look, -1.0, 1.0), 0.0))
		ring.set_instance_shader_parameter("fade", x["k"] * 0.7)
		for i in 2:
			var n: MeshInstance3D = [ray, pith][i]
			var w: float = [4.6, 2.0][i] * (0.35 + 0.65 * x["go"]) * (1.0 + 0.35 * x["pulse"] + 0.08 * sin(now * 37.0))
			n.transform = Transform3D(BACK * Basis.from_scale(Vector3(w, 19.0, w)), Vector3(0, 0, -0.4))
			n.set_instance_shader_parameter("fade", x["k"] * x["go"] * (1.3 + x["hot"]))


## Thời luân: ba mặt đồng hồ lồng nhau quay quanh một hạt thời gian.
func _clock() -> Callable:
	var dials: Array[MeshInstance3D] = []
	for i in 3:
		dials.append(_part(a.g["tam"], a.m["gio"], Transform3D(), float(i)))
	var heart := _part(a.g["tam"], th._mat("tinh_hach"), Transform3D(), 6.0)
	var globe := _part(a.g["cau"], th._mat("vom_song", {"tint": tint}), Transform3D(), -3.0)
	return func(x: Dictionary) -> void:
		var c := Vector3(0, 0, 10.5)
		var beat := floorf(now * 3.0) + smoothstep(0.55, 1.0, fposmod(now * 3.0, 1.0))        # nhích từng nấc như kim đồng hồ
		for i in 3:
			var ax: Vector3 = [Vector3(0.2, 1, 0), Vector3(1, 0.3, 0.2), Vector3(0.5, -0.6, 0.6)][i]
			dials[i].transform = Transform3D((Basis(ax.normalized(), beat * [0.16, -0.12, 0.20][i] + i * 1.1)).scaled(Vector3.ONE * [12.0, 10.0, 7.6][i]), c)
			dials[i].set_instance_shader_parameter("fade", x["k"] * (1.1 + 0.6 * x["hot"]))
			dials[i].set_instance_shader_parameter("turn", beat * 0.12 * (1.0 if i % 2 == 0 else -1.0))
		_face_eye(heart, c, 5.5 + 1.2 * x["pulse"])
		heart.set_instance_shader_parameter("fade", x["k"])
		heart.set_instance_shader_parameter("power", 0.7 + 0.3 * x["hot"])
		globe.transform = Transform3D(_big(12.2), c)
		globe.set_instance_shader_parameter("fade", x["k"] * 0.45)


## Tinh hạch dẫn đầu, sao băng kéo đuôi dài theo sau.
func _stars() -> Callable:
	const N := 30
	var tail: ShaderMaterial = s._mats["duoi"].duplicate()
	tail.set_shader_parameter("tint", Color(0.42, 0.62, 1.0))
	var heads := _many(a.g["cau"], a.m["sao"], N, 2.0)
	var tails := _many(s._meshes["duoi"], tail, N, 1.0)
	var heart := _part(a.g["tam"], th._mat("tinh_hach"), Transform3D(), 6.0)
	var plates: Array[MeshInstance3D] = []
	var big := id == &"van_tinh"
	if big:
		var q := PlaneMesh.new()
		q.size = Vector2.ONE * 2.0
		for i in 3:
			plates.append(_part(q, th._mat("tinh_do", {"chart": s.tinh.chart}), Transform3D(), -2.0 - i))
			plates[i].set_instance_shader_parameter("level", 3.0)
	return func(x: Dictionary) -> void:
		for i in N:
			var v := fposmod(i * 0.7549 - now * (0.22 + 0.5 * x["go"]), 1.0)
			var r := i * 2.399 + now * 0.4
			var w := 1.0 + 12.0 * pow(v, 0.8) * (0.4 + 0.6 * fposmod(i * 0.5698, 1.0))
			var p := Vector3(cos(r) * w, sin(r) * w, 1.0 + v * 26.0)
			var way := Vector3(-p.x * 0.05, -p.y * 0.05, -1.0).normalized()
			var k: float = x["k"] * smoothstep(0.0, 0.06, v) * smoothstep(1.0, 0.8, v) * (0.6 + 0.8 * fposmod(i * 0.77, 1.0)) + 0.001
			heads.multimesh.set_instance_transform(i, Transform3D(_big((0.6 if big else 0.8) * k), p))
			tails.multimesh.set_instance_transform(i, Transform3D(Basis.looking_at(way).scaled(Vector3(10.0, 10.0, 3.6) * k), p))
		_face_eye(heart, Vector3(0, 0, 7.0), (11.0 if big else 8.0) + 1.5 * x["pulse"])
		heart.set_instance_shader_parameter("fade", x["k"])
		heart.set_instance_shader_parameter("power", 0.8 + 0.2 * x["hot"])
		heart.set_instance_shader_parameter("tight", 0.4 * x["tense"])
		for i in plates.size():
			plates[i].transform = Transform3D((Basis(Vector3.UP, -0.75 * x["cam"]) * BACK * Basis(Vector3.UP, now * [0.5, -0.35, 0.25][i])).scaled(Vector3.ONE * [9.0, 13.0, 16.0][i]), Vector3(0, 0, [6.0, 12.0, 18.0][i]))
			plates[i].set_instance_shader_parameter("fade", x["k"] * 0.9)


## Chín tầng lôi kiếp: chín lưỡi sét chụm mũi, sét con phóng liên hồi giữa chúng.
func _bolts() -> Callable:
	var mat := th._mat("kiem_loi", {"tint": Color(0.60, 0.36, 1.0), "deep": Color(0.24, 0.10, 0.72)})
	var all: Array[MeshInstance3D] = []
	for i in 9:
		all.append(_part(th.g["loi"], mat, Transform3D()))
		all[i].set_instance_shader_parameter("grow", 1.0)
	var heart := _part(a.g["tam"], th._mat("loe_sang", {"tint": Vector3(0.50, 0.26, 1.0), "heart": Vector3(0.96, 0.92, 1.0)}), Transform3D(), 6.0)
	var o := {"next": 0.0}
	return func(x: Dictionary) -> void:
		for i in 9:
			var r := TAU * i / 9.0 + now * 1.5
			var w := 9.5 + 1.5 * sin(now * 4.0 + i * 2.0)
			var from := Vector3(cos(r) * w, sin(r) * w, 25.0)
			var way := (Vector3(cos(r), sin(r), 0) * 0.7 - from).normalized()
			all[i].transform = Transform3D((Basis.looking_at(way) * Basis(Vector3.BACK, r) * AHEAD) * Basis.from_scale(Vector3(1.5, 27.0, 1.5)), from)
			all[i].set_instance_shader_parameter("fade", x["k"])
			all[i].set_instance_shader_parameter("hot", 0.3 + x["hot"] + 0.6 * float(int(now * 14.0) % 9 == i))
		_face_eye(heart, Vector3(0, 0, 3.0), 13.0 + 4.0 * x["pulse"])
		heart.set_instance_shader_parameter("fade", x["k"] * (0.6 + 0.3 * x["hot"]))
		o["next"] -= x["dt"]
		if o["next"] <= 0.0 and x["k"] > 0.4:
			o["next"] = 0.06
			var r := randf() * TAU
			var g := root.global_transform
			a.bolt(g * Vector3(cos(r) * 11.0, sin(r) * 11.0, randf_range(14.0, 26.0)), g * Vector3(0, 0, randf_range(0.0, 5.0)), 0.24, a.m["set"], 0.16, 2)


## Vòi rồng nằm ngang, đầu nhỏ khoan vào chiêu địch.
func _tornado() -> Callable:
	var all: Array[MeshInstance3D] = []
	for i in 4:
		var n := _part(th.g["voi"], th._mat("voi_rong", {"layer": float(i % 2), "tint": Vector3(0.80, 0.92, 1.05), "glow": Vector3(0.10, 0.22, 0.34)}), Transform3D(), float(i))
		n.set_instance_shader_parameter("seed", i * 0.37)
		n.set_instance_shader_parameter("turn", [1.6, 1.3, -1.4, 1.9][i])
		n.set_instance_shader_parameter("bend", 0.35)
		n.set_instance_shader_parameter("strands", [2.0, 3.0, 2.0, 1.0][i])
		all.append(n)
	var o := {"flash": 0.0, "next": 0.4}
	return func(x: Dictionary) -> void:
		o["flash"] = maxf(o["flash"] - x["dt"] * 4.0, 0.0)
		o["next"] -= x["dt"]
		if o["next"] <= 0.0 and x["k"] > 0.4:
			o["next"] = randf_range(0.12, 0.35)
			o["flash"] = 1.0
			var g := root.global_transform
			var r := randf() * TAU
			a.bolt(g * Vector3(cos(r) * 9.0, sin(r) * 9.0, 22.0), g * Vector3(0, 0, 1.0), 0.22, th.m["set"], 0.2, 3)
		for i in 4:
			var w: float = [1.05, 1.35, 0.75, 1.6][i] * (1.0 + 0.10 * x["pulse"])
			all[i].transform = Transform3D(BACK * Basis(Vector3.UP, now * 2.0) * Basis.from_scale(Vector3(w, 1.15, w)), Vector3(0, 0, -0.5))
			all[i].set_instance_shader_parameter("fade", x["k"])
			all[i].set_instance_shader_parameter("flash", maxf(o["flash"], x["tense"] * 0.7))


## Tay áo vươn lên từ phía người ra chiêu, miệng áo úp lấy chiêu địch, trong lòng là tinh không.
func _sleeve() -> Callable:
	const K := 0.78
	var cloth := _part(th.g["ao"], th.m["ao"], Transform3D(), -40.0)
	var disc := _part(a.g["tam"], th._mat("hao_quang", {"tint": tint}), Transform3D(), 4.0)
	var sky := _part(a.g["tam"], th._mat("tinh_hach"), Transform3D(), 5.0)
	return func(x: Dictionary) -> void:
		var b := (TURN * Basis(Vector3.RIGHT, -0.70 + 0.04 * sin(now * 1.7)) * Basis(Vector3.BACK, 0.05 * sin(now * 1.3))).scaled(Vector3.ONE * K)
		cloth.transform = Transform3D(b, Vector3(0, 0, 1.5 - 1.0 * x["pulse"]) - b * Vector3(0, -7.0, 34.0))
		cloth.set_instance_shader_parameter("sink", 0.0)
		cloth.set_instance_shader_parameter("open", 1.0)
		cloth.set_instance_shader_parameter("pull", 0.6 + 0.8 * x["hot"])
		cloth.set_instance_shader_parameter("fade", x["k"])
		disc.transform = Transform3D(Basis(Vector3.BACK, now * 1.4).scaled(Vector3.ONE * 11.0), Vector3(0, 0, 1.0))
		disc.set_instance_shader_parameter("fade", x["k"] * 0.8)
		_face_eye(sky, Vector3(0, 0, 3.0), 6.5 + 1.5 * x["pulse"])
		sky.set_instance_shader_parameter("fade", x["k"] * x["go"])
		sky.set_instance_shader_parameter("power", 0.7)
