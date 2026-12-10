#!/bin/bash
# Tải DuckStation + SDL bridge của switch2mac về folder này và trỏ config vào bios/ và games/.
# Chạy: ./setup.sh   (macOS Apple Silicon)
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$PWD"

DUCK_URL="https://github.com/stenzek/duckstation/releases/download/latest/duckstation-mac-release.zip"
DUCK_API="https://api.github.com/repos/stenzek/duckstation/releases/tags/latest"
SDL_URL="https://raw.githubusercontent.com/Peterksharma/switch2mac/v0.2.0/sdl/libSDL3.0.dylib"
SDL_SHA256="0ef044416db88771a4916580787eb1d1e285a11e404d71daccc9e1d10c7789e7"
DATA="$HOME/Library/Application Support/DuckStation"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

[ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ] || { echo "Chỉ hỗ trợ macOS Apple Silicon."; exit 1; }

sha() { shasum -a 256 "$1" | awk '{print $1}'; }

if [ ! -d DuckStation.app ]; then
  echo "== Tải DuckStation"
  curl -fL --progress-bar -o "$TMP/duck.zip" "$DUCK_URL"
  want="$(curl -fsSL "$DUCK_API" 2>/dev/null | awk '/"name": "duckstation-mac-release.zip"/{f=1} f && /"digest"/{sub(/.*sha256:/,""); sub(/".*/,""); print; exit}' 2>/dev/null || true)"
  have="$(sha "$TMP/duck.zip")"
  if [ -z "$want" ]; then echo "Không lấy được checksum từ GitHub, dừng."; exit 1; fi
  [ "$want" = "$have" ] || { echo "Checksum DuckStation không khớp ($have != $want)."; exit 1; }
  ditto -x -k "$TMP/duck.zip" "$TMP/duck"
  ditto "$TMP/duck/DuckStation.app" DuckStation.app
fi

if [ ! -f sdl/libSDL3.0.dylib ]; then
  echo "== Tải SDL bridge (switch2mac v0.2.0)"
  mkdir -p sdl
  curl -fL --progress-bar -o "$TMP/libSDL3.0.dylib" "$SDL_URL"
  [ "$(sha "$TMP/libSDL3.0.dylib")" = "$SDL_SHA256" ] || { echo "Checksum SDL bridge không khớp."; exit 1; }
  cp "$TMP/libSDL3.0.dylib" sdl/libSDL3.0.dylib
fi

mkdir -p games bios "$HOME/Library/Application Support"

echo "== Cấu hình đường dẫn BIOS và games"
if [ ! -f "$DATA/settings.ini" ]; then
  # Mở DuckStation một lần để nó tự tạo settings.ini, rồi tắt.
  "$ROOT/DuckStation.app/Contents/MacOS/DuckStation" >/dev/null 2>&1 &
  pid=$!
  for _ in $(seq 1 40); do [ -f "$DATA/settings.ini" ] && break; sleep 1; done
  sleep 2; kill -KILL "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true
fi
[ -f "$DATA/settings.ini" ] || { echo "DuckStation không tạo được settings.ini."; exit 1; }
if ! grep -q '^SearchDirectory = ' "$DATA/settings.ini"; then
  if grep -q '^\[BIOS\]$' "$DATA/settings.ini"; then
    awk -v d="$ROOT/bios" '{print} /^\[BIOS\]$/ {print "SearchDirectory = " d}' "$DATA/settings.ini" > "$TMP/s.ini"
    cp "$TMP/s.ini" "$DATA/settings.ini"
  else
    printf '\n[BIOS]\nSearchDirectory = %s\n' "$ROOT/bios" >> "$DATA/settings.ini"
  fi
fi
if ! grep -q '^RecursivePaths = ' "$DATA/settings.ini"; then
  printf '\n[GameList]\nRecursivePaths = %s\n' "$ROOT/games" >> "$DATA/settings.ini"
fi

echo
echo "Xong. Việc còn lại:"
echo " 1. Cài app tay cầm: https://github.com/Peterksharma/switch2mac/releases (kéo vào /Applications)"
echo " 2. Bỏ game dump của bạn vào games/"
echo " 3. Mở bằng ./Choi-PS1.command"
