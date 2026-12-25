#!/bin/bash
# Khinh công và độn thuật: tests/khinh_cong.sh
cd "$(dirname "$0")/.."
timeout 100 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . --audio-driver Dummy -s tests/khinh_cong.gd 2>&1 < /dev/null | grep -E "ĐẠT|HỎNG|KẾT|ĐO|SCRIPT|Lambda capture|gd:"
