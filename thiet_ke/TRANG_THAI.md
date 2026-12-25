# Trạng thái dự án

Cập nhật: 25/12/2026, chiều.

- **Giai đoạn:** 4, mở rộng nội dung Đông Thổ. Giai đoạn 2 (góc mẫu) đã duyệt, nhưng khung hình trên điện thoại chưa đạt.
- **Bản mới nhất ở link tải:** 0.16 (25/12/2026). Mã nguồn trên nhánh `main`, APK trên nhánh `apk`.
- **Mã trên `main`:** 0.17 (số bản 18), thêm công trình mới và bot biết vào nơi ẩn.

## Việc tiếp theo, đúng thứ tự
1. Đo bản 0.16 trên điện thoại thật bằng Đo máy (F4 hoặc chạm số hình/giây), sửa đúng thứ tốn nhất.
2. Đình, hành lang, cổng, đèn đá: **đã làm lại, có trong 0.17**. Đèn đá, sư tử đá, đỉnh đồng là mẫu có giấy phép (`tools/tac_da.gd`); mái, đấu củng, lan can, cổng, đình, hành lang Huyền Thiên dựng bằng bộ khối `TienCanh.Khoi`. Chờ chủ dự án xem ảnh. Bản 0.16 đã thay đá tảng (`tools/da_that.gd`), vách đá (`tools/vach_that.gd`), tùng, phong, liễu (`tools/cay_that.gd`), chờ chủ dự án xem.
   Mẫu CC-BY thêm mới thì ghi cả vào trang Ghi công trong Cẩm nang (`scripts/cam_nang.gd`, `THANKS`).
   Bản 0.16 cũng có Bạch Hổ nắn lại (`tools/ho_that.gd`) và bốn linh thú phóng to; linh thú trong cảnh đấu chiêu và hợp kỹ vẫn cỡ cũ.
3. Bot biết vào Tiểu Thế Giới và Thủy Liêm Động: **đã xong sau bản 0.16** (`tests/noi_an.sh`). Người chơi được ưu tiên ba phút đầu ở hang, 34 giây đầu ở khe nứt.
4. **Việc chính từ 25/12/2026: đoạn truyện đầu tiên ở Thanh Khê Trấn**, chơi được 15–20 phút, xuất thân Phàm Thai Nghịch Thiên, nhân vật chính Diệp Viêm.
   Tỉnh dậy ở trấn, lên Hậu Sơn hái thuốc, rơi xuống hang sau thác nhặt kỳ vật, dẫn khí nhập thể, tán tu truy sát, gài bẫy hạ hắn, nhận lệnh bài.
   Phần cần: vùng Thanh Khê Trấn, dân trấn, hội thoại, nhiệm vụ, lưu tiến trình. Chơi thử thấy cuốn rồi mới làm Yêu Lang Vương, Trấn Đại Bỉ và các xuất thân khác.
5. Đông Thổ rộng thêm bằng chính Thanh Khê Trấn và Thanh Vân Tông (Chương 1, 2). Nam Cương để tới Chương 3.

   **Đang dở:** mới xem ảnh tham khảo, chưa viết dòng mã nào. Hướng nhìn: làng cổ Huy Châu (tường trắng ố, mái ngói đen, đầu hồi giật cấp, suối chảy giữa làng, cầu đá phiến), núi xanh có mây phía sau.
   Cách dựng dự kiến: trấn là vùng riêng ở tọa độ xa như Huyền Thiên và Thủy Liêm Động, chỉ dựng khi chơi cốt truyện, lúc đó ẩn Đông Thổ. Hang dùng lại Thủy Liêm Động, thú dùng lại `YeuThu`.
   Bước kế: dựng một góc trấn mẫu, gửi ảnh chờ duyệt, rồi mới tới hội thoại, nhiệm vụ, lưu tiến trình.

## Làm tiếp trên máy khác
Những thứ không có trên GitHub, phải lấy từ bản sao lưu của chủ dự án:
- `thiet_ke/tai_lieu_goc/`: năm tài liệu thiết kế gốc.
- `tools/android/thu.keystore`: khóa ký. Thiếu khóa này thì APK mới không cài đè được lên bản cũ trên điện thoại.
- `tools/godot/`, `tools/android/`: tải lại theo README nếu không có bản sao.

Lần đầu trên máy mới, chạy `Godot --headless --path game3d --import` rồi `game3d/tests/nap.sh`.

## Lỗi và hạn chế đang tồn tại
| Lỗi | Mức | Đã biết gì |
|---|---|---|
| Điện thoại chỉ 11–15 hình/giây ở bản 0.13 | Cao | 0.14 đã giảm nhiều việc vẽ, chưa đo lại trên máy thật |
| Có chiêu còn giữ mục tiêu đã biến mất, ghi dòng "Lambda capture ... was freed" vài khung rồi thôi | Thấp | Không làm hỏng trận. Gặp một lần ở `bi_tang.sh` phần "trận", sáu lượt sau không lặp lại |
| Đấu wifi không có cảnh giới, báu vật, Kiếp Khí, hóa hình | Biết trước | Chọn như vậy để hai bên ngang sức |

Đã sửa chiều 25/12: khe Tiểu Thế Giới mở ngoài vòng an toàn; Súc Địa Thành Thốn ghi lỗi khi mục tiêu biến mất; quy tắc gỡ kẹt của bot.

## Chưa kiểm chứng
- Mọi hình ảnh từ 0.13 trở đi chưa được chủ dự án duyệt từng món.
- Âm thanh từng vùng mới đo bằng số, chưa ai nghe góp ý. Cân bằng chiêu mới thử với bot.
- Công cụ tạo Bạch y có một phần giấy phép nghiên cứu: phải làm rõ trước khi bán, xem `toolkit/knowledge/asset-licensing.md`.

## Chờ chủ dự án trả lời
- Nhận xét 24 ảnh của 0.13, 10 cặp hợp kỹ đề xuất, góc mẫu Nam Cương.
