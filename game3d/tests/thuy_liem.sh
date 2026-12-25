#!/bin/bash
# Thủy Liêm Động; hai phần song song: tests/thuy_liem.sh
cd "$(dirname "$0")/.."
for k in tap tran; do timeout 100 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/thuy_liem.gd -- $k 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|SCRIPT|Lambda capture|gd:" | sed "s/^/$k: /" | head -50 & done; wait
