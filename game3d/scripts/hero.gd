class_name Hero
extends Node3D
## Hình và động tác nhân vật. Chân và thân trên tách riêng nên vừa chạy vừa ra chưởng được.

const SCENE := preload("res://assets/hero/bach_y.scn")
const SK := "Armature/Skeleton3D"

var tree := AnimationTree.new()
var skel: Skeleton3D
var cloth: Array[MeshInstance3D] = []
var sway := Vector3.ZERO
var _speed := 0.0
var _air := 0.0
var _act: AnimationNodeAnimation
var _full: AnimationNodeAnimation
## Ba nhát của một chuỗi: [động tác, bắt đầu, dài, tốc độ, lúc chém vào, lúc chém xong]
const COMBO := [
	["Sword_Regular_A", 0.0, 0.43, 1.10, 0.20, 0.32],
	["Sword_Regular_B", 0.0, 0.53, 1.20, 0.20, 0.34],
	["Sword_Regular_C", 0.40, 0.95, 1.45, 0.61, 0.80],
]
var sword := MeshInstance3D.new()      # kiếm trên tay
var board := MeshInstance3D.new()      # kiếm dưới chân khi ngự kiếm
static var _arc_mesh: Array[ArrayMesh] = []   # dựng một lần, mọi nhân vật dùng chung
var _arcs: Array[MeshInstance3D] = []
var _ap: AnimationPlayer
var _flash := 0.0
var _arc_t := [9.0, 9.0, 9.0]
var _ribbon := Ribbon.new()
var _fly := 0.0
var _flying := false
var _stop := 0.0
var _rate := 1.0
var _full_rate := 1.0
var _bank := Vector2.ZERO
var _last_yaw := 0.0
signal cue(kind: StringName, args: Array)      # vừa đổi động tác, để máy bên kia diễn theo
var held := false                 # bóng của đối thủ: chỉ nghe play(), chiêu thức ở máy này không đổi được động tác
var _in := false


func _ready() -> void:
	var body: Node3D = SCENE.instantiate()
	add_child(body)
	skel = body.get_node(SK)
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		m.extra_cull_margin = 0.5
		if m.mesh.surface_get_material(0) is ShaderMaterial:
			cloth.append(m)
	_arm(body)
	Vo.teach(_ap, skel)
	var bt := AnimationNodeBlendTree.new()
	var loco := AnimationNodeBlendSpace1D.new()
	loco.min_space = 0.0
	loco.max_space = 8.0
	loco.sync = true
	for p: Array in [["Sword_Idle", 0.0], ["Walk", 1.7], ["Jog_Fwd", 5.0], ["Sprint", 7.8]]:
		loco.add_blend_point(_clip(p[0]), p[1], -1, p[0])
	bt.add_node("loco", loco)
	bt.add_node("fall", _clip("Jump"))
	bt.add_node("air", AnimationNodeBlend2.new())
	bt.add_node("stand", _clip("Idle_FoldArms"))
	bt.add_node("fly", AnimationNodeBlend2.new())
	_full = _clip("Jump_Land")
	bt.add_node("full_clip", _full)
	bt.add_node("full_rate", AnimationNodeTimeScale.new())
	bt.add_node("full", _shot(0.05, 0.18))
	_act = _clip("Spell_Simple_Shoot")
	bt.add_node("act_clip", _act)
	bt.add_node("act_rate", AnimationNodeTimeScale.new())
	var act := _shot(0.06, 0.22)
	act.filter_enabled = true
	for i in skel.get_bone_count():
		var b := i
		while b >= 0:
			if skel.get_bone_name(b) == "spine_01":
				act.set_filter_path(NodePath(SK + ":" + skel.get_bone_name(i)), true)
				break
			b = skel.get_bone_parent(b)
	bt.add_node("act", act)
	bt.connect_node("air", 0, "loco")
	bt.connect_node("air", 1, "fall")
	bt.connect_node("full_rate", 0, "full_clip")
	bt.connect_node("fly", 0, "air")
	bt.connect_node("fly", 1, "stand")
	bt.add_node("ngam", _clip("Ngam"))
	bt.add_node("view", AnimationNodeBlend2.new())
	bt.connect_node("view", 0, "fly")
	bt.connect_node("view", 1, "ngam")
	bt.connect_node("full", 0, "view")
	bt.connect_node("full", 1, "full_rate")
	bt.connect_node("act_rate", 0, "act_clip")
	bt.connect_node("act", 0, "full")
	bt.connect_node("act", 1, "act_rate")
	bt.connect_node("output", 0, "act")
	tree.tree_root = bt
	body.add_child(tree)
	tree.anim_player = tree.get_path_to(body.get_node("Anim"))
	tree.active = true


## Đặt kiếm vào tay phải và dựng sẵn vệt chém đúng theo đường kiếm của từng động tác.
func _arm(body: Node3D) -> void:
	var hand_i := skel.find_bone("hand_r")
	var at := func(n: String) -> Vector3: return skel.get_bone_global_rest(skel.find_bone(n)).origin
	var h := skel.get_bone_global_rest(hand_i)
	var f: Vector3 = (at.call("middle_01_r") - h.origin).normalized()
	var up: Vector3 = at.call("index_01_r") - at.call("pinky_01_r")
	up = (up - f * up.dot(f)).normalized()
	var n := up.cross(f)
	if n.dot(at.call("thumb_03_r") - h.origin) < 0.0:
		n = -n
	var grip := h.affine_inverse() * Transform3D(Basis(f, up, f.cross(up)), h.origin + f * 0.088 + n * 0.030)
	var b := BoneAttachment3D.new()
	b.bone_name = "hand_r"
	skel.add_child(b)
	sword.mesh = Sword.mesh()
	sword.transform = grip
	b.add_child(sword)
	board.mesh = Sword.board()
	board.visible = false
	add_child(board)
	add_child(_ribbon)
	_ribbon.width = 0.75
	_ribbon.keep = 0.6
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/slash.gdshader")
	var ap: AnimationPlayer = body.get_node("Anim")
	_ap = ap
	for c: Array in (COMBO if _arc_mesh.is_empty() else []):
		ap.play(c[0])
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		var path: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		for i in 41:
			ap.seek(lerpf(c[4], c[5], i / 40.0), true)
			var g := skel.get_bone_global_pose(hand_i) * grip
			path[0].append(g * Vector3(0, 0.30, 0))
			path[1].append(g * Vector3(0, Sword.LEN * 1.5, 0))
		# động tác gốc chỉ có 30 mốc mỗi giây: vuốt cho đường cong tròn
		for q in path:
			for pass_i in 14:
				var old := q.duplicate()
				for i in range(1, 40):
					q[i] = (old[i - 1] + old[i] * 2.0 + old[i + 1]) * 0.25
		for i in 41:
			for v in 2:
				st.set_uv(Vector2(i / 40.0, v))
				st.add_vertex(path[v][i])
		_arc_mesh.append(st.commit())
	for a in _arc_mesh:
		var m := MeshInstance3D.new()
		m.mesh = a
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.extra_cull_margin = 1.0
		m.visible = false
		add_child(m)
		_arcs.append(m)
	ap.stop()


func _clip(n: String) -> AnimationNodeAnimation:
	var a := AnimationNodeAnimation.new()
	a.animation = n
	return a


func _shot(fade_in: float, fade_out: float) -> AnimationNodeOneShot:
	var o := AnimationNodeOneShot.new()
	o.fadein_time = fade_in
	o.fadeout_time = fade_out
	return o


## Có được đổi động tác không. Lệnh gọi lồng trong một động tác khác thì không báo thêm lần nữa.
func _may(kind: StringName, args: Array) -> bool:
	if _in:
		return true
	if held:
		return false
	cue.emit(kind, args)
	return true


const CUES := {"act": 2, "full": 2, "slash": 2, "flash": 0, "collapse": 0, "rise": 0, "fly": 1, "stop_act": 0, "stop_full": 0}

## Diễn động tác do máy bên kia báo sang.
func play(kind: String, args: Array) -> void:
	if CUES.get(kind, -1) != args.size():
		return
	match kind:
		"act", "full":
			if not args[0] is String or not _ap.has_animation(args[0]) or not args[1] is float:
				return
		"slash":
			if not args[0] is int or args[0] < 0 or args[0] > 2 or not args[1] is bool:
				return
		"fly":
			if not args[0] is bool:
				return
	_in = true
	callv(kind, args)
	_in = false


## Ra đòn bằng thân trên, chân vẫn chạy.
func act(clip: String, rate := 1.0) -> void:
	if not _may(&"act", [clip, rate]):
		return
	_act.use_custom_timeline = false
	_rate = rate
	_act.animation = clip
	tree.set("parameters/act_rate/scale", rate)
	tree.set("parameters/act/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


## Động tác toàn thân: nhảy, tiếp đất, lướt.
func full(clip: String, rate := 1.0) -> void:
	if not _may(&"full", [clip, rate]):
		return
	_full.use_custom_timeline = false
	_full_rate = rate
	_full.animation = clip
	tree.set("parameters/full_rate/scale", rate)
	tree.set("parameters/full/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


## Một nhát trong chuỗi chém. Đứng yên thì cả người xoay theo, đang chạy thì chỉ thân trên. Trả về thời điểm trúng.
func slash(i: int, moving: bool) -> float:
	var c: Array = COMBO[i]
	var hit: float = ((c[4] + c[5]) * 0.5 - c[1]) / c[3]
	if not _may(&"slash", [i, moving]):
		return hit
	var was := _in
	_in = true
	if moving:
		act(c[0], c[3])
	else:
		stop_act()
		full(c[0], c[3])
	_in = was
	var node := _act if moving else _full
	node.use_custom_timeline = true
	node.stretch_time_scale = false
	node.start_offset = c[1]
	node.timeline_length = c[2]
	_arc_t[i] = -(c[4] - c[1]) / c[3]
	return hit


## Khựng lại một nhịp khi chém trúng để thấy lực.
func hitstop(t: float) -> void:
	_stop = t


## Nhuộm áo cho dễ phân biệt.
func dye(c: Color) -> void:
	for m in cloth:
		m.set_instance_shader_parameter("robe", Vector3(c.r, c.g, c.b))


func flash() -> void:
	if not _may(&"flash", []):
		return
	_flash = 1.0


func collapse() -> void:
	if not _may(&"collapse", []):
		return
	tree.active = false
	_ap.play("Death01", 0.12, 1.3)


func rise() -> void:
	if not _may(&"rise", []):
		return
	if not tree.active:
		_ap.stop()
		tree.active = true
	stop_act()
	stop_full()


func fly(on: bool) -> void:
	if not _may(&"fly", [on]):
		return
	_flying = on
	if on:
		stop_act()
		stop_full()


func stop_act() -> void:
	if not _may(&"stop_act", []):
		return
	tree.set("parameters/act/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)


func stop_full() -> void:
	if not _may(&"stop_full", []):
		return
	tree.set("parameters/full/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)


## Người ở xa hoặc sau lưng máy quay thì cử động thưa nhịp hơn cho nhẹ, tổng thời gian vẫn đúng.
var _owe := 0.0
var _skip := 0
func pace(far: float, seen: bool, dt: float) -> void:
	var n := 6 if not seen else (1 if far < 24.0 else (2 if far < 48.0 else 4))
	var own := tree.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	if n == 1:
		if own:
			tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
			tree.advance(_owe)
			_owe = 0.0
		return
	if not own:
		tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_owe += dt
	_skip += 1
	if _skip >= n:
		_skip = 0
		tree.advance(_owe)
		_owe = 0.0


## Gọi mỗi khung hình với vận tốc thật để chân khớp tốc độ và áo bay đúng chiều.
func drive(vel: Vector3, on_floor: bool, dt: float) -> void:
	var flat := Vector2(vel.x, vel.z).length()
	_speed = lerpf(_speed, minf(flat, 8.0), 1.0 - exp(-14.0 * dt))
	_air = move_toward(_air, 0.0 if on_floor else 1.0, dt * (9.0 if on_floor else 6.0))
	tree.set("parameters/loco/blend_position", _speed)
	tree.set("parameters/air/blend_amount", _air)
	_view = move_toward(_view, view, dt * (0.9 if view > _view else 5.0))
	tree.set("parameters/view/blend_amount", smoothstep(0.0, 1.0, _view))
	_effects(vel, dt)
	var gust := Time.get_ticks_msec() * 0.001
	var wind := Vector3(1.8, 0.2, 0.8) * (0.75 + 0.35 * sin(gust * 0.9) + 0.22 * sin(gust * 2.3)) * _view      # đứng ngắm cảnh thì gió lùa áo tóc
	var local := global_basis.orthonormalized().inverse() * (wind - vel)
	local.y = clampf(local.y, -3.0, 5.0) * 0.6
	sway = sway.lerp(local.limit_length(9.0), 1.0 - exp(-7.0 * dt))
	_flash = maxf(_flash - dt * 6.0, 0.0)
	for m in cloth:
		m.set_instance_shader_parameter("sway", sway)
		m.set_instance_shader_parameter("hit", _flash)


func _effects(vel: Vector3, dt: float) -> void:
	_stop = maxf(_stop - dt, 0.0)
	var slow := 0.05 if _stop > 0.0 else 1.0
	tree.set("parameters/act_rate/scale", _rate * slow)
	tree.set("parameters/full_rate/scale", _full_rate * slow)
	for i in 3:
		var c: Array = COMBO[i]
		_arc_t[i] += dt * slow
		var long: float = (c[5] - c[4]) / c[3]
		var k: float = _arc_t[i] / long
		_arcs[i].visible = k > 0.0 and k < 2.4
		if _arcs[i].visible:
			_arcs[i].set_instance_shader_parameter("head", minf(k, 1.0) + maxf(k - 1.0, 0.0) * 0.45)
			_arcs[i].set_instance_shader_parameter("fade", 1.0 - smoothstep(1.0, 2.4, k))
	# ngự kiếm: kiếm từ tay bay xuống chân và lớn dần
	_fly = move_toward(_fly, 1.0 if _flying else 0.0, dt * 4.5)
	tree.set("parameters/fly/blend_amount", smoothstep(0.0, 1.0, _fly))
	sword.visible = _fly < 0.15 and not bare and _view < 0.12
	board.visible = _fly >= 0.15
	var yaw := global_rotation.y
	var turn := clampf(wrapf(yaw - _last_yaw, -PI, PI) / maxf(dt, 0.001), -4.0, 4.0)
	_last_yaw = yaw
	var fwd := global_basis.orthonormalized().z
	var goal := Vector2(clampf(fwd.dot(vel) / 14.0, -0.6, 1.4) * 0.24 - clampf(vel.y / 12.0, -1.0, 1.0) * 0.18, -turn * 0.11) * _fly
	_bank = _bank.lerp(goal, 1.0 - exp(-7.0 * dt))
	_tilt = lerpf(_tilt, tilt, 1.0 - exp(-14.0 * dt))
	rotation.x = _bank.x + _tilt
	rotation.z = _bank.y
	if board.visible:
		var bob := sin(Time.get_ticks_msec() * 0.0026) * 0.05 * _fly
		position.y = bob + 0.10 * _fly
		var k := smoothstep(0.0, 1.0, _fly)
		# mũi kiếm hướng về phía trước, mặt lưỡi nằm ngang dưới bàn chân
		board.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2.0 + (1.0 - k) * 1.2) * Basis.from_scale(Vector3.ONE * lerpf(0.4, 1.0, k)), Vector3(0.25 * (1.0 - k), lerpf(1.0, -0.03, k), 0.0))
		if _fly > 0.9 and vel.length() > 3.0:
			_ribbon.add(board.global_transform * Vector3(0, -1.15, 0), global_basis.x.normalized())
	else:
		position.y = lift


var tilt := 0.0                    # ngả cả người, khi chạy dựng trên vách
var _tilt := 0.0
var view := 0.0                    # 1 là chắp tay sau lưng ngắm cảnh
var _view := 0.0
var bare := false                  # tay không, khi đấu chiêu hay ngồi thiền
var lift := 0.0                    # ngồi thiền thì lơ lửng cách đất một chút

func hand() -> Vector3:
	return skel.global_transform * skel.get_bone_global_pose(skel.find_bone("hand_r")).origin
