#!/bin/bash
# Cảnh giới, độ kiếp và nhịp trận của bot, bảy phần song song: tests/tu_luyen.sh
cd "$(dirname "$0")/.."
for k in "luật" "trận 1" "trận 2" "trận 3" "trận 4" "trận 5" "trận 6"; do timeout 110 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/tu_luyen.gd -- $k 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|còn lại|SCRIPT|Lambda capture|gd:" | head -50 & done; wait
