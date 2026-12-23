#!/bin/bash
# Kiểm tra luật chơi và cho máy tự đấu 80 trận (chạy song song)
cd "$(dirname "$0")/.."
G=../tools/godot/Godot_v4.8-stable_linux.x86_64
timeout 55 $G --headless --path . -s tests/rules.gd & A=$!
timeout 55 $G --headless --path . -s tests/sim.gd & B=$!
RC=0; wait $A || RC=1; wait $B || RC=1; exit $RC
