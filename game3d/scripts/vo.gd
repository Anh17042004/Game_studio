class_name Vo
## Quyền cước tự dựng: bộ động tác gốc không có đấm, nện, giậm, giơ kiếm, bắt ấn.
## Mỗi động tác là vài tư thế chốt; tay chân giải theo hai đốt nên bàn chân bám đất, nắm đấm tới đúng chỗ.

const SK := "Armature/Skeleton3D"
const FPS := 30.0
static var _done := {}


## tên: [dài, [[lúc, tư thế], ...]]. Tọa độ theo thân người cao 1,8 mét, mặt nhìn +Z, tay phải ở -X.
## p dời hông, y xoay thân, x cúi thân, r/l tay phải/trái, er/el hướng khuỷu, fr/fl chân, h ngẩng đầu
static func _moves() -> Dictionary:
	var stand := {"p": Vector3(0, -0.05, 0), "y": -0.15, "x": 0.02, "r": Vector3(-0.30, 1.05, 0.16), "l": Vector3(0.26, 1.18, 0.30), "fr": Vector3(-0.19, 0, -0.20), "fl": Vector3(0.17, 0, 0.18)}
	var back := {"p": Vector3(-0.02, -0.12, -0.10), "y": -0.95, "x": -0.06, "r": Vector3(-0.42, 1.22, -0.30), "l": Vector3(0.12, 1.36, 0.46), "er": Vector3(-0.6, 0.2, -1), "fr": Vector3(-0.21, 0, -0.30), "fl": Vector3(0.18, 0, 0.26)}
	var hit := {"p": Vector3(0.02, -0.17, 0.16), "y": 0.85, "x": 0.14, "r": Vector3(-0.02, 1.33, 0.86), "l": Vector3(0.36, 1.12, -0.06), "er": Vector3(-1, -0.4, 0), "el": Vector3(0.5, -0.2, -1), "fr": Vector3(-0.21, 0, -0.34), "fl": Vector3(0.18, 0, 0.36)}
	var lift := {"p": Vector3(-0.02, -0.04, -0.12), "y": -0.70, "x": -0.24, "r": Vector3(-0.34, 1.98, -0.16), "l": Vector3(0.14, 1.40, 0.44), "er": Vector3(-1, 0.3, -0.3), "fr": Vector3(-0.21, 0, -0.30), "fl": Vector3(0.18, 0, 0.26), "h": 0.1}
	var down := {"p": Vector3(0.02, -0.36, 0.20), "y": 0.62, "x": 0.95, "r": Vector3(-0.06, 0.42, 0.92), "l": Vector3(0.40, 0.92, 0.02), "er": Vector3(-1, 0.6, 0.1), "el": Vector3(0.6, 0.3, -1), "fr": Vector3(-0.22, 0, -0.38), "fl": Vector3(0.20, 0, 0.42), "h": -0.35}
	var knee := {"p": Vector3(0.05, 0.02, -0.04), "y": 0.10, "x": -0.16, "r": Vector3(-0.46, 1.10, 0.02), "l": Vector3(0.44, 1.18, 0.10), "fr": Vector3(-0.13, 0.62, 0.26), "fl": Vector3(0.12, 0, 0.0)}
	var stamp := {"p": Vector3(-0.03, -0.24, 0.06), "y": -0.12, "x": 0.34, "r": Vector3(-0.44, 0.82, 0.10), "l": Vector3(0.42, 0.88, 0.12), "fr": Vector3(-0.20, 0, 0.30), "fl": Vector3(0.18, 0, -0.18), "h": -0.1}
	var draw := {"p": Vector3(0, -0.10, 0), "y": -0.35, "x": 0.06, "r": Vector3(-0.38, 0.92, 0.22), "l": Vector3(0.18, 1.18, 0.34), "fr": Vector3(-0.20, 0, -0.18), "fl": Vector3(0.18, 0, 0.20), "blade": Vector3(-0.3, 0.6, 0.6)}
	var sky := {"p": Vector3(0, 0.0, 0), "y": 0.12, "x": -0.14, "r": Vector3(-0.20, 2.00, 0.10), "l": Vector3(0.10, 1.38, 0.36), "er": Vector3(-1, 0, 0.2), "fr": Vector3(-0.17, 0, -0.14), "fl": Vector3(0.16, 0, 0.16), "h": 0.45, "blade": Vector3(0, 1, 0.05)}
	var pray := {"p": Vector3(0, -0.02, 0), "y": 0.0, "x": 0.03, "r": Vector3(-0.05, 1.27, 0.27), "l": Vector3(0.05, 1.29, 0.27), "er": Vector3(-1, -0.6, -0.1), "el": Vector3(1, -0.6, -0.1), "fr": Vector3(-0.13, 0, -0.02), "fl": Vector3(0.13, 0, 0.02), "up": true}
	var bless := {"p": Vector3(0, 0.0, 0), "y": 0.0, "x": 0.05, "r": Vector3(-0.030, 1.12, 0.27), "l": Vector3(0.030, 1.12, 0.27), "er": Vector3(-1, -0.5, -0.1), "el": Vector3(1, -0.5, -0.1), "fr": Vector3(-0.13, 0, -0.02), "fl": Vector3(0.13, 0, 0.02), "up": true, "h": -0.12}
	# giáng đấm từ trên cao mà thân chỉ hơi đổ, để áo dài không bị xé
	var press := {"p": Vector3(0.02, -0.10, 0.14), "y": 0.55, "x": 0.34, "r": Vector3(-0.08, 0.92, 0.88), "l": Vector3(0.36, 1.06, 0.06), "er": Vector3(-1, 0.5, 0.1), "el": Vector3(0.6, 0.0, -1), "fr": Vector3(-0.18, 0, -0.20), "fl": Vector3(0.16, 0, 0.22), "h": -0.10}
	var high := {"p": Vector3(-0.02, -0.02, -0.08), "y": -0.55, "x": -0.16, "r": Vector3(-0.36, 1.98, -0.10), "l": Vector3(0.14, 1.30, 0.42), "er": Vector3(-1, 0.3, -0.3), "fr": Vector3(-0.18, 0, -0.20), "fl": Vector3(0.16, 0, 0.18), "h": 0.05}
	var sheath := {"p": Vector3(0, -0.24, -0.04), "y": -0.85, "x": 0.30, "r": Vector3(-0.34, 0.66, -0.22), "l": Vector3(0.02, 0.86, 0.34), "er": Vector3(-1, 0.2, -0.4), "fr": Vector3(-0.22, 0, -0.30), "fl": Vector3(0.18, 0, 0.32), "blade": Vector3(-0.35, -0.35, -0.85)}
	var cleave := {"p": Vector3(0.02, -0.20, 0.16), "y": 0.30, "x": 0.42, "r": Vector3(-0.04, 0.80, 0.78), "l": Vector3(0.10, 0.84, 0.66), "er": Vector3(-1, 0.3, 0.0), "fr": Vector3(-0.18, 0, -0.34), "fl": Vector3(0.17, 0, 0.36), "h": 0.1, "blade": Vector3(0, -0.04, 1)}
	var stars := {"p": Vector3(0, 0.0, -0.02), "y": 0.0, "x": -0.13, "r": Vector3(-0.50, 1.80, 0.20), "l": Vector3(0.50, 1.80, 0.20), "er": Vector3(-1, -0.4, -0.3), "el": Vector3(1, -0.4, -0.3), "fr": Vector3(-0.15, 0, -0.10), "fl": Vector3(0.15, 0, 0.10), "h": 0.50}
	# ngồi kiết già: hông hạ sát đất, hai gối mở ra hai bên, bàn chân bắt chéo trước bụng, tay kết ấn trước đan điền
	var lotus := {"p": Vector3(0, -0.78, 0), "y": 0.0, "x": 0.02, "r": Vector3(-0.030, 0.36, 0.25), "l": Vector3(0.030, 0.36, 0.25), "er": Vector3(-1, -0.5, -0.2), "el": Vector3(1, -0.5, -0.2),
		"fr": Vector3(0.17, 0.00, 0.30), "fl": Vector3(-0.17, 0.03, 0.36), "kr": Vector3(-1.0, 0.05, 0.55), "kl": Vector3(1.0, 0.05, 0.55), "up": true, "h": -0.06}
	# chắp tay sau lưng ngắm cảnh: ngực mở, cằm hơi nâng, tay phải nằm trong tay trái ngang thắt lưng
	var gaze := {"p": Vector3(0, -0.005, 0.0), "y": 0.0, "x": -0.035, "r": Vector3(-0.060, 1.035, -0.205), "l": Vector3(0.050, 1.015, -0.235), "er": Vector3(-1, 0.0, -0.45), "el": Vector3(1, 0.0, -0.45), "fr": Vector3(-0.115, 0, -0.02), "fl": Vector3(0.125, 0, 0.05), "up": true, "rear": true, "h": 0.06}
	var sigh := gaze.duplicate()                     # một nhịp thở
	sigh.merge({"x": -0.060, "r": Vector3(-0.060, 1.047, -0.202), "l": Vector3(0.050, 1.027, -0.232), "h": 0.09}, true)
	return {
		"Ngam": [12.0, [[0.0, gaze], [3.0, sigh], [6.0, gaze], [9.0, sigh], [12.0, gaze]]],
		"Thien": [40.0, [[0.0, lotus], [20.0, lotus], [40.0, lotus]]],
		"Trieu_Tinh": [5.8, [[0.0, stand], [0.55, stars], [5.5, stars], [5.8, stand]]],
		"Khai_Thien": [2.60, [[0.0, stand], [0.34, sheath], [0.48, sheath], [0.66, sky], [2.15, sky], [2.60, stand]]],
		"Dan_Loi": [2.75, [[0.0, stand], [0.20, draw], [0.44, sky], [1.28, sky], [1.45, cleave], [2.25, cleave], [2.75, stand]]],
		"Giang": [1.30, [[0.0, stand], [0.42, high], [0.56, press], [0.86, press], [1.30, stand]]],
		"Niem": [4.0, [[0.0, bless], [2.0, bless], [4.0, bless]]],
		"Dam": [1.05, [[0.0, stand], [0.30, back], [0.42, hit], [0.62, hit], [1.05, stand]]],
		"Nen": [1.30, [[0.0, stand], [0.42, lift], [0.56, down], [0.84, down], [1.30, stand]]],
		"Giam": [1.10, [[0.0, stand], [0.34, knee], [0.48, stamp], [0.74, stamp], [1.10, stand]]],
		"Gio_Kiem": [2.60, [[0.0, stand], [0.22, draw], [0.52, sky], [2.20, sky], [2.60, stand]]],
		"Bat_An": [2.60, [[0.0, stand], [0.40, pray], [2.10, pray], [2.60, stand]]],
	}


static func teach(ap: AnimationPlayer, skel: Skeleton3D) -> void:
	var lib := ap.get_animation_library(&"")
	if lib.has_animation(&"Dam"):
		return
	var base := ap.get_animation("Sword_Idle")
	var b := {}
	for i in skel.get_bone_count():
		skel.reset_bone_pose(i)
	for k in base.get_track_count():
		var i := skel.find_bone(base.track_get_path(k).get_concatenated_subnames())
		if i < 0:
			continue
		if base.track_get_type(k) == Animation.TYPE_ROTATION_3D:
			skel.set_bone_pose_rotation(i, base.rotation_track_interpolate(k, 0.0))
		elif base.track_get_type(k) == Animation.TYPE_POSITION_3D:
			skel.set_bone_pose_position(i, base.position_track_interpolate(k, 0.0))
	for i in skel.get_bone_count():
		b[i] = [skel.get_bone_pose_position(i), skel.get_bone_pose_rotation(i)]
	# nắm tay: tính ở dáng chuẩn rồi giữ góc xoay riêng của từng đốt ngón
	skel.reset_bone_poses()
	curl(skel, "_r")
	curl(skel, "_l")
	var fist := {}
	for i in skel.get_bone_count():
		for f: String in ["index", "middle", "ring", "pinky", "thumb"]:
			if skel.get_bone_name(i).begins_with(f):
				fist[i] = skel.get_bone_pose_rotation(i)
	var moves := _moves()
	for n: String in moves:
		var a := Animation.new()
		a.length = moves[n][0]
		var keys: Array = moves[n][1]
		var tr := {}
		for i in skel.get_bone_count():
			tr[i] = a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(tr[i], SK + ":" + skel.get_bone_name(i))
		var hip := a.add_track(Animation.TYPE_POSITION_3D)
		var pelvis := skel.find_bone("pelvis")
		a.track_set_path(hip, SK + ":pelvis")
		var fps := FPS if a.length < 10.0 else 0.5            # dáng ngồi yên không cần nhiều khung
		for f in int(a.length * fps) + 1:
			var t := f / fps
			var at := 0
			while at < keys.size() - 2 and t >= keys[at + 1][0]:
				at += 1
			var u := clampf((t - keys[at][0]) / (keys[at + 1][0] - keys[at][0]), 0.0, 1.0)
			# lấy đà thì chậm dần, ra đòn thì nhanh dần
			u = 1.0 - pow(1.0 - u, 2.4) if at % 2 == 0 else (pow(u, 1.6) if at == 1 else smoothstep(0.0, 1.0, u))
			for i in b:
				skel.set_bone_pose_position(i, b[i][0])
				skel.set_bone_pose_rotation(i, b[i][1])
			if n in ["Dam", "Nen", "Giam", "Gio_Kiem", "Giang"]:
				for i: int in fist:
					skel.set_bone_pose_rotation(i, fist[i])
			elif n == "Ngam":                 # ngón tay khum hờ
				for i: int in fist:
					skel.set_bone_pose_rotation(i, skel.get_bone_rest(i).basis.get_rotation_quaternion().slerp(fist[i], 0.30))
			_place(skel, _mix(keys[at][1], keys[at + 1][1], u))
			for i in skel.get_bone_count():
				a.rotation_track_insert_key(tr[i], t, skel.get_bone_pose_rotation(i))
			a.position_track_insert_key(hip, t, skel.get_bone_pose_position(pelvis))
		lib.add_animation(n, a)
	skel.reset_bone_poses()


## Khép bàn tay thành nắm đấm, ngón cái ôm ngang qua đốt giữa. Gọi khi khung xương đang ở dáng chuẩn.
static func curl(s: Skeleton3D, side: String) -> void:
	var out := -1.0 if side == "_r" else 1.0
	for f: Array in [["index", 0.10], ["middle", 0.02], ["ring", -0.06], ["pinky", -0.14]]:
		for k: Array in [["_01", 1.42], ["_02", 1.72], ["_03", 1.05]]:
			var i := s.find_bone(f[0] + k[0] + side)
			_turn(s, i, Basis(Vector3(f[1] * -out, 0, 1).normalized(), k[1] * -out) * s.get_bone_global_pose(i).basis)
	for k: Array in [["thumb_01", "thumb_02", Vector3(0.62, -0.62, 0.30)], ["thumb_02", "thumb_03", Vector3(0.50, -0.50, -0.70)], ["thumb_03", "", Vector3(0.10, -0.12, -1.0)]]:
		var i := s.find_bone(k[0] + side)
		var to: Vector3 = k[2]
		to.x *= out
		var e := s.find_bone(k[1] + side) if k[1] != "" else s.get_bone_children(i)[0]
		var g := s.get_bone_global_pose(i)
		_turn(s, i, Basis(Quaternion((s.get_bone_global_pose(e).origin - g.origin).normalized(), to.normalized())) * g.basis)


static func _mix(a: Dictionary, b: Dictionary, u: float) -> Dictionary:
	var o := {}
	var rest := {"er": Vector3(-0.7, -0.6, -0.6), "el": Vector3(0.7, -0.6, -0.6), "h": 0.0}
	for k in ["p", "y", "x", "r", "l", "fr", "fl", "er", "el", "h"]:
		o[k] = lerp(a.get(k, rest.get(k)), b.get(k, rest.get(k)), u)
	for k: String in ["kr", "kl"]:
		if a.has(k) or b.has(k):
			var f: String = "f" + k[1]
			o[k] = lerp(a.get(k, Vector3(a[f].x * 1.2, 0.0, 1.0)), b.get(k, Vector3(b[f].x * 1.2, 0.0, 1.0)), u)
	for k in ["blade", "up", "rear"]:
		if a.has(k) or b.has(k):
			o[k] = [a.get(k), b.get(k), u]
	return o


static func _turn(s: Skeleton3D, i: int, g: Basis) -> void:
	var par := s.get_bone_global_pose(s.get_bone_parent(i)).basis
	s.set_bone_pose_rotation(i, (par.inverse() * g).orthonormalized().get_rotation_quaternion())


static func _place(s: Skeleton3D, k: Dictionary) -> void:
	var pel := s.find_bone("pelvis")
	var root := s.get_bone_global_pose(s.get_bone_parent(pel))
	var p := s.get_bone_global_pose(pel)
	if k.has("rear"):                  # đứng thẳng chân, không giữ thế trùng gối của dáng cầm kiếm
		p.origin = s.get_bone_global_rest(pel).origin
	s.set_bone_pose_position(pel, root.affine_inverse() * (p.origin + k["p"]))
	_turn(s, pel, Basis(Vector3.UP, k["y"] * 0.35) * Basis(Vector3.RIGHT, k["x"] * 0.25) * p.basis)
	for n: String in ["spine_01", "spine_02", "spine_03"]:
		var i := s.find_bone(n)
		_turn(s, i, Basis(Vector3.UP, k["y"] * 0.22) * Basis(Vector3.RIGHT, k["x"] * 0.25) * s.get_bone_global_pose(i).basis)
	var calm := 0.0                # chắp tay: thân đứng thẳng cân đối, không giữ thế lệch của dáng cầm kiếm
	if k.has("up"):
		calm = lerpf(1.0 if k["up"][0] else 0.0, 1.0 if k["up"][1] else 0.0, k["up"][2])
		for n: String in ["pelvis", "spine_01", "spine_02", "spine_03", "clavicle_l", "clavicle_r", "neck_01", "thigh_l", "thigh_r", "calf_l", "calf_r"]:
			var i := s.find_bone(n)
			var g := Basis(Vector3.RIGHT, 0.0 if n.begins_with("thigh") or n.begins_with("calf") else k["x"]) * s.get_bone_global_rest(i).basis
			_turn(s, i, Basis(s.get_bone_global_pose(i).basis.orthonormalized().get_rotation_quaternion().slerp(g.orthonormalized().get_rotation_quaternion(), calm)))
	var head := s.find_bone("Head")
	_turn(s, head, Basis(Vector3.UP, -k["y"] * 0.7) * Basis(Vector3.RIGHT, -k["x"] * 0.55 - k["h"]) * s.get_bone_global_pose(head).basis)
	_reach(s, "upperarm_r", "lowerarm_r", "hand_r", k["r"], k["er"])
	_reach(s, "upperarm_l", "lowerarm_l", "hand_l", k["l"], k["el"])
	if calm > 0.0:
		s.set_bone_pose_rotation(head, s.get_bone_pose_rotation(head).slerp(s.get_bone_rest(head).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, -k["h"]), calm))
		for x: float in [-1.0, 1.0]:
			# ngón tay chỉ lên, hai lòng bàn tay úp vào nhau
			var i := s.find_bone("hand_r" if x < 0.0 else "hand_l")
			var up := Vector3(0, 1, 0.12).normalized()
			var bx := up * x
			var by := Vector3(x, 0, 0)
			if k.has("rear"):              # sau lưng: ngón tay vắt ngang, lòng bàn tay quay ra sau
				bx = Vector3(-0.72, -1.0 * x, 0.0).normalized()
				by = Vector3(0, 0, 1)
			var g := Basis(bx, by, bx.cross(by)) * s.get_bone_global_rest(i).basis
			_turn(s, i, Basis(s.get_bone_global_pose(i).basis.orthonormalized().get_rotation_quaternion().slerp(g.orthonormalized().get_rotation_quaternion(), calm)))
	for w: Array in [["_r", k["fr"]], ["_l", k["fl"]]]:
		var foot := s.find_bone("foot" + w[0])
		var flat := s.get_bone_global_rest(foot).basis
		_reach(s, "thigh" + w[0], "calf" + w[0], "foot" + w[0], w[1] + Vector3(0, 0.085, 0), k.get("k" + (w[0] as String)[1], Vector3(w[1].x * 1.2, 0.0, 1.0)))
		var tip: float = clampf(w[1].y * 1.2, 0.0, 0.7) + clampf(-w[1].z - 0.26, 0.0, 0.3) * 1.8
		_turn(s, foot, Basis(Vector3.RIGHT, tip) * flat)
	if k.has("blade"):
		var i := s.find_bone("hand_r")
		var g := s.get_bone_global_pose(i).basis
		var rest := s.get_bone_global_rest(i).basis
		var way := func(v: Variant) -> Basis:
			if v == null:
				return g
			# ở dáng chuẩn: ngón chỉ -X, lưỡi kiếm theo +Z. Đưa lưỡi về hướng v, ngón chỉ về trước.
			var b: Vector3 = (v as Vector3).normalized()
			var f := (Vector3(0.0, 0.25, 1.0) - b * Vector3(0.0, 0.25, 1.0).dot(b)).normalized()
			return Basis(-f, b.cross(-f), b) * rest
		var q0: Quaternion = (way.call(k["blade"][0]) as Basis).orthonormalized().get_rotation_quaternion()
		var q1: Quaternion = (way.call(k["blade"][1]) as Basis).orthonormalized().get_rotation_quaternion()
		_turn(s, i, Basis(q0.slerp(q1, k["blade"][2])))


## Hai đốt: xoay đốt trên rồi đốt dưới để đầu mút tới đích, khớp giữa chĩa về phía pole.
static func _reach(s: Skeleton3D, top: String, mid: String, end: String, to: Vector3, pole: Vector3) -> void:
	var i := s.find_bone(top)
	var j := s.find_bone(mid)
	var e := s.find_bone(end)
	var a := s.get_bone_global_pose(i).origin
	var l1 := s.get_bone_global_pose(j).origin.distance_to(a)
	var l2 := s.get_bone_global_pose(e).origin.distance_to(s.get_bone_global_pose(j).origin)
	var d := to - a
	var far := clampf(d.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.995)
	d = d.normalized()
	var side := (pole - d * pole.dot(d)).normalized()
	var c := clampf((l1 * l1 + far * far - l2 * l2) / (2.0 * l1 * far), -1.0, 1.0)
	var bend := a + d * l1 * c + side * l1 * sqrt(1.0 - c * c)
	var hand := s.get_bone_global_pose(e).basis
	var low := s.get_bone_global_pose(j).basis.inverse() * hand
	var g := s.get_bone_global_pose(i)
	_turn(s, i, Basis(Quaternion((s.get_bone_global_pose(j).origin - a).normalized(), (bend - a).normalized())) * g.basis)
	var m := s.get_bone_global_pose(j)
	_turn(s, j, Basis(Quaternion((s.get_bone_global_pose(e).origin - m.origin).normalized(), (a + d * far - m.origin).normalized())) * m.basis)
	_turn(s, e, s.get_bone_global_pose(j).basis * low)
