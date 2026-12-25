---
name: game-testing-debugging
description: Kiểm tra tự động cho game và tìm nguyên nhân gốc của lỗi, kể cả lỗi lúc có lúc không. Dùng sau mỗi thay đổi, khi kiểm tra hỏng, khi người chơi báo lỗi mà kiểm tra vẫn đạt, khi bot kẹt hoặc hành xử lạ, trước khi báo "xong". (testing, regression, flaky, root cause, headless, bot soak test)
---

# Kiểm tra và tìm lỗi trong game

**Trạng thái:** Validated trong dự án gốc (hơn 1.500 mục kiểm tra, chạy không cần màn hình). Ví dụ dùng Godot, nguyên tắc dùng được cho engine khác.

## 1. Ba lớp kiểm tra

| Lớp | Bắt được | Chạy khi |
|---|---|---|
| Nạp được (vài giây) | Lỗi cú pháp, thiếu lớp, shader hỏng | Sau **mỗi** lần sửa |
| Từng luật | Sát thương, hồi chiêu, điều kiện | Sửa hệ thống đó |
| Trận thật do bot đánh, nhiều hạt giống ngẫu nhiên | Kẹt, vật đã xóa, sự kiện không xảy ra, trận không kết thúc | Trước khi báo xong |

Lớp ba bắt nhiều lỗi thật nhất. Hai lỗi "vật đã bị xóa" chỉ lộ sau hàng chục trận.

Mã mẫu cho Godot: `toolkit/templates/godot/`.

Cách viết:
- Khung hình cố định và chạy nhanh hơn thời gian thật (Godot: `--headless --fixed-fps 60`), có hệ số tua đồng hồ trận.
- Mỗi mục in một dòng `ĐẠT` hoặc `HỎNG` kèm **con số đo được**, không chỉ đúng/sai.
- Đo cái người chơi cảm nhận: "đứng yên quá 6 giây liền", "bot đi tới nơi trong 40 giây".
- Đặt lại trạng thái trước khi đo: vận tốc, choáng, hồi chiêu, ý định của bot. Đà còn sót của chiêu trước từng làm hỏng một mục kiểm tra đúng.

**Tách "đúng luật" khỏi "cân bằng".** Mỗi trận chỉ xét có kết thúc đúng luật không. Tỉ lệ thắng xét riêng trên nhiều trận, với bot giỏi, bot vụng và bot đứng yên.

**Kiểm tra đạt vẫn phải xem ảnh.** Từng có lần mọi mục đều đạt trong khi giao diện dồn hết vào một góc.

## 2. Nguyên tắc "đếm đủ"

Số mục đạt giảm mà không có mục hỏng nghĩa là kiểm tra **ngừng giữa chừng**. So tổng số với lần trước.
Bảng tổng kết phải lọc cả lỗi engine ghi ra, không chỉ dòng `HỎNG`. Một lỗi lặp mỗi khung hình từng nằm im trong lúc bảng tổng kết báo "tất cả đạt", vì chỉ lọc chữ `SCRIPT ERROR` còn engine in `ERROR`.

## 3. Quy trình tìm nguyên nhân gốc

1. **Lặp lại lỗi bằng đúng lệnh đã làm nó xuất hiện.** Sao chép nguyên lệnh, kể cả dấu nháy. Đổi cách truyền tham số là đổi tình huống.
2. **Đo tần suất:** chạy 5–10 lần. Hỏng mọi lần là lỗi chắc chắn; hỏng vài lần là lỗi phụ thuộc ngẫu nhiên. Cả hai đều là lỗi cho tới khi chứng minh ngược lại.
3. **In trạng thái thật** đúng lúc hỏng, rồi theo từng khung hình nếu cần. Đừng sửa theo phỏng đoán.
4. **Nêu giả thuyết và cách bác bỏ nó.** Sửa xong mà con số đo không đổi thì giả thuyết sai: gỡ bản sửa đó hoặc chứng minh nó đáng giữ vì lý do khác.
5. **Hỏi: lỗi ở game hay ở bài kiểm tra?** Chỉ sửa bài kiểm tra khi giải thích được vì sao game đúng.
6. Sửa ở nguyên nhân, chạy lại mục đó nhiều lần, rồi chạy cả bộ.
7. Tìm chỗ khác có cùng kiểu lỗi.

*Ca thật:* sự kiện giữa trận "không mở". Tưởng do may rủi. In ra thì thấy điểm mở nằm ngoài vòng an toàn nên bị đóng ngay: trong nhiều trận thật, người chơi không bao giờ thấy sự kiện đó.

## 4. Khi người chơi báo lỗi mà kiểm tra vẫn đạt

Kiểm tra trong trận thật thay vì sân tập, nhìn bằng ảnh chụp thay vì đọc số, thử ở máy chậm. Ba khả năng theo thứ tự hay gặp: tác dụng có nhưng **không nhìn thấy được**; chỉ đúng với mục tiêu bị khóa mà không đúng với cả vùng; lệch nhau khi khung hình hoặc mạng chậm.

## 5. Thế giới sinh bằng số ngẫu nhiên

- Các phần cảnh dùng chung một bộ sinh số: thêm một lần gọi ngẫu nhiên là **mọi thứ phía sau đổi chỗ**. Cho mỗi vùng một bộ sinh riêng ngay từ đầu; lỡ dùng chung thì giữ nguyên số lần gọi.
- Sửa cảnh xong, chạy lại kiểm tra đường đi: cây đá có thể mọc chắn lối.
- Va chạm của đá phức tạp: dùng nhiều khối lồi. Lưới lõm tạo kẽ giữ người.
- Bot cần quy tắc tự gỡ kẹt, và quy tắc đó phải quên chỗ cũ khi bot vừa bị dịch chuyển đi xa.

## 6. Kỷ luật khi chạy

- Tối đa ba bộ cùng lúc; máy quá tải sinh lỗi giả do hết giờ.
- Không sửa mã trong lúc kiểm tra đang chạy trên cùng thư mục. Cần thì chép ra bản sao.
- Trước khi tạo tệp mới, xem tên đó đã có chưa. Từng có lần ghi đè mất màn hình chờ.
- Lệnh có thể treo thì luôn kèm giới hạn thời gian.

## Chụp song song

Hai lệnh `xvfb-run -a` khởi động cùng lúc có thể giành cùng một màn hình ảo: một bên thoát ngay, không báo gì, dễ tưởng là game hỏng. Cho mỗi lệnh một số riêng: `xvfb-run -n 151 ...`, `xvfb-run -n 152 ...`.

## Tự kiểm trước khi báo "xong"

- [ ] Nạp được, không lỗi engine nào trong nhật ký.
- [ ] Bộ liên quan đạt, tổng số mục không giảm.
- [ ] Đã chạy trận thật nhiều hạt giống.
- [ ] Mục còn hỏng được ghi ra với con số, không giấu.
