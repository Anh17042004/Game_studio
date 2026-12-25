#!/bin/bash
# Tự chơi thử, ba phần chạy song song: tests/run.sh [thư mục ảnh]
# Không có thư mục ảnh: chạy không hình, nhịp cố định 60, nên kết quả không phụ thuộc máy bận hay rảnh.
# Phần nào tắt ngang mà chưa báo KẾT QUẢ thì tính là HỎNG và giữ nhật ký đầy đủ để lần chỗ sập.
cd "$(dirname "$0")/.."
G=../tools/godot/Godot_v4.8-stable_linux.x86_64
T=$(mktemp -d)
for k in chung kiem phep; do (
if [ -n "$1" ]; then C=(xvfb-run -a -s "-screen 0 1280x720x24" $G); else C=($G --headless --fixed-fps 60); fi
timeout 80 "${C[@]}" --path . --audio-driver Dummy -s tests/play.gd -- "${1:--}" $k > "$T/$k.txt" 2>&1; m=$?
grep -E "ĐẠT|HỎNG|KẾT|ảnh|SCRIPT|Lambda capture|SHADER|gd:|ERROR: [^0-9P]" "$T/$k.txt"
if ! grep -q "KẾT QUẢ" "$T/$k.txt"; then echo "HỎNG  phần $k tắt ngang (mã $m), nhật ký: $T/$k.txt"; touch "$T/giu"; fi
) & done; wait
[ -e "$T/giu" ] && exit 1
rm -r "$T"
