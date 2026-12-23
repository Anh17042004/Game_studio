extends SceneTree
## Bước 3: đặt bộ xương khớp dáng trong tranh, chuyển trọng số từ thân mẫu, ghép động tác.
## -- thu_muc_tam ten_nhan_vat
const SC := 1.90          # đơn vị mô hình -> mét
const GROUND := 0.501
const ZC := 0.013
## vị trí khớp đo trên tranh (mét), bên trái; bên phải lấy đối xứng
const THEM := {"UAL2_Standard": ["Idle_FoldArms", "Sword_Heavy_Combo", "Slide", "Sword_Regular_Combo"], "UAL1_Standard": ["Sword_Attack", "Crouch_Idle", "Walk_Formal"]}
const J := {
	"upperarm": Vector3(0.180, 1.450, -0.055), "lowerarm": Vector3(0.342, 1.256, -0.005), "hand": Vector3(0.481, 1.085, 0.074),
	"thigh": Vector3(0.105, 0.971, -0.036), "calf": Vector3(0.135, 0.540, -0.030), "foot": Vector3(0.163, 0.086, -0.074),
}
var sk: Skeleton3D
var ga: Array[Transform3D] = []   # tư thế trong tranh
var rest0: Array[Transform3D] = []

func _raw(p: String) -> PackedByteArray: return FileAccess.get_file_as_bytes(p + ".bin")
func _v3(p: String) -> PackedVector3Array:
	var f := _raw(p).to_float32_array(); var o := PackedVector3Array(); o.resize(f.size() / 3)
	for i in o.size(): o[i] = Vector3(f[3 * i], f[3 * i + 1], f[3 * i + 2])
	return o

func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var d := a[0]; var who := a[1]
	var hero: Node3D = load("res://assets/hero/khung/bach_y.scn").instantiate()
	sk = hero.get_node("Armature/Skeleton3D")
	var src: Node3D = load("res://assets/char/Superhero_Male_FullBody.gltf").instantiate()
	var full: MeshInstance3D = src.find_child("SuperHero_Male", true, false)
	for c in sk.get_children():
		sk.remove_child(c); c.free()
	for i in sk.get_bone_count(): rest0.append(sk.get_bone_global_rest(i))
	_fit()
	# thân mẫu đặt theo dáng trong tranh
	var bp := PackedVector3Array(); var bb := []; var bw := []
	for s in full.mesh.get_surface_count():
		var ar := full.mesh.surface_get_arrays(s); var v: PackedVector3Array = ar[0]; var bo: PackedInt32Array = ar[Mesh.ARRAY_BONES]; var we: PackedFloat32Array = ar[Mesh.ARRAY_WEIGHTS]; var k := bo.size() / v.size()
		for i in v.size():
			var p := Vector3.ZERO; var w := {}
			for j in k:
				var x := we[i * k + j]
				if x <= 0.0: continue
				var n := full.skin.get_bind_name(bo[i * k + j]); var b := sk.find_bone(n) if n != &"" else full.skin.get_bind_bone(bo[i * k + j])
				p += (ga[b] * (rest0[b].affine_inverse() * v[i])) * x
				w[_simple(b)] = w.get(_simple(b), 0.0) + x
			bp.append(p); bb.append(w)
	var grid := {}
	for i in bp.size():
		var c := Vector3i((bp[i] / 0.05).floor())
		if not grid.has(c): grid[c] = PackedInt32Array()
		grid[c].append(i)
	var P := _v3(d + "/lo_p"); var N := _v3(d + "/lo_n"); var f := _raw(d + "/lo_uv").to_float32_array(); var I := _raw(d + "/lo_i").to_int32_array()
	var UV := PackedVector2Array(); for i in P.size(): UV.append(Vector2(f[2 * i], f[2 * i + 1]))
	var tb := _raw(d + "/out_tex"); var S := int(sqrt(tb.size() / 4)); var im := Image.create_from_data(S, S, false, Image.FORMAT_RGBA8, tb)
	# gộp đỉnh trùng vị trí để hai bên đường nối cử động như nhau
	var ids := {}; var id := PackedInt32Array(); var Q := PackedVector3Array(); var col := []
	for i in P.size():
		if not ids.has(P[i]):
			ids[P[i]] = Q.size(); Q.append(Vector3(P[i].x, P[i].y + GROUND, P[i].z - ZC) * SC); col.append(im.get_pixel(clampi(int(UV[i].x * S), 0, S - 1), clampi(int(UV[i].y * S), 0, S - 1)))
		id.append(ids[P[i]])
	var adj := []; adj.resize(Q.size())
	for i in Q.size(): adj[i] = {}
	for t in range(0, I.size(), 3):
		for e in 3:
			var x := id[I[t + e]]; var y := id[I[t + (e + 1) % 3]]
			adj[x][y] = true; adj[y][x] = true
	var W := []; var fly := PackedFloat32Array(); var hair := PackedByteArray(); var skn := PackedFloat32Array(); var hand := PackedByteArray()
	for i in Q.size():
		var p := Q[i]; var c: Color = col[i]; var L := (c.r + c.g + c.b) / 3.0
		var w := _near(p, bp, bb, grid); var fl := 0.0; var h := 0
		var tip := _h("hand", p)
		hand.append(1 if tip else 0)
		if tip: w = _fingers(p)
		if p.y > 1.63 or (p.y > 1.50 and absf(p.x) < 0.10 and p.z > -0.02 and L > 0.28 and c.r - c.b > 0.09): w = {"Head": 1.0}
		if p.y > 1.27 and p.y < 1.72 and absf(p.x) < 0.155 and L < 0.27 and absf(c.r - c.b) < 0.075 and (p.z < -0.06 or absf(p.x) > 0.055):
			h = 1; var t := smoothstep(1.62, 1.36, p.y); w = {"Head": 1.0 - t * 0.85, "spine_03": t * 0.85}; fl = smoothstep(1.55, 1.25, p.y) * 0.55 * (1.0 if p.z < 0.0 else 0.30)
		# vạt áo: tấm vải cách xa trục chân
		if p.y < 1.0 and not tip and absf(p.x) < 0.42 and not _arm(w):
			var side := 1.0 if p.x > 0 else -1.0
			var far := _leg(Vector3(absf(p.x), p.y, p.z)); var cl := smoothstep(0.075, 0.105, far)
			if p.y < 0.36: cl = 1.0 if (L > 0.32 and p.y > 0.21) else 0.0
			if cl > 0.0:
				var t := clampf((1.0 - p.y) / 0.76, 0.0, 1.0); var leg := 0.85 * smoothstep(0.0, 0.45, t); var left := smoothstep(-0.11, 0.11, p.x); var calf := 0.45 * smoothstep(0.60, 0.30, p.y)
				var o := {"pelvis": 1.0 - leg, "thigh_l": leg * left * (1.0 - calf), "thigh_r": leg * (1.0 - left) * (1.0 - calf), "calf_l": leg * left * calf, "calf_r": leg * (1.0 - left) * calf}
				w = _mix(w, o, cl); fl = cl * t * t * 0.9
		W.append(w); fly.append(fl); hair.append(h)
		skn.append(1.0 if L > 0.3 and c.r - c.b > 0.12 else 0.0)
	# làm mượt trọng số dọc theo bề mặt
	for r in 6:
		var n := []
		for i in Q.size():
			if hand[i] or Q[i].y > 1.66: n.append(W[i]); continue
			var o := {}; var k: float = 1.0 / adj[i].size()
			for j in adj[i]:
				for b in W[j]: o[b] = o.get(b, 0.0) + W[j][b] * k
			n.append(_mix(W[i], o, 0.55))
		W = n
		var g := fly.duplicate()
		for i in Q.size():
			var s := 0.0
			for j in adj[i]: s += fly[j]
			g[i] = lerpf(fly[i], s / adj[i].size(), 0.5)
		fly = g
	var B := PackedInt32Array(); var X := PackedFloat32Array(); var C := PackedColorArray(); var V := PackedVector3Array()
	for i in P.size():
		var q := id[i]; var l := []
		for b in W[q]: l.append([W[q][b], sk.find_bone(b)])
		l.sort_custom(func(x, y): return x[0] > y[0]); var s := 0.0
		for j in mini(4, l.size()): s += l[j][0]
		for j in 4:
			B.append(l[j][1] if j < l.size() else 0); X.append(l[j][0] / s if j < l.size() else 0.0)
		V.append(Q[q]); C.append(Color(fly[q], skn[q], fposmod(Q[q].x * 1.7 + Q[q].z * 2.3, 1.0)))
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[0] = V; arr[1] = N; arr[Mesh.ARRAY_TEX_UV] = UV; arr[Mesh.ARRAY_COLOR] = C; arr[Mesh.ARRAY_BONES] = B; arr[Mesh.ARRAY_WEIGHTS] = X; arr[Mesh.ARRAY_INDEX] = I
	var imp := ImporterMesh.new(); imp.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr); imp.generate_lods(60.0, 25.0, [])
	var mesh := imp.get_mesh()
	var skin := Skin.new()
	for i in sk.get_bone_count(): skin.add_bind(i, ga[i].affine_inverse())
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/nhan_vat.gdshader"); mat.set_shader_parameter("tex", load("res://assets/hero/%s_mau.png" % who))
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new(); mi.name = "Body"; mi.mesh = mesh; mi.skin = skin; sk.add_child(mi); mi.skeleton = NodePath("..")
	var lib: AnimationLibrary = (hero.get_node("Anim") as AnimationPlayer).get_animation_library("")
	for file: String in THEM:
		var g: Node = load("res://assets/anim/%s.glb" % file).instantiate(); var ap: AnimationPlayer = g.find_children("*", "AnimationPlayer")[0]
		for n: String in THEM[file]:
			if not lib.has_animation(n): lib.add_animation(n, ap.get_animation(n).duplicate())
		g.free()
	for n in hero.find_children("*", "", true, false): n.owner = hero
	var ps := PackedScene.new(); ps.pack(hero)
	print("LƯU ", who, " ", error_string(ResourceSaver.save(ps, "res://assets/hero/%s.scn" % who, ResourceSaver.FLAG_COMPRESS)), " đỉnh ", V.size(), " tam giác ", I.size() / 3, " bậc rút gọn ", imp.get_surface_lod_count(0), " tóc ", hair.count(1), " tay ", hand.count(1))
	hero.free(); src.free(); quit()

func _simple(b: int) -> String:
	var n := sk.get_bone_name(b)
	for k in ["index", "middle", "ring", "pinky", "thumb"]:
		if n.begins_with(k): return "hand_" + n.right(1) if not n.contains("leaf") else ("hand_l" if n.contains("_l") else "hand_r")
	return n

func _mix(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	var o := {}
	for k in a: o[k] = a[k] * (1.0 - t)
	for k in b: o[k] = o.get(k, 0.0) + b[k] * t
	return o

func _arm(w: Dictionary) -> bool:
	var s := 0.0
	for k in w: if k.contains("arm") or k.begins_with("hand"): s += w[k]
	return s > 0.5

## Bốn ngón cử động cùng nhau, ngón cái riêng, đủ để nắm chuôi kiếm.
func _fingers(p: Vector3) -> Dictionary:
	var s := "_l" if p.x > 0 else "_r"; var o := ga[sk.find_bone("hand" + s)].origin
	var k1 := ga[sk.find_bone("middle_01" + s)].origin; var f := (k1 - o).normalized(); var d := (p - o).dot(f)
	var L1 := (k1 - o).length(); var a := ga[sk.find_bone("thumb_01" + s)].origin; var b := ga[sk.find_bone("thumb_03" + s)].origin; var e := b + (b - a) * 0.5
	var th := p.distance_to(Geometry3D.get_closest_point_to_segment(p, a, e)); var idx := p.distance_to(Geometry3D.get_closest_point_to_segment(p, ga[sk.find_bone("index_01" + s)].origin, ga[sk.find_bone("index_03" + s)].origin))
	var pal := p.distance_to(Geometry3D.get_closest_point_to_segment(p, o, k1))
	if th < 0.026 and th < idx and th < pal:
		return {"thumb_01" + s: 0.5, "thumb_02" + s: 0.5}
	var x := smoothstep(L1 - 0.012, L1 + 0.012, d); var y := smoothstep(L1 + 0.028, L1 + 0.046, d)
	return {"hand" + s: 1.0 - x, "middle_01" + s: x * (1.0 - y), "middle_02" + s: x * y}

func _h(_n: String, p: Vector3) -> bool:
	return absf(p.x) > 0.44 and (Vector3(absf(p.x), p.y, p.z) - J["hand"]).dot((J["hand"] - J["lowerarm"]).normalized()) > 0.012

func _leg(p: Vector3) -> float:
	var a: Vector3 = J["thigh"]; var b: Vector3 = J["calf"]; var c: Vector3 = J["foot"]
	return minf(p.distance_to(Geometry3D.get_closest_point_to_segment(p, a, b)), p.distance_to(Geometry3D.get_closest_point_to_segment(p, b, c)))

func _near(p: Vector3, bp: PackedVector3Array, bb: Array, grid: Dictionary) -> Dictionary:
	var c := Vector3i((p / 0.05).floor()); var best := INF; var bi := 0
	for r in range(1, 6):
		for x in range(-r, r + 1): for y in range(-r, r + 1): for z in range(-r, r + 1):
			if r > 1 and maxi(absi(x), maxi(absi(y), absi(z))) < r: continue
			for i in grid.get(c + Vector3i(x, y, z), PackedInt32Array()):
				var e := bp[i].distance_squared_to(p)
				if e < best: best = e; bi = i
		if best < pow(r * 0.05, 2): break
	return bb[bi]

## Dời khớp về vị trí đo trên tranh, xoay tay chân cho khớp hướng.
func _fit() -> void:
	ga = rest0.duplicate()
	for sd: String in ["l", "r"]:
		var m := Vector3(1 if sd == "l" else -1, 1, 1)
		for ch: Array in [["upperarm", "lowerarm", "hand"], ["thigh", "calf", "foot"]]:
			for k in 3:
				var b := sk.find_bone(ch[k] + "_" + sd); var o: Vector3 = J[ch[k]] * m; var R := Basis()
				if k < 2:
					var n := sk.find_bone(ch[k + 1] + "_" + sd)
					R = Basis(Quaternion((rest0[n].origin - rest0[b].origin).normalized(), (J[ch[k + 1]] * m - o).normalized()))
				elif ch[2] == "hand":
					var e := sk.find_bone(ch[1] + "_" + sd); R = ga[e].basis * rest0[e].basis.inverse()
				else: R = Basis(Vector3.UP, 0.22 * m.x)
				var old := rest0[b]; ga[b] = Transform3D(R * old.basis, o)
				for c in sk.get_bone_count():
					if _under(c, b): ga[c] = ga[b] * old.affine_inverse() * rest0[c]
	for i in sk.get_bone_count():
		var p := sk.get_bone_parent(i); var r := sk.get_bone_rest(i)
		if p >= 0: r.origin = ga[p].affine_inverse() * ga[i].origin
		sk.set_bone_rest(i, r); sk.set_bone_pose_position(i, r.origin)

func _under(c: int, b: int) -> bool:
	var p := sk.get_bone_parent(c)
	while p >= 0:
		if p == b: return true
		p = sk.get_bone_parent(p)
	return false
