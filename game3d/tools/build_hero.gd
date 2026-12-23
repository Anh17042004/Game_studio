extends SceneTree
## May áo cổ trang lên nhân vật gốc, mỗi bộ trong OUTFITS lưu thành assets/hero/<tên>.scn
## Chạy: godot --headless --path game3d -s tools/build_hero.gd

const CHAR := "res://assets/char/"
const ANIMS := {
	"UAL1_Standard": ["Idle", "Walk", "Jog_Fwd", "Sprint", "Jump_Start", "Jump", "Jump_Land", "Roll", "Spell_Simple_Shoot", "Spell_Simple_Enter", "Spell_Simple_Idle", "Hit_Chest", "Death01", "Sword_Idle"],
	"UAL2_Standard": ["Sword_Regular_A", "Sword_Regular_B", "Sword_Regular_C", "Sword_Dash", "Hit_Knockback", "NinjaJump_Start", "NinjaJump_Idle", "NinjaJump_Land", "OverhandThrow"],
}
const SEG := 40
## skirt: [cao độ gấu, độ xòe, độ hở trên, hở dưới]; ribbons: [góc, gấu, bề rộng]
const OUTFITS := {
	"bach_y": {"face": {"chin-width-decr": 0.15, "head-oval": 0.15}, "tone": "fff6f0", "brow": "eyebrow012",
		"robe": "a3a6a5", "trim": "34343a", "under": "7d8088", "under_trim": "b9b7ae", "sash": "2b2728", "sash_trim": "8d8577", "legs": "2c2d33",
		"coat": [0.20, 0.38, 0.10, 0.75], "skirt": [0.30, 0.27, 0.35, 0.60], "sleeve": "gather", "cape": ["a9aaa8", 0.16, 0.44], "caps": true, "hair": "half", "ribbon": "8f97ad",
		"ribbons": [[0.34, 0.34, 0.045], [-0.42, 0.42, 0.040]], "jade": true, "sword": true, "stitch": 0.0, "ribbon_c": "6c7084"},
	"thanh_y": {"face": {"caucasian-male-young": 0.1, "chin-width-decr": -0.15, "chin-prominent-incr": 0.35, "eyebrows-trans-down": 0.3, "l-cheek-bones-incr": 0.3, "r-cheek-bones-incr": 0.3}, "tone": "f3e2d6", "brow": "eyebrow001",
		"robe": "33474f", "trim": "6f7f82", "under": "2a3545", "under_trim": "6f8794", "sash": "2c2220", "sash_trim": "6f623f", "legs": "2a323f",
		"coat": [0.52, 0.31, 0.45, 1.05], "skirt": [], "sleeve": "gather", "cape": ["39565a", 0.30, 0.40], "caps": false, "hair": "pony", "ribbon": "3f6f78",
		"ribbons": [[0.0, 0.40, 0.17], [0.40, 0.42, 0.035]], "jade": true, "sword": true, "stitch": 0.55, "ribbon_c": "2c414f"},
	"hac_y": {"face": {"chin-triangle": 0.25, "chin-width-decr": 0.2, "l-eye-corner2-up": 0.35, "r-eye-corner2-up": 0.35, "nose-scale-horiz-decr": 0.15, "mouth-angles-up": 0.2}, "tone": "fdf4f4", "brow": "eyebrow012",
		"robe": "17171b", "trim": "26222a", "under": "77787c", "under_trim": "8d8d8c", "sash": "561014", "sash_trim": "3a0a0d", "legs": "1d1d22",
		"coat": [0.13, 0.42, 0.55, 0.85], "skirt": [0.15, 0.29, 0.05, 0.12], "sleeve": "wide", "cape": [], "caps": false, "hair": "loose", "ribbon": "8a1219",
		"ribbons": [[0.22, 0.44, 0.050], [0.34, 0.32, 0.045]], "jade": false, "sword": false, "stitch": 1.0, "ribbon_c": "5a1015"},
}
var o := {}

var sk: Skeleton3D
var body: Array[Dictionary] = []      # đỉnh thân: p, bones, weights, arm
var prof := {}                         # bán kính cơ thể theo độ cao và góc
var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	for k: String in OUTFITS:
		o = OUTFITS[k]
		body.clear()
		prof.clear()
		_make(k)
	quit()


func _make(outfit: String) -> void:
	rng.seed = 7
	var hero := Node3D.new()
	hero.name = "Hero"
	var src: Node3D = load(CHAR + "Superhero_Male_FullBody.gltf").instantiate()
	var arm: Node3D = src.get_node("Armature")
	src.remove_child(arm)
	for n in arm.find_children("*", "", true, false) + [arm]:
		n.owner = null
	hero.add_child(arm)
	sk = arm.get_node("Skeleton3D")
	var full: MeshInstance3D = sk.get_node("SuperHero_Male")
	_collect(full)
	var legs := _take("Male_Peasant", "Male_Peasant_Legs")
	var feet := _take("Male_Peasant", "Male_Peasant_Feet")
	_collect(legs)
	_tint(legs, Color(o["legs"]) * 1.6)
	var lm: StandardMaterial3D = legs.mesh.surface_get_material(0)
	lm.albedo_texture = load("res://assets/env/tex/rough_linen_diffuse.jpg")
	lm.uv1_scale = Vector3(4, 4, 4)
	_tint(feet, Color(0.40, 0.36, 0.34))
	_profile()
	if outfit == "bach_y":
		_palm(full)
	var hand_c := _mean(full, load(CHAR + "Superhero_Male_FullBody.gltf"))
	_cut(full, ["hand", "index", "middle", "ring", "pinky", "thumb"])
	full.name = "Hands"
	for n: String in ["Eyes", "Eyebrows"]:
		sk.get_node(n).free()
	_face(full, hand_c)
	var robe := _cloth(Color(o["robe"]), Color(o["trim"]), "floral_jacquard", 5.0, 4.0, 0.0)
	var under := _cloth(Color(o["under"]), Color(o["under_trim"]), "rough_linen", 7.0, 1.6)
	var sash := _cloth(Color(o["sash"]), Color(o["sash_trim"]), "floral_jacquard", 6.0, 4.0)
	var leather := _cloth(Color("3a2a22"), Color("8a744a"), "brown_leather", 5.0, 5.0)
	leather.set_shader_parameter("rough", 0.6)
	leather.set_shader_parameter("weave_mix", 0.8)
	if o["skirt"]:
		var k: Array = o["skirt"]
		_add("Under", _skirt(0.99, k[0], k[1], k[2], k[3], 0.010), under)
	var c: Array = o["coat"]
	_add("Robe", _torso(), robe)
	_add("Coat", _skirt(1.00, c[0], c[1], c[2], c[3], 0.022), robe)
	_add("Sleeves", _sleeves(), robe)
	if o["cape"]:
		_add("Cape", _cape(o["cape"][1], o["cape"][2]), _cloth(Color(o["cape"][0]), Color(o["trim"]), "crepe_satin", 4.0, 1.8))
	if o["caps"]:
		_add("Caps", _caps(), robe)
	if o["sleeve"] == "gather":
		_add("Bracers", _bracers(), leather)
	if outfit == "hac_y":
		_add("Collar", _lapels(), robe)
		_add("InnerCollar", _collar(0.034, -0.004), under)
	else:
		_add("Collar", _collar(0.052, 0.0), sash if outfit == "bach_y" else robe)
	_add("Belt", _belt(), sash)
	_add("Ribbons", _ribbons(), _cloth(Color(o["ribbon_c"]), Color(o["sash_trim"]), "crepe_satin", 6.0, 1.8))
	if o["jade"]:
		_add("Belt2", _hip_belt(), leather)
	_add("Hair", _hair(), _hair_mat())
	_metal()

	var player := AnimationPlayer.new()
	player.name = "Anim"
	hero.add_child(player)
	var lib := AnimationLibrary.new()
	for file: String in ANIMS:
		var a: Node = load("res://assets/anim/%s.glb" % file).instantiate()
		var ap: AnimationPlayer = a.find_children("*", "AnimationPlayer")[0]
		for n: String in ANIMS[file]:
			if ap.has_animation(n):
				lib.add_animation(n, ap.get_animation(n).duplicate())
			else:
				printerr("Thiếu động tác ", n, " trong ", file, " ", ap.get_animation_list())
		a.free()
	player.add_animation_library("", lib)
	for n in hero.find_children("*", "", true, false):
		n.owner = hero
	var tris := 0
	for m: MeshInstance3D in hero.find_children("*", "MeshInstance3D"):
		for s in m.mesh.get_surface_count():
			var ar := m.mesh.surface_get_arrays(s)
			tris += ((ar[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if ar[Mesh.ARRAY_INDEX] != null else (ar[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	var ps := PackedScene.new()
	ps.pack(hero)
	print("LƯU ", outfit, " ", error_string(ResourceSaver.save(ps, "res://assets/hero/%s.scn" % outfit, ResourceSaver.FLAG_COMPRESS)), " | tam giác ", tris, " | động tác ", lib.get_animation_list().size())
	hero.free()
	src.free()


func _take(file: String, mesh_name: String) -> MeshInstance3D:
	var s: Node = load(CHAR + file + ".gltf").instantiate()
	var m: MeshInstance3D = s.find_child(mesh_name, true, false)
	m.get_parent().remove_child(m)
	m.owner = null
	sk.add_child(m)
	m.skeleton = NodePath("..")
	s.free()
	return m


func _tint(m: MeshInstance3D, c: Color) -> void:
	m.mesh = m.mesh.duplicate()
	var mat: StandardMaterial3D = m.mesh.surface_get_material(0).duplicate()
	mat.albedo_color = c
	m.mesh.surface_set_material(0, mat)


func _bind_bone(skin: Skin, i: int) -> int:
	var n := skin.get_bind_name(i)
	return sk.find_bone(n) if n != &"" else skin.get_bind_bone(i)


func _collect(m: MeshInstance3D) -> void:
	for s in m.mesh.get_surface_count():
		var a := m.mesh.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var b: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var k := b.size() / v.size()
		for i in v.size():
			var best := 0
			var bones := PackedInt32Array()
			var ws := PackedFloat32Array()
			for j in 4:
				bones.append(_bind_bone(m.skin, b[i * k + j]))
				ws.append(w[i * k + j])
				if w[i * k + j] > w[i * k + best]:
					best = j
			var bn := sk.get_bone_name(bones[best])
			var is_arm := bn.begins_with("upperarm") or bn.begins_with("lowerarm") or bn.begins_with("hand") or bn.contains("index") or bn.contains("middle") or bn.contains("ring") or bn.contains("pinky") or bn.contains("thumb")
			body.append({"p": v[i], "b": bones, "w": ws, "arm": is_arm, "head": bn == "Head"})


func _axis_z(y: float) -> float:
	return lerpf(-0.030, -0.012, clampf((y - 0.95) / 0.5, 0.0, 1.0))


## Bán kính cơ thể ở từng độ cao (bước 2 cm) và góc, làm mượt để vải không lồi lõm theo cơ.
func _profile() -> void:
	for yi in range(8, 80):
		var y := yi * 0.02
		var r := PackedFloat32Array()
		r.resize(SEG)
		for d in body:
			var p: Vector3 = d["p"]
			if d["arm"] or d["head"] or absf(p.y - y) > 0.022:
				continue
			var q := Vector2(p.x, p.z - _axis_z(y))
			var i := posmod(roundi(atan2(q.x, q.y) / TAU * SEG), SEG)
			r[i] = maxf(r[i], q.length())
		for pass_i in 6:
			var n := r.duplicate()
			for i in SEG:
				var l := r[posmod(i - 1, SEG)]
				var h := r[(i + 1) % SEG]
				n[i] = maxf(r[i], (l + h) * 0.5) if pass_i < 4 else (l + r[i] * 2.0 + h) * 0.25
			r = n
		prof[yi] = r


func _radius(a: float, y: float) -> float:
	var f := fposmod(a / TAU * SEG, float(SEG))
	var yf := clampf(y / 0.02, 8.0, 78.0)
	var i := int(f) % SEG
	var yi := int(yf)
	var lo := lerpf(prof[yi][i], prof[yi][(i + 1) % SEG], fposmod(f, 1.0))
	var hi := lerpf(prof[yi + 1][i], prof[yi + 1][(i + 1) % SEG], fposmod(f, 1.0))
	return lerpf(lo, hi, yf - yi)


func _at(a: float, y: float, r: float) -> Vector3:
	return Vector3(sin(a) * r, y, cos(a) * r + _axis_z(y))


func _nearest(p: Vector3, arms: bool) -> Array:
	if p.y > 1.47:
		var n := smoothstep(1.47, 1.55, p.y) * 0.6
		var cl := smoothstep(0.06, 0.16, absf(p.x)) * 0.5 * (1.0 - n)
		return _w([["neck_01", n], ["clavicle_l" if p.x > 0 else "clavicle_r", cl], ["spine_03", 1.0 - n - cl]])
	var best: Dictionary = body[0]
	var d := INF
	for v in body:
		if v["head"] or (v["arm"] and not arms):
			continue
		var q: Vector3 = v["p"]
		if absf(q.y - p.y) > 0.12 or absf(q.x - p.x) > 0.14:
			continue
		var e := q.distance_squared_to(p)
		if e < d:
			d = e
			best = v
	return [best["b"], best["w"]]


func _w(list: Array) -> Array:
	var b := PackedInt32Array([0, 0, 0, 0])
	var w := PackedFloat32Array([0, 0, 0, 0])
	var sum := 0.0
	for i in mini(list.size(), 4):
		b[i] = sk.find_bone(list[i][0])
		w[i] = maxf(list[i][1], 0.0)
		sum += w[i]
	for i in 4:
		w[i] /= sum
	return [b, w]


# ---------- lưới dạng tấm: mỗi ô là một đỉnh {p, uv, c, bw} ----------

func _grid(st: SurfaceTool, rows: Array, closed: bool, flip := false) -> void:
	for r in rows.size() - 1:
		var a: Array = rows[r]
		var b: Array = rows[r + 1]
		var n := a.size() if closed else a.size() - 1
		for i in n:
			var j := (i + 1) % a.size()
			for q: Dictionary in ([a[i], a[j], b[i], a[j], b[j], b[i]] if flip else [a[i], b[i], a[j], a[j], b[i], b[j]]):
				st.set_smooth_group(0)
				st.set_color(q["c"])
				st.set_uv(q["uv"])
				st.set_bones(q["bw"][0])
				st.set_weights(q["bw"][1])
				st.add_vertex(q["p"])


func _finish(st: SurfaceTool) -> ArrayMesh:
	st.generate_normals()
	st.generate_tangents()
	st.index()
	return st.commit()


func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _torso() -> ArrayMesh:
	var st := _begin()
	var rows := []
	var n := 24
	for r in n + 1:
		var y := lerpf(0.98, 1.550, r / float(n))
		var row := []
		for i in SEG + 1:
			var a := TAU * i / SEG
			var rad := lerpf(_radius(a, y) + 0.018, 0.070 + 0.008 * absf(sin(a)), smoothstep(1.465, 1.535, y))
			var fold := sin(a * 7.0 + y * 9.0) * 0.004 * smoothstep(1.3, 1.02, y)
			var p := _at(a, y, rad + fold)
			row.append({"p": p, "uv": Vector2(a * 0.16, y), "c": Color(0, 0, 0, 0.0 if (cos(a) > 0.0 and absf(p.x) < (0.082 if o["hair"] == "loose" else (y - 1.315) * 0.36)) else 1.0), "bw": _nearest(p, false)})
		rows.append(row)
	_grid(st, rows, false)
	return _finish(st)


## Tà áo. top/bottom: độ cao; flare: bán kính gấu; open: nửa góc hở phía trước ở cạp / ở gấu; out: độ dày lớp.
func _skirt(top: float, bottom: float, flare: float, open_top: float, open_bottom: float, out: float) -> ArrayMesh:
	var st := _begin()
	var rows := []
	var ts := [0.0, 0.05, 0.12, 0.2, 0.29, 0.38, 0.47, 0.56, 0.65, 0.74, 0.83, 0.90, 0.945, 0.945, 1.0]
	for r in ts.size():
		var t: float = ts[r]
		var y := lerpf(top, bottom, t)
		var open := lerpf(open_top, open_bottom, smoothstep(0.0, 1.0, t))
		var row := []
		var n := 60
		for i in n + 1:
			var u := i / float(n)
			var a := lerpf(open, TAU - open, u)
			var base := _radius(a, minf(y, top)) + out + 0.008
			var full := lerpf(_radius(a, top) + out, flare + 0.03 * absf(sin(a)), pow(t, 0.85))
			var fold := (sin(a * 11.0) * 0.016 + sin(a * 19.0 + 1.3) * 0.007) * smoothstep(0.05, 0.9, t)
			var rad := maxf(base, full + fold)
			var p := _at(a, y, rad)
			p.y -= 0.02 * t * sin(a * 11.0 + 0.6)
			var leg := 0.80 * smoothstep(0.02, 0.6, t)
			var left := smoothstep(-0.13, 0.13, p.x)
			var calf := 0.55 * smoothstep(0.62, 0.38, y)
			var bw := _w([["pelvis", 1.0 - leg], ["thigh_l", leg * left * (1.0 - calf)], ["thigh_r", leg * (1.0 - left) * (1.0 - calf)], ["calf_l" if left > 0.5 else "calf_r", leg * calf * maxf(left, 1.0 - left)]])
			var edge := (r >= 13) or ((i <= 1 or i >= n - 1) and open_bottom > 0.3)
			row.append({"p": p, "uv": Vector2(a * 0.30, y), "c": Color(t * t, 1.0 if edge else 0.0, u), "bw": bw})
		rows.append(row)
	# hàng trùng nhau ở 0,945 để viền gấu sắc nét
	var hem := [rows[13], rows[14]]
	rows.resize(13)
	_grid(st, rows, false, true)
	_grid(st, hem, false, true)
	return _finish(st)


func _sleeves() -> ArrayMesh:
	var st := _begin()
	for side: float in [1.0, -1.0]:
		var s := "l" if side > 0 else "r"
		var rows := []
		var xs := [0.11, 0.15, 0.20, 0.26, 0.31, 0.36, 0.41, 0.46, 0.51, 0.56, 0.61, 0.655, 0.675, 0.675, 0.70]
		for r in xs.size():
			var x: float = xs[r]
			var t := clampf((x - 0.2) / 0.5, 0.0, 1.0)
			var wide: bool = o["sleeve"] == "wide"
			var rad := lerpf(0.084, 0.072, smoothstep(0.13, 0.36, x)) + 0.085 * smoothstep(0.42, 0.70, x)
			if not wide:
				rad = lerpf(lerpf(0.084, 0.082, smoothstep(0.13, 0.40, x)), 0.043, smoothstep(0.46, 0.56, x))
			var row := []
			var n := 22
			for i in n + 1:
				var a := TAU * i / n
				var fold := sin(a * 5.0 + x * 20.0) * 0.006 * (0.3 + t)
				var off := Vector3(0, cos(a), sin(a)) * (rad + fold)
				off.y *= 1.0 + (1.7 if wide else 0.0) * smoothstep(0.5, 0.7, x) * (1.0 if cos(a) < 0.0 else 0.15)
				var c := Vector3(x * side, 1.452 - 0.01 * t, -0.068)
				if x < 0.2:
					c.y -= (0.2 - x) * 0.10
				var p := c + off
				var fore := smoothstep(0.40, 0.52, x)
				var bw := _w([["clavicle_" + s, smoothstep(0.24, 0.13, x)], ["upperarm_" + s, smoothstep(0.13, 0.24, x) * (1.0 - fore)], ["lowerarm_" + s, fore]])
				row.append({"p": p, "uv": Vector2(a * 0.11, x), "c": Color(0.55 * smoothstep(0.5, 0.7, x) if wide else 0.0, 1.0 if r >= 13 else 0.0, i / float(n)), "bw": bw})
			if side < 0:
				row.reverse()
			rows.append(row)
		var cuff := [rows[13], rows[14]]
		rows.resize(13)
		_grid(st, rows, false)
		_grid(st, cuff, false)
	return _finish(st)


## Điểm trên mặt trước thân áo tại (x, y).
func _front(x: float, y: float) -> Vector3:
	var lo := -PI / 2
	var hi := PI / 2
	for i in 24:
		var m := (lo + hi) / 2
		if sin(m) * (_radius(m, y) + 0.018) < x:
			lo = m
		else:
			hi = m
	return _at(lo, y, _radius(lo, y) + 0.018)


## Dải vải viền đi qua các điểm 3D.
func _band(st: SurfaceTool, path: Array, width: float, lift: float, steps: int, trim_edge: bool) -> void:
	var pts := PackedVector3Array()
	var nrm := PackedVector3Array()
	for i in steps + 1:
		var f := i / float(steps) * (path.size() - 1)
		var k := mini(int(f), path.size() - 2)
		var p: Vector3 = (path[k] as Vector3).cubic_interpolate(path[k + 1], path[maxi(k - 1, 0)], path[mini(k + 2, path.size() - 1)], f - k)
		var n := Vector3(p.x, 0.0, p.z - _axis_z(p.y)).normalized()
		n.y = 0.9 * smoothstep(1.40, 1.50, p.y)
		n = n.normalized()
		pts.append(p + n * lift)
		nrm.append(n)
	var rows := []
	for i in pts.size():
		var t := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var b := nrm[i].cross(t).normalized()
		var row := []
		for e: Array in [[-0.5, 0.0, 0.0], [-0.46, 0.006, 1.0], [-0.36, 0.007, 1.0], [-0.36, 0.007, 0.0], [0.36, 0.007, 0.0], [0.36, 0.007, 1.0], [0.46, 0.006, 1.0], [0.5, 0.0, 0.0]]:
			var p: Vector3 = pts[i] + b * width * e[0] + nrm[i] * e[1]
			row.append({"p": p, "uv": Vector2(e[0] * width, i / float(steps)), "c": Color(0, e[2] if trim_edge else 0.0, 0), "bw": _nearest(p, false)})
		rows.append(row)
	_grid(st, rows, false, true)


func _collar(width: float, sink: float) -> ArrayMesh:
	var st := _begin()
	for side: float in [-1.0, 1.0]:
		var path := [Vector3(0, 1.553, -0.118), Vector3(0.066 * side, 1.548, -0.088), Vector3(0.090 * side, 1.532, -0.030), Vector3(0.080 * side, 1.490, 0.040)]
		for q: Array in ([[0.055, 1.425], [0.025, 1.355], [-0.005, 1.29]] if side < 0 else [[0.055, 1.425], [0.025, 1.355], [-0.015, 1.27], [-0.060, 1.17], [-0.105, 1.04]]):
			path.append(_front(q[0] * side, q[1]))
		_band(st, path, width, (0.004 if side < 0 else 0.010) + sink, 34, true)
	return _finish(st)


func _belt() -> ArrayMesh:
	var st := _begin()
	var rows := []
	for e: Array in [[0.955, 0.030, 1], [0.970, 0.040, 1], [0.970, 0.040, 0], [1.040, 0.036, 0], [1.040, 0.036, 1], [1.055, 0.026, 1]]:
		var row := []
		for i in SEG + 1:
			var a := TAU * i / SEG
			var p := _at(a, e[0], _radius(a, e[0]) + 0.018 + e[1] * 0.72)
			row.append({"p": p, "uv": Vector2(a * 0.16, e[0]), "c": Color(0, e[2], 0), "bw": _w([["pelvis", 0.6], ["spine_01", 0.4]])})
		rows.append(row)
	_grid(st, rows, false)
	return _finish(st)


func _ribbons() -> ArrayMesh:
	var st := _begin()
	# dải buộc tóc bay sau lưng
	for k: Array in [[0.028, 0.62], [-0.028, 0.54]]:
		var strip := []
		for q in 15:
			var t := q / 14.0
			var y := lerpf(1.835, 1.835 - k[1], t)
			var z := -0.085 - 0.135 * sin(minf(t * 2.2, 1.0) * PI * 0.5) - 0.02 * sin(t * 9.0)
			var row := []
			for i in 3:
				var x: float = k[0] * (1.0 + 1.6 * t) + (i / 2.0 - 0.5) * 0.022
				var nb := smoothstep(1.62, 1.40, y)
				row.append({"p": Vector3(x, y, z), "uv": Vector2(x, y), "c": Color(t * 0.9, 0.0, 0.5 + k[0] * 6.0), "bw": _w([["Head", 1.0 - nb], ["spine_03", nb]])})
			strip.append(row)
		_grid(st, strip, false)
	# dải lụa rủ trước bụng
	for k: Array in o["ribbons"]:
		var strip := []
		for r in 15:
			var t := r / 14.0
			var y := lerpf(0.99, k[1], t)
			var row := []
			var rad := lerpf(_radius(k[0], 0.99) + 0.054, 0.30, pow(t, 0.8))
			for i in 5:
				var x: float = (i / 4.0 - 0.5) * k[2] * (1.0 + 0.35 * t)
				var a: float = k[0] + x / 0.2
				var p := _at(a, y, rad) + Vector3(0, 0, 0.006 * sin(i * 2.0 + t * 7.0))
				var leg := 0.55 * t
				var side := smoothstep(-0.12, 0.12, p.x)
				row.append({"p": p, "uv": Vector2(x, y), "c": Color(t * t, 1.0 if r >= 13 or ((i == 0 or i == 4) and k[2] > 0.1) else 0.0, 0.3 + k[0]), "bw": _w([["pelvis", 1.0 - leg], ["thigh_l", leg * side], ["thigh_r", leg * (1.0 - side)]])})
			strip.append(row)
		_grid(st, strip, false, true)
	return _finish(st)


## Đai da mảnh vắt chéo hông.
func _hip_belt() -> ArrayMesh:
	var st := _begin()
	for k: Array in [[0.925, 0.030, 0.4], [0.915, 0.036, 3.4]]:
		var rows := []
		for e: Array in [[-0.012, 0.0, 1], [-0.009, 0.007, 1], [-0.009, 0.007, 0], [0.009, 0.007, 0], [0.009, 0.007, 1], [0.012, 0.0, 1]]:
			var row := []
			for i in SEG + 1:
				var a := TAU * i / SEG
				var y: float = k[0] + k[1] * sin(a + k[2])
				var rad: float = _radius(a, y) + 0.066 + 0.10 * maxf(0.99 - y, 0.0) + e[1]
				row.append({"p": _at(a, y + e[0], rad), "uv": Vector2(a * 0.16, e[0]), "c": Color(0, e[2], 0), "bw": _w([["pelvis", 1.0]])})
			rows.append(row)
		_grid(st, rows, false)
	return _finish(st)


## Áo choàng sau lưng, từ hai vai xuống.
func _cape(bottom: float, flare: float) -> ArrayMesh:
	var st := _begin()
	var rows := []
	for r in 19:
		var t := r / 18.0
		var y := lerpf(1.515, bottom, t)
		var row := []
		for i in 33:
			var u := i / 32.0
			var a := lerpf(PI * 0.56, PI * 1.44, u)
			var top := minf(_radius(a, minf(y, 1.46)) + 0.045, 0.24)
			var rad := maxf(lerpf(0.15, top, smoothstep(0.0, 0.10, t)), lerpf(0.20, flare, pow(t, 0.9)))
			rad += (sin(a * 9.0) * 0.022 + sin(a * 15.0 + 1.0) * 0.008) * smoothstep(0.08, 0.9, t)
			var p := _at(a, y, rad)
			var leg := 0.45 * smoothstep(0.45, 0.95, t)
			var low := smoothstep(0.15, 0.55, t)
			var left := smoothstep(-0.15, 0.15, p.x)
			row.append({"p": p, "uv": Vector2(a * 0.3, y), "c": Color(t * t * 1.1, 1.0 if r >= 18 or i == 0 or i == 32 else 0.0, u), "bw": _w([["spine_03", 1.0 - low], ["pelvis", low * (1.0 - leg)], ["thigh_l", low * leg * left], ["thigh_r", low * leg * (1.0 - left)]])})
		rows.append(row)
	_grid(st, rows, false, true)
	return _finish(st)


## Vạt choàng phủ hai vai.
func _caps() -> ArrayMesh:
	var st := _begin()
	for side: float in [1.0, -1.0]:
		var n := "l" if side > 0 else "r"
		var rows := []
		for r in 9:
			var t := r / 8.0
			var x := lerpf(0.075, 0.375, t)
			var row := []
			for i in 19:
				var a := lerpf(-2.35, 2.35, i / 18.0)
				var rad := 0.100 + 0.030 * t + 0.005 * sin(a * 5.0)
				var c := Vector3(x * side, 1.452 - 0.006, -0.066)
				if x < 0.2:
					c.y -= (0.2 - x) * 0.05
				var off := Vector3(0, cos(a) * (0.92 if cos(a) > 0.0 else 1.5), sin(a)) * rad
				var bw := _w([["clavicle_" + n, smoothstep(0.26, 0.12, x)], ["upperarm_" + n, smoothstep(0.12, 0.26, x)]])
				row.append({"p": c + off, "uv": Vector2(a * 0.12, x), "c": Color(0.10 * t, 1.0 if r == 8 or i == 0 or i == 18 else 0.0, 0.2), "bw": bw})
			if side < 0:
				row.reverse()
			rows.append(row)
		_grid(st, rows, false)
	return _finish(st)


## Giáp tay bằng da có nẹp kim loại.
func _bracers() -> ArrayMesh:
	var st := _begin()
	for side: float in [1.0, -1.0]:
		var n := "l" if side > 0 else "r"
		var rows := []
		for e: Array in [[0.515, 0.053, 1], [0.520, 0.062, 1], [0.535, 0.062, 1], [0.535, 0.058, 0], [0.590, 0.055, 0], [0.590, 0.059, 1], [0.602, 0.059, 1], [0.602, 0.054, 0], [0.662, 0.050, 0], [0.662, 0.055, 1], [0.678, 0.056, 1], [0.682, 0.047, 1]]:
			var row := []
			for i in 17:
				var a := TAU * i / 16.0
				row.append({"p": Vector3(e[0] * side, 1.449, -0.068) + Vector3(0, cos(a), sin(a)) * e[1], "uv": Vector2(a * 0.05, e[0]), "c": Color(0, e[2], 0), "bw": _w([["lowerarm_" + n, 1.0]])})
			if side < 0:
				row.reverse()
			rows.append(row)
		_grid(st, rows, false)
	return _finish(st)


## Cổ cao và hai ve áo mở song song (hắc y).
func _lapels() -> ArrayMesh:
	var st := _begin()
	for side: float in [-1.0, 1.0]:
		var path := [Vector3(0.05 * side, 1.553, -0.110), Vector3(0.088 * side, 1.548, -0.050), Vector3(0.098 * side, 1.515, 0.030)]
		for y: float in [1.44, 1.36, 1.26, 1.15, 1.04]:
			path.append(_front(0.088 * side, y))
		_band(st, path, 0.062, 0.012, 34, true)
	var rows := []
	for r in 5:
		var t := r / 4.0
		var row := []
		for i in 25:
			var a := lerpf(0.75, TAU - 0.75, i / 24.0)
			var rad := 0.092 + 0.040 * t * t + 0.012 * absf(sin(a))
			row.append({"p": Vector3(sin(a) * rad, lerpf(1.515, 1.615 - 0.03 * absf(sin(a)) - 0.02 * maxf(cos(a), 0.0), t), cos(a) * rad - 0.030), "uv": Vector2(a * 0.12, t * 0.1), "c": Color(0, 1.0 if r == 4 or i == 0 or i == 24 else 0.0, 0), "bw": _w([["spine_03", 0.7], ["neck_01", 0.3]])})
		rows.append(row)
	_grid(st, rows, false)
	return _finish(st)


# ---------- mặt và tóc ----------

var head_c := Vector3(0, 1.712, -0.008)
var bun := Vector3(0, 1.842, -0.062)
var scalp_t := PackedFloat32Array()      # bán kính đầu theo hướng: 36 góc x 19 cao độ


func _face(hands: MeshInstance3D, hand_c: Color) -> void:
	var f := FaceTool.new()
	f.shape(o["face"], Vector3(0, 1.692, 0.074), Vector3(0.0985, 0.0935, 0.1))
	var rect := f.uv_rect(1.57).grow(0.004)
	var out := "res://assets/hero/mat/face.jpg"
	var im := Image.load_from_file(FaceTool.SRC + "young_lightskinned_male_diffuse3.png")
	im = im.get_region(Rect2i(rect.position * 2048.0, rect.size * 2048.0))
	im.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
	if not FileAccess.file_exists(out):
		im.save_jpg(out, 0.93)
		print("Cần nhập lại tài nguyên rồi chạy lần nữa")
	var res := f.skin(sk, 1.485, rect)
	var pts: PackedVector3Array = res[1]
	for i in range(body.size() - 1, -1, -1):
		if body[i]["head"]:
			body.remove_at(i)
	_scalp_table(pts)
	var tone := Color(o["tone"])
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/skin.gdshader")
	m.set_shader_parameter("skin", load(out))
	m.set_shader_parameter("tone", tone)
	_add("Face", _paint(res[0]), m)
	var c := im.get_pixel(512, 420)
	var k := im.duplicate() as Image
	k.resize(1, 1, Image.INTERPOLATE_BILINEAR)
	c = k.get_pixel(0, 0) * tone * 1.10
	var hm: StandardMaterial3D = hands.mesh.surface_get_material(0).duplicate()
	hm.albedo_color = Color(c.r / hand_c.r, c.g / hand_c.g, c.b / hand_c.b)
	hm.roughness = 0.65
	hm.metallic_specular = 0.3
	hands.mesh.surface_set_material(0, hm)
	var eye := StandardMaterial3D.new()
	eye.albedo_texture = load("res://assets/hero/mat/eye.png")
	eye.albedo_color = Color(0.80, 0.80, 0.82)
	eye.roughness = 0.12
	_add("EyeBalls", f.fit("eye", sk), eye)
	for q: Array in [[o["brow"], Color(0.10, 0.08, 0.08), 0.0006], ["eyelashes04", Color(0.10, 0.08, 0.08, 0.55), 0.0]]:
		var b := StandardMaterial3D.new()
		b.albedo_texture = load("res://assets/hero/mat/%s.png" % q[0])
		b.albedo_color = q[1]
		b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		b.cull_mode = BaseMaterial3D.CULL_DISABLED
		b.roughness = 1.0
		b.metallic_specular = 0.0
		_add("Brow" if q[0] == o["brow"] else "Lash", f.fit(q[0], sk, q[2]), b)


## Màu da trung bình của bàn tay gốc, để chỉnh cho khớp với mặt.
func _mean(m: MeshInstance3D, _s: Resource) -> Color:
	var a := m.mesh.surface_get_arrays(0)
	var im: Image = (m.mesh.surface_get_material(0) as StandardMaterial3D).albedo_texture.get_image()
	if im.is_compressed():
		im.decompress()
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c := Vector3.ZERO
	var n := 0
	for i in v.size():
		if absf(v[i].x) > 0.72:
			var q := im.get_pixel(clampi(int(uv[i].x * im.get_width()), 0, im.get_width() - 1), clampi(int(uv[i].y * im.get_height()), 0, im.get_height() - 1))
			c += Vector3(q.r, q.g, q.b)
			n += 1
	c /= maxi(n, 1)
	return Color(c.x, c.y, c.z)


func _dir(a: float, el: float) -> Vector3:
	return Vector3(sin(a) * cos(el), sin(el), cos(a) * cos(el))


func _scalp_table(pts: PackedVector3Array) -> void:
	scalp_t.resize(36 * 19)
	scalp_t.fill(0.0)
	for q in pts:
		var d := q - head_c
		var l := d.length()
		if absf(d.x) > 0.079 and d.y < 0.03 and d.y > -0.05:
			l = minf(l, 0.084)      # bỏ vành tai
		var el := asin(clampf(d.y / d.length(), -1, 1))
		var a := atan2(d.x, d.z)
		var ei := roundi((el / PI + 0.5) * 18)
		var ai := posmod(roundi(a / TAU * 36), 36)
		for e in range(maxi(ei - 1, 0), mini(ei + 1, 18) + 1):
			for k in range(-1, 2):
				var id: int = e * 36 + posmod(ai + k, 36)
				scalp_t[id] = maxf(scalp_t[id], l)
	for i in 36:
		for e in [17, 18]:
			scalp_t[e * 36 + i] = maxf(scalp_t[e * 36 + i], scalp_t[16 * 36 + i] * 0.99)


func _scalp(d: Vector3) -> float:
	var ef := (asin(clampf(d.y, -1, 1)) / PI + 0.5) * 18.0
	var af := fposmod(atan2(d.x, d.z) / TAU * 36.0, 36.0)
	var e := mini(int(ef), 17)
	var a := int(af) % 36
	var b := (a + 1) % 36
	var u := af - floorf(af)
	return lerpf(lerpf(scalp_t[e * 36 + a], scalp_t[e * 36 + b], u), lerpf(scalp_t[e * 36 + 36 + a], scalp_t[e * 36 + 36 + b], u), ef - e)


## Đường chân tóc: cao độ thấp nhất có tóc ở từng góc quanh đầu.
func _hairline(a: float) -> float:
	var b := absf(wrapf(a, -PI, PI))
	if b < 0.55:
		return lerpf(0.66, 0.74, smoothstep(0.0, 0.5, b))
	if b < 1.30:
		return lerpf(0.74, 0.08, smoothstep(0.55, 1.30, b))
	if b < 1.62:
		return lerpf(0.08, 0.30, smoothstep(1.35, 1.60, b))
	return lerpf(0.30, -0.62, smoothstep(1.66, 2.15, b))


## Tô chân tóc lên da đầu (ghi vào màu đỉnh).
func _paint(m: ArrayMesh) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c := PackedColorArray()
	for q in v:
		var d := (q - head_c).normalized()
		c.append(Color(smoothstep(-0.05, 0.10, asin(d.y) - _hairline(atan2(d.x, d.z))) if q.y > 1.60 else 0.0, 0, 0))
	a[Mesh.ARRAY_COLOR] = c
	var n := ArrayMesh.new()
	n.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return n


## Một lọn tóc ôm theo đường cho trước, mặt ngoài hơi vồng.
func _lock(st: SurfaceTool, pts: PackedVector3Array, w0: float, w1: float, loose_from: float, center: Vector3, taper := 0.0) -> void:
	var rows := []
	var ph := rng.randf()
	for k in pts.size():
		var t := k / float(pts.size() - 1)
		var tan := (pts[mini(k + 1, pts.size() - 1)] - pts[maxi(k - 1, 0)]).normalized()
		var out := pts[k] - center
		if pts[k].y < center.y:
			out.y = 0.0
		out = out.normalized()
		var side := out.cross(tan).normalized()
		var w := lerpf(w0, w1, t) * (1.0 - smoothstep(0.65, 1.0, t) * taper)
		var free := smoothstep(loose_from, 1.0, t)
		var row := []
		for j in 5:
			var x := j / 4.0 - 0.5
			var p := pts[k] + side * x * w + out * 0.16 * w * (1.0 - 4.0 * x * x)
			var nb := smoothstep(1.58, 1.38, p.y)
			row.append({"p": p, "uv": Vector2(x + 0.5, t), "c": Color(free * free, taper, ph), "bw": _w([["Head", 1.0 - nb], ["spine_03", nb]])})
		rows.append(row)
	_grid(st, rows, false, true)


func _hair() -> ArrayMesh:
	var st := _begin()
	var style: String = o["hair"]
	var tie := bun - Vector3(0, 0.016, 0)
	if style == "loose":
		tie = head_c + _dir(PI, 0.62) * (_scalp(_dir(PI, 0.62)) + 0.012)
	elif style == "pony":
		tie = head_c + _dir(PI, 1.02) * (_scalp(_dir(PI, 1.02)) + 0.016)
	# lớp chải ngược từ chân tóc lên nút buộc
	for layer in 2:
		var n := 44
		for q in n:
			var a := TAU * (q + 0.5 * layer) / n + rng.randf_range(-0.03, 0.03)
			var b := absf(wrapf(a, -PI, PI))
			if style != "pony" and b > 1.95:
				continue
			var d0 := _dir(a, _hairline(a) - 0.03 + 0.10 * layer + rng.randf_range(-0.02, 0.03))
			var d1 := (tie - head_c).normalized()
			var end := (tie - head_c).length()
			var pts := PackedVector3Array()
			for k in 9:
				var t := k / 8.0
				var d := d0.slerp(d1, t)
				var up := 0.003 + (0.013 if b < 1.2 else 0.007) * sin(minf(t * 1.5, 1.0) * PI * 0.62) + 0.003 * layer
				pts.append(head_c + d * lerpf(_scalp(d) + up, end, smoothstep(0.80, 1.0, t)))
			_lock(st, pts, 0.021, 0.017, 2.0, head_c)
	if style == "pony":
		for q in 30:
			var sp := rng.randf_range(-1.0, 1.0)
			var dp := rng.randf_range(0.0, 1.0)
			var length := rng.randf_range(0.46, 0.68)
			var pts := PackedVector3Array()
			for k in 14:
				var t := k / 13.0
				var arc := sin(minf(t * 2.6, 1.0) * PI * 0.5)
				pts.append(tie + Vector3(sp * (0.010 + 0.070 * t), 0.030 * sin(minf(t * 4.0, 1.0) * PI) - length * pow(t, 1.35), -0.012 - (0.085 + 0.045 * dp) * arc - 0.03 * t))
			_lock(st, pts, 0.026, 0.036, 0.12, tie + Vector3(0, -0.2, 0.02), 0.7)
		_temple(st, 2, 0.20)
		return _finish(st)
	# tóc sau gáy đổ xuống lưng
	for layer in 3:
		var n := 19
		for q in n:
			var u := q / float(n - 1)
			var a := lerpf(PI * 0.57, PI * 1.43, u) + rng.randf_range(-0.05, 0.05)
			var length := lerpf(0.50, 0.68, 1.0 - absf(u - 0.5) * 1.6) - layer * 0.05 + rng.randf_range(-0.06, 0.04) + (0.08 if style == "loose" else 0.0)
			var pts := PackedVector3Array()
			var e0 := lerpf(0.95, 0.40, layer / 2.0)
			for k in 7:
				var d := _dir(a, lerpf(e0, -0.45, k / 6.0))
				pts.append(head_c + d * (_scalp(d) + 0.016 - layer * 0.004))
			var last := pts[6]
			for k in range(1, 12):
				var t := k / 11.0
				var y := last.y - length * t
				var a2 := lerpf(a, PI, 0.60 * smoothstep(0.0, 0.5, t))
				var back := _radius(a2, clampf(y, 1.0, 1.50)) + 0.036 - layer * 0.005
				if o["cape"]:
					back += 0.030
				var from := Vector2(last.x, last.z - _axis_z(y)).length()
				var p := _at(a2, y, lerpf(from, minf(back, 0.21), smoothstep(0.05, 0.40, t)))
				p.x += 0.006 * sin(t * 9.0 + a * 5.0)
				pts.append(p)
			_lock(st, pts, 0.026, rng.randf_range(0.034, 0.050), 0.45, Vector3(0, 1.62, 0.02), 0.65)
	_temple(st, 4, 0.0)
	if style == "half":
		var rows := []
		for r in 11:
			var el := lerpf(-1.5, 1.5, r / 10.0)
			var row := []
			for i in 19:
				var a := TAU * i / 18.0
				var k := 1.0 + 0.05 * sin(a * 4.0 + el * 3.5)
				row.append({"p": bun + Vector3(sin(a) * cos(el) * 0.034 * k, sin(el) * 0.036 + 0.012, cos(a) * cos(el) * 0.034 * k), "uv": Vector2(i / 9.0 + el * 0.35, 0.3), "c": Color(0, 0, 0.4), "bw": _w([["Head", 1.0]])})
			rows.append(row)
		_grid(st, rows, false)
	return _finish(st)


## Lọn mai rủ hai bên mặt.
func _temple(st: SurfaceTool, n: int, short: float) -> void:
	for side: float in [1.0, -1.0]:
		for q in n:
			var a := (1.02 + q * 0.09) * side
			var pts := PackedVector3Array()
			for e in 4:
				var d := _dir(a + 0.05 * e * side, lerpf(_hairline(a) + 0.12, -0.12, e / 3.0))
				pts.append(head_c + d * (_scalp(d) + 0.007 + 0.002 * e))
			var last := pts[3]
			var steps := 9
			for k in range(1, steps + 1):
				var t := k / float(steps)
				var y := last.y - (0.40 - short - q * 0.035) * t
				var x := lerpf(last.x, (0.088 + 0.012 * q) * side, t)
				var p := Vector3(x, y, last.z - 0.004 * k)
				if y < 1.52:
					p.z = lerpf(p.z, _front(x, y).z + 0.030, smoothstep(1.56, 1.44, y))
				p.x += 0.005 * sin(t * 7.0 + q) * side
				pts.append(p)
			_lock(st, pts, 0.012, 0.017, 0.35, Vector3(0, 1.62, -0.03), 0.85)


func _hair_mat() -> ShaderMaterial:
	var h := ShaderMaterial.new()
	h.shader = load("res://shaders/hair.gdshader")
	return h


func _cloth(tint: Color, trim: Color, tex: String, tile: float, gain: float, stitch := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/cloth.gdshader")
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("trim", trim)
	m.set_shader_parameter("weave", load("res://assets/env/tex/%s_diffuse.jpg" % tex))
	m.set_shader_parameter("weave_n", load("res://assets/env/tex/%s_nor_gl.jpg" % tex))
	m.set_shader_parameter("tile", tile)
	m.set_shader_parameter("weave_gain", gain)
	m.set_shader_parameter("stitch", stitch)
	return m


func _add(n: String, mesh: ArrayMesh, mat: Material) -> void:
	var m := MeshInstance3D.new()
	m.name = n
	mesh.surface_set_material(0, mat)
	m.mesh = mesh
	sk.add_child(m)
	m.skeleton = NodePath("..")
	m.skin = sk.create_skin_from_rest_transforms()


## Kim quan, trâm cài và khóa đai: gắn thẳng vào xương.
func _metal() -> void:
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("b08a45")
	gold.metallic = 0.85
	gold.roughness = 0.38
	var jade := StandardMaterial3D.new()
	jade.albedo_color = Color("5f9f86")
	jade.roughness = 0.25
	var ring := CylinderMesh.new()
	ring.top_radius = 0.034
	ring.bottom_radius = 0.041
	ring.height = 0.030
	ring.radial_segments = 14
	ring.rings = 1
	var pin := CylinderMesh.new()
	pin.top_radius = 0.003
	pin.bottom_radius = 0.0045
	pin.height = 0.17
	pin.radial_segments = 6
	pin.rings = 1
	var disc := CylinderMesh.new()
	disc.top_radius = 0.030
	disc.bottom_radius = 0.034
	disc.height = 0.014
	disc.radial_segments = 16
	disc.rings = 1
	if o["hair"] != "loose":
		_attach("Head", ring, gold, Transform3D(Basis(), bun - Vector3(0, 0.026, 0)))
	if o["hair"] == "half":
		_attach("Head", pin, gold, Transform3D(Basis(Vector3.FORWARD, PI / 2), bun - Vector3(0, 0.014, 0)))
	if o["jade"]:
		var tor := TorusMesh.new()
		tor.inner_radius = 0.013
		tor.outer_radius = 0.029
		tor.rings = 18
		tor.ring_segments = 8
		_attach("pelvis", disc, gold, Transform3D(Basis(Vector3.RIGHT, PI / 2), _at(0, 1.005, _radius(0, 1.005) + 0.052)))
		for k: Array in [[0.0, 1.005, 0.060], [0.34, 0.955, 0.082], [-0.42, 0.900, 0.092]]:
			_attach("pelvis", tor, jade, Transform3D(Basis(Vector3.UP, k[0]) * Basis(Vector3.RIGHT, PI / 2), _at(k[0], k[1], _radius(k[0], k[1]) + k[2])))
	if o["sword"]:
		_sword(gold)


func _attach(bone: String, mesh: PrimitiveMesh, mat: Material, at: Transform3D) -> void:
	var b := BoneAttachment3D.new()
	b.name = "Gan_%s_%d" % [bone, sk.get_child_count()]
	sk.add_child(b)
	b.bone_name = bone
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.transform = sk.get_bone_global_rest(sk.find_bone(bone)).affine_inverse() * at
	b.add_child(m)


## Chỉ giữ phần da còn lộ ra (đầu, cổ, bàn tay) để nhẹ máy và da không xuyên áo.
func _cut(m: MeshInstance3D, keep: Array) -> void:
	var a := m.mesh.surface_get_arrays(0)
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var b: PackedInt32Array = a[Mesh.ARRAY_BONES]
	var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	var nv := (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var k := b.size() / nv
	var ok := PackedByteArray()
	ok.resize(nv)
	for i in nv:
		var s := 0.0
		for j in k:
			var n := sk.get_bone_name(_bind_bone(m.skin, b[i * k + j]))
			for x: String in keep:
				if n.begins_with(x):
					s += w[i * k + j]
		ok[i] = 1 if s > 0.12 else 0
	var out := PackedInt32Array()
	for t in range(0, idx.size(), 3):
		if ok[idx[t]] and ok[idx[t + 1]] and ok[idx[t + 2]]:
			out.append_array([idx[t], idx[t + 1], idx[t + 2]])
	a[Mesh.ARRAY_INDEX] = out
	var mat := m.mesh.surface_get_material(0)
	var nm := ArrayMesh.new()
	nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if k == 8 else 0)
	nm.surface_set_material(0, mat)
	var st := SurfaceTool.new()
	st.create_from(nm, 0)
	st.deindex()
	st.index()
	m.mesh = st.commit()
	m.mesh.surface_set_material(0, mat)


## Cắt bàn tay phải (đang xòe ở dáng chuẩn) làm hình chưởng ấn: lòng bàn tay hướng -Z, ngón hướng lên, cao khoảng 1 m.
func _palm(m: MeshInstance3D) -> void:
	var a := m.mesh.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var wrist := sk.get_bone_global_rest(sk.find_bone("hand_r")).origin
	var st := _begin()
	for t in range(0, idx.size(), 3):
		if v[idx[t]].x < wrist.x and v[idx[t + 1]].x < wrist.x and v[idx[t + 2]].x < wrist.x:
			for k in 3:
				var p := (v[idx[t + k]] - wrist) * 5.2
				# ngón: -X -> +Y ; lòng bàn tay: -Y -> -Z
				st.set_smooth_group(0)
				st.add_vertex(Vector3(-p.z, -p.x - 0.5, p.y))
	st.generate_normals()
	st.index()
	var mesh := st.commit()
	print("bàn tay: ", mesh.get_aabb(), " ", ResourceSaver.save(mesh, "res://assets/hero/palm.res"))


## Kiếm trong vỏ đeo chéo sau lưng.
func _sword(gold: Material) -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_texture = load("res://assets/env/tex/brown_leather_diffuse.jpg")
	wood.albedo_color = Color(0.55, 0.40, 0.34)
	wood.roughness = 0.5
	var at := Transform3D(Basis(Vector3.BACK, 0.62) * Basis.from_scale(Vector3(1.0, 1.0, 0.45)), Vector3(0.0, 1.27, -0.265 if o["cape"] else -0.215))
	for k: Array in [[0.026, 0.021, 0.80, -0.10, wood], [0.030, 0.030, 0.05, 0.28, gold], [0.028, 0.024, 0.06, -0.49, gold], [0.028, 0.028, 0.03, 0.05, gold], [0.052, 0.034, 0.035, 0.325, gold], [0.015, 0.017, 0.19, 0.435, wood], [0.026, 0.018, 0.04, 0.55, gold]]:
		var c := CylinderMesh.new()
		c.top_radius = k[0]
		c.bottom_radius = k[1]
		c.height = k[2]
		c.radial_segments = 12
		c.rings = 1
		_attach("spine_03", c, k[4], at * Transform3D(Basis(), Vector3(0, k[3], 0)))
