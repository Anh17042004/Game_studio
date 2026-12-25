extends SceneTree
## Rút nhẹ các mẫu điêu khắc (nguồn ở assets/licenses/NGUON.txt): đèn đá, sư tử đá, đỉnh đồng. Ảnh chỉ giữ đậm nhạt, màu do shader tac pha.
## Chạy: godot --headless --path game3d -s tools/tac_da.gd -- <thư mục chứa ba tệp glb>
const OUT := "res://assets/env/tac/"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var from: String = OS.get_cmdline_user_args()[0]
	_one(from + "/afe883ad.glb", "den_da", 1800, 2.9, 512)
	_one(from + "/4517f1db.glb", "su_tu", 3200, 1.7, 1024)
	_one(from + "/c3fbe533.glb", "dinh", 2600, 2.3, 512)
	quit()


func _one(file: String, name: String, want: int, high: float, px: int) -> void:
	var d := GLTFDocument.new()
	var st := GLTFState.new()
	d.append_from_file(file, st)
	var g: Node = d.generate_scene(st)
	var mi: MeshInstance3D = g.find_children("*", "MeshInstance3D", true, false)[0]
	var t := mi.transform
	var p := mi.get_parent()
	while p is Node3D:
		t = (p as Node3D).transform * t
		p = p.get_parent()
	var a := mi.mesh.surface_get_arrays(0)
	var img: Image = (mi.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture.get_image()
	if img.is_compressed():
		img.decompress()
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(60.0, 60.0, [])
	var best: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for l in im.get_surface_lod_count(0):
		var q := im.get_surface_lod_indices(0, l)
		if absf(q.size() / 3.0 - want) < absf(best.size() / 3.0 - want):
			best = q
	var v: PackedVector3Array = t * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	var box := AABB(v[0], Vector3.ZERO)
	for q in v:
		box = box.expand(q)
	var k := high / box.size.y
	var foot := Vector3(box.get_center().x, box.position.y, box.get_center().z)
	var turn := t.basis.inverse().transposed()
	var used := {}
	var P := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var ids := PackedInt32Array()
	for i in best:
		if not used.has(i):
			used[i] = P.size()
			P.append((v[i] - foot) * k)
			N.append((turn * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array)[i]).normalized())
			U.append((a[Mesh.ARRAY_TEX_UV] as PackedVector2Array)[i])
		ids.append(used[i])
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = P
	o[Mesh.ARRAY_NORMAL] = N
	o[Mesh.ARRAY_TEX_UV] = U
	o[Mesh.ARRAY_INDEX] = ids
	var r := ArrayMesh.new()
	r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
	ResourceSaver.save(r, OUT + name + ".res", ResourceSaver.FLAG_COMPRESS)
	img.clear_mipmaps()
	img.convert(Image.FORMAT_L8)
	img.resize(px, px, Image.INTERPOLATE_LANCZOS)
	var b := img.get_data()                # kéo dãn đậm nhạt cho mọi mẫu cùng một thang
	var s := b.duplicate()
	s.sort()
	var lo := float(s[s.size() / 25])
	var hi := float(s[s.size() * 24 / 25])
	for i in b.size():
		b[i] = clampi(int((b[i] - lo) / maxf(hi - lo, 1.0) * 215.0 + 20.0), 0, 255)
	Image.create_from_data(px, px, false, Image.FORMAT_L8, b).save_jpg(OUT + name + ".jpg", 0.90)
	print("ĐO %s: %d tam giác, %s, đậm nhạt gốc %d tới %d" % [name, ids.size() / 3, r.get_aabb(), lo, hi])
	g.free()
