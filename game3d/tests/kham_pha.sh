#!/bin/bash
# Khám phá trong trận; năm phần song song: tests/kham_pha.sh
cd "$(dirname "$0")/.."
for k in "luật" "yên 1" "yên 2" "yên 3" "yên 4"; do timeout 110 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/kham_pha.gd -- $k 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|SCRIPT|Lambda capture|gd:" | head -50 & done; wait
