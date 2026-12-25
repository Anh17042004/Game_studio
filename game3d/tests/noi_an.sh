#!/bin/bash
# Bot vào hai nơi ẩn; bốn phần song song: tests/noi_an.sh
cd "$(dirname "$0")/.."
for k in "hang 1" "hang 2" "gap 3" "khe 4"; do timeout 100 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/noi_an.gd -- $k 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|SCRIPT|Lambda capture|gd:" | sed "s/^/$k: /" | head -40 & done; wait
