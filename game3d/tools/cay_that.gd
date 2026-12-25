extends SceneTree
## Lấy dáng thân và chỗ mọc lá của ba cây mẫu CC BY (nguồn ở assets/licenses/NGUON.txt): tùng cổ, phong Nhật, liễu rủ.
## Thân được bỏ đá, rút nhẹ; lá của mẫu chỉ dùng để biết chỗ mọc, tán vẫn là chùm lá vẽ tay của game.
## Chạy: godot --headless --path game3d -s tools/cay_that.gd -- <thư mục chứa ba tệp glb>
const OUT := "res://assets/env/cay/"


func _initialize() -> void:
	var from: String = OS.get_cmdline_user_args()[0]
	_tung(from + "/8b73fd97.glb")
	_phong(from + "/b6eb6274.glb")
	_lieu(from + "/422de237.glb")
	quit()


## Mọi mảnh của mẫu: [tên chất liệu, đỉnh đã về chỗ, hướng, UV, chỉ số, ảnh].
func _open(file: String) -> Array:
	var d := GLTFDocument.new()
	var st := GLTFState.new()
	d.append_from_file(file, st)
	var g: Node = d.generate_scene(st)
	var out := []
	for mi: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
		var t := mi.transform
		var p := mi.get_parent()
		while p is Node3D:
			t = (p as Node3D).transform * t
			p = p.get_parent()
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var mt := mi.mesh.surface_get_material(s) as BaseMaterial3D
			var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			for i in n.size():
				n[i] = (t.basis.inverse().transposed() * n[i]).normalized()
			out.append([str(mt.resource_name), t * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array), n, a[Mesh.ARRAY_TEX_UV], a[Mesh.ARRAY_INDEX], mt.albedo_texture])
	g.free()
	return out


## Đánh số cụm liền nhau của từng tam giác.
func _parts(v: PackedVector3Array, ix: PackedInt32Array, eps: float) -> PackedInt32Array:
	var id := {}
	var par := PackedInt32Array()
	par.resize(v.size())
	for i in v.size():
		var k := Vector3i((v[i] / eps).round())
		if not id.has(k):
			id[k] = i
		par[i] = id[k]
	var root := func(x: int) -> int:
		while par[x] != x:
			par[x] = par[par[x]]
			x = par[x]
		return x
	for i in range(0, ix.size(), 3):
		var r: int = root.call(ix[i])
		par[root.call(ix[i + 1])] = r
		par[root.call(ix[i + 2])] = r
	var out := PackedInt32Array()
	for i in range(0, ix.size(), 3):
		out.append(root.call(ix[i]))
	return out


## Rút về chừng `want` tam giác rồi ghi. box: tự trải vỏ cây theo mặt (mẫu không có UV dùng được).
func _save(name: String, v: PackedVector3Array, n: PackedVector3Array, u: PackedVector2Array, ix: PackedInt32Array, want: int, box: bool, spots: PackedVector3Array, sizes := PackedFloat32Array()) -> void:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	if not box:
		a[Mesh.ARRAY_TEX_UV] = u
	a[Mesh.ARRAY_INDEX] = ix
	var st := SurfaceTool.new()
	st.create_from_arrays(a)
	st.index()
	a = st.commit_to_arrays()
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(60.0, 60.0, [])
	var best: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for l in im.get_surface_lod_count(0):
		var q := im.get_surface_lod_indices(0, l)
		if absf(q.size() / 3.0 - want) < absf(best.size() / 3.0 - want):
			best = q
	v = a[Mesh.ARRAY_VERTEX]
	n = a[Mesh.ARRAY_NORMAL]
	var top := 0.0
	for p in v:
		top = maxf(top, p.y)
	var used := {}
	var P := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var C := PackedColorArray()
	var ids := PackedInt32Array()
	for i in range(0, best.size(), 3):
		var f := n[best[i]] + n[best[i + 1]] + n[best[i + 2]]
		var side := 0 if not box else (1 if absf(f.x) > absf(f.z) else 2)
		for j in 3:
			var o := best[i + j]
			var k := o * 3 + side
			if not used.has(k):
				used[k] = P.size()
				P.append(v[o])
				N.append(n[o])
				U.append((a[Mesh.ARRAY_TEX_UV] as PackedVector2Array)[o] if not box else Vector2(v[o].z if side == 1 else v[o].x + 0.7, v[o].y) / 1.5)
				C.append(Color(clampf(0.86 - 0.16 * v[o].y / top + 0.16 * n[o].y, 0.0, 1.0) * smoothstep(-0.35, 0.45, v[o].y), 1, 1))
			ids.append(used[k])
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = P
	o[Mesh.ARRAY_NORMAL] = N
	o[Mesh.ARRAY_TEX_UV] = U
	o[Mesh.ARRAY_COLOR] = C
	o[Mesh.ARRAY_INDEX] = ids
	var r := ArrayMesh.new()
	r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
	r.set_meta("la", spots)
	if sizes.size() > 0:
		r.set_meta("dai", sizes)
	ResourceSaver.save(r, OUT + name + ".res", ResourceSaver.FLAG_COMPRESS)
	print("ĐO %s: %d tam giác, %d chỗ lá, hộp %s" % [name, ids.size() / 3, spots.size(), r.get_aabb()])


## Gom các điểm gần nhau thành một chỗ mọc lá.
func _pile(pts: PackedVector3Array, cell: float, least := 1) -> PackedVector3Array:
	var piles := {}
	for p in pts:
		var k := Vector3i((p / cell).round())
		if not piles.has(k):
			piles[k] = [Vector3.ZERO, 0]
		piles[k][0] += p
		piles[k][1] += 1
	var out := PackedVector3Array()
	for k in piles:
		if piles[k][1] >= least:
			out.append(piles[k][0] / piles[k][1])
	return out


func _foot(v: PackedVector3Array, ix: PackedInt32Array, high: float) -> Vector3:
	var low := INF
	for i in ix:
		low = minf(low, v[i].y)
	var sum := Vector3.ZERO
	var n := 0
	for i in ix:
		if v[i].y < low + high:
			sum += v[i]
			n += 1
	return Vector3(sum.x / n, low, sum.z / n)


func _tung(file: String) -> void:
	var K := 0.0152
	var all := _open(file)
	var wood: Array
	var leaf := PackedVector3Array()
	for q: Array in all:
		if q[4].size() / 3 > 6000:
			wood = q
		else:
			for i in range(0, q[4].size(), 3):
				leaf.append((q[1][q[4][i]] + q[1][q[4][i + 1]] + q[1][q[4][i + 2]]) / 3.0)
	var img: Image = (wood[5] as Texture2D).get_image()
	if img.is_compressed():
		img.decompress()
	var v: PackedVector3Array = wood[1]
	var ix: PackedInt32Array = wood[4]
	var keep := PackedInt32Array()
	for i in range(0, ix.size(), 3):      # bỏ đá và cỏ dưới gốc: nhận theo màu ảnh
		var brown := 0
		var mid: Vector2 = (wood[3][ix[i]] + wood[3][ix[i + 1]] + wood[3][ix[i + 2]]) / 3.0
		for w: Vector2 in [mid, mid.lerp(wood[3][ix[i]], 0.7), mid.lerp(wood[3][ix[i + 1]], 0.7), mid.lerp(wood[3][ix[i + 2]], 0.7)]:
			var c := img.get_pixel(posmod(int(w.x * img.get_width()), img.get_width()), posmod(int(w.y * img.get_height()), img.get_height()))
			brown += int(c.r > c.g * 1.12 and c.r - c.b > 0.09)
		if brown >= 2 or v[ix[i]].y > -40.0:
			keep.append_array([ix[i], ix[i + 1], ix[i + 2]])
	var part := _parts(v, keep, 0.01)
	var count := {}
	for p in part:
		count[p] = count.get(p, 0) + 1
	var big: int = count.keys().reduce(func(x: int, y: int) -> int: return x if count[x] > count[y] else y)
	ix = PackedInt32Array()
	for t in part.size():
		if part[t] == big:
			ix.append_array([keep[t * 3], keep[t * 3 + 1], keep[t * 3 + 2]])
	var foot := _foot(v, ix, 40.0)
	for i in v.size():
		v[i] = (v[i] - foot) * K
		if v[i].y < 0.5:                   # gốc cắt khỏi đá thì kéo rễ xòe cắm xuống đất
			var d := 1.0 - v[i].y / 0.5
			v[i] = Vector3(v[i].x * (1.0 + 0.45 * d * d), v[i].y - 0.55 * d, v[i].z * (1.0 + 0.45 * d * d))
	for i in leaf.size():
		leaf[i] = (leaf[i] - foot) * K
	_save("co_tung", v, wood[2], wood[3], ix, 2900, false, _pile(leaf, 0.36))
	img.convert(Image.FORMAT_L8)           # chỉ lấy đậm nhạt của vỏ, màu do shader pha
	img.save_jpg(OUT + "vo_tung.jpg", 0.90)


func _phong(file: String) -> void:
	var K := 4.5
	var wood: Array
	var leaf := PackedVector3Array()
	for q: Array in _open(file):
		if q[4].size() / 3 > 6000:
			wood = q
		elif q[0] == "Leaves":
			for i in range(0, q[4].size(), 3):
				leaf.append((q[1][q[4][i]] + q[1][q[4][i + 1]] + q[1][q[4][i + 2]]) / 3.0)
	var v: PackedVector3Array = wood[1]
	var foot := _foot(v, wood[4], 0.25)
	for i in v.size():
		v[i] = (v[i] - foot) * K
		var r := Vector2(v[i].x, v[i].z).length()
		if v[i].y < 0.8 and r > 0.85:          # mẫu có cả mâm rễ rộng: thu lại, cho cắm xuống đất
			var s := (0.85 + (r - 0.85) * 0.32) / r
			v[i] = Vector3(v[i].x * s, v[i].y - (r - 0.85) * 0.30, v[i].z * s)
	for i in leaf.size():
		leaf[i] = (leaf[i] - foot) * K
	print("ĐO lá phong ", leaf.size())
	for p in v:                              # cành ngọn chưa có lá thì cho mọc thêm
		if p.y > 2.6 and Vector2(p.x, p.z).length() > 1.7:
			leaf.append(p)
	_save("phong", v, wood[2], wood[3], wood[4], 3000, true, _pile(leaf, 0.55, 2))


func _lieu(file: String) -> void:
	var K := 1.12
	var wood: Array
	var hang: Array
	for q: Array in _open(file):
		if q[0] == "Tree_0" or wood.is_empty():
			if not wood.is_empty():
				hang = wood
			wood = q
		else:
			hang = q
	if (wood[4] as PackedInt32Array).size() > (hang[4] as PackedInt32Array).size():
		var t := wood
		wood = hang
		hang = t
	var v: PackedVector3Array = wood[1]
	var foot := _foot(v, wood[4], 0.3) + Vector3(0, 0.1, 0)
	for i in v.size():
		v[i] = (v[i] - foot) * K
	var u: PackedVector2Array = wood[3]
	var ix: PackedInt32Array = hang[4]
	var part := _parts(hang[1], ix, 0.0005)
	var box := {}
	for t in part.size():
		for j in 3:
			var p: Vector3 = (hang[1][ix[t * 3 + j]] - foot) * K
			box[part[t]] = box[part[t]].expand(p) if box.has(part[t]) else AABB(p, Vector3.ZERO)
	var spots := PackedVector3Array()
	var long := PackedFloat32Array()
	for k in box:                             # mỗi bức mành của mẫu cho vài dải liễu
		var b: AABB = box[k]
		var wide := maxf(b.size.x, b.size.z)
		for e in (2 if wide > 0.7 else 1):
			var f := 0.5 if wide <= 0.7 else 0.22 + 0.56 * e
			spots.append(Vector3(b.position.x + b.size.x * f, b.end.y, b.position.z + b.size.z * f))
			long.append(b.size.y)
	_save("lieu", v, wood[2], u, wood[4], 1700, false, spots, long)
