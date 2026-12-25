extends SceneTree
## Đá quét thật (Mossy Rock Environment Pack, CC0) thay cho đá nặn: khối nhẹ của họa sĩ giữ nguyên, thêm chân chìm đất,
## in hướng mặt đá (RGB) và khe/gờ (A) của cả năm tảng vào chung một tờ ảnh để vẽ một lượt.
## Chuẩn bị: tải gói đá, giải nén, rồi  node ../toolkit/templates/godot/blend_ra_obj.js <gói>/mossy_rock_env_pack.blend <obj>
## Chạy: godot --headless --path game3d -s tools/da_that.gd -- <thư mục obj> <thư mục ảnh>
const OUT := "res://assets/env/da/"
const T := 640
const PLAN := [["tang_1", "rock_03", true, Vector3(2.19, 1.43, 3.34)], ["tang_2", "rock_05", false, Vector3(2.56, 1.20, 3.01)], ["tang_4", "rock_01", false, Vector3(2.10, 1.72, 1.94)], ["tang_5", "rock_02", false, Vector3(1.80, 1.16, 2.97)], ["tang_6", "rock_04", true, Vector3(2.12, 1.23, 2.74)]]


## [điểm, uv, tam giác (chỉ số điểm), tam giác (chỉ số uv)]
static func read(p: String) -> Array:
	var V := PackedVector3Array()
	var U := PackedVector2Array()
	var a := PackedInt32Array()
	var b := PackedInt32Array()
	for l in FileAccess.get_file_as_string(p).split("\n"):
		var w := l.split(" ")
		match w[0]:
			"v": V.append(Vector3(float(w[1]), float(w[2]), float(w[3])))
			"vt": U.append(Vector2(float(w[1]), 1.0 - float(w[2])))
			"f":
				for i in range(2, w.size() - 1):
					for k: int in [1, i + 1, i]:
						a.append(int(w[k].get_slice("/", 0)) - 1)
						b.append(int(w[k].get_slice("/", 1)) - 1)
	return [V, U, a, b]


static func normals(V: PackedVector3Array, ix: PackedInt32Array) -> PackedVector3Array:
	var N := PackedVector3Array()
	N.resize(V.size())
	for i in range(0, ix.size(), 3):
		var m := (V[ix[i + 2]] - V[ix[i]]).cross(V[ix[i + 1]] - V[ix[i]])
		for k in 3:
			N[ix[i + k]] += m
	for i in N.size():
		N[i] = N[i].normalized()
	return N


static func soft(im: Image, by: int) -> Image:
	var o: Image = im.duplicate()
	var w := im.get_width()
	o.resize(w / by, w / by, Image.INTERPOLATE_LANCZOS)
	o.resize(w, w, Image.INTERPOLATE_CUBIC)
	return o


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var sheet := Image.create_empty(T * PLAN.size(), T, false, Image.FORMAT_RGBA8)
	for col in PLAN.size():
		var e: Array = PLAN[col]
		var full := read("%s/mossy_%s.obj" % [a[0], e[1]])
		var lite := read("%s/mossy_%s%s.obj" % [a[0], e[1], "_LOD_1" if full[2].size() > 1600 else ""])
		var turn := Basis(Vector3.UP, PI / 2 if e[2] else 0.0)
		var box := AABB(turn * full[0][0], Vector3.ZERO)
		for v: Vector3 in full[0]:
			box = box.expand(turn * v)
		var size: Vector3 = e[3]
		var s := Vector3(size.x / box.size.x, size.y * 0.72 / box.size.y, size.z / box.size.z)      # 28% dưới là chân chìm đất
		var move := func(v: Vector3) -> Vector3: return (turn * v - box.get_center()) * s + Vector3(0, size.y * 0.14, 0)
		var pic := func(tail: String) -> Image: return Image.load_from_file("%s/mossy_%s%s.png" % [a[1], e[1], tail])
		sheet.blit_rect(bake(full, pic.call(""), pic.call("_norm"), pic.call("_disp"), turn, s, T), Rect2i(0, 0, T, T), Vector2i(col * T, 0))
		_mesh(e[0], lite, move, size, col)
	sheet.save_png(OUT + "tang_in.png")      # nhập dạng nén cho card đồ họa, xem tang_in.png.import
	sheet.convert(Image.FORMAT_RGB8)
	if OS.get_environment("D") != "":
		sheet.save_png(OS.get_environment("D") + "/g16/in_tang.png")
	quit()


## In một mẫu ra ảnh vuông: RGB là hướng mặt đá theo khối đã xoay và kéo cỡ, A là khe tối / gờ sáng. deep có thể không có.
static func bake(m: Array, skin: Image, nor: Image, deep: Image, turn: Basis, s: Vector3, T: int, edge := 0.75) -> Image:
	for im: Image in [skin, nor, deep]:
		if im != null:
			im.decompress()
			im.convert(Image.FORMAT_RGBA8)
			im.resize(T, T, Image.INTERPOLATE_LANCZOS)
	if deep == null:
		deep = Image.create_empty(T, T, false, Image.FORMAT_RGBA8)
	var skin_low := soft(skin, 20)
	var deep_low := soft(deep, 20)
	var V: PackedVector3Array = m[0]
	var U: PackedVector2Array = m[1]
	var N := normals(V, m[2])
	var done := PackedByteArray()
	done.resize(T * T)
	var px := PackedColorArray()
	px.resize(T * T)
	for i in range(0, m[2].size(), 3):
		var p := [V[m[2][i]], V[m[2][i + 1]], V[m[2][i + 2]]]
		var q := [U[m[3][i]] * T, U[m[3][i + 1]] * T, U[m[3][i + 2]] * T]
		var d1: Vector2 = q[1] - q[0]
		var d2: Vector2 = q[2] - q[0]
		var det := d1.cross(d2)
		if absf(det) < 1e-6:
			continue
		var tan_: Vector3 = ((p[1] - p[0]) * d2.y - (p[2] - p[0]) * d1.y) / det
		var bit: Vector3 = ((p[2] - p[0]) * d1.x - (p[1] - p[0]) * d2.x) / det       # hướng v xuống dưới trong ảnh
		for y in range(maxi(int(minf(q[0].y, minf(q[1].y, q[2].y))), 0), mini(int(maxf(q[0].y, maxf(q[1].y, q[2].y))) + 2, T)):
			for x in range(maxi(int(minf(q[0].x, minf(q[1].x, q[2].x))), 0), mini(int(maxf(q[0].x, maxf(q[1].x, q[2].x))) + 2, T)):
				var r := Vector2(x + 0.5, y + 0.5) - (q[0] as Vector2)
				var u := r.cross(d2) / det
				var v := d1.cross(r) / det
				if u < -0.02 or v < -0.02 or u + v > 1.02:
					continue
				var up := (N[m[2][i]] * (1.0 - u - v) + N[m[2][i + 1]] * u + N[m[2][i + 2]] * v).normalized()
				var tx := (tan_ - up * tan_.dot(up)).normalized()
				var ty := (bit - up * bit.dot(up)).normalized()
				var c := nor.get_pixel(x, y)
				var o := tx * (c.r * 2.0 - 1.0) - ty * (c.g * 2.0 - 1.0) + up * maxf(c.b * 2.0 - 1.0, 0.05)
				o = ((turn * o) / s).normalized()
				var k := skin.get_pixel(x, y).get_luminance() - skin_low.get_pixel(x, y).get_luminance()
				var h := deep.get_pixel(x, y).r - deep_low.get_pixel(x, y).r
				px[y * T + x] = Color(o.x * 0.5 + 0.5, o.y * 0.5 + 0.5, o.z * 0.5 + 0.5, clampf(0.5 + k * edge + h * 2.2, 0.0, 1.0))
				done[y * T + x] = 1
	for step in 12:                        # loang mép ra ngoài để không lộ viền khi nhìn xa
		var was := done.duplicate()
		for y in T:
			for x in T:
				if was[y * T + x]:
					continue
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var g := Vector2i(x, y) + d
					if g.x >= 0 and g.y >= 0 and g.x < T and g.y < T and was[g.y * T + g.x]:
						px[y * T + x] = px[g.y * T + g.x]
						done[y * T + x] = 1
						break
	var out := Image.create_empty(T, T, false, Image.FORMAT_RGBA8)
	for y in T:
		for x in T:
			out.set_pixel(x, y, px[y * T + x] if done[y * T + x] else Color(0.5, 1.0, 0.5, 0.5))
	return out


func _mesh(n: String, m: Array, move: Callable, size: Vector3, col: int) -> void:
	var V := PackedVector3Array()
	for v: Vector3 in m[0]:
		V.append(move.call(v))
	var N := normals(V, m[2])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var put := func(p: Vector3, nn: Vector3, uv: Vector2) -> void:
		st.set_normal(nn)
		st.set_uv(Vector2((col + clampf(uv.x, 0.002, 0.998)) / PLAN.size(), uv.y))
		st.add_vertex(p)
	var edge := {}
	for i in range(0, m[2].size(), 3):
		for k in 3:
			var f: int = m[2][i + k]
			var g: int = m[2][i + (k + 1) % 3]
			put.call(V[f], N[f], m[1][m[3][i + k]])
			if edge.has([g, f]):
				edge.erase([g, f])
			else:
				edge[[f, g]] = [m[1][m[3][i + k]], m[1][m[3][i + (k + 1) % 3]]]
	var foot := func(p: Vector3) -> Vector3: return Vector3(p.x * 0.80, -size.y * 0.5, p.z * 0.80)
	for k: Array in edge:                 # mép hở: kéo xuống thành chân đá rồi khép đáy
		var p: Vector3 = V[k[0]]
		var q: Vector3 = V[k[1]]
		var u: Array = edge[k]
		for t: Array in [[p, N[k[0]], u[0]], [foot.call(p), N[k[0]], u[0]], [q, N[k[1]], u[1]], [q, N[k[1]], u[1]], [foot.call(p), N[k[0]], u[0]], [foot.call(q), N[k[1]], u[1]], [foot.call(q), Vector3.DOWN, u[1]], [foot.call(p), Vector3.DOWN, u[0]], [Vector3(0, -size.y * 0.5, 0), Vector3.DOWN, u[0]]]:
			put.call(t[0], t[1], t[2])
	st.index()
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays())
	im.generate_lods(60.0, 60.0, [])
	var out := im.get_mesh()
	ResourceSaver.save(out, OUT + n + "_dac.res", ResourceSaver.FLAG_COMPRESS)
	print("ĐO %s: %d tam giác, %d cạnh hở đã khép, hộp %s" % [n, out.surface_get_array_index_len(0) / 3, edge.size(), out.get_aabb().size])
