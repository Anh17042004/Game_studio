#!/bin/bash
# Đo vùng trúng của mọi chiêu: tests/lan.sh
cd "$(dirname "$0")/.."
for k in 0 1 2 3 4 5 6 7 8 9; do timeout 115 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/lan.gd -- $k 10 2>&1 < /dev/null | grep -E "ĐO|SCRIPT|Lambda capture|gd:" | head -20 & done; wait
