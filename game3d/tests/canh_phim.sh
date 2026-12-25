#!/bin/bash
# Mở màn và cảnh kết: tests/canh_phim.sh
cd "$(dirname "$0")/.."
timeout 60 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/canh_phim.gd 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|SCRIPT|Lambda capture|gd:"
