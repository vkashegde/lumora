#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "==> Writing .env"
bash scripts/write-env.sh

echo "==> Installing Flutter (stable)"
export FLUTTER_HOME="${FLUTTER_HOME:-/tmp/flutter}"
if [[ ! -d "$FLUTTER_HOME/.git" ]]; then
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable "$FLUTTER_HOME"
fi
export PATH="$FLUTTER_HOME/bin:$PATH"

flutter --version
flutter config --enable-web
flutter precache --web

echo "==> Flutter pub get"
flutter pub get

echo "==> Code generation (freezed / json_serializable)"
dart run build_runner build --delete-conflicting-outputs

echo "==> Building web release"
flutter build web --release

echo "==> Build complete: build/web"
