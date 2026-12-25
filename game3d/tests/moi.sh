#!/bin/bash
# Kiểm tra các chiêu mới, tám phần song song: tests/moi.sh
cd "$(dirname "$0")/.."
for k in 0 1 2 3 4 5 6 7; do timeout 100 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/moi.gd -- $k 8 2>&1 | grep -E "ĐẠT|HỎNG|KẾT|SCRIPT|Lambda capture|gd:|ERROR: [^0-9P]" | uniq -c | head -40 & done; wait
