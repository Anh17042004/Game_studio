class_name Mang
extends Node
## Nối hai máy chung wifi để đấu tay đôi. Một máy mở phòng, máy kia nhập mã năm số.
## Mỗi máy tự giữ máu và chỗ đứng của người chơi trên máy đó, rồi báo cho máy kia vẽ theo (xem Khach).

signal changed
signal news(t: String)

enum {OFF, OPEN, SEEK, ROOM}
const PORT := 24646
const BAN := 1                     # hai máy phải cùng số này mới đấu được; đổi cách gửi tin thì tăng lên
const BEAT := 1.0 / 30.0
const GIVE_UP := 6.0               # tìm phòng quá chừng này giây thì thôi

var state := OFF
var host := false                  # máy này mở phòng
var code := ""
var port := PORT
var ready_me := false
var ready_you := false
var duel: Match
var player: Player
var turn := 0                      # trận thứ mấy, tin của trận cũ thì bỏ
var ping := 0
var quiet := 0.0                   # bao lâu rồi chưa nghe máy kia
var _net: ENetConnection
var _peer: ENetPacketPeer
var _met := false                  # đã chào nhau và cùng bản
var _t := 0.0
var _beat := 0.0


## Địa chỉ wifi của máy, tốt nhất đứng đầu. Bỏ mạng ảo và mạng 4G vì bạn bè không vào được qua đó.
static func homes() -> Array:
	var o: Array = []
	for f: Dictionary in IP.get_local_interfaces():
		var n := (str(f["name"]) + " " + str(f["friendly"])).to_lower()
		var skip := false
		for w: String in ["docker", "br-", "veth", "virtual", "vmware", "vbox", "tun", "tap", "rmnet", "ccmni", "pdp", "wsl", "loopback"]:
			skip = skip or n.contains(w)
		if skip:
			continue
		var good := 2 if n.contains("wlan") or n.contains("wi-fi") or n.contains("wifi") or n.begins_with("wl") or n.begins_with("ap") or n.begins_with("swlan") else 1
		for a: String in f["addresses"]:
			var p := a.split(".")
			if p.size() != 4:
				continue
			var inside := a.begins_with("192.168.") or a.begins_with("10.") or (p[0] == "172" and int(p[1]) >= 16 and int(p[1]) < 32)
			if inside:
				o.append([good * 10 + (2 if a.begins_with("192.168.") else 1), a])
	o.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	return o.map(func(x: Array) -> String: return x[1])


## Mã phòng là hai số cuối của địa chỉ gộp lại, nên chung wifi là tìm ra nhau, không cần máy chủ.
static func to_code(ip: String) -> String:
	var p := ip.split(".")
	return "%05d" % (int(p[2]) * 256 + int(p[3]))


static func from_code(c: String, mine: String) -> String:
	var p := mine.split(".")
	return "%s.%s.%d.%d" % [p[0], p[1], int(c) / 256, int(c) % 256]


func open() -> void:
	leave()
	var at := homes()
	if at.is_empty():
		news.emit("Máy chưa vào wifi nên chưa mở phòng được")
		return
	_net = ENetConnection.new()
	if _net.create_host_bound("*", port, 1, 2) != OK:
		_net = null
		news.emit("Không mở được phòng, hãy tắt hẳn game rồi mở lại")
		return
	host = true
	code = to_code(at[0])
	_go(OPEN)


func join(c: String) -> void:
	leave()
	var at := homes()
	if at.is_empty():
		news.emit("Máy chưa vào wifi nên chưa tìm phòng được")
		return
	if c.length() != 5 or not c.is_valid_int() or int(c) > 65535:
		news.emit("Mã phòng không đúng, mã gồm năm chữ số")
		return
	_net = ENetConnection.new()
	if _net.create_host(4, 2) != OK:
		_net = null
		news.emit("Không nối mạng được")
		return
	host = false
	code = c
	var tried := {}
	for ip: String in at.slice(0, 4):
		var to := from_code(c, ip)
		if not tried.has(to):
			tried[to] = true
			_net.connect_to_host(to, port, 2)
	_t = 0.0
	_go(SEEK)


func leave() -> void:
	if _peer != null and _peer.is_active():
		_peer.peer_disconnect()
		_net.flush()
	if _net != null:
		_net.destroy()
	_net = null
	_peer = null
	_met = false
	ready_me = false
	ready_you = false
	code = ""
	if state != OFF:
		_go(OFF)


func _go(s: int) -> void:
	state = s
	changed.emit()


func _exit_tree() -> void:
	leave()


func linked() -> bool:
	return state == ROOM and _met


func set_ready(on: bool) -> void:
	if not linked():
		return
	ready_me = on
	_send("san_sang", [on])
	changed.emit()
	_try_start()


## Chủ phòng thấy cả hai sẵn sàng thì cho vào trận.
func _try_start() -> void:
	if host and ready_me and ready_you:
		turn += 1
		_send("vao", [turn])
		_begin()


func _begin() -> void:
	ready_me = false
	ready_you = false
	quiet = 0.0
	duel.start_solo()
	changed.emit()


## Báo cho máy kia một việc vừa xảy ra trong trận.
func tell(kind: String, args: Array) -> void:
	if linked():
		_send(kind, args)


func _send(kind: String, args: Array) -> void:
	if _peer != null and _peer.is_active():
		_peer.send(1, var_to_bytes([turn, kind, args]), ENetPacketPeer.FLAG_RELIABLE)


func _process(dt: float) -> void:
	if _net == null:
		return
	while _net != null:
		var e: Array = _net.service()
		match e[0]:
			ENetConnection.EVENT_CONNECT:
				if _peer != null:
					(e[1] as ENetPacketPeer).peer_disconnect_now()
					continue
				_peer = e[1]
				_peer.set_timeout(32, 3000, 7000)
				quiet = 0.0
				_send("chao", [BAN])
			ENetConnection.EVENT_DISCONNECT:
				if e[1] == _peer:
					_lost()
			ENetConnection.EVENT_RECEIVE:
				if e[1] == _peer:
					_hear(_peer.get_packet(), e[3])
			_:
				break
	if state == SEEK:
		_t += dt
		if _t > GIVE_UP:
			leave()
			news.emit("Không thấy phòng. Kiểm tra lại mã và xem hai máy có chung wifi không")
	if not linked():
		return
	quiet += dt
	ping = int(_peer.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME))
	_beat -= dt
	if duel.solo and _beat <= 0.0:
		_beat = maxf(_beat + BEAT, 0.0)
		_peer.send(0, var_to_bytes([turn, Khach.pack(player)]), ENetPacketPeer.FLAG_UNRELIABLE_FRAGMENT)


func _lost() -> void:
	var met := _met
	_peer = null
	var was := host
	leave()
	if met:
		duel.rival_left()
		news.emit("Đối thủ đã rời phòng hoặc mất mạng")
	elif was:
		open()                         # người lạ hoặc khác bản vừa rời đi: mở lại phòng chờ tiếp


## Tin từ máy kia. Kiểm đúng kiểu rồi mới dùng, tin hỏng thì bỏ.
func _hear(raw: PackedByteArray, lane: int) -> void:
	var m: Variant = bytes_to_var(raw)
	if not m is Array or m.is_empty() or not m[0] is int:
		return
	quiet = 0.0
	if lane == 0:
		if m.size() == 2 and m[1] is PackedFloat32Array and m[0] == turn and duel.solo and duel.rival != null:
			duel.rival.take(m[1])
		return
	if m.size() != 3 or not m[1] is String or not m[2] is Array:
		return
	var a: Array = m[2]
	match m[1]:
		"chao":
			if not fit(a, "i"):
				return
			if a[0] != BAN:
				leave()
				news.emit("Hai máy đang cài hai bản khác nhau, hãy cài cùng một bản")
				return
			_met = true
			_go(ROOM)
			return
		"san_sang":
			if _met and fit(a, "b"):
				ready_you = a[0]
				changed.emit()
				_try_start()
			return
		"vao":
			if _met and not host and fit(a, "i"):
				turn = a[0]
				_begin()
			return
	if _met and m[0] == turn:
		duel.hear(m[1], a)


## Đúng số lượng và đúng kiểu: i số nguyên, f số, b đúng sai, v tọa độ, s chữ, c màu, a mảng.
static func fit(a: Array, kinds: String) -> bool:
	if a.size() != kinds.length():
		return false
	for i in a.size():
		var x: Variant = a[i]
		var ok := false
		match kinds[i]:
			"i": ok = x is int
			"f": ok = (x is float or x is int) and is_finite(x)
			"b": ok = x is bool
			"v": ok = x is Vector3 and x.is_finite() and x.length() < 2000.0
			"s": ok = (x is String or x is StringName) and str(x).length() < 40
			"c": ok = x is Color
			"a": ok = x is Array and x.size() < 4
		if not ok:
			return false
	return true
