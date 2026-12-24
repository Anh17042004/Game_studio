#!/bin/bash
# Đấu qua mạng, hai máy thật nối nhau: tests/doi.sh (chạy theo giờ thật)
cd "$(dirname "$0")/.."; G=../tools/godot/Godot_v4.8-stable_linux.x86_64; N=${N:-10}; o=$(mktemp -d)
[ -n "$DAU" ] || timeout 110 $G --headless --path . --audio-driver Dummy -s tests/doi.gd -- 24700 luat > $o/luat 2>&1 < /dev/null &
for k in 0 1 2 3 4; do timeout 90 $G --headless --path . --audio-driver Dummy -s tests/doi.gd -- $((24600+k*10)) dau $k > $o/dau$k 2>&1 < /dev/null & done
[ -n "$DAU" ] || for k in $(seq 0 $((N-1))); do timeout 112 $G --headless --path . --audio-driver Dummy -s tests/doi.gd -- $((24710+k*10)) chieu $k $N > $o/$k 2>&1 < /dev/null & done; wait
cat $o/*; rm -r $o
