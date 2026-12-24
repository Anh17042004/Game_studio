extends SceneTree
## Giảm số tam giác của tượng nặn để đặt trong cảnh. -- <khối gốc> <khối ra> <số tam giác>
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var m: ArrayMesh = load(a[0])
	var s := m.surface_get_arrays(0)
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, s)
	im.generate_lods(60.0, 25.0, [])
	var want := int(a[2]) * 3
	var best: PackedInt32Array = s[Mesh.ARRAY_INDEX]
	for i in im.get_surface_lod_count(0):
		var l := im.get_surface_lod_indices(0, i)
		if absi(l.size() - want) < absi(best.size() - want):
			best = l
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var map := {}
	for i in best:
		if not map.has(i):
			map[i] = map.size()
			st.set_color((s[Mesh.ARRAY_COLOR] as PackedColorArray)[i])
			st.set_normal((s[Mesh.ARRAY_NORMAL] as PackedVector3Array)[i])
			st.add_vertex((s[Mesh.ARRAY_VERTEX] as PackedVector3Array)[i])
	for i in best:
		st.add_index(map[i])
	var out := st.commit()
	ResourceSaver.save(out, a[1], ResourceSaver.FLAG_COMPRESS)
	print("tam giác %d -> %d, đỉnh %d" % [(s[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3, best.size() / 3, map.size()])
	quit()
