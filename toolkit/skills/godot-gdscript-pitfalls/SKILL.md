---
name: godot-gdscript-pitfalls
description: Các lỗi GDScript, shader, nhập tài nguyên và chạy dòng lệnh của Godot 4 mà Agent hay lặp lại, kèm cách tránh. Đọc trước khi viết mã Godot và khi gặp Parse Error, freed object, shader lỗi, âm thanh hay lớp mới không nhận. (Godot 4, GDScript, headless, import, multiplayer)
---

# Bẫy Godot 4

**Trạng thái:** Validated với Godot 4.8 và `gl_compatibility`. Phiên bản khác phải thử lại. Số lần là số dòng lỗi trong nhật ký dự án gốc, khoảng 7.700 lệnh.

## GDScript

| Lỗi | Số lần | Tránh |
|---|---|---|
| `Cannot infer the type of variable` | 169 | `:=` chỉ dùng khi vế phải có kiểu rõ. Lấy từ Dictionary, Array, `get()`, `min/max/clamp/lerp` hay biến không kiểu thì ghi kiểu: `var a: float = d["t"]`. Dùng `minf`, `maxf`, `clampf`, `lerpf`, `absf` |
| `Failed to compile depended scripts`, `Could not resolve class` | hơn 250 | Lỗi dây chuyền. Tìm **một** Parse Error đầu tiên, bỏ qua phần còn lại |
| `Nonexistent function`, `Invalid access to property` | hơn 140 | Mở lớp ra xem tên thật trước khi gọi, đừng đoán |
| Dùng vật đã bị xóa | hơn 50 | `is_instance_valid(x)` trước khi so sánh, ép kiểu hoặc gọi. Hàm lambda chạy nhiều khung mà giữ thẳng một node: node bị xóa thì engine in `ERROR: Lambda capture ... was freed` ở **mỗi** khung (không phải `SCRIPT ERROR`). Giữ node trong Dictionary rồi `is_instance_valid(d["at"])` khi cần |
| Trộn tab và dấu cách, thụt lề lệch | 12 | Chỉ dùng tab; cẩn thận khi chèn mã bằng lệnh thay chuỗi |

- Không có hàm `step()` trong GDScript, chỉ có trong shader.
- `class_name` mới, ảnh, shader, âm thanh mới: chạy `godot --headless --path . --import` một lần rồi mới dùng.

- Lỗi giữa một hàm có `await` làm hàm ngừng mà chương trình không thoát, treo tới hết `timeout`. Bài kiểm tra cần bộ canh giờ tự thoát.
- `set_anchors_preset` không đặt lại lề nên khung có thể cỡ 0; dùng `set_anchors_and_offsets_preset`.
- Godot nhập mọi ảnh trong thư mục dự án: đặt tệp rỗng `.gdignore` trong `docs/`, `toolkit/`.

## Shader

- Truyền hai ảnh khác kiểu lọc hoặc lặp vào cùng một hàm thì lỗi: khai báo mọi `sampler2D` cùng `repeat_enable, filter_linear_mipmap`.
- `gl_compatibility` không có `Decal`, sương thể tích, SDFGI. Vết trên đất: dùng tấm lưới mỏng ôm địa hình.
- Khử răng cưa 2D không chạy ở renderer này: vẽ gấp đôi cỡ rồi thu lại.

## Âm thanh

Trong tệp `.wav.import`, `edit/loop_mode`: `0` theo tệp, **`1` là tắt lặp**, `2` là lặp xuôi. Ghi `1` làm nhạc nền chết hẳn sau một lượt. Kiểm tra bằng cách nghe hoặc đo quá độ dài một lượt.

## Chạy dòng lệnh

```
godot --headless --path . --quit-after 30 2>&1 | grep -E "ERROR|SCRIPT|SHADER"    # nạp được không
godot --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/x.gd -- tham_so
xvfb-run -a -s "-screen 0 1280x720x24" godot --path . -s chup.gd                  # chụp ảnh khi không có màn hình
```

- Luôn đặt `timeout` và `< /dev/null`.
- `--headless` luôn mở cửa sổ 64×64, đổi cỡ không có tác dụng: nhân tọa độ chạm với `root.get_final_transform()`.
- Không màn hình thì `MultiMesh.get_instance_transform` trả về giá trị rỗng: đừng kiểm tra vị trí cây cỏ bằng cách này, giữ danh sách vị trí riêng.

## Mạng cùng wifi

- Android có thể không cho đọc địa chỉ wifi. Đừng chặn tạo phòng vì thiếu địa chỉ: phát tin dò trong mạng và dùng mã phòng.
- Kết quả trận do **một** máy quyết. Máy kia chậm cả giây vẫn phải nhận đúng kết quả; thử với độ trễ và gói tin mất.

## Đóng gói Android

- Cần export templates đúng phiên bản Godot, JDK 17 và Android SDK. Cài từ đầu dự án vì bản chạy trên máy đích phải có ở cuối giai đoạn 1.
- Khóa ký và mật khẩu không vào repo. Khóa thử chỉ để chơi thử; lên cửa hàng dùng khóa riêng, sao lưu cẩn thận.
- Sau khi đóng gói: kiểm tra chữ ký, phiên bản, và so thời gian tệp để chắc bản đóng gói chứa mã mới nhất.
