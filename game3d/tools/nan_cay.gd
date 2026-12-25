extends SceneTree
## Lấy thân cây cổ thụ của Quaternius (Stylized Nature MegaKit, CC0), rút nhẹ, ghi kèm chỗ mọc từng chùm lá để ghép tán của game.
## Chạy: godot --headless --path game3d -s tools/nan_cay.gd -- <thư mục glTF của bộ mẫu>
const OUT := "res://assets/env/cay/"
const K := 0.47                    # cây mẫu cao 16-19 m, trong game chừng 8 m


func _initialize() -> void:
	var from: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for i in 5:
		_one(from, i + 1)
	for p in [["Bark_TwistedTree", "vo_xoan"], ["Bark_NormalTree", "vo_thuong"]]:
		var m := Image.load_from_file("%s/%s.png" % [from, p[0]])
		print("ĐO ảnh vỏ ", m.get_size())
		m.convert(Image.FORMAT_RGB8)
		m.resize(512, int(512.0 * m.get_height() / m.get_width()), Image.INTERPOLATE_LANCZOS)
		m.save_jpg(OUT + p[1] + ".jpg", 0.93)
	quit()


func _one(from: String, n: int) -> void:
	var d := GLTFDocument.new()
	var st := GLTFState.new()
	d.append_from_file("%s/TwistedTree_%d.gltf" % [from, n], st)
	var g: Node = d.generate_scene(st)
	var m: Mesh = (g.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	var a := m.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var mid := Vector3.ZERO            # dời gốc cây về tâm
	var cnt := 0
	for v in V:
		if v.y < 0.8:
			mid += v
			cnt += 1
	mid = Vector3(mid.x / cnt, 0.12, mid.z / cnt)
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(60.0, 60.0, [])
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for l in im.get_surface_lod_count(0):
		var q := im.get_surface_lod_indices(0, l)
		if absf(q.size() / 3.0 - 1100.0) < absf(ix.size() / 3.0 - 1100.0):
			ix = q
	var used := {}
	var P := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var C := PackedColorArray()
	var ids := PackedInt32Array()
	for i in ix:
		if not used.has(i):
			used[i] = P.size()
			P.append((V[i] - mid) * K)
			N.append(a[Mesh.ARRAY_NORMAL][i])
			U.append(a[Mesh.ARRAY_TEX_UV][i])
			C.append(Color(clampf(a[Mesh.ARRAY_COLOR][i].r, 0.0, 1.0), 1, 1))
		ids.append(used[i])
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = P
	o[Mesh.ARRAY_NORMAL] = N
	o[Mesh.ARRAY_TEX_UV] = U
	o[Mesh.ARRAY_COLOR] = C
	o[Mesh.ARRAY_INDEX] = ids
	var r := ArrayMesh.new()
	r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
	# chỗ mọc lá: gom các phiến lá gần nhau thành chùm
	var L: PackedVector3Array = m.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]
	var piles := {}
	for v in L:
		var p := (v - mid) * K
		var k := Vector3i((p / 0.62).round())
		if not piles.has(k):
			piles[k] = [Vector3.ZERO, 0]
		piles[k][0] += p
		piles[k][1] += 1
	var spots := PackedVector3Array()
	for k in piles:
		if piles[k][1] > 5:
			spots.append(piles[k][0] / piles[k][1])
	r.set_meta("la", spots)
	ResourceSaver.save(r, OUT + "than_%d.res" % n, ResourceSaver.FLAG_COMPRESS)
	print("ĐO thân %d: %d tam giác, %d chùm lá, cỡ %s, UV tới %s" % [n, ids.size() / 3, spots.size(), r.get_aabb().size, Array(U).reduce(func(x: Vector2, y: Vector2) -> Vector2: return x.max(y))])
	g.free()
