#!/bin/bash
# Tiên Sơn Phù Đảo: tests/dao.sh
cd "$(dirname "$0")/.."
timeout 75 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/dao.gd 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|SCRIPT|Lambda capture|gd:"
