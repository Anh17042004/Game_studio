# AI Game Development Toolkit

Bộ hướng dẫn để một AI Agent tự làm game từ một ý tưởng, đúc từ quá trình làm một game tiên hiệp 3D thật bằng Godot 4.8.

**Tình trạng: bản nháp đầu, chưa sẵn sàng để tặng.** Xem mức kiểm chứng trong [VALIDATION.md](VALIDATION.md).

## Dùng cho dự án mới

1. Tạo thư mục dự án trống, chép cả thư mục `toolkit/` vào.
2. Cho Agent nhận skill. Với Claude Code: chép `toolkit/skills/` thành `.claude/skills/`, chép `toolkit/AGENT.md` thành `CLAUDE.md`. Công cụ khác: chép `AGENT.md` vào tệp chỉ thị của công cụ đó và cho phép đọc `toolkit/skills/`.
   Giữ nguyên thư mục `toolkit/`: skill trỏ tới các mẫu trong đó.
3. Cài Godot 4.8 cùng export templates đúng phiên bản; làm cho Android thì thêm JDK 17 và Android SDK. Cho Agent quyền chạy lệnh.
4. Điền [prompt ý tưởng](templates/game-idea-prompt.md) rồi gửi cho Agent.
5. Duyệt bản kế hoạch, rồi duyệt góc mẫu hình ảnh. Đây là hai lần duyệt đáng thời gian của bạn nhất.

Không biết lập trình vẫn dùng được: việc của bạn là chơi thử, xem ảnh, và nói điều bạn thấy.

## Có gì

| Skill | Để làm gì | Phạm vi | Trạng thái |
|---|---|---|---|
| [game-project-director](skills/game-project-director/SKILL.md) | Điều hành từ ý tưởng tới bản giao, chống lạc hướng | Chung | Needs Improvement |
| [game-concept-planning](skills/game-concept-planning/SKILL.md) | Biến ý tưởng thành kế hoạch | Chung | Experimenting |
| [game-visual-quality](skills/game-visual-quality/SKILL.md) | Ảnh tham khảo, góc mẫu, soi ảnh | Chung, nghiêng về 3D | Validated một phần |
| [game-testing-debugging](skills/game-testing-debugging/SKILL.md) | Kiểm tra tự động, tìm nguyên nhân gốc | Chung, ví dụ Godot | Validated |
| [godot-mobile-performance](skills/godot-mobile-performance/SKILL.md) | Mượt trên điện thoại | Godot 4.8 | Experimenting |
| [godot-gdscript-pitfalls](skills/godot-gdscript-pitfalls/SKILL.md) | Lỗi Godot hay lặp | Godot 4.8 | Validated |

Kiến thức: [sổ bài học](knowledge/lessons.md), [tài nguyên và giấy phép](knowledge/asset-licensing.md), [chiêu thức lớn](knowledge/action-combat-spectacle.md).
Mẫu: [ý tưởng](templates/game-idea-prompt.md), [kế hoạch](templates/game-plan.md), [tính năng](templates/feature-spec.md), [trạng thái](templates/project-status.md), [mã kiểm tra Godot](templates/godot/README.md).

## Còn thiếu

Chưa đủ kinh nghiệm thật để viết: chơi mạng qua internet, lưu tiến trình lâu dài, phát hành lên cửa hàng, quảng cáo và thanh toán, game 2D, engine khác Godot.

## Cập nhật

Bài học mới vào `knowledge/lessons.md` trước. Sửa skill sẵn có, không tạo bản gần giống. Nâng lên `Validated` phải có bằng chứng. Thông tin riêng của một game không nằm trong thư mục này, trừ khi là ví dụ ngắn có ghi "Ca thật" hoặc "dự án gốc".
