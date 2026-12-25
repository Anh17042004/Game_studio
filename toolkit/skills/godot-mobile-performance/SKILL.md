---
name: godot-mobile-performance
description: Làm game Godot 4 chạy mượt trên điện thoại - đo đúng thứ tốn máy, ngân sách tam giác và lệnh vẽ, LOD, chia ô, mức đồ họa, hết khựng lần đầu tung chiêu. Dùng khi fps thấp, giật, nạp lâu, hoặc trước khi thêm vùng và hiệu ứng. (Android, gl_compatibility, draw calls, shader stutter, profiling)
---

# Hiệu năng điện thoại (Godot 4)

**Trạng thái:** Experimenting. Các mức giảm bên dưới đo trên máy tính dựng game. **Chưa có số đo sau tối ưu trên điện thoại thật.** Phiên bản: Godot 4.8, renderer `gl_compatibility`.

## Nguyên tắc

1. **Đo trên máy đích trước khi sửa.** Làm sẵn trong game một nút "Đo máy": đứng yên, tắt lần lượt từng nhóm (bóng, cỏ, cây, nước, hiệu ứng, giao diện), ghi thời gian mỗi khung, hiện bảng. Người không biết lập trình chỉ cần chụp màn hình gửi lại.
2. **Tra cách game lớn làm trước khi tự mò**, rồi lập bảng đối chiếu với game mình.
3. Đo **trước và sau** ở cùng góc nhìn. Ghi số vào tài liệu.
4. Máy dựng không có card đồ họa chỉ đo được tương đối: số tam giác, số lệnh vẽ, tỷ lệ phần trăm. Đừng suy ra fps điện thoại từ đó.

## Khựng khi chơi lần đầu

Engine dịch shader ở lần vẽ đầu tiên. Cách chữa: sau màn chờ, **tung thử mọi chiêu một lượt** ở độ nét rất thấp, tắt tiếng, che màn hình; nạp sẵn âm thanh. Cất cây đá nhà cửa khỏi khung hình trong lúc đó để nạp nhanh hơn (trên máy dựng: 168 giây còn 62 giây).
Thêm chiêu mới thì phải nằm trong danh sách hâm nóng.

## Những việc đã giảm được, theo thứ tự nên thử

| Việc | Kết quả đo được ở dự án gốc |
|---|---|
| Vật xa dùng bản ít tam giác (LOD sinh lúc dựng cảnh) | Bớt 16–65% tam giác tùy góc |
| Cắt khối dài thành ô 120 mét để ngoài khung thì bỏ | Bớt thêm 14–22% tam giác |
| Trời đứng yên ở mức Thấp. Trời động làm engine dựng lại ánh trời sáu mặt mỗi khung | Khung hình nhẹ 15–19% |
| Vẽ nút trước, chữ sau thay vì xen kẽ | Giao diện từ 112 xuống 32 lệnh vẽ |
| Giới hạn cạnh dài cảnh 3D: Thấp 1120, Vừa 1280, Cao 1600; giao diện vẫn đủ nét | Chưa đo riêng |
| Bỏ `discard` ở vật đặc, nén đỉnh, người ở xa cử động thưa nhịp | Chưa đo riêng |

Vật lặp lại (cỏ, đá vụn, cây) luôn gom vào `MultiMeshInstance3D`, chia theo ô chứ không gộp cả bản đồ thành một.

## Mức đồ họa

Có ít nhất ba mức, nhớ lựa chọn, tự giảm độ nét cảnh khi máy đuối. Mức Thấp là một **thiết kế riêng**: vẫn phải đẹp, chụp ảnh cạnh mức Cao để so. Tắt bóng thì bù bằng bóng vẽ sẵn dưới chân vật.

Mốc đã được chấp nhận ở dự án gốc: 267 nghìn tam giác ở góc nặng nhất, mức Thấp. Chỉ là mốc tham khảo, không phải ngưỡng cho mọi máy.

## Bẫy

- Lọc ảnh dị hướng trên lớp da nhân vật từng gây khựng 1,7 giây khi máy quay lùi xa (đo trên máy vẽ bằng phần mềm). Đổi sang lọc tuyến tính có mipmap thì còn dưới 0,1 giây. Bài học: thủ phạm là **góc máy quay**, không phải chiêu đang tung; phải cô lập từng yếu tố.
- Giả lập Android có thể vẽ đen cảnh 3D dù game đúng. Thử một dự án trống để biết lỗi do đâu.
- Tệp trên 100 MB không đẩy vào GitHub thường được.
- Bản đồ dưới khoảng 1 km: nạp hết, chỉ hạn chế phần phải vẽ. Lớn hơn mới cần nạp dần.

## Tự kiểm

- [ ] Có số trước/sau cùng góc nhìn.
- [ ] Vùng mới không nặng hơn góc nặng nhất đã được chấp nhận.
- [ ] Không khựng khi tung chiêu lần đầu.
- [ ] Phần chưa đo trên máy thật được nói rõ.
