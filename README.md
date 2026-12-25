# Bí Cảnh Tranh Phong (tên tạm)

Game sinh tồn tiên hiệp 3D góc nhìn sau lưng, làm bằng Godot 4.8. Người chơi nhặt pháp bảo, ghép chiêu, triệu hồi thần thú và đấu với bot. Chơi offline với bot, hoặc đấu tay đôi với bạn chung wifi. Hướng tới Android.

Hiện có sân tập 3D với các chiêu thức, tuyệt kỹ và bot. Có 27 chiêu thường và 55 tuyệt kỹ. Trận với bot có tu luyện từ Luyện Khí lên Nguyên Anh, năm vùng đất, báu vật, vòng Kiếp Khí khép dần và Cổng Truyền Tống. Mở game rồi bấm H để xem cẩm nang.

## Chạy game trên Windows

1. Tải [Godot 4.8 cho Windows 64-bit](https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_win64.exe.zip), giải nén ra. Godot không cần cài đặt.
2. Trên trang GitHub của dự án, bấm **Code** rồi **Download ZIP**, giải nén vào một thư mục có đường dẫn ngắn, ví dụ `D:\Game_studio`.
3. Mở `Godot_v4.8-stable_win64.exe`. Nếu Windows hiện bảng cảnh báo SmartScreen, kiểm tra là file tải từ đúng đường dẫn ở bước 1 rồi bấm **More info**, **Run anyway**.
4. Bấm **Import**, chọn file `project.godot` trong thư mục `game3d`, rồi mở dự án.
5. Chờ Godot xử lý hình ảnh, chỉ lâu ở lần đầu. Xong thì bấm **F5** để chơi, **F8** để dừng.

Dùng bản Godot thường, không phải bản .NET (tên file có chữ `mono`). Card đồ họa cần hỗ trợ OpenGL 3.3.

## Chạy game trên Linux

Đặt Godot 4.8 vào `tools/godot/Godot_v4.8-stable_linux.x86_64`, cho phép chạy, rồi gõ:

```
./choi_game_3d.sh
```

## Điều khiển trên máy tính

| Thao tác | Phím |
|---|---|
| Di chuyển | W A S D |
| Xoay camera | Chuột |
| Đánh thường | Chuột trái |
| Ba chiêu | Q, E, R |
| Giữ R rồi thả (Vạn Tinh Triều Bái) | Niệm 1, 3 hoặc 5 giây, thả ra thì 2 giây sau cột sáng giáng; lướt để hủy |
| Lướt | Shift |
| Nhảy, bấm lần nữa trên không để ngự kiếm | Phím Cách |
| Ngồi thiền; tu vi đầy thì độ kiếp lên cảnh giới mới. Ở bãi tập: xem thử độ kiếp | F |
| Mở bảng chọn chiêu, cả khi đang trong trận | Tab |
| Cẩm nang: cách chơi, các vùng đất, nút bấm | H |
| Bản đồ | M |
| Động Phủ: đổi linh thạch lấy đan phù, cơ duyên, màu áo (ngoài trận) | O |
| Hóa hình Thanh Long hoặc Bạch Hổ: ở cảnh giới Nguyên Anh, hoặc ở bãi tập | G |
| Đổi hình sẽ hóa: rồng hay hổ | V |
| Thần Thức: dò yêu thú, người và di tích ẩn quanh mình | C |
| Khinh công | Nhảy thêm trên không để đạp gió, chạy thẳng vào vách để leo, chạy nhanh qua mặt nước |
| Đổi qua lại giữa hai bộ chiêu | X |
| Hợp kỹ | Tung R, bấm X, tung R lần nữa trong 6 giây. Hiện có 17 cặp, xem bảng trong thiet_ke/NGU_HANH_VA_CHIEU_THUC.md mục Hợp kỹ |
| Đấu chiêu | Khi địch tung tuyệt kỹ hay hợp kỹ vào mình, bấm R trong khoảng 1,8 giây lúc hiện chữ Đối chiêu (chiêu nào cũng được), rồi bấm chuột trái liên tục |
| Đổi kiểu phim đấu chiêu: đủ, ngắn, tắt | F2 |
| Bật, tắt nhạc nền | F3 |
| Đấu với 5 tu sĩ do máy điều khiển | B |
| Đấu tay đôi với bạn chung wifi | P: một người Tạo phòng, người kia nhập mã năm số, cả hai bấm Sẵn sàng. Điện thoại và Windows đấu được với nhau, hai máy phải cùng bản |
| Đổi mức đồ họa | F1 |
| Toàn màn hình (khi game chạy ở cửa sổ riêng) | F11 |
| Đo máy (xem thứ gì làm chậm) | F4 |
| Hiện lại con trỏ chuột | Esc |

## Tu luyện trong trận

| Cảnh giới | Tu vi cần | Máu | Sát thương | Mở thêm |
|---|---|---|---|---|
| Luyện Khí | bắt đầu | 240 | 85% | Hai chiêu thường |
| Trúc Cơ | 40 | 300 | 100% | Ngự kiếm |
| Kim Đan | 60 | 350 | 112% | Tuyệt kỹ, hợp kỹ, đấu chiêu |
| Nguyên Anh | 90 | 410 | 125% | Chiêu hồi nhanh hơn 20% |

Tu vi có từ: linh châu xanh trên đất, ngồi thiền (ở ba cột sáng linh mạch thì nhanh gấp ba, ở linh mạch trên Tiên Sơn thì gấp năm), đánh trúng địch, hạ địch. Độ kiếp thì cả bí cảnh nhìn thấy cột sáng; mất quá một phần năm máu vì địch là thất bại. Đấu với bạn qua wifi không dùng tu luyện, hai bên ngang sức từ đầu.

Bí cảnh nổi trên biển mây. Tiên Sơn Phù Đảo ở phía bắc: từ Trúc Cơ thì ngự kiếm bay thẳng lên, còn Luyện Khí thì ra mép đông bắc, nhảy mười ba bậc đá nổi rồi qua cầu đá. Rơi xuống mây thì được nâng về mép và mất 12% máu, không chết.

Lần mở đầu tiên có màn hình chờ khá lâu: game chạy thử trước mọi chiêu để lúc chơi không bị khựng. Mức đồ họa đã chọn được nhớ cho lần sau. Ở mức Thấp và Vừa, game tự giảm độ nét cảnh 3D khi máy đuối.

## Các vùng đất trong trận với bot

| Vùng | Hướng | Báu vật |
|---|---|---|
| Kiếm Trủng | Tây | Đứng 5 giây trên đàn kiếm: Bổn Mệnh Phi Kiếm |
| Huyết Trì | Đông | Đứng 4 giây trên tế đàn: Huyết Phách Châu, đánh trúng là hút máu |
| Cổ Dược Viên | Nam | Hái ba gốc linh dược, luyện Hoàn Hồn Đan ở đan lô, cứu mạng một lần |
| Tiên Sơn | Bắc | Hạ Hắc Diệm Hổ, mở Bí Tàng lấy Hổ Phách Lệnh |
| Sân tập | Sau lưng mỏm đá lúc mở game, đi theo đường đá | Hình nhân để thử chiêu |
| Ngắm cảnh | Đứng yên 5 giây ở nơi vắng địch | Bạch y cất kiếm, chắp tay sau lưng, máy quay lùi ra, nút mờ đi. Động vào là trở lại ngay |
| Bản đồ đại lục | Nút Đại lục ở bãi tập, phím N | Xem năm vực, cấm địa và biển; bấm Vào bí cảnh ở Đông Thổ để vào trận. Các vực khác chưa mở |
| Thủy Liêm Động | Sau thác nước cạnh rừng trúc phía tây | Bước xuyên qua màn nước, tắm linh tuyền hồi máu, hạ Thủy Vân Báo để lấy Thủy Vân Tâm Pháp: mọi chiêu hồi nhanh hơn 15% |
| Tiểu Thế Giới | Khe nứt ở chân Tiên Sơn, mở từ phút 7:20 trong 90 giây | Qua một trong ba phép thử của tàn hồn để nhận truyền thừa, rồi chạy thoát trước khi nơi đó sụp |

Kiếp Khí khép dần năm đợt, đứng ngoài thì mất máu. Muốn mang linh thạch về Động Phủ thì thắng trận, hoặc đứng 6 giây trong Cổng Truyền Tống khi cổng mở. Đấu với bạn qua wifi không có những thứ này.

## Đóng gói cho Android

Chạy `game3d/dong_goi/apk.sh` trên Linux, kết quả nằm ở `ban_dung/BiCanh.apk` (chỉ cho máy 64 bit, Android 7 trở lên). Cần sẵn trong `tools/android/`: `jdk` (Java 17), `sdk` (Android SDK với platform-tools, build-tools 36.1.0, platforms android-36), khuôn xuất của Godot 4.8 ở `nha/data/godot/export_templates/4.8.stable/` và khoá thử `thu.keystore`. Thư mục này không đưa lên GitHub vì quá nặng. Khoá thử chỉ dùng để chơi thử, lên cửa hàng phải tạo khoá riêng.

## Thư mục

| Thư mục | Nội dung |
|---|---|
| `game3d/` | Game 3D đang làm |
| `game/` | Bản thử 2D trước đây |
| `thiet_ke/` | Tài liệu thiết kế và hình ảnh |
| `game3d/tests/` | Kiểm tra tự động, chạy trên Linux |

## Nguồn tài nguyên

Nguồn và giấy phép của hình ảnh, nhân vật, phông chữ nằm trong `game3d/assets/licenses/NGUON.txt`.
