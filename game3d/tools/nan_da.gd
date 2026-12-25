extends SceneTree
## Nặn VÁCH đá kiểu vẽ tay (đá tảng nay làm bằng tools/da_that.gd): khối lớn xếp cột, mặt đẽo phẳng, cạnh vát mềm. Bản dày chi tiết được in thành ảnh
## (RGB: hướng mặt đá, A: gờ sáng / khe tối) rồi phủ lên một khối nhẹ, như các game lớn vẫn làm.
## Chạy: godot --headless --path game3d -s tools/nan_da.gd -- [tên...]      (không ghi tên thì nặn hết)
const OUT := "res://assets/env/da/"
const PANELS := {"vach_khoi": [Vector3(8.28, 4.95, 3.4), Vector2i(1024, 612), 5, 2, 11, 900, 210], "vach_lop": [Vector3(10.21, 10.52, 4.4), Vector2i(1024, 1056), 5, 4, 23, 1500, 300]}
var g := RandomNumberGenerator.new()
var warp := FastNoiseLite.new()


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	warp.frequency = 0.22
	warp.fractal_octaves = 3
	var jobs := []
	for n: String in PANELS:
		if a.is_empty() or n in a:
			_panel(n, PANELS[n])
	quit()


static func _smin(a: float, b: float, k: float) -> float:
	var h := clampf(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
	return lerpf(b, a, h) - k * h * (1.0 - h)


## Các khối đá của một mảng vách: [tâm x, tâm y, nửa rộng, nửa cao, độ nhô, [các mặt đẽo: nghiêng x, nghiêng y, lùi]]
func _blocks(s: Vector3, cols: int, rows: int) -> Array:
	var o := []
	var x := -s.x * 0.5
	for c in cols:
		var w := s.x / cols * g.randf_range(0.72, 1.28)
		if c == cols - 1:
			w = s.x * 0.5 - x
		var y := -s.y * 0.5
		var shove := g.randf_range(-0.16, 0.16) * s.z
		var many := maxi(rows + g.randi_range(-1, 1), 1)
		for r in many:
			var h := s.y / many * g.randf_range(0.7, 1.3)
			if r == many - 1:
				h = s.y * 0.5 - y
			if h > 0.3:
				var cuts := [[g.randf_range(-0.16, 0.16), g.randf_range(-0.12, 0.05), 0.0]]
				for k in 3:
					var t := g.randf() * TAU
					cuts.append([cos(t) * g.randf_range(0.45, 0.95), sin(t) * g.randf_range(0.30, 0.75), g.randf_range(-0.04, 0.20)])
				o.append([x + w * 0.5, y + h * 0.5, w * 0.5, h * 0.5, shove + g.randf_range(-0.11, 0.11) * s.z, cuts])
			y += h
		x += w
	return o


func _panel(n: String, q: Array) -> void:
	var s: Vector3 = q[0]
	var px: Vector2i = q[1]
	g.seed = q[4]
	warp.seed = q[4]
	var bl := _blocks(s, q[2], q[3])
	var z := PackedFloat32Array()
	z.resize(px.x * px.y)
	for j in px.y:
		for i in px.x:
			var u := (i + 0.5) / px.x * 2.0 - 1.0
			var v := 1.0 - (j + 0.5) / px.y * 2.0
			var x := u * s.x * 0.5
			var y := v * s.y * 0.5
			var wx := x + warp.get_noise_2d(x * 1.6, y * 0.7) * 0.75
			var wy := y + warp.get_noise_2d(x * 0.9 + 50.0, y * 1.5) * 0.55
			var best := -s.z * 0.34
			for b: Array in bl:
				var dx := wx - float(b[0])
				var dy := wy - float(b[1])
				if absf(dx) > b[2] + 0.7 or absf(dy) > b[3] + 0.7:
					continue
				var f: float = b[4]
				var top := f
				for c: Array in b[5]:
					f = _smin(f, top + c[0] * dx + c[1] * dy + c[2] + (b[2] * absf(c[0]) + b[3] * absf(c[1])) * 0.30 if c[2] != 0.0 else top + c[0] * dx + c[1] * dy, 0.10)
				f = _smin(f, top + 0.10 + (b[2] + 0.10 - absf(dx)) * 2.4, 0.22)         # cạnh đứng dốc, vát tròn
				f = _smin(f, top + 0.10 + (b[3] + 0.10 - absf(dy)) * 1.7, 0.22)
				best = -_smin(-best, -f, 0.10)
			best += warp.get_noise_2d(x * 5.0, y * 2.2) * 0.07
			var e := pow(pow(absf(u), 7.0) + pow(absf(v), 7.0), 1.0 / 7.0)
			best = lerpf(best, -s.z * 0.5, smoothstep(0.86, 1.0, e + warp.get_noise_2d(x * 1.2, y * 1.2) * 0.05) )
			z[j * px.x + i] = best
	var step := Vector2(s.x / px.x, s.y / px.y)
	var blur := _blur(z, px, 9, false)
	var img := Image.create_empty(px.x, px.y, false, Image.FORMAT_RGBA8)
	for j in px.y:
		for i in px.x:
			var o := j * px.x + i
			var dx := (z[j * px.x + mini(i + 1, px.x - 1)] - z[j * px.x + maxi(i - 1, 0)]) / (2.0 * step.x)
			var dy := (z[maxi(j - 1, 0) * px.x + i] - z[mini(j + 1, px.y - 1) * px.x + i]) / (2.0 * step.y)
			var m := Vector3(-dx, -dy, 1.0).normalized()
			img.set_pixel(i, j, Color(m.x * 0.5 + 0.5, m.y * 0.5 + 0.5, m.z * 0.5 + 0.5, clampf(0.5 + (z[o] - blur[o]) * 4.2, 0.0, 1.0)))
	_keep(img, n)
	var nu := 96
	var nv := int(96.0 * s.y / s.x)
	var P := PackedVector3Array()
	var U := PackedVector2Array()
	for j in nv + 1:
		for i in nu + 1:
			var u := float(i) / nu
			var v := float(j) / nv
			P.append(Vector3((u - 0.5) * s.x, (0.5 - v) * s.y, z[mini(int(v * px.y), px.y - 1) * px.x + mini(int(u * px.x), px.x - 1)]))
			U.append(Vector2(clampf(u, 0.002, 0.998), clampf(v, 0.002, 0.998)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_grid(st, P, U, nu, nv, 0, true)
	_save(st, n, q[5], q[6])


func _keep(img: Image, n: String) -> void:
	img.generate_mipmaps()
	ResourceSaver.save(ImageTexture.create_from_image(img), OUT + n + "_in.res", ResourceSaver.FLAG_COMPRESS)
	img.clear_mipmaps()
	var home := OS.get_environment("D")
	if home != "":
		img.convert(Image.FORMAT_RGB8)
		img.save_png(home + "/g16/in_" + n + ".png")


## Trung bình quanh mỗi điểm, hai lượt ngang dọc.
func _blur(z: PackedFloat32Array, px: Vector2i, r: int, around: bool) -> PackedFloat32Array:
	var a := z
	for pass_ in 2:
		for way in 2:
			var o := PackedFloat32Array()
			o.resize(a.size())
			var len_ := px.x if way == 0 else px.y
			for l in (px.y if way == 0 else px.x):
				var sum := 0.0
				var at := func(k: int) -> int:
					k = posmod(k, len_) if around and way == 0 else clampi(k, 0, len_ - 1)
					return l * px.x + k if way == 0 else k * px.x + l
				for k in range(-r, r + 1):
					sum += a[at.call(k)]
				for k in len_:
					o[at.call(k)] = sum / (2 * r + 1)
					sum += a[at.call(k + r + 1)] - a[at.call(k - r)]
			a = o
	return a


func _grid(st: SurfaceTool, P: PackedVector3Array, U: PackedVector2Array, nu: int, nv: int, from: int, cut := false) -> void:
	for i in P.size():
		var x := i % (nu + 1)
		var y := i / (nu + 1)
		var l := P[y * (nu + 1) + maxi(x - 1, 0)]
		var r := P[y * (nu + 1) + mini(x + 1, nu)]
		var t := P[maxi(y - 1, 0) * (nu + 1) + x]
		var b := P[mini(y + 1, nv) * (nu + 1) + x]
		var m := (b - t).cross(r - l)
		st.set_normal(m.normalized() if m.length_squared() > 1e-10 else (Vector3.UP if y == 0 else Vector3.DOWN))
		st.set_uv(U[i])
		st.add_vertex(P[i])
	for y in nv:
		for x in nu:
			var a := from + y * (nu + 1) + x
			var c := a + nu + 1
			if cut:                        # bỏ viền ngoài theo đường lượn, để mảng đá không có mép thẳng
				var u := (x + 0.5) / nu * 2.0 - 1.0
				var v := (y + 0.5) / nv * 2.0 - 1.0
				if pow(pow(absf(u), 4.5) + pow(absf(v), 4.5), 1.0 / 4.5) + warp.get_noise_2d(u * 9.0, v * 9.0) * 0.16 > 1.0:
					continue
			for k in [a, a + 1, c, a + 1, c + 1, c]:
				st.add_index(k)


## Rút khối dày xuống chừng want tam giác, kèm một bản xa nhẹ hơn nữa.
func _save(st: SurfaceTool, n: String, want: int, thin: int) -> void:
	var a := st.commit_to_arrays()
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(60.0, 60.0, [])
	for w in [want, thin]:
		if w == 0:
			continue
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for l in im.get_surface_lod_count(0):
			var q := im.get_surface_lod_indices(0, l)
			if absf(q.size() / 3.0 - w) < absf(ix.size() / 3.0 - w):
				ix = q
		var used := {}
		var out := SurfaceTool.new()
		out.begin(Mesh.PRIMITIVE_TRIANGLES)
		var ids := PackedInt32Array()
		for i in ix:
			if not used.has(i):
				used[i] = used.size()
				out.set_normal(a[Mesh.ARRAY_NORMAL][i])
				out.set_uv(a[Mesh.ARRAY_TEX_UV][i])
				out.add_vertex(a[Mesh.ARRAY_VERTEX][i])
			ids.append(used[i])
		for i in ids:
			out.add_index(i)
		var fin := ImporterMesh.new()
		fin.add_surface(Mesh.PRIMITIVE_TRIANGLES, out.commit_to_arrays())
		fin.generate_lods(60.0, 60.0, [])
		var m := fin.get_mesh()
		ResourceSaver.save(m, OUT + n + ("_dac" if w == want else "_dac_xa") + ".res", ResourceSaver.FLAG_COMPRESS)
		print("ĐO %s: %d tam giác, hộp %s" % [n, ix.size() / 3, m.get_aabb().size])
