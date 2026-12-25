#!/bin/bash
# Tiểu Thế Giới; bốn phần song song: tests/tieu_gioi.sh
cd "$(dirname "$0")/.."
for k in tam tran phap tran_dau; do timeout 100 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/tieu_gioi.gd -- $k 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|SCRIPT|Lambda capture|gd:" | head -50 & done; wait
