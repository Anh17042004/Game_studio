#!/bin/bash
# Bản đồ: tests/ban_do.sh
cd "$(dirname "$0")/.."
timeout 60 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/ban_do.gd 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|SCRIPT|Lambda capture|gd:"
