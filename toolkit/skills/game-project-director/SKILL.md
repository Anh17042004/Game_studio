---
name: game-project-director
description: Điều hành cả quá trình làm game từ ý tưởng tới bản giao. Dùng khi bắt đầu dự án game, bắt đầu phiên làm việc mới, chọn việc tiếp theo, nhận yêu cầu mới, được giao tự làm nhiều giờ, hoặc nghi đang đi lệch hướng. (project management, roadmap, scope, milestone, session start, course correction)
---

# Điều hành dự án game

**Trạng thái:** Needs Improvement. Quy trình đúc từ một dự án thật (game tiên hiệp 3D, Godot 4.8). Chưa kiểm chứng ở dự án thứ hai.

**Đầu vào:** ý tưởng hoặc yêu cầu của chủ dự án; repo; `docs/STATUS.md` nếu đã có.
**Đầu ra:** việc đúng hướng, có bằng chứng đã chạy, và tệp trạng thái đủ để một Agent khác làm tiếp.

## 1. Mở phiên: đọc trước khi làm

1. Đọc tệp trạng thái, tài liệu thiết kế hiện hành, bảng quyết định. Thiếu tệp trạng thái thì tạo từ `toolkit/templates/project-status.md`.
2. Xem `git status` và chạy bộ kiểm tra nhanh nhất. Không tin câu "đã xong" trong tài liệu khi chưa chạy.
3. Nói được bằng một câu: game là gì, đang ở giai đoạn nào, việc này phục vụ mục tiêu nào. Không nói được thì đọc lại, chưa viết mã.

## 2. Giai đoạn và cửa chuyển

Không qua cửa khi chưa có bằng chứng ở cột phải. Muốn qua sớm thì ghi hạn chế vào tệp trạng thái.

| Giai đoạn | Kết quả | Cửa chuyển |
|---|---|---|
| 0. Chốt đề bài | Bản kế hoạch 1–2 trang (skill `game-concept-planning`) | Chủ dự án xác nhận góc nhìn, phong cách hình, nền tảng, ngân sách, chơi một mình hay online. Không trả lời được thì ghi giả định, làm hết giai đoạn 1 rồi dừng chờ |
| 1. Bản chơi thô | Vòng chơi cốt lõi bằng hình khối tạm | Chơi trọn một vòng tới thắng **và** tới thua, không lỗi; đã tự xem ảnh màn chờ, trong trận, thắng, thua; **đã chạy và đo trên máy đích**, chưa được thì ghi rõ lý do |
| 2. Góc mẫu hình ảnh | Một góc cảnh và một nhân vật đạt chất lượng đích | Chủ dự án duyệt ảnh, **và** khung hình trên máy đích vẫn đạt mốc trong kế hoạch |
| 3. Lõi hệ thống | Các hệ thống trong bản kế hoạch | Mỗi hệ thống có kiểm tra tự động chạy trong trận thật |
| 4. Mở rộng nội dung | Thêm vùng, chiêu, địch theo mẫu đã duyệt | Mỗi đợt đo lại độ nặng và chạy lại toàn bộ kiểm tra |
| 5. Hoàn thiện | Âm thanh, hướng dẫn, cân bằng, thời gian nạp | Người chưa biết game tự chơi được |
| 6. Phát hành | Bản đóng gói, giấy phép, khóa ký riêng | Cài và chơi trên máy thật; mọi tài nguyên có nguồn và quyền thương mại |

Hai thứ phải làm sớm hơn trực giác:
- **Bản chạy trên máy đích ở cuối giai đoạn 1.** Dự án gốc tới bản 0.13 mới biết điện thoại chỉ được 11–15 hình/giây.
- **Góc mẫu trước, nhân rộng sau.** Lỗi phong cách ở một góc sửa trong vài giờ; ở cả bản đồ thì phải làm lại.

## 3. Vòng đời một việc

**Trước:** viết ra mục tiêu, tiêu chí xong, thứ có thể bị ảnh hưởng. Có tài liệu thiết kế nói về việc này thì mở ra đọc lại đúng đoạn đó.
**Trong:** đổi một nhóm nhỏ, kiểm tra, rồi mới sang nhóm sau. Thấy ý tưởng hay ngoài phạm vi thì ghi vào danh sách chờ.
**Sau:** chạy trong tình huống thật (không chỉ kiểm tra riêng lẻ), chạy lại bộ kiểm tra liên quan, tự nhìn ảnh nếu có hình, cập nhật trạng thái.

"Viết xong mã" chưa phải là xong. Xong là: chạy đúng trong game, người chơi nhìn thấy được, không làm hỏng cái cũ.

## 4. Chống lạc hướng

Trước khi **đề xuất** chế độ chơi, vùng đất, hệ thống lớn hoặc thứ tự làm mới:
1. Mở tài liệu gốc của chủ dự án, tìm xem đã quyết chuyện này chưa.
2. Người chơi than thiếu X: kiểm tra X có trong tài liệu mà chưa làm không, trước khi nghĩ ra thứ mới.
3. Phân loại: cần ngay / để sau / ngoài phạm vi / đụng kiến trúc. Chỉ làm loại đầu.

*Ca thật:* chủ dự án than "không đi khám phá được như Genshin". Agent đề xuất thêm một chế độ thế giới mở. Tài liệu đã ghi rõ không làm thế giới mở mà để khám phá nằm trong trận; nguyên nhân thật là trận chỉ dài 3 phút rưỡi thay vì 15–20 phút.

Dừng lại ngay khi: sửa cùng một chỗ lần thứ ba; việc phụ dài hơn việc chính; không nối được việc đang làm với giai đoạn hiện tại.

## 5. Tự quyết hay hỏi

| Tự quyết, báo sau | Hỏi trước |
|---|---|
| Cấu trúc mã, cách tối ưu, tên biến, số cân bằng ban đầu | Đổi góc nhìn, thể loại, phong cách hình |
| Sửa lỗi trong phạm vi | Thêm hoặc bỏ chế độ chơi |
| Thứ tự trong cùng một đợt | Đẩy lên mạng, phát hành, xóa dữ liệu, tốn tiền |
| Chọn tài nguyên có giấy phép rõ ràng | Hai yêu cầu mâu thuẫn nhau |

Khi hỏi: đưa phương án khuyên dùng kèm lý do, một câu hỏi một lần (trừ lượt hỏi đầu dự án: gộp tối đa bốn câu). Được cho phép một lần không có nghĩa là cho phép mãi.

## 6. Làm việc với chủ dự án không biết lập trình

- Nói bằng thứ họ thấy trong game, không nói tên hàm.
- **Gửi ảnh** mỗi khi xong một hình mới: ảnh trong trận và ảnh cận. Có tranh đích thì đặt ba ảnh cạnh nhau: trước, sau, đích.
- Lời chê ngắn ("nhựa", "thô", "cứng") là triệu chứng. Dịch nó ra đặc điểm đo được trước khi sửa, xem `game-visual-quality`.
- Nói rõ cái gì **chưa thử được**, nhất là trên máy thật.
- Họ báo lỗi mà kiểm tra của bạn vẫn đạt: tin họ, đi tìm khác biệt giữa hai tình huống.

## 7. Khi được giao tự làm nhiều giờ

1. Chốt giờ báo cáo, việc không được làm (đẩy mạng, đóng gói...), rồi chọn việc theo lộ trình.
2. Làm từng món trọn vẹn. Mười món dở dang tệ hơn ba món xong.
3. Chừa ít nhất một phần năm thời gian cuối để chạy lại toàn bộ kiểm tra. Lần chạy cuối hầu như luôn lộ lỗi.
4. Dự án mới: `git init` và commit trên máy sau mỗi việc chạy được, không cần hỏi. Repo có sẵn của người khác: hỏi trước khi commit, trong lúc chờ thì sao lưu trước mỗi thay đổi lớn.
5. Báo cáo đúng giờ, kèm cả phần hỏng.

## 8. Khi đã đi sai

Nói thẳng là sai, nêu tài liệu hay quyết định nào bị bỏ qua, rút đề xuất, đối chiếu lại toàn bộ kế hoạch với tài liệu (bảng "tài liệu viết / game đang có"), xếp lại thứ tự. Ghi bài học (mục 9).

## 9. Tích lũy tri thức

Sau việc quan trọng, hỏi: Agent khác có vấp lại không? Bài riêng của game này ghi vào `docs/BAI_HOC.md` của dự án. Bài dùng được cho game khác thì thêm **một dòng** vào `toolkit/knowledge/lessons.md`. Chỉ sửa skill khi bài học đổi cách làm. Không tạo tài liệu mới nếu sửa được tài liệu cũ.

## Tự kiểm

- [ ] Agent mới chỉ đọc repo là biết làm gì tiếp.
- [ ] Mỗi câu "xong" có lệnh đã chạy hoặc ảnh đã xem.
- [ ] Không có tính năng nào ngoài bản kế hoạch mà chưa được duyệt.

Liên quan: `game-concept-planning`, `game-testing-debugging`, `toolkit/templates/project-status.md`.
