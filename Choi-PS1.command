#!/bin/sh
# Mở app tay cầm và DuckStation, cho DuckStation dùng SDL bridge của switch2mac.
# Thoát DuckStation trước khi chạy file này.
cd "$(dirname "$0")" || exit 1
open -a "/Applications/Finally the Controller Works.app"
# Xoá phần --env bên dưới nếu muốn quay lại SDL gốc của DuckStation.
open --env SDL3_DYNAMIC_API="$PWD/sdl/libSDL3.0.dylib" "$PWD/DuckStation.app"
