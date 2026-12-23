# Bí Cảnh Tranh Phong (tên tạm)

Game sinh tồn tiên hiệp 3D góc nhìn sau lưng, làm bằng Godot 4.8. Người chơi nhặt pháp bảo, ghép chiêu, triệu hồi thần thú và đấu với bot. Bản đầu chơi offline, hướng tới Android.

Hiện có sân tập 3D với các chiêu thức, tuyệt kỹ và bot. Trận đấu đầy đủ (nhặt đồ, vòng bo, đột phá) chưa làm trong bản 3D.

## Chạy game

1. Tải Godot 4.8 bản thường (không phải .NET) tại https://godotengine.org/download
2. Trên Linux, đặt file vào `tools/godot/Godot_v4.8-stable_linux.x86_64`, cho phép chạy, rồi gõ:

   ```
   ./choi_game_3d.sh
   ```

   Trên Windows hoặc Mac, mở Godot, chọn Import và trỏ tới `game3d/project.godot`.

Lần mở đầu tiên mất thêm thời gian vì Godot phải xử lý lại hình ảnh.

## Điều khiển trên máy tính

| Thao tác | Phím |
|---|---|
| Di chuyển | W A S D |
| Xoay camera | Chuột |
| Đánh thường | Chuột trái |
| Ba chiêu | Q, E, R |
| Lướt | Shift |
| Nhảy, bấm lần nữa trên không để ngự kiếm | Phím Cách |

## Thư mục

| Thư mục | Nội dung |
|---|---|
| `game3d/` | Game 3D đang làm |
| `game/` | Bản thử 2D trước đây |
| `thiet_ke/` | Tài liệu thiết kế và hình ảnh |
| `game3d/tests/` | Kiểm tra tự động, chạy trên Linux |

## Nguồn tài nguyên

Nguồn và giấy phép của hình ảnh, nhân vật, phông chữ nằm trong `game3d/assets/licenses/NGUON.txt`.
