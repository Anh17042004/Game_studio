extends SceneTree
## Nặn nắm đấm khổng lồ từ bàn tay gốc: co các khớp ngón, cắt ở cổ tay. Mu tay hướng +Y, đấm về -Z, ngón cái bên trái.
## UV2 = (độ khuất sáng trong kẽ ngón, độ lồi của khớp), để vật liệu tả khối tay kể cả khi nhìn thẳng mặt.
## Chạy: godot --headless --path . -s tools/nam_dam.gd -- res://assets/char/Superhero_Male_FullBody.gltf
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	var p := OS.get_cmdline_user_args()
	var body: Node = load(p[0]).instantiate(); root.add_child(body); await process_frame
	var sk: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if mi == null or m.mesh.get_faces().size() > mi.mesh.get_faces().size(): mi = m
	sk.reset_bone_poses()
	var wrist := sk.get_bone_global_rest(sk.find_bone("hand_r")).origin
	Vo.curl(sk, "_r")
	# ngón cái khép lại, vắt ngang trước ngón trỏ và ngón giữa
	for k: Array in [["thumb_01_r", "thumb_02_r", Vector3(-0.90, -0.36, 0.16)], ["thumb_02_r", "thumb_03_r", Vector3(-0.78, -0.26, -0.52)], ["thumb_03_r", "", Vector3(-0.22, 0.10, -1.0)]]:
		var i := sk.find_bone(k[0]); var e := sk.find_bone(k[1]) if k[1] != "" else sk.get_bone_children(i)[0]; var g := sk.get_bone_global_pose(i)
		Vo._turn(sk, i, Basis(Quaternion((sk.get_bone_global_pose(e).origin - g.origin).normalized(), (k[2] as Vector3).normalized())) * g.basis)
	var a := mi.mesh.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var bo: PackedInt32Array = a[Mesh.ARRAY_BONES]; var we: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; var per := bo.size() / v.size(); var skin := mi.skin
	var mat := []
	for i in skin.get_bind_count():
		var b := skin.get_bind_bone(i)
		if b < 0: b = sk.find_bone(skin.get_bind_name(i))
		mat.append(sk.get_bone_global_pose(b) * skin.get_bind_pose(i))
	var o := PackedVector3Array()
	for i in v.size():
		var q := Vector3.ZERO
		for k in per: q += (mat[bo[i * per + k]] * v[i]) * we[i * per + k]
		o.append(q)
	var pts := PackedVector3Array(); var tri := PackedInt32Array(); var seen := {}
	for t in range(0, idx.size(), 3):
		if v[idx[t]].x < wrist.x + 0.10 and v[idx[t + 1]].x < wrist.x + 0.10 and v[idx[t + 2]].x < wrist.x + 0.10:
			for k in 3:
				var q := o[idx[t + k]] - wrist
				var w := Vector3(-q.z, q.y, q.x) * 6.0     # -X -> -Z, trước (+Z) -> -X
				var key := Vector3i((w * 4000.0).round())
				if not seen.has(key): seen[key] = pts.size(); pts.append(w)
				tri.append(seen[key])
	for i in 2: var r := loop(pts, tri); pts = r[0]; tri = r[1]
	var mesh := finish(pts, tri)
	print("nắm đấm ", mesh.get_aabb(), " đỉnh ", mesh.surface_get_arrays(0)[0].size(), " ", ResourceSaver.save(mesh, "res://assets/hero/nam_dam.res")); quit()


## Chia nhỏ và làm mượt lưới tam giác (kiểu Loop), giữ nguyên mép cổ tay.
func loop(p: PackedVector3Array, t: PackedInt32Array) -> Array:
	var ed := {}                      # cạnh -> [đỉnh đối diện...]
	for i in range(0, t.size(), 3):
		for k in 3:
			var a := t[i + k]; var b := t[i + (k + 1) % 3]; var key := Vector2i(mini(a, b), maxi(a, b))
			if not ed.has(key): ed[key] = []
			ed[key].append(t[i + (k + 2) % 3])
	var near := []; var rim := []
	for i in p.size(): near.append({}); rim.append([])
	for e: Vector2i in ed:
		near[e.x][e.y] = true; near[e.y][e.x] = true
		if ed[e].size() == 1: rim[e.x].append(e.y); rim[e.y].append(e.x)
	var o := PackedVector3Array()
	for i in p.size():
		if rim[i].size() == 2: o.append(p[i] * 0.75 + (p[rim[i][0]] + p[rim[i][1]]) * 0.125); continue
		var n: int = near[i].size()
		if n < 3 or not rim[i].is_empty(): o.append(p[i]); continue
		var b := 0.1875 if n == 3 else 0.375 / n; var s := Vector3.ZERO
		for j: int in near[i]: s += p[j]
		o.append(p[i] * (1.0 - n * b) + s * b)
	var mid := {}
	for e: Vector2i in ed:
		mid[e] = o.size()
		o.append((p[e.x] + p[e.y]) * 0.375 + (p[ed[e][0]] + p[ed[e][1]]) * 0.125 if ed[e].size() == 2 else (p[e.x] + p[e.y]) * 0.5)
	var q := PackedInt32Array()
	for i in range(0, t.size(), 3):
		var m := []
		for k in 3: var a := t[i + k]; var b := t[i + (k + 1) % 3]; m.append(mid[Vector2i(mini(a, b), maxi(a, b))])
		q.append_array([t[i], m[0], m[2], m[0], t[i + 1], m[1], m[2], m[1], t[i + 2], m[0], m[1], m[2]])
	return [o, q]


func finish(p: PackedVector3Array, t: PackedInt32Array) -> ArrayMesh:
	var n := PackedVector3Array(); n.resize(p.size()); var flat := PackedVector3Array(); var near := []
	for i in p.size(): near.append({})
	for i in range(0, t.size(), 3):
		var c := (p[t[i + 2]] - p[t[i]]).cross(p[t[i + 1]] - p[t[i]])
		for k in 3: n[t[i + k]] += c; flat.append(p[t[i + k]]); near[t[i + k]][t[i + (k + 1) % 3]] = true
	for i in n.size(): n[i] = n[i].normalized()
	var tm := TriangleMesh.new(); tm.create_from_faces(flat)
	var rays := []
	for i in 64: var y := 1.0 - (i + 0.5) / 64.0; var a := i * 2.39996; rays.append(Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)))
	var ao := PackedFloat32Array(); var cv := PackedFloat32Array()
	for i in p.size():
		var b := Basis(Quaternion(Vector3.UP, n[i])) if n[i].y > -0.999 else Basis(Vector3.RIGHT, PI); var open := 0.0; var all := 0.0
		for r: Vector3 in rays:
			all += r.y; var h := tm.intersect_ray(p[i] + n[i] * 0.006, b * r)
			open += r.y * (1.0 if h.is_empty() else smoothstep(0.05, 0.9, p[i].distance_to(h["position"])))
		ao.append(open / all)
		var s := 0.0
		for j: int in near[i]: s += n[i].dot((p[i] - p[j]).normalized())
		cv.append(s / maxf(near[i].size(), 1.0))
	for pass_ in 3:                   # san đều độ lồi
		var c2 := cv.duplicate()
		for i in p.size():
			var s := cv[i]
			for j: int in near[i]: s += cv[j]
			c2[i] = s / (near[i].size() + 1.0)
		cv = c2
	var uv := PackedVector2Array(); var top := 0.0
	for x in cv: top = maxf(top, x)
	for i in p.size(): uv.append(Vector2(ao[i], clampf(0.5 + 0.5 * cv[i] / (top * 0.6), 0.0, 1.0)))
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = p; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_INDEX] = t; ar[Mesh.ARRAY_TEX_UV2] = uv
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m
