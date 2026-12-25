#!/bin/bash
# Đo tỉ lệ trúng của tuyệt kỹ, không khóa rồi có khóa mục tiêu: tests/trung.sh
cd "$(dirname "$0")/.."
for q in ${1:-0 1}; do for k in 0 1 2 3 4 5 6; do timeout 100 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/trung.gd -- $k 7 $q 2>&1 < /dev/null | grep -E "ĐO|SCRIPT|Lambda capture|gd:" | head -8 | sed "s/^/khóa=$q /" & done; done; wait
