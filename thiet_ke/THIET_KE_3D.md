# Bí Cảnh Tranh Phong: bản thiết kế 3D (bản nháp 2, 23/12/2026)

Tên game là tên tạm. Mọi con số là điểm xuất phát để chơi thử rồi chỉnh, chưa phải số cuối.

## 1. Game trông và chơi thế nào

- **Góc nhìn:** 3D sau lưng nhân vật như Free Fire, xoay được 360 độ.
- **Phong cách:** tiên hiệp bán tả thực như hoạt hình 3D Trung Quốc. Đất, đá, cây dùng ảnh chụp thật; nhân vật theo ba tranh đã duyệt trong thư mục `nhan_vat/`.
- **Một trận:** rơi vào bí cảnh, nhặt pháp bảo và bí kíp, ghép thành chiêu, đột phá cảnh giới, sống sót cuối cùng.
- **Bản đầu:** offline, đấu với bot, trên Android.

## 2. Camera và thao tác

| Thao tác | Trên điện thoại | Trên máy tính |
|---|---|---|
| Di chuyển | Cần ảo bên trái, đẩy hết cỡ để chạy nhanh | W A S D |
| Xoay camera | Vuốt nửa phải màn hình | Di chuột |
| Gần / xa | Chụm hai ngón, từ 3 đến 7 mét | Lăn chuột |
| Đánh thường | Nút lớn góc phải, giữ để chém liên hoàn ba nhát; địch gần thì tự lao tới, địch xa thì phóng kiếm khí | Chuột trái |
| Chiêu 1 | Nút chiêu của pháp bảo 1: bấm để tung nhanh, giữ và kéo để ngắm | Q |
| Chiêu 2 | Nút chiêu của pháp bảo 2, cách bấm giống Chiêu 1 | E |
| Chiêu 3 | Tuyệt kỹ, hiện ổ khóa cho tới khi đạt Kim Đan | R |
| Lướt | Nút ngay cạnh nút đánh, để né cho kịp | Shift |
| Nhảy | Nút nhỏ bên trái nút Lướt | Phím Cách |
| Ngự kiếm | Bấm Nhảy lần nữa khi đang trên không. Giữ Nhảy để lên cao, chạm nhẹ để đáp; Lướt để tăng tốc; đang bay thì đánh thường là chưởng | Phím Cách, Shift |
| Đột phá | Chỉ hiện khi đủ linh thạch | F |
| Đan dược | Không có nút: chạm vào là dùng ngay nếu đang thiếu máu | Như bên trái |
| Đổi đồ | Chỉ hiện khi đứng cạnh món đồ | G |

**Bố trí nút:** đúng 6 nút cố định gồm 1 đánh thường, lướt, nhảy và 3 chiêu. Ba chiêu xếp thành cung quanh nút đánh để ngón cái phải với tới hết. Vùng trống bên phải dùng để xoay camera.

![Bố trí nút](bo_tri_nut.png)

**Để thao tác mượt:**
- Nhân vật xoay người theo hướng chạy, tăng tốc và dừng có đà, không giật.
- Chân chạy khớp với tốc độ, chuyển giữa đứng, chạy và đánh được hòa dần.
- Vừa chạy vừa đánh được: thân trên ra chiêu, chân vẫn chạy.
- Bấm sớm một chút trước khi đòn cũ xong thì đòn sau vẫn được nhận.
- Lướt cắt ngang được động tác đánh, để người chơi luôn có cách né.
- Camera tự lùi khi vướng tường, không xuyên vật thể.
- Có hỗ trợ ngắm nhẹ về phía địch gần tâm màn hình.
- Cho chỉnh độ nhạy, khoảng cách camera và vị trí nút trong phần cài đặt.

## 3. Nhân vật

Năm nhân vật ứng với năm linh căn, dùng chung một bộ xương nên một động tác làm ra dùng được cho cả năm. Dùng bí kíp chính đúng linh căn thì tác dụng hệ mạnh thêm 5%. Nội tại nhỏ để tạo cá tính, không quyết định thắng thua.

| Nhân vật | Linh căn | Vai trò | Ngoại hình | Nhận ra từ xa nhờ | Nội tại |
|---|---|---|---|---|---|
| **Thanh Vân** | Kim | Kiếm tu, dễ chơi | Nam, tóc đen búi cao, áo trắng xanh, đai ngọc | Dải lụa xanh bay sau lưng | Lướt hồi nhanh hơn 10% |
| **Nguyệt Dao** | Thủy | Pháp tu, đánh xa | Nữ, tóc dài tím than, áo choàng lam nhạt, trâm trăng khuyết | Vòng trăng sau vai | Hồi chiêu ghép nhanh hơn 6% |
| **Thạch Kiên** | Thổ | Thể tu, chịu đòn | Nam to khỏe, tóc ngắn, giáp vai đá, băng tay | Dáng to, giáp vai một bên | Khi đột phá giảm 30% sát thương nhận vào |
| **Hồng Liên** | Hỏa | Ma tu, liều lĩnh | Nữ, tóc đỏ buộc cao, áo đỏ đen, hoa sen đỏ bên hông | Tóc đỏ và tà áo đỏ | Hạ địch hồi thêm 8% máu |
| **Tô Diệp** | Mộc | Đan tu, sống dai | Nam trẻ, tóc nâu buộc lệch, áo lục, giỏ thuốc sau lưng | Giỏ thuốc và áo lục | Đan dược hồi thêm 15% |

**Thứ tự làm:** Thanh Vân trước, đủ mọi động tác. Chỉ khi chạy nhảy và đánh đã mượt mới làm bốn nhân vật còn lại.

### Động tác cần có

| Nhóm | Động tác | Nguồn dự kiến | Tình trạng |
|---|---|---|---|
| Di chuyển | Đứng, đi và chạy 8 hướng, chạy nhanh | Quaternius bộ 1 | Trang giới thiệu có nêu; cần tải về để xem bản miễn phí có đủ không |
| Nhảy, trượt | Nhảy, tiếp đất, trượt | Quaternius bộ 2 | Có trong danh sách bản miễn phí |
| Kiếm | Chuỗi đòn kiếm, kiếm lao tới | Quaternius bộ 2 | Có trong danh sách bản miễn phí |
| Trúng đòn | Bị đẩy lùi | Quaternius bộ 2 | Có trong danh sách bản miễn phí |
| Gục ngã | Ngã xuống | Quaternius bộ 1 | Trang có nêu; cần xem có miễn phí không |
| Lướt né | Lướt hoặc lộn | Chưa xác nhận | Dự phòng: dùng động tác trượt kèm vệt sáng |
| Chưởng, bắt ấn | Đẩy chưởng, giơ tay thi pháp | **Chưa có nguồn** | Tôi tự dựng trên bộ xương |
| Ngồi thiền đột phá | Ngồi xếp bằng, bay nhẹ | **Chưa có nguồn** | Tôi tự dựng trên bộ xương |

## 4. Cấp độ: cảnh giới trong trận

Bắt đầu trận ai cũng ở Luyện Khí. Đột phá bằng linh thạch, phải ngồi yên 2,5 giây; bị đánh trúng thì gián đoạn nhưng không mất linh thạch. Máu, sức mạnh và số linh thạch lấy từ bản thử 2D đã cân bằng qua 80 trận máy tự đấu.

| Cảnh giới | Linh thạch để lên | Máu | Sát thương | Chiêu ghép | Mở khóa | Hình ảnh |
|---|---|---|---|---|---|---|
| **Luyện Khí** | – | 150 | ×1,0 | Tầng 1 | Chiêu cơ bản | Không hào quang |
| **Trúc Cơ** | 6 | 190 | ×1,2 | Tầng 2 | **Ô bí kíp phụ**, nhảy hai lần | Vòng khí xanh lam dưới chân |
| **Kim Đan** | 11 | 235 | ×1,42 | Tầng 3 | **Tuyệt kỹ** | Kim đan xoay trước ngực, viền vàng |
| **Nguyên Anh** | 17 | 290 | ×1,7 | Tầng 3 | Lướt trên không, tuyệt kỹ hồi nhanh hơn 25% | Bóng Nguyên Anh tím sau lưng |

**Khoảnh khắc đột phá:** mây tụ trên đầu, linh khí xoáy vào người, sét đánh xuống, sóng khí tỏa ra. Người ở xa cũng thấy cột sáng, nên đột phá luôn là một canh bạc.

## 5. Hệ, pháp bảo và chiêu thức

Xem bản đầy đủ: [NGU_HANH_VA_CHIEU_THUC.md](NGU_HANH_VA_CHIEU_THUC.md). Tóm tắt:

- 5 hệ chính (Kim, Mộc, Thủy, Hỏa, Thổ) và 5 dị hệ (Băng, Lôi, Phong, Dung, Vụ).
- 12 pháp bảo chia bốn nhóm Công, Pháp, Thủ, Khống; mỗi người mang hai món.
- 60 chiêu ngũ hành, 60 biến thể dị hệ, 12 tuyệt kỹ, 5 độn thuật.
- Khi chưa có bí kíp, chiêu vẫn dùng được nhưng không có tác dụng hệ.
- Khi chưa có pháp bảo, đánh thường là chưởng phong tầm xa, 9 sát thương mỗi chưởng.

## 6. Hiệu ứng chiêu thức

### Quy tắc chung
- **Mỗi hệ có màu và hình dáng riêng**, để người khó phân biệt màu vẫn nhận ra. Bảng màu của 10 hệ và hình ảnh từng pháp bảo nằm ở mục 9 của file ngũ hành.
- **Mỗi chiêu có 5 nhịp:** tụ lực, xuất chiêu, bay, trúng đích, dư âm.
- **Chiêu của địch có viền đỏ** ở vùng nguy hiểm, để luôn biết chỗ cần né.
- **Khựng hình khi trúng:** đòn thường không khựng, chiêu ghép khoảng 0,06 giây, tuyệt kỹ khoảng 0,12 giây.
- **Rung camera** chỉ mạnh ở tuyệt kỹ và đột phá, có nút tắt trong cài đặt.

### Dùng lại để nhẹ máy
Mọi chiêu ghép từ khoảng 16 mảnh dùng chung: vệt sáng, vòng sóng, quầng sáng, đốm sáng, tia thẳng, lưỡi lửa, giọt nước, dây leo, lá, mảnh đá, tinh thể băng, tia sét, xoáy gió, khói, vòng ấn, dấu trên đất. Đổi màu, kích thước và cách ghép là ra chiêu mới.

## 7. Hiệu năng

Các mốc dưới đây là mục tiêu tôi tự đặt, phải đo trên điện thoại thật mới biết đạt hay không.

| Hạng mục | Mục tiêu |
|---|---|
| Tốc độ | 60 hình/giây ở máy tầm trung, 30 ở máy yếu |
| Nhân vật | Khoảng 10.000 tam giác khi gần, 3.000 khi vừa, 1.000 khi xa |
| Số người thấy cùng lúc | Tối đa khoảng 8, người ở xa giảm số lần cập nhật động tác |
| Ánh sáng | Một nguồn mặt trời, còn lại nướng sẵn vào cảnh |
| Bóng đổ | Bóng thật chỉ cho người ở gần, còn lại dùng bóng tròn |
| Hiệu ứng | Ba mức Thấp / Vừa / Cao, tự giảm khi máy nóng |

- Tài liệu Godot nói đèn và bóng thời gian thực có thể quá sức máy yếu, nên khuyên nướng sẵn ánh sáng. Tài liệu cũng khuyên hạn chế nhân vật có xương và vật trong suốt.
- Godot có hai chế độ dựng hình hợp với điện thoại: một cho máy cũ, một cho máy mới hơn. Tôi sẽ thử cả hai trên máy của bạn rồi chọn.
- Cây, đá, cỏ giống nhau phải được gộp bằng tay, vì Godot không tự gộp trên điện thoại.
- Luật chơi vẫn dùng ngôn ngữ của Godot. Chỗ nào đo thấy nặng mới chuyển sang C++.

**Nếu máy yếu không chịu nổi, giảm theo thứ tự:** bóng đổ, số hạt hiệu ứng, khoảng nhìn xa, viền nhân vật, rồi mới tới số bot.

## 8. Nguồn hình 3D

| Cần gì | Nguồn | Giấy phép | Còn phải xác nhận |
|---|---|---|---|
| Nhân vật | Vẽ tranh bằng Z-Image (Apache 2.0), dựng 3D bằng [TRELLIS.2](https://huggingface.co/spaces/microsoft/TRELLIS.2) (MIT) | Hai giấy phép này cho dùng thương mại | Phải gắn xương, giảm số tam giác và gộp ảnh trước khi đo trên điện thoại |
| Đưa nhân vật vào Godot | [godot-vrm](https://github.com/V-Sekai/godot-vrm) | MIT, được dùng thương mại | Tác giả ghi phần tóc và áo bay còn cần tối ưu; chưa rõ chạy trên điện thoại ra sao |
| Động tác chung | [Quaternius bộ 1](https://quaternius.com/packs/universalanimationlibrary.html), [bộ 2](https://quaternius.com/packs/universalanimationlibrary2.html) | CC0, dùng tự do | Danh sách động tác miễn phí của bộ 1 |
| Cây, đá, cỏ | [Quaternius Nature MegaKit](https://quaternius.com/packs/stylizednaturemegakit.html) | CC0, dùng tự do | Độ nặng trên điện thoại |
| Hình hạt hiệu ứng | [Kenney Particle Pack](https://kenney.nl/assets/particle-pack) | CC0, dùng tự do | – |
| Đình, tháp, cổng đá | **Chưa có** bộ miễn phí phù hợp | – | Tôi tự dựng từ khối đơn giản |
| Pháp bảo | Tự dựng | Của dự án | – |
| Biểu tượng nút bấm | Bộ hình vector tôi đã vẽ trong `game/art_src` | Của dự án | – |

## 9. Rủi ro lớn nhất

1. **Áo dài cổ trang:** tà áo dễ xuyên vào chân khi chạy. Cách xử lý: áo xẻ tà, dài tới gối, dùng ít xương phụ.
2. **Động tác tu tiên miễn phí hiếm:** chưởng, bắt ấn, ngồi thiền phải tự dựng, sẽ không mượt bằng động tác quay từ người thật.
3. **Máy yếu bị nóng:** 3D nặng hơn 2D nhiều. Phải đo trên điện thoại từ sớm, không để cuối.

**Đã có trận thử với bot:** người chơi và 5 tu sĩ máy, ai trụ cuối cùng thì thắng. Mỗi người 300 máu, sau 5 giây không trúng đòn thì hồi dần; lướt đúng lúc là né được đòn. Bot đánh yếu hơn người chơi (60%). Các số này là tạm, sẽ chỉnh lại khi có cảnh giới.

**Đã có 15 chiêu thường và 33 tuyệt kỹ:** ở bãi tập, bấm Tab để mở bảng chọn chiêu; hoặc đứng cạnh ngọc giản rồi bấm ô chiêu muốn thay. Không thêm nút đánh nào. Số liệu đang dùng nằm ở đầu tệp `game3d/scripts/spells.gd`.

**Cần cân bằng khi làm trận đấu:** ngự kiếm đang bay không giới hạn để thử cảm giác. Vào trận thật phải tốn linh lực hoặc mở theo cảnh giới, nếu không ai cũng bay để tránh đánh nhau.

## 10. Thứ tự làm

| Bước | Làm gì | Chỉ đi tiếp khi |
|---|---|---|
| 1 | Chốt bản thiết kế này | Bạn đồng ý về nhân vật và chiêu |
| 2 | Bãi tập 3D: một nhân vật tạm, camera xoay, chạy, nhảy, lướt | Bạn thấy điều khiển mượt |
| 3 | Đưa bãi tập lên điện thoại Android và đo | Đạt tốc độ mục tiêu |
| 4 | Nhân vật Thanh Vân bản chính, đánh thường | Bạn ưng ngoại hình và cảm giác đánh |
| 5 | Năm chiêu mẫu, mỗi hệ một chiêu: Canh Kim Kiếm Trận, Vạn Mộc Chưởng, Nạp Hải Hồ, Liệt Hỏa Chưởng, Trấn Nhạc Chung | Hiệu ứng đẹp mà vẫn mượt |
| 6 | Đợt 1: 4 pháp bảo, 5 hệ, 20 chiêu, 4 tuyệt kỹ, cảnh giới và đột phá | Không chiêu nào áp đảo |
| 7 | Bản đồ, thêm bot (đã có trận thử 5 bot), kết giới, bốn nhân vật còn lại | Trận đấu vui, muốn chơi lại |
| 8 | Đợt 2: thêm 4 pháp bảo và 5 dị hệ | Máy tự đấu không ra tổ hợp áp đảo |
| 9 | Nhiệm vụ, mở khóa, quảng cáo, đăng Google Play | – |
