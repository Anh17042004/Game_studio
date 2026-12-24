extends SceneTree
## Rút nhẹ đầu và hàm rồng cho cảnh cả đàn rồng cùng bay (Cửu Long Lạp Cung). Chạy một lần:
##   godot --headless --path . -s tools/rong_nhe.gd
## Da, sừng, miệng: gộp đỉnh theo ô lưới. Lông: giữ một phần ba số sợi và bỏ bớt đốt.

func _initialize() -> void:
	ThanhLong.warm()
	for k: Array in [["dau", 0.075, 3], ["ham", 0.070, 3]]:
		var m := thin(ThanhLong._g[k[0]], k[1], k[2])
		ResourceSaver.save(m, "res://assets/skill/rong_%s_nhe.res" % k[0], ResourceSaver.FLAG_COMPRESS)
		print(k[0], ": ", ThanhLong._g[k[0]].surface_get_array_index_len(0) / 3, " -> ", m.surface_get_array_index_len(0) / 3, " mặt")
	quit()


func thin(src: ArrayMesh, cell: float, keep: int) -> ArrayMesh:
	var a := src.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var uv2: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2] if a[Mesh.ARRAY_TEX_UV2] != null else PackedVector2Array()
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	# sợi lông là một cụm mặt liền nhau: tìm cụm rồi giữ một phần
	var up := PackedInt32Array()
	up.resize(v.size())
	for i in v.size():
		up[i] = i
	var find := func(i: int) -> int:
		while up[i] != i:
			up[i] = up[up[i]]
			i = up[i]
		return i
	var hair := func(i: int) -> bool: return c[i].a > 0.7 and c[i].a < 0.9
	for i in range(0, ix.size(), 3):
		if hair.call(ix[i]):
			var r: int = find.call(ix[i])
			up[find.call(ix[i + 1])] = r
			up[find.call(ix[i + 2])] = r
	var order := {}
	var map := {}
	var idx := {}
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var U := PackedVector2Array()
	var U2 := PackedVector2Array()
	var I := PackedInt32Array()
	var seen := {}
	var first := {}                            # đỉnh đầu của từng sợi: sợi gồm các vành năm đỉnh nối nhau
	for i in v.size():
		if hair.call(i):
			var r: int = find.call(i)
			if not first.has(r):
				first[r] = i
	for i in range(0, ix.size(), 3):
		var t: Array[int] = []
		var is_hair: bool = hair.call(ix[i])
		if is_hair:
			var r: int = find.call(ix[i])
			if not order.has(r):
				order[r] = order.size()
			if order[r] % keep != 0:
				continue
		for j in 3:
			var o := ix[i + j]
			var key: Variant
			if is_hair:
				var at: int = first[find.call(o)]
				var ring := (o - at) / 5
				key = at + ceili(ring / 3.0) * 3 * 5 + [0, 1, 1, 3, 3][(o - at) % 5]
				o = key
			else:
				var q := v[o] / (cell * (0.7 if c[o].a < 0.7 else 1.0))
				key = [Vector3i(q.round()), int(c[o].a * 5.0 + 0.5)]
			if not map.has(key):
				map[key] = V.size()
				V.append(v[o])
				N.append(n[o])
				C.append(c[o])
				U.append(uv[o] if not uv.is_empty() else Vector2.ZERO)
				U2.append(uv2[o] if not uv2.is_empty() else Vector2.ZERO)
			elif not is_hair:
				N[map[key]] += n[o]
			t.append(map[key])
		if t[0] == t[1] or t[1] == t[2] or t[0] == t[2]:
			continue
		var s := t.duplicate()
		s.sort()
		if seen.has(s):
			continue
		seen[s] = true
		I.append_array(PackedInt32Array(t))
	for i in N.size():
		N[i] = N[i].normalized()
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	b[Mesh.ARRAY_VERTEX] = V
	b[Mesh.ARRAY_NORMAL] = N
	b[Mesh.ARRAY_COLOR] = C
	b[Mesh.ARRAY_TEX_UV] = U
	b[Mesh.ARRAY_TEX_UV2] = U2
	b[Mesh.ARRAY_INDEX] = I
	var cls := {}
	for i in range(0, I.size(), 3):
		var kk := int(C[I[i]].a * 5.0 + 0.5)
		cls[kk] = cls.get(kk, 0) + 1
	print("sợi lông ", order.size(), " · mặt theo loại ", cls)
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
	return m
