#!/bin/bash
# Đóng gói bản chơi thử Android: game3d/dong_goi/apk.sh  ->  ban_dung/BiCanh.apk
cd "$(dirname "$0")/.."; A=$PWD/../tools/android
export XDG_CONFIG_HOME=$A/nha/config XDG_DATA_HOME=$A/nha/data JAVA_HOME=$A/jdk
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=$A/thu.keystore GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android
mkdir -p ../ban_dung
../tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --path . --export-release Android "$PWD/../ban_dung/BiCanh.apk" < /dev/null
