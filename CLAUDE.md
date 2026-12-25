# Bí Cảnh Tranh Phong

Hai sản phẩm song song: **game** tiên hiệp 3D trong `game3d/` (việc chính) và **bộ toolkit** cho AI Agent làm game trong `toolkit/`.

## Đọc trước khi làm, đúng thứ tự
1. `thiet_ke/TRANG_THAI.md`: đang ở đâu, lỗi tồn, việc tiếp theo.
2. `toolkit/AGENT.md`: luật làm việc và khi nào mở skill nào. Tệp trạng thái của dự án này là `thiet_ke/TRANG_THAI.md`, không phải `docs/STATUS.md`.
3. `thiet_ke/TONG_HOP.md`: thiết kế hiện hành. Trước khi đề xuất hướng chơi, chế độ hay bản đồ mới, mở `thiet_ke/tai_lieu_goc/` tệp 3, 4 và 5 ra đối chiếu.

## Quyết định không tự đổi
- Camera 3D sau lưng, không súng; chơi với bot, và đấu tay đôi cùng wifi. Hướng tới Android.
- Từ 25/12/2026 game chính là **nhập vai theo cốt truyện** (`thiet_ke/tai_lieu_goc/` tệp 5): nhân vật chính **Diệp Viêm** đi từ Thanh Khê Trấn, tu vi giữ vĩnh viễn, bản đồ mở dần theo chương. Trận vòng bo 15–20 phút thành Bí Cảnh trong truyện, vẫn chơi riêng được; Bí Cảnh ép cảnh giới. Lời thoại tự viết, không chép truyện có sẵn.
- Nhân vật Bạch y đã duyệt. Đích phong cảnh: `thiet_ke/bi_canh/2_tien_son_phu_dao.png`.
- Ngân sách gần 0 đồng, tài nguyên phải được phép dùng thương mại, ghi vào `game3d/assets/licenses/NGUON.txt`.
- Không Python, không Blender. GDScript cho game, Node cho công cụ.
- Xong trọn Đông Thổ rồi mới sang vực khác.

## Cách làm với chủ dự án
- Chủ dự án không lập trình: trả lời tiếng Việt, lời thường. Xong hình mới nào thì gửi ảnh.
- Trước khi dựng hình mới: xem ảnh tham khảo, ưu tiên phim 3D tiên hiệp và Genshin Impact; chỉ để nhìn, không chép.
- Đẩy GitHub (kho đang công khai) và đóng gói APK chỉ khi chủ dự án bảo, mỗi lần một phép.

## Tích lũy
Sau việc quan trọng hoặc lỗi đáng nhớ: thêm một dòng vào `toolkit/knowledge/lessons.md`; đổi cách làm thì sửa skill sẵn có. Cập nhật `thiet_ke/TRANG_THAI.md` khi xong một việc trong lộ trình.

## Lệnh
```
game3d/tests/nap.sh          # nạp được không, chạy sau mỗi lần sửa
game3d/tests/<bộ>.sh         # một bộ kiểm tra; tối đa ba bộ cùng lúc
./choi_game_3d.sh            # chơi
```
