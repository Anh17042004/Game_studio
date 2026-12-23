extends SceneTree
## Đo thời gian tính luật chơi mỗi khung hình. Ngân sách 60 hình/giây là 16,7 ms.

func _initialize() -> void:
	for bots: int in [5, 20, 49]:
		var t: Array[int] = []
		for s in 6:
			var w := World.new()
			w.bot_count = bots
			w.setup(s + 1, true)
			while not w.over and w.time < 60.0:
				var a := Time.get_ticks_usec()
				w.step(1.0 / 60.0)
				t.append(Time.get_ticks_usec() - a)
				w.events.clear()
		t.sort()
		var sum := 0
		for x in t:
			sum += x
		print("%d tu sĩ: trung bình %.3f ms, 99%% khung dưới %.3f ms" % [bots + 1, sum / 1000.0 / t.size(), t[int(t.size() * 0.99)] / 1000.0])
	quit()
