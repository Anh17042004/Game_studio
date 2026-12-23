#!/bin/bash
# Mở game. Trong terminal gõ: ./choi_game.sh
cd "$(dirname "$0")"
exec tools/godot/Godot_v4.8-stable_linux.x86_64 --path game "$@"
