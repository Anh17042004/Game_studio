#!/bin/bash
# May lại nhân vật rồi chụp ảnh xem thử: tools/hero.sh ảnh.png
cd "$(dirname "$0")/.."; G=../tools/godot/Godot_v4.8-stable_linux.x86_64
timeout 50 $G --headless --path . --quit-after 5000 -s tools/build_hero.gd 2>&1 | grep -E "LƯU|Thiếu|SCRIPT|gd:"
timeout 30 xvfb-run -a -s "-screen 0 1280x720x24" $G --path . --audio-driver Dummy --quit-after 300 -s tools/turntable.gd -- "$1" 2>&1 | grep -E "SCRIPT|gd:|SHADER"
