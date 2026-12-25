# Kiểm chứng

Câu hỏi cần trả lời: một Agent **chưa biết gì về dự án gốc**, chỉ có toolkit và một prompt, có làm tốt hơn khi không có toolkit không?

## Cách thử

1. Thư mục trống, Agent mới, không có lịch sử. Ý tưởng **khác** game gốc.
2. Cho cùng prompt cho hai Agent: một có toolkit, một không.
3. Chấm: có chốt đúng chỗ đắt không, có chơi trọn vòng không, số lần phải can thiệp, số lỗi còn lại, có nói thật phần chưa thử không.
4. Chỗ nào Agent hiểu sai do toolkit viết thiếu thì sửa toolkit rồi thử lại.

## Kết quả

| Ngày | Ý tưởng | Phạm vi thử | Kết quả | Đã sửa gì |
|---|---|---|---|---|
| 25/12/2026 | Người giữ hải đăng, sinh tồn 5 phút, góc nhìn sau lưng | Giai đoạn 0 và 1, Agent mới, chỉ có toolkit và prompt, không hỏi lại được | Ra bản chơi được sau khoảng 18 phút, không cần can thiệp. 58/58 mục đạt, bot giỏi thắng 8/8 (đã chạy lại độc lập). Tự dừng đúng cửa giai đoạn 2 và nói rõ phần chưa thử | 12 góp ý: cửa giai đoạn 1 mâu thuẫn, thiếu mã mẫu, thiếu hướng dẫn cài bộ đóng gói, cách hỏi trái nhau, đường dẫn mơ hồ... Đã sửa hết |
| 25/12/2026 | Cùng game trên, đi tiếp | Giai đoạn 2, phần hình: một góc mẫu, đêm và bình minh, tự soi 5 vòng | Từ khối tạm thành cảnh hoạt hình rõ phong cách sau khoảng 21 phút; luật chơi không đổi, 58/58 và bot 8/8 (chạy lại độc lập). Còn yếu: cây dừa, đá ngoài biển, nét mặt cau có. Chưa đo máy thật, chưa có người duyệt | Thiếu lớn nhất là công thức cụ thể: đã thêm `templates/godot/hinh_anh/` (chạy được ngay trong dự án trống), bảng số ánh sáng, nguồn mẫu có link, công cụ ghép ảnh, hai quy tắc mới |

**Giới hạn của lần này:** không có Agent đối chứng làm cùng đề mà không có toolkit, nên **chưa kết luận được toolkit giúp nhanh hay tốt hơn**. Agent có thấy mục lục bộ nhớ của dự án gốc do hệ thống tự chèn, nên không sạch hoàn toàn. Chưa thử điện thoại, đóng gói, và chưa có người thật chơi.

**Lần sau:** chạy cặp đối chứng trên máy hoặc tài khoản không có bộ nhớ của dự án gốc, và cho đi tiếp giai đoạn 3 với bộ công thức hình mới.
