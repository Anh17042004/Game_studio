# Bí Cảnh Tranh Phong (tên tạm)

Game sinh tồn tiên hiệp 3D góc nhìn sau lưng, làm bằng Godot 4.8. Người chơi nhặt pháp bảo, ghép chiêu, triệu hồi thần thú và đấu với bot. Chơi offline với bot, hoặc đấu tay đôi với bạn chung wifi. Hướng tới Android.

Hiện có sân tập 3D với các chiêu thức, tuyệt kỹ và bot. Trận đấu đầy đủ (nhặt đồ, vòng bo, đột phá) chưa làm trong bản 3D.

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
| Mở bảng chọn chiêu, cả khi đang trong trận | Tab |
| Đổi qua lại giữa hai bộ chiêu | X |
| Hợp kỹ | Tung R, bấm X, tung R lần nữa trong 6 giây. Hiện có 17 cặp, xem bảng trong thiet_ke/NGU_HANH_VA_CHIEU_THUC.md mục Hợp kỹ |
| Đấu chiêu | Khi địch tung Huyết Nguyệt vào mình mà mình đang cầm Đại Nhật (hoặc ngược lại), bấm R trong khoảng 1,8 giây lúc hiện chữ Đối chiêu, rồi bấm chuột trái liên tục |
| Đổi kiểu phim đấu chiêu: đủ, ngắn, tắt | F2 |
| Đấu với 5 tu sĩ do máy điều khiển | B |
| Đấu tay đôi với bạn chung wifi | P: một người Tạo phòng, người kia nhập mã năm số, cả hai bấm Sẵn sàng. Điện thoại và Windows đấu được với nhau, hai máy phải cùng bản |
| Đổi mức đồ họa | F1 |
| Toàn màn hình (khi game chạy ở cửa sổ riêng) | F11 |
| Hiện lại con trỏ chuột | Esc |

Lần mở đầu tiên có màn hình chờ khá lâu: game chạy thử trước mọi chiêu để lúc chơi không bị khựng. Mức đồ họa đã chọn được nhớ cho lần sau. Ở mức Thấp và Vừa, game tự giảm độ nét cảnh 3D khi máy đuối.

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
