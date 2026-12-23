class_name FaceTool
extends RefCounted
## Nặn đầu người từ dữ liệu MakeHuman (CC0): khuôn gốc + các thanh trượt, xuất lưới đã đặt đúng chỗ trên bộ xương.

const SRC := "res://tools/nguon/mat/"
## Nét chung: thon, mắt dài xếch, mũi cao, môi gọn.
const BASE := {
	"asian-male-young": 0.62, "caucasian-male-young": 0.38, "universal-male-young-averagemuscle-averageweight": 1.0,
	"male-young-averagemuscle-averageweight-idealproportions": 1.0,
	"head-oval": 0.55, "head-age-decr": 0.35, "head-fat-decr": 0.35, "chin-width-decr": 0.45, "chin-triangle": 0.45, "chin-jaw-drop-decr": 0.25,
	"nose-scale-horiz-decr": 0.35, "nose-width1-decr": 0.4, "nose-width2-decr": 0.4, "nose-width3-decr": 0.45, "nose-point-width-decr": 0.4, "nose-flaring-decr": 0.5, "nose-greek-incr": 0.25, "nose-volume-decr": 0.3,
	"mouth-scale-horiz-decr": 0.25, "mouth-angles-up": 0.25, "mouth-lowerlip-volume-incr": 0.25,
	"l-cheek-volume-decr": 0.25, "r-cheek-volume-decr": 0.25, "eyebrows-angle-up": 0.45,
	"l-eye-scale-incr": 0.45, "r-eye-scale-incr": 0.45, "l-eye-corner2-up": 0.5, "r-eye-corner2-up": 0.5, "l-eye-bag-decr": 0.6, "r-eye-bag-decr": 0.6,
	"l-ear-scale-decr": 0.3, "r-ear-scale-decr": 0.3, "l-ear-wing-decr": 0.5, "r-ear-wing-decr": 0.5,
}
static var _v := PackedVector3Array()
static var _uv := PackedVector2Array()
static var _f: Array = []

var v: PackedVector3Array
var to_hero: Transform3D
var eye_y := 0.0


static func _load_obj(path: String, vs: PackedVector3Array, uv: PackedVector2Array, faces: Array, group := "") -> void:
	var on := group == ""
	for l in FileAccess.open(path, FileAccess.READ).get_as_text().split("\n"):
		if l.begins_with("v "):
			var p := l.split_floats(" ", false)
			vs.append(Vector3(p[1], p[2], p[3]))
		elif l.begins_with("vt "):
			var p := l.split_floats(" ", false)
			uv.append(Vector2(p[1], 1.0 - p[2]))
		elif l.begins_with("g ") and group != "":
			on = l.strip_edges() == "g " + group
		elif l.begins_with("f ") and on:
			var q := []
			for t in l.strip_edges().split(" ", false).slice(1):
				var a := t.split("/")
				q.append(Vector2i(int(a[0]) - 1, int(a[1]) - 1))
			faces.append(q)


## extra: thanh trượt riêng của nhân vật. eye: tâm hai mắt trên bộ xương. k: tỉ lệ mét / đơn vị gốc.
func shape(extra: Dictionary, eye: Vector3, k: Vector3) -> void:
	if _v.is_empty():
		_load_obj(SRC + "base.obj", _v, _uv, _f, "body")
	v = _v.duplicate()
	var all := BASE.duplicate()
	for e: String in extra:
		all[e] = all.get(e, 0.0) + extra[e]
	for t: String in all:
		for l in FileAccess.open(SRC + "tg/%s.target" % t, FileAccess.READ).get_as_text().split("\n"):
			if l.length() > 3 and not l.begins_with("#"):
				var p := l.split_floats(" ", false)
				v[int(p[0])] += Vector3(p[1], p[2], p[3]) * all[t]
	# tâm mắt = tâm khối khớp mắt trong lưới gốc
	var c := (v[14598] + v[14662]) * 0.5
	c = Vector3(0, 0, 0)
	for i in range(13606, 13614):
		c += v[i] / 8.0
	c.x = 0.0
	to_hero = Transform3D(Basis.from_scale(k), eye - c * k)


func _emit(st: SurfaceTool, p: Vector3, uv: Vector2, sk: Skeleton3D, col := Color(0, 0, 0)) -> void:
	st.set_uv(uv)
	st.set_color(col)
	var n := smoothstep(1.615, 1.55, p.y) if p.z < 0.045 else 0.0
	var s := smoothstep(1.53, 1.46, p.y)
	st.set_bones(PackedInt32Array([sk.find_bone("Head"), sk.find_bone("neck_01"), sk.find_bone("spine_03"), 0]))
	st.set_weights(PackedFloat32Array([1.0 - n, n * (1.0 - s), n * s, 0.0]))
	st.add_vertex(p)


## Da đầu và cổ; ảnh da cắt đúng vùng đầu để nét. Trả về [lưới, các đỉnh].
func skin(sk: Skeleton3D, low: float, uv_rect: Rect2) -> Array:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var pts := PackedVector3Array()
	var used := {}
	for q: Array in _f:
		var ok := true
		for a: Vector2i in q:
			var p := to_hero * v[a.x]
			if p.y < low or absf(p.x) > 0.115:
				ok = false
		if not ok:
			continue
		for i: int in [0, 2, 1, 0, 3, 2]:
			var a: Vector2i = q[i]
			var p := to_hero * v[a.x]
			_emit(st, p, (_uv[a.y] - uv_rect.position) / uv_rect.size, sk)
			if not used.has(a.x):
				used[a.x] = true
				pts.append(p)
	st.generate_normals()
	st.index()
	st.generate_tangents()
	return [st.commit(), pts]


func uv_rect(low: float) -> Rect2:
	var r := Rect2()
	var first := true
	for q: Array in _f:
		for a: Vector2i in q:
			var p := to_hero * v[a.x]
			if p.y > low and absf(p.x) < 0.115:
				if first:
					r = Rect2(_uv[a.y], Vector2.ZERO)
					first = false
				r = r.expand(_uv[a.y])
	return r


## Phụ kiện bám theo mặt: mắt, lông mày, lông mi.
func fit(name: String, sk: Skeleton3D, lift := 0.0) -> ArrayMesh:
	var vs := PackedVector3Array()
	var uv := PackedVector2Array()
	var faces := []
	_load_obj(SRC + name + ".obj", vs, uv, faces)
	var sc := Vector3.ONE
	var out := PackedVector3Array()
	var on := false
	for l in FileAccess.open(SRC + name + ".mhclo", FileAccess.READ).get_as_text().split("\n"):
		var w := l.strip_edges().split(" ", false)
		if w.size() == 4 and w[0].ends_with("_scale"):
			var ax := "xyz".find(w[0][0])
			sc[ax] = absf(v[int(w[1])][ax] - v[int(w[2])][ax]) / float(w[3])
		elif w.size() > 0 and w[0] == "verts":
			on = true
		elif on and w.size() == 9:
			out.append(v[int(w[0])] * float(w[3]) + v[int(w[1])] * float(w[4]) + v[int(w[2])] * float(w[5]) + Vector3(float(w[6]), float(w[7]), float(w[8])) * sc)
		elif on and w.size() == 1 and w[0].is_valid_int():
			out.append(v[int(w[0])])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for q: Array in faces:
		var t: Vector2 = uv[q[0].y]
		if name == "eye" and t.x > 0.86 and t.y > 0.86:
			continue
		for i: int in ([0, 2, 1, 0, 3, 2] if q.size() == 4 else [0, 2, 1]):
			_emit(st, to_hero * out[q[i].x] + Vector3(0, 0, lift), uv[q[i].y], sk)
	st.generate_normals()
	st.index()
	return st.commit()
