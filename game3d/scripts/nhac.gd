class_name Nhac
extends Node
## Nhạc nền: khúc tĩnh lúc bãi tập và lúc vắng, khúc chiến khi có địch gần hoặc vừa giao tranh. Hai khúc chạy song song, chỉ đổi độ to.

const CALM := preload("res://nhac/tinh.wav")
const WAR := preload("res://nhac/chien.wav")
const LOUD := -15.0
const QUIET := -60.0

var player: Player
var duel: Match
var on := true
var _a := AudioStreamPlayer.new()
var _b := AudioStreamPlayer.new()
var _war := 0.0                    # 0 khúc tĩnh, 1 khúc chiến
var _hot := 0.0


func _ready() -> void:
	for x: Array in [[_a, CALM], [_b, WAR]]:
		x[0].stream = x[1]
		x[0].volume_db = QUIET
		add_child(x[0])
	turn(on)


func turn(v: bool) -> void:
	on = v
	for x: AudioStreamPlayer in [_a, _b]:
		x.playing = v


func _fighting() -> bool:
	if not duel.running or duel.wait > 0.0 or duel.result != "" or player.dead:
		return false
	if player.arena.spells.clash.on or not player.kiep.is_empty() or player._calm < 4.0:
		return true
	for f: Player in duel.foes():
		if f.alive() and f.global_position.distance_to(player.global_position) < 17.0:
			return true
	return false


func _process(dt: float) -> void:
	if not on:
		return
	_hot = 5.0 if _fighting() else maxf(_hot - dt, 0.0)
	_war = move_toward(_war, 1.0 if _hot > 0.0 else 0.0, dt / (1.2 if _hot > 0.0 else 3.0))
	_a.volume_db = LOUD + linear_to_db(maxf(cos(_war * PI / 2.0), 0.001))
	_b.volume_db = LOUD + linear_to_db(maxf(sin(_war * PI / 2.0), 0.001))
