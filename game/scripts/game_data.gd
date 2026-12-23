class_name GameData
## Mọi con số cân bằng game nằm ở đây: chỉnh ở file này để đổi độ mạnh, tốc độ, độ khó.

const PLAYER_SPEED := 215.0
const BOT_SPEED := 200.0
const BOT_COUNT := 5
const BOT_AIM_ERROR := 0.17      ## càng lớn bot bắn càng lệch
const PALM_DAMAGE := 9.0
const PALM_COOLDOWN := 0.45
const SKILL_COOLDOWN := {"kiem": 5.0, "holo": 6.5, "chuong": 6.0, "an": 5.5}
const DASH_COOLDOWN := 3.0
const BREAK_TIME := 2.5          ## số giây đứng yên để đột phá

## cost = linh thạch cần để đột phá LÊN cảnh giới kế tiếp
const REALMS := [
	{"name": "Luyện Khí", "hp": 150.0, "power": 1.0, "cost": 6, "color": Color("9fb8ad")},
	{"name": "Trúc Cơ", "hp": 190.0, "power": 1.2, "cost": 11, "color": Color("58c4dd")},
	{"name": "Kim Đan", "hp": 235.0, "power": 1.42, "cost": 17, "color": Color("f2c14e")},
	{"name": "Nguyên Anh", "hp": 290.0, "power": 1.7, "cost": 0, "color": Color("d98cff")},
]

const TREASURES := {"kiem": "Phi Kiếm", "holo": "Hồ Lô", "chuong": "Cổ Chung", "an": "Chưởng Ấn"}
const MANUALS := {"hoa": "Hỏa Quyết", "bang": "Băng Quyết", "loi": "Lôi Quyết"}
const ELEMENT_COLOR := {
	"": Color("e8e2cf"), "hoa": Color("ff7a3d"), "bang": Color("7fd8ff"), "loi": Color("c79bff"),
}

const SKILLS := {
	"kiem": ["Phi Kiếm Thuật", "Phóng 5 kiếm hình quạt"],
	"holo": ["Hấp Linh Thuật", "Hút địch vào một điểm"],
	"chuong": ["Hộ Thể Chung", "Đẩy lùi và tạo khiên"],
	"an": ["Đại Thủ Ấn", "Bàn tay lớn đẩy lùi địch"],
	"kiem+hoa": ["Hỏa Kiếm Trận", "Kiếm nổ lan, thiêu đốt"],
	"kiem+bang": ["Băng Kiếm Vũ", "Kiếm xuyên địch, làm chậm"],
	"kiem+loi": ["Lôi Kiếm Quyết", "Kiếm tự đuổi theo địch"],
	"holo+hoa": ["Phần Thiên Hỏa Hải", "Biển lửa cháy tại chỗ"],
	"holo+bang": ["Hàn Băng Vực", "Vùng băng làm chậm mạnh"],
	"holo+loi": ["Thiên Lôi Trận", "Sét đánh liên tục trong vùng"],
	"chuong+hoa": ["Liệt Diễm Chung", "Vòng lửa lan rộng quanh mình"],
	"chuong+bang": ["Huyền Băng Chung", "Đóng băng địch ở gần, có khiên"],
	"chuong+loi": ["Lôi Âm Chung", "Choáng địch, tăng tốc bản thân"],
	"an+hoa": ["Liệt Hỏa Chưởng", "Chưởng lửa nổ lan khi trúng"],
	"an+bang": ["Hàn Băng Chưởng", "Xuyên địch, đóng băng ngắn"],
	"an+loi": ["Chưởng Tâm Lôi", "Bay rất nhanh, gây choáng"],
}

## Kết giới: chờ -> thu nhỏ tới bán kính r; dps = sát thương mỗi giây khi đứng ngoài
const ZONES := [
	{"wait": 30.0, "shrink": 20.0, "r": 1050.0, "dps": 4.0},
	{"wait": 18.0, "shrink": 15.0, "r": 560.0, "dps": 6.0},
	{"wait": 14.0, "shrink": 14.0, "r": 240.0, "dps": 9.0},
	{"wait": 12.0, "shrink": 18.0, "r": 0.0, "dps": 14.0},
]

const BOT_NAMES := ["Trần Mặc Phong", "Mộ Dung Tuyết", "Lâm Thanh Hà", "Tống Vô Nhai", "Bạch Tử Du", "Cố Trường Minh", "Diệp Linh Chi"]


static func skill_key(treasure: String, manual: String) -> String:
	if treasure == "":
		return ""
	return treasure if manual == "" else treasure + "+" + manual


static func item_name(kind: String, id: String) -> String:
	if kind == "treasure":
		return TREASURES[id]
	return MANUALS[id]
