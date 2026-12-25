class_name Nhe
extends RefCounted
## Tự tạo bản ít tam giác cho khối dựng bằng mã, để vật ở xa vẽ nhẹ đi mà nhìn vẫn vậy. Godot tự chọn bản theo cỡ vật trên màn hình.

const CARDS := ["leaf", "co", "linh_thao", "suong", "may_cum", "may_bong", "tia_nang", "day_den", "dom_dom", "den_hang", "troi"]      # tấm phẳng, không có gì để giản lược
static var on := true                  # tắt để so sánh lúc đo
static var _done := {}                 # khối gốc -> khối có bản xa


static func lod(m: Mesh, mat: Material = null) -> Mesh:
	if not on or not m is ArrayMesh or m.get_surface_count() == 0:
		return m
	if _done.has(m):
		return _done[m]
	var o := ArrayMesh.new()
	var won := false
	var box := m.get_aabb().size
	var small := maxf(box.x, maxf(box.y, box.z)) < 160.0          # khối quá lớn mà nén thì lệch vài milimét, dễ nhấp nháy
	for s in m.get_surface_count():
		var own: Material = m.surface_get_material(s)
		var a := m.surface_get_arrays(s)
		var tiers := {}
		var flags := 0
		var firm := _solid(mat if mat else own)
		if firm and small and a[Mesh.ARRAY_NORMAL] != null and a[Mesh.ARRAY_BONES] == null and a[Mesh.ARRAY_CUSTOM0] == null:
			flags = Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES      # nửa số byte mỗi đỉnh
			won = true
		if firm and a[Mesh.ARRAY_INDEX] != null and a[Mesh.ARRAY_INDEX].size() > 900 and a[Mesh.ARRAY_CUSTOM0] == null and a[Mesh.ARRAY_BONES] == null and m.surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES:
			var im := ImporterMesh.new()
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
			im.generate_lods(25.0, 60.0, [])
			for i in im.get_surface_lod_count(0):
				tiers[im.get_surface_lod_size(0, i)] = im.get_surface_lod_indices(0, i)
			won = won or not tiers.is_empty()
		o.add_surface_from_arrays(m.surface_get_primitive_type(s), a, [], tiers, flags)
		o.surface_set_material(s, own)
	o.custom_aabb = m.custom_aabb
	_done[m] = o if won else m
	return _done[m]


static func _solid(m: Material) -> bool:
	if m is ShaderMaterial and m.shader:
		return not (m.shader.resource_path.get_file().get_basename() in CARDS)
	return true


## Gộp các khối đứng yên cùng chất liệu thành một khối, vẽ một lần thay vì từng mảnh.
## most > 0: dùng bản giản lược chừng ấy tam giác cho mỗi mảnh và giữ nguyên khối gốc. Trả về các khối đã gộp.
static func weld(home: Node3D, list: Array, most := 0) -> Array[Node3D]:
	var made: Array[Node3D] = []
	if not on:
		return made
	var piles := {}
	var back := home.global_transform.affine_inverse()
	for n: MeshInstance3D in list:
		for s in n.mesh.get_surface_count():
			var m: Material = n.material_override if n.material_override else n.get_active_material(s)
			if not piles.has(m):
				var st := SurfaceTool.new()
				piles[m] = [st, n.cast_shadow]
			(piles[m][0] as SurfaceTool).append_from(n.mesh if most == 0 else _thin(n.mesh, s, most), s if most == 0 else 0, back * n.global_transform)
	for m: Material in piles:
		var x := MeshInstance3D.new()
		x.mesh = (piles[m][0] as SurfaceTool).commit()
		x.material_override = m
		x.cast_shadow = piles[m][1]
		home.add_child(x)
		made.append(x)
	if most == 0:
		for n: MeshInstance3D in list:
			n.mesh = null
	return made


static var _cut := {}
static func _thin(m: Mesh, s: int, most: int) -> Mesh:
	var key := [m, s, most]
	if _cut.has(key):
		return _cut[key]
	var a := m.surface_get_arrays(s)
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(25.0, 60.0, [])
	for i in im.get_surface_lod_count(0):      # các bản xếp từ nhiều tam giác tới ít
		a[Mesh.ARRAY_INDEX] = im.get_surface_lod_indices(0, i)
		if a[Mesh.ARRAY_INDEX].size() / 3 <= most:
			break
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	_cut[key] = o
	return o


const TILED := ["cung", "ngoi", "vach", "da", "da_dac", "than_cay", "than_truc", "leaf"]
const CELL := 120.0

## Cắt những khối trải dài khắp bản đồ thành ô: ô ngoài khung hình khỏi vẽ, ô ở xa dùng bản ít tam giác.
## Nút gốc giữ lại (rỗng) để các chỗ bật tắt cũ vẫn tác động lên cả khối. Trả về {nút gốc: [các ô]}.
static func tile(root: Node) -> Dictionary:
	var made := {}
	if not on:
		return made
	for n: GeometryInstance3D in root.find_children("*", "GeometryInstance3D", true, false):
		var multi := n as MultiMeshInstance3D
		var mesh: Mesh = multi.multimesh.mesh if multi and multi.multimesh else (n.mesh if n is MeshInstance3D else null)
		if mesh == null or mesh.get_surface_count() != 1:
			continue
		var m: Material = n.material_override if n.material_override else mesh.surface_get_material(0)
		if not m is ShaderMaterial or m.shader == null or not (m.shader.resource_path.get_file().get_basename() in TILED):
			continue
		var box := n.get_aabb()
		if maxf(box.size.x, box.size.z) < 170.0:
			continue
		var parts: Array[GeometryInstance3D] = []
		if multi:
			if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_array_index_len(0) / 3 * multi.multimesh.instance_count < 4000:
				continue
			var piles := {}
			for i in multi.multimesh.instance_count:
				var t := multi.multimesh.get_instance_transform(i)
				piles.get_or_add(Vector2i((Vector2(t.origin.x, t.origin.z) / CELL).round()), []).append(t)
			for c in piles:
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = mesh
				mm.instance_count = piles[c].size()
				for i in piles[c].size():
					mm.set_instance_transform(i, piles[c][i])
				var x := MultiMeshInstance3D.new()
				x.multimesh = mm
				parts.append(x)
			multi.multimesh = null
		else:
			for piece in _split(mesh):
				var x := MeshInstance3D.new()
				x.mesh = lod(piece, m)
				parts.append(x)
			(n as MeshInstance3D).mesh = null
		for x in parts:
			x.material_override = n.material_override
			x.cast_shadow = n.cast_shadow
			x.visibility_range_end = n.visibility_range_end
			n.add_child(x)
		made[n] = parts
	return made


static func _split(m: Mesh) -> Array[ArrayMesh]:
	var a := m.surface_get_arrays(0)
	var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(P.size()))
	var piles := {}
	for i in range(0, idx.size(), 3):
		var c := (P[idx[i]] + P[idx[i + 1]] + P[idx[i + 2]]) / 3.0
		var k := Vector2i(roundi(c.x / CELL), roundi(c.z / CELL))
		if not piles.has(k):
			piles[k] = PackedInt32Array()
		piles[k].append(idx[i])
		piles[k].append(idx[i + 1])
		piles[k].append(idx[i + 2])
	var o: Array[ArrayMesh] = []
	for k in piles:
		var used := {}
		var from := PackedInt32Array()
		var ids := PackedInt32Array()
		for v: int in piles[k]:
			if not used.has(v):
				used[v] = from.size()
				from.append(v)
			ids.append(used[v])
		var b := []
		b.resize(Mesh.ARRAY_MAX)
		for s: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
			if a[s] == null:
				continue
			var q: Variant = a[s].duplicate()
			q.resize(from.size())
			for i in from.size():
				q[i] = a[s][from[i]]
			b[s] = q
		b[Mesh.ARRAY_INDEX] = ids
		var x := ArrayMesh.new()
		x.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
		x.surface_set_material(0, m.surface_get_material(0))
		o.append(x)
	return o
