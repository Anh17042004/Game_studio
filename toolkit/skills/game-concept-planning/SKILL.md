---
name: game-concept-planning
description: Biến một ý tưởng game mơ hồ thành đề bài đã chốt, vòng chơi cốt lõi, phạm vi bản đầu và lộ trình có thứ tự phụ thuộc. Dùng trước khi viết dòng mã đầu tiên, khi nhận tài liệu thiết kế dài, hoặc khi đổi hướng lớn. (game concept, GDD, MVP, core loop, scope, task breakdown)
---

# Từ ý tưởng tới kế hoạch

**Trạng thái:** Experimenting. Rút từ những chỗ dự án gốc phải làm lại; bản thân quy trình này chưa được chạy từ đầu.

**Đầu vào:** prompt ý tưởng (mẫu: `toolkit/templates/game-idea-prompt.md`).
**Đầu ra:** một tệp kế hoạch theo `toolkit/templates/game-plan.md`.

## Bước 1. Tìm những chỗ hiểu sai sẽ phải làm lại

Đọc ý tưởng, tự điền bảng này. Ô nào suy ra được thì điền và ghi là giả định. Ô nào không suy ra được **và** đổi hướng dự án thì hỏi, gộp một lượt, tối đa bốn câu.

| Quyết định | Vì sao đắt nếu sai |
|---|---|
| 2D hay 3D, góc máy quay | Đổi là bỏ gần hết mã và hình |
| Mức hình ảnh: một ảnh hay một game làm đích | "Đẹp" của mỗi người khác nhau |
| Máy đích yếu nhất | Quyết định renderer và ngân sách hình |
| Một mình, cùng wifi hay online | Online sửa vào mọi hệ thống |
| Ngân sách và giấy phép | Quyết định nguồn tài nguyên |
| Thứ người chơi giữ lại sau mỗi trận | Đụng tới cân bằng và lưu trữ |

*Ca thật:* người dùng nói "game giống Free Fire". Agent làm bản 2D nhìn từ trên xuống rồi mới biết họ muốn 3D sau lưng. "Giống X" thì **mặc định giữ góc nhìn của X**, và hỏi lại nếu định làm khác.

## Bước 2. Vòng chơi cốt lõi

Viết đúng ba dòng:
- **30 giây:** người chơi liên tục làm gì.
- **Một trận:** bắt đầu yếu thế nào, căng dần ra sao, kết thúc bằng gì.
- **Nhiều trận:** vì sao chơi tiếp.

Ghi luôn **thời lượng trận** và mốc giờ các sự kiện. Đây là con số quyết định các hệ thống khác có kịp diễn ra hay không.

## Bước 3. Phạm vi

Chia ba cột: *Bản đầu* / *Để sau* / *Không làm*. Bản đầu chỉ chứa thứ mà thiếu nó thì vòng chơi không khép kín. Cột *Không làm* bắt buộc có nội dung: nó chặn các đề xuất lạc hướng về sau.

## Bước 4. Nhận tài liệu dài từ chủ dự án

1. Lập bảng: tài liệu viết gì / đang có gì / làm theo, làm khác hay để sau / lý do.
2. Thứ công nghệ không làm được thì nói ngay kèm cách thay thế, không lẳng lặng bỏ.
3. Gộp thành **một** bản thiết kế hiện hành. Ghi ở đầu tệp: khi các bản khác nhau thì theo bản này.
4. Xin xác nhận đúng những chỗ làm khác, không bắt duyệt lại toàn bộ.

## Bước 5. Lộ trình theo phụ thuộc

Thứ tự mặc định cho game hành động 3D; bỏ dòng không dùng:
di chuyển và máy quay → một đòn đánh có cảm giác → một địch → thắng/thua → bản chạy trên máy đích → góc mẫu hình ảnh → chiêu và vật phẩm → bản đồ → tiến trình → âm thanh → chơi mạng.

Chơi mạng xếp cuối chỉ khi bản đầu không cần. Nếu cần thì ngay từ đầu phải tách "bấm gì" khỏi "kết quả gì".

Mỗi đợt ghi: kết quả nhìn thấy được, cách kiểm tra, thứ phải có trước.

## Tự kiểm

- [ ] Người lạ đọc kế hoạch và tả lại đúng một trận chơi.
- [ ] Mỗi giả định có đánh dấu là giả định.
- [ ] Cột *Không làm* có nội dung.
- [ ] Đợt đầu cho ra thứ chơi được.

Liên quan: `game-project-director` (cửa chuyển giai đoạn).
