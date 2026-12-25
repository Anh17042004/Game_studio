#!/bin/bash
# Kiểm tra mọi mã nạp được, trả lỗi ngay nếu hỏng: tests/nap.sh
cd "$(dirname "$0")/.."
o=$(timeout 20 ../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --path . --quit-after 30 2>&1 | grep -E "SCRIPT|Lambda capture|SHADER|gd:" | sort -u | head -12)
[ -z "$o" ] && echo "nạp được" || { echo "$o"; exit 1; }
