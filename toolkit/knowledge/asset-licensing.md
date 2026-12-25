# Tài nguyên và giấy phép

Đây là ghi chú làm việc, không phải tư vấn pháp lý. Trang nguồn có thể đổi điều khoản: **đọc lại giấy phép tại lúc tải**.

## Luật

1. Tải gì thì ghi ngay vào một tệp nguồn: tên, tác giả, trang, giấy phép, ngày, dùng ở đâu. Cuối dự án mới ghi thì không lần lại được.
2. Chỉ dùng thứ có giấy phép thương mại rõ ràng. Không ghi giấy phép nghĩa là không được dùng.
3. Ảnh tham khảo chỉ để nhìn. Không trích tài nguyên từ game hay phim.
4. Tên chiêu, tên nhân vật: dùng mô típ dân gian, tự đặt tên; không lấy tên riêng của truyện, phim, game.
5. Công cụ AI sinh hình có **nhiều lớp giấy phép**: mô hình, thư viện đi kèm, và điều khoản trang chạy hộ. Xem cả ba.

## Nguồn đã dùng ở dự án gốc

| Nguồn | Loại | Giấy phép |
|---|---|---|
| Poly Haven | Đất, đá, vải, trời | CC0 |
| Quaternius (Stylized Nature MegaKit có trên OpenGameArt) | Nhân vật tạm, động tác, cây, đá | CC0 |
| KayKit Adventurers (GitHub, KayKit-Game-Assets) | Người tỉ lệ ngộ nghĩnh, có xương, hơn 70 động tác | CC0 |
| Kenney Nature Kit (OpenGameArt) | Đá, cây, củi kiểu đơn giản | CC0 |
| Google Fonts (Charm) | Phông chữ có tiếng Việt | SIL OFL, kèm tệp giấy phép |
| BiteMe Games trên itch.io | Nhạc phong cách Trung Hoa | CC0 |
| Sketchfab | Mẫu 3D, chọn lọc theo giấy phép | CC-BY phải ghi tên tác giả; tải ở trang chính cần đăng nhập |
| Objaverse (kho nghiên cứu công khai trên Hugging Face) | Khoảng 800 nghìn mẫu giấy phép mở lấy từ Sketchfab, tệp GLB | Theo giấy phép **từng mẫu**: tra lại bằng `api.sketchfab.com/v3/models/<mã>`; không cần đăng nhập |
| OpenGameArt, Mossy Rock Environment Pack | Đá quét thật, có bản nhẹ | CC0 |

## Nhãn giấy phép có thể sai

Khảo sát 25/12/2026: trên Sketchfab có mẫu mang tên game lớn (Black Myth: Wukong, Genshin Impact, Star Rail...) mà vẫn dán nhãn CC-BY. Người đăng không có quyền cấp phép thì nhãn đó không bảo vệ được ta. Trước khi lấy một mẫu:
- Bỏ ngay nếu tên, mô tả hay hình gợi tới game, phim, truyện có thật.
- Ưu tiên tác giả có ảnh quá trình làm, có nhiều mẫu cùng tay nghề, và nói rõ là tự làm.
- Nhân vật và quái đáng ngờ hơn đá, cây, nhà cửa: kiểm kỹ gấp đôi.
- Mở tệp ra đọc **tên chất liệu, xương và nút** bên trong. Tên hiển thị sửa được, tên trong tệp thường còn nguyên. Ví dụ đã gặp: "phoenix bird" có chất liệu `MatI_Ride_FengHuang_01a` (thú cưỡi của một game mạng), "Chinese dragon" có `MI_b09_00_drg_hair` (kiểu đặt tên trùm). Tệp GLB: đọc khối JSON đầu tệp là thấy.
- So **số mặt** giữa các mẫu cùng loại: nhiều người khác nhau cùng đăng một con đúng y số mặt thì phải tìm ra bản gốc trước, không tìm được thì bỏ.
- Đếm lại cả tác giả: một mẫu đã lộ là bóc từ game thì nghi mọi mẫu còn lại của người đó.

Kết quả 25/12/2026: xem 8 mẫu linh thú có sẵn động tác. Bốn mẫu lộ dấu bóc từ game hoặc cùng tác giả với mẫu đã lộ, hai mẫu (hổ, chim ưng) không rõ bản gốc, hai mẫu tự làm thật nhưng hình không hợp. 13 mẫu nhà, cầu, đèn, cây, đá, vách không thấy dấu lạ. Chủ dự án gốc sau đó chấp nhận mẫu hổ chưa rõ bản gốc; mẫu lộ rõ là bóc từ game thì vẫn không dùng. Quyền chấp nhận rủi ro này là của chủ dự án: Agent nêu rõ, ghi "chưa xác minh" vào tệp nguồn, và nhắc xem lại trước khi bán.

## Cần làm rõ trước khi bán

- TRELLIS.2 (ảnh sang 3D) có mã nguồn MIT, nhưng bước xuất GLB mặc định dùng thư viện nvdiffrast với giấy phép "nghiên cứu hoặc đánh giá". Chưa xác định điều đó có ràng buộc mẫu đầu ra hay không.
- Hunyuan3D: giấy phép loại trừ EU, Anh, Hàn Quốc nên không hợp với game bán toàn cầu.
