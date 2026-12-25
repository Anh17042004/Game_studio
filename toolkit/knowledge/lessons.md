# Sổ bài học

Mỗi bài một dòng. Đây là nơi ghi **đầu tiên**; khi một bài đổi cách làm thì mới sửa skill tương ứng.

- **Lỗi do:** A = Agent, Y = yêu cầu chưa rõ, T = thiết kế hệ thống, C = công nghệ hoặc môi trường.
- **Phạm vi:** Chung (mọi game) / Thể loại (hành động, sinh tồn) / Godot / Riêng (chỉ game gốc).
- **Trạng thái:** Proposed, Experimenting, Validated, Needs Improvement, Deprecated. "Validated" chỉ có nghĩa trong phạm vi đã ghi.

## Điều hành và định hướng

| Tình huống | Nguyên nhân gốc | Bài học | Lỗi do | Phạm vi | Trạng thái |
|---|---|---|---|---|---|
| Làm bản 2D rồi phải bỏ, chuyển sang 3D sau lưng | Không chốt góc nhìn; "giống Free Fire" đã ngầm nói | Giống game X thì mặc định giữ góc nhìn của X, hỏi trước khi làm khác | A, Y | Chung | Validated |
| Đề xuất thêm chế độ thế giới mở, trái tài liệu | Nghe lời than rồi nghĩ giải pháp mới, không mở tài liệu | Mở tài liệu gốc trước mọi đề xuất hướng; lời than thường là "tài liệu có mà chưa làm" | A | Chung | Validated |
| Dựng góc mẫu vùng thứ hai khi vùng đầu chưa trọn | Thích cái mới hơn hoàn thiện cái cũ | Xong trọn một vùng rồi mới nhân rộng | A | Chung | Validated |
| Trận chỉ 3 phút rưỡi, khám phá không kịp diễn ra | Thời lượng trận không nằm trong tiêu chí xong | Ghi thời lượng trận và mốc sự kiện ngay từ kế hoạch | A, T | Thể loại | Validated |
| Kinh nghiệm nằm trong hội thoại và bộ nhớ riêng của Agent | Không có tệp trạng thái trong repo | Trạng thái, quyết định, lỗi tồn phải nằm trong repo | A | Chung | Validated |
| Tính sai thời gian, báo cáo trễ | Lần chạy cuối luôn lộ lỗi mới | Chừa khoảng một phần năm thời gian cuối cho kiểm tra | A | Chung | Experimenting |

## Hình ảnh

| Tình huống | Nguyên nhân gốc | Bài học | Lỗi do | Phạm vi | Trạng thái |
|---|---|---|---|---|---|
| Nhân vật ghép bằng mã, mặt và tóc rất xấu | Mã không thay được họa sĩ ở vật cận cảnh | Duyệt tranh → công cụ ảnh sang 3D → chiếu lại mặt từ tranh → gắn xương | A | Chung | Validated |
| Mặt từ công cụ ảnh sang 3D bị hỏng mắt | Độ nét ảnh màu không đủ cho mặt | Chiếu lại mặt từ tranh chính diện lên lưới | C | Chung | Validated (một nhân vật) |
| Chiêu "nhựa", "cứng" | Khối trơn, chuyển động nguyên khối | Xương, lấy đà, hai cỡ biến thiên màu; soi chính diện và nghiêng | A | Chung | Validated |
| Áp phong cách góc mẫu cho cả bản đồ, vẫn bị chê "khối vuông ghép" | Góc mẫu dùng đá quét ảnh, phần còn lại dùng khối ghép | Nhân rộng cả **nguồn hình** của góc mẫu, không chỉ màu và ánh sáng | A | Chung | Validated |
| Nặn lại đá và cây bằng mã | Thử thay thế mẫu của họa sĩ | Tốt hơn khối ghép, vẫn chưa ngang game lớn; ưu tiên bộ mẫu có giấy phép | A | Chung | Needs Improvement |
| Máy quay đấu chiêu quá sát | Khen chi tiết, mất quy mô | Thấy trọn hai bên và trời đất, chỉ lại gần lúc văng | A | Thể loại | Validated |
| Đá nặn bằng mã qua ba lần sửa vẫn như cục đất phủ cỏ | Công thức tạo mặt phẳng ngẫu nhiên không có khe nứt và mặt vỡ thật; thêm công sức không thêm chất | Vật tự nhiên nhìn gần: lấy hình khối từ mẫu quét thật có giấy phép mở, chỉ giữ cách tô màu của game. In hướng mặt và khe/gờ vào một ảnh chung nên vẫn đúng phong cách và không thêm lượt vẽ. Tìm nguồn trước, nặn bằng mã sau cùng | A | Chung | Experimenting (nhìn đạt hơn rõ, chủ dự án chưa duyệt) |
| Hổ nặn bằng mã, qua ba lần sửa vẫn xám và cứng | Mặt, cơ, vằn cần tay họa sĩ | Giữ bộ xương và dáng diễn đang có, chỉ nắn lưới của mẫu cho khớp các khớp rồi thay hình: chiêu, luật và kiểm tra không phải viết lại (game gốc: `tools/ho_that.gd`) | C | Chung | Experimenting |
| Cây dựng bằng mã nhìn gần thì thô, mẫu tải về thì nặng và lệch phong cách | Dáng thân cần tay họa sĩ, còn tán lá cần thống nhất cả game | Lấy thân và chỗ mọc lá từ mẫu, bỏ lá của mẫu, đắp chùm lá vẽ tay của game lên; số tam giác trong khung hình giữ nguyên | A | Chung | Experimenting |
| Linh thú thay hình xong bị chê bé | Chỉ so với con cũ, không so với cảnh và người chơi | Thần thú phải đo bằng cảnh quanh nó: cao cỡ 20 mét, cổng thành chỉ tới bụng; phóng hình, lùi máy quay, giữ thời gian né và vùng trúng rồi đo lại tỉ lệ trúng | A | Thể loại | Experimenting |

## Lối chơi

| Tình huống | Nguyên nhân gốc | Bài học | Lỗi do | Phạm vi | Trạng thái |
|---|---|---|---|---|---|
| Báo "thắng mà địch không mất máu" | Có mất máu, nhưng thanh máu ẩn và địch bị lửa che | Tác dụng phải nhìn thấy được mới tính là xong | A | Chung | Validated |
| Chiêu rộng chỉ trúng người bị khóa | Sát thương gắn với mục tiêu, không gắn với vùng | Chiêu vùng quét mọi người trong vùng; kiểm tra với ít nhất hai mục tiêu | A | Thể loại | Validated |
| Lửa còn cháy mà không trừ máu | Hình và sát thương có thời hạn riêng | Một nguồn thời hạn cho cả hình lẫn tác dụng | T | Thể loại | Validated |
| Chiêu lớn khó trúng | Có báo trước nhưng không có công cụ giữ địch | Khóa mục tiêu nhẹ kèm làm chậm: tỉ lệ trúng bot biết né từ 86% lên khoảng 95% | T | Thể loại | Validated (với bot) |
| Hóa khổng lồ thì chậm và yếu | Phóng to hình mà không đổi luật chơi | Biến hình phải có tốc độ, tầm đánh, năng lực và điểm yếu riêng | T | Thể loại | Validated |
| Phóng to một con rồng xong thì hợp kỹ khác tự nhiên đánh trúng rộng hơn | Hai chiêu dùng chung một hàm va chạm, sửa số ngay trong hàm | Đổi cỡ thì truyền hệ số vào hàm dùng chung; đổi xong chạy cả bộ kiểm tra của những chiêu gọi hàm đó | A | Chung | Validated |
| Sự kiện giữa trận không bao giờ hiện ở một số trận | Điểm mở cố định nằm ngoài vòng an toàn | Sự kiện có vị trí phải chọn chỗ theo vòng an toàn hiện tại | A | Thể loại | Validated |

## Kỹ thuật và kiểm tra

| Tình huống | Nguyên nhân gốc | Bài học | Lỗi do | Phạm vi | Trạng thái |
|---|---|---|---|---|---|
| Khựng lần đầu tung chiêu | Engine dịch shader lúc vẽ lần đầu | Hâm nóng mọi chiêu sau màn chờ | C | Godot | Validated |
| Điện thoại 11–15 hình/giây, phát hiện muộn | Chỉ đo trên máy dựng game | Có bản chạy trên máy đích từ giai đoạn đầu, có nút đo trong game | A | Chung | Validated |
| Sửa fps theo phỏng đoán | Không có bảng so với cách làm đã biết | Tra cách game lớn, lập bảng, đo trước và sau | A | Chung | Experimenting (chưa đo lại trên điện thoại) |
| Thêm một vật, cả bản đồ xê dịch | Dùng chung bộ sinh số ngẫu nhiên | Mỗi vùng một bộ sinh riêng | T | Chung | Validated |
| Lỗi dò mãi "không xuất hiện" | Đổi dấu nháy làm tham số khác lệnh gốc | Lặp lại lỗi bằng nguyên văn lệnh đã làm nó xuất hiện | A | Chung | Validated |
| Lỗi lặp mỗi khung hình mà bảng tổng kết báo đạt | Bộ lọc nhật ký chỉ tìm một loại chữ | Lọc cả lỗi engine; so tổng số mục đạt với lần trước | A | Chung | Validated |
| Không biết hiệu ứng nào gây lỗi trong hàng trăm hiệu ứng ẩn danh | Nhật ký chỉ chỉ vào vòng lặp gọi chung | Ghi nơi tạo vào từng hiệu ứng (`Engine.capture_script_backtraces`) trên một **bản sao** rồi chạy lại: ra đúng dòng sau một lượt | A | Godot | Validated |
| Mọi kiểm tra đạt mà giao diện dồn vào một góc | Không ai mở ảnh ra xem ở bản thô | Chụp và xem ảnh ngay từ giai đoạn 1 | A | Chung | Validated (lần kiểm chứng) |
| Kiểm tra cảm ứng hỏng dù mã đúng | `--headless` luôn mở cửa sổ 64×64 | Nhân tọa độ chạm với `root.get_final_transform()` | C | Godot | Validated (lần kiểm chứng) |
| Bot bị kéo về chỗ cũ rất xa | Quy tắc gỡ kẹt không biết bot vừa bị dịch chuyển | Quy tắc cứu hộ phải có giới hạn khoảng cách | A | Thể loại | Experimenting |
| Ghi đè mất màn hình chờ | Tạo tệp trùng tên, không kiểm tra | Xem tên đã có chưa trước khi ghi; sao lưu khi chưa commit | A | Chung | Validated |
| Nhạc nền chỉ phát một lượt | Hiểu sai giá trị lặp trong tệp nhập | Kiểm tra âm thanh quá độ dài một lượt | A | Godot | Validated |
| Chụp ảnh thử treo vĩnh viễn ở vài góc máy, mã không lỗi | Máy vẽ phần mềm (Mesa llvmpipe) tự khóa luồng: tiến trình ngủ, không tốn CPU, đổi góc hoặc đặt `LP_NUM_THREADS=4` thì có khi qua | Luôn bọc `timeout -k`; nhìn trạng thái luồng trước khi nghi shader; đổi góc chụp chút ít rồi đi tiếp | B | Godot trên Linux không có GPU | Experimenting |
| Thêm bot vào nơi vốn viết cho một người chơi, luật cũ gãy ngầm (thú canh hồi sinh, hang bị cất khi còn người) | Một biến "khách" gánh cả việc của người lẫn trạng thái của nơi đó | Tách "ai đang ở trong" khỏi "nơi này đang mở hay đóng"; thử cả ba thứ tự: người trước, bot trước, một bên chết giữa chừng | A | Chung | Validated |

## Kiến thức nhận từ ngoài nhưng thực tế không theo được

Từ bộ skill mẫu mà chủ dự án cung cấp:

| Khuyên | Thực tế | Trạng thái |
|---|---|---|
| Dùng node `Decal` cho vết chiêu | Không có trong `gl_compatibility`; thay bằng tấm lưới mỏng ôm đất | Deprecated với renderer này |
| Không dùng renderer nặng, giữ `Mobile` hoặc `Compatibility` | Đúng, đã theo | Validated |
| Gom vật lặp vào MultiMesh, bóng không đen, sương xa | Đúng, đã theo | Validated |
| Ba tầng độ cao cho cảm giác rộng | Đã dựng, giúp bản đồ 370 mét có chiều sâu | Experimenting |
| Bảng màu cho năm vùng | Mới dùng làm hướng, chưa thử hết | Proposed |
