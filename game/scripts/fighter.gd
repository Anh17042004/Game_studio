class_name Fighter
extends RefCounted
## Trạng thái của một tu sĩ (người chơi hoặc bot).

var id := 0
var name := ""
var is_player := false
var brain: Bot = null
var color := Color.WHITE

var pos := Vector2.ZERO
var vel := Vector2.ZERO
var knock := Vector2.ZERO
var facing := Vector2.RIGHT
var alive := true
var place := 0
var kills := 0

var realm := 0
var hp := 150.0
var stones := 0
var treasure := ""
var manual := ""

var cd_palm := 0.0
var cd_skill := 0.0
var cd_dash := 0.0
var dash_t := 0.0
var dash_dir := Vector2.ZERO
var slow_t := 0.0
var stun_t := 0.0
var haste_t := 0.0
var burn_t := 0.0
var burn_src: Fighter = null
var shield := 0.0
var shield_t := 0.0
var channel := -1.0      ## >= 0 khi đang đột phá
var since_hit := 99.0
var flash := 0.0
var dot_acc := 0.0

var in_move := Vector2.ZERO
var in_attack := false
var in_skill := false
var in_dash := false
var in_break := false
var in_swap := false


func max_hp() -> float:
	return GameData.REALMS[realm]["hp"]


func power() -> float:
	return GameData.REALMS[realm]["power"]


func break_cost() -> int:
	return GameData.REALMS[realm]["cost"]


func can_break() -> bool:
	return realm < GameData.REALMS.size() - 1 and stones >= break_cost()


func skill() -> String:
	return GameData.skill_key(treasure, manual)


func clear_input() -> void:
	in_move = Vector2.ZERO
	in_attack = false
	in_skill = false
	in_dash = false
	in_break = false
	in_swap = false
