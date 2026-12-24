class_name Spells
extends Node3D
## Năm chiêu ngũ hành: mỗi hệ một hình dáng và một tác dụng riêng.

const LIST := {
	&"kim": {"name": "Canh Kim Kiếm Trận", "he": "Kim", "say": "Năm kiếm xuyên qua địch, phá nửa khiên", "icon": preload("res://ui/kim.svg"), "color": Color(1.0, 0.86, 0.55), "cd": 5.0, "reach": 26.0, "bot": [5.0, 21.0]},
	&"moc": {"name": "Vạn Mộc Chưởng", "he": "Mộc", "say": "Rễ cây trói chân địch, hút máu về mình", "icon": preload("res://ui/moc.svg"), "color": Color(0.62, 0.90, 0.45), "cd": 5.5, "reach": 19.0, "bot": [3.5, 16.0]},
	&"thuy": {"name": "Nạp Hải Hồ", "he": "Thủy", "say": "Hồ lô hút địch vào xoáy nước, làm chậm", "icon": preload("res://ui/thuy.svg"), "color": Color(0.50, 0.80, 1.0), "cd": 6.5, "reach": 18.0, "bot": [4.0, 16.0]},
	&"hoa": {"name": "Liệt Hỏa Chưởng", "he": "Hỏa", "say": "Nổ lan khi trúng, địch cháy ba giây", "icon": preload("res://ui/hoa.svg"), "color": Color(1.0, 0.55, 0.25), "cd": 5.5, "reach": 20.0, "bot": [4.0, 17.0]},
	&"tho": {"name": "Trấn Nhạc Chung", "he": "Thổ", "say": "Hất tung địch quanh mình, thêm khiên dày", "icon": preload("res://ui/tho.svg"), "color": Color(0.95, 0.74, 0.42), "cd": 6.5, "reach": 6.0, "bot": [0.0, 5.0]},
	&"cu_chuong": {"name": "Kình Thiên Cự Chưởng", "he": "Tuyệt kỹ", "say": "Bàn tay khổng lồ xuyên mây đè xuống", "icon": preload("res://ui/cu_chuong.svg"), "color": Color(1.0, 0.76, 0.36), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"thien_kiem": {"name": "Thiên Kiếm Giáng Thế", "he": "Tuyệt kỹ", "say": "Trăm kiếm tụ thành cự kiếm từ trời cắm xuống", "icon": preload("res://ui/thien_kiem.svg"), "color": Color(1.0, 0.88, 0.60), "cd": 30.0, "reach": 24.0, "bot": [0.0, 22.0], "ult": true},
	&"thanh_long": {"name": "Thanh Long Phá Thiên", "he": "Tuyệt kỹ", "say": "Rồng khổng lồ lượn trong mây giông, gầm rồi bổ nhào húc xuyên qua địch", "icon": preload("res://ui/thanh_long.svg"), "color": Color(0.50, 0.95, 0.92), "cd": 30.0, "reach": 21.0, "bot": [0.0, 20.0], "ult": true},
	&"phuong_hoang": {"name": "Phượng Hoàng Niết Bàn", "he": "Tuyệt kỹ", "say": "Phượng lửa lao xuống thành biển lửa, hồi máu cho mình", "icon": preload("res://ui/phuong_hoang.svg"), "color": Color(1.0, 0.56, 0.24), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"cuu_u": {"name": "Cửu U Thôn Thiên", "he": "Tuyệt kỹ", "say": "Hắc động nuốt cả vùng, quỷ thủ trồi lên níu chân", "icon": preload("res://ui/cuu_u.svg"), "color": Color(0.76, 0.50, 1.0), "cd": 30.0, "reach": 21.0, "bot": [0.0, 20.0], "ult": true},
	&"kim_than": {"name": "Kim Thân Pháp Tướng", "he": "Tuyệt kỹ", "say": "Hóa thân vàng khổng lồ vung kiếm chém dọc chiến trường", "icon": preload("res://ui/kim_than.svg"), "color": Color(1.0, 0.84, 0.48), "cd": 30.0, "reach": 28.0, "bot": [0.0, 20.0], "ult": true},
	&"bao_thap": {"name": "Trấn Yêu Bảo Tháp", "he": "Tuyệt kỹ", "say": "Tháp chín tầng giáng xuống, phù văn trấn áp cả vùng", "icon": preload("res://ui/bao_thap.svg"), "color": Color(1.0, 0.72, 0.42), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"pha_hieu": {"name": "Phá Hiểu Kiếm Quang", "he": "Quang", "say": "Đường kiếm sáng xuyên qua mọi địch, làm lộ vị trí", "icon": preload("res://ui/pha_hieu.svg"), "color": Color(1.00,0.88,0.55), "cd": 5.5, "reach": 26.0, "bot": [4.0,22.0]},
	&"kim_lien": {"name": "Kim Liên Hộ Thể", "he": "Quang", "say": "Ba đóa sen xoay quanh người, mỗi đóa đỡ một đòn", "icon": preload("res://ui/kim_lien.svg"), "color": Color(1.00,0.84,0.46), "cd": 9.0, "reach": 0.0, "bot": [0.0,14.0]},
	&"minh_vuong": {"name": "Minh Vương Ấn", "he": "Quang", "say": "Dán ấn sáng lên địch, đánh trúng lần nữa thì nổ", "icon": preload("res://ui/minh_vuong.svg"), "color": Color(1.00,0.78,0.38), "cd": 6.0, "reach": 24.0, "bot": [3.0,18.0]},
	&"quy_trao": {"name": "U Minh Quỷ Trảo", "he": "Ám", "say": "Tay quỷ trồi lên dưới chân, giữ địch lại", "icon": preload("res://ui/quy_trao.svg"), "color": Color(0.74,0.48,1.00), "cd": 6.5, "reach": 18.0, "bot": [2.0,16.0]},
	&"anh_phan": {"name": "Ảnh Phân Thân", "he": "Ám", "say": "Bóng đen vòng ra sau lưng địch chém một nhát", "icon": preload("res://ui/anh_phan.svg"), "color": Color(0.68,0.52,0.95), "cd": 7.0, "reach": 18.0, "bot": [1.0,14.0]},
	&"phe_hon": {"name": "Phệ Hồn Châu", "he": "Ám", "say": "Quả cầu đuổi theo địch, trúng thì hút máu về mình", "icon": preload("res://ui/phe_hon.svg"), "color": Color(0.80,0.44,1.00), "cd": 7.0, "reach": 26.0, "bot": [3.0,18.0]},
	&"loi_chi": {"name": "Độ Kiếp Lôi Chỉ", "he": "Lôi", "say": "Sét đánh ngay lập tức, nhảy qua ba địch", "icon": preload("res://ui/loi_chi.svg"), "color": Color(0.76,0.62,1.00), "cd": 6.0, "reach": 20.0, "bot": [2.0,18.0]},
	&"tieu_lien": {"name": "Tiểu Hỏa Liên", "he": "Hỏa", "say": "Đặt sen lửa xuống đất, địch lại gần thì nổ", "icon": preload("res://ui/tieu_lien.svg"), "color": Color(1.00,0.50,0.22), "cd": 6.5, "reach": 9.0, "bot": [0.0,10.0]},
	&"khoi_loi": {"name": "Khôi Lỗi Thuật", "he": "Khôi lỗi", "say": "Rối gỗ dụ bot đánh nhầm, vỡ thì nổ mảnh gỗ", "icon": preload("res://ui/khoi_loi.svg"), "color": Color(0.92,0.76,0.52), "cd": 10.0, "reach": 0.0, "bot": [2.0,14.0]},
	&"bach_ho": {"name": "Bạch Hổ Liệt Không", "he": "Tuyệt kỹ", "say": "Bạch hổ cao như núi hút mây trời, gầm trấn áp rồi vung vuốt xé trời", "icon": preload("res://ui/bach_ho.svg"), "color": Color(0.72,0.90,1.00), "cd": 30.0, "reach": 22.0, "bot": [0.0,19.0], "ult": true},
	&"huyen_vu": {"name": "Huyền Vũ Trấn Hải", "he": "Tuyệt kỹ", "say": "Rùa thần trồi lên, sóng lớn lan ra bốn phía, thêm khiên", "icon": preload("res://ui/huyen_vu.svg"), "color": Color(0.42,0.88,0.80), "cd": 30.0, "reach": 20.0, "bot": [0.0,16.0], "ult": true},
	&"con_bang": {"name": "Côn Bằng Phù Dao", "he": "Tuyệt kỹ", "say": "Cá lớn nhảy khỏi mây hóa chim, sải cánh thổi dạt cả vùng", "icon": preload("res://ui/con_bang.svg"), "color": Color(0.50,0.76,1.00), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"van_quy": {"name": "Vạn Quỷ Xuất Quan", "he": "Tuyệt kỹ", "say": "Cổng quỷ mở, âm binh tràn qua chiến trường", "icon": preload("res://ui/van_quy.svg"), "color": Color(0.70,0.46,1.00), "cd": 30.0, "reach": 27.0, "bot": [0.0,22.0], "ult": true},
	&"vinh_da": {"name": "Vĩnh Dạ Giáng Lâm", "he": "Tuyệt kỹ", "say": "Đêm đen phủ xuống quanh mình, móng vuốt vô hình cào địch", "icon": preload("res://ui/vinh_da.svg"), "color": Color(0.62,0.42,0.92), "cd": 30.0, "reach": 13.0, "bot": [0.0,11.0], "ult": true},
	&"huyet_nguyet": {"name": "Huyết Nguyệt Đồng Tế", "he": "Tuyệt kỹ", "say": "Trăng máu nối tơ các địch, một người đau thì cả đám cùng đau", "icon": preload("res://ui/huyet_nguyet.svg"), "color": Color(1.00,0.34,0.28), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"thien_nhan": {"name": "Thiên Nhãn Thẩm Phán", "he": "Tuyệt kỹ", "say": "Mắt vàng mở giữa mây, cột sáng đuổi theo một người", "icon": preload("res://ui/thien_nhan.svg"), "color": Color(1.00,0.80,0.40), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"dai_nhat": {"name": "Đại Nhật Lâm Trần", "he": "Tuyệt kỹ", "say": "Mặt trời hạ xuống thiêu đốt, nấp sau vật cản thì thoát", "icon": preload("res://ui/dai_nhat.svg"), "color": Color(1.00,0.62,0.26), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"lien_dai": {"name": "Liên Đài Phổ Độ", "he": "Tuyệt kỹ", "say": "Đài sen nở dưới chân: hồi máu, thêm khiên, gỡ khống chế", "icon": preload("res://ui/lien_dai.svg"), "color": Color(1.00,0.84,0.52), "cd": 30.0, "reach": 0.0, "bot": [0.0,18.0], "ult": true},
	&"son_ha": {"name": "Sơn Hà Đồ Quyển", "he": "Tuyệt kỹ", "say": "Cuộn tranh trải ngang trời, ba ngọn núi rơi ra khỏi tranh", "icon": preload("res://ui/son_ha.svg"), "color": Color(0.76,0.84,0.86), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"lo_dinh": {"name": "Vạn Tượng Lô Đỉnh", "he": "Tuyệt kỹ", "say": "Lò đan úp xuống nhốt địch, nung rồi nổ lửa ba màu", "icon": preload("res://ui/lo_dinh.svg"), "color": Color(1.00,0.66,0.34), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"loi_kiep": {"name": "Cửu Trọng Lôi Kiếp", "he": "Tuyệt kỹ", "say": "Chín tia sét đuổi theo địch, tia sau mạnh hơn tia trước", "icon": preload("res://ui/loi_kiep.svg"), "color": Color(0.76,0.58,1.00), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"hoa_lien": {"name": "Tam Sắc Hỏa Liên", "he": "Tuyệt kỹ", "say": "Sen lửa ba màu bay chậm, lặng một nhịp rồi nổ cực lớn", "icon": preload("res://ui/hoa_lien.svg"), "color": Color(1.00,0.56,0.36), "cd": 30.0, "reach": 20.0, "bot": [0.0,18.0], "ult": true},
	&"quang_am": {"name": "Nhất Niệm Quang Âm", "he": "Tuyệt kỹ", "say": "Thời gian đứng lại: địch và chiêu của địch bất động", "icon": preload("res://ui/quang_am.svg"), "color": Color(0.64,0.88,1.00), "cd": 30.0, "reach": 18.0, "bot": [0.0,17.0], "ult": true},
	&"tinh_ha": {"name": "Tinh Hà Trụy Địa", "he": "Tuyệt kỹ", "say": "Ngày hóa đêm sao, mười tám ngôi sao rơi xuống", "icon": preload("res://ui/tinh_ha.svg"), "color": Color(0.60,0.76,1.00), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"hoang_tuyen": {"name": "Hoàng Tuyền Nhất Kiếm", "he": "Tuyệt kỹ", "say": "Trời đất hóa tranh thủy mặc, một nét mực cắt ngang tất cả", "icon": preload("res://ui/hoang_tuyen.svg"), "color": Color(0.90,0.88,0.84), "cd": 30.0, "reach": 30.0, "bot": [0.0,24.0], "ult": true},
	&"phap_thien": {"name": "Pháp Thiên Tượng Địa", "he": "Tuyệt kỹ", "say": "Hóa thân cao mười bốn mét: đánh là nện, lướt là húc văng, nhảy là giậm trời", "icon": preload("res://ui/phap_thien.svg"), "color": Color(1.00,0.80,0.42), "cd": 30.0, "reach": 0.0, "bot": [0.0,9.0], "ult": true},
	&"tu_ly": {"name": "Tụ Lý Càn Khôn", "he": "Tuyệt kỹ", "say": "Tay áo mở ra giữa trời, bên trong là cả tinh không, hút địch và nuốt chiêu bay", "icon": preload("res://ui/tu_ly.svg"), "color": Color(0.62,0.74,1.00), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"tam_ton": {"name": "Tam Tôn Trấn Thế", "he": "Tuyệt kỹ", "say": "Pháp thân Tiên, Ma, Phật hiện sau lưng địch, lần lượt giáng một đấm", "icon": preload("res://ui/tam_ton.svg"), "color": Color(1.0,0.84,0.52), "cd": 32.0, "reach": 24.0, "bot": [0.0,22.0], "ult": true},
	&"kiem_loi": {"name": "Kiếm Dẫn Cửu Tiêu", "he": "Tuyệt kỹ", "say": "Giơ kiếm hút chín tầng sét trời, bổ xuống một nhát sét dài", "icon": preload("res://ui/kiem_loi.svg"), "color": Color(0.55,0.78,1.0), "cd": 28.0, "reach": 30.0, "bot": [0.0,28.0], "ult": true},
	&"khai_thien": {"name": "Nhất Kiếm Khai Thiên", "he": "Tuyệt kỹ", "say": "Một nhát chém tách đôi biển mây, cổng trời mở ra, thiên quang giáng xuống", "icon": preload("res://ui/khai_thien.svg"), "color": Color(1.0,0.80,0.42), "cd": 32.0, "reach": 34.0, "bot": [0.0,30.0], "ult": true},
	&"luan_hoi": {"name": "Luân Hồi Quyền", "he": "Tuyệt kỹ", "say": "Sáu cõi luân hồi xếp thành đường hầm, một đấm phá nát từng cõi", "icon": preload("res://ui/luan_hoi.svg"), "color": Color(1.0,0.62,0.30), "cd": 28.0, "reach": 28.0, "bot": [0.0,26.0], "ult": true},
	&"tam_the": {"name": "Tam Thế Thân", "he": "Tuyệt kỹ", "say": "Bản thân quá khứ và tương lai bước ra từ gương thời gian, ba đời cùng chém", "icon": preload("res://ui/tam_the.svg"), "color": Color(0.72,0.84,1.0), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"phien_thien": {"name": "Phiên Thiên Ấn", "he": "Tuyệt kỹ", "say": "Ấn ngọc lớn bằng quả núi, lật úp giữa trời rồi nện xuống", "icon": preload("res://ui/phien_thien.svg"), "color": Color(0.50,0.95,0.70), "cd": 30.0, "reach": 24.0, "bot": [0.0,22.0], "ult": true},
	&"van_kiem": {"name": "Vạn Kiếm Triều Tông", "he": "Tuyệt kỹ", "say": "Vạn kiếm mọc từ đất, đổ thành sông kiếm rồi trút xuống thành rừng kiếm", "icon": preload("res://ui/van_kiem.svg"), "color": Color(0.60,0.86,1.0), "cd": 30.0, "reach": 24.0, "bot": [0.0,22.0], "ult": true},
	&"ho_phong": {"name": "Hô Phong Hoán Vũ", "he": "Tuyệt kỹ", "say": "Mưa bão trút xuống, ba vòi rồng càn quét, sét đánh", "icon": preload("res://ui/ho_phong.svg"), "color": Color(0.62,0.84,0.95), "cd": 30.0, "reach": 22.0, "bot": [0.0,20.0], "ult": true},
	&"suc_dia": {"name": "Súc Địa Thành Thốn", "he": "Không gian", "say": "Đất co lại dưới chân, một bước hiện ra sau lưng địch", "icon": preload("res://ui/suc_dia.svg"), "color": Color(1.00,0.86,0.56), "cd": 7.0, "reach": 18.0, "bot": [4.0,17.0]},
	&"dinh_than": {"name": "Định Thân Thuật", "he": "Bùa chú", "say": "Một lá bùa vàng dán trán, địch đứng im như tượng", "icon": preload("res://ui/dinh_than.svg"), "color": Color(1.0, 0.76, 0.32), "cd": 11.0, "reach": 20.0, "bot": [3.0, 18.0]},
	&"hoan_vi": {"name": "Di Hình Hoán Vị", "he": "Không gian", "say": "Đổi chỗ với địch, chỗ cũ của mình nổ tung dưới chân nó", "icon": preload("res://ui/hoan_vi.svg"), "color": Color(0.60, 0.54, 1.0), "cd": 11.0, "reach": 20.0, "bot": [5.0, 20.0]},
	&"phi_sa": {"name": "Phi Sa Tẩu Thạch", "he": "Phong", "say": "Cát bay đá chạy quét thẳng về trước, che mờ mắt địch", "icon": preload("res://ui/phi_sa.svg"), "color": Color(0.94, 0.76, 0.44), "cd": 9.0, "reach": 18.0, "bot": [2.0, 15.0]},
	&"tam_muoi": {"name": "Tam Muội Chân Hỏa", "he": "Hỏa", "say": "Phun chân hỏa từ miệng, càng dính lâu càng cháy", "icon": preload("res://ui/tam_muoi.svg"), "color": Color(1.0, 0.50, 0.24), "cd": 8.0, "reach": 10.0, "bot": [0.0, 8.5]},
	&"chi_dia": {"name": "Chỉ Địa Thành Cương", "he": "Kim", "say": "Chỉ tay xuống đất, đất hóa thép, gai mọc giữ chân địch", "icon": preload("res://ui/chi_dia.svg"), "color": Color(0.72, 0.80, 0.90), "cd": 9.0, "reach": 17.0, "bot": [3.0, 16.0]},
	&"dinh_hai": {"name": "Định Hải Thần Châu", "he": "Thủy", "say": "Sáu viên thần châu lần lượt nện xuống, viên cuối nặng nhất", "icon": preload("res://ui/dinh_hai.svg"), "color": Color(0.45, 0.82, 1.0), "cd": 8.0, "reach": 20.0, "bot": [3.0, 18.0]},
	&"khon_tien": {"name": "Khổn Tiên Thằng", "he": "Pháp bảo", "say": "Dây vàng tự tìm người, quấn chặt không cho chạy", "icon": preload("res://ui/khon_tien.svg"), "color": Color(1.0, 0.80, 0.36), "cd": 10.0, "reach": 20.0, "bot": [3.0, 17.0]},
	&"hon_lang": {"name": "Hỗn Thiên Lăng", "he": "Pháp bảo", "say": "Lụa đỏ quét ngang rồi kéo địch về sát mình", "icon": preload("res://ui/hon_lang.svg"), "color": Color(1.0, 0.32, 0.24), "cd": 9.0, "reach": 8.0, "bot": [1.0, 7.5]},
	&"tram_tien": {"name": "Trảm Tiên Phi Đao", "he": "Pháp bảo", "say": "Hồ lô mở miệng, bạch quang chém cổ; địch yếu máu đau thêm một nửa", "icon": preload("res://ui/tram_tien.svg"), "color": Color(0.88, 0.95, 1.0), "cd": 10.0, "reach": 24.0, "bot": [3.0, 22.0]},
	&"loi_duc": {"name": "Lôi Dực", "he": "Lôi", "say": "Mọc cánh sét lao xuyên địch, chạy nhanh thêm bốn giây", "icon": preload("res://ui/loi_duc.svg"), "color": Color(0.62, 0.72, 1.0), "cd": 9.0, "reach": 14.0, "bot": [3.0, 13.0]},
	&"nhien_huyet": {"name": "Nhiên Huyết Quyết", "he": "Huyết", "say": "Đốt một phần máu mình: chấn văng địch, sáu giây đánh đau hơn", "icon": preload("res://ui/nhien_huyet.svg"), "color": Color(1.0, 0.24, 0.18), "cd": 12.0, "reach": 4.5, "bot": [0.0, 4.0]},
	&"nguyen_than": {"name": "Nguyên Thần Xuất Khiếu", "he": "Hồn", "say": "Nguyên thần rời xác bay tới đánh ba chưởng rồi mang sinh khí về", "icon": preload("res://ui/nguyen_than.svg"), "color": Color(1.0, 0.82, 0.44), "cd": 11.0, "reach": 22.0, "bot": [4.0, 20.0]},
	&"van_tinh": {"name": "Vạn Tinh Triều Bái", "he": "Tuyệt kỹ", "say": "Giữ nút 1, 3 hoặc 5 giây rồi thả: vạn sao hội tụ, hai giây sau cột sáng giáng", "icon": preload("res://ui/van_tinh.svg"), "color": Color(0.56,0.78,1.0), "cd": 34.0, "reach": 24.0, "bot": [6.0,22.0], "ult": true},
	&"diet_chi": {"name": "Diệt Thế Nhất Chỉ", "he": "Tuyệt kỹ", "say": "Ngón tay khổng lồ chọc thủng tầng mây, ấn xuống rồi xoáy nghiền", "icon": preload("res://ui/diet_chi.svg"), "color": Color(0.74, 0.42, 1.0), "cd": 26.0, "reach": 24.0, "bot": [0.0, 22.0], "ult": true},
	&"ngu_chi": {"name": "Ngũ Chỉ Sơn", "he": "Tuyệt kỹ", "say": "Năm ngọn núi trồi lên như bàn tay, khép lại giam địch dưới đạo bùa trấn", "icon": preload("res://ui/ngu_chi.svg"), "color": Color(1.0, 0.74, 0.34), "cd": 26.0, "reach": 24.0, "bot": [0.0, 20.0], "ult": true},
	&"tu_tuyet": {"name": "Tứ Tuyệt Kiếm Trận", "he": "Tuyệt kỹ", "say": "Bốn cự kiếm trấn bốn cửa, kiếm khí quét ngang dọc trong trận", "icon": preload("res://ui/tu_tuyet.svg"), "color": Color(1.0, 0.46, 0.40), "cd": 26.0, "reach": 24.0, "bot": [0.0, 20.0], "ult": true},
	&"am_duong": {"name": "Thái Cực Đồ", "he": "Tuyệt kỹ", "say": "Đồ âm dương trải dưới chân: chiêu địch bay vào thì tan, ai đứng trong bị cuốn và mài mòn", "icon": preload("res://ui/am_duong.svg"), "color": Color(0.92, 0.90, 0.80), "cd": 26.0, "reach": 10.0, "bot": [0.0, 8.0], "ult": true},
	&"bich_hai": {"name": "Bích Hải Minh Nguyệt", "he": "Tuyệt kỹ", "say": "Sân hóa biển đêm, trăng mọc, ba lớp sóng dâng quét về trước", "icon": preload("res://ui/bich_hai.svg"), "color": Color(0.46, 0.84, 1.0), "cd": 26.0, "reach": 24.0, "bot": [0.0, 20.0], "ult": true},
	&"kim_giao": {"name": "Kim Giao Tiễn", "he": "Tuyệt kỹ", "say": "Hai giao long vàng quấn thành cặp kéo, sập lại cắt ngang cả sân", "icon": preload("res://ui/kim_giao.svg"), "color": Color(1.0, 0.78, 0.36), "cd": 26.0, "reach": 28.0, "bot": [0.0, 26.0], "ult": true},
	&"hoang_ha": {"name": "Cửu Khúc Hoàng Hà", "he": "Tuyệt kỹ", "say": "Sông vàng từ trời đổ xuống, uốn chín khúc giam địch rồi cùng dâng", "icon": preload("res://ui/hoang_ha.svg"), "color": Color(1.0, 0.74, 0.38), "cd": 26.0, "reach": 24.0, "bot": [0.0, 20.0], "ult": true},
	&"that_tien": {"name": "Đinh Đầu Thất Tiễn", "he": "Tuyệt kỹ", "say": "Hư ảnh địch hiện khổng lồ, bảy mũi tên nguyền lần lượt ghim vào ảnh", "icon": preload("res://ui/that_tien.svg"), "color": Color(1.0, 0.28, 0.24), "cd": 26.0, "reach": 24.0, "bot": [0.0, 22.0], "ult": true},
	&"tat_dau": {"name": "Tát Đậu Thành Binh", "he": "Tuyệt kỹ", "say": "Vãi nắm đậu vàng mọc thành sáu lính một tướng đi chém địch", "icon": preload("res://ui/tat_dau.svg"), "color": Color(1.0, 0.82, 0.42), "cd": 26.0, "reach": 24.0, "bot": [0.0, 20.0], "ult": true},
	&"cuu_long": {"name": "Cửu Long Lạp Cung", "he": "Tuyệt kỹ", "say": "Chín rồng kéo cung điện trời ngang qua chiến trường, xích đứt thì cả tòa cung rơi xuống", "icon": preload("res://ui/cuu_long.svg"), "color": Color(1.0, 0.80, 0.42), "cd": 30.0, "reach": 24.0, "bot": [0.0, 22.0], "ult": true},
	&"cuu_trung": {"name": "Thiên Khuynh Cửu Trùng", "he": "Tuyệt kỹ", "say": "Trời nghiêng, chín tầng trời lần lượt sập xuống chồng thành tháp, tầng thứ chín nện thì nổ tung", "icon": preload("res://ui/cuu_trung.svg"), "color": Color(0.62, 0.84, 1.0), "cd": 29.0, "reach": 24.0, "bot": [0.0, 22.0], "ult": true},
	&"toai_kinh": {"name": "Thương Khung Toái Kính", "he": "Tuyệt kỹ", "say": "Bầu trời nứt vỡ như gương, mảnh trời rơi như mưa, để lại vết rách không gian quăng người chạm vào đi chỗ khác", "icon": preload("res://ui/toai_kinh.svg"), "color": Color(0.74, 0.92, 1.0), "cd": 29.0, "reach": 24.0, "bot": [0.0, 22.0], "ult": true},
	&"chuc_long": {"name": "Chúc Long Khai Mục", "he": "Tuyệt kỹ", "say": "Rồng đỏ quấn kín trời: mở mắt thì sáng lòa đốt người, nhắm mắt thì đêm đen. Quay lưng hoặc núp dưới mái thì không bị đốt", "icon": preload("res://ui/chuc_long.svg"), "color": Color(1.0, 0.46, 0.24), "cd": 30.0, "reach": 24.0, "bot": [0.0, 22.0], "ult": true},
	&"cot_son": {"name": "Cốt Sơn Huyết Táng", "he": "Tuyệt kỹ", "say": "Xương sườn cự thú trồi lên khép thành lồng, gai xương đâm từng đợt rồi cả lồng siết lại. Lướt thì lọt qua kẽ xương", "icon": preload("res://ui/cot_son.svg"), "color": Color(1.0, 0.40, 0.34), "cd": 28.0, "reach": 24.0, "bot": [0.0, 22.0], "ult": true},
	&"nguyen_tu": {"name": "Nguyên Từ Sơn", "he": "Tuyệt kỹ", "say": "Núi quặng từ treo giữa trời, kéo người đang bay rơi xuống rồi nện", "icon": preload("res://ui/nguyen_tu.svg"), "color": Color(0.78, 0.68, 1.0), "cd": 26.0, "reach": 24.0, "bot": [0.0, 22.0], "ult": true},
	&"than_ngoai": {"name": "Thân Ngoại Hóa Thân", "he": "Tuyệt kỹ", "say": "Tám hóa thân vây chém xuyên tâm, rồi nhập làm một pháp thân khổng lồ bổ xuống", "icon": preload("res://ui/than_ngoai.svg"), "color": Color(0.66, 0.90, 1.0), "cd": 26.0, "reach": 24.0, "bot": [0.0, 20.0], "ult": true},
	&"kim_dau": {"name": "Hỗn Nguyên Kim Đấu", "he": "Tuyệt kỹ", "say": "Chậu vàng úp xuống nhốt địch, khóa chiêu ba giây rưỡi rồi lật lên nổ", "icon": preload("res://ui/kim_dau.svg"), "color": Color(1.0, 0.80, 0.40), "cd": 26.0, "reach": 24.0, "bot": [0.0, 20.0], "ult": true},
	&"tam_dau": {"name": "Tam Đầu Lục Tí", "he": "Tuyệt kỹ", "say": "Pháp tướng ba đầu sáu tay theo sau chín giây, mình chém một nó chém ba", "icon": preload("res://ui/tam_dau.svg"), "color": Color(1.0, 0.76, 0.36), "cd": 26.0, "reach": 9.0, "bot": [0.0, 7.0], "ult": true},
	&"kiem_ti": {"name": "Kiếm Ti Thiên La", "he": "Tuyệt kỹ", "say": "Mười hai phi kiếm giăng tơ thành lồng trời rồi siết vào giữa", "icon": preload("res://ui/kiem_ti.svg"), "color": Color(0.60, 0.86, 1.0), "cd": 26.0, "reach": 24.0, "bot": [0.0, 20.0], "ult": true},
	&"tuy_tien": {"name": "Túy Tiên Chú", "he": "Tuyệt kỹ", "say": "Đổi một phần máu: hồ lô khổng lồ đổ rượu tiên, bén lửa cháy cả sân", "icon": preload("res://ui/tuy_tien.svg"), "color": Color(1.0, 0.68, 0.34), "cd": 26.0, "reach": 24.0, "bot": [0.0, 20.0], "ult": true},
	# hợp kỹ: không có trong bảng chọn, chỉ hiện ra khi tung liền hai tuyệt kỹ thành cặp (xem HopKy)
	&"long_phung": {"name": "Long Phượng Trình Tường", "he": "Hợp kỹ", "say": "Rồng phượng quấn nhau lao xuống", "icon": preload("res://ui/phuong_hoang.svg"), "color": Color(1.0, 0.84, 0.46), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"thao_thiet": {"name": "Thao Thiết Thôn Thiên", "he": "Tuyệt kỹ", "say": "Hung thú thò đầu từ trời, hút tất cả vào miệng, nhai rồi phun xuống", "icon": preload("res://ui/thao_thiet.svg"), "color": Color(1.0, 0.55, 0.24), "cd": 32.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"cu_than": {"name": "Cự Thần Trảm Thiên", "he": "Hợp kỹ", "say": "Cự thần rút thần kiếm khỏi mây, bổ dọc cả sân", "icon": preload("res://ui/thien_kiem.svg"), "color": Color(1.0, 0.76, 0.36), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"quy_khu": {"name": "Vạn Kiếm Quy Khư", "he": "Hợp kỹ", "say": "Hắc động nuốt vạn kiếm rồi phun ra bão kiếm đen", "icon": preload("res://ui/van_kiem.svg"), "color": Color(0.70, 0.45, 1.0), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"van_co": {"name": "Vạn Cổ Nhất Sát", "he": "Hợp kỹ", "say": "Thời gian đứng lại, ba đời lần lượt chém, vết chém nổ cùng lúc", "icon": preload("res://ui/tam_the.svg"), "color": Color(0.72, 0.86, 1.0), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"quy_trieu": {"name": "Quỷ Đế Lâm Triều", "he": "Hợp kỹ", "say": "Đêm phủ, đoàn quỷ rạp mình, Quỷ Đế cao bằng núi giáng tay", "icon": preload("res://ui/van_quy.svg"), "color": Color(0.60, 0.36, 1.0), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"hop_chuong": {"name": "Tam Tôn Hợp Chưởng", "he": "Hợp kỹ", "say": "Tay Tiên, tay Ma ép hai bên, tay Phật úp từ trên trời", "icon": preload("res://ui/tam_ton.svg"), "color": Color(1.0, 0.76, 0.34), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"pha_mon": {"name": "Lôi Kiếm Phá Thiên Môn", "he": "Hợp kỹ", "say": "Kiếm sét chém toác trời, sét từ cổng trời đổ dọc đường kiếm", "icon": preload("res://ui/kiem_loi.svg"), "color": Color(0.62, 0.80, 1.0), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"do_hai": {"name": "Côn Bằng Độ Tinh Hải", "he": "Hợp kỹ", "say": "Côn vượt biển sao hóa Bằng, mỗi nhịp cánh một trận mưa sao", "icon": preload("res://ui/con_bang.svg"), "color": Color(0.50, 0.74, 1.0), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"ho_huyen": {"name": "Hổ Khiếu Huyền Minh", "he": "Hợp kỹ", "say": "Sóng Huyền Vũ đông thành rừng băng, Bạch Hổ từ mây đập nát", "icon": preload("res://ui/bach_ho.svg"), "color": Color(0.66, 0.88, 1.0), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"son_an": {"name": "Sơn Hà Nhất Ấn", "he": "Hợp kỹ", "say": "Năm ngọn núi rời tranh, đúc thành một quả ấn nện xuống", "icon": preload("res://ui/phien_thien.svg"), "color": Color(0.62, 1.0, 0.76), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"dinh_lien": {"name": "Đỉnh Luyện Hỏa Liên", "he": "Hợp kỹ", "say": "Lò đan úp xuống nhốt địch, sen lửa nở trong lòng thổi bay cả lò", "icon": preload("res://ui/lo_dinh.svg"), "color": Color(1.0, 0.62, 0.28), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"luc_hoang": {"name": "Lục Đạo Hoàng Tuyền", "he": "Hợp kỹ", "say": "Sông Vong Xuyên vắt ngang trời, kéo hồn địch qua sáu cõi luân hồi", "icon": preload("res://ui/hoang_tuyen.svg"), "color": Color(0.72, 0.66, 1.0), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"nhan_nguc": {"name": "Thiên Nhãn Trấn Ngục", "he": "Hợp kỹ", "say": "Tháp nhốt địch, mắt trời trên đỉnh chiếu xuyên chín tầng", "icon": preload("res://ui/bao_thap.svg"), "color": Color(1.0, 0.76, 0.34), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"toa_lien": {"name": "Kim Thân Tọa Liên", "he": "Hợp kỹ", "say": "Kim thân trên đài sen che chở, hồi máu, rồi giáng một chưởng", "icon": preload("res://ui/kim_than.svg"), "color": Color(1.0, 0.80, 0.40), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"tay_sao": {"name": "Tụ Lý Tinh Không", "he": "Hợp kỹ", "say": "Tay áo hút địch vào tinh không, vạn sao hội tụ bắn xuống", "icon": preload("res://ui/tu_ly.svg"), "color": Color(0.56, 0.76, 1.0), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"nhat_thuc": {"name": "Nhật Nguyệt Vô Quang", "he": "Hợp kỹ", "say": "Trăng máu nuốt mặt trời, vành nhật thực giáng xuống", "icon": preload("res://ui/huyet_nguyet.svg"), "color": Color(1.0, 0.42, 0.28), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
	&"loi_bao": {"name": "Lôi Phong Diệt Thế", "he": "Hợp kỹ", "say": "Bão và thiên kiếp nhập thành lốc sét", "icon": preload("res://ui/loi_kiep.svg"), "color": Color(0.78, 0.66, 1.0), "cd": 30.0, "reach": 22.0, "bot": [0.0, 20.0], "ult": true},
}
const ORDER: Array[StringName] = [&"kim", &"moc", &"thuy", &"hoa", &"tho", &"pha_hieu", &"kim_lien", &"minh_vuong", &"quy_trao", &"anh_phan", &"phe_hon", &"loi_chi", &"tieu_lien", &"khoi_loi", &"suc_dia", &"dinh_than", &"hoan_vi", &"phi_sa", &"tam_muoi", &"chi_dia", &"dinh_hai", &"khon_tien", &"hon_lang", &"tram_tien", &"loi_duc", &"nhien_huyet", &"nguyen_than", &"cu_chuong", &"thien_kiem", &"thanh_long", &"phuong_hoang", &"cuu_u", &"kim_than", &"bao_thap", &"bach_ho", &"huyen_vu", &"con_bang", &"van_quy", &"vinh_da", &"huyet_nguyet", &"thien_nhan", &"dai_nhat", &"lien_dai", &"son_ha", &"lo_dinh", &"loi_kiep", &"hoa_lien", &"quang_am", &"tinh_ha", &"hoang_tuyen", &"phap_thien", &"tu_ly", &"ho_phong", &"van_kiem", &"tam_ton", &"kiem_loi", &"khai_thien", &"luan_hoi", &"tam_the", &"phien_thien", &"van_tinh", &"thao_thiet", &"diet_chi", &"ngu_chi", &"tu_tuyet", &"am_duong", &"bich_hai", &"kim_giao", &"hoang_ha", &"that_tien", &"tat_dau", &"nguyen_tu", &"cuu_long", &"cuu_trung", &"toai_kinh", &"chuc_long", &"cot_son", &"than_ngoai", &"kim_dau", &"tam_dau", &"kiem_ti", &"tuy_tien"]
const JADES: Array[StringName] = [&"kim", &"moc", &"thuy", &"hoa", &"tho", &"cu_chuong", &"thien_kiem", &"thanh_long", &"phuong_hoang", &"cuu_u", &"kim_than", &"bao_thap"]
const POOL := 5.0                  # bán kính xoáy nước
const BELL := 6.0                  # bán kính tiếng chuông
const SHIELD := 70.0

var arena: Arena
var ults := Ults.new()
var dao := Dao.new()
var phap := Phap.new()
var phap_b := PhapB.new()
var tuyet_b := TuyetB.new()
var tuyet_c := TuyetC.new()
var tuyet_d := TuyetD.new()
var tuyet_e := TuyetE.new()
var than := ThanThong.new()
var quyet := KiemQuyet.new()
var tinh := VanTinh.new()
var hop := HopKy.new()
var nhat := NhatNguyet.new()
var thao := ThaoThiet.new()
var hop_a := HopA.new()
var hop_b := HopB.new()
var hop_c := HopC.new()
var hop_d := HopD.new()
var clash := DauChieu.new()
var act := 0                       # số thứ tự lần tung chiêu, mọi hiệu ứng của một lần tung mang cùng số
var cap := 420                     # số hạt tối đa, giảm theo mức đồ họa
var _live: Array[Dictionary] = []
var _burn: Array[Dictionary] = []
var _now := 0.0
var _sear := {}                    # ai vừa bị phần chưa tan của chiêu nào đốt, tới lúc nào mới đốt tiếp
var _shells := {}                  # người có khiên -> khối chuông mờ
var _bits: MultiMesh
var _b: Array[Dictionary] = []
var _lamps: Array[OmniLight3D] = []
var _noise: ImageTexture
var _cells: ImageTexture
var _mats := {}
var _meshes := {}
var _bark: StandardMaterial3D
var _stone: StandardMaterial3D


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var f := FastNoiseLite.new()
	f.seed = 3
	f.frequency = 0.022
	f.fractal_octaves = 4
	_noise = _bake(f, false)
	f.noise_type = FastNoiseLite.TYPE_CELLULAR
	f.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	f.fractal_octaves = 1
	f.frequency = 0.03
	_cells = _bake(f, true)
	for k: Array in [["khi", "khi"], ["lua", "hoa_chuong"], ["tran", "kiem_tran"], ["duoi", "duoi"], ["chuong", "chuong"], ["khien", "chuong"], ["voi", "nuoc_xoay"], ["ao", "nuoc_xoay"], ["nut", "vet_dat"], ["sem", "vet_dat"], ["cu", "cu_chuong"], ["cu_kiem", "cu_kiem"], ["may", "may_xoay"], ["bao", "bao_truoc"], ["dau", "dau_tay"]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/%s.gdshader" % k[1])
		m.set_shader_parameter("noise", _noise)
		m.set_shader_parameter("cells", _cells)
		_mats[k[0]] = m
	(_mats["khien"] as ShaderMaterial).set_shader_parameter("thin", 1.0)
	(_mats["voi"] as ShaderMaterial).set_shader_parameter("funnel", 1.0)
	(_mats["sem"] as ShaderMaterial).set_shader_parameter("kind", 1.0)
	for k: Array in [["vang", Color(1.0, 0.74, 0.34), 0.85], ["la", Color(0.35, 0.85, 0.20), 0.20]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/spirit.gdshader")
		m.set_shader_parameter("tint", k[1])
		m.set_shader_parameter("power", k[2])
		_mats[k[0]] = m
	_bark = _solid("bark_brown_02", 1.6, Color(0.80, 0.80, 0.68))
	_stone = _solid("rock_face_03", 0.8, Color(0.84, 0.95, 1.10))
	_build_meshes()
	(_mats["dau"] as ShaderMaterial).set_shader_parameter("print_tex", _bake_print())
	ults.setup(self)
	dao.setup(self)
	phap.setup(self)
	than.setup(self)
	phap_b.setup(self)
	quyet.setup(self)
	tinh.setup(self)
	hop.setup(self)
	nhat.setup(self)
	thao.setup(self)
	hop_a.setup(self)
	hop_b.setup(self)
	hop_c.setup(self)
	hop_d.setup(self)
	tuyet_b.setup(self)
	tuyet_c.setup(self)
	tuyet_d.setup(self)
	tuyet_e.setup(self)
	clash.setup(self)
	var q := QuadMesh.new()
	q.material = _mats["khi"]
	_bits = MultiMesh.new()
	_bits.transform_format = MultiMesh.TRANSFORM_3D
	_bits.use_colors = true
	_bits.use_custom_data = true
	_bits.mesh = q
	_bits.instance_count = cap
	_bits.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _bits
	mi.custom_aabb = AABB(Vector3(-120, -20, -120), Vector3(240, 90, 240))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	for i in 2:
		var l := OmniLight3D.new()
		l.visible = false
		l.omni_range = 9.0
		l.shadow_enabled = false
		add_child(l)
		_lamps.append(l)


func _bake(f: FastNoiseLite, raw: bool) -> ImageTexture:
	var im := f.get_seamless_image(256, 256, false, false, 0.12, true)
	if raw:
		im.convert(Image.FORMAT_RGB8)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _solid(n: String, tile: float, c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(Arena.ENV + "tex/%s_diffuse.jpg" % n)
	m.albedo_color = c
	m.normal_enabled = true
	m.normal_texture = load(Arena.ENV + "tex/%s_nor_gl.jpg" % n)
	m.normal_scale = 1.4
	m.roughness = 0.9
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * tile
	return m


# ---------- dựng khối ----------

## Khối tròn xoay từ các vành [bán kính, cao], theo thứ tự từ dưới lên.
func _lathe(rows: Array, n := 40) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in rows.size():
		for i in n + 1:
			var a := TAU * i / n
			st.set_uv(Vector2(float(i) / n, float(r) / (rows.size() - 1)))
			st.add_vertex(Vector3(sin(a) * rows[r][0], rows[r][1], cos(a) * rows[r][0]))
	for r in rows.size() - 1:
		for i in n:
			var o := r * (n + 1) + i
			for j: int in [o, o + n + 1, o + n + 2, o, o + n + 2, o + 1]:
				st.add_index(j)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


## Ống cong thon dần chạy qua các điểm.
func _tube(st: SurfaceTool, pts: PackedVector3Array, rad: PackedFloat32Array, base: int, n := 7) -> int:
	for i in pts.size():
		var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var x := d.cross(Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.UP).normalized()
		var y := d.cross(x)
		for k in n + 1:
			var a := TAU * k / n
			var o := x * cos(a) + y * sin(a)
			st.set_normal(o)
			st.set_uv(Vector2(float(k) / n, float(i) / pts.size()))
			st.add_vertex(pts[i] + o * rad[i] * (1.0 + 0.22 * sin(k * 2.7 + i * 1.3)))
	for i in pts.size() - 1:
		for k in n:
			var o := base + i * (n + 1) + k
			for j: int in [o, o + n + 1, o + n + 2, o, o + n + 2, o + 1]:
				st.add_index(j)
	return base + pts.size() * (n + 1)


func _build_meshes() -> void:
	# hồ lô: hai bầu, cổ thắt, cuống
	var g := []
	for i in 33:
		var u := i / 32.0
		var low := sqrt(maxf(1.0 - pow((u - 0.29) / 0.29, 2.0), 0.0)) * 0.36
		var top := sqrt(maxf(1.0 - pow((u - 0.70) / 0.17, 2.0), 0.0)) * 0.215
		var neck := 0.115 * smoothstep(0.40, 0.55, u) * (1.0 - smoothstep(0.86, 0.95, u) * 0.55)
		g.append([maxf(maxf(low, top), neck) if i > 0 else 0.001, u * 1.15])
	_meshes["ho_lo"] = _lathe(g, 28)
	_meshes["day"] = _lathe([[0.120, 0.555], [0.150, 0.570], [0.158, 0.595], [0.150, 0.620], [0.120, 0.635]], 24)
	# vòi nước: rộng ở mặt đất, thắt dần lên miệng hồ lô
	var v := []
	for i in 21:
		var u := i / 20.0
		v.append([0.13 + 2.7 * pow(1.0 - u, 3.4) + 0.32 * (1.0 - u), u * 2.7])
	_meshes["voi"] = _lathe(v, 36)
	# chuông: miệng loe, thân thẳng, vai tròn, đỉnh
	_meshes["chuong"] = _lathe([[1.52, 0.0], [1.47, 0.10], [1.38, 0.35], [1.32, 0.70], [1.28, 1.10], [1.25, 1.50], [1.21, 1.90], [1.12, 2.25], [0.95, 2.52], [0.68, 2.72], [0.34, 2.82], [0.001, 2.85]], 44)
	_meshes["may"] = _lathe([[17.0, -0.6], [13.0, 0.0], [9.5, 0.9], [6.5, 2.0], [4.0, 3.4], [1.8, 5.0], [0.001, 6.2]], 40)
	# rễ cây: sừng cong nhọn, và hai sợi dây xoắn để trói
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := 0
	for w: Array in [[0.0, 1.0, 1.0], [2.3, 0.62, 0.7], [4.2, 0.48, 0.6]]:
		var pts := PackedVector3Array()
		var rad := PackedFloat32Array()
		var out := Vector3(sin(w[0]), 0, cos(w[0]))
		for i in 11:
			var u := i / 10.0
			pts.append(out * (0.05 + 0.55 * pow(u, 1.6) * w[2]) + Vector3(sin(u * 6.0 + w[0]) * 0.05, -0.25 + u * 1.75 * w[1], cos(u * 5.0) * 0.05))
			rad.append(maxf(0.19 * w[2] * pow(1.0 - u, 0.7), 0.008))
		base = _tube(st, pts, rad, base)
	st.generate_tangents()
	_meshes["re"] = st.commit()
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	base = 0
	for s in 3:
		var pts := PackedVector3Array()
		var rad := PackedFloat32Array()
		for i in 30:
			var u := i / 29.0
			var a := s * TAU / 3.0 + u * TAU * 1.35 * (1.0 if s != 1 else -1.0)
			var r := lerpf(0.72, 0.36, smoothstep(0.0, 0.35, u)) + 0.03 * sin(u * 21.0)
			pts.append(Vector3(sin(a) * r, u * (1.45 - s * 0.2) - 0.05, cos(a) * r))
			rad.append(lerpf(0.085, 0.014, u))
		base = _tube(st, pts, rad, base, 6)
	st.generate_tangents()
	_meshes["troi"] = st.commit()
	# mảnh đá: khối tròn thô làm méo, cạnh gãy
	var sp := SphereMesh.new()
	sp.radius = 0.5
	sp.height = 1.0
	sp.radial_segments = 8
	sp.rings = 4
	var a := sp.get_mesh_arrays()
	var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in idx:
		var q := p[i]
		st.add_vertex(q * (0.78 + 0.42 * absf(sin(q.x * 9.1 + q.y * 7.3) * cos(q.z * 8.7 - q.y * 3.1))))
	st.generate_normals()
	_meshes["da"] = st.commit()
	# đuôi phi kiếm: hai tấm chéo nhau
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for w: Vector3 in [Vector3(0.17, 0, 0), Vector3(0, 0.17, 0)]:
		for c: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
			st.set_uv(Vector2(c[0], c[1]))
			st.add_vertex(w * (c[1] * 2.0 - 1.0) + Vector3(0, 0, c[0] * 3.4))
	_meshes["duoi"] = st.commit()
	_meshes["ban_tay"] = _closed_hand()


func _node(mesh: Mesh, mat: Material, at: Vector3, shadow := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = at
	add_child(m)
	return m


func _many(mesh: Mesh, mat: Material, at: Vector3, n: int, r: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = mat
	m.custom_aabb = AABB(Vector3(-r, -2, -r), Vector3(r * 2, 8, r * 2))
	m.position = at
	add_child(m)
	return m


## Tấm phủ ôm theo mặt đất.
func _patch(at: Vector3, r: float, mat: Material, life: float, lift := 0.05) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 10
	for i in N + 1:
		for j in N + 1:
			var u := Vector2(i, j) / N
			var x := (u.x * 2.0 - 1.0) * r
			var z := (u.y * 2.0 - 1.0) * r
			st.set_uv(u)
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(x, arena.height(at.x + x, at.z + z) - at.y + lift, z))
	for i in N:
		for j in N:
			var o := i * (N + 1) + j
			for k: int in [o, o + N + 1, o + N + 2, o, o + N + 2, o + 1]:
				st.add_index(k)
	st.generate_tangents()
	var m := _node(st.commit(), mat, at)
	_add(null, [m], life, func(s: Dictionary, _dt: float) -> void: m.set_instance_shader_parameter("age", s["t"] / life))
	return m


func ground(p: Vector3) -> Vector3:
	return Vector3(p.x, arena.height(p.x, p.z), p.z)


# ---------- hạt và ánh sáng ----------

## Loại: 0 lửa, 1 khói bụi, 2 nước, 3 lá, 4 tàn lửa.
func bit(kind: int, p: Vector3, v: Vector3, life: float, from: float, to: float, c: Color, drag := 1.5, fall := 0.0) -> void:
	if _b.size() < cap:
		_b.append({"k": kind, "p": p, "v": v, "t": 0.0, "life": life, "a": from, "b": to, "c": c, "drag": drag, "fall": fall, "s": randf(), "r": randf() * TAU})


func _ball(r := 1.0) -> Vector3:
	return Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).limit_length(1.0) * r


func _lamp(at: Vector3, c: Color, power: float, life: float, follow: Node3D = null) -> void:
	for l in _lamps:
		if not l.visible:
			l.visible = true
			l.light_color = c
			l.position = at
			var on := {"to": follow}
			_add(null, [], life, func(s: Dictionary, _dt: float) -> void:
				var k: float = s["t"] / life
				if is_instance_valid(on["to"]):
					l.position = on["to"].global_position
				l.light_energy = power * smoothstep(0.0, 0.06, k) * (1.0 - k) * randf_range(0.85, 1.1), func() -> void: l.visible = false)
			return


# ---------- vòng đời ----------

func _add(by: Player, nodes: Array, life: float, f: Callable, end := Callable()) -> Dictionary:
	var s := {"by": by, "own": by != null, "nodes": nodes, "t": 0.0, "life": life, "f": f, "end": end, "hit": []}
	_live.append(s)
	return s


func _free(s: Dictionary) -> void:
	for n in s["nodes"]:
		if is_instance_valid(n):
			n.queue_free()
	if (s["end"] as Callable).is_valid():
		(s["end"] as Callable).call()


func clear() -> void:
	clash.stop()
	for s in _live:
		_free(s)
	_live.clear()
	hop.last.clear()
	lock = {}
	tally = {}
	_touch.clear()
	_sear.clear()
	_burn.clear()
	_b.clear()
	for k in _shells:
		(_shells[k] as Node).queue_free()
	_shells.clear()


## Thu hồi mọi thứ còn lại của một lần tung chiêu, để nó hòa vào hợp kỹ.
func dissolve(n: int) -> void:
	for x in _live.duplicate():
		if x.get("act", -1) == n:
			_free(x)
			_live.erase(x)


func cast(id: StringName, by: Player, dir: Vector3, t: Node3D) -> void:
	act += 1
	var from := _live.size()
	match id:
		&"kim": _kim(by, dir, t)
		&"moc": _moc(by, dir, t)
		&"thuy": _thuy(by, dir, t)
		&"hoa": _hoa(by, dir, t)
		&"tho": _tho(by)
		&"cu_chuong": _cu_chuong(by, dir, t)
		&"thien_kiem": _thien_kiem(by, dir, t)
		_:
			ults.cast(id, by, dir, t)
			dao.cast(id, by, dir, t)
			phap.cast(id, by, dir, t)
			phap_b.cast(id, by, dir, t)
			tuyet_b.cast(id, by, dir, t)
			tuyet_c.cast(id, by, dir, t)
			tuyet_d.cast(id, by, dir, t)
			tuyet_e.cast(id, by, dir, t)
			than.cast(id, by, dir, t)
			quyet.cast(id, by, dir, t)
			tinh.cast(id, by, dir, t)
			hop.cast(id, by, dir, t)
			nhat.cast(id, by, dir, t)
			thao.cast(id, by, dir, t)
			hop_a.cast(id, by, dir, t)
			hop_b.cast(id, by, dir, t)
			hop_c.cast(id, by, dir, t)
			hop_d.cast(id, by, dir, t)
	for i in range(from, _live.size()):
		_live[i]["act"] = act
	if WINDUP.has(id):
		_lock(by, t, WINDUP[id])
	if LIST[id].has("ult"):
		arena.shout = {"by": by, "id": id, "t": 0.0}


func _process(dt: float) -> void:
	clash.update(dt)
	dt *= clash.tempo
	for s: Dictionary in _live.duplicate():
		if s["own"] and not is_instance_valid(s["by"]):
			s["life"] = 0.0
		else:
			var k := dt * _drag_of_time(s)
			if k <= 0.0:
				continue
			s["t"] += k
			var n := _live.size()
			(s["f"] as Callable).call(s, k)
			if s.has("act"):
				for i in range(n, _live.size()):
					_live[i]["act"] = s["act"]
		if s["t"] >= s["life"]:
			_free(s)
			_live.erase(s)
	_now += dt
	if _sear.size() > 200:
		_sear.clear()
	if _touch.size() > 200:
		_touch.clear()
	_burning(dt)
	_shielding()
	var i := 0
	while i < _b.size():
		var p := _b[i]
		p["t"] += dt
		var a: float = p["t"] / p["life"]
		if a >= 1.0:
			_b[i] = _b[-1]
			_b.pop_back()
			continue
		var v: Vector3 = p["v"] * exp(-p["drag"] * dt)
		v.y -= p["fall"] * dt
		p["v"] = v
		p["p"] += v * dt
		_bits.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(lerpf(p["a"], p["b"], 1.0 - (1.0 - a) * (1.0 - a)), 0.01)), p["p"]))
		_bits.set_instance_color(i, p["c"])
		_bits.set_instance_custom_data(i, Color(p["s"], a, p["k"], p["r"]))
		i += 1
	_bits.visible_instance_count = _b.size()


## Chiêu của người khác nằm trong vùng thời gian đứng thì dừng lại.
func _drag_of_time(x: Dictionary) -> float:
	if x.has("danger"):
		for z in dao.lags:
			var at: Vector3 = x["danger"][0]
			if z["on"] and is_instance_valid(z["by"]) and x["by"] != z["by"] and Vector2(at.x - z["at"].x, at.z - z["at"].z).length() < z["r"]:
				return 0.0
	elif x["own"] and x["by"].lag_t > 0.0 and not x.has("pool"):
		return 0.0                     # người ra chiêu đang bị đóng băng thì chiêu cũng dừng theo
	return 1.0


## Hiệu ứng hệ Ám: hút một phần sát thương, địch hồi máu kém đi.
func sap(d: Node3D, by: Player, dmg: float) -> void:
	by.hp = minf(by.hp + dmg * by.power * 0.10, by.top)
	if d is Player:
		(d as Player).rot_t = 4.0


## Đang có chiêu nào đe dọa người này: trả về mã để bot phản ứng một lần.
## Đang đứng trong vùng sắp bị giáng lớn thì trả về hướng chạy ra, không thì trả về số không.
func way_out(who: Player) -> Vector3:
	for x in _live:
		if x.has("wide") and x.has("danger") and is_instance_valid(x["by"]) and x["by"] != who:
			var to: Vector3 = who.global_position - x["danger"][0]
			to.y = 0.0
			if to.length() < x["danger"][3] + 1.2:
				return to.normalized() if to.length() > 0.2 else Vector3.RIGHT
		if x.has("pool") and is_instance_valid(x["by"]) and x["by"] != who and _in_pool(x["pool"], who.global_position, 0.4):
			var p: Array = x["pool"]
			var o: Vector3 = who.global_position - p[0]
			o.y = 0.0
			if p[3] > 0.0:
				var side: Vector3 = p[2].cross(Vector3.UP).normalized()
				return side if o.dot(side) >= 0.0 else -side
			return o.normalized() if o.length() > 0.2 else Vector3.RIGHT
	return Vector3.ZERO


func threats(who: Player) -> Array:
	var o := []
	for s in _live:
		if not s.has("danger") or not is_instance_valid(s["by"]) or s["by"] == who:
			continue
		var d: Array = s["danger"]         # [vị trí, hướng, tốc độ, bán kính]
		var to: Vector3 = who.aim() - d[0]
		if d[2] <= 0.0:
			if Vector2(to.x, to.z).length() < d[3]:
				o.append(s["id"])
			continue
		var along := to.dot(d[1])
		if along > 0.0 and along < d[2] * 0.6 and (to - (d[1] as Vector3) * along).length() < d[3]:
			o.append(s["id"])
	return o


const SEAR := 0.5


## Phần chiêu chưa tan: ai đứng trong hoặc bước vào đều mất máu theo nhịp nửa giây.
## Hình tròn quanh at, hoặc dải đất dài far theo hướng flat, nửa bề ngang r. late: bao lâu nữa mới bắt đầu.
func _linger(by: Player, id: StringName, at: Vector3, r: float, life: float, dmg: float, flat := Vector3.ZERO, far := 0.0, high := 3.0, late := 0.0) -> void:
	var pool := [at, r, flat, far, high]
	var e := _add(by, [], late + life, func(x: Dictionary, _dt: float) -> void:
		if x["t"] < late:
			return
		x["pool"] = pool
		for d in _others(by):
			var k := _sear_key(d, by, id)
			if _now >= _sear.get(k, 0.0) and _in_pool(pool, d.global_position) and _strike(d, by, id, dmg, Vector3.ZERO, false, true):
				_sear[k] = _now + SEAR)
	e["pool"] = pool
	# người vừa ăn đòn chính thì nửa giây sau mới bị đốt tiếp
	for d in _others(by):
		if _in_pool(pool, d.global_position):
			_sear[_sear_key(d, by, id)] = _now + late + SEAR


func _sear_key(d: Node3D, by: Player, id: StringName) -> String:
	return "%d %d %s" % [d.get_instance_id(), by.get_instance_id(), id]


func _in_pool(p: Array, at: Vector3, more := 0.0) -> bool:
	var to: Vector3 = at - p[0]
	if absf(to.y) > p[4]:
		return false
	if p[3] <= 0.0:
		return Vector2(to.x, to.z).length() < p[1] + more
	var z := to.dot(p[2])
	return z > -more and z < p[3] + more and absf(to.dot(p[2].cross(Vector3.UP))) < p[1] + more


## Chỗ này còn đang cháy vì chiêu của người khác không.
func hot(at: Vector3, who: Player) -> bool:
	for x in _live:
		if x.has("pool") and is_instance_valid(x["by"]) and x["by"] != who and _in_pool(x["pool"], at, 0.3):
			return true
	return false


func _danger(s: Dictionary, at: Vector3, dir: Vector3, speed: float, r: float) -> void:
	if not s.has("id"):
		s["id"] = "c%d" % Time.get_ticks_usec()
	s["danger"] = [at, dir, speed, r]


## Bảng cân sát thương: nhân vào mọi đòn của chiêu, muốn mạnh hay nhẹ chỉ sửa một chỗ này.
## Mốc: người đứng yên giữa tuyệt kỹ mất chừng 110 đến 140 máu trên 300, chiêu thường 35 đến 60.
const TUNE := {&"cuu_long": 1.15, &"cuu_trung": 1.12, &"phap_thien": 0.96, &"thao_thiet": 0.78, &"quang_am": 1.45, &"huyen_vu": 1.45, &"tu_ly": 1.2, &"kim_than": 1.35, &"cuu_u": 1.2, &"vinh_da": 1.2, &"huyet_nguyet": 1.2, &"con_bang": 1.1, &"cu_chuong": 1.15, &"thien_kiem": 1.15, &"thanh_long": 1.35, &"tam_the": 1.1, &"khai_thien": 1.1, &"luan_hoi": 1.1, &"kiem_loi": 1.2, &"van_quy": 1.35, &"ho_phong": 0.95, &"lo_dinh": 0.9, &"loi_kiep": 0.9, &"son_ha": 0.88, &"dai_nhat": 0.9, &"van_kiem": 0.82, &"tinh_ha": 0.58,
	&"tho": 1.35, &"khoi_loi": 1.5, &"quy_trao": 1.1, &"pha_hieu": 1.2, &"suc_dia": 1.2, &"anh_phan": 1.15, &"loi_chi": 1.2, &"phe_hon": 1.1, &"tieu_lien": 0.85, &"kim": 0.9}
var _touch := {}                   # ai vừa trúng chiêu nào, lúc nào
var landed := {}                   # [người, chiêu] -> lần trúng địch gần nhất, để biết hợp kỹ còn kịp không
var tally := {}                    # tuyệt kỹ gần nhất của người chơi trúng những ai, để hiện lên màn hình


func _strike(d: Node3D, by: Player, id: StringName, dmg: float, dir: Vector3, heavy := false, quiet := false) -> bool:
	if not arena._hit(d, {"by": by, "kind": id, "dir": dir, "dmg": dmg * TUNE.get(id, 1.0), "tint": LIST[id]["color"], "heavy": heavy, "quiet": quiet, "pierce": 0.5 if id == &"kim" else 0.0}):
		return false
	_touch[_sear_key(d, by, id)] = _now
	landed[[by.get_instance_id(), id]] = _now
	if by == arena.me:
		if tally.get("id", &"") != id or _now - tally["t"] > 2.5:
			tally = {"id": id, "who": {}, "t": _now}
		tally["who"][d.get_instance_id()] = true
		tally["t"] = _now
	return true


## Dư chấn của tuyệt kỹ: từ chỗ giáng lan ra tới r mét, ai còn đứng trên đất mà chưa dính đòn chính thì mất dmg máu
## và chậm chân. Nhảy, bay hoặc lướt đúng lúc sóng tới thì thoát. Có flat và far thì lan ra hai bên một nhát chém dài.
func _wave(by: Player, id: StringName, at: Vector3, r: float, dmg: float, flat := Vector3.ZERO, far := 0.0) -> void:
	const RUN_T := 0.42
	var from := _now - (1.2 if far > 0.0 else 0.25)
	var late := 0.35 if far > 0.0 else 0.0
	var done := {}
	if far <= 0.0:
		arena._ring(at + Vector3(0, 0.25, 0), Vector3.UP, r * 2.3, RUN_T + 0.2, (LIST[id]["color"] as Color).b > (LIST[id]["color"] as Color).r)
	for i in int(r * 1.2):
		var a := randf() * TAU
		var o := Vector3(sin(a), 0, cos(a))
		var p := at + o * r * 0.35
		if far > 0.0:
			o = flat.cross(Vector3.UP) * (1.0 if i % 2 else -1.0)
			p = at + flat * randf() * far + o * 2.0
		bit(1, ground(p) + Vector3(0, 0.3, 0), o * r * 1.5 + Vector3(0, 0.6, 0), 0.8, 0.9, 2.6, Color(0.72, 0.67, 0.58, 0.55), 1.6)
	_add(by, [], late + RUN_T + 0.1, func(e: Dictionary, _dt: float) -> void:
		if e["t"] < late:
			return
		var front := r * clampf((e["t"] - late) / RUN_T, 0.0, 1.0)
		for d in _others(by):
			var to: Vector3 = d.global_position - at
			var l := Vector2(to.x, to.z).length()
			if far > 0.0:
				var z := to.dot(flat)
				l = absf(to.dot(flat.cross(Vector3.UP))) if z > -1.0 and z < far + 2.0 else INF
			if l > front or done.has(d):
				continue
			done[d] = true
			if d.global_position.y - arena.height(d.global_position.x, d.global_position.z) > 1.1 or _touch.get(_sear_key(d, by, id), -9.0) > from:
				continue
			var way := Vector3(to.x, 0, to.z) if far <= 0.0 else flat.cross(Vector3.UP) * signf(to.dot(flat.cross(Vector3.UP)))
			if _strike(d, by, id, dmg / TUNE.get(id, 1.0) * lerpf(1.0, 0.6, l / r), (way + Vector3(0, 0.3, 0)).normalized()) and d is Player:
				(d as Player).slow(0.8))


func _others(by: Player) -> Array:
	return arena.targets.filter(func(d: Node3D) -> bool: return not arena.mine(d, by) and d.alive())


func _wall(a: Vector3, b: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1))


func _toward(dir: Vector3, from: Vector3, t: Variant, rate: float, dt: float) -> Vector3:
	if not is_instance_valid(t) or not t.alive():
		return dir
	var to: Vector3 = (t.aim() - from).normalized()
	return dir.slerp(to, 1.0 - exp(-rate * dt)).normalized() if to.dot(dir) > 0.2 else dir


func _face(dir: Vector3) -> Basis:
	return Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT)


# ---------- Kim: Canh Kim Kiếm Trận ----------

func _kim(by: Player, dir: Vector3, t: Node3D) -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 3.0
	var ring := _node(q, _mats["tran"], by.aim())
	var face := _face(dir)
	arena.sound("kiem_tran", by.aim())
	_lamp(by.aim(), Color(1.0, 0.80, 0.45), 1.2, 0.8)
	_add(by, [ring], 0.95, func(s: Dictionary, _dt: float) -> void:
		ring.transform = Transform3D(face, by.aim() + Vector3(0, 0.35, 0) - dir * 0.55)
		ring.set_instance_shader_parameter("age", s["t"] / 0.95))
	for i in 5:
		var a := lerpf(-1.25, 1.25, i / 4.0)
		var off := face.x * sin(a) * 1.75 + face.y * (cos(a) * 1.45 + 0.25)
		_kim_sword(by, dir, t, off, 0.32 + [2, 1, 0, 3, 4][i] * 0.055)


func _kim_sword(by: Player, dir0: Vector3, t: Node3D, off: Vector3, wait: float) -> void:
	var hold := Node3D.new()
	add_child(hold)
	var blade := MeshInstance3D.new()
	blade.mesh = Sword.mesh()
	blade.material_overlay = _mats["vang"]
	blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blade.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0).scaled(Vector3.ONE * 2.3), Vector3(0, 0, 1.0))
	hold.add_child(blade)
	var tail := MeshInstance3D.new()
	tail.mesh = _meshes["duoi"]
	tail.material_override = _mats["duoi"]
	tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tail.visible = false
	hold.add_child(tail)
	var m := {"dir": (dir0 + off * 0.16).normalized(), "fly": 0.0, "stuck": -1.0, "to": t}
	hold.transform = Transform3D(_face(dir0).scaled(Vector3.ONE * 0.05), by.aim() + off * 0.3)
	_add(by, [hold], 2.6, func(s: Dictionary, dt: float) -> void:
		var dir: Vector3 = m["dir"]
		if s["t"] < wait:
			var k := smoothstep(0.0, wait, s["t"])
			var b := _face(dir0) * Basis(Vector3.BACK, (1.0 - k) * 5.0)
			hold.transform = Transform3D(b.scaled(Vector3.ONE * maxf(k, 0.05)), by.aim() + off * lerpf(0.3, 1.0, k))
			return
		if m["stuck"] >= 0.0:
			m["stuck"] += dt
			tail.set_instance_shader_parameter("fade", maxf(1.0 - m["stuck"] * 6.0, 0.0))
			hold.basis = _face(dir) * Basis(Vector3.RIGHT, sin(m["stuck"] * 70.0) * 0.06 * exp(-m["stuck"] * 7.0))
			if m["stuck"] > 0.85:
				for i in 5:
					bit(4, hold.position + dir * randf_range(-1.0, 0.6), Vector3(0, randf_range(0.4, 1.4), 0) + _ball(0.5), 0.6, 0.12, 0.02, Color(1.0, 0.76, 0.36, 0.9))
				s["life"] = 0.0
			return
		if m["fly"] == 0.0:
			tail.visible = true
			arena.sound("sword", hold.position, 1.15)
		m["fly"] += dt
		if s["hit"].is_empty():
			var near: float = hold.position.distance_to(m["to"].aim()) if is_instance_valid(m["to"]) else 20.0
			dir = _toward(dir, hold.position, m["to"], maxf(9.0, 150.0 / maxf(near, 1.0)), dt)      # địch sát mặt thì bẻ gắt, không bay trượt qua hai bên
			m["dir"] = dir
		var step := dir * 38.0 * dt
		_danger(s, hold.position, dir, 38.0, 1.5)
		tail.set_instance_shader_parameter("fade", smoothstep(0.0, 0.10, m["fly"]) * (1.0 - smoothstep(0.62, 0.74, m["fly"])))
		for d in _others(by):
			if not s["hit"].has(d) and Geometry3D.get_closest_point_to_segment(d.aim(), hold.position, hold.position + step).distance_to(d.aim()) < 0.85:
				s["hit"].append(d)
				if _strike(d, by, &"kim", 13.0, dir):
					for i in 7:
						bit(4, d.aim(), dir * randf_range(3.0, 11.0) + _ball(3.5), randf_range(0.2, 0.4), 0.16, 0.03, Color(1.0, 0.80, 0.42, 1.0), 3.0, 5.0)
		var w := _wall(hold.position, hold.position + step + dir * 0.5)
		if w:
			hold.position = w["position"] - dir * 0.35
			m["stuck"] = 0.0
			s.erase("danger")
			arena.sound("hit", hold.position, 1.5)
			for i in 6:
				bit(4, w["position"], (w["normal"] as Vector3) * 3.0 + _ball(3.0), 0.35, 0.10, 0.02, Color(1.0, 0.80, 0.45, 1.0), 2.0, 9.0)
			bit(1, w["position"], (w["normal"] as Vector3) * 1.0, 0.7, 0.3, 1.0, Color(0.55, 0.52, 0.46, 0.4))
			return
		hold.position += step
		hold.basis = _face(dir)
		if m["fly"] > 0.74:
			s["life"] = 0.0)


# ---------- Hỏa: Liệt Hỏa Chưởng ----------

func _hoa(by: Player, dir0: Vector3, t: Node3D) -> void:
	var palm := _node(_meshes["ban_tay"], _mats["lua"], by.global_position + Vector3(0, 1.5, 0) + dir0 * 1.1)
	arena.sound("lua", palm.position)
	arena.sound("palm", palm.position, 0.8)
	arena._quake(palm.position, 0.25)
	_lamp(palm.position, Color(1.0, 0.45, 0.14), 3.2, 1.2, palm)
	var m := {"dir": dir0, "out": 0.0, "to": t}
	palm.basis = _face(dir0).scaled(Vector3.ONE * 0.4)
	_add(by, [palm], 1.15, func(s: Dictionary, dt: float) -> void:
		var dir := _toward(m["dir"], palm.position, m["to"], 5.0, dt)
		m["dir"] = dir
		var step := dir * 17.0 * dt
		var size := lerpf(0.4, 2.1, smoothstep(0.0, 0.20, s["t"]))
		var boom := Vector3.INF
		for d in _others(by):
			if Geometry3D.get_closest_point_to_segment(d.aim(), palm.position, palm.position + step).distance_to(d.aim()) < 1.15:
				boom = d.aim() - dir * 0.4
		var w := _wall(palm.position, palm.position + step + dir * 0.4)
		if boom == Vector3.INF and w:
			boom = w["position"] + (w["normal"] as Vector3) * 0.3
		if boom == Vector3.INF and s["t"] > 1.08:
			boom = palm.position
		if boom != Vector3.INF:
			_boom(boom, by, dir)
			s["life"] = 0.0
			return
		_danger(s, palm.position, dir, 17.0, 2.4)
		palm.position += step
		palm.basis = _face(dir).scaled(Vector3.ONE * size)
		m["out"] += dt * 190.0
		while m["out"] > 1.0:
			m["out"] -= 1.0
			var o := palm.position + palm.basis * Vector3(randf_range(-0.36, 0.16), randf_range(-0.42, 0.58), randf_range(-0.1, 0.25))
			bit(0, o, dir * randf_range(2.0, 7.0) + Vector3(0, randf_range(0.4, 2.0), 0) + _ball(0.6), randf_range(0.28, 0.55), randf_range(0.5, 1.0), randf_range(0.25, 0.6), Color(1, 1, 1, 0.85))
			if randf() < 0.16:
				bit(4, o, _ball(3.0) + Vector3(0, 1.5, 0), randf_range(0.5, 1.0), 0.09, 0.02, Color(1.0, 0.50, 0.14, 1.0), 1.0, -1.0)
			if randf() < 0.10:
				bit(1, o - dir * 0.8, Vector3(0, 1.0, 0) + _ball(0.5), 1.0, 0.6, 1.6, Color(0.16, 0.14, 0.13, 0.34)))


func _boom(at: Vector3, by: Player, dir: Vector3, dmg := 42.0) -> void:
	arena.sound("no", at)
	arena._quake(at, 0.75)
	_lamp(at + Vector3(0, 0.6, 0), Color(1.0, 0.50, 0.16), 6.5, 0.55)
	for i in 9:
		bit(1, at + _ball(0.8), _ball(3.0) + Vector3(0, randf_range(0.8, 2.6), 0), randf_range(1.2, 2.2), 1.2, randf_range(3.0, 4.6), Color(0.40, 0.37, 0.35, 0.60), 2.0, -0.6)
	for i in 22:
		var v := _ball(1.0).normalized()
		bit(0, at + v * 0.5, v * randf_range(2.0, 8.5) + Vector3(0, 1.6, 0), randf_range(0.30, 0.70), randf_range(1.1, 1.8), randf_range(2.2, 3.6), Color(1, 1, 1, 1), 4.0, -2.0)
	for i in 22:
		bit(4, at, _ball(1.0).normalized() * randf_range(4.0, 13.0) + Vector3(0, 3.0, 0), randf_range(0.6, 1.3), randf_range(0.08, 0.16), 0.02, Color(1.0, 0.52, 0.16, 1.0), 1.6, 8.0)
	var g := ground(at)
	if at.y - g.y < 2.6:
		_patch(g, 3.4, _mats["sem"], 6.0)
		for i in 10:
			var a := TAU * i / 10.0 + randf() * 0.4
			bit(1, g + Vector3(sin(a), 0.2, cos(a)) * 0.8, Vector3(sin(a), 0.12, cos(a)) * randf_range(5.0, 8.0), randf_range(0.7, 1.1), 0.9, 2.4, Color(0.55, 0.50, 0.43, 0.75), 4.0)
	if dmg <= 0.0:
		return
	for d in _others(by):
		var to: Vector3 = d.aim() - at
		if to.length() < 3.6:
			var way := (to.normalized() + dir * 0.6 + Vector3(0, 0.1, 0)).normalized()
			if _strike(d, by, &"hoa", dmg * lerpf(1.0, 0.6, clampf(to.length() / 3.6, 0.0, 1.0)), way, true):
				ignite(d, by)
	if at.y - g.y < 2.6:
		_linger(by, &"hoa", g, 2.8, 2.2, 3.0)


func ignite(d: Node3D, by: Player) -> void:
	for b in _burn:
		if is_same(b["on"], d):
			b["t"] = 0.0
			b["next"] = 1.0
			b["by"] = by
			return
	_burn.append({"on": d, "by": by, "t": 0.0, "next": 1.0, "out": 0.0})


func _burning(dt: float) -> void:
	for b: Dictionary in _burn.duplicate():
		if not is_instance_valid(b["on"]) or not b["on"].alive() or not is_instance_valid(b["by"]):
			_burn.erase(b)
			continue
		var d: Node3D = b["on"]
		b["t"] += dt
		b["out"] += dt * 24.0
		while b["out"] > 1.0:
			b["out"] -= 1.0
			bit(0, d.global_position + Vector3(randf_range(-0.25, 0.25), randf_range(0.5, 1.5), randf_range(-0.25, 0.25)), Vector3(0, randf_range(1.0, 2.0), 0) + _ball(0.3), randf_range(0.3, 0.55), 0.42, 0.18, Color(1, 1, 1, 0.8))
		if b["t"] >= b["next"]:
			b["next"] += 1.0
			_strike(d, b["by"], &"hoa", 5.0, Vector3.ZERO, false, true)
		if b["t"] > 3.05:
			_burn.erase(b)


# ---------- Mộc: Vạn Mộc Chưởng ----------

func _moc(by: Player, dir0: Vector3, t: Node3D) -> void:
	var hand := _node(_meshes["ban_tay"], _bark, by.global_position + Vector3(0, 1.45, 0) + dir0 * 1.1, true)
	hand.material_overlay = _mats["la"]
	arena.sound("re", hand.position)
	arena.sound("palm", hand.position, 0.65)
	var direct := []
	var m := {"dir": dir0, "last": hand.position, "out": 0.0, "n": 0, "to": t}
	hand.basis = _face(dir0).scaled(Vector3.ONE * 0.3)
	_add(by, [hand], 1.35, func(s: Dictionary, dt: float) -> void:
		var dir := _toward(m["dir"], hand.position, m["to"], 5.0, dt)
		m["dir"] = dir
		var step := dir * 14.5 * dt
		var stop := false
		for d in _others(by):
			if not direct.has(d) and Geometry3D.get_closest_point_to_segment(d.aim(), hand.position, hand.position + step).distance_to(d.aim()) < 1.15:
				direct.append(d)
				stop = true
				_wood_hit(d, by, 38.0, dir)
		stop = stop or not _wall(hand.position, hand.position + step + dir * 0.4).is_empty() or s["t"] > 1.28
		if stop:
			_crumble(hand)
			_roots(ground(hand.position), 7, 1.7, 1.35)
			_linger(by, &"moc", ground(hand.position), 1.7, 1.1, 4.0)
			arena._quake(hand.position, 0.45)
			s["life"] = 0.0
			return
		_danger(s, hand.position, dir, 14.5, 1.7)
		hand.position += step
		hand.basis = _face(dir).scaled(Vector3.ONE * lerpf(0.3, 1.9, smoothstep(0.0, 0.22, s["t"])))
		m["out"] += dt * 34.0
		while m["out"] > 1.0:
			m["out"] -= 1.0
			_leaf(hand.position + _ball(0.8), dir * 2.0)
		var g := ground(hand.position)
		if hand.position.distance_to(m["last"]) > 1.5 and hand.position.y - g.y < 3.2:
			m["last"] = hand.position
			m["n"] += 1
			var side := dir.cross(Vector3.UP).normalized() * (0.55 if m["n"] % 2 == 0 else -0.55)
			_roots(ground(g + side), 3, 0.75, 0.95)
			_linger(by, &"moc", ground(g + side), 0.9, 0.8, 4.0)
			for d in _others(by):
				if not s["hit"].has(d) and Vector2(d.global_position.x - g.x, d.global_position.z - g.z).length() < 1.5 and absf(d.global_position.y - g.y) < 1.5:
					s["hit"].append(d)
					_wood_hit(d, by, 14.0, Vector3.UP))


func _leaf(at: Vector3, v: Vector3) -> void:
	bit(3, at, v + _ball(1.8) + Vector3(0, 0.8, 0), randf_range(0.8, 1.5), randf_range(0.13, 0.24), 0.14, [Color(0.36, 0.56, 0.16), Color(0.52, 0.66, 0.20), Color(0.24, 0.42, 0.13)][randi() % 3], 1.4, 1.6)


func _crumble(hand: MeshInstance3D) -> void:
	arena.sound("re", hand.position, 0.8)
	for i in 26:
		_leaf(hand.position + _ball(1.2), _ball(4.0))
	for i in 6:
		bit(1, hand.position + _ball(0.8), _ball(1.5), randf_range(0.7, 1.1), 0.7, 1.8, Color(0.36, 0.29, 0.20, 0.45))


func _wood_hit(d: Node3D, by: Player, dmg: float, dir: Vector3) -> void:
	if not _strike(d, by, &"moc", dmg, dir, dmg > 20.0):
		return
	if d is Player:
		(d as Player).bind(0.6)
	by.hp = minf(by.hp + dmg * by.power * 0.2, by.top)
	# dây leo quấn lấy người trúng
	var on := {"to": d}
	var vine := _node(_meshes["troi"], _bark, d.global_position, true)
	_add(null, [vine], 1.0, func(s: Dictionary, _dt: float) -> void:
		if is_instance_valid(on["to"]):
			vine.position = on["to"].global_position
		var k := smoothstep(0.0, 0.14, s["t"]) * (1.0 - smoothstep(0.72, 1.0, s["t"]))
		vine.basis = Basis(Vector3.UP, (1.0 - k) * 1.6).scaled(Vector3(lerpf(1.7, 1.0, k), maxf(k, 0.02), lerpf(1.7, 1.0, k))))
	# linh khí xanh bay về người ra chiêu
	for i in 9:
		var from: Vector3 = d.aim() + _ball(0.6)
		bit(4, from, (by.aim() - from) / 0.75 + _ball(1.2), 0.75, 0.20, 0.07, Color(0.45, 1.0, 0.40, 0.9), 0.0)


func _roots(g: Vector3, n: int, r: float, life: float) -> void:
	var mm := _many(_meshes["re"], _bark, g, n, 5.0)
	var put: Array[Transform3D] = []
	for i in n:
		var a := TAU * i / n + randf() * 0.9
		var o := Vector3(sin(a), 0, cos(a)) * r * randf_range(0.35, 1.0)
		o.y = arena.height(g.x + o.x, g.z + o.z) - g.y - 0.05
		put.append(Transform3D(Basis(Vector3(cos(a), 0, -sin(a)), randf_range(-0.1, 0.45)) * Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(0.65, 1.15)), o))
	for i in 3:
		bit(1, g + _ball(r * 0.6) + Vector3(0, 0.2, 0), Vector3(0, 1.0, 0) + _ball(1.2), 0.8, 0.5, 1.4, Color(0.34, 0.27, 0.19, 0.5), 2.5)
	_add(null, [mm], life, func(s: Dictionary, _dt: float) -> void:
		for i in n:
			var k := smoothstep(0.0, 0.13, s["t"] - i * 0.018)
			k = k * (1.0 + 0.18 * sin(minf(s["t"] * 14.0, PI))) * (1.0 - smoothstep(life - 0.3, life, s["t"]))
			var p := put[i]
			mm.multimesh.set_instance_transform(i, Transform3D(p.basis * Basis.from_scale(Vector3(0.5 + 0.5 * k, maxf(k, 0.01), 0.5 + 0.5 * k)), p.origin - Vector3(0, (1.0 - k) * 0.25, 0))))


# ---------- Thủy: Nạp Hải Hồ ----------

func _thuy(by: Player, dir: Vector3, t: Node3D) -> void:
	var from := by.global_position + Vector3(0, 1.5, 0) + dir * 0.5
	var goal: Vector3
	if t != null:
		goal = t.global_position
	else:
		var flat := Vector3(dir.x, 0, dir.z).normalized()
		goal = by.global_position + flat * 12.0
		var w := _wall(from, from + dir * 16.0)
		if w:
			goal = w["position"]
	var off := goal - by.global_position
	goal = ground(by.global_position + Vector3(off.x, 0, off.z).limit_length(18.0))
	var top := goal + Vector3(0, 2.55, 0)
	var gourd := _node(_meshes["ho_lo"], _lacquer(), from, true)
	var cord := MeshInstance3D.new()
	cord.mesh = _meshes["day"]
	cord.material_override = _red()
	gourd.add_child(cord)
	arena.sound("palm", from, 1.25)
	var m := {"tick": 0.0, "hits": 0, "out": 0.0, "open": false, "pool": null, "jet": null}
	const FLY := 0.42
	const LAST := 2.3
	var s0 := _add(by, [gourd], FLY + LAST + 0.35, func(s: Dictionary, dt: float) -> void:
		var u: float = clampf(s["t"] / FLY, 0.0, 1.0)
		var flip := smoothstep(0.45, 1.0, u)
		var p := from.lerp(top, u) + Vector3(0, sin(u * PI) * 1.6, 0)
		var now: float = s["t"] - FLY
		var gone := smoothstep(LAST, LAST + 0.3, now)
		var spin: float = s["t"] * 9.0
		# gốc khối ở đáy bầu, lật ngược để miệng hồ lô chúc xuống
		gourd.transform = Transform3D(Basis(Vector3.UP, spin) * Basis(Vector3.RIGHT, PI * flip + (1.0 - flip) * u * 6.0) * Basis.from_scale(Vector3.ONE * lerpf(0.5, 1.15, u) * maxf(1.0 - gone, 0.01)), p + Vector3(0, 1.3 * flip + sin(s["t"] * 7.0) * 0.05, 0))
		_danger(s, goal, Vector3.UP, 0.0, POOL if now > 0.0 else 2.5)
		if now < 0.0:
			return
		if not m["open"]:
			m["open"] = true
			arena.sound("nuoc", goal + Vector3.UP)
			var pool := _patch(goal, POOL + 0.4, _mats["ao"], LAST + 0.35, 0.10)
			var jet := _node(_meshes["voi"], _mats["voi"], goal)
			s["nodes"].append(jet)
			m["pool"] = pool
			m["jet"] = jet
		var k := smoothstep(0.0, 0.35, now) * (1.0 - gone)
		if is_instance_valid(m["pool"]):      # vũng nước có thể tan trước chiêu một nhịp
			m["pool"].set_instance_shader_parameter("fade", k)
		var jet: MeshInstance3D = m["jet"]
		jet.set_instance_shader_parameter("fade", k)
		jet.scale = Vector3(k * 0.4 + 0.6, 1.0, k * 0.4 + 0.6)
		m["out"] += dt * 62.0 * k
		while m["out"] > 1.0:
			m["out"] -= 1.0
			var a := randf() * TAU
			var r := randf_range(1.2, POOL)
			var o := goal + Vector3(sin(a) * r, 0.25, cos(a) * r)
			o.y = arena.height(o.x, o.z) + 0.25
			# bọt nước bị cuốn vòng và hút vào tâm
			bit(2, o, Vector3(cos(a), 0, -sin(a)) * randf_range(3.0, 6.0) - Vector3(sin(a), 0, cos(a)) * r * 1.1 + Vector3(0, randf_range(0.5, 2.4), 0), randf_range(0.4, 0.75), randf_range(0.18, 0.4), randf_range(0.5, 0.9), Color(0.55, 0.78, 0.88, 0.75), 0.5, 3.0)
		var blow: bool = now >= LAST and m["hits"] < 99
		m["tick"] -= dt
		var tick: bool = m["tick"] <= 0.0 and now < LAST - 0.2
		if tick:
			m["tick"] = 0.45
		for d in _others(by):
			var to: Vector3 = goal - d.global_position
			var flat := Vector3(to.x, 0, to.z)
			if flat.length() > POOL or absf(to.y) > 4.5:
				continue
			if blow:
				if _strike(d, by, &"thuy", 14.0, -flat.normalized(), true) and d is Player:
					(d as Player).slow(2.0)
			elif now < LAST:
				if d is Player:
					# hút mạnh ở rìa, yếu dần khi vào tâm; đi ngược ra được nếu cố, lướt thì thoát
					(d as Player).drag((flat.normalized() * minf(flat.length() * 4.0, 5.2)) + flat.normalized().cross(Vector3.UP) * 1.6)
				if tick and _strike(d, by, &"thuy", 6.0, flat.normalized() * 0.2, false, true) and d is Player:
					(d as Player).slow(0.7)
		if blow:
			m["hits"] = 99
			_splash(goal))
	_danger(s0, goal, Vector3.UP, 0.0, 2.5)


func _splash(at: Vector3) -> void:
	arena.sound("nuoc_vo", at)
	arena._quake(at, 0.4)
	for i in 34:
		var a := randf() * TAU
		var out := randf_range(1.0, 6.0)
		bit(2, at + Vector3(sin(a), 0.4, cos(a)) * 0.6, Vector3(sin(a) * out, randf_range(4.0, 10.0) * (1.0 - out / 9.0), cos(a) * out), randf_range(0.6, 1.1), randf_range(0.35, 0.8), randf_range(0.9, 1.8), Color(0.66, 0.79, 0.85, 0.70), 0.6, 13.0)
	for i in 6:
		bit(1, at + _ball(1.0) + Vector3(0, 0.6, 0), _ball(2.0) + Vector3(0, 1.0, 0), 1.2, 1.2, 3.2, Color(0.82, 0.90, 0.94, 0.30), 2.0)


## Vỏ bầu khô lâu năm: nâu sẫm, vân thật, chỉ hơi bóng.
func _lacquer() -> StandardMaterial3D:
	if not _mats.has("ho_lo"):
		var m := _solid("brown_leather", 1.7, Color(1.35, 1.70, 2.0))
		m.roughness = 0.46
		m.metallic_specular = 0.45
		m.normal_scale = 0.6
		_mats["ho_lo"] = m
	return _mats["ho_lo"]


## Thép của cự kiếm: sẫm hơn kiếm thường để phù văn nổi rõ.
func _steel() -> StandardMaterial3D:
	if not _mats.has("thep"):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.albedo_color = Color(0.55, 0.56, 0.60)
		m.metallic = 0.55
		m.roughness = 0.34
		_mats["thep"] = m
	return _mats["thep"]


func _red() -> StandardMaterial3D:
	if not _mats.has("day"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.62, 0.07, 0.06)
		m.roughness = 0.8
		_mats["day"] = m
	return _mats["day"]


# ---------- Thổ: Trấn Nhạc Chung ----------

func _tho(by: Player) -> void:
	const DROP := 0.17
	var bell := _node(_meshes["chuong"], _mats["chuong"], by.global_position + Vector3(0, 6, 0))
	var m := {"rung": false, "at": by.global_position}
	_add(by, [bell], 1.15, func(s: Dictionary, _dt: float) -> void:
		var u := clampf(s["t"] / DROP, 0.0, 1.0)
		if u < 1.0:
			m["at"] = by.global_position
		var after := maxf(s["t"] - DROP, 0.0)
		bell.position = m["at"] + Vector3(0, 5.0 * (1.0 - u * u), 0)
		bell.basis = (Basis(Vector3.RIGHT, sin(after * 34.0) * 0.035 * exp(-after * 4.0)) * Basis(Vector3.UP, after * 0.5)).scaled(Vector3.ONE * (1.0 + 0.05 * exp(-after * 9.0) * sin(after * 60.0)))
		bell.set_instance_shader_parameter("ring", exp(-after * 3.2) if m["rung"] else 0.0)
		bell.set_instance_shader_parameter("fade", smoothstep(0.0, 0.10, s["t"]) * (1.0 - smoothstep(0.45, 0.98, after)))
		if u >= 1.0 and not m["rung"]:
			m["rung"] = true
			_gong(by, m["at"]))


func _gong(by: Player, at: Vector3) -> void:
	by.guard(SHIELD, 6.0)
	arena.sound("chuong", at + Vector3.UP)
	arena.sound("strike", at, 0.7)
	arena._quake(at, 0.8)
	_lamp(at + Vector3(0, 1.4, 0), Color(1.0, 0.70, 0.36), 2.2, 0.6)
	var g := ground(at)
	arena._ring(at + Vector3(0, 0.3, 0), Vector3.UP, BELL * 2.2, 0.55)
	if at.y - g.y < 2.0:
		_patch(g, BELL * 0.95, _mats["nut"], 4.5)
		_shards(g)
		for i in 20:
			var a := TAU * i / 20.0 + randf() * 0.3
			bit(1, g + Vector3(sin(a) * 1.6, 0.25, cos(a) * 1.6), Vector3(sin(a), 0.16, cos(a)) * randf_range(6.0, 11.0), randf_range(0.9, 1.6), 1.0, randf_range(2.4, 3.6), Color(0.60, 0.55, 0.47, 0.85), 3.4)
	for d in _others(by):
		var to: Vector3 = d.global_position - at
		if Vector2(to.x, to.z).length() < BELL and absf(to.y) < 3.5:
			var way := Vector3(to.x, 0, to.z).normalized()
			if _strike(d, by, &"tho", 26.0, way, true):
				if d is Player:
					(d as Player).toss(0.5)
				for i in 5:
					bit(1, d.global_position + Vector3(0, 0.2, 0), _ball(1.5) + Vector3(0, 2.2, 0), 0.8, 0.5, 1.5, Color(0.50, 0.42, 0.31, 0.5), 2.0)


## Đá nhọn trồi lên thành hai vòng, và mảnh vụn văng ra.
func _shards(g: Vector3) -> void:
	const N := 30
	const FLY := 14
	var mm := _many(_meshes["da"], _stone, g, N + FLY, BELL + 3.0)
	var put: Array[Transform3D] = []
	var delay: Array[float] = []
	var speed: Array[Vector3] = []
	for i in N:
		var far := i >= 12
		var a := TAU * (i / 12.0 if not far else (i - 12) / 18.0) + randf() * 0.3
		var r := randf_range(2.3, 3.0) if not far else randf_range(4.1, 5.4)
		var o := Vector3(sin(a) * r, 0, cos(a) * r)
		o.y = arena.height(g.x + o.x, g.z + o.z) - g.y
		var k := randf_range(0.7, 1.25) * (1.0 if not far else 0.8)
		put.append(Transform3D(Basis(Vector3(cos(a), 0, -sin(a)), randf_range(0.25, 0.6)) * Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(Vector3(0.45 * k, 1.5 * k, 0.40 * k)), o))
		delay.append(0.0 if not far else 0.07)
	for i in FLY:
		var a := randf() * TAU
		put.append(Transform3D(Basis.from_euler(_ball(PI)).scaled(Vector3.ONE * randf_range(0.10, 0.26)), Vector3(sin(a), 0.2, cos(a)) * 2.0))
		speed.append(Vector3(sin(a) * randf_range(2.0, 6.0), randf_range(4.0, 8.5), cos(a) * randf_range(2.0, 6.0)))
	_add(null, [mm], 1.6, func(s: Dictionary, _dt: float) -> void:
		var t: float = s["t"]
		for i in N:
			var up := smoothstep(0.0, 0.11, t - delay[i]) * (1.0 - smoothstep(1.0, 1.55, t))
			mm.multimesh.set_instance_transform(i, Transform3D(put[i].basis, put[i].origin + Vector3(0, -1.0 + up * 1.15, 0)))
		for i in FLY:
			var p := put[N + i].origin + speed[i] * t + Vector3(0, -8.5 * t * t, 0)
			p.y = maxf(p.y, arena.height(g.x + p.x, g.z + p.z) - g.y - maxf(t - 1.0, 0.0) * 0.8)
			mm.multimesh.set_instance_transform(N + i, Transform3D(Basis(Vector3(1, 0.4, 0.2).normalized(), minf(t, 0.95) * 11.0) * put[N + i].basis, p)))


## Khiên: bóng chuông mờ theo người, tan khi hết khiên.
func _shielding() -> void:
	for d in arena.targets + [arena.me]:
		if d is Player and (d as Player).shield > 0.0 and d.alive() and not _shells.has(d):
			var n := _node(_meshes["chuong"], _mats["khien"], d.global_position)
			_shells[d] = n
	for d in _shells.keys():
		var n: MeshInstance3D = _shells[d]
		if not is_instance_valid(d) or not d.alive() or d.shield <= 0.0:
			for i in 12:
				var a := randf() * TAU
				bit(4, n.position + Vector3(sin(a) * 0.8, randf_range(0.2, 2.0), cos(a) * 0.8), Vector3(sin(a), 0.5, cos(a)) * 2.0, 0.5, 0.14, 0.02, Color(1.0, 0.72, 0.34, 0.9))
			n.queue_free()
			_shells.erase(d)
			continue
		n.position = d.global_position
		n.scale = Vector3(0.62, 0.76, 0.62) * d.big
		n.visible = d.big < 1.2
		n.set_instance_shader_parameter("fade", clampf(d.shield_t * 2.0, 0.0, 1.0) * (0.45 + 0.55 * d.shield / SHIELD))


# ---------- Tuyệt kỹ: giáng từ trên trời ----------

const DOWN_T := 1.15               # thời gian báo trước trước khi giáng xuống
const SKY := 17.0


## Từ lúc tung tới lúc giáng của từng tuyệt kỹ: mục tiêu bị khóa và chậm chân trong chừng ấy giây.
const WINDUP := {&"cot_son": 1.5, &"chuc_long": 3.6, &"toai_kinh": 2.7, &"cuu_trung": 3.1, &"cuu_long": 2.7, &"than_ngoai": 2.4, &"kim_dau": 1.6, &"tam_dau": 0.6, &"kiem_ti": 1.5, &"tuy_tien": 1.9, &"kim_giao": 1.7, &"hoang_ha": 1.6, &"that_tien": 2.4, &"tat_dau": 1.0, &"nguyen_tu": 2.4, &"diet_chi": 1.5, &"ngu_chi": 2.2, &"tu_tuyet": 1.7, &"bich_hai": 1.3, &"dinh_lien": 1.3, &"luc_hoang": 1.5, &"nhan_nguc": 1.3, &"toa_lien": 2.6, &"tay_sao": 2.0, &"pha_mon": 1.6, &"do_hai": 2.4, &"ho_huyen": 1.8, &"son_an": 2.6, &"van_co": 1.7, &"quy_trieu": 2.6, &"hop_chuong": 2.6, &"cu_than": 2.6, &"quy_khu": 2.4, &"thao_thiet": 1.5, &"nhat_thuc": 2.4, &"long_phung": 2.5, &"loi_bao": 1.4, &"cuu_u": 1.1, &"kim_than": 1.4, &"bao_thap": 1.1, &"phuong_hoang": 2.4, &"con_bang": 2.4, &"dai_nhat": 1.1, &"son_ha": 1.2, &"thien_nhan": 1.1, &"huyen_vu": 2.4, &"tu_ly": 1.4, &"hoa_lien": 1.9, &"ho_phong": 1.1, &"van_kiem": 2.0, &"cu_chuong": 1.1, &"loi_kiep": 1.1, &"khai_thien": 2.0, &"van_quy": 1.8, &"thanh_long": 2.4, &"quang_am": 1.15, &"kiem_loi": 1.4, &"thien_kiem": 1.1, &"bach_ho": 2.4, &"huyet_nguyet": 1.5, &"luan_hoi": 1.8, &"vinh_da": 1.1, &"hoang_tuyen": 1.0, &"lo_dinh": 1.1, &"tinh_ha": 1.1, &"phien_thien": 1.6, &"tam_the": 1.3, &"tam_ton": 1.4}
var aid := true                    # tắt để đo tỉ lệ trúng khi không có khóa mục tiêu
var lock := {}                     # mục tiêu người chơi đang khóa, để vẽ khung ngắm


## Khóa mục tiêu: chậm chân, lướt ngắn lại. Bot khóa người chơi thì chỉ bằng nửa thời gian.
func _lock(by: Player, t: Node3D, long: float) -> void:
	if not aid or not is_instance_valid(t):
		return
	if by == arena.me:
		lock = {"to": t, "till": _now + long, "from": _now}
	if t is Player:
		(t as Player).pin(long * (1.0 if arena.human(by) else 0.5))


## Chỗ mục tiêu sắp tới: chỉ người chơi được đón đầu.
func _ahead(by: Player, t: Node3D, sec := 0.3) -> Vector3:
	if aid and arena.human(by) and t is Player:
		return t.global_position + (t as Player).velocity.limit_length(Player.RUN) * sec
	return t.global_position


func _spot(by: Player, dir: Vector3, t: Node3D, far: float) -> Vector3:
	var o := Vector3(dir.x, 0, dir.z).normalized() * 14.0
	if t != null:
		o = _ahead(by, t) - by.global_position
		o.y = 0.0
	return ground(by.global_position + o.limit_length(far))


## Phần chung: trời tối, mây xoáy, vòng báo trước, linh khí quanh người ra chiêu.
func _omen(by: Player, at: Vector3, r: float, stay: float, sky: Material = null, lift := 0.0) -> void:
	arena.gloom(DOWN_T + stay)
	arena.sound("sam", by.aim())
	if by == arena.me:
		by.rig.gaze(DOWN_T + stay * 0.75)
	var cloud := _node(_meshes["may"], sky if sky != null else _mats["may"], at + Vector3(0, SKY - 2.0 + lift, 0))
	var long := DOWN_T + stay
	_add(null, [cloud], long, func(s: Dictionary, _dt: float) -> void:
		cloud.set_instance_shader_parameter("fade", smoothstep(0.0, 0.5, s["t"]) * (1.0 - smoothstep(long - 0.7, long, s["t"])))
		cloud.rotation.y = -s["t"] * 0.35)
	if r > 0.0:
		var mark := _patch(at, r, _mats["bao"], DOWN_T, 0.07)
		mark.set_instance_shader_parameter("hue", Vector3(1.0, 0.72, 0.32) if by == arena.me else Vector3(1.0, 0.16, 0.10))
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 4.0
	var ring := _node(q, _mats["tran"], by.global_position)
	var m := {"out": 0.0}
	_add(by, [ring], DOWN_T, func(s: Dictionary, dt: float) -> void:
		ring.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), by.global_position + Vector3(0, 0.12, 0))
		ring.set_instance_shader_parameter("age", s["t"] / DOWN_T)
		m["out"] += dt * 45.0
		while m["out"] > 1.0:
			m["out"] -= 1.0
			var a := randf() * TAU
			bit(4, by.global_position + Vector3(sin(a) * 1.5, 0.1, cos(a) * 1.5), Vector3(cos(a) * 1.5, randf_range(2.0, 5.0), -sin(a) * 1.5), 0.7, 0.15, 0.03, Color(1.0, 0.76, 0.36, 0.9), 0.5))


## Mọi người trong vòng chịu đòn, ở tâm nặng nhất; người trúng bị đè khuỵu xuống.
func _crush(by: Player, id: StringName, at: Vector3, r: float, dmg: float) -> void:
	for d in _others(by):
		var to: Vector3 = d.global_position - at
		var flat := Vector3(to.x, 0, to.z)
		if flat.length() < r and to.y < SKY:
			if _strike(d, by, id, dmg * lerpf(1.0, 0.55, flat.length() / r), Vector3(flat.x, -2.0, flat.z).normalized(), true) and d is Player:
				(d as Player).press_down(0.9)


func _dust(g: Vector3, r: float, n: int) -> void:
	for i in n:
		var a := TAU * i / n + randf() * 0.3
		var o := Vector3(sin(a), 0, cos(a))
		bit(1, ground(g + o * r * 0.55) + Vector3(0, 0.4, 0), o * randf_range(7.0, 14.0) + Vector3(0, randf_range(0.5, 2.5), 0), randf_range(1.4, 2.6), 2.2, randf_range(5.0, 7.5), Color(0.74, 0.67, 0.56, 1.0), 3.0)


func _cu_chuong(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 7.0
	const SIZE := 12.0
	var at := _spot(by, dir, t, 22.0)
	_omen(by, at, R, 1.9)
	var flat := Vector3(dir.x, 0, dir.z).normalized()
	var lie := Basis.looking_at(Vector3.DOWN, flat)
	var hand := _node(_meshes["ban_tay"], _mats["cu"], at + Vector3(0, SKY + 6.0, 0))
	hand.basis = lie.scaled(Vector3.ONE * SIZE)
	hand.set_instance_shader_parameter("fade", 0.0)
	var m := {"down": false, "out": 0.0}
	var s0 := _add(by, [hand], DOWN_T + 1.35, func(s: Dictionary, dt: float) -> void:
		var u: float = s["t"]
		var y: float
		if u < DOWN_T - 0.17:
			y = lerpf(SKY + 5.0, SKY - 5.5, smoothstep(0.15, DOWN_T - 0.17, u))
		else:
			var k := clampf((u - DOWN_T + 0.17) / 0.17, 0.0, 1.0)
			y = lerpf(SKY - 5.5, 4.2, k * k)
		hand.position = at + Vector3(0, y, 0) - flat * 0.08 * SIZE
		var after := u - DOWN_T
		hand.set_instance_shader_parameter("fade", smoothstep(0.1, 0.5, u) * (1.0 - smoothstep(0.55, 1.3, after)))
		hand.set_instance_shader_parameter("hot", smoothstep(DOWN_T - 0.4, DOWN_T, u))
		m["out"] += dt * 40.0
		while m["out"] > 1.0 and after < 0.9:
			m["out"] -= 1.0
			var o := hand.position + hand.basis * Vector3(randf_range(-0.4, 0.2), randf_range(-0.4, 0.6), randf_range(-0.3, 0.05))
			bit(4, o, Vector3(0, randf_range(0.5, 3.0), 0) + _ball(1.0), 0.8, 0.30, 0.05, Color(1.0, 0.72, 0.30, 0.9), 0.5)
		if after >= 0.0 and not m["down"]:
			m["down"] = true
			s.erase("danger")
			arena.sound("giang", at)
			arena._quake(at, 1.5)
			_lamp(at + Vector3(0, 2.0, 0), Color(1.0, 0.70, 0.34), 5.0, 0.7)
			arena._ring(at + Vector3(0, 0.35, 0), Vector3.UP, R * 3.2, 0.7)
			_patch(at, R * 1.35, _mats["nut"], 6.0, 0.05)
			_print(at, flat, SIZE)
			_dust(at, R, 26)
			_debris(at, R, 26)
			_crush(by, &"cu_chuong", at, R, 95.0)
			_wave(by, &"cu_chuong", at, 14.0, 40.0)
			_linger(by, &"cu_chuong", at, R, 1.7, 5.0))
	_danger(s0, at, Vector3.UP, 0.0, R)


## In dấu bàn tay lên mặt đất, đúng hướng ngón tay.
func _print(at: Vector3, flat: Vector3, size: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 14
	var x := Basis.looking_at(Vector3.DOWN, flat).x
	for i in N + 1:
		for j in N + 1:
			var u := Vector2(i, j) / N
			# cùng khung [-0.7, 0.7] với lúc in ảnh
			var o := (x * (u.x * 1.4 - 0.7) + flat * (u.y * 1.4 - 0.7)) * size - flat * 0.08 * size
			st.set_uv(u)
			st.add_vertex(Vector3(o.x, arena.height(at.x + o.x, at.z + o.z) - at.y + 0.09, o.z))
	for i in N:
		for j in N:
			var o := i * (N + 1) + j
			for k: int in [o, o + N + 1, o + N + 2, o, o + N + 2, o + 1]:
				st.add_index(k)
	var p := _node(st.commit(), _mats["dau"], at)
	_add(null, [p], 7.0, func(s: Dictionary, _dt: float) -> void: p.set_instance_shader_parameter("age", s["t"] / 7.0))


## Ảnh dấu bàn tay xòe năm ngón, mép mềm để có viền sáng. Ngón cái nằm bên trái như khối bàn tay.
func _bake_print() -> ImageTexture:
	const N := 128
	var im := Image.create(N, N, false, Image.FORMAT_RGB8)
	var bones := [[Vector2(-0.17, 0.05), Vector2(-0.23, 0.43), 0.062], [Vector2(-0.06, 0.08), Vector2(-0.075, 0.53), 0.066], [Vector2(0.06, 0.07), Vector2(0.08, 0.48), 0.062], [Vector2(0.17, 0.02), Vector2(0.23, 0.34), 0.054], [Vector2(-0.16, -0.24), Vector2(-0.43, 0.02), 0.078]]
	for y in N:
		for x in N:
			var q := Vector2(x + 0.5, y + 0.5) / N * 1.4 - Vector2.ONE * 0.7
			var b := (q - Vector2(0.0, -0.16)).abs() - Vector2(0.14, 0.15)
			var d := b.max(Vector2.ZERO).length() + minf(maxf(b.x, b.y), 0.0) - 0.095
			for k: Array in bones:
				d = minf(d, Geometry2D.get_closest_point_to_segment(q, k[0], k[1]).distance_to(q) - float(k[2]))
			var v := clampf(0.5 - d * 14.0, 0.0, 1.0)
			im.set_pixel(x, y, Color(v, v, v))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


## Bàn tay gốc hở ở cổ tay. Tìm mép hở rồi bịt bằng một vòm tròn để nhìn từ sau vẫn là khối đặc.
func _closed_hand() -> ArrayMesh:
	var a := (load("res://assets/hero/palm.res") as Mesh).surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var id := {}
	var same := PackedInt32Array()
	for k in v.size():
		var key := v[k].snapped(Vector3.ONE * 0.0005)
		if not id.has(key):
			id[key] = k
		same.append(id[key])
	var edges := {}
	for t in range(0, idx.size(), 3):
		for e in 3:
			var x := same[idx[t + e]]
			var y := same[idx[t + (e + 1) % 3]]
			if edges.has(Vector2i(y, x)):
				edges.erase(Vector2i(y, x))
			else:
				edges[Vector2i(x, y)] = true
	var mid := Vector3.ZERO
	for e: Vector2i in edges:
		mid += v[e.x] / edges.size()
	var ring := {}                     # đỉnh mép -> chỉ số đầu của các tầng vòm
	const STEPS := 5
	for e: Vector2i in edges:
		if ring.has(e.x):
			continue
		ring[e.x] = v.size()
		var o := v[e.x] - mid
		for k in STEPS + 1:
			var t := k / float(STEPS) * PI / 2.0
			v.append(mid + o * cos(t) + Vector3(0, -0.20 * sin(t), 0))
			n.append((o.normalized() * cos(t) + Vector3.DOWN * sin(t)).normalized())
	for e: Vector2i in edges:
		if not ring.has(e.y):
			continue
		var p: int = ring[e.x]
		var q: int = ring[e.y]
		for k in STEPS:
			idx.append_array(PackedInt32Array([q + k, p + k, p + k + 1, q + k, p + k + 1, q + k + 1]))
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = v
	o[Mesh.ARRAY_NORMAL] = n
	o[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
	return m


## Đá vụn bị hất lên quanh chỗ giáng.
func _debris(g: Vector3, r: float, n: int) -> void:
	var mm := _many(_meshes["da"], _stone, g, n, r * 2.5)
	var put: Array[Basis] = []
	var from: Array[Vector3] = []
	var v: Array[Vector3] = []
	for i in n:
		var a := randf() * TAU
		put.append(Basis.from_euler(_ball(PI)).scaled(Vector3.ONE * randf_range(0.15, 0.60)))
		from.append(Vector3(sin(a), 0.1, cos(a)) * r * randf_range(0.5, 0.95))
		v.append(Vector3(sin(a) * randf_range(2.0, 7.0), randf_range(6.0, 13.0), cos(a) * randf_range(2.0, 7.0)))
	_add(null, [mm], 2.4, func(s: Dictionary, _dt: float) -> void:
		var t: float = s["t"]
		for i in n:
			var p := from[i] + v[i] * t + Vector3(0, -9.0 * t * t, 0)
			p.y = maxf(p.y, arena.height(g.x + p.x, g.z + p.z) - g.y - maxf(t - 1.8, 0.0) * 1.2)
			mm.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3(1, 0.5, 0.3).normalized(), minf(t, 1.4) * 8.0) * put[i], p)))


func _thien_kiem(by: Player, dir: Vector3, t: Node3D) -> void:
	const R := 7.0
	const BIG := 17.0                 # kiếm dài gần 16 mét
	const N := 36
	var at := _spot(by, dir, t, 24.0)
	_omen(by, at, R, 2.3)
	var top := at + Vector3(0, SKY - 3.0, 0)
	var flat := Vector3(dir.x, 0, dir.z).normalized()
	var big := _node(Sword.mesh(), _steel(), top, true)
	big.material_overlay = _mats["cu_kiem"]
	big.visible = false
	# mũi kiếm chúc xuống, bản kiếm quay về phía người ra chiêu
	var stand := Basis(flat.cross(Vector3.UP).normalized() * -1.0, Vector3.DOWN, flat)
	if stand.determinant() < 0.0:
		stand.x = -stand.x
	var rain := _many(Sword.mesh(), null, at, N, 20.0)
	rain.custom_aabb = AABB(Vector3(-20, -3, -20), Vector3(40, 40, 40))
	rain.material_overlay = _mats["vang"]
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var drop: Array[Vector3] = []
	for i in N:
		var a := i * 2.4
		var o := Vector3(sin(a), 0, cos(a)) * sqrt((i + 0.5) / N) * R * 1.05
		o.y = arena.height(at.x + o.x, at.z + o.z) - at.y
		drop.append(o)
	var m := {"down": false, "wave": 0}
	var s0 := _add(by, [big, rain], DOWN_T + 2.0, func(s: Dictionary, _dt: float) -> void:
		var u: float = s["t"]
		var after := u - DOWN_T
		# trăm kiếm xếp vòng trên trời, một nửa tụ lại thành cự kiếm, nửa kia rơi theo như mưa
		for i in N:
			var a := TAU * i / N * (3.0 if i % 2 == 0 else 1.0) + u * 2.2
			var r := 4.0 + 3.6 * (i % 3) / 2.0
			var k := smoothstep(i * 0.006, 0.28 + i * 0.006, u)
			var p := Vector3(sin(a) * r, SKY - 3.0 + 1.2 * (i % 3), cos(a) * r)
			var size := 2.6 * k
			if i % 2 == 0:
				var g := smoothstep(0.50, 0.80, u)
				p = p.lerp(Vector3(0, SKY - 1.0, 0), g)
				size *= 1.0 - g
			else:
				var fall := clampf((after - 0.10 - i * 0.016) / 0.16, 0.0, 1.0)
				p = p.lerp(drop[i] + Vector3(0, 1.65, 0), fall * fall)
				size *= 1.0 - smoothstep(1.35, 1.75, after)
			rain.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, PI) * Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * maxf(size, 0.001)), p))
		var grow := smoothstep(0.55, 0.92, u)
		big.visible = grow > 0.0
		var y: float = SKY + 4.0
		if u > DOWN_T - 0.15:
			var k := clampf((u - DOWN_T + 0.15) / 0.15, 0.0, 1.0)
			y = lerpf(SKY + 4.0, BIG * 0.68, k * k)
		var shiver := sin(maxf(after, 0.0) * 55.0) * 0.012 * exp(-maxf(after, 0.0) * 4.0)
		big.transform = Transform3D((Basis(flat, shiver) * stand).scaled(Vector3.ONE * BIG * maxf(grow, 0.02) * Vector3(2.3, 1.0, 2.3)), at + Vector3(0, y, 0))
		var out := 1.0 - smoothstep(1.25, 1.9, after)
		big.set_instance_shader_parameter("fade", grow * out)
		big.transparency = 1.0 - out
		if after > 1.3 and randf() < 0.8:
			for i in 3:
				bit(4, at + Vector3(randf_range(-0.6, 0.6), randf_range(0.5, 12.0), randf_range(-0.6, 0.6)), Vector3(0, 2.0, 0) + _ball(1.5), 0.9, 0.35, 0.05, Color(1.0, 0.78, 0.40, 0.9), 0.5)
		if after >= 0.0 and not m["down"]:
			m["down"] = true
			s.erase("danger")
			arena.sound("giang", at, 1.15)
			arena.sound("kiem_tran", at + Vector3.UP, 0.6)
			arena._quake(at, 1.4)
			_lamp(at + Vector3(0, 2.0, 0), Color(1.0, 0.80, 0.48), 5.0, 0.7)
			arena._ring(at + Vector3(0, 0.35, 0), Vector3.UP, R * 3.0, 0.65)
			_patch(at, R * 1.3, _mats["nut"], 6.0)
			_dust(at, R * 0.6, 22)
			_debris(at, R * 0.45, 22)
			_crush(by, &"thien_kiem", at, R, 80.0)
			_wave(by, &"thien_kiem", at, 14.0, 40.0)
			_linger(by, &"thien_kiem", at, R, 1.8, 4.0)
		if m["wave"] < 2 and after > 0.32 + m["wave"] * 0.28:
			m["wave"] += 1
			arena.sound("sword", at + Vector3.UP, 1.3)
			for d in _others(by):
				var to: Vector3 = d.global_position - at
				if Vector2(to.x, to.z).length() < R and to.y < 5.0:
					_strike(d, by, &"thien_kiem", 10.0, Vector3.DOWN))
	_danger(s0, at, Vector3.UP, 0.0, R)
