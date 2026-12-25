#!/bin/bash
# Hóa Bạch Hổ; bốn phần song song: tests/hoa_ho.sh
cd "$(dirname "$0")/.."
for k in "luật" "chạy" "trận 1" "trận 2"; do timeout 110 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/hoa_ho.gd -- $k 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|SCRIPT|Lambda capture|gd:" | head -50 & done; wait
