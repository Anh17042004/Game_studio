---
name: game-visual-quality
description: Làm hình ảnh game đẹp và đúng phong cách bằng ảnh tham khảo, góc mẫu và vòng soi ảnh. Dùng trước khi dựng nhân vật, quái, cảnh, chiêu, hiệu ứng; khi bị chê "nhựa", "thô", "cứng", "khối vuông"; khi chọn nguồn tài nguyên. (art direction, stylized, reference, VFX, camera shot, asset license)
---

# Chất lượng hình ảnh

Dùng từ giai đoạn 2. Bản chơi thô dùng hình khối tạm, chưa cần skill này.

**Trạng thái:** Validated trong dự án gốc cho phần quy trình soi ảnh (điểm chấm của bên ngoài cho một linh thú tăng từ 6–6,5 lên 7,5–8 sau một vòng). Hình dựng thuần bằng mã **chưa** đạt mức Genshin dù đã làm nhiều vòng.

## 1. Chọn nguồn hình trước, đừng mặc định tự vẽ bằng mã

| Loại | Nên | Vì sao |
|---|---|---|
| Nhân vật, mặt, tóc | Mẫu do họa sĩ làm, hoặc tranh → công cụ ảnh sang 3D | Mặt và tóc ghép bằng mã bị chê "rất xấu", phải bỏ |
| Cây, đá, nhà gần mắt | Bộ mẫu có giấy phép thương mại, chỉnh màu cho đồng bộ | Đá ghép từ khối cơ bản đọc ngay ra là "khối vuông" |
| Địa hình, cỏ, mây, nước, trời | Mã và shader làm tốt | Dạng lặp, nhìn theo khối |
| Hiệu ứng chiêu, trận đồ, ánh sáng | Mã và shader làm tốt | Đã được chấm 8–8,5/10 |

Công thức shader, bảng số ánh sáng và mẹo ghép mẫu nhiều nguồn: `toolkit/templates/godot/hinh_anh/README.md`. **Mở ra trước khi tự viết shader.**

Nói sớm với chủ dự án: mã không thay được họa sĩ ở vật cận cảnh. Xem `toolkit/knowledge/asset-licensing.md` trước khi tải.

## 2. Quy trình cho mỗi món

1. **Tìm ảnh tham khảo.** Hai tới bốn ảnh: ảnh đời thực cho cấu trúc, phim hoặc game cùng phong cách cho màu và dáng. Ảnh chỉ để nhìn, không chép và không đưa vào game.
2. **Rút 3–5 đặc điểm cụ thể** rồi mới dựng. Ví dụ "núi Trương Gia Giới: trụ đứng, nứt dọc, đỉnh lởm chởm có cây, chân chìm trong sương".
3. **Chụp bản hiện tại ở đúng góc mẫu trước khi sửa**, và giữ nguyên góc, giờ, hạt giống đó qua mọi vòng (ghép bằng `templates/godot/ghep.gd`).
4. **Dựng dáng lớn trước**, xem bóng đen của nó. Dáng chưa đúng thì chất liệu không cứu được.
5. **Chụp**: chính diện, nghiêng, cận mặt, và trong trận ở đúng khoảng cách người chơi nhìn.
6. **Tự soi** theo mục 3, sửa, chụp lại. Rồi mới gửi.
7. Có vật dẫn mắt cho cả bản đồ (tranh đích) thì đặt ba ảnh cạnh nhau: trước, sau, đích.

Với cả thế giới: một **góc mẫu** đúng góc của tranh đích, sửa theo thứ tự **ánh sáng → độ rực của màu → dáng lớn → chất liệu → chi tiết nhỏ ở mép**, được duyệt rồi mới nhân rộng.

## 3. Dịch lời chê ra việc cần sửa

| Lời chê | Thường là | Sửa |
|---|---|---|
| Nhựa | Mặt trơn một màu, bóng đều, viền sáng khắp nơi | Biến thiên màu và độ nhám ở hai cỡ (lớn và nhỏ); bớt bóng; lông, vảy, vân có hướng |
| Thô, khối vuông | Dáng ghép từ khối cơ bản, cạnh thẳng, lặp đều | Khối liền có gờ, cao thấp không đều, vát cạnh; vật giao đất phải có cỏ hoặc đá vụn che đường nối |
| Cứng nhắc | Vật di chuyển nguyên khối | Xương, lấy đà → ra đòn → theo đà, đuôi và áo trễ nhịp |
| Phẳng, trắng đục | Nắng trắng, bóng đen hoặc không có bóng, sương quá dày | Nắng ấm, bóng ngả xanh lạnh, sương chỉ ăn phần xa |
| Vụ nổ cứng | Một quả cầu phình ra | Nhiều cuộn khói lửa lệch nhịp, chớp trước, khói ở lại sau |
| Chưa đủ uy lực | Nhỏ, hiện ra đột ngột, không để lại gì | To hơn khung hình, trời đổi màu trước, đất rung, dấu vết ở lại |
| Rối mắt, như vải rằn ri | Vân nhỏ quá đậm | Giảm biên độ vân nhỏ còn 2–3%, để mảng lớn dẫn mắt |
| Mặt méo | Chỉ xem một góc | Soi chính diện và nghiêng trước khi dựng cảnh |
| Quay quá sát | Máy quay khen chi tiết | Lùi tới khi thấy trọn hai bên và trời đất, chỉ lại gần khi có người văng ra |

## 4. Hình phải đọc được khi chơi

- Vòng báo nguy hiểm luôn rõ hơn hiệu ứng.
- **Còn hình thì còn tác dụng.** Lửa còn cháy mà đứng trong không mất máu bị coi là lỗi.
- Kết quả đòn đánh phải **nhìn thấy**: thanh máu, số máu, người bị văng. *Ca thật:* người chơi báo "địch không trúng chiêu"; đo 22 lần địch đều mất từ 50 máu, nhưng thanh máu bị ẩn trong phim và quả cầu lửa che mất địch.

## 5. Nhờ bên ngoài chấm

Gửi ảnh có tên và mục đích của chiêu. Nhận về thì lọc: làm theo điểm lặp lại qua nhiều lần chấm; bỏ qua góp ý đòi công nghệ không có trên máy đích và nói lý do.

## Tự kiểm

- [ ] Có ảnh tham khảo và 3–5 đặc điểm viết ra.
- [ ] Đã tự xem ảnh ở khoảng cách chơi, ở **cả** mức đồ họa thấp.
- [ ] Đo lại độ nặng sau khi làm đẹp (`godot-mobile-performance`).
- [ ] Nguồn và giấy phép đã ghi.
