extends SceneTree
## Đúc dáng ngồi thiền của nhân vật thành một khối tĩnh, dùng cho Nguyên Anh và hư ảnh lúc độ kiếp.
## Chạy: godot --headless --path . -s tools/nan_nguyen_anh.gd
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	var body: Node3D = Hero.SCENE.instantiate(); root.add_child(body)
	var ap: AnimationPlayer = body.get_node("Anim"); var skel: Skeleton3D = body.get_node(Hero.SK)
	Vo.teach(ap, skel)
	ap.play("Thien"); ap.advance(1.0); await process_frame; skel.force_update_all_bone_transforms()
	var v := PackedVector3Array(); var idx := PackedInt32Array(); var n := PackedVector3Array()
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		var b := m.bake_mesh_from_current_skeleton_pose()
		var x := body.global_transform.affine_inverse() * m.global_transform
		for k in b.get_surface_count():
			var a := b.surface_get_arrays(k); var base := v.size(); var av: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var an: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			for i in av.size(): v.append(x * av[i]); n.append((x.basis * an[i]).normalized())
			if a[Mesh.ARRAY_INDEX] == null or (a[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty(): for i in av.size(): idx.append(base + i)
			else: for i in a[Mesh.ARRAY_INDEX]: idx.append(base + i)
	# gộp các đỉnh gần nhau thành ô 1,1 cm: hư ảnh phát sáng nên không cần nhiều lưới
	var cell := {}; var nv := PackedVector3Array(); var nn := PackedVector3Array(); var cnt := PackedFloat32Array(); var to := PackedInt32Array()
	for i in v.size():
		var c := Vector3i((v[i] / 0.013).round())
		if not cell.has(c): cell[c] = nv.size(); nv.append(Vector3.ZERO); nn.append(Vector3.ZERO); cnt.append(0.0)
		var j: int = cell[c]; to.append(j); nv[j] += v[i]; nn[j] += n[i]; cnt[j] += 1.0
	for j in nv.size(): nv[j] /= cnt[j]; nn[j] = nn[j].normalized()
	var ni := PackedInt32Array(); var had := {}
	for i in range(0, idx.size(), 3):
		var t := [to[idx[i]], to[idx[i + 1]], to[idx[i + 2]]]
		if t[0] == t[1] or t[1] == t[2] or t[0] == t[2]: continue
		if had.has(Vector3i(t[0], t[1], t[2])): continue
		had[Vector3i(t[0], t[1], t[2])] = true; ni.append_array(t)
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = nv; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_INDEX] = ni
	var out := ArrayMesh.new(); out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	print("ĐO ", idx.size() / 3, " tam giác còn ", ni.size() / 3, " hộp ", out.get_aabb(), " lưu ", ResourceSaver.save(out, "res://assets/skill/nguyen_anh.res", ResourceSaver.FLAG_COMPRESS)); quit()
