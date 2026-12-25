#!/bin/bash
# Bản đồ đại lục: tests/dai_luc.sh
cd "$(dirname "$0")/.."
timeout 100 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/dai_luc.gd 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|SCRIPT|Lambda capture|gd:"
