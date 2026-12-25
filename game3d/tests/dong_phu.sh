#!/bin/bash
# Linh thạch, Cổng Truyền Tống, Động Phủ; sáu phần song song: tests/dong_phu.sh
cd "$(dirname "$0")/.."
for k in "kho" "cổng" "trận 1" "trận 2" "trận 3" "trận 4"; do timeout 100 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/dong_phu.gd -- $k 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|SCRIPT|Lambda capture|gd:" | head -50 & done; wait
