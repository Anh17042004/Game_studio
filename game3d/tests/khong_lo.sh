#!/bin/bash
# Thân khổng lồ và vùng trúng của chiêu diện rộng, bảy phần song song: tests/khong_lo.sh
cd "$(dirname "$0")/.."
for k in 0 1 2 3 4 5 6; do timeout 100 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/khong_lo.gd -- $k 7 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|SCRIPT|Lambda capture|gd:" | head -20 & done; wait
