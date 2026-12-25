#!/usr/bin/env bash
# GODOT=/đường/dẫn/godot ./kiem_tra.sh      Đạt khi: không HỎNG, không lỗi engine, đủ số mục.
cd "$(dirname "$0")" || exit 2
GODOT="${GODOT:-godot}"
SO_MUC=0                                   # đổi thành tổng số mục hiện có; mỗi lần thêm mục thì tăng
NK=.godot/nhat_ky_kiem_tra; rm -rf "$NK"; mkdir -p "$NK"
timeout 120 "$GODOT" --headless --path . --import < /dev/null > "$NK/nhap.txt" 2>&1
chay() { # tên, tham số...
	local ten="$1"; shift
	timeout 60 "$GODOT" --headless --fixed-fps 60 --path . --audio-driver Dummy "$@" < /dev/null > "$NK/$ten.txt" 2>&1
	local m=$?; [ $m -gt 1 ] && echo "ERROR: $ten thoát mã $m (124 là hết giờ)" >> "$NK/$ten.txt"
}
chay nap --quit-after 30
chay luat -s tests/luat.gd &
for h in 1 2 3; do chay "tran_$h" -s tests/tran.gd -- hat=$h & done      # tối đa bốn việc cùng lúc
wait
dat=$(cat "$NK"/*.txt | grep -c '^ĐẠT'); hong=$(cat "$NK"/*.txt | grep -c '^HỎNG')
loi=$(cat "$NK"/*.txt | grep 'ERROR' | grep -cv 'resources still in use at exit')
grep -hE '^HỎNG|ERROR' "$NK"/*.txt | sort | uniq -c | head -20
echo "Đạt $dat / $SO_MUC, hỏng $hong, lỗi engine $loi. Nhật ký: $NK"
[ "$dat" -ge "$SO_MUC" ] && [ "$hong" -eq 0 ] && [ "$loi" -eq 0 ]
