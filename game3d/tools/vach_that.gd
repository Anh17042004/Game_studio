extends SceneTree
## Hai mảng vách ghép khắp các đảo, lấy từ mẫu của họa sĩ (CC-BY, xem assets/licenses/NGUON.txt) thay cho vách nặn.
## Cắt bỏ mặt sau, rút gọn, in hướng mặt đá và khe/gờ vào ảnh. Mặt vách quay về +z, thớ đá đứng.
## Chạy: godot --headless --path game3d -s tools/vach_that.gd -- <thư mục glb>
const Da := preload("res://tools/da_that.gd")
const OUT := "res://assets/env/da/"
# tên -> [tệp, góc xoay, cỡ hộp cũ phải giữ, giữ từ đâu theo bề sâu, tam giác gần, tam giác xa]
const PLAN := {"vach_khoi": ["45b56371.glb", 0.0, Vector3(8.28, 4.95, 3.4), 0.42, 1100, 210], "vach_lop": ["3e3b2d1c.glb", -PI / 2, Vector3(10.21, 10.52, 4.4), 0.25, 1500, 300]}


func _initialize() -> void:
	_go.call_deferred()        # phải đợi cảnh vào cây thì vị trí toàn cục mới đúng


func _go() -> void:
	for n: String in PLAN:
		_one(n, PLAN[n], OS.get_cmdline_user_args()[0])
	quit()


func _one(n: String, e: Array, dir: String) -> void:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(dir + "/" + e[0], st)
	var scene := doc.generate_scene(st)
	root.add_child(scene)
	var V := PackedVector3Array()
	var U := PackedVector2Array()
	var ix := PackedInt32Array()
	var mat: BaseMaterial3D
	for mi: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D(Basis(Vector3.UP, e[1])) * mi.global_transform
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			mat = mi.mesh.surface_get_material(s)
			for i: int in a[Mesh.ARRAY_INDEX]:
				ix.append(i + V.size())
			for v: Vector3 in a[Mesh.ARRAY_VERTEX]:
				V.append(t * v)
			U.append_array(a[Mesh.ARRAY_TEX_UV])
	var box := AABB(V[0], Vector3.ZERO)
	for v in V:
		box = box.expand(v)
	var cut: float = box.position.z + box.size.z * e[3]
	var keep := PackedInt32Array()
	for i in range(0, ix.size(), 3):
		var m := (V[ix[i + 2]] - V[ix[i]]).cross(V[ix[i + 1]] - V[ix[i]]).normalized()
		if maxf(V[ix[i]].z, maxf(V[ix[i + 1]].z, V[ix[i + 2]].z)) > cut and m.z > -0.55:
			keep.append_array([ix[i], ix[i + 1], ix[i + 2]])
	box = AABB(V[keep[0]], Vector3.ZERO)
	for i in keep:
		box = box.expand(V[i])
	var size: Vector3 = e[2]
	var s := size / box.size
	# gộp điểm trùng chỗ để hướng mặt mềm liền qua đường nối ảnh
	var seen := {}
	var P := PackedVector3Array()
	var ip := PackedInt32Array()
	for i in ix:
		var k := Vector3i((V[i] - box.position) / box.size * 20000.0)
		if not seen.has(k):
			seen[k] = P.size()
			P.append(V[i])
		ip.append(seen[k])
	var show := {}
	for i in keep:
		show[i] = true
	var im := Da.bake([P, U, ip, ix], mat.albedo_texture.get_image(), mat.normal_texture.get_image(), null, Basis.IDENTITY, s, 1024, 1.5)
	im.save_png(OUT + n + "_in.png")      # nhập dạng nén cho card đồ họa, xem tệp .import
	im.convert(Image.FORMAT_RGB8)
	if OS.get_environment("D") != "":
		im.save_png(OS.get_environment("D") + "/g16/in_%s.png" % n)
	var Q := PackedVector3Array()
	for v in P:
		Q.append((v - box.get_center()) * s)
	var N := Da.normals(Q, ip)
	var build := func(front: bool) -> Array:
		var b := SurfaceTool.new()
		b.begin(Mesh.PRIMITIVE_TRIANGLES)
		for t in range(0, ix.size(), 3):
			if front and not (show.has(ix[t]) and show.has(ix[t + 1]) and show.has(ix[t + 2])):
				continue
			for i in range(t, t + 3):
				b.set_normal(N[ip[i]])
				b.set_uv(U[ix[i]])
				b.add_vertex(Q[ip[i]])
		b.index()
		return b.commit_to_arrays()
	_save(build.call(true), n, e[4], e[5])
	if n == "vach_khoi":                   # cả khối bốn mặt: cột đá đứng riêng, dùng chung ảnh với vách
		_save(build.call(false), "tru", 1100, 0)
	scene.free()


func _save(a: Array, n: String, want: int, thin: int) -> void:
	var full := ImporterMesh.new()
	full.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	full.generate_lods(60.0, 60.0, [])
	for w: int in [want, thin]:
		if w == 0:
			continue
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for l in full.get_surface_lod_count(0):
			var q := full.get_surface_lod_indices(0, l)
			if absf(q.size() / 3.0 - w) < absf(ix.size() / 3.0 - w):
				ix = q
		var used := {}
		var out := SurfaceTool.new()
		out.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in ix:
			if not used.has(i):
				used[i] = used.size()
				out.set_normal(a[Mesh.ARRAY_NORMAL][i])
				out.set_uv(a[Mesh.ARRAY_TEX_UV][i])
				out.add_vertex(a[Mesh.ARRAY_VERTEX][i])
		for i in ix:
			out.add_index(used[i])
		var fin := ImporterMesh.new()
		fin.add_surface(Mesh.PRIMITIVE_TRIANGLES, out.commit_to_arrays())
		fin.generate_lods(60.0, 60.0, [])
		var m := fin.get_mesh()
		ResourceSaver.save(m, OUT + n + ("_dac" if w == want else "_dac_xa") + ".res", ResourceSaver.FLAG_COMPRESS)
		if thin > 0 and w == want and absf(ix.size() / 3.0 - thin) > thin:      # rút nốt từ bản đã rút, vì một lượt chưa đủ nhẹ
			a = out.commit_to_arrays()
			full = fin
		print("ĐO %s: %d tam giác (từ %d), hộp %s" % [n, ix.size() / 3, a[Mesh.ARRAY_INDEX].size() / 3, m.get_aabb().size])
