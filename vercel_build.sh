#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -d "$HOME/flutter" ]; then
    git clone https://github.com/flutter/flutter.git --depth 1 -b stable "$HOME/flutter"
  fi
  export PATH="$HOME/flutter/bin:$PATH"
fi

if [ ! -f "web/sqlite3.wasm" ]; then
  curl -fsSL -L \
    "https://github.com/simolus3/sqlite3.dart/releases/latest/download/sqlite3.wasm" \
    -o web/sqlite3.wasm
fi

flutter config --enable-web
flutter pub get
flutter build web --release
