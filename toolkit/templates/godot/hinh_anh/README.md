# Công thức hình ảnh cho Godot 4 (`gl_compatibility`)

Điểm xuất phát để khỏi mò từ số không. Chép tệp cần dùng vào `res://shaders/`, đổi màu theo tranh đích của dự án. **Đừng giao nguyên màu mẫu:** hai game sẽ trông giống nhau.

## Bộ hoạt hình hai mảng (đã dùng ở game thử "giữ hải đăng", 25/12/2026)

| Tệp | Dùng cho |
|---|---|
| `tao_van.gd` | Chạy một lần, ra `van.res`: một ảnh vân cho mọi shader (R mây lớn, G ô nứt, B vân nhỏ) |
| `to_mau.gdshaderinc` | Hàm `light()` hai mảng sáng tối; mọi vật được chiếu sáng `#include` tệp này |
| `vat.gdshader` | Đá, gỗ, tường, thân cây; `phu_dinh` thêm rêu mặt trên, `vet_nut` thêm nét nứt |
| `co.gdshader` | Bụi cỏ: `UV.y` = 0 ở gốc, 1 ở ngọn; pháp tuyến hướng lên nên liền màu với đất |
| `troi.gdshader` | Quả cầu lưới lớn quanh máy quay: sao, trăng, mặt trời, mây cục, đêm ↔ bình minh |
| `lua.gdshader` | Tấm QuadMesh, tâm ở chân lửa, tự quay về máy quay |
| `quang.gdshader` | Quầng sáng rẻ thay cho glow |

Phải khai báo hai biến shader toàn cục (Project Settings → Shader Globals): `van` (sampler2D, trỏ tới `van.res`) và `binh_minh` (float, 0 đêm, 1 sáng).

## Con số ánh sáng khởi điểm

| Cảnh | Đèn chính | Ánh nền | Sương | Ghi chú |
|---|---|---|---|---|
| Đêm hoạt hình | 0,27 xanh nhạt | 0,30 màu (0.46, 0.58, 0.95) | theo khoảng cách 34–150 m | Đặt 0,62 + 0,62 thì cát cháy trắng, đêm như ngày |
| Bình minh hoạt hình | 0,78 cam | 0,44 màu (0.74, 0.68, 0.92) | như trên | |
| Ngày, tiên hiệp vẽ tay (dự án gốc, góc mẫu đã duyệt) | nắng (1.0, 0.87, 0.68) | lấy từ trời, phần đóng góp 0,35 | (0.76, 0.82, 0.87), mật độ 0,0032, ăn lên trời 0,35 | AGX phơi sáng 1,04, trắng 5,0, tương phản 1,06, độ rực 1,13 |

Bật bóng đổ ở `gl_compatibility` có thể làm cùng con số đèn sáng gắt hơn: game thử phải nhân 0,8 (đêm) và 0,5 (bình minh). Chưa rõ nguyên nhân, nên **chụp lại sau khi bật bóng**.

## Mẹo đã giúp thật

- **Đổi màu mẫu có sẵn bằng shader** thay vì sửa ảnh: giữ hình khối của họa sĩ, dùng bảng màu của mình. Đây là cách ghép mẫu từ nhiều tác giả mà cảnh không chắp vá.
- **Làm đẹp không đổi luật:** giữ nguyên khối va chạm cũ, chỉ thay hình bên trong nó, rồi chạy lại bộ kiểm tra.
- **Gộp vật tĩnh theo chất liệu** thành một lưới: game thử từ 482 xuống 197 lệnh vẽ.
- Ảnh vân 8 bit gây răng cưa ở mép mảng màu khi nhân mạnh: lưu `RGBAH`.
- Mẫu chỉ có tệp `.blend`: `../blend_ra_obj.js`.
- Đá, vách: in hướng mặt đá và khe/gờ của mẫu quét thật vào một ảnh, tô màu bằng shader của mình.
