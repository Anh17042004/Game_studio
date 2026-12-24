extends SceneTree
## Đo vùng trúng: một mục tiêu bị khóa, quanh nó cắm cọc theo từng vòng; mỗi vòng mấy cọc trúng, mất bao nhiêu. -- phần/tổng
class Peg extends Node3D:
	var hp := 9999.0
	var lost := 0.0
	var times := 0
	func aim() -> Vector3: return global_position + Vector3(0, 1.2, 0)
	func alive() -> bool: return true
	func hurt(dmg: float, _dir: Vector3, _by: Node3D = null, _pierce := 0.0) -> bool:
		lost += dmg; times += 1
		return true
const RINGS := [2.0, 4.0, 6.0, 8.0, 10.0, 12.0, 15.0]
func wait(t: float) -> void: await create_timer(t, true, true).timeout
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	root.size = Vector2i(1280, 720); seed(5)
	var a := OS.get_cmdline_user_args(); var m: Node3D = load("res://main.tscn").instantiate(); root.add_child(m); await wait(0.4)
	var p: Player = m.player; var ar: Arena = m.arena; var sp := ar.spells
	ar.targets.clear()
	var mid := Peg.new(); ar.add_child(mid); ar.targets.append(mid)
	var pegs := []
	for r: float in RINGS:
		var row := []
		for i in 8:
			var q := Peg.new(); ar.add_child(q); ar.targets.append(q); row.append(q)
		pegs.append(row)
	var gap := {&"vinh_da": 6.0, &"kim_lien": 6.0, &"lien_dai": 3.0, &"tieu_lien": 7.0, &"khoi_loi": 3.0, &"tho": 4.0, &"huyen_vu": 12.0, &"phap_thien": 6.0}
	for i in Spells.ORDER.size():
		if i % int(a[1]) != int(a[0]): continue
		var id: StringName = Spells.ORDER[i]
		ar.clear_shots(); p.revive(Vector3(0, 0.1, 14), PI); m.rig.yaw = 0.0; m.rig.pitch = -0.1
		var c := Vector3(0, 0.1, 14.0 - gap.get(id, 12.0)); mid.position = c; mid.lost = 0.0; mid.times = 0
		for j in RINGS.size():
			for k in 8:
				var q: Peg = pegs[j][k]; var w := TAU * k / 8.0
				q.position = c + Vector3(sin(w), 0, cos(w)) * RINGS[j]; q.lost = 0.0; q.times = 0
		await wait(0.1); p.niem = 3.0; sp.cast(id, p, Vector3(0, 0, -1), mid)
		await wait(13.0 if id != &"van_tinh" else 14.0)
		var out := ""
		for j in RINGS.size():
			var n := 0; var sum := 0.0
			for q: Peg in pegs[j]:
				if q.times > 0: n += 1; sum += q.lost
			out += " %dm:%d/8(%d)" % [RINGS[j], n, sum / maxi(n, 1)]
		print("ĐO %-13s giữa %3d |%s" % [id, mid.lost, out])
	quit()
