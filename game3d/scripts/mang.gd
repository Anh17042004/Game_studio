class_name Mang
extends Node
## Nối hai máy chung wifi để đấu tay đôi. Một máy mở phòng, máy kia nhập mã năm số.
## Mỗi máy tự giữ máu và chỗ đứng của người chơi trên máy đó, rồi báo cho máy kia vẽ theo (xem Khach).

signal changed
signal news(t: String)

enum {OFF, OPEN, SEEK, ROOM}
const PORT := 24646
const BAN := 3                     # hai máy phải cùng số này mới đấu được; đổi cách gửi tin thì tăng lên
const BEAT := 1.0 / 30.0
const GIVE_UP := 9.0               # tìm phòng quá chừng này giây thì thôi
const ASK := "BICANH?"             # khách hỏi: ai đang mở phòng mã này
const HERE := "BICANH!"            # chủ phòng đáp: tôi đây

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
var _ear: PacketPeerUDP            # dò nhau trong wifi khi máy không cho đọc địa chỉ của mình
var _call_t := 0.0
var _home := ""                    # địa chỉ máy này, rỗng là không đọc được
var _sweep := 0.0                  # đang hỏi lần lượt tới máy thứ mấy trong wifi
var _tried := {}                   # địa chỉ đã gõ cửa -> kết nối riêng của nó, nơi nào mở trước thì dùng
var _hush: Variant                 # Android: giữ cho máy không lọc mất tin gửi chung cả wifi
var blind := false                 # giả vờ không đọc được địa chỉ, để thử cách dò


## Mọi card mạng: cách của Godot trước, rồi cách của chính Android vì có máy chặn cách kia và trả về rỗng.
static func cards() -> Array:
	var o: Array = []
	for f: Dictionary in IP.get_local_interfaces():
		o.append(f)
	if OS.has_feature("android") and Engine.has_singleton("JavaClassWrapper"):
		var kind: Variant = Engine.get_singleton("JavaClassWrapper").wrap("java.net.NetworkInterface")
		var all: Variant = kind.getNetworkInterfaces() if kind != null else null
		var n := 0
		while all != null and n < 60 and all.hasMoreElements():
			n += 1
			var x: Variant = all.nextElement()
			var at: Variant = x.getInetAddresses() if x != null else null
			var l: Array = []
			while at != null and l.size() < 12 and at.hasMoreElements():
				l.append(str(at.nextElement().getHostAddress()))
			if x != null:
				o.append({"name": str(x.getName()), "friendly": "", "addresses": l})
	return o


## Địa chỉ wifi của máy, tốt nhất đứng đầu. Bỏ mạng ảo và mạng 4G vì bạn bè không vào được qua đó.
static func homes() -> Array:
	var o: Array = []
	var had := {}
	for f: Dictionary in cards():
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
			if inside and not had.has(a):
				had[a] = true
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
	var at := [] if blind else homes()
	_net = ENetConnection.new()
	if _net.create_host_bound("*", port, 1, 2) != OK:
		_net = null
		news.emit("Không mở được phòng, hãy tắt hẳn game rồi mở lại")
		return
	host = true
	code = to_code(at[0]) if not at.is_empty() else "%05d" % randi_range(1, 65535)
	_listen(port + 1)
	_go(OPEN)


func join(c: String) -> void:
	leave()
	if c.length() != 5 or not c.is_valid_int() or int(c) > 65535:
		news.emit("Mã phòng không đúng, mã gồm năm chữ số")
		return
	host = false
	code = c
	if not blind:
		for ip: String in homes().slice(0, 4):
			dial(from_code(c, ip))
	_listen(port + 2)
	_t = 0.0
	_go(SEEK)


func dial(ip: String) -> void:
	if _tried.has(ip) or _tried.size() >= 8:
		return
	var n := ENetConnection.new()
	if n.create_host(1, 2) == OK:
		_tried[ip] = n
		n.connect_to_host(ip, port, 2)


## Xem cửa nào vừa mở. Nơi đầu tiên trả lời là phòng cần vào, các nơi khác thì thôi gõ.
func _knock() -> void:
	for ip: String in _tried:
		var n: ENetConnection = _tried[ip]
		var e: Array = n.service()
		if e[0] == ENetConnection.EVENT_CONNECT:
			_net = n
			_tried.erase(ip)
			_drop_tries()
			_greet(e[1])
			return


func _drop_tries() -> void:
	for ip: String in _tried:
		(_tried[ip] as ENetConnection).destroy()
	_tried.clear()


func _greet(p: ENetPacketPeer) -> void:
	_peer = p
	_peer.set_timeout(32, 3000, 7000)
	quiet = 0.0
	_send("chao", [BAN])


## Mở tai nghe tin gửi chung trong wifi. Chủ phòng và khách đều vừa gọi vừa nghe, chỉ cần một chiều lọt là thấy nhau.
func _listen(on: int) -> void:
	_ear = PacketPeerUDP.new()
	_ear.set_broadcast_enabled(true)
	if _ear.bind(on, "0.0.0.0") != OK:
		_ear = null
		return
	_call_t = 0.0
	var at := [] if blind else homes()
	_home = "" if at.is_empty() else str(at[0])
	_sweep = 0.0
	if OS.has_feature("android") and Engine.has_singleton("AndroidRuntime") and _hush == null:
		var app: Variant = Engine.get_singleton("AndroidRuntime").getApplicationContext()
		var wifi: Variant = app.getSystemService("wifi") if app != null else null
		_hush = wifi.createMulticastLock("bicanh") if wifi != null else null
		if _hush != null:
			_hush.acquire()


func _deaf() -> void:
	if _ear != null:
		_ear.close()
	_ear = null
	if _hush != null:
		_hush.release()
	_hush = null


func _shout(ip: String, to: int, t: String) -> void:
	_ear.set_dest_address(ip, to)
	_ear.put_packet(t.to_ascii_buffer())


func _search(dt: float) -> void:
	while _ear != null and _ear.get_available_packet_count() > 0:
		var t := _ear.get_packet().get_string_from_ascii()
		var ip := _ear.get_packet_ip()
		if state == OPEN and t == ASK + code:
			_shout(ip, _ear.get_packet_port(), HERE + code)
		elif state == SEEK and t == HERE + code:
			dial(ip)
	if _ear == null or _net != null and state == SEEK:
		return
	var lead := _home.substr(0, _home.rfind(".") + 1)
	if state == SEEK and lead != "":       # có wifi chặn tin gửi chung: hỏi lần lượt từng máy, từ gần tới xa, rải đều cho khỏi khựng
		var was := int(_sweep)
		_sweep += dt * 60.0
		for i in range(was, mini(int(_sweep), 508)):
			var who := int(_home.get_slice(".", 3)) + (i / 2 + 1) * (1 if i % 2 == 0 else -1)
			if who > 0 and who < 255:
				_shout(lead + str(who), port + 1, ASK + code)
	_call_t -= dt
	if _call_t > 0.0:
		return
	_call_t = 0.5
	var word := (HERE if state == OPEN else ASK) + code
	var to := port + (2 if state == OPEN else 1)
	_shout("255.255.255.255", to, word)
	if lead != "":
		_shout(lead + "255", to, word)


func leave() -> void:
	_deaf()
	_drop_tries()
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
	if state == OFF:
		return
	if state == SEEK and _net == null:
		_knock()
	while _net != null:
		var e: Array = _net.service()
		match e[0]:
			ENetConnection.EVENT_CONNECT:
				if _peer != null:
					(e[1] as ENetPacketPeer).peer_disconnect_now()
					continue
				_greet(e[1])
			ENetConnection.EVENT_DISCONNECT:
				if e[1] == _peer:
					_lost()
			ENetConnection.EVENT_RECEIVE:
				if e[1] == _peer:
					_hear(_peer.get_packet(), e[3])
			_:
				break
	if state == OPEN or state == SEEK:
		_search(dt)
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
			_deaf()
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
