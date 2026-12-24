extends SceneTree
## Đổi khối nặn (.bin) thành lưới Godot có sẵn các mức chi tiết: -- vào.bin ra.res
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	for i in range(0, a.size(), 2):
		var f := FileAccess.open(a[i], FileAccess.READ)
		var nv := f.get_32(); var ni := f.get_32()
		var p := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var x := PackedInt32Array()
		for k in nv:
			p.append(Vector3(f.get_float(), f.get_float(), f.get_float())); n.append(Vector3(f.get_float(), f.get_float(), f.get_float()))
			c.append(Color8(f.get_8(), f.get_8(), f.get_8(), f.get_8()))
		for k in ni: x.append(f.get_32())
		var r := []; r.resize(Mesh.ARRAY_MAX)
		r[Mesh.ARRAY_VERTEX] = p; r[Mesh.ARRAY_NORMAL] = n; r[Mesh.ARRAY_COLOR] = c; r[Mesh.ARRAY_INDEX] = x
		var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, r, [], {}, null, "", Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		im.generate_lods(25.0, 60.0, []); var m := im.get_mesh()
		ResourceSaver.save(m, a[i + 1], ResourceSaver.FLAG_COMPRESS)
		print(a[i + 1], " ", nv, " đỉnh, ", im.get_surface_lod_count(0), " mức, ", FileAccess.open(a[i + 1], FileAccess.READ).get_length() / 1024, " KB")
	quit()
