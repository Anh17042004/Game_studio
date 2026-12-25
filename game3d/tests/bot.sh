#!/bin/bash
# Tám trận chạy song song: tests/bot.sh
cd "$(dirname "$0")/.."
for k in "1 đứng" "2 đánh" "3 đánh" "4 đánh" "5 đứng" "6 đánh" "7 đánh" "8 đánh"; do timeout 75 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --path . --fixed-fps 60 --audio-driver Dummy -s tests/bot.gd -- $k 2>&1 | grep -E "HỎNG|KẾT|hạt|SCRIPT|Lambda capture|gd:" | sort | uniq -c | sort -rn | head -14 & done; wait
