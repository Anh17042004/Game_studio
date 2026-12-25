#!/bin/bash
# Hợp kỹ, tám phần song song: tests/hop.sh
cd "$(dirname "$0")/.."
for k in 0 1 2 3 4 5 6 7; do timeout 90 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/hop.gd -- $k 8 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|SCRIPT|Lambda capture|gd:" | head -40 & done; wait
