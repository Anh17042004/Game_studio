# Trạng thái dự án

Cập nhật: 25/12/2026, chiều.

- **Giai đoạn:** 4, mở rộng nội dung Đông Thổ. Giai đoạn 2 (góc mẫu) đã duyệt, nhưng khung hình trên điện thoại chưa đạt.
- **Bản mới nhất ở link tải:** 0.16 (25/12/2026). Mã nguồn trên nhánh `main`, APK trên nhánh `apk`.

## Việc tiếp theo, đúng thứ tự
1. Đo bản 0.16 trên điện thoại thật bằng Đo máy (F4 hoặc chạm số hình/giây), sửa đúng thứ tốn nhất.
2. Đình, hành lang, cổng, đèn đá: thay bằng mẫu có giấy phép. Bản 0.16 đã thay đá tảng (`tools/da_that.gd`), vách đá (`tools/vach_that.gd`), tùng, phong, liễu (`tools/cay_that.gd`), chờ chủ dự án xem.
   Mẫu CC-BY thêm mới thì ghi cả vào trang Ghi công trong Cẩm nang (`scripts/cam_nang.gd`, `THANKS`).
   Bản 0.16 cũng có Bạch Hổ nắn lại (`tools/ho_that.gd`) và bốn linh thú phóng to; linh thú trong cảnh đấu chiêu và hợp kỹ vẫn cỡ cũ.
3. Bot biết vào Tiểu Thế Giới và Thủy Liêm Động.
4. Đông Thổ lên 500 x 500 mét, tăng dần số bot từ 5.
5. Nam Cương (góc mẫu chưa duyệt), rồi phần xã hội.

## Lỗi và hạn chế đang tồn tại
| Lỗi | Mức | Đã biết gì |
|---|---|---|
| Điện thoại chỉ 11–15 hình/giây ở bản 0.13 | Cao | 0.14 đã giảm nhiều việc vẽ, chưa đo lại trên máy thật |
| Có chiêu còn giữ mục tiêu đã biến mất, ghi dòng "Lambda capture ... was freed" vài khung rồi thôi | Thấp | Không làm hỏng trận. Gặp một lần ở `bi_tang.sh` phần "trận", sáu lượt sau không lặp lại |
| Bot không vào hai nơi ẩn | Vừa | Chưa viết |
| Đấu wifi không có cảnh giới, báu vật, Kiếp Khí, hóa hình | Biết trước | Chọn như vậy để hai bên ngang sức |

Đã sửa chiều 25/12: khe Tiểu Thế Giới mở ngoài vòng an toàn; Súc Địa Thành Thốn ghi lỗi khi mục tiêu biến mất; quy tắc gỡ kẹt của bot.

## Chưa kiểm chứng
- Mọi hình ảnh từ 0.13 trở đi chưa được chủ dự án duyệt từng món.
- Âm thanh từng vùng mới đo bằng số, chưa ai nghe góp ý. Cân bằng chiêu mới thử với bot.
- Công cụ tạo Bạch y có một phần giấy phép nghiên cứu: phải làm rõ trước khi bán, xem `toolkit/knowledge/asset-licensing.md`.

## Chờ chủ dự án trả lời
- Nhận xét 24 ảnh của 0.13, 10 cặp hợp kỹ đề xuất, góc mẫu Nam Cương.
