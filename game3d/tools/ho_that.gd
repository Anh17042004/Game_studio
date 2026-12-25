extends SceneTree
## Nắn mẫu hổ có sẵn cho khớp bộ xương BachHo rồi cất thành assets/linh_thu/ho.res và ho_da.png.
## Chạy: godot --headless --path game3d -s tools/ho_that.gd -- <ho.glb> <da.png>
## UV = da; UV2 = x lúc nghỉ, lớp lông; COLOR = y / 2.4, (z + 2) / 5, 0, loại: 1 lông, 0.08 răng lưỡi mắt, 0.04 vuốt, 0 ngọn vuốt.

const S := 0.0133
const DZ := 0.82
const LIMB := {"UpperArm": 0, "Forearm": 1, "Hand": 2, "Finger0": 2, "Thigh": 8, "Calf": 9, "HorseLink": 10, "Foot": 10, "Toe0": 10}


func _initialize() -> void:
	_go.call_deferred()


static func _to(p: Vector3) -> Vector3:
	return Vector3(-p.x * S, p.y * S + 0.02, -p.z * S + DZ)


func _go() -> void:
	var args := OS.get_cmdline_user_args()
	_skin(args[1])
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(args[0], st)
	var o: Node3D = doc.generate_scene(st)
	root.add_child(o)
	var sk: Skeleton3D = o.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = o.find_children("*", "MeshInstance3D", true, false)[0]
	var a := mi.mesh.surface_get_arrays(0)
	var names := PackedStringArray()
	var at := {}
	for i in mi.skin.get_bind_count():
		var id := mi.skin.get_bind_bone(i)
		if id < 0:
			id = sk.find_bone(mi.skin.get_bind_name(i))
		names.append(sk.get_bone_name(id))
		at[sk.get_bone_name(id).get_slice("_0", 0)] = mi.skin.get_bind_pose(i).affine_inverse().origin
	# phép dời riêng cho từng đốt chân: từ khớp của mẫu sang khớp của BachHo
	var move := {}
	for side in ["L", "R"]:
		var m := Vector3(-1.0 if side == "L" else 1.0, 1, 1)
		var j := func(n: String) -> Vector3: return _to(at["Bip01 %s %s" % [side, n]])
		var low := Vector3(0, j.call("Hand").y, 0)
		var wrist := BachHo.WRIST * m * Vector3(1, 0, 1) + low
		var hock := BachHo.HOCK * m * Vector3(1, 0, 1) + Vector3(0, j.call("HorseLink").y, 0)
		move[side + "UpperArm"] = BachHo._bone(j.call("UpperArm"), j.call("Forearm"), BachHo.SHOULDER * m, BachHo.ELBOW * m, Vector3.BACK)
		move[side + "Forearm"] = BachHo._bone(j.call("Forearm"), j.call("Hand"), BachHo.ELBOW * m, wrist, Vector3.BACK)
		move[side + "Hand"] = Transform3D(Basis.IDENTITY, wrist - j.call("Hand"))
		move[side + "Finger0"] = move[side + "Hand"]
		move[side + "Thigh"] = BachHo._bone(j.call("Thigh"), j.call("Calf"), BachHo.HIP * m, BachHo.KNEE * m, Vector3.BACK)
		move[side + "Calf"] = BachHo._bone(j.call("Calf"), j.call("HorseLink"), BachHo.KNEE * m, hock, Vector3.BACK)
		for n in ["HorseLink", "Foot", "Toe0"]:
			move[side + n] = Transform3D(Basis.IDENTITY, hock - j.call("HorseLink"))
	var line: Array[Vector3] = []
	for n in ["Tail", "Tail1", "Tail2", "Tail3"]:
		line.append(_to(at["Bip01 " + n]))
	line.append(_to(Vector3(0, 17.5, -78.0)))
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nm: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var bo: PackedInt32Array = a[Mesh.ARRAY_BONES]
	var we: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	var wide := bo.size() / v.size()
	var uv2 := PackedVector2Array()
	var col := PackedColorArray()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	for i in v.size():
		var p := _to(v[i])
		var n := Vector3(-nm[i].x, nm[i].y, -nm[i].z)
		var sum := {}
		var q := Vector3.ZERO
		var nn := Vector3.ZERO
		var tail := 0.0
		for k in wide:
			var w := we[i * wide + k]
			if w <= 0.0:
				continue
			var name := names[bo[i * wide + k]]
			var x := Transform3D.IDENTITY
			var id := _own(name)
			if name.contains("Tail"):
				tail += w
			for part: String in LIMB:
				for side in ["L", "R"]:
					if name.contains("%s %s_" % [side, part]):
						x = move[side + part]
						id = BachHo.CHAN + (0 if side == "L" else 4) + LIMB[part]
			q += x * p * w
			nn += x.basis * n * w
			sum[id] = sum.get(id, 0.0) + w
		if tail > 0.0:
			var t := _along(p, line)
			var f: float = t[0] * 6.0
			var j := mini(int(f), 5)
			var c := BachHo._tail(j).lerp(BachHo._tail(j + 1), f - j)
			var turn := Basis(Quaternion((t[2] as Vector3).normalized(), (BachHo._tail(j + 1) - BachHo._tail(j)).normalized()))
			q = q.lerp(c + turn * (p - t[1]) * 1.12, tail)
			nn = nn.lerp(turn * n, tail)
			sum.erase(-1)
			sum[BachHo.DUOI + j] = sum.get(BachHo.DUOI + j, 0.0) + tail
		v[i] = q
		nm[i] = nn.normalized()
		var ids := sum.keys()
		ids.sort_custom(func(x: int, y: int) -> bool: return sum[x] > sum[y])
		var total := 0.0
		for k in mini(4, ids.size()):
			total += sum[ids[k]]
		for k in 4:
			bones.append(ids[k] if k < ids.size() else 0)
			weights.append(sum[ids[k]] / total if k < ids.size() else 0.0)
		uv2.append(Vector2(q.x, 0.0))
		var bald := uv[i].y > 0.93 and uv[i].x > 0.24 or uv[i].x < 0.23 and uv[i].x > 0.09 and uv[i].y > 0.17 and uv[i].y < 0.36
		col.append(Color(q.y / 2.4, (q.z + 2.0) / 5.0, 0.0, 0.08 if bald else 1.0))
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	# vuốt cong ở bốn bàn chân
	var h := BachHo.Khoi.new()
	for sx: float in [-1.0, 1.0]:
		for hind in 2:
			var b := BachHo.CHAN + (0 if sx < 0.0 else 4) + 8 * hind
			var o0 := (Vector3(BachHo.WRIST.x * sx, 0, -0.60) if hind == 0 else Vector3(BachHo.HOCK.x * sx, 0, 0.91))
			for i in 4:
				var x := o0.x + (i - 1.5) * 0.060
				var z := o0.z + absf(i - 1.5) * 0.035 + 0.045
				BachHo._talon(h, [Vector3(x, 0.055, z - 0.25), Vector3(x, 0.085, z - 0.32), Vector3(x, 0.070, z - 0.39), Vector3(x, 0.022, z - 0.435), Vector3(x, -0.03, z - 0.43)], [0.017, 0.022, 0.018, 0.011, 0.002], b + 3)
	var base := v.size()
	var hn := h._normals()
	for i in h.v.size():
		v.append(h.v[i])
		nm.append(hn[i])
		uv.append(Vector2.ZERO)
		uv2.append(Vector2(h.v[i].x, 0.0))
		col.append(Color(h.v[i].y / 2.4, (h.v[i].z + 2.0) / 5.0, 0.0, 0.0 if h.c[i].a < 0.02 else 0.04))
	bones.append_array(h.bo)
	weights.append_array(h.we)
	for i in h.ix:
		ix.append(i + base)
	var all := []
	all.resize(Mesh.ARRAY_MAX)
	all[Mesh.ARRAY_VERTEX] = v
	all[Mesh.ARRAY_NORMAL] = nm
	all[Mesh.ARRAY_COLOR] = col
	all[Mesh.ARRAY_TEX_UV] = uv
	all[Mesh.ARRAY_TEX_UV2] = uv2
	all[Mesh.ARRAY_BONES] = bones
	all[Mesh.ARRAY_WEIGHTS] = weights
	all[Mesh.ARRAY_INDEX] = ix
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
	print("ĐO hộp ", out.get_aabb(), " tam giác ", ix.size() / 3, " lưu ", ResourceSaver.save(out, "res://assets/linh_thu/ho.res", ResourceSaver.FLAG_COMPRESS))
	for n in ["Neck", "Head"]:
		print("ĐO ", n, " ", _to(at["Bip01 " + n]))
	print("ĐO hàm ", _to(at["Bone01"]), " mắt ", _to(Vector3(9.5, 101.3, 151.0)), " họng ", _to(Vector3(0, 84, 150)))
	quit()


## Xương thân, đầu, đuôi của mẫu ứng với xương nào của BachHo; -1 là đuôi, tính riêng.
static func _own(n: String) -> int:
	if n.contains("Tail"):
		return -1
	if n.contains("Pelvis") or n.contains("Spine_"):
		return BachHo.HONG
	if n.contains("Spine1"):
		return BachHo.LUNG
	if n.contains("Spine2") or n.contains("Clavicle"):
		return BachHo.NGUC
	if n.contains("Neck"):
		return BachHo.CO
	if n.contains("Bone01") or n.contains("Bone03") or n.contains("Bone04") or n.contains("Bone05"):
		return BachHo.HAM
	return BachHo.DAU


## Điểm gần nhất trên đường gấp khúc: [tỉ lệ 0..1, điểm, hướng].
static func _along(p: Vector3, line: Array[Vector3]) -> Array:
	var full := 0.0
	for i in line.size() - 1:
		full += line[i].distance_to(line[i + 1])
	var best := [0.0, line[0], line[1] - line[0]]
	var far := INF
	var run := 0.0
	for i in line.size() - 1:
		var d := line[i + 1] - line[i]
		var k := clampf((p - line[i]).dot(d) / d.length_squared(), 0.0, 1.0)
		var c := line[i] + d * k
		if c.distance_to(p) < far:
			far = c.distance_to(p)
			best = [(run + d.length() * k) / full, c, d]
		run += d.length()
	return best


## Da cam thành da trắng ngà; giữ vằn, lưỡi, răng, mũi hồng.
static func _skin(path: String) -> void:
	var im := Image.new()
	im.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	im.convert(Image.FORMAT_RGBA8)
	var w := im.get_width()
	var d := im.get_data()
	# độ sáng nhất quanh mỗi vùng: chỗ tối hơn hẳn xung quanh mới là vằn, cả vùng tối thì là lông khuất nắng
	const CELL := 32
	var n := w / CELL
	var peak := Image.create(n, n, false, Image.FORMAT_RF)
	for y in n:
		for x in n:
			var top := 0.0
			for j in range(y * CELL, (y + 1) * CELL, 2):
				for i in range(x * CELL, (x + 1) * CELL, 2):
					if d[(j * w + i) * 4 + 3] > 100:
						top = maxf(top, d[(j * w + i) * 4] / 255.0)
			peak.set_pixel(x, y, Color(maxf(top, 0.10), 0, 0))
	peak.resize(w, w, Image.INTERPOLATE_BILINEAR)
	var hi := peak.get_data().to_float32_array()
	for i in w * im.get_height():
		var r := d[i * 4] / 255.0
		var g := d[i * 4 + 1] / 255.0
		var b := d[i * 4 + 2] / 255.0
		var u := (i % w) / float(w)
		var t := (i / w) / float(im.get_height())
		if t > 0.93 and u > 0.24 or u > 0.09 and u < 0.23 and t > 0.17 and t < 0.36:
			continue
		var near := r / hi[i]
		var fur := smoothstep(0.20, 0.50, near)
		var tone := lerpf(0.70, 1.0, smoothstep(0.35, 0.95, near))
		var c := Vector3(0.085, 0.075, 0.075).lerp(Vector3(0.95, 0.94, 0.92) * tone, fur)
		var pink := smoothstep(0.10, 0.22, r - g) * smoothstep(0.07, 0.0, g - b)
		c = c.lerp(Vector3(r, g, b) * 1.1, pink)
		d[i * 4] = int(clampf(c.x, 0, 1) * 255)
		d[i * 4 + 1] = int(clampf(c.y, 0, 1) * 255)
		d[i * 4 + 2] = int(clampf(c.z, 0, 1) * 255)
	im = Image.create_from_data(w, im.get_height(), false, Image.FORMAT_RGBA8, d)
	im.save_png("res://assets/linh_thu/ho_da.png")
