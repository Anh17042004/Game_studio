#!/bin/bash
# Tranh + file GLB -> nhân vật trong game: tools/tu_tranh/chay.sh tên file.glb tranh.png tranh_tách_nền.png thư_mục_tạm
set -e; cd "$(dirname "$0")/../.."; G=../tools/godot/Godot_v4.8-stable_linux.x86_64; L='LƯU|hàn|đỉnh|khớp|SCRIPT|SHADER|tu_tranh.*gd:'
mkdir -p "$5"
node tools/tu_tranh/0_bo_ruot.js "$2" "$5/bo.bin"
timeout 50 $G --headless --path . --quit-after 50 -s tools/tu_tranh/1_rut_gon.gd -- "$2" "$3" "$5" 20000 "$4" 2>&1 | grep -E "$L" || true
timeout 60 node tools/tu_tranh/2_ve_mau.js "$5" 2048 | grep -E "$L"
cat > "$5/png.gd" <<'P'
extends SceneTree
func _initialize():
	var a := OS.get_cmdline_user_args(); var b := FileAccess.get_file_as_bytes(a[0]); var s := int(sqrt(b.size() / 4))
	Image.create_from_data(s, s, false, Image.FORMAT_RGBA8, b).save_png(a[1]); quit()
P
timeout 30 $G --headless --path . --quit-after 50 -s "$5/png.gd" -- "$5/out_tex.bin" "res://assets/hero/$1_mau.png" 2>&1 | grep -E "$L" || true
timeout 90 $G --headless --path . --import >/dev/null 2>&1 || true
f="assets/hero/$1_mau.png.import"
if ! grep -q "mipmaps/generate=true" "$f"; then sed -i 's/mipmaps\/generate=false/mipmaps\/generate=true/; s/^compress\/mode=.*/compress\/mode=2/; s/compress\/high_quality=false/compress\/high_quality=true/' "$f"; timeout 90 $G --headless --path . --import >/dev/null 2>&1 || true; fi
timeout 60 $G --headless --path . --quit-after 50 -s tools/tu_tranh/3_gan_xuong.gd -- "$5" "$1" 2>&1 | grep -E "$L" || true
