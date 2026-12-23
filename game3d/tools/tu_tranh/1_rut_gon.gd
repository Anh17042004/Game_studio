extends SceneTree
## Bước 1: GLB dựng từ tranh -> lưới nhẹ + bản đồ màu mới, ghi ra file thô cho bước 2.
## -- vao.glb tranh_goc.png thu_muc_tam so_tam_giac tranh_da_tach_nen.png
const NECK := 0.255      # từ đây trở lên là đầu, được chia nhiều tam giác và điểm ảnh hơn
const ZOOM := 2.6
const RAMP := 0.07

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var doc := GLTFDocument.new(); var st := GLTFState.new()
	doc.append_from_file(a[0], st)
	var im: ImporterMesh = st.meshes[0].mesh
	var arr := im.get_surface_arrays(0)
	var P: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var U: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]; var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	_bin(a[2] + "/hi_p", P.to_byte_array()); _bin(a[2] + "/hi_n", N.to_byte_array()); _bin(a[2] + "/hi_uv", U.to_byte_array()); _bin(a[2] + "/hi_i", I.to_byte_array())
	var tex: Image = (st.meshes[0].mesh.get_surface_material(0) as BaseMaterial3D).albedo_texture.get_image()
	if tex.is_compressed(): tex.decompress()
	tex.convert(Image.FORMAT_RGBA8); tex.clear_mipmaps(); _bin(a[2] + "/hi_tex", tex.get_data())
	var pic := Image.load_from_file(a[1]); pic.convert(Image.FORMAT_RGBA8)
	var cut := Image.load_from_file(a[4]); cut.convert(Image.FORMAT_RGBA8); var pd := pic.get_data(); var cd := cut.get_data()
	for i in range(3, pd.size(), 4): pd[i] = cd[i]
	pic = Image.create_from_data(pic.get_width(), pic.get_height(), false, Image.FORMAT_RGBA8, pd); _bin(a[2] + "/pic", pic.get_data())
	# hàn đỉnh trùng vị trí, phóng to phần đầu để giữ nét khi rút gọn
	var ids := {}; var W := PackedVector3Array(); var O := PackedVector3Array(); var NN := PackedVector3Array(); var map := PackedInt32Array(); map.resize(P.size())
	for i in P.size():
		var k := P[i]
		var id: int = ids.get(k, -1)
		if id < 0:
			id = O.size(); ids[k] = id; O.append(k); NN.append(Vector3.ZERO)
			W.append(_warp(k))
		map[i] = id; NN[id] += N[i]
	for i in NN.size(): NN[i] = NN[i].normalized()
	var J := PackedInt32Array()
	var drop := FileAccess.get_file_as_bytes(a[2] + "/bo.bin")
	for t in range(0, I.size(), 3):
		if drop.size() > 0 and drop[t / 3]: continue
		var x := map[I[t]]; var y := map[I[t + 1]]; var z := map[I[t + 2]]
		if x != y and y != z and x != z: J.append_array([x, y, z])
	var s := []; s.resize(Mesh.ARRAY_MAX); s[Mesh.ARRAY_VERTEX] = W; s[Mesh.ARRAY_NORMAL] = NN; s[Mesh.ARRAY_INDEX] = J
	var full := ArrayMesh.new(); full.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s)
	var tool := SurfaceTool.new(); tool.create_from(full, 0)
	var lod := tool.generate_lod(0.02, int(a[3]) * 3)
	print("hàn ", O.size(), " tam giác ", J.size() / 3, " -> ", lod.size() / 3)
	# chỉ giữ đỉnh còn dùng
	var used := {}; var W2 := PackedVector3Array(); var N2 := PackedVector3Array(); var L := PackedInt32Array()
	var back := {}
	for i in lod:
		if not used.has(i):
			used[i] = W2.size(); W2.append(W[i]); N2.append(NN[i]); back[W[i]] = O[i]
		L.append(used[i])
	s[Mesh.ARRAY_VERTEX] = W2; s[Mesh.ARRAY_NORMAL] = N2; s[Mesh.ARRAY_INDEX] = L
	var low := ArrayMesh.new(); low.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s)
	print("trải ", low.lightmap_unwrap(Transform3D.IDENTITY, 0.0012), " ", low.lightmap_size_hint)
	var r := low.surface_get_arrays(0)
	var Q: PackedVector3Array = r[Mesh.ARRAY_VERTEX]; var miss := 0
	for i in Q.size():
		if back.has(Q[i]): Q[i] = back[Q[i]]
		else: miss += 1
	print("đỉnh cuối ", Q.size(), " lạc ", miss)
	_bin(a[2] + "/lo_p", Q.to_byte_array()); _bin(a[2] + "/lo_n", (r[Mesh.ARRAY_NORMAL] as PackedVector3Array).to_byte_array())
	_bin(a[2] + "/lo_uv", (r[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).to_byte_array()); _bin(a[2] + "/lo_i", (r[Mesh.ARRAY_INDEX] as PackedInt32Array).to_byte_array())
	var f := FileAccess.open(a[2] + "/size.json", FileAccess.WRITE); f.store_string(JSON.stringify({"tex": [tex.get_width(), tex.get_height()], "pic": [pic.get_width(), pic.get_height()]})); f.close()
	quit()

func _warp(v: Vector3) -> Vector3:
	var h := maxf(v.y - NECK, 0.0); var t := clampf(h / RAMP, 0.0, 1.0)
	var k := lerpf(1.0, ZOOM, t)
	return Vector3(v.x * k, minf(v.y, NECK) + h + (ZOOM - 1.0) * (h * h / (2.0 * RAMP) if t < 1.0 else h - RAMP * 0.5), v.z * k)

func _bin(p: String, b: PackedByteArray) -> void:
	var f := FileAccess.open(p + ".bin", FileAccess.WRITE); f.store_buffer(b); f.close()
