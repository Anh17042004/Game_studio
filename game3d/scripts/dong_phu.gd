class_name DongPhu
extends RefCounted
## Của để dành giữa các trận: linh thạch mang về được, đan phù mang theo, cơ duyên và y phục đã đổi. Lưu trong máy người chơi.

signal changed

const FILE := "user://dong_phu.cfg"
## Đan phù: dùng một lần, tự tiêu khi vào trận.
const PACK := {
	&"hoi_xuan": ["Hồi Xuân Đan", 30, "Máu xuống dưới 30% thì tự hồi 45%, một lần"],
	&"ho_than": ["Hộ Thân Phù", 25, "Đầu trận có hộ thể 90 trong 60 giây"],
	&"tu_khi": ["Tụ Khí Đan", 35, "Vào trận đã có sẵn hơn nửa tu vi Luyện Khí"],
	&"than_hanh": ["Thần Hành Phù", 20, "Chạy nhanh hơn trong 45 giây đầu"]}
## Cơ duyên: đổi một lần dùng mãi.
const LUCK := {
	&"tui": ["Túi Càn Khôn", 150, "Gục trong bí cảnh vẫn giữ được 60% linh thạch thay vì 30%"],
	&"nhan": ["Linh Nhãn", 120, "Thấy hướng chùm linh thạch gần nhất"]}
## Y phục: chỉ đổi màu áo, không thêm sức mạnh.
const ROBES := {
	&"bach": ["Bạch y", 0, Color.WHITE], &"thanh": ["Thanh y", 80, Color(0.50, 0.84, 0.78)], &"hong": ["Hồng y", 80, Color(0.96, 0.46, 0.44)],
	&"tu": ["Tử y", 80, Color(0.68, 0.55, 0.96)], &"kim": ["Kim y", 120, Color(1.0, 0.80, 0.42)]}

var stones := 0
var pack := {}                             # đan phù đang có: mỗi thứ nhiều nhất một
var owned := {}
var robe := &"bach"
var games := 0
var wins := 0
var exits := 0
var total := 0
var path := FILE


func fetch() -> void:
	var f := ConfigFile.new()
	if f.load(path) != OK:
		return
	stones = maxi(int(f.get_value("kho", "linh_thach", 0)), 0)
	total = maxi(int(f.get_value("kho", "tong", 0)), 0)
	games = maxi(int(f.get_value("so", "tran", 0)), 0)
	wins = maxi(int(f.get_value("so", "thang", 0)), 0)
	exits = maxi(int(f.get_value("so", "thoat", 0)), 0)
	for k: StringName in PACK:
		if f.get_value("dan", String(k), false):
			pack[k] = true
	for k: StringName in LUCK.keys() + ROBES.keys():
		if f.get_value("duyen", String(k), false):
			owned[k] = true
	var r := StringName(str(f.get_value("kho", "ao", "bach")))
	robe = r if ROBES.has(r) and has(r) else &"bach"


func keep() -> void:
	var f := ConfigFile.new()
	f.set_value("kho", "linh_thach", stones)
	f.set_value("kho", "tong", total)
	f.set_value("kho", "ao", String(robe))
	f.set_value("so", "tran", games)
	f.set_value("so", "thang", wins)
	f.set_value("so", "thoat", exits)
	for k: StringName in PACK:
		f.set_value("dan", String(k), pack.has(k))
	for k: StringName in LUCK.keys() + ROBES.keys():
		f.set_value("duyen", String(k), owned.has(k))
	f.save(path)
	changed.emit()


func has(k: StringName) -> bool:
	return owned.has(k) or pack.has(k) or (ROBES.has(k) and ROBES[k][1] == 0)


func cost(k: StringName) -> int:
	for d: Dictionary in [PACK, LUCK, ROBES]:
		if d.has(k):
			return d[k][1]
	return 0


## Đổi một món. Trả về câu báo cho người chơi.
func buy(k: StringName) -> String:
	if ROBES.has(k) and has(k):
		robe = k
		keep()
		return "Đã khoác " + ROBES[k][0]
	if has(k):
		return "Đã có sẵn rồi"
	var c := cost(k)
	if stones < c:
		return "Còn thiếu %d linh thạch" % (c - stones)
	stones -= c
	if PACK.has(k):
		pack[k] = true
	else:
		owned[k] = true
		if ROBES.has(k):
			robe = k
	keep()
	return "Đã đổi " + (PACK.get(k, LUCK.get(k, ROBES.get(k))) as Array)[0]


## Hết trận: how là 1 thắng, 2 thoát qua cổng, 0 gục. Trả về số linh thạch thật sự mang về.
func bank(found: int, how: int) -> int:
	var n := found
	if how == 0:
		n = floori(found * (0.6 if owned.has(&"tui") else 0.3))
	elif how == 1:
		n += 25
		wins += 1
	else:
		exits += 1
	games += 1
	stones += n
	total += n
	keep()
	return n


## Lấy đan phù ra dùng cho trận này.
func unpack() -> Dictionary:
	var had := pack
	pack = {}
	if not had.is_empty():
		keep()
	return had
