extends SceneTree
## Bản nhẹ của hai khối vách cho lúc ở xa: hàn đỉnh, rút mặt, rồi chụp mặt trước của khối gốc làm ảnh phủ.
## Chạy cần màn hình: godot --path game3d -s tools/nuong_da_xa.gd
const DIR := "res://assets/env/da/"
const WANT := {"vach_khoi": 230, "vach_lop": 300}


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	for n: String in WANT:
		var src: Mesh = load(DIR + n + ".res")
		_thin(src, n, WANT[n])
		await _shot(src, n)
	quit()


func _thin(src: Mesh, n: String, want: int) -> void:
	var a := src.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ids := {}
	var P := PackedVector3Array()
	var ix := PackedInt32Array()
	for i: int in a[Mesh.ARRAY_INDEX]:
		var k := Vector3i((V[i] * 500.0).round())
		if not ids.has(k):
			ids[k] = P.size()
			P.append(V[i])
		ix.append(ids[k])
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	var best := _collapse(P, ix, want)
	var box := src.get_aabb()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(0)
	for i in best:
		var p := P[i]
		tool.set_uv(Vector2((p.x - box.position.x) / box.size.x, 1.0 - (p.y - box.position.y) / box.size.y))
		tool.add_vertex(p)
	tool.index()
	tool.generate_normals()
	ResourceSaver.save(tool.commit(), DIR + n + "_xa.res", ResourceSaver.FLAG_COMPRESS)
	print("ĐO %s: %d -> %d mặt" % [n, ix.size() / 3, best.size() / 3])


## Gộp dần cạnh nào làm lệch hình ít nhất (sai số bậc hai Garland-Heckbert), giữ mép ngoài của tấm đá.
func _collapse(P: PackedVector3Array, ix: PackedInt32Array, want: int) -> PackedInt32Array:
	var T := []
	for t in ix.size() / 3:
		var e := Vector3i(ix[t * 3], ix[t * 3 + 1], ix[t * 3 + 2])
		if e.x != e.y and e.y != e.z and e.z != e.x:
			T.append(e)
	var Q := []
	for i in P.size():
		Q.append([])                       # các mặt phẳng phải bám: pháp tuyến, độ lệch, sức nặng
	var used := {}
	for e: Vector3i in T:
		for k in 3:
			var u := e[k]
			var v := e[(k + 1) % 3]
			var id := Vector2i(mini(u, v), maxi(u, v))
			used[id] = used.get(id, 0) + 1
	for e: Vector3i in T:
		var f := (P[e.y] - P[e.x]).cross(P[e.z] - P[e.x])
		var n := f.normalized()
		for k in 3:
			Q[e[k]].append(Vector4(n.x, n.y, n.z, -n.dot(P[e.x])) * sqrt(f.length()))
			var u := e[k]
			var v := e[(k + 1) % 3]
			if used[Vector2i(mini(u, v), maxi(u, v))] == 1:
				var m := (P[v] - P[u]).cross(n)
				var w := m.normalized() * m.length() * 1.5
				for i: int in [u, v]:
					Q[i].append(Vector4(w.x, w.y, w.z, -w.dot(P[u])))
	var cost := func(from: int, to: int) -> float:
		var p := Vector4(P[to].x, P[to].y, P[to].z, 1.0)
		var c := 0.0
		for q: Vector4 in Q[from]:
			var d := q.dot(p)
			c += d * d
		return c
	while T.size() > want:
		var near := {}
		for e: Vector3i in T:
			for k in 3:
				near.get_or_add(e[k], []).append(e)
		var list := []
		var seen := {}
		for e: Vector3i in T:
			for k in 3:
				for way: Vector2i in [Vector2i(e[k], e[(k + 1) % 3]), Vector2i(e[(k + 1) % 3], e[k])]:
					if not seen.has(way):
						seen[way] = true
						list.append([cost.call(way.x, way.y), way])
		list.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
		var locked := {}
		var into := {}
		var left := T.size()
		for c: Array in list:              # mỗi lượt gộp nhiều cạnh không dính nhau
			if left <= want or into.size() > 24:
				break
			var way: Vector2i = c[1]
			var ok := not locked.has(way.x) and not locked.has(way.y)
			for e: Vector3i in near[way.x] if ok else []:
				if e.x == way.y or e.y == way.y or e.z == way.y:
					continue
				var o := [P[e.x], P[e.y], P[e.z]]
				var was: Vector3 = (o[1] - o[0]).cross(o[2] - o[0])
				o[[e.x, e.y, e.z].find(way.x)] = P[way.y]
				var now: Vector3 = (o[1] - o[0]).cross(o[2] - o[0])
				if now.normalized().dot(was.normalized()) < 0.25:
					ok = false
			if not ok:
				continue
			into[way.x] = way.y
			Q[way.y].append_array(Q[way.x])
			for e: Vector3i in near[way.x]:
				for k in 3:
					locked[e[k]] = true
			left -= 2
		if into.is_empty():
			break
		var next := []
		for e: Vector3i in T:
			var n := Vector3i(into.get(e.x, e.x), into.get(e.y, e.y), into.get(e.z, e.z))
			if n.x != n.y and n.y != n.z and n.z != n.x:
				next.append(n)
		T = next
	var out := PackedInt32Array()
	for e: Vector3i in T:
		out.append_array([e.x, e.y, e.z])
	return out


func _shot(src: Mesh, n: String) -> void:
	var box := src.get_aabb()
	var vp := SubViewport.new()
	vp.size = Vector2i(512, 512)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var x := MeshInstance3D.new()
	x.mesh = src
	x.scale = Vector3(1.0 / box.size.x, 1.0 / box.size.y, 1.0 / box.size.z)
	x.position = -box.get_center() * x.scale
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = load(DIR + n + "_mau.jpg")
	x.material_override = m
	vp.add_child(x)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0.36, 0.31, 0.27)
	vp.add_child(e)
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.size = 1.0
	c.near = 0.05
	c.far = 5.0
	c.position = Vector3(0, 0, 2)
	vp.add_child(c)
	c.current = true
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var o := vp.get_texture().get_image()
	o.convert(Image.FORMAT_RGB8)
	o.save_jpg(DIR + n + "_xa.jpg", 0.9)
	vp.queue_free()
