class_name Match
extends Node
## Trận nhỏ: người chơi và năm tu sĩ, ai còn đứng cuối cùng thì thắng.

signal changed

const NAMES := ["Vân Hạc", "Mặc Trần", "Lục Viễn", "Thạch Sinh", "Tô Khải"]
const ROBES := [Color(0.95, 0.42, 0.38), Color(0.45, 0.80, 0.62), Color(0.62, 0.52, 0.92), Color(0.95, 0.74, 0.38), Color(0.42, 0.62, 0.95)]
const RING := 34.0                 # khoảng cách xuất phát tới tâm
const SKILLS := [0.25, 0.4, 0.5, 0.65, 0.85]

## Mỗi người một cặp chiêu, để trận nào cũng gặp đủ năm hệ.
const SETS := [[&"hoa", &"kim"], [&"thuy", &"moc"], [&"kim", &"tho"], [&"tho", &"hoa"], [&"moc", &"thuy"]]

var arena: Arena
var player: Player
var bots: Array[Bot] = []
var feed: Array = []               # [dòng chữ, thời gian còn lại]
var running := false
var wait := 0.0
var result := ""
var kills := 0
var time := 0.0


func start() -> void:
	stop()
	running = true
	wait = 3.0
	kills = 0
	time = 0.0
	arena.training(false)
	player.revive(Vector3(0, arena.height(0, RING) + 0.1, RING), PI)
	player.rig.yaw = 0.0
	player.rig.snap()
	arena.targets.append(player)
	player.cd[&"skill3"] = 12.0         # tuyệt kỹ phải tụ khí đầu trận
	for i in NAMES.size():
		var b := Bot.new()
		b.arena = arena
		b.title = NAMES[i]
		b.robe = ROBES[i]
		b.skill = SKILLS[i]
		b.near = [0.1, 0.8, 0.35, 0.0, 0.6][i]
		b.power = 0.6
		b.slots = {&"skill1": SETS[i][0], &"skill2": SETS[i][1]}
		if randf() < 0.6:                  # chiêu thứ hai đổi mỗi trận cho đỡ nhàm
			b.slots[&"skill2"] = _any(false, SETS[i][0])
		if SKILLS[i] > 0.6:                # chỉ hai cao thủ có tuyệt kỹ
			b.slots[&"skill3"] = _any(true, &"")
			b.cd[&"skill3"] = randf_range(16.0, 24.0)
		var a := PI + (i + 1) * TAU / 6.0
		var p := Vector3(-sin(a), 0, -cos(a)) * RING
		b.position = Vector3(p.x, arena.height(p.x, p.z) + 0.1, p.z)
		b.face = atan2(-p.x, -p.z)
		b.rig.yaw = b.face + PI
		b.fallen.connect(_fallen)
		arena.add_child(b)
		arena.targets.append(b)
		bots.append(b)
	changed.emit()


func _any(ult: bool, but: StringName) -> StringName:
	var all := Spells.ORDER.filter(func(id: StringName) -> bool: return Spells.LIST[id].has("ult") == ult and id != but)
	return all.pick_random()


## Dọn trận, trả bãi tập về như cũ.
func stop() -> void:
	arena.live = false
	running = false
	result = ""
	feed.clear()
	arena.clear_shots()
	for b in bots:
		b.queue_free()
	bots.clear()
	arena.training(true)
	if player.dead or player.hp < Player.MAX_HP:
		player.revive(player.global_position, player.face)
	changed.emit()


func left() -> int:
	var n := 0 if player.dead else 1
	for b in bots:
		n += int(b.alive())
	return n


func _ready() -> void:
	player.fallen.connect(_fallen)


func _process(dt: float) -> void:
	for f: Array in feed.duplicate():
		f[1] -= dt
		if f[1] <= 0.0:
			feed.erase(f)
	if not running:
		return
	if wait > 0.0:
		wait -= dt
		if wait <= 0.0:
			arena.live = true
			arena.sound("boom", player.global_position, 1.6)
	else:
		time += dt


func _fallen(who: Player, by: Node3D) -> void:
	var killer: String = (by as Player).title if by is Player else "Bí cảnh"
	feed.append(["%s hạ %s" % [killer, who.title], 5.0])
	if by == player:
		kills += 1
	if not running or result != "":
		return
	if who == player:
		result = "Hạng %d  ·  hạ %d người" % [left() + 1, kills]
		arena.sound("fail", player.global_position)
	elif left() == 1 and not player.dead:
		result = "Đệ nhất bí cảnh  ·  hạ %d người" % kills
		arena.live = false
	changed.emit()
