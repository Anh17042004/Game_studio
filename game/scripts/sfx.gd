class_name Sfx
extends Node
## Phát âm thanh, tự giảm âm lượng theo khoảng cách tới người chơi.

const NAMES := ["palm", "hit", "sword", "boom", "bell", "gourd", "strike", "dash", "pickup", "item", "channel", "break", "fail", "death", "zone", "win", "lose"]

var streams := {}
var pool: Array[AudioStreamPlayer] = []
var channel := AudioStreamPlayer.new()
var muted := false


func _ready() -> void:
	for n: String in NAMES:
		streams[n] = load("res://sounds/%s.wav" % n)
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	add_child(channel)


func play(sound: String, dist := 0.0, db := 0.0) -> void:
	if muted or dist > 850.0:
		return
	for p in pool:
		if not p.playing:
			p.stream = streams[sound]
			p.volume_db = db - dist / 40.0
			p.pitch_scale = randf_range(0.94, 1.07)
			p.play()
			return


func channel_on(on: bool) -> void:
	if on and not muted:
		channel.stream = streams["channel"]
		channel.play()
	elif not on:
		channel.stop()
