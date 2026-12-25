#!/bin/bash
# Hóa Thanh Long; bốn phần song song: tests/hoa_long.sh
cd "$(dirname "$0")/.."
for k in "luật" "bay" "trận 1" "trận 2"; do timeout 110 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/hoa_long.gd -- $k 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|SCRIPT|Lambda capture|gd:" | head -50 & done; wait
