#!/bin/bash
# Đấu chiêu với mọi tuyệt kỹ và hợp kỹ, chia 12 phần chạy cùng lúc.
cd "$(dirname "$0")/.."
for i in $(seq 0 11); do timeout 100 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/dau.gd -- $i 12 < /dev/null 2>&1 | grep -E "HỎNG|KẾT|SCRIPT|Lambda capture|ERROR|gd:|tất cả" & done; wait
