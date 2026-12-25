#!/bin/bash
# Cổ Dược Viên; năm phần song song: tests/duoc_vien.sh
cd "$(dirname "$0")/.."
for k in "luật" "cầu" "trận 1" "trận 2" "trận 3"; do timeout 110 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/duoc_vien.gd -- $k 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|SCRIPT|Lambda capture|gd:" | head -50 & done; wait
