# Mã mẫu kiểm tra cho Godot 4

**Chép vào tên tệp chưa có:** ở lần thử, `chup.gd` mẫu đè lên bản đã sửa cho game và không chạy nữa.

Rút từ lần kiểm chứng toolkit (game giữ hải đăng). Chép vào dự án rồi đổi tên cảnh, biến và luật cho khớp.

| Tệp | Việc |
|---|---|
| `kiem_tra.sh` | Nhập tài nguyên, chạy mọi bài, đếm đủ mục, lọc cả `ERROR` của engine, trả mã thoát |
| `mau_kiem_tra.gd` | Khung một bài kiểm tra: in ĐẠT/HỎNG kèm số, giả lập phím và chạm |
| `chup.gd` | Chụp ảnh tại các mốc giây; tắt vẽ giữa hai lần chụp để máy không có card đồ họa vẫn nhanh |
| `ghep.gd` | Ghép nhiều ảnh chụp thành một tấm để so trước/sau |
| `hinh_anh/` | Shader, ảnh vân và bảng số ánh sáng khởi điểm |
| `blend_ra_obj.js` | Lấy khối 3D từ tệp `.blend` đời 2.6x–2.79 mà không cần Blender. Nhiều gói CC0 cũ chỉ có `.blend` |

Cảnh trận cần có: `gio` (giây đã chơi), `dang_choi`, `ket_qua` (chuỗi rỗng khi chưa xong), `hat_giong`, `bat_dau()`, và cờ để bot điều khiển thay người.

Kiểm tra trận tách làm hai phần:
- **Đúng luật:** trận nào cũng phải kết thúc đúng cách. Một trận sai là hỏng.
- **Cân bằng:** tỉ lệ thắng của ba loại bot: giỏi, vụng, đứng yên. Xét theo khoảng, không xét từng trận.
